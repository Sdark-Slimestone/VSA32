# VSA32 trap entry + context save/restore (explicit bundles).
#
# Context layout (752B, matches am.h):
#   gpr[0..31]   @4*i      (gpr[14] = interrupted sp)
#   mcause @128, mstatus @132, mepc @136
#   saved_cw @140          (winbase / physical window at trap entry)
#   rot[6] @144            (SREG 8..13: rot_num_base/size/cur,
#                           rot_pred_base/size/cur)
#   shared[9][8] @168      (shared[0..8]: i_k = shared[cw][k],
#                           o_k = shared[cw+1][k])
#   locals[8][8] @456      (locals[0..7], physical slots)
#   pred[8] @712           (per-window packed p1..p7, bit0=p1)
#   pad @744
#
# The trap frame reserves 752B on the current thread stack (16B aligned).
# The trap handler runs in the interrupted cw (mtvec/mret do not change cw),
# so the thread's *current* window is part of saved_cw.  On entry we save
# the visible GPRs/CSRs, then loop over physical windows 0..7 with the
# numeric/predicate rotation disabled, saving every window's shared/local/
# predicate state.  g1 (r1) is the frame base (globals do not move with
# winbase; r14 is shared[cw+1][6] and MUST NOT be used as a base while cw
# changes).  Before calling the C dispatcher we restore the interrupted
# rotation state and winbase.  The dispatcher may return a Context* from
# another thread: we restore all windows, the target rotation state, the
# target winbase, then the saved GPRs and CSRs, and mret.  mret does not
# change cw, so the resumed thread keeps its own window.
    .globl __vsa_trap_vector
__vsa_trap_vector:
    addi r14, r14, -752
    sw r1, 4(r14)
    addi r1, r14, 752
    sw r1, 56(r14)
    sw r2, 8(r14) | sw r3, 12(r14)
    sw r4, 16(r14) | sw r5, 20(r14)
    sw r6, 24(r14) | sw r7, 28(r14)
    sw r8, 32(r14) | sw r9, 36(r14)
    sw r10, 40(r14) | sw r11, 44(r14)
    sw r12, 48(r14) | sw r13, 52(r14)
    sw r15, 60(r14) | sw r16, 64(r14)
    sw r17, 68(r14) | sw r18, 72(r14)
    sw r19, 76(r14) | sw r20, 80(r14)
    sw r21, 84(r14) | sw r22, 88(r14)
    sw r23, 92(r14) | sw r24, 96(r14)
    sw r25, 100(r14) | sw r26, 104(r14)
    sw r27, 108(r14) | sw r28, 112(r14)
    sw r29, 116(r14) | sw r30, 120(r14)
    sw r31, 124(r14)
    addi r1, r14, 0
    csrr r2, mepc
    sw r2, 136(r1)
    csrr r2, mcause
    sw r2, 128(r1)
    csrr r2, mstatus
    sw r2, 132(r1)
    srrd r2, winbase
    sw r2, 140(r1)
    srrd r2, rot_num_base
    sw r2, 144(r1)
    srrd r2, rot_num_size
    sw r2, 148(r1)
    srrd r2, rot_num_cur
    sw r2, 152(r1)
    srrd r2, rot_pred_base
    sw r2, 156(r1)
    srrd r2, rot_pred_size
    sw r2, 160(r1)
    srrd r2, rot_pred_cur
    sw r2, 164(r1)
    addi r2, r0, 0
    srwr rot_num_base, r2
    srwr rot_num_size, r2
    srwr rot_num_cur, r2
    srwr rot_pred_base, r2
    srwr rot_pred_size, r2
    srwr rot_pred_cur, r2
