.include "src/selftest16common.inc"

# Batch AJ: zombie_burn, cave_spider_poison, wither_boss_phase, book_page

.section .rodata
j_cre:      .asciz "aj.create.nonnull"
j_zero:     .asciz "aj.create.zero"
j_clr:      .asciz "aj.clear.zero"
j_gn:       .asciz "aj.null.get_m1"
j_gn0:      .asciz "aj.null.bool0"
j_actn:     .asciz "aj.null.act0"
j_rsn:      .asciz "aj.null.reset0"
j_cpn:      .asciz "aj.copy.null0"
j_cp:       .asciz "aj.copy.1"
j_eq:       .asciz "aj.copy.equals1"
j_eq0:      .asciz "aj.mutated.equals0"
j_cp2:      .asciz "aj.copy.restore1"
j_sern:     .asciz "aj.ser.null0"
j_serc:     .asciz "aj.ser.cap23_0"
j_ser:      .asciz "aj.ser.len24"
j_mg:       .asciz "aj.ser.magic"
j_r12:      .asciz "aj.ser.res12_0"
j_r16:      .asciz "aj.ser.res16_0"
j_r20:      .asciz "aj.ser.res20_0"
j_den:      .asciz "aj.deser.len23_0"
j_dem:      .asciz "aj.deser.magic0"
j_dv:       .asciz "aj.deser.badval0"
j_de:       .asciz "aj.deser.ok"
j_deeq:     .asciz "aj.deser.equals1"

n_zb_ib0:   .asciz "zburn.is_burning0"
n_zb_ig0:   .asciz "zburn.ignite_day0_0"
n_zb_ig1:   .asciz "zburn.ignite_day1_1"
n_zb_b1:    .asciz "zburn.burning1"
n_zb_t160:  .asciz "zburn.timer160"
n_zb_ig2:   .asciz "zburn.ignite_again0"
n_zb_done:  .asciz "zburn.160th_tick1"
n_zb_b0:    .asciz "zburn.burning0_end"
n_zb_t0:    .asciz "zburn.timer0"
n_zb_tk0:   .asciz "zburn.tick_idle0"
n_zb_co:    .asciz "zburn.cool1"
n_zb_b0b:   .asciz "zburn.burning0_cool"
n_zb_co2:   .asciz "zburn.cool_again0"
n_zb_sg1:   .asciz "zburn.ser.burning1"
n_zb_sg2:   .asciz "zburn.ser.timer160"
n_zb_sb1:   .asciz "zburn.ser.burning2_0"
n_zb_sb2:   .asciz "zburn.ser.burning0_timer1_0"

n_cs_cb1:   .asciz "cspider.can_bite1"
n_cs_bt:    .asciz "cspider.bite1"
n_cs_cd20:  .asciz "cspider.cd20"
n_cs_p300:  .asciz "cspider.poison300"
n_cs_cb0:   .asciz "cspider.can_bite0"
n_cs_bt2:   .asciz "cspider.bite_busy0"
n_cs_cd1:   .asciz "cspider.cd1"
n_cs_p281:  .asciz "cspider.after19_poison281"
n_cs_tk20:  .asciz "cspider.20th_poison280"
n_cs_cd0:   .asciz "cspider.cd0"
n_cs_p280:  .asciz "cspider.poison280"
n_cs_cb1b:  .asciz "cspider.can_bite_again1"
n_cs_done:  .asciz "cspider.poison_last_tick1"
n_cs_p0:    .asciz "cspider.poison0"
n_cs_tk0:   .asciz "cspider.tick_idle0"
n_cs_bt3:   .asciz "cspider.bite_reset1"
n_cs_sg1:   .asciz "cspider.ser.cd20"
n_cs_sg2:   .asciz "cspider.ser.poison300"
n_cs_sb1:   .asciz "cspider.ser.cd21_0"
n_cs_sb2:   .asciz "cspider.ser.poison301_0"

