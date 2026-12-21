/* VSA32 v0.9: fixed arguments beyond 6 go on the stack.
 *
 * ABI under test:
 *   - first 6 fixed 4-byte pieces: caller o0-o5 -> callee i0-i5
 *   - remaining fixed pieces: caller stores at [new_sp + off], callee fp is the
 *     caller's sp at the call, so it reads [fp + off]
 *   - >=8-byte original args that start on the stack are 8-byte aligned
 *   - a 64-bit arg straddling the register/stack boundary has its low half in
 *     o5 and its high half at [fp+0]
 *   - sret hidden pointer counts as fixed piece 0
 *   - varargs follow the fixed stack args (va_start base = fp + fixed stack bytes)
 */
#include <stdarg.h>

#define NOINLINE __attribute__((noinline))

NOINLINE int sum10(int a, int b, int c, int d, int e, int f, int g, int h,
                   int i, int j) {
  return a * 1 + b * 2 + c * 3 + d * 4 + e * 5 + f * 6 + g * 7 + h * 8 +
         i * 9 + j * 10;
}

NOINLINE int sum12(int a, int b, int c, int d, int e, int f, int g, int h,
                   int i, int j, int k, int l) {
  return a * 1 + b * 2 + c * 3 + d * 4 + e * 5 + f * 6 + g * 7 + h * 8 +
         i * 9 + j * 10 + k * 11 + l * 12;
}

NOINLINE int psum12(int a, int b, int c, int d, int e, int f, int g,
                    const int *p, int h, const int *q, int i, int j) {
  return a + b * 2 + c * 3 + d * 4 + e * 5 + f * 6 + g * 7 + p[0] * 8 +
         h * 9 + q[1] * 10 + i * 11 + j * 12;
}

/* long long argument split across the register/stack boundary:
 *   a..e = pieces 0..4, x.lo = piece 5 (o5), x.hi = stack[0], g = stack[4]. */
NOINLINE long long split64(int a, int b, int c, int d, int e, long long x,
                           int g) {
  return (long long)(a + b * 2 + c * 3 + d * 4 + e * 5 + g * 7) * 1000 + x;
}

/* 7 int pieces: g is stack[0]; then x (8-byte aligned) at stack[8..12],
 * y at stack[16], z (8-byte aligned) at stack[24..28], w at stack[32]. */
NOINLINE long long align64(int a, int b, int c, int d, int e, int f, int g,
                           long long x, int y, long long z, int w) {
  return (long long)(a + b + c + d + e + f + g + y + w) + x + z;
}

NOINLINE long long sum8ll(long long a0, long long a1, long long a2,
                          long long a3, long long a4, long long a5,
                          long long a6, long long a7) {
  return a0 + a1 * 2 + a2 * 3 + a3 * 4 + a4 * 5 + a5 * 6 + a6 * 7 + a7 * 8;
}

/* sret hidden pointer is piece 0, so only a..e are in registers. */
NOINLINE long long ret64_many(int a, int b, int c, int d, int e, int f, int g,
                              int h, int i, int j) {
  return (long long)a * 1 + (long long)b * 2 + (long long)c * 3 +
         (long long)d * 4 + (long long)e * 5 + (long long)f * 6 +
         (long long)g * 7 + (long long)h * 8 + (long long)i * 9 +
         (long long)j * 10;
}

/* mixed pointer / int / long long with more than 6 pieces. */
NOINLINE long long mixed(int tag, const int *p, int a, int b, int c, int d,
                         long long x, int *q, const int *r, int e) {
  *q = tag + a + b;
  return (long long)(tag + a + b + c + d + e + p[2] + r[0]) + x;
}

/* recursion through the virtual-window trap handler with stack args */
NOINLINE int rec_many(int depth, int a, int b, int c, int d, int e, int f,
                      int g, int h) {
  if (depth <= 0)
    return a + b * 2 + c * 3 + d * 4 + e * 5 + f * 6 + g * 7 + h * 8;
  return 1 + rec_many(depth - 1, b, c, d, e, f, g, h, a + 1);
}

/* fixed args > 6 combined with varargs */
NOINLINE int many_var(int a, int b, int c, int d, int e, int f, int g, int h,
                      ...) {
  va_list ap;
  int s;
  int i;
  va_start(ap, h);
  s = a + b * 2 + c * 3 + d * 4 + e * 5 + f * 6 + g * 7 + h * 8;
  for (i = 0; i < 4; i++)
    s += va_arg(ap, int) * (i + 1);
  va_end(ap);
  return s;
}

