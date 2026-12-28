.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl wthr_valid_state
    .type wthr_valid_state, @function
wthr_valid_state:
    cmp rdi, 0
    jge .Lelse_wthr_valid_state_2
    xor eax, eax
    jmp .Lret_wthr_valid_state_1
.Lelse_wthr_valid_state_2:
    cmp rdi, 2
    jle .Lelse_wthr_valid_state_3
    xor eax, eax
    jmp .Lret_wthr_valid_state_1
.Lelse_wthr_valid_state_3:
    mov rax, 1
.Lret_wthr_valid_state_1:
    ret

    .globl wthr_classify
    .type wthr_classify, @function
wthr_classify:
    mov r8, rdx
    cmp rdi, 0
    jge .Lelse_wthr_classify_5
    xor edi, edi
.Lelse_wthr_classify_5:
    cmp rsi, 0
    jge .Lelse_wthr_classify_6
    xor esi, esi
.Lelse_wthr_classify_6:
    cmp rsi, 100
    jle .Lelse_wthr_classify_7
    mov rsi, 100
.Lelse_wthr_classify_7:
    cmp r8, 0
    jge .Lelse_wthr_classify_8
    xor r8d, r8d
.Lelse_wthr_classify_8:
    cmp r8, 100
    jle .Lelse_wthr_classify_9
    mov r8, 100
.Lelse_wthr_classify_9:
    mov r9, rsi
    add r9, r8
    cmp r9, 100
    jle .Lelse_wthr_classify_10
    mov r9, 100
.Lelse_wthr_classify_10:
    cmp rdi, rsi
    jge .Lelse_wthr_classify_11
    mov rax, 1
    jmp .Lret_wthr_classify_4
.Lelse_wthr_classify_11:
    cmp rdi, r9
    jge .Lelse_wthr_classify_12
    mov rax, 2
    jmp .Lret_wthr_classify_4
.Lelse_wthr_classify_12:
    xor eax, eax
.Lret_wthr_classify_4:
    ret

    .globl wthr_next_state
    .type wthr_next_state, @function
wthr_next_state:
    cmp rsi, 0
    jge .Lelse_wthr_next_state_14
    xor r8d, r8d
    jmp .Lendif_wthr_next_state_15
.Lelse_wthr_next_state_14:
    cmp rsi, 99
    jle .Lelse_wthr_next_state_16
    mov r8, 99
    jmp .Lendif_wthr_next_state_17
.Lelse_wthr_next_state_16:
    mov r8, rsi
.Lendif_wthr_next_state_17:
.Lendif_wthr_next_state_15:
    cmp rdi, 0
    jne .Lelse_wthr_next_state_18
    cmp r8, 30
    jge .Lelse_wthr_next_state_19
    mov rax, 1
    jmp .Lret_wthr_next_state_13
.Lelse_wthr_next_state_19:
    xor eax, eax
    jmp .Lret_wthr_next_state_13
.Lelse_wthr_next_state_18:
    cmp rdi, 1
    jne .Lelse_wthr_next_state_20
    cmp r8, 20
    jge .Lelse_wthr_next_state_21
    mov rax, 2
    jmp .Lret_wthr_next_state_13
.Lelse_wthr_next_state_21:
    cmp r8, 40
    jge .Lelse_wthr_next_state_22
    xor eax, eax
    jmp .Lret_wthr_next_state_13
.Lelse_wthr_next_state_22:
    mov rax, 1
    jmp .Lret_wthr_next_state_13
.Lelse_wthr_next_state_20:
    cmp rdi, 2
    jne .Lelse_wthr_next_state_23
    cmp r8, 50
    jge .Lelse_wthr_next_state_24
    mov rax, 1
    jmp .Lret_wthr_next_state_13
.Lelse_wthr_next_state_24:
    mov rax, 2
    jmp .Lret_wthr_next_state_13
.Lelse_wthr_next_state_23:
    xor eax, eax
.Lret_wthr_next_state_13:
    ret

    .globl wthr_ramp_value
    .type wthr_ramp_value, @function
wthr_ramp_value:
    mov r8, rdx
    cmp r8, 0
    jge .Lelse_wthr_ramp_value_26
    xor eax, eax
    sub rax, r8
    mov r8, rax
.Lelse_wthr_ramp_value_26:
    cmp rdi, rsi
    jge .Lelse_wthr_ramp_value_27
    mov r9, rdi
    add r9, r8
    cmp r9, rsi
    jle .Lelse_wthr_ramp_value_28
    mov rax, rsi
    jmp .Lret_wthr_ramp_value_25
.Lelse_wthr_ramp_value_28:
    mov rax, r9
    jmp .Lret_wthr_ramp_value_25
.Lelse_wthr_ramp_value_27:
    cmp rdi, rsi
    jle .Lelse_wthr_ramp_value_29
    mov r9, rdi
    sub r9, r8
    cmp r9, rsi
    jge .Lelse_wthr_ramp_value_30
    mov rax, rsi
    jmp .Lret_wthr_ramp_value_25
