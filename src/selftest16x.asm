.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 16 batch X selftests:
#   snow_golem_melt, iron_golem_heal, armadillo_roll, camel_sit
# ---------------------------------------------------------------------------

.macro X1 fn, lbl, val
    mov     rdi, r13
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro X2 fn, arg, lbl, val
    mov     rdi, r13
    mov     esi, \arg
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro X1N fn, lbl, val
    xor     edi, edi
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro X2N fn, arg, lbl, val
    xor     edi, edi
    mov     esi, \arg
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro XRAW lbl, val
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro XSER fn, lbl, val
    mov     rdi, r13
    lea     rsi, [rip + s16x_buf]
    mov     edx, 24
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro XSERN fn, lbl, val
    xor     edi, edi
    lea     rsi, [rip + s16x_buf]
    mov     edx, 24
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro XSERC fn, lbl, val
    mov     rdi, r13
    lea     rsi, [rip + s16x_buf]
    mov     edx, 23
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro XWORD lbl, off, val
    mov     eax, dword ptr [rip + s16x_buf + \off]
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.section .bss
.align 16
s16x_buf:  .skip 64

.section .rodata
# snow_golem_melt
n_sg_cre:   .asciz "snow.create.nonnull"
n_sg_z:     .asciz "snow.create.zero"
n_sg_tk0:   .asciz "snow.tick.idle0"
n_sg_sw101: .asciz "snow.set_warmth.101_0"
n_sg_sw3:   .asciz "snow.set_warmth.3_1"
n_sg_tk1:   .asciz "snow.tick3to2_0"
n_sg_w2:    .asciz "snow.tick.warmth2"
n_sg_tk2:   .asciz "snow.tick2to1_0"
n_sg_w1:    .asciz "snow.tick.warmth1"
n_sg_melt:  .asciz "snow.tick1to0_melts1"
n_sg_w0:    .asciz "snow.melt.warmth0"
n_sg_m1:    .asciz "snow.melt.is_melted1"
n_sg_tkm:   .asciz "snow.tick.melted0"
n_sg_rs:    .asciz "snow.reset.1"
n_sg_rs0:   .asciz "snow.reset.zero"
n_sg_gn:    .asciz "snow.null.get_m1"
n_sg_swn:   .asciz "snow.null.set_warmth0"
n_sg_tkn:   .asciz "snow.null.tick_m1"
n_sg_rsn:   .asciz "snow.null.reset0"
n_sg_cpn:   .asciz "snow.copy.null0"
n_sg_cp:    .asciz "snow.copy.1"
n_sg_eq:    .asciz "snow.copy.equals1"
n_sg_eq0:   .asciz "snow.mutated.equals0"
n_sg_cp2:   .asciz "snow.copy.restore1"
n_sg_sern:  .asciz "snow.ser.null0"
n_sg_serc:  .asciz "snow.ser.cap23_0"
n_sg_ser:   .asciz "snow.ser.len24"
n_sg_mg:    .asciz "snow.ser.magic"
n_sg_sw:    .asciz "snow.ser.warm5"
n_sg_sm:    .asciz "snow.ser.melted0"
n_sg_sr1:   .asciz "snow.ser.res12_0"
n_sg_sr2:   .asciz "snow.ser.res16_0"
n_sg_sr3:   .asciz "snow.ser.res20_0"
n_sg_sb1:   .asciz "snow.ser.warm101_0"
n_sg_sb2:   .asciz "snow.ser.melted2_0"
n_sg_sb3:   .asciz "snow.ser.melted_warm1_0"
n_sg_den:   .asciz "snow.deser.len23_0"
n_sg_dem:   .asciz "snow.deser.magic0"
n_sg_dv:    .asciz "snow.deser.melted_warm1_0"
n_sg_de:    .asciz "snow.deser.ok"
n_sg_deeq:  .asciz "snow.deser.equals1"
n_sg_clr:   .asciz "snow.clear.zero"

