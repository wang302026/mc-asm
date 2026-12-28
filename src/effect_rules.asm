.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl eff_is_beneficial
    .type eff_is_beneficial, @function
eff_is_beneficial:
    lea rax, [rdi - 1]
    cmp rax, 32
    jae .Lout_eff_is_beneficial
    lea rdx, [rip + .Ltbl_eff_is_beneficial]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_eff_is_beneficial:
    xor eax, eax
    ret

    .globl eff_is_harmful
    .type eff_is_harmful, @function
eff_is_harmful:
    lea rax, [rdi - 2]
    cmp rax, 35
    jae .Lout_eff_is_harmful
    lea rdx, [rip + .Ltbl_eff_is_harmful]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_eff_is_harmful:
    xor eax, eax
    ret

    .globl eff_is_instant
    .type eff_is_instant, @function
eff_is_instant:
    lea rax, [rdi - 6]
    cmp rax, 19
    jae .Lout_eff_is_instant
    lea rdx, [rip + .Ltbl_eff_is_instant]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_eff_is_instant:
    xor eax, eax
    ret

    .globl eff_is_neutral
    .type eff_is_neutral, @function
eff_is_neutral:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call eff_is_beneficial
    cmp rax, 0
    je .Lelse_eff_is_neutral_5
    xor eax, eax
    jmp .Lret_eff_is_neutral_4
.Lelse_eff_is_neutral_5:
    mov rdi, rbx
    call eff_is_harmful
    cmp rax, 0
    je .Lelse_eff_is_neutral_6
    xor eax, eax
    jmp .Lret_eff_is_neutral_4
.Lelse_eff_is_neutral_6:
    mov rax, 1
.Lret_eff_is_neutral_4:
    pop rbx
    ret

    .globl eff_amplifier_cap
    .type eff_amplifier_cap, @function
eff_amplifier_cap:
    lea rax, [rdi - 8]
    cmp rax, 9
    jae .Lout_eff_amplifier_cap
    lea rdx, [rip + .Ltbl_eff_amplifier_cap]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_eff_amplifier_cap:
    mov rax, 255
    ret

    .globl eff_clamp_amp
    .type eff_clamp_amp, @function
eff_clamp_amp:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    cmp r12, 0
    jge .Lelse_eff_clamp_amp_9
    xor eax, eax
    jmp .Lret_eff_clamp_amp_8
.Lelse_eff_clamp_amp_9:
    mov rdi, rbx
    call eff_amplifier_cap
    mov r13, rax
    cmp r12, r13
    jle .Lelse_eff_clamp_amp_10
    mov rax, r13
    jmp .Lret_eff_clamp_amp_8
.Lelse_eff_clamp_amp_10:
    mov rax, r12
.Lret_eff_clamp_amp_8:
    pop r13
    pop r12
    pop rbx
    ret

    .globl eff_merge_duration
    .type eff_merge_duration, @function
eff_merge_duration:
    mov r8, rdx
    mov r9, rcx
    cmp rdi, 0
    jg .Lelse_eff_merge_duration_12
    mov rax, r8
    jmp .Lret_eff_merge_duration_11
.Lelse_eff_merge_duration_12:
    cmp r9, rsi
    jle .Lelse_eff_merge_duration_13
    mov rax, r8
    jmp .Lret_eff_merge_duration_11
.Lelse_eff_merge_duration_13:
    cmp r9, rsi
    jge .Lelse_eff_merge_duration_14
    mov rax, rdi
    jmp .Lret_eff_merge_duration_11
.Lelse_eff_merge_duration_14:
    cmp r8, rdi
    jle .Lelse_eff_merge_duration_15
    mov rax, r8
    jmp .Lret_eff_merge_duration_11
.Lelse_eff_merge_duration_15:
    mov rax, rdi
.Lret_eff_merge_duration_11:
    ret

    .globl eff_merge_amp
    .type eff_merge_amp, @function
eff_merge_amp:
    cmp rsi, rdi
    jle .Lelse_eff_merge_amp_17
    mov rax, rsi
    jmp .Lret_eff_merge_amp_16
.Lelse_eff_merge_amp_17:
    mov rax, rdi
.Lret_eff_merge_amp_16:
    ret

    .globl eff_tick_interval
    .type eff_tick_interval, @function
