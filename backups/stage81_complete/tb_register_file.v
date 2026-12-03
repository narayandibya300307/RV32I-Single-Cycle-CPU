`timescale 1ns/1ps

module tb_register_file;

    reg clk;
    reg rst;
    reg [4:0] rs1, rs2;
    wire [31:0] rd1, rd2;

    reg [4:0] rd;
    reg [31:0] write_data;
    reg reg_write;

    integer errors;

    register_file uut (
        .clk(clk),
        .rst(rst),
        .rs1(rs1),
        .rs2(rs2),
        .rd1(rd1),
        .rd2(rd2),
        .rd(rd),
        .write_data(write_data),
        .reg_write(reg_write)
    );

    always #5 clk = ~clk;

    task check_read1;
        input [31:0] expected;
        begin
            #1;
            if (rd1 !== expected) begin
                $display("FAIL: Read Expected=%h Actual=%h",
                         expected, rd1);
                errors = errors + 1;
            end
            else
                $display("PASS: Read = %h", rd1);
        end
    endtask

    task check_read2;
        input [31:0] expected;
        begin
            #1;
            if (rd2 !== expected) begin
                $display("FAIL: Read Expected=%h Actual=%h",
                         expected, rd2);
                errors = errors + 1;
            end
            else
                $display("PASS: Read = %h", rd2);
        end
    endtask

    initial begin
        clk = 0;
        rst = 1;
        reg_write = 0;
        rs1 = 0;
        rs2 = 0;
        rd = 0;
        write_data = 0;
        errors = 0;

        // Reset register file
        @(posedge clk);
        #1;
        rst = 0;

        // Test 1: Write x1
        @(negedge clk);
        rd = 1;
        write_data = 100;
        reg_write = 1;
        @(posedge clk);
        #1;
        reg_write = 0;

        rs1 = 1;
        check_read1(32'd100);

        // Test 2: Write x2
        @(negedge clk);
        rd = 2;
        write_data = 200;
        reg_write = 1;
        @(posedge clk);
        #1;
        reg_write = 0;

        rs1 = 1;
        rs2 = 2;
        check_read1(32'd100);
        check_read2(32'd200);

        // Test 3: Attempt to write x0
        @(negedge clk);
        rd = 0;
        write_data = 999;
        reg_write = 1;
        @(posedge clk);
        #1;
        reg_write = 0;

        rs1 = 0;
        check_read1(32'd0);

        // Test 4: Verify x1 remains unchanged
        rs1 = 1;
        check_read1(32'd100);

        // Test 5: Reset all registers
        @(negedge clk);
        rst = 1;
        @(posedge clk);
        #1;
        rst = 0;

        rs1 = 1;
        rs2 = 2;
        check_read1(32'd0);
        check_read2(32'd0);

        // Final result
        $display("--------------------------------");
        if (errors == 0)
            $display("ALL REGISTER FILE TESTS PASSED!");
        else
            $display("REGISTER FILE TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
