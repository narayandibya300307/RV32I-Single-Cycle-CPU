`timescale 1ns/1ps

module tb_alu_control;

    reg [1:0] alu_op;
    reg [6:0] opcode;
    reg [2:0] funct3;
    reg [6:0] funct7;

    wire [3:0] alu_control;
    integer errors;

    alu_control uut (
        .alu_op(alu_op),
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .alu_control(alu_control)
    );

    task check_result;
        input [3:0] expected;
        input [8*40-1:0] test_name;

        begin
            #1;
            if (alu_control !== expected) begin
                $display("FAIL: %0s | Expected=%b Actual=%b",
                         test_name, expected, alu_control);
                errors = errors + 1;
            end
            else begin
                $display("PASS: %0s", test_name);
            end
        end
    endtask

    initial begin
        errors = 0;
        alu_op = 2'b10;

        // Valid R-type SLL
        opcode = 7'b0110011;
        funct3 = 3'b001;
        funct7 = 7'b0000000;
        check_result(4'b0110, "Valid SLL");

        // Invalid R-type SLL
        funct7 = 7'b0000001;
        check_result(4'b0000, "Invalid SLL");

        // Valid I-type SLLI
        opcode = 7'b0010011;
        funct7 = 7'b0000000;
        check_result(4'b0110, "Valid SLLI");

        // Valid R-type SRL
        opcode = 7'b0110011;
        funct3 = 3'b101;
        funct7 = 7'b0000000;
        check_result(4'b0111, "Valid SRL");

        // Valid R-type SRA
        funct7 = 7'b0100000;
        check_result(4'b1000, "Valid SRA");

        // Valid I-type SRAI
        opcode = 7'b0010011;
        check_result(4'b1000, "Valid SRAI");

        // Invalid SRA upper bits
        funct7 = 7'b0100001;
        check_result(4'b0000, "Invalid SRA");

        // Invalid opcode
        opcode = 7'b0000011;
        funct7 = 7'b0000000;
        check_result(4'b0000, "Invalid shift opcode");
        
                // Valid R-type SLTU
        opcode = 7'b0110011;
        alu_op = 2'b10;
        funct3 = 3'b011;
        funct7 = 7'b0000000;
        check_result(4'b1001, "Valid SLTU");

        // Valid I-type SLTIU
        opcode = 7'b0010011;
        check_result(4'b1001, "Valid SLTIU");
        $display("-----------------------------");

        if (errors == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