# Save physical windows 0..7: shared[k] (i0..i7), shared[k+1] (o0..o7),
# locals[k] (l0..l7, identity because rotation is off) and pbank[k].
# --- save window 0 ---
    addi r2, r0, 0
    srwr winbase, r2
    sw r24, 168(r1) | sw r25, 172(r1)
    sw r26, 176(r1) | sw r27, 180(r1)
    sw r28, 184(r1) | sw r29, 188(r1)
    sw r30, 192(r1) | sw r31, 196(r1)
    sw r8, 200(r1) | sw r9, 204(r1)
    sw r10, 208(r1) | sw r11, 212(r1)
    sw r12, 216(r1) | sw r13, 220(r1)
    sw r14, 224(r1) | sw r15, 228(r1)
    sw r16, 456(r1) | sw r17, 460(r1)
    sw r18, 464(r1) | sw r19, 468(r1)
    sw r20, 472(r1) | sw r21, 476(r1)
    sw r22, 480(r1) | sw r23, 484(r1)
    addi r5, r0, 1
    psel r4, r5, r0, p7
    addi r3, r4, 0
    psel r4, r5, r0, p6 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p5 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p4 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p3 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p2 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p1 | slli r3, r3, 1
    or r3, r3, r4
    sw r3, 712(r1)
# --- save window 1 ---
    addi r2, r0, 1
    srwr winbase, r2
    sw r24, 200(r1) | sw r25, 204(r1)
    sw r26, 208(r1) | sw r27, 212(r1)
    sw r28, 216(r1) | sw r29, 220(r1)
    sw r30, 224(r1) | sw r31, 228(r1)
    sw r8, 232(r1) | sw r9, 236(r1)
    sw r10, 240(r1) | sw r11, 244(r1)
    sw r12, 248(r1) | sw r13, 252(r1)
    sw r14, 256(r1) | sw r15, 260(r1)
    sw r16, 488(r1) | sw r17, 492(r1)
    sw r18, 496(r1) | sw r19, 500(r1)
    sw r20, 504(r1) | sw r21, 508(r1)
    sw r22, 512(r1) | sw r23, 516(r1)
    addi r5, r0, 1
    psel r4, r5, r0, p7
    addi r3, r4, 0
    psel r4, r5, r0, p6 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p5 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p4 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p3 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p2 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p1 | slli r3, r3, 1
    or r3, r3, r4
    sw r3, 716(r1)
# --- save window 2 ---
    addi r2, r0, 2
    srwr winbase, r2
    sw r24, 232(r1) | sw r25, 236(r1)
    sw r26, 240(r1) | sw r27, 244(r1)
    sw r28, 248(r1) | sw r29, 252(r1)
    sw r30, 256(r1) | sw r31, 260(r1)
    sw r8, 264(r1) | sw r9, 268(r1)
    sw r10, 272(r1) | sw r11, 276(r1)
    sw r12, 280(r1) | sw r13, 284(r1)
    sw r14, 288(r1) | sw r15, 292(r1)
    sw r16, 520(r1) | sw r17, 524(r1)
    sw r18, 528(r1) | sw r19, 532(r1)
    sw r20, 536(r1) | sw r21, 540(r1)
    sw r22, 544(r1) | sw r23, 548(r1)
    addi r5, r0, 1
    psel r4, r5, r0, p7
    addi r3, r4, 0
    psel r4, r5, r0, p6 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p5 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p4 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p3 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p2 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p1 | slli r3, r3, 1
    or r3, r3, r4
    sw r3, 720(r1)
# --- save window 3 ---
    addi r2, r0, 3
    srwr winbase, r2
    sw r24, 264(r1) | sw r25, 268(r1)
    sw r26, 272(r1) | sw r27, 276(r1)
    sw r28, 280(r1) | sw r29, 284(r1)
    sw r30, 288(r1) | sw r31, 292(r1)
    sw r8, 296(r1) | sw r9, 300(r1)
    sw r10, 304(r1) | sw r11, 308(r1)
    sw r12, 312(r1) | sw r13, 316(r1)
    sw r14, 320(r1) | sw r15, 324(r1)
    sw r16, 552(r1) | sw r17, 556(r1)
    sw r18, 560(r1) | sw r19, 564(r1)
    sw r20, 568(r1) | sw r21, 572(r1)
    sw r22, 576(r1) | sw r23, 580(r1)
    addi r5, r0, 1
    psel r4, r5, r0, p7
    addi r3, r4, 0
    psel r4, r5, r0, p6 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p5 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p4 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p3 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p2 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p1 | slli r3, r3, 1
    or r3, r3, r4
    sw r3, 724(r1)
