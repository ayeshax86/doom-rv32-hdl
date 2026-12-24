`timescale 1ns / 1ps

// One memory, one address space: code, constants, globals, stack all live here.
// Two ports:
//   Port A (fetch) : fetchAddress -> instruction        (read only, combinational)
//   Port B (data)  : address/writeData/memRead/memWrite/funct3 -> readData
// Size is a parameter (WORDS x 4 bytes). Default 16384 words = 64 KB.
// Loads one image file at time 0 (code at address 0, data right after it).

module unified_mem #(
    parameter int WORDS = 16384
)(
    input  logic        clk,

    // port A: instruction fetch
    input  logic [31:0] fetchAddress,
    output logic [31:0] instruction,

    // port B: load / store
    input  logic        memRead,
    input  logic        memWrite,
    input  logic [31:0] address,
    input  logic [31:0] writeData,
    output logic [31:0] readData,
    input  logic [2:0]  funct3
);

    localparam int AW = $clog2(WORDS);

    logic [31:0] mem [0:WORDS-1];

    initial begin
        for (int i = 0; i < WORDS; i++) mem[i] = 32'd0;
        $readmemh("inst_mem_file.mem", mem);
    end

    // word index of each port (drop the 2 byte-offset bits)
    logic [AW-1:0] fetchIndex, index;
    assign fetchIndex = fetchAddress[AW+1:2];
    assign index      = address[AW+1:2];

    // ---------------- port A: fetch ----------------
    assign instruction = mem[fetchIndex];

    // ---------------- port B: store (synchronous) ----------------
    always_ff @(posedge clk) begin
        if (memWrite) begin
            case (funct3)
                3'b010: mem[index] <= writeData;                                // SW
                3'b000: mem[index][(address[1:0]*8)+:8]  <= writeData[7:0];     // SB
                3'b001: mem[index][(address[1]*16)+:16]  <= writeData[15:0];    // SH
                default: ;
            endcase
        end
    end

    // ---------------- port B: load (combinational) ----------------
    always_comb begin
        if (memRead) begin
            case (funct3)
                3'b010: readData = mem[index];                                                   // LW
                3'b000: readData = {{24{mem[index][(address[1:0]*8)+7]}},
                                    mem[index][(address[1:0]*8)+:8]};                            // LB
                3'b001: readData = {{16{mem[index][(address[1]*16)+15]}},
                                    mem[index][(address[1]*16)+:16]};                            // LH
                3'b100: readData = {24'b0, mem[index][(address[1:0]*8)+:8]};                     // LBU
                3'b101: readData = {16'b0, mem[index][(address[1]*16)+:16]};                     // LHU
                default: readData = 32'b0;
            endcase
        end else begin
            readData = 32'b0;
        end
    end

endmodule
