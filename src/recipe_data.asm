.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl rd_type
    .type rd_type, @function
rd_type:
    cmp rdi, 2042
    jae .Lout_rd_type
    lea rdx, [rip + .Ltbl_rd_type]
    movsx rax, byte ptr [rdx + rdi]
    ret
.Lout_rd_type:
    mov rax, -1
    ret

    .globl rd_category
    .type rd_category, @function
rd_category:
    cmp rdi, 2042
    jae .Lout_rd_category
    lea rdx, [rip + .Ltbl_rd_category]
    movsx rax, byte ptr [rdx + rdi]
    ret
.Lout_rd_category:
    mov rax, -1
    ret

    .globl rd_result_count
    .type rd_result_count, @function
rd_result_count:
    cmp rdi, 2042
    jae .Lout_rd_result_count
    lea rdx, [rip + .Ltbl_rd_result_count]
    movsx rax, byte ptr [rdx + rdi]
    ret
.Lout_rd_result_count:
    mov rax, -1
    ret

    .globl rd_result_item
    .type rd_result_item, @function
rd_result_item:
    cmp rdi, 2042
    jae .Lout_rd_result_item
    lea rdx, [rip + .Ltbl_rd_result_item]
    movsx rax, word ptr [rdx + rdi*2]
    ret
.Lout_rd_result_item:
    mov rax, -1
    ret

    .globl rd_ingredient_count
    .type rd_ingredient_count, @function
rd_ingredient_count:
    cmp rdi, 2042
    jae .Lout_rd_ingredient_count
    lea rdx, [rip + .Ltbl_rd_ingredient_count]
    movsx rax, byte ptr [rdx + rdi]
    ret
.Lout_rd_ingredient_count:
    mov rax, -1
    ret

    .globl rd_cook_time
    .type rd_cook_time, @function
rd_cook_time:
    cmp rdi, 2042
    jae .Lout_rd_cook_time
    lea rdx, [rip + .Ltbl_rd_cook_time]
    movsx rax, word ptr [rdx + rdi*2]
    ret
.Lout_rd_cook_time:
    mov rax, -1
    ret

    .globl rd_xp_tenths
    .type rd_xp_tenths, @function
rd_xp_tenths:
    cmp rdi, 2042
    jae .Lout_rd_xp_tenths
    lea rdx, [rip + .Ltbl_rd_xp_tenths]
    movsx rax, byte ptr [rdx + rdi]
    ret
.Lout_rd_xp_tenths:
    mov rax, -1
    ret

    .globl rd_group_hash
    .type rd_group_hash, @function
rd_group_hash:
    cmp rdi, 2042
    jae .Lout_rd_group_hash
    lea rdx, [rip + .Ltbl_rd_group_hash]
    mov rax, qword ptr [rdx + rdi*8]
    ret
.Lout_rd_group_hash:
    mov rax, -1
    ret

    .globl rd_primary_item
    .type rd_primary_item, @function
rd_primary_item:
    cmp rdi, 2042
    jae .Lout_rd_primary_item
    lea rdx, [rip + .Ltbl_rd_primary_item]
    movsx rax, word ptr [rdx + rdi*2]
    ret
.Lout_rd_primary_item:
    mov rax, -1
    ret

    .globl rd_secondary_item
    .type rd_secondary_item, @function
rd_secondary_item:
    cmp rdi, 2042
    jae .Lout_rd_secondary_item
    lea rdx, [rip + .Ltbl_rd_secondary_item]
    movsx rax, word ptr [rdx + rdi*2]
    ret
.Lout_rd_secondary_item:
    mov rax, -1
    ret

    .globl rd_tertiary_item
    .type rd_tertiary_item, @function
rd_tertiary_item:
    cmp rdi, 2042
    jae .Lout_rd_tertiary_item
    lea rdx, [rip + .Ltbl_rd_tertiary_item]
    movsx rax, word ptr [rdx + rdi*2]
    ret
.Lout_rd_tertiary_item:
    mov rax, -1
    ret

    .globl rd_pattern_w
    .type rd_pattern_w, @function
rd_pattern_w:
    cmp rdi, 2042
    jae .Lout_rd_pattern_w
    lea rdx, [rip + .Ltbl_rd_pattern_w]
    movsx rax, byte ptr [rdx + rdi]
    ret
.Lout_rd_pattern_w:
    mov rax, -1
    ret

    .globl rd_pattern_h
    .type rd_pattern_h, @function
rd_pattern_h:
    cmp rdi, 2042
    jae .Lout_rd_pattern_h
    lea rdx, [rip + .Ltbl_rd_pattern_h]
    movsx rax, byte ptr [rdx + rdi]
    ret
.Lout_rd_pattern_h:
    mov rax, -1
    ret

    .globl rd_station
    .type rd_station, @function
rd_station:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov rdi, rbx
    call rd_type
    mov r12, rax
    cmp r12, 22
    jae .Lswout_rd_station_15
    lea rdx, [rip + .Ltbl_rd_station_13]
    movsx rax, byte ptr [rdx + r12]
    jmp .Lret_rd_station_14
.Lswout_rd_station_15:
    mov rax, -1
    jmp .Lret_rd_station_14
.Lret_rd_station_14:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl rd_valid
    .type rd_valid, @function
rd_valid:
    cmp rdi, 0
    jge .Lelse_rd_valid_17
    xor eax, eax
    jmp .Lret_rd_valid_16
.Lelse_rd_valid_17:
    cmp rdi, 2042
    jl .Lelse_rd_valid_18
    xor eax, eax
    jmp .Lret_rd_valid_16
.Lelse_rd_valid_18:
    mov rax, 1
.Lret_rd_valid_16:
    ret

    .globl rd_station_name
    .type rd_station_name, @function
rd_station_name:
    cmp rdi, 8
    jae .Lout_rd_station_name
    lea rdx, [rip + .Ltbl_rd_station_name]
    movsx rax, byte ptr [rdx + rdi]
    ret
.Lout_rd_station_name:
    mov rax, -1
    ret

    .globl rd_is_shaped
    .type rd_is_shaped, @function
rd_is_shaped:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov rdi, rbx
    call rd_type
    mov r12, rax
    cmp r12, 0
    je .Lswcase_rd_is_shaped_21
    cmp r12, 1
    je .Lswcase_rd_is_shaped_21
    xor eax, eax
    jmp .Lret_rd_is_shaped_20
.Lswcase_rd_is_shaped_21:
    mov rax, 1
    jmp .Lret_rd_is_shaped_20
.Lret_rd_is_shaped_20:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl rd_is_special
    .type rd_is_special, @function
rd_is_special:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov rdi, rbx
    call rd_type
    mov r12, rax
    lea rax, [r12 - 14]
    cmp rax, 8
    jae .Lswout_rd_is_special_23
    lea rdx, [rip + .Ltbl_rd_is_special_15]
    movzx eax, byte ptr [rdx + rax]
    jmp .Lret_rd_is_special_22
.Lswout_rd_is_special_23:
    xor eax, eax
    jmp .Lret_rd_is_special_22
.Lret_rd_is_special_22:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl rd_is_cooking
    .type rd_is_cooking, @function
rd_is_cooking:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov rdi, rbx
    call rd_type
    mov r12, rax
    lea rax, [r12 - 3]
    cmp rax, 4
    jae .Lswout_rd_is_cooking_25
    lea rdx, [rip + .Ltbl_rd_is_cooking_16]
    movzx eax, byte ptr [rdx + rax]
    jmp .Lret_rd_is_cooking_24
.Lswout_rd_is_cooking_25:
    xor eax, eax
    jmp .Lret_rd_is_cooking_24
.Lret_rd_is_cooking_24:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl rd_yield_score
    .type rd_yield_score, @function
rd_yield_score:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov rdi, rbx
    call rd_result_count
    mov r12, rax
    mov rdi, rbx
    call rd_ingredient_count
    mov r13, rax
    cmp r12, 0
    jg .Lelse_rd_yield_score_27
    xor eax, eax
    jmp .Lret_rd_yield_score_26
.Lelse_rd_yield_score_27:
    cmp r13, 0
    jg .Lelse_rd_yield_score_28
    mov rax, r12
    jmp .Lret_rd_yield_score_26
.Lelse_rd_yield_score_28:
    mov rax, r12
    imul rax, rax, 100
    mov r10, r13
    cqo
    idiv r10
.Lret_rd_yield_score_26:
    pop r13
    pop r12
    pop rbx
    ret

    .globl rd_total_cost
    .type rd_total_cost, @function
rd_total_cost:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov rdi, rbx
    call rd_cook_time
    mov r12, rax
    mov rdi, rbx
    call rd_xp_tenths
    mov r13, rax
    cmp r12, 0
    jg .Lelse_rd_total_cost_30
    xor eax, eax
    jmp .Lret_rd_total_cost_29
.Lelse_rd_total_cost_30:
    mov rax, r12
    mov r10, r13
    imul r10, r10, 10
    add rax, r10
.Lret_rd_total_cost_29:
    pop r13
    pop r12
    pop rbx
    ret

    .globl rd_craftable
    .type rd_craftable, @function
rd_craftable:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call rd_valid
    cmp rax, 0
    jne .Lelse_rd_craftable_32
    xor eax, eax
    jmp .Lret_rd_craftable_31
.Lelse_rd_craftable_32:
    mov rdi, rbx
    call rd_ingredient_count
    mov r13, rax
    cmp r13, 0
    jg .Lelse_rd_craftable_33
    xor eax, eax
    jmp .Lret_rd_craftable_31
.Lelse_rd_craftable_33:
    cmp r12, r13
    jge .Lelse_rd_craftable_34
    xor eax, eax
    jmp .Lret_rd_craftable_31
.Lelse_rd_craftable_34:
    mov rax, 1
.Lret_rd_craftable_31:
    pop r13
    pop r12
    pop rbx
    ret

    .globl rd_batch_count
    .type rd_batch_count, @function
rd_batch_count:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call rd_valid
    cmp rax, 0
    jne .Lelse_rd_batch_count_36
    xor eax, eax
    jmp .Lret_rd_batch_count_35
.Lelse_rd_batch_count_36:
    cmp r12, 0
    jg .Lelse_rd_batch_count_37
    xor eax, eax
    jmp .Lret_rd_batch_count_35
.Lelse_rd_batch_count_37:
    mov rdi, rbx
    call rd_ingredient_count
    mov r13, rax
    cmp r13, 0
    jg .Lelse_rd_batch_count_38
    xor eax, eax
    jmp .Lret_rd_batch_count_35
.Lelse_rd_batch_count_38:
    mov rax, r12
    mov r10, r13
    cqo
    idiv r10
.Lret_rd_batch_count_35:
    pop r13
    pop r12
    pop rbx
    ret

    .globl rd_batch_yield
    .type rd_batch_yield, @function
rd_batch_yield:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    mov rsi, r12
    call rd_batch_count
    cmp rax, 0
    jg .Lelse_rd_batch_yield_40
    xor eax, eax
    jmp .Lret_rd_batch_yield_39
.Lelse_rd_batch_yield_40:
    mov rdi, rbx
    mov rsi, r12
    call rd_batch_count
    mov r13, rax
    mov rdi, rbx
    call rd_result_count
    mov r14, rax
    cmp r14, 0
    jg .Lelse_rd_batch_yield_41
    xor eax, eax
    jmp .Lret_rd_batch_yield_39
.Lelse_rd_batch_yield_41:
    mov r15, r14
    imul r15, r13
    mov rax, r15
.Lret_rd_batch_yield_39:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl rd_batch_xp
    .type rd_batch_xp, @function
rd_batch_xp:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    mov rsi, r12
    call rd_batch_count
    mov r13, rax
    cmp r13, 0
    jg .Lelse_rd_batch_xp_43
    xor eax, eax
    jmp .Lret_rd_batch_xp_42
.Lelse_rd_batch_xp_43:
    mov rdi, rbx
    call rd_xp_tenths
    mov r14, rax
    cmp r14, 0
    jg .Lelse_rd_batch_xp_44
    xor eax, eax
    jmp .Lret_rd_batch_xp_42
.Lelse_rd_batch_xp_44:
    mov rax, r14
    imul rax, r13
.Lret_rd_batch_xp_42:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl rd_fits_grid
    .type rd_fits_grid, @function
rd_fits_grid:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov rdi, rbx
    call rd_type
    cmp rax, 1
    je .Lelse_rd_fits_grid_46
    xor eax, eax
    jmp .Lret_rd_fits_grid_45
.Lelse_rd_fits_grid_46:
    mov rdi, rbx
    call rd_pattern_w
    cmp rax, r12
    jle .Lelse_rd_fits_grid_47
    xor eax, eax
    jmp .Lret_rd_fits_grid_45
.Lelse_rd_fits_grid_47:
    mov rdi, rbx
    call rd_pattern_h
    cmp rax, r13
    jle .Lelse_rd_fits_grid_48
    xor eax, eax
    jmp .Lret_rd_fits_grid_45
.Lelse_rd_fits_grid_48:
    mov rax, 1
.Lret_rd_fits_grid_45:
    pop r13
    pop r12
    pop rbx
    ret

    .globl rd_group_match
    .type rd_group_match, @function
rd_group_match:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call rd_group_hash
    mov r13, rax
    mov rdi, r12
    call rd_group_hash
    mov r14, rax
    cmp r13, 0
    jne .Lelse_rd_group_match_50
    xor eax, eax
    jmp .Lret_rd_group_match_49
.Lelse_rd_group_match_50:
    cmp r13, r14
    je .Lelse_rd_group_match_51
    xor eax, eax
    jmp .Lret_rd_group_match_49
.Lelse_rd_group_match_51:
    mov rax, 1
.Lret_rd_group_match_49:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl rd_result_matches
    .type rd_result_matches, @function
rd_result_matches:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call rd_result_item
    mov r13, rax
    mov rdi, r12
    call rd_result_item
    mov r14, rax
    cmp r13, 0
    jge .Lelse_rd_result_matches_53
    xor eax, eax
    jmp .Lret_rd_result_matches_52
.Lelse_rd_result_matches_53:
    cmp r13, r14
    je .Lelse_rd_result_matches_54
    xor eax, eax
    jmp .Lret_rd_result_matches_52
.Lelse_rd_result_matches_54:
    mov rax, 1
.Lret_rd_result_matches_52:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl rd_compare_yield
    .type rd_compare_yield, @function
rd_compare_yield:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call rd_yield_score
    mov r13, rax
    mov rdi, r12
    call rd_yield_score
    mov r14, rax
    cmp r13, r14
    jge .Lelse_rd_compare_yield_56
    mov rax, -1
    jmp .Lret_rd_compare_yield_55
.Lelse_rd_compare_yield_56:
    cmp r13, r14
    jle .Lelse_rd_compare_yield_57
    mov rax, 1
    jmp .Lret_rd_compare_yield_55
.Lelse_rd_compare_yield_57:
    xor eax, eax
.Lret_rd_compare_yield_55:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl rd_compare_cost
    .type rd_compare_cost, @function
rd_compare_cost:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call rd_total_cost
    mov r13, rax
    mov rdi, r12
    call rd_total_cost
    mov r14, rax
    cmp r13, r14
    jge .Lelse_rd_compare_cost_59
    mov rax, -1
    jmp .Lret_rd_compare_cost_58
.Lelse_rd_compare_cost_59:
    cmp r13, r14
    jle .Lelse_rd_compare_cost_60
    mov rax, 1
    jmp .Lret_rd_compare_cost_58
.Lelse_rd_compare_cost_60:
    xor eax, eax
.Lret_rd_compare_cost_58:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl rd_is_food
    .type rd_is_food, @function
rd_is_food:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call rd_category
    cmp rax, 5
    jne .Lelse_rd_is_food_62
    mov rax, 1
    jmp .Lret_rd_is_food_61
.Lelse_rd_is_food_62:
    xor eax, eax
.Lret_rd_is_food_61:
    pop rbx
    ret

    .globl rd_is_building
    .type rd_is_building, @function
rd_is_building:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call rd_category
    cmp rax, 1
    jne .Lelse_rd_is_building_64
    mov rax, 1
    jmp .Lret_rd_is_building_63
.Lelse_rd_is_building_64:
    xor eax, eax
.Lret_rd_is_building_63:
    pop rbx
    ret

    .globl rd_is_redstone
    .type rd_is_redstone, @function
rd_is_redstone:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call rd_category
    cmp rax, 2
    jne .Lelse_rd_is_redstone_66
    mov rax, 1
    jmp .Lret_rd_is_redstone_65
.Lelse_rd_is_redstone_66:
    xor eax, eax
.Lret_rd_is_redstone_65:
    pop rbx
    ret

    .globl rd_is_equipment
    .type rd_is_equipment, @function
rd_is_equipment:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call rd_category
    cmp rax, 3
    jne .Lelse_rd_is_equipment_68
    mov rax, 1
    jmp .Lret_rd_is_equipment_67
.Lelse_rd_is_equipment_68:
    xor eax, eax
.Lret_rd_is_equipment_67:
    pop rbx
    ret

    .globl rd_is_blocks
    .type rd_is_blocks, @function
rd_is_blocks:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call rd_category
    cmp rax, 4
    jne .Lelse_rd_is_blocks_70
    mov rax, 1
    jmp .Lret_rd_is_blocks_69
.Lelse_rd_is_blocks_70:
    xor eax, eax
