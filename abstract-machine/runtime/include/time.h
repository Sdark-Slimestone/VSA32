#ifndef _VSA_TIME_H
#define _VSA_TIME_H

#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef long time_t;
typedef long clock_t;

#define CLOCKS_PER_SEC 1000000L

/* The VSA32 platform has no wall clock: time() is derived from the machine
 * timer (CLINT mtime at 0x0200BFF8, 1 tick per emulated cycle, treated as
 * 1 MHz for seconds).  clock() returns the low 32 bits of mtime. */
time_t time(time_t *tloc);
clock_t clock(void);
double difftime(time_t time1, time_t time0);

struct tm {
  int tm_sec, tm_min, tm_hour, tm_mday, tm_mon, tm_year;
  int tm_wday, tm_yday, tm_isdst;
};

#ifdef __cplusplus
}
#endif

#endif