# --- save window 4 ---
    addi r2, r0, 4
    srwr winbase, r2
    sw r24, 296(r1) | sw r25, 300(r1)
    sw r26, 304(r1) | sw r27, 308(r1)
    sw r28, 312(r1) | sw r29, 316(r1)
    sw r30, 320(r1) | sw r31, 324(r1)
    sw r8, 328(r1) | sw r9, 332(r1)
    sw r10, 336(r1) | sw r11, 340(r1)
    sw r12, 344(r1) | sw r13, 348(r1)
    sw r14, 352(r1) | sw r15, 356(r1)
    sw r16, 584(r1) | sw r17, 588(r1)
    sw r18, 592(r1) | sw r19, 596(r1)
    sw r20, 600(r1) | sw r21, 604(r1)
    sw r22, 608(r1) | sw r23, 612(r1)
    addi r5, r0, 1
    psel r4, r5, r0, p7
    addi r3, r4, 0
    psel r4, r5, r0, p6 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p5 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p4 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p3 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p2 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p1 | slli r3, r3, 1
    or r3, r3, r4
    sw r3, 728(r1)
# --- save window 5 ---
    addi r2, r0, 5
    srwr winbase, r2
    sw r24, 328(r1) | sw r25, 332(r1)
    sw r26, 336(r1) | sw r27, 340(r1)
    sw r28, 344(r1) | sw r29, 348(r1)
    sw r30, 352(r1) | sw r31, 356(r1)
    sw r8, 360(r1) | sw r9, 364(r1)
    sw r10, 368(r1) | sw r11, 372(r1)
    sw r12, 376(r1) | sw r13, 380(r1)
    sw r14, 384(r1) | sw r15, 388(r1)
    sw r16, 616(r1) | sw r17, 620(r1)
    sw r18, 624(r1) | sw r19, 628(r1)
    sw r20, 632(r1) | sw r21, 636(r1)
    sw r22, 640(r1) | sw r23, 644(r1)
    addi r5, r0, 1
    psel r4, r5, r0, p7
    addi r3, r4, 0
    psel r4, r5, r0, p6 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p5 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p4 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p3 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p2 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p1 | slli r3, r3, 1
    or r3, r3, r4
    sw r3, 732(r1)
# --- save window 6 ---
    addi r2, r0, 6
    srwr winbase, r2
    sw r24, 360(r1) | sw r25, 364(r1)
    sw r26, 368(r1) | sw r27, 372(r1)
    sw r28, 376(r1) | sw r29, 380(r1)
    sw r30, 384(r1) | sw r31, 388(r1)
    sw r8, 392(r1) | sw r9, 396(r1)
    sw r10, 400(r1) | sw r11, 404(r1)
    sw r12, 408(r1) | sw r13, 412(r1)
    sw r14, 416(r1) | sw r15, 420(r1)
    sw r16, 648(r1) | sw r17, 652(r1)
    sw r18, 656(r1) | sw r19, 660(r1)
    sw r20, 664(r1) | sw r21, 668(r1)
    sw r22, 672(r1) | sw r23, 676(r1)
    addi r5, r0, 1
    psel r4, r5, r0, p7
    addi r3, r4, 0
    psel r4, r5, r0, p6 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p5 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p4 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p3 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p2 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p1 | slli r3, r3, 1
    or r3, r3, r4
    sw r3, 736(r1)
