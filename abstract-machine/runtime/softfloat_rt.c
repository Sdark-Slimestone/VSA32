/* VSA32 soft-float runtime + libgcc-compatible 64-bit integer helpers.
 *
 * Pure integer C (no float/double types) so it can be compiled by the VSA32
 * toolchain itself without any floating point support.
 *
 * Implements IEEE-754 binary32/binary64:
 *   - add/sub/mul/div/fmod with round-to-nearest-even, NaN (quieted
 *     propagation), +/-Inf, signed zero and subnormals;
 *   - comparisons in the libgcc convention (__ltsf2/__lesf2 return +1 for
 *     unordered, __gtsf2/__gesf2 return -1 for unordered);
 *   - int<->float and f32<->f64 conversions;
 *   - 64-bit integer helpers LLVM emits on this 32-bit target:
 *     __ashldi3/__ashrdi3/__lshrdi3/__muldi3/__udivdi3/__umoddi3/__divdi3/
 *     __moddi3 (i64 multiply is expanded inline by LLVM, the rest are called).
 *
 * Internal significands use K=8 extra rounding bits (leading bit at
 * mant+7), jam-shifting discarded bits into bit 0, which keeps the rounding
 * decision exact (same technique as Berkeley SoftFloat's shiftRightJam).
 *
 * Build: bash runtime/build_softfloat.sh  (produces runtime/softfloat_rt.s)
 */
typedef unsigned int u32;
typedef int s32;
typedef unsigned long long u64;
typedef long long s64;

/* ------------------------------------------------------------------ */
/* small bit helpers (32-bit only implementations, no recursive libcalls) */
/* ------------------------------------------------------------------ */

static u32 c_clz32(u32 x) {
  u32 n = 0;
  if (x == 0)
    return 32;
  while ((x & 0x80000000u) == 0) {
    x <<= 1;
    n++;
  }
  return n;
}

static int c_clz64(u64 x) {
  u32 hi = (u32)(x >> 32);
  if (hi != 0)
    return (int)c_clz32(hi);
  return 32 + (int)c_clz32((u32)x);
}

static u64 c_mask(unsigned n) {
  if (n == 0)
    return 0;
  if (n >= 64)
    return ~(u64)0;
  return ((u64)1 << n) - 1;
}

/* Inline 64-bit shifts (32-bit halves) so the soft-float internals do not pay
 * a __ashldi3/__lshrdi3 call on every variable shift. */
static u64 c_shl64(u64 a, int b) {
  u32 lo = (u32)a, hi = (u32)(a >> 32);
  if (b <= 0)
    return a;
  if (b >= 64)
    return 0;
  if (b >= 32) {
    hi = lo << (b - 32);
    lo = 0;
  } else {
    hi = (hi << b) | (lo >> (32 - b));
    lo = lo << b;
  }
  return ((u64)hi << 32) | (u64)lo;
}

static u64 c_shr64(u64 a, int b) {
  u32 lo = (u32)a, hi = (u32)(a >> 32);
  if (b <= 0)
    return a;
  if (b >= 64)
    return 0;
  if (b >= 32) {
    lo = hi >> (b - 32);
    hi = 0;
  } else {
    lo = (lo >> b) | (hi << (32 - b));
    hi = hi >> b;
  }
  return ((u64)hi << 32) | (u64)lo;
}

/* logical right shift with jam: discarded bits ORed into bit 0 */
static u64 c_shr_jam(u64 x, int sh) {
  if (sh <= 0)
    return x;
  if (sh >= 64)
    return (x != 0) ? (u64)1 : (u64)0;
  {
    u64 lo = x & c_mask((unsigned)sh);
    return c_shr64(x, sh) | ((lo != 0) ? (u64)1 : (u64)0);
  }
}

/* ------------------------------------------------------------------ */
/* 64-bit integer helpers (libgcc ABI)                                 */
/* ------------------------------------------------------------------ */

u64 __ashldi3(u64 a, int b) {
  u32 lo = (u32)a;
  u32 hi = (u32)(a >> 32);
  if (b <= 0)
    return a;
  if (b >= 64)
    return 0;
  if (b >= 32) {
    hi = lo << (b - 32);
    lo = 0;
  } else {
    hi = (hi << b) | (lo >> (32 - b));
    lo = lo << b;
  }
  return ((u64)hi << 32) | (u64)lo;
}

