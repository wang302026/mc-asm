.include "src/selftest16common.inc"

# Batch AF: bee_sting, wither_shield, warden_dig, wolf_beg

.section .rodata
f_cre:      .asciz "af.create.nonnull"
f_zero:     .asciz "af.create.zero"
f_clr:      .asciz "af.clear.zero"
f_gn:       .asciz "af.null.get_m1"
f_gn0:      .asciz "af.null.bool0"
f_actn:     .asciz "af.null.act0"
f_rsn:      .asciz "af.null.reset0"
f_cpn:      .asciz "af.copy.null0"
f_cp:       .asciz "af.copy.1"
f_eq:       .asciz "af.copy.equals1"
f_eq0:      .asciz "af.mutated.equals0"
f_cp2:      .asciz "af.copy.restore1"
f_sern:     .asciz "af.ser.null0"
f_serc:     .asciz "af.ser.cap23_0"
f_ser:      .asciz "af.ser.len24"
f_mg:       .asciz "af.ser.magic"
f_r12:      .asciz "af.ser.res12_0"
f_r16:      .asciz "af.ser.res16_0"
f_r20:      .asciz "af.ser.res20_0"
f_den:      .asciz "af.deser.len23_0"
f_dem:      .asciz "af.deser.magic0"
f_dv:       .asciz "af.deser.badval0"
f_de:       .asciz "af.deser.ok"
f_deeq:     .asciz "af.deser.equals1"

n_bs_is0:   .asciz "beesting.is_stung0"
n_bs_st:    .asciz "beesting.sting1"
n_bs_st1:   .asciz "beesting.stung1"
n_bs_d20:   .asciz "beesting.timer20"
n_bs_st2:   .asciz "beesting.sting_again0"
n_bs_done:  .asciz "beesting.tick.last1"
n_bs_d0:    .asciz "beesting.timer0"
n_bs_tk0:   .asciz "beesting.tick.dead0"
n_bs_sg1:   .asciz "beesting.ser.stung1"
n_bs_sg2:   .asciz "beesting.ser.timer20"
n_bs_sb1:   .asciz "beesting.ser.stung2_0"
n_bs_sb2:   .asciz "beesting.ser.stung0_timer1_0"

n_ws_sh300: .asciz "wither.shield300"
n_ws_ph0:   .asciz "wither.phase0"
n_ws_p20:   .asciz "wither.is_phase2_0"
n_ws_d0:    .asciz "wither.damage0_0"
n_ws_d301:  .asciz "wither.damage301_0"
n_ws_d50:   .asciz "wither.damage50_50"
n_ws_sh250: .asciz "wither.shield250"
n_ws_d300:  .asciz "wither.damage300_250"
n_ws_sh0:   .asciz "wither.shield0"
n_ws_ph1:   .asciz "wither.phase1"
n_ws_p21:   .asciz "wither.is_phase2_1"
n_ws_d1:    .asciz "wither.damage_phase2_0"
n_ws_rst:   .asciz "wither.reset.restore300"
n_ws_sg1:   .asciz "wither.ser.shield250"
n_ws_sg2:   .asciz "wither.ser.phase0"
n_ws_sb1:   .asciz "wither.ser.phase0_shield0_0"
n_ws_sb2:   .asciz "wither.ser.phase1_shield1_0"
n_ws_sb3:   .asciz "wither.ser.shield301_0"

n_wd_dg0:   .asciz "wdig.is_digging0"
n_wd_st:    .asciz "wdig.start1"
n_wd_dg1:   .asciz "wdig.digging1"
n_wd_t120:  .asciz "wdig.timer120"
n_wd_st2:   .asciz "wdig.start_again0"
n_wd_done:  .asciz "wdig.tick.last1"
n_wd_dg0b:  .asciz "wdig.digging0"
n_wd_t0:    .asciz "wdig.timer0"
n_wd_tk0:   .asciz "wdig.tick.idle0"
n_wd_sg1:   .asciz "wdig.ser.digging1"
n_wd_sg2:   .asciz "wdig.ser.timer120"
n_wd_sb1:   .asciz "wdig.ser.digging2_0"
n_wd_sb2:   .asciz "wdig.ser.digging0_timer1_0"

n_wb_bg0:   .asciz "wolfbeg.is_begging0"
n_wb_st:    .asciz "wolfbeg.start1"
n_wb_bg1:   .asciz "wolfbeg.begging1"
n_wb_t40:   .asciz "wolfbeg.ticks40"
n_wb_st2:   .asciz "wolfbeg.start_again0"
n_wb_done:  .asciz "wolfbeg.tick.last1"
n_wb_bg0b:  .asciz "wolfbeg.begging0"
n_wb_st3:   .asciz "wolfbeg.restart1"
n_wb_sp:    .asciz "wolfbeg.stop1"
n_wb_sp2:   .asciz "wolfbeg.stop_again0"
n_wb_t0:    .asciz "wolfbeg.ticks0"
n_wb_sg1:   .asciz "wolfbeg.ser.begging1"
n_wb_sg2:   .asciz "wolfbeg.ser.ticks40"
n_wb_sb1:   .asciz "wolfbeg.ser.begging2_0"
n_wb_sb2:   .asciz "wolfbeg.ser.begging0_ticks1_0"

