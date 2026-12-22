#ifndef CPU_H
#define CPU_H

#include <stdint.h>
#include <stddef.h>

#define MEM_SIZE (128 * 1024 * 1024)  // 128MB
#define MEM_BASE 0x80000000u

#define NR_WINDOWS 8
#define MAX_WINDOWS 16
#define MAX_SHARED (MAX_WINDOWS + 1)
#define NR_SHARED MAX_SHARED
#define NR_LOCALS 8
#define NR_SREG 256
#define NR_STREAMS 32
#define APB_FIFO_DEPTH 16
#define AAU_MREGS 8
#define NR_CSR 24

// v0.12: State.csr[] 存储槽索引（与 vsa.py 相同；计数器/只读常量动态读取）
enum {
  CSR_MSTATUS = 0, CSR_MIE = 1, CSR_MTVEC = 2, CSR_MSCRATCH = 3,
  CSR_MEPC = 4, CSR_MCAUSE = 5, CSR_MTVAL = 6,
  CSR_MEDELEG = 7, CSR_MIDELEG = 8, CSR_MCOUNTEREN = 9, CSR_MSTATUSH = 10,
  CSR_MCOUNTINHIBIT = 11,
  CSR_SSTATUS = 12, CSR_SIE = 13, CSR_STVEC = 14, CSR_SCOUNTEREN = 15,
  CSR_SSCRATCH = 16, CSR_SEPC = 17, CSR_SCAUSE = 18, CSR_STVAL = 19,
  CSR_SIP = 20, CSR_SATP = 21, CSR_PMPCFG0 = 22, CSR_PMPADDR0 = 23,
};

// v0.13: 平台外设（CLINT / UART16550）
#define CLINT_BASE 0x02000000u
#define CLINT_END 0x0200C000u
#define CLINT_MSIP 0x02000000u
#define CLINT_MTIMECMP 0x02004000u
#define CLINT_MTIME 0x0200BFF8u
#define UART_BASE 0x10000000u
#define UART_END 0x10000020u
// VSA32 GPIO-style input device (raw SDL scancode + keydown queue):
//   +0 read: status (1 if an event is queued)
//   +1 read: scancode (pops the event, latches its keydown bit)
//   +2 read: latched keydown
#define INPUT_BASE 0x10100000u
#define INPUT_END  0x10100010u
// Host monotonic real-time microseconds (latch at +0, 64-bit little endian).
#define RTIME_BASE 0x10100020u
#define RTIME_END  0x10100030u
// VSA32 GPU: linear RGB32 framebuffer aperture + present trigger.
#define GPU_FB_BASE 0x30000000u
#define GPU_FB_W 640
#define GPU_FB_H 480
#define GPU_FB_SIZE (GPU_FB_W * GPU_FB_H * 4u)
#define GPU_FB_END (GPU_FB_BASE + GPU_FB_SIZE)
#define GPU_CTRL_BASE 0x30200000u
#define GPU_CTRL_END  0x30200040u

// 异步预取流（APB area）
typedef struct {
  uint32_t fifo[APB_FIFO_DEPTH];
  int nfifo;
  int active, done, err;
  uint32_t base, stride, count, nxt, ctrl;
} ApbStream;

// CPU 状态
typedef struct {
  uint32_t g[8];                     // 全局 g0-g7（g0 恒 0）
  uint32_t shared[MAX_SHARED][8];     // 共享组（ins/outs 重叠用）
  uint32_t locals[MAX_WINDOWS][NR_LOCALS]; // 每窗 8 个局部槽（旋转区）
  uint8_t pbank[MAX_WINDOWS];         // 每窗 8-bit 谓词 bank（旋转最多 8 slot）
  uint32_t sreg[NR_SREG];            // 特殊寄存器（含旋转配置）
  uint8_t cw;                        // 当前窗口号 0..7
  ApbStream stream[NR_STREAMS];      // APB 异步预取（32 areas）
  uint32_t pc;
  uint64_t cycle;
  // v0.12/v0.13: CSR 文件、定时器/CLINT 状态、UART16550 寄存器
  uint32_t csr[NR_CSR];
  uint64_t mtimecmp;   // 复位为全 1（无挂起定时器）
  uint64_t time_off;   // mtime = cycle + time_off (mod 2^64)
  uint64_t instret;    // 退休的 lane 指令数
  uint32_t msip;
  uint8_t uart[8];
  uint32_t winpair_tgt;  // opt-in: cancelled JAL/JALR target on paired WIN trap
  // v0.11 programmable AAU microprogram engine
  int aau_on, aau_done, aau_err;
  uint32_t aau_start, aau_pc;
  uint32_t aau_reg[AAU_MREGS];
  int aau_pf_active, aau_pf_area;
  uint32_t aau_pf_rem, aau_pf_addr, aau_pf_stride, aau_pf_ctrl;
} CPU_State;

