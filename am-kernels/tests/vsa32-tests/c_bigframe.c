/* 大栈帧：局部数组 >2KB（偏移超出 12 位 imm），
 * eliminateFrameIndex 必须 scavenge 寄存器物化远偏移。
 * -O1 下 sum_big / touch_big 的栈访问偏移都超过 2047。 */
__attribute__((noinline)) int sum_big(int n) {
  int a[700]; /* 2800 字节 */
  for (int i = 0; i < 700; i++)
    a[i] = i * 3 + n;
  int s = 0;
  for (int i = 699; i >= 0; i--)
    s += a[i];
  return s;
}

__attribute__((noinline)) int mix_big(int n) {
  char pad[16];
  int b[600]; /* 2400 字节 */
  for (int i = 0; i < 600; i++)
    b[i] = i ^ n;
  int s = 0;
  for (int i = 0; i < 16; i++)
    pad[i] = (char)(i + n);
  for (int i = 0; i < 16; i++)
    s += pad[i];
  for (int i = 599; i >= 0; i -= 3)
    s += b[i];
  return s;
}

volatile int vn = 5;

int main(void) {
  int n = vn;
  /* sum_big: sum_{i=0..699} (3i + n) = 3*699*700/2 + 700*n = 733950 + 3500 = 737450 */
  if (sum_big(n) != 737450)
    return 1;
  if (sum_big(0) != 733950)
    return 2;
  /* mix_big: pad sum = sum_{i=0..15}(i+n) = 120 + 16n = 200;
   * b[i]=i^n, i=599,596,...,2 -> sum */
  int expect = 200;
  for (int i = 599; i >= 0; i -= 3)
    expect += (i ^ n);
  if (mix_big(n) != expect)
    return 3;
  return 0;
}
