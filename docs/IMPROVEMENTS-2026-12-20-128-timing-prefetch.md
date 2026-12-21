# VSA32-128 时序仿真 / 分支预测 / 预取效率评估（最终复测）

> 项目唯一交接文档是工作区 `vliw/HANDOVER.md`（同步到 WSL `VSA32-128-交接文档.md`），
> 本文件只保留本轮时序/预取评估的要点与复现入口。项目只维护 128 位版本。

## 1. 交付

- **可选时序模型**（`--timing` / `VSA32_TIMING=1`，默认关闭；默认一包一拍不变）：
  - 5/6 级流水线间距模型：每包基础 1 拍 + 占用/记分板/端口停顿 + 清空；
    分支在 EX（默认）或 MEM 解析，清空 2/3/3/4 拍（5 级 EX / 5 级 MEM / 6 级 EX / 6 级 MEM）；
    可选 `--pipe-fill` 计初始 pipe 拍填充；`--wb-ports N` 限制每拍 GPR 写回端口数
    （默认 0 不限制；2 时 3/4 写回包多 1 拍，统计 `wb`）。
  - 内存延迟（默认 `ysyx`：if=1、load=48、store=36；`sram` 1/1/1；`psram` 48/48/36；`flash` 140/48/36）。
    依据 ysyxSoC RTL：PSRAM_READER 22 SCK×2 + 桥 ≈48；PSRAM_WRITER 16 SCK×2 + 桥 ≈36；
    flash XIP 64-bit 帧 128 拍 + 状态机开销取 140；片上 SRAM/命中 1 拍。
  - 预取引擎独立计时：FIFO 元素带可用时间；`--pf-engine pipelined|serial`；
    `--pf-port shared|separate`（共享端口下主核优先、预取只用空闲周期）；MOVA 等待 FIFO 元素。
  - 分支预测：锦标赛（gshare/局部/静态）+ BTB 128 + RAS 16 + IBTB 16 + 循环计数器
    （默认 4 项直接映射；`--lc-entries`）；`--branch-model ideal|static|real|calibrated`。
    calibrated 用双向确定性校准（高于目标注入错、低于目标 oracle 修正）使分类别累计正确数
    = floor(n×参考目标率)。C 仿真器与 Python 参考仿真器逐字段一致。
- **预取放宽**（opt-in `-vsa32-prefetch-relaxed`，默认关闭）：展开后非零偏移/多流（≤8）、
  多数组、2D 内层、通用归纳变量与 trip 合成、guarded ALU、guarded load 保留、读数组写别处、
  同址 RMW（步长≥访问宽度）、32 area 轮转。新增 `vsa/tests/c_prefetch_relaxed.c` 与 `timing/run_prefetch_tests.sh`。
- 脚本在 `timing/`：`run_timing_tests.sh`、`run_prefetch_tests.sh`、`run_branch_eval.sh`、
  `run_timing_ab.sh`、`run_prefetch_eval.sh`、`check_c_py_128.sh`；结果在 `timing/results/`。

## 2. 关键结果（当前最终默认构建：CoreMark 334526 / Dhrystone 656903 / MicroBench 384766）

- C/Python 时序一致（ysyx 默认 + real，三 bench）：**3196492 / 5987575 / 2511128** 完全一致。
- `real` 分支方向（sram，lc=4）：CoreMark 89.67%、Dhrystone 87.23%、MicroBench 89.80%
  （参考 88.47/96.44/90.10）；循环计数器（lc4 vs 0）方向 +1.73/+1.80/+0.53pp，
  周期 −0.42%/−0.50%/−0.17%。
- `calibrated` 分类别率匹配参考表（bcc 88.47/96.44/90.10%；返回方向 95.01/75.22/94.13%；
  返回目标 71.72/74.16/79.49%）；real 返回目标准确率偏乐观（按序模型限制）。
- 5/6 级 + 解析级（sram，calibrated）：清空 2/3/3/4 拍；`--pipe-fill` +5 拍；
  `--wb-ports 2` 对三基准 +333/+0/+172 拍（wb=1074/2/508）。
- 预取 relaxed A/B（real、shared、pipelined）：
  - 简单模型：CoreMark 334526→401162（+19.92%）、MicroBench 384766→390796（+1.57%）、
    Dhrystone 不变。
  - ysyx 时序：CoreMark 3196492→3157630（−1.22%）、MicroBench 2511128→2517794（+0.27%）、
    Dhrystone 不变。触发函数：CoreMark matrix_* 6 个函数（101 PFSTRM，7164 MOVA，32 area）；
    MicroBench suffixArray/N_puzzle/bench_fib_run（88 PFSTRM，920 MOVA）；Dhrystone 0。
  - 延迟扫描：CoreMark load≥32 拍回本（L=32 −0.51%、L=48 −1.07%、L=64 −1.29%；L≤16 变差）；
    MicroBench 全程略差（+0.20%~+1.07%）；Dhrystone 全 0。
  - legacy `--mem-stall`：N=16 CoreMark −1.78%、MicroBench −0.47%；N=0 时 +19.92%/+1.57%。

## 3. 验证

- 128 默认：`run_test_128.sh` ALL PASS；`verify_all_128.sh` FAIL=0；`run_regress_128.sh` ALL PASS；
  `run_all_bench.sh` 334526/656903/384766；`simcheck_128.sh` 双仿真一致；
  OS 128（yieldos ABABA / RT-Thread banner+msh / 交互 shell）PASS。
- `run_timing_tests.sh` 10 项 PASS；`run_prefetch_tests.sh` PASS；
  `check_c_py_128.sh` 三 bench C/Python 时序一致；预取开启后 CoreMark/MicroBench 也一致
  （`PFX=bench128pf_ BENCHES="coremark microbench"`，3157630/2517794）。
- 明细日志/CSV 在 `timing/results/`（`*_v3.*`）。
