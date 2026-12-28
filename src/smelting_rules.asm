.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl smelt_fuel_ticks
    .type smelt_fuel_ticks, @function
smelt_fuel_ticks:
    cmp rdi, 18
    jae .Lout_smelt_fuel_ticks
    lea rdx, [rip + .Ltbl_smelt_fuel_ticks]
    movzx eax, word ptr [rdx + rdi*2]
    ret
.Lout_smelt_fuel_ticks:
    xor eax, eax
    ret

    .globl smelt_is_fuel
    .type smelt_is_fuel, @function
smelt_is_fuel:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call smelt_fuel_ticks
    cmp rax, 0
    jle .Lelse_smelt_is_fuel_3
    mov rax, 1
    jmp .Lret_smelt_is_fuel_2
.Lelse_smelt_is_fuel_3:
    xor eax, eax
.Lret_smelt_is_fuel_2:
    pop rbx
    ret

    .globl smelt_fuel_tier
    .type smelt_fuel_tier, @function
smelt_fuel_tier:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov rdi, rbx
    call smelt_fuel_ticks
    mov r12, rax
    cmp r12, 0
    jg .Lelse_smelt_fuel_tier_5
    xor eax, eax
    jmp .Lret_smelt_fuel_tier_4
.Lelse_smelt_fuel_tier_5:
    cmp r12, 300
    jge .Lelse_smelt_fuel_tier_6
    mov rax, 1
    jmp .Lret_smelt_fuel_tier_4
.Lelse_smelt_fuel_tier_6:
    cmp r12, 2000
    jg .Lelse_smelt_fuel_tier_7
    mov rax, 2
    jmp .Lret_smelt_fuel_tier_4
.Lelse_smelt_fuel_tier_7:
    mov rax, 3
.Lret_smelt_fuel_tier_4:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl smelt_fuel_score
    .type smelt_fuel_score, @function
smelt_fuel_score:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov rdi, rbx
    call smelt_fuel_ticks
    mov r12, rax
    cmp r12, 0
    jg .Lelse_smelt_fuel_score_9
    xor eax, eax
    jmp .Lret_smelt_fuel_score_8
.Lelse_smelt_fuel_score_9:
    mov rax, r12
    mov r10, 100
    cqo
    idiv r10
.Lret_smelt_fuel_score_8:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl smelt_cook_ticks
    .type smelt_cook_ticks, @function
smelt_cook_ticks:
    cmp rdi, 0
    jge .Lelse_smelt_cook_ticks_11
    xor eax, eax
    jmp .Lret_smelt_cook_ticks_10
.Lelse_smelt_cook_ticks_11:
    cmp rdi, 27
    jle .Lelse_smelt_cook_ticks_12
    xor eax, eax
    jmp .Lret_smelt_cook_ticks_10
.Lelse_smelt_cook_ticks_12:
    mov rax, 200
.Lret_smelt_cook_ticks_10:
    ret

    .globl smelt_is_ore
    .type smelt_is_ore, @function
smelt_is_ore:
    cmp rdi, 28
    jae .Lout_smelt_is_ore
    lea rdx, [rip + .Ltbl_smelt_is_ore]
    movzx eax, byte ptr [rdx + rdi]
    ret
.Lout_smelt_is_ore:
    xor eax, eax
    ret

    .globl smelt_blast_ok
    .type smelt_blast_ok, @function
smelt_blast_ok:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call smelt_is_ore
.Lret_smelt_blast_ok_14:
    pop rbx
    ret

    .globl smelt_is_food
    .type smelt_is_food, @function
smelt_is_food:
    lea rax, [rdi - 13]
    cmp rax, 12
    jae .Lout_smelt_is_food
    lea rdx, [rip + .Ltbl_smelt_is_food]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_smelt_is_food:
    xor eax, eax
    ret

    .globl smelt_smoker_ok
    .type smelt_smoker_ok, @function
smelt_smoker_ok:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call smelt_is_food
.Lret_smelt_smoker_ok_16:
    pop rbx
    ret

    .globl smelt_preferred_station
    .type smelt_preferred_station, @function
