/* 自动 SELECT：-O1 下应生成 pcmp.r + psel，而不是旧的多指令 mask 序列。
 * 用 noinline + volatile 防止整个调用链被常量折叠。 */
__attribute__((noinline)) int mymin(int a, int b) { return a < b ? a : b; }
__attribute__((noinline)) int mymax(int a, int b) { return a > b ? a : b; }
__attribute__((noinline)) int mymax3(int a, int b) { return a >= b ? a : b; }
__attribute__((noinline)) int myminu(unsigned a, unsigned b) { return a < b ? a : b; }
__attribute__((noinline)) int mymaxu(unsigned a, unsigned b) { return a > b ? a : b; }
__attribute__((noinline)) int pick(int c, int a, int b) { return c ? a : b; }
__attribute__((noinline)) int pick_eq(int c, int a, int b) { return c == 42 ? a : b; }

volatile int va = 3, vb = 7, vc = 9, vd = 2;

int main(void) {
  int a = va, b = vb, c = vc, d = vd;
  if (mymin(a, b) != 3)
    return 1;
  if (mymax(a, b) != 7)
    return 2;
  if (mymax3(a, b) != 7)
    return 3;
  if (mymin(c, d) != 2)
    return 4;
  if (mymax(c, d) != 9)
    return 5;
  if (myminu((unsigned)a, (unsigned)b) != 3)
    return 6;
  if (mymaxu((unsigned)a, (unsigned)b) != 7)
    return 7;
  if (pick(1, a, b) != 3)
    return 8;
  if (pick(0, a, b) != 7)
    return 9;
  if (pick_eq(42, a, b) != 3)
    return 10;
  if (pick_eq(41, a, b) != 7)
    return 11;
  if (mymin(-5, 2) != -5)
    return 12;
  if (mymax(-5, 2) != 2)
    return 13;
  return 0;
}
