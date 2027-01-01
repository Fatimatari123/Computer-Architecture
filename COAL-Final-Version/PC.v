module PC(
    input clk,
    input reset,
    input PCSel,
    input [31:0] target,
    output reg [31:0] pc
);

wire [31:0] pc4;
wire [31:0] next_pc;

initial pc = 32'b0;

assign pc4 = pc + 32'd4;
assign next_pc = PCSel ? target : pc4;

always @(posedge clk or posedge reset) begin
    if (reset)
        pc <= 32'b0;
    else
        pc <= {next_pc[31:1], 1'b0};
end

endmodule
