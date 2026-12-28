.include "src/selftest16common.inc"

# Batch AT: copper_bulb, pot_crack, warden_sonic, sculk_charge

.section .rodata
m_cre:      .asciz "at.create.nonnull"
m_zero:     .asciz "at.create.zero"
m_clr:      .asciz "at.clear.zero"
m_gn:       .asciz "at.null.get_m1"
m_gn0:      .asciz "at.null.bool0"
m_actn:     .asciz "at.null.act0"
m_rsn:      .asciz "at.null.reset0"
m_cpn:      .asciz "at.copy.null0"
m_cp:       .asciz "at.copy.1"
m_eq:       .asciz "at.copy.equals1"
m_eq0:      .asciz "at.mutated.equals0"
m_cp2:      .asciz "at.copy.restore1"
m_sern:     .asciz "at.ser.null0"
m_serc:     .asciz "at.ser.cap23_0"
m_ser:      .asciz "at.ser.len24"
m_mg:       .asciz "at.ser.magic"
m_r12:      .asciz "at.ser.res12_0"
m_r16:      .asciz "at.ser.res16_0"
m_r20:      .asciz "at.ser.res20_0"
m_den:      .asciz "at.deser.len23_0"
m_dem:      .asciz "at.deser.magic0"
m_dv:       .asciz "at.deser.badval0"
m_deq:      .asciz "at.deser.equals1"

n_cb_tg:    .asciz "bulb.toggle_on_1"
n_cb_l1:    .asciz "bulb.lit1"
n_cb_c10:   .asciz "bulb.cooldown10"
n_cb_tg2:   .asciz "bulb.toggle_in_cd_0"
n_cb_c1:    .asciz "bulb.cooldown1"
n_cb_done:  .asciz "bulb.tick_to0_1"
n_cb_c0:    .asciz "bulb.cooldown0"
n_cb_tgoff: .asciz "bulb.toggle_off_1"
n_cb_l0:    .asciz "bulb.lit0"
n_cb_tgon:  .asciz "bulb.toggle_on_again1"
n_cb_sg1:   .asciz "bulb.ser.lit1"
n_cb_sg2:   .asciz "bulb.ser.cooldown1"
n_cb_sb:    .asciz "bulb.ser.lit0_cooldown1_0"

n_pt_cr1:   .asciz "pot.crack_to1_1"
n_pt_cr2:   .asciz "pot.crack_to2_1"
n_pt_cr3:   .asciz "pot.crack_to3_1"
n_pt_s3:    .asciz "pot.stage3"
n_pt_ck1:   .asciz "pot.cracked1"
n_pt_ic1:   .asciz "pot.is_cracked1"
n_pt_cr0:   .asciz "pot.crack_when_cracked_0"
n_pt_sg1:   .asciz "pot.ser.stage1"
n_pt_sg2:   .asciz "pot.ser.cracked0"
n_pt_sb1:   .asciz "pot.ser.stage2_cracked1_0"
n_pt_sb2:   .asciz "pot.ser.stage4_0"

n_wd_st:    .asciz "warden.start1"
n_wd_ch1:   .asciz "warden.charge1"
n_wd_st2:   .asciz "warden.start_again0"
n_wd_ch29:  .asciz "warden.charge29"
n_wd_fire:  .asciz "warden.fire_tick1"
n_wd_ch0:   .asciz "warden.charge0"
n_wd_cd60:  .asciz "warden.cooldown60"
n_wd_st3:   .asciz "warden.start_in_cd_0"
n_wd_cd1:   .asciz "warden.cooldown1"
n_wd_cdend: .asciz "warden.cooldown_end1"
n_wd_tk0:   .asciz "warden.tick_idle0"
n_wd_sg1:   .asciz "warden.ser.charge2"
n_wd_sg2:   .asciz "warden.ser.cooldown0"
n_wd_sb1:   .asciz "warden.ser.charge1_cooldown60_0"
n_wd_sb2:   .asciz "warden.ser.charge31_0"

