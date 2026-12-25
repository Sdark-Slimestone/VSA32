// VSA32 v0.13 RT-Thread minimal port (flat/nowin ABI)
//  - console output via 16550 THR (mapped at 0x10000000)
//  - machine timer interrupt (CLINT mtime/mtimecmp) drives rt_tick_increase
//  - AM-style Context switching (yield -> ecall -> __vsa_irq_handle)
#include <rtthread.h>
#include <rthw.h>
#include <rtdevice.h>
#include <am.h>
#include <klib.h>

extern void __vsa_irq_enter_trap(void (*handler)(Event, Context *));

#define VSA_CLINT_MTIME    0x0200BFF8u
#define VSA_CLINT_MTIMECMP 0x02004000u
/* 每个 tick 的周期数（mtime = cycle）。100 tick/s，取 50000 周期/tick */
#define VSA_TICK_CYCLES    50000u
/* 扁平内存 0x80000000..0x88000000；代码/数据在低端，堆固定在中段 */
#ifdef VSA_FCEUX_RTOS
/* FCEUX libc malloc owns [0x81000000, 0x83000000); keep RT-Thread heap above it. */
#define VSA_HEAP_BEGIN     0x83000000u
#define VSA_HEAP_END       0x87E00000u
#else
#define VSA_HEAP_BEGIN     0x81000000u
#define VSA_HEAP_END       0x87E00000u
#endif

/* ------------------------------------------------------------ console */
void rt_hw_console_output(const char *str) {
  while (*str) {
    if (*str == '\n')
      putch('\r');
    putch(*str++);
  }
}

/* ------------------------------------------------------------ interrupt */
rt_base_t rt_hw_interrupt_disable(void) {
  uint32_t m;
  asm volatile("csrr %0, mstatus" : "=r"(m));
  asm volatile("csrci mstatus, 8" ::: "memory");
  return (rt_base_t)(m & 8u);
}

void rt_hw_interrupt_enable(rt_base_t level) {
  if (level)
    asm volatile("csrsi mstatus, 8" ::: "memory");
  else
    asm volatile("csrci mstatus, 8" ::: "memory");
}

/* ------------------------------------------------------------ context */
static Context **volatile sched_from_ptr = NULL;
static Context **volatile sched_to_ptr = NULL;
static Context **volatile intr_from_ptr = NULL;
static Context **volatile intr_to_ptr = NULL;

static void thread_entry_wrapper(void *arg) {
  struct thread_args {
    void *tentry;
    void *parameter;
    void *texit;
  } *p = arg;
  void (*entry)(void *) = (void (*)(void *))p->tentry;
  void (*texit)(void) = (void (*)(void))p->texit;
  entry(p->parameter);
  texit();
}

static Context *ev_handler(Event e, Context *c) {
  if (e.event == EVENT_YIELD) {
    if (sched_from_ptr != NULL) {
      *sched_from_ptr = c;
      sched_from_ptr = NULL;
    }
    if (sched_to_ptr != NULL) {
      c = *sched_to_ptr;
      sched_to_ptr = NULL;
    }
    return c;
  }
  rt_kprintf("unhandled event %d cause=%x at %x\n", e.event, (unsigned)e.cause,
             (unsigned)e.ref);
  for (;;) {
  }
}

void rt_hw_context_switch_to(rt_ubase_t to) {
  sched_to_ptr = (Context **)to;
  sched_from_ptr = NULL;
  yield();
}

void rt_hw_context_switch(rt_ubase_t from, rt_ubase_t to) {
  sched_from_ptr = (Context **)from;
  sched_to_ptr = (Context **)to;
  yield();
}

void rt_hw_context_switch_interrupt(rt_ubase_t from, rt_ubase_t to,
                                    rt_thread_t from_thread,
                                    rt_thread_t to_thread) {
  (void)from_thread;
  (void)to_thread;
  intr_from_ptr = (Context **)from;
  intr_to_ptr = (Context **)to;
}

