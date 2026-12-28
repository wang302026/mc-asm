.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl bio_is_ocean
    .type bio_is_ocean, @function
bio_is_ocean:
    cmp rdi, 47
    jae .Lout_bio_is_ocean
    lea rdx, [rip + .Ltbl_bio_is_ocean]
    movzx eax, byte ptr [rdx + rdi]
    ret
.Lout_bio_is_ocean:
    xor eax, eax
    ret

    .globl bio_is_nether
    .type bio_is_nether, @function
bio_is_nether:
    lea rax, [rdi - 40]
    cmp rax, 5
    jae .Lout_bio_is_nether
    lea rdx, [rip + .Ltbl_bio_is_nether]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_bio_is_nether:
    xor eax, eax
    ret

    .globl bio_is_end
    .type bio_is_end, @function
bio_is_end:
    cmp rdi, 45
    je .Lswcase_bio_is_end_4
    cmp rdi, 47
    je .Lswcase_bio_is_end_4
    cmp rdi, 48
    je .Lswcase_bio_is_end_4
    xor eax, eax
    jmp .Lret_bio_is_end_3
.Lswcase_bio_is_end_4:
    mov rax, 1
    jmp .Lret_bio_is_end_3
.Lret_bio_is_end_3:
    ret

    .globl bio_temperature
    .type bio_temperature, @function
bio_temperature:
    push rbx
    mov rbx, rdi
    cmp rbx, 1
    jne .Lelse_bio_temperature_6
    mov rax, 2000
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_6:
    cmp rbx, 2
    jne .Lelse_bio_temperature_7
    mov rax, 500
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_7:
    cmp rbx, 4
    jne .Lelse_bio_temperature_8
    mov rax, 800
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_8:
    cmp rbx, 5
    jne .Lelse_bio_temperature_9
    mov rax, 250
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_9:
    cmp rbx, 3
    jne .Lelse_bio_temperature_10
    xor eax, eax
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_10:
    cmp rbx, 10
    jne .Lelse_bio_temperature_11
    mov rax, -500
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_11:
    cmp rbx, 11
    jne .Lelse_bio_temperature_12
    mov rax, 500
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_12:
    cmp rbx, 12
    jne .Lelse_bio_temperature_13
    mov rax, 700
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_13:
    cmp rbx, 13
    jne .Lelse_bio_temperature_14
    mov rax, 800
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_14:
    cmp rbx, 14
    jne .Lelse_bio_temperature_15
    mov rax, 300
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_15:
    cmp rbx, 15
    jne .Lelse_bio_temperature_16
    mov rax, -300
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_16:
    cmp rbx, 16
    jne .Lelse_bio_temperature_17
    mov rax, -700
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_17:
    cmp rbx, 17
    jne .Lelse_bio_temperature_18
    mov rax, 2000
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_18:
    cmp rbx, 18
    jne .Lelse_bio_temperature_19
    mov rax, 800
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_19:
    cmp rbx, 19
    jne .Lelse_bio_temperature_20
    mov rax, -200
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_20:
    cmp rbx, 20
    jne .Lelse_bio_temperature_21
    mov rax, 900
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_21:
    cmp rbx, 21
    jne .Lelse_bio_temperature_22
    mov rax, 200
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_22:
    cmp rbx, 22
    jne .Lelse_bio_temperature_23
    mov rax, 700
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_23:
    cmp rbx, 23
    jne .Lelse_bio_temperature_24
    mov rax, 650
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_24:
    cmp rbx, 27
    jne .Lelse_bio_temperature_25
    mov rax, 700
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_25:
    cmp rbx, 28
    jne .Lelse_bio_temperature_26
    mov rax, -100
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_26:
    cmp rbx, 29
    jne .Lelse_bio_temperature_27
    mov rax, 1000
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_27:
    cmp rbx, 30
    jne .Lelse_bio_temperature_28
    mov rax, -500
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_28:
    cmp rbx, 31
    jne .Lelse_bio_temperature_29
    mov rax, 1000
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_29:
    cmp rbx, 32
    jne .Lelse_bio_temperature_30
    mov rax, 600
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_30:
    cmp rbx, 33
    jne .Lelse_bio_temperature_31
    mov rax, 500
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_31:
    cmp rbx, 34
    jne .Lelse_bio_temperature_32
    mov rax, 800
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_32:
    cmp rbx, 35
    jne .Lelse_bio_temperature_33
    mov rax, -800
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_33:
    cmp rbx, 36
    jne .Lelse_bio_temperature_34
    mov rax, 500
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_34:
    cmp rbx, 37
    jne .Lelse_bio_temperature_35
    mov rax, 500
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_35:
    cmp rbx, 38
    jne .Lelse_bio_temperature_36
    mov rax, 1200
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_36:
    cmp rbx, 39
    jne .Lelse_bio_temperature_37
    mov rax, 1200
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_37:
    mov rdi, rbx
    call bio_is_nether
    cmp rax, 0
    je .Lelse_bio_temperature_38
    mov rax, 8000
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_38:
    mov rdi, rbx
    call bio_is_end
    cmp rax, 0
    je .Lelse_bio_temperature_39
    mov rax, 500
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_39:
    mov rdi, rbx
    call bio_is_ocean
    cmp rax, 0
    je .Lelse_bio_temperature_40
    mov rax, 500
    jmp .Lret_bio_temperature_5
.Lelse_bio_temperature_40:
    mov rax, 800
.Lret_bio_temperature_5:
    pop rbx
    ret

    .globl bio_rainfall
    .type bio_rainfall, @function
bio_rainfall:
    push rbx
    mov rbx, rdi
    cmp rbx, 1
    jne .Lelse_bio_rainfall_42
    xor eax, eax
    jmp .Lret_bio_rainfall_41
.Lelse_bio_rainfall_42:
    cmp rbx, 17
    jne .Lelse_bio_rainfall_43
    xor eax, eax
    jmp .Lret_bio_rainfall_41
.Lelse_bio_rainfall_43:
    cmp rbx, 2
    jne .Lelse_bio_rainfall_44
    mov rax, 700
    jmp .Lret_bio_rainfall_41
