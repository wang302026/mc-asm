.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl vil_gossip_value
    .type vil_gossip_value, @function
vil_gossip_value:
    cmp rdi, 6
    jae .Lout_vil_gossip_value
    lea rdx, [rip + .Ltbl_vil_gossip_value]
    movzx eax, byte ptr [rdx + rdi]
    ret
.Lout_vil_gossip_value:
    xor eax, eax
    ret

    .globl vil_gossip_decay
    .type vil_gossip_decay, @function
vil_gossip_decay:
    cmp rdi, 0
    jg .Lelse_vil_gossip_decay_3
    xor eax, eax
    jmp .Lret_vil_gossip_decay_2
.Lelse_vil_gossip_decay_3:
    mov r8, 1
    cmp rsi, 0
    jne .Lelse_vil_gossip_decay_4
    mov r8, 2
.Lelse_vil_gossip_decay_4:
    cmp rsi, 1
    je .Lortrue_vil_gossip_decay_6
    cmp rsi, 2
    jne .Lelse_vil_gossip_decay_5
.Lortrue_vil_gossip_decay_6:
    mov r8, 1
.Lelse_vil_gossip_decay_5:
    mov rax, rdi
    sub rax, r8
    mov rdi, rax
    cmp rdi, 0
    jge .Lelse_vil_gossip_decay_7
    xor eax, eax
    jmp .Lret_vil_gossip_decay_2
.Lelse_vil_gossip_decay_7:
    mov rax, rdi
.Lret_vil_gossip_decay_2:
    ret

    .globl vil_gossip_add
    .type vil_gossip_add, @function
vil_gossip_add:
    mov r8, rdx
    mov r9, 200
    cmp r8, 0
    jle .Lelse_vil_gossip_add_9
    mov r9, r8
.Lelse_vil_gossip_add_9:
    cmp r8, 200
    jle .Lelse_vil_gossip_add_10
    mov r9, 200
.Lelse_vil_gossip_add_10:
    mov rax, rdi
    add rax, rsi
    mov rdi, rax
    cmp rdi, r9
    jle .Lelse_vil_gossip_add_11
    mov rdi, r9
.Lelse_vil_gossip_add_11:
    cmp rdi, 0
    jge .Lelse_vil_gossip_add_12
    xor eax, eax
    jmp .Lret_vil_gossip_add_8
.Lelse_vil_gossip_add_12:
    mov rax, rdi
.Lret_vil_gossip_add_8:
    ret

    .globl vil_reputation_from_gossip
    .type vil_reputation_from_gossip, @function
vil_reputation_from_gossip:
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
    mov r14, rcx
    mov qword ptr [rbp - 48], r8
    xor r15d, r15d
    mov rax, r15
    mov r10, rbx
    imul r10, r10, 5
    add rax, r10
    mov r15, rax
    mov rax, r15
    mov r10, r12
    imul r10, r10, 5
    sub rax, r10
    mov r15, rax
    mov rax, r15
    add rax, r13
    mov r15, rax
    mov rax, r15
    sub rax, r14
    mov r15, rax
    mov rax, r15
    add rax, qword ptr [rbp - 48]
    mov r15, rax
    cmp r15, 100
    jle .Lelse_vil_reputation_from_gossip_14
    mov r15, 100
.Lelse_vil_reputation_from_gossip_14:
    cmp r15, -100
    jge .Lelse_vil_reputation_from_gossip_15
    mov r15, -100
.Lelse_vil_reputation_from_gossip_15:
    mov rax, r15
.Lret_vil_reputation_from_gossip_13:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl vil_price_from_reputation
    .type vil_price_from_reputation, @function
vil_price_from_reputation:
    cmp rdi, -100
    jge .Lelse_vil_price_from_reputation_17
    mov rdi, -100
.Lelse_vil_price_from_reputation_17:
    cmp rdi, 100
    jle .Lelse_vil_price_from_reputation_18
    mov rdi, 100
.Lelse_vil_price_from_reputation_18:
    cmp rdi, 0
    jl .Lelse_vil_price_from_reputation_19
    xor eax, eax
    mov rcx, rax
    mov r10, rdi
    imul r10, r10, 2
    mov rax, r10
    mov r11, 5
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    sub rax, r10
    jmp .Lret_vil_price_from_reputation_16
