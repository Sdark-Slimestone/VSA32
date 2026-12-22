#!/bin/bash
# Build & run a benchmark with the VSA32 toolchain.
# usage: run_bench.sh <coremark|dhrystone|microbench> [opt] [iterations/runs] [--both]
# env:
#   UNROLL_FLAGS  loop-unroll flags for benchmark TUs (default tuned set; empty disables)
#   CFLAGS_EXTRA  extra clang flags appended after UNROLL_FLAGS (for A/B experiments)
#   LLC_EXTRA     extra llc flags; LIBC_RT prebuilt libc_rt dir; OUT output dir
#   VSA32_WIDTH   256 (default, unchanged) or 128 (VSA32-128 narrow packages;
#                 uses crt0_128.s + runtime/libc_rt_128 + softfloat_rt_128.s)
# 128 默认（全部 ISA 扩展默认开启）：clang -O1 + 展开 flags 逐 TU 编译，不做 LTO；
#   llc 默认 pass（带包数成本模型的 if-conversion、谓词逻辑/布尔树、窗口调用保留
#   l0-l7 掩码、SWP/ROT、自动异步预取 slow 档）；VSA32_TARGET_MEM=fast|off 或
#   VSA32_PREFETCH_POLICY=... 可回退预取档，LLC_EXTRA 追加 -vsa32-disable-swp 等
#   作为对照开关。
#   LTO=1          可选实验：全程序 LTO（程序 TU + runtime/libc/*.c 一起 llvm-link，
#                  opt default<O3> + LTO_OPT_FLAGS 后再 llc）；仅作 A/B 参考，默认关闭
#   LTO_LIBC       参与 LTO 的 libc 模块名
#   LTO_OPT_FLAGS  opt flags（LTO 实验用，默认 --inline-threshold=2000 --unroll-count=5）
#   LTO_OPT_PASSES opt pass pipeline（LTO 实验用，默认 default<O3>）
#   LTO_TRIM       1 做 internalize+globaldce 裁掉未用库函数；0 保留全部（LTO 实验用）
#   LLVM_LINK/LLVM_OPT llvm-link / opt 可执行文件（默认 /usr/lib/llvm-18/bin/）
# 默认只跑 C 仿真器；--both / --sim 或 BOTH=1 时加跑 Python 参考仿真器并核对 cycles。
set -e
BENCH=$(cd "$(dirname "$0")" && pwd)
VSA=/home/sdark/vsa32/tools
VSA32_BUILD=${VSA32_BUILD:-/home/sdark/vsa32/build}
LLC=/home/sdark/llvm-build-vsa32/bin/llc
EMU=/home/sdark/vsa32/emu/vsa32/vsa32
LLVM_LINK=${LLVM_LINK:-/usr/lib/llvm-18/bin/llvm-link}
LLVM_OPT=${LLVM_OPT:-/usr/lib/llvm-18/bin/opt}
WIDTH=${VSA32_WIDTH:-128}
NAME=$1
case "$WIDTH" in
  256) WIDTH_LLC=""; WIDTH_ASM=""; WIDTH_EMU="";
       CRT0="/home/sdark/vsa32/abstract-machine/runtime/crt0.s"; LIBC_DEF="/home/sdark/vsa32/abstract-machine/runtime/libc_rt";
       SF_DEF="/home/sdark/vsa32/abstract-machine/runtime/softfloat_rt.s"; OUT_DEF="$VSA32_BUILD/bench_${NAME}";;
  128) WIDTH_LLC="-vsa32-width=128"; WIDTH_ASM="--width 128"; WIDTH_EMU="--width 128";
       CRT0="/home/sdark/vsa32/abstract-machine/runtime/crt0_128.s"; LIBC_DEF="/home/sdark/vsa32/abstract-machine/runtime/libc_rt_128";
       SF_DEF="/home/sdark/vsa32/abstract-machine/runtime/softfloat_rt_128.s"; OUT_DEF="$VSA32_BUILD/bench128_${NAME}";;
  *) echo "run_bench.sh: unsupported VSA32_WIDTH=$WIDTH (use 128 or 256)" >&2; exit 1;;
esac
if [ "$WIDTH" = "128" ]; then
  LTO=${LTO:-0}
  OPT_DEF="-O1"
  LLC_EXTRA_DEF=""
  LTO_LIBC=${LTO_LIBC:-string stdlib malloc stdio ctype errno assert}
  LTO_OPT_FLAGS=${LTO_OPT_FLAGS:---inline-threshold=2000 --unroll-count=5}
