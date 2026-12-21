/* VSA32 libc test: printf / snprintf / sprintf formatting engine.
 * Expected strings were produced by host glibc printf for the same format
 * strings and values (ties-to-even rounding, glibc nan/inf/pointer style). */
#include <limits.h>
#include <math.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

static int failures;
static int checks;

static void report(const char *fmt, const char *want, const char *got,
                   int n, int want_n, int line) {
  checks++;
  if (strcmp(got, want) != 0 || n != want_n) {
    printf("FAIL line %d fmt [%s]: got [%s] (n=%d) want [%s] (n=%d)\n", line,
           fmt, got, n, want, want_n);
    failures++;
  }
}

#define SETUP char b[512]; int n
#define CALL(...) (n = snprintf(b, sizeof b, __VA_ARGS__), b)

static void chk_0(const char *fmt, const char *want, int line) {
  SETUP;
  n = snprintf(b, sizeof b, fmt);
  report(fmt, want, b, n, (int)strlen(want), line);
}
static void chk_i(const char *fmt, const char *want, int v, int line) {
  SETUP;
  CALL(fmt, v);
  report(fmt, want, b, n, (int)strlen(want), line);
}
static void chk_u(const char *fmt, const char *want, unsigned v, int line) {
  SETUP;
  CALL(fmt, v);
  report(fmt, want, b, n, (int)strlen(want), line);
}
static void chk_l(const char *fmt, const char *want, long v, int line) {
  SETUP;
  CALL(fmt, v);
  report(fmt, want, b, n, (int)strlen(want), line);
}
static void chk_ul(const char *fmt, const char *want, unsigned long v, int line) {
  SETUP;
  CALL(fmt, v);
  report(fmt, want, b, n, (int)strlen(want), line);
}
static void chk_ll(const char *fmt, const char *want, long long v, int line) {
  SETUP;
  CALL(fmt, v);
  report(fmt, want, b, n, (int)strlen(want), line);
}
static void chk_ull(const char *fmt, const char *want, unsigned long long v,
                    int line) {
  SETUP;
  CALL(fmt, v);
  report(fmt, want, b, n, (int)strlen(want), line);
}
static void chk_sz(const char *fmt, const char *want, size_t v, int line) {
  SETUP;
  CALL(fmt, v);
  report(fmt, want, b, n, (int)strlen(want), line);
}
static void chk_pd(const char *fmt, const char *want, ptrdiff_t v, int line) {
  SETUP;
  CALL(fmt, v);
  report(fmt, want, b, n, (int)strlen(want), line);
}
static void chk_d(const char *fmt, const char *want, double v, int line) {
  SETUP;
  CALL(fmt, v);
  report(fmt, want, b, n, (int)strlen(want), line);
}
static void chk_s(const char *fmt, const char *want, const char *v, int line) {
  SETUP;
  CALL(fmt, v);
  report(fmt, want, b, n, (int)strlen(want), line);
}
static void chk_c(const char *fmt, const char *want, int v, int line) {
  SETUP;
  CALL(fmt, v);
  report(fmt, want, b, n, (int)strlen(want), line);
}
static void chk_p(const char *fmt, const char *want, void *v, int line) {
  SETUP;
  CALL(fmt, v);
  report(fmt, want, b, n, (int)strlen(want), line);
}
static void chk_ii(const char *fmt, const char *want, int a, int b0, int line) {
  SETUP;
  CALL(fmt, a, b0);
  report(fmt, want, b, n, (int)strlen(want), line);
}
static void chk_iii(const char *fmt, const char *want, int a, int b0, int c,
                    int line) {
  SETUP;
  CALL(fmt, a, b0, c);
  report(fmt, want, b, n, (int)strlen(want), line);
}
static void chk_di(const char *fmt, const char *want, double v, int p,
                   int line) {
  SETUP;
  CALL(fmt, p, v);
  report(fmt, want, b, n, (int)strlen(want), line);
}
static void chk_dii(const char *fmt, const char *want, int w, int p, double v,
                    int line) {
  SETUP;
  CALL(fmt, w, p, v);
  report(fmt, want, b, n, (int)strlen(want), line);
}
static void chk_di_str(const char *fmt, const char *want, int v, const char *s,
                       int c, double d, int line) {
  SETUP;
  CALL(fmt, v, s, c, d);
  report(fmt, want, b, n, (int)strlen(want), line);
}

