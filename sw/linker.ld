OUTPUT_ARCH(riscv)
ENTRY(_start)

__test_result = 0x404;
__stack_top = 0x10000;

PHDRS {
  text PT_LOAD FLAGS(5);
  data PT_LOAD FLAGS(6);
}

SECTIONS {
  . = 0x0;
  .text : {
    KEEP(*(.text.start))
    *(.text .text.*)
  } :text
  .rodata : {
    *(.rodata .rodata.* .srodata .srodata.*)
  } :text
  .data : {
    *(.data .data.* .sdata .sdata.*)
  } :data
  .bss ALIGN(4) (NOLOAD) : {
    __bss_start = .;
    *(.bss .bss.* .sbss .sbss.*)
    *(COMMON)
    . = ALIGN(4);
    __bss_end = .;
  } :data

  ASSERT(__bss_end <= __test_result, "C image overlaps the test result at 0x404")

  /DISCARD/ : { *(.comment) *(.riscv.attributes) *(.eh_frame) }
}
