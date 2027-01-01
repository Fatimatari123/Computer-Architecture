
`timescale 1ns/1ps

// 5-Stage Pipeline Testbench
// Reads the original HEX program through IMEM.v.

module tb_Pipeline;

    reg CLK, RESET;

    wire [31:0] PC, Inst, ALU_OUT;
    wire [31:0] DataA, DataB, Imm, DataR, DataW;
    wire PCSel, RegWEn, MemRW;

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

    // Clock generation: 10 ns period
    initial CLK = 0;
    always #5 CLK = ~CLK;

    // IMEM.v automatically reads full_test_program.hex.
    // No instruction assignments are required in this testbench.

    initial begin

        RESET = 1'b1;

        #12;
        RESET = 1'b0;

        // Allow the original program to execute.
        #800;

        // Display Register File contents
        $display("========== PIPELINE REGISTER FILE ==========");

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

        $stop;

    end

endmodule

