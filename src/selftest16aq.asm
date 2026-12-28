.include "src/selftest16common.inc"

# Batch AQ: kelp_grow, sea_pickle_light, frogspawn_hatch, crop_bonemeal

.section .rodata
m_cre:      .asciz "aq.create.nonnull"
m_zero:     .asciz "aq.create.zero"
m_clr:      .asciz "aq.clear.zero"
m_gn:       .asciz "aq.null.get_m1"
m_gn0:      .asciz "aq.null.bool0"
m_actn:     .asciz "aq.null.act0"
m_rsn:      .asciz "aq.null.reset0"
m_cpn:      .asciz "aq.copy.null0"
m_cp:       .asciz "aq.copy.1"
m_eq:       .asciz "aq.copy.equals1"
m_eq0:      .asciz "aq.mutated.equals0"
m_cp2:      .asciz "aq.copy.restore1"
m_sern:     .asciz "aq.ser.null0"
m_serc:     .asciz "aq.ser.cap23_0"
m_ser:      .asciz "aq.ser.len24"
m_mg:       .asciz "aq.ser.magic"
m_r12:      .asciz "aq.ser.res12_0"
m_r16:      .asciz "aq.ser.res16_0"
m_r20:      .asciz "aq.ser.res20_0"
m_den:      .asciz "aq.deser.len23_0"
m_dem:      .asciz "aq.deser.magic0"
m_dv:       .asciz "aq.deser.badval0"
m_de:       .asciz "aq.deser.ok"
m_deeq:     .asciz "aq.deser.equals1"
m_dk: .asciz "kelp.deser.ok"
m_ds: .asciz "seapickle.deser.ok"
m_df: .asciz "frogspawn.deser.ok"
m_dc: .asciz "crop.deser.ok"
m_dxk: .asciz "kelp.deser.eq"
m_dxs: .asciz "seapickle.deser.eq"
m_dxf: .asciz "frogspawn.deser.eq"
m_dxc: .asciz "crop.deser.eq"

n_kl_gr:    .asciz "kelp.grow_1"
n_kl_a25:   .asciz "kelp.age25"
n_kl_m1:    .asciz "kelp.mature1"
n_kl_gr2:   .asciz "kelp.grow_at25_0"
n_kl_sg:    .asciz "kelp.ser.age2"
n_kl_sb:    .asciz "kelp.ser.age26_0"

n_sp_ad:    .asciz "seapickle.add_1"
n_sp_p4:    .asciz "seapickle.pickles4"
n_sp_ad2:   .asciz "seapickle.add_at4_0"
n_sp_lit:   .asciz "seapickle.set_lit1"
n_sp_l1:    .asciz "seapickle.lit1"
n_sp_il1:   .asciz "seapickle.is_lit1"
n_sp_lit2:  .asciz "seapickle.set_lit_again0"
n_sp_lit2b: .asciz "seapickle.set_lit2_same1_0"
n_sp_l0:    .asciz "seapickle.set_lit0_1"
n_sp_l0b:   .asciz "seapickle.lit0"
n_sp_sg1:   .asciz "seapickle.ser.pickles3"
n_sp_sg2:   .asciz "seapickle.ser.lit1"
n_sp_sb0:   .asciz "seapickle.ser.pickles0_0"
n_sp_sb5:   .asciz "seapickle.ser.pickles5_0"

n_fs_st:    .asciz "frogspawn.start1"
n_fs_s1:    .asciz "frogspawn.stage1"
n_fs_t20:   .asciz "frogspawn.timer20"
n_fs_st2:   .asciz "frogspawn.start_again0"
n_fs_t1:    .asciz "frogspawn.timer1"
n_fs_done:  .asciz "frogspawn.hatch_tick1"
n_fs_s2:    .asciz "frogspawn.stage2"
n_fs_t0:    .asciz "frogspawn.timer0"
n_fs_tk0:   .asciz "frogspawn.tick_idle0"
n_fs_st3:   .asciz "frogspawn.start_hatched0"
n_fs_sg1:   .asciz "frogspawn.ser.stage1"
n_fs_sg2:   .asciz "frogspawn.ser.timer19"
n_fs_sb1:   .asciz "frogspawn.ser.stage0_timer1_0"
n_fs_sb2:   .asciz "frogspawn.ser.timer21_0"
n_fs_sb3:   .asciz "frogspawn.ser.stage2_timer1_0"

