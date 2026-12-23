module imm_gen (

    input  logic [31:0] instruction,
    output logic [31:0] imm_out
    
);

    always_comb begin
        case (instruction[6:0])
            7'b0000011: // LW (I-type)
                imm_out = {{20{instruction[31]}}, instruction[31:20]};

            7'b0010011: // ADDI (I-type)
                imm_out = {{20{instruction[31]}}, instruction[31:20]};

            7'b0100011: // SW (S-type)
                imm_out = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};

            7'b1100011: begin // BEQ (B-type)
                imm_out = {{19{instruction[31]}}, instruction[31], instruction[7],
                           instruction[30:25], instruction[11:8], 1'b0};
                end

            7'b1101111: // JAL (J-type)
                imm_out = {{12{instruction[31]}}, instruction[19:12], instruction[20],
                           instruction[30:21], 1'b0};

            7'b1100111: // JALR (I-type)
                imm_out = {{20{instruction[31]}}, instruction[31:20]};
            7'b0110111: // LUI (U-type): ALU shifts aluB[19:0] left by 12
                imm_out = {12'b0, instruction[31:12]};
            7'b0010111: // AUIPC (U-type): pc + (imm << 12)
                imm_out = {instruction[31:12], 12'b0};

            default:
                imm_out = 32'b0;
        endcase
    end
endmodule

