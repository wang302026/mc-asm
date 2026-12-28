.include "src/selftest16common.inc"

# Batch AH: ghast_charge, blaze_fire, zombie_villager_cure, witch_drink

.section .rodata
h_cre:      .asciz "ah.create.nonnull"
h_zero:     .asciz "ah.create.zero"
h_clr:      .asciz "ah.clear.zero"
h_gn:       .asciz "ah.null.get_m1"
h_gn0:      .asciz "ah.null.bool0"
h_actn:     .asciz "ah.null.act0"
h_rsn:      .asciz "ah.null.reset0"
h_cpn:      .asciz "ah.copy.null0"
h_cp:       .asciz "ah.copy.1"
h_eq:       .asciz "ah.copy.equals1"
h_eq0:      .asciz "ah.mutated.equals0"
h_cp2:      .asciz "ah.copy.restore1"
h_sern:     .asciz "ah.ser.null0"
h_serc:     .asciz "ah.ser.cap23_0"
h_ser:      .asciz "ah.ser.len24"
h_mg:       .asciz "ah.ser.magic"
h_r12:      .asciz "ah.ser.res12_0"
h_r16:      .asciz "ah.ser.res16_0"
h_r20:      .asciz "ah.ser.res20_0"
h_den:      .asciz "ah.deser.len23_0"
h_dem:      .asciz "ah.deser.magic0"
h_dv:       .asciz "ah.deser.badval0"
h_de:       .asciz "ah.deser.ok"
h_deeq:     .asciz "ah.deser.equals1"

n_gc_cc1:   .asciz "ghast.can_charge1"
n_gc_ic0:   .asciz "ghast.is_charging0"
n_gc_st:    .asciz "ghast.start1"
n_gc_ch20:  .asciz "ghast.charge20"
n_gc_cd80:  .asciz "ghast.cd80"
n_gc_ic1:   .asciz "ghast.is_charging1"
n_gc_st2:   .asciz "ghast.start_again0"
n_gc_done:  .asciz "ghast.20th_tick1"
n_gc_ch1:   .asciz "ghast.after19_charge1"
n_gc_ch0:   .asciz "ghast.charge0"
n_gc_cd60:  .asciz "ghast.after20_cd60"
n_gc_cc0:   .asciz "ghast.can_charge_cd0"
n_gc_sg1:   .asciz "ghast.ser.charge20"
n_gc_sg2:   .asciz "ghast.ser.cd80"
n_gc_sb1:   .asciz "ghast.ser.charge21_0"
n_gc_sb2:   .asciz "ghast.ser.charge0_cd1_0"

n_bf_ib0:   .asciz "blaze.is_bursting0"
n_bf_st:    .asciz "blaze.start1"
n_bf_b3:    .asciz "blaze.burst3"
n_bf_t6:    .asciz "blaze.timer6"
n_bf_st2:   .asciz "blaze.start_again0"
n_bf_ib1:   .asciz "blaze.is_bursting1"
n_bf_b2:    .asciz "blaze.after6_burst2"
n_bf_b1:    .asciz "blaze.after12_burst1"
n_bf_done:  .asciz "blaze.18th_tick_done1"
n_bf_b0:    .asciz "blaze.burst0"
n_bf_t0:    .asciz "blaze.timer0"
n_bf_tk0:   .asciz "blaze.tick.idle0"
n_bf_sg1:   .asciz "blaze.ser.burst3"
n_bf_sg2:   .asciz "blaze.ser.timer6"
n_bf_sb1:   .asciz "blaze.ser.burst4_0"
n_bf_sb2:   .asciz "blaze.ser.burst0_timer1_0"

n_zv_cu0:   .asciz "zcure.is_cured0"
n_zv_st:    .asciz "zcure.start1"
n_zv_cur1:  .asciz "zcure.curing1"
n_zv_st2:   .asciz "zcure.start_again0"
n_zv_p2399: .asciz "zcure.progress2399"
n_zv_done:  .asciz "zcure.2400th_tick1"
n_zv_p2400: .asciz "zcure.progress2400"
n_zv_cur0:  .asciz "zcure.curing0_end"
n_zv_cu1:   .asciz "zcure.is_cured1"
n_zv_st3:   .asciz "zcure.start_when_cured0"
n_zv_tk0:   .asciz "zcure.tick_idle0"
n_zv_sg1:   .asciz "zcure.ser.curing0"
n_zv_sg2:   .asciz "zcure.ser.progress2400"
n_zv_sb1:   .asciz "zcure.ser.progress2401_0"
n_zv_sb2:   .asciz "zcure.ser.curing1_progress2400_0"

