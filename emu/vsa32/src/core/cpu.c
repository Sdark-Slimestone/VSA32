#include "cpu.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "tty_input.h"

uint8_t mem[MEM_SIZE];
CPU_State cpu;
int vsa_nwindows = 8;
int vsa_apb_areas = 8;
int vsa_apb_depth = 8;
int vsa_dcache_enable = 0;
int vsa_dcache_line_bits = 6;
int vsa_dcache_set_bits = 7;
int vsa_dcache_ways = 2;
int vsa_dcache_hit_lat = 2;

int vsa_halted;
int vsa_error;
int vsa_exit_code;
int vsa_trap_cause;
int vsa_trap_info;
int vsa_mem_stall;
int vsa_win_pair = 0;
int vsa_width = 128;
int vsa_bsz = 16;
int vsa_nb = 2, vsa_np = 1, vsa_nx = 1;
int vsa_p_off = 72, vsa_x_off = 100, vsa_l_off = 120, vsa_l_bits = 8;
uint32_t vsa_pc_inc = 16u, vsa_pc_mask = ~15u;
VsaStats vsa_stats;

int vsa_set_width(int width) {
  if (width != 128)
    return -1;
  vsa_width = 128; vsa_bsz = 16;
  vsa_nb = 2; vsa_np = 1; vsa_nx = 1;
  vsa_p_off = 72; vsa_x_off = 100; vsa_l_off = 120; vsa_l_bits = 8;
  vsa_pc_inc = 16u; vsa_pc_mask = ~15u;
  return 0;
}

// ------------------------------------------------------- v0.14 UART RX input
// Device-level stream (not part of CPU_State).  Bytes are consumed at bundle
// commit: uart_rbr_read() peeks at pos+pending, uart_input_commit_bundle()
// advances pos.  LSR.DR reflects the committed stream (bundle-start state),
// matching "loads read the state before the bundle".
static uint8_t *uart_in_data;
static size_t uart_in_len;
static size_t uart_in_pos;      // committed read position
static size_t uart_in_pending;  // RBR bytes consumed by the current bundle
static unsigned vsa_nv_pending; // speculative RBR reads from NVBoard queue
int vsa_nvboard_enabled = 0;
uint32_t vsa_gpu_fb[GPU_FB_W * GPU_FB_H];
uint8_t vsa_input_latch_down = 0;

/* Weak stubs keep libvsa32/NPC builds free of SDL/NVBoard; when the emulator
 * is linked with vsa_nvboard.o the strong NVBoard versions win. */
__attribute__((weak)) int vsa_nvboard_uart_rx_avail(void) { return 0; }
__attribute__((weak)) int vsa_nvboard_uart_rx_peek(int idx) { (void)idx; return 0; }
__attribute__((weak)) void vsa_nvboard_uart_rx_drop(int n) { (void)n; }
__attribute__((weak)) void vsa_nvboard_uart_tx_byte(uint8_t ch) { (void)ch; }
__attribute__((weak)) int vsa_nvboard_key_avail(void) { return 0; }
__attribute__((weak)) int vsa_nvboard_key_pop(int *scancode, int *keydown) {
  (void)scancode; (void)keydown; return 0;
}
__attribute__((weak)) void vsa_nvboard_vga_present(const uint32_t *px, int w, int h) {
  (void)px; (void)w; (void)h;
}

void uart_input_reset(void) {
  free(uart_in_data);
  uart_in_data = NULL;
  uart_in_len = 0;
  uart_in_pos = 0;
  uart_in_pending = 0;
}

int uart_input_load(const char *path) {
  FILE *f;
  if (strcmp(path, "-") == 0) {
    f = stdin;
  } else {
    f = fopen(path, "rb");
  }
  if (!f) return -1;
  size_t cap = 4096, len = 0;
  uint8_t *buf = (uint8_t *)malloc(cap);
  if (!buf) {
    if (f != stdin) fclose(f);
    return -1;
  }
  for (;;) {
    if (len == cap) {
      cap *= 2;
      uint8_t *nb = (uint8_t *)realloc(buf, cap);
      if (!nb) {
        free(buf);
        if (f != stdin) fclose(f);
        return -1;
      }
      buf = nb;
    }
    size_t n = fread(buf + len, 1, cap - len, f);
    len += n;
    if (n == 0) break;
  }
  int bad = ferror(f);
  if (f != stdin) fclose(f);
  if (bad) {
    free(buf);
    return -1;
  }
  free(uart_in_data);
  uart_in_data = buf;
  uart_in_len = len;
  uart_in_pos = 0;
  uart_in_pending = 0;
  return 0;
}

int uart_input_avail(void) {
  if (uart_in_pos < uart_in_len) return 1;
  return vsa_nvboard_enabled && vsa_nvboard_uart_rx_avail() > 0;
}

size_t uart_input_remaining(void) {
  size_t n = uart_in_len - uart_in_pos;
  if (vsa_nvboard_enabled) n += (size_t)vsa_nvboard_uart_rx_avail();
  return n;
}

void uart_input_begin_bundle(void) {
  uart_in_pending = 0;
  vsa_nv_pending = 0;
}

void uart_input_commit_bundle(void) {
  uart_in_pos += uart_in_pending;
  if (uart_in_pos > uart_in_len) uart_in_pos = uart_in_len;
  uart_in_pending = 0;
  if (vsa_nv_pending) {
    vsa_nvboard_uart_rx_drop((int)vsa_nv_pending);
    vsa_nv_pending = 0;
  }
}

// Read RBR (offset 0, DLAB=0): next byte, consumed at commit; 0 if empty.
static uint8_t uart_rbr_read(void) {
  size_t idx = uart_in_pos + uart_in_pending;
  if (idx < uart_in_len) {
    uart_in_pending++;
    return uart_in_data[idx];
  }
  if (vsa_nvboard_enabled) {
    int n = vsa_nvboard_uart_rx_avail();
    if ((int)vsa_nv_pending < n)
      return (uint8_t)vsa_nvboard_uart_rx_peek((int)vsa_nv_pending++);
  }
  return 0;
}

