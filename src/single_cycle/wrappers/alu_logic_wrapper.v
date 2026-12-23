`timescale 1ns / 1ps

module alu_logic_wrapper (
    input  wire [31:0] aluA,
    input  wire [31:0] aluB,
    input  wire [3:0]  aluCtrl,
    input  wire [2:0]  funct3,
    output wire [31:0] result,
    output wire        zero,
    output wire        nzero
);

    alu_logic u_alu_logic (
        .aluA    (aluA),
        .aluB    (aluB),
        .aluCtrl (aluCtrl),
        .funct3  (funct3),
        .result  (result),
        .zero    (zero),
        .nzero   (nzero)
    );

endmodule
