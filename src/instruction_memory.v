module instruction_memory (
    input wire [31:0] pc,
    output reg [31:0] instruction
);

always @(*) begin
    case (pc)

        // Initialize registers
        32'h00000000: instruction = 32'h00A00093; // ADDI x1, x0, 10
        32'h000000B4: instruction = 32'h020000B3; // Invalid R-type: illegal funct7
        32'h00000004: instruction = 32'h00600113; // ADDI x2, x0, 6

        // Arithmetic
        32'h00000008: instruction = 32'h002081B3; // ADD x3, x1, x2
        32'h0000000C: instruction = 32'h40208233; // SUB x4, x1, x2

        // Logical operations
        32'h00000010: instruction = 32'h0020F2B3; // AND x5, x1, x2
        32'h00000014: instruction = 32'h0020E333; // OR x6, x1, x2
        32'h00000018: instruction = 32'h0020C3B3; // XOR x7, x1, x2

        // Comparison operations
        32'h0000001C: instruction = 32'h0020A433; // SLT x8, x1, x2
        32'h00000020: instruction = 32'h0020B4B3; // SLTU x9, x1, x2
        
        32'h00000024: instruction = 32'hFFF00513; // ADDI x10, x0, -1
32'h00000028: instruction = 32'h00252433; // SLT x8, x10, x2
32'h0000002C: instruction = 32'h002534B3; // SLTU x9, x10, x2
32'h00000030: instruction = 32'h00152593; // SLTI x11, x10, 1
32'h00000034: instruction = 32'h00153613; // SLTIU x12, x10, 1
// Shift operations
32'h00000038: instruction = 32'h00100693; // ADDI x13, x0, 1
32'h0000003C: instruction = 32'h00D697B3; // SLL  x15, x13, x13
32'h00000040: instruction = 32'h00D0D833; // SRL  x16, x1, x13
32'h00000044: instruction = 32'h40D558B3; // SRA  x17, x10, x13
32'h00000048: instruction = 32'h00469913; // SLLI x18, x13, 4
32'h0000004C: instruction = 32'h0010D993; // SRLI x19, x1, 1
32'h00000050: instruction = 32'h40155A13; // SRAI x20, x10, 1
// Load and Store operations
32'h00000054: instruction = 32'h00302023; // SW x3, 0(x0)
32'h00000058: instruction = 32'h00002A83; // LW x21, 0(x0)
// Conditional branch tests
32'h0000005C: instruction = 32'h00108463; // BEQ x1, x1, +8
32'h00000060: instruction = 32'h00100B13; // ADDI x22, x0, 1 (skipped)

32'h00000064: instruction = 32'h00209463; // BNE x1, x2, +8
32'h00000068: instruction = 32'h00100B13; // ADDI x22, x0, 1 (skipped)

32'h0000006C: instruction = 32'h00254463; // BLT x10, x2, +8
32'h00000070: instruction = 32'h00100B13; // ADDI x22, x0, 1 (skipped)

32'h00000074: instruction = 32'h0020D463; // BGE x1, x2, +8
32'h00000078: instruction = 32'h00100B13; // ADDI x22, x0, 1 (skipped)

32'h0000007C: instruction = 32'h00116463; // BLTU x2, x1, +8
32'h00000080: instruction = 32'h00100B13; // ADDI x22, x0, 1 (skipped)

32'h00000084: instruction = 32'h0020F463; // BGEU x1, x2, +8
32'h00000088: instruction = 32'h00100B13; // ADDI x22, x0, 1 (skipped)

32'h0000008C: instruction = 32'h02A00B93; // ADDI x23, x0, 42
// JAL test
32'h00000090: instruction = 32'h00800C6F; // JAL x24, +8
32'h00000094: instruction = 32'h00100C93; // ADDI x25, x0, 1 (skipped)
32'h00000098: instruction = 32'h000C0D13; // ADDI x26, x24, 0

// JALR test
32'h0000009C: instruction = 32'h0AD00D93; // ADDI x27, x0, 0xAD
32'h000000A0: instruction = 32'h000D8E67; // JALR x28, 0(x27)
32'h000000A4: instruction = 32'h00100E93; // ADDI x29, x0, 1 (skipped)
32'h000000A8: instruction = 32'h00100F13; // ADDI x30, x0, 1 (skipped)
32'h000000AC: instruction = 32'h000E0F13; // ADDI x30, x28, 0

// Final instruction
32'h000000B0: instruction = 32'h02A00F93; // ADDI x31, x0, 42
        default: instruction = 32'h00000013; // NOP

    endcase
end

endmodule
