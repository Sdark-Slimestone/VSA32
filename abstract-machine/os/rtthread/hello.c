#include <klib.h>
#include <rtthread.h>

static int hello(void) {
  rt_kprintf("Hello VSA32!\n");
  return 0;
}
INIT_ENV_EXPORT(hello);
