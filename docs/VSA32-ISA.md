# VSA32 指令集手册（v0.19，3B + 专用槽）

本文档描述当前 `~/vsa32` 工程中实现的 VSA32 指令集、编码、寄存器、异常与平台约定。
参考实现：`tools/vsa.py`（汇编器/参考仿真器）、`emu/vsa32`（C 仿真器）、LLVM `VSA32` 后端（`llc`）。

## 1. 概述

- 32 位通用寄存器、32 位地址空间、32 位定长指令字。
- 指令以 **bundle（包）** 为单位执行，固定 **128 位**包宽：16 字节/包，3 个 B 槽 + 1 个 23 位专用槽（P/X 合一）。
- 字节序：小端。PC 以 16 字节包对齐；`JAL`/分支目标按 `vsa_pc_mask` 对齐。
- 包内所有车道按 **先把结果写到 next 状态、包末统一提交** 的语义执行；同步异常取消整包；中断在包边界采样。
- 版本号：v0.16 在 v0.15 基础上新增 X 车道 `SETROT`（tag 13），v0.19 起 `SETROT` 为专用槽 tag 15；`SRWR/SRRD` 访问旋转 SREG 的旧路径继续保留以兼容运行库/虚拟窗口 handler/旧二进制。

## 2. 包格式

### 2.1 128 位包（16 字节）

| 位域 | 内容 |
|---|---|
| `[34:0]` | B0：指令 `[31:0]`，guard `[34:32]` |
| `[69:35]` | B1：指令 `[66:35]`，guard `[69:67]` |
| `[104:70]` | B2：指令 `[101:70]`，guard `[104:102]` |
| `[127:105]` | 专用槽：tag `[127:124]`（4 位）+ 字段 `f[123:105]`（19 位，`f[i]` 对应包 bit `105+i`） |

三个 B 槽按 35 位步长紧排（B0 从 bit0、B1 从 bit35、B2 从 bit70 起），无 L 字段、无槽间保留位；专用槽恒占高 23 位。

### 2.2 规则与限制

- B 槽位角色（v0.19）：**B0 全功能**（ALU-R/I、load/store、MUL/DIV、branch/JAL/JALR、0x73 SYSTEM/CSR）；**B1 只允许 ALU-R/I（不含 M 组）、load/store、guard**，禁止控制转移（opcode 5/6/7）、0x73 SYSTEM/CSR 和 M 组乘除；**B2 只允许 ALU-R/I（不含 M 组）和 guard**（在 B1 基础上再禁 load/store）。角色违规触发 ILLEGAL trap 3，`EINFO = 0xC0 + lane`（B1→0xC1，B2→0xC2）。
- 每包资源：不再有每包资源计数上限；槽位角色即约束（控制转移与 M 组只能出现在 B0，访存只能在 B0/B1）。
- 专用槽每包至多 1 条指令（P 类与 X 类共用同一槽与 4 位 tag 空间），不存在 APB 多占；P 类与 X 类不可同包。
- 独占：`WIN`、`BAP`、`EAP` 必须独占包；`0x73` SYSTEM/CSR 必须独占包且只能放在 B0。winpair 例外仅两条：`B0: jal r15,target` + `win 1` 或 `B0: jalr r0,r31,0` + `win -1`，要求 B0 无 guard、B1/B2 的 guard 也为 0 且其余槽全空（`raw_slots==2`）。`WAIT` 不独占；`SYS`/`ERET` 不独占但不得与 B 控制流同包（EINFO 0x31）。
- 物理槽判定：B 槽以 `word[6:0]≠0`、专用槽以 `tag≠0` 计占位，与 guard 真假无关；`raw_slots = (word[6:0]≠0 的 B 槽数) + (专用槽 tag≠0 ? 1 : 0)`。物理空槽为 B 槽 `word[6:0]==0`、专用槽 `tag==0`（且 `f` 必须为 0，tag=0 但 f≠0 非法报 EINFO 0x20）。执行语义空：guard 为假的 B 槽不解码、不检查非法编码、不读操作数、无副作用，但在独占包判定上仍占物理槽位；独占包与带 guard 的 B 槽判定都按物理字段/物理槽计数。
- guard：3 位谓词号，取 0 表示无条件（`? p0` 等价 0），1..7 表示谓词 `p1..p7`；取消 bit3 取反位（`? !pN` 汇编报错）。guard 为假的 B 槽只是执行语义上跳过，仍占物理槽位；带非零 guard 的 B 槽不得与专用槽同包，EINFO 0x50。
- 非法编码、槽位角色违规、guard 与专用槽同包、独占包违规均触发非法指令 trap 3（L 字段已删除，无槽间保留位）。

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
- 仿真器扩展：`--windows N` / `VSA32_WINDOWS=N`（8..16，默认 8），用户窗口为 `0..N-2`，`N-1` 为陷阱窗。`--lite` 快路径执行 B 槽与专用槽 P 类，外加 X 类里的 `WIN`/`WAIT`，其余专用槽指令/异常自动回退旧解释器。
- 虚拟窗口（`sreg[7]=vwin_depth != 0` 时）：`WIN +/-1` 不直接改 `cw`，产生 cause 6 虚拟窗口 trap；运行时 handler 在窗口 7 把当前窗口的 locals/谓词/o/i/旋转配置保存到 `0x87F00000` 向下 160B 帧栈，支持 1024 层。
- `WIN 0` 无效果。窗口上溢/下溢在硬件模式下分别产生 cause 1 / cause 2。

