.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl ai_is_undead
    .type ai_is_undead, @function
ai_is_undead:
    cmp rdi, 33
    jae .Lout_ai_is_undead
    lea rdx, [rip + .Ltbl_ai_is_undead]
    movzx eax, byte ptr [rdx + rdi]
    ret
.Lout_ai_is_undead:
    xor eax, eax
    ret

    .globl ai_is_arthropod
    .type ai_is_arthropod, @function
ai_is_arthropod:
    cmp rdi, 3
    je .Lortrue_ai_is_arthropod_4
    cmp rdi, 33
    je .Lortrue_ai_is_arthropod_4
    cmp rdi, 34
    jne .Lelse_ai_is_arthropod_3
.Lortrue_ai_is_arthropod_4:
    mov rax, 1
    jmp .Lret_ai_is_arthropod_2
.Lelse_ai_is_arthropod_3:
    xor eax, eax
.Lret_ai_is_arthropod_2:
    ret

    .globl ai_is_illager
    .type ai_is_illager, @function
ai_is_illager:
    lea rax, [rdi - 40]
    cmp rax, 5
    jae .Lout_ai_is_illager
    lea rdx, [rip + .Ltbl_ai_is_illager]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_ai_is_illager:
    xor eax, eax
    ret

    .globl ai_is_aquatic
    .type ai_is_aquatic, @function
ai_is_aquatic:
    lea rax, [rdi - 50]
    cmp rax, 8
    jae .Lout_ai_is_aquatic
    lea rdx, [rip + .Ltbl_ai_is_aquatic]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_ai_is_aquatic:
    xor eax, eax
    ret

    .globl ai_is_flying
    .type ai_is_flying, @function
ai_is_flying:
    lea rax, [rdi - 12]
    cmp rax, 50
    jae .Lout_ai_is_flying
    lea rdx, [rip + .Ltbl_ai_is_flying]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_ai_is_flying:
    xor eax, eax
    ret

    .globl ai_is_boss
    .type ai_is_boss, @function
ai_is_boss:
    cmp rdi, 21
    je .Lortrue_ai_is_boss_10
    cmp rdi, 22
    jne .Lelse_ai_is_boss_9
.Lortrue_ai_is_boss_10:
    mov rax, 1
    jmp .Lret_ai_is_boss_8
.Lelse_ai_is_boss_9:
    cmp rdi, 20
    jne .Lelse_ai_is_boss_11
    mov rax, 1
    jmp .Lret_ai_is_boss_8
.Lelse_ai_is_boss_11:
    xor eax, eax
.Lret_ai_is_boss_8:
    ret

    .globl ai_is_neutral
    .type ai_is_neutral, @function
ai_is_neutral:
    lea rax, [rdi - 4]
    cmp rax, 60
    jae .Lout_ai_is_neutral
    lea rdx, [rip + .Ltbl_ai_is_neutral]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_ai_is_neutral:
    xor eax, eax
    ret

    .globl ai_is_tameable
    .type ai_is_tameable, @function
ai_is_tameable:
    lea rax, [rdi - 9]
    cmp rax, 56
    jae .Lout_ai_is_tameable
    lea rdx, [rip + .Ltbl_ai_is_tameable]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_ai_is_tameable:
    xor eax, eax
    ret

    .globl ai_is_breedable
    .type ai_is_breedable, @function
ai_is_breedable:
    lea rax, [rdi - 6]
    cmp rax, 63
    jae .Lout_ai_is_breedable
    lea rdx, [rip + .Ltbl_ai_is_breedable]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_ai_is_breedable:
    xor eax, eax
    ret

    .globl ai_fire_immune
    .type ai_fire_immune, @function
ai_fire_immune:
    lea rax, [rdi - 12]
    cmp rax, 40
    jae .Lout_ai_fire_immune
    lea rdx, [rip + .Ltbl_ai_fire_immune]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_ai_fire_immune:
    xor eax, eax
    ret

    .globl ai_can_swim
    .type ai_can_swim, @function
ai_can_swim:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call ai_is_undead
    cmp rax, 0
    je .Lelse_ai_can_swim_17
    xor eax, eax
    jmp .Lret_ai_can_swim_16
.Lelse_ai_can_swim_17:
    mov rdi, rbx
    call ai_is_arthropod
    cmp rax, 0
    je .Lelse_ai_can_swim_18
    xor eax, eax
    jmp .Lret_ai_can_swim_16
.Lelse_ai_can_swim_18:
    cmp rbx, 2
    jne .Lelse_ai_can_swim_19
    mov rax, 1
    jmp .Lret_ai_can_swim_16
.Lelse_ai_can_swim_19:
    cmp rbx, 12
    je .Lortrue_ai_can_swim_21
    cmp rbx, 13
    jne .Lelse_ai_can_swim_20
.Lortrue_ai_can_swim_21:
    xor eax, eax
    jmp .Lret_ai_can_swim_16
.Lelse_ai_can_swim_20:
    cmp rbx, 21
    jne .Lelse_ai_can_swim_22
    xor eax, eax
    jmp .Lret_ai_can_swim_16
.Lelse_ai_can_swim_22:
    mov rax, 1
.Lret_ai_can_swim_16:
    pop rbx
    ret

    .globl ai_can_fly
    .type ai_can_fly, @function
ai_can_fly:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call ai_is_flying
    cmp rax, 0
    je .Lelse_ai_can_fly_24
    mov rax, 1
    jmp .Lret_ai_can_fly_23
.Lelse_ai_can_fly_24:
    cmp rbx, 60
    jne .Lelse_ai_can_fly_25
    mov rax, 1
    jmp .Lret_ai_can_fly_23
.Lelse_ai_can_fly_25:
    xor eax, eax
.Lret_ai_can_fly_23:
    pop rbx
    ret

    .globl ai_follow_range
    .type ai_follow_range, @function
ai_follow_range:
    push rbx
    mov rbx, rdi
    cmp rbx, 9
    jne .Lelse_ai_follow_range_27
    mov rax, 16
    jmp .Lret_ai_follow_range_26
.Lelse_ai_follow_range_27:
    cmp rbx, 11
    jne .Lelse_ai_follow_range_28
    mov rax, 32
    jmp .Lret_ai_follow_range_26
.Lelse_ai_follow_range_28:
    cmp rbx, 20
    jne .Lelse_ai_follow_range_29
    mov rax, 24
    jmp .Lret_ai_follow_range_26
.Lelse_ai_follow_range_29:
    cmp rbx, 21
    je .Lortrue_ai_follow_range_31
    cmp rbx, 22
    jne .Lelse_ai_follow_range_30
