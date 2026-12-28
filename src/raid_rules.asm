.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl raid_difficulty_valid
    .type raid_difficulty_valid, @function
raid_difficulty_valid:
    cmp rdi, 0
    jge .Lelse_raid_difficulty_valid_2
    xor eax, eax
    jmp .Lret_raid_difficulty_valid_1
.Lelse_raid_difficulty_valid_2:
    cmp rdi, 3
    jle .Lelse_raid_difficulty_valid_3
    xor eax, eax
    jmp .Lret_raid_difficulty_valid_1
.Lelse_raid_difficulty_valid_3:
    mov rax, 1
.Lret_raid_difficulty_valid_1:
    ret

    .globl raid_total_waves
    .type raid_total_waves, @function
raid_total_waves:
    cmp rdi, 0
    jg .Lelse_raid_total_waves_5
    xor eax, eax
    jmp .Lret_raid_total_waves_4
.Lelse_raid_total_waves_5:
    cmp rdi, 1
    jne .Lelse_raid_total_waves_6
    mov r8, 3
.Lelse_raid_total_waves_6:
    cmp rdi, 2
    jne .Lelse_raid_total_waves_7
    mov r8, 5
.Lelse_raid_total_waves_7:
    cmp rdi, 3
    jl .Lelse_raid_total_waves_8
    mov r8, 7
.Lelse_raid_total_waves_8:
    cmp rsi, 0
    je .Lelse_raid_total_waves_9
    add r8, 1
.Lelse_raid_total_waves_9:
    mov rax, r8
.Lret_raid_total_waves_4:
    ret

    .globl raid_bonus_wave
    .type raid_bonus_wave, @function
raid_bonus_wave:
    cmp rdi, 0
    je .Lelse_raid_bonus_wave_11
    mov rax, 1
    jmp .Lret_raid_bonus_wave_10
.Lelse_raid_bonus_wave_11:
    xor eax, eax
.Lret_raid_bonus_wave_10:
    ret

    .globl raid_wave_index_valid
    .type raid_wave_index_valid, @function
raid_wave_index_valid:
    cmp rdi, 0
    jge .Lelse_raid_wave_index_valid_13
    xor eax, eax
    jmp .Lret_raid_wave_index_valid_12
.Lelse_raid_wave_index_valid_13:
    cmp rdi, rsi
    jl .Lelse_raid_wave_index_valid_14
    xor eax, eax
    jmp .Lret_raid_wave_index_valid_12
.Lelse_raid_wave_index_valid_14:
    mov rax, 1
.Lret_raid_wave_index_valid_12:
    ret

    .globl raid_wave_is_final
    .type raid_wave_is_final, @function
raid_wave_is_final:
    cmp rsi, 0
    jg .Lelse_raid_wave_is_final_16
    xor eax, eax
    jmp .Lret_raid_wave_is_final_15
.Lelse_raid_wave_is_final_16:
    mov rax, rdi
    push rax
    mov rax, rsi
    sub rax, 1
    mov rcx, rax
    pop rax
    cmp rax, rcx
    jne .Lelse_raid_wave_is_final_17
    mov rax, 1
    jmp .Lret_raid_wave_is_final_15
.Lelse_raid_wave_is_final_17:
    xor eax, eax
.Lret_raid_wave_is_final_15:
    ret

    .globl raid_hero_amp
    .type raid_hero_amp, @function
raid_hero_amp:
    cmp rdi, 0
    jge .Lelse_raid_hero_amp_19
    xor eax, eax
    jmp .Lret_raid_hero_amp_18
.Lelse_raid_hero_amp_19:
    cmp rdi, 4
    jle .Lelse_raid_hero_amp_20
    mov rax, 4
    jmp .Lret_raid_hero_amp_18
.Lelse_raid_hero_amp_20:
    mov rax, rdi
.Lret_raid_hero_amp_18:
    ret

    .globl raid_bad_omen_from_captain
    .type raid_bad_omen_from_captain, @function
raid_bad_omen_from_captain:
    cmp rdi, 0
    jg .Lelse_raid_bad_omen_from_captain_22
    xor eax, eax
    jmp .Lret_raid_bad_omen_from_captain_21
.Lelse_raid_bad_omen_from_captain_22:
    cmp rsi, 0
    jge .Lelse_raid_bad_omen_from_captain_23
    mov r8, rdi
    jmp .Lendif_raid_bad_omen_from_captain_24
.Lelse_raid_bad_omen_from_captain_23:
    mov r8, rsi
    add r8, 1
.Lendif_raid_bad_omen_from_captain_24:
    cmp r8, 4
    jle .Lelse_raid_bad_omen_from_captain_25
    mov rax, 4
    jmp .Lret_raid_bad_omen_from_captain_21
.Lelse_raid_bad_omen_from_captain_25:
    cmp r8, 1
    jge .Lelse_raid_bad_omen_from_captain_26
    mov rax, 1
    jmp .Lret_raid_bad_omen_from_captain_21
