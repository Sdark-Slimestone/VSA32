#!/usr/bin/env python3
"""Static single-instruction-bundle attribution for VSA32 explicit-bundle asm.

Parses the joined `all.s` (one bundle per line, lanes separated by `|`) and
reports, per benchmark:
  * bundle occupancy histogram (lanes per bundle) and static IPB
  * for single-lane ("1-lane") bundles: the mnemonic category of the lone
    instruction (coarse buckets + detailed subgroup), as count and % of all
    bundles and % of all single-lane bundles
  * per-function single-lane / total bundle counts (top N functions)

Usage:
  python3 pack_analyze.py [--dir /home/sdark] [--top N] [--json out.json]
                          [--detail] name [name ...]
Names default to coremark dhrystone microbench if omitted.
"""
import argparse
import collections
import json
import os
import re
import sys

LABEL_RE = re.compile(r'^([A-Za-z_.$][A-Za-z0-9_.$]*)\s*:\s*(.*)$')
TYPE_RE = re.compile(r'^\s*\.type\s+([A-Za-z_.$][A-Za-z0-9_.$]*)\s*,\s*@function')
SECTION_RE = re.compile(r'^\s*\.section\s+([^,\s]+)')

ALU_OPS = set('''add sub xor or and sll slt sltu srl sra addi xori ori andi
slti sltiu slli srli srai lui auipc auipc_hi addi_lo mv li not neg seqz
snez sltz sgtz'''.split())
LD_OPS = set('lb lbu lh lhu lw lbu_ lw_'.split())
ST_OPS = set('sb sh sw'.split())
MUL_OPS = set('mul mulh mulhu div divu rem remu'.split())
BR_OPS = set('beq bne blt bge bltu bgeu beqz bnez blez bgez bltz bgtz'.split())
JMP_OPS = set('j jr tail nop'.split())
XCTRL_OPS = set('srrd srwr rot wait sys eret bap eap'.split())
APB_OPS = set('mova mova_sx pfstrm pfend'.split())
WIN_OPS = set('win'.split())
PSEL_OPS = set('psel psel_n'.split())
POP_OPS = set('andp orp xorp andnp ornp notp movp'.split())

COARSE_ORDER = ['win', 'branch/jump/ret', 'load', 'store', 'mul/div',
                'barrier(xctrl)', 'apb', 'pcmp/psel/pop', 'alu', 'other']
DETAIL_ORDER = ['win', 'br', 'jmp', 'call', 'ret', 'load', 'store',
                'mul/div', 'srrd/srwr', 'rot', 'wait/sys/eret', 'apb',
                'pcmp', 'psel', 'pop', 'alu', 'other']


def clean(line):
    """Strip '#'/';' comments outside double-quoted strings."""
    out = []
    i, n = 0, len(line)
    inq = False
    while i < n:
        c = line[i]
        if inq:
            out.append(c)
            if c == '\\' and i + 1 < n:
                out.append(line[i + 1])
                i += 2
                continue
            if c == '"':
                inq = False
            i += 1
            continue
        if c == '"':
            inq = True
            out.append(c)
            i += 1
            continue
        if c == '#' or c == ';':
            break
        out.append(c)
        i += 1
    return ''.join(out)


