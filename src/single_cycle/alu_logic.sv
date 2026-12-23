`timescale 1ns / 1ps

module alu_logic (
    input logic [31:0] aluA,
    input logic [31:0] aluB,
    input logic [3:0] aluCtrl, 
    output logic [31:0] result,
    // vivado gives error if wires from module a same output port
    // go to two different modules b and c
    
    input  logic [2:0] funct3,   // branch type (from alu_control)
    output logic zero,
    output logic nzero
    
);
        
// add = 0001
// sll = 0010
// slt = 0011
// slti = 0000
// xor = 0100   
// srl = 0101
// sra = 0110
// or = 0111
// and = 1000
// sub = 1001
// lui = 1010
// auipc = 1011

always_comb begin
    
        zero = 0;
        nzero = 0;

        case (aluCtrl)
        
            4'b0000: begin
            result = (aluA < aluB) ? 32'd1 : 32'd0;
            zero = 0;
            nzero = 0;
            end        
        
            4'b0001: begin 
            result = aluA + aluB;
            zero = 0;
            nzero = 0;
            end
            
            4'b0010: begin
            result = aluA << aluB[4:0];
            zero = 0;
            nzero = 0;
            end
            
            4'b0011: begin
            result = ($signed(aluA) < $signed(aluB)) ? 32'd1 : 32'd0;
            zero = 0;
            nzero = 0;
            end
            
            4'b0100: begin
            result = aluA ^ aluB;
            zero = 0;
            nzero = 0;
            end
            
            4'b0101: begin
            result = aluA >> aluB[4:0];
            zero = 0;
            nzero = 0;
            end
            
            4'b0110: begin
            result = $signed(aluA) >>> aluB[4:0];
            // arithematic right shift
            zero = 0;
            nzero = 0;
            end
            
            4'b0111: begin
            result = aluA | aluB;
            zero = 0;
            nzero = 0;
            end
            
            4'b1000: begin
            result = aluA & aluB;
            zero = 0;
            nzero = 0;
            end
            
            4'b1001: begin
            result = aluA - aluB;
            
                // branch taken condition goes on nzero (BEQ/BNE flags are OR-ed)
                case (funct3)
                    3'b000: nzero = (aluA == aluB);                    // beq
                    3'b001: nzero = (aluA != aluB);                    // bne
                    3'b100: nzero = ($signed(aluA) <  $signed(aluB));  // blt
                    3'b101: nzero = ($signed(aluA) >= $signed(aluB));  // bge
                    3'b110: nzero = (aluA <  aluB);                    // bltu
                    3'b111: nzero = (aluA >= aluB);                    // bgeu
                    default: nzero = 0;
                endcase
            end
            
            4'b1010: begin
            zero = 1;
            nzero = 0;
            result = {aluB[19:0], 12'b0};
            end                    
            
            4'b1011: begin
            nzero = 0;
            zero = 0;
            result = aluA + aluB;
            end
            
            4'b1111: begin
            nzero = 0;
            zero = 0;
            result = aluA;
            end
            
            default: result = 32'd0;
            
        endcase
    end

endmodule
            
           
