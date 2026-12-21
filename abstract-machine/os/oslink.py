#!/usr/bin/env python3
"""oslink.py -- concatenating "linker" for VSA32 explicit-bundle assembly.

The VSA32 toolchain has no ELF linker: programs are one big vsa.py assembly
file.  This script merges multiple llc / hand-written .s files into one:

  * every non-global label (e.g. .LBB0_1, .L.str, static function names) is
    renamed with a per-file prefix so translation units cannot collide;
  * when several files define the same global symbol, one definition is kept
    (a strong definition wins over weak ones; otherwise the first one) and the
    losing weak definitions are renamed to dead labels;
  * like a real linker script, input *sections* are grouped by name: all code
    sections are emitted first (file order), then data sections sorted by
    name (so RT-Thread's ".rti_fn.0 .. .rti_fn.6.end" init tables are laid
    out in level order and "FSymTab" is contiguous).  Within one section the
    input file order is preserved;
  * string literals and comments are never rewritten.

Usage: oslink.py out.s in1.s in2.s ...
"""
import re
import sys

LABEL_RE = re.compile(r'^([A-Za-z_.$][A-Za-z0-9_.$]*)\s*:')
GLOBAL_RE = re.compile(r'^\s*\.(?:globl|global|weak)\s+(.*)$')
WEAK_RE = re.compile(r'^\s*\.weak\s+(.*)$')
SECTION_RE = re.compile(r'^\s*\.(?:section|pushsection)\s+([^,\s]+)')
TEXT_RE = re.compile(r'^\s*\.text\s*$')
DATA_RE = re.compile(r'^\s*\.(?:data|rodata|bss|sdata|sbss)\s*$')

# sections that are toolchain metadata, not loadable content
META_SECTIONS = ('.llvm_addrsig', '.note.gnu-stack', '.comment', '.attribute',
                 '.debug', '.eh_frame', '.llvm.module.flags', '.ident')


def strip_quoted_lines(text):
    """Yield (line, code) where code has comments/strings blanked for scanning."""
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
        yield line, ''.join(res)


def scan(text):
    defined = []
    globals_ = set()
    weak = set()
    for _, code in strip_quoted_lines(text):
        m = LABEL_RE.match(code)
        if m:
            defined.append(m.group(1))
        m = GLOBAL_RE.match(code)
        if m:
            for name in m.group(1).split(','):
                name = name.strip()
                if name:
                    globals_.add(name)
        m = WEAK_RE.match(code)
        if m:
            for name in m.group(1).split(','):
                name = name.strip()
                if name:
                    weak.add(name)
    return defined, globals_, weak


def rename_in_line(line, rename, pat):
    if not rename:
        return line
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


def canon_section(name):
    name = name.strip().strip('"')
    low = name.lower()
    if low.startswith('.text'):
        return '.text'
    return name


def main():
    if len(sys.argv) < 3:
        sys.stderr.write(__doc__)
        return 1
    out_path = sys.argv[1]
    inputs = sys.argv[2:]
    mods = []
    for path in inputs:
        text = open(path, encoding='utf-8').read()
        defined, globals_, weak = scan(text)
        mods.append({'path': path, 'text': text, 'defined': defined,
                     'globals': globals_, 'weak': weak,
                     'exports': set(defined) & globals_})

    # Decide ownership of duplicated global symbols.
    all_defs = {}
    for idx, m in enumerate(mods):
        for s in m['exports']:
            all_defs.setdefault(s, []).append(idx)
    drop = set()  # (idx, sym) definitions to rename away
    for s, idxs in all_defs.items():
        if len(idxs) == 1:
            continue
        strong = [i for i in idxs if s not in mods[i]['weak']]
        keep = strong[0] if strong else idxs[0]
        for i in idxs:
            if i != keep:
                drop.add((i, s))

    # Per-file label localization + section splitting.
    sections = {}      # section name -> list of [lines] (file order preserved)
    section_order = []  # first-seen order
    for idx, m in enumerate(mods):
        rename = {}
        prefix = '__L%d_' % idx
        dead_defs = set()
        for name in m['defined']:
            if name in m['exports']:
                if (idx, name) in drop:
                    dead_defs.add(name)
                continue
            rename[name] = prefix + name
        pat = re.compile(r'(?<![A-Za-z0-9_.$])(?:' +
                         '|'.join(re.escape(n) for n in
                                  sorted(rename, key=len, reverse=True)) +
                         r')(?![A-Za-z0-9_.$])') if rename else None
        dead_pat = re.compile(r'(?<![A-Za-z0-9_.$])(?:' +
                              '|'.join(re.escape(n) for n in
                                       sorted(dead_defs, key=len, reverse=True)) +
                              r')(?![A-Za-z0-9_.$])') if dead_defs else None
        cur = '.text'
        buf = []
        in_meta = False

        def flush():
            nonlocal buf
            if buf and not in_meta:
                sections.setdefault(cur, []).append(buf)
                if cur not in section_order:
                    section_order.append(cur)
            buf = []

        for line, code in strip_quoted_lines(m['text']):
            newline = rename_in_line(line, rename, pat)
            if dead_defs:
                lm = re.match(r'^(\s*)([A-Za-z_.$][A-Za-z0-9_.$]*)(\s*:)', newline)
                if lm and lm.group(2) in dead_defs:
                    dname = lm.group(2)
                    newline = (lm.group(1) + prefix + 'dead_' + dname +
                               lm.group(3) + newline[lm.end():])
                elif newline.lstrip().startswith('.'):
                    newline = dead_pat.sub(lambda mm2: prefix + 'dead_' + mm2.group(0), newline)
            mm = SECTION_RE.match(code)
            if mm:
                nm = mm.group(1).strip('"')
                nlow = nm.lower()
                if any(nlow.startswith(k) or k in nlow
                       for k in META_SECTIONS):
                    flush()
                    in_meta = True
                    continue
                flush()
                in_meta = False
                cur = canon_section(nm)
                continue
            if TEXT_RE.match(code):
                flush()
                in_meta = False
                cur = '.text'
                continue
            if DATA_RE.match(code):
                flush()
                in_meta = False
                cur = code.strip().split()[0]
                continue
            if in_meta:
                continue
            buf.append(newline)
        flush()

    def is_text(name):
        return 'text' in name.lower()

    text_secs = [s for s in section_order if is_text(s)]
    data_secs = sorted(s for s in section_order if not is_text(s))
    out = []
    for name in text_secs:
        out.append('.section %s' % name)
        for lines in sections[name]:
            out.extend(lines)
    for name in data_secs:
        out.append('.section %s' % name)
        for lines in sections[name]:
            out.extend(lines)
    open(out_path, 'w', encoding='utf-8').write('\n'.join(out) + '\n')
    dropped = sorted(s for _, s in drop)
    if dropped:
        sys.stderr.write('oslink: dropped duplicate weak defs: %s\n' %
                         ' '.join(dropped))
    return 0


if __name__ == '__main__':
    sys.exit(main())
