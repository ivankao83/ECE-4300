# MIPS Five-Stage Pipeline (Optimization)

## Design Scope and Assumptions

- **In scope:** The optimized pipeline builds on the previous Full Pipeline assignment by implementing hardware-based data forwarding. Results from the EX/MEM and MEM/WB stages are forwarded directly to the Execute stage to reduce data hazards and unnecessary NOP instructions.
- **Out of scope:** Automatic pipeline stalling, branch prediction, and control hazard detection are not implemented.
- **Assumptions:** The clock and reset are provided by the testbench. The Register File is reset to all 0's. The instruction `0x80000000` is treated as a NOP.
- **Limitations:** Data forwarding cannot resolve all load-use hazards. NOP instructions are still required when loaded data is not yet available.

## Requirements

| Requirement | Description | Verification Method |
|---|---|---|
| REQ-01 | Preserve the functionality of the original five-stage MIPS pipeline. | Simulation |
| REQ-02 | Detect register dependencies between the Execute, Memory, and Writeback stages. | Simulation |
| REQ-03 | Forward ALU results from the EX/MEM latch to the Execute stage. | Simulation |
| REQ-04 | Forward writeback data from the MEM/WB path to the Execute stage. | Simulation |
| REQ-05 | Give EX/MEM forwarding priority over MEM/WB forwarding for the most recent available result. | Simulation |
| REQ-06 | Prevent forwarding from destination register $0. | Simulation |
| REQ-07 | Reduce the number of NOP instructions and clock cycles. | Waveform Comparison |
| REQ-08 | Preserve the final register and memory values of the original pipeline. | Simulation |
| REQ-09 | Prevent forwarding the EX/MEM ALU result as loaded data during an LW instruction. | Simulation |
| REQ-10 | Support forwarding between dependent arithmetic and logical instructions. | Simulation |
| REQ-11 | Initialize pipeline registers and control signals to prevent unknown values during simulation. | Waveform Analysis |

## Architecture

The optimized pipeline uses the same five stages from the previous assignment. A forwarding unit and two additional multiplexers are added to the Execute stage to resolve data hazards between dependent instructions.

The original pipeline requires NOP instructions between dependent instructions because the result must be written back to the Register File before it can be used. With data forwarding, the result can be sent directly from a later pipeline stage to the Execute stage.

![Optimized Pipeline Schematic](images/Schema_Optimized.png)

| Stage | Module | Description |
|---|---|---|
| Fetch (IF) | `Fetch` | Uses the PC to read the instruction and calculates PC + 4. |
| Decode (ID) | `decode` | Reads the registers, generates control signals, and passes the source register addresses to the Execute stage. |
| Execute (EX) | `execute` | Selects the forwarded data, performs the ALU operation, and calculates the branch address. |
| Memory (MEM) | `mem_stage` | Reads or writes data memory and determines if a branch should happen. |
| Writeback (WB) | `writeback` | Selects the memory data or ALU result and sends it to the Register File and forwarding path. |

### Data Hazards

The original Full Pipeline does not implement hardware-based data forwarding. A read-after-write (RAW) data hazard occurs when an instruction needs the result of a previous instruction that has not completed the Writeback stage.

The original instruction memory contained 24 entries, of which only seven were useful LW and ADD instructions. The remaining 17 entries were NOP-like instructions, including placeholders after the last useful instruction.

The objective of this optimization is to reduce unnecessary NOP instructions while maintaining correct instruction execution.

### Forwarding Unit

The forwarding unit compares the source register addresses (Rs and Rt) from the ID/EX latch with the destination register addresses from the EX/MEM and MEM/WB latches.

The `RegWrite` signals are checked to make sure the previous instructions are writing to the Register File. Register $0 is excluded from forwarding.

The forwarding unit generates two control signals, `ForwardA` and `ForwardB`, which select the values used by the Execute stage.

| ForwardA / ForwardB | Selected Data |
|---|---|
| `00` | Original register value from the ID/EX latch. |
| `01` | Writeback data from the MEM/WB path. |
| `10` | ALU result from the EX/MEM latch. |

If both EX/MEM and MEM/WB contain a matching destination register, the EX/MEM result takes priority when available because it belongs to the more recent instruction.

The `EX_MEM_MemRead` signal prevents the ALU result of an LW instruction from being forwarded as loaded data.

### Timing or Behavioral Summary

Each instruction still passes through the five stages of the pipeline. However, dependent instructions no longer need to wait for every previous ALU result to reach the Writeback stage.

The EX/MEM ALU result and the selected MEM/WB writeback data are sent back to the Execute stage. The forwarding multiplexers select the correct values before the ALU performs its operation.

