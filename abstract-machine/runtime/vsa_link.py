#!/usr/bin/env python3
"""On-demand runtime linker for VSA32 (no ELF linker; flat asm concatenation).

Usage:
  vsa_link.py [--modules-dir DIR] [--softfloat FILE]
              [--stdio-float FILE] [--printf-float-stub FILE]
              [--no-trim] [--out FILE] [--print]
              prog1.s [prog2.s ...]

Scans the program assembly for references to runtime symbols, selects the
minimal closure of runtime *functions / data objects* (not whole modules) from
the precompiled libc modules (runtime/libc_rt/*.s), softfloat helpers and the
printf float-formatting module, localises each module's internal (non-.globl)
labels so they cannot collide with the program or other modules, and either
writes the combined runtime assembly with --out or prints selected module
paths.

Function-level trimming: each `.type NAME,@function/@object` unit in a module
is a node; a unit is pulled only if some selected unit (or the program)
references one of the symbols it defines.  Internal references are resolved
within the defining module first, then across modules through exported
(.globl/.weak) symbols.  `--no-trim` restores the old whole-module closure.

printf split: the float conversions (%f/%e/%g/%a) live in a separate module
(stdio_float.s) that exports `vsa_emit_float`; integer/string printf links a
tiny stub instead unless the program's string literals use a float conversion
specifier (or it references `vsa_emit_float` directly).
"""
import argparse
import os
import re
import sys

LABEL_RE = re.compile(r'^([A-Za-z_.$][A-Za-z0-9_.$]*)\s*:')
GLOBAL_RE = re.compile(r'^\s*\.(?:globl|global|weak)\s+(.*)$')
TYPE_RE = re.compile(
    r'^\s*\.type\s+([A-Za-z_.$][A-Za-z0-9_.$]*)\s*,\s*@(function|object)\b')
SIZE_RE = re.compile(r'^\s*\.size\s+([A-Za-z_.$][A-Za-z0-9_.$]*)\s*,')
IDENT_RE = re.compile(r'[A-Za-z_.$][A-Za-z0-9_.$]*')
HEADER_RE = re.compile(
    r'^\s*\.(?:globl|global|weak|p2align|align|local|hidden|protected|internal)\b')
SECTION_RE = re.compile(
    r'^\s*\.(?:section|pushsection|popsection|text|data|rodata|bss|sdata|sbss)\b')
FLOAT_SPEC_RE = re.compile(
    r"%[-+ #0']*[0-9*]*(?:\.[0-9*]*)?(?:hh|h|ll|l|j|z|t|L)?[aAeEfFgG]")

# deterministic module priority/order (same order as the old linker, with the
# printf float formatter ahead of its fallback stub when both are eligible)
MODULE_ORDER = ['ctype', 'errno', 'string', 'stdlib', 'malloc', 'stdio',
                'stdio_float', 'printf_float_stub', 'assert', 'math', 'time']


def clean_text(text):
    """Strip comments and quoted string literals (so symbol scans are safe)."""
    out = []
    for line in text.splitlines():
        res = []
        i = 0
        n = len(line)
        while i < n:
            c = line[i]
            if c == '"':
                i += 1
                while i < n:
                    if line[i] == '\\' and i + 1 < n:
                        i += 2
                        continue
                    if line[i] == '"':
                        i += 1
                        break
                    i += 1
                res.append(' ')
                continue
            if c == '#' or c == ';':
                break
            res.append(c)
            i += 1
        out.append(''.join(res))
    return '\n'.join(out)


def clean_keep_strings(text):
    """Strip comments only (string literals preserved)."""
    out = []
    for line in text.splitlines():
        res = []
        i = 0
        n = len(line)
        while i < n:
            c = line[i]
            if c == '"':
                j = i + 1
                while j < n:
                    if line[j] == '\\' and j + 1 < n:
                        j += 2
                        continue
                    if line[j] == '"':
                        j += 1
                        break
                    j += 1
                res.append(line[i:j])
                i = j
                continue
            if c == '#' or c == ';':
                break
            res.append(c)
            i += 1
        out.append(''.join(res))
    return '\n'.join(out)


def parse_asm(path):
    """Return (ids, defined_labels, global_exports, cleaned_text)."""
    text = open(path, encoding='utf-8').read()
    cleaned = clean_text(text)
    defined = set()
    globals_ = set()
    for line in cleaned.splitlines():
        m = LABEL_RE.match(line)
        if m:
            defined.add(m.group(1))
        m = GLOBAL_RE.match(line)
        if m:
            for name in m.group(1).split(','):
                name = name.strip()
                if name:
                    globals_.add(name)
    ids = set(IDENT_RE.findall(cleaned))
    exports = defined & globals_
    return ids, defined, exports, cleaned