.Lortrue_ai_follow_range_31:
    mov rax, 64
    jmp .Lret_ai_follow_range_26
.Lelse_ai_follow_range_30:
    cmp rbx, 13
    jne .Lelse_ai_follow_range_32
    mov rax, 64
    jmp .Lret_ai_follow_range_26
.Lelse_ai_follow_range_32:
    cmp rbx, 4
    jne .Lelse_ai_follow_range_33
    mov rax, 16
    jmp .Lret_ai_follow_range_26
.Lelse_ai_follow_range_33:
    mov rdi, rbx
    call ai_is_illager
    cmp rax, 0
    je .Lelse_ai_follow_range_34
    mov rax, 24
    jmp .Lret_ai_follow_range_26
.Lelse_ai_follow_range_34:
    mov rdi, rbx
    call ai_is_aquatic
    cmp rax, 0
    je .Lelse_ai_follow_range_35
    mov rax, 16
    jmp .Lret_ai_follow_range_26
.Lelse_ai_follow_range_35:
    mov rax, 16
.Lret_ai_follow_range_26:
    pop rbx
    ret

    .globl ai_health
    .type ai_health, @function
ai_health:
    lea rax, [rdi - 3]
    cmp rax, 49
    jae .Lout_ai_health
    lea rdx, [rip + .Ltbl_ai_health]
    movzx eax, word ptr [rdx + rax*2]
    ret
.Lout_ai_health:
    mov rax, 20
    ret

    .globl ai_armor
    .type ai_armor, @function
ai_armor:
    cmp rdi, 22
    jae .Lout_ai_armor
    lea rdx, [rip + .Ltbl_ai_armor]
    movzx eax, byte ptr [rdx + rdi]
    ret
.Lout_ai_armor:
    xor eax, eax
    ret

    .globl ai_attack_damage
    .type ai_attack_damage, @function
ai_attack_damage:
    xor r8d, r8d
    cmp rdi, 0
    jne .Lelse_ai_attack_damage_39
    mov r8, 3
    jmp .Lendif_ai_attack_damage_40
.Lelse_ai_attack_damage_39:
    cmp rdi, 1
    jne .Lelse_ai_attack_damage_41
    mov r8, 4
    jmp .Lendif_ai_attack_damage_42
.Lelse_ai_attack_damage_41:
    cmp rdi, 2
    jne .Lelse_ai_attack_damage_43
    mov r8, 3
    jmp .Lendif_ai_attack_damage_44
.Lelse_ai_attack_damage_43:
    cmp rdi, 3
    jne .Lelse_ai_attack_damage_45
    mov r8, 2
    jmp .Lendif_ai_attack_damage_46
.Lelse_ai_attack_damage_45:
    cmp rdi, 4
    jne .Lelse_ai_attack_damage_47
    mov r8, 7
    jmp .Lendif_ai_attack_damage_48
.Lelse_ai_attack_damage_47:
    cmp rdi, 11
    jne .Lelse_ai_attack_damage_49
    mov r8, 21
    jmp .Lendif_ai_attack_damage_50
.Lelse_ai_attack_damage_49:
    cmp rdi, 20
    jne .Lelse_ai_attack_damage_51
    mov r8, 30
    jmp .Lendif_ai_attack_damage_52
.Lelse_ai_attack_damage_51:
    cmp rdi, 21
    jne .Lelse_ai_attack_damage_53
    mov r8, 15
    jmp .Lendif_ai_attack_damage_54
.Lelse_ai_attack_damage_53:
    cmp rdi, 22
    jne .Lelse_ai_attack_damage_55
    mov r8, 10
    jmp .Lendif_ai_attack_damage_56
.Lelse_ai_attack_damage_55:
    mov r8, 1
.Lendif_ai_attack_damage_56:
.Lendif_ai_attack_damage_54:
.Lendif_ai_attack_damage_52:
.Lendif_ai_attack_damage_50:
.Lendif_ai_attack_damage_48:
.Lendif_ai_attack_damage_46:
.Lendif_ai_attack_damage_44:
.Lendif_ai_attack_damage_42:
.Lendif_ai_attack_damage_40:
    cmp rsi, 0
    jne .Lelse_ai_attack_damage_57
    mov rax, r8
    mov r10, 2
    cqo
    idiv r10
    jmp .Lret_ai_attack_damage_38
.Lelse_ai_attack_damage_57:
    cmp rsi, 3
    jne .Lelse_ai_attack_damage_58
    mov rax, r8
    imul rax, rax, 3
    mov r10, 2
    cqo
    idiv r10
    jmp .Lret_ai_attack_damage_38
.Lelse_ai_attack_damage_58:
    mov rax, r8
.Lret_ai_attack_damage_38:
    ret

    .globl ai_move_speed_q1000
    .type ai_move_speed_q1000, @function
ai_move_speed_q1000:
    push rbx
    mov rbx, rdi
    cmp rbx, 0
    jne .Lelse_ai_move_speed_q1000_60
    mov rax, 230
    jmp .Lret_ai_move_speed_q1000_59
.Lelse_ai_move_speed_q1000_60:
    cmp rbx, 1
    jne .Lelse_ai_move_speed_q1000_61
    mov rax, 250
    jmp .Lret_ai_move_speed_q1000_59
.Lelse_ai_move_speed_q1000_61:
    cmp rbx, 2
    jne .Lelse_ai_move_speed_q1000_62
    mov rax, 250
    jmp .Lret_ai_move_speed_q1000_59
.Lelse_ai_move_speed_q1000_62:
    cmp rbx, 3
    jne .Lelse_ai_move_speed_q1000_63
    mov rax, 300
    jmp .Lret_ai_move_speed_q1000_59
.Lelse_ai_move_speed_q1000_63:
    cmp rbx, 4
    jne .Lelse_ai_move_speed_q1000_64
    mov rax, 300
    jmp .Lret_ai_move_speed_q1000_59
.Lelse_ai_move_speed_q1000_64:
    cmp rbx, 5
    jne .Lelse_ai_move_speed_q1000_65
    mov rax, 250
    jmp .Lret_ai_move_speed_q1000_59
.Lelse_ai_move_speed_q1000_65:
    cmp rbx, 6
    je .Lortrue_ai_move_speed_q1000_67
    cmp rbx, 7
    je .Lortrue_ai_move_speed_q1000_67
    cmp rbx, 8
    jne .Lelse_ai_move_speed_q1000_66
.Lortrue_ai_move_speed_q1000_67:
    mov rax, 200
    jmp .Lret_ai_move_speed_q1000_59