n_sc_ad1:   .asciz "sculk.add1_1"
n_sc_ad2:   .asciz "sculk.add2_1"
n_sc_ad3:   .asciz "sculk.add3_1"
n_sc_ad4:   .asciz "sculk.add_at3_0"
n_sc_t10:   .asciz "sculk.timer10"
n_sc_drop:  .asciz "sculk.drop_tick1"
n_sc_ch2:   .asciz "sculk.charge2"
n_sc_t0:    .asciz "sculk.timer0"
n_sc_sg1:   .asciz "sculk.ser.charge2"
n_sc_sg2:   .asciz "sculk.ser.timer3"
n_sc_sb1:   .asciz "sculk.ser.charge0_timer1_0"
n_sc_sb2:   .asciz "sculk.ser.charge4_0"

.text
.global selftest16at_main
.type selftest16at_main, @function
selftest16at_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# copper_bulb
    call    copper_bulb_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Lat1
    X1      copper_bulb_get_lit, m_zero, 0
    X1      copper_bulb_get_cooldown, m_zero, 0
    X1      copper_bulb_toggle, n_cb_tg, 1
    X1      copper_bulb_get_lit, n_cb_l1, 1
    X1      copper_bulb_get_cooldown, n_cb_c10, 10
    X1      copper_bulb_toggle, n_cb_tg2, 0
    mov     r14d, 9
.Lat_cb_l1:
    mov     rdi, r13
    call    copper_bulb_tick
    dec     r14d
    jnz     .Lat_cb_l1
    X1      copper_bulb_get_cooldown, n_cb_c1, 1
    X1      copper_bulb_tick, n_cb_done, 1
    X1      copper_bulb_get_cooldown, n_cb_c0, 0
    X1      copper_bulb_toggle, n_cb_tgoff, 1
    X1      copper_bulb_get_lit, n_cb_l0, 0
    X1      copper_bulb_get_cooldown, n_cb_c0, 0
    X1      copper_bulb_tick, m_zero, 0
    X1      copper_bulb_toggle, n_cb_tgon, 1
    mov     r14d, 9
.Lat_cb_l2:
    mov     rdi, r13
    call    copper_bulb_tick
    dec     r14d
    jnz     .Lat_cb_l2
    X1N     copper_bulb_get_lit, m_gn, -1
    X1N     copper_bulb_get_cooldown, m_gn, -1
    X1N     copper_bulb_toggle, m_actn, 0
    X1N     copper_bulb_tick, m_actn, -1
    X1N     copper_bulb_reset, m_rsn, 0
    call    copper_bulb_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    copper_bulb_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    copper_bulb_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    copper_bulb_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    copper_bulb_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    copper_bulb_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    copper_bulb_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   copper_bulb_serialize, m_sern, 0
    XSERC   copper_bulb_serialize, m_serc, 0
    XSER    copper_bulb_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x31425043
    XWORD   n_cb_sg1, 4, 1
    XWORD   n_cb_sg2, 8, 1
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 0
    XSER    copper_bulb_serialize, n_cb_sb, 0
    mov     dword ptr [r13 + 0], 1
    XDEN    copper_bulb_deserialize, m_den
    XDMG    copper_bulb_deserialize, m_dem, 0x31425044
    XDVAL   copper_bulb_deserialize, 4, 0, m_dv
    XSER    copper_bulb_serialize, m_ser, 24
    XDOK    copper_bulb_deserialize, m_deq
    mov     rdi, r12
    mov     rsi, r13
    call    copper_bulb_equals
    mov     edi, eax
    XRAW    m_deq, 1
    mov     rdi, r13
    call    copper_bulb_clear
    X1      copper_bulb_get_lit, m_clr, 0
    X1      copper_bulb_get_cooldown, m_clr, 0
.Lat1:

# pot_crack
    call    pot_crack_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Lat2
    X1      pot_crack_get_stage, m_zero, 0
    X1      pot_crack_get_cracked, m_zero, 0
    X1      pot_crack_crack, n_pt_cr1, 1
    X1      pot_crack_get_stage, n_pt_sg1, 1
    X1      pot_crack_crack, n_pt_cr2, 1
    X1      pot_crack_get_stage, n_pt_cr2, 2
    X1      pot_crack_crack, n_pt_cr3, 1
    X1      pot_crack_get_stage, n_pt_s3, 3
    X1      pot_crack_get_cracked, n_pt_ck1, 1
    X1      pot_crack_is_cracked, n_pt_ic1, 1
    X1      pot_crack_crack, n_pt_cr0, 0
    X1N     pot_crack_get_stage, m_gn, -1
    X1N     pot_crack_get_cracked, m_gn, -1
    X1N     pot_crack_is_cracked, m_gn0, 0
    X1N     pot_crack_crack, m_actn, 0
    X1N     pot_crack_reset, m_rsn, 0
    X1      pot_crack_reset, n_pt_cr1, 1
    X1      pot_crack_crack, n_pt_cr1, 1
    call    pot_crack_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    pot_crack_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    pot_crack_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    pot_crack_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    pot_crack_crack
    mov     rdi, rbx
    mov     rsi, r13
    call    pot_crack_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    pot_crack_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   pot_crack_serialize, m_sern, 0
    XSERC   pot_crack_serialize, m_serc, 0
    XSER    pot_crack_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x31435450
    XWORD   n_pt_sg1, 4, 1
    XWORD   n_pt_sg2, 8, 0
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 2
    mov     dword ptr [r13 + 4], 1
    XSER    pot_crack_serialize, n_pt_sb1, 0
    mov     dword ptr [r13 + 0], 4
    mov     dword ptr [r13 + 4], 0
    XSER    pot_crack_serialize, n_pt_sb2, 0
    mov     dword ptr [r13 + 0], 1
    XDEN    pot_crack_deserialize, m_den
    XDMG    pot_crack_deserialize, m_dem, 0x31435451
    XDVAL   pot_crack_deserialize, 4, 4, m_dv
    XSER    pot_crack_serialize, m_ser, 24
    XDOK    pot_crack_deserialize, m_deq
    mov     rdi, r12
    mov     rsi, r13
    call    pot_crack_equals
    mov     edi, eax
    XRAW    m_deq, 1
    mov     rdi, r13
    call    pot_crack_clear
    X1      pot_crack_get_stage, m_clr, 0
    X1      pot_crack_get_cracked, m_clr, 0
.Lat2:

# warden_sonic
    call    warden_sonic_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Lat3
    X1      warden_sonic_get_charge, m_zero, 0
    X1      warden_sonic_get_cooldown, m_zero, 0
    X1      warden_sonic_start, n_wd_st, 1
    X1      warden_sonic_get_charge, n_wd_ch1, 1
    X1      warden_sonic_start, n_wd_st2, 0
    mov     r14d, 28
.Lat_wd_l1:
    mov     rdi, r13
    call    warden_sonic_tick
    dec     r14d
    jnz     .Lat_wd_l1
    X1      warden_sonic_get_charge, n_wd_ch29, 29
    X1      warden_sonic_tick, n_wd_fire, 1
    X1      warden_sonic_get_charge, n_wd_ch0, 0
    X1      warden_sonic_get_cooldown, n_wd_cd60, 60
    X1      warden_sonic_start, n_wd_st3, 0
    mov     r14d, 59