n_cb_ap1:   .asciz "cropbonemeal.apply_to1_1"
n_cb_s1:    .asciz "cropbonemeal.stage1"
n_cb_ap2:   .asciz "cropbonemeal.apply_to2_1"
n_cb_s2:    .asciz "cropbonemeal.stage2"
n_cb_ap3:   .asciz "cropbonemeal.apply_to3_1"
n_cb_s3:    .asciz "cropbonemeal.stage3"
n_cb_can0:  .asciz "cropbonemeal.can0"
n_cb_ap4:   .asciz "cropbonemeal.apply_at3_0"
n_cb_sc1:   .asciz "cropbonemeal.set_can_at3_0"
n_cb_sg1:   .asciz "cropbonemeal.ser.stage3"
n_cb_sg2:   .asciz "cropbonemeal.ser.can0"
n_cb_sb1:   .asciz "cropbonemeal.ser.stage3_can1_0"
n_cb_sb2:   .asciz "cropbonemeal.ser.stage4_0"

.text
.global selftest16aq_main
.type selftest16aq_main, @function
selftest16aq_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# kelp_grow
    call    kelp_grow_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Laq1
    X1      kelp_grow_get_age, m_zero, 0
    X1      kelp_grow_is_mature, m_zero, 0
    mov     r14d, 25
.Laq_kl_l1:
    mov     rdi, r13
    call    kelp_grow_grow
    dec     r14d
    jnz     .Laq_kl_l1
    X1      kelp_grow_get_age, n_kl_a25, 25
    X1      kelp_grow_is_mature, n_kl_m1, 1
    X1      kelp_grow_grow, n_kl_gr2, 0
    X1N     kelp_grow_get_age, m_gn, -1
    X1N     kelp_grow_is_mature, m_gn0, 0
    X1N     kelp_grow_grow, m_actn, 0
    X1N     kelp_grow_reset, m_rsn, 0
    X1      kelp_grow_reset, n_kl_gr, 1
    X1      kelp_grow_grow, n_kl_gr, 1
    X1      kelp_grow_grow, n_kl_gr, 1
    call    kelp_grow_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    kelp_grow_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    kelp_grow_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    kelp_grow_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    kelp_grow_grow
    mov     rdi, rbx
    mov     rsi, r13
    call    kelp_grow_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    kelp_grow_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   kelp_grow_serialize, m_sern, 0
    XSERC   kelp_grow_serialize, m_serc, 0
    XSER    kelp_grow_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x31504C4B
    XWORD   n_kl_sg, 4, 2
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 26
    XSER    kelp_grow_serialize, n_kl_sb, 0
    mov     dword ptr [r13 + 0], 2
    XDEN    kelp_grow_deserialize, m_den
    XDMG    kelp_grow_deserialize, m_dem, 0x31504C4C
    XDVAL   kelp_grow_deserialize, 4, 26, m_dv
    XSER    kelp_grow_serialize, m_ser, 24
    XDOK    kelp_grow_deserialize, m_dk
    mov     rdi, r12
    mov     rsi, r13
    call    kelp_grow_equals
    mov     edi, eax
    XRAW    m_deeq, 1
    mov     rdi, r13
    call    kelp_grow_clear
    X1      kelp_grow_get_age, m_clr, 0
.Laq1:

# sea_pickle_light
    call    sea_pickle_light_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Laq2
    X1      sea_pickle_light_get_pickles, m_zero, 1
    X1      sea_pickle_light_get_lit, m_zero, 0
    X1      sea_pickle_light_is_lit, n_sp_il1, 0
    mov     r14d, 3
