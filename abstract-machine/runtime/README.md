# VSA32 runtime（v0.10 通用 libc + soft-float）

## 基本约定

- 入口 `_start` @ 0x80000000；栈顶 `0x80100000` 放进 `o6`。
- 用户物理窗 cw 0..6；cw=7 预留给 trap handler。`_start` 安装 `TRAPVEC = _vwin_trap`，退出前在 `beq | srwr trapvec,g0` 中清 TRAPVEC。
- `main` 遵循 ABI：入口 `winmove +1`，`ret` 返回（`winmove -1` ; `jalr g0, o7, 0`）；`WIN` 必须独占一包。
- 虚拟窗口 handler：`crt0_handler_flat.s`（手写平铺 asm）经 `gen_explicit.py` 离线打包成 `crt0_handler.s`，与头部 `crt0_head.s` 拼成最终 `crt0.s`。帧长 160B（16 locals、p1–p7、i0–i7、o0–o7、ROT 配置），虚拟栈顶 `0x87F00000` 向下，`VWIN_DEPTH` 上限 1024。
- 退出：`sys code`（`code==0` 通过；handler 已处理 TRAPVEC 不为 0 的 SYS trap）。
- 调试串口：`0x10000000`，写一个字节 = putchar；v0.14 起读偏移 0 = RBR、LSR(`+5`).bit0 = DR（0x60/0x61），输入用仿真器 `--input FILE`/`-`/`VSA32_INPUT` 注入，仅轮询、无 RX FIFO/中断（仅模拟器/emu 约定，核心 ISA 不含 MMIO；详见 `../../VSA32-ISA-v0.14.md` §1–§3）。
- 线性布局从 0x80000000 起；链接脚本 `link.ld` 只是给后续 LLVM/gcc 管线的占位。
- **soft-float 运行时**（v0.9）：`softfloat_rt.c` 是纯整数 C 写的 f32/f64 运行时（算术、比较、转换、fmod，IEEE-754 RNE，含 NaN/Inf/次正规数）+ 64 位整数 helper（`__ashldi3` 等）；`build_softfloat.sh` 用 VSA32 工具链自身编译生成 `softfloat_rt.s`（内部标签/函数改为 `.Lsf_*`/`sf_*` 避免冲突）。ABI 细节（固定参数 >6 走栈、8 字节对齐、va_start 基点）见 `../../VSA32-ISA-v0.9.md` §6/§11。

用法（尚无链接器，直接拼源文件）：

```bash
# crt0.s 与 hello_main.s 都是显式 bundle 源码（一行一个包，车道用 '|' 分隔）
# 修改 crt0 头部/处理器平铺源后：cat crt0_head.s crt0_handler.s > crt0.s
# （crt0_handler.s 由 python3 gen_explicit.py crt0_handler_flat.s crt0_handler.s 生成）
cat runtime/crt0.s tests/hello_main.s > /tmp/hello.s
python3 vsa.py asm /tmp/hello.s -o /tmp/hello.bin
python3 vsa.py run /tmp/hello.bin
../../isa-emu/vsa32/vsa32 /tmp/hello.bin
```

## 通用 libc（v0.10）

```
runtime/
  include/          C 头文件（-I 放在最前）
  libc/*.c          libc 源码（10 个模块 + printf_common.h）
  libc_rt/*.s       预编译产物（build_libc.sh 生成并提交；默认关闭 if-conv 编译）
  build_libc.sh     重建 libc_rt/*.s
  vsa_link.py       按需链接器（函数/数据对象级裁剪 + softfloat 按函数裁剪）
  softfloat_rt.s    soft-float + i64 helper 运行时
  crt0.s            crt0 + 虚拟窗口 trap handler
```