smelt_preferred_station:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call smelt_is_ore
    cmp rax, 0
    je .Lelse_smelt_preferred_station_18
    mov rax, 1
    jmp .Lret_smelt_preferred_station_17
.Lelse_smelt_preferred_station_18:
    mov rdi, rbx
    call smelt_is_food
    cmp rax, 0
    je .Lelse_smelt_preferred_station_19
    mov rax, 2
    jmp .Lret_smelt_preferred_station_17
.Lelse_smelt_preferred_station_19:
    mov rdi, rbx
    call smelt_cook_ticks
    cmp rax, 0
    jle .Lelse_smelt_preferred_station_20
    xor eax, eax
    jmp .Lret_smelt_preferred_station_17
.Lelse_smelt_preferred_station_20:
    mov rax, -1
.Lret_smelt_preferred_station_17:
    pop rbx
    ret

    .globl smelt_kind_allowed
    .type smelt_kind_allowed, @function
smelt_kind_allowed:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    cmp rbx, 0
    jne .Lelse_smelt_kind_allowed_22
    mov rdi, r12
    call smelt_cook_ticks
    cmp rax, 0
    jle .Lelse_smelt_kind_allowed_23
    mov rax, 1
    jmp .Lret_smelt_kind_allowed_21
.Lelse_smelt_kind_allowed_23:
    xor eax, eax
    jmp .Lret_smelt_kind_allowed_21
.Lelse_smelt_kind_allowed_22:
    cmp rbx, 1
    jne .Lelse_smelt_kind_allowed_24
    mov rdi, r12
    call smelt_blast_ok
    jmp .Lret_smelt_kind_allowed_21
.Lelse_smelt_kind_allowed_24:
    cmp rbx, 2
    jne .Lelse_smelt_kind_allowed_25
    mov rdi, r12
    call smelt_smoker_ok
    jmp .Lret_smelt_kind_allowed_21
.Lelse_smelt_kind_allowed_25:
    xor eax, eax
.Lret_smelt_kind_allowed_21:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl smelt_speed_pct
    .type smelt_speed_pct, @function
smelt_speed_pct:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    cmp rbx, 1
    sete al
    movzx eax, al
    push rax
    mov rdi, r12
    sub rsp, 8
    call smelt_blast_ok
    add rsp, 8
    cmp rax, 0
    setne al
    movzx eax, al
    mov rcx, rax
    pop rax
    and eax, ecx
    test rax, rax
    jz .Lelse_smelt_speed_pct_27
    mov rax, 50
    jmp .Lret_smelt_speed_pct_26
.Lelse_smelt_speed_pct_27:
    cmp rbx, 2
    sete al
    movzx eax, al
    push rax
    mov rdi, r12
    sub rsp, 8
    call smelt_smoker_ok
    add rsp, 8
    cmp rax, 0
    setne al
    movzx eax, al
    mov rcx, rax
    pop rax
    and eax, ecx
    test rax, rax
    jz .Lelse_smelt_speed_pct_28
    mov rax, 50
    jmp .Lret_smelt_speed_pct_26
.Lelse_smelt_speed_pct_28:
    mov rax, 100
.Lret_smelt_speed_pct_26:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl smelt_kind_speed_factor
    .type smelt_kind_speed_factor, @function
smelt_kind_speed_factor:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    mov rsi, r12
    call smelt_speed_pct
    cmp rax, 50
    jne .Lelse_smelt_kind_speed_factor_30
    mov rax, 2
    jmp .Lret_smelt_kind_speed_factor_29
.Lelse_smelt_kind_speed_factor_30:
    mov rax, 1
.Lret_smelt_kind_speed_factor_29:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl smelt_cook_time
    .type smelt_cook_time, @function
smelt_cook_time:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call smelt_cook_ticks
    mov r13, rax
    cmp r13, 0
    jg .Lelse_smelt_cook_time_32
    xor eax, eax
    jmp .Lret_smelt_cook_time_31
