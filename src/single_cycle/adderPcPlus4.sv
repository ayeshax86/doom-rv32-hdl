`timescale 1ns / 1ps

module adderPcPlus4(
input logic [31:0]pc,
output logic [31:0]pcPlus4

    );
    
    assign pcPlus4 = pc+ 32'd4;
    
endmodule


