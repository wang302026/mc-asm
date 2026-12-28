.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl an_max
    .type an_max, @function
an_max:
    cmp rdi, rsi
    jle .Lelse_an_max_2
    mov rax, rdi
    jmp .Lret_an_max_1
.Lelse_an_max_2:
    mov rax, rsi
.Lret_an_max_1:
    ret

    .globl an_clamp
    .type an_clamp, @function
an_clamp:
    mov r8, rdx
    cmp rdi, rsi
    jge .Lelse_an_clamp_4
    mov rax, rsi
    jmp .Lret_an_clamp_3
.Lelse_an_clamp_4:
    cmp rdi, r8
    jle .Lelse_an_clamp_5
    mov rax, r8
    jmp .Lret_an_clamp_3
.Lelse_an_clamp_5:
    mov rax, rdi
.Lret_an_clamp_3:
    ret

    .globl an_prior_work_penalty
    .type an_prior_work_penalty, @function
an_prior_work_penalty:
    cmp rdi, 0
    jge .Lelse_an_prior_work_penalty_7
    xor edi, edi
.Lelse_an_prior_work_penalty_7:
    cmp rdi, 10
    jle .Lelse_an_prior_work_penalty_8
    mov rdi, 10
.Lelse_an_prior_work_penalty_8:
    cmp rdi, 0
    jne .Lelse_an_prior_work_penalty_9
    xor eax, eax
    jmp .Lret_an_prior_work_penalty_6
.Lelse_an_prior_work_penalty_9:
    mov rax, 1
    mov rcx, rdi
    shl rax, cl
.Lret_an_prior_work_penalty_6:
    ret

    .globl an_rename_cost
    .type an_rename_cost, @function
an_rename_cost:
    cmp rdi, 0
    jne .Lelse_an_rename_cost_11
    xor eax, eax
    jmp .Lret_an_rename_cost_10
.Lelse_an_rename_cost_11:
    cmp rsi, 0
    je .Lelse_an_rename_cost_12
    xor eax, eax
    jmp .Lret_an_rename_cost_10
.Lelse_an_rename_cost_12:
    mov rax, 1
.Lret_an_rename_cost_10:
    ret

    .globl an_repair_cost
    .type an_repair_cost, @function
an_repair_cost:
    push rbx
    push r12
    push r13
    mov r8, rdx
    mov r9, rcx
    cmp r8, 0
    jg .Lelse_an_repair_cost_14
    xor eax, eax
    jmp .Lret_an_repair_cost_13
.Lelse_an_repair_cost_14:
    xor r12d, r12d
    cmp rsi, 0
    jle .Lelse_an_repair_cost_15
    mov rbx, r8
    sub rbx, rsi
    cmp rbx, 0
    jle .Lelse_an_repair_cost_16
    mov rax, r12
    add rax, 2
    mov rcx, rax
    mov r10, rbx
    mov rax, r10
    mov r11, 100
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    imul r10, r10, 2
    add rax, r10
    mov r12, rax
.Lelse_an_repair_cost_16:
.Lelse_an_repair_cost_15:
    cmp r9, 0
    jle .Lelse_an_repair_cost_17
    mov r11, rax
    mov r13, r8
    mov rax, r13
    mov r10, 4
    cqo
    idiv r10
    mov r13, rax
    mov rax, r11
    cmp r13, 0
    jg .Lelse_an_repair_cost_18
    mov r13, 1
.Lelse_an_repair_cost_18:
    mov rbx, r9
    imul rbx, r13
    cmp rbx, r8
    jle .Lelse_an_repair_cost_19
    mov rbx, r8
.Lelse_an_repair_cost_19:
    mov rax, r12
    add rax, 1
    mov rcx, rax
    mov r10, rbx
    mov rax, r10
    mov r11, 100
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    imul r10, r10, 2
    add rax, r10
    mov r12, rax
.Lelse_an_repair_cost_17:
    mov rax, r12
.Lret_an_repair_cost_13:
    pop r13
    pop r12
    pop rbx
    ret

    .globl an_durability_after_repair
    .type an_durability_after_repair, @function
an_durability_after_repair:
    push rbx
    mov r8, rdx
    cmp r8, 0
    jg .Lelse_an_durability_after_repair_21
    xor eax, eax
    jmp .Lret_an_durability_after_repair_20
.Lelse_an_durability_after_repair_21:
    cmp rsi, 0
    jg .Lelse_an_durability_after_repair_22
    mov r9, r8
    jmp .Lendif_an_durability_after_repair_23
