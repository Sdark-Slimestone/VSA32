#include "trap.h"
#include <klib.h>
#include <klib-macros.h>
#include <stdarg.h>
#include <stdint.h>

char buf[128];

int sprintf(char *out, const char *fmt, ...) {
    va_list ap;
    va_start(ap, fmt);
    char *p = out;

    for (const char *f = fmt; *f; f++) {
        if (*f != '%') {
            *p++ = *f;
        } else {
            f++;
            switch (*f) {
                case 's': {
                    char *s = va_arg(ap, char*);
                    while (*s) *p++ = *s++;
                    break;
                }
                case 'd': {
                    int d = va_arg(ap, int);
                    if (d < 0) {
                        *p++ = '-';
                        d = -d;
                    }
                    // 转换整数（逆序）
                    char buf[12];
                    int idx = 0;
                    do {
                        buf[idx++] = '0' + (d % 10);
                        d /= 10;
                    } while (d);
                    while (idx > 0) *p++ = buf[--idx];
                    break;
                }
                default:
                    *p++ = '%';
                    *p++ = *f;
                    break;
            }
        }
    }
    *p = '\0';
    va_end(ap);
    return p - out;
}

int main() {
	sprintf(buf, "%s", "Hello world!\n");
	check(strcmp(buf, "Hello world!\n") == 0);

	sprintf(buf, "%d + %d = %d\n", 1, 1, 2);
	check(strcmp(buf, "1 + 1 = 2\n") == 0);

	sprintf(buf, "%d + %d = %d\n", 2, 10, 12);
	check(strcmp(buf, "2 + 10 = 12\n") == 0);

	return 0;
}
