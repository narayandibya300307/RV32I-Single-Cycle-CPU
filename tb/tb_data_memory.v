`timescale 1ns/1ps

module tb_data_memory;

    reg clk;
    reg rst;
    reg mem_read;
    reg mem_write;
    reg [31:0] address;
    reg [31:0] write_data;
    reg [2:0] funct3;
    wire [31:0] read_data;

    integer errors;

    data_memory uut (
        .clk(clk),
        .funct3(funct3),
        .rst(rst),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .address(address),
        .write_data(write_data),
        .read_data(read_data)
    );

    always #5 clk = ~clk;

    task write_word;
        input [31:0] addr;
        input [31:0] data;
        begin
            @(negedge clk);
            address = addr;
            write_data = data;
            mem_write = 1;
            @(posedge clk);
            #1;
            mem_write = 0;
        end
    endtask

    task check_read;
        input [31:0] addr;
        input [31:0] expected;
        input [8*40-1:0] test_name;
        begin
            address = addr;
            mem_read = 1;
            #1;
            if (read_data !== expected) begin
                $display("FAIL: %0s Expected=%h Actual=%h",
                         test_name, expected, read_data);
                errors = errors + 1;
            end
            else
                $display("PASS: %0s", test_name);
        end
    endtask

    task write_access;
        input [31:0] addr;
        input [31:0] data;
        input [2:0] access_funct3;
        begin
            @(negedge clk);
            address = addr;
            write_data = data;
            funct3 = access_funct3;
            mem_write = 1;
            @(posedge clk);
            #1;
            mem_write = 0;
        end
    endtask

    task check_access;
        input [31:0] addr;
        input [31:0] expected;
        input [2:0] access_funct3;
        input [8*40-1:0] test_name;
        begin
            address = addr;
            funct3 = access_funct3;
            mem_read = 1;
            #1;
            if (read_data !== expected) begin
                $display("FAIL: %0s Expected=%h Actual=%h",
                         test_name, expected, read_data);
                errors = errors + 1;
            end
            else
                $display("PASS: %0s", test_name);
        end
    endtask

    initial begin
        $dumpfile("data_memory_waveform.vcd");
        $dumpvars(0, tb_data_memory);
        funct3 = 3'b010;
        clk = 0;
        rst = 1;
        mem_read = 0;
        mem_write = 0;
        address = 0;
        write_data = 0;
        errors = 0;

        // Initial reset
        @(posedge clk);
        #1;
        rst = 0;

        // Test 1: Write and read address 0
        write_word(32'd0, 32'd100);
        check_read(32'd0, 32'd100, "Address 0");

        // Test 2: Write and read address 4
        write_word(32'd4, 32'd200);
        check_read(32'd4, 32'd200, "Address 4");

        // Test 3: Highest valid word address
        write_word(32'd1020, 32'hABCDEF12);
        check_read(32'd1020, 32'hABCDEF12, "Highest address 1020");

        // Test 4: Verify address 0 remains unchanged
        check_read(32'd0, 32'd100, "Address 0 unchanged");

        // Test 5: Verify address 4 remains unchanged
        check_read(32'd4, 32'd200, "Address 4 unchanged");

        // Test 6: Reads disabled
        mem_read = 0;
        #1;
        if (read_data !== 32'd0) begin
            $display("FAIL: Read disabled Expected=00000000 Actual=%h",
                     read_data);
            errors = errors + 1;
        end
        else
            $display("PASS: Read disabled");

        // Test 7: Reset memory
        @(negedge clk);
        rst = 1;
        @(posedge clk);
        #1;
        rst = 0;

        check_read(32'd0, 32'd0, "Reset address 0");
        check_read(32'd4, 32'd0, "Reset address 4");
        check_read(32'd1020, 32'd0, "Reset highest address");
        // Test 8: Byte and halfword operations
        write_word(32'd0, 32'h80FF7F01);

        // Signed byte loads (LB)
        check_access(32'd0, 32'h00000001, 3'b000, "LB byte 0");
        check_access(32'd1, 32'h0000007F, 3'b000, "LB byte 1");
        check_access(32'd2, 32'hFFFFFFFF, 3'b000, "LB byte 2 signed");
        check_access(32'd3, 32'hFFFFFF80, 3'b000, "LB byte 3 signed");

        // Unsigned byte loads (LBU)
        check_access(32'd2, 32'h000000FF, 3'b100, "LBU byte 2");
        check_access(32'd3, 32'h00000080, 3'b100, "LBU byte 3");

        // Signed halfword loads (LH)
        check_access(32'd0, 32'h00007F01, 3'b001, "LH lower half");
        check_access(32'd2, 32'hFFFF80FF, 3'b001, "LH upper half signed");

        // Unsigned halfword load (LHU)
        check_access(32'd2, 32'h000080FF, 3'b101, "LHU upper half");

        // Store byte (SB): replace byte 1 with AA
        write_access(32'd1, 32'h000000AA, 3'b000);
        check_access(32'd0, 32'h80FFAA01, 3'b010, "SB updates one byte");

        // Store halfword (SH): replace upper half with 1234
        write_access(32'd2, 32'h00001234, 3'b001);
        check_access(32'd0, 32'h1234AA01, 3'b010, "SH updates upper half");

        // Final result
        $display("--------------------------------");
        if (errors == 0)
            $display("ALL DATA MEMORY TESTS PASSED!");
        else
            $display("DATA MEMORY TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
