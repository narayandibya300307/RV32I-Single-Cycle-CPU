`timescale 1ns/1ps

module tb_immediate_generator;

    reg [31:0] instruction;
    wire [31:0] immediate;

    immediate_generator uut (
        .instruction(instruction),
        .immediate(immediate)
    );

    initial begin
        $dumpfile("immgen_waveform.vcd");
        $dumpvars(0, tb_immediate_generator);

        // I-type: ADDI x1, x0, 10
        instruction = 32'h00A00093;
        #10;
        $display("I-type: instruction=%h | immediate=%h (%0d)",
                 instruction, immediate, $signed(immediate));

        // I-type: ADDI x1, x0, -1
        instruction = 32'hFFF00093;
        #10;
        $display("I-type negative: instruction=%h | immediate=%h (%0d)",
                 instruction, immediate, $signed(immediate));

        // S-type: SW x1, 8(x2)
        instruction = 32'h00112423;
        #10;
        $display("S-type: instruction=%h | immediate=%h (%0d)",
                 instruction, immediate, $signed(immediate));

        // B-type: BEQ x1, x2, 16
        instruction = 32'h00208863;
        #10;
        $display("B-type: instruction=%h | immediate=%h (%0d)",
                 instruction, immediate, $signed(immediate));

        
                // U-type: LUI x5, 0x12345
        instruction = 32'h123452B7;
        #10;
        if (immediate == 32'h12345000)
            $display("PASS: LUI immediate = %h", immediate);
        else
            $display("FAIL: LUI immediate = %h", immediate);

        // U-type: AUIPC x6, 0xABCDE
        instruction = 32'hABCDE317;
        #10;
        if (immediate == 32'hABCDE000)
            $display("PASS: AUIPC immediate = %h", immediate);
        else
            $display("FAIL: AUIPC immediate = %h", immediate);


        // Unsupported opcode
        instruction = 32'hFFFFFFFF;
        #10;
        $display("Unsupported: instruction=%h | immediate=%h",
                 instruction, immediate);

        $finish;
    end

endmodule
