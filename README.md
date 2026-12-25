# VSA32-128 使用手册

> 项目唯一性交接文档仍是 `VSA32-128-交接文档.md`（工作区 `vliw/HANDOVER.md` 的同步副本）。本手册只讲“怎么用”和“东西在哪”。

## 1. 目录地图（WSL `/home/sdark`）

| 路径 | 内容 |
|---|---|
| `~/vsa32/` | 整理后的工作入口：`README.md`、`env.sh`、`bin/` 包装命令、`build/` 默认输出、`archive/` 旧实验归档 |
| `~/cpu_project/` | 项目仓库：`VSA32-128-交接文档.md`、`tools/vsa/`（汇编器/参考仿真器/运行库/测试脚本）、`isa-emu/vsa32/`（C 快速仿真器，`vsa32` 可执行）、其它 CPU 文档/历史 RTL |
| `~/llvm-18-src/` | LLVM 18 源码；VSA32 后端在 `llvm/lib/Target/VSA32/` |
| `~/llvm-build-vsa32/` | LLVM 构建目录，编译器 `bin/llc`（`ninja -C ~/llvm-build-vsa32 llc` 重建） |
| 工作区 `vliw/` | `/mnt/c/Users/sdark01/Documents/deepseek-harness/default-workspace/vliw/`：项目主文档/bench/timing/脚本；`~/vsa32/tools` 与 `~/vsa32/docs/VSA32-128-交接文档.md` 是其同步副本 |
| 其它目录 | `ysyx-workbench`、`verilator`、`voice-bridge`、`ppt-master`、`Templates` 等与本项目无关，保持原位 |

整理后 `~/vsa32/archive/` 里保存了从 home 根目录移走的旧实验目录与散落输出（`bench_builds/`、`experiments/`、`loose_home_files/`、`tool_outputs/`、`script-backups-20261221/`，清单见 `move-manifest.txt`），没有删除数据。

`~/vsa32/build/` 是默认输出根目录：`cprog*`、`bench128_*`、`tests/`、`t.s/t.ll/t.c` 等都落在这里，不再散落到 home 根目录。

## 2. 默认配置：全开

`~/vsa32/env.sh` 已由 `~/.bashrc` 自动 source，新开会话即生效：

```bash
source ~/vsa32/env.sh        # 手动生效
```

默认档（全 ISA 扩展开启）：

- `VSA32_WIDTH=128`（VSA32-128，16B 包）
- `VSA32_WIN_PAIR=1`：窗口调用/返回同包 ABI（配套 `libc_rt_128_winpair`、`softfloat_rt_128_winpair.s`、`crt0_128_winpair.s`）
- `VSA32_TARGET_MEM=off` / `VSA32_PREFETCH_POLICY=off`：自动异步预取默认关闭；需要时显式设 `slow`/`fast`/`strict` 打开（`off` 为当前默认）
- 编译器后端默认：if-conversion（含包数成本模型）、谓词逻辑合并（布尔树降低默认关闭）、SWP/旋转寄存器、窗口调用保留 l0-l7 掩码，全部开启；benchmark/C 默认 `-O1` + 逐 TU 展开 flags，不做 LTO
- 构建运行库（`runtime/build_libc.sh`、`build_softfloat.sh`）默认 `VSA32_DISABLE_IFCOV=0`

工作区脚本（`vliw/bench/run_bench.sh`、`vliw/vsa/run_c.sh`、`runtime/build_libc.sh` 等）也默认同样档位；**应用和 libc/softfloat 必须同档重建/链接**，不要混用 fast/slow/off 库。

### 常用回退/对照开关

| 目的 | 写法 |
|---|---|
| 预取切 fast/off/strict | `VSA32_PREFETCH_POLICY=slow bash ...` 显式开启（默认 `off`） |
| 关 SWP/旋转 | `LLC_EXTRA=-vsa32-disable-swp` |
| 关窗口同包 | `VSA32_WIN_PAIR=0`（同时切旧独占协议运行库；`nowin` 模式不混链） |
| 关 if-conversion | 构建库时 `VSA32_DISABLE_IFCOV=1`；C 编译 `LLC_EXTRA=-vsa32-disable-ifconv` |
| 输出目录 | `OUT=...`（bench）或 `VSA32_BUILD=...`（整体重定向） |

注意：修改档位后 benchmark 应用与对应运行库要同档重建；`timing/*.sh` 的 `--mem-profile ysyx` 等是仿真器参数，与编译期档位独立。

## 3. 快速上手（包装命令在 PATH 里）

### 3.0 cpu_project 的 make 一键入口（最省事，推荐）

在 WSL 里进入 `~/cpu_project`：

```bash
make help                 # 等同 make vsa32-help
make vsa32-check          # 检查工具链路径 + 打印当前默认档（全开）
make vsa32-c FILE=foo.c [BOTH=1] [OUT=名字]       # 编译并运行 C
make vsa32-bench BENCH=coremark|dhrystone|microbench|all [BOTH=1] [ITER=N]
make vsa32-test           # 汇编/单元测试（默认 C/Python 对拍）
make vsa32-regress        # C 回归 40+19 项
make vsa32-timing         # 三基准 ysyx 时序 C/Python 对拍（先自动构建三基准）
make vsa32-llc            # 重建 llc
make vsa32-libc           # 按默认全开档重建 libc/softfloat
make vsa32-clean          # 清空 ~/vsa32/build（只删构建输出）
```

所有目标默认（128 位 / win-pair / 自动预取默认 off / ifconv+谓词+SWP；手动 FAPB 可用），输出落 `~/vsa32/build/`；已有 RTL 目标（genv/run-nvboard/yosys-sta/npc/emu/sta 等）不受影响。

### 3.1 直接用包装命令

```bash
# 编译并运行 C（默认 128 全开；输出在 ~/vsa32/build/cprog*）
vsa32-run-c hello.c
vsa32-run-c hello.c ~/vsa32/build/mytest -O1 --both   # 额外跑 Python 参考仿真器对拍

# 三个 benchmark（默认 128 全开；输出到 ~/vsa32/build/bench128_<name>/）
vsa32-bench coremark
vsa32-bench dhrystone
vsa32-bench microbench
vsa32-bench-all --both          # 全部构建并 C/Python 双仿真对拍

# 测试/回归（输出到 ~/vsa32/build/tests/ 与 ~/vsa32/build/*_128_*）
vsa32-test                      # 汇编测试 + raw bundle 测试（C/Python）
vsa32-regress --both            # 40 项 -O1 + 19 项 -O0 C 回归

# 时序模型 C/Python 对拍（先确保 build/bench128_* 已构建）
vsa32-timing-check
```

`~/vsa32/bin/` 里还有：`llc`（→ 编译器）、`vsa32`（→ C 快速仿真器）、`vsa.py`（→ 汇编器/Python 参考仿真器）。

## 4. 直接调用脚本与仿真器

```bash
# C → IR → llc → vsa.py asm → bin → 运行
bash ~/vsa32/tools/run_c.sh src.c [out_prefix] [-O1|-O0] [--both]

# 基准
bash /mnt/c/Users/sdark01/Documents/deepseek-harness/default-workspace/vliw/bench/run_bench.sh \
     coremark|-O1|1|[--both]
bash /mnt/c/Users/sdark01/Documents/deepseek-harness/default-workspace/vliw/bench/run_all_bench.sh [--both]
```

常用仿真参数（C 仿真器 `vsa32` 与 Python `vsa.py run` 基本一致）：

- `--width 128 --win-pair`
- `--timing --stats`：开启可选时序模型并输出统计
- `--mem-profile ysyx|sram|psram|flash`（默认 ysyx：取指1/load48/store36）
- `--branch-model ideal|static|real|calibrated --branch-profile coremark|dhrystone|microbench|generic`
- `--pf-port shared|separate --pf-engine pipelined|serial`
- `--pipe 5|6 --branch-resolve ex|mem --if-latency N --load-latency N --store-latency N --pf-latency N`
- `--max N`、`--stats`、`--trace-pc FILE`、`--input FILE`
- C 仿真器退出码与汇总约定：程序正常 halt（`exit=0 error=0`）与到 `--max` 上限干净截停都返回 `0`；汇总行末尾新增 `max-cycles-hit=0|1` 字段（`1` 表示到周期上限截停、`halted=0`，`0` 表示自行 halt 或其他结束）。执行错误 / 程序非零退出返回 `2`；外层 `timeout` 命令超时掐死返回 `124`（脚本不得把 124 当正常截停放行）。需要“程序自己跑完”的自动化测试（如 `run_c.sh`、`run_test_128.sh`、`cpu-tests`）检查 `halted=1`，真挂死跑满上限仍判失败。

