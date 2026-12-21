/* VSA32 v0.8 虚拟窗口测试：任意深度递归（超过 7 个物理用户窗）。
 * 覆盖：
 *  - fib 树递归；
 *  - 线性递归 depth>20，带局部数组/局部标量跨递归调用保持；
 *  - 互递归；
 *  - 返回路径多次进出虚拟模式（native<->virtual 切换）。
 * 两仿真器 exit 0；cycles 一致；深度超过物理窗时由 crt0 的 _vwin_trap 处理。 */

__attribute__((noinline)) int fib(int n) {
  if (n < 2)
    return n;
  return fib(n - 1) + fib(n - 2);
}

__attribute__((noinline)) int rec_linear(int n) {
  int local_scalar = n * 3 + 1;
  int arr[4];
  arr[0] = n;
  arr[1] = n + 1;
  arr[2] = n + 2;
  arr[3] = n + 3;
  if (n <= 0)
    return 0;
  int r = rec_linear(n - 1);
  return r + arr[n & 3] + local_scalar;
}

__attribute__((noinline)) int mrec_a(int n);
__attribute__((noinline)) int mrec_b(int n);

__attribute__((noinline)) int mrec_a(int n) {
  if (n <= 0)
    return 0;
  int t = mrec_b(n - 1);
  return t + 1;
}

__attribute__((noinline)) int mrec_b(int n) {
  if (n <= 0)
    return 0;
  int t = mrec_a(n - 1);
  return t + 2;
}

volatile int vdepth = 40;

int main(void) {
  if (fib(10) != 55)
    return 1;
  if (fib(12) != 144)
    return 2;

  int d = vdepth; /* 40: 远超物理用户窗深度 */
  int expect = 0;
  for (int i = 1; i <= d; i++)
    expect += (i & 3) + i + (i * 3 + 1);
  if (rec_linear(d) != expect)
    return 3;
  if (rec_linear(0) != 0)
    return 4;
  if (rec_linear(1) != 1 + 1 + 4)
    return 5;

  /* mrec_a(16): 每次 a->b 加 1，b->a 加 2；8 对 => 24 (n 逐层减到 0 时恰好 8 对) */
  if (mrec_a(16) != 24)
    return 6;
  if (mrec_b(24) != 12 * 3)
    return 7;
  if (mrec_a(0) != 0 || mrec_b(0) != 0)
    return 8;

  /* 反复在原生/虚拟边界往返 */
  int e12 = 0;
  for (int i = 1; i <= 12; i++)
    e12 += (i & 3) + i + (i * 3 + 1);
  for (int k = 0; k < 8; k++) {
    if (rec_linear(12) != e12)
      return 9;
    if (fib(7) != 13)
      return 10;
  }
  return 0;
}
