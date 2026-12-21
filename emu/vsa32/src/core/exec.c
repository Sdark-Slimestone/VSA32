#include "cpu.h"
#include <string.h>
#include <stdio.h>

unsigned long long vsa_win_max_depth = 0;
unsigned long long vsa_win_pushes = 0;
unsigned long long vsa_win_pops = 0;

// ------------------------------------------------------- 指令解码结构

typedef struct {
  int op, rd, rs1, rs2, f3, f7;
  int32_t imm;
  uint32_t word, csr;
  int lane;
} BIns;

typedef struct {
  int tag;
  int cond, pd, rs1, rs2, imm, popop, ps1, ps2, inv, rd;
} PIns;

typedef struct {
  int tag;
  int rd, rs1, sreg, area, sx, imm, mask, code, flags, lane;
  int nbase, nsize, ncur, pbase, psize, pcur;
} XIns;

// ------------------------------------------------------- 工具

static uint64_t bits64(const uint64_t *b, int lo, int width) {
  int wi = lo >> 6, off = lo & 63;
  uint64_t v = b[wi] >> off;
  if (off + width > 64) v |= b[wi + 1] << (64 - off);
  if (width >= 64) return v;
  return v & ((1ULL << width) - 1ULL);
}

static uint32_t div_s(uint32_t a, uint32_t b) {
  if (b == 0) return 0xFFFFFFFFu;
  if (a == 0x80000000u && b == 0xFFFFFFFFu) return 0x80000000u;
  return (uint32_t)((int32_t)a / (int32_t)b);
}

static uint32_t div_u(uint32_t a, uint32_t b) {
  return (b == 0) ? 0xFFFFFFFFu : a / b;
}

static uint32_t rem_s(uint32_t a, uint32_t b) {
  if (b == 0) return a;
  if (a == 0x80000000u && b == 0xFFFFFFFFu) return 0;
  return (uint32_t)((int32_t)a % (int32_t)b);
}

static uint32_t rem_u(uint32_t a, uint32_t b) {
  return (b == 0) ? a : a % b;
}

// ------------------------------------------------------- 基础车道解码

static int decode_base(uint32_t w, BIns *d) {
  int op = (int)(w & 0x7F);
  int rd = (int)((w >> 7) & 31);
  int f3 = (int)((w >> 12) & 7);
  int rs1 = (int)((w >> 15) & 31);
  int rs2 = (int)((w >> 20) & 31);
  int f7 = (int)((w >> 25) & 0x7F);
  d->op = op; d->rd = rd; d->rs1 = rs1; d->rs2 = rs2; d->f3 = f3; d->f7 = f7; d->imm = 0;
  d->word = w; d->csr = (w >> 20) & 0xFFFu;
  switch (op) {
    case 0x01:  // ALU-R
      if (f7 == 0x20) {
        if (f3 != 0 && f3 != 5) return -1;
      } else if (f7 != 0x00 && f7 != 0x01) {
        return -1;
      }
      return 0;
    case 0x02: {  // ALU-I
      if (f3 == 1) {
        if (((w >> 25) & 0x7F) != 0) return -1;
      } else if (f3 == 5) {
        uint32_t t = (w >> 25) & 0x7F;
        if (t != 0 && t != 0x20) return -1;
      } else if (!(f3 == 0 || f3 == 2 || f3 == 3 || f3 == 4 || f3 == 6 || f3 == 7)) {
        return -1;
      }
      d->imm = vsa_sext((w >> 20) & 0xFFF, 12);
      return 0;
    }
    case 0x03:  // LOAD
      if (!(f3 == 0 || f3 == 1 || f3 == 2 || f3 == 4 || f3 == 5)) return -1;
      d->imm = vsa_sext((w >> 20) & 0xFFF, 12);
      return 0;
    case 0x04: {  // STORE
      if (!(f3 == 0 || f3 == 1 || f3 == 2)) return -1;
      uint32_t s = (((w >> 25) & 0x7F) << 5) | ((w >> 7) & 0x1F);
      d->imm = vsa_sext(s, 12);
      return 0;
    }
    case 0x05: {  // BRANCH
      if (!(f3 == 0 || f3 == 1 || f3 == 4 || f3 == 5 || f3 == 6 || f3 == 7)) return -1;
      uint32_t b = (((w >> 31) & 1u) << 12) | (((w >> 7) & 1u) << 11) |
                   (((w >> 25) & 0x3Fu) << 5) | (((w >> 8) & 0xFu) << 1);
      d->imm = vsa_sext(b, 13);
      return 0;
    }
    case 0x06: {  // JAL
      uint32_t j = (((w >> 31) & 1u) << 20) | (((w >> 12) & 0xFFu) << 12) |
                   (((w >> 20) & 1u) << 11) | (((w >> 21) & 0x3FFu) << 1);
      d->imm = vsa_sext(j, 21);
      return 0;
    }
    case 0x07:  // JALR
      d->imm = vsa_sext((w >> 20) & 0xFFF, 12);
      return 0;
    case 0x0B: {  // CALL direct, J-type
      uint32_t j = (((w >> 31) & 1u) << 20) | (((w >> 12) & 0xFFu) << 12) |
                   (((w >> 20) & 1u) << 11) | (((w >> 21) & 0x3FFu) << 1);
      d->imm = vsa_sext(j, 21);
      return 0;
    }
    case 0x2B:  // CALLR, f3=1 I-type rs1+imm
      if (f3 == 1 && rd == 0) { d->imm = vsa_sext((w >> 20) & 0xFFF, 12); return 0; }
      return -1;
    case 0x3B:  // RETW fixed word
      return (w == 0x0000003Bu) ? 0 : -1;
    case 0x08:  // LUI
    case 0x09:  // AUIPC
      d->imm = (int32_t)(w & 0xFFFFF000u);
      return 0;
    case 0x73:  // SYSTEM (v0.12 Zicsr + ecall/ebreak/mret)
      if (f3 == 1 || f3 == 2 || f3 == 3 || f3 == 5 || f3 == 6 || f3 == 7)
        return 0;
      if (f3 == 0 && (w == 0x00000073u || w == 0x00100073u ||
                      w == 0x30200073u))
        return 0;
      return -1;
    default:
      return -1;
  }
}

// ------------------------------------------------------- P 车道解码

static int decode_p(uint32_t body, PIns *d) {
  int tag = (int)((body >> 24) & 0xF);
  uint32_t f = body & 0xFFFFFFu;
  memset(d, 0, sizeof(*d));
  d->tag = tag;
  if (tag == 1) {   // pcmp.r
    if (f & 0xFF) return -1;
    d->cond = (int)((f >> 21) & 7);
    d->pd = (int)((f >> 18) & 7);
    d->rs1 = (int)((f >> 13) & 31);
    d->rs2 = (int)((f >> 8) & 31);
    return 0;
  }
  if (tag == 2) {   // pcmp.i
    if (f & 1) return -1;
    d->cond = (int)((f >> 21) & 7);
    d->pd = (int)((f >> 18) & 7);
    d->rs1 = (int)((f >> 13) & 31);
    d->imm = vsa_sext((f >> 1) & 0xFFF, 12);
    return 0;
  }
  if (tag == 3) {   // pop
    if (f & 0xFFF) return -1;
    d->popop = (int)((f >> 21) & 7);
    if (d->popop == 7) return -1;
    d->pd = (int)((f >> 18) & 7);
    d->ps1 = (int)((f >> 15) & 7);
    d->ps2 = (int)((f >> 12) & 7);
    return 0;
  }
  if (tag == 4) {   // psel
    if (f & 0x1F) return -1;
    d->pd = (int)((f >> 21) & 7);
    d->inv = (int)((f >> 20) & 1);
    d->rs1 = (int)((f >> 15) & 31);
    d->rs2 = (int)((f >> 10) & 31);
    d->rd = (int)((f >> 5) & 31);
    return 0;
  }
  return -1;
}

// ------------------------------------------------------- X 车道解码

