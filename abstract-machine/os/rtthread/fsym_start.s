# Start marker of RT-Thread's FSymTab (finsh/msh built-in command table).
# oslink groups all "FSymTab" section inputs and keeps file order, so this
# file must be the first FSymTab input and fsym_end.s the last.
    .section FSymTab,"a",@progbits
    .p2align 2
    .globl __fsymtab_start
__fsymtab_start:
