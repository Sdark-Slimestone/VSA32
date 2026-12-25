# VSA32 工程 Make/构建使用手册

适用目录：`~/vsa32`（WSL）。工作区镜像在 `vliw/`；所有默认输出在 `~/vsa32/build/`。

## 1. 快速开始

```bash
# 环境变量（~/.bashrc 已自动 source）
source /home/sdark/vsa32/env.sh

cd /home/sdark/vsa32
make vsa32-help      # 看所有顶层目标
make vsa32-check     # 检查 llc / 仿真器 / 工具链 / 目录

make vsa32-test                  # 汇编/ISA 测试，默认 C + Python 双仿真
make vsa32-cpu-tests             # 39 个 ysyx C 测试
make vsa32-bench BENCH=coremark  # 基准
```

默认档（`env.sh` / 顶层 Makefile）：
`VSA32_WIDTH=128`、`VSA32_WIN_PAIR=1`（窗口 ABI + winpair）、`VSA32_TARGET_MEM=off`、`VSA32_PREFETCH_POLICY=off`、`FCEUX_NVBOARD=1`。

128 位包当前是 **3B+1 布局**（3 个 35 位 B 槽 + 1 个 23 位专用槽，无 L 字段）。包内没有版本位：ISA 变更后旧二进制不会必然报错而可能静默跑错，必须全量重编（`make vsa32-libc`、`FCEUX_REBUILD=1`、清 `build/`）。详见 `docs/VSA32-3B1-改造说明.md`。

所有顶层构建都调用 `tools/`、`abstract-machine/`、`am-kernels/` 下的脚本，不依赖旧的 `~/cpu_project`。

## 2. 目录与子项目

| 目录 | 内容 | 主要构建入口 |
|---|---|---|
| `tools/` | `vsa.py`、`run_c.sh`、测试/回归脚本 | 顶层 make / 直接脚本 |
| `emu/vsa32/` | C 仿真器 `vsa32` | `make -C emu/vsa32` |
| `abstract-machine/am/` | AM 头文件、runtime、crt0、trap | 由 runtime/脚本引用 |
| `abstract-machine/runtime/` | libc/softfloat/启动文件生成 | `build_libc.sh`、`build_softfloat.sh` |
| `abstract-machine/os/` | RT-Thread/FCEUX/OS 运行脚本 | `run_*.sh` |
| `am-kernels/benchmarks/` | CoreMark/Dhrystone/MicroBench | `run_bench.sh`、`run_all_bench.sh` |
| `am-kernels/tests/cpu-tests/` | ysyx 39 个 C 测试 | `run_cpu_tests.sh` |
| `am-kernels/tests/vsa32-tests/` | VSA32 汇编/ISA 测试（含 test14 SETROT） | `tools/run_test_128.sh` |
| `am-kernels/kernels/` | hello/typing-game/snake 等 AM kernel | `run_kernel.sh` |
| `fceux-am/` | FCEUX 源码与 ROM | `abstract-machine/os/run_fceux_*.sh` |
| `rt-thread-am/` | RT-Thread 源码 | `run_fceux_rtos.sh`、`run_rtthread_128.sh` |
| `nvboard/` | NVBoard 图形外设（已构建 `build/nvboard.a`） | 顶层仿真器链接 |
| `llvm/` → `/home/sdark/llvm-18-src` | VSA32 LLVM 后端源码 | `ninja -C /home/sdark/llvm-build-vsa32 llc` |
| `timing/` | C/Python 时序对拍 | `check_c_py_128.sh` |
| `docs/` | 本文档、ISA 手册、交接文档 | — |

## 3. 顶层 Make 目标

### 3.1 检查与帮助

| 命令 | 作用 |
|---|---|
| `make` / `make vsa32-help` / `make help` | 打印目标帮助 |
| `make vsa32-check` | 检查 `llc`、`vsa32`、`vsa.py`、`run_c.sh`、`vsa_link.py`、`bin/vsa32` |

### 3.2 C 程序