The forwarded second register operand is also passed to the EX/MEM latch so it can be used as write data for SW instructions.

## Implementation

### Source Code

| File | Description |
|---|---|
| [mips_pipeline.v](src/mips_pipeline.v) | Connects all five stages and the forwarding paths. |
| [forwarding_unit.v](src/forwarding_unit.v) | Detects register dependencies and generates ForwardA and ForwardB. |
| [Fetch.v](src/Fetch.v) | Connects the Fetch stage modules. |
| [program_counter.v](src/program_counter.v) | Stores the current PC. |
| [fetch_adder.v](src/fetch_adder.v) | Calculates PC + 4. |
| [fetch_mux.v](src/fetch_mux.v) | Chooses PC + 4 or the branch address. |
| [instruction_mem.v](src/instruction_mem.v) | Loads and stores instructions from `instr.mem`. |
| [fetch_latch.v](src/fetch_latch.v) | IF/ID Latch. |
| [Decode.v](src/Decode.v) | Connects the Decode stage and passes source register addresses. |
| [control.v](src/control.v) | Generates control signals. |
| [regfile.v](src/regfile.v) | Reads and writes register values. |
| [signExtend.v](src/signExtend.v) | Extends immediate values to 32 bits. |
| [idExLatch.v](src/idExLatch.v) | ID/EX Latch with source register addresses. |
| [execute.v](src/execute.v) | Connects the Execute stage and forwarding multiplexers. |
| [alu.v](src/alu.v) | Performs the ALU operations. |
| [alu_control.v](src/alu_control.v) | Selects the ALU operation from ALUOp and funct. |
| [ex_adder.v](src/ex_adder.v) | Calculates the branch address. |
| [ex_mux.v](src/ex_mux.v) | Selects the ALU input and destination register. |
| [ex_mem.v](src/ex_mem.v) | EX/MEM Latch. |
| [mem_stage.v](src/mem_stage.v) | Connects the Memory stage modules. |
| [data_memory.v](src/data_memory.v) | Loads and stores data from `data.mem`. |
| [and.v](src/and.v) | Combines Branch and Zero to make PCSrc. |
| [mem_wb_latch.v](src/mem_wb_latch.v) | MEM/WB Latch. |
| [writeback.v](src/writeback.v) | Connects the Writeback stage. |
| [wb_mux.v](src/wb_mux.v) | Chooses the memory data or ALU result. |
| [instr.mem](testbench/imports/Desktop/instr.mem) | Instructions for the optimized test program. |
| [data.mem](testbench/imports/Desktop/data.mem) | Initial data memory values. |
| [mips_pipeline_tb.v](testbench/mips_pipeline_tb.v) | Tests the optimized pipeline. |

### Implementation Notes

The modules are written in Verilog and connected in Vivado. Most of the modules from the previous Full Pipeline assignment were reused.

The Decode stage and ID/EX latch were modified to pass the Rs register address (`instr[25:21]`) to the Execute stage. The Execute stage was modified to include the forwarding unit and two forwarding multiplexers.

`mips_pipeline.v` connects the ALU result, destination register addresses, RegWrite signals, and selected writeback data from the later stages back to the Execute stage.

During simulation, unknown X values were observed in both the original and optimized pipelines. Changes were made to the ALU, reset connections, and pipeline register initialization.

After rerunning the simulations, the displayed unknown values were eliminated while maintaining the correct final register values.

## Verification

### Verification Strategy

Behavioral Simulation in Vivado is used to compare the original Full Pipeline with the optimized pipeline.

Both pipelines execute the same useful LW and ADD instructions. The Register File values, ALU results, forwarding control signals, and number of clock cycles are compared to determine whether the optimization improves performance without affecting correctness.

Additional arithmetic and logical instructions are tested using a modified example from Section 4.8 of the textbook, Data Hazards: Forwarding versus Stalling.

### Test 1: Original Instruction Sequence

The instruction memory from the original Full Pipeline was modified to reduce the number of NOP instructions between dependent ADD instructions.

| Instruction | Assembly | Expected Result |
|---|---|---|
| `8c010001` | `lw $1, 1($0)` | $1 = 1 |
| `8c020002` | `lw $2, 2($0)` | $2 = 2 |
| `8c030003` | `lw $3, 3($0)` | $3 = 3 |
| `80000000` | `nop` | No change |
| `80000000` | `nop` | No change |
| `00220820` | `add $1, $1, $2` | $1 = 3 |
| `80000000` | `nop` | No change |
| `00230820` | `add $1, $1, $3` | $1 = 6 |
| `00210820` | `add $1, $1, $1` | $1 = 12 |
| `00200820` | `add $1, $1, $0` | $1 = 12 |

