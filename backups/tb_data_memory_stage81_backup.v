`timescale 1ns/1ps

module tb_data_memory;

    reg clk;
    reg rst;
    reg mem_read;
    reg mem_write;
    reg [31:0] address;
    reg [31:0] write_data;
    wire [31:0] read_data;

    data_memory uut (
        .clk(clk),
        .rst(rst),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .address(address),
        .write_data(write_data),
        .read_data(read_data)
    );

    // Clock generation
    always #5 clk = ~clk;

    initial begin
        $dumpfile("data_memory_waveform.vcd");
        $dumpvars(0, tb_data_memory);

        clk = 0;
        rst = 1;
        mem_read = 0;
        mem_write = 0;
        address = 0;
        write_data = 0;

        // Reset memory
        #10;
        rst = 0;

        // Write 100 to address 0
        address = 32'd0;
        write_data = 32'd100;
        mem_write = 1;
        #10;
        mem_write = 0;

        // Read address 0
        mem_read = 1;
        #5;
        $display("Address 0: read_data = %d", read_data);

        // Write 200 to address 4
        mem_read = 0;
        address = 32'd4;
        write_data = 32'd200;
        mem_write = 1;
        #10;
        mem_write = 0;

        // Read address 4
        mem_read = 1;
        #5;
        $display("Address 4: read_data = %d", read_data);

        // Read address 0 again
        address = 32'd0;
        #5;
        $display("Address 0 again: read_data = %d", read_data);

        // Reset memory again
        mem_read = 0;
        rst = 1;
        #10;
        rst = 0;

        // Read address 0 after reset
        mem_read = 1;
        address = 32'd0;
        #5;
        $display("After reset: address 0 = %d", read_data);

        $finish;
    end

endmodule
