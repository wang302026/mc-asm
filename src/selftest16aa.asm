.intel_syntax noprefix

# Slice 16 batch AA selftests: villager_breed, sheep_wool, chicken_egg, bee_pollinate

.macro A1 fn, lbl, val
    mov     rdi, r13
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro A2 fn, arg, lbl, val
    mov     rdi, r13
    mov     esi, \arg
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro A1N fn, lbl, val
    xor     edi, edi
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro ARAW lbl, val
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro ASER fn, lbl, val
    mov     rdi, r13
    lea     rsi, [rip + s16aa_buf]
    mov     edx, 24
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro ASERN fn, lbl, val
    xor     edi, edi
    lea     rsi, [rip + s16aa_buf]
    mov     edx, 24
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro ASERC fn, lbl, val
    mov     rdi, r13
    lea     rsi, [rip + s16aa_buf]
    mov     edx, 23
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro AWORD lbl, off, val
    mov     eax, dword ptr [rip + s16aa_buf + \off]
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.section .bss
.align 16
s16aa_buf:  .skip 64

.section .rodata
n_aa_cre:    .asciz "aa.create.nonnull"
n_aa_zero:   .asciz "aa.create.zero"
n_aa_clr:    .asciz "aa.clear.zero"
n_aa_gn:     .asciz "aa.null.get_m1"
n_aa_gn0:    .asciz "aa.null.bool0"
n_aa_actn:   .asciz "aa.null.act0"
n_aa_tkn:    .asciz "aa.null.tick_m1"
n_aa_rsn:    .asciz "aa.null.reset0"
n_aa_cpn:    .asciz "aa.copy.null0"
n_aa_cp:     .asciz "aa.copy.1"
n_aa_eq:     .asciz "aa.copy.equals1"
n_aa_eq0:    .asciz "aa.mutated.equals0"
n_aa_cp2:    .asciz "aa.copy.restore1"
n_aa_sern:   .asciz "aa.ser.null0"
n_aa_serc:   .asciz "aa.ser.cap23_0"
n_aa_ser:    .asciz "aa.ser.len24"
n_aa_mg:     .asciz "aa.ser.magic"
n_aa_sr8:    .asciz "aa.ser.res8_0"
n_aa_sr12:   .asciz "aa.ser.res12_0"
n_aa_sr16:   .asciz "aa.ser.res16_0"
n_aa_sr20:   .asciz "aa.ser.res20_0"
n_aa_sb1:    .asciz "aa.ser.bad1_0"
n_aa_den:    .asciz "aa.deser.len23_0"
n_aa_dem:    .asciz "aa.deser.magic0"
n_aa_dv:     .asciz "aa.deser.badval0"
n_aa_de:     .asciz "aa.deser.ok"
n_aa_deeq:   .asciz "aa.deser.equals1"

# villager_breed
n_vb_br:     .asciz "villager.breed.1"
n_vb_cdmax:  .asciz "villager.breed.cd6000"
n_vb_cb0:    .asciz "villager.breed.can_breed0"
n_vb_br2:    .asciz "villager.breed.again0"
n_vb_cd2:    .asciz "villager.tick5998.cd2"
n_vb_cd1:    .asciz "villager.tick.cd1"
n_vb_done:   .asciz "villager.tick.done1"
n_vb_cd0:    .asciz "villager.tick.cd0"
n_vb_tk0:    .asciz "villager.tick.idle0"
n_vb_rs:     .asciz "villager.reset.1"
n_vb_rs0:    .asciz "villager.reset.cd0"
n_vb_rsbr:   .asciz "villager.reset.can_breed1"
n_vb_scd:    .asciz "villager.ser.cd5"
n_vb_sb:     .asciz "villager.ser.cd6001_0"