else
  LTO=${LTO:-0}
  OPT_DEF="-O1"
  LLC_EXTRA_DEF=""
  LTO_LIBC=${LTO_LIBC:-}
  LTO_OPT_FLAGS=${LTO_OPT_FLAGS:-}
fi
LTO_OPT_PASSES=${LTO_OPT_PASSES:-default<O3>}
# 窗口调用默认合并切窗；VSA32_WIN_PAIR=0 可恢复独占包。
WIN_PAIR=${VSA32_WIN_PAIR:-1}
WIN_PAIR_NO_CALLS=${VSA32_WIN_PAIR_NO_CALLS:-0}
WP_LLC=""; WP_ASM=""; WP_EMU=""
if [ "$WIDTH" = 128 ] && [ "$WIN_PAIR" != 0 ]; then
  WP_LLC="-vsa32-winpair"
  WP_ASM="--win-pair"
  WP_EMU="--win-pair"
  CRT0="/home/sdark/vsa32/abstract-machine/runtime/crt0_128_winpair.s"
  LIBC_DEF="/home/sdark/vsa32/abstract-machine/runtime/libc_rt_128_winpair"
  SF_DEF="/home/sdark/vsa32/abstract-machine/runtime/softfloat_rt_128_winpair.s"
  if [ "$WIN_PAIR_NO_CALLS" != "0" ]; then
    WP_ASM="$WP_ASM --win-pair-no-calls"
  fi
elif [ "$WIDTH" = 128 ]; then
  WP_LLC="-vsa32-winpair=false"
  WP_ASM="--no-win-pair"
  WP_EMU="--no-win-pair"
elif [ "$WIDTH" = "256" ]; then
  if [ "$WIN_PAIR" != 0 ]; then
    WP_LLC="-vsa32-winpair"
    WP_ASM="--win-pair"
    WP_EMU="--win-pair"
    CRT0="/home/sdark/vsa32/abstract-machine/runtime/crt0_256_winpair.s"
    LIBC_DEF="/home/sdark/vsa32/abstract-machine/runtime/libc_rt_256_winpair"
    SF_DEF="/home/sdark/vsa32/abstract-machine/runtime/softfloat_rt_256_winpair.s"
  else
    WP_LLC="-vsa32-nowin"
    WP_ASM="--no-win-pair"
    WP_EMU="--no-win-pair"
  fi
fi
LLC_EXTRA="${LLC_EXTRA-$LLC_EXTRA_DEF} $WIDTH_LLC $WP_LLC"
# 编译期目标内存档（与仿真器运行期 --mem-profile 不是同一参数）：
#   默认 slow：自动启用全部通过安全检查的异步预取候选（-vsa32-prefetch-policy=slow）。
#   VSA32_TARGET_MEM=fast|off|strict 可回退/切换；VSA32_PREFETCH_POLICY 优先于它。
TARGET_MEM=${VSA32_TARGET_MEM:-off}
TARGET_MEM=${VSA32_PREFETCH_POLICY:-$TARGET_MEM}
case "$TARGET_MEM" in
  slow)   TARGET_MEM_LLC="-vsa32-prefetch-policy=slow" ;;
  fast)   TARGET_MEM_LLC="-vsa32-prefetch-policy=fast" ;;
  off)    TARGET_MEM_LLC="-vsa32-prefetch-policy=off" ;;
  strict) TARGET_MEM_LLC="-vsa32-prefetch-policy=strict" ;;
  *) echo "run_bench.sh: unknown VSA32_TARGET_MEM/VSA32_PREFETCH_POLICY=$TARGET_MEM (use fast|slow|off|strict)" >&2; exit 1 ;;
esac
if [ -n "$TARGET_MEM_LLC" ]; then
  case " $LLC_EXTRA " in
    *" -vsa32-prefetch-policy="*) ;;
    *) LLC_EXTRA="$LLC_EXTRA $TARGET_MEM_LLC" ;;
  esac
fi
UNROLL_FLAGS=${UNROLL_FLAGS--funroll-loops -mllvm -unroll-allow-partial -mllvm -unroll-runtime -mllvm -unroll-partial-threshold=130}
CFLAGS_EXTRA=${CFLAGS_EXTRA:-}
LIBC_RT=${LIBC_RT:-$LIBC_DEF}
SOFTFLOAT_RT=${SOFTFLOAT_RT:-$SF_DEF}
OPT=${2:-$OPT_DEF}
ITER=${3:-}
WANTSIM=${4:-}
BOTH=${BOTH:-0}
if [ "$WANTSIM" = "--both" ] || [ "$WANTSIM" = "--sim" ] || [ "$BOTH" = "1" ]; then
  WANTSIM=--both
