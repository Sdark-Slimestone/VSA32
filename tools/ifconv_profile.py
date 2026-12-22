#!/usr/bin/env python3
"""Map emulator --pc-profile output to compiler if-conversion profile.

Usage: python3 tools/ifconv_profile.py <all.s> <pc_profile> <out_profile>
The all.s must be the if-conversion-off (-vsa32-disable-ifconv) build of the
same program; branch PCs are mapped to (function, conditional-branch ordinal).
"""
import sys, bisect
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import vsa

def main():
    if len(sys.argv) != 4:
        print(__doc__, file=sys.stderr); sys.exit(2)
    sfile, pfile, ofile = map(Path, sys.argv[1:4])
    text = sfile.read_text(errors='ignore')
    _, laddr, _, bundles = vsa.assemble(text, base=vsa.BASE, pack=False, width=128, win_pair=True)
    code_end = vsa.BASE + len(bundles) * 16
    funcs = {}
    for name, addr in laddr.items():
        if name.startswith('.') or name.startswith('__L') or addr >= code_end:
            continue
        if name.endswith('$win'):
            name = name[:-4]
        funcs.setdefault(name, addr)
    func_list = sorted((addr, name) for name, addr in funcs.items())
    faddrs = [a for a, _ in func_list]
    branches = []
    for bi, entries in enumerate(bundles):
        for e in entries:
            if e['cls'] == 'B' and e['mn'] in vsa.BR:
                pc = (vsa.BASE + bi * 16) & 0xFFFFFFFF
                idx = bisect.bisect_right(faddrs, pc) - 1
                fn = func_list[idx][1] if idx >= 0 else '?'
                branches.append((pc, fn))
                break
    byfn = {}
    for pc, fn in branches:
        byfn.setdefault(fn, []).append(pc)
    ordmap = {}
    for fn, pcs in byfn.items():
        for i, pc in enumerate(sorted(pcs)):
            ordmap[pc] = (fn, i)
    prof = {}
    for line in pfile.read_text().splitlines():
        p = line.split()
        if len(p) not in (4, 6): continue
        pc = int(p[0], 16)
        if pc in ordmap:
            vals = tuple(int(x) for x in p[1:4])
            if len(p) == 6:
                vals = (vals[0], vals[1], vals[2], int(p[4]), int(p[5]))
            else:
                vals = (vals[0], vals[1], vals[2], 0, 0)
            prof[ordmap[pc]] = vals
    with ofile.open('w') as f:
        for (fn, idx), vals in sorted(prof.items()):
            taken, total, mispred, tmispred, ntmispred = vals
            f.write(f'{fn} {idx} {taken} {total} {mispred} {tmispred} {ntmispred}\n')
    print(f'{sfile}: branches={len(branches)}, profiled={len(prof)} -> {ofile}')
if __name__ == '__main__':
    main()