```bash
make vsa32-c FILE=foo.c                       # 编译并跑 C 程序
make vsa32-c FILE=foo.c BOTH=1                # C + Python 双仿真对拍
make vsa32-c FILE=foo.c OPT=-O2               # 指定优化级别
make vsa32-c FILE=foo.c OUT=myprog            # 输出到 build/myprog
make vsa32-c FILE=foo.c VSA32_NVBOARD=1       # 在 NVBoard 窗口运行
make vsa32-c FILE=foo.c NO_RUN=1              # 只构建不运行
```

- `FILE` 可以是绝对路径；相对路径先找当前目录，再找 `tools/`。
- 默认输出目录 `build/cprog`；`OUT` 为相对名时落在 `build/`。
- 相关变量：`OPT`、`NO_RUN`、`VSA32_NVBOARD`、`BOTH`/`VSA32_BOTH`、`VSA32_WIDTH`、`VSA32_WIN_PAIR`、`VSA32_TARGET_MEM`、`VSA32_PREFETCH_POLICY`、`VSA32_DISABLE_IFCOV`。

### 3.3 基准

```bash
make vsa32-bench BENCH=coremark
make vsa32-bench BENCH=dhrystone ITER=2000
make vsa32-bench BENCH=microbench
make vsa32-bench BENCH=all BOTH=1
```

- `BENCH=coremark|dhrystone|microbench|all`；`ITER` 省略时默认 CoreMark=1、Dhrystone=2000、MicroBench=0（test settings）。
- `OPT` 默认 `-O1`；`BOTH=1` 增加 Python 参考仿真对拍。
- 底层：`am-kernels/benchmarks/run_bench.sh <name> [opt] [iter] [--both]`。
- 基准源码已合入手写 FAPB 补丁，全部用 `-DMANUAL_FAPB` 保护，默认不启用；启用示例：
  ```bash
  CFLAGS_EXTRA="-DMANUAL_FAPB -I/home/sdark/vsa32/abstract-machine/runtime" \
    make vsa32-bench BENCH=all
  ```

### 3.4 测试与回归

| 命令 | 内容 | 说明 |
|---|---|---|
| `make vsa32-test` | 汇编/ISA 测试（test1..test14、hello、raw bundle 等） | 默认 C + Python 双仿真；`BOTH=0` 只跑 C |
| `make vsa32-regress` | C 回归测试 | 默认 C；`BOTH=1` 加 Python |
| `make vsa32-cpu-tests` | ysyx `cpu-tests` 39 个 C 测试 | `BOTH=1` 加 Python；当前 39/39 PASS |
| `make vsa32-timing` | 重跑三基准（C）并做 C/Python 时序对拍 | 调用 `timing/check_c_py_128.sh` |

### 3.5 工具链/运行库重建

```bash
make vsa32-llc     # ninja -C /home/sdark/llvm-build-vsa32 llc
make vsa32-libc    # 重编 AM runtime 的 libc/softfloat（独占/winpair 两档）
```

- 改了 LLVM 后端或指令定义：先 `make vsa32-llc`，再按需 `make vsa32-libc` 和重编 FCEUX/测试/基准。
- 改了 `emu/vsa32/src/core/cpu.h`（结构体布局）：**必须** `make -C /home/sdark/vsa32/emu/vsa32 -B`，否则旧 `.o` 结构体不匹配。
- 改了 `tools/vsa.py` 不需要编译；它同时是汇编器和 Python 参考仿真器。

### 3.6 FCEUX（三种形态）

三种形态的启动脚本（NVBoard 图形、字符版、headless 及 RTOS）默认都会给仿真器传 `--lite` 快路径并默认设 `VSA32_WINDOWS=16`（减少窗口溢出回退）；需要回退完整解释器做对照时加 `VSA32_NO_LITE=1`。

