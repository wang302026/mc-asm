.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl ench_bookshelf_power
    .type ench_bookshelf_power, @function
ench_bookshelf_power:
    cmp rdi, 0
    jge .Lelse_ench_bookshelf_power_2
    xor eax, eax
    jmp .Lret_ench_bookshelf_power_1
.Lelse_ench_bookshelf_power_2:
    cmp rdi, 15
    jle .Lelse_ench_bookshelf_power_3
    mov rax, 15
    jmp .Lret_ench_bookshelf_power_1
.Lelse_ench_bookshelf_power_3:
    mov rax, rdi
.Lret_ench_bookshelf_power_1:
    ret

    .globl ench_lapis_cost
    .type ench_lapis_cost, @function
ench_lapis_cost:
    cmp rdi, 0
    jge .Lelse_ench_lapis_cost_5
    xor eax, eax
    jmp .Lret_ench_lapis_cost_4
.Lelse_ench_lapis_cost_5:
    cmp rdi, 2
    jle .Lelse_ench_lapis_cost_6
    xor eax, eax
    jmp .Lret_ench_lapis_cost_4
.Lelse_ench_lapis_cost_6:
    mov rax, rdi
    add rax, 1
.Lret_ench_lapis_cost_4:
    ret

    .globl ench_xp_to_next
    .type ench_xp_to_next, @function
ench_xp_to_next:
    cmp rdi, 0
    jge .Lelse_ench_xp_to_next_8
    xor eax, eax
    jmp .Lret_ench_xp_to_next_7
.Lelse_ench_xp_to_next_8:
    cmp rdi, 15
    jg .Lelse_ench_xp_to_next_9
    mov rax, rdi
    imul rax, rax, 2
    add rax, 7
    jmp .Lret_ench_xp_to_next_7
.Lelse_ench_xp_to_next_9:
    cmp rdi, 30
    jg .Lelse_ench_xp_to_next_10
    mov rax, rdi
    imul rax, rax, 5
    sub rax, 38
    jmp .Lret_ench_xp_to_next_7
.Lelse_ench_xp_to_next_10:
    mov rax, rdi
    imul rax, rax, 9
    sub rax, 158
.Lret_ench_xp_to_next_7:
    ret

    .globl ench_xp_to_level
    .type ench_xp_to_level, @function
ench_xp_to_level:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    cmp rbx, 0
    jg .Lelse_ench_xp_to_level_12
    xor eax, eax
    jmp .Lret_ench_xp_to_level_11
.Lelse_ench_xp_to_level_12:
    xor r12d, r12d
    xor r13d, r13d
.Lwhile_ench_xp_to_level_13:
    cmp r12, rbx
    jge .Lendwhile_ench_xp_to_level_14
    mov rax, r13
    push rax
    mov rdi, r12
    sub rsp, 8
    call ench_xp_to_next
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r13, rax
    add r12, 1
    jmp .Lwhile_ench_xp_to_level_13
.Lendwhile_ench_xp_to_level_14:
    mov rax, r13
.Lret_ench_xp_to_level_11:
    pop r13
    pop r12
    pop rbx
    ret

    .globl ench_level_from_xp
    .type ench_level_from_xp, @function
ench_level_from_xp:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    cmp rbx, 0
    jg .Lelse_ench_level_from_xp_16
    xor eax, eax
    jmp .Lret_ench_level_from_xp_15
.Lelse_ench_level_from_xp_16:
    xor r12d, r12d
.Lwhile_ench_level_from_xp_17:
    cmp r12, 1000
    jge .Lendwhile_ench_level_from_xp_18
    mov rdi, r12
    call ench_xp_to_next
    mov r13, rax
    cmp rbx, r13
    jge .Lelse_ench_level_from_xp_19
    mov rax, r12
    jmp .Lret_ench_level_from_xp_15
.Lelse_ench_level_from_xp_19:
    mov rax, rbx
    sub rax, r13
    mov rbx, rax
    add r12, 1
    jmp .Lwhile_ench_level_from_xp_17
.Lendwhile_ench_level_from_xp_18:
    mov rax, r12
.Lret_ench_level_from_xp_15:
    pop r13
    pop r12
    pop rbx
    ret

    .globl ench_table_level
    .type ench_table_level, @function
ench_table_level:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 8
    mov qword ptr [rbp - 48], rdi
    mov rbx, rsi
    mov r12, rdx
    mov r13, rcx
    cmp r13, 0
    jge .Lelse_ench_table_level_21
    xor eax, eax
    jmp .Lret_ench_table_level_20
.Lelse_ench_table_level_21:
    cmp r13, 2
    jle .Lelse_ench_table_level_22
    xor eax, eax
    jmp .Lret_ench_table_level_20
.Lelse_ench_table_level_22:
    mov rdi, qword ptr [rbp - 48]
    call ench_bookshelf_power
    mov r14, rax
    cmp rbx, 0
    jge .Lelse_ench_table_level_23
    xor ebx, ebx
.Lelse_ench_table_level_23:
    cmp r12, 0
    jge .Lelse_ench_table_level_24
    xor r12d, r12d