.Lelse_ai_move_speed_q1000_66:
    cmp rbx, 9
    jne .Lelse_ai_move_speed_q1000_68
    mov rax, 300
    jmp .Lret_ai_move_speed_q1000_59
.Lelse_ai_move_speed_q1000_68:
    cmp rbx, 10
    jne .Lelse_ai_move_speed_q1000_69
    mov rax, 500
    jmp .Lret_ai_move_speed_q1000_59
.Lelse_ai_move_speed_q1000_69:
    cmp rbx, 11
    jne .Lelse_ai_move_speed_q1000_70
    mov rax, 250
    jmp .Lret_ai_move_speed_q1000_59
.Lelse_ai_move_speed_q1000_70:
    cmp rbx, 12
    jne .Lelse_ai_move_speed_q1000_71
    mov rax, 230
    jmp .Lret_ai_move_speed_q1000_59
.Lelse_ai_move_speed_q1000_71:
    cmp rbx, 13
    jne .Lelse_ai_move_speed_q1000_72
    mov rax, 100
    jmp .Lret_ai_move_speed_q1000_59
.Lelse_ai_move_speed_q1000_72:
    cmp rbx, 20
    jne .Lelse_ai_move_speed_q1000_73
    mov rax, 150
    jmp .Lret_ai_move_speed_q1000_59
.Lelse_ai_move_speed_q1000_73:
    cmp rbx, 21
    jne .Lelse_ai_move_speed_q1000_74
    mov rax, 200
    jmp .Lret_ai_move_speed_q1000_59
.Lelse_ai_move_speed_q1000_74:
    cmp rbx, 22
    jne .Lelse_ai_move_speed_q1000_75
    mov rax, 300
    jmp .Lret_ai_move_speed_q1000_59
.Lelse_ai_move_speed_q1000_75:
    mov rdi, rbx
    call ai_is_illager
    cmp rax, 0
    je .Lelse_ai_move_speed_q1000_76
    mov rax, 350
    jmp .Lret_ai_move_speed_q1000_59
.Lelse_ai_move_speed_q1000_76:
    mov rdi, rbx
    call ai_is_aquatic
    cmp rax, 0
    je .Lelse_ai_move_speed_q1000_77
    mov rax, 120
    jmp .Lret_ai_move_speed_q1000_59
.Lelse_ai_move_speed_q1000_77:
    mov rax, 200
.Lret_ai_move_speed_q1000_59:
    pop rbx
    ret

    .globl ai_knockback_resist_q1000
    .type ai_knockback_resist_q1000, @function
ai_knockback_resist_q1000:
    lea rax, [rdi - 5]
    cmp rax, 58
    jae .Lout_ai_knockback_resist_q1000
    lea rdx, [rip + .Ltbl_ai_knockback_resist_q1000]
    movzx eax, word ptr [rdx + rax*2]
    ret
.Lout_ai_knockback_resist_q1000:
    xor eax, eax
    ret

    .globl ai_xp_reward
    .type ai_xp_reward, @function
ai_xp_reward:
    push rbx
    mov rbx, rdi
    cmp rbx, 0
    je .Lortrue_ai_xp_reward_81
    cmp rbx, 1
    je .Lortrue_ai_xp_reward_81
    cmp rbx, 2
    je .Lortrue_ai_xp_reward_81
    cmp rbx, 3
    jne .Lelse_ai_xp_reward_80
.Lortrue_ai_xp_reward_81:
    mov rax, 5
    jmp .Lret_ai_xp_reward_79
.Lelse_ai_xp_reward_80:
    cmp rbx, 4
    jne .Lelse_ai_xp_reward_82
    mov rax, 5
    jmp .Lret_ai_xp_reward_79
.Lelse_ai_xp_reward_82:
    cmp rbx, 5
    jne .Lelse_ai_xp_reward_83
    mov rax, 4
    jmp .Lret_ai_xp_reward_79
.Lelse_ai_xp_reward_83:
    cmp rbx, 6
    je .Lortrue_ai_xp_reward_85
    cmp rbx, 7
    je .Lortrue_ai_xp_reward_85
    cmp rbx, 8
    jne .Lelse_ai_xp_reward_84
.Lortrue_ai_xp_reward_85:
    mov rax, 2
    jmp .Lret_ai_xp_reward_79
.Lelse_ai_xp_reward_84:
    cmp rbx, 12
    jne .Lelse_ai_xp_reward_86
    mov rax, 10
    jmp .Lret_ai_xp_reward_79
.Lelse_ai_xp_reward_86:
    cmp rbx, 13
    jne .Lelse_ai_xp_reward_87
    mov rax, 5
    jmp .Lret_ai_xp_reward_79
.Lelse_ai_xp_reward_87:
    cmp rbx, 20
    jne .Lelse_ai_xp_reward_88
    mov rax, 50
    jmp .Lret_ai_xp_reward_79
.Lelse_ai_xp_reward_88:
    cmp rbx, 21
    jne .Lelse_ai_xp_reward_89
    mov rax, 50
    jmp .Lret_ai_xp_reward_79
.Lelse_ai_xp_reward_89:
    cmp rbx, 22
    jne .Lelse_ai_xp_reward_90
    mov rax, 12000
    jmp .Lret_ai_xp_reward_79
.Lelse_ai_xp_reward_90:
    mov rdi, rbx
    call ai_is_illager
    cmp rax, 0
    je .Lelse_ai_xp_reward_91
    mov rax, 5
    jmp .Lret_ai_xp_reward_79
.Lelse_ai_xp_reward_91:
    mov rdi, rbx
    call ai_is_aquatic
    cmp rax, 0
    je .Lelse_ai_xp_reward_92
    mov rax, 3
    jmp .Lret_ai_xp_reward_79
.Lelse_ai_xp_reward_92:
    mov rax, 1
.Lret_ai_xp_reward_79:
    pop rbx
    ret

    .globl ai_attack_cooldown
    .type ai_attack_cooldown, @function
ai_attack_cooldown:
    cmp rdi, 23
    jae .Lout_ai_attack_cooldown
    lea rdx, [rip + .Ltbl_ai_attack_cooldown]
    movzx eax, byte ptr [rdx + rdi]
    ret
.Lout_ai_attack_cooldown:
    mov rax, 20
    ret

    .globl ai_detect_range
    .type ai_detect_range, @function
ai_detect_range:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call ai_follow_range
    mov r13, rax
    cmp r12, 0
    je .Lelse_ai_detect_range_95
    mov rax, r13
    imul rax, rax, 60
    mov r10, 100
    cqo
    idiv r10
    mov r13, rax
