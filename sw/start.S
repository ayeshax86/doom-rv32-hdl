    .section .text.start
    .globl _start
_start:
    li   sp, 0x10000        # stack starts above 64 KiB unified memory and grows down
    call main
    sw   a0, 0x404(x0)      # main's return value -> first result slot
1:  j    1b                 # park here
