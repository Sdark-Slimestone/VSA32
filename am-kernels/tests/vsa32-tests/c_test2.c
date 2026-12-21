__attribute__((noinline)) int g(char *p, int n) {
  int s = 0;
  for (int i = 0; i < n; i++)
    s += p[i];
  return s;
}

int main(void) {
  char buf[8];
  for (int i = 0; i < 8; i++)
    buf[i] = i + 1;
  return g(buf, 8) == 36 ? 0 : 1;
}