#define C0(fmt, want) chk_0(fmt, want, __LINE__)
#define CI(fmt, want, v) chk_i(fmt, want, v, __LINE__)
#define CU(fmt, want, v) chk_u(fmt, want, v, __LINE__)
#define CL(fmt, want, v) chk_l(fmt, want, v, __LINE__)
#define CUL(fmt, want, v) chk_ul(fmt, want, v, __LINE__)
#define CLL(fmt, want, v) chk_ll(fmt, want, v, __LINE__)
#define CULL(fmt, want, v) chk_ull(fmt, want, v, __LINE__)
#define CSZ(fmt, want, v) chk_sz(fmt, want, v, __LINE__)
#define CPD(fmt, want, v) chk_pd(fmt, want, v, __LINE__)
#define CD(fmt, want, v) chk_d(fmt, want, v, __LINE__)
#define CS(fmt, want, v) chk_s(fmt, want, v, __LINE__)
#define CC(fmt, want, v) chk_c(fmt, want, v, __LINE__)
#define CP(fmt, want, v) chk_p(fmt, want, v, __LINE__)
#define CII(fmt, want, a, b) chk_ii(fmt, want, a, b, __LINE__)
#define CIII(fmt, want, a, b, c) chk_iii(fmt, want, a, b, c, __LINE__)
#define CDI(fmt, want, v, p) chk_di(fmt, want, v, p, __LINE__)
#define CDII(fmt, want, w, p, v) chk_dii(fmt, want, w, p, v, __LINE__)
#define CDS(fmt, want, v, s, c, d) chk_di_str(fmt, want, v, s, c, d, __LINE__)

