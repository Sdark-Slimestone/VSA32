#include <errno.h>

/* Single-threaded, single global errno (no TLS). */
int errno;
