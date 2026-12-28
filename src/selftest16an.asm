.include "src/selftest16common.inc"

# Batch AN: copper_state, tnt_fuse, fire_state, portal_cooldown

.section .rodata
m_cre:      .asciz "an.create.nonnull"
m_zero:     .asciz "an.create.zero"
m_clr:      .asciz "an.clear.zero"
m_gn:       .asciz "an.null.get_m1"
m_gn0:      .asciz "an.null.bool0"
m_actn:     .asciz "an.null.act0"
m_rsn:      .asciz "an.null.reset0"
m_cpn:      .asciz "an.copy.null0"
m_cp:       .asciz "an.copy.1"
m_eq:       .asciz "an.copy.equals1"
m_eq0:      .asciz "an.mutated.equals0"
m_cp2:      .asciz "an.copy.restore1"
m_sern:     .asciz "an.ser.null0"
m_serc:     .asciz "an.ser.cap23_0"
m_ser:      .asciz "an.ser.len24"
m_mg:       .asciz "an.ser.magic"
m_r12:      .asciz "an.ser.res12_0"
m_r16:      .asciz "an.ser.res16_0"
m_r20:      .asciz "an.ser.res20_0"
m_den:      .asciz "an.deser.len23_0"
m_dem:      .asciz "an.deser.magic0"
m_dv:       .asciz "an.deser.badval0"
m_de:       .asciz "an.deser.ok"
m_deeq:     .asciz "an.deser.equals1"

n_cp_iw0:   .asciz "copper.is_waxed0"
n_cp_sc0:   .asciz "copper.scrape_at0_0"
n_cp_wx:    .asciz "copper.wax_1"
n_cp_wx1:   .asciz "copper.waxed1"
n_cp_iw1:   .asciz "copper.is_waxed1"
n_cp_scw:   .asciz "copper.scrape_waxed_0"
n_cp_oxw:   .asciz "copper.oxidize_waxed_0"
n_cp_wx2:   .asciz "copper.wax_again_0"
n_cp_ox1:   .asciz "copper.oxidize_to1_1"
n_cp_o1:    .asciz "copper.oxidation1"
n_cp_ox2:   .asciz "copper.oxidize_to2_1"
n_cp_o2:    .asciz "copper.oxidation2"
n_cp_ox3:   .asciz "copper.oxidize_to3_1"
n_cp_o3:    .asciz "copper.oxidation3"
n_cp_ox4:   .asciz "copper.oxidize_at3_0"
n_cp_sc1:   .asciz "copper.scrape_to2_1"
n_cp_sc2:   .asciz "copper.scrape_to1_1"
n_cp_sc3:   .asciz "copper.scrape_to0_1"
n_cp_sc4:   .asciz "copper.scrape_at0b_0"
n_cp_sg1:   .asciz "copper.ser.ox1"
n_cp_sg2:   .asciz "copper.ser.waxed1"
n_cp_sb1:   .asciz "copper.ser.ox4_0"
n_cp_sb2:   .asciz "copper.ser.waxed2_0"

n_tn_ip0:   .asciz "tnt.is_primed0"
n_tn_tk0:   .asciz "tnt.tick_idle0"
n_tn_pr:    .asciz "tnt.prime_1"
n_tn_f80:   .asciz "tnt.fuse80"
n_tn_p1:    .asciz "tnt.primed1"
n_tn_ip1:   .asciz "tnt.is_primed1"
n_tn_pr2:   .asciz "tnt.prime_again_0"
n_tn_f1:    .asciz "tnt.fuse1"
n_tn_done:  .asciz "tnt.last_tick1"
n_tn_f0:    .asciz "tnt.fuse0"
n_tn_p0:    .asciz "tnt.primed0"
n_tn_tk1:   .asciz "tnt.tick_after_0"
n_tn_sg1:   .asciz "tnt.ser.fuse80"
n_tn_sg2:   .asciz "tnt.ser.primed1"
n_tn_sb1:   .asciz "tnt.ser.fuse1_unprimed_0"
n_tn_sb2:   .asciz "tnt.ser.fuse81_0"
n_tn_sb3:   .asciz "tnt.ser.primed2_0"

