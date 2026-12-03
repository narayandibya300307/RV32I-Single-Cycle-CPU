`timescale 1ns/1ps

module tb_register_file;

    reg clk;
    reg rst;

    reg [4:0] rs1;
    reg [4:0] rs2;
    wire [31:0] rd1;
    wire [31:0] rd2;

    reg [4:0] rd;
    reg [31:0] write_data;
    reg reg_write;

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

    // Clock generation
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("rf_waveform.vcd");
        $dumpvars(0, tb_register_file);

        rst = 1;
        reg_write = 0;
        rs1 = 0;
        rs2 = 0;
        rd = 0;
        write_data = 0;

        #10;
        rst = 0;

        // Write 100 into x1
        rd = 1;
        write_data = 100;
        reg_write = 1;
        #10;

        // Write 200 into x2
        rd = 2;
        write_data = 200;
        #10;

        // Read x1 and x2 simultaneously
        reg_write = 0;
        rs1 = 1;
        rs2 = 2;
        #10;
        $display("x1=%d | x2=%d", rd1, rd2);

        // Attempt to write into x0
        rd = 0;
        write_data = 999;
        reg_write = 1;
        #10;

        rs1 = 0;
        rs2 = 1;
        reg_write = 0;
        #10;
        $display("x0=%d | x1=%d", rd1, rd2);

        // Reset the register file
        rst = 1;
        #10;
        rst = 0;

        rs1 = 1;
        rs2 = 2;
        #10;
        $display("After reset: x1=%d | x2=%d", rd1, rd2);

        $finish;
    end

    // Monitor
    initial begin
        $monitor("Time=%0t | rst=%b | reg_write=%b | rd=%d | write_data=%d",
                 $time, rst, reg_write, rd, write_data);
    end

endmodule