n_wd_dk0:   .asciz "witch.is_drinking0"
n_wd_st:    .asciz "witch.start1"
n_wd_dk1:   .asciz "witch.drinking1"
n_wd_t32:   .asciz "witch.timer32"
n_wd_st2:   .asciz "witch.start_again0"
n_wd_done:  .asciz "witch.32nd_tick1"
n_wd_dk0b:  .asciz "witch.drinking0_end"
n_wd_t0:    .asciz "witch.timer0"
n_wd_tk0:   .asciz "witch.tick_idle0"
n_wd_sg1:   .asciz "witch.ser.drinking1"
n_wd_sg2:   .asciz "witch.ser.timer32"
n_wd_sb1:   .asciz "witch.ser.drinking2_0"
n_wd_sb2:   .asciz "witch.ser.drinking0_timer1_0"

.text
.global selftest16ah_main
.type selftest16ah_main, @function
selftest16ah_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ghast_charge
    call    ghast_charge_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    h_cre, 1
    test    r13, r13
    jz      .Lah1
    X1      ghast_charge_get_charge, h_zero, 0
    X1      ghast_charge_get_cooldown, h_zero, 0
    X1      ghast_charge_is_charging, n_gc_ic0, 0
    X1      ghast_charge_can_charge, n_gc_cc1, 1
    X1      ghast_charge_start, n_gc_st, 1
    X1      ghast_charge_get_charge, n_gc_ch20, 20
    X1      ghast_charge_get_cooldown, n_gc_cd80, 80
    X1      ghast_charge_is_charging, n_gc_ic1, 1
    X1      ghast_charge_start, n_gc_st2, 0
    mov     r14d, 19
.Lah_gc_l1:
    mov     rdi, r13
    call    ghast_charge_tick
    dec     r14d
    jnz     .Lah_gc_l1
    X1      ghast_charge_get_charge, n_gc_ch1, 1
    X1      ghast_charge_tick, n_gc_done, 1
    X1      ghast_charge_get_charge, n_gc_ch0, 0
    X1      ghast_charge_get_cooldown, n_gc_cd60, 60
    X1      ghast_charge_can_charge, n_gc_cc0, 0
    X1N     ghast_charge_get_charge, h_gn, -1
    X1N     ghast_charge_get_cooldown, h_gn, -1
    X1N     ghast_charge_is_charging, h_gn0, 0
    X1N     ghast_charge_can_charge, h_gn0, 0
    X1N     ghast_charge_start, h_actn, 0
    X1N     ghast_charge_tick, h_actn, -1
    X1N     ghast_charge_reset, h_rsn, 0
    mov     r14d, 60
.Lah_gc_l2:
    mov     rdi, r13
    call    ghast_charge_tick
    dec     r14d
    jnz     .Lah_gc_l2
    X1      ghast_charge_can_charge, n_gc_cc1, 1
    X1      ghast_charge_start, n_gc_st, 1
    call    ghast_charge_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    ghast_charge_copy
    mov     edi, eax
    XRAW    h_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    ghast_charge_copy
    mov     edi, eax
    XRAW    h_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    ghast_charge_equals
    mov     edi, eax
    XRAW    h_eq, 1
    mov     rdi, rbx
    call    ghast_charge_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    ghast_charge_equals
    mov     edi, eax
    XRAW    h_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    ghast_charge_copy
    mov     edi, eax
    XRAW    h_cp2, 1
    XSERN   ghast_charge_serialize, h_sern, 0
    XSERC   ghast_charge_serialize, h_serc, 0
    XSER    ghast_charge_serialize, h_ser, 24
    XWORD   h_mg, 0, 0x31434847
    XWORD   n_gc_sg1, 4, 20
    XWORD   n_gc_sg2, 8, 80
    XWORD   h_r12, 12, 0
    XWORD   h_r16, 16, 0
    XWORD   h_r20, 20, 0
    mov     dword ptr [r13 + 0], 21
    XSER    ghast_charge_serialize, n_gc_sb1, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    XSER    ghast_charge_serialize, n_gc_sb2, 0
    mov     dword ptr [r13 + 0], 20
    mov     dword ptr [r13 + 4], 80
    XDEN    ghast_charge_deserialize, h_den
    XDMG    ghast_charge_deserialize, h_dem, 0x31434848
    XDVAL   ghast_charge_deserialize, 4, 21, h_dv
    XSER    ghast_charge_serialize, h_ser, 24
    XDOK    ghast_charge_deserialize, h_de
    mov     rdi, r12
    mov     rsi, r13
    call    ghast_charge_equals
    mov     edi, eax
    XRAW    h_deeq, 1
    mov     rdi, r13
    call    ghast_charge_clear
    X1      ghast_charge_get_charge, h_clr, 0
    X1      ghast_charge_get_cooldown, h_clr, 0
