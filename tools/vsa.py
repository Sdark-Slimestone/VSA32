#!/usr/bin/env python3
"""
vsa.py -- VSA32 v0.11 assembler + reference simulator.

Usage:
  python3 vsa.py asm prog.vsa -o prog.bin [--list] [--base 0x80000000]
  python3 vsa.py asm flat.s --pack -o prog.bin [--list]   # 手写平铺汇编兼容模式
  python3 vsa.py run prog.bin [--trace N] [--max 200000] [--mem-stall N]
                             [--stats] [--input FILE]
  python3 vsa.py asm --width 128 ... / run --width 128 ...   # VSA32-128 (16B)
  VSA32_WIDTH=128 python3 vsa.py ...                        # same via env

v1.0-128: fixed 128-bit (16B) narrow package variant, 2B + 1P + 1X + 8-bit L:
       B0[35:0] B1[71:36] P0[99:72] X0[119:100] L[127:120] (L must be 0).
       Instruction encodings/semantics are reused from the 256-bit ISA v0.15;
       PC += 16, branch/jump/ERET/MTVEC targets are 16B aligned.  The 256-bit
       version stays the default and is unchanged.

v0.10: APB 32 areas (0..31), SREG 8-bit (0..255), compact AAU config
       64+4*area+k, MOVA/PFSTRM/PFEND 5-bit area.
v0.11: programmable AAU microprogram (BAP/EAP + 8-byte fapb instructions in
       memory, see ISA spec v0.11); --mem-stall N adds N stall cycles per
       bundle with an executed B-lane load/store and per MOVA that finds its
       FIFO empty (default 0 = unchanged timing).
v0.12: RISC-V Zicsr in the B lane (opcode 0x73): csrrw/csrrs/csrrc/
       csrrwi/csrrsi/csrrci, plus ecall/ebreak/mret (B lane SYSTEM must be
       alone in its bundle).  RISC-V traps use mtvec/mepc/mcause/mtval and
       mstatus.MIE/MPIE/MPP; legacy X-lane `sys`/`eret` + TRAPVEC keep their
       v0.11 behavior.  mcycle/minstret count cycles/retired lane-ops.
v0.13: CLINT (mtime/mtimecmp at 0x02000000, timer interrupt mcause
       0x80000007) and a minimal 16550 UART model at 0x10000000; interrupts
       are sampled at bundle boundaries.
v0.14: UART16550 RX + input injection.  --input FILE (or '-' for stdin, or
       env VSA32_INPUT) loads a byte stream: reading RBR (offset 0, DLAB=0)
       returns and pops the next byte, LSR.DR (bit0) = stream non-empty;
       RBR=0/DR=0 once exhausted or when no input was given (default: old
       behavior/cycles unchanged).  RBR reads are popped at bundle commit;
       LSR.DR reflects the committed (bundle-start) stream.  No RX FIFO,
       RX interrupt or baud timing (polling only).
v0.15: RTL-pre semantics (see ISA spec v0.15): WAIT is an ordered no-op
       barrier in the reference model; structural exclusivity of B 0x73 and
       X WIN/BAP/EAP is enforced by the decoder (ILLEGAL trap 3, EINFO
       0x73/0x41/0x4B/0x4C; guard-false companions still count as slots);
       resource limits count only guard-active B lanes; invalid ROT config
       disables rotation (identity, CUR frozen); reserved SREG read 0/write
       ignore; stores outside RAM are ignored; APB prefetch reads RAM only.
       --trace-pc FILE writes one line per committed bundle
       ("pc=XXXXXXXX cycle=N", cycle = start cycle of the bundle).

Source format (one line = one bundle, lanes separated by '|'; or { ... } block):
  # comment   (also ';' starts comment)
  label:
      li o0, 5
      pcmp.r p1, o0, o1, eq
      B0: jal g0, ok ? p1 | X0: sys 1
      { B0: addi g1, g0, 1
        B1: addi g2, g0, 2 }
  lane prefix: B0..B3, P0/P1, X0/X1 (optional; auto-assigned by class).
  guard suffix (B lanes only):  instr ? p1   or   instr ? !p1
  数据段：.section/.data/.rodata/.bss 切换，数据标签，.byte/.short/.word/
  .long/.quad（支持 sym / sym+off / a-b 重定位回填），.zero/.space/.ascii/
  .asciz/.string/.p2align。
  长条件分支：B 型 ±4096 偏移超范围时自动改写为“反向短分支 + 单独无条件
  J bundle + 本地标签”，迭代到收敛（显式 bundle 模式下保留同一行的其它
  车道在第一个包）。auipc_hi/addi_lo 是 LLVM bundle pass 拆出的 la 两条
  指令（按同 rd 最近一条 hi 的包地址做 PC 相对重定位）。
  --pack 模式保留给手写平铺汇编（一行一条标量指令），C/bench 流程由 llc
  直接输出显式 bundle，不再经过 --pack。
"""
import sys
import re
import os
import argparse

BASE = 0x80000000
MEM_SIZE = 128 * 1024 * 1024   # platform RAM: [BASE, BASE+MEM_SIZE)
BSZ = 32
MASK32 = 0xFFFFFFFF
# VSA32-128 (128-bit / 16B fixed narrow package).  The 256-bit layout is the
# default and completely unchanged.  width_cfg() is the single source of truth
# for package layout; all layout-dependent code derives offsets from it.
VALID_WIDTHS = (256, 128)
APB_AREAS = 8
APB_DEPTH = 8


def width_cfg(width=256):
    width = int(width)
    if width == 256:
        return {'width': 256, 'bsz': 32, 'nb': 4, 'np': 2, 'nx': 2,
                'p_off': 144, 'x_off': 200, 'l_off': 240, 'l_bits': 16,
                'pmask': 3, 'shift': 5, 'align_mask': ~31 & MASK32}
    if width == 128:
        # B0[35:0] B1[71:36] P0[99:72] X0[119:100] L[127:120] (8-bit, zero)
        return {'width': 128, 'bsz': 16, 'nb': 2, 'np': 1, 'nx': 1,
                'p_off': 72, 'x_off': 100, 'l_off': 120, 'l_bits': 8,
                'pmask': 1, 'shift': 4, 'align_mask': ~15 & MASK32}
    raise ValueError('unsupported VSA32 width: %r (supported: 128, 256)' % width)


def default_width(value=None):
    """Resolve --width / env VSA32_WIDTH; default 256 (unchanged baseline)."""
    if value is None:
        value = os.environ.get('VSA32_WIDTH', '') or 256
    try:
        w = int(value)
    except (TypeError, ValueError):
        raise ValueError('unsupported VSA32 width: %r' % (value,))
    if w not in VALID_WIDTHS:
        raise ValueError('unsupported VSA32 width: %r (supported: 128, 256)' % (w,))
    return w


def rot_num_valid(sreg):
    """v0.18: hardware implements only 8-slot numeric rotation at base 0."""
    size, base, cur = sreg[9], sreg[8], sreg[10]
    return size == 8 and base == 0 and cur < size


def rot_pred_valid(sreg):
    """v0.18: hardware implements only 8-bit predicate rotation at base 0."""
    size, base, cur = sreg[12], sreg[11], sreg[13]
    return size == 8 and base == 0 and cur < size

# ---------------------------------------------------------------- names

REGS = {}
for _i in range(8):
    REGS['g%d' % _i] = _i
    REGS['o%d' % _i] = 8 + _i
    REGS['l%d' % _i] = 16 + _i
    REGS['i%d' % _i] = 24 + _i
for _i in range(32):
    REGS['r%d' % _i] = _i
REGS.update({'zero': 0, 'gp': 1, 'tp': 2, 'sp': 14, 'fp': 30})
PRED = {'p%d' % i: i for i in range(8)}

SREG = {'winbase': 0, 'trapvec': 1, 'epc': 2, 'ecause': 3, 'einfo': 4, 'cycle': 5,
        'trap_cw': 6, 'vwin_depth': 7, 'vwin_sp': 14}
for _a in range(32):
    SREG['aau_base%d' % _a] = 64 + 4 * _a + 0
    SREG['aau_stride%d' % _a] = 64 + 4 * _a + 1
    SREG['aau_count%d' % _a] = 64 + 4 * _a + 2
    SREG['aau_ctrl%d' % _a] = 64 + 4 * _a + 3
    SREG['aau_status%d' % _a] = 192 + _a
SREG.update({'rot_num_base': 8, 'rot_num_size': 9, 'rot_num_cur': 10,
             'rot_pred_base': 11, 'rot_pred_size': 12, 'rot_pred_cur': 13})

# v0.12: RISC-V Zicsr CSR 地址表（汇编器接受名字或数字）
CSR = {
    'sstatus': 0x100, 'sie': 0x104, 'stvec': 0x105, 'scounteren': 0x106,
    'sscratch': 0x140, 'sepc': 0x141, 'scause': 0x142, 'stval': 0x143,
    'sip': 0x144, 'satp': 0x180,
    'mstatus': 0x300, 'misa': 0x301, 'medeleg': 0x302, 'mideleg': 0x303,
    'mie': 0x304, 'mtvec': 0x305, 'mcounteren': 0x306, 'mstatush': 0x310,
    'mcountinhibit': 0x320, 'mscratch': 0x340, 'mepc': 0x341,
    'mcause': 0x342, 'mtval': 0x343, 'mip': 0x344,
    'pmpcfg0': 0x3A0, 'pmpaddr0': 0x3B0,
    'mcycle': 0xB00, 'minstret': 0xB02, 'mcycleh': 0xB80, 'minstreth': 0xB82,
    'cycle': 0xC00, 'time': 0xC01, 'instret': 0xC02, 'cycleh': 0xC80,
    'timeh': 0xC81, 'instreth': 0xC82,
    'mvendorid': 0xF11, 'marchid': 0xF12, 'mimpid': 0xF13, 'mhartid': 0xF14,
    'mconfigptr': 0xF15,
    # opt-in 128 window-pair ABI: read-only latched target of the cancelled
    # JAL/JALR on a paired WIN trap (0 for standalone WIN).
    'winpair_tgt': 0xCC0,
}
MISA_VALUE = 0x40001100  # RV32IM: MXL=1, I, M

# B-lane 0x73 SYSTEM 指令（Zicsr + ecall/ebreak/mret）
SYS_B = {'csrrw', 'csrrs', 'csrrc', 'csrrwi', 'csrrsi', 'csrrci',
         'mret', 'ecall', 'ebreak'}

# State.csr[] 存储槽（动态计数器与只读常量不在此表，走 csr_read 计算）
C_MSTATUS, C_MIE, C_MTVEC, C_MSCRATCH, C_MEPC, C_MCAUSE, C_MTVAL = range(7)
(C_MEDELEG, C_MIDELEG, C_MCOUNTEREN, C_MSTATUSH, C_MCOUNTINHIBIT) = range(7, 12)
(C_SSTATUS, C_SIE, C_STVEC, C_SCOUNTEREN, C_SSCRATCH, C_SEPC, C_SCAUSE,
 C_STVAL, C_SIP, C_SATP, C_PMPCFG0, C_PMPADDR0) = range(12, 24)
N_CSR = 24
CSR_STORE_IDX = {
    0x300: C_MSTATUS, 0x304: C_MIE, 0x305: C_MTVEC, 0x340: C_MSCRATCH,
    0x341: C_MEPC, 0x342: C_MCAUSE, 0x343: C_MTVAL,
    0x302: C_MEDELEG, 0x303: C_MIDELEG, 0x306: C_MCOUNTEREN,
    0x310: C_MSTATUSH, 0x320: C_MCOUNTINHIBIT,
    0x100: C_SSTATUS, 0x104: C_SIE, 0x105: C_STVEC, 0x106: C_SCOUNTEREN,
    0x140: C_SSCRATCH, 0x141: C_SEPC, 0x142: C_SCAUSE, 0x143: C_STVAL,
    0x144: C_SIP, 0x180: C_SATP, 0x3A0: C_PMPCFG0, 0x3B0: C_PMPADDR0,
}
CSR_RO_CONST = {0x301: MISA_VALUE, 0xF11: 0, 0xF12: 0, 0xF13: 0, 0xF14: 0,
                0xF15: 0}
CSR_DYNAMIC = {0xB00: 'mcycle', 0xB80: 'mcycleh', 0xB02: 'minstret',
               0xB82: 'minstreth', 0xC00: 'mcycle', 0xC80: 'mcycleh',
               0xC02: 'minstret', 0xC82: 'minstreth',
               0xC01: 'time', 0xC81: 'timeh'}
CSR_MIP = 0x344
# 写掩码：mstatus 仅 MIE(3)/MPIE(7)/MPP(12:11)；mtvec/mepc/stvec/sepc 低 2 位
# 为模式/对齐位（mtvec 只支持 direct，低 2 位强制 0）。mip 写忽略（WARL）。
CSR_WRITE_MASK = {0x300: 0x1888, 0x305: ~3, 0x341: ~3, 0x105: ~3, 0x141: ~3}

# CLINT / UART 平台地址（v0.13）
CLINT_BASE = 0x02000000
CLINT_MSIP = 0x02000000
CLINT_MTIMECMP = 0x02004000
CLINT_MTIME = 0x0200BFF8
CLINT_END = 0x0200C000
UART_BASE = 0x10000000
UART_END = 0x10000020
MASK64 = (1 << 64) - 1

R3 = {'add': (0, 0x00), 'sub': (0, 0x20), 'sll': (1, 0x00), 'slt': (2, 0x00),
      'sltu': (3, 0x00), 'xor': (4, 0x00), 'srl': (5, 0x00), 'sra': (5, 0x20),
      'or': (6, 0x00), 'and': (7, 0x00),
      'mul': (0, 0x01), 'mulh': (1, 0x01), 'mulhsu': (2, 0x01), 'mulhu': (3, 0x01),
      'div': (4, 0x01), 'divu': (5, 0x01), 'rem': (6, 0x01), 'remu': (7, 0x01)}
I2 = {'addi': 0, 'slti': 2, 'sltiu': 3, 'xori': 4, 'ori': 6, 'andi': 7}
SH = {'slli': (1, 0x00), 'srli': (5, 0x00), 'srai': (5, 0x20)}
LOAD = {'lb': 0, 'lh': 1, 'lw': 2, 'lbu': 4, 'lhu': 5}
STORE = {'sb': 0, 'sh': 1, 'sw': 2}
BR = {'beq': 0, 'bne': 1, 'blt': 4, 'bge': 5, 'bltu': 6, 'bgeu': 7}
COND = {'eq': 0, 'ne': 1, 'lt': 4, 'ge': 5, 'ltu': 6, 'geu': 7}
POPOP = {'andp': 0, 'orp': 1, 'xorp': 2, 'notp': 3, 'movp': 4, 'andnp': 5, 'ornp': 6}
MGROUP = {'mul', 'mulh', 'mulhsu', 'mulhu', 'div', 'divu', 'rem', 'remu'}


class AsmError(Exception):
    pass


def sext(v, bits):
    m = 1 << (bits - 1)
    v &= (1 << bits) - 1
    return v - (1 << bits) if (v & m) else v


# ---------------------------------------------------------------- encoders

def enc_r(f7, rs2, rs1, f3, rd, op):
    return ((f7 & 0x7F) << 25) | ((rs2 & 31) << 20) | ((rs1 & 31) << 15) | \
           ((f3 & 7) << 12) | ((rd & 31) << 7) | (op & 0x7F)


def enc_i(imm, rs1, f3, rd, op):
    return ((imm & 0xFFF) << 20) | ((rs1 & 31) << 15) | ((f3 & 7) << 12) | \
           ((rd & 31) << 7) | (op & 0x7F)


def enc_s(imm, rs2, rs1, f3, op):
    imm &= 0xFFF
    return (((imm >> 5) & 0x7F) << 25) | ((rs2 & 31) << 20) | ((rs1 & 31) << 15) | \
           ((f3 & 7) << 12) | ((imm & 0x1F) << 7) | (op & 0x7F)


def enc_b(imm, rs2, rs1, f3, op):
    imm &= 0x1FFF
    return (((imm >> 12) & 1) << 31) | (((imm >> 5) & 0x3F) << 25) | \
           ((rs2 & 31) << 20) | ((rs1 & 31) << 15) | ((f3 & 7) << 12) | \
           (((imm >> 1) & 0xF) << 8) | (((imm >> 11) & 1) << 7) | (op & 0x7F)


def enc_u(imm20, rd, op):
    return ((imm20 & 0xFFFFF) << 12) | ((rd & 31) << 7) | (op & 0x7F)


def enc_j(imm, rd, op):
    imm &= 0x1FFFFF
    return (((imm >> 20) & 1) << 31) | (((imm >> 1) & 0x3FF) << 21) | \
           (((imm >> 11) & 1) << 20) | (((imm >> 12) & 0xFF) << 12) | \
           ((rd & 31) << 7) | (op & 0x7F)


# ---------------------------------------------------------------- parsing

def R(tok):
    tok = tok.strip().lower()
    if tok not in REGS:
        raise AsmError('bad register: %r' % tok)
    return REGS[tok]


def PREDIDX(tok, allow_inv=False):
    tok = tok.strip().lower()
    inv = 0
    if allow_inv and tok.startswith('!'):
        inv = 1
        tok = tok[1:].strip()
    if tok not in PRED:
        raise AsmError('bad predicate: %r' % tok)
    return PRED[tok], inv


def SREGIDX(tok):
    tok = tok.strip().lower()
    if tok in SREG:
        return SREG[tok]
    try:
        v = int(tok, 0)
    except ValueError:
        raise AsmError('bad sreg: %r' % tok)
    if not (0 <= v < 256):
        raise AsmError('sreg out of range 0..255: %d' % v)
    return v


def CSRIDX(tok):
    tok = tok.strip().lower()
    if tok in CSR:
        return CSR[tok]
    try:
        v = int(tok, 0)
    except ValueError:
        raise AsmError('bad csr: %r' % tok)
    if not (0 <= v < 4096):
        raise AsmError('csr out of range 0..4095: %d' % v)
    return v


def AREA(tok, lineno=0):
    v = I(tok)
    if not (0 <= v < 32):
        raise AsmError('line %d: area out of range 0..31: %d' % (lineno, v))
    return v


def I(tok):
    tok = tok.strip()
    try:
        return int(tok, 0)
    except ValueError:
        raise AsmError('bad immediate: %r' % tok)


def parse_mem(tok):
    m = re.match(r'^(.*)\(([^()]+)\)\s*$', tok.strip())
    if not m:
        raise AsmError('bad memory operand %r (want imm(reg))' % tok)
    immtxt = m.group(1).strip()
    imm = I(immtxt) if immtxt else 0
    return imm, R(m.group(2))


def E(cls, mn, lane, guard, **kw):
    d = {'cls': cls, 'mn': mn, 'lane': lane, 'guard': guard, 'line': 0}
    d.update(kw)
    return d


