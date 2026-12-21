/* 长条件分支松弛测试：big_if 的两个分支臂各约 500 条指令，条件跳转跨过
 * 远超 B 型 ±4096 字节（128 个 bundle）的范围。vsa.py 的 --pack 汇编器
 * 必须把它改写成“反向短分支 + 无条件 J”的跳板形式并正确运行。 */
volatile unsigned g_sink;

#define S1(r)                                                                  \
  r = r * 3u + 1u;                                                             \
  g_sink = r;
#define S4(r) S1(r) S1(r) S1(r) S1(r)
#define S16(r) S4(r) S4(r) S4(r) S4(r)
#define S64(r) S16(r) S16(r) S16(r) S16(r)
#define S256(r) S64(r) S64(r) S64(r) S64(r)

__attribute__((noinline)) unsigned big_if(int c, unsigned x) {
  unsigned r = x;
  if (c) {
    S256(r)
  } else {
    S256(r)
  }
  return r;
}

int main(void) {
  unsigned e1 = 1u;
  for (int i = 0; i < 256; i++)
    e1 = e1 * 3u + 1u;
  if (big_if(1, 1u) != e1)
    return 1;
  unsigned e2 = 2u;
  for (int i = 0; i < 256; i++)
    e2 = e2 * 3u + 1u;
  if (big_if(0, 2u) != e2)
    return 2;
  return 0;
}
