#!/usr/bin/env python3
"""Concatenate VSA32 asm files from separate translation units.

Per file (except the first, which is crt0.s), rename every *local* symbol
(any defined label that is not declared .globl/.weak/.global) and every
file-local .L* label to a unique name, so that multiple TUs can be joined
into a single flat asm source without label collisions.

usage: join_asm.py <out.s> <file0.s> [file1.s ...]
"""
import re
import sys

LABEL_RE = re.compile(r'^([A-Za-z_.$][A-Za-z0-9_.$]*)\s*:')
GLOBAL_RE = re.compile(r'^\s*\.(?:globl|global|weak)\s+(.*)$')
IDENT_CH = r'A-Za-z0-9_.$'


def localize(text, idx):
    defined = set()
    globals_ = set()
    for line in text.splitlines():
        code = line.split('#', 1)[0].strip()
        if not code:
            continue
        m = LABEL_RE.match(code)
        if m:
            defined.add(m.group(1))
        m = GLOBAL_RE.match(code)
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
            new = '.L__vsa_f%d__L_%s' % (idx, name[2:])
        else:
            new = '.L__vsa_f%d__S_%s' % (idx, name)
        rename[name] = new
    if not rename:
        return text
    # longest first so that a shorter name cannot clobber a longer one
    names = sorted(rename, key=len, reverse=True)
    pat = re.compile(r'(?<![%s])(%s)(?![%s])' %
                     (IDENT_CH, '|'.join(re.escape(n) for n in names), IDENT_CH))
    return pat.sub(lambda m: rename[m.group(1)], text)


def main():
    out_path = sys.argv[1]
    parts = []
    for idx, path in enumerate(sys.argv[2:]):
        text = open(path, encoding='utf-8').read()
        if idx != 0:
            text = localize(text, idx)
        parts.append(text)
        if not text.endswith('\n'):
            parts.append('\n')
    open(out_path, 'w', encoding='utf-8').write(''.join(parts))


if __name__ == '__main__':
    main()
