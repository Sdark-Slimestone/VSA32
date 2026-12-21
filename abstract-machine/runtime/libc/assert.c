/* VSA32 libc: assert failure reporting (UART) + abort. */
#include <assert.h>
#include <stdlib.h>

static void vsa_assert_putc(char c) {
  *(volatile unsigned char *)0x10000000u = (unsigned char)c;
}

static void vsa_assert_puts(const char *s) {
  while (*s)
    vsa_assert_putc(*s++);
}

static void vsa_assert_uint(unsigned int v) {
  char buf[12];
  int n = 0;
  if (v == 0)
    buf[n++] = '0';
  while (v) {
    buf[n++] = (char)('0' + v % 10u);
    v /= 10u;
  }
  while (n > 0)
    vsa_assert_putc(buf[--n]);
}

void __assert_fail(const char *expr, const char *file, unsigned int line,
                   const char *func) {
  vsa_assert_puts(file ? file : "?");
  vsa_assert_putc(':');
  vsa_assert_uint(line);
  vsa_assert_puts(": ");
  if (func && *func) {
    vsa_assert_puts(func);
    vsa_assert_puts(": ");
  }
  vsa_assert_puts("Assertion `");
  vsa_assert_puts(expr ? expr : "?");
  vsa_assert_puts("' failed.\n");
  abort();
}
