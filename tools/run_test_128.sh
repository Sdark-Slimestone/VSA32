#!/bin/bash
# VSA32-128 assembly test driver: test1..12 + hello + test13 + raw bundles.
# Every executable test is run on BOTH the C emulator (--width 128) and the
# Python reference simulator (vsa.py --width 128); cycles/exit/error must
# match.  Set BOTH=0 to run only the C emulator.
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
PY="python3 vsa.py"
BOTH=${BOTH:-1}
if [ "${1:-}" = "--c-only" ]; then BOTH=0; fi
if [ "${1:-}" = "--both" ]; then BOTH=1; fi

check_pair() {
  local name=$1 bin=$2; shift 2
  "$EMU" "$bin" --width 128 "$@" > "/tmp/vsa128_${name}.emu.log" 2>&1 || true
  local rce=$?
  $PY run "$bin" --width 128 "$@" > "/tmp/vsa128_${name}.py.log" 2>&1 || true
  local rcp=$?
  local ce cs ee es he hs xe xs
  ce=$(sed -n 's/^cycles=\([0-9]*\).*/\1/p' "/tmp/vsa128_${name}.emu.log" | head -1)
  cs=$(sed -n 's/^cycles=\([0-9]*\).*/\1/p' "/tmp/vsa128_${name}.py.log" | head -1)
  ee=$(sed -n 's/^cycles=[0-9]*  exit=\([^ ]*\).*/\1/p' "/tmp/vsa128_${name}.emu.log" | head -1)
  es=$(sed -n 's/^cycles=[0-9]*  exit=\([^ ]*\).*/\1/p' "/tmp/vsa128_${name}.py.log" | head -1)
  he=$(sed -n 's/.*halted=\([^ ]*\).*/\1/p' "/tmp/vsa128_${name}.emu.log" | head -1)
  hs=$(sed -n 's/.*halted=\([^ ]*\).*/\1/p' "/tmp/vsa128_${name}.py.log" | head -1)
  xe=$(sed -n 's/.*error=\([^ ]*\).*/\1/p' "/tmp/vsa128_${name}.emu.log" | head -1)
  xs=$(sed -n 's/.*error=\([^ ]*\).*/\1/p' "/tmp/vsa128_${name}.py.log" | head -1)
  case "$hs" in True) hs=1;; False) hs=0;; esac
  case "$xs" in True) xs=1;; False) xs=0;; esac
  echo "--- $name: C cycles=$ce exit=$ee halted=$he error=$xe | Py cycles=$cs exit=$es halted=$hs error=$xs"
  if [ "$ce" != "$cs" ] || [ "$ee" != "$es" ] || [ "$he" != "$hs" ] || [ "$xe" != "$xs" ]; then
    echo "--- $name FAIL: C/Python mismatch"
    cat "/tmp/vsa128_${name}.emu.log" "/tmp/vsa128_${name}.py.log"
    exit 1
  fi
  if [ "$ee" != "0" ] || [ "$xe" != "0" ] || [ "$he" != "1" ] || [ "$hs" != "1" ]; then
    echo "--- $name FAIL: exit/error not zero or program did not halt"
    cat "/tmp/vsa128_${name}.emu.log" "/tmp/vsa128_${name}.py.log"
    exit 1
  fi
}

assemble_and_run() {
  local name=$1 src=$2; shift 2
  echo "=== $name ($src) ==="
  $PY asm "$src" --width 128 "$@" -o "test128_${name}.bin" | tail -1
  check_pair "$name" "test128_${name}.bin"
}

assemble_and_run test1 tests/test1.vsa
assemble_and_run test2 tests/test2.vsa
assemble_and_run test3 tests/test3_flat.s --pack
assemble_and_run test4 tests/test4_dual.vsa
assemble_and_run test5 tests/test5_la_explicit.s
assemble_and_run test6 tests/test6_fapb.s --pack
assemble_and_run test7 tests/test7_apb32.s --pack
assemble_and_run test8 tests/test8_fapb_explicit.vsa
assemble_and_run test9 tests/test9_csr_128.s --pack
assemble_and_run test10 tests/test10_irq.s --pack
assemble_and_run test12 tests/test12_isa_semantics_128.s --no-win-pair
assemble_and_run test14 tests/test14_setrot_128.s --pack

# test13 needs the virtual-window handler in crt0_128.s (linked below).

echo "=== test13 linked with crt0_128 (VWIN EPC+=16 deep recursion) ==="
cat runtime/crt0_128.s tests/test13_128_specific.s > hello_test13_128.s
$PY asm hello_test13_128.s --width 128 -o test128_test13_crt0.bin | tail -1
check_pair test13_crt0 test128_test13_crt0.bin

echo "=== hello (crt0_128 + hello_main_128, UART output) ==="
cat runtime/crt0_128.s tests/hello_main_128.s > hello128.s
$PY asm hello128.s --width 128 -o test128_hello.bin | tail -1
"$EMU" test128_hello.bin --width 128 > test128_hello_emu.log 2>&1
$PY run test128_hello.bin --width 128 > test128_hello_py.log 2>&1
if ! grep -q '^OK$' test128_hello_emu.log || ! grep -q '^OK$' test128_hello_py.log; then
  echo "--- hello FAIL: missing OK output"; cat test128_hello_emu.log test128_hello_py.log; exit 1
