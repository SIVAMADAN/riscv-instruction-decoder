# RISC-V Instruction Formats Reference

## Overview

RV32I uses six fixed-length instruction formats. All instructions are exactly 32 bits.

## Format Details

### R-type: Register-Register Operations

```
31      30      25 24     20 19     15 14 12 11      7 6       0
┌───────┬───────┬─────┬───────┬─────┬───────┬─────────┐
│ funct7│  rs2  │ rs1 │funct3 │ rd  │opcode │         │
└───────┴───────┴─────┴───────┴─────┴───────┴─────────┘
            │       │       │
            └───R-type uses rs1 and rs2 as operands
```

**Fields:**
- `opcode[6:0]` = 0110011 (0x33)
- `rd[4:0]` = destination register
- `rs1[4:0]` = source register 1
- `rs2[4:0]` = source register 2
- `funct3[2:0]` = primary function code
- `funct7[6:0]` = secondary function code

**Supported Instructions:** ADD, SUB, AND, OR, XOR, SLT, SLL, SRL, SRA

---

### I-type: Immediate, Load, JALR

```
31    30    29         20 19     15 14 12 11      7 6       0
┌─────┬─────────────────┬───────┬─────┬───────┬─────────┐
│         imm[11:0]        │ rs1   │f3  │  rd   │ opcode │
└────────────────────────────┴───────┴─────┴───────┴─────────┘
           │                        │
           └───I-type uses signed imm12 and one register
```

**Fields:**
- `opcode[6:0]` varies by instruction class
- `rd[4:0]` = destination register (except stores)
- `rs1[4:0]` = source register
- `imm[11:0]` = 12-bit signed immediate (sign extended to 32 bits)
- `funct3[2:0]` = primary function code

**Supported Instructions:**
- Arithmetic: ADDI, ANDI, ORI, XORI, SLTI, SLLI, SRLI, SRAI
- Load: LW, LH, LBU, LHU
- Jump/Link: JALR

---

### S-type: Store Operations

```
31    30    29         20 19     15 14 12 11      7 6       0
┌─────┬─────────────────┬───────┬─────┬───────┬─────────┐
│         imm[11:5]        │ rs2   │ rs1  │f3  │ imm[4:0]│
└────────────────────────────┴───────┴───────┴─────┴─────────┘
           │                        │
           └───S-type stores memory data from rs2 to address (rs1 + imm)
```

**Fields:**
- `imm[11:5]` = upper 7 bits of 12-bit immediate
- `rs2[4:0]` = source register (data to store)
- `rs1[4:0]` = base address register
- `funct3[2:0]` = memory access type (SB=000, SH=001, SW=010)
- `imm[4:0]` = lower 5 bits of 12-bit immediate

**Supported Instructions:** SW, SB, SH

---

### B-type: Branch Operations

```
31         30    25    19         12 11     8 7     0
┌──────────┬───────┬───────────┬──────┬───────┬───────┐
│  imm[12] │  imm[10:5]      │ funct3 │ imm[4:1│ imm[0]│
└──────────┴───────┴───────────┴──────┴───────┴───────┘
                    │                   │
                    └───B-type branches to PC + imm[12:0], where imm[0] = 0
```

**Important:** Immediate bit 0 is always 0 (branches to even addresses)

**Fields:**
- `imm[12]` = bit 12 of immediate
- `rs1[4:0]` = base register
- `rs2[4:0]` = compare register
- `funct3[2:0]` = branch condition
- `imm[11:8]` = bits 11:8 of immediate
- `imm[7]` = bit 7 of immediate
- `imm[4:1]` = bits 4:1 of immediate

**Supported Instructions:** BEQ, BNE, BLT, BGE, BLTU, BGEU

---

### U-type: Upper Immediate

```
31                   12 11      7 6       0
┌────────────────────┬─────────┬───────────┐
│      imm[31:12]     │ rd      │  opcode   │
└────────────────────┴─────────┴───────────┘
           │
           └───U-type loads 20-bit immediate into upper bits of rd
```

**Fields:**
- `imm[31:12]` = 20-bit unsigned immediate (shifted left 12 bits, zero-filled)
- `rd[4:0]` = destination register
- `opcode[6:0]` = 0110111 (LUI) or 0010111 (AUIPC)

**Supported Instructions:** LUI, AUIPC

---

### J-type: Jump and Link

```
31                   12 11      7 6       0
┌────────────────────┬─────────┬───────────┐
│    imm[20|10:1|11|12]  │ rd      │  opcode   │
└────────────────────┴─────────┴───────────┘
                    │
                    └───J-type jumps to PC + imm[20:0], where imm[0] = 0
```

**Important:** Immediate bit 0 is always 0 (jumps to even addresses)

**Supported Instructions:** JAL, JALR (JALR uses I-type format)

---

## Immediate Value Construction

For each format, the immediate value is constructed differently:

| Format | Bits in Instruction | Sign Extension | Notes |
|--------|---------------------|----------------|-------|
| I-type | [31:20] | Replicate bit 31 × 20 | Signed 12-bit |
| S-type | [31:25] & [11:7] | Replicate bit 31 × 20 | Signed 12-bit |
| B-type | [31,30,19:12,11,8,7] | Replicate bit 31 × 19, add 0 | Signed, ×2 |
| U-type | [31:12] | Zero fill × 12 | Unsigned |
| J-type | [31,19:12,20,30:21] | Replicate bit 31 × 11, add 0 | Signed, ×2 |