1. **裸机 AM FCEUX + NVBoard 图形（默认马里奥，`GAME=` 可选其他 20 个 ROM）**
   ```bash
   make vsa32-fceux-am
   VSA32_NO_LITE=1 make vsa32-fceux-am                      # 关闭 lite 对照
   VSA32_WIN_PAIR=0 make vsa32-fceux-am                     # 无窗口 ABI 对照
   FCEUX_BUILD_ONLY=1 make vsa32-fceux-am                   # 只编不跑
   FCEUX_MAXCYCLES=50000000 make vsa32-fceux-am             # 限时运行
   ```
   输出：`build/fceux_am/all.bin`（字符/图形缓存见 `build/fceux_rtos/fceux_s_win` 等）。
2. **裸机 AM FCEUX 字符终端（无 NVBoard/SDL）**
   ```bash
   make vsa32-fceux-char
   VSA32_NO_LITE=1 make vsa32-fceux-char                    # 关闭 lite 对照
   FCEUX_MAXCYCLES=5000000 make vsa32-fceux-char
   ```
   输出：`build/fceux_am_char/all.bin`；终端直接打印字符画；字符模式默认关闭 FCEUX ShowFPS。
3. **RT-Thread + FCEUX 合并镜像（msh 里启动 FCEUX）**
   ```bash
   make vsa32-fceux
   VSA32_NO_LITE=1 FCEUX_MAXCYCLES=2000000 make vsa32-fceux  # 关闭 lite 对照，限时运行
   RT_BOOT_AUTO_FCEUX=1 make vsa32-fceux    # 启动后自动执行 am_fceux_am mario
   FCEUX_BUILD_ONLY=1 make vsa32-fceux
   ```
   默认带 NVBoard（`FCEUX_NVBOARD=1`），启动到 `msh />` 后输入 `mario` 启动游戏；`FCEUX_NVBOARD=0` 为无窗口 headless（不交互，按 `MAXCYCLES` 跑完）。输出 `build/fceux_rtos/all.bin`。

- FCEUX 相关环境变量：`VSA32_NO_LITE=1`（关闭默认 lite，回退完整解释器做对照/排查）、`VSA32_LITE=1`（仍可显式让仿真器开 lite；脚本现已默认带 `--lite`，通常无需再设）、`VSA32_WINDOWS=16`（仿真器物理窗口数，FCEUX 脚本默认已设为 16，避免 11 层调用在 8 窗口下溢出回退拖慢 lite；可显式改回 8..16）、`VSA32_WIN_STATS=1`（窗口统计）、`VSA32_WIN_PAIR=0`（nowin 对照）、`FCEUX_REBUILD=1`（强制重编 FCEUX 对象缓存）、`RT_BOOT_AUTO_FCEUX=1`。
- **内置 ROM（21 个）**：`fceux-am/nes/rom/rom (1).tar.bz2` 解出后由 `nes/build-roms.py` 生成 `nes/gen/*.c` + `roms.h`，全部嵌入 FCEUX 镜像（约 3.2MB）。ROM 名：
  `100in1, balloon, battlecity, bomberman, castlevania, circus, exerion, f1, karateka, kungfu, loderunner, lunarpool, mario, mario3, pacman, pinball, skydestroyer, spartanx, starforce, stargate, tetris`。
  裸机选择：`GAME=tetris make vsa32-fceux-am` / `GAME=tetris make vsa32-fceux-char`（默认 mario）；RT-Thread 里用 `fceux tetris`（`mario`/`fceux` 无参数默认 mario）。21 个 ROM 已在字符版 headless 下全部验证能识别并启动。
- **FCEUX 对象缓存**：窗口缓存与 nowin 缓存分开；改 LLVM/运行库/源码后若要新代码生效，需 `FCEUX_REBUILD=1`。改窗口 ABI/winpair 后不要混用旧缓存。
- 窗口 trap handler：`crt0_128_winpair*.s` 用 `trap_cw` 动态定位用户顶窗/陷阱窗（不再硬编码 6/7 号窗），`VSA32_WINDOWS=8..16` 下溢出路径都可用；FCEUX 峰值 11 层，用 16 窗口不溢出最快，一般程序默认 8 窗（溢出时走虚拟窗口 handler，已是优化版：`save_rot_off`/`vpop_rot_off` 快速路径 + 谓词打包 + `winpair_tgt` CSR）。

