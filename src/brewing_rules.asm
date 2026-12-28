.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl brew_valid_potion
    .type brew_valid_potion, @function
brew_valid_potion:
    cmp rdi, 0
    jge .Lelse_brew_valid_potion_2
    xor eax, eax
    jmp .Lret_brew_valid_potion_1
.Lelse_brew_valid_potion_2:
    cmp rdi, 21
    jle .Lelse_brew_valid_potion_3
    xor eax, eax
    jmp .Lret_brew_valid_potion_1
.Lelse_brew_valid_potion_3:
    mov rax, 1
.Lret_brew_valid_potion_1:
    ret

    .globl brew_is_instant
    .type brew_is_instant, @function
brew_is_instant:
    cmp rdi, 10
    je .Lswcase_brew_is_instant_5
    cmp rdi, 11
    je .Lswcase_brew_is_instant_5
    xor eax, eax
    jmp .Lret_brew_is_instant_4
.Lswcase_brew_is_instant_5:
    mov rax, 1
    jmp .Lret_brew_is_instant_4
.Lret_brew_is_instant_4:
    ret

    .globl brew_is_negative
    .type brew_is_negative, @function
brew_is_negative:
    lea rax, [rdi - 7]
    cmp rax, 15
    jae .Lout_brew_is_negative
    lea rdx, [rip + .Ltbl_brew_is_negative]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_brew_is_negative:
    xor eax, eax
    ret

    .globl brew_is_positive
    .type brew_is_positive, @function
brew_is_positive:
    lea rax, [rdi - 2]
    cmp rax, 17
    jae .Lout_brew_is_positive
    lea rdx, [rip + .Ltbl_brew_is_positive]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_brew_is_positive:
    xor eax, eax
    ret

    .globl brew_has_effect
    .type brew_has_effect, @function
brew_has_effect:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call brew_is_positive
    cmp rax, 0
    je .Lelse_brew_has_effect_9
    mov rax, 1
    jmp .Lret_brew_has_effect_8
.Lelse_brew_has_effect_9:
    mov rdi, rbx
    call brew_is_negative
    cmp rax, 0
    je .Lelse_brew_has_effect_10
    mov rax, 1
    jmp .Lret_brew_has_effect_8
.Lelse_brew_has_effect_10:
    xor eax, eax
.Lret_brew_has_effect_8:
    pop rbx
    ret

    .globl brew_duration_ticks
    .type brew_duration_ticks, @function
brew_duration_ticks:
    lea rax, [rdi - 2]
    cmp rax, 20
    jae .Lout_brew_duration_ticks
    lea rdx, [rip + .Ltbl_brew_duration_ticks]
    movzx eax, word ptr [rdx + rax*2]
    ret
.Lout_brew_duration_ticks:
    xor eax, eax
    ret

    .globl brew_amplifier_max
    .type brew_amplifier_max, @function
brew_amplifier_max:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call brew_has_effect
    cmp rax, 0
    jne .Lelse_brew_amplifier_max_13
    xor eax, eax
    jmp .Lret_brew_amplifier_max_12
.Lelse_brew_amplifier_max_13:
    mov rax, 1
.Lret_brew_amplifier_max_12:
    pop rbx
    ret

    .globl brew_redstone_allowed
    .type brew_redstone_allowed, @function
brew_redstone_allowed:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call brew_has_effect
    cmp rax, 0
    jne .Lelse_brew_redstone_allowed_15
    xor eax, eax
    jmp .Lret_brew_redstone_allowed_14
.Lelse_brew_redstone_allowed_15:
    mov rdi, rbx
    call brew_is_instant
    cmp rax, 0
    je .Lelse_brew_redstone_allowed_16
    xor eax, eax
    jmp .Lret_brew_redstone_allowed_14
.Lelse_brew_redstone_allowed_16:
    mov rax, 1
.Lret_brew_redstone_allowed_14:
    pop rbx
    ret

    .globl brew_glowstone_allowed
    .type brew_glowstone_allowed, @function
brew_glowstone_allowed:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call brew_has_effect
    cmp rax, 0
    jne .Lelse_brew_glowstone_allowed_18
    xor eax, eax
    jmp .Lret_brew_glowstone_allowed_17
.Lelse_brew_glowstone_allowed_18:
    mov rax, 1
.Lret_brew_glowstone_allowed_17:
    pop rbx
    ret

    .globl brew_apply_redstone
    .type brew_apply_redstone, @function
brew_apply_redstone:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call brew_redstone_allowed
    cmp rax, 0
    jne .Lelse_brew_apply_redstone_20
    mov rax, r12
    jmp .Lret_brew_apply_redstone_19
