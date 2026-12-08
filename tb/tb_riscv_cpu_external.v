`timescale 1ns/1ps

module tb_riscv_cpu_external;

    reg clk;
    reg rst;

    wire [31:0] pc;
    wire [31:0] instruction;
    wire [31:0] operand1;
    wire [31:0] operand2;
    wire [31:0] alu_result;
    wire illegal_instruction;

    riscv_cpu_external dut (
        .clk(clk),
        .rst(rst),
        .pc(pc),
        .instruction(instruction),
        .operand1(operand1),
        .operand2(operand2),
        .alu_result(alu_result),
        .illegal_instruction(illegal_instruction)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 1;

        #20;
        rst = 0;

        // Execute the program
        repeat (12) @(posedge clk);
        #1;

        $display("--------------------------------");
        $display("External Assembly CPU Test");

        if (dut.rf.registers[1] !== 32'd10)
            $fatal(1, "FAIL: x1 = %h", dut.rf.registers[1]);
        $display("PASS: x1 = %0d", dut.rf.registers[1]);

        if (dut.rf.registers[2] !== 32'd20)
            $fatal(1, "FAIL: x2 = %h", dut.rf.registers[2]);
        $display("PASS: x2 = %0d", dut.rf.registers[2]);

        if (dut.rf.registers[3] !== 32'd30)
            $fatal(1, "FAIL: x3 = %h", dut.rf.registers[3]);
        $display("PASS: x3 = %0d", dut.rf.registers[3]);

        if (dut.rf.registers[4] !== 32'd10)
            $fatal(1, "FAIL: x4 = %h", dut.rf.registers[4]);
        $display("PASS: x4 = %0d", dut.rf.registers[4]);
        if (dut.rf.registers[5] !== 32'h12345000)
            $fatal(1, "FAIL: LUI x5 = %h", dut.rf.registers[5]);
        $display("PASS: LUI x5 = %h", dut.rf.registers[5]);

        if (dut.rf.registers[6] !== 32'h00001014)
            $fatal(1, "FAIL: AUIPC x6 = %h", dut.rf.registers[6]);
        $display("PASS: AUIPC x6 = %h", dut.rf.registers[6]);

        if (dut.rf.registers[7] !== 32'd30)
            $fatal(1, "FAIL: LW x7 = %h", dut.rf.registers[7]);
        $display("PASS: LW x7 = %0d", dut.rf.registers[7]);

        if (pc !== 32'h00000020)
            $fatal(1, "FAIL: PC = %h", pc);
        $display("PASS: PC remains at loop address 0x20");

        if (illegal_instruction !== 1'b0)
            $fatal(1, "FAIL: Unexpected illegal instruction");

        $display("ALL EXTERNAL CPU TESTS PASSED!");
        $display("--------------------------------");

        $finish;
    end

endmodule