.Lelse_an_durability_after_repair_22:
    mov r9, r8
    sub r9, rsi
    mov r11, rax
    mov rbx, r8
    mov rax, rbx
    mov r10, 20
    cqo
    idiv r10
    mov rbx, rax
    mov rax, r11
    mov rax, r9
    add rax, rbx
    mov r9, rax
    cmp r9, r8
    jle .Lelse_an_durability_after_repair_24
    mov r9, r8
.Lelse_an_durability_after_repair_24:
.Lendif_an_durability_after_repair_23:
    mov rax, r9
    sub rax, rdi
    mov r9, rax
    cmp r9, 1
    jge .Lelse_an_durability_after_repair_25
    mov r9, 1
.Lelse_an_durability_after_repair_25:
    cmp r9, r8
    jle .Lelse_an_durability_after_repair_26
    mov r9, r8
.Lelse_an_durability_after_repair_26:
    mov rax, r9
.Lret_an_durability_after_repair_20:
    pop rbx
    ret

    .globl an_durability_after_material
    .type an_durability_after_material, @function
an_durability_after_material:
    push rbx
    mov r8, rdx
    cmp rsi, 0
    jg .Lelse_an_durability_after_material_28
    xor eax, eax
    jmp .Lret_an_durability_after_material_27
.Lelse_an_durability_after_material_28:
    mov r11, rax
    mov rbx, rsi
    mov rax, rbx
    mov r10, 4
    cqo
    idiv r10
    mov rbx, rax
    mov rax, r11
    cmp rbx, 0
    jg .Lelse_an_durability_after_material_29
    mov rbx, 1
.Lelse_an_durability_after_material_29:
    mov r9, rdi
    mov r10, r8
    imul r10, rbx
    sub r9, r10
    cmp r9, 1
    jge .Lelse_an_durability_after_material_30
    mov r9, 1
.Lelse_an_durability_after_material_30:
    cmp r9, rsi
    jle .Lelse_an_durability_after_material_31
    mov r9, rsi
.Lelse_an_durability_after_material_31:
    mov rax, r9
.Lret_an_durability_after_material_27:
    pop rbx
    ret

    .globl an_enchant_cost
    .type an_enchant_cost, @function
an_enchant_cost:
    push rbx
    mov r8, rdx
    cmp rdi, 1
    jge .Lelse_an_enchant_cost_33
    xor eax, eax
    jmp .Lret_an_enchant_cost_32
.Lelse_an_enchant_cost_33:
    cmp r8, 0
    jg .Lelse_an_enchant_cost_34
    mov rbx, 100
    jmp .Lendif_an_enchant_cost_35
.Lelse_an_enchant_cost_34:
    mov rbx, r8
.Lendif_an_enchant_cost_35:
    cmp rsi, 0
    jne .Lelse_an_enchant_cost_36
    mov r9, 1
    add r9, rdi
    jmp .Lendif_an_enchant_cost_37
.Lelse_an_enchant_cost_36:
    cmp rsi, 1
    jne .Lelse_an_enchant_cost_38
    mov r9, 1
    mov r10, rdi
    imul r10, r10, 2
    add r9, r10
    jmp .Lendif_an_enchant_cost_39
.Lelse_an_enchant_cost_38:
    cmp rsi, 2
    jne .Lelse_an_enchant_cost_40
    mov r9, 2
    mov r10, rdi
    imul r10, r10, 2
    add r9, r10
    jmp .Lendif_an_enchant_cost_41
.Lelse_an_enchant_cost_40:
    mov r9, 4
    mov r10, rdi
    imul r10, r10, 3
    add r9, r10
.Lendif_an_enchant_cost_41:
.Lendif_an_enchant_cost_39:
.Lendif_an_enchant_cost_37:
    mov rax, r9
    imul rax, rbx
    mov r10, 100
    cqo
    idiv r10
    mov r9, rax
    cmp r9, 1
    jge .Lelse_an_enchant_cost_42
    mov r9, 1
.Lelse_an_enchant_cost_42:
    mov rax, r9
.Lret_an_enchant_cost_32:
    pop rbx
    ret

    .globl an_enchant_anvil_mult
    .type an_enchant_anvil_mult, @function
an_enchant_anvil_mult:
    cmp rdi, 1
    jge .Lelse_an_enchant_anvil_mult_44
    mov rdi, 1
