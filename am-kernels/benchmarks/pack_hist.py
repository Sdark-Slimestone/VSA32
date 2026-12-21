#!/usr/bin/env python3
import re, sys, collections
for name in sys.argv[1:]:
    path = '/home/sdark/bench_%s/all.lst' % name
    try:
        lines = open(path, encoding='utf-8', errors='replace').read().splitlines()
    except FileNotFoundError:
        continue
    hist = collections.Counter()
    total = 0
    for ln in lines:
        s = ln.strip()
        if not re.match(r'^[0-9a-fA-F]{8}:', s):
            continue
        body = s.split(':', 1)[1].strip()
        toks = re.findall(r'[BPX][0-9]=', body)
        n = len(toks)
        if n == 0:
            continue
        hist[n] += 1
        total += 1
    avg = sum(k * v for k, v in hist.items()) / total if total else 0
    parts = ' '.join('%d条:%d(%.0f%%)' % (k, hist[k], 100.0 * hist[k] / total) for k in sorted(hist))
    print('%-10s bundles=%d avg_lanes=%.2f  %s' % (name, total, avg, parts))
