# Board-level design

## Problem and solution

Connect the processing system, shared storage and custom accelerator. The Vivado block design uses an AXI-accessible BRAM controller for the processor side, custom convolution RTL on the compute side, and GPIO for control and completion. The board project also includes device constraints and debug IP configuration.

Open [the Vivado project](EBAZ4205_Test_Ver1.xpr) and generate outputs for the block design before building the bitstream. Review the memory and GPIO address assignments when exporting the hardware platform. [Block design](EBAZ4205_Test_Ver1.srcs/sources_1/bd/BLK1/BLK1.bd) · [Custom VHDL](EBAZ4205_Test_Ver1.srcs/sources_1/new/Mult_Ver1.vhd)