def localize(text, prefix):
    """Rename every non-.globl defined label with `prefix` (outside strings)."""
    cleaned = clean_text(text)
    defined = set()
    globals_ = set()
    for line in cleaned.splitlines():
        m = LABEL_RE.match(line)
        if m:
            defined.add(m.group(1))
        m = GLOBAL_RE.match(line)
        if m:
            for name in m.group(1).split(','):
                name = name.strip()
                if name:
                    globals_.add(name)
    rename = {}
    for name in defined:
        if name in globals_:
            continue
        if name.startswith('.L'):
            rename[name] = prefix + '_L' + name[2:]
        else:
            rename[name] = prefix + '_S_' + name
    if not rename:
        return text
    names = sorted(rename, key=len, reverse=True)
    pat = re.compile(r'(?<![A-Za-z0-9_.$])(?:' +
                     '|'.join(re.escape(n) for n in names) +
                     r')(?![A-Za-z0-9_.$])')

    def sub_line(line):
        parts = []
        i = 0
        n = len(line)
        while i < n:
            j = line.find('"', i)
            if j < 0:
                parts.append(pat.sub(lambda m: rename[m.group(0)], line[i:]))
                break
            parts.append(pat.sub(lambda m: rename[m.group(0)], line[i:j]))
            k = j + 1
            while k < n:
                if line[k] == '\\' and k + 1 < n:
                    k += 2
                    continue
                if line[k] == '"':
                    k += 1
                    break
                k += 1
            parts.append(line[j:k])
            i = k
        return ''.join(parts)

    s = '\n'.join(sub_line(l) for l in text.splitlines())
    if text.endswith('\n'):
        s += '\n'
    return s


class Unit:
    """One .type function/object chunk of a module."""
    def __init__(self, module, name, kind, start, end):
        self.module = module
        self.name = name
        self.kind = kind
        self.start = start   # inclusive line index
        self.end = end       # inclusive line index
        self.defs = set()
        self.exports = set()
        self.refs = set()
        self.selected = False


def parse_units(module, path):
    """Split a module asm file into units by .type directives.

    Returns (lines, units, line_owner, unowned_labels).
    line_owner[i] = Unit or None.  Lines not owned include module-level
    directives (.text/.file/.section/...), which are emitted unconditionally
    so section switches stay in sync.
    """
    lines = open(path, encoding='utf-8').read().splitlines()
    n = len(lines)
    owner = [None] * n
    units = []
    i = 0
    while i < n:
        m = TYPE_RE.match(lines[i])
        if not m:
            i += 1
            continue
        name, kind = m.group(1), m.group(2)
        # extend backwards over .globl/.p2align/etc header lines (do not pull
        # in .section; section directives are always emitted anyway)
        start = i
        j = i - 1
        while j >= 0:
            s = lines[j].strip()
            if not s or s.startswith('#') or s.startswith(';'):
                j -= 1
                continue
            if HEADER_RE.match(lines[j]):
                start = j
                j -= 1
                continue
            break
        # find matching .size line
        end = None
        k = i + 1
        while k < n:
            m2 = SIZE_RE.match(lines[k])
            if m2 and m2.group(1) == name:
                end = k
                break
            m3 = TYPE_RE.match(lines[k])
            if m3 and m3.group(1) != name:
                break
            k += 1
        if end is None:
            end = k - 1
            while end > i and not lines[end].strip():
                end -= 1
        u = Unit(module, name, kind, start, end)
        for idx in range(start, end + 1):
            owner[idx] = u
        units.append(u)
        i = end + 1

    # untyped label blocks (jump tables like .LJTI1_0, .rodata blobs, ...):
    # turn each into a pseudo-unit so trimming can pull/drop it consistently.
    for idx in range(n):
        if owner[idx] is not None:
            continue
        m = LABEL_RE.match(lines[idx])
        if not m:
            continue
        lbl = m.group(1)
        start = idx
        j = idx - 1
        while j >= 0 and owner[j] is None and HEADER_RE.match(lines[j]):
            start = j
            j -= 1
        end = idx
        k = idx + 1
        while k < n and owner[k] is None and not SECTION_RE.match(lines[k]) \
                and not TYPE_RE.match(lines[k]) and not LABEL_RE.match(lines[k]):
            end = k
            k += 1
        u = Unit(module, lbl, 'other', start, end)
        for p in range(start, end + 1):
            owner[p] = u
        units.append(u)

    for u in units:
        chunk = '\n'.join(lines[u.start:u.end + 1])
        cleaned = clean_text(chunk)
        for line in cleaned.splitlines():
            m = LABEL_RE.match(line)
            if m:
                u.defs.add(m.group(1))
            m = GLOBAL_RE.match(line)
            if m:
                for nm in m.group(1).split(','):
                    nm = nm.strip()
                    if nm:
                        u.exports.add(nm)
        for m in re.finditer(
                r'^\s*(?:\.set|\.equ|\.def)\s+([A-Za-z_.$][A-Za-z0-9_.$]*)',
                chunk, re.M):
            u.defs.add(m.group(1))
        u.refs = set(IDENT_RE.findall(cleaned)) - u.defs

    unowned_labels = []
    for idx, raw in enumerate(lines):
        m = LABEL_RE.match(raw)
        if m and owner[idx] is None:
            unowned_labels.append((idx + 1, m.group(1)))
    return lines, units, owner, unowned_labels


