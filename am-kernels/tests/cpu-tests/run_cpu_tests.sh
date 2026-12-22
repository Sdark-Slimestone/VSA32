#!/bin/bash
# VSA32 runner for the ysyx cpu-tests (am-kernels/tests/cpu-tests).
# Builds every tests/*.c with the VSA32 AM runtime (nowin ABI) and runs it
# on the C emulator; PASS requires exit=0 halted=1 error=0.
# Usage: run_cpu_tests.sh [--both]
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
H=${VSA32_HOME:-/home/sdark/vsa32}
AM=${VSA32_AM:-$H/abstract-machine/am}
RT=${VSA32_RUNTIME:-$H/abstract-machine/runtime}
TOOLS=${VSA32_TOOLS:-$H/tools}
LLC=${LLC:-/home/sdark/llvm-build-vsa32/bin/llc}
EMU=${EMU:-/home/sdark/vsa32/emu/vsa32/vsa32}
WIDTH=${VSA32_WIDTH:-128}
case "$WIDTH" in
  256) WIDTH_LLC=""; WIDTH_ASM=""; WIDTH_EMU=""; PCINC=32;;
  128) WIDTH_LLC="-vsa32-width=128"; WIDTH_ASM="--width 128"; WIDTH_EMU="--width 128"; PCINC=16;;
  *) echo "[cpu-tests] unsupported VSA32_WIDTH=$WIDTH"; exit 1;;
esac
BOTH=${BOTH:-0}
if [ "${1:-}" = "--both" ] || [ "${1:-}" = "--sim" ] || [ "${1:-}" = "--both" ]; then BOTH=1; fi
BUILD=${VSA32_BUILD:-$H/build}/cpu-tests-${WIDTH}
mkdir -p "$BUILD"
MAXC=${MAXCYCLES:-5000000}

CFLAGS="-O1 -I$RT/include -I$AM/include -I$HERE/include -S -emit-llvm \
 -target riscv32-unknown-elf -march=rv32im -mabi=ilp32 -ffreestanding \
 -fno-builtin -fno-common -Wno-everything -DVSA32_PC_INC=$PCINC"
LLCFLAGS="-march=vsa32 -mcpu=generic $WIDTH_LLC"
WIN_PAIR=${VSA32_WIN_PAIR:-1}
CRT0="$AM/src/crt0.s"
if [ "$WIDTH" = "128" ] && [ "$WIN_PAIR" != "0" ]; then
  LLCFLAGS="$LLCFLAGS -vsa32-winpair"
  CRT0="$H/abstract-machine/os/crt0_128_winpair_am.s"
  WIN_ASM="--win-pair"; WIN_EMU="--win-pair"
elif [ "$WIDTH" = "256" ] && [ "$WIN_PAIR" != "0" ]; then
  LLCFLAGS="$LLCFLAGS -vsa32-winpair"
  CRT0="$H/abstract-machine/os/crt0_256_winpair_am.s"
  WIN_ASM="--win-pair"; WIN_EMU="--win-pair"
else
  LLCFLAGS="$LLCFLAGS -vsa32-nowin"
  WIN_ASM=""; WIN_EMU=""
fi
clang $CFLAGS "$AM/src/runtime.c" -o "$BUILD/rt.ll"
"$LLC" $LLCFLAGS "$BUILD/rt.ll" -o "$BUILD/rt.s"
if [ -f "$RT/softfloat_rt.c" ]; then
  clang $CFLAGS "$RT/softfloat_rt.c" -o "$BUILD/sf.ll"
  "$LLC" $LLCFLAGS "$BUILD/sf.ll" -o "$BUILD/sf.s"
else
  : > "$BUILD/sf.s"
fi

pass=0; fail=0; failed=""
for src in "$HERE"/tests/*.c; do
  name=$(basename "$src" .c)
  tb="$BUILD/$name"; mkdir -p "$tb"
  if ! clang $CFLAGS "$src" -o "$tb/t.ll" 2> "$tb/cc.log" \
     || ! "$LLC" $LLCFLAGS "$tb/t.ll" -o "$tb/t.s" 2>> "$tb/cc.log"; then
    echo "[cpu-tests] FAIL $name (compile)"; cat "$tb/cc.log" | tail -5
    fail=$((fail+1)); failed="$failed $name"; continue
  fi
  python3 "$H/abstract-machine/os/oslink.py" "$tb/all.s" \
    "$CRT0" "$AM/src/trap.s" "$BUILD/rt.s" "$BUILD/sf.s" "$tb/t.s" > "$tb/link.log" 2>&1 || {
      echo "[cpu-tests] FAIL $name (link)"; tail -5 "$tb/link.log"; fail=$((fail+1)); failed="$failed $name"; continue; }
  if ! python3 "$TOOLS/vsa.py" asm "$tb/all.s" $WIDTH_ASM $WIN_ASM -o "$tb/all.bin" --list > "$tb/all.lst" 2> "$tb/asm.err"; then
    echo "[cpu-tests] FAIL $name (asm)"; tail -5 "$tb/asm.err"; fail=$((fail+1)); failed="$failed $name"; continue
  fi
  "$EMU" $WIDTH_EMU $WIN_EMU "$tb/all.bin" --max "$MAXC" > "$tb/emu.log" 2>&1 || true
  if grep -q "exit=0  halted=1  error=0" "$tb/emu.log"; then
    echo "[cpu-tests] PASS $name"
    pass=$((pass+1))
  else
    echo "[cpu-tests] FAIL $name"
    grep -E "cycles=|trap|ERROR" "$tb/emu.log" | tail -3
    fail=$((fail+1)); failed="$failed $name"
  fi
  if [ "$BOTH" = "1" ]; then
    ( cd "$TOOLS" && python3 vsa.py run "$tb/all.bin" --max "$MAXC" $WIDTH_ASM > "$tb/sim.log" 2>&1 ) || true
    if ! grep -q "exit=0  halted=True  error=False" "$tb/sim.log"; then
      echo "[cpu-tests] Python FAIL $name"; tail -3 "$tb/sim.log"; fail=$((fail+1)); failed="$failed ${name}(py)"
    fi
  fi
done
echo "[cpu-tests] result: PASS=$pass FAIL=$fail (width=$WIDTH)"
[ "$fail" = "0" ] || { echo "[cpu-tests] failed:$failed"; exit 1; }
echo "[cpu-tests] ALL PASS"
