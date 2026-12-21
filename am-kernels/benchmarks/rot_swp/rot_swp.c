#include <stdio.h>
#include <stdint.h>

#define N 4096
static int A[N], B[N], C[N], D[N], E[N];

__attribute__((noinline)) static void init(void) {
  for (int i = 0; i < N; i++) {
    A[i] = (i * 7 + 3) & 255;
    B[i] = (i * 11 + 5) & 255;
    C[i] = (i * 13 + 7) & 255;
    D[i] = (i * 17 + 9) & 255;
  }
}

__attribute__((noinline)) static void bigloop(void) {
#pragma clang loop unroll(disable)
  for (int i = 0; i < N; i++) {
    int a = A[i], b = B[i], c = C[i], d = D[i];
    int x0 = a * 3 + b * 5 + c * 7 + d * 11;
    int x1 = (a ^ b) + (c & d) + ((a | b) << 1);
    int x2 = (a >> 2) + (b << 3) + (c >> 1) + (d << 2);
    int x3 = (x0 + x1) * (x2 - x0);
    int x4 = (x0 ^ x2) + (x1 - x3) * 3;
    int x5 = (x1 + x3) * 5 - (x2 + x4);
    int x6 = (x0 + x4) * 7 + (x1 ^ x5);
    int x7 = (x2 + x5) * 11 - (x3 + x6);
    E[i] = x3 + x4 + x5 + x6 + x7 + x0 + x1 + x2;
  }
}

__attribute__((noinline)) static int dotloop(void) {
  int s = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < N; i++)
    s += A[i] * B[i] + C[i] * D[i];
  return s;
}

int main(void) {
  init();
  bigloop();
  int s = dotloop();
  printf("E[0]=%d E[4095]=%d s=%d\n", E[0], E[N - 1], s);
  return 0;
}
