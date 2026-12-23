`timescale 1ns / 1ps

module and_jump (

input logic branch,
input logic jump,
output logic do_jump

);

    assign do_jump = branch & jump;
    
endmodule
