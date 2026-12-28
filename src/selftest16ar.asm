.include "src/selftest16common.inc"

# Batch AR: dripstone_tip, cactus_grow, mangrove_propagule, big_dripleaf_tilt

.section .rodata
m_cre:      .asciz "ar.create.nonnull"
m_zero:     .asciz "ar.create.zero"
m_clr:      .asciz "ar.clear.zero"
m_gn:       .asciz "ar.null.get_m1"
m_gn0:      .asciz "ar.null.bool0"
m_actn:     .asciz "ar.null.act0"
m_rsn:      .asciz "ar.null.reset0"
m_cpn:      .asciz "ar.copy.null0"
m_cp:       .asciz "ar.copy.1"
m_eq:       .asciz "ar.copy.equals1"
m_eq0:      .asciz "ar.mutated.equals0"
m_cp2:      .asciz "ar.copy.restore1"
m_sern:     .asciz "ar.ser.null0"
m_serc:     .asciz "ar.ser.cap23_0"
m_ser:      .asciz "ar.ser.len24"
m_mg:       .asciz "ar.ser.magic"
m_r12:      .asciz "ar.ser.res12_0"
m_r16:      .asciz "ar.ser.res16_0"
m_r20:      .asciz "ar.ser.res20_0"
m_den:      .asciz "ar.deser.len23_0"
m_dem:      .asciz "ar.deser.magic0"
m_dv:       .asciz "ar.deser.badval0"
m_dek:      .asciz "dripstone.deser.ok"
m_dec:      .asciz "cactus.deser.ok"
m_dem2:     .asciz "mangrove.deser.ok"
m_deb:      .asciz "bigdrip.deser.ok"
m_deeq:     .asciz "ar.deser.equals1"

n_dr_h5:    .asciz "dripstone.height5"
n_dr_gr0:   .asciz "dripstone.grow_at5_0"
n_dr_h1:    .asciz "dripstone.height1"
n_dr_sh0:   .asciz "dripstone.shrink_at1_0"
n_dr_lo0:   .asciz "dripstone.set_waterlogged1"
n_dr_w1:    .asciz "dripstone.waterlogged1"
n_dr_sg1:   .asciz "dripstone.ser.height2"
n_dr_sg2:   .asciz "dripstone.ser.waterlogged1"
n_dr_sb1:   .asciz "dripstone.ser.height0_0"
n_dr_sb2:   .asciz "dripstone.ser.height6_0"

n_ca_h2:    .asciz "cactus.height2"
n_ca_h3:    .asciz "cactus.height3"
n_ca_gr0:   .asciz "cactus.grow_at3_0"
n_ca_tk3:   .asciz "cactus.tick_at3_0"
n_ca_a15:   .asciz "cactus.age15"
n_ca_roll:  .asciz "cactus.rollover1"
n_ca_h2b:   .asciz "cactus.height2_after_roll"
n_ca_sg1:   .asciz "cactus.ser.age1"
n_ca_sg2:   .asciz "cactus.ser.height2"
n_ca_sb1:   .asciz "cactus.ser.height0_0"
n_ca_sb2:   .asciz "cactus.ser.height4_0"

n_mg_im0:   .asciz "mangrove.mature0"
n_mg_sh:    .asciz "mangrove.set_hanging1"
n_mg_h1:    .asciz "mangrove.hanging1"
n_mg_sh2:   .asciz "mangrove.set_hanging_again0"
n_mg_a4:    .asciz "mangrove.age4"
n_mg_im1:   .asciz "mangrove.mature1"
n_mg_at0:   .asciz "mangrove.age_tick_at4_0"
n_mg_sg1:   .asciz "mangrove.ser.age1"
n_mg_sg2:   .asciz "mangrove.ser.hanging1"
n_mg_sb:    .asciz "mangrove.ser.age5_0"

n_bd_t20:   .asciz "bigdrip.timer20"
n_bd_t1:    .asciz "bigdrip.timer1"
n_bd_t2:    .asciz "bigdrip.tilt2"
n_bd_t0:    .asciz "bigdrip.timer0"
n_bd_tk0:   .asciz "bigdrip.tick_idle0"
n_bd_st0:   .asciz "bigdrip.start_at2_0"
n_bd_rt:    .asciz "bigdrip.reset_tilt1"
n_bd_rt2:   .asciz "bigdrip.reset_tilt_again0"
n_bd_sg1:   .asciz "bigdrip.ser.tilt1"
n_bd_sg2:   .asciz "bigdrip.ser.timer19"
n_bd_sb1:   .asciz "bigdrip.ser.tilt0_timer1_0"
n_bd_sb2:   .asciz "bigdrip.ser.timer21_0"

