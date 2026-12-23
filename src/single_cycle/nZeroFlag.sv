`timescale 1ns / 1ps

module nZeroFlag(

input logic branch,
input logic nZero,
output logic nZeroFlag

);

    assign nZeroFlag = branch & nZero;
    
endmodule