n_wp_arm1:  .asciz "wphase.is_armored1"
n_wp_d0:    .asciz "wphase.damage0_0"
n_wp_d301:  .asciz "wphase.damage301_0"
n_wp_d100:  .asciz "wphase.damage100_100"
n_wp_h200:  .asciz "wphase.health200"
n_wp_p0:    .asciz "wphase.phase0"
n_wp_d50:   .asciz "wphase.damage50_50"
n_wp_h150:  .asciz "wphase.health150"
n_wp_p1:    .asciz "wphase.phase1"
n_wp_arm0:  .asciz "wphase.is_armored0"
n_wp_d150:  .asciz "wphase.damage150_150"
n_wp_h0:    .asciz "wphase.health0"
n_wp_p2:    .asciz "wphase.phase2"
n_wp_d1:    .asciz "wphase.damage_dead0"
n_wp_sg1:   .asciz "wphase.ser.health200"
n_wp_sg2:   .asciz "wphase.ser.phase0"
n_wp_sb1:   .asciz "wphase.ser.health200_phase1_0"
n_wp_sb2:   .asciz "wphase.ser.health150_phase0_0"
n_wp_sb3:   .asciz "wphase.ser.health0_phase1_0"
n_wp_sb4:   .asciz "wphase.ser.health301_0"

n_bp_nx0:   .asciz "book.next_single0"
n_bp_pv0:   .asciz "book.prev_single0"
n_bp_st5:   .asciz "book.set_total5_1"
n_bp_tot5:  .asciz "book.total5"
n_bp_nx1:   .asciz "book.next1_1"
n_bp_cur1:  .asciz "book.current1"
n_bp_nx2:   .asciz "book.next2_1"
n_bp_cur2:  .asciz "book.current2"
n_bp_gt4:   .asciz "book.goto4_1"
n_bp_cur4:  .asciz "book.current4"
n_bp_nx3:   .asciz "book.next_at_last0"
n_bp_gt5:   .asciz "book.goto5_oob0"
n_bp_gt4b:  .asciz "book.goto4_again0"
n_bp_pv1:   .asciz "book.prev1_1"
n_bp_cur3:  .asciz "book.current3"
n_bp_gt3:   .asciz "book.goto_same0"
n_bp_st2:   .asciz "book.set_total2_1"
n_bp_tot2:  .asciz "book.total2"
n_bp_cur1b: .asciz "book.current_clamped1"
n_bp_st0:   .asciz "book.set_total0_0"
n_bp_st17:  .asciz "book.set_total17_0"
n_bp_st2b:  .asciz "book.set_total_same0"
n_bp_sg1:   .asciz "book.ser.current1"
n_bp_sg2:   .asciz "book.ser.total2"
n_bp_sb1:   .asciz "book.ser.current2_total2_0"
n_bp_sb2:   .asciz "book.ser.total17_0"
n_bp_rst:   .asciz "book.reset1"
n_bp_rcur0: .asciz "book.reset.current0"
n_bp_rtot1: .asciz "book.reset.total1"

.text
.global selftest16aj_main
.type selftest16aj_main, @function
selftest16aj_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# zombie_burn
    call    zombie_burn_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    j_cre, 1
    test    r13, r13
    jz      .Laj1
    X1      zombie_burn_get_burning, j_zero, 0
    X1      zombie_burn_get_timer, j_zero, 0
    X1      zombie_burn_is_burning, n_zb_ib0, 0
    X2      zombie_burn_ignite, 0, n_zb_ig0, 0
    X2      zombie_burn_ignite, 1, n_zb_ig1, 1
    X1      zombie_burn_get_burning, n_zb_b1, 1
    X1      zombie_burn_get_timer, n_zb_t160, 160
    X2      zombie_burn_ignite, 1, n_zb_ig2, 0
    mov     r14d, 159
