#!/usr/bin/env python3
"""比较 VSA32 benchmark 的静态指令统计与动态 --stats 计数。

用法（在 WSL 里）：
  python3 vliw/bench/bench_stats.py coremark dhrystone microbench
  python3 vliw/bench/bench_stats.py --save-baseline coremark dhrystone microbench
  python3 vliw/bench/bench_stats.py --current-dir /home/sdark/bench --baseline-dir /home/sdark/baseline_bench coremark

当前产物默认: /home/sdark/bench_<name>/{all.bin,all.s}
基线快照默认: /home/sdark/baseline_bench/<name>/{all.bin,all.s}
（--save-baseline 把当前 all.bin/all.s 复制到基线目录，供下一轮对比。）
"""
import argparse
import os
import re
import shutil
import subprocess
import sys

EMU = os.environ.get('VSA_EMU', '/home/sdark/vsa32/emu/vsa32/vsa32')

STATIC_KEYS = ['bundles', 'lanes', 'ipb', 'single', 'single_pct', 'guarded',
               'pcmp.r', 'pcmp.i', 'psel', 'pop', 'branches']
DYN_KEYS = ['bundles', 'lanes', 'avg', 'bcc', 'jal', 'jalr', 'taken', 'guarded',
            'guarded_nop', 'pcmp', 'psel', 'pop', 'win', 'loads', 'stores', 'mova']


def static_stats(s_path):
    if not os.path.exists(s_path):
        return {k: None for k in STATIC_KEYS}
    text = open(s_path, encoding='utf-8', errors='replace').read().splitlines()
    guarded = pcmp_r = pcmp_i = psel = pop = branches = 0
    for raw in text:
        line = raw.split('#', 1)[0].strip()
        if not line or line.startswith('.'):
            continue
        if re.search(r'\? !?p[0-9]', line):
            guarded += 1
        pcmp_r += len(re.findall(r'\bpcmp\.r\b', line))
        pcmp_i += len(re.findall(r'\bpcmp\.i\b', line))
        psel += len(re.findall(r'\bpsel\b', line))
        pop += len(re.findall(r'\b(?:andp|orp|xorp|andnp|ornp|notp|movp)\b', line))
        if re.match(r'^(?:B[0-3]:\s*)?(?:beq|bne|blt|bge|bltu|bgeu|jal|jalr)\b', line):
            branches += 1
    stats = {'guarded': guarded, 'pcmp.r': pcmp_r, 'pcmp.i': pcmp_i,
             'psel': psel, 'pop': pop, 'branches': branches}
    try:
        here = os.path.dirname(os.path.abspath(__file__))
        if here not in sys.path:
            sys.path.insert(0, here)
        import pack_analyze as pa
        r = pa.analyze(s_path)
        stats.update({
            'bundles': r['bundles'], 'lanes': r['lanes'], 'ipb': r['ipb'],
            'single': r['singles'],
            'single_pct': (100.0 * r['singles'] / r['bundles'])
                          if r['bundles'] else 0.0,
        })
    except Exception:
        pass
    return stats


def dyn_stats(bin_path):
    if not os.path.exists(bin_path):
        return None
    p = subprocess.run([EMU, bin_path, '--stats'], stdout=subprocess.PIPE,
                       stderr=subprocess.STDOUT, text=True, timeout=600)
    out = p.stdout
    res = {}
    m = re.search(r'^cycles=(\d+)', out, re.M)
    if m:
        res['cycles'] = int(m.group(1))
    m = re.search(r'^stats: (.*)$', out, re.M)
    if m:
        for tok in m.group(1).split():
            if '=' not in tok:
                continue
            k, v = tok.split('=', 1)
            res[k] = float(v) if k == 'avg' else int(v)
    return res


def fmt_num(k, v):
    if v is None:
        return '-'
    if k in ('avg', 'ipb'):
        return '%.2f' % v
    if k == 'single_pct':
        return '%.1f%%' % v
    return str(v)


def fmt_delta(k, cur, base):
    if cur is None or base is None:
        return ''
    d = cur - base
    if k in ('avg', 'ipb'):
        return '%+.2f' % d
    if k == 'single_pct':
        return '%+.1fpp' % d
    return '%+d' % d


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('names', nargs='+')
    ap.add_argument('--current-dir', default='/home/sdark/bench')
    ap.add_argument('--baseline-dir', default='/home/sdark/baseline_bench')
    ap.add_argument('--save-baseline', action='store_true')
    args = ap.parse_args()
    for name in args.names:
        cur_dir = os.path.join(args.current_dir + '_' + name)
        old_dir = os.path.join(args.baseline_dir, name)
        if args.save_baseline:
            os.makedirs(old_dir, exist_ok=True)
            for f in ('all.bin', 'all.s', 'all.lst'):
                src = os.path.join(cur_dir, f)
                if os.path.exists(src):
                    shutil.copy(src, os.path.join(old_dir, f))
            print('%s: baseline saved to %s' % (name, old_dir))
            continue
        cur_s = static_stats(os.path.join(cur_dir, 'all.s'))
        old_s = static_stats(os.path.join(old_dir, 'all.s'))
        cur_d = dyn_stats(os.path.join(cur_dir, 'all.bin'))
        old_d = dyn_stats(os.path.join(old_dir, 'all.bin'))
        print('===== %s =====' % name)
        print('static  : %-14s %12s %12s %12s' % ('metric', 'baseline', 'current', 'delta'))
        for k in STATIC_KEYS:
            print('          %-14s %12s %12s %12s' % (
                k, fmt_num(k, old_s.get(k)), fmt_num(k, cur_s.get(k)),
                fmt_delta(k, cur_s.get(k), old_s.get(k))))
        if cur_d is None:
            print('  (no current all.bin)')
            continue
        print('dynamic : %-14s %12s %12s %12s' % ('metric', 'baseline', 'current', 'delta'))
        for k in ['cycles'] + DYN_KEYS:
            print('          %-14s %12s %12s %12s' % (
                k, fmt_num(k, (old_d or {}).get(k)), fmt_num(k, cur_d.get(k)),
                fmt_delta(k, cur_d.get(k), (old_d or {}).get(k))))


if __name__ == '__main__':
    main()