# sheep_wool
n_sw_sh:     .asciz "sheep.shear.1"
n_sw_sh1:    .asciz "sheep.shear.sheared1"
n_sw_tmax:   .asciz "sheep.shear.timer4800"
n_sw_sh2:    .asciz "sheep.shear.again0"
n_sw_t1:     .asciz "sheep.tick4799.timer1"
n_sw_done:   .asciz "sheep.tick.done1"
n_sw_sh0:    .asciz "sheep.tick.sheared0"
n_sw_tk0:    .asciz "sheep.tick.idle0"
n_sw_rs:     .asciz "sheep.reset.1"
n_sw_rs0:    .asciz "sheep.reset.sheared0"
n_sw_ss:     .asciz "sheep.ser.sheared1"
n_sw_st:     .asciz "sheep.ser.timer5"
n_sw_sb1:    .asciz "sheep.ser.sheared2_0"
n_sw_sb2:    .asciz "sheep.ser.timer4801_0"
n_sw_sb3:    .asciz "sheep.ser.sheared_timer0_0"

# chicken_egg
n_ce_5999:   .asciz "chicken.tick5999.timer5999"
n_ce_done:   .asciz "chicken.tick.done1"
n_ce_t0:     .asciz "chicken.tick.timer0"
n_ce_tk0:    .asciz "chicken.tick.idle0"
n_ce_rs:     .asciz "chicken.reset.1"
n_ce_s:      .asciz "chicken.ser.timer7"
n_ce_sb:     .asciz "chicken.ser.timer6000_0"

# bee_pollinate
n_bp_co:     .asciz "bee.collect.1"
n_bp_h1:     .asciz "bee.collect.has1"
n_bp_co2:    .asciz "bee.collect.again0"
n_bp_dr:     .asciz "bee.drop.1"
n_bp_h0:     .asciz "bee.drop.has0"
n_bp_dr2:    .asciz "bee.drop.empty0"
n_bp_rs:     .asciz "bee.reset.1"
n_bp_sp:     .asciz "bee.ser.pollen1"
n_bp_sb:     .asciz "bee.ser.pollen2_0"

.text
.global selftest16aa_main
.type selftest16aa_main, @function
selftest16aa_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ============================== villager_breed ==============================
    call    villager_breed_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    ARAW    n_aa_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Laa_vb_skip
    A1      villager_breed_get_cooldown, n_aa_zero, 0
    A1      villager_breed_can_breed, n_aa_zero, 1
    A1      villager_breed_breed, n_vb_br, 1
    A1      villager_breed_get_cooldown, n_vb_cdmax, 6000
    A1      villager_breed_can_breed, n_vb_cb0, 0
    A1      villager_breed_breed, n_vb_br2, 0
    mov     r14d, 5998
.Lvb_l1:
    mov     rdi, r13
    call    villager_breed_tick
    dec     r14d
    jnz     .Lvb_l1
    A1      villager_breed_get_cooldown, n_vb_cd2, 2
    A1      villager_breed_tick, n_vb_cd2, 0
    A1      villager_breed_get_cooldown, n_vb_cd1, 1
    A1      villager_breed_tick, n_vb_done, 1
    A1      villager_breed_get_cooldown, n_vb_cd0, 0
    A1      villager_breed_tick, n_vb_tk0, 0
    A1      villager_breed_reset, n_vb_rs, 1
    A1      villager_breed_can_breed, n_vb_rsbr, 1
    A1N     villager_breed_get_cooldown, n_aa_gn, -1
    A1N     villager_breed_can_breed, n_aa_gn0, 0
    A1N     villager_breed_breed, n_aa_actn, 0
    A1N     villager_breed_tick, n_aa_tkn, -1
    A1N     villager_breed_reset, n_aa_rsn, 0

    A1      villager_breed_breed, n_vb_br, 1
    mov     r14d, 5
