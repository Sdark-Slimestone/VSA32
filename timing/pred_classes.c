/* 谓词化分类微内核（VSA32-128 时序补测用，不属于基准排名）。
 * 每类一个 noinline 函数 + 长循环，便于用 --stats 观察 guarded/guarded_nop
 * 与 bcc 的动态变化：
 *   k_onearm   单臂 if（body 1~3 条，默认 onearm-max=3 会被 if-conv）
 *   k_diamond  双臂菱形 if/else
 *   k_condtree && 短路条件树（两个比较 + 动作）
 *   k_select   三目 ?:（只走 psel，不经 if-conv，作对照组）
 * 每个函数结果都与 main 里的 volatile 参考实现比对，全部一致返回 0。 */
#include "vsa.h"

#define N 256
static int data[N];

__attribute__((noinline)) int k_onearm(const int *p, int n) {
  int s = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    if (p[i] > 0)
      s += p[i] + 1;
  return s;
}

__attribute__((noinline)) int k_diamond(const int *p, int n) {
  int s = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++) {
    if (p[i] > 0)
      s += p[i];
    else
      s -= p[i];
  }
  return s;
}

__attribute__((noinline)) int k_condtree(const int *p, int n) {
  int s = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    if (p[i] > 0 && p[i] < 100)
      s += p[i];
  return s;
}

__attribute__((noinline)) int k_select(const int *p, int n) {
  int s = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    s += (p[i] > 0) ? p[i] : -p[i];
  return s;
}

int main(void) {
  for (int i = 0; i < N; i++)
    data[i] = (i * 37 % 251) - 125;
  volatile int vn = N;
  int n = vn;
  int ref_one = 0, ref_dia = 0, ref_tree = 0, ref_sel = 0;
  for (int i = 0; i < n; i++) {
    int v = data[i];
    if (v > 0) ref_one += v + 1;
    if (v > 0) ref_dia += v; else ref_dia -= v;
    if (v > 0 && v < 100) ref_tree += v;
    ref_sel += (v > 0) ? v : -v;
  }
  if (k_onearm(data, n) != ref_one) return 1;
  if (k_diamond(data, n) != ref_dia) return 2;
  if (k_condtree(data, n) != ref_tree) return 3;
  if (k_select(data, n) != ref_sel) return 4;
  return 0;
}
