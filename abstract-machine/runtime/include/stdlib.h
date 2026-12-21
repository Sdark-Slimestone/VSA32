#ifndef _VSA_STDLIB_H
#define _VSA_STDLIB_H

#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

#define EXIT_SUCCESS 0
#define EXIT_FAILURE 1
#define RAND_MAX 0x7fffffff

/* Memory allocation: 16-byte aligned; heap lives at 0x81000000..0x83000000. */
void *malloc(size_t n);
void *calloc(size_t n, size_t size);
void *realloc(void *p, size_t n);
void free(void *p);

/* Process control */
void exit(int code) __attribute__((noreturn));
void _Exit(int code) __attribute__((noreturn));
void abort(void) __attribute__((noreturn));
int atexit(void (*func)(void));

/* Integer arithmetic */
int abs(int x);
long labs(long x);
long long llabs(long long x);

/* String to integer */
int atoi(const char *s);
long atol(const char *s);
long long atoll(const char *s);
long strtol(const char *s, char **endptr, int base);
unsigned long strtoul(const char *s, char **endptr, int base);
long long strtoll(const char *s, char **endptr, int base);
unsigned long long strtoull(const char *s, char **endptr, int base);

/* Pseudo-random numbers (deterministic 64-bit LCG; RAND_MAX = 0x7fffffff) */
int rand(void);
void srand(unsigned int seed);
long random(void);
void srandom(unsigned int seed);

/* Sorting / searching */
void qsort(void *base, size_t n, size_t size,
           int (*cmp)(const void *, const void *));
void *bsearch(const void *key, const void *base, size_t n, size_t size,
              int (*cmp)(const void *, const void *));

/* Environment: there is no environment, always NULL. */
char *getenv(const char *name);

#ifdef __cplusplus
}
#endif

#endif
