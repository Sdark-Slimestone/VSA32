#!/usr/bin/env python3
"""Run the VSA32-128 predication A/B matrix and emit CSV + Markdown tables.

Input: binaries built by run_predication_eval.sh under --outroot:
  bench_<name>_<variant>/all.bin (+ all.s)
  test_<name>_<variant>.bin (+ .test.s)
  kernel_<name>_<variant>.bin (+ .test.s)
Variants: on, off (ifconv off); benches also off_all (ifconv+predlogic+boollower
off) and threshold variants onearm0/onearm4/onearm5/cold3, nopredlogic, nobool.

For every binary the timing model is run across:
  mem profile sram/ysyx, branch model ideal/static/real/calibrated,
  pipe 5/6 x branch-resolve ex/mem.
Results are parsed from cycles/stats/timing_cycles/branch lines (C emulator).
"""
import argparse
import csv
import os
import re
import subprocess
import sys

WS_DEFAULT = '/mnt/c/Users/sdark01/Documents/deepseek-harness/default-workspace/vliw'
EMU = '/home/sdark/vsa32/emu/vsa32/vsa32'
VSA = '/home/sdark/vsa32/tools'
PY_SIM = VSA + '/vsa.py'

BENCH_PROFILE = {'coremark': 'coremark', 'microbench': 'microbench',
                 'dhrystone': 'dhrystone'}
PIPES = [(5, 'ex'), (5, 'mem'), (6, 'ex'), (6, 'mem')]
MODELS = ['ideal', 'static', 'real', 'calibrated']
MEMS = ['sram', 'ysyx']


def run_cmd(cmd, timeout=600):
    p = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                       text=True, timeout=timeout)
    return p.returncode, p.stdout


def parse_timing(text):
    d = {}
    m = re.search(r'^cycles=(\d+)\s+exit=(-?\d+)\s+halted=(\d+)\s+error=(\d+)',
                  text, re.M)
    if not m:
        return None
    d['cycles'] = int(m.group(1))
    d['exit'] = int(m.group(2))
    d['halted'] = int(m.group(3))
    d['error'] = int(m.group(4))
    for line, prefix in (('stats:', ''), ('timing_cycles:', 'stall_'),
                         ('branch:', 'br_')):
        mm = re.search(r'^' + re.escape(line) + r' (.*)$', text, re.M)
        if not mm:
            continue
        for k, v in re.findall(r'(\w+)=([-\d.]+)', mm.group(1)):
            try:
                d[prefix + k] = int(v)
            except ValueError:
                d[prefix + k] = float(v)
    return d


def timing_cmd(binp, mem, model, profile, pipe, resolve):
    return [EMU, '--width', '128', binp, '--max', '100000000', '--timing',
            '--stats', '--mem-profile', mem, '--branch-model', model,
            '--branch-profile', profile, '--pipe', str(pipe),
            '--branch-resolve', resolve]


def python_cmd(binp, mem, model, profile, pipe, resolve):
    return ['python3', 'vsa.py', 'run', binp, '--width', '128', '--max',
            '100000000', '--timing', '--stats', '--mem-profile', mem,
            '--branch-model', model, '--branch-profile', profile,
            '--pipe', str(pipe), '--branch-resolve', resolve]


def static_bundles(asm_path):
    try:
        sys.path.insert(0, os.path.join(WS_DEFAULT, 'bench'))
        import pack_analyze
        r = pack_analyze.analyze(asm_path)
        return r.get('bundles'), r.get('lanes')
    except Exception:
        return None, None


