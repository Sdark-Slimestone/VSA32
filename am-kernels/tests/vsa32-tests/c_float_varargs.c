/* VSA32 v0.9: soft-float + varargs + fixed args > 6.
 *
 * C default argument promotions turn float varargs into double; va_arg(ap,
 * double) and va_arg(ap, long long) are 8-byte aligned relative to fp by
 * clang's RISC-V pointer va_list expansion.  The caller side lays out fixed
 * stack args first, then aligns variadic 8-byte args relative to fp; va_start
 * uses fp + fixed_stack_bytes as base.  This test mixes fixed int/double/
 * long long parameters (some on the stack) with double/int varargs, va_copy,
 * function returns through the soft-float runtime, and a small printf-style
 * %f formatter implemented with integer + soft-float operations.
 */
#include <stdarg.h>

#ifdef HOST_TEST
#include <stdio.h>
#define OUT_CHAR(c) putchar(c)
#else
static void out_char(char c) { *(volatile char *)0x10000000 = c; }
#define OUT_CHAR(c) out_char(c)
#endif

#define NOINLINE __attribute__((noinline))

static void out_str(const char *s) {
  while (*s)
    OUT_CHAR(*s++);
}

static void out_uint(unsigned v, unsigned base) {
  char buf[12];
  int i = 0;
  if (v == 0) {
    OUT_CHAR('0');
    return;
  }
  while (v) {
    unsigned d = v % base;
    buf[i++] = (char)(d < 10 ? '0' + d : 'a' + d - 10);
    v /= base;
  }
  while (i > 0)
    OUT_CHAR(buf[--i]);
}

/* print a double with 6 fractional digits (values in this test are exact
 * binary fractions, so the digits are stable) */
static void out_double(double v) {
  unsigned ip;
  double frac;
  int i;
  if (v != v) {
    out_str("nan");
    return;
  }
  if (v < 0.0) {
    OUT_CHAR('-');
    v = -v;
  }
  ip = (unsigned)v;
  out_uint(ip, 10);
  OUT_CHAR('.');
  frac = v - (double)ip;
  for (i = 0; i < 6; i++) {
    int d;
    frac *= 10.0;
    d = (int)frac;
    OUT_CHAR((char)('0' + d));
    frac -= (double)d;
  }
}

NOINLINE static void my_printf(const char *fmt, ...) {
  va_list ap;
  const char *p;
  va_start(ap, fmt);
  for (p = fmt; *p; p++) {
    if (*p != '%') {
      OUT_CHAR(*p);
      continue;
    }
    p++;
    if (*p == 'd') {
      int v = va_arg(ap, int);
      if (v < 0) {
        OUT_CHAR('-');
        out_uint((unsigned)(-v), 10);
      } else {
        out_uint((unsigned)v, 10);
      }
    } else if (*p == 'u') {
      out_uint(va_arg(ap, unsigned), 10);
    } else if (*p == 's') {
      out_str(va_arg(ap, const char *));
    } else if (*p == 'f') {
      out_double(va_arg(ap, double));
    } else if (*p == '%') {
      OUT_CHAR('%');
    } else if (*p == 0) {
      break;
    } else {
      OUT_CHAR('%');
      OUT_CHAR(*p);
    }
  }
  va_end(ap);
}

/* 7 int fixed: a..f in i0-i5, g at stack[0], fixed stack bytes = 4.
 * First vararg double is 8-byte aligned at fp+8. */
NOINLINE double var_fixed7_d(int a, int b, int c, int d, int e, int f, int g,
                             ...) {
  va_list ap;
  double x, y;
  int z;
  va_start(ap, g);
  x = va_arg(ap, double);
  y = va_arg(ap, double);
  z = va_arg(ap, int);
  va_end(ap);
  return (double)(a + b + c + d + e + f + g) + x + y + (double)z;
}

/* 6 int fixed in regs + fixed double g on stack (stack bytes = 8) */
NOINLINE long long var_fixed6_d_mix(int a, int b, int c, int d, int e, int f,
                                    double g, ...) {
  va_list ap;
  long long h;
  double k;
  va_start(ap, g);
  h = va_arg(ap, long long);
  k = va_arg(ap, double);
  va_end(ap);
  return (long long)(a + b + c + d + e + f) + (long long)(g * 4.0) + h +
         (long long)(k * 2.0);
}

