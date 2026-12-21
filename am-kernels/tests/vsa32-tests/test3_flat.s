# VSA32 flat源码 + --pack 自动打包自检
# 退出码 0 = pass；N = 第 N 项失败

_start:
    li   o6, 0x80100000
# 1: 求和 1..10 = 55（分支循环）
    li   g3, 0
    li   g4, 1
loop:
    add  g3, g3, g4
    addi g4, g4, 1
    li   g5, 11
    blt  g4, g5, loop
    li   g6, 55
    pcmp.r p1, g3, g6, eq
    jal  g0, ok1 ? p1
    sys  1
ok1:
# 2: 访存 + 非对齐
    li   g3, 0x80020000
    li   g4, 0x12345678
    sw   g4, 0(g3)
    lw   g5, 0(g3)
    pcmp.r p1, g5, g4, eq
    jal  g0, ok2 ? p1
    sys  2
ok2:
# 3: 谓词 + psel + guard
    li   g3, 1
    li   g4, 2
    pcmp.r p1, g3, g4, lt
    psel g5, g3, g4, p1
    li   g6, 1
    pcmp.r p2, g5, g6, eq
    jal  g0, ok3 ? p2
    sys  3
ok3:
# 4: 窗口调用 / ret 伪指令
    li   o0, 10
    call func
    li   g4, 42
    pcmp.r p1, o0, g4, eq
    jal  g0, ok4 ? p1
    sys  4
ok4:
# 5: la + jalr 间接跳
    la   g5, jt
    jalr g6, g5, 0
    sys  6
jt:
# 6: M 组
    li   g3, 6
    li   g4, 7
    mul  g5, g3, g4
    li   g6, 42
    pcmp.r p1, g5, g6, eq
    jal  g0, ok7 ? p1
    sys  7
ok7:
# 7: winbase 回到 0
    srrd g4, winbase
    pcmp.r p1, g4, g0, eq
    jal  g0, ok8 ? p1
    sys  8
ok8:
    li   i0, 0
    sys  0

func:
    winmove 1
    addi i0, i0, 32
    ret
