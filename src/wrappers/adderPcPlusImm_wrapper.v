`timescale 1ns / 1ps

module adderPcPlusImm_wrapper (
    input  wire [31:0] offset,
    input  wire [31:0] pc,
    output wire [31:0] pcPlusImm
);

    adderPcPlusImm u_adderPcPlusImm (
        .offset    (offset),
        .pc        (pc),
        .pcPlusImm (pcPlusImm)
    );

endmodule
