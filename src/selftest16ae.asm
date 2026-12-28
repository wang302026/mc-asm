.include "src/selftest16common.inc"

# Batch AE: enderman_teleport, mace_smash, bogged_shot, turtle_lay_egg

.section .rodata
e_crelbl:   .asciz "ae.create.nonnull"
e_zero:     .asciz "ae.create.zero"
e_clr:      .asciz "ae.clear.zero"
e_gn:       .asciz "ae.null.get_m1"
e_gn0:      .asciz "ae.null.bool0"
e_actn:     .asciz "ae.null.act0"
e_rsn:      .asciz "ae.null.reset0"
e_cpn:      .asciz "ae.copy.null0"
e_cp:       .asciz "ae.copy.1"
e_eq:       .asciz "ae.copy.equals1"
e_eq0:      .asciz "ae.mutated.equals0"
e_cp2:      .asciz "ae.copy.restore1"
e_sern:     .asciz "ae.ser.null0"
e_serc:     .asciz "ae.ser.cap23_0"
e_ser:      .asciz "ae.ser.len24"
e_mg:       .asciz "ae.ser.magic"
e_r12:      .asciz "ae.ser.res12_0"
e_r16:      .asciz "ae.ser.res16_0"
e_r20:      .asciz "ae.ser.res20_0"
e_den:      .asciz "ae.deser.len23_0"
e_dem:      .asciz "ae.deser.magic0"
e_dv:       .asciz "ae.deser.badval0"
e_de:       .asciz "ae.deser.ok"
e_deeq:     .asciz "ae.deser.equals1"

n_et_ct0:   .asciz "etp.can_teleport0"
n_et_tp:    .asciz "etp.teleport1"
n_et_cd40:  .asciz "etp.cooldown40"
n_et_tp2:   .asciz "etp.teleport_busy0"
n_et_done:  .asciz "etp.tick.last1"
n_et_cd0:   .asciz "etp.cooldown0"
n_et_tk0:   .asciz "etp.tick.idle0"
n_et_sg:    .asciz "etp.ser.cd40"
n_et_sb:    .asciz "etp.ser.cd41_0"

n_mc_bn0:   .asciz "mace.bonus.fall0_0"
n_mc_sf1:   .asciz "mace.set_fall1"
n_mc_bn4:   .asciz "mace.bonus.fall1_4"
n_mc_sf100: .asciz "mace.set_fall100"
n_mc_bn8:   .asciz "mace.bonus.fall100_8"
n_mc_sf101: .asciz "mace.set_fall101_0"
n_mc_cs0:   .asciz "mace.can_smash.fall0_0"
n_mc_sf8:   .asciz "mace.set_fall8"
n_mc_bn6:   .asciz "mace.bonus.fall8_6"
n_mc_sf3:   .asciz "mace.set_fall3"
n_mc_cs1:   .asciz "mace.can_smash1"
n_mc_sm4:   .asciz "mace.smash3_returns4"
n_mc_f0:    .asciz "mace.smash.fall0"
n_mc_cd10:  .asciz "mace.smash.cd10"
n_mc_sm0:   .asciz "mace.can_smash.cd0"
n_mc_done:  .asciz "mace.tick.last1"
n_mc_cd0:   .asciz "mace.cd0"
n_mc_sf9:   .asciz "mace.set_fall9"
n_mc_sm8:   .asciz "mace.smash9_returns8"
n_mc_sg1:   .asciz "mace.ser.fall9"
n_mc_sg2:   .asciz "mace.ser.cd10"
n_mc_sb1:   .asciz "mace.ser.fall101_0"
n_mc_sb2:   .asciz "mace.ser.fall0_cd1_0"