static int decode_x(uint32_t body, XIns *d) {
  int tag = (int)((body >> 16) & 0xF);
  uint32_t f = body & 0xFFFFu;
  memset(d, 0, sizeof(*d));
  d->tag = tag;
  switch (tag) {
    case 1:   // WIN
      if (f & 0xF) return -1;
      d->imm = vsa_sext(f >> 4, 12);
      return 0;
    case 2:   // WAIT
      if (f >> 4) return -1;
      d->mask = (int)(f & 0xF);
      return 0;
    case 3:   // SYS
      if (f >> 12) return -1;
      d->code = (int)(f & 0xFFF);
      return 0;
    case 4:   // ERET
      return (f == 0) ? 0 : -1;
    case 5:   // SRRD: [15:11] rd, [10:3] sreg(8), [2:0] 0
      if (f & 0x7u) return -1;
      d->rd = (int)((f >> 11) & 31);
      d->sreg = (int)((f >> 3) & 0xFF);
      return 0;
    case 6:   // SRWR: [15:11] rs1, [10:3] sreg(8), [2:0] 0
      if (f & 0x7u) return -1;
      d->rs1 = (int)((f >> 11) & 31);
      d->sreg = (int)((f >> 3) & 0xFF);
      return 0;
    case 7:   // MOVA: [15:11] rd, [10:6] area(5), [5] sx, [4:0] 0
      if (f & 0x1Fu) return -1;
      d->rd = (int)((f >> 11) & 31);
      d->area = (int)((f >> 6) & 31);
      d->sx = (int)((f >> 5) & 1);
      return 0;
    case 8:   // PFSTRM: [4:0] area(5), [15:5] 0
      if (f >> 5) return -1;
      d->area = (int)(f & 31);
      return 0;
    case 9:   // PFEND: [4:0] area(5), [15:5] 0
      if (f >> 5) return -1;
      d->area = (int)(f & 31);
      return 0;
    case 10:  // ROT
      if (f >> 4) return -1;
      d->flags = (int)(f & 0xF);
      return 0;
    case 11:  // BAP: [15:11] rs1, [10:0] 0
      if (f & 0x7FFu) return -1;
      d->rs1 = (int)((f >> 11) & 31);
      return 0;
    case 12:  // EAP: all 0
      return (f == 0) ? 0 : -1;
    case 13: { // SETROT: combined numeric/predicate rotation config
      int nbase = (f & 1) ? 8 : 0;
      int nsc = (int)((f >> 1) & 3u);
      if (nsc == 3) return -1;
      int nsize = nsc == 0 ? 0 : (nsc == 1 ? 8 : 16);
      int ncur = (int)((f >> 3) & 0xFu);
      int pbase = (int)((f >> 7) & 3u) * 8;
      int psc = (int)((f >> 9) & 3u);
      int psize = psc == 0 ? 0 : (psc == 1 ? 8 : (psc == 2 ? 16 : 32));
      int pcur = (int)((f >> 11) & 0x1Fu);
      if (nsize > 0) {
        if (nbase + nsize > 16 || ncur >= nsize) return -1;
      } else if (ncur != 0) return -1;
      if (psize > 0) {
        if (pbase + psize > 32 || pcur >= psize) return -1;
      } else if (pcur != 0) return -1;
      d->nbase = nbase; d->nsize = nsize; d->ncur = ncur;
      d->pbase = pbase; d->psize = psize; d->pcur = pcur;
      return 0;
    }
    default:
      return -1;
  }
}

// ------------------------------------------------------- 可编程 AAU 引擎（v0.11）

#define AAU_PUMP_BUDGET 4096

// 推进微程序引擎直到 FIFO 满背压 / STOP / 错误。与 vsa.py VsaSim.aau_pump
// 逐条镜像。返回 0 正常（可能仍 active，因 FIFO 满而阻塞），返回 1 表示
// APB_ERROR（cause 5），*tinfo 写入 EINFO。
static int aau_pump(CPU_State *s, int *tinfo) {
  int steps = 0;
  while (s->aau_on) {
    if (++steps > AAU_PUMP_BUDGET) {
      *tinfo = 0;
      return 1;
    }
    if (s->aau_pf_active) {
      if (s->aau_pf_rem == 0) {
        s->aau_pf_active = 0;
        s->aau_pc = s->aau_pc + 8u;
        continue;
      }
      ApbStream *st = &s->stream[s->aau_pf_area];
      if (st->nfifo >= vsa_apb_depth) {
        vsa_stats.aau_bp++;
        return 0;  // 背压：引擎保持 active
      }
      uint32_t w = s->aau_pf_ctrl & 3u;
      if (w == 3u) {
        st->err = 1;
        vsa_stats.pf_errors++;
        s->aau_on = 0; s->aau_done = 1; s->aau_err = 1; s->aau_pf_active = 0;
        return 0;
      }
      uint32_t size = 1u << w;
      uint32_t addr = s->aau_pf_addr;
      if (addr & (size - 1u)) {
        st->err = 1;
        vsa_stats.pf_errors++;
        s->aau_on = 0; s->aau_done = 1; s->aau_err = 1; s->aau_pf_active = 0;
        return 0;
      }
      st->fifo[st->nfifo++] = mem_read_plain(addr, (int)size);
      vsa_stats.pf_requests++;
      vsa_stats.pf_bytes += size;
      vsa_stats.pf_areas |= 1u << s->aau_pf_area;
      if ((unsigned long long)st->nfifo > vsa_stats.pf_max_fifo)
        vsa_stats.pf_max_fifo = (unsigned long long)st->nfifo;
      if (vsa_tcfg.enabled) vsa_timing_plan_new(s->aau_pf_area, st);
      s->aau_pf_addr = addr + s->aau_pf_stride;
      s->aau_pf_rem--;
      continue;
    }
    uint32_t pc = s->aau_pc;
    if ((pc & 7u) || ((uint32_t)(pc - s->aau_start) >= 256u)) {
      *tinfo = 0;
      return 1;
    }
    uint32_t w0 = mem_read_plain(pc, 4);
    uint32_t w1 = mem_read_plain(pc + 4u, 4);
    if (w1 >> 13) {
      *tinfo = 0;
      return 1;
    }
    uint32_t op = w1 & 0xFFu;
    uint32_t aux = (w1 >> 8) & 31u;
    uint32_t pcnext = pc + 8u;
    if (op == 0) {  // STOP
      if (aux != 0) { *tinfo = 0; return 1; }
      s->aau_on = 0; s->aau_done = 1; s->aau_pf_active = 0;
      return 0;
    } else if (op >= 1 && op <= 4) {  // SET_BASE/STRIDE/COUNT/CTRL
      s->sreg[64 + 4 * aux + (op - 1)] = w0;
      s->aau_pc = pcnext;
    } else if (op == 5) {             // ADD_BASE
      s->sreg[64 + 4 * aux] += w0;
      s->aau_pc = pcnext;
    } else if (op == 6) {             // PF
      uint32_t area = aux;
      uint32_t base = s->sreg[64 + 4 * area + 0];
      uint32_t stride = s->sreg[64 + 4 * area + 1];
      uint32_t count = s->sreg[64 + 4 * area + 2];
      uint32_t ctrl = s->sreg[64 + 4 * area + 3];
      if ((ctrl & 3u) == 3u) {
        *tinfo = (int)area;
        return 1;
      }
      s->aau_pf_active = 1;
      s->aau_pf_area = (int)area;
      s->aau_pf_rem = count;
      s->aau_pf_addr = base;
      s->aau_pf_stride = stride;
      s->aau_pf_ctrl = ctrl;
      // v0.15: latch the element width for MOVA_sx (same as PFSTRM does).
      s->stream[area].ctrl = ctrl;
      // pc 在整个 PF 记录发完后才前进
    } else if (op == 7) {             // SET_R
      if (aux >= AAU_MREGS) { *tinfo = 0; return 1; }
      s->aau_reg[aux] = w0;
      s->aau_pc = pcnext;
    } else if (op == 8) {             // ADD_R
      if (aux >= AAU_MREGS) { *tinfo = 0; return 1; }
      s->aau_reg[aux] += w0;
      s->aau_pc = pcnext;
    } else if (op == 9) {             // DJNZ
      if (aux >= AAU_MREGS) { *tinfo = 0; return 1; }
      s->aau_reg[aux] -= 1u;
      if (s->aau_reg[aux] != 0) {
        int32_t off = (int32_t)w0;
        s->aau_pc = (uint32_t)((int64_t)(int32_t)pcnext + (int64_t)off * 8);
      } else {
        s->aau_pc = pcnext;
      }
    } else {
      *tinfo = 0;
      return 1;
    }
  }
  return 0;
}

