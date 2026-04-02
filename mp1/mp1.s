# See after_dark.h for an explanation of each symbol
.section .data

.extern toaster_start
.extern toast_start
.extern toasters
.extern toaster_cnt
.extern toast_list

# Declare globally each function, then write all functions here
.section .text

.global draw_sprite
.type draw_sprite, @function

.global draw_toaster
.type draw_toaster, @function

.global draw_toast
.type draw_toast, @function

.global move_toaster
.type move_toaster, @function

.global move_toast
.type move_toast, @function

.global add_toaster
.type add_toaster, @function

.global add_toast
.type add_toast, @function

.global remove_toaster
.type remove_toaster, @function

.global remove_toast
.type remove_toast, @function


###### Here is an example of how you can create a "function" (label) and how you can access the variables that we have declared using .extern ######
###### THIS FUNCTION IS NOT COMPLETE,  AND YOU SHOULD NOT USE THIS CODE IN YOUR SUBMISSION ######
###### WE ARE SIMPLY PROVIDING A FEW EXAMPLES OF RISC-V ASSEMBLY CODE TO HELP YOU OUT ######
###### AFTER RUNNING "make test.elf" AND "make run-test" AND/OR "make debug-test" YOU SHOULD DELETE ALL OF THIS CODE ######
add_toaster:
    # Loads the address of toaster_cnt into t0 (pseudo-instruction)
    la t0, toaster_cnt
    # Performs a 2-byte unsigned load into t1 from memory address (t0 + 0)
    lhu t1, 0(t0)
    # Adds immediate value "1" to t1 and stores the result into t1
    addi t1, t1, 1
    # Performs a 2-byte store t1 into the memory address (t0 + 0)
    sh t1, 0(t0)
    # Return (pseudo-instruction)
    ret
