/* 内联 memcpy / memset / memmove：-O1 下小块（<= 32 字节）由
 * MaxStoresPerMemcpy/Memset/Memmove 展开成 lw/sw/lb/sb 序列，不产生
 * 对 memcpy/memset/memmove 的 libcall（本环境没有 libc）。 */

struct S {
  int a[8]; /* 32 字节 */
};

__attribute__((noinline)) void copy_s(struct S *d, const struct S *s) {
  __builtin_memcpy(d, s, sizeof(struct S));
}

__attribute__((noinline)) void assign_s(struct S *d, const struct S *s) {
  *d = *s;
}

__attribute__((noinline)) void fill_s(struct S *d, int v) {
  __builtin_memset(d, v, sizeof(struct S));
}

__attribute__((noinline)) void move_s(struct S *d, const struct S *s) {
  __builtin_memmove(d, s, sizeof(struct S));
}

struct S gsrc = {{1, 2, 3, 4, 5, 6, 7, 8}};
struct S gdst, gdst2, gdst3, gdst4;
volatile int vbyte = 0x5A;

int main(void) {
  int check = 0;
  for (int i = 0; i < 8; i++)
    check += gsrc.a[i] * (i + 1);

  copy_s(&gdst, &gsrc);
  int s = 0;
  for (int i = 0; i < 8; i++)
    s += gdst.a[i] * (i + 1);
  if (s != check)
    return 1;

  assign_s(&gdst2, &gsrc);
  s = 0;
  for (int i = 0; i < 8; i++)
    s += gdst2.a[i];
  if (s != 36)
    return 2;

  fill_s(&gdst3, vbyte);
  unsigned char *p = (unsigned char *)&gdst3;
  for (int i = 0; i < 32; i++)
    if (p[i] != 0x5A)
      return 3;

  move_s(&gdst4, &gsrc);
  s = 0;
  for (int i = 0; i < 8; i++)
    s += gdst4.a[i] * (i + 1);
  if (s != check)
    return 4;
  return 0;
}