.text
.global selftest16af_main
.type selftest16af_main, @function
selftest16af_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# bee_sting
    call    bee_sting_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    f_cre, 1
    test    r13, r13
    jz      .Laf1
    X1      bee_sting_get_stung, f_zero, 0
    X1      bee_sting_get_death_timer, f_zero, 0
    X1      bee_sting_is_stung, n_bs_is0, 0
    X1      bee_sting_tick, f_zero, 0
    X1      bee_sting_sting, n_bs_st, 1
    X1      bee_sting_get_stung, n_bs_st1, 1
    X1      bee_sting_get_death_timer, n_bs_d20, 20
    X1      bee_sting_sting, n_bs_st2, 0
    mov     r14d, 19
.Laf_bs_l1:
    mov     rdi, r13
    call    bee_sting_tick
    dec     r14d
    jnz     .Laf_bs_l1
    X1      bee_sting_tick, n_bs_done, 1
    X1      bee_sting_get_death_timer, n_bs_d0, 0
    X1      bee_sting_tick, n_bs_tk0, 0
    X1N     bee_sting_get_stung, f_gn, -1
    X1N     bee_sting_get_death_timer, f_gn, -1
    X1N     bee_sting_is_stung, f_gn0, 0
    X1N     bee_sting_sting, f_actn, 0
    X1N     bee_sting_tick, f_actn, -1
    X1N     bee_sting_reset, f_rsn, 0
    call    bee_sting_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    bee_sting_copy
    mov     edi, eax
    XRAW    f_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    bee_sting_copy
    mov     edi, eax
    XRAW    f_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    bee_sting_equals
    mov     edi, eax
    XRAW    f_eq, 1
    mov     rdi, rbx
    call    bee_sting_reset
    mov     rdi, rbx
    mov     rsi, r13
    call    bee_sting_equals
    mov     edi, eax
    XRAW    f_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    bee_sting_copy
    mov     edi, eax
    XRAW    f_cp2, 1
    XSERN   bee_sting_serialize, f_sern, 0
    XSERC   bee_sting_serialize, f_serc, 0
    XSER    bee_sting_serialize, f_ser, 24
    XWORD   f_mg, 0, 0x31545342
    XWORD   n_bs_sg1, 4, 1
    XWORD   n_bs_sg2, 8, 0
    XWORD   f_r12, 12, 0
    XWORD   f_r16, 16, 0
    XWORD   f_r20, 20, 0
    mov     dword ptr [r13 + 0], 2
    XSER    bee_sting_serialize, n_bs_sb1, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    XSER    bee_sting_serialize, n_bs_sb2, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 0
    XDEN    bee_sting_deserialize, f_den
    XDMG    bee_sting_deserialize, f_dem, 0x31545343
    XDVAL   bee_sting_deserialize, 4, 0, f_dv
    mov     dword ptr [rip + x16_buf + 8], 5
    XDVAL   bee_sting_deserialize, 4, 0, f_dv
    XSER    bee_sting_serialize, f_ser, 24
    XDOK    bee_sting_deserialize, f_de
    mov     rdi, r12
    mov     rsi, r13
    call    bee_sting_equals
    mov     edi, eax
    XRAW    f_deeq, 1
    mov     rdi, r13
    call    bee_sting_clear
    X1      bee_sting_get_stung, f_clr, 0
    X1      bee_sting_get_death_timer, f_clr, 0
.Laf1:

# wither_shield
    call    wither_shield_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    f_cre, 1
    test    r13, r13
    jz      .Laf2
    X1      wither_shield_get_shield, n_ws_sh300, 300
    X1      wither_shield_get_phase, n_ws_ph0, 0
    X1      wither_shield_is_phase2, n_ws_p20, 0
    X2      wither_shield_damage, 0, n_ws_d0, 0
    X2      wither_shield_damage, 301, n_ws_d301, 0
    X2      wither_shield_damage, 50, n_ws_d50, 50
    X1      wither_shield_get_shield, n_ws_sh250, 250
    X2      wither_shield_damage, 300, n_ws_d300, 250
    X1      wither_shield_get_shield, n_ws_sh0, 0
    X1      wither_shield_get_phase, n_ws_ph1, 1
    X1      wither_shield_is_phase2, n_ws_p21, 1
    X2      wither_shield_damage, 1, n_ws_d1, 0
    X1N     wither_shield_get_shield, f_gn, -1
    X1N     wither_shield_get_phase, f_gn, -1
    X1N     wither_shield_is_phase2, f_gn0, 0
    X2N     wither_shield_damage, 10, f_actn, -1
    X1N     wither_shield_reset, f_rsn, 0
    X1      wither_shield_reset, n_ws_sh300, 1
    X1      wither_shield_get_phase, n_ws_ph0, 0
    X2      wither_shield_damage, 50, n_ws_d50, 50
    call    wither_shield_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    wither_shield_copy
    mov     edi, eax
    XRAW    f_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    wither_shield_copy
    mov     edi, eax
    XRAW    f_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    wither_shield_equals
    mov     edi, eax
    XRAW    f_eq, 1
    mov     rdi, rbx
    mov     esi, 10
    call    wither_shield_damage
    mov     rdi, rbx
    mov     rsi, r13
    call    wither_shield_equals
    mov     edi, eax
    XRAW    f_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    wither_shield_copy
    mov     edi, eax
    XRAW    f_cp2, 1
    XSERN   wither_shield_serialize, f_sern, 0
    XSERC   wither_shield_serialize, f_serc, 0
    XSER    wither_shield_serialize, f_ser, 24
    XWORD   f_mg, 0, 0x31485357
    XWORD   n_ws_sg1, 4, 250
    XWORD   n_ws_sg2, 8, 0
    XWORD   f_r12, 12, 0
    XWORD   f_r16, 16, 0
    XWORD   f_r20, 20, 0
    mov     dword ptr [r13 + 0], 0
    XSER    wither_shield_serialize, n_ws_sb1, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 1
    XSER    wither_shield_serialize, n_ws_sb2, 0
    mov     dword ptr [r13 + 0], 301
    mov     dword ptr [r13 + 4], 0
    XSER    wither_shield_serialize, n_ws_sb3, 0
    mov     dword ptr [r13 + 0], 250
    mov     dword ptr [r13 + 4], 0
    XDEN    wither_shield_deserialize, f_den
    XDMG    wither_shield_deserialize, f_dem, 0x31485358
    XDVAL   wither_shield_deserialize, 8, 1, f_dv
    XSER    wither_shield_serialize, f_ser, 24
    XDOK    wither_shield_deserialize, f_de
    mov     rdi, r12
    mov     rsi, r13
    call    wither_shield_equals
    mov     edi, eax
    XRAW    f_deeq, 1
    mov     rdi, r13
    call    wither_shield_clear
    X1      wither_shield_get_shield, f_clr, 0
    X1      wither_shield_get_phase, f_clr, 0
.Laf2:

# warden_dig
    call    warden_dig_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    f_cre, 1
    test    r13, r13
    jz      .Laf3
    X1      warden_dig_get_digging, f_zero, 0
    X1      warden_dig_get_timer, f_zero, 0
    X1      warden_dig_is_digging, n_wd_dg0, 0
    X1      warden_dig_tick, f_zero, 0
    X1      warden_dig_start, n_wd_st, 1
    X1      warden_dig_get_digging, n_wd_dg1, 1
    X1      warden_dig_get_timer, n_wd_t120, 120
    X1      warden_dig_start, n_wd_st2, 0
    mov     r14d, 119
.Laf_wd_l1:
    mov     rdi, r13
    call    warden_dig_tick
    dec     r14d
    jnz     .Laf_wd_l1
    X1      warden_dig_tick, n_wd_done, 1
    X1      warden_dig_get_digging, n_wd_dg0b, 0
    X1      warden_dig_get_timer, n_wd_t0, 0
    X1      warden_dig_tick, n_wd_tk0, 0
    X1N     warden_dig_get_digging, f_gn, -1
    X1N     warden_dig_get_timer, f_gn, -1
    X1N     warden_dig_is_digging, f_gn0, 0
    X1N     warden_dig_start, f_actn, 0
    X1N     warden_dig_tick, f_actn, -1
    X1N     warden_dig_reset, f_rsn, 0
    X1      warden_dig_start, n_wd_st, 1
    call    warden_dig_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    warden_dig_copy
    mov     edi, eax
    XRAW    f_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    warden_dig_copy
    mov     edi, eax
    XRAW    f_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    warden_dig_equals
    mov     edi, eax
    XRAW    f_eq, 1
    mov     rdi, rbx
    call    warden_dig_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    warden_dig_equals
    mov     edi, eax
    XRAW    f_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    warden_dig_copy
    mov     edi, eax
    XRAW    f_cp2, 1
    XSERN   warden_dig_serialize, f_sern, 0
    XSERC   warden_dig_serialize, f_serc, 0
    XSER    warden_dig_serialize, f_ser, 24
    XWORD   f_mg, 0, 0x31474457
    XWORD   n_wd_sg1, 4, 1
    XWORD   n_wd_sg2, 8, 120
    XWORD   f_r12, 12, 0
    XWORD   f_r16, 16, 0
    XWORD   f_r20, 20, 0
    mov     dword ptr [r13 + 0], 2
    XSER    warden_dig_serialize, n_wd_sb1, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    XSER    warden_dig_serialize, n_wd_sb2, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 120
    XDEN    warden_dig_deserialize, f_den
    XDMG    warden_dig_deserialize, f_dem, 0x31474458
    XDVAL   warden_dig_deserialize, 4, 2, f_dv
    XSER    warden_dig_serialize, f_ser, 24
    XDOK    warden_dig_deserialize, f_de
    mov     rdi, r12
    mov     rsi, r13
    call    warden_dig_equals
    mov     edi, eax
    XRAW    f_deeq, 1
    mov     rdi, r13
    call    warden_dig_clear
    X1      warden_dig_get_digging, f_clr, 0
    X1      warden_dig_get_timer, f_clr, 0
