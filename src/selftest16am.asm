.include "src/selftest16common.inc"

# Batch AM: snow_layer, lava_decay, bee_anger, pumpkin_carve

.section .rodata
m_cre:      .asciz "am.create.nonnull"
m_zero:     .asciz "am.create.zero"
m_clr:      .asciz "am.clear.zero"
m_gn:       .asciz "am.null.get_m1"
m_gn0:      .asciz "am.null.bool0"
m_actn:     .asciz "am.null.act0"
m_rsn:      .asciz "am.null.reset0"
m_cpn:      .asciz "am.copy.null0"
m_cp:       .asciz "am.copy.1"
m_eq:       .asciz "am.copy.equals1"
m_eq0:      .asciz "am.mutated.equals0"
m_cp2:      .asciz "am.copy.restore1"
m_sern:     .asciz "am.ser.null0"
m_serc:     .asciz "am.ser.cap23_0"
m_ser:      .asciz "am.ser.len24"
m_mg:       .asciz "am.ser.magic"
m_r12:      .asciz "am.ser.res12_0"
m_r16:      .asciz "am.ser.res16_0"
m_r20:      .asciz "am.ser.res20_0"
m_den:      .asciz "am.deser.len23_0"
m_dem:      .asciz "am.deser.magic0"
m_dv:       .asciz "am.deser.badval0"
m_de:       .asciz "am.deser.ok"
m_deeq:     .asciz "am.deser.equals1"

n_sn_l1:    .asciz "snow.layers1"
n_sn_m0:    .asciz "snow.melting0"
n_sn_im0:   .asciz "snow.is_melting0"
n_sn_ad:    .asciz "snow.add_1"
n_sn_l8:    .asciz "snow.layers8"
n_sn_ad0:   .asciz "snow.add_at8_0"
n_sn_sm:    .asciz "snow.start_melt1"
n_sn_m1:    .asciz "snow.melting1"
n_sn_sm2:   .asciz "snow.start_again0"
n_sn_l7:    .asciz "snow.layers7"
n_sn_l1b:   .asciz "snow.layers1_melting"
n_sn_done:  .asciz "snow.melt_last_tick1"
n_sn_l0:    .asciz "snow.layers0"
n_sn_m0b:   .asciz "snow.melting0_end"
n_sn_tk0:   .asciz "snow.tick_idle0"
n_sn_rst:   .asciz "snow.reset1"
n_sn_sm3:   .asciz "snow.start_melt_again1"
n_sn_sg1:   .asciz "snow.ser.layers1"
n_sn_sg2:   .asciz "snow.ser.melting1"
n_sn_sb1:   .asciz "snow.ser.layers0_melting1_0"
n_sn_sb2:   .asciz "snow.ser.layers9_0"

n_lv_dc:    .asciz "lava.decay1"
n_lv_l7:    .asciz "lava.after1_level7"
n_lv_l0:    .asciz "lava.level0"
n_lv_dc0:   .asciz "lava.decay_at0_0"
n_lv_ss:    .asciz "lava.set_source1"
n_lv_l8:    .asciz "lava.level8"
n_lv_ss0:   .asciz "lava.set_source_again0"
n_lv_sf:    .asciz "lava.set_falling1_1"
n_lv_f1:    .asciz "lava.falling1"
n_lv_sf0:   .asciz "lava.set_falling1_again0"
n_lv_sf2:   .asciz "lava.set_falling2_same1_0"
n_lv_sfoff: .asciz "lava.set_falling0_1"
n_lv_f0:    .asciz "lava.falling0"
n_lv_sg1:   .asciz "lava.ser.level7"
n_lv_sg2:   .asciz "lava.ser.falling1"
n_lv_sb1:   .asciz "lava.ser.level9_0"
n_lv_sb2:   .asciz "lava.ser.falling2_0"

n_ba_st:    .asciz "beeanger.set10_1"
n_ba_a10:   .asciz "beeanger.anger10"
n_ba_st2:   .asciz "beeanger.set10_again0"
n_ba_st21:  .asciz "beeanger.set21_0"
n_ba_a1:    .asciz "beeanger.after9_anger1"
n_ba_done:  .asciz "beeanger.10th_tick1"
n_ba_a0:    .asciz "beeanger.anger0"
n_ba_cl0:   .asciz "beeanger.calm_when0_0"
n_ba_st5:   .asciz "beeanger.set5_1"
n_ba_cl1:   .asciz "beeanger.calm1"
n_ba_cl2:   .asciz "beeanger.calm_again0"
n_ba_set20: .asciz "beeanger.set20_1"
n_ba_sg:    .asciz "beeanger.ser.anger20"
n_ba_sb:    .asciz "beeanger.ser.anger21_0"

