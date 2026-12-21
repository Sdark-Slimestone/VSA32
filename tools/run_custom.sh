#!/bin/bash
# C + hand-written asm helpers (predicates / APB / ROT) end-to-end
set -e
VSA32_BUILD=${VSA32_BUILD:-/home/sdark/vsa32/build}
mkdir -p "$VSA32_BUILD"
LLC=/home/sdark/llvm-build-vsa32/bin/llc
VSA=/home/sdark/vsa32/tools
VSA32_RUNTIME=${VSA32_RUNTIME:-/home/sdark/vsa32/abstract-machine/runtime}
TST=/home/sdark/vsa32/am-kernels/tests/vsa32-tests
cp "$TST/c_test_custom.c" $VSA32_BUILD/tc.c
clang -O1 -S -emit-llvm -target riscv32-unknown-elf -march=rv32im -mabi=ilp32 \
      -ffreestanding -fno-builtin $VSA32_BUILD/tc.c -o $VSA32_BUILD/tc.ll
"$LLC" -march=vsa32 -mcpu=generic $VSA32_BUILD/tc.ll -o $VSA32_BUILD/tc.s
cat "$VSA32_RUNTIME/crt0.s" "$TST/vsa_helpers.s" $VSA32_BUILD/tc.s > $VSA32_BUILD/tc_all.s
cd "$VSA"
python3 vsa.py asm $VSA32_BUILD/tc_all.s --pack -o $VSA32_BUILD/tc.bin --list > $VSA32_BUILD/tc.lst
head -1 $VSA32_BUILD/tc.lst
python3 vsa.py run $VSA32_BUILD/tc.bin
/home/sdark/vsa32/emu/vsa32/vsa32 $VSA32_BUILD/tc.bin
