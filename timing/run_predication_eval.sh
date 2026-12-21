#!/bin/bash
# VSA32-128 predication A/B evaluation (reproducible).
#
#  1) builds 128 benchmarks with predication ON (default), if-conv OFF
#     (-vsa32-disable-ifconv), all-pred OFF (-vsa32-disable-ifconv
#     -vsa32-disable-predlogic -vsa32-disable-boollower) and one-arm
#     threshold / per-pass variants;
#  2) builds representative C tests and classification kernels ON/OFF;
#  3) runs the timing model across mem profiles (sram/ysyx), branch models
#     (ideal/static/real/calibrated) and pipelines (5E/5M/6E/6M);
#  4) writes predication_raw.csv + predication_summary.md.
#
# Env:
#   OUTROOT=/home/sdark/pred128_eval   output dir
#   BENCHES="coremark microbench dhrystone"
#   TESTS="c_pred c_pred2 c_ifconv3 c_ifconv4 c_swp5"
#   KERNELS="pred_classes"
#   EXTRA=0            skip threshold/pass-level bench variants
#   PY_SAMPLE=1        cross-check a sample of configs with vsa.py
#   SKIP_BUILD=1       reuse binaries under $OUTROOT
set -e
WS=${VLIW_WS:-/mnt/c/Users/sdark01/Documents/deepseek-harness/default-workspace/vliw}
VSA=/home/sdark/vsa32/tools
OUTROOT=${OUTROOT:-/home/sdark/pred128_eval}
BENCHES=${BENCHES:-"coremark microbench dhrystone"}
TESTS=${TESTS:-"c_pred c_pred2 c_ifconv3 c_ifconv4 c_swp5"}
KERNELS=${KERNELS:-"pred_classes"}
EXTRA=${EXTRA:-1}
PY_SAMPLE=${PY_SAMPLE:-0}
mkdir -p "$OUTROOT"

build_bench() { # <name> <tag> <llc flags>
  local name=$1 tag=$2 flags=$3
  local opt iter
  case "$name" in
    coremark) opt=-O1; iter=1 ;;
    dhrystone) opt=-O1; iter=2000 ;;
    microbench) opt=-O1; iter=0 ;;
    *) echo "unknown bench $name"; exit 1 ;;
  esac
  local dir="$OUTROOT/bench_${name}_${tag}"
  local log="$OUTROOT/build_bench_${name}_${tag}.log"
  VSA32_WIDTH=128 LLC_EXTRA="$flags" OUT="$dir" \
    bash "$WS/bench/run_bench.sh" "$name" "$opt" "$iter" > "$log" 2>&1 \
    || { echo "BUILD FAIL bench $name/$tag"; tail -5 "$log"; exit 1; }
  grep -q 'exit=0  halted=1  error=0' "$log" \
    || { echo "RUN FAIL bench $name/$tag"; tail -5 "$log"; exit 1; }
  echo "built bench $name/$tag: $(grep -E '^cycles=' "$log" | tail -1)"
}

build_c() { # <group(test|kernel)> <name> <src> <tag> <llc flags>
  local group=$1 name=$2 src=$3 tag=$4 flags=$5
  local stem="$OUTROOT/${group}_${name}_${tag}"
  local log="$stem.build.log"
  ( cd "$VSA" && VSA32_WIDTH=128 LLC_EXTRA="$flags" \
      bash run_c.sh "$src" "$stem" -O1 ) > "$log" 2>&1 \
    || { echo "BUILD/RUN FAIL $group $name/$tag"; tail -5 "$log"; exit 1; }
  grep -q 'exit=0  halted=1  error=0' "$log" \
    || { echo "RUN FAIL $group $name/$tag"; tail -5 "$log"; exit 1; }
  cp /home/sdark/t.s "$stem.test.s"
  echo "built $group $name/$tag: $(grep -E '^cycles=' "$log" | tail -1)"
}

if [ "${SKIP_BUILD:-0}" != "1" ]; then
  for b in $BENCHES; do
    build_bench "$b" on ""
    build_bench "$b" off "-vsa32-disable-ifconv"
    if [ "$EXTRA" = "1" ]; then
      build_bench "$b" off_all "-vsa32-disable-ifconv -vsa32-disable-predlogic -vsa32-disable-boollower"
      build_bench "$b" onearm0 "-vsa32-onearm-max=0"
      build_bench "$b" onearm4 "-vsa32-onearm-max=4"
      build_bench "$b" onearm5 "-vsa32-onearm-max=5"
      build_bench "$b" cold3 "-vsa32-onearm-cold-max=3"
      build_bench "$b" nopredlogic "-vsa32-disable-predlogic"
      build_bench "$b" nobool "-vsa32-disable-boollower"
    fi
  done
  for t in $TESTS; do
    build_c test "$t" "$VSA/tests/$t.c" on ""
    build_c test "$t" "$VSA/tests/$t.c" off "-vsa32-disable-ifconv"
  done
  for k in $KERNELS; do
    build_c kernel "$k" "$WS/timing/kernels/$k.c" on ""
    build_c kernel "$k" "$WS/timing/kernels/$k.c" off "-vsa32-disable-ifconv"
  done
fi

EXTRA_ARG=""
[ "$EXTRA" = "1" ] || EXTRA_ARG="--no-extra"
PY_ARG=""
[ "$PY_SAMPLE" = "1" ] && PY_ARG="--py-sample"
python3 "$WS/timing/eval_predication.py" --outroot "$OUTROOT" --ws "$WS" \
  --benches "$BENCHES" --tests "$TESTS" --kernels "$KERNELS" \
  $EXTRA_ARG $PY_ARG
