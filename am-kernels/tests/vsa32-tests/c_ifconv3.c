/* if-conversion 扩容测试：
 *  - M 组（mul/div/rem）臂 + 谓词化 store
 *  - 很长臂（超过旧 24 条上限）
 *  - 嵌套 if / 多菱形 / 汇合块多前驱
 *  - early-return（两臂都 return，带公共 epilogue）
 *  - 条件树短路（&& ||）分支体产生 pop 组合
 *  - 与 select（psel）混合
 */
__attribute__((noinline)) void m_group_arm(int c, int a, int b, int *p) {
  if (c) {
    int t = a * b;
    p[0] = t + 1;
    p[1] = a / (b | 1);
  } else {
    int t = a * b;
    p[0] = t - 1;
    p[1] = b % (a | 1);
  }
}

__attribute__((noinline)) void long_arm(int c, int a, int b, int *p) {
  if (c) {
    int r = a;
    r = (r * a) ^ (a + 1); r = (r * a) ^ (a + 2); r = (r * a) ^ (a + 3);
    r = (r * a) ^ (a + 4); r = (r * a) ^ (a + 5); r = (r * a) ^ (a + 6);
    p[0] = r;
    p[1] = r ^ b;
  } else {
    int r = a ^ 9;
    r = (r * b) ^ (b + 11); r = (r * b) ^ (b + 12); r = (r * b) ^ (b + 13);
    r = (r * b) ^ (b + 14); r = (r * b) ^ (b + 15); r = (r * b) ^ (b + 16);
    p[0] = r;
    p[1] = r + a;
  }
}

__attribute__((noinline)) void long_ref(int c, int a, int b, int *p) {
  volatile int n = 6;
  if (c) {
    int r = a;
    for (int i = 1; i <= n; i++)
      r = (r * a) ^ (a + i);
    p[0] = r;
    p[1] = r ^ b;
  } else {
    int r = a ^ 9;
    for (int i = 1; i <= n; i++)
      r = (r * b) ^ (b + i + 10);
    p[0] = r;
    p[1] = r + a;
  }
}

__attribute__((noinline)) int nested_if(int a, int b, int c) {
  int r;
  if (a < b) {
    if (c)
      r = a + b;
    else
      r = a - b;
  } else {
    r = a * b;
  }
  return r;
}

__attribute__((noinline)) int nested_mem(int a, int b, int c, int *p) {
  if (a < b) {
    if (c)
      p[0] = a + b;
    else
      p[0] = a - b;
  } else {
    p[1] = a * b;
  }
  return p[0];
}

__attribute__((noinline)) int early_mem(int c, int a, int *p) {
  if (c) {
    p[0] = a + 1;
    return a * 3;
  }
  p[1] = a - 2;
  return a + 7;
}

__attribute__((noinline)) int early_add(int c, int a, int b) {
  if (c)
    return a * b + 3;
  return a - b;
}

__attribute__((noinline)) void cond_and_mem(int a, int b, int c, int d, int *p) {
  if (a < b && c < d) {
    p[0] += 3;
    p[1] ^= 5;
  } else {
    p[0] -= 1;
    p[1] += 2;
  }
}

__attribute__((noinline)) void cond_or_mem(int a, int b, int c, int d, int *p) {
  if (a < b || c < d) {
    p[0] += 1;
    p[1] *= 3;
  } else {
    p[0] -= 2;
    p[1] ^= 5;
  }
}

__attribute__((noinline)) void cond_chain_mem(int a, int b, int c, int d, int e,
                                              int f, int *p) {
  if (a < b && c < d && e < f) {
    p[0] = 100;
    p[1] += 1;
  } else if (a < b || c < d) {
    p[0] = 200;
    p[1] ^= 3;
  } else {
    p[0] = 300;
    p[1] -= 4;
  }
}

__attribute__((noinline)) int mixed_sel_arm(int c, int d, int a, int b, int t,
                                            int f) {
  int r;
  if (c)
    r = (a < b) ? a : b;
  else
    r = (a > b) ? a : b;
  if (d)
    r += (c < d) ? t : f;
  else
    r -= (c == d) ? t : f;
  return r;
}

volatile int v1 = 1, v2 = 5, v3 = 3, v4 = 7;

