int main(void) {
  int a = 5, b = 5, r = 0;
  asm volatile("pcmp.r p1, %1, %2, eq\n\t"
               "addi %0, g0, 7 ? p1"
               : "=r"(r)
               : "r"(a), "r"(b)
               : "memory");
  return r == 7 ? 0 : 1;
}