u64 __lshrdi3(u64 a, int b) {
  u32 lo = (u32)a;
  u32 hi = (u32)(a >> 32);
  if (b <= 0)
    return a;
  if (b >= 64)
    return 0;
  if (b >= 32) {
    lo = hi >> (b - 32);
    hi = 0;
  } else {
    lo = (lo >> b) | (hi << (32 - b));
    hi = hi >> b;
  }
  return ((u64)hi << 32) | (u64)lo;
}

u64 __ashrdi3(u64 a, int b) {
  u32 lo = (u32)a;
  u32 hi = (u32)(a >> 32);
  if (b <= 0)
    return a;
  if (b >= 64)
    return (hi & 0x80000000u) ? ~(u64)0 : (u64)0;
  if (b >= 32) {
    lo = (u32)((s32)hi >> (b - 32));
    hi = (hi & 0x80000000u) ? 0xffffffffu : 0u;
  } else {
    lo = (lo >> b) | (hi << (32 - b));
    hi = (u32)((s32)hi >> b);
  }
  return ((u64)hi << 32) | (u64)lo;
}

/* 128-bit product of two 64-bit values (for f64 multiply). */
static void c_mul64wide(u64 a, u64 b, u64 *hi, u64 *lo) {
  u32 al = (u32)a, ah = (u32)(a >> 32);
  u32 bl = (u32)b, bh = (u32)(b >> 32);
  u64 ll = (u64)al * (u64)bl;
  u64 lh = (u64)al * (u64)bh;
  u64 hl = (u64)ah * (u64)bl;
  u64 hh = (u64)ah * (u64)bh;
  u64 mid = (ll >> 32) + (u64)(u32)lh + (u64)(u32)hl;
  *lo = (ll & (u64)0xffffffffu) | ((mid & (u64)0xffffffffu) << 32);
  *hi = hh + (lh >> 32) + (hl >> 32) + (mid >> 32);
}

u64 __muldi3(u64 a, u64 b) {
  u64 hi, lo;
  c_mul64wide(a, b, &hi, &lo);
  return lo;
}

/* unsigned 64/64 -> quotient, optional remainder */
u64 __udivmoddi4(u64 a, u64 b, u64 *rem) {
  u64 q = 0;
  if (b == 0) {
    if (rem)
      *rem = a;
    return ~(u64)0;
  }
  if (b > a) {
    if (rem)
      *rem = a;
    return 0;
  }
  {
    int shift = c_clz64(b) - c_clz64(a);
    u64 d = c_shl64(b, shift);
    int i;
    for (i = shift; i >= 0; --i) {
      q <<= 1;
      if (a >= d) {
        a -= d;
        q |= 1;
      }
      d >>= 1;
    }
  }
  if (rem)
    *rem = a;
  return q;
}

u64 __udivdi3(u64 a, u64 b) { return __udivmoddi4(a, b, 0); }

u64 __umoddi3(u64 a, u64 b) {
  u64 r = 0;
  __udivmoddi4(a, b, &r);
  return r;
}

s64 __divdi3(s64 a, s64 b) {
  int neg = 0;
  u64 ua, ub, q;
  if (a < 0) {
    ua = (u64)0 - (u64)a;
    neg ^= 1;
  } else {
    ua = (u64)a;
  }
  if (b < 0) {
    ub = (u64)0 - (u64)b;
    neg ^= 1;
  } else {
    ub = (u64)b;
  }
  q = __udivmoddi4(ua, ub, 0);
  return neg ? (s64)((u64)0 - q) : (s64)q;
}

s64 __moddi3(s64 a, s64 b) {
  int neg = 0;
  u64 ua, ub, r = 0;
  if (a < 0) {
    ua = (u64)0 - (u64)a;
    neg = 1;
  } else {
    ua = (u64)a;
  }
  if (b < 0)
    ub = (u64)0 - (u64)b;
  else
    ub = (u64)b;
  __udivmoddi4(ua, ub, &r);
  return neg ? (s64)((u64)0 - r) : (s64)r;
}

/* ------------------------------------------------------------------ */
/* IEEE-754 binary32 / binary64 soft-float                             */
/* ------------------------------------------------------------------ */

