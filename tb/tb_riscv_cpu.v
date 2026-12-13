
`timescale 1ns/1ps

module tb_riscv_cpu;

    reg clk;
    reg rst;

    wire [31:0] pc;
    wire [31:0] instruction;
    wire [31:0] operand1;
    wire [31:0] operand2;
    wire [31:0] alu_result;
   wire illegal_instruction;

    integer errors;

    riscv_cpu uut (
        .clk(clk),
        .rst(rst),
        .pc(pc),
        .instruction(instruction),
        .operand1(operand1),
        .operand2(operand2),
        .alu_result(alu_result),
        .illegal_instruction(illegal_instruction)    );

    always #5 clk = ~clk;

    task check_register;
        input [4:0] register_number;
        input [31:0] expected;
        begin
            if (uut.rf.registers[register_number] !== expected) begin
                $display("FAIL: x%0d Expected=%h Actual=%h",
                         register_number, expected,
                         uut.rf.registers[register_number]);
                errors = errors + 1;
            end
            else begin
                $display("PASS: x%0d = %h",
                         register_number,
                         uut.rf.registers[register_number]);
            end
        end
    endtask

    initial begin
        clk = 0;
        rst = 1;
        errors = 0;
            $dumpfile("build/sim/cpu_waveform.vcd");
    $dumpvars(0, tb_riscv_cpu);

        // Hold reset, then release on falling edge
        repeat (2) @(negedge clk);
        rst = 0;

        // Execute seven instructions
        repeat (36) @(posedge clk);
        #1;

        // Verify register results
        check_register(1, 32'd10);
        check_register(2, 32'd6);
        check_register(3, 32'd16);
        check_register(4, 32'd4);
        check_register(5, 32'd2);
        check_register(6, 32'd14);
        check_register(7, 32'd12);
        check_register(8, 32'd1);
        check_register(9, 32'd0);
        check_register(10, 32'hFFFFFFFF);
        check_register(11, 32'd1);
        check_register(12, 32'd0);
        check_register(13, 32'd1);
check_register(15, 32'd2);
check_register(16, 32'd5);
check_register(17, 32'hFFFFFFFF);
check_register(18, 32'd16);
check_register(19, 32'd5);
check_register(20, 32'hFFFFFFFF);
check_register(21, 32'd16);
check_register(22, 32'd0);
check_register(23, 32'd42);
check_register(24, 32'h00000094);
check_register(25, 32'd0);
check_register(26, 32'h00000094);

check_register(27, 32'h000000AD);
check_register(28, 32'h000000A4);
check_register(29, 32'd0);
check_register(30, 32'h000000A4);
check_register(31, 32'd42);

if (uut.dmem.memory[0] !== 32'd16) begin
    $display("FAIL: Memory[0] Expected=00000010 Actual=%h",
             uut.dmem.memory[0]);
    errors = errors + 1;
end
else begin
    $display("PASS: Memory[0] = %h", uut.dmem.memory[0]);
end
        // Verify next PC
        if (pc !== 32'h000000B4) begin
            $display("FAIL: PC Expected=0000001C Actual=%h", pc);
            errors = errors + 1;
        end
        else begin
            $display("PASS: PC = %h", pc);
        end
        

                // Verify illegal instruction detection
        if (illegal_instruction !== 1'b1) begin
            $display("FAIL: Illegal instruction not detected");
            errors = errors + 1;
        end
        else begin
            $display("PASS: Illegal instruction detected");
        end
                // Verify illegal instruction cannot modify registers
        if (uut.rf.registers[31] !== 32'd42) begin
            $display("FAIL: x31 modified by illegal instruction");
            errors = errors + 1;
        end
        else begin
            $display("PASS: Register protection");
        end

        // Verify illegal instruction cannot modify data memory
        if (uut.dmem.memory[0] !== 32'd16) begin
            $display("FAIL: Memory modified by illegal instruction");
            errors = errors + 1;
        end
        else begin
            $display("PASS: Memory protection");
        end

                // Verify PC remains stopped on illegal instruction
        repeat (3) @(posedge clk);
        #1;

        if (pc !== 32'h000000B4) begin
            $display("FAIL: PC moved after illegal instruction: %h", pc);
            errors = errors + 1;
        end
        else begin
            $display("PASS: PC held at illegal instruction address");
        end

        $display("--------------------------------");

        if (errors == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
