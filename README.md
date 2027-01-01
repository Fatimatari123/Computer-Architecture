# Computer Architecture

This repository contains Computer Organization and Architecture laboratory tasks and two RISC-V processor implementations in Verilog: an original **single-cycle processor** and an enhanced **five-stage pipelined processor**.

## RISC-V processor projects

### 1. Original single-cycle RISC-V processor

**[Original project archive](24i-6557_coa_project.zip)** | **[Single-cycle README and run guide](Single-Cycle-README.md)**

The original processor executes an instruction through instruction fetch, decode, register access, ALU/branch logic, optional data-memory access, and register write-back within one clock cycle. The archived submission includes a Logisim RISC-V processor circuit, Verilog datapath and control modules, a processor testbench, instruction-memory files, and a testing report.

### 2. Five-stage pipelined RISC-V processor

**[Source code and testbenches](COAL-Final-Version/)** | **[Detailed pipeline README](COAL-Final-Version/README.md)**

The pipelined design overlaps instruction execution across five stages:

1. **IF** — Instruction Fetch and next-PC prediction
2. **ID** — Instruction Decode, register read, and hazard detection
3. **EX** — ALU execution, data forwarding, and branch resolution
4. **MEM** — Data-memory access
5. **WB** — Register write-back

Pipeline registers separate IF/ID, ID/EX, EX/MEM, and MEM/WB. A forwarding unit bypasses available register results; load-use hazards insert a stall and bubble. Static branch prediction uses backward-taken/forward-not-taken decisions and predicts JAL taken. Incorrect predictions redirect the PC and flush younger instructions.

### Run the pipelined design

Open ModelSim/QuestaSim in the `COAL-Final-Version` directory. Compile and run the included self-checking testbenches:

```tcl
do scripts/compile.do
do scripts/run_regression.do
```

To inspect data-hazard or branch-prediction waveforms, use `do scripts/wave_forwarding.do` or `do scripts/wave_branch_prediction.do` after compilation.

### Simulation verification

ModelSim results recorded for the pipelined project:

| Verification | Recorded result |
|---|---|
| Source compilation | 30 compiles, 0 failed |
| Single-cycle functional test (retained baseline in final source tree) | PASS |
| Forwarding and load-use hazard integration | PASS: 5 forwarding events, 1 stall |
| Static branch prediction integration | PASS: 3 redirects, 6 correct backward predictions, 1 correct JAL prediction |
| Branch/JAL/JALR control-flow integration | 14 PASS, 0 FAIL |

See the [final project's testing instructions](COAL-Final-Version/README.md) for exact commands and scope of these checks.

## Lab tasks

The other lab folders and PDF files in this repository contain Computer Architecture laboratory assignments and submissions.