#define K_EXTRA 8 /* extra rounding bits kept in significands */

typedef struct {
  unsigned frac;   /* fraction bits (23 / 52) */
  unsigned expbits;/* exponent field bits (8 / 11) */
  int bias;        /* 127 / 1023 */
  unsigned maxexp; /* 255 / 2047 */
  unsigned mant;   /* frac + 1 (24 / 53) */
} Fmt;

static const Fmt FMT32 = {23, 8, 127, 255, 24};
static const Fmt FMT64 = {52, 11, 1023, 2047, 53};

/* class: 0 zero, 1 finite (normalized sig/exp, exp may be <= 0 for subnormals),
 *        2 inf, 3 nan */
typedef struct {
  u32 sign;
  u32 cls;
  int exp;
  u64 sig;
} FP;

static void fp_unpack(u64 bits, const Fmt *f, FP *r) {
  u64 fracMask = c_mask(f->frac);
  u32 expMask = (1u << f->expbits) - 1u;
  u32 e = (u32)((bits >> f->frac) & (u64)expMask);
  u64 frac = bits & fracMask;
  r->sign = (u32)(bits >> (f->frac + f->expbits)) & 1u;
  if (e == expMask) {
    r->exp = 0;
    if (frac != 0) {
      r->cls = 3;
      r->sig = ((u64)1 << (f->mant - 1)) | frac;
    } else {
      r->cls = 2;
      r->sig = 0;
    }
    return;
  }
  if (e == 0) {
    if (frac == 0) {
      r->cls = 0;
      r->exp = 0;
      r->sig = 0;
      return;
    }
    r->cls = 1;
    {
      int top = 63 - c_clz64(frac);
      int sh = (int)(f->mant - 1) - top;
      r->sig = c_shl64(frac, sh);
      r->exp = 1 - sh;
    }
    return;
  }
  r->cls = 1;
  r->exp = (int)e;
  r->sig = ((u64)1 << (f->mant - 1)) | frac;
}

static u64 fp_zero(u32 sign, const Fmt *f) {
  return (u64)sign << (f->frac + f->expbits);
}

static u64 fp_inf(u32 sign, const Fmt *f) {
  return ((u64)sign << (f->frac + f->expbits)) |
         ((u64)f->maxexp << f->frac);
}

static u64 fp_nan(const Fmt *f) {
  return ((u64)f->maxexp << f->frac) | ((u64)1 << (f->frac - 1));
}

static u64 fp_quiet(u64 bits, const Fmt *f) {
  return bits | ((u64)1 << (f->frac - 1));
}

/* sig: leading bit at (mant + K_EXTRA - 1), K_EXTRA low bits are round bits
 * (sticky in bit 0). exp may be <= 0 for subnormal results. */
static u64 fp_pack(u32 sign, int exp, u64 sig, const Fmt *f) {
  if (exp <= 0) {
    sig = c_shr_jam(sig, 1 - exp);
    exp = 0;
  }
  {
    u64 base = sig >> K_EXTRA;
    u32 rb = (u32)(sig & ((1u << K_EXTRA) - 1u));
    if (rb > (1u << (K_EXTRA - 1)) ||
        (rb == (1u << (K_EXTRA - 1)) && (base & 1)))
      base++;
    if (exp == 0) {
      if (base >= ((u64)1 << f->frac)) {
        exp = 1;
        base = 0;
      }
    } else {
      if (base >= ((u64)1 << f->mant)) {
        base >>= 1;
        exp++;
      }
    }
    if (exp >= (int)f->maxexp)
      return fp_inf(sign, f);
    return ((u64)sign << (f->frac + f->expbits)) |
           ((u64)(u32)exp << f->frac) | (base & c_mask(f->frac));
  }
}

