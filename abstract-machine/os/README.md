# VSA32 OS 移植（yield-os / RT-Thread 最小启动）

工具链：`clang -O1 -S -emit-llvm -target riscv32-unknown-elf -march=rv32im
-mabi=ilp32 -ffreestanding -fno-builtin` → `llc -march=vsa32 -mcpu=generic
-vsa32-nowin` → `oslink.py` 合并多个 .s → `vsa.py asm` 得到扁平镜像（基址
0x80000000）→ C 仿真器 `vsa32` / Python `vsa.py run`。

目录：

- `am/`：最小 AM 运行时（`include/am.h`、`klib.h`、标准 C 头文件；
  `src/crt0.s`、`src/trap.s`、`src/runtime.c`）
- `rtthread/`：RT-Thread 移植层（`rtconfig.h` 裁剪配置、`port.c` 控制台/中断/
  上下文切换/定时器 tick、`uart.c` 16550 串口设备（轮询 RX）、
  `fsym_start.s`/`fsym_end.s` FSymTab 边界、`shell_input.txt` msh 交互测试
  命令序列）
- `oslink.py`：按 section 分组的多文件“链接器”（局部标号本地化、weak 去重、
  `.rti_fn.*` 排序、`FSymTab` 连续）
- `run_yieldos.sh` / `run_rtthread.sh` / `run_ctest.sh`：构建+运行脚本；
  **默认只跑 C 仿真器**，加 `--both`（或 `BOTH=1`）加跑 Python 参考仿真器对拍
  （保留一键全量双仿真校验）；`run_yieldos.sh`/`run_rtthread.sh` 支持
  `--input FILE` 透传给两套仿真器
- `run_rtthread_shell.sh`：RT-Thread **交互式 msh** 验收脚本（v0.14）——
  用 `--input rtthread/shell_input.txt` 喂 `version`/`help`/`ps`，校验回显、
  命令输出与提示符；默认 C 仿真器，`--both` 追加 Python 对拍（`MAXCYCLES=600000`）
- `build/`：构建产物与日志（all.s / all.lst / all.bin / emu.log / sim.log；
  交互测试为 emu_shell.log / sim_shell.log 及去 cycles 的 .txt）

## 关键设计

1. **ABI**：RT-Thread 移植仍用**无窗口平铺 ABI（`-vsa32-nowin`）**：不再有
   `win ±1`。参数 r8-r13、返回 r8、sp=r14、ra=r15、fp=r30；g1-g7 callee-saved。
   AM 多任务内核（`yield-os`/`thread-os`）同样固定用 **nowin**（`-vsa32-nowin` +
   `am/src/crt0.s`，不带 `--win-pair`；`VSA32_MT_WIN_PAIR=1` 可强行 winpair 做对照）；
   其余 AM kernels（`am-kernels/kernels`）默认用 **winpair 窗口 ABI**
   （`-vsa32-winpair` + `crt0_128_winpair_am.s`、`--win-pair`）。窗口 ABI 与 nowin ABI
   不能混链。`vliw/llvm/cpp/VSA32FrameLowering.cpp` 的 nowin 帧：先
   `sp -= Alloc`（含额外 16B），在 `sp+8` 存调用者 fp、`sp+12` 存 ra；尾声先
   恢复再 `sp += Alloc`。中断陷阱帧建在当前 sp 之下，不会覆盖保存槽。
2. **trap 入口**（`am/src/trap.s`）：trap 到 `__vsa_trap_vector`（mtvec/mret
   不改变硬件窗口号 `cw`），在当前线程栈上开 752B 帧（16B 对齐），保存
   gpr[0..31]、mcause/mstatus/mepc（前 140B 与原布局一致）、陷阱入口的
   `saved_cw`（`winbase`）和 SREG 8..13 旋转配置；关闭数值/谓词旋转后逐窗口
   保存 8 个物理窗口的 `shared[0..8]`、`locals[0..7]` 与打包谓词
   （`Context` 752B，定义见 `am/include/am.h`）。随后调用 C
   `__vsa_irq_handle(Context*)`；返回的 Context* 可能来自另一线程，恢复全部
   窗口、旋转配置、目标 `winbase`、GPR 与 mepc/mstatus 后 `mret`。nowin 下
   `cw` 恒为 0，同一套保存/恢复仍然正确。
