///////////////////////////////////////////////////////////////////////
// Self-Checking Testbench for RISC-V Instruction Decoder
//
// This testbench automatically verifies the functionality of the
// instruction decoder by:
//   1. Applying a 32-bit instruction word
//   2. Waiting for combinational logic to settle
//   3. Comparing decoded signals with expected values
//   4. Reporting PASS/FAIL for each test case
//   5. Summarizing overall test results
//
// Covers 35+ test cases for R, I, S, B, U, J instruction types.
//
///////////////////////////////////////////////////////////////////////

`timescale 1ns / 1ps

module tb_instruction_decoder();

    // Inputs
    reg  [31:0] instruction;

    // Outputs
    wire [4:0]  rd;
    wire [4:0]  rs1;
    wire [4:0]  rs2;
    wire [31:0] imm_value;
    wire [3:0]  alu_op;
    wire        reg_write_en;
    wire        mem_read_en;
    wire        mem_write_en;
    wire        branch_en;
    wire        jump_en;
    wire        alu_src;
    wire [2:0]  wb_sel;
    wire [2:0]  imm_type;
    wire        is_valid;
    wire        is_illegal;

    // Internal test state
    integer test_case_count = 0;
    integer pass_count = 0;
    integer fail_count = 0;

    // Instantiate Unit Under Test (UUT)
    instruction_decoder u_decoder (
        .instruction(instruction),
        .rd(rd),
        .rs1(rs1),
        .rs2(rs2),
        .imm_value(imm_value),
        .alu_op(alu_op),
        .reg_write_en(reg_write_en),
        .mem_read_en(mem_read_en),
        .mem_write_en(mem_write_en),
        .branch_en(branch_en),
        .jump_en(jump_en),
        .alu_src(alu_src),
        .wb_sel(wb_sel),
        .imm_type(imm_type),
        .is_valid(is_valid),
        .is_illegal(is_illegal)
    );

    // ========================================================================
    // Task: check_outputs
    // ========================================================================
    task check_outputs(
        input [4:0]  exp_rd,
        input [4:0]  exp_rs1,
        input [4:0]  exp_rs2,
        input [31:0] exp_imm,
        input [3:0]  exp_alu_op,
        input        exp_reg_wr,
        input        exp_mem_rd,
        input        exp_mem_wr,
        input        exp_branch,
        input        exp_jump,
        input        exp_alu_src,
        input [2:0]  exp_wb_sel,
        input [2:0]  exp_imm_type,
        input        exp_valid,
        input        exp_illegal,
        input [127:0] test_name
    );
    begin
        test_case_count = test_case_count + 1;
        #5;

        if (rd === exp_rd && rs1 === exp_rs1 && rs2 === exp_rs2 &&
            imm_value === exp_imm && alu_op === exp_alu_op &&
            reg_write_en === exp_reg_wr && mem_read_en === exp_mem_rd &&
            mem_write_en === exp_mem_wr && branch_en === exp_branch &&
            jump_en === exp_jump && alu_src === exp_alu_src &&
            wb_sel === exp_wb_sel && imm_type === exp_imm_type &&
            is_valid === exp_valid &&
            is_illegal === exp_illegal)
        begin
            pass_count = pass_count + 1;
            $display("[PASS] Test %2d: %s", test_case_count, test_name);
        end
        else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %2d: %s", test_case_count, test_name);
            $display("  Expected: rd=%d rs1=%d rs2=%d imm=%h alu_op=%d reg_wr=%b mem_rd=%b mem_wr=%b branch=%b jump=%b alu_src=%b wb_sel=%b imm_type=%b valid=%b illegal=%b",
                     exp_rd, exp_rs1, exp_rs2, exp_imm, exp_alu_op,
                     exp_reg_wr, exp_mem_rd, exp_mem_wr, exp_branch,
                     exp_jump, exp_alu_src, exp_wb_sel, exp_imm_type,
                     exp_valid, exp_illegal);
            $display("  Actual:   rd=%d rs1=%d rs2=%d imm=%h alu_op=%d reg_wr=%b mem_rd=%b mem_wr=%b branch=%b jump=%b alu_src=%b wb_sel=%b imm_type=%b valid=%b illegal=%b",
                     rd, rs1, rs2, imm_value, alu_op,
                     reg_write_en, mem_read_en, mem_write_en, branch_en,
                     jump_en, alu_src, wb_sel, imm_type,
                     is_valid, is_illegal);
        end
    end
    endtask

    // ========================================================================
    // Main Test Loop
    // ========================================================================
    initial begin
        $display("\n=======================================================");
        $display("RISC-V Instruction Decoder Testbench");
        $display("Starting verification process...");
        $display("=======================================================\n");

        // --- R-TYPE TESTS (opcode=0x33) ---
        
        instruction = 32'h00C58533;
        check_outputs(5'd10, 5'd11, 5'd12, 32'h0, 4'd0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 3'b000, 3'b101, 1'b1, 1'b0, "R-type: ADD");

        instruction = 32'h407302b3;
        check_outputs(5'd5, 5'd6, 5'd7, 32'h0, 4'd1, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 3'b000, 3'b101, 1'b1, 1'b0, "R-type: SUB");

        instruction = 32'h0030f133;
        check_outputs(5'd2, 5'd1, 5'd3, 32'h0, 4'd2, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 3'b000, 3'b101, 1'b1, 1'b0, "R-type: AND");

        instruction = 32'h00a4e433;
        check_outputs(5'd8, 5'd9, 5'd10, 32'h0, 4'd3, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 3'b000, 3'b101, 1'b1, 1'b0, "R-type: OR");

        instruction = 32'h011847b3;
        check_outputs(5'd15, 5'd16, 5'd17, 32'h0, 4'd4, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 3'b000, 3'b101, 1'b1, 1'b0, "R-type: XOR");

        instruction = 32'h0062a233;
        check_outputs(5'd4, 5'd5, 5'd6, 32'h0, 4'd5, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 3'b000, 3'b101, 1'b1, 1'b0, "R-type: SLT");

        instruction = 32'h016a9a33;
        check_outputs(5'd20, 5'd21, 5'd22, 32'h0, 4'd6, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 3'b000, 3'b101, 1'b1, 1'b0, "R-type: SLL");

        instruction = 32'h003150b3;
        check_outputs(5'd1, 5'd2, 5'd3, 32'h0, 4'd7, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 3'b000, 3'b101, 1'b1, 1'b0, "R-type: SRL");

        instruction = 32'h40c5d533;
        check_outputs(5'd10, 5'd11, 5'd12, 32'h0, 4'd8, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 3'b000, 3'b101, 1'b1, 1'b0, "R-type: SRA");

        // --- I-TYPE ALU TESTS (opcode=0x13) ---

        instruction = 32'h06430293;
        check_outputs(5'd5, 5'd6, 5'd0, 32'd100, 4'd9, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 3'b000, 3'b000, 1'b1, 1'b0, "I-type: ADDI");

        instruction = 32'hf9c30293;
        check_outputs(5'd5, 5'd6, 5'd0, -32'd100, 4'd9, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 3'b000, 3'b000, 1'b1, 1'b0, "I-type: ADDI (negative)");

        instruction = 32'h00f17093;
        check_outputs(5'd1, 5'd2, 5'd0, 32'd15, 4'd2, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 3'b000, 3'b000, 1'b1, 1'b0, "I-type: ANDI");

        instruction = 32'h01f5e513;
        check_outputs(5'd10, 5'd11, 5'd0, 32'h1F, 4'd3, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 3'b000, 3'b000, 1'b1, 1'b0, "I-type: ORI");

        instruction = 32'h0aa24193;
        check_outputs(5'd3, 5'd4, 5'd0, 32'hAA, 4'd4, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 3'b000, 3'b000, 1'b1, 1'b0, "I-type: XORI");

        instruction = 32'h0324a413;
        check_outputs(5'd8, 5'd9, 5'd0, 32'd50, 4'd10, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 3'b000, 3'b000, 1'b1, 1'b0, "I-type: SLTI");

        instruction = 32'h00519113;
        check_outputs(5'd2, 5'd3, 5'd0, 32'd5, 4'd14, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 3'b000, 3'b000, 1'b1, 1'b0, "I-type: SLLI");

        instruction = 32'h40485793;
        check_outputs(5'd15, 5'd16, 5'd0, 32'd4, 4'd1, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 3'b000, 3'b000, 1'b1, 1'b0, "I-type: SRAI");

        // --- LOAD/STORE TESTS (opcode=0x03, 0x23) ---

        instruction = 32'h0045a503;
        check_outputs(5'd10, 5'd11, 5'd0, 32'd4, 4'd0, 1'b1, 1'b1, 1'b0, 1'b0, 1'b0, 1'b1, 3'b001, 3'b000, 1'b1, 1'b0, "Load: LW");

        instruction = 32'h00c6a423;
        check_outputs(5'd8, 5'd13, 5'd12, 32'd8, 4'd0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b1, 3'b000, 3'b001, 1'b1, 1'b0, "Store: SW");

        // --- BRANCH TESTS (opcode=0x63) ---

        instruction = 32'h06208263;
        check_outputs(5'd4, 5'd1, 5'd2, 32'd100, 4'd1, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 3'b000, 3'b010, 1'b1, 1'b0, "Branch: BEQ");

        // Test 21 - Corrected instruction encoding
        instruction = 32'hf2419ce3;
        check_outputs(5'd25, 5'd3, 5'd4, -32'd200, 4'd1, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 3'b000, 3'b010, 1'b1, 1'b0, "Branch: BNE");

        // --- JUMP TESTS (opcode=0x6F, 0x67) ---

        instruction = 32'h3e8000ef;
        check_outputs(5'd1, 5'd0, 5'd0, 32'd1000, 4'd0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 3'b010, 3'b100, 1'b1, 1'b0, "Jump: JAL");

        instruction = 32'h00410067;
        check_outputs(5'd0, 5'd2, 5'd0, 32'd4, 4'd0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b1, 1'b1, 3'b010, 3'b000, 1'b1, 1'b0, "Jump: JALR");

        // --- UPPER IMMEDIATE TESTS (opcode=0x37, 0x17) ---

        instruction = 32'h12345537;
        check_outputs(5'd10, 5'd0, 5'd0, 32'h12345000, 4'd0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 3'b011, 3'b011, 1'b1, 1'b0, "Upper: LUI");

        instruction = 32'habcde597;
        check_outputs(5'd11, 5'd0, 5'd0, 32'habcde000, 4'd0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 3'b000, 3'b011, 1'b1, 1'b0, "Upper: AUIPC");

        // --- ILLEGAL INSTRUCTION TESTS ---

        instruction = 32'h00000000;
        check_outputs(5'd0, 5'd0, 5'd0, 32'd0, 4'd0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 3'b000, 3'b101, 1'b0, 1'b1, "Illegal: All zeros");

        instruction = 32'hffffffff;
        check_outputs(5'd31, 5'd31, 5'd31, 32'd0, 4'd0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 3'b000, 3'b101, 1'b0, 1'b1, "Illegal: All ones");

        // --- ADDITIONAL TESTS FOR COMPLETE COVERAGE (30+ cases) ---

        instruction = 32'h003130b3;
        check_outputs(5'd1, 5'd2, 5'd3, 32'h0, 4'd3, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 3'b000, 3'b101, 1'b1, 1'b0, "R-type: SLTU");

        // Test 29 - Corrected instruction encoding
        instruction = 32'h0020ea63;
        check_outputs(5'd20, 5'd1, 5'd2, 32'd20, 4'd1, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 3'b000, 3'b010, 1'b1, 1'b0, "Branch: BLTU");

        // Test 30 - Corrected instruction encoding
        instruction = 32'hfc20fce3;
        check_outputs(5'd25, 5'd1, 5'd2, -32'd40, 4'd1, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 3'b000, 3'b010, 1'b1, 1'b0, "Branch: BGEU");

        instruction = 32'h00111223;
        check_outputs(5'd4, 5'd2, 5'd1, 32'd4, 4'd0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b1, 3'b000, 3'b001, 1'b1, 1'b0, "Store: SH");

        instruction = 32'h00110123;
        check_outputs(5'd2, 5'd2, 5'd1, 32'd2, 4'd0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b1, 3'b000, 3'b001, 1'b1, 1'b0, "Store: SB");

        instruction = 32'h00014083;
        check_outputs(5'd1, 5'd2, 5'd0, 32'd0, 4'd0, 1'b1, 1'b1, 1'b0, 1'b0, 1'b0, 1'b1, 3'b001, 3'b000, 1'b1, 1'b0, "Load: LBU");

        instruction = 32'h00215083;
        check_outputs(5'd1, 5'd2, 5'd0, 32'd2, 4'd0, 1'b1, 1'b1, 1'b0, 1'b0, 1'b0, 1'b1, 3'b001, 3'b000, 1'b1, 1'b0, "Load: LHU");

        instruction = 32'h00111083;
        check_outputs(5'd1, 5'd2, 5'd0, 32'd1, 4'd0, 1'b1, 1'b1, 1'b0, 1'b0, 1'b0, 1'b1, 3'b001, 3'b000, 1'b1, 1'b0, "Load: LH");

        // Final Summary
        $display("\n=======================================================");
        $display("VERIFICATION SUMMARY");
        $display("=======================================================");
        $display("Total Tests: %d", test_case_count);
        $display("Passed:      %d", pass_count);
        $display("Failed:      %d", fail_count);
        $display("=======================================================\n");

        if (fail_count == 0)
            $display("RESULT: ALL TESTS PASSED!\n");
        else
            $display("RESULT: VERIFICATION FAILED!\n");

        $finish;
    end

    // Waveform generation
    initial begin
        $dumpfile("simulation/waveforms/tb_instruction_decoder.vcd");
        $dumpvars(0, tb_instruction_decoder);
    end

endmodule
