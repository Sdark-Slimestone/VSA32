/* 最小可变参数 ABI（指针型 va_list，变参全部走栈）：
 * - int f(int n, ...) 里 n 走 i0，变参从被调者 fp+0 开始依次 4 字节槽
 * - va_start / va_arg / va_end / va_copy 均由 clang 前端 + 后端 VASTART
 *   支持（va_arg 在 RISC-V 指针型 va_list 下展开为普通 load/指针步进）
 * - 自带一个极简 printf（%d/%u/%x/%c/%s/%%），经 UART 输出 */
#include <stdarg.h>

__attribute__((noinline)) int sum_var(int n, ...) {
  va_list ap;
  va_start(ap, n);
  int s = 0;
  for (int i = 0; i < n; i++)
    s += va_arg(ap, int);
  va_end(ap);
  return s;
}

__attribute__((noinline)) int mix_var(int tag, ...) {
  va_list ap, ap2;
  va_start(ap, tag);
  va_copy(ap2, ap);
  int a = va_arg(ap, int);
  int b = va_arg(ap, int);
  const char *s = va_arg(ap, const char *);
  int c = va_arg(ap, int);
  va_end(ap);
  int d = va_arg(ap2, int);
  va_end(ap2);
  int len = 0;
  while (s[len])
    len++;
  return tag + a + b + c + d + len;
}

__attribute__((noinline)) static void out_char(char c) {
  *(volatile char *)0x10000000 = c;
}

__attribute__((noinline)) static void out_str(const char *s) {
  while (*s)
    out_char(*s++);
}

__attribute__((noinline)) static void out_uint(unsigned v, unsigned base) {
  char buf[12];
  int i = 0;
  if (v == 0) {
    out_char('0');
    return;
  }
  while (v) {
    unsigned d = v % base;
    buf[i++] = (char)(d < 10 ? '0' + d : 'a' + d - 10);
    v /= base;
  }
  while (i > 0)
    out_char(buf[--i]);
}

/* 拆成 noinline 小函数，避免单个函数的条件分支树超过 B 型 ±4KB 范围 */
__attribute__((noinline)) static void print_spec(char c, va_list *app) {
  if (c == 'd') {
    int v = va_arg(*app, int);
    if (v < 0) {
      out_char('-');
      out_uint((unsigned)(-v), 10);
    } else {
      out_uint((unsigned)v, 10);
    }
  } else if (c == 'u') {
    out_uint(va_arg(*app, unsigned), 10);
  } else if (c == 'x') {
    out_uint(va_arg(*app, unsigned), 16);
  } else if (c == 'c') {
    out_char((char)va_arg(*app, int));
  } else if (c == 's') {
    const char *s = va_arg(*app, const char *);
    if (!s)
      s = "(null)";
    out_str(s);
  } else if (c == '%') {
    out_char('%');
  } else {
    out_char('%');
    out_char(c);
  }
}

int my_printf(const char *fmt, ...) {
  va_list ap;
  va_start(ap, fmt);
  int n = 0;
  for (const char *p = fmt; *p; p++) {
    if (*p != '%') {
      out_char(*p);
    } else {
      p++;
      if (*p)
        print_spec(*p, &ap);
      else
        break;
    }
    n++;
  }
  va_end(ap);
  return n;
}

__attribute__((noinline)) long long sum64_var(int n, ...) {
  va_list ap;
  va_start(ap, n);
  long long s = 0;
  for (int i = 0; i < n; i++)
    s += va_arg(ap, long long);
  va_end(ap);
  return s;
}

__attribute__((noinline)) long long mix64_var(int tag, ...) {
  va_list ap;
  va_start(ap, tag);
  int x = va_arg(ap, int);
  long long y = va_arg(ap, long long);
  int z = va_arg(ap, int);
  va_end(ap);
  return (long long)tag + x + y + z;
}