.Lelse_brew_apply_redstone_20:
    cmp r12, 0
    jg .Lelse_brew_apply_redstone_21
    xor eax, eax
    jmp .Lret_brew_apply_redstone_19
.Lelse_brew_apply_redstone_21:
    mov rax, r12
    imul rax, rax, 2
.Lret_brew_apply_redstone_19:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl brew_apply_glowstone
    .type brew_apply_glowstone, @function
brew_apply_glowstone:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call brew_glowstone_allowed
    cmp rax, 0
    jne .Lelse_brew_apply_glowstone_23
    xor eax, eax
    jmp .Lret_brew_apply_glowstone_22
.Lelse_brew_apply_glowstone_23:
    cmp r12, 0
    jge .Lelse_brew_apply_glowstone_24
    xor r12d, r12d
.Lelse_brew_apply_glowstone_24:
    mov rdi, rbx
    call brew_amplifier_max
    mov r13, rax
    cmp r12, r13
    jl .Lelse_brew_apply_glowstone_25
    mov rax, r13
    jmp .Lret_brew_apply_glowstone_22
.Lelse_brew_apply_glowstone_25:
    mov rax, r12
    add rax, 1
.Lret_brew_apply_glowstone_22:
    pop r13
    pop r12
    pop rbx
    ret

    .globl brew_duration_mods
    .type brew_duration_mods, @function
brew_duration_mods:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov rdi, rbx
    call brew_duration_ticks
    mov r14, rax
    cmp r14, 0
    jg .Lelse_brew_duration_mods_27
    xor eax, eax
    jmp .Lret_brew_duration_mods_26
.Lelse_brew_duration_mods_27:
    mov rdi, rbx
    call brew_is_instant
    cmp rax, 0
    je .Lelse_brew_duration_mods_28
    mov rax, 1
    jmp .Lret_brew_duration_mods_26
.Lelse_brew_duration_mods_28:
    cmp r12, 0
    je .Lelse_brew_duration_mods_29
    cmp r13, 0
    jne .Lelse_brew_duration_mods_29
    mov rax, r14
    imul rax, rax, 2
    jmp .Lret_brew_duration_mods_26
.Lelse_brew_duration_mods_29:
    cmp r13, 0
    je .Lelse_brew_duration_mods_30
    cmp r12, 0
    jne .Lelse_brew_duration_mods_30
    cmp rbx, 8
    jne .Lelse_brew_duration_mods_31
    mov rax, r14
    jmp .Lret_brew_duration_mods_26
.Lelse_brew_duration_mods_31:
    mov rax, r14
    mov r10, 2
    cqo
    idiv r10
    jmp .Lret_brew_duration_mods_26
.Lelse_brew_duration_mods_30:
    mov rax, r14
.Lret_brew_duration_mods_26:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl brew_amp_mods
    .type brew_amp_mods, @function
brew_amp_mods:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov rdi, rbx
    call brew_amplifier_max
    mov r14, rax
    cmp r13, 0
    jge .Lelse_brew_amp_mods_33
    xor r13d, r13d
.Lelse_brew_amp_mods_33:
    cmp r12, 0
    jne .Lelse_brew_amp_mods_34
    cmp r13, r14
    jle .Lelse_brew_amp_mods_35
    mov rax, r14
    jmp .Lret_brew_amp_mods_32
.Lelse_brew_amp_mods_35:
    mov rax, r13
    jmp .Lret_brew_amp_mods_32
.Lelse_brew_amp_mods_34:
    mov rdi, rbx
    mov rsi, r13
    call brew_apply_glowstone
.Lret_brew_amp_mods_32:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl brew_corrupt
    .type brew_corrupt, @function
brew_corrupt:
    lea rax, [rdi - 2]
    cmp rax, 14
    jae .Lout_brew_corrupt
    lea rdx, [rip + .Ltbl_brew_corrupt]
    movsx rax, byte ptr [rdx + rax]
    ret
.Lout_brew_corrupt:
    mov rax, -1
    ret

    .globl brew_is_corruptible
    .type brew_is_corruptible, @function
brew_is_corruptible:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov rdi, rbx
    call brew_corrupt
    mov r12, rax
    cmp r12, 0
    jge .Lelse_brew_is_corruptible_38
    xor eax, eax
    jmp .Lret_brew_is_corruptible_37
.Lelse_brew_is_corruptible_38:
    cmp r12, rbx
    jne .Lelse_brew_is_corruptible_39
    xor eax, eax
    jmp .Lret_brew_is_corruptible_37
