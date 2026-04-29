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

# void draw_sprite(const char *sprite_rgb24, uint32_t *fbuf_rgbx32, int16_t x, int16_t y)
# Inputs: const char *sprite_rgb24 - Pointer to the 24-bit RGB sprite image array
#         uint32_t *fbuf_rgbx32 - Pointer to the 32-bit RGBX frame buffer array
#         int16_t x - x-coordinate of the sprite's top-left corner
#         int16_t y - y-coordinate of the sprite's top-left corner
# Outputs: None
# Description: Draws the given sprite sprite_rgb24 buffer onto the frame buffer fbuf_rgbx32[cite: 90]. 
#              Skips pixels that will not be within the screen bounds [cite: 98] and skips pixels 
#              that are magenta (transparent)[cite: 99].
# Side Effects: Modifies the frame buffer memory space.
draw_sprite:
    addi sp, sp, -16 # sp = sp + -16
    sd ra, 8(sp)
    sd fp, 0(sp)
    addi fp, sp, 16

    beq a0, zero, draw_sprite_return # if a0 <= zero then draw_sprite_return
    beq a1, zero, draw_sprite_return # if a1 <= zero then draw_sprite_return

    li t0, 0 # t0 = 0
start_outer_loop:
    li t2, 64
    bge t0, t2, end_outer_loop # if t0 == t2 then end_outer_loop

    li t1, 0 # t1 = 0
start_inner_loop:
    li t2, 64
    bge t1, t2, end_inner_loop # if t1 == t2 then end_inner_loop

    li t6, 480
    add t3, t0, a3 # t3 = t0(outer/row iter) + y
    blt t3, zero, continue_inner_loop # if t3 < zero then continue_inner_loop
    bge t3, t6, continue_inner_loop # if t3 >= t6 then continue_inner_loop
    li t6, 640
    add t4, t1, a2 # t4 = t1(inner/col iter) + x
    blt t4, zero, continue_inner_loop # if t4 < zero then continue_inner_loop
    bge t4, t6, continue_inner_loop # if t4 >= t6 then continue_inner_loop
    mul t6, t3, t6
    add t6, t6, t4 # t6 = t3 * 640 + t4
    slli t6, t6, 2
    add t6, t6, a1 # t6 = fbuf_rgbx32 + 4 * ((y + t0) * 640 + (x + t1))
    lbu t3, 0(a0) # t3 = red
    lbu t4, 1(a0) # t4 = green
    lbu t5, 2(a0) # t5 = blue

    li t2, 255 # t2 = 0xFF
    bne t3, t2, not_transparent # if t3 != 0xFF then not_transparent
    bne t4, zero, not_transparent # if t4 != 0x00 then not_transparent
    beq t5, t2, continue_inner_loop # if t5 == 0xFF then continue_inner_loop

not_transparent:
    sb t3, 3(t6) # t6[31:24](+3byte) = red
    sb t4, 2(t6) # t6[23:16](+2byte) = green
    sb t5, 1(t6) # t6[15:8](+1byte) = blue
    
continue_inner_loop:
    addi t1, t1, 1 # t1 = t1 + 1
    addi a0, a0, 3 # a0 = a0 + 3
    j start_inner_loop
end_inner_loop:

    addi t0, t0, 1 # t0 = t0 + 1
    j start_outer_loop
end_outer_loop:
draw_sprite_return:
    ld fp, 0(sp)
    ld ra, 8(sp)
    addi sp, sp, 16
    ret

# void draw_toaster(struct toaster *t, uint32_t *fbuf_rgbx32)
# Inputs: struct toaster *t - Pointer to the toaster structure
#         uint32_t *fbuf_rgbx32 - Pointer to the 32-bit RGBX frame buffer array
# Outputs: None
# Description: Draws the given toaster into the frame buffer fbuf_rgbx32[cite: 103]. 
#              Calls draw_sprite with the appropriate image of the toaster sprite based on phase[cite: 105].
# Side Effects: Modifies the frame buffer memory space.
draw_toaster:
    addi sp, sp, -16 # sp = sp + -16
    sd ra, 8(sp)
    sd fp, 0(sp)
    addi fp, sp, 16

    beq a0, zero, draw_toaster_return
    beq a1, zero, draw_toaster_return

