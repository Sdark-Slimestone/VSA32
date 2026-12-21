# VSA32 workbench environment (source this file)
export VSA32_HOME=/home/sdark/vsa32
export VSA32_PROJECT=/home/sdark/cpu_project   # separate basic RTL project
export VSA32_TOOLS=${VSA32_TOOLS:-$VSA32_HOME/tools}
export VSA32_AM=${VSA32_AM:-$VSA32_HOME/abstract-machine/am}
export VSA32_RUNTIME=${VSA32_RUNTIME:-$VSA32_HOME/abstract-machine/runtime}
export VSA32_OS=${VSA32_OS:-$VSA32_HOME/abstract-machine/os}
export VSA32_EMU_DIR=$VSA32_HOME/emu/vsa32
export VSA32_KERNELS=${VSA32_KERNELS:-$VSA32_HOME/am-kernels}
export VSA32_LLC=${VSA32_LLC:-/home/sdark/llvm-build-vsa32/bin/llc}
export VSA32_EMU=$VSA32_EMU_DIR/vsa32
export VSA32_BUILD=${VSA32_BUILD:-$VSA32_HOME/build}
export FCEUX_SRC=${FCEUX_SRC:-$VSA32_HOME/fceux-am}
export RTT_ROOT=${RTT_ROOT:-$VSA32_HOME/rt-thread-am}
export NVBOARD_HOME=${NVBOARD_HOME:-$VSA32_HOME/nvboard}
# 默认全开档：128 位、窗口调用/返回同包、slow 自动预取、谓词/ifconv
export VSA32_WIDTH=${VSA32_WIDTH:-128}
export VSA32_TARGET_MEM=${VSA32_TARGET_MEM:-slow}
export VSA32_PREFETCH_POLICY=${VSA32_PREFETCH_POLICY:-slow}
export VSA32_WIN_PAIR=${VSA32_WIN_PAIR:-1}
case ":$PATH:" in *":$VSA32_HOME/bin:"*) ;; *) export PATH="$VSA32_HOME/bin:$PATH";; esac
