`timescale 1ns / 1ps

module data_mem(
input logic clk,
input logic memRead,
input logic memWrite,
input logic [31:0] address,
input logic [31:0] writeData,
output logic [31:0] readData,
input logic [2:0] funct3
);

    // word-aligned index (drop lower 2 bits, since each word = 4 bytes)
    logic [7:0] index;
    assign index = address[9:2];

    // data memory (256 words of 32-bit)
    logic [31:0] mem [0:255];
    
    initial begin
        integer i;
        for (i = 0; i < 256; i++) begin
        mem[i] = 32'd0;
        end
    end
    
    initial begin
        mem[0][31:24] = 8'd5;  // row 0 ke byte 3 me 5 store 
    end
    
    // word number = index = address [9:2]
    // byte number = address [1:0]

    // Write (synchronous)
    always_ff @(posedge clk) begin
        if (memWrite) begin
            case (funct3)
                3'b010: mem[index] <= writeData;                           // SW
                3'b000: mem[index][(address[1:0]*8)+:8]  <= writeData[7:0]; // SB
                3'b001: mem[index][(address[1]*16)+:16] <= writeData[15:0]; // SH
            endcase
        end
    end
    
    // bit index +: no of bits to pick

    // Read (combinational)
    always_comb begin
        if (memRead) begin
            case (funct3)
                3'b010: readData = mem[index];                               // LW
                3'b000: readData = {{24{mem[index][(address[1:0]*8+7)]}}, 
                                     mem[index][(address[1:0]*8)+:8]};       // LB (sign-extend)
                3'b001: readData = {{16{mem[index][(address[1]*16+15)]}}, 
                                     mem[index][(address[1]*16)+:16]};       // LH (sign-extend)
                3'b100: readData = {24'b0, mem[index][(address[1:0]*8)+:8]};  // LBU (zero-extend)
                3'b101: readData = {16'b0, mem[index][(address[1]*16)+:16]};  // LHU (zero-extend)
                default: readData = 32'b0;
            endcase
        end else begin
            readData = 32'b0;
        end
    end

endmodule

// Jab memRead=1 hoga, memory se data read hoga.
// Agar LW hai ? pura word return hoga.
// Agar LB hai ? ek byte read hoga aur sign extend karke 32-bit banega.
// Agar LH hai ? 16-bit read hoga aur sign extend karke 32-bit banega.



