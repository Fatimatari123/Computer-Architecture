
module BranchPredictor(
    input [31:0] PC,
    input [31:0] Inst,
    output reg [31:0] PredNext
);

// B-type branch immediate
wire [31:0] BImm =
    {{19{Inst[31]}},
      Inst[31],
      Inst[7],
      Inst[30:25],
      Inst[11:8],
      1'b0};

// J-type jump immediate
wire [31:0] JImm =
    {{11{Inst[31]}},
      Inst[31],
      Inst[19:12],
      Inst[20],
      Inst[30:21],
      1'b0};

always @(*) begin

    // Default prediction: Not Taken
    PredNext = PC + 32'd4;

    case (Inst[6:0])

        // Conditional branch
        7'b1100011: begin

            // Backward branch: predict taken
            // Forward branch: predict not taken
            if (BImm[31])
                PredNext = PC + BImm;

        end

        // JAL: always predict taken
        7'b1101111: begin
            PredNext = PC + JImm;
        end

        // JALR: predict not taken
        // Actual target calculated in EX
        default: begin
            PredNext = PC + 32'd4;
        end

    endcase

end

endmodule

