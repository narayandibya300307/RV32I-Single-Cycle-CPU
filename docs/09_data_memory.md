# 9. Data Memory

## 1. Purpose

The Data Memory module stores and retrieves data used by RISC-V load and store instructions.

It supports:
- Byte accesses (8 bits).
- Halfword accesses (16 bits).
- Word accesses (32 bits).
- Signed and unsigned load operations.
- Little-endian byte organization.

The memory is implemented as a 256-entry array, with each entry containing 32 bits.

## 2. Module Interface

```verilog
module data_memory (
    input  wire        clk,
    input  wire        rst,
    input  wire        mem_read,
    input  wire        mem_write,
    input  wire [2:0]  funct3,
    input  wire [31:0] address,
    input  wire [31:0] write_data,
    output reg  [31:0] read_data
);
```

| Signal | Width | Description |
|---|---:|---|
| `clk` | 1 bit | System clock |
| `rst` | 1 bit | Synchronous reset |
| `mem_read` | 1 bit | Enables memory reads |
| `mem_write` | 1 bit | Enables memory writes |
| `funct3` | 3 bits | Selects load/store operation size and type |
| `address` | 32 bits | Effective memory address |
| `write_data` | 32 bits | Data supplied for a store |
| `read_data` | 32 bits | Data returned by a load |

## 3. Memory Organization and Capacity

The memory declaration is:

```verilog
reg [31:0] memory [0:255];
```

This means:
- 256 entries.
- 32 bits per entry.
- 4 bytes per entry.

Total capacity:

\[
256 \times 32 = 8192 \text{ bits}
\]

\[
8192 / 8 = 1024 \text{ bytes}
\]

Therefore, the total memory capacity is **1024 bytes (1 KiB)**.

### Address organization

The module uses:

```verilog
address[9:2]  // Word index
address[1:0]  // Byte offset
```

The word index selects one of the 256 entries. The byte offset selects one of the four bytes inside that word.

| Byte address | Word index | Byte offset |
|---|---:|---:|
| 0 | 0 | 00 |
| 1 | 0 | 01 |
| 2 | 0 | 10 |
| 3 | 0 | 11 |
| 4 | 1 | 00 |
| 5 | 1 | 01 |

Only address bits `[9:0]` are used. Higher address bits are ignored, so addresses separated by 1024 bytes alias to the same memory location.

## 4. Little-Endian Organization

The CPU uses little-endian memory organization.

The lowest byte address corresponds to the least significant byte of a 32-bit word.

For example, suppose a word contains:

```text
0x12345678
```

Its byte layout is:

| Byte offset | Stored byte |
|---|---|
| 0 | `0x78` |
| 1 | `0x56` |
| 2 | `0x34` |
| 3 | `0x12` |

This is important when implementing byte and halfword operations.

## 5. Store Operations

Memory writes occur inside:

```verilog
always @(posedge clk)
```

Therefore, writes happen synchronously on the rising edge of the clock.

The module supports three store operations.

### 5.1 SB — Store Byte

`funct3 = 3'b000`

Stores the lowest 8 bits of `write_data` into one of the four byte lanes.

The address offset selects the destination:

| `address[1:0]` | Destination bits |
|---|---|
| `00` | `[7:0]` |
| `01` | `[15:8]` |
| `10` | `[23:16]` |
| `11` | `[31:24]` |

Example:

If an SB instruction accesses byte address 3, the selected word's bits `[31:24]` are updated.

The other three bytes remain unchanged.

### 5.2 SH — Store Halfword

`funct3 = 3'b001`

Stores the lowest 16 bits of `write_data`.

The address bit `address[1]` selects the destination:

- `0`: bits `[15:0]`.
- `1`: bits `[31:16]`.

The CPU top-level checks halfword alignment before allowing this operation.

### 5.3 SW — Store Word

`funct3 = 3'b010`

Stores all 32 bits:

```verilog
memory[address[9:2]] <= write_data;
```

The entire selected memory word is replaced.

The CPU top-level checks word alignment before allowing this operation.

## 6. Load Operations

Memory reads are implemented inside:

```verilog
always @(*)
```

This describes combinational read behavior.

The module supports five load operations.

| Instruction | `funct3` | Operation |
|---|---|---|
| LB | `000` | Load signed byte |
| LH | `001` | Load signed halfword |
| LW | `010` | Load word |
| LBU | `100` | Load unsigned byte |
| LHU | `101` | Load unsigned halfword |

