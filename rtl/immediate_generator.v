///////////////////////////////////////////////////////////////////////
// Immediate Generator Module
//
// Function: Generates sign-extended immediates for all instruction formats
//
// CORRECTED VERSION - Added shift-immediate extraction for SLLI/SRAI
//
///////////////////////////////////////////////////////////////////////

module immediate_generator (
    input  wire [31:0] instruction,
    input  wire [2:0]  imm_type,

    output reg  [31:0] imm_value
);

// Immediate type definitions
localparam IMM_TYPE_I = 3'b000;  // I-type: 12-bit signed immediate (from bits [31:20])
localparam IMM_TYPE_S = 3'b001;  // S-type: 12-bit signed immediate
localparam IMM_TYPE_B = 3'b010;  // B-type: 12-bit signed branch offset
localparam IMM_TYPE_U = 3'b011;  // U-type: 20-bit unsigned immediate
localparam IMM_TYPE_J = 3'b100;  // J-type: 21-bit signed jump offset

// Opcode and funct3 for shift-immediate detection
localparam OPCODE_ITYPE = 7'b0010011;
localparam FUNCT3_SLLI  = 3'b001;
localparam FUNCT3_SRAI  = 3'b101;

// Default assignment to prevent inferred latches
always @(*) begin
    imm_value = 32'b0;
    
    case (imm_type)
        IMM_TYPE_I: begin
            // Check for shift-immediate (SLLI or SRAI)
            // For shift operations, only use bits[24:20] as zero-extended shift amount
            if (instruction[6:0] == OPCODE_ITYPE &&
                (instruction[14:12] == FUNCT3_SLLI || 
                 instruction[14:12] == FUNCT3_SRAI)) begin
                imm_value = {27'b0, instruction[24:20]};
            end
            else begin
                imm_value = {{20{instruction[31]}}, instruction[31:20]};
            end
        end
        
        IMM_TYPE_S: begin
            imm_value = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};
        end
        
        IMM_TYPE_B: begin
            // B-type: imm[12:0] = {instruction[31], instruction[30:25], instruction[11:8], instruction[7], 1'b0}
            imm_value = {{19{instruction[31]}}, instruction[31], instruction[7],
                         instruction[30:25], instruction[11:8], 1'b0};
        end
        
        IMM_TYPE_U: begin
            imm_value = {instruction[31:12], 12'b0};
        end
        
        IMM_TYPE_J: begin
            // J-type: imm[20:0] = {instruction[31], instruction[19:12], instruction[20], instruction[30:21], 1'b0}
            imm_value = {{11{instruction[31]}}, instruction[31], instruction[19:12],
                         instruction[20], instruction[30:21], 1'b0};
        end
        
        default: begin
            imm_value = 32'b0;
        end
    endcase
end

endmodule
