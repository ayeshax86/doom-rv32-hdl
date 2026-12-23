`timescale 1ns / 1ps

module inst_mem ( 
    input  logic [31:0] readAddress,
    output logic [31:0] instruction
);

    // 1KB instruction memory (256 words of 32-bit)
    logic [31:0] inst_mem_array [0:255];

    initial begin
        $readmemh("inst_mem_file.mem", inst_mem_array); 
    end
    
    // use word addressing (ignore lowest 2 bits of PC)
    assign instruction = inst_mem_array[readAddress[9:2]];

endmodule