.Lelse_ench_table_level_24:
    mov r11, rax
    mov r15, rbx
    mov rax, r15
    mov r10, 8
    cqo
    idiv r10
    mov r15, rdx
    mov rax, r11
    add r15, 1
    mov rcx, rax
    mov r10, r14
    mov rax, r10
    mov r11, 2
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add r15, r10
    mov rcx, rax
    mov r10, r12
    mov rax, r10
    mov r11, r14
    add r11, 1
    cqo
    idiv r11
    mov r10, rdx
    mov rax, rcx
    add r15, r10
    cmp r13, 0
    jne .Lelse_ench_table_level_25
    mov rax, r15
    mov r10, 3
    cqo
    idiv r10
    cmp rax, 1
    jge .Lelse_ench_table_level_26
    mov rax, 1
    jmp .Lret_ench_table_level_20
.Lelse_ench_table_level_26:
    mov rax, r15
    mov r10, 3
    cqo
    idiv r10
    jmp .Lret_ench_table_level_20
.Lelse_ench_table_level_25:
    cmp r13, 1
    jne .Lelse_ench_table_level_27
    mov rax, r15
    imul rax, rax, 2
    mov r10, 3
    cqo
    idiv r10
    add rax, 1
    jmp .Lret_ench_table_level_20
.Lelse_ench_table_level_27:
    mov rax, r14
    imul rax, rax, 2
    cmp rax, r15
    jle .Lelse_ench_table_level_28
    mov rax, r14
    imul rax, rax, 2
    jmp .Lret_ench_table_level_20
.Lelse_ench_table_level_28:
    cmp r15, 1
    jge .Lelse_ench_table_level_29
    mov rax, 1
    jmp .Lret_ench_table_level_20
.Lelse_ench_table_level_29:
    mov rax, r15
.Lret_ench_table_level_20:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl ench_item_enchantability
    .type ench_item_enchantability, @function
ench_item_enchantability:
    cmp rdi, 10
    jae .Lout_ench_item_enchantability
    lea rdx, [rip + .Ltbl_ench_item_enchantability]
    movzx eax, byte ptr [rdx + rdi]
    ret
.Lout_ench_item_enchantability:
    xor eax, eax
    ret

    .globl ench_modified_level
    .type ench_modified_level, @function
ench_modified_level:
    push rbx
    mov r8, rdx
    mov r9, rcx
    cmp rdi, 0
    jge .Lelse_ench_modified_level_32
    xor edi, edi
.Lelse_ench_modified_level_32:
    cmp rsi, 0
    jge .Lelse_ench_modified_level_33
    xor esi, esi
.Lelse_ench_modified_level_33:
    cmp r8, 0
    jge .Lelse_ench_modified_level_34
    xor r8d, r8d
.Lelse_ench_modified_level_34:
    cmp r9, 0
    jge .Lelse_ench_modified_level_35
    xor r9d, r9d
.Lelse_ench_modified_level_35:
    mov r11, rax
    mov rbx, rsi
    mov rax, rbx
    mov r10, 4
    cqo
    idiv r10
    mov rbx, rax
    mov rax, r11
    add rbx, 1
    mov rax, rdi
    add rax, 1
    mov rcx, rax
    mov r10, r8
    mov rax, r10
    mov r11, rbx
    cqo
    idiv r11
    mov r10, rdx
    mov rax, rcx
    add rax, r10
    mov rcx, rax
    mov r10, r9
    mov rax, r10
    mov r11, rbx
    cqo
    idiv r11
    mov r10, rdx
    mov rax, rcx
    add rax, r10
.Lret_ench_modified_level_31:
    pop rbx
    ret

    .globl ench_min_cost
    .type ench_min_cost, @function
ench_min_cost:
    cmp rdi, 0
    jg .Lelse_ench_min_cost_37
    xor eax, eax
    jmp .Lret_ench_min_cost_36
.Lelse_ench_min_cost_37:
    cmp rsi, 0
    jg .Lelse_ench_min_cost_38
    xor eax, eax
    jmp .Lret_ench_min_cost_36
.Lelse_ench_min_cost_38:
    mov rax, rdi
    imul rax, rax, 10
    mov r10, rsi
    sub r10, 1
    imul r10, r10, 20
    add rax, r10
.Lret_ench_min_cost_36:
    ret

    .globl ench_max_cost
    .type ench_max_cost, @function
ench_max_cost:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    mov rsi, r12
    call ench_min_cost
    mov r13, rax
    cmp r13, 0
    jg .Lelse_ench_max_cost_40
    xor eax, eax
    jmp .Lret_ench_max_cost_39
.Lelse_ench_max_cost_40:
    mov rax, r13
    add rax, 50
.Lret_ench_max_cost_39:
    pop r13
    pop r12
    pop rbx
    ret

    .globl ench_available
    .type ench_available, @function
ench_available:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov rdi, r12
    mov rsi, r13
    call ench_min_cost
    mov r14, rax
    mov rdi, r12
    mov rsi, r13
    call ench_max_cost
    mov r15, rax
    cmp r14, 0
    jg .Lelse_ench_available_42
    xor eax, eax
    jmp .Lret_ench_available_41
.Lelse_ench_available_42:
    cmp rbx, r14
    jge .Lelse_ench_available_43
    xor eax, eax
    jmp .Lret_ench_available_41
.Lelse_ench_available_43:
    cmp rbx, r15
    jle .Lelse_ench_available_44
    xor eax, eax
    jmp .Lret_ench_available_41
.Lelse_ench_available_44:
    mov rax, 1
.Lret_ench_available_41:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl ench_level_from_power
    .type ench_level_from_power, @function