int main(void) {
  int a = v1, b = v2, c = v3, d = v4;
  int p[4], q[4];
  /* M 组臂 */
  p[0] = p[1] = 0;
  m_group_arm(1, 7, 5, p);
  if (p[0] != 36 || p[1] != 1) return 1;
  p[0] = p[1] = 0;
  m_group_arm(0, 7, 5, p);
  if (p[0] != 34 || p[1] != 5) return 2;
  p[0] = p[1] = 0;
  m_group_arm(1, 6, 3, p);
  if (p[0] != 19 || p[1] != 2) return 3;
  p[0] = p[1] = 0;
  m_group_arm(0, 6, 3, p);
  if (p[0] != 17 || p[1] != 3) return 4;
  /* 长臂：与循环参考实现对比 */
  for (int k = 0; k < 2; k++) {
    long_arm(k, 3, 5, p);
    long_ref(k, 3, 5, q);
    if (p[0] != q[0] || p[1] != q[1]) return 5 + k;
  }
  /* 嵌套 if */
  if (nested_if(a, b, 1) != a + b) return 7;
  if (nested_if(a, b, 0) != a - b) return 8;
  if (nested_if(b, a, 1) != b * a) return 9;
  /* 嵌套 + 多前驱汇合 */
  p[0] = p[1] = 0;
  if (nested_mem(a, b, 1, p) != a + b || p[0] != a + b || p[1] != 0) return 10;
  p[0] = p[1] = 0;
  if (nested_mem(a, b, 0, p) != a - b || p[0] != a - b || p[1] != 0) return 11;
  p[0] = p[1] = 0;
  if (nested_mem(b, a, 1, p) != 0 || p[0] != 0 || p[1] != b * a) return 12;
  /* early-return */
  p[0] = p[1] = 0;
  if (early_mem(1, 5, p) != 15 || p[0] != 6 || p[1] != 0) return 13;
  p[0] = p[1] = 0;
  if (early_mem(0, 5, p) != 12 || p[0] != 0 || p[1] != 3) return 14;
  if (early_add(1, 5, 3) != 18) return 15;
  if (early_add(0, 5, 3) != 2) return 16;
  /* 条件树分支体（&&/|| -> pop 组合） */
  p[0] = 10; p[1] = 20;
  cond_and_mem(a, b, c, d, p);
  if (p[0] != 13 || p[1] != 17) return 17;
  p[0] = 10; p[1] = 20;
  cond_and_mem(b, a, c, d, p);
  if (p[0] != 9 || p[1] != 22) return 18;
  p[0] = 10; p[1] = 20;
  cond_or_mem(b, a, c, d, p);
  if (p[0] != 11 || p[1] != 60) return 19;
  p[0] = 10; p[1] = 20;
  cond_or_mem(b, a, d, c, p);
  if (p[0] != 8 || p[1] != 17) return 20;
  p[0] = 10; p[1] = 20;
  cond_chain_mem(a, b, c, d, a, b, p); /* all true -> 100,21 */
  if (p[0] != 100 || p[1] != 21) return 21;
  p[0] = 10; p[1] = 20;
  cond_chain_mem(a, b, d, c, a, b, p); /* 1<2 true,3<4 false,1<2 true -> else-if 200, 20^3=23 */
  if (p[0] != 200 || p[1] != 23) return 22;
  p[0] = 10; p[1] = 20;
  cond_chain_mem(b, a, d, c, b, a, p); /* all false -> 300,16 */
  if (p[0] != 300 || p[1] != 16) return 23;
  /* 混合 select 与 if */
  /* mixed_sel_arm(1,1,1,5,7,9): c=1 -> r=min=1; d=1 -> r+= (1<1?7:9)=9 -> 10 */
  if (mixed_sel_arm(1, 1, 1, 5, 7, 9) != 10) return 24;
  /* mixed_sel_arm(0,1,1,5,7,9): r=max=5; d=1 -> r+=(0<1?7:9)=7 -> 12 */
  if (mixed_sel_arm(0, 1, 1, 5, 7, 9) != 12) return 25;
  /* mixed_sel_arm(1,0,1,5,7,9): r=1; d=0 -> r-=(1==0?7:9)=-8 -> -8 */
  if (mixed_sel_arm(1, 0, 1, 5, 7, 9) != -8) return 26;
  return 0;
}
