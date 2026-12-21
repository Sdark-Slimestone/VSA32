# ysyxSoC 接入与 VSA32 核心交接文档

本文档记录按“一生一芯”2407 讲义（B1 总线、B2 SoC 计算机系统）完成 ysyxSoC 壳移植后的现状、接口契约和下一步。

## 1. 已完成：ysyxSoC 外壳已放进 VSA32 工程

目录：`~/vsa32/rtl/ysyxSoC/`

```text
rtl/ysyxSoC/
├── ysyxSoCFull.v        # ysyxSoC 顶层（来自 ysyx-workbench/ysyxSoC/build）
├── perip/               # UART16550/SPI/GPIO/PS2/VGA/PSRAM/SDRAM/flash 等
├── core/
│   └── vsa32_core.v     # 占位核心（AXI 输出全 0；写自己的核心后替换它）
├── nvboard/
│   ├── Makefile         # Verilator + NVBoard 构建
│   ├── constr/top.nxdc  # NVBoard 引脚约束
│   └── csrc/main.cpp    # 仿真 main + flash_read/mrom_read DPI stub
└── README.md
```

改动范围：
- `ysyxSoCFull.v` 只把 CPU 黑盒模块名 `ysyx_00000000` 替换成 **`vsa32_core`**，SoC 互连/外设未改。
- `perip/` 原样复制（含 `uart16550/rtl`、`spi/rtl` 头文件目录）。
- NVBoard/Verilator 壳来自 `cpu_project/cpu-core/R1322IAe-15/soc/nvboard` 的通用部分，路径改为 `~/vsa32`。
- `core/vsa32_core.v` 是按接口规范生成的 idle stub；**不会取指**，仅用于先验证 SoC 壳能编译。
- Verilator 构建已验证通过，生成 `rtl/ysyxSoC/nvboard/build/ysyxSoCFull`。

## 2. 2407 讲义的硬性要求（必须遵守）

### 2.1 CPU 顶层接口

CPU 顶层模块名默认 `vsa32_core`，端口名/方向/位宽必须和 `ysyxSoC/spec/cpu-interface.md` 一致：

- `clock`、`reset`（高有效）、`io_interrupt`
- AXI4 Master（32 位地址/数据、4 位 ID、8 位 len、3 位 size、2 位 burst）：
  - AW：`awready/awvalid/awid/awaddr/awlen/awsize/awburst`
  - W：`wready/wvalid/wdata/wstrb/wlast`
  - B：`bready/bvalid/bid/bresp`
  - AR：`arready/arvalid/arid/araddr/arlen/arsize/arburst`
  - R：`rready/rvalid/rid/rdata/rresp/rlast`
- AXI4 Slave：不用时输出绑 0，输入可悬空（`ysyxSoCFull.v` 当前已把 slave 侧绑 0）。
- 不用的顶层输出必须赋常数 0；不用的顶层输入悬空即可。

### 2.2 必须是完整 AXI4

- 不能只做 AXI4-Lite：UART16550 寄存器间隔只有 1 字节，必须靠 `ARSIZE/AWSIZE` 和窄传输只访问目标字节，不能一次读 4 字节误碰相邻寄存器。
- 支持突发（`len`）、窄传输（`size`）、`WSTRB`、`WLAST`、`RLAST`、`BRESP/RRESP`；
- AXI4 突发不能跨 4KB 边界，必须拆分；
- 非对齐 load/store 要拆成合法的对齐 AXI 事务。

### 2.3 核心必须自带 CLINT

- ysyxSoC **不包含 CLINT**；讲义明确要求 CLINT 作为核心侧模块接入流片工程。
- 参考：`cpu_project/cpu-core/R1322IAe-15/soc/rtl_flash/AXI4LiteCLINT.sv`。
- `ysyxSoCFull.v` 里 `io_interrupt` 目前接常量 0；定时器中断/CLINT 必须由核心内部提供，或核心自己把 CLINT 中断接进内核。

### 2.4 核心不能包含 SRAM/UART

- 讲义要求：把之前练习用的 AXI4-Lite SRAM 和 UART 去掉，改用 ysyxSoC 的存储器和 UART。
- 核心只通过 AXI4 Master 访问 SoC 地址空间。

## 3. 构建与运行

```bash
# 仅构建 Verilator（当前 stub 也能编过）
make -C ~/vsa32/rtl/ysyxSoC/nvboard -j2

# 产物
~/vsa32/rtl/ysyxSoC/nvboard/build/ysyxSoCFull

# 运行：默认把镜像装入 MROM（4KB）；YSYX_BOOT_FLASH=1 时装入 flash
~/vsa32/rtl/ysyxSoC/nvboard/build/ysyxSoCFull <image.bin>
YSYX_BOOT_FLASH=1 ~/vsa32/rtl/ysyxSoC/nvboard/build/ysyxSoCFull <flash.bin>
```

Makefile 已包含 2407 讲义要求：
- `perip/**/*.v` 全部加入；
- include：`perip/uart16550/rtl`、`perip/spi/rtl`；
- `--timescale "1ns/1ns" --no-timing`；
- 顶层 `ysyxSoCFull`；
- `csrc/main.cpp` 里已有 `mrom_read`/`flash_read` DPI-C stub 和 NVBoard 绑定。

### 写自己的核心

1. 用你的核心替换 `rtl/ysyxSoC/core/vsa32_core.v`（或添加更多 `.v/.sv`，模块名保持 `vsa32_core`，端口严格照上面）；
2. 如果模块名不叫 `vsa32_core`，改 `ysyxSoCFull.v` 中唯一一处 `vsa32_core cpu` 实例名即可；
3. 重新 `make -C ~/vsa32/rtl/ysyxSoC/nvboard -j2`。

