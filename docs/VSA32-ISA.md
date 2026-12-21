# VSA32 指令集手册（v0.16，含 SETROT）

本文档描述当前 `~/vsa32` 工程中实现的 VSA32 指令集、编码、寄存器、异常与平台约定。
参考实现：`tools/vsa.py`（汇编器/参考仿真器）、`emu/vsa32`（C 仿真器）、LLVM `VSA32` 后端（`llc`）。

## 1. 概述

- 32 位通用寄存器、32 位地址空间、32 位定长指令字。
- 指令以 **bundle（包）** 为单位执行，支持 **128 位**和 **256 位**两种包宽。
  - 128 位：16 字节/包，2 个 B 车道 + 1 个 P 车道 + 1 个 X 车道。
  - 256 位：32 字节/包，4 个 B 车道 + 2 个 P 车道 + 2 个 X 车道。
- 字节序：小端。PC 以包对齐（128 位 16 字节，256 位 32 字节）；`JAL`/分支目标按 `vsa_pc_mask` 对齐。
- 包内所有车道按 **先把结果写到 next 状态、包末统一提交** 的语义执行；同步异常取消整包；中断在包边界采样。
- 版本号：v0.16 在 v0.15 基础上新增 X 车道 `SETROT`（tag 13）；`SRWR/SRRD` 访问旋转 SREG 的旧路径继续保留以兼容运行库/虚拟窗口 handler/旧二进制。

## 2. 包格式

### 2.1 128 位包（16 字节）

| 位域 | 内容 |
|---|---|
| [35:0] | B0：低 32 位 B 指令，[35:32] guard |
| [71:36] | B1：低 32 位 B 指令，[71:68] guard |
| [99:72] | P0：28 位 P 车道 |
| [119:100] | X0：20 位 X 车道 |
| [127:120] | L 字段（8 位，必须为 0） |

### 2.2 256 位包（32 字节）

| 位域 | 内容 |
|---|---|
| B0..B3 | 各 36 位：低 32 位指令 + 4 guard 位 |
| P0..P1 | 从 bit 144、172 开始，各 28 位 |
| X0..X1 | 从 bit 200、220 开始，各 20 位 |
| L[255:240] | 16 位，必须为 0 |

### 2.3 规则与限制

- B 车道固定分工（v0.17）：**B0 全功能**（ALU、load/store、MUL/DIV、branch/JAL/JALR、0x73 SYSTEM/CSR）；**B1（以及 256 位的 B2/B3）只允许 ALU、load/store、guard**，禁止 MUL/DIV、控制转移和 0x73 SYSTEM/CSR。违反槽位角色触发 ILLEGAL trap 3，EINFO=0xC0+lane（lane 1..3）。
- B 车道资源：每个包最多 1 条控制转移，最多 2 条访存，最多 1 条乘法/除法类指令；这些资源限制与槽位角色限制同时生效。
- X 车道：每个包最多 1 条控制类 X 指令（含 `WIN/WAIT/SYS/ERET/SRRD/SRWR/ROT/SETROT/BAP/EAP`）；APB 类（`MOVA/PFSTRM/PFEND`）最多 2 条。
- `WIN` 默认独占包；win-pair 模式下只允许精确的 `jal r15,target | win 1` 和 `jalr r0,r31,0 | win -1` 两种组合（均无 guard、其余槽为空）。`BAP/EAP` 必须独占包。
- `B` 车道 `0x73` SYSTEM/CSR 指令必须独占包（任何 guard 下的非空槽都算占位）。
- guard 取 0 表示无条件执行；否则为 `p1..p7`（bit3 可置 1 表示取反）。guard 为假的 B 车道相当于空槽；分支 guard 为假按 not-taken 处理。
- L 字段非 0、非法编码、资源超限均由仿真器按异常处理（旧式 trap 或 RISC-V 风格 trap，取决于入口配置）。

## 3. 寄存器与特殊状态

### 3.1 通用寄存器与窗口

