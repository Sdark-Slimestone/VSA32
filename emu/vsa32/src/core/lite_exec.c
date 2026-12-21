// Lightweight VSA32 interpreter (experiment, --lite).
// Keeps the full ISA semantics: normal B/P bundles execute on the live CPU
// state using deferred register/predicate/memory writes, with no full
// CPU_State copy per bundle.  Bundles containing any X-lane instruction
// (WIN/WAIT/SYS/ERET/SRRD/SRWR/MOVA/PF/ROT/BAP/EAP), SYSTEM/CSR ops, invalid
// encodings, traps or timer interrupts fall back to the reference interpreter
// in exec.c, so every ISA mechanism remains functionally available.
#include "cpu.h"
#include "lite_decoder.h"
#include <string.h>
#include <stdio.h>

/* WIN/WAIT fast path: only 128-bit width with a single X lane is handled;
 * virtual-mode WIN, non-paired/illegal WIN combos and all other X ops fall
 * back to the reference interpreter. */

typedef struct { int idx; uint32_t val; } LiteRegWr;
typedef struct { int p; int val; } LitePredWr;
typedef struct { uint32_t addr, val; uint8_t size, kind; } LiteMemWr;

static inline uint32_t lite_read(uint32_t addr, int size) {
  if (addr >= MEM_BASE &&
      (uint64_t)addr + (uint64_t)size <= (uint64_t)MEM_BASE + MEM_SIZE) {
    uint32_t v = 0;
    memcpy(&v, &mem[addr - MEM_BASE], (size_t)size);
    return v;
  }
  return mem_read(addr, size);
}

static inline int lite_store_kind(uint32_t addr, int size) {
  if (addr >= MEM_BASE &&
      (uint64_t)addr + (uint64_t)size <= (uint64_t)MEM_BASE + MEM_SIZE)
    return 0; /* RAM */
  if (mem_is_mmio(addr, size)) return 1;
  return 2; /* outside RAM, non-MMIO: old mem_write no-ops */
}

