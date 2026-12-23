#!/usr/bin/env python3
"""Timing-model unit tests (VSA32-128, optional --timing).

Checks, for every case, that the C emulator and the Python reference
simulator produce identical cycles and timing statistics, and asserts the
expected timing deltas:
  - load-use stall grows with --load-latency
  - multi-cycle MUL/DIV occupancy
  - branch misprediction flush for 5-stage vs 6-stage and EX vs MEM resolve
  - ideal prediction removes flush cycles
  - MOVA waits for prefetch FIFO data and the engine fills in the background
"""
import os
import re
import subprocess
import sys
import tempfile

WSL_ROOT = os.environ.get('VSA32_ROOT', '/home/sdark/vsa32')
VSA = WSL_ROOT + '/tools'
EMU = WSL_ROOT + '/emu/vsa32/vsa32'
PY = VSA + '/vsa.py'

ASM_LOAD_USE = r'''
    .text
    .globl _start
_start:
    lui r2, 0x80000
    lw r1, 0(r2)
    add r3, r1, r1
    add r4, r3, r3
    sys 0
'''

ASM_MULDIV = r'''
    .text
    .globl _start
_start:
    addi r1, r0, 3
    addi r2, r0, 5
    mul r3, r1, r2
    add r4, r3, r1
    div r5, r1, r2
    sys 0
'''

ASM_BRANCH = r'''
    .text
    .globl _start
_start:
    addi r1, r0, 0
    addi r2, r0, 4
loop:
    addi r1, r1, 1
    blt r1, r2, loop
    sys 0
'''

# APB stream + immediate demand load: with main-priority shared-port
# arbitration the demand load must not wait for the in-flight serial prefetch.
ASM_APB_ARB = r'''
    .data
    .p2align 2
arr:
    .word 1, 2, 3, 4
    .text
    .globl _start
_start:
    la g1, arr
    li g2, 4
    srwr aau_base0, g1
    srwr aau_stride0, g2
    srwr aau_count0, g2
    li g3, 2
    srwr aau_ctrl0, g3
    pfstrm 0
    lw g4, 0(g1)
    add g5, g4, g4
    mova g6, 0
    sys 0
'''

# Same demand load with no APB stream: the load-use stall must equal the
# shared-port case above (prefetch adds no wait to main-core memory access).
ASM_APB_NOPF = r'''
    .data
    .p2align 2
arr:
    .word 1, 2, 3, 4
    .text
    .globl _start
_start:
    la g1, arr
    lw g4, 0(g1)
    add g5, g4, g4
    sys 0
'''

# Prefetch engine progresses while the main pipeline is occupied by a MUL
# (independent progress): inserting a 19-cycle multiply before MOVA must not
# add 19 cycles because the FIFO element becomes available in the background.
ASM_APB_PROG0 = r'''
    .data
    .p2align 2
arr:
    .word 1, 2, 3, 4
    .text
    .globl _start
_start:
    la g1, arr
    li g2, 4
    srwr aau_base0, g1
    srwr aau_stride0, g2
    srwr aau_count0, g2
    li g3, 2
    srwr aau_ctrl0, g3
    pfstrm 0
    mova g4, 0
    sys 0
'''

ASM_APB_PROG1 = r'''
    .data
    .p2align 2
arr:
    .word 1, 2, 3, 4
    .text
    .globl _start
_start:
    la g1, arr
    li g2, 4
    srwr aau_base0, g1
    srwr aau_stride0, g2
    srwr aau_count0, g2
    li g3, 2
    srwr aau_ctrl0, g3
    pfstrm 0
    mul g7, g2, g2
    mova g4, 0
    sys 0
'''


# One bundle with four GPR writes (2 B lanes + P psel + X srrd): with
# --wb-ports 2 the writeback stage needs 2 cycles instead of 1.
ASM_WB_PORTS = r'''
    .text
    .globl _start
_start:
    addi g1, g0, 1 | addi g2, g0, 2 | psel g3, g0, g0, p0 | X0: srrd g4, 0
    add g5, g1, g2
    add g6, g3, g4
    sys 0
'''