# iron_golem_heal
n_ig_cre:   .asciz "golem.create.nonnull"
n_ig_h100:  .asciz "golem.create.health100"
n_ig_c0:    .asciz "golem.create.crack0"
n_ig_d0:    .asciz "golem.create.dead0"
n_ig_dm0:   .asciz "golem.damage.0_0"
n_ig_dm101: .asciz "golem.damage.101_0"
n_ig_dm1:   .asciz "golem.damage.1_1"
n_ig_h99:   .asciz "golem.damage.health99"
n_ig_c1:    .asciz "golem.damage.crack1"
n_ig_dm25:  .asciz "golem.damage.25_1"
n_ig_h74:   .asciz "golem.damage.health74"
n_ig_c2:    .asciz "golem.damage.crack2"
n_ig_dm25b: .asciz "golem.damage.25again_1"
n_ig_h49:   .asciz "golem.damage.health49"
n_ig_c3:    .asciz "golem.damage.crack3"
n_ig_dm50:  .asciz "golem.damage.50_1"
n_ig_h0:    .asciz "golem.damage.health0"
n_ig_dead1: .asciz "golem.damage.dead1"
n_ig_rp0:   .asciz "golem.repair.0_0"
n_ig_rp101: .asciz "golem.repair.101_0"
n_ig_rp50:  .asciz "golem.repair.50_1"
n_ig_h50:   .asciz "golem.repair.health50"
n_ig_hc2:   .asciz "golem.repair.crack2"
n_ig_dead0: .asciz "golem.repair.dead0"
n_ig_rp51:  .asciz "golem.repair.51_1"
n_ig_h100b: .asciz "golem.repair.health100"
n_ig_hc0:   .asciz "golem.repair.crack0"
n_ig_rs:    .asciz "golem.reset.1"
n_ig_gn:    .asciz "golem.null.get_m1"
n_ig_dn:    .asciz "golem.null.dead0"
n_ig_dmn:   .asciz "golem.null.damage0"
n_ig_rpn:   .asciz "golem.null.repair0"
n_ig_rsn:   .asciz "golem.null.reset0"
n_ig_cpn:   .asciz "golem.copy.null0"
n_ig_cp:    .asciz "golem.copy.1"
n_ig_eq:    .asciz "golem.copy.equals1"
n_ig_eq0:   .asciz "golem.mutated.equals0"
n_ig_cp2:   .asciz "golem.copy.restore1"
n_ig_sern:  .asciz "golem.ser.null0"
n_ig_serc:  .asciz "golem.ser.cap23_0"
n_ig_ser:   .asciz "golem.ser.len24"
n_ig_mg:    .asciz "golem.ser.magic"
n_ig_sh:    .asciz "golem.ser.health60"
n_ig_sr1:   .asciz "golem.ser.res8_0"
n_ig_sr2:   .asciz "golem.ser.res12_0"
n_ig_sr3:   .asciz "golem.ser.res16_0"
n_ig_sr4:   .asciz "golem.ser.res20_0"
n_ig_sb1:   .asciz "golem.ser.health101_0"
n_ig_den:   .asciz "golem.deser.len23_0"
n_ig_dem:   .asciz "golem.deser.magic0"
n_ig_dv:    .asciz "golem.deser.health101_0"
n_ig_de:    .asciz "golem.deser.ok"
n_ig_deeq:  .asciz "golem.deser.equals1"
n_ig_clr:   .asciz "golem.clear.zero"

