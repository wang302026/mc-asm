.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 12 selftests: brewing
# ---------------------------------------------------------------------------

.section .rodata
l_a: .asciz "brewing.apply.pair"
n_l_val0:   .asciz "brew.valid.0"
n_l_val39:  .asciz "brew.valid.39"
n_l_val119: .asciz "brew.valid.119"
n_l_val120: .asciz "brew.valid.120_reject"
n_l_valneg: .asciz "brew.valid.neg_reject"

n_l_w0:  .asciz "brew.water_wart_awkward"
n_l_w1:  .asciz "brew.water_redstone_mundane"
n_l_w2:  .asciz "brew.water_glowstone_thick"
n_l_w3:  .asciz "brew.water_fermented_weakness"
n_l_w4:  .asciz "brew.water_gunpowder_splash"
n_l_w5:  .asciz "brew.water_dragonbreath_reject"

n_l_a6:  .asciz "brew.awkward_sugar_swiftness"
n_l_a7:  .asciz "brew.awkward_rabbit_leaping"
n_l_a8:  .asciz "brew.awkward_melon_healing"
n_l_a9:  .asciz "brew.awkward_spider_poison"
n_l_a10: .asciz "brew.awkward_tear_regen"
n_l_a11: .asciz "brew.awkward_magma_fireres"
n_l_a12: .asciz "brew.awkward_blaze_strength"
n_l_a13: .asciz "brew.awkward_carrot_nightvision"
n_l_a14: .asciz "brew.awkward_puffer_breathing"
n_l_a15: .asciz "brew.awkward_turtle_turtle"
n_l_a16: .asciz "brew.awkward_phantom_slowfall"
n_l_a1:  .asciz "brew.awkward_redstone_reject"
n_l_a4:  .asciz "brew.awkward_gunpowder_splash41"

n_l_e1:  .asciz "brew.extend.weakness"
n_l_e2:  .asciz "brew.extend.nightvision"
n_l_e3:  .asciz "brew.extend.invisibility"
n_l_e4:  .asciz "brew.extend.leaping"
n_l_e5:  .asciz "brew.extend.fireres"
n_l_e6:  .asciz "brew.extend.swiftness"
n_l_e7:  .asciz "brew.extend.slowness"
n_l_e8:  .asciz "brew.extend.poison"
n_l_e9:  .asciz "brew.extend.regen"
n_l_e10: .asciz "brew.extend.strength"
n_l_e11: .asciz "brew.extend.turtle"
n_l_e12: .asciz "brew.extend.breathing"
n_l_e13: .asciz "brew.extend.slowfall"

n_l_g1:  .asciz "brew.strengthen.leaping"
n_l_g2:  .asciz "brew.strengthen.swiftness"
n_l_g3:  .asciz "brew.strengthen.healing"
n_l_g4:  .asciz "brew.strengthen.harming"
n_l_g5:  .asciz "brew.strengthen.poison"
n_l_g6:  .asciz "brew.strengthen.regen"
n_l_g7:  .asciz "brew.strengthen.strength"
n_l_g8:  .asciz "brew.strengthen.turtle"

n_l_c1:  .asciz "brew.corrupt.nightvision"
n_l_c2:  .asciz "brew.corrupt.nightvision_long"
n_l_c3:  .asciz "brew.corrupt.leaping"
n_l_c4:  .asciz "brew.corrupt.swiftness"
n_l_c5:  .asciz "brew.corrupt.healing"
n_l_c6:  .asciz "brew.corrupt.poison"
n_l_c7:  .asciz "brew.corrupt.poison_long"

n_l_bad1: .asciz "brew.no_glowstone_weakness_reject"
n_l_bad2: .asciz "brew.no_glowstone_nightvision_reject"
n_l_bad3: .asciz "brew.no_redstone_healing_reject"
n_l_bad4: .asciz "brew.splash_swiftness_55"
n_l_bad5: .asciz "brew.lingering_swiftness_95"
n_l_bad6: .asciz "brew.normal_dragonbreath_reject"
n_l_bad7: .asciz "brew.splash_gunpowder_reject"
n_l_bad8: .asciz "brew.splash_redstone_reject"
n_l_bad9: .asciz "brew.splash_water_dragonbreath_80"
n_l_bad10:.asciz "brew.bad_ingredient17_reject"
n_l_bad11:.asciz "brew.neg_ingredient_reject"
n_l_bad12:.asciz "brew.bad_potion120_reject"

n_l_base0:  .asciz "brew.base_id.0"
n_l_base39: .asciz "brew.base_id.39"
n_l_base40: .asciz "brew.base_id.40_0"
n_l_base79: .asciz "brew.base_id.79_39"
n_l_base80: .asciz "brew.base_id.80_0"
n_l_base119:.asciz "brew.base_id.119_39"
n_l_base120:.asciz "brew.base_id.120_neg1"
n_l_baseneg:.asciz "brew.base_id.neg_neg1"
n_l_sp0:    .asciz "brew.splash.39_false"
n_l_sp1:    .asciz "brew.splash.40_true"
n_l_sp2:    .asciz "brew.splash.79_true"
n_l_sp3:    .asciz "brew.splash.80_false"
n_l_sp4:    .asciz "brew.splash.120_false"
n_l_lg0:    .asciz "brew.lingering.79_false"
n_l_lg1:    .asciz "brew.lingering.80_true"
n_l_lg2:    .asciz "brew.lingering.119_true"
n_l_lg3:    .asciz "brew.lingering.120_false"

