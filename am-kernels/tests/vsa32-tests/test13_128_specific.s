# test13_128_specific.s -- VSA32-128-specific behaviours (explicit bundles)
# Covers:
#   * 16B package stride: JAL link = PC+16, AUI PC = PC+0, labels 16B aligned;
#   * branch / JAL targets are 16B aligned (JALR masks low 4 bits, link PC+16);
#   * long conditional branch relaxation recomputed with 16B package distance
#     (.bundle_pad 300 => > 4KiB, relaxed to inverted short branch + J);
#   * 2 B lanes in one package (B0/B1) and 1 P lane work together;
#   * virtual-window recursion deeper than the 7 physical windows: crt0_128
#     handler must skip the trapping WIN bundle with EPC += 16 on every
#     VWIN push/pop, and the recursion must return the right value (64).
# The crt0_128.s handler is linked before this file by run_test_128.sh.
# Success: SYS 0 (exit 0); failure: SYS 1.

main:
    winmove 1

    # --- PC+16: JAL writes the address of the following package -------------
    jal   g2, after_jal
after_jal:
    auipc g3, 0
    bne   g2, g3, fail
    # ... and that address is 16B aligned.
    andi  g4, g3, 15
    bne   g4, g0, fail

    # --- two B lanes in the same 128-bit package ----------------------------
    addi  g5, g0, 5 | addi g6, g0, 7
    addi  g7, g0, 5
    bne   g5, g7, fail
    addi  g7, g0, 7
    bne   g6, g7, fail

    # --- JALR ignores low 4 bits of a 16B target, link = PC+16 --------------
    la    g7, jalr_target
    addi  g7, g7, 5             # deliberately misaligned; hardware clears [3:0]
    jalr  g5, g7, 0
jalr_target:
    auipc g6, 0
    bne   g5, g6, fail
    andi  g4, g6, 15
    bne   g4, g0, fail

    # --- dedicated slot: P-class in one package, X-class (WAIT) in the next ---
    li    g5, 11
    addi  g6, g0, 0 | pcmp.i p1, g5, 11, eq
    X0: wait 1
    B0: addi g6, g0, 0x21 ? p1
    addi  g7, g0, 0x21
    bne   g6, g7, fail

    # --- long conditional branch (> 4 KiB): assembler relaxes it with 16B ---
    li    g1, 1
    beq   g1, g1, far_ok
    j     fail
    .bundle_pad 300
far_ok:
    addi  g1, g1, 1
    addi  g4, g0, 2
    bne   g1, g4, fail

    # --- virtual-window deep recursion (VWIN handler EPC += 16) -------------
    addi  o0, g0, 64
    jal   r15, rec
    addi  g4, g0, 64
    bne   o0, g4, fail

    addi  i0, g0, 0
    winmove -1
    jalr  r0, r15, 0

fail:
    addi  i0, g0, 1
    winmove -1
    jalr  r0, r15, 0

# rec(n): 0 if n==0 else 1 + rec(n-1); O0 carries the return value.
rec:
    winmove 1
    beq   i0, g0, rec_base
    addi  i0, i0, -1
    addi  o0, i0, 0
    jal   r15, rec
    addi  o0, o0, 1
    addi  i0, o0, 0
    winmove -1
    jalr  r0, r15, 0
rec_base:
    addi  i0, g0, 0
    winmove -1
    jalr  r0, r15, 0