3. **AM 事件 / 上下文切换**（`am/src/runtime.c` + `rtthread/port.c`）：
   ecall（`a7=r17=-1`）→ EVENT_YIELD → 用户 handler 返回新 Context*；
   线程内 `rt_hw_context_switch(from,to)` = 设置 from/to 指针后 `yield()`。
   中断上下文的切换（定时器 tick 内 `rt_schedule` → `rt_hw_context_switch_interrupt`）
   在 `__vsa_irq_switch()` 中完成：把被打断的 Context 存入 from->sp，返回
   to->sp 对应的 Context 给 trap.s。
4. **定时器 tick**：CLINT `mtimecmp = mtime + 50000`（每 tick），`mie.MTIE=1`；
   tick hook 调 `rt_interrupt_enter(); rt_tick_increase(); rt_interrupt_leave();`
   并推进 mtimecmp。100 tick/s（与周期数绑定，非真实时间）。
5. **串口控制台与交互 msh（v0.14）**：UART16550 兼容模型（THR putchar；
   RX 侧 v0.14：读偏移 0 = RBR、LSR = 0x60|DR；输入流由仿真器
   `--input FILE` / `-` / `VSA32_INPUT` 注入，默认空流与 v0.13 行为一致；
   无 RX FIFO/中断/波特率定时，仅轮询）。`port.c` 用 `rt_hw_console_output`
   兜底，`uart.c` 注册串口设备 "uart"；`rt_console_set_device("uart")`。
   `_uart_getc` 先查 LSR.DR：无数据返回 -1 并在线程上下文 `rt_thread_delay(1)`
   睡 1 tick（stock `finsh_getchar` 会忙轮询 `rt_device_read`，这样不占满 CPU、
   tick/其他线程照常运行）；有数据读 RBR 返回字节。finsh 负责回显与行编辑
   （`\r`/`\n` 都结束一行），命令表（FSymTab）含 `help`、`version`、`ps`、
   `free`、`clear`、`list`；`ps` 输出线程表（tshell/tidle0/main）。
   因未启用 DFS，stock 提示符是 `msh >`，`rt_hw_board_init` 调
   `finsh_set_prompt("msh /")` 得到验收要求的 `msh />`。
6. **初始化表**：oslink 将 `.rti_fn.0` .. `.rti_fn.6.end` 按 section 名排序
   拼接，`rt_components_board_init/init` 的边界符号范围正确；`FSymTab`
   section 连续排布，`fsym_start.s`/`fsym_end.s` 提供 `__fsymtab_start/end`。
7. **堆**：固定 `0x81000000..0x87E00000`；启动栈顶 `0x87F00000`；RAM 平坦
   128MB 从 0x80000000 起。
8. **性能无关**：普通测试/benchmark 仍使用默认窗口 ABI，未受 nowin 改动影响。

## 运行结果（2026-12-19/20，v0.13/v0.14）

- `run_yieldos.sh`（MAXCYCLES=2200000）：默认 C 仿真器在 2.2M 周期上限输出
  `ABABA`（截断输出，脚本按 `(AB){2}` 判定）；`--both` 时 C 仿真器
  （cycles=2199995）与 Python 仿真器（cycles=2200000）文本输出一致，脚本 exit 0。
- `run_rtthread.sh`（MAXCYCLES=300000）：两个仿真器日志均包含

  ```
   \ | /
  - RT -     Thread Operating System
   / | \     5.0.1 build ...
   2006 - 2022 Copyright by RT-Thread team
  msh />
  ```

  脚本 exit 0（不要求 shell 交互；无输入时 LSR.DR=0，与 v0.13 相同）。
- `run_rtthread_shell.sh`（v0.14，MAXCYCLES=600000，输入
  `rtthread/shell_input.txt` = `version\nhelp\nps\n`）：C 仿真器与 Python
  仿真器（`--both`）UART 文本逐字节一致，输出包含 `msh />version` /
  `msh />help` / `msh />ps` 回显、version 的 RT-Thread banner、help 的
  命令表（clear/version/list/help/ps/free）、`ps` 的线程表
  （`tshell ... running`、`tidle0 ... ready`、`main ... close`），最后停在
  `msh />` 提示符；600000 周期上限内完成（C 仿真器 cycles=599986）。
  说明：`--both` 时 Python 参考仿真器打印 cycles=600000（按 cycle 上限截止），
  C 仿真器打印 599986（`--max` 按 bundle/步数计，截止时 cycle 少 14）；两者
  UART 文本逐字节一致，脚本只比较文本，不要求两者 cycles 相等。
