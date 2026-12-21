/* 自动预取（APB）：-O1 下 sum_arr 的计数循环应自动变成
 *   preheader: srwr BASE/STRIDE/COUNT/CTRL + pfstrm 0
 *   loop:      mova rX, 0（替换 lw）
 *   exit:      pfend 0
 * 只读数组，步长 4，32-bit 元素，4 字节对齐。 */
int arr[10] = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10};
int arr2[3] = {4, 5, 6};

__attribute__((noinline)) int sum_arr(const int *p, int n) {
  int s = 0;
  for (int i = 0; i < n; i++)
    s += p[i];
  return s;
}

__attribute__((noinline)) int weighted(const int *p, int n) {
  int s = 0;
  for (int i = 0; i < n; i++)
    s += p[i] * (i + 1);
  return s;
}

volatile int vn = 10;

int main(void) {
  int n = vn;
  if (sum_arr(arr, n) != 55)
    return 1;
  if (sum_arr(arr2, 3) != 15)
    return 2;
  if (sum_arr(arr, 1) != 1)
    return 3;
  if (sum_arr(arr, 0) != 0)
    return 4;
  if (weighted(arr, 4) != 1 + 4 + 9 + 16)
    return 5;
  return 0;
}