### 3.7 Kernel

```bash
make vsa32-kernel NAME=hello NVBOARD=1
make vsa32-kernel NAME=typing-game MAXCYCLES=1000000
make vsa32-kernel NAME=snake NVBOARD=1
make vsa32-kernel NAME=timer-test MAXCYCLES=5000000
make vsa32-kernel NAME=yield-os MAXCYCLES=2200000
make vsa32-kernel NAME=thread-os MAXCYCLES=500000
# yield-os/thread-os 固定 nowin（没有切回窗口 ABI 的开关）
make vsa32-kernel NAME=demo MAINARGS=1 NVBOARD=1
make vsa32-kernel NAME=slider NVBOARD=1
make vsa32-kernel NAME=blockchain MAXCYCLES=20000000
make vsa32-kernel NAME=litenes NVBOARD=1
make vsa32-kernel NAME=bad-apple MAXCYCLES=3000000
```

- 已移植 kernel：`hello`、`typing-game`、`snake`、`hell-game`、`timer-test`、`yield-os`、`thread-os`、`demo`（8 个演示子程序，`MAINARGS=1..8`：ant/galton/hanoi/life/aclock/cmatrix/donut/bf）、`slider`、`blockchain`、`litenes`、`bad-apple`。（ysyx 的 `nemu` 目录只是“在 NEMU 平台跑”的包装，不是 AM 程序，未移植。）
- `NVBOARD=1` 开图形窗口；`MAXCYCLES` 传 `--max`；`MAINARGS` 传 `VSA32_MAINARGS`（默认等于 `NAME`）；`GAME` 仅用于 FCEUX。
- ABI：其余 10 个内核（`hello`、`typing-game`、`snake`、`hell-game`、`timer-test`、`demo`、`slider`、`blockchain`、`litenes`、`bad-apple`）默认 winpair，可用 `VSA32_WIN_PAIR=0|1` 或 `VSA32_KERNEL_WIN_PAIR`（make）覆盖；**多任务内核 `yield-os`/`thread-os` 固定 nowin**（`run_kernel.sh` 里直接 `WIN_PAIR=0`：`-vsa32-nowin` + `abstract-machine/am/src/crt0.s`，汇编/仿真不带 `--win-pair`），不受 `VSA32_WIN_PAIR=1`、`VSA32_KERNEL_WIN_PAIR=1` 影响，也**没有任何切回窗口 ABI 的反向开关**——回退轻量 `trap.s` 后多任务必须 nowin。`am/src/trap.s` 是 86 行轻量版：只保存/恢复当前上下文必需的 `gpr[0..31]`、`mcause`、`mstatus`、`mepc`，`Context` 140B（`gpr[32]`@0、`mcause`@128、`mstatus`@132、`mepc`@136），trap 栈帧 144B（16B 对齐）；`am/include/am.h` 的 `Context` 与 `runtime.c` 的 `kcontext` 同步为 140B（栈顶 4B 对齐、只初始化 32 个 gpr）。曾有一版把 trap.s 扩成无条件保存/恢复全部 8 个物理窗口与数值/谓词旋转配置（`Context` 752B），现已回退。nowin 下多任务上下文切换靠 ecall/定时器中断返回新线程的 `Context*` 恢复 GPR 完成（定时器 `EVENT_IRQ_TIMER` 分发保留，tick 抢占仍生效）。多任务固定 nowin 的理由：固定用无窗口调用约定，避免每切一个线程都保存/恢复全部 8 个物理窗口。运行 nowin 的 AM 代码需 `-DVSA32_PC_INC=16`（`run_kernel.sh` 各分支、`run_yieldos.sh`、`run_ctest.sh`、`run_rtthread.sh` 均已传该宏）。行为：`make vsa32-kernel NAME=yield-os` 打印 `[kernel] ABI: nowin`；`VSA32_WIN_PAIR=1 make vsa32-kernel NAME=yield-os` 仍是 `[kernel] ABI: nowin`；`VSA32_WIN_PAIR=1 make vsa32-kernel NAME=thread-os` 打印 `[kernel] ABI: nowin`；`make vsa32-kernel NAME=hello` 打印 `[kernel] ABI: winpair`。
- kernel 默认使用 host 实时时钟（`-DVSA_FCEUX_REALTIME`，AM_TIMER_UPTIME 走 RTIME 0x10100020），所以 snake 步进、typing-game FPS、bad-apple/slider/demo 动画按真实时间节奏；想回周期计时可自行去掉该宏重编。
- 底层：`am-kernels/kernels/run_kernel.sh <name> [--nvboard] [--max N]`；支持递归 `.c/.cpp/.S`、C++ 去异常/RTTI、`.incbin`、`.set`；输出 `build/kernel_<name>/all.bin`。
- `bad-apple` 需要先由 `jntm.mp4` 用 ffmpeg 生成 `build/video.frame`、`build/audio.pcm`（已生成；清理后可重跑 `work/port_bad_apple.py` 或见目录内 README）。