.Laj_zb_l1:
    mov     rdi, r13
    call    zombie_burn_tick
    dec     r14d
    jnz     .Laj_zb_l1
    X1      zombie_burn_tick, n_zb_done, 1
    X1      zombie_burn_get_burning, n_zb_b0, 0
    X1      zombie_burn_get_timer, n_zb_t0, 0
    X1      zombie_burn_tick, n_zb_tk0, 0
    X1      zombie_burn_cool, n_zb_co2, 0
    X2      zombie_burn_ignite, 1, n_zb_ig1, 1
    X1      zombie_burn_cool, n_zb_co, 1
    X1      zombie_burn_get_burning, n_zb_b0b, 0
    X1      zombie_burn_cool, n_zb_co2, 0
    X1N     zombie_burn_get_burning, j_gn, -1
    X1N     zombie_burn_get_timer, j_gn, -1
    X1N     zombie_burn_is_burning, j_gn0, 0
    X2N     zombie_burn_ignite, 1, j_actn, 0
    X1N     zombie_burn_cool, j_actn, 0
    X1N     zombie_burn_tick, j_actn, -1
    X1N     zombie_burn_reset, j_rsn, 0
    X2      zombie_burn_ignite, 1, n_zb_ig1, 1
    call    zombie_burn_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    zombie_burn_copy
    mov     edi, eax
    XRAW    j_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    zombie_burn_copy
    mov     edi, eax
    XRAW    j_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    zombie_burn_equals
    mov     edi, eax
    XRAW    j_eq, 1
    mov     rdi, rbx
    call    zombie_burn_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    zombie_burn_equals
    mov     edi, eax
    XRAW    j_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    zombie_burn_copy
    mov     edi, eax
    XRAW    j_cp2, 1
    XSERN   zombie_burn_serialize, j_sern, 0
    XSERC   zombie_burn_serialize, j_serc, 0
    XSER    zombie_burn_serialize, j_ser, 24
    XWORD   j_mg, 0, 0x314B425A
    XWORD   n_zb_sg1, 4, 1
    XWORD   n_zb_sg2, 8, 160
    XWORD   j_r12, 12, 0
    XWORD   j_r16, 16, 0
    XWORD   j_r20, 20, 0
    mov     dword ptr [r13 + 0], 2
    XSER    zombie_burn_serialize, n_zb_sb1, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    XSER    zombie_burn_serialize, n_zb_sb2, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 160
    XDEN    zombie_burn_deserialize, j_den
    XDMG    zombie_burn_deserialize, j_dem, 0x314B425B
    XDVAL   zombie_burn_deserialize, 4, 2, j_dv
    XSER    zombie_burn_serialize, j_ser, 24
    XDOK    zombie_burn_deserialize, j_de
    mov     rdi, r12
    mov     rsi, r13
    call    zombie_burn_equals
    mov     edi, eax
    XRAW    j_deeq, 1
    mov     rdi, r13
    call    zombie_burn_clear
    X1      zombie_burn_get_burning, j_clr, 0
    X1      zombie_burn_get_timer, j_clr, 0
.Laj1:

# cave_spider_poison
    call    cave_spider_poison_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    j_cre, 1
    test    r13, r13
    jz      .Laj2
    X1      cave_spider_poison_get_cooldown, j_zero, 0
    X1      cave_spider_poison_get_poison_ticks, j_zero, 0
    X1      cave_spider_poison_can_bite, n_cs_cb1, 1
    X1      cave_spider_poison_bite, n_cs_bt, 1
    X1      cave_spider_poison_get_cooldown, n_cs_cd20, 20
    X1      cave_spider_poison_get_poison_ticks, n_cs_p300, 300
    X1      cave_spider_poison_can_bite, n_cs_cb0, 0
    X1      cave_spider_poison_bite, n_cs_bt2, 0
    mov     r14d, 19
