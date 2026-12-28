.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 16 batch E selftests: mob_effect, brewing_stand, sculk_catalyst, turtle_egg
# ---------------------------------------------------------------------------

.section .bss
.align 16
s16e_buf:  .skip 64
s16e_buf2: .skip 64

.section .rodata
# mob_effect
n_me_cre: .asciz "mob_effect.create.nonnull"
n_me_id:  .asciz "mob_effect.create.id1"
n_me_dur: .asciz "mob_effect.create.dur600"
n_me_amp: .asciz "mob_effect.create.amp2"
n_me_flg: .asciz "mob_effect.create.flags7"
n_me_amb: .asciz "mob_effect.is_ambient.1"
n_me_vis: .asciz "mob_effect.is_visible.1"
n_me_ico: .asciz "mob_effect.show_icon.1"
n_me_nct: .asciz "mob_effect.no_counter.0"
n_me_c0:  .asciz "mob_effect.create.id0_null"
n_me_c1025:.asciz "mob_effect.create.id1025_null"
n_me_cdn: .asciz "mob_effect.create.dur_neg_null"
n_me_cdmax:.asciz "mob_effect.create.dur_too_big_null"
n_me_camp:.asciz "mob_effect.create.amp256_null"
n_me_cflg:.asciz "mob_effect.create.flags16_null"
n_me_tk:  .asciz "mob_effect.tick.599"
n_me_tkn: .asciz "mob_effect.tick.null_m1"
n_me_exp0:.asciz "mob_effect.is_expired.600_0"
n_me_tk1: .asciz "mob_effect.tick.1_to_0"
n_me_exp1:.asciz "mob_effect.is_expired.0_1"
n_me_tk1b:.asciz "mob_effect.tick.at_0_stays0"
n_me_merge1:.asciz "mob_effect.merge.stronger_1"
n_me_ma2: .asciz "mob_effect.merge.amp2"
n_me_md80:.asciz "mob_effect.merge.dur80"
n_me_mf1: .asciz "mob_effect.merge.flags1"
n_me_merge2:.asciz "mob_effect.merge.longer_1"
n_me_md90:.asciz "mob_effect.merge.dur90"
n_me_mf2: .asciz "mob_effect.merge.flags2"
n_me_merge3:.asciz "mob_effect.merge.equal_strength_0"
n_me_merge4:.asciz "mob_effect.merge.id_mismatch_0"
n_me_mergen:.asciz "mob_effect.merge.null_0"
n_me_cpn: .asciz "mob_effect.copy.null_0"
n_me_cp:  .asciz "mob_effect.copy.ret1"
n_me_eq:  .asciz "mob_effect.copy.equals1"
n_me_eq0: .asciz "mob_effect.mutated.equals0"
n_me_cp2: .asciz "mob_effect.copy.back_ret1"
n_me_eqn: .asciz "mob_effect.equals.null_0"
n_me_gidn:.asciz "mob_effect.get_id.null_m1"
n_me_gdurn:.asciz "mob_effect.get_dur.null_m1"
n_me_gampn:.asciz "mob_effect.get_amp.null_m1"
n_me_gflgn:.asciz "mob_effect.get_flags.null_m1"
n_me_flagbn:.asciz "mob_effect.is_visible.null_m1"
n_me_expn:.asciz "mob_effect.is_expired.null_0"
n_me_sern:.asciz "mob_effect.ser.null_0"
n_me_serc:.asciz "mob_effect.ser.cap31_0"
n_me_ser: .asciz "mob_effect.ser.len32"
n_me_serm:.asciz "mob_effect.ser.magic"
n_me_seri:.asciz "mob_effect.ser.id2"
n_me_serd:.asciz "mob_effect.ser.dur90"
n_me_sera:.asciz "mob_effect.ser.amp2"
n_me_serf:.asciz "mob_effect.ser.flags2"
n_me_serr:.asciz "mob_effect.ser.reserved0"
n_me_serb1:.asciz "mob_effect.ser.id0_0"
n_me_serb2:.asciz "mob_effect.ser.id1025_0"
n_me_serb3:.asciz "mob_effect.ser.dur_neg_0"
n_me_serb4:.asciz "mob_effect.ser.dur_big_0"
n_me_serb5:.asciz "mob_effect.ser.amp256_0"
n_me_serb6:.asciz "mob_effect.ser.flags16_0"
n_me_den:.asciz "mob_effect.deser.len31_0"
n_me_dem:.asciz "mob_effect.deser.bad_magic_0"
n_me_de:  .asciz "mob_effect.deser.ok"
n_me_deeq:.asciz "mob_effect.deser.equals1"
n_me_deb1:.asciz "mob_effect.deser.id0_0"
n_me_deb2:.asciz "mob_effect.deser.id1025_0"
n_me_deb3:.asciz "mob_effect.deser.dur_neg_0"
n_me_deb4:.asciz "mob_effect.deser.dur_big_0"
n_me_deb5:.asciz "mob_effect.deser.amp256_0"
n_me_deb6:.asciz "mob_effect.deser.flags16_0"