n_l_d0:   .asciz "brew.duration.water0"
n_l_d6:   .asciz "brew.duration.nv3600"
n_l_d7:   .asciz "brew.duration.nvlong9600"
n_l_d11:  .asciz "brew.duration.leaping_strong1800"
n_l_d15:  .asciz "brew.duration.swift3600"
n_l_d16:  .asciz "brew.duration.swift_strong1800"
n_l_d33:  .asciz "brew.duration.turtle400"
n_l_d35:  .asciz "brew.duration.turtle_long800"
n_l_d39:  .asciz "brew.duration.slowfall_long4800"
n_l_d46:  .asciz "brew.duration.splash_nv2700"
n_l_d47:  .asciz "brew.duration.splash_nvlong7200"
n_l_d86:  .asciz "brew.duration.lingering_nv900"
n_l_d87:  .asciz "brew.duration.lingering_nvlong2400"
n_l_d73:  .asciz "brew.duration.splash_turtle300"
n_l_d113: .asciz "brew.duration.lingering_turtle100"
n_l_d51:  .asciz "brew.duration.splash_leaping_strong1350"
n_l_d44:  .asciz "brew.duration.splash_weakness1350"
n_l_d84:  .asciz "brew.duration.lingering_weakness450"
n_l_d21:  .asciz "brew.duration.healing_strong0"
n_l_d61:  .asciz "brew.duration.splash_healing0"
n_l_d101: .asciz "brew.duration.lingering_healing0"
n_l_d120: .asciz "brew.duration.120_neg1"
n_l_dneg: .asciz "brew.duration.neg_neg1"

n_l_amp1:  .asciz "brew.amp.10_0"
n_l_amp2:  .asciz "brew.amp.11_1"
n_l_amp3:  .asciz "brew.amp.16_1"
n_l_amp4:  .asciz "brew.amp.21_1"
n_l_amp5:  .asciz "brew.amp.23_1"
n_l_amp6:  .asciz "brew.amp.25_1"
n_l_amp7:  .asciz "brew.amp.28_1"
n_l_amp8:  .asciz "brew.amp.31_1"
n_l_amp9:  .asciz "brew.amp.34_1"
n_l_amp10: .asciz "brew.amp.36_0"
n_l_amp11: .asciz "brew.amp.51_1"
n_l_amp12: .asciz "brew.amp.74_1"
n_l_amp13: .asciz "brew.amp.119_0"
n_l_amp14: .asciz "brew.amp.120_neg1"
n_l_amp15: .asciz "brew.amp.neg_neg1"

n_l_fx0:  .asciz "brew.fx.0_none"
n_l_fx1:  .asciz "brew.fx.4_weakness17"
n_l_fx2:  .asciz "brew.fx.5_weakness17"
n_l_fx3:  .asciz "brew.fx.6_nightvision15"
n_l_fx4:  .asciz "brew.fx.8_invis13"
n_l_fx5:  .asciz "brew.fx.10_leaping7"
n_l_fx6:  .asciz "brew.fx.13_fireres11"
n_l_fx7:  .asciz "brew.fx.15_speed0"
n_l_fx8:  .asciz "brew.fx.18_slowness1"
n_l_fx9:  .asciz "brew.fx.20_heal5"
n_l_fx10: .asciz "brew.fx.22_harm6"
n_l_fx11: .asciz "brew.fx.24_poison18"
n_l_fx12: .asciz "brew.fx.27_regen9"
n_l_fx13: .asciz "brew.fx.30_strength4"
n_l_fx14: .asciz "brew.fx.33_resistance10"
n_l_fx15: .asciz "brew.fx.36_breathing12"
n_l_fx16: .asciz "brew.fx.38_slowfall27"
n_l_fx17: .asciz "brew.fx.51_strong_leaping7"
n_l_fx18: .asciz "brew.fx.111_lingering_strong_strength4"
n_l_fx19: .asciz "brew.fx.120_neg1"

n_l_sc:   .asciz "stand.create.nonnull"
n_l_sp0d: .asciz "stand.create.slot0_water"
n_l_sp1d: .asciz "stand.create.slot1_water"
n_l_sp2d: .asciz "stand.create.slot2_water"
n_l_sp3d: .asciz "stand.create.slot3_bad_m1"
n_l_sing0:.asciz "stand.create.ingredient_m1"
n_l_sfuel0:.asciz "stand.create.fuel0"
n_l_stime0:.asciz "stand.create.time0"
n_l_sact0:.asciz "stand.create.inactive"

n_l_sset1: .asciz "stand.set.slot1_15"
n_l_sset2: .asciz "stand.set.slot2_6"
n_l_ssetg1:.asciz "stand.get.slot1_15"
n_l_ssetg2:.asciz "stand.get.slot2_6"
n_l_sset3: .asciz "stand.set.slot3_reject"
n_l_sset120:.asciz "stand.set.id120_reject"
n_l_ssetk: .asciz "stand.set.reject_keeps15"
n_l_ssetneg:.asciz "stand.set.slotneg_reject"
n_l_snofuel: .asciz "stand.start.no_fuel_ret0"
n_l_snofueli:.asciz "stand.start.no_fuel_ing_m1"
n_l_snofuelt:.asciz "stand.start.no_fuel_time0"
n_l_sfuel1: .asciz "stand.set_fuel1_ok"
n_l_sfuel1g:.asciz "stand.get_fuel1"
n_l_sfuel65:.asciz "stand.set.fuel65_reject"
n_l_sfuelok: .asciz "stand.start.ok_ret1"
n_l_sfuel0g:.asciz "stand.start.consumed_fuel0"
n_l_stime400:.asciz "stand.start.time400"
n_l_sact1: .asciz "stand.start.active1"
n_l_sing1:.asciz "stand.start.ingredient1"
n_l_sres0: .asciz "stand.start.result0_mundane2"
n_l_sres1: .asciz "stand.start.result1_swift_long17"
n_l_sres2: .asciz "stand.start.result2_nv_long7"
n_l_sres3: .asciz "stand.start.result3_bad_m1"
n_l_sbusy: .asciz "stand.start.busy_ret0"
n_l_sbusyt: .asciz "stand.start.busy_time_still400"
n_l_scancel1:.asciz "stand.cancel.ret1"
n_l_scancelt:.asciz "stand.cancel.time0"
n_l_scancela:.asciz "stand.cancel.inactive"
n_l_scanceli:.asciz "stand.cancel.ingredient_m1"
n_l_scancel2:.asciz "stand.cancel.again_ret0"