.Lah1:

# blaze_fire
    call    blaze_fire_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    h_cre, 1
    test    r13, r13
    jz      .Lah2
    X1      blaze_fire_get_burst_left, h_zero, 0
    X1      blaze_fire_get_timer, h_zero, 0
    X1      blaze_fire_is_bursting, n_bf_ib0, 0
    X1      blaze_fire_tick, h_zero, 0
    X1      blaze_fire_start, n_bf_st, 1
    X1      blaze_fire_get_burst_left, n_bf_b3, 3
    X1      blaze_fire_get_timer, n_bf_t6, 6
    X1      blaze_fire_is_bursting, n_bf_ib1, 1
    X1      blaze_fire_start, n_bf_st2, 0
    mov     r14d, 6
.Lah_bf_l1:
    mov     rdi, r13
    call    blaze_fire_tick
    dec     r14d
    jnz     .Lah_bf_l1
    X1      blaze_fire_get_burst_left, n_bf_b2, 2
    X1      blaze_fire_get_timer, n_bf_t6, 6
    mov     r14d, 5
.Lah_bf_l2:
    mov     rdi, r13
    call    blaze_fire_tick
    dec     r14d
    jnz     .Lah_bf_l2
    X1      blaze_fire_tick, n_bf_t6, 0
    X1      blaze_fire_get_burst_left, n_bf_b1, 1
    X1      blaze_fire_get_timer, n_bf_t6, 6
    mov     r14d, 5
.Lah_bf_l3:
    mov     rdi, r13
    call    blaze_fire_tick
    dec     r14d
    jnz     .Lah_bf_l3
    X1      blaze_fire_tick, n_bf_done, 1
    X1      blaze_fire_get_burst_left, n_bf_b0, 0
    X1      blaze_fire_get_timer, n_bf_t0, 0
    X1      blaze_fire_tick, n_bf_tk0, 0
    X1N     blaze_fire_get_burst_left, h_gn, -1
    X1N     blaze_fire_get_timer, h_gn, -1
    X1N     blaze_fire_is_bursting, h_gn0, 0
    X1N     blaze_fire_start, h_actn, 0
    X1N     blaze_fire_tick, h_actn, -1
    X1N     blaze_fire_reset, h_rsn, 0
    X1      blaze_fire_start, n_bf_st, 1
    call    blaze_fire_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    blaze_fire_copy
    mov     edi, eax
    XRAW    h_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    blaze_fire_copy
    mov     edi, eax
    XRAW    h_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    blaze_fire_equals
    mov     edi, eax
    XRAW    h_eq, 1
    mov     rdi, rbx
    call    blaze_fire_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    blaze_fire_equals
    mov     edi, eax
    XRAW    h_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    blaze_fire_copy
    mov     edi, eax
    XRAW    h_cp2, 1
    XSERN   blaze_fire_serialize, h_sern, 0
    XSERC   blaze_fire_serialize, h_serc, 0
    XSER    blaze_fire_serialize, h_ser, 24
    XWORD   h_mg, 0, 0x31464C42
    XWORD   n_bf_sg1, 4, 3
    XWORD   n_bf_sg2, 8, 6
    XWORD   h_r12, 12, 0
    XWORD   h_r16, 16, 0
    XWORD   h_r20, 20, 0
    mov     dword ptr [r13 + 0], 4
    XSER    blaze_fire_serialize, n_bf_sb1, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    XSER    blaze_fire_serialize, n_bf_sb2, 0
    mov     dword ptr [r13 + 0], 3
    mov     dword ptr [r13 + 4], 6
    XDEN    blaze_fire_deserialize, h_den
    XDMG    blaze_fire_deserialize, h_dem, 0x31464C43
    XDVAL   blaze_fire_deserialize, 4, 4, h_dv
    XSER    blaze_fire_serialize, h_ser, 24
    XDOK    blaze_fire_deserialize, h_de
    mov     rdi, r12
    mov     rsi, r13
    call    blaze_fire_equals
    mov     edi, eax
    XRAW    h_deeq, 1
    mov     rdi, r13
    call    blaze_fire_clear
    X1      blaze_fire_get_burst_left, h_clr, 0
    X1      blaze_fire_get_timer, h_clr, 0