# brewing_stand
n_br_cre: .asciz "brewing_stand.create.nonnull"
n_br_i0:  .asciz "brewing_stand.create.ingredient0"
n_br_p0:  .asciz "brewing_stand.create.potion0_0"
n_br_t0:  .asciz "brewing_stand.create.time0"
n_br_f0:  .asciz "brewing_stand.add_fuel.5_ret5"
n_br_ai0: .asciz "brewing_stand.add_ingredient.0_0"
n_br_aibig:.asciz "brewing_stand.add_ingredient.32768_0"
n_br_ai:  .asciz "brewing_stand.add_ingredient.7_1"
n_br_gi7: .asciz "brewing_stand.get_ingredient.7"
n_br_aidup:.asciz "brewing_stand.add_ingredient.dup_0"
n_br_clr:.asciz "brewing_stand.clear_ingredient.1"
n_br_clr0:.asciz "brewing_stand.clear_ingredient.second_0"
n_br_ai2: .asciz "brewing_stand.add_ingredient.again_1"
n_br_afnul:.asciz "brewing_stand.add_fuel.null_m1"
n_br_af0:.asciz "brewing_stand.add_fuel.zero_m1"
n_br_af5:.asciz "brewing_stand.add_fuel.5_5"
n_br_afclamp:.asciz "brewing_stand.add_fuel.clamp64"
n_br_sp3:.asciz "brewing_stand.set_potion.slot3_0"
n_br_spn:.asciz "brewing_stand.set_potion.neg_0"
n_br_spbig:.asciz "brewing_stand.set_potion.32768_0"
n_br_sp0:.asciz "brewing_stand.set_potion.10_1"
n_br_sp2:.asciz "brewing_stand.set_potion.30_1"
n_br_gp10:.asciz "brewing_stand.get_potion.slot0_10"
n_br_gp30:.asciz "brewing_stand.get_potion.slot2_30"
n_br_gpbad:.asciz "brewing_stand.get_potion.slot4_m1"
n_br_can1:.asciz "brewing_stand.can_brew.1"
n_br_start:.asciz "brewing_stand.start_brew.1"
n_br_t400:.asciz "brewing_stand.get_brew_time.400"
n_br_can0:.asciz "brewing_stand.can_brew.while_brewing_0"
n_br_start0:.asciz "brewing_stand.start_brew.again_0"
n_br_tk0: .asciz "brewing_stand.tick.2_to_1_0"
n_br_t1:  .asciz "brewing_stand.get_brew_time.1"
n_br_tk1: .asciz "brewing_stand.tick.finish_1"
n_br_ging0:.asciz "brewing_stand.finish.ingredient0"
n_br_f63: .asciz "brewing_stand.finish.fuel63"
n_br_tk0b:.asciz "brewing_stand.tick.idle_0"
n_br_tkn: .asciz "brewing_stand.tick.null_m1"
n_br_clr0b:.asciz "brewing_stand.clear_ingredient.empty_0"
n_br_cpn: .asciz "brewing_stand.copy.null_0"
n_br_cp:  .asciz "brewing_stand.copy.ret1"
n_br_eq:  .asciz "brewing_stand.copy.equals1"
n_br_eq0: .asciz "brewing_stand.mutated.equals0"
n_br_cp2: .asciz "brewing_stand.copy.back_ret1"
n_br_sern:.asciz "brewing_stand.ser.null_0"
n_br_serc:.asciz "brewing_stand.ser.cap39_0"
n_br_ser: .asciz "brewing_stand.ser.len40"
n_br_serm:.asciz "brewing_stand.ser.magic"
n_br_seri:.asciz "brewing_stand.ser.ing7"
n_br_serp0:.asciz "brewing_stand.ser.pot0_10"
n_br_serp1:.asciz "brewing_stand.ser.pot1_0"
n_br_serp2:.asciz "brewing_stand.ser.pot2_30"
n_br_serf:.asciz "brewing_stand.ser.fuel3"
n_br_sert:.asciz "brewing_stand.ser.time0"
n_br_serr:.asciz "brewing_stand.ser.reserved0"
n_br_serb1:.asciz "brewing_stand.ser.ing_neg_0"
n_br_serb2:.asciz "brewing_stand.ser.fuel65_0"
n_br_serb3:.asciz "brewing_stand.ser.time401_0"
n_br_serb4:.asciz "brewing_stand.ser.time5_no_ing_0"
n_br_serb5:.asciz "brewing_stand.ser.time5_no_fuel_0"
n_br_serb6:.asciz "brewing_stand.ser.time5_no_potion_0"
n_br_den:.asciz "brewing_stand.deser.len39_0"
n_br_dem:.asciz "brewing_stand.deser.bad_magic_0"
n_br_de:  .asciz "brewing_stand.deser.ok"
n_br_deeq:.asciz "brewing_stand.deser.equals1"
n_br_deb1:.asciz "brewing_stand.deser.ing32768_0"
n_br_deb2:.asciz "brewing_stand.deser.pot_neg_0"
n_br_deb3:.asciz "brewing_stand.deser.fuel65_0"
n_br_deb4:.asciz "brewing_stand.deser.time401_0"
n_br_deb5:.asciz "brewing_stand.deser.time5_no_ing_0"
n_br_deb6:.asciz "brewing_stand.deser.time5_no_fuel_0"
n_br_deb7:.asciz "brewing_stand.deser.time5_no_potion_0"

# sculk_catalyst
n_scc_cre: .asciz "sculk_catalyst.create.nonnull"
n_scc_b0:  .asciz "sculk_catalyst.create.bloom0"
n_scc_p0:  .asciz "sculk_catalyst.create.phase0"
n_scc_t0:  .asciz "sculk_catalyst.create.ticks0"
n_scc_tk0: .asciz "sculk_catalyst.tick.idle_0"
n_scc_bl:  .asciz "sculk_catalyst.bloom.ret1"
n_scc_b1:  .asciz "sculk_catalyst.get_bloom.1"
n_scc_p1:  .asciz "sculk_catalyst.get_phase.1"
n_scc_t100:.asciz "sculk_catalyst.get_ticks.100"
n_scc_bl2: .asciz "sculk_catalyst.bloom.already_0"
n_scc_tk1: .asciz "sculk_catalyst.tick.countdown_0"
n_scc_t99: .asciz "sculk_catalyst.get_ticks.99"
n_scc_cpn: .asciz "sculk_catalyst.copy.null_0"
n_scc_cp:  .asciz "sculk_catalyst.copy.ret1"
n_scc_eq:  .asciz "sculk_catalyst.copy.equals1"
n_scc_eq0: .asciz "sculk_catalyst.mutated.equals0"
n_scc_cp2: .asciz "sculk_catalyst.copy.back_ret1"
n_scc_tr1: .asciz "sculk_catalyst.tick.phase1_to_2_1"
n_scc_p2:  .asciz "sculk_catalyst.get_phase.2"
n_scc_t60: .asciz "sculk_catalyst.get_ticks.60"
n_scc_b1b: .asciz "sculk_catalyst.get_bloom.1_phase2"
n_scc_tr2: .asciz "sculk_catalyst.tick.phase2_to_0_1"
n_scc_p0b: .asciz "sculk_catalyst.get_phase.0_after"
n_scc_b0b: .asciz "sculk_catalyst.get_bloom.0_after"
n_scc_t0b: .asciz "sculk_catalyst.get_ticks.0_after"
n_scc_tkn: .asciz "sculk_catalyst.tick.null_m1"
n_scc_sern:.asciz "sculk_catalyst.ser.null_0"
n_scc_serc:.asciz "sculk_catalyst.ser.cap23_0"
n_scc_ser: .asciz "sculk_catalyst.ser.len24"
n_scc_serm:.asciz "sculk_catalyst.ser.magic"
n_scc_serb:.asciz "sculk_catalyst.ser.bloom1"
n_scc_serp:.asciz "sculk_catalyst.ser.phase1"
n_scc_serp2:.asciz "sculk_catalyst.ser.phase2"
n_scc_sert:.asciz "sculk_catalyst.ser.ticks100"
n_scc_serr:.asciz "sculk_catalyst.ser.reserved0"
n_scc_serb1:.asciz "sculk_catalyst.ser.bloom2_0"
n_scc_serb2:.asciz "sculk_catalyst.ser.phase3_0"
n_scc_serb3:.asciz "sculk_catalyst.ser.ticks201_0"
n_scc_serb4:.asciz "sculk_catalyst.ser.bloom0_phase1_0"
n_scc_serb5:.asciz "sculk_catalyst.ser.phase1_ticks0_0"
n_scc_serb6:.asciz "sculk_catalyst.ser.bloom1_phase0_ticks0_valid"
n_scc_den:.asciz "sculk_catalyst.deser.len23_0"
n_scc_dem:.asciz "sculk_catalyst.deser.bad_magic_0"
n_scc_de:  .asciz "sculk_catalyst.deser.ok"
n_scc_deeq:.asciz "sculk_catalyst.deser.equals1"
n_scc_deb1:.asciz "sculk_catalyst.deser.bloom2_0"
n_scc_deb2:.asciz "sculk_catalyst.deser.phase3_0"
n_scc_deb3:.asciz "sculk_catalyst.deser.ticks201_0"
n_scc_deb4:.asciz "sculk_catalyst.deser.bloom0_phase1_0"
n_scc_deb5:.asciz "sculk_catalyst.deser.phase1_ticks0_0"