.Lelse_bio_rainfall_44:
    cmp rbx, 3
    jne .Lelse_bio_rainfall_45
    mov rax, 500
    jmp .Lret_bio_rainfall_41
.Lelse_bio_rainfall_45:
    cmp rbx, 4
    jne .Lelse_bio_rainfall_46
    mov rax, 400
    jmp .Lret_bio_rainfall_41
.Lelse_bio_rainfall_46:
    cmp rbx, 5
    jne .Lelse_bio_rainfall_47
    mov rax, 800
    jmp .Lret_bio_rainfall_41
.Lelse_bio_rainfall_47:
    cmp rbx, 0
    jne .Lelse_bio_rainfall_48
    mov rax, 500
    jmp .Lret_bio_rainfall_41
.Lelse_bio_rainfall_48:
    cmp rbx, 32
    jne .Lelse_bio_rainfall_49
    mov rax, 500
    jmp .Lret_bio_rainfall_41
.Lelse_bio_rainfall_49:
    cmp rbx, 34
    jne .Lelse_bio_rainfall_50
    mov rax, 500
    jmp .Lret_bio_rainfall_41
.Lelse_bio_rainfall_50:
    cmp rbx, 35
    jne .Lelse_bio_rainfall_51
    mov rax, 100
    jmp .Lret_bio_rainfall_41
.Lelse_bio_rainfall_51:
    cmp rbx, 36
    jne .Lelse_bio_rainfall_52
    mov rax, 900
    jmp .Lret_bio_rainfall_41
.Lelse_bio_rainfall_52:
    cmp rbx, 37
    jne .Lelse_bio_rainfall_53
    mov rax, 600
    jmp .Lret_bio_rainfall_41
.Lelse_bio_rainfall_53:
    cmp rbx, 38
    jne .Lelse_bio_rainfall_54
    mov rax, 100
    jmp .Lret_bio_rainfall_41
.Lelse_bio_rainfall_54:
    cmp rbx, 39
    jne .Lelse_bio_rainfall_55
    mov rax, 200
    jmp .Lret_bio_rainfall_41
.Lelse_bio_rainfall_55:
    mov rdi, rbx
    call bio_is_nether
    cmp rax, 0
    je .Lelse_bio_rainfall_56
    xor eax, eax
    jmp .Lret_bio_rainfall_41
.Lelse_bio_rainfall_56:
    mov rdi, rbx
    call bio_is_end
    cmp rax, 0
    je .Lelse_bio_rainfall_57
    xor eax, eax
    jmp .Lret_bio_rainfall_41
.Lelse_bio_rainfall_57:
    mov rax, 500
.Lret_bio_rainfall_41:
    pop rbx
    ret

    .globl bio_select
    .type bio_select, @function
bio_select:
    push rbx
    mov r8, rdx
    mov r9, rcx
    cmp r8, 2000
    jle .Lelse_bio_select_59
    cmp rdi, -2000
    jge .Lelse_bio_select_60
    xor eax, eax
    jmp .Lret_bio_select_58
.Lelse_bio_select_60:
    mov rax, 24
    jmp .Lret_bio_select_58
.Lelse_bio_select_59:
    cmp rdi, -4500
    jge .Lelse_bio_select_61
    cmp r8, 500
    jle .Lelse_bio_select_62
    mov rax, 10
    jmp .Lret_bio_select_58
.Lelse_bio_select_62:
    xor eax, eax
    jmp .Lret_bio_select_58
.Lelse_bio_select_61:
    cmp rdi, -2000
    jge .Lelse_bio_select_63
    cmp r8, 300
    jle .Lelse_bio_select_64
    mov rax, 10
    jmp .Lret_bio_select_58
.Lelse_bio_select_64:
    mov rax, 2
    jmp .Lret_bio_select_58
.Lelse_bio_select_63:
    cmp rdi, -1000
    jge .Lelse_bio_select_65
    mov rax, 3
    jmp .Lret_bio_select_58
.Lelse_bio_select_65:
    cmp rdi, 5500
    jle .Lelse_bio_select_66
    cmp rsi, -2000
    jge .Lelse_bio_select_67
    mov rax, 5
    jmp .Lret_bio_select_58
.Lelse_bio_select_67:
    mov rax, 4
    jmp .Lret_bio_select_58
.Lelse_bio_select_66:
    cmp rdi, 3000
    jle .Lelse_bio_select_68
    cmp rsi, 0
    jge .Lelse_bio_select_69
    mov rax, 12
    jmp .Lret_bio_select_58
.Lelse_bio_select_69:
    cmp rsi, 3000
    jle .Lelse_bio_select_70
    mov rax, 13
    jmp .Lret_bio_select_58
.Lelse_bio_select_70:
    mov rax, 27
    jmp .Lret_bio_select_58
.Lelse_bio_select_68:
    mov rbx, r9
    cmp rbx, 0
    jge .Lelse_bio_select_71
    neg rbx
.Lelse_bio_select_71:
    cmp rsi, 4000
    jle .Lelse_bio_select_72
    cmp rbx, 4500
    jle .Lelse_bio_select_73
    mov rax, 17
    jmp .Lret_bio_select_58
.Lelse_bio_select_73:
    cmp rbx, 2500
    jle .Lelse_bio_select_74
    mov rax, 18
    jmp .Lret_bio_select_58
.Lelse_bio_select_74:
    mov rax, 19
    jmp .Lret_bio_select_58
.Lelse_bio_select_72:
    cmp rsi, -3500
    jge .Lelse_bio_select_75
    cmp rbx, 4000
    jle .Lelse_bio_select_76
    mov rax, 14
    jmp .Lret_bio_select_58
.Lelse_bio_select_76:
    mov rax, 5
    jmp .Lret_bio_select_58
.Lelse_bio_select_75:
    cmp rbx, 4200
    jle .Lelse_bio_select_77
    cmp r8, 700
    jle .Lelse_bio_select_78
    mov rax, 28
    jmp .Lret_bio_select_58