eff_tick_interval:
    mov rsi, rdi
    cmp rsi, 0
    jge .Lelse_eff_tick_interval_19
    xor esi, esi
.Lelse_eff_tick_interval_19:
    cmp rsi, 3
    jle .Lelse_eff_tick_interval_20
    mov rsi, 3
.Lelse_eff_tick_interval_20:
    mov rax, 50
    mov rcx, rsi
    sar rax, cl
    mov r8, rax
    mov rax, r8
.Lret_eff_tick_interval_18:
    ret

    .globl eff_tick_count
    .type eff_tick_count, @function
eff_tick_count:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    cmp rbx, 0
    jg .Lelse_eff_tick_count_22
    xor eax, eax
    jmp .Lret_eff_tick_count_21
.Lelse_eff_tick_count_22:
    mov rdi, r12
    call eff_tick_interval
    mov r13, rax
    cmp r13, 0
    jg .Lelse_eff_tick_count_23
    xor eax, eax
    jmp .Lret_eff_tick_count_21
.Lelse_eff_tick_count_23:
    mov rax, rbx
    sub rax, 1
    mov r10, r13
    cqo
    idiv r10
    add rax, 1
.Lret_eff_tick_count_21:
    pop r13
    pop r12
    pop rbx
    ret

    .globl eff_instant_heal
    .type eff_instant_heal, @function
eff_instant_heal:
    cmp rdi, 0
    jge .Lelse_eff_instant_heal_25
    xor edi, edi
.Lelse_eff_instant_heal_25:
    cmp rdi, 4
    jle .Lelse_eff_instant_heal_26
    mov rdi, 4
.Lelse_eff_instant_heal_26:
    mov rax, 4
    mov rcx, rdi
    shl rax, cl
    mov rsi, rax
    mov rax, rsi
.Lret_eff_instant_heal_24:
    ret

    .globl eff_instant_harm
    .type eff_instant_harm, @function
eff_instant_harm:
    cmp rdi, 0
    jge .Lelse_eff_instant_harm_28
    xor edi, edi
.Lelse_eff_instant_harm_28:
    cmp rdi, 4
    jle .Lelse_eff_instant_harm_29
    mov rdi, 4
.Lelse_eff_instant_harm_29:
    mov rax, 6
    mov rcx, rdi
    shl rax, cl
    mov rsi, rax
    mov rax, rsi
.Lret_eff_instant_harm_27:
    ret

    .globl eff_poison_damage
    .type eff_poison_damage, @function
eff_poison_damage:
    cmp rdi, 0
    jge .Lelse_eff_poison_damage_31
    xor edi, edi
.Lelse_eff_poison_damage_31:
    cmp rdi, 4
    jle .Lelse_eff_poison_damage_32
    mov rdi, 4
.Lelse_eff_poison_damage_32:
    mov rax, 1
    mov rcx, rdi
    shl rax, cl
.Lret_eff_poison_damage_30:
    ret

    .globl eff_wither_damage
    .type eff_wither_damage, @function
eff_wither_damage:
    cmp rdi, 0
    jge .Lelse_eff_wither_damage_34
    xor edi, edi
.Lelse_eff_wither_damage_34:
    cmp rdi, 4
    jle .Lelse_eff_wither_damage_35
    mov rdi, 4
.Lelse_eff_wither_damage_35:
    mov rax, 1
    push rax
    mov rax, rdi
    add rax, 1
    mov rcx, rax
    pop rax
    shl rax, cl
.Lret_eff_wither_damage_33:
    ret

    .globl eff_movement_speed_q1000
    .type eff_movement_speed_q1000, @function
eff_movement_speed_q1000:
    cmp rdi, 0
    jge .Lelse_eff_movement_speed_q1000_37
    xor edi, edi
.Lelse_eff_movement_speed_q1000_37:
    cmp rdi, 9
    jle .Lelse_eff_movement_speed_q1000_38
    mov rdi, 9
.Lelse_eff_movement_speed_q1000_38:
    mov rax, 1000
    mov r10, rdi
    add r10, 1
    imul r10, r10, 200
    add rax, r10
.Lret_eff_movement_speed_q1000_36:
    ret

    .globl eff_slowness_q1000
    .type eff_slowness_q1000, @function
eff_slowness_q1000:
    cmp rdi, 0
    jge .Lelse_eff_slowness_q1000_40
    xor edi, edi