.Lelse_wthr_ramp_value_30:
    mov rax, r9
    jmp .Lret_wthr_ramp_value_25
.Lelse_wthr_ramp_value_29:
    mov rax, rdi
.Lret_wthr_ramp_value_25:
    ret

    .globl wthr_rain_level
    .type wthr_rain_level, @function
wthr_rain_level:
    cmp rdi, 0
    jne .Lelse_wthr_rain_level_32
    xor eax, eax
    jmp .Lret_wthr_rain_level_31
.Lelse_wthr_rain_level_32:
    mov r8, rsi
    cmp r8, 0
    jge .Lelse_wthr_rain_level_33
    xor r8d, r8d
.Lelse_wthr_rain_level_33:
    cmp r8, 100
    jle .Lelse_wthr_rain_level_34
    mov r8, 100
.Lelse_wthr_rain_level_34:
    mov rax, r8
.Lret_wthr_rain_level_31:
    ret

    .globl wthr_thunder_severity
    .type wthr_thunder_severity, @function
wthr_thunder_severity:
    cmp rdi, 2
    je .Lelse_wthr_thunder_severity_36
    xor eax, eax
    jmp .Lret_wthr_thunder_severity_35
.Lelse_wthr_thunder_severity_36:
    mov r8, rsi
    cmp r8, 0
    jge .Lelse_wthr_thunder_severity_37
    xor r8d, r8d
.Lelse_wthr_thunder_severity_37:
    cmp r8, 100
    jle .Lelse_wthr_thunder_severity_38
    mov r8, 100
.Lelse_wthr_thunder_severity_38:
    mov rax, r8
.Lret_wthr_thunder_severity_35:
    ret

    .globl wthr_sky_darken
    .type wthr_sky_darken, @function
wthr_sky_darken:
    cmp rdi, 0
    jne .Lelse_wthr_sky_darken_40
    xor eax, eax
    jmp .Lret_wthr_sky_darken_39
.Lelse_wthr_sky_darken_40:
    cmp rsi, 0
    jge .Lelse_wthr_sky_darken_41
    xor r8d, r8d
    jmp .Lendif_wthr_sky_darken_42
.Lelse_wthr_sky_darken_41:
    cmp rsi, 100
    jle .Lelse_wthr_sky_darken_43
    mov r8, 100
    jmp .Lendif_wthr_sky_darken_44
.Lelse_wthr_sky_darken_43:
    mov r8, rsi
.Lendif_wthr_sky_darken_44:
.Lendif_wthr_sky_darken_42:
    cmp rdi, 1
    jne .Lelse_wthr_sky_darken_45
    mov rax, r8
    mov r10, 2
    cqo
    idiv r10
    jmp .Lret_wthr_sky_darken_39
.Lelse_wthr_sky_darken_45:
    mov rax, r8
.Lret_wthr_sky_darken_39:
    ret

    .globl wthr_precip_kind
    .type wthr_precip_kind, @function
wthr_precip_kind:
    cmp rsi, 0
    jne .Lelse_wthr_precip_kind_47
    xor eax, eax
    jmp .Lret_wthr_precip_kind_46
.Lelse_wthr_precip_kind_47:
    cmp rdi, 1500
    jge .Lelse_wthr_precip_kind_48
    mov rax, 2
    jmp .Lret_wthr_precip_kind_46
.Lelse_wthr_precip_kind_48:
    mov rax, 1
.Lret_wthr_precip_kind_46:
    ret

    .globl wthr_is_snowing
    .type wthr_is_snowing, @function
wthr_is_snowing:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    mov rsi, r12
    call wthr_precip_kind
    cmp rax, 2
    jne .Lelse_wthr_is_snowing_50
    mov rax, 1
    jmp .Lret_wthr_is_snowing_49
.Lelse_wthr_is_snowing_50:
    xor eax, eax
.Lret_wthr_is_snowing_49:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl wthr_biome_precip
    .type wthr_biome_precip, @function
wthr_biome_precip:
    cmp rsi, 0
    jne .Lelse_wthr_biome_precip_52
    xor eax, eax
    jmp .Lret_wthr_biome_precip_51
.Lelse_wthr_biome_precip_52:
    cmp rdi, 1500
    jge .Lelse_wthr_biome_precip_53
    mov rax, 2
    jmp .Lret_wthr_biome_precip_51
.Lelse_wthr_biome_precip_53:
    mov rax, 1
.Lret_wthr_biome_precip_51:
    ret

    .globl wthr_should_freeze_water
    .type wthr_should_freeze_water, @function
wthr_should_freeze_water:
    mov r8, rdx
    cmp rdi, 1500
    jl .Lelse_wthr_should_freeze_water_55
    xor eax, eax
    jmp .Lret_wthr_should_freeze_water_54
.Lelse_wthr_should_freeze_water_55:
    cmp rsi, 0
    jne .Lelse_wthr_should_freeze_water_56
    xor eax, eax
    jmp .Lret_wthr_should_freeze_water_54
.Lelse_wthr_should_freeze_water_56:
    cmp r8, 10
    jle .Lelse_wthr_should_freeze_water_57
    xor eax, eax
    jmp .Lret_wthr_should_freeze_water_54
