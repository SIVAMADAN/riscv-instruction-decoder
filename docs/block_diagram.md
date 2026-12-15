# Block Diagram

Since we cannot generate PNG images directly in this environment, here is a text-based ASCII representation of the architecture:

```
+------------------------------------------------------------------+
|                    instruction_decoder (TOP)                   |
|                    (32-bit in, 14+ control signals out)          |
+------------------------------------------------------------------+
                                 │
       +--------------------------+--------------------------+
       │                          │                          │
       ▼                          ▼                          ▼
+------------------+   +------------------+   +------------------+
| field_extractor  |   | opcode_decoder   |   | immediate_gen    |
| (Bit slicing)    |   | (Control)        |   | (Sign extension)|
+--------+---------+   +--------+---------+   +--------+---------+
         │                      │                         │
         │                      │                         │
         └──────────────────────┼─────────────────────────┘
                                │
                                ▼
                   +------------------------+
                   |     main_control       |
                   | (Generate control      |
                   |  signals)              |
                   +-----------+------------+
                               │
                               ▼
                   +------------------------+
                   |     alu_control        |
                   | (ALU operation code)   |
                   +------------------------+
                               │
                               ▼
                  (Control signals to datapath)
```

## Module Descriptions

### instruction_field_extractor
- **Purpose:** Extract bit fields from 32-bit instruction
- **Complexity:** Simplest module - just wire concatenations
- **Inputs:** instruction[31:0]
- **Outputs:** opcode, rd, rs1, rs2, funct3, funct7

### opcode_decoder
- **Purpose:** Decode opcode to determine instruction type
- **Complexity:** Medium - uses case statements
- **Inputs:** opcode[6:0]
- **Outputs:** instr_type, is_valid, is_illegal

### immediate_generator
- **Purpose:** Generate sign-extended immediate values
- **Complexity:** Medium - different logic for each format
- **Inputs:** instruction, imm_type
- **Outputs:** imm_value[31:0]

### main_control
- **Purpose:** Generate main control signals
- **Complexity:** High - large case statements
- **Inputs:** opcode, funct3, funct7, instr_type, is_illegal
- **Outputs:** reg_write_en, mem_read_en, mem_write_en, branch_en, jump_en, alu_src, wb_sel

### alu_control
- **Purpose:** Generate ALU operation code
- **Complexity:** Medium - determines specific ALU function
- **Inputs:** opcode, funct3, funct7, instr_type
- **Outputs:** alu_op[3:0]

## Visualization Note

To create a proper block diagram image, use a diagramming tool like:
- draw.io / diagrams.net
- Lucidchart
- Microsoft Visio
- yEd Graph Editor

The file block_diagram.png would show the same architecture as above but as a proper visual diagram with:
- Rectangular blocks for each module
- Arrows showing data flow direction
- Signal labels on connections