extern int vsa_nwindows;  // total hardware windows (default 8; user 0..N-2, trap N-1)
extern uint8_t mem[MEM_SIZE];
extern CPU_State cpu;

// 运行状态
extern int vsa_halted;
extern int vsa_error;
extern int vsa_exit_code;
extern int vsa_trap_cause;
extern int vsa_trap_info;
extern int vsa_mem_stall;   // --mem-stall N (default 0 = baseline timing)

// VSA32-128 width mode (--width 128 / env VSA32_WIDTH; default 256).
// Layout globals let one binary emulate both widths; 256 is unchanged.
extern int vsa_width;           // 256 (default) or 128
extern int vsa_bsz;             // 32 or 16 bytes per package
extern int vsa_nb, vsa_np, vsa_nx;
extern int vsa_p_off, vsa_x_off, vsa_l_off, vsa_l_bits;
extern uint32_t vsa_pc_inc, vsa_pc_mask;
extern int vsa_apb_areas;
extern int vsa_apb_depth;
extern int vsa_dcache_enable;
extern int vsa_dcache_line_bits;
extern int vsa_dcache_set_bits;
extern int vsa_dcache_ways;
extern int vsa_dcache_hit_lat;
int vsa_set_width(int width);
void vsa_branch_profile_dump(const char *path);   // 0 ok, -1 unsupported
// Opt-in 128 window ABI: exact `jal r15,target | win 1` and
// `jalr r0,r31,0 | win -1` bundles are accepted atomically (default off).
extern int vsa_win_pair;

// 初始化 / 加载
void cpu_reset(void);
int load_program(const char *filename, uint32_t base_addr);

// 执行 1 个 bundle（返回 0 继续，1 停机/终止）
int isa_exec_once(void);
int lite_exec_once(void);   // --lite lightweight interpreter (falls back for X/SYS)

// 内存（平坦 32-bit，小端）
uint32_t mem_read(uint32_t addr, int len);
uint32_t mem_read_plain(uint32_t addr, int len);  // v0.15: RAM only, no MMIO effects
void mem_write(uint32_t addr, uint8_t byte);

// v0.15: valid rotation configuration (invalid => rotation disabled/identity)
int rot_num_valid(const CPU_State *s);
int rot_pred_valid(const CPU_State *s);

// 旋转感知的寄存器访问
uint32_t gpr_read(const CPU_State *s, int idx);
void gpr_write(CPU_State *s, int idx, uint32_t v);
int pred_read(const CPU_State *s, int p);
void pred_write(CPU_State *s, int p, int v);
uint32_t sreg_read(const CPU_State *s, int idx);

// APB 流补充（把剩余记录填进 FIFO）
void apb_refill(CPU_State *s, int area);

// 符号扩展 helper（exec 也用）
int32_t vsa_sext(uint32_t v, int bits);

// v0.12 CSR / 陷阱 helper
int csr_impl_addr(uint32_t addr);
int csr_is_readonly(uint32_t addr);
uint32_t csr_read_val(const CPU_State *s, uint32_t addr);
void csr_write_val(CPU_State *s, uint32_t addr, uint32_t val);
void take_rv_trap(CPU_State *s, uint32_t pc, uint32_t code, uint32_t tval);

