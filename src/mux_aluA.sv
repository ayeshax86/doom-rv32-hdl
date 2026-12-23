`timescale 1ns / 1ps

module mux_aluA(
input logic mux_aluA_sel,
input logic [31:0] pc,
input logic [31:0] rs1,
output logic [31:0] mux_aluA_out

    );
    
    assign mux_aluA_out = (mux_aluA_sel) ? pc : rs1;
    
endmodule