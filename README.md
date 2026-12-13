# RV32I Single-Cycle CPU in Verilog

A 32-bit RISC-V processor implemented in Verilog HDL, developed and simulated using Icarus Verilog on Ubuntu WSL2.

This project is an educational implementation of a subset of the RISC-V RV32I instruction set. It focuses on understanding processor architecture, datapath design, instruction decoding, control logic, memory operations, and hardware verification.

## Features

- 32-bit single-cycle processor architecture.
- Modular Verilog RTL design.
- Instruction decoding and control signal generation.
- 32-bit arithmetic and logical operations.
- Signed and unsigned comparisons.
- Logical and arithmetic shift operations.
- Register file with two read ports and one write port.
- Immediate generation for I, S, B, U and J instruction formats.
- Byte, halfword and word memory operations.
- Signed and unsigned load operations.
- Conditional branches and jump instructions.
- Illegal instruction detection.
- Misaligned memory access protection.
- Internal and external instruction memory configurations.
- Verilog testbenches for module-level and CPU-level verification.

## Supported Instructions

### Arithmetic and Logical Operations

- ADD, SUB
- ADDI
- AND, OR, XOR
- ANDI, ORI, XORI

### Comparison Operations

- SLT, SLTU
- SLTI, SLTIU

### Shift Operations

- SLL, SRL, SRA
- SLLI, SRLI, SRAI

### Load and Store Operations

- LB, LH, LW
- LBU, LHU
- SB, SH, SW

### Branch Instructions

- BEQ, BNE
- BLT, BGE
- BLTU, BGEU

### Jump Instructions

- JAL
- JALR

This is a tested instruction subset, not a claim of complete RV32I compliance.

## Architecture

The processor uses a single-cycle architecture.

Instruction execution follows this general datapath:

1. Instruction Fetch
2. Instruction Decode
3. Register Read
4. Immediate Generation
5. ALU Execution
6. Memory Access, when required
7. Register Writeback
8. Program Counter Update

The main components are:

| Module | Responsibility |
|---|---|
| `program_counter.v` | Stores and updates the PC |
| `instruction_memory.v` | Internal instruction memory |
| `instruction_memory_external.v` | External program-file instruction memory |
| `control_unit.v` | Decodes instructions and generates control signals |
| `register_file.v` | Implements 32 general-purpose registers |
| `immediate_generator.v` | Generates instruction immediates |
| `alu_control.v` | Selects ALU operations |
| `alu.v` | Performs arithmetic, logical and comparison operations |
| `data_memory.v` | Implements load and store operations |
| `riscv_cpu.v` | Main CPU integration |
| `riscv_cpu_external.v` | CPU using external instruction memory |

## Project Structure
```text
riscv_cpu/
├── src/                 # Verilog RTL source files
├── tb/                  # Verilog testbenches
├── programs/            # Assembly and instruction memory programs
├── docs/                # Architecture documentation
├── Makefile
├── README.md
└── .gitignore
## Tools and Technologies

- Verilog HDL
- Icarus Verilog
- GTKWave
- GNU RISC-V toolchain
- GNU Make
- Ubuntu on Windows Subsystem for Linux 2 (WSL2)

RISC-V assembly programs use:

```bash
-march=rv32i -mabi=ilp32
```

## Running the Tests

Run commands from the project root directory.

### Main CPU and module tests

```bash
make all
```

### External instruction memory CPU tests

```bash
make run_external
```

### Misaligned memory access tests
### Misaligned memory access tests

```bash
mkdir -p build/sim
iverilog -o build/sim/misaligned_tb src/*.v tb/tb_misaligned_access.v
vvp build/sim/misaligned_tb
The testbenches cover processor functionality, control decoding, register operations, memory accesses, branches, jumps, illegal instructions and misaligned accesses.

## Example Program

The project includes an assembly test program:

```text
programs/first_program.S
```

Its assembled instruction memory image is:

```text
programs/first_program.hex
```

The external instruction memory loads this hexadecimal program using `$readmemh`.

## Memory Organization

### Instruction Memory

The external instruction memory contains 256 entries of 32 bits each (1 KiB).

### Data Memory

The data memory contains 256 entries of 32 bits each (1 KiB).

It supports little-endian byte addressing, with byte, halfword and word accesses.

## Current Limitations

The project is still under development.

Current limitations include:

- Only a subset of RV32I instructions is implemented.
- Machine-mode trap and exception handling is not implemented.
- No CSR registers or interrupt handling.
- No pipelining.
- No cache or virtual memory.
- Misaligned accesses are handled by suppressing side effects and holding the PC, rather than raising architectural RISC-V traps.
- Memory is a small simulation-oriented implementation.

## Architecture Documentation

The `docs/` directory contains detailed explanations of the processor architecture and individual RTL modules.

1. [CPU Overview](docs/01_cpu_overview.md)
2. [Instruction Flow](docs/02_instruction_flow.md)
3. [Program Counter](docs/03_program_counter.md)
4. [Control Unit](docs/04_control_unit.md)
5. [Register File](docs/05_register_file.md)
6. [Immediate Generator](docs/06_immediate_generator.md)
7. [ALU Control](docs/07_alu_control.md)
8. [Arithmetic Logic Unit](docs/08_alu.md)
9. [Data Memory](docs/09_data_memory.md)

## Future Development

Planned improvements include:

- Completing and validating the RV32I instruction set.
- Improving exception and trap handling.
- Expanding verification with additional test programs.
- FPGA synthesis and implementation using AMD Vivado.
- Hardware testing on the ZedBoard FPGA platform.

## Project Goal

The goal of this project is to develop a thorough understanding of computer architecture and digital hardware design by building a RISC-V processor from the ground up using Verilog.
