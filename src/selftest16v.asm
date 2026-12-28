.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 16 batch V selftests:
#   ender_pearl, enderman_anger, phantom_swoop, axolotl_play_dead
# ---------------------------------------------------------------------------

.macro V1 fn, lbl, val
    mov     rdi, r13
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16v_chk
.endm

.macro V2 fn, arg, lbl, val
    mov     rdi, r13
    mov     esi, \arg
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16v_chk
.endm

.macro V1N fn, lbl, val
    xor     edi, edi
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16v_chk
.endm

.macro V2N fn, arg, lbl, val
    xor     edi, edi
    mov     esi, \arg
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16v_chk
.endm

.macro VRAW lbl, val
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16v_chk
.endm

.macro VSER fn, lbl, val
    mov     rdi, r13
    lea     rsi, [rip + s16v_buf]
    mov     edx, 24
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16v_chk
.endm

.macro VSERN fn, lbl, val
    xor     edi, edi
    lea     rsi, [rip + s16v_buf]
    mov     edx, 24
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16v_chk
.endm

.macro VSERC fn, lbl, val
    mov     rdi, r13
    lea     rsi, [rip + s16v_buf]
    mov     edx, 23
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16v_chk
.endm

.macro VWORD lbl, off, val
    mov     eax, dword ptr [rip + s16v_buf + \off]
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16v_chk
.endm

.macro VCOPYEQ fncopy, fnequals, fntick, clbl, cplbl, eqlbl, eq0lbl, rclbl
    call    \fncopy
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    \fncopy
    mov     edi, eax
    VRAW    \cplbl, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    \fncopy
    mov     edi, eax
    VRAW    \cplbl, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    \fnequals
    mov     edi, eax
    VRAW    \eqlbl, 1
    mov     rdi, rbx
    call    \fntick
    mov     rdi, rbx
    mov     rsi, r13
    call    \fnequals
    mov     edi, eax
    VRAW    \eq0lbl, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    \fncopy
    mov     edi, eax
    VRAW    \rclbl, 1
.endm

# 注意：上面 VCOPYEQ 误把 fncopy 当 create（参数个数不同），本文件改用内联展开，不使用该宏。

.section .bss
.align 16
s16v_buf:  .skip 64

.section .rodata
# ender_pearl
n_ep_cre:   .asciz "pearl.create.nonnull"
n_ep_z:     .asciz "pearl.create.zero"
n_ep_ct1:   .asciz "pearl.create.can1"
n_ep_th11:  .asciz "pearl.throw.11_0"
n_ep_th5:   .asciz "pearl.throw.5_1"
n_ep_cd40:  .asciz "pearl.throw.cooldown40"
n_ep_dmg5:  .asciz "pearl.throw.damage5"
n_ep_ct0:   .asciz "pearl.throw.can0"
n_ep_th3:   .asciz "pearl.throw.busy0"
n_ep_dmg5b: .asciz "pearl.throw.busy_keeps5"
n_ep_cd1:   .asciz "pearl.tick39.cooldown1"
n_ep_tk0:   .asciz "pearl.tick40.pre0"
n_ep_tke:   .asciz "pearl.tick40.expire1"
n_ep_cd0:   .asciz "pearl.tick40.cooldown0"
n_ep_ct1b:  .asciz "pearl.tick40.can1"
n_ep_tkz:   .asciz "pearl.tick.idle0"
n_ep_rs:    .asciz "pearl.reset.1"
n_ep_rsc:   .asciz "pearl.reset.cooldown0"
n_ep_rsd:   .asciz "pearl.reset.damage0"
n_ep_gn:    .asciz "pearl.null.get_m1"
n_ep_ctn:   .asciz "pearl.null.can0"
n_ep_thn:   .asciz "pearl.null.throw0"
n_ep_tkn:   .asciz "pearl.null.tick_m1"
n_ep_rsn:   .asciz "pearl.null.reset0"
n_ep_cpn:   .asciz "pearl.copy.null0"
n_ep_cp:    .asciz "pearl.copy.1"
n_ep_eq:    .asciz "pearl.copy.equals1"
n_ep_eq0:   .asciz "pearl.mutated.equals0"
n_ep_cp2:   .asciz "pearl.copy.restore1"
n_ep_sern:  .asciz "pearl.ser.null0"
n_ep_serc:  .asciz "pearl.ser.cap23_0"
n_ep_ser:   .asciz "pearl.ser.len24"
n_ep_mg:    .asciz "pearl.ser.magic"
n_ep_scd:   .asciz "pearl.ser.cd40"
n_ep_sd:    .asciz "pearl.ser.dmg4"
n_ep_sr1:   .asciz "pearl.ser.res12_0"
n_ep_sr2:   .asciz "pearl.ser.res16_0"
n_ep_sr3:   .asciz "pearl.ser.res20_0"
n_ep_sb1:   .asciz "pearl.ser.cd41_0"
n_ep_sb2:   .asciz "pearl.ser.dmg11_0"
n_ep_den:   .asciz "pearl.deser.len23_0"
n_ep_dem:   .asciz "pearl.deser.magic0"
n_ep_de:    .asciz "pearl.deser.ok"
n_ep_deeq:  .asciz "pearl.deser.equals1"
n_ep_clr:   .asciz "pearl.clear.zero"

