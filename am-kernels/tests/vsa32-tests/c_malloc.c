/* VSA32 libc test: malloc/free/realloc/calloc — alignment, reuse, content
 * preservation, growth/shrink, coalescing, exhaustion, heavy mixed stress. */
#include <errno.h>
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

static void fill(unsigned char *p, size_t n, unsigned seed) {
  size_t i;
  for (i = 0; i < n; i++)
    p[i] = (unsigned char)(seed + i * 7u + (i >> 3));
}

static int verify(const unsigned char *p, size_t n, unsigned seed) {
  size_t i;
  for (i = 0; i < n; i++) {
    if (p[i] != (unsigned char)(seed + i * 7u + (i >> 3)))
      return 0;
  }
  return 1;
}

static void test_basic(void) {
  unsigned char *p, *q, *r;
  void *z;
  size_t sz;
  int i;

  z = malloc(0);
  free(z); /* may be NULL or a unique pointer */
  free(0);

  for (i = 0; i < 64; i++) {
    sz = (size_t)i + 1u;
    p = (unsigned char *)malloc(sz);
    CHECK(p != 0);
    if (!p)
      continue;
    CHECK(((uintptr_t)p & 15u) == 0);
    fill(p, sz, (unsigned)i + 3u);
    CHECK(verify(p, sz, (unsigned)i + 3u));
    free(p);
  }

  p = (unsigned char *)malloc(100);
  q = (unsigned char *)malloc(200);
  CHECK(p != 0 && q != 0);
  CHECK(((uintptr_t)p & 15u) == 0 && ((uintptr_t)q & 15u) == 0);
  fill(p, 100, 1);
  fill(q, 200, 2);
  CHECK(verify(p, 100, 1));
  CHECK(verify(q, 200, 2));
  free(p);
  r = (unsigned char *)malloc(100);
  CHECK(r != 0 && ((uintptr_t)r & 15u) == 0);
  if (r)
    fill(r, 100, 3);
  CHECK(verify(q, 200, 2));
  CHECK(r != 0 && verify(r, 100, 3));
  free(q);
  free(r);

  /* calloc: zero-initialised, overflow safe */
  p = (unsigned char *)calloc(100, 4);
  CHECK(p != 0 && ((uintptr_t)p & 15u) == 0);
  if (p) {
    int allzero = 1;
    for (i = 0; i < 400; i++)
      if (p[i] != 0)
        allzero = 0;
    CHECK(allzero);
    fill(p, 400, 9);
  }
  CHECK(p != 0 && verify(p, 400, 9));
  free(p);
  errno = 0;
  z = calloc(0xffffffffu, 2u);
  CHECK(z == 0);
  CHECK(errno == ENOMEM);
  z = calloc(0, 10);
  free(z);
  z = calloc(10, 0);
  free(z);

  /* realloc basics */
  p = (unsigned char *)realloc(0, 50);
  CHECK(p != 0 && ((uintptr_t)p & 15u) == 0);
  if (p)
    fill(p, 50, 21);
  q = (unsigned char *)realloc(p, 4000);
  CHECK(q != 0 && ((uintptr_t)q & 15u) == 0);
  if (q) {
    CHECK(verify(q, 50, 21));
    fill(q + 50, 3950, 22);
    CHECK(verify(q + 50, 3950, 22));
  }
  r = (unsigned char *)realloc(q, 16);
  CHECK(r != 0 && ((uintptr_t)r & 15u) == 0);
  if (r)
    CHECK(verify(r, 16, 21));
  r = (unsigned char *)realloc(r, 16);
  CHECK(r != 0 && verify(r, 16, 21));
  /* failed realloc must leave the old block intact */
  q = (unsigned char *)realloc(r, 0x7ffffff0u);
  CHECK(q == 0);
  if (q == 0) {
    CHECK(verify(r, 16, 21));
    free(r);
  } else {
    free(q);
  }
  /* realloc(p, 0) frees and returns NULL */
  p = (unsigned char *)malloc(32);
  CHECK(p != 0);
  if (p)
    fill(p, 32, 5);
  CHECK(realloc(p, 0) == 0);

  errno = 0;
  CHECK(malloc(64u * 1024u * 1024u) == 0);
  CHECK(errno == ENOMEM);
}

