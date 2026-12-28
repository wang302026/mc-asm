.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl ld_type
    .type ld_type, @function
ld_type:
    cmp rdi, 1447
    jae .Lout_ld_type
    lea rdx, [rip + .Ltbl_ld_type]
    movsx rax, byte ptr [rdx + rdi]
    ret
.Lout_ld_type:
    mov rax, -1
    ret

    .globl ld_pool_count
    .type ld_pool_count, @function
ld_pool_count:
    cmp rdi, 1447
    jae .Lout_ld_pool_count
    lea rdx, [rip + .Ltbl_ld_pool_count]
    movsx rax, byte ptr [rdx + rdi]
    ret
.Lout_ld_pool_count:
    mov rax, -1
    ret

    .globl ld_entry_count
    .type ld_entry_count, @function
ld_entry_count:
    cmp rdi, 1447
    jae .Lout_ld_entry_count
    lea rdx, [rip + .Ltbl_ld_entry_count]
    movsx rax, byte ptr [rdx + rdi]
    ret
.Lout_ld_entry_count:
    mov rax, -1
    ret

    .globl ld_total_weight
    .type ld_total_weight, @function
ld_total_weight:
    cmp rdi, 1447
    jae .Lout_ld_total_weight
    lea rdx, [rip + .Ltbl_ld_total_weight]
    movsx rax, word ptr [rdx + rdi*2]
    ret
.Lout_ld_total_weight:
    mov rax, -1
    ret

    .globl ld_first_weight
    .type ld_first_weight, @function
ld_first_weight:
    cmp rdi, 1447
    jae .Lout_ld_first_weight
    lea rdx, [rip + .Ltbl_ld_first_weight]
    movsx rax, byte ptr [rdx + rdi]
    ret
.Lout_ld_first_weight:
    mov rax, -1
    ret

    .globl ld_first_quality
    .type ld_first_quality, @function
ld_first_quality:
    cmp rdi, 1447
    jae .Lout_ld_first_quality
    lea rdx, [rip + .Ltbl_ld_first_quality]
    movsx rax, byte ptr [rdx + rdi]
    ret
.Lout_ld_first_quality:
    mov rax, -1
    ret

    .globl ld_rolls_min
    .type ld_rolls_min, @function
ld_rolls_min:
    cmp rdi, 1447
    jae .Lout_ld_rolls_min
    lea rdx, [rip + .Ltbl_ld_rolls_min]
    movsx rax, byte ptr [rdx + rdi]
    ret
.Lout_ld_rolls_min:
    mov rax, -1
    ret

    .globl ld_rolls_max
    .type ld_rolls_max, @function
ld_rolls_max:
    cmp rdi, 1447
    jae .Lout_ld_rolls_max
    lea rdx, [rip + .Ltbl_ld_rolls_max]
    movsx rax, byte ptr [rdx + rdi]
    ret
.Lout_ld_rolls_max:
    mov rax, -1
    ret

    .globl ld_condition_count
    .type ld_condition_count, @function
ld_condition_count:
    cmp rdi, 1447
    jae .Lout_ld_condition_count
    lea rdx, [rip + .Ltbl_ld_condition_count]
    movsx rax, byte ptr [rdx + rdi]
    ret
.Lout_ld_condition_count:
    mov rax, -1
    ret

    .globl ld_modifier_count
    .type ld_modifier_count, @function
ld_modifier_count:
    cmp rdi, 1447
    jae .Lout_ld_modifier_count
    lea rdx, [rip + .Ltbl_ld_modifier_count]
    movsx rax, byte ptr [rdx + rdi]
    ret
.Lout_ld_modifier_count:
    mov rax, -1
    ret

    .globl ld_nested_table_count
    .type ld_nested_table_count, @function
ld_nested_table_count:
    cmp rdi, 1447
    jae .Lout_ld_nested_table_count
    lea rdx, [rip + .Ltbl_ld_nested_table_count]
    movsx rax, byte ptr [rdx + rdi]
    ret
.Lout_ld_nested_table_count:
    mov rax, -1
    ret

    .globl ld_first_item
    .type ld_first_item, @function
ld_first_item:
    cmp rdi, 1447
    jae .Lout_ld_first_item
    lea rdx, [rip + .Ltbl_ld_first_item]
    movsx rax, word ptr [rdx + rdi*2]
    ret
.Lout_ld_first_item:
    mov rax, -1
    ret

    .globl ld_first_modifier
    .type ld_first_modifier, @function
ld_first_modifier:
    cmp rdi, 1447
    jae .Lout_ld_first_modifier
    lea rdx, [rip + .Ltbl_ld_first_modifier]
    movsx rax, byte ptr [rdx + rdi]
    ret
.Lout_ld_first_modifier:
    mov rax, -1
    ret

    .globl ld_first_condition
    .type ld_first_condition, @function
ld_first_condition:
    cmp rdi, 1447
    jae .Lout_ld_first_condition
    lea rdx, [rip + .Ltbl_ld_first_condition]
    movsx rax, byte ptr [rdx + rdi]
    ret
.Lout_ld_first_condition:
    mov rax, -1
    ret

    .globl ld_max_depth
    .type ld_max_depth, @function
ld_max_depth:
    cmp rdi, 1447
    jae .Lout_ld_max_depth
    lea rdx, [rip + .Ltbl_ld_max_depth]
    movsx rax, byte ptr [rdx + rdi]
    ret
.Lout_ld_max_depth:
    mov rax, -1
    ret

    .globl ld_sequence_hash
    .type ld_sequence_hash, @function
ld_sequence_hash:
    cmp rdi, 1447
    jae .Lout_ld_sequence_hash
    lea rdx, [rip + .Ltbl_ld_sequence_hash]
    mov rax, qword ptr [rdx + rdi*8]
    ret
.Lout_ld_sequence_hash:
    mov rax, -1
    ret

    .globl ld_valid
    .type ld_valid, @function
ld_valid:
    cmp rdi, 0
    jge .Lelse_ld_valid_18
    xor eax, eax
    jmp .Lret_ld_valid_17
.Lelse_ld_valid_18:
    cmp rdi, 1447
    jl .Lelse_ld_valid_19
    xor eax, eax
    jmp .Lret_ld_valid_17
.Lelse_ld_valid_19:
    mov rax, 1
.Lret_ld_valid_17:
    ret

    .globl ld_is_block
    .type ld_is_block, @function
ld_is_block:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call ld_type
    cmp rax, 0
    jne .Lelse_ld_is_block_21
    mov rax, 1
    jmp .Lret_ld_is_block_20
.Lelse_ld_is_block_21:
    xor eax, eax
.Lret_ld_is_block_20:
    pop rbx
    ret

    .globl ld_is_entity
    .type ld_is_entity, @function
ld_is_entity:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call ld_type
    cmp rax, 1
    jne .Lelse_ld_is_entity_23
    mov rax, 1
    jmp .Lret_ld_is_entity_22
.Lelse_ld_is_entity_23:
    xor eax, eax
.Lret_ld_is_entity_22:
    pop rbx
    ret

    .globl ld_is_chest
    .type ld_is_chest, @function
ld_is_chest:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call ld_type
    cmp rax, 2
    jne .Lelse_ld_is_chest_25
    mov rax, 1
    jmp .Lret_ld_is_chest_24
.Lelse_ld_is_chest_25:
    xor eax, eax
.Lret_ld_is_chest_24:
    pop rbx
    ret

    .globl ld_is_gameplay
    .type ld_is_gameplay, @function
ld_is_gameplay:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov rdi, rbx
    call ld_type
    mov r12, rax
    lea rax, [r12 - 3]
    cmp rax, 8
    jae .Lswout_ld_is_gameplay_27
    lea rdx, [rip + .Ltbl_ld_is_gameplay_16]
    movzx eax, byte ptr [rdx + rax]
    jmp .Lret_ld_is_gameplay_26
.Lswout_ld_is_gameplay_27:
    xor eax, eax
    jmp .Lret_ld_is_gameplay_26
.Lret_ld_is_gameplay_26:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl ld_roll_span
    .type ld_roll_span, @function
ld_roll_span:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov rdi, rbx
    call ld_rolls_min
    mov r12, rax
    mov rdi, rbx
    call ld_rolls_max
    mov r13, rax
    cmp r12, 0
    jge .Lelse_ld_roll_span_29
    xor eax, eax
    jmp .Lret_ld_roll_span_28
.Lelse_ld_roll_span_29:
    cmp r13, r12
    jge .Lelse_ld_roll_span_30
    xor eax, eax
    jmp .Lret_ld_roll_span_28
.Lelse_ld_roll_span_30:
    mov rax, r13
    sub rax, r12
.Lret_ld_roll_span_28:
    pop r13
    pop r12
    pop rbx
    ret

    .globl ld_avg_rolls_x100
    .type ld_avg_rolls_x100, @function
ld_avg_rolls_x100:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov rdi, rbx
    call ld_valid
    cmp rax, 0
    jne .Lelse_ld_avg_rolls_x100_32
    xor eax, eax
    jmp .Lret_ld_avg_rolls_x100_31
.Lelse_ld_avg_rolls_x100_32:
    mov rdi, rbx
    call ld_rolls_min
    mov r12, rax
    mov rdi, rbx
    call ld_rolls_max
    mov r13, rax
    cmp r13, r12
    jge .Lelse_ld_avg_rolls_x100_33
    xor eax, eax
    jmp .Lret_ld_avg_rolls_x100_31
.Lelse_ld_avg_rolls_x100_33:
    mov rax, r12
    add rax, r13
    imul rax, rax, 50
.Lret_ld_avg_rolls_x100_31:
    pop r13
    pop r12
    pop rbx
    ret

    .globl ld_has_conditions
    .type ld_has_conditions, @function
ld_has_conditions:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call ld_condition_count
    cmp rax, 0
    jle .Lelse_ld_has_conditions_35
    mov rax, 1
    jmp .Lret_ld_has_conditions_34
.Lelse_ld_has_conditions_35:
    xor eax, eax
.Lret_ld_has_conditions_34:
    pop rbx
    ret

    .globl ld_has_modifiers
    .type ld_has_modifiers, @function
ld_has_modifiers:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call ld_modifier_count
    cmp rax, 0
    jle .Lelse_ld_has_modifiers_37
    mov rax, 1
    jmp .Lret_ld_has_modifiers_36
.Lelse_ld_has_modifiers_37:
    xor eax, eax
.Lret_ld_has_modifiers_36:
    pop rbx
    ret

    .globl ld_has_nested
    .type ld_has_nested, @function
ld_has_nested:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call ld_nested_table_count
    cmp rax, 0
    jle .Lelse_ld_has_nested_39
    mov rax, 1
    jmp .Lret_ld_has_nested_38
.Lelse_ld_has_nested_39:
    xor eax, eax
.Lret_ld_has_nested_38:
    pop rbx
    ret

    .globl ld_has_entries
    .type ld_has_entries, @function
ld_has_entries:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call ld_entry_count
    cmp rax, 0
    jle .Lelse_ld_has_entries_41
    mov rax, 1
    jmp .Lret_ld_has_entries_40
.Lelse_ld_has_entries_41:
    xor eax, eax
.Lret_ld_has_entries_40:
    pop rbx
    ret

    .globl ld_avg_weight_x100
    .type ld_avg_weight_x100, @function
ld_avg_weight_x100:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov rdi, rbx
    call ld_valid
    cmp rax, 0
    jne .Lelse_ld_avg_weight_x100_43
    xor eax, eax
    jmp .Lret_ld_avg_weight_x100_42