.Lvb_l2:
    mov     rdi, r13
    call    villager_breed_tick
    dec     r14d
    jnz     .Lvb_l2
    call    villager_breed_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    villager_breed_copy
    mov     edi, eax
    ARAW    n_aa_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    villager_breed_copy
    mov     edi, eax
    ARAW    n_aa_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    villager_breed_equals
    mov     edi, eax
    ARAW    n_aa_eq, 1
    mov     rdi, rbx
    call    villager_breed_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    villager_breed_equals
    mov     edi, eax
    ARAW    n_aa_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    villager_breed_copy
    mov     edi, eax
    ARAW    n_aa_cp2, 1

    ASERN   villager_breed_serialize, n_aa_sern, 0
    ASERC   villager_breed_serialize, n_aa_serc, 0
    ASER    villager_breed_serialize, n_aa_ser, 24
    AWORD   n_aa_mg, 0, 0x31524256
    AWORD   n_vb_scd, 4, 5995
    AWORD   n_aa_sr8, 8, 0
    AWORD   n_aa_sr12, 12, 0
    AWORD   n_aa_sr16, 16, 0
    AWORD   n_aa_sr20, 20, 0
    mov     dword ptr [r13 + 0], 6001
    ASER    villager_breed_serialize, n_vb_sb, 0
    mov     dword ptr [r13 + 0], 5995
    lea     rdi, [rip + s16aa_buf]
    mov     esi, 23
    call    villager_breed_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    ARAW    n_aa_den, 1
    mov     dword ptr [rip + s16aa_buf], 0x31524257
    lea     rdi, [rip + s16aa_buf]
    mov     esi, 24
    call    villager_breed_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    ARAW    n_aa_dem, 1
    mov     dword ptr [rip + s16aa_buf + 4], 6001
    lea     rdi, [rip + s16aa_buf]
    mov     esi, 24
    call    villager_breed_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    ARAW    n_aa_dv, 1
    ASER    villager_breed_serialize, n_aa_ser, 24
    lea     rdi, [rip + s16aa_buf]
    mov     esi, 24
    call    villager_breed_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    ARAW    n_aa_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    villager_breed_equals
    mov     edi, eax
    ARAW    n_aa_deeq, 1
    mov     rdi, r13
    call    villager_breed_clear
    A1      villager_breed_get_cooldown, n_aa_clr, 0
.Laa_vb_skip:

# ============================== sheep_wool ==============================
    call    sheep_wool_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    ARAW    n_aa_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Laa_sw_skip
    A1      sheep_wool_is_sheared, n_aa_zero, 0
    A1      sheep_wool_get_timer, n_aa_zero, 0
    A1      sheep_wool_shear, n_sw_sh, 1
    A1      sheep_wool_is_sheared, n_sw_sh1, 1
    A1      sheep_wool_get_timer, n_sw_tmax, 4800
    A1      sheep_wool_shear, n_sw_sh2, 0
    mov     r14d, 4799
.Lsw_l1:
    mov     rdi, r13
    call    sheep_wool_tick
    dec     r14d
    jnz     .Lsw_l1
    A1      sheep_wool_get_timer, n_sw_t1, 1
    A1      sheep_wool_tick, n_sw_done, 1
    A1      sheep_wool_is_sheared, n_sw_sh0, 0
    A1      sheep_wool_tick, n_sw_tk0, 0
    A1      sheep_wool_reset, n_sw_rs, 1
    A1      sheep_wool_is_sheared, n_sw_rs0, 0
    A1N     sheep_wool_is_sheared, n_aa_gn, -1
    A1N     sheep_wool_get_timer, n_aa_gn, -1
    A1N     sheep_wool_shear, n_aa_actn, 0
    A1N     sheep_wool_tick, n_aa_tkn, -1
    A1N     sheep_wool_reset, n_aa_rsn, 0

    A1      sheep_wool_shear, n_sw_sh, 1
    mov     r14d, 5
