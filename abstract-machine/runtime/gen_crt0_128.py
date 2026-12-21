#!/usr/bin/env python3
"""Generate runtime/crt0_128.s from runtime/crt0.s.

VSA32-128 keeps the same crt0 logic but:
  * virtual-window handler advances EPC by 16 (one 16B package) instead of 32;
  * explicit bundle lines that exceed the 128-bit resource limits (B>2, P>1 or
    X>1) are split into consecutive bundles in a dependency-safe order.
Only the exact lines below need splitting; the generated file is checked in.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, 'crt0.s')
DST = os.path.join(HERE, 'crt0_128.s')

# Exact crt0.s line -> replacement block (without trailing newline).
REPL = {
    'sw i1, 76(o0) | psel o2, o1, g0, p1 | psel o3, o1, g0, p2':
        'sw i1, 76(o0) | psel o2, o1, g0, p1\npsel o3, o1, g0, p2',
    'addi o3, g0, 0 | addi o4, g0, 8 | sw o2, 144(o0)':
        'addi o3, g0, 0 | addi o4, g0, 8\nsw o2, 144(o0)',
    'addi o3, g0, 0 | addi o4, g0, 8 | addi o1, i0, 0':
        'addi o3, g0, 0 | addi o4, g0, 8\naddi o1, i0, 0',
    'addi o1, g0, 7 | lb o2, 64(o0) | lw i0, 72(o0)':
        'addi o1, g0, 7 | lb o2, 64(o0)\nlw i0, 72(o0)',
}

def main():
    out = []
    for line in open(SRC, encoding='utf-8').read().splitlines():
        if line.strip() == 'addi o1, o1, 32':
            out.append('addi o1, o1, 16')
        elif line.strip() in REPL:
            out.extend(REPL[line.strip()].splitlines())
        else:
            out.append(line)
    text = '\n'.join(out) + '\n'
    if '--stdout' in sys.argv:
        sys.stdout.write(text)
        return
    open(DST, 'w', encoding='utf-8').write(text)
    print('wrote %s (%d lines)' % (DST, len(out)))

if __name__ == '__main__':
    main()
