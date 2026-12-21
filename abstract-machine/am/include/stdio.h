#ifndef VSA_STDIO_H
#define VSA_STDIO_H
#include <stddef.h>
#include <stdarg.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct vsa_file FILE;
extern FILE *stdin, *stdout, *stderr;
int printf(const char *fmt, ...);
int sprintf(char *buf, const char *fmt, ...);
int snprintf(char *buf, size_t n, const char *fmt, ...);
int vsprintf(char *buf, const char *fmt, va_list ap);
int vsnprintf(char *buf, size_t n, const char *fmt, va_list ap);
int putchar(int c);
int puts(const char *s);
int getchar(void);
int fflush(FILE *f);
int fputs(const char *s, FILE *f);
int putc(int c, FILE *f);
int getc(FILE *f);
#define EOF (-1)

#ifdef __cplusplus
}
#endif
#endif