# struct toaster {
#     uint8_t phase;     ptr[0] (ptr[1] padding)
#     int16_t x;         ptr[2:3]
#     int16_t y;         ptr[4:5]
#     char reserved[10]; ptr[6:15]
# };

    la t0, toaster_start
    lbu t1, 0(a0)
    lh a2, 2(a0) # x = t->x
    lh a3, 4(a0) # y = t->y
    li t2, 12288
    mul t1, t1, t2
    add a0, t0, t1 # sprite_rgb24 = toaster_start + 64 * 64 * 3 * t->phase
    call draw_sprite

draw_toaster_return:
    ld fp, 0(sp)
    ld ra, 8(sp)
    addi sp, sp, 16
    ret

# void draw_toast(struct toast *t, uint32_t *fbuf_rgbx32)
# Inputs: struct toast *t - Pointer to the toast structure
#         uint32_t *fbuf_rgbx32 - Pointer to the 32-bit RGBX frame buffer array
# Outputs: None
# Description: Draws the given toast into the frame buffer fbuf_rgbx32[cite: 107]. 
#              Calls draw_sprite to draw[cite: 109].
# Side Effects: Modifies the frame buffer memory space.
draw_toast:
    addi sp, sp, -16 # sp = sp + -16
    sd ra, 8(sp)
    sd fp, 0(sp)
    addi fp, sp, 16

    beq a0, zero, draw_toast_return
    beq a1, zero, draw_toast_return

# struct toast {
#     int16_t x;          ptr[0:1]
#     int16_t y;          ptr[2:3] (ptr[4:7] padding)
#     struct toast *next; ptr[8:16]
# };

    lh a2, 0(a0)
    lh a3, 2(a0)
    la a0, toast_start
    call draw_sprite

draw_toast_return:
    ld fp, 0(sp)
    ld ra, 8(sp)
    addi sp, sp, 16
    ret

# void move_toaster(struct toaster *t)
# Inputs: struct toaster *t - Pointer to the toaster structure
# Outputs: None
# Description: Moves the toaster 1 pixel down and 1 pixel to the left[cite: 111]. 
#              Transitions to the next phase, wrapping from 3 back to 0[cite: 112].
# Side Effects: Updates the x, y, and phase fields of the toaster struct.
move_toaster:
    addi sp, sp, -16 # sp = sp + -16
    sd ra, 8(sp)
    sd fp, 0(sp)
    addi fp, sp, 16

    beq a0, zero, move_toaster_return

# struct toaster {
#     uint8_t phase;     ptr[0] (ptr[1] padding)
#     int16_t x;         ptr[2:3]
#     int16_t y;         ptr[4:5]
#     char reserved[10]; ptr[6:15]
# };

    lbu t0, 0(a0)
    addi t0, t0, 1
    li t1, 4
    remu t2, t0, t1
    sb t2, 0(a0) # phrase' = (phrase + 1) % 4
    lh t0, 2(a0)
    addi t0, t0, -1
    sh t0, 2(a0) # x' = x - 1
    lh t0, 4(a0)
    addi t0, t0, 1
    sh t0, 4(a0) # y' = y + 1

move_toaster_return:
    ld fp, 0(sp)
    ld ra, 8(sp)
    addi sp, sp, 16
    ret

# void move_toast(struct toast *t)
# Inputs: struct toast *t - Pointer to the toast structure
# Outputs: None
# Description: Moves the toast 1 pixel down and 1 pixel to the left[cite: 114].
# Side Effects: Updates the x and y fields of the toast struct.
move_toast:
    addi sp, sp, -16 # sp = sp + -16
    sd ra, 8(sp)
    sd fp, 0(sp)
    addi fp, sp, 16

    beq a0, zero, move_toast_return

