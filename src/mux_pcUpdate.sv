`timescale 1ns / 1ps

module mux_pcUpdate(
input logic mux_pcUpdate_sel,
input logic [31:0] pcPlusOffset,
input logic [31:0] pcPlus4,
output logic [31:0] mux_pcUpdate_out

    );
    
    assign mux_pcUpdate_out = (mux_pcUpdate_sel) ? pcPlusOffset : pcPlus4;
    
endmodule

