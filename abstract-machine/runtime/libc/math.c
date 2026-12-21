/* VSA32 libc: basic <math.h> (compiled by our toolchain; arithmetic uses the
 * soft-float runtime, no host libm).  fmod/fmodf come from softfloat_rt.s.
 *
 * Internal helpers are always_inline: the VSA32 call ABI spills into virtual
 * windows after 6 nested calls, and the soft-float helpers themselves use a
 * few call levels, so keeping libm shallow matters for speed. */
#include <errno.h>
#include <math.h>
#include <stdint.h>

#define VSA_INLINE static inline __attribute__((always_inline))

typedef union {
  double d;
  uint64_t u;
} vsa_dbits;

typedef union {
  float f;
  uint32_t u;
} vsa_fbits;

VSA_INLINE double vsa_nan(void) {
  vsa_dbits v;
  v.u = 0x7ff8000000000000ULL;
  return v.d;
}

VSA_INLINE double vsa_inf(int neg) {
  vsa_dbits v;
  v.u = neg ? 0xfff0000000000000ULL : 0x7ff0000000000000ULL;
  return v.d;
}

VSA_INLINE double vsa_zero(int neg) {
  vsa_dbits v;
  v.u = neg ? 0x8000000000000000ULL : 0ULL;
  return v.d;
}

/* ---------------- fabs / copysign ---------------- */

VSA_INLINE double vsa_fabs_core(double x) {
  vsa_dbits v;
  v.d = x;
  v.u &= 0x7fffffffffffffffULL;
  return v.d;
}

double fabs(double x) { return vsa_fabs_core(x); }

float fabsf(float x) {
  vsa_fbits v;
  v.f = x;
  v.u &= 0x7fffffffu;
  return v.f;
}

VSA_INLINE double vsa_copysign_core(double x, double y) {
  vsa_dbits a, b;
  a.d = x;
  b.d = y;
  a.u = (a.u & 0x7fffffffffffffffULL) | (b.u & 0x8000000000000000ULL);
  return a.d;
}

double copysign(double x, double y) { return vsa_copysign_core(x, y); }

float copysignf(float x, float y) {
  vsa_fbits a, b;
  a.f = x;
  b.f = y;
  a.u = (a.u & 0x7fffffffu) | (b.u & 0x80000000u);
  return a.f;
}

/* ---------------- floor/ceil/trunc/round ---------------- */

VSA_INLINE double vsa_floor_core(double x) {
  vsa_dbits v;
  int e;
  uint64_t fracmask;
  v.d = x;
  e = (int)((v.u >> 52) & 0x7ff) - 1023;
  if (e >= 52)
    return x;
  if (e < 0) {
    if ((v.u & 0x7fffffffffffffffULL) == 0)
      return x;
    if (v.u >> 63)
      return -1.0;
    return 0.0;
  }
  fracmask = (1ULL << (52 - e)) - 1;
  if ((v.u & fracmask) == 0)
    return x;
  if (v.u >> 63) {
    v.u = (v.u & ~fracmask) + (1ULL << (52 - e));
    return v.d;
  }
  v.u &= ~fracmask;
  return v.d;
}

VSA_INLINE double vsa_ceil_core(double x) {
  vsa_dbits v;
  int e;
  uint64_t fracmask;
  v.d = x;
  e = (int)((v.u >> 52) & 0x7ff) - 1023;
  if (e >= 52)
    return x;
  if (e < 0) {
    if ((v.u & 0x7fffffffffffffffULL) == 0)
      return x;
    if (v.u >> 63)
      return vsa_zero(1);
    return 1.0;
  }
  fracmask = (1ULL << (52 - e)) - 1;
  if ((v.u & fracmask) == 0)
    return x;
  if (!(v.u >> 63))
    v.u = (v.u & ~fracmask) + (1ULL << (52 - e));
  else
    v.u &= ~fracmask;
  return v.d;
}

VSA_INLINE double vsa_trunc_core(double x) {
  vsa_dbits v;
  int e;
  v.d = x;
  e = (int)((v.u >> 52) & 0x7ff) - 1023;
  if (e >= 52)
    return x;
  if (e < 0)
    return vsa_zero((int)(v.u >> 63));
  v.u &= ~((1ULL << (52 - e)) - 1);
  return v.d;
}

