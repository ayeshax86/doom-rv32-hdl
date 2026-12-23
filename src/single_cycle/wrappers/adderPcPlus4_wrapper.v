`timescale 1ns / 1ps

module adderPcPlus4_wrapper (
    input  wire [31:0] pc,
    output wire [31:0] pcPlus4
);

    adderPcPlus4 u_adderPcPlus4 (
        .pc      (pc),
        .pcPlus4 (pcPlus4)
    );

endmodule
