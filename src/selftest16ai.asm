.include "src/selftest16common.inc"

# Batch AI: wandering_trader_despawn, allay_item, breeze_cycle, fox_pounce

.section .rodata
i_cre:      .asciz "ai.create.nonnull"
i_zero:     .asciz "ai.create.zero"
i_clr:      .asciz "ai.clear.zero"
i_gn:       .asciz "ai.null.get_m1"
i_gn0:      .asciz "ai.null.bool0"
i_actn:     .asciz "ai.null.act0"
i_rsn:      .asciz "ai.null.reset0"
i_cpn:      .asciz "ai.copy.null0"
i_cp:       .asciz "ai.copy.1"
i_eq:       .asciz "ai.copy.equals1"
i_eq0:      .asciz "ai.mutated.equals0"
i_cp2:      .asciz "ai.copy.restore1"
i_sern:     .asciz "ai.ser.null0"
i_serc:     .asciz "ai.ser.cap23_0"
i_ser:      .asciz "ai.ser.len24"
i_mg:       .asciz "ai.ser.magic"
i_r12:      .asciz "ai.ser.res12_0"
i_r16:      .asciz "ai.ser.res16_0"
i_r20:      .asciz "ai.ser.res20_0"
i_den:      .asciz "ai.deser.len23_0"
i_dem:      .asciz "ai.deser.magic0"
i_dv:       .asciz "ai.deser.badval0"
i_de:       .asciz "ai.deser.ok"
i_deeq:     .asciz "ai.deser.equals1"

n_wt_t48000: .asciz "wtrader.timer48000"
n_wt_tr0:   .asciz "wtrader.traded0"
n_wt_trd0:  .asciz "wtrader.is_traded0"
n_wt_t1:    .asciz "wtrader.timer1"
n_wt_done:  .asciz "wtrader.last_tick1"
n_wt_t0:    .asciz "wtrader.timer0"
n_wt_tk0:   .asciz "wtrader.tick_idle0"
n_wt_mt:    .asciz "wtrader.mark_traded1"
n_wt_tr1:   .asciz "wtrader.traded1"
n_wt_trd1:  .asciz "wtrader.is_traded1"
n_wt_mt2:   .asciz "wtrader.mark_again0"
n_wt_tkn:   .asciz "wtrader.traded_tick0"
n_wt_rst:   .asciz "wtrader.reset1"
n_wt_sg1:   .asciz "wtrader.ser.timer48000"
n_wt_sg2:   .asciz "wtrader.ser.traded0"
n_wt_sb1:   .asciz "wtrader.ser.timer48001_0"
n_wt_sb2:   .asciz "wtrader.ser.traded1_timer1_0"

n_al_pk:    .asciz "allay.pickup1"
n_al_h1:    .asciz "allay.holding1"
n_al_pk2:   .asciz "allay.pickup_again0"
n_al_th:    .asciz "allay.throw1"
n_al_h0:    .asciz "allay.holding0"
n_al_cd20:  .asciz "allay.throw_cd20"
n_al_th2:   .asciz "allay.throw_empty0"
n_al_done:  .asciz "allay.tick.last1"
n_al_cd0:   .asciz "allay.cd0"
n_al_sg1:   .asciz "allay.ser.holding1"
n_al_sg2:   .asciz "allay.ser.cd20"
n_al_sb1:   .asciz "allay.ser.holding2_0"
n_al_sb2:   .asciz "allay.ser.holding0_cd1_0"

n_bz_j3:    .asciz "breeze.jumps3"
n_bz_cj1:   .asciz "breeze.can_jump1"
n_bz_jp:    .asciz "breeze.jump1"
n_bz_j2:    .asciz "breeze.jumps2"
n_bz_cd40:  .asciz "breeze.cd40"
n_bz_cj0:   .asciz "breeze.can_jump_cd0"
n_bz_cd0:   .asciz "breeze.cd0"
n_bz_j0:    .asciz "breeze.jumps0"
n_bz_cj0b:  .asciz "breeze.can_jump_empty0"
n_bz_jp2:   .asciz "breeze.jump_empty0"
n_bz_rl:    .asciz "breeze.reload1"
n_bz_rl2:   .asciz "breeze.reload_again0"
n_bz_j3b:   .asciz "breeze.jumps3_again"
n_bz_sg1:   .asciz "breeze.ser.jumps2"
n_bz_sg2:   .asciz "breeze.ser.cd40"
n_bz_sb1:   .asciz "breeze.ser.jumps4_0"
n_bz_sb2:   .asciz "breeze.ser.cd41_0"