/* 由 runtime.c 的 __vsa_irq_handle 在定时器回调返回后调用（强符号覆盖
 * weak 默认版本）：完成中断内上下文切换。 */
Context *__vsa_irq_switch(Context *c) {
  if (intr_from_ptr != NULL) {
    *intr_from_ptr = c;
    c = *intr_to_ptr;
    intr_from_ptr = NULL;
    intr_to_ptr = NULL;
  }
  return c;
}

rt_uint8_t *rt_hw_stack_init(void *tentry, void *parameter,
                             rt_uint8_t *stack_addr, void *texit) {
  uintptr_t top = (uintptr_t)stack_addr & ~(uintptr_t)15;
  uintptr_t args_addr = top - sizeof(Context) - 3 * sizeof(void *);
  ((void **)args_addr)[0] = tentry;
  ((void **)args_addr)[1] = parameter;
  ((void **)args_addr)[2] = texit;
  Area kstack;
  kstack.start = (void *)top;
  kstack.end = (void *)top;
  Context *c = kcontext(kstack, thread_entry_wrapper, (void *)args_addr);
  return (rt_uint8_t *)c;
}

/* ------------------------------------------------------------ timer tick */
static void vsa_clint_set_mtimecmp(uint64_t val) {
  volatile uint32_t *cmp = (volatile uint32_t *)VSA_CLINT_MTIMECMP;
  /* CLINT mtimecmp is a 64-bit comparator; write all 64 bits (high word last).
   * Writing only the low 32 bits (with cmp[1]=0) makes mtimecmp wrap to a tiny
   * 64-bit value once mtime crosses 2^32, permanently asserting MTIP. */
  cmp[1] = 0xFFFFFFFFu;
  cmp[0] = (uint32_t)val;
  cmp[1] = (uint32_t)(val >> 32);
}

static uint64_t vsa_clint_mtime(void) {
  volatile uint32_t *mtime = (volatile uint32_t *)VSA_CLINT_MTIME;
  uint32_t hi, lo, hi2;
  do {
    hi = mtime[1];
    lo = mtime[0];
    hi2 = mtime[1];
  } while (hi != hi2);
  return ((uint64_t)hi << 32) | (uint64_t)lo;
}

static void vsa_tick_hook(void) {
  rt_interrupt_enter();
  rt_tick_increase();
  rt_interrupt_leave();

  vsa_clint_set_mtimecmp(vsa_clint_mtime() + VSA_TICK_CYCLES);
}

static void vsa_timer_init(void) {
  vsa_clint_set_mtimecmp(vsa_clint_mtime() + VSA_TICK_CYCLES);
  /* mie.MTIE = bit 7 */
  asm volatile("li r5, 128\n\tcsrs mie, r5" ::: "t0", "memory");
  __vsa_timer_hook = vsa_tick_hook;
}

/* ------------------------------------------------------------ board init */
extern int rt_hw_uart_init(void);

void rt_hw_board_init(void) {
  rt_hw_uart_init();
  rt_system_heap_init((void *)VSA_HEAP_BEGIN, (void *)VSA_HEAP_END);
  rt_console_set_device(RT_CONSOLE_DEVICE_NAME);
  vsa_timer_init();
  rt_kprintf("am-apps.data.size = %ld, am-apps.bss.size = %ld\n", 0L, 0L);
#ifdef RT_USING_COMPONENTS_INIT
  rt_components_board_init();
#endif
  rt_kprintf("heap: [0x%08x - 0x%08x]\n", (rt_ubase_t)VSA_HEAP_BEGIN,
             (rt_ubase_t)VSA_HEAP_END);
}

/* main() is called from crt0.s: install the trap vector, then enter the
 * RT-Thread startup path (entry() in src/components.c never returns). */
int main(void) {
  cte_init(ev_handler);
  extern int entry(void);
  entry();
  for (;;) {
  }
}