void cpu_reset(void) {
  memset(mem, 0, MEM_SIZE);
  memset(&cpu, 0, sizeof(cpu));
  memset(&vsa_stats, 0, sizeof(vsa_stats));
  uart_input_reset();
  vsa_halted = 0;
  vsa_error = 0;
  vsa_exit_code = 0;
  vsa_trap_cause = 0;
  vsa_trap_info = 0;
  for (int i = 0; i < NR_STREAMS; i++) {
    cpu.stream[i].done = 1;
    cpu.stream[i].ctrl = 2;
  }
  cpu.aau_on = 0;
  cpu.aau_done = 1;
  cpu.pc = MEM_BASE & vsa_pc_mask;
  cpu.mtimecmp = ~0ULL;  // v0.13: 复位后无定时器挂起
  vsa_timing_reset();
}

int load_program(const char *filename, uint32_t base_addr) {
  FILE *f = fopen(filename, "rb");
  if (!f) {
    printf("[ERROR] Cannot open %s\n", filename);
    return -1;
  }
  fseek(f, 0, SEEK_END);
  long size = ftell(f);
  fseek(f, 0, SEEK_SET);
  uint32_t offset = base_addr - MEM_BASE;
  if (size < 0 || offset + (uint32_t)size > MEM_SIZE) {
    printf("[ERROR] Program too large (%ld bytes, max %u)\n", size,
           (unsigned)(MEM_SIZE - offset));
    fclose(f);
    return -1;
  }
  size_t n = fread(&mem[offset], 1, (size_t)size, f);
  if (n != (size_t)size) {
    printf("[ERROR] Failed to read program file\n");
    fclose(f);
    return -1;
  }
  fclose(f);
  printf("[INFO] Loaded %ld bytes to 0x%08x\n", size, base_addr);
  return 0;
}

// --------------------------------------------------------------- memory / MMIO

int mem_is_mmio(uint32_t addr, int size) {
  for (int i = 0; i < size; i++) {
    uint32_t a = addr + (uint32_t)i;
    if (a >= UART_BASE && a < UART_END) return 1;
    if (a >= INPUT_BASE && a < INPUT_END) return 1;
    if (a >= RTIME_BASE && a < RTIME_END) return 1;
    if (a >= CLINT_BASE && a < CLINT_END) return 1;
    if (a >= GPU_FB_BASE && a < GPU_FB_END) return 1;
    if (a >= GPU_CTRL_BASE && a < GPU_CTRL_END) return 1;
  }
  return 0;
}

// UART16550 最小模型：0=THR/RBR/DLL,1=IER/DLM,2=FCR/IIR,3=LCR,4=MCR,5=LSR,
// 6=MSR,7=SCR；LSR = THRE|TEMT (0x60) | DR (bit0, v0.14: 输入流非空)。
// 写偏移 0 (DLAB=0)=THR putchar；读偏移 0 (DLAB=0)=RBR（v0.14 RX）。
static uint64_t vsa_rtime_latch;
static uint64_t vsa_rtime_base;

static uint64_t vsa_real_time_us(void) {
  struct timespec ts;
  clock_gettime(CLOCK_MONOTONIC, &ts);
  uint64_t now = (uint64_t)ts.tv_sec * 1000000ULL + (uint64_t)ts.tv_nsec / 1000ULL;
  if (!vsa_rtime_base) vsa_rtime_base = now;
  return now - vsa_rtime_base;
}

static int host_key_avail(void) {
  if (vsa_nvboard_enabled && vsa_nvboard_key_avail() > 0) return 1;
  if (vsa_tty_input_enabled && vsa_tty_input_avail()) return 1;
  return 0;
}

static int host_key_pop(int *sc, int *kd) {
  if (vsa_nvboard_enabled && vsa_nvboard_key_pop(sc, kd)) return 1;
  if (vsa_tty_input_enabled && vsa_tty_input_pop(sc, kd)) return 1;
  return 0;
}

static uint8_t mmio_read_byte(const CPU_State *s, uint32_t a) {
  if (a >= UART_BASE && a < UART_END) {
    uint32_t off = a - UART_BASE;
    switch (off) {
      case 0: return (s->uart[3] & 0x80u) ? s->uart[0] : uart_rbr_read();  // DLL / RBR
      case 1: return s->uart[1];                             // DLM / IER
      case 2: return 0x01;                                   // IIR
      case 3: return s->uart[3];                             // LCR
      case 4: return s->uart[4];                             // MCR
      case 5: return (uint8_t)(0x60u | (uart_input_avail() ? 1u : 0u));  // LSR
      case 6: return 0;                                      // MSR
      case 7: return s->uart[7];                             // SCR
      default: return 0;
    }
  }
  if (a >= CLINT_BASE && a < CLINT_END) {
    if (a >= CLINT_MTIMECMP && a < CLINT_MTIMECMP + 8)
      return (uint8_t)(s->mtimecmp >> (8 * (a - CLINT_MTIMECMP)));
    if (a >= CLINT_MTIME && a < CLINT_MTIME + 8) {
      uint64_t t = s->cycle + s->time_off;
      return (uint8_t)(t >> (8 * (a - CLINT_MTIME)));
    }
    if (a >= CLINT_MSIP && a < CLINT_MSIP + 4)
      return (uint8_t)(s->msip >> (8 * (a - CLINT_MSIP)));
    return 0;
  }
  if (a >= INPUT_BASE && a < INPUT_END) {
    uint32_t off = a - INPUT_BASE;
    if (off == 0)
      return (uint8_t)(host_key_avail() ? 1u : 0u);
    if (off == 1) {
      int sc = 0, kd = 0;
      if (host_key_pop(&sc, &kd)) {
        vsa_input_latch_down = (uint8_t)kd;
        return (uint8_t)sc;
      }
      return 0;
    }
    if (off == 2) return vsa_input_latch_down;
    return 0;
  }
  if (a >= RTIME_BASE && a < RTIME_END) {
    uint32_t off = a - RTIME_BASE;
    if (off == 0) vsa_rtime_latch = vsa_real_time_us();
    if (off < 8) return (uint8_t)(vsa_rtime_latch >> (8 * off));
    return 0;
  }
  if (a >= GPU_FB_BASE && a < GPU_FB_END) {
    uint32_t idx = a - GPU_FB_BASE;
    return (uint8_t)(vsa_gpu_fb[idx >> 2] >> (8 * (idx & 3u)));
  }
  if (a >= GPU_CTRL_BASE && a < GPU_CTRL_END) return 0;
  return 0;
}

