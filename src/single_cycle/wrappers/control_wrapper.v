`timescale 1ns / 1ps

module control_wrapper (
    input  wire [6:0] instruction,
    output wire [1:0] aluOp,
    output wire       regWrite,
    output wire       aluSrcA,
    output wire       aluSrcB,
    output wire       memRead,
    output wire       memWrite,
    output wire       branch,
    output wire       jump,
    output wire       mux_jalrTarget_sel,
    output wire [1:0] mux_writeData_sel,
    output wire [2:0] f
);

    control u_control (
        .instruction        (instruction),
        .aluOp              (aluOp),
        .regWrite           (regWrite),
        .aluSrcA            (aluSrcA),
        .aluSrcB            (aluSrcB),
        .memRead            (memRead),
        .memWrite           (memWrite),
        .branch             (branch),
        .jump               (jump),
        .mux_jalrTarget_sel (mux_jalrTarget_sel),
        .mux_writeData_sel  (mux_writeData_sel),
        .f                  (f)
    );

endmodule