.Lelse_raid_bad_omen_from_captain_26:
    mov rax, r8
.Lret_raid_bad_omen_from_captain_21:
    ret

    .globl raid_bad_omen_level
    .type raid_bad_omen_level, @function
raid_bad_omen_level:
    cmp rdi, 0
    jge .Lelse_raid_bad_omen_level_28
    xor edi, edi
.Lelse_raid_bad_omen_level_28:
    cmp rdi, 4
    jle .Lelse_raid_bad_omen_level_29
    mov rdi, 4
.Lelse_raid_bad_omen_level_29:
    mov rsi, rdi
    add rsi, 1
    mov rax, rsi
.Lret_raid_bad_omen_level_27:
    ret

    .globl raid_village_search_radius
    .type raid_village_search_radius, @function
raid_village_search_radius:
    mov rax, 64
.Lret_raid_village_search_radius_30:
    ret

    .globl raid_center
    .type raid_center, @function
raid_center:
    cmp rdi, rsi
    jle .Lelse_raid_center_32
    mov r8, rdi
    mov rdi, rsi
    mov rsi, r8
.Lelse_raid_center_32:
    mov rax, rdi
    add rax, rsi
    mov r10, 2
    cqo
    idiv r10
.Lret_raid_center_31:
    ret

    .globl raid_spawn_radius
    .type raid_spawn_radius, @function
raid_spawn_radius:
    mov rax, 64
.Lret_raid_spawn_radius_33:
    ret

    .globl raid_spawn_attempts
    .type raid_spawn_attempts, @function
raid_spawn_attempts:
    cmp rdi, 0
    jge .Lelse_raid_spawn_attempts_35
    mov rax, 20
    jmp .Lret_raid_spawn_attempts_34
.Lelse_raid_spawn_attempts_35:
    mov rax, 20
    mov r10, rdi
    imul r10, r10, 4
    add rax, r10
.Lret_raid_spawn_attempts_34:
    ret

    .globl raid_wave_group_count
    .type raid_wave_group_count, @function
raid_wave_group_count:
    cmp rdi, 0
    jge .Lelse_raid_wave_group_count_37
    xor eax, eax
    jmp .Lret_raid_wave_group_count_36
.Lelse_raid_wave_group_count_37:
    cmp rsi, 0
    jg .Lelse_raid_wave_group_count_38
    xor eax, eax
    jmp .Lret_raid_wave_group_count_36
.Lelse_raid_wave_group_count_38:
    mov r8, 1
    mov rcx, rax
    mov r10, rsi
    mov rax, r10
    mov r11, 2
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add r8, r10
    cmp rdi, 3
    jl .Lelse_raid_wave_group_count_39
    add r8, 1
.Lelse_raid_wave_group_count_39:
    mov rax, r8
.Lret_raid_wave_group_count_36:
    ret

    .globl raid_group_size
    .type raid_group_size, @function
raid_group_size:
    cmp rdi, 0
    jge .Lelse_raid_group_size_41
    xor eax, eax
    jmp .Lret_raid_group_size_40
.Lelse_raid_group_size_41:
    cmp rsi, 0
    jg .Lelse_raid_group_size_42
    xor eax, eax
    jmp .Lret_raid_group_size_40
.Lelse_raid_group_size_42:
    mov rax, 2
    mov rcx, rax
    mov r10, rdi
    mov rax, r10
    mov r11, 2
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add rax, r10
    add rax, rsi
.Lret_raid_group_size_40:
    ret

    .globl raid_wave_spawn_budget
    .type raid_wave_spawn_budget, @function
raid_wave_spawn_budget:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    mov rsi, r12
    call raid_wave_group_count
    mov r13, rax
    mov rdi, rbx
    mov rsi, r12
    call raid_group_size
    mov r14, rax
    mov rax, r13
    imul rax, r14
.Lret_raid_wave_spawn_budget_43:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl raid_wave_has_ravager
    .type raid_wave_has_ravager, @function
raid_wave_has_ravager:
    cmp rdi, 3
    jge .Lelse_raid_wave_has_ravager_45
    xor eax, eax
    jmp .Lret_raid_wave_has_ravager_44
.Lelse_raid_wave_has_ravager_45:
    cmp rsi, 2
    jge .Lelse_raid_wave_has_ravager_46
    xor eax, eax
    jmp .Lret_raid_wave_has_ravager_44
.Lelse_raid_wave_has_ravager_46:
    mov rax, 1
.Lret_raid_wave_has_ravager_44:
    ret

    .globl raid_wave_has_evoker
    .type raid_wave_has_evoker, @function
raid_wave_has_evoker:
    cmp rdi, 2
    jge .Lelse_raid_wave_has_evoker_48
    xor eax, eax
    jmp .Lret_raid_wave_has_evoker_47
