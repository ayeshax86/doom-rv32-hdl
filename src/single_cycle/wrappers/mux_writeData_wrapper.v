`timescale 1ns / 1ps

module mux_writeData_wrapper (
    input  wire [1:0]  mux_writeData_sel,
    input  wire [31:0] readData,
    input  wire [31:0] aluResult,
    input  wire [31:0] pcPlus4,
    output wire [31:0] mux_writeData_out
);

    mux_writeData u_mux_writeData (
        .mux_writeData_sel (mux_writeData_sel),
        .readData          (readData),
        .aluResult         (aluResult),
        .pcPlus4           (pcPlus4),
        .mux_writeData_out (mux_writeData_out)
    );

endmodule