# enderman_anger
n_ea_cre:   .asciz "enderman.create.nonnull"
n_ea_z:     .asciz "enderman.create.zero"
n_ea_tkz:   .asciz "enderman.tick.idle0"
n_ea_ss2:   .asciz "enderman.set_stared.2_0"
n_ea_ss1:   .asciz "enderman.set_stared.1_1"
n_ea_sss:   .asciz "enderman.set_stared.same0"
n_ea_tk1:   .asciz "enderman.tick.stared_returns1"
n_ea_a1:    .asciz "enderman.tick.anger1"
n_ea_pv0:   .asciz "enderman.provoke.0_0"
n_ea_pv101: .asciz "enderman.provoke.101_0"
n_ea_pv50:  .asciz "enderman.provoke.50_1"
n_ea_a51:   .asciz "enderman.provoke.anger51"
n_ea_nh:    .asciz "enderman.provoke.not_hostile0"
n_ea_pv60:  .asciz "enderman.provoke.60_1"
n_ea_a100:  .asciz "enderman.provoke.capped100"
n_ea_h1:    .asciz "enderman.provoke.hostile1"
n_ea_tkf:   .asciz "enderman.tick.full_stared0"
n_ea_a100b: .asciz "enderman.tick.full_stays100"
n_ea_ss0:   .asciz "enderman.set_stared.0_1"
n_ea_pv1:   .asciz "enderman.provoke.1_1"
n_ea_tkmax: .asciz "enderman.calm.first_dec_returns1"
n_ea_drain: .asciz "enderman.calm.drain"
n_ea_a01:   .asciz "enderman.calm.anger1"
n_ea_tkend: .asciz "enderman.calm.reaches0_1"
n_ea_a0:    .asciz "enderman.calm.anger0"
n_ea_tk0:   .asciz "enderman.tick.at0_0"
n_ea_rs:    .asciz "enderman.reset.1"
n_ea_gn:    .asciz "enderman.null.get_m1"
n_ea_ihn:   .asciz "enderman.null.hostile0"
n_ea_ssn:   .asciz "enderman.null.set_stared0"
n_ea_pvn:   .asciz "enderman.null.provoke0"
n_ea_tkn:   .asciz "enderman.null.tick_m1"
n_ea_rsn:   .asciz "enderman.null.reset0"
n_ea_cpn:   .asciz "enderman.copy.null0"
n_ea_cp:    .asciz "enderman.copy.1"
n_ea_eq:    .asciz "enderman.copy.equals1"
n_ea_eq0:   .asciz "enderman.mutated.equals0"
n_ea_cp2:   .asciz "enderman.copy.restore1"
n_ea_sern:  .asciz "enderman.ser.null0"
n_ea_serc:  .asciz "enderman.ser.cap23_0"
n_ea_ser:   .asciz "enderman.ser.len24"
n_ea_mg:    .asciz "enderman.ser.magic"
n_ea_sa:    .asciz "enderman.ser.anger30"
n_ea_ss:    .asciz "enderman.ser.stared1"
n_ea_sr1:   .asciz "enderman.ser.res12_0"
n_ea_sr2:   .asciz "enderman.ser.res16_0"
n_ea_sr3:   .asciz "enderman.ser.res20_0"
n_ea_sb1:   .asciz "enderman.ser.anger101_0"
n_ea_sb2:   .asciz "enderman.ser.stared2_0"
n_ea_den:   .asciz "enderman.deser.len23_0"
n_ea_dem:   .asciz "enderman.deser.magic0"
n_ea_de:    .asciz "enderman.deser.ok"
n_ea_deeq:  .asciz "enderman.deser.equals1"
n_ea_clr:   .asciz "enderman.clear.zero"