### 3.2 谓词寄存器

- 谓词 `p0..p7`：`p0` 恒 1；每个硬件窗口有独立的 8 位 `pbank[cw]`（v0.18 缩减）。
- 谓词旋转通过 `sreg[11..13]`（base/size/cur）映射 `p1..p7` 到 8 位谓词 bank 的位下标：
  `bit = base + ((p - 1 + cur) mod size)`。
- 合法旋转配置：数值/谓词都只支持 `base=0`；`SETROT` 只能编码 `base=0`、`size∈{0,8}`；`size=0` 时 `cur` 必须为 0（旧 16/32 配置不再可编码，违反按专用槽非法指令 trap）。每窗 8 个 local 槽、8-bit 谓词 bank；`size=8` 时 `cur<8`。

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
| 64+4*a+0..3 | APB 区 a 的 BASE/STRIDE/COUNT/CTRL | 固定 8 区 a=0..7；区域号在指令中为 3 位（0..7）；预取流配置（C 仿真器的 `VSA32_APB_AREAS`/`VSA32_APB_DEPTH` 只是调试开关，默认 8/8；指令里区域号编不出 >7） |
| 192..199 | AAU_STATUS[a] | 默认 a=0..7；只读，bit0 active / bit1 done / bit2 err |
| 224..255 | 保留 | 读 0，写忽略 |

### 3.4 CSR（RISC-V 风格，0x73 系统指令访问）

实现包括：`mstatus(0x300)`（掩码 0x1888）、`misa(0x301)=0x40001100`、`mie(0x304)`、`mtvec(0x305)`（直接模式，低 2 位清零，0 表示停机）、`mscratch(0x340)`、`mepc(0x341)`、`mcause(0x342)`、`mtval(0x343)`、`mip(0x344)`（仅 MTIP）、`mcycle/mcycleh(0xb00/0xb80)`、`minstret/minstreth(0xb02/0xb82)`、`mvendorid/marchid/mimpid/mhartid(0xf11..0xf14)=0` 及 `cycle/time/instret` 别名。S 模式/PMP 槽仅存储。
- 非法 CSR 访问触发非法指令异常（mcause=2，mtval=指令字）。
- 异常入口：`mepc=pc, mcause, mtval`；`mstatus.MPIE←MIE, MIE←0, MPP←M`；跳 `mtvec`；`mret` 恢复 MIE/MPIE/MPP 并从 `mepc` 返回。
- 旧式 trap：走 `TRAPVEC`，使用 `EPC/ECAUSE/EINFO/TRAPCW`；handler 通过 `EPC += 16`（winpair 模式下为 +16）跳过触发包，`ERET` 恢复 `cw`。

## 4. 指令编码

### 4.1 B 车道（32 位）

