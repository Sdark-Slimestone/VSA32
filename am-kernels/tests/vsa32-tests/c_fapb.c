/* v0.11 可编程预取微程序（fapb）C 级验证（内联汇编 + 静态微程序数据）：
 *   1. 2D 行循环预取：8x8 int（行宽 32B），微程序每行 PF 8 条（FIFO 深
 *      8，背压），ADD_BASE 推进到下一行，DJNZ 循环 8 行；主循环 64 次
 *      MOVA 取数。用 SET_R + ADD_R + DJNZ 组合出 8 行计数。
 *   2. 多 area 微程序：area0/area1 的 CTRL/STRIDE/COUNT 由 fapb 设置（BASE 由
 *      SRWR 预置），PF 0 / PF 1 两流，主循环交错 MOVA 0/1。
 *   3. EAP：启动 100 行流后立即 EAP，FIFO 中已有 8 条（1..8）可继续消费；
 *      EAP 后再次 BAP 另一段微程序（area1）应成功——若引擎未停 BAP 会 trap 5。
 * A/B 对照：-DFAPB_PLAIN 把 run_2d 换成普通双重循环（配合 llc
 * -vsa32-disable-prefetch 测不带微程序的基线）；-DFAPB_AB 只跑 run_2d。
 */
#include "vsa.h"

#define MAT_R 8
#define MAT_C 8
static int matrix[MAT_R * MAT_C] = {
    1, 2, 3, 4, 5, 6, 7, 8,
    9, 10, 11, 12, 13, 14, 15, 16,
    17, 18, 19, 20, 21, 22, 23, 24,
    25, 26, 27, 28, 29, 30, 31, 32,
    33, 34, 35, 36, 37, 38, 39, 40,
    41, 42, 43, 44, 45, 46, 47, 48,
    49, 50, 51, 52, 53, 54, 55, 56,
    57, 58, 59, 60, 61, 62, 63, 64
};
static int v8a[8] = {1, 2, 3, 4, 5, 6, 7, 8};
static int v8b[8] = {10, 20, 30, 40, 50, 60, 70, 80};
static int eap_src[16] = {1, 2, 3, 4, 5, 6, 7, 8,
                          9, 10, 11, 12, 13, 14, 15, 16};
static int eap_src2[4] = {7, 11, 13, 17};

/* 8 行 x 8 记录：r0 = 7+1 = 8；PF0; ADD_BASE 0,32 (8 int = 行宽); DJNZ -3; STOP */
static const uint32_t prog_2d[] __attribute__((aligned(8))) = {
    VSA_FAPB_SET_R(0, 7),
    VSA_FAPB_ADD_R(0, 1),
    VSA_FAPB_PF(0),
    VSA_FAPB_ADD_BASE(0, 32),
    VSA_FAPB_DJNZ(0, -3),
    VSA_FAPB_STOP(),
};

/* 多 area：fapb 设置 area0/1 的 CTRL/STRIDE/COUNT，PF 0 与 PF 1 各 8 条 */
static const uint32_t prog_multi[] __attribute__((aligned(8))) = {
    VSA_FAPB_SET_CTRL(0, 2),
    VSA_FAPB_SET_STRIDE(0, 4),
    VSA_FAPB_SET_COUNT(0, 8),
    VSA_FAPB_SET_CTRL(1, 2),
    VSA_FAPB_SET_STRIDE(1, 4),
    VSA_FAPB_SET_COUNT(1, 8),
    VSA_FAPB_PF(0),
    VSA_FAPB_PF(1),
    VSA_FAPB_STOP(),
};

/* EAP 测试：r0 = 90+10 = 100 行；PF0; ADD_BASE 0,32 (8 int = 行宽); DJNZ -3; STOP */
static const uint32_t prog_eap[] __attribute__((aligned(8))) = {
    VSA_FAPB_SET_R(0, 90),
    VSA_FAPB_ADD_R(0, 10),
    VSA_FAPB_PF(0),
    VSA_FAPB_ADD_BASE(0, 32),
    VSA_FAPB_DJNZ(0, -3),
    VSA_FAPB_STOP(),
};

/* EAP 后重启用：单条 PF 1（参数由 SREG 预置）+ STOP */
static const uint32_t prog_small[] __attribute__((aligned(8))) = {
    VSA_FAPB_PF(1),
    VSA_FAPB_STOP(),
};

#define EXPECT_2D 2080  /* 1+2+...+64 */

static int run_2d(void) {
#ifdef FAPB_PLAIN
    volatile int vr = MAT_R, vc = MAT_C;
    int rows = vr, cols = vc;
    int s = 0;
#pragma clang loop unroll(disable)
    for (int r = 0; r < rows; r++) {
        const int *p = matrix + r * cols;
#pragma clang loop unroll(disable)
        for (int c = 0; c < cols; c++)
            s += p[c];
    }
    return s;
#else
    vsa_srwr(64 + 4 * 0 + 0, (int)matrix);
    vsa_srwr(64 + 4 * 0 + 1, 4);
    vsa_srwr(64 + 4 * 0 + 2, MAT_C);
    vsa_srwr(64 + 4 * 0 + 3, 2);
    vsa_bap((int)prog_2d);
    int s = 0;
    for (int i = 0; i < MAT_R * MAT_C; i++)
        s += vsa_mova(0);
    vsa_eap();
    return s;
#endif
}

#ifndef FAPB_AB
static int test_multi(void) {
    vsa_srwr(64 + 4 * 0 + 0, (int)v8a);
    vsa_srwr(64 + 4 * 1 + 0, (int)v8b);
    vsa_bap((int)prog_multi);
    int s = 0;
    for (int i = 0; i < 8; i++) {
        s += vsa_mova(0);
        s += vsa_mova(1);
    }
    vsa_eap();
    return s;  /* 36 + 360 = 396 */
}

static int test_eap(void) {
    vsa_srwr(64 + 4 * 0 + 0, (int)eap_src);
    vsa_srwr(64 + 4 * 0 + 1, 4);
    vsa_srwr(64 + 4 * 0 + 2, 8);
    vsa_srwr(64 + 4 * 0 + 3, 2);
    vsa_bap((int)prog_eap);
    vsa_eap();  /* FIFO 已装入前一行 8 条 = 1..8（FIFO 满深度）；引擎停 */
    int s = 0;
    for (int i = 0; i < 8; i++)
        s += vsa_mova(0);
    if (s != 36)
        return -1;
    /* EAP 已停引擎：重新 BAP 应成功（否则 APB_ERROR trap 5） */
    vsa_srwr(64 + 4 * 1 + 0, (int)eap_src2);
    vsa_srwr(64 + 4 * 1 + 1, 4);
    vsa_srwr(64 + 4 * 1 + 2, 3);
    vsa_srwr(64 + 4 * 1 + 3, 2);
    vsa_bap((int)prog_small);
    int t = 0;
    for (int i = 0; i < 3; i++)
        t += vsa_mova(1);
    vsa_eap();
    if (t != 7 + 11 + 13)
        return -2;
    return s + t;  /* 36 + 31 = 67 */
}
#endif

int main(void) {
    if (run_2d() != EXPECT_2D)
        return 1;
#ifndef FAPB_AB
    if (test_multi() != 396)
        return 2;
    if (test_eap() != 67)
        return 3;
#endif
    return 0;
}