逻辑寄存器 32 个：`r0..r31`，别名如下：

| 逻辑名 | 物理位置 |
|---|---|
| `g0` / `r0` | 恒 0 |
| `g1..g7` / `r1..r7` | 全局寄存器（调用者保存） |
| `o0..o7` / `r8..r15` | 当前窗口输出：`shared[cw+1][0..7]` |
| `l0..l7` / `r16..r23` | 当前窗口局部：`locals[cw][旋转槽]` |
| `i0..i7` / `r24..r31` | 当前窗口输入：`shared[cw][0..7]` |

- 硬件窗口总数默认 8：用户窗口 `0..6`，窗口 `7` 保留给异常处理程序；`cw` 为当前窗口号。
- 仿真器扩展：`--windows N` / `VSA32_WINDOWS=N`（8..16，默认 8），用户窗口为 `0..N-2`，`N-1` 为陷阱窗。`--lite` 只快路径执行 B/P，其余 X/异常自动回退旧解释器。
- 虚拟窗口（`sreg[7]=vwin_depth != 0` 时）：`WIN +/-1` 不直接改 `cw`，产生 cause 6 虚拟窗口 trap；运行时 handler 在窗口 7 把当前窗口的 locals/谓词/o/i/旋转配置保存到 `0x87F00000` 向下 160B 帧栈，支持 1024 层。
- `WIN 0` 无效果。窗口上溢/下溢在硬件模式下分别产生 cause 1 / cause 2。

### 3.2 谓词寄存器

- 谓词 `p0..p7`：`p0` 恒 1；每个硬件窗口有独立的 8 位 `pbank[cw]`（v0.18 缩减）。
- 谓词旋转通过 `sreg[11..13]`（base/size/cur）映射 `p1..p7` 到 32 位谓词 bank 的位下标：
  `bit = base + ((p - 1 + cur) mod size)`。
- 合法旋转配置（v0.18）：数值/谓词都只支持 `base=0, size=8, cur<8`；每窗 8 个 local 槽、8-bit 谓词 bank。`SETROT` 仍可写 16/32 等旧编码，但硬件按无效配置处理（旋转关闭、恒等映射、ROT 不推进，不 trap）。

### 3.3 特殊寄存器（SREG，8 位编号）

通过 `SRRD rd, sreg` / `SRWR sreg, rs1` 读写；`SETROT` 一次写入 8..13。

| 编号 | 名称 | 语义 |
|---|---|---|
| 0 | WINBASE | 当前窗口号 `cw`（写会改变寄存器映射） |
| 1 | TRAPVEC | 旧式 trap 入口地址（0 时 `SYS` 停机） |
| 2 | EPC | 旧式 trap 保存的 PC |
| 3 | ECAUSE | 旧式 trap 原因 |
| 4 | EINFO | 旧式 trap 附加信息 |
| 5 | CYCLE | 周期低 32 位（只读） |
| 6 | TRAPCW | trap 时保存/恢复的窗口号 |
| 7 | VWIN_DEPTH | 虚拟窗口深度 |
| 8..10 | ROT_NUM_BASE/SIZE/CUR | 数值寄存器旋转配置 |
| 11..13 | ROT_PRED_BASE/SIZE/CUR | 谓词旋转配置 |
| 14 | VWIN_SP | 虚拟窗口帧栈指针 |
| 15..63 | 保留 | 读 0，写忽略 |
| 64+4*a+0..3 | APB 区 a 的 BASE/STRIDE/COUNT/CTRL | 默认 a=0..7（8 区）；预取流配置 |
| 192..199 | AAU_STATUS[a] | 默认 a=0..7；只读，bit0 active / bit1 done / bit2 err |
| 224..255 | 保留 | 读 0，写忽略 |

### 3.4 CSR（RISC-V 风格，0x73 系统指令访问）