**槽位角色（v0.19）**：非法槽位角色触发 trap cause 3，EINFO = 0xC0 + lane（B1→0xC1，B2→0xC2）。
- B0：全功能——ALU-R/I、LOAD/STORE、BRANCH/JAL/JALR、MUL/DIV、`0x73` SYSTEM/CSR(独占整包)
- B1：ALU-R/I（不含 M 组）、LOAD/STORE、guard；禁止控制转移（opcode 5/6/7）、`0x73` 和 M 组乘除
- B2：ALU-R/I（不含 M 组）、guard；在 B1 基础上再禁 load/store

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

### 4.2 专用槽编码（tag [127:124]、f [123:105]）

专用槽占 23 位：`tag[127:124]`（4 位）+ `f[123:105]`（19 位，`f[i]` 对应包 bit `105+i`）。每包至多 1 条专用槽指令；P 类（tag 1..5）与 X 类（tag 6..15）共用同一槽与 4 位 tag 空间，不可同包；物理空槽为 `tag==0` 且 `f==0`。

| tag | 指令与编码（f 字段） | 保留位/非法 |
|---|---|---|
| 1 | `pcmp.r`：`cond=f[18:16]`、`pd=f[15:13]`、`rs1=f[12:8]`、`rs2=f[7:3]` | `f&7` 须为 0（EINFO 0x10） |
| 2 | `pcmp.i`：`cond=f[18:16]`、`pd=f[15:13]`、`rs1=f[12:8]`、`imm=f[7:0]`（8 位有符号 −128..127） | 全部 19 位占用 |
| 3 | `psel`（inv=0）：`pd=f[18:16]`、`rs1=f[15:11]`、`rs2=f[10:6]`、`rd=f[5:1]` | `f[0]` 须为 0（0x10） |
| 4 | `psel_n`（inv=1，即 `psel rd,rs1,rs2,!pN`）：字段同 tag 3 | `f[0]` 须为 0（0x10） |
| 5 | `pop`（andp/orp/xorp/notp/movp/andnp/ornp）：`popop=f[18:16]`（0..6）、`pd=f[15:13]`、`ps1=f[12:10]`、`ps2=f[9:7]` | `f&0x7F` 须为 0，`popop=7` 非法（0x10） |
| 6 | `win d`：`winc=f[1:0]`（0→0，1→+1，3→−1） | `f>>2` 须为 0，`winc=2` 非法（0x20） |
| 7 | `wait`：`mask=f[3:0]` | `f>>4` 须为 0（0x20） |
| 8 | `sys`：`code=f[11:0]`（12 位 0..4095） | `f>>12` 须为 0（0x20） |
| 9 | `eret`（`sub=f[18]=0`）/ `eap`（`sub=f[18]=1`）共用 tag | `f&0x3FFFF` 须为 0（0x20） |
| 10 | `srrd rd,sreg`（`sub=0`）/ `srwr sreg,rs1`（`sub=1`）：`sub=f[18]`、`reg=f[17:13]`、`sreg=f[12:5]` | `f&0x1F` 须为 0（0x20） |
| 11 | `mova rd,area,sx`：`rd=f[18:14]`、`area=f[13:11]`（3 位 0..7）、`sx=f[10]` | `f&0x3FF` 须为 0（0x20） |
| 12 | `pfstrm`（`sub=0`）/`pfend`（`sub=1`）：`sub=f[18]`、`area=f[2:0]`（0..7） | `f&0x3FFF8` 须为 0（0x20） |
| 13 | `rot flags`：`flags=f[3:0]` | `f>>4` 须为 0（0x20） |
| 14 | `bap rs1`：`rs1=f[18:14]` | `f&0x3FFF` 须为 0（0x20） |
| 15 | `setrot`：`f[7]=n_en`、`f[6:4]=ncur`、`f[3]=p_en`、`f[2:0]=pcur` | `f>>8` 须为 0 且满足 cur 约束（0x20） |

