/* VSA32 benchmark platform shim (AM/klib glue).
 *
 * The C library used by the benchmarks is now the general runtime libc in
 * runtime/libc/ (compiled to runtime/libc_rt/*.s and pulled in on demand by
 * runtime/vsa_link.py).  Only the AM platform symbols that the benchmark
 * sources expect are provided here; this file keeps its old name so
 * run_bench.sh continues to compile a single small shim object.
 */
#include <am.h>

/* AM 的堆区描述：microbench 的 bench_alloc 用 heap.start/end。 */
Area heap;

void halt(int code) {
  if (code == 0)
    __asm__ volatile("sys 0");
  else
    __asm__ volatile("sys 1");
  for (;;) {
  }
}

void putch(char ch) { *(volatile char *)0x10000000 = ch; }
