/* VSA32 libc: shared printf internals (output sink + format descriptor).
 *
 * Included by stdio.c (integer/string printf core), stdio_float.c (float
 * formatting module) and stdio_float_stub.c (fallback when a program never
 * formats floats).  All helpers are static inline so each translation unit is
 * self-contained (the function-level runtime linker can then trim each
 * function independently). */
#ifndef VSA_PRINTF_COMMON_H
#define VSA_PRINTF_COMMON_H

#include <stddef.h>
#include <stdint.h>

typedef struct {
  char *buf;
  size_t cap; /* writable bytes before the terminating NUL */
  size_t pos;
  int uart;
} vsa_out_t;

typedef struct {
  unsigned left : 1;
  unsigned plus : 1;
  unsigned space : 1;
  unsigned alt : 1;
  unsigned zero : 1;
  int width;
  int prec; /* -1 = absent */
  int len;  /* 0 none, 1 hh, 2 h, 3 l, 4 ll, 5 z/t, 6 j */
} vsa_fmt_t;

static inline void vsa_uart_putc(char c) {
  *(volatile unsigned char *)0x10000000u = (unsigned char)c;
}

static inline void vsa_out_ch(vsa_out_t *o, char c) {
  if (o->uart)
    vsa_uart_putc(c);
  else if (o->buf && o->pos < o->cap)
    o->buf[o->pos] = c;
  o->pos++;
}

static inline void vsa_out_rep(vsa_out_t *o, char c, long long n) {
  while (n-- > 0)
    vsa_out_ch(o, c);
}

static inline void vsa_out_strn(vsa_out_t *o, const char *s, long long n) {
  long long i;
  for (i = 0; i < n; i++)
    vsa_out_ch(o, s[i]);
}

static inline char vsa_digit_char(unsigned d, int upper) {
  if (d < 10)
    return (char)('0' + d);
  return (char)((upper ? 'A' : 'a') + (d - 10));
}

/* Convert a 64-bit unsigned value into base-1e6 limbs (least significant
 * first) with only 32-bit operations: 12-bit chunks keep limb*4096+carry
 * inside uint32_t, and division/modulo by the constant 1e6 lowers to
 * multiply-high sequences (no 64-bit __udivdi3/__lshrdi3 helpers).  shifts
 * are written as fixed constants / 32-bit halves on purpose.  limbs must
 * have room for 8 entries; returns the number of limbs (>= 1). */
static inline void vsa_bn_add_chunk(uint32_t *limbs, int *n, uint32_t carry) {
  int j;
  for (j = 0; j < *n; ++j) {
    uint32_t t = limbs[j] * 4096u + carry;
    limbs[j] = t % 1000000u;
    carry = t / 1000000u;
  }
  while (carry) {
    limbs[(*n)++] = carry % 1000000u;
    carry /= 1000000u;
  }
}

static inline int vsa_u64_to_bn_limbs(uint32_t *limbs, uint64_t v) {
  int n = 0;
  uint32_t hi = (uint32_t)(v >> 32), lo = (uint32_t)v;
  vsa_bn_add_chunk(limbs, &n, hi >> 28);
  vsa_bn_add_chunk(limbs, &n, (hi >> 16) & 0xFFFu);
  vsa_bn_add_chunk(limbs, &n, (hi >> 4) & 0xFFFu);
  vsa_bn_add_chunk(limbs, &n, ((hi & 15u) << 8) | (lo >> 24));
  vsa_bn_add_chunk(limbs, &n, (lo >> 12) & 0xFFFu);
  vsa_bn_add_chunk(limbs, &n, lo & 0xFFFu);
  if (n == 0)
    limbs[n++] = 0;
  return n;
}

/* Float conversion (%f/%e/%g/%a) formatter; lives in stdio_float.c. */
void vsa_emit_float(vsa_out_t *o, const vsa_fmt_t *f, uint64_t bits,
                    char conv);

#endif /* VSA_PRINTF_COMMON_H */
