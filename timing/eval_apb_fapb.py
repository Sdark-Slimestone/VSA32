#!/usr/bin/env python3
"""VSA32-128 APB fixed-flow / fapb evaluation (C emulator + optional Python).

Binaries are built by run_apb_fapb_eval.sh under --outroot:
  bench_<name>_off/all.bin      default (no prefetch pass changes)
  bench_<name>_pf/all.bin       -vsa32-prefetch-relaxed
  test_<name>_on/off.bin        c_prefetch*, c_swp3
  fapb_c_fapb_{micro,plain,auto}.bin
    micro: c_fapb default (16x16 row microprogram)
    plain: -DFAPB_PLAIN -vsa32-disable-prefetch (ordinary double loop)
    auto : -DFAPB_PLAIN -vsa32-prefetch-relaxed (auto fixed-flow stream)

Model: Elbrus-style main-priority arbitration.  On a shared port the main
pipeline's load/store never waits for prefetch (stall_memport == 0); prefetch
requests only use idle port cycles.  --pf-engine pipelined|serial changes only
how fast the engine fills the FIFO; --pf-port separate is the zero-interference
upper bound.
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

LATS = [1, 2, 4, 8, 16, 32, 48, 64]
PROFILES = ['sram', 'ysyx', 'psram', 'flash']
ENGINES = ['pipelined', 'serial']
PORTS = ['shared', 'separate']

ROW_FIELDS = [
    'group', 'name', 'variant', 'mem', 'engine', 'port', 'lat',
    'if_lat', 'load_lat', 'store_lat', 'pf_lat', 'branch_model',
    'profile', 'pipe', 'resolve',
    'cycles', 'exit', 'halted', 'error',
    'base', 'fetch', 'loaduse', 'muldiv', 'serialize', 'other',
    'memport', 'stall_mova', 'branch_cycles', 'redirect',
    'apb_refills', 'apb_full', 'apb_max_fifo', 'apb_aau_bp', 'apb_areas',
    'apb_requests', 'apb_bytes', 'apb_consumed', 'apb_underrun', 'apb_errors',
    'bundles', 'lanes', 'avg', 'bcc', 'jal', 'jalr', 'taken', 'guarded',
    'guarded_nop', 'pcmp', 'psel', 'pop', 'loads', 'stores', 'mova_ops',
    'br_mispred', 'br_flush', 'br_bcc_n', 'br_bcc_dir', 'br_bcc_tot',
    'br_jal_tot', 'br_ret_n', 'br_ret_tot', 'br_ind_n', 'br_ind_tot',
    'static_mova', 'static_bundles', 'image_bytes',
]


def run_cmd(cmd, timeout=1800):
    p = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                       text=True, timeout=timeout)
    return p.returncode, p.stdout


def num(v):
    if v.startswith('0x') or v.startswith('-0x'):
        return int(v, 16)
    try:
        return int(v)
    except ValueError:
        try:
            return float(v)
        except ValueError:
            return v


def parse(text):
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
                         ('apb:', 'apb_'), ('branch:', 'br_')):
        mm = re.search(r'^' + re.escape(line) + r'\s+(.*)$', text, re.M)
        if not mm:
            continue
        for k, v in re.findall(r'(\w+)=([-\w.]+)', mm.group(1)):
            d[prefix + k] = num(v)
    mm = re.search(r'^timing: (.*)$', text, re.M)
    if mm:
        for k, v in re.findall(r'(\w+)=([-\w.]+)', mm.group(1)):
            if k in ('pipe', 'if_lat', 'load_lat', 'store_lat', 'mul_lat',
                     'div_lat', 'pf_lat', 'lc_entries'):
                d[k] = int(v)
            else:
                d[k] = v
    return d


_MOVA_CACHE = {}
_BUNDLE_CACHE = {}


def count_static_mova(path):
    if path in _MOVA_CACHE:
        return _MOVA_CACHE[path]
    try:
        text = open(path, encoding='utf-8', errors='replace').read()
    except OSError:
        _MOVA_CACHE[path] = None
        return None
    n = 0
    for line in text.splitlines():
        line = line.split('#', 1)[0]
        n += len(re.findall(r'\bmova\b', line))
    _MOVA_CACHE[path] = n
    return n


def static_bundles(asm_path):
    if asm_path in _BUNDLE_CACHE:
        return _BUNDLE_CACHE[asm_path]
    try:
        sys.path.insert(0, os.path.join(WS_DEFAULT, 'bench'))
        import pack_analyze
        r = pack_analyze.analyze(asm_path)
        res = (r.get('bundles'), r.get('lanes'))
    except Exception:
        res = (None, None)
    _BUNDLE_CACHE[asm_path] = res
    return res


class Coll:
    def __init__(self, outroot):
        self.outroot = outroot
        self.rows = []
        self.index = {}
        self.failures = []
        self.pychecks = []

    def add(self, group, name, variant, binp, asm_path, mem, engine, port,
            lat, args, py=False):
        rc, out = run_cmd([EMU, '--width', '128', binp, '--max', '100000000',
                           '--timing', '--stats'] + args)
        d = parse(out)
        if d is None:
            self.failures.append((group, name, variant, mem, engine, port,
                                  lat, 'parse', out[:160]))
            return None
        sb, sl = static_bundles(asm_path)
        row = {
            'group': group, 'name': name, 'variant': variant, 'mem': mem,
            'engine': engine, 'port': port, 'lat': str(lat),
            'if_lat': d.get('if_lat'), 'load_lat': d.get('load_lat'),
            'store_lat': d.get('store_lat'), 'pf_lat': d.get('pf_lat'),
            'branch_model': d.get('branch_model'), 'profile': d.get('profile'),
            'pipe': d.get('pipe'), 'resolve': d.get('resolve'),
            'cycles': d.get('cycles'), 'exit': d.get('exit'),
            'halted': d.get('halted'), 'error': d.get('error'),
            'base': d.get('stall_base'), 'fetch': d.get('stall_fetch'),
            'loaduse': d.get('stall_loaduse'), 'muldiv': d.get('stall_muldiv'),
            'serialize': d.get('stall_serialize'), 'other': d.get('stall_other'),
            'memport': d.get('stall_memport'),
            'stall_mova': d.get('stall_mova'),
            'branch_cycles': d.get('stall_branch'),
            'redirect': d.get('stall_redirect'),
            'apb_refills': d.get('apb_refills'), 'apb_full': d.get('apb_full'),
            'apb_max_fifo': d.get('apb_max_fifo'),
            'apb_aau_bp': d.get('apb_aau_bp'),
            'apb_areas': d.get('apb_areas'),
            'apb_requests': d.get('apb_requests'),
            'apb_bytes': d.get('apb_bytes'),
            'apb_consumed': d.get('apb_consumed'),
            'apb_underrun': d.get('apb_underrun'),
            'apb_errors': d.get('apb_errors'),
            'bundles': d.get('bundles'), 'lanes': d.get('lanes'),
            'avg': d.get('avg'), 'bcc': d.get('bcc'), 'jal': d.get('jal'),
            'jalr': d.get('jalr'), 'taken': d.get('taken'),
            'guarded': d.get('guarded'), 'guarded_nop': d.get('guarded_nop'),
            'pcmp': d.get('pcmp'), 'psel': d.get('psel'), 'pop': d.get('pop'),
            'loads': d.get('loads'), 'stores': d.get('stores'),
            'mova_ops': d.get('mova'),
            'br_mispred': d.get('br_mispred'), 'br_flush': d.get('br_flush'),
            'br_bcc_n': d.get('br_bcc_n'), 'br_bcc_dir': d.get('br_bcc_dir'),
            'br_bcc_tot': d.get('br_bcc_tot'),
            'br_jal_tot': d.get('br_jal_tot'), 'br_ret_n': d.get('br_ret_n'),
            'br_ret_tot': d.get('br_ret_tot'), 'br_ind_n': d.get('br_ind_n'),
            'br_ind_tot': d.get('br_ind_tot'),
            'static_mova': count_static_mova(asm_path),
            'static_bundles': sb, 'static_lanes': sl,
            'image_bytes': os.path.getsize(binp) if os.path.exists(binp) else None,
        }
        self.rows.append(row)
        self.index[(group, name, variant, mem, engine, port, str(lat))] = row
        if d['exit'] != 0 or d['halted'] != 1 or d['error'] != 0:
            self.failures.append((group, name, variant, mem, engine, port,
                                  lat, 'run', 'exit=%s halted=%s error=%s' % (
                                      d['exit'], d['halted'], d['error'])))
        if py:
            rc2, pout = run_cmd(['python3', PY_SIM, 'run', binp, '--width', '128',
                                 '--max', '100000000', '--timing', '--stats'] + args)
            dp = parse(pout)
            if dp is None:
                self.pychecks.append((group, name, variant, mem, engine, port,
                                      lat, False, ['parse']))
            else:
                keys = ('cycles', 'exit', 'halted', 'error', 'stall_base',
                        'stall_fetch', 'stall_loaduse', 'stall_muldiv',
                        'stall_serialize', 'stall_other', 'stall_memport',
                        'stall_mova', 'stall_branch', 'stall_redirect',
                        'apb_refills', 'apb_full', 'apb_max_fifo', 'apb_aau_bp',
                        'apb_areas', 'apb_requests', 'apb_bytes',
                        'apb_consumed', 'apb_underrun', 'apb_errors',
                        'bundles', 'lanes', 'bcc', 'jal', 'jalr', 'taken',
                        'guarded', 'guarded_nop', 'pcmp', 'psel', 'pop',
                        'loads', 'stores', 'mova', 'br_mispred', 'br_flush',
                        'br_bcc_n', 'br_bcc_dir', 'br_bcc_tot', 'br_ret_tot',
                        'br_ind_tot')
                diffs = []
                for k in keys:
                    ck = d.get(k)
                    pk = dp.get(k)
                    if ck != pk:
                        diffs.append('%s:%r!=%r' % (k, ck, pk))
                self.pychecks.append((group, name, variant, mem, engine, port,
                                      lat, not diffs, diffs))
        return row

    def get(self, group, name, variant, mem, engine, port, lat):
        return self.index.get((group, name, variant, mem, engine, port,
                               str(lat)))


def pct(a, b):
    if a is None or b is None or a == 0:
        return '-'
    return '%+.2f%%' % (100.0 * (b - a) / a)


def v(r, k):
    if r is None:
        return '-'
    x = r.get(k)
    return '-' if x is None else str(x)


def diff(a, b):
    return '-' if a is None or b is None else b - a


def bench_paths(outroot, b, tag):
    d = os.path.join(outroot, 'bench_%s_%s' % (b, tag))
    return os.path.join(d, 'all.bin'), os.path.join(d, 'all.s')


def test_paths(outroot, t, tag):
    stem = os.path.join(outroot, 'test_%s_%s' % (t, tag))
    return stem + '.bin', stem + '.test.s'


def fapb_paths(outroot, tag):
    stem = os.path.join(outroot, 'fapb_c_fapb_%s' % tag)
    return stem + '.bin', stem + '.test.s'


def collect(outroot, benches, tests, extra_tests, py_sample):
    c = Coll(outroot)
    bm = {}
    for b in benches:
        bm[b] = {'off': bench_paths(outroot, b, 'off'),
                 'pf': bench_paths(outroot, b, 'pf')}
    tm = {}
    for t in tests:
        tm[t] = {'off': test_paths(outroot, t, 'off'),
                 'on': test_paths(outroot, t, 'on')}
    fm = {}
    for tag in ('micro', 'plain', 'auto', 'full'):
        fm[tag] = fapb_paths(outroot, tag)

    # ---- benchmarks: memory profiles (all engine/port combinations) --------
    for b in benches:
        for prof in PROFILES:
            common = ['--mem-profile', prof, '--branch-model', 'calibrated',
                      '--branch-profile', b]
            bp, asm = bm[b]['off']
            c.add('bench_prof', b, 'off', bp, asm, prof, 'pipelined',
                  'shared', '', common)
            for eng in ENGINES:
                for port in PORTS:
                    bp, asm = bm[b]['pf']
                    c.add('bench_prof', b, 'on', bp, asm, prof, eng, port, '',
                          common + ['--pf-engine', eng, '--pf-port', port])

    # ---- benchmarks: latency scan -----------------------------------------
    for b in benches:
        for L in LATS:
            S = max(1, L // 2)
            common = ['--mem-profile', 'sram', '--if-latency', '1',
                      '--load-latency', str(L), '--store-latency', str(S),
                      '--pf-latency', str(L), '--branch-model', 'calibrated',
                      '--branch-profile', b]
            bp, asm = bm[b]['off']
            c.add('bench_lat', b, 'off', bp, asm, 'scan', 'pipelined',
                  'shared', L, common)
            for eng in ENGINES:
                for port in PORTS:
                    bp, asm = bm[b]['pf']
                    c.add('bench_lat', b, 'on', bp, asm, 'scan', eng, port, L,
                          common + ['--pf-engine', eng, '--pf-port', port])

    # ---- C tests: latency scan + profile rows ------------------------------
    for t in tests:
        for L in LATS:
            S = max(1, L // 2)
            common = ['--mem-profile', 'sram', '--if-latency', '1',
                      '--load-latency', str(L), '--store-latency', str(S),
                      '--pf-latency', str(L), '--branch-model', 'real']
            bp, asm = tm[t]['off']
            c.add('test_lat', t, 'off', bp, asm, 'scan', 'pipelined',
                  'shared', L, common)
            for eng in ENGINES:
                for port in PORTS:
                    bp, asm = tm[t]['on']
                    c.add('test_lat', t, 'on', bp, asm, 'scan', eng, port, L,
                          common + ['--pf-engine', eng, '--pf-port', port])
        for prof in PROFILES:
            common = ['--mem-profile', prof, '--branch-model', 'real']
            bp, asm = tm[t]['off']
            c.add('test_prof', t, 'off', bp, asm, prof, 'pipelined',
                  'shared', '', common)
            for eng in ENGINES:
                for port in PORTS:
                    bp, asm = tm[t]['on']
                    c.add('test_prof', t, 'on', bp, asm, prof, eng, port, '',
                          common + ['--pf-engine', eng, '--pf-port', port])

    # ---- fapb variants: latency scan + profiles ----------------------------
    for tag in ('micro', 'plain', 'auto', 'full'):
        combos = [('pipelined', 'shared')] if tag == 'plain' else [
            (e, p) for e in ENGINES for p in PORTS]
        for L in LATS:
            S = max(1, L // 2)
            common = ['--mem-profile', 'sram', '--if-latency', '1',
                      '--load-latency', str(L), '--store-latency', str(S),
                      '--pf-latency', str(L), '--branch-model', 'real']
            bp, asm = fm[tag]
            for eng, port in combos:
                c.add('fapb_lat', 'c_fapb', tag, bp, asm, 'scan', eng, port,
                      L, common + ['--pf-engine', eng, '--pf-port', port])
        for prof in PROFILES:
            common = ['--mem-profile', prof, '--branch-model', 'real']
            bp, asm = fm[tag]
            for eng, port in combos:
                c.add('fapb_prof', 'c_fapb', tag, bp, asm, prof, eng, port, '',
                      common + ['--pf-engine', eng, '--pf-port', port])

    # ---- asm correctness/self-check tests (timing mode still exits 0) ------
    for nm, binp, src in extra_tests:
        for L in (1, 8, 16, 48):
            S = max(1, L // 2)
            common = ['--mem-profile', 'sram', '--if-latency', '1',
                      '--load-latency', str(L), '--store-latency', str(S),
                      '--pf-latency', str(L), '--branch-model', 'real',
                      '--pf-engine', 'pipelined', '--pf-port', 'shared']
            c.add('asm', nm, 'on', binp, src, 'scan', 'pipelined', 'shared',
                  L, common, py=False)

    # ---- C / Python cross-checks -------------------------------------------
    if py_sample:
        samples = []
        for b in benches:
            if b in bm:
                bp, asm = bm[b]['pf']
                samples.append(('bench', b, 'on', bp, asm, 'ysyx',
                                'pipelined', 'shared', '',
                                ['--mem-profile', 'ysyx', '--branch-model',
                                 'calibrated', '--branch-profile', b,
                                 '--pf-engine', 'pipelined', '--pf-port', 'shared']))
        if 'c_prefetch' in tm:
            bp, asm = tm['c_prefetch']['on']
            samples.append(('test', 'c_prefetch', 'on', bp, asm, 'scan',
                            'pipelined', 'shared', 8,
                            ['--mem-profile', 'sram', '--if-latency', '1',
                             '--load-latency', '8', '--store-latency', '4',
                             '--pf-latency', '8', '--branch-model', 'real',
                             '--pf-engine', 'pipelined', '--pf-port', 'shared']))
        bp, asm = fm['micro']
        samples.append(('fapb', 'c_fapb', 'micro', bp, asm, 'scan',
                        'pipelined', 'shared', 16,
                        ['--mem-profile', 'sram', '--if-latency', '1',
                         '--load-latency', '16', '--store-latency', '8',
                         '--pf-latency', '16', '--branch-model', 'real',
                         '--pf-engine', 'pipelined', '--pf-port', 'shared']))
        bp, asm = fm['auto']
        samples.append(('fapb', 'c_fapb', 'auto', bp, asm, 'scan',
                        'pipelined', 'shared', 16,
                        ['--mem-profile', 'sram', '--if-latency', '1',
                         '--load-latency', '16', '--store-latency', '8',
                         '--pf-latency', '16', '--branch-model', 'real',
                         '--pf-engine', 'pipelined', '--pf-port', 'shared']))
        for s in samples:
            c.add(*s, py=True)
    return c


def breakeven(c, group, name, variant, mem, engine, port, off_variant='off'):
    for L in LATS:
        on = c.get(group, name, variant, mem, engine, port, L)
        off = c.get(group, name, off_variant, mem, engine, port, L)
        if not on or not off:
            # off rows are recorded with pipelined/shared only
            off = c.get(group, name, off_variant, mem, 'pipelined', 'shared', L)
        if on and off and on['cycles'] < off['cycles']:
            return L
    return None


def summarize(c, outroot, args, outpath):
    o = []
    o.append('# VSA32-128 APB/fapb 补测结果（自动生成）')
    o.append('')
    o.append('数据源：`%s`（C 仿真器 `--timing --stats`）；原始行在 `%s`。'
             % (outroot, os.path.join(outroot, 'apb_raw.csv')))
    o.append('仲裁语义：共享端口主核优先，`stall_memport` 恒为 0；'
             '`pipelined/serial` 只影响预取队列填充速度；`separate` 为零干扰上界。')
    o.append('')

    o.append('## 1. 固定流预取：三基准 × 内存档（calibrated，pipelined/shared）')
    o.append('')
    o.append('| 基准 | 内存档 | 预取 | cycles | Δ% | base | loaduse | mova 停顿 | '
             'memport | requests | bytes | underrun | full | max_fifo |')
    o.append('|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|')
    for b in args.benches:
        for prof in PROFILES:
            off = c.get('bench_prof', b, 'off', prof, 'pipelined', 'shared', '')
            on = c.get('bench_prof', b, 'on', prof, 'pipelined', 'shared', '')
            o.append('| %s | %s | 关 | %s | - | %s | %s | %s | %s | %s | %s | %s | %s | %s |'
                     % (b, prof, v(off, 'cycles'), v(off, 'base'),
                        v(off, 'loaduse'), v(off, 'stall_mova'),
                        v(off, 'memport'), v(off, 'apb_requests'),
                        v(off, 'apb_bytes'), v(off, 'apb_underrun'),
                        v(off, 'apb_full'), v(off, 'apb_max_fifo')))
            o.append('| %s | %s | 开 | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s |'
                     % (b, prof, v(on, 'cycles'), pct(off['cycles'], on['cycles']),
                        v(on, 'base'), v(on, 'loaduse'), v(on, 'stall_mova'),
                        v(on, 'memport'), v(on, 'apb_requests'),
                        v(on, 'apb_bytes'), v(on, 'apb_underrun'),
                        v(on, 'apb_full'), v(on, 'apb_max_fifo')))
    o.append('')

    o.append('## 2. 引擎/端口/主核干扰分解（ysyx 默认档，calibrated）')
    o.append('')
    o.append('| 基准 | 关 | P/sep(上界) | P/shared | S/sep | S/shared | '
             '端口仲裁 P(sh-sep) | 引擎吞吐 sep(S-P) | memport | '
             'loaduse 关→开(P/sh) | mova P/sh | mova S/sh | mova S/sep |')
    o.append('|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|')
    for b in args.benches:
        g = lambda var, eng, port: c.get('bench_prof', b, var, 'ysyx', eng, port, '')
        off = g('off', 'pipelined', 'shared')
        psep = g('on', 'pipelined', 'separate')
        psh = g('on', 'pipelined', 'shared')
        ssep = g('on', 'serial', 'separate')
        ssh = g('on', 'serial', 'shared')
        o.append('| %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s |'
                 % (b, v(off, 'cycles'), v(psep, 'cycles'), v(psh, 'cycles'),
                    v(ssep, 'cycles'), v(ssh, 'cycles'),
                    diff(psh['cycles'] if psh else None,
                         psep['cycles'] if psep else None),
                    diff(psep['cycles'] if psep else None,
                         ssep['cycles'] if ssep else None),
                    v(psh, 'memport'),
                    '%s→%s' % (v(off, 'loaduse'), v(psh, 'loaduse')),
                    v(psh, 'stall_mova'), v(ssh, 'stall_mova'),
                    v(ssep, 'stall_mova')))
    o.append('')
    o.append('说明：`stall_memport` 在所有配置下为 0，即主核 load/store 不因预取多等；'
             '`loaduse` 的下降来自 load 被转换成 `mova`（不再占数据端口），不是仲裁让路。'
             '端口仲裁代价 = P/shared − P/separate（共享端口让预取数据晚到，表现为 '
             '`mova` 停顿/后续 loaduse 变化）；引擎吞吐代价 = S/separate − P/separate；'
             'S/shared 相对 S/separate 的差异仍属于端口仲裁。')
    o.append('')

    o.append('## 3. 固定流预取延迟扫描（if=1，store=max(1,L/2)，pf_lat=L；calibrated）')
    o.append('')
    o.append('| 基准 | L | 关 | P/shared | Δ% | S/shared | Δ% | P/separate | '
             'S/separate | loaduse 关→开(P/sh) | mova P/sh | requests | underrun |')
    o.append('|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|')
    for b in args.benches:
        for L in LATS:
            off = c.get('bench_lat', b, 'off', 'scan', 'pipelined', 'shared', L)
            psh = c.get('bench_lat', b, 'on', 'scan', 'pipelined', 'shared', L)
            ssh = c.get('bench_lat', b, 'on', 'scan', 'serial', 'shared', L)
            psep = c.get('bench_lat', b, 'on', 'scan', 'pipelined', 'separate', L)
            ssep = c.get('bench_lat', b, 'on', 'scan', 'serial', 'separate', L)
            o.append('| %s | %d | %s | %s | %s | %s | %s | %s | %s | %s→%s | %s | %s | %s |'
                     % (b, L, v(off, 'cycles'), v(psh, 'cycles'),
                        pct(off['cycles'], psh['cycles']) if off and psh else '-',
                        v(ssh, 'cycles'),
                        pct(off['cycles'], ssh['cycles']) if off and ssh else '-',
                        v(psep, 'cycles'), v(ssep, 'cycles'),
                        v(off, 'loaduse'), v(psh, 'loaduse'),
                        v(psh, 'stall_mova'), v(psh, 'apb_requests'),
                        v(psh, 'apb_underrun')))
    o.append('')

    o.append('## 4. 回本延迟点（on cycles < off cycles 的最小 L；≤64 内无则记未回本）')
    o.append('')
    o.append('| 对象 | P/shared | S/shared | P/separate | S/separate |')
    o.append('|---|---:|---:|---:|---:|')
    for b in args.benches:
        cells = []
        for eng, port in (('pipelined', 'shared'), ('serial', 'shared'),
                          ('pipelined', 'separate'), ('serial', 'separate')):
            L = breakeven(c, 'bench_lat', b, 'on', 'scan', eng, port)
            cells.append('L=%d' % L if L else '≤64 未回本')
        o.append('| bench/%s | %s |' % (b, ' | '.join(cells)))
    for t in args.tests:
        cells = []
        for eng, port in (('pipelined', 'shared'), ('serial', 'shared'),
                          ('pipelined', 'separate'), ('serial', 'separate')):
            L = breakeven(c, 'test_lat', t, 'on', 'scan', eng, port)
            cells.append('L=%d' % L if L else '≤64 未回本')
        o.append('| test/%s | %s |' % (t, ' | '.join(cells)))
    for tag, label in (('micro', 'c_fapb micro'), ('auto', 'c_fapb auto')):
        L = breakeven(c, 'fapb_lat', 'c_fapb', tag, 'scan', 'pipelined',
                      'shared', off_variant='plain')
        o.append('| %s vs plain | %s | - | - | - |'
                 % (label, ('L=%d' % L) if L else '≤64 未回本'))
    o.append('')

    o.append('## 5. 专项测试延迟扫描（cycles，real 分支）')
    o.append('')
    o.append('| 测试 | L | 关 | P/shared | Δ% | S/shared | P/separate | '
             'S/separate | mova P/sh | requests | bytes | underrun | full |')
    o.append('|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|')
    for t in args.tests:
        for L in LATS:
            off = c.get('test_lat', t, 'off', 'scan', 'pipelined', 'shared', L)
            psh = c.get('test_lat', t, 'on', 'scan', 'pipelined', 'shared', L)
            ssh = c.get('test_lat', t, 'on', 'scan', 'serial', 'shared', L)
            psep = c.get('test_lat', t, 'on', 'scan', 'pipelined', 'separate', L)
            ssep = c.get('test_lat', t, 'on', 'scan', 'serial', 'separate', L)
            o.append('| %s | %d | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s |'
                     % (t, L, v(off, 'cycles'), v(psh, 'cycles'),
                        pct(off['cycles'], psh['cycles']) if off and psh else '-',
                        v(ssh, 'cycles'), v(psep, 'cycles'), v(ssep, 'cycles'),
                        v(psh, 'stall_mova'), v(psh, 'apb_requests'),
                        v(psh, 'apb_bytes'), v(psh, 'apb_underrun'),
                        v(psh, 'apb_full')))
    o.append('')

    o.append('## 6. fapb 微程序对比（c_fapb：16×16 行预取微程序 vs 普通读 vs 自动固定流）')
    o.append('')
    o.append('| 变体 | L | cycles | Δ% vs plain | base | loaduse | mova 停顿 | '
             'requests | bytes | consumed | underrun | aau_bp | full | bundles | '
             '静态 mova |')
    o.append('|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|')
    for tag in ('plain', 'micro', 'auto'):
        for L in LATS:
            r = c.get('fapb_lat', 'c_fapb', tag, 'scan', 'pipelined', 'shared', L)
            plain = c.get('fapb_lat', 'c_fapb', 'plain', 'scan', 'pipelined',
                          'shared', L)
            d = '-' if tag == 'plain' else (
                pct(plain['cycles'], r['cycles']) if plain and r else '-')
            o.append('| %s | %d | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s |'
                     % (tag, L, v(r, 'cycles'), d, v(r, 'base'),
                        v(r, 'loaduse'), v(r, 'stall_mova'),
                        v(r, 'apb_requests'), v(r, 'apb_bytes'),
                        v(r, 'apb_consumed'), v(r, 'apb_underrun'),
                        v(r, 'apb_aau_bp'), v(r, 'apb_full'), v(r, 'bundles'),
                        v(r, 'static_mova')))
    o.append('')
    o.append('fapb 引擎/端口对比（ysyx 默认档，real 分支）：')
    o.append('')
    o.append('| 变体 | 配置 | cycles | base | loaduse | mova 停顿 | memport | '
             'requests | bytes | consumed | aau_bp |')
    o.append('|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|')
    combos = [('plain', 'pipelined', 'shared')] + [
        (tag, e, p) for tag in ('micro', 'auto', 'full')
        for e in ENGINES for p in PORTS]
    for tag, eng, port in combos:
        r = c.get('fapb_prof', 'c_fapb', tag, 'ysyx', eng, port, '')
        o.append('| %s | %s/%s | %s | %s | %s | %s | %s | %s | %s | %s | %s |'
                 % (tag, eng[0].upper(), port, v(r, 'cycles'), v(r, 'base'),
                    v(r, 'loaduse'), v(r, 'stall_mova'), v(r, 'memport'),
                    v(r, 'apb_requests'), v(r, 'apb_bytes'),
                    v(r, 'apb_consumed'), v(r, 'apb_aau_bp')))
    o.append('')

    o.append('## 7. 正确性与 C/Python 对拍')
    o.append('')
    o.append('- 全部矩阵行 `exit=0 halted=1 error=0`：%s（失败 %d 条）'
             % ('是' if not c.failures else '否', len(c.failures)))
    for f in c.failures[:20]:
        o.append('  - FAIL %s' % (f,))
    if c.pychecks:
        bad = [x for x in c.pychecks if not x[7]]
        o.append('- C/Python 对拍：%d 组，一致 %d，不一致 %d。'
                 % (len(c.pychecks), len(c.pychecks) - len(bad), len(bad)))
        for x in c.pychecks:
            o.append('  - %s %s/%s mem=%s %s/%s L=%s: %s%s'
                     % (x[0], x[1], x[2], x[3], x[4], x[5], x[6],
                        'OK' if x[7] else 'MISMATCH',
                        '' if x[7] else ' ' + str(x[8])))
    o.append('')
    o.append('静态转换统计（编译产物里的 `mova` 条数）：')
    o.append('')
    o.append('| 对象 | 变体 | 静态 mova | 镜像字节 |')
    o.append('|---|---|---:|---:|')
    for b in args.benches:
        for tag in ('off', 'pf'):
            bp, asm = bench_paths(outroot, b, tag)
            o.append('| bench/%s | %s | %s | %s |'
                     % (b, tag, count_static_mova(asm),
                        os.path.getsize(bp) if os.path.exists(bp) else '-'))
    for t in args.tests:
        for tag in ('off', 'on'):
            bp, asm = test_paths(outroot, t, tag)
            o.append('| test/%s | %s | %s | %s |'
                     % (t, tag, count_static_mova(asm),
                        os.path.getsize(bp) if os.path.exists(bp) else '-'))
    for tag in ('micro', 'plain', 'auto', 'full'):
        bp, asm = fapb_paths(outroot, tag)
        o.append('| fapb/c_fapb | %s | %s | %s |'
                 % (tag, count_static_mova(asm),
                    os.path.getsize(bp) if os.path.exists(bp) else '-'))
    o.append('')
    with open(outpath, 'w', encoding='utf-8') as f:
        f.write('\n'.join(o) + '\n')


def write_csv(rows, path):
    with open(path, 'w', newline='', encoding='utf-8') as f:
        w = csv.DictWriter(f, fieldnames=ROW_FIELDS, extrasaction='ignore')
        w.writeheader()
        for r in rows:
            w.writerow(r)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--outroot', default='/home/sdark/apb128_eval')
    ap.add_argument('--ws', default=WS_DEFAULT)
    ap.add_argument('--benches', default='coremark microbench dhrystone')
    ap.add_argument('--tests', default='c_prefetch c_prefetch2 c_prefetch3 c_prefetch4 c_swp3')
    ap.add_argument('--py-sample', action='store_true')
    args = ap.parse_args()
    args.benches = args.benches.split()
    args.tests = args.tests.split()
    extra_tests = []
    for nm, bn, src in (
            ('test6_fapb', VSA + '/test128_test6.bin',
             VSA + '/tests/test6_fapb.s'),
            ('test7_apb32', VSA + '/test128_test7.bin',
             VSA + '/tests/test7_apb32.s'),
            ('test8_fapb_explicit', VSA + '/test128_test8.bin',
             VSA + '/tests/test8_fapb_explicit.vsa')):
        if os.path.exists(bn):
            extra_tests.append((nm, bn, src))
    c = collect(args.outroot, args.benches, args.tests, extra_tests,
                args.py_sample)
    csvp = os.path.join(args.outroot, 'apb_raw.csv')
    mdp = os.path.join(args.outroot, 'apb_summary.md')
    write_csv(c.rows, csvp)
    summarize(c, args.outroot, args, mdp)
    print('rows=%d csv=%s md=%s failures=%d' % (len(c.rows), csvp, mdp,
                                                len(c.failures)))
    if c.pychecks and any(not x[7] for x in c.pychecks):
        print('PYTHON MISMATCH', file=sys.stderr)
        return 1
    return 0 if not c.failures else 1


if __name__ == '__main__':
    sys.exit(main())
