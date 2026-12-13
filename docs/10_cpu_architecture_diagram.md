# RV32I CPU Architecture Diagram

## 1. Overview

The processor is implemented as a single-cycle datapath.
Each instruction passes through instruction fetch, decode,
operand selection, execution, memory access when required,
and register writeback within one clock cycle.

## 2. Main CPU Datapath

```mermaid
flowchart TD
    PC["Program Counter<br/>program_counter"]
    IMEM["Instruction Memory<br/>instruction_memory"]
    CU["Main Control Unit<br/>control_unit"]
    RF["Register File<br/>register_file"]
    IMM["Immediate Generator<br/>immediate_generator"]
    AC["ALU Control<br/>alu_control"]
    MUXA["ALU Operand A Selection<br/>LUI / AUIPC / rs1"]
    MUXB["ALU Operand B Selection<br/>immediate / rs2"]
    ALU["ALU<br/>alu"]
    DMEM["Data Memory<br/>data_memory"]
    WB["Writeback Selection<br/>JAL/JALR / Memory / ALU"]
    BR["Branch Condition Logic"]
    NEXT["Next PC Selection Logic"]
    ALIGN["Illegal / Misaligned<br/>Access Protection"]

    PC --> IMEM
    IMEM --> CU
    IMEM --> RF
    IMEM --> IMM
    IMEM --> AC

    CU --> RF
    CU --> AC
    CU --> MUXB
    CU --> DMEM
    CU --> BR

    RF --> MUXA
    RF --> MUXB
    IMM --> MUXB
    IMM --> NEXT

    AC --> ALU
    MUXA --> ALU
    MUXB --> ALU

    ALU --> DMEM
    RF --> DMEM
    DMEM --> WB
    ALU --> WB
    PC --> WB

    WB --> RF

    ALU --> BR
    BR --> NEXT
    ALU --> NEXT
    PC --> NEXT
    CU --> NEXT

    CU --> ALIGN
    ALU --> ALIGN
    ALIGN --> DMEM
    ALIGN --> RF
    ALIGN --> NEXT

    NEXT --> PC
## 3. Program Counter Selection

The next PC is selected in this priority order:

1. Hold the current PC if the instruction is illegal or the memory access is misaligned.
2. Select the JALR target for a JALR instruction.
3. Select the PC-relative target for JAL or a taken branch.
4. Otherwise, increment the PC by 4.

The JALR target is calculated as:

`(rs1 + immediate) & 32'hFFFFFFFE`

## 4. Register Writeback Selection

The writeback data selection follows this priority:

1. `PC + 4` for JAL and JALR.
2. Data memory output when `mem_to_reg` is asserted.
3. ALU result otherwise.

Register writes are disabled for illegal instructions and misaligned memory accesses.

## 5. Memory Access Protection

The CPU detects misaligned halfword and word accesses.

When an access is misaligned:
- Data memory read is disabled.
- Data memory write is disabled.
- Register write is disabled.
- The PC holds its current value.

## 6. RTL Module Mapping

| Architecture Block | Verilog Module |
|---|---|
| Program Counter | `program_counter.v` |
| Instruction Memory | `instruction_memory.v` |
| Main Control Unit | `control_unit.v` |
| Register File | `register_file.v` |
| Immediate Generator | `immediate_generator.v` |
| ALU Control | `alu_control.v` |
| ALU | `alu.v` |
| Data Memory | `data_memory.v` |
| Top-Level CPU | `riscv_cpu.v` |
```