n_bg_cs1:   .asciz "bogged.can_shoot1"
n_bg_sh:    .asciz "bogged.shoot_tip0_1"
n_bg_cd30:  .asciz "bogged.cd30"
n_bg_sh2:   .asciz "bogged.shoot_busy0"
n_bg_tip1:  .asciz "bogged.set_tip1"
n_bg_tip1b: .asciz "bogged.set_tip_again0"
n_bg_tip2:  .asciz "bogged.set_tip2_0"
n_bg_done:  .asciz "bogged.tick.last1"
n_bg_sh3:   .asciz "bogged.shoot_tip1_2"
n_bg_sg1:   .asciz "bogged.ser.cd30"
n_bg_sg2:   .asciz "bogged.ser.tip1"
n_bg_sb1:   .asciz "bogged.ser.cd31_0"
n_bg_sb2:   .asciz "bogged.ser.tip2_0"

n_tl_cl1:   .asciz "turtle.can_lay1"
n_tl_lay:   .asciz "turtle.lay1"
n_tl_egg1:  .asciz "turtle.has_egg1"
n_tl_cd6000:.asciz "turtle.cd6000"
n_tl_lay2:  .asciz "turtle.lay_busy0"
n_tl_cl0:   .asciz "turtle.can_lay0"
n_tl_done:  .asciz "turtle.tick.last1"
n_tl_egg0:  .asciz "turtle.has_egg0"
n_tl_cd0:   .asciz "turtle.cd0"
n_tl_tk0:   .asciz "turtle.tick.idle0"
n_tl_sg1:   .asciz "turtle.ser.has_egg1"
n_tl_sg2:   .asciz "turtle.ser.cd6000"
n_tl_sb1:   .asciz "turtle.ser.has_egg2_0"
n_tl_sb2:   .asciz "turtle.ser.egg0_cd1_0"

.text
.global selftest16ae_main
.type selftest16ae_main, @function
selftest16ae_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# enderman_teleport
    call    enderman_teleport_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    e_crelbl, 1
    test    r13, r13
    jz      .Lae1
    X1      enderman_teleport_get_cooldown, e_zero, 0
    X1      enderman_teleport_can_teleport, n_et_ct0, 1
    X1      enderman_teleport_teleport, n_et_tp, 1
    X1      enderman_teleport_get_cooldown, n_et_cd40, 40
    X1      enderman_teleport_can_teleport, n_et_tp2, 0
    X1      enderman_teleport_teleport, n_et_tp2, 0
    mov     r14d, 39
.Lae_et_l1:
    mov     rdi, r13
    call    enderman_teleport_tick
    dec     r14d
    jnz     .Lae_et_l1
    X1      enderman_teleport_tick, n_et_done, 1
    X1      enderman_teleport_get_cooldown, n_et_cd0, 0
    X1      enderman_teleport_tick, n_et_tk0, 0
    X1N     enderman_teleport_get_cooldown, e_gn, -1
    X1N     enderman_teleport_can_teleport, e_gn0, 0
    X1N     enderman_teleport_teleport, e_actn, 0
    X1N     enderman_teleport_tick, e_actn, -1
    X1N     enderman_teleport_reset, e_rsn, 0
    call    enderman_teleport_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    enderman_teleport_copy
    mov     edi, eax
    XRAW    e_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    enderman_teleport_copy
    mov     edi, eax
    XRAW    e_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    enderman_teleport_equals
    mov     edi, eax
    XRAW    e_eq, 1
    mov     rdi, rbx
    call    enderman_teleport_teleport
    mov     rdi, rbx
    mov     rsi, r13
    call    enderman_teleport_equals
    mov     edi, eax
    XRAW    e_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    enderman_teleport_copy
    mov     edi, eax
    XRAW    e_cp2, 1
    X1      enderman_teleport_teleport, n_et_tp, 1
    XSERN   enderman_teleport_serialize, e_sern, 0
    XSERC   enderman_teleport_serialize, e_serc, 0
    XSER    enderman_teleport_serialize, e_ser, 24
    XWORD   e_mg, 0, 0x31505445
    XWORD   n_et_sg, 4, 40
    XWORD   e_r12, 12, 0
    XWORD   e_r16, 16, 0
    XWORD   e_r20, 20, 0
    mov     dword ptr [r13 + 0], 41
    XSER    enderman_teleport_serialize, n_et_sb, 0
    mov     dword ptr [r13 + 0], 40
    XDEN    enderman_teleport_deserialize, e_den
    XDMG    enderman_teleport_deserialize, e_dem, 0x31505446
    XDVAL   enderman_teleport_deserialize, 4, 41, e_dv
    XSER    enderman_teleport_serialize, e_ser, 24
    XDOK    enderman_teleport_deserialize, e_de
    mov     rdi, r12
    mov     rsi, r13
    call    enderman_teleport_equals
    mov     edi, eax
    XRAW    e_deeq, 1
    mov     rdi, r13
    call    enderman_teleport_clear
    X1      enderman_teleport_get_cooldown, e_clr, 0
