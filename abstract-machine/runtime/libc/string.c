/* VSA32 libc: <string.h> memory and string functions.
 *
 * 热路径（strlen/strcpy/strcmp/strncpy/strncmp/memcpy/memmove/memset/memcmp/
 * memchr/strchr/strrchr/strstr/strspn/strcspn）按 4 字节字（非对齐 lw/sw，
 * ISA 全非对齐支持）处理，带零字节/目标字节检测的字循环在发现匹配时回退到
 * 逐字节收尾，绝不越过 n 写/读（带界函数）。缺失的库调用（无外部依赖，纯
 * 内联辅助）。*/
#include <string.h>

typedef unsigned int vsa_u32 __attribute__((__may_alias__, __aligned__(1)));
static inline vsa_u32 vsa_ld32(const void *p) { return *(const vsa_u32 *)p; }
static inline void vsa_st32(void *p, vsa_u32 v) { *(vsa_u32 *)p = v; }
static inline vsa_u32 vsa_haszero(vsa_u32 w) {
  return (w - 0x01010101u) & ~w & 0x80808080u;
}

void *memcpy(void *dst, const void *src, size_t n) {
  unsigned char *d = (unsigned char *)dst;
  const unsigned char *s = (const unsigned char *)src;
  while (n >= 4) {
    vsa_st32(d, vsa_ld32(s));
    d += 4;
    s += 4;
    n -= 4;
  }
  while (n--)
    *d++ = *s++;
  return dst;
}

void *memmove(void *dst, const void *src, size_t n) {
  unsigned char *d = (unsigned char *)dst;
  const unsigned char *s = (const unsigned char *)src;
  if (d == s || n == 0)
    return dst;
  if (d < s) {
    while (n >= 4) {
      vsa_st32(d, vsa_ld32(s));
      d += 4;
      s += 4;
      n -= 4;
    }
    while (n--)
      *d++ = *s++;
  } else {
    d += n;
    s += n;
    while (n >= 4) {
      d -= 4;
      s -= 4;
      vsa_st32(d, vsa_ld32(s));
      n -= 4;
    }
    while (n--)
      *--d = *--s;
  }
  return dst;
}

void *memset(void *dst, int c, size_t n) {
  unsigned char *d = (unsigned char *)dst;
  unsigned char uc = (unsigned char)c;
  while (n && ((unsigned int)d & 3u)) {
    *d++ = uc;
    n--;
  }
  if (n >= 4) {
    vsa_u32 w = (vsa_u32)uc * 0x01010101u;
    while (n >= 4) {
      vsa_st32(d, w);
      d += 4;
      n -= 4;
    }
  }
  while (n--)
    *d++ = uc;
  return dst;
}

int memcmp(const void *a, const void *b, size_t n) {
  const unsigned char *pa = (const unsigned char *)a;
  const unsigned char *pb = (const unsigned char *)b;
  while (n >= 4) {
    vsa_u32 wa = vsa_ld32(pa), wb = vsa_ld32(pb);
    if (wa != wb) {
      for (int i = 0; i < 4; ++i) {
        unsigned ca = wa & 0xffu, cb = wb & 0xffu;
        if (ca != cb)
          return (int)ca - (int)cb;
        wa >>= 8;
        wb >>= 8;
      }
    }
    pa += 4;
    pb += 4;
    n -= 4;
  }
  while (n--) {
    if (*pa != *pb)
      return (int)*pa - (int)*pb;
    pa++;
    pb++;
  }
  return 0;
}

void *memchr(const void *s, int c, size_t n) {
  const unsigned char *p = (const unsigned char *)s;
  unsigned char uc = (unsigned char)c;
  vsa_u32 pat = (vsa_u32)uc * 0x01010101u;
  while (n >= 4) {
    vsa_u32 x = vsa_ld32(p) ^ pat;
    if (vsa_haszero(x)) {
      for (int i = 0; i < 4; ++i) {
        if ((x & 0xffu) == 0)
          return (void *)(p + i);
        x >>= 8;
      }
    }
    p += 4;
    n -= 4;
  }
  while (n--) {
    if (*p == uc)
      return (void *)p;
    p++;
  }
  return 0;
}

size_t strlen(const char *s) {
  const char *p = s;
  while (((unsigned int)p & 3u) != 0) {
    if (!*p)
      return (size_t)(p - s);
    p++;
  }
  for (;;) {
    vsa_u32 w = vsa_ld32(p);
    if (vsa_haszero(w))
      break;
    p += 4;
  }
  while (*p)
    p++;
  return (size_t)(p - s);
}

char *strcpy(char *dst, const char *src) {
  char *r = dst;
  while (((unsigned int)dst & 3u) != 0) {
    if (!(*dst++ = *src++))
      return r;
  }
  for (;;) {
    vsa_u32 w = vsa_ld32(src);
    if (!vsa_haszero(w)) {
      vsa_st32(dst, w);
      dst += 4;
      src += 4;
    } else {
      while ((*dst++ = *src++))
        ;
      return r;
    }
  }
}

