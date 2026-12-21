/* i64 支持：参数/返回值（两个 32 位寄存器传递）、算术、比较、移位、全局变量、
 * 局部数组、强制转换；不依赖 libc。 */
long long g64 = 0x123456789abcdef0LL;
unsigned long long gu64 = 0xfedcba9876543210ULL;

__attribute__((noinline)) long long add64(long long a, long long b) {
  return a + b;
}

__attribute__((noinline)) unsigned long long mul64(unsigned long long a,
                                                   unsigned long long b) {
  return a * b;
}

__attribute__((noinline)) long long sub64(long long a, long long b) {
  return a - b;
}

__attribute__((noinline)) unsigned long long shl64(unsigned long long a, int s) {
  return a << s;
}

__attribute__((noinline)) unsigned long long shr64(unsigned long long a, int s) {
  return a >> s;
}

__attribute__((noinline)) long long sar64(long long a, int s) { return a >> s; }

__attribute__((noinline)) int cmp64(long long a, long long b) {
  if (a < b)
    return -1;
  if (a > b)
    return 1;
  return 0;
}

__attribute__((noinline)) int cmp64u(unsigned long long a,
                                     unsigned long long b) {
  return a < b;
}

__attribute__((noinline)) long long load_store64(long long *p, long long v) {
  long long old = *p;
  *p = v;
  return old;
}

__attribute__((noinline)) int cast64(long long v) { return (int)v; }

/* libgcc 风格的 64 位移位辅助：可变移位量时 LLVM 生成对它们的调用。
 * 只用 32 位运算和常量移位（常量移位由后端内联展开），避免自递归。 */
__attribute__((noinline)) unsigned long long __ashldi3(unsigned long long a,
                                                       int b) {
  unsigned int lo = (unsigned int)a;
  unsigned int hi = (unsigned int)(a >> 32);
  b &= 63;
  if (b >= 32) {
    hi = lo << (b - 32);
    lo = 0;
  } else if (b > 0) {
    hi = (hi << b) | (lo >> (32 - b));
    lo <<= b;
  }
  return ((unsigned long long)hi << 32) | (unsigned long long)lo;
}

__attribute__((noinline)) unsigned long long __lshrdi3(unsigned long long a,
                                                       int b) {
  unsigned int lo = (unsigned int)a;
  unsigned int hi = (unsigned int)(a >> 32);
  b &= 63;
  if (b >= 32) {
    lo = hi >> (b - 32);
    hi = 0;
  } else if (b > 0) {
    lo = (lo >> b) | (hi << (32 - b));
    hi >>= b;
  }
  return ((unsigned long long)hi << 32) | (unsigned long long)lo;
}

__attribute__((noinline)) long long __ashrdi3(long long a, int b) {
  unsigned int lo = (unsigned int)a;
  unsigned int hi = (unsigned int)((unsigned long long)a >> 32);
  unsigned int sign = (unsigned int)((int)hi >> 31);
  b &= 63;
  if (b >= 32) {
    lo = (unsigned int)((int)hi >> (b - 32));
    hi = sign;
  } else if (b > 0) {
    lo = (lo >> b) | (hi << (32 - b));
    hi = (unsigned int)((int)hi >> b);
  }
  return (long long)(((unsigned long long)hi << 32) | lo);
}

int main(void) {
  long long x = g64;
  if (add64(x, 0x10) != 0x123456789abcdf00LL)
    return 1;
  if (sub64(x, 0x20) != 0x123456789abcded0LL)
    return 2;
  if (cmp64(-5, 3) != -1 || cmp64(3, 3) != 0 || cmp64(7000000000LL, 3) != 1)
    return 3;
  if (cmp64u(1ULL, 2ULL) != 1 || cmp64u(0xffffffffULL, 2ULL) != 0)
    return 4;
  if (shl64(1ULL, 40) != 0x10000000000ULL)
    return 5;
  if (shr64(0x8000000000000000ULL, 60) != 8ULL)
    return 6;
  if (sar64(-16LL, 2) != -4LL)
    return 7;
  if (mul64(0x100000000ULL, 0x100000000ULL) != 0ULL)
    return 8; /* 2^64 截断为 0 */
  if (mul64(1000000ULL, 1000000ULL) != 1000000000000ULL)
    return 9;
  if (cast64(0x1234567887654321LL) != 0x87654321)
    return 10;
  long long arr[4];
  for (int i = 0; i < 4; i++)
    arr[i] = (long long)i * 10000000000LL + 7;
  if (arr[3] != 30000000007LL)
    return 11;
  if (load_store64(&arr[1], -1LL) != 10000000007LL)
    return 12;
  if (arr[1] != -1LL)
    return 13;
  gu64 += 0x10ULL;
  if ((gu64 >> 32) != 0xfedcba98ULL)
    return 14;
  return 0;
}
