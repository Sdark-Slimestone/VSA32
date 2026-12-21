/* VSA32 链接布局（暂未接入：当前 vsa.py 是单文件汇编，直接从 0x80000000 排） */
MEMORY {
  ram (rwx) : ORIGIN = 0x80000000, LENGTH = 16M
}
ENTRY(_start)
SECTIONS {
  .text   : { *(.text*)   } > ram
  .rodata : { *(.rodata*) } > ram
  .data   : { *(.data*)   } > ram
  .bss    : { *(.bss*) *(COMMON) } > ram
  _stack_top = 0x80100000;
}
