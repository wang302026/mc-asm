.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 16 batch Z selftests:
#   frog_tongue, wolf_shake, glow_squid_glow, endermite_lifetime
# ---------------------------------------------------------------------------

.macro Z1 fn, lbl, val
    mov     rdi, r13
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro Z2 fn, arg, lbl, val
    mov     rdi, r13
    mov     esi, \arg
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro Z1N fn, lbl, val
    xor     edi, edi
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro Z2N fn, arg, lbl, val
    xor     edi, edi
    mov     esi, \arg
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro ZRAW lbl, val
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro ZSER fn, lbl, val
    mov     rdi, r13
    lea     rsi, [rip + s16z_buf]
    mov     edx, 24
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro ZSERN fn, lbl, val
    xor     edi, edi
    lea     rsi, [rip + s16z_buf]
    mov     edx, 24
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro ZSERC fn, lbl, val
    mov     rdi, r13
    lea     rsi, [rip + s16z_buf]
    mov     edx, 23
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro ZWORD lbl, off, val
    mov     eax, dword ptr [rip + s16z_buf + \off]
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.section .bss
.align 16
s16z_buf:  .skip 64

.section .rodata
# frog_tongue
n_fr_cre:   .asciz "frog.create.nonnull"
n_fr_z:     .asciz "frog.create.zero"
n_fr_cd0:   .asciz "frog.start_catch.idle_1"
n_fr_cd10:  .asciz "frog.start_catch.cd10"
n_fr_tg1:   .asciz "frog.start_catch.target1"
n_fr_again: .asciz "frog.start_catch.again0"
n_fr_cd1:   .asciz "frog.tick9.cd1"
n_fr_tk:    .asciz "frog.tick10.done1"
n_fr_cd0b:  .asciz "frog.tick10.cd0"
n_fr_tg0:   .asciz "frog.tick10.target0"
n_fr_tkz:   .asciz "frog.tick.idle0"
n_fr_rs:    .asciz "frog.reset.1"
n_fr_gn:    .asciz "frog.null.get_m1"
n_fr_stn:   .asciz "frog.null.start_catch0"
n_fr_tkn:   .asciz "frog.null.tick_m1"
n_fr_rsn:   .asciz "frog.null.reset0"
n_fr_cpn:   .asciz "frog.copy.null0"
n_fr_cp:    .asciz "frog.copy.1"
n_fr_eq:    .asciz "frog.copy.equals1"
n_fr_eq0:   .asciz "frog.mutated.equals0"
n_fr_cp2:   .asciz "frog.copy.restore1"
n_fr_sern:  .asciz "frog.ser.null0"
n_fr_serc:  .asciz "frog.ser.cap23_0"
n_fr_ser:   .asciz "frog.ser.len24"
n_fr_mg:    .asciz "frog.ser.magic"
n_fr_scd:   .asciz "frog.ser.cd5"
n_fr_stg:   .asciz "frog.ser.target1"
n_fr_sr1:   .asciz "frog.ser.res12_0"
n_fr_sr2:   .asciz "frog.ser.res16_0"
n_fr_sr3:   .asciz "frog.ser.res20_0"
n_fr_sb1:   .asciz "frog.ser.cd11_0"
n_fr_sb2:   .asciz "frog.ser.target2_0"
n_fr_sb3:   .asciz "frog.ser.target_cd0_0"
n_fr_den:   .asciz "frog.deser.len23_0"
n_fr_dem:   .asciz "frog.deser.magic0"
n_fr_dv:    .asciz "frog.deser.target_cd0_0"
n_fr_de:    .asciz "frog.deser.ok"
n_fr_deeq:  .asciz "frog.deser.equals1"
n_fr_clr:   .asciz "frog.clear.zero"