def parse_entry(txt, lineno=0, win_pair=False):
    """Return ('one', [entries]) or ('multi', [[entry],...])."""
    lane = None
    m = re.match(r'^(B[0-3]|P[01]|X[01])\s*:\s*(.+)$', txt, re.I)
    if m:
        lane = int(m.group(1)[1].upper() and m.group(1)[1]) if False else None
        ltxt = m.group(1).upper()
        cls = ltxt[0]
        lane = int(ltxt[1])
        txt = m.group(2).strip()
    guard = 0
    if '?' in txt:
        body, g = txt.rsplit('?', 1)
        g = g.strip()
        inv = 0
        if g.startswith('!'):
            inv = 1
            g = g[1:].strip()
        if g.lower() not in PRED:
            raise AsmError('line %d: bad guard predicate %r' % (lineno, g))
        guard = (inv << 3) | PRED[g.lower()]
        txt = body.strip()
    parts = txt.split(None, 1)
    mn = parts[0].lower()
    rest = parts[1] if len(parts) > 1 else ''
    ops = [o.strip() for o in rest.split(',')] if rest.strip() else []

    def need(n):
        if len(ops) != n:
            raise AsmError('line %d: %s wants %d operands, got %d (%r)' %
                           (lineno, mn, n, len(ops), rest))

    # ---- pseudo
    if mn == 'nop':
        return ('one', [])
    if mn == 'mv':
        need(2)
        return ('one', [E('B', 'addi', lane, guard, rd=R(ops[0]), rs1=R(ops[1]), imm=0)])
    if mn == 'li':
        need(2)
        rd = R(ops[0])
        if ops[1].strip().startswith('(') or ops[1].strip() in []:
            pass
        v = I(ops[1]) & MASK32
        sv = v if v < 0x80000000 else v - 0x100000000
        if -2048 <= sv <= 2047:
            return ('one', [E('B', 'addi', lane, guard, rd=rd, rs1=0, imm=sv)])
        if lane is not None:
            raise AsmError('line %d: large li must be standalone' % lineno)
        hi = ((v + 0x800) >> 12) & 0xFFFFF
        lo = v - (hi << 12)
        assert -2048 <= lo <= 2047, (v, hi, lo)
        return ('multi', [[E('B', 'lui', None, guard, rd=rd, imm=hi)],
                          [E('B', 'addi', None, guard, rd=rd, rs1=rd, imm=lo)]])
    if mn == 'la':
        need(2)
        rd = R(ops[0])
        lbl = ops[1]
        if lane is not None:
            raise AsmError('line %d: la must be standalone' % lineno)
        e_hi = E('B', 'auipc', None, guard, rd=rd, imm=('la_hi', lbl))
        e_lo = E('B', 'addi', None, guard, rd=rd, rs1=rd, imm=('la_lo', lbl))
        rid = object()
        e_hi['reloc'] = ('hi', rid)
        e_lo['reloc'] = ('lo', rid)
        return ('multi', [[e_hi], [e_lo]])
    if mn == 'j':
        need(1)
        return ('one', [E('B', 'jal', lane, guard, rd=0, target=ops[0])])
    if mn == 'call':
        need(1)
        if lane is not None and lane != 0:
            raise AsmError('line %d: call must be in B0' % lineno)
        return ('one', [E('B', 'call', None, guard, target=ops[0])])
    if mn == 'callr':
        if len(ops) == 2:
            rs1, imm = R(ops[0]), I(ops[1])
        elif len(ops) == 1:
            rs1, imm = R(ops[0]), 0
        else:
            raise AsmError('line %d: callr wants rs1 [, imm]' % lineno)
        if lane is not None and lane != 0:
            raise AsmError('line %d: callr must be in B0' % lineno)
        return ('one', [E('B', 'callr', None, guard, rs1=rs1, imm=imm)])
    if mn == 'ret':
        need(0)
        if lane is not None and lane != 0:
            raise AsmError('line %d: ret must be in B0' % lineno)
        return ('one', [E('B', 'ret', None, guard)])
    if mn == 'winmove':
        need(1)
        return ('one', [E('X', 'win', lane, 0, imm=I(ops[0]))])
    if mn == 'fence':
        need(0)
        return ('one', [E('X', 'wait', lane, 0, mask=1)])
    if mn == 'ebreak':
        # v0.12: RISC-V EBREAK（B 车道 0x73, funct3=0）。旧的 X 车道等价写法
        # 是 `sys 0`（TRAPVEC=0 时停机语义保持不变）。
        need(0)
        return ('one', [E('B', 'ebreak', lane, guard, word=0x00100073)])
    if mn == 'ecall':
        # v0.12: RISC-V ECALL（B 车道 0x73, funct3=0, mcause=11）。旧的 X
        # 车道等价写法是 `sys 1`。
        need(0)
        return ('one', [E('B', 'ecall', lane, guard, word=0x00000073)])
    if mn == 'mret':
        need(0)
        return ('one', [E('B', 'mret', lane, guard, word=0x30200073)])

    # ---- v0.12 Zicsr (B lane 0x73)
    if mn in ('csrrw', 'csrrs', 'csrrc'):
        need(3)
        return ('one', [E('B', mn, lane, guard, rd=R(ops[0]),
                          csr=CSRIDX(ops[1]), rs1=R(ops[2]))])
    if mn in ('csrrwi', 'csrrsi', 'csrrci'):
        need(3)
        z = I(ops[2])
        if not (0 <= z <= 31):
            raise AsmError('line %d: csr zimm must be 0..31' % lineno)
        return ('one', [E('B', mn, lane, guard, rd=R(ops[0]),
                          csr=CSRIDX(ops[1]), zimm=z)])
    if mn == 'csrr':
        need(2)
        return ('one', [E('B', 'csrrs', lane, guard, rd=R(ops[0]),
                          csr=CSRIDX(ops[1]), rs1=0)])
    if mn in ('csrw', 'csrs', 'csrc'):
        need(2)
        base = {'csrw': 'csrrw', 'csrs': 'csrrs', 'csrc': 'csrrc'}[mn]
        return ('one', [E('B', base, lane, guard, rd=0,
                          csr=CSRIDX(ops[0]), rs1=R(ops[1]))])
    if mn in ('csrwi', 'csrsi', 'csrci'):
        need(2)
        base = {'csrwi': 'csrrwi', 'csrsi': 'csrrsi', 'csrci': 'csrrci'}[mn]
        z = I(ops[1])
        if not (0 <= z <= 31):
            raise AsmError('line %d: csr zimm must be 0..31' % lineno)
        return ('one', [E('B', base, lane, guard, rd=0,
                          csr=CSRIDX(ops[0]), zimm=z)])

    # ---- base
    if mn in R3:
        need(3)
        return ('one', [E('B', mn, lane, guard, rd=R(ops[0]), rs1=R(ops[1]), rs2=R(ops[2]))])
    if mn in I2:
        need(3)
        return ('one', [E('B', mn, lane, guard, rd=R(ops[0]), rs1=R(ops[1]), imm=I(ops[2]))])
    if mn in SH:
        need(3)
        sh = I(ops[2])
        if not (0 <= sh <= 31):
            raise AsmError('line %d: shift amount 0..31' % lineno)
        return ('one', [E('B', mn, lane, guard, rd=R(ops[0]), rs1=R(ops[1]), imm=sh)])
    if mn in ('lui', 'auipc'):
        need(2)
        rd = R(ops[0])
        try:
            iv = I(ops[1])
        except AsmError:
            raise
        return ('one', [E('B', mn, lane, guard, rd=rd, imm=iv)])
    if mn == 'auipc_hi':
        # LLVM bundle pass 拆出的 la 高半部；符号重定位在 assemble 里配对/回填
        need(2)
        rd = R(ops[0])
        lbl = ops[1]
        e = E('B', 'auipc_hi', lane, guard, rd=rd, imm=('la_hi', lbl))
        e['reloc'] = ('hi_sym', lbl)
        return ('one', [e])
    if mn == 'addi_lo':
        need(3)
        rd = R(ops[0])
        rs1 = R(ops[1])
        lbl = ops[2]
        e = E('B', 'addi_lo', lane, guard, rd=rd, rs1=rs1,
              imm=('la_lo', lbl))
        e['reloc'] = ('lo_sym', lbl)
        return ('one', [e])
    if mn in LOAD:
        need(2)
        imm, rs1 = parse_mem(ops[1])
        return ('one', [E('B', mn, lane, guard, rd=R(ops[0]), rs1=rs1, imm=imm)])
    if mn in STORE:
        need(2)
        imm, rs1 = parse_mem(ops[1])
        return ('one', [E('B', mn, lane, guard, rs2=R(ops[0]), rs1=rs1, imm=imm)])
    if mn in BR:
        need(3)
        return ('one', [E('B', mn, lane, guard, rs1=R(ops[0]), rs2=R(ops[1]), target=ops[2])])
    if mn == 'jal':
        need(2)
        return ('one', [E('B', 'jal', lane, guard, rd=R(ops[0]), target=ops[1])])
    if mn == 'jalwp':
        # Compiler-emitted call/call+win candidate (128 window ABI only).  The
        # assembler/link legalizer decides at final assembly time whether the
        # target has a paired-entry marker ($win); without one it falls back to
        # a plain jal (old entry) without changing the bundle layout.
        if not win_pair:
            raise AsmError('line %d: jalwp requires --win-pair' % lineno)
        need(2)
        rd = R(ops[0])
        if guard != 0 or rd != 15:
            raise AsmError('line %d: jalwp requires unguarded rd=r15' % lineno)
        return ('one', [E('B', 'jal', lane, guard, rd=rd, target=ops[1],
                          winpair=True)])
    if mn == 'retwp':
        # Compiler-emitted return+window-switch pair (128 window ABI only).
        # Expands to the exact bundle `jalr r0, r31, 0 | win -1`; accepted only
        # with --win-pair (so a default build cannot silently emit a bundle
        # that the default decoder rejects).
        if not win_pair:
            raise AsmError('line %d: retwp requires --win-pair' % lineno)
        need(0)
        return ('one', [E('B', 'jalr', lane, guard, rd=0, rs1=31, imm=0),
                        E('X', 'win', None, 0, imm=-1)])
    if mn == 'jalr':
        if len(ops) == 3:
            return ('one', [E('B', 'jalr', lane, guard, rd=R(ops[0]), rs1=R(ops[1]), imm=I(ops[2]))])
        if len(ops) == 2:
            imm, rs1 = parse_mem(ops[1])
            return ('one', [E('B', 'jalr', lane, guard, rd=R(ops[0]), rs1=rs1, imm=imm)])
        raise AsmError('line %d: jalr wants rd, rs1, imm or rd, imm(rs1)' % lineno)

    # ---- P lane
    if mn == 'pcmp.r':
        need(4)
        pd, _ = PREDIDX(ops[0])
        cond = COND.get(ops[3].strip().lower())
        if cond is None:
            raise AsmError('line %d: bad cond %r' % (lineno, ops[3]))
        return ('one', [E('P', 'pcmp.r', lane, 0, pd=pd, rs1=R(ops[1]), rs2=R(ops[2]), cond=cond)])
    if mn == 'pcmp.i':
        need(4)
        pd, _ = PREDIDX(ops[0])
        cond = COND.get(ops[3].strip().lower())
        if cond is None:
            raise AsmError('line %d: bad cond %r' % (lineno, ops[3]))
        return ('one', [E('P', 'pcmp.i', lane, 0, pd=pd, rs1=R(ops[1]), imm=I(ops[2]), cond=cond)])
    if mn in ('andp', 'orp', 'xorp', 'andnp', 'ornp'):
        need(3)
        pd, _ = PREDIDX(ops[0])
        ps1, _ = PREDIDX(ops[1])
        ps2, _ = PREDIDX(ops[2])
        return ('one', [E('P', mn, lane, 0, pd=pd, ps1=ps1, ps2=ps2)])
    if mn in ('notp', 'movp'):
        need(2)
        pd, _ = PREDIDX(ops[0])
        ps1, _ = PREDIDX(ops[1])
        return ('one', [E('P', mn, lane, 0, pd=pd, ps1=ps1, ps2=0)])
    if mn == 'psel':
        need(4)
        pd, inv = PREDIDX(ops[3], allow_inv=True)
        return ('one', [E('P', 'psel', lane, 0, pd=pd, inv=inv, rs1=R(ops[1]), rs2=R(ops[2]), rd=R(ops[0]))])

    # ---- X lane
    if mn == 'win':
        need(1)
        return ('one', [E('X', 'win', lane, 0, imm=I(ops[0]))])
    if mn == 'wait':
        need(1)
        return ('one', [E('X', 'wait', lane, 0, mask=I(ops[0]))])
    if mn == 'sys':
        need(1)
        return ('one', [E('X', 'sys', lane, 0, code=I(ops[0]))])
    if mn == 'eret':
        need(0)
        return ('one', [E('X', 'eret', lane, 0)])
    if mn == 'srrd':
        need(2)
        return ('one', [E('X', 'srrd', lane, 0, rd=R(ops[0]), sreg=SREGIDX(ops[1]))])
    if mn == 'srwr':
        need(2)
        return ('one', [E('X', 'srwr', lane, 0, sreg=SREGIDX(ops[0]), rs1=R(ops[1]))])
    if mn == 'mova':
        if len(ops) not in (2, 3):
            raise AsmError('line %d: mova rd, area[, sx]' % lineno)
        rd = R(ops[0])
        area = AREA(ops[1], lineno)
        sx = I(ops[2]) if len(ops) == 3 else 0
        return ('one', [E('X', 'mova', lane, 0, rd=rd, area=area, sx=sx)])
    if mn == 'pfstrm':
        need(1)
        return ('one', [E('X', 'pfstrm', lane, 0, area=AREA(ops[0], lineno))])
    if mn == 'pfend':
        need(1)
        return ('one', [E('X', 'pfend', lane, 0, area=AREA(ops[0], lineno))])
    if mn == 'bap':
        need(1)
        return ('one', [E('X', 'bap', lane, 0, rs1=R(ops[0]))])
    if mn == 'eap':
        need(0)
        return ('one', [E('X', 'eap', lane, 0)])
    if mn == 'rot':
        need(1)
        return ('one', [E('X', 'rot', lane, 0, flags=I(ops[0]) & 0xF)])
    if mn == 'setrot':
        need(6)
        return ('one', [E('X', 'setrot', lane, 0, nbase=I(ops[0]), nsize=I(ops[1]), ncur=I(ops[2]),
                          pbase=I(ops[3]), psize=I(ops[4]), pcur=I(ops[5]))])
    raise AsmError('line %d: unknown mnemonic %r' % (lineno, mn))


# ---------------------------------------------------------------- assemble

def is_ctrl_B(e):
    return e['mn'] in BR or e['mn'] in ('jal', 'jalr', 'call', 'callr', 'ret')


def is_mem_B(e):
    return e['mn'] in LOAD or e['mn'] in STORE


def is_mul_B(e):
    return e['mn'] in MGROUP


def is_ctrl_X(e):
    return e['mn'] in ('win', 'wait', 'sys', 'eret', 'srrd', 'srwr', 'rot',
                       'bap', 'eap', 'setrot')


def is_apb_X(e):
    return e['mn'] in ('mova', 'pfstrm', 'pfend')


def is_terminator(e):
    return (e['cls'] == 'B' and (e['mn'] in BR or e['mn'] in ('jal', 'jalr', 'call', 'callr', 'ret') or
                                 e['mn'] in SYS_B)) or \
           (e['cls'] == 'X' and e['mn'] in ('sys', 'eret'))


def entry_props(e):
    """指令的读写集合与打包约束（--pack 模式用）。"""
    p = {'reads': set(), 'writes': set(), 'mem': False, 'mul': False,
         'store': False,
         'ctrlB': False, 'ctrlX': False, 'alone': False, 'flush': False}
    cls, mn = e['cls'], e['mn']
    if e.get('guard'):
        pr = e['guard'] & 7
        if pr:
            p['reads'].add(100 + pr)
    if cls == 'B':
        p['ctrlB'] = (mn in BR) or mn in ('jal', 'jalr', 'call', 'callr', 'ret')
        p['mem'] = mn in LOAD or mn in STORE
        p['store'] = mn in STORE
        p['mul'] = mn in MGROUP
        if mn in SYS_B:
            # v0.12: CSR/ecall/ebreak/mret 独立成包、包后屏障（硬件要求 SYSTEM
            # 必须独占一个 bundle）。
            p['alone'] = True
            p['flush'] = True
        rs1 = e.get('rs1', 0)
        rs2 = e.get('rs2', 0)
        rd = e.get('rd', 0)
        if rs1:
            p['reads'].add(rs1)
        if (mn in R3 or mn in BR or mn in STORE) and rs2:
            p['reads'].add(rs2)
        if rd:
            p['writes'].add(rd)
    elif cls == 'P':
        if mn == 'pcmp.r':
            for r in (e['rs1'], e['rs2']):
                if r:
                    p['reads'].add(r)
            if e['pd']:
                p['writes'].add(100 + e['pd'])
        elif mn == 'pcmp.i':
            if e['rs1']:
                p['reads'].add(e['rs1'])
            if e['pd']:
                p['writes'].add(100 + e['pd'])
        elif mn == 'psel':
            if e['pd']:
                p['reads'].add(100 + e['pd'])
            for r in (e['rs1'], e['rs2']):
                if r:
                    p['reads'].add(r)
            if e['rd']:
                p['writes'].add(e['rd'])
        else:  # pop 系列
            for r in (e['ps1'], e['ps2']):
                if r:
                    p['reads'].add(100 + r)
            if e['pd']:
                p['writes'].add(100 + e['pd'])
    else:  # X 车道
        if mn in ('win', 'wait', 'sys', 'eret', 'srrd', 'srwr', 'rot',
                  'bap', 'eap', 'setrot'):
            p['ctrlX'] = True
            p['flush'] = True
        if mn in ('win', 'wait', 'sys', 'eret', 'bap', 'eap'):
            p['alone'] = True
        if mn == 'bap':
            r = e.get('rs1', 0)
            if r:
                p['reads'].add(r)
        if mn == 'srrd':
            if e['rd']:
                p['writes'].add(e['rd'])
        elif mn == 'srwr':
            r = e.get('rs1', 0)
            if r:
                p['reads'].add(r)
        elif mn == 'mova':
            if e['rd']:
                p['writes'].add(e['rd'])
            # APB token 按 area 分开：不同 area 的 MOVA/PFSTRM/PFEND 可同包占
            # 两条 X 车道（v0.7 APB 类 <=2），同一 area 仍串行。
            p['writes'].add(('APB', e.get('area', 0) & 31))
        elif mn in ('pfstrm', 'pfend'):
            p['writes'].add(('APB', e.get('area', 0) & 31))
    return p


def pack_block(block, width=256):
    """一个基本块内按顺序贪心装箱成 bundles。"""
    cfg = width_cfg(width)
    out = []
    cur = []
    cur_w = set()
    cnt = {'B': 0, 'P': 0, 'X': 0, 'ctrlB': 0, 'mem': 0, 'mul': 0, 'ctrlX': 0}

    def flush_cur():
        nonlocal cur, cur_w
        if cur:
            out.append(cur)
        cur = []
        cur_w = set()
        for k in cnt:
            cnt[k] = 0

    for e in block:
        pr = entry_props(e)
        cls = e['cls']

        def fits():
            if not cur:
                return True
            if pr['alone']:
                return False
            if cls == 'B':
                if cnt['B'] >= cfg['nb']:
                    return False
                if (pr['ctrlB'] or pr['mul']) and cnt['B'] > 0:
                    return False
                if pr['ctrlB'] and cnt['ctrlB']:
                    return False
                if pr['mem'] and cnt['mem']:
                    return False
                if pr['mul'] and cnt['mul']:
                    return False
            elif cls == 'P':
                if cnt['P'] >= cfg['np']:
                    return False
            else:
                if cnt['X'] >= cfg['nx']:
                    return False
                if pr['ctrlX'] and cnt['ctrlX']:
                    return False
            if pr['reads'] & cur_w:
                return False
            if pr['writes'] & cur_w:
                return False
            return True

        if not fits():
            flush_cur()
        cur.append(e)
        cur_w |= pr['writes']
        cnt[cls] += 1
        if cls == 'B':
            cnt['ctrlB'] += pr['ctrlB']
            cnt['mem'] += pr['mem']
            cnt['mul'] += pr['mul']
        elif cls == 'X':
            cnt['ctrlX'] += pr['ctrlX']
        if pr['alone'] or pr['flush']:
            flush_cur()
    flush_cur()
    return out


def schedule_block(block, width=256):
    """基本块列表调度：严格 RAW/WAW/内存/屏障/尾指令 + 松散 WAR，尽量少包。"""
    cfg = width_cfg(width)
    n = len(block)
    if n == 0:
        return []
    props = [entry_props(e) for e in block]
    writes = [p['writes'] for p in props]
    reads = [p['reads'] for p in props]
    mem = [p['mem'] for p in props]
    store = [p['store'] for p in props]
    bar = [p['flush'] for p in props]
    alone = [p['alone'] for p in props]
    term = [is_terminator(e) for e in block]
    strict = [set() for _ in range(n)]
    loose = [set() for _ in range(n)]

    for i in range(n):
        for j in range(i + 1, n):
            if writes[i] & reads[j]:
                strict[j].add(i)
            if writes[i] & writes[j]:
                strict[j].add(i)
            if reads[i] & writes[j]:
                loose[j].add(i)
            # v0.7: 允许同包两条 LOAD；含 STORE 的同包内存组合保守拆开
            if mem[i] and mem[j] and (store[i] or store[j]):
                strict[j].add(i)
            if bar[i]:
                strict[j].add(i)
            elif bar[j]:
                if alone[j]:
                    strict[j].add(i)
                else:
                    loose[j].add(i)
            elif term[j]:
                loose[j].add(i)

    succ = [[] for _ in range(n)]
    for j in range(n):
        for i in strict[j]:
            succ[i].append(j)
    height = [0] * n
    for i in range(n - 1, -1, -1):
        h = 0
        for j in succ[i]:
            if height[j] + 1 > h:
                h = height[j] + 1
        height[i] = h

    assigned = [None] * n
    remaining = set(range(n))
    out = []
    cur_idx = 0

    def fits(i, cnt, cur):
        cls = block[i]['cls']
        if alone[i] and cur:
            return False
        if cls == 'B':
            if cnt['B'] >= cfg['nb']:
                return False
            if (props[i]['ctrlB'] or props[i]['mul']) and cnt['B'] > 0:
                return False
            if props[i]['ctrlB'] and cnt['ctrlB']:
                return False
            if props[i]['mem'] and cnt['mem'] >= 2:
                return False
            if props[i]['mul'] and cnt['mul']:
                return False
        elif cls == 'P':
            if cnt['P'] >= cfg['np']:
                return False
        else:
            if cnt['X'] >= cfg['nx']:
                return False
            if props[i]['ctrlX'] and cnt['ctrlX']:
                return False
        return True

    while remaining:
        cnt = {'B': 0, 'P': 0, 'X': 0, 'ctrlB': 0, 'mem': 0, 'mul': 0, 'ctrlX': 0}
        cur = []
        while True:
            best = None
            best_score = None
            for i in remaining:
                if alone[i] and cur:
                    continue
                ok = True
                for p in strict[i]:
                    if assigned[p] is None or assigned[p] >= cur_idx:
                        ok = False
                        break
                if ok:
                    for p in loose[i]:
                        if assigned[p] is None:
                            ok = False
                            break
                if not ok:
                    continue
                if not fits(i, cnt, cur):
                    continue
                score = (height[i], -i)
                if best is None or score > best_score:
                    best = i
                    best_score = score
            if best is None:
                break
            assigned[best] = cur_idx
            remaining.discard(best)
            cur.append(best)
            cnt[block[best]['cls']] += 1
            if block[best]['cls'] == 'B':
                cnt['ctrlB'] += props[best]['ctrlB']
                cnt['mem'] += props[best]['mem']
                cnt['mul'] += props[best]['mul']
            elif block[best]['cls'] == 'X':
                cnt['ctrlX'] += props[best]['ctrlX']
            if alone[best] or props[best]['flush']:
                break
        if not cur:
            raise AsmError('internal: scheduler stuck')
        out.append([block[i] for i in cur])
        cur_idx += 1
    return out


def _strip_asm_comment(line):
    """去掉行尾注释（# 或 ;），但保留双引号字符串里的 # 和 ;。
    LLVM 生成的 .asciz "..." 可能含 # / ;（例如 printf("%#x")），按行
    直接 split('#') 会把字符串截断。"""
    out = []
    i = 0
    n = len(line)
    in_str = False
    while i < n:
        c = line[i]
        if in_str:
            out.append(c)
            if c == '\\' and i + 1 < n:
                out.append(line[i + 1])
                i += 2
                continue
            if c == '"':
                in_str = False
            i += 1
            continue
        if c == '"':
            in_str = True
            out.append(c)
            i += 1
            continue
        if c == '#' or c == ';':
            break
        out.append(c)
        i += 1
    return ''.join(out).strip()


def _decode_asm_string(s):
    s = s.strip()
    out = bytearray()
    i = s.find('"')
    if i < 0:
        return b''
    i += 1
    while i < len(s) and s[i] != '"':
        c = s[i]
        if c == '\\' and i + 1 < len(s):
            e = s[i + 1]
            # 八进制转义（\0、\001、\377 ...）必须优先于普通字符表，
            # 否则 '\001' 会被拆成 '\0' + 字面 '0' + '1'。
            if e in '01234567':
                j = i + 1
                k = j
                while k < len(s) and k < j + 3 and s[k] in '01234567':
                    k += 1
                out.append(int(s[j:k], 8) & 0xff)
                i = k
                continue
            i += 2
            if e in 'xX' and i < len(s) and s[i] in '0123456789abcdefABCDEF':
                j = i
                k = j
                while k < len(s) and k < j + 2 and s[k] in '0123456789abcdefABCDEF':
                    k += 1
                out.append(int(s[j:k], 16))
                i = k
                continue
            mp = {'n': 10, 't': 9, 'r': 13, 'b': 8, 'f': 12, 'v': 11,
                  'a': 7, '\\': 92, '"': 34, "'": 39, '?': 63}
            if e in mp:
                out.append(mp[e])
            else:
                out.append(ord(e))
        else:
            out.append(ord(c))
            i += 1
    return bytes(out)


_DATA_TOK_RE = re.compile(
    r'\s*([+-]?)\s*([A-Za-z_.$][A-Za-z0-9_.$]*|0[xX][0-9a-fA-F]+|[0-9]+)\s*')


def _parse_data_expr(expr):
    """解析数据段的符号/整数线性表达式（.L.str、f1、label+4、a-b 等）。
    返回 [(coeff, term)]；term 为 int（立即数）或 str（符号名）。"""
    s = expr.strip()
    if not s:
        raise AsmError('empty data expression')
    items = []
    pos = 0
    while pos < len(s):
        m = _DATA_TOK_RE.match(s, pos)
        if not m:
            raise AsmError('bad data expression %r' % expr)
        sign, tok = m.group(1), m.group(2)
        if not sign:
            if items:
                raise AsmError('bad data expression %r' % expr)
            sign = '+'
        pos = m.end()
        coeff = -1 if sign == '-' else 1
        if tok[0].isdigit():
            items.append((coeff, int(tok, 0)))
        else:
            items.append((coeff, tok))
    return items


def _eval_data_expr(items, laddr):
    total = 0
    for coeff, term in items:
        if isinstance(term, int):
            total += coeff * term
        else:
            if term not in laddr:
                raise AsmError('undefined symbol %r in data expression' % term)
            total += coeff * laddr[term]
    return total


