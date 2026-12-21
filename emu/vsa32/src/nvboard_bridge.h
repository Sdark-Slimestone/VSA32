#ifndef VSA_NVBOARD_BRIDGE_H
#define VSA_NVBOARD_BRIDGE_H
#include <stdint.h>
#ifdef __cplusplus
extern "C" {
#endif
int vsa_nvboard_init(void);
void vsa_nvboard_tick(void);
void vsa_nvboard_shutdown(void);
int vsa_nvboard_uart_rx_avail(void);
int vsa_nvboard_uart_rx_peek(int idx);
void vsa_nvboard_uart_rx_drop(int n);
void vsa_nvboard_uart_tx_byte(uint8_t ch);
int vsa_nvboard_key_avail(void);
int vsa_nvboard_key_pop(int *scancode, int *keydown);
void vsa_nvboard_vga_present(const uint32_t *pixels, int w, int h);
#ifdef __cplusplus
}
#endif
#endif
