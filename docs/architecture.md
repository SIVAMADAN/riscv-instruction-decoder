# Architecture Documentation

## Design Philosophy

The RISC-V instruction decoder follows a modular design approach where each sub-module handles a specific responsibility. This design promotes:

1. **Testability** - Each module can be tested independently
2. **Maintainability** - Changes to one module don't affect others
3. **Reusability** - Modules can be used in other RISC-V projects
4. **Readability** - Clear separation of concerns

## Module Interaction Flow

```
                    Input: instruction[31:0]
                          │
                          ▼
           ┌────────────────────────────────┐
           │ instruction_field_extractor    │
           │  - Slices instruction into    │
           │    named fields                 │
           └────────────────────────────────┘
                 │ opcode    │
                 ▼           ▼
    ┌──────────────────┐ ┌──────────────────┐
    │   opcode_decoder │ │ immediate_       │
    │   - Instruction  │ │   generator      │
    │     type         │ │   - Sign extends │
    │   - Valid/Illegal│ │     immediates   │
    └─────────┬────────┘ └────────┬─────────┘
              │                   │
              ▼                   │
    ┌────────────────────────────────┐
    │        main_control          │
    │  - Generates main control      │
    │    signals                     │
    │  - Selects ALU operation       │
    └────────────────────────────────┘
              │
              ▼
    ┌──────────────────┐
    │    alu_control   │
    │  - Fine-grained │
    │    ALU operation │
    │    code          │
    └──────────────────┘
```

## Signal Propagation

### Stage 1: Field Extraction
All fields are extracted in parallel using continuous assignments. This is combinational logic with zero delay (propagation through wires).

### Stage 2: Opcode Decode
The opcode is decoded to determine:
- Instruction format (R, I, S, B, U, J)
- Whether the instruction is valid
- Whether the instruction is illegal

### Stage 3: Immediate Generation
Based on the instruction type and immediate format:
- Selects correct bit positions from instruction word
- Performs sign extension to 32 bits
- Outputs in parallel with other signals

### Stage 4: Control Signal Generation
Combined with field extraction results:
- R-type instructions: Uses funct3/funct7 for ALU control
- I-type arithmetic: Uses funct3 for ALU operation
- Loads: mem_read_en=1, wb_sel=Mem
- Stores: mem_write_en=1
- Branches: branch_en=1 with PC-relative offset
- Jumps: jump_en=1 with PC-relative offset

## Timing Considerations

All modules are purely combinational. In a single-cycle processor:
- Total combinational delay = sum of all module delays
- Critical path: instruction input → immediate → branch condition → mux selection
- Register writes occur on clock edge after all combinational logic settles

## Illegal Instruction Handling

An instruction is considered illegal if:
1. Opcode is not in the supported set
2. Reserved funct3/funct7 combinations are encountered
3. Combination of fields is invalid

For illegal instructions:
- `is_illegal` = 1
- `is_valid` = 0
- All control outputs go to safe defaults (NOP-like behavior)
- Processor can trap to exception handler
