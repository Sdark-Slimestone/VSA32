#!/bin/bash
# Rebuild runtime/libc_rt/*.s from runtime/libc/*.c with the VSA32 toolchain.
# The generated .s files are committed; vsa_link.py localises their internal
# labels and pulls them in on demand (runtime/include has the headers).
set -e
R=$(cd "$(dirname "$0")" && pwd)
LLC=${LLC:-/home/sdark/llvm-build-vsa32/bin/llc}
# 同包和独占切窗的库分别生成，不覆盖对照库。
WIDTH=${VSA32_WIDTH:-128}
if [ "$WIDTH" = "128" ]; then
  if [ "${VSA32_WIN_PAIR:-1}" = 0 ]; then
    OUTDIR="$R/libc_rt_128"
    LLC_WIDTH="-vsa32-width=128 -vsa32-winpair=false"
  else
    OUTDIR="$R/libc_rt_128_winpair"
    LLC_WIDTH="-vsa32-width=128 -vsa32-winpair"
  fi
elif [ "$WIDTH" = "256" ]; then
  if [ "${VSA32_WIN_PAIR:-1}" = 0 ]; then
    OUTDIR="$R/libc_rt"
    LLC_WIDTH="-vsa32-width=256 -vsa32-nowin"
  else
    OUTDIR="$R/libc_rt_256_winpair"
    LLC_WIDTH="-vsa32-width=256 -vsa32-winpair"
  fi
else
  OUTDIR="$R/libc_rt"
  LLC_WIDTH=""
fi
# 可选隔离输出目录（A/B 对齐构建用，不覆盖默认预编译库）。
if [ -n "${VSA32_LIBC_OUT:-}" ]; then
  OUTDIR="$VSA32_LIBC_OUT"
fi
# 编译期目标内存档（与仿真器运行期参数独立）：
#   默认 slow -> 运行库与应用同用 -vsa32-prefetch-policy=slow；
#   VSA32_TARGET_MEM=fast|off|strict 或 VSA32_PREFETCH_POLICY 可回退/切换，
#   保证应用/运行库开关对齐。
TARGET_MEM=${VSA32_TARGET_MEM:-off}
TARGET_MEM=${VSA32_PREFETCH_POLICY:-$TARGET_MEM}
case "$TARGET_MEM" in
  slow)   TARGET_MEM_FLAG="-vsa32-prefetch-policy=slow" ;;
  fast)   TARGET_MEM_FLAG="-vsa32-prefetch-policy=fast" ;;
  off)    TARGET_MEM_FLAG="-vsa32-prefetch-policy=off" ;;
  strict) TARGET_MEM_FLAG="-vsa32-prefetch-policy=strict" ;;
  *) echo "build_libc.sh: unknown VSA32_TARGET_MEM/VSA32_PREFETCH_POLICY=$TARGET_MEM" >&2; exit 1 ;;
esac
TMP=${TMPDIR:-/tmp}/vsa_libc_build.$$
mkdir -p "$TMP" "$OUTDIR"
trap 'rm -rf "$TMP"' EXIT

MODS="ctype string stdlib malloc stdio stdio_float stdio_float_stub assert errno math time"

# 预编译 libc_rt 默认与普通编译一致开启 if-conversion / 谓词逻辑 / 布尔树降级；
# VSA32_DISABLE_IFCOV=1（或 VSA32_DISABLE_PREDLOGIC=1）及 LLC 的 disable 开关可回退对照。
for m in $MODS; do
  clang -O2 -I"$R/include" -S -emit-llvm -target riscv32-unknown-elf \
        -march=rv32im -mabi=ilp32 -ffreestanding -fno-builtin -fno-common \
        -fno-stack-protector "$R/libc/$m.c" -o "$TMP/$m.ll"
  VSA32_DISABLE_IFCOV=${VSA32_DISABLE_IFCOV:-0} \
    "$LLC" -march=vsa32 -mcpu=generic $LLC_WIDTH $TARGET_MEM_FLAG "$TMP/$m.ll" -o "$TMP/$m.s"
  cp "$TMP/$m.s" "$OUTDIR/$m.s"
  echo "built $OUTDIR/$m.s ($(wc -l < "$OUTDIR/$m.s") lines)"
done

echo
echo "--- exported (globl) symbols per module ---"
for m in $MODS; do
  syms=$(grep -oE '^[[:space:]]*\.globl[[:space:]]+[A-Za-z_][A-Za-z0-9_]*' "$OUTDIR/$m.s" | awk '{print $2}' | sort -u | tr '\n' ' ')
  echo "$m: $syms"
done
echo
echo "--- undefined references per module (jal targets not defined locally) ---"
for m in $MODS; do
  defined=$(grep -oE '^[A-Za-z_.][A-Za-z0-9_.$]*:' "$OUTDIR/$m.s" | sed 's/:$//' | sort -u)
  calls=$(grep -oE 'jal r15, [A-Za-z_][A-Za-z0-9_]*' "$OUTDIR/$m.s" | awk '{print $3}' | sort -u)
  for c in $calls; do
    if ! echo "$defined" | grep -qx "$c"; then
      echo "$m: $c"
    fi
  done
done
