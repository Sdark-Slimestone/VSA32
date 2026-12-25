// VSA32 v0.13 最小 AM/OS 运行时（flat/nowin ABI）
#include <am.h>
#include <klib.h>
#include <stdarg.h>

/* AM main() argument string passed in r8 by crt0 (FCEUX picks its ROM by name). */
#ifndef VSA32_MAINARGS
#define VSA32_MAINARGS "mario"
#endif
const char vsa_mainargs[] = VSA32_MAINARGS;

#define UART_THR 0x10000000u

#ifndef VSA32_PC_INC
#define VSA32_PC_INC 32u
#endif

static Context *(*user_handler)(Event, Context *) = NULL;
void (*__vsa_timer_hook)(void) = NULL;
Area heap = {0, 0};

// 定时器中断回调返回后调用：RT-Thread 移植层提供强符号完成中断内上下文
// 切换（把被打断的 Context 存进 from->sp，返回 to->sp 对应的 Context）。
__attribute__((weak)) Context *__vsa_irq_switch(Context *c) { return c; }

__attribute__((weak)) void vsa_coop_yield(void) {}

void putch(char ch) {
  *(volatile uint8_t *)UART_THR = (uint8_t)ch;
}

// 由 trap.s 调用：c 指向栈上保存的 Context。
//  - mcause==11 (ecall)：mepc += 32，r17==-1 -> EVENT_YIELD，否则 EVENT_SYSCALL
//  - 定时器中断 (0x80000007)：若注册了 __vsa_timer_hook（RT-Thread tick），
//    走 hook + 中断内切换；否则作为 EVENT_IRQ_TIMER 分发给 user_handler
//    （thread-os 借此实现抢占式调度）。ecall/中断的上下文切换都由
//    user_handler 返回的新 Context* 完成
Context *__vsa_irq_handle(Context *c) {
  uint32_t cause = c->mcause;
  if (cause == 11u) {
    c->mepc += VSA32_PC_INC;
    if (user_handler) {
      Event ev = {0};
      ev.event = (c->gpr[17] == 0xFFFFFFFFu) ? EVENT_YIELD : EVENT_SYSCALL;
      c = user_handler(ev, c);
    }
    return c;
  }
  if (cause & 0x80000000u) {
    if (cause == 0x80000007u) {
      if (__vsa_timer_hook) {
        /* 已注册 timer hook（RT-Thread 等）：维持原路径，不向 user_handler
         * 派发事件，避免 ev_handler 收到未处理的 EVENT_IRQ_TIMER。 */
        __vsa_timer_hook();
        return __vsa_irq_switch(c);
      }
      if (user_handler) {
        /* 未注册 timer hook：把定时器中断交给 AM handler（抢占式调度）。 */
        Event ev = {0};
        ev.event = EVENT_IRQ_TIMER;
        ev.cause = cause;
        ev.ref = c->mepc;
        c = user_handler(ev, c);
      }
      return c;
    }
    if (user_handler) {
      Event ev = {0};
      ev.event = EVENT_IRQ_IODEV;
      c = user_handler(ev, c);
    }
    return c;
  }
  if (user_handler) {
    Event ev = {0};
    ev.event = EVENT_ERROR;
    ev.cause = cause;
    ev.ref = c->mepc;
    ev.msg = (const char *)c->gpr[25];
    c = user_handler(ev, c);
  }
  return c;
}

int cpu_count(void) { return 1; }
int cpu_current(void) { return 0; }
int atomic_xchg(int *addr, int newval) {
  int old = *addr; *addr = newval; return old;
}
void mpe_init(void (*entry)(void)) {
  if (entry) entry();
  for (;;) __asm__ volatile("" ::: "memory");
}

bool cte_init(Context *(*handler)(Event, Context *)) {
  user_handler = handler;
  // 安装 mtvec 指向 trap.s 的入口（一次内联汇编：la + csrw）
  asm volatile("la r5, __vsa_trap_vector\n\tcsrw mtvec, r5" ::: "t0", "memory");
  return true;
}

