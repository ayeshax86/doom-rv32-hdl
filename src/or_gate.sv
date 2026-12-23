`timescale 1ns / 1ps

module or_gate (

input logic zero,
input logic nZero,
input logic jump,
output logic pcUpdate

);

    assign pcUpdate = zero | nZero | jump;
    
endmodule
