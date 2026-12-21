/* 自动预取 v0.10 综合测试：
 *   1. 单个循环内 4 条 load -> 4 个独立 area（0..3；配置 SREG 64+4a+k）
 *   2. 单函数 36 个可预取循环 -> area 0..31 轮转并回绕到 0..3（全部正确）
 *   3. 2D 行向 / 列向内层循环（外层体块旁路到内层 Exit 的 preheader 形态）
 *   4. 2 字节（有符号 short -> MOVA_SX）与 4 字节混合宽度
 *   5. 手写 APB 边界：area 31 与 area 9 同时活跃、8-bit SREG 188..191/223
 *      （旧映射 64+8a 已废弃；area 0 = 64..67 保持）
 * 结果全部与参考值比对；退出码 0 = pass，非 0 = 失败项。
 */
#include "vsa.h"

static int big[1024];
static int a4[64], b4[64], c4[64], d4[64];
static short h4[64];
static int mat[4][8];

volatile int vm = 4;

__attribute__((noinline)) int sum4(const int *a, const int *b, const int *c,
                                   const int *d, int n) {
  int s = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    s += a[i] + b[i] + c[i] + d[i];
  return s;
}

__attribute__((noinline)) int mixed_sum(const short *h, const int *w, int n) {
  int s = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    s += h[i] + w[i];
  return s;
}

__attribute__((noinline)) int sum_many(const int *p0, int n) {
  int s = 0;
#define LOOP(K) do { \
    const int *p = p0 + (K) * 8; \
    _Pragma("clang loop unroll(disable)") \
    for (int j = 0; j < n; j++) s += p[j]; \
  } while (0)
  LOOP(0); LOOP(1); LOOP(2); LOOP(3); LOOP(4); LOOP(5); LOOP(6); LOOP(7);
  LOOP(8); LOOP(9); LOOP(10); LOOP(11); LOOP(12); LOOP(13); LOOP(14); LOOP(15);
  LOOP(16); LOOP(17); LOOP(18); LOOP(19); LOOP(20); LOOP(21); LOOP(22); LOOP(23);
  LOOP(24); LOOP(25); LOOP(26); LOOP(27); LOOP(28); LOOP(29); LOOP(30); LOOP(31);
  LOOP(32); LOOP(33); LOOP(34); LOOP(35);
#undef LOOP
  return s;
}

__attribute__((noinline)) int sum2d_row(int m, int n) {
  int s = 0;
  for (int i = 0; i < m; i++)
    for (int j = 0; j < n; j++)
      s += mat[i][j];
  return s;
}

__attribute__((noinline)) int sum2d_col(int m, int n) {
  int s = 0;
  for (int i = 0; i < n; i++)
    for (int j = 0; j < m; j++)
      s += mat[j][i];
  return s;
}

/* 参考实现：volatile 累加使循环体内含 store，不被预取/SWP 改写 */
__attribute__((noinline)) static int ref_sum4(const int *a, const int *b,
                                              const int *c, const int *d,
                                              int n) {
  volatile int s = 0;
  for (int i = 0; i < n; i++)
    s = s + a[i] + b[i] + c[i] + d[i];
  return s;
}

__attribute__((noinline)) static int ref_mixed(const short *h, const int *w,
                                               int n) {
  volatile int s = 0;
  for (int i = 0; i < n; i++)
    s = s + h[i] + w[i];
  return s;
}

__attribute__((noinline)) static int ref_2d_row(int m, int n) {
  volatile int s = 0;
  for (int i = 0; i < m; i++)
    for (int j = 0; j < n; j++)
      s = s + mat[i][j];
  return s;
}

__attribute__((noinline)) static int ref_2d_col(int m, int n) {
  volatile int s = 0;
  for (int i = 0; i < n; i++)
    for (int j = 0; j < m; j++)
      s = s + mat[j][i];
  return s;
}

