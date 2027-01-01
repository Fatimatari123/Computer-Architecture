# Original RISC-V Single-Cycle Processor

This guide documents the original single-cycle RISC-V CPU submission preserved in **[`24i-6557_coa_project.zip`](24i-6557_coa_project.zip)**. This archive remains separate from the later five-stage pipelined implementation.

## Architecture

In a single-cycle processor, each instruction passes through the datapath during one clock cycle. The design fetches the instruction, decodes its control signals, reads the register operands, performs ALU and branch operations, accesses data memory for load/store instructions, selects the write-back result, and updates the program counter.

```mermaid
flowchart LR
    PC[Program Counter] --> IMEM[Instruction Memory]
    IMEM --> CU[Control and Immediate Decode]
    IMEM --> RF[Register File]
    RF --> ALU[ALU / Branch Logic]
    CU --> ALU
    ALU --> DMEM[Data Memory]
    ALU --> WB[Write-back Selection]
    DMEM --> WB
    WB --> RF
    ALU --> PC
```

*This is a simplified functional diagram, not a cycle-accurate wiring schematic.*

## What is inside the original archive?

| Archive location | Contents |
|---|---|
| `Logisim/RISC_V_Processor.circ` | Original RISC-V processor circuit for Logisim |
| `Logisim/cpu_test.hex` | Instruction image for the Logisim design |
| `Verilog Modules/Processor.v` | Original Verilog processor module |
| `Verilog Modules/PC.v`, `IMEM.v`, `ControlUnit.v`, `ImmGen.v` | PC, instruction fetch and decode modules |
| `Verilog Modules/RegisterFile.v`, `ALU.v`, `BranchComparator.v`, `DMEM.v` | Register, execution, branch and data-memory modules |
| `Verilog Modules/Adder_*.v`, `Logic32.v`, `Shifter_32bit.v` | Supporting datapath modules |
| `Verilog Modules/tb_Processor.v` | Original processor testbench |
| `Verilog Modules/imem_test.hex` | Instruction-memory test data |
| `PROJECT TESTINGS.pdf` | Testing and results document supplied with the original submission |

## How to open and run

**Logisim circuit:** Download and extract the ZIP archive, open `Logisim/RISC_V_Processor.circ` using a compatible Logisim installation, and use the included instruction image as required by the circuit.

**Verilog / ModelSim:** Extract the archive and use **its own** `Verilog Modules` folder as the simulator working directory, so relative HEX-file references can resolve. Then compile the `.v` files and run the included `tb_Processor` testbench:

```tcl
vlib work
vmap work work
vlog *.v
vsim work.tb_Processor
run -all
```

Inspect the register, memory, and PC activity against the testbench and the original `PROJECT TESTINGS.pdf`. The above commands describe how to run the archived source; this README does not claim that the archive was re-simulated during this documentation update.

## Extended pipelined processor

The enhanced design is maintained separately in **[`COAL-Final-Version/`](COAL-Final-Version/)**. It adds five pipeline stages, forwarding, load-use stalling, branch prediction, and branch-misprediction recovery. See its [README](COAL-Final-Version/README.md) for the simulator scripts and verified integration tests.
