# ModelSim regression evidence

These lines summarize **ModelSim Transcript output provided in the conversation**, recorded on **December 30, 2026**. The full screenshots must be captured from ModelSim; this text is not an independently executed regression on this system.

## Compilation

```text
30 compiles, 0 failed with no errors.
```

## Single-cycle functional check (`tb_Processor_SC`)

```text
PASS: x0 = 0
PASS: x1 = 10
PASS: x2 = 20
PASS: x3 = 30
PASS: x4 = 30
PASS: x5 = 0
PASS: x6 = 32
PASS: x7 = 0
PASS: x8 = 7
PASS: Memory[0] = 30
PASS: Final PC = 40
PASS: SINGLE CYCLE PROCESSOR
```

## Forwarding / load-use hazard (`tb_Forwarding_Integration`)

```text
Forwarding Events = 5
Stall Events = 1
PASS: Forwarding Integration
```

## Static branch prediction (`tb_BranchPrediction_Integration`)

```text
Redirects = 3
Correct Backward Predictions = 6
Correct JAL Predictions = 1
PASS: Branch Prediction Integration
```

## Control-flow integration (`tb_ControlFlow_Integration`)

```text
Control-flow integration: 14 PASS, 0 FAIL
CONTROL-FLOW INTEGRATION: ALL PASS
```

## Interpretation

- These counts are observed events in specific test programs, **not** performance measurements or proof that every instruction works.
- `tb_Pipeline.v` prints the register file for the two-instruction `full_test_program.hex` in the uploaded snapshot and does not assert PASS/FAIL.
- No screenshots were included in the ZIP. Use `scripts/wave_forwarding.do` / `scripts/wave_branch_prediction.do` to create real waveform evidence.
