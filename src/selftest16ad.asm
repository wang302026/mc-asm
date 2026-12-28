.intel_syntax noprefix

# Slice 16 batch AD selftests: pillager_charge, tadpole_grow, ravager_roar, strider_cold

.macro D1 fn, lbl, val
    mov     rdi, r13
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro D2 fn, arg, lbl, val
    mov     rdi, r13
    mov     esi, \arg
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro D1N fn, lbl, val
    xor     edi, edi
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro D2N fn, arg, lbl, val
    xor     edi, edi
    mov     esi, \arg
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro DRAW lbl, val
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro DSER fn, lbl, val
    mov     rdi, r13
    lea     rsi, [rip + s16ad_buf]
    mov     edx, 24
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro DSERN fn, lbl, val
    xor     edi, edi
    lea     rsi, [rip + s16ad_buf]
    mov     edx, 24
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro DSERC fn, lbl, val
    mov     rdi, r13
    lea     rsi, [rip + s16ad_buf]
    mov     edx, 23
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro DWORD lbl, off, val
    mov     eax, dword ptr [rip + s16ad_buf + \off]
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.section .bss
.align 16
s16ad_buf:  .skip 64

.section .rodata
n_ad_cre:    .asciz "ad.create.nonnull"
n_ad_zero:   .asciz "ad.create.zero"
n_ad_clr:    .asciz "ad.clear.zero"
n_ad_gn:     .asciz "ad.null.get_m1"
n_ad_gn0:    .asciz "ad.null.bool0"
n_ad_actn:   .asciz "ad.null.act0"
n_ad_rsn:    .asciz "ad.null.reset0"
n_ad_cpn:    .asciz "ad.copy.null0"
n_ad_cp:     .asciz "ad.copy.1"
n_ad_eq:     .asciz "ad.copy.equals1"
n_ad_eq0:    .asciz "ad.mutated.equals0"
n_ad_cp2:    .asciz "ad.copy.restore1"
n_ad_sern:   .asciz "ad.ser.null0"
n_ad_serc:   .asciz "ad.ser.cap23_0"
n_ad_ser:    .asciz "ad.ser.len24"
n_ad_mg:     .asciz "ad.ser.magic"
n_ad_res12:  .asciz "ad.ser.res12_0"
n_ad_res16:  .asciz "ad.ser.res16_0"
n_ad_res20:  .asciz "ad.ser.res20_0"
n_ad_den:    .asciz "ad.deser.len23_0"
n_ad_dem:    .asciz "ad.deser.magic0"
n_ad_dv:     .asciz "ad.deser.badval0"
n_ad_de:     .asciz "ad.deser.ok"
n_ad_deeq:   .asciz "ad.deser.equals1"

n_pl_ch0:    .asciz "charge.charged0"
n_pl_st:     .asciz "charge.start1"
n_pl_c1:     .asciz "charge.charge1"
n_pl_c24:    .asciz "charge.charge24"
n_pl_done:   .asciz "charge.tick25_done1"
n_pl_c25:    .asciz "charge.charge25"
n_pl_ch1:    .asciz "charge.charged1"
n_pl_tk0:    .asciz "charge.full_tick0"
n_pl_st2:    .asciz "charge.start_full0"
n_pl_sg:     .asciz "charge.ser.charge25"
n_pl_sb:     .asciz "charge.ser.charge26_0"

n_td_cg1:    .asciz "tadpole.can_grow1"
n_td_age:    .asciz "tadpole.age24000"
n_td_done:   .asciz "tadpole.last_tick1"
n_td_cg0:    .asciz "tadpole.can_grow0"
n_td_tk0:    .asciz "tadpole.full_tick0"
n_td_sg:     .asciz "tadpole.ser.age24000"
n_td_sb:     .asciz "tadpole.ser.age24001_0"

n_rv_ca1:    .asciz "ravager.can_attack1"
n_rv_st:     .asciz "ravager.start1"
n_rv_roar40: .asciz "ravager.roar40"
n_rv_cd20:   .asciz "ravager.cooldown20"
n_rv_st2:    .asciz "ravager.start_again0"
n_rv_ca0:    .asciz "ravager.can_attack0"
n_rv_r1:     .asciz "ravager.after39.roar1"
n_rv_ca0b:   .asciz "ravager.after39.can_attack0"
n_rv_done:   .asciz "ravager.40th_tick1"
n_rv_r0:     .asciz "ravager.roar0"
n_rv_ca1b:   .asciz "ravager.can_attack_restored1"
n_rv_sr:     .asciz "ravager.ser.roar40"
n_rv_sc:     .asciz "ravager.ser.cooldown20"
n_rv_sb1:    .asciz "ravager.ser.roar41_0"
n_rv_sb2:    .asciz "ravager.ser.roar1_cd0_0"