.Lelse_vil_price_from_reputation_19:
    xor eax, eax
    mov rcx, rax
    mov r10, rdi
    mov rax, r10
    mov r11, 2
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    sub rax, r10
.Lret_vil_price_from_reputation_16:
    ret

    .globl vil_price_adjust
    .type vil_price_adjust, @function
vil_price_adjust:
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
    mov r14, rbx
    cmp r14, 0
    jg .Lelse_vil_price_adjust_21
    xor eax, eax
    jmp .Lret_vil_price_adjust_20
.Lelse_vil_price_adjust_21:
    mov rax, r14
    add rax, r12
    mov r14, rax
    mov rax, r14
    sub rax, qword ptr [rbp - 48]
    mov r14, rax
    mov rax, r14
    push rax
    mov rdi, qword ptr [rbp - 56]
    sub rsp, 8
    call vil_price_from_reputation
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r14, rax
    cmp r13, 0
    jle .Lelse_vil_price_adjust_22
    xor r15d, r15d
    mov r10, r13
    imul r10, r10, 5
    sub r15, r10
    cmp r15, -25
    jge .Lelse_vil_price_adjust_23
    mov r15, -25
.Lelse_vil_price_adjust_23:
    mov rax, r14
    add rax, r15
    mov r14, rax
.Lelse_vil_price_adjust_22:
    cmp r14, 1
    jge .Lelse_vil_price_adjust_24
    mov rax, 1
    jmp .Lret_vil_price_adjust_20
.Lelse_vil_price_adjust_24:
    cmp r14, 64
    jle .Lelse_vil_price_adjust_25
    mov rax, 64
    jmp .Lret_vil_price_adjust_20
.Lelse_vil_price_adjust_25:
    mov rax, r14
.Lret_vil_price_adjust_20:
    add rsp, 24
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl vil_demand_update
    .type vil_demand_update, @function
vil_demand_update:
    mov r8, rdx
    cmp r8, 0
    jg .Lelse_vil_demand_update_27
    mov rax, rdi
    jmp .Lret_vil_demand_update_26
.Lelse_vil_demand_update_27:
    mov r9, rsi
    cmp r9, 0
    jge .Lelse_vil_demand_update_28
    xor r9d, r9d
.Lelse_vil_demand_update_28:
    cmp r9, r8
    jle .Lelse_vil_demand_update_29
    mov r9, r8
.Lelse_vil_demand_update_29:
    mov rax, r9
    imul rax, rax, 2
    cmp rax, r8
    jle .Lelse_vil_demand_update_30
    mov rax, rdi
    mov rcx, rax
    mov r10, r9
    imul r10, r10, 2
    mov rax, r10
    mov r11, r8
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add rax, r10
    mov rdi, rax
    jmp .Lendif_vil_demand_update_31
.Lelse_vil_demand_update_30:
    sub rdi, 1
.Lendif_vil_demand_update_31:
    cmp rdi, 64
    jle .Lelse_vil_demand_update_32
    mov rdi, 64
.Lelse_vil_demand_update_32:
    cmp rdi, 0
    jge .Lelse_vil_demand_update_33
    xor edi, edi
.Lelse_vil_demand_update_33:
    mov rax, rdi
.Lret_vil_demand_update_26:
    ret

    .globl vil_restock_count
    .type vil_restock_count, @function
vil_restock_count:
    mov r8, 2
    cmp rdi, 3
    jl .Lelse_vil_restock_count_35
    mov r8, 3
.Lelse_vil_restock_count_35:
    cmp rsi, 0
    je .Lelse_vil_restock_count_36
    add r8, 1
.Lelse_vil_restock_count_36:
    mov rax, r8
.Lret_vil_restock_count_34:
    ret

    .globl vil_restock_interval
    .type vil_restock_interval, @function
vil_restock_interval:
    cmp rdi, 0
    jg .Lelse_vil_restock_interval_38
    xor eax, eax
    jmp .Lret_vil_restock_interval_37
.Lelse_vil_restock_interval_38:
    mov rax, 2400
.Lret_vil_restock_interval_37:
    ret

    .globl vil_tier_xp
    .type vil_tier_xp, @function
