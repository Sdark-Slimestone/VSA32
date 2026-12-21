// c_csr_irq.c -- v0.12/v0.13 C test: CSR instructions via inline asm,
// machine timer interrupt through CLINT, ecall/yield trap, mcycle/minstret.
// Built with -vsa32-nowin against the minimal AM runtime in vliw/os.
#include <am.h>
#include <stdint.h>

static volatile int ticks = 0;
static volatile int yields = 0;

static void tick_hook(void) {
  ticks++;
  volatile uint32_t *mtime = (volatile uint32_t *)0x0200BFF8u;
  volatile uint32_t *cmp = (volatile uint32_t *)0x02004000u;
  cmp[0] = mtime[0] + 400u;
  cmp[1] = 0;
}

static Context *ev(Event e, Context *c) {
  if (e.event == EVENT_YIELD)
    yields++;
  return c;
}

#define FAIL(n)                                                              \
  do {                                                                       \
    putch('F');                                                              \
    putch('0' + (n) / 10);                                                   \
    putch('0' + (n) % 10);                                                   \
    putch('\n');                                                             \
    halt(1);                                                                 \
  } while (0)

int main(void) {
  uint32_t v, old;
  cte_init(ev);
  /* csrrw/csrrs/csrrc/csrrwi/csrrsi/csrrci */
  asm volatile("csrrw %0, mscratch, %1" : "=r"(v) : "r"(0x12345678u) : "memory");
  if (v != 0u)
    FAIL(1);
  asm volatile("csrr %0, mscratch" : "=r"(v));
  if (v != 0x12345678u)
    FAIL(2);
  uint32_t a = 0x0000F000u;
  asm volatile("csrrs %0, mscratch, %1" : "=r"(old) : "r"(a) : "memory");
  if (old != 0x12345678u)
    FAIL(3);
  asm volatile("csrr %0, mscratch" : "=r"(v));
  if (v != 0x1234F678u)
    FAIL(4);
  asm volatile("csrrc %0, mscratch, %1" : "=r"(old) : "r"(a) : "memory");
  if (old != 0x1234F678u)
    FAIL(5);
  asm volatile("csrr %0, mscratch" : "=r"(v));
  if (v != 0x12340678u)
    FAIL(6);
  asm volatile("csrrwi %0, mscratch, 31" : "=r"(old));
  asm volatile("csrr %0, mscratch" : "=r"(v));
  if (v != 31u)
    FAIL(7);
  asm volatile("csrrsi %0, mscratch, 0" : "=r"(old));
  asm volatile("csrrci %0, mscratch, 0x1f" : "=r"(old));
  asm volatile("csrr %0, mscratch" : "=r"(v));
  if (v != 0u)
    FAIL(8);
  /* read-only / constant CSRs */
  asm volatile("csrr %0, misa" : "=r"(v));
  if (v != 0x40001100u)
    FAIL(9);
  asm volatile("csrr %0, mvendorid" : "=r"(v));
  if (v != 0u)
    FAIL(10);
  /* mstatus writable mask: MIE|MPIE|MPP only */
  asm volatile("csrw mstatus, %0" : : "r"(0xFFFFFFFFu) : "memory");
  asm volatile("csrr %0, mstatus" : "=r"(v));
  if (v != 0x1888u)
    FAIL(11);
  asm volatile("csrw mstatus, %0" : : "r"(0u) : "memory");
  /* mcycle / minstret advance */
  uint32_t c1, c2, i1, i2;
  asm volatile("csrr %0, mcycle" : "=r"(c1));
  asm volatile("csrr %0, minstret" : "=r"(i1));
  for (volatile int i = 0; i < 10; i++) {
  }
  asm volatile("csrr %0, mcycle" : "=r"(c2));
  asm volatile("csrr %0, minstret" : "=r"(i2));
  if (c2 <= c1)
    FAIL(12);
  if (i2 <= i1)
    FAIL(13);
  /* machine timer interrupt via CLINT + mie.MTIE + mstatus.MIE */
  __vsa_timer_hook = tick_hook;
  volatile uint32_t *mtime = (volatile uint32_t *)0x0200BFF8u;
  volatile uint32_t *cmp = (volatile uint32_t *)0x02004000u;
  cmp[0] = mtime[0] + 300u;
  cmp[1] = 0;
  asm volatile("csrs mie, %0" : : "r"(0x80u) : "memory");
  asm volatile("csrsi mstatus, 8" : : : "memory");
  while (ticks < 3) {
  }
  asm volatile("csrci mstatus, 8" : : : "memory");
  if (ticks < 3)
    FAIL(14);
  if (ticks != 3)
    FAIL(15);
  /* CLINT mtimecmp/mtime readback */
  cmp[0] = 0x12345678u;
  cmp[1] = 0x9ABCDEF0u;
  if (cmp[0] != 0x12345678u || cmp[1] != 0x9ABCDEF0u)
    FAIL(16);
  /* ecall (yield) trap via cte_init handler, mepc advances by 32 */
  yield();
  yield();
  if (yields != 2)
    FAIL(17);
  printf("C_CSR_IRQ PASS ticks=%d yields=%d\n", ticks, yields);
  halt(0);
  return 0;
}