.Lelse_raid_wave_has_evoker_48:
    cmp rsi, 1
    jge .Lelse_raid_wave_has_evoker_49
    xor eax, eax
    jmp .Lret_raid_wave_has_evoker_47
.Lelse_raid_wave_has_evoker_49:
    mov rax, 1
.Lret_raid_wave_has_evoker_47:
    ret

    .globl raid_wave_has_witch
    .type raid_wave_has_witch, @function
raid_wave_has_witch:
    cmp rdi, 4
    jge .Lelse_raid_wave_has_witch_51
    xor eax, eax
    jmp .Lret_raid_wave_has_witch_50
.Lelse_raid_wave_has_witch_51:
    cmp rsi, 1
    jge .Lelse_raid_wave_has_witch_52
    xor eax, eax
    jmp .Lret_raid_wave_has_witch_50
.Lelse_raid_wave_has_witch_52:
    mov rax, 1
.Lret_raid_wave_has_witch_50:
    ret

    .globl raid_ravager_count
    .type raid_ravager_count, @function
raid_ravager_count:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    mov rsi, r12
    call raid_wave_has_ravager
    cmp rax, 0
    jne .Lelse_raid_ravager_count_54
    xor eax, eax
    jmp .Lret_raid_ravager_count_53
.Lelse_raid_ravager_count_54:
    mov r13, 1
    cmp rbx, 6
    jl .Lelse_raid_ravager_count_55
    add r13, 1
.Lelse_raid_ravager_count_55:
    cmp r12, 3
    jl .Lelse_raid_ravager_count_56
    add r13, 1
.Lelse_raid_ravager_count_56:
    mov rax, r13
.Lret_raid_ravager_count_53:
    pop r13
    pop r12
    pop rbx
    ret

    .globl raid_evoker_count
    .type raid_evoker_count, @function
raid_evoker_count:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    mov rsi, r12
    call raid_wave_has_evoker
    cmp rax, 0
    jne .Lelse_raid_evoker_count_58
    xor eax, eax
    jmp .Lret_raid_evoker_count_57
.Lelse_raid_evoker_count_58:
    cmp rbx, 5
    jl .Lelse_raid_evoker_count_59
    mov rax, 2
    jmp .Lret_raid_evoker_count_57
.Lelse_raid_evoker_count_59:
    mov rax, 1
.Lret_raid_evoker_count_57:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl raid_witch_count
    .type raid_witch_count, @function
raid_witch_count:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    mov rsi, r12
    call raid_wave_has_witch
    cmp rax, 0
    jne .Lelse_raid_witch_count_61
    xor eax, eax
    jmp .Lret_raid_witch_count_60
.Lelse_raid_witch_count_61:
    cmp rbx, 6
    jl .Lelse_raid_witch_count_62
    mov rax, 2
    jmp .Lret_raid_witch_count_60
.Lelse_raid_witch_count_62:
    mov rax, 1
.Lret_raid_witch_count_60:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl raid_vex_count
    .type raid_vex_count, @function
raid_vex_count:
    cmp rdi, 5
    jge .Lelse_raid_vex_count_64
    xor eax, eax
    jmp .Lret_raid_vex_count_63
.Lelse_raid_vex_count_64:
    cmp rsi, 2
    jge .Lelse_raid_vex_count_65
    xor eax, eax
    jmp .Lret_raid_vex_count_63
.Lelse_raid_vex_count_65:
    mov r8, 1
    cmp rdi, 7
    jl .Lelse_raid_vex_count_66
    add r8, 1
.Lelse_raid_vex_count_66:
    mov rax, r8
.Lret_raid_vex_count_63:
    ret

    .globl raid_vindicator_count
    .type raid_vindicator_count, @function
raid_vindicator_count:
    cmp rdi, 0
    jge .Lelse_raid_vindicator_count_68
    xor eax, eax
    jmp .Lret_raid_vindicator_count_67
.Lelse_raid_vindicator_count_68:
    cmp rsi, 0
    jg .Lelse_raid_vindicator_count_69
    xor eax, eax
    jmp .Lret_raid_vindicator_count_67
.Lelse_raid_vindicator_count_69:
    mov rax, 1
    mov rcx, rax
    mov r10, rdi
    mov rax, r10
    mov r11, 2
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add rax, r10
    mov rcx, rax
    mov r10, rsi
    mov rax, r10
    mov r11, 2
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add rax, r10
.Lret_raid_vindicator_count_67:
    ret

    .globl raid_pillager_count
    .type raid_pillager_count, @function
raid_pillager_count:
    cmp rdi, 0
    jge .Lelse_raid_pillager_count_71
    xor eax, eax
    jmp .Lret_raid_pillager_count_70
.Lelse_raid_pillager_count_71:
    cmp rsi, 0
    jg .Lelse_raid_pillager_count_72
    xor eax, eax
    jmp .Lret_raid_pillager_count_70
.Lelse_raid_pillager_count_72:
    mov rax, 2
    add rax, rdi
    add rax, rsi
