/* VSA32 libc: <stdio.h> console + printf engine.
 *
 * Console output goes to the UART byte at 0x10000000.  The printf engine is
 * self-contained (no libc dependencies except soft-float/i64 helpers that the
 * linker pulls in only when referenced):
 *   flags   - + space # 0
 *   width   numeric or '*'
 *   prec    numeric or '*' ('.' alone = 0)
 *   length  hh h l ll z t j
 *   conv    d i u o x X c s p f F e E g G %
 * Floating point conversion is exact (big-integer decimal expansion of the
 * binary64 significand, round-half-to-even), handles NaN/Inf and -0.0.
 */
#include <errno.h>
#include <stdarg.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include "printf_common.h"

struct __vsa_file {
  int fd;
};
static struct __vsa_file vsa_stdin_obj = {0};
static struct __vsa_file vsa_stdout_obj = {1};
static struct __vsa_file vsa_stderr_obj = {2};
FILE *stdin = &vsa_stdin_obj;
FILE *stdout = &vsa_stdout_obj;
FILE *stderr = &vsa_stderr_obj;

/* ---------------- integer / string / char formatting ---------------- */

/* Fast digit generation (reversed digits into buf; returns count).
 * - base 10, 32-bit: two digits per iteration via constant /100, so LLVM
 *   emits multiply-high sequences instead of runtime DIV/REM;
 * - base 16/8: shifts/masks only;
 * - 64-bit values: base-1e6 limbs built with 32-bit multiplies/divisions
 *   only (12-bit chunks keep limb*4096+carry in uint32_t), avoiding the
 *   64-bit __udivdi3 helper for every digit. */
static int vsa_utoa10_32(char *buf, uint32_t v) {
  int n = 0;
  while (v >= 100u) {
    uint32_t q = v / 100u;
    unsigned r = (unsigned)(v - q * 100u);
    buf[n++] = (char)('0' + (r % 10u));
    buf[n++] = (char)('0' + (r / 10u));
    v = q;
  }
  if (v >= 10u) {
    buf[n++] = (char)('0' + (v % 10u));
    buf[n++] = (char)('0' + (v / 10u));
  } else {
    buf[n++] = (char)('0' + v);
  }
  return n;
}

static int vsa_utoa16_32(char *buf, uint32_t v, int upper) {
  const char *d = upper ? "0123456789ABCDEF" : "0123456789abcdef";
  int n = 0;
  do {
    buf[n++] = d[v & 15u];
    v >>= 4;
  } while (v);
  return n;
}

static int vsa_utoa8_32(char *buf, uint32_t v) {
  int n = 0;
  do {
    buf[n++] = (char)('0' + (v & 7u));
    v >>= 3;
  } while (v);
  return n;
}

static int vsa_utoa10_64(char *buf, uint64_t v) {
  uint32_t limbs[8];
  int n = vsa_u64_to_bn_limbs(limbs, v);
  int nd = 0, i, j;
  for (i = 0; i < n; ++i) {
    uint32_t x = limbs[i];
    if (i == n - 1) {
      if (x == 0) {
        buf[nd++] = '0';
      } else {
        while (x) {
          buf[nd++] = (char)('0' + (x % 10u));
          x /= 10u;
        }
      }
    } else {
      for (j = 0; j < 6; ++j) {
        buf[nd++] = (char)('0' + (x % 10u));
        x /= 10u;
      }
    }
  }
  return nd;
}

static int vsa_utoa16_64(char *buf, uint64_t v, int upper) {
  const char *d = upper ? "0123456789ABCDEF" : "0123456789abcdef";
  int n = 0;
  do {
    buf[n++] = d[(unsigned)(v & 15u)];
    v >>= 4;
  } while (v);
  return n;
}

static int vsa_utoa8_64(char *buf, uint64_t v) {
  int n = 0;
  do {
    buf[n++] = (char)('0' + (unsigned)(v & 7u));
    v >>= 3;
  } while (v);
  return n;
}

