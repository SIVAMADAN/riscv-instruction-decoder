# RISC-V RV32I Instruction Decoder

A Synthesizable RV32I Instruction Decoder implemented using Verilog HDL, with functional simulation verification and Yosys synthesis validation.

## Project Overview

This project implements a modular instruction decoder for the RISC-V RV32I base integer instruction set architecture.

The decoder extracts instruction fields, identifies instruction opcodes, generates immediate values, and produces the corresponding control signals required for instruction decoding.

The design follows a modular architecture to improve readability, maintainability, and verification.

## Architecture

The top-level module is `instruction_decoder`, which integrates four submodules:

1. **main_control** – Generates the main control signals.
2. **immediate_generator** – Generates immediate values from instruction formats.
3. **opcode_decoder** – Decodes instruction opcodes.
4. **instruction_field_extractor** – Extracts relevant fields from the 32-bit instruction.

## Key Features

- Synthesizable Verilog RTL design.
- RV32I instruction decoding.
- Modular architecture with four submodules.
- Functional simulation using a Verilog testbench.
- GTKWave waveform analysis.
- Yosys synthesis verification.
- Automated design checks using Yosys CHECK.

## Verification Results

| Verification | Result |
|---|---|
| Simulation tests passed | 35 |
| Simulation tests failed | 0 |
| Yosys synthesis | Successful |
| Yosys CHECK | 0 problems reported |
| GTKWave waveform | Generated |

## Project Directory Structure

```text
riscv-instruction-decoder/
│
├── docs/
├── rtl/
├── synthesis/
│   └── reports/
├── testbench/
│
├── README.md
├── LICENSE
└── .gitignore
```

## Tools and Technologies

- Verilog HDL
- Icarus Verilog (simulation)
- GTKWave (waveform analysis)
- Yosys (logic synthesis)
- GitHub (version control and project hosting)

## Project Objectives

- Develop a modular and synthesizable RV32I instruction decoder.
- Verify the functionality through simulation.
- Analyze signal behavior using waveform visualization.
- Validate the RTL design through synthesis and structural checks.

## Author

**SIVAMADAN**

GitHub: https://github.com/SIVAMADAN

---

*This project was developed as part of my digital design and VLSI learning journey.*