# wolf_shake
n_ws_cre:   .asciz "wolfshake.create.nonnull"
n_ws_z:     .asciz "wolfshake.create.zero"
n_ws_sw2:   .asciz "wolfshake.set_wet.2_0"
n_ws_sw1:   .asciz "wolfshake.set_wet.1_1"
n_ws_w1:    .asciz "wolfshake.set_wet.wet1"
n_ws_sw1b:  .asciz "wolfshake.set_wet.same0"
n_ws_sh:    .asciz "wolfshake.shake.1"
n_ws_w0:    .asciz "wolfshake.shake.wet0"
n_ws_t40:   .asciz "wolfshake.shake.timer40"
n_ws_sh0:   .asciz "wolfshake.shake.again0"
n_ws_t1:    .asciz "wolfshake.tick39.timer1"
n_ws_tk:    .asciz "wolfshake.tick40.done1"
n_ws_t0:    .asciz "wolfshake.tick40.timer0"
n_ws_tkz:   .asciz "wolfshake.tick.idle0"
n_ws_rs:    .asciz "wolfshake.reset.1"
n_ws_gn:    .asciz "wolfshake.null.get_m1"
n_ws_swn:   .asciz "wolfshake.null.set_wet0"
n_ws_shn:   .asciz "wolfshake.null.shake0"
n_ws_tkn:   .asciz "wolfshake.null.tick_m1"
n_ws_rsn:   .asciz "wolfshake.null.reset0"
n_ws_cpn:   .asciz "wolfshake.copy.null0"
n_ws_cp:    .asciz "wolfshake.copy.1"
n_ws_eq:    .asciz "wolfshake.copy.equals1"
n_ws_eq0:   .asciz "wolfshake.mutated.equals0"
n_ws_cp2:   .asciz "wolfshake.copy.restore1"
n_ws_sern:  .asciz "wolfshake.ser.null0"
n_ws_serc:  .asciz "wolfshake.ser.cap23_0"
n_ws_ser:   .asciz "wolfshake.ser.len24"
n_ws_mg:    .asciz "wolfshake.ser.magic"
n_ws_sw:    .asciz "wolfshake.ser.wet0"
n_ws_st:    .asciz "wolfshake.ser.timer35"
n_ws_sr1:   .asciz "wolfshake.ser.res12_0"
n_ws_sr2:   .asciz "wolfshake.ser.res16_0"
n_ws_sr3:   .asciz "wolfshake.ser.res20_0"
n_ws_sb1:   .asciz "wolfshake.ser.wet2_0"
n_ws_sb2:   .asciz "wolfshake.ser.timer41_0"
n_ws_sb3:   .asciz "wolfshake.ser.wet_timer1_0"
n_ws_den:   .asciz "wolfshake.deser.len23_0"
n_ws_dem:   .asciz "wolfshake.deser.magic0"
n_ws_dv:    .asciz "wolfshake.deser.wet_timer1_0"
n_ws_de:    .asciz "wolfshake.deser.ok"
n_ws_deeq:  .asciz "wolfshake.deser.equals1"
n_ws_clr:   .asciz "wolfshake.clear.zero"

# glow_squid_glow
n_gs_cre:   .asciz "glow.create.nonnull"
n_gs_z:     .asciz "glow.create.zero"
n_gs_st:    .asciz "glow.start_glow.1"
n_gs_t100:  .asciz "glow.start_glow.ticks100"
n_gs_ig:    .asciz "glow.start_glow.is_glowing1"
n_gs_st2:   .asciz "glow.start_glow.again0"
n_gs_t1:    .asciz "glow.tick99.ticks1"
n_gs_tk:    .asciz "glow.tick100.done1"
n_gs_t0:    .asciz "glow.tick100.ticks0"
n_gs_ig0:   .asciz "glow.tick100.is_glowing0"
n_gs_tkz:   .asciz "glow.tick.idle0"
n_gs_rs:    .asciz "glow.reset.1"
n_gs_gn:    .asciz "glow.null.get_m1"
n_gs_ign:   .asciz "glow.null.is_glowing0"
n_gs_stn:   .asciz "glow.null.start_glow0"
n_gs_tkn:   .asciz "glow.null.tick_m1"
n_gs_rsn:   .asciz "glow.null.reset0"
n_gs_cpn:   .asciz "glow.copy.null0"
n_gs_cp:    .asciz "glow.copy.1"
n_gs_eq:    .asciz "glow.copy.equals1"
n_gs_eq0:   .asciz "glow.mutated.equals0"
n_gs_cp2:   .asciz "glow.copy.restore1"
n_gs_sern:  .asciz "glow.ser.null0"
n_gs_serc:  .asciz "glow.ser.cap23_0"
n_gs_ser:   .asciz "glow.ser.len24"
n_gs_mg:    .asciz "glow.ser.magic"
n_gs_stt:   .asciz "glow.ser.ticks50"
n_gs_sr1:   .asciz "glow.ser.res8_0"
n_gs_sr2:   .asciz "glow.ser.res12_0"
n_gs_sr3:   .asciz "glow.ser.res16_0"
n_gs_sr4:   .asciz "glow.ser.res20_0"
n_gs_sb1:   .asciz "glow.ser.ticks101_0"
n_gs_den:   .asciz "glow.deser.len23_0"
n_gs_dem:   .asciz "glow.deser.magic0"
n_gs_dv:    .asciz "glow.deser.ticks101_0"
n_gs_de:    .asciz "glow.deser.ok"
n_gs_deeq:  .asciz "glow.deser.equals1"
n_gs_clr:   .asciz "glow.clear.zero"

