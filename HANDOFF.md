# Handoff for Claude at work

This project starts with an existing single-cycle RV32I CPU in SystemVerilog using a Harvard architecture. The goal is to run compiled C and eventually Doom on the AMD VCK190 (XCVC1902), using this RV32 core to execute the program.

## Where to pick up

The unified-memory block design is wired, exported, and verified in Vivado simulation. **All 32 RV32I tests passed**, and the simulation reached `$finish` at 2025 ns. The checked-in `inst_mem_file.mem` is the 89-instruction RV32I test image. The next task is a compiled C test that exercises constants and globals in unified memory. Hardware bring-up is still ahead.

The owner runs Vivado. Ask before changing any CPU RTL. Testbench, scripts, and software can be edited as needed. Explain concepts using the project's modules because the owner is studying this design for an exam. Keep explanations focused, with enough detail to explain why each change matters. Commit or push only when asked.

## Recreate and run the verified design

- In the Vivado 2024.2 Tcl console, run `source <repo>/scripts/r32d.tcl`. It creates the ignored `prj/` directory and sources the current `scripts/design_1_bd.tcl`. The embedded fallback in `r32d.tcl` is the obsolete design.
- The owner already exported the new block design to `scripts/design_1_bd.tcl`. After future BD changes, save and export it with `write_bd_tcl -force <repo>/scripts/design_1_bd.tcl`. If generated HDL still references the old blocks, generate output products for `design_1`.
- From the repo root, run `python src/single_cycle/tb/rv_test.py gen` to regenerate the RV32I image. Use `python3` where that is the Python launcher.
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

## Next task: verify the C memory layout

The old stack-array C test returned 56 on the Harvard design. After the switch, `sw/start.S` was updated to use stack top `0x10000` and write the return value to `0x404`. The updated build linked successfully and these addresses were checked in disassembly. It has yet to run in unified-memory simulation.

1. Update `sw/linker.ld` to explicitly lay out `.text`, `.rodata`, `.data`, and `.bss`. Keep code and data clear of the fixed result slot at `0x404`, or move that slot in both startup and the testbench. Reserve stack space and give startup a defined way to clear `.bss`.
2. Update `sw/bin2mem.py` for the unified image. It currently enforces the old 256-word limit. Keep the linker-assigned offsets and initialized section contents when converting the ELF through `objcopy` to the little-endian word image. Check the ELF section addresses and disassembly.
3. Build a small C test that loads a character from a constant string, reads and updates an initialized writable global, and reads a zero-initialized global. Make sure the compiled code actually performs those accesses. One possible expected return is 72 from adding ASCII `A` (65) to a global initialized to 7.
4. Build with `bash sw/build.sh [file.c]` using `riscv64-unknown-elf-gcc` (`rv32i`, `ilp32`). Install with `bash sw/build.sh install`, which replaces the active image. Run a fresh Vivado simulation to `$finish` and inspect the result slot. Restore the RV32I regression image with `rv_test.py gen` when done.

## Roadmap after the C test

- **First board output.** Add a memory-mapped LED register, simulate a program that lights the LED on success, then add VCK190 clock, reset, LED constraints, and CIPS. Run synthesis and implementation, check timing and memory utilization, generate a `.pdi`, and program over JTAG. If 64 KiB of combinational-read memory causes fit or timing trouble, evaluate a smaller memory for the LED demo.
- **UART, timer, and DDR.** Print a boot message, add a millisecond timer, and build a memory interface that lets the CPU stall for outstanding DDR accesses. Prove DDR stores and loads first, then instruction fetch by jumping to a small program in DDR.
- **Doom bring-up.** Add a bare-metal runtime and loader, put the program and a user-provided WAD in DDR, and verify a framebuffer with a test pattern on the display. Connect DoomGeneric's frame, time, and input hooks. Bring up the title screen, start a level, and verify that controls update the view. Measure stalls and frame rate before optimizing.
