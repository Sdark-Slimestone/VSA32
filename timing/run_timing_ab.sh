#!/bin/bash
# Pipeline-depth / branch-resolve variants and memory-latency scan (no prefetch).
# Requires /home/sdark/bench128_{coremark,dhrystone,microbench}/all.bin.
set -e
EMU=/home/sdark/vsa32/emu/vsa32/vsa32
BENCH=${BENCH_DIR:-/home/sdark}
run() {
  local b=$1; local prof=$2; shift 2
  local OUT=$($EMU --width 128 $BENCH/bench128_${b}/all.bin --max 100000000 --timing --stats \
    --branch-model calibrated --branch-profile $prof "$@" 2>&1)
  local CYC=$(printf '%s\n' "$OUT" | sed -n 's/^cycles=\([0-9]*\).*/\1/p' | tail -1)
  local TC=$(printf '%s\n' "$OUT" | grep '^timing_cycles:' | sed 's/^timing_cycles: //')
  echo "$b $* cycles=$CYC $TC"
}
echo "== pipeline variants (sram profile)"
for spec in "coremark:coremark" "dhrystone:dhrystone" "microbench:microbench"; do
  b=${spec%%:*}; prof=${spec#*:}
  run $b $prof --mem-profile sram --pipe 5 --branch-resolve ex
  run $b $prof --mem-profile sram --pipe 5 --branch-resolve mem
  run $b $prof --mem-profile sram --pipe 6 --branch-resolve ex
  run $b $prof --mem-profile sram --pipe 6 --branch-resolve mem
done
echo "== optional pipe-fill / wb-ports (ysyx default, calibrated)"
for spec in "coremark:coremark" "dhrystone:dhrystone" "microbench:microbench"; do
  b=${spec%%:*}; prof=${spec#*:}
  run $b $prof --mem-profile ysyx
  run $b $prof --mem-profile ysyx --pipe-fill
  run $b $prof --mem-profile ysyx --wb-ports 2
  run $b $prof --mem-profile ysyx --wb-ports 2 --pipe-fill
done
echo "== latency scan (if=1, store=max(1,L/2), pf=L, shared, pipelined; no prefetch)"
for spec in "coremark:coremark" "dhrystone:dhrystone" "microbench:microbench"; do
  b=${spec%%:*}; prof=${spec#*:}
  for L in 1 2 4 8 16 32 48 64; do
    S=$(( L / 2 )); [ "$S" -lt 1 ] && S=1
    run $b $prof --if-latency 1 --load-latency $L --store-latency $S --pf-latency $L
  done
done