# endermite_lifetime
n_em_cre:   .asciz "endermite.create.nonnull"
n_em_z:     .asciz "endermite.create.zero"
n_em_ie0:   .asciz "endermite.create.expired0"
n_em_t1:    .asciz "endermite.tick1.age1"
n_em_tkz:   .asciz "endermite.tick1.0"
n_em_age2399: .asciz "endermite.loop2399.age2399"
n_em_tk:    .asciz "endermite.tick2400.done1"
n_em_age2400: .asciz "endermite.tick2400.age2400"
n_em_ie1:   .asciz "endermite.tick2400.expired1"
n_em_tkz2:  .asciz "endermite.tick2400.again0"
n_em_rs:    .asciz "endermite.reset.1"
n_em_age0:  .asciz "endermite.reset.age0"
n_em_gn:    .asciz "endermite.null.get_m1"
n_em_ien:   .asciz "endermite.null.expired0"
n_em_tkn:   .asciz "endermite.null.tick_m1"
n_em_rsn:   .asciz "endermite.null.reset0"
n_em_cpn:   .asciz "endermite.copy.null0"
n_em_cp:    .asciz "endermite.copy.1"
n_em_eq:    .asciz "endermite.copy.equals1"
n_em_eq0:   .asciz "endermite.mutated.equals0"
n_em_cp2:   .asciz "endermite.copy.restore1"
n_em_sern:  .asciz "endermite.ser.null0"
n_em_serc:  .asciz "endermite.ser.cap23_0"
n_em_ser:   .asciz "endermite.ser.len24"
n_em_mg:    .asciz "endermite.ser.magic"
n_em_sa:    .asciz "endermite.ser.age100"
n_em_sr1:   .asciz "endermite.ser.res8_0"
n_em_sr2:   .asciz "endermite.ser.res12_0"
n_em_sr3:   .asciz "endermite.ser.res16_0"
n_em_sr4:   .asciz "endermite.ser.res20_0"
n_em_sb1:   .asciz "endermite.ser.age2401_0"
n_em_den:   .asciz "endermite.deser.len23_0"
n_em_dem:   .asciz "endermite.deser.magic0"
n_em_dv:    .asciz "endermite.deser.age2401_0"
n_em_de:    .asciz "endermite.deser.ok"
n_em_deeq:  .asciz "endermite.deser.equals1"
n_em_clr:   .asciz "endermite.clear.zero"

.text
.global selftest16z_main
.type selftest16z_main, @function
selftest16z_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ============================== frog_tongue ==============================
    call    frog_tongue_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    ZRAW    n_fr_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lfr_skip_cr
    Z1      frog_tongue_get_cooldown, n_fr_z, 0
    Z1      frog_tongue_has_target, n_fr_z, 0
    Z1      frog_tongue_tick, n_fr_tkz, 0
    Z1      frog_tongue_start_catch, n_fr_cd0, 1
    Z1      frog_tongue_get_cooldown, n_fr_cd10, 10
    Z1      frog_tongue_has_target, n_fr_tg1, 1
    Z1      frog_tongue_start_catch, n_fr_again, 0
    mov     r14d, 9
