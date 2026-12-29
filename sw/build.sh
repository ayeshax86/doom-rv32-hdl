#!/bin/bash
# usage: ./build.sh [file.c]   builds out/program.mem   |   ./build.sh install  copies it into the CPU
set -e; cd "$(dirname "$0")"; P=riscv64-unknown-elf
if [ "$1" = install ]; then
  cp out/program.mem ../src/single_cycle/inst_mem_file.mem; echo installed; exit; fi
SRC=${1:-test.c}; mkdir -p out
$P-gcc -march=rv32i -mabi=ilp32 -O1 -ffreestanding -nostdlib -fno-jump-tables \
  -msmall-data-limit=0 -mno-relax -T linker.ld start.S "$SRC" -o out/prog.elf
$P-objdump -d out/prog.elf > out/prog.dis
$P-size out/prog.elf
$P-objcopy -O binary out/prog.elf out/prog.bin
"${RV32_IMAGE_PYTHON:-python3}" bin2mem.py out/prog.bin out/program.mem