ench_level_from_power:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi
    mov r12, rsi
    cmp rbx, 0
    jg .Lelse_ench_level_from_power_46
    xor eax, eax
    jmp .Lret_ench_level_from_power_45
.Lelse_ench_level_from_power_46:
    cmp r12, 0
    jge .Lelse_ench_level_from_power_47
    xor eax, eax
    jmp .Lret_ench_level_from_power_45
.Lelse_ench_level_from_power_47:
    mov r13, 1
    xor r14d, r14d
.Lwhile_ench_level_from_power_48:
    cmp r13, 5
    jg .Lendwhile_ench_level_from_power_49
    mov rdi, rbx
    mov rsi, r13
    call ench_min_cost
    mov r15, rax
    cmp r12, r15
    jl .Lelse_ench_level_from_power_50
    mov r14, r13
.Lelse_ench_level_from_power_50:
    add r13, 1
    jmp .Lwhile_ench_level_from_power_48
.Lendwhile_ench_level_from_power_49:
    mov rax, r14
.Lret_ench_level_from_power_45:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl ench_max_level
    .type ench_max_level, @function
ench_max_level:
    cmp rdi, 42
    jae .Lout_ench_max_level
    lea rdx, [rip + .Ltbl_ench_max_level]
    movzx eax, byte ptr [rdx + rdi]
    ret
.Lout_ench_max_level:
    xor eax, eax
    ret

    .globl ench_rarity
    .type ench_rarity, @function
ench_rarity:
    cmp rdi, 42
    jae .Lout_ench_rarity
    lea rdx, [rip + .Ltbl_ench_rarity]
    movzx eax, byte ptr [rdx + rdi]
    ret
.Lout_ench_rarity:
    xor eax, eax
    ret

    .globl ench_is_treasure
    .type ench_is_treasure, @function
ench_is_treasure:
    lea rax, [rdi - 9]
    cmp rax, 33
    jae .Lout_ench_is_treasure
    lea rdx, [rip + .Ltbl_ench_is_treasure]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_ench_is_treasure:
    xor eax, eax
    ret

    .globl ench_is_curse
    .type ench_is_curse, @function
ench_is_curse:
    cmp rdi, 10
    je .Lswcase_ench_is_curse_55
    cmp rdi, 41
    je .Lswcase_ench_is_curse_55
    xor eax, eax
    jmp .Lret_ench_is_curse_54
.Lswcase_ench_is_curse_55:
    mov rax, 1
    jmp .Lret_ench_is_curse_54
.Lret_ench_is_curse_54:
    ret

    .globl ench_combine_level
    .type ench_combine_level, @function
ench_combine_level:
    push rbx
    mov r8, rdx
    mov r9, rcx
    cmp rdi, 0
    jg .Lelse_ench_combine_level_57
    xor edi, edi
.Lelse_ench_combine_level_57:
    cmp rsi, 0
    jg .Lelse_ench_combine_level_58
    xor esi, esi
.Lelse_ench_combine_level_58:
    cmp r9, 0
    jg .Lelse_ench_combine_level_59
    mov r9, 1
.Lelse_ench_combine_level_59:
    test r8, r8
    jz .Lelse_ench_combine_level_60
    cmp rdi, rsi
    jne .Lelse_ench_combine_level_61
    mov rbx, rdi
    add rbx, 1
    jmp .Lendif_ench_combine_level_62
.Lelse_ench_combine_level_61:
    cmp rdi, rsi
    jle .Lelse_ench_combine_level_63
    mov rbx, rdi
    jmp .Lendif_ench_combine_level_64
.Lelse_ench_combine_level_63:
    mov rbx, rsi
.Lendif_ench_combine_level_64:
.Lendif_ench_combine_level_62:
    jmp .Lendif_ench_combine_level_65
.Lelse_ench_combine_level_60:
    cmp rdi, rsi
    jle .Lelse_ench_combine_level_66
    mov rbx, rdi
    jmp .Lendif_ench_combine_level_67
.Lelse_ench_combine_level_66:
    mov rbx, rsi
.Lendif_ench_combine_level_67:
.Lendif_ench_combine_level_65:
    cmp rbx, r9
    jle .Lelse_ench_combine_level_68
    mov rax, r9
    jmp .Lret_ench_combine_level_56
.Lelse_ench_combine_level_68:
    cmp rbx, 0
    jge .Lelse_ench_combine_level_69
    xor eax, eax
    jmp .Lret_ench_combine_level_56
.Lelse_ench_combine_level_69:
    mov rax, rbx
.Lret_ench_combine_level_56:
    pop rbx
    ret

    .globl ench_anvil_cost
    .type ench_anvil_cost, @function
ench_anvil_cost:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    cmp r12, 0
    jg .Lelse_ench_anvil_cost_71
    xor eax, eax
    jmp .Lret_ench_anvil_cost_70
.Lelse_ench_anvil_cost_71:
    mov rdi, rbx
    call ench_rarity
    mov r13, rax
    cmp r13, 0
    jge .Lelse_ench_anvil_cost_72
    xor r13d, r13d
.Lelse_ench_anvil_cost_72:
    cmp r13, 3
    jle .Lelse_ench_anvil_cost_73
    mov r13, 3
.Lelse_ench_anvil_cost_73:
    mov rax, 1
    mov rcx, r13
    shl rax, cl
    imul rax, r12