- `run_ctest.sh tests/c_csr_irq.c`：双仿真器输出
  `C_CSR_IRQ PASS ticks=3 yields=2`，cycles=2075，exit 0（旧记录 2077 是
  早期版本的周期数，最新默认 C 回归与 golden 为 2075）。
- 更新（2026-12-25，`trap.s` 扩展为全窗口上下文保存/恢复 + 752B 帧后）：
  `run_ctest.sh am-kernels/tests/vsa32-tests/c_csr_irq.c --both` 双仿真器输出
  仍为 `C_CSR_IRQ PASS ticks=3 yields=2`，cycles=4169（C/Python 一致），exit 0；
  周期增加来自陷阱帧保存/恢复全部窗口的开销。

## 同步

工作区 `vliw/` 是源副本。`bash vliw/os/sync_os.sh`（在 WSL 里运行，Windows
路径经 `/mnt/c/...` 访问）会把 `vsa.py`、tests（含 `.in` 输入文件）、C 仿真器
源码、`os/` 运行时与移植层、ISA v0.12/v0.13/v0.14/v0.15 规格同步到 WSL 源树
（`cpu_project/tools/vsa`、`cpu_project/isa-emu/vsa32`、`cpu_project/isa`）并
重新构建 C 仿真器。
LLVM 后端改动通过 `vliw/llvm/apply_all.sh` 同步到
`/home/sdark/llvm-18-src/llvm/lib/Target/VSA32` 并 `ninja llc`。
验证记录见 `vliw/work/v012/logs/` 与 `vliw/work/uart_rx/logs/`（verify/regress/
bench/simcheck 与两个 OS 的双仿真器日志）。


## NVBoard / AM IOE / RT-Thread + FCEUX（2026-12-21）

- C 仿真器：`vsa32 --nvboard`；设备/环境变量/按键见工作区 `vliw/使用手册.md` §8。
- AM IOE：`am/include/amdev.h`、`am/include/klib-macros.h`、`am/src/runtime.c`（TIMER_UPTIME/INPUT_KEYBRD/GPU_FBDRAW/AUDIO stub）。
- OS/RT-Thread 编译必须加 `-DVSA32_PC_INC=16`；`run_rtthread_128.sh` 已处理。
- `run_fceux_rtos.sh`：把 FCEUX-AM（`~/vsa32/fceux-am`）作为 RT-Thread 线程跑在 VSA32-128 + NVBoard 上；开机先到 `msh />`，手动输入 `mario`（别名 `fceux`）启动，自动加载 `mario` ROM；输出 `~/vsa32/build/fceux_rtos/all.bin`。
- `run_fceux_am.sh`：裸机 AM 直接跑 FCEUX（无 RTOS），开机即 FCEUX；`fceux_am_main.c` 包装 C++ `main(const char*)`，crt0 传 `vsa_mainargs="mario"`；输出 `~/vsa32/build/fceux_am/all.bin`。和 NEMU FCEUX-AM 同路线，但瓶颈仍是 VSA32 解释器，实测只比 RTOS 版快约 6%。
- `FCEUX_CHAR=1 ./run_fceux_am.sh` / `make vsa32-fceux-char`：无 NVBoard/SDL 的字符终端版；FCEUX 去掉 `-DHAS_GUI` 走 ASCII 60×128 输出（关掉 FCEUI_SetShowFPS），键盘由仿真器 `--tty-input`（`vsa_c/src/tty_input.c`）从 stdin 读取并合成 SDL scancode 事件；输出 `~/vsa32/build/fceux_am_char/all.bin`。
- 关键点：
  - `oslink.py` 弱符号覆盖修复（drop weak 时保留调用点到强符号）。
  - `rtthread/uart.c` 空 RX 用 `rt_thread_yield()`。
  - `rtthread/fceux_task.c` 提供 msh 命令 `mario` / `fceux`（启动线程）与 `vsa_coop_yield`；**开机只进 RT-Thread shell，手动输入命令才启动 FCEUX**；线程时间片设为 `0x7fffffff`（避免定时器抢占切换），在 `AM_INPUT_KEYBRD`/GPU sync 时协作让出。
  - FCEUX malloc 堆 `[0x81000000,0x83000000)`，RT-Thread 堆 `[0x83000000,0x87E00000)`（编译 `port.c` 时 `-DVSA_FCEUX_RTOS`）。
  - NVBoard 直连扩展补丁：`vliw/os/nvboard_ext.patch`；备份在 `~/vsa32/archive/script-backups-20261221/nvboard/`。