.Laq_sp_l1:
    mov     rdi, r13
    call    sea_pickle_light_add
    dec     r14d
    jnz     .Laq_sp_l1
    X1      sea_pickle_light_get_pickles, n_sp_p4, 4
    X1      sea_pickle_light_add, n_sp_ad2, 0
    X2      sea_pickle_light_set_lit, 1, n_sp_lit, 1
    X1      sea_pickle_light_get_lit, n_sp_l1, 1
    X1      sea_pickle_light_is_lit, n_sp_il1, 1
    X2      sea_pickle_light_set_lit, 1, n_sp_lit2, 0
    X2      sea_pickle_light_set_lit, 2, n_sp_lit2b, 0
    X2      sea_pickle_light_set_lit, 0, n_sp_l0, 1
    X1      sea_pickle_light_get_lit, n_sp_l0b, 0
    X1N     sea_pickle_light_get_pickles, m_gn, -1
    X1N     sea_pickle_light_get_lit, m_gn, -1
    X1N     sea_pickle_light_is_lit, m_gn0, 0
    X1N     sea_pickle_light_add, m_actn, 0
    X2N     sea_pickle_light_set_lit, 1, m_actn, 0
    X1N     sea_pickle_light_reset, m_rsn, 0
    X1      sea_pickle_light_reset, n_sp_ad, 1
    mov     rdi, r13
    call    sea_pickle_light_add
    mov     rdi, r13
    call    sea_pickle_light_add
    X2      sea_pickle_light_set_lit, 1, n_sp_lit, 1
    call    sea_pickle_light_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    sea_pickle_light_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    sea_pickle_light_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    sea_pickle_light_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    sea_pickle_light_add
    mov     rdi, rbx
    mov     rsi, r13
    call    sea_pickle_light_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    sea_pickle_light_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   sea_pickle_light_serialize, m_sern, 0
    XSERC   sea_pickle_light_serialize, m_serc, 0
    XSER    sea_pickle_light_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x314C5053
    XWORD   n_sp_sg1, 4, 3
    XWORD   n_sp_sg2, 8, 1
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 0
    XSER    sea_pickle_light_serialize, n_sp_sb0, 0
    mov     dword ptr [r13 + 0], 5
    XSER    sea_pickle_light_serialize, n_sp_sb5, 0
    mov     dword ptr [r13 + 0], 3
    XDEN    sea_pickle_light_deserialize, m_den
    XDMG    sea_pickle_light_deserialize, m_dem, 0x314C5054
    XDVAL   sea_pickle_light_deserialize, 4, 5, m_dv
    XSER    sea_pickle_light_serialize, m_ser, 24
    XDOK    sea_pickle_light_deserialize, m_ds
    mov     rdi, r12
    mov     rsi, r13
    call    sea_pickle_light_equals
    mov     edi, eax
    XRAW    m_deeq, 1
    mov     rdi, r13
    call    sea_pickle_light_clear
    X1      sea_pickle_light_get_pickles, m_clr, 0
    X1      sea_pickle_light_get_lit, m_clr, 0
.Laq2:

# frogspawn_hatch
    call    frogspawn_hatch_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Laq3
    X1      frogspawn_hatch_get_stage, m_zero, 0
    X1      frogspawn_hatch_get_timer, m_zero, 0
    X1      frogspawn_hatch_tick, n_fs_tk0, 0
    X1      frogspawn_hatch_start, n_fs_st, 1
    X1      frogspawn_hatch_get_stage, n_fs_s1, 1
    X1      frogspawn_hatch_get_timer, n_fs_t20, 20
    X1      frogspawn_hatch_start, n_fs_st2, 0
    mov     r14d, 19
.Laq_fs_l1:
    mov     rdi, r13
    call    frogspawn_hatch_tick
    dec     r14d
    jnz     .Laq_fs_l1
    X1      frogspawn_hatch_get_timer, n_fs_t1, 1
    X1      frogspawn_hatch_get_stage, n_fs_s1, 1
    X1      frogspawn_hatch_tick, n_fs_done, 1
    X1      frogspawn_hatch_get_timer, n_fs_t0, 0
    X1      frogspawn_hatch_get_stage, n_fs_s2, 2
    X1      frogspawn_hatch_tick, n_fs_tk0, 0
    X1      frogspawn_hatch_start, n_fs_st3, 0
    X1      frogspawn_hatch_reset, n_fs_st, 1
    X1N     frogspawn_hatch_get_stage, m_gn, -1
    X1N     frogspawn_hatch_get_timer, m_gn, -1
    X1N     frogspawn_hatch_start, m_actn, 0
    X1N     frogspawn_hatch_tick, m_actn, -1
    X1N     frogspawn_hatch_reset, m_rsn, 0
    X1      frogspawn_hatch_start, n_fs_st, 1
    mov     rdi, r13
    call    frogspawn_hatch_tick
    call    frogspawn_hatch_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    frogspawn_hatch_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    frogspawn_hatch_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    frogspawn_hatch_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    frogspawn_hatch_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    frogspawn_hatch_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    frogspawn_hatch_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   frogspawn_hatch_serialize, m_sern, 0
    XSERC   frogspawn_hatch_serialize, m_serc, 0
    XSER    frogspawn_hatch_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x31485346
    XWORD   n_fs_sg1, 4, 1
    XWORD   n_fs_sg2, 8, 19
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    XSER    frogspawn_hatch_serialize, n_fs_sb1, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 21
    XSER    frogspawn_hatch_serialize, n_fs_sb2, 0
    mov     dword ptr [r13 + 0], 2
    mov     dword ptr [r13 + 4], 1
    XSER    frogspawn_hatch_serialize, n_fs_sb3, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 19
    XDEN    frogspawn_hatch_deserialize, m_den
    XDMG    frogspawn_hatch_deserialize, m_dem, 0x31485347
    XDVAL   frogspawn_hatch_deserialize, 8, 21, m_dv
    XSER    frogspawn_hatch_serialize, m_ser, 24
    XDOK    frogspawn_hatch_deserialize, m_df
    mov     rdi, r12
    mov     rsi, r13
    call    frogspawn_hatch_equals
    mov     edi, eax
    XRAW    m_deeq, 1
    mov     rdi, r13
    call    frogspawn_hatch_clear
    X1      frogspawn_hatch_get_stage, m_clr, 0
    X1      frogspawn_hatch_get_timer, m_clr, 0