.Lelse_wthr_should_freeze_water_57:
    mov rax, 1
.Lret_wthr_should_freeze_water_54:
    ret

    .globl wthr_should_melt_ice
    .type wthr_should_melt_ice, @function
wthr_should_melt_ice:
    cmp rdi, 1500
    jl .Lelse_wthr_should_melt_ice_59
    mov rax, 1
    jmp .Lret_wthr_should_melt_ice_58
.Lelse_wthr_should_melt_ice_59:
    cmp rsi, 10
    jle .Lelse_wthr_should_melt_ice_60
    mov rax, 1
    jmp .Lret_wthr_should_melt_ice_58
.Lelse_wthr_should_melt_ice_60:
    xor eax, eax
.Lret_wthr_should_melt_ice_58:
    ret

    .globl wthr_rain_extinguishes_fire
    .type wthr_rain_extinguishes_fire, @function
wthr_rain_extinguishes_fire:
    cmp rdi, 0
    jne .Lelse_wthr_rain_extinguishes_fire_62
    xor eax, eax
    jmp .Lret_wthr_rain_extinguishes_fire_61
.Lelse_wthr_rain_extinguishes_fire_62:
    cmp rsi, 0
    jne .Lelse_wthr_rain_extinguishes_fire_63
    xor eax, eax
    jmp .Lret_wthr_rain_extinguishes_fire_61
.Lelse_wthr_rain_extinguishes_fire_63:
    mov rax, 1
.Lret_wthr_rain_extinguishes_fire_61:
    ret

    .globl wthr_lightning_chance_x10000
    .type wthr_lightning_chance_x10000, @function
wthr_lightning_chance_x10000:
    push rbx
    cmp rdi, 0
    jg .Lelse_wthr_lightning_chance_x10000_65
    xor eax, eax
    jmp .Lret_wthr_lightning_chance_x10000_64
.Lelse_wthr_lightning_chance_x10000_65:
    cmp rsi, 0
    jg .Lelse_wthr_lightning_chance_x10000_66
    xor eax, eax
    jmp .Lret_wthr_lightning_chance_x10000_64
.Lelse_wthr_lightning_chance_x10000_66:
    cmp rsi, 3
    jle .Lelse_wthr_lightning_chance_x10000_67
    mov rsi, 3
.Lelse_wthr_lightning_chance_x10000_67:
    cmp rdi, 100
    jle .Lelse_wthr_lightning_chance_x10000_68
    mov rdi, 100
.Lelse_wthr_lightning_chance_x10000_68:
    mov r9, rdi
    mov rbx, rsi
    mov r11, rax
    mov r8, r9
    imul r8, rbx
    imul r8, r8, 100
    mov rax, r8
    mov r10, 3
    cqo
    idiv r10
    mov r8, rax
    mov rax, r11
    cmp r8, 10000
    jle .Lelse_wthr_lightning_chance_x10000_69
    mov rax, 10000
    jmp .Lret_wthr_lightning_chance_x10000_64
.Lelse_wthr_lightning_chance_x10000_69:
    mov rax, r8
.Lret_wthr_lightning_chance_x10000_64:
    pop rbx
    ret

    .globl wthr_lightning_strike
    .type wthr_lightning_strike, @function
wthr_lightning_strike:
    cmp rsi, 0
    jg .Lelse_wthr_lightning_strike_71
    xor eax, eax
    jmp .Lret_wthr_lightning_strike_70
.Lelse_wthr_lightning_strike_71:
    cmp rdi, 0
    jge .Lelse_wthr_lightning_strike_72
    mov rax, 1
    jmp .Lret_wthr_lightning_strike_70
.Lelse_wthr_lightning_strike_72:
    cmp rdi, 10000
    jl .Lelse_wthr_lightning_strike_73
    mov rax, 1
    jmp .Lret_wthr_lightning_strike_70
.Lelse_wthr_lightning_strike_73:
    cmp rdi, rsi
    jge .Lelse_wthr_lightning_strike_74
    mov rax, 1
    jmp .Lret_wthr_lightning_strike_70
.Lelse_wthr_lightning_strike_74:
    xor eax, eax
.Lret_wthr_lightning_strike_70:
    ret

    .globl wthr_lightning_fire_seconds
    .type wthr_lightning_fire_seconds, @function
wthr_lightning_fire_seconds:
    cmp rdi, 0
    jg .Lelse_wthr_lightning_fire_seconds_76
    xor eax, eax
    jmp .Lret_wthr_lightning_fire_seconds_75
.Lelse_wthr_lightning_fire_seconds_76:
    cmp rdi, 1
    je .Lswcase_wthr_lightning_fire_seconds_77
    cmp rdi, 2
    je .Lswcase_wthr_lightning_fire_seconds_78
    mov rax, 5
    jmp .Lret_wthr_lightning_fire_seconds_75
.Lswcase_wthr_lightning_fire_seconds_77:
    mov rax, 3
    jmp .Lret_wthr_lightning_fire_seconds_75