.Lelse_eff_slowness_q1000_40:
    cmp rdi, 9
    jle .Lelse_eff_slowness_q1000_41
    mov rdi, 9
.Lelse_eff_slowness_q1000_41:
    mov rax, 1000
    mov r10, rdi
    add r10, 1
    imul r10, r10, 150
    sub rax, r10
.Lret_eff_slowness_q1000_39:
    ret

    .globl eff_haste_attack_q1000
    .type eff_haste_attack_q1000, @function
eff_haste_attack_q1000:
    cmp rdi, 0
    jge .Lelse_eff_haste_attack_q1000_43
    xor edi, edi
.Lelse_eff_haste_attack_q1000_43:
    cmp rdi, 9
    jle .Lelse_eff_haste_attack_q1000_44
    mov rdi, 9
.Lelse_eff_haste_attack_q1000_44:
    mov rsi, 1000
    mov r10, rdi
    add r10, 1
    imul r10, r10, 100
    add rsi, r10
    mov r8, 1000
    mov r10, rdi
    add r10, 1
    imul r10, r10, 200
    add r8, r10
    mov rax, rsi
    imul rax, rax, 1000
    mov r10, r8
    cqo
    idiv r10
.Lret_eff_haste_attack_q1000_42:
    ret

    .globl eff_mining_fatigue_q1000
    .type eff_mining_fatigue_q1000, @function
eff_mining_fatigue_q1000:
    cmp rdi, 0
    jge .Lelse_eff_mining_fatigue_q1000_46
    xor edi, edi
.Lelse_eff_mining_fatigue_q1000_46:
    cmp rdi, 4
    jle .Lelse_eff_mining_fatigue_q1000_47
    mov rdi, 4
.Lelse_eff_mining_fatigue_q1000_47:
    cmp rdi, 4
    jae .Lswout_eff_mining_fatigue_q1000_48
    lea rdx, [rip + .Ltbl_eff_mining_fatigue_q1000_4]
    movzx eax, word ptr [rdx + rdi*2]
    jmp .Lret_eff_mining_fatigue_q1000_45
.Lswout_eff_mining_fatigue_q1000_48:
    mov rax, 2
    jmp .Lret_eff_mining_fatigue_q1000_45
.Lret_eff_mining_fatigue_q1000_45:
    ret

    .globl eff_attack_damage_bonus
    .type eff_attack_damage_bonus, @function
eff_attack_damage_bonus:
    cmp rdi, 0
    jge .Lelse_eff_attack_damage_bonus_50
    xor edi, edi
.Lelse_eff_attack_damage_bonus_50:
    cmp rdi, 9
    jle .Lelse_eff_attack_damage_bonus_51
    mov rdi, 9
.Lelse_eff_attack_damage_bonus_51:
    mov rax, 3
    mov r10, rdi
    add r10, 1
    imul rax, r10
.Lret_eff_attack_damage_bonus_49:
    ret

    .globl eff_attack_speed_bonus_q1000
    .type eff_attack_speed_bonus_q1000, @function
eff_attack_speed_bonus_q1000:
    cmp rdi, 0
    jge .Lelse_eff_attack_speed_bonus_q1000_53
    xor edi, edi
.Lelse_eff_attack_speed_bonus_q1000_53:
    cmp rdi, 9
    jle .Lelse_eff_attack_speed_bonus_q1000_54
    mov rdi, 9
.Lelse_eff_attack_speed_bonus_q1000_54:
    mov rax, 100
    mov r10, rdi
    add r10, 1
    imul rax, r10
.Lret_eff_attack_speed_bonus_q1000_52:
    ret

    .globl eff_health_boost
    .type eff_health_boost, @function
eff_health_boost:
    cmp rdi, 0
    jge .Lelse_eff_health_boost_56
    xor edi, edi
.Lelse_eff_health_boost_56:
    cmp rdi, 9
    jle .Lelse_eff_health_boost_57
    mov rdi, 9
.Lelse_eff_health_boost_57:
    mov rax, 4
    mov r10, rdi
    add r10, 1
    imul rax, r10
.Lret_eff_health_boost_55:
    ret

    .globl eff_absorption
    .type eff_absorption, @function
eff_absorption:
    cmp rdi, 0
    jge .Lelse_eff_absorption_59
    xor edi, edi
