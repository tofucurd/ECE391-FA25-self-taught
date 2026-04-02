#include "console.h"
#include "string.h"
#include "after_dark.h"

struct toaster toasters[TOASTERS_MAX] = {0};
uint16_t toaster_cnt = 0;

int main(void) {
    // modify this to make your own test cases!
    console_printf("toaster_cnt before adding toaster = %d\r\n", toaster_cnt);
    add_toaster(6, 7, 2);
    console_printf("toaster_cnt after adding toaster = %d\r\n", toaster_cnt);
}