.Lat_wd_l2:
    mov     rdi, r13
    call    warden_sonic_tick
    dec     r14d
    jnz     .Lat_wd_l2
    X1      warden_sonic_get_cooldown, n_wd_cd1, 1
    X1      warden_sonic_tick, n_wd_cdend, 1
    X1      warden_sonic_get_cooldown, m_zero, 0
    X1      warden_sonic_tick, n_wd_tk0, 0
    X1      warden_sonic_reset, n_wd_st, 1
    X1N     warden_sonic_get_charge, m_gn, -1
    X1N     warden_sonic_get_cooldown, m_gn, -1
    X1N     warden_sonic_start, m_actn, 0
    X1N     warden_sonic_tick, m_actn, -1
    X1N     warden_sonic_reset, m_rsn, 0
    X1      warden_sonic_start, n_wd_st, 1
    mov     rdi, r13
    call    warden_sonic_tick
    call    warden_sonic_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    warden_sonic_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    warden_sonic_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    warden_sonic_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    warden_sonic_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    warden_sonic_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    warden_sonic_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   warden_sonic_serialize, m_sern, 0
    XSERC   warden_sonic_serialize, m_serc, 0
    XSER    warden_sonic_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x31534457
    XWORD   n_wd_sg1, 4, 2
    XWORD   n_wd_sg2, 8, 0
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 60
    XSER    warden_sonic_serialize, n_wd_sb1, 0
    mov     dword ptr [r13 + 0], 31
    mov     dword ptr [r13 + 4], 0
    XSER    warden_sonic_serialize, n_wd_sb2, 0
    mov     dword ptr [r13 + 0], 2
    XDEN    warden_sonic_deserialize, m_den
    XDMG    warden_sonic_deserialize, m_dem, 0x31534458
    XDVAL   warden_sonic_deserialize, 4, 31, m_dv
    XSER    warden_sonic_serialize, m_ser, 24
    XDOK    warden_sonic_deserialize, m_deq
    mov     rdi, r12
    mov     rsi, r13
    call    warden_sonic_equals
    mov     edi, eax
    XRAW    m_deq, 1
    mov     rdi, r13
    call    warden_sonic_clear
    X1      warden_sonic_get_charge, m_clr, 0
    X1      warden_sonic_get_cooldown, m_clr, 0
.Lat3:

# sculk_charge
    call    sculk_charge_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Lat4
    X1      sculk_charge_get_charge, m_zero, 0
    X1      sculk_charge_get_timer, m_zero, 0
    X1      sculk_charge_tick, m_zero, 0
    X1      sculk_charge_add, n_sc_ad1, 1
    X1      sculk_charge_add, n_sc_ad2, 1
    X1      sculk_charge_add, n_sc_ad3, 1
    X1      sculk_charge_get_charge, n_sc_ad3, 3
    X1      sculk_charge_add, n_sc_ad4, 0
    mov     r14d, 10
.Lat_sc_l1:
    mov     rdi, r13
    call    sculk_charge_tick
    dec     r14d
    jnz     .Lat_sc_l1
    X1      sculk_charge_get_timer, n_sc_t10, 10
    X1      sculk_charge_tick, n_sc_drop, 1
    X1      sculk_charge_get_charge, n_sc_ch2, 2
    X1      sculk_charge_get_timer, n_sc_t0, 0
    mov     rdi, r13
    call    sculk_charge_tick
    mov     rdi, r13
    call    sculk_charge_tick
    mov     rdi, r13
    call    sculk_charge_tick
    X1N     sculk_charge_get_charge, m_gn, -1
    X1N     sculk_charge_get_timer, m_gn, -1
    X1N     sculk_charge_add, m_actn, 0
    X1N     sculk_charge_tick, m_actn, -1
    X1N     sculk_charge_reset, m_rsn, 0
    call    sculk_charge_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    sculk_charge_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    sculk_charge_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    sculk_charge_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    sculk_charge_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    sculk_charge_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    sculk_charge_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   sculk_charge_serialize, m_sern, 0
    XSERC   sculk_charge_serialize, m_serc, 0
    XSER    sculk_charge_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x31434353
    XWORD   n_sc_sg1, 4, 2
    XWORD   n_sc_sg2, 8, 3
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    XSER    sculk_charge_serialize, n_sc_sb1, 0
    mov     dword ptr [r13 + 0], 4
    mov     dword ptr [r13 + 4], 0
    XSER    sculk_charge_serialize, n_sc_sb2, 0
    mov     dword ptr [r13 + 0], 2
    XDEN    sculk_charge_deserialize, m_den
    XDMG    sculk_charge_deserialize, m_dem, 0x31434354
    XDVAL   sculk_charge_deserialize, 4, 4, m_dv
    XSER    sculk_charge_serialize, m_ser, 24
    XDOK    sculk_charge_deserialize, m_deq
    mov     rdi, r12
    mov     rsi, r13
    call    sculk_charge_equals
    mov     edi, eax
    XRAW    m_deq, 1
    mov     rdi, r13
    call    sculk_charge_clear
    X1      sculk_charge_get_charge, m_clr, 0
    X1      sculk_charge_get_timer, m_clr, 0
.Lat4:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
