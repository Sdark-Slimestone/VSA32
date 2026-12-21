/* Single-arm (one-sided) if-conversion profitability test.
 * Small arms inside loops (<= 3 real instructions) are predicated with
 * `? p` guards (skip keeps the old value); large arms and cold single-arm
 * ifs keep their branches.  Correctness only: every path is checked. */
#include <stddef.h>

volatile int vc = 1, vx = 11, vy = 5;
static int arr[32], ref[32];

__attribute__((noinline)) void one_store(int c, int *p, int v) {
  if (c)
    p[0] = v;
}

__attribute__((noinline)) void one_add(int c, int *p, int v) {
  if (c)
    p[0] += v;
}

__attribute__((noinline)) void one_two(int c, int *p, int v) {
  if (c) {
    p[0] = v;
    p[1] = v + 1;
  }
}

__attribute__((noinline)) int one_div(int c, int x, int y) {
  if (c)
    x = x / (y | 1);
  return x;
}

__attribute__((noinline)) int one_big(int c, int *p, int v) {
  int r = v;
  if (c) {
    r = r * 3 + v;
    r ^= r >> 3;
    r += v * 5;
    r -= 7;
    r ^= r << 1;
    p[0] = r;
  }
  p[1] = r;
  return r;
}

__attribute__((noinline)) void loop_single(int n, int *p, int v) {
  for (int i = 0; i < n; i++) {
    int k = i & 3;
    if (p[k] != 0)
      p[k] = v + i;
    if (p[(k + 1) & 3] > 0)
      p[(k + 2) & 3] += v;
    if ((p[k] & 1) && (i < n - 1))
      p[(k + 3) & 3] ^= 5;
  }
}

__attribute__((noinline)) void loop_condtree(int n, int *p, int v) {
  for (int i = 0; i < n; i++) {
    int k = i & 3;
    if ((i & 1) && (p[k] != 0))
      p[(k + 1) & 3] = v + i;
  }
}

int main(void) {
  int i;
  unsigned s = 0, ref_s = 0;

  /* loop with 1-3 instruction single-arm ifs (store / load-add-store) */
  for (i = 0; i < 32; i++) {
    arr[i] = i * 3 + 1;
    ref[i] = i * 3 + 1;
  }
  for (i = 0; i < 96; i++) {
    int k = i & 31;
    if (i & 1)
      arr[k] = i * 7;
    if ((i & 4) == 0)
      arr[k] += 100;
    if (((i >> 2) & 3) == 1) {
      arr[k] ^= 5;
      arr[(k + 7) & 31] += 2;
    }
    if (i & 1)
      ref[k] = i * 7;
    if ((i & 4) == 0)
      ref[k] += 100;
    if (((i >> 2) & 3) == 1) {
      ref[k] ^= 5;
      ref[(k + 7) & 31] += 2;
    }
  }
  for (i = 0; i < 32; i++)
    if (arr[i] != ref[i])
      return 1;

  /* condition-tree single-arm ifs (&& / ||) in a loop */
  for (i = 0; i < 64; i++) {
    int k = (i * 5) & 31;
    if ((i & 1) && (i < 40))
      arr[k] += 3;
    if (((i & 6) == 2) || (i == 7))
      arr[(k + 1) & 31] ^= 4;
    if ((i & 1) && (i < 40))
      ref[k] += 3;
    if (((i & 6) == 2) || (i == 7))
      ref[(k + 1) & 31] ^= 4;
  }
  for (i = 0; i < 32; i++)
    if (arr[i] != ref[i])
      return 2;

  /* noinline helpers: guard keeps old value when condition is false */
  {
    int p[2];
    p[0] = 10;
    p[1] = 20;
    one_store(vc & 1, p, 33);
    if (p[0] != 33)
      return 3;
    one_store(0, p, 44);
    if (p[0] != 33)
      return 4;
    one_add(0, p, 7);
    if (p[0] != 33)
      return 5;
    one_add(1, p, 7);
    if (p[0] != 40)
      return 6;
    p[0] = 0;
    one_two(0, p, 9);
    if (p[0] != 0 || p[1] != 20)
      return 7;
    one_two(1, p, 9);
    if (p[0] != 9 || p[1] != 10)
      return 8;
    if (one_div(0, 100, 3) != 100)
      return 9;
    if (one_div(1, 100, 3) != 100 / 3)
      return 10;
  }

  /* loop-local single-arm ifs: 2-instruction load/store arm is predicated,
   * 3+ instruction arms (address math inside the arm) stay branches */
  {
    int a[4] = {0, 1, 2, 3};
    int b[4] = {5, 0, 9, 2};
    loop_single(20, a, 7);
    if (a[0] != 30 || a[1] != 36 || a[2] != 25 || a[3] != 26)
      return 13;
    loop_single(13, b, 3);
    if (b[0] != 15 || b[1] != 12 || b[2] != 16 || b[3] != 14)
      return 14;
  }
  {
    int a[4] = {0, 1, 2, 3};
    int b[4] = {5, 0, 9, 2};
    loop_condtree(17, a, 7);
    if (a[0] != 22 || a[1] != 1 || a[2] != 20 || a[3] != 3)
      return 15;
    loop_condtree(17, b, 3);
    if (b[0] != 18 || b[1] != 0 || b[2] != 9 || b[3] != 2)
      return 16;
  }

  /* large single-arm (stays a branch) and a cold single-arm outside loops */
  {
    int p[2];
    int r1, r0, q0, t = 0;
    p[0] = 0;
    p[1] = 0;
    r1 = one_big(1, p, vx);
    q0 = p[0];
    r0 = one_big(0, p, vx);
    if (p[0] != q0 || p[1] != r0)
      return 11;
    (void)r1;
    if (vx > vy)
      t = vx - vy;
    else
      t = vy - vx;
    s += (unsigned)t;
    ref_s += (unsigned)(vx > vy ? vx - vy : vy - vx);
    if (s != ref_s)
      return 12;
  }
  return 0;
}