.Laj_cs_l1:
    mov     rdi, r13
    call    cave_spider_poison_tick
    dec     r14d
    jnz     .Laj_cs_l1
    X1      cave_spider_poison_get_cooldown, n_cs_cd1, 1
    X1      cave_spider_poison_get_poison_ticks, n_cs_p281, 281
    X1      cave_spider_poison_tick, n_cs_p280, 0
    X1      cave_spider_poison_get_cooldown, n_cs_cd0, 0
    X1      cave_spider_poison_get_poison_ticks, n_cs_p280, 280
    X1      cave_spider_poison_can_bite, n_cs_cb1b, 1
    mov     r14d, 279
.Laj_cs_l2:
    mov     rdi, r13
    call    cave_spider_poison_tick
    dec     r14d
    jnz     .Laj_cs_l2
    X1      cave_spider_poison_tick, n_cs_done, 1
    X1      cave_spider_poison_get_poison_ticks, n_cs_p0, 0
    X1      cave_spider_poison_tick, n_cs_tk0, 0
    X1N     cave_spider_poison_get_cooldown, j_gn, -1
    X1N     cave_spider_poison_get_poison_ticks, j_gn, -1
    X1N     cave_spider_poison_can_bite, j_gn0, 0
    X1N     cave_spider_poison_bite, j_actn, 0
    X1N     cave_spider_poison_tick, j_actn, -1
    X1N     cave_spider_poison_reset, j_rsn, 0
    X1      cave_spider_poison_bite, n_cs_bt3, 1
    call    cave_spider_poison_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    cave_spider_poison_copy
    mov     edi, eax
    XRAW    j_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    cave_spider_poison_copy
    mov     edi, eax
    XRAW    j_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    cave_spider_poison_equals
    mov     edi, eax
    XRAW    j_eq, 1
    mov     rdi, rbx
    call    cave_spider_poison_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    cave_spider_poison_equals
    mov     edi, eax
    XRAW    j_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    cave_spider_poison_copy
    mov     edi, eax
    XRAW    j_cp2, 1
    XSERN   cave_spider_poison_serialize, j_sern, 0
    XSERC   cave_spider_poison_serialize, j_serc, 0
    XSER    cave_spider_poison_serialize, j_ser, 24
    XWORD   j_mg, 0, 0x31505343
    XWORD   n_cs_sg1, 4, 20
    XWORD   n_cs_sg2, 8, 300
    XWORD   j_r12, 12, 0
    XWORD   j_r16, 16, 0
    XWORD   j_r20, 20, 0
    mov     dword ptr [r13 + 0], 21
    XSER    cave_spider_poison_serialize, n_cs_sb1, 0
    mov     dword ptr [r13 + 0], 20
    mov     dword ptr [r13 + 4], 301
    XSER    cave_spider_poison_serialize, n_cs_sb2, 0
    mov     dword ptr [r13 + 4], 300
    XDEN    cave_spider_poison_deserialize, j_den
    XDMG    cave_spider_poison_deserialize, j_dem, 0x31505344
    XDVAL   cave_spider_poison_deserialize, 8, 301, j_dv
    XSER    cave_spider_poison_serialize, j_ser, 24
    XDOK    cave_spider_poison_deserialize, j_de
    mov     rdi, r12
    mov     rsi, r13
    call    cave_spider_poison_equals
    mov     edi, eax
    XRAW    j_deeq, 1
    mov     rdi, r13
    call    cave_spider_poison_clear
    X1      cave_spider_poison_get_cooldown, j_clr, 0
    X1      cave_spider_poison_get_poison_ticks, j_clr, 0
.Laj2:

# wither_boss_phase
    call    wither_boss_phase_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    j_cre, 1
    test    r13, r13
    jz      .Laj3
    X1      wither_boss_phase_get_health, n_wp_h200, 300
    X1      wither_boss_phase_get_phase, n_wp_p0, 0
    X1      wither_boss_phase_is_armored, n_wp_arm1, 1
    X2      wither_boss_phase_damage, 0, n_wp_d0, 0
    X2      wither_boss_phase_damage, 301, n_wp_d301, 0
    X2      wither_boss_phase_damage, 100, n_wp_d100, 100
    X1      wither_boss_phase_get_health, n_wp_h200, 200
    X1      wither_boss_phase_get_phase, n_wp_p0, 0
    X2      wither_boss_phase_damage, 50, n_wp_d50, 50
    X1      wither_boss_phase_get_health, n_wp_h150, 150
    X1      wither_boss_phase_get_phase, n_wp_p1, 1
    X1      wither_boss_phase_is_armored, n_wp_arm0, 0
    X2      wither_boss_phase_damage, 150, n_wp_d150, 150
    X1      wither_boss_phase_get_health, n_wp_h0, 0
    X1      wither_boss_phase_get_phase, n_wp_p2, 2
    X2      wither_boss_phase_damage, 1, n_wp_d1, 0
    X1N     wither_boss_phase_get_health, j_gn, -1
    X1N     wither_boss_phase_get_phase, j_gn, -1
    X1N     wither_boss_phase_is_armored, j_gn0, 0
    X2N     wither_boss_phase_damage, 10, j_actn, -1
    X1N     wither_boss_phase_reset, j_rsn, 0
    X1      wither_boss_phase_reset, n_wp_d0, 1
    X1      wither_boss_phase_get_health, n_wp_h200, 300
    X1      wither_boss_phase_get_phase, n_wp_p0, 0
    X2      wither_boss_phase_damage, 100, n_wp_d100, 100
    call    wither_boss_phase_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    wither_boss_phase_copy
    mov     edi, eax
    XRAW    j_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    wither_boss_phase_copy
    mov     edi, eax
    XRAW    j_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    wither_boss_phase_equals
    mov     edi, eax
    XRAW    j_eq, 1
    mov     rdi, rbx
    mov     esi, 10
    call    wither_boss_phase_damage
    mov     rdi, rbx
    mov     rsi, r13
    call    wither_boss_phase_equals
    mov     edi, eax
    XRAW    j_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    wither_boss_phase_copy
    mov     edi, eax
    XRAW    j_cp2, 1
    XSERN   wither_boss_phase_serialize, j_sern, 0
    XSERC   wither_boss_phase_serialize, j_serc, 0
    XSER    wither_boss_phase_serialize, j_ser, 24
    XWORD   j_mg, 0, 0x31504257
    XWORD   n_wp_sg1, 4, 200
    XWORD   n_wp_sg2, 8, 0
    XWORD   j_r12, 12, 0
    XWORD   j_r16, 16, 0
    XWORD   j_r20, 20, 0
    mov     dword ptr [r13 + 4], 1
    XSER    wither_boss_phase_serialize, n_wp_sb1, 0
    mov     dword ptr [r13 + 0], 150
    mov     dword ptr [r13 + 4], 0
    XSER    wither_boss_phase_serialize, n_wp_sb2, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    XSER    wither_boss_phase_serialize, n_wp_sb3, 0
    mov     dword ptr [r13 + 0], 301
    mov     dword ptr [r13 + 4], 0
    XSER    wither_boss_phase_serialize, n_wp_sb4, 0
    mov     dword ptr [r13 + 0], 200
    mov     dword ptr [r13 + 4], 0
    XDEN    wither_boss_phase_deserialize, j_den
    XDMG    wither_boss_phase_deserialize, j_dem, 0x31504258
    XDVAL   wither_boss_phase_deserialize, 8, 1, j_dv
    XSER    wither_boss_phase_serialize, j_ser, 24
    XDOK    wither_boss_phase_deserialize, j_de
    mov     rdi, r12
    mov     rsi, r13
    call    wither_boss_phase_equals
    mov     edi, eax
    XRAW    j_deeq, 1
    mov     rdi, r13
    call    wither_boss_phase_clear
    X1      wither_boss_phase_get_health, j_clr, 0
    X1      wither_boss_phase_get_phase, j_clr, 0
.Laj3:

