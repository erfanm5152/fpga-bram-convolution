# BRAM and accelerator simulation

## Problem and solution

Verify the compute logic and BRAM handshake in a testbench. The BRAM model starts with a sparse 6×6 tile and a signed 3×3 kernel. The bench holds `Start` high, drives a 10 ns clock, and connects the memory and accelerator interfaces.

Open [the Vivado project](temp.xpr) and set `bram_tb` as the simulation top. Monitor `Addr_bram`, the write enables, the signed `din_bram` result and `Done`. The write sequence fills result word offsets 45 through 60. The verification figure was generated with GHDL from a temporary copy that spaces the physical time literals.

![Observed input, kernel and BRAM results](../docs/bram-result.png)

## Trace the first result

The testbench fixture's top-left window has left column `0, 103, 253` and right column `178, 253, 253`. The three kernel rows are each `[1, 0, -1]`, so the first output is `(0 + 103 + 253) - (178 + 253 + 253) = -328`. The RTL stores that word at offset 45. The next result shifts the patch one column to the right and writes offset 46.

![Memory layout of the 6-by-6 input, 3-by-3 kernel and 4-by-4 result regions with word and byte offsets](../docs/bram-layout.png)

The simulation addresses one 32-bit word at a time. The processor-side code uses byte addresses, so result word 45 is at byte offset `45 × 4 = 180`. Both sides store arrays row by row. [Initialized BRAM](temp.srcs/sources_1/new/bram.vhd) · [Processor-side offsets](../software/README.md)