# phantom_swoop
n_ps_cre:   .asciz "phantom.create.nonnull"
n_ps_z:     .asciz "phantom.create.zero"
n_ps_tk0:   .asciz "phantom.tick.idle0"
n_ps_sw:    .asciz "phantom.swoop.1"
n_ps_sw2:   .asciz "phantom.swoop.again0"
n_ps_is1:   .asciz "phantom.swoop.is_swooping1"
n_ps_t19:   .asciz "phantom.tick19.last0"
n_ps_tic19: .asciz "phantom.tick19.ticks19"
n_ps_t20:   .asciz "phantom.tick20.to2_1"
n_ps_st2:   .asciz "phantom.tick20.state2"
n_ps_tic0:  .asciz "phantom.tick20.ticks0"
n_ps_sw3:   .asciz "phantom.swoop.state2_0"
n_ps_is0:   .asciz "phantom.state2.not_swooping0"
n_ps_t99:   .asciz "phantom.tick99.last0"
n_ps_tic99: .asciz "phantom.tick99.ticks99"
n_ps_t100:  .asciz "phantom.tick100.to0_1"
n_ps_st0:   .asciz "phantom.tick100.state0"
n_ps_tic0b: .asciz "phantom.tick100.ticks0"
n_ps_tkz:   .asciz "phantom.tick.idle_again0"
n_ps_rs:    .asciz "phantom.reset.1"
n_ps_gn:    .asciz "phantom.null.get_m1"
n_ps_isn:   .asciz "phantom.null.is0"
n_ps_swn:   .asciz "phantom.null.swoop0"
n_ps_tkn:   .asciz "phantom.null.tick_m1"
n_ps_rsn:   .asciz "phantom.null.reset0"
n_ps_cpn:   .asciz "phantom.copy.null0"
n_ps_cp:    .asciz "phantom.copy.1"
n_ps_eq:    .asciz "phantom.copy.equals1"
n_ps_eq0:   .asciz "phantom.mutated.equals0"
n_ps_cp2:   .asciz "phantom.copy.restore1"
n_ps_sern:  .asciz "phantom.ser.null0"
n_ps_serc:  .asciz "phantom.ser.cap23_0"
n_ps_ser:   .asciz "phantom.ser.len24"
n_ps_mg:    .asciz "phantom.ser.magic"
n_ps_ss:    .asciz "phantom.ser.state1"
n_ps_st:    .asciz "phantom.ser.ticks3"
n_ps_sr1:   .asciz "phantom.ser.res12_0"
n_ps_sr2:   .asciz "phantom.ser.res16_0"
n_ps_sr3:   .asciz "phantom.ser.res20_0"
n_ps_sb1:   .asciz "phantom.ser.state3_0"
n_ps_sb2:   .asciz "phantom.ser.idle_ticks1_0"
n_ps_sb3:   .asciz "phantom.ser.swoop_ticks20_0"
n_ps_sb4:   .asciz "phantom.ser.state2_ticks100_0"
n_ps_den:   .asciz "phantom.deser.len23_0"
n_ps_dem:   .asciz "phantom.deser.magic0"
n_ps_de:    .asciz "phantom.deser.ok"
n_ps_deeq:  .asciz "phantom.deser.equals1"
n_ps_clr:   .asciz "phantom.clear.zero"

# axolotl_play_dead
n_ax_cre:   .asciz "axolotl.create.nonnull"
n_ax_z:     .asciz "axolotl.create.zero"
n_ax_tk0:   .asciz "axolotl.tick.idle0"
n_ax_pd:    .asciz "axolotl.play_dead.1"
n_ax_pd2:   .asciz "axolotl.play_dead.again0"
n_ax_is1:   .asciz "axolotl.play_dead.is_playing_dead1"
n_ax_st1:   .asciz "axolotl.play_dead.state1"
n_ax_tm600: .asciz "axolotl.play_dead.timer600"
n_ax_tm1:   .asciz "axolotl.tick599.timer1"
n_ax_t599:  .asciz "axolotl.tick599.last0"
n_ax_t600:  .asciz "axolotl.tick600.to_recover0"
n_ax_st2:   .asciz "axolotl.tick600.state2"
n_ax_tm200: .asciz "axolotl.tick600.timer200"
n_ax_is0:   .asciz "axolotl.tick600.not_playing_dead0"
n_ax_tm1b:  .asciz "axolotl.recover199.timer1"
n_ax_tr199: .asciz "axolotl.recover199.last0"
n_ax_tr200: .asciz "axolotl.recover200.done1"
n_ax_st0:   .asciz "axolotl.recover200.state0"
n_ax_tm0:   .asciz "axolotl.recover200.timer0"
n_ax_tkz:   .asciz "axolotl.tick.idle_again0"
n_ax_rs:    .asciz "axolotl.reset.1"
n_ax_gn:    .asciz "axolotl.null.get_m1"
n_ax_isn:   .asciz "axolotl.null.is0"
n_ax_pdn:   .asciz "axolotl.null.play_dead0"
n_ax_tkn:   .asciz "axolotl.null.tick_m1"
n_ax_rsn:   .asciz "axolotl.null.reset0"
n_ax_cpn:   .asciz "axolotl.copy.null0"
n_ax_cp:    .asciz "axolotl.copy.1"
n_ax_eq:    .asciz "axolotl.copy.equals1"
n_ax_eq0:   .asciz "axolotl.mutated.equals0"
n_ax_cp2:   .asciz "axolotl.copy.restore1"
n_ax_sern:  .asciz "axolotl.ser.null0"
n_ax_serc:  .asciz "axolotl.ser.cap23_0"
n_ax_ser:   .asciz "axolotl.ser.len24"
n_ax_mg:    .asciz "axolotl.ser.magic"
n_ax_ss:    .asciz "axolotl.ser.state1"
n_ax_st:    .asciz "axolotl.ser.timer595"
n_ax_sr1:   .asciz "axolotl.ser.res12_0"
n_ax_sr2:   .asciz "axolotl.ser.res16_0"
n_ax_sr3:   .asciz "axolotl.ser.res20_0"
n_ax_sb1:   .asciz "axolotl.ser.state3_0"
n_ax_sb2:   .asciz "axolotl.ser.idle_timer1_0"
n_ax_sb3:   .asciz "axolotl.ser.dead_timer601_0"
n_ax_sb4:   .asciz "axolotl.ser.recover_timer201_0"
n_ax_den:   .asciz "axolotl.deser.len23_0"
n_ax_dem:   .asciz "axolotl.deser.magic0"
n_ax_de:    .asciz "axolotl.deser.ok"
n_ax_deeq:  .asciz "axolotl.deser.equals1"
n_ax_clr:   .asciz "axolotl.clear.zero"

