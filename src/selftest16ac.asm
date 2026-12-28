.intel_syntax noprefix

# Slice 16 batch AC selftests: loom_pattern, hoglin_retreat, evoker_spell, vex_lifetime

.macro C1 fn, lbl, val
    mov     rdi, r13
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro C2 fn, arg, lbl, val
    mov     rdi, r13
    mov     esi, \arg
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro C1N fn, lbl, val
    xor     edi, edi
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro C2N fn, arg, lbl, val
    xor     edi, edi
    mov     esi, \arg
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro CRAW lbl, val
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro CSER fn, lbl, val
    mov     rdi, r13
    lea     rsi, [rip + s16ac_buf]
    mov     edx, 24
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro CSERN fn, lbl, val
    xor     edi, edi
    lea     rsi, [rip + s16ac_buf]
    mov     edx, 24
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro CSERC fn, lbl, val
    mov     rdi, r13
    lea     rsi, [rip + s16ac_buf]
    mov     edx, 23
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro CWORD lbl, off, val
    mov     eax, dword ptr [rip + s16ac_buf + \off]
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.section .bss
.align 16
s16ac_buf:  .skip 64

.section .rodata
n_ac_cre:    .asciz "ac.create.nonnull"
n_ac_zero:   .asciz "ac.create.zero"
n_ac_clr:    .asciz "ac.clear.zero"
n_ac_gn:     .asciz "ac.null.get_m1"
n_ac_gn0:    .asciz "ac.null.bool0"
n_ac_actn:   .asciz "ac.null.act0"
n_ac_rsn:    .asciz "ac.null.reset0"
n_ac_cpn:    .asciz "ac.copy.null0"
n_ac_cp:     .asciz "ac.copy.1"
n_ac_eq:     .asciz "ac.copy.equals1"
n_ac_eq0:    .asciz "ac.mutated.equals0"
n_ac_cp2:    .asciz "ac.copy.restore1"
n_ac_sern:   .asciz "ac.ser.null0"
n_ac_serc:   .asciz "ac.ser.cap23_0"
n_ac_ser:    .asciz "ac.ser.len24"
n_ac_mg:     .asciz "ac.ser.magic"
n_ac_res12:  .asciz "ac.ser.res12_0"
n_ac_res16:  .asciz "ac.ser.res16_0"
n_ac_res20:  .asciz "ac.ser.res20_0"
n_ac_den:    .asciz "ac.deser.len23_0"
n_ac_dem:    .asciz "ac.deser.magic0"
n_ac_dv:     .asciz "ac.deser.badval0"
n_ac_de:     .asciz "ac.deser.ok"
n_ac_deeq:   .asciz "ac.deser.equals1"

n_lm_s0:     .asciz "loom.select0_0"
n_lm_s1:     .asciz "loom.select1_1"
n_lm_g1:     .asciz "loom.get1"
n_lm_s1b:    .asciz "loom.select1_again0"
n_lm_s5:     .asciz "loom.select5_1"
n_lm_nx:     .asciz "loom.next_1"
n_lm_nx0:    .asciz "loom.next.wrap0"
n_lm_s6:     .asciz "loom.select6_0"
n_lm_s4:     .asciz "loom.select4_1"
n_lm_sg:     .asciz "loom.ser.selected4"
n_lm_sb:     .asciz "loom.ser.selected6_0"
n_lm_rst:    .asciz "loom.reset.1"

n_hg_ca:     .asciz "hoglin.can_attack1"
n_hg_st:     .asciz "hoglin.start_1"
n_hg_t200:   .asciz "hoglin.timer200"
n_hg_st2:    .asciz "hoglin.start_again0"
n_hg_ca2:    .asciz "hoglin.can_attack2_0"
n_hg_done:   .asciz "hoglin.tick.last1"
n_hg_t0:     .asciz "hoglin.timer0"
n_hg_tk0:    .asciz "hoglin.tick.idle0"
n_hg_sg:     .asciz "hoglin.ser.timer200"
n_hg_sb:     .asciz "hoglin.ser.timer201_0"

n_ev_c0:     .asciz "evoker.cast0_0"
n_ev_c4:     .asciz "evoker.cast4_0"
n_ev_c1:     .asciz "evoker.cast1_1"
n_ev_sp1:    .asciz "evoker.spell1"
n_ev_tk60:   .asciz "evoker.ticks60"
n_ev_c2:     .asciz "evoker.cast_busy0"
n_ev_tk1:    .asciz "evoker.last_tick1"
n_ev_sp0:    .asciz "evoker.spell0"
n_ev_tk0v:   .asciz "evoker.ticks0"
n_ev_tk0:    .asciz "evoker.idle_tick0"
n_ev_c2b:    .asciz "evoker.cast2_1"
n_ev_end:    .asciz "evoker.cast2.finish1"
n_ev_sg1:    .asciz "evoker.ser.spell3"
n_ev_sg2:    .asciz "evoker.ser.ticks60"
n_ev_sb1:    .asciz "evoker.ser.spell4_0"
n_ev_sb2:    .asciz "evoker.ser.ticks61_0"
n_ev_sb3:    .asciz "evoker.ser.spell0_ticks1_0"
n_ev_sb4:    .asciz "evoker.ser.spell1_ticks0_0"

n_vx_lim0:   .asciz "vex.limited0"
n_vx_en:     .asciz "vex.enable_1"
n_vx_lim1:   .asciz "vex.limited1"
n_vx_life600: .asciz "vex.life600"
n_vx_exp0:   .asciz "vex.expired0"
n_vx_done:   .asciz "vex.tick.last1"
n_vx_life0:  .asciz "vex.life0"
n_vx_exp1:   .asciz "vex.expired1"
n_vx_tk0:    .asciz "vex.tick.expired0"
n_vx_en2:    .asciz "vex.re_enable1"
n_vx_life600b: .asciz "vex.life600_again"
n_vx_sg1:    .asciz "vex.ser.limited1"
n_vx_sg2:    .asciz "vex.ser.life600"
n_vx_sb1:    .asciz "vex.ser.limited2_0"
n_vx_sb2:    .asciz "vex.ser.life601_0"
n_vx_sb3:    .asciz "vex.ser.limited0_life1_0"

.text
.global selftest16ac_main
.type selftest16ac_main, @function
selftest16ac_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ------------------------------ loom_pattern ------------------------------
    call    loom_pattern_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    CRAW    n_ac_cre, 1
    test    r13, r13
    jz      .Lac_lm_skip
    C1      loom_pattern_get_selected, n_ac_zero, 0
    C2      loom_pattern_select, 0, n_lm_s0, 0
    C2      loom_pattern_select, 1, n_lm_s1, 1
    C1      loom_pattern_get_selected, n_lm_g1, 1
    C2      loom_pattern_select, 1, n_lm_s1b, 0
    C2      loom_pattern_select, 5, n_lm_s5, 1
    C1      loom_pattern_next, n_lm_nx, 1
    C1      loom_pattern_get_selected, n_lm_nx0, 0
    C2      loom_pattern_select, 6, n_lm_s6, 0
    C2      loom_pattern_select, 4, n_lm_s4, 1
    C1N     loom_pattern_get_selected, n_ac_gn, -1
    C2N     loom_pattern_select, 1, n_ac_actn, -1
    C1N     loom_pattern_next, n_ac_actn, -1
    C1N     loom_pattern_reset, n_ac_rsn, 0
    C1      loom_pattern_reset, n_lm_rst, 1
    C1      loom_pattern_get_selected, n_ac_zero, 0
    call    loom_pattern_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    loom_pattern_copy
    mov     edi, eax
    CRAW    n_ac_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    loom_pattern_copy
    mov     edi, eax
    CRAW    n_ac_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    loom_pattern_equals
    mov     edi, eax
    CRAW    n_ac_eq, 1
    mov     rdi, rbx
    mov     esi, 2
    call    loom_pattern_select
    mov     rdi, rbx
    mov     rsi, r13
    call    loom_pattern_equals
    mov     edi, eax
    CRAW    n_ac_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    loom_pattern_copy
    mov     edi, eax
    CRAW    n_ac_cp2, 1
    C2      loom_pattern_select, 4, n_lm_s4, 1
    CSERN   loom_pattern_serialize, n_ac_sern, 0
    CSERC   loom_pattern_serialize, n_ac_serc, 0
    CSER    loom_pattern_serialize, n_ac_ser, 24
    CWORD   n_ac_mg, 0, 0x314D4F4C
    CWORD   n_lm_sg, 4, 4
    CWORD   n_ac_res12, 12, 0
    CWORD   n_ac_res16, 16, 0
    CWORD   n_ac_res20, 20, 0
    C2      loom_pattern_select, 4, n_lm_s4, 0
    mov     dword ptr [r13 + 0], 6
    CSER    loom_pattern_serialize, n_lm_sb, 0
    mov     dword ptr [r13 + 0], 4
    lea     rdi, [rip + s16ac_buf]
    mov     esi, 23
    call    loom_pattern_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    CRAW    n_ac_den, 1
    mov     dword ptr [rip + s16ac_buf], 0x314D4F4D
    lea     rdi, [rip + s16ac_buf]
    mov     esi, 24
    call    loom_pattern_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    CRAW    n_ac_dem, 1
    mov     dword ptr [rip + s16ac_buf + 4], 6
    lea     rdi, [rip + s16ac_buf]
    mov     esi, 24
    call    loom_pattern_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    CRAW    n_ac_dv, 1
    CSER    loom_pattern_serialize, n_ac_ser, 24
    lea     rdi, [rip + s16ac_buf]
    mov     esi, 24
    call    loom_pattern_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    CRAW    n_ac_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    loom_pattern_equals
    mov     edi, eax
    CRAW    n_ac_deeq, 1
    mov     rdi, r13
    call    loom_pattern_clear
    C1      loom_pattern_get_selected, n_ac_clr, 0
