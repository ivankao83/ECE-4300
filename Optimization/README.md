# Full Pipeline Optimization: Data Forwarding

## Design Scope and Assumptions

Our original five-stage MIPS pipeline used NOPs between dependent instructions to prevent data hazards. Although this worked, it also increased the number of clock cycles needed to complete the program.

For this optimization, we implemented **data forwarding** so the Execute stage could receive results directly from EX/MEM or MEM/WB instead of waiting for Writeback.

Our goal was to remove unnecessary NOPs while keeping the correct results.

**Assumptions and limitations:**
- The processor uses five stages: IF, ID, EX, MEM, and WB.
- Forwarding is controlled by `ForwardA` and `ForwardB`.
- EX/MEM forwarding takes priority over MEM/WB when both have a matching register and the newer result is available.
- Load-use hazards may still require NOPs since automatic stalling was not implemented.
- Both pipelines use a 10 ns clock period.

## Requirements

| Requirement | Description | Verification |
|---|---|---|
| REQ-01 | Produce the same final register values as the original pipeline. | Vivado timing diagrams |
| REQ-02 | Forward data from EX/MEM and MEM/WB when needed. | ForwardA and ForwardB signals |
| REQ-03 | Reduce unnecessary NOPs while maintaining correctness. | Different NOP arrangements |
| REQ-04 | Reduce the number of clock cycles. | Original vs. optimized Writeback timing |
| REQ-05 | Test another instruction sequence from the textbook. | Adapted Section 4.8 example |

## Architecture

We added a forwarding unit that compares the source registers of the instruction in Execute with the destination registers in later pipeline stages.

The forwarding signals control the ALU input multiplexers:

- `00`: Use the original value from ID/EX.
- `10`: Forward the ALU result from EX/MEM.
- `01`: Forward the Writeback value from MEM/WB.

This allows dependent arithmetic instructions to execute closer together without waiting for the previous instruction to reach Writeback.

### Modified Pipeline Diagram

![Modified pipeline with data forwarding](images/Schema_Optimized.png)

## Implementation

### Source Code

| File | Description |
|---|---|
| [forwarding_unit.v](src/forwarding_unit.v) | Detects dependencies and generates ForwardA and ForwardB. |
| [execute.v](src/execute.v) | Selects the correct forwarded operands for the ALU. |
| [Decode.v](src/Decode.v) | Handles instruction decoding and register reads. |
| [idExLatch.v](src/idExLatch.v) | Passes register information into Execute. |
| [ex_mem.v](src/ex_mem.v) | Stores results and destination register information. |
| [mem_stage.v](src/mem_stage.v) | Handles the Memory stage. |
| [mem_wb_latch.v](src/mem_wb_latch.v) | Stores information for Writeback. |
| [mips_pipeline.v](src/mips_pipeline.v) | Connects the pipeline stages and forwarding logic. |
| [alu.v](src/alu.v) | Performs arithmetic and logic operations. |
| [instr.mem](instr.mem) | Main optimized instruction sequence. |
| [data.mem](data.mem) | Initializes the data memory. |

### Implementation Notes

We updated the necessary pipeline modules to pass register information and forward results to the ALU. We also made changes to the reset and initialization logic after noticing unknown X values in our simulations.

For our main test, we kept the same seven useful LW and ADD instructions from the original `instr.mem` and removed unnecessary NOPs between the ADD instructions.

## Verification

### Verification Strategy

We used Vivado Behavioral Simulation to check the forwarding signals, ALU results, final register values, and clock cycles.

We also tested different NOP arrangements to see how many were still needed.

### NOP Testing

| Test | Final value of `$1` | Result |
|---|---|---|
| No NOPs between useful instructions | 10 | Fail |
| One NOP after LW | 2 | Fail |
| Two NOPs after LW | 12 | Pass |

We found that removing all the NOPs or leaving only one caused incorrect results. Keeping two NOPs after the LW instructions allowed the pipeline to produce the expected values of `$1 = 12`, `$2 = 2`, and `$3 = 3`.

We did not need NOPs between the dependent ADD instructions because forwarding handled those dependencies.

### Performance Comparison

| Measurement | Original | Optimized |
|---|---|---|
| Clock period | 10 ns | 10 ns |
| Final useful Writeback | 235 ns | 135 ns |
| Clock cycles | 23 | 13 |
| Final `$1` | 12 | 12 |

Our optimized pipeline completed the same useful instructions **10 clock cycles earlier**, reducing the completion cycle count by approximately **43.5%** while still producing the correct results.

### Timing Diagrams

**Original FullPipeline**

![Original FullPipeline timing diagram](images/UpdatedFullPipeline.png)

The final useful instruction completed Writeback at approximately 235 ns.

**Optimized FullPipeline**

![Optimized FullPipeline timing diagram](images/UpdatedOptimization.png)

The final useful instruction completed Writeback at approximately 135 ns. The timing diagram also shows the forwarding signals being selected during dependent instructions.

### Additional Textbook Test

We also tested another instruction sequence based on **Section 4.8: Data Hazards: Forwarding versus Stalling** from our textbook.

We modified the example to use the values loaded by our original `instr.mem` and tested SUB, AND, OR, and ADD instructions.

For this test, we needed three NOPs after the LW instructions, but no NOPs between the dependent arithmetic instructions.

| Register | Expected | Actual |
|---|---|---|
| `$4` | 2 | 2 |
| `$5` | 2 | 2 |
| `$6` | 3 | 3 |
| `$7` | 5 | 5 |

All four arithmetic results were correct. We also observed `ForwardA` and `ForwardB` selecting both `10` and `01`, confirming that the EX/MEM and MEM/WB forwarding paths were being used.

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
5. Check the final register values and ForwardA/ForwardB signals.
6. Compare the results with the original FullPipeline timing diagram.

The adapted textbook test used a separate instruction sequence with three NOPs after the LW instructions. Its results are also documented in our optimization report.

## Repository Organization

```text
Optimization/
├── images/
│   ├── Schema_Optimized.png
│   ├── UpdatedFullPipeline.png
│   └── UpdatedOptimization.png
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
├── instr.mem
├── data.mem
└── README.md
```

## Known Issues and Future Improvements

Our forwarding unit reduces unnecessary NOPs between dependent arithmetic instructions, but some load-use hazards still require NOPs.

A future improvement would be adding a hazard detection unit to automatically stall the pipeline when needed. We could also test more instruction combinations, including store and branch dependencies.