.Lsw_l2:
    mov     rdi, r13
    call    sheep_wool_tick
    dec     r14d
    jnz     .Lsw_l2
    call    sheep_wool_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    sheep_wool_copy
    mov     edi, eax
    ARAW    n_aa_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    sheep_wool_copy
    mov     edi, eax
    ARAW    n_aa_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    sheep_wool_equals
    mov     edi, eax
    ARAW    n_aa_eq, 1
    mov     rdi, rbx
    call    sheep_wool_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    sheep_wool_equals
    mov     edi, eax
    ARAW    n_aa_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    sheep_wool_copy
    mov     edi, eax
    ARAW    n_aa_cp2, 1

    ASERN   sheep_wool_serialize, n_aa_sern, 0
    ASERC   sheep_wool_serialize, n_aa_serc, 0
    ASER    sheep_wool_serialize, n_aa_ser, 24
    AWORD   n_aa_mg, 0, 0x31574853
    AWORD   n_sw_ss, 4, 1
    AWORD   n_sw_st, 8, 4795
    AWORD   n_aa_sr12, 12, 0
    AWORD   n_aa_sr16, 16, 0
    AWORD   n_aa_sr20, 20, 0
    mov     dword ptr [r13 + 0], 2
    ASER    sheep_wool_serialize, n_sw_sb1, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 4801
    ASER    sheep_wool_serialize, n_sw_sb2, 0
    mov     dword ptr [r13 + 4], 0
    ASER    sheep_wool_serialize, n_sw_sb3, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 4795
    lea     rdi, [rip + s16aa_buf]
    mov     esi, 23
    call    sheep_wool_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    ARAW    n_aa_den, 1
    mov     dword ptr [rip + s16aa_buf], 0x31574854
    lea     rdi, [rip + s16aa_buf]
    mov     esi, 24
    call    sheep_wool_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    ARAW    n_aa_dem, 1
    mov     dword ptr [rip + s16aa_buf + 4], 0
    mov     dword ptr [rip + s16aa_buf + 8], 0
    lea     rdi, [rip + s16aa_buf]
    mov     esi, 24
    call    sheep_wool_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    ARAW    n_aa_dv, 1
    ASER    sheep_wool_serialize, n_aa_ser, 24
    lea     rdi, [rip + s16aa_buf]
    mov     esi, 24
    call    sheep_wool_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    ARAW    n_aa_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    sheep_wool_equals
    mov     edi, eax
    ARAW    n_aa_deeq, 1
    mov     rdi, r13
    call    sheep_wool_clear
    A1      sheep_wool_is_sheared, n_aa_clr, 0
.Laa_sw_skip:

# ============================== chicken_egg ==============================
    call    chicken_egg_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    ARAW    n_aa_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Laa_ce_skip
    A1      chicken_egg_get_timer, n_aa_zero, 0
    mov     r14d, 5999
.Lce_l1:
    mov     rdi, r13
    call    chicken_egg_tick
    dec     r14d
    jnz     .Lce_l1
    A1      chicken_egg_get_timer, n_ce_5999, 5999
    A1      chicken_egg_tick, n_ce_done, 1
    A1      chicken_egg_get_timer, n_ce_t0, 0
    A1      chicken_egg_tick, n_ce_tk0, 0
    A1      chicken_egg_reset, n_ce_rs, 1
    A1N     chicken_egg_get_timer, n_aa_gn, -1
    A1N     chicken_egg_tick, n_aa_tkn, -1
    A1N     chicken_egg_reset, n_aa_rsn, 0

    mov     r14d, 7
.Lce_l2:
    mov     rdi, r13
    call    chicken_egg_tick
    dec     r14d
    jnz     .Lce_l2
    call    chicken_egg_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    chicken_egg_copy
    mov     edi, eax
    ARAW    n_aa_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    chicken_egg_copy
    mov     edi, eax
    ARAW    n_aa_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    chicken_egg_equals
    mov     edi, eax
    ARAW    n_aa_eq, 1
    mov     rdi, rbx
    call    chicken_egg_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    chicken_egg_equals
    mov     edi, eax
    ARAW    n_aa_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    chicken_egg_copy
    mov     edi, eax
    ARAW    n_aa_cp2, 1

    ASERN   chicken_egg_serialize, n_aa_sern, 0
    ASERC   chicken_egg_serialize, n_aa_serc, 0
    ASER    chicken_egg_serialize, n_aa_ser, 24
    AWORD   n_aa_mg, 0, 0x31454B43
    AWORD   n_ce_s, 4, 7
    AWORD   n_aa_sr8, 8, 0
    AWORD   n_aa_sr12, 12, 0
    AWORD   n_aa_sr16, 16, 0
    AWORD   n_aa_sr20, 20, 0
    mov     dword ptr [r13 + 0], 6000
    ASER    chicken_egg_serialize, n_ce_sb, 0
    mov     dword ptr [r13 + 0], 7
    lea     rdi, [rip + s16aa_buf]
    mov     esi, 23
    call    chicken_egg_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    ARAW    n_aa_den, 1
    mov     dword ptr [rip + s16aa_buf], 0x31454B44
    lea     rdi, [rip + s16aa_buf]
    mov     esi, 24
    call    chicken_egg_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    ARAW    n_aa_dem, 1
    mov     dword ptr [rip + s16aa_buf + 4], 6000
    lea     rdi, [rip + s16aa_buf]
    mov     esi, 24
    call    chicken_egg_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    ARAW    n_aa_dv, 1
    ASER    chicken_egg_serialize, n_aa_ser, 24
    lea     rdi, [rip + s16aa_buf]
    mov     esi, 24
    call    chicken_egg_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    ARAW    n_aa_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    chicken_egg_equals
    mov     edi, eax
    ARAW    n_aa_deeq, 1
    mov     rdi, r13
    call    chicken_egg_clear
    A1      chicken_egg_get_timer, n_aa_clr, 0
