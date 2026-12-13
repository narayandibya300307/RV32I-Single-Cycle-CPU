# 6. Immediate Generator

## 1. Purpose

The Immediate Generator extracts constant values encoded inside a 32-bit RISC-V instruction and converts them into 32-bit values for use by the CPU datapath.

An immediate is a constant operand stored directly in an instruction rather than read from a register.

For example:

```asm
addi x1, x2, 10
```

The value `10` is the immediate operand.

## 2. Module Interface

```verilog
module immediate_generator (
    input  wire [31:0] instruction,
    output reg  [31:0] immediate
);
```

| Signal | Width | Description |
|---|---:|---|
| `instruction` | 32 bits | Complete RISC-V instruction |
| `immediate` | 32 bits | Extracted immediate value |

The module uses combinational logic. Its output changes whenever the instruction changes.

## 3. Immediate Formats

RV32I uses five immediate formats: I, S, B, U and J.

### 3.1 I-type

Used by:
- Arithmetic immediate instructions: ADDI, SLTI, SLTIU, XORI, ORI, ANDI, SLLI, SRLI and SRAI.
- Load instructions.
- JALR.

The immediate is extracted from instruction bits `[31:20]` and sign-extended.

```verilog
immediate = {{20{instruction[31]}},
             instruction[31:20]};
```

The 12-bit immediate becomes a 32-bit signed value by repeating its sign bit 20 times.

### 3.2 S-type

Used by store instructions: SB, SH and SW.

The immediate is split between two instruction fields.

```verilog
immediate = {{20{instruction[31]}},
             instruction[31:25],
             instruction[11:7]};
```

The two fields are joined to reconstruct the 12-bit signed immediate, which is then sign-extended to 32 bits.

### 3.3 B-type

Used by conditional branch instructions:
- BEQ
- BNE
- BLT
- BGE
- BLTU
- BGEU

The immediate bits are scattered across the instruction and must be rearranged.

```verilog
immediate = {{19{instruction[31]}},
             instruction[31],
             instruction[7],
             instruction[30:25],
             instruction[11:8],
             1'b0};
```

Bit mapping:

| Immediate bit(s) | Instruction bit(s) |
|---|---|
| imm[12] | instruction[31] |
| imm[11] | instruction[7] |
| imm[10:5] | instruction[30:25] |
| imm[4:1] | instruction[11:8] |
| imm[0] | 0 |

The result is a 13-bit signed offset represented as a 32-bit value. The lowest bit is zero, so branch offsets are multiples of two bytes.

### 3.4 U-type

Used by:
- LUI
- AUIPC

```verilog
immediate = {instruction[31:12], 12'b0};
```

The upper 20 instruction bits are placed in bits `[31:12]`. The lower 12 bits are zero.

Unlike I, S, B and J formats, this immediate is not sign-extended from a 12-bit value.

### 3.5 J-type

Used by JAL.

```verilog
immediate = {{11{instruction[31]}},
             instruction[31],
             instruction[19:12],
             instruction[20],
             instruction[30:21],
             1'b0};
```

Bit mapping:

| Immediate bit(s) | Instruction bit(s) |
|---|---|
| imm[20] | instruction[31] |
| imm[19:12] | instruction[19:12] |
| imm[11] | instruction[20] |
| imm[10:1] | instruction[30:21] |
| imm[0] | 0 |

The reconstructed 21-bit signed offset is sign-extended to 32 bits. The lowest bit is always zero.

## 4. Sign Extension

Sign extension preserves the numerical value of a signed two's-complement number when increasing its width.

For example, a 12-bit value of all ones:

```text
111111111111
```

represents -1.

After sign extension to 32 bits:

```text
11111111111111111111111111111111
```

This remains -1.

In Verilog, the replication expression:

```verilog
{{20{instruction[31]}}, instruction[31:20]}
```

repeats the sign bit 20 times before appending the original 12-bit immediate.

## 5. Opcode-Based Selection

The module identifies the immediate format using:

```verilog
case (instruction[6:0])
```

The opcode determines which immediate reconstruction is required.

| Opcode | Instruction category | Immediate format |
|---|---|---|
| `0010011` | OP-IMM | I |
| `0000011` | LOAD | I |
| `1100111` | JALR | I |
| `0100011` | STORE | S |
| `1100011` | BRANCH | B |
| `0110111` | LUI | U |
| `0010111` | AUIPC | U |
| `1101111` | JAL | J |

Unsupported opcodes produce zero:

```verilog
default:
    immediate = 32'd0;
```

The Control Unit separately determines whether an instruction encoding is legal. The Immediate Generator only constructs the immediate.

## 6. Role in the CPU Datapath

The Immediate Generator receives the instruction from the instruction memory.

Its output is connected to the CPU datapath, where it can be selected as the ALU's second operand.

For example:

```asm
addi x1, x2, 10
```

The datapath performs:

1. Fetch the instruction.
2. Extract the immediate value 10.
3. Read register x2.
4. Select the immediate as ALU operand B.
5. Add the two values.
6. Write the result into x1 at the clock edge.

For branches and jumps, the immediate is added to the program counter to calculate the target address. JALR instead adds its I-type immediate to the value in rs1.

## 7. Important Design Notes

- The Immediate Generator is combinational logic; it does not need a clock.
- I-type and S-type immediates are 12 bits before sign extension.
- B-type immediates are 13-bit signed offsets.
- J-type immediates are 21-bit signed offsets.
- B-type and J-type immediate bit fields must be rearranged.
- B-type and J-type offsets have an implicit zero in bit 0.
- U-type immediates place 20 instruction bits in the upper portion of the result.
- The Immediate Generator does not validate instruction legality.

## 8. Verification Checklist

- [ ] I-type immediate extraction and sign extension.
- [ ] S-type immediate reconstruction.
- [ ] B-type immediate bit rearrangement.
- [ ] U-type immediate construction.
- [ ] J-type immediate bit rearrangement.
- [ ] Default output for unsupported opcodes.
- [ ] Correct connection to the CPU datapath.
