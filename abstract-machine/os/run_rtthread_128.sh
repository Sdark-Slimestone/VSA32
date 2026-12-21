#!/bin/bash
# Build and run the minimal RT-Thread port at VSA32-128 (flat/nowin ABI).
#   clang -> llc (-vsa32-width=128 -vsa32-nowin) -> oslink.py -> vsa.py asm --width 128
# Builds into /home/sdark/vsa32/build/rtthread128 (does not touch the 256 build).
# Usage: run_rtthread_128.sh [--input FILE]   (default input: rtthread/shell_input.txt)
# Env: BUILD_ONLY=1, MAXCYCLES=N, BOTH=1, RUN=0
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
LLC=${LLC:-/home/sdark/llvm-build-vsa32/bin/llc}
VSA_SRC=${VSA_SRC:-/home/sdark/vsa32/tools}
EMU=${EMU:-/home/sdark/vsa32/emu/vsa32/vsa32}
R=${RTT_ROOT:-/home/sdark/vsa32/rt-thread-am}
PORT=$HERE/rtthread
BUILD=${VSA32_BUILD:-/home/sdark/vsa32/build}/rtthread128
SDIR=$BUILD/s
mkdir -p "$SDIR"
INPUT=${1:-}
case "$INPUT" in --input) shift; INPUT=${1:-};; --input=*) INPUT=${INPUT#--input=};; esac
if [ -z "$INPUT" ]; then INPUT="$PORT/shell_input.txt"; fi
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
 -ffreestanding -fno-builtin -fno-common -D__RTTHREAD__ -include errno.h -DVSA32_PC_INC=16 -Wno-everything"
LLCFLAGS="-march=vsa32 -mcpu=generic -vsa32-width=128 -vsa32-nowin"
conc=""
add_c() {
  local src=$1 tag=$2
  clang $CFLAGS "$src" -o "$SDIR/$tag.ll"
  "$LLC" $LLCFLAGS "$SDIR/$tag.ll" -o "$SDIR/$tag.s"
  conc="$conc $SDIR/$tag.s"
}
add_c "$HERE/../am/src/runtime.c" rt_runtime
add_c "$HERE/../runtime/softfloat_rt.c" softfloat
add_c "$HERE/../runtime/libc/malloc.c" libc_malloc
add_c "$HERE/../runtime/libc/errno.c" libc_errno
add_c "$PORT/port.c" port
add_c "$PORT/uart.c" uart
add_c "$PORT/hello.c" hello
for f in components clock device idle ipc irq kservice mem mempool object scheduler_up thread timer; do
  add_c "$R/src/$f.c" "src_$f"
done
for f in cmd msh msh_file msh_parse shell; do
  add_c "$R/components/finsh/$f.c" "finsh_$f"
done
add_c "$R/components/drivers/serial/serial.c" drv_serial
for f in ringbuffer waitqueue completion dataqueue workqueue; do
  add_c "$R/components/drivers/ipc/$f.c" "ipc_$f"
done
echo "[rtthread128] compile extra components (DFS/RTC/UTEST/ADT/etc)"
for f in components/dfs/dfs_v1/filesystems/devfs/devfs components/dfs/dfs_v1/src/dfs components/dfs/dfs_v1/src/dfs_file components/dfs/dfs_v1/src/dfs_fs components/dfs/dfs_v1/src/dfs_posix components/drivers/rtc/rtc components/drivers/ipc/workqueue components/utilities/utest/utest; do
  add_c "$R/$f.c" "x_$(basename "$f")"
done
echo "[rtthread128] compile libc common"
for f in cctype cstdio cstdlib cstring ctime; do
  add_c "$R/components/libc/compilers/common/$f.c" "lc_$f"
done
python3 "$HERE/oslink.py" "$BUILD/all.s" \
  "$PORT/fsym_start.s" "$HERE/../am/src/crt0.s" "$HERE/../am/src/trap.s" $conc \
  "$PORT/utest_stub.s" "$PORT/fsym_end.s"
python3 "$VSA_SRC/vsa.py" asm "$BUILD/all.s" -o "$BUILD/all.bin" --width 128 --list > "$BUILD/all.lst"
head -1 "$BUILD/all.lst"
if [ "${BUILD_ONLY:-0}" = "1" ] || [ "${RUN:-1}" = "0" ]; then exit 0; fi
MAXC=${MAXCYCLES:-2000000}
timeout ${EMU_TIMEOUT:-60} "$EMU" --width 128 --max "$MAXC" --input "$INPUT" "$BUILD/all.bin" > "$BUILD/emu.log" 2>&1 || true
sed -e 's/cycles=.*//' -e '/^\[INFO\]/d' "$BUILD/emu.log" > "$BUILD/emu.txt"
echo "[rtthread128] log tail:"
tail -c 600 "$BUILD/emu.txt"; echo
grep -E 'cycles=' "$BUILD/emu.log" || true
if ! grep -q 'RT-Thread' "$BUILD/emu.txt" || ! grep -q 'msh />' "$BUILD/emu.txt"; then
  echo "[rtthread128] FAIL: banner or msh prompt missing"; exit 1
fi
if ! grep -q 'RT-Thread shell commands' "$BUILD/emu.txt"; then
  echo "[rtthread128] WARN: shell did not consume input file"; exit 1
fi
echo "[rtthread128] PASS"