### 3.8 清理

```bash
make vsa32-clean     # 删除并重建 VSA32_BUILD 指向的目录（默认 /home/sdark/vsa32/build）
```

⚠️ 会清空所有构建产物（含 FCEUX 对象缓存、benchmark 输出）；不会删除源码/`build` 之外的目录。不要把它指向 `/`、`/home/sdark` 等路径（Makefile 有保护检查）。

## 4. 顶层 Make 变量

可在命令行覆盖，例如 `make vsa32-bench BENCH=all VSA32_WIDTH=128 VSA32_WIN_PAIR=0`：

| 变量 | 默认 | 说明 |
|---|---|---|
| `VSA32_HOME` | `/home/sdark/vsa32` | 工程根 |
| `VSA32_TOOLS` | `$(VSA32_HOME)/tools` | 工具目录 |
| `VSA32_RUNTIME` | `$(VSA32_HOME)/abstract-machine/runtime` | AM runtime/库 |
| `VSA32_LLC` | `/home/sdark/llvm-build-vsa32/bin/llc` | VSA32 llc |
| `VSA32_EMU` | `$(VSA32_HOME)/emu/vsa32/vsa32` | C 仿真器 |
| `VSA32_BUILD` | `/home/sdark/vsa32/build` | 所有构建输出 |
| `VSA32_BENCH` | `$(VSA32_HOME)/am-kernels/benchmarks` | 基准脚本目录 |
| `VSA32_TIMING` | `$(VSA32_HOME)/timing` | 时序对拍目录 |
| `VSA32_WIDTH` | `128` | 包宽：固定 128 |
| `VSA32_WIN_PAIR` | `1` | 128 位窗口同包 ABI；`0` 回退独占 WIN。对多任务内核 `yield-os`/`thread-os` 无效（它们固定 nowin，无覆盖开关） |
| `VSA32_TARGET_MEM` | `off` | 编译期自动预取档：slow/fast/off/strict（默认 off，手动 FAPB 不受影响） |
| `VSA32_PREFETCH_POLICY` | `off` | 覆盖自动预取档（优先于 TARGET_MEM） |
| `VSA32_DISABLE_IFCOV` | `0` | `1` 关 if-conversion |
| `VSA32_BOTH` / `BOTH` | 空 | `1` 时测试/部分目标加 Python 参考仿真 |
| `FCEUX_NVBOARD` | `1` | `vsa32-fceux`/`vsa32-fceux-am` 是否 NVBoard |
| `FCEUX_MAXCYCLES` | 空 | FCEUX 运行周期上限 |
| `FCEUX_BUILD_ONLY` | `0` | FCEUX 只构建不运行 |
| `GAME` | `mario` | 裸机 FCEUX 默认加载的 ROM 名（`vsa32-fceux-am`/`vsa32-fceux-char`） |
| `MAINARGS` | 等于 `NAME` | kernel 的 mainargs 字符串（如 `demo` 的 `1`..`8`） |
| `FILE` | — | `vsa32-c` 源文件 |
| `OUT` | `build/cprog` | `vsa32-c` 输出名/路径 |
| `OPT` | — / `-O1` | C/基准优化级别 |
| `NO_RUN` | 空 | `vsa32-c` `1` 只构建 |
| `BENCH` | — | `vsa32-bench` 目标 |
| `ITER` | 各基准默认 | 基准迭代/测试规模 |
| `NAME` | — | `vsa32-kernel` 名称 |
| `NVBOARD` | 空 | `vsa32-kernel` 图形开关 |
| `MAXCYCLES` | 空 | `vsa32-kernel` 周期上限 |