/* 7 int fixed (g at stack[0]) + fixed long long h at stack[8..12],
 * fixed stack bytes = 16; varargs follow at fp+16. */
NOINLINE double var_fixed7_ll(int a, int b, int c, int d, int e, int f, int g,
                              long long h, ...) {
  va_list ap;
  double x, y;
  va_start(ap, h);
  x = va_arg(ap, double);
  y = va_arg(ap, double);
  va_end(ap);
  return (double)(a + b + c + d + e + f + g) + (double)h + x + y;
}

/* va_copy with double varargs */
NOINLINE double var_copy_d(int a, int b, int c, int d, int e, int f, int g,
                           ...) {
  va_list ap, ap2;
  double x, y, z;
  va_start(ap, g);
  va_copy(ap2, ap);
  x = va_arg(ap, double);
  y = va_arg(ap2, double);
  z = va_arg(ap2, double);
  va_end(ap);
  va_end(ap2);
  return (double)(a + b + c + d + e + f + g) + x + y + z;
}

/* 8 fixed pieces (7 int + fmt pointer; g and fmt on stack), then varargs */
NOINLINE void show8(int a, int b, int c, int d, int e, int f, int g,
                    const char *fmt, ...) {
  va_list ap;
  double v;
  va_start(ap, fmt);
  out_uint((unsigned)(a + b + c + d + e + f + g), 10);
  OUT_CHAR(' ');
  out_str(fmt);
  v = va_arg(ap, double);
  OUT_CHAR(' ');
  out_double(v);
  OUT_CHAR('\n');
  va_end(ap);
}

/* float varargs are promoted to double by the caller (float->double libcall) */
NOINLINE double sum_f_var(int n, ...) {
  va_list ap;
  double s = 0.0;
  int i;
  va_start(ap, n);
  for (i = 0; i < n; i++)
    s += va_arg(ap, double);
  va_end(ap);
  return s;
}

NOINLINE double ret_d_fixed7(int a, int b, int c, int d, int e, int f, int g,
                             double x) {
  return (double)(a + b + c + d + e + f + g) * x;
}

int main(void) {
  double d;
  long long ll;

  /* 28 + 1.5 - 0.25 + 9 = 38.25 */
  d = var_fixed7_d(1, 2, 3, 4, 5, 6, 7, 1.5, -0.25, 9);
  if (d != 38.25) return 1;

  /* 21 + (long long)(2.5*4) + 100000000000 + (long long)(0.75*2)
     = 21 + 10 + 100000000000 + 1 = 100000000032 */
  ll = var_fixed6_d_mix(1, 2, 3, 4, 5, 6, 2.5, 100000000000LL, 0.75);
  if (ll != 100000000032LL) return 2;

  /* 28 + 1000 + 1.25 + 2.5 = 1031.75 */
  d = var_fixed7_ll(1, 2, 3, 4, 5, 6, 7, 1000LL, 1.25, 2.5);
  if (d != 1031.75) return 3;

  /* ap and ap2 both start at the first vararg: x=1.5 (ap), y=1.5, z=2.25
     (ap2) -> 28 + 5.25 = 33.25 */
  d = var_copy_d(1, 2, 3, 4, 5, 6, 7, 1.5, 2.25, 3.125);
  if (d != 33.25) return 4;

  /* float varargs promoted to double: 1.5f + 2.25f + -0.5f = 3.25 */
  d = sum_f_var(3, 1.5f, 2.25f, -0.5f);
  if (d != 3.25) return 5;

  /* fixed double parameter > 6 pieces: (28) * 0.5 = 14.0 */
  d = ret_d_fixed7(1, 2, 3, 4, 5, 6, 7, 0.5);
  if (d != 14.0) return 6;

  show8(1, 2, 3, 4, 5, 6, 7, "x", 2.5);
  my_printf("f=%f g=%f h=%f d=%d s=%s\n", 3.25f, -0.75f, 0.125, 42, "ok");
  my_printf("pi-ish=%f\n", 3.5f * 1.5f);
  return 0;
}
