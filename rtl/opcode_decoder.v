///////////////////////////////////////////////////////////////////////
// Opcode Decoder Module
//
// Function: Decodes the 7-bit opcode to determine instruction type,
//           validity, and whether the instruction is illegal.
//
// According to RV32I specification, the opcode defines the primary
// instruction format (R, I, S, B, U, J types).
//
// Encoding:
//   2'b00 = R-type (Register operations)
//   2'b01 = I-type (Immediate, Load, JALR)
//   2'b11 = Other (S, B, U, J types grouped)
//
// An opcode not in the RV32I base ISA is flagged as illegal.
//
///////////////////////////////////////////////////////////////////////

module opcode_decoder (
    input  wire [6:0] opcode,

    output reg  [1:0] instr_type,  // 00=R, 01=I, 11=Other(S/B/U/J)
    output reg        is_valid,    // 1 = valid instruction
    output reg        is_illegal   // 1 = illegal/unsupported opcode
);

// Opcode definitions per RV32I specification
localparam OPCODE_RTYPE  = 7'b0110011;  // 0x33
localparam OPCODE_ITYPE  = 7'b0010011;  // 0x13
localparam OPCODE_LOAD   = 7'b0000011;  // 0x03
localparam OPCODE_STORE  = 7'b0100011;  // 0x23
localparam OPCODE_BRANCH = 7'b1100011;  // 0x63
localparam OPCODE_LUI    = 7'b0110111;  // 0x37
localparam OPCODE_AUIPC  = 7'b0010111;  // 0x17
localparam OPCODE_JAL    = 7'b1101111;  // 0x6F
localparam OPCODE_JALR   = 7'b1100111;  // 0x67

// Default assignments to prevent inferred latches
always @(*) begin
    instr_type = 2'b00;
    is_valid   = 1'b0;
    is_illegal = 1'b1;
    
    case (opcode)
        OPCODE_RTYPE:  begin
            instr_type = 2'b00;  // R-type
            is_valid   = 1'b1;
            is_illegal = 1'b0;
        end
        
        OPCODE_ITYPE:  begin
            instr_type = 2'b01;  // I-type
            is_valid   = 1'b1;
            is_illegal = 1'b0;
        end
        
        OPCODE_LOAD:   begin
            instr_type = 2'b01;  // I-type (Load)
            is_valid   = 1'b1;
            is_illegal = 1'b0;
        end
        
        OPCODE_JALR:   begin
            instr_type = 2'b01;  // I-type (JALR)
            is_valid   = 1'b1;
            is_illegal = 1'b0;
        end
        
        OPCODE_STORE:  begin
            instr_type = 2'b11;  // S-type (Other group)
            is_valid   = 1'b1;
            is_illegal = 1'b0;
        end
        
        OPCODE_BRANCH: begin
            instr_type = 2'b11;  // B-type (Other group)
            is_valid   = 1'b1;
            is_illegal = 1'b0;
        end
        
        OPCODE_LUI:    begin
            instr_type = 2'b11;  // U-type (Other group)
            is_valid   = 1'b1;
            is_illegal = 1'b0;
        end
        
        OPCODE_AUIPC:  begin
            instr_type = 2'b11;  // U-type (Other group)
            is_valid   = 1'b1;
            is_illegal = 1'b0;
        end
        
        OPCODE_JAL:    begin
            instr_type = 2'b11;  // J-type (Other group)
            is_valid   = 1'b1;
            is_illegal = 1'b0;
        end
        
        default: begin
            // Any unknown opcode is illegal
            instr_type = 2'b00;
            is_valid   = 1'b0;
            is_illegal = 1'b1;
        end
    endcase
end

endmodule
