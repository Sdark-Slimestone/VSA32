/* VSA32 libc test: string/memory, ctype, strtol family, qsort/bsearch, RNG,
 * errno, getenv, assert, atexit/exit. */
#include <assert.h>
#include <ctype.h>
#include <errno.h>
#include <limits.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int failures;
static int checks;

#define CHECK(cond)                                                            \
  do {                                                                         \
    checks++;                                                                  \
    if (!(cond)) {                                                             \
      printf("FAIL %d: %s\n", __LINE__, #cond);                                \
      failures++;                                                              \
    }                                                                          \
  } while (0)

static int cmp_int(const void *a, const void *b) {
  int x = *(const int *)a, y = *(const int *)b;
  return (x > y) - (x < y);
}

struct item {
  int key;
  int val;
};

static int cmp_item(const void *a, const void *b) {
  const struct item *x = (const struct item *)a;
  const struct item *y = (const struct item *)b;
  return (x->key > y->key) - (x->key < y->key);
}

static int cmp_int_desc(const void *a, const void *b) {
  return cmp_int(b, a);
}

static void test_mem(void) {
  unsigned char a[32], b[32];
  int i;
  for (i = 0; i < 32; i++)
    a[i] = (unsigned char)i;
  memset(b, 0xAA, sizeof b);
  CHECK(memset(b, 0x55, (size_t)0) == b && b[0] == 0xAA);
  CHECK(memcpy(b, a, 32) == b && memcmp(a, b, 32) == 0);
  CHECK(memcmp(a, b, 0) == 0);
  b[7] = 0xEE;
  CHECK(memcmp(a, b, 32) < 0); /* 7 < 0xEE */
  CHECK(memcmp(b, a, 32) > 0);
  CHECK(memchr(a, 17, 32) == &a[17]);
  CHECK(memchr(a, 99, 32) == 0);
  CHECK(memchr(a, 31, 31) == 0);
  /* memmove overlap both directions */
  for (i = 0; i < 16; i++)
    a[i] = (unsigned char)i;
  CHECK(memmove(a + 4, a, 12) == a + 4);
  for (i = 0; i < 16; i++)
    CHECK(a[i] == (unsigned char)(i < 4 ? i : i - 4));
  for (i = 0; i < 16; i++)
    a[i] = (unsigned char)i;
  CHECK(memmove(a, a + 4, 12) == a);
  for (i = 0; i < 16; i++)
    CHECK(a[i] == (unsigned char)(i < 12 ? i + 4 : i));
  CHECK(memmove(a, a, 8) == a);
}

static void test_string(void) {
  char buf[64];
  char buf2[8];
  const char *s = "hello, world";
  char *p, *save;
  char dupbuf[32];

  CHECK(strlen("") == 0);
  CHECK(strlen(s) == 12);
  CHECK(strcmp("", "") == 0);
  CHECK(strcmp("abc", "abc") == 0);
  CHECK(strcmp("abc", "abd") < 0);
  CHECK(strcmp("abd", "abc") > 0);
  CHECK(strcmp("abc", "ab") > 0);
  CHECK(strncmp("abcdef", "abcxyz", 3) == 0);
  CHECK(strncmp("abcdef", "abcxyz", 4) < 0);
  CHECK(strncmp("abc", "xyz", 0) == 0);
  CHECK(strcpy(buf, s) == buf && strcmp(buf, s) == 0);
  CHECK(strncpy(buf2, "ab", 8) == buf2);
  CHECK(buf2[0] == 'a' && buf2[1] == 'b' && buf2[2] == 0 && buf2[7] == 0);
  CHECK(strcat(buf, "!") == buf && strcmp(buf, "hello, world!") == 0);
  CHECK(strncat(buf, "xyz", 2) == buf && strcmp(buf, "hello, world!xy") == 0);
  CHECK(strchr(s, 'o') == s + 4);
  CHECK(strchr(s, ',') == s + 5);
  CHECK(strchr(s, 'z') == 0);
  CHECK(strchr(s, '\0') == s + 12);
  CHECK(strrchr(s, 'o') == s + 8);
  CHECK(strrchr(s, 'h') == s);
  CHECK(strrchr(s, 'z') == 0);
  CHECK(strstr(s, "world") == s + 7);
  CHECK(strstr(s, "hello") == s);
  CHECK(strstr(s, "o, w") == s + 4);
  CHECK(strstr(s, "xyz") == 0);
  CHECK(strstr(s, "") == s);
  {
    const char *t = "ababc";
    CHECK(strstr(t, "abc") == t + 2);
  }
  CHECK(strspn("aaabbb", "ab") == 6);
  CHECK(strspn("aaabbb", "a") == 3);
  CHECK(strspn("xyz", "ab") == 0);
  CHECK(strcspn("aaabbb", "b") == 3);
  CHECK(strcspn("aaa", "b") == 3);
  strcpy(dupbuf, "  one,two;;three  ");
  p = strtok(dupbuf, " ,;");
  CHECK(p && strcmp(p, "one") == 0);
  p = strtok(0, " ,;");
  CHECK(p && strcmp(p, "two") == 0);
  p = strtok(0, " ,;");
  CHECK(p && strcmp(p, "three") == 0);
  CHECK(strtok(0, " ,;") == 0);
  save = strdup("duplicate me");
  CHECK(save && strcmp(save, "duplicate me") == 0);
  free(save);
  save = strndup("abcdef", 3);
  CHECK(save && strcmp(save, "abc") == 0);
  free(save);
  save = strndup("ab", 10);
  CHECK(save && strcmp(save, "ab") == 0);
  free(save);
}

static void test_ctype(void) {
  int c;
  for (c = -1; c < 256; c++) {
    int u = (unsigned char)c;
    CHECK(!!isalpha(c) == ((u >= 'a' && u <= 'z') || (u >= 'A' && u <= 'Z')));
    CHECK(!!isdigit(c) == (u >= '0' && u <= '9'));
    CHECK(!!isalnum(c) == (isalpha(c) || isdigit(c)));
    CHECK(!!isspace(c) == (c == ' ' || (u >= 9 && u <= 13)));
    CHECK(!!isblank(c) == (c == ' ' || c == '\t'));
    CHECK(!!isupper(c) == (u >= 'A' && u <= 'Z'));
    CHECK(!!islower(c) == (u >= 'a' && u <= 'z'));
    CHECK(!!isxdigit(c) == (isdigit(c) || (u >= 'a' && u <= 'f') ||
                           (u >= 'A' && u <= 'F')));
    CHECK(!!isprint(c) == (u >= 32 && u < 127));
    CHECK(!!isgraph(c) == (u > 32 && u < 127));
    CHECK(!!iscntrl(c) == (c >= 0 && (u < 32 || u == 127)));
    CHECK(!!ispunct(c) == (isgraph(c) && !isalnum(c)));
    CHECK(toupper(c) == ((u >= 'a' && u <= 'z') ? c - 32 : c));
    CHECK(tolower(c) == ((u >= 'A' && u <= 'Z') ? c + 32 : c));
  }
}

static void test_convert(void) {
  char *end;
  const char *s;
  int base;

  errno = 0;
  CHECK(strtol("0", &end, 10) == 0 && *end == 0);
  CHECK(strtol("42", &end, 10) == 42 && *end == 0);
  CHECK(strtol("  -42xyz", &end, 10) == -42 && strcmp(end, "xyz") == 0);
  CHECK(strtol("+17", &end, 10) == 17 && *end == 0);
  CHECK(strtol("0x1f", &end, 16) == 31 && *end == 0);
  CHECK(strtol("0X1F", &end, 0) == 31 && *end == 0);
  CHECK(strtol("0777", &end, 0) == 511 && *end == 0);
  CHECK(strtol("101", &end, 2) == 5 && *end == 0);
  CHECK(strtol("zz", &end, 36) == 35 * 36 + 35 && *end == 0);
  CHECK(strtol("101", &end, 2) == 5);
  CHECK(strtol("9", &end, 2) == 0 && end[0] == '9');
  CHECK(strtol("   0xg", &end, 16) == 0 && *end == 'x');
  CHECK(strtol("   ", &end, 10) == 0 && end[0] == ' ');
  CHECK(strtol("abc", &end, 10) == 0 && strcmp(end, "abc") == 0);
  CHECK(strtol("-0x10", &end, 0) == -16 && *end == 0);
  for (base = 2; base <= 36; base++) {
    s = "10";
    CHECK(strtol(s, &end, base) == base && *end == 0);
  }
  errno = 0;
  CHECK(strtol("2147483647", &end, 10) == LONG_MAX && errno == 0 && *end == 0);
  errno = 0;
  CHECK(strtol("-2147483648", &end, 10) == LONG_MIN && errno == 0 && *end == 0);
  errno = 0;
  CHECK(strtol("2147483648", &end, 10) == LONG_MAX && errno == ERANGE &&
        *end == 0);
  errno = 0;
  CHECK(strtol("-2147483649", &end, 10) == LONG_MIN && errno == ERANGE &&
        *end == 0);
  errno = 0;
  CHECK(strtol("99999999999999999999999999x", &end, 10) == LONG_MAX &&
        errno == ERANGE && *end == 'x');
  {
    const char *t = "12";
    CHECK(strtol(t, &end, 1) == 0 && end == (char *)t);
    errno = 0;
    CHECK(strtol(t, &end, 37) == 0 && end == (char *)t && errno == EINVAL);
  }

  errno = 0;
  CHECK(strtoul("4294967295", &end, 10) == ULONG_MAX && errno == 0 && *end == 0);
  errno = 0;
  CHECK(strtoul("4294967296", &end, 10) == ULONG_MAX && errno == ERANGE);
  errno = 0;
  CHECK(strtoul("-1", &end, 10) == ULONG_MAX && errno == 0 && *end == 0);
  CHECK(strtoul("0xFFFFFFFF", &end, 16) == 0xFFFFFFFFu && *end == 0);
  CHECK(strtoul("-2", &end, 10) == 0xFFFFFFFEu);

  errno = 0;
  CHECK(strtoll("9223372036854775807", &end, 10) == LLONG_MAX && errno == 0);
  errno = 0;
  CHECK(strtoll("-9223372036854775808", &end, 10) == LLONG_MIN && errno == 0);
  errno = 0;
  CHECK(strtoll("9223372036854775808", &end, 10) == LLONG_MAX &&
        errno == ERANGE && *end == 0);
  errno = 0;
  CHECK(strtoll("-9223372036854775809", &end, 10) == LLONG_MIN &&
        errno == ERANGE);
  errno = 0;
  CHECK(strtoull("18446744073709551615", &end, 10) == ULLONG_MAX &&
        errno == 0 && *end == 0);
  errno = 0;
  CHECK(strtoull("18446744073709551616", &end, 10) == ULLONG_MAX &&
        errno == ERANGE);
  errno = 0;
  CHECK(strtoull("-1", &end, 10) == ULLONG_MAX && errno == 0);
  CHECK(strtoull("ffffffffffffffff", &end, 16) == ULLONG_MAX && *end == 0);

  CHECK(atoi("0") == 0);
  CHECK(atoi("  -123abc") == -123);
  CHECK(atoi("+45") == 45);
  CHECK(atol("-77") == -77);
  CHECK(atoll("123456789") == 123456789LL);
  CHECK(abs(-5) == 5 && abs(5) == 5 && abs(0) == 0);
  CHECK(labs(-123L) == 123L);
  CHECK(llabs(-1234567890123LL) == 1234567890123LL);
}

static void test_sort_search(void) {
  int a[32];
  struct item items[12];
  int i, k;
  void *r;

  for (i = 0; i < 32; i++)
    a[i] = (i * 17 + 5) % 32;
  qsort(a, 32, sizeof a[0], cmp_int);
  for (i = 0; i < 32; i++)
    CHECK(a[i] == i);
  qsort(a, 32, sizeof a[0], cmp_int_desc);
  for (i = 0; i < 32; i++)
    CHECK(a[i] == 31 - i);
  qsort(a, 0, sizeof a[0], cmp_int);
  qsort(a, 1, sizeof a[0], cmp_int);
  CHECK(a[0] == 31);

  for (i = 0; i < 12; i++) {
    items[i].key = (i * 7 + 3) % 12;
    items[i].val = items[i].key * 16 + i;
  }
  qsort(items, 12, sizeof items[0], cmp_item);
  for (i = 0; i < 12; i++) {
    CHECK(items[i].key == i);
    CHECK(items[i].val / 16 == items[i].key);
  }
  k = 7;
  r = bsearch(&k, items, 12, sizeof items[0], cmp_item);
  CHECK(r != 0 && ((struct item *)r)->key == 7);
  k = 12;
  CHECK(bsearch(&k, items, 12, sizeof items[0], cmp_item) == 0);
  k = -1;
  CHECK(bsearch(&k, items, 12, sizeof items[0], cmp_item) == 0);
  for (i = 0; i < 12; i++) {
    k = i;
    r = bsearch(&k, items, 12, sizeof items[0], cmp_item);
    CHECK(r != 0 && ((struct item *)r)->key == i);
  }
}

static void test_rand(void) {
  int seq1[8], seq2[8], i, any;
  srand(1);
  for (i = 0; i < 8; i++) {
    seq1[i] = rand();
    CHECK(seq1[i] >= 0 && seq1[i] <= RAND_MAX);
  }
  srand(1);
  for (i = 0; i < 8; i++) {
    seq2[i] = rand();
    CHECK(seq1[i] == seq2[i]);
  }
  any = 0;
  for (i = 1; i < 8; i++)
    if (seq1[i] != seq1[0])
      any = 1;
  CHECK(any);
  srand(42);
  CHECK(rand() != seq1[0]);
  CHECK(RAND_MAX == 0x7fffffff);
  {
    int a;
    long b;
    srand(7);
    a = rand();
    srand(7);
    b = random();
    CHECK((long)a == b);
  }
}

static void test_errno_env_assert(void) {
  CHECK(errno == 0 || 1);
  CHECK(ERANGE == 34);
  CHECK(ENOMEM == 12);
  CHECK(EDOM == 33);
  CHECK(getenv("PATH") == 0);
  CHECK(getenv("") == 0);
  assert(1 + 1 == 2);
  assert("nonempty");
}

/* atexit order: handlers run in reverse registration order on exit() */
static int exit_seq[3];
static int exit_count;

static void h1(void) { exit_seq[exit_count++] = 1; }
static void h2(void) { exit_seq[exit_count++] = 2; }
static void h3(void) { exit_seq[exit_count++] = 3; }
static void h_done(void) {
  if (exit_count == 3 && exit_seq[0] == 3 && exit_seq[1] == 2 &&
      exit_seq[2] == 1) {
    printf("c_libc OK (%d checks)\n", checks);
  } else {
    printf("FAIL atexit order\n");
    _Exit(3);
  }
}

int main(void) {
  test_mem();
  test_string();
  test_ctype();
  test_convert();
  test_sort_search();
  test_rand();
  test_errno_env_assert();
  if (failures) {
    printf("c_libc: %d/%d checks failed\n", failures, checks);
    return 1;
  }
  CHECK(atexit(h_done) == 0);
  CHECK(atexit(h1) == 0);
  CHECK(atexit(h2) == 0);
  CHECK(atexit(h3) == 0);
  exit(0);
}