def _data_directive(code, data, relocs=None):
    """处理 LLVM 数据段伪指令；返回 True 表示已消耗。
    .byte/.short/.word/.long/.quad 整数值先写 0 占位并登记重定位，等代码
    布局和数据基址确定后由 assemble() 按最终符号地址回填（支持符号值、
    label+offset、label1-label2）。"""
    parts = code.split(None, 1)
    d = parts[0].lower()
    arg = parts[1].strip() if len(parts) > 1 else ''
    width = {'.byte': 1,
             '.short': 2, '.2byte': 2, '.half': 2, '.hword': 2,
             '.word': 4, '.long': 4, '.4byte': 4, '.int': 4,
             '.quad': 8, '.8byte': 8}.get(d)
    if width is not None:
        for t in arg.split(','):
            t = t.strip()
            if not t:
                continue
            items = _parse_data_expr(t)
            if relocs is None:
                if any(not isinstance(term, int) for _, term in items):
                    raise AsmError('symbol value in data not supported here')
                v = sum(c * term for c, term in items)
                data.extend((v & ((1 << (8 * width)) - 1)).to_bytes(width, 'little'))
            else:
                relocs.append((len(data), width, items))
                data.extend(b'\0' * width)
        return True
    if d == '.fapb':
        return _fapb_directive(arg, data, relocs)
    if d in ('.zero', '.space'):
        n = int(arg.split(',')[0], 0)
        data.extend(b'\0' * n)
    elif d == '.incbin':
        import os as _os
        fn = arg.strip()
        if len(fn) >= 2 and fn[0] == '"' and fn[-1] == '"':
            fn = fn[1:-1]
        if not _os.path.isabs(fn) and not _os.path.exists(fn):
            # fallback: try relative to cwd's images or given path as-is
            pass
        with open(fn, 'rb') as _f:
            data.extend(_f.read())
    elif d in ('.ascii', '.asciz', '.string'):
        data.extend(_decode_asm_string(arg))
        if d != '.ascii':
            data.append(0)
    elif d in ('.p2align', '.align'):
        n = int(arg.split(',')[0], 0)
        align = (1 << n) if d == '.p2align' else n
        if align > 1:
            data.extend(b'\0' * ((-len(data)) % align))
    else:
        return False
    return True


# v0.11 programmable AAU microprogram data directive:
#   .fapb stop
#   .fapb set_base|set_stride|set_count|set_ctrl|add_base <area>, <expr>
#   .fapb pf <area>
#   .fapb set_r|add_r|djnz <mreg 0..7>, <expr>
# Emits 8 bytes: word0 = imm32 (4B, expr with relocations), word1 =
# opcode[7:0] | aux[12:8]<<8; aux = area (0..31) or mreg (0..7).
_FAPB_OPS = {
    'stop': (0, 'none'), 'set_base': (1, 'area_imm'),
    'set_stride': (2, 'area_imm'), 'set_count': (3, 'area_imm'),
    'set_ctrl': (4, 'area_imm'), 'add_base': (5, 'area_imm'),
    'pf': (6, 'area'), 'set_r': (7, 'reg_imm'), 'add_r': (8, 'reg_imm'),
    'djnz': (9, 'reg_imm'),
}


def _fapb_directive(arg, data, relocs):
    if len(data) % 8 != 0:
        raise AsmError('.fapb instruction must be 8-byte aligned in data '
                       '(add .p2align 3 before the microprogram)')
    parts = arg.split(None, 1)
    if not parts:
        raise AsmError('.fapb needs a mnemonic')
    mn = parts[0].strip().lower()
    rest = parts[1].strip() if len(parts) > 1 else ''
    if mn not in _FAPB_OPS:
        raise AsmError('unknown .fapb op %r' % mn)
    op, kind = _FAPB_OPS[mn]
    ops = [t.strip() for t in rest.split(',')] if rest else []
    aux = 0
    items = [(1, 0)]
    if kind == 'none':
        if len(ops) != 0:
            raise AsmError('.fapb %s takes no operands' % mn)
    elif kind == 'area':
        if len(ops) != 1:
            raise AsmError('.fapb %s wants one area operand' % mn)
        try:
            aux = int(ops[0], 0)
        except ValueError:
            raise AsmError('.fapb %s: bad area %r' % (mn, ops[0]))
        if not (0 <= aux < 32):
            raise AsmError('.fapb %s: area out of range 0..31' % mn)
    else:
        if len(ops) != 2:
            raise AsmError('.fapb %s wants two operands' % mn)
        try:
            aux = int(ops[0], 0)
        except ValueError:
            raise AsmError('.fapb %s: bad field value %r' % (mn, ops[0]))
        lim = 8 if kind == 'reg_imm' else 32
        if not (0 <= aux < lim):
            raise AsmError('.fapb %s: field out of range 0..%d' % (mn, lim - 1))
        items = _parse_data_expr(ops[1])
        if mn == 'djnz':
            v = _eval_data_expr(items, {}) if all(
                isinstance(t, int) for _, t in items) else None
            if v is not None and not (-0x80000000 <= v <= 0x7FFFFFFF):
                raise AsmError('.fapb djnz offset out of range')
    word1 = (op & 0xFF) | ((aux & 0x1F) << 8)
    if relocs is None:
        if any(not isinstance(t, int) for _, t in items):
            raise AsmError('.fapb symbol value not supported here')
        v = sum(c * t for c, t in items)
        data.extend((v & MASK32).to_bytes(4, 'little'))
    else:
        relocs.append((len(data), 4, items))
        data.extend(b'\0' * 4)
    data.extend(word1.to_bytes(4, 'little'))
    return True


def pack_source(text, width=256, win_pair=False):
    """平铺源码（一行一条指令）-> 自动打包成 bundles（含数据段）。"""
    if win_pair:
        raise AsmError('win-pair requires explicit bundle mode (not --pack)')
    flat = []
    label_pos = {}
    data = bytearray()
    data_labels = {}
    data_relocs = []
    in_data = False
    lane_re = re.compile(r'^(B[0-3]|P[01]|X[01])\s*:', re.I)
    for lineno, raw in enumerate(text.splitlines(), 1):
        code = _strip_asm_comment(raw)
        if not code:
            continue
        while True:
            m = re.match(r'^([A-Za-z_.][A-Za-z0-9_.$]*)\s*:\s*(.*)$', code)
            if not m:
                break
            if m.group(1).upper() in ('B0', 'B1', 'B2', 'B3', 'P0', 'P1', 'X0', 'X1'):
                break
            lbl = m.group(1)
            if in_data:
                if lbl in data_labels:
                    raise AsmError('line %d: duplicate data label %r' % (lineno, lbl))
                data_labels[lbl] = len(data)
            else:
                if lbl in label_pos:
                    raise AsmError('line %d: duplicate label %r' % (lineno, lbl))
                label_pos[lbl] = len(flat)
            code = m.group(2).strip()
        if not code:
            continue
        if code.startswith('.'):
            low = code.lower()
            if low.startswith(('.section', '.pushsection')):
                sp = code.split(None, 1)
                rest = sp[1] if len(sp) > 1 else ''
                name = rest.split(',')[0].strip().strip('"').lower()
                if 'text' in name:
                    in_data = False
                elif any(k in name for k in ('.llvm_addrsig', '.note.gnu-stack',
                                              '.comment', '.attribute', '.debug',
                                              '.eh_frame', '.ident')):
                    pass  # toolchain metadata section: ignore its contents
                else:
                    # v0.13: 任何非 text 的装载段都按数据收集（FSymTab /
                    # .rti_fn.N / .rodata.name / .init_array ...）。
                    in_data = True
                continue
            if low.startswith(('.data', '.rodata', '.bss', '.sdata', '.sbss')):
                in_data = True
                continue
            if low.startswith('.text'):
                in_data = False
                continue
            if in_data and _data_directive(code, data, data_relocs):
                continue
            continue  # 其他伪指令忽略
        if in_data:
            raise AsmError('line %d: instruction inside data section' % lineno)
        if '|' in code or code in ('{', '}') or (code.startswith('{') and code.endswith('}')):
            raise AsmError('line %d: --pack mode expects one flat instruction per line' % lineno)
        if lane_re.match(code):
            raise AsmError('line %d: --pack mode assigns lanes automatically; remove lane prefix' % lineno)
        kind, res = parse_entry(code, lineno, win_pair=False)
        if kind == 'multi':
            for b in res:
                for e in b:
                    e['line'] = lineno
                flat.extend(b)
        else:
            for e in res:
                e['line'] = lineno
            flat.extend(res)
    if not flat:
        raise AsmError('empty program')
    for pos, e in enumerate(flat):
        e['_pos'] = pos
    starts = {0}
    for p in label_pos.values():
        if 0 <= p < len(flat):
            starts.add(p)
    for pos, e in enumerate(flat):
        if is_terminator(e) and pos + 1 < len(flat):
            starts.add(pos + 1)
    starts = sorted(starts)
    bundles = []
    start_bundle = {}
    for si, s in enumerate(starts):
        end = starts[si + 1] if si + 1 < len(starts) else len(flat)
        if end > s:
            start_bundle[s] = len(bundles)
            bundles.extend(schedule_block(flat[s:end], width))
    labels = {}
    for lbl, pos in label_pos.items():
        if pos >= len(flat):
            labels[lbl] = len(bundles)
        elif pos in start_bundle:
            labels[lbl] = start_bundle[pos]
        else:
            raise AsmError('internal: label %r landed mid-bundle' % lbl)
    return bundles, labels, bytes(data), data_labels, data_relocs


_WINPAIR_HANDLER_SYMBOL = '__vsa_winpair_handler'


def _legalize_win_pair(bundles, labels, no_calls=False):
    """Resolve compiler `jalwp` candidates and validate WIN companion bundles.

    Called only for VSA32-128 with the explicit win-pair option.  A `jalwp`
    becomes `jal r15,target$win | win 1` (moving any companions to the
    immediately preceding bundle) only when the target's paired-entry label
    exists; otherwise it falls back to a plain `jal` in its original bundle,
    exactly preserving the default layout and the old entry WIN.  All other
    WIN+companion bundles must be one of the two exact pairs, otherwise the
    assembler rejects them.  Any actual pair also requires the optional
    handler marker, so an old startup file cannot be linked by accident.
    """
    # Resolve standalone exact call candidates emitted by the compiler as
    # `jal r15,target | win 1`: retarget to target$win when marked, otherwise
    # drop WIN (fallback to the old entry, preserving the single JAL package).
    for entries in bundles:
        if len(entries) != 2:
            continue
        wins = [e for e in entries if e['cls'] == 'X' and e['mn'] == 'win']
        if len(wins) != 1:
            continue
        xw = wins[0]
        other = entries[0] if entries[1] is xw else entries[1]
        if (other['cls'] == 'B' and other['mn'] == 'jal' and
                other.get('guard', 0) == 0 and other.get('rd') == 15 and
                other.get('lane') in (None, 0) and xw.get('imm') == 1):
            tgt = other.get('target', '')
            if no_calls:
                if tgt.endswith('$win') and tgt[:-4] in labels:
                    other['target'] = tgt[:-4]
                entries.remove(xw)
            elif not (tgt.endswith('$win') and tgt in labels):
                if tgt + '$win' in labels:
                    other['target'] = tgt + '$win'
                else:
                    entries.remove(xw)

    old_n = len(bundles)
    new_bundles = []
    old_to_new = []
    for entries in bundles:
        entries = list(entries)
        cands = [e for e in entries if e.get('winpair')]
        if cands:
            cand = cands[0]
            target = cand.get('target', '')
            paired_entry = None
            if not no_calls:
                if target.endswith('$win') and target in labels:
                    paired_entry = target
                elif target + '$win' in labels:
                    paired_entry = target + '$win'
            if paired_entry is not None:
                companions = [e for e in entries if e is not cand]
                if len(cands) > 1:
                    raise AsmError('multiple jalwp candidates in one bundle')
                start = len(new_bundles)
                if companions:
                    for e in companions:
                        e['lane'] = None
                    new_bundles.append(companions)
                cand['target'] = paired_entry
                cand['winpair'] = False
                cand['lane'] = None
                new_bundles.append([cand, E('X', 'win', None, 0, imm=1)])
                old_to_new.append(start)
                continue
            # Conservative fallback: old entry, original bundle/layout.
            if (target.endswith('$win') and target[:-4] in labels):
                cand['target'] = target[:-4]
            for e in cands:
                e['winpair'] = False
        old_to_new.append(len(new_bundles))
        new_bundles.append(entries)
    old_to_new.append(len(new_bundles))
    labels = {k: old_to_new[v] for k, v in labels.items()}
    bundles = new_bundles

    paired_found = False
    for entries in bundles:
        wins = [e for e in entries if e['cls'] == 'X' and e['mn'] == 'win']
        if not wins or len(entries) == 1:
            continue
        if len(entries) != 2 or len(wins) != 1:
            raise AsmError('WIN+companion only allowed as exact call+win1 / '
                           'return r31+win-1 pair')
        xw = wins[0]
        other = entries[0] if entries[1] is xw else entries[1]
        if (other['cls'] != 'B' or other.get('guard', 0) != 0 or
                other.get('lane') not in (None, 0)):
            raise AsmError('WIN+companion only allowed as exact call+win1 / '
                           'return r31+win-1 pair (B0, no guard)')
        if (other['mn'] == 'jal' and other.get('rd') == 15 and
                xw.get('imm') == 1):
            tgt = other.get('target', '')
            if not (tgt.endswith('$win') and tgt in labels):
                raise AsmError('win-pair call must target a marked $win '
                               'entry: %r' % tgt)
            paired_found = True
        elif (other['mn'] == 'jalr' and other.get('rd') == 0 and
              other.get('rs1') == 31 and other.get('imm') == 0 and
              xw.get('imm') == -1):
            paired_found = True
        else:
            raise AsmError('WIN+companion only allowed as exact call+win1 / '
                           'return r31+win-1 pair')
    if paired_found and _WINPAIR_HANDLER_SYMBOL not in labels:
        raise AsmError('win-pair code requires compatible handler/startup '
                       'defining %s' % _WINPAIR_HANDLER_SYMBOL)
    return bundles, labels


def _parse_explicit(text, width=256, win_pair=False, win_pair_no_calls=False):
    """显式 bundle 源码：一行一个 bundle（'|' 分隔车道），支持数据段与重定位。"""
    cfg = width_cfg(width)
    def _lane_ok(s):
        m = re.match(r'^(B(\d)|P(\d)|X(\d))\s*:', s.strip(), re.I)
        if not m:
            return
        n = int(m.group(2) or m.group(3) or m.group(4))
        if m.group(1)[0].upper() == 'B' and n >= cfg['nb']:
            raise AsmError('lane %s is not available in VSA32-%d' %
                           (m.group(1).upper(), cfg['width']))
        if m.group(1)[0].upper() == 'P' and n >= cfg['np']:
            raise AsmError('lane %s is not available in VSA32-%d' %
                           (m.group(1).upper(), cfg['width']))
        if m.group(1)[0].upper() == 'X' and n >= cfg['nx']:
            raise AsmError('lane %s is not available in VSA32-%d' %
                           (m.group(1).upper(), cfg['width']))
    bundles = []
    labels = {}
    data = bytearray()
    data_labels = {}
    data_relocs = []
    in_data = False

    def flush(entry_strs, lineno):
        # 多 bundle 伪指令（la = auipc+addi，大 li = lui+addi）可与其它车道
        # 同处一行：第一条展开指令留在当前 bundle，后续展开指令另起新 bundle，
        # 其后的车道跟随到新 bundle（语义上等价于把伪指令插在中间）。
        cur = []
        for s in entry_strs:
            _lane_ok(s)
            kind, res = parse_entry(s, lineno, win_pair=win_pair)
            if kind == 'multi':
                for bi, b in enumerate(res):
                    for e in b:
                        e['line'] = lineno
                    if bi == 0:
                        cur.extend(b)
                    else:
                        bundles.append(cur)
                        cur = list(b)
            else:
                for e in res:
                    e['line'] = lineno
                cur.extend(res)
        bundles.append(cur)

    lines = text.splitlines()
    i = 0
    inblock = False
    block_entries = []
    while i < len(lines):
        raw = lines[i]
        i += 1
        code = _strip_asm_comment(raw)
        if not code:
            continue
        # labels (not inside block)
        while True:
            m = re.match(r'^([A-Za-z_.][A-Za-z0-9_.$]*)\s*:\s*(.*)$', code)
            if not m:
                break
            if m.group(1).upper() in ('B0', 'B1', 'B2', 'B3', 'P0', 'P1', 'X0', 'X1'):
                break
            if inblock:
                raise AsmError('line %d: label inside {} block' % i)
            lbl = m.group(1)
            if in_data:
                if lbl in data_labels:
                    raise AsmError('line %d: duplicate data label %r' % (i, lbl))
                data_labels[lbl] = len(data)
            else:
                if lbl in labels:
                    raise AsmError('line %d: duplicate label %r' % (i, lbl))
                labels[lbl] = len(bundles)
            code = m.group(2).strip()
        if not code:
            continue
        if code.startswith('.'):
            low = code.lower()
            if low.startswith('.bundle_pad'):
                if in_data or inblock:
                    raise AsmError('line %d: .bundle_pad only allowed between code bundles' % i)
                try:
                    n = int(code.split(None, 1)[1], 0)
                except (IndexError, ValueError):
                    raise AsmError('line %d: bad .bundle_pad count' % i)
                if n < 0:
                    raise AsmError('line %d: bad .bundle_pad count' % i)
                bundles.extend([] for _ in range(n))
                continue
            if low.startswith(('.section', '.pushsection')):
                sp = code.split(None, 1)
                rest = sp[1] if len(sp) > 1 else ''
                name = rest.split(',')[0].strip().strip('"').lower()
                if 'text' in name:
                    in_data = False
                elif any(k in name for k in ('.llvm_addrsig', '.note.gnu-stack',
                                              '.comment', '.attribute', '.debug',
                                              '.eh_frame', '.ident')):
                    pass  # toolchain metadata section: ignore its contents
                else:
                    in_data = True
                continue
            if low.startswith(('.data', '.rodata', '.bss', '.sdata', '.sbss')):
                in_data = True
                continue
            if low.startswith('.text'):
                in_data = False
                continue
            if in_data and _data_directive(code, data, data_relocs):
                continue
            continue  # 其他伪指令（LLVM 输出）忽略
        if in_data:
            raise AsmError('line %d: instruction inside data section' % i)
        if inblock:
            if code == '}':
                inblock = False
                flush(block_entries, i)
                block_entries = []
                continue
            block_entries.extend([e.strip() for e in code.split('|') if e.strip()])
            continue
        if code == '{':
            inblock = True
            block_entries = []
            continue
        if code.startswith('{') and code.endswith('}'):
            inner = code[1:-1].strip()
            flush([e.strip() for e in inner.split('|') if e.strip()], i)
            continue
        flush([e.strip() for e in code.split('|') if e.strip()], i)
    if inblock:
        raise AsmError('unterminated { block')
    if not bundles:
        raise AsmError('empty program')
    if win_pair:
        bundles, labels = _legalize_win_pair(
            bundles, labels, no_calls=win_pair_no_calls)
    else:
        # Default builds keep WIN exclusive.  Malformed WIN+companion shapes
        # remain assemblable (existing raw/negative tests expect a runtime
        # ILLEGAL trap), but the two exact win-pair shapes require --win-pair.
        for entries in bundles:
            if len(entries) != 2:
                continue
            wins = [e for e in entries if e['cls'] == 'X' and e['mn'] == 'win']
            if len(wins) != 1:
                continue
            xw = wins[0]
            other = entries[0] if entries[1] is xw else entries[1]
            if (other['cls'] == 'B' and other.get('guard', 0) == 0 and
                    other.get('lane') in (None, 0)):
                if (other['mn'] == 'jal' and other.get('rd') == 15 and
                        xw.get('imm') == 1):
                    raise AsmError('exact call+win pair requires --win-pair')
                if (other['mn'] == 'jalr' and other.get('rd') == 0 and
                        other.get('rs1') == 31 and other.get('imm') == 0 and
                        xw.get('imm') == -1):
                    raise AsmError('exact return+win pair requires --win-pair')

    return bundles, labels, bytes(data), data_labels, data_relocs


def _split_explicit_line(raw):
    """拆分显式源码行 -> (标签列表, 以 '|' 分隔的指令片段列表)。"""
    code = _strip_asm_comment(raw)
    labels = []
    while True:
        m = re.match(r'^([A-Za-z_.][A-Za-z0-9_.$]*)\s*:\s*(.*)$', code)
        if not m:
            break
        if m.group(1).upper() in ('B0', 'B1', 'B2', 'B3', 'P0', 'P1', 'X0', 'X1'):
            break
        labels.append(m.group(1))
        code = m.group(2).strip()
    if not code:
        return labels, []
    return labels, [s.strip() for s in code.split('|') if s.strip()]


def _relax_branch_line_explicit(raw, round_no, lineno):
    """显式 bundle 行的长条件分支改写：同一 bundle 的其它车道保留，分支车道
    改为反向短分支跳过新插入的无条件 J bundle，本地标签紧跟其后。
    不可改写时返回 None。"""
    labels, segs = _split_explicit_line(raw)
    if not segs:
        return None
    target = None
    far = None
    for idx, seg in enumerate(segs):
        m = re.match(r'^((?:B[0-3]|P[01]|X[01])\s*:\s*)?(.+)$', seg, re.I)
        prefix = m.group(1) or ''
        body = m.group(2).strip()
        if '?' in body:
            continue
        parts = body.split(None, 1)
        if not parts or parts[0].lower() not in _BR_INVERT:
            continue
        ops = [o.strip() for o in (parts[1] if len(parts) > 1 else '').split(',')]
        if len(ops) != 3:
            continue
        far = '.L__vsa_far_%d_%d' % (round_no, lineno)
        segs[idx] = '%s%s %s, %s, %s' % (prefix, _BR_INVERT[parts[0].lower()],
                                         ops[0], ops[1], far)
        target = ops[2]
        break
    if target is None:
        return None
    head = ''.join(l + ': ' for l in labels) + ' | '.join(segs)
    return [head, 'j %s' % target, far + ':']


_BR_INVERT = {'beq': 'bne', 'bne': 'beq', 'blt': 'bge', 'bge': 'blt',
              'bltu': 'bgeu', 'bgeu': 'bltu'}


def _find_far_branch_lines(bundles, laddr, base, bsz=BSZ):
    """返回条件分支偏移超出 B 型 ±4096 字节范围的行号集合。"""
    bad = set()
    for bi, entries in enumerate(bundles):
        pc_ = (base + bsz * bi) & MASK32
        for e in entries:
            if e['cls'] != 'B' or e['mn'] not in BR:
                continue
            tgt = e.get('target')
            if tgt not in laddr:
                raise AsmError('undefined label %r' % tgt)
            off = laddr[tgt] - pc_
            if off & 1 or not (-4096 <= off <= 4094):
                bad.add(e.get('line', 0))
    return bad


def _relax_branch_line(raw, round_no, lineno):
    """把远条件分支改写成：反向短分支跳过一条无条件 J（J 的范围 ±1MB）。
    返回替换后的源码行列表；不可改写时返回 None。"""
    code = _strip_asm_comment(raw)
    if not code or '?' in code:
        return None
    label = None
    m = re.match(r'^([A-Za-z_.][A-Za-z0-9_.$]*)\s*:\s*(.*)$', code)
    if m and m.group(1).upper() not in ('B0', 'B1', 'B2', 'B3', 'P0', 'P1', 'X0', 'X1'):
        label = m.group(1)
        code = m.group(2).strip()
    parts = code.split(None, 1)
    if not parts:
        return None
    mn = parts[0].lower()
    if mn not in _BR_INVERT:
        return None
    rest = parts[1] if len(parts) > 1 else ''
    ops = [o.strip() for o in rest.split(',')]
    if len(ops) != 3:
        return None
    rs1, rs2, target = ops
    far = '.L__vsa_far_%d_%d' % (round_no, lineno)
    out = []
    if label:
        out.append(label + ':')
    out.append('%s %s, %s, %s' % (_BR_INVERT[mn], rs1, rs2, far))
    out.append('j %s' % target)
    out.append(far + ':')
    return out


