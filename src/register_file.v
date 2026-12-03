module register_file (
    input  wire        clk,
    input  wire        rst,

    input  wire [4:0]  rs1,
    input  wire [4:0]  rs2,
    output wire [31:0]  rd1,
    output wire [31:0]  rd2,

    input  wire [4:0]  rd,
    input  wire [31:0]  write_data,
    input  wire         reg_write
);

    reg [31:0] registers [0:31];
    integer i;

    // Reset register file
    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1)
                registers[i] <= 32'd0;
        end
        else if (reg_write && rd != 5'd0) begin
            registers[rd] <= write_data;
        end
    end

    // Read ports
    assign rd1 = (rs1 == 5'd0) ? 32'd0 : registers[rs1];
    assign rd2 = (rs2 == 5'd0) ? 32'd0 : registers[rs2];

endmodule
