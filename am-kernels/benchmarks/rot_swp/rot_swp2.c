#include <stdio.h>
#include <stdint.h>

#define N 4096
static int A[N], B[N], C[N], D[N], E[N];
volatile int vn = N;

__attribute__((noinline)) static void init(void) {
  for (int i = 0; i < N; i++) {
    A[i] = (i * 7 + 3) & 255;
    B[i] = (i * 11 + 5) & 255;
    C[i] = (i * 13 + 7) & 255;
    D[i] = (i * 17 + 9) & 255;
  }
}

__attribute__((noinline)) static void bigloop(const int *a, const int *b,
                                               const int *c, const int *d,
                                               int *e, int n) {
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++) {
    int x0 = a[i] * 3 + b[i] * 5 + c[i] * 7 + d[i] * 11;
    int x1 = (a[i] ^ b[i]) + (c[i] & d[i]) + ((a[i] | b[i]) << 1);
    int x2 = (a[i] >> 2) + (b[i] << 3) + (c[i] >> 1) + (d[i] << 2);
    int x3 = (x0 + x1) * (x2 - x0);
    int x4 = (x0 ^ x2) + (x1 - x3) * 3;
    int x5 = (x1 + x3) * 5 - (x2 + x4);
    int x6 = (x0 + x4) * 7 + (x1 ^ x5);
    int x7 = (x2 + x5) * 11 - (x3 + x6);
    e[i] = x3 + x4 + x5 + x6 + x7 + x0 + x1 + x2;
  }
}

__attribute__((noinline)) static int dotloop(const int *a, const int *b,
                                              const int *c, const int *d,
                                              int n) {
  int s = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    s += a[i] * b[i] + c[i] * d[i];
  return s;
}

__attribute__((noinline)) static int simpleloop(const int *a, int n) {
  int s = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    s += a[i];
  return s;
}

int main(void) {
  init();
  bigloop(A, B, C, D, E, vn);
  int s = dotloop(A, B, C, D, vn);
  s += simpleloop(A, vn);
  printf("E[0]=%d E[4095]=%d s=%d\n", E[0], E[N - 1], s);
  return 0;
}