.Lswcase_wthr_lightning_fire_seconds_78:
    mov rax, 4
    jmp .Lret_wthr_lightning_fire_seconds_75
.Lret_wthr_lightning_fire_seconds_75:
    ret

    .globl wthr_lightning_damage
    .type wthr_lightning_damage, @function
wthr_lightning_damage:
    cmp rdi, 0
    jg .Lelse_wthr_lightning_damage_80
    xor eax, eax
    jmp .Lret_wthr_lightning_damage_79
.Lelse_wthr_lightning_damage_80:
    cmp rdi, 3
    jle .Lelse_wthr_lightning_damage_81
    mov rdi, 3
.Lelse_wthr_lightning_damage_81:
    mov rax, 5
    add rax, rdi
.Lret_wthr_lightning_damage_79:
    ret

    .globl wthr_lightning_search_radius
    .type wthr_lightning_search_radius, @function
wthr_lightning_search_radius:
    mov rax, 64
.Lret_wthr_lightning_search_radius_82:
    ret

    .globl wthr_lightning_radius
    .type wthr_lightning_radius, @function
wthr_lightning_radius:
    mov rax, 3
.Lret_wthr_lightning_radius_83:
    ret

    .globl wthr_thunder_interval_ticks
    .type wthr_thunder_interval_ticks, @function
wthr_thunder_interval_ticks:
    mov rax, 10
.Lret_wthr_thunder_interval_ticks_84:
    ret

    .globl wthr_rain_default_ticks
    .type wthr_rain_default_ticks, @function
wthr_rain_default_ticks:
    mov rax, 6000
.Lret_wthr_rain_default_ticks_85:
    ret

    .globl wthr_rain_span_ticks
    .type wthr_rain_span_ticks, @function
wthr_rain_span_ticks:
    mov rax, 6000
.Lret_wthr_rain_span_ticks_86:
    ret

    .globl wthr_thunder_span_ticks
    .type wthr_thunder_span_ticks, @function
wthr_thunder_span_ticks:
    mov rax, 12000
.Lret_wthr_thunder_span_ticks_87:
    ret

    .globl wthr_clear_default_ticks
    .type wthr_clear_default_ticks, @function
wthr_clear_default_ticks:
    mov rax, 6000
.Lret_wthr_clear_default_ticks_88:
    ret

    .globl wthr_clear_span_ticks
    .type wthr_clear_span_ticks, @function
wthr_clear_span_ticks:
    mov rax, 12000
.Lret_wthr_clear_span_ticks_89:
    ret

    .globl wthr_duration
    .type wthr_duration, @function
wthr_duration:
    mov r8, rdx
    cmp rsi, 0
    jg .Lelse_wthr_duration_91
    mov rax, rdi
    jmp .Lret_wthr_duration_90
.Lelse_wthr_duration_91:
    mov r11, rax
    mov r9, r8
    mov rax, r9
    mov r10, rsi
    cqo
    idiv r10
    mov r9, rdx
    mov rax, r11
    cmp r9, 0
    jge .Lelse_wthr_duration_92
    xor eax, eax
    sub rax, r9
    mov r9, rax
.Lelse_wthr_duration_92:
    mov rax, rdi
    add rax, r9
.Lret_wthr_duration_90:
    ret

    .globl wthr_remaining
    .type wthr_remaining, @function
wthr_remaining:
    cmp rdi, 0
    jg .Lelse_wthr_remaining_94
    xor eax, eax
    jmp .Lret_wthr_remaining_93
.Lelse_wthr_remaining_94:
    cmp rsi, 0
    jge .Lelse_wthr_remaining_95
    xor esi, esi
.Lelse_wthr_remaining_95:
    cmp rsi, rdi
    jl .Lelse_wthr_remaining_96
    xor eax, eax
    jmp .Lret_wthr_remaining_93
.Lelse_wthr_remaining_96:
    mov rax, rdi
    sub rax, rsi
.Lret_wthr_remaining_93:
    ret

    .globl wthr_should_change
    .type wthr_should_change, @function
wthr_should_change:
    cmp rdi, 0
    jg .Lelse_wthr_should_change_98
    mov rax, 1
    jmp .Lret_wthr_should_change_97
.Lelse_wthr_should_change_98:
    cmp rsi, rdi
    jl .Lelse_wthr_should_change_99
    mov rax, 1
    jmp .Lret_wthr_should_change_97
.Lelse_wthr_should_change_99:
    xor eax, eax
.Lret_wthr_should_change_97:
    ret

    .globl wthr_cloud_color
    .type wthr_cloud_color, @function
wthr_cloud_color:
    cmp rdi, 0
    je .Lswcase_wthr_cloud_color_101
    cmp rdi, 1
    je .Lswcase_wthr_cloud_color_102
    cmp rdi, 2
    je .Lswcase_wthr_cloud_color_103
    mov rax, 16777215
    jmp .Lret_wthr_cloud_color_100
.Lswcase_wthr_cloud_color_101:
    mov rax, 16777215
    jmp .Lret_wthr_cloud_color_100
.Lswcase_wthr_cloud_color_102:
    mov rax, 12566463
    jmp .Lret_wthr_cloud_color_100