n_pk_c0:    .asciz "pumpkin.carved0"
n_pk_ic0:   .asciz "pumpkin.is_carved0"
n_pk_cv4:   .asciz "pumpkin.carve4_0"
n_pk_cv2:   .asciz "pumpkin.carve2_1"
n_pk_ic1:   .asciz "pumpkin.is_carved1"
n_pk_c1:    .asciz "pumpkin.carved1"
n_pk_f2:    .asciz "pumpkin.face2"
n_pk_cv1:   .asciz "pumpkin.carve_again0"
n_pk_sg1:   .asciz "pumpkin.ser.carved1"
n_pk_sg2:   .asciz "pumpkin.ser.face2"
n_pk_sb1:   .asciz "pumpkin.ser.carved2_0"
n_pk_sb2:   .asciz "pumpkin.ser.carved0_face1_0"

.text
.global selftest16am_main
.type selftest16am_main, @function
selftest16am_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# snow_layer
    call    snow_layer_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Lam1
    X1      snow_layer_get_layers, n_sn_l1, 1
    X1      snow_layer_get_melting, n_sn_m0, 0
    X1      snow_layer_is_melting, n_sn_im0, 0
    X1      snow_layer_tick, m_zero, 0
    mov     r14d, 7
.Lam_sn_l1:
    mov     rdi, r13
    call    snow_layer_add
    dec     r14d
    jnz     .Lam_sn_l1
    X1      snow_layer_get_layers, n_sn_l8, 8
    X1      snow_layer_add, n_sn_ad0, 0
    X1      snow_layer_start_melt, n_sn_sm, 1
    X1      snow_layer_get_melting, n_sn_m1, 1
    X1      snow_layer_is_melting, n_sn_m1, 1
    X1      snow_layer_start_melt, n_sn_sm2, 0
    mov     r14d, 1
    mov     rdi, r13
    call    snow_layer_tick
    X1      snow_layer_get_layers, n_sn_l7, 7
    mov     r14d, 6
.Lam_sn_l2:
    mov     rdi, r13
    call    snow_layer_tick
    dec     r14d
    jnz     .Lam_sn_l2
    X1      snow_layer_get_layers, n_sn_l1b, 1
    X1      snow_layer_tick, n_sn_done, 1
    X1      snow_layer_get_layers, n_sn_l0, 0
    X1      snow_layer_get_melting, n_sn_m0b, 0
    X1      snow_layer_tick, n_sn_tk0, 0
    X1      snow_layer_start_melt, n_sn_tk0, 0
    X1N     snow_layer_get_layers, m_gn, -1
    X1N     snow_layer_get_melting, m_gn, -1
    X1N     snow_layer_is_melting, m_gn0, 0
    X1N     snow_layer_add, m_actn, 0
    X1N     snow_layer_start_melt, m_actn, 0
    X1N     snow_layer_tick, m_actn, -1
    X1N     snow_layer_reset, m_rsn, 0
    X1      snow_layer_reset, n_sn_rst, 1
    X1      snow_layer_start_melt, n_sn_sm3, 1
    call    snow_layer_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    snow_layer_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    snow_layer_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    snow_layer_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    snow_layer_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    snow_layer_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    snow_layer_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   snow_layer_serialize, m_sern, 0
    XSERC   snow_layer_serialize, m_serc, 0
    XSER    snow_layer_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x314C4E53
    XWORD   n_sn_sg1, 4, 1
    XWORD   n_sn_sg2, 8, 1
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 0
    XSER    snow_layer_serialize, n_sn_sb1, 0
    mov     dword ptr [r13 + 0], 9
    mov     dword ptr [r13 + 4], 0
    XSER    snow_layer_serialize, n_sn_sb2, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 1
    XDEN    snow_layer_deserialize, m_den
    XDMG    snow_layer_deserialize, m_dem, 0x314C4E54
    XDVAL   snow_layer_deserialize, 8, 1, m_dv
    XSER    snow_layer_serialize, m_ser, 24
    XDOK    snow_layer_deserialize, m_de
    mov     rdi, r12
    mov     rsi, r13
    call    snow_layer_equals
    mov     edi, eax
    XRAW    m_deeq, 1
    mov     rdi, r13
    call    snow_layer_clear
    X1      snow_layer_get_layers, m_clr, 0
    X1      snow_layer_get_melting, m_clr, 0
