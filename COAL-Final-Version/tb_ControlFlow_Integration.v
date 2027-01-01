`timescale 1ns/1ps

module tb_ControlFlow_Integration;

reg CLK, RESET;
wire [31:0] PC, Inst, ALU_OUT, DataA, DataB, Imm, DataR, DataW;
wire PCSel, RegWEn, MemRW;

integer passed, failed;

Processor uut (
    .CLK(CLK), .RESET(RESET),
    .PC(PC), .Inst(Inst), .ALU_OUT(ALU_OUT),
    .DataA(DataA), .DataB(DataB), .Imm(Imm),
    .DataR(DataR), .DataW(DataW),
    .PCSel(PCSel), .RegWEn(RegWEn), .MemRW(MemRW)
);

initial CLK=0;
always #5 CLK=~CLK;

task check_reg;
    input [4:0] regno;
    input [31:0] expected;
    input [8*48-1:0] label;
    begin
        if (uut.RF.Reg[regno] === expected) begin
            $display("PASS: %0s = %08h", label, uut.RF.Reg[regno]);
            passed = passed + 1;
        end else begin
            $display("FAIL: %0s expected %08h got %08h",
                     label, expected, uut.RF.Reg[regno]);
            failed = failed + 1;
        end
    end
endtask

initial begin
    passed=0; failed=0;
    RESET=1;
    #1;
    // Dedicated test program: all six branch types, JAL and JALR.
    uut.IM.Memory[0]  = 32'h00500093; // addi x1,x0,5
    uut.IM.Memory[1]  = 32'h00500113; // addi x2,x0,5
    uut.IM.Memory[2]  = 32'h00208463; // beq x1,x2,+8 (taken)
    uut.IM.Memory[3]  = 32'h06300193; // skipped
    uut.IM.Memory[4]  = 32'h00700193; // addi x3,x0,7
    uut.IM.Memory[5]  = 32'h00209463; // bne x1,x2,+8 (not taken)
    uut.IM.Memory[6]  = 32'h00900213; // addi x4,x0,9
    uut.IM.Memory[7]  = 32'h0020C463; // blt x1,x2,+8 (not taken)
    uut.IM.Memory[8]  = 32'h00B00293; // addi x5,x0,11
    uut.IM.Memory[9]  = 32'h0020D463; // bge x1,x2,+8 (taken)
    uut.IM.Memory[10] = 32'h06300313; // skipped
    uut.IM.Memory[11] = 32'h00C00313; // addi x6,x0,12
    uut.IM.Memory[12] = 32'h0020E463; // bltu x1,x2,+8 (not taken)
    uut.IM.Memory[13] = 32'h00D00393; // addi x7,x0,13
    uut.IM.Memory[14] = 32'h0020F463; // bgeu x1,x2,+8 (taken)
    uut.IM.Memory[15] = 32'h06300413; // skipped
    uut.IM.Memory[16] = 32'h00E00413; // addi x8,x0,14
    uut.IM.Memory[17] = 32'h008004EF; // jal x9,+8
    uut.IM.Memory[18] = 32'h06300513; // skipped
    uut.IM.Memory[19] = 32'h00F00513; // addi x10,x0,15
    uut.IM.Memory[20] = 32'h05D00593; // addi x11,x0,0x5d
    uut.IM.Memory[21] = 32'h00358667; // jalr x12,3(x11), target 0x60
    uut.IM.Memory[22] = 32'h06300693; // skipped
    uut.IM.Memory[23] = 32'h06300713; // skipped
    uut.IM.Memory[24] = 32'h01000693; // addi x13,x0,16
    uut.IM.Memory[25] = 32'h0000006F; // jal x0,0

    #11 RESET=0;
    // Allow all instructions, interlocks, and control transfers to complete.
    #2500;

    check_reg(1, 32'd5,  "x1");
    check_reg(2, 32'd5,  "x2");
    check_reg(3, 32'd7,  "x3: BEQ skipped wrong path");
    check_reg(4, 32'd9,  "x4: BNE not taken");
    check_reg(5, 32'd11, "x5: BLT not taken");
    check_reg(6, 32'd12, "x6: BGE skipped wrong path");
    check_reg(7, 32'd13, "x7: BLTU not taken");
    check_reg(8, 32'd14, "x8: BGEU skipped wrong path");
    check_reg(9, 32'h00000048, "x9: JAL link address");
    check_reg(10,32'd15, "x10: JAL skipped wrong path");
    check_reg(11,32'h0000005D, "x11: JALR base");
    check_reg(12,32'h00000058, "x12: JALR link address");
    check_reg(13,32'd16, "x13: JALR target instruction");
    check_reg(14,32'd0,  "x14: JALR skipped wrong path");

    $display("----------------------------------------");
    $display("Control-flow integration: %0d PASS, %0d FAIL", passed, failed);
    if (failed == 0) $display("CONTROL-FLOW INTEGRATION: ALL PASS");
    else             $display("CONTROL-FLOW INTEGRATION: FAILED");
    $finish;
end
endmodule