static u64 fp_add_bits(u64 abits, u64 bbits, const Fmt *f) {
  FP a, b;
  FP *big, *small;
  int d, exp;
  u64 sbig, ssmall, sig;
  fp_unpack(abits, f, &a);
  fp_unpack(bbits, f, &b);
  if (a.cls == 3)
    return fp_quiet(abits, f);
  if (b.cls == 3)
    return fp_quiet(bbits, f);
  if (a.cls == 2 || b.cls == 2) {
    if (a.cls == 2 && b.cls == 2 && a.sign != b.sign)
      return fp_nan(f);
    return fp_inf((a.cls == 2) ? a.sign : b.sign, f);
  }
  if (a.cls == 0 && b.cls == 0)
    return fp_zero((a.sign == b.sign) ? a.sign : 0u, f);
  if (a.cls == 0)
    return bbits;
  if (b.cls == 0)
    return abits;

  if (a.exp < b.exp || (a.exp == b.exp && a.sig < b.sig)) {
    big = &b;
    small = &a;
  } else {
    big = &a;
    small = &b;
  }
  d = big->exp - small->exp;
  sbig = c_shl64(big->sig, K_EXTRA);
  if (d == 0)
    ssmall = c_shl64(small->sig, K_EXTRA);
  else
    ssmall = c_shr_jam(c_shl64(small->sig, K_EXTRA), d);
  exp = big->exp;
  if (big->sign == small->sign) {
    sig = sbig + ssmall;
    if (sig >= ((u64)1 << (f->mant + K_EXTRA))) {
      sig = (sig >> 1) | (sig & 1);
      exp++;
    }
  } else {
    sig = sbig - ssmall;
    if (sig == 0)
      return fp_zero(0, f);
    {
      int h = 63 - c_clz64(sig);
      int sh = (int)(f->mant + K_EXTRA - 1) - h;
      if (sh > 0) {
        sig = c_shl64(sig, sh);
        exp -= sh;
      }
    }
  }
  return fp_pack(big->sign, exp, sig, f);
}

static u64 fp_sub_bits(u64 abits, u64 bbits, const Fmt *f) {
  u64 signmask = (u64)1 << (f->frac + f->expbits);
  return fp_add_bits(abits, bbits ^ signmask, f);
}

static u64 fp_mul_bits(u64 abits, u64 bbits, const Fmt *f) {
  FP a, b;
  u32 sign;
  int exp, top, sh;
  u64 hi, lo, sig;
  fp_unpack(abits, f, &a);
  fp_unpack(bbits, f, &b);
  if (a.cls == 3)
    return fp_quiet(abits, f);
  if (b.cls == 3)
    return fp_quiet(bbits, f);
  sign = a.sign ^ b.sign;
  if (a.cls == 2 || b.cls == 2) {
    if (a.cls == 0 || b.cls == 0)
      return fp_nan(f);
    return fp_inf(sign, f);
  }
  if (a.cls == 0 || b.cls == 0)
    return fp_zero(sign, f);

  c_mul64wide(a.sig, b.sig, &hi, &lo);
  if (hi != 0)
    top = 64 + (63 - c_clz64(hi));
  else
    top = 63 - c_clz64(lo);
  exp = a.exp + b.exp - f->bias - 2 * ((int)f->mant - 1) + top;
  sh = top - ((int)f->mant + K_EXTRA - 1);
  if (sh <= 0) {
    /* should not happen for normalized inputs, but keep it safe */
    if (sh == 0)
      sig = lo;
    else
      sig = c_shl64(lo, -sh);
  } else {
    if (sh < 64)
      sig = c_shr64(lo, sh) | c_shl64(hi, 64 - sh);
    else
      sig = c_shr64(hi, sh - 64);
    if ((lo & c_mask((unsigned)sh)) != 0)
      sig |= 1;
  }
  return fp_pack(sign, exp, sig, f);
}

static u64 fp_div_bits(u64 abits, u64 bbits, const Fmt *f) {
  FP a, b;
  u32 sign;
  int exp;
  u64 rem, q;
  int i, nbits;
  fp_unpack(abits, f, &a);
  fp_unpack(bbits, f, &b);
  if (a.cls == 3)
    return fp_quiet(abits, f);
  if (b.cls == 3)
    return fp_quiet(bbits, f);
  sign = a.sign ^ b.sign;
  if (a.cls == 2) {
    if (b.cls == 2)
      return fp_nan(f);
    return fp_inf(sign, f);
  }
  if (b.cls == 2)
    return fp_zero(sign, f);
  if (b.cls == 0) {
    if (a.cls == 0)
      return fp_nan(f);
    return fp_inf(sign, f);
  }
  if (a.cls == 0)
    return fp_zero(sign, f);

  exp = a.exp - b.exp + f->bias;
  rem = a.sig;
  if (rem < b.sig) {
    rem = c_shl64(rem, 1);
    exp--;
  }
  q = 0;
  nbits = (int)f->mant + K_EXTRA;
  for (i = 0; i < nbits; i++) {
    q <<= 1;
    if (rem >= b.sig) {
      rem -= b.sig;
      q |= 1;
    }
    rem = c_shl64(rem, 1);
  }
  if (rem != 0)
    q |= 1;
  return fp_pack(sign, exp, q, f);
}

