// VSA32 functional-only instruction interpreter.
// No timing/cache/branch-predictor/prefetch-timing model is exposed or used.
// It executes the ISA bundle-by-bundle with the reference functional core.
#include "core/cpu.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static const char *opt_value(int argc, char **argv, int *i, const char *name) {
    size_t n = strlen(name);
    if (strcmp(argv[*i], name) == 0) {
        if (*i + 1 >= argc) return NULL;
        return argv[++(*i)];
    }
    if (strncmp(argv[*i], name, n) == 0 && argv[*i][n] == '=')
        return argv[*i] + n + 1;
    return NULL;
}

static void usage(const char *a0) {
    fprintf(stderr,
        "usage: %s <program.bin> [options]\n"
        "  --width 128|256       package width (default 256)\n"
        "  --win-pair            enable window-pair ABI (default)\n"
        "  --no-win-pair         disable window-pair ABI\n"
        "  --windows N           hardware windows 8..16 (default 8)\n"
        "  --apb-areas N         APB areas 1..32 (default 8)\n"
        "  --apb-depth N         APB FIFO depth 1..16 (default 8)\n"
        "  --max N               max executed bundles (default 5000000)\n"
        "  --input FILE|-        UART16550 RX input stream\n"
        "  --trace-pc FILE       write committed pc per bundle\n"
        "  --stats               print dynamic functional stats\n", a0);
}

int main(int argc, char **argv) {
    const char *prog = NULL, *input_path = NULL, *trace_path = NULL;
    int width = 256, win_pair = -1, win_pair_explicit = 0;
    int windows = 8, apb_areas = 8, apb_depth = 8, stats = 0;
    unsigned long long max_steps = 5000000ULL;
    int max_explicit = 0;

    const char *wenv = getenv("VSA32_WIDTH");
    if (wenv && wenv[0] == '1' && strcmp(wenv, "128") == 0) width = 128;
    else if (wenv && wenv[0] == '2' && strcmp(wenv, "256") == 0) width = 256;
    const char *wp = getenv("VSA32_WIN_PAIR");
    if (wp && wp[0]) win_pair = strcmp(wp, "0") != 0;
    const char *ienv = getenv("VSA32_INPUT");
    if (ienv && ienv[0]) input_path = ienv;
    const char *senv = getenv("VSA32_STATS");
    if (senv && senv[0] && strcmp(senv, "0") != 0) stats = 1;

    for (int i = 1; i < argc; i++) {
        const char *v;
        if (strcmp(argv[i], "--width") == 0 && i + 1 < argc) {
            width = atoi(argv[++i]);
        } else if (strncmp(argv[i], "--width=", 8) == 0) {
            width = atoi(argv[i] + 8);
        } else if (strcmp(argv[i], "--win-pair") == 0) {
            win_pair = 1; win_pair_explicit = 1;
        } else if (strcmp(argv[i], "--no-win-pair") == 0) {
            win_pair = 0; win_pair_explicit = 1;
        } else if ((v = opt_value(argc, argv, &i, "--windows"))) {
            windows = atoi(v);
        } else if ((v = opt_value(argc, argv, &i, "--apb-areas"))) {
            apb_areas = atoi(v);
        } else if ((v = opt_value(argc, argv, &i, "--apb-depth"))) {
            apb_depth = atoi(v);
        } else if ((v = opt_value(argc, argv, &i, "--max"))) {
            max_steps = strtoull(v, NULL, 0); max_explicit = 1;
        } else if ((v = opt_value(argc, argv, &i, "--input"))) {
            input_path = v;
        } else if ((v = opt_value(argc, argv, &i, "--trace-pc"))) {
            trace_path = v;
        } else if (strcmp(argv[i], "--stats") == 0) {
            stats = 1;
        } else if (argv[i][0] != '-') {
            if (!prog) prog = argv[i];
            else { usage(argv[0]); return 1; }
        } else {
            fprintf(stderr, "unknown option: %s\n", argv[i]); usage(argv[0]); return 1;
        }
    }
    if (!prog) { usage(argv[0]); return 1; }
    if (width != 128 && width != 256) { fprintf(stderr, "bad width %d\n", width); return 1; }
    if (windows < 8 || windows > 16) { fprintf(stderr, "bad --windows\n"); return 1; }
    if (apb_areas < 1 || apb_areas > 32 || apb_depth < 1 || apb_depth > 16) {
        fprintf(stderr, "bad APB configuration\n"); return 1;
    }
    if (win_pair_explicit) { /* CLI wins over env */ }
    else if (win_pair < 0) win_pair = (width == 128);

    memset(&vsa_tcfg, 0, sizeof(vsa_tcfg)); // timing model permanently off
    vsa_nwindows = windows;
    vsa_apb_areas = apb_areas;
    vsa_apb_depth = apb_depth;
    if (vsa_set_width(width) != 0) { fprintf(stderr, "bad width\n"); return 1; }
    if (win_pair && width != 128 && width != 256) {
        fprintf(stderr, "win-pair requires width 128/256\n"); return 1;
    }
    vsa_win_pair = win_pair;
    cpu_reset();
    if (load_program(prog, 0x80000000u) != 0) {
        fprintf(stderr, "cannot load %s\n", prog); return 1;
    }
    if (input_path && uart_input_load(input_path) != 0) {
        fprintf(stderr, "cannot load input %s\n", input_path); return 1;
    }
    FILE *trace_fp = NULL;
    if (trace_path) {
        trace_fp = fopen(trace_path, "w");
        if (!trace_fp) { fprintf(stderr, "cannot open trace %s\n", trace_path); return 1; }
    }

    unsigned long long guard = 0;
    uint64_t limit = max_explicit ? max_steps : max_steps;
    while (!vsa_halted && guard < limit) {
        uint32_t pc0 = cpu.pc;
        int rc = isa_exec_once();
        if (rc != 0) break;
        if (trace_fp && vsa_last_commit)
            fprintf(trace_fp, "pc=%08x cycle=%llu\n", pc0,
                    (unsigned long long)vsa_last_issue);
        guard++;
    }
    if (trace_fp) fclose(trace_fp);
    printf("cycles=%llu  exit=%d  halted=%d  error=%d\n",
           (unsigned long long)cpu.cycle, vsa_exit_code, vsa_halted, vsa_error);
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
    }
    return 0;
}