int main(void) {
  double negzero = -0.0;
  char sbuf[64];
  int n;

  /* integers: flags, width, precision, length */
  CI("%d", "0", 0);
  CI("%d", "42", 42);
  CI("%d", "-42", -42);
  CI("%i", "-2147483648", INT_MIN);
  CI("%5d", "   42", 42);
  CI("%-5d", "42   ", 42);
  CI("%05d", "-0042", -42);
  CI("%+d", "+42", 42);
  CI("% d", " 42", 42);
  CI("%.5d", "00042", 42);
  CI("%8.5d", "  -00042", -42);
  CI("%05.2d", "   07", 7);
  CU("%#x", "0x2a", 0x2au);
  CU("%#X", "0X2A", 0x2au);
  CU("%#x", "0", 0u);
  CU("%#o", "0", 0u);
  CU("%#o", "010", 8u);
  CU("%#o", "0777", 511u);
  CU("%#.0o", "0", 0u);
  CU("%08x", "0000002a", 0x2au);
  CU("%-8x", "2a      ", 0x2au);
  CI("%.0d", "", 0);
  CU("%u", "4294967295", 4294967295u);
  CI("%hhd", "44", 300);
  CU("%hhu", "255", (unsigned)-1);
  CI("%hd", "1", 65537);
  CU("%hu", "65535", (unsigned)-1);
  CL("%ld", "-123456", (long)-123456);
  CL("%ld", "123456", (long)123456);
  CUL("%lu", "4000000000", (unsigned long)4000000000u);
  CLL("%lld", "-9223372036854775808", (long long)LLONG_MIN);
  CLL("%lld", "9223372036854775807", (long long)LLONG_MAX);
  CULL("%llu", "18446744073709551615", (unsigned long long)ULLONG_MAX);
  CSZ("%zu", "12345", (size_t)12345);
  CPD("%zd", "-7", (ptrdiff_t)-7);
  /* integer digit-conversion edges (32-bit fast path and 64-bit base-1e6) */
  CI("%d", "2147483647", INT_MAX);
  CU("%u", "0", 0u);
  CU("%x", "deadbeef", 0xdeadbeefu);
  CU("%#X", "0XFFFFFFFF", 0xffffffffu);
  CU("%o", "37777777777", 4294967295u);
  CU("%#o", "037777777777", 4294967295u);
  CI("%d", "100", 100);
  CI("%d", "99", 99);
  CI("%d", "-999", -999);
  CU("%u", "1234567890", 1234567890u);
  CU("%u", "4000000000", 4000000000u);
  CU("%10x", "  deadbeef", 0xdeadbeefu);
  CU("%010x", "00deadbeef", 0xdeadbeefu);
  CU("%.10x", "00deadbeef", 0xdeadbeefu);
  CULL("%llu", "4294967296", 4294967296ULL);
  CULL("%llu", "1000000000000000000", 1000000000000000000ULL);
  CULL("%llu", "10000000000000000000", 10000000000000000000ULL);
  CULL("%llu", "12345678901234567890", 12345678901234567890ULL);
  CULL("%llu", "999999999999999999", 999999999999999999ULL);
  CULL("%llu", "1000001", 1000001ULL);
  CULL("%llu", "10000000000000000001", 10000000000000000001ULL);
  CLL("%lld", "-4294967296", (long long)-4294967296LL);
  CLL("%lld", "-1234567890123456789", (long long)-1234567890123456789LL);
  CULL("%llx", "123456789abcdef0", 0x123456789abcdef0ULL);
  CULL("%#llX", "0X123456789ABCDEF0", 0x123456789abcdef0ULL);
  CULL("%llo", "1777777777777777777777", 0xffffffffffffffffULL);
  CULL("%#llo", "01777777777777777777777", 0xffffffffffffffffULL);
  CULL("%llo", "40000000000", 0x100000000ULL);
  CULL("%.5llu", "00001", 1ULL);
  CULL("%.0llu", "", 0ULL);
  CULL("%25llu", "                        1", 1ULL);
  CULL("%-25llu", "1                        ", 1ULL);
  CULL("%.25llu", "0000000000000000000000001", 1ULL);
  CII("%*d", "    42", 6, 42);
  CII("%-*d", "42    ", 6, 42);
  CII("%.*d", "0042", 4, 42);
  CIII("%*.*d", "    0042", 8, 4, 42);
  CII("%*d", "42    ", -6, 42);
  C0("100%%", "100%");
  /* chars / strings */
  CC("%c", "A", 'A');
  CC("%4c", "   A", 'A');
  CC("%-4c", "A   ", 'A');
  CS("%s", "hello", "hello");
  CS("%10s", "     hello", "hello");
  CS("%-10s", "hello     ", "hello");
  CS("%.3s", "hel", "hello");
  CS("%10.3s", "       hel", "hello");
  CS("%s", "(null)", (const char *)0);
  /* pointers */
  CP("%p", "0x1234", (void *)0x1234);
  CP("%p", "(nil)", (void *)0);
  CP("%10p", "    0x1234", (void *)0x1234);
  /* floating point: %f */
  CD("%f", "3.141593", 3.14159265358979);
  CD("%.2f", "3.14", 3.14159);
  CD("%.0f", "2", 2.5);
  CD("%.0f", "4", 3.5);
  CD("%.0f", "0", 0.5);
  CD("%.0f", "2", 1.5);
  CD("%08.2f", "-0003.50", -3.5);
  CD("%+f", "+1.000000", 1.0);
  CD("% f", " 1.000000", 1.0);
  CD("%#.0f", "2.", 2.0);
  CD("%.1f", "0.2", 0.25);
  CD("%.1f", "0.8", 0.75);
  CD("%.1f", "1.2", 1.25);
  CD("%.2f", "100000000000000000000.00", 1e20);
  CD("%f", "0.000000", 1e-7);
  CD("%.10f", "0.0000001000", 1e-7);
  CD("%.2f", "-2.67", -2.675);
  CD("%.50f",
     "0.10000000000000000555111512312578270211815834045410", 0.1);
  CD("%.20f", "0.10000000000000000555", 0.1);
  CD("%f", "0.000000", 1e-300);
  CD("%10.2f", "      3.50", 3.5);
  CD("%-10.2f", "3.50      ", 3.5);
  CDI("%.*f", "3.142", 3.14159, 3);
  CDII("%*.*f", "      3.14", 10, 2, 3.14159);
  /* %e */
  CD("%e", "1.234568e+04", 12345.678);
  CD("%.2e", "1.23e-03", 0.001234);
  CD("%.0e", "1e+01", 9.99);
  CD("%E", "1.234568E+04", 12345.678);
  CD("%.2e", "1.00e+300", 1e300);
  CD("%.3e", "1.000e-300", 1e-300);
  CD("%e", "4.940656e-324", 5e-324);
  CD("%e", "1.797693e+308", 1.7976931348623157e308);
  /* %g */
  CD("%g", "100000", 100000.0);
  CD("%g", "1e+06", 1000000.0);
  CD("%g", "0.0001", 0.0001);
  CD("%g", "1e-05", 0.00001);
  CD("%g", "123.456", 123.456);
  CD("%.3g", "1.23e+03", 1234.5);
  CD("%#g", "1.00000", 1.0);
  CD("%g", "0", 0.0);
  CD("%g", "-0", negzero);
  CD("%.0g", "0.5", 0.5);
  CD("%g", "1.5", 1.5);
  CD("%.4g", "1e+06", 999999.0);
  CD("%.4g", "0.0001", 0.0000999999);
  CD("%g", "1e+06", 9.999999e5);
  CD("%.15g", "3.14159265358979", 3.141592653589793);
  CD("%.17g", "0.10000000000000001", 0.1);
  CD("%#.3g", "1.23e+03", 1234.0);
  CD("%#.3g", "1.00", 1.0);
  /* specials */
  CD("%f", "inf", (double)INFINITY);
  CD("%f", "-inf", (double)-INFINITY);
  CD("%f", "nan", (double)NAN);
  CD("%F", "INF", (double)INFINITY);
  CD("%F", "NAN", (double)NAN);
  CD("%+f", "+nan", (double)NAN);
  CD("% f", " nan", (double)NAN);
  CD("%08.2f", "     inf", (double)INFINITY);
  CD("%f", "-0.000000", negzero);
  CD("%.2e", "-0.00e+00", negzero);
  /* mixed */
  CDS("%d-%s-%c-%.1f", "7-x-y-2.2", 7, "x", 'y', 2.25);

  /* snprintf truncation and return value */
  memset(sbuf, 'X', sizeof sbuf);
  n = snprintf(sbuf, 5, "%s", "hello");
  if (n != 5 || strcmp(sbuf, "hell") != 0) {
    printf("FAIL snprintf trunc: n=%d buf=[%s]\n", n, sbuf);
    failures++;
  }
  checks++;
  n = snprintf(sbuf, 1, "%d", 123);
  if (n != 3 || sbuf[0] != 0) {
    printf("FAIL snprintf n=1: n=%d buf0=%d\n", n, (int)sbuf[0]);
    failures++;
  }
  checks++;
  n = snprintf(0, 0, "%d", 12345);
  if (n != 5) {
    printf("FAIL snprintf NULL,0: n=%d\n", n);
    failures++;
  }
  checks++;
  n = sprintf(sbuf, "[%d]", 7);
  if (n != 3 || strcmp(sbuf, "[7]") != 0) {
    printf("FAIL sprintf: n=%d buf=[%s]\n", n, sbuf);
    failures++;
  }
  checks++;

  if (failures) {
    printf("c_printf: %d/%d checks failed\n", failures, checks);
    return 1;
  }
  printf("c_printf OK (%d checks)\n", checks);
  return 0;
}
