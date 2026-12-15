/******************************************************************************
* Copyright (C) 2023 Advanced Micro Devices, Inc. All Rights Reserved.
* SPDX-License-Identifier: MIT
******************************************************************************/
/*
 * helloworld.c: simple test application
 *
 * This application configures UART 16550 to baud rate 9600.
 * PS7 UART (Zynq) is not initialized by this application, since
 * bootrom/bsp configures it to baud rate 115200
 *
 * ------------------------------------------------
 * | UART TYPE   BAUD RATE                        |
 * ------------------------------------------------
 *   uartns550   9600
 *   uartlite    Configurable only in HW design
 *   ps7_uart    115200 (configured by bootrom/bsp)
 */

#include <stdio.h>
#include "platform.h"
#include "xil_printf.h"
#include "xparameters.h"
#include "sleep.h"

#include "xil_io.h"

#define MATRIX_SIZE 6
#define KERNEL_SIZE 3
#define RESULT_SIZE 1+ MATRIX_SIZE - KERNEL_SIZE

void write_matrix_to_bram(u64 base_addr, int matrix[MATRIX_SIZE][MATRIX_SIZE]) {
    for (int i = 0; i < MATRIX_SIZE; i++) {
        for (int j = 0; j < MATRIX_SIZE; j++) {
            Xil_Out32(base_addr + (i * MATRIX_SIZE + j) * 4, matrix[i][j]);
        }
    }
}

void write_kernel_to_bram(u64 base_addr, int kernel[KERNEL_SIZE][KERNEL_SIZE]) {
    for (int i = 0; i < KERNEL_SIZE; i++) {
        for (int j = 0; j < KERNEL_SIZE; j++) {
            Xil_Out32(base_addr + (i * KERNEL_SIZE + j) * 4, kernel[i][j]);
        }
    }
}

void read_result_from_bram(u64 base_addr, int result[RESULT_SIZE][RESULT_SIZE]) {
    for (int i = 0; i < RESULT_SIZE; i++) {
        for (int j = 0; j < RESULT_SIZE; j++) {
            result[i][j] = Xil_In32(base_addr + (i * RESULT_SIZE + j) * 4);
        }
    }
}

int main() {
    init_platform();

    u64 ADRS_BRAM_MATRIX = XPAR_BRAM_0_BASEADDR;
    u64 ADRS_BRAM_KERNEL = XPAR_BRAM_0_BASEADDR + MATRIX_SIZE * MATRIX_SIZE * 4;
    u64 ADRS_BRAM_RESULT = XPAR_BRAM_0_BASEADDR + MATRIX_SIZE * MATRIX_SIZE * 4 + KERNEL_SIZE * KERNEL_SIZE * 4;

    u64 ADRS_GPIO_Start = XPAR_AXI_GPIO_0_BASEADDR;
    u64 ADRS_GPIO_Done = XPAR_AXI_GPIO_1_BASEADDR;
    u64 ADRS_GPIO_LEDs = XPAR_AXI_GPIO_2_BASEADDR;

    int matrix[MATRIX_SIZE][MATRIX_SIZE] = {
        { 0 , 84 , 178, 253, 172, 80 },
        { 103 ,241 ,253 ,253 ,253 ,238} ,
        { 253 ,253 ,253 ,253 ,253 ,253} ,
        { 253 ,253 ,253 ,253 ,253 ,240},
        { 253 ,253 ,253 ,226 ,114 ,85 } ,
        { 253 ,253 ,221 , 45 , 0 , 0 }
    };

    int kernel[KERNEL_SIZE][KERNEL_SIZE] = {
        {1, 0, -1},
        {1, 0, -1},
        {1, 0, -1}
    };

    int result[RESULT_SIZE][RESULT_SIZE];

    xil_printf("Test Started : \n\r");

    // Reset start signal and LEDs
    Xil_Out8(ADRS_GPIO_Start, 0);
    Xil_Out8(ADRS_GPIO_LEDs, 0);

    // Write matrices to BRAM
    xil_printf("Writing matrices to BRAM...\n");
    write_matrix_to_bram(ADRS_BRAM_MATRIX, matrix);
    write_kernel_to_bram(ADRS_BRAM_KERNEL, kernel);

    // Check if data is stored correctly in BRAM
    xil_printf("Check Data Storage In BRAM : ");
    if (Xil_In32(ADRS_BRAM_MATRIX) == matrix[0][0] && Xil_In32(ADRS_BRAM_MATRIX + 4) == matrix[0][1]) {
        xil_printf("BRAM Data OK :D \n");
    } else {
        xil_printf("BRAM Data not OK :(( \n");
    }

    // Indicate that the process is starting
    Xil_Out8(ADRS_GPIO_LEDs, 1);

    // Start convolution operation
    xil_printf("Starting convolution operation...\n");
    Xil_Out8(ADRS_GPIO_Start, 1);
    sleep(1);
    Xil_Out8(ADRS_GPIO_Start, 0);

    // Wait for done signal
    while (Xil_In8(ADRS_GPIO_Done) == 0) {
        // Indicate waiting state
        Xil_Out8(ADRS_GPIO_LEDs, 2);
        sleep(1);
    }

    // Indicate that the process is done
    Xil_Out8(ADRS_GPIO_LEDs, 3);
    xil_printf(".... New Data .... \n");

    // Read result from BRAM
    read_result_from_bram(ADRS_BRAM_RESULT, result);

    xil_printf("Convolution Result: \n");
    for (int i = 0; i < RESULT_SIZE; i++) {
        for (int j = 0; j < RESULT_SIZE; j++) {
            xil_printf("%d ", result[i][j]);
        }
        xil_printf("\n");
    }

    while (1) {
        // Blink LEDs to indicate the program is running
        Xil_Out8(ADRS_GPIO_LEDs, 1);
        sleep(1);
        Xil_Out8(ADRS_GPIO_LEDs, 2);
        sleep(1);
    }

    cleanup_platform();
    return 0;
}