# --- save window 7 ---
    addi r2, r0, 7
    srwr winbase, r2
    sw r24, 392(r1) | sw r25, 396(r1)
    sw r26, 400(r1) | sw r27, 404(r1)
    sw r28, 408(r1) | sw r29, 412(r1)
    sw r30, 416(r1) | sw r31, 420(r1)
    sw r8, 424(r1) | sw r9, 428(r1)
    sw r10, 432(r1) | sw r11, 436(r1)
    sw r12, 440(r1) | sw r13, 444(r1)
    sw r14, 448(r1) | sw r15, 452(r1)
    sw r16, 680(r1) | sw r17, 684(r1)
    sw r18, 688(r1) | sw r19, 692(r1)
    sw r20, 696(r1) | sw r21, 700(r1)
    sw r22, 704(r1) | sw r23, 708(r1)
    addi r5, r0, 1
    psel r4, r5, r0, p7
    addi r3, r4, 0
    psel r4, r5, r0, p6 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p5 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p4 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p3 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p2 | slli r3, r3, 1
    or r3, r3, r4
    psel r4, r5, r0, p1 | slli r3, r3, 1
    or r3, r3, r4
    sw r3, 740(r1)
# Restore the interrupted thread's winbase/rotation before entering C.
    lw r2, 140(r1)
    srwr winbase, r2
    lw r2, 144(r1)
    srwr rot_num_base, r2
    lw r2, 148(r1)
    srwr rot_num_size, r2
    lw r2, 152(r1)
    srwr rot_num_cur, r2
    lw r2, 156(r1)
    srwr rot_pred_base, r2
    lw r2, 160(r1)
    srwr rot_pred_size, r2
    lw r2, 164(r1)
    srwr rot_pred_cur, r2
    addi r14, r1, 0
    addi r8, r1, 0
    call __vsa_irq_handle
# r8 = Context* returned by the dispatcher (may belong to another thread).
    addi r1, r8, 0
    addi r2, r0, 0
    srwr rot_num_base, r2
    srwr rot_num_size, r2
    srwr rot_num_cur, r2
    srwr rot_pred_base, r2
    srwr rot_pred_size, r2
    srwr rot_pred_cur, r2
# Restore physical windows 0..7 (identity mapping; rotation enabled later).
# --- restore window 0 ---
    addi r2, r0, 0
    srwr winbase, r2
    lw r24, 168(r1) | lw r25, 172(r1)
    lw r26, 176(r1) | lw r27, 180(r1)
    lw r28, 184(r1) | lw r29, 188(r1)
    lw r30, 192(r1) | lw r31, 196(r1)
    lw r8, 200(r1) | lw r9, 204(r1)
    lw r10, 208(r1) | lw r11, 212(r1)
    lw r12, 216(r1) | lw r13, 220(r1)
    lw r14, 224(r1) | lw r15, 228(r1)
    lw r16, 456(r1) | lw r17, 460(r1)
    lw r18, 464(r1) | lw r19, 468(r1)
    lw r20, 472(r1) | lw r21, 476(r1)
    lw r22, 480(r1) | lw r23, 484(r1)
    lw r3, 712(r1)
    andi r4, r3, 1
    pcmp.r p1, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p2, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p3, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p4, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p5, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p6, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p7, r4, r0, ne
# --- restore window 1 ---
    addi r2, r0, 1
    srwr winbase, r2
    lw r24, 200(r1) | lw r25, 204(r1)
    lw r26, 208(r1) | lw r27, 212(r1)
    lw r28, 216(r1) | lw r29, 220(r1)
    lw r30, 224(r1) | lw r31, 228(r1)
    lw r8, 232(r1) | lw r9, 236(r1)
    lw r10, 240(r1) | lw r11, 244(r1)
    lw r12, 248(r1) | lw r13, 252(r1)
    lw r14, 256(r1) | lw r15, 260(r1)
    lw r16, 488(r1) | lw r17, 492(r1)
    lw r18, 496(r1) | lw r19, 500(r1)
    lw r20, 504(r1) | lw r21, 508(r1)
    lw r22, 512(r1) | lw r23, 516(r1)
    lw r3, 716(r1)
    andi r4, r3, 1
    pcmp.r p1, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p2, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p3, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p4, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p5, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p6, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p7, r4, r0, ne
