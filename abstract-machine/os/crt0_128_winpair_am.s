# VSA32-128 optional crt0 for the opt-in window-pair ABI.
# Same startup/virtual-window scheme as crt0_128.s, plus the marker required by
# --win-pair and a handler for exact paired bundles: the trapping call/return
# was cancelled as a whole.  The simulator latches the cancelled JAL/JALR
# target into read-only CSR winpair_tgt (0xCC0) when the WIN trap comes from a
# valid pair, and 0 for a standalone WIN.  For a paired call the handler writes
# the cancelled link (EPC+16) into caller o7 (aliased by i7 while in window 7,
# saved at frame offset 132) so the callee sees the correct i7; for a paired
# return it redirects ERET to the latched target.  Standalone WIN still uses
# EPC+=16.  Read the handover doc before pairing this startup with paired code.
    .globl __vsa_winpair_handler
__vsa_winpair_handler:
_start:
    lui  o6, 0x80100 | auipc_hi g1, _vwin_trap
    addi_lo g1, g1, _vwin_trap
    la r8, vsa_mainargs | srwr trapvec, g1
    call main
    beq  o0, g0, ok | srwr trapvec, g0
    sys  1
ok:
    sys  0
_vwin_trap:
srrd o0, trap_cw
addi o1, g0, 7
beq o0, o1, fatal
srrd o0, ecause
addi o1, g0, 6
beq o0, o1, vwin
addi o1, g0, 1
beq o0, o1, overflow
addi o1, g0, 0x100
blt o0, o1, fatal
srli o1, o0, 12
beq o1, g0, sys_trap
j fatal
sys_trap:
srrd o0, einfo
srwr trapvec, g0
beq o0, g0, sys_zero | addi o1, g0, 0
sys 1
sys_zero:
sys 0
fatal:
srwr trapvec, g0
sys 1
overflow:
    # On a paired WIN trap the hardware latches the cancelled JAL/JALR target
    # into read-only CSR 0xCC0 (winpair_tgt); standalone WIN traps latch 0.
    # No instruction-memory load is needed in the handler (important for slow
    # memory models).  For a paired call, software supplies the cancelled link
    # to caller o7 (aliased by i7 while in window 7) and redirects ERET.
    csrr o2, winpair_tgt
    lui o0, 0x87F00 | srrd o4, epc
    srwr vwin_sp, o0 | beq o2, g0, overflow_nopair
    addi o4, o4, 16 | addi o2, o2, -16
    addi i7, o4, 0 | srwr epc, o2
    jal o7, save_frame
overflow_after:
    addi o1, g0, 1
    srwr vwin_depth, o1 | j setup_common
overflow_nopair:
    jal o7, save_frame
    j overflow_after
vwin:
    srrd o0, einfo
    addi o1, g0, 1
    beq o0, o1, vpush
    addi o1, g0, -1
    beq o0, o1, vpop
    j fatal
vpush:
    srrd o0, vwin_depth | addi o1, g0, 1024
    bge o0, o1, fatal
    csrr o2, winpair_tgt
    srrd o4, epc | beq o2, g0, vpush_nopair
    addi o4, o4, 16 | addi o2, o2, -16
    addi i7, o4, 0 | srwr epc, o2
    jal o7, save_frame
vpush_after:
    srrd o1, vwin_depth
    addi o1, o1, 1
    srwr vwin_depth, o1 | j setup_common
vpush_nopair:
    jal o7, save_frame
    j vpush_after
setup_common:
    addi o1, g0, 6
    srwr winbase, o1
    srrd o0, vwin_sp
    lw i0, 104(o0) | lw i1, 108(o0)
    lw i2, 112(o0) | lw i3, 116(o0)
    lw i4, 120(o0) | lw i5, 124(o0)
    lw i6, 128(o0) | lw i7, 132(o0) | srrd o1, epc
    addi o1, o1, 16
    srwr epc, o1
    addi o1, g0, 6
    srwr trap_cw, o1
    eret