实现包括：`mstatus(0x300)`（掩码 0x1888）、`misa(0x301)=0x40001100`、`mie(0x304)`、`mtvec(0x305)`（直接模式，低 2 位清零，0 表示停机）、`mscratch(0x340)`、`mepc(0x341)`、`mcause(0x342)`、`mtval(0x343)`、`mip(0x344)`（仅 MTIP）、`mcycle/mcycleh(0xb00/0xb80)`、`minstret/minstreth(0xb02/0xb82)`、`mvendorid/marchid/mimpid/mhartid(0xf11..0xf14)=0` 及 `cycle/time/instret` 别名。S 模式/PMP 槽仅存储。
- 非法 CSR 访问触发非法指令异常（mcause=2，mtval=指令字）。
- 异常入口：`mepc=pc, mcause, mtval`；`mstatus.MPIE←MIE, MIE←0, MPP←M`；跳 `mtvec`；`mret` 恢复 MIE/MPIE/MPP 并从 `mepc` 返回。
- 旧式 trap：走 `TRAPVEC`，使用 `EPC/ECAUSE/EINFO/TRAPCW`；handler 通过 `EPC += 16`（winpair 模式下为 +16）跳过触发包，`ERET` 恢复 `cw`。

## 4. 指令编码

### 4.1 B 车道（32 位）

**槽位角色（v0.17）**：B0 为全功能槽；B1（256 位的 B2/B3）为轻量槽，只允许 ALU（含移位/逻辑/立即数，不含 M 组乘除）、load/store 和 guard；控制转移（BRANCH/JAL/JALR）与 MUL/DIV 只能出现在 B0。`0x73` SYSTEM/CSR 仍须独占整个包，且只能放在 B0。非法槽位角色触发 trap cause 3，EINFO = 0xC0 + lane。
- B0：ALU-R/I、LOAD/STORE、BRANCH/JAL/JALR、MUL/DIV、SYSTEM(独占)
- B1..：ALU-R/I（不含 M 组）、LOAD/STORE、guard

B 指令采用与 RV32I/M 相同的字段位置：`opcode[6:0] | rd[11:7] | funct3[14:12] | rs1[19:15] | rs2[24:20] | funct7[31:25]`（立即数按各格式）。VSA32 使用自定义主 opcode：

| opcode | 指令类 | 说明 |
|---|---|---|
| 0x01 | ALU-R | `funct7=0x00`：ADD/SLL/SLT/SLTU/XOR/SRL/OR/AND；`funct7=0x20`：SUB/SRA；`funct7=0x01`：MUL/MULH/MULHSU/MULHU/DIV/DIVU/REM/REMU |
| 0x02 | ALU-I | ADDI/SLLI/SLTI/SLTIU/XORI/SRLI/SRAI/ORI/ANDI（12 位立即数） |
| 0x03 | LOAD | LB/LH/LW/LBU/LHU（`rd = mem[rs1+imm]`） |
| 0x04 | STORE | SB/SH/SW（`mem[rs1+imm] = rs2`） |
| 0x05 | BRANCH | BEQ/BNE/BLT/BGE/BLTU/BGEU（13 位分支偏移） |
| 0x06 | JAL | `rd = pc + pc_inc`，跳转 |
| 0x07 | JALR | `rd = pc + pc_inc`，`pc = (rs1 + imm) & mask` |
| 0x08 | LUI | 高 20 位立即数装载 |
| 0x09 | AUIPC | `rd = pc + 高 20 位立即数` |
| 0x73 | SYSTEM | CSRRS/CSRRC/CSRRW/CSRRWI/CSRRSI/CSRRCI（funct3 1/2/3/5/6/7）；ECALL=0x00000073、EBREAK=0x00100073、MRET=0x30200073（funct3=0） |

- 访存支持非对齐标量访问；不支持的 funct3/funct7 编码判非法。
- 带 guard 的写回类指令是编译器 if-conversion 生成的 guarded 变体：guard 为假则不写 rd、不访存、不产生分支跳转。

### 4.2 P 车道（28 位）

P 车道：`tag[27:24]` + `f[23:0]`。