char *strncpy(char *dst, const char *src, size_t n) {
  char *r = dst;
  while (n >= 4) {
    vsa_u32 w = vsa_ld32(src);
    if (vsa_haszero(w))
      break;
    vsa_st32(dst, w);
    dst += 4;
    src += 4;
    n -= 4;
  }
  while (n && *src) {
    *dst++ = *src++;
    n--;
  }
  while (n--) {
    *dst++ = 0;
  }
  return r;
}

char *strcat(char *dst, const char *src) {
  char *r = dst;
  char *e = dst + strlen(dst);
  while ((*e++ = *src++) != 0)
    ;
  return r;
}

char *strncat(char *dst, const char *src, size_t n) {
  char *r = dst;
  char *e = dst + strlen(dst);
  while (n && *src) {
    *e++ = *src++;
    n--;
  }
  *e = 0;
  return r;
}

int strcmp(const char *a, const char *b) {
  while (((unsigned int)a & 3u) != 0) {
    unsigned char ca = (unsigned char)*a, cb = (unsigned char)*b;
    if (ca != cb)
      return (int)ca - (int)cb;
    if (!ca)
      return 0;
    a++;
    b++;
  }
  for (;;) {
    vsa_u32 wa = vsa_ld32(a), wb = vsa_ld32(b);
    if (wa == wb) {
      if (vsa_haszero(wa))
        return 0;
    } else {
      for (int i = 0; i < 4; ++i) {
        unsigned ca = wa & 0xffu, cb = wb & 0xffu;
        if (ca != cb)
          return (int)ca - (int)cb;
        if (!ca)
          return 0;
        wa >>= 8;
        wb >>= 8;
      }
    }
    a += 4;
    b += 4;
  }
}

int strncmp(const char *a, const char *b, size_t n) {
  while (n >= 4) {
    vsa_u32 wa = vsa_ld32(a), wb = vsa_ld32(b);
    if (wa == wb) {
      if (vsa_haszero(wa))
        return 0;
    } else {
      for (int i = 0; i < 4; ++i) {
        unsigned ca = wa & 0xffu, cb = wb & 0xffu;
        if (ca != cb)
          return (int)ca - (int)cb;
        if (!ca)
          return 0;
        wa >>= 8;
        wb >>= 8;
      }
    }
    a += 4;
    b += 4;
    n -= 4;
  }
  while (n && *a && *a == *b) {
    a++;
    b++;
    n--;
  }
  if (n == 0)
    return 0;
  return (int)(unsigned char)*a - (int)(unsigned char)*b;
}

char *strchr(const char *s, int c) {
  unsigned char uc = (unsigned char)c;
  const char *p = s;
  while (((unsigned int)p & 3u) != 0) {
    unsigned char b = (unsigned char)*p;
    if (b == uc)
      return (char *)p;
    if (!b)
      return 0;
    p++;
  }
  {
    vsa_u32 pat = (vsa_u32)uc * 0x01010101u;
    for (;; p += 4) {
      vsa_u32 w = vsa_ld32(p);
      if (vsa_haszero(w ^ pat) || vsa_haszero(w)) {
        for (int i = 0; i < 4; ++i) {
          unsigned char b = (unsigned char)(w >> (8 * i));
          if (b == uc)
            return (char *)(p + i);
          if (!b)
            return 0;
        }
      }
    }
  }
}

char *strrchr(const char *s, int c) {
  unsigned char uc = (unsigned char)c;
  const char *p = s;
  const char *last = 0;
  while (((unsigned int)p & 3u) != 0) {
    unsigned char b = (unsigned char)*p;
    if (b == uc)
      last = p;
    if (!b)
      return (char *)last;
    p++;
  }
  {
    vsa_u32 pat = (vsa_u32)uc * 0x01010101u;
    for (;; p += 4) {
      vsa_u32 w = vsa_ld32(p);
      if (vsa_haszero(w) || vsa_haszero(w ^ pat)) {
        for (int i = 0; i < 4; ++i) {
          unsigned char b = (unsigned char)(w >> (8 * i));
          if (b == uc)
            last = p + i;
          if (!b)
            return (char *)last;
        }
      }
    }
  }
}

/* Compare n bytes; stops at the first mismatch or at a NUL in a (haystack).
 * Word loads never read beyond the 4-byte group containing the NUL that ends
 * the comparison. */
static int vsa_prefix_eq(const char *a, const char *b, size_t n) {
  while (n >= 4) {
    vsa_u32 wa = vsa_ld32(a), wb = vsa_ld32(b);
    if (wa != wb) {
      for (int i = 0; i < 4; ++i) {
        unsigned char ca = (unsigned char)(wa >> (8 * i));
        unsigned char cb = (unsigned char)(wb >> (8 * i));
        if (ca != cb)
          return 0;
      }
    } else if (vsa_haszero(wa)) {
      return 0;
    }
    a += 4;
    b += 4;
    n -= 4;
  }
  while (n--) {
    unsigned char ca = (unsigned char)*a;
    if (ca != (unsigned char)*b || !ca)
      return 0;
    a++;
    b++;
  }
  return 1;
}

