# VSA32 workbench top-level Makefile
VSA32_HOME             ?= /home/sdark/vsa32
VSA32_TOOLS            ?= $(VSA32_HOME)/tools
VSA32_RUNTIME          ?= $(VSA32_HOME)/abstract-machine/runtime
VSA32_LLC              ?= /home/sdark/llvm-build-vsa32/bin/llc
VSA32_EMU              := $(VSA32_HOME)/emu/vsa32/vsa32
VSA32_BUILD            ?= /home/sdark/vsa32/build
VSA32_BENCH            ?= $(VSA32_HOME)/am-kernels/benchmarks
VSA32_TIMING           ?= $(VSA32_HOME)/timing
VSA32_WIDTH            ?= 128
VSA32_WIN_PAIR         ?= 1
VSA32_KERNEL_WIN_PAIR  ?= $(VSA32_WIN_PAIR)
VSA32_MT_WIN_PAIR      ?= 0
VSA32_TARGET_MEM       ?= off
VSA32_PREFETCH_POLICY  ?= off
VSA32_DISABLE_IFCOV    ?= 0
VSA32_BOTH             ?= $(BOTH)
FCEUX_NVBOARD          ?= 1
FCEUX_MAXCYCLES        ?=
GAME                   ?= mario
FCEUX_BUILD_ONLY       ?= 0
VSA32_ENV = VSA32_HOME=$(VSA32_HOME) VSA32_TOOLS=$(VSA32_TOOLS) VSA32_RUNTIME=$(VSA32_RUNTIME) \
	VSA32_WIDTH=$(VSA32_WIDTH) VSA32_WIN_PAIR=$(VSA32_WIN_PAIR) \
	VSA32_TARGET_MEM=$(VSA32_TARGET_MEM) VSA32_PREFETCH_POLICY=$(VSA32_PREFETCH_POLICY) \
	VSA32_DISABLE_IFCOV=$(VSA32_DISABLE_IFCOV) VSA32_BUILD=$(VSA32_BUILD) \
	VSA32_NVBOARD=0 BOTH=$(VSA32_BOTH) VSA32_EMU=$(VSA32_EMU)

.PHONY: help vsa32 vsa32-help vsa32-check vsa32-c vsa32-bench vsa32-test \
        vsa32-regress vsa32-cpu-tests vsa32-timing vsa32-llc vsa32-libc vsa32-fceux \
        vsa32-fceux-am vsa32-fceux-char vsa32-kernel vsa32-clean

help: vsa32-help
vsa32: vsa32-help

vsa32-help:
	@echo "VSA32-128 workbench（目录结构仿 ysyx-workbench）"
	@echo ""
	@echo "  make vsa32-check                        检查工具链与目录"
	@echo "  make vsa32-c FILE=源文件.c [BOTH=1]     编译并运行 C"
	@echo "  make vsa32-c FILE=foo.c VSA32_NVBOARD=1 在 NVBoard 窗口里跑 C"
	@echo "  make vsa32-bench BENCH=coremark|dhrystone|microbench|all [BOTH=1] [ITER=N]"
	@echo "  make vsa32-test [BOTH=0]                汇编/单元测试（默认 C/Python 双仿真）"
	@echo "  make vsa32-regress [BOTH=1]             C 回归"
	@echo "  make vsa32-cpu-tests [BOTH=1]           ysyx cpu-tests（39 个 C 测试）"
	@echo "  make vsa32-timing                       C/Python 时序对拍"
	@echo "  make vsa32-llc                          重建 llc"
	@echo "  make vsa32-libc                         重建 AM runtime libc/softfloat"
	@echo "  make vsa32-fceux [FCEUX_NVBOARD=0 MAXCYCLES=N FCEUX_BUILD_ONLY=1]"
	@echo "                                          RT-Thread + FCEUX（msh 里输入 mario 启动）"
	@echo "  make vsa32-fceux-am [GAME=mario|tetris|...] 裸机 AM FCEUX（NVBoard 图形）"
	@echo "  make vsa32-fceux-char [GAME=mario|...]  裸机 AM FCEUX 字符终端版（无 NVBoard/SDL）"
	@echo "  make vsa32-kernel NAME=hello|typing-game|snake|demo|timer-test|... [NVBOARD=1] [MAXCYCLES=N] [MAINARGS=..]"
	@echo "                                          ysyx AM kernels（hello/typing-game/snake）"
	@echo "                                          yield-os/thread-os 默认 nowin（VSA32_MT_WIN_PAIR=1 强行 winpair），其余默认 winpair"
	@echo "  make vsa32-clean                        清空 $(VSA32_BUILD)"
	@echo ""
	@echo "子项目：abstract-machine/ am-kernels/ nemu/ nvboard/ fceux-am/ rt-thread-am/ llvm/ tools/ timing/ docs/"
	@echo "使用手册：$(VSA32_HOME)/README.md"

vsa32-check:
	@echo "=== VSA32 workbench check ==="
	@for f in "$(VSA32_LLC)" "$(VSA32_EMU)" "$(VSA32_TOOLS)/vsa.py" "$(VSA32_TOOLS)/run_c.sh" "$(VSA32_RUNTIME)/vsa_link.py" "$(VSA32_HOME)/bin/vsa32"; do \
		if [ -x "$$f" ] || [ -f "$$f" ]; then echo "OK   $$f"; else echo "MISS $$f"; exit 1; fi; \
	done
	@echo "layout: $(VSA32_HOME)  build: $(VSA32_BUILD)"

vsa32-c:
ifndef FILE
	$(error 错误：请指定源文件，例如 make vsa32-c FILE=foo.c)