.Lelse_ld_avg_weight_x100_43:
    mov rdi, rbx
    call ld_entry_count
    mov r12, rax
    mov rdi, rbx
    call ld_total_weight
    mov r13, rax
    cmp r12, 0
    jg .Lelse_ld_avg_weight_x100_44
    xor eax, eax
    jmp .Lret_ld_avg_weight_x100_42
.Lelse_ld_avg_weight_x100_44:
    mov rax, r13
    imul rax, rax, 100
    mov r10, r12
    cqo
    idiv r10
.Lret_ld_avg_weight_x100_42:
    pop r13
    pop r12
    pop rbx
    ret

    .globl ld_entry_chance_x10000
    .type ld_entry_chance_x10000, @function
ld_entry_chance_x10000:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov rdi, rbx
    call ld_valid
    cmp rax, 0
    jne .Lelse_ld_entry_chance_x10000_46
    xor eax, eax
    jmp .Lret_ld_entry_chance_x10000_45
.Lelse_ld_entry_chance_x10000_46:
    mov rdi, rbx
    call ld_first_weight
    mov r12, rax
    mov rdi, rbx
    call ld_total_weight
    mov r13, rax
    cmp r12, 0
    jg .Lelse_ld_entry_chance_x10000_47
    xor eax, eax
    jmp .Lret_ld_entry_chance_x10000_45
.Lelse_ld_entry_chance_x10000_47:
    cmp r13, 0
    jg .Lelse_ld_entry_chance_x10000_48
    xor eax, eax
    jmp .Lret_ld_entry_chance_x10000_45
.Lelse_ld_entry_chance_x10000_48:
    mov rax, r12
    imul rax, rax, 10000
    mov r10, r13
    cqo
    idiv r10
.Lret_ld_entry_chance_x10000_45:
    pop r13
    pop r12
    pop rbx
    ret

    .globl ld_is_single_entry
    .type ld_is_single_entry, @function
ld_is_single_entry:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call ld_entry_count
    cmp rax, 1
    jne .Lelse_ld_is_single_entry_50
    mov rax, 1
    jmp .Lret_ld_is_single_entry_49
.Lelse_ld_is_single_entry_50:
    xor eax, eax
.Lret_ld_is_single_entry_49:
    pop rbx
    ret

    .globl ld_is_self_block_drop
    .type ld_is_self_block_drop, @function
ld_is_self_block_drop:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call ld_type
    cmp rax, 0
    je .Lelse_ld_is_self_block_drop_52
    xor eax, eax
    jmp .Lret_ld_is_self_block_drop_51
.Lelse_ld_is_self_block_drop_52:
    mov rdi, rbx
    call ld_pool_count
    cmp rax, 1
    je .Lelse_ld_is_self_block_drop_53
    xor eax, eax
    jmp .Lret_ld_is_self_block_drop_51
.Lelse_ld_is_self_block_drop_53:
    mov rdi, rbx
    call ld_rolls_min
    cmp rax, 1
    je .Lelse_ld_is_self_block_drop_54
    xor eax, eax
    jmp .Lret_ld_is_self_block_drop_51
.Lelse_ld_is_self_block_drop_54:
    mov rdi, rbx
    call ld_rolls_max
    cmp rax, 1
    je .Lelse_ld_is_self_block_drop_55
    xor eax, eax
    jmp .Lret_ld_is_self_block_drop_51
.Lelse_ld_is_self_block_drop_55:
    mov rdi, rbx
    call ld_entry_count
    cmp rax, 1
    je .Lelse_ld_is_self_block_drop_56
    xor eax, eax
    jmp .Lret_ld_is_self_block_drop_51
.Lelse_ld_is_self_block_drop_56:
    mov rax, 1
.Lret_ld_is_self_block_drop_51:
    pop rbx
    ret

    .globl ld_complexity_score
    .type ld_complexity_score, @function
ld_complexity_score:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov rdi, rbx
    call ld_valid
    cmp rax, 0
    jne .Lelse_ld_complexity_score_58
    xor eax, eax
    jmp .Lret_ld_complexity_score_57
.Lelse_ld_complexity_score_58:
    mov rdi, rbx
    call ld_pool_count
    imul rax, rax, 4
    push rax
    mov rdi, rbx
    sub rsp, 8
    call ld_entry_count
    add rsp, 8
    imul rax, rax, 2
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r12, rax
    mov rax, r12
    push rax
    mov rdi, rbx
    sub rsp, 8
    call ld_condition_count
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    push rax
    mov rdi, rbx
    sub rsp, 8
    call ld_modifier_count
    add rsp, 8
    imul rax, rax, 2
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r12, rax
    mov rax, r12
    push rax
    mov rdi, rbx
    sub rsp, 8
    call ld_nested_table_count
    add rsp, 8
    imul rax, rax, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    push rax
    mov rdi, rbx
    sub rsp, 8
    call ld_max_depth
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r12, rax
    mov rax, r12
.Lret_ld_complexity_score_57:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl ld_compare_complexity
    .type ld_compare_complexity, @function
ld_compare_complexity:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call ld_complexity_score
    mov r13, rax
    mov rdi, r12
    call ld_complexity_score
    mov r14, rax
    cmp r13, r14
    jge .Lelse_ld_compare_complexity_60
    mov rax, -1
    jmp .Lret_ld_compare_complexity_59
.Lelse_ld_compare_complexity_60:
    cmp r13, r14
    jle .Lelse_ld_compare_complexity_61
    mov rax, 1
    jmp .Lret_ld_compare_complexity_59
.Lelse_ld_compare_complexity_61:
    xor eax, eax
.Lret_ld_compare_complexity_59:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl ld_compare_rolls
    .type ld_compare_rolls, @function
ld_compare_rolls:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call ld_avg_rolls_x100
    mov r13, rax
    mov rdi, r12
    call ld_avg_rolls_x100
    mov r14, rax
    cmp r13, r14
    jge .Lelse_ld_compare_rolls_63
    mov rax, -1
    jmp .Lret_ld_compare_rolls_62
.Lelse_ld_compare_rolls_63:
    cmp r13, r14
    jle .Lelse_ld_compare_rolls_64
    mov rax, 1
    jmp .Lret_ld_compare_rolls_62
.Lelse_ld_compare_rolls_64:
    xor eax, eax
.Lret_ld_compare_rolls_62:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl ld_first_mod_is
    .type ld_first_mod_is, @function
ld_first_mod_is:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call ld_first_modifier
    cmp rax, r12
    jne .Lelse_ld_first_mod_is_66
    mov rax, 1
    jmp .Lret_ld_first_mod_is_65
.Lelse_ld_first_mod_is_66:
    xor eax, eax
.Lret_ld_first_mod_is_65:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl ld_first_cond_is
    .type ld_first_cond_is, @function
ld_first_cond_is:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call ld_first_condition
    cmp rax, r12
    jne .Lelse_ld_first_cond_is_68
    mov rax, 1
    jmp .Lret_ld_first_cond_is_67
.Lelse_ld_first_cond_is_68:
    xor eax, eax
.Lret_ld_first_cond_is_67:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl ld_first_item_is
    .type ld_first_item_is, @function
ld_first_item_is:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call ld_first_item
    cmp rax, r12
    jne .Lelse_ld_first_item_is_70
    mov rax, 1
    jmp .Lret_ld_first_item_is_69
.Lelse_ld_first_item_is_70:
    xor eax, eax
.Lret_ld_first_item_is_69:
    add rsp, 8
    pop r12
    pop rbx
    ret

.section .rodata

.Ltbl_ld_type:
    .byte 5, 5, 5, 5, 5, 5, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9, 6, 1, 1, 1, 1, 1, 1
    .byte 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
    .byte 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 8, 8, 8, 4, 4, 4, 7, 7, 7, 7, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4
    .byte 4, 4, 4, 4, 10, 4, 4, 6, 6, 6, 2, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3
    .byte 3, 2, 2, 2, 2, 2, 6
.Ltbl_ld_pool_count:
    .byte 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 0, 1
    .byte 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 2, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 2, 2, 2, 2, 2
    .byte 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
    .byte 2, 2, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 0, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 2, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 3, 4, 3, 2, 1, 5, 4, 5, 4, 7, 3, 2, 2, 2, 1, 2, 6, 2, 4, 3, 4, 3, 4, 2, 1, 2, 1, 1, 1, 1, 3, 1
    .byte 3, 1, 1, 1, 1, 1, 1, 3, 3, 1, 1, 2, 2, 1, 1, 1, 2, 2, 1, 2, 2, 2, 1, 1, 2, 4, 1, 1, 1, 0, 0, 0
    .byte 0, 0, 0, 1, 3, 1, 0, 1, 1, 2, 2, 2, 1, 2, 0, 2, 1, 1, 2, 5, 0, 1, 0, 2, 0, 0, 3, 0, 1, 0, 3, 0
    .byte 2, 1, 3, 0, 2, 1, 1, 0, 2, 1, 1, 0, 1, 3, 1, 1, 1, 0, 0, 1, 0, 1, 2, 3, 1, 2, 2, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 2, 1, 1, 0, 1, 2, 1, 3, 1, 0, 0, 1, 2, 2, 0, 0, 1, 0, 1
    .byte 2, 0, 3, 0, 1, 4, 1, 1, 2, 3, 1, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 2, 1, 1
.Ltbl_ld_entry_count:
    .byte 8, 6, 10, 10, 31, 12, 17, 1, 1, 1, 1, 1, 4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 5, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 4, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 3, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 0, 1, 1, 1, 0, 1
    .byte 1, 3, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 3, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 5, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 3, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 1, 1, 1, 1, 1, 1
    .byte 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 3, 0, 1, 3, 1, 1, 1, 1, 1, 4, 0, 0, 1, 5, 1, 1, 1, 3, 1, 3, 1, 1, 1, 1
    .byte 1, 3, 5, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 6, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1, 3, 0, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 5, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 4, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 4, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 6, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 2, 2, 2, 2, 2
    .byte 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
    .byte 2, 2, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 4, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 19, 3, 3, 0, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 2, 1, 6, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 3, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 3, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 3, 1, 4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 6, 1, 1, 1
    .byte 34, 20, 23, 30, 5, 23, 27, 39, 30, 18, 23, 27, 8, 15, 1, 15, 14, 27, 14, 24, 15, 26, 16, 23, 8, 6, 10, 5, 8, 9, 4, 9
    .byte 4, 5, 10, 5, 11, 5, 14, 16, 15, 4, 6, 7, 10, 7, 6, 8, 12, 12, 8, 12, 14, 10, 6, 8, 22, 26, 12, 1, 1, 0, 0, 0
    .byte 0, 0, 0, 1, 3, 1, 0, 1, 1, 2, 2, 2, 1, 2, 0, 2, 1, 1, 2, 8, 0, 1, 0, 2, 0, 0, 3, 0, 1, 0, 5, 0
    .byte 2, 1, 5, 0, 2, 1, 4, 0, 2, 1, 1, 0, 1, 3, 1, 1, 1, 0, 0, 1, 0, 2, 2, 3, 1, 2, 18, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 2, 1, 2, 0, 1, 2, 1, 3, 1, 0, 0, 1, 2, 2, 0, 0, 1, 0, 1
    .byte 7, 0, 3, 0, 1, 6, 1, 1, 4, 3, 3, 5, 4, 1, 7, 4, 3, 4, 13, 6, 4, 1, 5, 2, 2, 3, 2, 14, 1, 1, 1, 16
    .byte 4, 1, 3, 2, 19, 2, 1, 1, 1, 2, 8, 2, 3, 1, 1, 17, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 5, 1, 5, 12, 1, 1
