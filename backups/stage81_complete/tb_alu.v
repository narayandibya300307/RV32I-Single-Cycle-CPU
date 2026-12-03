
`timescale 1ns/1ps

module tb_alu;

    reg [31:0] operand_a;
    reg [31:0] operand_b;
    reg [3:0] alu_control;

    wire [31:0] result;
    wire zero;

    integer errors;

    alu uut (
        .operand_a(operand_a),
        .operand_b(operand_b),
        .alu_control(alu_control),
        .result(result),
        .zero(zero)
    );

    task check_result;
        input [31:0] expected;
        input expected_zero;
        input [8*40-1:0] test_name;

        begin
            #1;
            if (result !== expected || zero !== expected_zero) begin
                $display("FAIL: %0s | Expected=%h Actual=%h | Zero=%b",
                         test_name, expected, result, zero);
                errors = errors + 1;
            end
            else begin
                $display("PASS: %0s", test_name);
            end
        end
    endtask

    initial begin
        errors = 0;

        // ADD overflow: 0x7FFFFFFF + 1 = 0x80000000
        operand_a = 32'h7FFFFFFF;
        operand_b = 32'd1;
        alu_control = 4'b0000;
        check_result(32'h80000000, 1'b0, "ADD overflow");

        // SUB overflow: 0x80000000 - 1 = 0x7FFFFFFF
        operand_a = 32'h80000000;
        operand_b = 32'd1;
        alu_control = 4'b0001;
        check_result(32'h7FFFFFFF, 1'b0, "SUB overflow");

        // Signed comparison: -1 < 1
        operand_a = 32'hFFFFFFFF;
        operand_b = 32'd1;
        alu_control = 4'b0101;
        check_result(32'd1, 1'b0, "SLT negative");

        // Unsigned comparison: 0xFFFFFFFF > 1
        alu_control = 4'b1001;
        check_result(32'd0, 1'b1, "SLTU unsigned");

        // Shift left by zero
        operand_a = 32'h80000001;
        operand_b = 32'd0;
        alu_control = 4'b0110;
        check_result(32'h80000001, 1'b0, "SLL by zero");

        // Shift left by 31
        operand_a = 32'd1;
        operand_b = 32'd31;
        check_result(32'h80000000, 1'b0, "SLL by 31");

        // Logical right shift by 31
        operand_a = 32'h80000000;
        operand_b = 32'd31;
        alu_control = 4'b0111;
        check_result(32'd1, 1'b0, "SRL by 31");

        // Arithmetic right shift negative number
        operand_a = 32'hFFFFFFF8;
        operand_b = 32'd1;
        alu_control = 4'b1000;
        check_result(32'hFFFFFFFC, 1'b0, "SRA negative");

        // Arithmetic right shift by 31
        operand_a = 32'h80000000;
        operand_b = 32'd31;
        check_result(32'hFFFFFFFF, 1'b0, "SRA by 31");

        // Zero flag
        operand_a = 32'd5;
        operand_b = 32'd5;
        alu_control = 4'b0001;
        check_result(32'd0, 1'b1, "Zero flag");


                // Additional boundary tests

        // ADD with zero
        operand_a = 32'h12345678;
        operand_b = 32'd0;
        alu_control = 4'b0000;
        check_result(32'h12345678, 1'b0, "ADD with zero");

        // SUB equal operands
        operand_a = 32'hABCDEF12;
        operand_b = 32'hABCDEF12;
        alu_control = 4'b0001;
        check_result(32'd0, 1'b1, "SUB equal operands");

        // SLT: minimum signed integer < maximum signed integer
        operand_a = 32'h80000000;
        operand_b = 32'h7FFFFFFF;
        alu_control = 4'b0101;
        check_result(32'd1, 1'b0, "SLT signed boundaries");

        // SLTU: maximum unsigned integer > zero
        operand_a = 32'hFFFFFFFF;
        operand_b = 32'd0;
        alu_control = 4'b1001;
        check_result(32'd0, 1'b1, "SLTU unsigned boundaries");

        // SLL: shift amount 32 uses lower 5 bits (zero)
        operand_a = 32'h12345678;
        operand_b = 32'd32;
        alu_control = 4'b0110;
        check_result(32'h12345678, 1'b0, "SLL amount 32");

        // SRL: shift amount 33 uses lower 5 bits (one)
        operand_a = 32'h80000000;
        operand_b = 32'd33;
        alu_control = 4'b0111;
        check_result(32'h40000000, 1'b0, "SRL amount 33");

        // Invalid ALU control
        operand_a = 32'd10;
        operand_b = 32'd5;
        alu_control = 4'b1111;
        check_result(32'd0, 1'b1, "Invalid ALU control");

        $display("--------------------------------");

        if (errors == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
