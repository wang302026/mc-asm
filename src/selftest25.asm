.intel_syntax noprefix

.section .bss
.align 16
t25_out: .skip 16

.section .rodata
.align 4
t25_loot: .long 10, 0, 0, 10, 50, 4

.section .text
.global selftest25_main
.type selftest25_main, @function
selftest25_main:
    push rbx
    sub rsp, 8
    # ef_ben_1
    mov rdi, 1
    call eff_is_beneficial
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l0]
    call rt_check_eq
    # ef_ben_0
    mov rdi, 0
    call eff_is_beneficial
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l1]
    call rt_check_eq
    # ef_harm_2
    mov rdi, 2
    call eff_is_harmful
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l2]
    call rt_check_eq
    # ef_harm_1
    mov rdi, 1
    call eff_is_harmful
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l3]
    call rt_check_eq
    # ef_inst_6
    mov rdi, 6
    call eff_is_instant
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l4]
    call rt_check_eq
    # ef_inst_1
    mov rdi, 1
    call eff_is_instant
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l5]
    call rt_check_eq
    # ef_neu_0
    mov rdi, 0
    call eff_is_neutral
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l6]
    call rt_check_eq
    # ef_neu_1
    mov rdi, 1
    call eff_is_neutral
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l7]
    call rt_check_eq
    # ef_cap_11
    mov rdi, 11
    call eff_amplifier_cap
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t25_l8]
    call rt_check_eq
    # ef_cap_1
    mov rdi, 1
    call eff_amplifier_cap
    mov rdi, rax
    mov rsi, 255
    lea rdx, [rip + t25_l9]
    call rt_check_eq
    # ef_clamp_neg
    mov rdi, 1
    mov rsi, -3
    call eff_clamp_amp
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l10]
    call rt_check_eq
    # ef_clamp_hi
    mov rdi, 11
    mov rsi, 9
    call eff_clamp_amp
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t25_l11]
    call rt_check_eq
    # ef_clamp_7
    mov rdi, 1
    mov rsi, 7
    call eff_clamp_amp
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t25_l12]
    call rt_check_eq
    # ef_md_newamp
    mov rdi, 100
    mov rsi, 0
    mov rdx, 50
    mov rcx, 1
    call eff_merge_duration
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t25_l13]
    call rt_check_eq
    # ef_md_oldamp
    mov rdi, 100
    mov rsi, 1
    mov rdx, 50
    mov rcx, 0
    call eff_merge_duration
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t25_l14]
    call rt_check_eq
    # ef_md_eqlong
    mov rdi, 100
    mov rsi, 0
    mov rdx, 150
    mov rcx, 0
    call eff_merge_duration
    mov rdi, rax
    mov rsi, 150
    lea rdx, [rip + t25_l15]
    call rt_check_eq
    # ef_md_eqshort
    mov rdi, 100
    mov rsi, 0
    mov rdx, 50
    mov rcx, 0
    call eff_merge_duration
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t25_l16]
    call rt_check_eq
    # ef_md_zero
    mov rdi, 0
    mov rsi, 0
    mov rdx, 20
    mov rcx, 0
    call eff_merge_duration
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t25_l17]
    call rt_check_eq
    # ef_ma_up
    mov rdi, 0
    mov rsi, 2
    call eff_merge_amp
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l18]
    call rt_check_eq
    # ef_ma_keep
    mov rdi, 2
    mov rsi, 1
    call eff_merge_amp
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l19]
    call rt_check_eq
    # ef_iv_0
    mov rdi, 0
    call eff_tick_interval
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t25_l20]
    call rt_check_eq
    # ef_iv_1
    mov rdi, 1
    call eff_tick_interval
    mov rdi, rax
    mov rsi, 25
    lea rdx, [rip + t25_l21]
    call rt_check_eq
    # ef_iv_2
    mov rdi, 2
    call eff_tick_interval
    mov rdi, rax
    mov rsi, 12
    lea rdx, [rip + t25_l22]
    call rt_check_eq
    # ef_iv_3
    mov rdi, 3
    call eff_tick_interval
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t25_l23]
    call rt_check_eq
    # ef_iv_9
    mov rdi, 9
    call eff_tick_interval
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t25_l24]
    call rt_check_eq
    # ef_tc_100
    mov rdi, 100
    mov rsi, 0
    call eff_tick_count
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l25]
    call rt_check_eq
    # ef_tc_101
    mov rdi, 101
    mov rsi, 0
    call eff_tick_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l26]
    call rt_check_eq
    # ef_tc_0
    mov rdi, 0
    mov rsi, 0
    call eff_tick_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l27]
    call rt_check_eq
    # ef_tc_amp1
    mov rdi, 100
    mov rsi, 1
    call eff_tick_count
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t25_l28]
    call rt_check_eq
    # ef_heal_0
    mov rdi, 0
    call eff_instant_heal
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t25_l29]
    call rt_check_eq
    # ef_heal_2
    mov rdi, 2
    call eff_instant_heal
    mov rdi, rax
    mov rsi, 16
    lea rdx, [rip + t25_l30]
    call rt_check_eq
    # ef_harm_0
    mov rdi, 0
    call eff_instant_harm
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t25_l31]
    call rt_check_eq
    # ef_harm_1
    mov rdi, 1
    call eff_instant_harm
    mov rdi, rax
    mov rsi, 12
    lea rdx, [rip + t25_l32]
    call rt_check_eq
    # ef_pois_0
    mov rdi, 0
    call eff_poison_damage
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l33]
    call rt_check_eq
    # ef_pois_2
    mov rdi, 2
    call eff_poison_damage
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t25_l34]
    call rt_check_eq
    # ef_with_0
    mov rdi, 0
    call eff_wither_damage
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l35]
    call rt_check_eq
    # ef_with_1
    mov rdi, 1
    call eff_wither_damage
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t25_l36]
    call rt_check_eq
    # ef_ms_0
    mov rdi, 0
    call eff_movement_speed_q1000
    mov rdi, rax
    mov rsi, 1200
    lea rdx, [rip + t25_l37]
    call rt_check_eq
    # ef_ms_2
    mov rdi, 2
    call eff_movement_speed_q1000
    mov rdi, rax
    mov rsi, 1600
    lea rdx, [rip + t25_l38]
    call rt_check_eq
    # ef_sl_0
    mov rdi, 0
    call eff_slowness_q1000
    mov rdi, rax
    mov rsi, 850
    lea rdx, [rip + t25_l39]
    call rt_check_eq
    # ef_sl_1
    mov rdi, 1
    call eff_slowness_q1000
    mov rdi, rax
    mov rsi, 700
    lea rdx, [rip + t25_l40]
    call rt_check_eq
    # ef_has_0
    mov rdi, 0
    call eff_haste_attack_q1000
    mov rdi, rax
    mov rsi, 916
    lea rdx, [rip + t25_l41]
    call rt_check_eq
    # ef_has_1
    mov rdi, 1
    call eff_haste_attack_q1000
    mov rdi, rax
    mov rsi, 857
    lea rdx, [rip + t25_l42]
    call rt_check_eq
    # ef_fat_0
    mov rdi, 0
    call eff_mining_fatigue_q1000
    mov rdi, rax
    mov rsi, 300
    lea rdx, [rip + t25_l43]
    call rt_check_eq
    # ef_fat_1
    mov rdi, 1
    call eff_mining_fatigue_q1000
    mov rdi, rax
    mov rsi, 90
    lea rdx, [rip + t25_l44]
    call rt_check_eq
    # ef_fat_2
    mov rdi, 2
    call eff_mining_fatigue_q1000
    mov rdi, rax
    mov rsi, 27
    lea rdx, [rip + t25_l45]
    call rt_check_eq
    # ef_fat_3
    mov rdi, 3
    call eff_mining_fatigue_q1000
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t25_l46]
    call rt_check_eq
    # ef_fat_4
    mov rdi, 4
    call eff_mining_fatigue_q1000
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l47]
    call rt_check_eq
    # ef_ad_0
    mov rdi, 0
    call eff_attack_damage_bonus
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l48]
    call rt_check_eq
    # ef_ad_2
    mov rdi, 2
    call eff_attack_damage_bonus
    mov rdi, rax
    mov rsi, 9
    lea rdx, [rip + t25_l49]
    call rt_check_eq
    # ef_as_0
    mov rdi, 0
    call eff_attack_speed_bonus_q1000
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t25_l50]
    call rt_check_eq
    # ef_as_3
    mov rdi, 3
    call eff_attack_speed_bonus_q1000
    mov rdi, rax
    mov rsi, 400
    lea rdx, [rip + t25_l51]
    call rt_check_eq
    # ef_hb_0
    mov rdi, 0
    call eff_health_boost
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t25_l52]
    call rt_check_eq
    # ef_hb_2
    mov rdi, 2
    call eff_health_boost
    mov rdi, rax
    mov rsi, 12
    lea rdx, [rip + t25_l53]
    call rt_check_eq
    # ef_ab_1
    mov rdi, 1
    call eff_absorption
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t25_l54]
    call rt_check_eq
    # ef_res_0
    mov rdi, 0
    call eff_resistance_q1000
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t25_l55]
    call rt_check_eq
    # ef_res_4
    mov rdi, 4
    call eff_resistance_q1000
    mov rdi, rax
    mov rsi, 800
    lea rdx, [rip + t25_l56]
    call rt_check_eq
    # ef_res_9
    mov rdi, 9
    call eff_resistance_q1000
    mov rdi, rax
    mov rsi, 800
    lea rdx, [rip + t25_l57]
    call rt_check_eq
    # ef_jump_0
    mov rdi, 0
    call eff_jump_boost
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t25_l58]
    call rt_check_eq
    # ef_jump_2
    mov rdi, 2
    call eff_jump_boost
    mov rdi, rax
    mov rsi, 400
    lea rdx, [rip + t25_l59]
    call rt_check_eq
    # ef_drain_0
    mov rdi, 0
    call eff_food_drain_q1000
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l60]
    call rt_check_eq
    # ef_drain_1
    mov rdi, 1
    call eff_food_drain_q1000
    mov rdi, rax
    mov rsi, 500
    lea rdx, [rip + t25_l61]
    call rt_check_eq
    # ef_drain_2
    mov rdi, 2
    call eff_food_drain_q1000
    mov rdi, rax
    mov rsi, 800
    lea rdx, [rip + t25_l62]
    call rt_check_eq
    # ef_drain_3
    mov rdi, 3
    call eff_food_drain_q1000
    mov rdi, rax
    mov rsi, 1000
    lea rdx, [rip + t25_l63]
    call rt_check_eq
    # ef_sat_00
    mov rdi, 0
    mov rsi, 0
    call eff_saturation_q1000
    mov rdi, rax
    mov rsi, 1700
    lea rdx, [rip + t25_l64]
    call rt_check_eq
    # ef_sat_10
    mov rdi, 1
    mov rsi, 0
    call eff_saturation_q1000
    mov rdi, rax
    mov rsi, 2200
    lea rdx, [rip + t25_l65]
    call rt_check_eq
    # ef_xp_0
    mov rdi, 0
    call eff_xp_mult_q1000
    mov rdi, rax
    mov rsi, 1500
    lea rdx, [rip + t25_l66]
    call rt_check_eq
    # ef_xp_2
    mov rdi, 2
    call eff_xp_mult_q1000
    mov rdi, rax
    mov rsi, 2500
    lea rdx, [rip + t25_l67]
    call rt_check_eq
    # ef_luck_0
    mov rdi, 0
    call eff_luck_bonus
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l68]
    call rt_check_eq
    # ef_luck_3
    mov rdi, 3
    call eff_luck_bonus
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t25_l69]
    call rt_check_eq
    # ef_unluck_2
    mov rdi, 2
    call eff_unluck_penalty
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t25_l70]
    call rt_check_eq
    # ef_glow
    mov rdi, 0
    call eff_glow_interval
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t25_l71]
    call rt_check_eq
    # ef_dark_2
    mov rdi, 2
    call eff_darkness_interval
    mov rdi, rax
    mov rsi, 30
    lea rdx, [rip + t25_l72]
    call rt_check_eq
    # ef_wind_2
    mov rdi, 2
    call eff_wind_charged
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l73]
    call rt_check_eq
    # ef_weave_1
    mov rdi, 1
    call eff_weaving_range
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l74]
    call rt_check_eq
    # ef_oozing
    mov rdi, 3
    call eff_oozing_delay
    mov rdi, rax
    mov rsi, 40
    lea rdx, [rip + t25_l75]
    call rt_check_eq
    # ef_inf_0
    mov rdi, 0
    call eff_infested_chance
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t25_l76]
    call rt_check_eq
    # ef_inf_2
    mov rdi, 2
    call eff_infested_chance
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t25_l77]
    call rt_check_eq
    # ef_beacon_0
    mov rdi, 0
    call eff_beacon_range
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l78]
    call rt_check_eq
    # ef_beacon_1
    mov rdi, 1
    call eff_beacon_range
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t25_l79]
    call rt_check_eq
    # ef_beacon_2
    mov rdi, 2
    call eff_beacon_range
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t25_l80]
    call rt_check_eq
    # ef_beacon_3
    mov rdi, 3
    call eff_beacon_range
    mov rdi, rax
    mov rsi, 30
    lea rdx, [rip + t25_l81]
    call rt_check_eq
    # ef_beacon_4
    mov rdi, 4
    call eff_beacon_range
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t25_l82]
    call rt_check_eq
    # ef_beacon_9
    mov rdi, 9
    call eff_beacon_range
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t25_l83]
    call rt_check_eq
    # ef_bp_5
    mov rdi, 5
    call eff_beacon_primary_allowed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l84]
    call rt_check_eq
    # ef_bp_2
    mov rdi, 2
    call eff_beacon_primary_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l85]
    call rt_check_eq
    # ef_bs_12
    mov rdi, 12
    call eff_beacon_secondary_allowed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l86]
    call rt_check_eq
    # ef_bs_5
    mov rdi, 5
    call eff_beacon_secondary_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l87]
    call rt_check_eq
    # ef_bt_0
    mov rdi, 0
    call eff_beacon_tier_for_pyramid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l88]
    call rt_check_eq
    # ef_bt_1
    mov rdi, 1
    call eff_beacon_tier_for_pyramid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l89]
    call rt_check_eq
    # ef_bt_3
    mov rdi, 3
    call eff_beacon_tier_for_pyramid
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l90]
    call rt_check_eq
    # ef_bt_9
    mov rdi, 9
    call eff_beacon_tier_for_pyramid
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t25_l91]
    call rt_check_eq
    # ef_ba_11
    mov rdi, 1
    mov rsi, 1
    mov rdx, 1
    call eff_beacon_amplifier
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l92]
    call rt_check_eq
    # ef_ba_01
    mov rdi, 1
    mov rsi, 2
    mov rdx, 1
    call eff_beacon_amplifier
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l93]
    call rt_check_eq
    # ef_ba_21
    mov rdi, 2
    mov rsi, 1
    mov rdx, 1
    call eff_beacon_amplifier
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l94]
    call rt_check_eq
    # ef_ba_m1
    mov rdi, 2
    mov rsi, 3
    mov rdx, 1
    call eff_beacon_amplifier
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t25_l95]
    call rt_check_eq
    # ef_heal_amt
    mov rdi, 2
    mov rsi, 100
    mov rdx, 0
    call eff_heal_amount
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t25_l96]
    call rt_check_eq
    # ef_dmg_tot
    mov rdi, 3
    mov rsi, 100
    mov rdx, 0
    call eff_damage_total
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t25_l97]
    call rt_check_eq
    # ef_dmg_0
    mov rdi, 0
    mov rsi, 100
    mov rdx, 0
    call eff_damage_total
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l98]
    call rt_check_eq
    # ef_rem_1
    mov rdi, 100
    mov rsi, 40
    call eff_remaining_ticks
    mov rdi, rax
    mov rsi, 60
    lea rdx, [rip + t25_l99]
    call rt_check_eq
    # ef_rem_2
    mov rdi, 100
    mov rsi, 100
    call eff_remaining_ticks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l100]
    call rt_check_eq
    # ef_rem_3
    mov rdi, 100
    mov rsi, -5
    call eff_remaining_ticks
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t25_l101]
    call rt_check_eq
    # ef_rem_4
    mov rdi, 0
    mov rsi, 10
    call eff_remaining_ticks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l102]
    call rt_check_eq
    # ef_milk_b
    mov rdi, 1
    call eff_duration_after_milk
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l103]
    call rt_check_eq
    # ef_milk_h
    mov rdi, 0
    call eff_duration_after_milk
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l104]
    call rt_check_eq
    # ef_ch_5
    mov rdi, 500
    mov rsi, 200
    call eff_apply_chance
    mov rdi, rax
    mov rsi, 300
    lea rdx, [rip + t25_l105]
    call rt_check_eq
    # ef_ch_0
    mov rdi, 100
    mov rsi, 500
    call eff_apply_chance
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l106]
    call rt_check_eq
    # ef_ch_hi
    mov rdi, 2000
    mov rsi, 0
    call eff_apply_chance
    mov rdi, rax
    mov rsi, 1000
    lea rdx, [rip + t25_l107]
    call rt_check_eq
    # ef_col_1
    mov rdi, 1
    call eff_potion_color
    mov rdi, rax
    mov rsi, 8375321
    lea rdx, [rip + t25_l108]
    call rt_check_eq
    # ef_col_6
    mov rdi, 6
    call eff_potion_color
    mov rdi, rax
    mov rsi, 16262179
    lea rdx, [rip + t25_l109]
    call rt_check_eq
    # ef_col_99
    mov rdi, 99
    call eff_potion_color
    mov rdi, rax
    mov rsi, 3694022
    lea rdx, [rip + t25_l110]
    call rt_check_eq
    # v_gv_0
    mov rdi, 0
    call vil_gossip_value
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t25_l111]
    call rt_check_eq
    # v_gv_1
    mov rdi, 1
    call vil_gossip_value
    mov rdi, rax
    mov rsi, 25
    lea rdx, [rip + t25_l112]
    call rt_check_eq
    # v_gv_5
    mov rdi, 5
    call vil_gossip_value
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l113]
    call rt_check_eq
    # v_gv_9
    mov rdi, 9
    call vil_gossip_value
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l114]
    call rt_check_eq
    # v_gd_1
    mov rdi, 1
    mov rsi, 1
    call vil_gossip_decay
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l115]
    call rt_check_eq
    # v_gd_5
    mov rdi, 5
    mov rsi, 0
    call vil_gossip_decay
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l116]
    call rt_check_eq
    # v_gd_0
    mov rdi, 0
    mov rsi, 0
    call vil_gossip_decay
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l117]
    call rt_check_eq
    # v_gd_100
    mov rdi, 100
    mov rsi, 1
    call vil_gossip_decay
    mov rdi, rax
    mov rsi, 99
    lea rdx, [rip + t25_l118]
    call rt_check_eq
    # v_ga_205
    mov rdi, 200
    mov rsi, 5
    mov rdx, 0
    call vil_gossip_add
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t25_l119]
    call rt_check_eq
    # v_ga_150
    mov rdi, 150
    mov rsi, 10
    mov rdx, 100
    call vil_gossip_add
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t25_l120]
    call rt_check_eq
    # v_ga_neg
    mov rdi, -5
    mov rsi, 2
    mov rdx, 0
    call vil_gossip_add
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l121]
    call rt_check_eq
    # v_ga_5
    mov rdi, 3
    mov rsi, 2
    mov rdx, 50
    call vil_gossip_add
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t25_l122]
    call rt_check_eq
    # v_rep_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    mov r8, 0
    call vil_reputation_from_gossip
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l123]
    call rt_check_eq
    # v_rep_20
    mov rdi, 4
    mov rsi, 1
    mov rdx, 3
    mov rcx, 2
    mov r8, 5
    call vil_reputation_from_gossip
    mov rdi, rax
    mov rsi, 21
    lea rdx, [rip + t25_l124]
    call rt_check_eq
    # v_rep_cap
    mov rdi, 50
    mov rsi, 0
    mov rdx, 50
    mov rcx, 0
    mov r8, 50
    call vil_reputation_from_gossip
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t25_l125]
    call rt_check_eq
    # v_rep_min
    mov rdi, 0
    mov rsi, 50
    mov rdx, 0
    mov rcx, 50
    mov r8, 0
    call vil_reputation_from_gossip
    mov rdi, rax
    mov rsi, -100
    lea rdx, [rip + t25_l126]
    call rt_check_eq
    # v_pr_0
    mov rdi, 0
    call vil_price_from_reputation
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l127]
    call rt_check_eq
    # v_pr_10
    mov rdi, 10
    call vil_price_from_reputation
    mov rdi, rax
    mov rsi, -4
    lea rdx, [rip + t25_l128]
    call rt_check_eq
    # v_pr_m10
    mov rdi, -10
    call vil_price_from_reputation
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t25_l129]
    call rt_check_eq
    # v_pr_m20
    mov rdi, -20
    call vil_price_from_reputation
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t25_l130]
    call rt_check_eq
    # v_pa_20
    mov rdi, 20
    mov rsi, 2
    mov rdx, 1
    mov rcx, 0
    mov r8, 0
    call vil_price_adjust
    mov rdi, rax
    mov rsi, 21
    lea rdx, [rip + t25_l131]
    call rt_check_eq
    # v_pa_1
    mov rdi, 1
    mov rsi, 5
    mov rdx, 0
    mov rcx, 0
    mov r8, 0
    call vil_price_adjust
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t25_l132]
    call rt_check_eq
    # v_pa_64
    mov rdi, 64
    mov rsi, 10
    mov rdx, 0
    mov rcx, 0
    mov r8, 0
    call vil_price_adjust
    mov rdi, rax
    mov rsi, 64
    lea rdx, [rip + t25_l133]
    call rt_check_eq
    # v_pa_hero
    mov rdi, 20
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    mov r8, 2
    call vil_price_adjust
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t25_l134]
    call rt_check_eq
    # v_pa_zero
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    mov r8, 0
    call vil_price_adjust
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l135]
    call rt_check_eq
    # v_dem_hi
    mov rdi, 5
    mov rsi, 2
    mov rdx, 3
    call vil_demand_update
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t25_l136]
    call rt_check_eq
    # v_dem_lo
    mov rdi, 5
    mov rsi, 1
    mov rdx, 4
    call vil_demand_update
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t25_l137]
    call rt_check_eq
    # v_dem_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 4
    call vil_demand_update
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l138]
    call rt_check_eq
    # v_dem_cap
    mov rdi, 64
    mov rsi, 1
    mov rdx, 1
    call vil_demand_update
    mov rdi, rax
    mov rsi, 64
    lea rdx, [rip + t25_l139]
    call rt_check_eq
    # v_dem_none
    mov rdi, 5
    mov rsi, 2
    mov rdx, 0
    call vil_demand_update
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t25_l140]
    call rt_check_eq
    # v_restock_1
    mov rdi, 1
    mov rsi, 0
    call vil_restock_count
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l141]
    call rt_check_eq
    # v_restock_3
    mov rdi, 3
    mov rsi, 0
    call vil_restock_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l142]
    call rt_check_eq
    # v_restock_heal
    mov rdi, 1
    mov rsi, 1
    call vil_restock_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l143]
    call rt_check_eq
    # v_restock_iv
    mov rdi, 2
    call vil_restock_interval
    mov rdi, rax
    mov rsi, 2400
    lea rdx, [rip + t25_l144]
    call rt_check_eq
    # v_restock_iv0
    mov rdi, 0
    call vil_restock_interval
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l145]
    call rt_check_eq
    # v_tx_0
    mov rdi, 0
    call vil_tier_xp
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t25_l146]
    call rt_check_eq
    # v_tx_1
    mov rdi, 1
    call vil_tier_xp
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t25_l147]
    call rt_check_eq
    # v_tx_2
    mov rdi, 2
    call vil_tier_xp
    mov rdi, rax
    mov rsi, 70
    lea rdx, [rip + t25_l148]
    call rt_check_eq
    # v_tx_3
    mov rdi, 3
    call vil_tier_xp
    mov rdi, rax
    mov rsi, 150
    lea rdx, [rip + t25_l149]
    call rt_check_eq
    # v_tx_4
    mov rdi, 4
    call vil_tier_xp
    mov rdi, rax
    mov rsi, 250
    lea rdx, [rip + t25_l150]
    call rt_check_eq
    # v_tx_5
    mov rdi, 5
    call vil_tier_xp
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l151]
    call rt_check_eq
    # v_tf_9
    mov rdi, 9
    call vil_tier_for_xp
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l152]
    call rt_check_eq
    # v_tf_10
    mov rdi, 10
    call vil_tier_for_xp
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l153]
    call rt_check_eq
    # v_tf_69
    mov rdi, 69
    call vil_tier_for_xp
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l154]
    call rt_check_eq
    # v_tf_70
    mov rdi, 70
    call vil_tier_for_xp
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l155]
    call rt_check_eq
    # v_tf_149
    mov rdi, 149
    call vil_tier_for_xp
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l156]
    call rt_check_eq
    # v_tf_150
    mov rdi, 150
    call vil_tier_for_xp
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l157]
    call rt_check_eq
    # v_tf_249
    mov rdi, 249
    call vil_tier_for_xp
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l158]
    call rt_check_eq
    # v_tf_250
    mov rdi, 250
    call vil_tier_for_xp
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t25_l159]
    call rt_check_eq
    # v_tn_0
    mov rdi, 0
    call vil_tier_name
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l160]
    call rt_check_eq
    # v_tn_1
    mov rdi, 1
    call vil_tier_name
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l161]
    call rt_check_eq
    # v_tn_4
    mov rdi, 4
    call vil_tier_name
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t25_l162]
    call rt_check_eq
    # v_tn_9
    mov rdi, 9
    call vil_tier_name
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t25_l163]
    call rt_check_eq
    # v_un_00
    mov rdi, 0
    mov rsi, 0
    call vil_trade_unlocked
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l164]
    call rt_check_eq
    # v_un_10
    mov rdi, 1
    mov rsi, 0
    call vil_trade_unlocked
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l165]
    call rt_check_eq
    # v_un_12
    mov rdi, 1
    mov rsi, 2
    call vil_trade_unlocked
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l166]
    call rt_check_eq
    # v_cure_5
    mov rdi, 1
    mov rsi, 0
    call vil_cure_discount
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t25_l167]
    call rt_check_eq
    # v_cure_0
    mov rdi, 0
    mov rsi, 0
    call vil_cure_discount
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l168]
    call rt_check_eq
    # v_cure_5b
    mov rdi, 2
    mov rsi, 0
    call vil_cure_discount
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t25_l169]
    call rt_check_eq
    # v_hero_0
    mov rdi, 0
    call vil_hero_discount
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l170]
    call rt_check_eq
    # v_hero_9
    mov rdi, 9
    call vil_hero_discount
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t25_l171]
    call rt_check_eq
    # v_sp_0
    mov rdi, 20
    mov rsi, 0
    call vil_special_price
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l172]
    call rt_check_eq
    # v_sp_half
    mov rdi, 20
    mov rsi, 10
    call vil_special_price
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t25_l173]
    call rt_check_eq
    # v_sp_less
    mov rdi, 20
    mov rsi, 5
    call vil_special_price
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l174]
    call rt_check_eq
    # v_sp_odd
    mov rdi, 21
    mov rsi, 11
    call vil_special_price
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t25_l175]
    call rt_check_eq
    # v_pc_lo
    mov rdi, 0
    mov rsi, 1
    mov rdx, 64
    call vil_price_clamp
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l176]
    call rt_check_eq
    # v_pc_hi
    mov rdi, 100
    mov rsi, 1
    mov rdx, 64
    call vil_price_clamp
    mov rdi, rax
    mov rsi, 64
    lea rdx, [rip + t25_l177]
    call rt_check_eq
    # v_pc_mid
    mov rdi, 5
    mov rsi, 1
    mov rdx, 64
    call vil_price_clamp
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t25_l178]
    call rt_check_eq
    # v_gc_0
    mov rdi, 0
    call vil_gossip_cap
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t25_l179]
    call rt_check_eq
    # v_gc_1
    mov rdi, 1
    call vil_gossip_cap
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t25_l180]
    call rt_check_eq
    # v_gc_4
    mov rdi, 4
    call vil_gossip_cap
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t25_l181]
    call rt_check_eq
    # v_gc_9
    mov rdi, 9
    call vil_gossip_cap
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t25_l182]
    call rt_check_eq
    # v_gw_0
    mov rdi, 0
    mov rsi, 7
    mov rdx, 3
    call vil_gossip_weight
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t25_l183]
    call rt_check_eq
    # v_gw_5
    mov rdi, 5
    mov rsi, 7
    mov rdx, 3
    call vil_gossip_weight
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l184]
    call rt_check_eq
    # v_gw_1
    mov rdi, 1
    mov rsi, 7
    mov rdx, 3
    call vil_gossip_weight
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l185]
    call rt_check_eq
    # v_txp_0
    mov rdi, 0
    mov rsi, 0
    call vil_trade_xp
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l186]
    call rt_check_eq
    # v_txp_2
    mov rdi, 2
    mov rsi, 0
    call vil_trade_xp
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t25_l187]
    call rt_check_eq
    # v_txp_4
    mov rdi, 4
    mov rsi, 0
    call vil_trade_xp
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t25_l188]
    call rt_check_eq
    # v_txp_4d
    mov rdi, 4
    mov rsi, 1
    call vil_trade_xp
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t25_l189]
    call rt_check_eq
    # v_tup_0
    mov rdi, 0
    mov rsi, 10
    call vil_trade_uses_penalty
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l190]
    call rt_check_eq
    # v_tup_5
    mov rdi, 5
    mov rsi, 10
    call vil_trade_uses_penalty
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t25_l191]
    call rt_check_eq
    # v_tup_10
    mov rdi, 10
    mov rsi, 10
    call vil_trade_uses_penalty
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t25_l192]
    call rt_check_eq
    # v_tup_11
    mov rdi, 11
    mov rsi, 10
    call vil_trade_uses_penalty
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t25_l193]
    call rt_check_eq
    # v_tup_none
    mov rdi, 1
    mov rsi, 0
    call vil_trade_uses_penalty
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l194]
    call rt_check_eq
    # v_tr_restock
    mov rdi, 0
    mov rsi, 12
    mov rdx, 2
    call vil_try_restock
    mov rdi, rax
    mov rsi, 12
    lea rdx, [rip + t25_l195]
    call rt_check_eq
    # v_tr_zero
    mov rdi, 5
    mov rsi, 12
    mov rdx, 0
    call vil_try_restock
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t25_l196]
    call rt_check_eq
    # v_tr_max0
    mov rdi, 5
    mov rsi, 0
    mov rdx, 2
    call vil_try_restock
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l197]
    call rt_check_eq
    # v_ws_00
    mov rdi, 0
    mov rsi, 10
    call vil_workstation_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l198]
    call rt_check_eq
    # v_ws_01
    mov rdi, 0
    mov rsi, 11
    call vil_workstation_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l199]
    call rt_check_eq
    # v_ws_1323
    mov rdi, 13
    mov rsi, 23
    call vil_workstation_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l200]
    call rt_check_eq
    # v_ws_99
    mov rdi, 14
    mov rsi, 10
    call vil_workstation_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l201]
    call rt_check_eq
    # v_pn_0
    mov rdi, 0
    call vil_profession_name_id
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l202]
    call rt_check_eq
    # v_pn_13
    mov rdi, 13
    call vil_profession_name_id
    mov rdi, rax
    mov rsi, 14
    lea rdx, [rip + t25_l203]
    call rt_check_eq
    # v_pn_99
    mov rdi, 99
    call vil_profession_name_id
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l204]
    call rt_check_eq
    # v_pn_m1
    mov rdi, -1
    call vil_profession_name_id
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l205]
    call rt_check_eq
    # v_ts_0
    mov rdi, 123
    mov rsi, 0
    mov rdx, 4
    call vil_trade_selection_index
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l206]
    call rt_check_eq
    # v_ts_1
    mov rdi, 123
    mov rsi, 1
    mov rdx, 4
    call vil_trade_selection_index
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l207]
    call rt_check_eq
    # v_ts_2
    mov rdi, 123
    mov rsi, 2
    mov rdx, 4
    call vil_trade_selection_index
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l208]
    call rt_check_eq
    # v_ts_empty
    mov rdi, 1
    mov rsi, 2
    mov rdx, 0
    call vil_trade_selection_index
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t25_l209]
    call rt_check_eq
    # v_ts_clamp
    mov rdi, 123
    mov rsi, 9
    mov rdx, 4
    call vil_trade_selection_index
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l210]
    call rt_check_eq
    # v_xn_0
    mov rdi, 0
    mov rsi, 0
    call vil_xp_to_next_tier
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t25_l211]
    call rt_check_eq
    # v_xn_10
    mov rdi, 10
    mov rsi, 0
    call vil_xp_to_next_tier
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l212]
    call rt_check_eq
    # v_xn_1
    mov rdi, 1
    mov rsi, 0
    call vil_xp_to_next_tier
    mov rdi, rax
    mov rsi, 9
    lea rdx, [rip + t25_l213]
    call rt_check_eq
    # v_xn_max
    mov rdi, 250
    mov rsi, 4
    call vil_xp_to_next_tier
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l214]
    call rt_check_eq
    # v_tb_1
    mov rdi, 10
    mov rsi, 5
    mov rdx, 64
    mov rcx, 64
    call vil_trade_balance
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l215]
    call rt_check_eq
    # v_tb_0a
    mov rdi, 65
    mov rsi, 5
    mov rdx, 64
    mov rcx, 64
    call vil_trade_balance
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l216]
    call rt_check_eq
    # v_tb_0b
    mov rdi, -1
    mov rsi, 0
    mov rdx, 64
    mov rcx, 64
    call vil_trade_balance
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l217]
    call rt_check_eq
    # v_df_0
    mov rdi, 0
    mov rsi, 10
    call vil_demand_from_uses
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l218]
    call rt_check_eq
    # v_df_5
    mov rdi, 5
    mov rsi, 10
    call vil_demand_from_uses
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t25_l219]
    call rt_check_eq
    # v_df_10
    mov rdi, 10
    mov rsi, 10
    call vil_demand_from_uses
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t25_l220]
    call rt_check_eq
    # v_df_cap
    mov rdi, 20
    mov rsi, 10
    call vil_demand_from_uses
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t25_l221]
    call rt_check_eq
    # v_rt_0
    mov rdi, -100
    call vil_reputation_tier
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l222]
    call rt_check_eq
    # v_rt_1
    mov rdi, -99
    call vil_reputation_tier
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l223]
    call rt_check_eq
    # v_rt_2
    mov rdi, -1
    call vil_reputation_tier
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l224]
    call rt_check_eq
    # v_rt_3
    mov rdi, 0
    call vil_reputation_tier
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l225]
    call rt_check_eq
    # v_rt_4
    mov rdi, 50
    call vil_reputation_tier
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t25_l226]
    call rt_check_eq
    # v_p2_0
    mov rdi, 20
    mov rsi, 0
    call vil_price_for_second_item
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l227]
    call rt_check_eq
    # v_p2_1
    mov rdi, 20
    mov rsi, 1
    call vil_price_for_second_item
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t25_l228]
    call rt_check_eq
    # v_p2_1b
    mov rdi, 1
    mov rsi, 1
    call vil_price_for_second_item
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l229]
    call rt_check_eq
    # v_gm
    mov rdi, 5
    mov rsi, 2
    call vil_gossip_total_major
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l230]
    call rt_check_eq
    # v_gn
    mov rdi, 7
    mov rsi, 4
    call vil_gossip_total_minor
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l231]
    call rt_check_eq
    # l_lb_0
    mov rdi, 4
    mov rsi, 0
    call loot_luck_bonus
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l232]
    call rt_check_eq
    # l_lb_neg
    mov rdi, 0
    mov rsi, 5
    call loot_luck_bonus
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l233]
    call rt_check_eq
    # l_lb_200
    mov rdi, 4
    mov rsi, 50
    call loot_luck_bonus
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l234]
    call rt_check_eq
    # l_ew_0
    mov rdi, 0
    mov rsi, 50
    mov rdx, 4
    call loot_effective_weight
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l235]
    call rt_check_eq
    # l_ew_12
    mov rdi, 10
    mov rsi, 50
    mov rdx, 4
    call loot_effective_weight
    mov rdi, rax
    mov rsi, 12
    lea rdx, [rip + t25_l236]
    call rt_check_eq
    # l_ew_lo
    mov rdi, 1
    mov rsi, 0
    mov rdx, -4
    call loot_effective_weight
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l237]
    call rt_check_eq
    # l_pick_null
    mov rdi, 0
    mov rsi, 3
    mov rdx, 5
    call loot_weight_pick
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t25_l238]
    call rt_check_eq
    # l_pick_n0
    lea rdi, [rip + t25_loot]
    mov rsi, 0
    mov rdx, 5
    call loot_weight_pick
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t25_l239]
    call rt_check_eq
    # l_rolls_0
    mov rdi, 1
    mov rsi, 3
    mov rdx, 0
    mov rcx, 0
    call loot_rolls
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l240]
    call rt_check_eq
    # l_rolls_seed4
    mov rdi, 1
    mov rsi, 3
    mov rdx, 4
    mov rcx, 0
    call loot_rolls
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l241]
    call rt_check_eq
    # l_rolls_luck8
    mov rdi, 0
    mov rsi, 1
    mov rdx, 0
    mov rcx, 8
    call loot_rolls
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l242]
    call rt_check_eq
    # l_rolls_neg
    mov rdi, -5
    mov rsi, -1
    mov rdx, 0
    mov rcx, 0
    call loot_rolls
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l243]
    call rt_check_eq
    # l_br_0
    mov rdi, 0
    mov rsi, 50
    call loot_bonus_rolls
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l244]
    call rt_check_eq
    # l_br_0c
    mov rdi, 5
    mov rsi, 0
    call loot_bonus_rolls
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l245]
    call rt_check_eq
    # l_br_20
    mov rdi, 1
    mov rsi, 50
    call loot_bonus_rolls
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t25_l246]
    call rt_check_eq
    # l_br_6
    mov rdi, 3
    mov rsi, 500
    call loot_bonus_rolls
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t25_l247]
    call rt_check_eq
    # l_sc_0
    mov rdi, 2
    mov rsi, 5
    mov rdx, 0
    call loot_stack_count
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l248]
    call rt_check_eq
    # l_sc_3
    mov rdi, 2
    mov rsi, 5
    mov rdx, 3
    call loot_stack_count
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t25_l249]
    call rt_check_eq
    # l_sc_neg
    mov rdi, 2
    mov rsi, 2
    mov rdx, -7
    call loot_stack_count
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l250]
    call rt_check_eq
    # l_sc_rev
    mov rdi, 5
    mov rsi, 2
    mov rdx, 0
    call loot_stack_count
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t25_l251]
    call rt_check_eq
    # l_ch_0
    mov rdi, 0
    mov rsi, 0
    call loot_chance_hit
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l252]
    call rt_check_eq
    # l_ch_1
    mov rdi, 900
    mov rsi, 10
    call loot_chance_hit
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l253]
    call rt_check_eq
    # l_ch_mid
    mov rdi, 500
    mov rsi, 0
    call loot_chance_hit
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l254]
    call rt_check_eq
    # l_qr_neg
    mov rdi, -1
    mov rsi, 5
    call loot_quality_roll
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l255]
    call rt_check_eq
    # l_qr_0
    mov rdi, 3
    mov rsi, 0
    call loot_quality_roll
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l256]
    call rt_check_eq
    # l_qr_2
    mov rdi, 3
    mov rsi, 2
    call loot_quality_roll
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t25_l257]
    call rt_check_eq
    # l_fb_0
    mov rdi, 0
    mov rsi, 5
    mov rdx, 3
    call loot_fortune_bonus
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l258]
    call rt_check_eq
    # l_fb_3
    mov rdi, 3
    mov rsi, 0
    mov rdx, 3
    call loot_fortune_bonus
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l259]
    call rt_check_eq
    # l_fb_3b
    mov rdi, 3
    mov rsi, 3
    mov rdx, 3
    call loot_fortune_bonus
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l260]
    call rt_check_eq
    # l_fb_cap
    mov rdi, 3
    mov rsi, 3
    mov rdx, 1
    call loot_fortune_bonus
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l261]
    call rt_check_eq
    # l_lb0
    mov rdi, 0
    mov rsi, 5
    mov rdx, 0
    call loot_looting_bonus
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l262]
    call rt_check_eq
    # l_lb1
    mov rdi, 3
    mov rsi, 0
    mov rdx, 0
    call loot_looting_bonus
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l263]
    call rt_check_eq
    # l_lb_rare
    mov rdi, 3
    mov rsi, 1
    mov rdx, 500
    call loot_looting_bonus
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l264]
    call rt_check_eq
    # l_lb_big
    mov rdi, 3
    mov rsi, 2
    mov rdx, 500
    call loot_looting_bonus
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l265]
    call rt_check_eq
    # l_fw_1
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call loot_fishing_wait
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t25_l266]
    call rt_check_eq
    # l_fw_2
    mov rdi, 1
    mov rsi, 0
    mov rdx, 0
    call loot_fishing_wait
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t25_l267]
    call rt_check_eq
    # l_fw_3
    mov rdi, 0
    mov rsi, 10
    mov rdx, 0
    call loot_fishing_wait
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t25_l268]
    call rt_check_eq
    # l_fw_4
    mov rdi, 0
    mov rsi, 0
    mov rdx, 600
    call loot_fishing_wait
    mov rdi, rax
    mov rsi, 199
    lea rdx, [rip + t25_l269]
    call rt_check_eq
    # l_fc_0
    mov rdi, 849
    call loot_fishing_category
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l270]
    call rt_check_eq
    # l_fc_1
    mov rdi, 850
    call loot_fishing_category
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l271]
    call rt_check_eq
    # l_fc_2
    mov rdi, 950
    call loot_fishing_category
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l272]
    call rt_check_eq
    # l_fc_3
    mov rdi, 985
    call loot_fishing_category
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l273]
    call rt_check_eq
    # l_fr_0
    mov rdi, 500
    mov rsi, 0
    call loot_fishing_rarity
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l274]
    call rt_check_eq
    # l_fr_1
    mov rdi, 800
    mov rsi, 10
    call loot_fishing_rarity
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l275]
    call rt_check_eq
    # l_fr_2
    mov rdi, 900
    mov rsi, 10
    call loot_fishing_rarity
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l276]
    call rt_check_eq
    # l_fr_3
    mov rdi, 980
    mov rsi, 10
    call loot_fishing_rarity
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l277]
    call rt_check_eq
    # l_fx_0
    mov rdi, 0
    call loot_fishing_xp
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l278]
    call rt_check_eq
    # l_fx_1
    mov rdi, 1
    call loot_fishing_xp
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t25_l279]
    call rt_check_eq
    # l_fx_2
    mov rdi, 2
    call loot_fishing_xp
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t25_l280]
    call rt_check_eq
    # l_fx_3
    mov rdi, 3
    call loot_fishing_xp
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t25_l281]
    call rt_check_eq
    # l_sx_0
    mov rdi, 0
    call loot_smelt_xp
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l282]
    call rt_check_eq
    # l_sx_4
    mov rdi, 4
    call loot_smelt_xp
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t25_l283]
    call rt_check_eq
    # l_sx_9
    mov rdi, 9
    call loot_smelt_xp
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l284]
    call rt_check_eq
    # l_ct_0
    mov rdi, 0
    call loot_cook_time
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t25_l285]
    call rt_check_eq
    # l_ct_1
    mov rdi, 1
    call loot_cook_time
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t25_l286]
    call rt_check_eq
    # l_ct_2
    mov rdi, 2
    call loot_cook_time
    mov rdi, rax
    mov rsi, 600
    lea rdx, [rip + t25_l287]
    call rt_check_eq
    # l_ct_9
    mov rdi, 9
    call loot_cook_time
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t25_l288]
    call rt_check_eq
    # l_cxm_1
    mov rdi, 1
    call loot_cook_xp_multiplier
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l289]
    call rt_check_eq
    # l_cxm_0
    mov rdi, 0
    call loot_cook_xp_multiplier
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l290]
    call rt_check_eq
    # l_cr_0
    mov rdi, 0
    call loot_chest_rolls
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l291]
    call rt_check_eq
    # l_cr_3
    mov rdi, 3
    call loot_chest_rolls
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t25_l292]
    call rt_check_eq
    # l_cr_9
    mov rdi, 9
    call loot_chest_rolls
    mov rdi, rax
    mov rsi, 12
    lea rdx, [rip + t25_l293]
    call rt_check_eq
    # l_clq_0
    mov rdi, 0
    call loot_chest_luck_quality
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l294]
    call rt_check_eq
    # l_clq_3
    mov rdi, 3
    call loot_chest_luck_quality
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l295]
    call rt_check_eq
    # l_clq_9
    mov rdi, 9
    call loot_chest_luck_quality
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t25_l296]
    call rt_check_eq
    # l_sb_0
    mov rdi, 0
    mov rsi, 0
    call loot_shears_bonus
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l297]
    call rt_check_eq
    # l_sb_1
    mov rdi, 0
    mov rsi, 1
    call loot_shears_bonus
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l298]
    call rt_check_eq
    # l_sb_2
    mov rdi, 2
    mov rsi, 0
    call loot_shears_bonus
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l299]
    call rt_check_eq
    # l_ab_0
    mov rdi, 0
    mov rsi, 5
    call loot_affinity_boost
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l300]
    call rt_check_eq
    # l_ab_1
    mov rdi, 3
    mov rsi, 2
    call loot_affinity_boost
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l301]
    call rt_check_eq
    # l_ab_cap
    mov rdi, 99
    mov rsi, 2
    call loot_affinity_boost
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t25_l302]
    call rt_check_eq
    # l_ab_neg
    mov rdi, 3
    mov rsi, -1
    call loot_affinity_boost
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l303]
    call rt_check_eq
    # l_rw_0
    mov rdi, 0
    mov rsi, 5
    call loot_rare_weight_bonus
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l304]
    call rt_check_eq
    # l_rw_1
    mov rdi, 3
    mov rsi, 0
    call loot_rare_weight_bonus
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l305]
    call rt_check_eq
    # l_rw_2
    mov rdi, 3
    mov rsi, 2
    call loot_rare_weight_bonus
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t25_l306]
    call rt_check_eq
    # l_nc_0
    mov rdi, 0
    call loot_nugget_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l307]
    call rt_check_eq
    # l_nc_3
    mov rdi, 3
    call loot_nugget_count
    mov rdi, rax
    mov rsi, 27
    lea rdx, [rip + t25_l308]
    call rt_check_eq
    # l_nc_cap
    mov rdi, 99
    call loot_nugget_count
    mov rdi, rax
    mov rsi, 576
    lea rdx, [rip + t25_l309]
    call rt_check_eq
    # l_in_0
    mov rdi, 8
    call loot_ingot_from_nuggets
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l310]
    call rt_check_eq
    # l_in_1
    mov rdi, 9
    call loot_ingot_from_nuggets
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l311]
    call rt_check_eq
    # l_in_2
    mov rdi, 20
    call loot_ingot_from_nuggets
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l312]
    call rt_check_eq
    # l_adc_0
    mov rdi, 0
    mov rsi, 0
    call loot_armor_drop_chance
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t25_l313]
    call rt_check_eq
    # l_adc_1
    mov rdi, 2
    mov rsi, 5
    call loot_armor_drop_chance
    mov rdi, rax
    mov rsi, 250
    lea rdx, [rip + t25_l314]
    call rt_check_eq
    # l_adc_cap
    mov rdi, 9
    mov rsi, 99
    call loot_armor_drop_chance
    mov rdi, rax
    mov rsi, 1000
    lea rdx, [rip + t25_l315]
    call rt_check_eq
    # l_wsc_0
    mov rdi, 0
    call loot_wither_skull_chance
    mov rdi, rax
    mov rsi, 25
    lea rdx, [rip + t25_l316]
    call rt_check_eq
    # l_wsc_3
    mov rdi, 3
    call loot_wither_skull_chance
    mov rdi, rax
    mov rsi, 55
    lea rdx, [rip + t25_l317]
    call rt_check_eq
    # l_wsc_cap
    mov rdi, 999
    call loot_wither_skull_chance
    mov rdi, rax
    mov rsi, 1000
    lea rdx, [rip + t25_l318]
    call rt_check_eq
    # l_edc_0
    mov rdi, 0
    mov rsi, 100
    call loot_extra_drop_chance
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t25_l319]
    call rt_check_eq
    # l_edc_1
    mov rdi, 2
    mov rsi, 100
    call loot_extra_drop_chance
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t25_l320]
    call rt_check_eq
    # l_edc_cap
    mov rdi, 99
    mov rsi, 990
    call loot_extra_drop_chance
    mov rdi, rax
    mov rsi, 1000
    lea rdx, [rip + t25_l321]
    call rt_check_eq
    # s_sp_0
    mov rdi, 0
    call st_spacing
    mov rdi, rax
    mov rsi, 32
    lea rdx, [rip + t25_l322]
    call rt_check_eq
    # s_sp_1
    mov rdi, 1
    call st_spacing
    mov rdi, rax
    mov rsi, 80
    lea rdx, [rip + t25_l323]
    call rt_check_eq
    # s_sp_5
    mov rdi, 5
    call st_spacing
    mov rdi, rax
    mov rsi, 32
    lea rdx, [rip + t25_l324]
    call rt_check_eq
    # s_sp_11
    mov rdi, 11
    call st_spacing
    mov rdi, rax
    mov rsi, 128
    lea rdx, [rip + t25_l325]
    call rt_check_eq
    # s_sp_99
    mov rdi, 99
    call st_spacing
    mov rdi, rax
    mov rsi, 32
    lea rdx, [rip + t25_l326]
    call rt_check_eq
    # s_se_0
    mov rdi, 0
    call st_separation
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t25_l327]
    call rt_check_eq
    # s_se_1
    mov rdi, 1
    call st_separation
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t25_l328]
    call rt_check_eq
    # s_se_11
    mov rdi, 11
    call st_separation
    mov rdi, rax
    mov rsi, 32
    lea rdx, [rip + t25_l329]
    call rt_check_eq
    # s_se_99
    mov rdi, 99
    call st_separation
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t25_l330]
    call rt_check_eq
    # s_sa_0
    mov rdi, 0
    call st_salt
    mov rdi, rax
    mov rsi, 10387312
    lea rdx, [rip + t25_l331]
    call rt_check_eq
    # s_sa_13
    mov rdi, 13
    call st_salt
    mov rdi, rax
    mov rsi, 10387330
    lea rdx, [rip + t25_l332]
    call rt_check_eq
    # s_sa_99
    mov rdi, 99
    call st_salt
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l333]
    call rt_check_eq
    # s_rc_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 32
    mov rcx, 0
    call st_ring_center
    mov rdi, rax
    mov rsi, 128
    lea rdx, [rip + t25_l334]
    call rt_check_eq
    # s_rc_1
    mov rdi, 0
    mov rsi, 1
    mov rdx, 32
    mov rcx, 0
    call st_ring_center
    mov rdi, rax
    mov rsi, 257
    lea rdx, [rip + t25_l335]
    call rt_check_eq
    # s_rg0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, 2
    mov r8, 0
    call st_region_center
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l336]
    call rt_check_eq
    # s_shr_0
    mov rdi, 0
    call st_stronghold_ring
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l337]
    call rt_check_eq
    # s_shr_1
    mov rdi, 1
    call st_stronghold_ring
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l338]
    call rt_check_eq
    # s_shr_3
    mov rdi, 3
    call st_stronghold_ring
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l339]
    call rt_check_eq
    # s_shr_6
    mov rdi, 6
    call st_stronghold_ring
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l340]
    call rt_check_eq
    # s_shr_11
    mov rdi, 11
    call st_stronghold_ring
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t25_l341]
    call rt_check_eq
    # s_shr_21
    mov rdi, 21
    call st_stronghold_ring
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t25_l342]
    call rt_check_eq
    # s_shr_41
    mov rdi, 41
    call st_stronghold_ring
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t25_l343]
    call rt_check_eq
    # s_shr_99
    mov rdi, 99
    call st_stronghold_ring
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t25_l344]
    call rt_check_eq
    # s_shd_1
    mov rdi, 1
    call st_stronghold_radius
    mov rdi, rax
    mov rsi, 1408
    lea rdx, [rip + t25_l345]
    call rt_check_eq
    # s_shd_6
    mov rdi, 6
    call st_stronghold_radius
    mov rdi, rax
    mov rsi, 8960
    lea rdx, [rip + t25_l346]
    call rt_check_eq
    # s_shd_0
    mov rdi, 0
    call st_stronghold_radius
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l347]
    call rt_check_eq
    # s_shc_1
    mov rdi, 1
    call st_stronghold_count
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l348]
    call rt_check_eq
    # s_shc_6
    mov rdi, 6
    call st_stronghold_count
    mov rdi, rax
    mov rsi, 40
    lea rdx, [rip + t25_l349]
    call rt_check_eq
    # s_shc_0
    mov rdi, 0
    call st_stronghold_count
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l350]
    call rt_check_eq
    # s_pw_0_0
    mov rdi, 0
    mov rsi, 0
    call st_piece_weight
    mov rdi, rax
    mov rsi, 30
    lea rdx, [rip + t25_l351]
    call rt_check_eq
    # s_pw_0_3
    mov rdi, 0
    mov rsi, 3
    call st_piece_weight
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t25_l352]
    call rt_check_eq
    # s_pw_1_0
    mov rdi, 1
    mov rsi, 0
    call st_piece_weight
    mov rdi, rax
    mov rsi, 40
    lea rdx, [rip + t25_l353]
    call rt_check_eq
    # s_pw_2_2
    mov rdi, 2
    mov rsi, 2
    call st_piece_weight
    mov rdi, rax
    mov rsi, 30
    lea rdx, [rip + t25_l354]
    call rt_check_eq
    # s_pw_9
    mov rdi, 9
    mov rsi, 0
    call st_piece_weight
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t25_l355]
    call rt_check_eq
    # s_pl_0
    mov rdi, 0
    call st_piece_limit
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l356]
    call rt_check_eq
    # s_pl_1
    mov rdi, 1
    call st_piece_limit
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t25_l357]
    call rt_check_eq
    # s_pl_9
    mov rdi, 9
    call st_piece_limit
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l358]
    call rt_check_eq
    # s_rs_5
    mov rdi, 5
    call st_rotation_steps
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l359]
    call rt_check_eq
    # s_rs_7
    mov rdi, 7
    call st_rotation_steps
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l360]
    call rt_check_eq
    # s_rq_0
    mov rdi, 0
    call st_rotation_quarter_turns
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l361]
    call rt_check_eq
    # s_rq_1
    mov rdi, 1
    call st_rotation_quarter_turns
    mov rdi, rax
    mov rsi, 90
    lea rdx, [rip + t25_l362]
    call rt_check_eq
    # s_rq_2
    mov rdi, 2
    call st_rotation_quarter_turns
    mov rdi, rax
    mov rsi, 180
    lea rdx, [rip + t25_l363]
    call rt_check_eq
    # s_rq_3
    mov rdi, 3
    call st_rotation_quarter_turns
    mov rdi, rax
    mov rsi, 270
    lea rdx, [rip + t25_l364]
    call rt_check_eq
    # s_rq_9
    mov rdi, 9
    call st_rotation_quarter_turns
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l365]
    call rt_check_eq
    # s_mir_0
    mov rdi, -1
    mov rsi, 0
    call st_mirror
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l366]
    call rt_check_eq
    # s_mir_1
    mov rdi, 5
    mov rsi, 6
    call st_mirror
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l367]
    call rt_check_eq
    # s_mir_2
    mov rdi, 2
    mov rsi, 0
    call st_mirror
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l368]
    call rt_check_eq
    # s_cc_0
    mov rdi, 0
    call st_chest_count
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l369]
    call rt_check_eq
    # s_cc_2
    mov rdi, 2
    call st_chest_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l370]
    call rt_check_eq
    # s_cc_9
    mov rdi, 9
    call st_chest_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l371]
    call rt_check_eq
    # s_lt_0
    mov rdi, 0
    mov rsi, 2
    call st_loot_tier
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l372]
    call rt_check_eq
    # s_lt_1
    mov rdi, 1
    mov rsi, 9
    call st_loot_tier
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l373]
    call rt_check_eq
    # s_lt_5
    mov rdi, 5
    mov rsi, 0
    call st_loot_tier
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l374]
    call rt_check_eq
    # s_lt_9
    mov rdi, 9
    mov rsi, 1
    call st_loot_tier
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l375]
    call rt_check_eq
    # s_lt_9b
    mov rdi, 9
    mov rsi, 3
    call st_loot_tier
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l376]
    call rt_check_eq
    # s_sc_0
    mov rdi, 1
    call st_spawner_count
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l377]
    call rt_check_eq
    # s_sc_3
    mov rdi, 3
    call st_spawner_count
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l378]
    call rt_check_eq
    # s_sc_9
    mov rdi, 9
    call st_spawner_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l379]
    call rt_check_eq
    # s_sc_10
    mov rdi, 10
    call st_spawner_count
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t25_l380]
    call rt_check_eq
    # s_sc_2
    mov rdi, 2
    call st_spawner_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l381]
    call rt_check_eq
    # s_ms_1
    mov rdi, 1
    call st_mob_spawns
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t25_l382]
    call rt_check_eq
    # s_ms_3
    mov rdi, 3
    call st_mob_spawns
    mov rdi, rax
    mov rsi, 80
    lea rdx, [rip + t25_l383]
    call rt_check_eq
    # s_ms_9
    mov rdi, 9
    call st_mob_spawns
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t25_l384]
    call rt_check_eq
    # s_ms_10
    mov rdi, 10
    call st_mob_spawns
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t25_l385]
    call rt_check_eq
    # s_ms_0
    mov rdi, 0
    call st_mob_spawns
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l386]
    call rt_check_eq
    # s_vt_0
    mov rdi, 0
    mov rsi, 0
    call st_village_tier
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l387]
    call rt_check_eq
    # s_vt_1
    mov rdi, 4
    mov rsi, 0
    call st_village_tier
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l388]
    call rt_check_eq
    # s_vt_2
    mov rdi, 10
    mov rsi, 0
    call st_village_tier
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l389]
    call rt_check_eq
    # s_vt_3
    mov rdi, 20
    mov rsi, 0
    call st_village_tier
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l390]
    call rt_check_eq
    # s_vt_4
    mov rdi, 35
    mov rsi, 0
    call st_village_tier
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t25_l391]
    call rt_check_eq
    # s_vt_4b
    mov rdi, 2
    mov rsi, 2
    call st_village_tier
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l392]
    call rt_check_eq
    # s_vbw_0
    mov rdi, 0
    mov rsi, 0
    call st_village_building_weight
    mov rdi, rax
    mov rsi, 30
    lea rdx, [rip + t25_l393]
    call rt_check_eq
    # s_vbw_1
    mov rdi, 1
    mov rsi, 1
    call st_village_building_weight
    mov rdi, rax
    mov rsi, 25
    lea rdx, [rip + t25_l394]
    call rt_check_eq
    # s_vbw_2
    mov rdi, 2
    mov rsi, 2
    call st_village_building_weight
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t25_l395]
    call rt_check_eq
    # s_bmc_0
    mov rdi, 0
    mov rsi, 3
    call st_building_max_count
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l396]
    call rt_check_eq
    # s_bmc_1
    mov rdi, 1
    mov rsi, 4
    call st_building_max_count
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t25_l397]
    call rt_check_eq
    # s_bmc_2
    mov rdi, 2
    mov rsi, 0
    call st_building_max_count
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l398]
    call rt_check_eq
    # s_bmc_3
    mov rdi, 3
    mov rsi, 0
    call st_building_max_count
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l399]
    call rt_check_eq
    # s_sbc_0
    mov rdi, 0
    call st_structure_block_count
    mov rdi, rax
    mov rsi, 120
    lea rdx, [rip + t25_l400]
    call rt_check_eq
    # s_sbc_1
    mov rdi, 1
    call st_structure_block_count
    mov rdi, rax
    mov rsi, 400
    lea rdx, [rip + t25_l401]
    call rt_check_eq
    # s_sbc_9
    mov rdi, 9
    call st_structure_block_count
    mov rdi, rax
    mov rsi, 80
    lea rdx, [rip + t25_l402]
    call rt_check_eq
    # s_pr_0
    mov rdi, 1
    mov rsi, 0
    call st_palette_rotation
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l403]
    call rt_check_eq
    # s_pr_1
    mov rdi, 1
    mov rsi, 1
    call st_palette_rotation
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l404]
    call rt_check_eq
    # s_pr_2
    mov rdi, 1
    mov rsi, 2
    call st_palette_rotation
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l405]
    call rt_check_eq
    # s_pr_9
    mov rdi, 1
    mov rsi, 9
    call st_palette_rotation
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l406]
    call rt_check_eq
    # s_jd_0
    mov rdi, 0
    call st_jigsaw_depth_limit
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t25_l407]
    call rt_check_eq
    # s_jd_1
    mov rdi, 1
    call st_jigsaw_depth_limit
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t25_l408]
    call rt_check_eq
    # s_jd_3
    mov rdi, 3
    call st_jigsaw_depth_limit
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t25_l409]
    call rt_check_eq
    # s_jd_9
    mov rdi, 9
    call st_jigsaw_depth_limit
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t25_l410]
    call rt_check_eq
    # s_fs_0
    mov rdi, 0
    call st_feature_spacing
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l411]
    call rt_check_eq
    # s_fs_3
    mov rdi, 3
    call st_feature_spacing
    mov rdi, rax
    mov rsi, 16
    lea rdx, [rip + t25_l412]
    call rt_check_eq
    # s_fs_9
    mov rdi, 9
    call st_feature_spacing
    mov rdi, rax
    mov rsi, 32
    lea rdx, [rip + t25_l413]
    call rt_check_eq
    # s_om_0
    mov rdi, 50
    mov rsi, 63
    call st_ocean_monument_depth
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t25_l414]
    call rt_check_eq
    # s_om_1
    mov rdi, 30
    mov rsi, 63
    call st_ocean_monument_depth
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t25_l415]
    call rt_check_eq
    # s_om_2
    mov rdi, 0
    mov rsi, 63
    call st_ocean_monument_depth
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t25_l416]
    call rt_check_eq
    # loot_weight_pick roll boundaries
    lea rdi, [rip + t25_loot]
    mov esi, 2
    xor edx, edx
    call loot_weight_pick
    mov rdi, rax
    mov esi, 0
    lea rdx, [rip + t25_l_p0]
    call rt_check_eq
    lea rdi, [rip + t25_loot]
    mov esi, 2
    mov edx, 10
    call loot_weight_pick
    mov rdi, rax
    mov esi, 1
    lea rdx, [rip + t25_l_p1]
    call rt_check_eq
    add rsp, 8
    pop rbx
    ret