# armadillo_roll
n_ar_cre:   .asciz "armadillo.create.nonnull"
n_ar_z:     .asciz "armadillo.create.zero"
n_ar_tk0:   .asciz "armadillo.tick.idle0"
n_ar_un0:   .asciz "armadillo.uncurl.idle0"
n_ar_cu:    .asciz "armadillo.curl.1"
n_ar_cu2:   .asciz "armadillo.curl.again0"
n_ar_cu1:   .asciz "armadillo.curl.curled1"
n_ar_t200:  .asciz "armadillo.curl.timer200"
n_ar_un:    .asciz "armadillo.uncurl.1"
n_ar_cu0:   .asciz "armadillo.uncurl.state0"
n_ar_t0:    .asciz "armadillo.uncurl.timer0"
n_ar_t1:    .asciz "armadillo.tick199.timer1"
n_ar_t199:  .asciz "armadillo.tick199.last0"
n_ar_t200b: .asciz "armadillo.tick200.expire1"
n_ar_st0:   .asciz "armadillo.tick200.state0"
n_ar_t0b:   .asciz "armadillo.tick200.timer0"
n_ar_tkz:   .asciz "armadillo.tick.idle_again0"
n_ar_rs:    .asciz "armadillo.reset.1"
n_ar_gn:    .asciz "armadillo.null.get_m1"
n_ar_cun:   .asciz "armadillo.null.curl0"
n_ar_unn:   .asciz "armadillo.null.uncurl0"
n_ar_tkn:   .asciz "armadillo.null.tick_m1"
n_ar_rsn:   .asciz "armadillo.null.reset0"
n_ar_cpn:   .asciz "armadillo.copy.null0"
n_ar_cp:    .asciz "armadillo.copy.1"
n_ar_eq:    .asciz "armadillo.copy.equals1"
n_ar_eq0:   .asciz "armadillo.mutated.equals0"
n_ar_cp2:   .asciz "armadillo.copy.restore1"
n_ar_sern:  .asciz "armadillo.ser.null0"
n_ar_serc:  .asciz "armadillo.ser.cap23_0"
n_ar_ser:   .asciz "armadillo.ser.len24"
n_ar_mg:    .asciz "armadillo.ser.magic"
n_ar_ss:    .asciz "armadillo.ser.state1"
n_ar_st:    .asciz "armadillo.ser.timer195"
n_ar_sr1:   .asciz "armadillo.ser.res12_0"
n_ar_sr2:   .asciz "armadillo.ser.res16_0"
n_ar_sr3:   .asciz "armadillo.ser.res20_0"
n_ar_sb1:   .asciz "armadillo.ser.state2_0"
n_ar_sb2:   .asciz "armadillo.ser.timer201_0"
n_ar_sb3:   .asciz "armadillo.ser.idle_timer1_0"
n_ar_sb4:   .asciz "armadillo.ser.curled_timer0_0"
n_ar_den:   .asciz "armadillo.deser.len23_0"
n_ar_dem:   .asciz "armadillo.deser.magic0"
n_ar_dv:    .asciz "armadillo.deser.idle_timer1_0"
n_ar_de:    .asciz "armadillo.deser.ok"
n_ar_deeq:  .asciz "armadillo.deser.equals1"
n_ar_clr:   .asciz "armadillo.clear.zero"

# camel_sit
n_ca_cre:   .asciz "camel.create.nonnull"
n_ca_z:     .asciz "camel.create.zero"
n_ca_cm1:   .asciz "camel.create.can_move1"
n_ca_si:    .asciz "camel.sit.1"
n_ca_si1:   .asciz "camel.sit.sitting1"
n_ca_cm0:   .asciz "camel.sit.can_move0"
n_ca_si2:   .asciz "camel.sit.again0"
n_ca_st:    .asciz "camel.stand.1"
n_ca_sit0:  .asciz "camel.stand.sitting0"
n_ca_t40:   .asciz "camel.stand.timer40"
n_ca_cm0b:  .asciz "camel.stand.can_move0"
n_ca_st2:   .asciz "camel.stand.again0"
n_ca_t1:    .asciz "camel.tick39.timer1"
n_ca_l39:   .asciz "camel.tick39.last0"
n_ca_tk40:  .asciz "camel.tick40.ready1"
n_ca_t0:    .asciz "camel.tick40.timer0"
n_ca_cm1b:  .asciz "camel.tick40.can_move1"
n_ca_tk0:   .asciz "camel.tick.idle0"
n_ca_rs:    .asciz "camel.reset.1"
n_ca_gn:    .asciz "camel.null.get_m1"
n_ca_cmn:   .asciz "camel.null.can_move0"
n_ca_sin:   .asciz "camel.null.sit0"
n_ca_stn:   .asciz "camel.null.stand0"
n_ca_tkn:   .asciz "camel.null.tick_m1"
n_ca_rsn:   .asciz "camel.null.reset0"
n_ca_cpn:   .asciz "camel.copy.null0"
n_ca_cp:    .asciz "camel.copy.1"
n_ca_eq:    .asciz "camel.copy.equals1"
n_ca_eq0:   .asciz "camel.mutated.equals0"
n_ca_cp2:   .asciz "camel.copy.restore1"
n_ca_sern:  .asciz "camel.ser.null0"
n_ca_serc:  .asciz "camel.ser.cap23_0"
n_ca_ser:   .asciz "camel.ser.len24"
n_ca_mg:    .asciz "camel.ser.magic"
n_ca_ss:    .asciz "camel.ser.sitting0"
n_ca_ser_st: .asciz "camel.ser.timer35"
n_ca_sr1:   .asciz "camel.ser.res12_0"
n_ca_sr2:   .asciz "camel.ser.res16_0"
n_ca_sr3:   .asciz "camel.ser.res20_0"
n_ca_sb1:   .asciz "camel.ser.sitting2_0"
n_ca_sb2:   .asciz "camel.ser.timer41_0"
n_ca_sb3:   .asciz "camel.ser.sitting_timer1_0"
n_ca_den:   .asciz "camel.deser.len23_0"
n_ca_dem:   .asciz "camel.deser.magic0"
n_ca_dv:    .asciz "camel.deser.sitting_timer1_0"
n_ca_de:    .asciz "camel.deser.ok"
n_ca_deeq:  .asciz "camel.deser.equals1"
n_ca_clr:   .asciz "camel.clear.zero"

