/* 多谓词分配：同一基本块内多条独立 select 占用 p1..p7，pcmp/psel 并行。 */
__attribute__((noinline)) int many_select(int a, int b, int c, int d,
                                          int e, int f, int g, int h) {
  int r = 0;
  r += a < b ? a : b;
  r += c > d ? c : d;
  r += e <= f ? e : f;
  r += g > h ? g : h;
  r ^= a == 7 ? 1 : 2;
  r ^= b != 3 ? 3 : 4;
  r += (unsigned)c < (unsigned)d ? 5 : 6;
  r += (unsigned)e >= (unsigned)f ? 7 : 8;
  return r;
}

__attribute__((noinline)) int many_const(int a, int b, int c, int d) {
  int r = 0;
  r += a < 10 ? 1 : 2;
  r += b >= -5 ? 4 : 8;
  r += c == 42 ? 16 : 32;
  r += d != 7 ? 64 : 128;
  r += a > 3 ? 256 : 512;
  r += (unsigned)b <= 100u ? 1024 : 2048;
  return r;
}

__attribute__((noinline)) int max_of3(int a, int b, int c) {
  return a > b ? (a > c ? a : c) : (b > c ? b : c);
}

__attribute__((noinline)) int minmax4(int a, int b, int c, int d) {
  int lo1 = a < b ? a : b;
  int hi1 = a < b ? b : a;
  int lo2 = c < d ? c : d;
  int hi2 = c < d ? d : c;
  return (lo1 + lo2) * 16 + (hi1 ^ hi2);
}

__attribute__((noinline)) int mixed_pred(int a, int b, int c, int d, int t, int f) {
  int x = (a < b && c < d) ? t : f;
  int y = (a == c || b != d) ? t + 1 : f - 1;
  int z = a > b ? (c < d ? t + 2 : f + 2) : (c >= d ? t + 3 : f + 3);
  return x + y + z;
}

volatile int va = 3, vb = 9, vc = 4, vd = 2;
volatile int ve = 7, vf = 7, vg = 1, vh = 8;
int main(void) {
  int a = va, b = vb, c = vc, d = vd, e = ve, f = vf, g = vg, h = vh;
  if (many_select(a, b, c, d, e, f, g, h) != 36) return 1;
  if (many_select(9, 3, 2, 4, 7, 1, 8, 1) != 34) return 2;
  if (many_const(3, 9, 4, 2) != (1 + 4 + 32 + 64 + 512 + 1024)) return 3;
  if (many_const(10, -6, 42, 7) != (2 + 8 + 16 + 128 + 256 + 2048)) return 4;
  if (max_of3(1, 5, 3) != 5) return 5;
  if (max_of3(9, 2, 4) != 9) return 6;
  if (max_of3(1, 2, 9) != 9) return 7;
  if (max_of3(7, 7, 7) != 7) return 8;
  /* minmax4(3,9,4,2): lo1=3 hi1=9 lo2=2 hi2=4 -> (5*16)+(9^4=13)=93 */
  if (minmax4(a, b, c, d) != 93) return 9;
  /* mixed_pred(3,9,4,2,t=11,f=23):
     x=(3<9&&4<2)?11:23 = 23
     y=(3==4||9!=2)?12:22 = 12
     z=a>b? ... : (c>=d ? 14 : 26) = 4>=2 -> 14
     sum=49 */
  if (mixed_pred(a, b, c, d, 11, 23) != 49) return 10;
  /* mixed_pred(9,3,2,4,11,23):
     x=(9<3&&2<4)?11:23=23
     y=(9==2||3!=4)?12:22=12
     z=(9>3)? (2<4?13:25)=13
     sum=48 */
  if (mixed_pred(b, a, d, c, 11, 23) != 48) return 11;
  return 0;
}