.Lac_lm_skip:

# ------------------------------ hoglin_retreat ------------------------------
    call    hoglin_retreat_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    CRAW    n_ac_cre, 1
    test    r13, r13
    jz      .Lac_hg_skip
    C1      hoglin_retreat_get_timer, n_ac_zero, 0
    C1      hoglin_retreat_can_attack, n_hg_ca, 1
    C1      hoglin_retreat_start, n_hg_st, 1
    C1      hoglin_retreat_get_timer, n_hg_t200, 200
    C1      hoglin_retreat_start, n_hg_st2, 0
    C1      hoglin_retreat_can_attack, n_hg_ca2, 0
    mov     r14d, 199
.Lac_hg_l1:
    mov     rdi, r13
    call    hoglin_retreat_tick
    dec     r14d
    jnz     .Lac_hg_l1
    C1      hoglin_retreat_tick, n_hg_done, 1
    C1      hoglin_retreat_get_timer, n_hg_t0, 0
    C1      hoglin_retreat_tick, n_hg_tk0, 0
    C1N     hoglin_retreat_get_timer, n_ac_gn, -1
    C1N     hoglin_retreat_can_attack, n_ac_gn0, 0
    C1N     hoglin_retreat_start, n_ac_actn, 0
    C1N     hoglin_retreat_tick, n_ac_actn, -1
    C1N     hoglin_retreat_reset, n_ac_rsn, 0
    C1      hoglin_retreat_reset, n_hg_st, 1
    call    hoglin_retreat_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    hoglin_retreat_copy
    mov     edi, eax
    CRAW    n_ac_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    hoglin_retreat_copy
    mov     edi, eax
    CRAW    n_ac_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    hoglin_retreat_equals
    mov     edi, eax
    CRAW    n_ac_eq, 1
    mov     rdi, rbx
    call    hoglin_retreat_start
    mov     rdi, rbx
    mov     rsi, r13
    call    hoglin_retreat_equals
    mov     edi, eax
    CRAW    n_ac_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    hoglin_retreat_copy
    mov     edi, eax
    CRAW    n_ac_cp2, 1
    mov     rdi, r13
    call    hoglin_retreat_start
    CSERN   hoglin_retreat_serialize, n_ac_sern, 0
    CSERC   hoglin_retreat_serialize, n_ac_serc, 0
    CSER    hoglin_retreat_serialize, n_ac_ser, 24
    CWORD   n_ac_mg, 0, 0x314C4748
    CWORD   n_hg_sg, 4, 200
    CWORD   n_ac_res12, 12, 0
    CWORD   n_ac_res16, 16, 0
    CWORD   n_ac_res20, 20, 0
    mov     dword ptr [r13 + 0], 201
    CSER    hoglin_retreat_serialize, n_hg_sb, 0
    mov     dword ptr [r13 + 0], 200
    lea     rdi, [rip + s16ac_buf]
    mov     esi, 23
    call    hoglin_retreat_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    CRAW    n_ac_den, 1
    mov     dword ptr [rip + s16ac_buf], 0x314C4749
    lea     rdi, [rip + s16ac_buf]
    mov     esi, 24
    call    hoglin_retreat_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    CRAW    n_ac_dem, 1
    mov     dword ptr [rip + s16ac_buf + 4], 201
    lea     rdi, [rip + s16ac_buf]
    mov     esi, 24
    call    hoglin_retreat_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    CRAW    n_ac_dv, 1
    CSER    hoglin_retreat_serialize, n_ac_ser, 24
    lea     rdi, [rip + s16ac_buf]
    mov     esi, 24
    call    hoglin_retreat_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    CRAW    n_ac_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    hoglin_retreat_equals
    mov     edi, eax
    CRAW    n_ac_deeq, 1
    mov     rdi, r13
    call    hoglin_retreat_clear
    C1      hoglin_retreat_get_timer, n_ac_clr, 0
