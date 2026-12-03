
module data_memory (
    input  wire        clk,
    input  wire        rst,
    input  wire        mem_read,
    input  wire        mem_write,
    input  wire [2:0]  funct3,
    input  wire [31:0] address,
    input  wire [31:0] write_data,
    output reg  [31:0] read_data
);

    reg [31:0] memory [0:255];
    integer i;

    // Memory writes
    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 256; i = i + 1)
                memory[i] <= 32'd0;
        end
        else if (mem_write) begin
            case (funct3)

                // Store byte
                3'b000: begin
                    case (address[1:0])
                        2'b00: memory[address[9:2]][7:0]   <= write_data[7:0];
                        2'b01: memory[address[9:2]][15:8]  <= write_data[7:0];
                        2'b10: memory[address[9:2]][23:16] <= write_data[7:0];
                        2'b11: memory[address[9:2]][31:24] <= write_data[7:0];
                    endcase
                end

                // Store halfword
                3'b001: begin
                    if (address[1] == 1'b0)
                        memory[address[9:2]][15:0] <= write_data[15:0];
                    else
                        memory[address[9:2]][31:16] <= write_data[15:0];
                end

                // Store word
                3'b010:
                    memory[address[9:2]] <= write_data;

                default: begin
                end

            endcase
        end
    end

    // Memory reads
    always @(*) begin
        read_data = 32'd0;

        if (mem_read) begin
            case (funct3)

                // Load byte (signed)
                3'b000: begin
                    case (address[1:0])
                        2'b00: read_data = {{24{memory[address[9:2]][7]}}, memory[address[9:2]][7:0]};
                        2'b01: read_data = {{24{memory[address[9:2]][15]}}, memory[address[9:2]][15:8]};
                        2'b10: read_data = {{24{memory[address[9:2]][23]}}, memory[address[9:2]][23:16]};
                        2'b11: read_data = {{24{memory[address[9:2]][31]}}, memory[address[9:2]][31:24]};
                    endcase
                end

                // Load halfword (signed)
                3'b001: begin
                    if (address[1] == 1'b0)
                        read_data = {{16{memory[address[9:2]][15]}}, memory[address[9:2]][15:0]};
                    else
                        read_data = {{16{memory[address[9:2]][31]}}, memory[address[9:2]][31:16]};
                end

                // Load word
                3'b010:
                    read_data = memory[address[9:2]];

                // Load byte (unsigned)
                3'b100: begin
                    case (address[1:0])
                        2'b00: read_data = {24'd0, memory[address[9:2]][7:0]};
                        2'b01: read_data = {24'd0, memory[address[9:2]][15:8]};
                        2'b10: read_data = {24'd0, memory[address[9:2]][23:16]};
                        2'b11: read_data = {24'd0, memory[address[9:2]][31:24]};
                    endcase
                end

                // Load halfword (unsigned)
                3'b101: begin
                    if (address[1] == 1'b0)
                        read_data = {16'd0, memory[address[9:2]][15:0]};
                    else
                        read_data = {16'd0, memory[address[9:2]][31:16]};
                end

                default:
                    read_data = 32'd0;

            endcase
        end
    end

endmodule
