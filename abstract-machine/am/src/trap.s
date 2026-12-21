# VSA32 v0.13 trap entry + context save/restore (explicit bundles, flat/nowin ABI)
# Context layout (140B, matches am.h):
#   gpr[0..31] @ 4*i, mcause @ 128, mstatus @ 132, mepc @ 136
# Trap frame reserves 144B on the current thread stack (16B aligned):
#   r14(original sp) is stored into gpr[14] (offset 56); other GPRs at 4*i.
# After C dispatcher returns a Context* in r8, restore all GPRs + CSRs and mret.
    .globl __vsa_trap_vector
__vsa_trap_vector:
    addi r14, r14, -144
    sw r1, 4(r14)
    addi r1, r14, 144
    sw r1, 56(r14)
    sw r2, 8(r14)
    sw r3, 12(r14)
    sw r4, 16(r14)
    sw r5, 20(r14)
    sw r6, 24(r14)
    sw r7, 28(r14)
    sw r8, 32(r14)
    sw r9, 36(r14)
    sw r10, 40(r14)
    sw r11, 44(r14)
    sw r12, 48(r14)
    sw r13, 52(r14)
    sw r15, 60(r14)
    sw r16, 64(r14)
    sw r17, 68(r14)
    sw r18, 72(r14)
    sw r19, 76(r14)
    sw r20, 80(r14)
    sw r21, 84(r14)
    sw r22, 88(r14)
    sw r23, 92(r14)
    sw r24, 96(r14)
    sw r25, 100(r14)
    sw r26, 104(r14)
    sw r27, 108(r14)
    sw r28, 112(r14)
    sw r29, 116(r14)
    sw r30, 120(r14)
    sw r31, 124(r14)
    csrr r1, mepc
    sw r1, 136(r14)
    csrr r1, mcause
    sw r1, 128(r14)
    csrr r1, mstatus
    sw r1, 132(r14)
    addi r8, r14, 0
    call __vsa_irq_handle
    addi r14, r8, 0
    lw r1, 136(r14)
    csrw mepc, r1
    lw r1, 132(r14)
    csrw mstatus, r1
    lw r1, 4(r14)
    lw r2, 8(r14)
    lw r3, 12(r14)
    lw r4, 16(r14)
    lw r5, 20(r14)
    lw r6, 24(r14)
    lw r7, 28(r14)
    lw r8, 32(r14)
    lw r9, 36(r14)
    lw r10, 40(r14)
    lw r11, 44(r14)
    lw r12, 48(r14)
    lw r13, 52(r14)
    lw r15, 60(r14)
    lw r16, 64(r14)
    lw r17, 68(r14)
    lw r18, 72(r14)
    lw r19, 76(r14)
    lw r20, 80(r14)
    lw r21, 84(r14)
    lw r22, 88(r14)
    lw r23, 92(r14)
    lw r24, 96(r14)
    lw r25, 100(r14)
    lw r26, 104(r14)
    lw r27, 108(r14)
    lw r28, 112(r14)
    lw r29, 116(r14)
    lw r30, 120(r14)
    lw r31, 124(r14)
    lw r14, 56(r14)
    mret
