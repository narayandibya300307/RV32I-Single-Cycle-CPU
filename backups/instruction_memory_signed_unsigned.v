module instruction_memory (
    input wire [31:0] pc,
    output reg [31:0] instruction
);

always @(*) begin
    case (pc)

        // Initialize registers
        32'h00000000: instruction = 32'h00A00093; // ADDI x1, x0, 10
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
        default: instruction = 32'h00000013; // NOP

    endcase
end

endmodule
