#!/usr/bin/env python3
"""VSA32 bundle-fill report: static (trimmed) + dynamic --stats, before/after.

Usage (in WSL):
  python3 vliw/bench/pack_stats.py coremark dhrystone microbench
  python3 vliw/bench/pack_stats.py --baseline-dir /home/sdark/packfill_base \
      --current-dir /home/sdark coremark ...
  python3 vliw/bench/pack_stats.py --no-baseline coremark

Layouts:
  current  : <current-dir>/bench_<name>/{all.s,all.bin}
  baseline : <baseline-dir>/<name>/all.s  or  <baseline-dir>/bench_<name>/all.s
Static metrics come from pack_analyze.analyze(all.s): bundles (explicit-bundle
assembly lines), lanes, static IPB, single-lane bundle count/percent, coarse
single-lane attribution.  `bytes` is the flat image size (all.bin, code+data).
Dynamic metrics come from running the C emulator with --stats.
"""
import argparse
import collections
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import pack_analyze as pa  # noqa: E402

EMU = os.environ.get('VSA_EMU', '/home/sdark/vsa32/emu/vsa32/vsa32')
COARSE = ['win', 'branch/jump/ret', 'load', 'store', 'mul/div',
          'barrier(xctrl)', 'apb', 'pcmp/psel/pop', 'alu', 'other']
DYN_KEYS = ['bundles', 'lanes', 'avg', 'bcc', 'jal', 'jalr', 'taken', 'guarded',
            'guarded_nop', 'pcmp', 'psel', 'pop', 'win', 'loads', 'stores',
            'mova']


def static_info(dirpath):
    s_path = os.path.join(dirpath, 'all.s')
    b_path = os.path.join(dirpath, 'all.bin')
    if not os.path.exists(s_path):
        return None
    r = pa.analyze(s_path)
    r['bytes'] = os.path.getsize(b_path) if os.path.exists(b_path) else None
    r['single_pct'] = 100.0 * r['singles'] / r['bundles'] if r['bundles'] else 0.0
    return r


def dyn_info(dirpath):
    b_path = os.path.join(dirpath, 'all.bin')
    if not os.path.exists(b_path):
        return None
    try:
        p = subprocess.run([EMU, b_path, '--stats'], stdout=subprocess.PIPE,
                           stderr=subprocess.STDOUT, text=True, timeout=600)
    except Exception:
        return None
    out = p.stdout
    res = {}
    for m in __import__('re').finditer(r'^stats: (.*)$', out,
                                        __import__('re').M):
        for tok in m.group(1).split():
            if '=' in tok:
                k, v = tok.split('=', 1)
                res[k] = float(v) if k == 'avg' else int(v)
    m = __import__('re').search(r'^cycles=(\d+)', out, __import__('re').M)
    if m:
        res['cycles'] = int(m.group(1))
    return res


def find_baseline(base_dir, name):
    cands = [os.path.join(base_dir, name),
             os.path.join(base_dir, 'bench_' + name)]
    for c in cands:
        if os.path.exists(os.path.join(c, 'all.s')):
            return c
    return None


def fmt(k, v):
    if v is None:
        return '-'
    if k in ('ipb', 'single_pct') or k.endswith('avg'):
        return '%.2f' % v
    return str(v)


def delta(k, cur, base):
    if cur is None or base is None:
        return ''
    d = cur - base
    if k == 'ipb':
        return '%+.2f' % d
    if k == 'single_pct':
        return '%+.1fpp' % d
    if k.endswith('avg'):
        return '%+.2f' % d
    if base and isinstance(base, int):
        return '%+d (%+.1f%%)' % (d, 100.0 * d / base)
    return '%+d' % d


def report(name, cur_dir, base_dir, show_attr=True):
    cur = static_info(cur_dir)
    if cur is None:
        print('%s: missing %s/all.s' % (name, cur_dir))
        return
    base = static_info(base_dir) if base_dir else None
    cd = dyn_info(cur_dir)
    bd = dyn_info(base_dir) if base_dir else None
    print('===== %s =====' % name)
    rows = [
        ('bundles', cur['bundles'], base and base['bundles']),
        ('bytes', cur['bytes'], base and base['bytes']),
        ('lanes', cur['lanes'], base and base['lanes']),
        ('ipb', cur['ipb'], base and base['ipb']),
        ('single', cur['singles'], base and base['singles']),
        ('single_pct', cur['single_pct'], base and base['single_pct']),
    ]
    if cd:
        rows.append(('cycles', cd.get('cycles'), bd and bd.get('cycles')))
        for k in ['bundles', 'lanes', 'avg']:
            rows.append(('dyn_' + k, cd.get(k), bd and bd.get(k)))
    print('  metric            baseline        current        delta')
    for k, cv, bv in rows:
        print('  %-16s %14s %14s   %s' % (k, fmt(k, bv), fmt(k, cv),
                                         delta(k, cv, bv)))
    if cd:
        print('  dynamic detail: ' + ' '.join(
            '%s=%s' % (k, fmt(k, cd.get(k))) for k in DYN_KEYS if cd.get(k) is not None))
    if show_attr:
        print('  single-lane attribution: count (% of single-lane bundles)')
        print('    %-18s %16s %16s' % ('category', 'baseline', 'current'))
        for c in COARSE:
            cv = cur['single_coarse'].get(c, 0)
            bv = base['single_coarse'].get(c, 0) if base else None
            if cv == 0 and not bv:
                continue
            def cell(r, v):
                if r is None:
                    return '-'
                return '%d (%.1f%%)' % (v, 100.0 * v / r['singles'] if r['singles'] else 0)
            print('    %-18s %16s %16s' % (c, cell(base, bv), cell(cur, cv)))
        print('    %-18s %16s %16s' % (
            'total', cell(base, base['singles']) if base else '-',
            cell(cur, cur['singles'])))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('names', nargs='*')
    ap.add_argument('--current-dir', default='/home/sdark')
    ap.add_argument('--baseline-dir', default='/home/sdark/packfill_base')
    ap.add_argument('--no-baseline', action='store_true')
    ap.add_argument('--no-attr', action='store_true')
    args = ap.parse_args()
    names = args.names or ['coremark', 'dhrystone', 'microbench']
    for name in names:
        cur_dir = os.path.join(args.current_dir, 'bench_' + name)
        bdir = None
        if not args.no_baseline:
            bdir = find_baseline(args.baseline_dir, name)
        report(name, cur_dir, bdir, show_attr=not args.no_attr)


if __name__ == '__main__':
    main()