.Lelse_smelt_cook_time_32:
    mov rdi, r12
    mov rsi, rbx
    call smelt_speed_pct
    mov r14, rax
    mov rax, r13
    imul rax, r14
    mov r10, 100
    cqo
    idiv r10
.Lret_smelt_cook_time_31:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl smelt_output_id
    .type smelt_output_id, @function
smelt_output_id:
    cmp rdi, 28
    jae .Lout_smelt_output_id
    lea rdx, [rip + .Ltbl_smelt_output_id]
    movsx rax, byte ptr [rdx + rdi]
    ret
.Lout_smelt_output_id:
    mov rax, -1
    ret

    .globl smelt_recipe_valid
    .type smelt_recipe_valid, @function
smelt_recipe_valid:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call smelt_output_id
    cmp rax, 0
    jge .Lelse_smelt_recipe_valid_35
    xor eax, eax
    jmp .Lret_smelt_recipe_valid_34
.Lelse_smelt_recipe_valid_35:
    mov rax, 1
.Lret_smelt_recipe_valid_34:
    pop rbx
    ret

    .globl smelt_output_count
    .type smelt_output_count, @function
smelt_output_count:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call smelt_recipe_valid
    cmp rax, 0
    jne .Lelse_smelt_output_count_37
    xor eax, eax
    jmp .Lret_smelt_output_count_36
.Lelse_smelt_output_count_37:
    cmp r12, 0
    jg .Lelse_smelt_output_count_38
    xor eax, eax
    jmp .Lret_smelt_output_count_36
.Lelse_smelt_output_count_38:
    mov rax, r12
.Lret_smelt_output_count_36:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl smelt_xp_tenths
    .type smelt_xp_tenths, @function
smelt_xp_tenths:
    cmp rdi, 28
    jae .Lout_smelt_xp_tenths
    lea rdx, [rip + .Ltbl_smelt_xp_tenths]
    movzx eax, byte ptr [rdx + rdi]
    ret
.Lout_smelt_xp_tenths:
    xor eax, eax
    ret

    .globl smelt_xp_for_count
    .type smelt_xp_for_count, @function
smelt_xp_for_count:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    cmp r12, 0
    jg .Lelse_smelt_xp_for_count_41
    xor eax, eax
    jmp .Lret_smelt_xp_for_count_40
.Lelse_smelt_xp_for_count_41:
    mov rdi, rbx
    call smelt_xp_tenths
    imul rax, r12
.Lret_smelt_xp_for_count_40:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl smelt_xp_orbs
    .type smelt_xp_orbs, @function
smelt_xp_orbs:
    cmp rdi, 0
    jg .Lelse_smelt_xp_orbs_43
    xor eax, eax
    jmp .Lret_smelt_xp_orbs_42
.Lelse_smelt_xp_orbs_43:
    mov rax, rdi
    add rax, 9
    mov r10, 10
    cqo
    idiv r10
.Lret_smelt_xp_orbs_42:
    ret

    .globl smelt_can_start
    .type smelt_can_start, @function
smelt_can_start:
    mov r8, rdx
    mov r9, rcx
    cmp rdi, 0
    jg .Lelse_smelt_can_start_45
    xor eax, eax
    jmp .Lret_smelt_can_start_44
.Lelse_smelt_can_start_45:
    cmp rsi, r8
    jl .Lelse_smelt_can_start_46
    xor eax, eax
    jmp .Lret_smelt_can_start_44
.Lelse_smelt_can_start_46:
    cmp r9, 0
    jg .Lelse_smelt_can_start_47
    xor eax, eax
    jmp .Lret_smelt_can_start_44
.Lelse_smelt_can_start_47:
    mov rax, 1
.Lret_smelt_can_start_44:
    ret

    .globl smelt_fuel_crafts
    .type smelt_fuel_crafts, @function
smelt_fuel_crafts:
    cmp rdi, 0
    jg .Lelse_smelt_fuel_crafts_49
    xor eax, eax
    jmp .Lret_smelt_fuel_crafts_48