**按需链接（v0.11+ 函数级裁剪）**：`run_c.sh` 先编译程序，再用 `vsa_link.py` 扫描程序汇编
中的标识符；运行时以每个 `.type NAME,@function/@object`（以及无 `.type` 的跳转表等
label 块）为节点做可达性闭包：程序未定义且被引用的符号为根，同一模块内引用优先按
模块内定义解析，跨模块只走 `.globl/.weak` 导出。因此只保留被引用的函数与数据对象
（例如仅用 `printf("%d")` 不会拉入浮点格式化，也只会从 `softfloat_rt.s` 取用到的
`__udivdi3` 等少数函数）。`--no-trim` 可切回旧的整模块闭包做 A/B。模块内部非 `.globl`
标签改名为私有名后拼在 `crt0.s` 与程序之间。不调用 libc 的程序（`c_test1` 等）不会
链接 libc，代码量与 cycles 不变。

**printf 拆分**：浮点转换 `%f/%e/%g/%a` 的实现放在 `stdio_float.s`（导出
`vsa_emit_float`），整数/字符串 printf 在 `stdio.s`，后者调用 `vsa_emit_float`；链接器
若在程序字符串字面量中检测到浮点转换说明符（或程序直接引用 `vsa_emit_float`）就拉
`stdio_float.s`，否则拉 16 行的 `stdio_float_stub.s` 让符号可解析（该路径不会被执行）。
注意：用运行期动态拼出的格式串调用浮点 printf 时需自行确保链接 `stdio_float.s`
（现有测试均用字面量格式串）。

libc_rt 预编译产物由 `build_libc.sh` 生成，默认带 `VSA32_DISABLE_IFCOV=1`（关闭
if-conversion pass）编译：实测当前激进谓词化会让 printf/string 热循环动态包数变差
约 0.3~0.9%，用户 C 代码的默认编译不受影响（仍启用全部优化 pass）。2026-12-20
复测（配合字宽 string.c）：开启 libc if-conv 为 CoreMark/Dhrystone/MicroBench
335091/632248/400437 cycles，关闭为 332104/630737/398336，仍保持默认关闭。
`string.c` 的 strlen/strcpy/strcmp/strncpy/strncmp/memcpy/memmove/memset/memcmp/
memchr 以及 2026-12-20 追加的 strchr/strrchr/strstr/strspn/strcspn 已按 4 字节字
实现（后端 `allowsMisalignedMemoryAccesses` 放行非对齐 LW/SW）；strspn/strcspn
对 ≤4 字节的小集合使用字级 has-zero 掩码匹配（不建表），大集合先直接扫描 8 字节
再建 256-bit 位图，短跨度不付建表成本；strstr 用字级候选扫描 + 字级前缀比较。
带界函数不越过 n、strcpy 不写越过 NUL，核心测试见 `tests/c_libc_str.c`。
`stdio.c` 整数转换做了字宽化：32 位十进制按 2 位一组用常量 /100（无运行期
`div/rem`）、16/8 进制用移位；64 位值用 12-bit 分块构造 base-1e6 大整数 limb，全
32 位乘除常量（魔法乘），不再为每个数字调用 `__udivdi3`；`stdio`/`stdio_float`
当前不再引用任何 64 位整数 helper。A/B（扩展测试后同一源码）：c_printf O1
1099633→959193 cycles（−12.8%）；长字符串微基准 strchr −2.8%、strrchr −22.4%、
strstr −38.5%、strspn −85.9%、strcspn −56.6%（短串压力测试略慢，见
`../llvm/IMPROVEMENTS-2026-12-20-window-ab-eval.md`）。

### 头文件

`stdint.h` `stddef.h` `stdbool.h` `limits.h` `float.h` `errno.h` `inttypes.h`
`string.h` `stdlib.h` `stdio.h` `ctype.h` `math.h` `assert.h`；`stdarg.h` 用 clang
自带的 freestanding 版本（`va_list` 为 32 位指针，`va_start` 按 ABI v0.9 的固定栈参
区起点工作）。`inttypes.h` 提供 `PRI*` 宏（`int64_t` = `long long`、`intmax_t` =
`long long`，`intptr_t` = `int`）。`stdio.h/stdlib.h/string.h/...` 均带 `extern "C"`，
bench 的 C++ 源文件也能包含。

### 模块与函数清单