n_l_sfuel3: .asciz "stand.fuel3_ok"
n_l_sbad17: .asciz "stand.start.bad_ing17_ret0"
n_l_sbad17i:.asciz "stand.start.bad_ing17_ing_m1"
n_l_sbad17f:.asciz "stand.start.bad_ing17_fuel_kept3"
n_l_snoreact:.asciz "stand.start.no_reaction_ret2"
n_l_snoreactf:.asciz "stand.start.no_reaction_fuel_kept3"
n_l_snoreacta:.asciz "stand.start.no_reaction_inactive"
n_l_sset0a: .asciz "stand.prep.slot0_awkward"
n_l_sset1s: .asciz "stand.prep.slot1_swift15"
n_l_sset2l: .asciz "stand.prep.slot2_leaping10"
n_l_sstartf: .asciz "stand.ferment.start_ret1"
n_l_sstartf_f:.asciz "stand.ferment.fuel_after2"
n_l_sstartf_i:.asciz "stand.ferment.ingredient3"
n_l_sstartf_t:.asciz "stand.ferment.time400"
n_l_st100: .asciz "stand.ferment.tick100_rem300"
n_l_st299: .asciz "stand.ferment.tick299_rem1"
n_l_st1:   .asciz "stand.ferment.tick1_rem0"
n_l_sdone0: .asciz "stand.ferment.done_slot0_awkward1"
n_l_sdone1: .asciz "stand.ferment.done_slot1_slowness18"
n_l_sdone2: .asciz "stand.ferment.done_slot2_slowness18"
n_l_sdonei: .asciz "stand.ferment.done_ingredient_m1"
n_l_sdonea: .asciz "stand.ferment.done_inactive"
n_l_sdonef: .asciz "stand.ferment.done_fuel_still2"
n_l_sidle0: .asciz "stand.tick.idle_ret0"

n_l_sf0: .asciz "stand.emptyfuel.set0"
n_l_snof2: .asciz "stand.emptyfuel.start_ret0"
n_l_sf1: .asciz "stand.emptyfuel.set1"
n_l_smelon_start:.asciz "stand.melon.start_ret1"
n_l_smelon_f0:.asciz "stand.melon.fuel0"
n_l_smelon_tick:.asciz "stand.melon.tick400_rem0"
n_l_smelon_0:.asciz "stand.melon.slot0_heal20"
n_l_smelon_1:.asciz "stand.melon.slot1_heal20_kept"
n_l_smelon_2:.asciz "stand.melon.slot2_regen27_kept"
n_l_smelon_i:.asciz "stand.melon.ingredient_m1"

n_l_gun_prep1:.asciz "stand.gunpowder.prep1_heal20"
n_l_gun_prep2:.asciz "stand.gunpowder.prep2_awkward1"
n_l_gun_prep3:.asciz "stand.gunpowder.prep3_harm22"
n_l_gun_start:.asciz "stand.gunpowder.start_ret1"
n_l_gun_t399:.asciz "stand.gunpowder.tick399_rem1"
n_l_gun_t0:.asciz "stand.gunpowder.tick0_keeps1"
n_l_gun_tneg:.asciz "stand.gunpowder.tickneg_keeps1"
n_l_gun_t1:.asciz "stand.gunpowder.tick1_rem0"
n_l_gun_p0:.asciz "stand.gunpowder.done_potion60"
n_l_gun_p1:.asciz "stand.gunpowder.done_potion41"
n_l_gun_p2:.asciz "stand.gunpowder.done_potion62"
n_l_gun_f:.asciz "stand.gunpowder.fuel_before_ling0"

n_l_lin_start:.asciz "stand.lingering.start_ret1"
n_l_lin_t:.asciz "stand.lingering.tick400_rem0"
n_l_lin_p0:.asciz "stand.lingering.done_potion100"
n_l_lin_p1:.asciz "stand.lingering.done_potion81"
n_l_lin_p2:.asciz "stand.lingering.done_potion102"
n_l_lin_setf:.asciz "stand.lingering.set_fuel1"
n_l_lin_none:.asciz "stand.lingering.no_reaction_ret2"
n_l_lin_fk:.asciz "stand.lingering.fuel_kept1"

n_l_null_fuel:.asciz "stand.null.get_fuel_m1"
n_l_null_time:.asciz "stand.null.get_time_m1"
n_l_null_ing:.asciz "stand.null.get_ing_m1"
n_l_null_act:.asciz "stand.null.active0"
n_l_null_can:.asciz "stand.null.cancel0"
n_l_null_set:.asciz "stand.null.set_potion_reject"
n_l_null_get:.asciz "stand.null.get_potion_m1"

.section .text

.type t15l_pair, @function
# edi=potion, esi=ingredient, edx=expected, rcx=name
t15l_pair:
    push    rbx
    push    r12
    push    r13
    mov     ebx, edx
    mov     r12, rcx
    call    brewing_apply
    mov     edi, eax
    mov     esi, ebx
    mov     rdx, r12
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

.type t15l_val, @function
# edi=id, esi=expected, rdx=name
t15l_val:
    jmp     rt_check_eq

