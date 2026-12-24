# test12_isa_semantics.s -- VSA32 v0.15 RTL-pre semantics (explicit bundles)
# Covers (testable from assembly; illegal-encoding/guard cases are generated
# as raw bundles by tests/gen_test12_raw.py):
#   * WAIT masks (0,1,2,15, fence) are ordering no-ops in the reference
#     model and may share a bundle with a store;
#   * guard-false B lane is skipped: no write, no side effect;
#   * unmapped address (0): store ignored, load returns 0, no trap;
#   * SREG CYCLE is a read-only low-32-bit alias: writes ignored, advances;
#   * reserved SREG (15, 16..63, 224..255) read 0 / write ignored;
#   * invalid ROT configuration disables rotation (identity) and freezes CUR;
#   * fapb PF locks the element width used by MOVA_SX (1-byte records);
#   * WIN / BAP / EAP must be alone: violating bundles trap ILLEGAL
#     (legacy cause 3, EINFO 0x41 / 0x4B / 0x4C) and cancel all companion
#     writes (precise bundle trap);
#   * 128 variant: only one X lane, so the two-X X0-before-X1 priority cases are\n#     reduced to single-X MOVA underrun / PFSTRM error cases;
#   * legacy TRAPVEC handler: EPC/EINFO/ECAUSE recorded, handler skips the
#     trapping bundle with EPC+=16 and ERET restores cw=0.
# Success: sys 0 (exit 0). Failure: sys 1 (or a check mismatch).