- 操作：`make vsa32-fceux`；按键 J/K/U/I/W/S/A/D 与 Q/ESC；非实时（约 3M bundle/s，进 Mario 标题约 50s，进 1-1 约 110s）。


### 轻量解释器（--lite）
- `vsa_c/src/core/lite_exec.c`（+ `lite_decoder.h`）：B/P 热路径直接执行 + 延迟写列表；X 车道/SYS/陷阱/非法编码整体回退原 `isa_exec_once()`，ISA 机制完整保留。
- 用法：`vsa32 --lite ...` 或 `VSA32_LITE=1 make vsa32-fceux-char`。
- 实测 FCEUX 字符版 20M cycles：原解释器 6.54s → lite 1.56s（约 4.2×），stdout 逐字节一致。


### FPS 计数修正（AM_TIMER_UPTIME 实时化）

- 现象：FCEUX 日志 `(System time: Ns) FPS = ...` 显示个位数甚至 0，但游戏实际能玩（VSA32 lite 下约 15 fps）。
- 原因：FCEUX 的 `FCEUD_GetTime()` 调用 `AM_TIMER_UPTIME`；AM runtime 原实现读 CLINT `mtime`，而快速仿真器 `mtime` 按 cycle 递增（1 cycle = 1 µs 的假定），emulator 每秒执行几千万 cycle，导致“模拟器内时间”比真实时间快几倍到十几倍，FPS 被除数放大。
- 修正：新增 host 实时设备 `0x10100020`（`CLOCK_MONOTONIC` 微秒，64-bit 锁存，从仿真器启动归零）；FCEUX 构建（`run_fceux_am.sh` / `run_fceux_rtos.sh`）给 AM runtime 加 `-DVSA_FCEUX_REALTIME`，让 `AM_TIMER_UPTIME` 读这个实时设备；CLINT `mtime` 仍按 cycle 递增，RT-Thread tick、AM/RT-Thread 确定性测试和 C/Python 双仿真不受影响。
- 验证（GUI/AM 镜像 headless + lite，300M cycles）：`(System time: 1s) FPS=59 → 29 → 19 → 14 → 稳定 15`（前 ~4 秒是 FCEUX `ShowFPS` 的 60 帧环形窗口热身，之后为真实 FPS）；`System time` 现从 0 开始按真实秒递增。
- 注意：字符版在构建时关闭了 `FCEUI_SetShowFPS` 以保持 ASCII 画面干净，所以字符版不打印 FPS 文本；GUI/RTOS 版会打印真实 FPS。


## 10. Workbench 目录结构（2026-12-21 整理，仿 ysyx-workbench）

```
/home/sdark/vsa32/                  # VSA32 workbench 根
├── README.md / env.sh / Makefile   # 手册、环境、顶层 make 目标（make vsa32-*）
├── bin/                            # 用户快捷命令（vsa32、vsa32-c、vsa32-bench...）
├── build/                          # 所有构建输出
├── archive/                        # 旧备份/实验归档
├── docs/                           # 交接文档、改进记录、补丁
├── abstract-machine/
│   ├── am/                         # AM 头文件 + runtime.c + crt0/trap
│   ├── runtime/                    # klib/libc/softfloat/crt0/vsa_link/build 脚本
│   └── os/                         # RT-Thread 移植 + OS/AM/FCEUX 运行脚本
├── am-kernels/
│   ├── tests/{cpu-tests,vsa32-tests}/ # ysyx cpu-tests + VSA32 汇编/C 测试
│   ├── benchmarks/                 # CoreMark/Dhrystone/MicroBench
│   ├── kernels/{hello,typing-game,snake,hell-game}/            # 小游戏移植示例
├── nemu/                           # VSA32 C 仿真器（原 isa-emu/vsa32）
├── tools/                          # vsa.py 汇编/参考仿真 + run_c/test/regress 脚本
├── timing/                         # 时序/预取/分支评估脚本
├── nvboard/                        # NVBoard 副本（带 VSA32 直连扩展）
├── fceux-am/                       # FCEUX-AM 源 + 马里奥 ROM
├── rt-thread-am/                   # RT-Thread-am 源（原 Templates 下，已迁入）
└── llvm/{src,vsa32-backend,build}  # LLVM 源/后端/构建目录符号链接
```

