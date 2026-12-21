/* if-conversion 扩展：两臂含 load/store（被 guard，谓词为假时不访存），
 * 并且同一函数里的多个菱形块都要被转换（pcmp.r + 带 ? p1 / ? !p1 的
 * guarded lw/sw + ALU 指令）。 */

int arr[8] = {10, 20, 30, 40, 50, 60, 70, 80};

__attribute__((noinline)) int arm_ldst(int c, int *p, int a, int b) {
  int r = a;
  if (c) {
    int t = p[0];
    r = r + t + 3;
    p[1] = r;
    r = r ^ 0x0f;
  } else {
    int t = p[2];
    r = r - t - 5;
    p[3] = r;
    r = r + 0x21;
  }
  return r;
}

__attribute__((noinline)) int two_diamonds(int c1, int c2, int *p, int x) {
  int r = x;
  if (c1) {
    r += p[0];
    p[4] = r;
    r = r ^ 0x5a;
  } else {
    r -= p[1];
    p[5] = r;
    r = r + 7;
  }
  if (c2) {
    r += p[2];
    p[6] = r;
    r = r * 3;
  } else {
    r -= p[3];
    p[7] = r;
    r = r ^ 0x33;
  }
  return r;
}

volatile int vc1 = 1, vc2 = 0;

int main(void) {
  int w[8];
  int init[8];
  for (int i = 0; i < 8; i++) {
    w[i] = (i + 1) * 10;
    init[i] = w[i];
  }
  int c1 = vc1, c2 = vc2;
  /* arm_ldst(1, w, 7, 0): r=7+10+3=20, w[1]=20, r=20^15=27 */
  if (arm_ldst(c1, w, 7, 0) != 27)
    return 1;
  if (w[1] != 20 || w[3] != init[3] || w[0] != init[0])
    return 2;
  /* arm_ldst(0, w, 7, 0): r=7-30-5=-28, w[3]=-28, r=-28+33=5 */
  if (arm_ldst(c2, w, 7, 0) != 5)
    return 3;
  if (w[3] != -28 || w[1] != 20)
    return 4;

  for (int i = 0; i < 8; i++)
    w[i] = init[i];
  /* two_diamonds(1,0,w,5): r=5+10=15, w[4]=15, r=15^90=85;
     c2=0: r=85-40=45, w[7]=45, r=45^51=30 */
  if (two_diamonds(c1, c2, w, 5) != 30)
    return 5;
  if (w[4] != 15 || w[7] != 45 || w[6] != init[6] || w[5] != init[5])
    return 6;

  for (int i = 0; i < 8; i++)
    w[i] = init[i];
  /* two_diamonds(0,1,w,5): c1=0: r=5-20=-15, w[5]=-15, r=-8;
     c2=1: r=-8+30=22, w[6]=22, r=66 */
  if (two_diamonds(c2, c1, w, 5) != 66)
    return 7;
  if (w[5] != -15 || w[6] != 22 || w[4] != init[4] || w[7] != init[7])
    return 8;
  return 0;
}
