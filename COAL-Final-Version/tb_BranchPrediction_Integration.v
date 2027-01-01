
`timescale 1ns/1ps

module tb_BranchPrediction_Integration;

reg CLK = 0;
reg RESET = 1;

integer i;
integer errors = 0;
integer redirects = 0;
integer backward_correct = 0;
integer jal_correct = 0;

Processor uut (
    .CLK(CLK),
    .RESET(RESET),
    .PC(),
    .Inst(),
    .ALU_OUT(),
    .DataA(),
    .DataB(),
    .Imm(),
    .DataR(),
    .DataW(),
    .PCSel(),
    .RegWEn(),
    .MemRW()
);

always #5 CLK = ~CLK;

// Track prediction results
always @(posedge CLK) begin
    if (!RESET) begin

        if (uut.Redirect)
            redirects = redirects + 1;

        // Correctly predicted backward taken branch
        if (uut.IDEX_Inst[6:0] == 7'b1100011 &&
            uut.IDEX_Inst[31] &&
            uut.Taken &&
            !uut.Redirect)
            backward_correct = backward_correct + 1;

        // JAL predicted correctly
        if (uut.IDEX_Inst[6:0] == 7'b1101111 &&
            !uut.Redirect)
            jal_correct = jal_correct + 1;

    end
end

task check_reg;
    input integer n;
    input [31:0] expected;
    begin
        if (uut.RF.Reg[n] !== expected) begin
            $display("FAIL x%0d: got %h expected %h",
                     n, uut.RF.Reg[n], expected);
            errors = errors + 1;
        end
    end
endtask

initial begin

    #1;

    // Fill instruction memory with NOPs
    for (i = 0; i < 256; i = i + 1)
        uut.IM.Memory[i] = 32'h00000013;

    // x1 = 1, x2 = 1
    uut.IM.Memory[0] = 32'h00100093;
    uut.IM.Memory[1] = 32'h00100113;

    // BEQ x1,x2,+8 : forward taken
    // Expected misprediction
    uut.IM.Memory[2] = 32'h00208463;

    // Wrong-path store must be flushed
    uut.IM.Memory[3] = 32'h00102023;

    // x3 = 7
    uut.IM.Memory[4] = 32'h00700193;

    // BNE x1,x2,+8 : forward not taken
    uut.IM.Memory[5] = 32'h00209463;

    // x4 = 8
    uut.IM.Memory[6] = 32'h00800213;

    // JAL x5,+8 : predict taken
    uut.IM.Memory[7] = 32'h008002ef;

    // Wrong-path instruction
    uut.IM.Memory[8] = 32'h06300693;

    // x6 = 9
    uut.IM.Memory[9] = 32'h00900313;

    // Loop counter x7 = 0
    uut.IM.Memory[10] = 32'h00000393;

    // Loop: x7 = x7 + 1
    uut.IM.Memory[11] = 32'h00138393;

    // BLT x7,x3,-4
    // Backward taken until x7 reaches 7
    uut.IM.Memory[12] = 32'hfe33cee3;

    // x8 = 11
    uut.IM.Memory[13] = 32'h00b00413;

    // x10 = 68, JALR target address
    uut.IM.Memory[14] = 32'h04400513;

    // JALR x9,x10,0
    uut.IM.Memory[15] = 32'h000504e7;

    // Wrong-path instruction
    uut.IM.Memory[16] = 32'h06300713;

    // Correct JALR target
    uut.IM.Memory[17] = 32'h00c00593;

    // x12 = 13
    uut.IM.Memory[18] = 32'h00d00613;

    #11 RESET = 0;

    #600;

    check_reg(1, 32'd1);
    check_reg(2, 32'd1);
    check_reg(3, 32'd7);
    check_reg(4, 32'd8);
    check_reg(5, 32'd32);
    check_reg(6, 32'd9);
    check_reg(7, 32'd7);
    check_reg(8, 32'd11);
    check_reg(9, 32'd64);
    check_reg(10, 32'd68);
    check_reg(11, 32'd12);
    check_reg(12, 32'd13);

    // Wrong-path instructions must not execute
    check_reg(13, 32'd0);
    check_reg(14, 32'd0);

    if (uut.DM.Memory[0] !== 8'd0) begin
        $display("FAIL: Wrong-path store executed");
        errors = errors + 1;
    end

    // Forward BEQ, backward branch exit, JALR
    if (redirects !== 3) begin
        $display("FAIL: Expected 3 redirects, got %0d",
                 redirects);
        errors = errors + 1;
    end

    if (backward_correct < 1) begin
        $display("FAIL: No correct backward prediction");
        errors = errors + 1;
    end

    if (jal_correct !== 1) begin
        $display("FAIL: JAL prediction");
        errors = errors + 1;
    end

    $display("Redirects = %0d", redirects);
    $display("Correct Backward Predictions = %0d",
             backward_correct);
    $display("Correct JAL Predictions = %0d",
             jal_correct);

    if (errors == 0)
        $display("PASS: Branch Prediction Integration");
    else
        $display("FAIL: Branch Prediction Integration (%0d)",
                 errors);

    $finish;

end

endmodule