n_fr_ig:    .asciz "fire.ignite_1"
n_fr_b1:    .asciz "fire.burning1"
n_fr_ig2:   .asciz "fire.ignite_again0"
n_fr_a15:   .asciz "fire.age15"
n_fr_at0:   .asciz "fire.age_tick_at15_0"
n_fr_ex:    .asciz "fire.extinguish1"
n_fr_b0:    .asciz "fire.burning0"
n_fr_a0:    .asciz "fire.age0"
n_fr_ex2:   .asciz "fire.extinguish_again0"
n_fr_at1:   .asciz "fire.age_tick_idle0"
n_fr_sg1:   .asciz "fire.ser.burning1"
n_fr_sg2:   .asciz "fire.ser.age1"
n_fr_sb1:   .asciz "fire.ser.burning0_age1_0"
n_fr_sb2:   .asciz "fire.ser.burning2_0"
n_fr_sb3:   .asciz "fire.ser.age16_0"

n_pc_ia0:   .asciz "portal.is_active0"
n_pc_st:    .asciz "portal.start1"
n_pc_c300:  .asciz "portal.cooldown300"
n_pc_ia1:   .asciz "portal.is_active1"
n_pc_st2:   .asciz "portal.start_again0"
n_pc_c1:    .asciz "portal.cooldown1"
n_pc_done:  .asciz "portal.last_tick1"
n_pc_c0:    .asciz "portal.cooldown0"
n_pc_ia2:   .asciz "portal.is_active_after0"
n_pc_tk0:   .asciz "portal.tick_idle0"
n_pc_sg:    .asciz "portal.ser.cooldown299"
n_pc_sb:    .asciz "portal.ser.cooldown301_0"

.text
.global selftest16an_main
.type selftest16an_main, @function
selftest16an_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# copper_state
    call    copper_state_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Lan1
    X1      copper_state_get_oxidation, m_zero, 0
    X1      copper_state_get_waxed, m_zero, 0
    X1      copper_state_is_waxed, n_cp_iw0, 0
    X1      copper_state_scrape, n_cp_sc0, 0
    X1      copper_state_wax, n_cp_wx, 1
    X1      copper_state_get_waxed, n_cp_wx1, 1
    X1      copper_state_is_waxed, n_cp_iw1, 1
    X1      copper_state_scrape, n_cp_scw, 0
    X1      copper_state_oxidize, n_cp_oxw, 0
    X1      copper_state_wax, n_cp_wx2, 0
    X1      copper_state_reset, n_cp_sc0, 1
    X1      copper_state_oxidize, n_cp_ox1, 1
    X1      copper_state_get_oxidation, n_cp_o1, 1
    X1      copper_state_oxidize, n_cp_ox2, 1
    X1      copper_state_get_oxidation, n_cp_o2, 2
    X1      copper_state_oxidize, n_cp_ox3, 1
    X1      copper_state_get_oxidation, n_cp_o3, 3
    X1      copper_state_oxidize, n_cp_ox4, 0
    X1      copper_state_scrape, n_cp_sc1, 1
    X1      copper_state_get_oxidation, n_cp_o2, 2
    X1      copper_state_scrape, n_cp_sc2, 1
    X1      copper_state_get_oxidation, n_cp_o1, 1
    X1      copper_state_scrape, n_cp_sc3, 1
    X1      copper_state_get_oxidation, m_zero, 0
    X1      copper_state_scrape, n_cp_sc4, 0
    X1N     copper_state_get_oxidation, m_gn, -1
    X1N     copper_state_get_waxed, m_gn, -1
    X1N     copper_state_is_waxed, m_gn0, 0
    X1N     copper_state_scrape, m_actn, 0
    X1N     copper_state_wax, m_actn, 0
    X1N     copper_state_oxidize, m_actn, 0
    X1N     copper_state_reset, m_rsn, 0
    X1      copper_state_oxidize, n_cp_ox1, 1
    X1      copper_state_wax, n_cp_wx, 1
    call    copper_state_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    copper_state_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    copper_state_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    copper_state_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    copper_state_clear
    mov     rdi, rbx
    mov     rsi, r13
    call    copper_state_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    copper_state_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   copper_state_serialize, m_sern, 0
    XSERC   copper_state_serialize, m_serc, 0
    XSER    copper_state_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x31525043
    XWORD   n_cp_sg1, 4, 1
    XWORD   n_cp_sg2, 8, 1
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 4
    XSER    copper_state_serialize, n_cp_sb1, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 2
    XSER    copper_state_serialize, n_cp_sb2, 0
    mov     dword ptr [r13 + 4], 1
    XDEN    copper_state_deserialize, m_den
    XDMG    copper_state_deserialize, m_dem, 0x31525044
    XDVAL   copper_state_deserialize, 4, 4, m_dv
    XSER    copper_state_serialize, m_ser, 24
    XDOK    copper_state_deserialize, m_de
    mov     rdi, r12
    mov     rsi, r13
    call    copper_state_equals
    mov     edi, eax
    XRAW    m_deeq, 1
    mov     rdi, r13
    call    copper_state_clear
    X1      copper_state_get_oxidation, m_clr, 0
    X1      copper_state_get_waxed, m_clr, 0
