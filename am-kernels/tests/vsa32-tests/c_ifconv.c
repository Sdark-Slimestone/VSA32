/* 自动 if-conversion：-O1 下两个 arm 各有多条纯 ALU 指令的菱形 if 不会被
 * SimplifyCFG 变成 select；VSA32IfConversionPass 把它转成
 * pcmp.r p1, lhs, rhs, cond + 带 ? p1 / ? !p1 guard 的 B 车道指令。 */
__attribute__((noinline)) int cond_mix(int c, int a, int b) {
  int r = a;
  if (c) {
    int t = a * b;
    r = t + 7;
    r = r ^ (b << 2);
  } else {
    int t = a + b;
    r = t ^ 5;
    r = r * 3;
  }
  return r;
}

__attribute__((noinline)) int cond_cmp(int a, int b) {
  int r = a + 11;
  if (a < b) {
    r = r + b;
    r = r ^ 3;
    r = r * 5;
  } else {
    r = a - b;
    r = r + 2;
    r = r ^ 9;
  }
  return r;
}

__attribute__((noinline)) int cond_u(unsigned a, unsigned b) {
  int r = a ^ 0x55;
  if (a >= b) {
    r = r + 1;
    r = r * 3;
    r = r ^ 7;
  }
  return r;
}

volatile int va = 1, vb = 2, vc = 3, vd = 7;

int main(void) {
  int c = va, a = vb, b = vc, d = vd;
  /* cond_mix(1,2,3): t=6, r=13, (3<<2)=12, r=1 */
  if (cond_mix(c, a, b) != 1)
    return 1;
  /* cond_mix(0,2,3): t=5, r=5^5=0, r=0 */
  if (cond_mix(0, a, b) != 0)
    return 2;
  /* cond_cmp(2,3): r=13, r=16, 16^3=19, 19*5=95 */
  if (cond_cmp(a, b) != 95)
    return 3;
  /* cond_cmp(3,2): r=14, else: r=3-2=1, r=1+2=3, r=3^9=10 */
  if (cond_cmp(b, a) != 10)
    return 4;
  /* cond_u(7,3): r=7^0x55=0x52=82, a>=b true: 83, 249, 249^7=254 */
  if (cond_u(d, b) != 254)
    return 5;
  /* cond_u(2,3): a>=b false: r=2^0x55=87 */
  if (cond_u(a, b) != 87)
    return 6;
  return 0;
}