uint32_t mem_read(uint32_t addr, int len) {
  int mmio = mem_is_mmio(addr, len);
  uint32_t val = 0;
  for (int i = 0; i < len; i++) {
    uint32_t a = addr + (uint32_t)i;
    uint8_t b;
    if (mmio) {
      b = mmio_read_byte(&cpu, a);
    } else {
      uint32_t off = a - MEM_BASE;
      b = (a >= MEM_BASE && off < MEM_SIZE) ? mem[off] : 0;
    }
    val |= (uint32_t)b << (8 * i);
  }
  return val;
}

void mem_write(uint32_t addr, uint8_t byte) {
  uint32_t off = addr - MEM_BASE;
  if (addr >= MEM_BASE && off < MEM_SIZE) mem[off] = byte;
}

// v0.15: plain RAM read used by the APB/fapb prefetch engines (and matching
// the Python reference model's dict reads): no MMIO decode, no side effects,
// addresses outside the 128MB RAM window read 0.
uint32_t mem_read_plain(uint32_t addr, int len) {
  uint32_t val = 0;
  for (int i = 0; i < len; i++) {
    uint32_t a = addr + (uint32_t)i;
    uint32_t off = a - MEM_BASE;
    uint8_t b = (a >= MEM_BASE && off < MEM_SIZE) ? mem[off] : 0;
    val |= (uint32_t)b << (8 * i);
  }
  return val;
}

// GPU command registers (bulk FBDRAW): x,y,src,w,h,flags,trigger.
static uint32_t vsa_gpu_regs[7];

static void vsa_gpu_cmd_blit(void) {
  int x = (int)vsa_gpu_regs[0], y = (int)vsa_gpu_regs[1];
  uint32_t src = vsa_gpu_regs[2];
  int w = (int)vsa_gpu_regs[3], h = (int)vsa_gpu_regs[4];
  uint32_t flags = vsa_gpu_regs[5];
  if (w > 0 && h > 0 && src >= MEM_BASE && src < MEM_BASE + MEM_SIZE) {
    for (int yy = 0; yy < h; yy++) {
      int dy = y + yy;
      if (dy < 0 || dy >= GPU_FB_H) continue;
      for (int xx = 0; xx < w; xx++) {
        int dx = x + xx;
        if (dx < 0 || dx >= GPU_FB_W) continue;
        uint32_t ga = src + (uint32_t)((yy * w + xx) * 4);
        if (ga < MEM_BASE || ga + 4 > MEM_BASE + MEM_SIZE) continue;
        uint32_t off = ga - MEM_BASE;
        uint32_t v = (uint32_t)mem[off] | ((uint32_t)mem[off + 1] << 8) |
                     ((uint32_t)mem[off + 2] << 16) | ((uint32_t)mem[off + 3] << 24);
        vsa_gpu_fb[dy * GPU_FB_W + dx] = v;
      }
    }
  }
  if (flags & 1u) {
    if (vsa_nvboard_enabled)
      vsa_nvboard_vga_present(vsa_gpu_fb, GPU_FB_W, GPU_FB_H);
  }
}

// 按 store 粒度写 MMIO（与 vsa.py dev_write 镜像）
void dev_write(CPU_State *s, uint32_t addr, int size, uint32_t val) {
  // Fast paths for the GPU framebuffer / command window (word stores).
  if (size == 4 && (addr & 3u) == 0) {
    if (addr >= GPU_FB_BASE && addr < GPU_FB_END) {
      vsa_gpu_fb[(addr - GPU_FB_BASE) >> 2] = val;
      return;
    }
    if (addr >= GPU_CTRL_BASE && addr < GPU_CTRL_END) {
      uint32_t off = addr - GPU_CTRL_BASE;
      uint32_t idx = off >> 2;
      if (idx < 7) vsa_gpu_regs[idx] = val;
      if (off == 0x18u) vsa_gpu_cmd_blit();
      return;
    }
  }
  for (int i = 0; i < size; i++) {
    uint32_t a = addr + (uint32_t)i;
    uint8_t b = (uint8_t)(val >> (8 * i));
    if (a >= GPU_FB_BASE && a < GPU_FB_END) {
      uint32_t idx = a - GPU_FB_BASE;
      unsigned sh = 8u * (idx & 3u);
      vsa_gpu_fb[idx >> 2] = (vsa_gpu_fb[idx >> 2] & ~(0xFFu << sh)) | ((uint32_t)b << sh);
      continue;
    }
    if (a >= GPU_CTRL_BASE && a < GPU_CTRL_END) {
      uint32_t off = a - GPU_CTRL_BASE;
      uint32_t idx = off >> 2;
      if (idx < 7) {
        unsigned sh = 8u * (off & 3u);
        vsa_gpu_regs[idx] = (vsa_gpu_regs[idx] & ~(0xFFu << sh)) | ((uint32_t)b << sh);
      }
      if (off == 0x18u) vsa_gpu_cmd_blit();
      continue;
    }
    if (a >= UART_BASE && a < UART_END) {
      uint32_t off = a - UART_BASE;
      int dlab = (s->uart[3] & 0x80) != 0;
      switch (off) {
        case 0:
          if (dlab) s->uart[0] = b;
          else {
            putchar(b);
            fflush(stdout);
            if (vsa_nvboard_enabled) vsa_nvboard_uart_tx_byte(b);
          }
          break;
        case 1: s->uart[1] = b; break;          // IER / DLM
        case 2: s->uart[2] = b; break;          // FCR
        case 3: s->uart[3] = b; break;          // LCR
        case 4: s->uart[4] = b; break;          // MCR
        case 5: break;                          // LSR 只读
        case 6: break;                          // MSR 只读
        case 7: s->uart[7] = b; break;          // SCR
        default: break;
      }
    } else if (a >= CLINT_BASE && a < CLINT_END) {
      if (a >= CLINT_MTIMECMP && a < CLINT_MTIMECMP + 8) {
        unsigned sh = 8u * (a - CLINT_MTIMECMP);
        s->mtimecmp = (s->mtimecmp & ~(0xFFULL << sh)) | ((uint64_t)b << sh);
      } else if (a >= CLINT_MTIME && a < CLINT_MTIME + 8) {
        unsigned sh = 8u * (a - CLINT_MTIME);
        uint64_t cur = s->cycle + s->time_off;
        uint64_t nv = (cur & ~(0xFFULL << sh)) | ((uint64_t)b << sh);
        s->time_off = nv - s->cycle;
      } else if (a >= CLINT_MSIP && a < CLINT_MSIP + 4) {
        unsigned sh = 8u * (a - CLINT_MSIP);
        s->msip = (s->msip & ~(0xFFu << sh)) | ((uint32_t)b << sh);
      }
    }
  }
}