.Lelse_ai_detect_range_95:
    mov rdi, rbx
    call ai_is_boss
    cmp rax, 0
    je .Lelse_ai_detect_range_96
    mov rax, r13
    jmp .Lret_ai_detect_range_94
.Lelse_ai_detect_range_96:
    mov rdi, rbx
    call ai_is_neutral
    cmp rax, 0
    je .Lelse_ai_detect_range_97
    mov rax, r13
    mov r10, 2
    cqo
    idiv r10
    jmp .Lret_ai_detect_range_94
.Lelse_ai_detect_range_97:
    mov rax, r13
.Lret_ai_detect_range_94:
    pop r13
    pop r12
    pop rbx
    ret

    .globl ai_detect_player
    .type ai_detect_player, @function
ai_detect_player:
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
    mov r13, rdx
    mov qword ptr [rbp - 48], rcx
    mov qword ptr [rbp - 56], r8
    cmp r13, 0
    jne .Lelse_ai_detect_player_99
    xor eax, eax
    jmp .Lret_ai_detect_player_98
.Lelse_ai_detect_player_99:
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 48]
    call ai_detect_range
    mov r14, rax
    cmp qword ptr [rbp - 56], 0
    je .Lelse_ai_detect_player_100
    mov rax, r14
    mov r10, 3
    cqo
    idiv r10
    mov r14, rax
.Lelse_ai_detect_player_100:
    mov r15, r14
    imul r15, r14
    cmp r12, r15
    jg .Lelse_ai_detect_player_101
    mov rax, 1
    jmp .Lret_ai_detect_player_98
.Lelse_ai_detect_player_101:
    xor eax, eax
.Lret_ai_detect_player_98:
    add rsp, 24
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl ai_should_despawn
    .type ai_should_despawn, @function
ai_should_despawn:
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
    call ai_follow_range
    mov r15, rax
    mov rdi, rbx
    call ai_is_boss
    cmp rax, 0
    je .Lelse_ai_should_despawn_103
    xor eax, eax
    jmp .Lret_ai_should_despawn_102
.Lelse_ai_should_despawn_103:
    mov rdi, rbx
    call ai_is_neutral
    cmp rax, 0
    je .Lelse_ai_should_despawn_104
    xor eax, eax
    jmp .Lret_ai_should_despawn_102
.Lelse_ai_should_despawn_104:
    cmp r12, 16384
    jle .Lelse_ai_should_despawn_105
    mov rax, 2
    jmp .Lret_ai_should_despawn_102
.Lelse_ai_should_despawn_105:
    mov rdi, rbx
    call ai_is_undead
    cmp rax, 0
    je .Lelse_ai_should_despawn_106
    cmp r13, 0
    je .Lelse_ai_should_despawn_107
    mov rax, r12
    push rax
    mov rax, r15
    imul rax, r15
    mov rcx, rax
    pop rax
    cmp rax, rcx
    jle .Lelse_ai_should_despawn_107
    mov rax, 1
    jmp .Lret_ai_should_despawn_102
.Lelse_ai_should_despawn_107:
.Lelse_ai_should_despawn_106:
    cmp r14, 0
    jne .Lelse_ai_should_despawn_108
    mov rax, 1
    jmp .Lret_ai_should_despawn_102
.Lelse_ai_should_despawn_108:
    mov rax, r12
    push rax
    mov rax, r15
    imul rax, r15
    imul rax, rax, 4
    mov rcx, rax
    pop rax
    cmp rax, rcx
    jle .Lelse_ai_should_despawn_109
    mov rax, 1
    jmp .Lret_ai_should_despawn_102
.Lelse_ai_should_despawn_109:
    xor eax, eax
.Lret_ai_should_despawn_102:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl ai_pack_min
    .type ai_pack_min, @function
ai_pack_min:
    push rbx
    mov rbx, rdi
    cmp rbx, 0
    jne .Lelse_ai_pack_min_111
    mov rax, 2
    jmp .Lret_ai_pack_min_110
.Lelse_ai_pack_min_111:
    cmp rbx, 1
    jne .Lelse_ai_pack_min_112
    mov rax, 1
    jmp .Lret_ai_pack_min_110
.Lelse_ai_pack_min_112:
    cmp rbx, 3
    jne .Lelse_ai_pack_min_113
    mov rax, 1
    jmp .Lret_ai_pack_min_110
.Lelse_ai_pack_min_113:
    cmp rbx, 4
    jne .Lelse_ai_pack_min_114
    mov rax, 1
    jmp .Lret_ai_pack_min_110
.Lelse_ai_pack_min_114:
    cmp rbx, 5
    jne .Lelse_ai_pack_min_115
    mov rax, 2
    jmp .Lret_ai_pack_min_110
.Lelse_ai_pack_min_115:
    cmp rbx, 6
    je .Lortrue_ai_pack_min_117
    cmp rbx, 7
    je .Lortrue_ai_pack_min_117
    cmp rbx, 8
    jne .Lelse_ai_pack_min_116
.Lortrue_ai_pack_min_117:
    mov rax, 2
    jmp .Lret_ai_pack_min_110
.Lelse_ai_pack_min_116:
    cmp rbx, 9
    jne .Lelse_ai_pack_min_118
    mov rax, 2
    jmp .Lret_ai_pack_min_110
.Lelse_ai_pack_min_118:
    cmp rbx, 12
    jne .Lelse_ai_pack_min_119
    mov rax, 1
    jmp .Lret_ai_pack_min_110
.Lelse_ai_pack_min_119:
    mov rdi, rbx
    call ai_is_illager
    cmp rax, 0
    je .Lelse_ai_pack_min_120
    mov rax, 1
    jmp .Lret_ai_pack_min_110
.Lelse_ai_pack_min_120:
    mov rdi, rbx
    call ai_is_aquatic
    cmp rax, 0
    je .Lelse_ai_pack_min_121
    mov rax, 2
    jmp .Lret_ai_pack_min_110
.Lelse_ai_pack_min_121:
    mov rax, 1
.Lret_ai_pack_min_110:
    pop rbx
    ret

    .globl ai_pack_max
    .type ai_pack_max, @function
ai_pack_max:
    push rbx
    mov rbx, rdi
    cmp rbx, 0
    jne .Lelse_ai_pack_max_123
    mov rax, 4
    jmp .Lret_ai_pack_max_122
.Lelse_ai_pack_max_123:
    cmp rbx, 1
    jne .Lelse_ai_pack_max_124
    mov rax, 3
    jmp .Lret_ai_pack_max_122
.Lelse_ai_pack_max_124:
    cmp rbx, 2
    jne .Lelse_ai_pack_max_125
    mov rax, 2
    jmp .Lret_ai_pack_max_122
