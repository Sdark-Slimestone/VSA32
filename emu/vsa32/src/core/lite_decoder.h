#ifndef VSA_LITE_DECODER_H
#define VSA_LITE_DECODER_H
#include <stdint.h>
#include <string.h>
#include "cpu.h"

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
    case 0x0B: {
      uint32_t j = (((w >> 31) & 1u) << 20) | (((w >> 12) & 0xFFu) << 12) |
                   (((w >> 20) & 1u) << 11) | (((w >> 21) & 0x3FFu) << 1);
      d->imm = vsa_sext(j, 21);
      return 0;
    }
    case 0x2B:
      if (f3 == 1 && rd == 0) { d->imm = vsa_sext((w >> 20) & 0xFFF, 12); return 0; }
      return -1;
    case 0x3B:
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


#endif
