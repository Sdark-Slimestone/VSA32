/* VSA32 真 SWP 扩展综合测试（倒计数/递增/多形态计数、STORE、l live-in/out 等）
 *
 * 覆盖：
 *   - 递增计数 i<n（步长 1/2）与指针步长循环
 *   - 含 STORE 的循环：填充、读改写（同数组 load/store）、拷贝+运算
 *   - 含 MUL / 多 load 的循环
 *   - l 寄存器 live-in/live-through/live-out 的循环（矩阵内循环形态）
 *   - 常量 trip、双循环串联、小/大 trip 和重复调用（ROT 复位无串扰）
 * 所有循环都与 volatile 参考实现对照；长度含 0..128 多种边界。
 */
int A[256], B[256], C[256];

__attribute__((noinline)) int stride2_up(const int *p, int n) {
  int s = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i += 2)
    s += p[i];
  return s;
}

__attribute__((noinline)) void fill_store(int *d, int n) {
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    d[i] = i;
}

__attribute__((noinline)) void add_const(int *d, int n, int c) {
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    d[i] += c;
}

__attribute__((noinline)) void copy_add(const int *s, int *d, int n) {
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    d[i] = s[i] + 1;
}

__attribute__((noinline)) int dot_lreg(const int *p, const int *q, int n) {
  int s = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    s += p[i] * q[i];
  return s;
}

__attribute__((noinline)) int matmul_cell(const short *a, const short *b, int n) {
  int sum = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    sum += a[i] * b[i * n];
  return sum;
}

__attribute__((noinline)) int const_bound(const int *p) {
  int s = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < 64; i++)
    s += p[i];
  return s;
}

__attribute__((noinline)) int two_loops(const int *p, const int *q, int n) {
  int s = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    s += p[i];
  int t = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    t += q[i];
  return s * 3 + t;
}

__attribute__((noinline)) int lreg_live(const int *p, int n, int k1, int k2,
                                        int k3, int k4, int k5, int k6) {
  int s = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    s += p[i] * k1 + k2;
  return s + k3 + k4 + k5 + k6;
}

/* 参考实现：每轮调用 noinline 函数阻止被 SWP 改写，保证对照独立 */
static volatile int ref_sink;
__attribute__((noinline)) static void ref_touch(int x) { ref_sink = x; }

__attribute__((noinline)) static int ref_stride2(const int *p, int n) {
  volatile int s = 0;
  for (int i = 0; i < n; i += 2) {
    ref_touch(i);
    s = s + p[i];
  }
  return s;
}
__attribute__((noinline)) static int ref_dot(const int *p, const int *q, int n) {
  volatile int s = 0;
  for (int i = 0; i < n; i++) {
    ref_touch(i);
    s = s + p[i] * q[i];
  }
  return s;
}
__attribute__((noinline)) static int ref_const(const int *p) {
  volatile int s = 0;
  for (int i = 0; i < 64; i++) {
    ref_touch(i);
    s = s + p[i];
  }
  return s;
}
__attribute__((noinline)) static int ref_matmul(const short *a, const short *b,
                                                int n) {
  volatile int s = 0;
  for (int i = 0; i < n; i++) {
    ref_touch(i);
    s = s + a[i] * b[i * n];
  }
  return s;
}
__attribute__((noinline)) static int ref_lreg(const int *p, int n, int k1,
                                              int k2) {
  volatile int s = 0;
  for (int i = 0; i < n; i++) {
    ref_touch(i);
    s = s + p[i] * k1 + k2;
  }
  return s;
}
__attribute__((noinline)) static int ref_two(const int *p, const int *q, int n) {
  volatile int s = 0, t = 0;
  for (int i = 0; i < n; i++) {
    ref_touch(i);
    s = s + p[i];
    t = t + q[i];
  }
  return s * 3 + t;
}

int main(void) {
  static short SA[256], SB[256 * 256];
  for (int i = 0; i < 256; i++) {
    A[i] = (i * 7 + 3) & 63;
    B[i] = (i * 5 + 1) & 63;
    C[i] = i;
    SA[i] = (short)i;
  }
  for (int i = 0; i < 256 * 256; i++)
    SB[i] = (short)((i & 15) + 1);

  static const int lens[] = {0,  1,  2,  3,  4,  5,  6,  7,  8,  9,
                             15, 16, 17, 31, 32, 33, 64, 100, 128};
  int nl = (int)(sizeof(lens) / sizeof(lens[0]));
  for (int k = 0; k < nl; k++) {
    int n = lens[k];
    if (stride2_up(A, n) != ref_stride2(A, n))
      return 1 + k;

    for (int i = 0; i < 256; i++)
      C[i] = -1;
    fill_store(C, n);
    for (int i = 0; i < n; i++)
      if (C[i] != i)
        return 30 + k;
    if (n < 256 && C[n] != -1)
      return 60 + k;

    for (int i = 0; i < 256; i++)
      C[i] = i ^ 5;
    add_const(C, n, 9);
    for (int i = 0; i < n; i++)
      if (C[i] != ((i ^ 5) + 9))
        return 90 + k;

    for (int i = 0; i < 256; i++)
      C[i] = -7;
    copy_add(A, C, n);
    for (int i = 0; i < n; i++)
      if (C[i] != A[i] + 1)
        return 120 + k;

    if (dot_lreg(A, B, n) != ref_dot(A, B, n))
      return 150 + k;

    int m = n % 64;
    if (matmul_cell(SA, SB, m) != ref_matmul(SA, SB, m))
      return 180 + k;

    if (const_bound(A) != ref_const(A))
      return 210 + k;

    if (two_loops(A, B, n) != ref_two(A, B, n))
      return 240 + k;

    int lr = lreg_live(A, n, 3, 5, 7, 11, 13, 17);
    int le = ref_lreg(A, n, 3, 5) + 7 + 11 + 13 + 17;
    if (lr != le)
      return 270 + k;
  }
  return 0;
}