.Lelse_brew_is_corruptible_39:
    mov rax, 1
.Lret_brew_is_corruptible_37:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl brew_recipe_result
    .type brew_recipe_result, @function
brew_recipe_result:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    cmp r12, 0
    jne .Lelse_brew_recipe_result_41
    cmp rbx, 0
    jne .Lelse_brew_recipe_result_42
    mov rax, 1
    jmp .Lret_brew_recipe_result_40
.Lelse_brew_recipe_result_42:
    mov rax, -1
    jmp .Lret_brew_recipe_result_40
.Lelse_brew_recipe_result_41:
    cmp r12, 3
    jne .Lelse_brew_recipe_result_43
    cmp rbx, 0
    jne .Lelse_brew_recipe_result_44
    mov rax, 15
    jmp .Lret_brew_recipe_result_40
.Lelse_brew_recipe_result_44:
    cmp rbx, 1
    jne .Lelse_brew_recipe_result_45
    mov rax, 15
    jmp .Lret_brew_recipe_result_40
.Lelse_brew_recipe_result_45:
    mov rdi, rbx
    call brew_corrupt
    jmp .Lret_brew_recipe_result_40
.Lelse_brew_recipe_result_43:
    cmp rbx, 1
    je .Lelse_brew_recipe_result_46
    mov rax, -1
    jmp .Lret_brew_recipe_result_40
.Lelse_brew_recipe_result_46:
    lea rax, [r12 - 7]
    cmp rax, 10
    jae .Lswout_brew_recipe_result_47
    lea rdx, [rip + .Ltbl_brew_recipe_result_4]
    movsx rax, byte ptr [rdx + rax]
    jmp .Lret_brew_recipe_result_40
.Lswout_brew_recipe_result_47:
    mov rax, -1
    jmp .Lret_brew_recipe_result_40
.Lret_brew_recipe_result_40:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl brew_recipe_valid
    .type brew_recipe_valid, @function
brew_recipe_valid:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    mov rsi, r12
    call brew_recipe_result
    cmp rax, 0
    jge .Lelse_brew_recipe_valid_49
    xor eax, eax
    jmp .Lret_brew_recipe_valid_48
.Lelse_brew_recipe_valid_49:
    mov rax, 1
.Lret_brew_recipe_valid_48:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl brew_result_count
    .type brew_result_count, @function
brew_result_count:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    mov rsi, r12
    call brew_recipe_valid
    cmp rax, 0
    jne .Lelse_brew_result_count_51
    xor eax, eax
    jmp .Lret_brew_result_count_50
.Lelse_brew_result_count_51:
    mov rax, 3
.Lret_brew_result_count_50:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl brew_to_splash
    .type brew_to_splash, @function
brew_to_splash:
    cmp rdi, 0
    jne .Lelse_brew_to_splash_53
    mov rax, 1
    jmp .Lret_brew_to_splash_52
.Lelse_brew_to_splash_53:
    mov rax, rdi
.Lret_brew_to_splash_52:
    ret

    .globl brew_to_lingering
    .type brew_to_lingering, @function
brew_to_lingering:
    cmp rdi, 1
    jne .Lelse_brew_to_lingering_55
    cmp rsi, 0
    jle .Lelse_brew_to_lingering_55
    mov rax, 2
    jmp .Lret_brew_to_lingering_54
.Lelse_brew_to_lingering_55:
    mov rax, rdi
.Lret_brew_to_lingering_54:
    ret

    .globl brew_duration_factor
    .type brew_duration_factor, @function
brew_duration_factor:
    cmp rdi, 0
    je .Lswcase_brew_duration_factor_57
    cmp rdi, 1
    je .Lswcase_brew_duration_factor_58
    cmp rdi, 2
    je .Lswcase_brew_duration_factor_59
    xor eax, eax
    jmp .Lret_brew_duration_factor_56
.Lswcase_brew_duration_factor_57:
    mov rax, 100
    jmp .Lret_brew_duration_factor_56
.Lswcase_brew_duration_factor_58:
    mov rax, 75
    jmp .Lret_brew_duration_factor_56
.Lswcase_brew_duration_factor_59:
    mov rax, 25
    jmp .Lret_brew_duration_factor_56
.Lret_brew_duration_factor_56:
    ret

    .globl brew_scaled_duration
    .type brew_scaled_duration, @function
brew_scaled_duration:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    cmp rbx, 0
    jg .Lelse_brew_scaled_duration_61
    xor eax, eax
    jmp .Lret_brew_scaled_duration_60