.Lan1:

# tnt_fuse
    call    tnt_fuse_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Lan2
    X1      tnt_fuse_get_fuse, m_zero, 0
    X1      tnt_fuse_get_primed, m_zero, 0
    X1      tnt_fuse_is_primed, n_tn_ip0, 0
    X1      tnt_fuse_tick, n_tn_tk0, 0
    X1      tnt_fuse_prime, n_tn_pr, 1
    X1      tnt_fuse_get_fuse, n_tn_f80, 80
    X1      tnt_fuse_get_primed, n_tn_p1, 1
    X1      tnt_fuse_is_primed, n_tn_ip1, 1
    X1      tnt_fuse_prime, n_tn_pr2, 0
    mov     r14d, 79
.Lan_tn_l1:
    mov     rdi, r13
    call    tnt_fuse_tick
    dec     r14d
    jnz     .Lan_tn_l1
    X1      tnt_fuse_get_fuse, n_tn_f1, 1
    X1      tnt_fuse_get_primed, n_tn_p1, 1
    X1      tnt_fuse_tick, n_tn_done, 1
    X1      tnt_fuse_get_fuse, n_tn_f0, 0
    X1      tnt_fuse_get_primed, n_tn_p0, 0
    X1      tnt_fuse_tick, n_tn_tk1, 0
    X1      tnt_fuse_reset, n_tn_pr, 1
    X1      tnt_fuse_prime, n_tn_pr, 1
    X1N     tnt_fuse_get_fuse, m_gn, -1
    X1N     tnt_fuse_get_primed, m_gn, -1
    X1N     tnt_fuse_is_primed, m_gn0, 0
    X1N     tnt_fuse_prime, m_actn, 0
    X1N     tnt_fuse_tick, m_actn, -1
    X1N     tnt_fuse_reset, m_rsn, 0
    call    tnt_fuse_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    tnt_fuse_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    tnt_fuse_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    tnt_fuse_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    tnt_fuse_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    tnt_fuse_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    tnt_fuse_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   tnt_fuse_serialize, m_sern, 0
    XSERC   tnt_fuse_serialize, m_serc, 0
    XSER    tnt_fuse_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x31464E54
    XWORD   n_tn_sg1, 4, 80
    XWORD   n_tn_sg2, 8, 1
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 4], 0
    XSER    tnt_fuse_serialize, n_tn_sb1, 0
    mov     dword ptr [r13 + 4], 1
    mov     dword ptr [r13 + 0], 81
    XSER    tnt_fuse_serialize, n_tn_sb2, 0
    mov     dword ptr [r13 + 0], 80
    mov     dword ptr [r13 + 4], 2
    XSER    tnt_fuse_serialize, n_tn_sb3, 0
    mov     dword ptr [r13 + 4], 1
    XDEN    tnt_fuse_deserialize, m_den
    XDMG    tnt_fuse_deserialize, m_dem, 0x31464E55
    XDVAL   tnt_fuse_deserialize, 4, 81, m_dv
    XSER    tnt_fuse_serialize, m_ser, 24
    XDOK    tnt_fuse_deserialize, m_de
    mov     rdi, r12
    mov     rsi, r13
    call    tnt_fuse_equals
    mov     edi, eax
    XRAW    m_deeq, 1
    mov     rdi, r13
    call    tnt_fuse_clear
    X1      tnt_fuse_get_fuse, m_clr, 0
    X1      tnt_fuse_get_primed, m_clr, 0
.Lan2:

# fire_state
    call    fire_state_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Lan3
    X1      fire_state_get_burning, m_zero, 0
    X1      fire_state_get_age, m_zero, 0
    X1      fire_state_age_tick, n_fr_at1, 0
    X1      fire_state_ignite, n_fr_ig, 1
    X1      fire_state_get_burning, n_fr_b1, 1
    X1      fire_state_ignite, n_fr_ig2, 0
    mov     r14d, 15
