# 5. Register File

## 1. Overview

The Register File is a small, fast storage unit inside the CPU that holds operands and intermediate results.

This RISC-V processor implements 32 general-purpose registers, each 32 bits wide.

Total storage capacity:

32 × 32 = 1024 bits = 128 bytes.

## 2. Register Declaration

```verilog
reg [31:0] registers [0:31];
```

- Each register stores 32 bits.
- There are 32 register entries.
- The registers are indexed from 0 to 31.

## 3. Register Addresses

The Register File uses five-bit addresses because:

2^5 = 32.

| Signal | Width | Description |
|---|---:|---|
| `rs1` | 5 bits | First source register address |
| `rs2` | 5 bits | Second source register address |
| `rd` | 5 bits | Destination register address |

These addresses are extracted from the instruction by the top-level CPU.

## 4. Read Ports

The Register File provides two independent combinational read ports.

```verilog
assign rd1 = (rs1 == 5'd0) ? 32'd0 : registers[rs1];
assign rd2 = (rs2 == 5'd0) ? 32'd0 : registers[rs2];
```

- `rd1` provides the value stored in the register selected by `rs1`.
- `rd2` provides the value stored in the register selected by `rs2`.

Both read ports operate without waiting for a clock edge.

This allows the processor to obtain two source operands during the same cycle.

## 5. Special Register x0

In RISC-V, register x0 is hardwired to zero.

The implementation guarantees this behavior in two ways:

1. Reads from x0 always return 32'd0.
2. Writes to x0 are ignored.

The write protection condition is:

```verilog
rd != 5'd0
```

This ensures that x0 always reads as zero.

## 6. Write Port

The Register File contains one synchronous write port.

```verilog
always @(posedge clk)
```

A register write occurs only when:

- The reset signal is inactive.
- `reg_write` is asserted.
- The destination register is not x0.

The selected register is updated using:

```verilog
registers[rd] <= write_data;
```

The nonblocking assignment updates the register at the rising clock edge.

## 7. Reset Operation

The reset is synchronous because it is checked inside the positive-edge clocked block.

```verilog
if (rst) begin
    for (i = 0; i < 32; i = i + 1)
        registers[i] <= 32'd0;
end
```

When reset is asserted at a rising clock edge, all 32 entries are cleared.

The separate read logic still guarantees that x0 reads as zero.

## 8. Register File Architecture

The module provides:

- Two combinational read ports.
- One synchronous write port.
- A synchronous reset.
- Protection for the x0 register.

The two read ports allow the ALU to receive two operands from the register file, while the write port stores the selected result.

## 9. Example Instruction

Consider:

```asm
add x3, x1, x2
```

The CPU extracts:

- `rs1 = 1`
- `rs2 = 2`
- `rd = 3`

Execution:

1. Read the value of x1 through `rd1`.
2. Read the value of x2 through `rd2`.
3. The ALU adds the two values.
4. The writeback logic supplies the result as `write_data`.
5. At the rising clock edge, the result is written into x3 if `reg_write` is enabled.

## 10. Summary

The Register File provides fast operand storage for the CPU.

Its two combinational read ports and one synchronous write port support the basic register operations required by the RV32I datapath.
