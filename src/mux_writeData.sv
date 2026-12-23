`timescale 1ns / 1ps

module mux_writeData(
input logic [1:0]mux_writeData_sel,
input logic [31:0] readData,
input logic [31:0] aluResult,
input logic [31:0] pcPlus4,
output logic [31:0] mux_writeData_out

    );
    
    always_comb begin
    case (mux_writeData_sel) 
    
    2'b00:
    mux_writeData_out = aluResult;
    
    2'b01:
    mux_writeData_out = readData;
    
    2'b10:
    mux_writeData_out = pcPlus4;
    
    endcase
    end
endmodule

