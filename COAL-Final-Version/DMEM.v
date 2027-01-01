module DMEM (
    input CLK,
    input [31:0] addr,
    input [31:0] DataW,
    input MemRW,
    input [2:0] funct3,
    output reg [31:0] DataR
);

reg [7:0] Memory [0:4095];

integer i;

initial begin
    for (i = 0; i < 4096; i = i + 1)
        Memory[i] = 8'b0;
end
wire [11:0] a0 = addr[11:0];
wire [11:0] a1 = a0 + 12'd1;
wire [11:0] a2 = a0 + 12'd2;
wire [11:0] a3 = a0 + 12'd3;

always @(posedge CLK) begin
    if (MemRW) begin
        case (funct3)
            3'b000: Memory[a0] <= DataW[7:0];
            3'b001: begin
                Memory[a0] <= DataW[7:0];
                Memory[a1] <= DataW[15:8];
            end
            3'b010: begin
                Memory[a0] <= DataW[7:0];
                Memory[a1] <= DataW[15:8];
                Memory[a2] <= DataW[23:16];
                Memory[a3] <= DataW[31:24];
            end
        endcase
    end
end

always @(*) begin
    case (funct3)
        3'b000: DataR = {{24{Memory[a0][7]}}, Memory[a0]};
        3'b001: DataR = {{16{Memory[a1][7]}}, Memory[a1], Memory[a0]};
        3'b010: DataR = {Memory[a3], Memory[a2], Memory[a1], Memory[a0]};
        3'b100: DataR = {24'b0, Memory[a0]};
        3'b101: DataR = {16'b0, Memory[a1], Memory[a0]};
        default: DataR = 32'b0;
    endcase
end

endmodule
