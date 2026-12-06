# Processor RTL

[RISCV_types.vhd](RISCV_types.vhd) defines the shared VHDL types. The [TopLevel directory](TopLevel/) contains the processor wrappers, fetch and control logic, pipeline registers, ALU, register file, and memory.

Choose one of the [submission wrappers](../README.md) before compiling the testbench. The wrappers select the appropriate processor configuration while sharing the component implementations.
