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
	console.o \
	uart.o \
	excp.o \
	start.o

CFLAGS = -Wall -Werror=implicit-function-declaration
# CFLAGS += -fno-omit-frame-pointer -ggdb3 -gdwarf-2
CFLAGS += -mcmodel=medany -fno-pie -no-pie -march=rv64imazicsr -mabi=lp64
CFLAGS += -fno-common -nostdlib -mno-relax -ffreestanding 
CFLAGS += -fno-asynchronous-unwind-tables -mno-riscv-attribute
CFLAGS += -I.

ASFLAGS = -march=rv64imazicsr

LDFLAGS = -melf64lriscv -L.

QEMUOPTS += -machine virt -bios none -nographic
QEMUOPTS += -serial mon:stdio

# running trek
# -=-=-=-=-=-=-=-=-=-=-=-
all: kernel.elf

kernel.elf: $(OBJS) main.o
	$(LD) $(LDFLAGS) -T kernel.ld -o $@ $^ -lmp0

run: kernel.elf
	$(QEMU) $(QEMUOPTS) -m 8M -kernel $<

debug: kernel.elf
	$(QEMU) $(QEMUOPTS) -m 8M -kernel $< -S -s

# gdb practice
# -=-=-=-=-=-=-=-=-=-=-=-
# specifically compile gdb_main.c using debugging flags
gdb_main.o: gdb_main.c
	$(CC) $(CFLAGS) -fno-omit-frame-pointer -ggdb3 -gdwarf -c -o $@ $<

gdb_main.elf: $(OBJS) secret.o gdb_main.o 
	$(LD) $(LDFLAGS) -T kernel.ld -o $@ $^ -lmp0

debug-gdb: gdb_main.elf
	$(QEMU) $(QEMUOPTS) -m 8M -kernel $< -S -s


clean:
	rm -rf uart.o start.o main.o excp.o console.o gdb_main.o kernel.elf gdb_main.elf

