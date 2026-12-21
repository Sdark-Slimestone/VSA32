#ifndef VSA_STDIO_H
#define VSA_STDIO_H

#include <stddef.h>
#include <stdarg.h>

#ifdef __cplusplus
extern "C" {
#endif
int printf(const char *fmt, ...);
int vprintf(const char *fmt, va_list ap);
int sprintf(char *buf, const char *fmt, ...);
int snprintf(char *buf, size_t n, const char *fmt, ...);
int putchar(int c);
int puts(const char *s);
#ifdef __cplusplus
}
#endif

#endif