// ------------------------------------------------------- 执行一个 bundle
// ---------------- timing model: per-bundle analysis / commit ---------------
typedef struct {
  int ctrl_kind;   // 0 none, 1 bcc, 2 jal, 3 jalr, 4 redirect (mret/eret)
  BIns *cd;
  int lane;
  int paired_ret;  // valid `jalr r0,r31,0 | win -1` paired-return bundle
  uint32_t ipc;
  VsaPredInfo pred;
  int has_pred;
  uint32_t pred_next;
  int serialize, mova, mova_underrun, occ, wb_occ;
  int nload_writes;
  int load_rd[8];
  uint64_t load_ready[8];
  int nwrites;
  int w_kind[16], w_idx[16], w_type[16];
  uint64_t w_lat[16];
  uint64_t t0, issue;
  uint64_t w_loaduse, w_muldiv, w_serialize, w_other, w_memport, w_mova;
} VsaPlan;

static void plan_write(VsaPlan *p, int kind, int idx, int type, uint64_t lat) {
  if (p->nwrites < 16) {
    p->w_kind[p->nwrites] = kind;
    p->w_idx[p->nwrites] = idx;
    p->w_type[p->nwrites] = type;
    p->w_lat[p->nwrites] = lat;
    p->nwrites++;
  }
}

// Simple optional D-cache timing model (enabled by --dcache). Timing only;
// functional memory is unchanged. Prefetch APB/AAU reads bypass this cache.
#define VSA_DCACHE_MAX 4096
static uint32_t vsa_dc_tag[VSA_DCACHE_MAX];
static uint32_t vsa_dc_valid[VSA_DCACHE_MAX];
static uint32_t vsa_dc_age[VSA_DCACHE_MAX];
static uint32_t vsa_dc_clock = 0;

static uint64_t vsa_dcache_access(uint32_t addr, int is_store) {
  if (!vsa_dcache_enable) return 0;
  int lb = vsa_dcache_line_bits;
  int sb = vsa_dcache_set_bits;
  int ways = vsa_dcache_ways;
  if (ways < 1) ways = 1;
  if (ways > 8) ways = 8;
  int sets = 1 << sb;
  if (sets > 512) sets = 512;
  uint32_t line = addr >> lb;
  uint32_t tag = line >> sb;
  int set = (int)(line & (uint32_t)(sets - 1));
  int hit = -1, victim = 0;
  uint32_t oldest = 0xFFFFFFFFu;
  for (int w = 0; w < ways; w++) {
    int slot = set * ways + w;
    if (vsa_dc_valid[slot] && vsa_dc_tag[slot] == tag) { hit = w; break; }
    if (!vsa_dc_valid[slot] && oldest != 0xFFFFFFFEu) { victim = w; oldest = 0xFFFFFFFEu; }
    else if (oldest != 0xFFFFFFFEu && vsa_dc_age[slot] < oldest) { oldest = vsa_dc_age[slot]; victim = w; }
  }
  vsa_dc_clock++;
  int slot = set * ways + (hit >= 0 ? hit : victim);
  if (hit < 0) {
    vsa_dc_valid[slot] = 1;
    vsa_dc_tag[slot] = tag;
    vsa_dc_age[slot] = 0;
  }
  vsa_dc_age[slot] = vsa_dc_clock;
  if (hit >= 0) return (uint64_t)vsa_dcache_hit_lat;
  return (uint64_t)(is_store ? vsa_tcfg.store_lat : vsa_tcfg.load_lat);
}