vil_tier_xp:
    cmp rdi, 0
    jg .Lelse_vil_tier_xp_40
    mov rax, 10
    jmp .Lret_vil_tier_xp_39
.Lelse_vil_tier_xp_40:
    lea rax, [rdi - 1]
    cmp rax, 4
    jae .Lswout_vil_tier_xp_41
    lea rdx, [rip + .Ltbl_vil_tier_xp_1]
    movzx eax, byte ptr [rdx + rax]
    jmp .Lret_vil_tier_xp_39
.Lswout_vil_tier_xp_41:
    xor eax, eax
    jmp .Lret_vil_tier_xp_39
.Lret_vil_tier_xp_39:
    ret

    .globl vil_tier_for_xp
    .type vil_tier_for_xp, @function
vil_tier_for_xp:
    cmp rdi, 10
    jge .Lelse_vil_tier_for_xp_43
    xor eax, eax
    jmp .Lret_vil_tier_for_xp_42
.Lelse_vil_tier_for_xp_43:
    cmp rdi, 70
    jge .Lelse_vil_tier_for_xp_44
    mov rax, 1
    jmp .Lret_vil_tier_for_xp_42
.Lelse_vil_tier_for_xp_44:
    cmp rdi, 150
    jge .Lelse_vil_tier_for_xp_45
    mov rax, 2
    jmp .Lret_vil_tier_for_xp_42
.Lelse_vil_tier_for_xp_45:
    cmp rdi, 250
    jge .Lelse_vil_tier_for_xp_46
    mov rax, 3
    jmp .Lret_vil_tier_for_xp_42
.Lelse_vil_tier_for_xp_46:
    mov rax, 4
.Lret_vil_tier_for_xp_42:
    ret

    .globl vil_tier_name
    .type vil_tier_name, @function
vil_tier_name:
    cmp rdi, 0
    jg .Lelse_vil_tier_name_48
    xor eax, eax
    jmp .Lret_vil_tier_name_47
.Lelse_vil_tier_name_48:
    cmp rdi, 1
    je .Lswcase_vil_tier_name_49
    cmp rdi, 2
    je .Lswcase_vil_tier_name_50
    cmp rdi, 3
    je .Lswcase_vil_tier_name_51
    mov rax, 4
    jmp .Lret_vil_tier_name_47
.Lswcase_vil_tier_name_49:
    mov rax, 1
    jmp .Lret_vil_tier_name_47
.Lswcase_vil_tier_name_50:
    mov rax, 2
    jmp .Lret_vil_tier_name_47
.Lswcase_vil_tier_name_51:
    mov rax, 3
    jmp .Lret_vil_tier_name_47
.Lret_vil_tier_name_47:
    ret

    .globl vil_trade_unlocked
    .type vil_trade_unlocked, @function
vil_trade_unlocked:
    cmp rdi, 0
    jge .Lelse_vil_trade_unlocked_53
    xor edi, edi
.Lelse_vil_trade_unlocked_53:
    cmp rsi, 0
    jge .Lelse_vil_trade_unlocked_54
    xor esi, esi
.Lelse_vil_trade_unlocked_54:
    cmp rdi, rsi
    jg .Lelse_vil_trade_unlocked_55
    mov rax, 1
    jmp .Lret_vil_trade_unlocked_52
.Lelse_vil_trade_unlocked_55:
    xor eax, eax
.Lret_vil_trade_unlocked_52:
    ret

    .globl vil_cure_discount
    .type vil_cure_discount, @function
vil_cure_discount:
    mov r8, rdi
    imul r8, r8, 5
    add r8, rsi
    cmp r8, 0
    jge .Lelse_vil_cure_discount_57
    xor eax, eax
    jmp .Lret_vil_cure_discount_56
.Lelse_vil_cure_discount_57:
    cmp r8, 5
    jle .Lelse_vil_cure_discount_58
    mov r8, 5
.Lelse_vil_cure_discount_58:
    mov rax, r8
.Lret_vil_cure_discount_56:
    ret

    .globl vil_hero_discount
    .type vil_hero_discount, @function
vil_hero_discount:
    cmp rdi, 0
    jg .Lelse_vil_hero_discount_60
    xor eax, eax
    jmp .Lret_vil_hero_discount_59
