#!/usr/bin/env python3
"""RV32I test #2.   python3 rv_test.py gen            -> writes inst_mem_file.mem
                    python3 rv_test.py check <sim.log> -> compares results with expected
Each test stores its result at byte address 0x400 + 4*N."""
import sys, re, os

RESULT_BASE = 0x400
SCRATCH_BASE = 0x500

# ---------- tiny assembler ----------
def R(f7, rs2, rs1, f3, rd, op): return (f7<<25)|(rs2<<20)|(rs1<<15)|(f3<<12)|(rd<<7)|op
def I(imm, rs1, f3, rd, op):     return ((imm&0xFFF)<<20)|(rs1<<15)|(f3<<12)|(rd<<7)|op
def S(imm, rs2, rs1, f3):        return (((imm>>5)&0x7F)<<25)|(rs2<<20)|(rs1<<15)|(f3<<12)|((imm&0x1F)<<7)|0x23
def B(imm, rs2, rs1, f3):
    return (((imm>>12)&1)<<31)|(((imm>>5)&0x3F)<<25)|(rs2<<20)|(rs1<<15)|(f3<<12)|(((imm>>1)&0xF)<<8)|(((imm>>11)&1)<<7)|0x63
def U(imm20, rd, op):            return ((imm20&0xFFFFF)<<12)|(rd<<7)|op
def J(imm, rd):
    return (((imm>>20)&1)<<31)|(((imm>>1)&0x3FF)<<21)|(((imm>>11)&1)<<20)|(((imm>>12)&0xFF)<<12)|(rd<<7)|0x6F

prog, expect = [], {}          # expect: word index -> value
pc = lambda: 4*len(prog)
def emit(w): prog.append(w & 0xFFFFFFFF)
addi  = lambda rd,rs,i: emit(I(i,rs,0,rd,0x13))
xori  = lambda rd,rs,i: emit(I(i,rs,4,rd,0x13))
ori   = lambda rd,rs,i: emit(I(i,rs,6,rd,0x13))
andi  = lambda rd,rs,i: emit(I(i,rs,7,rd,0x13))
slti  = lambda rd,rs,i: emit(I(i,rs,2,rd,0x13))
sltiu = lambda rd,rs,i: emit(I(i,rs,3,rd,0x13))
slli  = lambda rd,rs,s: emit(I(s,rs,1,rd,0x13))
srli  = lambda rd,rs,s: emit(I(s,rs,5,rd,0x13))
srai  = lambda rd,rs,s: emit(I((0x20<<5)|s,rs,5,rd,0x13))
rop   = lambda f3,f7: (lambda rd,a,b: emit(R(f7,b,a,f3,rd,0x33)))
xor_, sll, srl, sra, sltu = rop(4,0), rop(1,0), rop(5,0), rop(5,0x20), rop(3,0)
lui   = lambda rd,i: emit(U(i,rd,0x37))
auipc = lambda rd,i: emit(U(i,rd,0x17))
lw    = lambda rd,off,rs: emit(I(off,rs,2,rd,0x03))
lb    = lambda rd,off,rs: emit(I(off,rs,0,rd,0x03))
lh    = lambda rd,off,rs: emit(I(off,rs,1,rd,0x03))
lbu   = lambda rd,off,rs: emit(I(off,rs,4,rd,0x03))
lhu   = lambda rd,off,rs: emit(I(off,rs,5,rd,0x03))
sw    = lambda rs2,off,rs: emit(S(off,rs2,rs,2))
sb    = lambda rs2,off,rs: emit(S(off,rs2,rs,0))
sh    = lambda rs2,off,rs: emit(S(off,rs2,rs,1))
jalr  = lambda rd,rs,off: emit(I(off,rs,0,rd,0x67))
def bcc(name, a, b): emit(B(8, b, a, {'beq':0,'bne':1,'blt':4,'bge':5,'bltu':6,'bgeu':7}[name]))