def classify_lane(lane):
    """Return (coarse, detail) for one lane text."""
    tok = lane.strip().split(None, 1)
    if not tok:
        return 'other', 'other'
    mn = tok[0].lower()
    rest = tok[1].lower() if len(tok) > 1 else ''
    if mn in WIN_OPS:
        return 'win', 'win'
    if mn in BR_OPS:
        return 'branch/jump/ret', 'br'
    if mn in JMP_OPS:
        if mn == 'nop':
            return 'alu', 'alu'
        return 'branch/jump/ret', 'jmp'
    if mn == 'jal' or mn == 'call':
        # rd is first operand; rd == zero -> plain jump
        rd = rest.split(',', 1)[0].strip() if rest else ''
        if mn == 'call' or (rd and rd not in ('r0', 'g0', 'x0') and not rd.startswith('zero')):
            return 'branch/jump/ret', 'call'
        return 'branch/jump/ret', 'jmp'
    if mn == 'jalr':
        rd = rest.split(',', 1)[0].strip() if rest else ''
        if not rd or rd in ('r0', 'g0', 'x0'):
            # jalr zero, ra/o7/r15, 0  -> return
            ops = [o.strip() for o in rest.split(',')]
            if len(ops) >= 2 and ops[1] in ('ra', 'o7', 'r15', 'x15'):
                return 'branch/jump/ret', 'ret'
            return 'branch/jump/ret', 'jmp'
        return 'branch/jump/ret', 'call'
    if mn in ('ret', 'ret_void', 'ret_nw', 'ret_nw_void'):
        return 'branch/jump/ret', 'ret'
    if mn in LD_OPS:
        return 'load', 'load'
    if mn in ST_OPS:
        return 'store', 'store'
    if mn in MUL_OPS:
        return 'mul/div', 'mul/div'
    if mn in ('srrd', 'srwr'):
        return 'barrier(xctrl)', 'srrd/srwr'
    if mn == 'rot':
        return 'barrier(xctrl)', 'rot'
    if mn in ('wait', 'sys', 'eret', 'bap', 'eap'):
        return 'barrier(xctrl)', 'wait/sys/eret'
    if mn in APB_OPS:
        return 'apb', 'apb'
    if mn in PSEL_OPS:
        return 'pcmp/psel/pop', 'psel'
    if mn in POP_OPS:
        return 'pcmp/psel/pop', 'pop'
    if mn.startswith('pcmp'):
        return 'pcmp/psel/pop', 'pcmp'
    if mn in ALU_OPS:
        return 'alu', 'alu'
    return 'other', 'other'


def analyze(path, top=15):
    text = open(path, encoding='utf-8', errors='replace').read()
    in_text = True
    cur_func = '<crt0/unknown>'
    pending_func = None
    hist = collections.Counter()
    single_coarse = collections.Counter()
    single_detail = collections.Counter()
    single_mn = collections.Counter()
    total_coarse = collections.Counter()
    total_detail = collections.Counter()
    func_bundles = collections.Counter()
    func_singles = collections.Counter()
    func_lanes = collections.Counter()
    func_cat = collections.defaultdict(collections.Counter)
    bundles = 0
    lanes_total = 0
    singles = 0

    for raw in text.splitlines():
        line = clean(raw).strip()
        if not line:
            continue
        # labels first (local labels like .L... start with '.', too)
        while True:
            m = LABEL_RE.match(line)
            if not m:
                break
            lbl = m.group(1)
            if lbl.upper() in ('B0', 'B1', 'B2', 'B3', 'P0', 'P1', 'X0', 'X1'):
                break
            if not lbl.startswith('.L'):
                cur_func = lbl
                pending_func = None
            elif pending_func and lbl == pending_func:
                cur_func = lbl
                pending_func = None
            line = m.group(2).strip()
        if not line:
            continue
        if line.startswith('.'):
            m = TYPE_RE.match(line)
            if m:
                pending_func = m.group(1)
                continue
            m = SECTION_RE.match(line)
            if m:
                name = m.group(1).strip('"').lower()
                if 'text' in name:
                    in_text = True
                elif any(k in name for k in ('data', 'bss', 'rodata', 'sbss', 'sdata', 'note', 'init_array')):
                    in_text = False
                continue
            low = line.split(None, 1)[0].lower()
            if low == '.text':
                in_text = True
            elif low in ('.data', '.rodata', '.bss', '.sbss', '.sdata'):
                in_text = False
            elif low == '.type':
                m = TYPE_RE.match(line)
                if m:
                    pending_func = m.group(1)
            continue
        if not in_text:
            continue
        parts = [p.strip() for p in line.split('|') if p.strip()]
        if not parts:
            continue
        bundles += 1
        lanes_total += len(parts)
        hist[len(parts)] += 1
        func_bundles[cur_func] += 1
        func_lanes[cur_func] += len(parts)
        for p in parts:
            c, d = classify_lane(p)
            total_coarse[c] += 1
            total_detail[d] += 1
        if len(parts) == 1:
            singles += 1
            func_singles[cur_func] += 1
            c, d = classify_lane(parts[0])
            single_coarse[c] += 1
            single_detail[d] += 1
            tok = parts[0].split(None, 1)
            single_mn[tok[0]] += 1
            func_cat[cur_func][c] += 1

    return {
        'path': path,
        'bundles': bundles,
        'lanes': lanes_total,
        'ipb': lanes_total / bundles if bundles else 0,
        'singles': singles,
        'hist': dict(sorted(hist.items())),
        'single_coarse': dict(single_coarse),
        'single_detail': dict(single_detail),
        'single_mn': dict(single_mn.most_common()),
        'total_coarse': dict(total_coarse),
        'total_detail': dict(total_detail),
        'func_bundles': dict(func_bundles),
        'func_singles': dict(func_singles),
        'func_lanes': dict(func_lanes),
        'func_cat': {k: dict(v) for k, v in func_cat.items()},
        'top_n': top,
    }