手工汇编/Python 参考仿真：

```bash
python3 ~/vsa32/tools/vsa.py asm foo.s -o foo.bin --width 128 --win-pair
python3 ~/vsa32/tools/vsa.py run foo.bin --width 128 --win-pair --max 1000000
```

## 5. 重建工具链

```bash
# 只重建 llc（改了 ~/llvm-18-src/llvm/lib/Target/VSA32 后）
ninja -C ~/llvm-build-vsa32 llc

# 重建默认档运行库（win-pair + 自动预取 off + ifconv；输出覆盖 runtime/libc_rt_128_winpair 等）
cd ~/vsa32/abstract-machine/runtime
bash build_libc.sh
bash build_softfloat.sh
```

工作区 `vliw/vsa` 与 `~/vsa32/tools` 里的同名工具脚本保持一致；改完记得同步。编译器源码的改法：编辑 `~/llvm-18-src/llvm/lib/Target/VSA32/`，工作区副本在 `vliw/llvm/{cpp,td}/`。

## 6. 参考文档与实验记录

- 交接文档：`~/vsa32/docs/VSA32-128-交接文档.md`（= 工作区 `vliw/HANDOVER.md`，完整 ISA/机制/性能结论/§7.10 手写预取实验）
- 性能/时序评估：工作区 `vliw/timing/`；benchmark：`vliw/bench/`
- 手写预取原型：工作区 `vliw/work/fapb_try/`（CoreMark）、`vliw/work/fapb_try2/`（Dhrystone/MicroBench，含 `summary.txt`、`results.csv`、`logs/`）
- 归档索引：`~/vsa32/archive/move-manifest.txt`

## 7. 已知限制提醒

- 全部为软件仿真，无真实硬件/缓存；`--timing` 是评估模型，不是硬件规格。
- 自动异步预取 slow 档在慢内存多笔在途模型下有收益，一包一拍简单模型下可能变慢；nowin/OS 自动关闭。
- 窗口 ABI 与 nowin ABI 不能混链；所有应用/运行库必须同档同 ABI。
- 128 位包是 3B+1 布局且**没有版本位**：旧的 2B+1P+1X 二进制不会必然报错，可能静默跑错；换 ISA 后必须 `make vsa32-libc` + `FCEUX_REBUILD=1` + 清 `build/` 全量重编（见 `docs/VSA32-3B1-改造说明.md`）。
- fapb/PFSTRM 微程序仍需手写，没有自动生成器。


## 8. NVBoard 图形/键盘/RT-Thread/FCEUX（VSA32-128）

### 8.1 C 仿真器 NVBoard 模式

- 默认构建已链接 NVBoard（`make -C ~/vsa32/emu/vsa32 NVBOARD=1`；没装 SDL/NVBoard 时 `NVBOARD=0`）。
- 运行 C 程序时加 `--nvboard`：`make vsa32-c FILE=foo.c VSA32_NVBOARD=1`，或
  `vsa32 --width 128 --win-pair --nvboard foo.bin`。
- `--nvboard` 未显式给 `--max` 时一直运行到窗口关闭。
- NVBoard 扩展（源码补丁见 `vliw/os/nvboard_ext.patch`，已应用到 `~/vsa32/nvboard`，原文件备份在 `~/vsa32/archive/script-backups-20261221/nvboard/`）：
  - UART16550 TX/RX 直连 NVBoard 终端（点击终端面板后可输入）。
  - 输入设备 `0x10100000`：`+0` 状态（1=队列有事件），`+1` 读 SDL scancode 并弹出，`+2` 读 keydown；点击终端时按键进 UART，否则进游戏输入。
  - GPU `0x30000000` 为 640×480 RGB32 帧缓冲；`0x30200000` 为批量 FBDRAW 寄存器区
    （x/y/src/w/h/flags/trigger），写 `+0x18` 触发宿主拷贝并呈现到 NVBoard VGA。
- 自测/调试环境变量：
  - `VSA_NVBOARD_AUTOINPUT='version\n'`：自动点击终端并注入文本（走完整 SDL 事件路径）。
  - `VSA_NVBOARD_AUTOKEYS='I' VSA_NVBOARD_AUTOKEYS_DELAY=19000 VSA_NVBOARD_AUTOKEYS_HOLD=2000`：不聚焦终端，按 tick 间隔注入游戏按键（tick 约每 8192 bundle）。
  - `VSA_NVBOARD_FB_DUMP=/tmp/fb.ppm`：退出时写最后一帧 PPM；`VSA_NVBOARD_DEBUG=1` 打印收键/取键日志。
- 环境变量 `NVBOARD_HOME=/home/sdark/vsa32/nvboard` 已写进 `~/vsa32/env.sh`。

### 8.2 AM IOE 与平台设备

- `os/am/include/amdev.h` 对齐 ysyx AM 设备号/结构；`klib-macros.h` 增加 `io_read/io_write` 等宏；`klib.h` 补齐 string/stdlib/stdio/assert 声明。
- `os/am/src/runtime.c` 实现 `ioe_init/ioe_read/ioe_write`：
  - `AM_TIMER_UPTIME` 读 CLINT mtime（1 cycle = 1 us）。
  - `AM_INPUT_KEYBRD` 从 `0x10100000` 取事件并用 SDL scancode→AM 键码表映射（0=AM_KEY_NONE）。
  - `AM_GPU_CONFIG/STATUS/FBDRAW`：640×480、RGB32，FBDRAW 用批量寄存器一次拷贝矩形；`sync` 触发 NVBoard 呈现。
  - `AM_AUDIO_CONFIG.present=false`（FCEUX 关闭声音）。
- **nowin OS/RT-Thread 编译 `runtime.c` 必须带 `-DVSA32_PC_INC=16`**。它决定 ECALL 返回时 mepc += 16 字节（宏默认为 32，会跳过紧邻的 16B 尾声包）；错的 bundle 会使 `yield()`/定时器切回后跑飞。`run_rtthread_128.sh`、`run_fceux_rtos.sh`、`run_kernel.sh`、`run_yieldos.sh`、`run_ctest.sh`、`run_rtthread.sh`、`run_fceux_am.sh`、`run_cpu_tests.sh` 均已传该宏。
- `oslink.py` 修复弱符号覆盖：丢弃重复弱定义时只重命名弱定义标签/directive，不重命名同文件内的调用点；这样 `__vsa_irq_switch`/`vsa_coop_yield`/`rt_hw_console_output` 才能被强定义真正覆盖（此前同文件调用会绑到死弱桩）。

### 8.3 RT-Thread 交互

- 128 位独立 shell 构建/验证：`bash ~/vsa32/abstract-machine/os/run_rtthread_128.sh`（默认用 `rtthread/shell_input.txt` 跑 version/help/ps；`BUILD_ONLY=1` 只编译）。
- RT-Thread 构建固定使用 128 位包步长；`run_rtthread_128.sh` 已自动带 `-DVSA32_PC_INC=16`。
- UART 空轮询用 `rt_thread_yield()`（`rtthread/uart.c`），NVBoard 键盘输入由 `event.cpp` → UART RX 回调队列送入。
- 合并镜像（RT-Thread + FCEUX）里 tshell 与 FCEUX 线程同为优先级 20；FCEUX 时间片设为 `0x7fffffff`，靠 `vsa_coop_yield()` 在 `AM_INPUT_KEYBRD`/GPU sync 时主动 `rt_thread_yield()`，避免定时器中断抢占切换路径问题；shell 在 FCEUX 让出时运行。

### 8.4 FCEUX-AM + 马里奥（Mario）