| tag | 指令 | f 字段 |
|---|---|---|
| 1 | pcmp.r | 保留低 8 位为 0；`cond[23:21]`、`pd[20:18]`、`rs1[17:13]`、`rs2[12:8]` |
| 2 | pcmp.i | 低 1 位为 0；`cond[23:21]`、`pd[20:18]`、`rs1[17:13]`、`imm[12:1]`（12 位有符号） |
| 3 | pop | 低 12 位为 0；`popop[23:21]`、`pd[20:18]`、`ps1[17:15]`、`ps2[14:12]` |
| 4 | psel | 低 5 位为 0；`pd[23:21]`、`inv[20]`、`rs1[19:15]`、`rs2[14:10]`、`rd[9:5]` |

- 条件码 `cond`：0=EQ，1=NE，4=LT，5=GE，6=LTU，7=GEU（2/3 保留）。
- `popop`：0=AND，1=OR，2=XOR，3=NOT(ps1)，4=MOV(ps1)，5=ps1&!ps2，6=ps1|!ps2，7 非法。
- `psel`：`p = pred_read(pd) ^ inv`；`rd = p ? rs1 : rs2`。`PSEL_N` 即 `inv=1`。
- 伪指令/助记符：`andp/orp/xorp/andnp/ornp/notp/movp` 映射到对应 `pop` 编码。

### 4.3 X 车道（20 位）

X 车道：`tag[19:16]` + `f[15:0]`。

| tag | 指令 | f 编码与语义 |
|---|---|---|
| 1 | WIN | `f[3:0]=0`，`imm[11:0] = sext(f[15:4])`；`cw += imm` |
| 2 | WAIT | `f[15:4]=0`，`mask=f[3:0]`；功能模型中为顺序屏障 no-op |
| 3 | SYS | `f[15:12]=0`，`code=f[11:0]`；旧式退出/调用（`TRAPVEC=0` 时停机，exit=code） |
| 4 | ERET | `f=0`；从 `TRAPVEC` 旧式陷阱返回，恢复 `cw` |
| 5 | SRRD | `f[2:0]=0`，`rd=f[15:11]`，`sreg=f[10:3]`；读 SREG |
| 6 | SRWR | `f[2:0]=0`，`rs1=f[15:11]`，`sreg=f[10:3]`；写 SREG |
| 7 | MOVA | `f[4:0]=0`，`rd=f[15:11]`，`area=f[10:6]`，`sx=f[5]`；从 APB 队列取数 |
| 8 | PFSTRM | `f[15:5]=0`，`area=f[4:0]`；启动固定预取流 |
| 9 | PFEND | `f[15:5]=0`，`area=f[4:0]`；停止固定预取流 |
| 10 | ROT | `f[3:0]=flags`，`f[15:4]=0`；flags 位含义：bit0=数值(not taken)，bit1=数值(taken)，bit2=谓词(not taken)，bit3=谓词(taken) |
| 11 | BAP | `f[10:0]=0`，`rs1=f[15:11]`；从 `rs1` 启动 AAU 微程序（必须独占包） |
| 12 | EAP | `f=0`；停止 AAU |
| 13 | **SETROT** | 见下节；一次写入 6 个旋转配置 SREG |

#### SETROT（v0.16 新增，tag 13）

`SETROT` 仍占 20 位 X 槽，`f[15:0]` 全部用于配置：

| 位域 | 含义 |
|---|---|
| `f[0]` | 数值 base：0→0，1→8 |
| `f[2:1]` | 数值 size 编码：0=0（关闭旋转），1=8，2=16，3=非法 |
| `f[6:3]` | 数值 cur（4 位，0..15） |
| `f[8:7]` | 谓词 base 编码：0..3 → 0/8/16/24 |
| `f[10:9]` | 谓词 size 编码：0=0（关闭旋转），1=8，2=16，3=32 |
| `f[15:11]` | 谓词 cur（5 位，0..31） |

