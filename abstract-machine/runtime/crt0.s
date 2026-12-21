# VSA32 v0.8 crt0 (explicit bundles) + TRAPVEC handler installation.
# User windows cw 0..6; cw=7 reserved for the virtual-window handler _vwin_trap.
# Exit path clears TRAPVEC in the same bundle as the branch; SYS sees it cleared.
_start:
    lui  o6, 0x80100 | auipc_hi g1, _vwin_trap
    addi_lo g1, g1, _vwin_trap
    jal r15, main | srwr trapvec, g1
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
lui o0, 0x87F00
srwr vwin_sp, o0
jal o7, save_frame
addi o1, g0, 1
srwr vwin_depth, o1
j setup_common
vwin:
srrd o0, einfo
addi o1, g0, 1
beq o0, o1, vpush
addi o1, g0, -1
beq o0, o1, vpop
j fatal
vpush:
srrd o0, vwin_depth
addi o1, g0, 1024
bge o0, o1, fatal
jal o7, save_frame
srrd o1, vwin_depth
addi o1, o1, 1
srwr vwin_depth, o1
j setup_common
setup_common:
addi o1, g0, 6
srwr winbase, o1
srrd o0, vwin_sp
lw i0, 104(o0) | lw i1, 108(o0)
lw i2, 112(o0) | lw i3, 116(o0)
lw i4, 120(o0) | lw i5, 124(o0)
lw i6, 128(o0) | lw i7, 132(o0) | srrd o1, epc
addi o1, o1, 32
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
sw i0, 72(o0) | addi o1, g0, 1
sw i1, 76(o0) | psel o2, o1, g0, p1 | psel o3, o1, g0, p2
sw i2, 80(o0)
sw i3, 84(o0)
sw i4, 88(o0)
sw i5, 92(o0)
sw i6, 96(o0)
sw i7, 100(o0)
sb o2, 64(o0) | psel o2, o1, g0, p3
sb o3, 65(o0) | psel o3, o1, g0, p4
sb o2, 66(o0) | psel o2, o1, g0, p5
sb o3, 67(o0) | psel o3, o1, g0, p6
sb o2, 68(o0) | psel o2, o1, g0, p7
sb o3, 69(o0)
sb o2, 70(o0) | srrd o2, rot_num_base
sw o2, 136(o0) | srrd o2, rot_num_size
sw o2, 140(o0) | srrd o2, rot_num_cur
addi o3, g0, 0 | addi o4, g0, 8 | sw o2, 144(o0)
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
sw l7, 28(o0) | srwr rot_num_base, o4
sw l0, 32(o0)
sw l1, 36(o0)
sw l2, 40(o0)
sw l3, 44(o0)
sw l4, 48(o0)
sw l5, 52(o0)
sw l6, 56(o0)
sw l7, 60(o0)
lw o2, 136(o0)
srwr rot_num_base, o2
lw o2, 140(o0)
srwr rot_num_size, o2
lw o2, 144(o0)
srwr rot_num_cur, o2
addi o1, g0, 7
srwr winbase, o1
jalr g0, o7, 0
vpop:
addi o1, g0, 6
srwr winbase, o1
srrd o0, vwin_sp
addi o3, g0, 0 | addi o4, g0, 8 | addi o1, i0, 0
sw o1, 104(o0) | srwr rot_num_base, o3
srwr rot_num_size, o4
srwr rot_num_cur, o3
lw l0, 0(o0) | lw l1, 4(o0)
lw l2, 8(o0) | lw l3, 12(o0)
lw l4, 16(o0) | lw l5, 20(o0)
lw l6, 24(o0) | lw l7, 28(o0) | srwr rot_num_base, o4
lw o2, 136(o0) | lw l0, 32(o0)
lw l1, 36(o0) | lw l2, 40(o0)
lw l3, 44(o0) | lw l4, 48(o0)
lw l5, 52(o0) | lw l6, 56(o0)
lw l7, 60(o0) | srwr rot_num_base, o2
lw o2, 140(o0)
srwr rot_num_size, o2
lw o2, 144(o0)
srwr rot_num_cur, o2
addi o1, g0, 7 | lb o2, 64(o0) | lw i0, 72(o0)
lw i1, 76(o0) | lw i2, 80(o0) | pcmp.r p1, o2, g0, ne
lb o2, 65(o0) | lw i3, 84(o0)
lw i4, 88(o0) | lw i5, 92(o0) | pcmp.r p2, o2, g0, ne
lb o2, 66(o0) | lw i6, 96(o0)
lw i7, 100(o0) | pcmp.r p3, o2, g0, ne | lb o2, 67(o0)
pcmp.r p4, o2, g0, ne | lb o2, 68(o0)
pcmp.r p5, o2, g0, ne | lb o2, 69(o0)
pcmp.r p6, o2, g0, ne | lb o2, 70(o0)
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
srwr vwin_depth, o1
srrd o1, epc
addi o1, o1, 32
srwr epc, o1
addi o1, g0, 6
srwr trap_cw, o1
eret
