> **COAL Bonus Project — Final Verilog Source & Verification:** [Open `COAL-Final-Version`](COAL-Final-Version/README.md). This folder contains the updated five-stage CPU, forwarding, load-use hazard detection, static branch prediction, testbenches, ModelSim scripts and recorded test outcomes. The material further down this page describes earlier milestones; the final project's current two-instruction `full_test_program.hex` differs from the earlier 49-instruction reference.

# Computer-Architecture
Contains Computer architecture Labs and the tasks done
# RISC-V Processor in Verilog

A Verilog implementation of a RISC-V processor in both **single-cycle** and **five-stage pipelined** architectures, with supporting datapath/control modules, instruction-memory images, and ModelSim testbenches.

## Architecture

### Five-stage pipeline

The pipelined processor is organized into the conventional stages:

1. **IF — Instruction Fetch**
2. **ID — Instruction Decode / Register Read**
3. **EX — Execute / Branch Decision**
4. **MEM — Data Memory Access**
5. **WB — Write Back**

The current pipelined version uses a **Hazard Unit with interlocks**. It detects source-register dependencies involving instructions in the EX and MEM stages and stalls the front of the pipeline when required. A WB-to-ID write-through path is used. **Data forwarding and branch prediction are not included** in this version.

The design also includes branch comparison and control-transfer support for conditional branches, JAL, and JALR.

## Repository contents

| File | Purpose |
|---|---|
| `Processor.v` | Five-stage pipelined processor |
| `Processor_single_cycle.v` | Single-cycle processor |
| `HazardUnit.v` | EX/MEM dependency detection and stall generation |
| `ControlUnit.v` | Instruction decode and control-signal generation |
| `ALU.v` | Arithmetic and logic operations |
| `BranchComparator.v` | Equality and signed/unsigned less-than comparison |
| `ImmGen.v` | Immediate generation |
| `RegisterFile.v` | 32-register register file |
| `IMEM.v` | Instruction memory |
| `DMEM.v` | Data memory |
| `PC.v` | Program-counter module |
| `Adder*.v`, `Logic32.v`, `Shifter_32bit.v`, `Full_Adder.v`, `Half_adder.v` | Supporting datapath modules |
| `tb_Processor.v` | Testbench for the original pipelined processor program |
| `tb_Processor_SC.v` | Single-cycle processor testbench |
| `tb_HazardUnit.v` | Standalone Hazard Unit testbench |
| `tb_Hazard_Demo.v` | Integrated load-use hazard demonstration |
| `tb_BranchComparator_Control.v` | Branch comparator and control-unit tests |
| `tb_ControlFlow_Integration.v` | Pipelined branch/JAL/JALR integration test |
| `full_test_program.hex` | Original 49-instruction program for Verilog `$readmemh` |
| `cpu_test.hex`, `hazard_test.hex`, `imem_test.hex` | Additional instruction-memory test images |

## Requirements

- ModelSim / QuestaSim with Verilog support
- All project `.v` files and the required `.hex` file in the simulator working directory

## Compile

Open the project directory in ModelSim and run:

```tcl
vlib work
vmap work work
vlog *.v
```

If the `work` library already exists, it is not necessary to recreate it. The project was also refreshed in ModelSim with `vlog -refresh`; the reported result was **24 compiles, 0 failed, 0 errors, 0 warnings**.

## Run the testbenches

Run each test separately. If a simulation is already active, stop it first with `quit -sim`.

### 1. Standalone Hazard Unit

```tcl
vsim work.tb_HazardUnit
run -all
```

Recorded result:

```text
HazardUnit tests: 17 PASS, 0 FAIL
HAZARD UNIT TESTBENCH: ALL PASS
```

The tests cover EX- and MEM-stage dependencies, rs1/rs2 source use, no-dependency behavior, x0 exclusion, and source-register handling for common instruction types.

### 2. Integrated load-use hazard demonstration

```tcl
vsim work.tb_Hazard_Demo
run -all
```

This demonstration exercises a dependent instruction sequence in the processor. The observed waveform showed stall activity and the pipeline hold/bubble behavior. The final `x3` value should be compared with the expected value printed by the testbench:

```text
x3 = 0000000a (expected 0000000a)
```

### 3. Branch comparator and control unit

```tcl
vsim work.tb_BranchComparator_Control
run -all
```

Recorded result:

```text
Branch/Control tests: 19 PASS, 0 FAIL
BRANCH/CONTROL TESTBENCH: ALL PASS
```

The tests cover signed/unsigned comparisons, BEQ, BNE, BLT, BGE, BLTU, BGEU, and unconditional JAL/JALR redirect control.

### 4. Pipelined control-flow integration

```tcl
vsim work.tb_ControlFlow_Integration
run -all
```

Recorded result:

```text
Control-flow integration: 14 PASS, 0 FAIL
CONTROL-FLOW INTEGRATION: ALL PASS
```

The integration test checks branch decisions, JAL/JALR link addresses, and suppression of wrong-path instructions through final register values.

### 5. Original 49-instruction pipelined program

```tcl
vsim work.tb_Processor
run 1200
```

The recorded simulation results were compared with the Logisim reference:
- All 32 register values matched.
- The first 12 data-memory bytes matched.
- The final JAL-to-self loop at address `0x000000C0` was observed.

The original program is retained in `full_test_program.hex`.

### 6. Single-cycle processor

```tcl
vsim work.tb_Processor_SC
run -all
```

Use the single-cycle testbench and its simulation output to inspect the single-cycle implementation separately.

## Important notes

- Keep `full_test_program.hex` in the ModelSim current working directory. `IMEM.v` reads it using `$readmemh("full_test_program.hex", Memory)`.
- The Verilog HEX file must be **headerless**. Do not add the Logisim `v2.0 raw` header.
- Keep the original 49-instruction program unchanged.
- The integrated hazard demonstration may initialize instruction-memory words from its testbench for that simulation; this does not edit the HEX file on disk.
- ModelSim-generated files such as `work/`, `vsim.wlf`, and temporary WLF files are simulator artifacts and are not source files.
- The WLF warnings previously seen (`vsim-WLF-5000` / `vsim-WLF-5001`) indicate that a waveform file was already in use; ModelSim selected an alternate WLF file. They are distinct from Verilog compiler warnings.
- Test results above reflect the reported ModelSim runs. Re-run the commands in your own simulator if you need a fresh verification record.

## Verification summary

| Verification | Reported result |
|---|---|
| ModelSim refresh/compile | 24 compiles, 0 failed, 0 errors, 0 warnings |
| Standalone Hazard Unit | 17 PASS, 0 FAIL |
| Branch Comparator + Control Unit | 19 PASS, 0 FAIL |
| Control-flow integration | 14 PASS, 0 FAIL |
| Original program register results | 32/32 matched |
| Original program data-memory bytes | 12/12 matched |
| Integrated load-use hazard demo | Stall/hold/bubble behavior observed in waveform |