.text
.global t16x_chk
.type t16x_chk, @function
t16x_chk:
    jmp     rt_check_eq

.global selftest16x_main
.type selftest16x_main, @function
selftest16x_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ============================== snow_golem_melt ==============================
    call    snow_golem_melt_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    n_sg_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lsg_skip_cr
    X1      snow_golem_melt_get_warmth, n_sg_z, 0
    X1      snow_golem_melt_is_melted, n_sg_z, 0
    X1      snow_golem_melt_tick, n_sg_tk0, 0
    X2      snow_golem_melt_set_warmth, 101, n_sg_sw101, 0
    X2      snow_golem_melt_set_warmth, 3, n_sg_sw3, 1
    X1      snow_golem_melt_tick, n_sg_tk1, 0
    X1      snow_golem_melt_get_warmth, n_sg_w2, 2
    X1      snow_golem_melt_tick, n_sg_tk2, 0
    X1      snow_golem_melt_get_warmth, n_sg_w1, 1
    X1      snow_golem_melt_tick, n_sg_melt, 1
    X1      snow_golem_melt_get_warmth, n_sg_w0, 0
    X1      snow_golem_melt_is_melted, n_sg_m1, 1
    X1      snow_golem_melt_tick, n_sg_tkm, 0
    X1      snow_golem_melt_reset, n_sg_rs, 1
    X1      snow_golem_melt_get_warmth, n_sg_rs0, 0
    X1      snow_golem_melt_is_melted, n_sg_rs0, 0
    X1N     snow_golem_melt_get_warmth, n_sg_gn, -1
    X1N     snow_golem_melt_is_melted, n_sg_gn, -1
    X2N     snow_golem_melt_set_warmth, 1, n_sg_swn, 0
    X1N     snow_golem_melt_tick, n_sg_tkn, -1
    X1N     snow_golem_melt_reset, n_sg_rsn, 0

    X2      snow_golem_melt_set_warmth, 5, n_sg_sw3, 1
    call    snow_golem_melt_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    snow_golem_melt_copy
    mov     edi, eax
    XRAW    n_sg_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    snow_golem_melt_copy
    mov     edi, eax
    XRAW    n_sg_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    snow_golem_melt_equals
    mov     edi, eax
    XRAW    n_sg_eq, 1
    mov     rdi, rbx
    call    snow_golem_melt_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    snow_golem_melt_equals
    mov     edi, eax
    XRAW    n_sg_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    snow_golem_melt_copy
    mov     edi, eax
    XRAW    n_sg_cp2, 1

    XSERN   snow_golem_melt_serialize, n_sg_sern, 0
    XSERC   snow_golem_melt_serialize, n_sg_serc, 0
    XSER    snow_golem_melt_serialize, n_sg_ser, 24
    XWORD   n_sg_mg, 0, 0x314F4E53
    XWORD   n_sg_sw, 4, 5
    XWORD   n_sg_sm, 8, 0
    XWORD   n_sg_sr1, 12, 0
    XWORD   n_sg_sr2, 16, 0
    XWORD   n_sg_sr3, 20, 0
    call    snow_golem_melt_create
    mov     r12, rax
    mov     rdi, r12
    mov     rsi, r13
    call    snow_golem_melt_copy
    mov     dword ptr [r12 + 0], 101
    mov     rdi, r12
    lea     rsi, [rip + s16x_buf]
    mov     edx, 24
    call    snow_golem_melt_serialize
    mov     edi, eax
    XRAW    n_sg_sb1, 0
    mov     rdi, r12
    mov     rsi, r13
    call    snow_golem_melt_copy
    mov     dword ptr [r12 + 4], 2
    mov     rdi, r12
    lea     rsi, [rip + s16x_buf]
    mov     edx, 24
    call    snow_golem_melt_serialize
    mov     edi, eax
    XRAW    n_sg_sb2, 0
    mov     rdi, r12
    mov     rsi, r13
    call    snow_golem_melt_copy
    mov     dword ptr [r12 + 0], 1
    mov     dword ptr [r12 + 4], 1
    mov     rdi, r12
    lea     rsi, [rip + s16x_buf]
    mov     edx, 24
    call    snow_golem_melt_serialize
    mov     edi, eax
    XRAW    n_sg_sb3, 0
    lea     rdi, [rip + s16x_buf]
    mov     esi, 23
    call    snow_golem_melt_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    XRAW    n_sg_den, 1
    mov     dword ptr [rip + s16x_buf], 0x314F4E54
    lea     rdi, [rip + s16x_buf]
    mov     esi, 24
    call    snow_golem_melt_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    XRAW    n_sg_dem, 1
    mov     dword ptr [rip + s16x_buf + 4], 1
    mov     dword ptr [rip + s16x_buf + 8], 1
    lea     rdi, [rip + s16x_buf]
    mov     esi, 24
    call    snow_golem_melt_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    XRAW    n_sg_dv, 1
    XSER    snow_golem_melt_serialize, n_sg_ser, 24
    lea     rdi, [rip + s16x_buf]
    mov     esi, 24
    call    snow_golem_melt_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    n_sg_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    snow_golem_melt_equals
    mov     edi, eax
    XRAW    n_sg_deeq, 1
    mov     rdi, r13
    call    snow_golem_melt_clear
    X1      snow_golem_melt_get_warmth, n_sg_clr, 0
    X1      snow_golem_melt_is_melted, n_sg_clr, 0
