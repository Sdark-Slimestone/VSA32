# test9_csr.s -- VSA32 v0.12 Zicsr / SYSTEM semantics (flat source, --pack)
# Covers: csrrw/csrrs/csrrc/csrrwi/csrrsi/csrrci, rd=x0 / rs1=x0 / zimm=0
# rules, read-only CSR security, mstatus/mtvec/mepc masks, ecall/ebreak traps
# with a hand-written mtvec handler, mret return, mcycle/minstret/time.
# Success: sys 0.  Failure: sys N (N = first failing check).
# Handler uses r20-r23 (+ r24 scratch), main test uses r5-r19.

    li r5, 0x12345678
    csrr r6, mscratch          # old = 0
    bne r6, r0, fail1
    csrrw r7, mscratch, r5     # r7 = 0, mscratch = 0x12345678
    bne r7, r0, fail1
    csrr r6, mscratch
    bne r6, r5, fail2
    li r7, 0xF000
    csrrs r6, mscratch, r7     # r6 = 0x12345678, mscratch |= 0xF000
    li r8, 0x12345678
    bne r6, r8, fail3
    csrr r6, mscratch
    li r8, 0x1234F678
    bne r6, r8, fail3
    csrrc r6, mscratch, r7     # r6 = 0x1234F678, mscratch &= ~0xF000
    li r8, 0x1234F678
    bne r6, r8, fail4
    csrr r6, mscratch
    li r8, 0x12340678
    bne r6, r8, fail4
    csrrwi r6, mscratch, 31    # r6 = 0x12340678, mscratch = 31
    li r8, 0x12340678
    bne r6, r8, fail5
    csrr r6, mscratch
    li r8, 31
    bne r6, r8, fail5
    csrrci r6, mscratch, 0x1F  # r6 = 31, mscratch = 0
    li r8, 31
    bne r6, r8, fail6
    csrr r6, mscratch
    bne r6, r0, fail6
    csrrsi r6, mscratch, 5     # mscratch = 5
    csrrsi r6, mscratch, 2     # mscratch = 7
    csrrci r6, mscratch, 3     # mscratch = 4
    csrr r6, mscratch
    li r8, 4
    bne r6, r8, fail7
    csrrsi r6, mscratch, 0     # zimm=0: no write, r6 = 4
    li r8, 4
    bne r6, r8, fail7
    # rd=x0: write only (no read side effects)
    li r5, 0xABCD1234
    csrrw r0, mscratch, r5
    csrr r6, mscratch
    bne r6, r5, fail8
    csrrs r6, mscratch, r0     # rs1=x0: read only
    bne r6, r5, fail8
    csrrsi r6, mscratch, 0
    bne r6, r5, fail8
    # read-only constants
    csrr r6, misa
    lui r8, 0x40001            # 0x40001100
    addi r8, r8, 0x100
    bne r6, r8, fail9
    csrr r6, mvendorid
    bne r6, r0, fail9
    csrr r6, mhartid
    bne r6, r0, fail9
    csrrsi r6, misa, 0         # no-write access to RO CSR is legal
    lui r8, 0x40001
    addi r8, r8, 0x100
    bne r6, r8, fail9
    # mstatus write mask: MIE(3)|MPIE(7)|MPP(12:11)
    li r5, 0xFFFFFFFF
    csrw mstatus, r5
    csrr r6, mstatus
    li r8, 0x1888
    bne r6, r8, fail10
    csrw mstatus, r0
    csrr r6, mstatus
    bne r6, r0, fail10
    # mtvec direct: low 2 mode bits forced to 0
    la r5, handler
    ori r5, r5, 3
    csrw mtvec, r5
    csrr r6, mtvec
    la r7, handler
    bne r6, r7, fail11
    # mepc write/read: low 2 bits masked
    la r5, handler
    ori r5, r5, 3
    csrw mepc, r5
    csrr r6, mepc
    la r7, handler
    bne r6, r7, fail11
    # ecall trap: MPIE=1, MPP=3, MIE=0 before
    li r5, 0x1880
    csrw mstatus, r5
ecall_point:
    ecall
after_ecall:
    li r8, 11
    bne r20, r8, fail12        # mcause = 11
    bne r22, r0, fail12        # mtval = 0
    li r8, 0x1800
    bne r23, r8, fail12        # trap entry: MIE=0, MPIE=0, MPP=3
    la r8, after_ecall
    bne r21, r8, fail12        # mepc + 16 == after_ecall (VSA32-128)
    csrr r6, mstatus
    li r8, 0x1880
    bne r6, r8, fail12         # mret: MIE<-MPIE(0), MPIE<-1, MPP=3
    # ebreak -> mcause 3
    ebreak
    li r8, 3
    bne r20, r8, fail13
    # unknown CSR read -> illegal instruction (mcause 2, mtval = insn word)
    csrr r6, 0x7FF
    li r8, 2
    bne r20, r8, fail141
    beq r22, r0, fail142
    # write to a read-only CSR (mvendorid 0xF11) -> illegal
    csrrw r6, mvendorid, r5
    li r8, 2
    bne r20, r8, fail15
    # misa is WARL: writes are ignored, no trap
    li r20, 0x55
    csrw misa, r5
    li r8, 0x55
    bne r20, r8, fail15
    csrr r6, misa
    lui r8, 0x40001
    addi r8, r8, 0x100
    bne r6, r8, fail15
    # non-zero zimm write to a RO CSR -> illegal (csrsi mvendorid, 1);
    # zimm=0 is a no-write access and stays legal
    csrsi mvendorid, 0
    li r8, 0x55
    bne r20, r8, fail15
    csrsi mvendorid, 1
    li r8, 2
    bne r20, r8, fail15
    # mcycle / minstret advance; high halves 0
    csrr r10, mcycle
    csrr r11, minstret
    addi r12, r0, 1
    addi r12, r12, 1
    addi r12, r12, 1
    csrr r13, mcycle
    csrr r14, minstret
    bgeu r10, r13, fail16
    bgeu r11, r14, fail17
    csrr r15, mcycleh
    bne r15, r0, fail16
    csrr r15, minstreth
    bne r15, r0, fail17
    # user aliases cycle/instret match mcycle/minstret
    csrr r10, cycle
    csrr r11, instret
    csrr r13, mcycle
    csrr r14, minstret
    bltu r13, r10, fail19
    bltu r14, r11, fail19
    # CLINT mtime: mtimeh 0, monotonic, and time CSR tracks it
    li r16, 0x0200BFF8
    lw r17, 0(r16)
    csrr r18, time
    bltu r18, r17, fail18
    lw r19, 0(r16)
    bltu r19, r18, fail18
    lw r19, 4(r16)
    bne r19, r0, fail18
    # timeh alias reads 0 too
    csrr r19, timeh
    bne r19, r0, fail18
    # minstret delta sanity: >0 and < 64 over the block above
    sub r10, r14, r11
    beq r10, r0, fail17
    li r8, 64
    bgeu r10, r8, fail17
    sys 0

handler:
    csrr r20, mcause
    csrr r21, mepc
    csrr r22, mtval
    csrr r23, mstatus
    addi r21, r21, 16
    csrw mepc, r21
    li r24, 0x1800
    csrw mstatus, r24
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
fail141:
    sys 141
fail142:
    sys 142
fail15:
    sys 15
fail16:
    sys 16
fail17:
    sys 17
fail18:
    sys 18
fail19:
    sys 19