.text
.global selftest16ar_main
.type selftest16ar_main, @function
selftest16ar_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# dripstone_tip
    call    dripstone_tip_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Lar1
    X1      dripstone_tip_get_height, m_zero, 1
    X1      dripstone_tip_get_waterlogged, m_zero, 0
    mov     r14d, 4
.Lar_dr_l1:
    mov     rdi, r13
    call    dripstone_tip_grow
    dec     r14d
    jnz     .Lar_dr_l1
    X1      dripstone_tip_get_height, n_dr_h5, 5
    X1      dripstone_tip_grow, n_dr_gr0, 0
    mov     rdi, r13
    call    dripstone_tip_shrink
    mov     r14d, 3
.Lar_dr_l2:
    mov     rdi, r13
    call    dripstone_tip_shrink
    dec     r14d
    jnz     .Lar_dr_l2
    X1      dripstone_tip_get_height, n_dr_h1, 1
    X1      dripstone_tip_shrink, n_dr_sh0, 0
    X1N     dripstone_tip_get_height, m_gn, -1
    X1N     dripstone_tip_get_waterlogged, m_gn, -1
    X1N     dripstone_tip_grow, m_actn, 0
    X1N     dripstone_tip_shrink, m_actn, 0
    X1N     dripstone_tip_reset, m_rsn, 0
    X1      dripstone_tip_reset, n_dr_lo0, 1
    X1      dripstone_tip_grow, n_dr_lo0, 1
    X2      dripstone_tip_set_waterlogged, 1, n_dr_lo0, 1
    X1      dripstone_tip_get_waterlogged, n_dr_w1, 1
    call    dripstone_tip_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    dripstone_tip_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    dripstone_tip_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    dripstone_tip_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    dripstone_tip_clear
    mov     rdi, rbx
    mov     rsi, r13
    call    dripstone_tip_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    dripstone_tip_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   dripstone_tip_serialize, m_sern, 0
    XSERC   dripstone_tip_serialize, m_serc, 0
    XSER    dripstone_tip_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x31545244
    XWORD   n_dr_sg1, 4, 2
    XWORD   n_dr_sg2, 8, 1
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 0
    XSER    dripstone_tip_serialize, n_dr_sb1, 0
    mov     dword ptr [r13 + 0], 6
    XSER    dripstone_tip_serialize, n_dr_sb2, 0
    mov     dword ptr [r13 + 0], 2
    XDEN    dripstone_tip_deserialize, m_den
    XDMG    dripstone_tip_deserialize, m_dem, 0x31545245
    XDVAL   dripstone_tip_deserialize, 4, 6, m_dv
    XSER    dripstone_tip_serialize, m_ser, 24
    XDOK    dripstone_tip_deserialize, m_dek
    mov     rdi, r12
    mov     rsi, r13
    call    dripstone_tip_equals
    mov     edi, eax
    XRAW    m_deeq, 1
    mov     rdi, r13
    call    dripstone_tip_clear
    X1      dripstone_tip_get_height, m_clr, 0
    X1      dripstone_tip_get_waterlogged, m_clr, 0
.Lar1:

# cactus_grow
    call    cactus_grow_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Lar2
    X1      cactus_grow_get_age, m_zero, 0
    X1      cactus_grow_get_height, m_zero, 1
    mov     r14d, 15
