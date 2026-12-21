#include <stdint.h>
#include <stdio.h>
#ifdef MANUAL_PF
#include "vsa.h"
#endif

#define N 64
static int A[N][N];
static int B[N][N];
static int C[N][N];

__attribute__((noinline)) static void init(void) {
  for (int i = 0; i < N; i++)
    for (int j = 0; j < N; j++) {
      A[i][j] = ((i * 37 + j * 13) % 101) - 50;
      B[i][j] = ((i * 17 + j * 29) % 97) - 48;
      C[i][j] = 0;
    }
}

__attribute__((noinline)) static int mul_plain(void) {
  int sum = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < N; i++)
#pragma clang loop unroll(disable)
    for (int j = 0; j < N; j++) {
      int s = 0;
#pragma clang loop unroll(disable)
      for (int k = 0; k < N; k++)
        s += A[i][k] * B[k][j];
      C[i][j] = s;
      sum += s;
    }
  return sum;
}

#ifdef MANUAL_PF
__attribute__((noinline)) static int mul_pf(void) {
  int sum = 0;
  /* area 0: A row (stride 4, count N, 4-byte)
     area 1: B column (stride N*4, count N, 4-byte) */
  vsa_srwr(64 + 4 * 0 + 1, 4);
  vsa_srwr(64 + 4 * 0 + 2, N);
  vsa_srwr(64 + 4 * 0 + 3, 2);
  vsa_srwr(64 + 4 * 1 + 1, N * 4);
  vsa_srwr(64 + 4 * 1 + 2, N);
  vsa_srwr(64 + 4 * 1 + 3, 2);
  for (int i = 0; i < N; i++) {
    vsa_srwr(64 + 4 * 0 + 0, (int)&A[i][0]);
    for (int j = 0; j < N; j++) {
      vsa_srwr(64 + 4 * 1 + 0, (int)&B[0][j]);
      vsa_pfstrm(0);
      vsa_pfstrm(1);
      int s = 0;
#pragma clang loop unroll(disable)
      for (int k = 0; k < N; k++) {
        int av = vsa_mova(0);
        int bv = vsa_mova(1);
        s += av * bv;
      }
      vsa_pfend(0);
      vsa_pfend(1);
      C[i][j] = s;
      sum += s;
    }
  }
  return sum;
}
#endif

int main(void) {
  init();
#ifdef MANUAL_PF
  int sum = mul_pf();
#else
  int sum = mul_plain();
#endif
  printf("sum=%d C[0][0]=%d C[63][63]=%d\n", sum, C[0][0], C[63][63]);
  return 0;
}
