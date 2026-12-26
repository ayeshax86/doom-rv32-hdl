`timescale 1ns / 1ps

module tb_top;

    logic clk = 0;
    logic rst = 1;

    localparam int CYCLES = 200;
    localparam int RESULT_BASE_WORD = 'h400 / 4;
    localparam int RESULT_DUMP_WORDS = 48;

    // DUT: block design wrapper
    design_1_wrapper dut (
        .clk_0 (clk),
        .rst_0 (rst)   // active-high reset
    );

    // 10 ns clock
    always #5 clk = ~clk;

    // hierarchy shortcuts
    `define PC    dut.design_1_i.program_counter_wrap_0.inst.u_program_counter.pc
    `define INSTR dut.design_1_i.unified_mem_wrapper_0.inst.u_unified_mem.instruction
    `define RF    dut.design_1_i.reg_file_wrapper_0.inst.u_reg_file.reg_file_array
    `define DMEM  dut.design_1_i.unified_mem_wrapper_0.inst.u_unified_mem.mem

    // per-cycle trace
    always @(posedge clk) if (!rst)
        $display("t=%0t  PC=%08h  INSTR=%08h", $time, `PC, `INSTR);

    initial begin
        repeat (3) @(posedge clk);
        rst = 0;

        repeat (CYCLES) @(posedge clk);

        $display("\n---- Register file ----");
        for (int i = 0; i < 32; i++)
            $display("x%0d = %08h (%0d)", i, `RF[i], $signed(`RF[i]));

        $display("\n---- Result memory ----");
        for (int i = RESULT_BASE_WORD; i < RESULT_BASE_WORD + RESULT_DUMP_WORDS; i++)
            $display("mem[%0d] @%03h = %08h", i, i*4, `DMEM[i]);

        $finish;
    end

endmodule