- 条件码 `cond`：0=EQ，1=NE，4=LT，5=GE，6=LTU，7=GEU（2/3 保留，编码为 2/3 报 0x10）。
- `popop`：0=AND，1=OR，2=XOR，3=NOT(ps1)，4=MOV(ps1)，5=ps1&!ps2，6=ps1|!ps2，7 非法。`andp/orp/xorp/andnp/ornp/notp/movp` 为对应伪指令/助记符。
- `psel`：`p = pred_read(pd) ^ inv`；`rd = p ? rs1 : rs2`。`inv` 由 tag 区分（tag 3=0，tag 4=1），`psel_n` 即 `inv=1`。
- `win`：`cw += winc`（仅 0/+1/−1）；`wait` 为包级顺序屏障（mask 位：ALL/ST/LD/PF，参考模型无额外周期）；`sys` 为旧式退出/调用（`TRAPVEC=0` 时停机，exit=code）；`eret` 从 `TRAPVEC` 旧式陷阱返回并恢复 `cw`。
- `srrd/srwr` 读写 8 位编号 SREG（区域号在指令中为 3 位 0..7）；`mova` 从 APB 区队列取数；`pfstrm/pfend` 启停固定预取流；`bap` 从 `rs1` 启动 AAU 微程序、`eap` 停止 AAU。
- `rot`：flags 位含义 bit0=数值(not taken)、bit1=数值(taken)、bit2=谓词(not taken)、bit3=谓词(taken)。

#### SETROT（专用槽 tag 15）

`SETROT` 只使用 `f[7:0]`：

| 位域 | 含义 |
|---|---|
| `f[7]` | 数值使能 `n_en`：`size = 8·n_en`（0 或 8） |
| `f[6:4]` | 数值 cur `ncur`（0..7） |
| `f[3]` | 谓词使能 `p_en`：`size = 8·p_en`（0 或 8） |
| `f[2:0]` | 谓词 cur `pcur`（0..7） |

- `f[18:8]` 必须为 0；数值/谓词 base 恒为 0。`SETROT` 只能编码 `base=0`、`size∈{0,8}`；`size=0` 时 `cur` 必须为 0（旧 16/32 配置不再可编码）；违反按专用槽非法指令 trap，EINFO=0x20。
- 语义（包提交时原子写入）：`sreg[8]=0, sreg[9]=8·n_en, sreg[10]=ncur, sreg[11]=0, sreg[12]=8·p_en, sreg[13]=pcur`。
- 汇编语法：`setrot <nbase>, <nsize>, <ncur>, <pbase>, <psize>, <pcur>`，base 必须为 0、size 只能为 0 或 8、size=0 时 cur=0；例如：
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

### 4.3 汇编语法与伪指令

- 显式包：同行用 `|` 分隔，前缀 `B0:`/`B1:`/`B2:` + `P0:` 或 `X0:`（同一专用槽，二者不可同包）；也可以用 `{ ... }` 跨行写一个包。
- guard：B 指令后加 `instr ? p1`（`p0` 等价无条件，取消 `!pN` 取反；`? !pN` 汇编报错）。
- `--pack` 模式：一行一条标量指令，由汇编器贪心装箱；C/benchmark 流程由 `llc` 直接输出显式包，不经过 `--pack`。
- 常见伪指令/别名：`li/la/call/ret/j/fence/jalwp/retwp`；`pseudo li/la` 可能展开为多条；`sign-ext`/数据段指令 `.section/.data/.rodata/.bss/.byte/.short/.word/.long/.quad/.zero/.space/.ascii/.asciz/.string/.p2align`。
- 长分支/长调用超出范围时，汇编器/后端会改用反向条件分支 + 跳转或 `auipc_hi/addi_lo` 松弛；winpair 的直接调用使用 `$win` 入口标记。

## 5. 执行模型