.Lret_ench_anvil_cost_70:
    pop r13
    pop r12
    pop rbx
    ret

    .globl ench_prior_work_penalty
    .type ench_prior_work_penalty, @function
ench_prior_work_penalty:
    cmp rdi, 0
    jg .Lelse_ench_prior_work_penalty_75
    xor eax, eax
    jmp .Lret_ench_prior_work_penalty_74
.Lelse_ench_prior_work_penalty_75:
    cmp rdi, 6
    jle .Lelse_ench_prior_work_penalty_76
    mov rax, 63
    jmp .Lret_ench_prior_work_penalty_74
.Lelse_ench_prior_work_penalty_76:
    mov rax, 1
    mov rcx, rdi
    shl rax, cl
    sub rax, 1
.Lret_ench_prior_work_penalty_74:
    ret

    .globl ench_total_anvil_cost
    .type ench_total_anvil_cost, @function
ench_total_anvil_cost:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov r14, rcx
    cmp rbx, 0
    jge .Lelse_ench_total_anvil_cost_78
    xor ebx, ebx
.Lelse_ench_total_anvil_cost_78:
    mov rax, rbx
    push rax
    mov rdi, r12
    mov rsi, r13
    sub rsp, 8
    call ench_anvil_cost
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    push rax
    mov rdi, r14
    sub rsp, 8
    call ench_prior_work_penalty
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r15, rax
    cmp r15, 0
    jge .Lelse_ench_total_anvil_cost_79
    xor eax, eax
    jmp .Lret_ench_total_anvil_cost_77
.Lelse_ench_total_anvil_cost_79:
    mov rax, r15
.Lret_ench_total_anvil_cost_77:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl ench_too_expensive
    .type ench_too_expensive, @function
ench_too_expensive:
    cmp rdi, 40
    jl .Lelse_ench_too_expensive_81
    mov rax, 1
    jmp .Lret_ench_too_expensive_80
.Lelse_ench_too_expensive_81:
    xor eax, eax
.Lret_ench_too_expensive_80:
    ret

    .globl ench_repair_cost
    .type ench_repair_cost, @function
ench_repair_cost:
    cmp rdi, 0
    jg .Lelse_ench_repair_cost_83
    xor eax, eax
    jmp .Lret_ench_repair_cost_82
.Lelse_ench_repair_cost_83:
    cmp rsi, 0
    jg .Lelse_ench_repair_cost_84
    xor eax, eax
    jmp .Lret_ench_repair_cost_82
.Lelse_ench_repair_cost_84:
    cmp rdi, 4
    jle .Lelse_ench_repair_cost_85
    mov rdi, 4
.Lelse_ench_repair_cost_85:
    mov rax, 2
    mov r10, rdi
    imul r10, rsi
    add rax, r10
.Lret_ench_repair_cost_82:
    ret

    .globl ench_grindstone_xp
    .type ench_grindstone_xp, @function
ench_grindstone_xp:
    cmp rdi, 0
    jg .Lelse_ench_grindstone_xp_87
    xor eax, eax
    jmp .Lret_ench_grindstone_xp_86
.Lelse_ench_grindstone_xp_87:
    mov rax, rdi
    add rax, 1
.Lret_ench_grindstone_xp_86:
    ret

    .globl ench_protection_epf
    .type ench_protection_epf, @function
ench_protection_epf:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov r14, rcx
    mov r15, r8
    cmp r15, 0
    jne .Lelse_ench_protection_epf_89
    cmp rbx, 0
    jle .Lelse_ench_protection_epf_90
    mov rax, rbx
    jmp .Lret_ench_protection_epf_88
.Lelse_ench_protection_epf_90:
    xor eax, eax
    jmp .Lret_ench_protection_epf_88
.Lelse_ench_protection_epf_89:
    cmp r15, 1
    jne .Lelse_ench_protection_epf_91
    cmp r12, 0
    jle .Lelse_ench_protection_epf_92
    mov rax, r12
    jmp .Lret_ench_protection_epf_88
.Lelse_ench_protection_epf_92:
    xor eax, eax
    jmp .Lret_ench_protection_epf_88
.Lelse_ench_protection_epf_91:
    cmp r15, 2
    jne .Lelse_ench_protection_epf_93
    cmp r13, 0
    jle .Lelse_ench_protection_epf_94
    mov rax, r13
    jmp .Lret_ench_protection_epf_88
.Lelse_ench_protection_epf_94:
    xor eax, eax
    jmp .Lret_ench_protection_epf_88
.Lelse_ench_protection_epf_93:
    cmp r15, 3
    jne .Lelse_ench_protection_epf_95
    cmp r14, 0
    jle .Lelse_ench_protection_epf_96
    mov rax, r14
    jmp .Lret_ench_protection_epf_88
.Lelse_ench_protection_epf_96:
    xor eax, eax
    jmp .Lret_ench_protection_epf_88
.Lelse_ench_protection_epf_95:
    xor eax, eax
.Lret_ench_protection_epf_88:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl ench_protection_cap
    .type ench_protection_cap, @function
ench_protection_cap:
    cmp rdi, 0
    jge .Lelse_ench_protection_cap_98
    xor eax, eax
    jmp .Lret_ench_protection_cap_97