// ------------------------------------------------------- v0.12 CSR helpers

static int csr_store_idx(uint32_t addr) {
  switch (addr) {
    case 0x300: return CSR_MSTATUS;
    case 0x304: return CSR_MIE;
    case 0x305: return CSR_MTVEC;
    case 0x340: return CSR_MSCRATCH;
    case 0x341: return CSR_MEPC;
    case 0x342: return CSR_MCAUSE;
    case 0x343: return CSR_MTVAL;
    case 0x302: return CSR_MEDELEG;
    case 0x303: return CSR_MIDELEG;
    case 0x306: return CSR_MCOUNTEREN;
    case 0x310: return CSR_MSTATUSH;
    case 0x320: return CSR_MCOUNTINHIBIT;
    case 0x100: return CSR_SSTATUS;
    case 0x104: return CSR_SIE;
    case 0x105: return CSR_STVEC;
    case 0x106: return CSR_SCOUNTEREN;
    case 0x140: return CSR_SSCRATCH;
    case 0x141: return CSR_SEPC;
    case 0x142: return CSR_SCAUSE;
    case 0x143: return CSR_STVAL;
    case 0x144: return CSR_SIP;
    case 0x180: return CSR_SATP;
    case 0x3A0: return CSR_PMPCFG0;
    case 0x3B0: return CSR_PMPADDR0;
    default: return -1;
  }
}

int csr_impl_addr(uint32_t addr) {
  if (csr_store_idx(addr) >= 0) return 1;
  if (addr == 0x301 || addr == 0x344 || addr == 0xCC0) return 1;  // misa / mip / winpair_tgt
  switch (addr) {
    case 0xB00: case 0xB80: case 0xB02: case 0xB82:
    case 0xC00: case 0xC80: case 0xC02: case 0xC82:
    case 0xC01: case 0xC81:
    case 0xF11: case 0xF12: case 0xF13: case 0xF14: case 0xF15:
      return 1;
    default:
      return 0;
  }
}

int csr_is_readonly(uint32_t addr) {
  return ((addr >> 10) & 3u) == 3u;
}

uint32_t csr_read_val(const CPU_State *s, uint32_t addr) {
  switch (addr) {
    case 0xCC0: return s->winpair_tgt;
    case 0x301: return 0x40001100u;  // RV32IM
    case 0x344: return ((s->cycle + s->time_off) >= s->mtimecmp) ? 0x80u : 0u;
    case 0xB00: case 0xC00: return (uint32_t)s->cycle;
    case 0xB80: case 0xC80: return (uint32_t)(s->cycle >> 32);
    case 0xB02: case 0xC02: return (uint32_t)s->instret;
    case 0xB82: case 0xC82: return (uint32_t)(s->instret >> 32);
    case 0xC01: return (uint32_t)(s->cycle + s->time_off);
    case 0xC81: return (uint32_t)((s->cycle + s->time_off) >> 32);
    case 0xF11: case 0xF12: case 0xF13: case 0xF14: case 0xF15:
      return 0;
    default: {
      int i = csr_store_idx(addr);
      return (i >= 0) ? s->csr[i] : 0;
    }
  }
}

void csr_write_val(CPU_State *s, uint32_t addr, uint32_t val) {
  int i = csr_store_idx(addr);
  if (i < 0) return;  // 只读常量 / 计数器 / mip：写忽略（WARL）
  switch (addr) {
    case 0x300: val &= 0x1888u; break;               // MIE/MPIE/MPP
    case 0x305: case 0x341: case 0x105: case 0x141:
      val &= ~3u; break;                             // direct / 对齐
  }
  s->csr[i] = val;
}

void take_rv_trap(CPU_State *s, uint32_t pc, uint32_t code, uint32_t tval) {
  s->csr[CSR_MEPC] = pc & ~3u;
  s->csr[CSR_MCAUSE] = code;
  s->csr[CSR_MTVAL] = tval;
  uint32_t ms = s->csr[CSR_MSTATUS];
  uint32_t mie = (ms >> 3) & 1u;
  s->csr[CSR_MSTATUS] = (ms & ~0x1888u) | (mie << 7) | 0x1800u;
  s->pc = s->csr[CSR_MTVEC] & vsa_pc_mask;
}

int timer_pending(const CPU_State *s) {
  if (!(s->csr[CSR_MSTATUS] & 0x8u)) return 0;
  if (!(s->csr[CSR_MIE] & 0x80u)) return 0;
  return (s->cycle + s->time_off) >= s->mtimecmp;
}

// ------------------------------------------------------- rotation maps

// v0.15: full configuration validity (v0.11 §5.4). Invalid configuration =>
// rotation disabled: identity mapping and CUR frozen by ROT.
int rot_num_valid(const CPU_State *s) {
  uint32_t size = s->sreg[9], base = s->sreg[8], cur = s->sreg[10];
  // v0.18: hardware implements only 8-slot rotation at base 0.
  return size == 8 && base == 0 && cur < size;
}

int rot_pred_valid(const CPU_State *s) {
  uint32_t size = s->sreg[12], base = s->sreg[11], cur = s->sreg[13];
  // v0.18: only 8-bit predicate bank at base 0.
  return size == 8 && base == 0 && cur < size;
}

// 数值旋转：l_k -> locals[cw][BASE + ((k + CUR) mod SIZE)]
static uint32_t local_slot(const CPU_State *s, int k) {
  if (rot_num_valid(s)) {
    uint32_t size = s->sreg[9], base = s->sreg[8], cur = s->sreg[10];
    return base + (((uint32_t)k + cur) % size);
  }
  return (uint32_t)k;
}

// 谓词旋转：p_i (i=1..7) -> pbank bit BASE + ((i-1 + CUR) mod SIZE)
static uint32_t pred_bit(const CPU_State *s, int p) {
  if (rot_pred_valid(s)) {
    uint32_t size = s->sreg[12], base = s->sreg[11], cur = s->sreg[13];
    return base + (((uint32_t)p - 1u + cur) % size);
  }
  return (uint32_t)(p - 1);
}

