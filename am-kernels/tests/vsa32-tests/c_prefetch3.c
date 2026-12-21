/* 自动预取扩展：循环内 2 条 load（两个数组各一条流）。
 * -O1 下 sum2_stream 的循环应自动变成：
 *   preheader: 两套 SRWR（v0.10 映射：area 0 的 64..67、area 1 的 68..71）+ pfstrm 0 / pfstrm 1
 *   loop:      两条 LW 分别换成 mova rX, 0 与 mova rY, 1（同包，占两条 X 车道）
 *   exit:      pfend 0 与 pfend 1
 * 写法让 p[i]+q[i] 的两个 load 结果同时活跃，RA 分配不同 rd，便于两条 MOVA
 * 同包；要求两条流的 base/stride/count/ctrl 各自正确，两仿真器 exit 0。 */
int a[16] = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16};
int b[16] = {16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1};

__attribute__((noinline)) int sum2_stream(const int *p, const int *q, int n) {
  int s = 0;
  for (int i = 0; i < n; i++)
    s += p[i] + q[i];
  return s;
}

volatile int vn = 16;

int main(void) {
  int n = vn;
  if (sum2_stream(a, b, n) != 272)
    return 1;
  if (sum2_stream(a, b, 0) != 0)
    return 2;
  if (sum2_stream(a, b, 5) != 85)
    return 3;
  if (sum2_stream(a, b, 1) != 17)
    return 4;
  return 0;
}
