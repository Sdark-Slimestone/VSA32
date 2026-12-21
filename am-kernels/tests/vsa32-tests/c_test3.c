int gvar = 5;
static const int arr[4] = {10, 20, 30, 40};

__attribute__((noinline)) int f(int i) { return arr[i] + gvar; }

int main(void) {
  int s = 0;
  for (int i = 0; i < 4; i++)
    s += f(i);
  return s == 120 ? 0 : 1;
}
