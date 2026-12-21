/* CoreMark VSA32 port: 计时用 VSA32 cycle 计数器 sreg 5；无浮点。 */
#include "coremark.h"
#include <stdlib.h>

#if VALIDATION_RUN
volatile ee_s32 seed1_volatile = 0x3415;
volatile ee_s32 seed2_volatile = 0x3415;
volatile ee_s32 seed3_volatile = 0x66;
#endif
#if PERFORMANCE_RUN
volatile ee_s32 seed1_volatile = 0x0;
volatile ee_s32 seed2_volatile = 0x0;
volatile ee_s32 seed3_volatile = 0x66;
#endif
#if PROFILE_RUN
volatile ee_s32 seed1_volatile = 0x8;
volatile ee_s32 seed2_volatile = 0x8;
volatile ee_s32 seed3_volatile = 0x8;
#endif
volatile ee_s32 seed4_volatile = ITERATIONS;
volatile ee_s32 seed5_volatile = 0;

static unsigned long read_cycles(void) {
  unsigned long c;
  __asm__ volatile("srrd %0, 5" : "=r"(c));
  return c;
}

unsigned long start_time_val, stop_time_val;

void start_time(void) { start_time_val = read_cycles(); }
void stop_time(void) { stop_time_val = read_cycles(); }

CORE_TICKS get_time(void) {
  return (CORE_TICKS)(stop_time_val - start_time_val);
}

secs_ret time_in_secs(CORE_TICKS ticks) { return (secs_ret)ticks; }

ee_u32 default_num_contexts = 1;

void portable_init(core_portable *p, int *argc, char *argv[]) {
  (void)argc;
  (void)argv;
  if (sizeof(ee_ptr_int) != sizeof(ee_u8 *))
    ee_printf("ERROR! Please define ee_ptr_int to a type that holds a "
              "pointer!\n");
  if (sizeof(ee_u32) != 4)
    ee_printf("ERROR! Please define ee_u32 to a 32b unsigned type!\n");
  p->portable_id = 1;
}

void portable_fini(core_portable *p) { p->portable_id = 0; }

void *portable_malloc(ee_size_t size) { return malloc((size_t)size); }
void portable_free(void *p) { free(p); }
