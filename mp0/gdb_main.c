// gdb_main.c - main function of the kernel (called from start.s)
//
// Copyright (c) 2024-2025 University of Illinois
// SPDX-License-identifier: NCSA
//
#include "console.h"

// function to get secret code from a different file
extern unsigned long long get_secret();

// struct that has padding
struct my_struct {
    int a;
    char b[2];
};


void main(void) {
    unsigned long long secret; 
    struct my_struct* ptr = NULL; // prevent struct from being optimized out

    // initialize the terminal
    console_init();
    
    // obtain the secret code
    secret = get_secret();

    kprintf("set a breakpoint at this line\n");

    // stop unused variable warning
    secret++;
    ptr++;

    // and we're done
    kprintf("done with mp0!\n");
}