.Lret_rd_is_blocks_69:
    pop rbx
    ret

    .globl rd_is_uncategorized
    .type rd_is_uncategorized, @function
rd_is_uncategorized:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call rd_category
    cmp rax, 0
    jne .Lelse_rd_is_uncategorized_72
    mov rax, 1
    jmp .Lret_rd_is_uncategorized_71
.Lelse_rd_is_uncategorized_72:
    xor eax, eax
.Lret_rd_is_uncategorized_71:
    pop rbx
    ret

.section .rodata

.Ltbl_rd_type:
    .byte 1, 0, 0, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 2, 1, 2, 1, 2, 1, 1, 1, 3, 6, 5, 0, 0
    .byte 0, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 0, 0, 1, 1, 1, 1, 0, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 14, 1, 10, 0, 1, 0, 1, 2, 1, 2, 1, 0, 0, 3, 1, 10, 1, 1, 1, 1, 1, 1, 1, 2, 1, 2, 1, 2
    .byte 1, 0, 1, 14, 1, 10, 0, 1, 0, 1, 2, 1, 2, 1, 0, 0, 3, 1, 0, 10, 1, 1, 1, 1, 1, 1, 1, 9, 1, 0, 0, 0
    .byte 15, 1, 0, 1, 1, 1, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7
    .byte 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7
    .byte 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7
    .byte 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7
    .byte 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7
    .byte 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7
    .byte 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7
    .byte 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7
    .byte 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 1, 3, 1
    .byte 2, 1, 2, 1, 2, 1, 1, 14, 1, 10, 0, 1, 0, 1, 2, 1, 2, 1, 0, 3, 1, 10, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 3, 1, 0, 0, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 2, 1, 2, 2, 1, 2
    .byte 2, 1, 2, 1, 2, 2, 1, 2, 1, 2, 1, 2, 1, 2, 1, 2, 2, 1, 2, 1, 1, 2, 2, 2, 2, 1, 2, 2, 2, 1, 2, 2
    .byte 2, 1, 2, 2, 2, 1, 2, 2, 1, 2, 1, 2, 1, 2, 1, 1, 0, 1, 4, 4, 3, 3, 1, 1, 9, 2, 1, 2, 2, 1, 2, 2
    .byte 1, 2, 2, 2, 1, 2, 2, 1, 2, 2, 1, 2, 2, 1, 1, 1, 1, 3, 6, 5, 3, 6, 5, 3, 6, 5, 3, 6, 5, 3, 6, 5
    .byte 3, 6, 5, 3, 6, 5, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 0, 4, 4, 4, 1, 3, 3, 3, 0, 1, 1, 0
    .byte 4, 3, 1, 1, 1, 1, 1, 1, 3, 3, 3, 3, 3, 1, 1, 1, 0, 0, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 2, 1, 2, 2, 1, 2, 2, 1, 2, 1, 2, 2, 1, 2, 1, 2, 2, 1, 14, 1, 10, 0, 1, 0, 1, 2, 1, 2, 1, 0, 0, 3
    .byte 1, 10, 1, 1, 1, 1, 1, 1, 1, 0, 0, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 2, 1, 13, 1, 3
    .byte 1, 2, 2, 2, 2, 1, 2, 2, 2, 2, 1, 2, 2, 2, 2, 1, 2, 2, 2, 1, 2, 2, 2, 2, 2, 1, 2, 2, 2, 2, 2, 1
    .byte 2, 2, 2, 2, 2, 1, 2, 2, 2, 2, 1, 0, 1, 1, 1, 1, 4, 4, 3, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 2
    .byte 1, 2, 1, 1, 0, 1, 6, 3, 5, 1, 1, 1, 9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 4
    .byte 4, 3, 3, 1, 1, 1, 1, 2, 2, 1, 2, 2, 1, 2, 2, 1, 2, 1, 0, 1, 2, 2, 1, 1, 2, 1, 2, 1, 2, 2, 1, 2
    .byte 2, 1, 9, 0, 0, 0, 16, 0, 17, 18, 1, 1, 0, 1, 9, 0, 1, 1, 0, 3, 1, 1, 1, 0, 1, 1, 4, 4, 4, 4, 0, 1
    .byte 3, 3, 3, 3, 0, 4, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 2, 1, 2, 1, 2, 1, 14, 1, 10, 0
    .byte 1, 0, 1, 2, 1, 2, 1, 0, 0, 3, 1, 10, 1, 1, 1, 1, 1, 1, 1, 14, 1, 10, 0, 1, 0, 1, 2, 1, 2, 1, 3, 3
    .byte 1, 10, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 0, 1, 1, 0, 1, 9, 1, 1, 1, 1, 1, 1, 1, 1, 1, 4, 4, 4, 0, 1
    .byte 3, 3, 3, 1, 0, 4, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 0, 4, 4, 3, 3, 1, 3, 1, 1, 11, 1, 11, 1, 11, 1, 11, 1, 11, 1, 1, 1, 14, 1, 10, 0, 1, 0, 1, 2, 1, 2
    .byte 1, 0, 0, 3, 1, 10, 1, 1, 1, 1, 1, 1, 1, 14, 1, 10, 0, 1, 0, 1, 2, 1, 2, 1, 0, 0, 0, 0, 0, 3, 1, 10
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 14, 1, 10, 0, 1, 0, 1, 2, 1, 2, 1, 0, 3, 3, 1, 10, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 14, 1, 10, 0, 1, 0, 1, 2, 1, 2, 1, 0, 0, 0, 0, 0, 3, 1, 10, 1, 1, 1, 1, 1, 1, 1, 0, 1, 0
    .byte 0, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 10, 19, 0, 0, 1, 0, 1, 0, 0, 1, 2, 1, 2, 1, 2, 1, 2, 1
    .byte 2, 1, 2, 0, 0, 1, 2, 1, 2, 1, 2, 1, 0, 0, 0, 1, 3, 1, 1, 2, 1, 2, 1, 2, 1, 0, 8, 1, 8, 8, 8, 8
    .byte 8, 0, 0, 8, 8, 8, 3, 4, 8, 8, 8, 1, 1, 1, 0, 0, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 14, 1
    .byte 10, 0, 1, 0, 1, 2, 1, 2, 1, 0, 0, 0, 0, 3, 1, 10, 1, 1, 1, 1, 1, 1, 1, 2, 2, 1, 1, 2, 1, 2, 1, 2
    .byte 2, 1, 2, 2, 0, 0, 1, 1, 1, 0, 0, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 14, 1, 10, 0, 1, 0, 1
    .byte 2, 1, 2, 1, 0, 0, 0, 0, 0, 3, 1, 10, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 2, 2, 1, 2, 2, 1, 2, 1, 1, 2
    .byte 2, 2, 1, 2, 2, 2, 1, 2, 2, 2, 1, 2, 2, 0, 2, 1, 1, 2, 2, 1, 2, 2, 1, 2, 2, 1, 2, 1, 2, 2, 1, 2
    .byte 2, 1, 2, 2, 1, 2, 2, 1, 2, 2, 2, 1, 2, 2, 2, 1, 2, 2, 2, 1, 2, 1, 2, 2, 1, 2, 2, 1, 2, 1, 2, 2
    .byte 1, 2, 2, 1, 2, 1, 2, 2, 1, 2, 2, 1, 2, 2, 1, 2, 1, 2, 2, 1, 2, 2, 1, 2, 2, 1, 0, 0, 1, 1, 1, 1
    .byte 0, 1, 1, 1, 1, 1, 1, 1, 3, 0, 1, 1, 1, 2, 1, 2, 0, 1, 2, 1, 2, 1, 2, 0, 0, 1, 14, 1, 10, 0, 1, 0
    .byte 1, 2, 1, 2, 1, 0, 3, 1, 10, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 2, 1, 2, 3, 1, 1, 2, 4, 1, 2, 1, 2, 1
    .byte 2, 0, 0, 0, 1, 1, 9, 0, 1, 0, 1, 0, 1, 1, 1, 14, 1, 10, 0, 1, 0, 1, 2, 1, 2, 1, 0, 0, 0, 0, 3, 1
    .byte 1, 2, 1, 2, 1, 2, 1, 1, 1, 2, 1, 2, 1, 2, 10, 1, 1, 1, 1, 1, 1, 0, 1, 4, 4, 3, 3, 1, 1, 20, 1, 1
    .byte 3, 1, 2, 1, 2, 1, 2, 1, 0, 1, 1, 9, 1, 1, 1, 2, 1, 2, 1, 2, 1, 1, 1, 9, 1, 9, 1, 1, 21, 1, 1, 9
    .byte 0, 0, 1, 1, 1, 3, 3, 1, 2, 1, 2, 3, 1, 2, 1, 2, 3, 1, 2, 1, 2, 3, 1, 2, 1, 9, 1, 1, 1, 1, 1, 1
    .byte 1, 9, 3, 1, 0, 0, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 2, 2, 1, 2, 2, 1, 2
    .byte 2, 1, 2, 0, 1, 1, 1, 1, 1, 2, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 1, 2
    .byte 2, 2, 1, 2, 2, 2, 1, 2, 2, 2, 1, 2, 2, 1, 1, 2, 1, 2, 1, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 1, 3, 1, 9, 1, 12, 1, 0, 1, 0, 1, 1, 2, 2, 2, 1, 2, 2, 2, 1, 2, 2, 2, 1, 2, 2, 1
    .byte 2, 1, 2, 1, 2, 1, 1, 9, 1, 9, 0, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 0, 2, 2, 0, 0, 1, 0
    .byte 0, 0, 0, 0, 1, 0, 2, 0, 0, 1, 0, 2, 1, 0, 2, 2, 1, 0, 2, 2, 1, 0, 2, 2, 0, 1, 0, 0, 0, 0, 0, 0
    .byte 1, 0, 2, 0, 0, 1, 0, 2, 1, 0, 2, 2, 1, 0, 2, 2, 0, 0, 1, 0, 2, 2, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0
    .byte 2, 0, 0, 1, 0, 2, 1, 0, 2, 2, 1, 0, 2, 2, 0, 1, 0, 2, 2, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 2, 0, 0
    .byte 1, 0, 2, 1, 0, 2, 2, 1, 0, 2, 2, 0, 1, 9, 1, 2, 2, 1, 1, 2, 1, 2, 1, 2, 2, 1, 2, 2, 0, 1, 14, 1
    .byte 10, 0, 1, 0, 1, 2, 1, 2, 1, 0, 0, 3, 1, 10, 1, 1, 1, 1, 1, 1, 1, 1, 9, 0, 1, 11, 1, 1, 1, 1, 1, 1
    .byte 0, 1, 14, 1, 10, 0, 1, 0, 1, 2, 1, 2, 1, 0, 0, 0, 0, 3, 1, 10, 1, 1, 1, 1, 1, 1
.Ltbl_rd_category:
    .byte 0, 2, 0, 2, 0, 2, 0, 1, 2, 0, 0, 1, 1, 2, 1, 0, 1, 1, 1, 0, 1, 0, 0, 0, 0, 0, 3, 5, 5, 5, 1, 2
    .byte 0, 2, 0, 2, 0, 0, 1, 1, 1, 2, 0, 0, 0, 1, 1, 2, 0, 0, 0, 0, 0, 2, 0, 2, 0, 2, 0, 1, 2, 0, 0, 1
    .byte 1, 2, 1, 0, 0, 0, 3, 0, 0, 1, 1, 0, 1, 0, 0, 0, 0, 4, 3, 0, 1, 0, 0, 1, 1, 1, 1, 0, 1, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 3, 0, 0, 1, 1, 0, 1, 0, 0, 0, 0, 4, 3, 1, 0, 1, 0, 0, 1, 1, 1, 0, 0, 1, 0, 0, 0
    .byte 0, 1, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1
    .byte 0, 1, 0, 0, 0, 1, 0, 0, 0, 3, 0, 0, 1, 1, 0, 1, 0, 0, 0, 4, 3, 0, 1, 0, 0, 1, 1, 1, 3, 0, 3, 0
    .byte 2, 0, 0, 0, 0, 0, 0, 0, 2, 0, 2, 0, 2, 0, 1, 2, 0, 0, 1, 1, 2, 1, 0, 0, 1, 1, 0, 1, 0, 0, 1, 0
    .byte 0, 1, 0, 1, 0, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 0, 1, 0, 1, 1, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0
    .byte 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 1, 0, 0, 0, 1, 3, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 1, 0, 0
    .byte 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 2, 3, 0, 0, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5
    .byte 5, 5, 5, 5, 5, 5, 0, 3, 0, 1, 3, 2, 0, 0, 3, 2, 1, 0, 3, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0
    .byte 0, 0, 3, 3, 3, 3, 0, 2, 4, 4, 4, 4, 4, 2, 0, 0, 0, 2, 2, 0, 2, 0, 1, 1, 2, 0, 0, 1, 1, 2, 3, 1
    .byte 0, 1, 0, 0, 1, 0, 0, 1, 0, 1, 0, 0, 1, 0, 1, 0, 0, 0, 0, 0, 3, 0, 0, 1, 1, 0, 1, 0, 0, 0, 0, 4
    .byte 3, 0, 1, 0, 0, 1, 1, 1, 0, 2, 0, 2, 0, 2, 0, 1, 2, 0, 0, 1, 1, 2, 1, 1, 1, 0, 1, 0, 2, 0, 0, 4
    .byte 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 3, 1, 3, 3, 0, 0, 0, 0, 3, 3, 3, 3, 3, 3, 3, 1, 1, 0, 1, 0
    .byte 0, 0, 2, 1, 0, 1, 5, 5, 5, 1, 2, 0, 0, 0, 0, 0, 3, 1, 1, 1, 0, 0, 0, 3, 1, 1, 1, 0, 0, 0, 3, 1
    .byte 1, 1, 0, 0, 0, 3, 1, 1, 1, 0, 0, 0, 3, 1, 1, 1, 0, 0, 0, 3, 1, 1, 1, 0, 0, 0, 3, 1, 1, 1, 0, 0
    .byte 0, 3, 1, 1, 1, 0, 0, 0, 3, 1, 1, 1, 0, 0, 0, 3, 1, 1, 1, 0, 0, 0, 3, 1, 1, 1, 0, 0, 0, 3, 1, 1
    .byte 1, 0, 0, 0, 3, 1, 1, 1, 0, 0, 0, 3, 1, 1, 1, 0, 0, 0, 3, 1, 1, 1, 0, 0, 0, 3, 1, 1, 1, 0, 1, 0
    .byte 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 2, 1, 0, 1, 0, 1, 0, 0, 1, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 3, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 3, 3, 0, 3, 0, 3, 3, 3, 3, 3, 3, 3, 1, 1, 0, 1, 0, 0, 0, 0, 0, 0, 3, 0
    .byte 0, 1, 1, 0, 1, 0, 0, 0, 0, 4, 3, 0, 1, 0, 0, 1, 1, 1, 0, 0, 0, 3, 0, 0, 1, 1, 0, 1, 0, 0, 0, 4
    .byte 3, 0, 1, 0, 0, 1, 1, 1, 0, 1, 2, 2, 0, 0, 2, 0, 0, 0, 3, 0, 1, 3, 0, 3, 2, 3, 3, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 3, 0, 0, 0, 3, 3, 3, 3, 2, 0, 1, 0, 0, 2, 0, 2, 0, 2, 0, 1, 2, 0, 0, 1, 1, 2, 1, 0, 0
    .byte 1, 0, 0, 0, 0, 0, 3, 4, 0, 3, 0, 3, 0, 3, 0, 0, 0, 3, 0, 2, 2, 0, 0, 0, 3, 0, 0, 1, 1, 0, 1, 0
    .byte 0, 0, 0, 4, 3, 0, 1, 0, 0, 1, 1, 1, 0, 0, 0, 3, 0, 0, 1, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 4, 3, 0
    .byte 1, 0, 0, 1, 1, 1, 2, 2, 0, 0, 0, 3, 0, 0, 1, 1, 0, 1, 0, 0, 0, 0, 4, 3, 0, 1, 0, 0, 1, 1, 1, 0
    .byte 0, 3, 0, 0, 0, 3, 0, 0, 1, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 4, 3, 0, 1, 0, 0, 1, 1, 1, 1, 0, 0, 2
    .byte 0, 2, 0, 2, 0, 1, 2, 0, 0, 1, 1, 2, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 1, 1, 0, 1, 0, 0, 0, 1, 0, 1
    .byte 0, 0, 0, 1, 1, 1, 0, 1, 0, 0, 0, 1, 1, 0, 0, 3, 0, 0, 1, 0, 1, 0, 0, 0, 1, 1, 0, 1, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 2, 0, 2, 0, 2, 0, 1, 2, 0, 0, 1, 1, 2, 1, 2, 0, 0, 0
    .byte 3, 0, 0, 1, 1, 0, 1, 0, 0, 0, 0, 0, 0, 4, 3, 0, 1, 0, 0, 1, 1, 1, 1, 0, 0, 2, 1, 0, 1, 0, 1, 0
    .byte 0, 1, 0, 0, 1, 1, 0, 0, 0, 2, 0, 2, 0, 2, 0, 1, 2, 0, 0, 1, 1, 2, 1, 0, 0, 0, 0, 3, 0, 0, 1, 1
    .byte 0, 1, 0, 0, 0, 0, 0, 0, 0, 4, 3, 0, 1, 0, 0, 1, 1, 1, 2, 1, 0, 1, 0, 0, 1, 0, 0, 1, 0, 1, 1, 0
    .byte 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 2, 0, 2, 1, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 1, 0, 0, 1, 0
    .byte 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 1, 0, 0, 1, 0, 0, 1, 0, 1, 0, 0
    .byte 1, 0, 0, 1, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0, 2, 0, 2, 0, 2, 0
    .byte 1, 2, 0, 0, 1, 1, 2, 1, 0, 1, 0, 1, 1, 0, 1, 0, 1, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 0, 1
    .byte 1, 0, 1, 0, 0, 0, 4, 3, 0, 1, 0, 0, 1, 1, 1, 1, 1, 0, 1, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0, 1, 0, 1
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 1, 0, 1, 3, 0, 0, 0, 3, 0, 0, 1, 1, 0, 1, 0, 0, 0, 0, 0, 0, 4, 3
    .byte 1, 0, 1, 0, 0, 0, 1, 1, 1, 0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 1, 1, 2, 2, 4, 4, 4, 4, 2, 2, 0, 2, 1
    .byte 0, 1, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 3, 1, 1, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 3, 3, 0, 0, 0, 0
    .byte 0, 0, 2, 0, 0, 4, 4, 1, 0, 1, 0, 4, 1, 0, 1, 0, 4, 1, 0, 1, 0, 4, 1, 0, 0, 0, 0, 1, 0, 0, 0, 3
    .byte 0, 0, 4, 0, 2, 0, 2, 0, 2, 0, 1, 2, 0, 0, 1, 1, 2, 1, 3, 0, 0, 2, 4, 3, 1, 0, 0, 1, 0, 0, 0, 0
    .byte 0, 1, 0, 2, 3, 3, 2, 3, 1, 0, 3, 1, 0, 3, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 1, 0
    .byte 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 2, 4, 0, 0, 1, 0, 2, 0, 0, 2, 2, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1
    .byte 0, 1, 0, 0, 0, 3, 0, 0, 0, 0, 2, 2, 0, 2, 0, 0, 1, 1, 2, 0, 0, 1, 1, 2, 1, 1, 0, 0, 1, 1, 2, 2
    .byte 1, 1, 2, 1, 1, 1, 0, 1, 2, 1, 1, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 2, 2, 1, 1, 2, 1, 1
    .byte 1, 1, 0, 1, 2, 1, 1, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 1, 1, 0, 0, 1, 2, 2, 1, 1, 2, 1, 1, 1, 1
    .byte 0, 1, 2, 1, 1, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 1, 0, 0, 1, 2, 2, 1, 1, 2, 1, 1, 1, 1, 0, 1, 2
    .byte 1, 1, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 0, 0, 1, 0, 0, 2, 1, 0, 1, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0
    .byte 3, 0, 0, 1, 1, 0, 1, 0, 0, 0, 0, 4, 3, 0, 1, 0, 0, 1, 1, 1, 1, 0, 0, 0, 3, 0, 3, 3, 3, 3, 3, 3
    .byte 0, 0, 0, 0, 3, 0, 0, 1, 1, 0, 1, 0, 0, 0, 0, 0, 0, 4, 3, 0, 1, 0, 0, 1, 1, 1