.Lam1:

# lava_decay
    call    lava_decay_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Lam2
    X1      lava_decay_get_level, n_lv_l8, 8
    X1      lava_decay_get_falling, m_zero, 0
    X1      lava_decay_decay, n_lv_dc, 1
    X1      lava_decay_get_level, n_lv_l7, 7
    mov     r14d, 6
.Lam_lv_l1:
    mov     rdi, r13
    call    lava_decay_decay
    dec     r14d
    jnz     .Lam_lv_l1
    X1      lava_decay_get_level, m_zero, 1
    X1      lava_decay_decay, m_zero, 1
    X1      lava_decay_get_level, n_lv_l0, 0
    X1      lava_decay_decay, n_lv_dc0, 0
    X1      lava_decay_set_source, n_lv_ss, 1
    X1      lava_decay_get_level, n_lv_l8, 8
    X1      lava_decay_set_source, n_lv_ss0, 0
    X2      lava_decay_set_falling, 1, n_lv_sf, 1
    X1      lava_decay_get_falling, n_lv_f1, 1
    X2      lava_decay_set_falling, 1, n_lv_sf0, 0
    X2      lava_decay_set_falling, 2, n_lv_sf2, 0
    X2      lava_decay_set_falling, 0, n_lv_sfoff, 1
    X1      lava_decay_get_falling, n_lv_f0, 0
    X1N     lava_decay_get_level, m_gn, -1
    X1N     lava_decay_get_falling, m_gn, -1
    X1N     lava_decay_decay, m_actn, 0
    X1N     lava_decay_set_source, m_actn, 0
    X2N     lava_decay_set_falling, 1, m_actn, 0
    X1N     lava_decay_reset, m_rsn, 0
    X1      lava_decay_decay, n_lv_dc, 1
    X2      lava_decay_set_falling, 1, n_lv_sf, 1
    call    lava_decay_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    lava_decay_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    lava_decay_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    lava_decay_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    lava_decay_decay
    mov     rdi, rbx
    mov     rsi, r13
    call    lava_decay_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    lava_decay_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   lava_decay_serialize, m_sern, 0
    XSERC   lava_decay_serialize, m_serc, 0
    XSER    lava_decay_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x3144564C
    XWORD   n_lv_sg1, 4, 7
    XWORD   n_lv_sg2, 8, 1
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 9
    XSER    lava_decay_serialize, n_lv_sb1, 0
    mov     dword ptr [r13 + 0], 7
    mov     dword ptr [r13 + 4], 2
    XSER    lava_decay_serialize, n_lv_sb2, 0
    mov     dword ptr [r13 + 4], 1
    XDEN    lava_decay_deserialize, m_den
    XDMG    lava_decay_deserialize, m_dem, 0x3144564D
    XDVAL   lava_decay_deserialize, 4, 9, m_dv
    XSER    lava_decay_serialize, m_ser, 24
    XDOK    lava_decay_deserialize, m_de
    mov     rdi, r12
    mov     rsi, r13
    call    lava_decay_equals
    mov     edi, eax
    XRAW    m_deeq, 1
    mov     rdi, r13
    call    lava_decay_clear
    X1      lava_decay_get_level, m_clr, 0
    X1      lava_decay_get_falling, m_clr, 0
.Lam2:

# bee_anger
    call    bee_anger_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Lam3
    X1      bee_anger_get_anger, m_zero, 0
    X2      bee_anger_set, 10, n_ba_st, 1
    X1      bee_anger_get_anger, n_ba_a10, 10
    X2      bee_anger_set, 10, n_ba_st2, 0
    X2      bee_anger_set, 21, n_ba_st21, 0
    mov     r14d, 9