# --- restore window 2 ---
    addi r2, r0, 2
    srwr winbase, r2
    lw r24, 232(r1) | lw r25, 236(r1)
    lw r26, 240(r1) | lw r27, 244(r1)
    lw r28, 248(r1) | lw r29, 252(r1)
    lw r30, 256(r1) | lw r31, 260(r1)
    lw r8, 264(r1) | lw r9, 268(r1)
    lw r10, 272(r1) | lw r11, 276(r1)
    lw r12, 280(r1) | lw r13, 284(r1)
    lw r14, 288(r1) | lw r15, 292(r1)
    lw r16, 520(r1) | lw r17, 524(r1)
    lw r18, 528(r1) | lw r19, 532(r1)
    lw r20, 536(r1) | lw r21, 540(r1)
    lw r22, 544(r1) | lw r23, 548(r1)
    lw r3, 720(r1)
    andi r4, r3, 1
    pcmp.r p1, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p2, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p3, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p4, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p5, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p6, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p7, r4, r0, ne
# --- restore window 3 ---
    addi r2, r0, 3
    srwr winbase, r2
    lw r24, 264(r1) | lw r25, 268(r1)
    lw r26, 272(r1) | lw r27, 276(r1)
    lw r28, 280(r1) | lw r29, 284(r1)
    lw r30, 288(r1) | lw r31, 292(r1)
    lw r8, 296(r1) | lw r9, 300(r1)
    lw r10, 304(r1) | lw r11, 308(r1)
    lw r12, 312(r1) | lw r13, 316(r1)
    lw r14, 320(r1) | lw r15, 324(r1)
    lw r16, 552(r1) | lw r17, 556(r1)
    lw r18, 560(r1) | lw r19, 564(r1)
    lw r20, 568(r1) | lw r21, 572(r1)
    lw r22, 576(r1) | lw r23, 580(r1)
    lw r3, 724(r1)
    andi r4, r3, 1
    pcmp.r p1, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p2, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p3, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p4, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p5, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p6, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p7, r4, r0, ne
# --- restore window 4 ---
    addi r2, r0, 4
    srwr winbase, r2
    lw r24, 296(r1) | lw r25, 300(r1)
    lw r26, 304(r1) | lw r27, 308(r1)
    lw r28, 312(r1) | lw r29, 316(r1)
    lw r30, 320(r1) | lw r31, 324(r1)
    lw r8, 328(r1) | lw r9, 332(r1)
    lw r10, 336(r1) | lw r11, 340(r1)
    lw r12, 344(r1) | lw r13, 348(r1)
    lw r14, 352(r1) | lw r15, 356(r1)
    lw r16, 584(r1) | lw r17, 588(r1)
    lw r18, 592(r1) | lw r19, 596(r1)
    lw r20, 600(r1) | lw r21, 604(r1)
    lw r22, 608(r1) | lw r23, 612(r1)
    lw r3, 728(r1)
    andi r4, r3, 1
    pcmp.r p1, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p2, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p3, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p4, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p5, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p6, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p7, r4, r0, ne
# --- restore window 5 ---
    addi r2, r0, 5
    srwr winbase, r2
    lw r24, 328(r1) | lw r25, 332(r1)
    lw r26, 336(r1) | lw r27, 340(r1)
    lw r28, 344(r1) | lw r29, 348(r1)
    lw r30, 352(r1) | lw r31, 356(r1)
    lw r8, 360(r1) | lw r9, 364(r1)
    lw r10, 368(r1) | lw r11, 372(r1)
    lw r12, 376(r1) | lw r13, 380(r1)
    lw r14, 384(r1) | lw r15, 388(r1)
    lw r16, 616(r1) | lw r17, 620(r1)
    lw r18, 624(r1) | lw r19, 628(r1)
    lw r20, 632(r1) | lw r21, 636(r1)
    lw r22, 640(r1) | lw r23, 644(r1)
    lw r3, 732(r1)
    andi r4, r3, 1
    pcmp.r p1, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p2, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p3, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p4, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p5, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p6, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p7, r4, r0, ne