n_st_c0:     .asciz "strider.cold0"
n_st_up0:    .asciz "strider.update_not_lava_1"
n_st_c1:     .asciz "strider.cold1"
n_st_sh20:   .asciz "strider.shiver20"
n_st_done:   .asciz "strider.20th_tick1"
n_st_shmax:  .asciz "strider.shiver_stays20"
n_st_tk0:    .asciz "strider.full_tick0"
n_st_up00:   .asciz "strider.update_same_0"
n_st_up1:    .asciz "strider.update_lava_1"
n_st_c0b:    .asciz "strider.cold0_again"
n_st_sh0:    .asciz "strider.shiver0_reset"
n_st_sg1:    .asciz "strider.ser.cold1"
n_st_sg2:    .asciz "strider.ser.shiver20"
n_st_sb1:    .asciz "strider.ser.cold2_0"
n_st_sb2:    .asciz "strider.ser.shiver21_0"
n_st_sb3:    .asciz "strider.ser.cold0_shiver1_0"

.text
.global selftest16ad_main
.type selftest16ad_main, @function
selftest16ad_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ------------------------------ pillager_charge ------------------------------
    call    pillager_charge_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    DRAW    n_ad_cre, 1
    test    r13, r13
    jz      .Lad_pl_skip
    D1      pillager_charge_get_charge, n_ad_zero, 0
    D1      pillager_charge_is_charged, n_pl_ch0, 0
    D1      pillager_charge_tick, n_ad_zero, 0
    D1      pillager_charge_start, n_pl_st, 1
    D1      pillager_charge_get_charge, n_pl_c1, 1
    mov     r14d, 23
.Lad_pl_l1:
    mov     rdi, r13
    call    pillager_charge_tick
    dec     r14d
    jnz     .Lad_pl_l1
    D1      pillager_charge_get_charge, n_pl_c24, 24
    D1      pillager_charge_tick, n_pl_done, 1
    D1      pillager_charge_get_charge, n_pl_c25, 25
    D1      pillager_charge_is_charged, n_pl_ch1, 1
    D1      pillager_charge_tick, n_pl_tk0, 0
    D1      pillager_charge_start, n_pl_st2, 0
    D1N     pillager_charge_get_charge, n_ad_gn, -1
    D1N     pillager_charge_is_charged, n_ad_gn0, 0
    D1N     pillager_charge_start, n_ad_actn, -1
    D1N     pillager_charge_tick, n_ad_actn, -1
    D1N     pillager_charge_reset, n_ad_rsn, 0
    call    pillager_charge_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    pillager_charge_copy
    mov     edi, eax
    DRAW    n_ad_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    pillager_charge_copy
    mov     edi, eax
    DRAW    n_ad_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    pillager_charge_equals
    mov     edi, eax
    DRAW    n_ad_eq, 1
    mov     rdi, rbx
    call    pillager_charge_reset
    mov     rdi, rbx
    mov     rsi, r13
    call    pillager_charge_equals
    mov     edi, eax
    DRAW    n_ad_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    pillager_charge_copy
    mov     edi, eax
    DRAW    n_ad_cp2, 1
    DSERN   pillager_charge_serialize, n_ad_sern, 0
    DSERC   pillager_charge_serialize, n_ad_serc, 0
    DSER    pillager_charge_serialize, n_ad_ser, 24
    DWORD   n_ad_mg, 0, 0x31434C50
    DWORD   n_pl_sg, 4, 25
    DWORD   n_ad_res12, 12, 0
    DWORD   n_ad_res16, 16, 0
    DWORD   n_ad_res20, 20, 0
    mov     dword ptr [r13 + 0], 26
    DSER    pillager_charge_serialize, n_pl_sb, 0
    mov     dword ptr [r13 + 0], 25
    lea     rdi, [rip + s16ad_buf]
    mov     esi, 23
    call    pillager_charge_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    DRAW    n_ad_den, 1
    mov     dword ptr [rip + s16ad_buf], 0x31434C51
    lea     rdi, [rip + s16ad_buf]
    mov     esi, 24
    call    pillager_charge_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    DRAW    n_ad_dem, 1
    mov     dword ptr [rip + s16ad_buf + 4], 26
    lea     rdi, [rip + s16ad_buf]
    mov     esi, 24
    call    pillager_charge_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    DRAW    n_ad_dv, 1
    DSER    pillager_charge_serialize, n_ad_ser, 24
    lea     rdi, [rip + s16ad_buf]
    mov     esi, 24
    call    pillager_charge_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    DRAW    n_ad_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    pillager_charge_equals
    mov     edi, eax
    DRAW    n_ad_deeq, 1
    mov     rdi, r13
    call    pillager_charge_clear
    D1      pillager_charge_get_charge, n_ad_clr, 0
