// main.c - main function of the kernel (called from start.s)
//
// Copyright (c) 2024-2025 University of Illinois
// SPDX-License-identifier: NCSA
//

#include "console.h"

void main(void) {
    extern void trek_start(void);
    
    console_init();
    trek_start();
}