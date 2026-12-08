
module riscv_cpu (
    input  wire        clk,
    input  wire        rst,
    output wire [31:0] pc,
    output wire [31:0] instruction,
    output wire [31:0] operand1,
    output wire [31:0] operand2,
    output wire [31:0] alu_result,
    output wire        illegal_instruction
);

    wire branch_taken;
    wire [31:0] immediate;
    wire [31:0] branch_target;
    wire [31:0] next_pc;
    wire [31:0] jalr_target;
    wire [31:0] memory_read_data;
    wire [31:0] write_back_data;
    wire [31:0] alu_operand_b;
    wire [31:0] alu_operand_a;
    wire is_lui;
    wire is_auipc;
    wire zero;

    // Control signals
    wire reg_write;
    wire mem_read;
    wire mem_write;
    wire misaligned_access;
    wire branch;
    wire alu_src;
    wire mem_to_reg;
    wire [1:0] alu_op;
    wire [3:0] alu_control_signal;
    wire jal;
    wire jalr;

    // Register addresses
    wire [4:0] rs1;
    wire [4:0] rs2;
    wire [4:0] rd;

    assign rs1 = instruction[19:15];
    assign rs2 = instruction[24:20];
    assign rd  = instruction[11:7];

    assign jal   = (instruction[6:0] == 7'b1101111);
    assign jalr  = (instruction[6:0] == 7'b1100111);
    assign is_lui   = (instruction[6:0] == 7'b0110111);
    assign is_auipc = (instruction[6:0] == 7'b0010111);

    // Branch condition checking
    assign branch_taken = branch & (
        (instruction[14:12] == 3'b000 && zero)  ||
        (instruction[14:12] == 3'b001 && !zero) ||
        (instruction[14:12] == 3'b100 && !zero) ||
        (instruction[14:12] == 3'b101 && zero)  ||
        (instruction[14:12] == 3'b110 && !zero) ||
        (instruction[14:12] == 3'b111 && zero)
    );

    // Detect misaligned halfword and word accesses
    assign misaligned_access =
        (mem_read || mem_write) &&
        (
            (
                (instruction[14:12] == 3'b001 ||
                 instruction[14:12] == 3'b101) &&
                alu_result[0]
            ) ||
            (
                instruction[14:12] == 3'b010 &&
                (|alu_result[1:0])
            )
        );

    assign branch_target = pc + immediate;
    assign jalr_target = (operand1 + immediate) & 32'hFFFFFFFE;

    // Hold the PC on illegal or misaligned instructions
    assign next_pc = (illegal_instruction || misaligned_access) ? pc :
                     jalr ? jalr_target :
                     (jal || branch_taken) ? branch_target :
                     (pc + 32'd4);

    // Program Counter
    program_counter pc_unit (
        .clk(clk),
        .rst(rst),
        .next_pc(next_pc),
        .pc(pc)
    );

    // Instruction Memory
    instruction_memory imem (
        .pc(pc),
        .instruction(instruction)
    );

    // Main Control Unit
    control_unit control (
        .opcode(instruction[6:0]),
        .funct3(instruction[14:12]),
        .funct7(instruction[31:25]),
        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .branch(branch),
        .alu_src(alu_src),
        .mem_to_reg(mem_to_reg),
        .alu_op(alu_op),
        .illegal_instruction(illegal_instruction)
    );

    // Register File
    register_file rf (
        .clk(clk),
        .rst(rst),
        .rs1(rs1),
        .rs2(rs2),
        .rd1(operand1),
        .rd2(operand2),
        .rd(rd),
        .write_data(write_back_data),
        .reg_write(reg_write && !illegal_instruction &&
                   !misaligned_access)
    );

    // Immediate Generator
    immediate_generator imm_gen (
        .instruction(instruction),
        .immediate(immediate)
    );

    // ALU Control Unit
    alu_control alu_ctrl (
        .opcode(instruction[6:0]),
        .alu_op(alu_op),
        .funct3(instruction[14:12]),
        .funct7(instruction[31:25]),
        .alu_control(alu_control_signal)
    );

    // ALU operand selection
    assign alu_operand_b = alu_src ? immediate : operand2;
    assign alu_operand_a = is_lui ? 32'd0 :
                           is_auipc ? pc : operand1;

    assign write_back_data = (jal || jalr) ? (pc + 32'd4) :
                             mem_to_reg ? memory_read_data :
                             alu_result;

    // Data Memory
    data_memory dmem (
        .clk(clk),
        .rst(rst),
        .mem_read(mem_read && !illegal_instruction &&
                  !misaligned_access),
        .mem_write(mem_write && !illegal_instruction &&
                   !misaligned_access),
        .funct3(instruction[14:12]),
        .address(alu_result),
        .write_data(operand2),
        .read_data(memory_read_data)
    );

    // ALU
    alu alu_unit (
        .operand_a(alu_operand_a),
        .operand_b(alu_operand_b),
        .alu_control(alu_control_signal),
        .result(alu_result),
        .zero(zero)
    );

endmodule
