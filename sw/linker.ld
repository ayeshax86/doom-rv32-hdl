OUTPUT_ARCH(riscv)
ENTRY(_start)
SECTIONS {
  . = 0x0;
  .text : { *(.text.start) *(.text*) }
  /DISCARD/ : { *(.comment) *(.riscv.attributes) *(.eh_frame) }
}