n = [0]
def save(reg, val):            # store reg to next result slot, remember expected value
    n[0] += 1
    address = RESULT_BASE + 4*n[0]
    sw(reg, address, 0)
    expect[address // 4] = val & 0xFFFFFFFF

def branch_test(name, a, b, taken):   # x1 = 0 if branch taken (skips addi), else 1
    addi(1,0,0); bcc(name,a,b); addi(1,1,1); save(1, 0 if taken else 1)

# ---------- program ----------
addi(8,0,0xF0)        # x8  = 0xF0
addi(14,0,-16)        # x14 = 0xFFFFFFF0
addi(22,0,4)          # x22 = 4
addi(5,0,5); addi(6,0,6)

lui(10, 0x12345);            save(10, 0x12345000)               # 1  lui
a = pc(); auipc(11, 1);      save(11, a + 0x1000)               # 2  auipc
xori(9,8,0xFF);              save(9,  0x0F)                     # 3  xori
ori(9,8,0x0F);               save(9,  0xFF)                     # 4  ori
andi(9,8,0x3C);              save(9,  0x30)                     # 5  andi
slli(9,8,4);                 save(9,  0xF00)                    # 6  slli
srli(9,8,4);                 save(9,  0x0F)                     # 7  srli
srai(9,14,2);                save(9,  0xFFFFFFFC)               # 8  srai
srli(9,14,28);               save(9,  0x0F)                     # 9  srli (big)
slti(9,14,0);                save(9,  1)                        # 10 slti  (-16 < 0)
sltiu(9,14,1);               save(9,  0)                        # 11 sltiu
sltu(9,0,14);                save(9,  1)                        # 12 sltu
xor_(9,8,14);                save(9,  0xFFFFFF00)               # 13 xor
sll(9,8,22);                 save(9,  0xF00)                    # 14 sll
srl(9,14,22);                save(9,  0x0FFFFFFF)               # 15 srl
sra(9,14,22);                save(9,  0xFFFFFFFF)               # 16 sra

sb(8, SCRATCH_BASE, 0)         # byte 0xF0
sh(14, SCRATCH_BASE + 2, 0)    # halfword 0xFFF0
lw(9, SCRATCH_BASE, 0);       save(9,  0xFFF000F0)               # 17 lw
lb(9, SCRATCH_BASE, 0);       save(9,  0xFFFFFFF0)               # 18 lb  (sign-ext)
lh(9, SCRATCH_BASE + 2, 0);   save(9,  0xFFFFFFF0)               # 19 lh  (sign-ext)
lb(9, SCRATCH_BASE + 3, 0);   save(9,  0xFFFFFFFF)               # 20 lb  byte 3
lbu(9, SCRATCH_BASE, 0);      save(9,  0xF0)                     # 21 lbu
lhu(9, SCRATCH_BASE + 2, 0);  save(9,  0xFFF0)                   # 22 lhu

branch_test('bne', 5, 6, True)                                  # 23
branch_test('beq', 5, 6, False)                                 # 24
branch_test('blt', 14, 8, True)                                 # 25  -16 < 240
branch_test('blt', 8, 14, False)                                # 26
branch_test('bge', 8, 14, True)                                 # 27
branch_test('bltu', 8, 14, True)                                # 28  240 < 0xFFFFFFF0
branch_test('bgeu', 14, 8, True)                                # 29

addi(9,0,1024);              save(9,  0x400)                    # addi imm=0x400 must ADD, not SUB

addi(4,0,0)
a = pc(); auipc(2,0); addi(2,2,16); jalr(3,2,0); addi(4,0,99)   # jalr -> skips addi x4
save(3, a + 12)                                                 # 30 link = addr of skipped addi
save(4, 0)                                                      # 31 x4 must be untouched

emit(0x00000063)                                                # beq x0,x0,0  (end loop)
assert n[0] <= 47, n[0]
assert pc() <= RESULT_BASE, "test code overlaps result memory"

# ---------- modes ----------
here = os.path.dirname(os.path.abspath(__file__))
if sys.argv[1] == 'gen':
    out = os.path.join(here, '..', 'inst_mem_file.mem')
    open(out, 'w').write('\n'.join('%08X' % w for w in prog) + '\n')
    print(f'wrote {len(prog)} instrs ->', os.path.normpath(out))
else:
    got = {}
    for l in open(sys.argv[2], errors='ignore'):
        m = re.match(r'mem\[(\d+)\] @\w+ = ([0-9a-fA-FxXzZ]+)', l)
        if m: got[int(m[1])] = m[2].lower()
    bad = 0
    for test_number, (i, v) in enumerate(sorted(expect.items()), start=1):
        g = got.get(i, 'missing'); ok = g == '%08x' % v
        bad += not ok
        print(f'test {test_number:2d}: expected {v:08x}  got {g}  {"PASS" if ok else "FAIL"}')
    print(f'\n{len(expect)-bad}/{len(expect)} passed')
