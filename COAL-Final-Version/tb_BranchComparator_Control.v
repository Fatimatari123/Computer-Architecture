`timescale 1ns/1ps

module tb_BranchComparator_Control;

reg [31:0] A, B;
reg BrUn;
wire BrEq, BrLT;

reg [31:0] Inst;
reg In_BrEq, In_BrLT;
wire PCSel;
wire [2:0] ImmSel;
wire RegWEn, BrUnOut, Asel, Bsel, MemRW;
wire [3:0] ALUSel;
wire [1:0] WBSel;

integer passed, failed;

BranchComparator BC (
    .A(A), .B(B), .BrUn(BrUn),
    .BrEq(BrEq), .BrLT(BrLT)
);

ControlUnit CU (
    .Inst(Inst), .BrEq(In_BrEq), .BrLT(In_BrLT),
    .PCSel(PCSel), .ImmSel(ImmSel), .RegWEn(RegWEn),
    .BrUn(BrUnOut), .Asel(Asel), .Bsel(Bsel),
    .ALUSel(ALUSel), .MemRW(MemRW), .WBSel(WBSel)
);

task check_cmp;
    input exp_eq, exp_lt;
    input [8*48-1:0] label;
    begin
        #1;
        if (BrEq === exp_eq && BrLT === exp_lt) begin
            $display("PASS: %0s", label); passed = passed + 1;
        end else begin
            $display("FAIL: %0s expected Eq=%b LT=%b got Eq=%b LT=%b",
                     label, exp_eq, exp_lt, BrEq, BrLT);
            failed = failed + 1;
        end
    end
endtask

task check_pc;
    input exp_pc;
    input [8*48-1:0] label;
    begin
        #1;
        if (PCSel === exp_pc) begin
            $display("PASS: %0s", label); passed = passed + 1;
        end else begin
            $display("FAIL: %0s expected PCSel=%b got %b",
                     label, exp_pc, PCSel);
            failed = failed + 1;
        end
    end
endtask

initial begin
    passed = 0; failed = 0;
    A=0; B=0; BrUn=0; Inst=0; In_BrEq=0; In_BrLT=0;

    // Comparator: equality and signed/unsigned less-than
    A=32'd5; B=32'd5; BrUn=0; check_cmp(1,0,"Comparator equality");
    A=32'hFFFFFFFF; B=32'd1; BrUn=0; check_cmp(0,1,"Signed -1 < +1");
    A=32'hFFFFFFFF; B=32'd1; BrUn=1; check_cmp(0,0,"Unsigned FFFFFFFF < 1 is false");
    A=32'd2; B=32'd9; BrUn=0; check_cmp(0,1,"Positive signed less-than");
    A=32'd9; B=32'd2; BrUn=1; check_cmp(0,0,"Unsigned greater-than");

    // Branch control: BEQ, BNE, BLT, BGE, BLTU, BGEU
    Inst=32'h00208063; // opcode branch, funct3 BEQ
    In_BrEq=1; In_BrLT=0; check_pc(1,"BEQ taken");
    In_BrEq=0; check_pc(0,"BEQ not taken");

    Inst=32'h00209063; // BNE
    In_BrEq=0; check_pc(1,"BNE taken");
    In_BrEq=1; check_pc(0,"BNE not taken");

    Inst=32'h0020C063; // BLT
    In_BrLT=1; check_pc(1,"BLT taken");
    In_BrLT=0; check_pc(0,"BLT not taken");

    Inst=32'h0020D063; // BGE
    In_BrLT=0; check_pc(1,"BGE taken");
    In_BrLT=1; check_pc(0,"BGE not taken");

    Inst=32'h0020E063; // BLTU
    In_BrLT=1; check_pc(1,"BLTU taken");
    In_BrLT=0; check_pc(0,"BLTU not taken");

    Inst=32'h0020F063; // BGEU
    In_BrLT=0; check_pc(1,"BGEU taken");
    In_BrLT=1; check_pc(0,"BGEU not taken");

    // Unconditional control transfers
    Inst=32'h0000006F; check_pc(1,"JAL redirects unconditionally");
    Inst=32'h00000067; check_pc(1,"JALR redirects unconditionally");

    $display("----------------------------------------");
    $display("Branch/Control tests: %0d PASS, %0d FAIL", passed, failed);
    if (failed == 0) $display("BRANCH/CONTROL TESTBENCH: ALL PASS");
    else             $display("BRANCH/CONTROL TESTBENCH: FAILED");
    $finish;
end
endmodule
