.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl loot_luck_bonus
    .type loot_luck_bonus, @function
loot_luck_bonus:
    cmp rdi, 0
    jg .Lelse_loot_luck_bonus_2
    xor eax, eax
    jmp .Lret_loot_luck_bonus_1
.Lelse_loot_luck_bonus_2:
    cmp rsi, 0
    jg .Lelse_loot_luck_bonus_3
    xor eax, eax
    jmp .Lret_loot_luck_bonus_1
.Lelse_loot_luck_bonus_3:
    mov r8, rsi
    imul r8, rdi
    mov rax, r8
    imul rax, rax, 10
    mov r10, 1000
    cqo
    idiv r10
.Lret_loot_luck_bonus_1:
    ret

    .globl loot_effective_weight
    .type loot_effective_weight, @function
loot_effective_weight:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    cmp rbx, 0
    jg .Lelse_loot_effective_weight_5
    xor eax, eax
    jmp .Lret_loot_effective_weight_4
.Lelse_loot_effective_weight_5:
    mov rax, rbx
    push rax
    mov rdi, r13
    mov rsi, r12
    sub rsp, 8
    call loot_luck_bonus
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r14, rax
    cmp r14, 1
    jge .Lelse_loot_effective_weight_6
    mov rax, 1
    jmp .Lret_loot_effective_weight_4
.Lelse_loot_effective_weight_6:
    mov rax, r14
.Lret_loot_effective_weight_4:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl loot_weight_pick
    .type loot_weight_pick, @function
loot_weight_pick:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 40
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    cmp rbx, 0
    jne .Lelse_loot_weight_pick_8
    mov rax, -1
    jmp .Lret_loot_weight_pick_7
.Lelse_loot_weight_pick_8:
    cmp r12, 0
    jg .Lelse_loot_weight_pick_9
    mov rax, -1
    jmp .Lret_loot_weight_pick_7
.Lelse_loot_weight_pick_9:
    xor r15d, r15d
    xor r14d, r14d
.Lwhile_loot_weight_pick_10:
    cmp r14, r12
    jge .Lendwhile_loot_weight_pick_11
    mov rax, rbx
    mov r10, r14
    imul r10, r10, 12
    add rax, r10
    mov eax, dword ptr [rax]
    mov qword ptr [rbp - 56], rax
    mov rax, rbx
    mov r10, r14
    imul r10, r10, 12
    add rax, r10
    add rax, 4
    mov eax, dword ptr [rax]
    mov qword ptr [rbp - 64], rax
    mov rax, rbx
    mov r10, r14
    imul r10, r10, 12
    add rax, r10
    add rax, 8
    mov eax, dword ptr [rax]
    mov qword ptr [rbp - 72], rax
    mov rax, r15
    push rax
    mov rdi, qword ptr [rbp - 56]
    mov rsi, qword ptr [rbp - 64]
    mov rdx, qword ptr [rbp - 72]
    sub rsp, 8
    call loot_effective_weight
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r15, rax
    add r14, 1
    jmp .Lwhile_loot_weight_pick_10
.Lendwhile_loot_weight_pick_11:
    cmp r15, 0
    jg .Lelse_loot_weight_pick_12
    mov rax, -1
    jmp .Lret_loot_weight_pick_7
.Lelse_loot_weight_pick_12:
    mov rax, r13
    mov r10, r15
    cqo
    idiv r10
    mov rax, rdx
    mov r13, rax
    cmp r13, 0
    jge .Lelse_loot_weight_pick_13
    neg r13
.Lelse_loot_weight_pick_13:
    xor eax, eax
    mov qword ptr [rbp - 48], rax
    xor r14d, r14d