static void timing_analyze(VsaPlan *p, BIns *bops, int nbops, PIns *pops,
                           int npops, XIns *xops, int nxops, uint32_t pc,
                           CPU_State *old, const uint64_t *braw, int bsz,
                           uint32_t align_mask, int paired_ret) {
  VsaTiming *tm = &vsa_tm;
  memset(p, 0, sizeof(*p));
  p->mova = -1;
  p->wb_occ = 1;
  p->paired_ret = paired_ret ? 1 : 0;
  uint64_t t = old->cycle;
  p->t0 = t;
  p->pred_next = pc + (uint32_t)bsz;
  int r_kind[64], r_idx[64], nr = 0;
  // pass 1: collect reads/writes/flags
  for (int i = 0; i < nbops; i++) {
    BIns *d = &bops[i];
    int op = d->op, rd = d->rd, rs1 = d->rs1, rs2 = d->rs2;
    if (op == 0x01) {
      if (nr < 62) { r_kind[nr] = 0; r_idx[nr++] = rs1; r_kind[nr] = 0; r_idx[nr++] = rs2; }
      if (d->f7 == 1) {
        int lat = (d->f3 >= 4) ? vsa_tcfg.div_lat : vsa_tcfg.mul_lat;
        if (lat > p->occ) p->occ = lat;
        if (rd) plan_write(p, 0, rd, 1, (uint64_t)lat);
      } else if (rd) {
        plan_write(p, 0, rd, 0, 1);
      }
    } else if (op == 0x02) {
      if (nr < 63) { r_kind[nr] = 0; r_idx[nr++] = rs1; }
      if (rd) plan_write(p, 0, rd, 0, 1);
    } else if (op == 0x03) {
      if (nr < 63) { r_kind[nr] = 0; r_idx[nr++] = rs1; }
    } else if (op == 0x04) {
      if (nr < 62) { r_kind[nr] = 0; r_idx[nr++] = rs1; r_kind[nr] = 0; r_idx[nr++] = rs2; }
    } else if (op == 0x05) {
      if (nr < 62) { r_kind[nr] = 0; r_idx[nr++] = rs1; r_kind[nr] = 0; r_idx[nr++] = rs2; }
      if (p->ctrl_kind == 0) { p->ctrl_kind = 1; p->cd = d; p->lane = d->lane; }
    } else if (op == 0x06) {
      if (rd) plan_write(p, 0, rd, 0, 1);
      if (p->ctrl_kind == 0) { p->ctrl_kind = 2; p->cd = d; p->lane = d->lane; }
    } else if (op == 0x07) {
      if (nr < 63) { r_kind[nr] = 0; r_idx[nr++] = rs1; }
      if (rd) plan_write(p, 0, rd, 0, 1);
      if (p->ctrl_kind == 0) { p->ctrl_kind = 3; p->cd = d; p->lane = d->lane; }
    } else if (op == 0x08 || op == 0x09) {
      if (rd) plan_write(p, 0, rd, 0, 1);
    } else if (op == 0x73) {
      p->serialize = 1;
      if (d->f3 == 0) {
        if (d->word == 0x30200073u) { p->ctrl_kind = 4; p->lane = d->lane; }
      } else {
        if (d->f3 < 5 && nr < 63) { r_kind[nr] = 0; r_idx[nr++] = rs1; }
        if (rd) plan_write(p, 0, rd, 0, 1);
      }
    }
  }
  // guard predicate reads (including guard-false lanes)
  for (int k = 0; k < vsa_nb; k++) {
    uint32_t guard = (uint32_t)(bits64(braw, 36 * k + 32, 4) & 0xFu);
    if (guard) {
      int pi = (int)(guard & 7u);
      if (pi && nr < 63) { r_kind[nr] = 1; r_idx[nr++] = pi; }
    }
  }
  // P lanes
  for (int i = 0; i < npops; i++) {
    PIns *d = &pops[i];
    if (d->tag == 1) { // pcmp.r
      if (nr < 62) { r_kind[nr] = 0; r_idx[nr++] = d->rs1; r_kind[nr] = 0; r_idx[nr++] = d->rs2; }
      if (d->pd) plan_write(p, 1, d->pd, 0, 1);
    } else if (d->tag == 2) {
      if (nr < 63) { r_kind[nr] = 0; r_idx[nr++] = d->rs1; }
      if (d->pd) plan_write(p, 1, d->pd, 0, 1);
    } else if (d->tag == 3) {
      if (d->ps1 && nr < 63) { r_kind[nr] = 1; r_idx[nr++] = d->ps1; }
      if (d->ps2 && nr < 63) { r_kind[nr] = 1; r_idx[nr++] = d->ps2; }
      if (d->pd) plan_write(p, 1, d->pd, 0, 1);
    } else if (d->tag == 4) {
      if (d->pd && nr < 63) { r_kind[nr] = 1; r_idx[nr++] = d->pd; }
      if (nr < 62) { r_kind[nr] = 0; r_idx[nr++] = d->rs1; r_kind[nr] = 0; r_idx[nr++] = d->rs2; }
      if (d->rd) plan_write(p, 0, d->rd, 0, 1);
    }
  }
  // X lanes
  for (int i = 0; i < nxops; i++) {
    XIns *d = &xops[i];
    switch (d->tag) {
      case 1: p->serialize = 1; break;                       // WIN
      case 2: break;                                          // WAIT
      case 3: break;                                          // SYS
      case 4: p->serialize = 1; p->ctrl_kind = 4; p->lane = d->lane; break; // ERET
      case 5: // SRRD
        if (nr < 63) { r_kind[nr] = 2; r_idx[nr++] = d->sreg; }
        if (d->rd) plan_write(p, 0, d->rd, 0, 1);
        break;
      case 6: // SRWR
        if (nr < 63) { r_kind[nr] = 0; r_idx[nr++] = d->rs1; }
        if (d->sreg == 0) p->serialize = 1; // only WINBASE/cw changes mapping
        if ((d->sreg >= 1 && d->sreg <= 14) || (d->sreg >= 64 && d->sreg < 192))
          plan_write(p, 2, d->sreg, 0, 1);
        break;
      case 7: // MOVA
        if (d->rd) plan_write(p, 0, d->rd, 0, 1);
        p->mova = d->area;
        break;
      case 8: // PFSTRM
        for (int j = 0; j < 4; j++)
          if (nr < 63) { r_kind[nr] = 2; r_idx[nr++] = 64 + 4 * d->area + j; }
        break;
      case 9: break;                                         // PFEND
      case 10: // ROT
        for (int s = 8; s < 14; s++)
          if (nr < 63) { r_kind[nr] = 2; r_idx[nr++] = s; }
        plan_write(p, 2, 10, 0, 1);
        plan_write(p, 2, 13, 0, 1);
        break;
      case 11: // BAP
        if (nr < 63) { r_kind[nr] = 0; r_idx[nr++] = d->rs1; }
        p->serialize = 1;
        break;
      case 12: p->serialize = 1; break;                      // EAP
      case 13: // SETROT: writes all numeric/pred rotation SREGs
        for (int s = 8; s < 14; s++)
          plan_write(p, 2, s, 0, 1);
        break;
      default: break;
    }
  }
  // ---- RAW / scoreboard
  if (p->serialize) {
    uint64_t mr = 0;
    for (int i = 0; i < 32; i++) if (tm->gpr_ready[i] > mr) mr = tm->gpr_ready[i];
    for (int i = 0; i < 8; i++) if (tm->pred_ready[i] > mr) mr = tm->pred_ready[i];
    for (int i = 0; i < 256; i++) if (tm->sreg_ready[i] > mr) mr = tm->sreg_ready[i];
    if (mr > t) { p->w_serialize += mr - t; t = mr; }
  } else {
    for (int i = 0; i < nr; i++) {
      if (r_kind[i] == 0) {
        int idx = r_idx[i];
        uint64_t r = tm->gpr_ready[idx];
        if (r > t) {
          int ty = tm->gpr_type[idx];
          uint64_t d = r - t;
          if (ty == 1) p->w_loaduse += d;
          else if (ty == 2) p->w_muldiv += d;
          else p->w_other += d;
          t = r;
        }
      } else if (r_kind[i] == 1) {
        uint64_t r = tm->pred_ready[r_idx[i]];
        if (r > t) { p->w_other += r - t; t = r; }
      } else {
        uint64_t r = tm->sreg_ready[r_idx[i]];
        if (r > t) { p->w_other += r - t; t = r; }
      }
    }
  }
  // ---- memory port (demand ops; shared with the prefetch engine)
  {
    // ysyx-style single-outstanding memory port: one demand load/store
    // transaction at a time; it occupies the port until completion.
    uint64_t port_t = t;
    int had_mem = 0;
    for (int i = 0; i < nbops; i++) {
      BIns *d = &bops[i];
      if (d->op != 3 && d->op != 4) continue;
      had_mem = 1;
      if (tm->port_free > port_t) port_t = tm->port_free;
      uint64_t dly = (uint64_t)((d->op == 3) ? vsa_tcfg.load_lat : vsa_tcfg.store_lat);
      if (vsa_dcache_enable) {
        uint32_t da = gpr_read(old, d->rs1) + (uint32_t)d->imm;
        dly = vsa_dcache_access(da, d->op == 4);
      }
      vsa_timing_shift_pf(port_t, dly);
      uint64_t end = port_t + dly;
      tm->port_free = end;
      if (d->op == 3 && p->nload_writes < 8) {
        p->load_rd[p->nload_writes] = d->rd;
        p->load_ready[p->nload_writes] = end + 1;
        p->nload_writes++;
      }
      port_t = end;
    }
    if (had_mem && port_t > t) {
      p->w_memport += port_t - t;
      t = port_t;
    }
  }
  // ---- MOVA availability
  if (p->mova >= 0) {
    ApbStream *s = &old->stream[p->mova];
    if (s->nfifo > 0) {
      int idx = tm->pf_consumed[p->mova];
      uint64_t avail = tm->pf_end[p->mova][idx & 15];
      if (avail > t) { p->w_mova += avail - t; t = avail; }
    } else {
      p->mova_underrun = 1;
    }
  }
  // optional GPR writeback port occupancy (0 = unconstrained)
  if (vsa_tcfg.wb_ports > 0) {
    int gpr_writes = 0;
    for (int i = 0; i < p->nwrites; i++)
      if (p->w_kind[i] == 0) gpr_writes++;
    for (int i = 0; i < p->nload_writes; i++)
      if (p->load_rd[i]) gpr_writes++;
    if (gpr_writes > vsa_tcfg.wb_ports)
      p->wb_occ = (gpr_writes + vsa_tcfg.wb_ports - 1) / vsa_tcfg.wb_ports;
  }
  p->issue = t;
  if (p->occ < 1) p->occ = 1;
  // ---- prediction
  if (vsa_tcfg.branch_model != 0 && p->ctrl_kind >= 1 && p->ctrl_kind <= 3) {
    p->ipc = (pc + 4u * (uint32_t)p->lane) & 0xFFFFFFFFu;
    vsa_bp_predict(p->ctrl_kind, pc, p->ipc, p->cd->imm, p->cd->rd, p->cd->rs1,
                   bsz, align_mask, &p->pred,
                   (p->ctrl_kind == 3 && p->paired_ret) ? 1 : 0);
    p->has_pred = 1;
    p->pred_next = p->pred.pred_next;
  }
}

