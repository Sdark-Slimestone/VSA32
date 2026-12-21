/* 自动预取扩展：
 * - 多个循环的函数（area 0,1,... 轮换）
 * - 1/2/4 字节元素（ctrl 宽度 0/1/2，有符号用 mova ...,1）
 * - 不同 stride（p[2*i] 等），要求 stride 对齐元素宽度
 * - 指针递增形态（addi/add 常量） */
int i32a[8] = {1, 2, 3, 4, 5, 6, 7, 8};
int i32b[8] = {10, 20, 30, 40, 50, 60, 70, 80};
unsigned char u8a[8] = {1, 2, 3, 4, 5, 6, 7, 8};
signed char i8a[8] = {-1, -2, -3, -4, 5, 6, 7, 8};
unsigned short u16a[8] = {1, 2, 3, 4, 5, 6, 7, 8};
short i16a[8] = {-1, -2, -3, -4, 5, 6, 7, 8};

__attribute__((noinline)) int sum_two(const int *a, const int *b, int n) {
  int s = 0;
  for (int i = 0; i < n; i++)
    s += a[i];
  for (int i = 0; i < n; i++)
    s += b[i];
  return s;
}

__attribute__((noinline)) int sum_u8(const unsigned char *p, int n) {
  int s = 0;
  for (int i = 0; i < n; i++)
    s += p[i];
  return s;
}

__attribute__((noinline)) int sum_i8(const signed char *p, int n) {
  int s = 0;
  for (int i = 0; i < n; i++)
    s += p[i];
  return s;
}

__attribute__((noinline)) int sum_u16(const unsigned short *p, int n) {
  int s = 0;
  for (int i = 0; i < n; i++)
    s += p[i];
  return s;
}

__attribute__((noinline)) int sum_i16(const short *p, int n) {
  int s = 0;
  for (int i = 0; i < n; i++)
    s += p[i];
  return s;
}

__attribute__((noinline)) int sum_stride2(const int *p, int n) {
  int s = 0;
  for (int i = 0; i < n; i++)
    s += p[2 * i];
  return s;
}

__attribute__((noinline)) int sum_three(const int *a, const int *b, int n) {
  int s = 0;
  for (int i = 0; i < n; i++)
    s += a[i];
  for (int i = 0; i < n; i++)
    s += b[i];
  for (int i = 0; i < n; i++)
    s += a[i];
  return s;
}

volatile int vn = 8;

int main(void) {
  int n = vn;
  if (sum_two(i32a, i32b, n) != 36 + 360)
    return 1;
  if (sum_two(i32a, i32b, 0) != 0)
    return 2;
  if (sum_u8(u8a, n) != 36)
    return 3;
  if (sum_i8(i8a, n) != -10 + 26)
    return 4;
  if (sum_u16(u16a, n) != 36)
    return 5;
  if (sum_i16(i16a, n) != -10 + 26)
    return 6;
  if (sum_stride2(i32a, 4) != 1 + 3 + 5 + 7)
    return 7;
  if (sum_three(i32a, i32b, n) != 36 + 360 + 36)
    return 8;
  return 0;
}
