#!/bin/bash
# VSA32 v0.7 asm test driver (WSL)
# 默认只用 C 仿真器跑；--both 或 BOTH=1 时加跑 Python 参考仿真器对拍。
set -e
VSA_DIR=$(cd "$(dirname "$0")" && pwd)
VSA32_BUILD=${VSA32_BUILD:-/home/sdark/vsa32/build}
OUT=$VSA32_BUILD/tests
mkdir -p "$OUT"
cd "$OUT"
ln -sfn /home/sdark/vsa32/am-kernels/tests/vsa32-tests tests
ln -sfn /home/sdark/vsa32/abstract-machine/runtime runtime
ln -sfn "$VSA_DIR/vsa.py" vsa.py
EMU=${VSA32_EMU:-/home/sdark/vsa32/emu/vsa32/vsa32}
BOTH=${BOTH:-0}
if [ "${1:-}" = "--both" ] || [ "${1:-}" = "--sim" ]; then BOTH=1; fi

run_bin() {
  local bin=$1
  shift
  echo "--- C emu ($bin) $*"
  "$EMU" "$bin" "$@"
  if [ "$BOTH" = "1" ]; then
    echo "--- Python sim ($bin) $*"
    python3 vsa.py run "$bin" "$@"
  fi
}

# test11: stdout must be exactly "[UART_RX PASS" (THR output; RBR reads print
# nothing, embedded NUL/0xFF are not echoed). [INFO]/cycles lines removed.
check_test11() {
  local name=$1 log=$2 txt
  txt=$(sed -e '/^\[INFO\]/d' -e 's/cycles=.*//' "$log")
  if [ "$txt" != "[UART_RX PASS" ]; then
    echo "--- test11 FAIL ($name): unexpected UART output: [$txt]"
    cat "$log"
    exit 1
  fi
}

echo "=== test1 (explicit bundles) ==="
python3 vsa.py asm tests/test1.vsa -o test1.bin
run_bin test1.bin
echo "=== test2 (explicit bundles, rotation) ==="
python3 vsa.py asm tests/test2.vsa -o test2.bin
run_bin test2.bin
echo "=== test3 (flat + --pack) ==="
python3 vsa.py asm tests/test3_flat.s --pack -o test3.bin
run_bin test3.bin
echo "=== hello (crt0 + hello_main both explicit bundles, UART) ==="
cat runtime/crt0.s tests/hello_main.s > hello.s
python3 vsa.py asm hello.s -o hello.bin
run_bin hello.bin
echo "=== test4 (dual mem op bundle, rot 16) ==="
python3 vsa.py asm tests/test4_dual.vsa -o test4.bin
run_bin test4.bin
echo "=== test5 (explicit: auipc_hi/addi_lo split + data reloc) ==="
python3 vsa.py asm tests/test5_la_explicit.s -o test5.bin
run_bin test5.bin
echo "=== test6 (v0.11 fapb microprogram, flat + --pack) ==="
python3 vsa.py asm tests/test6_fapb.s --pack -o test6.bin
run_bin test6.bin
echo "=== test7 (v0.10 32-area / 8-bit SREG names, flat + --pack) ==="
python3 vsa.py asm tests/test7_apb32.s --pack -o test7.bin
run_bin test7.bin
echo "=== test8 (v0.11 fapb .fapb in explicit bundle mode, data reloc) ==="
python3 vsa.py asm tests/test8_fapb_explicit.vsa -o test8.bin
run_bin test8.bin
echo "=== test9 (v0.12 Zicsr/SYSTEM semantics, flat + --pack) ==="
python3 vsa.py asm tests/test9_csr.s --pack -o test9.bin
run_bin test9.bin
echo "=== test10 (v0.13 timer interrupt + CLINT + UART16550, flat + --pack) ==="
python3 vsa.py asm tests/test10_irq.s --pack -o test10.bin
run_bin test10.bin
echo "=== test11 (v0.14 UART16550 RX + --input, flat + --pack) ==="
python3 vsa.py asm tests/test11_uart_rx.s --pack -o test11.bin
IN=tests/test11_uart_rx.in
echo "--- C emu (test11.bin --input $IN)"
"$EMU" test11.bin --input "$IN" > test11_emu.log 2>&1
cat test11_emu.log
check_test11 "C emu" test11_emu.log
if [ "$BOTH" = "1" ]; then
  echo "--- Python sim (test11.bin --input $IN)"
  python3 vsa.py run test11.bin --input "$IN" > test11_sim.log 2>&1
  cat test11_sim.log
  check_test11 "Python sim" test11_sim.log
  if ! cmp -s <(sed -e '/^\[INFO\]/d' -e '/^cycles=/d' test11_emu.log) \
               <(sed -e '/^cycles=/d' test11_sim.log); then
    echo "--- test11 FAIL: C emu / Python sim UART text differs"
    exit 1
  fi
fi
echo "=== test12 (v0.15 RTL-pre semantics: WAIT/guard/SREG/ROT/exclusivity/traps, explicit bundles) ==="
python3 vsa.py asm tests/test12_isa_semantics.s -o test12.bin
run_bin test12.bin

echo "=== test12 raw bundles (v0.15 decode priority / guard / exclusivity / resource limits) ==="
python3 tests/gen_test12_raw.py . test12_raw.manifest
while read -r bin cyc ex halt err tc ti; do
  tag=${bin%.bin}
  echo "--- C emu ($bin)"
  "$EMU" "$bin" > "raw_${tag}.log" 2>&1 || true
  cat "raw_${tag}.log"
  grep -q "^cycles=$cyc  exit=$ex  halted=$halt  error=$err$" "raw_${tag}.log" || {
    echo "--- test12 raw FAIL ($bin): summary mismatch (want cycles=$cyc exit=$ex halted=$halt error=$err)"
    exit 1
  }
  if [ "$tc" != "-" ]; then
    grep -q "^trap cause=$tc info=$ti$" "raw_${tag}.log" || {
      echo "--- test12 raw FAIL ($bin): trap mismatch (want cause=$tc info=$ti)"
      exit 1
    }
  elif grep -q "^trap cause=" "raw_${tag}.log"; then
    echo "--- test12 raw FAIL ($bin): unexpected trap"
    exit 1
  fi
  if [ "$BOTH" = "1" ]; then
    echo "--- Python sim ($bin)"
    python3 vsa.py run "$bin" --max 1000 > "raw_${tag}_sim.log" 2>&1 || true
    cat "raw_${tag}_sim.log"
    [ "$halt" = "1" ] && pyh=True || pyh=False
    [ "$err" = "1" ] && pye=True || pye=False
    grep -q "^cycles=$cyc  exit=$ex  halted=$pyh  error=$pye$" "raw_${tag}_sim.log" || {
      echo "--- test12 raw FAIL (Python $bin): summary mismatch"
      exit 1
    }
    if [ "$tc" != "-" ]; then
      grep -q "^trap cause=$tc info=$ti$" "raw_${tag}_sim.log" || {
        echo "--- test12 raw FAIL (Python $bin): trap mismatch (want cause=$tc info=$ti)"
        exit 1
      }
    elif grep -q "^trap cause=" "raw_${tag}_sim.log"; then
      echo "--- test12 raw FAIL (Python $bin): unexpected trap"
      exit 1
    fi
  fi
done < test12_raw.manifest