# struct toast {
#     int16_t x;          ptr[0:1]
#     int16_t y;          ptr[2:3] (ptr[4:7] padding)
#     struct toast *next; ptr[8:15]
# };

    lh t0, 0(a0)
    addi t0, t0, -1
    sh t0, 0(a0) # x' = x - 1
    lh t0, 2(a0)
    addi t0, t0, 1
    sh t0, 2(a0) # y' = y + 1

move_toast_return:
    ld fp, 0(sp)
    ld ra, 8(sp)
    addi sp, sp, 16
    ret

# void add_toaster(int16_t x, int16_t y, uint8_t phase)
# Inputs: int16_t x - The x-coordinate for the new toaster
#         int16_t y - The y-coordinate for the new toaster
#         uint8_t phase - The initial animation frame for the toaster
# Outputs: None
# Description: Adds a new toaster struct into the toaster array with the given x, y 
#              coordinates, and phase, and increments toaster_cnt by 1[cite: 116]. 
#              Ignores the request if there is no room in the array[cite: 116].
# Side Effects: Modifies the toasters array and increments the global toaster_cnt.
add_toaster:
    addi sp, sp, -16 # sp = sp + -16
    sd ra, 8(sp)
    sd fp, 0(sp)
    addi fp, sp, 16

# struct toaster {
#     uint8_t phase;     ptr[0] (ptr[1] padding)
#     int16_t x;         ptr[2:3]
#     int16_t y;         ptr[4:5]
#     char reserved[10]; ptr[6:15]
# };
# uint16_t toaster_cnt;
# struct toaster toasters[TOASTERS_MAX];

    la t0, toaster_cnt
    lhu t1, 0(t0)
    li t2, 50
    blt t1, zero, add_toaster_return
    bge t1, t2, add_toaster_return # if toaster_cnt >= 50 then add_toaster_return
    slli t3, t1, 4 # t3 = toaster_cnt * 16
    addi t1, t1, 1
    sh t1, 0(t0) # toaster_cnt++
    la t2, toasters
    add t2, t2, t3 # t2 = toasters + t3(toaster_cnt * 16)
    sb a2, 0(t2) # phrase
    sh a0, 2(t2) # x
    sh a1, 4(t2) # y

add_toaster_return:
    ld fp, 0(sp)
    ld ra, 8(sp)
    addi sp, sp, 16
    ret

# void add_toast(int16_t x, int16_t y)
# Inputs: int16_t x - The x-coordinate for the new toast
#         int16_t y - The y-coordinate for the new toast
# Outputs: None
# Description: Dynamically allocates a new toast struct and initializes it with the given 
#              x and y, and adds it to the toast_list linked list[cite: 119].
# Side Effects: Allocates heap memory and modifies the global toast_list pointer.
add_toast:
    addi sp, sp, -32 # sp = sp + -32
    sd ra, 24(sp)
    sd fp, 16(sp)
    addi fp, sp, 32

# struct toast {
#     int16_t x;          ptr[0:1]
#     int16_t y;          ptr[2:3] (ptr[4:7] padding)
#     struct toast *next; ptr[8:15]
# };
# struct toast *toast_list;

    sh a0, -18(fp)
    sh a1, -20(fp) # store arguments
    li a0, 16
    call malloc # malloc(16 bytes)
    beq a0, zero, add_toast_return # if a0 == zero then add_toast_return
    lh t0, -18(fp)
    sh t0, 0(a0) # x
    lh t0, -20(fp)
    sh t0, 2(a0) # y
    la t0, toast_list
    ld t0, 0(t0)
    sd t0, 8(a0) # new->next = toast_list
    la t0, toast_list
    sd a0, 0(t0) # toast_list = new

add_toast_return:
    ld fp, 16(sp)
    ld ra, 24(sp)
    addi sp, sp, 32
    ret