.Ltbl_ld_total_weight:
    .word 8, 8, 15, 15, 45, 12, 17, 1, 1, 1, 1, 1, 4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 1, 5, 1, 1, 1, 1, 1, 1, 1, 1, 1, 4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 4, 1, 1, 1, 1, 1, 1, 1, 1, 4, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 1, 1, 3, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3
    .word 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 0, 1, 1, 1, 0, 1, 1, 3, 1, 1, 2, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 3
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 5, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 3, 1, 1
    .word 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 3, 0, 1, 3, 1, 1, 1, 1, 1, 4, 0, 0, 1, 5, 1, 1
    .word 1, 3, 1, 3, 1, 1, 1, 1, 1, 3, 5, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1
    .word 1, 1, 1, 1, 1, 4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 6
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1
    .word 1, 1, 1, 3, 0, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 5, 1, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 4, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 6, 1, 1, 3, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 3, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
    .word 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3
    .word 1, 1, 1, 1, 4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1
    .word 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1
    .word 1, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 19, 3, 3, 0, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 4, 1, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 0, 0, 2, 1, 6, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 3, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 3, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 3, 1, 4, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 4
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 6, 1, 1, 1, 34, 20, 229, 164, 9, 41, 136, 144
    .word 134, 242, 304, 104, 64, 92, 30, 93, 46, 401, 230, 275, 421, 309, 60, 111, 62, 53, 19, 36, 86, 33, 12, 25
    .word 12, 15, 29, 10, 23, 12, 18, 241, 227, 8, 28, 53, 39, 11, 23, 13, 46, 49, 23, 56, 57, 19, 19, 53
    .word 110, 324, 29, 1, 1, 0, 0, 0, 0, 0, 0, 1, 3, 1, 0, 1, 1, 2, 2, 2, 1, 2, 0, 2
    .word 1, 1, 2, 14, 0, 1, 0, 2, 0, 0, 3, 0, 1, 0, 7, 0, 2, 1, 5, 0, 2, 1, 4, 0
    .word 2, 1, 1, 0, 1, 3, 1, 1, 1, 0, 0, 1, 0, 4, 2, 3, 1, 2, 18, 1, 1, 1, 1, 1
    .word 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 2, 1, 2, 0, 1, 2, 1, 3, 1, 0, 0
    .word 1, 2, 4, 0, 0, 1, 0, 1, 8, 0, 3, 0, 1, 6, 1, 1, 4, 3, 7, 8, 5, 1, 62, 4
    .word 100, 100, 110, 6, 4, 1, 5, 2, 2, 3, 2, 39, 1, 1, 1, 16, 4, 1, 3, 700, 469, 2, 1, 1
    .word 1, 2, 351, 2, 3, 1, 1, 17, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .word 1, 10, 1, 10, 12, 1, 1
.Ltbl_ld_first_weight:
    .byte 1, 2, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 0, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 0, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 20, 1, 1, 1, 15, 6, 15, 1, 5, 5, 15, 3, 30, 5, 1, 40, 1, 8, 90, 20, 1, 10, 10, 20, 1, 1, 1, 1, 8, 4
    .byte 8, 5, 5, 3, 3, 4, 2, 10, 10, 2, 1, 10, 1, 1, 1, 1, 1, 1, 6, 1, 1, 1, 2, 1, 3, 20, 4, 1, 1, 0, 0, 0
    .byte 0, 0, 0, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 1, 0, 1, 0, 0, 1, 0, 1, 0, 1, 0
    .byte 1, 1, 1, 0, 1, 1, 1, 0, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 0, 1, 0, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 0, 1, 1, 3, 0, 0, 1, 0, 1
    .byte 1, 0, 1, 0, 1, 1, 1, 1, 1, 1, 4, 1, 1, 1, 10, 1, 10, 60, 17, 1, 1, 1, 1, 1, 1, 1, 1, 26, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 5, 1, 1, 1, 1, 1, 125, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 3, 1, 3, 1, 1, 1
.Ltbl_ld_first_quality:
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0
.Ltbl_ld_rolls_min:
    .byte 1, 1, 1, 1, 1, 1, 5, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 0, 1
    .byte 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 2, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 2, 2, 2, 2, 2
    .byte 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
    .byte 2, 2, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 0, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 2, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 7, 7, 6, 6, 4, 6, 6, 8, 8, 10, 7, 3, 3, 3, 1, 3, 6, 5, 6, 5, 7, 5, 9, 3, 1, 3, 1, 2, 1, 1, 3, 1
    .byte 3, 1, 1, 1, 1, 1, 3, 4, 4, 1, 1, 2, 4, 1, 1, 1, 4, 4, 1, 4, 4, 2, 3, 3, 4, 6, 1, 1, 1, 0, 0, 0
    .byte 0, 0, 0, 1, 3, 1, 0, 1, 1, 2, 2, 2, 1, 2, 0, 2, 1, 1, 2, 5, 0, 1, 0, 2, 0, 0, 3, 0, 1, 0, 3, 0
    .byte 2, 1, 3, 0, 2, 1, 1, 0, 2, 1, 1, 0, 1, 3, 1, 1, 1, 0, 0, 1, 0, 1, 2, 3, 1, 2, 2, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 2, 1, 1, 0, 1, 2, 1, 3, 1, 0, 0, 1, 2, 2, 0, 0, 1, 0, 1
    .byte 2, 0, 3, 0, 1, 4, 1, 1, 2, 3, 1, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 2, 1, 5, 5, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 2, 1, 1
.Ltbl_ld_rolls_max:
    .byte 1, 1, 1, 1, 1, 1, 9, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 0, 1
    .byte 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 2, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 2, 2, 2, 2, 2
    .byte 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
    .byte 2, 2, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 0, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 2, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 9, 10, 8, 11, 10, 9, 7, 9, 9, 18, 9, 7, 9, 7, 2, 5, 12, 9, 6, 12, 13, 10, 9, 4, 4, 11, 3, 3, 3, 3, 5, 1
    .byte 5, 1, 1, 1, 1, 1, 5, 10, 10, 5, 5, 6, 9, 5, 5, 5, 9, 9, 5, 9, 9, 6, 8, 8, 9, 11, 1, 1, 1, 0, 0, 0
    .byte 0, 0, 0, 1, 3, 1, 0, 1, 1, 2, 2, 2, 1, 2, 0, 2, 1, 1, 2, 5, 0, 1, 0, 2, 0, 0, 3, 0, 1, 0, 3, 0
    .byte 2, 1, 3, 0, 2, 1, 1, 0, 2, 1, 1, 0, 1, 3, 1, 1, 1, 0, 0, 1, 0, 1, 2, 3, 1, 2, 2, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 2, 1, 1, 0, 1, 2, 1, 3, 1, 0, 0, 1, 2, 2, 0, 0, 1, 0, 1
    .byte 4, 0, 3, 0, 1, 4, 1, 1, 2, 3, 1, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 2, 1, 5, 5, 1, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3
    .byte 1, 1, 1, 1, 2, 1, 1
.Ltbl_ld_condition_count:
    .byte 0, 0, 0, 0, 0, 0, 0, 1, 2, 1, 1, 1, 4, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1
    .byte 1, 0, 0, 1, 4, 1, 1, 1, 1, 2, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 0, 0, 0, 2, 1, 1
    .byte 1, 1, 2, 1, 1, 1, 4, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 2, 0, 0, 1, 1, 1, 0, 1, 1, 0, 0, 0, 1, 1
    .byte 0, 1, 1, 0, 1, 1, 1, 1, 2, 0, 0, 1, 1, 1, 0, 1, 1, 0, 1, 0, 0, 0, 1, 1, 0, 1, 1, 0, 0, 1, 0, 1
    .byte 0, 1, 1, 1, 1, 2, 0, 0, 1, 1, 1, 0, 1, 1, 1, 0, 0, 0, 0, 1, 1, 0, 1, 0, 1, 0, 0, 1, 1, 1, 0, 1
    .byte 0, 1, 0, 0, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 4, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 0, 1, 1, 1, 0, 1, 1, 0, 1, 1, 0, 1, 1, 0, 1, 1, 1, 0, 1
    .byte 1, 2, 0, 1, 1, 0, 1, 1, 1, 1, 1, 2, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 1, 2, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 1, 1, 0, 1, 0, 1, 2, 0, 0, 1, 1, 1, 0, 1, 1, 0
    .byte 0, 0, 1, 1, 0, 1, 1, 1, 1, 2, 1, 1, 1, 6, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 0, 1, 1, 0, 1, 0, 0
    .byte 1, 0, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 1, 1, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1
    .byte 0, 1, 0, 1, 1, 1, 1, 1, 0, 0, 1, 1, 1, 1, 1, 0, 1, 1, 1, 0, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 2, 1
    .byte 1, 1, 1, 1, 0, 1, 1, 1, 1, 0, 0, 1, 0, 1, 1, 1, 1, 4, 0, 0, 1, 2, 0, 0, 0, 0, 1, 0, 1, 1, 0, 1
    .byte 1, 1, 2, 1, 2, 0, 0, 1, 1, 1, 0, 1, 1, 0, 0, 0, 1, 1, 0, 1, 1, 2, 0, 0, 1, 1, 1, 0, 1, 1, 0, 0
    .byte 0, 1, 1, 0, 1, 1, 0, 1, 1, 1, 1, 1, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 2, 0, 1, 1, 1
    .byte 1, 2, 1, 1, 1, 4, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 4, 1, 0, 1, 1, 1, 2, 0, 0
    .byte 1, 1, 1, 0, 1, 1, 0, 0, 0, 1, 1, 0, 1, 1, 2, 0, 0, 1, 1, 1, 0, 1, 1, 0, 0, 0, 1, 1, 0, 1, 1, 1
    .byte 2, 1, 1, 1, 2, 0, 0, 1, 1, 1, 0, 1, 1, 0, 0, 0, 1, 1, 0, 1, 1, 1, 1, 2, 0, 0, 1, 1, 1, 0, 1, 1
    .byte 0, 0, 0, 1, 1, 0, 1, 1, 1, 2, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 0, 0, 0, 1, 1, 1, 0
    .byte 1, 1, 0, 1, 1, 1, 1, 0, 1, 1, 1, 1, 0, 1, 1, 0, 1, 1, 1, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 1, 1
    .byte 1, 6, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 2, 0, 0, 1, 1, 1, 0, 1, 1, 4, 0, 0, 0, 1, 1
    .byte 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 0, 1, 1, 0, 1, 1, 1, 1, 1, 2, 1, 1, 1, 4, 1, 1
    .byte 1, 1, 1, 1, 0, 1, 1, 1, 1, 2, 0, 0, 1, 2, 0, 0, 1, 1, 1, 0, 1, 1, 0, 0, 0, 0, 1, 1, 1, 0, 1, 1
    .byte 5, 1, 0, 1, 1, 1, 0, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 1, 1, 1, 0, 1, 1, 1, 0, 1, 1, 1, 0, 1, 1, 0
    .byte 1, 1, 0, 1, 1, 1, 0, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 3, 1, 2, 2, 2, 2, 2
    .byte 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
    .byte 2, 2, 0, 1, 1, 1, 0, 1, 1, 0, 1, 1, 1, 0, 1, 2, 0, 0, 1, 1, 1, 0, 1, 1, 0, 0, 0, 1, 1, 0, 1, 1
    .byte 1, 0, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 2, 0, 0, 1, 1, 1, 0, 1, 1, 1, 0, 0, 1, 1, 1, 4, 1, 1, 0
    .byte 1, 1, 1, 0, 0, 0, 1, 1, 1, 0, 1, 1, 1, 0, 1, 1, 0, 1, 1, 0, 1, 1, 1, 0, 1, 1, 2, 1, 1, 0, 1, 1
    .byte 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 1, 0, 0, 1, 1, 1, 1, 0, 1, 1, 0, 1, 1, 0, 1, 1, 0
    .byte 1, 17, 0, 1, 0, 1, 1, 1, 1, 0, 1, 1, 1, 2, 1, 1, 1, 4, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 1
    .byte 1, 1, 1, 1, 0, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 0, 1, 1, 1, 0, 1, 1, 1, 2, 0, 0, 2, 1, 4, 0, 1, 1, 1, 2, 1, 1, 0, 1, 0, 1, 1, 0, 1, 0
    .byte 1, 0, 1, 1, 1, 0, 1, 1, 0, 2, 2, 0, 1, 0, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 2, 1, 1, 1, 1, 1, 0, 1, 1, 2, 2, 1, 2, 1, 2, 0, 0, 1, 1, 1, 0, 1, 1, 0, 0, 0, 1, 1, 1
    .byte 0, 1, 0, 1, 0, 1, 2, 0, 0, 1, 1, 1, 0, 1, 1, 4, 0, 0, 0, 1, 1, 0, 1, 0, 0, 0, 0, 0, 5, 0, 0, 0
    .byte 8, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0
    .byte 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 1, 1, 1, 0, 0, 0, 1, 0, 1, 0, 0, 0, 1, 0, 0, 1, 2, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0
    .byte 0, 0, 2, 0, 0, 0, 4, 0, 0, 0, 1, 0, 0, 1, 0, 1, 0, 0, 0, 1, 0, 0, 1, 1, 0, 1, 16, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 3, 0, 0, 1, 0, 1, 0, 0, 0, 0, 1, 1, 0, 0, 1, 0, 0
    .byte 0, 0, 1, 0, 0, 3, 0, 1, 1, 1, 0, 0, 0, 0, 0, 3, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 2, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0
