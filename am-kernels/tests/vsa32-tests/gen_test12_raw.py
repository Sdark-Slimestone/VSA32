#!/usr/bin/env python3
"""Generate raw-bundle test binaries for VSA32 v0.15 semantics (test12).

The assembler deliberately refuses illegal bundles (bad opcodes/tags, >1
mem/ctrl/mul ops even when guarded, 0x73 with companions), so these cases are
built as raw 256-bit bundles.  Every binary uses no trap handler: success means
the program halts with SYS 0 (exit 0); a synchronous trap halts with
exit = legacy cause (3) and prints `trap cause=3 info=<EINFO>`.

Usage: python3 tests/gen_test12_raw.py [OUT_DIR] [MANIFEST_FILE]
Output lines of MANIFEST_FILE:
    <bin> <cycles> <exit> <halted> <error> <trap_cause|-> <trap_info|->
Paths in the manifest are relative to OUT_DIR.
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
    """bs: sequence of (word, guard) for B0..; ps/xs: bodies for P0../X0.."""
    val = 0
    for k, (word, guard) in enumerate(bs):
        val |= (((guard & 0xF) << 32) | (word & MASK32)) << (36 * k)
    for k, body in enumerate(ps):
        val |= (body & ((1 << 28) - 1)) << (144 + 28 * k)
    for k, body in enumerate(xs):
        val |= (body & ((1 << 20) - 1)) << (200 + 20 * k)
    val |= (L & 0xFFFF) << 240
    return val.to_bytes(32, 'little')


def image(*bundles):
    return b''.join(bundles)


# B-lane words (VSA32 opcodes, not RISC-V)
SYS0 = 0x00000073      # 0x73 ecall (must be alone)
ALU0 = 0x00000002      # ALU-I addi g0,g0,0 (legal filler, no effect)
ILL = 0x0000007F       # reserved opcode
MUL = 0x02000001       # ALU-R funct7=1 funct3=0 mul g0,g0,g0
BEQ0 = 0x00000005      # branch eq g0,g0,0
JAL0 = 0x00000006      # jal g0, 0
SW0 = 0x00002004       # store sw g0,0(g0)

# X-lane bodies
X_ILL = x20(0xF)
X_WIN0 = x20(1, 0)
X_SYS0 = x20(3, 0)
X_SRRD0 = x20(5, 0)    # srrd g0, winbase
X_MOVA0 = x20(7, 0)    # mova g0, area 0
X_BAP = x20(0xB, 0)
X_EAP = x20(0xC, 0)

# (name, image, cycles, exit, halted, error, trap_cause, trap_info)
# trap_cause/info None => no trap line expected.
HALT0 = bundle(xs=[X_SYS0])  # X-lane SYS 0: legacy halt with TRAPVEC=0

CASES = [
    # L != 0 is checked before every lane decode
    ('test12r_l.bin', image(bundle(xs=[X_SYS0], L=1)),
     0, 3, 1, 1, 3, 0x100),
    ('test12r_l_prio.bin', image(bundle(bs=[b(ILL)], L=1)),
     0, 3, 1, 1, 3, 0x100),
    # decode priorities: B0 decode > X decode > 0x73 exclusivity > execution
    ('test12r_bad_bx.bin', image(bundle(bs=[b(ILL)], xs=[X_ILL])),
     0, 3, 1, 1, 3, 0x0),
    ('test12r_bad_px.bin', image(bundle(ps=[p28(0xF)], xs=[X_ILL])),
     0, 3, 1, 1, 3, 0x10),
    ('test12r_bad_bexec.bin', image(bundle(bs=[b(SYS0)], xs=[X_ILL])),
     0, 3, 1, 1, 3, 0x20),           # X decode error beats 0x73 rule
    ('test12r_bad_apbx.bin', image(bundle(xs=[X_MOVA0, X_ILL])),
     0, 3, 1, 1, 3, 0x21),           # X1 decode error beats X0 MOVA trap
    ('test12r_bad_ctrlx.bin', image(bundle(xs=[X_WIN0, X_SRRD0])),
     0, 3, 1, 1, 3, 0x30),
    ('test12r_bad_sysbctrl.bin', image(bundle(bs=[b(BEQ0)], xs=[X_SYS0])),
     0, 3, 1, 1, 3, 0x31),
    ('test12r_bad_073_plain.bin', image(bundle(bs=[b(SYS0), b(ALU0)])),
     0, 3, 1, 1, 3, 0x73),
    ('test12r_bad_073_guard.bin',
     image(bundle(bs=[b(SYS0, guard=1), b(ALU0)])),
     0, 3, 1, 1, 3, 0x73),           # guard false still occupies a slot
    # WIN / BAP / EAP must be alone
    ('test12r_bad_win.bin', image(bundle(bs=[b(ALU0)], xs=[X_WIN0])),
     0, 3, 1, 1, 3, 0x41),
    ('test12r_bad_bap.bin', image(bundle(bs=[b(ALU0)], xs=[X_BAP])),
     0, 3, 1, 1, 3, 0x4B),
    ('test12r_bad_eap.bin', image(bundle(bs=[b(ALU0)], xs=[X_EAP])),
     0, 3, 1, 1, 3, 0x4C),
    # guard-false B lanes are skipped (not decoded, not counted)
    ('test12r_guard_ok.bin',
     image(bundle(bs=[b(MUL, guard=1), b(MUL)]), HALT0),
     1, 0, 1, 0, None, None),
    ('test12r_guard_mem_ok.bin',
     image(bundle(bs=[b(SW0, guard=1), b(SW0), b(SW0)]), HALT0),
     1, 0, 1, 0, None, None),
    ('test12r_guard_illegal_ok.bin',
     image(bundle(bs=[b(ILL, guard=1)]), HALT0),
     1, 0, 1, 0, None, None),
    ('test12r_guard_sys_ok.bin',
     image(bundle(bs=[b(SYS0, guard=1)]), bundle(bs=[b(ALU0)]), HALT0),
     2, 0, 1, 0, None, None),
    # guard-true lanes DO count toward resource limits (EINFO 0xB0+4*ctrlB+memB)
    ('test12r_guard_mul2_trap.bin',
     image(bundle(bs=[b(MUL), b(MUL, guard=9)])),
     0, 3, 1, 1, 3, 0xB0),           # 0xB0 + 0*4 + 0
    ('test12r_guard_mem3_trap.bin',
     image(bundle(bs=[b(SW0), b(SW0), b(SW0)])),
     0, 3, 1, 1, 3, 0xB3),           # 0xB0 + 0*4 + 3
    ('test12r_guard_ctrl2_trap.bin',
     image(bundle(bs=[b(BEQ0), b(JAL0)])),
     0, 3, 1, 1, 3, 0xB8),           # 0xB0 + 2*4 + 0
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