.Lelse_vil_hero_discount_60:
    cmp rdi, 5
    jle .Lelse_vil_hero_discount_61
    mov rdi, 5
.Lelse_vil_hero_discount_61:
    mov rax, rdi
.Lret_vil_hero_discount_59:
    ret

    .globl vil_special_price
    .type vil_special_price, @function
vil_special_price:
    cmp rsi, 0
    jg .Lelse_vil_special_price_63
    xor eax, eax
    jmp .Lret_vil_special_price_62
.Lelse_vil_special_price_63:
    mov rax, rsi
    imul rax, rax, 2
    cmp rax, rdi
    jl .Lelse_vil_special_price_64
    mov rax, rdi
    mov r10, 2
    cqo
    idiv r10
    jmp .Lret_vil_special_price_62
.Lelse_vil_special_price_64:
    xor eax, eax
.Lret_vil_special_price_62:
    ret

    .globl vil_price_clamp
    .type vil_price_clamp, @function
vil_price_clamp:
    mov r8, rdx
    cmp rdi, rsi
    jge .Lelse_vil_price_clamp_66
    mov rax, rsi
    jmp .Lret_vil_price_clamp_65
.Lelse_vil_price_clamp_66:
    cmp rdi, r8
    jle .Lelse_vil_price_clamp_67
    mov rax, r8
    jmp .Lret_vil_price_clamp_65
.Lelse_vil_price_clamp_67:
    mov rax, rdi
.Lret_vil_price_clamp_65:
    ret

    .globl vil_gossip_cap
    .type vil_gossip_cap, @function
vil_gossip_cap:
    lea rax, [rdi - 1]
    cmp rax, 4
    jae .Lout_vil_gossip_cap
    lea rdx, [rip + .Ltbl_vil_gossip_cap]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_vil_gossip_cap:
    mov rax, 200
    ret

    .globl vil_gossip_weight
    .type vil_gossip_weight, @function
vil_gossip_weight:
    mov r8, rdx
    cmp rdi, 0
    jne .Lelse_vil_gossip_weight_70
    mov rax, rsi
    jmp .Lret_vil_gossip_weight_69
.Lelse_vil_gossip_weight_70:
    cmp rdi, 5
    jne .Lelse_vil_gossip_weight_71
    mov rax, r8
    jmp .Lret_vil_gossip_weight_69
.Lelse_vil_gossip_weight_71:
    xor eax, eax
.Lret_vil_gossip_weight_69:
    ret

    .globl vil_trade_xp
    .type vil_trade_xp, @function
vil_trade_xp:
    mov r8, 2
    cmp rdi, 2
    jl .Lelse_vil_trade_xp_73
    add r8, 2
.Lelse_vil_trade_xp_73:
    cmp rdi, 4
    jl .Lelse_vil_trade_xp_74
    add r8, 2
.Lelse_vil_trade_xp_74:
    cmp rsi, 0
    je .Lelse_vil_trade_xp_75
    add r8, 1
.Lelse_vil_trade_xp_75:
    mov rax, r8
.Lret_vil_trade_xp_72:
    ret

    .globl vil_trade_uses_penalty
    .type vil_trade_uses_penalty, @function
vil_trade_uses_penalty:
    cmp rsi, 0
    jg .Lelse_vil_trade_uses_penalty_77
    xor eax, eax
    jmp .Lret_vil_trade_uses_penalty_76
.Lelse_vil_trade_uses_penalty_77:
    cmp rdi, rsi
    jl .Lelse_vil_trade_uses_penalty_78
    mov rax, 100
    jmp .Lret_vil_trade_uses_penalty_76
.Lelse_vil_trade_uses_penalty_78:
    mov r11, rax
    mov r8, rdi
    imul r8, r8, 100
    mov rax, r8
    mov r10, rsi
    cqo
    idiv r10
    mov r8, rax
    mov rax, r11
    cmp r8, 100
    jle .Lelse_vil_trade_uses_penalty_79
    mov r8, 100
.Lelse_vil_trade_uses_penalty_79:
    cmp r8, 0
    jge .Lelse_vil_trade_uses_penalty_80
    xor r8d, r8d
.Lelse_vil_trade_uses_penalty_80:
    mov rax, r8
.Lret_vil_trade_uses_penalty_76:
    ret

    .globl vil_try_restock
    .type vil_try_restock, @function