.Lelse_brew_scaled_duration_61:
    mov rdi, r12
    call brew_duration_factor
    mov r13, rax
    cmp r13, 0
    jg .Lelse_brew_scaled_duration_62
    xor eax, eax
    jmp .Lret_brew_scaled_duration_60
.Lelse_brew_scaled_duration_62:
    mov rax, rbx
    imul rax, r13
    mov r10, 100
    cqo
    idiv r10
.Lret_brew_scaled_duration_60:
    pop r13
    pop r12
    pop rbx
    ret

    .globl brew_tipped_duration
    .type brew_tipped_duration, @function
brew_tipped_duration:
    cmp rdi, 0
    jg .Lelse_brew_tipped_duration_64
    xor eax, eax
    jmp .Lret_brew_tipped_duration_63
.Lelse_brew_tipped_duration_64:
    mov rax, rdi
    mov r10, 8
    cqo
    idiv r10
.Lret_brew_tipped_duration_63:
    ret

    .globl brew_tipped_duration_from
    .type brew_tipped_duration_from, @function
brew_tipped_duration_from:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov r14, rcx
    mov rdi, rbx
    mov rsi, r13
    mov rdx, r14
    call brew_duration_mods
    mov r15, rax
    mov rdi, r15
    mov rsi, r12
    call brew_scaled_duration
    mov r15, rax
    mov rdi, r15
    call brew_tipped_duration
.Lret_brew_tipped_duration_from_65:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl brew_effect_radius
    .type brew_effect_radius, @function
brew_effect_radius:
    cmp rdi, 1
    je .Lswcase_brew_effect_radius_67
    cmp rdi, 2
    je .Lswcase_brew_effect_radius_68
    xor eax, eax
    jmp .Lret_brew_effect_radius_66
.Lswcase_brew_effect_radius_67:
    mov rax, 4
    jmp .Lret_brew_effect_radius_66
.Lswcase_brew_effect_radius_68:
    mov rax, 3
    jmp .Lret_brew_effect_radius_66
.Lret_brew_effect_radius_66:
    ret

    .globl brew_cloud_ticks
    .type brew_cloud_ticks, @function
brew_cloud_ticks:
    cmp rdi, 0
    jg .Lelse_brew_cloud_ticks_70
    xor eax, eax
    jmp .Lret_brew_cloud_ticks_69
.Lelse_brew_cloud_ticks_70:
    mov rax, rdi
    mov r10, 4
    cqo
    idiv r10
.Lret_brew_cloud_ticks_69:
    ret

    .globl brew_cloud_radius
    .type brew_cloud_radius, @function
brew_cloud_radius:
    cmp rdi, 2
    je .Lelse_brew_cloud_radius_72
    xor eax, eax
    jmp .Lret_brew_cloud_radius_71
.Lelse_brew_cloud_radius_72:
    cmp rsi, 0
    jge .Lelse_brew_cloud_radius_73
    xor esi, esi
.Lelse_brew_cloud_radius_73:
    cmp rsi, 100
    jge .Lelse_brew_cloud_radius_74
    mov rax, 3
    jmp .Lret_brew_cloud_radius_71
.Lelse_brew_cloud_radius_74:
    cmp rsi, 300
    jge .Lelse_brew_cloud_radius_75
    mov rax, 2
    jmp .Lret_brew_cloud_radius_71
.Lelse_brew_cloud_radius_75:
    mov rax, 1
.Lret_brew_cloud_radius_71:
    ret

    .globl brew_arrow_amp
    .type brew_arrow_amp, @function
brew_arrow_amp:
    cmp rdi, 0
    jne .Lelse_brew_arrow_amp_77
    xor eax, eax
    jmp .Lret_brew_arrow_amp_76
.Lelse_brew_arrow_amp_77:
    cmp rdi, 1
    jne .Lelse_brew_arrow_amp_78
    mov r8, 1
    jmp .Lendif_brew_arrow_amp_79
.Lelse_brew_arrow_amp_78:
    mov r8, 1
.Lendif_brew_arrow_amp_79:
    cmp rsi, 0
    jge .Lelse_brew_arrow_amp_80
    xor eax, eax
    jmp .Lret_brew_arrow_amp_76
.Lelse_brew_arrow_amp_80:
    cmp rsi, r8
    jle .Lelse_brew_arrow_amp_81
    mov rax, r8
    jmp .Lret_brew_arrow_amp_76
.Lelse_brew_arrow_amp_81:
    mov rax, rsi
.Lret_brew_arrow_amp_76:
    ret

    .globl brew_drink_ticks
    .type brew_drink_ticks, @function
