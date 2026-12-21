#ifndef VSA_STDLIB_H
#define VSA_STDLIB_H

#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif
void *malloc(size_t n);
void *calloc(size_t n, size_t size);
void *realloc(void *p, size_t n);
void free(void *p);
void exit(int code) __attribute__((noreturn));
void abort(void) __attribute__((noreturn));
int atoi(const char *s);
long atol(const char *s);
int abs(int x);
long labs(long x);
void qsort(void *base, size_t n, size_t size,
           int (*cmp)(const void *, const void *));
#ifdef __cplusplus
}
#endif

#endif