static u64 fp_mod_bits(u64 xbits, u64 ybits, const Fmt *f) {
  FP x, y;
  int ex, ey, d, h, sh, e;
  u64 r;
  fp_unpack(xbits, f, &x);
  fp_unpack(ybits, f, &y);
  if (x.cls == 3)
    return fp_quiet(xbits, f);
  if (y.cls == 3)
    return fp_quiet(ybits, f);
  if (x.cls == 2 || y.cls == 0)
    return fp_nan(f);
  if (x.cls == 0)
    return xbits;
  if (y.cls == 2)
    return xbits;
  ex = x.exp;
  ey = y.exp;
  if (ex < ey || (ex == ey && x.sig < y.sig))
    return xbits;
  r = x.sig;
  if (r >= y.sig)
    r -= y.sig;
  d = ex - ey;
  for (h = 0; h < d; h++) {
    r = c_shl64(r, 1);
    if (r >= y.sig)
      r -= y.sig;
  }
  if (r == 0)
    return fp_zero(x.sign, f);
  {
    int hb = 63 - c_clz64(r);
    sh = (int)(f->mant - 1) - hb;
    e = ey;
    if (sh > 0) {
      r = c_shl64(r, sh);
      e -= sh;
    }
  }
  return fp_pack(x.sign, e, c_shl64(r, K_EXTRA), f);
}

/* comparison: returns -1/0/1 for ordered values (+0 == -0); *unord set on NaN */
static int fp_cmp_bits(u64 abits, u64 bbits, const Fmt *f, int *unord) {
  FP a, b;
  int mag;
  fp_unpack(abits, f, &a);
  fp_unpack(bbits, f, &b);
  *unord = 0;
  if (a.cls == 3 || b.cls == 3) {
    *unord = 1;
    return 0;
  }
  if (a.cls == 0 && b.cls == 0)
    return 0;
  if (a.sign != b.sign)
    return a.sign ? -1 : 1;
  if (a.cls != b.cls) {
    if (a.cls == 2)
      mag = 1;
    else if (b.cls == 2)
      mag = -1;
    else
      mag = (a.cls == 0) ? -1 : 1;
  } else if (a.exp != b.exp) {
    mag = (a.exp > b.exp) ? 1 : -1;
  } else {
    mag = (a.sig > b.sig) ? 1 : ((a.sig < b.sig) ? -1 : 0);
  }
  return a.sign ? -mag : mag;
}

/* ---------------- comparison libcalls (libgcc convention) ---------------- */

static int cmp_eq(u64 a, u64 b, const Fmt *f) {
  int u;
  int c = fp_cmp_bits(a, b, f, &u);
  return (u || c != 0) ? 1 : 0;
}
static int cmp_lt(u64 a, u64 b, const Fmt *f) {
  int u;
  int c = fp_cmp_bits(a, b, f, &u);
  return u ? 1 : c;
}
static int cmp_gt(u64 a, u64 b, const Fmt *f) {
  int u;
  int c = fp_cmp_bits(a, b, f, &u);
  return u ? -1 : c;
}
static int cmp_unord(u64 a, u64 b, const Fmt *f) {
  int u;
  fp_cmp_bits(a, b, f, &u);
  return u;
}

int __eqsf2(u32 a, u32 b) { return cmp_eq(a, b, &FMT32); }
int __nesf2(u32 a, u32 b) { return cmp_eq(a, b, &FMT32); }
int __ltsf2(u32 a, u32 b) { return cmp_lt(a, b, &FMT32); }
int __lesf2(u32 a, u32 b) { return cmp_lt(a, b, &FMT32); }
int __gtsf2(u32 a, u32 b) { return cmp_gt(a, b, &FMT32); }
int __gesf2(u32 a, u32 b) { return cmp_gt(a, b, &FMT32); }
int __unordsf2(u32 a, u32 b) { return cmp_unord(a, b, &FMT32); }