NOINLINE long long many_var64(int a, int b, int c, int d, int e, int f, int g,
                              ...) {
  va_list ap;
  long long x, z;
  int y;
  va_start(ap, g);
  x = va_arg(ap, long long);
  y = va_arg(ap, int);
  z = va_arg(ap, long long);
  va_end(ap);
  return (long long)(a + b * 2 + c * 3 + d * 4 + e * 5 + f * 6 + g * 7) + x +
         y + z;
}

typedef int (*sum10_fn)(int, int, int, int, int, int, int, int, int, int);
typedef long long (*align64_fn)(int, int, int, int, int, int, int, long long,
                                int, long long, int);

volatile sum10_fn vfp10 = sum10;
volatile align64_fn vfp_align = align64;

int main(void) {
  int p[3] = {11, 22, 33};
  int q[3] = {0, 0, 0};
  int r[3] = {44, 55, 66};
  int i, depth;
  int k[8];

  if (sum10(1, 2, 3, 4, 5, 6, 7, 8, 9, 10) != 385)
    return 1;
  if (sum12(10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 110, 120) != 6500)
    return 2;
  if (sum10(-1, -2, -3, -4, -5, -6, -7, -8, -9, -10) != -385)
    return 3;

  /* 1+4+9+16+25+36+49 + 11*8 + 8*9 + 0*10 + 9*11 + 10*12
     = 140 + 88 + 72 + 99 + 120 = 519 */
  if (psum12(1, 2, 3, 4, 5, 6, 7, p, 8, q, 9, 10) != 519)
    return 4;

  /* a..e = 1..5, g = 6: 1+4+9+16+25+42 = 97 */
  if (split64(1, 2, 3, 4, 5, 50000000000LL, 6) != 97 * 1000 + 50000000000LL)
    return 5;
  if (split64(0, 0, 0, 0, 0, -1234567890123LL, 0) != -1234567890123LL)
    return 6;

  if (align64(1, 2, 3, 4, 5, 6, 7, 100000000000LL, 8, 200000000000LL, 10) !=
      46 + 300000000000LL)
    return 7;
  if (align64(1, 2, 3, 4, 5, 6, 7, -1LL, 8, 3LL, 10) != 46 + 2)
    return 8;

  /* 1*1 + 2*2 + ... + 8*8 = 204, with values around 2^40 */
  {
    long long base = 1000000000000LL;
    long long got = sum8ll(base + 1, base + 2, base + 3, base + 4, base + 5,
                           base + 6, base + 7, base + 8);
    long long want = base * 36 + 204;
    if (got != want)
      return 9;
  }

  if (ret64_many(1, 2, 3, 4, 5, 6, 7, 8, 9, 10) != 385)
    return 10;

  {
    /* tag 3, p[2]=33, r[0]=44: 3+5+7+9+2+11+33+44 = 114 */
    long long want = 114 + 7777777777LL;
    if (mixed(3, p, 5, 7, 9, 2, 7777777777LL, q, r, 11) != want)
      return 11;
    if (q[0] != 15)
      return 12;
  }

  /* reference: rotate [a..h] left and increment the moved element a times */
  depth = 26;
  k[0] = 1; k[1] = 2; k[2] = 3; k[3] = 4; k[4] = 5; k[5] = 6; k[6] = 7; k[7] = 8;
  for (i = 0; i < depth; i++) {
    int t = k[0] + 1;
    int j;
    for (j = 0; j < 7; j++)
      k[j] = k[j + 1];
    k[7] = t;
  }
  {
    int want = depth, j;
    for (j = 0; j < 8; j++)
      want += k[j] * (j + 1);
    if (rec_many(26, 1, 2, 3, 4, 5, 6, 7, 8) != want)
      return 13;
  }

  /* fixed part: 1+4+9+16+25+36+49+64 = 204; varargs 10,20,30,40 weighted
     1..4 = 10+40+90+160 = 300 -> 504 */
  if (many_var(1, 2, 3, 4, 5, 6, 7, 8, 10, 20, 30, 40) != 504)
    return 14;
  /* fixed part: 1+4+9+16+25+36+49 = 140; varargs x=100000000000, y=8,
     z=-3 -> 140 + 100000000000 + 8 - 3 */
  if (many_var64(1, 2, 3, 4, 5, 6, 7, 100000000000LL, 8, -3LL) !=
      140 + 100000000000LL + 8 - 3LL)
    return 15;

  /* indirect calls through function pointers with stack args */
  if (vfp10(1, 2, 3, 4, 5, 6, 7, 8, 9, 10) != 385)
    return 16;
  if (vfp_align(1, 2, 3, 4, 5, 6, 7, 100000000000LL, 8, 200000000000LL, 10) !=
      46 + 300000000000LL)
    return 17;

  return 0;
}
