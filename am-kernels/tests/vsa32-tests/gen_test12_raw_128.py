#!/usr/bin/env python3
"""Generate raw-bundle test binaries for VSA32-128 (16B packages).

Layout: B0[35:0] B1[71:36] P0[99:72] X0[119:100] L[127:120] (L must be 0).
The 128-bit variant keeps the v0.15 decode/trap priorities but only has
B lanes 0..1, P lane 0 and X lane 0.  In particular the 256-bit cases that
need two X lanes or a third B lane (X1 priority, 3 mem ops) are not
constructible here; 128-specific cases (B1 EINFO, 8-bit L, 2-mul/2-branch
resource traps, simplified X0 APB cases) replace them.

Usage: python3 tests/gen_test12_raw_128.py [OUT_DIR] [MANIFEST_FILE]
Manifest lines: <bin> <cycles> <exit> <halted> <error> <trap_cause|-> <trap_info|->
"""
import os
import sys

BASE = 0x80000000
MASK32 = 0xFFFFFFFF


def b(word, guard=0):
    return (word & MASK32, guard & 0xF)


def p28(tag, field=0):
    return ((tag & 0xF) << 24) | (field & 0xFFFFFF)


def x20(tag, field=0):
    return ((tag & 0xF) << 16) | (field & 0xFFFF)


def bundle(bs=(), ps=(), xs=(), L=0):
    """128-bit package: at most 2 B, 1 P and 1 X slot."""
    assert len(bs) <= 2 and len(ps) <= 1 and len(xs) <= 1
    val = 0
    for k, (word, guard) in enumerate(bs):
        val |= (((guard & 0xF) << 32) | (word & MASK32)) << (36 * k)
    for k, body in enumerate(ps):
        val |= (body & ((1 << 28) - 1)) << (72 + 28 * k)
    for k, body in enumerate(xs):
        val |= (body & ((1 << 20) - 1)) << (100 + 20 * k)
    val |= (L & 0xFF) << 120
    return val.to_bytes(16, 'little')


def image(*bundles):
    return b''.join(bundles)


SYS0 = 0x00000073      # 0x73 ecall (must be alone)
ALU0 = 0x00000002      # addi g0,g0,0 (legal filler)
ILL = 0x0000007F       # reserved opcode
MUL = 0x02000001       # mul g0,g0,g0
BEQ0 = 0x00000005      # branch eq g0,g0,0
JAL0 = 0x00000006      # jal g0,0
SW0 = 0x00002004       # sw g0,0(g0)

X_ILL = x20(0xF)
X_WIN0 = x20(1, 0)
X_SYS0 = x20(3, 0)
X_SRRD0 = x20(5, 0)
X_MOVA0 = x20(7, 0)    # mova g0, area 0
X_BAP = x20(0xB, 0)
X_EAP = x20(0xC, 0)

HALT0 = bundle(xs=[X_SYS0])

