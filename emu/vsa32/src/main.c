#include "core/cpu.h"
#include "nvboard_bridge.h"
#include "tty_input.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int parse_mem_stall(const char *s) {
    char *end = NULL;
    long v = strtol(s, &end, 0);
    if (end == s || v <= 0)
        return 0;
    if (v > 1000000)
        v = 1000000;
    return (int)v;
}

static const char *opt_value(int argc, char **argv, int *i, const char *name) {
    size_t n = strlen(name);
    if (strcmp(argv[*i], name) == 0) {
        if (*i + 1 >= argc)
            return NULL;
        return argv[++(*i)];
    }
    if (strncmp(argv[*i], name, n) == 0 && argv[*i][n] == '=')
        return argv[*i] + n + 1;
    return NULL;
}

static void usage(const char *argv0) {
    fprintf(stderr,
            "用法: %s <program.bin> [--width 128] [--mem-stall N] [--max N] [--stats] [--input FILE] [--trace-pc FILE]\n"
            "  --width W      包宽：固定 128（16B 包，\n"
            "                 2B+1P+1X，PC+=16，分支目标 16B 对齐；也可 VSA32_WIDTH，CLI 优先）\n"
            "  --mem-stall N  每个含已执行 B 车道 LOAD/STORE 的 bundle 额外 N cycles；\n"
            "                 每次 MOVA 入口 FIFO 为空时额外 N cycles（默认 0 = 基线；\n"
            "                 也可用环境变量 VSA32_MEM_STALL，CLI 优先）\n"
            "  --max N       最多执行 N 个 bundle（默认 5000000）\n"
            "  --stats       结束时额外打印动态统计（默认关闭；也可 VSA32_STATS=1）\n"
            "  --input FILE  UART16550 RX 输入流（文件字节；'-' = stdin；也可\n"
            "                 VSA32_INPUT 环境变量，CLI 优先）。默认无输入：RBR=0、\n"
            "                 LSR.DR=0，旧程序输出与周期数不变\n"
            "  --trace-pc FILE  v0.15: 每提交一个 bundle 写一行 \"pc=XXXXXXXX cycle=N\"\n"
            "                 （cycle 为该 bundle 起始周期；陷阱/中断拍与停机拍不记）\n"
            "  --timing       启用可选 5/6 级流水线时序模型（默认关闭=旧 1 拍/包；\n"
            "                 也可 VSA32_TIMING=1）。默认内存配置 ysyx：if=1 load=48 store=36\n"
            "  --pipe 5|6     流水线级数（默认 5）\n"
            "  --branch-resolve ex|mem  分支解析级（默认 ex）\n"
            "  --branch-penalty N  覆盖分支误预测清空周期（默认按流水级/解析级）\n"
            "  --pc-profile FILE  输出每 PC 条件分支统计（--timing 时含误预测）\n"
            "  --mem-profile sram|ysyx|psram|flash  内存延时档（默认 ysyx）\n"
            "  --if-latency/--load-latency/--store-latency/--mul-latency/--div-latency/--pf-latency N\n"
            "  --pf-port shared|separate  预取引擎与主流水共享/独立数据端口（默认 shared）\n"
            "  --pipe-fill     计初始流水填充（按 pipe 级数增加周期）\n"
            "  --wb-ports N    GPR 写回端口数（0=不限制，默认；双发射参考可用 2）\n"
            "  --pf-engine pipelined|serial  预取引擎访存模型（默认 pipelined: 1 请求/拍；\n"
            "                 serial: 单笔阻塞，每元素占端口 pf_lat 拍）\n"
            "  --branch-model ideal|static|real|calibrated  分支预测模型（默认 real）\n"
            "  --branch-profile coremark|microbench|dhrystone|generic  校准档\n"
            "  --lc-entries N 循环计数器条目数（默认 4，0 关闭）\n"
            "  --win-pair     128 位默认支持调用切窗与返回退窗同包\n"
            "  --no-win-pair  关闭切窗同包（也可 VSA32_WIN_PAIR=0）\n"
            "  --nvboard      使用 NVBoard SDL 窗口（UART 终端/键盘/VGA；需编译时\n"
            "                 NVBOARD=1，也可环境变量 VSA32_NVBOARD=1）\n"
            "  --tty-input    不使用 NVBoard，从终端读键盘（SDL scancode 编码，自动模拟\n"
            "                 按下/松开；VSA32_TTY_INPUT=1 同样生效，VSA32_TTY_HOLD=周期）\n"
            "  --lite         使用轻量解释器（无时序模型；X车道/SYS/陷阱等自动回退原解释器）\n"
            "  --windows N    硬件寄存器窗口总数（8..16，默认 8；用户窗口 0..N-2，N-1 为陷阱窗）\n"
            "  --apb-areas N  APB 预取区数量（1..32，默认 8）\n"
            "  --apb-depth N  APB 每区 FIFO 深度（1..16，默认 8）\n"
            "  --dcache       启用计时用 D-cache（仅影响 --timing 周期；APB 预取仍绕过 cache）\n"
            "  --dcache-size KB   D-cache 容量（默认 16，2 的幂）\n"
            "  --dcache-ways N    D-cache 组相联度（默认 2，1..8）\n"
            "  --dcache-line B    行大小（默认 64，2 的幂）\n"
            "  --dcache-hit N    命中延迟（默认 2 cycles）\n"
            "  退出码: 0=正常 halt 或到 --max 上限干净截停（汇总 max-cycles-hit=1 标识截停）；"
            "2=执行错误/非零退出/异常终止\n",
            argv0);
}

