#!/usr/bin/env python3
"""Pack a flat VSA32 asm file (one instruction per line) into explicit bundle
source (one bundle per line, lanes separated by ' | ') using vsa.py's scheduler.
Used offline to build runtime/crt0.s from hand-written flat handler asm.
"""
import os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
import vsa

LABEL_RE = re.compile(r'^([A-Za-z_.][A-Za-z0-9_.$]*)\s*:\s*(.*)$')


def pack_explicit(text):
    flat = []
    text_of = {}
    labels_at = {}
    lineno = 0
    for lineno, raw in enumerate(text.splitlines(), 1):
        code = raw.split('#', 1)[0].split(';', 1)[0].strip()
        if not code:
            continue
        while True:
            m = LABEL_RE.match(code)
            if not m:
                break
            lbl = m.group(1)
            if lbl.upper() in ('B0', 'B1', 'B2', 'B3', 'P0', 'P1', 'X0', 'X1'):
                break
            if lbl in labels_at:
                raise vsa.AsmError('line %d: duplicate label %r' % (lineno, lbl))
            labels_at[lbl] = len(flat)
            code = m.group(2).strip()
        if not code:
            continue
        if code.startswith('.'):
            raise vsa.AsmError('line %d: directive not supported in handler flat source: %r' % (lineno, code))
        if '|' in code:
            raise vsa.AsmError('line %d: flat source must be one instruction per line' % lineno)
        kind, res = vsa.parse_entry(code, lineno)
        if kind != 'one':
            raise vsa.AsmError('line %d: multi pseudo not supported in handler flat source: %r' % (lineno, code))
        if not res:
            continue  # nop
        for e in res:
            e['line'] = lineno
            flat.append(e)
            text_of[id(e)] = code.strip()
    n = len(flat)
    starts = {0}
    for p in labels_at.values():
        if 0 <= p < n:
            starts.add(p)
    for pos, e in enumerate(flat):
        if vsa.is_terminator(e) and pos + 1 < n:
            starts.add(pos + 1)
    starts = sorted(starts)
    out = []
    # labels at very beginning / between blocks are emitted when their index is reached
    # labels pointing past the end are emitted at the end.
    def emit_labels(pos):
        for lbl, p in sorted(labels_at.items(), key=lambda kw: (kw[1], kw[0])):
            if p == pos:
                out.append('%s:' % lbl)
    for si, s in enumerate(starts):
        end = starts[si + 1] if si + 1 < len(starts) else n
        if end <= s:
            continue
        emit_labels(s)
        block = flat[s:end]
        bundles = vsa.schedule_block(block)
        for b in bundles:
            segs = [text_of[id(e)] for e in b]
            out.append(' | '.join(segs))
    emit_labels(n)
    return '\n'.join(out) + '\n'


if __name__ == '__main__':
    src = sys.argv[1]
    dst = sys.argv[2]
    text = open(src, encoding='utf-8').read()
    open(dst, 'w', encoding='utf-8', newline='\n').write(pack_explicit(text))
