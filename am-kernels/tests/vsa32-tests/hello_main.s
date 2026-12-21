# VSA32 最小 hello：向调试串口写 "OK\n"（手写显式 bundle，一行一个包）
# 0x10000000 低 12 位为 0，直接用 lui g3, 0x10000（省掉 li 的 addi 0）。
# B 车道顺序的两条同址 sb 在包末按 B0→B1 提交：79('O') 后 75('K')；WIN 必须独占一包。
main:
    winmove 1
    lui  g3, 0x10000 | addi g4, g0, 79 | addi g5, g0, 75 | addi g6, g0, 10
    sb   g4, 0(g3) | sb g5, 0(g3) | addi i0, g0, 0
    sb   g6, 0(g3)
    win -1
    jalr r0, r15, 0