.text
.type t16v_chk, @function
t16v_chk:
    jmp     rt_check_eq

.global selftest16v_main
.type selftest16v_main, @function
selftest16v_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ============================== ender_pearl ==============================
    call    ender_pearl_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    VRAW    n_ep_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lep_skip_cr
    V1      ender_pearl_get_cooldown, n_ep_z, 0
    V1      ender_pearl_get_damage, n_ep_z, 0
    V1      ender_pearl_can_teleport, n_ep_ct1, 1
    V2      ender_pearl_throw, 11, n_ep_th11, 0
    V2      ender_pearl_throw, 5, n_ep_th5, 1
    V1      ender_pearl_get_cooldown, n_ep_cd40, 40
    V1      ender_pearl_get_damage, n_ep_dmg5, 5
    V1      ender_pearl_can_teleport, n_ep_ct0, 0
    V2      ender_pearl_throw, 3, n_ep_th3, 0
    V1      ender_pearl_get_damage, n_ep_dmg5b, 5
    mov     r14d, 39
.Lep_l1:
    mov     rdi, r13
    call    ender_pearl_tick
    dec     r14d
    jnz     .Lep_l1
    V1      ender_pearl_get_cooldown, n_ep_cd1, 1
    V1      ender_pearl_tick, n_ep_tke, 1
    V1      ender_pearl_get_cooldown, n_ep_cd0, 0
    V1      ender_pearl_can_teleport, n_ep_ct1b, 1
    V1      ender_pearl_tick, n_ep_tkz, 0
    V1      ender_pearl_reset, n_ep_rs, 1
    V1      ender_pearl_get_cooldown, n_ep_rsc, 0
    V1      ender_pearl_get_damage, n_ep_rsd, 0
    V1N     ender_pearl_get_cooldown, n_ep_gn, -1
    V1N     ender_pearl_get_damage, n_ep_gn, -1
    V1N     ender_pearl_can_teleport, n_ep_ctn, 0
    V2N     ender_pearl_throw, 1, n_ep_thn, 0
    V1N     ender_pearl_tick, n_ep_tkn, -1
    V1N     ender_pearl_reset, n_ep_rsn, 0

    V2      ender_pearl_throw, 4, n_ep_th5, 1
    call    ender_pearl_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    ender_pearl_copy
    mov     edi, eax
    VRAW    n_ep_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    ender_pearl_copy
    mov     edi, eax
    VRAW    n_ep_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    ender_pearl_equals
    mov     edi, eax
    VRAW    n_ep_eq, 1
    mov     rdi, rbx
    call    ender_pearl_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    ender_pearl_equals
    mov     edi, eax
    VRAW    n_ep_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    ender_pearl_copy
    mov     edi, eax
    VRAW    n_ep_cp2, 1

    VSERN   ender_pearl_serialize, n_ep_sern, 0
    VSERC   ender_pearl_serialize, n_ep_serc, 0
    VSER    ender_pearl_serialize, n_ep_ser, 24
    VWORD   n_ep_mg, 0, 0x31525045
    VWORD   n_ep_scd, 4, 40
    VWORD   n_ep_sd, 8, 4
    VWORD   n_ep_sr1, 12, 0
    VWORD   n_ep_sr2, 16, 0
    VWORD   n_ep_sr3, 20, 0
    call    ender_pearl_create
    mov     r12, rax
    mov     rdi, r12
    mov     rsi, r13
    call    ender_pearl_copy
    mov     dword ptr [r12 + 0], 41
    mov     rdi, r12
    lea     rsi, [rip + s16v_buf]
    mov     edx, 24
    call    ender_pearl_serialize
    mov     edi, eax
    VRAW    n_ep_sb1, 0
    mov     rdi, r12
    mov     rsi, r13
    call    ender_pearl_copy
    mov     dword ptr [r12 + 4], 11
    mov     rdi, r12
    lea     rsi, [rip + s16v_buf]
    mov     edx, 24
    call    ender_pearl_serialize
    mov     edi, eax
    VRAW    n_ep_sb2, 0
    lea     rdi, [rip + s16v_buf]
    mov     esi, 23
    call    ender_pearl_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    VRAW    n_ep_den, 1
    mov     dword ptr [rip + s16v_buf], 0x31525046
    lea     rdi, [rip + s16v_buf]
    mov     esi, 24
    call    ender_pearl_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    VRAW    n_ep_dem, 1
    VSER    ender_pearl_serialize, n_ep_ser, 24
    lea     rdi, [rip + s16v_buf]
    mov     esi, 24
    call    ender_pearl_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    VRAW    n_ep_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    ender_pearl_equals
    mov     edi, eax
    VRAW    n_ep_deeq, 1
    mov     rdi, r13
    call    ender_pearl_clear
    V1      ender_pearl_get_cooldown, n_ep_clr, 0
    V1      ender_pearl_get_damage, n_ep_clr, 0