char *strstr(const char *haystack, const char *needle) {
  unsigned char fc = (unsigned char)needle[0];
  size_t nl;
  const char *h = haystack;
  if (!fc)
    return (char *)haystack;
  nl = strlen(needle);
  if (nl == 1)
    return strchr(haystack, (int)fc);
  for (;;) {
    const char *m = strchr(h, (int)fc);
    if (!m)
      return 0;
    if (vsa_prefix_eq(m + 1, needle + 1, nl - 1))
      return (char *)m;
    h = m + 1;
  }
}

/* 256-bit membership set for strspn/strcspn (set[0] bit 0 corresponds to
 * byte 0, which never appears in a separator string, so NUL terminates). */
static void vsa_make_set(unsigned char set[32], const char *str) {
  int i;
  for (i = 0; i < 8; i++)
    vsa_st32(set + 4 * i, 0);
  for (; *str; str++) {
    unsigned char c = (unsigned char)*str;
    set[c >> 3] |= (unsigned char)(1u << (c & 7));
  }
}

static inline int vsa_set_test(const unsigned char set[32], unsigned char c) {
  return (set[c >> 3] >> (c & 7)) & 1;
}

static inline int vsa_char_in(const char *str, unsigned char c) {
  for (; *str; str++)
    if ((unsigned char)*str == c)
      return 1;
  return 0;
}

/* span=1: strspn (count bytes in set); span=0: strcspn (count bytes not in
 * set).  Small sets (<= 4 bytes, the common delimiter/whitespace case) are
 * matched word-wide with the has-zero trick and never build a table; larger
 * sets use a 256-bit membership table after a short direct-scan prefix so
 * short spans stay cheap. */
static size_t vsa_scan_set(const char *s, const char *str, int span) {
  const char *p = s;
  const char *q;
  size_t setlen = 0;
  for (q = str; *q; q++)
    setlen++;
  if (setlen == 0)
    return span ? 0 : strlen(s);
  if (setlen <= 4) {
    vsa_u32 pats[4];
    unsigned np = 0, j;
    for (q = str; *q; q++)
      pats[np++] = (vsa_u32)(unsigned char)*q * 0x01010101u;
    while (((unsigned int)p & 3u) != 0) {
      unsigned char c = (unsigned char)*p;
      int in = vsa_char_in(str, c);
      if (span ? !in : (in || !c))
        return (size_t)(p - s);
      p++;
    }
    for (;; p += 4) {
      vsa_u32 w = vsa_ld32(p);
      vsa_u32 hit = vsa_haszero(w);
      if (span) {
        vsa_u32 all = 0;
        for (j = 0; j < np; j++)
          all |= vsa_haszero(w ^ pats[j]);
        if (all != 0x80808080u) {
          for (int i = 0; i < 4; i++) {
            unsigned char c = (unsigned char)(w >> (8 * i));
            if (!vsa_char_in(str, c))
              return (size_t)(p - s) + (size_t)i;
          }
        }
      } else {
        for (j = 0; j < np; j++)
          hit |= vsa_haszero(w ^ pats[j]);
        if (hit) {
          for (int i = 0; i < 4; i++) {
            unsigned char c = (unsigned char)(w >> (8 * i));
            if (vsa_char_in(str, c) || !c)
              return (size_t)(p - s) + (size_t)i;
          }
        }
      }
    }
  }
  /* Larger sets: direct scan first 8 bytes (short spans avoid table setup). */
  {
    int k;
    for (k = 0; k < 8; k++) {
      unsigned char c = (unsigned char)*p;
      int in = vsa_char_in(str, c);
      if (!c || (span ? !in : in))
        return (size_t)(p - s);
      p++;
    }
  }
  {
    unsigned char set[32];
    int i;
    vsa_make_set(set, str);
    while (((unsigned int)p & 3u) != 0) {
      unsigned char c = (unsigned char)*p;
      int in = vsa_char_in(str, c);
      if (!c || (span ? !in : in))
        return (size_t)(p - s);
      p++;
    }
    for (;; p += 4) {
      vsa_u32 w = vsa_ld32(p);
      for (i = 0; i < 4; i++) {
        unsigned char c = (unsigned char)(w >> (8 * i));
        int in = vsa_set_test(set, c);
        if (span ? !in : (in || !c))
          return (size_t)(p - s) + (size_t)i;
      }
    }
  }
}

size_t strspn(const char *s, const char *accept) {
  return vsa_scan_set(s, accept, 1);
}

size_t strcspn(const char *s, const char *reject) {
  return vsa_scan_set(s, reject, 0);
}

char *strtok(char *s, const char *delim) {
  static char *save;
  char *p;
  if (!s)
    s = save;
  if (!s)
    return 0;
  /* skip leading delimiters */
  for (;;) {
    const char *d = delim;
    int isdelim = 0;
    if (!*s) {
      save = 0;
      return 0;
    }
    while (*d) {
      if (*d == *s) {
        isdelim = 1;
        break;
      }
      d++;
    }
    if (!isdelim)
      break;
    s++;
  }
  p = s;
  while (*p) {
    const char *d = delim;
    while (*d) {
      if (*d == *p) {
        *p = 0;
        save = p + 1;
        return s;
      }
      d++;
    }
    p++;
  }
  save = 0;
  return s;
}