- 启动流程：镜像**先进 RT-Thread**，等 `msh />` 出现后，用鼠标点击 NVBoard 右上角终端，输入 `mario`（别名 `fceux`）回车才启动 FCEUX；启动后再点左下角 VGA 画面让终端失焦，标题画面按住 `I`（Start）3~5 秒进入游戏。`help` 可看到 `mario`/`fceux` 命令。
- **字符终端版（无 NVBoard/SDL，最接近 NEMU 的 FCEUX-AM 字符模式）**：`make vsa32-fceux-char`（或 `FCEUX_CHAR=1 bash ~/vsa32/abstract-machine/os/run_fceux_am.sh`）。仿真器默认开启 `--lite` 快路径（并默认 `VSA32_WINDOWS=16` 减少窗口溢出回退）提升 FPS；加 `VSA32_NO_LITE=1` 可关闭对照。
  - FCEUX 编译去掉 `-DHAS_GUI`（只重编 `sdl-video.cpp`，其余对象复用缓存），走 `sdl-video.cpp` 的 `#else` 分支：每帧用 `putch` 打印 60 行 × 128 列 ASCII（`[0;0H` 清屏定位）。
  - 不经 NVBoard/SDL 窗口：输出走 UART/stdout；键盘由仿真器 `--tty-input` 从当前终端读取（raw 模式，按 stdin 字节映射为 SDL scancode，自动合成按下/松开；`VSA32_TTY_HOLD` 默认 3.8M cycles，可用环境变量调）。`Q`/`ESC` 退出，`Ctrl+C` 也会恢复终端设置。
  - 产物 `~/vsa32/build/fceux_am_char/all.bin`（约 1.28MB）；验证：20M cycles 有 ASCII 帧输出、无 RT-Thread；管道在 6s 后送 `q` 能触发 `halt`（cycles=5153819, halted=1, exit=0）。
  - 速度仍是 VSA32 仿真器的极限（约 3M bundle/s，NES 约 1 fps），字符版也不会快很多；字符版只是不依赖 NVBoard/SDL。
- **裸机 AM 图形版（无 RTOS，但显示/键盘经 NVBoard）**：`make vsa32-fceux-am`（或 `bash ~/vsa32/abstract-machine/os/run_fceux_am.sh`）。仿真器默认开启 `--lite` 快路径（并默认 `VSA32_WINDOWS=16` 减少窗口溢出回退）提升 FPS；加 `VSA32_NO_LITE=1` 可关闭对照。
  - 开机直接进入 FCEUX，没有 `msh`；`crt0` 把 `vsa_mainargs="mario"` 传给 `fceux_am_main.c` 包装的 C++ `main(const char*)`。
  - 按键同下面：先点一下左下 VGA 画面（让终端失焦），标题画面按住 `I` 3~5 秒；`Q`/`ESC` 退出。
  - 输出 `~/vsa32/build/fceux_am/all.bin`（128 位 nowin，约 1.3MB），与 RTOS 版共用 `~/vsa32/build/fceux_rtos/fceux_s` 编译缓存。
  - 实测 20M cycles 无窗口：AM 裸机约 6.04s，RT-Thread 版约 6.41s（快约 6%）；瓶颈仍是 VSA32 解释器执行 FCEUX 的 NES/PPU 模拟，不是 RTOS，所以不会像 NEMU 那样快一个量级。
- 构建/运行 RTOS 版：`cd ~/vsa32 && make vsa32-fceux`（或 `bash ~/vsa32/abstract-machine/os/run_fceux_rtos.sh`）。启动脚本默认给仿真器传 `--lite`（并默认 `VSA32_WINDOWS=16`）；在 msh 输入 `mario`（或设 `RT_BOOT_AUTO_FCEUX=1` 自动执行 `am_fceux_am mario`）时无需再传 `--lite`，加 `VSA32_NO_LITE=1` 可关闭对照。
  - `BUILD_ONLY=1` 只构建；`NVBOARD=0 MAXCYCLES=30000000 FCEUX_BUILD_ONLY=0 ...` 可无窗口冒烟测试。
  - 脚本首次会把 FCEUX-AM 源（默认 `~/vsa32/fceux-am`）编译到
    `~/vsa32/build/fceux_rtos/fceux_s/` 缓存，RT-Thread/支持库输出到同一构建目录，产物 `all.bin`（VSA32-128 nowin，-Os，约 1.4MB）。
- 结构：
  - `os/rtthread/fceux_task.c` 用 `__asm__("_Z4mainPKc")` 调用 FCEUX C++ `main("mario")`，以 RT-Thread 线程（priority 20，128KB 栈）运行；对外导出 msh 命令 `mario` / `fceux`（`MSH_CMD_EXPORT_ALIAS`），**不再开机自动启动**；通过 `vsa_coop_yield` 协作让出。
  - ROM：`~/vsa32/fceux-am/nes/rom/mario.nes` 生成 `nes/gen/mario.c` + `roms.h`，嵌入镜像；FCEUX 日志 `ROM is mario` / `Found ROM 'mario'`。
  - 内存划分：FCEUX libc malloc 堆 `[0x81000000, 0x83000000)`；RT-Thread 堆 `[0x83000000, 0x87E00000)`（`VSA_FCEUX_RTOS` 宏下由 `port.c` 设置）；二者不重叠。
  - 显示：FCEUX 256×240 画面居中写到 640×480 GPU 帧缓冲的 (192,120)。
- 按键（NVBoard 窗口里点击终端以外区域让终端失焦）：`J=A`、`K=B`、`I=Start`、`U=Select`、`W/S/A/D=上/下/左/右`；`Q`/`ESC` 触发 `halt(0)`（整个仿真器停止）。
- 启动后 `ps` 可看到 `fceux` 线程（prio 20，栈 0x20000）；启动前只有 tshell/tidle/main。
- 非实时性能提示（实测 VSA32 C 仿真器约 3M bundle/s）：无窗口自动跑到 Mario 标题约 150M cycles（~50s），按 Start 进 World 1-1 约 320M cycles（~110s）。建议用 `MAXCYCLES` 或耐心等；`work/fceux_try/` 留有验证脚本与截图（`fceux_shot.png`、`start.png`、`combined_mario.png`）。
- 自动验证示例（窗口/Dummy 均可，按键注入走 SDL 事件）：
  `VSA_NVBOARD_AUTOKEYS=I VSA_NVBOARD_AUTOKEYS_DELAY=20000 VSA_NVBOARD_AUTOKEYS_HOLD=2000 VSA_NVBOARD_FB_DUMP=/tmp/mario.ppm make vsa32-fceux`。


## 9. 轻量解释器（--lite / VSA32_LITE=1）

- 原解释器 `exec.c` 保留不动（默认）；新增 `vsa_c/src/core/lite_exec.c` + `lite_decoder.h`。
- `vsa32 --lite`（或环境变量 `VSA32_LITE=1`）走轻量道路：
  - 直接在当前 `CPU_State` 上执行 B/P 车道；寄存器/谓词/内存写用小型待写列表延迟提交，避免原解释器每 bundle `old=cpu; next=cpu; cpu=next` 的三次 ~5KB 全量拷贝；
  - 取指直接 `memcpy` RAM 16/32 字节；普通 RAM load/store 直接访存，只有不在 RAM 的访问才走 `mem_read`/MMIO；
  - 无 pipeline/时序模型、无 stats/trace（`--timing`/`--stats`/`--trace-pc` 自动回退原解释器）。
  - **ISA 机制不丢**：任何 X 车道 bundle（WIN/WAIT/SYS/ERET/SRRD/SRWR/MOVA/PFSTRM/PFEND/ROT/BAP/EAP）、B SYSTEM/CSR(0x73)、非法编码、定时器中断/陷阱，在修改状态前整体回退到原 `isa_exec_once()`；因此谓词/窗口/ROT/APB/AAU/CSR/陷阱语义完整保留，只是不在快路径里。
- 实测（FCEUX 字符版 `fceux_am_char/all.bin`，`--tty-input --max 20000000`，无窗口）：
  - 原解释器 6.54s，`--lite` 1.56s → **约 4.2×**；
  - 两者 20M cycles 的完整 stdout 逐字节相同（30,885 字节，`cycles=20000000 exit=0 halted=0 error=0`）；
  - `rtlib_test`（128 win-pair + UART `--input`）old/lite 输出与 cycles（834）完全相同；
  
  - 字符版 160M cycles 已能到 Mario 标题 ASCII 画面（约 20 秒含构建，纯仿真约 12 秒）。
- 用法：`VSA32_LITE=1 make vsa32-fceux-char`（或 `VSA32_LITE=1 make vsa32-fceux-am` / `VSA32_LITE=1 make vsa32-fceux`）。不带该环境变量时仍用原解释器。
- 进一步优化方向：解码缓存（PC→B/P 解码结果）、`gpr_read/write` 内联与 nowin/无旋转快路径、更大步长主循环、UART 输出缓冲。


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