.Lelse_eff_absorption_59:
    cmp rdi, 9
    jle .Lelse_eff_absorption_60
    mov rdi, 9
.Lelse_eff_absorption_60:
    mov rax, 4
    mov r10, rdi
    add r10, 1
    imul rax, r10
.Lret_eff_absorption_58:
    ret

    .globl eff_resistance_q1000
    .type eff_resistance_q1000, @function
eff_resistance_q1000:
    cmp rdi, 0
    jge .Lelse_eff_resistance_q1000_62
    xor edi, edi
.Lelse_eff_resistance_q1000_62:
    cmp rdi, 9
    jle .Lelse_eff_resistance_q1000_63
    mov rdi, 9
.Lelse_eff_resistance_q1000_63:
    mov rsi, rdi
    add rsi, 1
    imul rsi, rsi, 200
    cmp rsi, 800
    jle .Lelse_eff_resistance_q1000_64
    mov rsi, 800
.Lelse_eff_resistance_q1000_64:
    mov rax, rsi
.Lret_eff_resistance_q1000_61:
    ret

    .globl eff_jump_boost
    .type eff_jump_boost, @function
eff_jump_boost:
    cmp rdi, 0
    jge .Lelse_eff_jump_boost_66
    xor edi, edi
.Lelse_eff_jump_boost_66:
    cmp rdi, 9
    jle .Lelse_eff_jump_boost_67
    mov rdi, 9
.Lelse_eff_jump_boost_67:
    mov rax, 100
    mov r10, rdi
    add r10, 1
    imul r10, r10, 100
    add rax, r10
.Lret_eff_jump_boost_65:
    ret

    .globl eff_food_drain_q1000
    .type eff_food_drain_q1000, @function
eff_food_drain_q1000:
    cmp rdi, 0
    jge .Lelse_eff_food_drain_q1000_69
    xor edi, edi
.Lelse_eff_food_drain_q1000_69:
    cmp rdi, 9
    jle .Lelse_eff_food_drain_q1000_70
    mov rdi, 9
.Lelse_eff_food_drain_q1000_70:
    cmp rdi, 0
    je .Lswcase_eff_food_drain_q1000_71
    cmp rdi, 1
    je .Lswcase_eff_food_drain_q1000_72
    cmp rdi, 2
    je .Lswcase_eff_food_drain_q1000_73
    mov rax, 1000
    jmp .Lret_eff_food_drain_q1000_68
.Lswcase_eff_food_drain_q1000_71:
    xor eax, eax
    jmp .Lret_eff_food_drain_q1000_68
.Lswcase_eff_food_drain_q1000_72:
    mov rax, 500
    jmp .Lret_eff_food_drain_q1000_68
.Lswcase_eff_food_drain_q1000_73:
    mov rax, 800
    jmp .Lret_eff_food_drain_q1000_68
.Lret_eff_food_drain_q1000_68:
    ret

    .globl eff_saturation_q1000
    .type eff_saturation_q1000, @function
eff_saturation_q1000:
    cmp rdi, 0
    jge .Lelse_eff_saturation_q1000_75
    xor edi, edi
.Lelse_eff_saturation_q1000_75:
    cmp rsi, 0
    jge .Lelse_eff_saturation_q1000_76
    xor esi, esi
.Lelse_eff_saturation_q1000_76:
    cmp rdi, 4
    jle .Lelse_eff_saturation_q1000_77
    mov rdi, 4
.Lelse_eff_saturation_q1000_77:
    cmp rsi, 4
    jle .Lelse_eff_saturation_q1000_78
    mov rsi, 4
.Lelse_eff_saturation_q1000_78:
    mov rax, 1000
    mov r10, rdi
    add r10, 1
    imul r10, r10, 500
    add rax, r10
    mov r10, rsi
    add r10, 1
    imul r10, r10, 200
    add rax, r10
.Lret_eff_saturation_q1000_74:
    ret

    .globl eff_xp_mult_q1000
    .type eff_xp_mult_q1000, @function
eff_xp_mult_q1000:
    cmp rdi, 0
    jge .Lelse_eff_xp_mult_q1000_80
    xor edi, edi
.Lelse_eff_xp_mult_q1000_80:
    cmp rdi, 9
    jle .Lelse_eff_xp_mult_q1000_81
    mov rdi, 9
