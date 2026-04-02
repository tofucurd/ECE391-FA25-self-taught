# Makefile
# 

PREFIX=riscv64-unknown-elf-
QEMU=qemu-system-riscv64

CC=$(PREFIX)gcc
AS=$(PREFIX)as
LD=$(PREFIX)ld
OBJCOPY=$(PREFIX)objcopy
OBJDUMP=$(PREFIX)objdump

OBJS = \
	assert.o \
	console.o \
	dev/uart.o \
	dev/rtc.o \
	dev/virtio.o \
	dev/viorng.o \
	device.o \
	error.o \
	excp.o \
	heap0.o \
	intr.o \
	plic.o \
	see.o \
	start.o \
	string.o \
	trap.o \
	thrasm.o \
	thread.o \
	timer.o \
	games/trek.o \
	games/rule30.o

CFLAGS = -Wall -Werror=implicit-function-declaration
CFLAGS += -fno-omit-frame-pointer -ggdb3 -gdwarf-2
CFLAGS += -mcmodel=medany -fno-pie -no-pie -march=rv64imazicsr -mabi=lp64
CFLAGS += -fno-common -nostdlib -mno-relax -ffreestanding 
CFLAGS += -fno-asynchronous-unwind-tables -mno-riscv-attribute
CFLAGS += -I.

#CFLAGS += -DDEBUG -DTRACE # Everything!
#CFLAGS += -DMEMORY_DEBUG -DMEMORY_TRACE
#CFLAGS += -DHEAP_DEBUG -DHEAP_TRACE
#CFLAGS += -DEZFS_DEBUG -DEZFS_TRACE
#CFLAGS += -DLOCK_DEBUG -DLOCK_TRACE
#CFLAGS += -DPROCESS_DEBUG -DPROCESS_TRACE
#CFLAGS += -DMAIN_DEBUG -DMAIN_TRACE
#CFLAGS += -DSYSCALL_DEBUG -DSYSCALL_TRACE
#CFLAGS += -DTHREAD_DEBUG -DTHREAD_TRACE
#CFLAGS += -DTIMER_DEBUG -DTIMER_TRACE
#CFLAGS += -DVIOGPU_DEBUG -DVIOGPU_TRACE
#CFLAGS += -DCACHE_DEBUG -DCACHE_TRACE
#CFLAGS += -DKTFS_DEBUG -DKTFS_TRACE
#CFLAGS += -DELF_DEBUG -DELF_TRACE
#CFLAGS += -DTARFS_DEBUG -DTARFS_TRACE


ASFLAGS = -march=rv64imazicsr

LDFLAGS = -melf64lriscv

QEMUOPTS = -global virtio-mmio.force-legacy=false
QEMUOPTS += -machine virt -bios none -nographic

QEMUOPTS += -object rng-random,filename=/dev/urandom,id=rng0
QEMUOPTS += -device virtio-rng-device,rng=rng0
QEMUOPTS += -serial mon:stdio
QEMUOPTS += -serial pty
QEMUOPTS += -serial pty

all: kernel-cp12.elf kernel-cp3.elf

# MP2CP1 and MP2CP2

main-cp12.o: main.c
	$(CC) $(CFLAGS) -c -o $@ $^

kernel-cp12.elf: $(OBJS) main-cp12.o
	$(LD) $(LDFLAGS) -T kernel.ld -o $@ $^

run-cp12: kernel-cp12.elf
	$(QEMU) $(QEMUOPTS) -m 8M -kernel $<

debug-cp12: kernel-cp12.elf
	$(QEMU) $(QEMUOPTS) -m 8M -kernel $< -S -s

# MP2CP3

main-cp3.o: main.c
	$(CC) $(CFLAGS) -DMP2CP3 -c -o $@ $^

kernel-cp3.elf: $(OBJS) main-cp3.o
	$(LD) $(LDFLAGS) -T kernel.ld -o $@ $^

run-cp3: kernel-cp3.elf
	$(QEMU) $(QEMUOPTS) -m 8M -kernel $<

debug-cp3: kernel-cp3.elf
	$(QEMU) $(QEMUOPTS) -m 8M -kernel $< -S -s

# CLEAN

clean:
	rm -rf *.o dev/*.o *.elf
