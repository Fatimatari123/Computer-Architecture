

`timescale 1ns/1ps

module tb_Processor_SC;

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

integer i;
integer errors;

// Original Single Cycle Processor
Processor_SC uut (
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

// Clock
initial CLK = 0;
always #5 CLK = ~CLK;

// Register checking
task check_reg;
    input [4:0] reg_num;
    input [31:0] expected;
    begin
        if (uut.Regs[reg_num] !== expected) begin
            $display("FAIL: x%0d got=%h expected=%h",
                     reg_num,
                     uut.Regs[reg_num],
                     expected);
            errors = errors + 1;
        end
        else begin
            $display("PASS: x%0d = %0d",
                     reg_num, expected);
        end
    end
endtask

initial begin
    RESET = 1;
    errors = 0;

    #1;

    // Initialize instruction memory with NOPs
    // Original HEX file on disk is NOT modified.
    for (i = 0; i < 256; i = i + 1)
        uut.IM.Memory[i] = 32'h00000013;

    // ADDI x1, x0, 10
    uut.IM.Memory[0] = 32'h00a00093;

    // ADDI x2, x0, 20
    uut.IM.Memory[1] = 32'h01400113;

    // ADD x3, x1, x2
    uut.IM.Memory[2] = 32'h002081b3;

    // SW x3, 0(x0)
    uut.IM.Memory[3] = 32'h00302023;

    // LW x4, 0(x0)
    uut.IM.Memory[4] = 32'h00002203;

    // BNE x1, x2, +8
    // Branch should be taken
    uut.IM.Memory[5] = 32'h00209463;

    // Wrong path: must be skipped
    uut.IM.Memory[6] = 32'h06300293;

    // JAL x6, +8
    // x6 should receive PC+4 = 32
    uut.IM.Memory[7] = 32'h0080036f;

    // Wrong path: must be skipped
    uut.IM.Memory[8] = 32'h06300393;

    // ADDI x8, x0, 7
    uut.IM.Memory[9] = 32'h00700413;

    // End loop: JAL x0, 0
    uut.IM.Memory[10] = 32'h0000006f;

    // Release reset
    #11 RESET = 0;

    // Allow instructions to execute
    #200;

    $display("==============================");
    $display("SINGLE CYCLE FUNCTIONAL TEST");
    $display("==============================");

    check_reg(5'd0, 32'd0);
    check_reg(5'd1, 32'd10);
    check_reg(5'd2, 32'd20);
    check_reg(5'd3, 32'd30);
    check_reg(5'd4, 32'd30);

    // Skipped instruction
    check_reg(5'd5, 32'd0);

    // JAL return address
    check_reg(5'd6, 32'd32);

    // Skipped instruction
    check_reg(5'd7, 32'd0);

    check_reg(5'd8, 32'd7);

    // Data Memory Verification
    if (uut.DM.Memory[0] !== 8'd30) begin
        $display("FAIL: Memory[0] expected 30");
        errors = errors + 1;
    end
    else
        $display("PASS: Memory[0] = 30");

    // Check final loop address
    if (PC !== 32'd40) begin
        $display("FAIL: Final PC = %h", PC);
        errors = errors + 1;
    end
    else
        $display("PASS: Final PC = 40");

    $display("==============================");

    if (errors == 0)
        $display("PASS: SINGLE CYCLE PROCESSOR");
    else
        $display("FAIL: SINGLE CYCLE (%0d errors)",
                 errors);

    $finish;
end

endmodule