n_fx_ip0:   .asciz "fox.is_pouncing0"
n_fx_cp1:   .asciz "fox.can_pounce1"
n_fx_st:    .asciz "fox.start1"
n_fx_p20:   .asciz "fox.pounce20"
n_fx_cd40:  .asciz "fox.cd40"
n_fx_ip1:   .asciz "fox.is_pouncing1"
n_fx_cp0:   .asciz "fox.can_pounce0"
n_fx_st2:   .asciz "fox.start_again0"
n_fx_p1:    .asciz "fox.after19_pounce1"
n_fx_done:  .asciz "fox.20th_tick1"
n_fx_p0:    .asciz "fox.pounce0"
n_fx_cd20:  .asciz "fox.after20_cd20"
n_fx_sg1:   .asciz "fox.ser.pounce20"
n_fx_sg2:   .asciz "fox.ser.cd40"
n_fx_sb1:   .asciz "fox.ser.pounce21_0"
n_fx_sb2:   .asciz "fox.ser.pounce0_cd1_0"

.text
.global selftest16ai_main
.type selftest16ai_main, @function
selftest16ai_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# wandering_trader_despawn
    call    wandering_trader_despawn_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    i_cre, 1
    test    r13, r13
    jz      .Lai1
    X1      wandering_trader_despawn_get_timer, n_wt_t48000, 48000
    X1      wandering_trader_despawn_get_traded, n_wt_tr0, 0
    X1      wandering_trader_despawn_is_traded, n_wt_trd0, 0
    mov     r14d, 47999
.Lai_wt_l1:
    mov     rdi, r13
    call    wandering_trader_despawn_tick
    dec     r14d
    jnz     .Lai_wt_l1
    X1      wandering_trader_despawn_get_timer, n_wt_t1, 1
    X1      wandering_trader_despawn_tick, n_wt_done, 1
    X1      wandering_trader_despawn_get_timer, n_wt_t0, 0
    X1      wandering_trader_despawn_tick, n_wt_tk0, 0
    X1      wandering_trader_despawn_mark_traded, n_wt_mt, 1
    X1      wandering_trader_despawn_get_traded, n_wt_tr1, 1
    X1      wandering_trader_despawn_is_traded, n_wt_trd1, 1
    X1      wandering_trader_despawn_mark_traded, n_wt_mt2, 0
    X1      wandering_trader_despawn_tick, n_wt_tkn, 0
    X1N     wandering_trader_despawn_get_timer, i_gn, -1
    X1N     wandering_trader_despawn_get_traded, i_gn, -1
    X1N     wandering_trader_despawn_is_traded, i_gn0, 0
    X1N     wandering_trader_despawn_mark_traded, i_actn, 0
    X1N     wandering_trader_despawn_tick, i_actn, -1
    X1N     wandering_trader_despawn_reset, i_rsn, 0
    X1      wandering_trader_despawn_reset, n_wt_rst, 1
    X1      wandering_trader_despawn_get_timer, n_wt_t48000, 48000
    call    wandering_trader_despawn_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    wandering_trader_despawn_copy
    mov     edi, eax
    XRAW    i_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    wandering_trader_despawn_copy
    mov     edi, eax
    XRAW    i_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    wandering_trader_despawn_equals
    mov     edi, eax
    XRAW    i_eq, 1
    mov     rdi, rbx
    call    wandering_trader_despawn_mark_traded
    mov     rdi, rbx
    mov     rsi, r13
    call    wandering_trader_despawn_equals
    mov     edi, eax
    XRAW    i_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    wandering_trader_despawn_copy
    mov     edi, eax
    XRAW    i_cp2, 1
    XSERN   wandering_trader_despawn_serialize, i_sern, 0
    XSERC   wandering_trader_despawn_serialize, i_serc, 0
    XSER    wandering_trader_despawn_serialize, i_ser, 24
    XWORD   i_mg, 0, 0x31445457
    XWORD   n_wt_sg1, 4, 48000
    XWORD   n_wt_sg2, 8, 0
    XWORD   i_r12, 12, 0
    XWORD   i_r16, 16, 0
    XWORD   i_r20, 20, 0
    mov     dword ptr [r13 + 0], 48001
    XSER    wandering_trader_despawn_serialize, n_wt_sb1, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 1
    XSER    wandering_trader_despawn_serialize, n_wt_sb2, 0
    mov     dword ptr [r13 + 0], 48000
    mov     dword ptr [r13 + 4], 0
    XDEN    wandering_trader_despawn_deserialize, i_den
    XDMG    wandering_trader_despawn_deserialize, i_dem, 0x31445458
    XDVAL   wandering_trader_despawn_deserialize, 4, 48001, i_dv
    mov     dword ptr [rip + x16_buf + 4], 1
    XDVAL   wandering_trader_despawn_deserialize, 8, 1, i_dv
    XSER    wandering_trader_despawn_serialize, i_ser, 24
    XDOK    wandering_trader_despawn_deserialize, i_de
    mov     rdi, r12
    mov     rsi, r13
    call    wandering_trader_despawn_equals
    mov     edi, eax
    XRAW    i_deeq, 1
    mov     rdi, r13
    call    wandering_trader_despawn_clear
    X1      wandering_trader_despawn_get_timer, i_clr, 0
    X1      wandering_trader_despawn_get_traded, i_clr, 0
