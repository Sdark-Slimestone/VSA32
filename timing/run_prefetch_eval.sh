#!/bin/bash
# Prefetch A/B evaluation for VSA32-128.
#   1) builds the three benchmarks with -vsa32-prefetch-relaxed (opt-in pass),
#      keeping the current 128 benchmark default flags (-vsa32-disable-swp)
#   2) runs prefetch-on/off latency scan under the timing model
#   3) runs the legacy --mem-stall A/B
# Env:
#   PF_PORT=shared|separate   (default shared)
#   PF_ENGINE=pipelined|serial (default pipelined)
#   BR_MODEL=real|calibrated  (default real)
#   LATS="1 2 4 8 16 32 48 64"
#   BENCHES="coremark microbench dhrystone"
#   SKIP_BUILD=1 to reuse /home/sdark/bench128pf_<bench>
#   PF_EXTRA="..." extra llc flags (e.g. "-vsa32-prefetch-min-size=1")
set -e
WS=${VLIW_WS:-/mnt/c/Users/sdark01/Documents/deepseek-harness/default-workspace/vliw}
EMU=/home/sdark/vsa32/emu/vsa32/vsa32
PF_PORT=${PF_PORT:-shared}
PF_ENGINE=${PF_ENGINE:-pipelined}
BR_MODEL=${BR_MODEL:-real}
LATS=${LATS:-1 2 4 8 16 32 48 64}
BENCHES=${BENCHES:-coremark microbench dhrystone}
PF_EXTRA=${PF_EXTRA:-}

if [ "${SKIP_BUILD:-0}" != "1" ]; then
  export VSA32_WIDTH=128
  export LLC_EXTRA="-vsa32-disable-swp -vsa32-prefetch-relaxed $PF_EXTRA"
  for spec in "coremark -O1 1" "dhrystone -O1 2000" "microbench -O1 0"; do
    set -- $spec
    OUT="/home/sdark/bench128pf_$1" bash "$WS/bench/run_bench.sh" "$1" "$2" "$3" \
      > "/home/sdark/bench128pf_$1.build.log" 2>&1 || { echo "BUILD FAIL $1"; tail -5 "/home/sdark/bench128pf_$1.build.log"; exit 1; }
    echo "built $1: $(grep -E '^cycles=' /home/sdark/bench128pf_$1.build.log | tail -1)"
  done
  unset LLC_EXTRA
fi

run_one() { # bin profile extra...
  local bin=$1; local prof=$2; shift 2
  local OUT=$($EMU --width 128 "$bin" --max 100000000 --timing --stats \
    --branch-model $BR_MODEL --branch-profile $prof --pf-port $PF_PORT \
    --pf-engine $PF_ENGINE "$@" 2>&1)
  local CYC=$(printf '%s\n' "$OUT" | sed -n 's/^cycles=\([0-9]*\).*/\1/p' | tail -1)
  local TC=$(printf '%s\n' "$OUT" | grep '^timing_cycles:' | sed 's/^timing_cycles: //')
  local ST=$(printf '%s\n' "$OUT" | grep '^stats:' | sed 's/^stats: //')
  echo "cycles=$CYC $TC $ST"
}

echo "== timing model A/B (port=$PF_PORT engine=$PF_ENGINE)"
for b in $BENCHES; do
  prof=$b
  NO=/home/sdark/bench128_${b}/all.bin
  PF=/home/sdark/bench128pf_${b}/all.bin
  [ -f "$PF" ] || { echo "missing $PF"; continue; }
  # ysyxSoC-style default: if=1 load=48 store=36 pf=48
  for tag in off on; do
    bin=$NO; [ "$tag" = on ] && bin=$PF
    echo "$b ysyx $tag $(run_one $bin $prof --if-latency 1 --load-latency 48 --store-latency 36 --pf-latency 48)"
  done
  for L in $LATS; do
    S=$(( L / 2 )); [ "$S" -lt 1 ] && S=1
    for tag in off on; do
      bin=$NO; [ "$tag" = on ] && bin=$PF
      echo "$b L=$L $tag $(run_one $bin $prof --if-latency 1 --load-latency $L --store-latency $S --pf-latency $L)"
    done
  done
done

echo "== legacy --mem-stall A/B (no --timing)"
for b in $BENCHES; do
  NO=/home/sdark/bench128_${b}/all.bin
  PF=/home/sdark/bench128pf_${b}/all.bin
  [ -f "$PF" ] || continue
  for N in 0 8 16; do
    for tag in off on; do
      bin=$NO; [ "$tag" = on ] && bin=$PF
      OUT=$($EMU --width 128 "$bin" --max 100000000 --mem-stall $N --stats 2>&1)
      CYC=$(printf '%s\n' "$OUT" | sed -n 's/^cycles=\([0-9]*\).*/\1/p' | tail -1)
      ST=$(printf '%s\n' "$OUT" | grep '^stats:' | sed 's/^stats: //')
      echo "$b mem_stall=$N $tag cycles=$CYC $ST"
    done
  done
done
