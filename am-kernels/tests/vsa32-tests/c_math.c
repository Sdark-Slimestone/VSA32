/* VSA32 libc test: math.h — fabs/floor/ceil/trunc/round/fmod/fmin/fmax/
 * copysign/sqrt/pow/exp/log/sin/cos/tan (double and float variants).
 * All checks live in main so that -O0 does not add an extra call level
 * (VSA32 spills to virtual windows after 6 nested calls; deep soft-float
 * helper chains are much slower once the window trap is involved). */
#include <errno.h>
#include <math.h>
#include <stdio.h>

static int failures;
static int checks;

#define CHECK(cond)                                                            \
  do {                                                                         \
    checks++;                                                                  \
    if (!(cond)) {                                                             \
      printf("FAIL %d: %s\n", __LINE__, #cond);                                \
      failures++;                                                              \
    }                                                                          \
  } while (0)

static int near(double got, double want, double tol) {
  double d = got - want;
  double m = want < 0 ? -want : want;
  if (d < 0)
    d = -d;
  if (m < 1.0)
    m = 1.0;
  if (got != got)
    return 0;
  return d <= tol * m;
}

static int nearf(float got, float want, float tol) {
  float d = got - want;
  float m = want < 0 ? -want : want;
  if (d < 0)
    d = -d;
  if (m < 1.0f)
    m = 1.0f;
  if (got != got)
    return 0;
  return d <= tol * m;
}

int main(void) {
  double negzero = -0.0;
  double pi = 3.14159265358979323846;
  double vals[8];
  double i;
  int k;

  /* ---- rounding / fabs / copysign ---- */
  vals[0] = 2.7;
  vals[1] = -2.7;
  vals[2] = 2.0;
  vals[3] = -2.0;
  vals[4] = 0.5;
  vals[5] = -0.5;
  vals[6] = 1.5;
  vals[7] = -1.5;
  CHECK(floor(2.7) == 2.0 && ceil(2.7) == 3.0 && trunc(2.7) == 2.0);
  CHECK(floor(-2.7) == -3.0 && ceil(-2.7) == -2.0 && trunc(-2.7) == -2.0);
  CHECK(round(2.4) == 2.0 && round(2.6) == 3.0);
  CHECK(round(-2.4) == -2.0 && round(-2.6) == -3.0);
  CHECK(round(0.5) == 1.0 && round(-0.5) == -1.0);
  CHECK(round(1.5) == 2.0 && round(2.5) == 3.0 && round(-2.5) == -3.0);
  CHECK(round(-0.4) == 0.0 && signbit(round(-0.4)));
  CHECK(trunc(-0.7) == 0.0 && signbit(trunc(-0.7)));
  CHECK(floor(negzero) == 0.0 && signbit(floor(negzero)));
  CHECK(ceil(-0.3) == 0.0 && signbit(ceil(-0.3)));
  CHECK(floor(1e20) == 1e20 && ceil(-1e20) == -1e20);
  CHECK(floor((double)INFINITY) == (double)INFINITY);
  CHECK(isnan(floor((double)NAN)));
  CHECK(floorf(2.7f) == 2.0f && ceilf(2.7f) == 3.0f && truncf(-2.7f) == -2.0f);
  CHECK(roundf(2.5f) == 3.0f && roundf(-2.5f) == -3.0f);
  for (k = 0; k < 8; k++)
    CHECK(floor(vals[k]) <= vals[k] && ceil(vals[k]) >= vals[k]);
  CHECK(fabs(-3.5) == 3.5 && fabs(3.5) == 3.5);
  CHECK(signbit(fabs(negzero)) == 0);
  CHECK(fabsf(-3.5f) == 3.5f);
  CHECK(copysign(3.0, -1.0) == -3.0 && copysign(-3.0, 1.0) == 3.0);
  CHECK(copysign(0.0, negzero) == 0.0 && signbit(copysign(0.0, negzero)));
  CHECK(copysignf(3.0f, -1.0f) == -3.0f);

  /* ---- fmod / fmin / fmax ---- */
  CHECK(fmod(5.5, 2.0) == 1.5);
  CHECK(fmod(-5.5, 2.0) == -1.5);
  CHECK(fmod(5.5, -2.0) == 1.5);
  CHECK(fmodf(5.5f, 2.0f) == 1.5f);
  CHECK(fmodf(-5.5f, 2.0f) == -1.5f);
  CHECK(isnan(fmod(1.0, 0.0)));
  CHECK(fmod(0.0, 2.0) == 0.0);
  CHECK(fmin(1.0, 2.0) == 1.0 && fmax(1.0, 2.0) == 2.0);
  CHECK(fmin((double)NAN, 2.0) == 2.0 && fmin(2.0, (double)NAN) == 2.0);
  CHECK(fmax((double)NAN, 2.0) == 2.0 && fmax(2.0, (double)NAN) == 2.0);
  CHECK(isnan(fmin((double)NAN, (double)NAN)));
  CHECK(signbit(fmin(negzero, 0.0)) && signbit(fmin(0.0, negzero)));
  CHECK(!signbit(fmax(negzero, 0.0)) && !signbit(fmax(0.0, negzero)));
  CHECK(fminf(-1.0f, 2.0f) == -1.0f && fmaxf(-1.0f, 2.0f) == 2.0f);
  CHECK(fminf((float)NAN, 3.0f) == 3.0f);

  /* ---- sqrt ---- */
  errno = 0;
  CHECK(near(sqrt(2.0), 1.4142135623730951, 1e-15));
  CHECK(sqrt(16.0) == 4.0 && sqrt(0.25) == 0.5 && sqrt(1.0) == 1.0);
  CHECK(sqrt(0.0) == 0.0 && !signbit(sqrt(0.0)));
  CHECK(sqrt(negzero) == 0.0 && signbit(sqrt(negzero)));
  CHECK(near(sqrt(1e300), 1e150, 1e-14));
  CHECK(near(sqrt(1e-300), 1e-150, 1e-14));
  CHECK(near(sqrt(2.2250738585072014e-308), 1.4916681462400413e-154, 1e-13));
  CHECK(near(sqrt(4.9406564584124654e-324), 2.2227587494850775e-162, 1e-12));
  CHECK(sqrt((double)INFINITY) == (double)INFINITY);
  CHECK(isnan(sqrt(-1.0)));
  CHECK(errno == EDOM);
  CHECK(nearf(sqrtf(2.0f), 1.4142135381698608f, 1e-6f));
  CHECK(sqrtf(9.0f) == 3.0f);
  CHECK(near(sqrt(3.0), 1.7320508075688772, 1e-15));
  CHECK(near(sqrt(0.001), 0.031622776601683791, 1e-15));

  /* ---- exp / log ---- */
  CHECK(exp(0.0) == 1.0);
  CHECK(near(exp(1.0), 2.7182818284590452354, 1e-14));
  CHECK(near(exp(-1.0), 0.3678794411714423216, 1e-14));
  CHECK(near(exp(10.0), 22026.465794806716516, 1e-14));
  CHECK(near(exp(0.5), 1.6487212707001281468, 1e-14));
  CHECK(near(exp(-10.0), 4.5399929762484854e-5, 1e-13));
  CHECK(near(exp(709.0), 8.218407461554972e307, 1e-12));
  CHECK(exp(710.0) == (double)INFINITY);
  CHECK(exp(-746.0) == 0.0);
  CHECK(isnan(exp((double)NAN)));
  CHECK(nearf(expf(1.0f), 2.7182817f, 1e-6f));
  CHECK(nearf(expf(-2.0f), 0.13533528f, 1e-6f));
  CHECK(near(log(1.0), 0.0, 1e-15));
  CHECK(near(log(2.7182818284590452354), 1.0, 1e-13));
  CHECK(near(log(10.0), 2.3025850929940456840, 1e-14));
  CHECK(near(log(0.5), -0.69314718055994530942, 1e-14));
  CHECK(near(log(1e300), 690.7755278982137, 1e-13));
  CHECK(near(log(1e-300), -690.7755278982137, 1e-13));
  CHECK(near(log(1.0000001), 9.999999500000033e-8, 1e-12));
  errno = 0;
  CHECK(log(0.0) == -(double)INFINITY);
  CHECK(errno == ERANGE);
  errno = 0;
  CHECK(isnan(log(-1.0)));
  CHECK(errno == EDOM);
  CHECK(log((double)INFINITY) == (double)INFINITY);
  CHECK(nearf(logf(10.0f), 2.3025851f, 1e-6f));
  CHECK(nearf(logf(0.5f), -0.69314718f, 1e-6f));

  /* ---- pow ---- */
  CHECK(pow(2.0, 10.0) == 1024.0);
  CHECK(pow(2.0, -3.0) == 0.125);
  CHECK(pow(-2.0, 3.0) == -8.0);
  CHECK(pow(-2.0, 2.0) == 4.0);
  CHECK(pow(-2.0, -3.0) == -0.125);
  CHECK(near(pow(9.0, 0.5), 3.0, 1e-14));
  CHECK(near(pow(2.0, 1.5), 2.8284271247461903, 1e-14));
  CHECK(pow(0.0, 0.0) == 1.0);
  CHECK(pow(5.0, 0.0) == 1.0);
  CHECK(pow(1.0, (double)NAN) == 1.0);
  CHECK(pow((double)NAN, 0.0) == 1.0);
  CHECK(pow(1.0, (double)INFINITY) == 1.0);
  CHECK(pow(0.5, (double)INFINITY) == 0.0);
  CHECK(pow(2.0, -(double)INFINITY) == 0.0);
  CHECK(pow(2.0, (double)INFINITY) == (double)INFINITY);
  CHECK(pow(0.0, 2.0) == 0.0);
  CHECK(pow(0.0, -2.0) == (double)INFINITY);
  CHECK(signbit(pow(negzero, 3.0)) && pow(negzero, 2.0) == 0.0);
  errno = 0;
  CHECK(isnan(pow(-1.0, 0.5)));
  CHECK(errno == EDOM);
  CHECK(isnan(pow((double)NAN, 2.0)));
  CHECK(near(pow(1e100, 3.0), 1e300, 1e-13));
  CHECK(pow(10.0, 309.0) == (double)INFINITY);
  CHECK(nearf(powf(2.0f, 10.0f), 1024.0f, 1e-6f));

  /* ---- sin / cos / tan ---- */
  CHECK(sin(0.0) == 0.0 && !signbit(sin(0.0)));
  CHECK(sin(negzero) == 0.0 && signbit(sin(negzero)));
  CHECK(cos(0.0) == 1.0);
  CHECK(near(sin(1.0), 0.84147098480789650665, 1e-14));
  CHECK(near(cos(1.0), 0.54030230586813971740, 1e-14));
  CHECK(near(sin(-1.0), -0.84147098480789650665, 1e-14));
  CHECK(near(cos(-1.0), 0.54030230586813971740, 1e-14));
  CHECK(near(sin(pi / 2.0), 1.0, 1e-14));
  CHECK(near(sin(pi), 0.0, 1e-14));
  CHECK(near(cos(pi), -1.0, 1e-14));
  CHECK(near(cos(pi / 2.0), 0.0, 1e-14));
  CHECK(near(sin(2.0 * pi), 0.0, 1e-13));
  CHECK(near(sin(100.0), -0.5063656411097588, 1e-12));
  CHECK(near(cos(100.0), 0.8623188722876839, 1e-12));
  CHECK(near(tan(1.0), 1.5574077246549023, 1e-13));
  CHECK(near(sin(3.0), 0.1411200080598672, 1e-14));
  CHECK(near(cos(3.0), -0.9899924966004454, 1e-14));
  for (i = -1.0; i <= 1.0; i += 1.0) {
    double s = sin(i), c = cos(i);
    CHECK(near(s * s + c * c, 1.0, 1e-13));
  }
  CHECK(isnan(sin((double)INFINITY)));
  CHECK(isnan(cos((double)NAN)));
  CHECK(nearf(sinf(1.0f), 0.84147096f, 1e-6f));
  CHECK(nearf(cosf(1.0f), 0.54030228f, 1e-6f));
  CHECK(nearf(tanf(1.0f), 1.5574077f, 1e-6f));

  if (failures) {
    printf("c_math: %d/%d checks failed\n", failures, checks);
    return 1;
  }
  printf("c_math OK (%d checks)\n", checks);
  return 0;
}
