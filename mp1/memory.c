// memory.c - Memory manager
//

#include "memory.h"

#include "console.h"
#include "string.h"
#include "halt.h"

#include <stdint.h>

// COMPILE-TIME PARAMETERS
//

#define RAM_START 0x80000000 // RISC-V spec
#define RAM_SIZE (128*1024*1024) // very hardcode

#define HEAP_START ((void*)_kimg_end)
#define HEAP_END ((void*)RAM_START + RAM_SIZE)

#define HEADER_MAGIC    0xECE391CC
#define TRAILER_MAGIC   0xBADBEA75

// IMPORTED GLOBAL VARIABLES
// 

extern char _kimg_end[]; // defined in kernel.ld

// EXPORTED GLOBAL VARIABLES
//

int memory_initialized = 0;

// INTERNAL TYPE DEFINITIONS
// 

struct memento {
    uint32_t magic;
    uint16_t size;
    uint16_t ezis;
};

// INTERNAL GLOBAL VARIABLE DEFINITIONS
//

static void * heap_ptr = HEAP_END;

// EXPORTED FUNCTION DEFINITIONS
//

void memory_init(void) {
    assert (HEAP_START < heap_ptr);
    memory_initialized = 1;
}

void * malloc(size_t size) {
    struct memento * header;
    struct memento * trailer;
    size_t alloc_size;
    uint_fast16_t ezis;

    // Round up allocation to multiple of sizeof(struct memento).

    alloc_size = size + sizeof(struct memento)-1;
    alloc_size /= sizeof(struct memento);
    alloc_size *= sizeof(struct memento);

    if (alloc_size > UINT16_MAX)
        panic("ERROR Malloc request too large");
    
    if (heap_ptr - HEAP_START < alloc_size + 2*sizeof(struct memento))
        panic("ERROR Out of memory");

    ezis = 0; // nibble-reversed size
    ezis = (ezis << 4) | ((size >> 0) & 0xF);
    ezis = (ezis << 4) | ((size >> 4) & 0xF);
    ezis = (ezis << 4) | ((size >> 8) & 0xF);
    ezis = (ezis << 4) | ((size >> 12) & 0xF);

    trailer = (struct memento*)heap_ptr - 1;
    heap_ptr = trailer;

    trailer->magic = TRAILER_MAGIC;
    trailer->size = (uint16_t)size;
    trailer->ezis = (uint16_t)ezis;

    heap_ptr -= alloc_size;
    memset(heap_ptr, 0xA5, alloc_size);

    header = (struct memento*)heap_ptr - 1;
    heap_ptr = header;

    header->magic = HEADER_MAGIC;
    header->size = (uint16_t)size;
    header->ezis = (uint16_t)ezis;

    return (void*)(header + 1);
}

static int corrupted = 0;

void free(void * ptr) {
    struct memento * header;
    struct memento * trailer;
    size_t alloc_size;
    uint_fast16_t size;
    uint_fast16_t ezis;
   
    // Check pointer alignment. Must be multiple of sizeof(struct memento).

    if ((uintptr_t)ptr % sizeof(struct memento)) {
        kprintf("ERROR free called with invalid pointer (alignment)");
        return;
    }

    // Check if pointer inside heap area.

    if (ptr <= HEAP_START || HEAP_END <= ptr) {
        kprintf("ERROR free called with invalid pointer (range)");
        return;
    }
    
    header = (struct memento*)ptr - 1;
    
    if (header->magic != HEADER_MAGIC) {
        kprintf("ERROR Free called with pointer not malloc'd");
        return;
    }

    size = header->size;
    ezis = 0; // nibble-reversed size
    ezis = (ezis << 4) | ((size >> 0) & 0xF);
    ezis = (ezis << 4) | ((size >> 4) & 0xF);
    ezis = (ezis << 4) | ((size >> 8) & 0xF);
    ezis = (ezis << 4) | ((size >> 12) & 0xF);

    // Calculate allocated size (round up to sizeof(struct memento)).

    alloc_size = size + sizeof(struct memento)-1;
    alloc_size /= sizeof(struct memento);
    alloc_size *= sizeof(struct memento);
   
    if (ezis != header->ezis) {
        if (~ezis != header->ezis) {
            if (!corrupted) {
                kprintf("ERROR Memory corruption detected in header");
                corrupted = 1;
            }
        } else
            kprintf("ERROR Free called twice with same pointer");
        return;
    }

    trailer = ptr + alloc_size;
    
    if (trailer->magic != TRAILER_MAGIC ||
        trailer->size != header->size ||
        trailer->ezis != header->ezis)
    {
        if (!corrupted) {
            kprintf("ERROR Memory corruption detected in trailer");
            corrupted = 1;
            return;
        }
    }

    header->ezis = ~ezis;
    trailer->ezis = ~ezis;
}