.Lelse_bio_select_78:
    mov rax, 29
    jmp .Lret_bio_select_58
.Lelse_bio_select_77:
    cmp rbx, 2800
    jle .Lelse_bio_select_79
    mov rax, 20
    jmp .Lret_bio_select_58
.Lelse_bio_select_79:
    cmp rbx, 1500
    jle .Lelse_bio_select_80
    mov rax, 21
    jmp .Lret_bio_select_58
.Lelse_bio_select_80:
    mov rax, 22
.Lret_bio_select_58:
    pop rbx
    ret

    .globl bio_temp_at
    .type bio_temp_at, @function
bio_temp_at:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call bio_temperature
    mov r13, rax
    cmp r12, 80
    jle .Lelse_bio_temp_at_82
    mov rax, r13
    mov r10, r12
    sub r10, 80
    imul r10, r10, 18
    sub rax, r10
    mov r13, rax
.Lelse_bio_temp_at_82:
    cmp r12, 0
    jge .Lelse_bio_temp_at_83
    mov rax, r13
    mov r10, r12
    imul r10, r10, 3
    add rax, r10
    mov r13, rax
.Lelse_bio_temp_at_83:
    mov rax, r13
.Lret_bio_temp_at_81:
    pop r13
    pop r12
    pop rbx
    ret

    .globl bio_precipitation
    .type bio_precipitation, @function
bio_precipitation:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov rdi, rbx
    call bio_is_nether
    cmp rax, 0
    je .Lelse_bio_precipitation_85
    xor eax, eax
    jmp .Lret_bio_precipitation_84
.Lelse_bio_precipitation_85:
    mov rdi, rbx
    call bio_is_end
    cmp rax, 0
    je .Lelse_bio_precipitation_86
    xor eax, eax
    jmp .Lret_bio_precipitation_84
.Lelse_bio_precipitation_86:
    cmp rbx, 1
    jne .Lelse_bio_precipitation_87
    xor eax, eax
    jmp .Lret_bio_precipitation_84
.Lelse_bio_precipitation_87:
    cmp rbx, 17
    jne .Lelse_bio_precipitation_88
    xor eax, eax
    jmp .Lret_bio_precipitation_84
.Lelse_bio_precipitation_88:
    cmp rbx, 38
    jne .Lelse_bio_precipitation_89
    xor eax, eax
    jmp .Lret_bio_precipitation_84
.Lelse_bio_precipitation_89:
    cmp rbx, 39
    jne .Lelse_bio_precipitation_90
    xor eax, eax
    jmp .Lret_bio_precipitation_84
.Lelse_bio_precipitation_90:
    mov rdi, rbx
    call bio_rainfall
    mov r14, rax
    cmp r14, 0
    jg .Lelse_bio_precipitation_91
    xor eax, eax
    jmp .Lret_bio_precipitation_84
.Lelse_bio_precipitation_91:
    mov rax, r12
    mov rcx, rax
    mov r10, r13
    sub r10, 64
    mov rax, r10
    mov r11, 30
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    sub rax, r10
    mov r12, rax
    cmp r12, 1500
    jle .Lelse_bio_precipitation_92
    xor eax, eax
    jmp .Lret_bio_precipitation_84
.Lelse_bio_precipitation_92:
    cmp r12, 150
    jge .Lelse_bio_precipitation_93
    mov rax, 2
    jmp .Lret_bio_precipitation_84
.Lelse_bio_precipitation_93:
    mov rax, 1
.Lret_bio_precipitation_84:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl bio_water_freeze
    .type bio_water_freeze, @function
bio_water_freeze:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    call bio_precipitation
    cmp rax, 2
    jne .Lelse_bio_water_freeze_95
    mov rax, 1
    jmp .Lret_bio_water_freeze_94
.Lelse_bio_water_freeze_95:
    cmp r12, 0
    jge .Lelse_bio_water_freeze_96
    mov rax, 1
    jmp .Lret_bio_water_freeze_94
.Lelse_bio_water_freeze_96:
    xor eax, eax
.Lret_bio_water_freeze_94:
    pop r13
    pop r12
    pop rbx
    ret

    .globl bio_grass_color
    .type bio_grass_color, @function
bio_grass_color:
    push rbx
    mov rbx, rdi
    cmp rbx, 1
    jne .Lelse_bio_grass_color_98
    mov rax, 12564309
    jmp .Lret_bio_grass_color_97
.Lelse_bio_grass_color_98:
    cmp rbx, 2
    jne .Lelse_bio_grass_color_99
    mov rax, 9353585
    jmp .Lret_bio_grass_color_97
.Lelse_bio_grass_color_99:
    cmp rbx, 3
    jne .Lelse_bio_grass_color_100
    mov rax, 9353585
    jmp .Lret_bio_grass_color_97
.Lelse_bio_grass_color_100:
    cmp rbx, 5
    jne .Lelse_bio_grass_color_101
    mov rax, 8828803
    jmp .Lret_bio_grass_color_97
.Lelse_bio_grass_color_101:
    cmp rbx, 4
    jne .Lelse_bio_grass_color_102
    mov rax, 9551193
    jmp .Lret_bio_grass_color_97
.Lelse_bio_grass_color_102:
    cmp rbx, 10
    jne .Lelse_bio_grass_color_103
    mov rax, 8434839
    jmp .Lret_bio_grass_color_97
.Lelse_bio_grass_color_103:
    cmp rbx, 11
    jne .Lelse_bio_grass_color_104
    mov rax, 9551193
    jmp .Lret_bio_grass_color_97
.Lelse_bio_grass_color_104:
    cmp rbx, 12
    jne .Lelse_bio_grass_color_105
    mov rax, 9551193
    jmp .Lret_bio_grass_color_97
.Lelse_bio_grass_color_105:
    cmp rbx, 13
    jne .Lelse_bio_grass_color_106
    mov rax, 9551193
    jmp .Lret_bio_grass_color_97
