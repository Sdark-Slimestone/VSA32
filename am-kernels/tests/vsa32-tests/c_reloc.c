/* 数据段符号重定位：
 * - const char *msgs[] 的字符串指针表（.long .L.str...）
 * - 函数指针表 int (*fns[])(int)（.long f1/f2/f3）
 * - 多分支 switch 的跳转表（.long .LBBx-.LJTI 差值或 label+offset）
 * 验证 vsa.py 能回填 .word/.long/.quad 里的符号表达式。 */

__attribute__((noinline)) int f_add(int x) { return x + 10; }
__attribute__((noinline)) int f_sub(int x) { return x - 3; }
__attribute__((noinline)) int f_mul(int x) { return x * 2; }

int (*fns[3])(int) = {f_add, f_sub, f_mul};

const char *msgs[4] = {"zero", "one", "two", "three"};

__attribute__((noinline)) int call_fn(int i, int x) { return fns[i](x); }

__attribute__((noinline)) int msg_len(int i) {
  const char *s = msgs[i];
  int n = 0;
  while (s[n])
    n++;
  return n;
}

__attribute__((noinline)) int sw(int x) {
  switch (x) {
  case 0: return 11;
  case 1: return 22;
  case 2: return 33;
  case 3: return 44;
  case 4: return 55;
  case 5: return 66;
  case 6: return 77;
  case 7: return 88;
  case 8: return 99;
  case 9: return 111;
  default: return -1;
  }
}

volatile int vi = 2, vx = 7;

/* 模块级汇编：验证 .word/.long/.quad 里的 符号值 / label+offset / label1-label2 */
__asm__(".section .rodata\n"
        ".globl diff_table\n"
        "diff_table:\n"
        ".long f_add - f_sub\n"
        ".long f_sub + 8\n"
        ".word f_add\n"
        ".quad f_sub\n"
        ".text\n");

extern int diff_table[8];

int main(void) {
  unsigned fa = (unsigned)(unsigned long)f_add;
  unsigned fs = (unsigned)(unsigned long)f_sub;
  if (diff_table[0] != (int)(fa - fs))
    return 7;
  if (diff_table[1] != (int)(fs + 8))
    return 8;
  if (diff_table[2] != (int)fa)
    return 9;
  if ((unsigned)diff_table[3] != fs || diff_table[4] != 0)
    return 10;

  int i = vi;
  if (call_fn(i, vx) != 14)
    return 1;
  if (call_fn(0, vx) != 17)
    return 2;
  if (call_fn(1, vx) != 4)
    return 3;
  if (msg_len(0) != 4 || msg_len(1) != 3 || msg_len(2) != 3 || msg_len(3) != 5)
    return 4;
  int base = vi - 2;
  if (sw(base + 0) != 11 || sw(base + 3) != 44 || sw(base + 9) != 111)
    return 5;
  if (sw(base + 10) != -1)
    return 6;
  return 0;
}
