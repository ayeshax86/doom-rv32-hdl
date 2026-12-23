`timescale 1ns / 1ps

module mux_aluB(
input logic mux_aluB_sel,
input logic [31:0] imm,
input logic [31:0] rs2,
output logic [31:0] mux_aluB_out

    );
    
    assign mux_aluB_out = (mux_aluB_sel) ? imm : rs2;
    
endmodule