fi
check_pair hello test128_hello.bin

# test11: stdout must be exactly "[UART_RX PASS" (C emu prints [INFO] first).
echo "=== test11 (UART16550 RX + --input) ==="
$PY asm tests/test11_uart_rx.s --width 128 --pack -o test128_test11.bin | tail -1
"$EMU" test128_test11.bin --width 128 --input tests/test11_uart_rx.in > test128_test11_emu.log 2>&1
$PY run test128_test11.bin --width 128 --input tests/test11_uart_rx.in > test128_test11_py.log 2>&1
ET=$(sed -e '/^\[INFO\]/d' -e 's/cycles=.*//' test128_test11_emu.log)
PT=$(sed -e '/^\[INFO\]/d' -e 's/cycles=.*//' test128_test11_py.log)
if [ "$ET" != "[UART_RX PASS" ] || [ "$PT" != "[UART_RX PASS" ]; then
  echo "--- test11 FAIL: wrong UART output C=[$ET] Py=[$PT]"; exit 1
fi
check_pair test11_uart test128_test11.bin --input tests/test11_uart_rx.in

# Negative assembler checks (128-only diagnostics).
echo "=== negative assembler checks (128) ==="
printf 'B3: addi g0, g0, 1\n' > /tmp/vsa128_neg_b2.s
printf 'P1: pcmp.r p1, g0, g0, eq\n' > /tmp/vsa128_neg_p1.s
printf 'X1: wait 1\n' > /tmp/vsa128_neg_x1.s
printf 'B1: mul g1, g0, g0\n' > /tmp/vsa128_neg_role.s
printf 'B0: addi g1, g0, 1 ? p1 | X0: win 0\n' > /tmp/vsa128_neg_gd.s
printf 'main:\n    beq g0, g0, data_lbl\n.data\n    .byte 0\ndata_lbl:\n    .byte 0\n' > /tmp/vsa128_neg_align.s
for f in b2 p1 x1 role gd align; do
  if $PY asm "/tmp/vsa128_neg_${f}.s" --width 128 -o "/tmp/vsa128_neg_${f}.bin" > "/tmp/vsa128_neg_${f}.log" 2>&1; then
    echo "--- negative $f FAIL: assembler unexpectedly accepted"; cat "/tmp/vsa128_neg_${f}.log"; exit 1
  fi
  echo "--- negative $f rejected: $(head -1 "/tmp/vsa128_neg_${f}.log")"
done

# Raw bundles: L/guard/exclusivity/resource traps, 128 layout + EINFO.
echo "=== raw 128 bundles (decode priorities / exclusivity / resource traps) ==="
python3 tests/gen_test12_raw_128.py . test12_raw_128.manifest > /dev/null
while read -r bin cyc ex halt err tc ti; do
  tag=${bin%.bin}
  echo "--- C emu ($bin)"
  set +e
  "$EMU" "$bin" --width 128 > "raw128_${tag}.log" 2>&1
  set -e
  cat "raw128_${tag}.log"
  grep -Eq "^cycles=$cyc  exit=$ex  halted=$halt  error=$err  max-cycles-hit=[01]$" "raw128_${tag}.log" || {
    echo "--- raw128 FAIL ($bin): summary mismatch (want cycles=$cyc exit=$ex halted=$halt error=$err)"; exit 1; }
  if [ "$tc" != "-" ]; then
    grep -q "^trap cause=$tc info=$ti$" "raw128_${tag}.log" || {
      echo "--- raw128 FAIL ($bin): trap mismatch (want cause=$tc info=$ti)"; exit 1; }
  elif grep -q "^trap cause=" "raw128_${tag}.log"; then
    echo "--- raw128 FAIL ($bin): unexpected trap"; exit 1
  fi
  if [ "$BOTH" = "1" ]; then
    echo "--- Python sim ($bin)"
    set +e
    $PY run "$bin" --width 128 --max 1000 > "raw128_${tag}_sim.log" 2>&1
    set -e
    cat "raw128_${tag}_sim.log"
    [ "$halt" = "1" ] && pyh=True || pyh=False
    [ "$err" = "1" ] && pye=True || pye=False
    grep -q "^cycles=$cyc  exit=$ex  halted=$pyh  error=$pye$" "raw128_${tag}_sim.log" || {
      echo "--- raw128 FAIL (Python $bin): summary mismatch"; exit 1; }
    if [ "$tc" != "-" ]; then
      grep -q "^trap cause=$tc info=$ti$" "raw128_${tag}_sim.log" || {
        echo "--- raw128 FAIL (Python $bin): trap mismatch"; exit 1; }
    elif grep -q "^trap cause=" "raw128_${tag}_sim.log"; then
      echo "--- raw128 FAIL (Python $bin): unexpected trap"; exit 1
    fi
  fi
done < test12_raw_128.manifest

echo "=== run_test_128: ALL PASS ==="
