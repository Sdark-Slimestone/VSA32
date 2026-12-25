#!/bin/bash
# Build (and optionally run) FCEUX-AM as an RT-Thread task on VSA32-128 + NVBoard.
#
#   ./run_fceux_rtos.sh                  # build + open NVBoard window
#   BUILD_ONLY=1 ./run_fceux_rtos.sh     # build only
#   NVBOARD=0 MAXCYCLES=20000000 ./run_fceux_rtos.sh   # headless smoke test
#   FCEUX_REBUILD=1 ./run_fceux_rtos.sh  # recompile FCEUX objects
#
# Sources: $FCEUX_SRC (ysyx-workbench/fceux-am), RT-Thread-am in $RTT_ROOT,
# VSA32 AM/RT-Thread port in this directory, VSA32 runtime libc in ../vsa/runtime.
# Output: /home/sdark/vsa32/build/fceux_rtos/all.bin
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
VSA32_TOOLS=${VSA32_TOOLS:-/home/sdark/vsa32/tools}
LLC=${LLC:-/home/sdark/llvm-build-vsa32/bin/llc}
EMU=${EMU:-/home/sdark/vsa32/emu/vsa32/vsa32}
FCEUX_SRC=${FCEUX_SRC:-/home/sdark/vsa32/fceux-am}
R=${RTT_ROOT:-/home/sdark/vsa32/rt-thread-am}
BASE_BUILD=${VSA32_BUILD:-/home/sdark/vsa32/build}
BUILD=$BASE_BUILD/fceux_rtos
RDIR=${VSA32_RUNTIME:-$HERE/../runtime}
PORT=$HERE/rtthread
WIDTH=128
SDIR=$BUILD/rt_s
FDIR=$BUILD/fceux_s
mkdir -p "$SDIR" "$FDIR" "$BUILD"

LLCFLAGS="-march=vsa32 -mcpu=generic -vsa32-width=$WIDTH -vsa32-nowin"
RT_INC="-I$PORT -I$R/include -I$R/components/finsh \
 -I$R/components/libc/compilers/common/include \
 -I$R/components/libc/compilers/common/extension \
 -I$R/components/libc/posix/io/poll -I$R/components/libc/posix/io/stdio \
 -I$R/components/libc/posix/ipc \
 -I$R/components/drivers/include -I$R/components/drivers/serial \
 -I$R/components/dfs/dfs_v1/include -I$R/components/dfs/dfs_v1/filesystems/devfs \
 -I$R/components/dfs/dfs_v1/filesystems/elmfat -I$R/components/dfs/dfs_v1/filesystems/romfs \
 -I$R/components/utilities/libadt -I$R/components/utilities/utest \
 -I$HERE/../runtime/include -I$HERE/../am/include"
RT_CFLAGS="-Os $RT_INC -S -emit-llvm -target riscv32-unknown-elf -march=rv32im -mabi=ilp32 \
 -ffreestanding -fno-builtin -fno-common -D__RTTHREAD__ -include errno.h -DVSA_FCEUX_RTOS -Wno-everything ${RT_BOOT_AUTO_FCEUX:+-DRT_BOOT_AUTO_FCEUX}"
AM_INC="-I$HERE/../am/include"
SUP_CFLAGS="-Os $AM_INC -S -emit-llvm -target riscv32-unknown-elf -march=rv32im -mabi=ilp32 \
 -ffreestanding -fno-builtin -fno-common -Wno-everything -DVSA_FCEUX_RTOS -DVSA32_PC_INC=16 -DVSA_FCEUX_REALTIME"
FCEUX_INC="-I$HERE/../am/include -I$FCEUX_SRC/nes/gen -I$FCEUX_SRC/src \
 -I$FCEUX_SRC/src/drivers/sdl -I$FCEUX_SRC/src/boards"
FCEUX_DEFS="-DPSS_STYLE=1 -DFRAMESKIP -D__NO_FILE_SYSTEM__ -DHAS_GUI"
FCEUX_CFLAGS="-Os $FCEUX_INC $FCEUX_DEFS -target riscv32-unknown-elf -march=rv32im -mabi=ilp32 \
 -ffreestanding -fno-builtin -fno-common -fno-exceptions -fno-rtti -fno-threadsafe-statics \
 -Wno-everything -S -emit-llvm"