.Lret_raid_pillager_count_70:
    ret

    .globl raid_total_raiders
    .type raid_total_raiders, @function
raid_total_raiders:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    mov rsi, r12
    call raid_vindicator_count
    mov r13, rax
    mov rax, r13
    push rax
    mov rdi, rbx
    mov rsi, r12
    sub rsp, 8
    call raid_pillager_count
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r13, rax
    mov rax, r13
    push rax
    mov rdi, rbx
    mov rsi, r12
    sub rsp, 8
    call raid_evoker_count
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r13, rax
    mov rax, r13
    push rax
    mov rdi, rbx
    mov rsi, r12
    sub rsp, 8
    call raid_ravager_count
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r13, rax
    mov rax, r13
    push rax
    mov rdi, rbx
    mov rsi, r12
    sub rsp, 8
    call raid_witch_count
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r13, rax
    mov rax, r13
    push rax
    mov rdi, rbx
    mov rsi, r12
    sub rsp, 8
    call raid_vex_count
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r13, rax
    mov rax, r13
.Lret_raid_total_raiders_73:
    pop r13
    pop r12
    pop rbx
    ret

    .globl raid_raider_health
    .type raid_raider_health, @function
raid_raider_health:
    cmp rdi, 0
    jg .Lelse_raid_raider_health_75
    xor eax, eax
    jmp .Lret_raid_raider_health_74
.Lelse_raid_raider_health_75:
    cmp rsi, 0
    jg .Lelse_raid_raider_health_76
    xor eax, eax
    jmp .Lret_raid_raider_health_74
.Lelse_raid_raider_health_76:
    cmp rsi, 3
    jle .Lelse_raid_raider_health_77
    mov rsi, 3
.Lelse_raid_raider_health_77:
    mov rax, rdi
    mov r10, 3
    add r10, rsi
    imul rax, r10
    mov r10, 4
    cqo
    idiv r10
.Lret_raid_raider_health_74:
    ret

    .globl raid_raider_damage
    .type raid_raider_damage, @function
raid_raider_damage:
    cmp rdi, 0
    jg .Lelse_raid_raider_damage_79
    xor eax, eax
    jmp .Lret_raid_raider_damage_78
.Lelse_raid_raider_damage_79:
    cmp rsi, 0
    jg .Lelse_raid_raider_damage_80
    xor eax, eax
    jmp .Lret_raid_raider_damage_78
.Lelse_raid_raider_damage_80:
    cmp rsi, 3
    jle .Lelse_raid_raider_damage_81
    mov rsi, 3
.Lelse_raid_raider_damage_81:
    mov rax, rdi
    mov r10, 2
    add r10, rsi
    imul rax, r10
    mov r10, 3
    cqo
    idiv r10
.Lret_raid_raider_damage_78:
    ret

    .globl raid_raider_xp
    .type raid_raider_xp, @function
raid_raider_xp:
    cmp rdi, 0
    jge .Lelse_raid_raider_xp_83
    xor eax, eax
    jmp .Lret_raid_raider_xp_82
.Lelse_raid_raider_xp_83:
    mov r8, 5
    mov r10, rdi
    imul r10, r10, 2
    add r8, r10
    cmp rsi, 0
    je .Lelse_raid_raider_xp_84
    add r8, 10
.Lelse_raid_raider_xp_84:
    mov rax, r8
.Lret_raid_raider_xp_82:
    ret

    .globl raid_total_xp
    .type raid_total_xp, @function
raid_total_xp:
    cmp rdi, 0
    jg .Lelse_raid_total_xp_86
    xor eax, eax
    jmp .Lret_raid_total_xp_85
.Lelse_raid_total_xp_86:
    cmp rsi, 0
    jg .Lelse_raid_total_xp_87
    xor eax, eax
    jmp .Lret_raid_total_xp_85
.Lelse_raid_total_xp_87:
    cmp rsi, 3
    jle .Lelse_raid_total_xp_88
    mov rsi, 3
.Lelse_raid_total_xp_88:
    mov rax, rdi
    mov r10, 20
    mov r11, rsi
    imul r11, r11, 10
    add r10, r11
    imul rax, r10
.Lret_raid_total_xp_85:
    ret

    .globl raid_emerald_reward
    .type raid_emerald_reward, @function
raid_emerald_reward:
    cmp rdi, 1
    jge .Lelse_raid_emerald_reward_90
    mov rdi, 1
.Lelse_raid_emerald_reward_90:
    cmp rdi, 5
    jle .Lelse_raid_emerald_reward_91
    mov rdi, 5
.Lelse_raid_emerald_reward_91:
    cmp rsi, 1
    jge .Lelse_raid_emerald_reward_92
    xor eax, eax
    jmp .Lret_raid_emerald_reward_89
.Lelse_raid_emerald_reward_92:
    cmp rsi, 3
    jle .Lelse_raid_emerald_reward_93
    mov rsi, 3