- `cpu_project` 只保留原 RTL/Chisel/NVBoard 基础工程与原始 makefile；VSA32 的 `make vsa32-*` 目标已搬到 `~/vsa32/Makefile`，在 `~/vsa32` 下执行。
- 常用：`cd ~/vsa32 && make vsa32-check`；`make vsa32-c FILE=foo.c`；`make vsa32-fceux` / `vsa32-fceux-am` / `vsa32-fceux-char`。


## 11. ysyx cpu-tests 迁移

- 已从 `~/ysyx-workbench/am-kernels/tests/cpu-tests` 拷入 `~/vsa32/am-kernels/tests/cpu-tests/`（39 个 C 测试，保留原 `Makefile`/`include/`/`tests/`）。
- 新增 VSA32 运行器 `run_cpu_tests.sh` 与顶层目标：
  ```bash
  cd ~/vsa32 && make vsa32-cpu-tests            # 默认按当前 VSA32_WIDTH（默认 128）
  cd ~/vsa32 && make vsa32-cpu-tests BOTH=1     # 同时跑 Python 参考仿真
  ```
- 验证：39/39 PASS（`[cpu-tests] ALL PASS`，width=128）。其余 ysyx 项目的 C/汇编测试仍放在 `am-kernels/tests/vsa32-tests/`。
- 目录名与 ysyx 对齐：`am-kernels/benchmarks/`（原 bench）、`am-kernels/kernels/hell-game/`（原 games/hell-game）、`am-kernels/tests/cpu-tests/` + `vsa32-tests/`。


## 12. RT-Thread 启动显示对齐 RISC-V ysyx BSP

- `abstract-machine/os/rtthread/` 现在使用与 RISC-V `rt-thread-am/bsp/abstract-machine` 对齐的 rtconfig（DFS/RTC/UTEST/CPUTIME/ADT/工作队列等）和同样的启动流程：
  - `am-apps.data.size = 0, am-apps.bss.size = 0`（VSA32 没有 am-apps 段，数值为 0）
  - `heap: [...]`
  - RT-Thread 5.0.1 banner
  - `[I/utest] utest is initialize success.` / `total utest testcase num: (0)`
  - `Hello VSA32!`（对应 RISC-V 的 `Hello RISC-V!`，由 `INIT_ENV_EXPORT` 打印）
- UART 自动喂入与 RISC-V BSP 相同的启动命令序列：
  `help / date / version / free / ps / pwd / ls / memtrace / memcheck / utest_list`
  - `help` 命令列表、`date`（无 RTC，打印 1970 + UTC+8）、`ps` 线程表（含 sys workq/timer）与 RISC-V 版结构一致
  - `memtrace`/`memcheck` 与 RISC-V 一样未启用，显示 command not found
- RISC-V BSP 最后还会自动执行 `am_fceux_am mario`；VSA32 为保留此前“手动输入 mario 启动”的用法，默认只自动跑到 `utest_list` 并停在 `msh />`。要完全照 RISC-V 自动进入 FCEUX：
  ```bash
  RT_BOOT_AUTO_FCEUX=1 make vsa32-fceux
  ```
  合并镜像里已提供 `am_fceux_am` 命令别名（与 `mario`/`fceux` 等价）。
- 验证（128 宽，2M cycles 内）：完整启动文本包含上述所有行，`help` 含 ls/cp/mv/cat/rm/cd/pwd/mkdir/mkfs/mount/umount/df/echo/tail/date/utest_list/utest_run，`ps` 带 sys workq/timer/tshell/tidle0/main，最后 `msh />` 正常。
- 为控制合并镜像大小（VSA32-128 ±1MB JAL 限制），FCEUX 合并构建不编入 elmfat/romfs/cputime/misc/pipe 等不影响显示的命令组件；并将 support 对象排在 FCEUX 前避免 JAL 越界。


## 13. ysyx AM kernels 迁移（hello / typing-game / snake）