- 语义（包提交时原子写入）：`sreg[8]=num_base, sreg[9]=num_size, sreg[10]=num_cur, sreg[11]=pred_base, sreg[12]=pred_size, sreg[13]=pred_cur`。
- 合法性：当 size=0 时 cur 必须为 0；当 size>0 时 `base+size` 不得超过 16（数值）/32（谓词）且 `cur < size`；否则按非法 X 指令 trap。
- 汇编语法：`setrot <nbase>, <nsize>, <ncur>, <pbase>, <psize>, <pcur>`，例如：
  ```text
  setrot 0, 8, 0, 0, 8, 0
  setrot 0, 0, 0, 0, 0, 0    # 全部关闭（复位）
  ```
- `SRWR` 写 SREG 8..13 的旧方式仍合法，供旧二进制、虚拟窗口 handler 和手写测试使用；新编译器 SWP 配置用 `SETROT`。
- 注意：`SETROT` 不是“转一格”，它只改旋转配置；推进仍需在同包或循环中执行 `ROT`。

#### ROT 语义

- 若 `rot_num_valid`（base/size/cur 合法）且 flag 对当前分支结果有效，则 `sreg[10] = (sreg[10] + 1) mod sreg[9]`。
- 若 `rot_pred_valid` 合法且对应 flag 有效，则 `sreg[13] = (sreg[13] + 1) mod sreg[12]`。
- 非法配置时不 trap，对应旋转关闭（恒等映射）且 CUR 不推进。

### 4.4 汇编语法与伪指令

- 显式包：同行用 `|` 分隔，可带车道前缀 `B0:`/`B1:`/`P0:`/`X0:`；也可以用 `{ ... }` 跨行写一个包。
- guard：B 指令后加 `? p1` 或 `? !p1`。
- `--pack` 模式：一行一条标量指令，由汇编器贪心装箱；C/benchmark 流程由 `llc` 直接输出显式包，不经过 `--pack`。
- 常见伪指令/别名：`li/la/call/ret/j/fence/jalwp/retwp`；`pseudo li/la` 可能展开为多条；`sign-ext`/数据段指令 `.section/.data/.rodata/.bss/.byte/.short/.word/.long/.quad/.zero/.space/.ascii/.asciz/.string/.p2align`。
- 长分支/长调用超出范围时，汇编器/后端会改用反向条件分支 + 跳转或 `auipc_hi/addi_lo` 松弛；winpair 的直接调用使用 `$win` 入口标记。

## 5. 执行模型

- 每个 bundle 先读取旧状态 `old`，在 `next` 上按 **B 车道（B0..B3）→ P 车道（P0..P1）→ X 车道（X0..X1）** 顺序执行；同包内读操作一律读 `old`，写操作写 `next`，包末原子提交。
- 控制流：顺序 `nextpc = pc + pc_inc`（128 位 16，256 位 32）；分支/JAL/JALR 目标按 `vsa_pc_mask` 对齐。
- 同步异常在包末精确提交：任一车道出错则整包取消（普通内存写延迟到包末提交，故不会被取消的包写出；MMIO 写也延迟）。中断在 bundle 边界采样，优先于该包的同步异常。
- 旧式 trap（`TRAPVEC`）用于 `SYS` 退出、虚拟窗口 handler、APB 错误/数据缺失等；RISC-V 风格异常（`mtvec`）用于 `0x73` CSR/ECALL/EBREAK/MRET、非法指令等；两者共享部分 cause 编码。
- 主要旧式 trap：cause 1=窗口上溢，2=窗口下溢，3=非法编码/结构（EINFO 见测试），4=预取数据缺失（EINFO=area），5=预取/AAU 错误（area），6=虚拟窗口推进（EINFO=±1）。
- 内存访问：
  - RAM：`0x80000000..0x87FFFFFF`（128 MiB），支持非对齐标量访问。
  - CLINT：`0x02000000..0x0200C000`；`mtimecmp=0x02004000`，`mtime=0x0200BFF8`。
  - UART16550：`0x10000000..0x10000020`（THR/RBR/LSR 等）。
  - INPUT：`0x10100000` status、`+1` scancode pop、`+2` keydown latch。
  - RTIME：`0x10100020..0x10100030`，host 单调时钟微秒（+0 锁存，64 位小端）。
  - GPU：帧缓冲 `0x30000000..0x3012C000`（640×480 RGB32），控制窗口 `0x30200000..0x30200040`（x/y/pixels/w/h/sync/trigger；见 `abstract-machine/am/src/runtime.c`）。
  - MMIO 之外访问不产生异常：load 返回 0，store 丢弃。