.Lae1:

# mace_smash
    call    mace_smash_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    e_crelbl, 1
    test    r13, r13
    jz      .Lae2
    X1      mace_smash_get_fall, e_zero, 0
    X1      mace_smash_get_cooldown, e_zero, 0
    X1      mace_smash_bonus, n_mc_bn0, 0
    X1      mace_smash_can_smash, n_mc_cs0, 0
    X2      mace_smash_set_fall, 1, n_mc_sf1, 1
    X1      mace_smash_bonus, n_mc_bn4, 4
    X2      mace_smash_set_fall, 100, n_mc_sf100, 1
    X1      mace_smash_bonus, n_mc_bn8, 8
    X2      mace_smash_set_fall, 101, n_mc_sf101, 0
    X2      mace_smash_set_fall, 8, n_mc_sf8, 1
    X1      mace_smash_bonus, n_mc_bn6, 6
    X2      mace_smash_set_fall, 3, n_mc_sf3, 1
    X1      mace_smash_bonus, n_mc_bn4, 4
    X1      mace_smash_can_smash, n_mc_cs1, 1
    X1      mace_smash_smash, n_mc_sm4, 4
    X1      mace_smash_get_fall, n_mc_f0, 0
    X1      mace_smash_get_cooldown, n_mc_cd10, 10
    X1      mace_smash_can_smash, n_mc_sm0, 0
    mov     r14d, 9
.Lae_mc_l1:
    mov     rdi, r13
    call    mace_smash_tick
    dec     r14d
    jnz     .Lae_mc_l1
    X1      mace_smash_tick, n_mc_done, 1
    X1      mace_smash_get_cooldown, n_mc_cd0, 0
    X2      mace_smash_set_fall, 9, n_mc_sf9, 1
    X1      mace_smash_smash, n_mc_sm8, 8
    X2      mace_smash_set_fall, 9, n_mc_sf9, 1
    X1N     mace_smash_get_fall, e_gn, -1
    X1N     mace_smash_get_cooldown, e_gn, -1
    X1N     mace_smash_bonus, e_gn, -1
    X1N     mace_smash_can_smash, e_gn0, 0
    X1N     mace_smash_smash, e_actn, -1
    X2N     mace_smash_set_fall, 1, e_actn, -1
    X1N     mace_smash_tick, e_actn, -1
    X1N     mace_smash_reset, e_rsn, 0
    call    mace_smash_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    mace_smash_copy
    mov     edi, eax
    XRAW    e_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    mace_smash_copy
    mov     edi, eax
    XRAW    e_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    mace_smash_equals
    mov     edi, eax
    XRAW    e_eq, 1
    mov     rdi, rbx
    call    mace_smash_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    mace_smash_equals
    mov     edi, eax
    XRAW    e_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    mace_smash_copy
    mov     edi, eax
    XRAW    e_cp2, 1
    XSERN   mace_smash_serialize, e_sern, 0
    XSERC   mace_smash_serialize, e_serc, 0
    XSER    mace_smash_serialize, e_ser, 24
    XWORD   e_mg, 0, 0x3153434D
    XWORD   n_mc_sg1, 4, 9
    XWORD   n_mc_sg2, 8, 10
    XWORD   e_r12, 12, 0
    XWORD   e_r16, 16, 0
    XWORD   e_r20, 20, 0
    mov     dword ptr [r13 + 0], 101
    XSER    mace_smash_serialize, n_mc_sb1, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 0
    XSER    mace_smash_serialize, n_mc_sb2, 0
    mov     dword ptr [r13 + 0], 9
    mov     dword ptr [r13 + 4], 10
    XDEN    mace_smash_deserialize, e_den
    XDMG    mace_smash_deserialize, e_dem, 0x3153434E
    XDVAL   mace_smash_deserialize, 8, 11, e_dv
    XSER    mace_smash_serialize, e_ser, 24
    XDOK    mace_smash_deserialize, e_de
    mov     rdi, r12
    mov     rsi, r13
    call    mace_smash_equals
    mov     edi, eax
    XRAW    e_deeq, 1
    mov     rdi, r13
    call    mace_smash_clear
    X1      mace_smash_get_fall, e_clr, 0
    X1      mace_smash_get_cooldown, e_clr, 0