.Lelse_smelt_fuel_crafts_49:
    cmp rsi, 0
    jg .Lelse_smelt_fuel_crafts_50
    xor eax, eax
    jmp .Lret_smelt_fuel_crafts_48
.Lelse_smelt_fuel_crafts_50:
    mov rax, rdi
    mov r10, rsi
    cqo
    idiv r10
.Lret_smelt_fuel_crafts_48:
    ret

    .globl smelt_fuel_leftover
    .type smelt_fuel_leftover, @function
smelt_fuel_leftover:
    cmp rdi, 0
    jg .Lelse_smelt_fuel_leftover_52
    xor eax, eax
    jmp .Lret_smelt_fuel_leftover_51
.Lelse_smelt_fuel_leftover_52:
    cmp rsi, 0
    jg .Lelse_smelt_fuel_leftover_53
    xor eax, eax
    jmp .Lret_smelt_fuel_leftover_51
.Lelse_smelt_fuel_leftover_53:
    mov rax, rdi
    mov r10, rsi
    cqo
    idiv r10
    mov rax, rdx
.Lret_smelt_fuel_leftover_51:
    ret

    .globl smelt_fuel_needed
    .type smelt_fuel_needed, @function
smelt_fuel_needed:
    cmp rdi, 0
    jg .Lelse_smelt_fuel_needed_55
    xor eax, eax
    jmp .Lret_smelt_fuel_needed_54
.Lelse_smelt_fuel_needed_55:
    cmp rsi, 0
    jg .Lelse_smelt_fuel_needed_56
    xor eax, eax
    jmp .Lret_smelt_fuel_needed_54
.Lelse_smelt_fuel_needed_56:
    mov rax, rdi
    add rax, rsi
    sub rax, 1
    mov r10, rsi
    cqo
    idiv r10
.Lret_smelt_fuel_needed_54:
    ret

    .globl smelt_fuel_blocks
    .type smelt_fuel_blocks, @function
smelt_fuel_blocks:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    cmp rbx, 0
    jg .Lelse_smelt_fuel_blocks_58
    xor eax, eax
    jmp .Lret_smelt_fuel_blocks_57
.Lelse_smelt_fuel_blocks_58:
    cmp r12, 0
    jg .Lelse_smelt_fuel_blocks_59
    xor eax, eax
    jmp .Lret_smelt_fuel_blocks_57
.Lelse_smelt_fuel_blocks_59:
    mov r14, rbx
    imul r14, r12
    mov rdi, r14
    mov rsi, r13
    call smelt_fuel_needed
.Lret_smelt_fuel_blocks_57:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl smelt_fuel_efficiency
    .type smelt_fuel_efficiency, @function
smelt_fuel_efficiency:
    cmp rdi, 0
    jg .Lelse_smelt_fuel_efficiency_61
    xor eax, eax
    jmp .Lret_smelt_fuel_efficiency_60
.Lelse_smelt_fuel_efficiency_61:
    cmp rsi, 0
    jg .Lelse_smelt_fuel_efficiency_62
    xor eax, eax
    jmp .Lret_smelt_fuel_efficiency_60
.Lelse_smelt_fuel_efficiency_62:
    mov rax, rdi
    imul rax, rax, 100
    mov r10, rsi
    cqo
    idiv r10
.Lret_smelt_fuel_efficiency_60:
    ret

    .globl smelt_ticks_needed
    .type smelt_ticks_needed, @function
smelt_ticks_needed:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    cmp r12, 0
    jg .Lelse_smelt_ticks_needed_64
    xor eax, eax
    jmp .Lret_smelt_ticks_needed_63
.Lelse_smelt_ticks_needed_64:
    mov rdi, rbx
    mov rsi, r13
    call smelt_cook_time
    mov r14, rax
    cmp r14, 0
    jg .Lelse_smelt_ticks_needed_65
    xor eax, eax
    jmp .Lret_smelt_ticks_needed_63