// Context 布局必须与 am/src/trap.s 的 752B 帧一致。
_Static_assert(sizeof(Context) == 752, "Context layout must match am/src/trap.s");

// 在栈顶构造初始 Context：sp=kstack.end, a0=r8=arg, mepc=entry,
// mstatus=0x1880（mret 后 MIE=1, MPIE=1, MPP=3）。
// winpair 下新线程从窗口 0 开始（saved_cw=0，入口的 WIN+1 到窗口 1）；
// rot/pred 为 0 表示旋转关闭；shared/locals 全零，最后由 trap.s
// 恢复时把 gpr 初值写入目标窗口（gpr[8]=arg -> o0/shared[1] 等）。
Context *kcontext(Area kstack, void (*entry)(void *), void *arg) {
  // ABI 要求调用点 sp 16B 对齐；trap 帧也在 sp 上减 752B（16B 倍数）。
  uintptr_t top = (uintptr_t)kstack.end & ~(uintptr_t)15;
  Context *c = (Context *)(top - sizeof(Context));
  unsigned char *p = (unsigned char *)c;
  for (unsigned i = 0; i < sizeof(Context); i++)
    p[i] = 0;
  c->gpr[2] = (uint32_t)top;  // 普通寄存器 r2（按 ABI 初始化为栈顶同值）
  c->gpr[8] = (uint32_t)(uintptr_t)arg;
  c->gpr[14] = (uint32_t)top; // sp = r14
  c->mepc = (uint32_t)(uintptr_t)entry;
  c->mstatus = 0x1880u;
  c->mcause = 0;
  c->saved_cw = 0;
  return c;
}

void yield(void) {
  asm volatile("li r17, -1\n\tecall" ::: "a7", "memory");
}

void iset(bool enable) {
  if (enable)
    asm volatile("csrsi mstatus, 8" ::: "memory");
  else
    asm volatile("csrci mstatus, 8" ::: "memory");
}

bool ienabled(void) {
  uint32_t v;
  asm volatile("csrr %0, mstatus" : "=r"(v));
  return (v & 8u) != 0;
}

void halt(int code) {
  if (code == 0)
    asm volatile("sys 0" ::: "memory");
  else
    asm volatile("sys 1" ::: "memory");
  for (;;) {
  }
}

// ---------------------------------------------------------------- klib
void *memset(void *s, int c, size_t n) {
  uint8_t *p = (uint8_t *)s;
  while (n--)
    *p++ = (uint8_t)c;
  return s;
}

void *memcpy(void *dst, const void *src, size_t n) {
  uint8_t *d = (uint8_t *)dst;
  const uint8_t *s = (const uint8_t *)src;
  while (n--)
    *d++ = *s++;
  return dst;
}

void *memmove(void *dst, const void *src, size_t n) {
  uint8_t *d = (uint8_t *)dst;
  const uint8_t *s = (const uint8_t *)src;
  if (d < s) {
    while (n--)
      *d++ = *s++;
  } else {
    while (n--)
      d[n] = s[n];
  }
  return dst;
}

int memcmp(const void *a, const void *b, size_t n) {
  const uint8_t *x = (const uint8_t *)a, *y = (const uint8_t *)b;
  for (size_t i = 0; i < n; i++)
    if (x[i] != y[i])
      return (int)x[i] - (int)y[i];
  return 0;
}

size_t strlen(const char *s) {
  size_t n = 0;
  while (s[n])
    n++;
  return n;
}

char *strcpy(char *d, const char *s) {
  char *r = d;
  while ((*d++ = *s++))
    ;
  return r;
}

int strcmp(const char *a, const char *b) {
  while (*a && *a == *b) {
    a++;
    b++;
  }
  return (int)(uint8_t)*a - (int)(uint8_t)*b;
}

char *strchr(const char *s, int c) {
  for (; *s; s++)
    if (*s == (char)c)
      return (char *)s;
  return (c == 0) ? (char *)s : NULL;
}

char *strrchr(const char *s, int c) {
  const char *last = NULL;
  for (;; s++) {
    if (*s == (char)c)
      last = s;
    if (!*s)
      break;
  }
  return (char *)last;
}

