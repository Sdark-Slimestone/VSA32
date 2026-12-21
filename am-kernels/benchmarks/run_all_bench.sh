#!/bin/bash
# Run all three benchmark ports with the VSA32 toolchain (C emulator default).
# Usage: run_all_bench.sh [--both]
# VSA32_WIDTH=128 uses $VSA32_BUILD/bench128_<name> (default 256: bench_<name>).
set -e
B=$(cd "$(dirname "$0")" && pwd)
WIDTH=${VSA32_WIDTH:-128}
VSA32_BUILD=${VSA32_BUILD:-/home/sdark/vsa32/build}
export VSA32_WIDTH="$WIDTH"
case "$WIDTH" in
  256) PREFIX=bench_; OPT_DEF=-O1;;
  128) PREFIX=bench128_; OPT_DEF=-O1;;
  *) echo "run_all_bench.sh: unsupported VSA32_WIDTH=$WIDTH (use 128 or 256)" >&2; exit 1;;
esac
OPT=${OPT:-$OPT_DEF}
EXTRA=""
if [ "${1:-}" = "--both" ] || [ "${1:-}" = "--sim" ] || [ "${BOTH:-0}" = "1" ]; then
  EXTRA="--both"
fi
for spec in "coremark $OPT 1" "dhrystone $OPT 2000" "microbench $OPT 0"; do
  set -- $spec
  echo "===== $1 $2 (arg=$3) ====="
  OUTDIR="$VSA32_BUILD/${PREFIX}$1"
  mkdir -p "$OUTDIR"
  bash "$B/run_bench.sh" "$1" "$2" "$3" $EXTRA > "$OUTDIR/final.log" 2>&1
  grep -E "PASS|cycles=" "$OUTDIR/final.log" | tail -6
done