.Lfr_l1:
    mov     rdi, r13
    call    frog_tongue_tick
    dec     r14d
    jnz     .Lfr_l1
    Z1      frog_tongue_get_cooldown, n_fr_cd1, 1
    Z1      frog_tongue_tick, n_fr_tk, 1
    Z1      frog_tongue_get_cooldown, n_fr_cd0b, 0
    Z1      frog_tongue_has_target, n_fr_tg0, 0
    Z1      frog_tongue_tick, n_fr_tkz, 0
    Z1      frog_tongue_reset, n_fr_rs, 1
    Z1N     frog_tongue_get_cooldown, n_fr_gn, -1
    Z1N     frog_tongue_has_target, n_fr_gn, -1
    Z1N     frog_tongue_start_catch, n_fr_stn, 0
    Z1N     frog_tongue_tick, n_fr_tkn, -1
    Z1N     frog_tongue_reset, n_fr_rsn, 0

    Z1      frog_tongue_start_catch, n_fr_cd0, 1
    mov     r14d, 5
.Lfr_l2:
    mov     rdi, r13
    call    frog_tongue_tick
    dec     r14d
    jnz     .Lfr_l2
    call    frog_tongue_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    frog_tongue_copy
    mov     edi, eax
    ZRAW    n_fr_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    frog_tongue_copy
    mov     edi, eax
    ZRAW    n_fr_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    frog_tongue_equals
    mov     edi, eax
    ZRAW    n_fr_eq, 1
    mov     rdi, rbx
    call    frog_tongue_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    frog_tongue_equals
    mov     edi, eax
    ZRAW    n_fr_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    frog_tongue_copy
    mov     edi, eax
    ZRAW    n_fr_cp2, 1

    ZSERN   frog_tongue_serialize, n_fr_sern, 0
    ZSERC   frog_tongue_serialize, n_fr_serc, 0
    ZSER    frog_tongue_serialize, n_fr_ser, 24
    ZWORD   n_fr_mg, 0, 0x31475246
    ZWORD   n_fr_scd, 4, 5
    ZWORD   n_fr_stg, 8, 1
    ZWORD   n_fr_sr1, 12, 0
    ZWORD   n_fr_sr2, 16, 0
    ZWORD   n_fr_sr3, 20, 0
    mov     dword ptr [r13 + 0], 11
    ZSER    frog_tongue_serialize, n_fr_sb1, 0
    mov     dword ptr [r13 + 0], 5
    mov     dword ptr [r13 + 4], 2
    ZSER    frog_tongue_serialize, n_fr_sb2, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    ZSER    frog_tongue_serialize, n_fr_sb3, 0
    mov     dword ptr [r13 + 0], 5
    mov     dword ptr [r13 + 4], 1
    lea     rdi, [rip + s16z_buf]
    mov     esi, 23
    call    frog_tongue_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    ZRAW    n_fr_den, 1
    mov     dword ptr [rip + s16z_buf], 0x31475247
    lea     rdi, [rip + s16z_buf]
    mov     esi, 24
    call    frog_tongue_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    ZRAW    n_fr_dem, 1
    mov     dword ptr [rip + s16z_buf + 4], 0
    mov     dword ptr [rip + s16z_buf + 8], 1
    lea     rdi, [rip + s16z_buf]
    mov     esi, 24
    call    frog_tongue_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    ZRAW    n_fr_dv, 1
    ZSER    frog_tongue_serialize, n_fr_ser, 24
    lea     rdi, [rip + s16z_buf]
    mov     esi, 24
    call    frog_tongue_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    ZRAW    n_fr_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    frog_tongue_equals
    mov     edi, eax
    ZRAW    n_fr_deeq, 1
    mov     rdi, r13
    call    frog_tongue_clear
    Z1      frog_tongue_get_cooldown, n_fr_clr, 0
    Z1      frog_tongue_has_target, n_fr_clr, 0
.Lfr_skip_cr:

# ============================== wolf_shake ==============================
    call    wolf_shake_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    ZRAW    n_ws_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lws_skip_cr
    Z1      wolf_shake_is_wet, n_ws_z, 0
    Z1      wolf_shake_get_timer, n_ws_z, 0
    Z2      wolf_shake_set_wet, 2, n_ws_sw2, 0
    Z2      wolf_shake_set_wet, 1, n_ws_sw1, 1
    Z1      wolf_shake_is_wet, n_ws_w1, 1
    Z2      wolf_shake_set_wet, 1, n_ws_sw1b, 0
    Z1      wolf_shake_shake, n_ws_sh, 1
    Z1      wolf_shake_is_wet, n_ws_w0, 0
    Z1      wolf_shake_get_timer, n_ws_t40, 40
    Z1      wolf_shake_shake, n_ws_sh0, 0
    mov     r14d, 39
.Lws_l1:
    mov     rdi, r13
    call    wolf_shake_tick
    dec     r14d
    jnz     .Lws_l1
    Z1      wolf_shake_get_timer, n_ws_t1, 1
    Z1      wolf_shake_tick, n_ws_tk, 1
    Z1      wolf_shake_get_timer, n_ws_t0, 0
    Z1      wolf_shake_tick, n_ws_tkz, 0
    Z1      wolf_shake_reset, n_ws_rs, 1
    Z1N     wolf_shake_is_wet, n_ws_gn, -1
    Z1N     wolf_shake_get_timer, n_ws_gn, -1
    Z2N     wolf_shake_set_wet, 1, n_ws_swn, 0
    Z1N     wolf_shake_shake, n_ws_shn, 0
    Z1N     wolf_shake_tick, n_ws_tkn, -1
    Z1N     wolf_shake_reset, n_ws_rsn, 0

    Z2      wolf_shake_set_wet, 1, n_ws_sw1, 1
    Z1      wolf_shake_shake, n_ws_sh, 1
    mov     r14d, 5
.Lws_l2:
    mov     rdi, r13
    call    wolf_shake_tick
    dec     r14d
    jnz     .Lws_l2
    call    wolf_shake_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    wolf_shake_copy
    mov     edi, eax
    ZRAW    n_ws_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    wolf_shake_copy
    mov     edi, eax
    ZRAW    n_ws_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    wolf_shake_equals
    mov     edi, eax
    ZRAW    n_ws_eq, 1
    mov     rdi, rbx
    call    wolf_shake_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    wolf_shake_equals
    mov     edi, eax
    ZRAW    n_ws_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    wolf_shake_copy
    mov     edi, eax
    ZRAW    n_ws_cp2, 1

    ZSERN   wolf_shake_serialize, n_ws_sern, 0
    ZSERC   wolf_shake_serialize, n_ws_serc, 0
    ZSER    wolf_shake_serialize, n_ws_ser, 24
    ZWORD   n_ws_mg, 0, 0x31485357
    ZWORD   n_ws_sw, 4, 0
    ZWORD   n_ws_st, 8, 35
    ZWORD   n_ws_sr1, 12, 0
    ZWORD   n_ws_sr2, 16, 0
    ZWORD   n_ws_sr3, 20, 0
    mov     dword ptr [r13 + 0], 2
    ZSER    wolf_shake_serialize, n_ws_sb1, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 41
    ZSER    wolf_shake_serialize, n_ws_sb2, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 1
    ZSER    wolf_shake_serialize, n_ws_sb3, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 35
    lea     rdi, [rip + s16z_buf]
    mov     esi, 23
    call    wolf_shake_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    ZRAW    n_ws_den, 1
    mov     dword ptr [rip + s16z_buf], 0x31485358
    lea     rdi, [rip + s16z_buf]
    mov     esi, 24
    call    wolf_shake_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    ZRAW    n_ws_dem, 1
    mov     dword ptr [rip + s16z_buf + 4], 1
    mov     dword ptr [rip + s16z_buf + 8], 1
    lea     rdi, [rip + s16z_buf]
    mov     esi, 24
    call    wolf_shake_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    ZRAW    n_ws_dv, 1
    ZSER    wolf_shake_serialize, n_ws_ser, 24
    lea     rdi, [rip + s16z_buf]
    mov     esi, 24
    call    wolf_shake_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    ZRAW    n_ws_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    wolf_shake_equals
    mov     edi, eax
    ZRAW    n_ws_deeq, 1
    mov     rdi, r13
    call    wolf_shake_clear
    Z1      wolf_shake_is_wet, n_ws_clr, 0
    Z1      wolf_shake_get_timer, n_ws_clr, 0
