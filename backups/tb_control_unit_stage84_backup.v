`timescale 1ns/1ps

module tb_control_unit;

    reg [6:0] opcode;
    reg [2:0] funct3;
    reg [6:0] funct7;
    wire reg_write;
    wire mem_read;
    wire mem_write;
    wire branch;
    wire alu_src;
    wire mem_to_reg;
    wire [1:0] alu_op;
    wire illegal_instruction;

    integer errors;

    control_unit uut (
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),    
        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .branch(branch),
        .alu_src(alu_src),
        .mem_to_reg(mem_to_reg),
        .alu_op(alu_op),
        .illegal_instruction(illegal_instruction)
    );
    task check_instruction;
        input [6:0] test_opcode;
        input [2:0] test_funct3;
        input [6:0] test_funct7;
        input expected_illegal;
        input [8*40-1:0] test_name;
        begin
            opcode = test_opcode;
            funct3 = test_funct3;
            funct7 = test_funct7;
            #1;

            if (illegal_instruction !== expected_illegal) begin
                $display("FAIL: %0s Expected illegal=%b Actual=%b",
                         test_name, expected_illegal, illegal_instruction);
                errors = errors + 1;
            end
            else begin
                $display("PASS: %0s | illegal_instruction=%b",
                         test_name, illegal_instruction);
            end
        end
    endtask
    initial begin
        errors = 0;
        opcode = 0;
        funct3 = 0;
        funct7 = 0;
        // Supported instructions
        check_instruction(7'b0110011, 3'b000, 7'b0000000, 0, "R-type ADD");
        check_instruction(7'b0010011, 3'b000, 7'b0000000, 0, "ADDI");
        check_instruction(7'b0000011, 3'b010, 7'b0000000, 0, "LW");
        check_instruction(7'b0100011, 3'b010, 7'b0000000, 0, "SW");
        check_instruction(7'b1100011, 3'b000, 7'b0000000, 0, "BEQ");
        check_instruction(7'b1101111, 3'b000, 7'b0000000, 0, "JAL");
        check_instruction(7'b1100111, 3'b000, 7'b0000000, 0, "JALR");

        // Unsupported opcodes
        check_instruction(7'b1111111, 3'b000, 7'b0000000, 1, "Unsupported opcode");
        check_instruction(7'b0000000, 3'b000, 7'b0000000, 1, "Zero opcode");
        check_instruction(7'b1010101, 3'b000, 7'b0000000, 1, "Unknown opcode");

        // Invalid instruction encodings
        check_instruction(7'b0110011, 3'b000, 7'b0000001, 1, "Invalid R-type ADD");
        check_instruction(7'b0110011, 3'b001, 7'b0100000, 1, "Invalid SLL encoding");
        check_instruction(7'b0010011, 3'b001, 7'b0100000, 1, "Invalid SLLI encoding");
        check_instruction(7'b0010011, 3'b101, 7'b0000001, 1, "Invalid shift immediate");
        check_instruction(7'b0000011, 3'b000, 7'b0000000, 1, "Invalid LOAD funct3");
        check_instruction(7'b0100011, 3'b001, 7'b0000000, 1, "Invalid STORE funct3");
        check_instruction(7'b1100011, 3'b010, 7'b0000000, 1, "Invalid BRANCH funct3");
        check_instruction(7'b1100111, 3'b001, 7'b0000000, 1, "Invalid JALR funct3");

        $display("--------------------------------");

        if (errors == 0)
            $display("ALL CONTROL UNIT TESTS PASSED!");
        else
            $display("CONTROL UNIT TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
