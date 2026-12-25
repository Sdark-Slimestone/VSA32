#!/bin/bash
# Build (and optionally run) FCEUX-AM bare-metal on VSA32-128 (register-window ABI + win-pair by default; VSA32_WIN_PAIR=0 -> nowin).
#
# Modes:
#   NVBOARD=1 (default, FCEUX_CHAR=0): AM_GPU/AM_INPUT -> NVBoard SDL window
#   FCEUX_CHAR=1: FCEUX compiled without -DHAS_GUI (ASCII character video);
#                 no NVBoard/SDL window; output to stdout, keyboard from stdin
#                 (emulator --tty-input, synthesized key releases).
#
# Usage:
#   ./run_fceux_am.sh                       # GUI via NVBoard
#   FCEUX_CHAR=1 ./run_fceux_am.sh          # character terminal mode
#   BUILD_ONLY=1 ./run_fceux_am.sh          # build only
#   NVBOARD=0 MAXCYCLES=20000000 ./run_fceux_am.sh   # GUI image headless smoke
#   FCEUX_CHAR=1 MAXCYCLES=20000000 ./run_fceux_am.sh # char mode, bounded run
#
# Output: /home/sdark/vsa32/build/fceux_am/all.bin (GUI)
#         /home/sdark/vsa32/build/fceux_am_char/all.bin (char)
# Shares the compiled FCEUX object cache with run_fceux_rtos.sh by default
# (override with FCEUX_S_DIR=...).
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
VSA32_TOOLS=${VSA32_TOOLS:-/home/sdark/vsa32/tools}
LLC=${LLC:-/home/sdark/llvm-build-vsa32/bin/llc}
EMU=${EMU:-/home/sdark/vsa32/emu/vsa32/vsa32}
FCEUX_SRC=${FCEUX_SRC:-/home/sdark/vsa32/fceux-am}
BASE_BUILD=${VSA32_BUILD:-/home/sdark/vsa32/build}
CHAR=${FCEUX_CHAR:-0}
GAME=${GAME:-mario}
WIDTH=${VSA32_WIDTH:-128}
if [ "$WIDTH" != "128" ]; then
  echo "[fceux-am] unsupported VSA32_WIDTH=$WIDTH (only 128)" >&2; exit 1
fi
if [ "$CHAR" = "1" ]; then BUILD=$BASE_BUILD/fceux_am_char; else BUILD=$BASE_BUILD/fceux_am; fi
RDIR=${VSA32_RUNTIME:-$HERE/../runtime}
SDIR=$BUILD/s
WIN_PAIR=${VSA32_WIN_PAIR:-1}
if [ "$WIN_PAIR" != "0" ]; then
  LLCFLAGS="-march=vsa32 -mcpu=generic -vsa32-width=128 -vsa32-winpair"
  CRT0="$HERE/crt0_128_winpair_am.s"
  WIN_ASM="--win-pair"; WIN_EMU="--win-pair"
  FDIR=${FCEUX_S_DIR:-$BASE_BUILD/fceux_rtos/fceux_s_win}
else
  LLCFLAGS="-march=vsa32 -mcpu=generic -vsa32-width=128 -vsa32-nowin"
  CRT0="$HERE/../am/src/crt0.s"
  WIN_ASM=""; WIN_EMU=""
  FDIR=${FCEUX_S_DIR:-$BASE_BUILD/fceux_rtos/fceux_s}
fi
PCINC=16
mkdir -p "$SDIR" "$FDIR" "$BUILD"
AM_INC="-I$HERE/../am/include"
SUP_CFLAGS="-Os $AM_INC -S -emit-llvm -target riscv32-unknown-elf -march=rv32im -mabi=ilp32 \
 -ffreestanding -fno-builtin -fno-common -Wno-everything -DVSA32_PC_INC=$PCINC -DVSA_FCEUX_REALTIME"
FCEUX_INC="-I$HERE/../am/include -I$FCEUX_SRC/nes/gen -I$FCEUX_SRC/src \
 -I$FCEUX_SRC/src/drivers/sdl -I$FCEUX_SRC/src/boards"
FCEUX_DEFS="-DPSS_STYLE=1 -DFRAMESKIP -D__NO_FILE_SYSTEM__"
if [ "$CHAR" != "1" ]; then FCEUX_DEFS="$FCEUX_DEFS -DHAS_GUI"; fi
FCEUX_CFLAGS="-Os $FCEUX_INC $FCEUX_DEFS -target riscv32-unknown-elf -march=rv32im -mabi=ilp32 \
 -ffreestanding -fno-builtin -fno-common -fno-exceptions -fno-rtti -fno-threadsafe-statics \
 -Wno-everything -S -emit-llvm"
FCEUX_VIDEO_CHAR=0
emit_s() { "$LLC" $LLCFLAGS "$1" -o "$2"; }

