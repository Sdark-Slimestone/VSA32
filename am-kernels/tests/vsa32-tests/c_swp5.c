/* VSA32 SWP 扩覆盖测试：P 车道（PCMP/PSEL）+ 谓词旋转 + guarded（if-conv）
 * + 旧值掩码计数 trip（类似 CoreMark crcu8 的 u8 i<O）。
 * 所有待测函数都带 pragma unroll(disable)；参考实现用 volatile 强制逐次访存/
 * 防 SWP，长度覆盖 0..128（含 <Tmin 回退原循环与 >=Tmin 流水路径）。
 */
int A5[128], B5[128], C5[128], D5[128];

/* 1) P 车道 pcmp.i + psel：条件累加（谓词值跨 stage 旋转）。 */
__attribute__((noinline)) int swp5_cond(const int *p, int n) {
  int s = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    if (p[i] > 0) s += p[i];
  return s;
}
__attribute__((noinline)) int swp5_cond_neg(const int *p, int n) {
  int s = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    if (p[i] < 0) s -= p[i];
  return s;
}
/* 2) 两个谓词 + 两个 psel（多谓词同循环）。 */
__attribute__((noinline)) int swp5_cond2(const int *p, int n) {
  int s = 0, t = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++) {
    int v = p[i];
    s += (v > 0) ? v : 0;
    t += (v < 0) ? -v : 0;
  }
  return s * 1000 + t;
}
/* 3) guarded（if-conv 两臂 store + 条件值）：谓词来自 PCMP，guarded store 使用
 *    guard 立即数；PCMP/PSEL/GSW 都在 SWP kernel 里按谓词旋转槽发射。 */
__attribute__((noinline)) void swp5_guard(const int *p, int *x, int *y, int n) {
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++) {
    int v = p[i];
    if (v) { x[i] = v; } else { y[i] = 3; }
  }
}
/* 4) if5 形态：两臂写同一数组 + 条件计数（guarded store / guarded add）。 */
__attribute__((noinline)) int swp5_diamond(const int *p, int *x, int n) {
  int s = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++) {
    if (p[i]) { x[i] = i; s += 1; } else { x[i] = 0; }
  }
  return s;
}
/* 5) 掩码旧值 trip：u8 循环 i<200（源码 i<200 被 LLVM 变成旧值 i<199 +1）；
 *    常量界，T = 200，足够走 SWP 路径（Tmin 远小于 200）。 */
__attribute__((noinline)) unsigned swp5_crc_u8(unsigned data, unsigned crc,
                                                unsigned poly) {
#pragma clang loop unroll(disable)
  for (unsigned char i = 0; i < 200; i++) {
    unsigned x = (data & 1) ^ (crc & 1);
    data >>= 1;
    crc = x ? ((crc >> 1) ^ poly) : (crc >> 1);
  }
  return crc;
}
/* 6) CRC 位循环（条件异或，变 trip n）。 */
__attribute__((noinline)) unsigned swp5_bitcrc(unsigned crc, unsigned poly,
                                                int n) {
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    crc = (crc & 1) ? ((crc >> 1) ^ poly) : (crc >> 1);
  return crc;
}

static volatile int sink5;
__attribute__((noinline)) static void touch5(int x) { sink5 = x; }
__attribute__((noinline)) static int ref_cond(const int *p, int n) {
  volatile int s = 0;
  for (int i = 0; i < n; i++) {
    touch5(i);
    if (p[i] > 0) s = s + p[i];
  }
  return s;
}
__attribute__((noinline)) static int ref_cond_neg(const int *p, int n) {
  volatile int s = 0;
  for (int i = 0; i < n; i++) {
    touch5(i);
    if (p[i] < 0) s = s - p[i];
  }
  return s;
}
__attribute__((noinline)) static int ref_cond2(const int *p, int n) {
  volatile int s = 0, t = 0;
  for (int i = 0; i < n; i++) {
    touch5(i);
    int v = p[i];
    if (v > 0) s = s + v;
    if (v < 0) t = t - v;
  }
  return s * 1000 + t;
}
__attribute__((noinline)) static void ref_guard(const int *p, int *x, int *y,
                                                 int n) {
  for (int i = 0; i < n; i++) {
    touch5(i);
    int v = p[i];
    if (v) { x[i] = v; } else { y[i] = 3; }
  }
}
__attribute__((noinline)) static int ref_diamond(const int *p, int *x, int n) {
  volatile int s = 0;
  for (int i = 0; i < n; i++) {
    touch5(i);
    if (p[i]) { x[i] = i; s = s + 1; } else { x[i] = 0; }
  }
  return s;
}
__attribute__((noinline)) static unsigned ref_crc_u8(unsigned data,
                                                      unsigned crc,
                                                      unsigned poly) {
  volatile unsigned d = data, c = crc;
  for (int i = 0; i < 200; i++) {
    unsigned x = (d & 1) ^ (c & 1);
    d = d >> 1;
    c = x ? ((c >> 1) ^ poly) : (c >> 1);
    touch5(i);
  }
  return c;
}
__attribute__((noinline)) static unsigned ref_bitcrc(unsigned crc,
                                                      unsigned poly, int n) {
  volatile unsigned c = crc;
  for (int i = 0; i < n; i++) {
    touch5(i);
    unsigned v = c;
    c = (v & 1) ? ((v >> 1) ^ poly) : (v >> 1);
  }
  return c;
}

int main(void) {
  for (int i = 0; i < 128; i++) {
    A5[i] = (i % 13) - 6;
    B5[i] = (i % 7) - 3;
    C5[i] = -1;
    D5[i] = -1;
  }
  static const int lens[] = {0,  1,  2,  3,  4,  5,  6,  7,  8,  9,
                             15, 16, 17, 31, 32, 33, 64, 100, 128};
  int nl = (int)(sizeof(lens) / sizeof(lens[0]));
  for (int k = 0; k < nl; k++) {
    int n = lens[k];
    if (swp5_cond(A5, n) != ref_cond(A5, n))
      return 1 + k;
    if (swp5_cond_neg(A5, n) != ref_cond_neg(A5, n))
      return 20 + k;
    if (swp5_cond2(A5, n) != ref_cond2(A5, n))
      return 40 + k;
    {
      int rx[128], ry[128];
      for (int i = 0; i < 128; i++) {
        B5[i] = 11; C5[i] = 22; rx[i] = 11; ry[i] = 22;
      }
      swp5_guard(A5, B5, C5, n);
      ref_guard(A5, rx, ry, n);
      for (int i = 0; i < n; i++)
        if (B5[i] != rx[i] || C5[i] != ry[i])
          return 60 + k;
    }
    for (int i = 0; i < n; i++) { C5[i] = 9; D5[i] = 9; }
    if (swp5_diamond(A5, C5, n) != ref_diamond(A5, D5, n))
      return 80 + k;
    for (int i = 0; i < n; i++)
      if (C5[i] != D5[i])
        return 100 + k;
  }
  for (int r = 0; r < 3; r++) {
    if (swp5_crc_u8(0x1234u + r, 0xffffu, 0x4002u) !=
        ref_crc_u8(0x1234u + r, 0xffffu, 0x4002u))
      return 120 + r;
    for (int k = 0; k < 4; k++) {
      int n = 72 + k;
      if (swp5_bitcrc(0x9e37u + (unsigned)k, 0x4002u, n) !=
          ref_bitcrc(0x9e37u + (unsigned)k, 0x4002u, n))
        return 130 + k + r * 4;
    }
  }
  return 0;
}