# turtle_egg
n_te_cre: .asciz "turtle_egg.create.nonnull"
n_te_e1:  .asciz "turtle_egg.create.eggs1"
n_te_h0:  .asciz "turtle_egg.create.hatch0"
n_te_tk0: .asciz "turtle_egg.tick.ret0"
n_te_h1:  .asciz "turtle_egg.get_hatch.1"
n_te_rd0: .asciz "turtle_egg.is_ready.hatch1_0"
n_te_tk0b:.asciz "turtle_egg.tick.second_ret0"
n_te_h2:  .asciz "turtle_egg.get_hatch.2"
n_te_rd1: .asciz "turtle_egg.is_ready.hatch2_1"
n_te_tk1: .asciz "turtle_egg.tick.hatch_ret1"
n_te_h0b: .asciz "turtle_egg.tick.hatch_resets0"
n_te_rd0b:.asciz "turtle_egg.is_ready.after_0"
n_te_se0: .asciz "turtle_egg.set_eggs.0_0"
n_te_se5: .asciz "turtle_egg.set_eggs.5_0"
n_te_se3: .asciz "turtle_egg.set_eggs.3_1"
n_te_g3:  .asciz "turtle_egg.get_eggs.3"
n_te_sen: .asciz "turtle_egg.set_eggs.null_0"
n_te_tkn: .asciz "turtle_egg.tick.null_m1"
n_te_gen: .asciz "turtle_egg.get_eggs.null_m1"
n_te_ghn: .asciz "turtle_egg.get_hatch.null_m1"
n_te_rdn: .asciz "turtle_egg.is_ready.null_0"
n_te_cpn: .asciz "turtle_egg.copy.null_0"
n_te_cp:  .asciz "turtle_egg.copy.ret1"
n_te_eq:  .asciz "turtle_egg.copy.equals1"
n_te_eq0: .asciz "turtle_egg.mutated.equals0"
n_te_cp2: .asciz "turtle_egg.copy.back_ret1"
n_te_sern:.asciz "turtle_egg.ser.null_0"
n_te_serc:.asciz "turtle_egg.ser.cap15_0"
n_te_ser: .asciz "turtle_egg.ser.len16"
n_te_serm:.asciz "turtle_egg.ser.magic"
n_te_sere:.asciz "turtle_egg.ser.eggs3"
n_te_serh:.asciz "turtle_egg.ser.hatch0"
n_te_serr:.asciz "turtle_egg.ser.reserved0"
n_te_serb1:.asciz "turtle_egg.ser.eggs0_0"
n_te_serb2:.asciz "turtle_egg.ser.eggs5_0"
n_te_serb3:.asciz "turtle_egg.ser.hatch3_0"
n_te_den:.asciz "turtle_egg.deser.len15_0"
n_te_dem:.asciz "turtle_egg.deser.bad_magic_0"
n_te_de:  .asciz "turtle_egg.deser.ok"
n_te_deeq:.asciz "turtle_egg.deser.equals1"
n_te_deb1:.asciz "turtle_egg.deser.eggs0_0"
n_te_deb2:.asciz "turtle_egg.deser.eggs5_0"
n_te_deb3:.asciz "turtle_egg.deser.hatch3_0"
n_te_clr:.asciz "turtle_egg.clear.resets_eggs1"

# sculk_shrieker
n_sh_cre: .asciz "sculk_shrieker.create.nonnull"
n_sh_s0: .asciz "sculk_shrieker.create.shrieking0"
n_sh_w0: .asciz "sculk_shrieker.create.warning0"
n_sh_c0: .asciz "sculk_shrieker.create.cooldown0"
n_sh_act0: .asciz "sculk_shrieker.is_active.0"
n_sh_tk0: .asciz "sculk_shrieker.tick.idle_0"
n_sh_trn: .asciz "sculk_shrieker.trigger.null_0"
n_sh_tr0: .asciz "sculk_shrieker.trigger.warn0_0"
n_sh_tr4: .asciz "sculk_shrieker.trigger.warn4_0"
n_sh_tr: .asciz "sculk_shrieker.trigger.2_ret1"
n_sh_s1: .asciz "sculk_shrieker.get_shrieking.1"
n_sh_w2: .asciz "sculk_shrieker.get_warning.2"
n_sh_c200: .asciz "sculk_shrieker.get_cooldown.200"
n_sh_trdup: .asciz "sculk_shrieker.trigger.dup_0"
n_sh_act1: .asciz "sculk_shrieker.is_active.1"
n_sh_tk1: .asciz "sculk_shrieker.tick.countdown_0"
n_sh_c199: .asciz "sculk_shrieker.get_cooldown.199"
n_sh_fin: .asciz "sculk_shrieker.tick.finish_ret1"
n_sh_s0b: .asciz "sculk_shrieker.finish.shrieking0"
n_sh_w0b: .asciz "sculk_shrieker.finish.warning0"
n_sh_c0b: .asciz "sculk_shrieker.finish.cooldown0"
n_sh_tk0b: .asciz "sculk_shrieker.tick.finished_idle_0"
n_sh_cpn: .asciz "sculk_shrieker.copy.null_0"
n_sh_cp: .asciz "sculk_shrieker.copy.ret1"
n_sh_eq: .asciz "sculk_shrieker.copy.equals1"
n_sh_eq0: .asciz "sculk_shrieker.mutated.equals0"
n_sh_cp2: .asciz "sculk_shrieker.copy.back_ret1"
n_sh_eqn: .asciz "sculk_shrieker.equals.null_0"
n_sh_gshn: .asciz "sculk_shrieker.get_shrieking.null_m1"
n_sh_gwn: .asciz "sculk_shrieker.get_warning.null_m1"
n_sh_gcn: .asciz "sculk_shrieker.get_cooldown.null_m1"
n_sh_actn: .asciz "sculk_shrieker.is_active.null_0"
n_sh_sern: .asciz "sculk_shrieker.ser.null_0"
n_sh_serc: .asciz "sculk_shrieker.ser.cap23_0"
n_sh_ser: .asciz "sculk_shrieker.ser.len24"
n_sh_serm: .asciz "sculk_shrieker.ser.magic"
n_sh_sers: .asciz "sculk_shrieker.ser.shrieking1"
n_sh_serw: .asciz "sculk_shrieker.ser.warning3"
n_sh_serc199: .asciz "sculk_shrieker.ser.cooldown199"
n_sh_serr: .asciz "sculk_shrieker.ser.reserved0"
n_sh_serb1: .asciz "sculk_shrieker.ser.shrieking2_0"
n_sh_serb2: .asciz "sculk_shrieker.ser.warning4_0"
n_sh_serb3: .asciz "sculk_shrieker.ser.cooldown201_0"
n_sh_serb4: .asciz "sculk_shrieker.ser.idle_with_warning_0"
n_sh_serb5: .asciz "sculk_shrieker.ser.active_cooldown0_0"
n_sh_serb6: .asciz "sculk_shrieker.ser.active_warning0_0"
n_sh_den: .asciz "sculk_shrieker.deser.len23_0"
n_sh_dem: .asciz "sculk_shrieker.deser.bad_magic_0"
n_sh_de: .asciz "sculk_shrieker.deser.ok"
n_sh_deeq: .asciz "sculk_shrieker.deser.equals1"
n_sh_deb1: .asciz "sculk_shrieker.deser.shrieking2_0"
n_sh_deb2: .asciz "sculk_shrieker.deser.warning4_0"
n_sh_deb3: .asciz "sculk_shrieker.deser.cooldown201_0"
n_sh_deb4: .asciz "sculk_shrieker.deser.idle_with_warning_0"
n_sh_deb5: .asciz "sculk_shrieker.deser.active_cooldown0_0"
n_sh_deb6: .asciz "sculk_shrieker.deser.active_warning0_0"

