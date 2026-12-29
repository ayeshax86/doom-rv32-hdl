# Handoff for Claude at work

This project starts with an existing single-cycle RV32I CPU in SystemVerilog using a Harvard architecture. The goal is to run compiled C and eventually Doom on the AMD VCK190 (XCVC1902), using this RV32 core to execute the program.

## Where to pick up

The unified-memory block design is wired, exported, and verified in Vivado simulation. **All 32 RV32I tests passed**, and that simulation reached `$finish` at 2025 ns. The checked-in `inst_mem_file.mem` now contains the **compiled C test**. The build and image were verified locally. The office run is the first Vivado simulation of this C image.

Pull `main` at the office. Open the Vivado project, launch a fresh **Run Behavioral Simulation**, and select **Run All**. After `$finish called`, check for **`mem[257] @404 = 00000048`** in `prj/r32d.sim/sim_1/behav/xsim/simulate.log`. The checked-in image is ready to run. Generating the RV32I regression first would replace it.

The owner runs Vivado. Ask before changing any CPU RTL. Testbench, scripts, and software can be edited as needed. Explain concepts using the project's modules because the owner is studying this design for an exam. Keep explanations focused, with enough detail to explain why each change matters. Commit or push only when asked.

## Recreate the design and run the RV32I regression

- In the Vivado 2024.2 Tcl console, run `source <repo>/scripts/r32d.tcl`. It creates the ignored `prj/` directory and sources the current `scripts/design_1_bd.tcl`. The embedded fallback in `r32d.tcl` is the obsolete design.
- The owner already exported the new block design to `scripts/design_1_bd.tcl`. After future BD changes, save and export it with `write_bd_tcl -force <repo>/scripts/design_1_bd.tcl`. If generated HDL still references the old blocks, generate output products for `design_1`.
- After checking the C result, run `python src/single_cycle/tb/rv_test.py gen` from the repo root to replace the active image with the 89-instruction RV32I regression. Use `python3` where that is the Python launcher.
- Close any open simulation, launch **Run Behavioral Simulation**, and use **Run All**. A fresh launch copies the current memory image into the simulation directory. A restart can reuse the old copy.
- Wait for `$finish called` in `prj/r32d.sim/sim_1/behav/xsim/simulate.log`, then run `python src/single_cycle/tb/rv_test.py check prj/r32d.sim/sim_1/behav/xsim/simulate.log`. Expected summary is `32/32 passed`.

The project adds sources from `src/single_cycle/` in place. SystemVerilog modules are there, plain-Verilog BD module references are under `wrappers/`, and the testbench and checker are under `tb/`. Change the source files and tracked Tcl exports. Vivado regenerates the contents of `prj/`.

## How the memory and datapath work

The original Harvard design used two independent 1 KiB arrays, so instruction fetch and a data access at the same byte address could see different words. The current design has a 64 KiB shared array in `unified_mem.sv` with a fetch port and a load/store port. Both reads are combinational, and stores commit at the rising clock edge. For byte address `0x404`, the word index is `0x404 / 4 = 257`. Low address bits select the byte or halfword within a word. The memory initializes from `inst_mem_file.mem`, which can hold both code and initialized data.

| Unified memory pin | Block design connection |
| --- | --- |
| `clk` | `clk_0` |
| `fetchAddress` | `program_counter_wrap_0/pc` |
| `instruction` | `imm_gen_wrapper_0/instruction`, `control_wrapper_0/instruction`, and `Din` on `xlslice_0` through `xlslice_4` |
| `address` | `alu_logic_wrapper_0/result` |
| `writeData` | `reg_file_wrapper_0/readData2` |
| `memRead`, `memWrite` | Matching outputs on `control_wrapper_0` |
| `funct3` | `alu_control_wrapper_0/funct3` |
| `readData` | `mux_writeData_wrapper_0/readData` |

The memory instance is `unified_mem_wrapper_0`. In `tb_top.sv`, the instruction and array paths go through `dut.design_1_i.unified_mem_wrapper_0.inst.u_unified_mem`. The checker looks for results at byte addresses `0x404–0x480`. The load/store scratch word is at `0x500`, and the testbench dumps words 256–303. The original low result slots would overwrite instructions in unified memory.

### Earlier fixes worth explaining in the manual

- Explicit slices route `rs1=[19:15]`, `rs2=[24:20]`, `rd=[11:7]`, `funct3=[14:12]`, and `funct7=[31:25]`. Without the slices, narrow input ports took the low bits of the instruction.
- `imm_gen` handles the U-type immediates for LUI and AUIPC. LUI shifts in the ALU, while AUIPC adds the already shifted immediate to the PC.
- `alu_logic` uses `funct3` to select the six branch comparisons. Unsigned byte and halfword loads zero-extend their data.
- ADDI immediates 1024–1055 share the same upper bit pattern as SUB. `alu_control` now checks the R-type flag before interpreting that pattern as SUB.

## Compiled C test and expected result

The old stack-array C test returned 56 on the Harvard design. The current test uses unified memory to read a constant, update an initialized global, and check a zero-initialized global. The linker lays out these sections, and startup clears `.bss` before calling `main`. Both the ELF section addresses and the installed image were checked.

- `sw/linker.ld` puts `.text` at `0x000`, `.rodata` at `0x094`, `.data` at `0x098`, and `.bss` at `0x09C` in the checked build. These section addresses can change on rebuild. The linker checks that the program stays clear of the fixed result slot at `0x404`. Stack top is `0x10000`.
- `sw/start.S` clears `.bss` word by word, calls `main`, stores its return value at `0x404`, and parks in a loop. `sw/bin2mem.py` emits little-endian words from the flat binary and enforces the 64 KiB memory limit.
- `sw/test.c` reads ASCII `A` (65) from `message`, adds it to `total` (initially 7), writes 72 back, and returns the value read from `total`. The disassembly shows the expected `lbu`, `lw`, `add`, and `sw`. Return code 1 means the `.bss` check failed, 2 means the character was wrong, and 3 means the initial total was wrong.
- To rebuild, run `bash sw/build.sh` with `riscv64-unknown-elf-gcc` (`rv32i`, `ilp32`), then `bash sw/build.sh install`. If Git Bash has `python` instead of a working `python3`, build with `RV32_IMAGE_PYTHON=python bash sw/build.sh`. The current image has 39 words.

## Roadmap after the C test

- **First board output.** Add a memory-mapped LED register, simulate a program that lights the LED on success, then add VCK190 clock, reset, LED constraints, and CIPS. Run synthesis and implementation, check timing and memory utilization, generate a `.pdi`, and program over JTAG. If 64 KiB of combinational-read memory causes fit or timing trouble, evaluate a smaller memory for the LED demo.
- **UART, timer, and DDR.** Print a boot message, add a millisecond timer, and build a memory interface that lets the CPU stall for outstanding DDR accesses. Prove DDR stores and loads first, then instruction fetch by jumping to a small program in DDR.
- **Doom bring-up.** Add a bare-metal runtime and loader, put the program and a user-provided WAD in DDR, and verify a framebuffer with a test pattern on the display. Connect DoomGeneric's frame, time, and input hooks. Bring up the title screen, start a level, and verify that controls update the view. Measure stalls and frame rate before optimizing.