vil_try_restock:
    mov r8, rdx
    cmp r8, 0
    jg .Lelse_vil_try_restock_82
    mov rax, rdi
    jmp .Lret_vil_try_restock_81
.Lelse_vil_try_restock_82:
    cmp rsi, 0
    jg .Lelse_vil_try_restock_83
    xor eax, eax
    jmp .Lret_vil_try_restock_81
.Lelse_vil_try_restock_83:
    mov rax, rsi
.Lret_vil_try_restock_81:
    ret

    .globl vil_workstation_valid
    .type vil_workstation_valid, @function
vil_workstation_valid:
    cmp rdi, 0
    jne .Lelse_vil_workstation_valid_85
    cmp rsi, 10
    jne .Lelse_vil_workstation_valid_85
    mov rax, 1
    jmp .Lret_vil_workstation_valid_84
.Lelse_vil_workstation_valid_85:
    cmp rdi, 1
    jne .Lelse_vil_workstation_valid_86
    cmp rsi, 11
    jne .Lelse_vil_workstation_valid_86
    mov rax, 1
    jmp .Lret_vil_workstation_valid_84
.Lelse_vil_workstation_valid_86:
    cmp rdi, 2
    jne .Lelse_vil_workstation_valid_87
    cmp rsi, 12
    jne .Lelse_vil_workstation_valid_87
    mov rax, 1
    jmp .Lret_vil_workstation_valid_84
.Lelse_vil_workstation_valid_87:
    cmp rdi, 3
    jne .Lelse_vil_workstation_valid_88
    cmp rsi, 13
    jne .Lelse_vil_workstation_valid_88
    mov rax, 1
    jmp .Lret_vil_workstation_valid_84
.Lelse_vil_workstation_valid_88:
    cmp rdi, 4
    jne .Lelse_vil_workstation_valid_89
    cmp rsi, 14
    jne .Lelse_vil_workstation_valid_89
    mov rax, 1
    jmp .Lret_vil_workstation_valid_84
.Lelse_vil_workstation_valid_89:
    cmp rdi, 5
    jne .Lelse_vil_workstation_valid_90
    cmp rsi, 15
    jne .Lelse_vil_workstation_valid_90
    mov rax, 1
    jmp .Lret_vil_workstation_valid_84
.Lelse_vil_workstation_valid_90:
    cmp rdi, 6
    jne .Lelse_vil_workstation_valid_91
    cmp rsi, 16
    jne .Lelse_vil_workstation_valid_91
    mov rax, 1
    jmp .Lret_vil_workstation_valid_84
.Lelse_vil_workstation_valid_91:
    cmp rdi, 7
    jne .Lelse_vil_workstation_valid_92
    cmp rsi, 17
    jne .Lelse_vil_workstation_valid_92
    mov rax, 1
    jmp .Lret_vil_workstation_valid_84
.Lelse_vil_workstation_valid_92:
    cmp rdi, 8
    jne .Lelse_vil_workstation_valid_93
    cmp rsi, 18
    jne .Lelse_vil_workstation_valid_93
    mov rax, 1
    jmp .Lret_vil_workstation_valid_84
.Lelse_vil_workstation_valid_93:
    cmp rdi, 9
    jne .Lelse_vil_workstation_valid_94
    cmp rsi, 19
    jne .Lelse_vil_workstation_valid_94
    mov rax, 1
    jmp .Lret_vil_workstation_valid_84
.Lelse_vil_workstation_valid_94:
    cmp rdi, 10
    jne .Lelse_vil_workstation_valid_95
    cmp rsi, 20
    jne .Lelse_vil_workstation_valid_95
    mov rax, 1
    jmp .Lret_vil_workstation_valid_84
.Lelse_vil_workstation_valid_95:
    cmp rdi, 11
    jne .Lelse_vil_workstation_valid_96
    cmp rsi, 21
    jne .Lelse_vil_workstation_valid_96
    mov rax, 1
    jmp .Lret_vil_workstation_valid_84
.Lelse_vil_workstation_valid_96:
    cmp rdi, 12
    jne .Lelse_vil_workstation_valid_97
    cmp rsi, 22
    jne .Lelse_vil_workstation_valid_97
    mov rax, 1
    jmp .Lret_vil_workstation_valid_84
