# SETROT ISA test: one X-lane instruction writes all six rotation SREGs.
_start:
    setrot 0, 8, 3, 8, 16, 5
    srrd g1, rot_num_base
    li g6, 0
    bne g1, g6, fail1
    srrd g1, rot_num_size
    li g6, 8
    bne g1, g6, fail2
    srrd g1, rot_num_cur
    li g6, 3
    bne g1, g6, fail3
    srrd g1, rot_pred_base
    li g6, 8
    bne g1, g6, fail4
    srrd g1, rot_pred_size
    li g6, 16
    bne g1, g6, fail5
    srrd g1, rot_pred_cur
    li g6, 5
    bne g1, g6, fail6
    setrot 0, 0, 0, 0, 0, 0
    srrd g1, rot_num_size
    bne g1, g0, fail7
    srrd g1, rot_pred_size
    bne g1, g0, fail8
    srrd g1, rot_pred_cur
    bne g1, g0, fail9
    sys 0
fail1: sys 1
fail2: sys 2
fail3: sys 3
fail4: sys 4
fail5: sys 5
fail6: sys 6
fail7: sys 7
fail8: sys 8
fail9: sys 9
