
module tb_HazardUnit;

reg [6:0] EX_opcode, ID_opcode;
reg [4:0] EX_rd, ID_rs1, ID_rs2;
wire Stall;

HazardUnit HU (
    .EX_opcode(EX_opcode),
    .EX_rd(EX_rd),
    .ID_opcode(ID_opcode),
    .ID_rs1(ID_rs1),
    .ID_rs2(ID_rs2),
    .Stall(Stall)
);

initial begin

    // Test 1: Load followed by dependent ADD
    EX_opcode = 7'b0000011;
    EX_rd = 5'd5;
    ID_opcode = 7'b0110011;
    ID_rs1 = 5'd5;
    ID_rs2 = 5'd2;
    #10;
    if (Stall === 1'b1)
        $display("TEST 1 PASS: rs1 dependency detected");
    else
        $display("TEST 1 FAIL");

    // Test 2: Load followed by dependent rs2
    EX_opcode = 7'b0000011;
    EX_rd = 5'd5;
    ID_opcode = 7'b0110011;
    ID_rs1 = 5'd2;
    ID_rs2 = 5'd5;
    #10;
    if (Stall === 1'b1)
        $display("TEST 2 PASS: rs2 dependency detected");
    else
        $display("TEST 2 FAIL");

    // Test 3: No dependency
    EX_opcode = 7'b0000011;
    EX_rd = 5'd5;
    ID_opcode = 7'b0110011;
    ID_rs1 = 5'd2;
    ID_rs2 = 5'd3;
    #10;
    if (Stall === 1'b0)
        $display("TEST 3 PASS: no unnecessary stall");
    else
        $display("TEST 3 FAIL");

    // Test 4: Destination is x0
    EX_opcode = 7'b0000011;
    EX_rd = 5'd0;
    ID_opcode = 7'b0110011;
    ID_rs1 = 5'd0;
    ID_rs2 = 5'd2;
    #10;
    if (Stall === 1'b0)
        $display("TEST 4 PASS: x0 excluded");
    else
        $display("TEST 4 FAIL");

    $display("Hazard Unit testing completed.");
    $stop;

end

endmodule

