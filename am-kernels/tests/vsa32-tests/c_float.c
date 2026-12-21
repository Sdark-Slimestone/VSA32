/* VSA32 v0.9 soft-float test (f32/f64).
 *
 * All floating point operations are lowered to runtime/softfloat_rt.s
 * libcalls (__addsf3, __adddf3, __fixdfsi, ...).  This test checks bit-exact
 * IEEE-754 results (round-to-nearest-even, NaN/Inf/signed zero/subnormals),
 * comparisons, int<->float conversions, f32<->f64 conversions, parameter
 * passing/returning, arrays and structs containing floats.
 * Must pass with both -O1 and -O0, on both simulators.
 */
typedef unsigned int u32;
typedef unsigned long long u64;
typedef long long i64;

typedef union { float f; u32 u; } F32U;
typedef union { double d; u64 u; } F64U;

static u32 fb(float f) { F32U x; x.f = f; return x.u; }
static float ff(u32 u) { F32U x; x.u = u; return x.f; }
static u64 db(double d) { F64U x; x.d = d; return x.u; }
static double df(u64 u) { F64U x; x.u = u; return x.d; }
static int nan_bits_f(u32 u) { return (u & 0x7f800000u) == 0x7f800000u && (u & 0x7fffffu) != 0; }
static int nan_bits_d(u64 u) { return (u & 0x7ff0000000000000ULL) == 0x7ff0000000000000ULL && (u & 0xfffffffffffffULL) != 0; }

#define NOINLINE __attribute__((noinline))

NOINLINE float f_add(float a, float b) { return a + b; }
NOINLINE float f_sub(float a, float b) { return a - b; }
NOINLINE float f_mul(float a, float b) { return a * b; }
NOINLINE float f_div(float a, float b) { return a / b; }
NOINLINE double d_add(double a, double b) { return a + b; }
NOINLINE double d_sub(double a, double b) { return a - b; }
NOINLINE double d_mul(double a, double b) { return a * b; }
NOINLINE double d_div(double a, double b) { return a / b; }

NOINLINE float f_add3(float a, float b, float c) { return a + b + c; }
NOINLINE double d_add3(double a, double b, double c) { return a + b + c; }

NOINLINE float f_from_d(double d, int k) { return (float)(d * (double)k); }
NOINLINE double d_from_f(float f, int k) { return (double)(f * (float)k); }

/* mixed 8-arg function: 12 pieces, so f2/g/d2/d3 exercise stack args */
NOINLINE double d_mixed(int a, float b, double c, i64 d, float e, double f,
                        int g, double h) {
  double r = (double)a + (double)b + c + (double)d + (double)e + f +
             (double)g + h;
  return r;
}

/* 10 float args: 10 pieces -> pieces 6..9 on the stack */
NOINLINE float f_sum10(float a, float b, float c, float d, float e, float f,
                       float g, float h, float i, float j) {
  return a + b * 2.0f + c * 3.0f + d * 4.0f + e * 5.0f + f * 6.0f +
         g * 7.0f + h * 8.0f + i * 9.0f + j * 10.0f;
}

/* 7 double args: 14 pieces -> a,b,c in regs, d..g (8 pieces) on the stack */
NOINLINE double d_sum7(double a, double b, double c, double d, double e,
                       double f, double g) {
  return a + b * 2.0 + c * 3.0 + d * 4.0 + e * 5.0 + f * 6.0 + g * 7.0;
}

struct S {
  int tag;
  float x;
  double y;
};

NOINLINE struct S make_s(float x, double y, int tag) {
  struct S s;
  s.tag = tag;
  s.x = x;
  s.y = y;
  return s;
}

NOINLINE double use_s(struct S s) {
  return s.y + (double)s.x + (double)s.tag;
}

NOINLINE void bump_s(struct S *s) {
  s->x += 1.0f;
  s->y *= 2.0;
  s->tag += 1;
}

volatile float vfa = 1.5f;
volatile float vfb = -2.25f;
volatile double vda = 1.0 / 3.0;
volatile double vdb = 2.5;
volatile int via = -12345;
volatile unsigned vua = 4000000000u;
volatile i64 vla = -1234567890123LL;
volatile u64 vula = 10000000000000000000ULL;

NOINLINE double sum_farr(const float *a, int n) {
  double s = 0.0;
  int i;
  for (i = 0; i < n; i++)
    s += (double)a[i];
  return s;
}

