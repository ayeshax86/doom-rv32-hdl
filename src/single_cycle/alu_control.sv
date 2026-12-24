`timescale 1ns / 1ps

module alu_control(

input logic [2:0] f3,
input logic [6:0] f7,
input logic [1:0] aluOp,
output logic [3:0] aluCtrl,
output logic [2:0] funct3,
input logic [2:0] f
    );
    
// load / store
// R I type
// branch    

    always_comb begin
    
    case (aluOp)
    
    2'b00: begin // load / store = alu as adder
    
    if ( f3 == 3'b000) begin
    aluCtrl = 4'b0001; 
    funct3 = 3'b000;
    end
    
    else if (f3 == 3'b001) begin
    aluCtrl = 4'b0001;
    funct3 = 3'b001;
    end
    
    else if (f3 == 3'b010) begin
    aluCtrl = 4'b0001;
    funct3 = 3'b010;
    end
    
    else if (f3 == 3'b100) begin
    aluCtrl = 4'b0001;
    funct3 = 3'b100;
    end
    
    else if (f3 == 3'b101) begin
    aluCtrl = 4'b0001;
    funct3 = 3'b101;
    end 
    
    end
    
    ////////////////////////////////////////////////////////////////////////////////////////////
    
    2'b01: begin // R, I type
    if ( f3 == 3'b000) begin
    
        if (f == 3'b101 && f7 == 7'b0100000) begin // SUB only for R-type (addi imm bits must not trigger it)
        aluCtrl = 4'b1001;
        funct3 = 3'b000;
        end
    
        else begin
        aluCtrl = 4'b0001;
        funct3 = 3'b000;
        end
    end
    
    // THIS IS SO IMP
    // the second only case where f7 is needed
    // there is no other place in this entire
    // single cycle where f7 matters
    
    if ( f3 == 3'b001) begin
    aluCtrl = 4'b0010;
    funct3 = 3'b001;
    end
    
    if ( f3 == 3'b010) begin
    aluCtrl = 4'b0011;
    funct3 = 3'b010;
    end
    
    if ( f3 == 3'b011) begin
    aluCtrl = 4'b0000;
    funct3 = 3'b011;
    end
    
    if ( f3 == 3'b100) begin
    aluCtrl = 4'b0100;
    funct3 = 3'b100;
    end
    
    if ( f3 == 3'b101) begin
        if ( f7 == 7'b0000000) begin
        aluCtrl = 4'b0101;
        funct3 = 3'b101;
        end
    
        else if ( f7 == 7'b0100000) begin
        aluCtrl = 4'b0110;
        funct3 = 3'b101;
        end
    end 
    
    // THIS IS SO IMP
    // the second only case where f7 is needed
    // there is no other place in this entire
    // single cycle where f7 matters
    
    if ( f3 == 3'b110) begin
    aluCtrl = 4'b0111;
    funct3 = 3'b110;
    end
    
    if ( f3 == 3'b111) begin
    aluCtrl = 4'b1000;
    funct3 = 3'b111;
    end
    
    end 
    
    //////////////////////////////////////////////
    
    
    2'b10: begin // branch
    
    // all branches: ALU compare mode; alu_logic uses funct3 to pick the branch type
    aluCtrl = 4'b1001;
    funct3  = f3;
    
    /*if ( f3 == 100) begin
    aluCtrl = 4'b0001; // 
    funct3 = 3'b100;
    end
    
    if ( f3 == 101) begin
    aluCtrl = 4'b0001; 
    funct3 = 3'b101;
    end
    
    if ( f3 == 110) begin
    aluCtrl = 4'b0001;
    funct3 = 3'b110; 
    end

    if ( f3 == 111) begin
    aluCtrl = 4'b0001; 
    funct3 = 3'b111;
    end    
    end*/
    
    end
    
    ////////////////////////////////////////////////////////////////////////////////////////
    
    2'b11: begin // jal, jalr, lui, auipc
    
    if ( f == 3'b000) begin // f here is only used to differentiate
    aluCtrl = 4'b0001; // jalr // add opcode
    funct3 = 3'b000;
    end
    
    if ( f == 3'b001) begin // jal
    funct3 = 3'b000;
    end
    
    if ( f == 3'b010) begin
    aluCtrl = 4'b1010; // lui
    funct3 = 3'b000;
    end
    
    if ( f == 3'b011) begin
    aluCtrl = 4'b1011; // auipc
    funct3 = 3'b000;
    end
    
    end
    endcase
    end
    
endmodule