.Lelse_ai_pack_max_125:
    cmp rbx, 3
    jne .Lelse_ai_pack_max_126
    mov rax, 3
    jmp .Lret_ai_pack_max_122
.Lelse_ai_pack_max_126:
    cmp rbx, 4
    jne .Lelse_ai_pack_max_127
    mov rax, 2
    jmp .Lret_ai_pack_max_122
.Lelse_ai_pack_max_127:
    cmp rbx, 5
    jne .Lelse_ai_pack_max_128
    mov rax, 4
    jmp .Lret_ai_pack_max_122
.Lelse_ai_pack_max_128:
    cmp rbx, 6
    je .Lortrue_ai_pack_max_130
    cmp rbx, 7
    je .Lortrue_ai_pack_max_130
    cmp rbx, 8
    jne .Lelse_ai_pack_max_129
.Lortrue_ai_pack_max_130:
    mov rax, 4
    jmp .Lret_ai_pack_max_122
.Lelse_ai_pack_max_129:
    cmp rbx, 9
    jne .Lelse_ai_pack_max_131
    mov rax, 4
    jmp .Lret_ai_pack_max_122
.Lelse_ai_pack_max_131:
    cmp rbx, 11
    jne .Lelse_ai_pack_max_132
    mov rax, 2
    jmp .Lret_ai_pack_max_122
.Lelse_ai_pack_max_132:
    cmp rbx, 12
    jne .Lelse_ai_pack_max_133
    mov rax, 2
    jmp .Lret_ai_pack_max_122
.Lelse_ai_pack_max_133:
    mov rdi, rbx
    call ai_is_illager
    cmp rax, 0
    je .Lelse_ai_pack_max_134
    mov rax, 3
    jmp .Lret_ai_pack_max_122
.Lelse_ai_pack_max_134:
    mov rdi, rbx
    call ai_is_aquatic
    cmp rax, 0
    je .Lelse_ai_pack_max_135
    mov rax, 5
    jmp .Lret_ai_pack_max_122
.Lelse_ai_pack_max_135:
    mov rax, 4
.Lret_ai_pack_max_122:
    pop rbx
    ret

    .globl ai_tempt_range
    .type ai_tempt_range, @function
ai_tempt_range:
    lea rax, [rdi - 9]
    cmp rax, 58
    jae .Lout_ai_tempt_range
    lea rdx, [rip + .Ltbl_ai_tempt_range]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_ai_tempt_range:
    xor eax, eax
    ret

    .globl ai_breed_xp
    .type ai_breed_xp, @function
ai_breed_xp:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call ai_is_breedable
    cmp rax, 0
    jne .Lelse_ai_breed_xp_138
    xor eax, eax
    jmp .Lret_ai_breed_xp_137
.Lelse_ai_breed_xp_138:
    cmp rbx, 10
    jne .Lelse_ai_breed_xp_139
    mov rax, 10
    jmp .Lret_ai_breed_xp_137
.Lelse_ai_breed_xp_139:
    mov rax, 7
.Lret_ai_breed_xp_137:
    pop rbx
    ret

    .globl ai_child_scale_q1000
    .type ai_child_scale_q1000, @function
ai_child_scale_q1000:
    mov rsi, rdi
    cmp rsi, 0
    jge .Lelse_ai_child_scale_q1000_141
    neg rsi
.Lelse_ai_child_scale_q1000_141:
    cmp rsi, 24000
    jl .Lelse_ai_child_scale_q1000_142
    mov rax, 1000
    jmp .Lret_ai_child_scale_q1000_140
.Lelse_ai_child_scale_q1000_142:
    mov r8, 500
    mov rcx, rax
    mov r10, rsi
    imul r10, r10, 500
    mov rax, r10
    mov r11, 24000
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add r8, r10
    cmp r8, 1000
    jle .Lelse_ai_child_scale_q1000_143
    mov r8, 1000
.Lelse_ai_child_scale_q1000_143:
    mov rax, r8
.Lret_ai_child_scale_q1000_140:
    ret

    .globl ai_avoid_sun
    .type ai_avoid_sun, @function
ai_avoid_sun:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call ai_is_undead
    cmp rax, 0
    jne .Lelse_ai_avoid_sun_145
    xor eax, eax
    jmp .Lret_ai_avoid_sun_144
.Lelse_ai_avoid_sun_145:
    cmp rbx, 0
    je .Lortrue_ai_avoid_sun_147
    cmp rbx, 1
    jne .Lelse_ai_avoid_sun_146
.Lortrue_ai_avoid_sun_147:
    mov rax, 1
    jmp .Lret_ai_avoid_sun_144
.Lelse_ai_avoid_sun_146:
    xor eax, eax
.Lret_ai_avoid_sun_144:
    pop rbx
    ret

    .globl ai_sun_burn_interval
    .type ai_sun_burn_interval, @function
ai_sun_burn_interval:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov r14, rcx
    cmp r12, 0
    jne .Lelse_ai_sun_burn_interval_149
    xor eax, eax
    jmp .Lret_ai_sun_burn_interval_148
.Lelse_ai_sun_burn_interval_149:
    cmp r13, 0
    je .Lelse_ai_sun_burn_interval_150
    xor eax, eax
    jmp .Lret_ai_sun_burn_interval_148
.Lelse_ai_sun_burn_interval_150:
    mov rdi, rbx
    call ai_avoid_sun
    cmp rax, 0
    jne .Lelse_ai_sun_burn_interval_151
    xor eax, eax
    jmp .Lret_ai_sun_burn_interval_148
.Lelse_ai_sun_burn_interval_151:
    cmp r14, 0
    je .Lelse_ai_sun_burn_interval_152
    xor eax, eax
    jmp .Lret_ai_sun_burn_interval_148
.Lelse_ai_sun_burn_interval_152:
    mov rax, 20
.Lret_ai_sun_burn_interval_148:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl ai_panic_speed_mult_q1000
    .type ai_panic_speed_mult_q1000, @function
ai_panic_speed_mult_q1000:
    lea rax, [rdi - 6]
    cmp rax, 62
    jae .Lout_ai_panic_speed_mult_q1000
    lea rdx, [rip + .Ltbl_ai_panic_speed_mult_q1000]
    movzx eax, word ptr [rdx + rax*2]
    ret
.Lout_ai_panic_speed_mult_q1000:
    mov rax, 1000
    ret

    .globl ai_follow_start_dist
    .type ai_follow_start_dist, @function