def collect(outroot, benches, tests, kernels, extra=True, py_sample=False):
    rows = []
    pychecks = []

    def run_config(group, name, variant, binp, asm_path, image_path,
                   mem, model, pipe, resolve, profile):
        rc, out = run_cmd(timing_cmd(binp, mem, model, profile, pipe, resolve))
        d = parse_timing(out)
        if d is None:
            print('FAIL parse %s %s %s: %s' % (name, variant, model, out[:200]))
            return None
        sb, sl = static_bundles(asm_path)
        row = {
            'group': group, 'name': name, 'variant': variant, 'mem': mem,
            'model': model, 'profile': profile, 'pipe': pipe,
            'resolve': resolve,
            'cycles': d.get('cycles'),
            'base': d.get('stall_base'), 'fetch': d.get('stall_fetch'),
            'loaduse': d.get('stall_loaduse'),
            'muldiv': d.get('stall_muldiv'),
            'serialize': d.get('stall_serialize'),
            'other': d.get('stall_other'),
            'memport': d.get('stall_memport'),
            'stall_mova': d.get('stall_mova'),
            'branch_cycles': d.get('stall_branch'),
            'redirect': d.get('stall_redirect'),
            'bundles': d.get('bundles'), 'lanes': d.get('lanes'),
            'avg': d.get('avg'), 'bcc': d.get('bcc'),
            'jal': d.get('jal'), 'jalr': d.get('jalr'),
            'taken': d.get('taken'), 'guarded': d.get('guarded'),
            'guarded_nop': d.get('guarded_nop'),
            'pcmp': d.get('pcmp'), 'psel': d.get('psel'), 'pop': d.get('pop'),
            'loads': d.get('loads'), 'stores': d.get('stores'),
            'mova_ops': d.get('mova'),
            'mispred': d.get('br_mispred'), 'flush': d.get('br_flush'),
            'bcc_n': d.get('br_bcc_n'), 'bcc_dir': d.get('br_bcc_dir'),
            'bcc_tgt': d.get('br_bcc_tgt'), 'bcc_tot': d.get('br_bcc_tot'),
            'ret_n': d.get('br_ret_n'), 'ret_tot': d.get('br_ret_tot'),
            'ind_n': d.get('br_ind_n'), 'ind_tot': d.get('br_ind_tot'),
            'jal_tot': d.get('br_jal_tot'),
            'lc_hit': d.get('br_lc_hit'), 'lc_ok': d.get('br_lc_ok'),
            'lc_upd': d.get('br_lc_upd'),
            'static_bundles': sb, 'static_lanes': sl,
            'image_bytes': os.path.getsize(image_path) if os.path.exists(image_path) else None,
            'exit': d.get('exit'), 'halted': d.get('halted'),
            'error': d.get('error'),
        }
        rows.append(row)
        if py_sample:
            rp, outp = run_cmd(python_cmd(binp, mem, model, profile, pipe,
                                          resolve), timeout=1800)
            dp = parse_timing(outp)
            ok = False
            if dp is not None:
                keys = ['cycles', 'bundles', 'guarded', 'guarded_nop', 'pcmp',
                        'psel', 'pop', 'bcc', 'mispred', 'flush',
                        'stall_base', 'stall_loaduse', 'stall_muldiv',
                        'stall_serialize', 'stall_memport', 'stall_mova',
                        'stall_branch', 'stall_redirect']
                diffs = [k for k in keys if row.get(k) != dp.get(k)]
                ok = not diffs
                pychecks.append((group, name, variant, mem, model, pipe,
                                 resolve, ok, diffs))
            else:
                pychecks.append((group, name, variant, mem, model, pipe,
                                 resolve, False, ['parse']))
        return row

    # ---- main matrix: on / off (+ off_all for benches)
    for b in benches:
        for variant in ('on', 'off', 'off_all'):
            if variant == 'off_all':
                binp = os.path.join(outroot, 'bench_%s_%s' % (b, variant),
                                    'all.bin')
                if not os.path.exists(binp):
                    continue
            for mem in MEMS:
                for model in MODELS:
                    for pipe, resolve in PIPES:
                        stub = 'bench_%s_%s' % (b, variant)
                        binp = os.path.join(outroot, stub, 'all.bin')
                        asm = os.path.join(outroot, stub, 'all.s')
                        if not os.path.exists(binp):
                            continue
                        run_config('bench', b, variant, binp, asm, binp,
                                   mem, model, pipe, resolve,
                                   BENCH_PROFILE.get(b, 'generic'))
    for group, names, prefix in (('test', tests, 'test_'),
                                 ('kernel', kernels, 'kernel_')):
        for n in names:
            for variant in ('on', 'off'):
                stem = os.path.join(outroot, '%s%s_%s' % (prefix, n, variant))
                binp = stem + '.bin'
                asm = stem + '.test.s'
                if not os.path.exists(binp):
                    continue
                for mem in MEMS:
                    for model in MODELS:
                        for pipe, resolve in PIPES:
                            run_config(group, n, variant, binp, asm, binp,
                                       mem, model, pipe, resolve, 'generic')

    # ---- extra variants for benches (threshold / pass-level scans)
    if extra:
        extras = ['onearm0', 'onearm4', 'onearm5', 'cold3',
                  'nopredlogic', 'nobool']
        for b in benches:
            for variant in extras:
                stub = 'bench_%s_%s' % (b, variant)
                binp = os.path.join(outroot, stub, 'all.bin')
                asm = os.path.join(outroot, stub, 'all.s')
                if not os.path.exists(binp):
                    continue
                for mem in ('sram', 'ysyx'):
                    for model in ('real', 'calibrated'):
                        run_config('bench_extra', b, variant, binp, asm, binp,
                                   mem, model, 5, 'ex',
                                   BENCH_PROFILE.get(b, 'generic'))
    return rows, pychecks