The expected final register values are:

| Register | Expected Value |
|---|---|
| $0 | 0 |
| $1 | 12 |
| $2 | 2 |
| $3 | 3 |

### NOP Configuration Testing

Three different instruction memory configurations were tested to determine how many NOP instructions could be removed without affecting correctness.

| Test Configuration | Final Value of $1 | Result |
|---|---|---|
| No NOPs between useful instructions | 10 | Fail |
| One NOP after the LW instructions | 2 | Fail |
| Two NOPs after the LW instructions | 12 | Pass |

The results show that forwarding can resolve dependencies between ADD instructions, but additional NOP instructions are still required for load-use hazards in our current implementation.

### Original Full Pipeline Waveform

The first timing diagram shows the original Full Pipeline without data forwarding. NOP instructions are placed between dependent instructions to allow the previous results to reach the Writeback stage.

![Original Full Pipeline](images/Full_pipeline.png)

The final useful instruction completes Writeback at approximately 235 ns.

### Optimized Pipeline Waveform

The second timing diagram shows the optimized pipeline with data forwarding. Dependent ADD instructions can execute closer together because ALU results are forwarded directly to the Execute stage.

![Optimized Pipeline with Data Forwarding](images/Optimized_data_forwarding.png)

The final useful instruction completes Writeback at approximately 135 ns.

During simulation, `ForwardA` selected `00`, `01`, and `10`, while `ForwardB` selected `00` and `10`. This confirms that the forwarding paths were selected during instruction execution.

The final register values remained $1 = 12, $2 = 2, and $3 = 3, matching the original pipeline.

### Test 2: Textbook-Based Instruction Sequence

An additional instruction sequence was selected from Section 4.8 of the textbook to verify dependencies between different arithmetic and logical instructions.

The original textbook example was modified to use the initial register values provided by our data memory.

Three LW instructions are used to initialize registers $1, $2, and $3. Three NOP instructions are placed after the LW instructions to allow the loaded values to become available.

No NOP instructions are placed between the SUB, AND, OR, and ADD instructions.

| Instruction | Assembly | Expected Result |
|---|---|---|
| `8c010001` | `lw $1, 1($0)` | $1 = 1 |
| `8c020002` | `lw $2, 2($0)` | $2 = 2 |
| `8c030003` | `lw $3, 3($0)` | $3 = 3 |
| `80000000` | `nop` | No change |
| `80000000` | `nop` | No change |
| `80000000` | `nop` | No change |
| `00612022` | `sub $4, $3, $1` | $4 = 2 |
| `00832824` | `and $5, $4, $3` | $5 = 2 |
| `00243025` | `or $6, $1, $4` | $6 = 3 |
| `00a63820` | `add $7, $5, $6` | $7 = 5 |

### Register Dependencies

| Instruction | Dependency | Forwarding Path |
|---|---|---|
| `sub $4, $3, $1` | Uses the values loaded by LW. | Register File |
| `and $5, $4, $3` | Uses the result of SUB. | EX/MEM |
| `or $6, $1, $4` | Uses the result of SUB. | MEM/WB |
| `add $7, $5, $6` | Uses the results of AND and OR. | MEM/WB and EX/MEM |

The final ADD instruction tests forwarding from both EX/MEM and MEM/WB at the same time.

### Textbook-Based Simulation Results

| Register | Expected Value | Actual Value | Result |
|---|---|---|---|
| $1 | 1 | 1 | Pass |
| $2 | 2 | 2 | Pass |
| $3 | 3 | 3 | Pass |
| $4 | 2 | 2 | Pass |
| $5 | 2 | 2 | Pass |
| $6 | 3 | 3 | Pass |
| $7 | 5 | 5 | Pass |

Both `ForwardA` and `ForwardB` were observed selecting the `01` and `10` forwarding paths during simulation.

The final register values matched the expected results, and no unknown X values were observed in the displayed timing diagram.

This verifies that the forwarding implementation can handle dependencies between SUB, AND, OR, and ADD instructions without requiring NOPs between them.

The SW instruction from the original textbook example was excluded because its memory address had not been verified with our data memory.

### Performance Comparison

The performance of the optimized pipeline was measured using the last useful instruction completing the Writeback stage.

Both simulations used the same 10 ns clock period.

| Measurement | Original Pipeline | Optimized Pipeline |
|---|---|---|
| Data Forwarding | Not implemented | Implemented |
| EX/MEM Forwarding | No | Yes |
| MEM/WB Forwarding | No | Yes |
| Useful Instructions | 7 | 7 |
| Clock Period | 10 ns | 10 ns |
| Final Useful Writeback | 235 ns | 135 ns |
| Clock Cycles | 23 | 13 |
| Final Value of $1 | 12 | 12 |
| Final Value of $2 | 2 | 2 |
| Final Value of $3 | 3 | 3 |
| Automatic Pipeline Stalling | No | No |