.Lwhile_loot_weight_pick_14:
    cmp r14, r12
    jge .Lendwhile_loot_weight_pick_15
    mov rax, rbx
    mov r10, r14
    imul r10, r10, 12
    add rax, r10
    mov eax, dword ptr [rax]
    mov qword ptr [rbp - 56], rax
    mov rax, rbx
    mov r10, r14
    imul r10, r10, 12
    add rax, r10
    add rax, 4
    mov eax, dword ptr [rax]
    mov qword ptr [rbp - 64], rax
    mov rax, rbx
    mov r10, r14
    imul r10, r10, 12
    add rax, r10
    add rax, 8
    mov eax, dword ptr [rax]
    mov qword ptr [rbp - 72], rax
    mov rax, qword ptr [rbp - 48]
    push rax
    mov rdi, qword ptr [rbp - 56]
    mov rsi, qword ptr [rbp - 64]
    mov rdx, qword ptr [rbp - 72]
    sub rsp, 8
    call loot_effective_weight
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov qword ptr [rbp - 48], rax
    cmp r13, qword ptr [rbp - 48]
    jge .Lelse_loot_weight_pick_16
    mov rax, r14
    jmp .Lret_loot_weight_pick_7
.Lelse_loot_weight_pick_16:
    add r14, 1
    jmp .Lwhile_loot_weight_pick_14
.Lendwhile_loot_weight_pick_15:
    mov rax, r12
    sub rax, 1
.Lret_loot_weight_pick_7:
    add rsp, 40
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl loot_rolls
    .type loot_rolls, @function
loot_rolls:
    push rbx
    push r12
    push r13
    mov r8, rdx
    mov r9, rcx
    cmp rdi, 0
    jge .Lelse_loot_rolls_18
    xor edi, edi
.Lelse_loot_rolls_18:
    cmp rsi, rdi
    jge .Lelse_loot_rolls_19
    mov rsi, rdi
.Lelse_loot_rolls_19:
    mov r13, rsi
    sub r13, rdi
    add r13, 1
    mov r11, rax
    mov rbx, r8
    mov rax, rbx
    mov r10, r13
    cqo
    idiv r10
    mov rbx, rdx
    mov rax, r11
    cmp rbx, 0
    jge .Lelse_loot_rolls_20
    neg rbx
.Lelse_loot_rolls_20:
    mov r12, rdi
    add r12, rbx
    cmp r9, 0
    jle .Lelse_loot_rolls_21
    mov rax, r12
    mov rcx, rax
    mov r10, r9
    mov rax, r10
    mov r11, 4
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add rax, r10
    mov r12, rax
.Lelse_loot_rolls_21:
    mov rax, r12
.Lret_loot_rolls_17:
    pop r13
    pop r12
    pop rbx
    ret

    .globl loot_bonus_rolls
    .type loot_bonus_rolls, @function
loot_bonus_rolls:
    cmp rsi, 0
    jg .Lelse_loot_bonus_rolls_23
    xor eax, eax
    jmp .Lret_loot_bonus_rolls_22
.Lelse_loot_bonus_rolls_23:
    cmp rdi, 0
    jg .Lelse_loot_bonus_rolls_24
    xor eax, eax
    jmp .Lret_loot_bonus_rolls_22
.Lelse_loot_bonus_rolls_24:
    mov r11, rax
    mov r8, rdi
    imul r8, r8, 1000
    mov rax, r8
    mov r10, rsi
    cqo
    idiv r10
    mov r8, rax
    mov rax, r11
    mov rax, r8
.Lret_loot_bonus_rolls_22:
    ret

    .globl loot_stack_count
    .type loot_stack_count, @function
loot_stack_count:
    push rbx
    mov r8, rdx
    cmp rdi, 0
    jge .Lelse_loot_stack_count_26
    xor edi, edi
.Lelse_loot_stack_count_26:
    cmp rsi, rdi
    jge .Lelse_loot_stack_count_27
    mov rsi, rdi
.Lelse_loot_stack_count_27:
    mov rbx, rsi
    sub rbx, rdi
    add rbx, 1
    mov r11, rax
    mov r9, r8
    mov rax, r9
    mov r10, rbx
    cqo
    idiv r10
    mov r9, rdx
    mov rax, r11
    cmp r9, 0
    jge .Lelse_loot_stack_count_28
    neg r9
.Lelse_loot_stack_count_28:
    mov rax, rdi
    add rax, r9
.Lret_loot_stack_count_25:
    pop rbx
    ret

    .globl loot_chance_hit
    .type loot_chance_hit, @function
loot_chance_hit:
    mov r8, rdi
    mov r10, rsi
    imul r10, r10, 10
    add r8, r10
    cmp r8, 0
    jg .Lelse_loot_chance_hit_30
    xor eax, eax
    jmp .Lret_loot_chance_hit_29