def pct(n, d):
    return 100.0 * n / d if d else 0.0


def report(name, r, detail=False, top=15):
    b = r['bundles']
    s = r['singles']
    print('===== %s =====' % name)
    print('bundles=%d lanes=%d staticIPB=%.2f  single-lane=%d (%.1f%% of bundles)' %
          (b, r['lanes'], r['ipb'], s, pct(s, b)))
    hist = r['hist']
    parts = ' '.join('%d:%d(%.0f%%)' % (k, v, pct(v, b)) for k, v in sorted(hist.items()))
    print('  occupancy: ' + parts)
    print('  single-lane coarse attribution (instructions in 1-lane bundles):')
    print('    %-18s %7s %9s %9s' % ('category', 'count', '%single', '%all'))
    for c in COARSE_ORDER:
        v = r['single_coarse'].get(c, 0)
        if v:
            print('    %-18s %7d %8.1f%% %8.1f%%' % (c, v, pct(v, s), pct(v, b)))
    print('    %-18s %7d %8.1f%% %8.1f%%' % ('TOTAL', s, 100.0 if s else 0, pct(s, b)))
    if detail:
        print('  single-lane detail attribution:')
        for c in DETAIL_ORDER:
            v = r['single_detail'].get(c, 0)
            if v:
                print('    %-18s %7d %8.1f%% %8.1f%%' % (c, v, pct(v, s), pct(v, b)))
        print('  top mnemonics in 1-lane bundles: ' +
              ' '.join('%s=%d' % (k, v) for k, v in list(r['single_mn'].items())[:16]))
    fb = collections.Counter(r['func_bundles'])
    fs = collections.Counter(r['func_singles'])
    fl = collections.Counter(r.get('func_lanes', {}))
    print('  functions: %d  top %d by single-lane bundles:' % (len(fb), top))
    print('    %-28s %8s %8s %8s  %s' % ('function', 'bundles', 'single', 'IPB', 'top single categories'))
    for fn, cnt in fs.most_common(top):
        tot = fb[fn]
        ipb = (fl[fn] / tot) if tot and fl.get(fn) else 0.0
        cats = r['func_cat'].get(fn, {})
        cats_s = ' '.join('%s=%d' % (k, v) for k, v in sorted(cats.items(), key=lambda kv: -kv[1])[:4])
        print('    %-28s %8d %8d %8.2f  %s' % (fn[:28], tot, cnt, ipb, cats_s))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('names', nargs='*')
    ap.add_argument('--dir', default='/home/sdark')
    ap.add_argument('--suffix', default='')
    ap.add_argument('--top', type=int, default=15)
    ap.add_argument('--detail', action='store_true')
    ap.add_argument('--json', default=None)
    args = ap.parse_args()
    names = args.names or ['coremark', 'dhrystone', 'microbench']
    out = {}
    for name in names:
        path = os.path.join(args.dir, 'bench_' + name + args.suffix, 'all.s')
        if not os.path.exists(path):
            print('%s: missing %s' % (name, path))
            continue
        r = analyze(path, top=args.top)
        out[name] = r
        report(name, r, detail=args.detail, top=args.top)
    if args.json:
        json.dump(out, open(args.json, 'w'), indent=1, sort_keys=True)
        print('wrote ' + args.json)


if __name__ == '__main__':
    main()
