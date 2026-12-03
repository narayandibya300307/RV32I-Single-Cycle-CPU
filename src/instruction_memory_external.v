module instruction_memory_external (
    input  wire [31:0] pc,
    output reg  [31:0] instruction
);

    reg [31:0] memory [0:255];

    initial begin
      $readmemh("programs/first_program.hex", memory, 0, 4);
    end

    always @(*) begin
        instruction = memory[pc[9:2]];
    end

endmodule
