#!/bin/bash
# v0.11 A/B: 预取 / 可编程微程序 在可配访存延迟模型下的 cycles 对比
#   - 自动预取：同一 C 测试分别以 prefetch ON / OFF(-vsa32-disable-prefetch) 编译，
#     在 --mem-stall {0,8,16} 下跑 Python 参考仿真器 + C 仿真器并核对一致。
#   - 可编程微程序（c_fapb.c）：fapb 微程序预取 vs 普通 load 循环（禁用自动预取）
#     vs 普通 load 循环 + 自动预取。
# 默认 N=0 时 prefetch ON/OFF cycles 应完全相同（默认行为不变）。
set -e
BENCH_DIR=$(cd "$(dirname "$0")" && pwd)
WORKSPACE=$(cd "$BENCH_DIR/.." && pwd)
VSA=/home/sdark/vsa32/tools
LLC=/home/sdark/llvm-build-vsa32/bin/llc
EMU=/home/sdark/vsa32/emu/vsa32/vsa32
VSA32_BUILD=${VSA32_BUILD:-/home/sdark/vsa32/build}
OUT=$VSA32_BUILD/ab_memstall
mkdir -p "$OUT"

compile_one() { # <c file basename> <tag> <clang defines...> -- <llc flags...>
  local name=$1 tag=$2; shift 2
  local cdefs=()
  while [ $# -gt 0 ] && [ "$1" != "--" ]; do cdefs+=("$1"); shift; done
  [ $# -gt 0 ] && shift
  local lflags=("$@")
  local src="$VSA/tests/$name.c"
  local stem="$OUT/${name}_${tag}"
  clang -O1 "${cdefs[@]}" -I"/home/sdark/vsa32/abstract-machine/runtime/include" -I"/home/sdark/vsa32/abstract-machine/runtime" \
    -S -emit-llvm -target riscv32-unknown-elf -march=rv32im -mabi=ilp32 \
    -ffreestanding -fno-builtin "$src" -o "$stem.ll"
  "$LLC" -march=vsa32 -mcpu=generic "${lflags[@]}" "$stem.ll" -o "$stem.s"
  python3 "/home/sdark/vsa32/abstract-machine/runtime/vsa_link.py" --modules-dir "/home/sdark/vsa32/abstract-machine/runtime/libc_rt" \
    --softfloat "/home/sdark/vsa32/abstract-machine/runtime/softfloat_rt.s" --out "$stem.rt.s" --print "$stem.s" > "$stem.link" 2>&1
  cat "/home/sdark/vsa32/abstract-machine/runtime/crt0.s" "$stem.rt.s" "$stem.s" > "$stem.all.s"
  (cd "$VSA" && python3 vsa.py asm "$stem.all.s" -o "$stem.bin" --list > "$stem.lst")
  echo "$stem"
}

run_pair() { # <stem> <stall>; echoes "sim_cycles emu_cycles"
  local stem=$1 ms=$2
  local cs ce
  cs=$(cd "$VSA" && python3 vsa.py run "$stem.bin" --max 100000000 --mem-stall "$ms" | grep -o 'cycles=[0-9]*' | head -1 | cut -d= -f2)
  ce=$("$EMU" "$stem.bin" --mem-stall "$ms" | grep -o 'cycles=[0-9]*' | head -1 | cut -d= -f2)
  if [ -z "$cs" ] || [ -z "$ce" ] || [ "$cs" != "$ce" ]; then
    echo "MISMATCH $stem stall=$ms sim=$cs emu=$ce" >&2
    return 1
  fi
  echo "$cs $ce"
}

echo "=== 自动预取 A/B（cycles；双仿真器一致才打印；N=0 时 ON==OFF） ==="
printf "%-14s %-5s %-4s %10s %10s %s\n" "test" "mode" "N" "sim" "emu" "pfstrm/rot"
for t in c_prefetch c_prefetch2 c_prefetch3 c_swp3 c_prefetch4; do
  for mode in pf-off pf-on; do
    if [ "$mode" = "pf-off" ]; then
      stem=$(compile_one "$t" "$mode" -- -vsa32-disable-prefetch)
    else
      stem=$(compile_one "$t" "$mode" --)
    fi
    pfc=$(grep -c 'pfstrm' "$stem.s" || true)
    rotc=$(grep -c '	rot ' "$stem.s" || true)
    for ms in 0 8 16; do
      read -r cs ce < <(run_pair "$stem" "$ms")
      printf "%-14s %-5s %-4s %10s %10s  pfstrm=%s rot=%s\n" "$t" "$mode" "$ms" "$cs" "$ce" "$pfc" "$rotc"
    done
  done
done

echo
echo "=== 可编程预取微程序 A/B（c_fapb 16x16 行预取；cycles） ==="
printf "%-20s %-4s %10s %10s\n" "mode" "N" "sim" "emu"
for ms in 0 8 16; do
  stem=$(compile_one c_fapb fapb -DFAPB_AB --)
  read -r cs ce < <(run_pair "$stem" "$ms")
  printf "%-20s %-4s %10s %10s\n" "fapb-microprogram" "$ms" "$cs" "$ce"
done
for ms in 0 8 16; do
  stem=$(compile_one c_fapb plain-nopf -DFAPB_AB -DFAPB_PLAIN -- -vsa32-disable-prefetch)
  read -r cs ce < <(run_pair "$stem" "$ms")
  printf "%-20s %-4s %10s %10s\n" "plainload-noprefetch" "$ms" "$cs" "$ce"
done
for ms in 0 8 16; do
  stem=$(compile_one c_fapb plain-pf -DFAPB_AB -DFAPB_PLAIN --)
  read -r cs ce < <(run_pair "$stem" "$ms")
  printf "%-20s %-4s %10s %10s\n" "plainload-autopf" "$ms" "$cs" "$ce"
done
