///////////////////////////////////////////////////////////////////////
// Instruction Field Extractor Module
//
// Function: Extracts individual fields from a 32-bit RV32I instruction
//           word into named signals for downstream modules.
//
// This module performs simple bit-slicing operations. According to the
// RISC-V ISA specification, these field positions are fixed.
//
// Input:  instruction[31:0] - The 32-bit instruction word
// Output: All instruction fields (opcode, rd, rs1, rs2, funct3, funct7)
//
///////////////////////////////////////////////////////////////////////

module instruction_field_extractor (
    input  wire [31:0] instruction,

    output wire [6:0]  opcode,    // Bits [6:0] - Always at LSB position
    output wire [4:0]  rd,        // Bits [11:7] - Destination register
    output wire [4:0]  rs1,       // Bits [19:15] - Source register 1
    output wire [4:0]  rs2,       // Bits [24:20] - Source register 2
    output wire [2:0]  funct3,    // Bits [14:12] - Primary function code
    output wire [6:0]  funct7     // Bits [31:25] - Secondary function code
);

// Direct bit-slicing assignments
// The bit order in Verilog is conventionally written MSB [31] to LSB [0]
// This matches the RISC-V ISA specification exactly

assign opcode   = instruction[6:0];    // Always in position 0
assign rd       = instruction[11:7];   // Always 5 bits
assign rs1      = instruction[19:15];  // Always 5 bits
assign rs2      = instruction[24:20];  // Always 5 bits
assign funct3   = instruction[14:12];  // Always 3 bits
assign funct7   = instruction[31:25];  // Always 7 bits

endmodule