| 模块 | 导出函数 |
|---|---|
| ctype | `isalnum isalpha isblank iscntrl isdigit isgraph islower isprint ispunct isspace isupper isxdigit tolower toupper` |
| string | `memcpy memmove memset memcmp memchr strlen strcpy strncpy strcat strncat strcmp strncmp strchr strrchr strstr strspn strcspn strtok` |
| stdlib | `abs labs llabs atoi atol atoll strtol strtoul strtoll strtoull qsort bsearch rand srand random srandom atexit exit _Exit abort getenv` |
| malloc | `malloc calloc realloc free strdup strndup` |
| stdio | `printf vprintf fprintf vfprintf sprintf vsprintf snprintf vsnprintf putchar puts fputc putc fputs fwrite fflush`，`stdin/stdout/stderr` 桩；整数/字符串/字符/指针格式化 |
| stdio_float | `vsa_emit_float`（`%f/%e/%g/%a` 浮点格式化实现，按需链接；无浮点格式串时由 `stdio_float_stub` 提供空桩） |
| assert | `__assert_fail`（`assert` 宏失败时打印文件:行:函数:断言并 `abort()`） |
| errno | `int errno`（单线程全局变量）及常见错误码（Linux 数值：`ENOMEM=12`、`EDOM=33`、`ERANGE=34`…） |
| math | `fabs fabsf floor floorf ceil ceilf trunc truncf round roundf fmin fmax fminf fmaxf copysign copysignf sqrt sqrtf pow powf exp expf log logf sin sinf cos cosf tan tanf`；`fmod/fmodf` 由 `softfloat_rt.s` 提供 |

### malloc 设计（`libc/malloc.c`）

- 堆区间固定为 `[0x81000000, 0x83000000)`（32 MiB；在静态映像/栈之上、虚拟窗口栈
  `0x87F00000` 之下）。`crt0.s` 不链接 libc 时无额外数据；链接 libc 后 `malloc` 第一次
  被调用时惰性初始化空闲链表。
- 块头 16 字节 `{size, prev_size, next, prev}`；`size` 为块总长（含头、16 的倍数，最低
  位为已分配标志），`prev_size` 始终保存前一个物理块大小。载荷 `p = block + 1`，
  **16 字节对齐**；最小块 32 字节（16 头 + 16 载荷）。
- 空闲块用**双向链表 + first-fit**；分配时若剩余 ≥32 字节则切分，余块插回链表。
- `free` 同时与前后物理空闲块**合并**（利用 `prev_size` 与前向块头标志）；重复 free
  已空闲指针直接忽略（未做非法指针校验，和常见 toy libc 一样属于未定义行为）。
- `realloc`：`p==NULL` 等同 `malloc(n)`；`n==0` 释放并返回 NULL；原地缩容（必要时切出
  尾部空闲块）；若后一个物理块空闲且合并后够用则原地扩容；否则 `malloc` 新块并复制
  `min(旧载荷, n)` 字节释放旧块；失败返回 NULL 且旧块保持有效。
- `calloc` 做 `n*size` 溢出检查，清零；`malloc` 失败置 `errno=ENOMEM` 返回 NULL。
- 大块/碎片压力：`c_malloc.c` 覆盖对齐、复用、扩容/缩容内容保持、交错 free 后大块
  重新可用（验证合并）、堆耗尽返回 NULL（64MiB 请求 / 填满后 2MiB 请求）、混合随机
  压力共 661 项检查。
- `strdup/strndup` 在 malloc 模块中（用 `malloc` + 内部拷贝）。

### printf 格式引擎（`libc/stdio.c`）

- flags：`-` `+` 空格 `#` `0`；宽度：数字或 `*`（负宽度转左对齐）；精度：数字或 `*`
  （`.` 单独出现 = 0，负精度视为未给）；长度：`hh h l ll z t j`；转换：
  `d i u o x X c s p f F e E g G %`。
- 整数：`hh/h` 截断、`l/ll/z/t/j` 按 ilp32（`long` 32 位、`long long` 64 位）取值；
  `#` 八进制/十六进制前缀、精度为 0 的零值、零填充/精度互斥等按 C 标准；`%p` 采用
  glibc 风格：NULL → `(nil)`，否则 `0x` + 小写十六进制（精度/宽度/`0` 标志均支持）。
  数字生成：32 位十进制两位一组（常量 /100），16/8 进制移位，64 位十进制走
  base-1e6 limb（12-bit 分块，全 32 位运算，无 64 位除法 helper）。