### 6.1 LB — Load Byte (Signed)

Loads one byte and sign-extends it to 32 bits.

The selected byte's most significant bit is copied into the upper 24 bits.

Example:

```text
Selected byte: 0xFF
Result:        0xFFFFFFFF
```

### 6.2 LH — Load Halfword (Signed)

Loads 16 bits and sign-extends them to 32 bits.

The address bit `address[1]` selects the lower or upper halfword.

Example:

```text
Selected halfword: 0xFFFF
Result:            0xFFFFFFFF
```

### 6.3 LW — Load Word

Loads the entire selected 32-bit word.

```verilog
read_data = memory[address[9:2]];
```

No extension is required because the stored word is already 32 bits.

### 6.4 LBU — Load Byte (Unsigned)

Loads one byte and zero-extends it to 32 bits.

Example:

```text
Selected byte: 0xFF
Result:        0x000000FF
```

### 6.5 LHU — Load Halfword (Unsigned)

Loads 16 bits and zero-extends them to 32 bits.

Example:

```text
Selected halfword: 0xFFFF
Result:            0x0000FFFF
```

## 7. Sign Extension and Zero Extension

The difference between signed and unsigned loads is important.

### Sign extension

For signed loads, the most significant bit of the loaded value is replicated into the upper bits.

For a byte:

```verilog
{{24{selected_byte[7]}}, selected_byte}
```

For a halfword:

```verilog
{{16{selected_halfword[15]}}, selected_halfword}
```

### Zero extension

For unsigned loads, the upper bits are filled with zeros.

For a byte:

```verilog
{24'd0, selected_byte}
```

For a halfword:

```verilog
{16'd0, selected_halfword}
```

Example using `0xFF`:

| Instruction | 32-bit result |
|---|---|
| LB | `0xFFFFFFFF` |
| LBU | `0x000000FF` |

## 8. Read and Write Timing

The module uses two different timing behaviors.

### Synchronous writes

```verilog
always @(posedge clk)
```

Memory contents change only at the rising clock edge.

### Combinational reads

```verilog
always @(*)
```

The read output responds to changes in the read inputs without waiting for another clock edge.

The output defaults to zero:

```verilog
read_data = 32'd0;
```

If `mem_read` is disabled, `read_data` remains zero.

## 9. Reset Behavior

When `rst` is asserted at the rising clock edge, all 256 memory words are cleared:

```verilog
for (i = 0; i < 256; i = i + 1)
    memory[i] <= 32'd0;
```

This is a synchronous reset.

## 10. Alignment Checking

The Data Memory module selects bytes and halfwords but does not independently reject misaligned accesses.

The CPU top-level performs alignment checks:

| Access | Alignment requirement |
|---|---|
| Byte | No restriction |
| Halfword | `address[0] == 0` |
| Word | `address[1:0] == 2'b00` |

When a misaligned access is detected, the CPU suppresses the memory operation and holds the PC.

This is the project's simplified fault-handling behavior. It does not yet implement architectural RISC-V traps or machine-mode exception handling.

## 11. Connection to the CPU Datapath

The ALU calculates the effective memory address:

\[
\text{Effective Address} = \text{Base Register} + \text{Immediate}
\]

The CPU sends this address to the Data Memory module.

For a store:
1. The register file supplies the data to store.
2. The ALU calculates the effective address.
3. The CPU validates alignment and instruction legality.
4. The Data Memory writes the selected bytes on the rising clock edge.

For a load:
1. The register file supplies the base address.
2. The ALU calculates the effective address.
3. The CPU validates alignment and instruction legality.
4. The Data Memory produces the selected data combinationally.
5. The CPU forwards the loaded value to the register file for writeback.

## 12. Verification Checklist

- [ ] Memory contains 256 words.
- [ ] Total capacity is 1024 bytes.
- [ ] Byte offsets select the correct byte lanes.
- [ ] SB updates only the selected byte.
- [ ] SH updates only the selected halfword.
- [ ] SW updates the complete word.
- [ ] LB sign-extends correctly.
- [ ] LH sign-extends correctly.
- [ ] LW reads the complete word.
- [ ] LBU zero-extends correctly.
- [ ] LHU zero-extends correctly.
- [ ] Writes occur on the rising clock edge.
- [ ] Reads are combinational.
- [ ] Reset clears all memory words.
- [ ] CPU top-level handles misaligned accesses.
- [ ] Memory address indexing matches the intended 1 KiB organization.
