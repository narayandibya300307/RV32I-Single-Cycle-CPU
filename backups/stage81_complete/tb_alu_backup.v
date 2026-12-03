`timescale 1ns/1ps

module tb_alu;

    reg [31:0] operand_a;
    reg [31:0] operand_b;
    reg [3:0] alu_control;

    wire [31:0] result;
    wire zero;

    alu uut (
        .operand_a(operand_a),
        .operand_b(operand_b),
        .alu_control(alu_control),
        .result(result),
        .zero(zero)
    );

    initial begin
        $dumpfile("alu_waveform.vcd");
        $dumpvars(0, tb_alu);

        // ADD: 10 + 5 = 15
        operand_a = 10;
        operand_b = 5;
        alu_control = 4'b0000;
        #10;
        $display("ADD: %d + %d = %d | zero=%b", operand_a, operand_b, result, zero);

        // SUB: 10 - 5 = 5
        alu_control = 4'b0001;
        #10;
        $display("SUB: %d - %d = %d | zero=%b", operand_a, operand_b, result, zero);

        // AND
        operand_a = 32'hF0F0;
        operand_b = 32'h0FF0;
        alu_control = 4'b0010;
        #10;
        $display("AND: %h & %h = %h | zero=%b", operand_a, operand_b, result, zero);

        // OR
        alu_control = 4'b0011;
        #10;
        $display("OR:  %h | %h = %h | zero=%b", operand_a, operand_b, result, zero);

        // XOR
        alu_control = 4'b0100;
        #10;
        $display("XOR: %h ^ %h = %h | zero=%b", operand_a, operand_b, result, zero);

        // SLT: 5 < 10
        operand_a = 5;
        operand_b = 10;
        alu_control = 4'b0101;
        #10;
        $display("SLT: %d < %d = %d | zero=%b", operand_a, operand_b, result, zero);

        // SLL: 1 << 4 = 16
        operand_a = 1;
        operand_b = 4;
        alu_control = 4'b0110;
        #10;
        $display("SLL: %d << %d = %d | zero=%b", operand_a, operand_b, result, zero);

        // SRL: 32 >> 2 = 8
        operand_a = 32;
        operand_b = 2;
        alu_control = 4'b0111;
        #10;
        $display("SRL: %d >> %d = %d | zero=%b", operand_a, operand_b, result, zero);

        // SRA: Arithmetic right shift (-16 >> 2 = -4)
        operand_a = -16;
        operand_b = 2;
        alu_control = 4'b1000;
        #10;
        $display("SRA: %d >>> %d = %d | zero=%b", $signed(operand_a), operand_b, $signed(result), zero);

        // ZERO FLAG: 5 - 5 = 0
        operand_a = 5;
        operand_b = 5;
        alu_control = 4'b0001;
        #10;
        $display("ZERO TEST: %d - %d = %d | zero=%b", operand_a, operand_b, result, zero);

        $finish;
    end

endmodule