static void vsa_emit_integer(vsa_out_t *o, const vsa_fmt_t *f, uint64_t uv,
                             char signch, unsigned base, int upper,
                             int force_hex_prefix) {
  char dbuf[32];
  int nd = 0;
  char prefix[3];
  int plen = 0;
  int zeros, total, pad, i;

  if (uv == 0) {
    if (f->prec != 0)
      dbuf[nd++] = '0';
  } else if ((uv >> 32) == 0) {
    uint32_t v = (uint32_t)uv;
    if (base == 10u)
      nd = vsa_utoa10_32(dbuf, v);
    else if (base == 16u)
      nd = vsa_utoa16_32(dbuf, v, upper);
    else if (base == 8u)
      nd = vsa_utoa8_32(dbuf, v);
    else
      nd = vsa_utoa10_32(dbuf, v);
  } else {
    if (base == 10u)
      nd = vsa_utoa10_64(dbuf, uv);
    else if (base == 16u)
      nd = vsa_utoa16_64(dbuf, uv, upper);
    else if (base == 8u)
      nd = vsa_utoa8_64(dbuf, uv);
    else
      nd = vsa_utoa10_64(dbuf, uv);
  }

  if (f->alt && base == 8) {
    if (nd == 0)
      dbuf[nd++] = '0';
    else if (dbuf[nd - 1] != '0' && f->prec <= nd)
      prefix[plen++] = '0';
  }
  if (force_hex_prefix || (f->alt && base == 16 && uv != 0)) {
    prefix[plen++] = '0';
    prefix[plen++] = upper ? 'X' : 'x';
  }

  zeros = 0;
  if (f->prec > nd)
    zeros = f->prec - nd;

  total = plen + (signch ? 1 : 0) + zeros + nd;
  pad = f->width > total ? f->width - total : 0;

  if (!f->left && !(f->zero && f->prec < 0))
    vsa_out_rep(o, ' ', pad);
  if (signch)
    vsa_out_ch(o, signch);
  for (i = 0; i < plen; i++)
    vsa_out_ch(o, prefix[i]);
  if (!f->left && f->zero && f->prec < 0)
    vsa_out_rep(o, '0', pad);
  vsa_out_rep(o, '0', zeros);
  for (i = nd - 1; i >= 0; i--)
    vsa_out_ch(o, dbuf[i]);
  if (f->left)
    vsa_out_rep(o, ' ', pad);
}

static void vsa_emit_str(vsa_out_t *o, const vsa_fmt_t *f, const char *s) {
  int n = 0, pad;
  if (!s)
    s = "(null)";
  while (s[n])
    n++;
  if (f->prec >= 0 && f->prec < n)
    n = f->prec;
  pad = f->width > n ? f->width - n : 0;
  if (!f->left)
    vsa_out_rep(o, ' ', pad);
  vsa_out_strn(o, s, n);
  if (f->left)
    vsa_out_rep(o, ' ', pad);
}

static void vsa_emit_char(vsa_out_t *o, const vsa_fmt_t *f, char c) {
  int pad = f->width > 1 ? f->width - 1 : 0;
  if (!f->left)
    vsa_out_rep(o, ' ', pad);
  vsa_out_ch(o, c);
  if (f->left)
    vsa_out_rep(o, ' ', pad);
}

/* ---------------- the format engine ---------------- */

static long long vsa_get_sint(va_list *ap, int len) {
  if (len == 4 || len == 6)
    return va_arg(*ap, long long);
  return (long long)va_arg(*ap, int);
}

static unsigned long long vsa_get_uint(va_list *ap, int len) {
  if (len == 4 || len == 6)
    return va_arg(*ap, unsigned long long);
  return (unsigned long long)va_arg(*ap, unsigned int);
}

