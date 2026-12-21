#!/bin/bash
# Build and run the minimal RT-Thread port on the VSA32 toolchain.
#   flat/nowin ABI (llc -vsa32-nowin), machine timer interrupts (CLINT),
#   UART16550 console + polled RX (--input FILE), AM-style context switch
#   (ecall/yield), finsh/msh.
# 默认只跑 C 仿真器；--both（或 BOTH=1）时加跑 Python 参考仿真器。
# 可选 --input FILE：把字节流作为 UART16550 RX 输入喂给两套仿真器
#   （不给时无输入，越界/空流时 LSR.DR=0，与旧行为一致）。
# Success: simulator prints the RT-Thread banner and the "msh />" prompt
# (with --input the shell consumes the stream; use run_rtthread_shell.sh to
# assert command output).
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
LLC=${LLC:-/home/sdark/llvm-build-vsa32/bin/llc}
VSA_SRC=${VSA_SRC:-/home/sdark/vsa32/tools}
EMU=${EMU:-/home/sdark/vsa32/emu/vsa32/vsa32}
R=${RTT_ROOT:-/home/sdark/vsa32/rt-thread-am}
PORT=$HERE/rtthread
# VSA32_WIDTH=128 builds/runs the narrow-width variant in build128/rtthread
# (default 256 keeps build/rtthread and all behavior unchanged).
WIDTH=${VSA32_WIDTH:-256}
case "$WIDTH" in
  256) WIDTH_LLC=""; WIDTH_ASM=""; WIDTH_EMU=""; BUILD=$HERE/build/rtthread;;
  128) WIDTH_LLC="-vsa32-width=128"; WIDTH_ASM="--width 128"; WIDTH_EMU="--width 128";
       BUILD=$HERE/build128/rtthread;;
  *) echo "[rtthread] unsupported VSA32_WIDTH=$WIDTH (use 128 or 256)"; exit 1;;
esac
SDIR=$BUILD/s
mkdir -p "$SDIR"
BOTH=${BOTH:-0}
INPUT=""
while [ $# -gt 0 ]; do
  case "$1" in
    --both|--sim|--both-sim) BOTH=1 ;;
    --input) shift; INPUT=${1:-}; if [ -z "$INPUT" ]; then echo "[rtthread] --input needs a file"; exit 1; fi ;;
    --input=*) INPUT=${1#--input=} ;;
    *) echo "[rtthread] unknown option: $1"; exit 1 ;;
  esac
  shift
done
if [ -n "$INPUT" ]; then
  INPUT=$(cd "$(dirname "$INPUT")" && pwd)/$(basename "$INPUT")
fi

INC="-I$PORT -I$R/include -I$R/components/finsh \
 -I$R/components/libc/compilers/common/include \
 -I$R/components/libc/compilers/common/extension \
 -I$R/components/libc/posix/io/poll -I$R/components/libc/posix/io/stdio \
 -I$R/components/libc/posix/ipc \
 -I$R/components/drivers/include -I$R/components/drivers/serial \
 -I$R/components/dfs/dfs_v1/include -I$R/components/dfs/dfs_v1/filesystems/devfs \
 -I$R/components/dfs/dfs_v1/filesystems/elmfat -I$R/components/dfs/dfs_v1/filesystems/romfs \
 -I$R/components/utilities/libadt -I$R/components/utilities/utest \
 -I$HERE/../runtime/include -I$HERE/../am/include"
CFLAGS="-O2 $INC -S -emit-llvm -target riscv32-unknown-elf -march=rv32im -mabi=ilp32 \
 -ffreestanding -fno-builtin -fno-common -D__RTTHREAD__ -include errno.h -Wno-everything"
LLCFLAGS="-march=vsa32 -mcpu=generic -vsa32-nowin $WIDTH_LLC"

conc=""
add_c() {  # add_c <source.c> <tag>
  local src=$1 tag=$2
  clang $CFLAGS "$src" -o "$SDIR/$tag.ll"
  "$LLC" $LLCFLAGS "$SDIR/$tag.ll" -o "$SDIR/$tag.s"
  conc="$conc $SDIR/$tag.s"
}

echo "[rtthread] compile runtime + port"
add_c "$HERE/../am/src/runtime.c" rt_runtime
add_c "$HERE/../runtime/softfloat_rt.c" softfloat
add_c "$HERE/../runtime/libc/malloc.c" libc_malloc
add_c "$HERE/../runtime/libc/errno.c" libc_errno
add_c "$PORT/port.c" port
add_c "$PORT/uart.c" uart
add_c "$PORT/hello.c" hello

