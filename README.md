# FPGA BRAM Convolution

An EBAZ4205/Zynq coursework design for two-dimensional convolution using block RAM. It includes the simulation project, the board-level block design, and the processor-side C code.

- [Simulation](simulation/) contains the VHDL algorithm and testbench.
- [Hardware](hardware/) contains the Vivado project, custom module, and IP configuration for the block design.
- [Software](software/) contains the processor-side code that interacts with the mapped hardware.

Open the simulation `.xpr` to run the testbench. For the board build, open the hardware project in Vivado, regenerate the block-design outputs and bitstream, then export the platform and use the C sources in a Vitis application.

```mermaid
flowchart LR
    ARM[Zynq processor] --> AXI[AXI interconnect]
    AXI --> BRAM[Block RAM]
    BRAM --> RTL[VHDL convolution datapath]
    RTL --> BRAM
```