- 已从 `~/ysyx-workbench/am-kernels/kernels` 迁移 `hello`、`typing-game`、`snake` 到 `~/vsa32/am-kernels/kernels/`，原 Makefile 保留；`run_kernel.sh` 默认用 VSA32-128 winpair 编译运行（`VSA32_WIN_PAIR=0` 可回退 nowin），但多任务内核 `yield-os`/`thread-os` 固定 nowin（不受 `VSA32_WIN_PAIR` 影响，也没有切回窗口 ABI 的开关）。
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

- 默认值：`VSA32_WIN_PAIR=1`（`env.sh`、顶层 Makefile、`run_c.sh`、bench、FCEUX-AM、AM kernels、cpu-tests 都默认开启）。例外：AM 多任务内核 `yield-os`/`thread-os` 固定 nowin（`-vsa32-nowin` + `am/src/crt0.s`、不带 `--win-pair`），`VSA32_WIN_PAIR=1` 也切不过去，且没有强行窗口对照的开关。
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
- 例外：RT-Thread 移植（`run_rtthread*.sh`、`run_fceux_rtos.sh`）当前仍用 `-vsa32-nowin`，因为它的上下文切换/异常入口还没接寄存器窗口状态的保存恢复；把 RT-Thread 的 context switch 接到窗 ABI 是后续工作。
- 同样固定 nowin 的还有 AM 多任务内核 `yield-os`/`thread-os`（`run_kernel.sh`、顶层 Makefile 对它们选 nowin，没有切回窗口 ABI 的开关）：作者决定多任务固定用无窗口调用约定，避免每切一个线程就保存/恢复全部 8 个物理窗口（每线程 752B 保存区，中断/测试周期开销 2075→4171）；`am/src/trap.s` 已回退为只存 `gpr[0..31]`/`mcause`/`mstatus`/`mepc` 的轻量版（`Context` 140B、trap 帧 144B，`c_csr_irq` 实测 2144）。
- FCEUX-AM 缓存：window 对象缓存在 `build/fceux_rtos/fceux_s_win`，nowin 缓存仍在 `fceux_s`，两者互不覆盖。


## 15. 可调硬件窗口数量与 lite 的 WIN/WAIT 快路径

- 仿真器新增 `--windows N` / 环境变量 `VSA32_WINDOWS=N`（范围 8..16，默认 8；用户窗口 0..N-2，N-1 为陷阱窗口）。
  - `N=8` 保持原架构：用户窗口 0..6，窗口 7 给异常处理程序。
  - `N=16`：用户窗口 0..14，FCEUX 峰值调用深度 11 层可完全放进硬件窗口，不再触发虚拟窗口 trap。
  - 窗口数组关系：`locals[MAX_WINDOWS][8]`、`shared[MAX_WINDOWS+1][8]`、`pbank[MAX_WINDOWS]`（8-bit），`MAX_WINDOWS=16`；`WIN/ERET/winbase` 的边界按 `vsa_nwindows` 动态计算。
  - `VSA32_WIN_STATS=1` 会打印 `win-stats: max_vwin_depth=... inferred_call_depth=... pushes=... pops=...`。
- lite 解释器补上 **WIN/WAIT 快路径**（仅 128 位、单 X 车道；虚拟模式/非法 WIN 组合/其它 X 操作仍回退旧解释器）。
- 实测（FCEUX 字符 window 构建，lite，50M cycles）：
  - `--windows 16`：13 帧 / 3.68s ≈ **3.53 fps**，`max_vwin_depth=0`，`pushes=0`
  - nowin 对照：13 帧 / 3.70s ≈ **3.52 fps**
  - `--windows 8`（100M cycles）：仅 8 帧 / 13.54s ≈ **0.59 fps**，`max_vwin_depth=5`（深度 11 层），`pushes=441,972`（窗口溢出 trap 44 万次）
- 校准：`main + 10` 层递归 → `max_vwin_depth=5`；`main + 15` 层 → `max_vwin_depth=10`，即 `包含 main 的调用深度 = max_vwin_depth + 6`。
- 当时的限制（v0.16）：`N>8` 时若调用深度超过 N-1 触发窗口 trap，handler 按 8 窗口硬编码 6/7 号窗口。**现已改为用 `trap_cw` 动态定位用户顶窗/陷阱窗**，8..16 窗下溢出路径都可用（见 §21.3、§22.5）。FCEUX 峰值 11 层，用 N=16 不溢出。
- 用法：
  ```bash
  VSA32_WINDOWS=16 VSA32_WIN_PAIR=1 make vsa32-fceux-char
  VSA32_WINDOWS=16 VSA32_WIN_PAIR=1 make vsa32-fceux-am
  # 或直接：vsa32 --windows 16 --win-pair ...
  ```
  仿真器默认仍是 8 窗口（保持架构/测试兼容）。


## 16. 手写预取（MANUAL_FAPB）叠加基准与 timing

- 已将 `work/fapb_try` / `work/fapb_try2` 的手写 FAPB 补丁合并进正式 `am-kernels/benchmarks/`，全部由 `-DMANUAL_FAPB` 保护，默认构建不变：
  - CoreMark `core_matrix.c`：matrix_sum 的 C[] 4 字节流（area 7）
  - Dhrystone `dry.c`：`fapb_strcmp`（area 6/7）与 `fapb_strcpy`（area 6）
  - MicroBench `bench.c` checksum()、`bf/bf.c` BF 指令流（area 6）、`md5/md5.c` k[]/r[] 表（area 6/7）
- 构建：`CFLAGS_EXTRA="-DMANUAL_FAPB -I/home/sdark/vsa32/abstract-machine/runtime"`，运行仿真器加 `--timing --mem-profile ysyx`；窗口对照加 `--win-pair --windows 16`。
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

## 18. 文档索引

- ISA 指令集手册：`docs/VSA32-ISA.md`
- Make/工程构建使用手册：`docs/MAKE.md`
- 开发交接与实验记录：`docs/VSA32-128-交接文档.md`
- 3B+1 改造说明（旧 2B+1P+1X → 3B+1 的动机、字段对照、错误码、坑、提交记录）：`docs/VSA32-3B1-改造说明.md`
- 操作系统/FCEUX 说明：`abstract-machine/os/README.md`
- ysyxSoC RTL 接入与核心交接：`docs/YSYXSOC-INTEGRATION.md`

## 19. 手写预取单元（APB / AAU / FAPB）汇编教程

### 19.1 先记住模型

- 有 **8 个 APB 区**（area 0..7），每区一个 **8 项 × 32 位**的 FIFO（硬件/默认配置；仿真器可用 `--apb-areas/--apb-depth` 临时扩展）。
- 每个区的配置在 SREG：
  - `64 + 4*area + 0`：`aau_base<area>`，源地址
  - `64 + 4*area + 1`：`aau_stride<area>`，元素间字节步长
  - `64 + 4*area + 2`：`aau_count<area>`，要取的元素个数
  - `64 + 4*area + 3`：`aau_ctrl<area>`，元素宽度：bit1:0 = 0→1B，1→2B，2→4B（3 保留）
  - `192 + area`：`aau_status<area>`，只读，bit0 active / bit1 done / bit2 err
- 两种用法：
  1. **固定流**：`srwr` 写配置 → `pfstrm area` 启动 → `mova rd, area` 消费 → `pfend area` 停止。
  2. **可编程微程序**：内存里放 8 字节/条的微程序，`bap rs1` 启动，`mova` 消费，`eap` 停止。
- `MOVA` 取 FIFO 队首；队列空时会等待，若数据源已经结束仍取不到则 trap cause 4（EINFO=area）。
- `BAP` 的程序地址必须 8 字节对齐，最多 32 条指令；`PFSTRM` 不能对已 active 的区重复启动（否则 trap cause 5）。
- 一条 `BAP/EAP` 是必须独占包的 X 指令；`PFSTRM/PFEND/MOVA` 是 APB X 类，手写时用 `--pack` 让汇编器自动装箱即可。

### 19.2 例 1：固定流（4 个 int32）

把下面存成 `pf_fixed.s`：