VSA_INLINE double vsa_round_core(double x) {
  vsa_dbits v;
  int e;
  uint64_t sign, mag, mask, half;
  v.d = x;
  sign = v.u & 0x8000000000000000ULL;
  mag = v.u & 0x7fffffffffffffffULL;
  e = (int)((mag >> 52) & 0x7ff) - 1023;
  if (e >= 52)
    return x;
  if (mag == 0)
    return x;
  if (e < 0) {
    if (mag < 0x3fe0000000000000ULL)
      return vsa_zero(sign != 0);
    v.u = sign | 0x3ff0000000000000ULL;
    return v.d;
  }
  mask = (1ULL << (52 - e)) - 1;
  half = 1ULL << (51 - e);
  mag = (mag + half) & ~mask;
  v.u = sign | mag;
  return v.d;
}

double floor(double x) { return vsa_floor_core(x); }
double ceil(double x) { return vsa_ceil_core(x); }
double trunc(double x) { return vsa_trunc_core(x); }
double round(double x) { return vsa_round_core(x); }
float floorf(float x) { return (float)vsa_floor_core((double)x); }
float ceilf(float x) { return (float)vsa_ceil_core((double)x); }
float truncf(float x) { return (float)vsa_trunc_core((double)x); }
float roundf(float x) { return (float)vsa_round_core((double)x); }

/* ---------------- fmin / fmax ---------------- */

VSA_INLINE double vsa_fmin_core(double x, double y) {
  if (x != x)
    return y;
  if (y != y)
    return x;
  if (x == 0.0 && y == 0.0)
    return signbit(x) ? x : y;
  return x < y ? x : y;
}

VSA_INLINE double vsa_fmax_core(double x, double y) {
  if (x != x)
    return y;
  if (y != y)
    return x;
  if (x == 0.0 && y == 0.0)
    return signbit(x) ? y : x;
  return x > y ? x : y;
}

double fmin(double x, double y) { return vsa_fmin_core(x, y); }
double fmax(double x, double y) { return vsa_fmax_core(x, y); }
float fminf(float x, float y) { return (float)vsa_fmin_core((double)x, (double)y); }
float fmaxf(float x, float y) { return (float)vsa_fmax_core((double)x, (double)y); }

/* ---------------- sqrt ---------------- */

VSA_INLINE double vsa_sqrt_core(double x) {
  vsa_dbits v, y;
  int expf, sign, i;
  double xx;
  v.d = x;
  sign = (int)(v.u >> 63);
  expf = (int)((v.u >> 52) & 0x7ff);
  if (expf == 0x7ff) {
    if ((v.u << 12) != 0)
      return x + x; /* NaN */
    if (sign) {
      errno = EDOM;
      return vsa_nan();
    }
    return x; /* +Inf */
  }
  if ((v.u & 0x7fffffffffffffffULL) == 0)
    return x; /* +-0 */
  if (sign) {
    errno = EDOM;
    return vsa_nan();
  }
  xx = x;
  if (expf == 0)
    xx = x * 18446744073709551616.0; /* 2^64, normalise subnormals */
  y.d = xx;
  y.u = (y.u >> 1) + 0x1ff8000000000000ULL;
  for (i = 0; i < 6; i++)
    y.d = 0.5 * (y.d + xx / y.d);
  if (expf == 0)
    y.d = y.d * 2.3283064365386963e-10; /* 2^-32 */
  return y.d;
}

double sqrt(double x) { return vsa_sqrt_core(x); }
float sqrtf(float x) { return (float)vsa_sqrt_core((double)x); }

/* ---------------- exp ---------------- */

VSA_INLINE double vsa_scale2(double r, int k) {
  vsa_dbits s;
  if (k >= -1022 && k <= 1023) {
    s.u = (uint64_t)(k + 1023) << 52;
    return r * s.d;
  }
  if (k > 1023)
    return r * vsa_inf(0);
  if (k < -1074)
    return vsa_zero(0);
  /* subnormal result: multiply by 2^-1022, then by 2^(k+1022) */
  s.u = (uint64_t)(-1022 + 1023) << 52;
  r = r * s.d;
  s.u = (uint64_t)(k + 1022 + 1023) << 52;
  return r * s.d;
}

