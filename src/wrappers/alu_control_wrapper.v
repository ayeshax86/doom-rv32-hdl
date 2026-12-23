`timescale 1ns / 1ps

module alu_control_wrapper (
    input  wire [2:0] f3,
    input  wire [6:0] f7,
    input  wire [1:0] aluOp,
    output wire [3:0] aluCtrl,
    output wire [2:0] funct3,
    input  wire [2:0] f
);

    alu_control u_alu_control (
        .f3      (f3),
        .f7      (f7),
        .aluOp   (aluOp),
        .aluCtrl (aluCtrl),
        .funct3  (funct3),
        .f       (f)
    );

endmodule