.Lelse_ench_protection_cap_98:
    cmp rdi, 20
    jle .Lelse_ench_protection_cap_99
    mov rax, 20
    jmp .Lret_ench_protection_cap_97
.Lelse_ench_protection_cap_99:
    mov rax, rdi
.Lret_ench_protection_cap_97:
    ret

    .globl ench_damage_after_protection
    .type ench_damage_after_protection, @function
ench_damage_after_protection:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    cmp rbx, 0
    jg .Lelse_ench_damage_after_protection_101
    xor eax, eax
    jmp .Lret_ench_damage_after_protection_100
.Lelse_ench_damage_after_protection_101:
    mov rdi, r12
    call ench_protection_cap
    mov r13, rax
    mov rax, rbx
    mov r10, 100
    mov r11, 4
    imul r11, r13
    sub r10, r11
    imul rax, r10
    mov r10, 100
    cqo
    idiv r10
.Lret_ench_damage_after_protection_100:
    pop r13
    pop r12
    pop rbx
    ret

    .globl ench_armor_damage_after
    .type ench_armor_damage_after, @function
ench_armor_damage_after:
    push rbx
    push r12
    mov r8, rdx
    cmp r8, 0
    jg .Lelse_ench_armor_damage_after_103
    xor eax, eax
    jmp .Lret_ench_armor_damage_after_102
.Lelse_ench_armor_damage_after_103:
    cmp rdi, 0
    jg .Lelse_ench_armor_damage_after_104
    mov rax, r8
    jmp .Lret_ench_armor_damage_after_102
.Lelse_ench_armor_damage_after_104:
    cmp rsi, 0
    jge .Lelse_ench_armor_damage_after_105
    xor esi, esi
.Lelse_ench_armor_damage_after_105:
    mov rbx, 2
    mov rcx, rax
    mov r10, rsi
    mov rax, r10
    mov r11, 4
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add rbx, r10
    cmp rbx, 1
    jge .Lelse_ench_armor_damage_after_106
    mov rbx, 1
.Lelse_ench_armor_damage_after_106:
    mov r9, rdi
    mov rcx, rax
    mov r10, r8
    mov rax, r10
    mov r11, rbx
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    sub r9, r10
    mov r11, rax
    mov r12, rdi
    mov rax, r12
    mov r10, 5
    cqo
    idiv r10
    mov r12, rax
    mov rax, r11
    cmp r9, r12
    jge .Lelse_ench_armor_damage_after_107
    mov r9, r12
.Lelse_ench_armor_damage_after_107:
    cmp r9, 0
    jge .Lelse_ench_armor_damage_after_108
    xor r9d, r9d
.Lelse_ench_armor_damage_after_108:
    cmp r9, 20
    jle .Lelse_ench_armor_damage_after_109
    mov r9, 20
.Lelse_ench_armor_damage_after_109:
    mov rax, r8
    mov r10, 25
    sub r10, r9
    imul rax, r10
    mov r10, 25
    cqo
    idiv r10
.Lret_ench_armor_damage_after_102:
    pop r12
    pop rbx
    ret

    .globl ench_sharpness_bonus10
    .type ench_sharpness_bonus10, @function
ench_sharpness_bonus10:
    cmp rdi, 0
    jg .Lelse_ench_sharpness_bonus10_111
    xor eax, eax
    jmp .Lret_ench_sharpness_bonus10_110
.Lelse_ench_sharpness_bonus10_111:
    mov rax, 5
    mov r10, 5
    imul r10, rdi
    add rax, r10
.Lret_ench_sharpness_bonus10_110:
    ret

    .globl ench_smite_bonus10
    .type ench_smite_bonus10, @function
ench_smite_bonus10:
    cmp rdi, 0
    jg .Lelse_ench_smite_bonus10_113
    xor eax, eax
    jmp .Lret_ench_smite_bonus10_112
.Lelse_ench_smite_bonus10_113:
    mov rax, 25
    imul rax, rdi
.Lret_ench_smite_bonus10_112:
    ret

    .globl ench_bane_bonus10
    .type ench_bane_bonus10, @function
ench_bane_bonus10:
    cmp rdi, 0
    jg .Lelse_ench_bane_bonus10_115
    xor eax, eax
    jmp .Lret_ench_bane_bonus10_114
.Lelse_ench_bane_bonus10_115:
    mov rax, 25
    imul rax, rdi
.Lret_ench_bane_bonus10_114:
    ret

    .globl ench_efficiency_bonus
    .type ench_efficiency_bonus, @function
ench_efficiency_bonus:
    cmp rdi, 0
    jg .Lelse_ench_efficiency_bonus_117
    xor eax, eax
    jmp .Lret_ench_efficiency_bonus_116
.Lelse_ench_efficiency_bonus_117:
    mov rax, rdi
    imul rax, rdi
    add rax, 1
.Lret_ench_efficiency_bonus_116:
    ret

    .globl ench_unbreaking_should_damage
    .type ench_unbreaking_should_damage, @function
ench_unbreaking_should_damage:
    cmp rdi, 0
    jge .Lelse_ench_unbreaking_should_damage_119
    xor edi, edi
.Lelse_ench_unbreaking_should_damage_119:
    cmp rsi, 0
    jge .Lelse_ench_unbreaking_should_damage_120
    xor esi, esi