.Lelse_smelt_ticks_needed_65:
    mov rax, r14
    imul rax, r12
.Lret_smelt_ticks_needed_63:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl smelt_remaining_ticks
    .type smelt_remaining_ticks, @function
smelt_remaining_ticks:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov rdi, r12
    mov rsi, r13
    call smelt_cook_time
    mov r14, rax
    cmp r14, 0
    jg .Lelse_smelt_remaining_ticks_67
    xor eax, eax
    jmp .Lret_smelt_remaining_ticks_66
.Lelse_smelt_remaining_ticks_67:
    cmp rbx, 0
    jge .Lelse_smelt_remaining_ticks_68
    xor ebx, ebx
.Lelse_smelt_remaining_ticks_68:
    cmp rbx, r14
    jl .Lelse_smelt_remaining_ticks_69
    xor eax, eax
    jmp .Lret_smelt_remaining_ticks_66
.Lelse_smelt_remaining_ticks_69:
    mov rax, r14
    sub rax, rbx
.Lret_smelt_remaining_ticks_66:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl smelt_lit_percent
    .type smelt_lit_percent, @function
smelt_lit_percent:
    cmp rsi, 0
    jg .Lelse_smelt_lit_percent_71
    xor eax, eax
    jmp .Lret_smelt_lit_percent_70
.Lelse_smelt_lit_percent_71:
    cmp rdi, 0
    jg .Lelse_smelt_lit_percent_72
    xor eax, eax
    jmp .Lret_smelt_lit_percent_70
.Lelse_smelt_lit_percent_72:
    cmp rdi, rsi
    jle .Lelse_smelt_lit_percent_73
    mov rdi, rsi
.Lelse_smelt_lit_percent_73:
    mov r11, rax
    mov r8, rdi
    imul r8, r8, 100
    mov rax, r8
    mov r10, rsi
    cqo
    idiv r10
    mov r8, rax
    mov rax, r11
    mov rax, r8
.Lret_smelt_lit_percent_70:
    ret

    .globl smelt_cook_progress_pct
    .type smelt_cook_progress_pct, @function
smelt_cook_progress_pct:
    cmp rsi, 0
    jg .Lelse_smelt_cook_progress_pct_75
    xor eax, eax
    jmp .Lret_smelt_cook_progress_pct_74
.Lelse_smelt_cook_progress_pct_75:
    cmp rdi, 0
    jg .Lelse_smelt_cook_progress_pct_76
    xor eax, eax
    jmp .Lret_smelt_cook_progress_pct_74
.Lelse_smelt_cook_progress_pct_76:
    cmp rdi, rsi
    jle .Lelse_smelt_cook_progress_pct_77
    mov rdi, rsi
.Lelse_smelt_cook_progress_pct_77:
    mov r11, rax
    mov r8, rdi
    imul r8, r8, 100
    mov rax, r8
    mov r10, rsi
    cqo
    idiv r10
    mov r8, rax
    mov rax, r11
    mov rax, r8
.Lret_smelt_cook_progress_pct_74:
    ret

    .globl smelt_cook_step
    .type smelt_cook_step, @function
smelt_cook_step:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, r12
    call smelt_cook_ticks
    cmp rax, 0
    jg .Lelse_smelt_cook_step_79
    xor eax, eax
    jmp .Lret_smelt_cook_step_78
.Lelse_smelt_cook_step_79:
    mov rdi, rbx
    mov rsi, r12
    call smelt_speed_pct
    cmp rax, 50
    jne .Lelse_smelt_cook_step_80
    mov rax, 4
    jmp .Lret_smelt_cook_step_78
.Lelse_smelt_cook_step_80:
    mov rax, 2
.Lret_smelt_cook_step_78:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl smelt_cook_after_tick
    .type smelt_cook_after_tick, @function
smelt_cook_after_tick:
    mov r8, rdx
    cmp rsi, 0
    jg .Lelse_smelt_cook_after_tick_82
    xor eax, eax
    jmp .Lret_smelt_cook_after_tick_81
