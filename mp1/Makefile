# Based on xv6-riscv Makefile; see LICENSE.

TOOLPREFIX=riscv64-unknown-elf-
QEMU=qemu-system-riscv64

CC=$(TOOLPREFIX)gcc
AS=$(TOOLPREFIX)as
LD=$(TOOLPREFIX)ld
OBJCOPY=$(TOOLPREFIX)objcopy
OBJDUMP=$(TOOLPREFIX)objdump

CORE_OBJS = \
	start.o \
	halt.o \
	string.o \
	trap.o \
	intr.o \
	serial.o \
	console.o \
	vga.o \
	memory.o

CFLAGS = -Wall -fno-omit-frame-pointer -ggdb -gdwarf-2
CFLAGS += -mcmodel=medany -fno-pie -no-pie -march=rv64g -mabi=lp64d
CFLAGS += -ffreestanding -fno-common -nostdlib -mno-relax
CFLAGS += -fno-asynchronous-unwind-tables
CFLAGS += -I. -DDEBUG -DTRACE


BLOB_OBJCOPY_FLAGS = \
	--add-section .rodata.toaster=toaster-keyed.rgb \
	--set-section-flags .rodata.toaster=alloc,contents,load,readonly \
	--add-section .rodata.toast=toast-keyed.rgb \
	--set-section-flags .rodata.toast=alloc,contents,load,readonly

blob.o:
	echo .end | $(AS) $(ASFLAGS) -o blob.o
	$(OBJCOPY) $(BLOB_OBJCOPY_FLAGS) $@


# demo
# -=-=-=-=-=-=-=-=-=-=-=-
demo.elf: $(CORE_OBJS) demo.o blob.o mp1.o
	$(LD) $(LDFLAGS) -T kernel.ld -o $@ $^

run-demo: demo.elf
	$(QEMU) -machine virt -bios none -kernel demo.elf -m 128M -serial mon:stdio -device bochs-display

# in one terminal, do "make debug-demo" (after make clean and make demo.elf)
# in another terminal, do riscv64-unknown-elf-gdb demo.elf
# once in gdb, do target remote localhost:1234
debug-demo: demo.elf
	$(QEMU) -machine virt -bios none -kernel demo.elf -m 128M -serial mon:stdio -device bochs-display -S -s


# test
# -=-=-=-=-=-=-=-=-=-=-=-
test.elf: $(CORE_OBJS) test.o blob.o mp1.o
	$(LD) $(LDFLAGS) -T kernel.ld -o $@ $^

run-test: test.elf
	$(QEMU) -machine virt -bios none -kernel test.elf -m 128M -serial mon:stdio -device bochs-display

debug-test: test.elf
	$(QEMU) -machine virt -bios none -kernel test.elf -m 128M -serial mon:stdio -device bochs-display -S -s


# gold demo
# -=-=-=-=-=-=-=-=-=-=-=-
demo-gold.elf: $(CORE_OBJS) demo.o blob.o gold.o
	$(LD) $(LDFLAGS) -T kernel.ld -o $@ $^

run-demo-gold: demo-gold.elf
	$(QEMU) -machine virt -bios none -kernel demo-gold.elf -m 128M -serial mon:stdio -device bochs-display


clean:
	rm -rf console.o halt.o intr.o serial.o start.o string.o trap.o vga.o mp1.o memory.o blob.o test.o *.elf