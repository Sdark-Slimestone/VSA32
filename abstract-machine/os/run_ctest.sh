#!/bin/bash
# Build and run a C test with the minimal AM runtime (flat/nowin ABI).
# 默认只跑 C 仿真器；--both（或 BOTH=1）时加跑 Python 参考仿真器并核对
# 输出文本与 cycles。
# Usage: run_ctest.sh <test.c> [--both]
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
REPO_ROOT=$(cd "$HERE/../.." && pwd)
LLC=${LLC:-/home/sdark/llvm-build-vsa32/bin/llc}
VSA_SRC=${VSA_SRC:-/home/sdark/vsa32/tools}
EMU=${EMU:-/home/sdark/vsa32/emu/vsa32/vsa32}
TARG=${1:-}
[ -n "$TARG" ] || { echo "[ctest] usage: run_ctest.sh <test.c> [--both]"; exit 1; }
if [ ! -f "$TARG" ] && [ -f "$REPO_ROOT/$TARG" ]; then TARG="$REPO_ROOT/$TARG"; fi
if [ ! -f "$TARG" ] && [ -f "$HERE/$TARG" ]; then TARG="$HERE/$TARG"; fi
if [ ! -f "$TARG" ] && [ -f "$REPO_ROOT/am-kernels/tests/vsa32-tests/$TARG" ]; then TARG="$REPO_ROOT/am-kernels/tests/vsa32-tests/$TARG"; fi
[ -f "$TARG" ] || { echo "[ctest] source file not found: $1"; exit 1; }
T=$(cd "$(dirname "$TARG")" && pwd)/$(basename "$TARG")
NAME=$(basename "$T" .c)
WIDTH=${VSA32_WIDTH:-128}
if [ "$WIDTH" != "128" ]; then
  echo "[ctest] unsupported VSA32_WIDTH=$WIDTH (only 128)"; exit 1
fi
WIDTH_LLC="-vsa32-width=128"; WIDTH_ASM="--width 128"; WIDTH_EMU="--width 128"
BUILDROOT=$HERE/build128
B=$BUILDROOT/ctest_$NAME
mkdir -p "$B"
BOTH=${BOTH:-0}
if [ "${2:-}" = "--both" ] || [ "${2:-}" = "--sim" ] || [ "${1:-}" = "--both" ]; then BOTH=1; fi
CFLAGS="-O1 -I$VSA32_RUNTIME/include -I$HERE/../am/include -S -emit-llvm \
 -target riscv32-unknown-elf -march=rv32im -mabi=ilp32 -ffreestanding \
 -fno-builtin -fno-common -Wno-everything -DVSA32_PC_INC=16"
LLCFLAGS="-march=vsa32 -mcpu=generic -vsa32-nowin -verify-machineinstrs $WIDTH_LLC"

clang $CFLAGS "$T" -o "$B/t.ll"
"$LLC" $LLCFLAGS "$B/t.ll" -o "$B/t.s"
clang $CFLAGS "$HERE/../am/src/runtime.c" -o "$B/rt.ll"
"$LLC" $LLCFLAGS "$B/rt.ll" -o "$B/rt.s"
python3 "$HERE/oslink.py" "$B/all.s" \
  "$HERE/../am/src/crt0.s" "$HERE/../am/src/trap.s" "$B/rt.s" "$B/t.s"
python3 "$VSA_SRC/vsa.py" asm "$B/all.s" $WIDTH_ASM -o "$B/all.bin" --list > "$B/all.lst"
head -1 "$B/all.lst"

MAXC=${MAXCYCLES:-400000}
rc=0
"$EMU" $WIDTH_EMU "$B/all.bin" --max "$MAXC" > "$B/emu.log" 2>&1 || rc=$?
if [ "$rc" -ne 0 ]; then echo "[ctest] FAIL: C emulator error rc=$rc"; exit "$rc"; fi
sed -e 's/cycles=.*//' -e '/^\[INFO\]/d' "$B/emu.log" > "$B/emu.txt"
echo "[ctest] C emu: $(tr -d '\r\n' < "$B/emu.txt")"
grep -E 'cycles=' "$B/emu.log" || true
if ! grep -q "${EXPECT:-C_CSR_IRQ PASS}" "$B/emu.txt"; then
  echo "[ctest] FAIL: test did not pass"; exit 1
fi

if [ "$BOTH" = "1" ]; then
  ( cd "$VSA_SRC" && python3 vsa.py run "$B/all.bin" --max "$MAXC" $WIDTH_ASM > "$B/sim.log" 2>&1 ) || true
  sed -e 's/cycles=.*//' "$B/sim.log" > "$B/sim.txt"
  echo "[ctest] Py sim: $(tr -d '\r\n' < "$B/sim.txt")"
  grep -E 'cycles=' "$B/sim.log" || true
  if ! cmp -s "$B/emu.txt" "$B/sim.txt"; then
    echo "[ctest] FAIL: simulator output differs"; exit 1
  fi
  CE=$(sed -n 's/^cycles=\([0-9]*\).*/\1/p' "$B/emu.log" | head -1)
  CS=$(sed -n 's/^cycles=\([0-9]*\).*/\1/p' "$B/sim.log" | head -1)
  if [ "$CE" != "$CS" ]; then
    echo "[ctest] FAIL: cycles mismatch C=$CE Python=$CS"; exit 1
  fi
fi
echo "[ctest] PASS"
