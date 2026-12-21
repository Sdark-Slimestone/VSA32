#!/bin/bash
# Two-emulator agreement check for benchmarks (Python VsaSim vs C emu).
# 该脚本显式做双仿真器对拍（--both）。
set -e
VSA32_BUILD=${VSA32_BUILD:-/home/sdark/vsa32/build}
B=/mnt/c/Users/sdark01/Documents/deepseek-harness/default-workspace/vliw/bench
bash "$B/run_bench.sh" coremark -O1 1 --both > /home/sdark/vsa32/build/bench_coremark/sim_final.log 2>&1
bash "$B/run_bench.sh" dhrystone -O1 200 --both > /home/sdark/vsa32/build/bench_dhrystone/sim_final.log 2>&1
bash "$B/run_bench.sh" microbench -O1 0 --both > /home/sdark/vsa32/build/bench_microbench/sim_final.log 2>&1
ok=1
for n in coremark dhrystone microbench; do
  echo "===== $n ====="
  grep -E "PASS|cycles=|two simulators agree" /home/sdark/vsa32/build/bench_$n/sim_final.log | tail -8
  if ! grep -q "two simulators agree" /home/sdark/vsa32/build/bench_$n/sim_final.log; then
    echo "simcheck: FAIL $n (no agreement line)"; ok=0
  fi
done
[ "$ok" = "1" ] || exit 1
echo "SIMCHECK PASS"