.Lelse_eff_xp_mult_q1000_81:
    mov rax, 1000
    mov r10, rdi
    add r10, 1
    imul r10, r10, 500
    add rax, r10
.Lret_eff_xp_mult_q1000_79:
    ret

    .globl eff_luck_bonus
    .type eff_luck_bonus, @function
eff_luck_bonus:
    cmp rdi, 0
    jge .Lelse_eff_luck_bonus_83
    xor edi, edi
.Lelse_eff_luck_bonus_83:
    cmp rdi, 9
    jle .Lelse_eff_luck_bonus_84
    mov rdi, 9
.Lelse_eff_luck_bonus_84:
    mov rax, rdi
    add rax, 1
.Lret_eff_luck_bonus_82:
    ret

    .globl eff_unluck_penalty
    .type eff_unluck_penalty, @function
eff_unluck_penalty:
    cmp rdi, 0
    jge .Lelse_eff_unluck_penalty_86
    xor edi, edi
.Lelse_eff_unluck_penalty_86:
    cmp rdi, 9
    jle .Lelse_eff_unluck_penalty_87
    mov rdi, 9
.Lelse_eff_unluck_penalty_87:
    mov rax, rdi
    add rax, 1
    imul rax, rax, 2
.Lret_eff_unluck_penalty_85:
    ret

    .globl eff_glow_interval
    .type eff_glow_interval, @function
eff_glow_interval:
    cmp rdi, 0
    jge .Lelse_eff_glow_interval_89
    xor edi, edi
.Lelse_eff_glow_interval_89:
    cmp rdi, 9
    jle .Lelse_eff_glow_interval_90
    mov rdi, 9
.Lelse_eff_glow_interval_90:
    mov rax, 5
.Lret_eff_glow_interval_88:
    ret

    .globl eff_darkness_interval
    .type eff_darkness_interval, @function
eff_darkness_interval:
    cmp rdi, 0
    jge .Lelse_eff_darkness_interval_92
    xor edi, edi
.Lelse_eff_darkness_interval_92:
    cmp rdi, 9
    jle .Lelse_eff_darkness_interval_93
    mov rdi, 9
.Lelse_eff_darkness_interval_93:
    mov rax, 20
    mov r10, rdi
    imul r10, r10, 5
    add rax, r10
.Lret_eff_darkness_interval_91:
    ret

    .globl eff_wind_charged
    .type eff_wind_charged, @function
eff_wind_charged:
    cmp rdi, 0
    jge .Lelse_eff_wind_charged_95
    xor edi, edi
.Lelse_eff_wind_charged_95:
    mov rax, rdi
    add rax, 1
.Lret_eff_wind_charged_94:
    ret

    .globl eff_weaving_range
    .type eff_weaving_range, @function
eff_weaving_range:
    cmp rdi, 0
    jge .Lelse_eff_weaving_range_97
    xor edi, edi
.Lelse_eff_weaving_range_97:
    mov rax, 2
    add rax, rdi
.Lret_eff_weaving_range_96:
    ret

    .globl eff_oozing_delay
    .type eff_oozing_delay, @function
eff_oozing_delay:
    cmp rdi, 0
    jge .Lelse_eff_oozing_delay_99
    xor edi, edi
.Lelse_eff_oozing_delay_99:
    cmp rdi, 9
    jle .Lelse_eff_oozing_delay_100
    mov rdi, 9
.Lelse_eff_oozing_delay_100:
    mov rax, 40
.Lret_eff_oozing_delay_98:
    ret

    .globl eff_infested_chance
    .type eff_infested_chance, @function
eff_infested_chance:
    cmp rdi, 0
    jge .Lelse_eff_infested_chance_102
    xor edi, edi
.Lelse_eff_infested_chance_102:
    cmp rdi, 9
    jle .Lelse_eff_infested_chance_103
    mov rdi, 9
.Lelse_eff_infested_chance_103:
    mov rax, 5
    mov r10, rdi
    imul r10, r10, 5
    add rax, r10
.Lret_eff_infested_chance_101:
    ret

    .globl eff_beacon_range
    .type eff_beacon_range, @function
eff_beacon_range:
    cmp rdi, 0
    jg .Lelse_eff_beacon_range_105
    xor eax, eax
    jmp .Lret_eff_beacon_range_104