def _expand_asm_aliases(text):
    """Expand gas-style `.set alias, target` symbol aliases (C++ C1/C2 ctors)."""
    import re as _re
    aliases = {}
    kept = []
    for line in text.splitlines():
        m = _re.match(r'\s*\.set\s+([^,\s#]+)\s*,\s*([^\s#]+)', line)
        if m:
            aliases[m.group(1)] = m.group(2)
        else:
            kept.append(line)
    if not aliases:
        return text
    text = '\n'.join(kept)
    for a, b in aliases.items():
        pat = r'(?<![A-Za-z0-9_$.])' + _re.escape(a) + r'(?![A-Za-z0-9_$])'
        text = _re.sub(pat, b, text)
    return text


def assemble(text, base=BASE, pack=False, width=256, win_pair=None,
             win_pair_no_calls=False):
    text = _expand_asm_aliases(text)
    if win_pair is None:
        win_pair = (int(width) == 128 and not pack and
                    os.environ.get('VSA32_WIN_PAIR') != '0')
    cfg = width_cfg(width)
    bsz = cfg['bsz']
    if win_pair and (width != 128 or pack):
        raise AsmError('win-pair requires --width 128 explicit bundles')
    if win_pair_no_calls and not win_pair:
        raise AsmError('win-pair-no-calls requires --win-pair')
    # Long conditional branch relaxation: B-type offset is +-4096 bytes.
    # 128-bit mode has twice as many packages in the same byte range; relaxation
    # recomputes labels with bsz=16 (identical source rewrite, new label math).
    cur_text = text
    for round_no in range(4096):
        if pack:
            bundles, labels, data, data_labels, data_relocs = pack_source(cur_text, width)
        else:
            bundles, labels, data, data_labels, data_relocs = _parse_explicit(
                cur_text, width, win_pair=win_pair,
                win_pair_no_calls=win_pair_no_calls)
            if not bundles:
                raise AsmError('empty program')
        tmp_laddr = {k: (base + bsz * v) & MASK32 for k, v in labels.items()}
        code_len = len(bundles) * bsz
        for lbl, off in data_labels.items():
            if lbl in tmp_laddr:
                raise AsmError('label %r defined in both code and data' % lbl)
            tmp_laddr[lbl] = (base + code_len + off) & MASK32
        bad_lines = _find_far_branch_lines(bundles, tmp_laddr, base, bsz)
        if not bad_lines:
            break
        lines = cur_text.splitlines()
        new_lines = []
        changed = False
        for ln, raw in enumerate(lines, 1):
            if ln in bad_lines:
                if pack:
                    repl = _relax_branch_line(raw, round_no, ln)
                else:
                    repl = _relax_branch_line_explicit(raw, round_no, ln)
                if repl is None:
                    raise AsmError('line %d: branch out of B-type range and cannot relax (guarded branch or non-branch line)' % ln)
                new_lines.extend(repl)
                changed = True
            else:
                new_lines.append(raw)
        if not changed:
            raise AsmError('branch offset out of range at lines %r' % sorted(bad_lines))
        cur_text = '\n'.join(new_lines) + '\n'
    else:
        raise AsmError('branch relaxation did not converge')

    # ---- assign lanes
    for entries in bundles:
        usedB, usedP, usedX = set(), set(), set()
        ctrlB = memB = mulB = 0
        ctrlX = 0
        for e in entries:
            cls = e['cls']
            ln = e['lane']
            if cls != 'B' and e['guard'] != 0:
                raise AsmError('guard only allowed on B-lane instructions')
            if cls == 'B':
                if ln is None:
                    ln = next((k for k in range(cfg['nb']) if k not in usedB), None)
                    if ln is None:
                        raise AsmError('no free B lane in bundle (lines %r)' %
                                       [x.get('line', 0) for x in entries])
                else:
                    if not (0 <= ln < cfg['nb']):
                        raise AsmError('B lane index out of range')
                    if ln in usedB:
                        raise AsmError('B%d lane used twice in bundle' % ln)
                if is_ctrl_B(e):
                    ctrlB += 1
                    if ctrlB > 1:
                        raise AsmError('>1 control transfer in bundle')
                if is_mem_B(e):
                    memB += 1
                    if memB > 2:
                        raise AsmError('>2 memory ops in bundle')
                if is_mul_B(e):
                    mulB += 1
                    if mulB > 1:
                        raise AsmError('>1 M-group op in bundle')
                usedB.add(ln)
                e['lane'] = ln
            elif cls == 'P':
                if ln is None:
                    ln = next((k for k in range(cfg['np']) if k not in usedP), None)
                    if ln is None:
                        raise AsmError('no free P lane in bundle (lines %r)' %
                                       [x.get('line', 0) for x in entries])
                else:
                    if not (0 <= ln < cfg['np']) or ln in usedP:
                        raise AsmError('P lane bad/used twice')
                usedP.add(ln)
                e['lane'] = ln
            elif cls == 'X':
                if is_ctrl_X(e):
                    ctrlX += 1
                    if ctrlX > 1:
                        raise AsmError('>1 X control/system op in bundle')
                if ln is None:
                    ln = next((k for k in range(cfg['nx']) if k not in usedX), None)
                    if ln is None:
                        raise AsmError('no free X lane in bundle (lines %r)' %
                                       [x.get('line', 0) for x in entries])
                else:
                    if not (0 <= ln < cfg['nx']) or ln in usedX:
                        raise AsmError('X lane bad/used twice')
                usedX.add(ln)
                e['lane'] = ln
        # combo rule: SYS/ERET in X cannot coexist with B control transfer
        if any(e['cls'] == 'X' and e['mn'] in ('sys', 'eret') for e in entries) and ctrlB > 0:
            raise AsmError('SYS/ERET cannot share bundle with a control transfer')
        # v0.12: B-lane SYSTEM (CSR/ecall/ebreak/mret) must be alone in bundle
        if any(e['cls'] == 'B' and e['mn'] in SYS_B for e in entries) and len(entries) != 1:
            raise AsmError('SYSTEM (CSR/ecall/ebreak/mret) instruction must be alone in bundle')

    # ---- label addresses
    laddr = {k: (base + bsz * v) & MASK32 for k, v in labels.items()}
    code_len = len(bundles) * bsz
    for lbl, off in data_labels.items():
        if lbl in laddr:
            raise AsmError('label %r defined in both code and data' % lbl)
        laddr[lbl] = (base + code_len + off) & MASK32

    # ---- la 重定位：addi 用对应 auipc 所在包的地址
    reloc_pc = {}
    for bi, entries in enumerate(bundles):
        pc_ = (base + bsz * bi) & MASK32
        for e in entries:
            r = e.get('reloc')
            if r and r[0] == 'hi':
                reloc_pc[r[1]] = pc_
    # ---- auipc_hi/addi_lo 配对：lo 用同一 rd 最近一条 hi 所在包的地址
    # （两条分处不同包，可能被独立调度到不同位置；RAW/WAW 保证配对唯一）
    hi_pc = {}
    for bi, entries in enumerate(bundles):
        pc_ = (base + bsz * bi) & MASK32
        for e in entries:
            r = e.get('reloc')
            if not r:
                continue
            if r[0] == 'hi_sym':
                hi_pc[(r[1], e.get('rd', 0))] = pc_
            elif r[0] == 'lo_sym':
                key = (r[1], e.get('rd', 0))
                if key in hi_pc:
                    e['_hi_pc'] = hi_pc[key]

    # ---- 数据段符号重定位：此时代码标签与数据标签地址都已确定
    if data_relocs:
        dbuf = bytearray(data)
        for off, width, items in data_relocs:
            val = _eval_data_expr(items, laddr) & ((1 << (8 * width)) - 1)
            dbuf[off:off + width] = val.to_bytes(width, 'little')
        data = bytes(dbuf)

    # ---- encode
    out = bytearray()
    listing = []
    for bi, entries in enumerate(bundles):
        pc = (base + bsz * bi) & MASK32
        bint = 0
        lstr = []
        for e in entries:
            cls = e['cls']
            ln = e['lane']
            if cls == 'B':
                word = encode_B(e, pc, laddr, reloc_pc, bsz)
                guard = e['guard'] & 0xF
                bint |= ((guard << 32) | word) << (36 * ln)
                lstr.append('B%d=%08x%s' % (ln, word, ('?%x' % guard) if guard else ''))
            elif cls == 'P':
                body = encode_P(e)
                bint |= (body & ((1 << 28) - 1)) << (cfg['p_off'] + 28 * ln)
                lstr.append('P%d=%07x' % (ln, body))
            elif cls == 'X':
                body = encode_X(e)
                bint |= (body & ((1 << 20) - 1)) << (cfg['x_off'] + 20 * ln)
                lstr.append('X%d=%05x' % (ln, body))
        out += bint.to_bytes(bsz, 'little')
        listing.append('%08x: %s' % (pc, ' '.join(lstr)))
    out += data
    return bytes(out), laddr, listing, bundles


def label_addr(tok, laddr):
    tok = tok.strip()
    if tok not in laddr:
        raise AsmError('undefined label %r' % tok)
    return laddr[tok]


def encode_B(e, pc, laddr, reloc_pc=None, bsz=BSZ):
    mn = e['mn']
    rd = e.get('rd', 0)
    rs1 = e.get('rs1', 0)
    rs2 = e.get('rs2', 0)
    if mn in ('csrrw', 'csrrs', 'csrrc'):
        f3 = {'csrrw': 1, 'csrrs': 2, 'csrrc': 3}[mn]
        return enc_i(e['csr'], rs1, f3, rd, 0x73)
    if mn in ('csrrwi', 'csrrsi', 'csrrci'):
        f3 = {'csrrwi': 5, 'csrrsi': 6, 'csrrci': 7}[mn]
        return enc_i(e['csr'], e['zimm'], f3, rd, 0x73)
    if mn in ('ecall', 'ebreak', 'mret'):
        return e['word']
    if mn in R3:
        f3, f7 = R3[mn]
        return enc_r(f7, rs2, rs1, f3, rd, 0x01)
    if mn in I2:
        imm = e['imm']
        if isinstance(imm, tuple) and imm[0] == 'la_lo':
            target = label_addr(imm[1], laddr)
            r = e.get('reloc')
            if r is not None and reloc_pc is not None and r[1] in reloc_pc:
                pc_auipc = reloc_pc[r[1]]
            else:
                pc_auipc = pc - bsz
            delta = target - pc_auipc
            hi = (delta + 0x800) >> 12
            lo = delta - (hi << 12)
            if not (-2048 <= lo <= 2047):
                raise AsmError('la lo out of range')
            return enc_i(lo & 0xFFF, rs1, I2['addi'], rd, 0x02)
        if imm < -2048 or imm > 2047:
            raise AsmError('line %d: imm out of range' % e['line'])
        return enc_i(imm, rs1, I2[mn], rd, 0x02)
    if mn in SH:
        f3, f7 = SH[mn]
        imm = (f7 << 5) | (e['imm'] & 31)
        return enc_i(imm, rs1, f3, rd, 0x02)
    if mn == 'lui':
        imm = e['imm']
        if not isinstance(imm, int) or not (0 <= imm <= 0xFFFFF):
            raise AsmError('bad lui imm')
        return enc_u(imm, rd, 0x08)
    if mn == 'auipc':
        imm = e['imm']
        if isinstance(imm, tuple):
            kind, lbl = imm
            target = label_addr(lbl, laddr)
            delta = target - pc
            hi = (delta + 0x800) >> 12
            if kind == 'la_hi':
                return enc_u(hi & 0xFFFFF, rd, 0x09)
            raise AsmError('bad auipc reloc')
        if not (0 <= imm <= 0xFFFFF):
            raise AsmError('bad auipc imm')
        return enc_u(imm, rd, 0x09)
    if mn == 'auipc_hi':
        target = label_addr(e['imm'][1], laddr)
        delta = target - pc
        hi = (delta + 0x800) >> 12
        return enc_u(hi & 0xFFFFF, rd, 0x09)
    if mn == 'addi_lo':
        target = label_addr(e['imm'][1], laddr)
        pc_auipc = e.get('_hi_pc', pc - bsz)
        delta = target - pc_auipc
        hi = (delta + 0x800) >> 12
        lo = delta - (hi << 12)
        if not (-2048 <= lo <= 2047):
            raise AsmError('la lo out of range')
        return enc_i(lo & 0xFFF, rs1, I2['addi'], rd, 0x02)
    if mn in LOAD:
        return enc_i(e['imm'], rs1, LOAD[mn], rd, 0x03)
    if mn in STORE:
        return enc_s(e['imm'], rs2, rs1, STORE[mn], 0x04)
    if mn in BR:
        target = label_addr(e['target'], laddr)
        off = target - pc
        if bsz == 16 and (target & 15):
            raise AsmError('branch target not 16B aligned: 0x%x' % target)
        if off & 1 or not (-4096 <= off <= 4094):
            raise AsmError('branch offset out of range/odd: %d' % off)
        return enc_b(off, rs2, rs1, BR[mn], 0x05)
    if mn == 'jal':
        target = label_addr(e['target'], laddr)
        off = target - pc
        if bsz == 16 and (target & 15):
            raise AsmError('jal target not 16B aligned: 0x%x' % target)
        if off & 1 or not (-1048576 <= off <= 1048574):
            raise AsmError('jal offset out of range: %d' % off)
        return enc_j(off, rd, 0x06)
    if mn == 'jalr':
        return enc_i(e['imm'], rs1, 0, rd, 0x07)
    if mn == 'call':
        target = label_addr(e['target'], laddr)
        off = target - pc
        if bsz == 16 and (target & 15):
            raise AsmError('call target not 16B aligned: 0x%x' % target)
        if off & 1 or not (-1048576 <= off <= 1048574):
            raise AsmError('call offset out of range: %d' % off)
        return enc_j(off, 0, 0x0B)
    if mn == 'callr':
        return enc_i(e['imm'], e['rs1'], 1, 0, 0x2B)
    if mn == 'ret':
        return 0x0000003B
    if mn == 'addi' and isinstance(e.get('imm'), tuple):
        kind, lbl = e['imm']
        if kind == 'la_lo':
            target = label_addr(lbl, laddr)
            pc_auipc = pc - bsz
            delta = target - pc_auipc
            hi = (delta + 0x800) >> 12
            lo = delta - (hi << 12)
            if not (-2048 <= lo <= 2047):
                raise AsmError('la lo out of range')
            return enc_i(lo & 0xFFF, rs1, I2['addi'], rd, 0x02)
    raise AsmError('cannot encode B instruction %r' % mn)


def encode_P(e):
    mn = e['mn']
    if mn == 'pcmp.r':
        return (1 << 24) | (e['cond'] << 21) | (e['pd'] << 18) | (e['rs1'] << 13) | (e['rs2'] << 8)
    if mn == 'pcmp.i':
        return (2 << 24) | (e['cond'] << 21) | (e['pd'] << 18) | (e['rs1'] << 13) | ((e['imm'] & 0xFFF) << 1)
    if mn in POPOP:
        return (3 << 24) | (POPOP[mn] << 21) | (e['pd'] << 18) | (e['ps1'] << 15) | (e['ps2'] << 12)
    if mn == 'psel':
        return (4 << 24) | (e['pd'] << 21) | ((e['inv'] & 1) << 20) | (e['rs1'] << 15) | (e['rs2'] << 10) | (e['rd'] << 5)
    raise AsmError('cannot encode P instruction %r' % mn)


def encode_X(e):
    mn = e['mn']
    if mn == 'win':
        return (1 << 16) | ((e['imm'] & 0xFFF) << 4)
    if mn == 'wait':
        return (2 << 16) | (e['mask'] & 0xF)
    if mn == 'sys':
        return (3 << 16) | (e['code'] & 0xFFF)
    if mn == 'eret':
        return (4 << 16)
    if mn == 'srrd':
        return (5 << 16) | (e['rd'] << 11) | ((e['sreg'] & 0xFF) << 3)
    if mn == 'srwr':
        return (6 << 16) | (e['rs1'] << 11) | ((e['sreg'] & 0xFF) << 3)
    if mn == 'mova':
        return (7 << 16) | (e['rd'] << 11) | ((e['area'] & 31) << 6) | ((e['sx'] & 1) << 5)
    if mn == 'pfstrm':
        return (8 << 16) | (e['area'] & 31)
    if mn == 'pfend':
        return (9 << 16) | (e['area'] & 31)
    if mn == 'rot':
        return (0xA << 16) | (e['flags'] & 0xF)
    if mn == 'bap':
        return (0xB << 16) | (e['rs1'] << 11)
    if mn == 'eap':
        return (0xC << 16)
    if mn == 'setrot':
        nbase = e['nbase']; nsize = e['nsize']; ncur = e['ncur']
        pbase = e['pbase']; psize = e['psize']; pcur = e['pcur']
        if nbase not in (0, 8):
            raise AsmError('setrot: nbase must be 0 or 8')
        if nsize not in (0, 8, 16) or (nsize > 0 and nbase + nsize > 16):
            raise AsmError('setrot: invalid nsize/base')
        if not (0 <= ncur <= 15) or (ncur >= nsize if nsize else ncur != 0):
            raise AsmError('setrot: invalid ncur')
        if pbase not in (0, 8, 16, 24):
            raise AsmError('setrot: invalid pbase')
        if psize not in (0, 8, 16, 32) or (psize > 0 and pbase + psize > 32):
            raise AsmError('setrot: invalid psize/base')
        if not (0 <= pcur <= 31) or (pcur >= psize if psize else pcur != 0):
            raise AsmError('setrot: invalid pcur')
        nsc = {0: 0, 8: 1, 16: 2}[nsize]
        psc = {0: 0, 8: 1, 16: 2, 32: 3}[psize]
        pbc = pbase // 8
        return ((0xD << 16) | ((pcur & 31) << 11) | ((psc & 3) << 9) |
                ((pbc & 3) << 7) | ((ncur & 15) << 3) | ((nsc & 3) << 1) |
                (1 if nbase == 8 else 0))
    raise AsmError('cannot encode X instruction %r' % mn)


# ---------------------------------------------------------------- simulator

class Trap(Exception):
    """Synchronous trap.  rv=True 表示 RISC-V 语义（走 mtvec/mepc/mcause），
    否则走 v0.11 的旧 TRAPVEC/ECause 路径（TRAPVEC=0 时按旧行为停机）。"""
    def __init__(self, cause, info=0, rv=False, rvcode=None, rvtval=None,
                 winpair_tgt=0):
        self.cause = cause
        self.info = info
        self.rv = rv
        self.rvcode = cause if rvcode is None else rvcode
        self.rvtval = info if rvtval is None else rvtval
        # 128 opt-in window-pair ABI: target of the cancelled JAL/JALR for a
        # paired WIN trap (0 for standalone WIN or non-paired traps).
        self.winpair_tgt = winpair_tgt & MASK32


class Halt(Exception):
    def __init__(self, code):
        self.code = code


class Stream:
    __slots__ = ('fifo', 'active', 'done', 'err', 'base', 'stride', 'count', 'nxt', 'ctrl')

    def __init__(self):
        self.fifo = []
        self.active = False
        self.done = True
        self.err = False
        self.base = 0
        self.stride = 0
        self.count = 0
        self.nxt = 0
        self.ctrl = 2

    def clone(self):
        s = Stream()
        s.fifo = list(self.fifo)
        s.active, s.done, s.err = self.active, self.done, self.err
        s.base, s.stride, s.count, s.nxt, s.ctrl = self.base, self.stride, self.count, self.nxt, self.ctrl
        return s


class State:
    def __init__(self):
        self.g = [0] * 8
        self.shared = [[0] * 8 for _ in range(9)]
        self.locals = [[0] * 16 for _ in range(8)]
        self.cw = 0
        self.pbank = [0] * 8
        self.sreg = [0] * 256
        self.streams = [Stream() for _ in range(APB_AREAS)]
        self.pc = 0
        # v0.11 programmable AAU microprogram engine state
        self.aau_on = False
        self.aau_done = True
        self.aau_err = False
        self.aau_start = 0
        self.aau_pc = 0
        self.aau_reg = [0] * 8
        self.aau_pf_active = False
        self.aau_pf_area = 0
        self.aau_pf_rem = 0
        self.aau_pf_addr = 0
        self.aau_pf_stride = 0
        self.aau_pf_ctrl = 0
        # v0.12/v0.13: CSR 文件、CLINT/UART 状态
        self.csr = [0] * N_CSR
        self.time_off = 0
        self.mtimecmp = MASK64  # 复位后无定时器挂起
        self.msip = 0
        self.uart = [0] * 8
        # opt-in window-pair ABI: cancelled JAL/JALR target latched on a paired
        # WIN trap, read through CSR winpair_tgt (0xCC0); 0 for standalone WIN.
        self.winpair_tgt = 0

    def clone(self):
        s = State()
        s.g = self.g[:]
        s.shared = [r[:] for r in self.shared]
        s.locals = [r[:] for r in self.locals]
        s.cw = self.cw
        s.pbank = self.pbank[:]
        s.sreg = self.sreg[:]
        s.streams = [x.clone() for x in self.streams]
        s.pc = self.pc
        s.aau_on = self.aau_on
        s.aau_done = self.aau_done
        s.aau_err = self.aau_err
        s.aau_start = self.aau_start
        s.aau_pc = self.aau_pc
        s.aau_reg = self.aau_reg[:]
        s.aau_pf_active = self.aau_pf_active
        s.aau_pf_area = self.aau_pf_area
        s.aau_pf_rem = self.aau_pf_rem
        s.aau_pf_addr = self.aau_pf_addr
        s.aau_pf_stride = self.aau_pf_stride
        s.aau_pf_ctrl = self.aau_pf_ctrl
        s.csr = self.csr[:]
        s.time_off = self.time_off
        s.mtimecmp = self.mtimecmp
        s.msip = self.msip
        s.uart = self.uart[:]
        s.winpair_tgt = self.winpair_tgt
        return s

    def _lslot(self, k):
        """local slot for logical l_k, with optional rotation (v0.15: invalid
        configuration falls back to identity / rotation disabled)."""
        if rot_num_valid(self.sreg):
            return self.sreg[8] + ((k + self.sreg[10]) % self.sreg[9])
        return k

    def _pbit(self, p):
        """physical predicate bit for logical predicate p (1..7)."""
        if rot_pred_valid(self.sreg):
            return self.sreg[11] + ((p - 1 + self.sreg[13]) % self.sreg[12])
        return p - 1

    # logical register access (0..31)
    def gpr(self, i):
        if i == 0:
            return 0
        if i < 8:
            return self.g[i]
        if i < 16:
            return self.shared[self.cw + 1][i - 8]
        if i < 24:
            return self.locals[self.cw][self._lslot(i - 16)]
        return self.shared[self.cw][i - 24]

    def setgpr(self, i, v):
        if i == 0:
            return
        v &= MASK32
        if i < 8:
            self.g[i] = v
        elif i < 16:
            self.shared[self.cw + 1][i - 8] = v
        elif i < 24:
            self.locals[self.cw][self._lslot(i - 16)] = v
        else:
            self.shared[self.cw][i - 24] = v

    def pred(self, p):
        if p == 0:
            return 1
        return (self.pbank[self.cw] >> self._pbit(p)) & 1

    def setpred(self, p, v):
        if p == 0:
            return
        bit = self._pbit(p)
        if v:
            self.pbank[self.cw] |= (1 << bit)
        else:
            self.pbank[self.cw] &= ~(1 << bit)


# ============================================================================
# Optional timing / pipeline / branch-prediction model (--timing).
# Disabled by default: cycles stay 1 per bundle (legacy behaviour).
# ============================================================================