.Lsg_skip_cr:

# ============================== iron_golem_heal ==============================
    call    iron_golem_heal_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    n_ig_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lig_skip_cr
    X1      iron_golem_heal_get_health, n_ig_h100, 100
    X1      iron_golem_heal_get_crackiness, n_ig_c0, 0
    X1      iron_golem_heal_is_dead, n_ig_d0, 0
    X2      iron_golem_heal_damage, 0, n_ig_dm0, 0
    X2      iron_golem_heal_damage, 101, n_ig_dm101, 0
    X2      iron_golem_heal_damage, 1, n_ig_dm1, 1
    X1      iron_golem_heal_get_health, n_ig_h99, 99
    X1      iron_golem_heal_get_crackiness, n_ig_c1, 1
    X2      iron_golem_heal_damage, 25, n_ig_dm25, 1
    X1      iron_golem_heal_get_health, n_ig_h74, 74
    X1      iron_golem_heal_get_crackiness, n_ig_c2, 2
    X2      iron_golem_heal_damage, 25, n_ig_dm25b, 1
    X1      iron_golem_heal_get_health, n_ig_h49, 49
    X1      iron_golem_heal_get_crackiness, n_ig_c3, 3
    X2      iron_golem_heal_damage, 50, n_ig_dm50, 1
    X1      iron_golem_heal_get_health, n_ig_h0, 0
    X1      iron_golem_heal_is_dead, n_ig_dead1, 1
    X2      iron_golem_heal_repair, 0, n_ig_rp0, 0
    X2      iron_golem_heal_repair, 101, n_ig_rp101, 0
    X2      iron_golem_heal_repair, 50, n_ig_rp50, 1
    X1      iron_golem_heal_get_health, n_ig_h50, 50
    X1      iron_golem_heal_get_crackiness, n_ig_hc2, 2
    X1      iron_golem_heal_is_dead, n_ig_dead0, 0
    X2      iron_golem_heal_repair, 51, n_ig_rp51, 1
    X1      iron_golem_heal_get_health, n_ig_h100b, 100
    X1      iron_golem_heal_get_crackiness, n_ig_hc0, 0
    X1      iron_golem_heal_reset, n_ig_rs, 1
    X1      iron_golem_heal_get_health, n_ig_h100, 100
    X1N     iron_golem_heal_get_health, n_ig_gn, -1
    X1N     iron_golem_heal_get_crackiness, n_ig_gn, -1
    X1N     iron_golem_heal_is_dead, n_ig_dn, 0
    X2N     iron_golem_heal_damage, 1, n_ig_dmn, 0
    X2N     iron_golem_heal_repair, 1, n_ig_rpn, 0
    X1N     iron_golem_heal_reset, n_ig_rsn, 0

    X2      iron_golem_heal_damage, 40, n_ig_dm50, 1
    call    iron_golem_heal_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    iron_golem_heal_copy
    mov     edi, eax
    XRAW    n_ig_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    iron_golem_heal_copy
    mov     edi, eax
    XRAW    n_ig_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    iron_golem_heal_equals
    mov     edi, eax
    XRAW    n_ig_eq, 1
    mov     rdi, rbx
    mov     esi, 1
    call    iron_golem_heal_damage
    mov     rdi, rbx
    mov     rsi, r13
    call    iron_golem_heal_equals
    mov     edi, eax
    XRAW    n_ig_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    iron_golem_heal_copy
    mov     edi, eax
    XRAW    n_ig_cp2, 1

    XSERN   iron_golem_heal_serialize, n_ig_sern, 0
    XSERC   iron_golem_heal_serialize, n_ig_serc, 0
    XSER    iron_golem_heal_serialize, n_ig_ser, 24
    XWORD   n_ig_mg, 0, 0x314C4749
    XWORD   n_ig_sh, 4, 60
    XWORD   n_ig_sr1, 8, 0
    XWORD   n_ig_sr2, 12, 0
    XWORD   n_ig_sr3, 16, 0
    XWORD   n_ig_sr4, 20, 0
    mov     edi, 1
    call    iron_golem_heal_create
    mov     r12, rax
    mov     dword ptr [r12 + 0], 101
    mov     rdi, r12
    lea     rsi, [rip + s16x_buf]
    mov     edx, 24
    call    iron_golem_heal_serialize
    mov     edi, eax
    XRAW    n_ig_sb1, 0
    lea     rdi, [rip + s16x_buf]
    mov     esi, 23
    call    iron_golem_heal_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    XRAW    n_ig_den, 1
    mov     dword ptr [rip + s16x_buf], 0x314C474A
    lea     rdi, [rip + s16x_buf]
    mov     esi, 24
    call    iron_golem_heal_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    XRAW    n_ig_dem, 1
    mov     dword ptr [rip + s16x_buf + 4], 101
    lea     rdi, [rip + s16x_buf]
    mov     esi, 24
    call    iron_golem_heal_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    XRAW    n_ig_dv, 1
    XSER    iron_golem_heal_serialize, n_ig_ser, 24
    lea     rdi, [rip + s16x_buf]
    mov     esi, 24
    call    iron_golem_heal_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    n_ig_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    iron_golem_heal_equals
    mov     edi, eax
    XRAW    n_ig_deeq, 1
    mov     rdi, r13
    call    iron_golem_heal_clear
    X1      iron_golem_heal_get_health, n_ig_clr, 0
    X1      iron_golem_heal_get_crackiness, n_ig_clr, 3
