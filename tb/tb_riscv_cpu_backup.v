`timescale 1ns/1ps

module tb_riscv_cpu;

    reg clk;
    reg rst;

    wire [31:0] pc;
    wire [31:0] instruction;
    wire [31:0] operand1;
    wire [31:0] operand2;
    wire [31:0] alu_result;

    integer errors;

    riscv_cpu uut (
        .clk(clk),
        .rst(rst),
        .pc(pc),
        .instruction(instruction),
        .operand1(operand1),
        .operand2(operand2),
        .alu_result(alu_result)
    );

    always #5 clk = ~clk;

    // Automatic result checker
    task check_result;
        input [31:0] expected_pc;
        input [31:0] expected_result;

        begin
            if (pc !== expected_pc ||
                alu_result !== expected_result) begin

                $display("FAIL: PC=%h Expected PC=%h | ALU=%h Expected ALU=%h",
                         pc, expected_pc, alu_result, expected_result);
                errors = errors + 1;

            end else begin

                $display("PASS: PC=%h | ALU Result=%h",
                         pc, alu_result);

            end
        end
    endtask

    initial begin
        clk = 0;
        rst = 1;
        errors = 0;

        #10;
        rst = 0;

        #1;
        check_result(32'h00000000, 32'h00000008);

        @(posedge clk);
        #1;
        check_result(32'h00000004, 32'h00000010);

        @(posedge clk);
        #1;
        check_result(32'h00000008, 32'h00000004);

        @(posedge clk);
        #1;
        check_result(32'h0000000C, 32'h00000004);

        $display("--------------------------------");
        if (errors == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