```asm
.data
.p2align 2
arr:
    .word 10, 20, 30, 40

.text
_start:
    la   g1, arr          # base
    li   g2, 4            # stride = 4 字节
    li   g3, 4            # count = 4 个元素
    li   g4, 2            # ctrl = 2 => 4 字节元素
    srwr aau_base0,   g1
    srwr aau_stride0, g2
    srwr aau_count0,  g3
    srwr aau_ctrl0,   g4

    pfstrm 0              # 启动 area 0 的固定流
    mova  g5, 0
    mova  g6, 0
    mova  g7, 0
    mova  g8, 0
    pfend 0               # 停止 area 0

    add  g5, g5, g6
    add  g7, g7, g8
    add  g5, g5, g7
    li   g6, 100
    beq  g5, g6, ok
    sys  1
ok:
    sys  0
```

汇编 + 运行（`--pack` 模式一行一条标量指令，汇编器自动装进 bundle）：

```bash
cd ~/vsa32
python3 tools/vsa.py asm pf_fixed.s --width 128 --pack --list -o /tmp/pf_fixed.bin
./emu/vsa32/vsa32 --width 128 /tmp/pf_fixed.bin
```

正常结果：`cycles=... exit=0 halted=1 error=0`。

要点：
- `srwr` 第二个操作数必须是**寄存器**，不能直接写立即数；所以先 `li`/`la` 再 `srwr`。
- 数组按 4 字节元素时用 `.p2align 2`；步长、计数按“元素个数”不是字节数。
- 每次 `mova` 从 FIFO 取一个元素；8 深 FIFO 满了预取引擎会背压，不会丢数据。

### 19.3 例 2：固定流，多 area 并行

两个区可以同时活跃，互不干扰：

```asm
    la   g1, arr_a
    li   g2, 4
    srwr aau_base8, g1
    srwr aau_stride8, g2
    srwr aau_count8, g2
    li   g3, 2
    srwr aau_ctrl8, g3

    pfstrm 8
    mova  g5, 8          # 从 area 8 取一个
    pfstrm 31            # area 7 也可同时启动
    mova  g6, 31
    pfend 8
    pfend 31
```

SREG 名字支持 `aau_baseN/strideN/countN/ctrlN/statusN`（N=0..31）。完整测试见 `am-kernels/tests/vsa32-tests/test7_apb32.s`。

### 19.4 例 3：可编程微程序 FAPB（二维行流）

微程序指令每条 8 字节，汇编里用 `.fapb` 伪指令写；数据程序地址要 `.p2align 3`：

```asm
.data
.p2align 3
prog:
    .fapb set_r 0, 3          # mreg0 = 3 行
    .fapb set_ctrl 0, 2       # area 0：4 字节元素
    .fapb set_stride 0, 4     # 行内 stride 4
    .fapb set_count 0, 4      # 每行取 4 个
    .fapb set_base 0, arr     # 第 0 行基址
    .fapb pf 0                # 发 4 个到 area 0 FIFO
    .fapb add_base 0, 16      # 下一行
    .fapb djnz 0, -3          # mreg0--，非 0 跳回 PF（相对下一条的条数）
    .fapb stop

.p2align 2
arr:
    .word 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12

.text
_start:
    la   g5, prog
    bap  g5                   # 启动微程序

    li   g3, 0
    li   g4, 12
loop:
    mova g6, 0                # 从 area 0 FIFO 取一个
    add  g3, g3, g6
    addi g4, g4, -1
    bne  g4, g0, loop

    eap                       # 停止发射（已入 FIFO 的数据仍可消费）
    li   g7, 78               # 1+...+12
    beq  g3, g7, pass
    sys  1
pass:
    sys  0
```

汇编/运行同上：

```bash
python3 tools/vsa.py asm pf_fapb.s --width 128 --pack --list -o /tmp/pf_fapb.bin
./emu/vsa32/vsa32 --width 128 /tmp/pf_fapb.bin
```

`.fapb` 指令集（微程序内部，不是 CPU 指令）：

| 伪指令 | 含义 |
|---|---|
| `.fapb stop` | 停止微程序 |
| `.fapb set_base area, expr` | 设置该区 base（expr 可用 `.word` 式符号） |
| `.fapb set_stride area, imm` | 设置 stride |
| `.fapb set_count area, imm` | 设置 count |
| `.fapb set_ctrl area, imm` | 设置宽度控制 |
| `.fapb pf area` | 按当前配置发一次预取 |
| `.fapb add_base area, imm` | base += imm |
| `.fapb set_r r, imm` | 微寄存器 `m0..m7` 赋值 |
| `.fapb add_r r, imm` | 微寄存器累加 |
| `.fapb djnz r, rel` | `m[r]--`，非 0 跳转；`rel` 是相对**下一条**的指令条数，可为负 |

注意：
- `bap` 的程序地址必须 8 字节对齐，所以 `.p2align 3`；最多 32 条微指令。
- `djnz 0, -3` 表示“下一条再往回 3 条”：这里从 `djnz` 的下一条数回 `pf`。
- 微程序里的 `area` 也可按需换成 0..31；`m0..m7` 是 AAU 内部寄存器，不是 VSA32 的 GPR。
- 测试参考：`test6_fapb.s`（flat+pack）、`test8_fapb_explicit.vsa`（显式 bundle + 符号重定位）。

### 19.5 在 C 程序里使用（`vsa.h` 宏）

C 里不能直接写 `.fapb`，用 `abstract-machine/runtime/vsa.h` 的宏生成同一个 8 字节微程序数组：

```c
#include "vsa.h"
static const uint32_t prog_matrix[] __attribute__((aligned(8))) = {
  VSA_FAPB_SET_BASE(31, (int)matrix),
  VSA_FAPB_SET_STRIDE(31, 4),
  VSA_FAPB_SET_COUNT(31, N*N),
  VSA_FAPB_SET_CTRL(31, 2),
  VSA_FAPB_PF(31),
  VSA_FAPB_STOP(),
};
vsa_bap((int)prog_matrix);
int v = vsa_mova(31);
vsa_eap();
```

固定流对应 `vsa_srwr(64+4*area+k, v)`、`vsa_pfstrm(area)`、`vsa_mova(area)`、`vsa_pfend(area)`，以及 `vsa_srrd(192+area)` 读状态。**不要与自动预取使用同一个 area**；手写微程序常用 area 6/7，编译器自动预取通常避开这些区（以编译结果为准）。

### 19.6 调试清单

- 程序地址没 `.p2align 3` → `BAP` 触发 trap cause 5（EINFO=0）。
- `pfstrm` 对已 active 区再次启动、或 `ctrl&3==3` → trap cause 5。
- 取的数比 `count` 多 → FIFO 空且源结束，`MOVA` 触发 trap cause 4（EINFO=area）。
- `MOVA` 读出的值不对 → 检查 `aau_stride`（字节）、`aau_count`（元素数）、`aau_ctrl`（1/2/4 字节）和数组对齐。
- 手写时把 `--pack` 去掉后要自己保证专用槽（X 类）的独占/配对，建议先用 `--pack` 跑通，再看 `--list` 生成结果。

### 19.7 快速自检

```bash
make vsa32-test BOTH=0     # 包含 test6/test7/test8/test14 等
```


**B 槽固定分工（v0.19，3B+1）**：B0 全功能（ALU/访存/MUL/DIV/控制流/SYSTEM）；B1 只做 ALU-R/I（不含 M 组）/load-store/guard，禁止 MUL/DIV、branch/JAL/JALR、SYSTEM；B2 在 B1 的基础上再禁 load/store（只做 ALU-R/I + guard）。非法槽位角色触发 ILLEGAL trap 3，`EINFO = 0xC0 + lane`（lane=B 槽下标：B1→0xC1，B2→0xC2）。每包资源计数上限已删除，只保留槽位角色与独占包检查。

## 20. AAU/数组加速与 D-cache 稀释实验结论

默认 APB 已定为 **8 区 × 8 深**（FIFO 2,048 bit + 8 区配置 1,024 bit + AAU 状态约 400 bit，合计约 3.5k bit）；自动预取默认关闭，预取只开放给手写 FAPB/APB。

### 20.1 N=64 矩阵乘法（手写 APB 固定流）

`am-kernels/benchmarks/matrix_mul/matrix_mul.c`，`-DMANUAL_PF` 开手写预取；area0 流 A 行（stride 4），area1 流 B 列（stride 256），k 循环两个 `MOVA`。window16、ysyx timing（load 48/store 36）、2-way/64B/命中2周期的**仅时序 D-cache**模型（APB 预取绕过 cache）：