.Lelse_vil_workstation_valid_97:
    cmp rdi, 13
    jne .Lelse_vil_workstation_valid_98
    cmp rsi, 23
    jne .Lelse_vil_workstation_valid_98
    mov rax, 1
    jmp .Lret_vil_workstation_valid_84
.Lelse_vil_workstation_valid_98:
    xor eax, eax
.Lret_vil_workstation_valid_84:
    ret

    .globl vil_profession_name_id
    .type vil_profession_name_id, @function
vil_profession_name_id:
    cmp rdi, 0
    jge .Lelse_vil_profession_name_id_100
    xor eax, eax
    jmp .Lret_vil_profession_name_id_99
.Lelse_vil_profession_name_id_100:
    cmp rdi, 13
    jle .Lelse_vil_profession_name_id_101
    xor eax, eax
    jmp .Lret_vil_profession_name_id_99
.Lelse_vil_profession_name_id_101:
    mov rax, rdi
    add rax, 1
.Lret_vil_profession_name_id_99:
    ret

    .globl vil_trade_selection_index
    .type vil_trade_selection_index, @function
vil_trade_selection_index:
    push rbx
    push r12
    mov r8, rdx
    cmp r8, 0
    jg .Lelse_vil_trade_selection_index_103
    mov rax, -1
    jmp .Lret_vil_trade_selection_index_102
.Lelse_vil_trade_selection_index_103:
    cmp rsi, 0
    jge .Lelse_vil_trade_selection_index_104
    xor esi, esi
.Lelse_vil_trade_selection_index_104:
    cmp rsi, 4
    jle .Lelse_vil_trade_selection_index_105
    mov rsi, 4
.Lelse_vil_trade_selection_index_105:
    mov r9, rsi
    imul r9, r9, 2
    cmp r9, r8
    jl .Lelse_vil_trade_selection_index_106
    mov r9, r8
    sub r9, 1
.Lelse_vil_trade_selection_index_106:
    mov r11, rax
    mov rbx, rdi
    mov rax, rbx
    mov r10, 100000
    cqo
    idiv r10
    mov rbx, rdx
    mov rax, r11
    cmp rbx, 0
    jge .Lelse_vil_trade_selection_index_107
    neg rbx
.Lelse_vil_trade_selection_index_107:
    mov r12, r8
    sub r12, r9
    cmp r12, 0
    jg .Lelse_vil_trade_selection_index_108
    mov rax, r9
    jmp .Lret_vil_trade_selection_index_102
.Lelse_vil_trade_selection_index_108:
    mov rax, r9
    mov rcx, rax
    mov r10, rbx
    mov rax, r10
    mov r11, r12
    cqo
    idiv r11
    mov r10, rdx
    mov rax, rcx
    add rax, r10
.Lret_vil_trade_selection_index_102:
    pop r12
    pop rbx
    ret

    .globl vil_xp_to_next_tier
    .type vil_xp_to_next_tier, @function
vil_xp_to_next_tier:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov rdi, r12
    add rdi, 1
    call vil_tier_xp
    mov r13, rax
    cmp r13, 0
    jg .Lelse_vil_xp_to_next_tier_110
    xor eax, eax
    jmp .Lret_vil_xp_to_next_tier_109
.Lelse_vil_xp_to_next_tier_110:
    cmp rbx, r13
    jl .Lelse_vil_xp_to_next_tier_111
    xor eax, eax
    jmp .Lret_vil_xp_to_next_tier_109
.Lelse_vil_xp_to_next_tier_111:
    mov rax, r13
    sub rax, rbx
.Lret_vil_xp_to_next_tier_109:
    pop r13
    pop r12
    pop rbx
    ret

    .globl vil_trade_balance
    .type vil_trade_balance, @function
vil_trade_balance:
    mov r8, rdx
    mov r9, rcx
    cmp rdi, 0
    jge .Lelse_vil_trade_balance_113
    xor eax, eax
    jmp .Lret_vil_trade_balance_112
.Lelse_vil_trade_balance_113:
    cmp rsi, 0
    jge .Lelse_vil_trade_balance_114
    xor eax, eax
    jmp .Lret_vil_trade_balance_112