ai_follow_start_dist:
    lea rax, [rdi - 9]
    cmp rax, 58
    jae .Lout_ai_follow_start_dist
    lea rdx, [rip + .Ltbl_ai_follow_start_dist]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_ai_follow_start_dist:
    mov rax, 6
    ret

    .globl ai_follow_stop_dist
    .type ai_follow_stop_dist, @function
ai_follow_stop_dist:
    cmp rdi, 9
    jne .Lelse_ai_follow_stop_dist_156
    mov rax, 2
    jmp .Lret_ai_follow_stop_dist_155
.Lelse_ai_follow_stop_dist_156:
    cmp rdi, 65
    je .Lortrue_ai_follow_stop_dist_158
    cmp rdi, 66
    jne .Lelse_ai_follow_stop_dist_157
.Lortrue_ai_follow_stop_dist_158:
    mov rax, 3
    jmp .Lret_ai_follow_stop_dist_155
.Lelse_ai_follow_stop_dist_157:
    cmp rdi, 10
    jne .Lelse_ai_follow_stop_dist_159
    mov rax, 3
    jmp .Lret_ai_follow_stop_dist_155
.Lelse_ai_follow_stop_dist_159:
    mov rax, 2
.Lret_ai_follow_stop_dist_155:
    ret

    .globl ai_int_sqrt
    .type ai_int_sqrt, @function
ai_int_sqrt:
    cmp rdi, 0
    jg .Lelse_ai_int_sqrt_161
    xor eax, eax
    jmp .Lret_ai_int_sqrt_160
.Lelse_ai_int_sqrt_161:
    mov rsi, rdi
    mov r11, rax
    mov r8, rsi
    add r8, 1
    mov rax, r8
    mov r10, 2
    cqo
    idiv r10
    mov r8, rax
    mov rax, r11
.Lwhile_ai_int_sqrt_162:
    cmp r8, rsi
    jge .Lendwhile_ai_int_sqrt_163
    mov rsi, r8
    mov r11, rax
    mov r8, rsi
    mov r9, rax
    mov r10, rdi
    mov rax, r10
    mov rcx, rsi
    cqo
    idiv rcx
    mov r10, rax
    mov rax, r9
    add r8, r10
    mov rax, r8
    mov r10, 2
    cqo
    idiv r10
    mov r8, rax
    mov rax, r11
    jmp .Lwhile_ai_int_sqrt_162
.Lendwhile_ai_int_sqrt_163:
    mov rax, rsi
.Lret_ai_int_sqrt_160:
    ret

    .globl ai_abs
    .type ai_abs, @function
ai_abs:
    cmp rdi, 0
    jge .Lelse_ai_abs_165
    mov rax, rdi
    neg rax
    jmp .Lret_ai_abs_164
.Lelse_ai_abs_165:
    mov rax, rdi
.Lret_ai_abs_164:
    ret

    .globl ai_atan2_deg
    .type ai_atan2_deg, @function
ai_atan2_deg:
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
    mov rdi, rbx
    call ai_abs
    mov r13, rax
    mov rdi, r12
    call ai_abs
    mov r14, rax
    cmp r13, 0
    jne .Lelse_ai_atan2_deg_167
    cmp r14, 0
    jne .Lelse_ai_atan2_deg_167
    xor eax, eax
    jmp .Lret_ai_atan2_deg_166
.Lelse_ai_atan2_deg_167:
    cmp r13, 0
    jne .Lelse_ai_atan2_deg_168
    cmp r12, 0
    jle .Lelse_ai_atan2_deg_169
    mov rax, 90
    jmp .Lret_ai_atan2_deg_166
.Lelse_ai_atan2_deg_169:
    mov rax, -90
    jmp .Lret_ai_atan2_deg_166
.Lelse_ai_atan2_deg_168:
    cmp r14, 0
    jne .Lelse_ai_atan2_deg_170
    cmp rbx, 0
    jle .Lelse_ai_atan2_deg_171
    xor eax, eax
    jmp .Lret_ai_atan2_deg_166
.Lelse_ai_atan2_deg_171:
    mov rax, 180
    jmp .Lret_ai_atan2_deg_166
.Lelse_ai_atan2_deg_170:
    mov rax, r14
    imul rax, rax, 1000
    mov r10, r13
    add r10, r14
    cqo
    idiv r10
    mov qword ptr [rbp - 48], rax
    mov r11, rax
    mov r15, qword ptr [rbp - 48]
    imul r15, r15, 90
    mov rax, r15
    mov r10, 1000
    cqo
    idiv r10
    mov r15, rax
    mov rax, r11
    cmp r12, 0
    jge .Lelse_ai_atan2_deg_172
    xor eax, eax
    sub rax, r15
    mov r15, rax
.Lelse_ai_atan2_deg_172:
    cmp rbx, 0
    jge .Lelse_ai_atan2_deg_173
    cmp r12, 0
    jl .Lelse_ai_atan2_deg_174
    mov rax, 180
    sub rax, r15
    jmp .Lret_ai_atan2_deg_166
.Lelse_ai_atan2_deg_174:
    mov rax, -180
    sub rax, r15
    jmp .Lret_ai_atan2_deg_166
.Lelse_ai_atan2_deg_173:
    mov rax, r15
.Lret_ai_atan2_deg_166:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl ai_target_score
    .type ai_target_score, @function
ai_target_score:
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
    cmp qword ptr [rbp - 48], 0
    jne .Lelse_ai_target_score_176
    xor eax, eax
    jmp .Lret_ai_target_score_175
.Lelse_ai_target_score_176:
    mov r14, 10
    mov rdi, rbx
    call ai_follow_range
    mov r15, rax
    mov rax, r12
    push rax
    mov rax, r15
    imul rax, r15
    mov rcx, rax
    pop rax
    cmp rax, rcx
    jg .Lelse_ai_target_score_177
    add r14, 15
.Lelse_ai_target_score_177:
    mov rax, r12
    push rax
    mov rax, r15
    mov r10, 2
    cqo
    idiv r10
    mov rcx, rax
    mov r10, r15
    mov rax, r10
    mov r11, 2
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    imul rax, r10
    mov rcx, rax
    pop rax
    cmp rax, rcx
    jg .Lelse_ai_target_score_178
    add r14, 10
.Lelse_ai_target_score_178:
    mov rdi, rbx
    call ai_is_neutral
    cmp rax, 0
    je .Lelse_ai_target_score_179
    cmp r13, 0
    jle .Lelse_ai_target_score_180
    add r14, 20
    jmp .Lendif_ai_target_score_181
.Lelse_ai_target_score_180:
    sub r14, 10