.Lswcase_wthr_cloud_color_103:
    mov rax, 5263456
    jmp .Lret_wthr_cloud_color_100
.Lret_wthr_cloud_color_100:
    ret

    .globl wthr_fog_color
    .type wthr_fog_color, @function
wthr_fog_color:
    cmp rdi, 0
    je .Lswcase_wthr_fog_color_105
    cmp rdi, 1
    je .Lswcase_wthr_fog_color_106
    cmp rdi, 2
    je .Lswcase_wthr_fog_color_107
    mov rax, 12638463
    jmp .Lret_wthr_fog_color_104
.Lswcase_wthr_fog_color_105:
    mov rax, 12638463
    jmp .Lret_wthr_fog_color_104
.Lswcase_wthr_fog_color_106:
    mov rax, 10531008
    jmp .Lret_wthr_fog_color_104
.Lswcase_wthr_fog_color_107:
    mov rax, 5267568
    jmp .Lret_wthr_fog_color_104
.Lret_wthr_fog_color_104:
    ret

    .globl wthr_tint_channel
    .type wthr_tint_channel, @function
wthr_tint_channel:
    cmp rdi, 0
    jge .Lelse_wthr_tint_channel_109
    xor eax, eax
    jmp .Lret_wthr_tint_channel_108
.Lelse_wthr_tint_channel_109:
    cmp rdi, 255
    jle .Lelse_wthr_tint_channel_110
    mov rdi, 255
.Lelse_wthr_tint_channel_110:
    cmp rsi, 0
    jge .Lelse_wthr_tint_channel_111
    xor esi, esi
.Lelse_wthr_tint_channel_111:
    cmp rsi, 100
    jle .Lelse_wthr_tint_channel_112
    mov rsi, 100
.Lelse_wthr_tint_channel_112:
    mov r11, rax
    mov r8, rdi
    imul r8, rsi
    mov rax, r8
    mov r10, 100
    cqo
    idiv r10
    mov r8, rax
    mov rax, r11
    mov rax, r8
.Lret_wthr_tint_channel_108:
    ret

    .globl wthr_sky_tint
    .type wthr_sky_tint, @function
wthr_sky_tint:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    cmp r12, 0
    jne .Lelse_wthr_sky_tint_114
    mov rax, rbx
    jmp .Lret_wthr_sky_tint_113
.Lelse_wthr_sky_tint_114:
    cmp r12, 1
    jne .Lelse_wthr_sky_tint_115
    mov r13, 80
    jmp .Lendif_wthr_sky_tint_116
.Lelse_wthr_sky_tint_115:
    mov r13, 60
.Lendif_wthr_sky_tint_116:
    mov rax, r13
    push rax
    mov rdi, rbx
    sar rdi, 16
    and rdi, 255
    pop rsi
    call wthr_tint_channel
    mov r14, rax
    mov rax, r13
    push rax
    mov rdi, rbx
    sar rdi, 8
    and rdi, 255
    pop rsi
    call wthr_tint_channel
    mov r15, rax
    mov rax, r13
    push rax
    mov rdi, rbx
    and rdi, 255
    pop rsi
    call wthr_tint_channel
    mov qword ptr [rbp - 48], rax
    mov rax, r14
    shl rax, 16
    mov r10, r15
    shl r10, 8
    or rax, r10
    or rax, qword ptr [rbp - 48]
.Lret_wthr_sky_tint_113:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl wthr_cloud_height
    .type wthr_cloud_height, @function
wthr_cloud_height:
    cmp rdi, 0
    je .Lswcase_wthr_cloud_height_118
    cmp rdi, 1
    je .Lswcase_wthr_cloud_height_119
    cmp rdi, 2
    je .Lswcase_wthr_cloud_height_120
    mov rax, 192
    jmp .Lret_wthr_cloud_height_117
.Lswcase_wthr_cloud_height_118:
    mov rax, 192
    jmp .Lret_wthr_cloud_height_117
.Lswcase_wthr_cloud_height_119:
    mov rax, 160
    jmp .Lret_wthr_cloud_height_117
.Lswcase_wthr_cloud_height_120:
    mov rax, 128
    jmp .Lret_wthr_cloud_height_117
.Lret_wthr_cloud_height_117:
    ret

    .globl wthr_rain_particles
    .type wthr_rain_particles, @function
wthr_rain_particles:
    mov r8, rdx
    cmp rsi, 0
    jg .Lelse_wthr_rain_particles_122
    xor eax, eax
    jmp .Lret_wthr_rain_particles_121
.Lelse_wthr_rain_particles_122:
    cmp r8, 0
    jg .Lelse_wthr_rain_particles_123
    xor eax, eax
    jmp .Lret_wthr_rain_particles_121
.Lelse_wthr_rain_particles_123:
    cmp rdi, 0
    jg .Lelse_wthr_rain_particles_124
    xor eax, eax
    jmp .Lret_wthr_rain_particles_121
.Lelse_wthr_rain_particles_124:
    mov r9, rdi
    cmp r9, 100
    jle .Lelse_wthr_rain_particles_125
    mov r9, 100