.Lelse_eff_beacon_range_105:
    lea rax, [rdi - 1]
    cmp rax, 4
    jae .Lswout_eff_beacon_range_106
    lea rdx, [rip + .Ltbl_eff_beacon_range_5]
    movzx eax, byte ptr [rdx + rax]
    jmp .Lret_eff_beacon_range_104
.Lswout_eff_beacon_range_106:
    mov rax, 50
    jmp .Lret_eff_beacon_range_104
.Lret_eff_beacon_range_104:
    ret

    .globl eff_beacon_primary_allowed
    .type eff_beacon_primary_allowed, @function
eff_beacon_primary_allowed:
    lea rax, [rdi - 3]
    cmp rax, 14
    jae .Lout_eff_beacon_primary_allowed
    lea rdx, [rip + .Ltbl_eff_beacon_primary_allowed]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_eff_beacon_primary_allowed:
    xor eax, eax
    ret

    .globl eff_beacon_secondary_allowed
    .type eff_beacon_secondary_allowed, @function
eff_beacon_secondary_allowed:
    lea rax, [rdi - 3]
    cmp rax, 12
    jae .Lout_eff_beacon_secondary_allowed
    lea rdx, [rip + .Ltbl_eff_beacon_secondary_allowed]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_eff_beacon_secondary_allowed:
    xor eax, eax
    ret

    .globl eff_beacon_tier_for_pyramid
    .type eff_beacon_tier_for_pyramid, @function
eff_beacon_tier_for_pyramid:
    cmp rdi, 1
    jge .Lelse_eff_beacon_tier_for_pyramid_110
    xor eax, eax
    jmp .Lret_eff_beacon_tier_for_pyramid_109
.Lelse_eff_beacon_tier_for_pyramid_110:
    cmp rdi, 1
    je .Lswcase_eff_beacon_tier_for_pyramid_111
    cmp rdi, 2
    je .Lswcase_eff_beacon_tier_for_pyramid_112
    cmp rdi, 3
    je .Lswcase_eff_beacon_tier_for_pyramid_113
    mov rax, 4
    jmp .Lret_eff_beacon_tier_for_pyramid_109
.Lswcase_eff_beacon_tier_for_pyramid_111:
    mov rax, 1
    jmp .Lret_eff_beacon_tier_for_pyramid_109
.Lswcase_eff_beacon_tier_for_pyramid_112:
    mov rax, 2
    jmp .Lret_eff_beacon_tier_for_pyramid_109
.Lswcase_eff_beacon_tier_for_pyramid_113:
    mov rax, 3
    jmp .Lret_eff_beacon_tier_for_pyramid_109
.Lret_eff_beacon_tier_for_pyramid_109:
    ret

    .globl eff_beacon_amplifier
    .type eff_beacon_amplifier, @function
eff_beacon_amplifier:
    mov r8, rdx
    cmp rdi, r8
    jne .Lelse_eff_beacon_amplifier_115
    cmp rsi, r8
    jne .Lelse_eff_beacon_amplifier_115
    mov rax, 1
    jmp .Lret_eff_beacon_amplifier_114
.Lelse_eff_beacon_amplifier_115:
    cmp rdi, r8
    jne .Lelse_eff_beacon_amplifier_116
    xor eax, eax
    jmp .Lret_eff_beacon_amplifier_114
.Lelse_eff_beacon_amplifier_116:
    cmp rsi, r8
    jne .Lelse_eff_beacon_amplifier_117
    xor eax, eax
    jmp .Lret_eff_beacon_amplifier_114
.Lelse_eff_beacon_amplifier_117:
    mov rax, -1
.Lret_eff_beacon_amplifier_114:
    ret

    .globl eff_heal_amount
    .type eff_heal_amount, @function
eff_heal_amount:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    cmp r12, 0
    jg .Lelse_eff_heal_amount_119
    xor eax, eax
    jmp .Lret_eff_heal_amount_118
.Lelse_eff_heal_amount_119:
    mov rdi, r12
    mov rsi, r13
    call eff_tick_count
    mov r14, rax
    mov rax, r14
    imul rax, rbx
.Lret_eff_heal_amount_118:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl eff_damage_total
    .type eff_damage_total, @function
eff_damage_total:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    cmp r12, 0
    jg .Lelse_eff_damage_total_121
    xor eax, eax
    jmp .Lret_eff_damage_total_120