.Ltbl_rd_result_count:
    .byte 1, 1, 1, 3, 3, 1, 6, 4, 1, 6, 3, 6, 4, 2, 3, 6, 1, 2, 6, 2, 4, 1, 6, 1, 1, 1, 4, 1, 1, 1, 1, 1
    .byte 1, 3, 3, 1, 6, 1, 6, 4, 2, 1, 1, 6, 3, 6, 4, 2, 1, 1, 1, 1, 1, 1, 1, 3, 3, 1, 6, 4, 1, 6, 3, 6
    .byte 4, 2, 3, 1, 1, 1, 1, 1, 3, 8, 6, 2, 4, 1, 1, 1, 1, 1, 1, 1, 8, 16, 8, 8, 6, 4, 6, 2, 4, 1, 6, 1
    .byte 1, 2, 1, 1, 1, 1, 1, 3, 8, 6, 2, 4, 1, 1, 1, 1, 1, 1, 1, 1, 8, 16, 8, 8, 6, 4, 2, 0, 1, 3, 9, 1
    .byte 1, 1, 1, 1, 4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 6
    .byte 2, 4, 1, 6, 1, 1, 1, 1, 1, 1, 1, 3, 8, 6, 2, 4, 1, 1, 1, 1, 1, 1, 8, 16, 8, 8, 6, 4, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 3, 1, 6, 4, 1, 6, 3, 6, 4, 2, 3, 1, 1, 1, 1, 1, 1, 4, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 6, 2, 2, 2, 4, 1, 1
    .byte 1, 6, 1, 1, 1, 4, 1, 1, 6, 2, 4, 1, 6, 1, 1, 1, 9, 1, 1, 1, 1, 1, 4, 2, 0, 1, 6, 2, 2, 4, 1, 1
    .byte 6, 1, 1, 1, 6, 2, 2, 4, 1, 1, 6, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 8, 1, 16, 1, 1, 4, 1, 1, 1, 3, 4, 4, 1, 1, 9, 1, 1, 1, 1, 1, 1, 1, 9, 1, 1, 9
    .byte 1, 1, 1, 1, 1, 1, 4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 3, 1, 6, 3, 4, 1, 6, 3, 6, 4, 2, 1, 4
    .byte 4, 6, 8, 2, 4, 4, 1, 4, 1, 6, 2, 2, 4, 1, 6, 2, 2, 1, 1, 1, 1, 1, 3, 8, 6, 2, 4, 1, 1, 2, 2, 1
    .byte 1, 1, 8, 16, 8, 8, 6, 4, 1, 1, 1, 3, 3, 1, 6, 4, 1, 6, 3, 6, 4, 2, 3, 1, 6, 2, 4, 1, 1, 1, 1, 1
    .byte 6, 2, 2, 2, 2, 4, 1, 1, 1, 1, 6, 1, 1, 1, 1, 4, 1, 1, 1, 6, 2, 2, 2, 2, 2, 4, 1, 1, 1, 1, 1, 6
    .byte 1, 1, 1, 1, 1, 4, 1, 1, 1, 1, 6, 9, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 6, 2, 4, 1
    .byte 6, 1, 1, 1, 9, 1, 1, 1, 1, 1, 1, 2, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 9, 1, 1
    .byte 1, 1, 1, 1, 1, 4, 6, 2, 2, 4, 1, 1, 6, 1, 1, 4, 1, 1, 1, 1, 4, 1, 4, 4, 4, 4, 4, 6, 8, 2, 4, 4
    .byte 1, 2, 0, 1, 1, 3, 3, 3, 1, 1, 1, 1, 1, 2, 0, 1, 1, 1, 1, 1, 3, 16, 1, 1, 1, 1, 1, 1, 1, 1, 9, 1
    .byte 1, 1, 1, 1, 9, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 6, 2, 4, 1, 6, 1, 1, 1, 1, 1, 1
    .byte 3, 8, 6, 2, 4, 1, 1, 2, 1, 1, 1, 1, 8, 16, 8, 8, 6, 4, 1, 1, 1, 1, 1, 3, 8, 6, 2, 4, 1, 1, 1, 1
    .byte 1, 1, 8, 16, 8, 8, 6, 4, 1, 1, 1, 1, 4, 1, 1, 1, 2, 0, 1, 16, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1, 9, 1
    .byte 1, 1, 1, 1, 9, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 3, 1, 6, 4, 1, 6, 3, 6, 4, 2, 3, 3, 1
    .byte 1, 9, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 8, 6, 2, 4, 1
    .byte 1, 1, 2, 1, 1, 1, 8, 16, 8, 8, 6, 4, 1, 1, 1, 1, 1, 3, 8, 6, 2, 4, 1, 1, 1, 3, 2, 1, 1, 1, 1, 1
    .byte 8, 16, 8, 8, 6, 4, 1, 1, 1, 1, 1, 1, 1, 3, 8, 6, 2, 4, 1, 1, 2, 1, 1, 1, 1, 8, 16, 8, 8, 6, 4, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 3, 8, 6, 2, 4, 1, 1, 1, 3, 4, 2, 2, 1, 1, 1, 8, 16, 8, 8, 6, 4, 1, 1, 1, 1
    .byte 1, 3, 3, 1, 6, 4, 1, 6, 3, 6, 4, 2, 3, 1, 0, 0, 1, 1, 1, 1, 3, 1, 1, 6, 2, 4, 1, 6, 1, 6, 2, 4
    .byte 1, 6, 1, 1, 1, 6, 2, 4, 1, 6, 1, 4, 1, 1, 1, 1, 1, 6, 6, 2, 4, 1, 6, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 9, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 3, 3, 1, 6, 4, 1, 6, 3, 6, 4, 2, 3, 1, 1, 1, 1
    .byte 1, 1, 3, 8, 6, 2, 4, 1, 1, 1, 1, 2, 1, 1, 1, 1, 8, 16, 8, 8, 6, 4, 1, 4, 1, 4, 4, 4, 4, 4, 6, 8
    .byte 2, 4, 4, 1, 1, 1, 1, 3, 1, 1, 1, 3, 3, 1, 6, 4, 1, 6, 3, 6, 4, 2, 3, 3, 1, 1, 1, 1, 1, 3, 8, 6
    .byte 2, 4, 1, 1, 1, 2, 1, 1, 2, 1, 1, 1, 8, 16, 8, 8, 6, 4, 1, 4, 1, 6, 2, 2, 4, 1, 1, 4, 1, 4, 6, 2
    .byte 2, 2, 4, 1, 1, 1, 6, 1, 1, 1, 4, 1, 1, 1, 1, 1, 6, 2, 2, 4, 1, 1, 6, 1, 1, 4, 1, 6, 2, 2, 4, 1
    .byte 1, 6, 1, 1, 4, 1, 1, 6, 2, 2, 2, 4, 1, 1, 1, 6, 1, 1, 1, 4, 1, 6, 2, 2, 4, 1, 1, 4, 1, 6, 2, 2
    .byte 4, 1, 1, 4, 1, 6, 2, 2, 4, 1, 1, 6, 1, 1, 4, 1, 6, 2, 2, 4, 1, 1, 6, 1, 1, 1, 1, 1, 3, 3, 1, 6
    .byte 4, 1, 6, 3, 6, 4, 2, 3, 1, 1, 6, 1, 6, 2, 4, 1, 1, 6, 2, 4, 1, 6, 1, 1, 4, 1, 1, 1, 1, 1, 3, 8
    .byte 6, 2, 4, 1, 1, 2, 1, 1, 1, 8, 16, 8, 8, 6, 4, 4, 1, 1, 6, 2, 4, 1, 1, 1, 4, 1, 1, 2, 1, 6, 2, 4
    .byte 1, 1, 1, 1, 16, 2, 0, 9, 1, 9, 1, 9, 1, 1, 1, 1, 1, 1, 1, 3, 8, 6, 2, 4, 1, 1, 1, 1, 2, 1, 1, 1
    .byte 6, 2, 4, 1, 6, 1, 1, 1, 6, 2, 4, 1, 6, 1, 1, 8, 16, 8, 8, 6, 4, 9, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1
    .byte 1, 6, 2, 4, 1, 6, 1, 1, 9, 1, 2, 0, 1, 1, 6, 2, 4, 1, 6, 1, 6, 1, 2, 0, 2, 0, 1, 1, 1, 1, 2, 0
    .byte 1, 9, 1, 1, 1, 1, 1, 6, 2, 4, 1, 1, 6, 2, 4, 1, 1, 6, 2, 4, 1, 1, 6, 2, 2, 0, 6, 1, 1, 1, 4, 2
    .byte 2, 0, 1, 1, 1, 1, 3, 3, 1, 6, 4, 1, 6, 3, 6, 4, 2, 3, 1, 4, 1, 1, 1, 1, 6, 2, 2, 4, 1, 1, 6, 1
    .byte 1, 4, 1, 1, 1, 1, 1, 1, 6, 2, 1, 4, 1, 1, 1, 4, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 1, 6, 2
    .byte 2, 2, 4, 1, 1, 1, 6, 1, 1, 1, 4, 1, 1, 1, 6, 2, 4, 1, 6, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 2, 0, 2, 8, 1, 1, 4, 1, 2, 6, 2, 2, 2, 4, 1, 1, 1, 6, 1, 1, 1, 4, 1, 1, 6
    .byte 2, 4, 1, 6, 1, 1, 2, 0, 2, 0, 1, 3, 3, 1, 1, 6, 3, 4, 1, 6, 3, 6, 4, 2, 1, 1, 4, 1, 1, 1, 4, 1
    .byte 1, 1, 1, 1, 4, 1, 4, 1, 1, 4, 1, 4, 6, 1, 8, 2, 4, 1, 4, 1, 1, 1, 4, 1, 1, 4, 1, 1, 1, 1, 1, 1
    .byte 4, 1, 4, 1, 1, 4, 1, 4, 6, 1, 8, 2, 4, 1, 4, 1, 1, 1, 1, 1, 4, 1, 1, 4, 1, 1, 1, 1, 1, 1, 4, 1
    .byte 4, 1, 1, 4, 1, 4, 6, 1, 8, 2, 4, 1, 4, 1, 1, 1, 1, 4, 1, 1, 4, 1, 1, 1, 1, 1, 1, 4, 1, 4, 1, 1
    .byte 4, 1, 4, 6, 1, 8, 2, 4, 1, 4, 1, 1, 2, 0, 1, 4, 1, 4, 4, 4, 4, 4, 6, 8, 2, 4, 4, 1, 9, 1, 1, 1
    .byte 1, 1, 3, 8, 6, 2, 4, 1, 1, 1, 1, 1, 1, 1, 8, 16, 8, 8, 1, 6, 4, 2, 0, 4, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 3, 8, 6, 2, 4, 1, 1, 1, 1, 2, 1, 1, 1, 1, 8, 16, 8, 8, 6, 4