static int vsa_vformat(vsa_out_t *o, const char *fmt, va_list ap) {
  const char *p = fmt;
  while (*p) {
    if (*p != '%') {
      vsa_out_ch(o, *p++);
      continue;
    }
    p++;
    {
      vsa_fmt_t f;
      char conv;
      f.left = f.plus = f.space = f.alt = f.zero = 0;
      f.width = 0;
      f.prec = -1;
      f.len = 0;
      for (;;) {
        if (*p == '-') {
          f.left = 1;
          p++;
        } else if (*p == '+') {
          f.plus = 1;
          p++;
        } else if (*p == ' ') {
          f.space = 1;
          p++;
        } else if (*p == '#') {
          f.alt = 1;
          p++;
        } else if (*p == '0') {
          f.zero = 1;
          p++;
        } else {
          break;
        }
      }
      if (*p == '*') {
        int w = va_arg(ap, int);
        if (w < 0) {
          f.left = 1;
          if (w == (-2147483647 - 1))
            f.width = 2147483647;
          else
            f.width = -w;
        } else {
          f.width = w;
        }
        p++;
      } else {
        while (*p >= '0' && *p <= '9') {
          if (f.width < 100000000)
            f.width = f.width * 10 + (*p - '0');
          p++;
        }
      }
      if (*p == '.') {
        p++;
        if (*p == '*') {
          int pr = va_arg(ap, int);
          f.prec = pr < 0 ? -1 : pr;
          p++;
        } else {
          int pr = 0;
          while (*p >= '0' && *p <= '9') {
            if (pr < 100000000)
              pr = pr * 10 + (*p - '0');
            p++;
          }
          f.prec = pr;
        }
      }
      for (;;) {
        if (*p == 'h') {
          if (p[1] == 'h') {
            f.len = 1;
            p += 2;
          } else {
            f.len = 2;
            p++;
          }
        } else if (*p == 'l') {
          if (p[1] == 'l') {
            f.len = 4;
            p += 2;
          } else {
            f.len = 3;
            p++;
          }
        } else if (*p == 'z' || *p == 't') {
          f.len = 5;
          p++;
        } else if (*p == 'j') {
          f.len = 6;
          p++;
        } else {
          break;
        }
      }
      if (!*p)
        break;
      conv = *p++;
      switch (conv) {
      case 'd':
      case 'i': {
        long long sv = vsa_get_sint(&ap, f.len);
        char signch = 0;
        uint64_t uv;
        if (f.len == 1)
          sv = (signed char)sv;
        else if (f.len == 2)
          sv = (short)sv;
        if (sv < 0) {
          signch = '-';
          uv = (uint64_t)0 - (uint64_t)sv;
        } else {
          if (f.plus)
            signch = '+';
          else if (f.space)
            signch = ' ';
          uv = (uint64_t)sv;
        }
        vsa_emit_integer(o, &f, uv, signch, 10u, 0, 0);
        break;
      }
      case 'u':
      case 'o':
      case 'x':
      case 'X': {
        unsigned long long uv = vsa_get_uint(&ap, f.len);
        unsigned base = 10u;
        int upper = 0;
        if (f.len == 1)
          uv = (unsigned char)uv;
        else if (f.len == 2)
          uv = (unsigned short)uv;
        if (conv == 'o')
          base = 8u;
        else if (conv == 'x' || conv == 'X') {
          base = 16u;
          upper = (conv == 'X');
        }
        vsa_emit_integer(o, &f, uv, 0, base, upper, 0);
        break;
      }
      case 'c': {
        char c = (char)va_arg(ap, int);
        vsa_emit_char(o, &f, c);
        break;
      }
      case 's': {
        const char *s = va_arg(ap, const char *);
        vsa_emit_str(o, &f, s);
        break;
      }
      case 'p': {
        void *pv = va_arg(ap, void *);
        if (!pv) {
          static const char nil[] = "(nil)";
          vsa_fmt_t g = f;
          g.prec = -1;
          g.zero = 0;
          vsa_emit_str(o, &g, nil);
        } else {
          vsa_emit_integer(o, &f, (uint64_t)(uintptr_t)pv, 0, 16u, 0, 1);
        }
        break;
      }
      case 'f':
      case 'F':
      case 'e':
      case 'E':
      case 'g':
      case 'G': {
        union {
          double d;
          uint64_t u;
        } cv;
        cv.d = va_arg(ap, double);
        vsa_emit_float(o, &f, cv.u, conv);
        break;
      }
      case '%':
        vsa_out_ch(o, '%');
        break;
      default:
        vsa_out_ch(o, '%');
        vsa_out_ch(o, conv);
        break;
      }
    }
  }
  return (int)o->pos;
}