VSA_INLINE double vsa_exp_core(double x) {
  const double invln2 = 1.4426950408889634074;
  const double ln2hi = 6.93147180369123816490e-01;
  const double ln2lo = 1.90821492927058770002e-10;
  double kd, r, p;
  int k;
  if (x != x)
    return x;
  if (x > 709.78271289338397) {
    errno = ERANGE;
    return vsa_inf(0);
  }
  if (x < -745.1332191019411) {
    errno = ERANGE;
    return vsa_zero(0);
  }
  kd = x * invln2;
  if (kd >= 0.0)
    k = (int)(kd + 0.5);
  else
    k = (int)(kd - 0.5);
  kd = (double)k;
  r = x - kd * ln2hi;
  r = r - kd * ln2lo;
  p = 1.0 / 479001600.0;
  p = p * r + 1.0 / 39916800.0;
  p = p * r + 1.0 / 3628800.0;
  p = p * r + 1.0 / 362880.0;
  p = p * r + 1.0 / 40320.0;
  p = p * r + 1.0 / 5040.0;
  p = p * r + 1.0 / 720.0;
  p = p * r + 1.0 / 120.0;
  p = p * r + 1.0 / 24.0;
  p = p * r + 1.0 / 6.0;
  p = p * r + 0.5;
  p = p * r + 1.0;
  p = p * r + 1.0;
  return vsa_scale2(p, k);
}

double exp(double x) { return vsa_exp_core(x); }
float expf(float x) { return (float)vsa_exp_core((double)x); }

/* ---------------- log ---------------- */

VSA_INLINE double vsa_log_core(double x) {
  const double ln2hi = 6.93147180369123816490e-01;
  const double ln2lo = 1.90821492927058770002e-10;
  static const double invodd[12] = {
      1.0, 1.0 / 3.0, 1.0 / 5.0, 1.0 / 7.0, 1.0 / 9.0, 1.0 / 11.0,
      1.0 / 13.0, 1.0 / 15.0, 1.0 / 17.0, 1.0 / 19.0, 1.0 / 21.0,
      1.0 / 23.0};
  vsa_dbits v, mv;
  int expf, sign, e, i;
  double m, f, z, z2, sum, r;
  uint64_t frac;
  v.d = x;
  sign = (int)(v.u >> 63);
  expf = (int)((v.u >> 52) & 0x7ff);
  if (expf == 0x7ff) {
    if ((v.u << 12) != 0)
      return x + x;
    if (sign) {
      errno = EDOM;
      return vsa_nan();
    }
    return x;
  }
  if (sign) {
    errno = EDOM;
    return vsa_nan();
  }
  if ((v.u & 0x7fffffffffffffffULL) == 0) {
    errno = ERANGE;
    return vsa_inf(1);
  }
  e = 0;
  if (expf == 0) {
    x = x * 18014398509481984.0; /* 2^54 */
    v.d = x;
    e = -54;
  }
  expf = (int)((v.u >> 52) & 0x7ff);
  e += expf - 1023;
  frac = v.u & ((1ULL << 52) - 1);
  mv.u = (0x3ffULL << 52) | frac;
  m = mv.d;
  if (m > 1.4142135623730951) {
    m = m * 0.5;
    e++;
  }
  f = m - 1.0;
  z = f / (2.0 + f);
  z2 = z * z;
  sum = invodd[11];
  for (i = 10; i >= 0; i--)
    sum = sum * z2 + invodd[i];
  r = 2.0 * z * sum;
  r = r + (double)e * ln2hi;
  r = r + (double)e * ln2lo;
  return r;
}

double log(double x) { return vsa_log_core(x); }
float logf(float x) { return (float)vsa_log_core((double)x); }

/* ---------------- pow ---------------- */

VSA_INLINE double vsa_pow_int(double x, long long n) {
  double r = 1.0;
  int neg = n < 0;
  unsigned long long e;
  if (neg)
    e = (unsigned long long)(-n);
  else
    e = (unsigned long long)n;
  while (e) {
    if (e & 1ULL)
      r = r * x;
    e >>= 1;
    if (e)
      x = x * x;
  }
  if (neg)
    r = 1.0 / r;
  return r;
}