.Ltbl_ld_modifier_count:
    .byte 0, 1, 0, 0, 0, 0, 17, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 4, 0, 0, 2, 0, 0
    .byte 0, 1, 1, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 2, 0, 0, 1, 0, 1, 2, 2, 1, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 1, 0, 4, 0, 0, 0, 0, 2, 0, 0, 1, 0, 0, 0, 0
    .byte 2, 0, 0, 2, 0, 0, 1, 1, 0, 4, 0, 0, 0, 0, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 2, 0, 0, 2, 0, 0, 0, 1
    .byte 2, 0, 0, 0, 1, 0, 4, 0, 0, 0, 0, 2, 0, 0, 0, 3, 1, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 1, 4, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 2, 0, 0, 0, 2, 0, 0, 2, 0, 0, 2, 0, 0, 2, 0, 0, 0, 2, 0
    .byte 0, 0, 2, 0, 1, 0, 0, 0, 0, 0, 1, 0, 2, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 1, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 2, 0, 0, 2, 0, 2, 1, 0, 4, 0, 0, 0, 0, 2, 0, 0, 1
    .byte 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 2, 0, 0, 0, 2, 3, 2, 2, 2, 2, 3, 3, 2, 0, 0, 0, 0, 0
    .byte 2, 0, 2, 0, 0, 0, 0, 1, 0, 1, 0, 0, 0, 1, 0, 2, 1, 0, 0, 2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 1, 0, 2
    .byte 0, 0, 0, 0, 2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 1, 1, 0, 0, 8, 4, 0, 2, 0, 0, 2, 0
    .byte 0, 0, 0, 1, 0, 4, 0, 0, 0, 0, 2, 0, 0, 1, 0, 0, 0, 0, 2, 0, 1, 0, 4, 0, 0, 0, 0, 2, 0, 0, 1, 0
    .byte 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 2, 0, 5, 0, 0, 1, 0, 4, 0
    .byte 0, 0, 0, 2, 0, 0, 1, 0, 0, 0, 0, 2, 0, 1, 0, 4, 0, 0, 0, 0, 2, 0, 0, 1, 0, 0, 0, 0, 2, 0, 0, 0
    .byte 0, 0, 0, 1, 0, 4, 0, 0, 0, 0, 2, 0, 0, 1, 0, 0, 0, 0, 2, 0, 0, 0, 1, 0, 4, 0, 0, 0, 0, 2, 0, 0
    .byte 1, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 4, 8, 0, 0, 0, 2
    .byte 0, 0, 2, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 3, 0, 2, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 2, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 1, 0, 4, 0, 0, 0, 0, 2, 0, 0, 2, 1, 0, 0, 0, 0
    .byte 0, 2, 0, 0, 0, 0, 0, 0, 0, 1, 0, 2, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 2, 0, 0
    .byte 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 2, 1, 1, 0, 4, 0, 0, 0, 0, 2, 0, 0, 5, 1, 0, 0, 0, 0, 0, 2, 0, 0
    .byte 5, 0, 1, 0, 0, 0, 2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 2, 0, 0, 0, 2, 0, 0, 0, 2, 0, 0, 0, 2, 0, 0, 2
    .byte 0, 0, 2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 2, 0, 0, 2, 0, 0, 0, 8, 1, 0, 4, 0, 0, 0, 0, 2, 0, 0, 1, 0, 0, 0, 0, 2, 0, 0
    .byte 0, 2, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 1, 0, 4, 0, 0, 0, 0, 2, 0, 0, 0, 3, 2, 0, 0, 0, 2, 0, 0, 2
    .byte 0, 0, 0, 1, 0, 0, 0, 0, 0, 2, 0, 0, 0, 3, 0, 0, 0, 0, 0, 2, 0, 0, 0, 8, 0, 0, 0, 0, 0, 2, 0, 0
    .byte 0, 0, 0, 0, 0, 8, 4, 4, 0, 2, 0, 2, 0, 1, 1, 0, 0, 0, 0, 1, 0, 0, 2, 0, 0, 2, 0, 0, 2, 0, 0, 2
    .byte 0, 15, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 2, 0
    .byte 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 2, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0
    .byte 0, 2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 1, 0, 2, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 1, 0, 2, 0, 0, 0, 0, 2, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 1, 0, 2, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 1, 0, 2, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0
    .byte 0, 0, 1, 0, 2, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 1, 1, 0, 4, 0, 0, 0, 0, 2, 0, 0, 1, 0, 0, 0, 0, 0
    .byte 2, 0, 5, 0, 1, 1, 0, 4, 0, 0, 0, 0, 2, 0, 0, 2, 1, 0, 0, 0, 0, 2, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0
    .byte 50, 31, 17, 27, 6, 25, 27, 41, 27, 12, 15, 20, 4, 10, 1, 5, 10, 18, 10, 22, 11, 14, 12, 8, 7, 3, 14, 5, 10, 15, 0, 11
    .byte 0, 7, 6, 0, 11, 0, 19, 11, 9, 2, 5, 5, 6, 6, 5, 2, 7, 7, 6, 7, 9, 4, 6, 6, 8, 14, 19, 1, 1, 0, 0, 0
    .byte 0, 0, 0, 2, 7, 2, 0, 2, 1, 4, 4, 1, 2, 5, 0, 2, 3, 2, 2, 6, 0, 2, 0, 2, 0, 0, 4, 0, 2, 0, 6, 0
    .byte 5, 2, 5, 0, 2, 2, 5, 0, 5, 2, 0, 0, 1, 7, 2, 2, 3, 0, 0, 2, 0, 6, 1, 5, 1, 1, 3, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 2, 3, 0, 1, 4, 2, 7, 2, 0, 0, 2, 1, 2, 0, 0, 2, 0, 0
    .byte 14, 0, 4, 0, 2, 5, 2, 2, 3, 4, 0, 2, 2, 0, 0, 0, 0, 0, 4, 5, 0, 0, 0, 0, 0, 0, 0, 26, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 17, 0, 0, 1, 0, 2, 7, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 7, 0, 7, 21, 0, 1
.Ltbl_ld_nested_table_count:
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0
    .byte 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 1, 1, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0