.Lelse_wthr_rain_particles_125:
    mov rax, rsi
    imul rax, r8
    imul rax, r9
    mov r10, 10000
    cqo
    idiv r10
.Lret_wthr_rain_particles_121:
    ret

    .globl wthr_rain_volume_pct
    .type wthr_rain_volume_pct, @function
wthr_rain_volume_pct:
    cmp rdi, 0
    jg .Lelse_wthr_rain_volume_pct_127
    xor eax, eax
    jmp .Lret_wthr_rain_volume_pct_126
.Lelse_wthr_rain_volume_pct_127:
    cmp rdi, 100
    jle .Lelse_wthr_rain_volume_pct_128
    mov rax, 100
    jmp .Lret_wthr_rain_volume_pct_126
.Lelse_wthr_rain_volume_pct_128:
    mov rax, rdi
.Lret_wthr_rain_volume_pct_126:
    ret

    .globl wthr_thunder_sound_delay
    .type wthr_thunder_sound_delay, @function
wthr_thunder_sound_delay:
    cmp rdi, 0
    jg .Lelse_wthr_thunder_sound_delay_130
    xor eax, eax
    jmp .Lret_wthr_thunder_sound_delay_129
.Lelse_wthr_thunder_sound_delay_130:
    mov rax, rdi
    mov r10, 17
    cqo
    idiv r10
.Lret_wthr_thunder_sound_delay_129:
    ret

    .globl wthr_temperature_at_height
    .type wthr_temperature_at_height, @function
wthr_temperature_at_height:
    cmp rsi, 64
    jg .Lelse_wthr_temperature_at_height_132
    mov rax, rdi
    jmp .Lret_wthr_temperature_at_height_131
.Lelse_wthr_temperature_at_height_132:
    mov r8, rsi
    sub r8, 64
    mov rax, rdi
    mov r10, r8
    imul r10, r10, 3
    sub rax, r10
.Lret_wthr_temperature_at_height_131:
    ret

    .globl wthr_wind_strength
    .type wthr_wind_strength, @function
wthr_wind_strength:
    cmp rdi, 0
    jne .Lelse_wthr_wind_strength_134
    xor eax, eax
    jmp .Lret_wthr_wind_strength_133
.Lelse_wthr_wind_strength_134:
    cmp rsi, 0
    jg .Lelse_wthr_wind_strength_135
    xor eax, eax
    jmp .Lret_wthr_wind_strength_133
.Lelse_wthr_wind_strength_135:
    cmp rdi, 1
    jne .Lelse_wthr_wind_strength_136
    mov rax, rsi
    mov r10, 4
    cqo
    idiv r10
    jmp .Lret_wthr_wind_strength_133
.Lelse_wthr_wind_strength_136:
    mov rax, rsi
    mov r10, 2
    cqo
    idiv r10
.Lret_wthr_wind_strength_133:
    ret

    .globl wthr_cloud_speed
    .type wthr_cloud_speed, @function
wthr_cloud_speed:
    cmp rdi, 0
    je .Lswcase_wthr_cloud_speed_138
    cmp rdi, 1
    je .Lswcase_wthr_cloud_speed_139
    cmp rdi, 2
    je .Lswcase_wthr_cloud_speed_140
    mov rax, 1
    jmp .Lret_wthr_cloud_speed_137
.Lswcase_wthr_cloud_speed_138:
    mov rax, 1
    jmp .Lret_wthr_cloud_speed_137
.Lswcase_wthr_cloud_speed_139:
    mov rax, 2
    jmp .Lret_wthr_cloud_speed_137
.Lswcase_wthr_cloud_speed_140:
    mov rax, 3
    jmp .Lret_wthr_cloud_speed_137
.Lret_wthr_cloud_speed_137:
    ret

    .globl wthr_snow_accumulate
    .type wthr_snow_accumulate, @function
wthr_snow_accumulate:
    mov r8, rdx
    mov r9, rcx
    cmp rdi, 1500
    jl .Lelse_wthr_snow_accumulate_142
    xor eax, eax
    jmp .Lret_wthr_snow_accumulate_141
.Lelse_wthr_snow_accumulate_142:
    cmp rsi, 0
    jne .Lelse_wthr_snow_accumulate_143
    xor eax, eax
    jmp .Lret_wthr_snow_accumulate_141
.Lelse_wthr_snow_accumulate_143:
    cmp r9, 0
    jne .Lelse_wthr_snow_accumulate_144
    xor eax, eax
    jmp .Lret_wthr_snow_accumulate_141
.Lelse_wthr_snow_accumulate_144:
    cmp r8, 10
    jle .Lelse_wthr_snow_accumulate_145
    xor eax, eax
    jmp .Lret_wthr_snow_accumulate_141
.Lelse_wthr_snow_accumulate_145:
    mov rax, 1
.Lret_wthr_snow_accumulate_141:
    ret

    .globl wthr_desert_no_rain
    .type wthr_desert_no_rain, @function