.Lai1:

# allay_item
    call    allay_item_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    i_cre, 1
    test    r13, r13
    jz      .Lai2
    X1      allay_item_get_holding, i_zero, 0
    X1      allay_item_get_throw_cooldown, i_zero, 0
    X1      allay_item_is_holding, i_gn0, 0
    X1      allay_item_pickup, n_al_pk, 1
    X1      allay_item_get_holding, n_al_h1, 1
    X1      allay_item_pickup, n_al_pk2, 0
    X1      allay_item_throw, n_al_th, 1
    X1      allay_item_get_holding, n_al_h0, 0
    X1      allay_item_get_throw_cooldown, n_al_cd20, 20
    X1      allay_item_throw, n_al_th2, 0
    mov     r14d, 19
.Lai_al_l1:
    mov     rdi, r13
    call    allay_item_tick
    dec     r14d
    jnz     .Lai_al_l1
    X1      allay_item_tick, n_al_done, 1
    X1      allay_item_get_throw_cooldown, n_al_cd0, 0
    X1N     allay_item_get_holding, i_gn, -1
    X1N     allay_item_get_throw_cooldown, i_gn, -1
    X1N     allay_item_is_holding, i_gn0, 0
    X1N     allay_item_pickup, i_actn, 0
    X1N     allay_item_throw, i_actn, 0
    X1N     allay_item_tick, i_actn, -1
    X1N     allay_item_reset, i_rsn, 0
    X1      allay_item_throw, n_al_th, 0
    X1      allay_item_pickup, n_al_pk, 1
    call    allay_item_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    allay_item_copy
    mov     edi, eax
    XRAW    i_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    allay_item_copy
    mov     edi, eax
    XRAW    i_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    allay_item_equals
    mov     edi, eax
    XRAW    i_eq, 1
    mov     rdi, rbx
    call    allay_item_throw
    mov     rdi, rbx
    mov     rsi, r13
    call    allay_item_equals
    mov     edi, eax
    XRAW    i_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    allay_item_copy
    mov     edi, eax
    XRAW    i_cp2, 1
    XSERN   allay_item_serialize, i_sern, 0
    XSERC   allay_item_serialize, i_serc, 0
    XSER    allay_item_serialize, i_ser, 24
    XWORD   i_mg, 0, 0x31594C41
    XWORD   n_al_sg1, 4, 1
    XWORD   n_al_sg2, 8, 0
    XWORD   i_r12, 12, 0
    XWORD   i_r16, 16, 0
    XWORD   i_r20, 20, 0
    mov     dword ptr [r13 + 0], 2
    XSER    allay_item_serialize, n_al_sb1, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    XSER    allay_item_serialize, n_al_sb2, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 0
    XDEN    allay_item_deserialize, i_den
    XDMG    allay_item_deserialize, i_dem, 0x31594C42
    XDVAL   allay_item_deserialize, 4, 2, i_dv
    XSER    allay_item_serialize, i_ser, 24
    XDOK    allay_item_deserialize, i_de
    mov     rdi, r12
    mov     rsi, r13
    call    allay_item_equals
    mov     edi, eax
    XRAW    i_deeq, 1
    mov     rdi, r13
    call    allay_item_clear
    X1      allay_item_get_holding, i_clr, 0
    X1      allay_item_get_throw_cooldown, i_clr, 0
.Lai2:

# breeze_cycle
    call    breeze_cycle_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    i_cre, 1
    test    r13, r13
    jz      .Lai3
    X1      breeze_cycle_get_jumps_left, n_bz_j3, 3
    X1      breeze_cycle_get_cooldown, i_zero, 0
    X1      breeze_cycle_can_jump, n_bz_cj1, 1
    X1      breeze_cycle_jump, n_bz_jp, 1
    X1      breeze_cycle_get_jumps_left, n_bz_j2, 2
    X1      breeze_cycle_get_cooldown, n_bz_cd40, 40
    X1      breeze_cycle_can_jump, n_bz_cj0, 0
    X1      breeze_cycle_jump, n_bz_cj0, 0
    X1N     breeze_cycle_get_jumps_left, i_gn, -1
    X1N     breeze_cycle_get_cooldown, i_gn, -1
    X1N     breeze_cycle_can_jump, i_gn0, 0
    X1N     breeze_cycle_jump, i_actn, 0
    X1N     breeze_cycle_reload, i_actn, 0
    X1N     breeze_cycle_tick, i_actn, -1
    X1N     breeze_cycle_reset, i_rsn, 0
    X1      breeze_cycle_reset, n_bz_rl, 1
    X1      breeze_cycle_get_jumps_left, n_bz_j3b, 3
    X1      breeze_cycle_get_cooldown, i_zero, 0
    X1      breeze_cycle_jump, n_bz_jp, 1
    mov     r14d, 39
.Lai_bz_l1:
    mov     rdi, r13
    call    breeze_cycle_tick
    dec     r14d
    jnz     .Lai_bz_l1
    X1      breeze_cycle_tick, n_bz_cd0, 1
    X1      breeze_cycle_get_cooldown, i_zero, 0
    X1      breeze_cycle_jump, n_bz_jp, 1
    X1      breeze_cycle_get_jumps_left, n_bz_j2, 1
    mov     r14d, 40
.Lai_bz_l2:
    mov     rdi, r13
    call    breeze_cycle_tick
    dec     r14d
    jnz     .Lai_bz_l2
    X1      breeze_cycle_jump, n_bz_jp, 1
    X1      breeze_cycle_get_jumps_left, n_bz_j0, 0
    X1      breeze_cycle_can_jump, n_bz_cj0b, 0
    X1      breeze_cycle_jump, n_bz_jp2, 0
    mov     r14d, 40
.Lai_bz_l3:
    mov     rdi, r13
    call    breeze_cycle_tick
    dec     r14d
    jnz     .Lai_bz_l3
    X1      breeze_cycle_can_jump, n_bz_cj0b, 0
    X1      breeze_cycle_jump, n_bz_jp2, 0
    X1      breeze_cycle_reload, n_bz_rl, 1
    X1      breeze_cycle_reload, n_bz_rl2, 0
    X1      breeze_cycle_get_jumps_left, n_bz_j3b, 3
    X1      breeze_cycle_jump, n_bz_jp, 1
    call    breeze_cycle_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    breeze_cycle_copy
    mov     edi, eax
    XRAW    i_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    breeze_cycle_copy
    mov     edi, eax
    XRAW    i_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    breeze_cycle_equals
    mov     edi, eax
    XRAW    i_eq, 1
    mov     rdi, rbx
    call    breeze_cycle_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    breeze_cycle_equals
    mov     edi, eax
    XRAW    i_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    breeze_cycle_copy
    mov     edi, eax
    XRAW    i_cp2, 1
    XSERN   breeze_cycle_serialize, i_sern, 0
    XSERC   breeze_cycle_serialize, i_serc, 0
    XSER    breeze_cycle_serialize, i_ser, 24
    XWORD   i_mg, 0, 0x31435A42
    XWORD   n_bz_sg1, 4, 2
    XWORD   n_bz_sg2, 8, 40
    XWORD   i_r12, 12, 0
    XWORD   i_r16, 16, 0
    XWORD   i_r20, 20, 0
    mov     dword ptr [r13 + 0], 4
    XSER    breeze_cycle_serialize, n_bz_sb1, 0
    mov     dword ptr [r13 + 0], 2
    mov     dword ptr [r13 + 4], 41
    XSER    breeze_cycle_serialize, n_bz_sb2, 0
    mov     dword ptr [r13 + 4], 40
    XDEN    breeze_cycle_deserialize, i_den
    XDMG    breeze_cycle_deserialize, i_dem, 0x31435A43
    XDVAL   breeze_cycle_deserialize, 4, 4, i_dv
    XSER    breeze_cycle_serialize, i_ser, 24
    XDOK    breeze_cycle_deserialize, i_de
    mov     rdi, r12
    mov     rsi, r13
    call    breeze_cycle_equals
    mov     edi, eax
    XRAW    i_deeq, 1
    mov     rdi, r13
    call    breeze_cycle_clear
    X1      breeze_cycle_get_jumps_left, i_clr, 0
    X1      breeze_cycle_get_cooldown, i_clr, 0
