# VSA32 v0.8 crt0 (explicit bundles) + TRAPVEC handler installation.
# User windows cw 0..6; cw=7 reserved for the virtual-window handler _vwin_trap.
# Exit path clears TRAPVEC in the same bundle as the branch; SYS sees it cleared.
_start:
    lui  o6, 0x80100 | auipc_hi g1, _vwin_trap
    addi_lo g1, g1, _vwin_trap
    jal r15, main | srwr trapvec, g1
    beq  o0, g0, ok | srwr trapvec, g0
    sys  1
ok:
    sys  0