brew_drink_ticks:
    mov rax, 32
.Lret_brew_drink_ticks_82:
    ret

    .globl brew_throw_power
    .type brew_throw_power, @function
brew_throw_power:
    cmp rdi, 1
    je .Lswcase_brew_throw_power_84
    cmp rdi, 2
    je .Lswcase_brew_throw_power_84
    xor eax, eax
    jmp .Lret_brew_throw_power_83
.Lswcase_brew_throw_power_84:
    mov rax, 50
    jmp .Lret_brew_throw_power_83
.Lret_brew_throw_power_83:
    ret

    .globl brew_stand_ticks
    .type brew_stand_ticks, @function
brew_stand_ticks:
    mov rax, 400
.Lret_brew_stand_ticks_85:
    ret

    .globl brew_fuel_uses
    .type brew_fuel_uses, @function
brew_fuel_uses:
    mov rax, 20
.Lret_brew_fuel_uses_86:
    ret

    .globl brew_bottle_count
    .type brew_bottle_count, @function
brew_bottle_count:
    mov rax, 3
.Lret_brew_bottle_count_87:
    ret

    .globl brew_remaining
    .type brew_remaining, @function
brew_remaining:
    cmp rdi, 0
    jg .Lelse_brew_remaining_89
    xor eax, eax
    jmp .Lret_brew_remaining_88
.Lelse_brew_remaining_89:
    cmp rsi, 0
    jge .Lelse_brew_remaining_90
    xor esi, esi
.Lelse_brew_remaining_90:
    cmp rsi, rdi
    jl .Lelse_brew_remaining_91
    xor eax, eax
    jmp .Lret_brew_remaining_88
.Lelse_brew_remaining_91:
    mov rax, rdi
    sub rax, rsi
.Lret_brew_remaining_88:
    ret

    .globl brew_should_expire
    .type brew_should_expire, @function
brew_should_expire:
    cmp rdi, 0
    jg .Lelse_brew_should_expire_93
    mov rax, 1
    jmp .Lret_brew_should_expire_92
.Lelse_brew_should_expire_93:
    cmp rsi, rdi
    jl .Lelse_brew_should_expire_94
    mov rax, 1
    jmp .Lret_brew_should_expire_92
.Lelse_brew_should_expire_94:
    xor eax, eax
.Lret_brew_should_expire_92:
    ret

    .globl brew_duration_seconds
    .type brew_duration_seconds, @function
brew_duration_seconds:
    cmp rdi, 0
    jg .Lelse_brew_duration_seconds_96
    xor eax, eax
    jmp .Lret_brew_duration_seconds_95
.Lelse_brew_duration_seconds_96:
    mov rax, rdi
    mov r10, 20
    cqo
    idiv r10
.Lret_brew_duration_seconds_95:
    ret

    .globl brew_instant_health
    .type brew_instant_health, @function
brew_instant_health:
    cmp rdi, 0
    jge .Lelse_brew_instant_health_98
    xor edi, edi
.Lelse_brew_instant_health_98:
    cmp rdi, 3
    jle .Lelse_brew_instant_health_99
    mov rdi, 3
.Lelse_brew_instant_health_99:
    mov rax, 4
    mov rcx, rdi
    shl rax, cl
.Lret_brew_instant_health_97:
    ret

    .globl brew_instant_damage
    .type brew_instant_damage, @function
brew_instant_damage:
    cmp rdi, 0
    jge .Lelse_brew_instant_damage_101
    xor edi, edi
.Lelse_brew_instant_damage_101:
    cmp rdi, 3
    jle .Lelse_brew_instant_damage_102
    mov rdi, 3
.Lelse_brew_instant_damage_102:
    mov rax, 6
    mov rcx, rdi
    shl rax, cl
.Lret_brew_instant_damage_100:
    ret

    .globl brew_tick_interval
    .type brew_tick_interval, @function
brew_tick_interval:
    cmp rsi, 0
    jge .Lelse_brew_tick_interval_104
    xor esi, esi
.Lelse_brew_tick_interval_104:
    cmp rsi, 4
    jle .Lelse_brew_tick_interval_105
    mov rsi, 4
.Lelse_brew_tick_interval_105:
    mov rax, rdi
    mov rcx, rsi
    sar rax, cl
    mov r8, rax
    cmp r8, 1
    jge .Lelse_brew_tick_interval_106
    mov rax, 1
    jmp .Lret_brew_tick_interval_103
.Lelse_brew_tick_interval_106:
    mov rax, r8