- 预取（APB/AAU）：8 个区，每区 8×32-bit FIFO；`aau_base/stride/count/ctrl` 位于 SREG 64..191；`CTRL[1:0]` 宽度 0=1B/1=2B/2=4B/3=保留；`MOVA` 取队列数据，空队列等待，源已结束则 cause 4；`PFSTRM/PFEND` 固定流，`BAP/EAP` 可编程微程序（最多 32 条 8 字节指令，操作码 0..9，预算 4096 步）。预取引擎与主流水独立，共享端口时主核优先。

## 6. ABI 与编译约定

- **窗口 ABI**（`-vsa32-winpair` 默认，仅 128 位）：函数入口执行 `WIN +1`，出口执行 `WIN -1`；调用者参数放 `o0..o5`（r8..r13），被调方在 `i0..i5`（r24..r29）读参数；返回值在 `r8`（被调方 `i0`）；`r30 (i6)` 帧指针、`r14 (o6)` 栈指针；`g1..g7` 被调方保存；局部/谓词按窗口私有；超过 6 个固定参数走栈；16 字节栈对齐；i64/f64 占两个 4 字节片段；变参走栈。
- **无窗口 ABI**（`-vsa32-nowin`，用于 RT-Thread/旧 OS 构建）：不执行 `WIN`，无窗口深度限制；参数/返回寄存器同上；函数按需保存寄存器；与窗口 ABI 不能混链。
- **win-pair**：128 位窗口模式下直接调用/返回可合并为 `jal r15,target | win 1` / `jalr r0,r31,0 | win -1`；配套启动代码 `crt0_128_winpair.s`（或 AM 版 `crt0_128_winpair_am.s`）提供 `__vsa_winpair_handler`；间接调用不配对，仍用普通 `WIN +1/-1`。
- **旋转/SWP**：编译器 SWP 用 ROT + 旋转局部寄存器做软件流水；当前 128 位下默认 `VSA32_WIN_PAIR=1`、`VSA32_TARGET_MEM=off`（自动预取默认关闭）、自动 if-conversion/谓词/SWP；`SETROT` 用于配置/复位旋转，`ROT` 用于推进。
- **软件栈/运行库**：`abstract-machine/runtime` 提供 crt0、虚拟窗口 handler、按需链接的 libc/softfloat；库有 256/128/winpair 变体，必须与编译选项同档。

## 7. 仿真器实现说明（非 ISA 语义）

- `vsa32 --lite`：B/P 快路径直接执行，当前 `WIN/WAIT` 也可快路径；其他 X 车道、SYS/CSR、非法编码、陷阱回退参考解释器 `exec.c`。`--stats`/`--timing`/`--trace-pc` 自动走高精度参考解释器。
- `--windows N`：仅 C 仿真器扩展，改变硬件窗口数量；`N>8` 时若触发窗口 trap，guest `__vsa_winpair_handler` 仍按 8 窗口硬编码 6/7 号窗，因此该扩展只对不会溢出的程序（如 FCEUX 最大 11 层，用 N=16）安全。
- `--timing --mem-profile ysyx` 是周期评估模型（5 级、取指 1/load 48/store 36、分支预测等），不改变功能语义；`--mem-stall` 是简化内存停顿开关。
- `VSA32_WIN_STATS=1` 输出 `max_vwin_depth/pushes/pops`，`max_vwin_depth+6` 为包含 main 的调用深度（默认 8 窗口下实测 FCEUX 峰值 11 层）。