echo "[rtthread] compile kernel"
for f in components clock device idle ipc irq kservice mem mempool object scheduler_up thread timer; do
  add_c "$R/src/$f.c" "src_$f"
done
echo "[rtthread] compile finsh/libc/serial"
for f in cmd msh msh_file msh_parse shell; do
  add_c "$R/components/finsh/$f.c" "finsh_$f"
done
add_c "$R/components/drivers/serial/serial.c" drv_serial
for f in ringbuffer waitqueue completion dataqueue workqueue; do
  add_c "$R/components/drivers/ipc/$f.c" "ipc_$f"
done

echo "[rtthread] compile extra components (DFS/RTC/UTEST/ADT/etc)"
for f in components/dfs/dfs_v1/filesystems/devfs/devfs components/dfs/dfs_v1/src/dfs components/dfs/dfs_v1/src/dfs_file components/dfs/dfs_v1/src/dfs_fs components/dfs/dfs_v1/src/dfs_posix components/drivers/rtc/rtc components/drivers/ipc/workqueue components/utilities/utest/utest; do
  add_c "$R/$f.c" "x_$(basename "$f")"
done
echo "[rtthread] compile libc common"
for f in cctype cstdio cstdlib cstring ctime; do
  add_c "$R/components/libc/compilers/common/$f.c" "lc_$f"
done
echo "[rtthread] link + assemble"
# fsym_start.s must be the first FSymTab input and fsym_end.s the last.
python3 "$HERE/oslink.py" "$BUILD/all.s" \
  "$PORT/fsym_start.s" "$HERE/../am/src/crt0.s" "$HERE/../am/src/trap.s" $conc \
  "$PORT/utest_stub.s" "$PORT/fsym_end.s"
python3 "$VSA_SRC/vsa.py" asm "$BUILD/all.s" $WIDTH_ASM -o "$BUILD/all.bin" --list > "$BUILD/all.lst"
head -1 "$BUILD/all.lst"

if [ "${BUILD_ONLY:-0}" = "1" ]; then exit 0; fi

MAXC=${MAXCYCLES:-2000000}
if [ "$WIDTH" = "256" ]; then unset VSA32_WIN_PAIR; fi
EMU_ARGS=(--max "$MAXC")
if [ -n "$INPUT" ]; then EMU_ARGS+=(--input "$INPUT"); fi
echo "[rtthread] run (C emulator, max=$MAXC${INPUT:+, input=$INPUT})"
timeout ${EMU_TIMEOUT:-120} "$EMU" $WIDTH_EMU "$BUILD/all.bin" "${EMU_ARGS[@]}" > "$BUILD/emu.log" 2>&1 || true
sed -e 's/cycles=.*//' -e '/^\[INFO\]/d' "$BUILD/emu.log" > "$BUILD/emu.txt"
echo "[rtthread] C emu log tail:"
tail -c 600 "$BUILD/emu.txt"; echo
grep -E 'cycles=' "$BUILD/emu.log" || true
ok=1
if ! grep -q 'RT-Thread' "$BUILD/emu.txt" || ! grep -q 'msh />' "$BUILD/emu.txt"; then
  echo "[rtthread] FAIL: C emu output lacks banner or msh />"
  ok=0
fi

if [ "$BOTH" = "1" ]; then
  echo "[rtthread] run (Python simulator, max=$MAXC${INPUT:+, input=$INPUT})"
  ( cd "$VSA_SRC" && timeout ${SIM_TIMEOUT:-600} python3 vsa.py run "$BUILD/all.bin" $WIDTH_ASM "${EMU_ARGS[@]}" > "$BUILD/sim.log" 2>&1 ) || true
  sed -e 's/cycles=.*//' "$BUILD/sim.log" > "$BUILD/sim.txt"
  echo "[rtthread] Py sim log tail:"
  tail -c 600 "$BUILD/sim.txt"; echo
  grep -E 'cycles=' "$BUILD/sim.log" || true
  if ! grep -q 'RT-Thread' "$BUILD/sim.txt" || ! grep -q 'msh />' "$BUILD/sim.txt"; then
    echo "[rtthread] FAIL: Python sim output lacks banner or msh />"
    ok=0
  fi
  if ! cmp -s "$BUILD/emu.txt" "$BUILD/sim.txt"; then
    echo "[rtthread] WARN: emulator/simulator text differs"
  fi
fi
[ "$ok" = "1" ] || exit 1
echo "[rtthread] PASS"
