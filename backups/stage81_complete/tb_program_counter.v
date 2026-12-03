`timescale 1ns/1ps

module tb_program_counter;

    reg clk;
    reg rst;
    reg [31:0] next_pc;
    wire [31:0] pc;

    integer errors;

    program_counter uut (
        .clk(clk),
        .rst(rst),
        .next_pc(next_pc),
        .pc(pc)
    );

    always #5 clk = ~clk;

    task check_pc;
        input [31:0] expected;
        input [8*40-1:0] test_name;
        begin
            #1;
            if (pc !== expected) begin
                $display("FAIL: %0s Expected=%h Actual=%h",
                         test_name, expected, pc);
                errors = errors + 1;
            end
            else
                $display("PASS: %0s", test_name);
        end
    endtask

    initial begin
        $dumpfile("pc_waveform.vcd");
        $dumpvars(0, tb_program_counter);

        clk = 0;
        rst = 1;
        next_pc = 0;
        errors = 0;

        // Test 1: Initial reset
        @(posedge clk);
        #1;
        check_pc(32'd0, "Initial reset");
        rst = 0;

        // Test 2: Sequential progression
        @(negedge clk);
        next_pc = 4;
        @(posedge clk);
        check_pc(32'd4, "Sequential PC 4");

        @(negedge clk);
        next_pc = 8;
        @(posedge clk);
        check_pc(32'd8, "Sequential PC 8");

        @(negedge clk);
        next_pc = 12;
        @(posedge clk);
        check_pc(32'd12, "Sequential PC 12");

        // Test 3: Jump target
        @(negedge clk);
        next_pc = 100;
        @(posedge clk);
        check_pc(32'd100, "Jump to 100");

        // Test 4: Continue from jump target
        @(negedge clk);
        next_pc = 104;
        @(posedge clk);
        check_pc(32'd104, "Continue at 104");

        // Test 5: Large address
        @(negedge clk);
        next_pc = 32'h80000000;
        @(posedge clk);
        check_pc(32'h80000000, "High address");

        // Test 6: Reset again
        @(negedge clk);
        rst = 1;
        @(posedge clk);
        #1;
        check_pc(32'd0, "Reset after execution");
        rst = 0;

        $display("--------------------------------");
        if (errors == 0)
            $display("ALL PROGRAM COUNTER TESTS PASSED!");
        else
            $display("PROGRAM COUNTER TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
