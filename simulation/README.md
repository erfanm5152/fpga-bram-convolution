# BRAM and accelerator simulation

## Problem and solution

Verify the compute logic and BRAM handshake in a testbench. The BRAM model starts with a sparse 6×6 tile and a signed 3×3 kernel. The bench holds `Start` high, drives a 10 ns clock, and connects the memory and accelerator interfaces.

Open [the Vivado project](temp.xpr) and set `bram_tb` as the simulation top. Monitor `Addr_bram`, the write enables, the signed `din_bram` result and `Done`. The write sequence fills result word offsets 45 through 60. The verification figure was generated with GHDL from a temporary copy that spaces the physical time literals.

![Observed input, kernel and BRAM results](../docs/bram-result.png)