.Lep_skip_cr:

# ============================== enderman_anger ==============================
    call    enderman_anger_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    VRAW    n_ea_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lea_skip_cr
    V1      enderman_anger_get_anger, n_ea_z, 0
    V1      enderman_anger_is_stared, n_ea_z, 0
    V1      enderman_anger_is_hostile, n_ea_z, 0
    V1      enderman_anger_tick, n_ea_tkz, 0
    V2      enderman_anger_set_stared, 2, n_ea_ss2, 0
    V2      enderman_anger_set_stared, 1, n_ea_ss1, 1
    V2      enderman_anger_set_stared, 1, n_ea_sss, 0
    V1      enderman_anger_tick, n_ea_tk1, 1
    V1      enderman_anger_get_anger, n_ea_a1, 1
    V2      enderman_anger_provoke, 0, n_ea_pv0, 0
    V2      enderman_anger_provoke, 101, n_ea_pv101, 0
    V2      enderman_anger_provoke, 50, n_ea_pv50, 1
    V1      enderman_anger_get_anger, n_ea_a51, 51
    V1      enderman_anger_is_hostile, n_ea_nh, 0
    V2      enderman_anger_provoke, 60, n_ea_pv60, 1
    V1      enderman_anger_get_anger, n_ea_a100, 100
    V1      enderman_anger_is_hostile, n_ea_h1, 1
    V1      enderman_anger_tick, n_ea_tkf, 0
    V1      enderman_anger_get_anger, n_ea_a100b, 100
    V2      enderman_anger_set_stared, 0, n_ea_ss0, 1
    V2      enderman_anger_provoke, 1, n_ea_pv1, 0
    V1      enderman_anger_tick, n_ea_tkmax, 1
    mov     r14d, 100
