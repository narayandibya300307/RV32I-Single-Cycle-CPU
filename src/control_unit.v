module control_unit (
    input  wire [6:0]  opcode,
    input  wire [2:0]  funct3,
    input  wire [6:0]  funct7,

    output reg         reg_write,
    output reg         mem_read,
    output reg         mem_write,
    output reg         branch,
    output reg         alu_src,
    output reg         mem_to_reg,
    output reg  [1:0]  alu_op,
    output reg         illegal_instruction
);

    reg encoding_valid;

    always @(*) begin

        // Safe default controls
        reg_write = 0;
        mem_read = 0;
        mem_write = 0;
        branch = 0;
        alu_src = 0;
        mem_to_reg = 0;
        alu_op = 2'b00;

        encoding_valid = 0;

        case (opcode)

            // R-type instructions
            7'b0110011: begin
                case (funct3)
                    3'b000:
                        encoding_valid =
                            (funct7 == 7'b0000000 ||
                             funct7 == 7'b0100000);

                    3'b001, 3'b010, 3'b011,
                    3'b100, 3'b110, 3'b111:
                        encoding_valid = (funct7 == 7'b0000000);

                    3'b101:
                        encoding_valid =
                            (funct7 == 7'b0000000 ||
                             funct7 == 7'b0100000);

                    default: encoding_valid = 0;
                endcase

                reg_write = 1;
                alu_op = 2'b10;
            end

            // I-type arithmetic instructions
            7'b0010011: begin
                case (funct3)
                    3'b000, 3'b010, 3'b011,
                    3'b100, 3'b110, 3'b111:
                        encoding_valid = 1;

                    3'b001:
                        encoding_valid = (funct7 == 7'b0000000);

                    3'b101:
                        encoding_valid =
                            (funct7 == 7'b0000000 ||
                             funct7 == 7'b0100000);

                    default: encoding_valid = 0;
                endcase

                reg_write = 1;
                alu_src = 1;
                alu_op = 2'b10;
            end

            // Load word
            7'b0000011: begin
                encoding_valid = (funct3 == 3'b010);

                reg_write = 1;
                mem_read = 1;
                alu_src = 1;
                mem_to_reg = 1;
            end

            // Store word
            7'b0100011: begin
                encoding_valid = (funct3 == 3'b010);

                mem_write = 1;
                alu_src = 1;
            end

            // U-type instructions: LUI and AUIPC
            7'b0110111,  // LUI
            7'b0010111:  // AUIPC
            begin
                encoding_valid = 1;
                reg_write = 1;
                alu_src = 1;
            end
            // JAL
            7'b1101111: begin
                encoding_valid = 1;

                reg_write = 1;
                alu_src = 1;
            end

            // JALR
            7'b1100111: begin
                encoding_valid = (funct3 == 3'b000);

                reg_write = 1;
                alu_src = 1;
            end

            // Branch instructions
            7'b1100011: begin
                case (funct3)
                    3'b000, 3'b001, 3'b100,
                    3'b101, 3'b110, 3'b111:
                        encoding_valid = 1;

                    default: encoding_valid = 0;
                endcase

                branch = 1;
                alu_op = 2'b01;
            end

            default: encoding_valid = 0;

        endcase

        // Reject invalid encodings and disable side effects
        illegal_instruction = !encoding_valid;

        if (!encoding_valid) begin
            reg_write = 0;
            mem_read = 0;
            mem_write = 0;
            branch = 0;
            alu_src = 0;
            mem_to_reg = 0;
            alu_op = 2'b00;
        end

    end

endmodule