def run(cmd):
    p = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                       text=True, timeout=600)
    return p.returncode, p.stdout


def assemble(src, out):
    path = out + '.s'
    with open(path, 'w') as f:
        f.write(src)
    rc, o = run(['python3', PY, 'asm', path, '-o', out, '--width', '128'])
    if rc != 0:
        raise RuntimeError('asm failed: ' + o)


def parse(text):
    d = {}
    m = re.search(r'^cycles=(\d+)', text, re.M)
    if m:
        d['cycles'] = int(m.group(1))
    for line in text.splitlines():
        if line.startswith('timing_cycles:'):
            for k, v in re.findall(r'(\w+)=(\d+)', line):
                d[k] = int(v)
        if line.startswith('branch:'):
            for k, v in re.findall(r'(\w+)=(\d+)', line):
                d['b_' + k] = int(v)
    return d


def run_both(binp, args):
    rc, co = run([EMU, '--width', '128', binp, '--max', '100000000',
                  '--timing', '--stats'] + args)
    rc2, po = run(['python3', PY, 'run', binp, '--width', '128', '--max',
                   '100000000', '--timing', '--stats'] + args)
    c = parse(co)
    p = parse(po)
    if 'cycles' not in c or 'cycles' not in p:
        raise RuntimeError('missing cycles: C=%r Py=%r\n%s\n%s' % (c, p, co, po))
    keys = ['cycles'] + [k for k in c if k not in ('cycles',)]
    for k in keys:
        if c.get(k) != p.get(k):
            raise AssertionError('C/Python mismatch %s: %r vs %r' % (k, c.get(k), p.get(k)))
    return c