wthr_desert_no_rain:
    cmp rdi, 0
    jne .Lelse_wthr_desert_no_rain_147
    mov rax, 1
    jmp .Lret_wthr_desert_no_rain_146
.Lelse_wthr_desert_no_rain_147:
    xor eax, eax
.Lret_wthr_desert_no_rain_146:
    ret

    .globl wthr_lightning_fire_survives
    .type wthr_lightning_fire_survives, @function
wthr_lightning_fire_survives:
    cmp rdi, 0
    je .Lswcase_wthr_lightning_fire_survives_149
    cmp rdi, 2
    je .Lswcase_wthr_lightning_fire_survives_150
    xor eax, eax
    jmp .Lret_wthr_lightning_fire_survives_148
.Lswcase_wthr_lightning_fire_survives_149:
    mov rax, 1
    jmp .Lret_wthr_lightning_fire_survives_148
.Lswcase_wthr_lightning_fire_survives_150:
    xor eax, eax
    jmp .Lret_wthr_lightning_fire_survives_148
.Lret_wthr_lightning_fire_survives_148:
    ret

    .globl wthr_lightning_applicable
    .type wthr_lightning_applicable, @function
wthr_lightning_applicable:
    cmp rdi, 2
    je .Lelse_wthr_lightning_applicable_152
    xor eax, eax
    jmp .Lret_wthr_lightning_applicable_151
.Lelse_wthr_lightning_applicable_152:
    cmp rsi, 0
    jg .Lelse_wthr_lightning_applicable_153
    xor eax, eax
    jmp .Lret_wthr_lightning_applicable_151
.Lelse_wthr_lightning_applicable_153:
    mov rax, 1
.Lret_wthr_lightning_applicable_151:
    ret

    .globl wthr_clear_progress
    .type wthr_clear_progress, @function
wthr_clear_progress:
    cmp rdi, 0
    je .Lelse_wthr_clear_progress_155
    xor eax, eax
    jmp .Lret_wthr_clear_progress_154
.Lelse_wthr_clear_progress_155:
    cmp rsi, 0
    jg .Lelse_wthr_clear_progress_156
    mov rax, 100
    jmp .Lret_wthr_clear_progress_154
.Lelse_wthr_clear_progress_156:
    xor eax, eax
.Lret_wthr_clear_progress_154:
    ret

    .globl wthr_state_name_code
    .type wthr_state_name_code, @function
wthr_state_name_code:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call wthr_valid_state
    cmp rax, 0
    jne .Lelse_wthr_state_name_code_158
    mov rax, -1
    jmp .Lret_wthr_state_name_code_157
.Lelse_wthr_state_name_code_158:
    mov rax, rbx
.Lret_wthr_state_name_code_157:
    pop rbx
    ret

    .globl wthr_intensity_step
    .type wthr_intensity_step, @function
wthr_intensity_step:
    cmp rdi, 0
    je .Lswcase_wthr_intensity_step_160
    cmp rdi, 1
    je .Lswcase_wthr_intensity_step_161
    cmp rdi, 2
    je .Lswcase_wthr_intensity_step_162
    xor eax, eax
    jmp .Lret_wthr_intensity_step_159
.Lswcase_wthr_intensity_step_160:
    mov rax, 1
    jmp .Lret_wthr_intensity_step_159
.Lswcase_wthr_intensity_step_161:
    mov rax, 2
    jmp .Lret_wthr_intensity_step_159
.Lswcase_wthr_intensity_step_162:
    mov rax, 4
    jmp .Lret_wthr_intensity_step_159
.Lret_wthr_intensity_step_159:
    ret

    .globl wthr_lightning_area_count
    .type wthr_lightning_area_count, @function
wthr_lightning_area_count:
    cmp rdi, 0
    jg .Lelse_wthr_lightning_area_count_164
    xor eax, eax
    jmp .Lret_wthr_lightning_area_count_163
.Lelse_wthr_lightning_area_count_164:
    cmp rsi, 0
    jg .Lelse_wthr_lightning_area_count_165
    xor eax, eax
    jmp .Lret_wthr_lightning_area_count_163
.Lelse_wthr_lightning_area_count_165:
    cmp rdi, 100
    jle .Lelse_wthr_lightning_area_count_166
    mov rdi, 100
.Lelse_wthr_lightning_area_count_166:
    mov r8, rdi
    mov r9, rsi
    mov rax, r8
    imul rax, r9
    mov r10, 100
    cqo
    idiv r10
.Lret_wthr_lightning_area_count_163:
    ret

    .globl wthr_combined_light_level
    .type wthr_combined_light_level, @function
wthr_combined_light_level:
    cmp rdi, 0
    jge .Lelse_wthr_combined_light_level_168
    xor r8d, r8d
    jmp .Lendif_wthr_combined_light_level_169
.Lelse_wthr_combined_light_level_168:
    cmp rdi, 15
    jle .Lelse_wthr_combined_light_level_170
    mov r8, 15
    jmp .Lendif_wthr_combined_light_level_171
.Lelse_wthr_combined_light_level_170:
    mov r8, rdi
