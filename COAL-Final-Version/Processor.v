
module Processor(
    input CLK,
    input RESET,

    output reg [31:0] PC,
    output [31:0] Inst,
    output [31:0] ALU_OUT,
    output [31:0] DataA,
    output [31:0] DataB,
    output [31:0] Imm,
    output [31:0] DataR,
    output [31:0] DataW,
    output PCSel,
    output RegWEn,
    output MemRW
);

localparam NOP = 32'h00000013;

// ===============================================================
// PIPELINE REGISTERS
// ===============================================================

// IF/ID
reg [31:0] IFID_PC, IFID_Inst;
reg [31:0] IFID_PredNext;

// ID/EX
reg [31:0] IDEX_PC, IDEX_Inst;
reg [31:0] IDEX_PredNext;
reg [31:0] IDEX_DataA, IDEX_DataB, IDEX_Imm;

reg IDEX_RegWEn, IDEX_BrUn;
reg IDEX_Asel, IDEX_Bsel, IDEX_MemRW;

reg [3:0] IDEX_ALUSel;
reg [1:0] IDEX_WBSel;

// EX/MEM
reg [31:0] EXMEM_PC4, EXMEM_Inst;
reg [31:0] EXMEM_ALU, EXMEM_DataB;

reg EXMEM_RegWEn, EXMEM_MemRW;
reg [1:0] EXMEM_WBSel;

// MEM/WB
reg [31:0] MEMWB_PC4, MEMWB_Inst;
reg [31:0] MEMWB_ALU, MEMWB_DataR;

reg MEMWB_RegWEn;
reg [1:0] MEMWB_WBSel;


// ===============================================================
// IF STAGE
// ===============================================================

wire [31:0] PC4 = PC + 32'd4;

wire [31:0] Target;
wire Taken;
wire Redirect;
wire Stall;

// BRANCH PREDICTION - NEW
wire [31:0] PredNext;
wire [31:0] ActualNext;

