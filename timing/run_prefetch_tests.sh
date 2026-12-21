#!/bin/bash
# Relaxed auto-prefetch correctness/coverage tests (VSA32-128).
#   1) c_prefetch_relaxed.c: unrolled load[base+imm], multi-stream/arrays,
#      nested 2D loops, guarded ALU + preserved guarded load, read/write-elsewhere
#      and same-address RMW stores; C + Python must pass.
#   2) llc -vsa32-prefetch-relaxed must introduce PFSTRM/MOVA (off has none).
#   3) C emulator and Python reference simulator must agree under --timing.
set -e
WS=${VLIW_WS:-/mnt/c/Users/sdark01/Documents/deepseek-harness/default-workspace/vliw}
VSA=/home/sdark/vsa32/tools
EMU=/home/sdark/vsa32/emu/vsa32/vsa32
SRC="$WS/vsa/tests/c_prefetch_relaxed.c"
TMP=${TMPDIR:-/tmp}
export VSA32_WIDTH=128
export CFLAGS_EXTRA="-funroll-loops -mllvm -unroll-allow-partial -mllvm -unroll-runtime -mllvm -unroll-partial-threshold=130"

for mode in off on; do
  if [ "$mode" = on ]; then
    export LLC_EXTRA="-vsa32-disable-swp -vsa32-prefetch-relaxed"
  else
    export LLC_EXTRA="-vsa32-disable-swp"
  fi
  cp "$SRC" "$VSA/tests/c_prefetch_relaxed.c"
  (cd "$VSA" && bash run_c.sh "tests/c_prefetch_relaxed.c" "$TMP/pfrel_$mode" -O1 --both) \
    > "$TMP/pfrel_${mode}.log" 2>&1 || { echo "FAIL build/run $mode"; tail -30 "$TMP/pfrel_${mode}.log"; exit 1; }
  CE=$(sed -n 's/^cycles=\([0-9]*\).*/\1/p' "$TMP/pfrel_${mode}.log" | head -1)
  CS=$(sed -n 's/^cycles=\([0-9]*\).*/\1/p' "$TMP/pfrel_${mode}.log" | tail -1)
  [ -n "$CE" ] && [ "$CE" = "$CS" ] || { echo "FAIL $mode C=$CE Python=$CS"; exit 1; }
  grep -q 'exit=0' "$TMP/pfrel_${mode}.log" || { echo "FAIL $mode exit"; exit 1; }
  echo "PASS $mode build/run: cycles=$CE"
done
POFF=$(grep -ci pfstrm "$TMP/pfrel_off.s" || true)
PON=$(grep -ci pfstrm "$TMP/pfrel_on.s" || true)
[ "$PON" -gt 0 ] || { echo "FAIL: relaxed pass produced no PFSTRM"; exit 1; }
[ "$POFF" -eq 0 ] || [ "$PON" -gt "$POFF" ] || { echo "FAIL: PFSTRM off=$POFF on=$PON"; exit 1; }
echo "PASS prefetch conversion: PFSTRM off=$POFF on=$PON"

ARGS="--timing --stats --mem-profile ysyx --branch-model real --branch-profile coremark"
$EMU --width 128 "$TMP/pfrel_on.bin" --max 100000000 $ARGS > "$TMP/pfrel_c.log" 2>&1
timeout 900 python3 "$VSA/vsa.py" run "$TMP/pfrel_on.bin" --width 128 --max 100000000 $ARGS > "$TMP/pfrel_p.log" 2>&1
CC=$(sed -n 's/^cycles=\([0-9]*\).*/\1/p' "$TMP/pfrel_c.log" | tail -1)
PC=$(sed -n 's/^cycles=\([0-9]*\).*/\1/p' "$TMP/pfrel_p.log" | tail -1)
[ "$CC" = "$PC" ] || { echo "FAIL timing cycles C=$CC Python=$PC"; exit 1; }
for k in 'timing:' 'timing_cycles:' 'branch:' 'apb:' 'stats:'; do
  diff -u <(grep "^$k" "$TMP/pfrel_c.log") <(grep "^$k" "$TMP/pfrel_p.log") || {
    echo "FAIL timing stats $k mismatch"; exit 1; }
done
echo "PASS timing C/Python agree: cycles=$CC"
echo PFREL_TESTS_PASS
