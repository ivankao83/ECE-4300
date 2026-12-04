# ECE 4300 — Computer Architecture

## Project Overview

For this project, we designed and tested a five-stage MIPS pipeline using Verilog and Vivado 2025.2. We started by implementing the individual stages and testing their functionality before connecting them into a complete processor.

The five stages are Instruction Fetch (IF), Instruction Decode (ID), Execute (EX), Memory (MEM), and Writeback (WB).

After completing the FullPipeline, we also implemented data forwarding to reduce unnecessary NOPs caused by data hazards and improve performance.

## Design Scope and Assumptions

Our processor follows the basic five-stage MIPS architecture. Each stage handles a different part of instruction execution, and pipeline registers are used to pass data and control signals between stages.

**Assumptions and limitations:**
- The processor uses 32-bit MIPS instructions and registers.
- The Program Counter normally increments by 4 because each instruction is 4 bytes.
- Instruction and data memory are initialized using memory files.
- Pipeline registers pass information between the different stages.
- Data hazards can occur when instructions depend on results that are not yet available.
- Our final optimization uses forwarding, but automatic hazard detection and stalling were not implemented.

## Requirements

| Requirement | Description | Verification |
|---|---|---|
| REQ-01 | Fetch instructions using the Program Counter. | Fetch simulation |
| REQ-02 | Decode instructions and read register values. | Decode simulation |
| REQ-03 | Perform arithmetic, logic, and address calculations. | Execute simulation |
| REQ-04 | Handle memory operations and select Writeback results. | Memory and Writeback simulation |
| REQ-05 | Connect all five stages into a complete pipeline. | FullPipeline simulation |
| REQ-06 | Reduce unnecessary NOPs using data forwarding. | Optimization simulation |

## Architecture

Our processor follows the five-stage MIPS pipeline:

**IF → ID → EX → MEM → WB**

We developed the stages separately so we could test their functionality before connecting everything together. The project is organized into six parts, with each folder containing its own README, source files, and testing materials.

### 1. Instruction Fetch (IF)

The Fetch stage uses the Program Counter (PC) to determine which instruction to retrieve from instruction memory.

We worked with the PC, instruction memory, adders, and multiplexers to calculate the next instruction address. We also tested the reset behavior, sequential instruction fetching, and branch-related PC changes using Vivado timing diagrams.

More information about the implementation and testing is available in the [Fetch README](Fetch/README.md).

### 2. Instruction Decode (ID)

The Decode stage interprets the fetched instruction, reads the required registers, and generates control signals for the following stages.

We worked with the register file, control logic, sign extension, and pipeline registers to pass the necessary information to Execute. We used simulation to check register addresses, data values, and control signals.

More information is available in the [Decode README](Decode/README.md).

### 3. Execute (EX)

The Execute stage uses the ALU to perform arithmetic, logic, and address calculations.

We worked with the ALU, ALU control, multiplexers, and supporting modules to select the correct operands and operations. We tested the Execute stage using timing diagrams to check that the expected ALU results and signals were produced.

More information is available in the [Execute README](Execute/README.md).

### 4. Memory and Writeback (MEM/WB)

The Memory stage handles memory reads and writes, while the Writeback stage selects the result that needs to be written into the register file.

We worked with data memory, pipeline registers, and Writeback logic to make sure the correct data and destination register information were passed through the stages. We used simulation to check memory-related signals and the selected Writeback results.

More information is available in the [Memory and Writeback README](MemoryandWriteback/README.md).

### 5. FullPipeline

After testing the individual stages, we connected them into our complete five-stage MIPS pipeline.

We used the instructions provided in `instr.mem` to test the processor and checked the timing diagrams to make sure the instructions were moving through the stages correctly.

For our original instruction sequence, the pipeline produced the expected final register values of `$1 = 12`, `$2 = 2`, and `$3 = 3`. However, it relied on NOPs between dependent instructions to prevent data hazards.

More information is available in the [FullPipeline README](FullPipeline/README.md).

### 6. Optimization — Data Forwarding

For our final optimization, we implemented data forwarding to reduce unnecessary NOPs between dependent instructions.

We added a forwarding unit that sends available results from EX/MEM or MEM/WB directly to the Execute stage instead of waiting for Writeback. We tested different NOP arrangements and confirmed that the optimized pipeline could produce the same final results using fewer clock cycles.

For our original instruction sequence, the optimization reduced the completion cycle count from 23 to 13, which is approximately a **43.5% reduction**.

We also tested an adapted textbook example using SUB, AND, OR, and ADD instructions to verify different forwarding dependencies.

More information, including the modified pipeline diagram, Verilog files, and timing diagrams, is available in the [Optimization README](Optimization/README.md).

## Implementation

### Source Code

We used Verilog to implement the different pipeline stages and supporting modules, including the Program Counter, instruction memory, register file, ALU, control logic, data memory, and pipeline registers.

Each stage was tested separately before being connected to the FullPipeline. This helped us identify issues with the signals and make sure the modules were working as expected.

The source code, testbenches, and implementation details are organized in their respective folders.

## Verification

### Verification Strategy

We used **Vivado Behavioral Simulation** throughout the project to verify the different modules and pipeline stages.

We checked the timing diagrams to make sure the instruction addresses, register values, control signals, ALU results, memory signals, and Writeback values matched what we expected.

After completing the FullPipeline, we also compared the original and optimized versions to determine whether forwarding improved performance without affecting correctness.

### Results

The individual stage simulations helped us verify each part before connecting the complete processor.

For the original and optimized FullPipeline, both produced the expected final register values:

| Register | Expected | Observed |
|---|---|---|
| `$1` | 12 | 12 |
| `$2` | 2 | 2 |
| `$3` | 3 | 3 |

After implementing forwarding, the optimized pipeline completed the same useful instructions **10 clock cycles earlier**.

The timing diagrams, test cases, and more detailed results are included in each project's README.

## Reproduction Instructions

### Tools and Versions

- **Software:** Xilinx Vivado 2025.2
- **Language:** Verilog
- **Simulation:** Vivado Behavioral Simulation

### Build and Run

1. Open the corresponding pipeline stage or FullPipeline project in Vivado.
2. Make sure the required Verilog modules are included in Design Sources.
3. Include the appropriate memory initialization files when needed.
4. Run Behavioral Simulation using the corresponding testbench.
5. Check the timing diagrams and compare the outputs with the expected results.

Refer to each folder's README for more information about its implementation and testing.

## Repository Organization

Our repository is organized into six folders, representing the different parts of the project.

| Folder | Description |
|---|---|
| [Fetch](Fetch/README.md) | Instruction fetching and Program Counter logic. |
| [Decode](Decode/README.md) | Instruction decoding, register reads, and control signals. |
| [Execute](Execute/README.md) | ALU operations and execution logic. |
| [MemoryandWriteback](MemoryandWriteback/README.md) | Data memory operations and Writeback logic. |
| [FullPipeline](FullPipeline/README.md) | Complete five-stage MIPS processor. |
| [Optimization](Optimization/README.md) | Data forwarding implementation and performance testing. |

Each folder has its own README with the source files, testing methods, and timing diagrams for that part of the project.

## Known Issues and Future Improvements

Our original FullPipeline relied on NOPs to avoid data hazards between dependent instructions. Implementing forwarding reduced the number of unnecessary NOPs, but some load-use hazards still require them.

A future improvement would be adding a hazard detection unit to automatically stall the pipeline when needed. We could also expand our testing to include more instruction combinations and dependencies.
