`timescale 1ns / 1ps

module program_counter_wrapper (
    input  wire        clk,
    input  wire        rst,
    output wire [31:0] pc,
    input  wire [31:0] pcUpdate
);

    program_counter u_program_counter (
        .clk      (clk),
        .rst      (rst),
        .pc       (pc),
        .pcUpdate (pcUpdate)
    );

endmodule