# --- restore window 6 ---
    addi r2, r0, 6
    srwr winbase, r2
    lw r24, 360(r1) | lw r25, 364(r1)
    lw r26, 368(r1) | lw r27, 372(r1)
    lw r28, 376(r1) | lw r29, 380(r1)
    lw r30, 384(r1) | lw r31, 388(r1)
    lw r8, 392(r1) | lw r9, 396(r1)
    lw r10, 400(r1) | lw r11, 404(r1)
    lw r12, 408(r1) | lw r13, 412(r1)
    lw r14, 416(r1) | lw r15, 420(r1)
    lw r16, 648(r1) | lw r17, 652(r1)
    lw r18, 656(r1) | lw r19, 660(r1)
    lw r20, 664(r1) | lw r21, 668(r1)
    lw r22, 672(r1) | lw r23, 676(r1)
    lw r3, 736(r1)
    andi r4, r3, 1
    pcmp.r p1, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p2, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p3, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p4, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p5, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p6, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p7, r4, r0, ne
# --- restore window 7 ---
    addi r2, r0, 7
    srwr winbase, r2
    lw r24, 392(r1) | lw r25, 396(r1)
    lw r26, 400(r1) | lw r27, 404(r1)
    lw r28, 408(r1) | lw r29, 412(r1)
    lw r30, 416(r1) | lw r31, 420(r1)
    lw r8, 424(r1) | lw r9, 428(r1)
    lw r10, 432(r1) | lw r11, 436(r1)
    lw r12, 440(r1) | lw r13, 444(r1)
    lw r14, 448(r1) | lw r15, 452(r1)
    lw r16, 680(r1) | lw r17, 684(r1)
    lw r18, 688(r1) | lw r19, 692(r1)
    lw r20, 696(r1) | lw r21, 700(r1)
    lw r22, 704(r1) | lw r23, 708(r1)
    lw r3, 740(r1)
    andi r4, r3, 1
    pcmp.r p1, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p2, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p3, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p4, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p5, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p6, r4, r0, ne | srli r3, r3, 1
    andi r4, r3, 1
    pcmp.r p7, r4, r0, ne
    lw r2, 144(r1)
    srwr rot_num_base, r2
    lw r2, 148(r1)
    srwr rot_num_size, r2
    lw r2, 152(r1)
    srwr rot_num_cur, r2
    lw r2, 156(r1)
    srwr rot_pred_base, r2
    lw r2, 160(r1)
    srwr rot_pred_size, r2
    lw r2, 164(r1)
    srwr rot_pred_cur, r2
    lw r2, 140(r1)
    srwr winbase, r2
    lw r2, 136(r1)
    csrw mepc, r2
    lw r2, 132(r1)
    csrw mstatus, r2
# Restore GPRs in the target window.  gpr[8..15] (o) / gpr[16..23] (l) /
# gpr[24..31] (i) land in the target window's shared/locals; gpr[1] is
# loaded last because it is the frame base.
    lw r2, 8(r1) | lw r3, 12(r1)
    lw r4, 16(r1) | lw r5, 20(r1)
    lw r6, 24(r1) | lw r7, 28(r1)
    lw r8, 32(r1) | lw r9, 36(r1)
    lw r10, 40(r1) | lw r11, 44(r1)
    lw r12, 48(r1) | lw r13, 52(r1)
    lw r14, 56(r1) | lw r15, 60(r1)
    lw r16, 64(r1) | lw r17, 68(r1)
    lw r18, 72(r1) | lw r19, 76(r1)
    lw r20, 80(r1) | lw r21, 84(r1)
    lw r22, 88(r1) | lw r23, 92(r1)
    lw r24, 96(r1) | lw r25, 100(r1)
    lw r26, 104(r1) | lw r27, 108(r1)
    lw r28, 112(r1) | lw r29, 116(r1)
    lw r30, 120(r1) | lw r31, 124(r1)
    lw r1, 4(r1)
    mret
