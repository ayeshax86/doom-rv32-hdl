`timescale 1ns / 1ps

module data_mem_wrapper (
    input  wire        clk,
    input  wire        memRead,
    input  wire        memWrite,
    input  wire [31:0] address,
    input  wire [31:0] writeData,
    output wire [31:0] readData,
    input  wire [2:0]  funct3
);

    data_mem u_data_mem (
        .clk       (clk),
        .memRead   (memRead),
        .memWrite  (memWrite),
        .address   (address),
        .writeData (writeData),
        .readData  (readData),
        .funct3    (funct3)
    );

endmodule
