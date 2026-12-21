#ifndef VSA_KLIB_MACROS_H
#define VSA_KLIB_MACROS_H

#include <stdint.h>

/* AM klib 的常用宏（microbench 等使用）。 */
#define ROUNDUP(a, sz)                                                         \
  ((((uintptr_t)(a)) + (sz) - 1) & ~((uintptr_t)(sz) - 1))
#define LENGTH(arr) (sizeof(arr) / sizeof((arr)[0]))

#endif
