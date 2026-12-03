# 32-bit RISC-V CPU in Verilog

## Overview

A 32-bit RISC-V processor implemented in Verilog HDL, developed and simulated using Icarus Verilog on Ubuntu WSL2.

The project includes a datapath, instruction decoder, ALU, register file, memory modules, and program counter.

## Supported Instructions

### Arithmetic and Logical
- ADD, SUB
- ADDI
- AND, OR, XOR
- ANDI, ORI, XORI

### Comparisons
- SLT, SLTU
- SLTI, SLTIU

### Shifts
- SLL, SRL, SRA
- SLLI, SRLI, SRAI

### Memory
- LW
- SW

### Branches
- BEQ, BNE
- BLT, BGE
- BLTU, BGEU

### Jumps
- JAL
- JALR

## Project Structure

- `src/` - Verilog CPU modules
- `tb/` - Testbenches
- `backups/` - Development checkpoints
- `docs/` - Project documentation
- `programs/` - Test programs

## Verification

The project currently passes:

- 50 control unit tests
- Full CPU integration testbench
- Register and memory checks
- Branch and jump checks
- Illegal instruction detection
- Protection against unintended register and memory writes

## Tools

- Verilog HDL
- Icarus Verilog
- GTKWave
- Ubuntu on WSL2

## Running the CPU Testbench

From the project root:

```bash
iverilog -o cpu_tb src/*.v tb/tb_riscv_cpu.v
vvp cpu_tb

```

## Run Control Unit Tests

```bash
iverilog -o control_unit_tb src/control_unit.v tb/tb_control_unit.v
vvp control_unit_tb
```

## Current Status

The CPU implements a tested subset of RV32I. It is an educational project and does not yet implement the complete RV32I specification.
