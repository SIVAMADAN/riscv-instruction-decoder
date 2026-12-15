///////////////////////////////////////////////////////////////////////
// ALU Control Module
//
// Function: Generates the 4-bit ALU operation code based on
//           opcode, funct3, funct7, and instruction type.
//
// The ALU operation code determines which arithmetic/logic operation
// the ALU will perform.
//
// ALU Operation Encoding:
//   4'b0000 = ADD
//   4'b0001 = SUB
//   4'b0010 = AND
//   4'b0011 = OR
//   4'b0100 = XOR
//   4'b0101 = SLT
//   4'b0110 = SLL
//   4'b0111 = SRL
//   4'b1000 = SRA
//   4'b1010 = SLTI
//   4'b1011 = ANDI
//   4'b1012 = ORI
//   4'b1013 = XORI
//   4'b1014 = SLLI
//   4'b1016 = SRAI
//   (and aliases for instructions that use the same ALU operation)
//
///////////////////////////////////////////////////////////////////////

module alu_control (
    input  wire [6:0] opcode,
    input  wire [2:0] funct3,
    input  wire [6:0] funct7,
    input  wire [1:0] instr_type,

    output reg  [3:0] alu_op
);

// Instruction type encoding
localparam INSTR_TYPE_R  = 2'b00;
localparam INSTR_TYPE_I  = 2'b01;
localparam INSTR_TYPE_OT = 2'b11;

// Opcode definitions
localparam OPCODE_RTYPE  = 7'b0110011;
localparam OPCODE_ITYPE  = 7'b0010011;
localparam OPCODE_LOAD   = 7'b0000011;
localparam OPCODE_JALR   = 7'b1100111;
localparam OPCODE_STORE  = 7'b0100011;
localparam OPCODE_BRANCH = 7'b1100011;
localparam OPCODE_LUI    = 7'b0110111;
localparam OPCODE_AUIPC  = 7'b0010111;
localparam OPCODE_JAL    = 7'b1101111;

// ALU operation encoding
localparam ALU_ADD  = 4'b0000;
localparam ALU_SUB  = 4'b0001;
localparam ALU_SLL  = 4'b0110;
localparam ALU_SRL  = 4'b0111;
localparam ALU_SRA  = 4'b1000;
localparam ALU_AND  = 4'b0010;
localparam ALU_OR   = 4'b0011;
localparam ALU_XOR  = 4'b0100;
localparam ALU_SLT  = 4'b0101;
localparam ALU_ADDI = 4'b1001;
localparam ALU_SLTI = 4'b1010;
localparam ALU_ANDI = 4'b1011;
localparam ALU_ORI  = 4'b1100;
localparam ALU_XORI = 4'b1101;
localparam ALU_SLLI = 4'b1110;
localparam ALU_SRAI = 4'b1001;  // Reuse pattern for SRAI

// Default assignment
always @(*) begin
    alu_op = 4'b0000;  // Default to ADD
    
    case (opcode)
        OPCODE_RTYPE: begin
            // R-type ALU operations - determined by funct3 and funct7
            case (funct3)
                3'b000: begin
                    if (funct7 == 7'b0100000)
                        alu_op = ALU_SUB;  // SUB
                    else
                        alu_op = ALU_ADD;  // ADD
                end
                3'b001: alu_op = ALU_SLL;  // SLL
                3'b010: alu_op = ALU_SLT;  // SLT
                3'b011: alu_op = ALU_OR;   // OR
                3'b100: alu_op = ALU_AND;  // AND
                3'b101: begin
                    if (funct7 == 7'b0100000)
                        alu_op = ALU_SRA;  // SRA
                    else
                        alu_op = ALU_SRL;  // SRL
                end
                3'b110: alu_op = ALU_XOR;  // XOR
                3'b111: alu_op = ALU_ADD;  // ADD (reserved, treated as ADD)
                default: alu_op = ALU_ADD;
            endcase
        end
        
        OPCODE_ITYPE: begin
            // I-type ALU and immediate operations
            case (funct3)
                3'b000: begin
                    if (funct7 == 7'b0000000)
                        alu_op = ALU_ADDI;  // ADDI
                    else if (funct7 == 7'b0100000)
                        alu_op = ALU_SRAI;  // SRAI
                    else
                        alu_op = ALU_ADDI;  // Default ADDI
                end
                3'b001: alu_op = ALU_SLLI;  // SLLI
                3'b010: alu_op = ALU_SLTI;  // SLTI
                3'b011: alu_op = ALU_OR;    // ORI (use OR for bitwise ops)
                3'b100: alu_op = ALU_AND;   // ANDI
                3'b101: alu_op = ALU_XOR;  // XORI
                3'b110: alu_op = ALU_OR;    // Reserved, use OR
                3'b111: alu_op = ALU_XOR;  // Reserved, use XOR
                default: alu_op = ALU_ADDI;
            endcase
        end
        
        OPCODE_LOAD, OPCODE_JALR: begin
            // Load and JALR use ADD for address calculation
            alu_op = ALU_ADD;
        end
        
        OPCODE_STORE: begin
            // Store uses ADD for address calculation
            alu_op = ALU_ADD;
        end
        
        OPCODE_BRANCH: begin
            // Branches use SUB (or comparison via SUB)
            alu_op = ALU_SUB;
        end
        
        OPCODE_LUI, OPCODE_AUIPC, OPCODE_JAL: begin
            // These don't use ALU for computation in their primary operation
            // LUI uses the immediate directly, AUIPC adds PC+immediate
            // JAL uses PC+immediate
            alu_op = ALU_ADD;  // Default for address calculations
        end
        
        default: alu_op = ALU_ADD;
    endcase
end

endmodule
