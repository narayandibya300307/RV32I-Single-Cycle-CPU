# RV32I CPU — Architecture Overview

## 1. Project Goal

This project implements a 32-bit RISC-V processor in Verilog.

The initial goal is to implement the RV32I base integer instruction set incrementally and understand how the processor works at both the architectural and RTL levels.

The current design is a single-cycle processor. It does not yet implement machine-mode trap handling, interrupts, or a pipelined execution architecture.

This document describes the processor as it is currently implemented, rather than an idealized or complete RISC-V implementation.

## 2. Architectural Summary

| Property | Current implementation |
|---|---|
| ISA family | RISC-V |
| Register width | 32 bits |
| General-purpose registers | 32 (x0–x31) |
| Instruction width | 32 bits |
| Execution model | Single-cycle |
| ALU width | 32 bits |
| Data memory | 256 words × 32 bits (1 KiB) |
| External instruction memory | 256 words × 32 bits (1 KiB) |
| Instruction alignment | 4 bytes |
| Reset behavior | Synchronous |
| Trap handling | Not implemented |

## 3. High-Level Instruction Flow

Each instruction passes through the following logical stages:

1. **Instruction Fetch:** The Program Counter supplies an address to instruction memory.
2. **Instruction Decode:** The Control Unit examines the opcode and function fields.
3. **Register Read:** The Register File provides the values of source registers.
4. **Immediate Generation:** The Immediate Generator constructs and sign-extends immediate values when required.
5. **Execute:** The ALU performs the selected operation.
6. **Memory Access:** Load and store instructions access data memory.
7. **Write-Back:** A multiplexer selects the value written into the destination register.
8. **PC Update:** Next-PC logic selects the sequential, branch, jump, or hold address.

These operations are connected through combinational logic. State changes occur at the active clock edge.

## 4. Main Hardware Modules

| Module | Responsibility |
|---|---|
| `riscv_cpu` | Main CPU top-level integration |
| `riscv_cpu_external` | CPU variant using externally assembled instruction memory |
| `program_counter` | Holds the address of the current instruction |
| `instruction_memory` | Supplies the built-in test program |
| `instruction_memory_external` | Loads instructions from a hexadecimal file |
| `control_unit` | Decodes instructions and generates control signals |
| `register_file` | Stores the 32 general-purpose registers |
| `immediate_generator` | Extracts and constructs instruction immediates |
| `alu_control` | Selects the precise ALU operation |
| `alu` | Performs arithmetic, logic, shifts, and comparisons |
| `data_memory` | Stores and retrieves program data |

## 5. Datapath Connections

The major data paths are:

- The PC connects to instruction memory and next-PC calculation.
- The instruction supplies the opcode, register indices, function fields, and immediate-encoding bits.
- The Register File supplies `operand1` and `operand2`.
- The Immediate Generator supplies the instruction immediate.
- Operand multiplexers select the ALU inputs.
- The ALU result is used for arithmetic results, branch comparisons, and memory addresses.
- Data memory supplies load data.
- The write-back multiplexer selects the ALU result, memory data, or return address (`PC + 4`).
- Next-PC logic selects the next instruction address.

## 6. Clocked State and Combinational Logic

The design separates combinational calculations from clocked state updates.

### Combinational logic

The following work is performed without waiting for a clock edge:

- Instruction decoding
- Register reads
- Immediate generation
- ALU operations
- Branch-condition evaluation
- Memory reads
- Write-back selection
- Next-PC selection

### Clocked state updates

At the rising edge of the clock:

- The Program Counter loads `next_pc`.
- The Register File writes a destination register when register writing is enabled.
- Data memory performs a store when memory writing is enabled.

The reset is synchronous: the relevant state elements respond to reset at a rising clock edge.

## 7. Control-Flow Instructions

The next-PC logic supports:

- Sequential execution: `PC + 4`
- Conditional branches: `PC + branch immediate`
- JAL: `PC + jump immediate`
- JALR: `(rs1 + immediate) & 0xFFFFFFFE`

The least significant bit of a JALR target is cleared, as required by the instruction definition.

## 8. Illegal and Misaligned Instructions

The Control Unit identifies unsupported or invalid instruction encodings.

The CPU also detects misaligned halfword and word data accesses.

In the current implementation, either condition causes the PC to hold its current value and suppresses register-write and memory-access side effects.

This is a simplified protection mechanism. It is **not** architectural RISC-V exception or trap handling.

## 9. Memory Organization

### Instruction memory

The external instruction memory contains 256 32-bit words. It loads program contents from:

`programs/first_program.hex`

The instruction address uses `PC[9:2]` as the word index.

### Data memory

The data memory contains 256 32-bit words, giving a total capacity of 1 KiB.

It supports byte, halfword, and word loads and stores, including signed and unsigned load variants.

The current memory implementation uses the low 10 address bits. It does not yet implement a complete system memory map or address-range protection.

## 10. Current Scope and Limitations

The project is being developed incrementally.

The current design does not include:

- Machine-mode trap handling
- Interrupt handling
- CSR registers and CSR instructions
- ECALL and EBREAK exception handling
- A pipeline
- Instruction or data caches
- An MMU or virtual memory
- A complete system memory map
- A complete implementation of every RV32I instruction

FENCE and other not-yet-supported instructions must be treated according to the current decoder implementation, not assumed to be supported merely because they belong to the RISC-V ecosystem.

## 11. Design Philosophy

The implementation is developed and tested module by module.

For every feature:

1. Understand the instruction or architectural behavior.
2. Identify the hardware required.
3. Implement the RTL.
4. Write or update a testbench.
5. Run regression tests.
6. Document the actual implementation and any limitations.

The objective is not only to build a working CPU, but also to understand how each instruction is transformed into data movement and state changes inside the processor.
