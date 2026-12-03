`timescale 1ns/1ps

module tb_instruction_memory_external;

    reg  [31:0] pc;
    wire [31:0] instruction;

    instruction_memory_external uut (
        .pc(pc),
        .instruction(instruction)
    );

    initial begin
        $display("Testing external instruction memory...");

        pc = 32'h00000000; #10;
        if (instruction !== 32'h00a00093)
            $fatal(1, "FAIL at PC 0x00: %h", instruction);
        $display("PASS: ADDI x1, x0, 10");

        pc = 32'h00000004; #10;
        if (instruction !== 32'h01400113)
            $fatal(1, "FAIL at PC 0x04: %h", instruction);
        $display("PASS: ADDI x2, x0, 20");

        pc = 32'h00000008; #10;
        if (instruction !== 32'h002081b3)
            $fatal(1, "FAIL at PC 0x08: %h", instruction);
        $display("PASS: ADD x3, x1, x2");

        pc = 32'h0000000C; #10;
        if (instruction !== 32'h40110233)
            $fatal(1, "FAIL at PC 0x0C: %h", instruction);
        $display("PASS: SUB x4, x2, x1");

        pc = 32'h00000010; #10;
        if (instruction !== 32'h0000006f)
            $fatal(1, "FAIL at PC 0x10: %h", instruction);
        $display("PASS: JAL x0, 0");

        $display("ALL EXTERNAL INSTRUCTION MEMORY TESTS PASSED!");
        $finish;
    end

endmodule
