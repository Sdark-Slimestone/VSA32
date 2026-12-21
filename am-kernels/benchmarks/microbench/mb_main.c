/* MicroBench 入口：初始化 heap 后调用 bench.c 的 microbench_main("test")。
 * bench.c 编译时用 -Dmain=microbench_main 改名，避免与本 main 冲突。 */
#include <am.h>

extern int microbench_main(const char *args);

static char mb_heap[192 * 1024] __attribute__((aligned(16)));

int main(void) {
  heap.start = mb_heap;
  heap.end = mb_heap + sizeof(mb_heap);
  return microbench_main("test");
}