.Lelse_smelt_cook_after_tick_82:
    cmp rdi, 0
    jge .Lelse_smelt_cook_after_tick_83
    xor edi, edi
.Lelse_smelt_cook_after_tick_83:
    mov r9, rdi
    add r9, r8
    cmp r9, rsi
    jle .Lelse_smelt_cook_after_tick_84
    mov rax, rsi
    jmp .Lret_smelt_cook_after_tick_81
.Lelse_smelt_cook_after_tick_84:
    mov rax, r9
.Lret_smelt_cook_after_tick_81:
    ret

    .globl smelt_hopper_cooldown
    .type smelt_hopper_cooldown, @function
smelt_hopper_cooldown:
    mov rax, 8
.Lret_smelt_hopper_cooldown_85:
    ret

    .globl smelt_furnace_slots
    .type smelt_furnace_slots, @function
smelt_furnace_slots:
    mov rax, 3
.Lret_smelt_furnace_slots_86:
    ret

    .globl smelt_max_stack
    .type smelt_max_stack, @function
smelt_max_stack:
    mov rax, 64
.Lret_smelt_max_stack_87:
    ret

    .globl smelt_lit_total_ticks
    .type smelt_lit_total_ticks, @function
smelt_lit_total_ticks:
    mov rax, 200
.Lret_smelt_lit_total_ticks_88:
    ret

    .globl smelt_should_light
    .type smelt_should_light, @function
smelt_should_light:
    cmp rdi, 0
    jle .Lelse_smelt_should_light_90
    xor eax, eax
    jmp .Lret_smelt_should_light_89
.Lelse_smelt_should_light_90:
    cmp rsi, 0
    jle .Lelse_smelt_should_light_91
    mov rax, 1
    jmp .Lret_smelt_should_light_89
.Lelse_smelt_should_light_91:
    xor eax, eax
.Lret_smelt_should_light_89:
    ret

    .globl smelt_extinguish_now
    .type smelt_extinguish_now, @function
smelt_extinguish_now:
    mov r8, rdx
    cmp rdi, 0
    jle .Lelse_smelt_extinguish_now_93
    xor eax, eax
    jmp .Lret_smelt_extinguish_now_92
.Lelse_smelt_extinguish_now_93:
    cmp rsi, 0
    jle .Lelse_smelt_extinguish_now_94
    cmp r8, 0
    jle .Lelse_smelt_extinguish_now_94
    xor eax, eax
    jmp .Lret_smelt_extinguish_now_92
.Lelse_smelt_extinguish_now_94:
    mov rax, 1
.Lret_smelt_extinguish_now_92:
    ret

    .globl smelt_next_lit
    .type smelt_next_lit, @function
smelt_next_lit:
    cmp rdi, 0
    jle .Lelse_smelt_next_lit_96
    mov rax, rdi
    sub rax, 1
    jmp .Lret_smelt_next_lit_95
.Lelse_smelt_next_lit_96:
    cmp rsi, 0
    jle .Lelse_smelt_next_lit_97
    mov rax, rsi
    sub rax, 1
    jmp .Lret_smelt_next_lit_95
.Lelse_smelt_next_lit_97:
    xor eax, eax
.Lret_smelt_next_lit_95:
    ret

    .globl smelt_lit_after_consume
    .type smelt_lit_after_consume, @function
smelt_lit_after_consume:
    cmp rdi, 0
    jle .Lelse_smelt_lit_after_consume_99
    mov rax, rdi
    jmp .Lret_smelt_lit_after_consume_98
.Lelse_smelt_lit_after_consume_99:
    cmp rsi, 0
    jle .Lelse_smelt_lit_after_consume_100
    mov rax, rsi
    jmp .Lret_smelt_lit_after_consume_98
.Lelse_smelt_lit_after_consume_100:
    xor eax, eax
.Lret_smelt_lit_after_consume_98:
    ret

    .globl smelt_is_idle
    .type smelt_is_idle, @function