.Lig_skip_cr:

# ============================== armadillo_roll ==============================
    call    armadillo_roll_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    n_ar_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lar_skip_cr
    X1      armadillo_roll_is_curled, n_ar_z, 0
    X1      armadillo_roll_get_timer, n_ar_z, 0
    X1      armadillo_roll_tick, n_ar_tk0, 0
    X1      armadillo_roll_uncurl, n_ar_un0, 0
    X1      armadillo_roll_curl, n_ar_cu, 1
    X1      armadillo_roll_curl, n_ar_cu2, 0
    X1      armadillo_roll_is_curled, n_ar_cu1, 1
    X1      armadillo_roll_get_timer, n_ar_t200, 200
    X1      armadillo_roll_uncurl, n_ar_un, 1
    X1      armadillo_roll_is_curled, n_ar_cu0, 0
    X1      armadillo_roll_get_timer, n_ar_t0, 0
    X1      armadillo_roll_curl, n_ar_cu, 1
    mov     r14d, 199
.Lar_l1:
    mov     rdi, r13
    call    armadillo_roll_tick
    dec     r14d
    jnz     .Lar_l1
    X1      armadillo_roll_get_timer, n_ar_t1, 1
    X1      armadillo_roll_tick, n_ar_t200b, 1
    X1      armadillo_roll_is_curled, n_ar_st0, 0
    X1      armadillo_roll_get_timer, n_ar_t0b, 0
    X1      armadillo_roll_tick, n_ar_tkz, 0
    X1      armadillo_roll_reset, n_ar_rs, 1
    X1N     armadillo_roll_is_curled, n_ar_gn, -1
    X1N     armadillo_roll_get_timer, n_ar_gn, -1
    X1N     armadillo_roll_curl, n_ar_cun, 0
    X1N     armadillo_roll_uncurl, n_ar_unn, 0
    X1N     armadillo_roll_tick, n_ar_tkn, -1
    X1N     armadillo_roll_reset, n_ar_rsn, 0

    X1      armadillo_roll_curl, n_ar_cu, 1
    mov     r14d, 5