.Lae2:

# bogged_shot
    call    bogged_shot_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    e_crelbl, 1
    test    r13, r13
    jz      .Lae3
    X1      bogged_shot_get_cooldown, e_zero, 0
    X1      bogged_shot_get_tip, e_zero, 0
    X1      bogged_shot_can_shoot, n_bg_cs1, 1
    X1      bogged_shot_shoot, n_bg_sh, 1
    X1      bogged_shot_get_cooldown, n_bg_cd30, 30
    X1      bogged_shot_shoot, n_bg_sh2, 0
    X1      bogged_shot_can_shoot, n_bg_sh2, 0
    X2      bogged_shot_set_tip, 1, n_bg_tip1, 1
    X2      bogged_shot_set_tip, 1, n_bg_tip1b, 0
    X2      bogged_shot_set_tip, 2, n_bg_tip2, 0
    mov     r14d, 29
.Lae_bg_l1:
    mov     rdi, r13
    call    bogged_shot_tick
    dec     r14d
    jnz     .Lae_bg_l1
    X1      bogged_shot_tick, n_bg_done, 1
    X1      bogged_shot_shoot, n_bg_sh3, 2
    X1      bogged_shot_get_cooldown, n_bg_cd30, 30
    X1N     bogged_shot_get_cooldown, e_gn, -1
    X1N     bogged_shot_get_tip, e_gn, -1
    X1N     bogged_shot_can_shoot, e_gn0, 0
    X1N     bogged_shot_shoot, e_actn, 0
    X2N     bogged_shot_set_tip, 1, e_actn, 0
    X1N     bogged_shot_tick, e_actn, -1
    X1N     bogged_shot_reset, e_rsn, 0
    call    bogged_shot_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    bogged_shot_copy
    mov     edi, eax
    XRAW    e_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    bogged_shot_copy
    mov     edi, eax
    XRAW    e_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    bogged_shot_equals
    mov     edi, eax
    XRAW    e_eq, 1
    mov     rdi, rbx
    call    bogged_shot_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    bogged_shot_equals
    mov     edi, eax
    XRAW    e_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    bogged_shot_copy
    mov     edi, eax
    XRAW    e_cp2, 1
    XSERN   bogged_shot_serialize, e_sern, 0
    XSERC   bogged_shot_serialize, e_serc, 0
    XSER    bogged_shot_serialize, e_ser, 24
    XWORD   e_mg, 0, 0x31534742
    XWORD   n_bg_sg1, 4, 30
    XWORD   n_bg_sg2, 8, 1
    XWORD   e_r12, 12, 0
    XWORD   e_r16, 16, 0
    XWORD   e_r20, 20, 0
    mov     dword ptr [r13 + 0], 31
    XSER    bogged_shot_serialize, n_bg_sb1, 0
    mov     dword ptr [r13 + 0], 30
    mov     dword ptr [r13 + 4], 2
    XSER    bogged_shot_serialize, n_bg_sb2, 0
    mov     dword ptr [r13 + 4], 1
    XDEN    bogged_shot_deserialize, e_den
    XDMG    bogged_shot_deserialize, e_dem, 0x31534743
    XDVAL   bogged_shot_deserialize, 8, 2, e_dv
    XSER    bogged_shot_serialize, e_ser, 24
    XDOK    bogged_shot_deserialize, e_de
    mov     rdi, r12
    mov     rsi, r13
    call    bogged_shot_equals
    mov     edi, eax
    XRAW    e_deeq, 1
    mov     rdi, r13
    call    bogged_shot_clear
    X1      bogged_shot_get_cooldown, e_clr, 0
    X1      bogged_shot_get_tip, e_clr, 0