save_frame:
    srrd o0, vwin_sp
    addi o0, o0, -160
    srwr vwin_sp, o0
    sw i0, 104(o0) | addi o1, g0, 6
    sw i1, 108(o0)
    sw i2, 112(o0)
    sw i3, 116(o0)
    sw i4, 120(o0)
    sw i5, 124(o0)
    sw i6, 128(o0)
    sw i7, 132(o0) | srwr winbase, o1
    srrd o0, vwin_sp
    # predicates packed: bit0=p1 ... bit6=p7 in one word at 64(o0)
    sw i0, 72(o0) | addi o1, g0, 1 | psel o5, o1, g0, p7
    sw i1, 76(o0) | slli o5, o5, 1 | psel o2, o1, g0, p6
    sw i2, 80(o0) | or o5, o5, o2 | psel o3, o1, g0, p5
    sw i3, 84(o0) | slli o5, o5, 1 | psel o2, o1, g0, p4
    sw i4, 88(o0) | or o5, o5, o2 | psel o3, o1, g0, p3
    sw i5, 92(o0) | slli o5, o5, 1 | psel o2, o1, g0, p2
    sw i6, 96(o0) | or o5, o5, o2 | psel o3, o1, g0, p1
    sw i7, 100(o0) | slli o5, o5, 1
    or o5, o5, o3 | srrd o2, rot_num_size
    sw o5, 64(o0)
    beq o2, g0, save_rot_off
    srrd o2, rot_num_base
    sw o2, 136(o0) | srrd o2, rot_num_size
    sw o2, 140(o0) | srrd o2, rot_num_cur
    addi o3, g0, 0 | addi o4, g0, 8
    sw o2, 144(o0)
    srwr rot_num_base, o3
    srwr rot_num_size, o4
    srwr rot_num_cur, o3
    sw l0, 0(o0)
    sw l1, 4(o0)
    sw l2, 8(o0)
    sw l3, 12(o0)
    sw l4, 16(o0)
    sw l5, 20(o0)
    sw l6, 24(o0)
    sw l7, 28(o0)
    lw o2, 136(o0)
    srwr rot_num_base, o2
    lw o2, 140(o0)
    srwr rot_num_size, o2
    lw o2, 144(o0)
    srwr rot_num_cur, o2
    j save_rot_done
save_rot_off:
    sw l0, 0(o0)
    sw l1, 4(o0)
    sw l2, 8(o0)
    sw l3, 12(o0)
    sw l4, 16(o0)
    sw l5, 20(o0)
    sw l6, 24(o0)
    sw l7, 28(o0)
save_rot_done:
    addi o1, g0, 7
    srwr winbase, o1
    jalr g0, o7, 0
vpop:
    addi o1, g0, 6
    srwr winbase, o1
    srrd o0, vwin_sp
    addi o1, i0, 0
    sw o1, 104(o0)
    srrd o2, rot_num_size
    beq o2, g0, vpop_rot_off
    addi o3, g0, 0 | addi o4, g0, 8
    srwr rot_num_base, o3
    srwr rot_num_size, o4
    srwr rot_num_cur, o3
    lw l0, 0(o0) | lw l1, 4(o0)
    lw l2, 8(o0) | lw l3, 12(o0)
    lw l4, 16(o0) | lw l5, 20(o0)
    lw l6, 24(o0) | lw l7, 28(o0)
    lw o2, 136(o0) | srwr rot_num_base, o2
    lw o2, 140(o0)
    srwr rot_num_size, o2
    lw o2, 144(o0)
    srwr rot_num_cur, o2
    j vpop_rot_done
vpop_rot_off:
    lw l0, 0(o0) | lw l1, 4(o0)
    lw l2, 8(o0) | lw l3, 12(o0)
    lw l4, 16(o0) | lw l5, 20(o0)
    lw l6, 24(o0) | lw l7, 28(o0)
vpop_rot_done:
    lw i0, 72(o0) | addi o1, g0, 7
    lw o5, 64(o0) | lw i1, 76(o0)
    lw i2, 80(o0) | andi o2, o5, 1
    lw i3, 84(o0) | pcmp.r p1, o2, g0, ne | srli o5, o5, 1
    lw i4, 88(o0) | andi o2, o5, 1
    lw i5, 92(o0) | lw i6, 96(o0) | pcmp.r p2, o2, g0, ne
    lw i7, 100(o0) | srli o5, o5, 1
    andi o2, o5, 1
    pcmp.r p3, o2, g0, ne | srli o5, o5, 1
    andi o2, o5, 1
    pcmp.r p4, o2, g0, ne | srli o5, o5, 1
    andi o2, o5, 1
    pcmp.r p5, o2, g0, ne | srli o5, o5, 1
    andi o2, o5, 1
    pcmp.r p6, o2, g0, ne | srli o5, o5, 1
    andi o2, o5, 1
    pcmp.r p7, o2, g0, ne | srwr winbase, o1
    srrd o0, vwin_sp
    lw o1, 104(o0)
    addi i0, o1, 0 | lw o1, 108(o0)
    addi i1, o1, 0 | lw o1, 112(o0)
    addi i2, o1, 0 | lw o1, 116(o0)
    addi i3, o1, 0 | lw o1, 120(o0)
    addi i4, o1, 0 | lw o1, 124(o0)
    addi i5, o1, 0 | lw o1, 128(o0)
    addi i6, o1, 0 | lw o1, 132(o0)
    addi i7, o1, 0 | addi o1, o0, 160
    srwr vwin_sp, o1
    srrd o1, vwin_depth
    addi o1, o1, -1
    srwr vwin_depth, o1 | addi o1, g0, 6
    # Paired return: hardware latched the cancelled JALR target (old callee
    # r31) in winpair_tgt; standalone WIN -1 latches 0 and uses EPC+=16.
    csrr o2, winpair_tgt
    beq o2, g0, vpop_old | srwr trap_cw, o1
    srwr epc, o2
    j vpop_common
vpop_old:
    srrd o2, epc
    addi o2, o2, 16
    srwr epc, o2
vpop_common:
    eret
