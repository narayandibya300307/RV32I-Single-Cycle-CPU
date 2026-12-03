`timescale 1ns/1ps

module tb_program_counter;

    reg clk;
    reg rst;
    reg [31:0] next_pc;
    wire [31:0] pc;

    program_counter uut (
        .clk(clk),
        .rst(rst),
        .next_pc(next_pc),
        .pc(pc)
    );

    // Clock generation
    always #5 clk = ~clk;

    initial begin
        $dumpfile("pc_waveform.vcd");
        $dumpvars(0, tb_program_counter);

        clk = 0;
        rst = 1;
        next_pc = 0;

        // Reset
        #10;
        rst = 0;

        // Sequential execution
        next_pc = 4;
        #10;
        $display("PC = %d (expected 4)", pc);

        next_pc = 8;
        #10;
        $display("PC = %d (expected 8)", pc);

        next_pc = 12;
        #10;
        $display("PC = %d (expected 12)", pc);

        // Jump to address 100
        next_pc = 100;
        #10;
        $display("PC = %d (expected 100)", pc);

        // Continue from new address
        next_pc = 104;
        #10;
        $display("PC = %d (expected 104)", pc);

        // Reset again
        rst = 1;
        #10;
        $display("PC after reset = %d (expected 0)", pc);

        $finish;
    end

endmodule