.Lelse_an_enchant_anvil_mult_44:
    cmp rdi, 1
    jne .Lelse_an_enchant_anvil_mult_45
    mov r8, 100
    jmp .Lendif_an_enchant_anvil_mult_46
.Lelse_an_enchant_anvil_mult_45:
    cmp rdi, 2
    jne .Lelse_an_enchant_anvil_mult_47
    mov r8, 200
    jmp .Lendif_an_enchant_anvil_mult_48
.Lelse_an_enchant_anvil_mult_47:
    cmp rdi, 3
    jne .Lelse_an_enchant_anvil_mult_49
    mov r8, 400
    jmp .Lendif_an_enchant_anvil_mult_50
.Lelse_an_enchant_anvil_mult_49:
    cmp rdi, 4
    jne .Lelse_an_enchant_anvil_mult_51
    mov r8, 800
    jmp .Lendif_an_enchant_anvil_mult_52
.Lelse_an_enchant_anvil_mult_51:
    mov r8, 100
.Lendif_an_enchant_anvil_mult_52:
.Lendif_an_enchant_anvil_mult_50:
.Lendif_an_enchant_anvil_mult_48:
.Lendif_an_enchant_anvil_mult_46:
    cmp rsi, 0
    jle .Lelse_an_enchant_anvil_mult_53
    mov rax, r8
    mov r10, 2
    cqo
    idiv r10
    mov r8, rax
.Lelse_an_enchant_anvil_mult_53:
    mov rax, r8
.Lret_an_enchant_anvil_mult_43:
    ret

    .globl an_enchant_max_level
    .type an_enchant_max_level, @function
an_enchant_max_level:
    cmp rdi, 21
    jae .Lout_an_enchant_max_level
    lea rdx, [rip + .Ltbl_an_enchant_max_level]
    movzx eax, byte ptr [rdx + rdi]
    ret
.Lout_an_enchant_max_level:
    mov rax, 1
    ret

    .globl an_enchant_rarity
    .type an_enchant_rarity, @function
an_enchant_rarity:
    cmp rdi, 21
    jae .Lout_an_enchant_rarity
    lea rdx, [rip + .Ltbl_an_enchant_rarity]
    movzx eax, byte ptr [rdx + rdi]
    ret
.Lout_an_enchant_rarity:
    mov rax, 2
    ret

    .globl an_enchant_rarity_weight
    .type an_enchant_rarity_weight, @function
an_enchant_rarity_weight:
    cmp rdi, 4
    jae .Lout_an_enchant_rarity_weight
    lea rdx, [rip + .Ltbl_an_enchant_rarity_weight]
    movzx eax, byte ptr [rdx + rdi]
    ret
.Lout_an_enchant_rarity_weight:
    mov rax, 1
    ret

    .globl an_enchant_slot_mask
    .type an_enchant_slot_mask, @function
an_enchant_slot_mask:
    cmp rdi, 19
    jae .Lout_an_enchant_slot_mask
    lea rdx, [rip + .Ltbl_an_enchant_slot_mask]
    movzx eax, byte ptr [rdx + rdi]
    ret
.Lout_an_enchant_slot_mask:
    mov rax, 255
    ret

    .globl an_enchant_compatible
    .type an_enchant_compatible, @function
an_enchant_compatible:
    cmp rdi, rsi
    jne .Lelse_an_enchant_compatible_59
    mov rax, 1
    jmp .Lret_an_enchant_compatible_58
.Lelse_an_enchant_compatible_59:
    cmp rdi, 1
    jne .Lelse_an_enchant_compatible_60
    cmp rsi, 2
    je .Lortrue_an_enchant_compatible_61
    cmp rsi, 3
    jne .Lelse_an_enchant_compatible_60
.Lortrue_an_enchant_compatible_61:
    xor eax, eax
    jmp .Lret_an_enchant_compatible_58
.Lelse_an_enchant_compatible_60:
    cmp rsi, 1
    jne .Lelse_an_enchant_compatible_62
    cmp rdi, 2
    je .Lortrue_an_enchant_compatible_63
    cmp rdi, 3
    jne .Lelse_an_enchant_compatible_62
.Lortrue_an_enchant_compatible_63:
    xor eax, eax
    jmp .Lret_an_enchant_compatible_58
.Lelse_an_enchant_compatible_62:
    cmp rdi, 4
    jne .Lelse_an_enchant_compatible_64
    cmp rsi, 5
    jne .Lelse_an_enchant_compatible_64
    xor eax, eax
    jmp .Lret_an_enchant_compatible_58
