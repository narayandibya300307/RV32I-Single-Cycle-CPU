# 4. Control Unit

## 1. Overview

The Control Unit is responsible for decoding instructions and generating control signals that coordinate the CPU datapath.

It examines three instruction fields:

- `opcode` – identifies the instruction category.
- `funct3` – identifies the specific operation.
- `funct7` – distinguishes certain operations such as ADD/SUB and SRL/SRA.

The Control Unit is implemented using combinational logic.

## 2. Inputs

| Input | Width | Description |
|---|---:|---|
| `opcode` | 7 bits | Instruction category |
| `funct3` | 3 bits | Operation selection |
| `funct7` | 7 bits | Additional operation decoding |

## 3. Outputs

| Signal | Description |
|---|---|
| `reg_write` | Enables register-file write |
| `mem_read` | Enables data-memory read |
| `mem_write` | Enables data-memory write |
| `branch` | Identifies a branch instruction |
| `alu_src` | Selects the ALU's second operand |
| `mem_to_reg` | Selects memory data for register writeback |
| `alu_op` | Selects the high-level ALU operation category |
| `illegal_instruction` | Indicates an invalid or unsupported instruction encoding |

## 4. ALU Operation Selection

The `alu_op` signal is a two-bit control output.

| `alu_op` | Meaning |
|---|---|
| `00` | Addition, typically for load/store address calculation |
| `01` | Branch comparison |
| `10` | Arithmetic and logical instruction decoding |

The ALU Control module uses this signal along with instruction fields to generate the specific ALU operation.

## 5. Instruction Decoding

The Control Unit supports the following instruction categories:

### R-type

Opcode: `0110011`

Supported operations include ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT and SLTU.

Control signals:
- `reg_write = 1`
- `alu_op = 10`
- `alu_src = 0`

Both ALU operands come from the register file.

### I-type Arithmetic

Opcode: `0010011`

Supported operations include ADDI, ANDI, ORI, XORI, SLTI, SLTIU, SLLI, SRLI and SRAI.

Control signals:
- `reg_write = 1`
- `alu_src = 1`
- `alu_op = 10`

The second ALU operand comes from the immediate generator.

### Load

Opcode: `0000011`

Supported instructions: LB, LH, LW, LBU and LHU.

Control signals:
- `reg_write = 1`
- `mem_read = 1`
- `alu_src = 1`
- `mem_to_reg = 1`

The ALU calculates the memory address. The loaded data is written into the destination register.

### Store

Opcode: `0100011`

Supported instructions: SB, SH and SW.

Control signals:
- `mem_write = 1`
- `alu_src = 1`

The ALU calculates the memory address, and the register file supplies the data to store.

### U-type

Supported instructions:
- LUI – opcode `0110111`
- AUIPC – opcode `0010111`

Control signals:
- `reg_write = 1`
- `alu_src = 1`

The top-level CPU handles the special ALU operand selection for LUI and AUIPC.

### JAL

Opcode: `1101111`

Control signals:
- `reg_write = 1`
- `alu_src = 1`

The CPU calculates the jump target and writes `PC + 4` into the destination register.

### JALR

Opcode: `1100111`

The instruction is accepted only when `funct3 = 000`.

Control signals:
- `reg_write = 1`
- `alu_src = 1`

The CPU calculates the JALR target and writes `PC + 4` into the destination register.

### Conditional Branches

Opcode: `1100011`

Supported instructions:
- BEQ
- BNE
- BLT
- BGE
- BLTU
- BGEU

Control signals:
- `branch = 1`
- `alu_op = 01`

The ALU performs the comparison. The top-level CPU determines whether the branch is taken.

## 6. Default Control Signals

At the beginning of the combinational `always @(*)` block, all control outputs are assigned safe default values.

Register writes, memory reads, memory writes and branch control are disabled by default.

This ensures that every execution path has defined output values and helps prevent unintended latch inference.

## 7. Illegal Instruction Detection

The internal signal `encoding_valid` indicates whether an instruction encoding is supported.

The output is assigned as:

```verilog
illegal_instruction = !encoding_valid;
```

When an encoding is invalid, the Control Unit disables all side-effect control signals:

- `reg_write`
- `mem_read`
- `mem_write`
- `branch`

It also resets the ALU selection controls to their safe defaults.

This prevents unsupported instructions from causing unintended register or memory modifications.

**Note:** This implementation detects illegal instruction encodings but does not implement architectural machine-mode exception or trap handling.

## 8. Unsupported Instructions

The current implementation does not support every instruction in the complete RV32I specification.

Examples not currently implemented:
- FENCE
- ECALL
- EBREAK
- CSR instructions

These remain outside the current project scope.

## 9. RTL Design Approach

The Control Unit uses:

- Combinational logic with `always @(*)`.
- Nested `case` statements for instruction decoding.
- Default assignments for safe control behavior.
- An internal `encoding_valid` signal for instruction validation.

The module does not contain clocked state.

## 10. Summary

The Control Unit translates instruction fields into control signals that coordinate the register file, ALU, memory and program flow.

It works together with the ALU Control module and the top-level CPU to execute supported RV32I instructions.