.Laq3:

# crop_bonemeal
    call    crop_bonemeal_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Laq4
    X1      crop_bonemeal_get_stage, m_zero, 0
    X1      crop_bonemeal_get_can_bonemeal, m_zero, 1
    X1      crop_bonemeal_apply, n_cb_ap1, 1
    X1      crop_bonemeal_get_stage, n_cb_s1, 1
    X1      crop_bonemeal_apply, n_cb_ap2, 1
    X1      crop_bonemeal_get_stage, n_cb_s2, 2
    X1      crop_bonemeal_apply, n_cb_ap3, 1
    X1      crop_bonemeal_get_stage, n_cb_s3, 3
    X1      crop_bonemeal_get_can_bonemeal, n_cb_can0, 0
    X1      crop_bonemeal_apply, n_cb_ap4, 0
    X2      crop_bonemeal_set_can, 1, n_cb_sc1, 0
    X1N     crop_bonemeal_get_stage, m_gn, -1
    X1N     crop_bonemeal_get_can_bonemeal, m_gn, -1
    X1N     crop_bonemeal_apply, m_actn, 0
    X2N     crop_bonemeal_set_can, 0, m_actn, 0
    X1N     crop_bonemeal_reset, m_rsn, 0
    X1      crop_bonemeal_reset, n_cb_ap1, 1
    mov     rdi, r13
    call    crop_bonemeal_apply
    mov     rdi, r13
    call    crop_bonemeal_apply
    mov     rdi, r13
    call    crop_bonemeal_apply
    call    crop_bonemeal_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    crop_bonemeal_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    crop_bonemeal_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    crop_bonemeal_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    crop_bonemeal_clear
    mov     rdi, rbx
    mov     rsi, r13
    call    crop_bonemeal_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    crop_bonemeal_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   crop_bonemeal_serialize, m_sern, 0
    XSERC   crop_bonemeal_serialize, m_serc, 0
    XSER    crop_bonemeal_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x314D4243
    XWORD   n_cb_sg1, 4, 3
    XWORD   n_cb_sg2, 8, 0
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 4], 1
    XSER    crop_bonemeal_serialize, n_cb_sb1, 0
    mov     dword ptr [r13 + 0], 4
    mov     dword ptr [r13 + 4], 0
    XSER    crop_bonemeal_serialize, n_cb_sb2, 0
    mov     dword ptr [r13 + 0], 3
    XDEN    crop_bonemeal_deserialize, m_den
    XDMG    crop_bonemeal_deserialize, m_dem, 0x314D4244
    XDVAL   crop_bonemeal_deserialize, 4, 4, m_dv
    XDVAL   crop_bonemeal_deserialize, 8, 1, m_dv
    XSER    crop_bonemeal_serialize, m_ser, 24
    XDOK    crop_bonemeal_deserialize, m_dc
    mov     rdi, r12
    mov     rsi, r13
    call    crop_bonemeal_equals
    mov     edi, eax
    XRAW    m_deeq, 1
    mov     rdi, r13
    call    crop_bonemeal_clear
    X1      crop_bonemeal_get_stage, m_clr, 0
    X1      crop_bonemeal_get_can_bonemeal, m_clr, 0
.Laq4:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
