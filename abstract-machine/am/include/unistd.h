#ifndef VSA_UNISTD_H
#define VSA_UNISTD_H
#include <stddef.h>
#include <sys/types.h>
#define R_OK 4
#define W_OK 2
#define X_OK 1
#define F_OK 0
int close(int fd);
ssize_t read(int fd, void *buf, size_t n);
ssize_t write(int fd, const void *buf, size_t n);
int open(const char *path, int flags, ...);
int unlink(const char *path);
int usleep(unsigned int us);
unsigned int sleep(unsigned int s);
#endif