.Lea_l1:
    mov     rdi, r13
    call    enderman_anger_tick
    dec     r14d
    jnz     .Lea_l1
    V1      enderman_anger_get_anger, n_ea_a0, 0
    V1      enderman_anger_tick, n_ea_tk0, 0
    V1      enderman_anger_reset, n_ea_rs, 1
    V1N     enderman_anger_get_anger, n_ea_gn, -1
    V1N     enderman_anger_is_stared, n_ea_gn, -1
    V1N     enderman_anger_is_hostile, n_ea_ihn, 0
    V2N     enderman_anger_set_stared, 1, n_ea_ssn, 0
    V2N     enderman_anger_provoke, 10, n_ea_pvn, 0
    V1N     enderman_anger_tick, n_ea_tkn, -1
    V1N     enderman_anger_reset, n_ea_rsn, 0

    V2      enderman_anger_set_stared, 1, n_ea_ss1, 1
    V2      enderman_anger_provoke, 30, n_ea_pv50, 1
    call    enderman_anger_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    enderman_anger_copy
    mov     edi, eax
    VRAW    n_ea_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    enderman_anger_copy
    mov     edi, eax
    VRAW    n_ea_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    enderman_anger_equals
    mov     edi, eax
    VRAW    n_ea_eq, 1
    mov     rdi, rbx
    call    enderman_anger_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    enderman_anger_equals
    mov     edi, eax
    VRAW    n_ea_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    enderman_anger_copy
    mov     edi, eax
    VRAW    n_ea_cp2, 1

    VSERN   enderman_anger_serialize, n_ea_sern, 0
    VSERC   enderman_anger_serialize, n_ea_serc, 0
    VSER    enderman_anger_serialize, n_ea_ser, 24
    VWORD   n_ea_mg, 0, 0x31444E45
    VWORD   n_ea_sa, 4, 30
    VWORD   n_ea_ss, 8, 1
    VWORD   n_ea_sr1, 12, 0
    VWORD   n_ea_sr2, 16, 0
    VWORD   n_ea_sr3, 20, 0
    call    enderman_anger_create
    mov     r12, rax
    mov     rdi, r12
    mov     rsi, r13
    call    enderman_anger_copy
    mov     dword ptr [r12 + 0], 101
    mov     rdi, r12
    lea     rsi, [rip + s16v_buf]
    mov     edx, 24
    call    enderman_anger_serialize
    mov     edi, eax
    VRAW    n_ea_sb1, 0
    mov     rdi, r12
    mov     rsi, r13
    call    enderman_anger_copy
    mov     dword ptr [r12 + 4], 2
    mov     rdi, r12
    lea     rsi, [rip + s16v_buf]
    mov     edx, 24
    call    enderman_anger_serialize
    mov     edi, eax
    VRAW    n_ea_sb2, 0
    lea     rdi, [rip + s16v_buf]
    mov     esi, 23
    call    enderman_anger_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    VRAW    n_ea_den, 1
    mov     dword ptr [rip + s16v_buf], 0x31444E46
    lea     rdi, [rip + s16v_buf]
    mov     esi, 24
    call    enderman_anger_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    VRAW    n_ea_dem, 1
    VSER    enderman_anger_serialize, n_ea_ser, 24
    lea     rdi, [rip + s16v_buf]
    mov     esi, 24
    call    enderman_anger_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    VRAW    n_ea_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    enderman_anger_equals
    mov     edi, eax
    VRAW    n_ea_deeq, 1
    mov     rdi, r13
    call    enderman_anger_clear
    V1      enderman_anger_get_anger, n_ea_clr, 0
    V1      enderman_anger_is_stared, n_ea_clr, 0
.Lea_skip_cr:

# ============================== phantom_swoop ==============================
    call    phantom_swoop_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    VRAW    n_ps_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lpn_skip_cr
    V1      phantom_swoop_get_state, n_ps_z, 0
    V1      phantom_swoop_get_ticks, n_ps_z, 0
    V1      phantom_swoop_is_swooping, n_ps_z, 0
    V1      phantom_swoop_tick, n_ps_tk0, 0
    V1      phantom_swoop_swoop, n_ps_sw, 1
    V1      phantom_swoop_swoop, n_ps_sw2, 0
    V1      phantom_swoop_is_swooping, n_ps_is1, 1
    mov     r14d, 19
.Lpn_l1:
    mov     rdi, r13
    call    phantom_swoop_tick
    dec     r14d
    jnz     .Lpn_l1
    V1      phantom_swoop_get_ticks, n_ps_tic19, 19
    V1      phantom_swoop_tick, n_ps_t20, 1
    V1      phantom_swoop_get_state, n_ps_st2, 2
    V1      phantom_swoop_get_ticks, n_ps_tic0, 0
    V1      phantom_swoop_swoop, n_ps_sw3, 0
    V1      phantom_swoop_is_swooping, n_ps_is0, 0
    mov     r14d, 99
.Lpn_l2:
    mov     rdi, r13
    call    phantom_swoop_tick
    dec     r14d
    jnz     .Lpn_l2
    V1      phantom_swoop_get_ticks, n_ps_tic99, 99
    V1      phantom_swoop_tick, n_ps_t100, 1
    V1      phantom_swoop_get_state, n_ps_st0, 0
    V1      phantom_swoop_get_ticks, n_ps_tic0b, 0
    V1      phantom_swoop_tick, n_ps_tkz, 0
    V1      phantom_swoop_reset, n_ps_rs, 1
    V1N     phantom_swoop_get_state, n_ps_gn, -1
    V1N     phantom_swoop_get_ticks, n_ps_gn, -1
    V1N     phantom_swoop_is_swooping, n_ps_isn, 0
    V1N     phantom_swoop_swoop, n_ps_swn, 0
    V1N     phantom_swoop_tick, n_ps_tkn, -1
    V1N     phantom_swoop_reset, n_ps_rsn, 0

    V1      phantom_swoop_swoop, n_ps_sw, 1
    mov     r14d, 3
