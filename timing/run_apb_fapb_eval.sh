#!/bin/bash
# VSA32-128 APB fixed-flow / fapb evaluation (reproducible).
#
#  1) builds the three 128 benchmarks without prefetch (default) and with
#     -vsa32-prefetch-relaxed, checking the default bundles stay
#     338645 / 656907 / 388153;
#  2) builds c_prefetch*, c_swp3 (on/off) and c_fapb variants:
#       micro = 16x16 row prefetch microprogram (default c_fapb)
#       plain = -DFAPB_PLAIN -vsa32-disable-prefetch (ordinary memory reads)
#       auto  = -DFAPB_PLAIN -vsa32-prefetch-relaxed (auto fixed-flow stream)
#  3) runs eval_apb_fapb.py: memory profiles sram/ysyx/psram/flash, latency
#     scan 1/2/4/8/16/32/48/64, pf-engine pipelined/serial, pf-port
#     shared/separate; writes apb_raw.csv + apb_summary.md.
#
# Env:
#   OUTROOT=/home/sdark/apb128_eval   output dir
#   BENCHES="coremark microbench dhrystone"
#   TESTS="c_prefetch c_prefetch2 c_prefetch3 c_prefetch4 c_swp3"
#   BUILD=0          reuse binaries under $OUTROOT (skip compile)
#   PY_SAMPLE=1      cross-check representative configs with vsa.py
set -e
WS=${VLIW_WS:-/mnt/c/Users/sdark01/Documents/deepseek-harness/default-workspace/vliw}
VSA=/home/sdark/vsa32/tools
OUTROOT=${OUTROOT:-/home/sdark/apb128_eval}
BENCHES=${BENCHES:-"coremark microbench dhrystone"}
TESTS=${TESTS:-"c_prefetch c_prefetch2 c_prefetch3 c_prefetch4 c_swp3"}
BUILD=${BUILD:-1}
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
  local cyc
  cyc=$(grep -E '^cycles=' "$log" | tail -1)
  echo "built bench $name/$tag: $cyc"
  if [ "$tag" = "off" ]; then
    local want
    case "$name" in
      coremark) want=338645 ;;
      dhrystone) want=656907 ;;
      microbench) want=388153 ;;
    esac
    echo "$cyc" | grep -q "cycles=$want " \
      || { echo "DEFAULT 128 BASELINE CHANGED for $name: $cyc (want $want)"; exit 1; }
  fi
}

build_c() { # <group(test|fapb)> <name> <tag> <src> <llc flags> <clang flags>
  local group=$1 name=$2 tag=$3 src=$4 flags=$5 cflags=$6
  local stem="$OUTROOT/${group}_${name}_${tag}"
  local log="$stem.build.log"
  ( cd "$VSA" && VSA32_WIDTH=128 LLC_EXTRA="$flags" CFLAGS_EXTRA="$cflags" \
      bash run_c.sh "$src" "$stem" -O1 ) > "$log" 2>&1 \
    || { echo "BUILD/RUN FAIL $group $name/$tag"; tail -8 "$log"; exit 1; }
  grep -q 'exit=0  halted=1  error=0' "$log" \
    || { echo "RUN FAIL $group $name/$tag"; tail -8 "$log"; exit 1; }
  cp /home/sdark/t.s "$stem.test.s"
  cp /home/sdark/t.ll "$stem.test.ll" 2>/dev/null || true
  echo "built $group $name/$tag: $(grep -E '^cycles=' "$log" | tail -1)"
}

if [ "$BUILD" != "0" ]; then
  # keep run_c.sh in sync (CFLAGS_EXTRA support)
  cp "$WS/vsa/run_c.sh" "$VSA/run_c.sh" 2>/dev/null || true
  for b in $BENCHES; do
    build_bench "$b" off ""
    build_bench "$b" pf "-vsa32-prefetch-relaxed"
  done
  for t in $TESTS; do
    build_c test "$t" off "$VSA/tests/$t.c" "-vsa32-disable-prefetch" ""
    build_c test "$t" on "$VSA/tests/$t.c" "" ""
  done
  # Isolated 16x16 run_2d (FAPB_AB): microprogram vs plain reads vs auto stream
  build_c fapb c_fapb micro "$VSA/tests/c_fapb.c" "" "-DFAPB_AB"
  build_c fapb c_fapb plain "$VSA/tests/c_fapb.c" "-vsa32-disable-prefetch" "-DFAPB_AB -DFAPB_PLAIN"
  build_c fapb c_fapb auto "$VSA/tests/c_fapb.c" "-vsa32-prefetch-relaxed" "-DFAPB_AB -DFAPB_PLAIN"
  # Full c_fapb (16x16 + multi-area + EAP/BAP restart checks)
  build_c fapb c_fapb full "$VSA/tests/c_fapb.c" "" ""
  for n in test6 test7 test8; do
    bin="$VSA/test128_${n}.bin"
    [ -f "$bin" ] || { echo "missing $bin"; continue; }
    out=$(/home/sdark/vsa32/emu/vsa32/vsa32 --width 128 "$bin" \
      --max 10000000 2>&1 | grep -E '^cycles=')
    echo "asm $n default: $out"
    echo "$out" | grep -q 'exit=0  halted=1  error=0' \
      || { echo "ASM FAIL $n"; exit 1; }
  done
fi

PYARG=""
[ "$PY_SAMPLE" = "1" ] && PYARG="--py-sample"
python3 "$WS/timing/eval_apb_fapb.py" --outroot "$OUTROOT" --ws "$WS" \
  --benches "$BENCHES" --tests "$TESTS" $PYARG
