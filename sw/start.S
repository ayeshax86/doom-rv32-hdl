    .section .text.start
    .globl _start
_start:
    li   sp, 0x400          # stack at top of 1KB data memory (grows down)
    call main
    sw   a0, 4(x0)          # main's return value -> data mem word 1
1:  j    1b                 # park here
