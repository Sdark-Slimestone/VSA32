#!/bin/bash
# Interactive RT-Thread msh test on VSA32: feed a command stream ("version",
# "help", "ps") through UART16550 RX injection (emulator --input) and assert
# the shell echoes it, executes the built-in commands and prints results.
# 默认只跑 C 仿真器；--both（或 BOTH=1）加跑 Python 参考仿真器并比较 UART 文本。
# Usage: run_rtthread_shell.sh [--both] [--input FILE]
# Logs: build/rtthread/emu_shell.log (+ .txt), sim_shell.log (+ .txt)
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
VSA_SRC=${VSA_SRC:-/home/sdark/vsa32/tools}
EMU=${EMU:-/home/sdark/vsa32/emu/vsa32/vsa32}
BUILD=$HERE/build128/rtthread
WIDTH=${VSA32_WIDTH:-128}
if [ "$WIDTH" != "128" ]; then
  echo "[rtthread-shell] unsupported VSA32_WIDTH=$WIDTH (only 128)"; exit 1
fi
WIDTH_ASM="--width 128"; WIDTH_EMU="--width 128"
BOTH=${BOTH:-0}
INPUT=$HERE/rtthread/shell_input.txt
while [ $# -gt 0 ]; do
  case "$1" in
    --both|--sim) BOTH=1 ;;
    --input) shift; INPUT=${1:-}; if [ -z "$INPUT" ]; then echo "[rtthread-shell] --input needs a file"; exit 1; fi ;;
    --input=*) INPUT=${1#--input=} ;;
    *) echo "[rtthread-shell] unknown option: $1"; exit 1 ;;
  esac
  shift
done
INPUT=$(cd "$(dirname "$INPUT")" && pwd)/$(basename "$INPUT")
if [ ! -f "$INPUT" ]; then
  echo "[rtthread-shell] FAIL: input file not found: $INPUT"; exit 1
fi

echo "[rtthread-shell] build (BUILD_ONLY=1 run_rtthread.sh)"
BUILD_ONLY=1 bash "$HERE/run_rtthread.sh"
MAXC=${MAXCYCLES:-1000000}

ok=1
check_log() {  # check_log <label> <logfile>
  local label=$1 f=$2 pat
  grep -q 'RT-Thread' "$f" || { echo "[rtthread-shell] FAIL ($label): missing banner"; ok=0; }
  grep -q '^msh />' "$f" || { echo "[rtthread-shell] FAIL ($label): missing msh /> prompt"; ok=0; }
  # version: rt_show_version() banner a second time (boot banner + command)
  if [ "$(grep -c 'Thread Operating System' "$f")" -lt 2 ] || \
     [ "$(grep -c '5\.0\.1 build' "$f")" -lt 2 ]; then
    echo "[rtthread-shell] FAIL ($label): version output not seen (banner not repeated)"
    ok=0
  fi
  for pat in \
    '^msh />version' \
    '^msh />help' \
    '^msh />ps' \
    'Copyright by RT-Thread team' \
    'RT-Thread shell commands:' \
    '^clear +- clear the terminal screen' \
    '^version +- show RT-Thread version information' \
    '^list +- list objects' \
    '^help +- RT-Thread shell help\.' \
    '^ps +- List threads in the system\.' \
    '^free +- Show the memory usage in the system\.' \
    '^thread +pri +status +sp +stack size max used left tick +error' \
    '^tshell +[0-9]+ +(running|ready|suspend) ' \
    '^tidle[0-9]* +[0-9]+ ' \
    '^main +[0-9]+ +'; do
    if ! grep -Eq "$pat" "$f"; then
      echo "[rtthread-shell] FAIL ($label): missing /$pat/"
      ok=0
    fi
  done
}

echo "[rtthread-shell] run (C emulator, max=$MAXC, input=$INPUT)"
rc=0
timeout "${EMU_TIMEOUT:-120}" "$EMU" $WIDTH_EMU "$BUILD/all.bin" --max "$MAXC" --input "$INPUT" > "$BUILD/emu_shell.log" 2>&1 || rc=$?
sed -e 's/cycles=.*//' -e '/^\[INFO\]/d' "$BUILD/emu_shell.log" > "$BUILD/emu_shell.txt"
echo "[rtthread-shell] C emu log tail:"
tail -c 1200 "$BUILD/emu_shell.txt"; echo
grep -E 'cycles=' "$BUILD/emu_shell.log" || true
if [ "$rc" -ne 0 ]; then
  echo "[rtthread-shell] FAIL: C emu exited rc=$rc (124=wall-clock timeout)"
  ok=0
fi
check_log "C emu" "$BUILD/emu_shell.txt"

if [ "$BOTH" = "1" ]; then
  echo "[rtthread-shell] run (Python simulator, max=$MAXC, input=$INPUT)"
  ( cd "$VSA_SRC" && timeout ${SIM_TIMEOUT:-900} python3 vsa.py run "$BUILD/all.bin" --max "$MAXC" --input "$INPUT" $WIDTH_ASM > "$BUILD/sim_shell.log" 2>&1 ) || true
  sed -e 's/cycles=.*//' -e '/^\[INFO\]/d' "$BUILD/sim_shell.log" > "$BUILD/sim_shell.txt"
  echo "[rtthread-shell] Py sim log tail:"
  tail -c 1200 "$BUILD/sim_shell.txt"; echo
  grep -E 'cycles=' "$BUILD/sim_shell.log" || true
  check_log "Python sim" "$BUILD/sim_shell.txt"
  if ! cmp -s "$BUILD/emu_shell.txt" "$BUILD/sim_shell.txt"; then
    echo "[rtthread-shell] FAIL: C emu / Python sim UART text differs"
    diff -u "$BUILD/emu_shell.txt" "$BUILD/sim_shell.txt" | head -40 || true
    ok=0
  fi
fi

[ "$ok" = "1" ] || exit 1
echo "[rtthread-shell] PASS"
