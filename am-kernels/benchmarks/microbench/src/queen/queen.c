#include <benchmark.h>

static unsigned int FULL;

/* 迭代版 N 皇后计数：VSA32 的窗口 ABI 只有 8 个窗口，递归 dfs 在 8 皇后
 * 时深度会超过上限（窗口溢出 trap）。这里用显式栈做同样的位运算 DFS，
 * 叶子数（解数）与校验和保持不变。 */
struct qframe {
  unsigned int row, ld, rd, pos;
};

static unsigned int dfs(unsigned int row, unsigned int ld, unsigned int rd) {
  struct qframe st[32];
  int sp = 0;
  unsigned int ans = 0;
  st[sp].row = row;
  st[sp].ld = ld;
  st[sp].rd = rd;
  st[sp].pos = FULL & (~(row | ld | rd));
  sp++;
  while (sp > 0) {
    struct qframe *f = &st[sp - 1];
    if (f->row == FULL) {
      ans += 1;
      sp--;
      continue;
    }
    if (f->pos == 0) {
      sp--;
      continue;
    }
    {
      unsigned int p = (f->pos & (~f->pos + 1));
      f->pos -= p;
      st[sp].row = f->row | p;
      st[sp].ld = (f->ld | p) << 1;
      st[sp].rd = (f->rd | p) >> 1;
      st[sp].pos = FULL & (~(st[sp].row | st[sp].ld | st[sp].rd));
      sp++;
    }
  }
  return ans;
}

static unsigned int ans;

void bench_queen_prepare() {
  ans = 0;
  FULL = (1 << setting->size) - 1;
}

void bench_queen_run() { ans = dfs(0, 0, 0); }

int bench_queen_validate() { return ans == setting->checksum; }