.Lret_brew_tick_interval_103:
    ret

    .globl brew_poison_total_damage
    .type brew_poison_total_damage, @function
brew_poison_total_damage:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    cmp rbx, 0
    jg .Lelse_brew_poison_total_damage_108
    xor eax, eax
    jmp .Lret_brew_poison_total_damage_107
.Lelse_brew_poison_total_damage_108:
    mov rdi, 25
    mov rsi, r12
    call brew_tick_interval
    mov r13, rax
    mov rax, rbx
    add rax, r13
    sub rax, 1
    mov r10, r13
    cqo
    idiv r10
.Lret_brew_poison_total_damage_107:
    pop r13
    pop r12
    pop rbx
    ret

    .globl brew_wither_total_damage
    .type brew_wither_total_damage, @function
brew_wither_total_damage:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    cmp rbx, 0
    jg .Lelse_brew_wither_total_damage_110
    xor eax, eax
    jmp .Lret_brew_wither_total_damage_109
.Lelse_brew_wither_total_damage_110:
    mov rdi, 40
    mov rsi, r12
    call brew_tick_interval
    mov r13, rax
    mov rax, rbx
    add rax, r13
    sub rax, 1
    mov r10, r13
    cqo
    idiv r10
.Lret_brew_wither_total_damage_109:
    pop r13
    pop r12
    pop rbx
    ret

    .globl brew_regen_heal_count
    .type brew_regen_heal_count, @function
brew_regen_heal_count:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    cmp rbx, 0
    jg .Lelse_brew_regen_heal_count_112
    xor eax, eax
    jmp .Lret_brew_regen_heal_count_111
.Lelse_brew_regen_heal_count_112:
    mov rdi, 50
    mov rsi, r12
    call brew_tick_interval
    mov r13, rax
    mov rax, rbx
    add rax, r13
    sub rax, 1
    mov r10, r13
    cqo
    idiv r10
.Lret_brew_regen_heal_count_111:
    pop r13
    pop r12
    pop rbx
    ret

    .globl brew_absorption_amount
    .type brew_absorption_amount, @function
brew_absorption_amount:
    cmp rdi, 0
    jge .Lelse_brew_absorption_amount_114
    xor edi, edi
.Lelse_brew_absorption_amount_114:
    cmp rdi, 4
    jle .Lelse_brew_absorption_amount_115
    mov rdi, 4
.Lelse_brew_absorption_amount_115:
    mov rax, 4
    mov r10, rdi
    add r10, 1
    imul rax, r10
.Lret_brew_absorption_amount_113:
    ret

    .globl brew_resistance_reduction
    .type brew_resistance_reduction, @function
brew_resistance_reduction:
    cmp rdi, 0
    jge .Lelse_brew_resistance_reduction_117
    xor eax, eax
    jmp .Lret_brew_resistance_reduction_116
.Lelse_brew_resistance_reduction_117:
    mov rsi, 20
    mov r10, rdi
    add r10, 1
    imul rsi, r10
    cmp rsi, 100
    jle .Lelse_brew_resistance_reduction_118
    mov rax, 100
    jmp .Lret_brew_resistance_reduction_116
.Lelse_brew_resistance_reduction_118:
    mov rax, rsi
.Lret_brew_resistance_reduction_116:
    ret

    .globl brew_strength_bonus10
    .type brew_strength_bonus10, @function
brew_strength_bonus10:
    cmp rdi, 0
    jge .Lelse_brew_strength_bonus10_120
    xor edi, edi
.Lelse_brew_strength_bonus10_120:
    mov rax, 30
    mov r10, rdi
    add r10, 1
    imul rax, r10
.Lret_brew_strength_bonus10_119:
    ret

    .globl brew_weakness_penalty10
    .type brew_weakness_penalty10, @function
brew_weakness_penalty10:
    cmp rdi, 0
    jge .Lelse_brew_weakness_penalty10_122
    xor edi, edi
.Lelse_brew_weakness_penalty10_122:
    mov rax, 40
    mov r10, rdi
    add r10, 1
    imul rax, r10
.Lret_brew_weakness_penalty10_121:
    ret

    .globl brew_swiftness_pct
    .type brew_swiftness_pct, @function
brew_swiftness_pct:
    cmp rdi, 0
    jge .Lelse_brew_swiftness_pct_124
    xor edi, edi
.Lelse_brew_swiftness_pct_124:
    mov rax, 20
    mov r10, rdi
    add r10, 1
    imul rax, r10
.Lret_brew_swiftness_pct_123:
    ret

    .globl brew_slowness_pct
    .type brew_slowness_pct, @function