.section .text

.type t16e_chk, @function
t16e_chk:
    jmp     rt_check_eq

.global selftest16e_main
.type selftest16e_main, @function
selftest16e_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ================================ mob_effect ================================
    mov     edi, 1
    mov     esi, 600
    mov     edx, 2
    mov     ecx, 7
    call    mob_effect_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_me_cre]
    call    t16e_chk
    mov     rdi, rbx
    call    mob_effect_get_effect_id
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_me_id]
    call    t16e_chk
    mov     rdi, rbx
    call    mob_effect_get_duration
    mov     edi, eax
    mov     esi, 600
    lea     rdx, [rip + n_me_dur]
    call    t16e_chk
    mov     rdi, rbx
    call    mob_effect_get_amplifier
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_me_amp]
    call    t16e_chk
    mov     rdi, rbx
    call    mob_effect_get_flags
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + n_me_flg]
    call    t16e_chk
    mov     rdi, rbx
    call    mob_effect_is_ambient
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_me_amb]
    call    t16e_chk
    mov     rdi, rbx
    call    mob_effect_is_visible
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_me_vis]
    call    t16e_chk
    mov     rdi, rbx
    call    mob_effect_show_icon
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_me_ico]
    call    t16e_chk
    mov     rdi, rbx
    call    mob_effect_no_counter
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_me_nct]
    call    t16e_chk
    xor     edi, edi
    mov     esi, 10
    xor     edx, edx
    xor     ecx, ecx
    call    mob_effect_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_me_c0]
    call    t16e_chk
    mov     edi, 1025
    mov     esi, 10
    xor     edx, edx
    xor     ecx, ecx
    call    mob_effect_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_me_c1025]
    call    t16e_chk
    mov     edi, 1
    mov     esi, -1
    xor     edx, edx
    xor     ecx, ecx
    call    mob_effect_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_me_cdn]
    call    t16e_chk
    mov     edi, 1
    mov     esi, 1000001
    xor     edx, edx
    xor     ecx, ecx
    call    mob_effect_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_me_cdmax]
    call    t16e_chk
    mov     edi, 1
    mov     esi, 10
    mov     edx, 256
    xor     ecx, ecx
    call    mob_effect_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_me_camp]
    call    t16e_chk
    mov     edi, 1
    mov     esi, 10
    xor     edx, edx
    mov     ecx, 16
    call    mob_effect_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_me_cflg]
    call    t16e_chk
    mov     rdi, rbx
    call    mob_effect_tick
    mov     edi, eax
    mov     esi, 599
    lea     rdx, [rip + n_me_tk]
    call    t16e_chk
    xor     edi, edi
    call    mob_effect_tick
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_me_tkn]
    call    t16e_chk
    mov     rdi, rbx
    call    mob_effect_is_expired
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_me_exp0]
    call    t16e_chk
    mov     edi, 1
    mov     esi, 1
    xor     edx, edx
    xor     ecx, ecx
    call    mob_effect_create
    mov     r12, rax
    mov     rdi, r12
    call    mob_effect_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_me_tk1]
    call    t16e_chk
    mov     rdi, r12
    call    mob_effect_is_expired
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_me_exp1]
    call    t16e_chk
    mov     rdi, r12
    call    mob_effect_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_me_tk1b]
    call    t16e_chk
    # merge objects
    mov     edi, 2
    mov     esi, 100
    mov     edx, 1
    xor     ecx, ecx
    call    mob_effect_create
    mov     rbx, rax
    mov     edi, 2
    mov     esi, 80
    mov     edx, 2
    mov     ecx, 1
    call    mob_effect_create
    mov     r12, rax
    mov     edi, 2
    mov     esi, 90
    mov     edx, 2
    mov     ecx, 2
    call    mob_effect_create
    mov     r13, rax
    mov     edi, 2
    mov     esi, 90
    mov     edx, 2
    mov     ecx, 2
    call    mob_effect_create
    mov     r14, rax
    mov     edi, 3
    mov     esi, 999
    mov     edx, 5
    xor     ecx, ecx
    call    mob_effect_create
    mov     r15, rax
    mov     rdi, rbx
    mov     rsi, r12
    call    mob_effect_merge
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_me_merge1]
    call    t16e_chk
    mov     rdi, rbx
    call    mob_effect_get_amplifier
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_me_ma2]
    call    t16e_chk
    mov     rdi, rbx
    call    mob_effect_get_duration
    mov     edi, eax
    mov     esi, 80
    lea     rdx, [rip + n_me_md80]
    call    t16e_chk
    mov     rdi, rbx
    call    mob_effect_get_flags
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_me_mf1]
    call    t16e_chk
    mov     rdi, rbx
    mov     rsi, r13
    call    mob_effect_merge
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_me_merge2]
    call    t16e_chk
    mov     rdi, rbx
    call    mob_effect_get_duration
    mov     edi, eax
    mov     esi, 90
    lea     rdx, [rip + n_me_md90]
    call    t16e_chk
    mov     rdi, rbx
    call    mob_effect_get_flags
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_me_mf2]
    call    t16e_chk
    mov     rdi, rbx
    mov     rsi, r14
    call    mob_effect_merge
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_me_merge3]
    call    t16e_chk
    mov     rdi, rbx
    mov     rsi, r15
    call    mob_effect_merge
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_me_merge4]
    call    t16e_chk
    xor     edi, edi
    mov     rsi, rbx
    call    mob_effect_merge
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_me_mergen]
    call    t16e_chk
    # copy/equals use r14 as target
    xor     edi, edi
    mov     rsi, rbx
    call    mob_effect_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_me_cpn]
    call    t16e_chk
    mov     rdi, r14
    mov     rsi, rbx
    call    mob_effect_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_me_cp]
    call    t16e_chk
    mov     rdi, r14
    mov     rsi, rbx
    call    mob_effect_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_me_eq]
    call    t16e_chk
    mov     rdi, r14
    call    mob_effect_tick
    mov     rdi, r14
    mov     rsi, rbx
    call    mob_effect_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_me_eq0]
    call    t16e_chk
    mov     rdi, r14
    mov     rsi, rbx
    call    mob_effect_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_me_cp2]
    call    t16e_chk
    xor     edi, edi
    mov     rsi, rbx
    call    mob_effect_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_me_eqn]
    call    t16e_chk
    xor     edi, edi
    call    mob_effect_get_effect_id
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_me_gidn]
    call    t16e_chk
    xor     edi, edi
    call    mob_effect_get_duration
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_me_gdurn]
    call    t16e_chk
    xor     edi, edi
    call    mob_effect_get_amplifier
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_me_gampn]
    call    t16e_chk
    xor     edi, edi
    call    mob_effect_get_flags
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_me_gflgn]
    call    t16e_chk
    xor     edi, edi
    call    mob_effect_is_visible
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_me_flagbn]
    call    t16e_chk
    xor     edi, edi
    call    mob_effect_is_expired
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_me_expn]
    call    t16e_chk
    # serialize rbx id2 dur90 amp2 flags2
    xor     edi, edi
    lea     rsi, [rip + s16e_buf]
    mov     edx, 32
    call    mob_effect_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_me_sern]
    call    t16e_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16e_buf]
    mov     edx, 31
    call    mob_effect_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_me_serc]
    call    t16e_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16e_buf]
    mov     edx, 32
    call    mob_effect_serialize
    mov     edi, eax
    mov     esi, 32
    lea     rdx, [rip + n_me_ser]
    call    t16e_chk
    mov     edi, dword ptr [rip + s16e_buf]
    mov     esi, 0x3146454D
    lea     rdx, [rip + n_me_serm]
    call    t16e_chk
    mov     edi, dword ptr [rip + s16e_buf + 4]
    mov     esi, 2
    lea     rdx, [rip + n_me_seri]
    call    t16e_chk
    mov     edi, dword ptr [rip + s16e_buf + 8]
    mov     esi, 90
    lea     rdx, [rip + n_me_serd]
    call    t16e_chk
    mov     edi, dword ptr [rip + s16e_buf + 12]
    mov     esi, 2
    lea     rdx, [rip + n_me_sera]
    call    t16e_chk
    mov     edi, dword ptr [rip + s16e_buf + 16]
    mov     esi, 2
    lea     rdx, [rip + n_me_serf]
    call    t16e_chk
    mov     edi, dword ptr [rip + s16e_buf + 20]
    xor     esi, esi
    lea     rdx, [rip + n_me_serr]
    call    t16e_chk
    mov     edi, dword ptr [rip + s16e_buf + 28]
    xor     esi, esi
    lea     rdx, [rip + n_me_serr]
    call    t16e_chk
    # invalid serialize r15 (currently valid id3...), copy rbx first
    mov     rdi, r15
    mov     rsi, rbx
    call    mob_effect_copy
    mov     dword ptr [r15 + 0], 0
    mov     rdi, r15
    lea     rsi, [rip + s16e_buf2]
    mov     edx, 32
    call    mob_effect_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_me_serb1]
    call    t16e_chk
    mov     dword ptr [r15 + 0], 1025
    mov     rdi, r15
    lea     rsi, [rip + s16e_buf2]
    mov     edx, 32
    call    mob_effect_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_me_serb2]
    call    t16e_chk
    mov     dword ptr [r15 + 0], 2
    mov     dword ptr [r15 + 4], -1
    mov     rdi, r15
    lea     rsi, [rip + s16e_buf2]
    mov     edx, 32
    call    mob_effect_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_me_serb3]
    call    t16e_chk
    mov     dword ptr [r15 + 4], 1000001
    mov     rdi, r15
    lea     rsi, [rip + s16e_buf2]
    mov     edx, 32
    call    mob_effect_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_me_serb4]
    call    t16e_chk
    mov     dword ptr [r15 + 4], 90
    mov     dword ptr [r15 + 8], 256
    mov     rdi, r15
    lea     rsi, [rip + s16e_buf2]
    mov     edx, 32
    call    mob_effect_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_me_serb5]
    call    t16e_chk
    mov     dword ptr [r15 + 8], 2
    mov     dword ptr [r15 + 12], 16
    mov     rdi, r15
    lea     rsi, [rip + s16e_buf2]
    mov     edx, 32
    call    mob_effect_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_me_serb6]
    call    t16e_chk
    # deser
    lea     rdi, [rip + s16e_buf]
    mov     esi, 31
    call    mob_effect_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_me_den]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf2]
    lea     rsi, [rip + s16e_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16e_buf2], 0x3146454E
    lea     rdi, [rip + s16e_buf2]
    mov     esi, 32
    call    mob_effect_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_me_dem]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf]
    mov     esi, 32
    call    mob_effect_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_me_de]
    call    t16e_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    mob_effect_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_me_deeq]
    call    t16e_chk
    # invalid deser variants
    lea     rdi, [rip + s16e_buf2]
    lea     rsi, [rip + s16e_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16e_buf2 + 4], 0
    lea     rdi, [rip + s16e_buf2]
    mov     esi, 32
    call    mob_effect_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_me_deb1]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf2]
    lea     rsi, [rip + s16e_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16e_buf2 + 4], 1025
    lea     rdi, [rip + s16e_buf2]
    mov     esi, 32
    call    mob_effect_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_me_deb2]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf2]
    lea     rsi, [rip + s16e_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16e_buf2 + 8], -1
    lea     rdi, [rip + s16e_buf2]
    mov     esi, 32
    call    mob_effect_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_me_deb3]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf2]
    lea     rsi, [rip + s16e_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16e_buf2 + 8], 1000001
    lea     rdi, [rip + s16e_buf2]
    mov     esi, 32
    call    mob_effect_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_me_deb4]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf2]
    lea     rsi, [rip + s16e_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16e_buf2 + 12], 256
    lea     rdi, [rip + s16e_buf2]
    mov     esi, 32
    call    mob_effect_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_me_deb5]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf2]
    lea     rsi, [rip + s16e_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16e_buf2 + 16], 16
    lea     rdi, [rip + s16e_buf2]
    mov     esi, 32
    call    mob_effect_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_me_deb6]
    call    t16e_chk