int strncmp(const char *a, const char *b, size_t n) {
  while (n && *a && *a == *b) {
    a++;
    b++;
    n--;
  }
  if (n == 0)
    return 0;
  return (int)(uint8_t)*a - (int)(uint8_t)*b;
}

char *strncpy(char *d, const char *s, size_t n) {
  size_t i = 0;
  for (; i < n && s[i]; i++)
    d[i] = s[i];
  for (; i < n; i++)
    d[i] = 0;
  return d;
}

char *strcat(char *d, const char *s) {
  char *p = d + strlen(d);
  while ((*p++ = *s++))
    ;
  return d;
}

char *strncat(char *d, const char *s, size_t n) {
  char *p = d + strlen(d);
  while (n-- && *s)
    *p++ = *s++;
  *p = 0;
  return d;
}

char *strstr(const char *h, const char *n) {
  size_t nl = strlen(n);
  if (!nl)
    return (char *)h;
  for (; *h; h++)
    if (strncmp(h, n, nl) == 0)
      return (char *)h;
  return NULL;
}

size_t strnlen(const char *s, size_t n) {
  size_t i = 0;
  while (i < n && s[i])
    i++;
  return i;
}

// ---------------------------------------------------------------- ctype
int isdigit(int c) { return c >= '0' && c <= '9'; }
int isxdigit(int c) { return isdigit(c) || (c >= 'a' && c <= 'f') || (c >= 'A' && c <= 'F'); }
int islower(int c) { return c >= 'a' && c <= 'z'; }
int isupper(int c) { return c >= 'A' && c <= 'Z'; }
int isalpha(int c) { return islower(c) || isupper(c); }
int isalnum(int c) { return isalpha(c) || isdigit(c); }
int isspace(int c) { return c == ' ' || (c >= '\t' && c <= '\r'); }
int isprint(int c) { return c >= 0x20 && c < 0x7f; }
int ispunct(int c) { return isprint(c) && !isalnum(c) && c != ' '; }
int tolower(int c) { return isupper(c) ? c - 'A' + 'a' : c; }
int toupper(int c) { return islower(c) ? c - 'a' + 'A' : c; }

int abs(int x) { return x < 0 ? -x : x; }
long labs(long x) { return x < 0 ? -x : x; }

int atoi(const char *s) {
  long strtol(const char *, char **, int);
  return (int)strtol(s, NULL, 10);
}

long strtol(const char *s, char **end, int base) {
  long v = 0;
  int neg = 0;
  while (isspace((unsigned char)*s))
    s++;
  if (*s == '-' || *s == '+') {
    neg = (*s == '-');
    s++;
  }
  if (base == 16 && s[0] == '0' && (s[1] == 'x' || s[1] == 'X'))
    s += 2;
  else if (base == 0) {
    if (s[0] == '0' && (s[1] == 'x' || s[1] == 'X')) {
      base = 16;
      s += 2;
    } else if (s[0] == '0')
      base = 8;
    else
      base = 10;
  }
  for (;; s++) {
    int d;
    if (isdigit((unsigned char)*s))
      d = *s - '0';
    else if (islower((unsigned char)*s))
      d = *s - 'a' + 10;
    else if (isupper((unsigned char)*s))
      d = *s - 'A' + 10;
    else
      break;
    if (d >= base)
      break;
    v = v * base + d;
  }
  if (end)
    *end = (char *)s;
  return neg ? -v : v;
}

int rand(void) {
  static uint32_t seed = 1;
  seed = seed * 1103515245u + 12345u;
  return (int)((seed >> 16) & 0x7fff);
}

void srand(unsigned int seed) { (void)seed; }

// ---------------------------------------------------------------- printf
static void out_pad(char ch, int n) {
  while (n-- > 0)
    putch(ch);
}

static void out_uint(uint32_t v, unsigned base, int upper, int width,
                     char pad) {
  char buf[36];
  int n = 0;
  const char *digits = upper ? "0123456789ABCDEF" : "0123456789abcdef";
  if (v == 0)
    buf[n++] = '0';
  while (v) {
    buf[n++] = digits[v % base];
    v /= base;
  }
  out_pad(pad, width - n);
  while (n--)
    putch(buf[n]);
}