- 已从 `~/ysyx-workbench/am-kernels/kernels` 迁移 `hello`、`typing-game`、`snake` 到 `~/vsa32/am-kernels/kernels/`，原 Makefile 保留；`run_kernel.sh` 其余内核默认 winpair，可用 `VSA32_WIN_PAIR=0|1` 覆盖；多任务内核 `yield-os`/`thread-os` 固定默认 nowin（不受 `VSA32_WIN_PAIR` 影响，`VSA32_MT_WIN_PAIR=1` 可强行 winpair 对照）。
- 顶层目标：
  ```bash
  cd ~/vsa32
  make vsa32-kernel NAME=hello
  make vsa32-kernel NAME=typing-game NVBOARD=1     # NVBoard 窗口里玩打字游戏
  make vsa32-kernel NAME=snake NVBOARD=1           # NVBoard 窗口里玩贪吃蛇
  ```
  - 不带 `NVBOARD=1` 时用 `--max MAXCYCLES` 无窗口冒烟运行（默认 20M cycles）。
  - typing-game 原 VLA `uint32_t blank_line[screen_w]` 会触发 VSA32 llc 崩溃，已改为固定大小数组 `[4096]`。
  - `am/include/klib.h` 的 stdio 声明改为 `#include <stdio.h>` 避免与 `snake.c` 的 `getc/putc` 冲突；`limits.h` 补了 `LLONG_MAX/LLONG_MIN/ULLONG_MAX`；`runtime.c` 的 `vsa_mainargs` 支持 `-DVSA32_MAINARGS` 覆盖，kernel 运行时传入自己的名字。
- 验证：`hello` 输出 `Hello, AbstractMachine! mainargs = 'hello'.`（exit=0 halted=1）；`typing-game`/`snake` 编译成功并能在无窗口 `--max` 下运行（typing-game 输出 `Type 'ESC' to exit` 与 Hit/Miss 统计；snake 输出 `GAME OVER`/`Press Q to Exit`）。
- 未迁移的重型 kernel：`bad-apple`（带 mp4 资源）、`litenes`（第二套 NES 模拟器）、`blockchain`（C++）等；需要时再单独适配。


## 14. 默认编译开启寄存器窗口（window + win-pair）

- 默认值：`VSA32_WIN_PAIR=1`（`env.sh`、顶层 Makefile、`run_c.sh`、bench、FCEUX-AM、AM kernels、cpu-tests 都默认开启）。
- 具体行为（128 位）：
  - `llc` 加 `-vsa32-winpair`（不再传 `-vsa32-nowin`）
  - 启动代码用 `abstract-machine/os/crt0_128_winpair_am.s`（在 window crt0 基础上补了 `la r8, vsa_mainargs`，并导出 `__vsa_winpair_handler` 以便 oslink 不重命名）
  - `vsa.py asm` 加 `--win-pair`，仿真器加 `--win-pair`
  - 普通 C（`run_c.sh`）、benchmarks、FCEUX-AM（GUI/字符）、`vsa32-kernel`、`vsa32-cpu-tests` 均已按窗口 ABI 构建验证
- 验证：
  - `make vsa32-cpu-tests`（默认 128）39/39 PASS，使用 window+winpair
  - `make vsa32-kernel NAME=hello` 输出正常；FCEUX 字符窗口版 5M cycles 冒烟 `ROM is mario, cycles=4968322 exit=0`
  - 之前 `vsa32-cpu-tests` 39/39、FCEUX 窗口冒烟均通过
- 回退开关：
  ```bash
  VSA32_WIN_PAIR=0 make vsa32-fceux-char   # 或 vsa32-cpu-tests / vsa32-kernel / vsa32-c
  ```
- 多任务内核 `yield-os`/`thread-os` 固定默认 nowin：`run_kernel.sh` 与顶层 Makefile 对这两个 kernel 选 `-vsa32-nowin` + `am/src/crt0.s`、不加 `--win-pair`，`VSA32_WIN_PAIR=1`/`VSA32_KERNEL_WIN_PAIR=1` 都不会把它们切到窗口 ABI；如需窗口方式对照，用显式反向开关 `VSA32_MT_WIN_PAIR=1`（`VSA32_MT_WIN_PAIR=1 bash am-kernels/kernels/run_kernel.sh yield-os` 或 `make vsa32-kernel NAME=yield-os VSA32_MT_WIN_PAIR=1`，默认 `0`）。`am/src/trap.s` 目前仍是无条件保存/恢复全部 8 个物理窗口与数值/谓词旋转状态（Context 752B），是否回退成只存 GPR 的轻量版本仍在评估；nowin 下上下文切换靠 ecall/定时器中断返回新线程的 `Context*` 恢复 GPR。改回 nowin 的原因：多任务固定用无窗口调用约定，避免每切一个线程保存全部 8 个物理窗口（每线程 752B 保存区，中断/测试周期开销 2075→4171）。实测：`make vsa32-kernel NAME=yield-os` 打印 `[kernel] ABI: nowin` 输出 `ABABAB...`；`VSA32_MT_WIN_PAIR=1` 时打印 `[kernel] ABI: winpair`。
- 例外：RT-Thread 移植（`run_rtthread*.sh`、`run_fceux_rtos.sh`）当前仍用 `-vsa32-nowin`，因为它的上下文切换/异常入口还没接寄存器窗口状态的保存恢复；把 RT-Thread 的 context switch 接到窗 ABI 是后续工作。（AM 多任务内核同样默认 nowin，但原因不同：见上一条。）
- ISA 布局（2B+1P+1X → 3B+1）对 OS/运行库的影响与坑见 `docs/VSA32-3B1-改造说明.md`（无版本位、必须全量重编、两套预编运行库按 ABI 选择）。
- FCEUX-AM 缓存：window 对象缓存在 `build/fceux_rtos/fceux_s_win`，nowin 缓存仍在 `fceux_s`，两者互不覆盖。