# ============================== sculk_shrieker ==============================
    call    sculk_shrieker_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sh_cre]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_shrieker_get_shrieking
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sh_s0]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_shrieker_get_warning
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sh_w0]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_shrieker_get_cooldown
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sh_c0]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_shrieker_is_active
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sh_act0]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_shrieker_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sh_tk0]
    call    t16e_chk
    xor     edi, edi
    mov     esi, 2
    call    sculk_shrieker_trigger
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sh_trn]
    call    t16e_chk
    mov     rdi, rbx
    xor     esi, esi
    call    sculk_shrieker_trigger
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sh_tr0]
    call    t16e_chk
    mov     rdi, rbx
    mov     esi, 4
    call    sculk_shrieker_trigger
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sh_tr4]
    call    t16e_chk
    mov     rdi, rbx
    mov     esi, 2
    call    sculk_shrieker_trigger
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sh_tr]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_shrieker_get_shrieking
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sh_s1]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_shrieker_get_warning
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_sh_w2]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_shrieker_get_cooldown
    mov     edi, eax
    mov     esi, 200
    lea     rdx, [rip + n_sh_c200]
    call    t16e_chk
    mov     rdi, rbx
    mov     esi, 2
    call    sculk_shrieker_trigger
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sh_trdup]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_shrieker_is_active
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sh_act1]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_shrieker_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sh_tk1]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_shrieker_get_cooldown
    mov     edi, eax
    mov     esi, 199
    lea     rdx, [rip + n_sh_c199]
    call    t16e_chk
    mov     dword ptr [rbx + 8], 1
    mov     rdi, rbx
    call    sculk_shrieker_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sh_fin]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_shrieker_get_shrieking
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sh_s0b]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_shrieker_get_warning
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sh_w0b]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_shrieker_get_cooldown
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sh_c0b]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_shrieker_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sh_tk0b]
    call    t16e_chk
    # copy/equals r12 with active state
    mov     rdi, rbx
    mov     esi, 3
    call    sculk_shrieker_trigger
    call    sculk_shrieker_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    sculk_shrieker_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sh_cpn]
    call    t16e_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    sculk_shrieker_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sh_cp]
    call    t16e_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    sculk_shrieker_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sh_eq]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_shrieker_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    sculk_shrieker_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sh_eq0]
    call    t16e_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    sculk_shrieker_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sh_cp2]
    call    t16e_chk
    xor     edi, edi
    mov     rsi, rbx
    call    sculk_shrieker_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sh_eqn]
    call    t16e_chk
    xor     edi, edi
    call    sculk_shrieker_get_shrieking
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_sh_gshn]
    call    t16e_chk
    xor     edi, edi
    call    sculk_shrieker_get_warning
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_sh_gwn]
    call    t16e_chk
    xor     edi, edi
    call    sculk_shrieker_get_cooldown
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_sh_gcn]
    call    t16e_chk
    xor     edi, edi
    call    sculk_shrieker_is_active
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sh_actn]
    call    t16e_chk
    # serialize rbx shrieking=1 warning=3 cooldown=199
    xor     edi, edi
    lea     rsi, [rip + s16e_buf]
    mov     edx, 24
    call    sculk_shrieker_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sh_sern]
    call    t16e_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16e_buf]
    mov     edx, 23
    call    sculk_shrieker_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sh_serc]
    call    t16e_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16e_buf]
    mov     edx, 24
    call    sculk_shrieker_serialize
    mov     edi, eax
    mov     esi, 24
    lea     rdx, [rip + n_sh_ser]
    call    t16e_chk
    mov     edi, dword ptr [rip + s16e_buf]
    mov     esi, 0x31524853
    lea     rdx, [rip + n_sh_serm]
    call    t16e_chk
    mov     edi, dword ptr [rip + s16e_buf + 4]
    mov     esi, 1
    lea     rdx, [rip + n_sh_sers]
    call    t16e_chk
    mov     edi, dword ptr [rip + s16e_buf + 8]
    mov     esi, 3
    lea     rdx, [rip + n_sh_serw]
    call    t16e_chk
    mov     edi, dword ptr [rip + s16e_buf + 12]
    mov     esi, 199
    lea     rdx, [rip + n_sh_serc199]
    call    t16e_chk
    mov     edi, dword ptr [rip + s16e_buf + 16]
    xor     esi, esi
    lea     rdx, [rip + n_sh_serr]
    call    t16e_chk
    mov     edi, dword ptr [rip + s16e_buf + 20]
    xor     esi, esi
    lea     rdx, [rip + n_sh_serr]
    call    t16e_chk
    # invalid serialize r13
    call    sculk_shrieker_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    sculk_shrieker_copy
    mov     dword ptr [r13 + 0], 2
    mov     rdi, r13
    lea     rsi, [rip + s16e_buf2]
    mov     edx, 24
    call    sculk_shrieker_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sh_serb1]
    call    t16e_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    sculk_shrieker_copy
    mov     dword ptr [r13 + 4], 4
    mov     rdi, r13
    lea     rsi, [rip + s16e_buf2]
    mov     edx, 24
    call    sculk_shrieker_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sh_serb2]
    call    t16e_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    sculk_shrieker_copy
    mov     dword ptr [r13 + 8], 201
    mov     rdi, r13
    lea     rsi, [rip + s16e_buf2]
    mov     edx, 24
    call    sculk_shrieker_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sh_serb3]
    call    t16e_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    sculk_shrieker_copy
    mov     dword ptr [r13 + 0], 0
    mov     rdi, r13
    lea     rsi, [rip + s16e_buf2]
    mov     edx, 24
    call    sculk_shrieker_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sh_serb4]
    call    t16e_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    sculk_shrieker_copy
    mov     dword ptr [r13 + 8], 0
    mov     rdi, r13
    lea     rsi, [rip + s16e_buf2]
    mov     edx, 24
    call    sculk_shrieker_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sh_serb5]
    call    t16e_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    sculk_shrieker_copy
    mov     dword ptr [r13 + 4], 0
    mov     rdi, r13
    lea     rsi, [rip + s16e_buf2]
    mov     edx, 24
    call    sculk_shrieker_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sh_serb6]
    call    t16e_chk
    # deser
    lea     rdi, [rip + s16e_buf]
    mov     esi, 23
    call    sculk_shrieker_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sh_den]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf2]
    lea     rsi, [rip + s16e_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16e_buf2], 0x31524854
    lea     rdi, [rip + s16e_buf2]
    mov     esi, 24
    call    sculk_shrieker_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sh_dem]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf]
    mov     esi, 24
    call    sculk_shrieker_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sh_de]
    call    t16e_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    sculk_shrieker_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sh_deeq]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf2]
    lea     rsi, [rip + s16e_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16e_buf2 + 4], 2
    lea     rdi, [rip + s16e_buf2]
    mov     esi, 24
    call    sculk_shrieker_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sh_deb1]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf2]
    lea     rsi, [rip + s16e_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16e_buf2 + 8], 4
    lea     rdi, [rip + s16e_buf2]
    mov     esi, 24
    call    sculk_shrieker_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sh_deb2]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf2]
    lea     rsi, [rip + s16e_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16e_buf2 + 12], 201
    lea     rdi, [rip + s16e_buf2]
    mov     esi, 24
    call    sculk_shrieker_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sh_deb3]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf2]
    lea     rsi, [rip + s16e_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16e_buf2 + 4], 0
    lea     rdi, [rip + s16e_buf2]
    mov     esi, 24
    call    sculk_shrieker_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sh_deb4]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf2]
    lea     rsi, [rip + s16e_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16e_buf2 + 12], 0
    lea     rdi, [rip + s16e_buf2]
    mov     esi, 24
    call    sculk_shrieker_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sh_deb5]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf2]
    lea     rsi, [rip + s16e_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16e_buf2 + 8], 0
    lea     rdi, [rip + s16e_buf2]
    mov     esi, 24
    call    sculk_shrieker_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sh_deb6]
    call    t16e_chk