.Lelse_loot_chance_hit_30:
    cmp r8, 1000
    jl .Lelse_loot_chance_hit_31
    mov rax, 1
    jmp .Lret_loot_chance_hit_29
.Lelse_loot_chance_hit_31:
    xor eax, eax
.Lret_loot_chance_hit_29:
    ret

    .globl loot_quality_roll
    .type loot_quality_roll, @function
loot_quality_roll:
    cmp rdi, 0
    jge .Lelse_loot_quality_roll_33
    xor eax, eax
    jmp .Lret_loot_quality_roll_32
.Lelse_loot_quality_roll_33:
    cmp rsi, 0
    jg .Lelse_loot_quality_roll_34
    mov rax, rdi
    jmp .Lret_loot_quality_roll_32
.Lelse_loot_quality_roll_34:
    mov rax, rdi
    mov r10, rsi
    imul r10, r10, 2
    add rax, r10
.Lret_loot_quality_roll_32:
    ret

    .globl loot_fortune_bonus
    .type loot_fortune_bonus, @function
loot_fortune_bonus:
    mov r8, rdx
    cmp rdi, 0
    jg .Lelse_loot_fortune_bonus_36
    mov rax, 1
    jmp .Lret_loot_fortune_bonus_35
.Lelse_loot_fortune_bonus_36:
    cmp rdi, 3
    jle .Lelse_loot_fortune_bonus_37
    mov rdi, 3
.Lelse_loot_fortune_bonus_37:
    cmp r8, 0
    jg .Lelse_loot_fortune_bonus_38
    mov rax, 1
    jmp .Lret_loot_fortune_bonus_35
.Lelse_loot_fortune_bonus_38:
    mov r11, rax
    mov r9, rsi
    mov rax, r9
    mov r10, rdi
    add r10, 2
    cqo
    idiv r10
    mov r9, rdx
    mov rax, r11
    cmp r9, 0
    jge .Lelse_loot_fortune_bonus_39
    neg r9
.Lelse_loot_fortune_bonus_39:
    add r9, 1
    cmp r9, r8
    jle .Lelse_loot_fortune_bonus_40
    mov r9, r8
.Lelse_loot_fortune_bonus_40:
    mov rax, r9
.Lret_loot_fortune_bonus_35:
    ret

    .globl loot_looting_bonus
    .type loot_looting_bonus, @function
loot_looting_bonus:
    mov r8, rdx
    cmp rdi, 0
    jg .Lelse_loot_looting_bonus_42
    xor eax, eax
    jmp .Lret_loot_looting_bonus_41
.Lelse_loot_looting_bonus_42:
    mov r11, rax
    mov r9, rsi
    mov rax, r9
    mov r10, rdi
    add r10, 1
    cqo
    idiv r10
    mov r9, rdx
    mov rax, r11
    cmp r9, 0
    jge .Lelse_loot_looting_bonus_43
    neg r9
.Lelse_loot_looting_bonus_43:
    cmp r9, rdi
    jne .Lelse_loot_looting_bonus_44
    mov rax, 1
    jmp .Lret_loot_looting_bonus_41
.Lelse_loot_looting_bonus_44:
    cmp r8, 0
    jle .Lelse_loot_looting_bonus_45
    mov rax, r9
    imul rax, rax, 1000
    mov r10, rdi
    cqo
    idiv r10
    cmp rax, r8
    jge .Lelse_loot_looting_bonus_45
    mov rax, 1
    jmp .Lret_loot_looting_bonus_41
.Lelse_loot_looting_bonus_45:
    xor eax, eax
.Lret_loot_looting_bonus_41:
    ret

    .globl loot_fishing_wait
    .type loot_fishing_wait, @function
loot_fishing_wait:
    push rbx
    push r12
    push r13
    mov r8, rdx
    mov rbx, 100
    mov r9, 600
    cmp rdi, 0
    je .Lelse_loot_fishing_wait_47
    mov r9, 300
.Lelse_loot_fishing_wait_47:
    cmp rsi, 0
    jle .Lelse_loot_fishing_wait_48
    mov rax, r9
    mov r10, rsi
    imul r10, r10, 10
    sub rax, r10
    mov r9, rax
