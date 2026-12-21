/* VSA32 真 SWP（模调度 + 旋转寄存器）综合测试
 *
 * 覆盖：
 *   - 求和循环 sum_swp3（II=1，S=2：1 轮 prologue + kernel + 1 轮 epilogue）
 *   - 点积 dot_swp3 / 加权和 weighted_swp3（II=2，S=2）
 *   - 双累加器 + 双指针 sum2_sep（多个 live-out 旋转值）
 *   - stride=2 指针步长循环 sum_stride2
 *   - 常量 trip count（40）循环 sum_fixed40
 *   - 含 store 的 map 循环 copy_add（SWP 应安全跳过，回退基线）
 * 每个循环都遍历多组长度（含 0..Tmin-1 小 trip count 回退路径与 >=Tmin 的流水路径），
 * 并用 volatile 参考实现（不会被 SWP 选取）对照结果。
 */
int a[128], b[128], w[128], o[128];

__attribute__((noinline)) int sum_swp3(const int *p, int n) {
  int s = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    s += p[i];
  return s;
}

__attribute__((noinline)) int dot_swp3(const int *p, const int *q, int n) {
  int s = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    s += p[i] * q[i];
  return s;
}

__attribute__((noinline)) int weighted_swp3(const int *p, const int *wv, int n) {
  int s = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    s += p[i] * wv[i];
  return s;
}

__attribute__((noinline)) int sum2_sep(const int *p, const int *q, int n,
                                       int *out) {
  int s0 = 3, s1 = -2;
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++) {
    s0 += p[i];
    s1 += q[i];
  }
  out[0] = s0;
  out[1] = s1;
  return s0 * 1000 + s1;
}

__attribute__((noinline)) int sum_stride2(const int *p, int n) {
  int s = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    s += p[i * 2];
  return s;
}

__attribute__((noinline)) int sum_fixed40(const int *p) {
  int s = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < 40; i++)
    s += p[i];
  return s;
}

__attribute__((noinline)) void copy_add(const int *p, const int *q, int *dst,
                                        int n) {
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    dst[i] = p[i] + q[i];
}

/* 参考实现（volatile 强制逐次访存，不会被 SWP/prefetch 改写） */
__attribute__((noinline)) static int ref_sum(const int *p, int n) {
  volatile int s = 0;
  for (int i = 0; i < n; i++)
    s = s + p[i];
  return s;
}

__attribute__((noinline)) static int ref_dot(const int *p, const int *q, int n) {
  volatile int s = 0;
  for (int i = 0; i < n; i++)
    s = s + p[i] * q[i];
  return s;
}

__attribute__((noinline)) static int ref_weighted(const int *p, const int *wv,
                                                   int n) {
  volatile int s = 0;
  for (int i = 0; i < n; i++)
    s = s + p[i] * wv[i];
  return s;
}

__attribute__((noinline)) static int ref_sum2(const int *p, const int *q, int n,
                                               int *e0, int *e1) {
  volatile int s0 = 3, s1 = -2;
  for (int i = 0; i < n; i++) {
    s0 = s0 + p[i];
    s1 = s1 + q[i];
  }
  *e0 = s0;
  *e1 = s1;
  return s0 * 1000 + s1;
}

__attribute__((noinline)) static int ref_stride2(const int *p, int n) {
  volatile int s = 0;
  for (int i = 0; i < n; i++)
    s = s + p[i * 2];
  return s;
}

int main(void) {
  for (int i = 0; i < 128; i++) {
    a[i] = i + 1;
    b[i] = (i & 7) + 1;
    w[i] = (i % 5) + 2;
  }
  static const int lens[] = {0,  1,  2,  3,  4,  5,  6,  7,  8,  9,  15,
                             16, 17, 18, 19, 31, 32, 33, 34, 64, 100};
  int nl = (int)(sizeof(lens) / sizeof(lens[0]));
  for (int k = 0; k < nl; k++) {
    int n = lens[k];
    if (sum_swp3(a, n) != ref_sum(a, n))
      return 1 + k;
    if (dot_swp3(a, b, n) != ref_dot(a, b, n))
      return 40 + k;
    if (weighted_swp3(a, w, n) != ref_weighted(a, w, n))
      return 80 + k;
    int e0 = 0, e1 = 0, o0 = 0, o1 = 0;
    int r2 = sum2_sep(a, b, n, o);
    int re = ref_sum2(a, b, n, &e0, &e1);
    if (r2 != re || o[0] != e0 || o[1] != e1)
      return 120 + k;
    if (sum_stride2(a, n) != ref_stride2(a, n))
      return 160 + k;
    copy_add(a, b, o, n);
    for (int i = 0; i < n; i++)
      if (o[i] != a[i] + b[i])
        return 200 + k;
  }
  if (sum_fixed40(a) != ref_sum(a, 40))
    return 250;
  /* 连续重复调用：验证 ROT 配置/复位不串扰 */
  for (int k = 0; k < 3; k++) {
    if (sum_swp3(a, 33) != ref_sum(a, 33))
      return 251 + k;
    if (dot_swp3(a, b, 20) != ref_dot(a, b, 20))
      return 254 + k;
  }
  return 0;
}