| D-cache | Plain cycles | 手写 APB 预取 cycles | 预取变化 |
|---|---:|---:|---:|
| 无 cache | 19,117,199 | 7,365,242 | **−61.47%** |
| 8KB | 18,854,218 | 7,252,298 | −61.53% |
| 16KB | 7,767,167 | 7,248,742 | −6.67% |
| 32KB | 7,388,969 | 7,245,085 | −1.95% |
| 64KB | 7,052,374 | 7,245,057 | **+2.73%** |

### 20.2 三个基准（无 FAPB vs 手写 FAPB，同一 D-cache 模型）

| D-cache | CoreMark | Dhrystone | MicroBench |
|---|---:|---:|---:|
| 无 cache | −2.10% | −40.22% | −7.29% |
| 4KB | −0.54% | −8.13% | +2.84% |
| 8KB | −0.54% | −8.13% | +2.82% |
| 16KB | −0.54% | −8.13% | +2.92% |
| 64KB | −0.54% | −8.13% | +2.89% |

### 20.3 结论

- **AAU 是“数组加速单元”**：最擅长规则、可预测、长跨度（大 stride）数组流（矩阵列访问、结构体数组等）。无 cache 或 4~8KB 小 cache 下，矩阵 N=64 提升约 **61.5%**；工作集 48KB 装不下 cache，cache 按行取还会浪费带宽。
- **cache 够大后预取收益被稀释**：16KB cache 时矩阵只剩 −6.7%，64KB 时反而 +2.7% 略亏；CoreMark 4KB cache 后只剩 −0.54%，MicroBench 手写 FAPB 甚至 +2.8% 倒挂；Dhrystone 因手写 strcmp/strcpy 仍有 −8.13%。
- **面积对比**：8×8 预取单元约 3.5k bit；8KB D-cache 约 70k bit（20 倍）、16KB 约 140k bit（40 倍）、64KB 约 550k bit（150 倍）。无 SRAM macro 的流片目标下，小 cache + 预取比大 cache 更现实；有 SRAM IP 时再评估大 cache。
- **模型边界**：以上 cache 为仅时序 D-cache（2-way、64B line、hit 2 cycles、写分配，APB 预取绕过 D-cache；未建 I-cache/MSHR/真实内存带宽），趋势可信但绝对值需在有实际 cache/总线的 RTL 或更细模型上复核。开启实验：`vsa32 --timing --mem-profile ysyx --dcache --dcache-size 16 --dcache-ways 2 --dcache-line 64 --dcache-hit 2 ...`。


## 21. 虚拟窗口 trap handler 优化（8 窗）

对 `crt0_128_winpair.s` / `crt0_128_winpair_am.s` 的虚拟窗口 handler 做了三项优化：

1. 去掉 16 槽 local 时代的多余保存/恢复（第二组 l0..l7 + base=8 旋转切换）——旋转区已砍为 8 槽；
2. rotation-off 快路径：`ROT_NUM_SIZE == 0` 时跳过旋转配置的保存/恢复与 SRWR 切换；
3. 谓词保存/恢复打包：p1..p7 打包成一个 32 位字（bit0=p1..bit6=p7），7 次 `sb`+7 次 `lb` 变为 1 次 `sw`+1 次 `lw`，并按 P/X/B 槽位重新排包。

### 21.1 虚拟窗口溢出测试

`am-kernels/benchmarks/vwin_rec/vwin_rec.c`，递归深度 14，window8（10 次 vpush + 10 次 vpop），ysyx timing：

| 版本 | cycles |
|---|---:|
| 原始 handler | 17,571 |
| 去 16 槽冗余 + 旋转关闭快路径 | 14,431 |
| 再加谓词打包（最终） | **11,935** |

相对原始下降 **32.1%**；快速功能模型 2,301 → 2,001 cycles。

### 21.2 普通 benchmark（window16、8×8 APB、固定 B 槽位、自动预取 off）

| 基准 | 无 FAPB | 手写 FAPB | FAPB 变化 |
|---|---:|---:|---:|
| CoreMark | 2,988,573 | 2,926,033 | −2.09% |
| Dhrystone | 640,483 | 382,850 | −40.22% |
| MicroBench | 2,402,795 | 2,226,509 | −7.34% |

与 handler 优化前相比基本持平（CoreMark 2,988,677→2,988,573；Dhrystone 640,463→640,483；MicroBench 2,401,293→2,402,795），因为这些基准在 window16 下不触发虚拟窗口 trap，符合预期。

### 21.3 已知限制

- 当时 handler 按 8 窗布局硬编码用户窗 6 / 陷阱窗 7；**现状已参数化**：handler 用 `trap_cw` 动态定位用户顶窗与陷阱窗（`srrd o1, trap_cw`），9~16 窗下的虚拟窗口 overflow 路径都可用。
- 进一步优化空间：handler 自身重新排包、帧布局压缩（160B→约 96~128B）、lazy spill / 隐藏溢出缓冲。


### 21.4 8 窗 benchmark 对比（真正触发虚拟窗口）

(1) window8 下优化前/后 handler（其余配置：128 位、winpair、8×8 APB、固定 B 槽位、自动预取 off，ysyx timing）：

| 基准 | 旧 handler（001657c） | 新 handler | 变化 |
|---|---:|---:|---:|
| CoreMark plain | 3,201,459 | **3,108,951** | **−2.89%** |
| CoreMark 手写 FAPB | 3,138,631 | **3,046,444** | **−2.94%** |
| Dhrystone plain | 640,463 | 640,483 | 基本持平（无窗口溢出） |
| Dhrystone 手写 FAPB | 382,858 | 382,850 | 基本持平（无窗口溢出） |
| MicroBench plain | 2,514,248 | **2,466,552** | **−1.90%** |
| MicroBench 手写 FAPB | 2,339,085 | **2,290,245** | **−2.09%** |
| Matrix N=64 plain | 19,117,199 | 19,117,199 | 0（无调用/无溢出） |
| Matrix N=64 手写 APB | 7,365,242 | 7,365,242 | 0（无调用/无溢出） |

(2) 新 handler 下 window8 vs window16（同二进制，仅改 `--windows`）：

| 基准 | window8 | window16 | 8 窗相对 16 窗 |
|---|---:|---:|---:|
| CoreMark plain | 3,108,951 | 2,988,573 | +4.03% |
| CoreMark 手写 FAPB | 3,046,444 | 2,926,033 | +4.11% |
| Dhrystone plain / FAPB | 640,483 / 382,850 | 640,483 / 382,850 | 0 |
| MicroBench plain | 2,466,552 | 2,402,795 | +2.65% |
| MicroBench 手写 FAPB | 2,290,245 | 2,226,509 | +2.86% |
| Matrix plain / 手写 APB | 19,117,199 / 7,365,242 | 同左 | 0 |

结论：**8 窗仍保留虚拟窗口机制，但 CoreMark/MicroBench 已经因窗口溢出多花 2~4% 周期；优化后的 handler 把其中约 2~3% 拿了回来，但不如直接上 16 窗（无溢出）快。** 8 窗下手写 FAPB 仍有：CoreMark −2.01%、Dhrystone −40.22%、MicroBench −7.15%。


### 21.5 8 窗 vs 无窗（nowin ABI）

同一批源码、128 位、8×8 APB、固定 B 槽位、自动预取 off、ysyx timing；nowin 用 `-vsa32-nowin` 重编 AM crt0 与 libc 后跑：

| 基准 | 无窗 plain | 8 窗 plain | 8 窗相对无窗 | 16 窗 plain |
|---|---:|---:|---:|---:|
| CoreMark | 3,080,801 | 3,108,951 | **+0.91%** | 2,988,573 |
| Dhrystone | 652,488 | 640,483 | **−1.84%** | 640,483 |
| MicroBench | 2,425,613 | 2,466,552 | **+1.69%** | 2,402,795 |

| 基准 | 无窗 FAPB | 8 窗 FAPB | 8 窗相对无窗 | 16 窗 FAPB |
|---|---:|---:|---:|---:|
| CoreMark | 3,016,936 | 3,046,444 | **+0.98%** | 2,926,033 |
| Dhrystone | 394,874 | 382,850 | **−3.05%** | 382,850 |
| MicroBench | 2,251,407 | 2,290,245 | **+1.72%** | 2,226,509 |