.Lah2:

# zombie_villager_cure
    call    zombie_villager_cure_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    h_cre, 1
    test    r13, r13
    jz      .Lah3
    X1      zombie_villager_cure_get_curing, h_zero, 0
    X1      zombie_villager_cure_get_progress, h_zero, 0
    X1      zombie_villager_cure_is_cured, n_zv_cu0, 0
    X1      zombie_villager_cure_tick, h_zero, 0
    X1      zombie_villager_cure_start, n_zv_st, 1
    X1      zombie_villager_cure_get_curing, n_zv_cur1, 1
    X1      zombie_villager_cure_start, n_zv_st2, 0
    mov     r14d, 2399
.Lah_zv_l1:
    mov     rdi, r13
    call    zombie_villager_cure_tick
    dec     r14d
    jnz     .Lah_zv_l1
    X1      zombie_villager_cure_get_progress, n_zv_p2399, 2399
    X1      zombie_villager_cure_tick, n_zv_done, 1
    X1      zombie_villager_cure_get_progress, n_zv_p2400, 2400
    X1      zombie_villager_cure_get_curing, n_zv_cur0, 0
    X1      zombie_villager_cure_is_cured, n_zv_cu1, 1
    X1      zombie_villager_cure_start, n_zv_st3, 0
    X1      zombie_villager_cure_tick, n_zv_tk0, 0
    X1N     zombie_villager_cure_get_curing, h_gn, -1
    X1N     zombie_villager_cure_get_progress, h_gn, -1
    X1N     zombie_villager_cure_is_cured, h_gn0, 0
    X1N     zombie_villager_cure_start, h_actn, 0
    X1N     zombie_villager_cure_tick, h_actn, -1
    X1N     zombie_villager_cure_reset, h_rsn, 0
    call    zombie_villager_cure_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    zombie_villager_cure_copy
    mov     edi, eax
    XRAW    h_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    zombie_villager_cure_copy
    mov     edi, eax
    XRAW    h_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    zombie_villager_cure_equals
    mov     edi, eax
    XRAW    h_eq, 1
    mov     rdi, rbx
    call    zombie_villager_cure_reset
    mov     rdi, rbx
    mov     rsi, r13
    call    zombie_villager_cure_equals
    mov     edi, eax
    XRAW    h_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    zombie_villager_cure_copy
    mov     edi, eax
    XRAW    h_cp2, 1
    XSERN   zombie_villager_cure_serialize, h_sern, 0
    XSERC   zombie_villager_cure_serialize, h_serc, 0
    XSER    zombie_villager_cure_serialize, h_ser, 24
    XWORD   h_mg, 0, 0x3143565A
    XWORD   n_zv_sg1, 4, 0
    XWORD   n_zv_sg2, 8, 2400
    XWORD   h_r12, 12, 0
    XWORD   h_r16, 16, 0
    XWORD   h_r20, 20, 0
    mov     dword ptr [r13 + 4], 2401
    XSER    zombie_villager_cure_serialize, n_zv_sb1, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 2400
    XSER    zombie_villager_cure_serialize, n_zv_sb2, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 2400
    XDEN    zombie_villager_cure_deserialize, h_den
    XDMG    zombie_villager_cure_deserialize, h_dem, 0x3143565B
    XDVAL   zombie_villager_cure_deserialize, 8, 2401, h_dv
    mov     dword ptr [rip + x16_buf + 4], 1
    XDVAL   zombie_villager_cure_deserialize, 8, 2400, h_dv
    XSER    zombie_villager_cure_serialize, h_ser, 24
    XDOK    zombie_villager_cure_deserialize, h_de
    mov     rdi, r12
    mov     rsi, r13
    call    zombie_villager_cure_equals
    mov     edi, eax
    XRAW    h_deeq, 1
    mov     rdi, r13
    call    zombie_villager_cure_clear
    X1      zombie_villager_cure_get_curing, h_clr, 0
    X1      zombie_villager_cure_get_progress, h_clr, 0
