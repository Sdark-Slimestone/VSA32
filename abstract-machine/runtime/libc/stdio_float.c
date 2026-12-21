/* VSA32 libc: printf float formatting module (%f/%e/%g/%a).
 * Linked only when the program formats floating-point values. */
#include "printf_common.h"

/* ---------------- decimal expansion of a binary64 ---------------- */

#define VSA_BN_BASE 1000000u
#define VSA_BN_MAX 136

typedef struct {
  char digits[832]; /* significant decimal digits, MSB first */
  int ndig;
  int pt; /* value = 0.digits... * 10^pt */
} vsa_dec_t;

static void vsa_bn_mul(uint32_t *a, int *n, uint32_t mul) {
  uint32_t carry = 0;
  int i;
  for (i = 0; i < *n; i++) {
    uint32_t t = a[i] * mul + carry;
    a[i] = t % VSA_BN_BASE;
    carry = t / VSA_BN_BASE;
  }
  while (carry) {
    a[(*n)++] = carry % VSA_BN_BASE;
    carry /= VSA_BN_BASE;
  }
}

static void vsa_dec_from_bits(uint64_t u, vsa_dec_t *d) {
  uint32_t limbs[VSA_BN_MAX];
  int n;
  int exp = (int)((u >> 52) & 0x7ff);
  uint64_t frac = u & ((1ULL << 52) - 1);
  uint64_t m;
  int e, k, i, pos;

  if (exp == 0 && frac == 0) {
    d->digits[0] = '0';
    d->ndig = 1;
    d->pt = 1;
    return;
  }
  if (exp == 0) {
    m = frac;
    e = -1074;
  } else {
    m = frac | (1ULL << 52);
    e = exp - 1023 - 52;
  }
  n = vsa_u64_to_bn_limbs(limbs, m);
  if (e >= 0) {
    int sh = e;
    while (sh >= 12) {
      vsa_bn_mul(limbs, &n, 4096u);
      sh -= 12;
    }
    if (sh > 0)
      vsa_bn_mul(limbs, &n, 1u << sh);
    k = 0;
  } else {
    int q, r;
    k = -e;
    q = k / 4;
    r = k % 4;
    for (i = 0; i < q; i++)
      vsa_bn_mul(limbs, &n, 625u);
    if (r == 1)
      vsa_bn_mul(limbs, &n, 5u);
    else if (r == 2)
      vsa_bn_mul(limbs, &n, 25u);
    else if (r == 3)
      vsa_bn_mul(limbs, &n, 125u);
  }
  pos = 0;
  for (i = n - 1; i >= 0; i--) {
    uint32_t v = limbs[i];
    if (i == n - 1) {
      char tmp[8];
      int t = 0;
      if (v == 0)
        tmp[t++] = '0';
      while (v) {
        tmp[t++] = (char)('0' + (v % 10u));
        v /= 10u;
      }
      while (t > 0)
        d->digits[pos++] = tmp[--t];
    } else {
      int j;
      for (j = 5; j >= 0; j--) {
        d->digits[pos + j] = (char)('0' + (v % 10u));
        v /= 10u;
      }
      pos += 6;
    }
  }
  d->ndig = pos;
  d->pt = pos - k;
}

static char vsa_dec_digit(const vsa_dec_t *d, int idx) {
  if (idx >= 0 && idx < d->ndig)
    return d->digits[idx];
  return '0';
}

/* Round the digit string to `keep` significant digits (half-to-even). */
static void vsa_dec_round(vsa_dec_t *d, int keep) {
  int nd = d->ndig;
  int up;
  if (keep >= nd)
    return;
  if (keep <= 0) {
    if (keep < 0) {
      up = 0;
    } else {
      char c = d->digits[0];
      if (c > '5') {
        up = 1;
      } else if (c < '5') {
        up = 0;
      } else {
        int j;
        up = 0;
        for (j = 1; j < nd; j++) {
          if (d->digits[j] != '0') {
            up = 1;
            break;
          }
        }
      }
    }
    if (up) {
      d->digits[0] = '1';
      d->ndig = 1;
      d->pt++;
    } else {
      d->digits[0] = '0';
      d->ndig = 1;
    }
    return;
  }
  {
    char c = d->digits[keep];
    if (c > '5') {
      up = 1;
    } else if (c < '5') {
      up = 0;
    } else {
      int j;
      up = 0;
      for (j = keep + 1; j < nd; j++) {
        if (d->digits[j] != '0') {
          up = 1;
          break;
        }
      }
      if (!up)
        up = ((d->digits[keep - 1] - '0') & 1);
    }
  }
  if (up) {
    int i = keep - 1;
    while (i >= 0 && d->digits[i] == '9') {
      d->digits[i] = '0';
      i--;
    }
    if (i >= 0) {
      d->digits[i]++;
      d->ndig = keep;
    } else {
      int j;
      d->digits[0] = '1';
      for (j = 1; j < keep; j++)
        d->digits[j] = '0';
      d->ndig = keep;
      d->pt++;
    }
  } else {
    d->ndig = keep;
  }
}

/* ---------------- floating point formatting ---------------- */