.Ltbl_ld_first_item:
    .word 0, 8, 13, 22, 7, 51, 63, 77, 78, 79, 80, 81, 82, 84, 85, 86, 83, 87, 88, 89, 90, 91, 92, 93
    .word 94, 95, 96, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 117, 118
    .word 119, 120, 109, 121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 132, 133, 133, 134, 135, 136, 137, 138, 139, 141
    .word 142, 143, 140, 144, 145, 146, 147, 148, 149, 150, 151, 152, 152, 153, 154, 155, 156, 157, 158, 159, 160, 161, 162, 163
    .word 164, 165, 166, 167, 168, 169, 170, 171, 172, 173, 173, 174, 175, 176, 177, 178, 179, 180, 181, 182, 183, 38, 184, 185
    .word 186, 187, 188, 189, 191, 192, 194, 195, 196, 197, 198, 199, 200, 201, 35, 35, 202, 203, 204, 205, 206, 207, 208, 209
    .word 210, 211, 212, 213, 214, 215, 216, 217, 218, 220, -1, 221, 222, 223, -1, 224, 225, 226, 228, 228, 229, 230, 231, 232
    .word 233, 233, 234, 235, 236, 237, 238, 239, 241, 242, 243, 240, 244, 245, 246, 247, 248, 249, 250, 251, 252, 253, 254, 255
    .word 256, 257, 258, 259, 260, 261, 262, 263, 264, 265, 266, 267, 268, 269, 270, 271, 272, 273, 274, 275, 26, 277, 278, 279
    .word 280, 281, 282, 283, 284, 285, 286, 287, 288, 67, 289, 290, 291, 293, 294, 295, 296, 297, 298, 299, 300, 301, 302, 303
    .word 305, 306, 307, 308, 309, 310, 311, 312, 313, 314, 315, 317, 318, 319, 320, 321, 322, 323, 324, 325, 327, 328, 329, 330
    .word 331, 332, 333, 334, 335, 336, 337, 338, 339, 340, 341, 342, 343, 344, 345, 346, 346, 347, 348, 349, 350, 351, 352, 353
    .word 354, 355, 356, 357, 358, 359, 360, 361, 362, 363, 364, 365, 366, 367, 370, 371, 372, 368, 373, 374, 375, 376, 377, 378
    .word 379, 380, 381, 382, 383, 193, 384, 385, 219, 386, 47, 387, 388, 389, 390, 391, 392, 393, 394, 395, 396, 398, 399, 400
    .word 401, 402, 403, 404, 405, 406, 407, 409, 411, 413, 415, 416, 417, 418, 419, 420, 421, 422, 423, 424, 425, 426, 426, 427
    .word 428, 429, 430, 431, 432, 433, 434, 435, 436, 437, 438, 439, 440, 441, 442, 443, 445, 446, 447, 448, 449, 450, 451, 452
    .word 453, 454, 455, 456, 457, 458, 459, 426, 460, -1, 461, 462, 463, 464, 465, 48, 466, 467, -1, -1, 468, 469, 470, 471
    .word 472, 473, 475, 476, 477, 478, 479, 480, 481, 482, 483, 485, 486, 487, 487, 488, 489, 490, 491, 492, 493, 494, 495, 496
    .word 497, 498, 499, 500, 501, 502, 33, 33, 503, 504, 505, 506, 507, 508, 509, 510, 511, 512, 513, 514, 515, 516, 517, 518
    .word 519, 520, 521, 522, 523, 524, 525, 526, 527, 262, 285, 312, 398, 528, 529, 530, 531, 532, 533, 534, 535, 536, 537, 538
    .word 539, 540, 541, 542, 543, 544, 546, 547, 548, 545, 549, 550, 551, 552, 553, 554, 555, 555, 556, 557, 558, 559, 560, 460
    .word 232, 561, 562, 563, 564, 565, 566, 566, 567, 568, 569, 570, 571, 572, 573, 574, 39, 575, 576, 577, 578, 579, 580, 581
    .word 581, 582, 583, 584, 585, 586, 587, 588, 589, 590, 591, 592, 593, 594, 595, 596, 597, 598, 599, 600, 601, 602, 602, 603
    .word 604, 605, 606, 607, 608, 609, 610, 611, 612, 613, 614, 615, 616, 617, 618, 619, 620, 620, 621, 622, 623, 624, 625, 626
    .word 627, 628, 36, 629, 630, 631, 632, 633, 634, 635, 636, 637, 638, 639, 640, 641, 642, 643, 644, 645, 646, 647, 648, 649
    .word 650, 651, 652, 104, 654, 655, 656, 657, 658, 659, 660, 661, 662, 528, 663, 664, 665, 666, 667, 668, 669, 670, 671, 672
    .word 673, 674, 675, 676, -1, 677, 679, 680, 681, 682, 326, 683, 684, 685, 686, 687, 44, 688, 690, 691, 692, 689, 693, 694
    .word 695, 696, 697, 698, 699, 444, 700, 701, 702, 703, 704, 704, 705, 706, 707, 708, 709, 710, 711, 713, 714, 715, 716, 717
    .word 718, 719, 720, 721, 722, 723, 724, 725, 726, 727, 728, 729, 730, 731, 732, 733, 734, 735, 736, 737, 738, 739, 740, 741
    .word 742, 743, 744, 745, 746, 747, 749, 750, 751, 748, 752, 753, 754, 755, 756, 757, 758, 759, 760, 761, 762, 763, 764, 764
    .word 765, 766, 767, 768, 769, 770, 771, 772, 773, 37, 774, 775, 776, 777, 778, 779, 780, 781, 782, 783, 784, 785, 786, 787
    .word 788, 789, 790, 791, 792, 793, 794, 795, 796, 797, 798, 799, 800, 801, 802, 803, 804, 805, 806, 807, 808, 809, 810, 811
    .word 812, 813, 814, 815, 816, 817, 818, 819, 820, 821, 822, 823, 824, 825, 826, 827, 828, 712, 829, 830, 831, 832, 833, 834
    .word 835, 836, 838, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48
    .word 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, -1, 232, 847, 848, 849, 850
    .word 851, 852, 853, 854, 855, 105, 856, 857, 34, 34, 858, 859, 860, 861, 862, 863, 864, 865, 42, 866, 867, 868, 869, 870
    .word 871, 872, 873, 874, 875, 876, 877, 878, 879, 880, 881, 882, 883, 884, 32, 32, 885, 886, 887, 888, 889, 890, 839, 891
    .word 892, 893, 894, 895, 896, 897, 898, 899, 900, 901, 902, 903, 904, 40, 905, 840, 906, 907, 908, 909, 910, 911, 912, 414
    .word -1, 913, 914, 915, 916, 917, 918, 316, 919, 920, 921, 922, 923, 924, 925, 926, 927, 928, 929, 930, 931, 932, 933, 935
    .word 936, 937, 938, 939, 940, 941, 942, 943, 944, 945, 946, 947, 948, 949, 950, 951, 952, 953, 954, 955, 956, 957, 958, 959
    .word 25, 960, 962, 963, -1, 965, 966, 964, 967, -1, 968, 969, 970, 971, 972, 973, 43, 974, 975, 976, 977, 841, 978, 979
    .word 980, 981, 982, 983, 984, 529, 985, 986, 987, 530, 988, 989, 990, 991, 992, 73, 993, 994, 995, 996, 997, 998, 999, 1000
    .word 1001, 1002, 1003, 1004, 1005, 1006, 1007, 1008, 1009, 1010, 1011, 1012, 1013, 1014, 1015, 1016, 1017, 1018, 1019, 1020, 1021, 1022, 1023, 1024
    .word 1025, 1026, 1027, 1028, -1, -1, 1029, 1030, 939, 936, 1031, 1032, 1033, 5, 1034, 842, 1035, 1036, -1, 49, 1037, 1038, 1039, 1040
    .word 1041, 1042, 1043, 1044, 1045, 1046, 1047, 1048, 1049, 1050, 1050, -1, 1051, 1052, 1053, 1054, 1055, 1056, 843, 1057, 1058, 1059, 1060, 1061
    .word 844, 1062, 1063, 1064, 1065, 1066, 1067, 1068, 232, 1069, 1070, 1071, 1072, 1073, 1074, 1075, 1076, 1077, 1078, 1079, 1080, 1081, 1082, 1083
    .word 1084, 1085, 1086, 1087, 1088, 1089, 1090, 1091, 1092, 1093, 1094, 1095, 1096, 1097, 1098, 1099, 1100, 1101, 1102, 1103, 1104, 1105, 1106, 1107
    .word 1108, 1109, 1110, 1111, 1112, 1113, 1114, 1115, 1116, 1117, 1118, 1119, 1120, 1121, 1122, 1123, 1124, 1125, 1126, 1127, 1128, 1129, 1130, 1131
    .word 1132, 1133, 1134, 1135, 1136, 1137, 1138, 1139, 1140, 1141, 1142, 1143, 1144, 1144, 1145, 18, 1146, 1147, 71, 71, 1148, 1149, 1150, 1151
    .word 1152, 1153, 1154, 1155, 1156, 1157, 845, 1158, 1159, 1160, 1161, 846, 1162, 1163, 1164, 1165, 1165, 1166, 1167, 1168, 1169, 1170, 1171, 1172
    .word 1173, 1174, 41, 1175, 1176, 1177, 1178, 1179, 1180, 105, 317, 761, -1, 942, 1162, 1179, 63, 4, 1210, 1211, 12, 616, 1239, 1240
    .word 1248, 1254, 4, 4, 369, 4, 63, 4, 1228, 444, 1283, 1284, 1199, 69, 1272, 1293, 1199, 190, 17, 1296, 420, 1297, -1, 63
    .word -1, 7, 434, 1211, 7, 1210, 63, 20, 20, 1199, 7, 1181, 276, 7, 7, 276, 21, 21, 1158, 180, 1236, 69, 414, 4
    .word 4, 50, 1317, 63, 1317, -1, -1, -1, -1, -1, -1, 1327, 63, 1328, -1, 1263, 49, 49, 1285, 1316, 1197, 69, -1, 6
    .word 1316, 69, 1263, 1330, -1, 1293, -1, 1332, -1, -1, 1333, -1, 1335, -1, 1330, -1, 1242, 69, 1263, -1, 835, 69, 1247, -1
    .word 69, 69, 1337, -1, 109, 63, 1285, 1338, 1242, -1, -1, 1302, -1, 1316, 1339, 70, 1184, 1292, 1314, 163, 185, 214, 357, 498
    .word 513, 576, 592, 613, 630, 718, 776, 867, 906, 1158, 1176, 1341, -1, 63, 64, 1342, -1, 960, 49, 1343, 63, 49, -1, -1
    .word 69, 1344, 936, -1, -1, 7, -1, 929, 474, -1, 20, -1, 1263, 1263, 1263, 1263, 1263, 1263, -1, 1246, 1185, 1180, 70, 1318
    .word -1, 1316, 599, 1212, 1349, 835, 1352, 1181, 414, 66, 1316, 63, 69, 190, 26, 1158, 1290, 45, 1272, 1342, 190, 1035, 1360, 1295
    .word 233, 1029, 7, 208, -1, 208, 839, -1, 163, 185, 214, 357, 498, 513, 576, 592, 613, 630, 718, 776, 867, 906, 1158, 1176
    .word 231, 1354, 1362, 1353, 1326, 1296, 517