.Lelse_an_enchant_compatible_64:
    cmp rsi, 4
    jne .Lelse_an_enchant_compatible_65
    cmp rdi, 5
    jne .Lelse_an_enchant_compatible_65
    xor eax, eax
    jmp .Lret_an_enchant_compatible_58
.Lelse_an_enchant_compatible_65:
    cmp rdi, 9
    jne .Lelse_an_enchant_compatible_66
    cmp rsi, 10
    jne .Lelse_an_enchant_compatible_66
    xor eax, eax
    jmp .Lret_an_enchant_compatible_58
.Lelse_an_enchant_compatible_66:
    cmp rsi, 9
    jne .Lelse_an_enchant_compatible_67
    cmp rdi, 10
    jne .Lelse_an_enchant_compatible_67
    xor eax, eax
    jmp .Lret_an_enchant_compatible_58
.Lelse_an_enchant_compatible_67:
    cmp rdi, 17
    jne .Lelse_an_enchant_compatible_68
    cmp rsi, 18
    jne .Lelse_an_enchant_compatible_68
    xor eax, eax
    jmp .Lret_an_enchant_compatible_58
.Lelse_an_enchant_compatible_68:
    cmp rsi, 17
    jne .Lelse_an_enchant_compatible_69
    cmp rdi, 18
    jne .Lelse_an_enchant_compatible_69
    xor eax, eax
    jmp .Lret_an_enchant_compatible_58
.Lelse_an_enchant_compatible_69:
    cmp rdi, 16
    jne .Lelse_an_enchant_compatible_70
    cmp rsi, 17
    jne .Lelse_an_enchant_compatible_70
    xor eax, eax
    jmp .Lret_an_enchant_compatible_58
.Lelse_an_enchant_compatible_70:
    cmp rsi, 16
    jne .Lelse_an_enchant_compatible_71
    cmp rdi, 17
    jne .Lelse_an_enchant_compatible_71
    xor eax, eax
    jmp .Lret_an_enchant_compatible_58
.Lelse_an_enchant_compatible_71:
    mov rax, 1
.Lret_an_enchant_compatible_58:
    ret

    .globl an_combine_enchant_cost
    .type an_combine_enchant_cost, @function
an_combine_enchant_cost:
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
    cmp rbx, 0
    jge .Lelse_an_combine_enchant_cost_73
    xor ebx, ebx
.Lelse_an_combine_enchant_cost_73:
    cmp r12, 1
    jge .Lelse_an_combine_enchant_cost_74
    xor eax, eax
    jmp .Lret_an_combine_enchant_cost_72
.Lelse_an_combine_enchant_cost_74:
    cmp rbx, r12
    jne .Lelse_an_combine_enchant_cost_75
    mov r13, rbx
    add r13, 1
    jmp .Lendif_an_combine_enchant_cost_76
.Lelse_an_combine_enchant_cost_75:
    mov r13, rbx
    cmp r12, r13
    jle .Lelse_an_combine_enchant_cost_77
    mov r13, r12
.Lelse_an_combine_enchant_cost_77:
.Lendif_an_combine_enchant_cost_76:
    mov rdi, r13
    mov rsi, qword ptr [rbp - 48]
    call an_enchant_anvil_mult
    mov r15, rax
    mov rdi, r13
    mov rsi, qword ptr [rbp - 56]
    mov rdx, r15
    call an_enchant_cost
    mov r14, rax
    cmp r14, 1
    jge .Lelse_an_combine_enchant_cost_78
    mov r14, 1
.Lelse_an_combine_enchant_cost_78:
    mov rax, r14
.Lret_an_combine_enchant_cost_72:
    add rsp, 24
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl an_total_cost
    .type an_total_cost, @function
an_total_cost:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov r14, rcx
    mov rax, rbx
    add rax, r12
    add rax, r13
    push rax
    mov rdi, r14
    sub rsp, 8
    call an_prior_work_penalty
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r15, rax
    cmp r15, 0
    jge .Lelse_an_total_cost_80
    xor r15d, r15d
.Lelse_an_total_cost_80:
    mov rax, r15
.Lret_an_total_cost_79:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl an_too_expensive
    .type an_too_expensive, @function
an_too_expensive:
    mov r8, rdx
    cmp r8, 0
    je .Lelse_an_too_expensive_82
    xor eax, eax
    jmp .Lret_an_too_expensive_81