/* ---------------- public entry points ---------------- */

int vprintf(const char *fmt, va_list ap) {
  vsa_out_t o;
  o.buf = 0;
  o.cap = 0;
  o.pos = 0;
  o.uart = 1;
  return vsa_vformat(&o, fmt, ap);
}

int printf(const char *fmt, ...) {
  va_list ap;
  int n;
  va_start(ap, fmt);
  n = vprintf(fmt, ap);
  va_end(ap);
  return n;
}

int vfprintf(FILE *stream, const char *fmt, va_list ap) {
  (void)stream;
  return vprintf(fmt, ap);
}

int fprintf(FILE *stream, const char *fmt, ...) {
  va_list ap;
  int n;
  va_start(ap, fmt);
  n = vfprintf(stream, fmt, ap);
  va_end(ap);
  return n;
}

int vsprintf(char *buf, const char *fmt, va_list ap) {
  vsa_out_t o;
  int n;
  o.buf = buf;
  o.cap = 0x7fffffffu;
  o.pos = 0;
  o.uart = 0;
  n = vsa_vformat(&o, fmt, ap);
  if (buf)
    buf[n] = 0;
  return n;
}

int sprintf(char *buf, const char *fmt, ...) {
  va_list ap;
  int n;
  va_start(ap, fmt);
  n = vsprintf(buf, fmt, ap);
  va_end(ap);
  return n;
}

int vsnprintf(char *buf, size_t n, const char *fmt, va_list ap) {
  vsa_out_t o;
  size_t r;
  o.buf = buf;
  o.cap = n > 0 ? n - 1 : 0;
  o.pos = 0;
  o.uart = 0;
  r = (size_t)vsa_vformat(&o, fmt, ap);
  if (buf && n > 0)
    buf[r < n ? r : n - 1] = 0;
  return (int)r;
}

int snprintf(char *buf, size_t n, const char *fmt, ...) {
  va_list ap;
  int r;
  va_start(ap, fmt);
  r = vsnprintf(buf, n, fmt, ap);
  va_end(ap);
  return r;
}

int putchar(int c) {
  vsa_uart_putc((char)c);
  return (int)(unsigned char)c;
}

int puts(const char *s) {
  const char *p = s;
  while (*p)
    vsa_uart_putc(*p++);
  vsa_uart_putc('\n');
  return 0;
}

int fputc(int c, FILE *stream) {
  (void)stream;
  return putchar(c);
}

int putc(int c, FILE *stream) { return fputc(c, stream); }

int fputs(const char *s, FILE *stream) {
  (void)stream;
  while (*s)
    vsa_uart_putc(*s++);
  return 0;
}

size_t fwrite(const void *ptr, size_t size, size_t nmemb, FILE *stream) {
  const unsigned char *p = (const unsigned char *)ptr;
  size_t i, n = size * nmemb;
  (void)stream;
  for (i = 0; i < n; i++)
    vsa_uart_putc((char)p[i]);
  return nmemb;
}

int fflush(FILE *stream) {
  (void)stream;
  return 0;
}

/* ---------------- UART16550 input ---------------- */

#define VSA_UART_RBR 0x10000000u
#define VSA_UART_LSR 0x10000005u

int getchar(void) {
  if (!(*(volatile uint8_t *)VSA_UART_LSR & 1u))
    return EOF;
  return (int)*(volatile uint8_t *)VSA_UART_RBR;
}

int fgetc(FILE *stream) {
  if (stream != stdin)
    return EOF;
  return getchar();
}

int getc(FILE *stream) { return fgetc(stream); }