// v0.13 CLINT / UART
int mem_is_mmio(uint32_t addr, int size);
void dev_write(CPU_State *s, uint32_t addr, int size, uint32_t val);
int timer_pending(const CPU_State *s);

// v0.14 UART RX input injection (device-level state, NOT part of CPU_State:
// bundle copies must not duplicate or roll back the input stream).
//   --input <file> | - (stdin) | env VSA32_INPUT; default: empty stream.
// RBR reads consume bytes at bundle commit (a trapping bundle consumes none).
int uart_input_load(const char *path);   // 0 ok, -1 error
void uart_input_reset(void);
void uart_input_begin_bundle(void);      // clear speculative RBR reads
void uart_input_commit_bundle(void);     // pop them (called on commit)
int uart_input_avail(void);              // DR: committed stream non-empty
size_t uart_input_remaining(void);

// NVBoard host bridge (optional at link time; weak no-op stubs in cpu.c).
extern int vsa_nvboard_enabled;          // set by main when --nvboard is active
extern uint32_t vsa_gpu_fb[GPU_FB_W * GPU_FB_H];  // host RGB32 framebuffer
extern uint8_t vsa_input_latch_down;

// ---------------- optional timing / pipeline / branch-prediction model ----
// Disabled by default (vsa_tcfg.enabled == 0): cycles stay 1 per bundle.
typedef struct {
  int enabled;
  int pipe;          // 5 or 6
  int resolve_mem;   // 0 = branch resolves in EX, 1 = in MEM
  int resolve_idx;   // flush bubbles = 2/3/4 (derived)
  int if_lat, load_lat, store_lat, mul_lat, div_lat, pf_lat;
  int pf_port_sep;   // 1 = prefetch engine uses its own port
  int pf_serial;     // 1 = serial engine (one transaction at a time)
  int pipe_fill;     // 1 = include initial pipeline fill cycles
  int wb_ports;      // GPR writeback ports (0 = unconstrained)
  int branch_model;  // 0 ideal, 1 static, 2 real, 3 calibrated
  int profile;       // 0 generic, 1 coremark, 2 microbench, 3 dhrystone
  int lc_entries;    // 0 disables loop counter
} VsaTimingCfg;

typedef struct {
  int kind;          // 1 bcc, 2 jal, 3 jalr
  uint32_t ipc;
  int imm, rd, rs1;
  int pred_taken;
  uint32_t pred_target;
  uint32_t pred_next;
  int lc_hit, lc_taken;
  int is_ret;
  int gsh_idx, loc_hist, gsh_pred, loc_pred, static_pred, dir_taken;
  int bhit, b_ret, b_jal, ihit;
  uint32_t b_tgt, itgt, ras_top;
  int ras_valid;
  int idu_fallback;
  uint32_t pc;
  int bsz;
} VsaPredInfo;

typedef struct {
  // dynamic state (reset by vsa_timing_reset)
  uint64_t port_free, eng_plan_end, eng_issue_end;
  uint64_t pf_last_end[32];
  uint64_t pf_start[32][16], pf_end[32][16];
  int pf_planned[32], pf_consumed[32];
  uint64_t gpr_ready[32];
  uint8_t gpr_type[32];
  uint64_t pred_ready[8];
  uint64_t sreg_ready[256];
  // predictor state (mirrors R1322IAe-9 tournament + BTB + RAS + IBTB + LC)
  uint8_t btb_valid[128], btb_static[128], btb_ret[128], btb_jal[128];
  uint32_t btb_tag[128], btb_tgt[128];
  uint8_t ibtb_valid[16];
  uint32_t ibtb_tag[16], ibtb_tgt[16];
  uint32_t ras[16];
  int ras_ptr;
  uint8_t ghr;
  uint8_t gsh[256], lht[64], locpht[64], sel[256], selvalid[256];
  uint8_t lc_valid[8], lc_conf[8], lc_cnt[8], lc_trip[8];
  uint32_t lc_tag[8];
  int lc_n, lc_idx_bits;
  int cal_n[3], cal_dir[3], cal_tgt[3];
  // stats
  uint64_t st_base, st_fill, st_fetch, st_loaduse, st_muldiv, st_wb;
  uint64_t st_serialize, st_other;
  uint64_t st_memport, st_mova, st_branch, st_redirect;
  uint64_t bcc_n, bcc_dir, bcc_tgt, bcc_tot;
  uint64_t jal_n, jal_dir, jal_tgt, jal_tot;
  uint64_t ret_n, ret_dir, ret_tgt, ret_tot;
  uint64_t ind_n, ind_dir, ind_tgt, ind_tot;
  uint64_t mispred, flush_cycles, lc_hit, lc_used, lc_used_ok, lc_upd;
} VsaTiming;

