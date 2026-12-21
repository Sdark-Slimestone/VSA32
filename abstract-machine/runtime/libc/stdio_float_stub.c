/* VSA32 libc: fallback vsa_emit_float when no float printf is needed.
 * Linked instead of stdio_float.s for programs whose printf format strings
 * have no float conversions (keeps integer/string printf small). */
#include "printf_common.h"

void vsa_emit_float(vsa_out_t *o, const vsa_fmt_t *f, uint64_t bits,
                    char conv) {
  (void)o;
  (void)f;
  (void)bits;
  (void)conv;
  /* unreachable in correctly linked programs; emit nothing */
}