.Lelse_ench_unbreaking_should_damage_120:
    mov rax, rsi
    mov r10, rdi
    add r10, 1
    cqo
    idiv r10
    mov rax, rdx
    cmp rax, 0
    je .Lelse_ench_unbreaking_should_damage_121
    mov rax, 1
    jmp .Lret_ench_unbreaking_should_damage_118
.Lelse_ench_unbreaking_should_damage_121:
    xor eax, eax
.Lret_ench_unbreaking_should_damage_118:
    ret

    .globl ench_thorns_chance
    .type ench_thorns_chance, @function
ench_thorns_chance:
    cmp rdi, 0
    jg .Lelse_ench_thorns_chance_123
    xor eax, eax
    jmp .Lret_ench_thorns_chance_122
.Lelse_ench_thorns_chance_123:
    mov rax, rdi
    imul rax, rax, 15
.Lret_ench_thorns_chance_122:
    ret

    .globl ench_thorns_damage
    .type ench_thorns_damage, @function
ench_thorns_damage:
    cmp rdi, 0
    jg .Lelse_ench_thorns_damage_125
    xor eax, eax
    jmp .Lret_ench_thorns_damage_124
.Lelse_ench_thorns_damage_125:
    cmp rsi, 0
    jge .Lelse_ench_thorns_damage_126
    xor esi, esi
.Lelse_ench_thorns_damage_126:
    mov r8, rdi
    imul r8, r8, 15
    cmp rsi, r8
    jl .Lelse_ench_thorns_damage_127
    xor eax, eax
    jmp .Lret_ench_thorns_damage_124
.Lelse_ench_thorns_damage_127:
    mov rax, 1
    mov rcx, rax
    mov r10, rsi
    mov rax, r10
    mov r11, rdi
    add r11, 1
    cqo
    idiv r11
    mov r10, rdx
    mov rax, rcx
    add rax, r10
.Lret_ench_thorns_damage_124:
    ret

    .globl ench_looting_roll
    .type ench_looting_roll, @function
ench_looting_roll:
    cmp rdi, 0
    jg .Lelse_ench_looting_roll_129
    xor eax, eax
    jmp .Lret_ench_looting_roll_128
.Lelse_ench_looting_roll_129:
    cmp rsi, 0
    jge .Lelse_ench_looting_roll_130
    xor esi, esi
.Lelse_ench_looting_roll_130:
    mov rax, rsi
    mov r10, rdi
    add r10, 1
    cqo
    idiv r10
    mov rax, rdx
.Lret_ench_looting_roll_128:
    ret

    .globl ench_fortune_roll
    .type ench_fortune_roll, @function
ench_fortune_roll:
    cmp rdi, 0
    jg .Lelse_ench_fortune_roll_132
    xor eax, eax
    jmp .Lret_ench_fortune_roll_131
.Lelse_ench_fortune_roll_132:
    cmp rsi, 0
    jge .Lelse_ench_fortune_roll_133
    xor esi, esi
.Lelse_ench_fortune_roll_133:
    mov r11, rax
    mov r8, rsi
    mov rax, r8
    mov r10, rdi
    add r10, 2
    cqo
    idiv r10
    mov r8, rdx
    mov rax, r11
    sub r8, 1
    cmp r8, 0
    jge .Lelse_ench_fortune_roll_134
    xor eax, eax
    jmp .Lret_ench_fortune_roll_131
.Lelse_ench_fortune_roll_134:
    mov rax, r8
.Lret_ench_fortune_roll_131:
    ret

    .globl ench_respiration_safe
    .type ench_respiration_safe, @function
ench_respiration_safe:
    cmp rdi, 0
    jg .Lelse_ench_respiration_safe_136
    xor eax, eax
    jmp .Lret_ench_respiration_safe_135
.Lelse_ench_respiration_safe_136:
    cmp rsi, 0
    jge .Lelse_ench_respiration_safe_137
    xor esi, esi
.Lelse_ench_respiration_safe_137:
    mov rax, rsi
    mov r10, rdi
    add r10, 1
    cqo
    idiv r10
    mov rax, rdx
    cmp rax, 0
    je .Lelse_ench_respiration_safe_138
    mov rax, 1
    jmp .Lret_ench_respiration_safe_135
.Lelse_ench_respiration_safe_138:
    xor eax, eax
.Lret_ench_respiration_safe_135:
    ret

    .globl ench_swim_speed
    .type ench_swim_speed, @function
ench_swim_speed:
    cmp rdi, 0
    jg .Lelse_ench_swim_speed_140
    xor eax, eax
    jmp .Lret_ench_swim_speed_139
.Lelse_ench_swim_speed_140:
    cmp rsi, 0
    jge .Lelse_ench_swim_speed_141
    xor esi, esi
.Lelse_ench_swim_speed_141:
    mov rax, rdi
    mov rcx, rax
    mov r10, rdi
    imul r10, rsi
    mov rax, r10
    mov r11, 3
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add rax, r10
.Lret_ench_swim_speed_139:
    ret

    .globl ench_swift_sneak_pct
    .type ench_swift_sneak_pct, @function
ench_swift_sneak_pct:
    cmp rdi, 0
    jg .Lelse_ench_swift_sneak_pct_143
    xor eax, eax
    jmp .Lret_ench_swift_sneak_pct_142
.Lelse_ench_swift_sneak_pct_143:
    mov rax, rdi
    imul rax, rax, 15