.Lelse_an_too_expensive_82:
    cmp rdi, 39
    jg .Lelse_an_too_expensive_83
    xor eax, eax
    jmp .Lret_an_too_expensive_81
.Lelse_an_too_expensive_83:
    cmp rsi, rdi
    jl .Lelse_an_too_expensive_84
    xor eax, eax
    jmp .Lret_an_too_expensive_81
.Lelse_an_too_expensive_84:
    mov rax, 1
.Lret_an_too_expensive_81:
    ret

    .globl an_apply_penalty
    .type an_apply_penalty, @function
an_apply_penalty:
    mov rsi, rdi
    add rsi, 1
    cmp rsi, 0
    jge .Lelse_an_apply_penalty_86
    xor esi, esi
.Lelse_an_apply_penalty_86:
    cmp rsi, 10
    jle .Lelse_an_apply_penalty_87
    mov rsi, 10
.Lelse_an_apply_penalty_87:
    mov rax, rsi
.Lret_an_apply_penalty_85:
    ret

    .globl xp_total_for_level
    .type xp_total_for_level, @function
xp_total_for_level:
    cmp rdi, 0
    jge .Lelse_xp_total_for_level_89
    xor eax, eax
    jmp .Lret_xp_total_for_level_88
.Lelse_xp_total_for_level_89:
    cmp rdi, 16
    jg .Lelse_xp_total_for_level_90
    mov rax, rdi
    imul rax, rdi
    mov r10, 6
    imul r10, rdi
    add rax, r10
    jmp .Lret_xp_total_for_level_88
.Lelse_xp_total_for_level_90:
    cmp rdi, 31
    jg .Lelse_xp_total_for_level_91
    mov rsi, rdi
    sub rsi, 16
    mov rax, 352
    mov r10, rsi
    imul r10, r10, 37
    add rax, r10
    mov rcx, rax
    mov r10, rsi
    imul r10, rsi
    mov rax, r10
    mov r11, 2
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add rax, r10
    jmp .Lret_xp_total_for_level_88
.Lelse_xp_total_for_level_91:
    mov rsi, rdi
    sub rsi, 31
    mov rax, 1507
    mov r10, rsi
    imul r10, r10, 117
    add rax, r10
    mov rcx, rax
    mov r10, rsi
    imul r10, rsi
    imul r10, r10, 9
    mov rax, r10
    mov r11, 2
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add rax, r10
.Lret_xp_total_for_level_88:
    ret

    .globl xp_level_for_total
    .type xp_level_for_total, @function
xp_level_for_total:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    cmp rbx, 0
    jge .Lelse_xp_level_for_total_93
    xor eax, eax
    jmp .Lret_xp_level_for_total_92
.Lelse_xp_level_for_total_93:
    xor r12d, r12d
.Lwhile_xp_level_for_total_94:
    cmp r12, 100
    jge .Lendwhile_xp_level_for_total_95
    mov rdi, r12
    add rdi, 1
    call xp_total_for_level
    mov r14, rax
    cmp rbx, r14
    jge .Lelse_xp_level_for_total_96
    mov rax, r12
    jmp .Lret_xp_level_for_total_92
.Lelse_xp_level_for_total_96:
    add r12, 1
    jmp .Lwhile_xp_level_for_total_94
.Lendwhile_xp_level_for_total_95:
    mov rax, 100
.Lret_xp_level_for_total_92:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl xp_delta_for_level
    .type xp_delta_for_level, @function
xp_delta_for_level:
    cmp rdi, 0
    jge .Lelse_xp_delta_for_level_98
    xor eax, eax
    jmp .Lret_xp_delta_for_level_97
.Lelse_xp_delta_for_level_98:
    cmp rdi, 15
    jg .Lelse_xp_delta_for_level_99
    mov rax, 2
    imul rax, rdi
    add rax, 7
    jmp .Lret_xp_delta_for_level_97
.Lelse_xp_delta_for_level_99:
    cmp rdi, 30
    jg .Lelse_xp_delta_for_level_100
    mov rax, 5
    imul rax, rdi
    sub rax, 38
    jmp .Lret_xp_delta_for_level_97
.Lelse_xp_delta_for_level_100:
    mov rax, 9
    imul rax, rdi
    sub rax, 158
.Lret_xp_delta_for_level_97:
    ret

    .globl grindstone_cost
    .type grindstone_cost, @function