.Lelse_raid_emerald_reward_93:
    mov rax, rdi
    imul rax, rax, 5
    mov r10, rsi
    imul r10, r10, 3
    add rax, r10
.Lret_raid_emerald_reward_89:
    ret

    .globl raid_hero_duration
    .type raid_hero_duration, @function
raid_hero_duration:
    cmp rdi, 1
    jge .Lelse_raid_hero_duration_95
    xor eax, eax
    jmp .Lret_raid_hero_duration_94
.Lelse_raid_hero_duration_95:
    cmp rdi, 5
    jle .Lelse_raid_hero_duration_96
    mov rdi, 5
.Lelse_raid_hero_duration_96:
    mov rax, rdi
    imul rax, rax, 6000
.Lret_raid_hero_duration_94:
    ret

    .globl raid_hero_discount_pct
    .type raid_hero_discount_pct, @function
raid_hero_discount_pct:
    cmp rdi, 0
    jg .Lelse_raid_hero_discount_pct_98
    xor eax, eax
    jmp .Lret_raid_hero_discount_pct_97
.Lelse_raid_hero_discount_pct_98:
    cmp rdi, 5
    jle .Lelse_raid_hero_discount_pct_99
    mov rdi, 5
.Lelse_raid_hero_discount_pct_99:
    mov rsi, rdi
    imul rsi, rsi, 6
    cmp rsi, 30
    jle .Lelse_raid_hero_discount_pct_100
    mov rsi, 30
.Lelse_raid_hero_discount_pct_100:
    mov rax, rsi
.Lret_raid_hero_discount_pct_97:
    ret

    .globl raid_bad_omen_duration
    .type raid_bad_omen_duration, @function
raid_bad_omen_duration:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov rdi, rbx
    call raid_bad_omen_level
    mov r12, rax
    mov rax, r12
    imul rax, rax, 6000
.Lret_raid_bad_omen_duration_101:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl raid_warning_ticks
    .type raid_warning_ticks, @function
raid_warning_ticks:
    mov rax, 300
.Lret_raid_warning_ticks_102:
    ret

    .globl raid_wave_delay
    .type raid_wave_delay, @function
raid_wave_delay:
    mov rax, 600
.Lret_raid_wave_delay_103:
    ret

    .globl raid_group_spawn_delay
    .type raid_group_spawn_delay, @function
raid_group_spawn_delay:
    mov rax, 20
.Lret_raid_group_spawn_delay_104:
    ret

    .globl raid_toast_ticks
    .type raid_toast_ticks, @function
raid_toast_ticks:
    mov rax, 5000
.Lret_raid_toast_ticks_105:
    ret

    .globl raid_persist_ticks
    .type raid_persist_ticks, @function
raid_persist_ticks:
    mov rax, 48000
.Lret_raid_persist_ticks_106:
    ret

    .globl raid_center_search_step
    .type raid_center_search_step, @function
raid_center_search_step:
    mov rax, 16
.Lret_raid_center_search_step_107:
    ret

    .globl raid_can_spawn_y
    .type raid_can_spawn_y, @function
raid_can_spawn_y:
    mov r8, rdx
    cmp rdi, rsi
    jge .Lelse_raid_can_spawn_y_109
    xor eax, eax
    jmp .Lret_raid_can_spawn_y_108
.Lelse_raid_can_spawn_y_109:
    cmp rdi, r8
    jle .Lelse_raid_can_spawn_y_110
    xor eax, eax
    jmp .Lret_raid_can_spawn_y_108
.Lelse_raid_can_spawn_y_110:
    mov rax, 1
.Lret_raid_can_spawn_y_108:
    ret

    .globl raid_is_raider
    .type raid_is_raider, @function
raid_is_raider:
    cmp rdi, 0
    jge .Lelse_raid_is_raider_112
    xor eax, eax
    jmp .Lret_raid_is_raider_111
.Lelse_raid_is_raider_112:
    cmp rdi, 5
    jle .Lelse_raid_is_raider_113
    xor eax, eax
    jmp .Lret_raid_is_raider_111
.Lelse_raid_is_raider_113:
    mov rax, 1
.Lret_raid_is_raider_111:
    ret

    .globl raid_is_special
    .type raid_is_special, @function
raid_is_special:
    lea rax, [rdi - 1]
    cmp rax, 5
    jae .Lout_raid_is_special
    lea rdx, [rip + .Ltbl_raid_is_special]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_raid_is_special:
    xor eax, eax
    ret

    .globl raid_spawn_group_direction
    .type raid_spawn_group_direction, @function
raid_spawn_group_direction:
    cmp rdi, 0
    jge .Lelse_raid_spawn_group_direction_116
    xor edi, edi
.Lelse_raid_spawn_group_direction_116:
    mov r11, rax
    mov rsi, rdi
    mov rax, rsi
    mov r10, 4
    cqo
    idiv r10
    mov rsi, rdx
    mov rax, r11
    mov rax, rsi