.Lae3:

# turtle_lay_egg
    call    turtle_lay_egg_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    e_crelbl, 1
    test    r13, r13
    jz      .Lae4
    X1      turtle_lay_egg_get_has_egg, e_zero, 0
    X1      turtle_lay_egg_get_cooldown, e_zero, 0
    X1      turtle_lay_egg_can_lay, n_tl_cl1, 1
    X1      turtle_lay_egg_lay, n_tl_lay, 1
    X1      turtle_lay_egg_get_has_egg, n_tl_egg1, 1
    X1      turtle_lay_egg_get_cooldown, n_tl_cd6000, 6000
    X1      turtle_lay_egg_lay, n_tl_lay2, 0
    X1      turtle_lay_egg_can_lay, n_tl_cl0, 0
    mov     r14d, 5999
.Lae_tl_l1:
    mov     rdi, r13
    call    turtle_lay_egg_tick
    dec     r14d
    jnz     .Lae_tl_l1
    X1      turtle_lay_egg_tick, n_tl_done, 1
    X1      turtle_lay_egg_get_has_egg, n_tl_egg0, 0
    X1      turtle_lay_egg_get_cooldown, n_tl_cd0, 0
    X1      turtle_lay_egg_tick, n_tl_tk0, 0
    X1N     turtle_lay_egg_get_has_egg, e_gn, -1
    X1N     turtle_lay_egg_get_cooldown, e_gn, -1
    X1N     turtle_lay_egg_can_lay, e_gn0, 0
    X1N     turtle_lay_egg_lay, e_actn, 0
    X1N     turtle_lay_egg_tick, e_actn, -1
    X1N     turtle_lay_egg_reset, e_rsn, 0
    X1      turtle_lay_egg_lay, n_tl_lay, 1
    call    turtle_lay_egg_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    turtle_lay_egg_copy
    mov     edi, eax
    XRAW    e_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    turtle_lay_egg_copy
    mov     edi, eax
    XRAW    e_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    turtle_lay_egg_equals
    mov     edi, eax
    XRAW    e_eq, 1
    mov     rdi, rbx
    call    turtle_lay_egg_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    turtle_lay_egg_equals
    mov     edi, eax
    XRAW    e_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    turtle_lay_egg_copy
    mov     edi, eax
    XRAW    e_cp2, 1
    XSERN   turtle_lay_egg_serialize, e_sern, 0
    XSERC   turtle_lay_egg_serialize, e_serc, 0
    XSER    turtle_lay_egg_serialize, e_ser, 24
    XWORD   e_mg, 0, 0x31454C54
    XWORD   n_tl_sg1, 4, 1
    XWORD   n_tl_sg2, 8, 6000
    XWORD   e_r12, 12, 0
    XWORD   e_r16, 16, 0
    XWORD   e_r20, 20, 0
    mov     dword ptr [r13 + 0], 2
    XSER    turtle_lay_egg_serialize, n_tl_sb1, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    XSER    turtle_lay_egg_serialize, n_tl_sb2, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 6000
    XDEN    turtle_lay_egg_deserialize, e_den
    XDMG    turtle_lay_egg_deserialize, e_dem, 0x31454C55
    XDVAL   turtle_lay_egg_deserialize, 4, 0, e_dv
    mov     dword ptr [rip + x16_buf + 8], 1
    XDVAL   turtle_lay_egg_deserialize, 4, 0, e_dv
    XSER    turtle_lay_egg_serialize, e_ser, 24
    XDOK    turtle_lay_egg_deserialize, e_de
    mov     rdi, r12
    mov     rsi, r13
    call    turtle_lay_egg_equals
    mov     edi, eax
    XRAW    e_deeq, 1
    mov     rdi, r13
    call    turtle_lay_egg_clear
    X1      turtle_lay_egg_get_has_egg, e_clr, 0
    X1      turtle_lay_egg_get_cooldown, e_clr, 0
.Lae4:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