.Lelse_vil_trade_balance_114:
    cmp r8, 64
    jle .Lelse_vil_trade_balance_115
    mov r8, 64
.Lelse_vil_trade_balance_115:
    cmp r9, 64
    jle .Lelse_vil_trade_balance_116
    mov r9, 64
.Lelse_vil_trade_balance_116:
    cmp rdi, r8
    jg .Lelse_vil_trade_balance_117
    cmp rsi, r9
    jg .Lelse_vil_trade_balance_117
    mov rax, 1
    jmp .Lret_vil_trade_balance_112
.Lelse_vil_trade_balance_117:
    xor eax, eax
.Lret_vil_trade_balance_112:
    ret

    .globl vil_demand_from_uses
    .type vil_demand_from_uses, @function
vil_demand_from_uses:
    cmp rsi, 0
    jg .Lelse_vil_demand_from_uses_119
    xor eax, eax
    jmp .Lret_vil_demand_from_uses_118
.Lelse_vil_demand_from_uses_119:
    mov r11, rax
    mov r8, rdi
    imul r8, r8, 20
    mov rax, r8
    mov r10, rsi
    cqo
    idiv r10
    mov r8, rax
    mov rax, r11
    cmp r8, 20
    jle .Lelse_vil_demand_from_uses_120
    mov r8, 20
.Lelse_vil_demand_from_uses_120:
    cmp r8, 0
    jge .Lelse_vil_demand_from_uses_121
    xor r8d, r8d
.Lelse_vil_demand_from_uses_121:
    mov rax, r8
.Lret_vil_demand_from_uses_118:
    ret

    .globl vil_reputation_tier
    .type vil_reputation_tier, @function
vil_reputation_tier:
    cmp rdi, -100
    jg .Lelse_vil_reputation_tier_123
    xor eax, eax
    jmp .Lret_vil_reputation_tier_122
.Lelse_vil_reputation_tier_123:
    cmp rdi, -50
    jge .Lelse_vil_reputation_tier_124
    mov rax, 1
    jmp .Lret_vil_reputation_tier_122
.Lelse_vil_reputation_tier_124:
    cmp rdi, 0
    jge .Lelse_vil_reputation_tier_125
    mov rax, 2
    jmp .Lret_vil_reputation_tier_122
.Lelse_vil_reputation_tier_125:
    cmp rdi, 50
    jge .Lelse_vil_reputation_tier_126
    mov rax, 3
    jmp .Lret_vil_reputation_tier_122
.Lelse_vil_reputation_tier_126:
    cmp rdi, 100
    jge .Lelse_vil_reputation_tier_127
    mov rax, 4
    jmp .Lret_vil_reputation_tier_122
.Lelse_vil_reputation_tier_127:
    mov rax, 5
.Lret_vil_reputation_tier_122:
    ret

    .globl vil_price_for_second_item
    .type vil_price_for_second_item, @function
vil_price_for_second_item:
    cmp rsi, 0
    jne .Lelse_vil_price_for_second_item_129
    xor eax, eax
    jmp .Lret_vil_price_for_second_item_128
.Lelse_vil_price_for_second_item_129:
    cmp rdi, 1
    jg .Lelse_vil_price_for_second_item_130
    mov rax, 1
    jmp .Lret_vil_price_for_second_item_128
.Lelse_vil_price_for_second_item_130:
    mov rax, rdi
    mov r10, 2
    cqo
    idiv r10
.Lret_vil_price_for_second_item_128:
    ret

    .globl vil_gossip_total_major
    .type vil_gossip_total_major, @function
vil_gossip_total_major:
    mov rax, rdi
    sub rax, rsi
.Lret_vil_gossip_total_major_131:
    ret

    .globl vil_gossip_total_minor
    .type vil_gossip_total_minor, @function
vil_gossip_total_minor:
    mov rax, rdi
    sub rax, rsi
.Lret_vil_gossip_total_minor_132:
    ret

.section .rodata

.Ltbl_vil_gossip_value:
    .byte 5, 25, 25, 25, 20, 2
.Ltbl_vil_tier_xp_1:
    .byte 10, 70, -106, -6
.Ltbl_vil_gossip_cap:
    .byte 100, 100, 100, 100

.section .note.GNU-stack,"",@progbits