endif
	@src="$(FILE)"; \
	if [ ! -f "$$src" ] && [ -f "$(VSA32_TOOLS)/$$src" ]; then src="$(VSA32_TOOLS)/$$src"; fi; \
	if [ ! -f "$$src" ]; then echo "错误：源文件不存在: $(FILE)"; exit 1; fi; \
	out="$(OUT)"; \
	if [ -z "$$out" ]; then out="$(VSA32_BUILD)/cprog"; \
	elif [ "$${out#*/}" = "$$out" ]; then out="$(VSA32_BUILD)/$$out"; fi; \
	VSA32_NO_RUN=$(if $(filter 1,$(NO_RUN)),1,0) \
	$(VSA32_ENV) VSA32_NVBOARD=$(VSA32_NVBOARD) bash "$(VSA32_TOOLS)/run_c.sh" "$$src" "$$out" "$(OPT)" $(if $(filter 1,$(VSA32_BOTH)),--both,)

vsa32-bench:
ifndef BENCH
	$(error 错误：请指定 BENCH，例如 make vsa32-bench BENCH=coremark)
endif
	@b="$(BENCH)"; \
	both=""; [ "$(VSA32_BOTH)" = "1" ] && both="--both"; \
	case "$$b" in \
	  all) $(VSA32_ENV) bash "$(VSA32_BENCH)/run_all_bench.sh" $$both ;; \
	  coremark|dhrystone|microbench) \
	    opt="$(OPT)"; [ -z "$$opt" ] && opt="-O1"; \
	    it="$(ITER)"; \
	    if [ -z "$$it" ]; then case "$$b" in coremark) it=1;; dhrystone) it=2000;; microbench) it=0;; esac; fi; \
	    $(VSA32_ENV) bash "$(VSA32_BENCH)/run_bench.sh" "$$b" "$$opt" "$$it" $$both ;; \
	  *) echo "错误：BENCH 只能是 coremark|dhrystone|microbench|all"; exit 1;; \
	esac

vsa32-test:
	$(VSA32_ENV) bash "$(VSA32_TOOLS)/run_test_128.sh" $(if $(filter 0,$(VSA32_BOTH)),--c-only,--both)

vsa32-cpu-tests:
	$(VSA32_ENV) bash "$(VSA32_HOME)/am-kernels/tests/cpu-tests/run_cpu_tests.sh" $(if $(filter 1,$(VSA32_BOTH)),--both,)

vsa32-regress:
	$(VSA32_ENV) bash "$(VSA32_TOOLS)/run_regress_128.sh" $(if $(filter 1,$(VSA32_BOTH)),--both,)

vsa32-timing:
	@$(MAKE) --no-print-directory vsa32-bench BENCH=all VSA32_BOTH=0
	$(VSA32_ENV) bash "$(VSA32_TIMING)/check_c_py_128.sh"

vsa32-llc:
	ninja -C /home/sdark/llvm-build-vsa32 llc

vsa32-libc:
	@echo "=== rebuild AM runtime libc/softfloat (all-on default) ==="
	cd "$(VSA32_RUNTIME)" && $(VSA32_ENV) bash build_libc.sh && $(VSA32_ENV) bash build_softfloat.sh
	@echo "done: $(VSA32_RUNTIME)"

vsa32-fceux:
	@echo "=== VSA32-128 RT-Thread + FCEUX ==="
	@NVBOARD=$(FCEUX_NVBOARD) MAXCYCLES="$(FCEUX_MAXCYCLES)" BUILD_ONLY=$(FCEUX_BUILD_ONLY) \
	 bash "$(VSA32_HOME)/abstract-machine/os/run_fceux_rtos.sh"

vsa32-fceux-am:
	@echo "=== VSA32-128 bare-metal AM FCEUX (NVBoard GUI) ==="
	@GAME=$(GAME) NVBOARD=$(FCEUX_NVBOARD) MAXCYCLES="$(FCEUX_MAXCYCLES)" BUILD_ONLY=$(FCEUX_BUILD_ONLY) \
	 bash "$(VSA32_HOME)/abstract-machine/os/run_fceux_am.sh"

vsa32-fceux-char:
	@echo "=== VSA32-128 bare-metal AM FCEUX character mode ==="
	@GAME=$(GAME) FCEUX_CHAR=1 MAXCYCLES="$(FCEUX_MAXCYCLES)" BUILD_ONLY=$(FCEUX_BUILD_ONLY) \
	 bash "$(VSA32_HOME)/abstract-machine/os/run_fceux_am.sh"

vsa32-kernel:
	@test -n "$(NAME)" || { echo "用法: make vsa32-kernel NAME=hello|typing-game|snake [NVBOARD=1]"; exit 1; }
	@args="$(NAME)"; [ "$(NVBOARD)" = "1" ] && args="$$args --nvboard"; [ -n "$(MAXCYCLES)" ] && args="$$args --max $(MAXCYCLES)"; \
	 MAINARGS="$(MAINARGS)" $(VSA32_ENV) VSA32_NVBOARD=$(NVBOARD) VSA32_WIN_PAIR=$(VSA32_KERNEL_WIN_PAIR) VSA32_MT_WIN_PAIR=$(VSA32_MT_WIN_PAIR) bash "$(VSA32_HOME)/am-kernels/kernels/run_kernel.sh" $$args

vsa32-clean:
	@if [ "$(VSA32_BUILD)" = "/" ] || [ "$(VSA32_BUILD)" = "/home/sdark" ] || [ -z "$(VSA32_BUILD)" ]; then \
	  echo "错误：VSA32_BUILD 不安全"; exit 1; \
	fi
	rm -rf "$(VSA32_BUILD)"
	mkdir -p "$(VSA32_BUILD)"
