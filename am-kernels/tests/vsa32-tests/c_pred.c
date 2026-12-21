/* 布尔条件谓词逻辑测试：&& || ! 组合 select / if，以及 & | ^ 比较结果。
 * 目标：编译器用 pcmp + andp/orp/notp/andp/orp/xorp/andnp/ornp + psel
 * 组合布尔条件；无副作用的短路条件可两路都算。 */

__attribute__((noinline)) int sel_and(int a, int b, int c, int d, int t, int f) {
  return (a < b && c < d) ? t : f;
}
__attribute__((noinline)) int sel_or(int a, int b, int c, int d, int t, int f) {
  return (a < b || c < d) ? t : f;
}
__attribute__((noinline)) int sel_andnot(int a, int b, int c, int d, int t, int f) {
  return (a < b && !(c < d)) ? t : f;
}
__attribute__((noinline)) int sel_notand(int a, int b, int c, int d, int t, int f) {
  return (!((a < b) && (c < d))) ? t : f;
}
__attribute__((noinline)) int sel_and3(int a, int b, int c, int d, int e, int g, int t, int f) {
  return (a < b && c < d && e < g) ? t : f;
}
__attribute__((noinline)) int sel_or3(int a, int b, int c, int d, int e, int g, int t, int f) {
  return (a < b || c < d || e < g) ? t : f;
}
__attribute__((noinline)) int sel_eqor(int a, int b, int c, int d, int t, int f) {
  return (a == b || c != d) ? t : f;
}
__attribute__((noinline)) int sel_const(int a, int b, int t, int f) {
  return (a < 7 && b > -3) ? t : f;
}
__attribute__((noinline)) int sel_constu(unsigned a, unsigned b, int t, int f) {
  return (a < 7u && b >= 3u) ? t : f;
}
__attribute__((noinline)) int sel_xor(int a, int b, int c, int d, int t, int f) {
  return ((a < b) ^ (c < d)) ? t : f;
}
__attribute__((noinline)) int sel_not(int a, int b, int t, int f) {
  return !(a < b) ? t : f;
}
__attribute__((noinline)) int zext_and(int a, int b, int c, int d) {
  return (a < b) & (c < d);
}
__attribute__((noinline)) int zext_or(int a, int b, int c, int d) {
  return (a < b) | (c < d);
}
__attribute__((noinline)) int zext_notand(int a, int b, int c, int d) {
  return !((a < b) && (c < d));
}
__attribute__((noinline)) int zext_xor(int a, int b, int c, int d) {
  return (a < b) ^ (c < d);
}
__attribute__((noinline)) int zext_eq(int a, int b, int c, int d) {
  return (a == b) & (c != d);
}
__attribute__((noinline)) int zext_notor(int a, int b, int c, int d) {
  return !((a < b) || (c < d));
}

__attribute__((noinline)) int branch_and(int a, int b, int c, int d, int *p) {
  if (a < b && c < d) {
    p[0] += 3;
    p[1] ^= 5;
  } else {
    p[0] -= 1;
    p[1] += 2;
  }
  return p[0] + p[1];
}
__attribute__((noinline)) int branch_or(int a, int b, int c, int d, int *p) {
  if (a < b || c < d) {
    p[0] += 7;
  } else {
    p[0] -= 7;
  }
  return p[0];
}
__attribute__((noinline)) int branch_chain3(int a, int b, int c, int d, int *p) {
  if (a < b && c < d && a < c) {
    p[0] = 100;
    p[1] = 200;
  } else if (a < b || c < d) {
    p[0] = 300;
  } else {
    p[1] = 400;
  }
  return p[0] + p[1];
}
__attribute__((noinline)) int mixed_comb(int a, int b, int c, int d, int t, int f) {
  int r = (a < b) ? t + 1 : f * 2;
  if (c < d && a < c)
    r += 7;
  r = (a == b || c != d) ? r + 1 : r - 1;
  return r;
}