- 每个 bundle 先读取旧状态 `old`，在 `next` 上按 **B 槽（B0→B1→B2）→ 专用槽（P 类或 X 类，至多一条）** 顺序执行；同包内读操作一律读 `old`，写操作写 `next`，包末原子提交。
- 控制流：顺序 `nextpc = pc + 16`；分支/JAL/JALR 目标按 `vsa_pc_mask` 对齐。
- 同步异常在包末精确提交：任一车道出错则整包取消（普通内存写延迟到包末提交，故不会被取消的包写出；MMIO 写也延迟）。中断在 bundle 边界采样，优先于该包的同步异常。
- 旧式 trap（`TRAPVEC`）用于 `SYS` 退出、虚拟窗口 handler、APB 错误/数据缺失等；RISC-V 风格异常（`mtvec`）用于 `0x73` CSR/ECALL/EBREAK/MRET、非法指令等；两者共享部分 cause 编码。
- 主要旧式 trap：cause 1=窗口上溢，2=窗口下溢，3=非法编码/结构（EINFO：0/1/2=B0/B1/B2 解码失败；0x10/0x20=专用槽非法；0x31=SYS/ERET 与 B 控制流冲突；0x41/0x4B/0x4C=WIN/BAP/EAP 独占违规；0x50=带 guard 的 B 与专用槽同包；0x73=0x73 非独占；0xC0+lane=槽位角色违规，lane 为 B 槽下标（B1→0xC1，B2→0xC2）；旧错误码 0x100（L 字段非 0）、0x30（每包 X 控制类超限）、0xB0+4*控制转移数+访存数（每包资源超限）已随 3B+1 删除），4=预取数据缺失（EINFO=area），5=预取/AAU 错误（area），6=虚拟窗口推进（EINFO=±1）。
- 内存访问：
  - RAM：`0x80000000..0x87FFFFFF`（128 MiB），支持非对齐标量访问。
  - CLINT：`0x02000000..0x0200C000`；`mtimecmp=0x02004000`，`mtime=0x0200BFF8`。
  - UART16550：`0x10000000..0x10000020`（THR/RBR/LSR 等）。
  - INPUT：`0x10100000` status、`+1` scancode pop、`+2` keydown latch。
  - RTIME：`0x10100020..0x10100030`，host 单调时钟微秒（+0 锁存，64 位小端）。
  - GPU：帧缓冲 `0x30000000..0x3012C000`（640×480 RGB32），控制窗口 `0x30200000..0x30200040`（x/y/pixels/w/h/sync/trigger；见 `abstract-machine/am/src/runtime.c`）。
  - MMIO 之外访问不产生异常：load 返回 0，store 丢弃。
- 预取（APB/AAU）：8 个区（指令内区域号 3 位，0..7），每区 8×32-bit FIFO（与 `APB_DEPTH=8` 一致）；`aau_base/stride/count/ctrl` 位于 SREG 64..95；`CTRL[1:0]` 宽度 0=1B/1=2B/2=4B/3=保留；`MOVA` 取队列数据，空队列等待，源已结束则 cause 4；`PFSTRM/PFEND` 固定流，`BAP/EAP` 可编程微程序（最多 32 条 8 字节指令，操作码 0..9，预算 4096 步）。预取引擎与主流水独立，共享端口时主核优先。

## 6. ABI 与编译约定

- **窗口 ABI**（`-vsa32-winpair` 默认）：函数入口执行 `WIN +1`，出口执行 `WIN -1`；调用者参数放 `o0..o5`（r8..r13），被调方在 `i0..i5`（r24..r29）读参数；返回值在 `r8`（被调方 `i0`）；`r30 (i6)` 帧指针、`r14 (o6)` 栈指针；`g1..g7` 被调方保存；局部/谓词按窗口私有；超过 6 个固定参数走栈；16 字节栈对齐；i64/f64 占两个 4 字节片段；变参走栈。
- **无窗口 ABI**（`-vsa32-nowin`，用于 RT-Thread/旧 OS 构建）：不执行 `WIN`，无窗口深度限制；参数/返回寄存器同上；函数按需保存寄存器；与窗口 ABI 不能混链。AM 多任务 kernel（`yield-os`/`thread-os`）当前默认仍走窗口 ABI（`am/src/trap.s` 保存/恢复全部物理窗口与旋转/谓词状态，`Context` 752B），需要时用 `VSA32_WIN_PAIR=0` 回退 nowin；RT-Thread 移植仍固定 `-vsa32-nowin`。
- **win-pair**：128 位窗口模式下直接调用/返回可合并为 `jal r15,target | win 1` / `jalr r0,r31,0 | win -1`；配套启动代码 `crt0_128_winpair.s`（或 AM 版 `crt0_128_winpair_am.s`）提供 `__vsa_winpair_handler`；间接调用不配对，仍用普通 `WIN +1/-1`。
- **旋转/SWP**：编译器 SWP 用 ROT + 旋转局部寄存器做软件流水；当前 128 位下默认 `VSA32_WIN_PAIR=1`、`VSA32_TARGET_MEM=off`（自动预取默认关闭）、自动 if-conversion/谓词/SWP；`SETROT` 用于配置/复位旋转，`ROT` 用于推进。
- **软件栈/运行库**：`abstract-machine/runtime` 提供 crt0、虚拟窗口 handler、按需链接的 libc/softfloat；库有独占/winpair 两种窗口变体，必须与编译选项同档。