.Lret_raid_spawn_group_direction_115:
    ret

    .globl raid_spawn_dx
    .type raid_spawn_dx, @function
raid_spawn_dx:
    cmp rdi, 1
    jne .Lelse_raid_spawn_dx_118
    mov rax, rsi
    jmp .Lret_raid_spawn_dx_117
.Lelse_raid_spawn_dx_118:
    cmp rdi, 3
    jne .Lelse_raid_spawn_dx_119
    xor eax, eax
    sub rax, rsi
    jmp .Lret_raid_spawn_dx_117
.Lelse_raid_spawn_dx_119:
    xor eax, eax
.Lret_raid_spawn_dx_117:
    ret

    .globl raid_spawn_dz
    .type raid_spawn_dz, @function
raid_spawn_dz:
    cmp rdi, 2
    jne .Lelse_raid_spawn_dz_121
    mov rax, rsi
    jmp .Lret_raid_spawn_dz_120
.Lelse_raid_spawn_dz_121:
    cmp rdi, 0
    jne .Lelse_raid_spawn_dz_122
    xor eax, eax
    sub rax, rsi
    jmp .Lret_raid_spawn_dz_120
.Lelse_raid_spawn_dz_122:
    xor eax, eax
.Lret_raid_spawn_dz_120:
    ret

    .globl raid_group_center_ok
    .type raid_group_center_ok, @function
raid_group_center_ok:
    push rbx
    mov r8, rdx
    cmp r8, 0
    jge .Lelse_raid_group_center_ok_124
    xor eax, eax
    jmp .Lret_raid_group_center_ok_123
.Lelse_raid_group_center_ok_124:
    mov r9, rdi
    imul r9, rdi
    mov r10, rsi
    imul r10, rsi
    add r9, r10
    mov rbx, r8
    imul rbx, r8
    cmp r9, rbx
    jg .Lelse_raid_group_center_ok_125
    mov rax, 1
    jmp .Lret_raid_group_center_ok_123
.Lelse_raid_group_center_ok_125:
    xor eax, eax
.Lret_raid_group_center_ok_123:
    pop rbx
    ret

    .globl raid_completed
    .type raid_completed, @function
raid_completed:
    mov r8, rdx
    cmp r8, 0
    jg .Lelse_raid_completed_127
    xor eax, eax
    jmp .Lret_raid_completed_126
.Lelse_raid_completed_127:
    cmp rdi, 0
    jle .Lelse_raid_completed_128
    xor eax, eax
    jmp .Lret_raid_completed_126
.Lelse_raid_completed_128:
    mov rax, rsi
    push rax
    mov rax, r8
    sub rax, 1
    mov rcx, rax
    pop rax
    cmp rax, rcx
    jge .Lelse_raid_completed_129
    xor eax, eax
    jmp .Lret_raid_completed_126
.Lelse_raid_completed_129:
    mov rax, 1
.Lret_raid_completed_126:
    ret

    .globl raid_failed
    .type raid_failed, @function
raid_failed:
    cmp rsi, 0
    jg .Lelse_raid_failed_131
    mov rax, 1
    jmp .Lret_raid_failed_130
.Lelse_raid_failed_131:
    cmp rdi, rsi
    jl .Lelse_raid_failed_132
    mov rax, 1
    jmp .Lret_raid_failed_130
.Lelse_raid_failed_132:
    xor eax, eax
.Lret_raid_failed_130:
    ret

    .globl raid_should_advance
    .type raid_should_advance, @function
raid_should_advance:
    mov r8, rdx
    mov r9, rcx
    cmp rdi, 0
    jle .Lelse_raid_should_advance_134
    xor eax, eax
    jmp .Lret_raid_should_advance_133
.Lelse_raid_should_advance_134:
    cmp rsi, 0
    jle .Lelse_raid_should_advance_135
    xor eax, eax
    jmp .Lret_raid_should_advance_133
.Lelse_raid_should_advance_135:
    mov rax, r8
    push rax
    mov rax, r9
    sub rax, 1
    mov rcx, rax
    pop rax
    cmp rax, rcx
    jl .Lelse_raid_should_advance_136
    xor eax, eax
    jmp .Lret_raid_should_advance_133
.Lelse_raid_should_advance_136:
    mov rax, 1
.Lret_raid_should_advance_133:
    ret

    .globl raid_next_wave_index
    .type raid_next_wave_index, @function
raid_next_wave_index:
    cmp rdi, 0
    jge .Lelse_raid_next_wave_index_138
    xor edi, edi
.Lelse_raid_next_wave_index_138:
    mov r8, rdi
    add r8, 1
    cmp r8, rsi
    jle .Lelse_raid_next_wave_index_139
    mov rax, rsi
    jmp .Lret_raid_next_wave_index_137
.Lelse_raid_next_wave_index_139:
    mov rax, r8