- `s`：NULL → `(null)`，精度截断，宽度/左对齐；`c`：宽度/左对齐。
- 浮点（`double`）：把 binary64 精确展开为十进制（`m * 2^e` 用 base-1e6 大整数算
  `m * 5^k` 或 `m << e` 得到精确数字串），再按 **round-half-to-even** 舍入到所需位数，
  因此 `%.0f 2.5=2`、`%.50f 0.1` 等与 host glibc 一致；支持 NaN/Inf（`inf/nan/INF/NAN`，
  尊重符号位与 `+`/空格）、负零 `-0.000000`、`%.0f` 无小数点但 `#` 强制小数点、
  `%e` 指数至少两位（`e+04`、`e+308`）、`%g` 的 `P`/指数切换与去尾零/`#` 保留。
- 返回值是“本应写入的字符数”；`snprintf(buf,n,...)` 最多写 `n-1` 字符并 NUL 结尾，
  截断时仍返回全长；`snprintf(NULL,0,...)` 只计数；`sprintf` 无界（调用者责任）。
- 控制台输出写 UART 0x10000000；`FILE` 是无文件系统的桩（`stdin/stdout/stderr` 存在，
  `fwrite/fputs/fputc/fflush` 只写/忽略 UART，`fprintf` 输出到 UART）。
- 仅在引用 `stdio` 模块时链接；`stdio` 自身只用整数运算（2026-12-20 起 64 位数字
  转换也不用 `__udivdi3/__lshrdi3`），**不需要浮点 soft-float**（大整数转换全用整数），
  所以只用整数 printf 的程序不会拉入 softfloat。

### math（`libc/math.c`）

- `fabs/copysign` 位操作；`floor/ceil/trunc/round` 位操作（保留 -0.0、NaN/Inf 直通、
  round 半远离零）；`fmin/fmax` 处理 NaN 与 ±0。
- `sqrt`：位技巧初值 + 6 次 Newton（`y = (y + x/y)/2`，除法走 `__divdf3`）；次正规数先
  乘 2^64 归一再缩回；负数置 `EDOM` 返回 NaN，`sqrt(-0)=-0`；`sqrtf` 经 double 舍入。
- `exp`：`x = k*ln2 + r`（ln2 双常数拆分），`r∈[-ln2/2,ln2/2]` 12 阶 Taylor，2^k 用
  指数位构造（含次正规结果分段缩放）；`log`：分解 `x=m*2^e`，`m∈[sqrt(1/2),sqrt(2))`，
  `log(m)=2(z+z^3/3+...)`（`z=(m-1)/(m+1)`，11 项，常数查表避免运行时除法），加 `e*ln2`；
  `pow`：小整数指数（|y|≤4096）用平方-乘法精确快路径；一般正底数 `exp(y*log(x))`；
  负数底数仅整数指数；处理 0/Inf/NaN 特例；`powf/expf/logf/sinf/cosf/tanf` 经 double。
- `sin/cos`：Cody-Waite 三段 π/2 归约（|x|>1e6 先用 `fmod(x,2π)` 降范围，极大参数精度
  下降），r∈[-π/4,π/4] 上 9 项奇/偶多项式，按象限返回；`tan=sin/cos`。`sin(-0)=-0`。
- 精度实测（`c_math.c`，134 项检查）：sqrt/log/exp/pow/sin/cos 常见输入相对误差
  ≤1e-14 量级；没有宿主 libm 依赖。
- 内部辅助函数全部 `always_inline`：VSA32 物理窗口只有 7 个，超出后用虚拟窗口 trap
  会显著变慢；实测把 sin 从 ~96k cycles/次压到 ~20k cycles/次（见 bench 文档）。

### 已知限制 / 不支持项

- 无文件 I/O（`fopen/fclose/fread/fgets` 等不存在/不可链接）；`FILE` 只是 UART 桩；
  无 `mmap/brk/sbrk`、无目录/权限/时间等 POSIX 接口。