.Ltbl_ld_first_modifier:
    .byte -1, 16, -1, -1, -1, -1, 0, -1, -1, -1, -1, -1, 0, -1, -1, -1, -1, -1, -1, 0, -1, -1, -1, -1, -1, -1, 0, -1, -1, 0, -1, -1
    .byte -1, 0, 0, -1, 0, -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, -1, -1, -1, -1, -1, -1, 0, -1, -1, 3, -1, 3, 3, 3, 7, -1, -1
    .byte -1, -1, -1, -1, -1, -1, 0, -1, -1, -1, -1, -1, -1, 0, -1, -1, -1, 3, -1, 0, -1, -1, -1, -1, 0, -1, -1, 3, -1, -1, -1, -1
    .byte 0, -1, -1, 0, -1, -1, 3, 3, -1, 0, -1, -1, -1, -1, 0, -1, -1, -1, -1, 3, -1, -1, -1, -1, 0, -1, -1, 0, -1, -1, -1, 3
    .byte 0, -1, -1, -1, 3, -1, 0, -1, -1, -1, -1, 0, -1, -1, -1, 0, 3, -1, -1, -1, -1, 0, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .byte -1, 0, 0, -1, 7, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, -1, -1, -1, -1, -1, -1, 0, -1, -1, -1, 3, -1, -1, -1, -1, -1
    .byte -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, -1, 0, -1, -1, -1, 0, -1, -1, 0, -1, -1, 7, -1, -1, 0, -1, -1, -1, 0, -1
    .byte -1, -1, 0, -1, 1, -1, -1, -1, -1, -1, 3, -1, 3, -1, -1, 0, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, 3, -1, -1, -1, -1
    .byte -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, -1, -1, -1, -1, -1, 0, -1, -1, 0, -1, 0, 3, -1, 0, -1, -1, -1, -1, 0, -1, -1, 3
    .byte -1, -1, -1, -1, 0, -1, -1, -1, -1, -1, -1, -1, -1, 0, -1, -1, -1, -1, -1, -1, 0, -1, -1, -1, -1, 0, -1, -1, -1, -1, -1, -1
    .byte -1, -1, 0, -1, -1, -1, -1, -1, -1, -1, -1, -1, 3, -1, 0, -1, -1, -1, 7, 0, 7, 7, 7, 7, 0, 0, 0, -1, -1, -1, -1, -1
    .byte 7, -1, 0, -1, -1, -1, -1, 3, -1, 3, -1, -1, -1, 3, -1, 7, 3, -1, -1, 0, -1, -1, -1, 0, -1, -1, -1, -1, -1, 3, -1, 3
    .byte -1, -1, -1, -1, 0, -1, -1, -1, 7, -1, -1, -1, -1, -1, -1, -1, -1, 0, -1, -1, 3, 0, -1, -1, 0, 0, -1, 7, -1, -1, 0, -1
    .byte -1, -1, -1, 3, -1, 0, -1, -1, -1, -1, 0, -1, -1, 3, -1, -1, -1, -1, 0, -1, 3, -1, 0, -1, -1, -1, -1, 0, -1, -1, 3, -1
    .byte -1, -1, -1, 0, -1, -1, -1, -1, -1, -1, -1, -1, 3, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 7, -1, -1, -1
    .byte -1, -1, -1, -1, -1, 0, -1, -1, -1, -1, -1, -1, 0, -1, -1, -1, -1, -1, -1, -1, -1, 0, -1, 0, -1, 0, -1, -1, 3, -1, 0, -1
    .byte -1, -1, -1, 0, -1, -1, 3, -1, -1, -1, -1, 0, -1, 3, -1, 0, -1, -1, -1, -1, 0, -1, -1, 3, -1, -1, -1, -1, 0, -1, -1, -1
    .byte -1, -1, -1, 3, -1, 0, -1, -1, -1, -1, 0, -1, -1, 3, -1, -1, -1, -1, 0, -1, -1, -1, 3, -1, 0, -1, -1, -1, -1, 0, -1, -1
    .byte 3, -1, -1, -1, -1, 0, -1, -1, -1, -1, -1, -1, -1, 0, -1, -1, -1, -1, -1, -1, -1, 0, -1, -1, -1, -1, 0, 0, -1, -1, -1, 0
    .byte -1, -1, 0, -1, -1, -1, -1, 0, -1, -1, -1, -1, -1, -1, -1, 0, -1, -1, -1, 0, -1, 7, -1, 0, -1, -1, -1, -1, -1, -1, -1, -1
    .byte -1, 0, -1, -1, -1, -1, -1, -1, 0, -1, -1, -1, -1, -1, -1, -1, 3, -1, 0, -1, -1, -1, -1, 0, -1, -1, 0, 3, -1, -1, -1, -1
    .byte -1, 0, -1, -1, -1, -1, -1, -1, -1, 3, -1, 3, -1, -1, -1, -1, 0, -1, -1, -1, -1, -1, -1, 1, -1, -1, -1, -1, -1, 0, -1, -1
    .byte -1, -1, -1, -1, 0, -1, -1, -1, -1, -1, 0, 3, 3, -1, 0, -1, -1, -1, -1, 0, -1, -1, 0, 3, -1, -1, -1, -1, -1, 0, -1, -1
    .byte 0, -1, 3, -1, -1, -1, 0, -1, -1, -1, 0, -1, -1, -1, -1, -1, 0, -1, -1, -1, 0, -1, -1, -1, 0, -1, -1, -1, 0, -1, -1, 0
    .byte -1, -1, 0, -1, -1, -1, 0, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, -1, -1, -1, -1, 7, -1, -1, -1, -1, -1, -1
    .byte -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .byte -1, -1, -1, -1, -1, -1, 0, -1, -1, 0, -1, -1, -1, 0, 3, -1, 0, -1, -1, -1, -1, 0, -1, -1, 3, -1, -1, -1, -1, 0, -1, -1
    .byte -1, 0, -1, -1, -1, -1, 0, -1, -1, -1, -1, -1, 3, -1, 0, -1, -1, -1, -1, 0, -1, -1, -1, 0, 0, -1, -1, -1, 0, -1, -1, 0
    .byte -1, -1, -1, 3, -1, -1, -1, -1, -1, 0, -1, -1, -1, 0, -1, -1, -1, -1, -1, 0, -1, -1, -1, 0, -1, -1, -1, -1, -1, 0, -1, -1
    .byte -1, -1, -1, -1, -1, 0, 0, 0, -1, 0, -1, 7, -1, 3, 3, -1, -1, -1, -1, 3, -1, -1, 0, -1, -1, 0, -1, -1, 0, -1, -1, 0
    .byte -1, 0, 0, 0, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, -1, -1, -1, -1, -1, -1, 0, -1, -1, -1, -1, -1, 0, -1
    .byte -1, -1, -1, -1, 0, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .byte -1, -1, -1, 0, -1, -1, -1, 0, -1, -1, -1, -1, -1, -1, -1, -1, 0, 0, -1, -1, -1, -1, -1, -1, -1, 3, -1, -1, -1, -1, -1, -1
    .byte -1, 0, -1, -1, -1, 0, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, -1, -1, -1, -1
    .byte -1, -1, -1, -1, -1, -1, 3, -1, 3, -1, -1, -1, -1, 0, -1, -1, -1, -1, -1, -1, 3, -1, 3, -1, -1, -1, -1, 0, -1, -1, -1, -1
    .byte -1, -1, -1, -1, 3, -1, 3, -1, -1, -1, -1, 0, -1, -1, -1, -1, -1, -1, -1, 3, -1, 3, -1, -1, -1, -1, 0, -1, -1, -1, -1, -1
    .byte -1, -1, 3, -1, 3, -1, -1, -1, -1, 0, -1, -1, -1, -1, -1, 7, 3, -1, 0, -1, -1, -1, -1, 0, -1, -1, 3, -1, -1, -1, -1, -1
    .byte 0, -1, 0, -1, 3, 3, -1, 0, -1, -1, -1, -1, 0, -1, -1, 0, 3, -1, -1, -1, -1, 0, -1, 3, -1, 0, -1, -1, -1, -1, -1, -1
    .byte 0, 0, 4, 0, 16, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0
    .byte -1, 0, 6, -1, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, -1, -1, -1
    .byte -1, -1, -1, 0, 0, 0, -1, 0, 0, 0, 0, 9, 0, 0, -1, 0, 0, 0, 0, 0, -1, 0, -1, 0, -1, -1, 0, -1, 0, -1, 0, -1
    .byte 0, 0, 0, -1, 0, 0, 0, -1, 0, 0, -1, -1, 0, 0, 0, 0, 0, -1, -1, 0, -1, 9, 0, 0, 0, 9, 0, -1, -1, -1, -1, -1
    .byte -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, 0, 0, -1, 0, 0, 0, 0, 0, -1, -1, 0, 0, 0, -1, -1, 0, -1, -1
    .byte 0, -1, 0, -1, 0, 0, 0, 0, 0, 0, -1, 15, 15, -1, -1, -1, -1, -1, 8, 8, -1, -1, -1, -1, -1, -1, -1, 0, -1, -1, -1, -1
    .byte -1, -1, -1, -1, 4, -1, -1, 0, -1, 0, 0, 0, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .byte -1, 0, -1, 0, 0, -1, 0
.Ltbl_ld_first_condition:
    .byte -1, -1, -1, -1, -1, -1, -1, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 11, 0, 0, -1, 0, 0
    .byte 0, -1, -1, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, -1, -1, -1, 1, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, -1, -1, 0, 0, 0, -1, 0, 0, -1, -1, -1, 0, 0
    .byte -1, 0, 0, -1, 0, 0, 0, 0, 0, -1, -1, 0, 0, 0, -1, 0, 0, -1, 0, -1, -1, -1, 0, 0, -1, 0, 0, -1, -1, 0, -1, 0
    .byte -1, 0, 0, 0, 0, 0, -1, -1, 0, 0, 0, -1, 0, 0, 0, -1, -1, -1, -1, 0, 0, -1, 0, -1, 0, -1, -1, 5, 0, 0, -1, 0
    .byte -1, 0, -1, -1, 1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, -1, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, -1, 0, -1, 0, 0, 0, -1, 0, 0, -1, 0, 0, -1, 0, 0, -1, 0, 0, 0, -1, 0
    .byte 0, 5, -1, 0, 1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, -1, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, -1, 0, 0, -1, 0, -1, 0, 0, -1, -1, 0, 0, 0, -1, 0, 0, -1
    .byte -1, -1, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, -1, 0, 0, -1, 0, -1, -1
    .byte 0, -1, -1, -1, 0, -1, -1, 0, -1, -1, 0, -1, 1, 0, -1, 0, 0, 0, -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, 0, 0, 0, 0
    .byte -1, 0, -1, 0, 0, 0, 0, 0, -1, -1, 0, 0, 0, 0, 0, -1, 0, 0, 0, -1, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, -1, 0, 0, 0, 8, -1, -1, 0, -1, 0, 0, 0, 0, 5, -1, -1, 0, 0, -1, -1, -1, -1, 0, -1, 0, 0, -1, 0
    .byte 0, 0, 0, 0, 0, -1, -1, 0, 0, 0, -1, 0, 0, -1, -1, -1, 0, 0, -1, 0, 0, 0, -1, -1, 0, 0, 0, -1, 0, 0, -1, -1
    .byte -1, 0, 0, -1, 0, 0, -1, 0, 0, 0, 0, 0, 0, -1, 0, -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, 0, 0, 0, -1, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, -1, -1, 3, 0, -1, 0, 0, 0, 0, -1, -1
    .byte 0, 0, 0, -1, 0, 0, -1, -1, -1, 0, 0, -1, 0, 0, 0, -1, -1, 0, 0, 0, -1, 0, 0, -1, -1, -1, 0, 0, -1, 0, 0, 0
    .byte 0, 0, 0, 0, 0, -1, -1, 0, 0, 0, -1, 0, 0, -1, -1, -1, 0, 0, -1, 0, 0, 0, 0, 0, -1, -1, 0, 0, 0, -1, 0, 0
    .byte -1, -1, -1, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 5, 0, 0, 0, 1, 0, 0, 0, -1, 0, 0, 0, -1, -1, -1, 0, 0, 0, -1
    .byte 0, 0, -1, 0, 0, 0, 0, -1, 0, 0, 0, 0, -1, 0, 0, -1, 0, 0, 0, -1, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 5, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, -1, 0, 0, 0, -1, 0, 0, 5, -1, -1, -1, 0, 0
    .byte 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, -1, 0, 5, 0, 1, 0, 0, 0, 0, 0, 5, 0, 0
    .byte 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, -1, -1, 0, 0, -1, -1, 0, 0, 0, -1, 0, 0, -1, -1, -1, -1, 0, 0, 0, -1, 0, 0
    .byte 3, 1, -1, 0, 0, 0, -1, 0, 0, 0, -1, 0, 0, 0, 0, 0, -1, 0, 0, 0, -1, 0, 0, 0, -1, 0, 0, 0, -1, 0, 0, -1
    .byte 0, 0, -1, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, -1, 0, 0, 0, -1, 0, 0, -1, 0, 0, 0, -1, 0, 0, -1, -1, 0, 0, 0, -1, 0, 0, -1, -1, -1, 0, 0, -1, 0, 0
    .byte 0, -1, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, -1, -1, 0, 0, 0, -1, 0, 0, 0, -1, -1, 0, 0, 0, 5, 0, 0, -1
    .byte 0, 0, 0, -1, -1, -1, 0, 0, 0, -1, 0, 0, 0, -1, 0, 0, -1, 0, 0, -1, 0, 0, 0, -1, 0, 0, 0, 0, 0, -1, 0, 0
    .byte 0, -1, -1, -1, -1, -1, -1, -1, -1, -1, 5, 8, 0, -1, -1, 0, -1, -1, 0, 0, 0, 0, -1, 0, 0, -1, 0, 0, -1, 0, 0, -1
    .byte 0, 2, -1, 0, -1, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, -1, 0
    .byte 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, -1, 0, 0, 0, -1, 0, 0, 0, 0, -1, -1, 1, 5, 3, -1, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, -1, 0, -1
    .byte 0, -1, 0, 0, 0, -1, 0, 0, -1, 5, 5, -1, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 5, 5, 0, 1, 0, 0, -1, -1, 0, 0, 0, -1, 0, 0, -1, -1, -1, 0, 0, 0
    .byte -1, 0, -1, 0, -1, 0, 0, -1, -1, 0, 0, 0, -1, 0, 0, 5, -1, -1, -1, 0, 0, -1, 0, -1, -1, -1, -1, -1, 2, -1, -1, -1
    .byte 4, -1, 10, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 8, -1
    .byte 8, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .byte -1, -1, -1, 7, 7, 7, -1, -1, -1, 7, -1, 8, -1, -1, -1, 2, -1, -1, 3, 7, -1, -1, -1, 7, -1, -1, 3, -1, -1, -1, 3, -1
    .byte -1, -1, 2, -1, -1, -1, 3, -1, -1, -1, 3, -1, -1, 7, -1, 7, -1, -1, -1, 2, -1, -1, 8, 3, -1, 8, 2, -1, -1, -1, -1, -1
    .byte -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 12, -1, -1, -1, 2, -1, -1, 7, -1, 7, -1, -1, -1, -1, 8, 9, -1, -1, 7, -1, -1
    .byte -1, -1, 3, -1, -1, 2, -1, 7, 3, 3, -1, -1, -1, -1, -1, 2, 2, -1, 10, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .byte -1, -1, -1, -1, -1, -1, -1, -1, -1, 1, -1, -1, 2, -1, -1, 2, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .byte -1, -1, -1, -1, -1, -1, -1