.Lret_raid_next_wave_index_137:
    ret

    .globl raid_remaining_waves
    .type raid_remaining_waves, @function
raid_remaining_waves:
    cmp rsi, 0
    jg .Lelse_raid_remaining_waves_141
    xor eax, eax
    jmp .Lret_raid_remaining_waves_140
.Lelse_raid_remaining_waves_141:
    mov r8, rsi
    sub r8, rdi
    sub r8, 1
    cmp r8, 0
    jge .Lelse_raid_remaining_waves_142
    xor eax, eax
    jmp .Lret_raid_remaining_waves_140
.Lelse_raid_remaining_waves_142:
    mov rax, r8
.Lret_raid_remaining_waves_140:
    ret

    .globl raid_progress_pct
    .type raid_progress_pct, @function
raid_progress_pct:
    cmp rsi, 0
    jg .Lelse_raid_progress_pct_144
    xor eax, eax
    jmp .Lret_raid_progress_pct_143
.Lelse_raid_progress_pct_144:
    cmp rdi, -1
    jge .Lelse_raid_progress_pct_145
    mov rdi, -1
.Lelse_raid_progress_pct_145:
    cmp rdi, rsi
    jl .Lelse_raid_progress_pct_146
    mov rdi, rsi
    sub rdi, 1
.Lelse_raid_progress_pct_146:
    mov r11, rax
    mov r8, rdi
    add r8, 1
    imul r8, r8, 100
    mov rax, r8
    mov r10, rsi
    cqo
    idiv r10
    mov r8, rax
    mov rax, r11
    cmp r8, 0
    jge .Lelse_raid_progress_pct_147
    xor eax, eax
    jmp .Lret_raid_progress_pct_143
.Lelse_raid_progress_pct_147:
    cmp r8, 100
    jle .Lelse_raid_progress_pct_148
    mov rax, 100
    jmp .Lret_raid_progress_pct_143
.Lelse_raid_progress_pct_148:
    mov rax, r8
.Lret_raid_progress_pct_143:
    ret

    .globl raid_omen_particles
    .type raid_omen_particles, @function
raid_omen_particles:
    cmp rdi, 0
    jg .Lelse_raid_omen_particles_150
    xor eax, eax
    jmp .Lret_raid_omen_particles_149
.Lelse_raid_omen_particles_150:
    cmp rdi, 5
    jle .Lelse_raid_omen_particles_151
    mov rdi, 5
.Lelse_raid_omen_particles_151:
    mov rax, rdi
    imul rax, rax, 8
.Lret_raid_omen_particles_149:
    ret

    .globl raid_omen_trigger_pct
    .type raid_omen_trigger_pct, @function
raid_omen_trigger_pct:
    cmp rdi, 0
    jg .Lelse_raid_omen_trigger_pct_153
    xor eax, eax
    jmp .Lret_raid_omen_trigger_pct_152
.Lelse_raid_omen_trigger_pct_153:
    cmp rdi, 5
    jle .Lelse_raid_omen_trigger_pct_154
    mov rdi, 5
.Lelse_raid_omen_trigger_pct_154:
    mov rsi, 30
    mov r10, rdi
    imul r10, r10, 10
    add rsi, r10
    mov rax, rsi
.Lret_raid_omen_trigger_pct_152:
    ret

    .globl raid_villager_xp
    .type raid_villager_xp, @function
raid_villager_xp:
    cmp rdi, 0
    jg .Lelse_raid_villager_xp_156
    xor eax, eax
    jmp .Lret_raid_villager_xp_155
.Lelse_raid_villager_xp_156:
    cmp rdi, 5
    jle .Lelse_raid_villager_xp_157
    mov rdi, 5
.Lelse_raid_villager_xp_157:
    mov rax, rdi
    imul rax, rax, 10
.Lret_raid_villager_xp_155:
    ret

    .globl raid_hero_particles
    .type raid_hero_particles, @function
raid_hero_particles:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov rdi, rbx
    call raid_hero_amp
    mov r12, rax
    mov rax, 5
    mov r10, r12
    imul r10, r10, 5
    add rax, r10
.Lret_raid_hero_particles_158:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl raid_captain_promotion
    .type raid_captain_promotion, @function
raid_captain_promotion:
    cmp rsi, 0
    jne .Lelse_raid_captain_promotion_160
    xor eax, eax
    jmp .Lret_raid_captain_promotion_159
.Lelse_raid_captain_promotion_160:
    cmp rdi, 0
    je .Lswcase_raid_captain_promotion_161
    cmp rdi, 2
    je .Lswcase_raid_captain_promotion_161
    xor eax, eax
    jmp .Lret_raid_captain_promotion_159
.Lswcase_raid_captain_promotion_161:
    mov rax, 1
    jmp .Lret_raid_captain_promotion_159
.Lret_raid_captain_promotion_159:
    ret

    .globl raid_center_offset_ok
    .type raid_center_offset_ok, @function