.Lendif_ai_target_score_181:
.Lelse_ai_target_score_179:
    mov rdi, rbx
    call ai_is_undead
    cmp rax, 0
    je .Lelse_ai_target_score_182
    add r14, 5
.Lelse_ai_target_score_182:
    cmp r13, 10
    jle .Lelse_ai_target_score_183
    add r14, 5
.Lelse_ai_target_score_183:
    mov rax, r14
.Lret_ai_target_score_175:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl ai_wander_target
    .type ai_wander_target, @function
ai_wander_target:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 40
    mov qword ptr [rbp - 48], rdi
    mov qword ptr [rbp - 56], rsi
    mov qword ptr [rbp - 64], rdx
    mov rbx, rcx
    mov r12, r8
    cmp r12, 0
    jne .Lelse_ai_wander_target_185
    xor eax, eax
    jmp .Lret_ai_wander_target_184
.Lelse_ai_wander_target_185:
    cmp rbx, 1
    jge .Lelse_ai_wander_target_186
    mov rbx, 1
.Lelse_ai_wander_target_186:
    cmp rbx, 64
    jle .Lelse_ai_wander_target_187
    mov rbx, 64
.Lelse_ai_wander_target_187:
    mov r13, qword ptr [rbp - 48]
    mov r10, 25214903917
    imul r13, r10
    add r13, 11
    mov rax, r13
    and rax, 65535
    mov r13, rax
    mov r11, rax
    mov r14, r13
    mov rax, r14
    mov r10, rbx
    imul r10, r10, 2
    add r10, 1
    cqo
    idiv r10
    mov r14, rdx
    mov rax, r11
    sub r14, rbx
    mov rax, r13
    mov r10, 25214903917
    imul rax, r10
    add rax, 11
    mov r13, rax
    mov rax, r13
    and rax, 65535
    mov r13, rax
    mov r11, rax
    mov r15, r13
    mov rax, r15
    mov r10, rbx
    imul r10, r10, 2
    add r10, 1
    cqo
    idiv r10
    mov r15, rdx
    mov rax, r11
    sub r15, rbx
    mov rax, qword ptr [rbp - 56]
    add rax, r14
    mov qword ptr [rbp - 72], rax
    mov rax, qword ptr [rbp - 64]
    add rax, r15
    mov qword ptr [rbp - 80], rax
    mov rax, r12
    push rax
    mov rax, qword ptr [rbp - 72]
    mov rcx, rax
    pop rax
    mov dword ptr [rax], ecx
    mov rax, r12
    add rax, 4
    push rax
    mov rax, qword ptr [rbp - 80]
    mov rcx, rax
    pop rax
    mov dword ptr [rax], ecx
    mov rax, 1
.Lret_ai_wander_target_184:
    add rsp, 40
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl ai_panic_ticks
    .type ai_panic_ticks, @function
ai_panic_ticks:
    cmp rsi, 0
    jg .Lelse_ai_panic_ticks_189
    xor eax, eax
    jmp .Lret_ai_panic_ticks_188
.Lelse_ai_panic_ticks_189:
    mov r11, rax
    mov r8, rdi
    mov rax, r8
    mov r10, 200
    cqo
    idiv r10
    mov r8, rdx
    mov rax, r11
    cmp r8, 0
    jge .Lelse_ai_panic_ticks_190
    neg r8
.Lelse_ai_panic_ticks_190:
    mov rax, rsi
    add rax, r8
.Lret_ai_panic_ticks_188:
    ret

    .globl ai_leash_distance
    .type ai_leash_distance, @function
ai_leash_distance:
    push rbx
    mov rbx, rdi
    cmp rbx, 10
    jne .Lelse_ai_leash_distance_192
    mov rax, 16
    jmp .Lret_ai_leash_distance_191
.Lelse_ai_leash_distance_192:
    cmp rbx, 11
    jne .Lelse_ai_leash_distance_193
    mov rax, 16
    jmp .Lret_ai_leash_distance_191
.Lelse_ai_leash_distance_193:
    mov rdi, rbx
    call ai_is_tameable
    cmp rax, 0
    je .Lelse_ai_leash_distance_194
    mov rax, 10
    jmp .Lret_ai_leash_distance_191
.Lelse_ai_leash_distance_194:
    mov rax, 16
.Lret_ai_leash_distance_191:
    pop rbx
    ret

    .globl ai_tame_chance_q1000
    .type ai_tame_chance_q1000, @function
ai_tame_chance_q1000:
    cmp rsi, 0
    jne .Lelse_ai_tame_chance_q1000_196
    xor eax, eax
    jmp .Lret_ai_tame_chance_q1000_195
.Lelse_ai_tame_chance_q1000_196:
    lea rax, [rdi - 9]
    cmp rax, 56
    jae .Lswout_ai_tame_chance_q1000_197
    lea rdx, [rip + .Ltbl_ai_tame_chance_q1000_15]
    movzx eax, word ptr [rdx + rax*2]
    jmp .Lret_ai_tame_chance_q1000_195
.Lswout_ai_tame_chance_q1000_197:
    xor eax, eax
    jmp .Lret_ai_tame_chance_q1000_195
.Lret_ai_tame_chance_q1000_195:
    ret

    .globl ai_breed_cooldown
    .type ai_breed_cooldown, @function
ai_breed_cooldown:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call ai_is_breedable
    cmp rax, 0
    jne .Lelse_ai_breed_cooldown_199
    xor eax, eax
    jmp .Lret_ai_breed_cooldown_198
.Lelse_ai_breed_cooldown_199:
    mov rax, 6000
.Lret_ai_breed_cooldown_198:
    pop rbx
    ret

    .globl ai_attack_reach
    .type ai_attack_reach, @function
ai_attack_reach:
    lea rax, [rdi - 3]
    cmp rax, 20
    jae .Lout_ai_attack_reach
    lea rdx, [rip + .Ltbl_ai_attack_reach]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_ai_attack_reach:
    mov rax, 2
    ret

    .globl ai_knockback_out
    .type ai_knockback_out, @function
ai_knockback_out:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 40
    mov qword ptr [rbp - 48], rdi
    mov qword ptr [rbp - 56], rsi
    mov qword ptr [rbp - 64], rdx
    mov qword ptr [rbp - 72], rcx
    mov qword ptr [rbp - 80], r8
    mov rbx, r9
    cmp rbx, 0
    jne .Lelse_ai_knockback_out_202
    xor eax, eax
    jmp .Lret_ai_knockback_out_201
