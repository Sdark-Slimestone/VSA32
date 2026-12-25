#!/bin/bash
# Build and run yield-os on the VSA32 toolchain (flat/nowin ABI).
#   clang -> llc (-vsa32-nowin) -> oslink.py -> vsa.py asm -> C emu
#   默认只跑 C 仿真器；--both（或 BOTH=1）时加跑 Python 参考仿真器并
#   比较两者 UART 文本输出。可选 --input FILE 透传给两套仿真器
#   （yield-os 不读取 UART RX，输出不受影响；用于统一脚本接口）。
# Expected: alternating 'B'/'A' from the two kernel threads (original yield-os
# output), exit via cycle limit (the kernel never exits).
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
REPO_ROOT=$(cd "$HERE/../.." && pwd)
LLC=${LLC:-/home/sdark/llvm-build-vsa32/bin/llc}
VSA_SRC=${VSA_SRC:-/home/sdark/vsa32/tools}
EMU=${EMU:-/home/sdark/vsa32/emu/vsa32/vsa32}
YOS_SRC=${YOS_SRC:-/home/sdark/ysyx-workbench/am-kernels/kernels/yield-os/yield-os.c}
WIDTH=${VSA32_WIDTH:-128}
if [ "$WIDTH" != "128" ]; then
  echo "[yieldos] unsupported VSA32_WIDTH=$WIDTH (only 128)"; exit 1
fi
WIDTH_LLC="-vsa32-width=128"; WIDTH_ASM="--width 128"; WIDTH_EMU="--width 128"
BUILD=$HERE/build128/yieldos
mkdir -p "$BUILD"
BOTH=${BOTH:-0}
INPUT=""
while [ $# -gt 0 ]; do
  case "$1" in
    --both|--sim) BOTH=1 ;;
    --input) shift; INPUT=${1:-}; if [ -z "$INPUT" ]; then echo "[yieldos] --input needs a file"; exit 1; fi ;;
    --input=*) INPUT=${1#--input=} ;;
    *) echo "[yieldos] unknown option: $1"; exit 1 ;;
  esac
  shift
done
if [ ! -f "$YOS_SRC" ] && [ -f "$REPO_ROOT/$YOS_SRC" ]; then YOS_SRC="$REPO_ROOT/$YOS_SRC"; fi
if [ ! -f "$YOS_SRC" ] && [ -f "$REPO_ROOT/am-kernels/kernels/yield-os/$YOS_SRC" ]; then YOS_SRC="$REPO_ROOT/am-kernels/kernels/yield-os/$YOS_SRC"; fi
if [ -n "$INPUT" ]; then
  if [ ! -f "$INPUT" ] && [ -f "$REPO_ROOT/$INPUT" ]; then INPUT="$REPO_ROOT/$INPUT"; fi
  INPUT=$(cd "$(dirname "$INPUT")" && pwd)/$(basename "$INPUT")
fi
CFLAGS="-O1 -I$HERE/../am/include -S -emit-llvm -target riscv32-unknown-elf -march=rv32im -mabi=ilp32 -ffreestanding -fno-builtin -fno-common -Wno-everything -DVSA32_PC_INC=16"
LLCFLAGS="-march=vsa32 -mcpu=generic -vsa32-nowin -verify-machineinstrs $WIDTH_LLC"

echo "[yieldos] compile C -> LLVM IR -> VSA32 asm"
clang $CFLAGS "$YOS_SRC" -o "$BUILD/yield-os.ll"
"$LLC" $LLCFLAGS "$BUILD/yield-os.ll" -o "$BUILD/yield-os.s"
clang $CFLAGS "$HERE/../am/src/runtime.c" -o "$BUILD/runtime.ll"
"$LLC" $LLCFLAGS "$BUILD/runtime.ll" -o "$BUILD/runtime.s"

echo "[yieldos] link (concat + localize) + assemble"
python3 "$HERE/oslink.py" "$BUILD/all.s" \
  "$HERE/../am/src/crt0.s" "$HERE/../am/src/trap.s" "$BUILD/runtime.s" "$BUILD/yield-os.s"
python3 "$VSA_SRC/vsa.py" asm "$BUILD/all.s" $WIDTH_ASM -o "$BUILD/all.bin" --list > "$BUILD/all.lst"
head -1 "$BUILD/all.lst"

MAXCYCLES=${MAXCYCLES:-2200000}
EMU_ARGS=(--max "$MAXCYCLES")
if [ -n "$INPUT" ]; then EMU_ARGS+=(--input "$INPUT"); fi
echo "[yieldos] run (C emulator, max=$MAXCYCLES${INPUT:+, input=$INPUT})"
rc=0
"$EMU" $WIDTH_EMU "$BUILD/all.bin" "${EMU_ARGS[@]}" > "$BUILD/emu.log" 2>&1 || rc=$?
if [ "$rc" -ne 0 ]; then echo "[yieldos] FAIL: C emulator error rc=$rc"; exit "$rc"; fi
sed -e 's/cycles=.*//' -e '/^\[INFO\]/d' "$BUILD/emu.log" > "$BUILD/emu.txt"
echo "[yieldos] C emu output: $(tr -d '\n' < "$BUILD/emu.txt")"
grep -E 'cycles=' "$BUILD/emu.log" || true
if ! grep -Eq '(AB){2}' "$BUILD/emu.txt"; then
  echo "[yieldos] FAIL: expected alternating ABAB output"; exit 1
fi

if [ "$BOTH" = "1" ]; then
  echo "[yieldos] run (Python simulator, max=$MAXCYCLES${INPUT:+, input=$INPUT})"
  ( cd "$VSA_SRC" && python3 vsa.py run "$BUILD/all.bin" $WIDTH_ASM "${EMU_ARGS[@]}" > "$BUILD/sim.log" 2>&1 ) || true
  sed -e 's/cycles=.*//' "$BUILD/sim.log" > "$BUILD/sim.txt"
  echo "[yieldos] Py sim output: $(tr -d '\n' < "$BUILD/sim.txt")"
  grep -E 'cycles=' "$BUILD/sim.log" || true
  if ! cmp -s "$BUILD/emu.txt" "$BUILD/sim.txt"; then
    echo "[yieldos] FAIL: simulator text output differs"; exit 1
  fi
  echo "[yieldos] Python reference sim matches C emu"
fi
echo "[yieldos] PASS"
