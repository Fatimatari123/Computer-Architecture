
`timescale 1ns/1ps

module tb_ForwardingUnit;

reg [4:0] EX_rs1, EX_rs2;
reg [4:0] MEM_rd, WB_rd;

reg MEM_RegWEn;
reg MEM_MemRead;
reg WB_RegWEn;

wire [1:0] ForwardA, ForwardB;

integer errors;

ForwardingUnit uut (
    .EX_rs1(EX_rs1),
    .EX_rs2(EX_rs2),
    .MEM_rd(MEM_rd),
    .WB_rd(WB_rd),
    .MEM_RegWEn(MEM_RegWEn),
    .MEM_MemRead(MEM_MemRead),
    .WB_RegWEn(WB_RegWEn),
    .ForwardA(ForwardA),
    .ForwardB(ForwardB)
);

initial begin
    errors = 0;

    // TEST 1: No forwarding
    EX_rs1 = 5'd1;
    EX_rs2 = 5'd2;
    MEM_rd = 5'd3;
    WB_rd = 5'd4;
    MEM_RegWEn = 1;
    MEM_MemRead = 0;
    WB_RegWEn = 1;

    #10;
    if (ForwardA !== 2'b00 ||
        ForwardB !== 2'b00)
        errors = errors + 1;

    // TEST 2: EX/MEM forwarding
    MEM_rd = 5'd1;

    #10;
    if (ForwardA !== 2'b10)
        errors = errors + 1;

    // TEST 3: MEM/WB forwarding
    MEM_rd = 5'd3;
    WB_rd = 5'd2;

    #10;
    if (ForwardB !== 2'b01)
        errors = errors + 1;

    // TEST 4: EX/MEM takes priority
    MEM_rd = 5'd1;
    WB_rd = 5'd1;
    EX_rs2 = 5'd1;

    #10;
    if (ForwardA !== 2'b10 ||
        ForwardB !== 2'b10)
        errors = errors + 1;

    // TEST 5: Load data cannot forward
    MEM_MemRead = 1;
    WB_RegWEn = 0;

    #10;
    if (ForwardA !== 2'b00 ||
        ForwardB !== 2'b00)
        errors = errors + 1;

    // TEST 6: Register x0 is ignored
    EX_rs1 = 5'd0;
    EX_rs2 = 5'd0;
    MEM_rd = 5'd0;
    WB_rd = 5'd0;
    MEM_MemRead = 0;
    WB_RegWEn = 1;

    #10;
    if (ForwardA !== 2'b00 ||
        ForwardB !== 2'b00)
        errors = errors + 1;

    if (errors == 0)
        $display("PASS: All Forwarding Tests");
    else
        $display("FAIL: %0d forwarding checks", errors);

    $finish;
end

endmodule

