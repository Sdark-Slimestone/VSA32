# v0.11 可编程预取微程序自检（flat + --pack）
# 微程序：3 行 × 每行 4 个 int（行宽 16 字节），每行发一次 PF；主循环 12 次 MOVA
# 累加 arr[0..11] = 78，BAP/EAP + 2D 行推进循环全部走通则 exit 0。
.data
.p2align 3
fapb_prog:
    .fapb set_r 0, 3          # mreg0 = 3 行
    .fapb set_ctrl 0, 2       # 4 字节元素
    .fapb set_stride 0, 4     # 行内 stride 4
    .fapb set_count 0, 4      # 每行 4 个记录
    .fapb set_base 0, arr     # 第 0 行基址（数据符号重定位）
    .fapb pf 0                # 取 4 个 -> FIFO（16 深，必要时背压）
    .fapb add_base 0, 16      # 下一行
    .fapb djnz 0, -3          # mreg0--，非 0 跳回 PF（-3 条指令）
    .fapb stop
.p2align 2
arr:
    .word 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12
.text
_start:
    la   g5, fapb_prog
    bap  g5
    li   g3, 0
    li   g4, 12
loop:
    mova g6, 0
    add  g3, g3, g6
    addi g4, g4, -1
    bne  g4, g0, loop
    eap
    li   g7, 78
    beq  g3, g7, pass
    sys  1
pass:
    sys  0
