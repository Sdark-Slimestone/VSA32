#ifndef VSA_KLIB_H
#define VSA_KLIB_H

#include <stdint.h>
#include <stddef.h>
#include <stdbool.h>
#include <stdarg.h>
#include <am.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>

#ifndef NDEBUG
#define assert(cond)                                                           \
  do {                                                                         \
    if (!(cond))                                                               \
      halt(1);                                                                 \
  } while (0)
#else
#define assert(ignore) ((void)0)
#endif

#endif