Clock cycle reduction:

```
23 - 13 = 10 clock cycles
```

Percentage reduction:

```
(23 - 13) / 23 × 100 = 43.48%
```

Execution speedup at the same clock period:

```
23 / 13 = 1.77x
```

The optimized pipeline reduces the number of clock cycles required to complete the original instruction sequence by approximately **43.5%**, achieving a **1.77x execution speedup** at the same simulated clock period while maintaining the correct final register values.

## Reproduction Instructions

### Tools and Versions

- **Tool:** Xilinx Vivado 2025.2
- **Language:** Verilog HDL
- **Operating System:** Windows

### Build and Run

1. Open Vivado and create an RTL project.
2. Add all Verilog files from the `src` folder under Design Sources.
3. Add `instr.mem` and `data.mem` from `testbench/imports/Desktop` to the project so `$readmemb` can find them.
4. Set `mips_pipeline.v` as the top design module.
5. Add `mips_pipeline_tb.v` under Simulation Sources.
6. Run Behavioral Simulation.
7. Add ForwardA, ForwardB, ALU results, and the Register File values to the waveform.
8. Restart and rerun the simulation.
9. Compare the results and clock cycles with the original Full Pipeline.
10. Replace the instruction sequence in `instr.mem` with the textbook-based test sequence to verify additional forwarding conditions.
11. Preserve sufficient trailing NOP entries to allow the final useful instruction to complete Writeback.

The testbench can be found [here](testbench/mips_pipeline_tb.v).

## Repository Organization

```text
Optimization/
├── README.md
├── src/
│   ├── mips_pipeline.v
│   ├── forwarding_unit.v
│   ├── Fetch.v
│   ├── program_counter.v
│   ├── fetch_adder.v
│   ├── fetch_mux.v
│   ├── instruction_mem.v
│   ├── fetch_latch.v
│   ├── Decode.v
│   ├── control.v
│   ├── regfile.v
│   ├── signExtend.v
│   ├── idExLatch.v
│   ├── execute.v
│   ├── alu.v
│   ├── alu_control.v
│   ├── ex_adder.v
│   ├── ex_mux.v
│   ├── ex_mem.v
│   ├── mem_stage.v
│   ├── data_memory.v
│   ├── and.v
│   ├── mem_wb_latch.v
│   ├── writeback.v
│   └── wb_mux.v
├── testbench/
│   ├── mips_pipeline_tb.v
│   └── imports/
│       └── Desktop/
│           ├── instr.mem
│           └── data.mem
└── images/
    ├── Full_pipeline.png
    ├── Optimized_data_forwarding.png
    └── Schema_Optimized.png
```

## Known Issues and Future Improvements

- **Load-use hazards:** Forwarding alone cannot resolve all dependencies involving LW instructions. Two NOPs were required after the LW instructions in the original test sequence, while three were required in the textbook-based test.
- **Hazard detection:** An automatic hazard detection unit could be implemented to stall the pipeline when the required data is not available.
- **Control hazards:** Branch prediction and pipeline flushing could be implemented to improve branch instruction performance.
- **Additional verification:** More test programs involving SW, BEQ, and different register dependencies could be used to further verify the forwarding implementation.
- **Critical path delay:** Additional forwarding logic and multiplexers may increase the critical path delay. Timing analysis could be performed to determine how the optimization affects the maximum clock frequency.

## Conclusion

Hardware-based data forwarding was successfully implemented in the five-stage MIPS pipeline. The forwarding unit allows results from the EX/MEM and MEM/WB stages to be sent directly to the Execute stage, reducing unnecessary NOP instructions between dependent arithmetic instructions.

The optimized pipeline completed the original instruction sequence in 13 clock cycles compared to 23 clock cycles in the original pipeline, resulting in a 43.5% reduction in clock cycles.

Additional textbook-based testing verified forwarding between SUB, AND, OR, and ADD instructions. Both forwarding paths were used, and the final register values matched the expected results.

Although load-use hazards still require manually inserted NOP instructions, the optimization improves pipeline performance while maintaining correct results for the tested instruction sequences.

## References

- Patterson and Hennessy, Computer Organization and Design, Section 4.8: Data Hazards: Forwarding versus Stalling.
- ECE 4300 Multicycle and Hazard lecture slides.
- ECE 4300 Instruction Set Architecture lecture slides.
- MIPS Converter.
- Xilinx Vivado Behavioral Simulation.
- ChatGPT (assistance with instruction translation and understanding forwarding concepts).
