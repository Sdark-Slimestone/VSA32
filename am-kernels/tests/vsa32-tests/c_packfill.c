/* VSA32 scheduler correctness test: memory alias/order, affine disjointness,
 * call-adjacent scheduling, block merging and if-converted regions. */
#include <stdio.h>
#include <stdint.h>

static int checks;
static int fails;

#define CHECK(cond)                                                            \
  do {                                                                         \
    checks++;                                                                  \
    if (!(cond)) {                                                             \
      printf("FAIL line %d\n", __LINE__);                                      \
      fails++;                                                                 \
    }                                                                          \
  } while (0)

static volatile int g4[4];
static volatile int g_one;
static int g_scalar = 7;

/* Overlapping store->load and store->store must preserve program order even
 * when the scheduler is allowed to pack loads with stores. */
static void store_pair(volatile int *p, volatile int *q) {
  *p = 11;
  *q = 22;
}

static int alias_tests(void) {
  int x, y;
  int stack[8];
  volatile int *p;
  volatile int *q;

  g4[0] = 1;
  x = g4[0];
  g4[0] = 2;
  y = g4[0];
  CHECK(x == 1);
  CHECK(y == 2);

  /* same base pointer, different constant offsets (affine disjointness) */
  stack[0] = 5;
  stack[1] = 6;
  stack[2] = 7;
  p = &stack[0];
  q = p + 1;
  *q = 8;
  CHECK(stack[0] == 5);
  CHECK(stack[1] == 8);
  CHECK(stack[2] == 7);

  /* stack and static globals are distinct objects */
  g_scalar = 31;
  stack[3] = 41;
  CHECK(g_scalar == 31);
  CHECK(stack[3] == 41);

  /* two stores through possibly-aliasing pointers: last store wins */
  g_one = 0;
  store_pair(&g_one, &g_one);
  CHECK(g_one == 22);

  /* read-modify-write with volatile memory */
  g4[1] = 10;
  g4[1] = g4[1] + 5;
  g4[1] = g4[1] * 2;
  CHECK(g4[1] == 30);

  /* overlapping bytes: store byte then load word from same base */
  {
    volatile unsigned char bytes[8];
    volatile uint32_t *w;
    int i;
    for (i = 0; i < 8; i++)
      bytes[i] = (unsigned char)(0xA0 + i);
    w = (volatile uint32_t *)&bytes[0];
    CHECK(*w == 0xA3A2A1A0u);
    bytes[0] = 0x11;
    CHECK(*w == 0xA3A2A111u);
    CHECK(bytes[1] == 0xA1);
  }
  return fails;
}

static int helper(int x) { return x * 3 + 1; }

static int call_tests(void) {
  int a = 1, b = 2, c = 3, d = 4;
  int r1, r2, r3, r4;
  r1 = helper(a);
  r2 = helper(b);
  r3 = helper(c);
  r4 = helper(d);
  CHECK(r1 == 4);
  CHECK(r2 == 7);
  CHECK(r3 == 10);
  CHECK(r4 == 13);
  int s = 0;
  for (int i = 0; i < 6; i++)
    s += helper(i);
  /* sum (3*i+1), i=0..5 = 3*15+6 = 51 */
  CHECK(s == 51);
  return fails;
}

static int switch_test(int x) {
  int r = 0;
  switch (x) {
  case 0:
    r += 1;
    /* fall through */
  case 1:
    r += 2;
    break;
  case 2:
    r += 4;
    break;
  default:
    r = -1;
    break;
  }
  return r;
}

static int loop_test(int n) {
  int s = 0;
  int prev = 0;
  for (int i = 0; i < n; i++) {
    int cur = i * 3 + (i & 1) + prev;
    prev = cur;
    s += cur;
    if ((i & 7) == 5)
      s -= 1;
  }
  return s;
}

static int control_tests(void) {
  CHECK(switch_test(0) == 3);
  CHECK(switch_test(1) == 2);
  CHECK(switch_test(2) == 4);
  CHECK(switch_test(9) == -1);
  int s = 0;
  for (int i = 0; i < 20; i++) {
    int r = loop_test(i);
    int want = 0;
    int prev = 0;
    for (int j = 0; j < i; j++) {
      int cur = j * 3 + (j & 1) + prev;
      prev = cur;
      want += cur;
      if ((j & 7) == 5)
        want -= 1;
    }
    CHECK(r == want);
    s += r;
  }
  CHECK(s != 0);
  return fails;
}

int main(void) {
  int f = 0;
  f += alias_tests();
  f += call_tests();
  f += control_tests();
  if (f == 0 && fails == 0)
    printf("c_packfill OK (%d checks)\n", checks);
  return fails ? 1 : 0;
}