double pow(double x, double y) {
  int y_neg, y_odd, y_int;
  long long iy = 0;
  if (y == 0.0)
    return 1.0;
  if (x == 1.0)
    return 1.0;
  if (x != x || y != y)
    return vsa_nan();
  if (y == 1.0)
    return x;
  y_int = 0;
  y_odd = 0;
  y_neg = y < 0.0 ? 1 : 0;
  {
    double ay = y_neg ? -y : y;
    if (ay < 9.0e18) {
      double fy = vsa_floor_core(ay);
      if (fy == ay) {
        iy = (long long)ay;
        if (y_neg)
          iy = -iy;
        y_int = 1;
        y_odd = (int)(iy & 1);
      }
    }
  }
  if (y_int && iy >= -4096 && iy <= 4096) {
    int xn = signbit(x) ? 1 : 0;
    double ax = xn ? -x : x;
    double r = vsa_pow_int(ax, iy);
    if (xn && y_odd)
      r = -r;
    return r;
  }
  if (y == INFINITY || y == -INFINITY) {
    double ax = x < 0.0 ? -x : x;
    if (ax == 1.0)
      return 1.0;
    if ((ax > 1.0) == (y > 0.0))
      return vsa_inf(0);
    return vsa_zero(0);
  }
  if (isinf(x)) {
    int xneg = x < 0.0;
    if (xneg && y_int && y_odd)
      return y > 0.0 ? vsa_inf(1) : vsa_zero(1);
    return y > 0.0 ? vsa_inf(0) : vsa_zero(0);
  }
  if (x < 0.0) {
    double r;
    if (!y_int) {
      errno = EDOM;
      return vsa_nan();
    }
    r = vsa_exp_core(y * vsa_log_core(-x));
    return y_odd ? -r : r;
  }
  if (x == 0.0) {
    int xn = signbit(x) ? 1 : 0;
    if (y_neg) {
      errno = ERANGE;
      return (xn && y_odd) ? vsa_inf(1) : vsa_inf(0);
    }
    return (xn && y_odd) ? vsa_zero(1) : vsa_zero(0);
  }
  {
    double r = vsa_exp_core(y * vsa_log_core(x));
    return r;
  }
}

float powf(float x, float y) { return (float)pow((double)x, (double)y); }

/* ---------------- sin / cos / tan ---------------- */

VSA_INLINE double vsa_sin_cos(double x, int want_cos) {
  vsa_dbits v;
  int expf;
  double ax, r, r2, s, c, kd;
  long long k;
  int q;
  v.d = x;
  expf = (int)((v.u >> 52) & 0x7ff);
  if (expf == 0x7ff) {
    errno = EDOM;
    return vsa_nan();
  }
  if ((v.u & 0x7fffffffffffffffULL) == 0)
    return want_cos ? 1.0 : x;
  ax = x < 0.0 ? -x : x;
  if (ax > 1.0e6)
    x = fmod(x, 6.283185307179586476925286766559);
  kd = x * 0.63661977236758134308;
  if (kd >= 0.0)
    kd = kd + 0.5;
  else
    kd = kd - 0.5;
  k = (long long)kd;
  kd = (double)k;
  r = x - kd * 1.57079632673412561417e+00;
  r = r - kd * 6.07710050650619224932e-11;
  r = r - kd * 2.02226624879595063154e-21;
  r2 = r * r;
  s = r * (1.0 + r2 * (-1.0 / 6.0 + r2 * (1.0 / 120.0 + r2 * (-1.0 / 5040.0 +
      r2 * (1.0 / 362880.0 + r2 * (-1.0 / 39916800.0 +
      r2 * (1.0 / 6227020800.0 + r2 * (-1.0 / 1307674368000.0 +
      r2 * (1.0 / 355687428096000.0)))))))));
  c = 1.0 + r2 * (-0.5 + r2 * (1.0 / 24.0 + r2 * (-1.0 / 720.0 +
      r2 * (1.0 / 40320.0 + r2 * (-1.0 / 3628800.0 +
      r2 * (1.0 / 479001600.0 + r2 * (-1.0 / 87178291200.0 +
      r2 * (1.0 / 20922789888000.0))))))));
  q = (int)(k & 3);
  if (q < 0)
    q += 4;
  if (want_cos) {
    switch (q) {
    case 0: return c;
    case 1: return -s;
    case 2: return -c;
    default: return s;
    }
  } else {
    switch (q) {
    case 0: return s;
    case 1: return c;
    case 2: return -s;
    default: return -c;
    }
  }
}

double sin(double x) { return vsa_sin_cos(x, 0); }
double cos(double x) { return vsa_sin_cos(x, 1); }
double tan(double x) {
  return vsa_sin_cos(x, 0) / vsa_sin_cos(x, 1);
}

float sinf(float x) { return (float)vsa_sin_cos((double)x, 0); }
float cosf(float x) { return (float)vsa_sin_cos((double)x, 1); }
float tanf(float x) {
  return (float)(vsa_sin_cos((double)x, 0) / vsa_sin_cos((double)x, 1));
}
