# VSA32 手写汇编 helper（flat；ABI 与 LLVM 生成的代码一致）
# 入口：win 1；参数 i0-i5（r24-r29）；返回值 i0；出口：win -1 ; jalr g0, o7, 0

vsa_pred:
    win 1
    li   i2, 10
    pcmp.r p1, i0, i2, lt
    notp p2, p1
    wait 0
    li   i3, 0
    addi i3, g0, 111 ? p1
    addi i3, g0, 222 ? p2
    addi i0, i3, 0
    win -1
    jalr g0, o7, 0

vsa_apb:
    win 1
    srwr aau_base0, i0
    li   i2, 4
    srwr aau_stride0, i2
    srwr aau_count0, i2
    li   i2, 2
    srwr aau_ctrl0, i2
    pfstrm 0
    li   i2, 0
    mova i3, 0
    add  i2, i2, i3
    mova i3, 0
    add  i2, i2, i3
    mova i3, 0
    add  i2, i2, i3
    mova i3, 0
    add  i2, i2, i3
    addi i0, i2, 0
    win -1
    jalr g0, o7, 0

vsa_rot:
    win 1
    li   i2, 8
    srwr rot_num_size, i2
    li   i2, 0
    srwr rot_num_base, i2
    srwr rot_num_cur, i2
    li   i2, 77
    mv   l0, i2
    rot  1
    li   i2, 88
    mv   l0, i2
    addi i0, l0, 0
    li   i2, 0
    srwr rot_num_size, i2
    win -1
    jalr g0, o7, 0
