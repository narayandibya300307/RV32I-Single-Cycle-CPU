# RV32I CPU Simulation and Verification

## 1. Overview

This document describes the simulation and verification process for the RV32I single-cycle CPU.

The CPU is simulated using Icarus Verilog, and GTKWave is used to inspect signal transitions and internal processor activity.

The verification process checks register operations, memory behavior, illegal instruction detection, and protection against unintended state changes.

## 2. Simulation Environment

The project uses the following tools:

| Tool | Purpose |
|---|---|
| Icarus Verilog | Verilog compilation and simulation |
| VVP | Simulation execution |
| GTKWave | Waveform visualization |
| GNU Make | Build and simulation automation |

## 3. CPU Integration Testbench

The main CPU integration testbench is:

`tb/tb_riscv_cpu.v`

It instantiates the `riscv_cpu` module and generates a clock with a 10 ns period.

The testbench performs register and memory checks after executing the programmed instructions.

It also verifies illegal instruction detection and checks that an illegal instruction cannot modify registers or data memory.

## 4. Verification Checks

The integration testbench checks:

- Expected values in CPU registers.
- Data memory contents.
- Program counter value.
- Illegal instruction detection.
- Register write protection.
- Data memory write protection.
- Program counter hold behavior after an illegal instruction.

## 5. Simulation Results

The CPU integration simulation completed successfully.

**Final result: ALL TESTS PASSED!**

The testbench verified the expected register values, memory contents, illegal instruction detection, and protection behavior.

A `$readmemh` warning is currently reported because the external instruction memory initialization file contains fewer words than the allocated memory range. This warning does not prevent the current integration simulation from passing.

## 6. Waveform Analysis

GTKWave is used to inspect the CPU's internal and external signals.

The captured signals include:

- `clk` and `rst`
- `pc`
- `instruction`
- `operand1` and `operand2`
- `alu_result`
- `illegal_instruction`
- Register-file read and write signals
- Data-memory control and data signals

The waveform allows observation of instruction progression, operand selection, ALU activity, register writeback, memory access, and illegal instruction behavior.

## 7. Verification Evidence

The following evidence is maintained in the repository:

| File | Description |
|---|---|
| `verification/waveforms/cpu_waveform.vcd` | Recorded CPU simulation signals |
| `verification/waveforms/cpu_waveform.gtkw` | GTKWave signal configuration |
| `verification/results/cpu_test_results.txt` | CPU integration test output |
| `verification/screenshots/cpu_waveform.png` | GTKWave screenshot |

## 8. Reproducing the Simulation

Run the following command from the project root:

```bash
make cpu
```

To open the generated waveform:

```bash
gtkwave build/sim/cpu_waveform.vcd
```

## 9. Future Verification Work

Planned verification improvements include:

- Additional instruction-specific testbenches.
- More comprehensive branch and jump verification.
- Load and store verification across supported access sizes.
- Misaligned memory access verification.
- External instruction memory program verification.
- Machine-mode trap and exception handling verification.

## 10. Conclusion

The current simulation demonstrates successful CPU integration testing and provides waveform evidence for examining processor behavior.

Verification will continue as additional RV32I functionality and machine-mode trap handling are implemented.
