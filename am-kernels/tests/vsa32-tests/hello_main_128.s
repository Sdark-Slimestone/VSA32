# VSA32-128 minimal hello: write "OK\n" to the debug UART at 0x10000000.
# 128-bit bundle variant of tests/hello_main.s: the original 4-B setup and
# 3-B UART bundle are split into dependency-safe 2-B bundles.
main:
    winmove 1
    lui  g3, 0x10000 | addi g4, g0, 79
    addi g5, g0, 75 | addi g6, g0, 10
    sb   g4, 0(g3) | sb g5, 0(g3)
    addi i0, g0, 0 | sb g6, 0(g3)
    win -1
    jalr r0, r15, 0
