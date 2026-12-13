# Instruction Execution Flow

## 1. Overview

The CPU is a single-cycle processor. Each instruction's combinational operations are evaluated during one clock cycle, and its state changes are committed at the rising clock edge.

The main execution flow is:

1. Instruction fetch
2. Instruction decode
3. Register read
4. Immediate generation
5. ALU execution
6. Data memory access, when required
7. Register write-back, when required
8. Program Counter update

These are logical stages, not separate pipeline stages.

## 2. Instruction Fetch

The Program Counter (`pc`) provides the address of the current instruction.

The instruction memory uses this address to produce the 32-bit instruction. In the external instruction memory, `pc[9:2]` selects a 32-bit word.

Instruction memory is combinational: the instruction output changes when the PC address changes.

## 3. Instruction Decode

The CPU extracts important fields directly from the instruction:

| Field | Instruction bits | Purpose |
|---|---|---|
| opcode | `[6:0]` | Identifies the instruction class |
| rd | `[11:7]` | Destination register |
| funct3 | `[14:12]` | Selects an operation or condition |
| rs1 | `[19:15]` | First source register |
| rs2 | `[24:20]` | Second source register |
| funct7 | `[31:25]` | Further distinguishes some operations |

The Control Unit examines opcode, funct3, and funct7 to generate control signals and identify invalid encodings.

## 4. Register Read

The Register File reads the source registers selected by `rs1` and `rs2`.

The CPU exposes these values as `operand1` and `operand2`.

The register file has two combinational read ports and one clocked write port. Register x0 always reads as zero, and writes to x0 are ignored.

## 5. Immediate Generation

The Immediate Generator extracts and rearranges immediate fields according to the instruction format.

It supports I, S, B, U, and J immediate formats.

Immediate values are sign-extended where required. The resulting 32-bit value is used by arithmetic instructions, loads, stores, branches, and jumps.

## 6. ALU Operand Selection

The CPU selects the ALU operands using multiplexers.

The second operand is selected by:

`alu_operand_b = alu_src ? immediate : operand2`

When `alu_src` is 1, the ALU receives the immediate. Otherwise, it receives the second register value.

The first operand has special handling for LUI and AUIPC:

- LUI selects zero.
- AUIPC selects the current PC.
- Other instructions select `operand1`.

This allows the ALU to calculate the values required by these instruction types.

## 7. ALU Execution

The ALU performs arithmetic, logical, shift, and comparison operations.

The ALU Control Unit translates the main control signal and instruction function fields into a specific ALU operation.

The ALU produces a 32-bit result and a `zero` signal. The zero signal is true when the ALU result equals zero.

The result may be:
- A value to write into a register
- An effective data-memory address
- An input to branch-condition evaluation
- A calculation used by AUIPC or another arithmetic instruction

## 8. Branch Condition Evaluation

The CPU supports six conditional branch conditions:

| Instruction | funct3 | Condition |
|---|---|---|
| BEQ | `000` | ALU result is zero |
| BNE | `001` | ALU result is nonzero |
| BLT | `100` | Signed less-than |
| BGE | `101` | Signed greater-than or equal |
| BLTU | `110` | Unsigned less-than |
| BGEU | `111` | Unsigned greater-than or equal |

For BEQ and BNE, the ALU subtracts the two source operands. For relational branches, the ALU performs signed or unsigned less-than comparison. The CPU uses the ALU zero output to determine whether the comparison succeeded.

The `branch` control signal must also be asserted for `branch_taken` to become true.

## 9. Branch and Jump Targets

The branch and JAL target is calculated as:

`branch_target = pc + immediate`

The JALR target is calculated as:

`jalr_target = (operand1 + immediate) & 32'hFFFFFFFE`

The bitwise AND clears bit 0 of the JALR target.

## 10. Next-PC Selection

The CPU selects the next PC using priority-based combinational logic:

1. If the instruction is illegal or the data access is misaligned, hold the current PC.
2. Otherwise, if the instruction is JALR, select `jalr_target`.
3. Otherwise, if the instruction is JAL or a branch is taken, select `branch_target`.
4. Otherwise, select `pc + 4`.

In equation form:

- Illegal or misaligned: `next_pc = pc`
- JALR: `next_pc = jalr_target`
- JAL or taken branch: `next_pc = branch_target`
- Normal execution: `next_pc = pc + 4`

## 11. Memory Access and Write-Back

For load instructions, data memory supplies the value selected by the write-back multiplexer.

For store instructions, the CPU sends `operand2` to data memory as the store data.

The write-back selection is:

1. For JAL or JALR, select `pc + 4` as the return address.
2. Otherwise, if `mem_to_reg` is asserted, select memory read data.
3. Otherwise, select the ALU result.

Register writing is disabled for illegal instructions and misaligned accesses.

Memory reads and writes are also disabled for these conditions.

## 12. Clock Edge and State Updates

The Program Counter updates on the rising clock edge:

- If reset is asserted, PC becomes zero.
- Otherwise, PC captures `next_pc`.

The Register File writes its selected destination register on the rising edge when register writing is enabled.

Data memory performs stores on the rising edge when memory writing is enabled.

The combinational datapath calculates the values before the edge. The edge commits the state changes.

## 13. Simplified Fault Behavior

The current design detects illegal instruction encodings and misaligned halfword or word data accesses.

For either condition:
- The PC holds its current value.
- Register writes are suppressed.
- Data-memory reads and writes are suppressed.

This behavior is a simplified protection mechanism. It does not implement RISC-V machine-mode exceptions, trap CSRs, or trap-vector control flow.
