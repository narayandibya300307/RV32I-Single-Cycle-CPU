`timescale 1ns/1ps

module tb_instruction_memory;

    reg  [31:0] pc;
    wire [31:0] instruction;

    instruction_memory uut (
        .pc(pc),
        .instruction(instruction)
    );

    initial begin
        $dumpfile("imem_waveform.vcd");
        $dumpvars(0, tb_instruction_memory);

        pc = 32'h00000000;
        #10;
        $display("PC=%h | Instruction=%h", pc, instruction);

        pc = 32'h00000004;
        #10;
        $display("PC=%h | Instruction=%h", pc, instruction);

        pc = 32'h00000008;
        #10;
        $display("PC=%h | Instruction=%h", pc, instruction);

        pc = 32'h0000000C;
        #10;
        $display("PC=%h | Instruction=%h", pc, instruction);

        pc = 32'h00000010;
        #10;
        $display("PC=%h | Instruction=%h", pc, instruction);

        pc = 32'h00000020;
        #10;
        $display("PC=%h | Instruction=%h (default)", pc, instruction);

        $finish;
    end

endmodule