brew_slowness_pct:
    cmp rdi, 0
    jge .Lelse_brew_slowness_pct_126
    xor edi, edi
.Lelse_brew_slowness_pct_126:
    mov rax, 15
    mov r10, rdi
    add r10, 1
    imul rax, r10
.Lret_brew_slowness_pct_125:
    ret

    .globl brew_leaping_bonus10
    .type brew_leaping_bonus10, @function
brew_leaping_bonus10:
    cmp rdi, 0
    jge .Lelse_brew_leaping_bonus10_128
    xor edi, edi
.Lelse_brew_leaping_bonus10_128:
    mov rax, 5
    mov r10, rdi
    add r10, 1
    imul rax, r10
.Lret_brew_leaping_bonus10_127:
    ret

    .globl brew_nether_wart_ok
    .type brew_nether_wart_ok, @function
brew_nether_wart_ok:
    cmp rdi, 0
    jne .Lelse_brew_nether_wart_ok_130
    mov rax, 1
    jmp .Lret_brew_nether_wart_ok_129
.Lelse_brew_nether_wart_ok_130:
    xor eax, eax
.Lret_brew_nether_wart_ok_129:
    ret

    .globl brew_color
    .type brew_color, @function
brew_color:
    cmp rdi, 22
    jae .Lout_brew_color
    lea rdx, [rip + .Ltbl_brew_color]
    mov eax, dword ptr [rdx + rdi*4]
    ret
.Lout_brew_color:
    xor eax, eax
    ret

    .globl brew_color_mix
    .type brew_color_mix, @function
brew_color_mix:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 16
    mov r8, rdx
    mov r9, rcx
    cmp r9, 0
    jg .Lelse_brew_color_mix_133
    xor eax, eax
    jmp .Lret_brew_color_mix_132
.Lelse_brew_color_mix_133:
    cmp r8, 0
    jge .Lelse_brew_color_mix_134
    xor r8d, r8d
.Lelse_brew_color_mix_134:
    cmp r8, r9
    jle .Lelse_brew_color_mix_135
    mov r8, r9
.Lelse_brew_color_mix_135:
    mov rbx, r9
    sub rbx, r8
    mov r12, rdi
    sar r12, 16
    and r12, 255
    mov r13, rdi
    sar r13, 8
    and r13, 255
    mov r14, rdi
    and r14, 255
    mov r11, rax
    mov r15, r12
    imul r15, rbx
    mov r10, rsi
    sar r10, 16
    and r10, 255
    imul r10, r8
    add r15, r10
    mov rax, r15
    mov r10, r9
    cqo
    idiv r10
    mov r15, rax
    mov rax, r11
    mov rax, r13
    imul rax, rbx
    mov r10, rsi
    sar r10, 8
    and r10, 255
    imul r10, r8
    add rax, r10
    mov r10, r9
    cqo
    idiv r10
    mov qword ptr [rbp - 48], rax
    mov rax, r14
    imul rax, rbx
    mov r10, rsi
    and r10, 255
    imul r10, r8
    add rax, r10
    mov r10, r9
    cqo
    idiv r10
    mov qword ptr [rbp - 56], rax
    mov rax, r15
    shl rax, 16
    mov r10, qword ptr [rbp - 48]
    shl r10, 8
    or rax, r10
    or rax, qword ptr [rbp - 56]
.Lret_brew_color_mix_132:
    add rsp, 16
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl brew_effects_are_opposite
    .type brew_effects_are_opposite, @function
brew_effects_are_opposite:
    cmp rdi, 6
    jne .Lelse_brew_effects_are_opposite_137
    cmp rsi, 7
    jne .Lelse_brew_effects_are_opposite_137
    mov rax, 1
    jmp .Lret_brew_effects_are_opposite_136
.Lelse_brew_effects_are_opposite_137:
    cmp rdi, 7
    jne .Lelse_brew_effects_are_opposite_138
    cmp rsi, 6
    jne .Lelse_brew_effects_are_opposite_138
    mov rax, 1
    jmp .Lret_brew_effects_are_opposite_136
.Lelse_brew_effects_are_opposite_138:
    cmp rdi, 13
    jne .Lelse_brew_effects_are_opposite_139
    cmp rsi, 12
    jne .Lelse_brew_effects_are_opposite_139
    mov rax, 1
    jmp .Lret_brew_effects_are_opposite_136
.Lelse_brew_effects_are_opposite_139:
    cmp rdi, 12
    jne .Lelse_brew_effects_are_opposite_140
    cmp rsi, 13
    jne .Lelse_brew_effects_are_opposite_140
    mov rax, 1
    jmp .Lret_brew_effects_are_opposite_136
