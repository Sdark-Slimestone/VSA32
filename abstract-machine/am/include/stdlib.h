#ifndef VSA_STDLIB_H
#define VSA_STDLIB_H
#include <stddef.h>

void *malloc(size_t n);
void *calloc(size_t n, size_t sz);
void *realloc(void *p, size_t n);
void free(void *p);
int abs(int x);
long labs(long x);
int atoi(const char *s);
long strtol(const char *s, char **end, int base);
int rand(void);
void srand(unsigned int seed);
void exit(int code) __attribute__((__noreturn__));
void abort(void) __attribute__((__noreturn__));
#define RAND_MAX 0x7fffffff
#define EXIT_SUCCESS 0
#define EXIT_FAILURE 1
#endif
