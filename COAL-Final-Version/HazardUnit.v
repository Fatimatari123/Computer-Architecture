
module HazardUnit(
    input [6:0] EX_opcode,
    input [4:0] EX_rd,

    input [6:0] ID_opcode,
    input [4:0] ID_rs1,
    input [4:0] ID_rs2,

    output Stall
);

    wire EX_is_load = (EX_opcode == 7'b0000011);

    // Instructions that use rs1
    wire ID_uses_rs1 =
        (ID_opcode == 7'b0110011) || // R-type
        (ID_opcode == 7'b0010011) || // I-type ALU
        (ID_opcode == 7'b0000011) || // Load
        (ID_opcode == 7'b0100011) || // Store
        (ID_opcode == 7'b1100011) || // Branch
        (ID_opcode == 7'b1100111);   // JALR

    // Instructions that use rs2
    wire ID_uses_rs2 =
        (ID_opcode == 7'b0110011) || // R-type
        (ID_opcode == 7'b0100011) || // Store
        (ID_opcode == 7'b1100011);   // Branch

    assign Stall =
        EX_is_load &&
        (EX_rd != 5'd0) &&
        (
            (ID_uses_rs1 && (EX_rd == ID_rs1)) ||
            (ID_uses_rs2 && (EX_rd == ID_rs2))
        );

endmodule

