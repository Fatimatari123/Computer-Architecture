
`timescale 1ns/1ps

module tb_Forwarding_Integration;

reg CLK = 0;
reg RESET = 1;

integer i;
integer errors = 0;
integer forward_count = 0;
integer stall_count = 0;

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


// Monitor forwarding and stalls
always @(posedge CLK) begin
    if (!RESET) begin

        if (uut.ForwardA != 2'b00 ||
            uut.ForwardB != 2'b00)
            forward_count = forward_count + 1;

        if (uut.Stall)
            stall_count = stall_count + 1;

    end
end


initial begin

    #1;

    // Initialize instruction memory with NOPs
    for (i = 0; i < 256; i = i + 1)
        uut.IM.Memory[i] = 32'h00000013;

    // ADDI x1, x0, 5
    uut.IM.Memory[0] = 32'h00500093;

    // ADDI x2, x1, 7
    // Expected: x2 = 12
    uut.IM.Memory[1] = 32'h00708113;

    // ADD x3, x2, x1
    // Expected: x3 = 17
    uut.IM.Memory[2] = 32'h001101B3;

    // SW x3, 0(x0)
    uut.IM.Memory[3] = 32'h00302023;

    // LW x4, 0(x0)
    // Expected: x4 = 17
    uut.IM.Memory[4] = 32'h00002203;

    // ADDI x5, x4, 1
    // Load-use hazard
    // Expected: x5 = 18
    uut.IM.Memory[5] = 32'h00120293;

    // ADD x6, x5, x3
    // Expected: x6 = 35
    uut.IM.Memory[6] = 32'h00328333;

    #11 RESET = 0;

    #250;

    // Register checking
    if (uut.RF.Reg[1] !== 32'd5) begin
        $display("FAIL: x1");
        errors = errors + 1;
    end

    if (uut.RF.Reg[2] !== 32'd12) begin
        $display("FAIL: x2");
        errors = errors + 1;
    end

    if (uut.RF.Reg[3] !== 32'd17) begin
        $display("FAIL: x3");
        errors = errors + 1;
    end

    if (uut.RF.Reg[4] !== 32'd17) begin
        $display("FAIL: x4");
        errors = errors + 1;
    end

    if (uut.RF.Reg[5] !== 32'd18) begin
        $display("FAIL: x5");
        errors = errors + 1;
    end

    if (uut.RF.Reg[6] !== 32'd35) begin
        $display("FAIL: x6");
        errors = errors + 1;
    end

    // Data memory verification
    if (uut.DM.Memory[0] !== 8'd17) begin
        $display("FAIL: Memory[0]");
        errors = errors + 1;
    end

    // Forwarding verification
    if (forward_count == 0) begin
        $display("FAIL: No forwarding observed");
        errors = errors + 1;
    end

    // Load-use hazard verification
    if (stall_count !== 1) begin
        $display("FAIL: Expected one stall");
        errors = errors + 1;
    end

    $display("Forwarding Events = %0d", forward_count);
    $display("Stall Events = %0d", stall_count);

    if (errors == 0)
        $display("PASS: Forwarding Integration");

    else
        $display("FAIL: Forwarding Integration");

    $finish;

end

endmodule

