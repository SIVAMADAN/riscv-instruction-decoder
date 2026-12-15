# RISC-V RV32I Instruction Decoder — Synthesis Results

This document records the synthesis results for the RISC-V RV32I instruction decoder using **Yosys 0.66**. The decoder is a purely combinational RTL design that decodes the 32-bit instruction word into control signals for a single-cycle processor datapath.

---

## 1. Overview

| Item | Value |
|------|-------|
| **Top module** | `instruction_decoder` |
| **ISA** | RV32I base integer |
| **Design style** | Purely combinational, no sequential elements |
| **Synthesis tool** | Yosys 0.66 |
| **Synthesis script** | `synthesis/yosys_script.ys` |
| **Status** | Synthesis completed successfully; `check` reported 0 problems; no inferred latches; ABC generic logic mapping completed |

---

## 2. Synthesis Tool

- **Yosys 0.66** (open-source RTL synthesis)
- Generic technology-independent synthesis (`synth` command)
- ABC used for technology mapping to generic cell library

---

## 3. Running Synthesis

From the project root:

```bash
# Ensure Yosys is installed (Ubuntu/Debian)
sudo apt-get install yosys

# Run synthesis using the provided script
yosys -s synthesis/yosys_script.ys
```

The script reads all RTL sources, sets the top module, runs `synth`, performs design checks, emits statistics, and writes three netlist formats to `synthesis/reports/`.

---

## 4. Synthesized Module Hierarchy

The following five modules appear in the synthesized hierarchy under `instruction_decoder`:

| # | Module | Role |
|---|--------|------|
| 1 | `instruction_decoder` | Top-level; wires sub-module outputs to top-level ports |
| 2 | `instruction_field_extractor` | Bit-field slicing (opcode, funct3, funct7, rd, rs1, rs2, immediates) |
| 3 | `opcode_decoder` | Opcode and instruction-type classification; produces `alu_op` and `imm_type` |
| 4 | `immediate_generator` | Sign/zero-extension and formatting for I/S/B/U/J immediates |
| 5 | `main_control` | Generates `reg_write_en`, `mem_read_en`, `mem_write_en`, `branch_en`, `jump_en`, `alu_src`, `wb_sel`, `is_valid`, `is_illegal` |

**Note:** `alu_control` is **not present** in the synthesized hierarchy. It was read by Yosys but removed because it is not instantiated in the current top-level design — the top module does not connect it. The ALU operation select (`alu_op[3:0]`) is produced directly by `opcode_decoder` and passed through `instruction_decoder`.

**Why `instruction_field_extractor` shows 0 cells:**  
This module performs only direct bit selections and concatenations (wire-level renaming). Yosys optimizes these away during synthesis, leaving zero generic logic cells.

---

## 5. Synthesis Statistics (Generic Logic-Mapped Cells)

| Module | Cells |
|--------|------:|
| `main_control` | 93 |
| `immediate_generator` | 91 |
| `opcode_decoder` | 24 |
| `instruction_decoder` | 24 |
| `instruction_field_extractor` | 0 |
| **Total** | **232** |

**Important:** The total of **232** represents **generic technology-mapped cells** produced by ABC (AND, OR, NAND, NOR, MUX, NOT, XOR, ANDNOT, ORNOT). This is **not** a physical standard-cell count, gate-equivalent count, transistor count, or area estimate. No technology library was used; no placement, routing, STA, or PPA analysis was performed.

---

## 6. Generic Cell Distribution

| Cell Type | Count |
|-----------|------:|
| NAND | 92 |
| AND | 61 |
| ANDNOT | 21 |
| NOR | 21 |
| OR | 17 |
| ORNOT | 11 |
| NOT | 7 |
| MUX | 1 |
| XOR | 1 |

---

## 7. Generated Netlist Files

All files are written to `synthesis/reports/` relative to the project root.

| File | Size | Format / Purpose |
|------|------|------------------|
| `instruction_decoder_synth.v` | 16 KB | Synthesized Verilog netlist (generic cells) |
| `instruction_decoder.blif` | 26 KB | BLIF format for ASIC/FPGA tool flows |
| `instruction_decoder.json` | 148 KB | JSON netlist for downstream tools / analysis |

---

## 8. Synthesis Validation

- ✅ **Yosys `check`**: 0 problems reported
- ✅ **No inferred latches**: All `always @(*)` blocks have complete assignments
- ✅ **ABC mapping** completed without errors

No separate statistics file is generated; the key metrics are printed to stdout by `stat -top` and `print_stats` during the script run.

---

## 9. Limitations

- **No physical implementation**: Results are technology-independent; no standard-cell library, no PPA, no timing closure, no STA.
- **No critical-path or gate-depth measurements**: The design is small and purely combinational; path analysis requires a technology library and STA flow.
- **Incomplete hierarchy**: `alu_control` is excluded (see §4). Six RTL source files exist, but only five modules are instantiated.
- **Combinational-only**: The decoder has no registers, clocks, or reset logic.

---

## 10. Future Processor Datapath Integration

*Planned, not yet implemented.*

The decoder outputs are designed to connect directly to a single-cycle RV32I datapath:

| Decoder Output | Datapath Destination |
|----------------|---------------------|
| `rd`, `reg_write_en` | Register file write port |
| `rs1`, `rs2` | Register file read ports |
| `alu_op`, `alu_src`, `imm_value` | ALU operation select, operand mux, immediate operand |
| `mem_read_en`, `mem_write_en` | Data memory interface |
| `branch_en`, `jump_en` | PC update / branch resolution unit |
| `wb_sel` | Write-back mux select (ALU result / memory / PC+4 / immediate) |
| `is_valid`, `is_illegal` | Exception / trap interface |

Integration with register file, ALU, memory, and PC logic is **future work** and will be documented separately when completed.