.Laf3:

# wolf_beg
    call    wolf_beg_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    f_cre, 1
    test    r13, r13
    jz      .Laf4
    X1      wolf_beg_get_begging, f_zero, 0
    X1      wolf_beg_get_ticks, f_zero, 0
    X1      wolf_beg_is_begging, n_wb_bg0, 0
    X1      wolf_beg_tick, f_zero, 0
    X1      wolf_beg_start, n_wb_st, 1
    X1      wolf_beg_get_begging, n_wb_bg1, 1
    X1      wolf_beg_get_ticks, n_wb_t40, 40
    X1      wolf_beg_start, n_wb_st2, 0
    mov     r14d, 39
.Laf_wb_l1:
    mov     rdi, r13
    call    wolf_beg_tick
    dec     r14d
    jnz     .Laf_wb_l1
    X1      wolf_beg_tick, n_wb_done, 1
    X1      wolf_beg_get_begging, n_wb_bg0b, 0
    X1      wolf_beg_start, n_wb_st3, 1
    X1      wolf_beg_stop, n_wb_sp, 1
    X1      wolf_beg_stop, n_wb_sp2, 0
    X1      wolf_beg_get_ticks, n_wb_t0, 0
    X1      wolf_beg_tick, f_zero, 0
    X1N     wolf_beg_get_begging, f_gn, -1
    X1N     wolf_beg_get_ticks, f_gn, -1
    X1N     wolf_beg_is_begging, f_gn0, 0
    X1N     wolf_beg_start, f_actn, 0
    X1N     wolf_beg_stop, f_actn, 0
    X1N     wolf_beg_tick, f_actn, -1
    X1N     wolf_beg_reset, f_rsn, 0
    X1      wolf_beg_start, n_wb_st, 1
    call    wolf_beg_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    wolf_beg_copy
    mov     edi, eax
    XRAW    f_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    wolf_beg_copy
    mov     edi, eax
    XRAW    f_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    wolf_beg_equals
    mov     edi, eax
    XRAW    f_eq, 1
    mov     rdi, rbx
    call    wolf_beg_stop
    mov     rdi, rbx
    mov     rsi, r13
    call    wolf_beg_equals
    mov     edi, eax
    XRAW    f_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    wolf_beg_copy
    mov     edi, eax
    XRAW    f_cp2, 1
    XSERN   wolf_beg_serialize, f_sern, 0
    XSERC   wolf_beg_serialize, f_serc, 0
    XSER    wolf_beg_serialize, f_ser, 24
    XWORD   f_mg, 0, 0x31474257
    XWORD   n_wb_sg1, 4, 1
    XWORD   n_wb_sg2, 8, 40
    XWORD   f_r12, 12, 0
    XWORD   f_r16, 16, 0
    XWORD   f_r20, 20, 0
    mov     dword ptr [r13 + 0], 2
    XSER    wolf_beg_serialize, n_wb_sb1, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    XSER    wolf_beg_serialize, n_wb_sb2, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 40
    XDEN    wolf_beg_deserialize, f_den
    XDMG    wolf_beg_deserialize, f_dem, 0x31474258
    XDVAL   wolf_beg_deserialize, 4, 2, f_dv
    XSER    wolf_beg_serialize, f_ser, 24
    XDOK    wolf_beg_deserialize, f_de
    mov     rdi, r12
    mov     rsi, r13
    call    wolf_beg_equals
    mov     edi, eax
    XRAW    f_deeq, 1
    mov     rdi, r13
    call    wolf_beg_clear
    X1      wolf_beg_get_begging, f_clr, 0
    X1      wolf_beg_get_ticks, f_clr, 0
.Laf4:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