int __eqdf2(u64 a, u64 b) { return cmp_eq(a, b, &FMT64); }
int __nedf2(u64 a, u64 b) { return cmp_eq(a, b, &FMT64); }
int __ltdf2(u64 a, u64 b) { return cmp_lt(a, b, &FMT64); }
int __ledf2(u64 a, u64 b) { return cmp_lt(a, b, &FMT64); }
int __gtdf2(u64 a, u64 b) { return cmp_gt(a, b, &FMT64); }
int __gedf2(u64 a, u64 b) { return cmp_gt(a, b, &FMT64); }
int __unorddf2(u64 a, u64 b) { return cmp_unord(a, b, &FMT64); }

/* ---------------- arithmetic libcalls ---------------- */

u32 __addsf3(u32 a, u32 b) { return (u32)fp_add_bits(a, b, &FMT32); }
u32 __subsf3(u32 a, u32 b) { return (u32)fp_sub_bits(a, b, &FMT32); }
u32 __mulsf3(u32 a, u32 b) { return (u32)fp_mul_bits(a, b, &FMT32); }
u32 __divsf3(u32 a, u32 b) { return (u32)fp_div_bits(a, b, &FMT32); }

u64 __adddf3(u64 a, u64 b) { return fp_add_bits(a, b, &FMT64); }
u64 __subdf3(u64 a, u64 b) { return fp_sub_bits(a, b, &FMT64); }
u64 __muldf3(u64 a, u64 b) { return fp_mul_bits(a, b, &FMT64); }
u64 __divdf3(u64 a, u64 b) { return fp_div_bits(a, b, &FMT64); }

/* fmod is LLVM's FREM libcall name for f32/f64 (fmodf/fmod). */
u32 fmodf(u32 a, u32 b) { return (u32)fp_mod_bits(a, b, &FMT32); }
u64 fmod(u64 a, u64 b) { return fp_mod_bits(a, b, &FMT64); }

/* ---------------- conversions ---------------- */

static u64 fp_from_u64(u64 v, const Fmt *f) {
  int h, target, exp;
  u64 sig;
  if (v == 0)
    return fp_zero(0, f);
  h = 63 - c_clz64(v);
  exp = f->bias + h;
  target = (int)f->mant + K_EXTRA - 1;
  if (h <= target) {
    sig = c_shl64(v, target - h);
  } else {
    int sh = h - target;
    sig = c_shr64(v, sh);
    if ((v & c_mask((unsigned)sh)) != 0)
      sig |= 1;
  }
  return fp_pack(0, exp, sig, f);
}

static u64 fp_from_s64(s64 a, const Fmt *f) {
  u64 v;
  u32 neg = 0;
  if (a < 0) {
    neg = 1;
    v = (u64)0 - (u64)a;
  } else {
    v = (u64)a;
  }
  if (v == 0)
    return fp_zero(0, f);
  return fp_from_u64(v, f) | ((u64)neg << (f->frac + f->expbits));
}

/* truncate toward zero; saturation on overflow/NaN->0; width = 32 or 64 */
static u64 fp_to_int(u64 bits, const Fmt *f, int is_signed, int width) {
  FP a;
  int neg, e2, ovf;
  u64 mag, limit, maxpos, maxneg;
  fp_unpack(bits, f, &a);
  if (a.cls == 3 || a.cls == 0)
    return 0;
  neg = a.sign != 0;
  if (!is_signed && neg)
    return 0;
  ovf = 0;
  mag = 0;
  if (a.cls == 2) {
    ovf = 1;
  } else {
    e2 = a.exp - f->bias - ((int)f->mant - 1);
    if (e2 >= 0) {
      if (e2 >= 64 || (int)f->mant + e2 > 64) {
        ovf = 1;
      } else {
        mag = c_shl64(a.sig, e2);
      }
    } else {
      int sh = -e2;
      if (sh >= 64)
        mag = 0;
      else
        mag = c_shr64(a.sig, sh);
    }
  }
  if (width == 32) {
    if (is_signed) {
      maxpos = 0x7fffffffULL;
      maxneg = 0x80000000ULL;
    } else {
      maxpos = 0xffffffffULL;
      maxneg = 0;
    }
  } else {
    if (is_signed) {
      maxpos = 0x7fffffffffffffffULL;
      maxneg = 0x8000000000000000ULL;
    } else {
      maxpos = 0xffffffffffffffffULL;
      maxneg = 0;
    }
  }
  limit = neg ? maxneg : maxpos;
  if (ovf || mag > limit) {
    if (neg)
      return (width == 32) ? (u64)0x80000000ULL : maxneg;
    return maxpos;
  }
  if (neg) {
    u64 v = (u64)0 - mag;
    if (width == 32)
      return (u64)(u32)v;
    return v;
  }
  return mag;
}

