#!/bin/bash
# Build/run an AM kernel (por: hello, typing-game, snake) on VSA32-128.
# Default ABI: winpair, EXCEPT the multi-task kernels yield-os/thread-os which
# are forced to nowin (flat calling convention): their context switches rely on
# a fixed register layout, so they ignore VSA32_WIN_PAIR / VSA32_KERNEL_WIN_PAIR.
# Set VSA32_MT_WIN_PAIR=1 to force those two back to winpair for testing.
# All other kernels default to winpair; override with VSA32_WIN_PAIR=0|1
# (0 = flat/nowin).
# usage: run_kernel.sh <name> [--nvboard] [--max N]
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
H=${VSA32_HOME:-/home/sdark/vsa32}
AM=$H/abstract-machine/am
RT=$H/abstract-machine/runtime
TOOLS=$H/tools
OS=$H/abstract-machine/os
LLC=${LLC:-/home/sdark/llvm-build-vsa32/bin/llc}
EMU=${EMU:-/home/sdark/vsa32/emu/vsa32/vsa32}
NAME=${1:-hello}; shift || true
MAINARGS=${MAINARGS:-$NAME}
DIR=$HERE/$NAME
[ -d "$DIR" ] || { echo "unknown kernel: $NAME (see am-kernels/kernels/)"; exit 1; }
BUILD=${VSA32_BUILD:-$H/build}/kernel_${NAME}
mkdir -p "$BUILD/s"
NVBOARD=0; MAXC=20000000
while [ $# -gt 0 ]; do
  case "$1" in
    --nvboard) NVBOARD=1;;
    --max) shift; MAXC=${1:-20000000};;
    *) echo "unknown arg: $1"; exit 1;;
  esac
  shift
done
OPT=${OPT:--O1}
CFLAGS="$OPT -I$AM/include -I$RT/include -I$DIR -I$DIR/include -I$DIR/src -S -emit-llvm -target riscv32-unknown-elf -march=rv32im -mabi=ilp32 -ffreestanding -fno-builtin -fno-common -Wno-everything -include limits.h -DVSA32_PC_INC=16 -DVSA_FCEUX_REALTIME"
MT_WIN_PAIR=${VSA32_MT_WIN_PAIR:-0}
case "$NAME" in
  yield-os|thread-os)
    # multi-task kernels: fixed nowin (flat ABI) unless explicitly overridden
    if [ "$MT_WIN_PAIR" = "1" ]; then WIN_PAIR=1; else WIN_PAIR=0; fi
    ;;
  *)
    WIN_PAIR=${VSA32_WIN_PAIR:-1}
    ;;
esac
echo "[kernel] ABI: $([ "$WIN_PAIR" = "0" ] && echo nowin || echo winpair)"
if [ "$WIN_PAIR" != "0" ]; then
  LLCFLAGS="-march=vsa32 -mcpu=generic -vsa32-width=128 -vsa32-winpair"
  CRT0="$OS/crt0_128_winpair_am.s"
  WIN_ASM="--win-pair"; WIN_EMU="--win-pair"
else
  LLCFLAGS="-march=vsa32 -mcpu=generic -vsa32-width=128 -vsa32-nowin"
  CRT0="$AM/src/crt0.s"
  WIN_ASM=""; WIN_EMU=""
fi
conc=""
add_c() {
  local src=$1 tag=$2; shift 2
  case "$src" in
    *.cpp) clang++ $CFLAGS -fno-exceptions -fno-rtti "$@" "$src" -o "$BUILD/s/$tag.ll" ;;
    *) clang $CFLAGS "$@" "$src" -o "$BUILD/s/$tag.ll" ;;
  esac
  "$LLC" $LLCFLAGS "$BUILD/s/$tag.ll" -o "$BUILD/s/$tag.s"
  conc="$conc $BUILD/s/$tag.s"
}
# support runtime
clang $CFLAGS -DVSA32_MAINARGS="\"$MAINARGS\"" "$AM/src/runtime.c" -o "$BUILD/s/runtime.ll"
"$LLC" $LLCFLAGS "$BUILD/s/runtime.ll" -o "$BUILD/s/runtime.s"; conc="$conc $BUILD/s/runtime.s"
for spec in "softfloat_rt.c:softfloat" "libc/malloc.c:malloc" "libc/math.c:math" "libc/stdlib.c:stdlib" "libc/errno.c:errno"; do
  f=${spec%%:*}; t=${spec##*:}
  add_c "$RT/$f" "$t"
done
# kernel sources (recursive; .c and .cpp; optional include/src dirs)
while IFS= read -r src; do
  tag=$(echo "${src#$DIR/}" | tr '/.' '__')
  case "$src" in
    *.S|*.s)
      clang -E -x assembler-with-cpp -I"$DIR" -I"$DIR/include" -I"$DIR/src" "$src" -o "$BUILD/s/$tag.s" || exit 1
      conc="$conc $BUILD/s/$tag.s"
      ;;
    *) add_c "$src" "$tag" ;;
  esac
done < <(find "$DIR" -type f \( -name '*.c' -o -name '*.cpp' -o -name '*.S' -o -name '*.s' \) | sort)
python3 "$OS/oslink.py" "$BUILD/all.s" \
  "$CRT0" "$AM/src/trap.s" $conc > "$BUILD/link.log" 2>&1 || { tail -10 "$BUILD/link.log"; exit 1; }
python3 "$TOOLS/vsa.py" asm "$BUILD/all.s" -o "$BUILD/all.bin" --width 128 $WIN_ASM --list > "$BUILD/all.lst" 2> "$BUILD/asm.err" || { tail -10 "$BUILD/asm.err"; exit 1; }
echo "[kernel] built $BUILD/all.bin ($(head -1 "$BUILD/all.lst"))"
if [ "$NVBOARD" = "1" ]; then
  exec "$EMU" --width 128 $WIN_EMU --nvboard "$BUILD/all.bin"
else
  "$EMU" --width 128 $WIN_EMU --max "$MAXC" "$BUILD/all.bin" || true
fi
