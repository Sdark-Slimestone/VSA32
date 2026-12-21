# explicit bundle test: auipc_hi/addi_lo split + data label relocation + guard
# exit 0 = pass; exit N = check N failed.
_start:
    auipc_hi g4, tbl | addi g5, g0, 1
    addi g6, g0, 2
    addi_lo g4, g4, tbl | add g5, g5, g6
    lw g7, 0(g4)
    lw o0, 0(g7)
    li o1, 0x44434241
    pcmp.r p1, o0, o1, eq
    jal g0, ok ? p1
    sys 1
ok:
    li o2, 3
    pcmp.r p1, g5, o2, eq
    jal g0, done ? p1
    sys 2
done:
    sys 0
.data
msg:
    .word 0x44434241
tbl:
    .word msg