.Lendif_wthr_combined_light_level_171:
.Lendif_wthr_combined_light_level_169:
    cmp rsi, 0
    jge .Lelse_wthr_combined_light_level_172
    xor r9d, r9d
    jmp .Lendif_wthr_combined_light_level_173
.Lelse_wthr_combined_light_level_172:
    cmp rsi, 15
    jle .Lelse_wthr_combined_light_level_174
    mov r9, 15
    jmp .Lendif_wthr_combined_light_level_175
.Lelse_wthr_combined_light_level_174:
    mov r9, rsi
.Lendif_wthr_combined_light_level_175:
.Lendif_wthr_combined_light_level_173:
    cmp r8, r9
    jle .Lelse_wthr_combined_light_level_176
    mov rax, r8
    jmp .Lret_wthr_combined_light_level_167
.Lelse_wthr_combined_light_level_176:
    mov rax, r9
.Lret_wthr_combined_light_level_167:
    ret

    .globl wthr_freeze_check
    .type wthr_freeze_check, @function
wthr_freeze_check:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov r14, rcx
    mov rdi, r13
    mov rsi, r14
    call wthr_combined_light_level
    mov r15, rax
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r15
    call wthr_should_freeze_water
.Lret_wthr_freeze_check_177:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl wthr_precip_accumulates
    .type wthr_precip_accumulates, @function
wthr_precip_accumulates:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov rdi, rbx
    mov rsi, r13
    call wthr_biome_precip
    mov r14, rax
    cmp r14, 0
    jne .Lelse_wthr_precip_accumulates_179
    xor eax, eax
    jmp .Lret_wthr_precip_accumulates_178
.Lelse_wthr_precip_accumulates_179:
    cmp r12, 0
    jne .Lelse_wthr_precip_accumulates_180
    xor eax, eax
    jmp .Lret_wthr_precip_accumulates_178
.Lelse_wthr_precip_accumulates_180:
    mov rax, 1
.Lret_wthr_precip_accumulates_178:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl wthr_snow_line_blocks
    .type wthr_snow_line_blocks, @function
wthr_snow_line_blocks:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov rdi, rbx
    mov rsi, r12
    call wthr_temperature_at_height
    mov r14, rax
    cmp r14, r13
    jge .Lelse_wthr_snow_line_blocks_182
    mov rax, 1
    jmp .Lret_wthr_snow_line_blocks_181
.Lelse_wthr_snow_line_blocks_182:
    xor eax, eax
.Lret_wthr_snow_line_blocks_181:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl wthr_tick_toward
    .type wthr_tick_toward, @function
wthr_tick_toward:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov qword ptr [rbp - 48], rcx
    mov r14, r8
    mov rdi, r12
    mov rsi, qword ptr [rbp - 48]
    mov rdx, r14
    call wthr_ramp_value
    mov r15, rax
    cmp rbx, r13
    je .Lelse_wthr_tick_toward_184
    mov rax, r14
    jmp .Lret_wthr_tick_toward_183
.Lelse_wthr_tick_toward_184:
    mov rax, r15
.Lret_wthr_tick_toward_183:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl wthr_is_clear
    .type wthr_is_clear, @function
wthr_is_clear:
    cmp rdi, 0
    jne .Lelse_wthr_is_clear_186
    mov rax, 1
    jmp .Lret_wthr_is_clear_185
.Lelse_wthr_is_clear_186:
    cmp rsi, 0
    jg .Lelse_wthr_is_clear_187
    mov rax, 1
    jmp .Lret_wthr_is_clear_185
.Lelse_wthr_is_clear_187:
    xor eax, eax
.Lret_wthr_is_clear_185:
    ret

    .globl wthr_thunder_high
    .type wthr_thunder_high, @function
wthr_thunder_high:
    cmp rdi, 2
    je .Lelse_wthr_thunder_high_189
    xor eax, eax
    jmp .Lret_wthr_thunder_high_188
.Lelse_wthr_thunder_high_189:
    cmp rsi, 50
    jl .Lelse_wthr_thunder_high_190
    mov rax, 1
    jmp .Lret_wthr_thunder_high_188
.Lelse_wthr_thunder_high_190:
    xor eax, eax
.Lret_wthr_thunder_high_188:
    ret

    .globl wthr_weather_priority
    .type wthr_weather_priority, @function
wthr_weather_priority:
    cmp rdi, 0
    je .Lswcase_wthr_weather_priority_192
    cmp rdi, 1
    je .Lswcase_wthr_weather_priority_193
    cmp rdi, 2
    je .Lswcase_wthr_weather_priority_194
    mov rax, -1
    jmp .Lret_wthr_weather_priority_191
.Lswcase_wthr_weather_priority_192:
    xor eax, eax
    jmp .Lret_wthr_weather_priority_191
.Lswcase_wthr_weather_priority_193:
    mov rax, 1
    jmp .Lret_wthr_weather_priority_191
.Lswcase_wthr_weather_priority_194:
    mov rax, 2
    jmp .Lret_wthr_weather_priority_191
.Lret_wthr_weather_priority_191:
    ret

.section .note.GNU-stack,"",@progbits