.Lar_l2:
    mov     rdi, r13
    call    armadillo_roll_tick
    dec     r14d
    jnz     .Lar_l2
    call    armadillo_roll_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    armadillo_roll_copy
    mov     edi, eax
    XRAW    n_ar_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    armadillo_roll_copy
    mov     edi, eax
    XRAW    n_ar_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    armadillo_roll_equals
    mov     edi, eax
    XRAW    n_ar_eq, 1
    mov     rdi, rbx
    call    armadillo_roll_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    armadillo_roll_equals
    mov     edi, eax
    XRAW    n_ar_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    armadillo_roll_copy
    mov     edi, eax
    XRAW    n_ar_cp2, 1

    XSERN   armadillo_roll_serialize, n_ar_sern, 0
    XSERC   armadillo_roll_serialize, n_ar_serc, 0
    XSER    armadillo_roll_serialize, n_ar_ser, 24
    XWORD   n_ar_mg, 0, 0x314D5241
    XWORD   n_ar_ss, 4, 1
    XWORD   n_ar_st, 8, 195
    XWORD   n_ar_sr1, 12, 0
    XWORD   n_ar_sr2, 16, 0
    XWORD   n_ar_sr3, 20, 0
    call    armadillo_roll_create
    mov     r12, rax
    mov     rdi, r12
    mov     rsi, r13
    call    armadillo_roll_copy
    mov     dword ptr [r12 + 0], 2
    mov     rdi, r12
    lea     rsi, [rip + s16x_buf]
    mov     edx, 24
    call    armadillo_roll_serialize
    mov     edi, eax
    XRAW    n_ar_sb1, 0
    mov     rdi, r12
    mov     rsi, r13
    call    armadillo_roll_copy
    mov     dword ptr [r12 + 4], 201
    mov     rdi, r12
    lea     rsi, [rip + s16x_buf]
    mov     edx, 24
    call    armadillo_roll_serialize
    mov     edi, eax
    XRAW    n_ar_sb2, 0
    mov     rdi, r12
    mov     rsi, r13
    call    armadillo_roll_copy
    mov     dword ptr [r12 + 0], 0
    mov     dword ptr [r12 + 4], 1
    mov     rdi, r12
    lea     rsi, [rip + s16x_buf]
    mov     edx, 24
    call    armadillo_roll_serialize
    mov     edi, eax
    XRAW    n_ar_sb3, 0
    mov     rdi, r12
    mov     rsi, r13
    call    armadillo_roll_copy
    mov     dword ptr [r12 + 4], 0
    mov     rdi, r12
    lea     rsi, [rip + s16x_buf]
    mov     edx, 24
    call    armadillo_roll_serialize
    mov     edi, eax
    XRAW    n_ar_sb4, 0
    lea     rdi, [rip + s16x_buf]
    mov     esi, 23
    call    armadillo_roll_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    XRAW    n_ar_den, 1
    mov     dword ptr [rip + s16x_buf], 0x314D5242
    lea     rdi, [rip + s16x_buf]
    mov     esi, 24
    call    armadillo_roll_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    XRAW    n_ar_dem, 1
    mov     dword ptr [rip + s16x_buf + 4], 0
    mov     dword ptr [rip + s16x_buf + 8], 1
    lea     rdi, [rip + s16x_buf]
    mov     esi, 24
    call    armadillo_roll_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    XRAW    n_ar_dv, 1
    XSER    armadillo_roll_serialize, n_ar_ser, 24
    lea     rdi, [rip + s16x_buf]
    mov     esi, 24
    call    armadillo_roll_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    n_ar_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    armadillo_roll_equals
    mov     edi, eax
    XRAW    n_ar_deeq, 1
    mov     rdi, r13
    call    armadillo_roll_clear
    X1      armadillo_roll_is_curled, n_ar_clr, 0
    X1      armadillo_roll_get_timer, n_ar_clr, 0
.Lar_skip_cr:

# ============================== camel_sit ==============================
    call    camel_sit_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    n_ca_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lca_skip_cr
    X1      camel_sit_is_sitting, n_ca_z, 0
    X1      camel_sit_get_stand_timer, n_ca_z, 0
    X1      camel_sit_can_move, n_ca_cm1, 1
    X1      camel_sit_sit, n_ca_si, 1
    X1      camel_sit_is_sitting, n_ca_si1, 1
    X1      camel_sit_can_move, n_ca_cm0, 0
    X1      camel_sit_sit, n_ca_si2, 0
    X1      camel_sit_stand, n_ca_st, 1
    X1      camel_sit_is_sitting, n_ca_sit0, 0
    X1      camel_sit_get_stand_timer, n_ca_t40, 40
    X1      camel_sit_can_move, n_ca_cm0b, 0
    X1      camel_sit_stand, n_ca_st2, 0
    mov     r14d, 39
