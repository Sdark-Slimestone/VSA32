#!/bin/bash
# Rebuild runtime/softfloat_rt.s from softfloat_rt.c with the VSA32 toolchain.
# Local labels are prefixed with .Lsf_ so the runtime asm can be concatenated
# with a freshly compiled user program without label collisions.
set -e
R=$(cd "$(dirname "$0")" && pwd)
LLC=/home/sdark/llvm-build-vsa32/bin/llc
# 两种窗口调用方式的软浮点产物独立存放。
WIDTH=${VSA32_WIDTH:-128}
if [ "$WIDTH" = "128" ]; then
  if [ "${VSA32_WIN_PAIR:-1}" = 0 ]; then
    OUTFILE="$R/softfloat_rt_128.s"
    LLC_WIDTH="-vsa32-width=128 -vsa32-winpair=false"
  else
    OUTFILE="$R/softfloat_rt_128_winpair.s"
    LLC_WIDTH="-vsa32-width=128 -vsa32-winpair"
  fi
elif [ "$WIDTH" = "256" ]; then
  if [ "${VSA32_WIN_PAIR:-1}" = 0 ]; then
    OUTFILE="$R/softfloat_rt.s"
    LLC_WIDTH="-vsa32-width=256 -vsa32-nowin"
  else
    OUTFILE="$R/softfloat_rt_256_winpair.s"
    LLC_WIDTH="-vsa32-width=256 -vsa32-winpair"
  fi
else
  OUTFILE="$R/softfloat_rt.s"
  LLC_WIDTH=""
fi
# 可选隔离输出文件（A/B 对齐构建用，不覆盖默认产物）。
if [ -n "${VSA32_SOFTFLOAT_OUT:-}" ]; then
  OUTFILE="$VSA32_SOFTFLOAT_OUT"
  mkdir -p "$(dirname "$OUTFILE")"
fi
# 编译期目标内存档：默认 slow，与应用采用对齐开关（slow/fast/off/strict）；
# VSA32_PREFETCH_POLICY 优先于 VSA32_TARGET_MEM。
TARGET_MEM=${VSA32_TARGET_MEM:-off}
TARGET_MEM=${VSA32_PREFETCH_POLICY:-$TARGET_MEM}
case "$TARGET_MEM" in
  slow)   TARGET_MEM_FLAG="-vsa32-prefetch-policy=slow" ;;
  fast)   TARGET_MEM_FLAG="-vsa32-prefetch-policy=fast" ;;
  off)    TARGET_MEM_FLAG="-vsa32-prefetch-policy=off" ;;
  strict) TARGET_MEM_FLAG="-vsa32-prefetch-policy=strict" ;;
  *) echo "build_softfloat.sh: unknown VSA32_TARGET_MEM/VSA32_PREFETCH_POLICY=$TARGET_MEM" >&2; exit 1 ;;
esac
TMP=${TMPDIR:-/tmp}/sf_build.$$
mkdir -p "$TMP"
trap 'rm -rf "$TMP"' EXIT
clang -O2 -S -emit-llvm -target riscv32-unknown-elf -march=rv32im -mabi=ilp32 \
      -ffreestanding -fno-builtin -fno-common -fno-stack-protector \
      "$R/softfloat_rt.c" -o "$TMP/sf.ll"
"$LLC" -march=vsa32 -mcpu=generic $LLC_WIDTH $TARGET_MEM_FLAG "$TMP/sf.ll" -o "$TMP/sf_raw.s"
sed -e 's/\.L/.Lsf_/g' "$TMP/sf_raw.s" > "$TMP/sf_renamed.s"
# Rename internal (non-.globl) function/data symbols with an sf_ prefix so the
# runtime asm can be concatenated with any user program without collisions.
GLOBALS=$(grep -oE '^[[:space:]]*\.globl[[:space:]]+[A-Za-z_][A-Za-z0-9_]*' "$TMP/sf_renamed.s" | awk '{print $2}' | sort -u)
INTERNALS=$(grep -oE '^[A-Za-z_][A-Za-z0-9_]*:' "$TMP/sf_renamed.s" | sed 's/:$//' | sort -u)
for sym in $INTERNALS; do
  if echo "$GLOBALS" | grep -qx "$sym"; then continue; fi
  if [ "${sym#.Lsf_}" != "$sym" ]; then continue; fi
  sed -i -E "s/\\b${sym}\\b/sf_${sym}/g" "$TMP/sf_renamed.s"
done
mv "$TMP/sf_renamed.s" "$OUTFILE"
echo "built $OUTFILE ($(wc -l < "$OUTFILE") lines)"
echo "--- defined globals ---"
grep -oE '^__[A-Za-z0-9_]+:|^fmodf:|^fmod:' "$OUTFILE" | sed 's/:$//' | sort | tr '\n' ' '
echo
echo "--- call targets ---"
grep -oE 'jal r15, [A-Za-z_][A-Za-z0-9_]*' "$OUTFILE" | awk '{print $3}' | sort | uniq -c | sort -k2
