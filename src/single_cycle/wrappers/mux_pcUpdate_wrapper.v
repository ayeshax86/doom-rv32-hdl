`timescale 1ns / 1ps

module mux_pcUpdate_wrapper (
    input  wire        mux_pcUpdate_sel,
    input  wire [31:0] pcPlusOffset,
    input  wire [31:0] pcPlus4,
    output wire [31:0] mux_pcUpdate_out
);

    mux_pcUpdate u_mux_pcUpdate (
        .mux_pcUpdate_sel (mux_pcUpdate_sel),
        .pcPlusOffset     (pcPlusOffset),
        .pcPlus4          (pcPlus4),
        .mux_pcUpdate_out (mux_pcUpdate_out)
    );

endmodule