echo "[fceux-am] compile FCEUX-AM -> VSA32-$WIDTH $( [ "$WIN_PAIR" = "0" ] && echo nowin || echo window+winpair ) (char=$CHAR, cached in $FDIR)"
fceux_s=""; n_new=0; n_old=0
for src in $(find "$FCEUX_SRC/src" -name '*.cpp' -o -name '*.c'); do
  rel=${src#"$FCEUX_SRC"/}; tag=$(echo "$rel" | tr '/' '_')
  # Only sdl-video.cpp uses HAS_GUI; in char mode compile it separately below
  # (all other objects are identical with/without HAS_GUI and reused from cache).
  if [ "$CHAR" = "1" ] && [ "$rel" = "src/drivers/sdl/sdl-video.cpp" ]; then
    FCEUX_VIDEO_CHAR=1
    continue
  fi
  ll="$FDIR/$tag.ll"; out="$FDIR/$tag.s"; need=0
  if [ ! -f "$out" ] || [ "$src" -nt "$out" ] || [ "$HERE/../am/include/amdev.h" -nt "$out" ] || [ "$FCEUX_SRC/nes/gen/roms.h" -nt "$out" ] || [ -n "${FCEUX_REBUILD:-}" ]; then need=1; fi
  if [ "$need" = "1" ]; then
    if [[ "$src" == *.cpp ]]; then clang++ $FCEUX_CFLAGS -std=c++17 "$src" -o "$ll"; else clang $FCEUX_CFLAGS -std=gnu11 "$src" -o "$ll"; fi
    emit_s "$ll" "$out"; n_new=$((n_new+1))
  else n_old=$((n_old+1)); fi
  fceux_s="$fceux_s $out"
done
if [ "$FCEUX_VIDEO_CHAR" = "1" ]; then
  vsrc="$FCEUX_SRC/src/drivers/sdl/sdl-video.cpp"
  vll="$SDIR/char_sdl-video.ll"; vout="$SDIR/char_sdl-video.s"
  # Generate a copy with FPS overlay/console chatter disabled so ASCII frames stay clean.
  sed 's/FCEUI_SetShowFPS(true);/FCEUI_SetShowFPS(false);/' "$vsrc" > "$SDIR/char_sdl-video.cpp"
  if [ ! -f "$vout" ] || [ "$vsrc" -nt "$vout" ] || [ "$HERE/../am/include/amdev.h" -nt "$vout" ] || [ "$SDIR/char_sdl-video.cpp" -nt "$vout" ] || [ -n "${FCEUX_REBUILD:-}" ]; then
    clang++ $FCEUX_CFLAGS -std=c++17 "$SDIR/char_sdl-video.cpp" -o "$vll"
    emit_s "$vll" "$vout"
  fi
  fceux_s="$fceux_s $vout"
  echo "[fceux-am] character video object: $vout"
fi
echo "[fceux-am] FCEUX objects: compiled=$n_new cached=$n_old"

echo "[fceux-am] compile AM runtime + support"
conc=""
sup() { clang $SUP_CFLAGS "$1" -o "$SDIR/$2.ll"; emit_s "$SDIR/$2.ll" "$SDIR/$2.s"; conc="$conc $SDIR/$2.s"; }
clang $SUP_CFLAGS -DVSA32_MAINARGS="\"$GAME\"" "$HERE/../am/src/runtime.c" -o "$SDIR/rt_runtime.ll"
emit_s "$SDIR/rt_runtime.ll" "$SDIR/rt_runtime.s"; conc="$conc $SDIR/rt_runtime.s"
sup "$RDIR/softfloat_rt.c" sup_softfloat
sup "$RDIR/libc/math.c" sup_math
sup "$RDIR/libc/malloc.c" sup_malloc
sup "$RDIR/libc/errno.c" sup_errno
# Embedded ROM tables (all ROMs in nes/gen/*.c; choose one at runtime with GAME=name)
ROMCDIR=${FCEUX_ROM_CACHE:-$BASE_BUILD/fceux_roms_cache}
mkdir -p "$ROMCDIR"
for romc in "$FCEUX_SRC"/nes/gen/*.c; do
  rt=$(basename "$romc" .c)
  rout="$ROMCDIR/$rt.s"
  if [ ! -f "$rout" ] || [ "$romc" -nt "$rout" ]; then
    clang $SUP_CFLAGS "$romc" -o "$ROMCDIR/$rt.ll"
    "$LLC" $LLCFLAGS "$ROMCDIR/$rt.ll" -o "$rout"
  fi
  conc="$conc $rout"
done
sup "$HERE/fceux_am_main.c" am_main

echo "[fceux-am] link + assemble"
python3 "$HERE/oslink.py" "$BUILD/all.s" \
  "$CRT0" "$HERE/../am/src/trap.s" $conc $fceux_s > "$BUILD/oslink.log" 2>&1
tail -2 "$BUILD/oslink.log" 2>/dev/null || true
python3 "$VSA32_TOOLS/vsa.py" asm "$BUILD/all.s" -o "$BUILD/all.bin" --width $WIDTH $WIN_ASM --list > "$BUILD/all.lst" 2> "$BUILD/asm.err" || { tail -10 "$BUILD/asm.err"; exit 1; }
head -1 "$BUILD/all.lst"
ls -lh "$BUILD/all.bin"
echo "[fceux-am] built: $BUILD/all.bin"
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
  echo "[fceux-am] lite: enabled (VSA32_NO_LITE=${VSA32_NO_LITE:-0}, VSA32_WINDOWS=$VSA32_WINDOWS)"
else
  echo "[fceux-am] lite: disabled (VSA32_NO_LITE=${VSA32_NO_LITE:-0})"
fi

if [ "$CHAR" = "1" ]; then
  ARGS=(--width $WIDTH $WIN_EMU --tty-input ${LITE_ARGS[@]+"${LITE_ARGS[@]}"})
  echo "[fceux-am-char] character mode (no NVBoard/SDL); booting directly into FCEUX."
  echo "[fceux-am-char] keys: J=A K=B U=Select I=Start W/S/A/D=arrows; Q/ESC quits; Ctrl+C restores tty."
  echo "[fceux-am-char] (press keys in this terminal; key repeat extends hold; VSA32_TTY_HOLD cycles)"
  if [ -t 0 ]; then
    # Interactive human play on a real terminal: keep stdin open so keys and
    # Q/ESC reach the guest; closing terminal / Ctrl+C also ends the run.
    if [ -n "${MAXCYCLES:-}" ]; then ARGS+=(--max "$MAXCYCLES"); fi
    exec "$EMU" "${ARGS[@]}" "$BUILD/all.bin"
  fi
  # Non-interactive (background/pipe/CI): close stdin from /dev/null and bound
  # the run by cycles and wall-clock timeout so it always terminates cleanly.
  # Clean --max truncation returns 0 and prints max-cycles-hit=1; timeout -> 124.
  MAXC=${MAXCYCLES:-20000000}
  echo "[fceux-am-char] non-interactive run: max=$MAXC timeout=${EMU_TIMEOUT:-120}s"
  rc=0
  timeout "${EMU_TIMEOUT:-120}" "$EMU" "${ARGS[@]}" --max "$MAXC" "$BUILD/all.bin" < /dev/null || rc=$?
  if [ "$rc" -ne 0 ]; then
    if [ "$rc" -eq 124 ] || [ "$rc" -eq 137 ]; then
      echo "[fceux-am-char] FAIL: wall-clock timeout after ${EMU_TIMEOUT:-120}s (rc=$rc)" >&2
    else
      echo "[fceux-am-char] FAIL: emulator exited with error rc=$rc" >&2
    fi
    exit "$rc"
  fi
  exit 0
fi

if [ "${NVBOARD:-1}" = "1" ]; then
  export NVBOARD_HOME=${NVBOARD_HOME:-/home/sdark/vsa32/nvboard}
  export DISPLAY=${DISPLAY:-:0}
  ARGS=(--width $WIDTH $WIN_EMU --nvboard ${LITE_ARGS[@]+"${LITE_ARGS[@]}"})
  if [ -n "${MAXCYCLES:-}" ]; then ARGS+=(--max "$MAXCYCLES"); fi
  echo "[fceux-am] NVBoard opened; booting directly into FCEUX (no RTOS/shell)."
  echo "[fceux-am] Click the VGA game area if needed (release terminal focus), hold I (Start) 3-5s at the title screen."
  echo "[fceux-am] J=A K=B U=Select I=Start W/S/A/D=arrows; Q/ESC halts the emulator."
  exec "$EMU" "${ARGS[@]}" "$BUILD/all.bin"
else
  MAXC=${MAXCYCLES:-20000000}
  echo "[fceux-am] run headless: max=$MAXC win_emu='$WIN_EMU' timeout=${EMU_TIMEOUT:-120}s"
  rc=0
  timeout "${EMU_TIMEOUT:-120}" "$EMU" --width $WIDTH $WIN_EMU --max "$MAXC" ${LITE_ARGS[@]+"${LITE_ARGS[@]}"} "$BUILD/all.bin" > "$BUILD/emu.log" 2>&1 || rc=$?
  grep -a -E "ROM|Found ROM|Mapper|FPS|cycles=" "$BUILD/emu.log" | tail -20
  if [ "$rc" -ne 0 ]; then
    if [ "$rc" -eq 124 ] || [ "$rc" -eq 137 ]; then
      echo "[fceux-am] FAIL: wall-clock timeout after ${EMU_TIMEOUT:-120}s (rc=$rc)" >&2
    else
      echo "[fceux-am] FAIL: emulator exited with error rc=$rc" >&2
    fi
    exit "$rc"
  fi
  if ! grep -Eq '^cycles=[0-9]+  exit=0  halted=[01]  error=0  max-cycles-hit=[01]$' "$BUILD/emu.log"; then
    echo "[fceux-am] FAIL: clean exit code without a clean summary line in $BUILD/emu.log" >&2
    exit 1
  fi
fi