u64 __extendsfdf2(u32 a) {
  FP x;
  u64 sig;
  fp_unpack(a, &FMT32, &x);
  if (x.cls == 3) {
    u64 frac = ((u64)1 << 51) | ((u64)(a & 0x7fffffu) << 29);
    return ((u64)x.sign << 63) | ((u64)0x7ff << 52) | frac;
  }
  if (x.cls == 2)
    return ((u64)x.sign << 63) | ((u64)0x7ff << 52);
  if (x.cls == 0)
    return (u64)x.sign << 63;
  /* f32 subnormal is always normal in f64; exponent shift: e64 = e32 + 896 */
  sig = c_shl64(x.sig, K_EXTRA + 52 - 23);
  return fp_pack(x.sign, x.exp + 896, sig, &FMT64);
}

u32 __truncdfsf2(u64 a) {
  FP x;
  u64 sig;
  int exp;
  fp_unpack(a, &FMT64, &x);
  if (x.cls == 3) {
    u64 frac = (u64)((a >> 29) & 0x7fffffu) | (u64)1 << 22;
    return (u32)(((u64)x.sign << 31) | ((u64)0xff << 23) | frac);
  }
  if (x.cls == 2)
    return (u32)(((u64)x.sign << 31) | ((u64)0xff << 23));
  if (x.cls == 0)
    return (u32)((u64)x.sign << 31);
  exp = x.exp - 896;
  sig = (x.sig >> (52 - (K_EXTRA + 23))) |
        (((x.sig & c_mask(52 - (K_EXTRA + 23))) != 0) ? (u64)1 : (u64)0);
  return (u32)fp_pack(x.sign, exp, sig, &FMT32);
}

u32 __floatsisf(s32 a) { return (u32)fp_from_s64((s64)a, &FMT32); }
u32 __floatunsisf(u32 a) { return (u32)fp_from_u64((u64)a, &FMT32); }
u64 __floatsidf(s32 a) { return fp_from_s64((s64)a, &FMT64); }
u64 __floatunsidf(u32 a) { return fp_from_u64((u64)a, &FMT64); }
u32 __floatdisf(s64 a) { return (u32)fp_from_s64(a, &FMT32); }
u32 __floatundisf(u64 a) { return (u32)fp_from_u64(a, &FMT32); }
u64 __floatdidf(s64 a) { return fp_from_s64(a, &FMT64); }
u64 __floatundidf(u64 a) { return fp_from_u64(a, &FMT64); }

s32 __fixsfsi(u32 a) { return (s32)(u32)fp_to_int(a, &FMT32, 1, 32); }
u32 __fixunssfsi(u32 a) { return (u32)fp_to_int(a, &FMT32, 0, 32); }
s32 __fixdfsi(u64 a) { return (s32)(u32)fp_to_int(a, &FMT64, 1, 32); }
u32 __fixunsdfsi(u64 a) { return (u32)fp_to_int(a, &FMT64, 0, 32); }
s64 __fixsfdi(u32 a) { return (s64)fp_to_int(a, &FMT32, 1, 64); }
u64 __fixunssfdi(u32 a) { return fp_to_int(a, &FMT32, 0, 64); }
s64 __fixdfdi(u64 a) { return (s64)fp_to_int(a, &FMT64, 1, 64); }
u64 __fixunsdfdi(u64 a) { return fp_to_int(a, &FMT64, 0, 64); }
