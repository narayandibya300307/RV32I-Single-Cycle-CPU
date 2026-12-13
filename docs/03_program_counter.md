# Program Counter and Instruction Fetch

## 1. Overview

The Program Counter (PC) identifies the address of the instruction currently being fetched.

In this RV32I CPU, the PC is 32 bits wide. The instruction memories provide 32-bit instructions, and the PC normally advances by four bytes after each instruction.

The design contains two instruction-memory implementations:

- A hardcoded instruction memory for the built-in CPU test program.
- An external instruction memory that loads instructions from a hexadecimal file.

## 2. Program Counter Module

The `program_counter` module contains the PC state register.

Its inputs are:
- `clk`: clock signal.
- `rst`: synchronous reset.
- `next_pc`: address selected by the CPU's next-PC logic.

Its output is:
- `pc`: current instruction address.

The sequential behavior is:

```verilog
always @(posedge clk) begin
    if (rst)
        pc <= 32'd0;
    else
        pc <= next_pc;
end


Sorry — here's the actual content to paste, without extra formatting:

The non-blocking assignment (`<=`) is used for sequential state updates. The PC changes only at the rising edge of the clock.

The reset is synchronous: the PC becomes zero on a rising clock edge when `rst` is high.

## 3. Sequential Instruction Addressing

RV32I instructions are 32 bits wide, or four bytes. Therefore, normal sequential execution advances the PC by four. The CPU's sequential next-PC value is `pc + 32'd4`.

Control-flow instructions can select a different next address:

- Branch instructions select a branch target when their condition is true.
- JAL selects a PC-relative jump target.
- JALR selects a target calculated from a register and an immediate.

The CPU's next-PC logic determines which address is selected.

## 4. Hardcoded Instruction Memory

The `instruction_memory` module uses a combinational `case` statement to return an instruction for a given PC address.

Because it is combinational, the instruction output changes when the PC changes; it does not need a clock edge.

The default instruction is `32'h00000013`, which is `addi x0, x0, 0` (NOP).

## 5. External Instruction Memory

The `instruction_memory_external` module loads instructions from `programs/first_program.hex`.

Its memory declaration is `reg [31:0] memory [0:255];`.

This provides 256 words of 32 bits each, giving a total capacity of 1 KiB.

The `$readmemh` system task loads hexadecimal instruction words into this array.

The instruction is selected using `memory[pc[9:2]]`.

The lowest two PC bits are omitted because each instruction occupies four bytes. The remaining eight bits select one of 256 words.

This implementation uses only the lowest 10 PC bits. Addresses separated by 1 KiB can therefore select the same memory word. There is no explicit bounds checking.

## 6. Instruction Fetch Timing

During a CPU cycle:

1. The PC register provides the current instruction address.
2. Instruction memory uses that address to produce the instruction.
3. The CPU decodes and executes the instruction.
4. Next-PC logic calculates the next instruction address.
5. At the next rising clock edge, the PC register captures that address.

## 7. Current Limitations

- The hardcoded instruction memory is intended for the built-in test program.
- The external instruction memory has a fixed capacity of 1 KiB.
- The external memory does not check whether the PC is within its intended address range.
- `$readmemh` may warn when the program file contains fewer words than the declared memory capacity. Unfilled locations should be initialized explicitly in a future improvement.
