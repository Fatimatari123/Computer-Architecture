# Five-Stage Pipelined RISC-V Processor

**Computer Organization & Architecture Lab — Verilog HDL / ModelSim**

> A RISC-V processor implemented in Verilog HDL with five-stage pipelining, data forwarding, load-use hazard detection, and static branch prediction. The single-cycle reference is retained in this folder; the [original single-cycle project archive](../24i-6557_coa_project.zip) is also preserved.

## Project at a glance

| Component | Source | Implementation |
|---|---|---|
| Single-cycle baseline | `Processor_single_cycle.v` (`Processor_SC`) | Original CPU retained for comparison |
| Five-stage processor | `Processor.v` (`Processor`) | IF / ID / EX / MEM / WB |
| Pipeline registers | `Processor.v` | IF/ID, ID/EX, EX/MEM, MEM/WB |
| Data forwarding | `ForwardingUnit.v` | EX/MEM and MEM/WB bypass; EX/MEM has priority, except for loads |
| Load-use hazard detection | `HazardUnit.v` | Holds PC and IF/ID; inserts ID/EX bubble |
| Static branch prediction | `BranchPredictor.v` | Backward-taken / forward-not-taken, JAL predicted taken |
| Branch recovery | `Processor.v` | Resolve branch/JAL/JALR in EX; redirect PC and flush younger instructions |
| Processor peripherals | `IMEM.v`, `DMEM.v`, `RegisterFile.v`, `ControlUnit.v`, `ALU.v`, `ImmGen.v` | Instruction fetch, memory, register file, decode, ALU |

### Architecture

```mermaid
flowchart LR
    PC[PC / Instruction Fetch] --> IFID[IF/ID]
    IFID --> ID[Decode + Register File]
    ID --> IDEX[ID/EX]
    IDEX --> EX[ALU + Branch Resolution]
    EX --> EXMEM[EX/MEM]
    EXMEM --> MEM[Data Memory]
    MEM --> MEMWB[MEM/WB]
    MEMWB --> WB[Register Write Back]
    WB --> ID
    PC --> BP[Static Branch Predictor]
    BP --> PC
    ID --> HU[Hazard Detection]
    HU --> PC
    HU --> IFID
    EXMEM --> FU[Forwarding Unit]
    MEMWB --> FU
    FU --> EX
    EX -. misprediction redirect / flush .-> PC
    EX -. flush .-> IFID
    EX -. flush .-> IDEX
```

*The diagram is a simplified functional view; see `Processor.v` for the exact signal connections and precedence.*

## Pipeline and hazard behavior

**IF:** Fetches instruction from `IMEM` and predicts the next PC. **ID:** Decodes the instruction, reads register operands and detects a load-use dependency. **EX:** Executes ALU or branch comparison with forwarded operands; validates branch prediction. **MEM:** Reads/writes data memory. **WB:** Writes the selected result back to the register file.

For RAW hazards that can be bypassed, the forwarding unit selects values from EX/MEM or MEM/WB (EX/MEM priority, except a load value is unavailable there). A load immediately followed by a dependent consumer requires **one stall cycle**: hold PC and IF/ID, inject a bubble into ID/EX.

The static predictor uses **backward taken / forward not taken** for conditional branches, predicts **JAL taken**, and resolves **JALR in EX**. Mispredictions redirect PC to the resolved target/fall-through and flush younger instructions. This is a static scheme, not a learned BTB or two-bit-counter predictor.

## Files

The folder intentionally keeps the original filenames and module names. `.v` files contain the source and self-checking testbenches; `.hex` files are input programs used by `IMEM.v`. `scripts/` contains ModelSim commands. `results/` records the verified transcripts supplied with this submission. `screenshots/` is for genuine ModelSim waveform/Transcript captures.

The integration testbenches load their own instruction sequences into the simulated IMEM for repeatable functional checks. The separate `tb_Pipeline.v` testbench uses the included HEX file for a basic pipeline smoke test.

## Run in ModelSim / QuestaSim

Open ModelSim in this `COAL-Final-Version` directory (the working directory must contain `full_test_program.hex`), then run:

```tcl
# Compile all .v files; create the work library if needed
do scripts/compile.do

# Run all self-checking integration tests, one at a time
do scripts/run_regression.do
```

Alternatively:

```tcl
vsim -voptargs=+acc work.tb_Processor_SC
run -all
quit -sim
vsim -voptargs=+acc work.tb_Forwarding_Integration
run -all
quit -sim
vsim -voptargs=+acc work.tb_BranchPrediction_Integration
run -all
quit -sim
vsim -voptargs=+acc work.tb_ControlFlow_Integration
run -all
```

For waveforms, run `do scripts/wave_forwarding.do` or `do scripts/wave_branch_prediction.do` after compiling. Choose the displayed time range and save a genuine ModelSim screenshot; see `screenshots/README.md`.

## Verified results

The following observations come from **ModelSim Transcript output provided by the student** for the tested integration scenarios. They are not a claim of exhaustive RV32I verification.

| Testbench | Reported result |
|---|---|
| Project compilation | 30 compiles, 0 failed |
| `tb_Processor_SC` | **PASS: SINGLE CYCLE PROCESSOR** (register, store/load, BNE, JAL, final PC) |
| `tb_Forwarding_Integration` | **PASS** — 5 forwarding events, 1 load-use stall |
| `tb_BranchPrediction_Integration` | **PASS** — 3 redirects, 6 correct backward predictions, 1 correct JAL prediction |
| `tb_ControlFlow_Integration` | **14 PASS, 0 FAIL** — branches, JAL, JALR, wrong-path flushing |

See [`results/verification-results.md`](results/verification-results.md) for test notes and recorded output. The standalone hazard/forwarding unit testbenches are also included for additional exploration.

## Simulation evidence

Recorded PASS results and exact test commands are included in [`results/verification-results.md`](results/verification-results.md). Original ModelSim screenshots and waveforms can be placed in the [`screenshots/`](screenshots/) folder using its [capture guide](screenshots/README.md).

## Scope and preservation

- The original single-cycle design is retained as `Processor_single_cycle.v`.
- Existing Verilog module names are unchanged.
- `tb_HazardUnit_fixed.v` from the archive is excluded because it defines the same `tb_HazardUnit` module as `tb_HazardUnit.v` and would create a duplicate when using `vlog *.v`.
- ModelSim cache files (`work/`, `*.wlf`, backups, `*.cr.mti`) are not required and are not included.
- Run the provided scripts to reproduce the verification results in your own ModelSim setup.
