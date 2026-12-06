# Project 2: Pipelined RISC-V processor

The project connects a VHDL processor datapath to the course simulation environment. Both submitted builds share the pipeline registers, control logic, memory, and test programs. They select different top-level wrappers.

- [Hardware submission](src/TopLevel/RISCV_Processor.vhd) provides the default top level.
- [Software submission wrapper](variants/software/RISCV_Processor.vhd) replaces the default top level when reproducing that submission.
- The [testbenches](test/) and [RISC-V assembly programs](riscv/) exercise the processor at the component and instruction level.

Compile only one top-level wrapper at a time. Keep the matching support modules in [src](src/) and use the course simulator setup.
