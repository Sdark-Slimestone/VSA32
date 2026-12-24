#!/usr/bin/env python3
"""Generate raw-bundle test binaries for VSA32-128 (16B packages, 3B+1).

Layout (v0.19, 3B+1): B0[34:0] B1[69:35] B2[104:70] -- each a 32-bit
instruction plus a 3-bit guard (guard = predicate number, 0 = no guard) --
followed by ONE 23-bit dedicated slot [127:105] = 4-bit tag + 19-bit fields.
P-class (tag 1..5) and X-class (tag 6..15) share that single dedicated slot;
there are no separate P/X lanes and no L field any more.  A physically
non-empty guarded B lane may not share the package with a non-empty dedicated
slot (EINFO 0x50).

Usage: python3 tests/gen_test12_raw_128.py [OUT_DIR] [MANIFEST_FILE]
Manifest lines: <bin> <cycles> <exit> <halted> <error> <trap_cause|-> <trap_info|->
"""
import os
import sys

BASE = 0x80000000
MASK32 = 0xFFFFFFFF


def b(word, guard=0):
    return (word & MASK32, guard & 7)


def s23(tag, field=0):
    return ((tag & 0xF) << 19) | (field & 0x7FFFF)


def bundle(bs=(), s=None):
    """128-bit package: at most 3 B lanes + one optional dedicated slot."""
    assert len(bs) <= 3
    val = 0
    for k, (word, guard) in enumerate(bs):
        val |= (((guard & 7) << 32) | (word & MASK32)) << (35 * k)
    if s is not None:
        val |= (s & 0x7FFFFF) << 105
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

# Dedicated-slot encodings (tag << 19 | fields), matching vsa.py encode_P/X.
S_WIN0 = s23(6, 0)         # win 0
S_SYS0 = s23(8, 0)         # sys 0 (halts without committing)
S_SRRD0 = s23(10, 0)       # srrd g0, sreg 0
S_MOVA0 = s23(11, 0)       # mova g0, area 0
S_BAP = s23(14, 0)         # bap g0
S_EAP = s23(9, 1 << 18)    # eap
S_ILL = s23(15, 0x100)     # setrot tag with reserved bit 8 -> ILLEGAL

HALT0 = bundle(s=S_SYS0)

# (name, image, cycles, exit, halted, error, trap_cause, trap_info)
# Dedicated-slot SYS 0 halts without committing, so trailing HALT0 adds no
# cycle.  Predicates are all false at reset, so guard=1 means "guard false".
CASES = [
    # Decode priorities: B0 > B1 > B2 > dedicated slot > 0x73 exclusivity.
    ('test12r128_bad_b0.bin', image(bundle(bs=[b(ILL)])),
     0, 3, 1, 1, 3, 0x0),
    ('test12r128_bad_b1.bin', image(bundle(bs=[b(ALU0), b(ILL)])),
     0, 3, 1, 1, 3, 0x1),
    ('test12r128_bad_b2.bin', image(bundle(bs=[b(ALU0), b(ALU0), b(ILL)])),
     0, 3, 1, 1, 3, 0x2),
    ('test12r128_bad_p0.bin', image(bundle(s=s23(1, 1))),
     0, 3, 1, 1, 3, 0x10),          # pcmp.r with reserved field bits
    ('test12r128_bad_x0.bin', image(bundle(s=S_ILL)),
     0, 3, 1, 1, 3, 0x20),
    ('test12r128_bad_bexec.bin', image(bundle(bs=[b(SYS0)], s=S_ILL)),
     0, 3, 1, 1, 3, 0x20),           # dedicated-slot decode error beats 0x73
    ('test12r128_bad_sysbctrl.bin', image(bundle(bs=[b(BEQ0)], s=S_SYS0)),
     0, 3, 1, 1, 3, 0x31),
    ('test12r128_bad_073_plain.bin', image(bundle(bs=[b(SYS0), b(ALU0)])),
     0, 3, 1, 1, 3, 0x73),
    ('test12r128_bad_073_guard.bin',
     image(bundle(bs=[b(SYS0, guard=1), b(ALU0)])),
     0, 3, 1, 1, 3, 0x73),           # guard false still occupies a slot
    ('test12r128_bad_073_with_p.bin',
     image(bundle(bs=[b(SYS0)], s=s23(1, 0))),
     0, 3, 1, 1, 3, 0x73),
    # WIN / BAP / EAP must be alone (structural, any companion slot counts).
    ('test12r128_bad_win.bin', image(bundle(bs=[b(ALU0)], s=S_WIN0)),
     0, 3, 1, 1, 3, 0x41),
    ('test12r128_bad_bap.bin', image(bundle(bs=[b(ALU0)], s=S_BAP)),
     0, 3, 1, 1, 3, 0x4B),
    ('test12r128_bad_eap.bin', image(bundle(bs=[b(ALU0)], s=S_EAP)),
     0, 3, 1, 1, 3, 0x4C),
    # v0.19: guarded B lane + non-empty dedicated slot in one package.
    ('test12r128_guard_dedic_exclusive.bin',
     image(bundle(bs=[b(ALU0, guard=1)], s=s23(1, 0))),
     0, 3, 1, 1, 3, 0x50),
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
    # B-lane roles: B1/B2 accept no control flow / M-group; B2 no memory ops.
    ('test12r128_guard_mul2_trap.bin',
     image(bundle(bs=[b(MUL), b(MUL, guard=1)])),
     0, 3, 1, 1, 3, 0xC1),           # B1 MUL is illegal even if guarded false
    ('test12r128_guard_ctrl2_trap.bin',
     image(bundle(bs=[b(BEQ0), b(JAL0, guard=1)])),
     0, 3, 1, 1, 3, 0xC1),           # B1 JAL is illegal (B0-only control)
    ('test12r128_bad_b2_sw.bin',
     image(bundle(bs=[b(ALU0), b(ALU0), b(SW0)])),
     0, 3, 1, 1, 3, 0xC2),           # B2 accepts no memory op
    ('test12r128_bad_b2_mul.bin',
     image(bundle(bs=[b(ALU0), b(ALU0), b(MUL)])),
     0, 3, 1, 1, 3, 0xC2),           # B2 accepts no M-group op
    # 128-specific single-dedicated-slot APB traps (v0.15 EINFO codes kept):
    ('test12r128_mova_underrun.bin', image(bundle(s=S_MOVA0)),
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