.Ltbl_rd_result_item:
    .word 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 18, 19, 19, 20, 20
    .word 21, 22, 23, 24, 24, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42
    .word 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 62, 63, 64, 65
    .word 66, 67, 68, 68, 69, 69, 70, 71, 71, 72, 73, 74, 75, 76, 76, 77, 78, 79, 80, 80, 81, 81, 82, 82
    .word 83, 84, 85, 85, 86, 87, 88, 89, 90, 91, 91, 92, 92, 93, 94, 94, 95, 96, 97, 98, 99, 100, 100, 101
    .word 102, 103, 104, -1, 105, 106, 106, 107, 108, 109, 110, 111, 112, 113, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306
    .word 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306
    .word 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306
    .word 1306, 1306, 1306, 1306, 1306, 1367, 1367, 1367, 1367, 1367, 1367, 1406, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1406, 1367, 1367
    .word 1406, 1367, 1367, 1406, 1406, 1406, 1367, 1367, 1367, 1406, 1367, 1406, 1406, 1367, 1406, 1367, 1406, 1367, 1406, 1406, 1406, 1406, 1406, 1367
    .word 1406, 1406, 1406, 1406, 1406, 1367, 1406, 1367, 1406, 1367, 1367, 1406, 1367, 1367, 1406, 1367, 1406, 1367, 1367, 1406, 1367, 1367, 1406, 1367
    .word 1406, 1367, 1406, 1406, 1367, 1406, 1406, 1406, 1406, 1406, 1406, 1367, 1367, 1406, 1367, 1406, 1367, 1406, 1367, 1367, 1406, 1367, 1367, 1367
    .word 1367, 1367, 1367, 1367, 1406, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1406, 1367, 1406, 1406, 1406, 1406, 1406, 1306, 1406, 1406, 1406
    .word 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1306, 1406, 1306, 1406, 1306, 1406, 1406, 1306, 1306, 1406, 1306, 1406, 1406, 1406, 1306
    .word 1306, 1306, 1406, 1306, 1406, 1306, 1406, 1306, 1306, 1306, 1306, 1306, 1406, 1306, 1306, 1306, 1306, 1306, 1406, 1406, 1306, 1306, 1406, 1406
    .word 1406, 1306, 1406, 1406, 1306, 1406, 1306, 1406, 1406, 1306, 1406, 1406, 1306, 1306, 1406, 1306, 1306, 1406, 1306, 1306, 1306, 1306, 1306, 1306
    .word 1406, 1406, 1406, 1306, 1306, 1406, 1406, 1406, 1306, 1406, 1406, 1406, 1306, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406
    .word 1406, 1306, 1406, 1306, 1306, 114, 115, 116, 116, 117, 117, 118, 118, 119, 120, 120, 121, 122, 123, 124, 125, 126, 126, 127
    .word 127, 128, 129, 130, 131, 132, 133, 134, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 144, 145, 146, 147, 148, 149
    .word 150, 151, 152, 153, 154, 155, 156, 157, 158, 159, 160, 161, 162, 163, 164, 165, 166, 167, 167, 168, 168, 168, 169, 169
    .word 169, 170, 170, 171, 171, 171, 172, 172, 173, 173, 174, 174, 175, 175, 176, 176, 176, 177, 177, 178, 179, 179, 179, 179
    .word 178, 180, 180, 180, 180, 181, 181, 181, 181, 182, 182, 182, 182, 183, 183, 183, 184, 184, 185, 185, 186, 186, 187, 188
    .word 189, 190, 189, 189, 189, 189, 191, 192, -1, 193, 194, 194, 194, 195, 195, 195, 196, 196, 196, 197, 198, 198, 198, 199
    .word 199, 199, 200, 200, 200, 201, 202, 203, 204, 205, 205, 205, 206, 206, 206, 207, 207, 207, 208, 208, 208, 209, 209, 209
    .word 210, 210, 210, 211, 211, 211, 212, 213, 214, 215, 216, 217, 218, 219, 220, 221, 222, 222, 223, 224, 225, 225, 225, 225
    .word 225, 225, 225, 225, 225, 226, 227, 228, 228, 228, 229, 230, 231, 232, 233, 234, 235, 236, 237, 238, 239, 240, 241, 242
    .word 243, 244, 245, 246, 247, 248, 249, 250, 251, 252, 253, 254, 255, 256, 257, 258, 258, 259, 259, 259, 260, 260, 260, 261
    .word 261, 262, 262, 262, 263, 263, 264, 264, 264, 265, 265, 266, 267, 268, 269, 270, 271, 271, 272, 272, 273, 274, 274, 275
    .word 276, 277, 278, 279, 279, 280, 281, 282, 283, 284, 285, 286, 287, 288, 289, 290, 291, 292, 293, 294, 295, 296, 297, 298
    .word 299, 299, 300, 300, 301, 302, 302, 303, 304, 304, 304, 304, 304, 305, 305, 305, 305, 305, 306, 306, 306, 306, 306, 307
    .word 307, 307, 307, 308, 308, 308, 308, 308, 308, 309, 309, 309, 309, 309, 309, 310, 310, 310, 310, 310, 310, 311, 311, 311
    .word 311, 311, 312, 313, 314, 315, 316, 317, 313, 313, 313, 313, 318, 319, 320, 321, 322, 323, 324, 325, 326, 326, 327, 327
    .word 328, 328, 329, 330, 331, 332, 331, 331, 331, 333, 334, 335, -1, 63, 66, 70, 73, 336, 78, 79, 86, 89, 93, 96
    .word 337, 102, 103, 121, 124, 128, 131, 338, 136, 137, 266, 269, 273, 276, 339, 281, 282, 340, 341, 342, 343, 344, 345, 346
    .word 347, 348, 349, 350, 351, 352, 353, 354, 355, 356, 357, 358, 359, 360, 361, 362, 363, 364, 365, 366, 367, 368, 369, 370
    .word 371, 372, 373, 374, 375, 376, 377, 378, 379, 380, 381, 382, 383, 384, 385, 386, 387, 388, 389, 390, 391, 392, 393, 394
    .word 395, 396, 397, 398, 399, 400, 401, 402, 403, 404, 405, 406, 407, 408, 409, 410, 411, 412, 413, 414, 415, 416, 417, 418
    .word 419, 420, 421, 422, 423, 424, 425, 424, 424, 424, 424, 426, 427, 428, 429, 429, 429, 430, 430, 430, 431, 431, 431, 432
    .word 432, 433, 434, 435, 435, 435, 436, 437, 437, 438, 438, 439, 439, 439, 440, 440, 440, 441, -1, 442, 443, 444, 445, 445
    .word 446, 446, 447, 448, 449, 450, -1, 451, 452, 453, 454, 455, 456, 457, 458, 459, 460, 461, 462, 462, 462, 462, 462, 462
    .word 462, 462, 462, 462, 463, 463, 463, 464, 465, 466, 467, 468, 469, 470, 471, 472, 473, 474, 475, 476, 477, 478, 478, 479
    .word 479, 480, 480, 481, 481, 340, 482, 483, 341, 484, 485, 485, 486, 486, 342, 487, 487, 488, 343, 489, 490, 491, 491, 492
    .word 345, 346, 493, 493, 347, 494, 495, 348, 496, 497, 497, 498, 498, 349, 499, 500, 350, 501, 502, 503, 503, 504, 352, 353
    .word 505, 506, 507, 508, 509, 510, 511, 512, 513, -1, 514, 515, 516, 517, 518, 519, 520, 521, 522, 523, 523, 523, 523, 523
    .word 523, 523, 523, 524, 525, 525, 525, 526, 527, 528, 529, 530, 531, 532, 533, 534, 535, 536, 537, 538, 539, 540, 541, 542
    .word 543, 544, 545, 546, 547, 548, 549, 550, 551, 552, 552, 552, 552, 552, 553, 554, 555, 556, 556, 557, 557, 558, 558, 559
    .word 559, 560, 560, 561, 562, 563, 563, 354, 564, 565, 355, 566, 567, 567, 568, 568, 356, 569, 569, 570, 357, 571, 572, 573
    .word 573, 574, 359, 360, 575, 575, 361, 576, 577, 362, 578, 579, 579, 580, 580, 363, 581, 581, 581, 581, 581, 582, 364, 583
    .word 584, 585, 585, 586, 366, 367, 587, 588, 589, 589, 368, 590, 591, 369, 592, 593, 593, 594, 594, 370, 595, 595, 596, 371
    .word 597, 598, 599, 599, 600, 373, 374, 601, 602, 603, 604, 604, 375, 605, 606, 376, 607, 608, 608, 609, 609, 377, 610, 610
    .word 610, 610, 610, 611, 378, 612, 613, 614, 614, 615, 380, 381, 616, 617, 618, 619, 620, 621, 622, 623, 624, 625, 626, 627
    .word 628, 629, 630, 631, 632, 633, -1, -1, 634, 635, 636, 637, 638, 639, 639, 640, 640, 641, 641, 642, 642, 643, 643, 644
    .word 644, 645, 645, 646, 646, 647, 647, 648, 648, 649, 649, 650, 651, 652, 653, 654, 655, 656, 657, 657, 658, 658, 659, 659
    .word 660, 661, 662, 663, 664, 665, 666, 667, 668, 669, 669, 670, 671, 672, 673, 673, 674, 675, 676, 677, 678, 679, 680, 681
    .word 682, 683, 684, 685, 686, 687, 688, 689, 690, 691, 692, 693, 694, 695, 695, 382, 696, 697, 383, 698, 699, 699, 700, 700
    .word 384, 701, 701, 701, 701, 702, 385, 703, 704, 705, 705, 706, 387, 388, 707, 707, 707, 708, 709, 709, 710, 710, 711, 711
    .word 711, 712, 712, 712, 713, 714, 715, 716, 717, 718, 719, 720, 721, 722, 723, 724, 725, 726, 727, 728, 729, 730, 731, 732
    .word 733, 733, 389, 734, 735, 390, 736, 737, 737, 738, 738, 391, 739, 739, 739, 739, 739, 740, 392, 741, 742, 743, 743, 744
    .word 394, 395, 745, 746, 746, 747, 747, 747, 748, 748, 748, 749, 749, 750, 751, 751, 751, 751, 752, 752, 752, 752, 753, 753
    .word 753, 753, 754, 754, 754, 755, 750, 756, 757, 757, 757, 758, 758, 758, 759, 759, 759, 760, 760, 761, 761, 761, 762, 762
    .word 762, 763, 763, 763, 764, 764, 764, 765, 765, 765, 765, 766, 766, 766, 766, 767, 767, 767, 767, 768, 768, 769, 769, 769
    .word 770, 770, 770, 771, 771, 772, 772, 772, 773, 773, 773, 774, 774, 775, 775, 775, 776, 776, 776, 777, 777, 777, 778, 778
    .word 779, 779, 779, 780, 780, 780, 781, 781, 781, 782, 783, 784, 785, 786, 787, 788, 789, 790, 791, 792, 793, 794, 795, 796
    .word 797, 798, 799, 800, 801, 801, 802, 802, 803, 804, 804, 805, 805, 806, 806, 807, 808, 809, 809, 396, 810, 811, 397, 812
    .word 813, 813, 814, 814, 398, 815, 816, 399, 817, 818, 819, 819, 820, 401, 402, 821, 822, 822, 823, 823, 824, 824, 825, 826
    .word 827, 827, 825, 828, 828, 829, 829, 830, 830, 831, 831, 831, 832, 833, -1, 834, 835, 836, 837, 838, 839, 840, 841, 841
    .word 403, 842, 843, 404, 844, 845, 845, 846, 846, 405, 847, 847, 847, 847, 848, 406, 849, 849, 850, 850, 851, 851, 852, 853
    .word 854, 854, 855, 855, 856, 856, 857, 858, 859, 859, 860, 408, 409, 861, 862, 861, 861, 861, 861, 863, 864, -1, 865, 866
    .word 867, 868, 868, 869, 869, 870, 870, 871, 872, 873, 874, -1, 875, 876, 877, 877, 878, 878, 879, 879, 880, 881, 882, -1
    .word 883, -1, 884, 885, 885, 886, 887, -1, 888, 889, 890, 891, 892, 893, 894, 895, 895, 896, 896, 897, 898, 898, 899, 899
    .word 900, 901, 901, 902, 902, 903, 904, 904, 905, -1, 906, 907, 908, 909, 910, 911, 912, -1, 913, 914, 915, 916, 917, 918
    .word 919, 920, 921, 922, 923, 924, 925, 926, 927, 928, 929, 930, 930, 931, 932, 933, 934, 934, 934, 935, 935, 935, 936, 936
    .word 936, 937, 937, 938, 939, 940, 941, 942, 943, 943, 944, 945, 945, 946, 947, 948, 949, 950, 951, 952, 953, 954, 955, 956
    .word 957, 958, 959, 960, 961, 961, 962, 962, 962, 962, 963, 963, 963, 963, 964, 964, 964, 964, 965, 965, 965, 966, 967, 967
    .word 968, 968, 969, 969, 970, 970, 970, 970, 970, 970, 970, 970, 970, 970, 970, 970, 970, 970, 970, 970, 970, 971, 972, 973
    .word -1, 974, 975, 976, 977, 978, 979, 980, 981, 981, 981, 981, 982, 982, 982, 982, 983, 983, 983, 983, 984, 984, 984, 985
    .word 985, 986, 986, 987, 987, 988, 989, -1, 990, -1, 991, 992, 993, 994, 995, 996, 997, 998, 999, 1000, 1001, 1002, 1003, 1004
    .word 1005, 1005, 1005, 1005, 1006, 1007, 1008, 1008, 1009, 1010, 1011, 1012, 1013, 1013, 1013, 1014, 1015, 1016, 1016, 1016, 1017, 1017, 1017, 1017
    .word 1018, 1018, 1018, 1018, 1019, 1019, 1019, 1019, 1020, 1021, 1021, 1022, 1023, 1024, 1025, 1026, 1027, 1027, 1027, 1028, 1029, 1030, 1030, 1030
    .word 1031, 1031, 1031, 1031, 1032, 1032, 1032, 1032, 1033, 1034, 1035, 1035, 1035, 1035, 1036, 1037, 1037, 1038, 1039, 1040, 1041, 1042, 1043, 1043
    .word 1043, 1044, 1045, 1046, 1046, 1046, 1047, 1047, 1047, 1047, 1048, 1048, 1048, 1048, 1049, 1050, 1050, 1050, 1050, 1051, 1052, 1052, 1053, 1054
    .word 1055, 1056, 1057, 1058, 1058, 1058, 1059, 1060, 1061, 1061, 1061, 1062, 1062, 1062, 1062, 1063, 1063, 1063, 1063, 1064, 1065, -1, 1066, 1066
    .word 1066, 1067, 1068, 1068, 1069, 1069, 1070, 1070, 1070, 1071, 1071, 1071, 1072, 1073, 1073, 410, 1074, 1075, 411, 1076, 1077, 1077, 1078, 1078
    .word 412, 1079, 1079, 1080, 413, 1081, 1082, 1083, 1083, 1084, 414, 415, 416, 1085, -1, 1086, 1087, 1087, 1088, 1089, 1090, 1091, 1092, 1093
    .word 1094, 1095, 1095, 417, 1096, 1097, 418, 1098, 1099, 1099, 1100, 1100, 419, 1101, 1101, 1101, 1101, 1102, 420, 1103, 1104, 1105, 1105, 1106
    .word 422, 423
