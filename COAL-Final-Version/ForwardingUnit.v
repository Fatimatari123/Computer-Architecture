
module ForwardingUnit(
    input [4:0] EX_rs1,
    input [4:0] EX_rs2,
    input [4:0] MEM_rd,
    input [4:0] WB_rd,

    input MEM_RegWEn,
    input MEM_MemRead,
    input WB_RegWEn,

    output reg [1:0] ForwardA,
    output reg [1:0] ForwardB
);

always @(*) begin

    ForwardA = 2'b00;
    ForwardB = 2'b00;

    // Forward operand A from EX/MEM
    if (MEM_RegWEn &&
        !MEM_MemRead &&
        MEM_rd != 5'd0 &&
        MEM_rd == EX_rs1)

        ForwardA = 2'b10;

    // Forward operand A from MEM/WB
    else if (WB_RegWEn &&
             WB_rd != 5'd0 &&
             WB_rd == EX_rs1)

        ForwardA = 2'b01;

    // Forward operand B from EX/MEM
    if (MEM_RegWEn &&
        !MEM_MemRead &&
        MEM_rd != 5'd0 &&
        MEM_rd == EX_rs2)

        ForwardB = 2'b10;

    // Forward operand B from MEM/WB
    else if (WB_RegWEn &&
             WB_rd != 5'd0 &&
             WB_rd == EX_rs2)

        ForwardB = 2'b01;

end

endmodule