.Lpn_l3:
    mov     rdi, r13
    call    phantom_swoop_tick
    dec     r14d
    jnz     .Lpn_l3
    call    phantom_swoop_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    phantom_swoop_copy
    mov     edi, eax
    VRAW    n_ps_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    phantom_swoop_copy
    mov     edi, eax
    VRAW    n_ps_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    phantom_swoop_equals
    mov     edi, eax
    VRAW    n_ps_eq, 1
    mov     rdi, rbx
    call    phantom_swoop_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    phantom_swoop_equals
    mov     edi, eax
    VRAW    n_ps_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    phantom_swoop_copy
    mov     edi, eax
    VRAW    n_ps_cp2, 1

    VSERN   phantom_swoop_serialize, n_ps_sern, 0
    VSERC   phantom_swoop_serialize, n_ps_serc, 0
    VSER    phantom_swoop_serialize, n_ps_ser, 24
    VWORD   n_ps_mg, 0, 0x314E4850
    VWORD   n_ps_ss, 4, 1
    VWORD   n_ps_st, 8, 3
    VWORD   n_ps_sr1, 12, 0
    VWORD   n_ps_sr2, 16, 0
    VWORD   n_ps_sr3, 20, 0
    call    phantom_swoop_create
    mov     r12, rax
    mov     rdi, r12
    mov     rsi, r13
    call    phantom_swoop_copy
    mov     dword ptr [r12 + 0], 3
    mov     rdi, r12
    lea     rsi, [rip + s16v_buf]
    mov     edx, 24
    call    phantom_swoop_serialize
    mov     edi, eax
    VRAW    n_ps_sb1, 0
    mov     rdi, r12
    mov     rsi, r13
    call    phantom_swoop_copy
    mov     dword ptr [r12 + 0], 0
    mov     dword ptr [r12 + 4], 1
    mov     rdi, r12
    lea     rsi, [rip + s16v_buf]
    mov     edx, 24
    call    phantom_swoop_serialize
    mov     edi, eax
    VRAW    n_ps_sb2, 0
    mov     rdi, r12
    mov     rsi, r13
    call    phantom_swoop_copy
    mov     dword ptr [r12 + 4], 20
    mov     rdi, r12
    lea     rsi, [rip + s16v_buf]
    mov     edx, 24
    call    phantom_swoop_serialize
    mov     edi, eax
    VRAW    n_ps_sb3, 0
    mov     rdi, r12
    mov     rsi, r13
    call    phantom_swoop_copy
    mov     dword ptr [r12 + 0], 2
    mov     dword ptr [r12 + 4], 100
    mov     rdi, r12
    lea     rsi, [rip + s16v_buf]
    mov     edx, 24
    call    phantom_swoop_serialize
    mov     edi, eax
    VRAW    n_ps_sb4, 0
    lea     rdi, [rip + s16v_buf]
    mov     esi, 23
    call    phantom_swoop_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    VRAW    n_ps_den, 1
    mov     dword ptr [rip + s16v_buf], 0x314E4851
    lea     rdi, [rip + s16v_buf]
    mov     esi, 24
    call    phantom_swoop_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    VRAW    n_ps_dem, 1
    VSER    phantom_swoop_serialize, n_ps_ser, 24
    lea     rdi, [rip + s16v_buf]
    mov     esi, 24
    call    phantom_swoop_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    VRAW    n_ps_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    phantom_swoop_equals
    mov     edi, eax
    VRAW    n_ps_deeq, 1
    mov     rdi, r13
    call    phantom_swoop_clear
    V1      phantom_swoop_get_state, n_ps_clr, 0
    V1      phantom_swoop_get_ticks, n_ps_clr, 0
.Lpn_skip_cr:

# ============================== axolotl_play_dead ==============================
    call    axolotl_play_dead_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    VRAW    n_ax_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lax_skip_cr
    V1      axolotl_play_dead_get_state, n_ax_z, 0
    V1      axolotl_play_dead_get_timer, n_ax_z, 0
    V1      axolotl_play_dead_is_playing_dead, n_ax_z, 0
    V1      axolotl_play_dead_tick, n_ax_tk0, 0
    V1      axolotl_play_dead_play_dead, n_ax_pd, 1
    V1      axolotl_play_dead_play_dead, n_ax_pd2, 0
    V1      axolotl_play_dead_is_playing_dead, n_ax_is1, 1
    V1      axolotl_play_dead_get_state, n_ax_st1, 1
    V1      axolotl_play_dead_get_timer, n_ax_tm600, 600
    mov     r14d, 599
.Lax_l1:
    mov     rdi, r13
    call    axolotl_play_dead_tick
    dec     r14d
    jnz     .Lax_l1
    V1      axolotl_play_dead_get_timer, n_ax_tm1, 1
    V1      axolotl_play_dead_tick, n_ax_t600, 0
    V1      axolotl_play_dead_get_state, n_ax_st2, 2
    V1      axolotl_play_dead_get_timer, n_ax_tm200, 200
    V1      axolotl_play_dead_is_playing_dead, n_ax_is0, 0
    mov     r14d, 199