fi
OUT=${OUT:-$OUT_DEF}
mkdir -p "$OUT"

# Optional two-pass profile-guided if-conversion (PGO):
#   VSA32_IFCONV_PGO=1 bash run_bench.sh <bench> ...
#   1) build a training binary with -vsa32-disable-ifconv;
#   2) run it with --timing and --pc-profile to collect per-PC branch stats;
#   3) map PCs to (function, branch ordinal) with tools/ifconv_profile.py;
#   4) rebuild the real binary with -vsa32-ifconv-profile.
if [ "${VSA32_IFCONV_PGO:-0}" = "1" ] && [ "${VSA32_IFCONV_PGO_STAGE:-}" != "train" ]; then
  case " $LLC_EXTRA " in
    *" -vsa32-ifconv-profile="*) ;;
    *)
      TRAIN_OUT="$OUT/pgo_train"
      VSA32_IFCONV_PGO_STAGE=train OUT="$TRAIN_OUT" \
        LLC_EXTRA="$LLC_EXTRA -vsa32-disable-ifconv" \
        bash "$0" "$NAME" "$OPT" "$ITER" > "$OUT/pgo_train.log" 2>&1
      PROFILE_RAW="$OUT/ifconv.prof.raw"
      PROFILE="$OUT/ifconv.prof"
      "$EMU" $WIDTH_EMU $WP_EMU --windows "${VSA32_WINDOWS:-16}" --timing \
        --mem-profile "${VSA32_PGO_MEM:=ysyx}" --pc-profile "$PROFILE_RAW" \
        --max "${VSA32_PGO_MAX:-100000000}" "$TRAIN_OUT/all.bin" \
        > "$OUT/pgo_profile.log" 2>&1
      python3 "$VSA/ifconv_profile.py" "$TRAIN_OUT/all.s" "$PROFILE_RAW" "$PROFILE"
      LLC_EXTRA="$LLC_EXTRA -vsa32-ifconv-profile=$PROFILE"
      ;;
  esac
fi
INC="-I/home/sdark/vsa32/abstract-machine/runtime/include -I$BENCH/include -I$BENCH/coremark/include -I$BENCH/coremark/src -I$BENCH/microbench/include -I$BENCH/microbench/src"
COMMON="-ffreestanding -fno-builtin -w $INC"
LLVMFLAGS="-S -emit-llvm -target riscv32-unknown-elf -march=rv32im -mabi=ilp32"

LL_LIST=""
compile_source() {
  local src=$1 out=$2; shift 2
  clang $OPT $COMMON $UNROLL_FLAGS $CFLAGS_EXTRA "$@" $LLVMFLAGS "$src" -o "${out}.ll"
  LL_LIST="$LL_LIST ${out}.ll"
  if [ "$LTO" != "1" ]; then
    "$LLC" -march=vsa32 -mcpu=generic $LLC_EXTRA "${out}.ll" -o "${out}.s"
  fi
}

# Platform shim only (heap/halt/putch); the libc itself is linked from the
# prebuilt runtime/libc_rt/*.s modules by runtime/vsa_link.py below.
compile_source "$BENCH/libc/vlibc.c" "$OUT/vlibc"

