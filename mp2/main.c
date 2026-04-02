// main.c - main function of the kernel (called from start.s)
//
// Copyright (c) 2024-2025 University of Illinois
// SPDX-License-identifier: NCSA
//

#include "conf.h"
#include "console.h"
#include "intr.h"
#include "device.h"
#include "dev/uart.h"
#include "dev/virtio.h"
#include "string.h"
#include "error.h"
#include "heap.h"

#include "timer.h"
#include "thread.h"

#ifndef NUART // number of UARTs
#define NUART 3
#endif

#ifndef NVIODEV // number of VirtIO devices
#define NVIODEV 8
#endif

static void attach_devices(void);

static void run(void);

void main(void) {
    extern char _kimg_end[]; // provided by kernel.ld
    console_init();
    intrmgr_init();
    devmgr_init();
    thrmgr_init();

    heap_init(_kimg_end, RAM_END);

    attach_devices();

    enable_interrupts();

    run();
}

void attach_devices(void) {
    int i;

    for (i = 0; i < NUART; i++)
        attach_uart((void*)UART_MMIO_BASE(i), UART0_INTR_SRCNO+i);
    
    for (i = 0; i < NVIODEV; i++)
        attach_virtio((void*)VIRTIO_MMIO_BASE(i), VIRTIO0_INTR_SRCNO+i);
}

extern void trek_start(struct serial * term, unsigned long rngseed);
extern void rule30_start(struct serial * term);

static void run(void) {
    struct serial * trek_term;
    struct serial * seedsrc;
    unsigned long rngseed;

    trek_term = find_serial("uart", 1);

    if (trek_term == NULL) {
        kprintf("Serial device uart1 not found\n");
        halt_failure();
    }

    serial_open(trek_term);

    // Initialize internal RNG seed from (in decreasing order of preference):
    //   1. viorng0 device
    //   2. rtc0 device
    //   3. 0xECE391

    seedsrc = find_serial("viorng", 0);

    if (seedsrc == NULL)
        seedsrc = find_serial("rtc0", 0);
    
    if (seedsrc != NULL) {
        serial_open(seedsrc);
        serial_recv(seedsrc, &rngseed, sizeof(rngseed));
        serial_close(seedsrc);
    } else
        rngseed = 0xECE391;

#ifdef MP2CP3
    struct serial * rule30_term;

    rule30_term = find_serial("uart", 2);

    if (rule30_term == NULL) {
        kprintf("Serial device uart2 not found\n");
        halt_failure();
    }

    serial_open(rule30_term);

    spawn_thread("rule30", (void(*)(void))&rule30_start, rule30_term);
#endif

    trek_start(trek_term, rngseed);
}