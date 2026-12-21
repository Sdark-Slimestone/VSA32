#include <stdio.h>
#define N 4096
static int A[N], B[N], C[N], D[N], E[N], F[N];
volatile int vn = N;

__attribute__((noinline)) static void init(void) {
  for (int i = 0; i < N; i++) {
    A[i] = (i * 7 + 3) & 255; B[i] = (i * 11 + 5) & 255;
    C[i] = (i * 13 + 7) & 255; D[i] = (i * 17 + 9) & 255;
  }
}

__attribute__((noinline)) static void sum4store(const int *a, const int *b,
                                                const int *c, const int *d,
                                                int *e, int n) {
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    e[i] = a[i] + b[i] + c[i] + d[i];
}

__attribute__((noinline)) static void mul2store(const int *a, const int *b,
                                                const int *c, const int *d,
                                                int *e, int n) {
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    e[i] = a[i] * b[i] + c[i] * d[i];
}

__attribute__((noinline)) static int sum4(const int *a, const int *b,
                                          const int *c, const int *d, int n) {
  int s = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    s += a[i] + b[i] + c[i] + d[i];
  return s;
}

int main(void) {
  init();
  sum4store(A, B, C, D, E, vn);
  mul2store(A, B, C, D, F, vn);
  int s = sum4(A, B, C, D, vn);
  printf("%d %d %d %d\n", E[0], F[0], s, E[N-1]);
  return 0;
}