.Lac_hg_skip:

# ------------------------------ evoker_spell ------------------------------
    call    evoker_spell_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    CRAW    n_ac_cre, 1
    test    r13, r13
    jz      .Lac_ev_skip
    C1      evoker_spell_get_spell, n_ac_zero, 0
    C1      evoker_spell_get_ticks, n_ac_zero, 0
    C2      evoker_spell_cast, 0, n_ev_c0, 0
    C2      evoker_spell_cast, 4, n_ev_c4, 0
    C2      evoker_spell_cast, 1, n_ev_c1, 1
    C1      evoker_spell_get_spell, n_ev_sp1, 1
    C1      evoker_spell_get_ticks, n_ev_tk60, 60
    C2      evoker_spell_cast, 2, n_ev_c2, 0
    mov     r14d, 59
.Lac_ev_l1:
    mov     rdi, r13
    call    evoker_spell_tick
    dec     r14d
    jnz     .Lac_ev_l1
    C1      evoker_spell_tick, n_ev_tk1, 1
    C1      evoker_spell_get_spell, n_ev_sp0, 0
    C1      evoker_spell_get_ticks, n_ev_tk0v, 0
    C1      evoker_spell_tick, n_ev_tk0, 0
    C2      evoker_spell_cast, 2, n_ev_c2b, 1
    mov     r14d, 60
.Lac_ev_l2:
    mov     rdi, r13
    call    evoker_spell_tick
    dec     r14d
    jnz     .Lac_ev_l2
    C1      evoker_spell_get_spell, n_ev_end, 0
    C1N     evoker_spell_get_spell, n_ac_gn, -1
    C1N     evoker_spell_get_ticks, n_ac_gn, -1
    C2N     evoker_spell_cast, 1, n_ac_actn, -1
    C1N     evoker_spell_tick, n_ac_actn, -1
    C1N     evoker_spell_reset, n_ac_rsn, 0
    C1      evoker_spell_reset, n_ev_c1, 1
    C2      evoker_spell_cast, 3, n_ev_sg1, 1
    call    evoker_spell_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    evoker_spell_copy
    mov     edi, eax
    CRAW    n_ac_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    evoker_spell_copy
    mov     edi, eax
    CRAW    n_ac_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    evoker_spell_equals
    mov     edi, eax
    CRAW    n_ac_eq, 1
    mov     rdi, rbx
    call    evoker_spell_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    evoker_spell_equals
    mov     edi, eax
    CRAW    n_ac_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    evoker_spell_copy
    mov     edi, eax
    CRAW    n_ac_cp2, 1
    CSERN   evoker_spell_serialize, n_ac_sern, 0
    CSERC   evoker_spell_serialize, n_ac_serc, 0
    CSER    evoker_spell_serialize, n_ac_ser, 24
    CWORD   n_ac_mg, 0, 0x314B5645
    CWORD   n_ev_sg1, 4, 3
    CWORD   n_ev_sg2, 8, 60
    CWORD   n_ac_res12, 12, 0
    CWORD   n_ac_res16, 16, 0
    CWORD   n_ac_res20, 20, 0
    mov     dword ptr [r13 + 0], 4
    CSER    evoker_spell_serialize, n_ev_sb1, 0
    mov     dword ptr [r13 + 0], 3
    mov     dword ptr [r13 + 4], 61
    CSER    evoker_spell_serialize, n_ev_sb2, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    CSER    evoker_spell_serialize, n_ev_sb3, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 0
    CSER    evoker_spell_serialize, n_ev_sb4, 0
    mov     dword ptr [r13 + 0], 3
    mov     dword ptr [r13 + 4], 60
    lea     rdi, [rip + s16ac_buf]
    mov     esi, 23
    call    evoker_spell_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    CRAW    n_ac_den, 1
    mov     dword ptr [rip + s16ac_buf], 0x314B5646
    lea     rdi, [rip + s16ac_buf]
    mov     esi, 24
    call    evoker_spell_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    CRAW    n_ac_dem, 1
    mov     dword ptr [rip + s16ac_buf + 4], 0
    mov     dword ptr [rip + s16ac_buf + 8], 1
    lea     rdi, [rip + s16ac_buf]
    mov     esi, 24
    call    evoker_spell_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    CRAW    n_ac_dv, 1
    CSER    evoker_spell_serialize, n_ac_ser, 24
    lea     rdi, [rip + s16ac_buf]
    mov     esi, 24
    call    evoker_spell_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    CRAW    n_ac_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    evoker_spell_equals
    mov     edi, eax
    CRAW    n_ac_deeq, 1
    mov     rdi, r13
    call    evoker_spell_clear
    C1      evoker_spell_get_spell, n_ac_clr, 0
    C1      evoker_spell_get_ticks, n_ac_clr, 0