.Lelse_loot_fishing_wait_48:
    cmp r9, rbx
    jge .Lelse_loot_fishing_wait_49
    mov r9, rbx
.Lelse_loot_fishing_wait_49:
    mov r13, r9
    sub r13, rbx
    add r13, 1
    mov r11, rax
    mov r12, r8
    mov rax, r12
    mov r10, r13
    cqo
    idiv r10
    mov r12, rdx
    mov rax, r11
    cmp r12, 0
    jge .Lelse_loot_fishing_wait_50
    neg r12
.Lelse_loot_fishing_wait_50:
    mov rax, rbx
    add rax, r12
.Lret_loot_fishing_wait_46:
    pop r13
    pop r12
    pop rbx
    ret

    .globl loot_fishing_category
    .type loot_fishing_category, @function
loot_fishing_category:
    cmp rdi, 850
    jge .Lelse_loot_fishing_category_52
    xor eax, eax
    jmp .Lret_loot_fishing_category_51
.Lelse_loot_fishing_category_52:
    cmp rdi, 950
    jge .Lelse_loot_fishing_category_53
    mov rax, 1
    jmp .Lret_loot_fishing_category_51
.Lelse_loot_fishing_category_53:
    cmp rdi, 985
    jge .Lelse_loot_fishing_category_54
    mov rax, 2
    jmp .Lret_loot_fishing_category_51
.Lelse_loot_fishing_category_54:
    mov rax, 3
.Lret_loot_fishing_category_51:
    ret

    .globl loot_fishing_rarity
    .type loot_fishing_rarity, @function
loot_fishing_rarity:
    mov r8, rdi
    cmp rsi, 0
    jle .Lelse_loot_fishing_rarity_56
    mov rax, r8
    mov r10, rsi
    imul r10, r10, 10
    add rax, r10
    mov r8, rax
.Lelse_loot_fishing_rarity_56:
    cmp r8, 850
    jge .Lelse_loot_fishing_rarity_57
    xor eax, eax
    jmp .Lret_loot_fishing_rarity_55
.Lelse_loot_fishing_rarity_57:
    cmp r8, 950
    jge .Lelse_loot_fishing_rarity_58
    mov rax, 1
    jmp .Lret_loot_fishing_rarity_55
.Lelse_loot_fishing_rarity_58:
    cmp r8, 985
    jge .Lelse_loot_fishing_rarity_59
    mov rax, 2
    jmp .Lret_loot_fishing_rarity_55
.Lelse_loot_fishing_rarity_59:
    mov rax, 3
.Lret_loot_fishing_rarity_55:
    ret

    .globl loot_fishing_xp
    .type loot_fishing_xp, @function
loot_fishing_xp:
    cmp rdi, 0
    je .Lswcase_loot_fishing_xp_61
    cmp rdi, 1
    je .Lswcase_loot_fishing_xp_62
    cmp rdi, 2
    je .Lswcase_loot_fishing_xp_63
    mov rax, 10
    jmp .Lret_loot_fishing_xp_60
.Lswcase_loot_fishing_xp_61:
    mov rax, 1
    jmp .Lret_loot_fishing_xp_60
.Lswcase_loot_fishing_xp_62:
    mov rax, 5
    jmp .Lret_loot_fishing_xp_60
.Lswcase_loot_fishing_xp_63:
    mov rax, 10
    jmp .Lret_loot_fishing_xp_60
.Lret_loot_fishing_xp_60:
    ret

    .globl loot_smelt_xp
    .type loot_smelt_xp, @function
loot_smelt_xp:
    cmp rdi, 6
    jae .Lout_loot_smelt_xp
    lea rdx, [rip + .Ltbl_loot_smelt_xp]
    movzx eax, byte ptr [rdx + rdi]
    ret
.Lout_loot_smelt_xp:
    xor eax, eax
    ret

    .globl loot_cook_time
    .type loot_cook_time, @function
loot_cook_time:
    cmp rdi, 0
    je .Lswcase_loot_cook_time_66
    cmp rdi, 1
    je .Lswcase_loot_cook_time_67
    cmp rdi, 2
    je .Lswcase_loot_cook_time_68
    mov rax, 200
    jmp .Lret_loot_cook_time_65
