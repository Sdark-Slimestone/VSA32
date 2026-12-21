#ifndef __NVBOARD_EXT_H__
#define __NVBOARD_EXT_H__
#include <stdint.h>
#ifdef __cplusplus
extern "C" {
#endif
/* Direct host hooks used by the VSA32 C emulator (covers NVBoard's terminal,
 * keyboard events and VGA framebuffer without pin-level bit timing). */
void nvboard_uart_set_rx_callback(void (*cb)(uint8_t));
void nvboard_uart_tx_byte(uint8_t ch);
void nvboard_set_key_callback(void (*cb)(int scancode, int keydown));
void nvboard_vga_set_external(int enable);
void nvboard_vga_set_rgb32(const uint32_t *pixels, int w, int h, int present);
#ifdef __cplusplus
}
#endif
#endif