.Ltbl_rd_ingredient_count:
    .byte 5, 1, 2, 6, 6, 6, 8, 1, 2, 6, 7, 3, 6, 6, 4, 9, 4, 2, 3, 1, 6, 1, 6, 1, 7, 7, 3, 1, 1, 1, 9, 1
    .byte 2, 6, 6, 6, 8, 2, 3, 6, 1, 2, 5, 6, 7, 3, 6, 6, 8, 9, 9, 7, 5, 1, 2, 6, 6, 6, 8, 1, 2, 6, 7, 3
    .byte 6, 6, 4, 7, 2, 6, 2, 2, 2, 9, 3, 1, 6, 1, 3, 1, 1, 1, 6, 2, 9, 6, 9, 9, 3, 6, 3, 1, 6, 1, 6, 1
    .byte 9, 1, 7, 2, 6, 2, 2, 2, 9, 3, 1, 6, 1, 3, 1, 1, 1, 6, 9, 2, 9, 6, 9, 9, 3, 6, 9, 0, 9, 1, 1, 4
    .byte 2, 9, 2, 6, 3, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
    .byte 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
    .byte 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
    .byte 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
    .byte 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
    .byte 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
    .byte 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
    .byte 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
    .byte 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 4, 1, 3
    .byte 1, 6, 1, 6, 1, 4, 7, 2, 6, 2, 2, 2, 9, 3, 1, 6, 1, 3, 1, 1, 6, 2, 9, 6, 9, 9, 3, 6, 3, 3, 2, 9
    .byte 4, 7, 2, 2, 6, 7, 1, 5, 1, 2, 6, 6, 6, 8, 1, 2, 6, 7, 3, 6, 6, 4, 8, 2, 9, 2, 1, 2, 1, 1, 2, 1
    .byte 1, 2, 1, 2, 1, 1, 2, 1, 2, 1, 2, 1, 2, 1, 2, 1, 1, 2, 1, 2, 2, 1, 1, 1, 1, 3, 1, 1, 1, 6, 1, 1
    .byte 1, 6, 1, 1, 1, 4, 1, 1, 3, 1, 6, 1, 6, 1, 4, 5, 1, 9, 1, 1, 1, 1, 4, 9, 0, 1, 3, 1, 1, 6, 1, 1
    .byte 6, 1, 1, 1, 3, 1, 1, 6, 1, 1, 6, 1, 1, 7, 5, 7, 9, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 3, 5, 6, 9, 4, 5, 3, 9, 8, 6, 4, 1, 5, 4, 1, 1, 1, 1, 9, 1, 1, 1, 1, 9, 7, 1
    .byte 1, 1, 5, 3, 3, 3, 3, 4, 1, 1, 1, 1, 1, 9, 4, 3, 2, 1, 6, 6, 6, 8, 4, 1, 2, 6, 7, 3, 6, 6, 7, 4
    .byte 1, 3, 1, 1, 6, 1, 1, 4, 1, 3, 1, 1, 4, 1, 3, 1, 1, 7, 2, 6, 2, 2, 2, 9, 3, 1, 6, 1, 3, 2, 1, 1
    .byte 6, 2, 9, 6, 9, 9, 3, 6, 5, 1, 2, 6, 6, 6, 8, 1, 2, 6, 7, 3, 6, 6, 4, 9, 3, 1, 6, 1, 9, 4, 4, 1
    .byte 3, 1, 1, 1, 1, 6, 1, 1, 1, 1, 6, 1, 1, 1, 1, 4, 1, 1, 1, 3, 1, 1, 1, 1, 1, 6, 1, 1, 1, 1, 1, 6
    .byte 1, 1, 1, 1, 1, 4, 1, 1, 1, 1, 8, 1, 5, 9, 4, 8, 1, 1, 1, 1, 5, 4, 7, 5, 3, 3, 3, 4, 3, 1, 6, 1
    .byte 6, 1, 9, 9, 1, 9, 1, 1, 1, 4, 8, 9, 0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
    .byte 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
    .byte 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
    .byte 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 9, 1
    .byte 1, 1, 1, 7, 9, 2, 3, 1, 1, 6, 1, 1, 6, 1, 1, 4, 1, 9, 2, 2, 1, 1, 5, 4, 1, 4, 1, 3, 1, 1, 6, 1
    .byte 1, 9, 0, 3, 2, 3, 3, 2, 3, 2, 5, 6, 2, 9, 0, 2, 3, 8, 2, 1, 3, 6, 9, 2, 4, 9, 1, 1, 1, 1, 1, 9
    .byte 1, 1, 1, 1, 1, 1, 1, 9, 5, 4, 9, 8, 9, 5, 4, 7, 5, 3, 3, 3, 2, 3, 1, 6, 1, 6, 1, 7, 2, 6, 2, 2
    .byte 2, 9, 3, 1, 6, 1, 3, 2, 1, 1, 6, 2, 9, 6, 9, 9, 3, 6, 7, 2, 6, 2, 2, 2, 9, 3, 1, 6, 1, 3, 1, 1
    .byte 6, 2, 9, 6, 9, 9, 3, 6, 5, 9, 2, 4, 5, 4, 6, 2, 9, 0, 5, 6, 9, 4, 3, 8, 6, 5, 4, 1, 1, 1, 1, 9
    .byte 1, 1, 1, 7, 1, 1, 1, 5, 3, 3, 3, 4, 9, 2, 9, 5, 1, 2, 6, 6, 6, 8, 1, 2, 6, 7, 3, 6, 6, 4, 7, 9
    .byte 9, 1, 1, 1, 1, 1, 5, 1, 4, 4, 2, 8, 2, 5, 2, 7, 2, 7, 2, 5, 2, 7, 2, 6, 2, 2, 2, 9, 3, 1, 6, 1
    .byte 3, 1, 2, 1, 6, 2, 9, 6, 9, 9, 3, 6, 7, 2, 6, 2, 2, 2, 9, 3, 1, 6, 1, 3, 1, 3, 2, 1, 1, 1, 6, 2
    .byte 9, 6, 9, 9, 3, 6, 2, 3, 7, 2, 6, 2, 2, 2, 9, 3, 1, 6, 1, 3, 2, 1, 1, 6, 2, 9, 6, 9, 9, 3, 6, 9
    .byte 4, 2, 7, 2, 6, 2, 2, 2, 9, 3, 1, 6, 1, 3, 1, 3, 4, 1, 2, 1, 6, 2, 9, 6, 9, 9, 3, 6, 4, 2, 5, 1
    .byte 2, 6, 6, 6, 8, 1, 2, 6, 7, 3, 6, 6, 4, 9, 2, 2, 9, 1, 5, 2, 2, 2, 2, 3, 1, 6, 1, 6, 1, 3, 1, 6
    .byte 1, 6, 1, 2, 2, 3, 1, 6, 1, 6, 1, 4, 2, 3, 9, 2, 1, 6, 3, 1, 6, 1, 6, 1, 4, 9, 3, 9, 3, 3, 3, 3
    .byte 3, 8, 1, 3, 3, 3, 1, 1, 3, 3, 3, 9, 9, 5, 1, 2, 6, 6, 6, 8, 1, 2, 6, 7, 3, 6, 6, 4, 9, 7, 2, 6
    .byte 2, 2, 2, 9, 3, 1, 6, 1, 3, 1, 1, 2, 1, 1, 6, 2, 9, 6, 9, 9, 3, 6, 2, 1, 1, 5, 4, 1, 4, 1, 3, 1
    .byte 1, 6, 1, 1, 9, 2, 9, 2, 5, 1, 2, 6, 6, 6, 8, 1, 2, 6, 7, 3, 6, 6, 4, 3, 7, 2, 6, 2, 2, 2, 9, 3
    .byte 1, 6, 1, 3, 1, 1, 1, 1, 2, 1, 6, 2, 9, 6, 9, 9, 3, 6, 9, 4, 1, 3, 1, 1, 6, 1, 1, 4, 1, 4, 3, 1
    .byte 1, 1, 6, 1, 1, 1, 6, 1, 1, 1, 4, 1, 1, 1, 1, 2, 3, 1, 1, 6, 1, 1, 6, 1, 1, 4, 1, 3, 1, 1, 6, 1
    .byte 1, 6, 1, 1, 4, 1, 1, 3, 1, 1, 1, 6, 1, 1, 1, 6, 1, 1, 1, 4, 1, 3, 1, 1, 6, 1, 1, 4, 1, 3, 1, 1
    .byte 6, 1, 1, 4, 1, 3, 1, 1, 6, 1, 1, 6, 1, 1, 4, 1, 3, 1, 1, 6, 1, 1, 6, 1, 1, 5, 1, 2, 6, 6, 6, 8
    .byte 1, 2, 6, 7, 3, 6, 6, 4, 1, 9, 8, 4, 3, 1, 6, 1, 9, 3, 1, 6, 1, 6, 1, 3, 1, 7, 2, 6, 2, 2, 2, 9
    .byte 3, 1, 6, 1, 3, 2, 1, 6, 2, 9, 6, 9, 9, 3, 6, 4, 2, 1, 3, 1, 6, 1, 1, 4, 4, 1, 1, 2, 1, 3, 1, 6
    .byte 1, 5, 5, 5, 7, 9, 0, 1, 9, 1, 9, 1, 9, 9, 7, 2, 6, 2, 2, 2, 9, 3, 1, 6, 1, 3, 1, 1, 1, 1, 1, 6
    .byte 3, 1, 6, 1, 6, 1, 4, 4, 3, 1, 6, 1, 6, 1, 2, 9, 6, 9, 9, 3, 6, 1, 9, 1, 1, 1, 1, 5, 2, 0, 6, 9
    .byte 1, 3, 1, 6, 1, 6, 1, 4, 1, 9, 9, 0, 4, 4, 3, 1, 6, 1, 6, 1, 7, 9, 9, 0, 9, 0, 2, 7, 2, 3, 9, 0
    .byte 2, 1, 9, 6, 5, 1, 1, 3, 1, 6, 1, 1, 3, 1, 6, 1, 1, 3, 1, 6, 1, 1, 3, 1, 9, 0, 3, 4, 7, 9, 3, 5
    .byte 9, 0, 1, 5, 1, 2, 6, 6, 6, 8, 1, 2, 6, 7, 3, 6, 6, 4, 3, 2, 2, 2, 1, 5, 3, 1, 1, 6, 1, 1, 6, 1
    .byte 1, 4, 1, 1, 4, 5, 2, 3, 3, 1, 3, 6, 1, 3, 4, 3, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 1, 1, 3, 1
    .byte 1, 1, 6, 1, 1, 1, 6, 1, 1, 1, 4, 1, 1, 4, 3, 1, 6, 1, 6, 1, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4
    .byte 4, 4, 4, 4, 4, 5, 1, 9, 0, 5, 2, 9, 2, 2, 2, 3, 3, 1, 1, 1, 6, 1, 1, 1, 6, 1, 1, 1, 4, 1, 1, 3
    .byte 1, 6, 1, 6, 1, 5, 9, 0, 9, 0, 1, 6, 6, 6, 2, 8, 4, 1, 2, 6, 7, 3, 6, 6, 2, 2, 1, 1, 2, 2, 5, 2
    .byte 2, 2, 2, 2, 4, 2, 1, 2, 2, 4, 2, 1, 3, 2, 1, 1, 6, 2, 1, 1, 2, 2, 1, 1, 2, 5, 2, 2, 2, 2, 2, 2
    .byte 4, 2, 1, 2, 2, 4, 2, 1, 3, 2, 1, 1, 6, 2, 1, 1, 2, 2, 2, 2, 1, 1, 2, 5, 2, 2, 2, 2, 2, 2, 4, 2
    .byte 1, 2, 2, 4, 2, 1, 3, 2, 1, 1, 6, 2, 1, 1, 2, 2, 2, 1, 1, 2, 5, 2, 2, 2, 2, 2, 2, 4, 2, 1, 2, 2
    .byte 4, 2, 1, 3, 2, 1, 1, 6, 2, 1, 1, 2, 9, 0, 2, 1, 1, 5, 4, 1, 4, 1, 3, 1, 1, 6, 1, 1, 1, 7, 2, 6
    .byte 2, 2, 2, 9, 3, 1, 6, 1, 3, 1, 1, 1, 6, 2, 9, 6, 9, 9, 4, 3, 6, 9, 0, 1, 6, 2, 5, 4, 5, 3, 3, 3
    .byte 3, 7, 2, 6, 2, 2, 2, 9, 3, 1, 6, 1, 3, 1, 1, 1, 1, 1, 6, 2, 9, 6, 9, 9, 3, 6
.Ltbl_rd_cook_time:
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 200, 600, 200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 200, 200, 200, 200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 600, 200, 200, 600, 200, 200, 600, 200, 200, 600, 200, 200, 600, 200
    .word 200, 600, 200, 200, 600, 200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 200, 200
    .word 0, 200, 200, 200, 0, 0, 0, 0, 200, 200, 0, 0, 0, 0, 0, 0, 200, 200, 200, 200, 200, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 200, 200, 200, 200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 600, 200, 200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 200, 200, 200, 200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 0, 0, 0, 0, 0, 0, 200, 200, 200, 200, 0, 0
    .word 200, 200, 200, 200, 0, 200, 200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 200, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 200, 200, 0, 0
    .word 200, 200, 200, 0, 0, 200, 200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 200, 200, 200, 0, 200, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 200, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 200, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 0
    .word 0, 0, 200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 200, 200, 200, 0, 0, 0, 0, 0
    .word 200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 200, 0, 0, 0, 0, 200, 0, 0, 0, 0
    .word 200, 0, 0, 0, 0, 200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 0, 0, 0, 0, 0, 0
    .word 0, 0
.Ltbl_rd_xp_tenths:
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 4, 4, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4
    .byte 4, 4, 4, 4, 4, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 7, 7, 7, 0, 7, 7, 7, 0, 0, 0, 0
    .byte 1, 1, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10, 10, 10, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10
    .byte 10, 10, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 10, 10, 10, 10, 0, 0
    .byte 10, 10, 10, 10, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10, 1
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 7, 7, 7, 0, 0
    .byte 7, 7, 7, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 2, 2, 2, 2, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 20, 20, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 2, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 7, 7, 7, 7, 0, 0, 0, 0, 0
    .byte 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0
    .p2align 3
.Ltbl_rd_group_hash:
    .quad 3702998779, 3984135432, 1508822809, 213968596, 573495533, 16530089, 4022038128, 2442511768
    .quad 572336268, 132246595, 3647835853, 2340221116, 3169133554, 2926370223, 1406826723, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 3984135432
    .quad 1508822809, 213968596, 573495533, 16530089, 4022038128, 2166136261, 2166136261, 2166136261
    .quad 2442511768, 572336268, 3702998779, 132246595, 3647835853, 2340221116, 3169133554, 2926370223
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 3702998779, 3984135432, 1508822809, 213968596
    .quad 573495533, 16530089, 4022038128, 2442511768, 572336268, 132246595, 3647835853, 2340221116
    .quad 3169133554, 2926370223, 1406826723, 1097580943, 2166136261, 1353598700, 2009317280, 2456534493
    .quad 3195430383, 4028390218, 2732435943, 2166136261, 2049366049, 2166136261, 2285368000, 1249679701
    .quad 1249679701, 2166136261, 3038396907, 2605239368, 696201488, 2635516467, 2635516467, 855641047
    .quad 4104323908, 2994604538, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 1097580943, 2166136261, 1353598700, 2009317280, 2456534493, 3195430383
    .quad 4028390218, 2732435943, 2166136261, 2049366049, 2166136261, 2285368000, 1108262952, 1108262952
    .quad 2166136261, 3038396907, 2166136261, 2605239368, 696201488, 2635516467, 2635516467, 855641047
    .quad 4104323908, 2994604538, 2166136261, 2166136261, 2166136261, 3429755468, 3429755468, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 1097580943, 2166136261
    .quad 1353598700, 2009317280, 2456534493, 3195430383, 4028390218, 2732435943, 2166136261, 2049366049
    .quad 2166136261, 2285368000, 2730655790, 2166136261, 3038396907, 2605239368, 696201488, 2635516467
    .quad 2635516467, 855641047, 4104323908, 2994604538, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 3702998779
    .quad 3984135432, 1508822809, 213968596, 573495533, 16530089, 4022038128, 2442511768, 572336268
    .quad 132246595, 3647835853, 2340221116, 3169133554, 2926370223, 1406826723, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 4097422298, 4097422298, 4097422298, 4097422298, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 3624649118, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 3598532528, 2166136261, 2166136261, 2166136261, 4085064700, 4085064700, 4085064700, 4085064700
    .quad 4085064700, 4085064700, 4085064700, 4085064700, 4085064700, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 3984135432, 213968596, 573495533, 16530089, 4022038128, 1406826723, 2442511768
    .quad 572336268, 132246595, 3647835853, 2340221116, 3169133554, 2926370223, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 1097580943, 2166136261, 1353598700, 2009317280, 2456534493, 3195430383, 4028390218
    .quad 2732435943, 2166136261, 2049366049, 2166136261, 2285368000, 1986048759, 1986048759, 2166136261
    .quad 3038396907, 2605239368, 696201488, 2635516467, 2635516467, 855641047, 4104323908, 2994604538
    .quad 3702998779, 3984135432, 1508822809, 213968596, 573495533, 16530089, 4022038128, 2442511768
    .quad 572336268, 132246595, 3647835853, 2340221116, 3169133554, 2926370223, 1406826723, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2976845991, 2976845991, 2976845991, 2976845991, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 3337088376, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 52099229, 262613071, 1129163625
    .quad 2832115986, 2092227792, 1695152326, 2261996279, 52099229, 262613071, 1129163625, 2832115986
    .quad 2092227792, 1695152326, 2261996279, 52099229, 262613071, 1129163625, 2832115986, 2092227792
    .quad 1695152326, 2261996279, 52099229, 262613071, 1129163625, 2832115986, 2092227792, 1695152326
    .quad 2261996279, 52099229, 262613071, 1129163625, 2832115986, 2092227792, 1695152326, 2261996279
    .quad 52099229, 262613071, 1129163625, 2832115986, 2092227792, 1695152326, 2261996279, 52099229
    .quad 262613071, 1129163625, 2832115986, 2092227792, 1695152326, 2261996279, 52099229, 262613071
    .quad 1129163625, 2832115986, 2092227792, 1695152326, 2261996279, 52099229, 262613071, 1129163625
    .quad 2832115986, 2092227792, 1695152326, 2261996279, 52099229, 262613071, 1129163625, 2832115986
    .quad 2092227792, 1695152326, 2261996279, 52099229, 262613071, 1129163625, 2832115986, 2092227792
    .quad 1695152326, 2261996279, 52099229, 262613071, 1129163625, 2832115986, 2092227792, 1695152326
    .quad 2261996279, 52099229, 262613071, 1129163625, 2832115986, 2092227792, 1695152326, 2261996279
    .quad 52099229, 262613071, 1129163625, 2832115986, 2092227792, 1695152326, 2261996279, 52099229
    .quad 262613071, 1129163625, 2832115986, 2092227792, 1695152326, 2261996279, 52099229, 262613071
    .quad 1129163625, 2832115986, 2092227792, 1695152326, 2261996279, 2166136261, 2166136261, 3043437631
    .quad 3043437631, 3043437631, 3043437631, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 1515221425, 2544355541
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 728701551, 728701551, 728701551, 728701551, 728701551, 728701551
    .quad 728701551, 728701551, 728701551, 728701551, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 1097580943, 2166136261, 1353598700, 2009317280, 2456534493
    .quad 3195430383, 4028390218, 2732435943, 2166136261, 2049366049, 2166136261, 2285368000, 382780823
    .quad 382780823, 2166136261, 3038396907, 2605239368, 696201488, 2635516467, 2635516467, 855641047
    .quad 4104323908, 2994604538, 1097580943, 2166136261, 1353598700, 2009317280, 2456534493, 3195430383
    .quad 4028390218, 2732435943, 2166136261, 2049366049, 2166136261, 2285368000, 2166136261, 2166136261
    .quad 3038396907, 2605239368, 696201488, 2635516467, 2635516467, 855641047, 4104323908, 2994604538
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2461607703, 2461607703, 2461607703, 2461607703, 2461607703
    .quad 2461607703, 2461607703, 2461607703, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 3702998779
    .quad 3984135432, 1508822809, 213968596, 573495533, 16530089, 4022038128, 2442511768, 572336268
    .quad 132246595, 3647835853, 2340221116, 3169133554, 2926370223, 1406826723, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 104963166, 104963166, 104963166, 104963166, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 146373511, 2166136261, 146373511, 2166136261, 146373511, 2166136261
    .quad 146373511, 2166136261, 146373511, 2166136261, 2166136261, 1097580943, 2166136261, 1353598700
    .quad 2009317280, 2456534493, 3195430383, 4028390218, 2732435943, 2166136261, 2049366049, 2166136261
    .quad 2285368000, 2490671709, 2490671709, 2166136261, 3038396907, 2605239368, 696201488, 2635516467
    .quad 2635516467, 855641047, 4104323908, 2994604538, 1097580943, 2166136261, 1353598700, 2009317280
    .quad 2456534493, 3195430383, 4028390218, 2732435943, 2166136261, 2049366049, 2166136261, 2285368000
    .quad 2311789998, 2311789998, 2311789998, 2311789998, 2311789998, 2166136261, 3038396907, 2605239368
    .quad 696201488, 2635516467, 2635516467, 855641047, 4104323908, 2994604538, 2166136261, 2166136261
    .quad 1097580943, 2166136261, 1353598700, 2009317280, 2456534493, 3195430383, 4028390218, 2732435943
    .quad 2166136261, 2049366049, 2166136261, 2285368000, 2166136261, 2166136261, 2166136261, 3038396907
    .quad 2605239368, 696201488, 2635516467, 2635516467, 855641047, 4104323908, 2994604538, 2166136261
    .quad 2166136261, 2166136261, 1097580943, 2166136261, 1353598700, 2009317280, 2456534493, 3195430383
    .quad 4028390218, 2732435943, 2166136261, 2049366049, 2166136261, 2285368000, 53721425, 53721425
    .quad 53721425, 53721425, 53721425, 2166136261, 3038396907, 2605239368, 696201488, 2635516467
    .quad 2635516467, 855641047, 4104323908, 2994604538, 2166136261, 2166136261, 3702998779, 3984135432
    .quad 1508822809, 213968596, 573495533, 16530089, 4022038128, 2442511768, 572336268, 132246595
    .quad 3647835853, 2340221116, 3169133554, 2926370223, 1406826723, 2166136261, 3886608312, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 3724620370, 3112939263, 3112939263, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 313572019, 313572019, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 373552091, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 1424570497, 1424570497, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 3702998779, 3984135432, 1508822809
    .quad 213968596, 573495533, 16530089, 4022038128, 2442511768, 572336268, 132246595, 3647835853
    .quad 2340221116, 3169133554, 2926370223, 1406826723, 2166136261, 1097580943, 2166136261, 1353598700
    .quad 2009317280, 2456534493, 3195430383, 4028390218, 2732435943, 2166136261, 2049366049, 2166136261
    .quad 2285368000, 3445226258, 3445226258, 3445226258, 3445226258, 2166136261, 3038396907, 2605239368
    .quad 696201488, 2635516467, 2635516467, 855641047, 4104323908, 2994604538, 2166136261, 2166136261
    .quad 2166136261, 951937371, 2893570875, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 3724620370
    .quad 3702998779, 3984135432, 1508822809, 213968596, 573495533, 16530089, 4022038128, 2442511768
    .quad 572336268, 132246595, 3647835853, 2340221116, 3169133554, 2926370223, 1406826723, 2166136261
    .quad 1097580943, 2166136261, 1353598700, 2009317280, 2456534493, 3195430383, 4028390218, 2732435943
    .quad 2166136261, 2049366049, 2166136261, 2285368000, 3401046408, 3401046408, 3401046408, 3401046408
    .quad 3401046408, 2166136261, 3038396907, 2605239368, 696201488, 2635516467, 2635516467, 855641047
    .quad 4104323908, 2994604538, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 3702998779, 3984135432, 1508822809, 213968596, 573495533, 16530089, 4022038128
    .quad 2442511768, 572336268, 132246595, 3647835853, 2340221116, 3169133554, 2926370223, 1406826723
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 1097580943, 2166136261, 1353598700, 2009317280, 2456534493, 3195430383, 4028390218
    .quad 2732435943, 2166136261, 2049366049, 2166136261, 2285368000, 2166136261, 2166136261, 3038396907
    .quad 2605239368, 696201488, 2635516467, 2635516467, 855641047, 4104323908, 2994604538, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 1870753929, 1870753929, 1870753929, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 1097580943, 2166136261
    .quad 1353598700, 2009317280, 2456534493, 3195430383, 4028390218, 2732435943, 2166136261, 2049366049
    .quad 2166136261, 2285368000, 2837270157, 2837270157, 2837270157, 2837270157, 2166136261, 3038396907
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2605239368, 696201488
    .quad 2635516467, 2635516467, 855641047, 4104323908, 2994604538, 2166136261, 2166136261, 2288477465
    .quad 2288477465, 2288477465, 2288477465, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 3702998779, 3984135432, 1508822809, 213968596, 573495533
    .quad 16530089, 4022038128, 2442511768, 572336268, 132246595, 3647835853, 2340221116, 3169133554
    .quad 2926370223, 1406826723, 2166136261, 3657242844, 3657242844, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 1406826723, 1406826723, 1406826723, 1406826723, 1406826723, 1406826723, 1406826723, 1406826723
    .quad 1406826723, 1406826723, 1406826723, 1406826723, 1900217733, 1900217733, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 3695991376, 3695991376, 3695991376, 3695991376
    .quad 3695991376, 3695991376, 3695991376, 3695991376, 3695991376, 3695991376, 3695991376, 3695991376
    .quad 3695991376, 3695991376, 3695991376, 3695991376, 3695991376, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 3984135432, 213968596, 573495533, 16530089, 2166136261, 4022038128
    .quad 1406826723, 2442511768, 572336268, 132246595, 3647835853, 2340221116, 3169133554, 2926370223
    .quad 1923517828, 1923517828, 2166136261, 2166136261, 1177122924, 2088390844, 2116243016, 2116243016
    .quad 304353000, 3163805880, 1676327203, 2394928022, 4172347710, 4172347710, 2166136261, 3856011829
    .quad 802010332, 1151404851, 1151404851, 2166136261, 3342623140, 3342623140, 2166136261, 2166136261
    .quad 3145690458, 3145690458, 2166136261, 2166136261, 1086966431, 1086966431, 2166136261, 2166136261
    .quad 1177122924, 2873294159, 2873294159, 304353000, 3163805880, 1676327203, 2088390844, 2394928022
    .quad 3347571119, 3347571119, 2166136261, 3856011829, 802010332, 1027218326, 1027218326, 2166136261
    .quad 77543119, 77543119, 2166136261, 2166136261, 1069079209, 1069079209, 2166136261, 2166136261
    .quad 2951912909, 2951912909, 1409234381, 1409234381, 2166136261, 2166136261, 1177122924, 2253598437
    .quad 2253598437, 304353000, 3163805880, 1676327203, 2088390844, 2394928022, 2079256905, 2079256905
    .quad 2166136261, 3856011829, 802010332, 1765868596, 1765868596, 2166136261, 887311485, 887311485
    .quad 2166136261, 2166136261, 4118917523, 4118917523, 2166136261, 2166136261, 2951912909, 3177468510
    .quad 3177468510, 2166136261, 2166136261, 1177122924, 776788330, 776788330, 304353000, 3163805880
    .quad 1676327203, 2088390844, 2394928022, 601092332, 601092332, 2166136261, 3856011829, 802010332
    .quad 1400405773, 1400405773, 2166136261, 2851783822, 2851783822, 2166136261, 2166136261, 2762767240
    .quad 2762767240, 2166136261, 2166136261, 2951912909, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2829540020, 3084525434, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 1097580943, 2166136261, 1353598700
    .quad 2009317280, 2456534493, 3195430383, 4028390218, 2732435943, 2166136261, 2049366049, 2166136261
    .quad 2285368000, 3425078011, 3425078011, 2166136261, 3038396907, 2605239368, 696201488, 2635516467
    .quad 2635516467, 855641047, 2166136261, 4104323908, 2994604538, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 146373511, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261, 2166136261
    .quad 2166136261, 1097580943, 2166136261, 1353598700, 2009317280, 2456534493, 3195430383, 4028390218
    .quad 2732435943, 2166136261, 2049366049, 2166136261, 2285368000, 2161038876, 2161038876, 2161038876
    .quad 2161038876, 2166136261, 3038396907, 2605239368, 696201488, 2635516467, 2635516467, 855641047
    .quad 4104323908, 2994604538
