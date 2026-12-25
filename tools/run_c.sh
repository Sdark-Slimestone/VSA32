#!/bin/bash
# C -> LLVM IR -> llc (explicit bundles) -> vsa.py asm -> bin -> run
# 默认只跑 C 仿真器（快）；--both / --sim 或 BOTH=1 时额外跑 Python 参考
# 仿真器并核对 cycles/exit 一致。
# 用法: run_c.sh <src.c> [out_prefix] [opt] [--both]
set -e
VSA32_BUILD=${VSA32_BUILD:-/home/sdark/vsa32/build}
mkdir -p "$VSA32_BUILD"
LLC=/home/sdark/llvm-build-vsa32/bin/llc
VSA32_RUNTIME=${VSA32_RUNTIME:-/home/sdark/vsa32/abstract-machine/runtime}
VSA32_TOOLS=${VSA32_TOOLS:-/home/sdark/vsa32/tools}
EMU=${VSA32_EMU:-/home/sdark/vsa32/emu/vsa32/vsa32}
# 默认使用当前目标及同包启动代码，VSA32_WIN_PAIR=0 切回独占包。
WIDTH=${VSA32_WIDTH:-128}
if [ "$WIDTH" != "128" ]; then
  echo "run_c.sh: unsupported VSA32_WIDTH=$WIDTH (only 128)" >&2
  exit 1
fi
LLC_WIDTH="-vsa32-width=128"; VSA_WIDTH="--width 128"; EMU_WIDTH="--width 128"
CRT0="$VSA32_RUNTIME/crt0_128.s"
LIBC_DEF="$VSA32_RUNTIME/libc_rt_128"; SF_DEF="$VSA32_RUNTIME/softfloat_rt_128.s"
if [ "${VSA32_WIN_PAIR:-1}" = 0 ]; then
  LLC_WIDTH="$LLC_WIDTH -vsa32-winpair=false"
  VSA_WIDTH="$VSA_WIDTH --no-win-pair"
  EMU_WIDTH="$EMU_WIDTH --no-win-pair"
else
  CRT0="$VSA32_RUNTIME/crt0_128_winpair.s"
  LIBC_DEF="$VSA32_RUNTIME/libc_rt_128_winpair"
  SF_DEF="$VSA32_RUNTIME/softfloat_rt_128_winpair.s"
  LLC_WIDTH="$LLC_WIDTH -vsa32-winpair"
  VSA_WIDTH="$VSA_WIDTH --win-pair"
  EMU_WIDTH="$EMU_WIDTH --win-pair"
fi
LIBC_RT=${LIBC_RT:-$LIBC_DEF}
SOFTFLOAT=${SOFTFLOAT_RT:-$SF_DEF}
SRC=$1
OUT=${2:-$VSA32_BUILD/cprog}
OPT=${3:--O1}
MODE=${4:-}
LLC_EXTRA=${LLC_EXTRA:-}
CFLAGS_EXTRA=${CFLAGS_EXTRA:-}
# 编译期目标内存档（与仿真器运行期 --mem-profile 独立）：默认 slow 自动启用
# 全部通过安全检查的异步预取候选；VSA32_TARGET_MEM=fast|off|strict 或
# VSA32_PREFETCH_POLICY 可回退/切换。
TARGET_MEM=${VSA32_TARGET_MEM:-off}
TARGET_MEM=${VSA32_PREFETCH_POLICY:-$TARGET_MEM}
case "$TARGET_MEM" in
  slow)   TARGET_MEM_FLAG="-vsa32-prefetch-policy=slow" ;;
  fast)   TARGET_MEM_FLAG="-vsa32-prefetch-policy=fast" ;;
  off)    TARGET_MEM_FLAG="-vsa32-prefetch-policy=off" ;;
  strict) TARGET_MEM_FLAG="-vsa32-prefetch-policy=strict" ;;
  *) echo "run_c.sh: unknown VSA32_TARGET_MEM/VSA32_PREFETCH_POLICY=$TARGET_MEM (use fast|slow|off|strict)" >&2; exit 1 ;;
esac
if [ -n "$TARGET_MEM_FLAG" ]; then
  case " $LLC_EXTRA " in
    *" -vsa32-prefetch-policy="*) ;;
    *) LLC_EXTRA="$LLC_EXTRA $TARGET_MEM_FLAG" ;;
  esac
fi
BOTH=0
if [ "$MODE" = "--both" ] || [ "$MODE" = "--sim" ] || [ "${BOTH:-0}" = "1" ]; then
  BOTH=1