uint32_t gpr_read(const CPU_State *s, int idx) {
  if (idx == 0) return 0;
  if (idx < 8) return s->g[idx];
  if (idx < 16) return s->shared[s->cw + 1][idx - 8];        // o_k -> shared[cw+1]
  if (idx < 24) return s->locals[s->cw][local_slot(s, idx - 16)];  // l_k -> locals[cw]
  return s->shared[s->cw][idx - 24];                         // i_k -> shared[cw]
}

void gpr_write(CPU_State *s, int idx, uint32_t v) {
  if (idx == 0) return;
  if (idx < 8) s->g[idx] = v;
  else if (idx < 16) s->shared[s->cw + 1][idx - 8] = v;
  else if (idx < 24) s->locals[s->cw][local_slot(s, idx - 16)] = v;
  else s->shared[s->cw][idx - 24] = v;
}

int pred_read(const CPU_State *s, int p) {
  if (p == 0) return 1;
  return (int)((s->pbank[s->cw] >> pred_bit(s, p)) & 1u);
}

void pred_write(CPU_State *s, int p, int v) {
  if (p == 0) return;
  uint32_t bit = pred_bit(s, p);
  if (v) s->pbank[s->cw] |= (1u << bit);
  else s->pbank[s->cw] &= ~(1u << bit);
}

uint32_t sreg_read(const CPU_State *s, int idx) {
  if (idx == 0) return s->cw;               // WINBASE
  if (idx == 5) return (uint32_t)s->cycle;  // CYCLE (low 32 bits, read-only)
  if (idx >= 192 && idx < 224) {            // AAU_STATUS[a] (read-only), a=idx-192
    const ApbStream *st = &s->stream[idx - 192];
    return (st->active ? 1u : 0u) | (st->done ? 2u : 0u) | (st->err ? 4u : 0u);
  }
  if (idx >= 1 && idx <= 14) return s->sreg[idx];
  if (idx >= 64 && idx < 192) {
    int area = (idx - 64) / 4;
    if (area >= vsa_apb_areas) return 0;
    return s->sreg[idx];
  }
  return 0;   // v0.15: reserved SREG (15, 16..63, 224..255) read 0
}

// --------------------------------------------------------------- APB

static int32_t sext(uint32_t v, int bits) {
  uint32_t m = 1u << (bits - 1);
  v &= (bits >= 32) ? 0xFFFFFFFFu : ((1u << bits) - 1u);
  return (int32_t)((v ^ m) - m);
}

void apb_refill(CPU_State *s, int area) {
  ApbStream *st = &s->stream[area];
  if (!st->active) return;
  vsa_stats.pf_refills++;
  vsa_stats.pf_areas |= 1u << area;
  uint32_t w = st->ctrl & 3u;
  if (w == 3u) {
    st->err = 1;
    st->active = 0;
    st->done = 1;
    vsa_stats.pf_errors++;
    return;
  }
  uint32_t size = 1u << w;
  while (st->nfifo < vsa_apb_depth && st->nxt < st->count) {
    uint32_t addr = st->base + st->nxt * st->stride;
    if (addr & (size - 1u)) {
      st->err = 1;
      st->active = 0;
      st->done = 1;
      vsa_stats.pf_errors++;
      if (vsa_tcfg.enabled) vsa_timing_plan_new(area, st);
      return;
    }
    st->fifo[st->nfifo++] = mem_read_plain(addr, (int)size);
    vsa_stats.pf_requests++;
    vsa_stats.pf_bytes += size;
    if ((unsigned long long)st->nfifo > vsa_stats.pf_max_fifo)
      vsa_stats.pf_max_fifo = (unsigned long long)st->nfifo;
    st->nxt++;
  }
  if (st->nfifo == vsa_apb_depth && st->nxt < st->count)
    vsa_stats.pf_full++;
  if (st->nxt >= st->count) {
    st->active = 0;
    st->done = 1;
  }
  if (vsa_tcfg.enabled) vsa_timing_plan_new(area, st);
}

// 供 exec.c 使用的符号扩展（非 static 便于复用：改名以免和标准库冲突）
int32_t vsa_sext(uint32_t v, int bits) { return sext(v, bits); }

// ===================== optional timing / branch-prediction model ============
// Mirrors the Python reference implementation in tools/vsa/vsa.py.  Disabled
// by default: when vsa_tcfg.enabled == 0 none of this affects execution.

VsaTimingCfg vsa_tcfg;
VsaTiming vsa_tm;
uint64_t vsa_timing_now;
int vsa_last_commit;
uint64_t vsa_last_issue;

// bcc_dir, ret_dir, ret_tgt, ind_dir, ind_tgt (R1322IAe-9 report values)
static const double VSA_BRANCH_PROFILES[4][5] = {
  {0.9167, 0.8815, 0.7514, 0.9014, 0.5979}, // generic
  {0.8847, 0.9506, 0.7174, 0.9910, 0.9819}, // coremark
  {0.9010, 0.9416, 0.7952, 0.9989, 0.2405}, // microbench
  {0.9644, 0.7524, 0.7417, 0.7143, 0.5714}, // dhrystone
};

void vsa_timing_reset(void) {
  memset(&vsa_tm, 0, sizeof(vsa_tm));
  for (int i = 0; i < 256; i++) {
    vsa_tm.gsh[i] = 1;
    vsa_tm.sel[i] = 1;
  }
  for (int i = 0; i < 64; i++) vsa_tm.locpht[i] = 1;
  int n = vsa_tcfg.lc_entries;
  if (n < 0) n = 0;
  if (n > 8) n = 8;
  if (n > 0 && (n & (n - 1))) n = 4;
  vsa_tm.lc_n = n;
  int bits = 0;
  while ((1 << bits) < n) bits++;
  vsa_tm.lc_idx_bits = bits;
  vsa_last_commit = 0;
  vsa_last_issue = 0;
  vsa_timing_now = 0;
  vsa_tm.st_fill = vsa_tcfg.pipe_fill ? (uint64_t)vsa_tcfg.pipe : 0;
}

