#!/bin/bash
# C emulator vs Python reference simulator under the timing model.
# Default config: ysyx memory profile (if=1, load=48, store=36), 5-stage,
# resolve EX, real branch predictor, shared port, pipelined prefetch engine.
# usage: check_c_py_128.sh [extra timing args...]
# Binaries come from run_bench.sh output dirs ($VSA32_BUILD/bench128_<name>);
# override with BENCH_DIR / PFX.
set -e
EMU=/home/sdark/vsa32/emu/vsa32/vsa32
PY=/home/sdark/vsa32/tools/vsa.py
BENCH=${BENCH_DIR:-${VSA32_BUILD:-/home/sdark/vsa32/build}}
PFX=${PFX:-bench128_}
ARGS=${TIMING_ARGS:---timing --stats --mem-profile ysyx --branch-model real}
BENCHES=${BENCHES:-"coremark dhrystone microbench"}
for spec in $BENCHES; do
  b=$spec; prof=$spec
  bin=$BENCH/${PFX}${b}/all.bin
  [ -f "$bin" ] || { echo "missing $bin"; exit 1; }
  echo "===== $b"
  # shellcheck disable=SC2086
  $EMU --width 128 "$bin" --max 100000000 $ARGS --branch-profile "$prof" "$@" \
    > "/tmp/cpy_c_${b}.log" 2>&1
  echo "C cycles: $(sed -n 's/^cycles=\([0-9]*\).*/\1/p' /tmp/cpy_c_${b}.log | tail -1)"
  # shellcheck disable=SC2086
  timeout 1800 python3 "$PY" run "$bin" --width 128 --max 100000000 \
    $ARGS --branch-profile "$prof" "$@" > "/tmp/cpy_p_${b}.log" 2>&1
  echo "Py cycles: $(sed -n 's/^cycles=\([0-9]*\).*/\1/p' /tmp/cpy_p_${b}.log | tail -1)"
  for k in 'timing:' 'timing_cycles:' 'branch:' 'apb:'; do
    grep "^$k" "/tmp/cpy_c_${b}.log" > "/tmp/cpy_c_${b}_${k%:}.txt"
    grep "^$k" "/tmp/cpy_p_${b}.log" > "/tmp/cpy_p_${b}_${k%:}.txt"
    diff -u "/tmp/cpy_c_${b}_${k%:}.txt" "/tmp/cpy_p_${b}_${k%:}.txt"
  done
  # stats: line compare (format differs only in the stats line? compare if present)
  diff -u <(grep '^stats:' "/tmp/cpy_c_${b}.log") <(grep '^stats:' "/tmp/cpy_p_${b}.log")
  CC=$(sed -n 's/^cycles=\([0-9]*\).*/\1/p' /tmp/cpy_c_${b}.log | tail -1)
  PC=$(sed -n 's/^cycles=\([0-9]*\).*/\1/p' /tmp/cpy_p_${b}.log | tail -1)
  if [ "$CC" != "$PC" ]; then
    echo "MISMATCH $b C=$CC Python=$PC"; exit 1
  fi
  echo "OK $b cycles=$CC (C/Python timing_cycles/branch/apb/stats identical)"
done
echo CHECK_CPY_128_PASS
