// memory.h - Memory manager
// 

#ifndef _MEMORY_H_
#define _MEMORY_H_

#include <stddef.h>

extern void memory_init(void);
extern int memory_initialized;

extern void * malloc(size_t size);
extern void free(void * ptr);

#endif // _MEMORY_H_