.Lca_l1:
    mov     rdi, r13
    call    camel_sit_tick
    dec     r14d
    jnz     .Lca_l1
    X1      camel_sit_get_stand_timer, n_ca_t1, 1
    X1      camel_sit_tick, n_ca_tk40, 1
    X1      camel_sit_get_stand_timer, n_ca_t0, 0
    X1      camel_sit_can_move, n_ca_cm1b, 1
    X1      camel_sit_tick, n_ca_tk0, 0
    X1      camel_sit_reset, n_ca_rs, 1
    X1N     camel_sit_is_sitting, n_ca_gn, -1
    X1N     camel_sit_get_stand_timer, n_ca_gn, -1
    X1N     camel_sit_can_move, n_ca_cmn, 0
    X1N     camel_sit_sit, n_ca_sin, 0
    X1N     camel_sit_stand, n_ca_stn, 0
    X1N     camel_sit_tick, n_ca_tkn, -1
    X1N     camel_sit_reset, n_ca_rsn, 0

    X1      camel_sit_sit, n_ca_si, 1
    X1      camel_sit_stand, n_ca_st, 1
    mov     r14d, 5
.Lca_l2:
    mov     rdi, r13
    call    camel_sit_tick
    dec     r14d
    jnz     .Lca_l2
    call    camel_sit_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    camel_sit_copy
    mov     edi, eax
    XRAW    n_ca_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    camel_sit_copy
    mov     edi, eax
    XRAW    n_ca_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    camel_sit_equals
    mov     edi, eax
    XRAW    n_ca_eq, 1
    mov     rdi, rbx
    call    camel_sit_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    camel_sit_equals
    mov     edi, eax
    XRAW    n_ca_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    camel_sit_copy
    mov     edi, eax
    XRAW    n_ca_cp2, 1

    XSERN   camel_sit_serialize, n_ca_sern, 0
    XSERC   camel_sit_serialize, n_ca_serc, 0
    XSER    camel_sit_serialize, n_ca_ser, 24
    XWORD   n_ca_mg, 0, 0x314C4D43
    XWORD   n_ca_ss, 4, 0
    XWORD   n_ca_ser_st, 8, 35
    XWORD   n_ca_sr1, 12, 0
    XWORD   n_ca_sr2, 16, 0
    XWORD   n_ca_sr3, 20, 0
    call    camel_sit_create
    mov     r12, rax
    mov     dword ptr [r12 + 0], 2
    mov     rdi, r12
    lea     rsi, [rip + s16x_buf]
    mov     edx, 24
    call    camel_sit_serialize
    mov     edi, eax
    XRAW    n_ca_sb1, 0
    mov     rdi, r12
    mov     rsi, r13
    call    camel_sit_copy
    mov     dword ptr [r12 + 4], 41
    mov     rdi, r12
    lea     rsi, [rip + s16x_buf]
    mov     edx, 24
    call    camel_sit_serialize
    mov     edi, eax
    XRAW    n_ca_sb2, 0
    mov     rdi, r12
    mov     rsi, r13
    call    camel_sit_copy
    mov     dword ptr [r12 + 0], 1
    mov     dword ptr [r12 + 4], 1
    mov     rdi, r12
    lea     rsi, [rip + s16x_buf]
    mov     edx, 24
    call    camel_sit_serialize
    mov     edi, eax
    XRAW    n_ca_sb3, 0
    lea     rdi, [rip + s16x_buf]
    mov     esi, 23
    call    camel_sit_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    XRAW    n_ca_den, 1
    mov     dword ptr [rip + s16x_buf], 0x314C4D44
    lea     rdi, [rip + s16x_buf]
    mov     esi, 24
    call    camel_sit_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    XRAW    n_ca_dem, 1
    mov     dword ptr [rip + s16x_buf + 4], 1
    mov     dword ptr [rip + s16x_buf + 8], 1
    lea     rdi, [rip + s16x_buf]
    mov     esi, 24
    call    camel_sit_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    XRAW    n_ca_dv, 1
    XSER    camel_sit_serialize, n_ca_ser, 24
    lea     rdi, [rip + s16x_buf]
    mov     esi, 24
    call    camel_sit_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    n_ca_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    camel_sit_equals
    mov     edi, eax
    XRAW    n_ca_deeq, 1
    mov     rdi, r13
    call    camel_sit_clear
    X1      camel_sit_is_sitting, n_ca_clr, 0
    X1      camel_sit_get_stand_timer, n_ca_clr, 0
.Lca_skip_cr:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