def idx(rows, group, name, variant, mem, model, pipe, resolve):
    for r in rows:
        if (r['group'] == group and r['name'] == name and
                r['variant'] == variant and r['mem'] == mem and
                r['model'] == model and r['pipe'] == pipe and
                r['resolve'] == resolve):
            return r
    return None


def pct(a, b):
    if a is None or b is None or a == 0:
        return 'n/a'
    return '%+.2f%%' % (100.0 * (b - a) / a)


def fmt(v):
    return '-' if v is None else str(v)


def write_csv(rows, path):
    keys = ['group', 'name', 'variant', 'mem', 'model', 'profile', 'pipe',
            'resolve', 'cycles', 'base', 'fetch', 'loaduse', 'muldiv',
            'serialize', 'other', 'memport', 'stall_mova', 'branch_cycles',
            'redirect', 'bundles', 'lanes', 'avg', 'bcc', 'jal', 'jalr',
            'taken', 'guarded', 'guarded_nop', 'pcmp', 'psel', 'pop', 'loads',
            'stores', 'mova_ops', 'mispred', 'flush', 'bcc_n', 'bcc_dir',
            'bcc_tgt', 'bcc_tot', 'ret_n', 'ret_tot', 'ind_n', 'ind_tot',
            'jal_tot', 'lc_hit', 'lc_ok', 'lc_upd', 'static_bundles',
            'static_lanes', 'image_bytes', 'exit', 'halted', 'error']
    with open(path, 'w', newline='') as f:
        w = csv.DictWriter(f, fieldnames=keys, extrasaction='ignore')
        w.writeheader()
        for r in rows:
            w.writerow(r)


def table_main(out, rows, benches, mem, model, pipe, resolve):
    out.append('### 主 A/B（%s，%d 级 %s 解析，%s 分支模型）' % (mem, pipe,
                                                     resolve, model))
    out.append('')
    out.append('| 基准 | 谓词 | cycles | Δ%(关 vs 开) | bundles | bcc | 误预测 | 清空拍 | '
               'guarded 真 | guarded 白槽 | pcmp | psel | pop | 静态包 | 字节 |')
    out.append('|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|'
               '---:|---:|---:|')
    for b in benches:
        on = idx(rows, 'bench', b, 'on', mem, model, pipe, resolve)
        off = idx(rows, 'bench', b, 'off', mem, model, pipe, resolve)
        if not on or not off:
            continue
        for tag, r, base in (('开', on, on), ('关', off, on)):
            out.append('| %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s '
                       '| %s | %s | %s | %s |' % (
                           b, tag, r['cycles'],
                           pct(base['cycles'], r['cycles']) if tag == '关' else '-',
                           r['bundles'], r['bcc'], r['mispred'], r['flush'],
                           r['guarded'], r['guarded_nop'], r['pcmp'], r['psel'],
                           r['pop'], fmt(r['static_bundles']),
                           fmt(r['image_bytes'])))
    out.append('')


def table_grid(out, rows, benches, mem):
    out.append('### 净收益网格：cycles Δ%%（开 vs 关；负值=谓词化省，正值=谓词化亏）'
               ' mem=%s' % mem)
    out.append('')
    out.append('| 基准 | 分支模型 | 5E | 5M | 6E | 6M |')
    out.append('|---|---|---:|---:|---:|---:|')
    for b in benches:
        for model in MODELS:
            cells = []
            for pipe, resolve in PIPES:
                on = idx(rows, 'bench', b, 'on', mem, model, pipe, resolve)
                off = idx(rows, 'bench', b, 'off', mem, model, pipe, resolve)
                cells.append(pct(off['cycles'], on['cycles']) if on and off else '-')
            out.append('| %s | %s | %s |' % (b, model, ' | '.join(cells)))
    out.append('')


def table_tests(out, rows, group, names, title, mem, model, pipe, resolve):
    out.append('### %s（%s，%d 级 %s，%s 分支模型）' % (title, mem, pipe,
                                                resolve, model))
    out.append('')
    out.append('| 测试 | 谓词 | cycles | Δ%(关 vs 开) | bundles | bcc | 误预测 | 清空拍 | '
               'guarded 真 | guarded 白槽 | pcmp | psel | pop | 静态包 |')
    out.append('|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|'
               '---:|---:|')
    for n in names:
        on = idx(rows, group, n, 'on', mem, model, pipe, resolve)
        off = idx(rows, group, n, 'off', mem, model, pipe, resolve)
        if not on or not off:
            continue
        for tag, r in (('开', on), ('关', off)):
            out.append('| %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s '
                       '| %s | %s | %s |' % (
                           n, tag, r['cycles'],
                           pct(on['cycles'], r['cycles']) if tag == '关' else '-',
                           r['bundles'], r['bcc'], r['mispred'], r['flush'],
                           r['guarded'], r['guarded_nop'], r['pcmp'], r['psel'],
                           r['pop'], fmt(r['static_bundles'])))
    out.append('')


