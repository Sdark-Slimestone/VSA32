/* VSA32 SWP boundary regression: masked/small trip counts and 0/1/near-threshold
 * trips. These exercise the generic trip upper-bound skip and the segmented
 * startup/tail cost model without relying on benchmark names. Reference loops
 * are serialized with noinline volatile accesses so they cannot be pipelined.
 */
int swpb_A[128];

__attribute__((noinline)) int swpb_sum(const int *p, int n) {
  int s = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    s += p[i];
  return s;
}

/* Statically masked runtime-unroll remainder shape: k=(n+1)&7, so any SWP
 * kernel with Tmin>=8 is dead and must not be generated. */
__attribute__((noinline)) int swpb_masked8(const int *p, unsigned n) {
  unsigned k = (n + 1u) & 7u;
  int s = 0;
#pragma clang loop unroll(disable)
  for (unsigned i = 0; i < k; i++)
    s += p[i] * 3 + 1;
  return s;
}

__attribute__((noinline)) unsigned swpb_mask_u8(const unsigned char *p,
                                                 unsigned n) {
  unsigned k = (unsigned char)((n + 1u) & 15u);
  unsigned s = 0;
#pragma clang loop unroll(disable)
  for (unsigned char i = 0; i < k; i++)
    s += p[i] ^ (i + 1);
  return s;
}

__attribute__((noinline)) int swpb_tiny(const int *p, int n) {
  int s = 0;
#pragma clang loop unroll(disable)
  for (int i = 0; i < n; i++)
    s += p[i] + i;
  return s;
}

static volatile int swpb_sink;
__attribute__((noinline)) static void swpb_touch(int x) { swpb_sink = x; }

__attribute__((noinline)) static int swpb_ref_sum(const int *p, int n) {
  volatile int s = 0;
  for (int i = 0; i < n; i++) {
    swpb_touch(i);
    s = s + p[i];
  }
  return s;
}
__attribute__((noinline)) static int swpb_ref_masked8(const int *p,
                                                       unsigned n) {
  volatile int s = 0;
  unsigned k = (n + 1u) & 7u;
  for (unsigned i = 0; i < k; i++) {
    swpb_touch((int)i);
    s = s + p[i] * 3 + 1;
  }
  return s;
}
__attribute__((noinline)) static unsigned swpb_ref_mask_u8(
    const unsigned char *p, unsigned n) {
  volatile unsigned s = 0;
  unsigned k = (unsigned char)((n + 1u) & 15u);
  for (unsigned char i = 0; i < k; i++) {
    swpb_touch((int)i);
    s = s + (p[i] ^ (i + 1));
  }
  return s;
}
__attribute__((noinline)) static int swpb_ref_tiny(const int *p, int n) {
  volatile int s = 0;
  for (int i = 0; i < n; i++) {
    swpb_touch(i);
    s = s + p[i] + i;
  }
  return s;
}

int main(void) {
  unsigned char B[128];
  for (int i = 0; i < 128; i++) {
    swpb_A[i] = (i * 7) % 19 - 9;
    B[i] = (unsigned char)(i * 11 + 3);
  }
  for (int n = 0; n <= 40; n++) {
    if (swpb_sum(swpb_A, n) != swpb_ref_sum(swpb_A, n))
      return 1;
    if (swpb_tiny(swpb_A, n) != swpb_ref_tiny(swpb_A, n))
      return 2;
    if (swpb_masked8(swpb_A, (unsigned)n) !=
        swpb_ref_masked8(swpb_A, (unsigned)n))
      return 3;
    if (swpb_mask_u8(B, (unsigned)n) != swpb_ref_mask_u8(B, (unsigned)n))
      return 4;
  }
  /* n=0 and n=1 explicitly, plus a large trip that actually enters SWP. */
  static const unsigned extra[] = {0, 1, 2, 7, 8, 15, 16, 17, 63, 100, 127};
  for (unsigned k = 0; k < sizeof(extra) / sizeof(extra[0]); k++) {
    int n = (int)extra[k];
    if (swpb_sum(swpb_A, n) != swpb_ref_sum(swpb_A, n))
      return 5;
    if (swpb_tiny(swpb_A, n) != swpb_ref_tiny(swpb_A, n))
      return 6;
    if (swpb_masked8(swpb_A, extra[k]) != swpb_ref_masked8(swpb_A, extra[k]))
      return 7;
    if (swpb_mask_u8(B, extra[k]) != swpb_ref_mask_u8(B, extra[k]))
      return 8;
  }
  return 0;
}