NOINLINE double sum_darr(const double *a, int n) {
  double s = 0.0;
  int i;
  for (i = 0; i < n; i++)
    s += a[i];
  return s;
}

int main(void) {
  volatile float zf = 0.0f;
  volatile double zd = 0.0;
  volatile float nzf = -0.0f;
  volatile double nzd = -0.0;
  float inf, nanf;
  double infd, nand;
  int i;

  /* ---- f32 arithmetic, bit exact ---- */
  if (fb(f_add(1.5f, 2.25f)) != 0x40700000u) return 1;   /* 3.75 */
  if (fb(f_sub(2.25f, 1.5f)) != 0x3f400000u) return 2;   /* 0.75 */
  if (fb(f_mul(1.5f, 2.25f)) != 0x40580000u) return 3;   /* 3.375 */
  if (fb(f_div(2.25f, 1.5f)) != 0x3fc00000u) return 4;   /* 1.5 */
  if (fb(f_add(0.1f, 0.2f)) != 0x3e99999au) return 5;
  if (fb(f_div(1.0f, 3.0f)) != 0x3eaaaaabu) return 6;
  if (fb(f_mul(vfa, vfb)) != 0xc0580000u) return 7;      /* -3.375 */
  if (fb(f_add3(vfa, 2.0f, -0.5f)) != 0x40400000u) return 8; /* 3.0 */
  /* rounding to nearest even */
  if (f_add(16777216.0f, 1.0f) != 16777216.0f) return 9;
  if (f_add(16777216.0f, 3.0f) != 16777220.0f) return 10;
  if (f_add(1.0f, 1.0e-8f) != 1.0f) return 11;

  /* ---- f64 arithmetic, bit exact ---- */
  if (db(d_add(1.5, 2.25)) != 0x400e000000000000ULL) return 12; /* 3.75 */
  if (db(d_sub(2.25, 1.5)) != 0x3fe8000000000000ULL) return 13; /* 0.75 */
  if (db(d_mul(1.5, 2.25)) != 0x400b000000000000ULL) return 14; /* 3.375 */
  if (db(d_div(2.25, 1.5)) != 0x3ff8000000000000ULL) return 15; /* 1.5 */
  if (db(d_div(1.0, 3.0)) != 0x3fd5555555555555ULL) return 16;
  if (db(d_mul(vda, vdb)) != 0x3feaaaaaaaaaaaaaULL) return 17;
  if (db(d_add3(1.0, 2.0, 0.5)) != 0x400c000000000000ULL) return 18;
  if (d_add(1.0, 1.0e-16) != 1.0) return 19;

  /* ---- signed zero, Inf, NaN ---- */
  if (fb(nzf) != 0x80000000u) return 20;
  if (fb(nzf + zf) != 0x00000000u) return 21;  /* opposite signs -> +0 */
  if (fb(nzf + nzf) != 0x80000000u) return 22;
  if (fb(nzf * 1.0f) != 0x80000000u) return 23;
  if (db(nzd + zd) != 0x0000000000000000ULL) return 24;
  if (db(nzd) != 0x8000000000000000ULL) return 25;

  inf = f_div(1.0f, zf);
  nanf = f_div(zf, zf);
  if (fb(inf) != 0x7f800000u) return 26;
  if (!(inf == inf) || !(inf > 1.0e30f) || !(inf >= inf)) return 27;
  if (fb(f_div(1.0f, nzf)) != 0xff800000u) return 28;
  if (!nan_bits_f(fb(f_sub(inf, inf)))) return 29;
  if (!nan_bits_f(fb(nanf))) return 30;
#ifdef __riscv
  if (fb(nanf) != 0x7fc00000u) return 104; /* canonical quiet NaN */
  if (fb(f_sub(inf, inf)) != 0x7fc00000u) return 105;
#endif
  if (nanf == nanf || nanf < 1.0f || nanf > 1.0f || nanf <= 1.0f ||
      nanf >= 1.0f)
    return 31;
  if (!(nanf != nanf)) return 32;
  if (!nan_bits_f(fb(f_mul(inf, zf)))) return 33;
  if (!(inf + 1.0f == inf) || !(1.0f / inf == 0.0f)) return 34;
  if (!(f_mul(vfa, 2.0f) == 3.0f)) return 35;

  infd = d_div(1.0, zd);
  nand = d_div(zd, zd);
  if (db(infd) != 0x7ff0000000000000ULL) return 36;
  if (!(infd == infd) || !(infd > 1.0e300)) return 37;
  if (db(d_div(1.0, nzd)) != 0xfff0000000000000ULL) return 38;
  if (!nan_bits_d(db(d_sub(infd, infd)))) return 39;
  if (!nan_bits_d(db(nand))) return 40;
  if (nand == nand || nand < 1.0 || nand > 1.0 || nand <= 1.0 || nand >= 1.0)
    return 41;
  if (!(nand != nand)) return 42;
  if (db(d_div(1.0, 3.0)) != 0x3fd5555555555555ULL) return 43;
  if (!(d_div(1.0, infd) == 0.0)) return 44;

  /* ---- subnormals ---- */
  {
    float t = ff(1);           /* 2^-149 */
    float t2 = ff(2);          /* 2^-148 */
    double dt = df(1);         /* 2^-1074 */
    double dt2 = df(2);        /* 2^-1073 */
    if (!(t > 0.0f) || fb(f_add(t, t)) != 2) return 45;
    if (fb(f_mul(t, 0.5f)) != 0) return 46;
    if (!(ff(0x007fffffu) + ff(1) == ff(0x00800000u))) return 47; /* max sub + min sub = min normal */
    if (!(dt > 0.0) || db(d_add(dt, dt)) != 2) return 48;
    if (db(d_mul(dt, 0.5)) != 0) return 49;
    if (!(df(0x000fffffffffffffULL) + dt == df(0x0010000000000000ULL)))
      return 50;
    if (fb(f_mul(ff(1), 1.5f)) != 2) return 51; /* tie -> even significand 2 */
  }

  /* ---- comparisons (int and double) ---- */
  {
    volatile float a = 1.5f, b = 2.5f;
    volatile double da = -1.25, dbb = 0.0;
    if (!(a < b) || !(a <= b) || (a > b) || (a >= b) || (a == b) || !(a != b))
      return 52;
    if (!(b > a) || !(b >= a) || !(a <= a) || !(a == a)) return 53;
    if (!(nzf == zf) || !(nzf <= zf) || !(nzf >= zf) || (nzf < zf) ||
        (nzf > zf))
      return 54;
    if (!(da < dbb) || !(dbb > da) || !(da <= da) || (da == dbb)) return 55;
    if (nand < 0.0 || nand > 0.0 || nand <= 0.0 || nand >= 0.0 || nand == 0.0)
      return 56;
    if (nand == da || da == nand || !(nand != da)) return 57;
  }

  /* ---- int/uint <-> float/double ---- */
  if (fb((float)via) != 0xc640e400u) return 58;        /* -12345.0f */
  if (db((double)via) != 0xc0c81c8000000000ULL) return 59;
  if (fb((float)vua) != 0x4f6e6b28u) return 60;        /* 4e9 exactly representable */
  if ((unsigned)((float)vua) != vua) return 61;
  if (fb((float)16777217u) != 0x4b800000u) return 62;  /* ties to even 2^24 */
  if (fb((float)16777219u) != 0x4b800002u) return 63;  /* ties to even 2^24+4 */
  if (db((double)(1LL << 53)) != 0x4340000000000000ULL) return 64;
  if ((double)((1LL << 53) + 1) != (double)(1LL << 53)) return 65;
  if (db((double)vla) != 0xc271f71fb04cb000ULL) return 66;
  if (fb((float)vla) != 0xd38fb8feu) return 67;
  {
    volatile u64 big = 10000000000000000000ULL;
    if (db((double)big) != 0x43e158e460913d00ULL) return 68;
    if (fb((float)big) != 0x5f0ac723u) return 69;
  }
  /* float -> int (truncation toward zero, saturation on overflow/NaN) */
  if ((int)ff(0x40600000u) != 3) return 70;            /* 3.5 -> 3 */
  if ((int)ff(0xc0600000u) != -3) return 71;           /* -3.5 -> -3 */
  if ((unsigned)ff(0x3f800000u) != 1u) return 72;
#ifdef __riscv
  /* our soft-float saturates on out-of-range/NaN (host x86 would trap/UB) */
  if ((int)nand != 0) return 73;                       /* NaN -> 0 */
  if ((unsigned)inf != 0xffffffffu) return 74;         /* overflow saturates */
  if ((int)inf != 0x7fffffff) return 75;
  if ((int)d_div(-1.0, 0.0) != (int)0x80000000u) return 76;
  if ((i64)d_div(1.0, 1.0e-300) != 0x7fffffffffffffffLL) return 77;
#endif
  if ((i64)(-1.5e18) != -1500000000000000000LL) return 78;
  if ((i64)(1.0e18) != 1000000000000000000LL) return 79;
  {
    volatile double bigd = 1.0e19;
    volatile u64 u = (u64)bigd;
    if (u != 10000000000000000000ULL) return 80;
  }

  /* ---- f32 <-> f64 ---- */
  if (db(d_from_f(1.5f, 1)) != 0x3ff8000000000000ULL) return 81;
  if (fb(f_from_d(1.5, 2)) != 0x40400000u) return 82;
  if (fb((float)0.1) != 0x3dcccccdU) return 83;
  if (db((double)0.1f) != 0x3fb99999a0000000ULL) return 84;
  if (fb((float)(double)16777217) != 0x4b800000u) return 85;
  if (db((double)ff(1)) != 0x36a0000000000000ULL) return 86; /* 2^-149 */
  if (fb((float)df(1)) != 0) return 87;                       /* 2^-1074 -> 0 */
  if (fb((float)(-1.0e300)) != 0xff800000u) return 88;        /* overflow -> -inf */
  if (db((double)ff(0x7f7fffffu)) != 0x47efffffe0000000ULL) return 89;

  /* ---- more than 6 float/double arguments ---- */
  /* 1..10 weighted = 385 */
  if (f_sum10(1.0f, 2.0f, 3.0f, 4.0f, 5.0f, 6.0f, 7.0f, 8.0f, 9.0f, 10.0f) !=
      385.0f)
    return 90;
  /* 1..7 weighted = 140 */
  if (d_sum7(1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0) != 140.0) return 91;
  if (d_mixed(1, 2.5f, 3.25, 1000000000000LL, -1.5f, 4.75, 8, 0.125) !=
      1.0 + 2.5 + 3.25 + 1000000000000.0 - 1.5 + 4.75 + 8.0 + 0.125)
    return 92;

  /* ---- arrays and structs ---- */
  {
    float fa[4];
    double da[4];
    fa[0] = 1.5f; fa[1] = -2.25f; fa[2] = 0.5f; fa[3] = 10.0f;
    da[0] = 1.5;  da[1] = -2.25;  da[2] = 0.5;  da[3] = 10.0;
    if (sum_farr(fa, 4) != 9.75) return 93;
    if (sum_darr(da, 4) != 9.75) return 94;
    for (i = 0; i < 4; i++) {
      fa[i] = fa[i] * 2.0f;
      da[i] = da[i] * 2.0;
    }
    if (sum_farr(fa, 4) != 19.5) return 95;
    if (sum_darr(da, 4) != 19.5) return 96;
    {
      struct S s = make_s(1.25f, 2.5, 7);
      if (s.tag != 7 || s.x != 1.25f || s.y != 2.5) return 97;
      if (use_s(s) != 10.75) return 98;
      bump_s(&s);
      if (s.tag != 8 || s.x != 2.25f || s.y != 5.0) return 99;
      if (use_s(s) != 15.25) return 100;
    }
    {
      struct S arr[2];
      arr[0] = make_s(0.5f, 1.5, 1);
      arr[1] = make_s(-1.0f, 4.0, 2);
      if (arr[0].y + arr[1].y + (double)arr[0].x + (double)arr[1].x != 5.0)
        return 101;
    }
  }

  /* ---- pseudo-random-ish accumulation loop (runtime values) ---- */
  {
    float f = 0.0f;
    double d = 0.0;
    for (i = 1; i <= 10; i++) {
      f += 1.0f / (float)i;
      d += 1.0 / (double)i;
    }
    /* H(10) ~= 2.9289682539682538; compare against known bits (soft-float
     * divisions are cycle-heavy, so keep the runtime loop short enough that
     * the whole test finishes inside the simulator's default 200k budget). */
    if (db(d) != 0x40076e86e86e86e8ULL) return 102;
    if (fb(f) != 0x403b7438u) return 103;
  }

  return 0;
}
