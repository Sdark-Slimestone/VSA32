/* VSA32 libc: <stdlib.h> conversions, sorting, RNG, process control. */
#include <errno.h>
#include <limits.h>
#include <stdint.h>
#include <stdlib.h>

/* ---------------- abs ---------------- */

int abs(int x) { return x < 0 ? -x : x; }
long labs(long x) { return x < 0 ? -x : x; }
long long llabs(long long x) { return x < 0 ? -x : x; }

/* ---------------- string -> integer ---------------- */

static int vsa_isspace(int c) {
  return c == ' ' || (c >= '\t' && c <= '\r');
}

static int vsa_digit(int c) {
  if (c >= '0' && c <= '9')
    return c - '0';
  if (c >= 'a' && c <= 'z')
    return c - 'a' + 10;
  if (c >= 'A' && c <= 'Z')
    return c - 'A' + 10;
  return -1;
}

/* Parses with a magnitude limit. Returns magnitude (if !overflow), sets
 * *pneg, *poverflow, *pend (points past the digits, or nptr if none). */
static unsigned long long vsa_parse_uint(const char *nptr, char **endptr,
                                         int base, unsigned long long limit,
                                         int *pneg, int *poverflow) {
  const char *s = nptr;
  const char *digits_start;
  int neg = 0;
  int overflow = 0;
  unsigned long long acc = 0;
  int any = 0;
  int d;

  while (vsa_isspace((unsigned char)*s))
    s++;
  if (*s == '+' || *s == '-') {
    neg = (*s == '-');
    s++;
  }
  if (base == 0) {
    if (s[0] == '0' && (s[1] == 'x' || s[1] == 'X') &&
        vsa_digit((unsigned char)s[2]) >= 0 && vsa_digit((unsigned char)s[2]) < 16) {
      base = 16;
      s += 2;
    } else if (s[0] == '0') {
      base = 8;
    } else {
      base = 10;
    }
  } else if (base == 16) {
    if (s[0] == '0' && (s[1] == 'x' || s[1] == 'X') &&
        vsa_digit((unsigned char)s[2]) >= 0 && vsa_digit((unsigned char)s[2]) < 16)
      s += 2;
  } else if (base < 2 || base > 36) {
    *pneg = 0;
    *poverflow = 0;
    if (endptr)
      *endptr = (char *)nptr;
    return 0;
  }
  digits_start = s;
  while ((d = vsa_digit((unsigned char)*s)) >= 0 && d < base) {
    any = 1;
    if (!overflow) {
      if (acc > (limit - (unsigned long long)d) / (unsigned long long)base)
        overflow = 1;
      else
        acc = acc * (unsigned long long)base + (unsigned long long)d;
    }
    s++;
  }
  if (endptr)
    *endptr = (char *)(any ? s : nptr);
  (void)digits_start;
  *pneg = neg;
  *poverflow = overflow;
  return overflow ? 0 : acc;
}

long strtol(const char *s, char **endptr, int base) {
  int neg, ov;
  unsigned long long mag;
  if (base != 0 && (base < 2 || base > 36)) {
    errno = EINVAL;
    if (endptr)
      *endptr = (char *)s;
    return 0;
  }
  mag = vsa_parse_uint(s, endptr, base, (unsigned long long)LONG_MAX + 1ULL,
                       &neg, &ov);
  if (ov) {
    errno = ERANGE;
    return neg ? LONG_MIN : LONG_MAX;
  }
  if (neg) {
    if (mag == (unsigned long long)LONG_MAX + 1ULL)
      return LONG_MIN;
    return -(long)mag;
  }
  if (mag > (unsigned long long)LONG_MAX) {
    errno = ERANGE;
    return LONG_MAX;
  }
  return (long)mag;
}

unsigned long strtoul(const char *s, char **endptr, int base) {
  int neg, ov;
  unsigned long long mag;
  if (base != 0 && (base < 2 || base > 36)) {
    errno = EINVAL;
    if (endptr)
      *endptr = (char *)s;
    return 0;
  }
  mag = vsa_parse_uint(s, endptr, base, (unsigned long long)ULONG_MAX, &neg, &ov);
  if (ov) {
    errno = ERANGE;
    return ULONG_MAX;
  }
  if (neg)
    return (unsigned long)(0UL - (unsigned long)mag);
  return (unsigned long)mag;
}

long long strtoll(const char *s, char **endptr, int base) {
  int neg, ov;
  unsigned long long mag;
  if (base != 0 && (base < 2 || base > 36)) {
    errno = EINVAL;
    if (endptr)
      *endptr = (char *)s;
    return 0;
  }
  mag = vsa_parse_uint(s, endptr, base, (unsigned long long)LLONG_MAX + 1ULL,
                       &neg, &ov);
  if (ov) {
    errno = ERANGE;
    return neg ? LLONG_MIN : LLONG_MAX;
  }
  if (neg) {
    if (mag == (unsigned long long)LLONG_MAX + 1ULL)
      return LLONG_MIN;
    return -(long long)mag;
  }
  if (mag > (unsigned long long)LLONG_MAX) {
    errno = ERANGE;
    return LLONG_MAX;
  }
  return (long long)mag;
}