.Lan_fr_l1:
    mov     rdi, r13
    call    fire_state_age_tick
    dec     r14d
    jnz     .Lan_fr_l1
    X1      fire_state_get_age, n_fr_a15, 15
    X1      fire_state_age_tick, n_fr_at0, 0
    X1      fire_state_extinguish, n_fr_ex, 1
    X1      fire_state_get_burning, n_fr_b0, 0
    X1      fire_state_get_age, n_fr_a0, 0
    X1      fire_state_extinguish, n_fr_ex2, 0
    X1      fire_state_reset, n_fr_ig, 1
    X1N     fire_state_get_burning, m_gn, -1
    X1N     fire_state_get_age, m_gn, -1
    X1N     fire_state_ignite, m_actn, 0
    X1N     fire_state_age_tick, m_actn, -1
    X1N     fire_state_extinguish, m_actn, 0
    X1N     fire_state_reset, m_rsn, 0
    X1      fire_state_ignite, n_fr_ig, 1
    X1      fire_state_age_tick, n_fr_ig, 1
    call    fire_state_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    fire_state_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    fire_state_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    fire_state_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    fire_state_extinguish
    mov     rdi, rbx
    mov     rsi, r13
    call    fire_state_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    fire_state_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   fire_state_serialize, m_sern, 0
    XSERC   fire_state_serialize, m_serc, 0
    XSER    fire_state_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x31455246
    XWORD   n_fr_sg1, 4, 1
    XWORD   n_fr_sg2, 8, 1
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 0
    XSER    fire_state_serialize, n_fr_sb1, 0
    mov     dword ptr [r13 + 0], 2
    XSER    fire_state_serialize, n_fr_sb2, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 16
    XSER    fire_state_serialize, n_fr_sb3, 0
    mov     dword ptr [r13 + 4], 1
    XDEN    fire_state_deserialize, m_den
    XDMG    fire_state_deserialize, m_dem, 0x31455247
    XDVAL   fire_state_deserialize, 8, 16, m_dv
    XSER    fire_state_serialize, m_ser, 24
    XDOK    fire_state_deserialize, m_de
    mov     rdi, r12
    mov     rsi, r13
    call    fire_state_equals
    mov     edi, eax
    XRAW    m_deeq, 1
    mov     rdi, r13
    call    fire_state_clear
    X1      fire_state_get_burning, m_clr, 0
    X1      fire_state_get_age, m_clr, 0
.Lan3:

# portal_cooldown
    call    portal_reuse_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Lan4
    X1      portal_reuse_get_cooldown, m_zero, 0
    X1      portal_reuse_is_active, n_pc_ia0, 0
    X1      portal_reuse_tick, m_zero, 0
    X1      portal_reuse_start, n_pc_st, 1
    X1      portal_reuse_get_cooldown, n_pc_c300, 300
    X1      portal_reuse_is_active, n_pc_ia1, 1
    X1      portal_reuse_start, n_pc_st2, 0
    mov     r14d, 299
.Lan_pc_l1:
    mov     rdi, r13
    call    portal_reuse_tick
    dec     r14d
    jnz     .Lan_pc_l1
    X1      portal_reuse_get_cooldown, n_pc_c1, 1
    X1      portal_reuse_is_active, n_pc_ia1, 1
    X1      portal_reuse_tick, n_pc_done, 1
    X1      portal_reuse_get_cooldown, n_pc_c0, 0
    X1      portal_reuse_is_active, n_pc_ia2, 0
    X1      portal_reuse_tick, n_pc_tk0, 0
    X1      portal_reuse_reset, n_pc_st, 1
    X1      portal_reuse_start, n_pc_st, 1
    mov     rdi, r13
    call    portal_reuse_tick
    X1N     portal_reuse_get_cooldown, m_gn, -1
    X1N     portal_reuse_is_active, m_gn0, 0
    X1N     portal_reuse_start, m_actn, 0
    X1N     portal_reuse_tick, m_actn, -1
    X1N     portal_reuse_reset, m_rsn, 0
    call    portal_reuse_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    portal_reuse_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    portal_reuse_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    portal_reuse_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    portal_reuse_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    portal_reuse_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    portal_reuse_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   portal_reuse_serialize, m_sern, 0
    XSERC   portal_reuse_serialize, m_serc, 0
    XSER    portal_reuse_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x31435450
    XWORD   n_pc_sg, 4, 299
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 301
    XSER    portal_reuse_serialize, n_pc_sb, 0
    mov     dword ptr [r13 + 0], 299
    XDEN    portal_reuse_deserialize, m_den
    XDMG    portal_reuse_deserialize, m_dem, 0x31435451
    XDVAL   portal_reuse_deserialize, 4, 301, m_dv
    XSER    portal_reuse_serialize, m_ser, 24
    XDOK    portal_reuse_deserialize, m_de
    mov     rdi, r12
    mov     rsi, r13
    call    portal_reuse_equals
    mov     edi, eax
    XRAW    m_deeq, 1
    mov     rdi, r13
    call    portal_reuse_clear
    X1      portal_reuse_get_cooldown, m_clr, 0
.Lan4:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