.Lelse_bio_grass_color_106:
    cmp rbx, 14
    jne .Lelse_bio_grass_color_107
    mov rax, 9090697
    jmp .Lret_bio_grass_color_97
.Lelse_bio_grass_color_107:
    cmp rbx, 15
    jne .Lelse_bio_grass_color_108
    mov rax, 8434839
    jmp .Lret_bio_grass_color_97
.Lelse_bio_grass_color_108:
    cmp rbx, 16
    jne .Lelse_bio_grass_color_109
    mov rax, 8434839
    jmp .Lret_bio_grass_color_97
.Lelse_bio_grass_color_109:
    cmp rbx, 17
    jne .Lelse_bio_grass_color_110
    mov rax, 12564309
    jmp .Lret_bio_grass_color_97
.Lelse_bio_grass_color_110:
    cmp rbx, 29
    je .Lortrue_bio_grass_color_112
    cmp rbx, 30
    jne .Lelse_bio_grass_color_111
.Lortrue_bio_grass_color_112:
    mov rax, 7387483
    jmp .Lret_bio_grass_color_97
.Lelse_bio_grass_color_111:
    mov rdi, rbx
    call bio_is_nether
    cmp rax, 0
    je .Lelse_bio_grass_color_113
    mov rax, 12564309
    jmp .Lret_bio_grass_color_97
.Lelse_bio_grass_color_113:
    mov rdi, rbx
    call bio_is_end
    cmp rax, 0
    je .Lelse_bio_grass_color_114
    mov rax, 12564309
    jmp .Lret_bio_grass_color_97
.Lelse_bio_grass_color_114:
    mov rax, 7979098
.Lret_bio_grass_color_97:
    pop rbx
    ret

    .globl bio_foliage_color
    .type bio_foliage_color, @function
bio_foliage_color:
    push rbx
    mov rbx, rdi
    cmp rbx, 1
    jne .Lelse_bio_foliage_color_116
    mov rax, 11445290
    jmp .Lret_bio_foliage_color_115
.Lelse_bio_foliage_color_116:
    cmp rbx, 2
    jne .Lelse_bio_foliage_color_117
    mov rax, 7448397
    jmp .Lret_bio_foliage_color_115
.Lelse_bio_foliage_color_117:
    cmp rbx, 5
    jne .Lelse_bio_foliage_color_118
    mov rax, 6857828
    jmp .Lret_bio_foliage_color_115
.Lelse_bio_foliage_color_118:
    cmp rbx, 4
    jne .Lelse_bio_foliage_color_119
    mov rax, 7842607
    jmp .Lret_bio_foliage_color_115
.Lelse_bio_foliage_color_119:
    cmp rbx, 10
    jne .Lelse_bio_foliage_color_120
    mov rax, 6332795
    jmp .Lret_bio_foliage_color_115
.Lelse_bio_foliage_color_120:
    cmp rbx, 14
    jne .Lelse_bio_foliage_color_121
    mov rax, 7185259
    jmp .Lret_bio_foliage_color_115
.Lelse_bio_foliage_color_121:
    cmp rbx, 29
    je .Lortrue_bio_foliage_color_123
    cmp rbx, 30
    jne .Lelse_bio_foliage_color_122
.Lortrue_bio_foliage_color_123:
    mov rax, 3914552
    jmp .Lret_bio_foliage_color_115
.Lelse_bio_foliage_color_122:
    mov rdi, rbx
    call bio_is_nether
    cmp rax, 0
    je .Lelse_bio_foliage_color_124
    mov rax, 11445290
    jmp .Lret_bio_foliage_color_115
.Lelse_bio_foliage_color_124:
    mov rax, 7185259
.Lret_bio_foliage_color_115:
    pop rbx
    ret

    .globl bio_water_color
    .type bio_water_color, @function
bio_water_color:
    push rbx
    mov rbx, rdi
    cmp rbx, 2
    jne .Lelse_bio_water_color_126
    mov rax, 4159204
    jmp .Lret_bio_water_color_125
.Lelse_bio_water_color_126:
    cmp rbx, 3
    jne .Lelse_bio_water_color_127
    mov rax, 4159204
    jmp .Lret_bio_water_color_125
.Lelse_bio_water_color_127:
    cmp rbx, 10
    jne .Lelse_bio_water_color_128
    mov rax, 3750089
    jmp .Lret_bio_water_color_125
.Lelse_bio_water_color_128:
    cmp rbx, 12
    jne .Lelse_bio_water_color_129
    mov rax, 4159204
    jmp .Lret_bio_water_color_125
.Lelse_bio_water_color_129:
    cmp rbx, 13
    jne .Lelse_bio_water_color_130
    mov rax, 4159204
    jmp .Lret_bio_water_color_125
.Lelse_bio_water_color_130:
    cmp rbx, 14
    jne .Lelse_bio_water_color_131
    mov rax, 4159204
    jmp .Lret_bio_water_color_125
.Lelse_bio_water_color_131:
    cmp rbx, 31
    jne .Lelse_bio_water_color_132
    mov rax, 4159204
    jmp .Lret_bio_water_color_125
.Lelse_bio_water_color_132:
    cmp rbx, 32
    jne .Lelse_bio_water_color_133
    mov rax, 4159204
    jmp .Lret_bio_water_color_125
.Lelse_bio_water_color_133:
    cmp rbx, 33
    jne .Lelse_bio_water_color_134
    mov rax, 4159204
    jmp .Lret_bio_water_color_125
.Lelse_bio_water_color_134:
    cmp rbx, 34
    jne .Lelse_bio_water_color_135
    mov rax, 4159204
    jmp .Lret_bio_water_color_125
.Lelse_bio_water_color_135:
    cmp rbx, 35
    jne .Lelse_bio_water_color_136
    mov rax, 4020182
    jmp .Lret_bio_water_color_125
.Lelse_bio_water_color_136:
    cmp rbx, 37
    jne .Lelse_bio_water_color_137
    mov rax, 4159204
    jmp .Lret_bio_water_color_125
.Lelse_bio_water_color_137:
    cmp rbx, 38
    jne .Lelse_bio_water_color_138
    mov rax, 4159204
    jmp .Lret_bio_water_color_125