.Lret_ench_swift_sneak_pct_142:
    ret

    .globl ench_frost_radius
    .type ench_frost_radius, @function
ench_frost_radius:
    cmp rdi, 0
    jg .Lelse_ench_frost_radius_145
    xor eax, eax
    jmp .Lret_ench_frost_radius_144
.Lelse_ench_frost_radius_145:
    mov rax, rdi
    add rax, 2
.Lret_ench_frost_radius_144:
    ret

    .globl ench_soul_speed_bonus
    .type ench_soul_speed_bonus, @function
ench_soul_speed_bonus:
    cmp rdi, 0
    jg .Lelse_ench_soul_speed_bonus_147
    xor eax, eax
    jmp .Lret_ench_soul_speed_bonus_146
.Lelse_ench_soul_speed_bonus_147:
    mov rax, rdi
    imul rax, rax, 5
.Lret_ench_soul_speed_bonus_146:
    ret

    .globl ench_fire_aspect_seconds
    .type ench_fire_aspect_seconds, @function
ench_fire_aspect_seconds:
    cmp rdi, 0
    jg .Lelse_ench_fire_aspect_seconds_149
    xor eax, eax
    jmp .Lret_ench_fire_aspect_seconds_148
.Lelse_ench_fire_aspect_seconds_149:
    mov rax, rdi
    imul rax, rax, 4
.Lret_ench_fire_aspect_seconds_148:
    ret

    .globl ench_knockback_bonus
    .type ench_knockback_bonus, @function
ench_knockback_bonus:
    cmp rdi, 0
    jg .Lelse_ench_knockback_bonus_151
    xor eax, eax
    jmp .Lret_ench_knockback_bonus_150
.Lelse_ench_knockback_bonus_151:
    mov rax, rdi
.Lret_ench_knockback_bonus_150:
    ret

    .globl ench_sweeping_pct
    .type ench_sweeping_pct, @function
ench_sweeping_pct:
    cmp rdi, 0
    jg .Lelse_ench_sweeping_pct_153
    xor eax, eax
    jmp .Lret_ench_sweeping_pct_152
.Lelse_ench_sweeping_pct_153:
    mov rax, rdi
    imul rax, rax, 100
    mov r10, rdi
    add r10, 1
    cqo
    idiv r10
.Lret_ench_sweeping_pct_152:
    ret

    .globl ench_power_damage
    .type ench_power_damage, @function
ench_power_damage:
    cmp rdi, 0
    jg .Lelse_ench_power_damage_155
    xor eax, eax
    jmp .Lret_ench_power_damage_154
.Lelse_ench_power_damage_155:
    cmp rsi, 0
    jge .Lelse_ench_power_damage_156
    xor esi, esi
.Lelse_ench_power_damage_156:
    mov rax, rdi
    mov r10, 100
    mov r11, 25
    imul r11, rsi
    add r10, r11
    imul rax, r10
    mov r10, 100
    cqo
    idiv r10
.Lret_ench_power_damage_154:
    ret

    .globl ench_punch_bonus
    .type ench_punch_bonus, @function
ench_punch_bonus:
    cmp rdi, 0
    jg .Lelse_ench_punch_bonus_158
    xor eax, eax
    jmp .Lret_ench_punch_bonus_157
.Lelse_ench_punch_bonus_158:
    mov rax, rdi
.Lret_ench_punch_bonus_157:
    ret

    .globl ench_luck_of_sea_bonus
    .type ench_luck_of_sea_bonus, @function
ench_luck_of_sea_bonus:
    cmp rdi, 0
    jg .Lelse_ench_luck_of_sea_bonus_160
    xor eax, eax
    jmp .Lret_ench_luck_of_sea_bonus_159
.Lelse_ench_luck_of_sea_bonus_160:
    mov rax, rdi
    imul rax, rax, 2
.Lret_ench_luck_of_sea_bonus_159:
    ret

    .globl ench_lure_delay
    .type ench_lure_delay, @function
ench_lure_delay:
    cmp rdi, 0
    jg .Lelse_ench_lure_delay_162
    xor eax, eax
    jmp .Lret_ench_lure_delay_161
.Lelse_ench_lure_delay_162:
    cmp rsi, 0
    jg .Lelse_ench_lure_delay_163
    mov rax, rdi
    jmp .Lret_ench_lure_delay_161
.Lelse_ench_lure_delay_163:
    mov r8, rsi
    imul r8, r8, 100
    cmp rdi, r8
    jg .Lelse_ench_lure_delay_164
    xor eax, eax
    jmp .Lret_ench_lure_delay_161
.Lelse_ench_lure_delay_164:
    mov rax, rdi
    sub rax, r8
.Lret_ench_lure_delay_161:
    ret

    .globl ench_impaling_damage10
    .type ench_impaling_damage10, @function
ench_impaling_damage10:
    cmp rdi, 0
    jg .Lelse_ench_impaling_damage10_166
    xor eax, eax
    jmp .Lret_ench_impaling_damage10_165
.Lelse_ench_impaling_damage10_166:
    cmp rsi, 0
    jne .Lelse_ench_impaling_damage10_167
    xor eax, eax
    jmp .Lret_ench_impaling_damage10_165
.Lelse_ench_impaling_damage10_167:
    mov rax, 25
    imul rax, rdi
.Lret_ench_impaling_damage10_165:
    ret

    .globl ench_quick_charge_ticks
    .type ench_quick_charge_ticks, @function