.Lelse_brew_effects_are_opposite_140:
    cmp rdi, 10
    jne .Lelse_brew_effects_are_opposite_141
    cmp rsi, 11
    jne .Lelse_brew_effects_are_opposite_141
    mov rax, 1
    jmp .Lret_brew_effects_are_opposite_136
.Lelse_brew_effects_are_opposite_141:
    cmp rdi, 11
    jne .Lelse_brew_effects_are_opposite_142
    cmp rsi, 10
    jne .Lelse_brew_effects_are_opposite_142
    mov rax, 1
    jmp .Lret_brew_effects_are_opposite_136
.Lelse_brew_effects_are_opposite_142:
    xor eax, eax
.Lret_brew_effects_are_opposite_136:
    ret

    .globl brew_stronger_duration
    .type brew_stronger_duration, @function
brew_stronger_duration:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call brew_duration_ticks
    mov r13, rax
    cmp r13, 0
    jg .Lelse_brew_stronger_duration_144
    xor eax, eax
    jmp .Lret_brew_stronger_duration_143
.Lelse_brew_stronger_duration_144:
    mov rdi, rbx
    call brew_is_instant
    cmp rax, 0
    je .Lelse_brew_stronger_duration_145
    mov rax, 1
    jmp .Lret_brew_stronger_duration_143
.Lelse_brew_stronger_duration_145:
    cmp r12, 0
    jle .Lelse_brew_stronger_duration_146
    cmp rbx, 8
    je .Lelse_brew_stronger_duration_146
    mov rax, r13
    mov r10, 2
    cqo
    idiv r10
    jmp .Lret_brew_stronger_duration_143
.Lelse_brew_stronger_duration_146:
    mov rax, r13
.Lret_brew_stronger_duration_143:
    pop r13
    pop r12
    pop rbx
    ret

    .globl brew_duration_rank
    .type brew_duration_rank, @function
brew_duration_rank:
    push rbx
    mov rbx, rdi
    cmp rbx, 0
    jne .Lelse_brew_duration_rank_148
    xor eax, eax
    jmp .Lret_brew_duration_rank_147
.Lelse_brew_duration_rank_148:
    cmp rbx, 1
    jne .Lelse_brew_duration_rank_149
    xor eax, eax
    jmp .Lret_brew_duration_rank_147
.Lelse_brew_duration_rank_149:
    mov rdi, rbx
    call brew_is_instant
    cmp rax, 0
    je .Lelse_brew_duration_rank_150
    xor eax, eax
    jmp .Lret_brew_duration_rank_147
.Lelse_brew_duration_rank_150:
    lea rax, [rbx - 8]
    cmp rax, 8
    jae .Lswout_brew_duration_rank_151
    lea rdx, [rip + .Ltbl_brew_duration_rank_6]
    movzx eax, byte ptr [rdx + rax]
    jmp .Lret_brew_duration_rank_147
.Lswout_brew_duration_rank_151:
    mov rax, 2
    jmp .Lret_brew_duration_rank_147
.Lret_brew_duration_rank_147:
    pop rbx
    ret

.section .rodata

.Ltbl_brew_is_negative:
    .byte 1, 0, 0, 0, 1, 1, 0, 0, 1, 0, 0, 0, 1, 1, 1
.Ltbl_brew_is_positive:
    .byte 1, 1, 1, 1, 1, 0, 1, 1, 1, 0, 0, 1, 1, 0, 1, 1, 1
.Ltbl_brew_duration_ticks:
    .word 3600, 3600, 3600, 3600, 3600, 1800, 400, 3600, 1, 1, 900, 900, 3600, 1800, 6000, 1800, 3600, 3600, 3600, 3600
.Ltbl_brew_corrupt:
    .byte 3, 2, 7, -1, 7, 6, 7, -1, 11, -1, 11, -1, 15, 14
.Ltbl_brew_recipe_result_4:
    .byte 6, 4, 10, 12, 13, 5, 9, 2, 8, 17
    .p2align 2
.Ltbl_brew_color:
    .long 3694022, 3694022, 2039713, 8356754, 2293580, 14981690, 8171462, 5926017, 7773054, 3035801, 16262179, 11101546, 8889187, 13458603, 9643043, 4738376
    .long 3381504, 13546928, 12438015, 7891290, 10092441, 9214860
.Ltbl_brew_duration_rank_6:
    .byte 1, 2, 2, 2, 1, 1, 2, 1

.section .note.GNU-stack,"",@progbits