.Lelse_bio_water_color_138:
    cmp rbx, 39
    jne .Lelse_bio_water_color_139
    mov rax, 4159204
    jmp .Lret_bio_water_color_125
.Lelse_bio_water_color_139:
    cmp rbx, 1
    jne .Lelse_bio_water_color_140
    mov rax, 3319192
    jmp .Lret_bio_water_color_125
.Lelse_bio_water_color_140:
    cmp rbx, 0
    jne .Lelse_bio_water_color_141
    mov rax, 4159204
    jmp .Lret_bio_water_color_125
.Lelse_bio_water_color_141:
    mov rdi, rbx
    call bio_is_nether
    cmp rax, 0
    je .Lelse_bio_water_color_142
    mov rax, 9460055
    jmp .Lret_bio_water_color_125
.Lelse_bio_water_color_142:
    mov rax, 4159204
.Lret_bio_water_color_125:
    pop rbx
    ret

    .globl bio_sky_color
    .type bio_sky_color, @function
bio_sky_color:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call bio_is_nether
    cmp rax, 0
    je .Lelse_bio_sky_color_144
    mov rax, 3344392
    jmp .Lret_bio_sky_color_143
.Lelse_bio_sky_color_144:
    mov rdi, rbx
    call bio_is_end
    cmp rax, 0
    je .Lelse_bio_sky_color_145
    xor eax, eax
    jmp .Lret_bio_sky_color_143
.Lelse_bio_sky_color_145:
    cmp rbx, 31
    jae .Lswout_bio_sky_color_146
    lea rdx, [rip + .Ltbl_bio_sky_color_2]
    mov eax, dword ptr [rdx + rbx*4]
    jmp .Lret_bio_sky_color_143
.Lswout_bio_sky_color_146:
    mov rax, 7907327
    jmp .Lret_bio_sky_color_143
.Lret_bio_sky_color_143:
    pop rbx
    ret

    .globl bio_fog_color
    .type bio_fog_color, @function
bio_fog_color:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call bio_is_nether
    cmp rax, 0
    je .Lelse_bio_fog_color_148
    mov rax, 3344392
    jmp .Lret_bio_fog_color_147
.Lelse_bio_fog_color_148:
    mov rdi, rbx
    call bio_is_end
    cmp rax, 0
    je .Lelse_bio_fog_color_149
    mov rax, 10518688
    jmp .Lret_bio_fog_color_147
.Lelse_bio_fog_color_149:
    mov rdi, rbx
    mov rsi, 64
    call bio_temp_at
    mov r13, rax
    cmp r13, 0
    jge .Lelse_bio_fog_color_150
    mov rax, 12638463
    jmp .Lret_bio_fog_color_147
.Lelse_bio_fog_color_150:
    cmp rbx, 1
    jne .Lelse_bio_fog_color_151
    mov rax, 14207144
    jmp .Lret_bio_fog_color_147
.Lelse_bio_fog_color_151:
    cmp rbx, 5
    jne .Lelse_bio_fog_color_152
    mov rax, 10535136
    jmp .Lret_bio_fog_color_147
.Lelse_bio_fog_color_152:
    cmp r12, 0
    je .Lelse_bio_fog_color_153
    cmp rbx, 30
    je .Lortrue_bio_fog_color_155
    cmp rbx, 29
    jne .Lelse_bio_fog_color_154
.Lortrue_bio_fog_color_155:
    mov rax, 6978186
    jmp .Lret_bio_fog_color_147
.Lelse_bio_fog_color_154:
    mov rax, 10531008
    jmp .Lret_bio_fog_color_147
.Lelse_bio_fog_color_153:
    mov rax, 12638463
.Lret_bio_fog_color_147:
    pop r13
    pop r12
    pop rbx
    ret

    .globl bio_cloud_color
    .type bio_cloud_color, @function
bio_cloud_color:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    cmp r13, 0
    je .Lelse_bio_cloud_color_157
    mov rax, 3159100
    jmp .Lret_bio_cloud_color_156
.Lelse_bio_cloud_color_157:
    cmp r12, 0
    je .Lelse_bio_cloud_color_158
    mov rax, 7635596
    jmp .Lret_bio_cloud_color_156
.Lelse_bio_cloud_color_158:
    mov rdi, rbx
    call bio_is_end
    cmp rax, 0
    je .Lelse_bio_cloud_color_159
    xor eax, eax
    jmp .Lret_bio_cloud_color_156
.Lelse_bio_cloud_color_159:
    mov rdi, rbx
    call bio_is_nether
    cmp rax, 0
    je .Lelse_bio_cloud_color_160
    mov rax, 2625552
    jmp .Lret_bio_cloud_color_156
.Lelse_bio_cloud_color_160:
    mov rax, 16777215
.Lret_bio_cloud_color_156:
    pop r13
    pop r12
    pop rbx
    ret

    .globl bio_spawn_weight
    .type bio_spawn_weight, @function
bio_spawn_weight:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    cmp r12, 0
    jne .Lelse_bio_spawn_weight_162
    cmp rbx, 1
    jne .Lelse_bio_spawn_weight_163
    xor eax, eax
    jmp .Lret_bio_spawn_weight_161
.Lelse_bio_spawn_weight_163:
    cmp rbx, 17
    jne .Lelse_bio_spawn_weight_164
    xor eax, eax
    jmp .Lret_bio_spawn_weight_161
.Lelse_bio_spawn_weight_164:
    mov rdi, rbx
    call bio_is_ocean
    cmp rax, 0
    je .Lelse_bio_spawn_weight_165
    xor eax, eax
    jmp .Lret_bio_spawn_weight_161
.Lelse_bio_spawn_weight_165:
    mov rax, 10
    jmp .Lret_bio_spawn_weight_161
.Lelse_bio_spawn_weight_162:
    cmp r12, 1
    jne .Lelse_bio_spawn_weight_166
    mov rdi, rbx
    call bio_is_nether
    cmp rax, 0
    je .Lelse_bio_spawn_weight_167
    mov rax, 1
    jmp .Lret_bio_spawn_weight_161
