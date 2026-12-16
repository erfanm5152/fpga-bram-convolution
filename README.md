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

## Problem and solution

Accelerate sliding-window arithmetic on an image tile without copying each 3×3 patch through the processor. The processor writes a 6×6 input and 3×3 kernel to BRAM. The RTL state machine handles address setup, kernel and patch reads, signed multiply-and-sum, and result writes. It advances across the 4×4 output and raises the completion signal when the last result is written. The calculation multiplies each window by the coefficients in their stored orientation.

![Input, kernel and all 16 signed results from the bundled GHDL simulation](docs/bram-result.png)

All 16 output words written by the simulation match a direct sliding-window calculation from the testbench's input. `Done` asserted at about 5.075 µs. The simulation, board design and processor application each have their own walkthrough. [Simulation](simulation/) · [Hardware](hardware/) · [Software](software/)
