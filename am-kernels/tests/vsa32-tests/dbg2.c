int i32a[8] = {1, 2, 3, 4, 5, 6, 7, 8};
int i32b[8] = {10, 20, 30, 40, 50, 60, 70, 80};
unsigned char u8a[8] = {1, 2, 3, 4, 5, 6, 7, 8};
signed char i8a[8] = {-1, -2, -3, -4, 5, 6, 7, 8};
unsigned short u16a[8] = {1, 2, 3, 4, 5, 6, 7, 8};
short i16a[8] = {-1, -2, -3, -4, 5, 6, 7, 8};
__attribute__((noinline)) int sum_two(const int *a, const int *b, int n) {
  int s = 0;
  for (int i = 0; i < n; i++) s += a[i];
  for (int i = 0; i < n; i++) s += b[i];
  return s;
}
__attribute__((noinline)) int sum_u8(const unsigned char *p, int n) { int s = 0; for (int i = 0; i < n; i++) s += p[i]; return s; }
__attribute__((noinline)) int sum_i8(const signed char *p, int n) { int s = 0; for (int i = 0; i < n; i++) s += p[i]; return s; }
__attribute__((noinline)) int sum_u16(const unsigned short *p, int n) { int s = 0; for (int i = 0; i < n; i++) s += p[i]; return s; }
__attribute__((noinline)) int sum_i16(const short *p, int n) { int s = 0; for (int i = 0; i < n; i++) s += p[i]; return s; }
__attribute__((noinline)) int sum_stride2(const int *p, int n) { int s = 0; for (int i = 0; i < n; i++) s += p[2 * i]; return s; }
__attribute__((noinline)) int sum_three(const int *a, const int *b, int n) {
  int s = 0;
  for (int i = 0; i < n; i++) s += a[i];
  for (int i = 0; i < n; i++) s += b[i];
  for (int i = 0; i < n; i++) s += a[i];
  return s;
}
volatile int vn = 8;
int o1,o2,o3,o4,o5,o6,o7,o8;
int main(void) {
  int n = vn;
  o1 = sum_two(i32a, i32b, n);
  o2 = sum_u8(u8a, n);
  o3 = sum_i8(i8a, n);
  o4 = sum_u16(u16a, n);
  o5 = sum_i16(i16a, n);
  o6 = sum_stride2(i32a, 4);
  o7 = sum_three(i32a, i32b, n);
  o8 = sum_two(i32a, i32b, 0);
  return 0;
}
