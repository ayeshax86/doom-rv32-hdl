# Handoff: RV32I single-cycle CPU -> Doom (read this first)

Paste this file (or point your assistant at the repo) to continue the work in a new chat.

## Goal
Build a single-cycle RV32I CPU (Vivado block design, VCK190 / xcvc1902) and eventually run Doom on it.
The owner has an **exam on this design**, so explain *why* things work, not only what to change.

## How the owner wants to be helped
- Short, to-the-point answers. Teach concepts tied to their own modules as you go.
- **Never change RTL without asking first.** (Testbench / scripts / software are fine to edit.)
- They run Vivado themselves; the assistant has no Vivado. Ask them to run the sim, then read
  `prj/r32d.sim/sim_1/behav/xsim/simulate.log`. Wait for the `$finish called` line before judging a log.
- `sudo` needs their password; they run installs themselves.
- Commit/push only when asked.

## Repo layout (github.com/ayeshax86/doom-rv32-hdl)
```
src/single_cycle/*.sv           RTL modules (control, alu_control, alu_logic, imm_gen, reg_file, ...)
src/single_cycle/wrappers/*.v   plain-Verilog wrappers used as block-design module references
src/single_cycle/tb/            tb_top.sv (testbench), rv_test.py (test program generator + checker)
src/single_cycle/*.mem          inst_mem_file.mem (program image), reg_file.mem
sw/                             C flow: start.S, linker.ld, test.c, build.sh, bin2mem.py
scripts/r32d.tcl                recreates the Vivado project (portable, paths relative to repo root)
scripts/design_1_bd.tcl         EXPORTED current block design (see "Block design" below)
prj/                            generated Vivado project  (git-ignored, do not edit)
```
Only `src/` and `scripts/` (+ `sw/`) are tracked. Vivado reads the files in `src/single_cycle` in place
(`add_files`, no copies). Edit only there.

## Recreate the project
Vivado 2024.2 Tcl console: `source <repo>/scripts/r32d.tcl` (creates `prj/`).
Install the C compiler: `sudo apt install gcc-riscv64-unknown-elf`.

## Verified so far
- 32-test RV32I program passes 32/32: `python3 src/single_cycle/tb/rv_test.py gen` writes the program,
  run the sim, then `python3 src/single_cycle/tb/rv_test.py check prj/r32d.sim/sim_1/behav/xsim/simulate.log`.
- Compiled C runs: `sw/build.sh` (rv32i, ilp32) then `sw/build.sh install`; sum-of-array test returns 56 (x10=0x38), sp ends 0x400.
- Simulator copies `inst_mem_file.mem` into its folder only on a **fresh launch** (Close Simulation, then Run Behavioral
  Simulation). A plain Restart reuses the stale copy.

## Bugs found and fixed (good exam material)
1. Reg-file and ALU-control ports were fed instr[4:0]/[2:0]/[6:0] (truncation of the 32-bit bus). Fixed with Slice blocks:
   rs1=[19:15], rs2=[24:20], rd=[11:7], funct3=[14:12], funct7=[31:25].
2. `lui`/`auipc`: imm_gen had no U-type case.
3. Branches: ALU only did equal; added a `funct3` input to alu_logic so beq/bne/blt/bge/bltu/bgeu work
   (`alu_control.funct3` wired to `alu_logic.funct3`).
4. `lbu`/`lhu` missing in data_mem.
5. `addi` with imm 1024..1055 decoded as SUB (funct7 bit pattern 0100000 is part of the immediate for I-type).
   Fixed: control sends f=3'b101 for R-type; alu_control uses SUB only if f==101 && funct7==0100000.

## Current work in progress: unified memory (modified Harvard)
Decision: replace the two separate 1 KB memories (inst_mem, data_mem; both address 0) by ONE memory with two ports
(fetch + load/store) in one address space, because C and Doom (const tables, WAD) assume a single address space.
- Written (new files, not yet simulated): `unified_mem.sv`, `wrappers/unified_mem_wrapper.v` (default 64 KB).
- **Block design NOT yet rewired**: the exported `scripts/design_1_bd.tcl` is the working pre-unified design (slices + funct3 wire, old two memories). Wiring (delete inst_mem_wrapper_0 and
  data_mem_wrapper_0, add unified_mem_wrapper_0, keep default name):
  clk<-clk_0; fetchAddress<-program_counter_wrap_0/pc; instruction -> imm_gen, control, rs1/rs2/rd/f3/f7 slices;
  memRead,memWrite<-control; address<-alu_logic/result; writeData<-reg_file/readData2;
  funct3<-alu_control/funct3; readData -> mux_writeData/readData.
- tb_top.sv currently points at the OLD `inst_mem_wrapper_0` / `data_mem_wrapper_0` (matches the exported pre-unified BD).
  After rewiring, change the `INSTR` and `DMEM` defines to `unified_mem_wrapper_0.inst.u_unified_mem.instruction` / `.mem`.
- After rewiring, export the BD: with the BD open run in the Tcl console
  `write_bd_tcl -force <repo>/scripts/design_1_bd.tcl` and commit it. r32d.tcl sources that file when present
  (otherwise it rebuilds an OLD, wrong block design and prints a warning).

## Next steps
1. Rewire BD, validate, export `design_1_bd.tcl`.
2. Software for one address space: linker.ld with .text/.rodata/.data/.bss and stack at top of memory; build.sh/bin2mem.py
   must keep data sections (currently discarded) and write one image.
3. rv_test.py stores its results at addresses 4..0x7C, which is now where the code lives (it would overwrite itself):
   move results/scratch to a high base (e.g. 0x400+) and dump that range in tb_top.sv.
4. C test with a `const` string and a global variable.
5. Memory-mapped I/O (UART/framebuffer), software multiply (or M extension), memcpy/memset.
6. FPGA: block RAM/UltraRAM read synchronously, but this CPU reads memory combinationally; needs a redesign
   (e.g. falling-edge memory or stalling). 1 KB arrays are fine as-is; megabytes are not.
7. Doom itself (sizes: original needs ~4 MB RAM; shareware WAD ~4 MB, verify with the chosen port).
