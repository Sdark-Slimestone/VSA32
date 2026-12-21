#ifndef VSA_AM_H
#define VSA_AM_H

#include <stdint.h>
#include <stddef.h>
#include <stdbool.h>

#define AM_TIMER_UPTIME 0

typedef struct {
  unsigned long us;
} AM_TIMER_UPTIME_t;

/* AM 的堆区描述：microbench 的 bench_alloc 用 heap.start/end。 */
typedef struct {
  void *start, *end;
} Area;

#ifdef __cplusplus
extern "C" {
#endif
extern Area heap;
void halt(int code) __attribute__((noreturn));
void putch(char ch);
#ifdef __cplusplus
}
#endif

/* 读 VSA32 的 cycle 计数 sreg（编号 5）；返回周期数，干跑时只用于打点。 */
static inline AM_TIMER_UPTIME_t io_read(int reg) {
  AM_TIMER_UPTIME_t r;
  unsigned long cyc;
  (void)reg;
  __asm__ volatile("srrd %0, 5" : "=r"(cyc));
  r.us = cyc;
  return r;
}

static inline void ioe_init(void) {}

#endif