static uint64_t timing_commit(VsaPlan *p, uint32_t nextpc, int taken,
                              CPU_State *old, CPU_State *next) {
  VsaTiming *tm = &vsa_tm;
  uint64_t t = p->issue;
  int mispred = 0, redirect = 0;
  if (vsa_tcfg.branch_model == 0) {
    if (p->ctrl_kind >= 1 && p->ctrl_kind <= 3)
      vsa_bp_count_ideal(p->ctrl_kind, p->cd->rd, p->cd->rs1, p->cd->imm,
                         (p->ctrl_kind == 3 && p->paired_ret) ? 1 : 0);
  } else {
    if (p->ctrl_kind >= 1 && p->ctrl_kind <= 3) {
      int at = (p->ctrl_kind == 1) ? (taken ? 1 : 0) : 1;
      uint32_t atgt = at ? nextpc : 0;
      if (p->has_pred) {
        if (!vsa_bp_finish(&p->pred, at, atgt, nextpc)) mispred = 1;
      } else if (p->pred_next != nextpc) {
        mispred = 1;
      }
    } else if (p->ctrl_kind == 4) {
      if (p->pred_next != nextpc) redirect = 1;
    }
  }
  int if_lat = vsa_tcfg.if_lat;
  int occ = p->occ;
  int wb_occ = p->wb_occ > 0 ? p->wb_occ : 1;
  int pre = if_lat > occ ? if_lat : occ;
  if (wb_occ > pre) pre = wb_occ;
  uint64_t interval = (uint64_t)pre;
  uint64_t flush = (mispred || redirect) ? (uint64_t)vsa_tcfg.resolve_idx : 0;
  interval += flush;
  tm->st_base += 1;
  if (if_lat > 1) tm->st_fetch += (uint64_t)(if_lat - 1);
  if (occ > if_lat) tm->st_muldiv += (uint64_t)(occ - if_lat);
  if (wb_occ > (if_lat > occ ? if_lat : occ))
    tm->st_wb += (uint64_t)(wb_occ - (if_lat > occ ? if_lat : occ));
  if (mispred) tm->st_branch += flush;
  if (redirect) tm->st_redirect += flush;
  tm->st_loaduse += p->w_loaduse;
  tm->st_muldiv += p->w_muldiv;
  tm->st_serialize += p->w_serialize;
  tm->st_other += p->w_other;
  tm->st_memport += p->w_memport;
  tm->st_mova += p->w_mova;
  if (p->serialize) {
    memset(tm->gpr_ready, 0, sizeof(tm->gpr_ready));
    memset(tm->gpr_type, 0, sizeof(tm->gpr_type));
    memset(tm->pred_ready, 0, sizeof(tm->pred_ready));
    memset(tm->sreg_ready, 0, sizeof(tm->sreg_ready));
  }
  for (int i = 0; i < p->nwrites; i++) {
    uint64_t ready;
    int ty;
    if (p->w_type[i] == 1) {
      ready = t + p->w_lat[i];
      ty = 2;
    } else {
      ready = t + 1;
      ty = 0;
    }
    int idx = p->w_idx[i];
    if (p->w_kind[i] == 0) {
      if (ready >= tm->gpr_ready[idx]) {
        tm->gpr_ready[idx] = ready;
        tm->gpr_type[idx] = (uint8_t)ty;
      }
    } else if (p->w_kind[i] == 1) {
      if (ready > tm->pred_ready[idx]) tm->pred_ready[idx] = ready;
    } else {
      if (ready > tm->sreg_ready[idx]) tm->sreg_ready[idx] = ready;
    }
  }
  for (int i = 0; i < p->nload_writes; i++) {
    int rd = p->load_rd[i];
    uint64_t ready = p->load_ready[i];
    if (rd && ready >= tm->gpr_ready[rd]) {
      tm->gpr_ready[rd] = ready;
      tm->gpr_type[rd] = 1;
    }
  }
  (void)old;
  (void)next;
  vsa_last_commit = 1;
  vsa_last_issue = t;
  return t + interval;
}

