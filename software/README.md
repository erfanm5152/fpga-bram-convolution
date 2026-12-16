# Processor-side BRAM driver

## Problem and solution

Pass a matrix and kernel from the processor to the accelerator and print the result. The application writes the input in row-major order, places the kernel immediately after it and uses a separate output region after the kernel. It signals `Start` through GPIO, waits for `Done`, and reads the output words back over the mapped BRAM interface.

| Region | Offset from the mapped base |
| --- | ---: |
| Input image | 0 bytes |
| Kernel | 144 bytes |
| Results | 180 bytes |

Build the [application](RAMs.c) with the BSP associated with the exported board design. The driver uses the generated address definitions and the UART console for output. Its bundled full matrix differs from the sparse simulation fixture shown in the root README.
