#!/bin/bash
# VSA32-128 C regression: all 40 verifier tests at -O1 plus the -O0 subset,
# using VSA32_WIDTH=128 (llc -vsa32-width=128, vsa.py --width 128, C emu
# --width 128).  Pass --both to also run the Python reference simulator.
# usage: run_regress_128.sh [--both]
set -e
MODE=""
if [ "${1:-}" = "--both" ] || [ "${1:-}" = "--sim" ] || [ "${BOTH:-0}" = "1" ]; then
  MODE="--both"
fi
VSA=/home/sdark/vsa32/tools
VSA32_BUILD=${VSA32_BUILD:-/home/sdark/vsa32/build}
mkdir -p "$VSA32_BUILD"
cd "$VSA"
export VSA32_WIDTH=128
echo "=== VSA32-128 C regression (mode=${MODE:-C-emu-only}) ==="
for t in c_test1 c_test2 c_test3 c_feat c_inline c_select c_ifconv c_ifconv2 \
         c_pred c_pred2 c_ifconv3 c_ifconv4 \
         c_prefetch c_prefetch2 c_prefetch3 c_prefetch4 c_fapb c_swp c_swp2 c_swp3 c_swp4 c_swp5 c_swp_bounds c_bigframe c_reloc \
         c_memops c_varargs c_farbranch c_i64 c_switch c_recursion \
         c_manyargs c_float c_float_varargs \
         c_libc c_libc_str c_malloc c_printf c_math c_packfill; do
  echo "=== $t (-O1, 128) ==="
  bash run_c.sh "/home/sdark/vsa32/am-kernels/tests/vsa32-tests/$t.c" "$VSA32_BUILD/${t}_128_o1" -O1 $MODE > "$VSA32_BUILD/${t}_128_o1.log" 2>&1
  tail -3 "$VSA32_BUILD/${t}_128_o1.log"
done
for t in c_test1 c_manyargs c_varargs c_float c_float_varargs c_libc c_libc_str \
         c_malloc c_printf c_math c_swp3 c_swp4 c_swp5 c_swp_bounds c_prefetch4 c_fapb \
         c_pred c_pred2 c_ifconv3 c_ifconv4; do
  echo "=== $t (-O0, 128) ==="
  bash run_c.sh "/home/sdark/vsa32/am-kernels/tests/vsa32-tests/$t.c" "$VSA32_BUILD/${t}_128_o0" -O0 $MODE > "$VSA32_BUILD/${t}_128_o0.log" 2>&1
  tail -3 "$VSA32_BUILD/${t}_128_o0.log"
done
echo "REGRESS128 ALL PASS"