.Lar_ca_l1:
    mov     rdi, r13
    call    cactus_grow_tick
    dec     r14d
    jnz     .Lar_ca_l1
    X1      cactus_grow_get_age, n_ca_a15, 15
    X1      cactus_grow_get_height, m_zero, 1
    X1      cactus_grow_tick, n_ca_roll, 1
    X1      cactus_grow_get_age, m_zero, 0
    X1      cactus_grow_get_height, n_ca_h2, 2
    X1      cactus_grow_grow, n_ca_h2, 1
    X1      cactus_grow_get_height, n_ca_h3, 3
    X1      cactus_grow_grow, n_ca_gr0, 0
    X1      cactus_grow_tick, n_ca_tk3, 0
    X1N     cactus_grow_get_age, m_gn, -1
    X1N     cactus_grow_get_height, m_gn, -1
    X1N     cactus_grow_grow, m_actn, 0
    X1N     cactus_grow_tick, m_actn, 0
    X1N     cactus_grow_reset, m_rsn, 0
    X1      cactus_grow_reset, n_ca_h2, 1
    mov     rdi, r13
    call    cactus_grow_grow
    mov     rdi, r13
    call    cactus_grow_tick
    X1      cactus_grow_get_age, n_ca_sg1, 1
    X1      cactus_grow_get_height, n_ca_sg2, 2
    call    cactus_grow_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    cactus_grow_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    cactus_grow_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    cactus_grow_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    cactus_grow_grow
    mov     rdi, rbx
    mov     rsi, r13
    call    cactus_grow_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    cactus_grow_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   cactus_grow_serialize, m_sern, 0
    XSERC   cactus_grow_serialize, m_serc, 0
    XSER    cactus_grow_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x31474143
    XWORD   n_ca_sg1, 4, 1
    XWORD   n_ca_sg2, 8, 2
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 4], 0
    XSER    cactus_grow_serialize, n_ca_sb1, 0
    mov     dword ptr [r13 + 4], 4
    XSER    cactus_grow_serialize, n_ca_sb2, 0
    mov     dword ptr [r13 + 4], 2
    XDEN    cactus_grow_deserialize, m_den
    XDMG    cactus_grow_deserialize, m_dem, 0x31474144
    XDVAL   cactus_grow_deserialize, 8, 4, m_dv
    XSER    cactus_grow_serialize, m_ser, 24
    XDOK    cactus_grow_deserialize, m_dec
    mov     rdi, r12
    mov     rsi, r13
    call    cactus_grow_equals
    mov     edi, eax
    XRAW    m_deeq, 1
    mov     rdi, r13
    call    cactus_grow_clear
    X1      cactus_grow_get_age, m_clr, 0
    X1      cactus_grow_get_height, m_clr, 0
.Lar2:

# mangrove_propagule
    call    mangrove_propagule_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Lar3
    X1      mangrove_propagule_get_age, m_zero, 0
    X1      mangrove_propagule_get_hanging, m_zero, 0
    X1      mangrove_propagule_is_mature, n_mg_im0, 0
    X2      mangrove_propagule_set_hanging, 1, n_mg_sh, 1
    X1      mangrove_propagule_get_hanging, n_mg_h1, 1
    X2      mangrove_propagule_set_hanging, 1, n_mg_sh2, 0
    mov     r14d, 4
.Lar_mg_l1:
    mov     rdi, r13
    call    mangrove_propagule_age_tick
    dec     r14d
    jnz     .Lar_mg_l1
    X1      mangrove_propagule_get_age, n_mg_a4, 4
    X1      mangrove_propagule_is_mature, n_mg_im1, 1
    X1      mangrove_propagule_age_tick, n_mg_at0, 0
    X1N     mangrove_propagule_get_age, m_gn, -1
    X1N     mangrove_propagule_get_hanging, m_gn, -1
    X1N     mangrove_propagule_is_mature, m_gn0, 0
    X1N     mangrove_propagule_age_tick, m_actn, -1
    X2N     mangrove_propagule_set_hanging, 1, m_actn, 0
    X1N     mangrove_propagule_reset, m_rsn, 0
    X1      mangrove_propagule_reset, n_mg_sh, 1
    mov     rdi, r13
    call    mangrove_propagule_age_tick
    X2      mangrove_propagule_set_hanging, 1, n_mg_sh, 1
    call    mangrove_propagule_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    mangrove_propagule_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    mangrove_propagule_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    mangrove_propagule_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    mangrove_propagule_age_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    mangrove_propagule_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    mangrove_propagule_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   mangrove_propagule_serialize, m_sern, 0
    XSERC   mangrove_propagule_serialize, m_serc, 0
    XSER    mangrove_propagule_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x3150474D
    XWORD   n_mg_sg1, 4, 1
    XWORD   n_mg_sg2, 8, 1
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 5
    XSER    mangrove_propagule_serialize, n_mg_sb, 0
    mov     dword ptr [r13 + 0], 1
    XDEN    mangrove_propagule_deserialize, m_den
    XDMG    mangrove_propagule_deserialize, m_dem, 0x3150474E
    XDVAL   mangrove_propagule_deserialize, 4, 5, m_dv
    XSER    mangrove_propagule_serialize, m_ser, 24
    XDOK    mangrove_propagule_deserialize, m_dem2
    mov     rdi, r12
    mov     rsi, r13
    call    mangrove_propagule_equals
    mov     edi, eax
    XRAW    m_deeq, 1
    mov     rdi, r13
    call    mangrove_propagule_clear
    X1      mangrove_propagule_get_age, m_clr, 0
    X1      mangrove_propagule_get_hanging, m_clr, 0
