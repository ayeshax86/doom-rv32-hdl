`timescale 1ns / 1ps

module unified_mem_wrapper (
    input  wire        clk,

    // port A: instruction fetch
    input  wire [31:0] fetchAddress,
    output wire [31:0] instruction,

    // port B: load / store
    input  wire        memRead,
    input  wire        memWrite,
    input  wire [31:0] address,
    input  wire [31:0] writeData,
    output wire [31:0] readData,
    input  wire [2:0]  funct3
);

    unified_mem u_unified_mem (
        .clk          (clk),
        .fetchAddress (fetchAddress),
        .instruction  (instruction),
        .memRead      (memRead),
        .memWrite     (memWrite),
        .address      (address),
        .writeData    (writeData),
        .readData     (readData),
        .funct3       (funct3)
    );

endmodule
