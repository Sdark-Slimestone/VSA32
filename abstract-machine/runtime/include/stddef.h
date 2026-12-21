#ifndef _VSA_STDDEF_H
#define _VSA_STDDEF_H

/* VSA32 (ilp32) freestanding <stddef.h> */

typedef unsigned int size_t;
typedef int ptrdiff_t;
#ifndef __cplusplus
typedef int wchar_t;
#endif

#ifndef __cplusplus
typedef struct {
  long long __max_align_ll;
  double __max_align_d;
} max_align_t;
#endif

#ifndef NULL
#define NULL ((void *)0)
#endif

#define offsetof(type, member) __builtin_offsetof(type, member)

#endif
