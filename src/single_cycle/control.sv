`timescale 1ns / 1ps

module control (
input logic [6:0] instruction,
output logic [1:0] aluOp,
output logic regWrite,
output logic aluSrcA,
output logic aluSrcB,
output logic memRead,
output logic memWrite,
output logic branch,
output logic jump,
output logic mux_jalrTarget_sel,
output logic [1:0]mux_writeData_sel,
output logic [2:0]f

// name of mux is selected based on 
// what it outputs when sel = 1

);

// load, store = 00
// R, I = 01
// branch = 10

     always_comb begin
     
     case (instruction) 
     
     7'b0000011: begin
     
     // Ib rd, imm(rs1) checked 
     // Ih rd, imm(rs1)
     // Iw rd, imm(rs1)
     // Ibu rd, imm(rs1)
     // Ihu rd, imm(rs1)
     
     aluOp= 2'b00;
     aluSrcA = 0;
     aluSrcB = 1;
     regWrite = 1;
     memRead = 1;
     
    // 0 = rd value comes from data memory
    // 1 =  rd value comes from alu output
      
     memWrite = 0;
     branch = 0;
     jump = 0;
     mux_jalrTarget_sel = 0;
     mux_writeData_sel = 2'b01;
     f = 3'b100;
     end

     
     /////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
     
     // sb rs2, imm(rs1)
     // sh rs2, imm(rs1)
     // sw rs2, imm(rs1)
     
     7'b0100011: begin // store
     aluOp= 2'b00;
     aluSrcA = 0; // rs1
     aluSrcB = 1; // imm
     regWrite = 0;
     memRead = 0;
     memWrite = 1;
     branch = 0;
     jump = 0;
     mux_jalrTarget_sel = 0;
     mux_writeData_sel = 2'b00;
     f = 3'b100;
     end
     
     
     /////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
     
     // addi rd, rs1, imm
     
     7'b0010011: begin // I
     aluOp= 2'b01; 
     aluSrcA = 0;
     aluSrcB = 1;
     regWrite = 1;
     memRead = 0; // we dont want unintentional memory reads
     memWrite = 0;
     branch = 0;
     jump = 0;
     mux_jalrTarget_sel = 0;
     mux_writeData_sel = 2'b00; // alu ka data write in rd
     f = 3'b100;
     end
     
     /////////////////////////////////////////////////////////////////////////////////////////////////////////////
     
     7'b0110011: begin // R
     aluOp= 2'b01;
     aluSrcA = 0;
     aluSrcB = 0;
     regWrite = 1;
     memRead = 0;
     memWrite = 0;
     branch = 0;
     jump =0;
     mux_jalrTarget_sel = 0;
     mux_writeData_sel = 2'b00;
     f = 3'b101; // R-type flag: alu_control only treats funct7=0100000 as SUB when f==101
     end
     
     ////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
     
     // beq
     // bne
     
     7'b1100011: begin // B
     aluOp= 2'b10;
     aluSrcA = 0;
     aluSrcB = 0;
     regWrite = 0;
     memRead = 0;
     // memoryRead is zero so by default this can be 1 
     memWrite = 0;
     branch = 1;
     jump = 0; // used in case of jal and jalr
     mux_jalrTarget_sel = 0;
     mux_writeData_sel = 2'b00;
     f = 3'b100;
     end
     
     ////////////////////////////////////////////////////////////////////////////////////////////////////////
     
     7'b1100111: begin // Jalr
     aluOp= 2'b11;
     f = 3'b000;
     aluSrcA = 0; // rs1
     aluSrcB = 1; // imm
     regWrite = 1;
     memRead = 0;
     memWrite = 0;
     branch = 1;
     jump = 1;
     mux_jalrTarget_sel = 1;
     mux_writeData_sel = 2'b10; // write pc+4 into rd
     end
     
     // hardware ensures the target is always a valid instruction address.
     
     //////////////////////////////////////////////////////////////////////////////////////////////////////
     
     7'b1101111: begin // Jal
     aluOp= 2'b11;
     f = 3'b001;
     aluSrcA = 0;
     aluSrcB = 1;
     // does not matter but we set it a specific value anyway
     // there is a specific value at every input of every module, we just choose
     // to ignore them using a mux
     
     regWrite = 1;
     memRead = 0;
     memWrite = 0;
     branch = 1;
     jump =1; // jump to pc+ offset
     mux_jalrTarget_sel = 0;
     mux_writeData_sel = 2'b10;
     end
     
     //////////////////////////////////////////////////////////
     
     // lui
     
     7'b0110111: begin 
     aluOp= 2'b11;
     f = 3'b010;
     aluSrcA = 0;
     aluSrcB = 1;
     regWrite = 1;
     memRead = 0;
     memWrite = 0;
     branch = 0;
     jump = 0;
     mux_jalrTarget_sel = 0;
     mux_writeData_sel = 2'b00;
     end
     
     // auipc
     
     7'b0010111: begin 
     aluOp= 2'b11;
     f = 3'b011;
     aluSrcA = 1; // pc
     aluSrcB = 1; // imm
     regWrite = 1;
     memRead = 0;
     memWrite = 0;
     branch = 0;
     jump = 0;
     mux_jalrTarget_sel = 0;
     mux_writeData_sel = 2'b00;
     end
     
     endcase
     end
     
endmodule