smelt_is_idle:
    cmp rdi, 0
    jle .Lelse_smelt_is_idle_102
    xor eax, eax
    jmp .Lret_smelt_is_idle_101
.Lelse_smelt_is_idle_102:
    cmp rsi, 0
    jle .Lelse_smelt_is_idle_103
    xor eax, eax
    jmp .Lret_smelt_is_idle_101
.Lelse_smelt_is_idle_103:
    mov rax, 1
.Lret_smelt_is_idle_101:
    ret

    .globl smelt_output_stack
    .type smelt_output_stack, @function
smelt_output_stack:
    mov r8, rdx
    cmp r8, 0
    jg .Lelse_smelt_output_stack_105
    xor eax, eax
    jmp .Lret_smelt_output_stack_104
.Lelse_smelt_output_stack_105:
    mov r9, rdi
    add r9, rsi
    cmp r9, 0
    jge .Lelse_smelt_output_stack_106
    xor eax, eax
    jmp .Lret_smelt_output_stack_104
.Lelse_smelt_output_stack_106:
    cmp r9, r8
    jle .Lelse_smelt_output_stack_107
    mov rax, r8
    jmp .Lret_smelt_output_stack_104
.Lelse_smelt_output_stack_107:
    mov rax, r9
.Lret_smelt_output_stack_104:
    ret

    .globl smelt_input_consume
    .type smelt_input_consume, @function
smelt_input_consume:
    cmp rsi, 0
    jg .Lelse_smelt_input_consume_109
    mov rax, rdi
    jmp .Lret_smelt_input_consume_108
.Lelse_smelt_input_consume_109:
    cmp rdi, rsi
    jg .Lelse_smelt_input_consume_110
    xor eax, eax
    jmp .Lret_smelt_input_consume_108
.Lelse_smelt_input_consume_110:
    mov rax, rdi
    sub rax, rsi
.Lret_smelt_input_consume_108:
    ret

    .globl smelt_batch_plan
    .type smelt_batch_plan, @function
smelt_batch_plan:
    mov r8, rdx
    cmp rdi, 0
    jg .Lelse_smelt_batch_plan_112
    xor eax, eax
    jmp .Lret_smelt_batch_plan_111
.Lelse_smelt_batch_plan_112:
    cmp r8, 0
    jg .Lelse_smelt_batch_plan_113
    xor eax, eax
    jmp .Lret_smelt_batch_plan_111
.Lelse_smelt_batch_plan_113:
    mov r9, r8
    sub r9, rsi
    cmp r9, 0
    jg .Lelse_smelt_batch_plan_114
    xor eax, eax
    jmp .Lret_smelt_batch_plan_111
.Lelse_smelt_batch_plan_114:
    cmp rdi, r9
    jge .Lelse_smelt_batch_plan_115
    mov rax, rdi
    jmp .Lret_smelt_batch_plan_111
.Lelse_smelt_batch_plan_115:
    mov rax, r9
.Lret_smelt_batch_plan_111:
    ret

    .globl smelt_fuels_for_batch
    .type smelt_fuels_for_batch, @function
smelt_fuels_for_batch:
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
    cmp rbx, 0
    jg .Lelse_smelt_fuels_for_batch_117
    xor eax, eax
    jmp .Lret_smelt_fuels_for_batch_116
.Lelse_smelt_fuels_for_batch_117:
    mov rdi, r12
    mov rsi, rbx
    mov rdx, r13
    call smelt_ticks_needed
    mov r14, rax
    cmp r14, 0
    jg .Lelse_smelt_fuels_for_batch_118
    xor eax, eax
    jmp .Lret_smelt_fuels_for_batch_116
.Lelse_smelt_fuels_for_batch_118:
    mov rdi, qword ptr [rbp - 48]
    call smelt_fuel_ticks
    mov r15, rax
    mov rdi, r14
    mov rsi, r15
    call smelt_fuel_needed
.Lret_smelt_fuels_for_batch_116:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl smelt_xp_for_batch
    .type smelt_xp_for_batch, @function
