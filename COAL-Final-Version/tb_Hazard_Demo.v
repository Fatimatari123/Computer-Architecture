
`timescale 1ns/1ps

module tb_Hazard_Demo;

reg CLK;
reg RESET;

wire [31:0] PC;
wire [31:0] Inst;
wire [31:0] ALU_OUT;
wire [31:0] DataA;
wire [31:0] DataB;
wire [31:0] Imm;
wire [31:0] DataR;
wire [31:0] DataW;

wire PCSel;
wire RegWEn;
wire MemRW;

integer stall_count = 0;

Processor uut (
    .CLK(CLK),
    .RESET(RESET),
    .PC(PC),
    .Inst(Inst),
    .ALU_OUT(ALU_OUT),
    .DataA(DataA),
    .DataB(DataB),
    .Imm(Imm),
    .DataR(DataR),
    .DataW(DataW),
    .PCSel(PCSel),
    .RegWEn(RegWEn),
    .MemRW(MemRW)
);

wire Stall = uut.Stall;

initial CLK = 0;
always #5 CLK = ~CLK;

// Count every detected stall cycle
always @(posedge CLK) begin
    if (!RESET && Stall)
        stall_count = stall_count + 1;
end

// Display five pipeline stages
always @(negedge CLK) begin
    if (!RESET) begin
        $display("----------------------------------------");
        $display("TIME       = %0t", $time);
        $display("PC         = %h", PC);
        $display("IF INST    = %h", Inst);
        $display("IF/ID      = %h", uut.IFID_Inst);
        $display("ID/EX      = %h", uut.IDEX_Inst);
        $display("EX/MEM     = %h", uut.EXMEM_Inst);
        $display("MEM/WB     = %h", uut.MEMWB_Inst);
        $display("STALL      = %b", Stall);
        $display("ALU OUT    = %h", ALU_OUT);
        $display("MEM READ   = %h", DataR);
        $display("WB DATA    = %h", DataW);
    end
end

initial begin

    RESET = 1;

    // IMEM.v loads full_test_program.hex itself.
    // Do not overwrite IMEM memory here.

    #12 RESET = 0;

    // Allow the full program to execute and reach its final JAL loop.
    #1000;

    $display("");
    $display("========== FINAL PIPELINE REPORT ==========");

    $display("PC  = %h", PC);
    $display("Total detected stall cycles = %0d", stall_count);

    $display("REGISTER RESULTS:");

    $display("x0  = %h", uut.RF.Reg[0]);
    $display("x1  = %h", uut.RF.Reg[1]);
    $display("x2  = %h", uut.RF.Reg[2]);
    $display("x3  = %h", uut.RF.Reg[3]);
    $display("x4  = %h", uut.RF.Reg[4]);
    $display("x5  = %h", uut.RF.Reg[5]);
    $display("x6  = %h", uut.RF.Reg[6]);
    $display("x7  = %h", uut.RF.Reg[7]);
    $display("x8  = %h", uut.RF.Reg[8]);
    $display("x9  = %h", uut.RF.Reg[9]);
    $display("x10 = %h", uut.RF.Reg[10]);
    $display("x11 = %h", uut.RF.Reg[11]);
    $display("x12 = %h", uut.RF.Reg[12]);
    $display("x13 = %h", uut.RF.Reg[13]);
    $display("x14 = %h", uut.RF.Reg[14]);
    $display("x15 = %h", uut.RF.Reg[15]);
    $display("x16 = %h", uut.RF.Reg[16]);
    $display("x17 = %h", uut.RF.Reg[17]);
    $display("x18 = %h", uut.RF.Reg[18]);
    $display("x19 = %h", uut.RF.Reg[19]);
    $display("x20 = %h", uut.RF.Reg[20]);
    $display("x21 = %h", uut.RF.Reg[21]);
    $display("x22 = %h", uut.RF.Reg[22]);
    $display("x23 = %h", uut.RF.Reg[23]);
    $display("x24 = %h", uut.RF.Reg[24]);
    $display("x25 = %h", uut.RF.Reg[25]);
    $display("x26 = %h", uut.RF.Reg[26]);
    $display("x27 = %h", uut.RF.Reg[27]);
    $display("x28 = %h", uut.RF.Reg[28]);
    $display("x29 = %h", uut.RF.Reg[29]);
    $display("x30 = %h", uut.RF.Reg[30]);
    $display("x31 = %h", uut.RF.Reg[31]);

    $display("===========================================");

    $stop;
end

endmodule