.Lelse_eff_damage_total_121:
    cmp rbx, 0
    jg .Lelse_eff_damage_total_122
    xor eax, eax
    jmp .Lret_eff_damage_total_120
.Lelse_eff_damage_total_122:
    mov rdi, r12
    mov rsi, r13
    call eff_tick_count
    mov r14, rax
    mov rax, r14
    imul rax, rbx
.Lret_eff_damage_total_120:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl eff_remaining_ticks
    .type eff_remaining_ticks, @function
eff_remaining_ticks:
    cmp rdi, 0
    jg .Lelse_eff_remaining_ticks_124
    xor eax, eax
    jmp .Lret_eff_remaining_ticks_123
.Lelse_eff_remaining_ticks_124:
    cmp rsi, 0
    jge .Lelse_eff_remaining_ticks_125
    xor esi, esi
.Lelse_eff_remaining_ticks_125:
    cmp rsi, rdi
    jl .Lelse_eff_remaining_ticks_126
    xor eax, eax
    jmp .Lret_eff_remaining_ticks_123
.Lelse_eff_remaining_ticks_126:
    mov rax, rdi
    sub rax, rsi
.Lret_eff_remaining_ticks_123:
    ret

    .globl eff_duration_after_milk
    .type eff_duration_after_milk, @function
eff_duration_after_milk:
    cmp rdi, 0
    je .Lelse_eff_duration_after_milk_128
    xor eax, eax
    jmp .Lret_eff_duration_after_milk_127
.Lelse_eff_duration_after_milk_128:
    mov rax, 1
.Lret_eff_duration_after_milk_127:
    ret

    .globl eff_apply_chance
    .type eff_apply_chance, @function
eff_apply_chance:
    mov r8, rdi
    cmp r8, 0
    jge .Lelse_eff_apply_chance_130
    xor r8d, r8d
.Lelse_eff_apply_chance_130:
    cmp r8, 1000
    jle .Lelse_eff_apply_chance_131
    mov r8, 1000
.Lelse_eff_apply_chance_131:
    mov rax, r8
    sub rax, rsi
    mov r8, rax
    cmp r8, 0
    jge .Lelse_eff_apply_chance_132
    xor eax, eax
    jmp .Lret_eff_apply_chance_129
.Lelse_eff_apply_chance_132:
    mov rax, r8
.Lret_eff_apply_chance_129:
    ret

    .globl eff_potion_color
    .type eff_potion_color, @function
eff_potion_color:
    lea rax, [rdi - 1]
    cmp rax, 16
    jae .Lout_eff_potion_color
    lea rdx, [rip + .Ltbl_eff_potion_color]
    mov eax, dword ptr [rdx + rax*4]
    ret
.Lout_eff_potion_color:
    mov rax, 3694022
    ret

.section .rodata

.Ltbl_eff_is_beneficial:
    .byte 1, 0, 1, 0, 1, 1, 0, 1, 0, 1, 1, 1, 0, 1, 0, 1, 0, 0, 0, 0, 1, 1, 1, 1, 0, 1, 1, 0, 0, 1, 1, 1
.Ltbl_eff_is_harmful:
    .byte 1, 0, 1, 0, 0, 1, 0, 1, 0, 0, 0, 1, 0, 1, 0, 1, 1, 1, 1, 0, 0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 0, 0
    .byte 0, 0, 1
.Ltbl_eff_is_instant:
    .byte 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1
.Ltbl_eff_amplifier_cap:
    .byte 0, -1, 4, 4, -1, -1, 4, -1, 0
.Ltbl_eff_mining_fatigue_q1000_4:
    .word 300, 90, 27, 8
.Ltbl_eff_beacon_range_5:
    .byte 10, 20, 30, 50
.Ltbl_eff_beacon_primary_allowed:
    .byte 1, 0, 1, 0, 0, 1, 0, 1, 1, 1, 0, 1, 0, 1
.Ltbl_eff_beacon_secondary_allowed:
    .byte 1, 0, 0, 0, 0, 1, 0, 1, 0, 1, 0, 1
    .p2align 2
.Ltbl_eff_potion_color:
    .long 8375321, 5149489, 3402751, 6085485, 9643043, 16262179, 4393481, 8169727, 5926017, 4521796, 10092339, 6959096, 4860700, 3116271, 3694022, 16777215

.section .note.GNU-stack,"",@progbits