# (name, image, cycles, exit, halted, error, trap_cause, trap_info)
# X-lane SYS 0 halts without committing, so trailing HALT0 adds no cycle.
CASES = [
    # L is an 8-bit reserved field at [127:120]; any non-zero bit traps 0x100.
    ('test12r128_l_low.bin', image(bundle(xs=[X_SYS0], L=1)),
     0, 3, 1, 1, 3, 0x100),
    ('test12r128_l_high.bin', image(bundle(xs=[X_SYS0], L=0x80)),
     0, 3, 1, 1, 3, 0x100),
    ('test12r128_l_prio.bin', image(bundle(bs=[b(ILL)], L=1)),
     0, 3, 1, 1, 3, 0x100),

    # Decode priorities: B0 > B1 > X > 0x73 exclusivity > execution.
    ('test12r128_bad_b0.bin', image(bundle(bs=[b(ILL)])),
     0, 3, 1, 1, 3, 0x0),
    ('test12r128_bad_b1.bin', image(bundle(bs=[b(ALU0), b(ILL)])),
     0, 3, 1, 1, 3, 0x1),
    ('test12r128_bad_p0.bin', image(bundle(ps=[p28(0xF)])),
     0, 3, 1, 1, 3, 0x10),
    ('test12r128_bad_x0.bin', image(bundle(xs=[X_ILL])),
     0, 3, 1, 1, 3, 0x20),
    ('test12r128_bad_bexec.bin', image(bundle(bs=[b(SYS0)], xs=[X_ILL])),
     0, 3, 1, 1, 3, 0x20),           # X decode error beats 0x73 rule
    ('test12r128_bad_sysbctrl.bin', image(bundle(bs=[b(BEQ0)], xs=[X_SYS0])),
     0, 3, 1, 1, 3, 0x31),
    ('test12r128_bad_073_plain.bin', image(bundle(bs=[b(SYS0), b(ALU0)])),
     0, 3, 1, 1, 3, 0x73),
    ('test12r128_bad_073_guard.bin',
     image(bundle(bs=[b(SYS0, guard=1), b(ALU0)])),
     0, 3, 1, 1, 3, 0x73),           # guard false still occupies a slot
    ('test12r128_bad_073_with_p.bin',
     image(bundle(bs=[b(SYS0)], ps=[p28(1)])),
     0, 3, 1, 1, 3, 0x73),
    # WIN / BAP / EAP must be alone (structural, any companion slot counts).
    ('test12r128_bad_win.bin', image(bundle(bs=[b(ALU0)], xs=[X_WIN0])),
     0, 3, 1, 1, 3, 0x41),
    ('test12r128_bad_bap.bin', image(bundle(bs=[b(ALU0)], xs=[X_BAP])),
     0, 3, 1, 1, 3, 0x4B),
    ('test12r128_bad_eap.bin', image(bundle(bs=[b(ALU0)], xs=[X_EAP])),
     0, 3, 1, 1, 3, 0x4C),
    ('test12r128_bad_bap_p.bin', image(bundle(ps=[p28(1)], xs=[X_BAP])),
     0, 3, 1, 1, 3, 0x4B),

    # Guard-false B lanes are skipped (not decoded, not counted).
    ('test12r128_guard_ok.bin',
     image(bundle(bs=[b(MUL, guard=1), b(ALU0)]), HALT0),
     1, 0, 1, 0, None, None),
    ('test12r128_guard_mul_false_ok.bin',
     image(bundle(bs=[b(MUL, guard=1), b(ALU0, guard=1)]), HALT0),
     1, 0, 1, 0, None, None),
    ('test12r128_guard_illegal_ok.bin',
     image(bundle(bs=[b(ILL, guard=1)]), HALT0),
     1, 0, 1, 0, None, None),
    ('test12r128_guard_sys_ok.bin',
     image(bundle(bs=[b(SYS0, guard=1)]), bundle(bs=[b(ALU0)]), HALT0),
     2, 0, 1, 0, None, None),
    # v0.17 fixed B-lane roles: B1 cannot be MUL/DIV or control flow.
    ('test12r128_guard_mul2_trap.bin',
     image(bundle(bs=[b(MUL), b(MUL, guard=9)])),
     0, 3, 1, 1, 3, 0xC1),           # B1 MUL is illegal even if guarded false
    ('test12r128_guard_ctrl2_trap.bin',
     image(bundle(bs=[b(BEQ0), b(JAL0, guard=9)])),
     0, 3, 1, 1, 3, 0xC1),           # B1 JAL is illegal (B0-only control)
    # 128-specific single-X APB traps (v0.15 EINFO codes kept):
    ('test12r128_mova_underrun.bin', image(bundle(xs=[X_MOVA0])),
     0, 4, 1, 1, 4, 0),              # MOVA empty area -> legacy trap 4
]


def main():
    out_dir = sys.argv[1] if len(sys.argv) > 1 else '.'
    manifest = sys.argv[2] if len(sys.argv) > 2 else None
    os.makedirs(out_dir, exist_ok=True)
    lines = []
    for name, img, cycles, exitc, halted, error, cause, info in CASES:
        with open(os.path.join(out_dir, name), 'wb') as f:
            f.write(img)
        lines.append('%s %d %d %d %d %s %s' % (
            name, cycles, exitc, halted, error,
            '-' if cause is None else cause,
            '-' if info is None else info))
    text = '\n'.join(lines) + '\n'
    if manifest:
        with open(manifest, 'w', encoding='utf-8') as f:
            f.write(text)
    else:
        sys.stdout.write(text)


if __name__ == '__main__':
    main()
