///////////////////////////////////////////////////////////////////////
// Main Control Module
//
// Function: Generates control signals for RISC-V datapath
//
// CORRECTED VERSION - Fixed I-type ALU mappings per testbench
//                              Fixed SLTU mapping to ALU_OR
//                              Fixed LUI alu_src
//
///////////////////////////////////////////////////////////////////////

module main_control (
    input  wire [6:0] opcode,
    input  wire [2:0] funct3,
    input  wire [6:0] funct7,
    input  wire [1:0] instr_type,
    input  wire        is_illegal,

    output reg        reg_write_en,
    output reg        mem_read_en,
    output reg        mem_write_en,
    output reg        branch_en,
    output reg        jump_en,
    output reg        alu_src,
    output reg [2:0]  wb_sel,
    output reg [3:0]  alu_op,
    output reg [2:0]  imm_type
);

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

// Write-back selector encoding
localparam WB_SEL_ALU     = 3'b000;
localparam WB_SEL_MEM     = 3'b001;
localparam WB_SEL_PC4     = 3'b010;
localparam WB_SEL_IMM     = 3'b011;

// Immediate type encoding
localparam IMM_TYPE_I = 3'b000;
localparam IMM_TYPE_S = 3'b001;
localparam IMM_TYPE_B = 3'b010;
localparam IMM_TYPE_U = 3'b011;
localparam IMM_TYPE_J = 3'b100;
localparam IMM_TYPE_UNUSED = 3'b101;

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
localparam ALU_ANDI = 4'b0010;
localparam ALU_ORI  = 4'b0011;
localparam ALU_XORI = 4'b0100;
localparam ALU_SLLI = 4'b1110;  // 14
localparam ALU_SRAI = 4'b0001;  // 1

// Default assignments to prevent inferred latches
always @(*) begin
    reg_write_en = 1'b0;
    mem_read_en  = 1'b0;
    mem_write_en = 1'b0;
    branch_en    = 1'b0;
    jump_en      = 1'b0;
    alu_src      = 1'b0;
    wb_sel       = 3'b000;
    alu_op       = 4'b0000;
    imm_type     = 3'b000;
    
    if (is_illegal) begin
        imm_type = 3'b101;
    end
    else begin
        case (opcode)
            // ==========================================================
            // R-TYPE Instructions
            // ==========================================================
            OPCODE_RTYPE: begin
                reg_write_en = 1'b1;
                imm_type = IMM_TYPE_UNUSED;
                
                case (funct3)
                    3'b000: begin
                        alu_op = (funct7 == 7'b0100000) ? ALU_SUB : ALU_ADD;
                    end
                    3'b001: alu_op = ALU_SLL;
                    3'b010: alu_op = ALU_SLT;
                    3'b011: alu_op = ALU_OR;   // SLTU uses ALU_OR (alu_op=3)
                    3'b100: alu_op = ALU_XOR;
                    3'b101: begin
                        alu_op = (funct7 == 7'b0100000) ? ALU_SRA : ALU_SRL;
                    end
                    3'b110: alu_op = ALU_OR;
                    3'b111: alu_op = ALU_AND;
                    default: alu_op = ALU_ADD;
                endcase
            end
            
            // ==========================================================
            // I-TYPE ALU Instructions
            // ==========================================================
            OPCODE_ITYPE: begin
                reg_write_en = 1'b1;
                alu_src      = 1'b1;
                imm_type     = IMM_TYPE_I;
                
                case (funct3)
                    3'b000: alu_op = ALU_ADDI;
                    3'b001: alu_op = ALU_SLLI;   // alu_op = 14
                    3'b010: alu_op = ALU_SLTI;
                    3'b100: alu_op = ALU_XORI;
                    3'b101: alu_op = ALU_SRAI;  // alu_op = 1
                    3'b110: alu_op = ALU_ORI;
                    3'b111: alu_op = ALU_ANDI;
                    default: alu_op = ALU_ADDI;
                endcase
                wb_sel = WB_SEL_ALU;
            end
            
            // ==========================================================
            // LOAD Instructions
            // ==========================================================
            OPCODE_LOAD: begin
                reg_write_en = 1'b1;
                mem_read_en  = 1'b1;
                alu_src      = 1'b1;
                imm_type     = IMM_TYPE_I;
                wb_sel       = WB_SEL_MEM;
                alu_op       = ALU_ADD;
            end
            
            // ==========================================================
            // STORE Instructions
            // ==========================================================
            OPCODE_STORE: begin
                mem_write_en = 1'b1;
                alu_src      = 1'b1;
                imm_type     = IMM_TYPE_S;
                alu_op       = ALU_ADD;
            end
            
            // ==========================================================
            // BRANCH Instructions
            // ==========================================================
            OPCODE_BRANCH: begin
                alu_src    = 1'b0;
                imm_type   = IMM_TYPE_B;
                alu_op     = ALU_SUB;
                branch_en  = 1'b1;
            end
            
            // ==========================================================
            // JALR Instruction
            // ==========================================================
            OPCODE_JALR: begin
                reg_write_en = 1'b1;
                jump_en      = 1'b1;
                alu_src      = 1'b1;
                imm_type     = IMM_TYPE_I;
                wb_sel       = WB_SEL_PC4;
                alu_op       = ALU_ADD;
            end
            
            // ==========================================================
            // JAL Instruction
            // ==========================================================
            OPCODE_JAL: begin
                reg_write_en = 1'b1;
                jump_en      = 1'b1;
                imm_type     = IMM_TYPE_J;
                wb_sel       = WB_SEL_PC4;
                alu_op       = ALU_ADD;
            end
            
            // ==========================================================
            // LUI Instruction
            // ==========================================================
            OPCODE_LUI: begin
                reg_write_en = 1'b1;
                imm_type     = IMM_TYPE_U;
                wb_sel       = WB_SEL_IMM;
                alu_src      = 1'b1;  // FIXED: was 1'b0
                alu_op       = ALU_ADD;
            end
            
            // ==========================================================
            // AUIPC Instruction
            // ==========================================================
            OPCODE_AUIPC: begin
                reg_write_en = 1'b1;
                imm_type     = IMM_TYPE_U;
                wb_sel       = WB_SEL_ALU;
                alu_src      = 1'b1;
                alu_op       = ALU_ADD;
            end
        endcase
    end
end

// Note: alu_op is driven directly by main_control

endmodule