volatile int va = 1, vb = 5, vc = 3, vd = 7, vt = 11, vf = 23;
int main(void) {
  int a = va, b = vb, c = vc, d = vd, t = vt, f = vf;
  int p[4];
  /* sel_and / sel_or / sel_andnot / sel_notand */
  if (sel_and(a, b, c, d, t, f) != 11) return 1;
  if (sel_and(b, a, c, d, t, f) != 23) return 2;
  if (sel_or(a, b, d, c, t, f) != 11) return 3;
  if (sel_or(b, a, d, c, t, f) != 23) return 4;
  if (sel_andnot(a, b, d, c, t, f) != 11) return 5;
  if (sel_andnot(a, b, c, d, t, f) != 23) return 6;
  if (sel_notand(a, b, c, d, t, f) != 23) return 7;
  if (sel_notand(b, a, c, d, t, f) != 11) return 8;
  /* 3 项链 */
  if (sel_and3(a, b, c, d, c, a, t, f) != 23) return 9;  /* e<g false */
  if (sel_and3(a, b, c, d, a, b, t, f) != 11) return 10;
  if (sel_or3(b, a, d, c, a, b, t, f) != 11) return 11;
  if (sel_or3(b, a, d, c, d, b, t, f) != 23) return 12;
  /* 等式 / 取反 / 异或 */
  if (sel_eqor(a, a, c, c, t, f) != 11) return 13;
  if (sel_eqor(a, b, c, c, t, f) != 23) return 14;
  if (sel_eqor(a, a, c, d, t, f) != 11) return 15;
  if (sel_not(a, b, t, f) != 23) return 16;
  if (sel_not(b, a, t, f) != 11) return 17;
  if (sel_xor(a, b, c, d, t, f) != 23) return 18; /* true^true=false */
  if (sel_xor(a, b, d, c, t, f) != 11) return 19;
  /* 常量比较 (pcmp.i) */
  if (sel_const(1, 5, t, f) != 11) return 20;
  if (sel_const(9, 5, t, f) != 23) return 21;
  if (sel_const(1, -5, t, f) != 23) return 22;
  if (sel_constu(1u, 5u, t, f) != 11) return 23;
  if (sel_constu(7u, 5u, t, f) != 23) return 24;
  if (sel_constu(1u, 2u, t, f) != 23) return 25;
  /* zext 布尔结果 */
  if (zext_and(a, b, c, d) != 1) return 26;
  if (zext_and(a, b, d, c) != 0) return 27;
  if (zext_or(b, a, c, d) != 1) return 28;
  if (zext_or(b, a, d, c) != 0) return 29;
  if (zext_notand(a, b, c, d) != 0) return 30;
  if (zext_notand(b, a, c, d) != 1) return 31;
  if (zext_xor(a, b, c, d) != 0) return 32;
  if (zext_xor(a, b, d, c) != 1) return 33;
  if (zext_eq(a, a, c, d) != 1) return 34;
  if (zext_eq(a, a, c, c) != 0) return 35;
  if (zext_notor(b, a, d, c) != 1) return 36;
  if (zext_notor(a, b, d, c) != 0) return 37;
  /* 分支形式（短路条件树） */
  p[0] = 10; p[1] = 20; p[2] = 0; p[3] = 0;
  if (branch_and(a, b, c, d, p) != (13 + 17)) return 38;
  if (p[0] != 13 || p[1] != 17) return 39;
  p[0] = 10; p[1] = 20;
  if (branch_and(b, a, c, d, p) != (9 + 22)) return 40;
  if (p[0] != 9 || p[1] != 22) return 41;
  p[0] = 5;
  if (branch_or(b, a, d, c, p) != -2) return 42;
  p[0] = 5;
  if (branch_or(b, a, c, d, p) != 12) return 43;
  p[0] = 10; p[1] = 20;
  if (branch_chain3(a, b, c, d, p) != 300) return 44;  /* a<b,c<d,a<c: true */
  if (p[0] != 100 || p[1] != 200) return 45;
  p[0] = 10; p[1] = 20;
  if (branch_chain3(a, b, d, c, p) != 320) return 46;
  /* a<b && c<d false, a<b true -> p[0]=300, p[1]=20 -> 320 */
  if (p[0] != 300 || p[1] != 20) return 47;
  p[0] = 10; p[1] = 20;
  if (branch_chain3(b, a, d, c, p) != 410) return 48;  /* p[1]=400, p[0]=10 */
  if (p[0] != 10 || p[1] != 400) return 49;
  /* 混合 */
  /* mixed_comb(1,5,3,7,11,23): r=12; c<d && a<c true ->19; (a==b||c!=d)=true ->20 */
  if (mixed_comb(a, b, c, d, t, f) != 20) return 50;
  /* mixed_comb(5,1,7,3,11,23): r=46; false; (false||true)=true ->47 */
  if (mixed_comb(b, a, d, c, t, f) != 47) return 51;
  return 0;
}