> 注意区分 `NVBOARD`（内核目标的 make 变量）和 `VSA32_NVBOARD`（C/FCEUX 的环境变量）；二者最终都传给底层脚本。

## 5. 底层脚本与环境变量

### 5.1 `tools/`

```bash
python3 tools/vsa.py asm foo.s -o foo.bin --width 128 [--pack] [--win-pair]
python3 tools/vsa.py run foo.bin --width 128 [--max N] [--input in.txt]
bash tools/run_c.sh <file.c> <out_base> [-O1] [--both]
bash tools/run_test_128.sh [--c-only|--both]
bash tools/run_regress_128.sh [--both]
```

- `run_c.sh` 用 `VSA32_WIDTH`、`VSA32_WIN_PAIR`、`VSA32_TARGET_MEM`、`VSA32_PREFETCH_POLICY`、`VSA32_DISABLE_IFCOV`、`VSA32_NVBOARD`、`VSA32_BUILD`。
- `run_test_128.sh` 同时跑 C 仿真器与 Python 仿真器，要求 cycles/exit/halted/error 一致；`--c-only` 只跑 C。
- `run_test_128.sh` 是汇编测试；`run_regress_128.sh` 是 C 回归。

### 5.2 `abstract-machine/runtime`

```bash
cd abstract-machine/runtime
bash build_libc.sh        # 生成 libc_rt / libc_rt_128 / libc_rt_128_winpair 等 .s
bash build_softfloat.sh   # 生成 softfloat_rt 各档
```

或 `make vsa32-libc`。修改编译器/ISA/runtime 后，若要让预编译运行库也用新代码，需要重跑这两个脚本；只想让用户代码生效则可暂不重编库。

### 5.3 `abstract-machine/os`（OS/FCEUX 运行脚本）

| 脚本 | 用途 |
|---|---|
| `run_rtthread.sh` | 128 位 RT-Thread |
| `run_rtthread_128.sh` | 128 位 RT-Thread（可调窗口/nowin） |
| `run_rtthread_shell.sh` | RT-Thread shell 版本 |
| `run_fceux_am.sh` | 裸机 AM FCEUX（GUI 或 `FCEUX_CHAR=1` 字符） |
| `run_fceux_rtos.sh` | RT-Thread + FCEUX 合并镜像 |
| `run_ctest.sh` / `run_yieldos.sh` | 调度/OS 测试 |
| `sync_os.sh` | 工作区 `vliw/` → WSL `~/vsa32/` 同步（os/、bench、tests、docs 等） |

常用环境变量：`VSA32_WIDTH`、`VSA32_WIN_PAIR`、`VSA32_LITE`、`VSA32_WINDOWS`、`VSA32_WIN_STATS`、`FCEUX_CHAR`、`FCEUX_REBUILD`、`RT_BOOT_AUTO_FCEUX`、`NVBOARD`、`MAXCYCLES`、`BUILD_ONLY`。

### 5.4 `am-kernels/`

