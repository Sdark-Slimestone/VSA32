#!/bin/bash
# 128-bit benchmark double-simulator check (C emu vs Python VsaSim).
# Rebuilds each benchmark at VSA32_WIDTH=128 with --both (default -O1 + unroll
# per-TU pipeline, same as run_all_bench.sh); wipes nothing else.
set -e
VSA32_BUILD=${VSA32_BUILD:-/home/sdark/vsa32/build}
B=/mnt/c/Users/sdark01/Documents/deepseek-harness/default-workspace/vliw/bench
export VSA32_WIDTH=128
for pair in "coremark:1" "dhrystone:2000" "microbench:0"; do
  n=${pair%%:*}; it=${pair#*:}
  mkdir -p "$VSA32_BUILD/bench128_${n}"
  bash "$B/run_bench.sh" "$n" -O1 "$it" --both > "$VSA32_BUILD/bench128_${n}/sim_final.log" 2>&1
  echo "===== $n ====="
  grep -E "PASS|cycles=|two simulators agree|FAIL" "$VSA32_BUILD/bench128_${n}/sim_final.log" | tail -8
done
echo "SIMCHECK128 PASS"
