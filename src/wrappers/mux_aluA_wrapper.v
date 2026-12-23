`timescale 1ns / 1ps

module mux_aluA_wrapper (
    input  wire        mux_aluA_sel,
    input  wire [31:0] pc,
    input  wire [31:0] rs1,
    output wire [31:0] mux_aluA_out
);

    mux_aluA u_mux_aluA (
        .mux_aluA_sel (mux_aluA_sel),
        .pc           (pc),
        .rs1          (rs1),
        .mux_aluA_out (mux_aluA_out)
    );

endmodule