.Lelse_bio_spawn_weight_167:
    mov rdi, rbx
    call bio_is_end
    cmp rax, 0
    je .Lelse_bio_spawn_weight_168
    mov rax, 1
    jmp .Lret_bio_spawn_weight_161
.Lelse_bio_spawn_weight_168:
    mov rax, 10
    jmp .Lret_bio_spawn_weight_161
.Lelse_bio_spawn_weight_166:
    cmp r12, 2
    jne .Lelse_bio_spawn_weight_169
    cmp rbx, 11
    jae .Lswout_bio_spawn_weight_170
    lea rdx, [rip + .Ltbl_bio_spawn_weight_3]
    movzx eax, byte ptr [rdx + rbx]
    jmp .Lret_bio_spawn_weight_161
.Lswout_bio_spawn_weight_170:
    mov rax, 2
    jmp .Lret_bio_spawn_weight_161
.Lelse_bio_spawn_weight_169:
    cmp r12, 3
    jne .Lelse_bio_spawn_weight_171
    mov rax, 5
    jmp .Lret_bio_spawn_weight_161
.Lelse_bio_spawn_weight_171:
    cmp r12, 4
    jne .Lelse_bio_spawn_weight_172
    cmp rbx, 0
    je .Lortrue_bio_spawn_weight_174
    cmp rbx, 2
    jne .Lelse_bio_spawn_weight_173
.Lortrue_bio_spawn_weight_174:
    mov rax, 12
    jmp .Lret_bio_spawn_weight_161
.Lelse_bio_spawn_weight_173:
    mov rdi, rbx
    call bio_is_nether
    cmp rax, 0
    je .Lelse_bio_spawn_weight_175
    xor eax, eax
    jmp .Lret_bio_spawn_weight_161
.Lelse_bio_spawn_weight_175:
    mov rax, 6
    jmp .Lret_bio_spawn_weight_161
.Lelse_bio_spawn_weight_172:
    cmp r12, 5
    jne .Lelse_bio_spawn_weight_176
    cmp rbx, 1
    je .Lortrue_bio_spawn_weight_178
    cmp rbx, 17
    jne .Lelse_bio_spawn_weight_177
.Lortrue_bio_spawn_weight_178:
    mov rax, 8
    jmp .Lret_bio_spawn_weight_161
.Lelse_bio_spawn_weight_177:
    mov rax, 3
    jmp .Lret_bio_spawn_weight_161
.Lelse_bio_spawn_weight_176:
    xor eax, eax
.Lret_bio_spawn_weight_161:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl bio_ambient_sound
    .type bio_ambient_sound, @function
bio_ambient_sound:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call bio_is_nether
    cmp rax, 0
    je .Lelse_bio_ambient_sound_180
    mov rax, 4
    jmp .Lret_bio_ambient_sound_179
.Lelse_bio_ambient_sound_180:
    mov rdi, rbx
    call bio_is_end
    cmp rax, 0
    je .Lelse_bio_ambient_sound_181
    mov rax, 5
    jmp .Lret_bio_ambient_sound_179
.Lelse_bio_ambient_sound_181:
    cmp rbx, 36
    jae .Lswout_bio_ambient_sound_182
    lea rdx, [rip + .Ltbl_bio_ambient_sound_4]
    movzx eax, byte ptr [rdx + rbx]
    jmp .Lret_bio_ambient_sound_179
.Lswout_bio_ambient_sound_182:
    xor eax, eax
    jmp .Lret_bio_ambient_sound_179
.Lret_bio_ambient_sound_179:
    pop rbx
    ret

    .globl bio_music_interval
    .type bio_music_interval, @function
bio_music_interval:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov r11, rax
    mov r13, r12
    mov rax, r13
    mov r10, 24000
    cqo
    idiv r10
    mov r13, rdx
    mov rax, r11
    cmp r13, 0
    jge .Lelse_bio_music_interval_184
    neg r13
.Lelse_bio_music_interval_184:
    mov rdi, rbx
    call bio_is_nether
    cmp rax, 0
    je .Lelse_bio_music_interval_185
    mov rax, 3000
    mov rcx, rax
    mov r10, r13
    mov rax, r10
    mov r11, 6000
    cqo
    idiv r11
    mov r10, rdx
    mov rax, rcx
    add rax, r10
    jmp .Lret_bio_music_interval_183
.Lelse_bio_music_interval_185:
    mov rdi, rbx
    call bio_is_end
    cmp rax, 0
    je .Lelse_bio_music_interval_186
    mov rax, 6000
    mov rcx, rax
    mov r10, r13
    mov rax, r10
    mov r11, 6000
    cqo
    idiv r11
    mov r10, rdx
    mov rax, rcx
    add rax, r10
    jmp .Lret_bio_music_interval_183
.Lelse_bio_music_interval_186:
    cmp rbx, 0
    je .Lortrue_bio_music_interval_188
    cmp rbx, 2
    je .Lortrue_bio_music_interval_188
    cmp rbx, 3
    jne .Lelse_bio_music_interval_187
.Lortrue_bio_music_interval_188:
    mov rax, 6000
    mov rcx, rax
    mov r10, r13
    mov rax, r10
    mov r11, 12000
    cqo
    idiv r11
    mov r10, rdx
    mov rax, rcx
    add rax, r10
    jmp .Lret_bio_music_interval_183
.Lelse_bio_music_interval_187:
    mov rax, 9000
    mov rcx, rax
    mov r10, r13
    mov rax, r10
    mov r11, 15000
    cqo
    idiv r11
    mov r10, rdx
    mov rax, rcx
    add rax, r10
.Lret_bio_music_interval_183:
    pop r13
    pop r12
    pop rbx
    ret

    .globl bio_rain_sound
    .type bio_rain_sound, @function
bio_rain_sound:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    cmp r12, 0
    jne .Lelse_bio_rain_sound_190
    xor eax, eax
    jmp .Lret_bio_rain_sound_189
