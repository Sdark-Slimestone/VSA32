# v0.10 APB 32-area / 8-bit SREG 名称与高 area 手写测试（flat + --pack）
# area31 = {5,6,7,8}、area8 = {10,20} 同时活跃；SREG 名称 aau_*31/8
# 映射到 64+4*area+k（area31: 188..191，area8: 96..99），旧 64+8a 废弃。
.data
.p2align 2
arr31:
    .word 5, 6, 7, 8
arr8:
    .word 10, 20
.text
_start:
    la   g1, arr31
    li   g2, 4
    srwr aau_base31, g1
    srwr aau_stride31, g2
    srwr aau_count31, g2
    li   g3, 2
    srwr aau_ctrl31, g3
    la   g4, arr8
    srwr aau_base8, g4
    srwr aau_stride8, g2
    li   g5, 2
    srwr aau_count8, g5
    srwr aau_ctrl8, g3
    # 读回高 area 配置（8-bit SREG 编号编码验证）
    srrd g7, aau_ctrl31
    bne  g7, g3, fail
    srrd g7, aau_base31
    bne  g7, g1, fail
    srrd g7, aau_count8
    bne  g7, g5, fail
    # 两个 area 同时活跃
    pfstrm 31
    pfstrm 8
    li   g6, 0
    mova g7, 31
    add  g6, g6, g7
    mova g7, 8
    add  g6, g6, g7
    mova g7, 31
    add  g6, g6, g7
    mova g7, 8
    add  g6, g6, g7
    mova g7, 31
    add  g6, g6, g7
    mova g7, 31
    add  g6, g6, g7
    pfend 31
    pfend 8
    li   g7, 56          # 5+6+7+8+10+20
    bne  g6, g7, fail
    sys  0
fail:
    sys  1