.Lam_ba_l1:
    mov     rdi, r13
    call    bee_anger_tick
    dec     r14d
    jnz     .Lam_ba_l1
    X1      bee_anger_get_anger, n_ba_a1, 1
    X1      bee_anger_tick, n_ba_done, 1
    X1      bee_anger_get_anger, n_ba_a0, 0
    X1      bee_anger_tick, m_zero, 0
    X1      bee_anger_calm, n_ba_cl0, 0
    X2      bee_anger_set, 5, n_ba_st5, 1
    X1      bee_anger_calm, n_ba_cl1, 1
    X1      bee_anger_calm, n_ba_cl2, 0
    X1N     bee_anger_get_anger, m_gn, -1
    X2N     bee_anger_set, 1, m_actn, 0
    X1N     bee_anger_calm, m_actn, 0
    X1N     bee_anger_tick, m_actn, -1
    X1N     bee_anger_reset, m_rsn, 0
    X2      bee_anger_set, 20, n_ba_set20, 1
    call    bee_anger_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    bee_anger_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    bee_anger_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    bee_anger_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    bee_anger_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    bee_anger_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    bee_anger_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   bee_anger_serialize, m_sern, 0
    XSERC   bee_anger_serialize, m_serc, 0
    XSER    bee_anger_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x314E4142
    XWORD   n_ba_sg, 4, 20
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 21
    XSER    bee_anger_serialize, n_ba_sb, 0
    mov     dword ptr [r13 + 0], 20
    XDEN    bee_anger_deserialize, m_den
    XDMG    bee_anger_deserialize, m_dem, 0x314E4143
    XDVAL   bee_anger_deserialize, 4, 21, m_dv
    XSER    bee_anger_serialize, m_ser, 24
    XDOK    bee_anger_deserialize, m_de
    mov     rdi, r12
    mov     rsi, r13
    call    bee_anger_equals
    mov     edi, eax
    XRAW    m_deeq, 1
    mov     rdi, r13
    call    bee_anger_clear
    X1      bee_anger_get_anger, m_clr, 0
.Lam3:

# pumpkin_carve
    call    pumpkin_carve_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Lam4
    X1      pumpkin_carve_get_carved, n_pk_c0, 0
    X1      pumpkin_carve_get_face, m_zero, 0
    X1      pumpkin_carve_is_carved, n_pk_ic0, 0
    X2      pumpkin_carve_carve, 4, n_pk_cv4, 0
    X2      pumpkin_carve_carve, 2, n_pk_cv2, 1
    X1      pumpkin_carve_is_carved, n_pk_ic1, 1
    X1      pumpkin_carve_get_carved, n_pk_c1, 1
    X1      pumpkin_carve_get_face, n_pk_f2, 2
    X2      pumpkin_carve_carve, 1, n_pk_cv1, 0
    X1N     pumpkin_carve_get_carved, m_gn, -1
    X1N     pumpkin_carve_get_face, m_gn, -1
    X1N     pumpkin_carve_is_carved, m_gn0, 0
    X2N     pumpkin_carve_carve, 0, m_actn, 0
    X1N     pumpkin_carve_reset, m_rsn, 0
    call    pumpkin_carve_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    pumpkin_carve_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    pumpkin_carve_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    pumpkin_carve_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    pumpkin_carve_reset
    mov     rdi, rbx
    mov     rsi, r13
    call    pumpkin_carve_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    pumpkin_carve_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   pumpkin_carve_serialize, m_sern, 0
    XSERC   pumpkin_carve_serialize, m_serc, 0
    XSER    pumpkin_carve_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x31434B50
    XWORD   n_pk_sg1, 4, 1
    XWORD   n_pk_sg2, 8, 2
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 2
    XSER    pumpkin_carve_serialize, n_pk_sb1, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    XSER    pumpkin_carve_serialize, n_pk_sb2, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 2
    XDEN    pumpkin_carve_deserialize, m_den
    XDMG    pumpkin_carve_deserialize, m_dem, 0x31434B51
    XDVAL   pumpkin_carve_deserialize, 4, 2, m_dv
    XSER    pumpkin_carve_serialize, m_ser, 24
    XDOK    pumpkin_carve_deserialize, m_de
    mov     rdi, r12
    mov     rsi, r13
    call    pumpkin_carve_equals
    mov     edi, eax
    XRAW    m_deeq, 1
    mov     rdi, r13
    call    pumpkin_carve_clear
    X1      pumpkin_carve_get_carved, m_clr, 0
    X1      pumpkin_carve_get_face, m_clr, 0
.Lam4:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
