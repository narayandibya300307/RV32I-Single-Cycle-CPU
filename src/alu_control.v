module alu_control (
    input  wire [1:0]  alu_op,
    input  wire [6:0]  opcode,
    input  wire [2:0]  funct3,
    input  wire [6:0]  funct7,
    output reg  [3:0]  alu_control
);

    always @(*) begin
        case (alu_op)

            // Load and Store: ADD
            2'b00: alu_control = 4'b0000;

            // Branch instructions
            2'b01: begin
                case (funct3)
                    3'b100, 3'b101: alu_control = 4'b0101;
                    3'b110, 3'b111: alu_control = 4'b1001;
                    default: alu_control = 4'b0001;
                endcase
            end

            // R-type and I-type arithmetic
            2'b10: begin
                case (funct3)

                    3'b000: begin
                        if (opcode == 7'b0110011 && funct7[5])
                            alu_control = 4'b0001; // SUB
                        else
                            alu_control = 4'b0000; // ADD / ADDI
                    end

                    3'b111: alu_control = 4'b0010; // AND
                    3'b110: alu_control = 4'b0011; // OR
                    3'b100: alu_control = 4'b0100; // XOR
                    3'b010: alu_control = 4'b0101; // SLT
                    3'b011: alu_control = 4'b1001; // SLTU / SLTIU
                    3'b001: begin
                        if ((opcode == 7'b0110011 || opcode == 7'b0010011) &&
                            funct7 == 7'b0000000)
                            alu_control = 4'b0110; // SLL / SLLI
                        else
                            alu_control = 4'b0000;
                    end

                    3'b101: begin
                        if ((opcode == 7'b0110011 || opcode == 7'b0010011) &&
                            funct7 == 7'b0100000)
                            alu_control = 4'b1000; // SRA / SRAI
                        else if ((opcode == 7'b0110011 || opcode == 7'b0010011) &&
                                 funct7 == 7'b0000000)
                            alu_control = 4'b0111; // SRL / SRLI
                        else
                            alu_control = 4'b0000;
                    end
                    default: alu_control = 4'b0000;
                endcase
            end

            default: alu_control = 4'b0000;
        endcase
    end

endmodule
