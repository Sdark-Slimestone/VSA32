#include <am.h>
#include <klib.h>
#include <klib-macros.h>

#define MAX_CPU 8

/* CLINT 定时器：mtime 为周期计数，mtimecmp 到点触发 M 模式定时中断。
 * tick 周期与 RT-Thread 移植层一致（50000 cycles = 100 tick/s）。 */
#define CLINT_MTIME    0x0200BFF8u
#define CLINT_MTIMECMP 0x02004000u
#define TICK_CYCLES    50000u

typedef union task {
  struct {
    const char *name;
    union task *next;
    void      (*entry)(void *);
    Context    *context;
  };
  uint8_t stack[4096 * 3];
} Task;

Task *currents[MAX_CPU];
#define current currents[cpu_current()]

// user-defined tasks

int locked = 0;
void lock()   { while (atomic_xchg(&locked, 1)); }
void unlock() { atomic_xchg(&locked, 0); }

void func(void *arg) {
  while (1) {
    lock();
    printf("Thread-%s on CPU #%d\n", arg, cpu_current());
    unlock();
    for (int volatile i = 0; i < 100000; i++) ;
  }
}

Task tasks[] = {
  { .name = "A", .entry = func },
  { .name = "B", .entry = func },
  { .name = "C", .entry = func },
  { .name = "D", .entry = func },
  { .name = "E", .entry = func },
};

// ------------------

Context *on_interrupt(Event ev, Context *ctx) {
  extern Task tasks[];
  if (ev.event == EVENT_IRQ_TIMER) {
    /* 推进 mtimecmp，否则 MTIP 一直挂起或不再产生下一个 tick。 */
    volatile uint32_t *mtime = (volatile uint32_t *)CLINT_MTIME;
    volatile uint32_t *cmp = (volatile uint32_t *)CLINT_MTIMECMP;
    cmp[0] = mtime[0] + TICK_CYCLES;
    cmp[1] = 0;
  }
  if (!current) current = &tasks[0];
  else          current->context = ctx;
  do {
    current = current->next;
  } while ((current - tasks) % cpu_count() != cpu_current());
  return current->context;
}

void mp_entry() {
  /* 启动周期 tick：先装 mtimecmp，再使能 mie.MTIE，最后开 mstatus.MIE。 */
  volatile uint32_t *mtime = (volatile uint32_t *)CLINT_MTIME;
  volatile uint32_t *cmp = (volatile uint32_t *)CLINT_MTIMECMP;
  cmp[0] = mtime[0] + TICK_CYCLES;
  cmp[1] = 0;
  asm volatile("csrs mie, %0" : : "r"(0x80u) : "memory");
  iset(true);
  yield();
}

int main() {
  cte_init(on_interrupt);

  for (int i = 0; i < LENGTH(tasks); i++) {
    Task *task    = &tasks[i];
    Area stack    = (Area) { &task->context + 1, task + 1 };
    task->context = kcontext(stack, task->entry, (void *)task->name);
    task->next    = &tasks[(i + 1) % LENGTH(tasks)];
  }
  mpe_init(mp_entry);
}