# book_page
    call    book_page_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    j_cre, 1
    test    r13, r13
    jz      .Laj4
    X1      book_page_get_current, j_zero, 0
    X1      book_page_get_total, n_bp_rst, 1
    X1      book_page_next, n_bp_nx0, 0
    X1      book_page_prev, n_bp_pv0, 0
    X2      book_page_set_total, 5, n_bp_st5, 1
    X1      book_page_get_total, n_bp_tot5, 5
    X1      book_page_next, n_bp_nx1, 1
    X1      book_page_get_current, n_bp_cur1, 1
    X1      book_page_next, n_bp_nx2, 1
    X1      book_page_get_current, n_bp_cur2, 2
    X2      book_page_goto, 4, n_bp_gt4, 1
    X1      book_page_get_current, n_bp_cur4, 4
    X1      book_page_next, n_bp_nx3, 0
    X2      book_page_goto, 5, n_bp_gt5, 0
    X2      book_page_goto, 4, n_bp_gt4b, 0
    X1      book_page_prev, n_bp_pv1, 1
    X1      book_page_get_current, n_bp_cur3, 3
    X2      book_page_goto, 3, n_bp_gt3, 0
    X2      book_page_set_total, 2, n_bp_st2, 1
    X1      book_page_get_total, n_bp_tot2, 2
    X1      book_page_get_current, n_bp_cur1b, 1
    X2      book_page_set_total, 0, n_bp_st0, 0
    X2      book_page_set_total, 17, n_bp_st17, 0
    X2      book_page_set_total, 2, n_bp_st2b, 0
    X1N     book_page_get_current, j_gn, -1
    X1N     book_page_get_total, j_gn, -1
    X1N     book_page_next, j_actn, 0
    X1N     book_page_prev, j_actn, 0
    X2N     book_page_goto, 0, j_actn, 0
    X2N     book_page_set_total, 1, j_actn, 0
    X1N     book_page_reset, j_rsn, 0
    call    book_page_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    book_page_copy
    mov     edi, eax
    XRAW    j_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    book_page_copy
    mov     edi, eax
    XRAW    j_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    book_page_equals
    mov     edi, eax
    XRAW    j_eq, 1
    mov     rdi, rbx
    call    book_page_prev
    mov     rdi, rbx
    mov     rsi, r13
    call    book_page_equals
    mov     edi, eax
    XRAW    j_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    book_page_copy
    mov     edi, eax
    XRAW    j_cp2, 1
    XSERN   book_page_serialize, j_sern, 0
    XSERC   book_page_serialize, j_serc, 0
    XSER    book_page_serialize, j_ser, 24
    XWORD   j_mg, 0, 0x31504B42
    XWORD   n_bp_sg1, 4, 1
    XWORD   n_bp_sg2, 8, 2
    XWORD   j_r12, 12, 0
    XWORD   j_r16, 16, 0
    XWORD   j_r20, 20, 0
    mov     dword ptr [r13 + 0], 2
    XSER    book_page_serialize, n_bp_sb1, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 17
    XSER    book_page_serialize, n_bp_sb2, 0
    mov     dword ptr [r13 + 4], 2
    XDEN    book_page_deserialize, j_den
    XDMG    book_page_deserialize, j_dem, 0x31504B43
    XDVAL   book_page_deserialize, 4, 2, j_dv
    XSER    book_page_serialize, j_ser, 24
    XDOK    book_page_deserialize, j_de
    mov     rdi, r12
    mov     rsi, r13
    call    book_page_equals
    mov     edi, eax
    XRAW    j_deeq, 1
    mov     rdi, r13
    call    book_page_reset
    mov     edi, eax
    XRAW    n_bp_rst, 1
    X1      book_page_get_current, n_bp_rcur0, 0
    X1      book_page_get_total, n_bp_rtot1, 1
    mov     rdi, r13
    call    book_page_clear
    X1      book_page_get_current, j_clr, 0
    X1      book_page_get_total, j_clr, 0
.Laj4:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