.Lar3:

# big_dripleaf_tilt
    call    big_dripleaf_tilt_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Lar4
    X1      big_dripleaf_tilt_get_tilt, m_zero, 0
    X1      big_dripleaf_tilt_get_timer, m_zero, 0
    X1      big_dripleaf_tilt_start, m_zero, 1
    X1      big_dripleaf_tilt_get_tilt, n_bd_sg1, 1
    X1      big_dripleaf_tilt_get_timer, n_bd_t20, 20
    X1      big_dripleaf_tilt_start, m_zero, 0
    mov     r14d, 19
.Lar_bd_l1:
    mov     rdi, r13
    call    big_dripleaf_tilt_tick
    dec     r14d
    jnz     .Lar_bd_l1
    X1      big_dripleaf_tilt_get_timer, n_bd_t1, 1
    X1      big_dripleaf_tilt_get_tilt, n_bd_sg1, 1
    X1      big_dripleaf_tilt_tick, m_zero, 1
    X1      big_dripleaf_tilt_get_tilt, n_bd_t2, 2
    X1      big_dripleaf_tilt_get_timer, n_bd_t0, 0
    X1      big_dripleaf_tilt_tick, n_bd_tk0, 0
    X1      big_dripleaf_tilt_start, n_bd_st0, 0
    X1      big_dripleaf_tilt_reset_tilt, n_bd_rt, 1
    X1      big_dripleaf_tilt_get_tilt, m_zero, 0
    X1      big_dripleaf_tilt_reset_tilt, n_bd_rt2, 0
    X1N     big_dripleaf_tilt_get_tilt, m_gn, -1
    X1N     big_dripleaf_tilt_get_timer, m_gn, -1
    X1N     big_dripleaf_tilt_start, m_actn, 0
    X1N     big_dripleaf_tilt_tick, m_actn, -1
    X1N     big_dripleaf_tilt_reset_tilt, m_actn, 0
    X1N     big_dripleaf_tilt_reset, m_rsn, 0
    X1      big_dripleaf_tilt_start, n_bd_rt, 1
    mov     rdi, r13
    call    big_dripleaf_tilt_tick
    call    big_dripleaf_tilt_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    big_dripleaf_tilt_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    big_dripleaf_tilt_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    big_dripleaf_tilt_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    big_dripleaf_tilt_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    big_dripleaf_tilt_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    big_dripleaf_tilt_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   big_dripleaf_tilt_serialize, m_sern, 0
    XSERC   big_dripleaf_tilt_serialize, m_serc, 0
    XSER    big_dripleaf_tilt_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x31544442
    XWORD   n_bd_sg1, 4, 1
    XWORD   n_bd_sg2, 8, 19
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    XSER    big_dripleaf_tilt_serialize, n_bd_sb1, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 21
    XSER    big_dripleaf_tilt_serialize, n_bd_sb2, 0
    mov     dword ptr [r13 + 4], 19
    XDEN    big_dripleaf_tilt_deserialize, m_den
    XDMG    big_dripleaf_tilt_deserialize, m_dem, 0x31544443
    XDVAL   big_dripleaf_tilt_deserialize, 8, 21, m_dv
    XSER    big_dripleaf_tilt_serialize, m_ser, 24
    XDOK    big_dripleaf_tilt_deserialize, m_deb
    mov     rdi, r12
    mov     rsi, r13
    call    big_dripleaf_tilt_equals
    mov     edi, eax
    XRAW    m_deeq, 1
    mov     rdi, r13
    call    big_dripleaf_tilt_clear
    X1      big_dripleaf_tilt_get_tilt, m_clr, 0
    X1      big_dripleaf_tilt_get_timer, m_clr, 0
.Lar4:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