grindstone_cost:
    xor r8d, r8d
    cmp rdi, 0
    jle .Lelse_grindstone_cost_102
    mov rax, r8
    add rax, 1
    mov rcx, rax
    mov r10, rdi
    mov rax, r10
    mov r11, 2
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add rax, r10
    mov r8, rax
.Lelse_grindstone_cost_102:
    cmp rsi, 0
    je .Lelse_grindstone_cost_103
    add r8, 1
.Lelse_grindstone_cost_103:
    cmp r8, 39
    jle .Lelse_grindstone_cost_104
    mov r8, 39
.Lelse_grindstone_cost_104:
    mov rax, r8
.Lret_grindstone_cost_101:
    ret

    .globl grindstone_xp
    .type grindstone_xp, @function
grindstone_xp:
    cmp rdi, 0
    jg .Lelse_grindstone_xp_106
    xor eax, eax
    jmp .Lret_grindstone_xp_105
.Lelse_grindstone_xp_106:
    mov r8, rdi
    imul r8, r8, 2
    cmp rsi, 0
    jle .Lelse_grindstone_xp_107
    mov rax, r8
    sub rax, rsi
    mov r8, rax
.Lelse_grindstone_xp_107:
    cmp r8, 0
    jge .Lelse_grindstone_xp_108
    xor r8d, r8d
.Lelse_grindstone_xp_108:
    mov rax, r8
.Lret_grindstone_xp_105:
    ret

    .globl smithing_cost
    .type smithing_cost, @function
smithing_cost:
    mov r8, rdx
    cmp rdi, 0
    je .Lortrue_smithing_cost_111
    cmp rsi, 0
    je .Lortrue_smithing_cost_111
    cmp r8, 0
    jne .Lelse_smithing_cost_110
.Lortrue_smithing_cost_111:
    mov rax, -1
    jmp .Lret_smithing_cost_109
.Lelse_smithing_cost_110:
    mov r9, 1
    mov rax, r9
.Lret_smithing_cost_109:
    ret

    .globl an_enchant_slot_category
    .type an_enchant_slot_category, @function
an_enchant_slot_category:
    cmp rdi, 7
    jae .Lout_an_enchant_slot_category
    lea rdx, [rip + .Ltbl_an_enchant_slot_category]
    movzx eax, byte ptr [rdx + rdi]
    ret
.Lout_an_enchant_slot_category:
    mov rax, 4
    ret

    .globl an_enchant_level_range
    .type an_enchant_level_range, @function
an_enchant_level_range:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call an_enchant_max_level
    mov r13, rax
    cmp r12, 1
    jge .Lelse_an_enchant_level_range_114
    mov r12, 1
.Lelse_an_enchant_level_range_114:
    cmp r12, 64
    jle .Lelse_an_enchant_level_range_115
    mov r12, 64
.Lelse_an_enchant_level_range_115:
    mov rax, r13
    push rax
    mov rax, 1
    push rax
    mov rdi, 1
    mov rcx, rax
    mov r10, r12
    imul r10, r13
    mov rax, r10
    mov r11, 32
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add rdi, r10
    pop rsi
    pop rdx
    call an_clamp
.Lret_an_enchant_level_range_113:
    pop r13
    pop r12
    pop rbx
    ret

    .globl an_anvil_xp_seed
    .type an_anvil_xp_seed, @function
an_anvil_xp_seed:
    mov r8, rdi
    mov r10, 25214903917
    imul r8, r10
    add r8, rsi
    mov rax, r8
    mov r10, r8
    sar r10, 17
    xor rax, r10
    mov r8, rax
    mov rax, r8
    mov r10, 4294967295
    and rax, r10
.Lret_an_anvil_xp_seed_116:
    ret

.section .rodata

.Ltbl_an_enchant_max_level:
    .byte 5, 3, 3, 3, 3, 2, 1, 4, 3, 3, 3, 5, 2, 2, 2, 2, 1, 3, 3, 1, 3
.Ltbl_an_enchant_rarity:
    .byte 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 2, 2, 3, 3, 4, 4
.Ltbl_an_enchant_rarity_weight:
    .byte 10, 5, 2, 1
.Ltbl_an_enchant_slot_mask:
    .byte 1, 1, 1, 1, 1, 1, 5, 5, 5, 2, 2, 2, 2, 6, 6, 6, -16, 112, 112
.Ltbl_an_enchant_slot_category:
    .byte 0, 1, 1, 1, 1, 2, 3

.section .note.GNU-stack,"",@progbits
