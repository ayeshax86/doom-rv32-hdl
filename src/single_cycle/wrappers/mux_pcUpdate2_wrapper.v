`timescale 1ns / 1ps

module mux_pcUpdate2_wrapper (
    input  wire        mux_pcUpdate2_sel,
    input  wire [31:0] from_mux_pcUpdate,
    input  wire [31:0] jalrTarget,
    output wire [31:0] mux_pcUpdate2_out
);

    mux_pcUpdate2 u_mux_pcUpdate2 (
        .mux_pcUpdate2_sel (mux_pcUpdate2_sel),
        .from_mux_pcUpdate (from_mux_pcUpdate),
        .jalrTarget        (jalrTarget),
        .mux_pcUpdate2_out (mux_pcUpdate2_out)
    );

endmodule
