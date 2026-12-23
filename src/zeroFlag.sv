`timescale 1ns / 1ps

module zeroFlag(

input logic branch,
input logic zero,
output logic zeroFlag

);

    assign zeroFlag = branch & zero;
    
endmodule