emit_s() { # <ll> <s>
  "$LLC" $LLCFLAGS "$1" -o "$2"
}

echo "[fceux-rtos] compile FCEUX-AM -> VSA32-128 nowin (cached in $FDIR)"
fceux_s=""
n_new=0; n_old=0
for src in $(find "$FCEUX_SRC/src" -name '*.cpp' -o -name '*.c'); do
  rel=${src#"$FCEUX_SRC"/}
  tag=$(echo "$rel" | tr '/' '_')
  ll="$FDIR/$tag.ll"; out="$FDIR/$tag.s"
  need=0
  if [ ! -f "$out" ] || [ "$src" -nt "$out" ] || [ "$HERE/../am/include/amdev.h" -nt "$out" ] || [ "$FCEUX_SRC/nes/gen/roms.h" -nt "$out" ] || [ -n "${FCEUX_REBUILD:-}" ]; then
    need=1
  fi
  if [ "$need" = "1" ]; then
    if [[ "$src" == *.cpp ]]; then
      clang++ $FCEUX_CFLAGS -std=c++17 "$src" -o "$ll"
    else
      clang $FCEUX_CFLAGS -std=gnu11 "$src" -o "$ll"
    fi
    emit_s "$ll" "$out"
    n_new=$((n_new+1))
  else
    n_old=$((n_old+1))
  fi
  fceux_s="$fceux_s $out"
done
echo "[fceux-rtos] FCEUX objects: compiled=$n_new cached=$n_old"

# All embedded ROM tables; RT-Thread shell selects by name: fceux <rom>
ROMCDIR=${FCEUX_ROM_CACHE:-$BASE_BUILD/fceux_roms_cache}
mkdir -p "$ROMCDIR"
for romc in "$FCEUX_SRC"/nes/gen/*.c; do
  rt=$(basename "$romc" .c)
  rout="$ROMCDIR/$rt.s"
  if [ ! -f "$rout" ] || [ "$romc" -nt "$rout" ]; then
    clang $SUP_CFLAGS "$romc" -o "$ROMCDIR/$rt.ll"
    "$LLC" $LLCFLAGS "$ROMCDIR/$rt.ll" -o "$rout"
  fi
  fceux_s="$fceux_s $rout"
done

echo "[fceux-rtos] compile RT-Thread + port + support"
conc=""
sup_s=""
add_rt() {
  local src=$1 tag=$2
  clang $RT_CFLAGS "$src" -o "$SDIR/$tag.ll"
  emit_s "$SDIR/$tag.ll" "$SDIR/$tag.s"
  conc="$conc $SDIR/$tag.s"
}
for f in components clock device idle ipc irq kservice mem mempool object scheduler_up thread timer; do
  add_rt "$R/src/$f.c" "src_$f"
done
for f in cmd msh msh_file msh_parse shell; do
  add_rt "$R/components/finsh/$f.c" "finsh_$f"
done
add_rt "$R/components/drivers/serial/serial.c" drv_serial
for f in ringbuffer waitqueue completion dataqueue workqueue; do
  add_rt "$R/components/drivers/ipc/$f.c" "ipc_$f"
done
add_rt "$PORT/port.c" port
add_rt "$PORT/uart.c" uart
add_rt "$PORT/hello.c" hello
add_rt "$PORT/fceux_task.c" fceux_task

sup() {
  clang $SUP_CFLAGS "$1" -o "$SDIR/$2.ll"
  emit_s "$SDIR/$2.ll" "$SDIR/$2.s"
  sup_s="$sup_s $SDIR/$2.s"
}
sup "$HERE/../am/src/runtime.c" rt_runtime
sup "$RDIR/softfloat_rt.c" sup_softfloat
sup "$RDIR/libc/math.c" sup_math
sup "$RDIR/libc/malloc.c" sup_malloc
sup "$RDIR/libc/errno.c" sup_errno

echo "[fceux-rtos] compile extra components (DFS/RTC/UTEST/ADT/etc)"
for f in components/dfs/dfs_v1/filesystems/devfs/devfs components/dfs/dfs_v1/src/dfs components/dfs/dfs_v1/src/dfs_file components/dfs/dfs_v1/src/dfs_fs components/dfs/dfs_v1/src/dfs_posix components/drivers/rtc/rtc components/drivers/ipc/workqueue components/utilities/utest/utest; do
  add_rt "$R/$f.c" "x_$(basename "$f")"
done
echo "[rtthread] compile libc common"
for f in cctype cstdio cstdlib cstring ctime; do
  add_rt "$R/components/libc/compilers/common/$f.c" "lc_$f"
done
echo "[fceux-rtos] link + assemble ($WIDTH-wide)"
python3 "$HERE/oslink.py" "$BUILD/all.s" \
  "$PORT/fsym_start.s" "$HERE/../am/src/crt0.s" "$HERE/../am/src/trap.s" $conc $sup_s $fceux_s \
  "$PORT/utest_stub.s" "$PORT/fsym_end.s" > "$BUILD/oslink.log" 2>&1
tail -2 "$BUILD/oslink.log"
python3 "$VSA32_TOOLS/vsa.py" asm "$BUILD/all.s" -o "$BUILD/all.bin" --width $WIDTH --list > "$BUILD/all.lst" 2> "$BUILD/asm.err" || { tail -10 "$BUILD/asm.err"; exit 1; }
head -1 "$BUILD/all.lst"
ls -lh "$BUILD/all.bin"
echo "[fceux-rtos] built: $BUILD/all.bin"

if [ "${BUILD_ONLY:-0}" = "1" ]; then exit 0; fi

# Lite interpreter: on by default; VSA32_NO_LITE=1 turns it off.
# Default to 16 physical windows with lite so FCEUX 11-level call chains do not overflow
# 8 physical windows on every call (window overflow falls back to the full interpreter).
# Override with VSA32_WINDOWS=8..16 if needed.
export VSA32_WINDOWS=${VSA32_WINDOWS:-16}
LITE_ARGS=()
if [ "${VSA32_NO_LITE:-0}" != "1" ]; then
  LITE_ARGS+=(--lite)
fi
if [ "${#LITE_ARGS[@]}" -gt 0 ]; then
  echo "[fceux-rtos] lite: enabled (VSA32_NO_LITE=${VSA32_NO_LITE:-0}, VSA32_WINDOWS=$VSA32_WINDOWS)"
else
  echo "[fceux-rtos] lite: disabled (VSA32_NO_LITE=${VSA32_NO_LITE:-0})"
fi

if [ "${NVBOARD:-1}" = "1" ]; then
  export NVBOARD_HOME=${NVBOARD_HOME:-/home/sdark/vsa32/nvboard}
  export DISPLAY=${DISPLAY:-:0}
  ARGS=(--width $WIDTH --nvboard ${LITE_ARGS[@]+"${LITE_ARGS[@]}"})
  if [ -n "${MAXCYCLES:-}" ]; then ARGS+=(--max "$MAXCYCLES"); fi
  echo "[fceux-rtos] NVBoard opened. RT-Thread boots to msh />."
  echo "[fceux-rtos] 1) click the upper-right terminal, type: mario   (or: fceux) and Enter"
  echo "[fceux-rtos] 2) click the VGA game area (lower-left) to release terminal focus"
  echo "[fceux-rtos] 3) at title screen hold I (Start) 3-5s; J=A K=B U=Select W/S/A/D=arrows; Q/ESC quits"
  exec "$EMU" "${ARGS[@]}" "$BUILD/all.bin"
else
  MAXC=${MAXCYCLES:-20000000}
  echo "[fceux-rtos] run headless: max=$MAXC"
  timeout ${EMU_TIMEOUT:-120} "$EMU" --width $WIDTH --max "$MAXC" ${LITE_ARGS[@]+"${LITE_ARGS[@]}"} "$BUILD/all.bin" > "$BUILD/emu.log" 2>&1 || true
  grep -a -E "RT-Thread|msh|fceux|cycles=" "$BUILD/emu.log" | tail -20
fi