.global selftest15l_main
.type selftest15l_main, @function
selftest15l_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    sub     rsp, 16

    # validity
    xor     edi, edi
    call    brewing_potion_valid
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_val0]
    call    rt_check_eq
    mov     edi, 39
    call    brewing_potion_valid
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_val39]
    call    rt_check_eq
    mov     edi, 119
    call    brewing_potion_valid
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_val119]
    call    rt_check_eq
    mov     edi, 120
    call    brewing_potion_valid
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_val120]
    call    rt_check_eq
    mov     edi, -1
    call    brewing_potion_valid
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_valneg]
    call    rt_check_eq

    # water recipes
    xor     edi, edi
    xor     esi, esi
    mov     edx, 1
    lea     rcx, [rip + n_l_w0]
    call    t15l_pair
    xor     edi, edi
    mov     esi, 1
    mov     edx, 2
    lea     rcx, [rip + n_l_w1]
    call    t15l_pair
    xor     edi, edi
    mov     esi, 2
    mov     edx, 3
    lea     rcx, [rip + n_l_w2]
    call    t15l_pair
    xor     edi, edi
    mov     esi, 3
    mov     edx, 4
    lea     rcx, [rip + n_l_w3]
    call    t15l_pair
    xor     edi, edi
    mov     esi, 4
    mov     edx, 40
    lea     rcx, [rip + n_l_w4]
    call    t15l_pair
    xor     edi, edi
    mov     esi, 5
    mov     edx, -1
    lea     rcx, [rip + n_l_w5]
    call    t15l_pair

    # awkward recipes
    mov     edi, 1
    mov     esi, 6
    mov     edx, 15
    lea     rcx, [rip + n_l_a6]
    call    t15l_pair
    mov     edi, 1
    mov     esi, 7
    mov     edx, 10
    lea     rcx, [rip + n_l_a7]
    call    t15l_pair
    mov     edi, 1
    mov     esi, 8
    mov     edx, 20
    lea     rcx, [rip + n_l_a8]
    call    t15l_pair
    mov     edi, 1
    mov     esi, 9
    mov     edx, 24
    lea     rcx, [rip + n_l_a9]
    call    t15l_pair
    mov     edi, 1
    mov     esi, 10
    mov     edx, 27
    lea     rcx, [rip + n_l_a10]
    call    t15l_pair
    mov     edi, 1
    mov     esi, 11
    mov     edx, 13
    lea     rcx, [rip + n_l_a11]
    call    t15l_pair
    mov     edi, 1
    mov     esi, 12
    mov     edx, 30
    lea     rcx, [rip + n_l_a12]
    call    t15l_pair
    mov     edi, 1
    mov     esi, 13
    mov     edx, 6
    lea     rcx, [rip + n_l_a13]
    call    t15l_pair
    mov     edi, 1
    mov     esi, 14
    mov     edx, 36
    lea     rcx, [rip + n_l_a14]
    call    t15l_pair
    mov     edi, 1
    mov     esi, 15
    mov     edx, 33
    lea     rcx, [rip + n_l_a15]
    call    t15l_pair
    mov     edi, 1
    mov     esi, 16
    mov     edx, 38
    lea     rcx, [rip + n_l_a16]
    call    t15l_pair
    mov     edi, 1
    mov     esi, 1
    mov     edx, -1
    lea     rcx, [rip + n_l_a1]
    call    t15l_pair
    mov     edi, 1
    mov     esi, 4
    mov     edx, 41
    lea     rcx, [rip + n_l_a4]
    call    t15l_pair

    # redstone extensions
    mov     edi, 4
    mov     esi, 1
    mov     edx, 5
    lea     rcx, [rip + n_l_e1]
    call    t15l_pair
    mov     edi, 6
    mov     esi, 1
    mov     edx, 7
    lea     rcx, [rip + n_l_e2]
    call    t15l_pair
    mov     edi, 8
    mov     esi, 1
    mov     edx, 9
    lea     rcx, [rip + n_l_e3]
    call    t15l_pair
    mov     edi, 10
    mov     esi, 1
    mov     edx, 12
    lea     rcx, [rip + n_l_e4]
    call    t15l_pair
    mov     edi, 13
    mov     esi, 1
    mov     edx, 14
    lea     rcx, [rip + n_l_e5]
    call    t15l_pair
    mov     edi, 15
    mov     esi, 1
    mov     edx, 17
    lea     rcx, [rip + n_l_e6]
    call    t15l_pair
    mov     edi, 18
    mov     esi, 1
    mov     edx, 19
    lea     rcx, [rip + n_l_e7]
    call    t15l_pair
    mov     edi, 24
    mov     esi, 1
    mov     edx, 26
    lea     rcx, [rip + n_l_e8]
    call    t15l_pair
    mov     edi, 27
    mov     esi, 1
    mov     edx, 29
    lea     rcx, [rip + n_l_e9]
    call    t15l_pair
    mov     edi, 30
    mov     esi, 1
    mov     edx, 32
    lea     rcx, [rip + n_l_e10]
    call    t15l_pair
    mov     edi, 33
    mov     esi, 1
    mov     edx, 35
    lea     rcx, [rip + n_l_e11]
    call    t15l_pair
    mov     edi, 36
    mov     esi, 1
    mov     edx, 37
    lea     rcx, [rip + n_l_e12]
    call    t15l_pair
    mov     edi, 38
    mov     esi, 1
    mov     edx, 39
    lea     rcx, [rip + n_l_e13]
    call    t15l_pair

    # glowstone strengths
    mov     edi, 10
    mov     esi, 2
    mov     edx, 11
    lea     rcx, [rip + n_l_g1]
    call    t15l_pair
    mov     edi, 15
    mov     esi, 2
    mov     edx, 16
    lea     rcx, [rip + n_l_g2]
    call    t15l_pair
    mov     edi, 20
    mov     esi, 2
    mov     edx, 21
    lea     rcx, [rip + n_l_g3]
    call    t15l_pair
    mov     edi, 22
    mov     esi, 2
    mov     edx, 23
    lea     rcx, [rip + n_l_g4]
    call    t15l_pair
    mov     edi, 24
    mov     esi, 2
    mov     edx, 25
    lea     rcx, [rip + n_l_g5]
    call    t15l_pair
    mov     edi, 27
    mov     esi, 2
    mov     edx, 28
    lea     rcx, [rip + n_l_g6]
    call    t15l_pair
    mov     edi, 30
    mov     esi, 2
    mov     edx, 31
    lea     rcx, [rip + n_l_g7]
    call    t15l_pair
    mov     edi, 33
    mov     esi, 2
    mov     edx, 34
    lea     rcx, [rip + n_l_g8]
    call    t15l_pair

    # fermented corruptions
    mov     edi, 6
    mov     esi, 3
    mov     edx, 8
    lea     rcx, [rip + n_l_c1]
    call    t15l_pair
    mov     edi, 7
    mov     esi, 3
    mov     edx, 8
    lea     rcx, [rip + n_l_c2]
    call    t15l_pair
    mov     edi, 10
    mov     esi, 3
    mov     edx, 18
    lea     rcx, [rip + n_l_c3]
    call    t15l_pair
    mov     edi, 15
    mov     esi, 3
    mov     edx, 18
    lea     rcx, [rip + n_l_c4]
    call    t15l_pair
    mov     edi, 20
    mov     esi, 3
    mov     edx, 22
    lea     rcx, [rip + n_l_c5]
    call    t15l_pair
    mov     edi, 24
    mov     esi, 3
    mov     edx, 22
    lea     rcx, [rip + n_l_c6]
    call    t15l_pair
    mov     edi, 26
    mov     esi, 3
    mov     edx, 22
    lea     rcx, [rip + n_l_c7]
    call    t15l_pair

    # invalid combinations
    mov     edi, 4
    mov     esi, 2
    mov     edx, -1
    lea     rcx, [rip + n_l_bad1]
    call    t15l_pair
    mov     edi, 6
    mov     esi, 2
    mov     edx, -1
    lea     rcx, [rip + n_l_bad2]
    call    t15l_pair
    mov     edi, 20
    mov     esi, 1
    mov     edx, -1
    lea     rcx, [rip + n_l_bad3]
    call    t15l_pair
    mov     edi, 15
    mov     esi, 4
    mov     edx, 55
    lea     rcx, [rip + n_l_bad4]
    call    t15l_pair
    mov     edi, 55
    mov     esi, 5
    mov     edx, 95
    lea     rcx, [rip + n_l_bad5]
    call    t15l_pair
    mov     edi, 15
    mov     esi, 5
    mov     edx, -1
    lea     rcx, [rip + n_l_bad6]
    call    t15l_pair
    mov     edi, 55
    mov     esi, 4
    mov     edx, -1
    lea     rcx, [rip + n_l_bad7]
    call    t15l_pair
    mov     edi, 55
    mov     esi, 1
    mov     edx, -1
    lea     rcx, [rip + n_l_bad8]
    call    t15l_pair
    mov     edi, 40
    mov     esi, 5
    mov     edx, 80
    lea     rcx, [rip + n_l_bad9]
    call    t15l_pair
    mov     edi, 6
    mov     esi, 17
    mov     edx, -1
    lea     rcx, [rip + n_l_bad10]
    call    t15l_pair
    mov     edi, 6
    mov     esi, -1
    mov     edx, -1
    lea     rcx, [rip + n_l_bad11]
    call    t15l_pair
    mov     edi, 120
    mov     esi, 1
    mov     edx, -1
    lea     rcx, [rip + n_l_bad12]
    call    t15l_pair

    # base id / form predicates
    xor     edi, edi
    call    brewing_base_id
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_base0]
    call    rt_check_eq
    mov     edi, 39
    call    brewing_base_id
    mov     edi, eax
    mov     esi, 39
    lea     rdx, [rip + n_l_base39]
    call    rt_check_eq
    mov     edi, 40
    call    brewing_base_id
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_base40]
    call    rt_check_eq
    mov     edi, 79
    call    brewing_base_id
    mov     edi, eax
    mov     esi, 39
    lea     rdx, [rip + n_l_base79]
    call    rt_check_eq
    mov     edi, 80
    call    brewing_base_id
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_base80]
    call    rt_check_eq
    mov     edi, 119
    call    brewing_base_id
    mov     edi, eax
    mov     esi, 39
    lea     rdx, [rip + n_l_base119]
    call    rt_check_eq
    mov     edi, 120
    call    brewing_base_id
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_l_base120]
    call    rt_check_eq
    mov     edi, -1
    call    brewing_base_id
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_l_baseneg]
    call    rt_check_eq

    mov     edi, 39
    call    brewing_is_splash
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_sp0]
    call    rt_check_eq
    mov     edi, 40
    call    brewing_is_splash
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_sp1]
    call    rt_check_eq
    mov     edi, 79
    call    brewing_is_splash
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_sp2]
    call    rt_check_eq
    mov     edi, 80
    call    brewing_is_splash
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_sp3]
    call    rt_check_eq
    mov     edi, 120
    call    brewing_is_splash
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_sp4]
    call    rt_check_eq
    mov     edi, 79
    call    brewing_is_lingering
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_lg0]
    call    rt_check_eq
    mov     edi, 80
    call    brewing_is_lingering
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_lg1]
    call    rt_check_eq
    mov     edi, 119
    call    brewing_is_lingering
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_lg2]
    call    rt_check_eq
    mov     edi, 120
    call    brewing_is_lingering
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_lg3]
    call    rt_check_eq

    # durations
    xor     edi, edi
    call    brewing_duration
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_d0]
    call    rt_check_eq
    mov     edi, 6
    call    brewing_duration
    mov     edi, eax
    mov     esi, 3600
    lea     rdx, [rip + n_l_d6]
    call    rt_check_eq
    mov     edi, 7
    call    brewing_duration
    mov     edi, eax
    mov     esi, 9600
    lea     rdx, [rip + n_l_d7]
    call    rt_check_eq
    mov     edi, 11
    call    brewing_duration
    mov     edi, eax
    mov     esi, 1800
    lea     rdx, [rip + n_l_d11]
    call    rt_check_eq
    mov     edi, 15
    call    brewing_duration
    mov     edi, eax
    mov     esi, 3600
    lea     rdx, [rip + n_l_d15]
    call    rt_check_eq
    mov     edi, 16
    call    brewing_duration
    mov     edi, eax
    mov     esi, 1800
    lea     rdx, [rip + n_l_d16]
    call    rt_check_eq
    mov     edi, 33
    call    brewing_duration
    mov     edi, eax
    mov     esi, 400
    lea     rdx, [rip + n_l_d33]
    call    rt_check_eq
    mov     edi, 35
    call    brewing_duration
    mov     edi, eax
    mov     esi, 800
    lea     rdx, [rip + n_l_d35]
    call    rt_check_eq
    mov     edi, 39
    call    brewing_duration
    mov     edi, eax
    mov     esi, 4800
    lea     rdx, [rip + n_l_d39]
    call    rt_check_eq
    mov     edi, 46
    call    brewing_duration
    mov     edi, eax
    mov     esi, 2700
    lea     rdx, [rip + n_l_d46]
    call    rt_check_eq
    mov     edi, 47
    call    brewing_duration
    mov     edi, eax
    mov     esi, 7200
    lea     rdx, [rip + n_l_d47]
    call    rt_check_eq
    mov     edi, 86
    call    brewing_duration
    mov     edi, eax
    mov     esi, 900
    lea     rdx, [rip + n_l_d86]
    call    rt_check_eq
    mov     edi, 87
    call    brewing_duration
    mov     edi, eax
    mov     esi, 2400
    lea     rdx, [rip + n_l_d87]
    call    rt_check_eq
    mov     edi, 73
    call    brewing_duration
    mov     edi, eax
    mov     esi, 300
    lea     rdx, [rip + n_l_d73]
    call    rt_check_eq
    mov     edi, 113
    call    brewing_duration
    mov     edi, eax
    mov     esi, 100
    lea     rdx, [rip + n_l_d113]
    call    rt_check_eq
    mov     edi, 51
    call    brewing_duration
    mov     edi, eax
    mov     esi, 1350
    lea     rdx, [rip + n_l_d51]
    call    rt_check_eq
    mov     edi, 44
    call    brewing_duration
    mov     edi, eax
    mov     esi, 1350
    lea     rdx, [rip + n_l_d44]
    call    rt_check_eq
    mov     edi, 84
    call    brewing_duration
    mov     edi, eax
    mov     esi, 450
    lea     rdx, [rip + n_l_d84]
    call    rt_check_eq
    mov     edi, 21
    call    brewing_duration
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_d21]
    call    rt_check_eq
    mov     edi, 61
    call    brewing_duration
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_d61]
    call    rt_check_eq
    mov     edi, 101
    call    brewing_duration
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_d101]
    call    rt_check_eq
    mov     edi, 120
    call    brewing_duration
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_l_d120]
    call    rt_check_eq
    mov     edi, -1
    call    brewing_duration
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_l_dneg]
    call    rt_check_eq

    # amplifier
    mov     edi, 10
    call    brewing_amplifier
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_amp1]
    call    rt_check_eq
    mov     edi, 11
    call    brewing_amplifier
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_amp2]
    call    rt_check_eq
    mov     edi, 16
    call    brewing_amplifier
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_amp3]
    call    rt_check_eq
    mov     edi, 21
    call    brewing_amplifier
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_amp4]
    call    rt_check_eq
    mov     edi, 23
    call    brewing_amplifier
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_amp5]
    call    rt_check_eq
    mov     edi, 25
    call    brewing_amplifier
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_amp6]
    call    rt_check_eq
    mov     edi, 28
    call    brewing_amplifier
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_amp7]
    call    rt_check_eq
    mov     edi, 31
    call    brewing_amplifier
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_amp8]
    call    rt_check_eq
    mov     edi, 34
    call    brewing_amplifier
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_amp9]
    call    rt_check_eq
    mov     edi, 36
    call    brewing_amplifier
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_amp10]
    call    rt_check_eq
    mov     edi, 51
    call    brewing_amplifier
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_amp11]
    call    rt_check_eq
    mov     edi, 74
    call    brewing_amplifier
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_amp12]
    call    rt_check_eq
    mov     edi, 119
    call    brewing_amplifier
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_amp13]
    call    rt_check_eq
    mov     edi, 120
    call    brewing_amplifier
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_l_amp14]
    call    rt_check_eq
    mov     edi, -1
    call    brewing_amplifier
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_l_amp15]
    call    rt_check_eq

    # effect id
    xor     edi, edi
    call    brewing_effect_id
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_l_fx0]
    call    rt_check_eq
    mov     edi, 4
    call    brewing_effect_id
    mov     edi, eax
    mov     esi, 17
    lea     rdx, [rip + n_l_fx1]
    call    rt_check_eq
    mov     edi, 5
    call    brewing_effect_id
    mov     edi, eax
    mov     esi, 17
    lea     rdx, [rip + n_l_fx2]
    call    rt_check_eq
    mov     edi, 6
    call    brewing_effect_id
    mov     edi, eax
    mov     esi, 15
    lea     rdx, [rip + n_l_fx3]
    call    rt_check_eq
    mov     edi, 8
    call    brewing_effect_id
    mov     edi, eax
    mov     esi, 13
    lea     rdx, [rip + n_l_fx4]
    call    rt_check_eq
    mov     edi, 10
    call    brewing_effect_id
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + n_l_fx5]
    call    rt_check_eq
    mov     edi, 13
    call    brewing_effect_id
    mov     edi, eax
    mov     esi, 11
    lea     rdx, [rip + n_l_fx6]
    call    rt_check_eq
    mov     edi, 15
    call    brewing_effect_id
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_fx7]
    call    rt_check_eq
    mov     edi, 18
    call    brewing_effect_id
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_fx8]
    call    rt_check_eq
    mov     edi, 20
    call    brewing_effect_id
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_l_fx9]
    call    rt_check_eq
    mov     edi, 22
    call    brewing_effect_id
    mov     edi, eax
    mov     esi, 6
    lea     rdx, [rip + n_l_fx10]
    call    rt_check_eq
    mov     edi, 24
    call    brewing_effect_id
    mov     edi, eax
    mov     esi, 18
    lea     rdx, [rip + n_l_fx11]
    call    rt_check_eq
    mov     edi, 27
    call    brewing_effect_id
    mov     edi, eax
    mov     esi, 9
    lea     rdx, [rip + n_l_fx12]
    call    rt_check_eq
    mov     edi, 30
    call    brewing_effect_id
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_l_fx13]
    call    rt_check_eq
    mov     edi, 33
    call    brewing_effect_id
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + n_l_fx14]
    call    rt_check_eq
    mov     edi, 36
    call    brewing_effect_id
    mov     edi, eax
    mov     esi, 12
    lea     rdx, [rip + n_l_fx15]
    call    rt_check_eq
    mov     edi, 38
    call    brewing_effect_id
    mov     edi, eax
    mov     esi, 27
    lea     rdx, [rip + n_l_fx16]
    call    rt_check_eq
    mov     edi, 51
    call    brewing_effect_id
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + n_l_fx17]
    call    rt_check_eq
    mov     edi, 111
    call    brewing_effect_id
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_l_fx18]
    call    rt_check_eq
    mov     edi, 120
    call    brewing_effect_id
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_l_fx19]
    call    rt_check_eq

    # stand create & initial state
    call    brewing_stand_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_l_sc]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    brewing_stand_get_potion
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_sp0d]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    brewing_stand_get_potion
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_sp1d]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    call    brewing_stand_get_potion
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_sp2d]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    call    brewing_stand_get_potion
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_l_sp3d]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_ingredient
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_l_sing0]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_get_fuel
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_sfuel0]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_brew_time
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_stime0]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_is_active
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_sact0]
    call    rt_check_eq

    # set potions
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 15
    call    brewing_stand_set_potion
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_sset1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 6
    call    brewing_stand_set_potion
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_sset2]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    brewing_stand_get_potion
    mov     edi, eax
    mov     esi, 15
    lea     rdx, [rip + n_l_ssetg1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    call    brewing_stand_get_potion
    mov     edi, eax
    mov     esi, 6
    lea     rdx, [rip + n_l_ssetg2]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 4
    call    brewing_stand_set_potion
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_sset3]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 120
    call    brewing_stand_set_potion
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_sset120]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    brewing_stand_get_potion
    mov     edi, eax
    mov     esi, 15
    lea     rdx, [rip + n_l_ssetk]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, -1
    mov     edx, 4
    call    brewing_stand_set_potion
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_ssetneg]
    call    rt_check_eq

    # start without fuel
    mov     rdi, rbx
    mov     esi, 6
    call    brewing_stand_start
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_snofuel]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_ingredient
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_l_snofueli]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_brew_time
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_snofuelt]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    brewing_stand_set_fuel
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_sfuel1]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_get_fuel
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_sfuel1g]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 65
    call    brewing_stand_set_fuel
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_sfuel65]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    brewing_stand_start
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_sfuelok]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_get_fuel
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_sfuel0g]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_brew_time
    mov     edi, eax
    mov     esi, 400
    lea     rdx, [rip + n_l_stime400]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_is_active
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_sact1]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_ingredient
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_sing1]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    brewing_stand_result_at
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_l_sres0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    brewing_stand_result_at
    mov     edi, eax
    mov     esi, 17
    lea     rdx, [rip + n_l_sres1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    call    brewing_stand_result_at
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + n_l_sres2]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    call    brewing_stand_result_at
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_l_sres3]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 6
    call    brewing_stand_start
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_sbusy]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_brew_time
    mov     edi, eax
    mov     esi, 400
    lea     rdx, [rip + n_l_sbusyt]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_cancel
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_scancel1]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_brew_time
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_scancelt]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_is_active
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_scancela]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_ingredient
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_l_scanceli]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_cancel
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_scancel2]
    call    rt_check_eq

    mov     rdi, rbx
    mov     esi, 3
    call    brewing_stand_set_fuel
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_sfuel3]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 17
    call    brewing_stand_start
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_sbad17]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_ingredient
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_l_sbad17i]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_get_fuel
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_l_sbad17f]
    call    rt_check_eq
    # sugar on water/swiftness/night_vision -> no reaction
    mov     rdi, rbx
    mov     esi, 6
    call    brewing_stand_start
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_l_snoreact]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_get_fuel
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_l_snoreactf]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_is_active
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_snoreacta]
    call    rt_check_eq

    # fermented: awkward stays, swiftness->slowness, leaping->slowness
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 1
    call    brewing_stand_set_potion
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_sset0a]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 15
    call    brewing_stand_set_potion
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_sset1s]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 10
    call    brewing_stand_set_potion
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_sset2l]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    call    brewing_stand_start
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_sstartf]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_get_fuel
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_l_sstartf_f]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_ingredient
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_l_sstartf_i]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_brew_time
    mov     edi, eax
    mov     esi, 400
    lea     rdx, [rip + n_l_sstartf_t]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 100
    call    brewing_stand_tick
    mov     edi, eax
    mov     esi, 300
    lea     rdx, [rip + n_l_st100]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 299
    call    brewing_stand_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_st299]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    brewing_stand_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_st1]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    brewing_stand_get_potion
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_sdone0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    brewing_stand_get_potion
    mov     edi, eax
    mov     esi, 18
    lea     rdx, [rip + n_l_sdone1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    call    brewing_stand_get_potion
    mov     edi, eax
    mov     esi, 18
    lea     rdx, [rip + n_l_sdone2]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_ingredient
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_l_sdonei]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_is_active
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_sdonea]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_get_fuel
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_l_sdonef]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 50
    call    brewing_stand_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_sidle0]
    call    rt_check_eq

    # glistering melon: only awkward slot reacts; others stay
    mov     rdi, rbx
    xor     esi, esi
    call    brewing_stand_set_fuel
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_sf0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 6
    call    brewing_stand_start
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_snof2]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    brewing_stand_set_fuel
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_sf1]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 1
    call    brewing_stand_set_potion
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 20
    call    brewing_stand_set_potion
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 27
    call    brewing_stand_set_potion
    mov     rdi, rbx
    mov     esi, 8
    call    brewing_stand_start
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_smelon_start]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_get_fuel
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_smelon_f0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 400
    call    brewing_stand_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_smelon_tick]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    brewing_stand_get_potion
    mov     edi, eax
    mov     esi, 20
    lea     rdx, [rip + n_l_smelon_0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    brewing_stand_get_potion
    mov     edi, eax
    mov     esi, 20
    lea     rdx, [rip + n_l_smelon_1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    call    brewing_stand_get_potion
    mov     edi, eax
    mov     esi, 27
    lea     rdx, [rip + n_l_smelon_2]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_ingredient
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_l_smelon_i]
    call    rt_check_eq

    # gunpowder: 20->60, 1->41, 22->62
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 20
    call    brewing_stand_set_potion
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_gun_prep1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 1
    call    brewing_stand_set_potion
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_gun_prep2]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 22
    call    brewing_stand_set_potion
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_gun_prep3]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    brewing_stand_set_fuel
    mov     rdi, rbx
    mov     esi, 4
    call    brewing_stand_start
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_gun_start]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 399
    call    brewing_stand_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_gun_t399]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_get_fuel
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_gun_f]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    brewing_stand_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_gun_t0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, -5
    call    brewing_stand_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_gun_tneg]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    brewing_stand_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_gun_t1]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    brewing_stand_get_potion
    mov     edi, eax
    mov     esi, 60
    lea     rdx, [rip + n_l_gun_p0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    brewing_stand_get_potion
    mov     edi, eax
    mov     esi, 41
    lea     rdx, [rip + n_l_gun_p1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    call    brewing_stand_get_potion
    mov     edi, eax
    mov     esi, 62
    lea     rdx, [rip + n_l_gun_p2]
    call    rt_check_eq

    # dragon breath: splash -> lingering
    mov     rdi, rbx
    mov     esi, 1
    call    brewing_stand_set_fuel
    mov     rdi, rbx
    mov     esi, 5
    call    brewing_stand_start
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_lin_start]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 400
    call    brewing_stand_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_lin_t]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    brewing_stand_get_potion
    mov     edi, eax
    mov     esi, 100
    lea     rdx, [rip + n_l_lin_p0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    brewing_stand_get_potion
    mov     edi, eax
    mov     esi, 81
    lea     rdx, [rip + n_l_lin_p1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    call    brewing_stand_get_potion
    mov     edi, eax
    mov     esi, 102
    lea     rdx, [rip + n_l_lin_p2]
    call    rt_check_eq
    # second dragon breath on lingering pots -> no reaction, fuel kept
    mov     rdi, rbx
    mov     esi, 1
    call    brewing_stand_set_fuel
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_lin_setf]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 5
    call    brewing_stand_start
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_l_lin_none]
    call    rt_check_eq
    mov     rdi, rbx
    call    brewing_stand_get_fuel
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_l_lin_fk]
    call    rt_check_eq

    # null stand handling
    xor     edi, edi
    call    brewing_stand_get_fuel
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_l_null_fuel]
    call    rt_check_eq
    xor     edi, edi
    call    brewing_stand_brew_time
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_l_null_time]
    call    rt_check_eq
    xor     edi, edi
    call    brewing_stand_ingredient
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_l_null_ing]
    call    rt_check_eq
    xor     edi, edi
    call    brewing_stand_is_active
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_null_act]
    call    rt_check_eq
    xor     edi, edi
    call    brewing_stand_cancel
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_null_can]
    call    rt_check_eq
    xor     edi, edi
    xor     esi, esi
    mov     edx, 1
    call    brewing_stand_set_potion
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_l_null_set]
    call    rt_check_eq
    xor     edi, edi
    xor     esi, esi
    call    brewing_stand_get_potion
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_l_null_get]
    call    rt_check_eq

    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