.Lax_l2:
    mov     rdi, r13
    call    axolotl_play_dead_tick
    dec     r14d
    jnz     .Lax_l2
    V1      axolotl_play_dead_get_timer, n_ax_tm1b, 1
    V1      axolotl_play_dead_tick, n_ax_tr200, 1
    V1      axolotl_play_dead_get_state, n_ax_st0, 0
    V1      axolotl_play_dead_get_timer, n_ax_tm0, 0
    V1      axolotl_play_dead_tick, n_ax_tkz, 0
    V1      axolotl_play_dead_reset, n_ax_rs, 1
    V1N     axolotl_play_dead_get_state, n_ax_gn, -1
    V1N     axolotl_play_dead_get_timer, n_ax_gn, -1
    V1N     axolotl_play_dead_is_playing_dead, n_ax_isn, 0
    V1N     axolotl_play_dead_play_dead, n_ax_pdn, 0
    V1N     axolotl_play_dead_tick, n_ax_tkn, -1
    V1N     axolotl_play_dead_reset, n_ax_rsn, 0

    V1      axolotl_play_dead_play_dead, n_ax_pd, 1
    mov     r14d, 5
.Lax_l3:
    mov     rdi, r13
    call    axolotl_play_dead_tick
    dec     r14d
    jnz     .Lax_l3
    call    axolotl_play_dead_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    axolotl_play_dead_copy
    mov     edi, eax
    VRAW    n_ax_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    axolotl_play_dead_copy
    mov     edi, eax
    VRAW    n_ax_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    axolotl_play_dead_equals
    mov     edi, eax
    VRAW    n_ax_eq, 1
    mov     rdi, rbx
    call    axolotl_play_dead_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    axolotl_play_dead_equals
    mov     edi, eax
    VRAW    n_ax_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    axolotl_play_dead_copy
    mov     edi, eax
    VRAW    n_ax_cp2, 1

    VSERN   axolotl_play_dead_serialize, n_ax_sern, 0
    VSERC   axolotl_play_dead_serialize, n_ax_serc, 0
    VSER    axolotl_play_dead_serialize, n_ax_ser, 24
    VWORD   n_ax_mg, 0, 0x314F5841
    VWORD   n_ax_ss, 4, 1
    VWORD   n_ax_st, 8, 595
    VWORD   n_ax_sr1, 12, 0
    VWORD   n_ax_sr2, 16, 0
    VWORD   n_ax_sr3, 20, 0
    call    axolotl_play_dead_create
    mov     r12, rax
    mov     rdi, r12
    mov     rsi, r13
    call    axolotl_play_dead_copy
    mov     dword ptr [r12 + 0], 3
    mov     rdi, r12
    lea     rsi, [rip + s16v_buf]
    mov     edx, 24
    call    axolotl_play_dead_serialize
    mov     edi, eax
    VRAW    n_ax_sb1, 0
    mov     rdi, r12
    mov     rsi, r13
    call    axolotl_play_dead_copy
    mov     dword ptr [r12 + 0], 0
    mov     dword ptr [r12 + 4], 1
    mov     rdi, r12
    lea     rsi, [rip + s16v_buf]
    mov     edx, 24
    call    axolotl_play_dead_serialize
    mov     edi, eax
    VRAW    n_ax_sb2, 0
    mov     rdi, r12
    mov     rsi, r13
    call    axolotl_play_dead_copy
    mov     dword ptr [r12 + 0], 1
    mov     dword ptr [r12 + 4], 601
    mov     rdi, r12
    lea     rsi, [rip + s16v_buf]
    mov     edx, 24
    call    axolotl_play_dead_serialize
    mov     edi, eax
    VRAW    n_ax_sb3, 0
    mov     rdi, r12
    mov     rsi, r13
    call    axolotl_play_dead_copy
    mov     dword ptr [r12 + 0], 2
    mov     dword ptr [r12 + 4], 201
    mov     rdi, r12
    lea     rsi, [rip + s16v_buf]
    mov     edx, 24
    call    axolotl_play_dead_serialize
    mov     edi, eax
    VRAW    n_ax_sb4, 0
    lea     rdi, [rip + s16v_buf]
    mov     esi, 23
    call    axolotl_play_dead_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    VRAW    n_ax_den, 1
    mov     dword ptr [rip + s16v_buf], 0x314F5842
    lea     rdi, [rip + s16v_buf]
    mov     esi, 24
    call    axolotl_play_dead_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    VRAW    n_ax_dem, 1
    VSER    axolotl_play_dead_serialize, n_ax_ser, 24
    lea     rdi, [rip + s16v_buf]
    mov     esi, 24
    call    axolotl_play_dead_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    VRAW    n_ax_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    axolotl_play_dead_equals
    mov     edi, eax
    VRAW    n_ax_deeq, 1
    mov     rdi, r13
    call    axolotl_play_dead_clear
    V1      axolotl_play_dead_get_state, n_ax_clr, 0
    V1      axolotl_play_dead_get_timer, n_ax_clr, 0
.Lax_skip_cr:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