## 4. 实际 SoC 地址/容量（以当前本地 ysyxSoC 为准）

来自 `ysyx-workbench/ysyxSoC/src/SoC.scala` 与生成的 `ysyxSoCFull.v`（2407 讲义表格列得更宽，实际以本工程代码为准；讲义也说明可能变化）：

| 设备 | 地址 | 当前本地配置 |
|---|---|---|
| CLINT（核心内置） | `0x0200_0000` | 不在 ysyxSoC 内，由核心提供；mtime `+0xBFF8` |
| SRAM | `0x0f00_0000` | 8KB (`0x2000`) |
| UART16550 | `0x1000_0000` | 4KB |
| SPI master | `0x1000_1000` | 4KB；XIP flash `0x3000_0000` 256MB |
| GPIO | `0x1000_2000` | 16B |
| PS2 键盘 | `0x1001_1000` | 8B |
| MROM | `0x2000_0000` | 4KB |
| VGA | `0x2100_0000` | 2MB (`0x200000`) |
| PSRAM | `0x8000_0000` | **4MB** (`0x400000`) |
| SDRAM | `0xa000_0000` | **32MB** (`0x2000000`) |

注意容量：FCEUX 迁移镜像约 3.2~3.5MB，放 4MB PSRAM 很紧；需要 SDRAM 或 flash XIP，或改 SoC 配置后重新生成 `ysyxSoCFull.v`。

## 5. VSA32 RTL 实现要点（给写核心的人）

- **取指宽度**：VSA32-128 包 16 字节，VSA32-256 包 32 字节；ysyxSoC CPU 侧 AXI 数据 32 位：
  - 128 位包 = 4 个 32-bit beat（或 ARLEN=3 突发）；
  - 256 位包 = 8 个 32-bit beat；
  - 需要 fetch buffer、跨包边界、4KB 拆分；分支/PC 按 16/32 字节对齐。
- **数据访问**：1/2/4 字节、非对齐拆分、`WSTRB`。
- **核心内部 ISA 机制**：B/P/X 车道、寄存器窗口（`WIN/WAIT`、`winpair`）、谓词、`ROT/SETROT`、SREG、APB/AAU 预取、trap/CSR；SoC 不感知这些。
- **性能**：32 位 AXI 取 128/256 位包且无缓存会很慢，至少需要取指 buffer/burst，后续需 ICache/DCache。
- **定时器**：ysyxSoC 无 RTIME；硬件上可用核心内 CLINT mtime（按主频换算）实现真实时间；现有 VSA32 软件平台的 `RTIME 0x10100020` 在 SoC 上不存在。

## 6. 软件平台适配现状（下一步）

目前只完成了 **ysyxSoC 硬件壳 + stub 核心**；VSA32 软件平台尚未切换，现有 `am-kernels`/FCEUX 仍按仿真器内存映射构建：

| 项 | 当前 VSA32 仿真器平台 | ysyxSoC 平台 |
|---|---|---|
| 主存 | `0x80000000` 128MB | PSRAM 4MB / SDRAM 32MB / flash XIP |
| 启动 | 直接加载到 `0x80000000` | MROM `0x20000000` 或 flash `0x30000000` 启动 |
| 显示 | GPU `0x30000000` | VGA `0x21000000`（APB/VGA 驱动） |
| 键盘 | INPUT `0x10100000` | PS2 `0x10011000` |
| 实时时钟 | RTIME `0x10100020` | 无，只能 CLINT mtime |
| 链接 | 16/32B 包对齐但按 `0x80000000` | 需要 ysyxSoC 链接脚本 + 启动 stub |

要跑现有 VSA32 程序，必须再加一层 `vsa32-ysyxsoc` 软件平台：
1. 链接脚本/启动 stub：MROM 启动 → 跳到 PSRAM/SDRAM/flash 中的主程序；包地址 16/32B 对齐；
2. AM IOE 驱动：UART16550、CLINT、PS2、VGA（可参考 `ysyx-workbench/abstract-machine/am/src/riscv/ysyxsoc/`）；
3. 去掉/改写 RTIME，按真实/模拟时间节奏；
4. harness 加载器：目前 `nvboard/csrc/main.cpp` 只加载 MROM(4KB) 或 flash(1MB)；简单 hello 可用，大程序需要扩充 flash/PSRAM/SDRAM 加载方式（注意 Verilog PSRAM/SDRAM 模型）；
5. 先跑 hello、timer-test、snake，再考虑 FCEUX。

## 7. 下一步交接清单

- [x] 复制 `ysyxSoCFull.v`（已替换 CPU 模块名 `vsa32_core`）
- [x] 复制 `perip/`、NVBoard/Verilator 壳、C++ DPI stubs
- [x] 生成接口正确的 idle stub 核心并验证 Verilator 编译通过
- [ ] 写 VSA32 核心 RTL（顶层 `vsa32_core`，AXI4 Master + CLINT + 取指/数据）
- [ ] 做 `vsa32-ysyxsoc` AM 平台（链接/启动/外设/定时）
- [ ] 扩充仿真加载器支持 PSRAM/SDRAM/flash 大镜像
- [ ] 先过 hello/RT-Thread/snake，最后评估 FCEUX

## 贡献与署名

- 项目设想、需求提出：sdark
- 当前工程实现、代码、调试、测试与文档编写：DeepSeek 与 GPT-6.3 Astra（AI 协作完成）
- sdark 明确不将 AI 的劳动成果据为己有。
