#ifndef VSA_H
#define VSA_H
#include <stdint.h>
/* VSA32 自定义指令的 C 内联封装（借助 LLVM 内联汇编透传，由 vsa.py 汇编/打包） */

#define VSA_PCMP_BOOL(name, cond)                                          \
  static inline __attribute__((always_inline)) int vsa_##name(int a, int b) {                             \
    int r;                                                                 \
    asm volatile("li %0, 0\n\t"                                            \
                 "pcmp.r p1, %1, %2, " #cond "\n\t"                        \
                 "addi %0, g0, 1 ? p1"                                     \
                 : "=&r"(r)                                                \
                 : "r"(a), "r"(b));                                        \
    return r;                                                              \
  }
VSA_PCMP_BOOL(eq, eq)
VSA_PCMP_BOOL(ne, ne)
VSA_PCMP_BOOL(lt, lt)
VSA_PCMP_BOOL(ge, ge)
VSA_PCMP_BOOL(ltu, ltu)
VSA_PCMP_BOOL(geu, geu)
#undef VSA_PCMP_BOOL

/* 谓词选择：a<b ? x : y  */
static inline __attribute__((always_inline)) int vsa_sel_lt(int a, int b, int x, int y) {
  int r;
  asm volatile("pcmp.r p1, %1, %2, lt\n\t"
               "psel %0, %3, %4, p1"
               : "=&r"(r)
               : "r"(a), "r"(b), "r"(x), "r"(y));
  return r;
}

/* 谓词守卫运算：返回 x + (a<b ? y : 0) */
static inline __attribute__((always_inline)) int vsa_add_if_lt(int a, int b, int x, int y) {
  int r;
  asm volatile("mv %0, %3\n\t"
               "pcmp.r p1, %1, %2, lt\n\t"
               "add %0, %0, %4 ? p1"
               : "=&r"(r)
               : "r"(a), "r"(b), "r"(x), "r"(y));
  return r;
}

/* 特殊寄存器（sreg 立即数，0..255）
 * v0.10: AAU 配置编号 64 + 4*area + k（area 0..31），k=0 BASE,1 STRIDE,
 *        2 COUNT,3 CTRL；AAU_STATUS[area] 只读位于 192+area。
 * 下面带 "i" 约束的封装用宏而不是函数：-O0 下函数形参会先 alloca/load，
 * 不再满足内联汇编的立即数约束（v0.10 起 C 测试支持 -O0）。 */
#define vsa_srwr(sreg, v)                                                   \
  do {                                                                      \
    asm volatile("srwr %0, %1" : : "i"(sreg), "r"(v) : "memory");           \
  } while (0)
#define vsa_srrd(sreg)                                                      \
  ({                                                                        \
    int _vsa_r;                                                             \
    asm volatile("srrd %0, %1" : "=r"(_vsa_r) : "i"(sreg) : "memory");      \
    _vsa_r;                                                                 \
  })

/* APB 异步预取：AAU 寄存器编号 64+4*area+0..3 = BASE/STRIDE/COUNT/CTRL
 * （area 0..31；旧 64+8*area 映射在 v0.10 废弃） */
#define vsa_pfstrm(area)                                                    \
  do {                                                                      \
    asm volatile("pfstrm %0" : : "i"(area) : "memory");                     \
  } while (0)
#define vsa_pfend(area)                                                     \
  do {                                                                      \
    asm volatile("pfend %0" : : "i"(area) : "memory");                      \
  } while (0)
#define vsa_mova(area)                                                      \
  ({                                                                        \
    int _vsa_r;                                                             \
    asm volatile("mova %0, %1" : "=r"(_vsa_r) : "i"(area) : "memory");      \
    _vsa_r;                                                                 \
  })
#define vsa_wait(mask)                                                      \
  do {                                                                      \
    asm volatile("wait %0" : : "i"(mask) : "memory");                       \
  } while (0)