int isa_exec_once(void) {
  if (vsa_halted) return 1;
  vsa_last_commit = 0;
  // v0.13: 机器定时器中断在 bundle 边界采样（先于下一条 bundle）
  if (timer_pending(&cpu)) {
    if (cpu.csr[CSR_MTVEC] == 0) {
      vsa_halted = 1;
      vsa_error = 1;
      vsa_exit_code = 0x80000007;
      vsa_trap_cause = 0x80000007;
      vsa_trap_info = 0;
      return 1;
    }
    CPU_State t = cpu;
    take_rv_trap(&t, cpu.pc, 0x80000007u, 0);
    cpu = t;
    return 0;
  }
  // v0.14: a fresh bundle may read UART RBR; its pop is committed below.
  uart_input_begin_bundle();
  CPU_State old = cpu;
  CPU_State next = cpu;
  uint32_t pc = old.pc;
  uint64_t b[4] = {0, 0, 0, 0};
  int nwords = vsa_bsz / 8;
  for (int i = 0; i < nwords; i++) {
    uint64_t lo = mem_read(pc + (uint32_t)(8 * i), 4);
    uint64_t hi = mem_read(pc + (uint32_t)(8 * i + 4), 4);
    b[i] = lo | (hi << 32);
  }
  uint32_t nextpc = (pc + vsa_pc_inc) & 0xFFFFFFFFu;
  int taken = 0;
  int pend_cw = -1;
  uint32_t st_addr[8];
  uint8_t st_val[8];
  int nstore = 0;
  uint32_t dst_addr[8], dst_val[8];
  int dst_size[8], ndstore = 0;
  int trap_cause = 0, trap_info = 0;
  int trap_is_rv = 0;
  uint32_t trap_rv_code = 0, trap_rv_tval = 0;
  uint32_t trap_winpair_tgt = 0;
  int extra_stall = 0;
  int bundle_mem = 0;
  int pump_info = 0;

  BIns bops[4];
  int nbops = 0, ctrlB = 0, memB = 0, mulB = 0;
  PIns pops[2];
  int npops = 0;
  XIns xops[2];
  int nxops = 0, ctrlX = 0;
  unsigned long long st_guarded = 0, st_guarded_nop = 0;
  unsigned long long st_bcc = 0, st_jal = 0, st_jalr = 0, st_taken = 0;
  unsigned long long st_pcmp = 0, st_psel = 0, st_pop = 0;
  unsigned long long st_win = 0, st_loads = 0, st_stores = 0, st_mova = 0;

  // L 字段必须为 0（256: 16-bit@240；128: 8-bit@120）
  if (bits64(b, vsa_l_off, vsa_l_bits) != 0) {
    trap_cause = 3;
    trap_info = 0x100;
    goto do_trap;
  }

  // v0.15: structural (guard-independent) non-empty slot bookkeeping, used
  // only by the "must be alone" rules (B 0x73 and X WIN/BAP/EAP).
  int raw_slots = 0, raw_b073 = 0;
  for (int k = 0; k < vsa_nb; k++) {
    uint32_t w = (uint32_t)bits64(b, 36 * k, 32);
    if ((w & 0x7Fu) != 0) {
      raw_slots++;
      if ((w & 0x7Fu) == 0x73u) raw_b073 = 1;
    }
  }
  for (int k = 0; k < vsa_np; k++)
    if ((bits64(b, vsa_p_off + 28 * k, 28) >> 24) & 0xF) raw_slots++;
  for (int k = 0; k < vsa_nx; k++)
    if ((bits64(b, vsa_x_off + 20 * k, 20) >> 16) & 0xF) raw_slots++;

  // ---- 解码 B 车道
  for (int k = 0; k < vsa_nb; k++) {
    uint64_t lane = bits64(b, 36 * k, 36);
    uint32_t guard = (uint32_t)((lane >> 32) & 0xFu);
    uint32_t word = (uint32_t)(lane & 0xFFFFFFFFu);
    if ((word & 0x7Fu) == 0) continue;
    if (k > 0) {
      unsigned _op = word & 0x7Fu;
      unsigned _f7 = (word >> 25) & 0x7Fu;
      if (_op == 5 || _op == 6 || _op == 7 || _op == 0x0B || _op == 0x2B || _op == 0x3B ||
          _op == 0x73 || (_op == 1 && _f7 == 1)) {
        trap_cause = 3;
        trap_info = 0xC0 + k;  // B1..B3 only ALU/load-store/guard
        goto do_trap;
      }
    }
    if (guard) {
      int pidx = (int)(guard & 7u);
      int inv = (int)((guard >> 3) & 1u);
      int val = pred_read(&old, pidx);
      if (inv) val ^= 1;
      if (!val) {
        st_guarded_nop++;
        continue;
      }
      st_guarded++;
    }
    BIns d;
    if (decode_base(word, &d) != 0) {
      trap_cause = 3;
      trap_info = k;
      goto do_trap;
    }
    if ((d.op >= 5 && d.op <= 7) || d.op == 0x0B || d.op == 0x2B || d.op == 0x3B) ctrlB++;
    if (d.op == 3 || d.op == 4) memB++;
    if (d.op == 1 && d.f7 == 1) mulB++;
    d.lane = k;
    bops[nbops++] = d;
  }
  if (ctrlB > 1 || memB > 2 || mulB > 1) {
    trap_cause = 3;
    trap_info = 0xB0 + ctrlB * 4 + memB;
    goto do_trap;
  }

  // ---- 解码 P 车道
  for (int k = 0; k < vsa_np; k++) {
    uint64_t lane = bits64(b, vsa_p_off + 28 * k, 28);
    uint32_t tag = (uint32_t)((lane >> 24) & 0xFu);
    if (tag == 0) continue;
    PIns d;
    if (decode_p((uint32_t)lane, &d) != 0) {
      trap_cause = 3;
      trap_info = 0x10 + k;
      goto do_trap;
    }
    pops[npops++] = d;
  }

  // ---- 解码 X 车道
  for (int k = 0; k < vsa_nx; k++) {
    uint64_t lane = bits64(b, vsa_x_off + 20 * k, 20);
    uint32_t tag = (uint32_t)((lane >> 16) & 0xFu);
    if (tag == 0) continue;
    XIns d;
    if (decode_x((uint32_t)lane, &d) != 0) {
      trap_cause = 3;
      trap_info = 0x20 + k;
      goto do_trap;
    }
    if (d.tag == 1 || d.tag == 2 || d.tag == 3 || d.tag == 4 ||
        d.tag == 5 || d.tag == 6 || d.tag == 10 || d.tag == 11 || d.tag == 12 ||
        d.tag == 13)
      ctrlX++;
    d.lane = k;
    xops[nxops++] = d;
  }
  if (ctrlX > 1) {
    trap_cause = 3;
    trap_info = 0x30;
    goto do_trap;
  }
  if (ctrlB > 0) {
    for (int i = 0; i < nxops; i++) {
      if (xops[i].tag == 3 || xops[i].tag == 4) {  // SYS/ERET 与 B 控制转移不能同包
        trap_cause = 3;
        trap_info = 0x31;
        goto do_trap;
      }
    }
  }
  // v0.12/v0.15: B 车道 SYSTEM (opcode 0x73) must be the only non-empty slot,
  // regardless of guard (structural check; guard-false companions count).
  if (raw_b073 && raw_slots > 1) {
    trap_cause = 3;
    trap_info = 0x73;
    goto do_trap;
  }
  // v0.15: X WIN/BAP/EAP must be alone in the bundle (structural).
  // Optional win-pair mode (128 only) admits exactly:
  //   B0 jal r15,target (unguarded) + X0 win 1   (other slots empty)
  //   B0 jalr r0,r31,0 (unguarded) + X0 win -1  (other slots empty)
  // Everything else remains ILLEGAL EINFO 0x41; the whole bundle is cancelled.
  int paired_ret = 0, paired_call = 0;
  if (raw_slots > 1) {
    for (int i = 0; i < nxops; i++) {
      if (xops[i].tag == 1) {
        int ok = 0;
        if (vsa_win_pair && vsa_width == 128 && raw_slots == 2 &&
            nbops == 1 && npops == 0 && nxops == 1 &&
            xops[0].tag == 1 && bops[0].lane == 0) {
          uint32_t guard = (uint32_t)(bits64(b, 32, 4) & 0xFu);
          uint32_t guard_b1 = (uint32_t)(bits64(b, 68, 4) & 0xFu);
          BIns *bd = &bops[0];
          if (guard == 0 && guard_b1 == 0) {
            if (bd->op == 0x06 && bd->rd == 15 && xops[0].imm == 1) {
              ok = 1;
              paired_call = 1;
            } else if (bd->op == 0x07 && bd->rd == 0 && bd->rs1 == 31 &&
                       bd->imm == 0 && xops[0].imm == -1) {
              ok = 1;
              paired_ret = 1;
            }
          }
        }
        if (!ok) { trap_cause = 3; trap_info = 0x41; goto do_trap; }
        continue;
      }
      if (xops[i].tag == 11) { trap_cause = 3; trap_info = 0x4B; goto do_trap; }
      if (xops[i].tag == 12) { trap_cause = 3; trap_info = 0x4C; goto do_trap; }
    }
  }

  VsaPlan plan;
  memset(&plan, 0, sizeof(plan));
  plan.mova = -1;
  plan.issue = old.cycle;
  if (vsa_tcfg.enabled) {
    timing_analyze(&plan, bops, nbops, pops, npops, xops, nxops, pc, &old, b,
                   vsa_bsz, vsa_pc_mask, paired_ret);
    old.cycle = plan.issue;
    vsa_timing_now = plan.issue;
  }

  // ---- 执行 B 车道
  for (int i = 0; i < nbops; i++) {
    BIns *d = &bops[i];
    int rd = d->rd, f3 = d->f3, f7 = d->f7;
    if (d->op == 0x03) st_loads++;
    else if (d->op == 0x04) st_stores++;
    else if (d->op == 0x05) st_bcc++;
    else if (d->op == 0x06) st_jal++;
    else if (d->op == 0x07) st_jalr++;
    uint32_t a = gpr_read(&old, d->rs1);
    uint32_t bv = gpr_read(&old, d->rs2);
    if (d->op == 0x01) {  // ALU-R
      if (f7 == 0x01) {  // M 组
        uint32_t r;
        int32_t sa = (int32_t)a, sb = (int32_t)bv;
        switch (f3) {
          case 0: r = a * bv; break;
          case 1: r = (uint32_t)((uint64_t)((int64_t)sa * (int64_t)sb) >> 32); break;
          case 2: r = (uint32_t)((uint64_t)((int64_t)sa * (int64_t)(uint64_t)bv) >> 32); break;
          case 3: r = (uint32_t)(((uint64_t)a * (uint64_t)bv) >> 32); break;
          case 4: r = div_s(a, bv); break;
          case 5: r = div_u(a, bv); break;
          case 6: r = rem_s(a, bv); break;
          default: r = rem_u(a, bv); break;
        }
        gpr_write(&next, rd, r);
      } else {
        uint32_t r;
        uint32_t sh = bv & 31u;
        switch (f3) {
          case 0: r = (f7 == 0x20) ? a - bv : a + bv; break;
          case 1: r = a << sh; break;
          case 2: r = ((int32_t)a < (int32_t)bv) ? 1u : 0u; break;
          case 3: r = (a < bv) ? 1u : 0u; break;
          case 4: r = a ^ bv; break;
          case 5: r = (f7 == 0x20) ? (uint32_t)((int32_t)a >> sh) : (a >> sh); break;
          case 6: r = a | bv; break;
          default: r = a & bv; break;
        }
        gpr_write(&next, rd, r);
      }
    } else if (d->op == 0x02) {  // ALU-I
      int32_t imm = d->imm;
      uint32_t sh = (uint32_t)imm & 31u;
      uint32_t r;
      switch (f3) {
        case 0: r = a + (uint32_t)imm; break;
        case 1: r = a << sh; break;
        case 2: r = ((int32_t)a < imm) ? 1u : 0u; break;
        case 3: r = (a < (uint32_t)imm) ? 1u : 0u; break;
        case 4: r = a ^ (uint32_t)imm; break;
        case 5: r = (f7 == 0x20) ? (uint32_t)((int32_t)a >> sh) : (a >> sh); break;
        case 6: r = a | (uint32_t)imm; break;
        default: r = a & (uint32_t)imm; break;
      }
      gpr_write(&next, rd, r);
    } else if (d->op == 0x03) {  // LOAD
      bundle_mem = 1;
      uint32_t addr = a + (uint32_t)d->imm;
      uint32_t v;
      if (f3 == 0) v = (uint32_t)(int32_t)(int8_t)mem_read(addr, 1);
      else if (f3 == 4) v = mem_read(addr, 1);
      else if (f3 == 1) v = (uint32_t)(int32_t)(int16_t)mem_read(addr, 2);
      else if (f3 == 5) v = mem_read(addr, 2);
      else v = mem_read(addr, 4);
      gpr_write(&next, rd, v);
    } else if (d->op == 0x04) {  // STORE
      bundle_mem = 1;
      uint32_t addr = a + (uint32_t)d->imm;
      int size = (f3 == 0) ? 1 : (f3 == 1) ? 2 : 4;
      if (mem_is_mmio(addr, size)) {
        dst_addr[ndstore] = addr;
        dst_size[ndstore] = size;
        dst_val[ndstore] = bv;
        ndstore++;
      } else {
        for (int j = 0; j < size; j++) {
          st_addr[nstore] = addr + (uint32_t)j;
          st_val[nstore] = (uint8_t)(bv >> (8 * j));
          nstore++;
        }
      }
    } else if (d->op == 0x05) {  // BRANCH
      int c = 0;
      switch (f3) {
        case 0: c = (a == bv); break;
        case 1: c = (a != bv); break;
        case 4: c = ((int32_t)a < (int32_t)bv); break;
        case 5: c = ((int32_t)a >= (int32_t)bv); break;
        case 6: c = (a < bv); break;
        case 7: c = (a >= bv); break;
      }
      if (c) {
        nextpc = ((pc + (uint32_t)d->imm) & 0xFFFFFFFFu) & vsa_pc_mask;
        taken = 1;
        st_taken++;
      }
    } else if (d->op == 0x06) {  // JAL
      gpr_write(&next, rd, pc + vsa_pc_inc);
      nextpc = ((pc + (uint32_t)d->imm) & 0xFFFFFFFFu) & vsa_pc_mask;
      taken = 1;
    } else if (d->op == 0x07) {  // JALR
      gpr_write(&next, rd, pc + vsa_pc_inc);
      nextpc = ((a + (uint32_t)d->imm) & 0xFFFFFFFFu) & vsa_pc_mask;
      taken = 1;
    } else if (d->op == 0x0B || d->op == 0x2B) {  // CALL / CALLR (atomic link + window switch)
      uint32_t target = (d->op == 0x0B) ? (pc + (uint32_t)d->imm)
                                        : (gpr_read(&old, d->rs1) + (uint32_t)d->imm);
      target &= vsa_pc_mask;
      if (old.sreg[7] != 0) {
        trap_cause = 6; trap_info = 1; trap_winpair_tgt = target; goto do_trap;
      }
      if ((int)old.cw >= vsa_nwindows - 2) {
        trap_cause = 1; trap_info = (uint32_t)d->lane; trap_winpair_tgt = target; goto do_trap;
      }
      next.shared[old.cw + 1][7] = pc + vsa_pc_inc;
      pend_cw = (int)old.cw + 1;
      nextpc = target; taken = 1; st_jal++;
    } else if (d->op == 0x3B) {  // RETW: atomic return + window switch
      uint32_t target = gpr_read(&old, 31) & vsa_pc_mask;
      if (old.sreg[7] != 0) {
        trap_cause = 6; trap_info = (uint32_t)-1; trap_winpair_tgt = target; goto do_trap;
      }
      if (old.cw == 0) {
        trap_cause = 2; trap_info = (uint32_t)d->lane; trap_winpair_tgt = target; goto do_trap;
      }
      pend_cw = (int)old.cw - 1;
      nextpc = target; taken = 1; st_jalr++;
    } else if (d->op == 0x08) {  // LUI
      gpr_write(&next, rd, (uint32_t)d->imm);
    } else if (d->op == 0x09) {  // AUIPC
      gpr_write(&next, rd, pc + (uint32_t)d->imm);
    } else if (d->op == 0x73) {  // v0.12 SYSTEM: Zicsr / ecall / ebreak / mret
      if (f3 == 0) {
        if (d->word == 0x00000073u) {  // ecall
          trap_cause = 3;
          trap_is_rv = 1; trap_rv_code = 11; trap_rv_tval = 0;
          goto do_trap;
        } else if (d->word == 0x00100073u) {  // ebreak
          trap_cause = 3;
          trap_is_rv = 1; trap_rv_code = 3; trap_rv_tval = pc;
          goto do_trap;
        } else if (d->word == 0x30200073u) {  // mret
          uint32_t ms = old.csr[CSR_MSTATUS];
          uint32_t mpie = (ms >> 7) & 1u;
          next.csr[CSR_MSTATUS] =
              (ms & ~0x1888u) | (mpie << 3) | 0x80u | 0x1800u;
          nextpc = old.csr[CSR_MEPC] & vsa_pc_mask;
        } else {
          trap_cause = 3;
          trap_is_rv = 1; trap_rv_code = 2; trap_rv_tval = d->word;
          goto do_trap;
        }
      } else {
        uint32_t csr_addr = d->csr;
        if (!csr_impl_addr(csr_addr)) {
          trap_cause = 3;
          trap_is_rv = 1; trap_rv_code = 2; trap_rv_tval = d->word;
          goto do_trap;
        }
        int s1 = d->rs1;
        uint32_t src = (f3 >= 5) ? (uint32_t)s1 : a;
        int opk = f3 & 3;
        int do_write = (opk == 1) || (s1 != 0);
        uint32_t oldv = csr_read_val(&old, csr_addr);
        if (do_write) {
          if (csr_is_readonly(csr_addr)) {
            trap_cause = 3;
            trap_is_rv = 1; trap_rv_code = 2; trap_rv_tval = d->word;
            goto do_trap;
          }
          uint32_t wv = (opk == 1) ? src
                     : (opk == 2) ? (oldv | src)
                                  : (oldv & ~src);
          csr_write_val(&next, csr_addr, wv);
        }
        if (rd) gpr_write(&next, rd, oldv);
      }
    }
  }

  // ---- 执行 P 车道
  for (int i = 0; i < npops; i++) {
    PIns *d = &pops[i];
    if (d->tag == 1 || d->tag == 2) {  // pcmp
      st_pcmp++;
      uint32_t a = gpr_read(&old, d->rs1);
      uint32_t bv = (d->tag == 2) ? (uint32_t)d->imm : gpr_read(&old, d->rs2);
      int cond = d->cond, c;
      if (cond == 0) c = (a == bv);
      else if (cond == 1) c = (a != bv);
      else if (cond == 4) c = ((int32_t)a < (int32_t)bv);
      else if (cond == 5) c = ((int32_t)a >= (int32_t)bv);
      else if (cond == 6) c = (a < bv);
      else c = (a >= bv);
      pred_write(&next, d->pd, c);
    } else if (d->tag == 3) {  // pop
      st_pop++;
      int x1 = pred_read(&old, d->ps1);
      int x2 = pred_read(&old, d->ps2);
      int r = 0;
      switch (d->popop) {
        case 0: r = x1 & x2; break;
        case 1: r = x1 | x2; break;
        case 2: r = x1 ^ x2; break;
        case 3: r = 1 - x1; break;
        case 4: r = x1; break;
        case 5: r = x1 & (1 - x2); break;
        case 6: r = x1 | (1 - x2); break;
      }
      pred_write(&next, d->pd, r);
    } else if (d->tag == 4) {  // psel
      st_psel++;
      int p = pred_read(&old, d->pd);
      if (d->inv) p ^= 1;
      gpr_write(&next, d->rd, p ? gpr_read(&old, d->rs1) : gpr_read(&old, d->rs2));
    }
  }

  // ---- 执行 X 车道
  for (int i = 0; i < nxops; i++) {
    XIns *d = &xops[i];
    if (d->tag == 1) st_win++;
    else if (d->tag == 7) st_mova++;
    if (d->tag == 1) {  // WIN
      int delta = d->imm;
      if (delta == 0) {
        // WIN 0 无效果
      } else if (old.sreg[7] != 0) {
        // 虚拟模式：WIN±1 不移动 cw，触发 VWIN（cause 6，EINFO=delta）
        trap_cause = 6;
        trap_info = (uint32_t)delta;
        trap_winpair_tgt = (paired_call || paired_ret) ? nextpc : 0;
        goto do_trap;
      } else {
        int ncw = (int)old.cw + delta;
        if (delta > 0 && ncw > vsa_nwindows - 2) {
          trap_cause = 1;
          trap_info = (uint32_t)d->lane;
          trap_winpair_tgt = paired_call ? nextpc : 0;
          goto do_trap;
        }
        if (delta < 0 && ncw < 0) {
          trap_cause = 2;
          trap_info = (uint32_t)d->lane;
          trap_winpair_tgt = paired_ret ? nextpc : 0;
          goto do_trap;
        }
        if (ncw >= 0 && ncw <= vsa_nwindows - 2) pend_cw = ncw;
      }
    } else if (d->tag == 2) {
      // WAIT：参考模型里访存/APB 都已完成，视为 no-op
    } else if (d->tag == 3) {  // SYS
      if (old.sreg[1] != 0) {
        trap_cause = 0x100 | d->code;
        trap_info = d->code;
        goto do_trap;
      }
      vsa_halted = 1;
      vsa_exit_code = d->code;
      vsa_error = (d->code != 0);
      if (vsa_tcfg.enabled) cpu.cycle = vsa_timing_now;
      return 1;
    } else if (d->tag == 4) {  // ERET
      nextpc = old.sreg[2] & vsa_pc_mask;
      pend_cw = (int)(old.sreg[6] % (uint32_t)vsa_nwindows);
    } else if (d->tag == 5) {  // SRRD
      gpr_write(&next, d->rd, sreg_read(&old, d->sreg));
    } else if (d->tag == 6) {  // SRWR
      uint32_t val = gpr_read(&old, d->rs1);
      if (d->sreg == 0) {
        pend_cw = (int)(val % (uint32_t)vsa_nwindows);
      } else if (d->sreg == 5) {
        // CYCLE: read-only alias, write ignored
      } else if (d->sreg >= 192 && d->sreg < 224) {
        // AAU_STATUS read-only
      } else if ((d->sreg >= 1 && d->sreg <= 14) ||
                 ((d->sreg >= 64 && d->sreg < 192) &&
                  ((d->sreg - 64) / 4 < vsa_apb_areas))) {
        if (d->sreg == 7) {
          uint32_t oldd = old.sreg[7];
          if (val > oldd) {
            vsa_win_pushes++;
            if ((unsigned long long)val > vsa_win_max_depth)
              vsa_win_max_depth = val;
          } else if (val < oldd) {
            vsa_win_pops++;
          }
        }
        next.sreg[d->sreg] = val;
      }
      // else: v0.15 reserved SREG (15, 16..63, 224..255), write ignored
    } else if (d->tag == 7) {  // MOVA
      int area = d->area;
      ApbStream *s = &next.stream[area];
      if (s->nfifo == 0) {
        extra_stall += vsa_mem_stall;   // FIFO 空：等待数据
        apb_refill(&next, area);
        if (aau_pump(&next, &pump_info)) {
          trap_cause = 5; trap_info = pump_info; goto do_trap;
        }
      }
      if (s->nfifo == 0) {
        trap_cause = 4;
        trap_info = area;
        vsa_stats.pf_under++;
        goto do_trap;
      }
      uint32_t v = s->fifo[0];
      for (int j = 1; j < s->nfifo; j++) s->fifo[j - 1] = s->fifo[j];
      s->nfifo--;
      vsa_stats.pf_consumed++;
      if (vsa_tcfg.enabled) vsa_tm.pf_consumed[area]++;
      uint32_t w = s->ctrl & 3u;
      if (d->sx && w < 2) v = (uint32_t)vsa_sext(v, (int)(8u << w));
      gpr_write(&next, d->rd, v);
      apb_refill(&next, area);
      if (aau_pump(&next, &pump_info)) {
        trap_cause = 5; trap_info = pump_info; goto do_trap;
      }
    } else if (d->tag == 8) {  // PFSTRM
      int area = d->area;
      if (area >= vsa_apb_areas) { trap_cause = 4; trap_info = area; goto do_trap; }
      vsa_stats.pf_areas |= 1u << area;
      if (old.stream[area].active) {
        trap_cause = 5;
        trap_info = area;
        goto do_trap;
      }
      uint32_t base = old.sreg[64 + 4 * area + 0];
      uint32_t stride = old.sreg[64 + 4 * area + 1];
      uint32_t count = old.sreg[64 + 4 * area + 2];
      uint32_t ctrl = old.sreg[64 + 4 * area + 3];
      if ((ctrl & 3u) == 3u) {
        trap_cause = 5;
        trap_info = area;
        goto do_trap;
      }
      ApbStream *s = &next.stream[area];
      memset(s, 0, sizeof(*s));
      s->active = 1;
      s->done = 0;
      s->err = 0;
      s->base = base;
      s->stride = stride;
      s->count = count;
      s->ctrl = ctrl;
      s->nxt = 0;
      if (vsa_tcfg.enabled) vsa_timing_reset_stream(area);
      apb_refill(&next, area);
    } else if (d->tag == 9) {  // PFEND
      next.stream[d->area].active = 0;
      next.stream[d->area].done = 1;
    } else if (d->tag == 11) {  // BAP
      if (next.aau_on) {
        trap_cause = 5; trap_info = 0; goto do_trap;
      }
      uint32_t start = gpr_read(&old, d->rs1);
      if (start & 7u) {
        trap_cause = 5; trap_info = 0; goto do_trap;
      }
      next.aau_on = 1;
      next.aau_done = 0;
      next.aau_err = 0;
      next.aau_start = start;
      next.aau_pc = start;
      memset(next.aau_reg, 0, sizeof(next.aau_reg));
      next.aau_pf_active = 0;
      next.aau_pf_rem = 0;
      if (aau_pump(&next, &pump_info)) {
        trap_cause = 5; trap_info = pump_info; goto do_trap;
      }
    } else if (d->tag == 12) {  // EAP
      next.aau_on = 0;
      next.aau_done = 1;
      next.aau_pf_active = 0;
    } else if (d->tag == 13) {  // SETROT: combined rotation config
      next.sreg[8] = (uint32_t)d->nbase;
      next.sreg[9] = (uint32_t)d->nsize;
      next.sreg[10] = (uint32_t)d->ncur;
      next.sreg[11] = (uint32_t)d->pbase;
      next.sreg[12] = (uint32_t)d->psize;
      next.sreg[13] = (uint32_t)d->pcur;
    } else if (d->tag == 10) {  // ROT
      int flags = d->flags;
      int adv_num, adv_pred;
      if (taken) {
        adv_num = (flags >> 1) & 1;
        adv_pred = (flags >> 3) & 1;
      } else {
        adv_num = flags & 1;
        adv_pred = (flags >> 2) & 1;
      }
      if (adv_num && rot_num_valid(&old)) {
        uint32_t sz = old.sreg[9];
        next.sreg[10] = (old.sreg[10] + 1u) % sz;
      }
      if (adv_pred && rot_pred_valid(&old)) {
        uint32_t sz = old.sreg[12];
        next.sreg[13] = (old.sreg[13] + 1u) % sz;
      }
    }
  }

  // ---- 提交
  if (pend_cw >= 0) next.cw = (uint8_t)pend_cw;
  next.pc = nextpc;
  if (vsa_tcfg.enabled) {
    next.cycle = timing_commit(&plan, nextpc, taken, &old, &next);
  } else {
    next.cycle = old.cycle + 1 + (uint64_t)extra_stall +
                 (bundle_mem ? (uint64_t)vsa_mem_stall : 0ULL);
    vsa_last_commit = 1;
    vsa_last_issue = old.cycle;
  }
  next.instret += (uint64_t)(nbops + npops + nxops);
  vsa_stats.bundles += 1;
  vsa_stats.lanes += (unsigned long long)(nbops + npops + nxops);
  vsa_stats.bcc += st_bcc;
  vsa_stats.jal += st_jal;
  vsa_stats.jalr += st_jalr;
  vsa_stats.taken += st_taken;
  vsa_stats.guarded += st_guarded;
  vsa_stats.guarded_nop += st_guarded_nop;
  vsa_stats.pcmp += st_pcmp;
  vsa_stats.psel += st_psel;
  vsa_stats.pop += st_pop;
  vsa_stats.win += st_win;
  vsa_stats.loads += st_loads;
  vsa_stats.stores += st_stores;
  vsa_stats.mova += st_mova;
  for (int i = 0; i < nstore; i++) mem_write(st_addr[i], st_val[i]);
  for (int i = 0; i < ndstore; i++)
    dev_write(&next, dst_addr[i], dst_size[i], dst_val[i]);
  uart_input_commit_bundle();  // v0.14: pop RBR bytes read by this bundle
  cpu = next;
  return 0;

do_trap:
  if (trap_is_rv) {
    if (old.csr[CSR_MTVEC] != 0) {
      CPU_State t = old;
      take_rv_trap(&t, pc, trap_rv_code, trap_rv_tval);
      cpu = t;
      return 0;
    }
    vsa_halted = 1;
    vsa_error = 1;
    vsa_exit_code = (int)trap_rv_code;
    vsa_trap_cause = (int)trap_rv_code;
    vsa_trap_info = (int)trap_rv_tval;
    return 1;
  }
  if (old.sreg[1] != 0) {
    CPU_State t = old;
    t.sreg[2] = pc;
    t.sreg[3] = (uint32_t)trap_cause;
    t.sreg[4] = (uint32_t)trap_info;
    t.sreg[6] = old.cw;
    t.cw = (uint8_t)(vsa_nwindows - 1);
    t.winpair_tgt = trap_winpair_tgt;
    t.pc = old.sreg[1] & vsa_pc_mask;
    cpu = t;
    return 0;
  }
  if (old.csr[CSR_MTVEC] != 0) {
    uint32_t code = 2, tval = 0;
    if (trap_cause >= 0x100) {
      int c = trap_cause & 0xFFF;
      code = (c == 1) ? 11u : (c == 0 ? 3u : 11u);
      tval = (uint32_t)trap_info;
    }
    CPU_State t = old;
    t.winpair_tgt = trap_winpair_tgt;
    take_rv_trap(&t, pc, code, tval);
    cpu = t;
    return 0;
  }
  vsa_halted = 1;
  vsa_error = 1;
  vsa_exit_code = trap_cause;
  vsa_trap_cause = trap_cause;
  vsa_trap_info = trap_info;
  return 1;
}
