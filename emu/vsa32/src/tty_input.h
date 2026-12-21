#ifndef VSA_TTY_INPUT_H
#define VSA_TTY_INPUT_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

extern int vsa_tty_input_enabled;

/* Enable/disable terminal keyboard input for the VSA32 input MMIO device.
 * Emits SDL scancode + keydown events (the same encoding NVBoard uses), with
 * a timed key release so slow guest frames can sample held keys. */
int vsa_tty_input_init(void);
void vsa_tty_input_shutdown(void);
void vsa_tty_input_poll(unsigned long long now_cycle);
int vsa_tty_input_avail(void);
int vsa_tty_input_pop(int *scancode, int *keydown);

#ifdef __cplusplus
}
#endif
#endif