- 无线程、无锁、无 TLS：`errno` 是单个全局变量，`strtok` 用静态保存指针，`rand` 状态
  全局；不可重入。
- 无 locale/宽字符/多字节（`wchar_t` 仅 typedef；`mbrtowc` 等没有）；ctype 仅 C locale。
- 无 `setjmp/longjmp`、信号、`atexit` 最多 32 项、`exit` 仅运行注册的 atexit handler
  后 `sys 0/1`；`getenv` 总是 NULL。
- 堆固定 32MiB（无 `sbrk` 可调）；`malloc` 不检查野指针/重复 free；`aligned_alloc/
  posix_memalign` 未实现；`malloc` 不是线程安全的。
- `printf` 仅支持上面列出的转换；`n` 转换、`L`（long double）、位置参数 `%1$d`、
  多字节宽度、浮点舍入模式（固定 half-to-even）未支持；`%f` 极大精度（如 1e9）会
  真的输出那么多字符（极慢）；`%p` 输出格式按 glibc 约定而非 C 标准（标准是实现定义）。
- `math.h` 不含 `atan/atan2/asin/acos/sinh/cosh/tanh/ldexp/frexp/modf/log10/log2/
  cbrt/hypot/erf` 等；`sin/cos` 对 |x| 很大（>1e6 先 fmod，极端如 1e300 几乎无有效
  精度）；`pow` 非整数指数经 `exp(log)` 有 ~1e-13 量级误差；`sqrt` 为 Newton 迭代，
  极少数输入可能与 IEC 60559 正确舍入差 1 ulp。
- `strtol` 的 `long` 是 32 位（ilp32）；`strtoul("-x")` 按标准取模；`qsort` 为堆排序
  （不要求稳定）。
- 链接方式为扁平拼接，无重定位/弱符号/重复定义检查：若用户程序自己定义了某个 libc
  符号，链接器认为它已定义、不会拉对应模块（但若同模块的其它符号被拉入，仍可能重名，
  此时应改名或加 `static`）。

## 构建与测试

```bash
# 重新生成 runtime/libc_rt/*.s（8 个模块；clang -O2 -> llc）
bash runtime/build_libc.sh
# 重建 softfloat
bash runtime/build_softfloat.sh
# 单独看某个程序需要哪些运行时模块
python3 runtime/vsa_link.py --modules-dir runtime/libc_rt \
  --softfloat runtime/softfloat_rt.s --print /home/sdark/t.s
# C 测试（自动 include runtime/include + 按需链接；双仿真器）
bash run_c.sh tests/c_libc.c /home/sdark/c_libc -O1
bash run_c.sh tests/c_malloc.c /home/sdark/c_malloc -O1
bash run_c.sh tests/c_printf.c /home/sdark/c_printf -O1
bash run_c.sh tests/c_math.c /home/sdark/c_math -O1
```

v0.10 测试（`-O1` 与 `-O0` 双仿真器一致，cycles）：
`c_libc` 318702/345487、`c_malloc` 673596/1118627、`c_printf` 1012556/1023069、
`c_math` 1144930/1196095（O1/O0，2026-12-19）。

## 工具链小修（v0.10）

- `vsa.py` 源码行注释剥离改为只认字符串外的 `#`/`;`（新增 `_strip_asm_comment`）。
  之前 `.asciz "%#x"` 会被按 `#` 截断成 `"%"`，导致任何含 `#`/`;` 的 C 字符串常量
  在汇编后损坏；修复后 `printf("%#x")` 等格式串正确。

## v0.10 / v0.11 工具链（APB 32 area + 8-bit SREG + 可编程预取微程序）

- **ISA 文档**：`../../VSA32-ISA-v0.10.md`（32 area / 8-bit SREG / 紧凑映射 / 延迟模型）、
  `../../VSA32-ISA-v0.11.md`（BAP/EAP + fapb 微程序，§13）。