## 7. 仿真器实现说明（非 ISA 语义）

- `vsa32 --lite`：B 槽与专用槽 P 类快路径直接执行，当前 `WIN/WAIT` 也可快路径；其余专用槽指令（X 类中的 SYS/ERET/SRRD/SRWR/MOVA/PFSTRM/PFEND/ROT/BAP/EAP）、B SYSTEM/CSR、非法编码、陷阱回退参考解释器 `exec.c`。`--stats`/`--timing`/`--trace-pc` 自动走高精度参考解释器。
- `--windows N`：仅 C 仿真器扩展，改变硬件窗口数量；`N>8` 时 guest `__vsa_winpair_handler` 用 `trap_cw` 动态定位用户顶窗与陷阱窗（不再硬编码 6/7 号窗），溢出路径在 8..16 窗下都可用；FCEUX 最大 11 层，用 N=16 不溢出。
- `--timing --mem-profile ysyx` 是周期评估模型（5 级、取指 1/load 48/store 36、分支预测等），不改变功能语义；`--mem-stall` 是简化内存停顿开关。
- `VSA32_WIN_STATS=1` 输出 `max_vwin_depth/pushes/pops`，`max_vwin_depth+6` 为包含 main 的调用深度（默认 8 窗口下实测 FCEUX 峰值 11 层）。

## 8. 参考实现与测试入口

- 汇编/参考仿真：`python3 tools/vsa.py asm <in.s> -o <out.bin> [--width 128]`；`python3 tools/vsa.py run <bin> [--max N] [--input FILE]`。
- C 仿真器：`emu/vsa32/vsa32 --width 128 <bin>`；常用选项 `--lite`、`--win-pair/--no-win-pair`、`--windows N`、`--max N`、`--nvboard`、`--tty-input`、`--input FILE`、`--timing`、`--mem-profile ysyx`、`--stats`。
- 编译器：`llc -march=vsa32 -mcpu=generic -vsa32-width=128 [-vsa32-winpair|-vsa32-nowin]`。
- 回归：`make vsa32-test`（汇编/ISA，C+Python 双仿真）、`make vsa32-regress`（C 回归）、`make vsa32-cpu-tests`（39 个 ysyx cpu-tests）、`make vsa32-bench`、`make vsa32-timing`。
- 改造说明（2B+1P+1X → 3B+1 的动机、字段对照、坑与提交记录）：`docs/VSA32-3B1-改造说明.md`。
- 变更记录：v0.15 加入旋转/APB/AAU/CSR 与 winpair；v0.16 新增 `SETROT`、可调硬件窗口数量与 `VSA32_WIN_STATS`；v0.17 固定 B 槽位角色（B0 全功能，B1.. 仅 ALU/load-store/guard，控制与 MUL/DIV 仅 B0）；v0.18 旋转区缩减为每窗 8 个 local / 8-bit 谓词 bank，仅支持 base=0,size=8；v0.19：128 位包改为 3B+1 专用槽；guard 缩为 3 位（无取反）；L 字段删除；P/X 合并到 4 位 tag 空间；pcmp.i 立即数 8 位；WIN 增量限 {0,±1}；区域号 3 位；SETROT 8 位；删除每包资源计数上限，仅保留槽位角色与独占包检查；错误码重排为 `0x50`/`0xC0+lane`/`0x31`/`0x10`/`0x20`，删除 `0x100`/`0x30`/`0xB0` 族。
- 二进制兼容性：v0.19 与旧 2B+1P+1X 布局二进制不兼容（旧 X0 在新专用槽 `tag=0` 处会被当空槽丢弃、旧 L 高 4 位会变成新 tag 等），必须全量重编，不可混用。

## 贡献与署名

- 项目设想、需求提出：sdark
- 当前工程实现、代码、调试、测试与文档编写：DeepSeek 与 GPT-6.3 Astra（AI 协作完成）
- sdark 明确不将 AI 的劳动成果据为己有。
