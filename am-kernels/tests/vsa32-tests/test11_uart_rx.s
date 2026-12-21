# test11_uart_rx.s -- VSA32 v0.14 UART16550 RX + input injection (flat, --pack)
# Run with: --input tests/test11_uart_rx.in
# Input bytes (10): 'V' 'S' 'A' '3' '2' '\r' '\n' 0x00 0xFF '~'
# Covers: LSR.DR polling, RBR reads popping bytes in order, THR writes printing
# without consuming RX, DLAB=1 reading DLL (not RBR), empty stream -> RBR=0 and
# LSR=0x60 (DR=0), THR still works after exhaustion.
# Success: sys 0, stdout "[UART_RX PASS\n". Failure: sys N.

    li r5, 0x10000000          # UART base

    # 1) LSR before any read: DR=1, THRE|TEMT=1 -> 0x61
    lbu r6, 5(r5)
    li r8, 0x61
    bne r6, r8, fail1

    # 2) THR write prints '[' and must not consume an RX byte
    li r6, 0x5B
    sb r6, 0(r5)
    lbu r6, 5(r5)              # still 0x61 (10 bytes pending)
    li r8, 0x61
    bne r6, r8, fail2

    # 3) RBR read returns 'V' and pops it; reading RBR does not print
    lbu r7, 0(r5)
    li r8, 0x56
    bne r7, r8, fail3
    lbu r6, 5(r5)              # 9 bytes left -> still 0x61
    li r8, 0x61
    bne r6, r8, fail4

    # 4) DLAB=1: offset 0 reads DLL, does NOT consume next RX byte 'S'
    li r6, 0x80
    sb r6, 3(r5)               # LCR: DLAB=1
    li r6, 0x5A
    sb r6, 0(r5)               # DLL
    lbu r7, 0(r5)              # DLL=0x5A (not 'S'=0x53)
    li r8, 0x5A
    bne r7, r8, fail5
    li r6, 0x03
    sb r6, 3(r5)               # LCR: DLAB=0, 8N1
    lbu r7, 0(r5)              # next RX byte 'S'
    li r8, 0x53
    bne r7, r8, fail6

    # 5) remaining stream bytes in order
    lbu r7, 0(r5)              # 'A'
    li r8, 0x41
    bne r7, r8, fail7
    lbu r7, 0(r5)              # '3'
    li r8, 0x33
    bne r7, r8, fail8
    lbu r7, 0(r5)              # '2'
    li r8, 0x32
    bne r7, r8, fail9
    lbu r7, 0(r5)              # '\r'
    li r8, 0x0D
    bne r7, r8, fail10
    lbu r7, 0(r5)              # '\n'
    li r8, 0x0A
    bne r7, r8, fail11

    # 6) embedded NUL byte: DR=1 before the read, RBR returns 0
    lbu r6, 5(r5)
    li r8, 0x61
    bne r6, r8, fail12
    lbu r7, 0(r5)
    bne r7, r0, fail13

    lbu r7, 0(r5)              # 0xFF (lbu -> 255)
    li r8, 0xFF
    bne r7, r8, fail14
    lbu r7, 0(r5)              # '~'
    li r8, 0x7E
    bne r7, r8, fail15

    # 7) stream exhausted: LSR=0x60 (DR=0), RBR=0, LSR stays 0x60
    lbu r6, 5(r5)
    li r8, 0x60
    bne r6, r8, fail16
    lbu r7, 0(r5)
    bne r7, r0, fail17
    lbu r6, 5(r5)
    li r8, 0x60
    bne r6, r8, fail18

    # 8) THR write still prints after exhaustion: "UART_RX PASS\n"
    li r6, 0x55
    sb r6, 0(r5)
    li r6, 0x41
    sb r6, 0(r5)
    li r6, 0x52
    sb r6, 0(r5)
    li r6, 0x54
    sb r6, 0(r5)
    li r6, 0x5F
    sb r6, 0(r5)
    li r6, 0x52
    sb r6, 0(r5)
    li r6, 0x58
    sb r6, 0(r5)
    li r6, 0x20
    sb r6, 0(r5)
    li r6, 0x50
    sb r6, 0(r5)
    li r6, 0x41
    sb r6, 0(r5)
    li r6, 0x53
    sb r6, 0(r5)
    li r6, 0x53
    sb r6, 0(r5)
    li r6, 0x0A
    sb r6, 0(r5)
    sys 0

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
fail16:
    sys 16
fail17:
    sys 17
fail18:
    sys 18