.Ltbl_rd_primary_item:
    .word 7, 7, 164, 7, 930, 930, 1411, 1124, 7, 1411, 7, 7, 7, 7, 1168, 864, 1170, 325, 17, 17, 17, 17, 17, 17
    .word 516, 930, 930, 1366, 1366, 1366, 1176, 35, 164, 35, 930, 930, 1412, 40, 32, 32, 1125, 35, 35, 1412, 35, 35, 35, 35
    .word 1153, 455, 1287, 112, 54, 54, 164, 54, 930, 930, 1413, 1127, 54, 1413, 54, 54, 54, 54, 1180, 336, 62, 336, 1129, 144
    .word 336, 71, 1181, 1181, 1181, 1181, 78, 1291, 1469, 77, 336, 1155, 455, 75, 457, 972, 336, 336, 1182, 1182, 1182, 1182, 1182, 1182
    .word 903, 1184, 337, 85, 337, 1129, 144, 337, 94, 1186, 1186, 1186, 1186, 102, 552, 1218, 101, 337, 713, 1155, 455, 99, 457, 972
    .word 337, 337, 313, 1163, 106, 1189, 105, 732, 1128, 1153, 732, 930, 1153, 1072, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306
    .word 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306
    .word 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306
    .word 1306, 1306, 1306, 1306, 1306, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367
    .word 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367
    .word 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367
    .word 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367
    .word 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1406, 1406, 1406, 1406, 1406, 1406, 1406
    .word 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406
    .word 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406
    .word 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406
    .word 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406
    .word 1406, 1406, 1406, 1406, 1406, 1160, 1207, 119, 119, 119, 119, 119, 119, 115, 338, 120, 338, 1129, 144, 338, 129, 1192, 1192, 1192
    .word 1192, 136, 1212, 135, 338, 1155, 455, 133, 457, 972, 338, 338, 225, 523, 555, 1324, 1170, 1132, 1287, 447, 1153, 523, 1146, 156
    .word 156, 164, 156, 930, 930, 1414, 1130, 156, 1414, 156, 156, 156, 156, 1203, 1153, 164, 1153, 184, 1206, 259, 215, 258, 194, 193
    .word 303, 657, 660, 757, 1182, 750, 829, 826, 854, 853, 868, 871, 877, 876, 934, 937, 932, 967, 966, 985, 981, 778, 984, 1440
    .word 1440, 183, 183, 1206, 760, 183, 183, 1206, 760, 183, 183, 1206, 760, 760, 1206, 760, 1206, 1206, 1206, 1206, 1206, 1206, 1207, 462
    .word 190, 189, 1209, 1239, 1209, 1239, 1250, 313, 1163, 303, 193, 193, 303, 193, 193, 303, 193, 193, 303, 932, 197, 197, 932, 197
    .word 197, 932, 197, 197, 932, 864, 523, 1165, 1330, 1178, 1178, 1178, 1204, 1204, 1204, 1213, 1213, 1213, 1328, 1328, 1328, 1365, 1365, 1365
    .word 1373, 1373, 1373, 1385, 1385, 1385, 1072, 930, 225, 225, 225, 1184, 225, 225, 225, 225, 215, 215, 225, 930, 215, 1217, 1240, 834
    .word 228, 1217, 1240, 834, 1007, 233, 225, 225, 229, 229, 930, 930, 930, 930, 930, 225, 307, 311, 660, 754, 937, 523, 1153, 1354
    .word 732, 250, 250, 930, 930, 1415, 1234, 1134, 250, 1415, 250, 250, 250, 250, 930, 215, 215, 258, 215, 258, 258, 215, 258, 853
    .word 853, 261, 261, 853, 876, 876, 263, 263, 876, 339, 265, 339, 1129, 144, 339, 274, 1236, 1236, 1236, 1236, 281, 94, 1360, 280
    .word 339, 1155, 455, 278, 457, 972, 339, 339, 290, 290, 164, 290, 930, 930, 1416, 1135, 290, 1416, 290, 290, 290, 290, 1238, 71
    .word 298, 298, 298, 298, 455, -1, 115, 193, 307, 193, 307, 303, 764, 307, 193, 307, 303, 764, 307, 193, 307, 303, 764, 764
    .word 193, 303, 764, 311, 193, 307, 303, 311, 764, 311, 193, 307, 303, 311, 764, 311, 193, 307, 303, 311, 764, 307, 193, 307
    .word 303, 764, 941, 315, 930, 313, 313, 313, 1241, 1249, 1241, 1249, 313, 930, 313, 930, 930, 930, 930, 197, 325, 325, 325, 325
    .word 325, 325, 197, 1273, 332, 331, 1298, 1298, 1298, 1361, 197, 313, 1163, 71, 71, 71, 71, 71, 71, 71, 94, 94, 94, 94
    .word 94, 94, 94, 129, 129, 129, 129, 129, 129, 129, 274, 274, 274, 274, 274, 274, 274, 487, 487, 487, 487, 487, 487, 487
    .word 499, 499, 499, 499, 499, 499, 499, 569, 569, 569, 569, 569, 569, 569, 581, 581, 581, 581, 581, 581, 581, 595, 595, 595
    .word 595, 595, 595, 595, 610, 610, 610, 610, 610, 610, 610, 701, 701, 701, 701, 701, 701, 701, 739, 739, 739, 739, 739, 739
    .word 739, 815, 815, 815, 815, 815, 815, 815, 847, 847, 847, 847, 847, 847, 847, 1079, 1079, 1079, 1079, 1079, 1079, 1079, 1101, 1101
    .word 1101, 1101, 1101, 1101, 1101, 425, 424, 1242, 1255, 1242, 1255, 1338, 434, 797, 432, 432, 1257, 432, 432, 1257, 432, 432, 1257, 1257
    .word 1257, 1338, 1258, 439, 1259, 438, 1184, 1259, 1259, 1259, 1259, 438, 1259, 438, 438, 1259, 438, 313, 1163, 1404, 732, 1282, -1, 1282
    .word -1, 446, 930, 1153, 523, 313, 1163, 732, 115, 1160, 453, 1157, 455, 455, 463, 531, 1275, 462, 1243, 1276, 1331, 836, 461, 463
    .word 1243, 1276, 1331, 836, 462, 473, 473, 462, 930, 462, 463, 462, 463, 462, 930, 462, 930, 930, 930, 930, 325, 477, 477, 477
    .word 477, 477, 477, 344, 481, 344, 1129, 144, 344, 487, 1280, 1280, 1280, 1280, 345, 71, 1208, 492, 344, 1155, 455, 490, 457, 972
    .word 344, 344, 351, 493, 351, 1129, 144, 351, 499, 1281, 1281, 1281, 1281, 352, 1194, 504, 351, 1155, 455, 502, 457, 972, 351, 351
    .word 1153, 1072, 523, 509, 508, 1287, 164, 511, 313, 1163, 930, 523, 523, 523, 523, 523, 523, 523, 930, 1244, 1295, 838, 516, 525
    .word 1244, 1295, 838, 523, 523, 526, 526, 930, 930, 930, 930, 523, 930, 1198, 1153, 541, 541, 164, 541, 930, 930, 1417, 1143, 541
    .word 1417, 541, 541, 541, 541, 1297, 930, 978, 552, 551, 1245, 1299, 1245, 1299, 1410, 1144, 1375, 555, 556, 555, 557, 555, 558, 555
    .word 559, 555, 560, 109, 197, 358, 563, 358, 1129, 144, 358, 569, 1301, 1301, 1301, 1301, 359, 1187, 94, 574, 358, 1155, 455, 572
    .word 457, 972, 358, 358, 365, 575, 365, 1129, 144, 365, 581, 1302, 1302, 1302, 1302, 366, 1175, 71, 487, 1343, 1464, 586, 365, 1155
    .word 455, 584, 457, 972, 365, 365, 462, 225, 372, 589, 372, 1129, 144, 372, 595, 1305, 1305, 1305, 1305, 373, 499, 1389, 600, 372
    .word 1155, 455, 598, 457, 972, 372, 372, 523, 1153, 1286, 379, 604, 379, 1129, 144, 379, 610, 1320, 1320, 1320, 1320, 380, 1169, 94
    .word 94, 1303, 815, 615, 379, 1155, 455, 613, 457, 972, 379, 379, 617, 84, 625, 625, 164, 625, 930, 930, 1418, 1147, 625, 1418
    .word 625, 625, 625, 625, 1321, 732, 1131, 732, 1323, 1323, 523, 732, 1325, 197, 197, 639, 639, 639, 639, 639, 639, 646, 646, 646
    .word 646, 646, 646, 937, 937, 650, 650, 650, 650, 650, 650, 714, 1326, 1149, 1251, 732, 1335, 655, 660, 660, 660, 660, 660, 660
    .word 655, 1334, 314, 669, 316, 317, 318, 319, 1247, 673, 663, 320, 1248, 321, 1171, 1171, 322, 323, 324, 313, 1153, 686, 686, 164
    .word 686, 930, 930, 1419, 1151, 686, 1419, 686, 686, 686, 686, 1337, 197, 386, 695, 386, 1129, 144, 386, 701, 1341, 1341, 1341, 1341
    .word 387, 1340, 1342, 847, 1439, 706, 386, 1155, 455, 704, 457, 972, 386, 386, 711, 1344, 710, 1184, 1344, 1344, 1344, 1344, 710, 1344
    .word 710, 710, 1344, 710, 1289, 1326, 930, 1353, 724, 724, 164, 724, 930, 930, 1420, 1152, 724, 1420, 724, 724, 724, 724, 1354, 1433
    .word 393, 733, 393, 1129, 144, 393, 739, 1357, 1357, 1357, 1357, 394, 1195, 1355, 1358, 1359, 847, 744, 393, 1155, 455, 742, 457, 972
    .word 393, 393, 197, 17, 17, 746, 17, 746, 746, 17, 746, 1177, 1177, 1182, 754, 1182, 754, 750, 754, 1182, 754, 750, 754, 1182
    .word 754, 750, 750, 1182, 750, 750, 1182, 750, 750, 1182, 750, 750, 1182, 750, 750, 1182, 750, 1206, 1206, 760, 1206, 760, 760, 1206
    .word 760, 760, 1206, 760, 193, 193, 303, 764, 193, 303, 764, 764, 193, 303, 764, 764, 193, 303, 764, 325, 325, 768, 325, 768
    .word 768, 325, 768, 477, 477, 771, 477, 771, 771, 477, 771, 966, 966, 774, 774, 966, 774, 774, 966, 774, 774, 966, 1440, 1440
    .word 778, 778, 1440, 778, 778, 1440, 778, 778, 1440, 789, 789, 164, 789, 930, 930, 1421, 1154, 789, 1421, 789, 789, 789, 789, 1363
    .word 1205, 966, 930, 1369, 803, 803, 803, 803, 1369, 800, 800, 800, 800, 800, 800, 1371, 1371, 400, 809, 400, 1129, 144, 400, 815
    .word 1372, 1372, 1372, 1372, 401, 94, 820, 400, 1155, 455, 818, 457, 972, 400, 400, 797, 823, 821, -1, 821, -1, 821, 1332, 825
    .word 826, 826, 1332, 826, 826, -1, 826, -1, 826, 24, 24, 24, 930, 313, 1163, 835, 834, 837, 836, 839, 838, 202, 407, 841
    .word 407, 1129, 144, 407, 847, 1377, 1377, 1377, 1377, 408, 1179, 1364, 1384, 1380, 860, 407, 852, 852, 852, 852, 852, 852, 655, 1379
    .word -1, 853, -1, 853, 853, 853, 1155, 455, 858, 457, 972, 407, 407, 862, 861, 1246, 1381, 1246, 1381, 460, 930, -1, 864, 872
    .word 872, 871, 871, 871, 871, 871, 871, 867, 866, 460, 313, 1163, 523, 1386, -1, 876, -1, 876, 876, 876, 1176, 1368, 313, 1163
    .word 313, 1163, 523, 1166, 1126, 164, 313, 1163, 732, 890, 889, 1153, 1145, 1177, 826, 894, 894, 894, 894, 853, 897, 897, 897, 897
    .word 876, 900, 900, 900, 900, 932, 903, 903, 313, 1163, 907, 1402, 1158, 910, 930, 1275, 313, 1163, 1462, 921, 921, 164, 921, 930
    .word 930, 1422, 1159, 921, 1422, 921, 921, 921, 921, 1407, 1170, 1153, 1176, 745, 197, 930, 937, 937, 932, 937, 937, 932, 937, 937
    .word 932, 932, 932, 932, 930, 930, 932, 930, 932, 932, 930, 932, 932, 930, 932, 506, 1411, 1413, 1414, 1415, 1416, 1417, 1418, 1419
    .word 1420, 1421, 1422, 1423, 509, 1433, 965, 774, 965, 966, 965, 774, 965, 966, 965, 774, 965, 966, 774, 774, 966, 1434, 966, 966
    .word 966, 966, 966, 966, 112, 112, 112, 112, 112, 112, 112, 112, 112, 112, 112, 112, 112, 112, 112, 112, 112, 506, 187, 313
    .word 1163, 455, 23, -1, 976, 930, 164, 1153, 984, 778, 984, 1440, 984, 778, 984, 1440, 984, 778, 984, 1440, 778, 778, 1440, 1440
    .word 1440, 1440, 1440, 1440, 1440, 1442, 313, 1163, 313, 1163, 998, 998, 930, 930, 447, 1423, 1447, 1164, 998, 1423, 998, 998, 998, 998
    .word 1017, 168, 1007, 1016, 214, 215, 1184, 217, 218, 219, 221, 1214, 1007, 222, 1007, 226, 234, 1007, 258, 1007, 1016, 259, 1007, 1016
    .word 1016, 260, 1007, 1016, 1031, 435, 1025, 1030, 1260, 1184, 436, 1261, 1262, 1263, 1259, 1264, 1025, 437, 1025, 1265, 1266, 1025, 438, 1025
    .word 1030, 439, 1025, 1030, 1030, 440, 1025, 1030, 1267, 588, 1047, 707, 1041, 1046, 1345, 1184, 708, 1346, 1347, 1348, 1344, 1349, 1041, 709
    .word 1041, 1350, 1351, 1041, 710, 1041, 1046, 711, 1041, 1046, 1046, 712, 1041, 1046, 1352, 1062, 1066, 1056, 1061, 1453, 1184, 1067, 1454, 1455
    .word 1456, 1452, 1457, 1056, 1068, 1056, 1458, 1459, 1056, 1069, 1056, 1061, 1070, 1056, 1061, 1061, 1071, 1056, 1061, 1460, 313, 1163, 1070, 1452
    .word 1069, 1184, 1452, 1452, 1452, 1452, 1069, 1452, 1069, 1069, 1452, 1069, 506, 414, 1073, 414, 1129, 144, 414, 1079, 1463, 1463, 1463, 1463
    .word 415, 106, 1304, 1084, 414, 1155, 455, 1082, 457, 972, 1410, 414, 414, 313, 1163, 1190, 1173, 1087, 930, 930, 930, 930, 930, 930
    .word 107, 421, 1095, 421, 1129, 144, 421, 1101, 1471, 1471, 1471, 1471, 422, 1237, 469, 1435, 1466, 1106, 421, 1155, 455, 1104, 457, 972
    .word 421, 421
