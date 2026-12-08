
`timescale 1ns/1ps

module tb_misaligned_access;

    reg clk;
    reg rst;
    reg [31:0] test_instruction;
    reg use_test_instruction;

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
        .illegal_instruction(illegal_instruction)
    );

    // Override instruction memory only during these tests
    wire [31:0] selected_instruction =
        use_test_instruction ? test_instruction :
                               uut.imem.instruction;

    // Feed the selected instruction into the CPU
    // The CPU instruction output is driven by its instruction memory,
    // so use a test-specific instruction memory override via force.

    always #5 clk = ~clk;

    task check_misaligned;
        input [31:0] test_instr;
        input [31:0] expected_address;
        input [255:0] test_name;
        begin
            @(negedge clk);
            force uut.instruction = test_instr;
            #1;
            $display("DEBUG: instr=%h funct3=%b mem_read=%b mem_write=%b address=%h misaligned=%b",
         uut.instruction, uut.instruction[14:12],
         uut.mem_read, uut.mem_write, alu_result,
         uut.misaligned_access);

            if (uut.misaligned_access !== 1'b1) begin
                $display("FAIL: %0s - misalignment not detected", test_name);
                errors = errors + 1;
            end
            else if (alu_result !== expected_address) begin
                $display("FAIL: %0s - address %h expected %h",
                         test_name, alu_result, expected_address);
                errors = errors + 1;
            end
            else begin
                $display("PASS: %0s", test_name);
            end

            release uut.instruction;
        end
    endtask
    task check_pc_hold;
        input [31:0] test_instr;
        input [255:0] test_name;
        reg [31:0] saved_pc;
        begin
            @(negedge clk);
            force uut.instruction = test_instr;
            #1;
            saved_pc = pc;

            @(posedge clk);
            #1;

            if (pc !== saved_pc) begin
                $display("FAIL: %0s - PC changed from %h to %h",
                         test_name, saved_pc, pc);
                errors = errors + 1;
            end
            else begin
                $display("PASS: %0s - PC held at %h",
                         test_name, pc);
            end

            release uut.instruction;
        end
    endtask

    task check_store_suppressed;
        reg [31:0] saved_memory;
        begin
            @(negedge clk);
            force uut.instruction = 32'h0020A023; // SW x2, 0(x1)
            #1;
            saved_memory = uut.dmem.memory[0];

            @(posedge clk);
            #1;

            if (uut.dmem.memory[0] !== saved_memory) begin
                $display("FAIL: Misaligned SW modified memory!");
                errors = errors + 1;
            end
            else begin
                $display("PASS: Misaligned SW did not modify memory");
            end

            release uut.instruction;
        end
    endtask
    task check_load_suppressed;
        reg [31:0] saved_register;
        begin
            @(negedge clk);
            force uut.instruction = 32'h00109103; // LH x2, 1(x1)
            #1;
            saved_register = uut.rf.registers[2];

            @(posedge clk);
            #1;

            if (uut.rf.registers[2] !== saved_register) begin
                $display("FAIL: Misaligned LH modified x2!");
                errors = errors + 1;
            end
            else begin
                $display("PASS: Misaligned LH did not modify x2");
            end

            release uut.instruction;
        end
    endtask
    initial begin
        clk = 0;
        rst = 1;
        errors = 0;
        test_instruction = 32'h00000013;
        use_test_instruction = 0;

        repeat (2) @(negedge clk);
        rst = 0;
        // Initialize memory and register values for protection checks
        uut.dmem.memory[0] = 32'hAABBCCDD;
        uut.rf.registers[2] = 32'h12345678;
        // Set x1 to address 1
        uut.rf.registers[1] = 32'd1;
        // LH x2, 0(x1): odd address
check_misaligned(32'h00109103, 32'd11, "Misaligned LH");
        // SH x2, 0(x1): odd address
        check_store_suppressed();
        check_load_suppressed();
check_misaligned(32'h002090A3, 32'd11, "Misaligned SH");
        // Set x1 to address 2
        uut.rf.registers[1] = 32'd2;

        // LW x2, 0(x1): address not divisible by 4
        check_misaligned(32'h0000A103, 32'd2, "Misaligned LW");

        // SW x2, 0(x1): address not divisible by 4
        check_misaligned(32'h0020A023, 32'd2, "Misaligned SW");
        check_pc_hold(32'h00109103, "Misaligned LH PC hold");
        if (errors == 0)
            $display("ALL MISALIGNED ACCESS TESTS PASSED!");
        else
            $display("MISALIGNED ACCESS TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