# Per-benchmark branch-accuracy calibration targets taken from the
# R1322IAe-9 dual-issue core report (direction / target accuracies).
BRANCH_PROFILES = {
    'generic':    {'bcc_dir': 0.9167, 'ret_dir': 0.8815, 'ret_tgt': 0.7514,
                   'ind_dir': 0.9014, 'ind_tgt': 0.5979},
    'coremark':   {'bcc_dir': 0.8847, 'ret_dir': 0.9506, 'ret_tgt': 0.7174,
                   'ind_dir': 0.9910, 'ind_tgt': 0.9819},
    'microbench': {'bcc_dir': 0.9010, 'ret_dir': 0.9416, 'ret_tgt': 0.7952,
                   'ind_dir': 0.9989, 'ind_tgt': 0.2405},
    'dhrystone':  {'bcc_dir': 0.9644, 'ret_dir': 0.7524, 'ret_tgt': 0.7417,
                   'ind_dir': 0.7143, 'ind_tgt': 0.5714},
}

TIMING_PROFILES = {
    # name: (if_latency, load_latency, store_latency)
    'sram': (1, 1, 1),        # on-chip SRAM, synchronous 1-cycle read
    'ysyx': (1, 48, 36),      # I-side hit; D-side PSRAM read/write (RTL-derived)
    'psram': (48, 48, 36),    # uncached code+data in PSRAM
    'flash': (140, 48, 36),   # XIP flash code + PSRAM data
}


def default_timing_cfg():
    return {
        'enabled': False, 'pipe': 5, 'resolve': 'ex', 'profile': 'ysyx',
        'if_lat': 1, 'load_lat': 48, 'store_lat': 36,
        'mul_lat': 19, 'div_lat': 35, 'pf_lat': 48,
        'pf_port': 'shared', 'pf_serial': 0, 'pipe_fill': 0, 'wb_ports': 0,
        'branch_model': 'real', 'branch_profile': 'generic', 'lc_entries': 4,
    }


def _sat2(x, up):
    if up:
        return x + 1 if x < 3 else x
    return x - 1 if x > 0 else x


class BranchPredictor:
    '''Deterministic predictor modelled after the R1322IAe dual-issue core:
    tournament (gshare/local/static) + BTB + RAS + IBTB + loop counter.'''

    __slots__ = ('mode', 'lc_n', 'lc_idx_bits', 'btb_valid', 'btb_tag', 'btb_tgt',
                 'btb_static', 'btb_ret', 'btb_jal', 'ibtb_valid', 'ibtb_tag',
                 'ibtb_tgt', 'ras', 'ras_ptr', 'ghr', 'gsh', 'lht', 'locpht',
                 'sel', 'selvalid', 'lc_valid', 'lc_tag', 'lc_trip', 'lc_cnt',
                 'lc_conf', 'stats', 'cal', 'profile')

    def __init__(self, mode='real', lc_entries=4, profile='generic'):
        self.mode = mode
        self.profile = profile if profile in BRANCH_PROFILES else 'generic'
        self.cal = {'bcc': [0, 0, 0], 'ret': [0, 0, 0], 'ind': [0, 0, 0]}
        n = int(lc_entries)
        if n < 0 or (n & (n - 1)) != 0:
            n = 4
        if n > 8:
            n = 8
        self.lc_n = n
        self.lc_idx_bits = (n.bit_length() - 1) if n else 0
        self.btb_valid = [0] * 128
        self.btb_tag = [0] * 128
        self.btb_tgt = [0] * 128
        self.btb_static = [0] * 128
        self.btb_ret = [0] * 128
        self.btb_jal = [0] * 128
        self.ibtb_valid = [0] * 16
        self.ibtb_tag = [0] * 16
        self.ibtb_tgt = [0] * 16
        self.ras = [0] * 16
        self.ras_ptr = 0
        self.ghr = 0
        self.gsh = [1] * 256
        self.lht = [0] * 64
        self.locpht = [1] * 64
        self.sel = [1] * 256
        self.selvalid = [0] * 256
        self.lc_valid = [0] * n
        self.lc_tag = [0] * n
        self.lc_trip = [0] * n
        self.lc_cnt = [0] * n
        self.lc_conf = [0] * n
        self.stats = {
            'bcc_n': 0, 'bcc_dir': 0, 'bcc_tgt': 0, 'bcc_tot': 0,
            'jal_n': 0, 'jal_dir': 0, 'jal_tgt': 0, 'jal_tot': 0,
            'ret_n': 0, 'ret_dir': 0, 'ret_tgt': 0, 'ret_tot': 0,
            'ind_n': 0, 'ind_dir': 0, 'ind_tgt': 0, 'ind_tot': 0,
            'mispred': 0, 'flush_cycles': 0,
            'lc_lookup': 0, 'lc_hit': 0, 'lc_used': 0, 'lc_used_ok': 0,
            'lc_upd': 0,
        }

    # ---- loop counter (mirrors loop_counter.scala; idx/tag adapted to 16B bundles)
    def _lc_idx_tag(self, ipc):
        # VSA32 bundles are 16B/32B aligned; mix bundle PC bits with the lane
        # index (ipc = bundle_pc + 4*lane) so all 4 entries are usable.
        n = self.lc_n
        idx = ((ipc >> 4) ^ (ipc >> 2)) & (n - 1)
        tag = (ipc >> 5) & 0xFFFF
        return idx, tag

    def lc_lookup(self, ipc):
        if self.lc_n == 0:
            return 0, 0
        i, tag = self._lc_idx_tag(ipc)
        hit = (self.lc_valid[i] and self.lc_tag[i] == tag and
               self.lc_conf[i] == 3)
        taken = (self.lc_cnt[i] < self.lc_trip[i]) if hit else 0
        return (1 if hit else 0), (1 if taken else 0)

    def lc_update(self, ipc, taken):
        if self.lc_n == 0:
            return
        i, tag = self._lc_idx_tag(ipc)
        hit = self.lc_valid[i] and self.lc_tag[i] == tag
        if not hit:
            self.lc_valid[i] = 1
            self.lc_tag[i] = tag
            self.lc_trip[i] = 0
            self.lc_conf[i] = 0
        if taken:
            self.lc_cnt[i] = ((self.lc_cnt[i] + 1) if hit else 1) & 0xFF
        else:
            meas = self.lc_cnt[i] if hit else 0
            if hit and self.lc_conf[i] != 0 and meas == self.lc_trip[i]:
                if self.lc_conf[i] < 3:
                    self.lc_conf[i] += 1
            else:
                self.lc_trip[i] = meas
                self.lc_conf[i] = 1
            self.lc_cnt[i] = 0
        self.stats['lc_upd'] += 1

    def _btb_update(self, ipc, taken, target, static, is_ret, is_jal):
        i = (ipc >> 2) & 127
        same = self.btb_valid[i] and self.btb_tag[i] == ipc
        if same or taken:
            if taken:
                self.btb_tgt[i] = target & MASK32
            self.btb_static[i] = 1 if static else 0
            self.btb_ret[i] = 1 if is_ret else 0
            self.btb_jal[i] = 1 if is_jal else 0
            self.btb_valid[i] = 1
            self.btb_tag[i] = ipc

    def _ras_push(self, v):
        if self.ras_ptr < 16:
            self.ras[self.ras_ptr] = v & MASK32
            self.ras_ptr += 1

    def predict(self, pc, kind, ipc, imm, rd, rs1, bsz, align_mask,
                ret_hint=0):
        bi = (ipc >> 2) & 127
        bhit = 1 if (self.btb_valid[bi] and self.btb_tag[bi] == ipc) else 0
        b_tgt = self.btb_tgt[bi] if bhit else 0
        b_static = self.btb_static[bi] if bhit else 0
        b_ret = self.btb_ret[bi] if bhit else 0
        b_jal = self.btb_jal[bi] if bhit else 0
        ibi = (ipc >> 2) & 15
        ihit = 1 if (self.ibtb_valid[ibi] and self.ibtb_tag[ibi] == ipc) else 0
        itgt = self.ibtb_tgt[ibi] if ihit else 0
        ras_valid = 1 if (self.ras_ptr > 0 and self.mode != 'static') else 0
        ras_top = self.ras[self.ras_ptr - 1] if ras_valid else 0
        seq = (pc + bsz) & MASK32
        info = {
            'kind': kind, 'ipc': ipc, 'imm': imm, 'rd': rd, 'rs1': rs1,
            'pc': pc, 'bsz': bsz, 'bhit': bhit, 'b_tgt': b_tgt,
            'b_ret': b_ret, 'b_jal': b_jal, 'ihit': ihit, 'itgt': itgt,
            'ras_valid': ras_valid, 'ras_top': ras_top,
            'pred_taken': 0, 'pred_target': 0, 'pred_next': seq,
            'gsh_idx': 0, 'loc_hist': 0, 'gsh_pred': 0, 'loc_pred': 0,
            'static_pred': b_static, 'lc_hit': 0, 'lc_taken': 0,
            'dir_taken': 0, 'idu_fallback': 0, 'is_ret': 0,
        }
        if kind == 'bcc':
            lc_hit, lc_taken = self.lc_lookup(ipc) if self.mode != 'static' else (0, 0)
            info['lc_hit'] = lc_hit
            info['lc_taken'] = lc_taken
            if lc_hit:
                self.stats['lc_lookup'] += 1
                self.stats['lc_hit'] += 1
            gsh_idx = ((ipc >> 2) & 0xFF) ^ self.ghr
            gsh_pred = (self.gsh[gsh_idx] >> 1) & 1
            lht_i = (ipc >> 2) & 63
            lhist = self.lht[lht_i]
            loc_idx = lht_i ^ (lhist & 63)
            loc_pred = (self.locpht[loc_idx] >> 1) & 1
            s_i = (ipc >> 2) & 255
            if self.mode == 'static' or not self.selvalid[s_i]:
                d = b_static
            elif (self.sel[s_i] >> 1) & 1:
                d = gsh_pred
            else:
                d = loc_pred
            dir_taken = 1 if (lc_taken if lc_hit else d) else 0
            info['gsh_idx'] = gsh_idx
            info['loc_hist'] = lhist
            info['gsh_pred'] = gsh_pred
            info['loc_pred'] = loc_pred
            info['dir_taken'] = dir_taken
            if bhit and dir_taken:
                info['pred_taken'] = 1
                info['pred_target'] = b_tgt
                info['pred_next'] = b_tgt & MASK32
            elif (not lc_hit) and (dir_taken or imm < 0):
                # IDU BTFN fallback: direct target pc+imm
                info['pred_taken'] = 1
                info['pred_target'] = ((pc + imm) & MASK32) & align_mask
                info['pred_next'] = info['pred_target']
                info['idu_fallback'] = 1
            return info
        if kind == 'jal':
            if bhit and b_jal:
                tgt = b_tgt
            else:
                tgt = ((pc + imm) & MASK32) & align_mask
            info['pred_taken'] = 1
            info['pred_target'] = tgt
            info['pred_next'] = tgt & MASK32
            return info
        # jalr: only the valid paired return (jalr r0,r31,0 | win -1) is passed
        # as ret_hint by the caller; an arbitrary r31 jalr stays indirect.
        is_ret = 1 if (ret_hint or (rd == 0 and rs1 == 15 and imm == 0)) else 0
        info['is_ret'] = is_ret
        fetch_taken = 1 if (ihit or (bhit and b_ret and ras_valid)) else 0
        if ihit:
            tgt = itgt
        elif bhit and b_ret:
            tgt = ras_top if ras_valid else 0
        elif bhit:
            tgt = b_tgt
        else:
            tgt = 0
        if fetch_taken:
            info['pred_taken'] = 1
            info['pred_target'] = tgt & MASK32
            info['pred_next'] = tgt & MASK32
        return info

    def update(self, info, actual_taken, actual_target, actual_nextpc):
        kind = info['kind']
        ipc = info['ipc']
        imm = info['imm']
        rd = info['rd']
        rs1 = info['rs1']
        at = 1 if actual_taken else 0
        if kind == 'bcc':
            gsh_idx = info['gsh_idx']
            gsh_pred = info['gsh_pred']
            loc_pred = info['loc_pred']
            if self.mode != 'static':
                self.gsh[gsh_idx] = _sat2(self.gsh[gsh_idx], at)
                lht_i = (ipc >> 2) & 63
                loc_idx = lht_i ^ (info['loc_hist'] & 63)
                self.locpht[loc_idx] = _sat2(self.locpht[loc_idx], at)
                self.lht[lht_i] = ((info['loc_hist'] << 1) | at) & 0xFF
                s_i = (ipc >> 2) & 255
                if not self.selvalid[s_i]:
                    self.selvalid[s_i] = 1
                    if gsh_pred == at and loc_pred != at:
                        self.sel[s_i] = 3
                    elif loc_pred == at and gsh_pred != at:
                        self.sel[s_i] = 0
                    else:
                        self.sel[s_i] = 1
                elif gsh_pred != loc_pred:
                    if gsh_pred == at:
                        self.sel[s_i] = _sat2(self.sel[s_i], 1)
                    elif loc_pred == at:
                        self.sel[s_i] = _sat2(self.sel[s_i], 0)
                self.ghr = ((self.ghr << 1) | at) & 0xFF
                if imm < 0:
                    self.lc_update(ipc, at)
            self._btb_update(ipc, at, actual_target, imm < 0, 0, 0)
            return
        if kind == 'jal':
            if self.mode != 'static' and rd == 15:
                self._ras_push((info['pc'] + info['bsz']) & MASK32)
            self._btb_update(ipc, 1, actual_target, 1, 0, 1)
            return
        # jalr
        is_ret = info.get('is_ret', 0)
        if self.mode != 'static':
            if is_ret:
                if self.ras_ptr > 0:
                    self.ras_ptr -= 1
            elif rd == 15:
                self._ras_push((info['pc'] + info['bsz']) & MASK32)
        if not is_ret:
            ibi = (ipc >> 2) & 15
            self.ibtb_valid[ibi] = 1
            self.ibtb_tag[ibi] = ipc
            self.ibtb_tgt[ibi] = actual_target & MASK32
        if is_ret:
            self._btb_update(ipc, 1, actual_target, 0, 1, 0)

    def finish(self, info, actual_taken, actual_target, actual_nextpc, resolve_idx):
        st = self.stats
        at = 1 if actual_taken else 0
        pt = info['pred_taken']
        dir_ok = 1 if pt == at else 0
        tgt_err = 1 if (dir_ok and at and info['pred_target'] != (actual_target & MASK32)) else 0
        tot_ok = 1 if (dir_ok and not tgt_err) else 0
        kind = info['kind']
        tgt_ok = 1 - tgt_err
        if self.mode == 'calibrated' and kind != 'jal':
            # Two-way deterministic rate calibration: when the natural predictor
            # is below the reference rate we oracle-correct a deterministic
            # subset; when above we inject errors.  The running correct count
            # equals floor(n * target) exactly, for every control-flow class.
            if kind == 'bcc':
                key = 'bcc'
                dir_t = BRANCH_PROFILES[self.profile]['bcc_dir']
                tgt_t = 1.0
            elif info.get('is_ret', 0):
                key = 'ret'
                dir_t = BRANCH_PROFILES[self.profile]['ret_dir']
                tgt_t = BRANCH_PROFILES[self.profile]['ret_tgt']
            else:
                key = 'ind'
                dir_t = BRANCH_PROFILES[self.profile]['ind_dir']
                tgt_t = BRANCH_PROFILES[self.profile]['ind_tgt']
            cal = self.cal[key]
            cal[0] += 1
            n = cal[0]
            want_dir = int(n * dir_t + 1e-9)
            if dir_ok:
                if cal[1] + 1 > want_dir:
                    dir_ok = 0          # too many correct: inject direction error
                    tgt_ok = 1          # target errors only count when dir right
            elif cal[1] + 1 <= want_dir:
                dir_ok = 1              # too few correct: oracle-correct direction
                tgt_ok = 1
            want_tgt = int(n * tgt_t + 1e-9)
            if dir_ok and at:
                if tgt_ok:
                    if cal[2] + 1 > want_tgt:
                        tgt_ok = 0      # inject target error
                elif cal[2] + 1 <= want_tgt:
                    tgt_ok = 1          # oracle-correct target
            cal[1] += dir_ok
            cal[2] += tgt_ok
            tot_ok = 1 if (dir_ok and tgt_ok) else 0
        if kind == 'bcc':
            st['bcc_n'] += 1
            st['bcc_dir'] += dir_ok
            st['bcc_tgt'] += tgt_ok
            st['bcc_tot'] += tot_ok
            if info['lc_hit']:
                st['lc_used'] += 1
                st['lc_used_ok'] += 1 if info['lc_taken'] == at else 0
        elif kind == 'jal':
            st['jal_n'] += 1
            st['jal_dir'] += dir_ok
            st['jal_tgt'] += tgt_ok
            st['jal_tot'] += tot_ok
        else:
            pre = 'ret' if info.get('is_ret', 0) else 'ind'
            st[pre + '_n'] += 1
            st[pre + '_dir'] += dir_ok
            st[pre + '_tgt'] += tgt_ok
            st[pre + '_tot'] += tot_ok
        if not tot_ok:
            st['mispred'] += 1
            st['flush_cycles'] += resolve_idx
        self.update(info, at, actual_target, actual_nextpc)
        return tot_ok, tgt_err


class TimingState:
    __slots__ = ('cfg', 'resolve_idx', 'if_lat', 'load_lat', 'store_lat',
                 'mul_lat', 'div_lat', 'pf_lat', 'pf_port', 'pf_serial',
                 'pipe_fill', 'wb_ports', 'pipe',
                 'port_free', 'eng_plan_end', 'eng_issue_end', 'pf_planned',
                 'pf_consumed', 'pf_last_end', 'pf_start', 'pf_end', 'gpr_ready',
                 'gpr_type', 'pred_ready', 'sreg_ready', 'bp', 'stats')

    def __init__(self, cfg):
        self.cfg = cfg
        self.pipe = int(cfg.get('pipe', 5))
        res = cfg.get('resolve', 'ex')
        self.resolve_idx = (2 if self.pipe == 5 else 3) + (1 if res == 'mem' else 0)
        self.if_lat = int(cfg['if_lat'])
        self.load_lat = int(cfg['load_lat'])
        self.store_lat = int(cfg['store_lat'])
        self.mul_lat = int(cfg['mul_lat'])
        self.div_lat = int(cfg['div_lat'])
        self.pf_lat = int(cfg['pf_lat'])
        self.pf_port = cfg.get('pf_port', 'shared')
        self.pf_serial = int(cfg.get('pf_serial', 0))
        self.pipe_fill = 1 if cfg.get('pipe_fill', 0) else 0
        self.wb_ports = max(0, int(cfg.get('wb_ports', 0)))
        self.port_free = 0
        self.eng_plan_end = 0
        self.eng_issue_end = 0
        self.pf_planned = [0] * 32
        self.pf_consumed = [0] * 32
        self.pf_last_end = [0] * 32
        self.pf_start = [[0] * 16 for _ in range(32)]
        self.pf_end = [[0] * 16 for _ in range(32)]
        self.gpr_ready = [0] * 32
        self.gpr_type = [0] * 32
        self.pred_ready = [0] * 8
        self.sreg_ready = [0] * 256
        bm = cfg.get('branch_model', 'real')
        if bm == 'ideal':
            bm = 'real'
        self.bp = BranchPredictor(bm, cfg.get('lc_entries', 4),
                                  cfg.get('branch_profile', 'generic'))
        self.stats = {
            'base': 0, 'fill': self.pipe if self.pipe_fill else 0,
            'fetch': 0, 'loaduse': 0, 'muldiv': 0, 'wb': 0,
            'serialize': 0, 'other': 0, 'memport': 0, 'mova': 0,
            'branch': 0, 'redirect': 0,
        }