## 15. 可调硬件窗口数量与 lite 的 WIN/WAIT 快路径

- 仿真器新增 `--windows N` / 环境变量 `VSA32_WINDOWS=N`（范围 8..16，默认 8；用户窗口 0..N-2，N-1 为陷阱窗口）。
  - `N=8` 保持原架构：用户窗口 0..6，窗口 7 给异常处理程序。
  - `N=16`：用户窗口 0..14，FCEUX 峰值调用深度 11 层可完全放进硬件窗口，不再触发虚拟窗口 trap。
  - 窗口数组关系：`locals[MAX_WINDOWS][16]`、`shared[MAX_WINDOWS+1][8]`、`pbank[MAX_WINDOWS]`，`MAX_WINDOWS=16`；`WIN/ERET/winbase` 的边界按 `vsa_nwindows` 动态计算。
  - `VSA32_WIN_STATS=1` 会打印 `win-stats: max_vwin_depth=... inferred_call_depth=... pushes=... pops=...`。
- lite 解释器补上 **WIN/WAIT 快路径**（仅 128 位、单 X 车道；虚拟模式/非法 WIN 组合/其它 X 操作仍回退旧解释器）。
- 实测（FCEUX 字符 window 构建，lite，50M cycles）：
  - `--windows 16`：13 帧 / 3.68s ≈ **3.53 fps**，`max_vwin_depth=0`，`pushes=0`
  - nowin 对照：13 帧 / 3.70s ≈ **3.52 fps**
  - `--windows 8`（100M cycles）：仅 8 帧 / 13.54s ≈ **0.59 fps**，`max_vwin_depth=5`（深度 11 层），`pushes=441,972`（窗口溢出 trap 44 万次）
- 校准：`main + 10` 层递归 → `max_vwin_depth=5`；`main + 15` 层 → `max_vwin_depth=10`，即 `包含 main 的调用深度 = max_vwin_depth + 6`。
- 当时（v0.16）的限制：`N>8` 时若调用深度超过 N-1 触发窗口 trap，handler 按 8 窗口硬编码 6/7 号窗口，不匹配。**现状已改**：`crt0_128_winpair*.s` 用 `trap_cw` 动态定位用户顶窗与陷阱窗，8..16 窗下的溢出路径都可用；FCEUX 峰值 11 层，用 N=16 不溢出最快。
- 用法：
  ```bash
  VSA32_WINDOWS=16 VSA32_WIN_PAIR=1 make vsa32-fceux-char
  VSA32_WINDOWS=16 VSA32_WIN_PAIR=1 make vsa32-fceux-am
  # 或直接：vsa32 --windows 16 --win-pair ...
  ```
  仿真器默认仍是 8 窗口（保持架构/测试兼容）。


## 16. 手写预取（MANUAL_FAPB）叠加基准与 timing

- 已将 `work/fapb_try` / `work/fapb_try2` 的手写 FAPB 补丁合并进正式 `am-kernels/benchmarks/`，全部由 `-DMANUAL_FAPB` 保护，默认构建不变：
  - CoreMark `core_matrix.c`：matrix_sum 的 C[] 4 字节流（area 31）
  - Dhrystone `dry.c`：`fapb_strcmp`（area 30/31）与 `fapb_strcpy`（area 30）
  - MicroBench `bench.c` checksum()、`bf/bf.c` BF 指令流（area 30）、`md5/md5.c` k[]/r[] 表（area 30/31）
