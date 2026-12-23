`timescale 1ns / 1ps

module mux_pcUpdate2(
input logic mux_pcUpdate2_sel,
input logic [31:0] from_mux_pcUpdate,
input logic [31:0] jalrTarget,
output logic [31:0] mux_pcUpdate2_out

    );
    
    assign mux_pcUpdate2_out = (mux_pcUpdate2_sel) ? jalrTarget : from_mux_pcUpdate;
    
endmodule