class TimingMixin:
    def timing_init(self, tcfg):
        if tcfg is None or not tcfg.get('enabled', False):
            self.tm = None
            self.tm_cfg = None
            return
        cfg = default_timing_cfg()
        cfg.update(tcfg)
        if cfg.get('pf_lat') is None:
            cfg['pf_lat'] = cfg['load_lat']
        self.tm_cfg = cfg
        self.tm = TimingState(cfg)
        if self.tm.pipe_fill:
            self.cycle = max(self.cycle, self.tm.pipe)

    def timing_reset_stream(self, area):
        tm = self.tm
        if tm is None:
            return
        tm.pf_planned[area] = 0
        tm.pf_consumed[area] = 0
        tm.pf_last_end[area] = 0

    def timing_plan_new(self, area, s):
        tm = self.tm
        if tm is None:
            return
        want = tm.pf_consumed[area] + len(s.fifo)
        while tm.pf_planned[area] < want:
            j = tm.pf_planned[area]
            if tm.pf_serial:
                # serial engine: one transaction at a time on the data port
                start = tm.pf_last_end[area]
                if tm.eng_plan_end > start:
                    start = tm.eng_plan_end
                if tm.pf_port != 'separate' and tm.port_free > start:
                    start = tm.port_free
                if self.cycle > start:
                    start = self.cycle
                end = start + tm.pf_lat
                tm.pf_last_end[area] = end
                if end > tm.eng_plan_end:
                    tm.eng_plan_end = end
            else:
                # pipelined engine: one request per cycle, latency pf_lat
                start = tm.pf_last_end[area] + 1
                if tm.eng_issue_end > start:
                    start = tm.eng_issue_end
                if tm.pf_port != 'separate' and tm.port_free > start:
                    start = tm.port_free
                if self.cycle > start:
                    start = self.cycle
                end = start + tm.pf_lat
                tm.pf_last_end[area] = start
                if start + 1 > tm.eng_issue_end:
                    tm.eng_issue_end = start + 1
            tm.pf_start[area][j % 16] = start
            tm.pf_end[area][j % 16] = end
            tm.pf_planned[area] = j + 1

    def timing_demand_inflight(self, t):
        # Elbrus-style arbitration: main pipeline has priority on the shared
        # data port.  In-flight prefetch never blocks demand; a serial
        # prefetch overlapping a demand transaction is stretched in
        # timing_shift_pf() instead.
        return t

    def timing_shift_pf(self, t, d):
        tm = self.tm
        if tm is None or tm.pf_port == 'separate' or d <= 0:
            return
        for area in range(32):
            lo = tm.pf_consumed[area]
            hi = tm.pf_planned[area]
            if lo >= hi:
                continue
            changed = False
            for j in range(lo, hi):
                slot = j % 16
                if tm.pf_start[area][slot] >= t:
                    tm.pf_start[area][slot] += d
                    tm.pf_end[area][slot] += d
                    changed = True
                elif tm.pf_serial and tm.pf_end[area][slot] > t:
                    # Serial engine: in-flight prefetch is preempted by the
                    # demand transaction, pushing its completion out by d.
                    tm.pf_end[area][slot] += d
                    changed = True
            if changed:
                tm.pf_last_end[area] = (tm.pf_end[area][(hi - 1) % 16]
                                        if tm.pf_serial else
                                        tm.pf_start[area][(hi - 1) % 16])
        if tm.pf_serial:
            e = 0
            for area in range(32):
                if tm.pf_consumed[area] < tm.pf_planned[area]:
                    le = tm.pf_last_end[area]
                    if le > e:
                        e = le
            tm.eng_plan_end = e
        elif tm.eng_issue_end >= t:
            tm.eng_issue_end += d

    def timing_analyze(self, bops, p_ops, x_ops, pc, old, bsz, raw_bundle,
                       paired_ret=False):
        tm = self.tm
        cfg = self.tm_cfg
        t = self.cycle
        plan = {
            't0': t, 'issue': t, 'reads': [], 'writes': [], 'memops': [],
            'serialize': False, 'mova': None, 'ctrl': None, 'occ': 1,
            'load_writes': [], 'pred': None, 'pred_next': (pc + bsz) & MASK32,
            'wait': {'loaduse': 0, 'muldiv': 0, 'serialize': 0, 'other': 0,
                     'memport': 0, 'mova': 0},
            'muldiv_lat': 0, 'mova_underrun': False, 'wb_occ': 1,
            'paired_ret': 1 if paired_ret else 0,
        }
        reads = plan['reads']
        writes = plan['writes']
        memops = plan['memops']
        muldiv_lat = 0
        # ---- B lanes
        for k, d in bops:
            op = d['op']
            rd = d['rd']
            rs1 = d['rs1']
            rs2 = d['rs2']
            if op == 0x01:
                reads.append((0, rs1))
                reads.append((0, rs2))
                if d['f7'] == 1:
                    lat = tm.div_lat if d['f3'] >= 4 else tm.mul_lat
                    muldiv_lat = max(muldiv_lat, lat)
                    if rd:
                        writes.append((0, rd, 'muldiv', lat))
                elif rd:
                    writes.append((0, rd, 'alu', 0))
            elif op == 0x02:
                reads.append((0, rs1))
                if rd:
                    writes.append((0, rd, 'alu', 0))
            elif op == 0x03:
                reads.append((0, rs1))
                memops.append(('load', rd))
            elif op == 0x04:
                reads.append((0, rs1))
                reads.append((0, rs2))
                memops.append(('store', 0))
            elif op == 0x05:
                reads.append((0, rs1))
                reads.append((0, rs2))
                if plan['ctrl'] is None:
                    plan['ctrl'] = ('bcc', d, k)
            elif op == 0x06:
                if rd:
                    writes.append((0, rd, 'alu', 0))
                if plan['ctrl'] is None:
                    plan['ctrl'] = ('jal', d, k)
            elif op == 0x07:
                reads.append((0, rs1))
                if rd:
                    writes.append((0, rd, 'alu', 0))
                if plan['ctrl'] is None:
                    plan['ctrl'] = ('jalr', d, k)
            elif op == 0x08 or op == 0x09:
                if rd:
                    writes.append((0, rd, 'alu', 0))
            elif op == 0x73:
                plan['serialize'] = True
                if d['f3'] == 0:
                    if d['word'] == 0x30200073:
                        plan['ctrl'] = ('redirect', d, k)
                else:
                    if d['f3'] < 5:
                        reads.append((0, rs1))
                    if rd:
                        writes.append((0, rd, 'alu', 0))
        # guard predicate reads (including guarded-off lanes)
        for k in range(self.cfg['nb']):
            guard = (raw_bundle >> (36 * k + 32)) & 0xF
            if guard:
                p = guard & 7
                if p:
                    reads.append((1, p))
        # ---- P lanes
        for k, d in p_ops:
            kind = d[0]
            if kind == 'pcmp.r':
                _, cond, pd, rs1, rs2 = d
                reads.append((0, rs1))
                reads.append((0, rs2))
                if pd:
                    writes.append((1, pd, 'alu', 0))
            elif kind == 'pcmp.i':
                _, cond, pd, rs1, imm = d
                reads.append((0, rs1))
                if pd:
                    writes.append((1, pd, 'alu', 0))
            elif kind == 'pop':
                _, popop, pd, ps1, ps2 = d
                if ps1:
                    reads.append((1, ps1))
                if ps2:
                    reads.append((1, ps2))
                if pd:
                    writes.append((1, pd, 'alu', 0))
            elif kind == 'psel':
                _, pd, inv, rs1, rs2, rd = d
                if pd:
                    reads.append((1, pd))
                reads.append((0, rs1))
                reads.append((0, rs2))
                if rd:
                    writes.append((0, rd, 'alu', 0))
        # ---- X lanes
        for k, d in x_ops:
            kind = d[0]
            if kind == 'win':
                plan['serialize'] = True
            elif kind == 'wait':
                pass
            elif kind == 'sys':
                pass
            elif kind == 'eret':
                plan['serialize'] = True
                plan['ctrl'] = ('redirect', None, k)
            elif kind == 'srrd':
                _, rd, sreg = d
                reads.append((2, sreg))
                if rd:
                    writes.append((0, rd, 'alu', 0))
            elif kind == 'srwr':
                _, rs1, sreg = d
                reads.append((0, rs1))
                # only SREG 0 (WINBASE/cw) changes register mapping and needs
                # a pipeline drain; other SREGs are forwarded via the scoreboard
                if sreg == 0:
                    plan['serialize'] = True
                if (1 <= sreg <= 14) or (64 <= sreg < 192):
                    writes.append((2, sreg, 'alu', 0))
            elif kind == 'mova':
                _, rd, area, sx = d
                if rd:
                    writes.append((0, rd, 'alu', 0))
                plan['mova'] = area
            elif kind == 'bap':
                _, rs1 = d
                reads.append((0, rs1))
                plan['serialize'] = True
            elif kind == 'eap':
                plan['serialize'] = True
            elif kind == 'pfstrm':
                area = d[1]
                for j in range(4):
                    reads.append((2, 64 + 4 * area + j))
            elif kind == 'pfend':
                pass
            elif kind == 'setrot':
                for s in range(8, 14):
                    writes.append((2, s, 'alu', 0))
            elif kind == 'rot':
                for s in range(8, 14):
                    reads.append((2, s))
                writes.append((2, 10, 'alu', 0))
                writes.append((2, 13, 'alu', 0))
        # ---- RAW / scoreboard
        if plan['serialize']:
            mr = 0
            for x in tm.gpr_ready:
                if x > mr:
                    mr = x
            for x in tm.pred_ready:
                if x > mr:
                    mr = x
            for x in tm.sreg_ready:
                if x > mr:
                    mr = x
            if mr > t:
                plan['wait']['serialize'] += mr - t
                t = mr
        else:
            for kind, idx in reads:
                if kind == 0:
                    r = tm.gpr_ready[idx]
                    if r > t:
                        ty = tm.gpr_type[idx]
                        if ty == 1:
                            plan['wait']['loaduse'] += r - t
                        elif ty == 2:
                            plan['wait']['muldiv'] += r - t
                        else:
                            plan['wait']['other'] += r - t
                        t = r
                elif kind == 1:
                    r = tm.pred_ready[idx]
                    if r > t:
                        plan['wait']['other'] += r - t
                        t = r
                else:
                    r = tm.sreg_ready[idx]
                    if r > t:
                        plan['wait']['other'] += r - t
                        t = r
        # ---- memory port (demand ops; shared with prefetch engine)
        port_t = t
        first = True
        for op in memops:
            t2 = self.timing_demand_inflight(port_t)
            if t2 > port_t:
                if first:
                    plan['wait']['memport'] += t2 - t
                    t = t2
                port_t = t2
            first = False
            dly = tm.load_lat if op[0] == 'load' else tm.store_lat
            self.timing_shift_pf(port_t, dly)
            end = port_t + dly
            tm.port_free = end
            if op[0] == 'load':
                plan['load_writes'].append((op[1], end + 1))
            port_t = end
        # ---- MOVA availability
        if plan['mova'] is not None:
            area = plan['mova']
            s = old.streams[area]
            if s.fifo:
                idx = tm.pf_consumed[area]
                avail = tm.pf_end[area][idx % 16]
                if avail > t:
                    plan['wait']['mova'] += avail - t
                    t = avail
            else:
                plan['mova_underrun'] = True
        # ---- optional GPR writeback port occupancy (0 = unconstrained)
        if tm.wb_ports > 0:
            gpr_writes = 0
            for kindw, idxw, wtypew, latw in writes:
                if kindw == 0:
                    gpr_writes += 1
            for rdw, readyw in plan['load_writes']:
                if rdw:
                    gpr_writes += 1
            if gpr_writes > tm.wb_ports:
                plan['wb_occ'] = (gpr_writes + tm.wb_ports - 1) // tm.wb_ports
        plan['issue'] = t
        plan['occ'] = max(1, muldiv_lat)
        # ---- prediction (for timing/flush accounting)
        ctrl = plan['ctrl']
        if ctrl is not None and cfg['branch_model'] != 'ideal':
            kind, d, lane = ctrl
            if kind in ('bcc', 'jal', 'jalr'):
                ipc = (pc + 4 * lane) & MASK32
                if kind == 'bcc':
                    imm = d['imm_b']
                elif kind == 'jal':
                    imm = d['imm_j']
                else:
                    imm = d['imm_i']
                info = tm.bp.predict(pc, kind, ipc, imm, d['rd'], d['rs1'],
                                     bsz, self.align_mask,
                                     ret_hint=(1 if (kind == 'jalr' and
                                                     plan['paired_ret']) else 0))
                plan['pred'] = info
                plan['pred_next'] = info['pred_next']
            else:
                plan['pred_next'] = (pc + bsz) & MASK32
        elif ctrl is None:
            plan['pred_next'] = (pc + bsz) & MASK32
        return plan

    def timing_commit(self, plan, nextpc, actual_taken):
        tm = self.tm
        cfg = self.tm_cfg
        t = plan['issue']
        ctrl = plan['ctrl']
        kind = ctrl[0] if ctrl is not None else None
        mispred = 0
        redirect = 0
        if cfg['branch_model'] == 'ideal':
            if kind in ('bcc', 'jal', 'jalr'):
                st = tm.bp.stats
                if kind == 'bcc':
                    st['bcc_n'] += 1
                    st['bcc_dir'] += 1
                    st['bcc_tgt'] += 1
                    st['bcc_tot'] += 1
                elif kind == 'jal':
                    st['jal_n'] += 1
                    st['jal_dir'] += 1
                    st['jal_tgt'] += 1
                    st['jal_tot'] += 1
                else:
                    d = ctrl[1]
                    is_ret = ((d['rd'] == 0 and d['rs1'] == 15 and
                               d['imm_i'] == 0) or
                              (kind == 'jalr' and plan.get('paired_ret', 0)))
                    pre = 'ret' if is_ret else 'ind'
                    st[pre + '_n'] += 1
                    st[pre + '_dir'] += 1
                    st[pre + '_tgt'] += 1
                    st[pre + '_tot'] += 1
        else:
            pred_next = plan['pred_next']
            if kind in ('bcc', 'jal', 'jalr'):
                at = 1 if (actual_taken if kind == 'bcc' else True) else 0
                actual_target = nextpc if at else 0
                if plan['pred'] is not None:
                    tot_ok, tgt_err = tm.bp.finish(plan['pred'], at, actual_target,
                                                   nextpc, tm.resolve_idx)
                    if not tot_ok:
                        mispred = 1
                elif pred_next != nextpc:
                    mispred = 1
            elif kind == 'redirect':
                if pred_next != nextpc:
                    redirect = 1
        # ---- interval & stats
        if_lat = tm.if_lat
        occ = plan['occ']
        wb_occ = plan.get('wb_occ', 1)
        interval = max(if_lat, occ, wb_occ)
        flush = tm.resolve_idx if (mispred or redirect) else 0
        interval += flush
        st = tm.stats
        st['base'] += 1
        if if_lat > 1:
            st['fetch'] += if_lat - 1
        if occ > if_lat:
            st['muldiv'] += occ - if_lat
        if wb_occ > max(if_lat, occ):
            st['wb'] += wb_occ - max(if_lat, occ)
        if mispred:
            st['branch'] += flush
        if redirect:
            st['redirect'] += flush
        w = plan['wait']
        st['loaduse'] += w['loaduse']
        st['muldiv'] += w['muldiv']
        st['serialize'] += w['serialize']
        st['other'] += w['other']
        st['memport'] += w['memport']
        st['mova'] += w['mova']
        # ---- scoreboard update
        if plan['serialize']:
            for i in range(32):
                tm.gpr_ready[i] = 0
                tm.gpr_type[i] = 0
            for i in range(8):
                tm.pred_ready[i] = 0
            for i in range(256):
                tm.sreg_ready[i] = 0
        for kindw, idx, wtype, lat in plan['writes']:
            if wtype == 'muldiv':
                ready = t + lat
                ty = 2
            else:
                ready = t + 1
                ty = 0
            if kindw == 0:
                if ready >= tm.gpr_ready[idx]:
                    tm.gpr_ready[idx] = ready
                    tm.gpr_type[idx] = ty
            elif kindw == 1:
                if ready > tm.pred_ready[idx]:
                    tm.pred_ready[idx] = ready
            else:
                if ready > tm.sreg_ready[idx]:
                    tm.sreg_ready[idx] = ready
        for rd, ready in plan['load_writes']:
            if rd:
                if ready >= tm.gpr_ready[rd]:
                    tm.gpr_ready[rd] = ready
                    tm.gpr_type[rd] = 1
        return t + interval


