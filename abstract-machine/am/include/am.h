#ifndef AM_H__
#define AM_H__

#include <stdint.h>
#include <stddef.h>
#include <stdbool.h>

// VSA32 v0.13 最小 AM 运行时接口（winpair 与 flat/nowin ABI 通用）
typedef struct {
  void *start, *end;
} Area;

// 与 am/src/trap.s 的保存布局严格一致（752 字节）：
//   gpr[32] @ 0, mcause @ 128, mstatus @ 132, mepc @ 136（前 140B 与旧版相同）
//   saved_cw @ 140           陷阱入口的 winbase（物理窗口号）
//   rot[6] @ 144             SREG 8..13：数值/谓词旋转 base/size/cur
//   shared[9][8] @ 168       shared[0..8]（winpair 全部物理窗口 i/o 区）
//   locals[8][8] @ 456       locals[0..7]
//   pred[8] @ 712            每窗打包谓词 p1..p7（bit0=p1）
//   pad @ 744
// winpair 下 trap.s 进入/离开时保存恢复全部 8 个物理寄存器窗口（含
// shared/locals/pbank 与旋转配置）；nowin 下 cw 恒 0，扩展字段仍被保存，
// 语义不变。上下文切换只需传 Context*，窗口状态随结构体整体切换。
typedef struct Context {
  uint32_t gpr[32];
  uint32_t mcause;
  uint32_t mstatus;
  uint32_t mepc;
  uint32_t saved_cw;
  uint32_t rot[6];
  uint32_t shared[9][8];
  uint32_t locals[8][8];
  uint32_t pred[8];
  uint32_t reserved[2];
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