.section .rodata
t25_l0: .asciz "ef_ben_1"
t25_l1: .asciz "ef_ben_0"
t25_l2: .asciz "ef_harm_2"
t25_l3: .asciz "ef_harm_1"
t25_l4: .asciz "ef_inst_6"
t25_l5: .asciz "ef_inst_1"
t25_l6: .asciz "ef_neu_0"
t25_l7: .asciz "ef_neu_1"
t25_l8: .asciz "ef_cap_11"
t25_l9: .asciz "ef_cap_1"
t25_l10: .asciz "ef_clamp_neg"
t25_l11: .asciz "ef_clamp_hi"
t25_l12: .asciz "ef_clamp_7"
t25_l13: .asciz "ef_md_newamp"
t25_l14: .asciz "ef_md_oldamp"
t25_l15: .asciz "ef_md_eqlong"
t25_l16: .asciz "ef_md_eqshort"
t25_l17: .asciz "ef_md_zero"
t25_l18: .asciz "ef_ma_up"
t25_l19: .asciz "ef_ma_keep"
t25_l20: .asciz "ef_iv_0"
t25_l21: .asciz "ef_iv_1"
t25_l22: .asciz "ef_iv_2"
t25_l23: .asciz "ef_iv_3"
t25_l24: .asciz "ef_iv_9"
t25_l25: .asciz "ef_tc_100"
t25_l26: .asciz "ef_tc_101"
t25_l27: .asciz "ef_tc_0"
t25_l28: .asciz "ef_tc_amp1"
t25_l29: .asciz "ef_heal_0"
t25_l30: .asciz "ef_heal_2"
t25_l31: .asciz "ef_harm_0"
t25_l32: .asciz "ef_harm_1"
t25_l33: .asciz "ef_pois_0"
t25_l34: .asciz "ef_pois_2"
t25_l35: .asciz "ef_with_0"
t25_l36: .asciz "ef_with_1"
t25_l37: .asciz "ef_ms_0"
t25_l38: .asciz "ef_ms_2"
t25_l39: .asciz "ef_sl_0"
t25_l40: .asciz "ef_sl_1"
t25_l41: .asciz "ef_has_0"
t25_l42: .asciz "ef_has_1"
t25_l43: .asciz "ef_fat_0"
t25_l44: .asciz "ef_fat_1"
t25_l45: .asciz "ef_fat_2"
t25_l46: .asciz "ef_fat_3"
t25_l47: .asciz "ef_fat_4"
t25_l48: .asciz "ef_ad_0"
t25_l49: .asciz "ef_ad_2"
t25_l50: .asciz "ef_as_0"
t25_l51: .asciz "ef_as_3"
t25_l52: .asciz "ef_hb_0"
t25_l53: .asciz "ef_hb_2"
t25_l54: .asciz "ef_ab_1"
t25_l55: .asciz "ef_res_0"
t25_l56: .asciz "ef_res_4"
t25_l57: .asciz "ef_res_9"
t25_l58: .asciz "ef_jump_0"
t25_l59: .asciz "ef_jump_2"
t25_l60: .asciz "ef_drain_0"
t25_l61: .asciz "ef_drain_1"
t25_l62: .asciz "ef_drain_2"
t25_l63: .asciz "ef_drain_3"
t25_l64: .asciz "ef_sat_00"
t25_l65: .asciz "ef_sat_10"
t25_l66: .asciz "ef_xp_0"
t25_l67: .asciz "ef_xp_2"
t25_l68: .asciz "ef_luck_0"
t25_l69: .asciz "ef_luck_3"
t25_l70: .asciz "ef_unluck_2"
t25_l71: .asciz "ef_glow"
t25_l72: .asciz "ef_dark_2"
t25_l73: .asciz "ef_wind_2"
t25_l74: .asciz "ef_weave_1"
t25_l75: .asciz "ef_oozing"
t25_l76: .asciz "ef_inf_0"
t25_l77: .asciz "ef_inf_2"
t25_l78: .asciz "ef_beacon_0"
t25_l79: .asciz "ef_beacon_1"
t25_l80: .asciz "ef_beacon_2"
t25_l81: .asciz "ef_beacon_3"
t25_l82: .asciz "ef_beacon_4"
t25_l83: .asciz "ef_beacon_9"
t25_l84: .asciz "ef_bp_5"
t25_l85: .asciz "ef_bp_2"
t25_l86: .asciz "ef_bs_12"
t25_l87: .asciz "ef_bs_5"
t25_l88: .asciz "ef_bt_0"
t25_l89: .asciz "ef_bt_1"
t25_l90: .asciz "ef_bt_3"
t25_l91: .asciz "ef_bt_9"
t25_l92: .asciz "ef_ba_11"
t25_l93: .asciz "ef_ba_01"
t25_l94: .asciz "ef_ba_21"
t25_l95: .asciz "ef_ba_m1"
t25_l96: .asciz "ef_heal_amt"
t25_l97: .asciz "ef_dmg_tot"
t25_l98: .asciz "ef_dmg_0"
t25_l99: .asciz "ef_rem_1"
t25_l100: .asciz "ef_rem_2"
t25_l101: .asciz "ef_rem_3"
t25_l102: .asciz "ef_rem_4"
t25_l103: .asciz "ef_milk_b"
t25_l104: .asciz "ef_milk_h"
t25_l105: .asciz "ef_ch_5"
t25_l106: .asciz "ef_ch_0"
t25_l107: .asciz "ef_ch_hi"
t25_l108: .asciz "ef_col_1"
t25_l109: .asciz "ef_col_6"
t25_l110: .asciz "ef_col_99"
t25_l111: .asciz "v_gv_0"
t25_l112: .asciz "v_gv_1"
t25_l113: .asciz "v_gv_5"
t25_l114: .asciz "v_gv_9"
t25_l115: .asciz "v_gd_1"
t25_l116: .asciz "v_gd_5"
t25_l117: .asciz "v_gd_0"
t25_l118: .asciz "v_gd_100"
t25_l119: .asciz "v_ga_205"
t25_l120: .asciz "v_ga_150"
t25_l121: .asciz "v_ga_neg"
t25_l122: .asciz "v_ga_5"
t25_l123: .asciz "v_rep_0"
t25_l124: .asciz "v_rep_20"
t25_l125: .asciz "v_rep_cap"
t25_l126: .asciz "v_rep_min"
t25_l127: .asciz "v_pr_0"
t25_l128: .asciz "v_pr_10"
t25_l129: .asciz "v_pr_m10"
t25_l130: .asciz "v_pr_m20"
t25_l131: .asciz "v_pa_20"
t25_l132: .asciz "v_pa_1"
t25_l133: .asciz "v_pa_64"
t25_l134: .asciz "v_pa_hero"
t25_l135: .asciz "v_pa_zero"
t25_l136: .asciz "v_dem_hi"
t25_l137: .asciz "v_dem_lo"
t25_l138: .asciz "v_dem_0"
t25_l139: .asciz "v_dem_cap"
t25_l140: .asciz "v_dem_none"
t25_l141: .asciz "v_restock_1"
t25_l142: .asciz "v_restock_3"
t25_l143: .asciz "v_restock_heal"
t25_l144: .asciz "v_restock_iv"
t25_l145: .asciz "v_restock_iv0"
t25_l146: .asciz "v_tx_0"
t25_l147: .asciz "v_tx_1"
t25_l148: .asciz "v_tx_2"
t25_l149: .asciz "v_tx_3"
t25_l150: .asciz "v_tx_4"
t25_l151: .asciz "v_tx_5"
t25_l152: .asciz "v_tf_9"
t25_l153: .asciz "v_tf_10"
t25_l154: .asciz "v_tf_69"
t25_l155: .asciz "v_tf_70"
t25_l156: .asciz "v_tf_149"
t25_l157: .asciz "v_tf_150"
t25_l158: .asciz "v_tf_249"
t25_l159: .asciz "v_tf_250"
t25_l160: .asciz "v_tn_0"
t25_l161: .asciz "v_tn_1"
t25_l162: .asciz "v_tn_4"
t25_l163: .asciz "v_tn_9"
t25_l164: .asciz "v_un_00"
t25_l165: .asciz "v_un_10"
t25_l166: .asciz "v_un_12"
t25_l167: .asciz "v_cure_5"
t25_l168: .asciz "v_cure_0"
t25_l169: .asciz "v_cure_5b"
t25_l170: .asciz "v_hero_0"
t25_l171: .asciz "v_hero_9"
t25_l172: .asciz "v_sp_0"
t25_l173: .asciz "v_sp_half"
t25_l174: .asciz "v_sp_less"
t25_l175: .asciz "v_sp_odd"
t25_l176: .asciz "v_pc_lo"
t25_l177: .asciz "v_pc_hi"
t25_l178: .asciz "v_pc_mid"
t25_l179: .asciz "v_gc_0"
t25_l180: .asciz "v_gc_1"
t25_l181: .asciz "v_gc_4"
t25_l182: .asciz "v_gc_9"
t25_l183: .asciz "v_gw_0"
t25_l184: .asciz "v_gw_5"
t25_l185: .asciz "v_gw_1"
t25_l186: .asciz "v_txp_0"
t25_l187: .asciz "v_txp_2"
t25_l188: .asciz "v_txp_4"
t25_l189: .asciz "v_txp_4d"
t25_l190: .asciz "v_tup_0"
t25_l191: .asciz "v_tup_5"
t25_l192: .asciz "v_tup_10"
t25_l193: .asciz "v_tup_11"
t25_l194: .asciz "v_tup_none"
t25_l195: .asciz "v_tr_restock"
t25_l196: .asciz "v_tr_zero"
t25_l197: .asciz "v_tr_max0"
t25_l198: .asciz "v_ws_00"
t25_l199: .asciz "v_ws_01"
t25_l200: .asciz "v_ws_1323"
t25_l201: .asciz "v_ws_99"
t25_l202: .asciz "v_pn_0"
t25_l203: .asciz "v_pn_13"
t25_l204: .asciz "v_pn_99"
t25_l205: .asciz "v_pn_m1"
t25_l206: .asciz "v_ts_0"
t25_l207: .asciz "v_ts_1"
t25_l208: .asciz "v_ts_2"
t25_l209: .asciz "v_ts_empty"
t25_l210: .asciz "v_ts_clamp"
t25_l211: .asciz "v_xn_0"
t25_l212: .asciz "v_xn_10"
t25_l213: .asciz "v_xn_1"
t25_l214: .asciz "v_xn_max"
t25_l215: .asciz "v_tb_1"
t25_l216: .asciz "v_tb_0a"
t25_l217: .asciz "v_tb_0b"
t25_l218: .asciz "v_df_0"
t25_l219: .asciz "v_df_5"
t25_l220: .asciz "v_df_10"
t25_l221: .asciz "v_df_cap"
t25_l222: .asciz "v_rt_0"
t25_l223: .asciz "v_rt_1"
t25_l224: .asciz "v_rt_2"
t25_l225: .asciz "v_rt_3"
t25_l226: .asciz "v_rt_4"
t25_l227: .asciz "v_p2_0"
t25_l228: .asciz "v_p2_1"
t25_l229: .asciz "v_p2_1b"
t25_l230: .asciz "v_gm"
t25_l231: .asciz "v_gn"
t25_l232: .asciz "l_lb_0"
t25_l233: .asciz "l_lb_neg"
t25_l234: .asciz "l_lb_200"
t25_l235: .asciz "l_ew_0"
t25_l236: .asciz "l_ew_12"
t25_l237: .asciz "l_ew_lo"
t25_l238: .asciz "l_pick_null"
t25_l239: .asciz "l_pick_n0"
t25_l240: .asciz "l_rolls_0"
t25_l241: .asciz "l_rolls_seed4"
t25_l242: .asciz "l_rolls_luck8"
t25_l243: .asciz "l_rolls_neg"
t25_l244: .asciz "l_br_0"
t25_l245: .asciz "l_br_0c"
t25_l246: .asciz "l_br_20"
t25_l247: .asciz "l_br_6"
t25_l248: .asciz "l_sc_0"
t25_l249: .asciz "l_sc_3"
t25_l250: .asciz "l_sc_neg"
t25_l251: .asciz "l_sc_rev"
t25_l252: .asciz "l_ch_0"
t25_l253: .asciz "l_ch_1"
t25_l254: .asciz "l_ch_mid"
t25_l255: .asciz "l_qr_neg"
t25_l256: .asciz "l_qr_0"
t25_l257: .asciz "l_qr_2"
t25_l258: .asciz "l_fb_0"
t25_l259: .asciz "l_fb_3"
t25_l260: .asciz "l_fb_3b"
t25_l261: .asciz "l_fb_cap"
t25_l262: .asciz "l_lb0"
t25_l263: .asciz "l_lb1"
t25_l264: .asciz "l_lb_rare"
t25_l265: .asciz "l_lb_big"
t25_l266: .asciz "l_fw_1"
t25_l267: .asciz "l_fw_2"
t25_l268: .asciz "l_fw_3"
t25_l269: .asciz "l_fw_4"
t25_l270: .asciz "l_fc_0"
t25_l271: .asciz "l_fc_1"
t25_l272: .asciz "l_fc_2"
t25_l273: .asciz "l_fc_3"
t25_l274: .asciz "l_fr_0"
t25_l275: .asciz "l_fr_1"
t25_l276: .asciz "l_fr_2"
t25_l277: .asciz "l_fr_3"
t25_l278: .asciz "l_fx_0"
t25_l279: .asciz "l_fx_1"
t25_l280: .asciz "l_fx_2"
t25_l281: .asciz "l_fx_3"
t25_l282: .asciz "l_sx_0"
t25_l283: .asciz "l_sx_4"
t25_l284: .asciz "l_sx_9"
t25_l285: .asciz "l_ct_0"
t25_l286: .asciz "l_ct_1"
t25_l287: .asciz "l_ct_2"
t25_l288: .asciz "l_ct_9"
t25_l289: .asciz "l_cxm_1"
t25_l290: .asciz "l_cxm_0"
t25_l291: .asciz "l_cr_0"
t25_l292: .asciz "l_cr_3"
t25_l293: .asciz "l_cr_9"
t25_l294: .asciz "l_clq_0"
t25_l295: .asciz "l_clq_3"
t25_l296: .asciz "l_clq_9"
t25_l297: .asciz "l_sb_0"
t25_l298: .asciz "l_sb_1"
t25_l299: .asciz "l_sb_2"
t25_l300: .asciz "l_ab_0"
t25_l301: .asciz "l_ab_1"
t25_l302: .asciz "l_ab_cap"
t25_l303: .asciz "l_ab_neg"
t25_l304: .asciz "l_rw_0"
t25_l305: .asciz "l_rw_1"
t25_l306: .asciz "l_rw_2"
t25_l307: .asciz "l_nc_0"
t25_l308: .asciz "l_nc_3"
t25_l309: .asciz "l_nc_cap"
t25_l310: .asciz "l_in_0"
t25_l311: .asciz "l_in_1"
t25_l312: .asciz "l_in_2"
t25_l313: .asciz "l_adc_0"
t25_l314: .asciz "l_adc_1"
t25_l315: .asciz "l_adc_cap"
t25_l316: .asciz "l_wsc_0"
t25_l317: .asciz "l_wsc_3"
t25_l318: .asciz "l_wsc_cap"
t25_l319: .asciz "l_edc_0"
t25_l320: .asciz "l_edc_1"
t25_l321: .asciz "l_edc_cap"
t25_l322: .asciz "s_sp_0"
t25_l323: .asciz "s_sp_1"
t25_l324: .asciz "s_sp_5"
t25_l325: .asciz "s_sp_11"
t25_l326: .asciz "s_sp_99"
t25_l327: .asciz "s_se_0"
t25_l328: .asciz "s_se_1"
t25_l329: .asciz "s_se_11"
t25_l330: .asciz "s_se_99"
t25_l331: .asciz "s_sa_0"
t25_l332: .asciz "s_sa_13"
t25_l333: .asciz "s_sa_99"
t25_l334: .asciz "s_rc_0"
t25_l335: .asciz "s_rc_1"
t25_l336: .asciz "s_rg0"
t25_l337: .asciz "s_shr_0"
t25_l338: .asciz "s_shr_1"
t25_l339: .asciz "s_shr_3"
t25_l340: .asciz "s_shr_6"
t25_l341: .asciz "s_shr_11"
t25_l342: .asciz "s_shr_21"
t25_l343: .asciz "s_shr_41"
t25_l344: .asciz "s_shr_99"
t25_l345: .asciz "s_shd_1"
t25_l346: .asciz "s_shd_6"
t25_l347: .asciz "s_shd_0"
t25_l348: .asciz "s_shc_1"
t25_l349: .asciz "s_shc_6"
t25_l350: .asciz "s_shc_0"
t25_l351: .asciz "s_pw_0_0"
t25_l352: .asciz "s_pw_0_3"
t25_l353: .asciz "s_pw_1_0"
t25_l354: .asciz "s_pw_2_2"
t25_l355: .asciz "s_pw_9"
t25_l356: .asciz "s_pl_0"
t25_l357: .asciz "s_pl_1"
t25_l358: .asciz "s_pl_9"
t25_l359: .asciz "s_rs_5"
t25_l360: .asciz "s_rs_7"
t25_l361: .asciz "s_rq_0"
t25_l362: .asciz "s_rq_1"
t25_l363: .asciz "s_rq_2"
t25_l364: .asciz "s_rq_3"
t25_l365: .asciz "s_rq_9"
t25_l366: .asciz "s_mir_0"
t25_l367: .asciz "s_mir_1"
t25_l368: .asciz "s_mir_2"
t25_l369: .asciz "s_cc_0"
t25_l370: .asciz "s_cc_2"
t25_l371: .asciz "s_cc_9"
t25_l372: .asciz "s_lt_0"
t25_l373: .asciz "s_lt_1"
t25_l374: .asciz "s_lt_5"
t25_l375: .asciz "s_lt_9"
t25_l376: .asciz "s_lt_9b"
t25_l377: .asciz "s_sc_0"
t25_l378: .asciz "s_sc_3"
t25_l379: .asciz "s_sc_9"
t25_l380: .asciz "s_sc_10"
t25_l381: .asciz "s_sc_2"
t25_l382: .asciz "s_ms_1"
t25_l383: .asciz "s_ms_3"
t25_l384: .asciz "s_ms_9"
t25_l385: .asciz "s_ms_10"
t25_l386: .asciz "s_ms_0"
t25_l387: .asciz "s_vt_0"
t25_l388: .asciz "s_vt_1"
t25_l389: .asciz "s_vt_2"
t25_l390: .asciz "s_vt_3"
t25_l391: .asciz "s_vt_4"
t25_l392: .asciz "s_vt_4b"
t25_l393: .asciz "s_vbw_0"
t25_l394: .asciz "s_vbw_1"
t25_l395: .asciz "s_vbw_2"
t25_l396: .asciz "s_bmc_0"
t25_l397: .asciz "s_bmc_1"
t25_l398: .asciz "s_bmc_2"
t25_l399: .asciz "s_bmc_3"
t25_l400: .asciz "s_sbc_0"
t25_l401: .asciz "s_sbc_1"
t25_l402: .asciz "s_sbc_9"
t25_l403: .asciz "s_pr_0"
t25_l404: .asciz "s_pr_1"
t25_l405: .asciz "s_pr_2"
t25_l406: .asciz "s_pr_9"
t25_l407: .asciz "s_jd_0"
t25_l408: .asciz "s_jd_1"
t25_l409: .asciz "s_jd_3"
t25_l410: .asciz "s_jd_9"
t25_l411: .asciz "s_fs_0"
t25_l412: .asciz "s_fs_3"
t25_l413: .asciz "s_fs_9"
t25_l414: .asciz "s_om_0"
t25_l415: .asciz "s_om_1"
t25_l416: .asciz "s_om_2"
t25_l_p0: .asciz "loot_pick_0"
t25_l_p1: .asciz "loot_pick_10"
.section .note.GNU-stack,"",@progbits
