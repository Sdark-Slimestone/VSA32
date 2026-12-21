#!/bin/bash
# Branch-predictor accuracy table for the three VSA32-128 benchmarks.
# Requires /home/sdark/bench128_{coremark,dhrystone,microbench}/all.bin
# (build with VSA32_WIDTH=128 bash vliw/bench/run_bench.sh ...).
# Output columns: bench model lc cycles + branch stats line.
set -e
EMU=/home/sdark/vsa32/emu/vsa32/vsa32
BENCH=${BENCH_DIR:-/home/sdark}
for spec in "coremark:coremark" "dhrystone:dhrystone" "microbench:microbench"; do
  b=${spec%%:*}; prof=${spec#*:}
  bin=$BENCH/bench128_${b}/all.bin
  [ -f "$bin" ] || { echo "missing $bin"; exit 1; }
  for cfg in "real:4" "real:0" "calibrated:4" "calibrated:0" "ideal:4" "static:4"; do
    model=${cfg%%:*}; lc=${cfg#*:}
    OUT=$($EMU --width 128 "$bin" --max 100000000 --timing --stats \
      --mem-profile sram --branch-model $model --branch-profile $prof --lc-entries $lc 2>&1)
    CYC=$(printf '%s\n' "$OUT" | sed -n 's/^cycles=\([0-9]*\).*/\1/p' | tail -1)
    BR=$(printf '%s\n' "$OUT" | grep '^branch:')
    echo "$b $model lc=$lc cycles=$CYC $BR"
  done
done