int printf(const char *fmt, ...) {
  va_list ap;
  va_start(ap, fmt);
  int cnt = 0;
  while (*fmt) {
    if (*fmt != '%') {
      putch(*fmt++);
      cnt++;
      continue;
    }
    fmt++;
    char pad = ' ';
    int width = 0;
    if (*fmt == '0') {
      pad = '0';
      fmt++;
    }
    while (*fmt >= '0' && *fmt <= '9') {
      width = width * 10 + (*fmt - '0');
      fmt++;
    }
    if (*fmt == 'l')
      fmt++; // 32-bit 目标上 long 与 int 同宽
    switch (*fmt) {
    case '%':
      putch('%');
      cnt++;
      break;
    case 'c': {
      int c = va_arg(ap, int);
      putch((char)c);
      cnt++;
      break;
    }
    case 's': {
      const char *s = va_arg(ap, const char *);
      if (!s)
        s = "(null)";
      int n = (int)strlen(s);
      out_pad(' ', width - n);
      cnt += n;
      while (*s)
        putch(*s++);
      break;
    }
    case 'd':
    case 'i': {
      int32_t v = va_arg(ap, int32_t);
      if (v < 0) {
        putch('-');
        cnt++;
        out_uint((uint32_t)(-v), 10, 0, width > 0 ? width - 1 : 0, pad);
      } else {
        out_uint((uint32_t)v, 10, 0, width, pad);
      }
      cnt += width;
      break;
    }
    case 'u':
      out_uint(va_arg(ap, uint32_t), 10, 0, width, pad);
      cnt += width;
      break;
    case 'x':
      out_uint(va_arg(ap, uint32_t), 16, 0, width, pad);
      cnt += width;
      break;
    case 'X':
      out_uint(va_arg(ap, uint32_t), 16, 1, width, pad);
      cnt += width;
      break;
    case 'p':
      putch('0');
      putch('x');
      out_uint(va_arg(ap, uint32_t), 16, 0, 8, '0');
      cnt += 10;
      break;
    default:
      putch('%');
      if (*fmt)
        putch(*fmt);
      break;
    }
    if (*fmt)
      fmt++;
  }
  va_end(ap);
  return cnt;
}

void panic(const char *s) {
  printf("PANIC: %s\n", s);
  halt(1);
}

// ============================================================ AM IOE
// VSA32 platform devices:
//   UART   0x10000000 (RBR/LSR) / THR          -> putch / UART RX
//   INPUT  0x10100000: +0 status, +1 scancode (pops), +2 keydown
//   GPU    0x30000000 linear 640x480 RGB32, 0x30200000 present trigger
//   TIMER  CLINT mtime 0x0200BFF8 (us at 1 tick = 1 cycle)
#define VSA_IO_UART_RBR    0x10000000u
#define VSA_IO_UART_LSR    0x10000005u
#define VSA_IO_INPUT       0x10100000u
#define VSA_IO_GPU_FB      0x30000000u
#define VSA_IO_GPU_CTRL    0x30200000u
#define VSA_IO_GPU_W       640
#define VSA_IO_GPU_H       480
#define VSA_IO_CLINT_MTIME 0x0200BFF8u

static const unsigned char vsa_sdl_to_am[256] = {
  0, 0, 0, 0, 43, 60, 58, 45, 31, 46, 47, 48, 36, 49, 50, 51,
  62, 61, 37, 38, 29, 32, 44, 33, 35, 59, 30, 57, 34, 56, 15, 16,
  17, 18, 19, 20, 21, 22, 23, 24, 54, 1, 27, 28, 70, 25, 26, 39,
  40, 41, 0, 52, 53, 14, 63, 64, 65, 42, 2, 3, 4, 5, 6, 7,
  8, 9, 10, 11, 12, 13, 0, 0, 0, 77, 79, 81, 78, 80, 82, 76,
  75, 74, 73, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
  0, 0, 0, 0, 0, 68, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
  0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
  0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
  0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
  0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
  0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
  0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
  0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
  67, 55, 69, 0, 72, 66, 71, 0, 0, 0, 0, 0, 0, 0, 0, 0,
  0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
};