.Lswcase_loot_cook_time_66:
    mov rax, 200
    jmp .Lret_loot_cook_time_65
.Lswcase_loot_cook_time_67:
    mov rax, 100
    jmp .Lret_loot_cook_time_65
.Lswcase_loot_cook_time_68:
    mov rax, 600
    jmp .Lret_loot_cook_time_65
.Lret_loot_cook_time_65:
    ret

    .globl loot_cook_xp_multiplier
    .type loot_cook_xp_multiplier, @function
loot_cook_xp_multiplier:
    cmp rdi, 1
    jne .Lelse_loot_cook_xp_multiplier_70
    mov rax, 2
    jmp .Lret_loot_cook_xp_multiplier_69
.Lelse_loot_cook_xp_multiplier_70:
    mov rax, 1
.Lret_loot_cook_xp_multiplier_69:
    ret

    .globl loot_chest_rolls
    .type loot_chest_rolls, @function
loot_chest_rolls:
    cmp rdi, 0
    jg .Lelse_loot_chest_rolls_72
    mov rax, 3
    jmp .Lret_loot_chest_rolls_71
.Lelse_loot_chest_rolls_72:
    cmp rdi, 1
    je .Lswcase_loot_chest_rolls_73
    cmp rdi, 2
    je .Lswcase_loot_chest_rolls_74
    cmp rdi, 3
    je .Lswcase_loot_chest_rolls_75
    mov rax, 12
    jmp .Lret_loot_chest_rolls_71
.Lswcase_loot_chest_rolls_73:
    mov rax, 5
    jmp .Lret_loot_chest_rolls_71
.Lswcase_loot_chest_rolls_74:
    mov rax, 7
    jmp .Lret_loot_chest_rolls_71
.Lswcase_loot_chest_rolls_75:
    mov rax, 10
    jmp .Lret_loot_chest_rolls_71
.Lret_loot_chest_rolls_71:
    ret

    .globl loot_chest_luck_quality
    .type loot_chest_luck_quality, @function
loot_chest_luck_quality:
    cmp rdi, 0
    jg .Lelse_loot_chest_luck_quality_77
    xor eax, eax
    jmp .Lret_loot_chest_luck_quality_76
.Lelse_loot_chest_luck_quality_77:
    cmp rdi, 1
    je .Lswcase_loot_chest_luck_quality_78
    cmp rdi, 2
    je .Lswcase_loot_chest_luck_quality_79
    cmp rdi, 3
    je .Lswcase_loot_chest_luck_quality_80
    mov rax, 5
    jmp .Lret_loot_chest_luck_quality_76
.Lswcase_loot_chest_luck_quality_78:
    mov rax, 1
    jmp .Lret_loot_chest_luck_quality_76
.Lswcase_loot_chest_luck_quality_79:
    mov rax, 2
    jmp .Lret_loot_chest_luck_quality_76
.Lswcase_loot_chest_luck_quality_80:
    mov rax, 3
    jmp .Lret_loot_chest_luck_quality_76
.Lret_loot_chest_luck_quality_76:
    ret

    .globl loot_shears_bonus
    .type loot_shears_bonus, @function
loot_shears_bonus:
    cmp rsi, 0
    je .Lelse_loot_shears_bonus_82
    mov rax, 1
    jmp .Lret_loot_shears_bonus_81
.Lelse_loot_shears_bonus_82:
    cmp rdi, 2
    jne .Lelse_loot_shears_bonus_83
    mov rax, 1
    jmp .Lret_loot_shears_bonus_81
.Lelse_loot_shears_bonus_83:
    xor eax, eax
.Lret_loot_shears_bonus_81:
    ret

    .globl loot_affinity_boost
    .type loot_affinity_boost, @function
loot_affinity_boost:
    cmp rdi, 0
    jg .Lelse_loot_affinity_boost_85
    xor eax, eax
    jmp .Lret_loot_affinity_boost_84
.Lelse_loot_affinity_boost_85:
    cmp rsi, 0
    jge .Lelse_loot_affinity_boost_86
    xor eax, eax
    jmp .Lret_loot_affinity_boost_84
.Lelse_loot_affinity_boost_86:
    cmp rdi, 10
    jle .Lelse_loot_affinity_boost_87
    mov rdi, 10
