`timescale 1ns/1ps

module tb_control_unit;

    reg [6:0] opcode;

    wire reg_write;
    wire mem_read;
    wire mem_write;
    wire branch;
    wire alu_src;
    wire mem_to_reg;
    wire [1:0] alu_op;

    control_unit uut (
        .opcode(opcode),
        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .branch(branch),
        .alu_src(alu_src),
        .mem_to_reg(mem_to_reg),
        .alu_op(alu_op)
    );

    task display_signals;
        begin
            $display("opcode=%b | reg_write=%b | mem_read=%b | mem_write=%b | branch=%b | alu_src=%b | mem_to_reg=%b | alu_op=%b",
                     opcode, reg_write, mem_read, mem_write, branch,
                     alu_src, mem_to_reg, alu_op);
        end
    endtask

    initial begin
        $dumpfile("control_unit_waveform.vcd");
        $dumpvars(0, tb_control_unit);

        // R-type
        opcode = 7'b0110011;
        #10;
        $display("R-type:");
        display_signals();

        // I-type ADDI
        opcode = 7'b0010011;
        #10;
        $display("ADDI:");
        display_signals();

        // Load LW
        opcode = 7'b0000011;
        #10;
        $display("LW:");
        display_signals();

        // Store SW
        opcode = 7'b0100011;
        #10;
        $display("SW:");
        display_signals();

        // Branch BEQ
        opcode = 7'b1100011;
        #10;
        $display("BEQ:");
        display_signals();

        // Unsupported opcode
        opcode = 7'b1111111;
        #10;
        $display("Unsupported:");
        display_signals();

        $finish;
    end

endmodule
