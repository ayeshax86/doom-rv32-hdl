`timescale 1ns / 1ps

module top_wrapper (
    input wire clk,
    input wire rst
);

    top u_top (
        .clk (clk),
        .rst (rst)
    );

endmodule