static void test_exhaust_coalesce(void) {
  const size_t CH = 1024u * 1024u;
  void *ptrs[64];
  int n = 0, i, allfree;
  void *big;

  while (n < 64) {
    void *p = malloc(CH);
    if (!p)
      break;
    CHECK(((uintptr_t)p & 15u) == 0);
    memset(p, n & 0xff, 64);
    ptrs[n++] = p;
  }
  CHECK(n >= 16 && n <= 64);
  CHECK(malloc(2u * CH) == 0);
  /* scatter free some to fragment, then free everything */
  for (i = 0; i < n; i += 2)
    free(ptrs[i]);
  for (i = 1; i < n; i += 2)
    free(ptrs[i]);
  /* all 1 MiB blocks must have coalesced: a 16 MiB allocation succeeds */
  big = malloc(16u * CH);
  CHECK(big != 0);
  if (big) {
    memset(big, 0x5A, 1024);
    CHECK(((unsigned char *)big)[0] == 0x5A);
    CHECK(((unsigned char *)big)[1023] == 0x5A);
    free(big);
  }
  /* allocate/free/reuse pattern across the whole heap */
  allfree = 1;
  {
    int got = 0;
    for (i = 0; i < 15; i++) {
      ptrs[i] = malloc(2u * CH);
      if (!ptrs[i]) {
        allfree = 0;
        break;
      }
      memset(ptrs[i], i, 32);
      got++;
    }
    CHECK(allfree);
    for (i = 0; i < got; i++)
      free(ptrs[i]);
  }
  big = malloc(30u * CH);
  CHECK(big != 0);
  free(big);
}

static void test_fragmentation(void) {
  /* Fill most of the heap with small blocks, free every other block, then
   * check that coalescing and first-fit keep working. */
  const size_t CH = 64u * 1024u;
  void *ptrs[64];
  int n = 0, i;
  while (n < 64) {
    void *p = malloc(CH - 16);
    if (!p)
      break;
    memset(p, n, 16);
    ptrs[n++] = p;
  }
  CHECK(n >= 8);
  for (i = 0; i < n; i += 2)
    free(ptrs[i]);
  for (i = 1; i < n; i += 2)
    free(ptrs[i]);
  /* after freeing all, one large allocation must succeed */
  {
    void *big = malloc(8u * 1024u * 1024u);
    CHECK(big != 0);
    free(big);
  }
}

static unsigned rng_state = 20261219u;
static unsigned rnd(void) {
  rng_state = rng_state * 1103515245u + 12345u;
  return (rng_state >> 16) & 0x7fffu;
}

static void test_mixed_stress(void) {
  void *slot[32];
  size_t sz[32];
  unsigned seed[32];
  int i, k;

  for (i = 0; i < 32; i++) {
    slot[i] = 0;
    sz[i] = 0;
    seed[i] = 0;
  }
  for (k = 0; k < 200; k++) {
    int s = (int)(rnd() % 32u);
    unsigned op = rnd() % 10u;
    if (!slot[s]) {
      size_t n = 8u + (rnd() % 300u);
      void *p = malloc(n);
      CHECK(p != 0);
      if (!p)
        continue;
      CHECK(((uintptr_t)p & 15u) == 0);
      slot[s] = p;
      sz[s] = n;
      seed[s] = (unsigned)k + 1u;
      fill((unsigned char *)p, n, seed[s]);
    } else if (op < 5u) {
      /* verify and free */
      CHECK(verify((unsigned char *)slot[s], sz[s], seed[s]));
      free(slot[s]);
      slot[s] = 0;
    } else if (op < 8u) {
      /* grow or shrink, preserving the common prefix */
      size_t n = 8u + (rnd() % 500u);
      size_t old = sz[s];
      size_t keep = old < n ? old : n;
      void *p;
      CHECK(verify((unsigned char *)slot[s], old, seed[s]));
      p = realloc(slot[s], n);
      CHECK(p != 0);
      if (!p)
        continue;
      CHECK(((uintptr_t)p & 15u) == 0);
      CHECK(verify((unsigned char *)p, keep, seed[s]));
      slot[s] = p;
      sz[s] = n;
      fill((unsigned char *)p, n, seed[s]);
    } else {
      /* write again at the same size */
      CHECK(verify((unsigned char *)slot[s], sz[s], seed[s]));
      seed[s]++;
      fill((unsigned char *)slot[s], sz[s], seed[s]);
    }
  }
  for (i = 0; i < 32; i++) {
    if (slot[i]) {
      CHECK(verify((unsigned char *)slot[i], sz[i], seed[i]));
      free(slot[i]);
      slot[i] = 0;
    }
  }
  /* heap must be fully reusable again */
  {
    void *p = malloc(16u * 1024u * 1024u);
    CHECK(p != 0);
    free(p);
  }
}

int main(void) {
  test_basic();
  test_exhaust_coalesce();
  test_fragmentation();
  test_mixed_stress();
  if (failures) {
    printf("c_malloc: %d/%d checks failed\n", failures, checks);
    return 1;
  }
  printf("c_malloc OK (%d checks)\n", checks);
  return 0;
}
