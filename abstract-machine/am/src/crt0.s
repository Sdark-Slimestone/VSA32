# VSA32 v0.13 crt0 for flat/nowin OS builds (explicit bundles)
# Boot stack top: 0x87F00000 (inside the 128MB flat RAM @ 0x80000000).
# Data/bss are placed by vsa.py after code; the OS linker script reserves a
# heap region from _heap_start upward (see run scripts).
    .globl _start
_start:
    lui r14, 0x87F00
    la r8, vsa_mainargs
    la r31, main
    jalr r15, r31, 0
    sys 0