.Ltbl_ld_max_depth:
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 2, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 0, 1, 1, 1, 0, 1
    .byte 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1, 1, 1, 1, 1
    .byte 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 2, 0, 1, 2, 1, 1, 1, 1, 1, 2, 0, 0, 1, 3, 1, 1, 1, 2, 1, 2, 1, 1, 1, 1
    .byte 1, 2, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 2, 0, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 2, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 2, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 3, 2, 2, 0, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 2, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0
    .byte 0, 0, 0, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 1, 0, 1, 0, 0, 1, 0, 1, 0, 1, 0
    .byte 1, 1, 1, 0, 1, 1, 1, 0, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 0, 1, 0, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 0, 1, 1, 1, 0, 0, 1, 0, 1
    .byte 1, 0, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1
    .p2align 3
.Ltbl_ld_sequence_hash:
    .quad 2248355411, 4230504029, 1850592827, 3291598156, 2655976961, 2217405272, 1479286601, 260160156
    .quad 2843630392, 428969473, 112990965, 652941364, 3056853948, 4280168666, 579727769, 1414783648
    .quad 1879390340, 1582671740, 766266841, 1085790304, 3334012838, 1275870139, 90113661, 2299704677
    .quad 3117840217, 1114107216, 1280272015, 1264872567, 3907796138, 1837762731, 1048200773, 2865996587
    .quad 120420285, 3918397543, 1418842198, 3354783829, 1143970570, 4180640235, 2778101321, 1166440519
    .quad 1230322282, 4140047582, 1877577763, 3602745971, 2795909766, 3088751774, 3426150023, 1866856129
    .quad 831453455, 3445244206, 1189834006, 3865794146, 2337029071, 2792744962, 2268355132, 3909706069
    .quad 3064342409, 1424736956, 1442169601, 882331234, 3774931185, 4220499414, 2908702784, 3786780225
    .quad 1056841103, 527178266, 2550755918, 3211183443, 2987254275, 3018584854, 2115879726, 2896954040
    .quad 2626141087, 1658479902, 311110, 2738066802, 3339365119, 3795081010, 1324677772, 3172125669
    .quad 3446870763, 1188417787, 1446965304, 4036358828, 1697698293, 1585281638, 3674625306, 1757890790
    .quad 154891131, 3017798709, 3486004746, 2254457217, 867238804, 1359341815, 3339817326, 1032058868
    .quad 3357357885, 2627823443, 2648127801, 1268797714, 4122097260, 1050240266, 2085267762, 3613266188
    .quad 2746905717, 4186451475, 2327349600, 1626298225, 3415923829, 3911303939, 4051533062, 2976812160
    .quad 324505487, 2175026421, 323999317, 2200015372, 3463621873, 186992516, 1916479561, 3385145695
    .quad 3907124232, 538298094, 2977649993, 99628916, 825758289, 2582220559, 2563963971, 3008446148
    .quad 3379530691, 807308093, 3765726227, 1268075411, 3272247270, 2773122975, 3201348933, 2992400266
    .quad 2313221219, 3164386803, 3134630669, 1675816804, 2291232538, 3681643977, 2695864498, 3670002344
    .quad 2423413634, 3686263447, 3462801342, 4097609195, 2865112005, 3583988790, 1852316880, 3669002645
    .quad 3766495739, 1981949823, 3730071586, 4263137371, 947015022, 3880190996, 2377850289, 3965520956
    .quad 2053757952, 2539927808, 1559470240, 3870928337, 3023120955, 924816948, 52887083, 905115571
    .quad 470474594, 1370274652, 3393598233, 2886482865, 3283712030, 3620243332, 2582102929, 2622935841
    .quad 565147305, 3711235632, 675150233, 804145923, 2492214107, 3677457452, 1184823617, 3203493319
    .quad 4217996518, 141009520, 2267131134, 4211306521, 1740576786, 2452174995, 4120482554, 292204242
    .quad 4055714328, 2182845384, 2437795466, 3736654118, 918739295, 1431102018, 1081232335, 1692463138
    .quad 840931216, 3102929187, 3371990675, 1855835729, 3212642645, 3518490384, 143919670, 2831542700
    .quad 3807913484, 1912354214, 973543968, 603233422, 1820777136, 1273092584, 3165507352, 3853440673
    .quad 1694420180, 2034896096, 3325356801, 1793660807, 1319181405, 3985847761, 2080146554, 620911924
    .quad 3666896322, 3076238583, 1429249824, 2279893889, 2163109743, 3790309149, 2079516431, 1369818686
    .quad 1200145830, 2301206874, 664949410, 1996716501, 2578167740, 2381007704, 1094448211, 1304833439
    .quad 2806540445, 318779234, 2194494156, 2217937203, 1180356038, 801326362, 3676680013, 3041536937
    .quad 418333298, 3115622348, 2279551906, 2484324808, 425576099, 3291405659, 1283000620, 1054318958
    .quad 1721278897, 1266897471, 3167522746, 1871718667, 4120271354, 1617113707, 672497868, 1953644973
    .quad 465773862, 1608036703, 4151787609, 496608922, 85684564, 1365581451, 3387054545, 3141595258
    .quad 2341120308, 1391575827, 3212573508, 4246602819, 85875668, 3118169153, 3553223774, 865126178
    .quad 1077057187, 577011732, 4230054060, 779138980, 4156220037, 1057947451, 2715375992, 3340124243
    .quad 1599413286, 3969972653, 2510787428, 1282068318, 1437866311, 4258817921, 2953394209, 2334211741
    .quad 439034084, 2040208736, 893229033, 1738269565, 3465877292, 3352469012, 4193764882, 891670193
    .quad 2188545704, 932332236, 1506186836, 2921220641, 2972302200, 2605726526, 581816323, 3100877605
    .quad 2035891270, 2971197087, 1432579993, 226085958, 2556468942, 1066110844, 1268737532, 2880449752
    .quad 4098638882, 3913313074, 2592678882, 60701302, 1763648484, 370794692, 589916391, 622554457
    .quad 4028059405, 1100430172, 1580306702, 2118079198, 743473938, 342102176, 3418152227, 1866505629
    .quad 3762771059, 2991093171, 2811418497, 2644354815, 2593985288, 362686592, 2294101436, 54477620
    .quad 1132414477, 2902435110, 2099284154, 3498772084, 3727610626, 2082832198, 3881278960, 3882053361
    .quad 3040550824, 3742508377, 517715186, 3212594252, 340837610, 1642963704, 3747169110, 3776930080
    .quad 2709651552, 108673857, 2505370669, 3631209378, 1982913441, 858006923, 3711599945, 3767689376
    .quad 422493213, 1134352444, 3536788956, 2766378959, 1409196969, 592360975, 2194291327, 1703628543
    .quad 1040761633, 3952167553, 3648103064, 1549729129, 3929766103, 2763385139, 3493520342, 4053083143
    .quad 821628301, 995448602, 1178796717, 3933281744, 2637347473, 1522732535, 1954607496, 3063051056
    .quad 2713911980, 1632404849, 462513143, 198692233, 4098136317, 1014882345, 3116780864, 3919104402
    .quad 1603641475, 3631309560, 375614810, 56919716, 1423547435, 4036143861, 3649126227, 950455178
    .quad 1052914174, 2351189553, 2429015173, 2954697564, 3437647545, 1040538721, 996287466, 2904516228
    .quad 3571401458, 1742963547, 3678607570, 432218449, 2061570862, 4192682066, 386357075, 627368996
    .quad 1974541276, 2732933364, 441359829, 3075136491, 413085224, 3097615043, 2422083414, 2004095677
    .quad 3360648756, 256030574, 10220471, 300731921, 1868162403, 1299014416, 1456139572, 2766238381
    .quad 3136704878, 401244802, 3375985374, 3401465523, 2555614221, 600351554, 2294578169, 1465157228
    .quad 2687996863, 4242720934, 2019346924, 4145372357, 4190035067, 1735449842, 3793622353, 3257315287
    .quad 2204922814, 156451753, 2346885966, 2864558087, 3292844583, 1206437394, 1154124104, 2497155448
    .quad 189337768, 341480458, 2347772024, 4025533598, 3565637861, 4152258572, 1810163063, 885469314
    .quad 4152748950, 1194690333, 42063021, 1525162764, 1032946900, 1539546695, 2004634191, 1343406277
    .quad 3012055149, 1747654053, 2583055618, 3800735328, 1712651237, 3072114445, 1319352645, 1801155404
    .quad 969527405, 2843032239, 3737277655, 1091079592, 543999381, 3172467627, 1871030802, 857108028
    .quad 3083934801, 3053510207, 453605281, 989292567, 4146243204, 4146819757, 671082138, 779463408
    .quad 423867102, 3723844358, 180406984, 2530331723, 687443747, 1785157072, 1059328244, 3767193453
    .quad 2739996718, 3015855938, 3281063326, 532661107, 547765453, 265576706, 730856377, 845006636
    .quad 1000767359, 780398694, 1398455212, 3299857285, 3965704251, 554387910, 3877313535, 3289987621
    .quad 2765093034, 2401756739, 2165109971, 3341896621, 3893582340, 2540075194, 2098166633, 703073826
    .quad 3979001655, 3952219038, 748953035, 3437231781, 4255942998, 2428839920, 2259257022, 2192125399
    .quad 808017490, 698579867, 113138583, 554671987, 869207392, 2603415908, 4193672093, 1054268606
    .quad 3237184754, 2183958510, 1393364803, 3110369981, 3285737522, 4269387113, 786398492, 322092751
    .quad 4099290038, 2939304252, 3580441717, 1343638923, 1450541764, 1978285732, 3327395863, 181348804
    .quad 865194016, 1021598801, 424034746, 2113640870, 3202518594, 566337087, 1955416377, 3956959334
    .quad 1757359845, 3347309192, 3697758715, 1143750074, 2649429224, 4181113273, 3765456383, 3241027252
    .quad 2168495123, 2610079499, 2718037148, 1584978750, 1016501711, 179878631, 3637539899, 74188554
    .quad 1338354075, 1992948238, 3090315804, 2432683261, 1901902166, 3075399119, 2371508649, 2571881316
    .quad 2908788074, 1967127088, 4079875444, 66326956, 491706853, 2722267607, 2583673527, 205786000
    .quad 510919350, 3813805612, 1252427259, 3030092469, 3693482811, 4282343115, 1000240497, 534676300
    .quad 507145570, 2045937480, 81430120, 1399373982, 593055201, 2575383150, 337146671, 793053134
    .quad 1005255624, 1586613766, 3876797082, 3929016189, 558343926, 343271224, 1783055738, 888395402
    .quad 708645472, 752123643, 1604151192, 2781904619, 1274932511, 951391879, 1857878600, 121341218
    .quad 3971076571, 1298948203, 2384874111, 140133726, 2771276455, 2989869445, 3643444065, 908246826
    .quad 495975947, 1242363301, 793596072, 3306013262, 3370747183, 2894892696, 1311061881, 3705005468
    .quad 326206378, 3642518563, 3650548065, 491846862, 4169965519, 3581411479, 2587906001, 67555120
    .quad 1097896278, 3726312365, 2870417131, 1447451390, 542216579, 249578970, 3012629807, 1758231312
    .quad 623511857, 2166013210, 410992852, 2033163346, 4098375539, 748583115, 2567835598, 1593022163
    .quad 3302949637, 481822057, 785102884, 3245917641, 1623080787, 3112514580, 347005919, 2750743522
    .quad 1077104467, 2526540205, 2332322142, 2221265753, 1146452452, 2541780345, 1691663298, 445272882
    .quad 3788036692, 4164207696, 1527403673, 1579082381, 2844879612, 1435746980, 3684145346, 3938636353
    .quad 897914136, 3740962108, 3277729188, 2771857617, 3907152552, 131682958, 1569439443, 677205589
    .quad 3060814184, 3478099826, 2562710726, 1333788093, 3644129548, 2415477877, 4217314835, 503404896
    .quad 1657161585, 3676523637, 1546097411, 2910506246, 611605632, 2782519183, 812857967, 376070668
    .quad 2322595057, 2924033924, 3062962249, 4031136702, 2963712351, 1554664456, 3009320686, 3879586664
    .quad 24658317, 5060284, 502322643, 675987401, 3472067967, 4011648805, 2718769878, 948641136
    .quad 1622018727, 2596246678, 2886917957, 183132923, 3042002753, 2728640461, 167297043, 3906882971
    .quad 886661583, 370310569, 3007610895, 1647180778, 3519235819, 1651316357, 718536555, 24523521
    .quad 3573311050, 3059993572, 2277915218, 4145194756, 1546114093, 4059349923, 1106162104, 1636736873
    .quad 2713079183, 2205958751, 30201608, 4207385070, 3093043764, 1911873593, 143099410, 164164460
    .quad 4219509258, 3302198500, 1857726816, 367459305, 3210678141, 681190188, 356616722, 3754834609
    .quad 3996940968, 3736356556, 980417108, 2738738721, 2789820280, 1173923646, 1027218435, 2918395685
    .quad 1133550739, 393513050, 4050159971, 1140458963, 295368414, 3454312009, 3467348366, 4286352342
    .quad 297229275, 365883840, 2783838325, 3433673573, 640275288, 1648328361, 918175779, 3029446274
    .quad 3568695905, 659349196, 2674178599, 2383306219, 3915965543, 2097106707, 2665753062, 1013297228
    .quad 597746112, 4063512741, 1372396256, 3975212757, 3311736903, 2565467427, 1416933411, 798818981
    .quad 3812178315, 444204022, 505635100, 357110898, 3369964931, 1350821395, 1316785604, 1666056023
    .quad 3120616980, 2264684565, 2278272498, 522236141, 1519172696, 2924655005, 2973580472, 4029436798
    .quad 3853968916, 993624830, 4168105240, 2892084022, 3712222583, 3659228281, 2699048534, 1199934607
    .quad 3212520021, 3088368410, 2247501843, 1548312003, 2389181, 3950381140, 2829042986, 4224819353
    .quad 2593649298, 3577578983, 1565697198, 3743104667, 4216052021, 93686726, 3399343424, 2634185373
    .quad 3638686472, 1942499492, 3212661850, 4246211652, 2204175565, 3274385955, 3468732111, 4140812969
    .quad 2648086209, 1110367693, 2748404538, 3689032406, 4139820243, 40027200, 2318054340, 3748724925
    .quad 768907038, 1980438098, 2528621838, 1570269283, 1072889565, 1701977042, 2227235339, 3398828789
    .quad 3398052738, 2192509372, 3169152698, 2267752654, 1075410792, 1578796559, 656318308, 3033083341
    .quad 263772227, 1707670745, 4283870623, 3461086345, 1261622972, 2168912303, 4211520534, 2479934023
    .quad 4282455964, 3190295189, 935940267, 4085828511, 3208057508, 655645766, 1894229564, 1074646599
    .quad 1514633122, 2601314181, 551625928, 2389573473, 3139969255, 383398077, 2779416713, 1676704306
    .quad 3082266505, 4236699292, 3098730865, 4214260667, 3041463864, 2794099945, 3943497487, 3384891253
    .quad 202930513, 3667274107, 981181291, 2844115714, 1080364261, 1163566322, 3659105931, 571582759
    .quad 1468370398, 299050206, 1847182682, 2918564852, 4170625063, 311722085, 3965256316, 1220567149
    .quad 302363506, 1436075882, 171379095, 3987323860, 1414457897, 640903143, 3664602144, 1829529190
    .quad 1597298191, 1358024472, 2757565406, 988670631, 1545381344, 2818591014, 3622085869, 2351626926
    .quad 932164122, 4064815194, 4127658448, 2101792154, 2538903799, 1827541645, 36190129, 991564808
    .quad 1934489807, 4215539767, 1138031759, 2719624288, 213618772, 2527005264, 3159787161, 990312589
    .quad 188641532, 2156296356, 2827483842, 364218433, 3327691544, 2064584508, 615145380, 1134655185
    .quad 2269950120, 852232334, 299132115, 3334970453, 450481294, 2468656882, 422981057, 2533029447
    .quad 3177703965, 166318121, 2447083207, 3251903055, 2976130371, 395870397, 3770194805, 3737238592
    .quad 2128220640, 1549244419, 1344628181, 4176415102, 636440369, 943852819, 472023602, 3917285388
    .quad 4130138720, 2996666580, 1569918471, 3570388495, 4088520990, 2253277589, 4287852300, 1043253473
    .quad 917418488, 818108580, 3154647959, 1024331448, 399242987, 3159912412, 4236076543, 2864240948
    .quad 1110548968, 3118154779, 376266276, 1584280983, 1857174001, 523558375, 2563649095, 575063949
    .quad 3711798529, 4073955587, 3968972953, 650800994, 2241780720, 3676164773, 2374261555, 1956262361
    .quad 2316277775, 1277140088, 616622608, 3959068218, 348514970, 4011823841, 594909529, 1807882194
    .quad 3741216925, 338661429, 486642896, 1027311647, 3299771679, 1284310485, 2713372731, 2177937343
    .quad 4182528902, 3651952725, 1752212075, 1786379217, 3342675709, 2614087391, 2397133273, 3746672479
    .quad 3777419045, 466099714, 2787951932, 3915879415, 3385982390, 2156168165, 3036996691, 2556979787
    .quad 2420650204, 4140728190, 1024953185, 761205263, 2009503498, 2873155547, 4070869322, 215703259
    .quad 2834505564, 2176976189, 1424344982, 2556162063, 1709861097, 3023129770, 3673303204, 1813649127
    .quad 4119163019, 2217083724, 2668069573, 2958500852, 2322331376, 69507808, 3200065616, 3266712699
    .quad 412590798, 3842831174, 3144661901, 3089216628, 2610769499, 1284398780, 393691634, 3785123063
    .quad 517879359, 3914734418, 588530567, 2728783657, 1052920965, 3208759504, 1232649581, 551754087
    .quad 3031063896, 2407828307, 2731677550, 3396473783, 637529617, 2255608034, 3488014949, 2833202245
    .quad 2469557333, 1402464444, 3532422141, 1214780971, 2578065199, 601862514, 2907840619, 611930081
    .quad 3674114974, 2704315745, 641930572, 850186469, 1761833627, 293403452, 3039780262, 3708978248
    .quad 3877930235, 1312467986, 2366000422, 3798954982, 1798504761, 3574713864, 1690974804, 1065079871
    .quad 3281417710, 2286399349, 1017591302, 3652545920, 299007203, 793115368, 498276258, 2098382449
    .quad 35318492, 2282257884, 3376408660, 1652513599, 2349508186, 1328423522, 526896265, 3344615648
    .quad 169960351, 3656714568, 396885806, 3383907681, 1882274134, 1930947792, 756083442, 4119886648
    .quad 4112964213, 3221020450, 1065230350, 4050480055, 3214016208, 2327850480, 3809094120, 1155622897
    .quad 3568541271, 2385345068, 2834759391, 3771506, 603192281, 2118451320, 1585717909, 4214161034
    .quad 233755467, 3935201509, 1946087831, 366426204, 3170905690, 3903491696, 742311513, 2615450575
    .quad 4191675716, 1202813117, 3989258585, 1492699687, 3516139762, 2367602764, 2784989571, 3217479257
    .quad 1635249384, 2298965597, 2138201392, 768027213, 875761083, 3717427292, 529813650, 3304058714
    .quad 2928575326, 1721522666, 1812120542, 1410266451, 704391060, 1309367739, 2066654483, 2650598446
    .quad 1565597865, 920647156, 3008169541, 1679572355, 2120612533, 267174241, 1051513401, 434255286
    .quad 1248310093, 4207656028, 3522371423, 2238233768, 2669346139, 770872708, 2962283980, 3357752777
    .quad 813775392, 448600845, 3148193002, 3251643207, 2587199709, 2297512142, 2847693918, 3095233290
    .quad 106616160, 732771163, 4239475238, 2957455866, 1947739681, 1362665778, 2479558787, 3295282917
    .quad 2771243752, 1919386308, 619676717, 2572211734, 2513996876, 3747332699, 3187747895, 3663607322
    .quad 1616293907, 3302405651, 3816119572, 1002716163, 1204357887, 861989648, 1670943358, 1244908113
    .quad 3236646943, 873799688, 371772250, 775605530, 2718657574, 2464138036, 3970760268, 745203122
    .quad 689221972, 2429141699, 104974740, 626687164, 2297603293, 1333930099, 4062764845, 2491135686
    .quad 331163661, 2337488181, 2321402110, 563698622, 3141751578, 2693627133, 2586557840, 2981304868
    .quad 4120270038, 63343057, 1924658829, 3786394944, 1461076944, 4105169705, 4145771018, 330863956
    .quad 3073914066, 509284866, 3260768065, 2681251088, 480202922, 2946674080, 3707189497, 106713032
    .quad 1033396131, 3382574632, 412815675, 2063761251, 168884186, 3256992069, 1471237057, 932487466
    .quad 1999156655, 2956434847, 2670918791, 2087321430, 1469424243, 1735503431, 304539517, 1508452118
    .quad 4257648579, 2241262507, 1251606123, 2240607838, 1179076938, 2148088575, 1169778590, 3398088355
    .quad 3016353710, 2024307081, 2125711382, 3581009026, 692323403, 3430298741, 4228297436, 4127773838
    .quad 1324234300, 3044089668, 2444368449, 1771668613, 251726378, 3153108694, 1419493281, 4233504665
    .quad 2155072589, 1868084535, 2716363368, 1213595379, 3636975429, 4076161460, 726911790, 664382128
    .quad 346810121, 4001559783, 1487598618, 1712483994, 738038749, 3270234929, 4239711335, 4032950658
    .quad 4252409393, 52844206, 3799002891, 1239678508, 1667537727, 636337159, 3449610345, 3416491401
    .quad 512491912, 898447465, 3476853464, 1943682793, 185013948, 248792661, 2229160070, 768608023
    .quad 1963702625, 668465161, 3565037185, 2633457142, 1014599057, 3547906128, 2075463694, 4096496640
    .quad 2548834827, 2666500401, 3225382596, 2657589223, 4274555934, 1818399017, 3542338653, 468290535
    .quad 1155274615, 2073879906, 3919659658, 2621579137, 3040189340, 3563862886, 206466593, 3071831440
    .quad 2455595950, 3633374867, 3610306837, 2935273479, 1136370993, 2518737296, 3386531910, 4163403391
    .quad 1423243359, 3275930814, 3937995061, 745133884, 3156441803, 1809901018, 820081293, 3451802738
    .quad 3669682446, 702686422, 708219760, 3554882094, 983094599, 1560324644, 3419317759, 1760379925
    .quad 618383865, 1230457046, 1163688010, 2196417709, 3410497589, 4064289497, 714958867, 2454021716
    .quad 2494580623, 3416740969, 1329934280, 299279690, 2536041548, 4199919589, 786858171, 4000731478
    .quad 2774317586, 1911838177, 1933032934, 2159903154, 1756210932, 860068557, 4141354765
.Ltbl_ld_is_gameplay_16:
    .byte 1, 1, 1, 1, 1, 1, 1, 1

.section .note.GNU-stack,"",@progbits
