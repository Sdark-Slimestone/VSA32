#ifndef AM_H__
#define AM_H__

#include <stdint.h>
#include <stddef.h>
#include <stdbool.h>

// VSA32 v0.12/v0.13 最小 AM 运行时接口（flat/nowin ABI 编译）
typedef struct {
  void *start, *end;
} Area;

// 与 am/src/trap.s 的保存布局严格一致（140 字节）：
//   gpr[32] @ 0, mcause @ 128, mstatus @ 132, mepc @ 136
typedef struct Context {
  uint32_t gpr[32];
  uint32_t mcause;
  uint32_t mstatus;
  uint32_t mepc;
} Context;

typedef struct {
  enum {
    EVENT_NULL = 0,
    EVENT_YIELD, EVENT_SYSCALL, EVENT_PAGEFAULT, EVENT_ERROR,
    EVENT_IRQ_TIMER, EVENT_IRQ_IODEV,
  } event;
  uintptr_t cause, ref;
  const char *msg;
} Event;

#include "amdev.h"

#ifdef __cplusplus
extern "C" {
#endif

extern Area heap;
void putch(char ch);
void halt(int code) __attribute__((__noreturn__));
bool ioe_init(void);
void ioe_read(int reg, void *buf);
void ioe_write(int reg, void *buf);

bool cte_init(Context *(*handler)(Event ev, Context *ctx));
void yield(void);
bool ienabled(void);
void iset(bool enable);
Context *kcontext(Area kstack, void (*entry)(void *), void *arg);
int cpu_count(void);
int cpu_current(void);
void mpe_init(void (*entry)(void));
int atomic_xchg(int *addr, int newval);

void panic(const char *s) __attribute__((__noreturn__));
int printf(const char *fmt, ...);

// RT-Thread 移植层提供的定时器中断回调（为 NULL 时忽略）
extern void (*__vsa_timer_hook)(void);

#ifdef __cplusplus
}
#endif

#endif