# void remove_toaster(int16_t x, int16_t y)
# Inputs: int16_t x - The x-coordinate of the toaster to remove
#         int16_t y - The y-coordinate of the toaster to remove
# Outputs: None
# Description: Removes the toaster with the specified x and y coordinates from the toasters 
#              array and decrements toaster_cnt by 1[cite: 123]. Ensures all toasters 
#              remaining in the array are contiguous[cite: 123].
# Side Effects: Modifies the toasters array and the global toaster_cnt.
remove_toaster:
    addi sp, sp, -16 # sp = sp + -16
    sd ra, 8(sp)
    sd fp, 0(sp)
    addi fp, sp, 16

# struct toaster {
#     uint8_t phase;     ptr[0] (ptr[1] padding)
#     int16_t x;         ptr[2:3]
#     int16_t y;         ptr[4:5]
#     char reserved[10]; ptr[6:15]
# };
# uint16_t toaster_cnt;
# struct toaster toasters[TOASTERS_MAX];

    la t0, toaster_cnt
    lhu t1, 0(t0)
    la t2, toasters

    li t0, 0
remove_toaster_start_loop:
    bge t0, t1, remove_toaster_end_loop # if t0 >= t1 then remove_toaster_end_loop
    
    lh t3, 2(t2) # x
    bne t3, a0, remove_toaster_continue_loop # if x != a0(x) then remove_toaster_continue_loop
    lh t3, 4(t2) # y
    bne t3, a1, remove_toaster_continue_loop # if y != a1(y) then remove_toaster_continue_loop
    
    j remove_toaster_end_loop # break if found

remove_toaster_continue_loop:
    addi t0, t0, 1
    addi t2, t2, 16
    j remove_toaster_start_loop
remove_toaster_end_loop:

    bge t0, t1, remove_toaster_return # if not found then remove_toaster_return
    
    addi t1, t1, -1 # new_toaster_cnt = toaster_cnt - 1
    slli t4, t1, 4
    la t3, toasters
    add t3, t3, t4 # t3 = toasters + new_toaster_cnt * 16(end of array)
    lbu t4, 0(t3)
    sb t4, 0(t2)
    lh t4, 2(t3)
    sh t4, 2(t2)
    lh t4, 4(t3)
    sh t4, 4(t2)

    la t0, toaster_cnt
    sh t1, 0(t0) # toaster_cnt = new_toaster_cnt

remove_toaster_return:
    ld fp, 0(sp)
    ld ra, 8(sp)
    addi sp, sp, 16
    ret

# void remove_toast(int16_t x, int16_t y)
# Inputs: int16_t x - The x-coordinate of the toast to remove
#         int16_t y - The y-coordinate of the toast to remove
# Outputs: None
# Description: Removes the toast with the specified x and y coordinates from the toast_list[cite: 129]. 
#              Calls free to free the memory allocated for the toast[cite: 133].
# Side Effects: Modifies pointers in the toast_list and frees heap memory.
remove_toast:
    addi sp, sp, -16 # sp = sp + -16
    sd ra, 8(sp)
    sd fp, 0(sp)
    addi fp, sp, 16

# struct toast {
#     int16_t x;          ptr[0:1]
#     int16_t y;          ptr[2:3] (ptr[4:7] padding)
#     struct toast *next; ptr[8:15]
# };
# struct toast *toast_list;

    la t0, toast_list
    mv t2, t0
    ld t0, 0(t0)
start_loop:
    beq t0, zero, end_loop

    lh t1, 0(t0) # x
    bne t1, a0, continue_loop # if x != a0 then continue_loop
    lh t1, 2(t0) # y
    bne t1, a1, continue_loop # if y != a1 then continue_loop
    
    j end_loop # break if found

continue_loop:
    addi t2, t0, 8
    ld t0, 8(t0)
    j start_loop
end_loop:

    beq t0, zero, remove_toast_return # if not found then remove_toast_return
    ld t3, 8(t0)
    sd t3, 0(t2)
    mv a0, t0
    call free

remove_toast_return:
    ld fp, 0(sp)
    ld ra, 8(sp)
    addi sp, sp, 16
    ret

    .end