.Ltbl_rd_secondary_item:
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 71, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 71, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, 94, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 94, -1, -1, -1, -1
    .word -1, -1, -1, 1162, -1, -1, -1, -1, 1128, -1, -1, -1, -1, -1, 84, 1190, 1211, 1273, 458, 467, 617, 1356, 1370, 1374
    .word 890, 1404, 932, 961, 988, 861, 1275, 442, 1275, 861, 442, 1275, 861, 442, 442, 442, 442, 442, 861, 442, 1275, 861, 1275, 861
    .word 861, 1275, 861, 1275, 861, 442, 442, 442, 1275, 861, 1275, 861, 84, 861, 1190, 1211, 442, 1273, 458, 1275, 617, 1334, 1374, 861
    .word 890, 1404, 932, 961, 861, 84, 1190, 1211, 1273, 458, 467, 1282, 617, 1356, 1370, 1374, 890, 1404, 932, 961, 988, 1282, 861, 1275
    .word 1282, 442, 1275, 1282, 1282, 1282, 861, 442, 1275, 1282, 861, 1282, 1282, 442, 1282, 442, 1282, 442, 1282, 1282, 1282, 1282, 1282, 442
    .word 1282, 1282, 1282, 1282, 1282, 442, 1282, 861, 1282, 442, 1275, 1282, 861, 1275, 1282, 861, 1282, 861, 1275, 1282, 861, 1275, 1282, 861
    .word 1282, 442, 1282, 1282, 442, 1282, 1282, 1282, 1282, 1282, 1282, 442, 1275, 1282, 861, 1282, 1275, 1282, 861, 84, 1282, 861, 1190, 1211
    .word 442, 1273, 458, 1275, 1282, 617, 1334, 1374, 861, 890, 1404, 932, 961, 1282, 861, 1282, 1282, 84, 1190, 1211, 1252, 1273, 458, 467
    .word 617, 1356, 1370, 1374, 890, 1404, 932, 961, 988, 1252, 861, 1252, 1275, 1252, 442, 1275, 1252, 1252, 861, 1252, 442, 1275, 861, 1252
    .word 1252, 1252, 442, 1252, 442, 1252, 442, 1252, 1252, 1252, 1252, 1252, 442, 1252, 1252, 1252, 1252, 1252, 442, 861, 1252, 1252, 442, 1275
    .word 861, 1252, 1275, 861, 1252, 861, 1252, 1275, 861, 1252, 1275, 861, 1252, 1252, 442, 1252, 1252, 442, 1252, 1252, 1252, 1252, 1252, 1252
    .word 442, 1275, 861, 1252, 1252, 1275, 861, 84, 1252, 861, 1190, 1211, 1252, 442, 1273, 458, 1275, 617, 1334, 1374, 861, 890, 1404, 932
    .word 961, 1252, 861, 1252, 1252, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 129, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, 129, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, 1162, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 274, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, 274, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1162, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1162, -1, -1, -1, -1, -1
    .word 1138, 1138, -1, -1, -1, -1, 1162, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, 487, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 487, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, 499, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 499, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, 1162, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1138, -1, 1138, -1, 1138, -1
    .word 1138, -1, 1138, -1, -1, -1, -1, -1, 569, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 569, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, 581, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 581
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 595, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word 595, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 610, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, 610, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, 633, 732, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, 1150, -1, 1150, 1150, 1150, 1150, 1150, -1, -1, 1150, 1150, 1150, -1, -1, 1150, 1150, 1150, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 701, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, 701, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, 739, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 739, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 815, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, 815, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1162, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, 847, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, 847, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1162, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1162
    .word -1, 1162, -1, -1, -1, -1, -1, 1162, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, 1162, -1, -1, -1, -1, -1, -1, -1, 1162, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word 1162, -1, 23, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, 1162, -1, 1162, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1162, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1079, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, 1079, -1, -1, -1, -1, -1, -1, -1, -1, 1162, -1, -1, 1138, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, 1101, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1101, -1, -1, -1, -1
    .word -1, -1
.Ltbl_rd_tertiary_item:
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 62, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, 85, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, 104, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306
    .word 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306
    .word 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306, 1306
    .word 1306, 1306, 1306, 1306, 1306, 1367, 1367, 1367, 1367, 1367, 1367, 1406, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1406, 1367, 1367
    .word 1406, 1367, 1367, 1406, 1406, 1406, 1367, 1367, 1367, 1406, 1367, 1406, 1406, 1367, 1406, 1367, 1406, 1367, 1406, 1406, 1406, 1406, 1406, 1367
    .word 1406, 1406, 1406, 1406, 1406, 1367, 1406, 1367, 1406, 1367, 1367, 1406, 1367, 1367, 1406, 1367, 1406, 1367, 1367, 1406, 1367, 1367, 1406, 1367
    .word 1406, 1367, 1406, 1406, 1367, 1406, 1406, 1406, 1406, 1406, 1406, 1367, 1367, 1406, 1367, 1406, 1367, 1406, 1367, 1367, 1406, 1367, 1367, 1367
    .word 1367, 1367, 1367, 1367, 1406, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1367, 1406, 1367, 1406, 1406, 1406, 1406, 1406, 1306, 1406, 1406, 1406
    .word 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1306, 1406, 1306, 1406, 1306, 1406, 1406, 1306, 1306, 1406, 1306, 1406, 1406, 1406, 1306
    .word 1306, 1306, 1406, 1306, 1406, 1306, 1406, 1306, 1306, 1306, 1306, 1306, 1406, 1306, 1306, 1306, 1306, 1306, 1406, 1406, 1306, 1306, 1406, 1406
    .word 1406, 1306, 1406, 1406, 1306, 1406, 1306, 1406, 1406, 1306, 1406, 1406, 1306, 1306, 1406, 1306, 1306, 1406, 1306, 1306, 1306, 1306, 1306, 1306
    .word 1406, 1406, 1406, 1306, 1306, 1406, 1406, 1406, 1306, 1406, 1406, 1406, 1306, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406, 1406
    .word 1406, 1306, 1406, 1306, 1306, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 120, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, 192, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 265, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 335, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 441, -1, -1, -1, -1, -1
    .word 1138, 1138, -1, -1, -1, -1, 450, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, 481, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, 493, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, 513, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1138, -1, 1138, -1, 1138, -1
    .word 1138, -1, 1138, -1, -1, -1, 563, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, 575, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, 589, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 604, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, 677, -1, 677, 677, 677, 677, 677, -1, -1, 677, 677, 677, -1, -1, 677, 677, 677, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 695, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, 733, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 809, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 833, -1, -1, -1, -1, -1, -1, -1, -1, 841
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 874, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 882
    .word -1, 883, -1, -1, 1126, -1, -1, 887, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, 905, -1, -1, -1, -1, -1, -1, -1, 912, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word 973, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, 989, -1, 990, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1065, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1073, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1085, -1, -1, 1138, -1, -1, -1, -1, -1, -1
    .word -1, -1, 1095, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
    .word -1, -1
.Ltbl_rd_pattern_w:
    .byte 3, 0, 0, 2, 3, 3, 3, 0, 2, 3, 3, 3, 3, 3, 2, 3, 2, 0, 3, 0, 3, 0, 3, 0, 3, 3, 1, 0, 0, 0, 0, 0
    .byte 0, 2, 3, 3, 3, 1, 3, 3, 0, 2, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0, 3, 0, 0, 2, 3, 3, 3, 0, 2, 3, 3, 3
    .byte 3, 3, 2, 3, 0, 3, 0, 0, 2, 0, 3, 0, 3, 0, 3, 0, 0, 0, 3, 0, 3, 3, 3, 3, 3, 3, 3, 0, 3, 0, 3, 0
    .byte 3, 0, 3, 0, 3, 0, 0, 2, 0, 3, 0, 3, 0, 3, 0, 0, 0, 3, 0, 0, 3, 3, 3, 3, 3, 3, 3, 1, 3, 0, 0, 0
    .byte 0, 3, 0, 3, 3, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 3
    .byte 0, 3, 0, 3, 0, 2, 3, 0, 3, 0, 0, 2, 0, 3, 0, 3, 0, 3, 0, 0, 3, 0, 3, 3, 3, 3, 3, 3, 1, 3, 1, 3
    .byte 3, 3, 1, 2, 2, 3, 0, 3, 0, 0, 2, 3, 3, 3, 0, 2, 3, 3, 3, 3, 3, 2, 3, 0, 3, 1, 0, 1, 0, 0, 1, 0
    .byte 0, 1, 0, 1, 0, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 0, 1, 0, 1, 1, 0, 0, 0, 0, 3, 0, 0, 0, 3, 0, 0
    .byte 0, 3, 0, 0, 0, 2, 0, 0, 3, 0, 3, 0, 3, 0, 2, 3, 0, 3, 0, 0, 0, 0, 2, 3, 1, 0, 3, 0, 0, 3, 0, 0
    .byte 3, 0, 0, 0, 3, 0, 0, 3, 0, 0, 3, 0, 0, 3, 3, 3, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 3, 2, 3, 3, 3, 3, 1, 3, 3, 2, 3, 0, 3, 2, 0, 0, 0, 0, 3, 0, 0, 0, 0, 3, 3, 0
    .byte 0, 0, 3, 1, 3, 1, 1, 2, 0, 0, 0, 0, 0, 3, 2, 3, 0, 0, 2, 3, 3, 3, 2, 0, 2, 3, 3, 3, 3, 3, 3, 2
    .byte 0, 3, 0, 0, 3, 0, 0, 2, 0, 3, 0, 0, 2, 0, 3, 0, 0, 3, 0, 3, 0, 0, 2, 0, 3, 0, 3, 0, 3, 0, 0, 0
    .byte 3, 0, 3, 3, 3, 3, 3, 3, 3, 0, 0, 2, 3, 3, 3, 0, 2, 3, 3, 3, 3, 3, 2, 3, 3, 0, 3, 0, 3, 0, 3, 0
    .byte 3, 0, 0, 0, 0, 3, 0, 0, 0, 0, 3, 0, 0, 0, 0, 2, 0, 0, 0, 3, 0, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 3
    .byte 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 3, 0, 2, 3, 3, 3, 0, 0, 0, 0, 3, 2, 3, 3, 1, 3, 1, 2, 3, 0, 3, 0
    .byte 3, 0, 3, 3, 0, 3, 0, 0, 0, 2, 3, 3, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0
    .byte 0, 0, 0, 3, 3, 1, 3, 0, 0, 3, 0, 0, 3, 0, 0, 2, 0, 3, 0, 1, 0, 0, 3, 3, 0, 2, 0, 3, 0, 0, 3, 0
    .byte 0, 3, 1, 0, 0, 0, 0, 0, 0, 0, 3, 2, 0, 3, 1, 0, 3, 3, 0, 0, 3, 3, 3, 0, 2, 3, 0, 0, 0, 0, 0, 3
    .byte 0, 0, 0, 0, 0, 0, 0, 3, 2, 3, 3, 3, 3, 3, 2, 3, 3, 1, 3, 1, 0, 3, 0, 3, 0, 3, 0, 3, 0, 3, 0, 0
    .byte 2, 0, 3, 0, 3, 0, 3, 0, 0, 0, 3, 0, 3, 3, 3, 3, 3, 3, 3, 0, 3, 0, 0, 2, 0, 3, 0, 3, 0, 3, 0, 0
    .byte 3, 0, 3, 3, 3, 3, 3, 3, 3, 0, 2, 2, 0, 2, 3, 0, 3, 1, 2, 3, 3, 3, 1, 3, 2, 3, 2, 0, 0, 0, 0, 3
    .byte 0, 0, 0, 3, 0, 0, 0, 3, 1, 3, 1, 2, 3, 1, 3, 3, 0, 0, 2, 3, 3, 3, 0, 2, 3, 3, 3, 3, 3, 2, 3, 3
    .byte 3, 0, 0, 0, 0, 0, 3, 0, 2, 3, 0, 3, 0, 3, 0, 3, 0, 3, 0, 3, 1, 3, 0, 3, 0, 0, 2, 0, 3, 0, 3, 0
    .byte 3, 0, 0, 0, 3, 0, 3, 3, 3, 3, 3, 3, 3, 0, 3, 0, 0, 2, 0, 3, 0, 3, 0, 3, 0, 0, 0, 0, 0, 0, 3, 0
    .byte 3, 3, 3, 3, 3, 3, 2, 1, 3, 0, 3, 0, 0, 2, 0, 3, 0, 3, 0, 3, 0, 0, 0, 3, 0, 3, 3, 3, 3, 3, 3, 3
    .byte 2, 3, 3, 0, 3, 0, 0, 2, 0, 3, 0, 3, 0, 3, 0, 0, 0, 0, 0, 0, 3, 0, 3, 3, 3, 3, 3, 3, 2, 0, 3, 0
    .byte 0, 2, 3, 3, 3, 0, 2, 3, 3, 3, 3, 3, 2, 3, 0, 0, 0, 0, 3, 0, 2, 0, 0, 3, 0, 3, 0, 3, 0, 3, 0, 3
    .byte 0, 3, 0, 0, 0, 3, 0, 3, 0, 3, 0, 2, 0, 0, 0, 2, 0, 3, 3, 0, 3, 0, 3, 0, 2, 0, 0, 3, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 3, 3, 0, 0, 2, 3, 3, 3, 0, 2, 3, 3, 3, 3, 3, 2, 3, 3, 0, 3
    .byte 0, 0, 2, 0, 3, 0, 3, 0, 3, 0, 0, 0, 0, 0, 3, 0, 3, 3, 3, 3, 3, 3, 1, 0, 0, 3, 3, 0, 2, 0, 3, 0
    .byte 0, 3, 0, 0, 0, 0, 3, 2, 3, 0, 0, 2, 3, 3, 3, 0, 2, 3, 3, 3, 3, 3, 2, 3, 3, 0, 3, 0, 0, 2, 0, 3
    .byte 0, 3, 0, 3, 0, 0, 0, 0, 0, 0, 3, 0, 3, 3, 3, 3, 3, 3, 3, 2, 0, 3, 0, 0, 3, 0, 0, 2, 0, 2, 3, 0
    .byte 0, 0, 3, 0, 0, 0, 3, 0, 0, 0, 2, 0, 0, 0, 0, 2, 3, 0, 0, 3, 0, 0, 3, 0, 0, 2, 0, 3, 0, 0, 3, 0
    .byte 0, 3, 0, 0, 2, 0, 0, 3, 0, 0, 0, 3, 0, 0, 0, 3, 0, 0, 0, 2, 0, 3, 0, 0, 3, 0, 0, 2, 0, 3, 0, 0
    .byte 3, 0, 0, 2, 0, 3, 0, 0, 3, 0, 0, 3, 0, 0, 2, 0, 3, 0, 0, 3, 0, 0, 3, 0, 0, 3, 0, 0, 2, 3, 3, 3
    .byte 0, 2, 3, 3, 3, 3, 3, 2, 0, 0, 3, 2, 3, 0, 3, 0, 0, 3, 0, 3, 0, 3, 0, 0, 0, 3, 0, 3, 0, 0, 2, 0
    .byte 3, 0, 3, 0, 3, 0, 0, 3, 0, 3, 3, 3, 3, 3, 3, 2, 1, 0, 3, 0, 3, 0, 0, 2, 2, 0, 0, 1, 0, 3, 0, 3
    .byte 0, 0, 0, 0, 3, 3, 1, 0, 3, 0, 3, 0, 3, 3, 3, 0, 3, 0, 0, 2, 0, 3, 0, 3, 0, 3, 0, 0, 0, 0, 0, 3
    .byte 3, 0, 3, 0, 3, 0, 2, 2, 3, 0, 3, 0, 3, 0, 0, 3, 3, 3, 3, 3, 3, 0, 3, 0, 0, 0, 0, 3, 1, 0, 3, 3
    .byte 0, 3, 0, 3, 0, 3, 0, 2, 0, 3, 3, 1, 3, 2, 3, 0, 3, 0, 3, 0, 3, 3, 3, 1, 3, 1, 2, 3, 0, 1, 3, 1
    .byte 0, 0, 3, 2, 3, 0, 0, 3, 0, 3, 0, 0, 3, 0, 3, 0, 0, 3, 0, 3, 0, 0, 3, 0, 3, 1, 3, 2, 3, 3, 1, 3
    .byte 3, 1, 0, 3, 0, 0, 2, 3, 3, 3, 0, 2, 3, 3, 3, 3, 3, 2, 3, 1, 1, 1, 0, 2, 3, 0, 0, 3, 0, 0, 3, 0
    .byte 0, 2, 0, 0, 2, 3, 2, 1, 3, 0, 3, 3, 0, 1, 3, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0, 0, 3, 0
    .byte 0, 0, 3, 0, 0, 0, 3, 0, 0, 0, 2, 0, 0, 2, 3, 0, 3, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 3, 0, 3, 1, 3, 0, 3, 0, 1, 0, 1, 3, 0, 0, 0, 3, 0, 0, 0, 3, 0, 0, 0, 2, 0, 0, 3
    .byte 0, 3, 0, 3, 0, 3, 3, 1, 3, 1, 0, 2, 3, 3, 2, 3, 2, 0, 2, 3, 3, 3, 3, 3, 3, 0, 0, 0, 0, 0, 3, 0
    .byte 0, 0, 0, 0, 3, 0, 0, 0, 0, 2, 0, 0, 3, 0, 0, 0, 3, 0, 0, 0, 3, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0
    .byte 3, 0, 0, 0, 0, 2, 0, 0, 3, 0, 0, 0, 3, 0, 0, 0, 0, 0, 3, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 3, 0
    .byte 0, 0, 0, 2, 0, 0, 3, 0, 0, 0, 3, 0, 0, 0, 0, 3, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 3, 0, 0, 0, 0
    .byte 2, 0, 0, 3, 0, 0, 0, 3, 0, 0, 0, 0, 3, 1, 1, 0, 0, 3, 3, 0, 2, 0, 3, 0, 0, 3, 0, 0, 0, 3, 0, 3
    .byte 0, 0, 2, 0, 3, 0, 3, 0, 3, 0, 0, 0, 3, 0, 3, 3, 3, 3, 2, 3, 3, 3, 1, 0, 3, 0, 2, 2, 3, 1, 3, 1
    .byte 0, 3, 0, 3, 0, 0, 2, 0, 3, 0, 3, 0, 3, 0, 0, 0, 0, 0, 3, 0, 3, 3, 3, 3, 3, 3
