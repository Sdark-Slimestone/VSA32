/* 自动 SWP 扩展：循环携带多个累加值（多对旋转槽 l1/l2、l3/l4）。
 * 每个累加器在循环内只被自己的 ADD 读写一次；循环中有两个 load
 * （分别来自两个数组），SWP 后各自变成 mova（由预取 pass 处理或保
 * 留 load）。出口按旋转后的映射读回每个累加器。 */
int a[16] = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16};
int b[16] = {16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1};

__attribute__((noinline)) int sum2(const int *p, const int *q, int n) {
  int s0 = 0, s1 = 5;
  for (int i = 0; i < n; i++) {
    s0 += p[i];
    s1 += q[i];
  }
  return s0 * 1000 + s1;
}

__attribute__((noinline)) int sum2_init(const int *p, const int *q, int n) {
  int s0 = 7, s1 = -3;
  for (int i = 0; i < n; i++) {
    s0 += p[i];
    s1 += q[i];
  }
  return s0 * 1000 + s1;
}

volatile int vn = 16;

int main(void) {
  int n = vn;
  /* sum2(a,b,9): s0=45, s1=5+(16+15+...+8)=5+108=113 -> 45113 */
  if (sum2(a, b, 9) != 45113)
    return 1;
  if (sum2(a, b, 0) != 5)
    return 2;
  if (sum2(a, b, 16) != 136 * 1000 + (5 + 136))
    return 3;
  /* sum2_init(a,b,4): s0=7+10=17, s1=-3+(16+15+14+13)=55 -> 17055 */
  if (sum2_init(a, b, 4) != 17 * 1000 + 55)
    return 4;
  if (sum2_init(a, b, 0) != 7000 - 3)
    return 5;
  return 0;
}