.Lelse_bio_rain_sound_190:
    cmp r13, 0
    je .Lelse_bio_rain_sound_191
    mov rax, 5
    jmp .Lret_bio_rain_sound_189
.Lelse_bio_rain_sound_191:
    cmp rbx, 1
    jne .Lelse_bio_rain_sound_192
    mov rax, 1
    jmp .Lret_bio_rain_sound_189
.Lelse_bio_rain_sound_192:
    mov rdi, rbx
    mov rsi, 64
    call bio_temp_at
    cmp rax, 0
    jge .Lelse_bio_rain_sound_193
    mov rax, 3
    jmp .Lret_bio_rain_sound_189
.Lelse_bio_rain_sound_193:
    mov rdi, rbx
    call bio_is_ocean
    cmp rax, 0
    je .Lelse_bio_rain_sound_194
    mov rax, 2
    jmp .Lret_bio_rain_sound_189
.Lelse_bio_rain_sound_194:
    cmp rbx, 29
    je .Lortrue_bio_rain_sound_196
    cmp rbx, 30
    jne .Lelse_bio_rain_sound_195
.Lortrue_bio_rain_sound_196:
    mov rax, 4
    jmp .Lret_bio_rain_sound_189
.Lelse_bio_rain_sound_195:
    mov rax, 2
.Lret_bio_rain_sound_189:
    pop r13
    pop r12
    pop rbx
    ret

    .globl bio_water_visibility
    .type bio_water_visibility, @function
bio_water_visibility:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call bio_is_nether
    cmp rax, 0
    je .Lelse_bio_water_visibility_198
    mov rax, 2
    jmp .Lret_bio_water_visibility_197
.Lelse_bio_water_visibility_198:
    cmp rbx, 36
    jae .Lswout_bio_water_visibility_199
    lea rdx, [rip + .Ltbl_bio_water_visibility_5]
    movzx eax, byte ptr [rdx + rbx]
    jmp .Lret_bio_water_visibility_197
.Lswout_bio_water_visibility_199:
    mov rax, 6
    jmp .Lret_bio_water_visibility_197
.Lret_bio_water_visibility_197:
    pop rbx
    ret

    .globl bio_sky_light
    .type bio_sky_light, @function
bio_sky_light:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call bio_is_nether
    cmp rax, 0
    je .Lelse_bio_sky_light_201
    mov rax, 11
    jmp .Lret_bio_sky_light_200
.Lelse_bio_sky_light_201:
    mov rdi, rbx
    call bio_is_end
    cmp rax, 0
    je .Lelse_bio_sky_light_202
    mov rax, 10
    jmp .Lret_bio_sky_light_200
.Lelse_bio_sky_light_202:
    mov rax, 15
.Lret_bio_sky_light_200:
    pop rbx
    ret

    .globl bio_has_ground_cover
    .type bio_has_ground_cover, @function
bio_has_ground_cover:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call bio_is_ocean
    cmp rax, 0
    je .Lelse_bio_has_ground_cover_204
    xor eax, eax
    jmp .Lret_bio_has_ground_cover_203
.Lelse_bio_has_ground_cover_204:
    mov rdi, rbx
    call bio_is_nether
    cmp rax, 0
    je .Lelse_bio_has_ground_cover_205
    xor eax, eax
    jmp .Lret_bio_has_ground_cover_203
.Lelse_bio_has_ground_cover_205:
    mov rdi, rbx
    call bio_is_end
    cmp rax, 0
    je .Lelse_bio_has_ground_cover_206
    xor eax, eax
    jmp .Lret_bio_has_ground_cover_203
.Lelse_bio_has_ground_cover_206:
    lea rax, [rbx - 1]
    cmp rax, 35
    jae .Lswout_bio_has_ground_cover_207
    lea rdx, [rip + .Ltbl_bio_has_ground_cover_6]
    movzx eax, byte ptr [rdx + rax]
    jmp .Lret_bio_has_ground_cover_203
.Lswout_bio_has_ground_cover_207:
    mov rax, 1
    jmp .Lret_bio_has_ground_cover_203
.Lret_bio_has_ground_cover_203:
    pop rbx
    ret

    .globl bio_snow_accumulate
    .type bio_snow_accumulate, @function
bio_snow_accumulate:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov rdi, rbx
    mov rsi, r12
    mov rdx, 64
    call bio_precipitation
    cmp rax, 2
    je .Lelse_bio_snow_accumulate_209
    xor eax, eax
    jmp .Lret_bio_snow_accumulate_208
.Lelse_bio_snow_accumulate_209:
    cmp r13, 0
    jg .Lelse_bio_snow_accumulate_210
    xor eax, eax
    jmp .Lret_bio_snow_accumulate_208
.Lelse_bio_snow_accumulate_210:
    xor r15d, r15d
    sub r15, r12
    cmp r15, 1
    jge .Lelse_bio_snow_accumulate_211
    mov r15, 1
.Lelse_bio_snow_accumulate_211:
    mov r11, rax
    mov rcx, rax
    mov r14, r13
    mov rax, r14
    mov r10, 16
    cqo
    idiv r10
    mov r14, rax
    mov rax, rcx
    imul r14, r15
    mov rax, r14
    mov r10, 500
    cqo
    idiv r10
    mov r14, rax
    mov rax, r11
    cmp r14, 8
    jle .Lelse_bio_snow_accumulate_212
    mov r14, 8
.Lelse_bio_snow_accumulate_212:
    mov rax, r14
.Lret_bio_snow_accumulate_208:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl bio_find_nearest
    .type bio_find_nearest, @function
bio_find_nearest:
    push rbx
    push r12
    push r13
    push r14
    mov r8, rdx
    cmp rdi, 0
    jne .Lelse_bio_find_nearest_214
    mov rax, -1
    jmp .Lret_bio_find_nearest_213
.Lelse_bio_find_nearest_214:
    cmp rsi, 0
    jg .Lelse_bio_find_nearest_215
    mov rax, -1
    jmp .Lret_bio_find_nearest_213