```bash
bash am-kernels/benchmarks/run_bench.sh coremark -O1 1 [--both]
bash am-kernels/benchmarks/run_all_bench.sh [--both]
bash am-kernels/tests/cpu-tests/run_cpu_tests.sh [--both]
bash am-kernels/kernels/run_kernel.sh hello [--nvboard] [--max 1000000]
```

基准常用环境变量：`VSA32_WIDTH`、`VSA32_WIN_PAIR`、`VSA32_WINDOWS`、`OUT`、`CFLAGS_EXTRA`、`LLC_EXTRA`、`UNROLL_FLAGS`、`LTO=1`、`VSA32_TARGET_MEM`、`VSA32_PREFETCH_POLICY`。

### 5.5 子项目自身的 Makefile / 构建

- **C 仿真器** `emu/vsa32/Makefile`：
  ```bash
  make -C emu/vsa32              # 默认 NVBOARD=1，需要 SDL/NVBoard
  make -C emu/vsa32 NVBOARD=0    # 无 NVBoard/SDL
  make -C emu/vsa32 -B           # 强制度全量重编（改 cpu.h 后必须）
  make -C emu/vsa32 clean
  ```
  产出 `emu/vsa32/vsa32`、`build/vsa32.a`、`build/vsa32.so`。
- **NVBoard**：已预编译 `nvboard/build/nvboard.a`（头文件 `nvboard/usr/include`、`nvboard/include`）；通常不需要重编，重编参考 `nvboard/scripts/nvboard.mk`/NVBoard 原始工程。
- **FCEUX-AM**：VSA32 构建不走 `fceux-am/Makefile`，统一走 `abstract-machine/os/run_fceux_am.sh` / `run_fceux_rtos.sh`（会按需编译 FCEUX 对象缓存）；FCEUX 内部对象缓存分别在 `build/fceux_rtos/fceux_s_win`、`build/fceux_rtos/fceux_s` 等目录。
- **LLVM**：源码在 `~/llvm-18-src`（工作区 `llvm/` 为链接），构建目录 `/home/sdark/llvm-build-vsa32`；重建 `llc` 用 `make vsa32-llc` 或 `ninja -C /home/sdark/llvm-build-vsa32 llc`。
- **AM runtime**：无 Makefile，用 `build_libc.sh` / `build_softfloat.sh`。
- **cpu-tests**：上游测试 Makefile + `run_cpu_tests.sh`；直接用顶层 `make vsa32-cpu-tests` 最省事。
- **timing**：`timing/check_c_py_128.sh`，或 `make vsa32-timing`。

## 6. 常见工作流

### 6.1 首次验证

```bash
source ~/vsa32/env.sh
cd ~/vsa32
make vsa32-check
make vsa32-test BOTH=0
make vsa32-cpu-tests
make vsa32-bench BENCH=all
```

### 6.2 改 ISA（如新增指令）

1. 改 `tools/vsa.py`（汇编/解码/参考仿真）与 `emu/vsa32/src/core/exec.c`（解码/执行/timing），测试 `make vsa32-test BOTH=0` 并手动核对 C/Python。
2. 改 LLVM 后端（TableGen/MC/AsmPrinter/SWP pass）→ `make vsa32-llc`。
3. 若新指令用于运行库：`make vsa32-libc`；若用于 FCEUX/RT-Thread：清缓存重编（`FCEUX_REBUILD=1`）。
4. 重编对应基准/kernel/cpu-tests。**改包布局/编码时必须全量重编**：128 位包没有版本位，旧二进制按新布局解码不会必然报错而可能静默跑错（`make vsa32-libc`、`FCEUX_REBUILD=1`、清 `build/`）；只有「新增指令但不动布局与既有编码」才可能保留兼容解码路径。见 `docs/VSA32-3B1-改造说明.md`。
5. 同步工作区文档/源码（`abstract-machine/os/sync_os.sh` 或手动复制），记录到 `docs/VSA32-ISA.md` 与 `使用手册.md`。

### 6.3 改编译器优化（SWP/预取/窗口）