.Lad_pl_skip:

# ------------------------------ tadpole_grow ------------------------------
    call    tadpole_grow_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    DRAW    n_ad_cre, 1
    test    r13, r13
    jz      .Lad_td_skip
    D1      tadpole_grow_get_age, n_ad_zero, 0
    D1      tadpole_grow_can_grow, n_td_cg1, 1
    mov     r14d, 23999
.Lad_td_l1:
    mov     rdi, r13
    call    tadpole_grow_tick
    dec     r14d
    jnz     .Lad_td_l1
    D1      tadpole_grow_tick, n_td_done, 1
    D1      tadpole_grow_get_age, n_td_age, 24000
    D1      tadpole_grow_can_grow, n_td_cg0, 0
    D1      tadpole_grow_tick, n_td_tk0, 0
    D1N     tadpole_grow_get_age, n_ad_gn, -1
    D1N     tadpole_grow_can_grow, n_ad_gn0, 0
    D1N     tadpole_grow_tick, n_ad_actn, -1
    D1N     tadpole_grow_reset, n_ad_rsn, 0
    call    tadpole_grow_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    tadpole_grow_copy
    mov     edi, eax
    DRAW    n_ad_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    tadpole_grow_copy
    mov     edi, eax
    DRAW    n_ad_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    tadpole_grow_equals
    mov     edi, eax
    DRAW    n_ad_eq, 1
    mov     rdi, rbx
    call    tadpole_grow_reset
    mov     rdi, rbx
    mov     rsi, r13
    call    tadpole_grow_equals
    mov     edi, eax
    DRAW    n_ad_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    tadpole_grow_copy
    mov     edi, eax
    DRAW    n_ad_cp2, 1
    DSERN   tadpole_grow_serialize, n_ad_sern, 0
    DSERC   tadpole_grow_serialize, n_ad_serc, 0
    DSER    tadpole_grow_serialize, n_ad_ser, 24
    DWORD   n_ad_mg, 0, 0x31504454
    DWORD   n_td_sg, 4, 24000
    DWORD   n_ad_res12, 12, 0
    DWORD   n_ad_res16, 16, 0
    DWORD   n_ad_res20, 20, 0
    mov     dword ptr [r13 + 0], 24001
    DSER    tadpole_grow_serialize, n_td_sb, 0
    mov     dword ptr [r13 + 0], 24000
    lea     rdi, [rip + s16ad_buf]
    mov     esi, 23
    call    tadpole_grow_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    DRAW    n_ad_den, 1
    mov     dword ptr [rip + s16ad_buf], 0x31504455
    lea     rdi, [rip + s16ad_buf]
    mov     esi, 24
    call    tadpole_grow_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    DRAW    n_ad_dem, 1
    mov     dword ptr [rip + s16ad_buf + 4], 24001
    lea     rdi, [rip + s16ad_buf]
    mov     esi, 24
    call    tadpole_grow_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    DRAW    n_ad_dv, 1
    DSER    tadpole_grow_serialize, n_ad_ser, 24
    lea     rdi, [rip + s16ad_buf]
    mov     esi, 24
    call    tadpole_grow_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    DRAW    n_ad_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    tadpole_grow_equals
    mov     edi, eax
    DRAW    n_ad_deeq, 1
    mov     rdi, r13
    call    tadpole_grow_clear
    D1      tadpole_grow_get_age, n_ad_clr, 0
.Lad_td_skip:

# ------------------------------ ravager_roar ------------------------------
    call    ravager_roar_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    DRAW    n_ad_cre, 1
    test    r13, r13
    jz      .Lad_rv_skip
    D1      ravager_roar_get_roar, n_ad_zero, 0
    D1      ravager_roar_get_cooldown, n_ad_zero, 0
    D1      ravager_roar_can_attack, n_rv_ca1, 1
    D1      ravager_roar_start, n_rv_st, 1
    D1      ravager_roar_get_roar, n_rv_roar40, 40
    D1      ravager_roar_get_cooldown, n_rv_cd20, 20
    D1      ravager_roar_start, n_rv_st2, 0
    D1      ravager_roar_can_attack, n_rv_ca0, 0
    mov     r14d, 39
.Lad_rv_l1:
    mov     rdi, r13
    call    ravager_roar_tick
    dec     r14d
    jnz     .Lad_rv_l1
    D1      ravager_roar_get_roar, n_rv_r1, 1
    D1      ravager_roar_get_cooldown, n_ad_zero, 0
    D1      ravager_roar_can_attack, n_rv_ca0b, 0
    D1      ravager_roar_tick, n_rv_done, 1
    D1      ravager_roar_get_roar, n_rv_r0, 0
    D1      ravager_roar_can_attack, n_rv_ca1b, 1
    D1N     ravager_roar_get_roar, n_ad_gn, -1
    D1N     ravager_roar_get_cooldown, n_ad_gn, -1
    D1N     ravager_roar_can_attack, n_ad_gn0, 0
    D1N     ravager_roar_start, n_ad_actn, 0
    D1N     ravager_roar_tick, n_ad_actn, -1
    D1N     ravager_roar_reset, n_ad_rsn, 0
    D1      ravager_roar_start, n_rv_st, 1
    call    ravager_roar_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    ravager_roar_copy
    mov     edi, eax
    DRAW    n_ad_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    ravager_roar_copy
    mov     edi, eax
    DRAW    n_ad_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    ravager_roar_equals
    mov     edi, eax
    DRAW    n_ad_eq, 1
    mov     rdi, rbx
    call    ravager_roar_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    ravager_roar_equals
    mov     edi, eax
    DRAW    n_ad_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    ravager_roar_copy
    mov     edi, eax
    DRAW    n_ad_cp2, 1
    DSERN   ravager_roar_serialize, n_ad_sern, 0
    DSERC   ravager_roar_serialize, n_ad_serc, 0
    DSER    ravager_roar_serialize, n_ad_ser, 24
    DWORD   n_ad_mg, 0, 0x31525652
    DWORD   n_rv_sr, 4, 40
    DWORD   n_rv_sc, 8, 20
    DWORD   n_ad_res12, 12, 0
    DWORD   n_ad_res16, 16, 0
    DWORD   n_ad_res20, 20, 0
    mov     dword ptr [r13 + 0], 41
    DSER    ravager_roar_serialize, n_rv_sb1, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 0
    DSER    ravager_roar_serialize, n_rv_sb2, 0
    mov     dword ptr [r13 + 0], 40
    mov     dword ptr [r13 + 4], 20
    lea     rdi, [rip + s16ad_buf]
    mov     esi, 23
    call    ravager_roar_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    DRAW    n_ad_den, 1
    mov     dword ptr [rip + s16ad_buf], 0x31525653
    lea     rdi, [rip + s16ad_buf]
    mov     esi, 24
    call    ravager_roar_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    DRAW    n_ad_dem, 1
    mov     dword ptr [rip + s16ad_buf + 4], 1
    mov     dword ptr [rip + s16ad_buf + 8], 0
    lea     rdi, [rip + s16ad_buf]
    mov     esi, 24
    call    ravager_roar_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    DRAW    n_ad_dv, 1
    DSER    ravager_roar_serialize, n_ad_ser, 24
    lea     rdi, [rip + s16ad_buf]
    mov     esi, 24
    call    ravager_roar_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    DRAW    n_ad_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    ravager_roar_equals
    mov     edi, eax
    DRAW    n_ad_deeq, 1
    mov     rdi, r13
    call    ravager_roar_clear
    D1      ravager_roar_get_roar, n_ad_clr, 0
    D1      ravager_roar_get_cooldown, n_ad_clr, 0
.Lad_rv_skip:

# ------------------------------ strider_cold ------------------------------
    call    strider_cold_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    DRAW    n_ad_cre, 1
    test    r13, r13
    jz      .Lad_st_skip
    D1      strider_cold_get_cold, n_st_c0, 0
    D1      strider_cold_get_shiver, n_ad_zero, 0
    D1      strider_cold_is_cold, n_st_c0, 0
    D1      strider_cold_tick, n_ad_zero, 0
    D2      strider_cold_update, 0, n_st_up0, 1
    D1      strider_cold_get_cold, n_st_c1, 1
    D1      strider_cold_is_cold, n_st_c1, 1
    mov     r14d, 19
.Lad_st_l1:
    mov     rdi, r13
    call    strider_cold_tick
    dec     r14d
    jnz     .Lad_st_l1
    D1      strider_cold_tick, n_st_done, 1
    D1      strider_cold_get_shiver, n_st_sh20, 20
    D1      strider_cold_get_shiver, n_st_shmax, 20
    D1      strider_cold_tick, n_st_tk0, 0
    D2      strider_cold_update, 0, n_st_up00, 0
    D2      strider_cold_update, 1, n_st_up1, 1
    D1      strider_cold_get_cold, n_st_c0b, 0
    D1      strider_cold_get_shiver, n_st_sh0, 0
    D1N     strider_cold_get_cold, n_ad_gn, -1
    D1N     strider_cold_get_shiver, n_ad_gn, -1
    D1N     strider_cold_is_cold, n_ad_gn0, 0
    D2N     strider_cold_update, 0, n_ad_actn, -1
    D1N     strider_cold_tick, n_ad_actn, -1
    D1N     strider_cold_reset, n_ad_rsn, 0
    D2      strider_cold_update, 0, n_st_up0, 1
    mov     r14d, 20
.Lad_st_l2:
    mov     rdi, r13
    call    strider_cold_tick
    dec     r14d
    jnz     .Lad_st_l2
    call    strider_cold_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    strider_cold_copy
    mov     edi, eax
    DRAW    n_ad_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    strider_cold_copy
    mov     edi, eax
    DRAW    n_ad_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    strider_cold_equals
    mov     edi, eax
    DRAW    n_ad_eq, 1
    mov     rdi, rbx
    mov     esi, 1
    call    strider_cold_update
    mov     rdi, rbx
    mov     rsi, r13
    call    strider_cold_equals
    mov     edi, eax
    DRAW    n_ad_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    strider_cold_copy
    mov     edi, eax
    DRAW    n_ad_cp2, 1
    DSERN   strider_cold_serialize, n_ad_sern, 0
    DSERC   strider_cold_serialize, n_ad_serc, 0
    DSER    strider_cold_serialize, n_ad_ser, 24
    DWORD   n_ad_mg, 0, 0x31525453
    DWORD   n_st_sg1, 4, 1
    DWORD   n_st_sg2, 8, 20
    DWORD   n_ad_res12, 12, 0
    DWORD   n_ad_res16, 16, 0
    DWORD   n_ad_res20, 20, 0
    mov     dword ptr [r13 + 0], 2
    DSER    strider_cold_serialize, n_st_sb1, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 21
    DSER    strider_cold_serialize, n_st_sb2, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    DSER    strider_cold_serialize, n_st_sb3, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 20
    lea     rdi, [rip + s16ad_buf]
    mov     esi, 23
    call    strider_cold_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    DRAW    n_ad_den, 1
    mov     dword ptr [rip + s16ad_buf], 0x31525454
    lea     rdi, [rip + s16ad_buf]
    mov     esi, 24
    call    strider_cold_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    DRAW    n_ad_dem, 1
    mov     dword ptr [rip + s16ad_buf + 4], 0
    mov     dword ptr [rip + s16ad_buf + 8], 1
    lea     rdi, [rip + s16ad_buf]
    mov     esi, 24
    call    strider_cold_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    DRAW    n_ad_dv, 1
    DSER    strider_cold_serialize, n_ad_ser, 24
    lea     rdi, [rip + s16ad_buf]
    mov     esi, 24
    call    strider_cold_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    DRAW    n_ad_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    strider_cold_equals
    mov     edi, eax
    DRAW    n_ad_deeq, 1
    mov     rdi, r13
    call    strider_cold_clear
    D1      strider_cold_get_cold, n_ad_clr, 0
    D1      strider_cold_get_shiver, n_ad_clr, 0
.Lad_st_skip:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
