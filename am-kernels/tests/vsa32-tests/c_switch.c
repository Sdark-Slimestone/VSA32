/* 跳转表/间接跳转（BR_JT -> BRIND -> JR）测试：
 * - 16 个稠密 case，每个 case 有独立的 volatile 写和返回值，避免被
 *   switch-to-lookup 折成纯数据表；
 * - -O1 下 dispatch 应生成 .LJTI0_0 差值表（.long .LBBx - .LJTI0_0）、
 *   auipc/addi_lo 取表地址 + 缩放索引 + lw 偏移 + add + jalr r0, rs1, 0；
 * - 两仿真器 exit 0，覆盖 default 与全部 16 个 case。 */
volatile int sink[16];

#define CASE(N, V) \
  case N: sink[N] = 100 + N; return V;

__attribute__((noinline)) int dispatch(int x) {
  switch (x) {
    CASE(0, 3)
    CASE(1, 7)
    CASE(2, 11)
    CASE(3, 15)
    CASE(4, 19)
    CASE(5, 23)
    CASE(6, 27)
    CASE(7, 31)
    CASE(8, 35)
    CASE(9, 39)
    CASE(10, 43)
    CASE(11, 47)
    CASE(12, 51)
    CASE(13, 55)
    CASE(14, 59)
    CASE(15, 63)
  default: return -1;
  }
}

volatile int vx = 9;

int main(void) {
  for (int i = 0; i < 16; i++) {
    if (dispatch(i) != 3 + 4 * i)
      return 1 + i;
    if (sink[i] != 100 + i)
      return 20 + i;
  }
  int x = vx;
  if (dispatch(x) != 39)
    return 40;
  if (dispatch(16) != -1 || dispatch(-1) != -1)
    return 41;
  return 0;
}