_start:
    pcmp.r p1, g0, g0, eq
    auipc_hi g6, handler
    addi_lo g6, g6, handler
    srwr trapvec, g6
    auipc_hi g6, rec
    addi_lo g6, g6, rec
    sw g0, 12(g6)                  # trap counter = 0

    # ---------- WAIT / FENCE: ordering no-ops, no extra cycles ----------
    addi g1, g0, 5 | addi g2, g0, 7 | X0: wait 1
    addi g3, g0, 9 | X0: wait 15
    addi g4, g0, 3 | X0: wait 0
    fence
    addi g1, g1, 1                 # g1 = 6
    sw g2, 16(g6)
    lw g5, 16(g6) | X0: wait 2
    addi g4, g0, 6
    bne g1, g4, fail
    addi g4, g0, 7
    bne g2, g4, fail
    addi g4, g0, 9
    bne g3, g4, fail
    bne g5, g2, fail

    # ---------- guard-false B lane: skipped, no write ----------
    addi g3, g0, 0x11
    addi g4, g0, 0x22
    pcmp.r p2, g0, g0, ne
    B0: addi g3, g0, 0x33 ? p2 | B1: addi g4, g0, 0x44
    addi g5, g0, 0x11
    bne g3, g5, fail
    addi g5, g0, 0x44
    bne g4, g5, fail

    # ---------- unmapped address: read 0, write ignored, no trap ----------
    addi g1, g0, 0x55
    sw g1, 0(g0)                   # address 0 is outside RAM/MMIO -> ignored
    lw g2, 0(g0)                   # unmapped read -> 0
    bne g2, g0, fail

    # ---------- SREG: reserved region read 0 / write ignored ----------
    addi g1, g0, 0x11
    srwr 16, g1
    srrd g2, 16
    bne g2, g0, fail
    srwr 15, g1
    srrd g2, 15
    bne g2, g0, fail
    srwr 224, g1
    srrd g2, 224
    bne g2, g0, fail
    srwr 255, g1
    srrd g2, 255
    bne g2, g0, fail

    # ---------- SREG CYCLE: read-only low 32 bits, advances ----------
    srrd g1, cycle
    addi g4, g0, 1
    srrd g2, cycle
    bgeu g1, g2, fail              # strictly increasing
    srwr cycle, g0                 # ignored
    srrd g3, cycle
    bgeu g2, g3, fail              # still advancing (not cleared)

    # ---------- ROT invalid config: disabled (identity), CUR frozen --------
    # (a) numeric BASE=4, SIZE=8 is invalid -> l0 maps to slot 0
    addi g1, g0, 4
    addi g2, g0, 8
    srwr rot_num_base, g1
    srwr rot_num_size, g2
    srwr rot_num_cur, g0
    addi l0, g0, 0x55
    # switch to a valid identity config (BASE=0, SIZE=8, CUR=0) and read back
    srwr rot_num_base, g0
    add l1, l0, g0
    addi g5, g0, 0x55
    bne l1, g5, fail
    # (b) numeric CUR=9 >= SIZE=8 is invalid -> l0 maps to slot 0
    addi g4, g0, 9
    srwr rot_num_cur, g4
    addi l0, g0, 0x66
    srwr rot_num_cur, g0           # valid CUR=0; read back slot 0
    add l1, l0, g0
    addi g5, g0, 0x66
    bne l1, g5, fail
    # (c) ROT with invalid CUR=9 must not advance CUR
    srwr rot_num_cur, g4
    rot 3                          # no branch => not taken, num_f wants +1
    srrd g1, rot_num_cur
    bne g1, g4, fail
    # leave rotation disabled
    srwr rot_num_size, g0
    srwr rot_num_base, g0
    srwr rot_num_cur, g0

    # ---------- fapb PF locks the element width for MOVA_SX ----------
    # 4 x 1-byte records 0x80,0x7F,0x01,0xFF; MOVA_SX (sx=1) must sign-extend
    # using the microprogram PF snapshot width (CTRL=0 -> 8-bit), not the
    # area's reset width (4 bytes).
    la g1, fprog
    bap g1
    mova g2, 0, 1
    addi g5, g0, -128
    bne g2, g5, fail
    mova g3, 0, 1
    addi g5, g0, 127
    bne g3, g5, fail
    mova g4, 0, 1
    addi g5, g0, 1
    bne g4, g5, fail
    mova g1, 0, 1
    addi g5, g0, -1
    bne g1, g5, fail

    # no trap should have occurred so far
    lw g3, 12(g6)
    bne g3, g0, fail

    # ================= trap cases (legacy TRAPVEC handler) =================
    # helper: set trap count baseline in g2 for milestones
    addi g2, g0, 0

    # T1: WIN with a companion -> ILLEGAL EINFO=0x41; companion write cancelled
    addi g1, g0, 0x11
    addi g5, g0, -1
    sw g5, 0(g6) | sw g5, 4(g6)
    B0: addi g1, g0, 0x41 | X0: win 0
    addi g5, g0, 3
    addi g4, g0, 0x41
    jal g7, check
    addi g2, g0, 1
    lw g3, 12(g6)
    bne g3, g2, fail
    addi g5, g0, 0x11
    bne g1, g5, fail

    # T2: BAP with a companion -> ILLEGAL EINFO=0x4B; companion write cancelled
    addi g1, g0, 0x11
    addi g5, g0, -1
    sw g5, 0(g6) | sw g5, 4(g6)
    B0: addi g1, g0, 0x42 | X0: bap g1
    addi g5, g0, 3
    addi g4, g0, 0x4B
    jal g7, check
    addi g2, g0, 2
    lw g3, 12(g6)
    bne g3, g2, fail
    addi g5, g0, 0x11
    bne g1, g5, fail

    # T3: EAP with a companion -> ILLEGAL EINFO=0x4C; companion write cancelled
    addi g1, g0, 0x11
    addi g5, g0, -1
    sw g5, 0(g6) | sw g5, 4(g6)
    B0: addi g1, g0, 0x43 | X0: eap
    addi g5, g0, 3
    addi g4, g0, 0x4C
    jal g7, check
    addi g2, g0, 3
    lw g3, 12(g6)
    bne g3, g2, fail
    addi g5, g0, 0x11
    bne g1, g5, fail

    # T4: X0 MOVA empty area 3 (underrun 4/EINFO=3) beats X1 PFSTRM error
    addi g5, g0, -1
    sw g5, 0(g6) | sw g5, 4(g6)
    X0: mova g1, 3
    addi g5, g0, 4
    addi g4, g0, 3
    jal g7, check
    addi g2, g0, 4
    lw g3, 12(g6)
    bne g3, g2, fail

    # T5: X0 PFSTRM CTRL=3 error (5/EINFO=4) beats X1 MOVA underrun
    addi g1, g0, 3
    srwr aau_ctrl4, g1
    addi g5, g0, -1
    sw g5, 0(g6) | sw g5, 4(g6)
    X0: pfstrm 4
    addi g5, g0, 5
    addi g4, g0, 4
    jal g7, check
    addi g2, g0, 5
    lw g3, 12(g6)
    bne g3, g2, fail

    # all done: clear TRAPVEC then exit 0
    srwr trapvec, g0
    sys 0

fail:
    srwr trapvec, g0
    sys 1

# ---- shared check helper: expects g5=ecause, g4=einfo; rec[0..1] recorded ----
check:
    lw g3, 0(g6)
    bne g3, g5, fail
    lw g3, 4(g6)
    bne g3, g4, fail
    jalr g0, g7, 0

# ---- legacy trap handler (cw=7; uses only o0-o4 and locals[7]) ----
handler:
    auipc_hi o3, rec
    addi_lo o3, o3, rec
    srrd o0, ecause
    srrd o1, einfo
    srrd o2, epc
    sw o0, 0(o3) | sw o1, 4(o3)
    sw o2, 8(o3) | lw o4, 12(o3)
    addi o4, o4, 1
    sw o4, 12(o3)
    addi o2, o2, 16
    srwr epc, o2
    eret

.data
.p2align 2
rec:
    .word 0, 0, 0, 0, 0, 0, 0, 0
.p2align 3
fprog:
    .fapb set_ctrl 0, 0
    .fapb set_stride 0, 1
    .fapb set_count 0, 4
    .fapb set_base 0, arr_b
    .fapb pf 0
    .fapb stop
arr_b:
    .byte 0x80, 0x7F, 0x01, 0xFF