static inline unsigned char vsa_io_r8(unsigned int a) {
  return *(volatile unsigned char *)a;
}
static inline void vsa_io_w32(unsigned int a, unsigned int v) {
  *(volatile unsigned int *)a = v;
}
static void vsa_io_zero(void *p, unsigned int n) {
  unsigned char *q = (unsigned char *)p;
  while (n--) *q++ = 0;
}

bool ioe_init(void) { return true; }

void ioe_read(int reg, void *buf) {
  switch (reg) {
  case AM_UART_CONFIG: {
    AM_UART_CONFIG_T *v = (AM_UART_CONFIG_T *)buf; v->present = true; return;
  }
  case AM_UART_RX: {
    AM_UART_RX_T *v = (AM_UART_RX_T *)buf;
    v->data = (vsa_io_r8(VSA_IO_UART_LSR) & 1u) ? (char)vsa_io_r8(VSA_IO_UART_RBR) : 0;
    return;
  }
  case AM_TIMER_CONFIG: {
    AM_TIMER_CONFIG_T *v = (AM_TIMER_CONFIG_T *)buf;
    v->present = true; v->has_rtc = false; return;
  }
  case AM_TIMER_RTC: {
    vsa_io_zero(buf, sizeof(AM_TIMER_RTC_T)); return;
  }
  case AM_TIMER_UPTIME: {
    AM_TIMER_UPTIME_T *v = (AM_TIMER_UPTIME_T *)buf;
#ifdef VSA_FCEUX_REALTIME
    /* Host monotonic clock (latched at +0); keeps FCEUX FPS/throttle real-time
     * while CLINT mtime stays cycle-based for RT-Thread ticks. */
    unsigned int lo = *(volatile unsigned int *)0x10100020u;
    unsigned int hi = *(volatile unsigned int *)0x10100024u;
#else
    unsigned int lo = *(volatile unsigned int *)VSA_IO_CLINT_MTIME;
    unsigned int hi = *(volatile unsigned int *)(VSA_IO_CLINT_MTIME + 4);
#endif
    v->us = ((unsigned long long)hi << 32) | lo;
    return;
  }
  case AM_INPUT_CONFIG: {
    AM_INPUT_CONFIG_T *v = (AM_INPUT_CONFIG_T *)buf; v->present = true; return;
  }
  case AM_INPUT_KEYBRD: {
    AM_INPUT_KEYBRD_T *v = (AM_INPUT_KEYBRD_T *)buf;
    vsa_coop_yield();
    v->keydown = false; v->keycode = AM_KEY_NONE;
    while (vsa_io_r8(VSA_IO_INPUT + 0) != 0) {
      unsigned int sc = vsa_io_r8(VSA_IO_INPUT + 1);
      unsigned int kd = vsa_io_r8(VSA_IO_INPUT + 2);
      unsigned int am = vsa_sdl_to_am[sc & 255u];
      if (am != 0) {
        v->keydown = (kd != 0);
        v->keycode = (int)am;
        break;
      }
    }
    return;
  }
  case AM_GPU_CONFIG: {
    AM_GPU_CONFIG_T *v = (AM_GPU_CONFIG_T *)buf;
    v->present = true; v->has_accel = false;
    v->width = VSA_IO_GPU_W; v->height = VSA_IO_GPU_H;
    v->vmemsz = VSA_IO_GPU_W * VSA_IO_GPU_H * 4;
    return;
  }
  case AM_GPU_STATUS: {
    AM_GPU_STATUS_T *v = (AM_GPU_STATUS_T *)buf; v->ready = true; return;
  }
  case AM_AUDIO_CONFIG: {
    AM_AUDIO_CONFIG_T *v = (AM_AUDIO_CONFIG_T *)buf;
    v->present = false; v->bufsize = 0; return;
  }
  case AM_AUDIO_STATUS: {
    AM_AUDIO_STATUS_T *v = (AM_AUDIO_STATUS_T *)buf; v->count = 0; return;
  }
  default:
    return;
  }
}