static int vsa_lc_idx(const VsaTiming *t, uint32_t ipc) {
  return (int)(((ipc >> 4) ^ (ipc >> 2)) & (uint32_t)(t->lc_n - 1));
}
static uint32_t vsa_lc_tag(uint32_t ipc) {
  return (ipc >> 5) & 0xFFFFu;
}
static uint8_t vsa_sat2(uint8_t x, int up) {
  if (up) return (uint8_t)(x < 3 ? x + 1 : x);
  return (uint8_t)(x > 0 ? x - 1 : x);
}
static void vsa_lc_update(VsaTiming *t, uint32_t ipc, int taken) {
  if (t->lc_n <= 0) return;
  int i = vsa_lc_idx(t, ipc);
  uint32_t tag = vsa_lc_tag(ipc);
  int hit = t->lc_valid[i] && t->lc_tag[i] == tag;
  if (!hit) {
    t->lc_valid[i] = 1;
    t->lc_tag[i] = tag;
    t->lc_trip[i] = 0;
    t->lc_conf[i] = 0;
  }
  if (taken) {
    t->lc_cnt[i] = (uint8_t)(hit ? (t->lc_cnt[i] + 1) : 1);
  } else {
    int meas = hit ? (int)t->lc_cnt[i] : 0;
    if (hit && t->lc_conf[i] != 0 && meas == (int)t->lc_trip[i]) {
      if (t->lc_conf[i] < 3) t->lc_conf[i]++;
    } else {
      t->lc_trip[i] = (uint8_t)meas;
      t->lc_conf[i] = 1;
    }
    t->lc_cnt[i] = 0;
  }
  t->lc_upd++;
}

static void vsa_btb_update(VsaTiming *t, uint32_t ipc, int taken,
                           uint32_t target, int static_d, int is_ret,
                           int is_jal) {
  uint32_t i = (ipc >> 2) & 127u;
  int same = t->btb_valid[i] && t->btb_tag[i] == ipc;
  if (same || taken) {
    if (taken) t->btb_tgt[i] = target;
    t->btb_static[i] = (uint8_t)(static_d ? 1 : 0);
    t->btb_ret[i] = (uint8_t)(is_ret ? 1 : 0);
    t->btb_jal[i] = (uint8_t)(is_jal ? 1 : 0);
    t->btb_valid[i] = 1;
    t->btb_tag[i] = ipc;
  }
}

static void vsa_ras_push(VsaTiming *t, uint32_t v) {
  if (t->ras_ptr < 16) {
    t->ras[t->ras_ptr] = v;
    t->ras_ptr++;
  }
}

int vsa_bp_predict(int kind, uint32_t pc, uint32_t ipc, int32_t imm, int rd,
                   int rs1, int bsz, uint32_t align_mask, VsaPredInfo *info,
                   int ret_hint) {
  VsaTiming *t = &vsa_tm;
  memset(info, 0, sizeof(*info));
  info->kind = kind;
  info->ipc = ipc;
  info->imm = imm;
  info->rd = rd;
  info->rs1 = rs1;
  info->pc = pc;
  info->bsz = bsz;
  uint32_t bi = (ipc >> 2) & 127u;
  int bhit = (t->btb_valid[bi] && t->btb_tag[bi] == ipc) ? 1 : 0;
  info->bhit = bhit;
  info->b_tgt = bhit ? t->btb_tgt[bi] : 0;
  int b_static = bhit ? (int)t->btb_static[bi] : 0;
  info->b_ret = bhit ? (int)t->btb_ret[bi] : 0;
  info->b_jal = bhit ? (int)t->btb_jal[bi] : 0;
  uint32_t ibi = (ipc >> 2) & 15u;
  int ihit = (t->ibtb_valid[ibi] && t->ibtb_tag[ibi] == ipc) ? 1 : 0;
  info->ihit = ihit;
  info->itgt = ihit ? t->ibtb_tgt[ibi] : 0;
  int full = (vsa_tcfg.branch_model != 1);
  int ras_valid = (t->ras_ptr > 0 && full) ? 1 : 0;
  info->ras_valid = ras_valid;
  info->ras_top = ras_valid ? t->ras[t->ras_ptr - 1] : 0;
  uint32_t seq = pc + (uint32_t)bsz;
  info->pred_next = seq;
  info->pred_taken = 0;
  info->pred_target = 0;
  info->static_pred = b_static;
  if (kind == 1) {
    int lc_hit = 0, lc_taken = 0;
    if (full && t->lc_n > 0) {
      int i = vsa_lc_idx(t, ipc);
      uint32_t tag = vsa_lc_tag(ipc);
      lc_hit = (t->lc_valid[i] && t->lc_tag[i] == tag && t->lc_conf[i] == 3) ? 1 : 0;
      lc_taken = lc_hit ? ((int)t->lc_cnt[i] < (int)t->lc_trip[i]) : 0;
      if (lc_hit) t->lc_hit++;
    }
    info->lc_hit = lc_hit;
    info->lc_taken = lc_taken;
    int gsh_idx = (int)(((ipc >> 2) & 0xFFu) ^ (uint32_t)t->ghr);
    int gsh_pred = (t->gsh[gsh_idx] >> 1) & 1;
    int lht_i = (int)((ipc >> 2) & 63u);
    int lhist = t->lht[lht_i];
    int loc_idx = lht_i ^ (lhist & 63);
    int loc_pred = (t->locpht[loc_idx] >> 1) & 1;
    int s_i = (int)((ipc >> 2) & 255u);
    int d;
    if (!full || !t->selvalid[s_i]) d = b_static;
    else if ((t->sel[s_i] >> 1) & 1) d = gsh_pred;
    else d = loc_pred;
    int dir_taken = lc_hit ? lc_taken : d;
    info->gsh_idx = gsh_idx;
    info->loc_hist = lhist;
    info->gsh_pred = gsh_pred;
    info->loc_pred = loc_pred;
    info->dir_taken = dir_taken;
    if (bhit && dir_taken) {
      info->pred_taken = 1;
      info->pred_target = info->b_tgt;
      info->pred_next = info->b_tgt;
    } else if (!lc_hit && (dir_taken || imm < 0)) {
      info->pred_taken = 1;
      info->pred_target = (pc + (uint32_t)imm) & align_mask;
      info->pred_next = info->pred_target;
      info->idu_fallback = 1;
    }
    return 0;
  }
  if (kind == 2) {
    uint32_t tgt = (bhit && info->b_jal) ? info->b_tgt
                                         : ((pc + (uint32_t)imm) & align_mask);
    info->pred_taken = 1;
    info->pred_target = tgt;
    info->pred_next = tgt;
    return 0;
  }
  // jalr: only a valid paired return bundle passes ret_hint=1; an arbitrary
  // r31 jalr remains indirect.
  int is_ret = (ret_hint || (rd == 0 && rs1 == 15 && imm == 0)) ? 1 : 0;
  info->is_ret = is_ret;
  int fetch_taken = (ihit || (bhit && info->b_ret && ras_valid)) ? 1 : 0;
  uint32_t tgt = 0;
  if (ihit) tgt = info->itgt;
  else if (bhit && info->b_ret) tgt = ras_valid ? info->ras_top : 0;
  else if (bhit) tgt = info->b_tgt;
  if (fetch_taken) {
    info->pred_taken = 1;
    info->pred_target = tgt;
    info->pred_next = tgt;
  }
  return 0;
}