.Lah3:

# witch_drink
    call    witch_drink_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    h_cre, 1
    test    r13, r13
    jz      .Lah4
    X1      witch_drink_get_drinking, h_zero, 0
    X1      witch_drink_get_timer, h_zero, 0
    X1      witch_drink_is_drinking, n_wd_dk0, 0
    X1      witch_drink_tick, h_zero, 0
    X1      witch_drink_start, n_wd_st, 1
    X1      witch_drink_get_drinking, n_wd_dk1, 1
    X1      witch_drink_get_timer, n_wd_t32, 32
    X1      witch_drink_start, n_wd_st2, 0
    mov     r14d, 31
.Lah_wd_l1:
    mov     rdi, r13
    call    witch_drink_tick
    dec     r14d
    jnz     .Lah_wd_l1
    X1      witch_drink_tick, n_wd_done, 1
    X1      witch_drink_get_drinking, n_wd_dk0b, 0
    X1      witch_drink_get_timer, n_wd_t0, 0
    X1      witch_drink_tick, n_wd_tk0, 0
    X1N     witch_drink_get_drinking, h_gn, -1
    X1N     witch_drink_get_timer, h_gn, -1
    X1N     witch_drink_is_drinking, h_gn0, 0
    X1N     witch_drink_start, h_actn, 0
    X1N     witch_drink_tick, h_actn, -1
    X1N     witch_drink_reset, h_rsn, 0
    X1      witch_drink_start, n_wd_st, 1
    call    witch_drink_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    witch_drink_copy
    mov     edi, eax
    XRAW    h_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    witch_drink_copy
    mov     edi, eax
    XRAW    h_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    witch_drink_equals
    mov     edi, eax
    XRAW    h_eq, 1
    mov     rdi, rbx
    call    witch_drink_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    witch_drink_equals
    mov     edi, eax
    XRAW    h_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    witch_drink_copy
    mov     edi, eax
    XRAW    h_cp2, 1
    XSERN   witch_drink_serialize, h_sern, 0
    XSERC   witch_drink_serialize, h_serc, 0
    XSER    witch_drink_serialize, h_ser, 24
    XWORD   h_mg, 0, 0x31445257
    XWORD   n_wd_sg1, 4, 1
    XWORD   n_wd_sg2, 8, 32
    XWORD   h_r12, 12, 0
    XWORD   h_r16, 16, 0
    XWORD   h_r20, 20, 0
    mov     dword ptr [r13 + 0], 2
    XSER    witch_drink_serialize, n_wd_sb1, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    XSER    witch_drink_serialize, n_wd_sb2, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 32
    XDEN    witch_drink_deserialize, h_den
    XDMG    witch_drink_deserialize, h_dem, 0x31445258
    XDVAL   witch_drink_deserialize, 4, 2, h_dv
    XSER    witch_drink_serialize, h_ser, 24
    XDOK    witch_drink_deserialize, h_de
    mov     rdi, r12
    mov     rsi, r13
    call    witch_drink_equals
    mov     edi, eax
    XRAW    h_deeq, 1
    mov     rdi, r13
    call    witch_drink_clear
    X1      witch_drink_get_drinking, h_clr, 0
    X1      witch_drink_get_timer, h_clr, 0
.Lah4:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