int main(int argc, char *argv[]) {
    int mem_stall = 0;
    unsigned long long max_steps = 5000000ULL;
    int max_explicit = 0;
    int nvboard = 0;
    const char *nv_env = getenv("VSA32_NVBOARD");
    if (nv_env && nv_env[0] && strcmp(nv_env, "0") != 0)
        nvboard = 1;
    int tty_input = 0;
    const char *tty_env = getenv("VSA32_TTY_INPUT");
    if (tty_env && tty_env[0] && strcmp(tty_env, "0") != 0)
        tty_input = 1;
    int lite = 0;
    const char *lite_env = getenv("VSA32_LITE");
    if (lite_env && lite_env[0] && strcmp(lite_env, "0") != 0)
        lite = 1;
    int windows = 8;
    int apb_areas = 8, apb_depth = 8;
    int dcache_on = 0, dcache_size_kb = 16, dcache_ways = 2, dcache_line = 64, dcache_hit = 2;
    { const char *e = getenv("VSA32_APB_AREAS"); if (e && e[0]) apb_areas = atoi(e); }
    { const char *e = getenv("VSA32_APB_DEPTH"); if (e && e[0]) apb_depth = atoi(e); }
    const char *win_env = getenv("VSA32_WINDOWS");
    if (win_env && win_env[0]) {
        int w = atoi(win_env);
        if (w >= 8 && w <= 16) windows = w;
    }
    const char *prog = NULL;
    const char *env = getenv("VSA32_MEM_STALL");
    int stats = 0;
    const char *stats_env = getenv("VSA32_STATS");
    const char *input_path = NULL;
    const char *trace_pc_path = NULL;
    const char *input_env = getenv("VSA32_INPUT");
    int width = 128;
    int win_pair = -1;
    int win_pair_explicit = 0;
    int t_enable = 0, t_pipe = 5, t_resolve_mem = 0, t_profile = 1;
    int t_branch_penalty = -1;
    const char *pc_profile_path = NULL;
    int t_if = -1, t_load = -1, t_store = -1, t_mul = -1, t_div = -1, t_pf = -1;
    int t_pf_sep = 0, t_pf_serial = 1, t_pipe_fill = 0, t_wb_ports = 0;
    int t_branch = 2, t_bprofile = 0, t_lc = 4;
    const char *width_env = getenv("VSA32_WIDTH");
    const char *timing_env = getenv("VSA32_TIMING");
    const char *win_pair_env = getenv("VSA32_WIN_PAIR");
    if (timing_env && timing_env[0] && strcmp(timing_env, "0") != 0)
        t_enable = 1;
    if (width_env && width_env[0]) {
        char *wend = NULL;
        long wv = strtol(width_env, &wend, 0);
        if (wend == width_env || *wend != '\0' || wv != 128) {
            fprintf(stderr, "不支持的 VSA32_WIDTH: %s（只支持 128）\n", width_env);
            return 1;
        }
        width = (int)wv;
    }
    if (stats_env && stats_env[0] && strcmp(stats_env, "0") != 0)
        stats = 1;
    if (env)
        mem_stall = parse_mem_stall(env);
    if (input_env && input_env[0])
        input_path = input_env;

    for (int i = 1; i < argc; i++) {
        const char *v = NULL;
        if (strcmp(argv[i], "--width") == 0) {
            if (i + 1 >= argc) {
                usage(argv[0]);
                return 1;
            }
            const char *ws = argv[++i];
            char *wend = NULL;
            long wv = strtol(ws, &wend, 0);
            if (wend == ws || *wend != '\0' || wv != 128) {
                fprintf(stderr, "不支持的 --width: %s（只支持 128）\n", ws);
                return 1;
            }
            width = (int)wv;
        } else if (strncmp(argv[i], "--width=", 8) == 0) {
            const char *ws = argv[i] + 8;
            char *wend = NULL;
            long wv = strtol(ws, &wend, 0);
            if (wend == ws || *wend != '\0' || wv != 128) {
                fprintf(stderr, "不支持的 --width: %s（只支持 128）\n", ws);
                return 1;
            }
            width = (int)wv;
        } else if (strcmp(argv[i], "--mem-stall") == 0) {
            if (i + 1 >= argc) {
                usage(argv[0]);
                return 1;
            }
            mem_stall = parse_mem_stall(argv[++i]);
        } else if (strncmp(argv[i], "--mem-stall=", 12) == 0) {
            mem_stall = parse_mem_stall(argv[i] + 12);
        } else if (strcmp(argv[i], "--max") == 0) {
            if (i + 1 >= argc) {
                usage(argv[0]);
                return 1;
            }
            max_steps = strtoull(argv[++i], NULL, 0);
            max_explicit = 1;
        } else if (strncmp(argv[i], "--max=", 6) == 0) {
            max_steps = strtoull(argv[i] + 6, NULL, 0);
            max_explicit = 1;
        } else if (strcmp(argv[i], "--stats") == 0) {
            stats = 1;
        } else if (strcmp(argv[i], "--win-pair") == 0) {
            win_pair = 1; win_pair_explicit = 1;
        } else if (strcmp(argv[i], "--no-win-pair") == 0) {
            win_pair = 0; win_pair_explicit = 1;
        } else if (strcmp(argv[i], "--nvboard") == 0) {
            nvboard = 1;
        } else if (strcmp(argv[i], "--tty-input") == 0) {
            tty_input = 1;
        } else if (strcmp(argv[i], "--lite") == 0) {
            lite = 1;
        } else if (strcmp(argv[i], "--windows") == 0 && i + 1 < argc) {
            windows = atoi(argv[++i]);
        } else if ((v = opt_value(argc, argv, &i, "--apb-areas"))) {
            apb_areas = atoi(v);
        } else if ((v = opt_value(argc, argv, &i, "--apb-depth"))) {
            apb_depth = atoi(v);
        } else if (strcmp(argv[i], "--dcache") == 0) {
            dcache_on = 1;
        } else if ((v = opt_value(argc, argv, &i, "--dcache-size"))) {
            dcache_size_kb = atoi(v);
        } else if ((v = opt_value(argc, argv, &i, "--dcache-ways"))) {
            dcache_ways = atoi(v);
        } else if ((v = opt_value(argc, argv, &i, "--dcache-line"))) {
            dcache_line = atoi(v);
        } else if ((v = opt_value(argc, argv, &i, "--dcache-hit"))) {
            dcache_hit = atoi(v);
        } else if (strcmp(argv[i], "--input") == 0) {
            if (i + 1 >= argc) {
                usage(argv[0]);
                return 1;
            }
            input_path = argv[++i];
        } else if (strncmp(argv[i], "--input=", 8) == 0) {
            input_path = argv[i] + 8;
        } else if (strcmp(argv[i], "--trace-pc") == 0) {
            if (i + 1 >= argc) {
                usage(argv[0]);
                return 1;
            }
            trace_pc_path = argv[++i];
        } else if (strncmp(argv[i], "--trace-pc=", 11) == 0) {
            trace_pc_path = argv[i] + 11;
        } else if (strcmp(argv[i], "--timing") == 0) {
            t_enable = 1;
        } else if ((v = opt_value(argc, argv, &i, "--pipe"))) {
            t_pipe = atoi(v);
        } else if ((v = opt_value(argc, argv, &i, "--branch-resolve"))) {
            t_resolve_mem = (strcmp(v, "mem") == 0);
        } else if ((v = opt_value(argc, argv, &i, "--branch-penalty"))) {
            t_branch_penalty = atoi(v);
        } else if ((v = opt_value(argc, argv, &i, "--pc-profile"))) {
            pc_profile_path = v;
        } else if ((v = opt_value(argc, argv, &i, "--mem-profile"))) {
            if (strcmp(v, "sram") == 0) t_profile = 0;
            else if (strcmp(v, "ysyx") == 0) t_profile = 1;
            else if (strcmp(v, "psram") == 0) t_profile = 2;
            else if (strcmp(v, "flash") == 0) t_profile = 3;
            else { fprintf(stderr, "不支持的 --mem-profile: %s\n", v); return 1; }
        } else if ((v = opt_value(argc, argv, &i, "--if-latency"))) {
            t_if = atoi(v);
        } else if ((v = opt_value(argc, argv, &i, "--load-latency"))) {
            t_load = atoi(v);
        } else if ((v = opt_value(argc, argv, &i, "--store-latency"))) {
            t_store = atoi(v);
        } else if ((v = opt_value(argc, argv, &i, "--mul-latency"))) {
            t_mul = atoi(v);
        } else if ((v = opt_value(argc, argv, &i, "--div-latency"))) {
            t_div = atoi(v);
        } else if ((v = opt_value(argc, argv, &i, "--pf-latency"))) {
            t_pf = atoi(v);
        } else if ((v = opt_value(argc, argv, &i, "--pf-port"))) {
            t_pf_sep = (strcmp(v, "separate") == 0);
        } else if ((v = opt_value(argc, argv, &i, "--pf-engine"))) {
            t_pf_serial = (strcmp(v, "serial") == 0);
        } else if (strcmp(argv[i], "--pipe-fill") == 0) {
            t_pipe_fill = 1;
        } else if ((v = opt_value(argc, argv, &i, "--wb-ports"))) {
            t_wb_ports = atoi(v);
        } else if ((v = opt_value(argc, argv, &i, "--branch-model"))) {
            if (strcmp(v, "ideal") == 0) t_branch = 0;
            else if (strcmp(v, "static") == 0) t_branch = 1;
            else if (strcmp(v, "real") == 0) t_branch = 2;
            else if (strcmp(v, "calibrated") == 0) t_branch = 3;
            else { fprintf(stderr, "不支持的 --branch-model: %s\n", v); return 1; }
        } else if ((v = opt_value(argc, argv, &i, "--branch-profile"))) {
            if (strcmp(v, "generic") == 0) t_bprofile = 0;
            else if (strcmp(v, "coremark") == 0) t_bprofile = 1;
            else if (strcmp(v, "microbench") == 0) t_bprofile = 2;
            else if (strcmp(v, "dhrystone") == 0) t_bprofile = 3;
            else { fprintf(stderr, "不支持的 --branch-profile: %s\n", v); return 1; }
        } else if ((v = opt_value(argc, argv, &i, "--lc-entries"))) {
            t_lc = atoi(v);
        } else if (argv[i][0] == '-' && argv[i][1] == '-') {
            fprintf(stderr, "未知选项: %s\n", argv[i]);
            usage(argv[0]);
            return 1;
        } else if (!prog) {
            prog = argv[i];
        } else {
            usage(argv[0]);
            return 1;
        }
    }
    if (!prog) {
        usage(argv[0]);
        return 1;
    }

    vsa_mem_stall = mem_stall;
    {
        static const int prof[4][3] = {
            {1, 1, 1}, {1, 48, 36}, {48, 48, 36}, {140, 48, 36}
        };
        memset(&vsa_tcfg, 0, sizeof(vsa_tcfg));
        vsa_tcfg.enabled = t_enable;
        vsa_tcfg.pipe = (t_pipe == 6) ? 6 : 5;
        vsa_tcfg.resolve_mem = t_resolve_mem;
        vsa_tcfg.resolve_idx = (vsa_tcfg.pipe == 5 ? 2 : 3) + (t_resolve_mem ? 1 : 0);
        if (t_branch_penalty >= 0) vsa_tcfg.resolve_idx = t_branch_penalty;
        vsa_tcfg.if_lat = (t_if >= 0) ? t_if : prof[t_profile][0];
        vsa_tcfg.load_lat = (t_load >= 0) ? t_load : prof[t_profile][1];
        vsa_tcfg.store_lat = (t_store >= 0) ? t_store : prof[t_profile][2];
        vsa_tcfg.mul_lat = (t_mul >= 0) ? t_mul : 19;
        vsa_tcfg.div_lat = (t_div >= 0) ? t_div : 35;
        vsa_tcfg.pf_lat = (t_pf >= 0) ? t_pf : vsa_tcfg.load_lat;
        vsa_tcfg.pf_port_sep = t_pf_sep;
        vsa_tcfg.pf_serial = t_pf_serial;
        vsa_tcfg.pipe_fill = t_pipe_fill;
        vsa_tcfg.wb_ports = t_wb_ports > 0 ? t_wb_ports : 0;
        vsa_tcfg.branch_model = t_branch;
        vsa_tcfg.profile = t_bprofile;
        vsa_tcfg.lc_entries = t_lc;
    }
    if (windows < 8 || windows > 16) {
        fprintf(stderr, "--windows 必须在 8..16 之间\n");
        return 1;
    }
    if (apb_areas < 1 || apb_areas > 32) {
        fprintf(stderr, "--apb-areas 必须在 1..32 之间\n"); return 1;
    }
    if (apb_depth < 1 || apb_depth > 16) {
        fprintf(stderr, "--apb-depth 必须在 1..16 之间\n"); return 1;
    }
    vsa_nwindows = windows;
    vsa_apb_areas = apb_areas;
    vsa_apb_depth = apb_depth;
    vsa_dcache_enable = dcache_on;
    vsa_dcache_ways = dcache_ways;
    vsa_dcache_hit_lat = dcache_hit;
    if (dcache_on) {
      int lb = 0, sb = 0;
      int line = dcache_line, size = dcache_size_kb * 1024;
      if (line < 16 || (line & (line - 1))) { fprintf(stderr, "--dcache-line 必须为 >=16 的 2 的幂\n"); return 1; }
      if (dcache_ways < 1 || dcache_ways > 8) { fprintf(stderr, "--dcache-ways 必须 1..8\n"); return 1; }
      while ((1 << lb) < line) lb++;
      int sets = size / (line * dcache_ways);
      if (sets < 1) sets = 1;
      while ((1 << sb) < sets) sb++;
      if (sets > 512) sb = 9;
      vsa_dcache_line_bits = lb;
      vsa_dcache_set_bits = sb;
    }
    if (vsa_set_width(width) != 0) {
        fprintf(stderr, "不支持的包宽: %d（只支持 128）\n", width);
        return 1;
    }
    if (win_pair_env && win_pair_env[0] && !win_pair_explicit)
        win_pair = (strcmp(win_pair_env, "0") != 0);
    if (win_pair < 0) win_pair = 1;
    if (win_pair && width != 128) {
        fprintf(stderr, "--win-pair 仅支持 --width 128\n");
        return 1;
    }
    vsa_win_pair = win_pair;
    cpu_reset();
    if (vsa_tcfg.enabled && vsa_tcfg.pipe_fill)
        cpu.cycle = (uint64_t)vsa_tcfg.pipe;
    if (load_program(prog, 0x80000000u) != 0) {
        fprintf(stderr, "错误：无法加载程序 (文件: %s)\n", prog);
        return 1;
    }
    // v0.14: UART RX input stream (after cpu_reset, which clears it).
    if (input_path && uart_input_load(input_path) != 0) {
        fprintf(stderr, "错误：无法加载输入文件 (文件: %s)\n", input_path);
        return 1;
    }
    if (nvboard) {
#ifdef VSA_NVBOARD
        if (vsa_nvboard_init() != 0) {
            fprintf(stderr, "错误：NVBoard 初始化失败\n");
            return 1;
        }
        vsa_nvboard_enabled = 1;
        if (!max_explicit)
            max_steps = ~0ULL;  /* interactive window: run until window closed */
#else
        fprintf(stderr, "错误：本仿真器编译时未启用 NVBoard（make NVBOARD=1）\n");
        return 1;
#endif
    }

    if (tty_input) {
        if (vsa_tty_input_init() != 0) {
            fprintf(stderr, "错误：终端键盘初始化失败\n");
            return 1;
        }
        vsa_tty_input_enabled = 1;
        if (!max_explicit)
            max_steps = ~0ULL;
    }

    FILE *trace_fp = NULL;
    if (trace_pc_path) {
        trace_fp = fopen(trace_pc_path, "w");
        if (!trace_fp) {
            fprintf(stderr, "错误：无法打开 trace 文件 (文件: %s)\n", trace_pc_path);
            return 1;
        }
    }
    unsigned long long guard = 0;
    const int use_lite = lite && !vsa_tcfg.enabled && !stats && !trace_pc_path;
    while (!vsa_halted &&
           (vsa_tcfg.enabled ? cpu.cycle < max_steps : guard < max_steps)) {
        uint32_t pc0 = cpu.pc;
        int rc = use_lite ? lite_exec_once() : isa_exec_once();
        if (rc != 0) break;
        // v0.15: committed bundles only (a trap/interrupt step or a halting
        // SYS does not advance cycle and is not logged).
        if (trace_fp && vsa_last_commit)
            fprintf(trace_fp, "pc=%08x cycle=%llu\n", pc0,
                    (unsigned long long)vsa_last_issue);
        guard++;
        if (vsa_nvboard_enabled && (guard & 0x1FFFULL) == 0)
            vsa_nvboard_tick();
        if (vsa_tty_input_enabled && (guard & 0x3FFULL) == 0)
            vsa_tty_input_poll((unsigned long long)cpu.cycle);
    }
    if (trace_fp) fclose(trace_fp);
    if (pc_profile_path) vsa_branch_profile_dump(pc_profile_path);
    if (vsa_tty_input_enabled) {
        vsa_tty_input_shutdown();
        vsa_tty_input_enabled = 0;
    }
    if (vsa_nvboard_enabled) vsa_nvboard_shutdown();

    int max_cycles_hit = (!vsa_halted && !vsa_error && vsa_exit_code == 0 &&
                          (vsa_tcfg.enabled ? (uint64_t)cpu.cycle >= max_steps
                                            : guard >= max_steps)) ? 1 : 0;
    printf("cycles=%llu  exit=%d  halted=%d  error=%d  max-cycles-hit=%d\n",
           (unsigned long long)cpu.cycle, vsa_exit_code, vsa_halted, vsa_error,
           max_cycles_hit);
    {
        const char *ws = getenv("VSA32_WIN_STATS");
        if (ws && ws[0] && strcmp(ws, "0") != 0) {
            unsigned long long depth = vsa_win_max_depth + 6ULL;
            printf("win-stats: max_vwin_depth=%llu inferred_call_depth=%llu "
                   "pushes=%llu pops=%llu\n",
                   vsa_win_max_depth, depth, vsa_win_pushes, vsa_win_pops);
        }
    }
    if (vsa_error && vsa_trap_cause)
        printf("trap cause=%d info=%d\n", vsa_trap_cause, vsa_trap_info);
    if (stats) {
        double avg = vsa_stats.bundles ? (double)vsa_stats.lanes / (double)vsa_stats.bundles : 0.0;
        printf("stats: bundles=%llu lanes=%llu avg=%.2f bcc=%llu jal=%llu jalr=%llu "
               "taken=%llu guarded=%llu guarded_nop=%llu pcmp=%llu psel=%llu pop=%llu "
               "win=%llu loads=%llu stores=%llu mova=%llu\n",
               vsa_stats.bundles, vsa_stats.lanes, avg, vsa_stats.bcc, vsa_stats.jal,
               vsa_stats.jalr, vsa_stats.taken, vsa_stats.guarded, vsa_stats.guarded_nop,
               vsa_stats.pcmp, vsa_stats.psel, vsa_stats.pop, vsa_stats.win,
               vsa_stats.loads, vsa_stats.stores, vsa_stats.mova);
        if (vsa_tcfg.enabled) {
            static const char *pnames[] = {"sram", "ysyx", "psram", "flash"};
            static const char *mnames[] = {"ideal", "static", "real", "calibrated"};
            printf("timing: pipe=%d resolve=%s profile=%s if_lat=%d load_lat=%d "
                   "store_lat=%d mul_lat=%d div_lat=%d pf_lat=%d pf_port=%s "
                   "pf_engine=%s wb_ports=%d pipe_fill=%d branch_model=%s "
                   "lc_entries=%d\n",
                   vsa_tcfg.pipe, vsa_tcfg.resolve_mem ? "mem" : "ex",
                   pnames[t_profile], vsa_tcfg.if_lat, vsa_tcfg.load_lat,
                   vsa_tcfg.store_lat, vsa_tcfg.mul_lat, vsa_tcfg.div_lat,
                   vsa_tcfg.pf_lat, vsa_tcfg.pf_port_sep ? "separate" : "shared",
                   vsa_tcfg.pf_serial ? "serial" : "pipelined",
                   vsa_tcfg.wb_ports, vsa_tcfg.pipe_fill,
                   mnames[vsa_tcfg.branch_model], vsa_tm.lc_n);
            printf("timing_cycles: base=%llu fill=%llu fetch=%llu loaduse=%llu "
                   "muldiv=%llu wb=%llu serialize=%llu other=%llu memport=%llu "
                   "mova=%llu branch=%llu redirect=%llu\n",
                   (unsigned long long)vsa_tm.st_base,
                   (unsigned long long)vsa_tm.st_fill,
                   (unsigned long long)vsa_tm.st_fetch,
                   (unsigned long long)vsa_tm.st_loaduse,
                   (unsigned long long)vsa_tm.st_muldiv,
                   (unsigned long long)vsa_tm.st_wb,
                   (unsigned long long)vsa_tm.st_serialize,
                   (unsigned long long)vsa_tm.st_other,
                   (unsigned long long)vsa_tm.st_memport,
                   (unsigned long long)vsa_tm.st_mova,
                   (unsigned long long)vsa_tm.st_branch,
                   (unsigned long long)vsa_tm.st_redirect);
            printf("apb: refills=%llu full=%llu max_fifo=%llu aau_bp=%llu "
                   "areas=0x%x requests=%llu bytes=%llu consumed=%llu "
                   "underrun=%llu errors=%llu\n",
                   vsa_stats.pf_refills, vsa_stats.pf_full,
                   vsa_stats.pf_max_fifo, vsa_stats.aau_bp,
                   (unsigned)vsa_stats.pf_areas, vsa_stats.pf_requests,
                   vsa_stats.pf_bytes, vsa_stats.pf_consumed,
                   vsa_stats.pf_under, vsa_stats.pf_errors);
            printf("branch: bcc_n=%llu bcc_dir=%llu bcc_tgt=%llu bcc_tot=%llu "
                   "jal_n=%llu jal_dir=%llu jal_tgt=%llu jal_tot=%llu "
                   "ret_n=%llu ret_dir=%llu ret_tgt=%llu ret_tot=%llu "
                   "ind_n=%llu ind_dir=%llu ind_tgt=%llu ind_tot=%llu "
                   "mispred=%llu flush=%llu lc_hit=%llu lc_used=%llu "
                   "lc_ok=%llu lc_upd=%llu\n",
                   (unsigned long long)vsa_tm.bcc_n,
                   (unsigned long long)vsa_tm.bcc_dir,
                   (unsigned long long)vsa_tm.bcc_tgt,
                   (unsigned long long)vsa_tm.bcc_tot,
                   (unsigned long long)vsa_tm.jal_n,
                   (unsigned long long)vsa_tm.jal_dir,
                   (unsigned long long)vsa_tm.jal_tgt,
                   (unsigned long long)vsa_tm.jal_tot,
                   (unsigned long long)vsa_tm.ret_n,
                   (unsigned long long)vsa_tm.ret_dir,
                   (unsigned long long)vsa_tm.ret_tgt,
                   (unsigned long long)vsa_tm.ret_tot,
                   (unsigned long long)vsa_tm.ind_n,
                   (unsigned long long)vsa_tm.ind_dir,
                   (unsigned long long)vsa_tm.ind_tgt,
                   (unsigned long long)vsa_tm.ind_tot,
                   (unsigned long long)vsa_tm.mispred,
                   (unsigned long long)vsa_tm.flush_cycles,
                   (unsigned long long)vsa_tm.lc_hit,
                   (unsigned long long)vsa_tm.lc_used,
                   (unsigned long long)vsa_tm.lc_used_ok,
                   (unsigned long long)vsa_tm.lc_upd);
        }
    }

    return ((vsa_halted || max_cycles_hit) && vsa_exit_code == 0 && !vsa_error) ? 0 : 2;
}