int main(void) {
  int i, r, c;
  for (i = 0; i < 1024; i++)
    big[i] = (i % 17) - 8;
  for (i = 0; i < 64; i++) {
    a4[i] = i + 1;
    b4[i] = 2 * i - 3;
    c4[i] = (i * 7) % 11 - 5;
    d4[i] = 16 - i;
    h4[i] = (short)((i * 3) % 13 - 6);
  }
  for (r = 0; r < 4; r++)
    for (c = 0; c < 8; c++)
      mat[r][c] = (r + 1) * 10 + c;

  int n = vm;  /* 4, 运行时未知，防止常量折叠/展开 */

  if (sum4(a4, b4, c4, d4, n) != ref_sum4(a4, b4, c4, d4, n)) return 1;
  if (sum4(a4, b4, c4, d4, 0) != 0) return 2;
  if (sum4(a4, b4, c4, d4, 17) != ref_sum4(a4, b4, c4, d4, 17)) return 3;

  if (mixed_sum(h4, a4, n) != ref_mixed(h4, a4, n)) return 4;
  if (mixed_sum(h4, a4, 19) != ref_mixed(h4, a4, 19)) return 5;

  int n20 = 20;
  int exp = 0, exp8 = 0, exp13 = 0;
  for (int k = 0; k < 36; k++)
    for (int j = 0; j < n20; j++) {
      int v = big[k * 8 + j];
      exp += v;
      if (j < 8)
        exp8 += v;
      if (j < 13)
        exp13 += v;
    }
  if (sum_many(big, n20) != exp) return 6;
  if (sum_many(big, 8) != exp8) return 7;
  if (sum_many(big, 0) != 0) return 8;
  if (sum_many(big, 13) != exp13) return 9;

  int m = vm, nn = 8;
  if (sum2d_row(m, nn) != ref_2d_row(m, nn)) return 10;
  if (sum2d_col(m, nn) != ref_2d_col(m, nn)) return 11;
  /* 内层 trip = 0：preheader 旁路到 Exit，PFSTRM(count=0)/PFEND 不能出错 */
  if (sum2d_row(m, 0) != 0) return 12;
  if (sum2d_col(0, 8) != 0) return 13;
  if (sum2d_row(0, 8) != 0) return 14;
  if (sum2d_row(m, 1) != ref_2d_row(m, 1)) return 15;
  if (sum2d_col(m, 1) != ref_2d_col(m, 1)) return 16;

  /* ---- 手写 APB 边界：area 31 + area 9 同时活跃、8-bit SREG ---- */
  vsa_srwr(64 + 4 * 31 + 0, (int)a4);
  vsa_srwr(64 + 4 * 31 + 1, 4);
  vsa_srwr(64 + 4 * 31 + 2, 4);
  vsa_srwr(64 + 4 * 31 + 3, 2);
  vsa_srwr(64 + 4 * 9 + 0, (int)b4);
  vsa_srwr(64 + 4 * 9 + 1, 4);
  vsa_srwr(64 + 4 * 9 + 2, 4);
  vsa_srwr(64 + 4 * 9 + 3, 2);
  if (vsa_srrd(64 + 4 * 31 + 0) != (int)a4) return 17;
  if (vsa_srrd(64 + 4 * 31 + 1) != 4) return 18;
  if (vsa_srrd(64 + 4 * 31 + 2) != 4) return 19;
  if (vsa_srrd(64 + 4 * 31 + 3) != 2) return 20;
  if (vsa_srrd(64 + 4 * 9 + 3) != 2) return 21;
  vsa_pfstrm(31);
  vsa_pfstrm(9);
  int t31 = 0, t9 = 0;
  for (i = 0; i < 4; i++) {
    t31 += vsa_mova(31);
    t9 += vsa_mova(9);
  }
  vsa_pfend(31);
  vsa_pfend(9);
  if (t31 != 10) return 22;      /* 1+2+3+4 */
  if (t9 != 0) return 23;        /* -3-1+1+3 */
  if (vsa_srrd(192 + 31) & 4) return 24;  /* area31 err bit must be 0 */
  if (vsa_srrd(192 + 9) & 4) return 25;

  /* SREG 写别名检查：area1 的 CTRL(68+3=71) 与 area31 的 BASE(188) 互不干扰 */
  vsa_srwr(64 + 4 * 1 + 0, 0x13572468);
  vsa_srwr(64 + 4 * 31 + 0, (int)a4);
  if (vsa_srrd(64 + 4 * 1 + 0) != 0x13572468) return 26;
  if (vsa_srrd(64 + 4 * 31 + 0) != (int)a4) return 27;

  return 0;
}
