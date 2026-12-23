`timescale 1ns / 1ps

module imm_gen_wrapper (
    input  wire [31:0] instruction,
    output wire [31:0] imm_out
);

    imm_gen u_imm_gen (
        .instruction (instruction),
        .imm_out     (imm_out)
    );

endmodule