class VsaSim(TimingMixin):
    def __init__(self, image, base=BASE, mem_stall=0, uart_input=b'', width=256,
                 timing=None, win_pair=None):
        self.width = int(width)
        if win_pair is None:
            win_pair = os.environ.get('VSA32_WIN_PAIR') != '0'
        self.win_pair = bool(win_pair) and self.width == 128
        self.cfg = width_cfg(self.width)
        self.bsz = self.cfg['bsz']
        self.align_mask = self.cfg['align_mask']
        self.mem = {}
        for i, b in enumerate(image):
            self.mem[(base + i) & MASK32] = b
        self.st = State()
        self.st.pc = base & self.align_mask
        self.cycle = 0
        self.instret = 0
        self.halted = False
        self.error = False
        self.exit_code = None
        self.trace = 0
        self.mem_stall = max(0, int(mem_stall))
        # v0.14: UART RX input stream (device-level, not part of State).
        # uart_pos = committed read position; uart_pending = RBR bytes read
        # by the bundle currently executing (popped at commit).
        self.uart_in = bytes(uart_input or b'')
        self.uart_pos = 0
        self.uart_pending = 0
        self.aau_budget = 4096  # max micro-ops per pump call (deadlock guard)
        self.timing_init(timing)
        self.last_issue = 0
        # --stats 动态执行统计（默认只累计不输出）
        self.stats = {
            'bundles': 0, 'lanes': 0, 'bcc': 0, 'jal': 0, 'jalr': 0,
            'taken': 0, 'guarded': 0, 'guarded_nop': 0, 'pcmp': 0,
            'psel': 0, 'pop': 0, 'win': 0, 'loads': 0, 'stores': 0,
            'mova': 0,
            'pf_refills': 0, 'pf_full': 0, 'pf_max_fifo': 0,
            'pf_requests': 0, 'pf_consumed': 0, 'pf_under': 0,
            'pf_errors': 0, 'aau_bp': 0, 'pf_areas': 0, 'pf_bytes': 0,
        }

    # ---- memory
    def rdbytes(self, addr, n):
        v = 0
        for i in range(n):
            v |= self.mem.get((addr + i) & MASK32, 0) << (8 * i)
        return v

    # ---- v0.13 MMIO (CLINT + UART16550)
    def _is_mmio(self, addr, size=1):
        for i in range(size):
            a = (addr + i) & MASK32
            if UART_BASE <= a < UART_END or CLINT_BASE <= a < CLINT_END:
                return True
        return False

    def _uart_rbr(self):
        """v0.14: next RBR byte (consumed at commit); 0 if stream empty."""
        idx = self.uart_pos + self.uart_pending
        if idx >= len(self.uart_in):
            return 0
        self.uart_pending += 1
        return self.uart_in[idx]

    def rd_mmio_byte(self, st, a):
        if UART_BASE <= a < UART_END:
            off = (a - UART_BASE) & 0xFF
            u = st.uart
            if off == 0:
                # DLL when DLAB=1; RBR (v0.14 RX) when DLAB=0
                return u[0] if (u[3] & 0x80) else self._uart_rbr()
            if off == 1:
                return u[1]                            # IER / DLM
            if off == 2:
                return 0x01                            # IIR: 无中断挂起
            if off == 3:
                return u[3]                            # LCR
            if off == 4:
                return u[4]                            # MCR
            if off == 5:
                # LSR: THRE|TEMT (0x60) | DR (bit0 = committed stream non-empty)
                return 0x60 | (1 if self.uart_pos < len(self.uart_in) else 0)
            if off == 6:
                return 0                               # MSR
            if off == 7:
                return u[7]                            # SCR
            return 0
        if CLINT_BASE <= a < CLINT_END:
            if CLINT_MTIMECMP <= a < CLINT_MTIMECMP + 8:
                return (st.mtimecmp >> (8 * (a - CLINT_MTIMECMP))) & 0xFF
            if CLINT_MTIME <= a < CLINT_MTIME + 8:
                v = (self.cycle + st.time_off) & MASK64
                return (v >> (8 * (a - CLINT_MTIME))) & 0xFF
            if CLINT_MSIP <= a < CLINT_MSIP + 4:
                return (st.msip >> (8 * (a - CLINT_MSIP))) & 0xFF
            return 0
        return 0

    def dev_write(self, st, addr, size, val):
        """按 store 粒度写 MMIO（addr/size/val 为 store 指令语义）。"""
        for i in range(size):
            a = (addr + i) & MASK32
            b = (val >> (8 * i)) & 0xFF
            if UART_BASE <= a < UART_END:
                off = a - UART_BASE
                u = st.uart
                dlab = u[3] & 0x80
                if off == 0:
                    if dlab:
                        u[0] = b
                    else:
                        sys.stdout.write(chr(b))
                        sys.stdout.flush()
                elif off == 1:
                    u[1] = b
                elif off == 2:
                    u[2] = b          # FCR
                elif off == 3:
                    u[3] = b          # LCR (bit7 = DLAB)
                elif off == 4:
                    u[4] = b          # MCR
                elif off == 5:
                    pass              # LSR 只读
                elif off == 6:
                    pass              # MSR 只读
                elif off == 7:
                    u[7] = b          # SCR
            elif CLINT_BASE <= a < CLINT_END:
                if CLINT_MTIMECMP <= a < CLINT_MTIMECMP + 8:
                    sh = 8 * (a - CLINT_MTIMECMP)
                    st.mtimecmp = (st.mtimecmp & ~(0xFF << sh)) | (b << sh)
                elif CLINT_MTIME <= a < CLINT_MTIME + 8:
                    sh = 8 * (a - CLINT_MTIME)
                    cur = (self.cycle + st.time_off) & MASK64
                    nv = (cur & ~(0xFF << sh)) | (b << sh)
                    st.time_off = (nv - self.cycle) & MASK64
                elif CLINT_MSIP <= a < CLINT_MSIP + 4:
                    sh = 8 * (a - CLINT_MSIP)
                    st.msip = (st.msip & ~(0xFF << sh)) | (b << sh)

    def load(self, addr, f3):
        n = 1 if f3 in (0, 4) else (2 if f3 in (1, 5) else 4)
        if self._is_mmio(addr, n):
            v = 0
            for i in range(n):
                v |= self.rd_mmio_byte(self.st, (addr + i) & MASK32) << (8 * i)
        else:
            v = self.rdbytes(addr, n)
        if f3 in (0, 4):
            return sext(v, 8) & MASK32 if f3 == 0 else v
        if f3 in (1, 5):
            return sext(v, 16) & MASK32 if f3 == 1 else v
        return v

    # ---- v0.12 CSR helpers
    def csr_impl(self, addr):
        return (addr in CSR_STORE_IDX or addr in CSR_RO_CONST or
                addr in CSR_DYNAMIC or addr == CSR_MIP or addr == 0xCC0)

    def mtip(self, st):
        now = (self.cycle + st.time_off) & MASK64
        return now >= st.mtimecmp

    def csr_read(self, st, addr):
        if addr == 0xCC0:
            return st.winpair_tgt & MASK32
        if addr == CSR_MIP:
            return 0x80 if self.mtip(st) else 0
        if addr in CSR_RO_CONST:
            return CSR_RO_CONST[addr]
        if addr in CSR_DYNAMIC:
            k = CSR_DYNAMIC[addr]
            if k == 'mcycle':
                return self.cycle & MASK32
            if k == 'mcycleh':
                return (self.cycle >> 32) & MASK32
            if k == 'minstret':
                return self.instret & MASK32
            if k == 'minstreth':
                return (self.instret >> 32) & MASK32
            if k == 'time':
                return (self.cycle + st.time_off) & MASK32
            if k == 'timeh':
                return ((self.cycle + st.time_off) >> 32) & MASK32
        return st.csr[CSR_STORE_IDX[addr]]

    def csr_write(self, st, addr, val):
        if addr in CSR_STORE_IDX:
            m = CSR_WRITE_MASK.get(addr)
            if m is not None:
                val &= m & MASK32
            st.csr[CSR_STORE_IDX[addr]] = val & MASK32
        # 只读常量 / 动态计数器 / mip：写忽略（WARL）

    def take_rv_trap(self, st, pc, code, tval):
        csr = st.csr
        csr[C_MEPC] = pc & ~3
        csr[C_MCAUSE] = code & MASK32
        csr[C_MTVAL] = tval & MASK32
        ms = csr[C_MSTATUS]
        mie = (ms >> 3) & 1
        csr[C_MSTATUS] = (ms & ~0x1888) | (mie << 7) | 0x1800
        st.pc = csr[C_MTVEC] & self.align_mask

    def interrupt_pending(self, st):
        return bool((st.csr[C_MSTATUS] & 0x8) and (st.csr[C_MIE] & 0x80) and
                    self.mtip(st))

    # ---- APB helpers
    def refill(self, s, mem):
        if not s.active:
            return
        st_apb = self.stats
        st_apb['pf_refills'] += 1
        w = s.ctrl & 3
        if w == 3:
            s.err = True
            s.active = False
            s.done = True
            st_apb['pf_errors'] += 1
            return
        size = 1 << w
        while len(s.fifo) < APB_DEPTH and s.nxt < s.count:
            addr = (s.base + s.nxt * s.stride) & MASK32
            if addr & (size - 1):
                s.err = True
                s.active = False
                s.done = True
                st_apb['pf_errors'] += 1
                return
            v = 0
            for i in range(size):
                v |= mem.get((addr + i) & MASK32, 0) << (8 * i)
            s.fifo.append(v)
            st_apb['pf_requests'] += 1
            st_apb['pf_bytes'] += size
            if len(s.fifo) > st_apb['pf_max_fifo']:
                st_apb['pf_max_fifo'] = len(s.fifo)
            s.nxt += 1
        if len(s.fifo) == APB_DEPTH and s.nxt < s.count:
            st_apb['pf_full'] += 1
        if s.nxt >= s.count:
            s.active = False
            s.done = True

    # ---- v0.11 programmable AAU microprogram engine (mirrors exec.c)
    def aau_pump(self, st):
        """Advance the microprogram engine on state `st` until it blocks on a
        full FIFO, stops, or errors.  Raises Trap(5, info) for APB_ERROR."""
        steps = 0
        while st.aau_on:
            steps += 1
            if steps > self.aau_budget:
                raise Trap(5, 0)
            if st.aau_pf_active:
                if st.aau_pf_rem == 0:
                    st.aau_pf_active = False
                    st.aau_pc = (st.aau_pc + 8) & MASK32
                    continue
                s = st.streams[st.aau_pf_area]
                if len(s.fifo) >= APB_DEPTH:
                    self.stats['aau_bp'] += 1
                    return  # backpressure: engine stays on
                w = st.aau_pf_ctrl & 3
                if w == 3:
                    s.err = True
                    self.stats['pf_errors'] += 1
                    st.aau_on = False
                    st.aau_done = True
                    st.aau_err = True
                    st.aau_pf_active = False
                    return
                size = 1 << w
                addr = st.aau_pf_addr & MASK32
                if addr & (size - 1):
                    s.err = True
                    self.stats['pf_errors'] += 1
                    st.aau_on = False
                    st.aau_done = True
                    st.aau_err = True
                    st.aau_pf_active = False
                    return
                v = 0
                for i in range(size):
                    v |= self.mem.get((addr + i) & MASK32, 0) << (8 * i)
                s.fifo.append(v)
                self.stats['pf_requests'] += 1
                self.stats['pf_bytes'] += size
                self.stats['pf_areas'] |= 1 << st.aau_pf_area
                if len(s.fifo) > self.stats['pf_max_fifo']:
                    self.stats['pf_max_fifo'] = len(s.fifo)
                if self.tm is not None:
                    self.timing_plan_new(st.aau_pf_area, s)
                st.aau_pf_addr = (addr + st.aau_pf_stride) & MASK32
                st.aau_pf_rem = (st.aau_pf_rem - 1) & MASK32
                continue
            pc = st.aau_pc & MASK32
            if (pc & 7) or ((pc - st.aau_start) & MASK32) >= 256:
                raise Trap(5, 0)
            w0 = self.rdbytes(pc, 4)
            w1 = self.rdbytes((pc + 4) & MASK32, 4)
            if w1 >> 13:
                raise Trap(5, 0)
            op = w1 & 0xFF
            aux = (w1 >> 8) & 31
            pcnext = (pc + 8) & MASK32
            if op == 0:  # STOP
                if aux != 0:
                    raise Trap(5, 0)
                st.aau_on = False
                st.aau_done = True
                st.aau_pf_active = False
                return
            if op in (1, 2, 3, 4):  # SET_BASE/STRIDE/COUNT/CTRL
                st.sreg[64 + 4 * aux + (op - 1)] = w0
                st.aau_pc = pcnext
            elif op == 5:  # ADD_BASE
                st.sreg[64 + 4 * aux] = (st.sreg[64 + 4 * aux] + w0) & MASK32
                st.aau_pc = pcnext
            elif op == 6:  # PF
                area = aux
                base = st.sreg[64 + 4 * area + 0]
                stride = st.sreg[64 + 4 * area + 1]
                count = st.sreg[64 + 4 * area + 2]
                ctrl = st.sreg[64 + 4 * area + 3]
                if (ctrl & 3) == 3:
                    raise Trap(5, area)
                st.aau_pf_active = True
                st.aau_pf_area = area
                st.aau_pf_rem = count & MASK32
                st.aau_pf_addr = base & MASK32
                st.aau_pf_stride = stride & MASK32
                st.aau_pf_ctrl = ctrl
                # v0.15: latch the element width for MOVA_sx (the area's
                # most recent prefetch job; fixed-flow PFSTRM does the same).
                st.streams[area].ctrl = ctrl & MASK32
                # aau_pc advances once the whole PF job has been emitted
            elif op == 7:  # SET_R
                if aux >= 8:
                    raise Trap(5, 0)
                st.aau_reg[aux] = w0
                st.aau_pc = pcnext
            elif op == 8:  # ADD_R
                if aux >= 8:
                    raise Trap(5, 0)
                st.aau_reg[aux] = (st.aau_reg[aux] + w0) & MASK32
                st.aau_pc = pcnext
            elif op == 9:  # DJNZ
                if aux >= 8:
                    raise Trap(5, 0)
                st.aau_reg[aux] = (st.aau_reg[aux] - 1) & MASK32
                if st.aau_reg[aux] != 0:
                    st.aau_pc = (pcnext + sext(w0, 32) * 8) & MASK32
                else:
                    st.aau_pc = pcnext
            else:
                raise Trap(5, 0)

    # ---- decode helpers
    def decode_base(self, word):
        op = word & 0x7F
        rd = (word >> 7) & 31
        f3 = (word >> 12) & 7
        rs1 = (word >> 15) & 31
        rs2 = (word >> 20) & 31
        f7 = (word >> 25) & 0x7F
        imm_i = sext((word >> 20) & 0xFFF, 12)
        imm_s = sext((((word >> 25) & 0x7F) << 5) | ((word >> 7) & 0x1F), 12)
        imm_b = sext((((word >> 31) & 1) << 12) | (((word >> 7) & 1) << 11) |
                     (((word >> 25) & 0x3F) << 5) | (((word >> 8) & 0xF) << 1), 13)
        imm_u = word & 0xFFFFF000
        imm_j = sext((((word >> 31) & 1) << 20) | (((word >> 12) & 0xFF) << 12) |
                     (((word >> 20) & 1) << 11) | (((word >> 21) & 0x3FF) << 1), 21)
        d = {'op': op, 'rd': rd, 'rs1': rs1, 'rs2': rs2, 'f3': f3, 'f7': f7,
             'imm_i': imm_i, 'imm_s': imm_s, 'imm_b': imm_b, 'imm_u': imm_u, 'imm_j': imm_j,
             'word': word}
        if op == 0x01:
            if f7 == 0x00:
                pass
            elif f7 == 0x20:
                if f3 not in (0, 5):
                    return None
            elif f7 == 0x01:
                pass
            else:
                return None
            return d
        if op == 0x02:
            if f3 in (0, 2, 3, 4, 6, 7):
                return d
            if f3 == 1:
                if ((word >> 25) & 0x7F) != 0:
                    return None
                return d
            if f3 == 5:
                if ((word >> 25) & 0x7F) not in (0, 0x20):
                    return None
                return d
            return None
        if op == 0x03:
            return d if f3 in (0, 1, 2, 4, 5) else None
        if op == 0x04:
            return d if f3 in (0, 1, 2) else None
        if op == 0x05:
            return d if f3 in (0, 1, 4, 5, 6, 7) else None
        if op in (0x06, 0x07, 0x08, 0x09):
            return d
        if op == 0x0B:
            return d
        if op == 0x2B:
            return d if (f3 == 1 and rd == 0) else None
        if op == 0x3B:
            return d if word == 0x0000003B else None
        if op == 0x73:
            if f3 in (1, 2, 3, 5, 6, 7):
                return d
            if f3 == 0 and word in (0x00000073, 0x00100073, 0x30200073):
                return d
            return None
        return None

    def decode_p(self, body):
        tag = (body >> 24) & 0xF
        f = body & 0xFFFFFF
        if tag == 0:
            return None
        if tag == 1:   # pcmp.r
            if f & 0xFF:
                return None
            return ('pcmp.r', (f >> 21) & 7, (f >> 18) & 7, (f >> 13) & 31, (f >> 8) & 31)
        if tag == 2:   # pcmp.i
            if f & 1:
                return None
            return ('pcmp.i', (f >> 21) & 7, (f >> 18) & 7, (f >> 13) & 31,
                    sext((f >> 1) & 0xFFF, 12))
        if tag == 3:   # pop
            if f & 0xFFF:
                return None
            popop = (f >> 21) & 7
            if popop == 7:
                return None
            return ('pop', popop, (f >> 18) & 7, (f >> 15) & 7, (f >> 12) & 7)
        if tag == 4:   # psel
            if f & 0x1F:
                return None
            return ('psel', (f >> 21) & 7, (f >> 20) & 1, (f >> 15) & 31,
                    (f >> 10) & 31, (f >> 5) & 31)
        return 'ILLEGAL'

    def decode_x(self, body):
        tag = (body >> 16) & 0xF
        f = body & 0xFFFF
        if tag == 0:
            return None
        if tag == 1:
            if f & 0xF:
                return None
            return ('win', sext(f >> 4, 12))
        if tag == 2:
            if f >> 4:
                return None
            return ('wait', f & 0xF)
        if tag == 3:
            if f >> 12:
                return None
            return ('sys', f & 0xFFF)
        if tag == 4:
            return ('eret',) if f == 0 else 'ILLEGAL'
        if tag == 5:
            if f & 0x7:
                return None
            return ('srrd', (f >> 11) & 31, (f >> 3) & 0xFF)
        if tag == 6:
            if f & 0x7:
                return None
            return ('srwr', (f >> 11) & 31, (f >> 3) & 0xFF)
        if tag == 7:
            if f & 0x1F:
                return None
            return ('mova', (f >> 11) & 31, (f >> 6) & 31, (f >> 5) & 1)
        if tag == 8:
            if f >> 5:
                return None
            return ('pfstrm', f & 31)
        if tag == 9:
            if f >> 5:
                return None
            return ('pfend', f & 31)
        if tag == 0xA:
            if f >> 4:
                return None
            return ('rot', f & 0xF)
        if tag == 0xB:
            if f & 0x7FF:
                return None
            return ('bap', (f >> 11) & 31)
        if tag == 0xC:
            if f:
                return None
            return ('eap',)
        if tag == 0xD:
            nbase = 8 if (f & 1) else 0
            nsc = (f >> 1) & 3
            if nsc == 3:
                return None
            nsize = (0, 8, 16)[nsc]
            ncur = (f >> 3) & 0xF
            pbase = ((f >> 7) & 3) * 8
            psc = (f >> 9) & 3
            psize = (0, 8, 16, 32)[psc]
            pcur = (f >> 11) & 0x1F
            if nsize > 0:
                if nbase + nsize > 16 or ncur >= nsize:
                    return None
            elif ncur != 0:
                return None
            if psize > 0:
                if pbase + psize > 32 or pcur >= psize:
                    return None
            elif pcur != 0:
                return None
            return ('setrot', nbase, nsize, ncur, pbase, psize, pcur)
        return 'ILLEGAL'

    # ---- one bundle
    def step(self):
        self.uart_pending = 0   # v0.14: speculative RBR reads of this bundle
        st = self.st
        pc = st.pc
        cfg = self.cfg
        bsz = self.bsz
        raw = bytearray(bsz)
        for i in range(bsz):
            raw[i] = self.mem.get((pc + i) & MASK32, 0)
        b = int.from_bytes(raw, 'little')
        old = st.clone()
        new = st.clone()
        nextpc = (pc + bsz) & MASK32
        stores = []
        dev_stores = []
        pending_cw = None
        branch_taken = False
        extra_stall = 0        # aau MOVA wait / mem-stall accumulation
        bundle_mem = False     # executed ordinary B-lane LOAD/STORE in bundle
        st_guarded = st_guarded_nop = 0
        st_bcc = st_jal = st_jalr = st_taken = 0
        st_pcmp = st_psel = st_pop = 0
        st_win = st_loads = st_stores = st_mova = 0

        bops = []
        p_ops = []
        x_ops = []
        L = (b >> cfg['l_off']) & ((1 << cfg['l_bits']) - 1)
        if L != 0:
            raise Trap(3, 0x100)
        # v0.15: structural (guard-independent) non-empty slot bookkeeping.
        # Used only by the "must be alone" rules: B-lane 0x73 and X WIN/BAP/EAP.
        raw_slots = 0
        raw_b073 = False
        for k in range(cfg['nb']):
            word = (b >> (36 * k)) & MASK32
            if (word & 0x7F) != 0:
                raw_slots += 1
                if (word & 0x7F) == 0x73:
                    raw_b073 = True
        for k in range(cfg['np']):
            if ((b >> (cfg['p_off'] + 28 * k)) >> 24) & 0xF:
                raw_slots += 1
        for k in range(cfg['nx']):
            if ((b >> (cfg['x_off'] + 20 * k)) >> 16) & 0xF:
                raw_slots += 1
        ctrlB = memB = mulB = sysB = 0
        for k in range(cfg['nb']):
            lane = (b >> (36 * k)) & ((1 << 36) - 1)
            guard = (lane >> 32) & 0xF
            word = lane & MASK32
            if (word & 0x7F) == 0:
                continue
            if k > 0:
                _op = word & 0x7F
                _f7 = (word >> 25) & 0x7F
                if _op in (5, 6, 7, 0x0B, 0x2B, 0x3B, 0x73) or (_op == 1 and _f7 == 1):
                    raise Trap(3, 0xC0 + k)
            if guard:
                pidx = guard & 7
                inv = (guard >> 3) & 1
                val = old.pred(pidx)
                if inv:
                    val ^= 1
                if not val:
                    st_guarded_nop += 1
                    continue
                st_guarded += 1
            d = self.decode_base(word)
            if d is None:
                raise Trap(3, k)
            op = d['op']
            if op in (5, 6, 7, 0x0B, 0x2B, 0x3B):
                ctrlB += 1
            if op in (3, 4):
                memB += 1
            if op == 1 and d['f7'] == 1:
                mulB += 1
            if op == 0x73:
                sysB += 1
            bops.append((k, d))
        if ctrlB > 1 or memB > 2 or mulB > 1:
            raise Trap(3, 0xB0 + ctrlB * 4 + memB)
        ctrlX = 0
        for k in range(cfg['np']):
            body = (b >> (cfg['p_off'] + 28 * k)) & ((1 << 28) - 1)
            if ((body >> 24) & 0xF) == 0:
                continue
            d = self.decode_p(body)
            if d == 'ILLEGAL' or d is None:
                raise Trap(3, 0x10 + k)
            p_ops.append((k, d))
        for k in range(cfg['nx']):
            body = (b >> (cfg['x_off'] + 20 * k)) & ((1 << 20) - 1)
            if ((body >> 16) & 0xF) == 0:
                continue
            d = self.decode_x(body)
            if d == 'ILLEGAL' or d is None:
                raise Trap(3, 0x20 + k)
            if d[0] in ('win', 'wait', 'sys', 'eret', 'srrd', 'srwr', 'rot', 'setrot'):
                ctrlX += 1
            x_ops.append((k, d))
        if ctrlX > 1:
            raise Trap(3, 0x30)
        # sys/eret with B control transfer
        if ctrlB > 0 and any(d[0] in ('sys', 'eret') for _, d in x_ops):
            raise Trap(3, 0x31)
        # v0.12/v0.15: B-lane SYSTEM (opcode 0x73, any CSR/ecall/ebreak/mret)
        # must be the only non-empty slot in the bundle, regardless of guard
        # (structural check: guard-false companions still occupy slots).
        if raw_b073 and raw_slots > 1:
            raise Trap(3, 0x73)
        # v0.15: X WIN/BAP/EAP must be alone in the bundle (structural).
        # Optional win-pair mode (128 only) admits exactly two extra shapes:
        #   B0 jal r15,target (unguarded) + X0 win 1   (all other slots empty)
        #   B0 jalr r0,r31,0 (unguarded) + X0 win -1  (all other slots empty)
        # Anything else remains ILLEGAL EINFO 0x41, and the bundle is cancelled.
        win_pair_kind = None
        if raw_slots > 1:
            for k, d in x_ops:
                if d[0] == 'win':
                    ok = False
                    if (self.win_pair and raw_slots == 2 and
                            len(bops) == 1 and len(p_ops) == 0
                            and len(x_ops) == 1):
                        bk, bd = bops[0]
                        xd = x_ops[0][1]
                        guard = (b >> (36 * bk + 32)) & 0xF
                        guard_b1 = (b >> 68) & 0xF if self.cfg['nb'] > 1 else 0
                        if (bk == 0 and guard == 0 and guard_b1 == 0 and
                                xd[0] == 'win'):
                            if (bd['op'] == 6 and bd['rd'] == 15 and
                                    xd[1] == 1):
                                ok = True
                                win_pair_kind = 'call'
                            elif (bd['op'] == 7 and bd['rd'] == 0 and
                                  bd['rs1'] == 31 and bd['imm_i'] == 0 and
                                  xd[1] == -1):
                                ok = True
                                win_pair_kind = 'ret'
                    if not ok:
                        raise Trap(3, 0x41)
                    continue
                if d[0] == 'bap':
                    raise Trap(3, 0x4B)
                if d[0] == 'eap':
                    raise Trap(3, 0x4C)

        plan = None
        if self.tm is not None:
            plan = self.timing_analyze(bops, p_ops, x_ops, pc, old, bsz, b,
                                       paired_ret=(win_pair_kind == 'ret'))
            self.cycle = plan['issue']

        # ---- execute B ops
        for k, d in bops:
            op = d['op']
            rd = d['rd']
            if op == 3:
                st_loads += 1
            elif op == 4:
                st_stores += 1
            elif op == 5:
                st_bcc += 1
            elif op == 6:
                st_jal += 1
            elif op == 7:
                st_jalr += 1
            a = old.gpr(d['rs1'])
            bv = old.gpr(d['rs2'])
            if op == 0x01:   # ALU-R
                f3, f7 = d['f3'], d['f7']
                sa, sb = sext(a, 32), sext(bv, 32)
                if f7 == 0x01:   # M group
                    if f3 == 0:
                        r = a * bv
                    elif f3 == 1:
                        r = (sa * sb) >> 32
                    elif f3 == 2:
                        r = (sa * bv) >> 32
                    elif f3 == 3:
                        r = (a * bv) >> 32
                    elif f3 == 4:      # DIV
                        if bv == 0:
                            r = MASK32
                        elif sa == -0x80000000 and sb == -1:
                            r = 0x80000000
                        else:
                            q = abs(sa) // abs(sb)
                            r = q if (sa < 0) == (sb < 0) else -q
                    elif f3 == 5:      # DIVU
                        r = MASK32 if bv == 0 else a // bv
                    elif f3 == 6:      # REM
                        if bv == 0:
                            r = a
                        elif sa == -0x80000000 and sb == -1:
                            r = 0
                        else:
                            q = abs(sa) // abs(sb)
                            q = q if (sa < 0) == (sb < 0) else -q
                            r = sa - q * sb
                    else:              # REMU
                        r = a if bv == 0 else a % bv
                    new.setgpr(rd, r & MASK32)
                else:
                    if f3 == 0:
                        r = (a - bv) if f7 == 0x20 else (a + bv)
                    elif f3 == 1:
                        r = a << (bv & 31)
                    elif f3 == 2:
                        r = 1 if sext(a, 32) < sext(bv, 32) else 0
                    elif f3 == 3:
                        r = 1 if a < bv else 0
                    elif f3 == 4:
                        r = a ^ bv
                    elif f3 == 5:
                        r = (sext(a, 32) >> (bv & 31)) if f7 == 0x20 else (a >> (bv & 31))
                    elif f3 == 6:
                        r = a | bv
                    else:
                        r = a & bv
                    new.setgpr(rd, r & MASK32)
            elif op == 0x02:  # ALU-I
                f3, f7 = d['f3'], d['f7']
                imm = d['imm_i']
                sh = imm & 31
                if f3 == 0:
                    r = a + imm
                elif f3 == 1:
                    r = a << sh
                elif f3 == 2:
                    r = 1 if sext(a, 32) < imm else 0
                elif f3 == 3:
                    r = 1 if a < (imm & MASK32) else 0
                elif f3 == 4:
                    r = a ^ (imm & MASK32)
                elif f3 == 5:
                    r = (sext(a, 32) >> sh) if f7 == 0x20 else (a >> sh)
                elif f3 == 6:
                    r = a | (imm & MASK32)
                else:
                    r = a & (imm & MASK32)
                new.setgpr(rd, r & MASK32)
            elif op == 0x03:  # LOAD
                bundle_mem = True
                addr = (a + d['imm_i']) & MASK32
                v = self.load(addr, d['f3'])
                new.setgpr(rd, v)
            elif op == 0x04:  # STORE
                bundle_mem = True
                addr = (a + d['imm_s']) & MASK32
                f3 = d['f3']
                size = 1 if f3 == 0 else (2 if f3 == 1 else 4)
                if self._is_mmio(addr, size):
                    dev_stores.append((addr, size, bv))
                else:
                    for i in range(size):
                        stores.append(((addr + i) & MASK32, (bv >> (8 * i)) & 0xFF))
            elif op == 0x05:  # BRANCH
                f3 = d['f3']
                c = (a == bv) if f3 == 0 else (a != bv) if f3 == 1 else \
                    (sext(a, 32) < sext(bv, 32)) if f3 == 4 else \
                    (sext(a, 32) >= sext(bv, 32)) if f3 == 5 else \
                    (a < bv) if f3 == 6 else (a >= bv)
                if c:
                    nextpc = ((pc + d['imm_b']) & MASK32) & self.align_mask
                    branch_taken = True
                    st_taken += 1
            elif op == 0x06:  # JAL
                new.setgpr(rd, pc + bsz)
                nextpc = ((pc + d['imm_j']) & MASK32) & self.align_mask
                branch_taken = True
            elif op == 0x07:  # JALR
                new.setgpr(rd, pc + bsz)
                nextpc = ((a + d['imm_i']) & MASK32) & self.align_mask
                branch_taken = True
            elif op == 0x0B or op == 0x2B:  # CALL / CALLR (atomic)
                target = ((pc + d['imm_j']) if op == 0x0B else
                          (a + d['imm_i'])) & self.align_mask
                if old.sreg[7] != 0:
                    raise Trap(6, 1)
                if old.cw >= 6:
                    raise Trap(1, d.get('lane', 0))
                new.setgpr(15, pc + bsz)
                pending_cw = old.cw + 1
                nextpc = target
                branch_taken = True
            elif op == 0x3B:  # RETW (atomic)
                target = old.gpr(31) & self.align_mask
                if old.sreg[7] != 0:
                    raise Trap(6, -1)
                if old.cw == 0:
                    raise Trap(2, d.get('lane', 0))
                pending_cw = old.cw - 1
                nextpc = target
                branch_taken = True
            elif op == 0x08:  # LUI
                new.setgpr(rd, sext(d['imm_u'] >> 12, 20) << 12)
            elif op == 0x09:  # AUIPC
                new.setgpr(rd, pc + (sext(d['imm_u'] >> 12, 20) << 12))
            elif op == 0x73:  # v0.12 SYSTEM: Zicsr / ecall / ebreak / mret
                f3 = d['f3']
                word = d['word']
                if f3 == 0:
                    if word == 0x00000073:      # ecall
                        raise Trap(0x10B, 0, rv=True, rvcode=11, rvtval=0)
                    if word == 0x00100073:      # ebreak
                        raise Trap(0x103, pc, rv=True, rvcode=3, rvtval=pc)
                    if word == 0x30200073:      # mret
                        ms = old.csr[C_MSTATUS]
                        mpie = (ms >> 7) & 1
                        new.csr[C_MSTATUS] = (ms & ~0x1888) | (mpie << 3) | \
                            0x80 | 0x1800
                        nextpc = old.csr[C_MEPC] & self.align_mask
                    else:
                        raise Trap(3, word, rv=True, rvcode=2, rvtval=word)
                else:
                    csr_addr = (word >> 20) & 0xFFF
                    if not self.csr_impl(csr_addr):
                        raise Trap(3, word, rv=True, rvcode=2, rvtval=word)
                    rs1 = d['rs1']
                    src = rs1 if f3 >= 5 else old.gpr(rs1)
                    opk = f3 & 3
                    do_write = (opk == 1) or (rs1 != 0)
                    oldv = self.csr_read(old, csr_addr)
                    if do_write:
                        if ((csr_addr >> 10) & 3) == 3:
                            raise Trap(3, word, rv=True, rvcode=2, rvtval=word)
                        if opk == 1:
                            wv = src
                        elif opk == 2:
                            wv = oldv | src
                        else:
                            wv = oldv & ~src
                        self.csr_write(new, csr_addr, wv & MASK32)
                    if rd:
                        new.setgpr(rd, oldv)

        # ---- execute P ops
        for k, d in p_ops:
            kind = d[0]
            if kind in ('pcmp.r', 'pcmp.i'):
                st_pcmp += 1
                _, cond, pd, rs1, x = d
                a = old.gpr(rs1)
                if kind == 'pcmp.r':
                    bv = old.gpr(x)
                else:
                    bv = x & MASK32
                c = (a == bv) if cond == 0 else (a != bv) if cond == 1 else \
                    (sext(a, 32) < sext(bv, 32)) if cond == 4 else \
                    (sext(a, 32) >= sext(bv, 32)) if cond == 5 else \
                    (a < bv) if cond == 6 else (a >= bv)
                new.setpred(pd, 1 if c else 0)
            elif kind == 'pop':
                st_pop += 1
                _, popop, pd, ps1, ps2 = d
                x1 = old.pred(ps1)
                x2 = old.pred(ps2)
                r = {0: x1 & x2, 1: x1 | x2, 2: x1 ^ x2, 3: 1 - x1,
                     4: x1, 5: x1 & (1 - x2), 6: x1 | (1 - x2)}[popop]
                new.setpred(pd, r)
            elif kind == 'psel':
                st_psel += 1
                _, pd, inv, rs1, rs2, rd = d
                p = old.pred(pd)
                if inv:
                    p ^= 1
                new.setgpr(rd, old.gpr(rs1) if p else old.gpr(rs2))

        # ---- execute X ops
        for k, d in x_ops:
            kind = d[0]
            if kind == 'win':
                st_win += 1
            elif kind == 'mova':
                st_mova += 1
            if kind == 'win':
                delta = d[1]
                wt = nextpc if win_pair_kind is not None else 0
                if delta == 0:
                    pass
                elif old.sreg[7] != 0:
                    # 虚拟模式：WIN±1 不移动 cw，触发 VWIN（cause 6，EINFO=delta）
                    raise Trap(6, delta & MASK32, winpair_tgt=wt)
                else:
                    ncw = old.cw + delta
                    if delta > 0 and ncw > 6:
                        raise Trap(1, k, winpair_tgt=wt)
                    if delta < 0 and ncw < 0:
                        raise Trap(2, k, winpair_tgt=wt)
                    if 0 <= ncw <= 6:
                        pending_cw = ncw
            elif kind == 'wait':
                pass
            elif kind == 'sys':
                tv = old.sreg[1]
                if tv != 0:
                    raise Trap(0x100 | d[1], d[1])
                raise Halt(d[1])
            elif kind == 'eret':
                nextpc = old.sreg[2] & self.align_mask
                pending_cw = old.sreg[6] & 7
            elif kind == 'srrd':
                _, rd, sreg = d
                if sreg == 0:
                    val = old.cw
                elif sreg == 5:
                    val = self.cycle & MASK32
                elif 192 <= sreg < 192 + APB_AREAS:
                    s = old.streams[sreg - 192]
                    val = (1 if s.active else 0) | (2 if s.done else 0) | (4 if s.err else 0)
                elif 64 <= sreg < 192 and (sreg - 64) // 4 < APB_AREAS:
                    val = old.sreg[sreg]
                elif 1 <= sreg <= 14:
                    val = old.sreg[sreg]
                else:
                    val = 0   # v0.15: reserved SREG (15, 16..63, 224..255) read 0
                new.setgpr(rd, val)
            elif kind == 'srwr':
                _, rs1, sreg = d
                val = old.gpr(rs1)
                if sreg == 0:
                    pending_cw = val & 7
                elif sreg == 5:
                    pass      # CYCLE: read-only alias, write ignored
                elif 192 <= sreg < 192 + APB_AREAS:
                    pass      # AAU_STATUS read-only
                elif 64 <= sreg < 192 and (sreg - 64) // 4 < APB_AREAS:
                    new.sreg[sreg] = val & MASK32
                elif 1 <= sreg <= 14:
                    new.sreg[sreg] = val & MASK32
                # else: v0.15 reserved SREG (15, 16..63, 224..255), write ignored
            elif kind == 'mova':
                _, rd, area, sx = d
                s = new.streams[area]
                if not s.fifo:
                    extra_stall += self.mem_stall  # had to wait for data
                    self.refill(s, self.mem)
                    if self.tm is not None:
                        self.timing_plan_new(area, s)
                    self.aau_pump(new)
                if not s.fifo:
                    self.stats['pf_under'] += 1
                    raise Trap(4, area)
                v = s.fifo.pop(0)
                self.stats['pf_consumed'] += 1
                if self.tm is not None:
                    self.tm.pf_consumed[area] += 1
                w = s.ctrl & 3
                if sx and w < 2:
                    v = sext(v, 8 << w) & MASK32
                new.setgpr(rd, v)
                self.refill(s, self.mem)
                if self.tm is not None:
                    self.timing_plan_new(area, s)
                self.aau_pump(new)
            elif kind == 'bap':
                _, rs1 = d
                if new.aau_on:
                    raise Trap(5, 0)
                start = old.gpr(rs1) & MASK32
                if start & 7:
                    raise Trap(5, 0)
                new.aau_on = True
                new.aau_done = False
                new.aau_err = False
                new.aau_start = start
                new.aau_pc = start
                new.aau_reg = [0] * 8
                new.aau_pf_active = False
                new.aau_pf_rem = 0
                self.aau_pump(new)
            elif kind == 'eap':
                new.aau_on = False
                new.aau_done = True
                new.aau_pf_active = False
            elif kind == 'setrot':
                _, nbase, nsize, ncur, pbase, psize, pcur = d
                new.sreg[8] = nbase & MASK32
                new.sreg[9] = nsize & MASK32
                new.sreg[10] = ncur & MASK32
                new.sreg[11] = pbase & MASK32
                new.sreg[12] = psize & MASK32
                new.sreg[13] = pcur & MASK32
            elif kind == 'rot':
                flags = d[1]
                if branch_taken:
                    adv_num = (flags >> 1) & 1
                    adv_pred = (flags >> 3) & 1
                else:
                    adv_num = flags & 1
                    adv_pred = (flags >> 2) & 1
                if adv_num:
                    sz = old.sreg[9]
                    if rot_num_valid(old.sreg):
                        new.sreg[10] = (old.sreg[10] + 1) % sz
                if adv_pred:
                    sz = old.sreg[12]
                    if rot_pred_valid(old.sreg):
                        new.sreg[13] = (old.sreg[13] + 1) % sz
            elif kind == 'pfstrm':
                area = d[1]
                if area >= APB_AREAS:
                    raise Trap(5, area)
                self.stats['pf_areas'] |= 1 << area
                if old.streams[area].active:
                    raise Trap(5, area)
                base = old.sreg[64 + 4 * area + 0]
                stride = old.sreg[64 + 4 * area + 1]
                count = old.sreg[64 + 4 * area + 2]
                ctrl = old.sreg[64 + 4 * area + 3]
                if (ctrl & 3) == 3:
                    raise Trap(5, area)
                s = new.streams[area]
                s.fifo = []
                s.active = True
                s.done = False
                s.err = False
                s.base = base & MASK32
                s.stride = stride & MASK32
                s.count = count & MASK32
                s.nxt = 0
                s.ctrl = ctrl
                if self.tm is not None:
                    self.timing_reset_stream(area)
                self.refill(s, self.mem)
                if self.tm is not None:
                    self.timing_plan_new(area, s)
            elif kind == 'pfend':
                s = new.streams[d[1]]
                s.active = False
                s.done = True

        # ---- commit
        if pending_cw is not None:
            new.cw = pending_cw
        new.pc = nextpc
        for addr, byte in stores:
            # v0.15: platform RAM only; writes outside RAM (non-MMIO) are ignored
            if BASE <= addr < BASE + MEM_SIZE:
                self.mem[addr] = byte
        for addr, size, val in dev_stores:
            self.dev_write(new, addr, size, val)
        self.uart_pos += self.uart_pending   # v0.14: pop committed RBR reads
        if self.uart_pos > len(self.uart_in):
            self.uart_pos = len(self.uart_in)
        self.uart_pending = 0
        self.st = new
        if self.tm is not None and plan is not None:
            self.last_issue = plan['issue']
            self.cycle = self.timing_commit(plan, nextpc, branch_taken)
        else:
            self.last_issue = self.cycle
            self.cycle += 1 + extra_stall + (self.mem_stall if bundle_mem else 0)
        nlane = len(bops) + len(p_ops) + len(x_ops)
        self.instret += nlane
        st = self.stats
        st['bundles'] += 1
        st['lanes'] += nlane
        st['bcc'] += st_bcc
        st['jal'] += st_jal
        st['jalr'] += st_jalr
        st['taken'] += st_taken
        st['guarded'] += st_guarded
        st['guarded_nop'] += st_guarded_nop
        st['pcmp'] += st_pcmp
        st['psel'] += st_psel
        st['pop'] += st_pop
        st['win'] += st_win
        st['loads'] += st_loads
        st['stores'] += st_stores
        st['mova'] += st_mova

    def legacy_to_rv(self, t):
        """旧 VSA 异常 -> RISC-V mcause 映射（仅在 mtvec 已设置且 TRAPVEC=0 时）。"""
        if t.cause >= 0x100:
            code = t.cause & 0xFFF
            return (11 if code == 1 else (3 if code == 0 else 11)), t.info
        return 2, 0

    def run(self, max_steps=200000, trace=0, trace_fp=None):
        while not self.halted and self.cycle < max_steps:
            pc0 = self.st.pc
            # v0.13: 机器定时器中断在 bundle 边界采样，优先于下一条 bundle
            if self.interrupt_pending(self.st):
                if self.st.csr[C_MTVEC] == 0:
                    self.halted = True
                    self.error = True
                    self.exit_code = 0x80000007
                    break
                self.take_rv_trap(self.st, self.st.pc, 0x80000007, 0)
                continue
            cyc0 = self.cycle
            try:
                self.step()
            except Halt as h:
                self.halted = True
                self.exit_code = h.code
                self.error = (h.code != 0)
                break
            except Trap as t:
                tv = self.st.sreg[1]
                mtvec = self.st.csr[C_MTVEC]
                if t.rv:
                    if mtvec != 0:
                        self.take_rv_trap(self.st, pc0, t.rvcode, t.rvtval)
                    else:
                        self.halted = True
                        self.error = True
                        self.exit_code = t.rvcode
                        self.last_trap = t
                        break
                elif tv != 0:
                    old = self.st.clone()
                    old.sreg[2] = pc0
                    old.sreg[3] = t.cause
                    old.sreg[4] = t.info & MASK32
                    old.sreg[6] = old.cw
                    old.cw = 7
                    old.winpair_tgt = t.winpair_tgt & MASK32
                    old.pc = tv & self.align_mask
                    self.st = old
                elif mtvec != 0:
                    code, tval = self.legacy_to_rv(t)
                    self.st.winpair_tgt = t.winpair_tgt & MASK32
                    self.take_rv_trap(self.st, pc0, code, tval)
                else:
                    self.halted = True
                    self.error = True
                    self.exit_code = t.cause
                    self.last_trap = t
                    break
            else:
                # v0.15: --trace-pc FILE; committed bundles only (trap/halt or
                # interrupt entry does not commit a bundle and is not logged).
                if trace_fp is not None:
                    trace_fp.write('pc=%08x cycle=%d\n' % (pc0, self.last_issue))
            if trace and self.cycle <= trace:
                print('  [%5d] pc=%08x' % (self.cycle, pc0))
        if not self.halted:
            self.error = True
            self.exit_code = -1
        return self.exit_code