.Lws_skip_cr:

# ============================== glow_squid_glow ==============================
    call    glow_squid_glow_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    ZRAW    n_gs_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lgs_skip_cr
    Z1      glow_squid_glow_get_glow_ticks, n_gs_z, 0
    Z1      glow_squid_glow_is_glowing, n_gs_z, 0
    Z1      glow_squid_glow_tick, n_gs_tkz, 0
    Z1      glow_squid_glow_start_glow, n_gs_st, 1
    Z1      glow_squid_glow_get_glow_ticks, n_gs_t100, 100
    Z1      glow_squid_glow_is_glowing, n_gs_ig, 1
    Z1      glow_squid_glow_start_glow, n_gs_st2, 0
    mov     r14d, 99
.Lgs_l1:
    mov     rdi, r13
    call    glow_squid_glow_tick
    dec     r14d
    jnz     .Lgs_l1
    Z1      glow_squid_glow_get_glow_ticks, n_gs_t1, 1
    Z1      glow_squid_glow_tick, n_gs_tk, 1
    Z1      glow_squid_glow_get_glow_ticks, n_gs_t0, 0
    Z1      glow_squid_glow_is_glowing, n_gs_ig0, 0
    Z1      glow_squid_glow_tick, n_gs_tkz, 0
    Z1      glow_squid_glow_reset, n_gs_rs, 1
    Z1N     glow_squid_glow_get_glow_ticks, n_gs_gn, -1
    Z1N     glow_squid_glow_is_glowing, n_gs_ign, 0
    Z1N     glow_squid_glow_start_glow, n_gs_stn, 0
    Z1N     glow_squid_glow_tick, n_gs_tkn, -1
    Z1N     glow_squid_glow_reset, n_gs_rsn, 0

    Z1      glow_squid_glow_start_glow, n_gs_st, 1
    mov     r14d, 50
.Lgs_l2:
    mov     rdi, r13
    call    glow_squid_glow_tick
    dec     r14d
    jnz     .Lgs_l2
    call    glow_squid_glow_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    glow_squid_glow_copy
    mov     edi, eax
    ZRAW    n_gs_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    glow_squid_glow_copy
    mov     edi, eax
    ZRAW    n_gs_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    glow_squid_glow_equals
    mov     edi, eax
    ZRAW    n_gs_eq, 1
    mov     rdi, rbx
    call    glow_squid_glow_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    glow_squid_glow_equals
    mov     edi, eax
    ZRAW    n_gs_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    glow_squid_glow_copy
    mov     edi, eax
    ZRAW    n_gs_cp2, 1

    ZSERN   glow_squid_glow_serialize, n_gs_sern, 0
    ZSERC   glow_squid_glow_serialize, n_gs_serc, 0
    ZSER    glow_squid_glow_serialize, n_gs_ser, 24
    ZWORD   n_gs_mg, 0, 0x31515347
    ZWORD   n_gs_stt, 4, 50
    ZWORD   n_gs_sr1, 8, 0
    ZWORD   n_gs_sr2, 12, 0
    ZWORD   n_gs_sr3, 16, 0
    ZWORD   n_gs_sr4, 20, 0
    mov     dword ptr [r13 + 0], 101
    ZSER    glow_squid_glow_serialize, n_gs_sb1, 0
    mov     dword ptr [r13 + 0], 50
    lea     rdi, [rip + s16z_buf]
    mov     esi, 23
    call    glow_squid_glow_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    ZRAW    n_gs_den, 1
    mov     dword ptr [rip + s16z_buf], 0x31515348
    lea     rdi, [rip + s16z_buf]
    mov     esi, 24
    call    glow_squid_glow_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    ZRAW    n_gs_dem, 1
    mov     dword ptr [rip + s16z_buf + 4], 101
    lea     rdi, [rip + s16z_buf]
    mov     esi, 24
    call    glow_squid_glow_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    ZRAW    n_gs_dv, 1
    ZSER    glow_squid_glow_serialize, n_gs_ser, 24
    lea     rdi, [rip + s16z_buf]
    mov     esi, 24
    call    glow_squid_glow_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    ZRAW    n_gs_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    glow_squid_glow_equals
    mov     edi, eax
    ZRAW    n_gs_deeq, 1
    mov     rdi, r13
    call    glow_squid_glow_clear
    Z1      glow_squid_glow_get_glow_ticks, n_gs_clr, 0