/* v0.9: fixed params > 6 + varargs. 7 int fixed: a..f in i0-i5, g on stack
 * at fp+0; fixed stack bytes = 4, so the first vararg slot is fp+4. */
__attribute__((noinline)) int fixed7_var(int a, int b, int c, int d, int e,
                                         int f, int g, ...) {
  va_list ap;
  int s;
  va_start(ap, g);
  s = a + b * 2 + c * 3 + d * 4 + e * 5 + f * 6 + g * 7;
  s += va_arg(ap, int);
  s += va_arg(ap, int) * 10;
  va_end(ap);
  return s;
}

/* fixed stack bytes = 4, first vararg is long long -> 8-byte aligned at fp+8 */
__attribute__((noinline)) long long fixed7_var64(int a, int b, int c, int d,
                                                 int e, int f, int g, ...) {
  va_list ap;
  long long x;
  int y;
  va_start(ap, g);
  x = va_arg(ap, long long);
  y = va_arg(ap, int);
  va_end(ap);
  return (long long)(a + b + c + d + e + f + g) + x + y;
}

/* 7 int + long long fixed: g at stack[0], h at stack[8..12], fixed stack
 * bytes = 16; varargs follow at fp+16. */
__attribute__((noinline)) long long fixed8_var64(int a, int b, int c, int d,
                                                 int e, int f, int g,
                                                 long long h, ...) {
  va_list ap;
  long long x, z, s;
  int y;
  va_start(ap, h);
  s = (long long)(a + b + c + d + e + f + g) + h;
  x = va_arg(ap, long long);
  y = va_arg(ap, int);
  z = va_arg(ap, long long);
  va_end(ap);
  return s + x + y + z;
}

volatile int vn = 4;

int main(void) {
  if (sum_var(0) != 0)
    return 1;
  if (sum_var(1, 42) != 42)
    return 2;
  if (sum_var(4, 10, 20, 30, 40) != 100)
    return 3;
  if (sum_var(10, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10) != 55)
    return 4;
  if (sum_var(7, -1, -2, -3, -4, -5, -6, -7) != -28)
    return 5;
  if (sum_var(vn, 100, 200, 300, 400) != 1000)
    return 6;
  /* tag=1, a=2, b=3, s="hello"(len 5), c=5; ap2 读到 a=2 -> 1+2+3+5+2+5 = 18 */
  if (mix_var(1, 2, 3, "hello", 5) != 18)
    return 7;
  /* i64 变参：3 个 long long 各按 8 字节对齐放栈 */
  if (sum64_var(3, 1LL, 5000000000LL, -2LL) != 4999999999LL)
    return 8;
  if (sum64_var(1, -9000000000LL) != -9000000000LL)
    return 9;
  /* 混合：int(4B) 后 long long 对齐到 8，再 int */
  if (mix64_var(1, 7, 10000000000LL, 9) != 10000000017LL)
    return 10;
  /* fixed 1..7 weighted 1..7 = 140; varargs 100 + 200*10 = 2240 */
  if (fixed7_var(1, 2, 3, 4, 5, 6, 7, 100, 200) != 2240)
    return 11;
  /* fixed sum 28; vararg x=100000000000, y=8 */
  if (fixed7_var64(1, 2, 3, 4, 5, 6, 7, 100000000000LL, 8) !=
      28 + 100000000000LL + 8)
    return 12;
  /* fixed sum 28 + h=3000000000; varargs 100000000000, 8, -5 */
  if (fixed8_var64(1, 2, 3, 4, 5, 6, 7, 3000000000LL, 100000000000LL, 8,
                   -5LL) != 28 + 3000000000LL + 100000000000LL + 8 - 5LL)
    return 13;
  my_printf("sum=%d hex=%x u=%u c=%c s=%s\n", sum_var(3, 1, 2, 3), 0xBEEF,
            4000000000u, 'Z', "ok");
  my_printf("many: %d %d %d %d %d %d %d %d\n", 1, 2, 3, 4, 5, 6, 7, 100);
  return 0;
}