def program_needs_float_fmt(paths):
    """True if program string literals contain a float printf conversion,
    or the program references vsa_emit_float directly."""
    for p in paths:
        text = open(p, encoding='utf-8').read()
        cleaned = clean_keep_strings(text)
        for m in re.finditer(r'"((?:[^"\\]|\\.)*)"', cleaned):
            if FLOAT_SPEC_RE.search(m.group(1)):
                return True
        ids, defined, _, _ = parse_asm(p)
        if 'vsa_emit_float' in ids:
            return True
    return False


class Linker:
    def __init__(self, args, prog_paths):
        self.args = args
        self.prog_paths = prog_paths
        self.modules = []
        self.unit_by_sym_mod = {}
        self.unit_by_sym_glob = {}
        self.prog_ids = set()
        self.prog_defs = set()
        self.need_float = program_needs_float_fmt(prog_paths)

    def add_module(self, name, path, eligible=True):
        if not os.path.exists(path):
            return None
        lines, units, owner, unowned = parse_units(name, path)
        if unowned:
            sys.stderr.write(
                'vsa_link.py: warning: %s has %d untyped labels\n' %
                (name, len(unowned)))
        priority = len(self.modules)
        m = {'name': name, 'path': path, 'lines': lines, 'units': units,
             'owner': owner, 'eligible': eligible, 'priority': priority}
        self.modules.append(m)
        for u in units:
            for s in u.defs:
                self.unit_by_sym_mod[(name, s)] = u
            for s in u.exports:
                self.unit_by_sym_glob.setdefault(s, []).append((priority, u))
        return m

    def build(self):
        self.add_module('softfloat', self.args.softfloat, True)
        for name in MODULE_ORDER:
            if name == 'stdio_float':
                self.add_module(name, self.args.stdio_float,
                                eligible=self.need_float)
            elif name == 'printf_float_stub':
                self.add_module(name, self.args.printf_float_stub, True)
            else:
                p = os.path.join(self.args.modules_dir, name + '.s')
                self.add_module(name, p, True)
        for s in self.unit_by_sym_glob:
            self.unit_by_sym_glob[s].sort(key=lambda t: t[0])
        for p in self.prog_paths:
            ids, defined, exports, _ = parse_asm(p)
            self.prog_ids |= ids
            self.prog_defs |= defined

    def resolve_token(self, tok, from_module):
        """Return candidate units defining tok: same module first, then
        exported definitions of other modules (priority order)."""
        if from_module is not None:
            u = self.unit_by_sym_mod.get((from_module, tok))
            if u is not None:
                return [u]
        cands = []
        for prio, u in self.unit_by_sym_glob.get(tok, []):
            if u.module == from_module:
                continue
            m = next(m for m in self.modules if m['name'] == u.module)
            if not m['eligible']:
                continue
            cands.append((prio, u))
        cands.sort(key=lambda t: t[0])
        return [u for _, u in cands]

    def token_provided(self, tok, from_module, provided_globals):
        """True if tok is already provided: for a module-local reference, by a
        selected unit in the SAME module; for a cross-module/program reference,
        by a selected unit that exports it.  (Local labels such as .L.str are
        per-module and must never satisfy another module's reference.)"""
        if from_module is not None:
            u = self.unit_by_sym_mod.get((from_module, tok))
            if u is not None:
                return u.selected
        return tok in provided_globals

    def run(self):
        work = []
        for tok in self.prog_ids:
            if tok.startswith('.L') or tok in self.prog_defs:
                continue
            work.append((tok, None))
        provided_globals = set()
        while work:
            tok, from_mod = work.pop()
            if self.token_provided(tok, from_mod, provided_globals):
                continue
            cands = self.resolve_token(tok, from_mod)
            if not cands:
                continue
            # choose the first candidate that is not yet selected
            u = None
            for c in cands:
                if not c.selected:
                    u = c
                    break
            if u is None:
                continue
            u.selected = True
            provided_globals |= u.exports
            for r in u.refs:
                if r not in u.defs:
                    work.append((r, u.module))

    def emit(self):
        chunks = []
        paths = []
        for m in self.modules:
            if not any(u.selected for u in m['units']):
                continue
            paths.append(m['path'])
            out_lines = []
            for idx, raw in enumerate(m['lines']):
                u = m['owner'][idx]
                if u is not None:
                    # Section switches must be preserved even when the unit
                    # owning them is dropped: later selected units may inherit
                    # the section state established inside this unit's span.
                    if u.selected or SECTION_RE.match(raw):
                        out_lines.append(raw)
                    continue
                s = raw.strip()
                if not s or s.startswith('.') or s.startswith('#') or \
                        s.startswith(';'):
                    if s.startswith('.'):
                        out_lines.append(raw)
                # stray non-directive module lines are dropped (warned above)
            text = '\n'.join(out_lines)
            if text and not text.endswith('\n'):
                text += '\n'
            text = localize(text, '.L__vsa_lc_%s' % m['name'])
            chunks.append(text)
        return chunks, paths

    def emit_whole_modules(self):
        """Old whole-module selection (--no-trim)."""
        mods = []
        for name in MODULE_ORDER:
            if name == 'printf_float_stub':
                continue
            if name == 'stdio_float':
                p = self.args.stdio_float
                if not self.need_float:
                    continue
            else:
                p = os.path.join(self.args.modules_dir, name + '.s')
            if not os.path.exists(p):
                continue
            ids, defined, exports, _ = parse_asm(p)
            mods.append({'name': name, 'path': p, 'ids': ids,
                         'defined': defined, 'exports': exports})
        if os.path.exists(self.args.softfloat):
            ids, defs, exports, _ = parse_asm(self.args.softfloat)
            mods.append({'name': 'softfloat', 'path': self.args.softfloat,
                         'ids': ids, 'defined': defs, 'exports': exports})
        prog_ids = set()
        defined = set()
        for path in self.prog_paths:
            ids, defs, exports, _ = parse_asm(path)
            prog_ids |= ids
            defined |= defs
        selected = []
        refs = set(prog_ids)
        changed = True
        while changed:
            changed = False
            for m in mods:
                if any(s['name'] == m['name'] for s in selected):
                    continue
                if (m['exports'] & refs) - defined:
                    selected.append(m)
                    defined |= m['defined']
                    refs |= m['ids']
                    changed = True
        # if float printf not requested but something still asks for
        # vsa_emit_float, fall back to the stub
        if not self.need_float and 'vsa_emit_float' in refs - defined:
            p = self.args.printf_float_stub
            if os.path.exists(p):
                ids, defs, exports, _ = parse_asm(p)
                mods.append({'name': 'printf_float_stub', 'path': p,
                             'ids': ids, 'defined': defs, 'exports': exports})
                if (exports & refs) - defined:
                    selected.append(mods[-1])
        chunks = []
        paths = []
        for m in selected:
            paths.append(m['path'])
            text = open(m['path'], encoding='utf-8').read()
            if m['name'] != 'softfloat':
                text = localize(text, '.L__vsa_lc_%s' % m['name'])
            if not text.endswith('\n'):
                text += '\n'
            chunks.append(text)
        return chunks, paths


