# test10_irq.s -- VSA32 v0.13 timer interrupt + CLINT + UART16550 (flat, --pack)
# Covers: CLINT mtime/mtimecmp, mip.MTIP, mie.MTIE + mstatus.MIE gating,
# interrupt entry mcause=0x80000007 / mepc=next bundle / mstatus update,
# mret return, handler advancing mtimecmp, UART16550 register model.
# Success: sys 0. Failure: sys N.

    # ---- mtvec = handler
    la r5, handler
    csrw mtvec, r5
    # ---- mtimecmp = 0 -> MTIP pending (MIE still 0)
    li r5, 0x02004000
    sw r0, 0(r5)
    sw r0, 4(r5)
    # ---- mie.MTIE = 1 (0x80), mstatus.MIE = 0
    li r5, 0x80
    csrw mie, r5
    li r20, 0                  # handler counter
    # MTIP must read as 1 in mip now
    csrr r6, mip
    li r7, 0x80
    bne r6, r7, fail1
    # MIE=0: timer pending but no interrupt over a short busy loop
    li r8, 40
no_irq_loop:
    addi r8, r8, -1
    bne r8, r0, no_irq_loop
    bne r20, r0, fail2
    # ---- enable MIE: immediate interrupt at next bundle boundary
    csrsi mstatus, 8
    nop
    nop
    # handler advanced mtimecmp by 200: MTIP should be clear now
    csrr r6, mip
    bne r6, r0, fail3
    bne r20, r0, wait_ok       # at least one interrupt arrived
fail_wait:
    j fail4
wait_ok:
    # ---- wait for 3 interrupts while spinning
wait_loop:
    li r9, 3
    bgeu r20, r9, wait_done
    addi r10, r10, 1
    j wait_loop
wait_done:
    csrci mstatus, 8
    # exactly 3 interrupts
    bne r20, r9, fail5
    # mcause recorded by handler = 0x80000007
    li r8, 0x80000007
    bne r22, r8, fail6
    # mip.MTIP is 0 after handler moved mtimecmp ahead
    csrr r6, mip
    bne r6, r0, fail7
    # saved mepc lies inside wait_loop..wait_done
    la r5, wait_loop
    bltu r21, r5, fail8
    la r6, wait_done
    bgeu r21, r6, fail8
    # mptip seen by handler was 1
    li r8, 0x80
    andi r7, r28, 0x80
    bne r7, r8, fail9
    # mstatus after traps/mret: MPP=3, MPIE=1, MIE=0 (we cleared it)
    csrr r6, mstatus
    li r8, 0x1888
    and r7, r6, r8
    li r8, 0x1880
    bne r7, r8, fail10
    # ---- CLINT mtimecmp readback (64-bit, low/high)
    li r5, 0x02004000
    li r6, 0x12345678
    sw r6, 0(r5)
    lw r7, 0(r5)
    bne r7, r6, fail11
    li r6, 0x9ABCDEF0
    sw r6, 4(r5)
    lw r7, 4(r5)
    bne r7, r6, fail11
    # ---- CLINT mtime write + readback
    li r5, 0x0200BFF8
    li r6, 0x40000000
    sw r6, 0(r5)
    lw r7, 0(r5)
    bltu r7, r6, fail12
    lw r8, 4(r5)
    bne r8, r0, fail12
    # ---- UART16550 register model
    li r5, 0x10000000
    lbu r6, 5(r5)              # LSR
    andi r6, r6, 0x20
    beq r6, r0, fail13
    li r6, 0x80
    sb r6, 3(r5)               # LCR: DLAB=1
    li r6, 0x5A
    sb r6, 0(r5)               # DLL
    li r6, 0xA5
    sb r6, 1(r5)               # DLM
    lbu r7, 0(r5)
    li r8, 0x5A
    bne r7, r8, fail14
    lbu r7, 1(r5)
    li r8, 0xA5
    bne r7, r8, fail14
    li r6, 0x03
    sb r6, 3(r5)               # LCR: DLAB=0, 8N1
    lbu r7, 3(r5)
    bne r7, r6, fail14
    li r6, 0x77
    sb r6, 7(r5)               # SCR
    lbu r7, 7(r5)
    bne r7, r6, fail14
    li r6, 0x0B
    sb r6, 4(r5)               # MCR
    lbu r7, 4(r5)
    bne r7, r6, fail14
    li r6, 0x05
    sb r6, 1(r5)               # IER
    lbu r7, 1(r5)
    bne r7, r6, fail14
    li r6, 0xC7
    sb r6, 2(r5)               # FCR write
    lbu r7, 2(r5)              # IIR read: 0x01 (no pending interrupt)
    li r8, 0x01
    bne r7, r8, fail15
    lbu r7, 5(r5)              # LSR: THRE|TEMT
    li r8, 0x60
    bne r7, r8, fail15
    lbu r7, 6(r5)              # MSR: 0
    bne r7, r0, fail15
    sys 0

handler:
    csrr r22, mcause
    csrr r21, mepc
    csrr r28, mip
    addi r20, r20, 1
    li r25, 0x0200BFF8
    lw r27, 0(r25)             # mtime low
    li r26, 0x02004000
    addi r27, r27, 200
    sw r27, 0(r26)             # mtimecmp low
    sw r0, 4(r26)              # mtimecmp high
    mret

fail1:
    sys 1
fail2:
    sys 2
fail3:
    sys 3
fail4:
    sys 4
fail5:
    sys 5
fail6:
    sys 6
fail7:
    sys 7
fail8:
    sys 8
fail9:
    sys 9
fail10:
    sys 10
fail11:
    sys 11
fail12:
    sys 12
fail13:
    sys 13
fail14:
    sys 14
fail15:
    sys 15