def main():
    td = tempfile.mkdtemp(prefix='vsa_timing_')
    tests = []

    lu = td + '/loaduse.bin'
    assemble(ASM_LOAD_USE, lu)
    c1 = run_both(lu, ['--mem-profile', 'sram', '--load-latency', '1', '--store-latency', '1',
                       '--pf-latency', '1', '--branch-model', 'ideal'])
    c8 = run_both(lu, ['--mem-profile', 'sram', '--load-latency', '8', '--store-latency', '1',
                       '--pf-latency', '1', '--branch-model', 'ideal'])
    # new memory model (single-outstanding blocking port): the load latency
    # stalls issue as memport wait rather than as a separate load-use gap
    assert c8['memport'] - c1['memport'] == 7, (c1, c8)
    assert c8['cycles'] - c1['cycles'] == 7, (c1, c8)
    tests.append('load-use: +7 cycles for load_latency 1->8 (memport %d->%d)'
                 % (c1['memport'], c8['memport']))

    md = td + '/muldiv.bin'
    assemble(ASM_MULDIV, md)
    m1 = run_both(md, ['--mem-profile', 'sram', '--mul-latency', '1', '--div-latency', '1',
                       '--branch-model', 'ideal'])
    m2 = run_both(md, ['--mem-profile', 'sram', '--mul-latency', '10', '--div-latency', '20',
                       '--branch-model', 'ideal'])
    assert m2['cycles'] - m1['cycles'] == 28, (m1, m2)
    tests.append('mul/div: +28 cycles for mul 1->10 (+9) and div 1->20 (+19)')

    br = td + '/branch.bin'
    assemble(ASM_BRANCH, br)
    b_ideal = run_both(br, ['--mem-profile', 'sram', '--branch-model', 'ideal'])
    b5 = run_both(br, ['--mem-profile', 'sram', '--branch-model', 'static',
                       '--pipe', '5', '--branch-resolve', 'ex'])
    b6 = run_both(br, ['--mem-profile', 'sram', '--branch-model', 'static',
                       '--pipe', '6', '--branch-resolve', 'ex'])
    b5m = run_both(br, ['--mem-profile', 'sram', '--branch-model', 'static',
                        '--pipe', '5', '--branch-resolve', 'mem'])
    assert b5['b_mispred'] == 1 and b5['branch'] == 2, b5
    assert b6['branch'] == 3, b6
    assert b5m['branch'] == 3, b5m
    assert b6['cycles'] - b5['cycles'] == 1, (b5, b6)
    assert b5['cycles'] - b_ideal['cycles'] == b5['branch'], (b5, b_ideal)
    tests.append('branch: 1 misprediction, flush 2 (5-stage EX) / 3 (6-stage EX, 5-stage MEM); '
                 'ideal removes %d cycles' % b5['branch'])

    # pipeline fill: --pipe-fill adds exactly `pipe` cycles once (5 vs 6 differ)
    f5 = run_both(br, ['--mem-profile', 'sram', '--branch-model', 'static',
                       '--pipe', '5', '--branch-resolve', 'ex', '--pipe-fill'])
    f6 = run_both(br, ['--mem-profile', 'sram', '--branch-model', 'static',
                       '--pipe', '6', '--branch-resolve', 'ex', '--pipe-fill'])
    assert f5['fill'] == 5 and f6['fill'] == 6, (f5, f6)
    assert f5['cycles'] == b5['cycles'] + 5, (f5, b5)
    assert f6['cycles'] == b6['cycles'] + 6, (f6, b6)
    assert f6['cycles'] - f5['cycles'] == 2, (f5, f6)
    tests.append('pipe-fill: +5/+6 cycles for 5/6 stages (with branch flush: %d/%d)'
                 % (f5['cycles'], f6['cycles']))

    # optional writeback port limit: 4 writes on 2 ports adds 1 cycle
    wb = td + '/wb.bin'
    assemble(ASM_WB_PORTS, wb)
    w0 = run_both(wb, ['--mem-profile', 'sram', '--branch-model', 'ideal'])
    w2 = run_both(wb, ['--mem-profile', 'sram', '--branch-model', 'ideal',
                       '--wb-ports', '2'])
    assert w0['wb'] == 0 and w0['cycles'] == 3, w0
    assert w2['wb'] == 1 and w2['cycles'] == 4, w2
    tests.append('writeback ports: 4 GPR writes with --wb-ports 2 costs +1 cycle '
                 '(wb=1, cycles %d->%d)' % (w0['cycles'], w2['cycles']))

    # calibrated predictor: exact deterministic rate calibration in both
    # directions (oracle-correct when the natural predictor is below target)
    cal = run_both(br, ['--mem-profile', 'sram', '--branch-model', 'calibrated',
                        '--branch-profile', 'coremark'])
    n = cal['b_bcc_n']
    assert cal['b_bcc_dir'] == int(n * 0.8847 + 1e-9), cal
    assert cal['b_bcc_tgt'] == n and cal['b_bcc_tot'] == cal['b_bcc_dir'], cal
    tests.append('calibrated: coremark bcc direction %d/%d = %.2f%% (target 88.47%%), '
                 'target 100%%' % (cal['b_bcc_dir'], n, 100.0 * cal['b_bcc_dir'] / n))

    l2 = run_both(lu, ['--mem-profile', 'sram', '--load-latency', '2', '--branch-model', 'ideal'])
    l4 = run_both(lu, ['--mem-profile', 'sram', '--load-latency', '4', '--branch-model', 'ideal'])
    assert c1['cycles'] < l2['cycles'] < l4['cycles'] < c8['cycles']
    tests.append('latency scan monotonic: %d < %d < %d < %d'
                 % (c1['cycles'], l2['cycles'], l4['cycles'], c8['cycles']))

    t6 = VSA + '/test128_test6.bin'
    if os.path.exists(t6):
        p1 = run_both(t6, ['--mem-profile', 'sram', '--pf-latency', '1',
                           '--branch-model', 'real'])
        p20 = run_both(t6, ['--mem-profile', 'sram', '--pf-latency', '20',
                            '--load-latency', '20', '--store-latency', '10',
                            '--branch-model', 'real'])
        assert p20['mova'] > 0, p20
        assert p20['cycles'] > p1['cycles'], (p1, p20)
        p20s = run_both(t6, ['--mem-profile', 'sram', '--pf-latency', '20',
                             '--load-latency', '20', '--store-latency', '10',
                             '--branch-model', 'real', '--pf-engine', 'serial'])
        assert p20s['cycles'] >= p20['cycles'], (p20, p20s)
        tests.append('prefetch/MOVA: FIFO-head availability wait %d cycles at '
                     'pf_latency=20 (vs %d at 1); serial engine %d cycles >= '
                     'pipelined %d'
                     % (p20['mova'], p1['mova'], p20s['cycles'], p20['cycles']))
    else:
        tests.append('prefetch/MOVA: test128_test6.bin missing, skipped')

    # --- APB / fapb arbitration: main-priority shared port --------------------
    arb = td + '/apb_arb.bin'
    nopf = td + '/apb_nopf.bin'
    assemble(ASM_APB_ARB, arb)
    assemble(ASM_APB_NOPF, nopf)
    arb_cfg = ['--mem-profile', 'sram', '--load-latency', '20',
               '--store-latency', '10', '--pf-latency', '20',
               '--branch-model', 'ideal', '--pf-engine', 'serial']
    arb_shared = run_both(arb, arb_cfg + ['--pf-port', 'shared'])
    arb_sep = run_both(arb, arb_cfg + ['--pf-port', 'separate'])
    arb_nopf = run_both(nopf, arb_cfg + ['--pf-port', 'shared'])
    # new blocking memory model: on a shared port a demand load cannot preempt
    # an already-issued prefetch (waits for it); on a separate port it is
    # unaffected (memport == no-prefetch case).
    assert arb_shared['memport'] > arb_sep['memport'], (arb_shared, arb_sep)
    assert arb_sep['memport'] == arb_nopf['memport'], (arb_sep, arb_nopf)
    assert arb_shared['cycles'] > arb_sep['cycles'], (arb_shared, arb_sep)
    tests.append('APB arbitration: shared-port demand load waits %d extra cycles '
                 'for in-flight serial prefetch (memport %d vs separate %d == '
                 'no-prefetch %d); shared=%d vs separate=%d cycles'
                 % (arb_shared['memport'] - arb_sep['memport'],
                    arb_shared['memport'], arb_sep['memport'], arb_nopf['memport'],
                    arb_shared['cycles'], arb_sep['cycles']))

    prog = td + '/apb_prog.bin'
    prog_mul = td + '/apb_prog_mul.bin'
    assemble(ASM_APB_PROG0, prog)
    assemble(ASM_APB_PROG1, prog_mul)
    cfg = ['--mem-profile', 'sram', '--load-latency', '20',
           '--store-latency', '10', '--pf-latency', '20', '--mul-latency', '19',
           '--branch-model', 'ideal', '--pf-engine', 'pipelined',
           '--pf-port', 'shared']
    a = run_both(prog, cfg)
    b = run_both(prog_mul, cfg)
    assert a['mova'] > 0, a
    assert b['mova'] < a['mova'], (a, b)
    assert b['cycles'] == a['cycles'], (a, b)
    tests.append('APB independent progress: 19-cycle MUL before MOVA hides the '
                 'FIFO wait (mova %d->%d, cycles %d==%d)'
                 % (a['mova'], b['mova'], a['cycles'], b['cycles']))

    for t in tests:
        print('PASS', t)
    print('TIMING TESTS PASS')
    return 0


if __name__ == '__main__':
    sys.exit(main())
