#include <benchmark.h>

static int N, *data;

void bench_qsort_prepare() {
  bench_srand(1);

  N = setting->size;

  data = bench_alloc(N * sizeof(int));
  for (int i = 0; i < N; i ++) {
    int a = bench_rand();
    int b = bench_rand();
    data[i] = (a << 16) | b;
  }
}

static void swap(int *a, int *b) {
  int t = *a;
  *a = *b;
  *b = t;
}

/* 迭代版 myqsort：VSA32 的窗口 ABI 只有 8 个窗口（调用深度上限约 6 层），
 * 原版递归版在 100 元素随机数据上会触发窗口溢出（trap cause=1）。这里用
 * 显式栈做同样的划分/交换，排序结果与校验和不变。 */
static void myqsort(int *a, int l, int r) {
  int stk[256][2];
  int sp = 0;
  int i, j, p, pivot;
  stk[sp][0] = l;
  stk[sp][1] = r;
  sp++;
  while (sp > 0) {
    sp--;
    l = stk[sp][0];
    r = stk[sp][1];
    if (l < r) {
      p = a[l];
      pivot = l;
      for (j = l + 1; j < r; j++) {
        if (a[j] < p) {
          swap(&a[++pivot], &a[j]);
        }
      }
      swap(&a[pivot], &a[l]);
      if (l < pivot) {
        stk[sp][0] = l;
        stk[sp][1] = pivot;
        sp++;
      }
      if (pivot + 1 < r) {
        stk[sp][0] = pivot + 1;
        stk[sp][1] = r;
        sp++;
      }
    }
  }
}

void bench_qsort_run() {
  myqsort(data, 0, N);
}

int bench_qsort_validate() {
  return checksum(data, data + N) == setting->checksum;
}