static void vsa_bp_update(VsaTiming *t, const VsaPredInfo *info, int at,
                          uint32_t actual_target) {
  int full = (vsa_tcfg.branch_model != 1);
  if (info->kind == 1) {
    if (full) {
      int gsh_idx = info->gsh_idx;
      t->gsh[gsh_idx] = vsa_sat2(t->gsh[gsh_idx], at);
      int lht_i = (int)((info->ipc >> 2) & 63u);
      int loc_idx = lht_i ^ (info->loc_hist & 63);
      t->locpht[loc_idx] = vsa_sat2(t->locpht[loc_idx], at);
      t->lht[lht_i] = (uint8_t)(((info->loc_hist << 1) | at) & 0xFF);
      int s_i = (int)((info->ipc >> 2) & 255u);
      if (!t->selvalid[s_i]) {
        t->selvalid[s_i] = 1;
        if (info->gsh_pred == at && info->loc_pred != at) t->sel[s_i] = 3;
        else if (info->loc_pred == at && info->gsh_pred != at) t->sel[s_i] = 0;
        else t->sel[s_i] = 1;
      } else if (info->gsh_pred != info->loc_pred) {
        if (info->gsh_pred == at) t->sel[s_i] = vsa_sat2(t->sel[s_i], 1);
        else if (info->loc_pred == at) t->sel[s_i] = vsa_sat2(t->sel[s_i], 0);
      }
      t->ghr = (uint8_t)(((t->ghr << 1) | at) & 0xFF);
      if (info->imm < 0) vsa_lc_update(t, info->ipc, at);
    }
    vsa_btb_update(t, info->ipc, at, actual_target, info->imm < 0, 0, 0);
    return;
  }
  if (info->kind == 2) {
    if (full && info->rd == 15)
      vsa_ras_push(t, info->pc + (uint32_t)info->bsz);
    vsa_btb_update(t, info->ipc, 1, actual_target, 1, 0, 1);
    return;
  }
  if (full) {
    if (info->is_ret) {
      if (t->ras_ptr > 0) t->ras_ptr--;
    } else if (info->rd == 15) {
      vsa_ras_push(t, info->pc + (uint32_t)info->bsz);
    }
  }
  if (!info->is_ret) {
    uint32_t ibi = (info->ipc >> 2) & 15u;
    t->ibtb_valid[ibi] = 1;
    t->ibtb_tag[ibi] = info->ipc;
    t->ibtb_tgt[ibi] = actual_target;
  }
  if (info->is_ret)
    vsa_btb_update(t, info->ipc, 1, actual_target, 0, 1, 0);
}

void vsa_bp_count_ideal(int kind, int rd, int rs1, int imm, int ret_hint) {
  VsaTiming *t = &vsa_tm;
  if (kind == 1) {
    t->bcc_n++; t->bcc_dir++; t->bcc_tgt++; t->bcc_tot++;
  } else if (kind == 2) {
    t->jal_n++; t->jal_dir++; t->jal_tgt++; t->jal_tot++;
  } else {
    int is_ret = (ret_hint || (rd == 0 && rs1 == 15 && imm == 0));
    if (is_ret) {
      t->ret_n++; t->ret_dir++; t->ret_tgt++; t->ret_tot++;
    } else {
      t->ind_n++; t->ind_dir++; t->ind_tgt++; t->ind_tot++;
    }
  }
}

int vsa_bp_finish(const VsaPredInfo *info, int actual_taken,
                  uint32_t actual_target, uint32_t actual_nextpc) {
  (void)actual_nextpc;
  VsaTiming *t = &vsa_tm;
  int at = actual_taken ? 1 : 0;
  int dir_ok = (info->pred_taken == at) ? 1 : 0;
  int tgt_err = (dir_ok && at && info->pred_target != actual_target) ? 1 : 0;
  int tgt_ok = 1 - tgt_err;
  int tot_ok = (dir_ok && tgt_ok) ? 1 : 0;
  if (vsa_tcfg.branch_model == 3 && info->kind != 2) {
    int key;
    double dir_t, tgt_t;
    if (info->kind == 1) {
      key = 0;
      dir_t = VSA_BRANCH_PROFILES[vsa_tcfg.profile][0];
      tgt_t = 1.0;
    } else if (info->is_ret) {
      key = 1;
      dir_t = VSA_BRANCH_PROFILES[vsa_tcfg.profile][1];
      tgt_t = VSA_BRANCH_PROFILES[vsa_tcfg.profile][2];
    } else {
      key = 2;
      dir_t = VSA_BRANCH_PROFILES[vsa_tcfg.profile][3];
      tgt_t = VSA_BRANCH_PROFILES[vsa_tcfg.profile][4];
    }
    // Two-way deterministic rate calibration (see Python BranchPredictor.finish)
    int n = ++t->cal_n[key];
    int want_dir = (int)(n * dir_t + 1e-9);
    if (dir_ok) {
      if (t->cal_dir[key] + 1 > want_dir) {
        dir_ok = 0;
        tgt_ok = 1;
      }
    } else if (t->cal_dir[key] + 1 <= want_dir) {
      dir_ok = 1;
      tgt_ok = 1;
    }
    int want_tgt = (int)(n * tgt_t + 1e-9);
    if (dir_ok && at) {
      if (tgt_ok) {
        if (t->cal_tgt[key] + 1 > want_tgt) tgt_ok = 0;
      } else if (t->cal_tgt[key] + 1 <= want_tgt) {
        tgt_ok = 1;
      }
    }
    t->cal_dir[key] += dir_ok;
    t->cal_tgt[key] += tgt_ok;
    tot_ok = (dir_ok && tgt_ok) ? 1 : 0;
  }
  if (info->kind == 1) {
    t->bcc_n++;
    t->bcc_dir += (uint64_t)dir_ok;
    t->bcc_tgt += (uint64_t)tgt_ok;
    t->bcc_tot += (uint64_t)tot_ok;
    if (info->lc_hit) {
      t->lc_used++;
      if (info->lc_taken == at) t->lc_used_ok++;
    }
  } else if (info->kind == 2) {
    t->jal_n++;
    t->jal_dir += (uint64_t)dir_ok;
    t->jal_tgt += (uint64_t)tgt_ok;
    t->jal_tot += (uint64_t)tot_ok;
  } else if (info->is_ret) {
    t->ret_n++;
    t->ret_dir += (uint64_t)dir_ok;
    t->ret_tgt += (uint64_t)tgt_ok;
    t->ret_tot += (uint64_t)tot_ok;
  } else {
    t->ind_n++;
    t->ind_dir += (uint64_t)dir_ok;
    t->ind_tgt += (uint64_t)tgt_ok;
    t->ind_tot += (uint64_t)tot_ok;
  }
  if (!tot_ok) {
    t->mispred++;
    t->flush_cycles += (uint64_t)vsa_tcfg.resolve_idx;
  }
  vsa_bp_update(t, info, at, actual_target);
  return tot_ok;
}

