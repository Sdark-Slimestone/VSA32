__attribute__((noinline)) int add(int a, int b) { return a + b; }

__attribute__((noinline)) int sum(int n) {
  int s = 0;
  for (int i = 1; i <= n; i++)
    s += i;
  return s;
}

int main(void) {
  int x = add(3, 4);
  int y = sum(10);
  if (x != 7)
    return 1;
  if (y != 55)
    return 2;
  return 0;
}