unsigned long long strtoull(const char *s, char **endptr, int base) {
  int neg, ov;
  unsigned long long mag;
  if (base != 0 && (base < 2 || base > 36)) {
    errno = EINVAL;
    if (endptr)
      *endptr = (char *)s;
    return 0;
  }
  mag = vsa_parse_uint(s, endptr, base, ULLONG_MAX, &neg, &ov);
  if (ov) {
    errno = ERANGE;
    return ULLONG_MAX;
  }
  if (neg)
    return 0ULL - mag;
  return mag;
}

int atoi(const char *s) {
  unsigned long long v = 0;
  int neg = 0;
  const char *p = s;
  while (vsa_isspace((unsigned char)*p))
    p++;
  if (*p == '+' || *p == '-') {
    neg = (*p == '-');
    p++;
  }
  while (*p >= '0' && *p <= '9') {
    v = v * 10ULL + (unsigned long long)(*p - '0');
    p++;
  }
  return (int)(neg ? (unsigned long long)0 - v : v);
}

long atol(const char *s) { return (long)atoi(s); }
long long atoll(const char *s) { return (long long)atoi(s); }

/* ---------------- RNG: 64-bit LCG, top 31 bits ---------------- */

static uint64_t vsa_rng_state = 1;

void srand(unsigned int seed) { vsa_rng_state = (uint64_t)seed; }
void srandom(unsigned int seed) { srand(seed); }

int rand(void) {
  vsa_rng_state = vsa_rng_state * 6364136223846793005ULL +
                  1442695040888963407ULL;
  return (int)(vsa_rng_state >> 33);
}

long random(void) { return (long)rand(); }

/* ---------------- qsort (heapsort) / bsearch ---------------- */

static void vsa_swap(unsigned char *a, unsigned char *b, size_t size) {
  while (size--) {
    unsigned char t = *a;
    *a++ = *b;
    *b++ = t;
  }
}

static void vsa_sift(unsigned char *base, size_t root, size_t end, size_t size,
                     int (*cmp)(const void *, const void *)) {
  while (root * 2 + 1 < end) {
    size_t child = root * 2 + 1;
    if (child + 1 < end &&
        cmp(base + child * size, base + (child + 1) * size) < 0)
      child++;
    if (cmp(base + root * size, base + child * size) < 0) {
      vsa_swap(base + root * size, base + child * size, size);
      root = child;
    } else {
      break;
    }
  }
}

void qsort(void *base, size_t n, size_t size,
           int (*cmp)(const void *, const void *)) {
  unsigned char *b = (unsigned char *)base;
  size_t start, end;
  if (n < 2 || size == 0)
    return;
  start = n / 2;
  while (start > 0) {
    start--;
    vsa_sift(b, start, n, size, cmp);
  }
  end = n;
  while (end > 1) {
    end--;
    vsa_swap(b, b + end * size, size);
    vsa_sift(b, 0, end, size, cmp);
  }
}

void *bsearch(const void *key, const void *base, size_t n, size_t size,
              int (*cmp)(const void *, const void *)) {
  const unsigned char *b = (const unsigned char *)base;
  size_t lo = 0, hi = n;
  while (lo < hi) {
    size_t mid = lo + (hi - lo) / 2;
    const void *p = b + mid * size;
    int c = cmp(key, p);
    if (c == 0)
      return (void *)p;
    if (c < 0)
      hi = mid;
    else
      lo = mid + 1;
  }
  return 0;
}

/* ---------------- process control ---------------- */

__attribute__((noreturn)) static void vsa_sys_exit(int code) {
  if (code == 0)
    __asm__ volatile("sys 0");
  else
    __asm__ volatile("sys 1");
  for (;;) {
  }
}

#define VSA_MAX_ATEXIT 32
static void (*vsa_atexit_handlers[VSA_MAX_ATEXIT])(void);
static int vsa_atexit_count;

int atexit(void (*func)(void)) {
  if (!func || vsa_atexit_count >= VSA_MAX_ATEXIT)
    return -1;
  vsa_atexit_handlers[vsa_atexit_count++] = func;
  return 0;
}

void exit(int code) {
  while (vsa_atexit_count > 0) {
    void (*fn)(void) = vsa_atexit_handlers[--vsa_atexit_count];
    if (fn)
      fn();
  }
  vsa_sys_exit(code);
}

void _Exit(int code) { vsa_sys_exit(code); }

void abort(void) { vsa_sys_exit(1); }

char *getenv(const char *name) {
  (void)name;
  return 0;
}