// ---- prefetch-engine timing (eager FIFO data + per-element availability) ----
void vsa_timing_reset_stream(int area) {
  if (!vsa_tcfg.enabled) return;
  vsa_tm.pf_planned[area] = 0;
  vsa_tm.pf_consumed[area] = 0;
  vsa_tm.pf_last_end[area] = 0;
}

void vsa_timing_plan_new(int area, const ApbStream *s) {
  if (!vsa_tcfg.enabled) return;
  int want = vsa_tm.pf_consumed[area] + s->nfifo;
  while (vsa_tm.pf_planned[area] < want) {
    int j = vsa_tm.pf_planned[area];
    uint64_t start, end;
    if (vsa_tcfg.pf_serial) {
      start = vsa_tm.pf_last_end[area];
      if (vsa_tm.eng_plan_end > start) start = vsa_tm.eng_plan_end;
      if (!vsa_tcfg.pf_port_sep && vsa_tm.port_free > start) start = vsa_tm.port_free;
      if (vsa_timing_now > start) start = vsa_timing_now;
      end = start + (uint64_t)vsa_tcfg.pf_lat;
      vsa_tm.pf_last_end[area] = end;
      if (end > vsa_tm.eng_plan_end) vsa_tm.eng_plan_end = end;
      if (!vsa_tcfg.pf_port_sep && end > vsa_tm.port_free) vsa_tm.port_free = end;
    } else {
      start = vsa_tm.pf_last_end[area] + 1;
      if (vsa_tm.eng_issue_end > start) start = vsa_tm.eng_issue_end;
      if (!vsa_tcfg.pf_port_sep && vsa_tm.port_free > start) start = vsa_tm.port_free;
      if (vsa_timing_now > start) start = vsa_timing_now;
      end = start + (uint64_t)vsa_tcfg.pf_lat;
      vsa_tm.pf_last_end[area] = start;
      if (start + 1 > vsa_tm.eng_issue_end) vsa_tm.eng_issue_end = start + 1;
      if (!vsa_tcfg.pf_port_sep && end > vsa_tm.port_free) vsa_tm.port_free = end;
    }
    vsa_tm.pf_start[area][j & 15] = start;
    vsa_tm.pf_end[area][j & 15] = end;
    vsa_tm.pf_planned[area] = j + 1;
  }
}

uint64_t vsa_timing_pf_inflight_end(uint64_t t) {
  // A real shared memory port cannot preempt an already-issued APB
  // read.  If a serial prefetch transaction is in flight at t, demand
  // waits for that transaction to finish; queued (not yet issued)
  // prefetches are pushed later by vsa_timing_shift_pf().
  uint64_t r = t;
  if (vsa_tcfg.pf_port_sep) return r;  // separate prefetch port: no interference
  for (int area = 0; area < 32; area++) {
    int lo = vsa_tm.pf_consumed[area];
    int hi = vsa_tm.pf_planned[area];
    for (int j = lo; j < hi; j++) {
      int slot = j & 15;
      if (vsa_tm.pf_start[area][slot] <= t &&
          vsa_tm.pf_end[area][slot] > r)
        r = vsa_tm.pf_end[area][slot];
    }
  }
  return r;
}

uint64_t vsa_timing_demand_inflight(uint64_t t) {
  // Elbrus-style arbitration: the main pipeline always has priority on the
  // shared data port.  In-flight prefetch transactions never make a demand
  // load/store wait; a serial prefetch that is in flight when demand arrives
  // is stretched around the demand transaction in vsa_timing_shift_pf()
  // instead (prefetch loses port cycles, the core loses none).
  return t;
}

void vsa_timing_shift_pf(uint64_t t, uint64_t d) {
  if (!vsa_tcfg.enabled || vsa_tcfg.pf_port_sep || d == 0) return;
  for (int area = 0; area < 32; area++) {
    int lo = vsa_tm.pf_consumed[area];
    int hi = vsa_tm.pf_planned[area];
    if (lo >= hi) continue;
    int changed = 0;
    for (int j = lo; j < hi; j++) {
      int slot = j & 15;
      if (vsa_tm.pf_start[area][slot] >= t) {
        vsa_tm.pf_start[area][slot] += d;
        vsa_tm.pf_end[area][slot] += d;
        changed = 1;
      }
    }
    if (changed)
      vsa_tm.pf_last_end[area] = vsa_tcfg.pf_serial
          ? vsa_tm.pf_end[area][(hi - 1) & 15]
          : vsa_tm.pf_start[area][(hi - 1) & 15];
  }
  if (vsa_tcfg.pf_serial) {
    uint64_t e = 0;
    for (int area = 0; area < 32; area++) {
      if (vsa_tm.pf_consumed[area] < vsa_tm.pf_planned[area] &&
          vsa_tm.pf_last_end[area] > e)
        e = vsa_tm.pf_last_end[area];
    }
    vsa_tm.eng_plan_end = e;
  } else if (vsa_tm.eng_issue_end >= t) {
    vsa_tm.eng_issue_end += d;
  }
}