def main():
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest='cmd', required=True)
    a = sub.add_parser('asm')
    a.add_argument('src')
    a.add_argument('-o', '--output', required=True)
    a.add_argument('--list', action='store_true')
    a.add_argument('--base', default='0x80000000')
    a.add_argument('-p', '--pack', action='store_true',
                   help='flat source: pack independent instructions into bundles')
    a.add_argument('--width', type=int, choices=VALID_WIDTHS, default=None,
                   help='package width in bits: 256 (default) or 128 '
                        '(VSA32-128, 2B+1P+1X, 16B packages; env VSA32_WIDTH)')
    a.add_argument('--win-pair-no-calls', action='store_true',
                   help='experiment only: keep paired returns but fall back '
                        'every call candidate to the old entry')
    r = sub.add_parser('run')
    r.add_argument('bin')
    r.add_argument('--trace', type=int, default=0)
    r.add_argument('--max', type=int, default=200000)
    r.add_argument('--mem-stall', type=int, default=None,
                   help='stall cycles per executed B-lane LOAD/STORE bundle '
                        'and per MOVA on an empty FIFO (default: env '
                        'VSA32_MEM_STALL or 0; 0 = baseline timing)')
    r.add_argument('--stats', action='store_true',
                   help='print dynamic execution statistics after the run '
                        '(default: env VSA32_STATS=1 or off)')
    r.add_argument('--input', default=None,
                   help='UART16550 RX input stream: file of bytes, or "-" '
                        'for stdin (default: env VSA32_INPUT; empty stream '
                        'when unset, RBR=0/LSR.DR=0, old behavior unchanged)')
    r.add_argument('--trace-pc', default=None, metavar='FILE',
                   help='v0.15: write one line per committed bundle '
                        '("pc=XXXXXXXX cycle=N", cycle = bundle start cycle)')
    r.add_argument('--width', type=int, choices=VALID_WIDTHS, default=None,
                   help='package width in bits: 256 (default) or 128 '
                        '(VSA32-128; env VSA32_WIDTH)')
    r.add_argument('--timing', action='store_true',
                   help='enable the optional 5/6-stage pipeline timing model '
                        '(default: off; env VSA32_TIMING=1)')
    r.add_argument('--pipe', type=int, choices=(5, 6), default=None,
                   help='pipeline depth for --timing (5 default, 6 optional)')
    r.add_argument('--branch-resolve', choices=('ex', 'mem'), default=None,
                   help='branch resolution stage for --timing (default ex)')
    r.add_argument('--mem-profile', choices=('sram', 'ysyx', 'psram', 'flash'),
                   default=None,
                   help='memory latency profile for --timing (default ysyx: '
                        'if=1 load=48 store=36, from ysyxSoC RTL)')
    r.add_argument('--if-latency', type=int, default=None)
    r.add_argument('--load-latency', type=int, default=None)
    r.add_argument('--store-latency', type=int, default=None)
    r.add_argument('--mul-latency', type=int, default=None)
    r.add_argument('--div-latency', type=int, default=None)
    r.add_argument('--pf-latency', type=int, default=None)
    r.add_argument('--pf-port', choices=('shared', 'separate'), default=None)
    r.add_argument('--pf-engine', choices=('pipelined', 'serial'), default=None,
                   help='prefetch engine memory model (default pipelined: '
                        '1 request/cycle, latency pf_lat; serial = one '
                        'transaction at a time)')
    r.add_argument('--pipe-fill', action='store_true',
                   help='include initial pipeline fill (pipe depth cycles) in --timing')
    r.add_argument('--wb-ports', type=int, default=None,
                   help='GPR writeback ports for --timing (0 = unconstrained, default)')
    r.add_argument('--branch-model',
                   choices=('ideal', 'static', 'real', 'calibrated'),
                   default=None,
                   help='branch prediction model for --timing (default real)')
    r.add_argument('--branch-profile', default=None,
                   help='calibration profile (coremark/microbench/dhrystone/generic)')
    r.add_argument('--lc-entries', type=int, default=None,
                   help='loop-counter entries (default 4, 0 disables)')
    for parser in (a, r):
        pair = parser.add_mutually_exclusive_group()
        pair.add_argument('--win-pair', dest='win_pair', action='store_true',
                          help='启用调用、返回与切窗同包（128 位显式包默认启用）')
        pair.add_argument('--no-win-pair', dest='win_pair', action='store_false',
                          help='关闭切窗同包，采用独占切窗协议')
        parser.set_defaults(win_pair=None)
    args = ap.parse_args()
    try:
        width = default_width(args.width)
    except ValueError as ex:
        ap.error(str(ex))
    win_pair = args.win_pair
    if win_pair is None:
        win_pair = (width == 128 and not getattr(args, 'pack', False)
                    and os.environ.get('VSA32_WIN_PAIR') != '0')
    no_calls_env = os.environ.get('VSA32_WIN_PAIR_NO_CALLS', '')
    win_pair_no_calls = bool(
        (getattr(args, 'win_pair_no_calls', False)) or
        (no_calls_env not in ('', '0')))
    if win_pair and width != 128:
        ap.error('--win-pair requires --width 128')
    if win_pair_no_calls and not win_pair:
        ap.error('--win-pair-no-calls requires --win-pair')
    if args.cmd == 'asm':
        base = int(args.base, 0)
        text = open(args.src, encoding='utf-8').read()
        try:
            image, laddr, listing, bundles = assemble(
                text, base, args.pack, width, win_pair=win_pair,
                win_pair_no_calls=win_pair_no_calls)
        except AsmError as ex:
            print('ASM ERROR:', ex)
            return 1
        open(args.output, 'wb').write(image)
        print('assembled %d bundles, %d bytes' % (len(bundles), len(image)))
        if args.list:
            for line in listing:
                print('  ' + line)
        return 0
    else:
        img = open(args.bin, 'rb').read()
        ms = args.mem_stall
        if ms is None:
            try:
                ms = int(os.environ.get('VSA32_MEM_STALL', '0') or '0')
            except ValueError:
                ms = 0
        if ms is None or ms < 0:
            ms = 0
        inp = args.input
        if inp is None:
            inp = os.environ.get('VSA32_INPUT') or None
        uart_in = b''
        if inp is not None:
            try:
                if inp == '-':
                    uart_in = sys.stdin.buffer.read()
                else:
                    with open(inp, 'rb') as fi:
                        uart_in = fi.read()
            except OSError:
                print('ERROR: cannot open input file: %s' % inp,
                      file=sys.stderr)
                return 1
        # ---- optional timing model configuration
        tcfg = default_timing_cfg()
        tenv = os.environ.get('VSA32_TIMING', '')
        tcfg['enabled'] = bool(args.timing or (tenv not in ('', '0')))
        if tcfg['enabled']:
            prof = args.mem_profile or os.environ.get('VSA32_MEM_PROFILE') or 'ysyx'
            if prof not in TIMING_PROFILES:
                prof = 'ysyx'
            tcfg['profile'] = prof
            il, ll, sl = TIMING_PROFILES[prof]
            tcfg['if_lat'], tcfg['load_lat'], tcfg['store_lat'] = il, ll, sl
            if args.pipe is not None:
                tcfg['pipe'] = args.pipe
            elif os.environ.get('VSA32_PIPE'):
                tcfg['pipe'] = int(os.environ['VSA32_PIPE'])
            if args.branch_resolve is not None:
                tcfg['resolve'] = args.branch_resolve
            if args.if_latency is not None:
                tcfg['if_lat'] = args.if_latency
            if args.load_latency is not None:
                tcfg['load_lat'] = args.load_latency
            if args.store_latency is not None:
                tcfg['store_lat'] = args.store_latency
            if args.mul_latency is not None:
                tcfg['mul_lat'] = args.mul_latency
            if args.div_latency is not None:
                tcfg['div_lat'] = args.div_latency
            tcfg['pf_lat'] = (args.pf_latency if args.pf_latency is not None
                              else tcfg['load_lat'])
            if args.pf_port is not None:
                tcfg['pf_port'] = args.pf_port
            if args.pf_engine is not None:
                tcfg['pf_serial'] = 1 if args.pf_engine == 'serial' else 0
            if args.pipe_fill:
                tcfg['pipe_fill'] = 1
            if args.wb_ports is not None:
                tcfg['wb_ports'] = max(0, args.wb_ports)
            if args.branch_model is not None:
                tcfg['branch_model'] = args.branch_model
            if args.branch_profile is not None:
                tcfg['branch_profile'] = args.branch_profile
            if args.lc_entries is not None:
                tcfg['lc_entries'] = args.lc_entries
        sim = VsaSim(img, mem_stall=ms, uart_input=uart_in, width=width,
                     timing=tcfg if tcfg['enabled'] else None,
                     win_pair=win_pair)
        trace_fp = None
        if args.trace_pc:
            try:
                trace_fp = open(args.trace_pc, 'w', encoding='ascii')
            except OSError:
                print('ERROR: cannot open trace file: %s' % args.trace_pc,
                      file=sys.stderr)
                return 1
        code = sim.run(args.max, args.trace, trace_fp=trace_fp)
        if trace_fp is not None:
            trace_fp.close()
        print('cycles=%d  exit=%s  halted=%s  error=%s' %
              (sim.cycle, code, sim.halted, sim.error))
        if sim.error and sim.exit_code is not None and sim.exit_code > 0:
            t = getattr(sim, 'last_trap', None)
            if t is not None:
                print('trap cause=%d info=%d' % (t.cause, t.info))
        want_stats = args.stats or (
            os.environ.get('VSA32_STATS', '') not in ('', '0'))
        if want_stats:
            s = sim.stats
            avg = (s['lanes'] / s['bundles']) if s['bundles'] else 0.0
            print('stats: bundles=%d lanes=%d avg=%.2f bcc=%d jal=%d jalr=%d '
                  'taken=%d guarded=%d guarded_nop=%d pcmp=%d psel=%d pop=%d '
                  'win=%d loads=%d stores=%d mova=%d' % (
                      s['bundles'], s['lanes'], avg, s['bcc'], s['jal'],
                      s['jalr'], s['taken'], s['guarded'], s['guarded_nop'],
                      s['pcmp'], s['psel'], s['pop'], s['win'], s['loads'],
                      s['stores'], s['mova']))
            if sim.tm is not None:
                tm = sim.tm
                print('timing: pipe=%d resolve=%s profile=%s if_lat=%d '
                      'load_lat=%d store_lat=%d mul_lat=%d div_lat=%d '
                      'pf_lat=%d pf_port=%s pf_engine=%s wb_ports=%d '
                      'pipe_fill=%d branch_model=%s lc_entries=%d' % (
                          tm.pipe, sim.tm_cfg.get('resolve', 'ex'),
                          sim.tm_cfg.get('profile', 'custom'), tm.if_lat,
                          tm.load_lat, tm.store_lat, tm.mul_lat, tm.div_lat,
                          tm.pf_lat, tm.pf_port,
                          'serial' if tm.pf_serial else 'pipelined',
                          tm.wb_ports, tm.pipe_fill,
                          sim.tm_cfg.get('branch_model', 'real'),
                          tm.bp.lc_n))
                ts = tm.stats
                print('timing_cycles: base=%d fill=%d fetch=%d loaduse=%d '
                      'muldiv=%d wb=%d serialize=%d other=%d memport=%d '
                      'mova=%d branch=%d redirect=%d' % (
                          ts['base'], ts['fill'], ts['fetch'], ts['loaduse'],
                          ts['muldiv'], ts['wb'], ts['serialize'], ts['other'],
                          ts['memport'], ts['mova'], ts['branch'],
                          ts['redirect']))
                print('apb: refills=%d full=%d max_fifo=%d aau_bp=%d '
                      'areas=0x%x requests=%d bytes=%d consumed=%d underrun=%d '
                      'errors=%d' % (
                          s['pf_refills'], s['pf_full'], s['pf_max_fifo'],
                          s['aau_bp'], s['pf_areas'], s['pf_requests'],
                          s['pf_bytes'], s['pf_consumed'], s['pf_under'],
                          s['pf_errors']))
                bs = tm.bp.stats
                print('branch: bcc_n=%d bcc_dir=%d bcc_tgt=%d bcc_tot=%d '
                      'jal_n=%d jal_dir=%d jal_tgt=%d jal_tot=%d '
                      'ret_n=%d ret_dir=%d ret_tgt=%d ret_tot=%d '
                      'ind_n=%d ind_dir=%d ind_tgt=%d ind_tot=%d '
                      'mispred=%d flush=%d lc_hit=%d lc_used=%d lc_ok=%d '
                      'lc_upd=%d' % (
                          bs['bcc_n'], bs['bcc_dir'], bs['bcc_tgt'], bs['bcc_tot'],
                          bs['jal_n'], bs['jal_dir'], bs['jal_tgt'], bs['jal_tot'],
                          bs['ret_n'], bs['ret_dir'], bs['ret_tgt'], bs['ret_tot'],
                          bs['ind_n'], bs['ind_dir'], bs['ind_tgt'], bs['ind_tot'],
                          bs['mispred'], bs['flush_cycles'], bs['lc_hit'],
                          bs['lc_used'], bs['lc_used_ok'], bs['lc_upd']))
        return 0 if (sim.halted and code == 0) else 2


if __name__ == '__main__':
    sys.exit(main())