fi
if [ "$NVBOARD" = "1" ]; then
  BOTH=0  # NVBoard device path is implemented by the C emulator only
fi
MAXC=${VSA_MAX_CYCLES:-10000000}
NVBOARD=${VSA32_NVBOARD:-0}
SRCDIR=$(cd "$(dirname "$SRC")" && pwd)
cp "$SRC" "$VSA32_BUILD/t.c"
clang $OPT $CFLAGS_EXTRA -I"$SRCDIR" -I"$VSA32_RUNTIME/include" -I"$VSA32_RUNTIME" -S -emit-llvm -target riscv32-unknown-elf -march=rv32im -mabi=ilp32 \
      -ffreestanding -fno-builtin "$VSA32_BUILD/t.c" -o "$VSA32_BUILD/t.ll"
"$LLC" -march=vsa32 -mcpu=generic $LLC_EXTRA $LLC_WIDTH "$VSA32_BUILD/t.ll" -o "$VSA32_BUILD/t.s"
echo "=== asm ==="
cat $VSA32_BUILD/t.s
echo "=== run ==="
# 按需链接：扫描程序汇编引用的未定义符号，从 runtime/libc_rt/*.s 和
# runtime/softfloat_rt.s 里取最小闭包（模块内部标签自动改成私有名）。
python3 "$VSA32_RUNTIME/vsa_link.py" --modules-dir "$LIBC_RT" \
  --stdio-float "$LIBC_RT/stdio_float.s" \
  --printf-float-stub "$LIBC_RT/stdio_float_stub.s" \
  --softfloat "$SOFTFLOAT" --out "$OUT.rt.s" --print $VSA32_BUILD/t.s
cat "$CRT0" "$OUT.rt.s" $VSA32_BUILD/t.s > "$OUT.s"
cd "$VSA32_TOOLS"
python3 vsa.py asm "$OUT.s" -o "$OUT.bin" $VSA_WIDTH --list > "$OUT.lst"
head -1 "$OUT.lst"
echo "=== output binary: ${OUT}.bin ==="
if [ "${VSA32_NO_RUN:-0}" = "1" ]; then
  echo "=== compile only (VSA32_NO_RUN=1) ==="
  exit 0
fi
if [ "$BOTH" = "1" ]; then
  set +e
  "$EMU" $EMU_WIDTH "$OUT.bin" --max "$MAXC" > "$OUT.emu.log" 2>&1
  RC_EMU=$?
  python3 vsa.py run "$OUT.bin" --max "$MAXC" $VSA_WIDTH > "$OUT.sim.log" 2>&1
  RC_SIM=$?
  set -e
  grep -v '^\[INFO\]' "$OUT.emu.log"
  cat "$OUT.sim.log"
  if [ "$RC_EMU" != "$RC_SIM" ]; then
    echo "run_c.sh: FAIL C emu rc=$RC_EMU vs Python sim rc=$RC_SIM"
    exit 1
  fi
  CE=$(sed -n 's/^cycles=\([0-9]*\).*/\1/p' "$OUT.emu.log" | head -1)
  CS=$(sed -n 's/^cycles=\([0-9]*\).*/\1/p' "$OUT.sim.log" | head -1)
  if [ "$CE" != "$CS" ]; then
    echo "run_c.sh: FAIL cycles mismatch C=$CE Python=$CS"
    exit 1
  fi
  if ! grep -q 'exit=0  halted=1  error=0' "$OUT.emu.log"; then
    echo "run_c.sh: FAIL program did not halt cleanly (hit --max or error)"
    exit 1
  fi
  exit "$RC_EMU"
else
  if [ "$NVBOARD" = "1" ]; then
    if [ -n "${VSA_MAX_CYCLES:-}" ]; then
      "$EMU" $EMU_WIDTH "$OUT.bin" --nvboard --max "$MAXC"
    else
      "$EMU" $EMU_WIDTH "$OUT.bin" --nvboard
    fi
  else
    set +e
    "$EMU" $EMU_WIDTH "$OUT.bin" --max "$MAXC" > "$OUT.run.log" 2>&1
    rc=$?
    set -e
    cat "$OUT.run.log"
    if [ "$rc" -ne 0 ]; then exit "$rc"; fi
    if ! grep -q 'exit=0  halted=1  error=0' "$OUT.run.log"; then
      echo "run_c.sh: FAIL program did not halt cleanly within --max $MAXC" >&2
      exit 2
    fi
  fi
fi
