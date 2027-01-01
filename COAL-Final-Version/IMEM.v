module IMEM(
    input [31:0] PC,
    output [31:0] Inst
);

reg [31:0] Memory [0:255];
integer i;

initial begin
    for (i = 0; i < 256; i = i + 1)
        Memory[i] = 32'h00000013;

    $readmemh("full_test_program.hex", Memory);
end

assign Inst = Memory[PC[9:2]];

endmodule