void ioe_write(int reg, void *buf) {
  if (reg == AM_UART_TX) {
    AM_UART_TX_T *v = (AM_UART_TX_T *)buf;
    putch(v->data);
    return;
  }
  if (reg == AM_GPU_FBDRAW) {
    AM_GPU_FBDRAW_T *v = (AM_GPU_FBDRAW_T *)buf;
    vsa_io_w32(VSA_IO_GPU_CTRL + 0x00, (unsigned int)v->x);
    vsa_io_w32(VSA_IO_GPU_CTRL + 0x04, (unsigned int)v->y);
    vsa_io_w32(VSA_IO_GPU_CTRL + 0x08, (unsigned int)(unsigned long)v->pixels);
    vsa_io_w32(VSA_IO_GPU_CTRL + 0x0c, (unsigned int)v->w);
    vsa_io_w32(VSA_IO_GPU_CTRL + 0x10, (unsigned int)v->h);
    vsa_io_w32(VSA_IO_GPU_CTRL + 0x14, v->sync ? 1u : 0u);
    vsa_io_w32(VSA_IO_GPU_CTRL + 0x18, 1u);
    vsa_coop_yield();
    return;
  }
}

/* Minimal sprintf for FCEUX error strings (d/i/u/x/X/c/s/%%, width/pad). */
static char *vsa_buf_uint(char *out, uint32_t v, unsigned base, int upper,
                          int width, char pad) {
  char tmp[36];
  int n = 0;
  const char *digits = upper ? "0123456789ABCDEF" : "0123456789abcdef";
  if (v == 0) tmp[n++] = '0';
  while (v) { tmp[n++] = digits[v % base]; v /= base; }
  for (int i = n; i < width; i++) *out++ = pad;
  while (n--) *out++ = tmp[n];
  return out;
}

int sprintf(char *str, const char *fmt, ...) {
  va_list ap;
  va_start(ap, fmt);
  char *out = str;
  while (*fmt) {
    if (*fmt != '%') { *out++ = *fmt++; continue; }
    fmt++;
    char pad = ' ';
    int width = 0;
    if (*fmt == '0') { pad = '0'; fmt++; }
    while (*fmt >= '0' && *fmt <= '9') { width = width * 10 + (*fmt - '0'); fmt++; }
    if (*fmt == 'l') fmt++;
    switch (*fmt) {
    case '%': *out++ = '%'; break;
    case 'c': *out++ = (char)va_arg(ap, int); break;
    case 's': {
      const char *t = va_arg(ap, const char *);
      if (!t) t = "(null)";
      int n = (int)strlen(t);
      for (int i = n; i < width; i++) *out++ = ' ';
      while (*t) *out++ = *t++;
      break;
    }
    case 'd':
    case 'i': {
      int32_t v = va_arg(ap, int32_t);
      if (v < 0) { *out++ = '-'; out = vsa_buf_uint(out, (uint32_t)(-v), 10, 0, width > 0 ? width - 1 : 0, pad); }
      else out = vsa_buf_uint(out, (uint32_t)v, 10, 0, width, pad);
      break;
    }
    case 'u': out = vsa_buf_uint(out, va_arg(ap, uint32_t), 10, 0, width, pad); break;
    case 'x': out = vsa_buf_uint(out, va_arg(ap, uint32_t), 16, 0, width, pad); break;
    case 'X': out = vsa_buf_uint(out, va_arg(ap, uint32_t), 16, 1, width, pad); break;
    case 'p': *out++ = '0'; *out++ = 'x';
              out = vsa_buf_uint(out, va_arg(ap, uint32_t), 16, 0, 8, '0'); break;
    default: *out++ = '%'; if (*fmt) *out++ = *fmt; break;
    }
    if (*fmt) fmt++;
  }
  *out = 0;
  va_end(ap);
  return (int)(out - str);
}