wire IsControlEX =
    (IDEX_Inst[6:0] == 7'b1100011) ||
    (IDEX_Inst[6:0] == 7'b1101111) ||
    (IDEX_Inst[6:0] == 7'b1100111);


// Instruction Memory
IMEM IM (
    .PC(PC),
    .Inst(Inst)
);


// ===============================================================
// BRANCH PREDICTOR - NEW
// ===============================================================

BranchPredictor BP (
    .PC(PC),
    .Inst(Inst),
    .PredNext(PredNext)
);


// Actual next PC is resolved in EX stage.
assign ActualNext =
    Taken ? Target : (IDEX_PC + 32'd4);


// Detect branch misprediction
assign Redirect =
    IsControlEX &&
    (ActualNext != IDEX_PredNext);


// ===============================================================
// PC UPDATE - UPDATED
// ===============================================================

always @(posedge CLK) begin

    if (RESET)
        PC <= 32'b0;

    else if (Redirect)
        PC <= ActualNext;

    else if (Stall)
        PC <= PC;

    else
        PC <= PredNext;

end


// ===============================================================
// IF/ID PIPELINE REGISTER - UPDATED
// ===============================================================

always @(posedge CLK) begin

    if (RESET || Redirect) begin

        IFID_PC <= 32'b0;
        IFID_Inst <= NOP;
        IFID_PredNext <= 32'b0;

    end

    else if (Stall) begin

        IFID_PC <= IFID_PC;
        IFID_Inst <= IFID_Inst;
        IFID_PredNext <= IFID_PredNext;

    end

    else begin

        IFID_PC <= PC;
        IFID_Inst <= Inst;
        IFID_PredNext <= PredNext;

    end

end


// ===============================================================
// ID STAGE
// ===============================================================

wire [2:0] ImmSel_ID;

wire RegWEn_ID;
wire BrUn_ID;
wire Asel_ID;
wire Bsel_ID;
wire MemRW_ID;

wire [3:0] ALUSel_ID;
wire [1:0] WBSel_ID;

wire PCSel_unused;

wire [31:0] Imm_ID;

wire [31:0] RF_A, RF_B;
wire [31:0] DataA_ID, DataB_ID;

wire [31:0] WB_Data;

wire [4:0] WB_rd = MEMWB_Inst[11:7];


// Main Control Unit
ControlUnit CU (
    .Inst(IFID_Inst),
    .BrEq(1'b0),
    .BrLT(1'b0),

    .PCSel(PCSel_unused),
    .ImmSel(ImmSel_ID),
    .RegWEn(RegWEn_ID),
    .BrUn(BrUn_ID),
    .Asel(Asel_ID),
    .Bsel(Bsel_ID),
    .ALUSel(ALUSel_ID),
    .MemRW(MemRW_ID),
    .WBSel(WBSel_ID)
);


// Immediate Generator
ImmGen IG (
    .Inst(IFID_Inst),
    .ImmSel(ImmSel_ID),
    .Imm(Imm_ID)
);


// Register File
RegisterFile RF (
    .CLK(CLK),
    .RegWEn(MEMWB_RegWEn),

    .AddrA(IFID_Inst[19:15]),
    .AddrB(IFID_Inst[24:20]),

    .AddrD(WB_rd),
    .DataD(WB_Data),

    .DataA(RF_A),
    .DataB(RF_B)
);


// WB-to-ID write-through
assign DataA_ID =
    (MEMWB_RegWEn &&
     WB_rd != 5'd0 &&
     WB_rd == IFID_Inst[19:15])
     ? WB_Data : RF_A;

assign DataB_ID =
    (MEMWB_RegWEn &&
     WB_rd != 5'd0 &&
     WB_rd == IFID_Inst[24:20])
     ? WB_Data : RF_B;


// ===============================================================
// HAZARD DETECTION UNIT
// ===============================================================

HazardUnit HU (
    .EX_opcode(IDEX_Inst[6:0]),
    .EX_rd(IDEX_Inst[11:7]),

    .ID_opcode(IFID_Inst[6:0]),
    .ID_rs1(IFID_Inst[19:15]),
    .ID_rs2(IFID_Inst[24:20]),

    .Stall(Stall)
);


// ===============================================================
// ID/EX PIPELINE REGISTER - UPDATED
// ===============================================================

always @(posedge CLK) begin

    // Flush on redirect or insert bubble on stall
    if (RESET || Redirect || Stall) begin

        IDEX_PC <= 32'b0;
        IDEX_Inst <= NOP;
        IDEX_PredNext <= 32'b0;

        IDEX_DataA <= 32'b0;
        IDEX_DataB <= 32'b0;
        IDEX_Imm <= 32'b0;

        IDEX_RegWEn <= 1'b0;
        IDEX_BrUn <= 1'b0;

        IDEX_Asel <= 1'b0;
        IDEX_Bsel <= 1'b0;

        IDEX_MemRW <= 1'b0;

        IDEX_ALUSel <= 4'b0000;
        IDEX_WBSel <= 2'b01;

    end

    else begin

        IDEX_PC <= IFID_PC;
        IDEX_Inst <= IFID_Inst;
        IDEX_PredNext <= IFID_PredNext;

        IDEX_DataA <= DataA_ID;
        IDEX_DataB <= DataB_ID;
        IDEX_Imm <= Imm_ID;

        IDEX_RegWEn <= RegWEn_ID;
        IDEX_BrUn <= BrUn_ID;

        IDEX_Asel <= Asel_ID;
        IDEX_Bsel <= Bsel_ID;

        IDEX_MemRW <= MemRW_ID;

        IDEX_ALUSel <= ALUSel_ID;
        IDEX_WBSel <= WBSel_ID;

    end

end


// ===============================================================
// EX STAGE
// ===============================================================

wire BrEq, BrLT;


// ===============================================================
// FORWARDING UNIT - PRESERVED
// ===============================================================

wire [1:0] ForwardA, ForwardB;

wire [31:0] EX_ForwardA;
wire [31:0] EX_ForwardB;


// Forward ALU result or JAL/JALR PC+4 from EX/MEM
wire [31:0] MEM_ForwardValue =
    (EXMEM_WBSel == 2'b10)
    ? EXMEM_PC4 : EXMEM_ALU;


// Forwarding Unit
ForwardingUnit FU (
    .EX_rs1(IDEX_Inst[19:15]),
    .EX_rs2(IDEX_Inst[24:20]),

    .MEM_rd(EXMEM_Inst[11:7]),
    .WB_rd(WB_rd),

    .MEM_RegWEn(EXMEM_RegWEn),
    .MEM_MemRead(EXMEM_WBSel == 2'b00),
    .WB_RegWEn(MEMWB_RegWEn),

    .ForwardA(ForwardA),
    .ForwardB(ForwardB)
);


// Operand A forwarding
assign EX_ForwardA =
    (ForwardA == 2'b10) ? MEM_ForwardValue :
    (ForwardA == 2'b01) ? WB_Data :
                          IDEX_DataA;


// Operand B forwarding
assign EX_ForwardB =
    (ForwardB == 2'b10) ? MEM_ForwardValue :
    (ForwardB == 2'b01) ? WB_Data :
                          IDEX_DataB;


// ALU inputs
wire [31:0] ALU_A =
    IDEX_Asel ? IDEX_PC : EX_ForwardA;

wire [31:0] ALU_B =
    IDEX_Bsel ? IDEX_Imm : EX_ForwardB;


// Branch Comparator with forwarding
BranchComparator BC (
    .A(EX_ForwardA),
    .B(EX_ForwardB),
    .BrUn(IDEX_BrUn),

    .BrEq(BrEq),
    .BrLT(BrLT)
);


// ALU
ALU AU (
    .A(ALU_A),
    .B(ALU_B),
    .ALUSel(IDEX_ALUSel),
    .ALU_OUT(ALU_OUT)
);


// EX-stage branch control
wire d1, d2, d3, d4, d5;

wire [3:0] d7;
wire [1:0] d8;
wire [2:0] d9;

ControlUnit CU_BR (
    .Inst(IDEX_Inst),

    .BrEq(BrEq),
    .BrLT(BrLT),

    .PCSel(Taken),
    .ImmSel(d9),
    .RegWEn(d1),
    .BrUn(d2),
    .Asel(d3),
    .Bsel(d4),
    .ALUSel(d7),
    .MemRW(d5),
    .WBSel(d8)
);


// Branch / JAL / JALR target
assign Target =
    (IDEX_Inst[6:0] == 7'b1100111)
    ? (ALU_OUT & 32'hFFFFFFFE)
    : ALU_OUT;


// Output signals
// PCSel now represents misprediction recovery.
assign PCSel = Redirect;

assign DataA = IDEX_DataA;
assign DataB = IDEX_DataB;

assign Imm = IDEX_Imm;


// ===============================================================
// EX/MEM PIPELINE REGISTER
// ===============================================================

always @(posedge CLK) begin

    if (RESET) begin

        EXMEM_PC4 <= 32'b0;
        EXMEM_Inst <= NOP;

        EXMEM_ALU <= 32'b0;
        EXMEM_DataB <= 32'b0;

        EXMEM_RegWEn <= 1'b0;
        EXMEM_MemRW <= 1'b0;

        EXMEM_WBSel <= 2'b01;

    end

    else begin

        EXMEM_PC4 <= IDEX_PC + 32'd4;
        EXMEM_Inst <= IDEX_Inst;

        EXMEM_ALU <= ALU_OUT;

        // Store-data forwarding
        EXMEM_DataB <= EX_ForwardB;

        EXMEM_RegWEn <= IDEX_RegWEn;
        EXMEM_MemRW <= IDEX_MemRW;

        EXMEM_WBSel <= IDEX_WBSel;

    end

end


// ===============================================================
// MEM STAGE
// ===============================================================

DMEM DM (
    .CLK(CLK),

    .addr(EXMEM_ALU),
    .DataW(EXMEM_DataB),

    .MemRW(EXMEM_MemRW),

    .funct3(EXMEM_Inst[14:12]),

    .DataR(DataR)
);

assign MemRW = EXMEM_MemRW;


// MEM/WB pipeline register
always @(posedge CLK) begin

    if (RESET) begin

        MEMWB_PC4 <= 32'b0;
        MEMWB_Inst <= NOP;

        MEMWB_ALU <= 32'b0;
        MEMWB_DataR <= 32'b0;

        MEMWB_RegWEn <= 1'b0;
        MEMWB_WBSel <= 2'b01;

    end

    else begin

        MEMWB_PC4 <= EXMEM_PC4;
        MEMWB_Inst <= EXMEM_Inst;

        MEMWB_ALU <= EXMEM_ALU;
        MEMWB_DataR <= DataR;

        MEMWB_RegWEn <= EXMEM_RegWEn;
        MEMWB_WBSel <= EXMEM_WBSel;

    end

end


// ===============================================================
// WB STAGE
// ===============================================================

assign WB_Data =
    (MEMWB_WBSel == 2'b00) ? MEMWB_DataR :
    (MEMWB_WBSel == 2'b01) ? MEMWB_ALU :
    (MEMWB_WBSel == 2'b10) ? MEMWB_PC4 :
                              32'b0;

assign DataW = WB_Data;

assign RegWEn = MEMWB_RegWEn;

endmodule

