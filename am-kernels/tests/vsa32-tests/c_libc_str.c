/* VSA32 libc 字符串/内存函数按 4 字节字实现后的边界与对齐测试。
 * 覆盖 strlen/strcpy/strncpy/strcat/strncat/strcmp/strncmp/
 * memcpy/memmove/memset/memcmp/memchr，以及字宽化的
 * strchr/strrchr/strstr/strspn/strcspn（指针偏移 0..3、长度 0..40、
 * 高位字节 0x80/0xFF、空针/空集合），目标缓冲区前后哨兵检查
 * （带界函数绝不越过 n 读写）。 */
#include <string.h>

static int check(int cond, int code) { return cond ? 0 : code; }

static unsigned char srcbuf[96], dstbuf[96], refbuf[96];

int main(void) {
  volatile int off = 0, len = 0;
  int fails = 0, code = 1;

  /* 1) strlen / strcpy / strcat：任意对齐偏移和长度 */
  for (int o = 0; o < 4; o++) {
    for (int L = 0; L <= 31; L++) {
      int so = (o * 3 + L) & 3;
      for (int i = 0; i < L; i++)
        srcbuf[so + i] = (unsigned char)('A' + ((i * 7 + o) % 26));
      srcbuf[so + L] = 0;
      for (int i = 0; i < 60; i++)
        dstbuf[i] = 0xCC;
      if (strlen((const char *)srcbuf + so) != (size_t)L) { fails++; code = 1; goto done; }
      char *r = strcpy((char *)dstbuf + o, (const char *)srcbuf + so);
      if (r != (char *)dstbuf + o) { fails++; code = 2; goto done; }
      if (memcmp(dstbuf + o, srcbuf + so, (size_t)L + 1) != 0) { fails++; code = 3; goto done; }
      /* strcpy 在 NUL 之后不应写入 */
      for (int i = o + L + 1; i < 60; i++)
        if (dstbuf[i] != 0xCC) { fails++; code = 4; goto done; }
      if (strcmp((const char *)dstbuf + o, (const char *)srcbuf + so) != 0) { fails++; code = 5; goto done; }
      /* strcat：先放短前缀，再拼接 */
      if (L > 0) {
        char *e = (char *)dstbuf + o + L;
        *e = 0;
        char *cat = strcat((char *)dstbuf + o, "xy");
        if (cat != (char *)dstbuf + o || e[0] != 'x' || e[1] != 'y' || e[2] != 0) { fails++; code = 6; goto done; }
      }
    }
  }

  /* 2) strcmp / strncmp：前缀、差异位置、无符号比较、越界 n */
  for (int oa = 0; oa < 4; oa++) {
    for (int ob = 0; ob < 4; ob++) {
      for (int L = 0; L <= 9; L++) {
        for (int i = 0; i < L; i++) {
          srcbuf[oa + i] = (unsigned char)(i + 1);
          dstbuf[ob + i] = (unsigned char)(i + 1);
        }
        srcbuf[oa + L] = 0;
        dstbuf[ob + L] = 0;
        if (strcmp((const char *)srcbuf + oa, (const char *)dstbuf + ob) != 0) { fails++; code = 10; goto done; }
        if (strncmp((const char *)srcbuf + oa, (const char *)dstbuf + ob, (size_t)L + 3) != 0) { fails++; code = 11; goto done; }
        if (L > 0) {
          int p = L / 2;
          dstbuf[ob + p] = (unsigned char)(srcbuf[oa + p] == 0xFF ? 0x01 : 0xFF);
          int want = (int)srcbuf[oa + p] - (int)dstbuf[ob + p];
          int got = strcmp((const char *)srcbuf + oa, (const char *)dstbuf + ob);
          if ((want < 0) != (got < 0) || (want > 0) != (got > 0) || want == 0) { fails++; code = 12; goto done; }
          int gotn = strncmp((const char *)srcbuf + oa, (const char *)dstbuf + ob, (size_t)p);
          if (gotn != 0) { fails++; code = 13; goto done; }
          gotn = strncmp((const char *)srcbuf + oa, (const char *)dstbuf + ob, (size_t)p + 1);
          if ((want < 0) != (gotn < 0) || (want > 0) != (gotn > 0)) { fails++; code = 14; goto done; }
        }
      }
    }
  }

  /* 3) strncpy：不越过 n，NUL 后补零 */
  for (int o = 0; o < 4; o++) {
    for (int L = 0; L <= 12; L++) {
      for (int n = 0; n <= L + 3; n++) {
        char *s = (char *)srcbuf + ((o * 2) & 3);
        for (int i = 0; i < L; i++) s[i] = (char)('a' + i);
        s[L] = 0;
        for (int i = 0; i < 70; i++) dstbuf[i] = 0xAA;
        char *r = strncpy((char *)dstbuf + o, s, (size_t)n);
        if (r != (char *)dstbuf + o) { fails++; code = 20; goto done; }
        for (int i = 0; i < n; i++) {
          unsigned char want = (i < L) ? (unsigned char)('a' + i) : 0;
          if ((unsigned char)dstbuf[o + i] != want) { fails++; code = 21; goto done; }
        }
        /* n 之外不应写 */
        if (dstbuf[o + n] != 0xAA && o + n < 70) { fails++; code = 22; goto done; }
      }
    }
  }

  /* 4) memcpy / memmove / memset：所有偏移、长度，前后哨兵 */
  for (int o = 0; o < 4; o++) {
    for (int L = 0; L <= 40; L++) {
      for (int i = 0; i < 80; i++) { srcbuf[i] = (unsigned char)(i * 11 + 3); dstbuf[i] = 0x5A; }
      if (memcpy(dstbuf + o, srcbuf + 3, (size_t)L) != dstbuf + o) { fails++; code = 30; goto done; }
      if (memcmp(dstbuf + o, srcbuf + 3, (size_t)L) != 0) { fails++; code = 31; goto done; }
      if (o > 0 && dstbuf[o - 1] != 0x5A) { fails++; code = 32; goto done; }
      if (dstbuf[o + L] != 0x5A) { fails++; code = 33; goto done; }
      for (int i = 0; i < 80; i++) dstbuf[i] = 0x5A;
      if (memset(dstbuf + o, 0xE7 + L, (size_t)L) != dstbuf + o) { fails++; code = 34; goto done; }
      for (int i = 0; i < L; i++)
        if (dstbuf[o + i] != (unsigned char)(0xE7 + L)) { fails++; code = 35; goto done; }
      if (o > 0 && dstbuf[o - 1] != 0x5A) { fails++; code = 36; goto done; }
      if (dstbuf[o + L] != 0x5A) { fails++; code = 37; goto done; }
      /* 正向 / 反向重叠 memmove（距离 1..7） */
      for (int d = 1; d <= 7; d++) {
        for (int dir = 0; dir < 2; dir++) {
          for (int i = 0; i < 80; i++) { srcbuf[i] = (unsigned char)(i * 5 + 1); refbuf[i] = srcbuf[i]; }
          if (dir == 0) {
            memmove(srcbuf + 4 + d, srcbuf + 4, (size_t)L);
            for (int i = L - 1; i >= 0; i--) refbuf[4 + d + i] = refbuf[4 + i];
            if (memcmp(srcbuf, refbuf, 80) != 0) { fails++; code = 38; goto done; }
          } else {
            memmove(srcbuf + 4, srcbuf + 4 + d, (size_t)L);
            for (int i = 0; i < L; i++) refbuf[4 + i] = refbuf[4 + d + i];
            if (memcmp(srcbuf, refbuf, 80) != 0) { fails++; code = 39; goto done; }
          }
        }
      }
    }
  }

  /* 5) memcmp / memchr：含 0x80/0xFF 字节、任意偏移 */
  for (int o = 0; o < 4; o++) {
    for (int L = 0; L <= 20; L++) {
      for (int i = 0; i < 60; i++) {
        srcbuf[i] = (unsigned char)((i * 37 + 0x81) & 0xFF);
        dstbuf[i] = srcbuf[i];
      }
      if (memcmp(srcbuf + o, dstbuf + o, (size_t)L) != 0) { fails++; code = 40; goto done; }
      for (int c = 0; c < 256; c += 51) {
        unsigned char *p = (unsigned char *)memchr(srcbuf + o, c, (size_t)L);
        int found = -1;
        for (int i = 0; i < L; i++)
          if (srcbuf[o + i] == (unsigned char)c) { found = i; break; }
        if (found < 0) {
          if (p != 0) { fails++; code = 41; goto done; }
        } else if (p != srcbuf + o + found) { fails++; code = 42; goto done; }
      }
      if (L > 0) {
        int p = L / 2;
        dstbuf[o + p] ^= 0x01;
        int a = srcbuf[o + p], b = dstbuf[o + p];
        int want = a - b;
        int got = memcmp(srcbuf + o, dstbuf + o, (size_t)L);
        if ((want < 0) != (got < 0) || (want > 0) != (got > 0)) { fails++; code = 43; goto done; }
        int gotn = memcmp(srcbuf + o, dstbuf + o, (size_t)p);
        if (gotn != 0) { fails++; code = 44; goto done; }
      }
    }
  }

  /* 6) strchr / strrchr：任意偏移、高位字节 0x80/0xFF、目标 0、超范围 c */
  for (int o = 0; o < 4; o++) {
    for (int L = 0; L <= 23; L++) {
      char *s = (char *)srcbuf + o;
      for (int i = 0; i < L; i++) s[i] = (char)('a' + ((i * 5 + o) % 24));
      s[L] = 0;
      if (L > 8) { s[3] = (char)0x80; s[7] = (char)0xFF; }
      for (int c = 0; c < 256; c += 17) {
        char *want = 0, *wantr = 0;
        for (int i = 0; i <= L; i++)
          if ((unsigned char)s[i] == (unsigned char)c) { want = s + i; break; }
        for (int i = 0; i <= L; i++)
          if ((unsigned char)s[i] == (unsigned char)c) wantr = s + i;
        if (strchr(s, c) != want) { fails++; code = 50; goto done; }
        if (strrchr(s, c) != wantr) { fails++; code = 51; goto done; }
      }
      if (strchr(s, 0) != s + L || strrchr(s, 0) != s + L) { fails++; code = 52; goto done; }
      if (strchr(s, 0x100 + 'a') != strchr(s, 'a')) { fails++; code = 53; goto done; }
    }
  }

  /* 7) strstr：任意干草堆/针偏移、长度 0..5、尾匹配、空针、含 0x80 */
  for (int ho = 0; ho < 4; ho++) {
    for (int L = 0; L <= 20; L++) {
      char *h = (char *)srcbuf + ho;
      for (int i = 0; i < L; i++) h[i] = (char)('a' + ((i * 7 + ho) % 5));
      h[L] = 0;
      for (int no = 0; no < 4; no++) {
        for (int nl = 0; nl <= 5; nl++) {
          char *n = (char *)dstbuf + no;
          for (int i = 0; i < nl; i++) n[i] = (char)('a' + ((i * 3 + no) % 5));
          n[nl] = 0;
          char *want = 0;
          for (int i = 0; i + nl <= L; i++) {
            int ok = 1;
            for (int j = 0; j < nl; j++)
              if (h[i + j] != n[j]) { ok = 0; break; }
            if (ok) { want = h + i; break; }
          }
          if (strstr(h, n) != want) { fails++; code = 60; goto done; }
        }
      }
      if (strstr(h, "") != h) { fails++; code = 61; goto done; }
      if (L >= 3) {
        char *tail = h + L - 3;
        char *want = 0;
        for (int i = 0; i + 3 <= L; i++)
          if (h[i] == tail[0] && h[i + 1] == tail[1] && h[i + 2] == tail[2]) {
            want = h + i;
            break;
          }
        if (strstr(h, tail) != want) { fails++; code = 62; goto done; }
      }
      if (L >= 4) {
        char nb[4];
        h[2] = (char)0x80;
        nb[0] = (char)0x80;
        nb[1] = h[3];
        nb[2] = 0;
        if (strstr(h, nb) != h + 2) { fails++; code = 63; goto done; }
      }
    }
  }

  /* 8) strspn / strcspn：空集合、单字符、高位字节、全匹配/无匹配 */
  for (int o = 0; o < 4; o++) {
    for (int L = 0; L <= 17; L++) {
      char *s = (char *)srcbuf + o;
      static const char *sets[] = {"", "a", "ace", "abcde", "z", "a\x80", "\x80\xff"};
      for (int i = 0; i < L; i++) s[i] = (char)"abcde"[i % 5];
      s[L] = 0;
      for (int si = 0; si < 7; si++) {
        const char *set = sets[si];
        size_t want_span = 0, want_cspan = 0;
        int i;
        for (i = 0; i < L; i++) {
          int in = 0;
          for (const char *p = set; *p; p++)
            if ((unsigned char)*p == (unsigned char)s[i]) in = 1;
          if (!in) break;
          want_span++;
        }
        for (i = 0; i < L; i++) {
          int in = 0;
          for (const char *p = set; *p; p++)
            if ((unsigned char)*p == (unsigned char)s[i]) in = 1;
          if (in) break;
          want_cspan++;
        }
        if (strspn(s, set) != want_span) { fails++; code = 70; goto done; }
        if (strcspn(s, set) != want_cspan) { fails++; code = 71; goto done; }
      }
    }
  }

done:
  (void)off; (void)len;
  return fails ? code : 0;
}