.Lai3:

# fox_pounce
    call    fox_pounce_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    i_cre, 1
    test    r13, r13
    jz      .Lai4
    X1      fox_pounce_get_pounce_ticks, i_zero, 0
    X1      fox_pounce_get_cooldown, i_zero, 0
    X1      fox_pounce_is_pouncing, n_fx_ip0, 0
    X1      fox_pounce_can_pounce, n_fx_cp1, 1
    X1      fox_pounce_start, n_fx_st, 1
    X1      fox_pounce_get_pounce_ticks, n_fx_p20, 20
    X1      fox_pounce_get_cooldown, n_fx_cd40, 40
    X1      fox_pounce_is_pouncing, n_fx_ip1, 1
    X1      fox_pounce_can_pounce, n_fx_cp0, 0
    X1      fox_pounce_start, n_fx_st2, 0
    mov     r14d, 19
.Lai_fx_l1:
    mov     rdi, r13
    call    fox_pounce_tick
    dec     r14d
    jnz     .Lai_fx_l1
    X1      fox_pounce_get_pounce_ticks, n_fx_p1, 1
    X1      fox_pounce_get_cooldown, n_fx_cd20, 21
    X1      fox_pounce_tick, n_fx_done, 1
    X1      fox_pounce_get_pounce_ticks, n_fx_p0, 0
    X1      fox_pounce_get_cooldown, n_fx_cd20, 20
    X1      fox_pounce_can_pounce, n_fx_cp0, 0
    X1N     fox_pounce_get_pounce_ticks, i_gn, -1
    X1N     fox_pounce_get_cooldown, i_gn, -1
    X1N     fox_pounce_is_pouncing, i_gn0, 0
    X1N     fox_pounce_can_pounce, i_gn0, 0
    X1N     fox_pounce_start, i_actn, 0
    X1N     fox_pounce_tick, i_actn, -1
    X1N     fox_pounce_reset, i_rsn, 0
    mov     r14d, 20
.Lai_fx_l2:
    mov     rdi, r13
    call    fox_pounce_tick
    dec     r14d
    jnz     .Lai_fx_l2
    X1      fox_pounce_can_pounce, n_fx_cp1, 1
    X1      fox_pounce_start, n_fx_st, 1
    call    fox_pounce_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    fox_pounce_copy
    mov     edi, eax
    XRAW    i_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    fox_pounce_copy
    mov     edi, eax
    XRAW    i_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    fox_pounce_equals
    mov     edi, eax
    XRAW    i_eq, 1
    mov     rdi, rbx
    call    fox_pounce_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    fox_pounce_equals
    mov     edi, eax
    XRAW    i_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    fox_pounce_copy
    mov     edi, eax
    XRAW    i_cp2, 1
    XSERN   fox_pounce_serialize, i_sern, 0
    XSERC   fox_pounce_serialize, i_serc, 0
    XSER    fox_pounce_serialize, i_ser, 24
    XWORD   i_mg, 0, 0x31505846
    XWORD   n_fx_sg1, 4, 20
    XWORD   n_fx_sg2, 8, 40
    XWORD   i_r12, 12, 0
    XWORD   i_r16, 16, 0
    XWORD   i_r20, 20, 0
    mov     dword ptr [r13 + 0], 21
    XSER    fox_pounce_serialize, n_fx_sb1, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    XSER    fox_pounce_serialize, n_fx_sb2, 0
    mov     dword ptr [r13 + 0], 20
    mov     dword ptr [r13 + 4], 40
    XDEN    fox_pounce_deserialize, i_den
    XDMG    fox_pounce_deserialize, i_dem, 0x31505847
    XDVAL   fox_pounce_deserialize, 4, 21, i_dv
    XSER    fox_pounce_serialize, i_ser, 24
    XDOK    fox_pounce_deserialize, i_de
    mov     rdi, r12
    mov     rsi, r13
    call    fox_pounce_equals
    mov     edi, eax
    XRAW    i_deeq, 1
    mov     rdi, r13
    call    fox_pounce_clear
    X1      fox_pounce_get_pounce_ticks, i_clr, 0
    X1      fox_pounce_get_cooldown, i_clr, 0
.Lai4:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
