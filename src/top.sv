/*

whats left:
pc+4 karna ha
memory se multipler hata ke koi acha hardware dalna ha
memory me check lagana ha invalid address ka 
alu_logic wala sari inst types ke liye check
checking every individual case
tester code provided
report update

*/


`timescale 1ns / 1ps

module top(
input logic clk, rst
);


logic [31:0]wire1;
logic [31:0]wire2; 
logic [31:0]wire3;
logic [31:0]wire4;
logic [31:0]wire5;
logic [31:0]wire6;
logic wire7;
logic wire8;
logic [1:0]wire9;
logic wire10;
logic wire11;
logic wire12;
logic wire13;
logic wire14;
logic wire15;
logic wire16;
logic [3:0]wire17;
logic [2:0]wire18;
logic wire19;
logic [31:0]wire20;
logic wire21;
logic wire22;
logic [31:0]wire24;
logic [31:0]wire25;
logic [31:0]wire26;

logic [31:0]wire27;
logic [31:0]wire28;
logic [31:0]wire29;
logic [31:0]wire222;

logic wire31;
logic wire33;
logic wire34;
logic [1:0]wire123;
logic [31:0]wire99;
logic [2:0] wire98;


////////////////////////////////////////////////////////////////////////////////////////////////////

program_counter u1 (
.clk(clk),//
.rst(rst),//
.pc(wire1),//
.pcUpdate(wire222)//
);

adderPcPlusImm u3(
.offset(wire3), 
.pc(wire1),
.pcPlusImm(wire4)
);

adderPcPlus4 u4(
.pc(wire1),
.pcPlus4(wire5)
);

inst_mem u5 (
.readAddress (wire1),
.instruction (wire6)
);


control u6 ( 
.instruction(wire6[6:0]), 
.regWrite(wire8),
.aluOp(wire9),
.aluSrcA(wire10),
.aluSrcB(wire19),
.memRead(wire11),
.memWrite(wire13),
.branch(wire14),
.jump(wire15),
.mux_jalrTarget_sel(wire16),
.mux_writeData_sel(wire123),
.f(wire98)
);


alu_control u7 (
.f3(wire6[14:12]), 
.f7(wire6[31:25]),
.aluOp(wire9),
.aluCtrl(wire17),
.funct3(wire18),
.f(wire98)
);


alu_logic u8 (
.aluA(wire27),
.aluB(wire28),
.aluCtrl(wire17),
.result(wire20),
.zero(wire21),
.nzero(wire22)
);


data_mem u9 (
.clk(clk),
.memRead(wire11),
.memWrite(wire13),
.address(wire20),
.writeData(wire26),
.readData(wire29),
.funct3(wire18)
);


imm_gen u10 (
.instruction(wire6),
.imm_out(wire3)
);


reg_file u11 (
.clk(clk),
.readReg1(wire6[19:15]),  
.readReg2(wire6[24:20]),
.writeReg(wire6[11:7]),    
.writeData(wire24),              
.regWrite(wire8),              
.readData1(wire25),
.readData2(wire26)
);


mux_writeData u12  (
.mux_writeData_sel(wire123),
.readData(wire29),
.aluResult(wire20),
.pcPlus4(wire5),
.mux_writeData_out(wire24)
);

mux_pcUpdate u20 (
.mux_pcUpdate_sel(wire7),
.pcPlusOffset(wire4),
.pcPlus4(wire5),
.mux_pcUpdate_out(wire2)
);


mux_pcUpdate2 u13 (
.mux_pcUpdate2_sel(wire16),
.from_mux_pcUpdate(wire2),
.jalrTarget(wire20),
.mux_pcUpdate2_out(wire222)
);

mux_aluA u14 (
.mux_aluA_sel(wire10),
.pc(wire1),
.rs1(wire25),
.mux_aluA_out(wire27)
);

mux_aluB u15 (
.mux_aluB_sel(wire19),
.imm(wire3),
.rs2(wire26),
.mux_aluB_out(wire28)
);

nZeroFlag u16 (
.branch(wire14),
.nZero(wire22),
.nZeroFlag(wire34)
);

and_jump u17 (
.branch(wire14),
.jump(wire15),
.do_jump(wire33)
); 


or_gate u18 (
.zero(wire31),
.nZero(wire34),
.jump(wire33),
.pcUpdate(wire7)
);

zeroFlag u19 (
.branch(wire14),
.zero(wire21),
.zeroFlag(wire31)
);


endmodule