ench_quick_charge_ticks:
    cmp rdi, 0
    jge .Lelse_ench_quick_charge_ticks_169
    xor edi, edi
.Lelse_ench_quick_charge_ticks_169:
    cmp rdi, 3
    jle .Lelse_ench_quick_charge_ticks_170
    mov rdi, 3
.Lelse_ench_quick_charge_ticks_170:
    mov rax, 25
    mov r10, 5
    imul r10, rdi
    sub rax, r10
.Lret_ench_quick_charge_ticks_168:
    ret

    .globl ench_piercing_cap
    .type ench_piercing_cap, @function
ench_piercing_cap:
    cmp rdi, 0
    jge .Lelse_ench_piercing_cap_172
    xor edi, edi
.Lelse_ench_piercing_cap_172:
    cmp rdi, 4
    jle .Lelse_ench_piercing_cap_173
    mov rdi, 4
.Lelse_ench_piercing_cap_173:
    mov rax, rdi
    add rax, 1
.Lret_ench_piercing_cap_171:
    ret

    .globl ench_density_bonus10
    .type ench_density_bonus10, @function
ench_density_bonus10:
    cmp rdi, 0
    jg .Lelse_ench_density_bonus10_175
    xor eax, eax
    jmp .Lret_ench_density_bonus10_174
.Lelse_ench_density_bonus10_175:
    mov rax, 5
    imul rax, rdi
.Lret_ench_density_bonus10_174:
    ret

    .globl ench_breach_armor
    .type ench_breach_armor, @function
ench_breach_armor:
    cmp rdi, 0
    jg .Lelse_ench_breach_armor_177
    xor eax, eax
    jmp .Lret_ench_breach_armor_176
.Lelse_ench_breach_armor_177:
    cmp rsi, 0
    jg .Lelse_ench_breach_armor_178
    mov rax, rdi
    jmp .Lret_ench_breach_armor_176
.Lelse_ench_breach_armor_178:
    mov r8, 15
    imul r8, rsi
    cmp r8, 100
    jle .Lelse_ench_breach_armor_179
    mov r8, 100
.Lelse_ench_breach_armor_179:
    mov rax, rdi
    mov r10, 100
    sub r10, r8
    imul rax, r10
    mov r10, 100
    cqo
    idiv r10
.Lret_ench_breach_armor_176:
    ret

    .globl ench_riptide_speed
    .type ench_riptide_speed, @function
ench_riptide_speed:
    mov r8, rdx
    cmp rdi, 0
    jg .Lelse_ench_riptide_speed_181
    xor eax, eax
    jmp .Lret_ench_riptide_speed_180
.Lelse_ench_riptide_speed_181:
    cmp r8, 0
    jne .Lelse_ench_riptide_speed_182
    mov rax, rdi
    jmp .Lret_ench_riptide_speed_180
.Lelse_ench_riptide_speed_182:
    cmp rsi, 0
    jg .Lelse_ench_riptide_speed_183
    mov rax, rdi
    jmp .Lret_ench_riptide_speed_180
.Lelse_ench_riptide_speed_183:
    mov rax, rdi
    mov rcx, rax
    mov r10, rdi
    imul r10, rsi
    mov rax, r10
    mov r11, 2
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add rax, r10
.Lret_ench_riptide_speed_180:
    ret

    .globl ench_multishot_count
    .type ench_multishot_count, @function
ench_multishot_count:
    cmp rdi, 0
    jg .Lelse_ench_multishot_count_185
    mov rax, rsi
    jmp .Lret_ench_multishot_count_184
.Lelse_ench_multishot_count_185:
    cmp rsi, 0
    jg .Lelse_ench_multishot_count_186
    mov rax, rsi
    jmp .Lret_ench_multishot_count_184
.Lelse_ench_multishot_count_186:
    mov rax, rsi
    add rax, 2
.Lret_ench_multishot_count_184:
    ret

    .globl ench_protection_reduction
    .type ench_protection_reduction, @function
ench_protection_reduction:
    push rbx
    mov rbx, rdi
    mov rax, 4
    push rax
    mov rdi, rbx
    sub rsp, 8
    call ench_protection_cap
    add rsp, 8
    mov rcx, rax
    pop rax
    imul rax, rcx
.Lret_ench_protection_reduction_187:
    pop rbx
    ret

.section .rodata

.Ltbl_ench_item_enchantability:
    .byte 15, 5, 14, 10, 15, 22, 15, 12, 15, 1
.Ltbl_ench_max_level:
    .byte 4, 4, 4, 4, 4, 3, 1, 3, 3, 2, 1, 3, 3, 5, 5, 5, 2, 2, 3, 3, 5, 1, 3, 3, 5, 2, 1, 1, 3, 3, 3, 5
    .byte 3, 1, 1, 3, 4, 5, 4, 3, 1, 1
.Ltbl_ench_rarity:
    .byte 0, 1, 1, 2, 1, 2, 3, 3, 2, 2, 3, 3, 3, 0, 1, 1, 1, 2, 2, 2, 0, 3, 1, 2, 0, 1, 2, 3, 2, 2, 1, 1
    .byte 2, 3, 2, 1, 1, 0, 2, 2, 3, 3
.Ltbl_ench_is_treasure:
    .byte 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1
    .byte 1

.section .note.GNU-stack,"",@progbits
