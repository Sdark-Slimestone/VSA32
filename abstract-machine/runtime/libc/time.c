/* VSA32 libc: minimal <time.h>.
 *
 * The emulator has no real-time clock.  CLINT mtime (64-bit, 1 tick per
 * emulated cycle) is memory-mapped at 0x0200BFF8 (low word first, little
 * endian).  We read only the low 32 bits to stay in 32-bit arithmetic:
 *   time()  = mtime_low / 1,000,000  (treat one emulated cycle as 1 us)
 *   clock() = mtime_low              (CLOCKS_PER_SEC = 1,000,000)
 * Both C and Python reference simulators model mtime identically, so this is
 * deterministic across the two simulators.
 */
#include <time.h>
#include <stdint.h>

#define VSA_CLINT_MTIME_LO 0x0200BFF8u

static uint32_t vsa_mtime_lo(void) {
  return *(volatile uint32_t *)VSA_CLINT_MTIME_LO;
}

time_t time(time_t *tloc) {
  time_t t = (time_t)(vsa_mtime_lo() / 1000000u);
  if (tloc)
    *tloc = t;
  return t;
}

clock_t clock(void) {
  return (clock_t)vsa_mtime_lo();
}

double difftime(time_t time1, time_t time0) {
  return (double)(int32_t)(time1 - time0);
}
