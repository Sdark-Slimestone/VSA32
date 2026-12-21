#include <stdio.h>
volatile int sink;
__attribute__((noinline)) static int rec(int n) {
  int x = n * 3 + 1;
  if (n <= 0) return 1;
  int r = rec(n - 1);
  sink = r;
  return r + x;
}
int main(void) {
  printf("rec=%d sink=%d\n", rec(14), sink);
  return 0;
}