## 8. 参考实现与测试入口

- 汇编/参考仿真：`python3 tools/vsa.py asm <in.s> -o <out.bin> [--width 128|256]`；`python3 tools/vsa.py run <bin> [--width ...] [--max N] [--input FILE]`。
- C 仿真器：`emu/vsa32/vsa32 --width 128 <bin>`；常用选项 `--lite`、`--win-pair/--no-win-pair`、`--windows N`、`--max N`、`--nvboard`、`--tty-input`、`--input FILE`、`--timing`、`--mem-profile ysyx`、`--stats`。
- 编译器：`llc -march=vsa32 -mcpu=generic -vsa32-width=128 [-vsa32-winpair|-vsa32-nowin]`。
- 回归：`make vsa32-test`（汇编/ISA，C+Python 双仿真）、`make vsa32-regress`（C 回归）、`make vsa32-cpu-tests`（39 个 ysyx cpu-tests）、`make vsa32-bench`、`make vsa32-timing`。
- 变更记录：v0.15 加入旋转/APB/AAU/CSR 与 winpair；v0.16 新增 `SETROT`、可调硬件窗口数量与 `VSA32_WIN_STATS`；v0.17 固定 B 槽位角色（B0 全功能，B1.. 仅 ALU/load-store/guard，控制与 MUL/DIV 仅 B0）；v0.18 旋转区缩减为每窗 8 个 local / 8-bit 谓词 bank，仅支持 base=0,size=8。

## 贡献与署名

- 项目设想、需求提出：sdark
- 当前工程实现、代码、调试、测试与文档编写：DeepSeek 与 GPT-6.3 Astra（AI 协作完成）
- sdark 明确不将 AI 的劳动成果据为己有。

## v0.19 原子 CALL / CALLR / RETW（B0 车道）

为消除 `jal + win` / `jalr + win` 的 winpair 配对逻辑，B0 新增三条原子控制指令（B1 仍禁止）：

| 指令 | 编码 | 语义 |
|---|---|---|
| `CALL target` | opcode `0x0B`，J-type imm | `link = pc+16`；把 link 写入调用方 `o7`（`shared[cw+1][7]`）；`cw++`；`pc = target` |
| `CALLR rs1, imm` | opcode `0x2B`，f3=1，I-type imm | 同 CALL，`target = gpr[rs1] + imm` |
| `RET` / `RETW` | opcode `0x3B`，固定字 `0x0000003B` | `target = i7/r31`（当前窗 link）；`cw--`；`pc = target`，不写 link |

- CALL/CALLR/RETW 只能出现在 B0；违反时 ILLEGAL trap 3，EINFO=0xC0+lane。
- 资源规则不变：每包最多 1 条 control-B；B1.. 仅 ALU/load-store/guard；0x73 SYSTEM 仍独占包。
- 窗口溢出/虚拟窗口 trap：CALL/CALLR 产生与 `win +1` 相同的 cause 1（物理溢出）或 cause 6 + EINFO +1（虚拟模式），并在 `winpair_tgt` 中锁存 target；RET 产生 cause 2（物理下溢）或 cause 6 + EINFO -1，并锁存返回目标。trap handler 不再检查配对形状/返回地址修正：硬件已经知道这是 CALL 或 RET；现有 `winpair_tgt` 字段保留为通用 `win_tgt`（兼容旧二进制）。
- 窗口 ABI 的编译器不再在函数 prologue/epilogue 生成 `WIN +1/-1`；`-vsa32-nowin` 继续使用 JAL/RET_NW（平铺 ABI）。
- 旧 `jal + win 1` / `jalr r0,r31,0 + win -1`（winpair）与独立 `WIN` 保留为 legacy 兼容路径，不用于新编译代码。
- 变更记录补充：v0.19 引入原子 CALL/CALLR/RETW，B0-only；winpair 进入 legacy 兼容。

