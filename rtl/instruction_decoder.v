///////////////////////////////////////////////////////////////////////
// RISC-V RV32I Instruction Decoder (Top-Level Module)
//
// FIXED VERSION: Opcode-based field masking for rs1 and rs2
//
///////////////////////////////////////////////////////////////////////

// Define parameter constants for the entire decoder
`timescale 1ns / 1ps

module instruction_decoder (
    input  wire [31:0] instruction,

    output wire [4:0]  rd,           
    output wire [4:0]  rs1,          
    output wire [4:0]  rs2,          
    output wire [31:0] imm_value,    
    output wire [3:0]  alu_op,       
    output wire        reg_write_en, 
    output wire        mem_read_en,  
    output wire        mem_write_en, 
    output wire        branch_en,    
    output wire        jump_en,      
    output wire        alu_src,      
    output wire [2:0]  wb_sel,       
    output wire [2:0]  imm_type,     
    output wire        is_valid,     
    output wire        is_illegal    
);

// Internal wires for connecting modules
wire [6:0] opcode_int;
wire [4:0] rd_int;
wire [4:0] rs1_int;
wire [4:0] rs2_int_raw;
wire [2:0] funct3_int;
wire [6:0] funct7_int;
wire [1:0] instr_type;

// ============================================================================
// Module 1: Instruction Field Extractor
// ============================================================================
instruction_field_extractor u_field_extractor (
    .instruction(instruction),
    .opcode   (opcode_int),
    .rd       (rd_int),
    .rs1      (rs1_int),
    .rs2      (rs2_int_raw),
    .funct3   (funct3_int),
    .funct7   (funct7_int)
);

// ============================================================================
// Module 2: Opcode Decoder
// ============================================================================
opcode_decoder u_opcode_decoder (
    .opcode   (opcode_int),
    .instr_type(instr_type),
    .is_valid (is_valid),
    .is_illegal(is_illegal)
);

// ============================================================================
// Module 3: Instruction Fields to Top-Level Ports
// ============================================================================
// Updated rs2 assignment: preserve raw rs2 for illegal instructions
assign rd = rd_int;

assign rs1 = (opcode_int == 7'b0110111 ||  // LUI
              opcode_int == 7'b0010111 ||  // AUIPC
              opcode_int == 7'b1101111) ?  // JAL
             5'b00000 : rs1_int;

// Updated rs2: preserve raw rs2 for illegal instructions
assign rs2 = (is_illegal ||
              opcode_int == 7'b0110011 ||  // R-type
              opcode_int == 7'b0100011 ||  // Store
              opcode_int == 7'b1100011) ?  // Branch
             rs2_int_raw : 5'b00000;

// ============================================================================
// Module 4: Immediate Generator
// ============================================================================
immediate_generator u_imm_gen (
    .instruction(instruction),
    .imm_type   (imm_type),
    .imm_value  (imm_value)
);

// ============================================================================
// Module 5: Main Control
// ============================================================================
main_control u_main_control (
    .opcode        (opcode_int),
    .funct3        (funct3_int),
    .funct7        (funct7_int),
    .instr_type    (instr_type),
    .is_illegal    (is_illegal),
    .reg_write_en  (reg_write_en),
    .mem_read_en   (mem_read_en),
    .mem_write_en  (mem_write_en),
    .branch_en     (branch_en),
    .jump_en       (jump_en),
    .alu_src       (alu_src),
    .wb_sel        (wb_sel),
    .alu_op        (alu_op),
    .imm_type      (imm_type)
);

endmodule