# ============================== sculk_catalyst ==============================
    call    sculk_catalyst_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_scc_cre]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_catalyst_get_bloom
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_scc_b0]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_catalyst_get_phase
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_scc_p0]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_catalyst_get_ticks
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_scc_t0]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_catalyst_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_scc_tk0]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_catalyst_bloom
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_scc_bl]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_catalyst_get_bloom
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_scc_b1]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_catalyst_get_phase
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_scc_p1]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_catalyst_get_ticks
    mov     edi, eax
    mov     esi, 100
    lea     rdx, [rip + n_scc_t100]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_catalyst_bloom
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_scc_bl2]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_catalyst_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_scc_tk1]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_catalyst_get_ticks
    mov     edi, eax
    mov     esi, 99
    lea     rdx, [rip + n_scc_t99]
    call    t16e_chk
    # copy/equals r12
    call    sculk_catalyst_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    sculk_catalyst_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_scc_cpn]
    call    t16e_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    sculk_catalyst_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_scc_cp]
    call    t16e_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    sculk_catalyst_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_scc_eq]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_catalyst_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    sculk_catalyst_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_scc_eq0]
    call    t16e_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    sculk_catalyst_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_scc_cp2]
    call    t16e_chk
    # transitions: rbx phase1 ticks98 -> set ticks1
    mov     dword ptr [rbx + 8], 1
    mov     rdi, rbx
    call    sculk_catalyst_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_scc_tr1]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_catalyst_get_phase
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_scc_p2]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_catalyst_get_ticks
    mov     edi, eax
    mov     esi, 60
    lea     rdx, [rip + n_scc_t60]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_catalyst_get_bloom
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_scc_b1b]
    call    t16e_chk
    mov     dword ptr [rbx + 8], 1
    mov     rdi, rbx
    call    sculk_catalyst_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_scc_tr2]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_catalyst_get_phase
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_scc_p0b]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_catalyst_get_bloom
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_scc_b0b]
    call    t16e_chk
    mov     rdi, rbx
    call    sculk_catalyst_get_ticks
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_scc_t0b]
    call    t16e_chk
    xor     edi, edi
    call    sculk_catalyst_tick
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_scc_tkn]
    call    t16e_chk
    # bloom again for serialize: phase1 ticks100
    mov     rdi, rbx
    call    sculk_catalyst_bloom
    xor     edi, edi
    lea     rsi, [rip + s16e_buf]
    mov     edx, 24
    call    sculk_catalyst_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_scc_sern]
    call    t16e_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16e_buf]
    mov     edx, 23
    call    sculk_catalyst_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_scc_serc]
    call    t16e_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16e_buf]
    mov     edx, 24
    call    sculk_catalyst_serialize
    mov     edi, eax
    mov     esi, 24
    lea     rdx, [rip + n_scc_ser]
    call    t16e_chk
    mov     edi, dword ptr [rip + s16e_buf]
    mov     esi, 0x31544353
    lea     rdx, [rip + n_scc_serm]
    call    t16e_chk
    mov     edi, dword ptr [rip + s16e_buf + 4]
    mov     esi, 1
    lea     rdx, [rip + n_scc_serb]
    call    t16e_chk
    mov     edi, dword ptr [rip + s16e_buf + 8]
    mov     esi, 1
    lea     rdx, [rip + n_scc_serp]
    call    t16e_chk
    mov     edi, dword ptr [rip + s16e_buf + 12]
    mov     esi, 100
    lea     rdx, [rip + n_scc_sert]
    call    t16e_chk
    mov     edi, dword ptr [rip + s16e_buf + 16]
    xor     esi, esi
    lea     rdx, [rip + n_scc_serr]
    call    t16e_chk
    mov     edi, dword ptr [rip + s16e_buf + 20]
    xor     esi, esi
    lea     rdx, [rip + n_scc_serr]
    call    t16e_chk
    # invalid serialize r13
    call    sculk_catalyst_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    sculk_catalyst_copy
    mov     dword ptr [r13 + 0], 2
    mov     rdi, r13
    lea     rsi, [rip + s16e_buf2]
    mov     edx, 24
    call    sculk_catalyst_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_scc_serb1]
    call    t16e_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    sculk_catalyst_copy
    mov     dword ptr [r13 + 4], 3
    mov     rdi, r13
    lea     rsi, [rip + s16e_buf2]
    mov     edx, 24
    call    sculk_catalyst_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_scc_serb2]
    call    t16e_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    sculk_catalyst_copy
    mov     dword ptr [r13 + 8], 201
    mov     rdi, r13
    lea     rsi, [rip + s16e_buf2]
    mov     edx, 24
    call    sculk_catalyst_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_scc_serb3]
    call    t16e_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    sculk_catalyst_copy
    mov     dword ptr [r13 + 0], 0
    mov     rdi, r13
    lea     rsi, [rip + s16e_buf2]
    mov     edx, 24
    call    sculk_catalyst_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_scc_serb4]
    call    t16e_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    sculk_catalyst_copy
    mov     dword ptr [r13 + 8], 0
    mov     rdi, r13
    lea     rsi, [rip + s16e_buf2]
    mov     edx, 24
    call    sculk_catalyst_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_scc_serb5]
    call    t16e_chk
    # bloom1 phase0 ticks0 is valid
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 0
    mov     dword ptr [r13 + 8], 0
    mov     rdi, r13
    lea     rsi, [rip + s16e_buf2]
    mov     edx, 24
    call    sculk_catalyst_serialize
    mov     edi, eax
    mov     esi, 24
    lea     rdx, [rip + n_scc_serb6]
    call    t16e_chk
    # deser
    lea     rdi, [rip + s16e_buf]
    mov     esi, 23
    call    sculk_catalyst_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_scc_den]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf2]
    lea     rsi, [rip + s16e_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16e_buf2], 0x31544354
    lea     rdi, [rip + s16e_buf2]
    mov     esi, 24
    call    sculk_catalyst_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_scc_dem]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf]
    mov     esi, 24
    call    sculk_catalyst_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_scc_de]
    call    t16e_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    sculk_catalyst_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_scc_deeq]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf2]
    lea     rsi, [rip + s16e_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16e_buf2 + 4], 2
    lea     rdi, [rip + s16e_buf2]
    mov     esi, 24
    call    sculk_catalyst_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_scc_deb1]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf2]
    lea     rsi, [rip + s16e_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16e_buf2 + 8], 3
    lea     rdi, [rip + s16e_buf2]
    mov     esi, 24
    call    sculk_catalyst_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_scc_deb2]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf2]
    lea     rsi, [rip + s16e_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16e_buf2 + 12], 201
    lea     rdi, [rip + s16e_buf2]
    mov     esi, 24
    call    sculk_catalyst_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_scc_deb3]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf2]
    lea     rsi, [rip + s16e_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16e_buf2 + 4], 0
    lea     rdi, [rip + s16e_buf2]
    mov     esi, 24
    call    sculk_catalyst_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_scc_deb4]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf2]
    lea     rsi, [rip + s16e_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16e_buf2 + 12], 0
    lea     rdi, [rip + s16e_buf2]
    mov     esi, 24
    call    sculk_catalyst_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_scc_deb5]
    call    t16e_chk

