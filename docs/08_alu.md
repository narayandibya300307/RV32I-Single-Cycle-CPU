# 8. Arithmetic Logic Unit (ALU)

## 1. Purpose

The Arithmetic Logic Unit (ALU) is the computational unit of the RISC-V processor.

It receives two 32-bit operands and a 4-bit control signal. Based on the control signal, it performs an arithmetic, logical, comparison or shift operation.

The ALU produces:
- A 32-bit result.
- A one-bit Zero flag indicating whether the result is zero.

The ALU is combinational logic and does not require a clock or reset.

## 2. Module Interface

```verilog
module alu (
    input  wire [31:0] operand_a,
    input  wire [31:0] operand_b,
    input  wire [3:0]  alu_control,
    output reg  [31:0] result,
    output wire        zero
);
```

| Signal | Width | Description |
|---|---:|---|
| `operand_a` | 32 bits | First ALU operand |
| `operand_b` | 32 bits | Second ALU operand |
| `alu_control` | 4 bits | Selects the ALU operation |
| `result` | 32 bits | Operation result |
| `zero` | 1 bit | Indicates whether the result equals zero |

## 3. Arithmetic Operations

### 3.1 ADD

```verilog
4'b0000: result = operand_a + operand_b;
```

Performs 32-bit addition.

Example:

\[
10+20=30
\]

Used by:
- ADD
- ADDI
- Load address calculation
- Store address calculation

### 3.2 SUB

```verilog
4'b0001: result = operand_a - operand_b;
```

Performs 32-bit subtraction.

Example:

\[
20-10=10
\]

SUB is also used by BEQ and BNE to determine whether two register values are equal.

## 4. Logical Operations

The ALU implements three bitwise logical operations.

```verilog
4'b0010: result = operand_a & operand_b;
4'b0011: result = operand_a | operand_b;
4'b0100: result = operand_a ^ operand_b;
```

| Operation | Function |
|---|---|
| AND | Output bit is 1 when both input bits are 1 |
| OR | Output bit is 1 when at least one input bit is 1 |
| XOR | Output bit is 1 when the input bits differ |

Example:

```text
Operand A = 1010
Operand B = 1100

AND       = 1000
OR        = 1110
XOR       = 0110
```

These operations are performed independently on all 32 bit positions.

## 5. Signed and Unsigned Comparisons

### 5.1 SLT — Set Less Than (Signed)

```verilog
4'b0101:
    result = ($signed(operand_a) < $signed(operand_b))
             ? 32'd1 : 32'd0;
```

Compares operands as signed two's-complement numbers.

If operand A is smaller than operand B, the result is 1. Otherwise, the result is 0.

### 5.2 SLTU — Set Less Than Unsigned

```verilog
4'b1001:
    result = ($unsigned(operand_a) < $unsigned(operand_b))
             ? 32'd1 : 32'd0;
```

Compares operands as unsigned integers.

The same 32-bit pattern can represent different numerical values depending on whether it is interpreted as signed or unsigned.

Example:

| Bit pattern | Signed value | Unsigned value |
|---|---:|---:|
| `0xFFFFFFFF` | -1 | 4,294,967,295 |
| `0x00000001` | 1 | 1 |

Therefore:
- Signed comparison: -1 < 1 is true.
- Unsigned comparison: 4,294,967,295 < 1 is false.

SLT supports signed comparisons, while SLTU supports unsigned comparisons.

## 6. Shift Operations

The ALU supports three shift operations.

### 6.1 SLL — Shift Left Logical

```verilog
4'b0110:
    result = operand_a << operand_b[4:0];
```

Shifts operand A to the left and fills the newly opened lower bits with zeros.

Example:

```text
00000001 << 2 = 00000100
```

### 6.2 SRL — Shift Right Logical

```verilog
4'b0111:
    result = operand_a >> operand_b[4:0];
```

Shifts operand A to the right and fills the newly opened upper bits with zeros.

### 6.3 SRA — Shift Right Arithmetic

```verilog
4'b1000:
    result = $signed(operand_a) >>> operand_b[4:0];
```

Shifts operand A to the right while preserving its sign.

For negative signed numbers, the newly opened upper bits are filled with ones.

### 6.4 Why Only Five Shift Bits?

RV32I registers contain 32 bits. A shift amount from 0 through 31 can be represented using five bits.

Therefore, the ALU uses:

```verilog
operand_b[4:0]
```

This extracts the lower five bits of operand B as the shift amount.

## 7. Zero Flag

The ALU generates the Zero flag using:

```verilog
assign zero = (result == 32'd0);
```

The Zero flag is:
- 1 when the ALU result equals zero.
- 0 when the ALU result is nonzero.

Example:

\[
20-20=0
\]

Therefore, `zero = 1`.

The Zero flag is important for conditional branch decisions.

| Branch instruction | Condition in this CPU |
|---|---|
| BEQ | `zero == 1` |
| BNE | `zero == 0` |
| BLT | SLT result is 1, so `zero == 0` |
| BGE | SLT result is 0, so `zero == 1` |
| BLTU | SLTU result is 1, so `zero == 0` |
| BGEU | SLTU result is 0, so `zero == 1` |

For BLT, BGE, BLTU and BGEU, the ALU returns either 1 or 0. The CPU uses the Zero flag to determine which comparison result occurred.

## 8. Complete ALU Control Encoding

| ALU control | Operation |
|---|---|
| `0000` | ADD |
| `0001` | SUB |
| `0010` | AND |
| `0011` | OR |
| `0100` | XOR |
| `0101` | SLT |
| `0110` | SLL |
| `0111` | SRL |
| `1000` | SRA |
| `1001` | SLTU |

These encodings match the output of the ALU Control Unit.

## 9. Combinational Logic

The ALU uses:

```verilog
always @(*) begin
    case (alu_control)
```

This describes combinational logic. The result changes whenever an input changes.

Every case assigns a result, including the default case:

```verilog
default: result = 32'd0;
```

This prevents unintended latch inference.

The Zero flag is also combinational because it is continuously derived from the result.

## 10. Relationship with Other CPU Modules

The ALU receives:
- Operand A from the CPU operand-selection logic.
- Operand B from the register/immediate selection logic.
- `alu_control` from the ALU Control Unit.

The ALU result is used for:
- Arithmetic and logical instruction results.
- Memory effective-address calculation.
- Branch comparisons.

The Zero output is used by the branch decision logic.

The ALU does not independently validate instruction legality. The Main Control Unit performs instruction validation and the CPU suppresses architectural side effects for illegal instructions.

## 11. Verification Checklist

- [ ] ADD produces the correct result.
- [ ] SUB produces the correct result.
- [ ] AND, OR and XOR work correctly.
- [ ] SLT performs signed comparison.
- [ ] SLTU performs unsigned comparison.
- [ ] SLL performs logical left shift.
- [ ] SRL performs logical right shift.
- [ ] SRA preserves the sign.
- [ ] Shift amounts use operand B bits `[4:0]`.
- [ ] Zero flag correctly reflects the ALU result.
- [ ] ALU control encodings match `alu_control.v`.
- [ ] Default operation produces zero.