.Lac_ev_skip:

# ------------------------------ vex_lifetime ------------------------------
    call    vex_lifetime_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    CRAW    n_ac_cre, 1
    test    r13, r13
    jz      .Lac_vx_skip
    C1      vex_lifetime_get_limited, n_vx_lim0, 0
    C1      vex_lifetime_get_life, n_ac_zero, 0
    C1      vex_lifetime_is_expired, n_vx_exp0, 0
    C1      vex_lifetime_tick, n_vx_exp0, 0
    C1      vex_lifetime_enable, n_vx_en, 1
    C1      vex_lifetime_get_limited, n_vx_lim1, 1
    C1      vex_lifetime_get_life, n_vx_life600, 600
    mov     r14d, 599
.Lac_vx_l1:
    mov     rdi, r13
    call    vex_lifetime_tick
    dec     r14d
    jnz     .Lac_vx_l1
    C1      vex_lifetime_tick, n_vx_done, 1
    C1      vex_lifetime_get_life, n_vx_life0, 0
    C1      vex_lifetime_is_expired, n_vx_exp1, 1
    C1      vex_lifetime_tick, n_vx_tk0, 0
    C1      vex_lifetime_enable, n_vx_en2, 1
    C1      vex_lifetime_get_life, n_vx_life600b, 600
    C1N     vex_lifetime_get_limited, n_ac_gn, -1
    C1N     vex_lifetime_get_life, n_ac_gn, -1
    C1N     vex_lifetime_is_expired, n_ac_gn0, 0
    C1N     vex_lifetime_enable, n_ac_actn, 0
    C1N     vex_lifetime_tick, n_ac_actn, -1
    C1N     vex_lifetime_reset, n_ac_rsn, 0
    C1      vex_lifetime_reset, n_vx_en, 1
    call    vex_lifetime_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    vex_lifetime_copy
    mov     edi, eax
    CRAW    n_ac_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    vex_lifetime_copy
    mov     edi, eax
    CRAW    n_ac_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    vex_lifetime_equals
    mov     edi, eax
    CRAW    n_ac_eq, 1
    mov     rdi, rbx
    call    vex_lifetime_enable
    mov     rdi, rbx
    mov     rsi, r13
    call    vex_lifetime_equals
    mov     edi, eax
    CRAW    n_ac_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    vex_lifetime_copy
    mov     edi, eax
    CRAW    n_ac_cp2, 1
    C1      vex_lifetime_enable, n_vx_en, 1
    CSERN   vex_lifetime_serialize, n_ac_sern, 0
    CSERC   vex_lifetime_serialize, n_ac_serc, 0
    CSER    vex_lifetime_serialize, n_ac_ser, 24
    CWORD   n_ac_mg, 0, 0x31584556
    CWORD   n_vx_sg1, 4, 1
    CWORD   n_vx_sg2, 8, 600
    CWORD   n_ac_res12, 12, 0
    CWORD   n_ac_res16, 16, 0
    CWORD   n_ac_res20, 20, 0
    mov     dword ptr [r13 + 0], 2
    CSER    vex_lifetime_serialize, n_vx_sb1, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 601
    CSER    vex_lifetime_serialize, n_vx_sb2, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    CSER    vex_lifetime_serialize, n_vx_sb3, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 600
    lea     rdi, [rip + s16ac_buf]
    mov     esi, 23
    call    vex_lifetime_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    CRAW    n_ac_den, 1
    mov     dword ptr [rip + s16ac_buf], 0x31584557
    lea     rdi, [rip + s16ac_buf]
    mov     esi, 24
    call    vex_lifetime_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    CRAW    n_ac_dem, 1
    mov     dword ptr [rip + s16ac_buf + 4], 0
    mov     dword ptr [rip + s16ac_buf + 8], 1
    lea     rdi, [rip + s16ac_buf]
    mov     esi, 24
    call    vex_lifetime_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    CRAW    n_ac_dv, 1
    CSER    vex_lifetime_serialize, n_ac_ser, 24
    lea     rdi, [rip + s16ac_buf]
    mov     esi, 24
    call    vex_lifetime_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    CRAW    n_ac_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    vex_lifetime_equals
    mov     edi, eax
    CRAW    n_ac_deeq, 1
    mov     rdi, r13
    call    vex_lifetime_clear
    C1      vex_lifetime_get_limited, n_ac_clr, 0
    C1      vex_lifetime_get_life, n_ac_clr, 0
.Lac_vx_skip:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
