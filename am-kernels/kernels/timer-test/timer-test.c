#include <am.h>
#include <klib.h>
#include <klib-macros.h>

// 读取 AM_TIMER_UPTIME (由 CLINT mtime 换算), 验证其流逝接近真实时间。
// 注: klib 的 printf 只支持 %d/%x/%o/%c/%s, 这里用 %d (转 int) 打印。
int main() {
    uint64_t t0 = io_read(AM_TIMER_UPTIME).us;
    printf("timer-test: t0 = %d us\n", (int)t0);

    // 等待"上报时间"流逝 1 秒
    while (io_read(AM_TIMER_UPTIME).us - t0 < 1000000) ;

    uint64_t t1 = io_read(AM_TIMER_UPTIME).us;
    printf("timer-test: t1 = %d us\n", (int)t1);
    printf("timer-test: delta = %d us (%d ms)\n",
           (int)(t1 - t0), (int)((t1 - t0) / 1000));
    printf("timer-test: DONE\n");
    return 0;
}