- 构建：`CFLAGS_EXTRA="-DMANUAL_FAPB -I/home/sdark/vsa32/abstract-machine/runtime"`，运行仿真器加 `--timing --mem-profile ysyx`；窗口对照加 `--win-pair --windows 16`。
- 注意（3B+1）：上面的 area 30/31 是旧的 5 位区域号写法；现在区域号只有 3 位（0..7，固定 8 区、队列深度 8），`pfstrm 30` 汇编直接报 `area out of range 0..7`，走 `-DMANUAL_FAPB` 前要先把这些源文件的区域号改成 0..7。
- 实测（ysyx 慢内存 timing cycles；CoreMark iter=1，Dhrystone runs=200，MicroBench test settings）：

| 基准 | plain nowin | plain window16 | FAPB nowin | FAPB window16 |
|---|---:|---:|---:|---:|
| CoreMark | 3,125,377 | 2,908,827 | 3,064,787 | **2,848,645** |
| Dhrystone | 643,117 | 641,130 | 381,527 | **381,119** |
| MicroBench | 2,504,141 | 2,387,170 | 2,330,712 | **2,217,535** |

- 叠加手写预取相对同 ABI 无 FAPB（window16）：CoreMark −2.07%，Dhrystone −40.56%，MicroBench −7.11%；window16+FAPB 相对 plain nowin：−8.85% / −40.74% / −11.45%。
- 功能周期（window16，C 仿真 PASS）：CoreMark 314,396→313,828，Dhrystone 69,187→52,592，MicroBench 370,518→364,874。
- 说明：CoreMark 只有 matrix_sum 一条流，Dhrystone 手写了 strcmp/strcpy（占大头），MicroBench 覆盖 bf/md5/checksum；其余子项（如 queen）仍是不规则访问，不能靠顺序 FIFO 预取。


## 17. SETROT 单条旋转配置指令（第一次试验）

- 【历史编码，v0.16 的 20 位 X 槽】新增 X 车道 tag 13 `SETROT`：一次写入数值旋转和谓词旋转的 base/size/cur 共 6 个 SREG。3B+1（v0.19）起 `SETROT` 是**专用槽 tag 15、字段只占 `f[7:0]`**，只支持 `base=0`、`size∈{0,8}`（`size=0` 时 `cur=0`），其余组合编码不出来并按非法指令 trap（EINFO `0x20`）；现行编码见 `docs/VSA32-ISA.md` §4.2。当时的字段编码：
  ```
  [19:16] tag=13
  [15:11] pred cur (5)
  [10:9]  pred size: 0=0(disable),1=8,2=16,3=32
  [8:7]   pred base code*8 (0/8/16/24)
  [6:3]   num cur (4)
  [2:1]   num size: 0=0(disable),1=8,2=16
  [0]     num base: 0=0,1=8
  ```
  非法组合（size 编码越界、cur>=size、base+size 越界等）按非法 X 指令 trap。
- 已改动并验证：
  - `tools/vsa.py`：汇编/编码、decode/执行、timing 依赖、控制类打包；test14 通过（C/Python cycles=26 一致）。
  - C 仿真器 `exec.c`：decode_x tag13、执行写 6 个 SREG、timing scoreboard；`--lite` 自动回退旧解释器。
  - LLVM 后端：`VSA32InstrInfo.td` 加 `SETROT`；`VSA32AutoPasses.cpp` 的 SWP 配置/尾部复位改用它，编译通过并重建 `llc`。
- 三基准实测（window16，ysyx timing，SWP 默认开）：
  - SETROT 前：CoreMark 2,908,827 / Dhrystone 641,130 / MicroBench 2,387,170
  - SETROT 后：CoreMark 2,910,040 / Dhrystone 641,130 / MicroBench 2,387,112
  - **SETROT 单独上线没有实际收益**（+1,213 / 0 / −58 cycles，约噪声级）：SWP 的 setup/tail 在循环外，占比很小；当前真正瓶颈仍是“完整展开后 SWP 没循环可做”。
- 第 3 步简单部分展开试验（改 `UNROLL_FLAGS` 为 unroll-count=2/4 或 partial-threshold=40）全部比默认差，未改默认；自动的“每循环在展开/SWP/部分展开间选优”成本模型还没实现。
- 目前状态：功能与兼容性已验证，低能见度收益；不是可宣称的性能优化。