def table_extra(out, rows, benches, mem, model):
    out.append('### 阈值/分 pass 扫描（%s，5E，%s；cycles 及相对 on 的 Δ%%）'
               % (mem, model))
    out.append('')
    out.append('| 基准 | on | off | onearm0 | onearm4 | onearm5 | cold3 | '
               'no-predlogic | no-boollower |')
    out.append('|---|---:|---:|---:|---:|---:|---:|---:|---:|')
    for b in benches:
        base = idx(rows, 'bench', b, 'on', mem, model, 5, 'ex')
        if not base:
            continue
        cells = []
        for v in ('off', 'onearm0', 'onearm4', 'onearm5', 'cold3',
                  'nopredlogic', 'nobool'):
            grp = 'bench' if v == 'off' else 'bench_extra'
            r = idx(rows, grp, b, v, mem, model, 5, 'ex')
            cells.append(('- (%s)' % r['cycles']) if r and v == 'off' else
                         (pct(base['cycles'], r['cycles']) if r else '-'))
        out.append('| %s | %s | %s |' % (b, base['cycles'], ' | '.join(cells)))
    out.append('')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--outroot', default='/home/sdark/pred128_eval')
    ap.add_argument('--ws', default=WS_DEFAULT)
    ap.add_argument('--benches', default='coremark microbench dhrystone')
    ap.add_argument('--tests', default='c_pred c_pred2 c_ifconv3 c_ifconv4 c_swp5')
    ap.add_argument('--kernels', default='pred_classes')
    ap.add_argument('--no-extra', action='store_true')
    ap.add_argument('--py-sample', action='store_true')
    ap.add_argument('--csv', default=None)
    ap.add_argument('--md', default=None)
    args = ap.parse_args()
    benches = args.benches.split()
    tests = args.tests.split()
    kernels = args.kernels.split()
    rows, pychecks = collect(args.outroot, benches, tests, kernels,
                             extra=not args.no_extra, py_sample=args.py_sample)
    csvp = args.csv or os.path.join(args.outroot, 'predication_raw.csv')
    mdp = args.md or os.path.join(args.outroot, 'predication_summary.md')
    write_csv(rows, csvp)
    out = ['# VSA32-128 谓词化 A/B 结果（自动生成）', '']
    out.append('数据源：`%s`（C 仿真器 `--timing --stats`）；原始行在 `%s`。'
               % (args.outroot, csvp))
    out.append('')
    for mem in ('sram', 'ysyx'):
        for model in ('real', 'calibrated'):
            table_main(out, rows, benches, mem, model, 5, 'ex')
    for mem in ('sram', 'ysyx'):
        table_grid(out, rows, benches, mem)
    table_tests(out, rows, 'test', tests, '代表性 C 测试 A/B', 'sram', 'real',
                5, 'ex')
    table_tests(out, rows, 'test', tests, '代表性 C 测试 A/B', 'ysyx', 'real',
                5, 'ex')
    table_tests(out, rows, 'kernel', kernels, '分类微内核 A/B', 'sram', 'real',
                5, 'ex')
    table_tests(out, rows, 'kernel', kernels, '分类微内核 A/B', 'ysyx', 'calibrated',
                5, 'ex')
    table_extra(out, rows, benches, 'sram', 'real')
    table_extra(out, rows, benches, 'ysyx', 'calibrated')
    if pychecks:
        bad = [c for c in pychecks if not c[7]]
        out.append('### C/Python 对拍抽样')
        out.append('')
        out.append('共 %d 组，一致 %d 组，不一致 %d 组。' % (
            len(pychecks), len(pychecks) - len(bad), len(bad)))
        for c in pychecks:
            out.append('- %s %s/%s %s %s pipe=%s resolve=%s : %s%s' % (
                c[0], c[1], c[2], c[3], c[4], c[5], c[6],
                'OK' if c[7] else 'MISMATCH', '' if c[7] else ' ' + str(c[8])))
        out.append('')
    with open(mdp, 'w') as f:
        f.write('\n'.join(out) + '\n')
    print('rows=%d csv=%s md=%s' % (len(rows), csvp, mdp))
    if pychecks and any(not c[7] for c in pychecks):
        print('PYTHON MISMATCH', file=sys.stderr)
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
