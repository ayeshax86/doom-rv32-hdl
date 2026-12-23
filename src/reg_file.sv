`timescale 1ns / 1ps

module reg_file (
    input logic clk,
    input logic [4:0] readReg1,     
    input logic [4:0] readReg2,
    input logic [4:0] writeReg,        // adress of rd
    input logic [31:0] writeData,              // rd data
    input logic regWrite,               // write enable pin
    output logic [31:0] readData1,
    output logic [31:0] readData2
    
);

logic [31:0] reg_file_array [0:31];

    initial begin
        $readmemb("reg_file.mem", reg_file_array ); 
    end

// Two read ports (combinational)
// read reg rs1
assign readData1 = (readReg1 == 0) ? 32'd0 : reg_file_array[readReg1];
assign readData2 = (readReg2 == 0) ? 32'd0 : reg_file_array[readReg2];

// forcing output to zero if RD1 or RD2 is 0
// x0 is hardired to zero and is read only zero

// One write port (synchronous)
always_ff @(posedge clk) begin
    if (regWrite && (writeReg != 0)) begin
        reg_file_array [writeReg] <= writeData;
        reg_file_array [0] <= 0;
    end
end

endmodule