.Lelse_ai_knockback_out_202:
    mov r12, qword ptr [rbp - 64]
    sub r12, qword ptr [rbp - 48]
    mov r13, qword ptr [rbp - 72]
    sub r13, qword ptr [rbp - 56]
    mov rdi, r12
    imul rdi, r12
    mov r10, r13
    imul r10, r13
    add rdi, r10
    call ai_int_sqrt
    mov r14, rax
    cmp r14, 0
    jne .Lelse_ai_knockback_out_203
    mov rax, rbx
    push rax
    xor eax, eax
    mov rcx, rax
    pop rax
    mov dword ptr [rax], ecx
    mov rax, rbx
    add rax, 4
    push rax
    xor eax, eax
    mov rcx, rax
    pop rax
    mov dword ptr [rax], ecx
    xor eax, eax
    jmp .Lret_ai_knockback_out_201
.Lelse_ai_knockback_out_203:
    mov r11, rax
    mov r15, r12
    imul r15, r15, 1000
    mov rax, r15
    mov r10, r14
    cqo
    idiv r10
    mov r15, rax
    mov rax, r11
    mov rax, rbx
    push rax
    mov rax, r15
    imul rax, qword ptr [rbp - 80]
    mov r10, 1000
    cqo
    idiv r10
    mov rcx, rax
    pop rax
    mov dword ptr [rax], ecx
    mov r11, rax
    mov r15, r13
    imul r15, r15, 1000
    mov rax, r15
    mov r10, r14
    cqo
    idiv r10
    mov r15, rax
    mov rax, r11
    mov rax, rbx
    add rax, 4
    push rax
    mov rax, r15
    imul rax, qword ptr [rbp - 80]
    mov r10, 1000
    cqo
    idiv r10
    mov rcx, rax
    pop rax
    mov dword ptr [rax], ecx
    mov rax, 1
.Lret_ai_knockback_out_201:
    add rsp, 40
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl ai_eye_height_q1000
    .type ai_eye_height_q1000, @function
ai_eye_height_q1000:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call ai_is_aquatic
    cmp rax, 0
    je .Lelse_ai_eye_height_q1000_205
    mov rax, 300
    jmp .Lret_ai_eye_height_q1000_204
.Lelse_ai_eye_height_q1000_205:
    lea rax, [rbx - 6]
    cmp rax, 17
    jae .Lswout_ai_eye_height_q1000_206
    lea rdx, [rip + .Ltbl_ai_eye_height_q1000_17]
    movzx eax, word ptr [rdx + rax*2]
    jmp .Lret_ai_eye_height_q1000_204
.Lswout_ai_eye_height_q1000_206:
    mov rax, 1600
    jmp .Lret_ai_eye_height_q1000_204
.Lret_ai_eye_height_q1000_204:
    pop rbx
    ret

    .globl ai_hitbox_width_q1000
    .type ai_hitbox_width_q1000, @function
ai_hitbox_width_q1000:
    lea rax, [rdi - 5]
    cmp rax, 18
    jae .Lout_ai_hitbox_width_q1000
    lea rdx, [rip + .Ltbl_ai_hitbox_width_q1000]
    movzx eax, word ptr [rdx + rax*2]
    ret
.Lout_ai_hitbox_width_q1000:
    mov rax, 600
    ret

    .globl ai_hitbox_height_q1000
    .type ai_hitbox_height_q1000, @function
ai_hitbox_height_q1000:
    lea rax, [rdi - 5]
    cmp rax, 18
    jae .Lout_ai_hitbox_height_q1000
    lea rdx, [rip + .Ltbl_ai_hitbox_height_q1000]
    movzx eax, word ptr [rdx + rax*2]
    ret
.Lout_ai_hitbox_height_q1000:
    mov rax, 1800
    ret

.section .rodata

.Ltbl_ai_is_undead:
    .byte 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1
    .byte 1
.Ltbl_ai_is_illager:
    .byte 1, 1, 1, 1, 1
.Ltbl_ai_is_aquatic:
    .byte 1, 1, 1, 1, 1, 1, 1, 1
.Ltbl_ai_is_flying:
    .byte 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1
.Ltbl_ai_is_neutral:
    .byte 1, 0, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1
.Ltbl_ai_is_tameable:
    .byte 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1
.Ltbl_ai_is_breedable:
    .byte 1, 1, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1
.Ltbl_ai_fire_immune:
    .byte 1, 1, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 1, 1
.Ltbl_ai_health:
    .word 16, 40, 16, 10, 10, 10, 16, 20, 100, 20, 10, 20, 20, 20, 20, 20, 20, 500, 300, 200, 20, 20, 20, 20
    .word 20, 20, 20, 20, 20, 20, 20, 20, 20, 20, 20, 20, 20, 20, 20, 20, 20, 20, 20, 20, 20, 20, 20, 10
    .word 30
.Ltbl_ai_armor:
    .byte 2, 2, 0, 2, 0, 0, 0, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 0, 8, 4
.Ltbl_ai_knockback_resist_q1000:
    .word 500, 0, 0, 0, 0, 0, 1000, 0, 0, 0, 0, 0, 0, 0, 0, 1000, 1000, 1000, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 600
.Ltbl_ai_attack_cooldown:
    .byte 20, 20, 20, 16, 20, 20, 20, 20, 20, 20, 20, 20, 20, 20, 20, 20, 20, 20, 20, 20, 40, 40, 20
.Ltbl_ai_tempt_range:
    .byte 10, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10, 10
.Ltbl_ai_panic_speed_mult_q1000:
    .word 2100, 2100, 2100, 1000, 1600, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000
    .word 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000
    .word 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1900, 1900, 1900
.Ltbl_ai_follow_start_dist:
    .byte 10, 8, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6
    .byte 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 10, 10
.Ltbl_ai_tame_chance_q1000_15:
    .word 330, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 500, 250, 250
.Ltbl_ai_attack_reach:
    .byte 2, 2, 2, 2, 2, 2, 2, 2, 3, 2, 8, 2, 2, 2, 2, 2, 2, 3, 4, 8
.Ltbl_ai_eye_height_q1000_17:
    .word 1300, 1300, 1300, 1600, 1600, 2400, 1600, 1600, 1600, 1600, 1600, 1600, 1600, 1600, 3100, 3000, 6000
.Ltbl_ai_hitbox_width_q1000:
    .word 520, 900, 900, 600, 600, 600, 1400, 600, 4000, 600, 600, 600, 600, 600, 600, 900, 900, 16000
.Ltbl_ai_hitbox_height_q1000:
    .word 520, 1400, 1400, 1800, 1800, 1800, 2700, 1800, 4000, 1800, 1800, 1800, 1800, 1800, 1800, 2900, 3500, 8000

.section .note.GNU-stack,"",@progbits