- **APB 映射**：32 个 area（0..31），每 area 16×32-bit FIFO；AAU 配置在 SREG
  `64+4*area+k`（k=0 BASE, 1 STRIDE, 2 COUNT, 3 CTRL；area31 = 188..191），
  `AAU_STATUS[a]` 在 `192+a`（只读）；旧的 `64+8*area+k`（area 0..7）废弃。
  `MOVA/MOVA_SX/PFSTRM/PFEND` 的 area 为 5 bit；`SRRD/SRWR` 的 sreg 为 8 bit（0..255）。
  汇编名 `aau_baseN/aau_strideN/aau_countN/aau_ctrlN/aau_statusN`（N=0..31）解析到新编号。
- **`runtime/vsa.h`**：`vsa_srwr/vsa_srrd/vsa_pfstrm/vsa_pfend/vsa_mova/vsa_wait/vsa_rot`
  改为带 `"i"` 立即数约束的宏（`-O0` 下也可用，取代函数形参 alloca）；`vsa_pc` 等无变化。
  新增 `VSA_FAPB_*` 微程序构造宏（`VSA_FAPB_SET_R/PF/ADD_BASE/DJNZ/STOP/...`，展开为两个
  `uint32_t` 初始化元素）与 `vsa_bap(addr)`、`vsa_eap()` 内联封装。
- **可编程预取微程序（v0.11）**：微程序放普通内存（数据段），每条 8 字节
  `{imm32, opcode|aux<<8}`，最多 32 条、8 字节对齐；`BAP rs1` 启动（立即泵进到 FIFO
  满背压/STOP/错误），`EAP` 停止（保留 FIFO 中已有记录）；主流程仍用 `MOVA rd, area`
  取数。`.fapb` 数据指令见 spec §13.5；手写示例 `tests/test6_fapb.s`。
  引擎状态不映射 SREG；`AAU_STATUS` 的 busy/done 只反映固定 `PFSTRM` 流，微程序 PF 的
  对齐/宽度错误会置该 area 的 err 位。
- **测试**：`tests/c_prefetch4.c`（每循环最多 4 load/4 area、36 循环 area 回绕、
  2D 行/列内层循环、short+int 混合、area31+area9 手写同时活跃与 8-bit SREG 读写）、
  `tests/c_fapb.c`（微程序 2D 行预取、多 area、EAP 后重启；O1/O0）、
  `tests/test6_fapb.s`（`.fapb` 纯汇编 flat/--pack）、`tests/test8_fapb_explicit.vsa`（显式 bundle + `.fapb` 重定位）、`tests/test7_apb32.s`（高 area SREG 名称/并发）。
- **`--mem-stall N`**（两套仿真器统一，默认 0 = 与旧版完全一致）：每个含执行过 B 车道
  LOAD/STORE 的 bundle 额外 +N；`MOVA` 入口 FIFO 为空时 +N；后台 refill/微程序推进不计。
  详见 spec §12 与 `../bench/README.md` 的 A/B 数据。

## VSA32-128 窄包运行时（2026-12-20）

- `crt0_128.s`：由 `gen_crt0_128.py` 从 `crt0.s` 生成。差异：VWIN handler 两处 `EPC += 16`
  （256-bit 为 `+32`），并把 crt0 中 4 条超过 128 资源（B≤2/P≤1/X≤1）的手写 bundle 拆成
  依赖安全的连续 16B 包。256-bit 的 `crt0.s` 不变。
- `libc_rt_128/`、`softfloat_rt_128.s`：用 `VSA32_WIDTH=128 bash build_libc.sh` /
  `VSA32_WIDTH=128 bash build_softfloat.sh` 生成，与 256 的 `libc_rt/`、`softfloat_rt.s`
  并存不覆盖。
- 手动链接 128 时 `vsa_link.py` 的 `--stdio-float`/`--printf-float-stub` 必须指向
  `libc_rt_128/` 下的同名模块；`run_c.sh`/`run_bench.sh` 的 `VSA32_WIDTH=128` 路径已自动传入。
- 128 下的普通 C 测试/回归：`cd /home/sdark/cpu_project/tools/vsa && bash run_regress_128.sh`；
  汇编与 raw 测试：`bash run_test_128.sh`。