raid_center_offset_ok:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 24
    mov rbx, rdi
    mov r12, rsi
    mov qword ptr [rbp - 48], rdx
    mov qword ptr [rbp - 56], rcx
    mov r13, r8
    cmp r13, 0
    jge .Lelse_raid_center_offset_ok_163
    xor eax, eax
    jmp .Lret_raid_center_offset_ok_162
.Lelse_raid_center_offset_ok_163:
    mov r14, rbx
    sub r14, qword ptr [rbp - 48]
    mov r15, r12
    sub r15, qword ptr [rbp - 56]
    mov rdi, r14
    mov rsi, r15
    mov rdx, r13
    call raid_group_center_ok
.Lret_raid_center_offset_ok_162:
    add rsp, 24
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl raid_clamp_y
    .type raid_clamp_y, @function
raid_clamp_y:
    mov r8, rdx
    cmp rdi, rsi
    jge .Lelse_raid_clamp_y_165
    mov rax, rsi
    jmp .Lret_raid_clamp_y_164
.Lelse_raid_clamp_y_165:
    cmp rdi, r8
    jle .Lelse_raid_clamp_y_166
    mov rax, r8
    jmp .Lret_raid_clamp_y_164
.Lelse_raid_clamp_y_166:
    mov rax, rdi
.Lret_raid_clamp_y_164:
    ret

    .globl raid_group_angle
    .type raid_group_angle, @function
raid_group_angle:
    cmp rsi, 0
    jg .Lelse_raid_group_angle_168
    xor eax, eax
    jmp .Lret_raid_group_angle_167
.Lelse_raid_group_angle_168:
    cmp rdi, 0
    jge .Lelse_raid_group_angle_169
    xor edi, edi
.Lelse_raid_group_angle_169:
    mov rax, rdi
    mov r10, rsi
    cqo
    idiv r10
    mov rax, rdx
    mov rcx, rax
    mov r10, 360
    mov rax, r10
    mov r11, rsi
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    imul rax, r10
.Lret_raid_group_angle_167:
    ret

    .globl raid_angle_to_dir
    .type raid_angle_to_dir, @function
raid_angle_to_dir:
    mov r11, rax
    mov rsi, rdi
    mov rax, rsi
    mov r10, 360
    cqo
    idiv r10
    mov rsi, rdx
    mov rax, r11
    cmp rsi, 0
    jge .Lelse_raid_angle_to_dir_171
    add rsi, 360
.Lelse_raid_angle_to_dir_171:
    mov rax, rsi
    mov r10, 90
    cqo
    idiv r10
.Lret_raid_angle_to_dir_170:
    ret

    .globl raid_hero_gift_interval
    .type raid_hero_gift_interval, @function
raid_hero_gift_interval:
    mov rax, 6000
.Lret_raid_hero_gift_interval_172:
    ret

    .globl raid_gift_count
    .type raid_gift_count, @function
raid_gift_count:
    cmp rdi, 0
    jg .Lelse_raid_gift_count_174
    xor eax, eax
    jmp .Lret_raid_gift_count_173
.Lelse_raid_gift_count_174:
    cmp rsi, 0
    jg .Lelse_raid_gift_count_175
    xor eax, eax
    jmp .Lret_raid_gift_count_173
.Lelse_raid_gift_count_175:
    cmp rdi, 5
    jle .Lelse_raid_gift_count_176
    mov rdi, 5
.Lelse_raid_gift_count_176:
    mov r11, rax
    mov r8, 6000
    mov rax, r8
    mov r10, rdi
    cqo
    idiv r10
    mov r8, rax
    mov rax, r11
    mov rax, rsi
    mov r10, r8
    cqo
    idiv r10
.Lret_raid_gift_count_173:
    ret

    .globl raid_wave_title_wave
    .type raid_wave_title_wave, @function
raid_wave_title_wave:
    cmp rdi, 0
    jge .Lelse_raid_wave_title_wave_178
    mov rax, -1
    jmp .Lret_raid_wave_title_wave_177
.Lelse_raid_wave_title_wave_178:
    mov rax, rdi
.Lret_raid_wave_title_wave_177:
    ret

    .globl raid_raider_can_pickup
    .type raid_raider_can_pickup, @function
raid_raider_can_pickup:
    cmp rdi, 0
    je .Lswcase_raid_raider_can_pickup_180
    cmp rdi, 2
    je .Lswcase_raid_raider_can_pickup_180
    cmp rdi, 4
    je .Lswcase_raid_raider_can_pickup_180
    xor eax, eax
    jmp .Lret_raid_raider_can_pickup_179
.Lswcase_raid_raider_can_pickup_180:
    mov rax, 1
    jmp .Lret_raid_raider_can_pickup_179
.Lret_raid_raider_can_pickup_179:
    ret

.section .rodata

.Ltbl_raid_is_special:
    .byte 1, 0, 1, 1, 1

.section .note.GNU-stack,"",@progbits
