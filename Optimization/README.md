# Full Pipeline Optimization: Data Forwarding

## Design Scope and Assumptions

Our original five-stage MIPS pipeline used NOPs between dependent instructions to prevent data hazards. Although this worked, it increased the number of clock cycles needed to complete the program.

For this optimization, we added **data forwarding** so the Execute stage could receive results directly from EX/MEM or MEM/WB instead of waiting until Writeback. Our goal was to remove unnecessary NOPs while keeping the correct results.

**Assumptions and limitations:**
- The pipeline has five stages: IF, ID, EX, MEM, and WB.
- `ForwardA` and `ForwardB` control which values are sent to the ALU.
- EX/MEM takes priority over MEM/WB when both contain a matching destination register and the newer result is available.
- Some load-use hazards still require NOPs because automatic stalling was not implemented.
- Both pipelines use a 10 ns clock period.

## Requirements

| Requirement | Description | Verification |
|---|---|---|
| REQ-01 | Produce the same final register values as the original pipeline. | Vivado timing diagrams |
| REQ-02 | Forward data from EX/MEM and MEM/WB when needed. | ForwardA and ForwardB |
| REQ-03 | Reduce unnecessary NOPs without affecting correctness. | NOP testing |
| REQ-04 | Reduce the number of clock cycles. | Writeback timing comparison |
| REQ-05 | Test another instruction sequence based on the textbook. | Adapted Section 4.8 test |

## Architecture

We added a forwarding unit that compares the source registers of the instruction in Execute with the destination registers of instructions in later stages.

The forwarding signals select the ALU inputs:

- `00`: Use the original value from ID/EX.
- `10`: Forward the result from EX/MEM.
- `01`: Forward the Writeback value from MEM/WB.

This allows dependent arithmetic instructions to execute closer together without waiting for the previous instruction to complete Writeback.

### Modified Pipeline Diagram

![Modified pipeline with data forwarding](images/Schema_Optimized.png)

## Implementation

### Source Code

| File | Description |
|---|---|
| [forwarding_unit.v](src/forwarding_unit.v) | Detects dependencies and generates ForwardA and ForwardB. |
| [execute.v](src/execute.v) | Selects forwarded operands for the ALU. |
| [Decode.v](src/Decode.v) | Handles instruction decoding and register reads. |
| [idExLatch.v](src/idExLatch.v) | Passes register information to Execute. |
| [ex_mem.v](src/ex_mem.v) | Stores results and destination register information. |
| [mem_stage.v](src/mem_stage.v) | Handles the Memory stage. |
| [mem_wb_latch.v](src/mem_wb_latch.v) | Stores Writeback information. |
| [mips_pipeline.v](src/mips_pipeline.v) | Connects the pipeline stages and forwarding logic. |
| [alu.v](src/alu.v) | Performs arithmetic and logic operations. |
| [instr.mem](instr.mem) | Main optimized instruction sequence with two NOPs. |
| [data.mem](data.mem) | Initializes data memory. |
| [textbook_instr.mem](tests/textbook_instr.mem) | Adapted textbook test with three NOPs. |

### Implementation Notes

We updated the necessary pipeline modules to pass register information and forward results to the ALU. We also updated the reset and initialization logic after noticing unknown X values in the simulations.

For our main test, we kept the same seven useful LW and ADD instructions from the original `instr.mem` and removed unnecessary NOPs between the dependent ADD instructions.

## Verification

### Verification Strategy

We used Vivado Behavioral Simulation to check the forwarding signals, ALU results, final register values, and clock cycles. We also tested different NOP arrangements to see which ones were still necessary.

### NOP Testing

| Test | Final `$1` | Result |
|---|---|---|
| No NOPs between useful instructions | 10 | Fail |
| One NOP after LW | 2 | Fail |
| Two NOPs after LW | 12 | Pass |

Our main optimized sequence needed two NOPs after the LW instructions to produce the correct final register values of `$1 = 12`, `$2 = 2`, and `$3 = 3`. We did not need NOPs between the dependent ADD instructions because forwarding handled those dependencies.

### Performance Comparison

| Measurement | Original | Optimized |
|---|---|---|
| Clock period | 10 ns | 10 ns |
| Final useful Writeback | 235 ns | 135 ns |
| Clock cycles | 23 | 13 |
| Final `$1` | 12 | 12 |

The optimized pipeline completed the same useful instructions **10 clock cycles earlier**, reducing the completion cycle count by approximately **43.5%**.

### Timing Diagrams

**Original FullPipeline**

![Original FullPipeline timing diagram](images/UpdatedFullPipeline.png)

The last useful instruction completed Writeback at approximately 235 ns.

**Optimized FullPipeline**

![Optimized FullPipeline timing diagram](images/UpdatedOptimization.png)

The last useful instruction completed Writeback at approximately 135 ns, while still producing the correct final register values.

### Additional Textbook Test

We also tested another instruction sequence based on **Section 4.8: Data Hazards: Forwarding versus Stalling** from our textbook.

We modified the example to use the values loaded by our original `instr.mem` and tested SUB, AND, OR, and ADD instructions. We kept three NOPs after the LW instructions because two were not enough for this sequence, but we did not need NOPs between the dependent arithmetic instructions.

The complete test file is available here:

[textbook_instr.mem](tests/textbook_instr.mem)

| Register | Expected | Actual |
|---|---|---|
| `$4` | 2 | 2 |
| `$5` | 2 | 2 |
| `$6` | 3 | 3 |
| `$7` | 5 | 5 |

All four arithmetic results matched what we expected. We also observed `ForwardA` and `ForwardB` selecting `10` and `01`, showing that both EX/MEM and MEM/WB forwarding paths were being used.

**Textbook Test Timing Diagram**

![Adapted textbook test timing diagram](images/Textbook_instr.png)

## Reproduction Instructions

### Tools and Versions

- **Software:** Vivado 2025.2
- **Language:** Verilog
- **Simulation:** Behavioral Simulation

### Build and Run

1. Open the optimized FullPipeline project in Vivado.
2. Make sure the updated Verilog modules are included in Design Sources.
3. Use the main optimized `instr.mem` with two NOPs after the LW instructions.
4. Run Behavioral Simulation.
5. Check the final register values and forwarding signals.

To reproduce the textbook test, temporarily replace the contents of the active `instr.mem` with those from [tests/textbook_instr.mem](tests/textbook_instr.mem), restart the simulation, and restore the main `instr.mem` afterward.

## Repository Organization

```text
Optimization/
├── images/
│   ├── Schema_Optimized.png
│   ├── UpdatedFullPipeline.png
│   ├── UpdatedOptimization.png
│   └── Textbook_instr.png
├── src/
│   ├── forwarding_unit.v
│   ├── execute.v
│   ├── Decode.v
│   ├── idExLatch.v
│   ├── ex_mem.v
│   ├── mem_stage.v
│   ├── mem_wb_latch.v
│   ├── mips_pipeline.v
│   └── ... (other pipeline modules)
├── testbench/
├── tests/
│   └── textbook_instr.mem
├── instr.mem
├── data.mem
└── README.md
```

## Known Issues and Future Improvements

Our forwarding unit reduces unnecessary NOPs between dependent arithmetic instructions, but some load-use hazards still require NOPs.

A future improvement would be adding a hazard detection unit to automatically stall the pipeline when needed. We could also test additional instruction combinations, including memory and branch dependencies.