int lite_exec_once(void) {
  if (vsa_halted) return 1;
  if (vsa_tcfg.enabled || timer_pending(&cpu)) return isa_exec_once();
  vsa_last_commit = 0;

  const int bsz = vsa_bsz;
  const uint32_t pc = cpu.pc;
  uint64_t b[4] = {0, 0, 0, 0};
  if (!(pc >= MEM_BASE &&
        (uint64_t)pc + (uint64_t)bsz <= (uint64_t)MEM_BASE + MEM_SIZE))
    return isa_exec_once();
  memcpy(b, &mem[pc - MEM_BASE], (size_t)bsz);

  /* L field must be zero (validation/trap is handled by the reference). */
  if (bits64(b, vsa_l_off, vsa_l_bits) != 0) return isa_exec_once();

  int x_tag = 0, x_present = 0;
  int has_win = 0, win_delta = 0;
  if (vsa_width == 128) {
    uint64_t xl = bits64(b, vsa_x_off, 20);
    x_tag = (int)((xl >> 16) & 0xFu);
    if (x_tag != 0) {
      uint32_t xf = (uint32_t)(xl & 0xFFFFu);
      if (x_tag == 1) { /* WIN */
        if (xf & 0xFu) return isa_exec_once();
        has_win = 1;
        win_delta = vsa_sext(xf >> 4, 12);
        x_present = 1;
      } else if (x_tag == 2) { /* WAIT (no-op in functional model) */
        if (xf >> 4) return isa_exec_once();
        x_present = 1;
      } else {
        return isa_exec_once();
      }
    }
  } else {
    for (int k = 0; k < vsa_nx; k++) {
      uint32_t tag = (uint32_t)((bits64(b, vsa_x_off + 20 * k, 20) >> 16) & 0xFu);
      if (tag != 0) return isa_exec_once();
    }
  }

  BIns bops[4];
  PIns pops[2];
  int nbops = 0, npops = 0, ctrlB = 0, memB = 0, mulB = 0;
  int raw_slots = x_present ? 1 : 0;

  for (int k = 0; k < vsa_nb; k++) {
    uint64_t lane = bits64(b, 36 * k, 36);
    uint32_t guard = (uint32_t)((lane >> 32) & 0xFu);
    uint32_t word = (uint32_t)(lane & 0xFFFFFFFFu);
    if ((word & 0x7Fu) == 0) continue;
    if (x_present) raw_slots++;
    /* Structural SYSTEM (0x73) slots (even guarded off) -> reference. */
    if ((word & 0x7Fu) == 0x73u) return isa_exec_once();
    if (guard) {
      int pidx = (int)(guard & 7u);
      int inv = (int)((guard >> 3) & 1u);
      int val = pred_read(&cpu, pidx);
      if (inv) val ^= 1;
      if (!val) continue;
    }
    BIns d;
    if (decode_base(word, &d) != 0) return isa_exec_once();
    if (d.op >= 5 && d.op <= 7) ctrlB++;
    if (d.op == 3 || d.op == 4) memB++;
    if (d.op == 1 && d.f7 == 1) mulB++;
    d.lane = k;
    bops[nbops++] = d;
  }
  for (int k = 0; k < vsa_np; k++) {
    uint64_t lane = bits64(b, vsa_p_off + 28 * k, 28);
    uint32_t tag = (uint32_t)((lane >> 24) & 0xFu);
    if (tag == 0) continue;
    if (x_present) raw_slots++;
    PIns d;
    if (decode_p((uint32_t)lane, &d) != 0) return isa_exec_once();
    pops[npops++] = d;
  }
  if (ctrlB > 1 || memB > 2 || mulB > 1) return isa_exec_once();

  int pend_cw = -1;
  if (has_win) {
    if (cpu.sreg[7] != 0) return isa_exec_once(); /* virtual mode -> reference */
    if (raw_slots > 1) {
      int ok = 0;
      if (vsa_win_pair && vsa_width == 128 && raw_slots == 2 &&
          nbops == 1 && npops == 0 && bops[0].lane == 0) {
        uint32_t guard = (uint32_t)(bits64(b, 32, 4) & 0xFu);
        uint32_t guard_b1 = (uint32_t)(bits64(b, 68, 4) & 0xFu);
        BIns *bd = &bops[0];
        if (guard == 0 && guard_b1 == 0) {
          if (bd->op == 0x06 && bd->rd == 15 && win_delta == 1) ok = 1;
          else if (bd->op == 0x07 && bd->rd == 0 && bd->rs1 == 31 &&
                   bd->imm == 0 && win_delta == -1) ok = 1;
        }
      }
      if (!ok) return isa_exec_once();
    }
    if (win_delta != 0) {
      int ncw = (int)cpu.cw + win_delta;
      if (win_delta > 0 && ncw > vsa_nwindows - 2) return isa_exec_once();
      if (win_delta < 0 && ncw < 0) return isa_exec_once();
      pend_cw = ncw;
    }
  }

  LiteRegWr rw[8]; int nrw = 0;
  LitePredWr pw[4]; int npw = 0;
  LiteMemWr st[4]; int nst = 0;
  int bundle_mem = 0;
  uint32_t nextpc = (pc + vsa_pc_inc) & 0xFFFFFFFFu;
  const uint64_t old_cycle = cpu.cycle;

  uart_input_begin_bundle();

  for (int i = 0; i < nbops; i++) {
    BIns *d = &bops[i];
    int rd = d->rd, f3 = d->f3, f7 = d->f7;
    uint32_t a = gpr_read(&cpu, d->rs1);
    uint32_t bv = gpr_read(&cpu, d->rs2);
    if (d->op == 0x01) { /* ALU-R */
      uint32_t r;
      if (f7 == 0x01) { /* M extension */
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
      } else {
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
      }
      if (rd) rw[nrw++] = (LiteRegWr){ rd, r };
    } else if (d->op == 0x02) { /* ALU-I */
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
      if (rd) rw[nrw++] = (LiteRegWr){ rd, r };
    } else if (d->op == 0x03) { /* LOAD */
      bundle_mem = 1;
      uint32_t addr = a + (uint32_t)d->imm;
      uint32_t v;
      if (f3 == 0) v = (uint32_t)(int32_t)(int8_t)lite_read(addr, 1);
      else if (f3 == 4) v = lite_read(addr, 1);
      else if (f3 == 1) v = (uint32_t)(int32_t)(int16_t)lite_read(addr, 2);
      else if (f3 == 5) v = lite_read(addr, 2);
      else v = lite_read(addr, 4);
      if (rd) rw[nrw++] = (LiteRegWr){ rd, v };
    } else if (d->op == 0x04) { /* STORE */
      bundle_mem = 1;
      uint32_t addr = a + (uint32_t)d->imm;
      int size = (f3 == 0) ? 1 : (f3 == 1) ? 2 : 4;
      st[nst++] = (LiteMemWr){ addr, bv, (uint8_t)size,
                               (uint8_t)lite_store_kind(addr, size) };
    } else if (d->op == 0x05) { /* BRANCH */
      int c = 0;
      switch (f3) {
        case 0: c = (a == bv); break;
        case 1: c = (a != bv); break;
        case 4: c = ((int32_t)a < (int32_t)bv); break;
        case 5: c = ((int32_t)a >= (int32_t)bv); break;
        case 6: c = (a < bv); break;
        case 7: c = (a >= bv); break;
      }
      if (c) nextpc = ((pc + (uint32_t)d->imm) & 0xFFFFFFFFu) & vsa_pc_mask;
    } else if (d->op == 0x06) { /* JAL */
      if (rd) rw[nrw++] = (LiteRegWr){ rd, pc + vsa_pc_inc };
      nextpc = ((pc + (uint32_t)d->imm) & 0xFFFFFFFFu) & vsa_pc_mask;
    } else if (d->op == 0x07) { /* JALR */
      if (rd) rw[nrw++] = (LiteRegWr){ rd, pc + vsa_pc_inc };
      nextpc = ((a + (uint32_t)d->imm) & 0xFFFFFFFFu) & vsa_pc_mask;
    } else if (d->op == 0x08) { /* LUI */
      if (rd) rw[nrw++] = (LiteRegWr){ rd, (uint32_t)d->imm };
    } else if (d->op == 0x09) { /* AUIPC */
      if (rd) rw[nrw++] = (LiteRegWr){ rd, pc + (uint32_t)d->imm };
    }
  }

  for (int i = 0; i < npops; i++) {
    PIns *d = &pops[i];
    if (d->tag == 1 || d->tag == 2) { /* pcmp */
      uint32_t a = gpr_read(&cpu, d->rs1);
      uint32_t bv = (d->tag == 2) ? (uint32_t)d->imm : gpr_read(&cpu, d->rs2);
      int cond = d->cond, c;
      if (cond == 0) c = (a == bv);
      else if (cond == 1) c = (a != bv);
      else if (cond == 4) c = ((int32_t)a < (int32_t)bv);
      else if (cond == 5) c = ((int32_t)a >= (int32_t)bv);
      else if (cond == 6) c = (a < bv);
      else c = (a >= bv);
      if (d->pd) pw[npw++] = (LitePredWr){ d->pd, c };
    } else if (d->tag == 3) { /* pop */
      int x1 = pred_read(&cpu, d->ps1);
      int x2 = pred_read(&cpu, d->ps2);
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
      if (d->pd) pw[npw++] = (LitePredWr){ d->pd, r };
    } else if (d->tag == 4) { /* psel */
      int p = pred_read(&cpu, d->pd);
      if (d->inv) p ^= 1;
      uint32_t v = p ? gpr_read(&cpu, d->rs1) : gpr_read(&cpu, d->rs2);
      if (d->rd) rw[nrw++] = (LiteRegWr){ d->rd, v };
    }
  }

  for (int i = 0; i < nrw; i++) gpr_write(&cpu, rw[i].idx, rw[i].val);
  for (int i = 0; i < npw; i++) pred_write(&cpu, pw[i].p, pw[i].val);
  for (int i = 0; i < nst; i++) {
    LiteMemWr *s = &st[i];
    if (s->kind == 0) {
      uint8_t *p = &mem[s->addr - MEM_BASE];
      for (int j = 0; j < s->size; j++) p[j] = (uint8_t)(s->val >> (8 * j));
    } else if (s->kind == 1) {
      dev_write(&cpu, s->addr, s->size, s->val);
    } else {
      for (int j = 0; j < s->size; j++)
        mem_write(s->addr + (uint32_t)j, (uint8_t)(s->val >> (8 * j)));
    }
  }
  uart_input_commit_bundle();

  if (pend_cw >= 0) cpu.cw = (uint8_t)pend_cw;
  cpu.pc = nextpc;
  cpu.cycle = old_cycle + 1 + (bundle_mem ? (uint64_t)vsa_mem_stall : 0ULL);
  cpu.instret += (uint64_t)(nbops + npops + (x_present ? 1 : 0));
  vsa_last_commit = 1;
  vsa_last_issue = old_cycle;
  return 0;
}