def main():
    here = os.path.dirname(os.path.abspath(__file__))
    ap = argparse.ArgumentParser()
    ap.add_argument('--modules-dir', default=os.path.join(here, 'libc_rt'))
    ap.add_argument('--softfloat',
                    default=os.path.join(here, 'softfloat_rt.s'))
    ap.add_argument('--stdio-float',
                    default=os.path.join(here, 'libc_rt', 'stdio_float.s'))
    ap.add_argument('--printf-float-stub',
                    default=os.path.join(here, 'libc_rt', 'stdio_float_stub.s'))
    ap.add_argument('--no-trim', action='store_true',
                    help='whole-module closure instead of function-level trim')
    ap.add_argument('--out', default=None)
    ap.add_argument('--print', action='store_true', dest='show')
    ap.add_argument('inputs', nargs='+')
    args = ap.parse_args()

    lk = Linker(args, args.inputs)
    lk.build()
    if args.no_trim:
        chunks, paths = lk.emit_whole_modules()
    else:
        lk.run()
        chunks, paths = lk.emit()

    if args.show:
        names = [os.path.splitext(os.path.basename(p))[0] for p in paths]
        print('runtime modules: ' + (' '.join(names) if names else '(none)'),
              file=sys.stderr)

    if args.out:
        data = ''.join(chunks)
        if args.out == '-':
            sys.stdout.write(data)
        else:
            open(args.out, 'w', encoding='utf-8').write(data)
    else:
        for p in paths:
            print(p)


if __name__ == '__main__':
    main()