- 只改 LLVM：`make vsa32-llc`，重跑 `make vsa32-bench BENCH=all`、`make vsa32-timing`。
- 切换机制 A/B：`VSA32_WIN_PAIR=0`（nowin）、`VSA32_TARGET_MEM=fast|off`、`VSA32_PREFETCH_POLICY=fast|off`、`VSA32_DISABLE_IFCOV=1`、`LLC_EXTRA="-vsa32-disable-swp"`。
- 改 CPU 结构体/仿真器头文件：`make -C emu/vsa32 -B`。
- 改运行库默认：`make vsa32-libc`；改 FCEUX 缓存：`FCEUX_REBUILD=1`。

### 6.4 改仿真器/平台

- 改 `emu/vsa32/src/`：`make -C emu/vsa32`（头文件改动加 `-B`）。
- 改 `abstract-machine/am/`/crt0：重跑对应 C/bench/FCEUX 构建。
- 改 `nvboard/`：重编 `nvboard/build/nvboard.a`，再重链 `vsa32`。

## 7. 故障排查

| 现象 | 处理 |
|---|---|
| `make vsa32-c` 报找不到文件 | 检查 `FILE=`；相对路径先当前目录再 `tools/` |
| 改 `cpu.h` 后 cycles 异常/非常慢/崩溃 | `make -C emu/vsa32 -B` 全量重编仿真器 |
| FCEUX 改动没生效 | `FCEUX_REBUILD=1` 重编 FCEUX 对象缓存；确认用的哪个缓存（`fceux_s_win` / `fceux_s`） |
| 窗口版结果不对/很慢 | 先确认 `VSA32_WINDOWS=16`（FCEUX 11 层调用）或 `VSA32_WIN_PAIR=0` 对照；看 `VSA32_WIN_STATS=1` |
| FCEUX GUI 起不来/无显示 | 确认有 DISPLAY/Wayland、SDL2 库、NVBoard 已编；无图形环境用 `make vsa32-fceux-char` 或 `FCEUX_NVBOARD=0` |
| RT-Thread 里 `mario` 命令不存在 | 确认构建的是 FCEUX 合并镜像；从 `build/fceux_rtos/emu.log` 看 boot 命令流 |
| 基准/测试结果与预期不同 | 检查是否被环境变量串档：`VSA32_WIDTH`、`VSA32_WIN_PAIR`、`VSA32_PREFETCH_POLICY`、`BOTH`、`UNROLL_FLAGS`；运行库与编译档必须一致 |
| `make vsa32-clean` 后全要重编 | 正常；重跑 `make vsa32-libc` 和需要 FCEUX 时 `FCEUX_REBUILD=1` |
| `llc` 旧行为 | 确认 `VSA32_LLC` 指向新构建 `/home/sdark/llvm-build-vsa32/bin/llc`；`make vsa32-llc` |
| 换 ISA（如 3B+1）后结果诡异 / 莫名非法指令 | 没有版本位，旧 `.bin`/`.s` 缓存不会必然报错：`make vsa32-libc` + `FCEUX_REBUILD=1` + 清 `build/` 全量重编 |

## 8. 命令速查

```bash
cd ~/vsa32 && source env.sh
make vsa32-check
make vsa32-test BOTH=0
make vsa32-cpu-tests
make vsa32-bench BENCH=all
make vsa32-timing
make vsa32-c FILE=foo.c BOTH=1
make vsa32-kernel NAME=hello
make vsa32-kernel NAME=snake NVBOARD=1
make vsa32-fceux-am
VSA32_LITE=1 VSA32_WINDOWS=16 make vsa32-fceux-char
VSA32_LITE=1 RT_BOOT_AUTO_FCEUX=1 make vsa32-fceux
make vsa32-llc
make vsa32-libc
make vsa32-clean
```

## 贡献与署名

- 项目设想、需求提出：sdark
- 当前工程实现、代码、调试、测试与文档编写：DeepSeek 与 GPT-6.3 Astra（AI 协作完成）
- sdark 明确不将 AI 的劳动成果据为己有。
