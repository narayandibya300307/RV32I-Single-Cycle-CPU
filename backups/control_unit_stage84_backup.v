module control_unit (
    input  wire [6:0] opcode,

    output reg        reg_write,
    output reg        mem_read,
    output reg        mem_write,
    output reg        branch,
    output reg        alu_src,
    output reg        mem_to_reg,
    output reg  [1:0] alu_op,
    output reg        illegal_instruction
);

    always @(*) begin

        // Safe default control signals
        reg_write  = 0;
        mem_read   = 0;
        mem_write  = 0;
        branch     = 0;
        alu_src    = 0;
        mem_to_reg = 0;
        alu_op     = 2'b00;

        // Assume illegal until a supported opcode is found
        illegal_instruction = 1;

        case (opcode)

            // R-type
            7'b0110011: begin
                reg_write = 1;
                alu_op = 2'b10;
                illegal_instruction = 0;
            end

            // I-type arithmetic
            7'b0010011: begin
                reg_write = 1;
                alu_src = 1;
                alu_op = 2'b10;
                illegal_instruction = 0;
            end

            // Load (LW)
            7'b0000011: begin
                reg_write = 1;
                mem_read = 1;
                alu_src = 1;
                mem_to_reg = 1;
                illegal_instruction = 0;
            end

            // Store (SW)
            7'b0100011: begin
                mem_write = 1;
                alu_src = 1;
                illegal_instruction = 0;
            end

            // JAL
            7'b1101111: begin
                reg_write = 1;
                alu_src = 1;
                illegal_instruction = 0;
            end

            // JALR
            7'b1100111: begin
                reg_write = 1;
                alu_src = 1;
                illegal_instruction = 0;
            end

            // Branch
            7'b1100011: begin
                branch = 1;
                alu_op = 2'b01;
                illegal_instruction = 0;
            end

            default: begin
                // Unsupported opcode: safe controls remain disabled
            end

        endcase
    end

endmodule