.Lgs_skip_cr:

# ============================== endermite_lifetime ==============================
    call    endermite_lifetime_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    ZRAW    n_em_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lem_skip_cr
    Z1      endermite_lifetime_get_age, n_em_z, 0
    Z1      endermite_lifetime_is_expired, n_em_ie0, 0
    Z1      endermite_lifetime_tick, n_em_tkz, 0
    Z1      endermite_lifetime_get_age, n_em_t1, 1
    mov     r14d, 2398
.Lem_l1:
    mov     rdi, r13
    call    endermite_lifetime_tick
    dec     r14d
    jnz     .Lem_l1
    Z1      endermite_lifetime_get_age, n_em_age2399, 2399
    Z1      endermite_lifetime_tick, n_em_tk, 1
    Z1      endermite_lifetime_get_age, n_em_age2400, 2400
    Z1      endermite_lifetime_is_expired, n_em_ie1, 1
    Z1      endermite_lifetime_tick, n_em_tkz2, 0
    Z1      endermite_lifetime_reset, n_em_rs, 1
    Z1      endermite_lifetime_get_age, n_em_age0, 0
    Z1N     endermite_lifetime_get_age, n_em_gn, -1
    Z1N     endermite_lifetime_is_expired, n_em_ien, 0
    Z1N     endermite_lifetime_tick, n_em_tkn, -1
    Z1N     endermite_lifetime_reset, n_em_rsn, 0

    call    endermite_lifetime_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    endermite_lifetime_copy
    mov     edi, eax
    ZRAW    n_em_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    endermite_lifetime_copy
    mov     edi, eax
    ZRAW    n_em_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    endermite_lifetime_equals
    mov     edi, eax
    ZRAW    n_em_eq, 1
    mov     rdi, rbx
    call    endermite_lifetime_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    endermite_lifetime_equals
    mov     edi, eax
    ZRAW    n_em_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    endermite_lifetime_copy
    mov     edi, eax
    ZRAW    n_em_cp2, 1

    mov     r14d, 100
.Lem_l2:
    mov     rdi, r13
    call    endermite_lifetime_tick
    dec     r14d
    jnz     .Lem_l2
    ZSERN   endermite_lifetime_serialize, n_em_sern, 0
    ZSERC   endermite_lifetime_serialize, n_em_serc, 0
    ZSER    endermite_lifetime_serialize, n_em_ser, 24
    ZWORD   n_em_mg, 0, 0x31544D45
    ZWORD   n_em_sa, 4, 100
    ZWORD   n_em_sr1, 8, 0
    ZWORD   n_em_sr2, 12, 0
    ZWORD   n_em_sr3, 16, 0
    ZWORD   n_em_sr4, 20, 0
    mov     dword ptr [r13 + 0], 2401
    ZSER    endermite_lifetime_serialize, n_em_sb1, 0
    mov     dword ptr [r13 + 0], 100
    lea     rdi, [rip + s16z_buf]
    mov     esi, 23
    call    endermite_lifetime_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    ZRAW    n_em_den, 1
    mov     dword ptr [rip + s16z_buf], 0x31544D46
    lea     rdi, [rip + s16z_buf]
    mov     esi, 24
    call    endermite_lifetime_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    ZRAW    n_em_dem, 1
    mov     dword ptr [rip + s16z_buf + 4], 2401
    lea     rdi, [rip + s16z_buf]
    mov     esi, 24
    call    endermite_lifetime_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    ZRAW    n_em_dv, 1
    ZSER    endermite_lifetime_serialize, n_em_ser, 24
    lea     rdi, [rip + s16z_buf]
    mov     esi, 24
    call    endermite_lifetime_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    ZRAW    n_em_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    endermite_lifetime_equals
    mov     edi, eax
    ZRAW    n_em_deeq, 1
    mov     rdi, r13
    call    endermite_lifetime_clear
    Z1      endermite_lifetime_get_age, n_em_clr, 0
.Lem_skip_cr:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