.Laa_ce_skip:

# ============================== bee_pollinate ==============================
    call    bee_pollinate_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    ARAW    n_aa_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Laa_bp_skip
    A1      bee_pollinate_has_pollen, n_aa_zero, 0
    A1      bee_pollinate_drop_pollen, n_aa_zero, 0
    A1      bee_pollinate_collect_pollen, n_bp_co, 1
    A1      bee_pollinate_has_pollen, n_bp_h1, 1
    A1      bee_pollinate_collect_pollen, n_bp_co2, 0
    A1      bee_pollinate_drop_pollen, n_bp_dr, 1
    A1      bee_pollinate_has_pollen, n_bp_h0, 0
    A1      bee_pollinate_drop_pollen, n_bp_dr2, 0
    A1      bee_pollinate_reset, n_bp_rs, 1
    A1N     bee_pollinate_has_pollen, n_aa_gn, -1
    A1N     bee_pollinate_collect_pollen, n_aa_actn, 0
    A1N     bee_pollinate_drop_pollen, n_aa_actn, 0
    A1N     bee_pollinate_reset, n_aa_rsn, 0

    A1      bee_pollinate_collect_pollen, n_bp_co, 1
    call    bee_pollinate_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    bee_pollinate_copy
    mov     edi, eax
    ARAW    n_aa_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    bee_pollinate_copy
    mov     edi, eax
    ARAW    n_aa_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    bee_pollinate_equals
    mov     edi, eax
    ARAW    n_aa_eq, 1
    mov     rdi, rbx
    call    bee_pollinate_drop_pollen
    mov     rdi, rbx
    mov     rsi, r13
    call    bee_pollinate_equals
    mov     edi, eax
    ARAW    n_aa_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    bee_pollinate_copy
    mov     edi, eax
    ARAW    n_aa_cp2, 1

    ASERN   bee_pollinate_serialize, n_aa_sern, 0
    ASERC   bee_pollinate_serialize, n_aa_serc, 0
    ASER    bee_pollinate_serialize, n_aa_ser, 24
    AWORD   n_aa_mg, 0, 0x314C5042
    AWORD   n_bp_sp, 4, 1
    AWORD   n_aa_sr8, 8, 0
    AWORD   n_aa_sr12, 12, 0
    AWORD   n_aa_sr16, 16, 0
    AWORD   n_aa_sr20, 20, 0
    mov     dword ptr [r13 + 0], 2
    ASER    bee_pollinate_serialize, n_bp_sb, 0
    mov     dword ptr [r13 + 0], 1
    lea     rdi, [rip + s16aa_buf]
    mov     esi, 23
    call    bee_pollinate_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    ARAW    n_aa_den, 1
    mov     dword ptr [rip + s16aa_buf], 0x314C5043
    lea     rdi, [rip + s16aa_buf]
    mov     esi, 24
    call    bee_pollinate_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    ARAW    n_aa_dem, 1
    mov     dword ptr [rip + s16aa_buf + 4], 2
    lea     rdi, [rip + s16aa_buf]
    mov     esi, 24
    call    bee_pollinate_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    ARAW    n_aa_dv, 1
    ASER    bee_pollinate_serialize, n_aa_ser, 24
    lea     rdi, [rip + s16aa_buf]
    mov     esi, 24
    call    bee_pollinate_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    ARAW    n_aa_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    bee_pollinate_equals
    mov     edi, eax
    ARAW    n_aa_deeq, 1
    mov     rdi, r13
    call    bee_pollinate_clear
    A1      bee_pollinate_has_pollen, n_aa_clr, 0
.Laa_bp_skip:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