结论：8 窗不是绝对优于无窗：Dhrystone 靠窗口省下调用/保存开销约 1.8~3%，但 CoreMark/MicroBench 因 8 窗溢出的虚拟窗口 trap 反而慢 0.9~1.7%；16 窗无溢出的收益更稳定（CoreMark −3.0%、MicroBench −0.9~1.1%、Dhrystone −1.8~3.1%）。无窗与 8 窗下手写 FAPB 的收益基本一致（CoreMark −2.0~2.1%、Dhrystone −39.5~40.2%、MicroBench −7.2%）。


## 22. ysyx 单 outstanding 访存时序模型修正（重要）

之前 C 仿真器的 timing 模型把 demand load/store 当成可多笔在途（`vsa_timing_demand_inflight` 直接返回，store 不阻塞主流水，load 只有 load-use 才计 48 周期）。这与 ysyx 参考核/ysyxSoC 的**单 AXI master、单 outstanding、阻塞式访存**不符：ysyx 的一次 load 要等 RVALID，store 要等完成，期间不能发下一笔访存。

已修改 `timing_analyze`：维护 `port_free`，demand load/store 依次占用端口，前一笔完成后下一笔才能发出；当前 bundle 等待端口释放及本笔事务完成；预取引擎与 demand 共享端口仲裁。快速功能模型不受影响。

### 22.1 窗口 vs 无窗（新模型，window16/nowin，8×8 APB，固定 B 槽位，自动预取 off，ysyx timing）

| 基准 | nowin plain | win16 plain | 窗口变化 | nowin FAPB | win16 FAPB | 窗口变化 |
|---|---:|---:|---:|---:|---:|---:|
| CoreMark | 4,207,930 | **3,886,622** | **−7.64%** | 4,144,081 | **3,824,030** | **−7.72%** |
| Dhrystone | 1,015,542 | **972,747** | **−4.21%** | 752,650 | **709,758** | **−5.70%** |
| MicroBench | 4,244,673 | **3,991,244** | **−5.97%** | 4,053,737 | **3,798,445** | **−6.30%** |

修正前（可多笔在途的乐观模型）窗口只有 1~3% 收益；修正后无溢出的 16 窗收益变成 **4~8%**，与“窗口省掉每调用实际 callee-save 的 48/36 周期访存”直觉一致。

### 22.2 8 窗对比（新模型，8×8 APB，固定 B 槽位，自动预取 off）

| 基准 | 无窗 plain | 8 窗 plain | 8 窗相对无窗 | 16 窗 plain | 8 窗相对 16 窗 |
|---|---:|---:|---:|---:|---:|
| CoreMark | 4,207,930 | 4,320,236 | **+2.67%** | 3,886,622 | **+11.16%** |
| Dhrystone | 1,015,542 | 972,747 | **−4.21%** | 972,747 | 0 |
| MicroBench | 4,244,673 | 4,221,306 | **−0.55%** | 3,991,244 | **+5.76%** |

| 基准 | 无窗 FAPB | 8 窗 FAPB | 8 窗相对无窗 | 16 窗 FAPB | 8 窗相对 16 窗 |
|---|---:|---:|---:|---:|---:|
| CoreMark | 4,144,081 | 4,257,679 | **+2.74%** | 3,824,030 | **+11.34%** |
| Dhrystone | 752,650 | 709,758 | **−5.70%** | 709,758 | 0 |
| MicroBench | 4,053,737 | 4,028,349 | **−0.63%** | 3,798,445 | **+6.05%** |

结论：无溢出时 8 窗已能拿到 Dhrystone 的 −4.2~5.7% 收益；但 CoreMark/MicroBench 在 8 窗会触发虚拟窗口 trap，反而比无窗慢 0.6~2.7%，比 16 窗慢 5.8~11.3%。8 窗下手写 FAPB 仍有 CoreMark −1.45%、Dhrystone −27.03%、MicroBench −4.57%。

### 22.3 手写 APB 预取收益（新模型，window16）

| 基准 | plain | 手写 FAPB | 变化 |
|---|---:|---:|---:|
| CoreMark | 3,886,622 | 3,824,030 | −1.61% |
| Dhrystone | 972,747 | 709,758 | **−27.03%** |
| MicroBench | 3,991,244 | 3,798,445 | **−4.83%** |
| Matrix N=64 | 32,294,981 | **7,846,082** | **−75.70%** |

单 outstanding 阻塞访存下，矩阵 plain 的 load 全部串行暴露 48 周期，APB 预取的收益从乐观模型的 −61.5% 提高到 **−75.7%**；Dhrystone 手写流收益从 −40.2% 调整为 −27.0%（plain 现在也受阻塞影响，基数变化）。

### 22.4 说明

- 本手册第 20/21 节里基于旧 timing 模型（允许多笔 demand 在途）的周期数和百分比**已被本节取代**；机理结论（AAU 适合规则大跨步数组、cache 会稀释收益、虚拟窗口 handler 优化指令数）仍成立，但绝对周期/百分比需在新模型下重测。
- `--dcache` 命中延迟现在也按阻塞端口计入；cache 对比建议在新模型下重跑。


### 22.5 FCEUX（Mario，char 模式，100M cycles）8~12/16 窗对比

测试命令：`vsa32 --width 128 --win-pair --windows N --tty-input --lite --max 100000000 build/fceux_am_char/all.bin < /dev/null`，统计字符帧数 `\x1b[0;0H`；虚拟窗口 handler 已改为用 `trap_cw` 动态定位用户/陷阱窗口（不再硬编码 6/7）。

| 窗口数 | 100M cycles 内帧数 | 相对 16 窗 | vpush/vpop | 最大虚拟深度 |
|---:|---:|---:|---:|---:|
| 8 | 11 | 42% | 515,328 / 515,327 | 5 |
| 9 | 22 | 85% | 173,359 / 173,359 | 4 |
| 10 | 24 | 92% | 104,891 / 104,891 | 3 |
| 11 | 26 | 100% | 43,426 / 43,426 | 2 |
| 12 | 26 | 100% | 1 / 1 | 1 |
| 16 | 26 | 100% | 0 / 0 | 0 |

结论：

- **FCEUX 甜点是 12 窗**：帧数与 16 窗持平（26 帧/100M cycles），溢出从 8 窗的 51 万次降到 1 次，寄存器比 16 窗少 4 窗（64 个 32 位 GPR）；
- 11 窗帧数也到 26，但仍有 4.3 万次溢出，实际长跑/不同场景会有损失；
- 10 窗约 92%，9 窗约 85%，8 窗只有 42%（2.4× 慢），CoreMark/MicroBench/Matrix 等工作集不同场景与 FCEUX 甜点不同。


## 23. 谓词 / if-conversion 优化评估（2026-12-22）

调整/测试了若干谓词化改进方向：

- **保留 if-conversion 默认开启**，但新增/评估了若干 A/B 过滤参数：
  - `-vsa32-ifconv-no-mem` / `-no-load` / `-no-store`：拒绝含访存的臂；
  - `-vsa32-ifconv-one-mode=a|b`：限制单臂 if 的 CFG 形态；
  - `-vsa32-ifconv-one-fallthrough`：只转换非空臂为布局 fallthrough 的单臂 if；
  - `-vsa32-ifconv-onearm-cost`：对单臂 if 应用 bundle 成本门限。
  实测这些过滤都会损失 CoreMark/Dhrystone 的收益，**默认保持原策略**（以上仅作 A/B 开关）。
- **布尔树降级默认改为关闭**（`VSA32DisableBoolLower` 默认 true；可用 `-vsa32-disable-boollower=false` 打开）：实测当前 benchmark 上无收益且略有指令开销，关闭后 MicroBench 略好，CoreMark/Dhrystone 基本持平。
- 新增 `removeFallthroughJumps` 后处理（去除 if-conversion 产生的、目标正好是布局下一块的无条件 `J`；CFG 语义不变）。

### 23.1 当前阻塞访存模型（ysyx timing，window16，8×8 APB，固定 B 槽位，自动预取 off）

用 `-vsa32-disable-ifconv` 关闭 if-conversion 做 A/B（其余默认，libc/softfloat 已同档重编）：

| 基准 | ifconv 开（默认） | ifconv 关 | 变化 |
|---|---:|---:|---:|
| CoreMark | 3,886,002 | 3,889,494 | **−0.09%** |
| Dhrystone | 973,555 | 972,969 | **+0.06%**（关闭略好） |
| MicroBench | 3,989,244 | 3,991,060 | **−0.05%** |