.Ltbl_rd_pattern_h:
    .byte 2, 0, 0, 3, 2, 2, 3, 0, 1, 3, 3, 1, 3, 2, 2, 3, 2, 0, 1, 0, 3, 0, 2, 0, 3, 3, 3, 0, 0, 0, 0, 0
    .byte 0, 3, 2, 2, 3, 2, 1, 3, 0, 1, 2, 3, 3, 1, 3, 2, 3, 3, 3, 0, 2, 0, 0, 3, 2, 2, 3, 0, 1, 3, 3, 1
    .byte 3, 2, 2, 3, 0, 2, 0, 0, 1, 0, 1, 0, 3, 0, 1, 0, 0, 0, 2, 0, 3, 2, 3, 3, 1, 3, 1, 0, 3, 0, 2, 0
    .byte 3, 0, 3, 0, 2, 0, 0, 1, 0, 1, 0, 3, 0, 1, 0, 0, 0, 2, 0, 0, 3, 2, 3, 3, 1, 3, 3, 14, 3, 0, 0, 0
    .byte 0, 3, 0, 3, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 1
    .byte 0, 3, 0, 2, 0, 2, 3, 0, 2, 0, 0, 1, 0, 1, 0, 3, 0, 1, 0, 0, 2, 0, 3, 2, 3, 3, 1, 3, 3, 2, 2, 3
    .byte 2, 3, 2, 2, 3, 3, 0, 2, 0, 0, 3, 2, 2, 3, 0, 1, 3, 3, 1, 3, 2, 2, 3, 0, 3, 2, 0, 2, 0, 0, 2, 0
    .byte 0, 2, 0, 2, 0, 0, 2, 0, 2, 0, 2, 0, 2, 0, 2, 0, 0, 2, 0, 2, 2, 0, 0, 0, 0, 1, 0, 0, 0, 3, 0, 0
    .byte 0, 2, 0, 0, 0, 2, 0, 0, 1, 0, 3, 0, 2, 0, 2, 3, 0, 3, 0, 0, 0, 0, 2, 3, 15, 0, 1, 0, 0, 3, 0, 0
    .byte 2, 0, 0, 0, 1, 0, 0, 3, 0, 0, 2, 0, 0, 3, 3, 3, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 1, 3, 2, 3, 2, 3, 3, 3, 3, 3, 3, 0, 2, 3, 0, 0, 0, 0, 3, 0, 0, 0, 0, 3, 3, 0
    .byte 0, 0, 3, 3, 3, 3, 3, 2, 0, 0, 0, 0, 0, 3, 2, 3, 0, 0, 3, 2, 2, 3, 2, 0, 1, 3, 3, 1, 3, 2, 3, 2
    .byte 0, 1, 0, 0, 3, 0, 0, 2, 0, 1, 0, 0, 2, 0, 1, 0, 0, 3, 0, 2, 0, 0, 1, 0, 1, 0, 3, 0, 1, 0, 0, 0
    .byte 2, 0, 3, 2, 3, 3, 1, 3, 2, 0, 0, 3, 2, 2, 3, 0, 1, 3, 3, 1, 3, 2, 2, 3, 1, 0, 3, 0, 3, 0, 3, 0
    .byte 1, 0, 0, 0, 0, 3, 0, 0, 0, 0, 2, 0, 0, 0, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 2
    .byte 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 3, 0, 3, 3, 2, 3, 0, 0, 0, 0, 2, 3, 3, 3, 3, 3, 3, 2, 1, 0, 3, 0
    .byte 2, 0, 3, 3, 0, 3, 0, 0, 0, 2, 3, 3, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0
    .byte 0, 0, 0, 3, 3, 2, 1, 0, 0, 3, 0, 0, 2, 0, 0, 2, 0, 3, 0, 2, 0, 0, 3, 3, 0, 2, 0, 1, 0, 0, 3, 0
    .byte 0, 3, 13, 0, 0, 0, 0, 0, 0, 0, 3, 3, 0, 3, 14, 0, 2, 3, 0, 0, 2, 2, 3, 0, 2, 3, 0, 0, 0, 0, 0, 3
    .byte 0, 0, 0, 0, 0, 0, 0, 3, 3, 2, 3, 3, 3, 2, 3, 3, 3, 3, 3, 3, 0, 1, 0, 3, 0, 2, 0, 3, 0, 2, 0, 0
    .byte 1, 0, 1, 0, 3, 0, 1, 0, 0, 0, 2, 0, 3, 2, 3, 3, 1, 3, 3, 0, 2, 0, 0, 1, 0, 1, 0, 3, 0, 1, 0, 0
    .byte 2, 0, 3, 2, 3, 3, 1, 3, 2, 0, 1, 2, 0, 2, 3, 0, 3, 14, 3, 2, 3, 2, 3, 3, 3, 2, 3, 0, 0, 0, 0, 3
    .byte 0, 0, 0, 3, 0, 0, 0, 3, 3, 3, 3, 2, 3, 2, 3, 2, 0, 0, 3, 2, 2, 3, 0, 1, 3, 3, 1, 3, 2, 2, 3, 3
    .byte 3, 0, 0, 0, 0, 0, 3, 0, 2, 2, 0, 3, 0, 2, 0, 3, 0, 3, 0, 3, 2, 3, 0, 2, 0, 0, 1, 0, 1, 0, 3, 0
    .byte 1, 0, 0, 0, 2, 0, 3, 2, 3, 3, 1, 3, 3, 0, 2, 0, 0, 1, 0, 1, 0, 3, 0, 1, 0, 0, 0, 0, 0, 0, 2, 0
    .byte 3, 2, 3, 3, 1, 3, 1, 3, 3, 0, 2, 0, 0, 1, 0, 1, 0, 3, 0, 1, 0, 0, 0, 2, 0, 3, 2, 3, 3, 1, 3, 3
    .byte 2, 2, 3, 0, 2, 0, 0, 1, 0, 1, 0, 3, 0, 1, 0, 0, 0, 0, 0, 0, 2, 0, 3, 2, 3, 3, 1, 3, 2, 0, 2, 0
    .byte 0, 3, 2, 2, 3, 0, 1, 3, 3, 1, 3, 2, 2, 3, 0, 0, 0, 0, 2, 0, 1, 0, 0, 1, 0, 3, 0, 2, 0, 1, 0, 3
    .byte 0, 2, 0, 0, 0, 1, 0, 3, 0, 2, 0, 2, 0, 0, 0, 2, 0, 2, 1, 0, 3, 0, 2, 0, 2, 0, 0, 3, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 3, 2, 0, 0, 3, 2, 2, 3, 0, 1, 3, 3, 1, 3, 2, 2, 3, 3, 0, 2
    .byte 0, 0, 1, 0, 1, 0, 3, 0, 1, 0, 0, 0, 0, 0, 2, 0, 3, 2, 3, 3, 1, 3, 2, 0, 0, 3, 3, 0, 2, 0, 1, 0
    .byte 0, 3, 0, 0, 0, 0, 3, 1, 2, 0, 0, 3, 2, 2, 3, 0, 1, 3, 3, 1, 3, 2, 2, 1, 3, 0, 2, 0, 0, 1, 0, 1
    .byte 0, 3, 0, 1, 0, 0, 0, 0, 0, 0, 2, 0, 3, 2, 3, 3, 1, 3, 3, 2, 0, 1, 0, 0, 3, 0, 0, 2, 0, 2, 1, 0
    .byte 0, 0, 3, 0, 0, 0, 2, 0, 0, 0, 2, 0, 0, 0, 0, 1, 1, 0, 0, 3, 0, 0, 2, 0, 0, 2, 0, 1, 0, 0, 3, 0
    .byte 0, 2, 0, 0, 2, 0, 0, 1, 0, 0, 0, 3, 0, 0, 0, 2, 0, 0, 0, 2, 0, 1, 0, 0, 3, 0, 0, 2, 0, 1, 0, 0
    .byte 3, 0, 0, 2, 0, 1, 0, 0, 3, 0, 0, 2, 0, 0, 2, 0, 1, 0, 0, 3, 0, 0, 2, 0, 0, 2, 0, 0, 3, 2, 2, 3
    .byte 0, 1, 3, 3, 1, 3, 2, 2, 0, 0, 3, 2, 1, 0, 3, 0, 0, 1, 0, 3, 0, 2, 0, 0, 0, 3, 0, 2, 0, 0, 1, 0
    .byte 1, 0, 3, 0, 1, 0, 0, 2, 0, 3, 2, 3, 3, 1, 3, 2, 2, 0, 1, 0, 3, 0, 0, 2, 2, 0, 0, 2, 0, 1, 0, 3
    .byte 0, 0, 0, 0, 3, 3, 16, 0, 3, 0, 3, 0, 3, 3, 3, 0, 2, 0, 0, 1, 0, 1, 0, 3, 0, 1, 0, 0, 0, 0, 0, 2
    .byte 1, 0, 3, 0, 2, 0, 2, 2, 1, 0, 3, 0, 2, 0, 0, 3, 2, 3, 3, 1, 3, 0, 3, 0, 0, 0, 0, 3, 2, 0, 2, 3
    .byte 0, 1, 0, 3, 0, 2, 0, 2, 0, 3, 3, 13, 2, 2, 1, 0, 3, 0, 2, 0, 3, 3, 3, 16, 3, 16, 2, 3, 0, 3, 3, 17
    .byte 0, 0, 3, 3, 3, 0, 0, 1, 0, 3, 0, 0, 1, 0, 3, 0, 0, 1, 0, 3, 0, 0, 1, 0, 3, 15, 1, 2, 3, 3, 3, 3
    .byte 3, 15, 0, 2, 0, 0, 3, 2, 2, 3, 0, 1, 3, 3, 1, 3, 2, 2, 3, 2, 2, 2, 0, 3, 1, 0, 0, 3, 0, 0, 2, 0
    .byte 0, 2, 0, 0, 3, 3, 1, 3, 1, 0, 3, 3, 0, 3, 2, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0, 0, 1, 0
    .byte 0, 0, 3, 0, 0, 0, 2, 0, 0, 0, 2, 0, 0, 2, 1, 0, 3, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 3, 0, 3, 14, 3, 0, 3, 0, 2, 0, 3, 1, 0, 0, 0, 3, 0, 0, 0, 2, 0, 0, 0, 2, 0, 0, 1
    .byte 0, 3, 0, 2, 0, 2, 3, 13, 3, 14, 0, 3, 2, 2, 2, 3, 2, 0, 1, 3, 3, 1, 3, 2, 2, 0, 0, 0, 0, 0, 3, 0
    .byte 0, 0, 0, 0, 3, 0, 0, 0, 0, 2, 0, 0, 1, 0, 0, 0, 3, 0, 0, 0, 2, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0
    .byte 3, 0, 0, 0, 0, 2, 0, 0, 1, 0, 0, 0, 3, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 3, 0
    .byte 0, 0, 0, 2, 0, 0, 1, 0, 0, 0, 3, 0, 0, 0, 0, 2, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 3, 0, 0, 0, 0
    .byte 2, 0, 0, 1, 0, 0, 0, 3, 0, 0, 0, 0, 3, 19, 2, 0, 0, 3, 3, 0, 2, 0, 1, 0, 0, 3, 0, 0, 0, 3, 0, 2
    .byte 0, 0, 1, 0, 1, 0, 3, 0, 1, 0, 0, 0, 2, 0, 3, 2, 3, 3, 2, 1, 3, 3, 14, 0, 3, 0, 3, 3, 3, 3, 3, 3
    .byte 0, 3, 0, 2, 0, 0, 1, 0, 1, 0, 3, 0, 1, 0, 0, 0, 0, 0, 2, 0, 3, 2, 3, 3, 1, 3
.Ltbl_rd_station_13:
    .byte 0, 0, 1, 2, 3, 4, 5, 6, 7, 7, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.Ltbl_rd_station_name:
    .byte 0, 1, 2, 3, 4, 5, 6, 7
.Ltbl_rd_is_special_15:
    .byte 1, 1, 1, 1, 1, 1, 1, 1
.Ltbl_rd_is_cooking_16:
    .byte 1, 1, 1, 1

.section .note.GNU-stack,"",@progbits