case "$NAME" in
  coremark)
    DEFS="-DPERFORMANCE_RUN=1 -DITERATIONS=${ITER:-1}"
    ASMS="$OUT/vlibc.s"
    for s in core_list_join core_main core_matrix core_portme core_state core_util; do
      compile_source "$BENCH/coremark/src/$s.c" "$OUT/$s" $DEFS
      ASMS="$ASMS $OUT/$s.s"
    done
    ;;
  dhrystone)
    DEFS="-DNUMBER_OF_RUNS=${ITER:-2000}"
    compile_source "$BENCH/dhrystone/dry.c" "$OUT/dry" $DEFS
    ASMS="$OUT/vlibc.s $OUT/dry.s"
    ;;
  microbench)
    MCXX="-fno-exceptions -fno-rtti -fno-threadsafe-statics -std=c++11"
    MB="$BENCH/microbench/src"
    compile_source "$BENCH/microbench/mb_main.c" "$OUT/mb_main"
    compile_source "$MB/bench.c" "$OUT/bench" -Dmain=microbench_main
    ASMS="$OUT/vlibc.s $OUT/mb_main.s $OUT/bench.s"
    for pair in "qsort:$MB/qsort/qsort.c" "queen:$MB/queen/queen.c" \
                "bf:$MB/bf/bf.c" "fib:$MB/fib/fib.c" "sieve:$MB/sieve/sieve.c" \
                "lzip:$MB/lzip/lzip.c" "quicklz:$MB/lzip/quicklz.c" \
                "md5:$MB/md5/md5.c"; do
      name=${pair%%:*}; src=${pair#*:}
      compile_source "$src" "$OUT/$name"
      ASMS="$ASMS $OUT/$name.s"
    done
    for pair in "15pz:$MB/15pz/15pz.cc" "dinic:$MB/dinic/dinic.cc" "ssort:$MB/ssort/ssort.cc"; do
      name=${pair%%:*}; src=${pair#*:}
      clang++ $OPT $COMMON $MCXX $UNROLL_FLAGS $CFLAGS_EXTRA $LLVMFLAGS "$src" -o "$OUT/$name.ll"
      LL_LIST="$LL_LIST $OUT/$name.ll"
      if [ "$LTO" != "1" ]; then
        "$LLC" -march=vsa32 -mcpu=generic $LLC_EXTRA "$OUT/$name.ll" -o "$OUT/$name.s"
        ASMS="$ASMS $OUT/$name.s"
      fi
    done
    ;;
  *)
    echo "unknown benchmark $NAME"; exit 1;;
esac

if [ "$LTO" = "1" ]; then
  # Whole-program link: benchmark TUs + selected libc C sources in one module,
  # then run the O3 middle-end pipeline on the merged module so string/memory
  # helpers and other libc functions inline into the program before llc.
  for m in $LTO_LIBC; do
    clang $OPT $COMMON $UNROLL_FLAGS $CFLAGS_EXTRA $LLVMFLAGS \
      "/home/sdark/vsa32/abstract-machine/runtime/libc/$m.c" -o "$OUT/lto_$m.ll"
    LL_LIST="$LL_LIST $OUT/lto_$m.ll"
  done
  "$LLVM_LINK" -S $LL_LIST -o "$OUT/lto.ll"
  "$LLVM_OPT" -passes="$LTO_OPT_PASSES" $LTO_OPT_FLAGS -S "$OUT/lto.ll" -o "$OUT/lto_opt.ll"
  if [ "${LTO_TRIM:-1}" = "1" ]; then
    # Drop libc functions the program never reaches (internalize keeps main);
    # cycles are identical, code size shrinks substantially.
    "$LLVM_OPT" -passes='internalize,globaldce' -internalize-public-api-list=main \
      -S "$OUT/lto_opt.ll" -o "$OUT/lto_final.ll"
  else
    cp "$OUT/lto_opt.ll" "$OUT/lto_final.ll"
  fi
  "$LLC" -march=vsa32 -mcpu=generic $LLC_EXTRA "$OUT/lto_final.ll" -o "$OUT/program.s"
  ASMS="$OUT/program.s"
fi

# On-demand runtime linking: take the minimal closure of libc modules
# (runtime/libc_rt/*.s) plus softfloat_rt.s referenced by the benchmark
# objects, with each module's internal labels localised.
python3 "/home/sdark/vsa32/abstract-machine/runtime/vsa_link.py" --modules-dir "$LIBC_RT" \
  --stdio-float "$LIBC_RT/stdio_float.s" \
  --printf-float-stub "$LIBC_RT/stdio_float_stub.s" \
  --softfloat "$SOFTFLOAT_RT" --out "$OUT/rt.s" --print $ASMS
python3 "$BENCH/join_asm.py" "$OUT/all.s" "$CRT0" "$OUT/rt.s" $ASMS
cd "$VSA"
python3 vsa.py asm "$OUT/all.s" -o "$OUT/all.bin" $WIDTH_ASM $WP_ASM --list > "$OUT/all.lst"
echo "--- assembled: $(head -1 "$OUT/all.lst") ---"
echo "--- run (C emu) ---"
"$EMU" $WIDTH_EMU $WP_EMU "$OUT/all.bin" --max 100000000 | tee "$OUT/emu.log"
if [ "$WANTSIM" = "--both" ]; then
  echo "--- run (python sim) ---"
  python3 vsa.py run "$OUT/all.bin" --max 100000000 $WIDTH_ASM $WP_EMU | tee "$OUT/sim.log"
  CE=$(sed -n 's/^cycles=\([0-9]*\).*/\1/p' "$OUT/emu.log" | tail -1)
  CS=$(sed -n 's/^cycles=\([0-9]*\).*/\1/p' "$OUT/sim.log" | tail -1)
  if [ -z "$CE" ] || [ "$CE" != "$CS" ]; then
    echo "run_bench.sh: FAIL cycles mismatch C=$CE Python=$CS"
    exit 1
  fi
  echo "--- two simulators agree: cycles=$CE ---"
fi