### 23.2 历史 sram / 5 级 EX 真实分支模型结论（旧模型，供参考）

- CoreMark：谓词开 587,212 / 关 585,063（开慢 +0.37%）；
- MicroBench：513,032 / 512,966（≈0）；
- Dhrystone：782,461 / 792,431（**开快 −1.27%**）；
- 拉大分支清空到 5 级 MEM/6 级：Dhrystone 开快 1.73%/2.20%，MicroBench 6M 才 −0.35%，CoreMark 仍 +0.23%。

结论：**谓词化不是普遍正收益**，其收益取决于分支误预测率、guard 假槽比例和具体分支代价模型；当前实现保留按站点 if-conversion，布尔树降级默认关闭，Dhrystone 类高误预测短臂仍有收益，CoreMark/MicroBench 在当前模型下差异仅 ±0.1% 量级。


### 23.3 分支误预测惩罚 4 周期对比（ysyx timing，window16）

新增 `--branch-penalty N` 可直接覆盖分支清空周期（默认 2；7 级 EX 等效 4）。同一组 ifconv 开/关二进制：

| 基准 | 配置 | penalty=2 | penalty=4 | penalty4 相对 penalty2 |
|---|---|---:|---:|---:|
| CoreMark | ifconv 开 | 3,886,002 | 3,901,164 | +0.39% |
| CoreMark | ifconv 关 | 3,889,494 | 3,908,114 | +0.48% |
| Dhrystone | ifconv 开 | 973,555 | 976,367 | +0.29% |
| Dhrystone | ifconv 关 | 972,969 | 974,995 | +0.21% |
| MicroBench | ifconv 开 | 3,989,244 | 4,004,904 | +0.39% |
| MicroBench | ifconv 关 | 3,991,060 | 4,008,097 | +0.43% |

4 周期下 ifconv 的开/关差：CoreMark −0.18%（开好于关 6,950 cycles）、MicroBench −0.08%（开好 3,193）、Dhrystone +0.14%（关好 1,372）。相对 penalty=2，惩罚加大使 CoreMark/MicroBench 的 ifconv 收益略微扩大，但 Dhrystone 在当前阻塞模型下仍是关闭略优。


### 23.4 分支误预测惩罚 8 周期对比（ysyx timing，window16）

| 基准 | 配置 | penalty=2 | penalty=4 | penalty=8 | p8 相对 p2 |
|---|---|---:|---:|---:|---:|
| CoreMark | ifconv 开 | 3,886,002 | 3,901,164 | **3,931,488** | +1.17% |
| CoreMark | ifconv 关 | 3,889,494 | 3,908,114 | 3,945,354 | +1.44% |
| Dhrystone | ifconv 开 | 973,555 | 976,367 | **981,991** | +0.87% |
| Dhrystone | ifconv 关 | 972,969 | 974,995 | 979,047 | +0.62% |
| MicroBench | ifconv 开 | 3,989,244 | 4,004,904 | **4,036,224** | +1.18% |
| MicroBench | ifconv 关 | 3,991,060 | 4,008,097 | 4,042,690 | +1.29% |

8 周期下 ifconv 开/关差：CoreMark −0.35%（开好 13,866 cycles）、MicroBench −0.16%（开好 6,466）、Dhrystone +0.30%（关好 2,944）。惩罚越高，CoreMark/MicroBench 的 ifconv 相对收益继续扩大；Dhrystone 在当前阻塞模型下反而继续是关闭略好。


### 23.5 轻量静态站点过滤尝试（未改默认）

尝试在 if-conversion 中按站点增加静态过滤（均做成 A/B 参数，默认关闭）：拒绝含访存的臂（no-mem/no-load/no-store）、只保留 B 形态单臂（one-mode=a/b）、只保留布局 fallthrough 单臂（one-fallthrough）、单臂 bundle 成本门限（onearm-cost）、单臂长度阈值（onearm-max=1/2）。

结果：这些过滤都不能同时赢三个 benchmark——no-mem/nostore 让 MicroBench 略好（约 −485 cycles）但丢 Dhrystone/CoreMark 收益；one-mode=a 同样；onearm-max=1 退回到 ifconv 关闭；one-fallthrough 无变化；onearm-cost 等价于关闭单臂转换。默认保持 if-conversion 原策略，仅把布尔树降级默认关闭（`VSA32DisableBoolLower=true`）和 `removeFallthroughJumps` 后处理留下。

结论：要做到“按站点挑难预测短臂”，静态规则不够，需要站点级 profile（分支 taken/mispred）或 PGO 分支权重；否则只能在 Dhrystone 类与 CoreMark/MicroBench 类之间折中。


### 23.6 站点级 profile 引导 if-conversion（已实现）

工具链现在支持轻量 profile 流程：

1. 用 `-vsa32-disable-ifconv` 编译训练二进制；
2. 仿真器运行：
   ```bash
   vsa32 --timing --mem-profile ysyx --windows 16 --pc-profile /tmp/prof.txt app.bin
   ```
   `--pc-profile` 输出每 PC 条件分支的 `taken total mispred`；
3. 映射到编译器站点（函数名 + 函数内条件分支序号）：
   ```bash
   python3 tools/ifconv_profile.py train/all.s /tmp/prof.txt /tmp/ifprof.txt
   ```
4. 编译目标程序时传入：
   ```bash
   LLC_EXTRA="-vsa32-ifconv-profile=/tmp/ifprof.txt"
   ```
   编译器按站点 profile 检查 `mispred/total`（默认门槛 0.03）与 guard 假率成本，只转换预计划算的短臂；无 profile 时保持原策略。

A/B 实测（ysyx timing、window16、8×8 APB、固定 B 槽位、自动预取 off）：

| 基准 | 默认 ifconv | profile ifconv | ifconv 关 |
|---|---:|---:|---:|
| CoreMark | 3,886,002 | **3,886,002** | 3,889,494 |
| Dhrystone | 973,555 | **972,969** | 972,969 |
| MicroBench | 3,989,244 | **3,989,244** | 3,991,060 |

profile 版在 CoreMark/MicroBench 保持默认/最优，在 Dhrystone 拿到关闭 ifconv 的最优值（比默认少 586 cycles）；代价是需要对每个程序/基准做一次训练 profile。工作区脚本：`tools/ifconv_profile.py`；仿真器选项 `--pc-profile`。



自动集成：
un_bench.sh 支持 VSA32_IFCONV_PGO=1，会自动编训练版（ifconv off）→ 跑 --pc-profile → 映射 → 再编带 profile 的正式版；输出目录下生成 pgo_train/、ifconv.prof、pgo_profile.log。

### 23.7 profile if-conversion 在大分支惩罚下的表现

同一组二进制，改变 `--branch-penalty`：

| penalty | 基准 | 默认 ifconv | profile ifconv | ifconv 关 |
|---:|---|---:|---:|---:|
| 4 | CoreMark | 3,901,164 | **3,901,164** | 3,908,114 |
| 4 | Dhrystone | 976,367 | **974,995** | 974,995 |
| 4 | MicroBench | 4,004,904 | **4,004,904** | 4,008,097 |
| 8 | CoreMark | 3,931,488 | **3,931,488** | 3,945,354 |
| 8 | Dhrystone | 981,991 | **979,047** | 979,047 |
| 8 | MicroBench | 4,036,224 | **4,036,224** | 4,042,690 |
| 16 | CoreMark | 3,992,136 | **3,992,136** | 4,019,834 |
| 16 | Dhrystone | 993,239 | **987,151** | 987,151 |
| 16 | MicroBench | 4,098,864 | **4,098,864** | 4,111,530 |

profile 版在三个基准×三个惩罚下都拿到了 `默认/关闭` 中的更优者：CoreMark/MicroBench 保持默认最优，Dhrystone 保持关闭最优。相对 ifconv 关闭的收益随惩罚增大：CoreMark −0.18%（4）/−0.35%（8）/−0.69%（16），MicroBench −0.08%/−0.16%/−0.31%；Dhrystone 相对默认少 1,372/2,944/6,088 cycles。



## 贡献与署名

- 项目设想、需求提出：sdark
- 当前工程实现、代码、调试、测试与文档编写：DeepSeek 与 GPT-6.3 Astra（AI 协作完成）
- sdark 明确不将 AI 的劳动成果据为己有。
