`timescale 1ns / 1ps

module reg_file_wrapper (
    input  wire        clk,
    input  wire [4:0]  readReg1,
    input  wire [4:0]  readReg2,
    input  wire [4:0]  writeReg,
    input  wire [31:0] writeData,
    input  wire        regWrite,
    output wire [31:0] readData1,
    output wire [31:0] readData2
);

    reg_file u_reg_file (
        .clk       (clk),
        .readReg1  (readReg1),
        .readReg2  (readReg2),
        .writeReg  (writeReg),
        .writeData (writeData),
        .regWrite  (regWrite),
        .readData1 (readData1),
        .readData2 (readData2)
    );

endmodule
