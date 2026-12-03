module instruction_memory (
    input wire [31:0] pc,
    output reg [31:0] instruction
);

always @(*) begin
    case (pc)
        32'h00000000: instruction = 32'h00800093; // ADDI x1, x0, 8
        32'h00000004: instruction = 32'h00109193; // SLLI x3, x1, 1
        32'h00000008: instruction = 32'h0010D213; // SRLI x4, x1, 1
        32'h0000000C: instruction = 32'h4010D293; // SRAI x5, x1, 1
        default: instruction = 32'h00000013; // NOP
    endcase
end

endmodule
