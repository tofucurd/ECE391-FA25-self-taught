// console.c - Console i/o
//
// Copyright (c) 2024-2025 University of Illinois
// SPDX-License-identifier: NCSA
//

#include "assert.h"
#include "console.h"

#include <stdarg.h>
#include <stdint.h>

#include "string.h"

// INTERNAL FUNCTION DECLARATIONS
// 

static void vprintf_putc(char c, void * aux);

// EXPORTED GLOBAL VARIABLES
//

char console_initialized = 0;

// EXPORTED FUNCTION DEFINITIONS
//

void console_init(void) {
    console_device_init();
    console_initialized = 1;
}

void kputc(char c) {
    static char cprev = '\0';

    switch (c) {
    case '\r':
        console_device_putc(c);
        console_device_putc('\n');
        break;
    case '\n':
        if (cprev != '\r')
            console_device_putc('\r');
        // nobreak
    default:
        console_device_putc(c);
        break;
    }

    cprev = c;
}

char kgetc(void) {
    static char cprev = '\0';
    char c;

    // Convert \r followed by any number of \n to just \n

    do {
        c = console_device_getc();
    } while (c == '\n' && cprev == '\r');
  
    cprev = c;

    if (c == '\r')
        return '\n';
    else
        return c;
}

void kputs(const char * str) {
    while (*str != '\0')
        kputc(*str++);
    kputc('\n');
}

char * kgetsn(char * buf, size_t n) {
	char * p = buf;
	char c;

	for (;;) {
		c = kgetc();

		switch (c) {
		case '\r':
			break;		
		case '\n':
			kputc('\n');
			*p = '\0';
			return buf;
		case '\b':
		case '\177':
			if (p != buf) {
				kputc('\b');
				kputc(' ');
				kputc('\b');

				p -= 1;
				n += 1;
			}
			break;
		default:
			if (n > 1) {
				kputc(c);
				*p++ = c;
				n -= 1;
			} else
				kputc('\a'); // bell
			break;
		}
	}
}

void kprintf(const char * fmt, ...) {
    va_list ap;

    va_start(ap, fmt);
    kvprintf(fmt, ap);
    va_end(ap);
}

void kvprintf(const char * fmt, va_list ap) {
    vgprintf(vprintf_putc, NULL, fmt, ap);
}

void klprintf (
    const char * label,
    const char * src_flname,
    int src_lineno,
    const char * fmt, ...)
{
    va_list ap;

    kprintf("%s %s:%d: ", label, src_flname, src_lineno);

    va_start(ap, fmt);
    kvprintf(fmt, ap);
    kputc('\n');
    va_end(ap);
}

// INTERNAL FUNCTION DEFINITIONS
//

void vprintf_putc(char c, void * __attribute__ ((unused)) aux) {
    kputc(c);
}