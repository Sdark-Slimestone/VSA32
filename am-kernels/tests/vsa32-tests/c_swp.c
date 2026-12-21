/* 自动 SWP（ROT）最小可行版 + 自动预取 组合测试：
 * -O1 下 sum_swp 的计数循环应出现：
 *   srwr 8/9/10（ROT_NUM_BASE/SIZE/CUR 配置与复位）、rot 1、
 *   循环携带累加值在旋转局部寄存器 r17(l1)/r18(l2) 之间传递，
 *   同时 LW 被替换为 MOVA 并生成 pfstrm/pfend。 */
int arr[16] = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16};

__attribute__((noinline)) int sum_swp(const int *p, int n) {
  int s = 0;
  for (int i = 0; i < n; i++)
    s += p[i];
  return s;
}

__attribute__((noinline)) int sum_swp_init(const int *p, int n) {
  int s = 5;
  for (int i = 0; i < n; i++)
    s += p[i];
  return s;
}

volatile int vn = 16;

int main(void) {
  int n = vn;
  if (sum_swp(arr, 0) != 0)
    return 1;
  if (sum_swp(arr, 1) != 1)
    return 2;
  if (sum_swp(arr, 3) != 6)
    return 3;
  if (sum_swp(arr, 9) != 45)
    return 4; /* 跨过 8 旋转绕回 */
  if (sum_swp(arr, n) != 136)
    return 5;
  if (sum_swp_init(arr, 0) != 5)
    return 6;
  if (sum_swp_init(arr, 1) != 6)
    return 7;
  if (sum_swp_init(arr, 8) != 41)
    return 8;
  if (sum_swp_init(arr, 16) != 141)
    return 9;
  /* 连续多次调用，验证旋转配置/复位不串扰 */
  if (sum_swp(arr, 5) != 15)
    return 10;
  if (sum_swp_init(arr, 2) != 8)
    return 11;
  return 0;
}
