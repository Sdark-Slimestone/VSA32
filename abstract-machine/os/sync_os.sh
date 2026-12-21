#!/bin/bash
# Sync workspace VSA32 sources to the WSL vsa32 workbench and rebuild the C emulator.
#   bash /mnt/c/.../vliw/os/sync_os.sh
set -e
W=/mnt/c/Users/sdark01/Documents/deepseek-harness/default-workspace/vliw
H=/home/sdark/vsa32
TOOLS=$H/tools
RUNTIME=$H/abstract-machine/runtime
AM=$H/abstract-machine/am
OS=$H/abstract-machine/os
KERNELS=$H/am-kernels
EMU_DIR=$H/emu/vsa32

cp "$W/vsa/vsa.py" "$TOOLS/vsa.py"
cp "$W/vsa/tests/"*.s "$W/vsa/tests/"*.c "$W/vsa/tests/"*.vsa "$W/vsa/tests/"*.in "$W/vsa/tests/"*.py "$KERNELS/tests/vsa32-tests/" 2>/dev/null || true
cp "$W/vsa/run_c.sh" "$W/vsa/run_test.sh" "$W/vsa/run_test_128.sh" "$W/vsa/run_regress_128.sh" "$TOOLS/" 2>/dev/null || true
cp "$W/vsa/runtime/README.md" "$RUNTIME/README.md" 2>/dev/null || true
cp "$W/vsa/runtime/include/"*.h "$RUNTIME/include/" 2>/dev/null || true
cp "$W/vsa/runtime/libc/"*.c "$RUNTIME/libc/" 2>/dev/null || true
cp "$W/vsa/runtime/build_libc.sh" "$W/vsa/runtime/build_softfloat.sh" \
   "$W/vsa/runtime/vsa_link.py" "$RUNTIME/" 2>/dev/null || true
cp "$W/vsa_c/src/main.c" "$EMU_DIR/src/main.c"
cp "$W/vsa_c/src/nvboard_bridge.h" "$W/vsa_c/src/vsa_nvboard.cpp" \
   "$W/vsa_c/src/tty_input.h" "$W/vsa_c/src/tty_input.c" "$EMU_DIR/src/" 2>/dev/null || true
cp "$W/vsa_c/src/core/"* "$EMU_DIR/src/core/"
cp "$W/vsa_c/Makefile" "$EMU_DIR/Makefile"
make -C "$EMU_DIR" >/dev/null
# OS/AM/RT-Thread sources and scripts
cp "$W/os/"*.py "$W/os/"*.sh "$W/os/"*.s "$W/os/README.md" "$W/os/fceux_am_main.c" "$OS/" 2>/dev/null || true
cp -a "$W/os/am/." "$AM/"
mkdir -p "$OS/rtthread"
cp -a "$W/os/rtthread/." "$OS/rtthread/"
chmod +x "$OS/"*.sh "$OS/rtthread/"*.sh 2>/dev/null || true
# bench sources/scripts
if [ -d "$W/bench" ]; then cp -a "$W/bench/." "$KERNELS/benchmarks/" 2>/dev/null || true; fi
if [ -d "$W/am-kernels/tests/cpu-tests" ]; then cp -a "$W/am-kernels/tests/cpu-tests/." "$KERNELS/tests/cpu-tests/" 2>/dev/null || true; fi
if [ -d "$W/am-kernels/kernels" ]; then cp -a "$W/am-kernels/kernels/." "$KERNELS/kernels/" 2>/dev/null || true; fi
# docs synced to workbench
cp "$W/使用手册.md" "$H/README.md" 2>/dev/null || true
cp "$W/HANDOVER.md" "$H/docs/VSA32-128-交接文档.md" 2>/dev/null || true
cp "$W/os/nvboard_ext.patch" "$H/docs/" 2>/dev/null || true
mkdir -p "$H/docs"
cp "$W/docs/"*.md "$H/docs/" 2>/dev/null || true
echo "synced"