.Lelse_loot_affinity_boost_87:
    mov rax, rdi
.Lret_loot_affinity_boost_84:
    ret

    .globl loot_rare_weight_bonus
    .type loot_rare_weight_bonus, @function
loot_rare_weight_bonus:
    cmp rdi, 0
    jg .Lelse_loot_rare_weight_bonus_89
    xor eax, eax
    jmp .Lret_loot_rare_weight_bonus_88
.Lelse_loot_rare_weight_bonus_89:
    cmp rsi, 0
    jg .Lelse_loot_rare_weight_bonus_90
    mov rax, rdi
    jmp .Lret_loot_rare_weight_bonus_88
.Lelse_loot_rare_weight_bonus_90:
    mov r8, rdi
    mov r10, rsi
    imul r10, r10, 2
    add r8, r10
    mov rax, r8
.Lret_loot_rare_weight_bonus_88:
    ret

    .globl loot_nugget_count
    .type loot_nugget_count, @function
loot_nugget_count:
    cmp rdi, 0
    jg .Lelse_loot_nugget_count_92
    xor eax, eax
    jmp .Lret_loot_nugget_count_91
.Lelse_loot_nugget_count_92:
    cmp rdi, 64
    jle .Lelse_loot_nugget_count_93
    mov rdi, 64
.Lelse_loot_nugget_count_93:
    mov rax, rdi
    imul rax, rax, 9
.Lret_loot_nugget_count_91:
    ret

    .globl loot_ingot_from_nuggets
    .type loot_ingot_from_nuggets, @function
loot_ingot_from_nuggets:
    cmp rdi, 9
    jge .Lelse_loot_ingot_from_nuggets_95
    xor eax, eax
    jmp .Lret_loot_ingot_from_nuggets_94
.Lelse_loot_ingot_from_nuggets_95:
    mov rax, rdi
    mov r10, 9
    cqo
    idiv r10
.Lret_loot_ingot_from_nuggets_94:
    ret

    .globl loot_armor_drop_chance
    .type loot_armor_drop_chance, @function
loot_armor_drop_chance:
    mov r8, 50
    mov r10, rdi
    imul r10, r10, 50
    add r8, r10
    cmp rsi, 0
    jle .Lelse_loot_armor_drop_chance_97
    mov rax, r8
    mov r10, rsi
    imul r10, r10, 20
    add rax, r10
    mov r8, rax
.Lelse_loot_armor_drop_chance_97:
    cmp r8, 1000
    jle .Lelse_loot_armor_drop_chance_98
    mov r8, 1000
.Lelse_loot_armor_drop_chance_98:
    mov rax, r8
.Lret_loot_armor_drop_chance_96:
    ret

    .globl loot_wither_skull_chance
    .type loot_wither_skull_chance, @function
loot_wither_skull_chance:
    mov rsi, 25
    mov r10, rdi
    imul r10, r10, 10
    add rsi, r10
    cmp rsi, 1000
    jle .Lelse_loot_wither_skull_chance_100
    mov rsi, 1000
.Lelse_loot_wither_skull_chance_100:
    mov rax, rsi
.Lret_loot_wither_skull_chance_99:
    ret

    .globl loot_extra_drop_chance
    .type loot_extra_drop_chance, @function
loot_extra_drop_chance:
    cmp rdi, 0
    jg .Lelse_loot_extra_drop_chance_102
    mov rax, rsi
    jmp .Lret_loot_extra_drop_chance_101
.Lelse_loot_extra_drop_chance_102:
    cmp rdi, 3
    jle .Lelse_loot_extra_drop_chance_103
    mov rdi, 3
.Lelse_loot_extra_drop_chance_103:
    mov r8, rsi
    mov r10, rdi
    imul r10, r10, 50
    add r8, r10
    cmp r8, 1000
    jle .Lelse_loot_extra_drop_chance_104
    mov r8, 1000
.Lelse_loot_extra_drop_chance_104:
    mov rax, r8
.Lret_loot_extra_drop_chance_101:
    ret

.section .rodata

.Ltbl_loot_smelt_xp:
    .byte 1, 2, 3, 5, 10, 20

.section .note.GNU-stack,"",@progbits