void vsa_emit_float(vsa_out_t *o, const vsa_fmt_t *f, uint64_t bits,
                           char conv) {
  int upper = (conv == 'F' || conv == 'E' || conv == 'G');
  int is_g = (conv == 'g' || conv == 'G');
  int is_e = (conv == 'e' || conv == 'E');
  int sign_bit = (int)(bits >> 63);
  int expf = (int)((bits >> 52) & 0x7ff);
  uint64_t frac = bits & ((1ULL << 52) - 1);
  char signch = 0;
  int prec = f->prec;
  vsa_dec_t dec;
  int mode; /* 0 = f, 1 = e, 2 = inf/nan */
  int dot = 0;
  int nafter = 0; /* e-style digits after the decimal point */
  int intdigits = 0;
  int X = 0;
  int expdigits = 2;
  long long body_len = 0;
  long long total, pad;
  int zero;

  if (sign_bit)
    signch = '-';
  else if (f->plus)
    signch = '+';
  else if (f->space)
    signch = ' ';

  if (expf == 0x7ff) {
    const char *s;
    int n = 3;
    int wpad;
    if (frac != 0)
      s = upper ? "NAN" : "nan";
    else
      s = upper ? "INF" : "inf";
    wpad = f->width > n ? f->width - n : 0;
    if (!f->left)
      vsa_out_rep(o, ' ', wpad);
    if (signch)
      vsa_out_ch(o, signch);
    vsa_out_strn(o, s, n);
    if (f->left)
      vsa_out_rep(o, ' ', wpad);
    return;
  }

  vsa_dec_from_bits(bits, &dec);

  if (is_e) {
    if (prec < 0)
      prec = 6;
    vsa_dec_round(&dec, prec + 1);
    mode = 1;
    X = dec.pt - 1;
    nafter = prec;
    dot = (prec > 0 || f->alt);
  } else if (is_g) {
    int P = prec < 0 ? 6 : (prec == 0 ? 1 : prec);
    vsa_dec_round(&dec, P);
    X = dec.pt - 1;
    if (X < -4 || X >= P) {
      mode = 1;
      if (f->alt) {
        nafter = P - 1;
        dot = 1;
      } else {
        int last = dec.ndig < P ? dec.ndig : P;
        while (last > 1 && vsa_dec_digit(&dec, last - 1) == '0')
          last--;
        nafter = last - 1;
        dot = (nafter > 0);
      }
    } else {
      int fp = P - 1 - X;
      mode = 0;
      if (f->alt) {
        dot = 1;
      } else {
        while (fp > 0 && vsa_dec_digit(&dec, dec.pt + fp - 1) == '0')
          fp--;
        dot = (fp > 0);
      }
      prec = fp;
    }
  } else {
    if (prec < 0)
      prec = 6;
    mode = 0;
    dot = (prec > 0 || f->alt);
    vsa_dec_round(&dec, dec.pt + prec);
  }

  if (mode == 1) {
    int ae = X < 0 ? -X : X;
    expdigits = 2;
    if (ae >= 100)
      expdigits = 3;
  }

  if (mode == 0) {
    intdigits = dec.pt > 0 ? dec.pt : 1;
    body_len = (long long)intdigits + (dot ? 1 + (long long)prec : 0);
  } else {
    body_len = 1 + (dot ? 1 + (long long)nafter : 0) + 2 + expdigits;
  }

  total = body_len + (signch ? 1 : 0);
  pad = f->width > total ? (long long)f->width - total : 0;
  zero = f->zero && !f->left;

  if (!f->left && !zero)
    vsa_out_rep(o, ' ', pad);
  if (signch)
    vsa_out_ch(o, signch);
  if (!f->left && zero)
    vsa_out_rep(o, '0', pad);

  if (mode == 0) {
    int i;
    if (dec.pt <= 0) {
      vsa_out_ch(o, '0');
    } else {
      for (i = 0; i < intdigits; i++)
        vsa_out_ch(o, vsa_dec_digit(&dec, i));
    }
    if (dot) {
      vsa_out_ch(o, '.');
      for (i = 0; i < prec; i++)
        vsa_out_ch(o, vsa_dec_digit(&dec, dec.pt + i));
    }
  } else {
    int i;
    char ebuf[8];
    int en = 0;
    int ae = X < 0 ? -X : X;
    vsa_out_ch(o, vsa_dec_digit(&dec, 0));
    if (dot) {
      vsa_out_ch(o, '.');
      for (i = 1; i <= nafter; i++)
        vsa_out_ch(o, vsa_dec_digit(&dec, i));
    }
    vsa_out_ch(o, upper ? 'E' : 'e');
    vsa_out_ch(o, X < 0 ? '-' : '+');
    if (ae == 0)
      ebuf[en++] = '0';
    while (ae > 0) {
      ebuf[en++] = (char)('0' + (ae % 10));
      ae /= 10;
    }
    for (i = en; i < expdigits; i++)
      vsa_out_ch(o, '0');
    while (en > 0)
      vsa_out_ch(o, ebuf[--en]);
  }
  if (f->left)
    vsa_out_rep(o, ' ', pad);
}