extern VsaTimingCfg vsa_tcfg;
extern VsaTiming vsa_tm;
extern uint64_t vsa_timing_now;
extern unsigned long long vsa_win_max_depth, vsa_win_pushes, vsa_win_pops;
extern int vsa_last_commit;
extern uint64_t vsa_last_issue;
void vsa_timing_reset(void);
void vsa_timing_plan_new(int area, const ApbStream *s);
void vsa_timing_reset_stream(int area);
uint64_t vsa_timing_demand_inflight(uint64_t t);
void vsa_timing_shift_pf(uint64_t t, uint64_t d);
int vsa_bp_predict(int kind, uint32_t pc, uint32_t ipc, int32_t imm, int rd,
                   int rs1, int bsz, uint32_t align_mask, VsaPredInfo *info,
                   int ret_hint);
int vsa_bp_finish(const VsaPredInfo *info, int actual_taken,
                  uint32_t actual_target, uint32_t actual_nextpc);
void vsa_bp_count_ideal(int kind, int rd, int rs1, int imm, int ret_hint);

// 动态执行统计（--stats；默认只累计不输出，不影响行为/cycles/exit）
typedef struct {
  unsigned long long bundles;      // 已提交 bundle 数
  unsigned long long lanes;        // 已提交 lane 指令总数
  unsigned long long bcc;          // 执行的条件分支条数
  unsigned long long jal;          // 执行的 jal 条数
  unsigned long long jalr;         // 执行的 jalr 条数
  unsigned long long taken;        // taken 的条件分支条数
  unsigned long long guarded;      // 执行（pred 为真）的 guarded 指令数
  unsigned long long guarded_nop;  // 因 guard 为假被跳过的 guarded 指令数
  unsigned long long pcmp;         // 执行的 pcmp.r/pcmp.i 条数
  unsigned long long psel;         // 执行的 psel 条数
  unsigned long long pop;          // 执行的 pop 系列条数
  unsigned long long win;          // 执行的 win 条数
  unsigned long long loads;        // 执行的 B 车道 load 条数
  unsigned long long stores;       // 执行的 B 车道 store 条数
  unsigned long long mova;         // 执行的 mova 条数
  // APB / fapb 引擎动态统计（--stats 且 --timing 时随 apb: 行输出）
  unsigned long long pf_refills;   // apb_refill 调用次数（流补充）
  unsigned long long pf_full;      // FIFO 满且有剩余元素，生产者被背压的次数
  unsigned long long pf_max_fifo;  // FIFO 最大占用（<=16）
  unsigned long long pf_requests;  // 压入 FIFO 的预取元素总数
  unsigned long long pf_bytes;     // 预取压入 FIFO 的总字节数（元素宽度求和）
  unsigned long long pf_consumed;  // MOVA 从 FIFO 取走的元素总数
  unsigned long long pf_under;     // MOVA 遇空 FIFO（APB_UNDERRUN，cause 4）次数
  unsigned long long pf_errors;    // 流/AAU APB_ERROR（ctrl=3 或地址未对齐）次数
  unsigned long long aau_bp;       // AAU 泵因 FIFO 满停止的次数（微程序背压）
  unsigned long long pf_areas;     // 被流/AAU 使用过的 area 位图（32-bit）
} VsaStats;
extern VsaStats vsa_stats;

#endif
