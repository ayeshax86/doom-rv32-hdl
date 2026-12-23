`timescale 1ns / 1ps


module adderPcPlusImm(

input logic [31:0]offset,
input logic [31:0]pc,
output logic [31:0]pcPlusImm
    
);
    
    assign pcPlusImm = offset + pc;
    
endmodule