.Lelse_bio_find_nearest_215:
    mov r12, -1
    xor r13d, r13d
    xor r9d, r9d
.Lwhile_bio_find_nearest_216:
    cmp r9, rsi
    jge .Lendwhile_bio_find_nearest_217
    mov r14, rdi
    mov r10, r9
    imul r10, r10, 4
    add r14, r10
    mov r14d, dword ptr [r14]
    mov rbx, r14
    sub rbx, r8
    cmp rbx, 0
    jge .Lelse_bio_find_nearest_218
    neg rbx
.Lelse_bio_find_nearest_218:
    cmp r12, 0
    jl .Lortrue_bio_find_nearest_220
    cmp rbx, r13
    jge .Lelse_bio_find_nearest_219
.Lortrue_bio_find_nearest_220:
    mov r12, r9
    mov r13, rbx
.Lelse_bio_find_nearest_219:
    add r9, 1
    jmp .Lwhile_bio_find_nearest_216
.Lendwhile_bio_find_nearest_217:
    mov rax, r12
.Lret_bio_find_nearest_213:
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl bio_compat_score
    .type bio_compat_score, @function
bio_compat_score:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    xor r14d, r14d
    mov rdi, rbx
    call bio_temperature
    push rax
    mov rdi, r12
    sub rsp, 8
    call bio_temperature
    add rsp, 8
    mov rcx, rax
    pop rax
    sub rax, rcx
    mov r13, rax
    cmp r13, 0
    jge .Lelse_bio_compat_score_222
    neg r13
.Lelse_bio_compat_score_222:
    cmp r13, 500
    jge .Lelse_bio_compat_score_223
    add r14, 4
    jmp .Lendif_bio_compat_score_224
.Lelse_bio_compat_score_223:
    cmp r13, 1500
    jge .Lelse_bio_compat_score_225
    add r14, 2
.Lelse_bio_compat_score_225:
.Lendif_bio_compat_score_224:
    mov rdi, rbx
    call bio_rainfall
    push rax
    mov rdi, r12
    sub rsp, 8
    call bio_rainfall
    add rsp, 8
    mov rcx, rax
    pop rax
    sub rax, rcx
    mov r13, rax
    cmp r13, 0
    jge .Lelse_bio_compat_score_226
    neg r13
.Lelse_bio_compat_score_226:
    cmp r13, 200
    jge .Lelse_bio_compat_score_227
    add r14, 3
    jmp .Lendif_bio_compat_score_228
.Lelse_bio_compat_score_227:
    cmp r13, 500
    jge .Lelse_bio_compat_score_229
    add r14, 1
.Lelse_bio_compat_score_229:
.Lendif_bio_compat_score_228:
    mov rdi, rbx
    call bio_is_ocean
    push rax
    mov rdi, r12
    sub rsp, 8
    call bio_is_ocean
    add rsp, 8
    mov rcx, rax
    pop rax
    cmp rax, rcx
    jne .Lelse_bio_compat_score_230
    add r14, 2
.Lelse_bio_compat_score_230:
    mov rdi, rbx
    call bio_is_nether
    push rax
    mov rdi, r12
    sub rsp, 8
    call bio_is_nether
    add rsp, 8
    mov rcx, rax
    pop rax
    cmp rax, rcx
    jne .Lelse_bio_compat_score_231
    add r14, 1
.Lelse_bio_compat_score_231:
    mov rdi, rbx
    call bio_is_end
    push rax
    mov rdi, r12
    sub rsp, 8
    call bio_is_end
    add rsp, 8
    mov rcx, rax
    pop rax
    cmp rax, rcx
    jne .Lelse_bio_compat_score_232
    add r14, 1
.Lelse_bio_compat_score_232:
    mov rax, r14
.Lret_bio_compat_score_221:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl bio_rain_at
    .type bio_rain_at, @function
bio_rain_at:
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
    mov qword ptr [rbp - 48], rdx
    mov r13, rcx
    mov r14, r8
    cmp r13, 0
    jg .Lelse_bio_rain_at_234
    xor eax, eax
    jmp .Lret_bio_rain_at_233
.Lelse_bio_rain_at_234:
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 48]
    mov rdx, r12
    call bio_precipitation
    mov r15, rax
    cmp r15, 0
    jne .Lelse_bio_rain_at_235
    xor eax, eax
    jmp .Lret_bio_rain_at_233
.Lelse_bio_rain_at_235:
    cmp r14, r13
    jle .Lelse_bio_rain_at_236
    cmp r14, 0
    jle .Lelse_bio_rain_at_237
    mov rax, 2
    jmp .Lret_bio_rain_at_233
.Lelse_bio_rain_at_237:
.Lelse_bio_rain_at_236:
    mov rax, 1
.Lret_bio_rain_at_233:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

.section .rodata

.Ltbl_bio_is_ocean:
    .byte 1, 0, 1, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1
.Ltbl_bio_is_nether:
    .byte 1, 1, 1, 1, 1
    .p2align 2
.Ltbl_bio_sky_color_2:
    .long 8103167, 7254527, 8103167, 8103167, 7907327, 8233983, 7907327, 7907327, 7907327, 7907327, 8103167, 7907327, 7907327, 7907327, 7907327, 7907327
    .long 7907327, 7907327, 7907327, 7907327, 7907327, 7907327, 7907327, 7907327, 7907327, 7907327, 7907327, 7907327, 7907327, 8103167, 8103167
.Ltbl_bio_spawn_weight_3:
    .byte 8, 2, 8, 8, 0, 0, 2, 2, 2, 2, 8
.Ltbl_bio_ambient_sound_4:
    .byte 1, 2, 1, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6, 6, 0
    .byte 0, 0, 0, 3
.Ltbl_bio_water_visibility_5:
    .byte 16, 6, 24, 24, 6, 6, 6, 6, 6, 6, 6, 6, 12, 12, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6
    .byte 6, 6, 6, 8
.Ltbl_bio_has_ground_cover_6:
    .byte 2, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 0

.section .note.GNU-stack,"",@progbits
