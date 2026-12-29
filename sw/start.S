    .section .text.start,"ax",@progbits
    .globl _start
_start:
    lla  sp, __stack_top
    lla  t0, __bss_start
    lla  t1, __bss_end
1:  bgeu t0, t1, 2f
    sw   zero, 0(t0)
    addi t0, t0, 4
    j    1b
2:
    call main
    sw   a0, %lo(__test_result)(zero)
3:  j    3b