# ================================ turtle_egg ================================
    call    turtle_egg_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_te_cre]
    call    t16e_chk
    mov     rdi, rbx
    call    turtle_egg_get_eggs
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_te_e1]
    call    t16e_chk
    mov     rdi, rbx
    call    turtle_egg_get_hatch
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_te_h0]
    call    t16e_chk
    mov     rdi, rbx
    call    turtle_egg_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_te_tk0]
    call    t16e_chk
    mov     rdi, rbx
    call    turtle_egg_get_hatch
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_te_h1]
    call    t16e_chk
    mov     rdi, rbx
    call    turtle_egg_is_ready
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_te_rd0]
    call    t16e_chk
    mov     rdi, rbx
    call    turtle_egg_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_te_tk0b]
    call    t16e_chk
    mov     rdi, rbx
    call    turtle_egg_get_hatch
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_te_h2]
    call    t16e_chk
    mov     rdi, rbx
    call    turtle_egg_is_ready
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_te_rd1]
    call    t16e_chk
    mov     rdi, rbx
    call    turtle_egg_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_te_tk1]
    call    t16e_chk
    mov     rdi, rbx
    call    turtle_egg_get_hatch
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_te_h0b]
    call    t16e_chk
    mov     rdi, rbx
    call    turtle_egg_is_ready
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_te_rd0b]
    call    t16e_chk
    mov     rdi, rbx
    xor     esi, esi
    call    turtle_egg_set_eggs
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_te_se0]
    call    t16e_chk
    mov     rdi, rbx
    mov     esi, 5
    call    turtle_egg_set_eggs
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_te_se5]
    call    t16e_chk
    mov     rdi, rbx
    mov     esi, 3
    call    turtle_egg_set_eggs
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_te_se3]
    call    t16e_chk
    mov     rdi, rbx
    call    turtle_egg_get_eggs
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_te_g3]
    call    t16e_chk
    xor     edi, edi
    mov     esi, 2
    call    turtle_egg_set_eggs
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_te_sen]
    call    t16e_chk
    xor     edi, edi
    call    turtle_egg_tick
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_te_tkn]
    call    t16e_chk
    xor     edi, edi
    call    turtle_egg_get_eggs
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_te_gen]
    call    t16e_chk
    xor     edi, edi
    call    turtle_egg_get_hatch
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_te_ghn]
    call    t16e_chk
    xor     edi, edi
    call    turtle_egg_is_ready
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_te_rdn]
    call    t16e_chk
    # copy/equals r12
    call    turtle_egg_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    turtle_egg_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_te_cpn]
    call    t16e_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    turtle_egg_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_te_cp]
    call    t16e_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    turtle_egg_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_te_eq]
    call    t16e_chk
    mov     rdi, r12
    mov     esi, 4
    call    turtle_egg_set_eggs
    mov     rdi, r12
    mov     rsi, rbx
    call    turtle_egg_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_te_eq0]
    call    t16e_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    turtle_egg_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_te_cp2]
    call    t16e_chk
    # serialize rbx eggs3 hatch0
    xor     edi, edi
    lea     rsi, [rip + s16e_buf]
    mov     edx, 16
    call    turtle_egg_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_te_sern]
    call    t16e_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16e_buf]
    mov     edx, 15
    call    turtle_egg_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_te_serc]
    call    t16e_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16e_buf]
    mov     edx, 16
    call    turtle_egg_serialize
    mov     edi, eax
    mov     esi, 16
    lea     rdx, [rip + n_te_ser]
    call    t16e_chk
    mov     edi, dword ptr [rip + s16e_buf]
    mov     esi, 0x31474554
    lea     rdx, [rip + n_te_serm]
    call    t16e_chk
    mov     edi, dword ptr [rip + s16e_buf + 4]
    mov     esi, 3
    lea     rdx, [rip + n_te_sere]
    call    t16e_chk
    mov     edi, dword ptr [rip + s16e_buf + 8]
    xor     esi, esi
    lea     rdx, [rip + n_te_serh]
    call    t16e_chk
    mov     edi, dword ptr [rip + s16e_buf + 12]
    xor     esi, esi
    lea     rdx, [rip + n_te_serr]
    call    t16e_chk
    # invalid serialize r13
    call    turtle_egg_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    turtle_egg_copy
    mov     dword ptr [r13 + 0], 0
    mov     rdi, r13
    lea     rsi, [rip + s16e_buf2]
    mov     edx, 16
    call    turtle_egg_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_te_serb1]
    call    t16e_chk
    mov     dword ptr [r13 + 0], 5
    mov     rdi, r13
    lea     rsi, [rip + s16e_buf2]
    mov     edx, 16
    call    turtle_egg_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_te_serb2]
    call    t16e_chk
    mov     dword ptr [r13 + 0], 3
    mov     dword ptr [r13 + 4], 3
    mov     rdi, r13
    lea     rsi, [rip + s16e_buf2]
    mov     edx, 16
    call    turtle_egg_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_te_serb3]
    call    t16e_chk
    # deser
    lea     rdi, [rip + s16e_buf]
    mov     esi, 15
    call    turtle_egg_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_te_den]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf2]
    lea     rsi, [rip + s16e_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16e_buf2], 0x31474555
    lea     rdi, [rip + s16e_buf2]
    mov     esi, 16
    call    turtle_egg_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_te_dem]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf]
    mov     esi, 16
    call    turtle_egg_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_te_de]
    call    t16e_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    turtle_egg_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_te_deeq]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf2]
    lea     rsi, [rip + s16e_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16e_buf2 + 4], 0
    lea     rdi, [rip + s16e_buf2]
    mov     esi, 16
    call    turtle_egg_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_te_deb1]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf2]
    lea     rsi, [rip + s16e_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16e_buf2 + 4], 5
    lea     rdi, [rip + s16e_buf2]
    mov     esi, 16
    call    turtle_egg_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_te_deb2]
    call    t16e_chk
    lea     rdi, [rip + s16e_buf2]
    lea     rsi, [rip + s16e_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16e_buf2 + 8], 3
    lea     rdi, [rip + s16e_buf2]
    mov     esi, 16
    call    turtle_egg_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_te_deb3]
    call    t16e_chk
    mov     rdi, rbx
    call    turtle_egg_set_eggs
    mov     rdi, rbx
    mov     esi, 4
    call    turtle_egg_set_eggs
    mov     rdi, rbx
    call    turtle_egg_clear
    mov     rdi, rbx
    call    turtle_egg_get_eggs
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_te_clr]
    call    t16e_chk

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
