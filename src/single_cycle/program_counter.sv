`timescale 1ns / 1ps

module program_counter (
    input logic clk,
    input logic rst,
    output logic [31:0] pc,
    input logic [31:0] pcUpdate
);

    // very important to include a reset signal for prog counter
    // The program counter (PC) points to the current instruction. Its 
    // input, PCNext, indicates the address of the next instruction. 
    // 32 bit pc_next, 32 bit pc and clk

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            pc <= 32'd0;
            
        end else begin
            
            pc <= pcUpdate;
            
        end
    end

endmodule


