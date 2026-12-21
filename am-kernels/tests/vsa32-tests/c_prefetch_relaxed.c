/* VSA32-128 relaxed auto-prefetch shape coverage.
 *
 * Build with -O1 + the benchmark unroll flags and llc
 *   -vsa32-disable-swp [-vsa32-prefetch-relaxed].
 * The relaxed pass must recognise the unrolled load[base+imm] streams,
 * multiple streams/arrays, nested (2D) inner loops, guarded ALU (keeping
 * guarded loads as ordinary loads), read-array/write-elsewhere stores and
 * same-address read-modify-write stores.  All results are checked against a
 * volatile reference loop; exit 0 = pass.
 */
static int A[128], B[128], C[128];
static int OUT[128];
static int MAT[8][16];

volatile int vn = 64;

__attribute__((noinline)) int sum_unrolled(const int *p, int n) {
  int s = 0;
#pragma clang loop unroll_count(4)
  for (int i = 0; i < n; i++)
    s += p[i];
  return s;
}

__attribute__((noinline)) int sum_two_unrolled(const int *a, const int *b,
                                               int n) {
  int s = 0;
#pragma clang loop unroll_count(2)
  for (int i = 0; i < n; i++)
    s += a[i] + b[i];
  return s;
}

__attribute__((noinline)) int sum_2d_row(int rows, int cols) {
  int s = 0;
  for (int r = 0; r < rows; r++)
    for (int c = 0; c < cols; c++)
      s += MAT[r][c];
  return s;
}

__attribute__((noinline)) int sum_2d_col(int rows, int cols) {
  int s = 0;
  for (int c = 0; c < cols; c++)
    for (int r = 0; r < rows; r++)
      s += MAT[r][c];
  return s;
}

__attribute__((noinline)) void copy_add(const int *a, int *out, int n) {
#pragma clang loop unroll_count(2)
  for (int i = 0; i < n; i++)
    out[i] = a[i] + 1;
}

__attribute__((noinline)) void add_const(int *p, int n, int v) {
#pragma clang loop unroll_count(2)
  for (int i = 0; i < n; i++)
    p[i] += v;
}

__attribute__((noinline)) int guarded_mixed(const int *p, int n, int mask) {
  int s = 0;
#pragma clang loop unroll_count(2)
  for (int i = 0; i < n; i++) {
    if ((i & mask) == 0)
      s += p[i];
    else
      s -= p[i] >> 1;
  }
  return s;
}

__attribute__((noinline)) int guarded_load(const int *p, int n, int mask) {
  int s = 0;
#pragma clang loop unroll_count(2)
  for (int i = 0; i < n; i++) {
    int v = ((i & mask) == 0) ? p[i] : 0;
    s += v;
  }
  return s;
}

static int ref_sum(const int *p, int n) {
  volatile int s = 0;
  for (int i = 0; i < n; i++)
    s = s + p[i];
  return s;
}

static int ref_sum2(const int *a, const int *b, int n) {
  volatile int s = 0;
  for (int i = 0; i < n; i++)
    s = s + a[i] + b[i];
  return s;
}

static int ref_2d_row(int rows, int cols) {
  volatile int s = 0;
  for (int r = 0; r < rows; r++)
    for (int c = 0; c < cols; c++)
      s = s + MAT[r][c];
  return s;
}

static int ref_2d_col(int rows, int cols) {
  volatile int s = 0;
  for (int c = 0; c < cols; c++)
    for (int r = 0; r < rows; r++)
      s = s + MAT[r][c];
  return s;
}

static int ref_guarded(const int *p, int n, int mask) {
  volatile int s = 0;
  for (int i = 0; i < n; i++) {
    if ((i & mask) == 0)
      s = s + p[i];
    else
      s = s - (p[i] >> 1);
  }
  return s;
}

static int ref_guarded_load(const int *p, int n, int mask) {
  volatile int s = 0;
  for (int i = 0; i < n; i++) {
    int v = ((i & mask) == 0) ? p[i] : 0;
    s = s + v;
  }
  return s;
}

int main(void) {
  for (int i = 0; i < 128; i++) {
    A[i] = (i * 7) % 19 - 9;
    B[i] = (i * 5) % 13 - 6;
    C[i] = 0;
  }
  for (int r = 0; r < 8; r++)
    for (int c = 0; c < 16; c++)
      MAT[r][c] = (r + 1) * 10 + c;
  int n = vn; /* 64, runtime unknown */
  int ns[] = {0, 1, 7, 64, 67};
  for (int k = 0; k < 5; k++) {
    int m = ns[k];
    if (sum_unrolled(A, m) != ref_sum(A, m)) return 1;
    if (sum_two_unrolled(A, B, m) != ref_sum2(A, B, m)) return 2;
    if (guarded_mixed(A, m, 1) != ref_guarded(A, m, 1)) return 3;
    if (guarded_mixed(A, m, 3) != ref_guarded(A, m, 3)) return 4;
    if (guarded_load(A, m, 1) != ref_guarded_load(A, m, 1)) return 5;
    if (guarded_load(A, m, 3) != ref_guarded_load(A, m, 3)) return 6;
  }
  for (int r = 0; r < 8; r++)
    for (int c = 0; c < 16; c++)
      MAT[r][c] = (r + 1) * 10 + c;
  int rows = (int)(vn / 8); /* 8 */
  int cols = 16;
  if (sum_2d_row(rows, cols) != ref_2d_row(rows, cols)) return 7;
  if (sum_2d_col(rows, cols) != ref_2d_col(rows, cols)) return 8;
  if (sum_2d_row(0, cols) != 0) return 9;
  if (sum_2d_row(rows, 0) != 0) return 10;
  if (sum_2d_col(0, cols) != 0) return 11;
  if (sum_2d_row(rows, 1) != ref_2d_row(rows, 1)) return 12;
  if (sum_2d_col(rows, 1) != ref_2d_col(rows, 1)) return 13;

  copy_add(A, OUT, n);
  for (int i = 0; i < n; i++) {
    int ref = A[i] + 1;
    if (OUT[i] != ref) return 14;
  }
  for (int i = 0; i < n; i++)
    OUT[i] = A[i];
  add_const(OUT, n, 9);
  for (int i = 0; i < n; i++) {
    int ref = A[i] + 9;
    if (OUT[i] != ref) return 15;
  }

  return 0;
}
