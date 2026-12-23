`timescale 1ns / 1ps

module mux_aluB_wrapper (
    input  wire        mux_aluB_sel,
    input  wire [31:0] imm,
    input  wire [31:0] rs2,
    output wire [31:0] mux_aluB_out
);

    mux_aluB u_mux_aluB (
        .mux_aluB_sel (mux_aluB_sel),
        .imm          (imm),
        .rs2          (rs2),
        .mux_aluB_out (mux_aluB_out)
    );

endmodule
