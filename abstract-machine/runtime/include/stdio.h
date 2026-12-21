#ifndef _VSA_STDIO_H
#define _VSA_STDIO_H

#include <stddef.h>
#include <stdarg.h>

#ifdef __cplusplus
extern "C" {
#endif

#define EOF (-1)

/* No file system: only the console streams exist (both write to the UART). */
typedef struct __vsa_file FILE;
extern FILE *stdin;
extern FILE *stdout;
extern FILE *stderr;

int printf(const char *fmt, ...);
int vprintf(const char *fmt, va_list ap);
int fprintf(FILE *stream, const char *fmt, ...);
int vfprintf(FILE *stream, const char *fmt, va_list ap);
int sprintf(char *buf, const char *fmt, ...);
int vsprintf(char *buf, const char *fmt, va_list ap);
int snprintf(char *buf, size_t n, const char *fmt, ...);
int vsnprintf(char *buf, size_t n, const char *fmt, va_list ap);

int putchar(int c);
int puts(const char *s);
int fputc(int c, FILE *stream);
int putc(int c, FILE *stream);
int fputs(const char *s, FILE *stream);
size_t fwrite(const void *ptr, size_t size, size_t nmemb, FILE *stream);
int fflush(FILE *stream);

/* Input: UART16550 RX (RBR=0x10000000, LSR=0x10000005 bit0=DR).
 * Non-blocking: returns EOF (-1) when no RX byte is available (e.g. --input
 * stream exhausted), matching the emulator's file-input model. */
int getchar(void);
int fgetc(FILE *stream);
int getc(FILE *stream);

#ifdef __cplusplus
}
#endif

#endif
