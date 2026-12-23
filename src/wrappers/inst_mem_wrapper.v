`timescale 1ns / 1ps

module inst_mem_wrapper (
    input  wire [31:0] readAddress,
    output wire [31:0] instruction
);

    inst_mem u_inst_mem (
        .readAddress (readAddress),
        .instruction (instruction)
    );

endmodule