/* SWP 旋转推进：flags = {pred_t, pred_f, num_t, num_f} */
#define vsa_rot(flags)                                                      \
  do {                                                                      \
    asm volatile("rot %0" : : "i"(flags));                                  \
  } while (0)

/* ---------------- v0.11 可编程预取微程序（fapb） ----------------
 * 微程序存于内存：每条 8 字节 = word0(imm32), word1 = opcode | aux<<8，
 * 最多 32 条，基址 8 字节对齐。BAP 启动（rs1=程序地址），EAP 停止发射
 * （已入 FIFO 的记录保留）。VSA_FAPB_*() 宏展开为静态数组初始化器的两个
 * uint32_t 元素，例如：
 *   static const uint32_t prog[] __attribute__((aligned(8))) = {
 *     VSA_FAPB_SET_R(0, 4), VSA_FAPB_PF(0), VSA_FAPB_ADD_BASE(0, 32),
 *     VSA_FAPB_DJNZ(0, -3), VSA_FAPB_STOP() };
 * DJNZ 的 rel 是相对下一条指令的“指令条数”偏移（可负）。
 */
#define VSA_FAPB_OP_STOP       0
#define VSA_FAPB_OP_SET_BASE   1
#define VSA_FAPB_OP_SET_STRIDE 2
#define VSA_FAPB_OP_SET_COUNT  3
#define VSA_FAPB_OP_SET_CTRL   4
#define VSA_FAPB_OP_ADD_BASE   5
#define VSA_FAPB_OP_PF         6
#define VSA_FAPB_OP_SET_R      7
#define VSA_FAPB_OP_ADD_R      8
#define VSA_FAPB_OP_DJNZ       9
#define VSA_FAPB_W0(v) ((uint32_t)(v))
#define VSA_FAPB_W1(op, aux) \
  ((uint32_t)(op) | ((((uint32_t)(aux)) & 31u) << 8))
#define VSA_FAPB_STOP()             VSA_FAPB_W0(0), VSA_FAPB_W1(VSA_FAPB_OP_STOP, 0)
#define VSA_FAPB_SET_BASE(a, v)     VSA_FAPB_W0(v), VSA_FAPB_W1(VSA_FAPB_OP_SET_BASE, (a))
#define VSA_FAPB_SET_STRIDE(a, v)   VSA_FAPB_W0(v), VSA_FAPB_W1(VSA_FAPB_OP_SET_STRIDE, (a))
#define VSA_FAPB_SET_COUNT(a, v)    VSA_FAPB_W0(v), VSA_FAPB_W1(VSA_FAPB_OP_SET_COUNT, (a))
#define VSA_FAPB_SET_CTRL(a, v)     VSA_FAPB_W0(v), VSA_FAPB_W1(VSA_FAPB_OP_SET_CTRL, (a))
#define VSA_FAPB_ADD_BASE(a, v)     VSA_FAPB_W0(v), VSA_FAPB_W1(VSA_FAPB_OP_ADD_BASE, (a))
#define VSA_FAPB_PF(a)              VSA_FAPB_W0(0), VSA_FAPB_W1(VSA_FAPB_OP_PF, (a))
#define VSA_FAPB_SET_R(r, v)        VSA_FAPB_W0(v), VSA_FAPB_W1(VSA_FAPB_OP_SET_R, (r))
#define VSA_FAPB_ADD_R(r, v)        VSA_FAPB_W0(v), VSA_FAPB_W1(VSA_FAPB_OP_ADD_R, (r))
#define VSA_FAPB_DJNZ(r, rel)       VSA_FAPB_W0(rel), VSA_FAPB_W1(VSA_FAPB_OP_DJNZ, (r))

static inline __attribute__((always_inline)) void vsa_bap(int prog_addr) {
  asm volatile("bap %0" : : "r"(prog_addr) : "memory");
}
static inline __attribute__((always_inline)) void vsa_eap(void) {
  asm volatile("eap" : : : "memory");
}

#endif