smelt_xp_for_batch:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    cmp rbx, 0
    jg .Lelse_smelt_xp_for_batch_120
    xor eax, eax
    jmp .Lret_smelt_xp_for_batch_119
.Lelse_smelt_xp_for_batch_120:
    mov rdi, r12
    call smelt_xp_tenths
    imul rax, rbx
.Lret_smelt_xp_for_batch_119:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl smelt_is_tool
    .type smelt_is_tool, @function
smelt_is_tool:
    cmp rdi, 25
    jl .Lelse_smelt_is_tool_122
    cmp rdi, 27
    jg .Lelse_smelt_is_tool_122
    mov rax, 1
    jmp .Lret_smelt_is_tool_121
.Lelse_smelt_is_tool_122:
    xor eax, eax
.Lret_smelt_is_tool_121:
    ret

    .globl smelt_recipe_station_ok
    .type smelt_recipe_station_ok, @function
smelt_recipe_station_ok:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    cmp rbx, 0
    jne .Lelse_smelt_recipe_station_ok_124
    mov rdi, r12
    call smelt_recipe_valid
    jmp .Lret_smelt_recipe_station_ok_123
.Lelse_smelt_recipe_station_ok_124:
    cmp rbx, 1
    jne .Lelse_smelt_recipe_station_ok_125
    mov rdi, r12
    call smelt_blast_ok
    jmp .Lret_smelt_recipe_station_ok_123
.Lelse_smelt_recipe_station_ok_125:
    cmp rbx, 2
    jne .Lelse_smelt_recipe_station_ok_126
    mov rdi, r12
    call smelt_smoker_ok
    jmp .Lret_smelt_recipe_station_ok_123
.Lelse_smelt_recipe_station_ok_126:
    xor eax, eax
.Lret_smelt_recipe_station_ok_123:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl smelt_ticks_for_one
    .type smelt_ticks_for_one, @function
smelt_ticks_for_one:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call smelt_cook_ticks
    cmp rax, 0
    jg .Lelse_smelt_ticks_for_one_128
    xor eax, eax
    jmp .Lret_smelt_ticks_for_one_127
.Lelse_smelt_ticks_for_one_128:
    mov rdi, r12
    mov rsi, rbx
    call smelt_speed_pct
    mov r13, rax
    mov rax, 200
    imul rax, r13
    mov r10, 100
    cqo
    idiv r10
.Lret_smelt_ticks_for_one_127:
    pop r13
    pop r12
    pop rbx
    ret

    .globl smelt_fuel_ticks_for_one
    .type smelt_fuel_ticks_for_one, @function
smelt_fuel_ticks_for_one:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov rdi, r13
    mov rsi, r12
    call smelt_cook_time
    mov r14, rax
    cmp r14, 0
    jg .Lelse_smelt_fuel_ticks_for_one_130
    xor eax, eax
    jmp .Lret_smelt_fuel_ticks_for_one_129
.Lelse_smelt_fuel_ticks_for_one_130:
    mov rdi, rbx
    call smelt_fuel_ticks
    mov rcx, r14
    cqo
    idiv rcx
.Lret_smelt_fuel_ticks_for_one_129:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

.section .rodata

.Ltbl_smelt_fuel_ticks:
    .word 20000, 16000, 4000, 2400, 1600, 1600, 1200, 300, 300, 200, 100, 100, 100, 67, 100, 300, 50, 50
.Ltbl_smelt_is_ore:
    .byte 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1
.Ltbl_smelt_is_food:
    .byte 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 1, 1
.Ltbl_smelt_output_id:
    .byte 100, 101, 102, 100, 101, 102, 117, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 118, 119, 120, 121, 122, 122, 123
.Ltbl_smelt_xp_tenths:
    .byte 7, 10, 7, 7, 10, 7, 20, 1, 1, 1, 3, 1, 1, 35, 35, 35, 35, 35, 35, 1, 1, 1, 1, 35, 35, 10, 10, 10

.section .note.GNU-stack,"",@progbits
