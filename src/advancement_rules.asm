.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl advr_valid_frame
    .type advr_valid_frame, @function
advr_valid_frame:
    cmp rdi, 0
    jge .Lelse_advr_valid_frame_2
    xor eax, eax
    jmp .Lret_advr_valid_frame_1
.Lelse_advr_valid_frame_2:
    cmp rdi, 2
    jle .Lelse_advr_valid_frame_3
    xor eax, eax
    jmp .Lret_advr_valid_frame_1
.Lelse_advr_valid_frame_3:
    mov rax, 1
.Lret_advr_valid_frame_1:
    ret

    .globl advr_frame_is_task
    .type advr_frame_is_task, @function
advr_frame_is_task:
    cmp rdi, 0
    jne .Lelse_advr_frame_is_task_5
    mov rax, 1
    jmp .Lret_advr_frame_is_task_4
.Lelse_advr_frame_is_task_5:
    xor eax, eax
.Lret_advr_frame_is_task_4:
    ret

    .globl advr_frame_is_goal
    .type advr_frame_is_goal, @function
advr_frame_is_goal:
    cmp rdi, 1
    jne .Lelse_advr_frame_is_goal_7
    mov rax, 1
    jmp .Lret_advr_frame_is_goal_6
.Lelse_advr_frame_is_goal_7:
    xor eax, eax
.Lret_advr_frame_is_goal_6:
    ret

    .globl advr_frame_is_challenge
    .type advr_frame_is_challenge, @function
advr_frame_is_challenge:
    cmp rdi, 2
    jne .Lelse_advr_frame_is_challenge_9
    mov rax, 1
    jmp .Lret_advr_frame_is_challenge_8
.Lelse_advr_frame_is_challenge_9:
    xor eax, eax
.Lret_advr_frame_is_challenge_8:
    ret

    .globl advr_frame_show_toast
    .type advr_frame_show_toast, @function
advr_frame_show_toast:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call advr_valid_frame
    cmp rax, 0
    jne .Lelse_advr_frame_show_toast_11
    xor eax, eax
    jmp .Lret_advr_frame_show_toast_10
.Lelse_advr_frame_show_toast_11:
    mov rax, 1
.Lret_advr_frame_show_toast_10:
    pop rbx
    ret

    .globl advr_frame_announce_to_chat
    .type advr_frame_announce_to_chat, @function
advr_frame_announce_to_chat:
    cmp rdi, 0
    jge .Lelse_advr_frame_announce_to_chat_13
    xor eax, eax
    jmp .Lret_advr_frame_announce_to_chat_12
.Lelse_advr_frame_announce_to_chat_13:
    cmp rdi, 1
    jle .Lelse_advr_frame_announce_to_chat_14
    xor eax, eax
    jmp .Lret_advr_frame_announce_to_chat_12
.Lelse_advr_frame_announce_to_chat_14:
    mov rax, 1
.Lret_advr_frame_announce_to_chat_12:
    ret

    .globl advr_frame_border_thickness
    .type advr_frame_border_thickness, @function
advr_frame_border_thickness:
    cmp rdi, 0
    je .Lswcase_advr_frame_border_thickness_16
    cmp rdi, 1
    je .Lswcase_advr_frame_border_thickness_17
    cmp rdi, 2
    je .Lswcase_advr_frame_border_thickness_18
    xor eax, eax
    jmp .Lret_advr_frame_border_thickness_15
.Lswcase_advr_frame_border_thickness_16:
    mov rax, 1
    jmp .Lret_advr_frame_border_thickness_15
.Lswcase_advr_frame_border_thickness_17:
    mov rax, 2
    jmp .Lret_advr_frame_border_thickness_15
.Lswcase_advr_frame_border_thickness_18:
    mov rax, 4
    jmp .Lret_advr_frame_border_thickness_15
.Lret_advr_frame_border_thickness_15:
    ret

    .globl advr_frame_color
    .type advr_frame_color, @function
advr_frame_color:
    cmp rdi, 0
    je .Lswcase_advr_frame_color_20
    cmp rdi, 1
    je .Lswcase_advr_frame_color_21
    cmp rdi, 2
    je .Lswcase_advr_frame_color_22
    xor eax, eax
    jmp .Lret_advr_frame_color_19
.Lswcase_advr_frame_color_20:
    mov rax, 16777215
    jmp .Lret_advr_frame_color_19
.Lswcase_advr_frame_color_21:
    mov rax, 16777045
    jmp .Lret_advr_frame_color_19
.Lswcase_advr_frame_color_22:
    mov rax, 16755200
    jmp .Lret_advr_frame_color_19
.Lret_advr_frame_color_19:
    ret

    .globl advr_frame_display_scale
    .type advr_frame_display_scale, @function
advr_frame_display_scale:
    cmp rdi, 0
    je .Lswcase_advr_frame_display_scale_24
    cmp rdi, 1
    je .Lswcase_advr_frame_display_scale_25
    cmp rdi, 2
    je .Lswcase_advr_frame_display_scale_26
    mov rax, 100
    jmp .Lret_advr_frame_display_scale_23
.Lswcase_advr_frame_display_scale_24:
    mov rax, 100
    jmp .Lret_advr_frame_display_scale_23
.Lswcase_advr_frame_display_scale_25:
    mov rax, 110
    jmp .Lret_advr_frame_display_scale_23
.Lswcase_advr_frame_display_scale_26:
    mov rax, 125
    jmp .Lret_advr_frame_display_scale_23
.Lret_advr_frame_display_scale_23:
    ret

    .globl advr_frame_completion_xp
    .type advr_frame_completion_xp, @function
advr_frame_completion_xp:
    cmp rsi, 0
    jge .Lelse_advr_frame_completion_xp_28
    xor eax, eax
    jmp .Lret_advr_frame_completion_xp_27
.Lelse_advr_frame_completion_xp_28:
    mov r8, rsi
    cmp rdi, 2
    jne .Lelse_advr_frame_completion_xp_29
    add r8, 20
.Lelse_advr_frame_completion_xp_29:
    cmp rdi, 1
    jne .Lelse_advr_frame_completion_xp_30
    add r8, 5
.Lelse_advr_frame_completion_xp_30:
    mov rax, r8
.Lret_advr_frame_completion_xp_27:
    ret

    .globl advr_root_frame
    .type advr_root_frame, @function
advr_root_frame:
    cmp rdi, 0
    jne .Lelse_advr_root_frame_32
    mov rax, 1
    jmp .Lret_advr_root_frame_31
.Lelse_advr_root_frame_32:
    xor eax, eax
.Lret_advr_root_frame_31:
    ret

    .globl advr_tree_depth
    .type advr_tree_depth, @function
advr_tree_depth:
    cmp rsi, 0
    jne .Lelse_advr_tree_depth_34
    xor eax, eax
    jmp .Lret_advr_tree_depth_33
.Lelse_advr_tree_depth_34:
    cmp rdi, 0
    jge .Lelse_advr_tree_depth_35
    xor eax, eax
    jmp .Lret_advr_tree_depth_33
.Lelse_advr_tree_depth_35:
    mov rax, rdi
    add rax, 1
.Lret_advr_tree_depth_33:
    ret

    .globl advr_parent_visible
    .type advr_parent_visible, @function
advr_parent_visible:
    cmp rsi, 0
    jne .Lelse_advr_parent_visible_37
    mov rax, 1
    jmp .Lret_advr_parent_visible_36
.Lelse_advr_parent_visible_37:
    cmp rdi, 0
    je .Lelse_advr_parent_visible_38
    mov rax, 1
    jmp .Lret_advr_parent_visible_36
.Lelse_advr_parent_visible_38:
    xor eax, eax
.Lret_advr_parent_visible_36:
    ret

    .globl advr_popcount64
    .type advr_popcount64, @function
advr_popcount64:
    cmp rdi, 0
    jne .Lelse_advr_popcount64_40
    xor eax, eax
    jmp .Lret_advr_popcount64_39
.Lelse_advr_popcount64_40:
    xor esi, esi
.Lwhile_advr_popcount64_41:
    cmp rdi, 0
    je .Lendwhile_advr_popcount64_42
    mov rax, rdi
    mov r10, rdi
    sub r10, 1
    and rax, r10
    mov rdi, rax
    add rsi, 1
    jmp .Lwhile_advr_popcount64_41
.Lendwhile_advr_popcount64_42:
    mov rax, rsi
.Lret_advr_popcount64_39:
    ret

    .globl advr_criteria_set
    .type advr_criteria_set, @function
advr_criteria_set:
    cmp rsi, 0
    jge .Lelse_advr_criteria_set_44
    mov rax, rdi
    jmp .Lret_advr_criteria_set_43
.Lelse_advr_criteria_set_44:
    cmp rsi, 63
    jle .Lelse_advr_criteria_set_45
    mov rax, rdi
    jmp .Lret_advr_criteria_set_43
.Lelse_advr_criteria_set_45:
    mov rax, rdi
    push rax
    mov rax, 1
    mov rcx, rsi
    shl rax, cl
    mov rcx, rax
    pop rax
    or rax, rcx
.Lret_advr_criteria_set_43:
    ret

    .globl advr_criteria_clear
    .type advr_criteria_clear, @function
advr_criteria_clear:
    cmp rsi, 0
    jge .Lelse_advr_criteria_clear_47
    mov rax, rdi
    jmp .Lret_advr_criteria_clear_46
.Lelse_advr_criteria_clear_47:
    cmp rsi, 63
    jle .Lelse_advr_criteria_clear_48
    mov rax, rdi
    jmp .Lret_advr_criteria_clear_46
.Lelse_advr_criteria_clear_48:
    mov rax, rdi
    push rax
    mov rax, 1
    mov rcx, rsi
    shl rax, cl
    not rax
    mov rcx, rax
    pop rax
    and rax, rcx
.Lret_advr_criteria_clear_46:
    ret

    .globl advr_criteria_has
    .type advr_criteria_has, @function
advr_criteria_has:
    cmp rsi, 0
    jge .Lelse_advr_criteria_has_50
    xor eax, eax
    jmp .Lret_advr_criteria_has_49
.Lelse_advr_criteria_has_50:
    cmp rsi, 63
    jle .Lelse_advr_criteria_has_51
    xor eax, eax
    jmp .Lret_advr_criteria_has_49
.Lelse_advr_criteria_has_51:
    mov rax, rdi
    push rax
    mov rax, 1
    mov rcx, rsi
    shl rax, cl
    mov rcx, rax
    pop rax
    and rax, rcx
    mov r8, rax
    cmp r8, 0
    jne .Lelse_advr_criteria_has_52
    xor eax, eax
    jmp .Lret_advr_criteria_has_49
.Lelse_advr_criteria_has_52:
    mov rax, 1
.Lret_advr_criteria_has_49:
    ret

    .globl advr_criteria_count
    .type advr_criteria_count, @function
advr_criteria_count:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call advr_popcount64
.Lret_advr_criteria_count_53:
    pop rbx
    ret

    .globl advr_criteria_lowest
    .type advr_criteria_lowest, @function
advr_criteria_lowest:
    cmp rdi, 0
    jne .Lelse_advr_criteria_lowest_55
    mov rax, -1
    jmp .Lret_advr_criteria_lowest_54
.Lelse_advr_criteria_lowest_55:
    xor esi, esi
.Lwhile_advr_criteria_lowest_56:
    cmp rsi, 64
    jge .Lendwhile_advr_criteria_lowest_57
    mov r8, rdi
    and r8, 1
    cmp r8, 0
    je .Lelse_advr_criteria_lowest_58
    mov rax, rsi
    jmp .Lret_advr_criteria_lowest_54
.Lelse_advr_criteria_lowest_58:
    mov rax, rdi
    sar rax, 1
    mov rdi, rax
    add rsi, 1
    jmp .Lwhile_advr_criteria_lowest_56
.Lendwhile_advr_criteria_lowest_57:
    mov rax, -1
.Lret_advr_criteria_lowest_54:
    ret

    .globl advr_criteria_clear_lowest
    .type advr_criteria_clear_lowest, @function
advr_criteria_clear_lowest:
    cmp rdi, 0
    jne .Lelse_advr_criteria_clear_lowest_60
    xor eax, eax
    jmp .Lret_advr_criteria_clear_lowest_59
.Lelse_advr_criteria_clear_lowest_60:
    mov rax, rdi
    mov r10, rdi
    sub r10, 1
    and rax, r10
.Lret_advr_criteria_clear_lowest_59:
    ret

    .globl advr_criteria_merge
    .type advr_criteria_merge, @function
advr_criteria_merge:
    mov rax, rdi
    or rax, rsi
.Lret_advr_criteria_merge_61:
    ret

    .globl advr_criteria_xor
    .type advr_criteria_xor, @function
advr_criteria_xor:
    mov rax, rdi
    xor rax, rsi
.Lret_advr_criteria_xor_62:
    ret

    .globl advr_requirements_met
    .type advr_requirements_met, @function
advr_requirements_met:
    cmp rsi, 0
    jne .Lelse_advr_requirements_met_64
    xor eax, eax
    jmp .Lret_advr_requirements_met_63
.Lelse_advr_requirements_met_64:
    mov r8, rsi
    mov r10, rdi
    not r10
    and r8, r10
    cmp r8, 0
    jne .Lelse_advr_requirements_met_65
    mov rax, 1
    jmp .Lret_advr_requirements_met_63
.Lelse_advr_requirements_met_65:
    xor eax, eax
.Lret_advr_requirements_met_63:
    ret

    .globl advr_any_criteria_done
    .type advr_any_criteria_done, @function
advr_any_criteria_done:
    cmp rsi, 0
    jne .Lelse_advr_any_criteria_done_67
    xor eax, eax
    jmp .Lret_advr_any_criteria_done_66
.Lelse_advr_any_criteria_done_67:
    mov r8, rdi
    and r8, rsi
    cmp r8, 0
    jne .Lelse_advr_any_criteria_done_68
    xor eax, eax
    jmp .Lret_advr_any_criteria_done_66
.Lelse_advr_any_criteria_done_68:
    mov rax, 1
.Lret_advr_any_criteria_done_66:
    ret

    .globl advr_criteria_progress
    .type advr_criteria_progress, @function
advr_criteria_progress:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    and rdi, r12
    call advr_popcount64
.Lret_advr_criteria_progress_69:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl advr_criteria_total
    .type advr_criteria_total, @function
advr_criteria_total:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call advr_popcount64
.Lret_advr_criteria_total_70:
    pop rbx
    ret

    .globl advr_criteria_progress_pct
    .type advr_criteria_progress_pct, @function
advr_criteria_progress_pct:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, r12
    call advr_popcount64
    mov r13, rax
    cmp r13, 0
    jg .Lelse_advr_criteria_progress_pct_72
    xor eax, eax
    jmp .Lret_advr_criteria_progress_pct_71
.Lelse_advr_criteria_progress_pct_72:
    mov rdi, rbx
    and rdi, r12
    call advr_popcount64
    mov r14, rax
    mov rax, r14
    imul rax, rax, 100
    mov r10, r13
    cqo
    idiv r10
.Lret_advr_criteria_progress_pct_71:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl advr_criteria_display_state
    .type advr_criteria_display_state, @function
advr_criteria_display_state:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov rdi, r13
    mov rsi, r12
    call advr_criteria_has
    cmp rax, 0
    jne .Lelse_advr_criteria_display_state_74
    mov rax, -1
    jmp .Lret_advr_criteria_display_state_73
.Lelse_advr_criteria_display_state_74:
    mov rdi, rbx
    mov rsi, r12
    call advr_criteria_has
    cmp rax, 0
    je .Lelse_advr_criteria_display_state_75
    mov rax, 1
    jmp .Lret_advr_criteria_display_state_73
.Lelse_advr_criteria_display_state_75:
    xor eax, eax
.Lret_advr_criteria_display_state_73:
    pop r13
    pop r12
    pop rbx
    ret

    .globl advr_criteria_delta
    .type advr_criteria_delta, @function
advr_criteria_delta:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov rdi, rbx
    and rdi, r13
    call advr_popcount64
    mov r14, rax
    mov rdi, r12
    and rdi, r13
    call advr_popcount64
    mov r15, rax
    mov rax, r15
    sub rax, r14
.Lret_advr_criteria_delta_76:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl advr_new_criteria_unlocked
    .type advr_new_criteria_unlocked, @function
advr_new_criteria_unlocked:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, r12
    mov r10, rbx
    not r10
    and rdi, r10
    call advr_popcount64
.Lret_advr_new_criteria_unlocked_77:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl advr_clamp_progress
    .type advr_clamp_progress, @function
advr_clamp_progress:
    cmp rsi, 0
    jg .Lelse_advr_clamp_progress_79
    xor eax, eax
    jmp .Lret_advr_clamp_progress_78
.Lelse_advr_clamp_progress_79:
    cmp rdi, 0
    jge .Lelse_advr_clamp_progress_80
    xor eax, eax
    jmp .Lret_advr_clamp_progress_78
.Lelse_advr_clamp_progress_80:
    cmp rdi, rsi
    jle .Lelse_advr_clamp_progress_81
    mov rax, rsi
    jmp .Lret_advr_clamp_progress_78
.Lelse_advr_clamp_progress_81:
    mov rax, rdi
.Lret_advr_clamp_progress_78:
    ret

    .globl advr_step_progress
    .type advr_step_progress, @function
advr_step_progress:
    mov r8, rdx
    cmp rsi, 0
    jg .Lelse_advr_step_progress_83
    xor eax, eax
    jmp .Lret_advr_step_progress_82
.Lelse_advr_step_progress_83:
    mov r9, rdi
    add r9, r8
    cmp r9, 0
    jge .Lelse_advr_step_progress_84
    xor eax, eax
    jmp .Lret_advr_step_progress_82
.Lelse_advr_step_progress_84:
    cmp r9, rsi
    jle .Lelse_advr_step_progress_85
    mov rax, rsi
    jmp .Lret_advr_step_progress_82
.Lelse_advr_step_progress_85:
    mov rax, r9
.Lret_advr_step_progress_82:
    ret

    .globl advr_steps_remaining
    .type advr_steps_remaining, @function
advr_steps_remaining:
    mov r8, rdx
    cmp rsi, 0
    jg .Lelse_advr_steps_remaining_87
    xor eax, eax
    jmp .Lret_advr_steps_remaining_86
.Lelse_advr_steps_remaining_87:
    cmp rdi, rsi
    jl .Lelse_advr_steps_remaining_88
    xor eax, eax
    jmp .Lret_advr_steps_remaining_86
.Lelse_advr_steps_remaining_88:
    cmp r8, 0
    jg .Lelse_advr_steps_remaining_89
    xor eax, eax
    jmp .Lret_advr_steps_remaining_86
.Lelse_advr_steps_remaining_89:
    mov r9, rsi
    sub r9, rdi
    mov rax, r9
    add rax, r8
    sub rax, 1
    mov r10, r8
    cqo
    idiv r10
.Lret_advr_steps_remaining_86:
    ret

    .globl advr_is_maxed
    .type advr_is_maxed, @function
advr_is_maxed:
    cmp rsi, 0
    jg .Lelse_advr_is_maxed_91
    xor eax, eax
    jmp .Lret_advr_is_maxed_90
.Lelse_advr_is_maxed_91:
    cmp rdi, rsi
    jl .Lelse_advr_is_maxed_92
    mov rax, 1
    jmp .Lret_advr_is_maxed_90
.Lelse_advr_is_maxed_92:
    xor eax, eax
.Lret_advr_is_maxed_90:
    ret

    .globl advr_progress_percent
    .type advr_progress_percent, @function
advr_progress_percent:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    cmp r12, 0
    jg .Lelse_advr_progress_percent_94
    xor eax, eax
    jmp .Lret_advr_progress_percent_93
.Lelse_advr_progress_percent_94:
    mov rdi, rbx
    mov rsi, r12
    call advr_clamp_progress
    mov r13, rax
    mov rax, r13
    imul rax, rax, 100
    mov r10, r12
    cqo
    idiv r10
.Lret_advr_progress_percent_93:
    pop r13
    pop r12
    pop rbx
    ret

    .globl advr_progress_basis_points
    .type advr_progress_basis_points, @function
advr_progress_basis_points:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    cmp r12, 0
    jg .Lelse_advr_progress_basis_points_96
    xor eax, eax
    jmp .Lret_advr_progress_basis_points_95
.Lelse_advr_progress_basis_points_96:
    mov rdi, rbx
    mov rsi, r12
    call advr_clamp_progress
    mov r13, rax
    mov rax, r13
    imul rax, rax, 10000
    mov r10, r12
    cqo
    idiv r10
.Lret_advr_progress_basis_points_95:
    pop r13
    pop r12
    pop rbx
    ret

    .globl advr_completion_ratio
    .type advr_completion_ratio, @function
advr_completion_ratio:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    cmp r13, 0
    jg .Lelse_advr_completion_ratio_98
    xor eax, eax
    jmp .Lret_advr_completion_ratio_97
.Lelse_advr_completion_ratio_98:
    cmp rbx, 2
    jne .Lelse_advr_completion_ratio_99
    cmp r12, r13
    jge .Lelse_advr_completion_ratio_99
    xor eax, eax
    jmp .Lret_advr_completion_ratio_97
.Lelse_advr_completion_ratio_99:
    mov rdi, r12
    mov rsi, r13
    call advr_clamp_progress
    mov r14, rax
    mov rax, r14
    imul rax, rax, 1000
    mov r10, r13
    cqo
    idiv r10
.Lret_advr_completion_ratio_97:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl advr_progress_bar_width
    .type advr_progress_bar_width, @function
advr_progress_bar_width:
    cmp rsi, 0
    jg .Lelse_advr_progress_bar_width_101
    xor eax, eax
    jmp .Lret_advr_progress_bar_width_100
.Lelse_advr_progress_bar_width_101:
    cmp rdi, 0
    jge .Lelse_advr_progress_bar_width_102
    xor eax, eax
    jmp .Lret_advr_progress_bar_width_100
.Lelse_advr_progress_bar_width_102:
    cmp rdi, 100
    jle .Lelse_advr_progress_bar_width_103
    mov rdi, 100
.Lelse_advr_progress_bar_width_103:
    mov r11, rax
    mov r8, rsi
    imul r8, rdi
    mov rax, r8
    mov r10, 100
    cqo
    idiv r10
    mov r8, rax
    mov rax, r11
    mov rax, r8
.Lret_advr_progress_bar_width_100:
    ret

    .globl advr_visibility_state
    .type advr_visibility_state, @function
advr_visibility_state:
    mov r8, rdx
    mov r9, r8
    cmp r9, 0
    je .Lelse_advr_visibility_state_105
    cmp r9, 0
    jle .Lelse_advr_visibility_state_106
    mov r9, 1
.Lelse_advr_visibility_state_106:
.Lelse_advr_visibility_state_105:
    cmp rsi, 0
    je .Lelse_advr_visibility_state_107
    cmp r9, 0
    jne .Lelse_advr_visibility_state_108
    xor eax, eax
    jmp .Lret_advr_visibility_state_104
.Lelse_advr_visibility_state_108:
.Lelse_advr_visibility_state_107:
    cmp rdi, 2
    jne .Lelse_advr_visibility_state_109
    cmp r9, 0
    je .Lelse_advr_visibility_state_110
    mov rax, 2
    jmp .Lret_advr_visibility_state_104
.Lelse_advr_visibility_state_110:
    mov rax, 1
    jmp .Lret_advr_visibility_state_104
.Lelse_advr_visibility_state_109:
    cmp r9, 0
    je .Lelse_advr_visibility_state_111
    mov rax, 2
    jmp .Lret_advr_visibility_state_104
.Lelse_advr_visibility_state_111:
    mov rax, 1
.Lret_advr_visibility_state_104:
    ret

    .globl advr_hidden_until_complete
    .type advr_hidden_until_complete, @function
advr_hidden_until_complete:
    cmp rdi, 0
    je .Lelse_advr_hidden_until_complete_113
    cmp rsi, 0
    jne .Lelse_advr_hidden_until_complete_113
    mov rax, 1
    jmp .Lret_advr_hidden_until_complete_112
.Lelse_advr_hidden_until_complete_113:
    xor eax, eax
.Lret_advr_hidden_until_complete_112:
    ret

    .globl advr_should_announce
    .type advr_should_announce, @function
advr_should_announce:
    mov r8, rdx
    cmp rdi, 0
    jne .Lelse_advr_should_announce_115
    xor eax, eax
    jmp .Lret_advr_should_announce_114
.Lelse_advr_should_announce_115:
    cmp rsi, 0
    je .Lelse_advr_should_announce_116
    xor eax, eax
    jmp .Lret_advr_should_announce_114
.Lelse_advr_should_announce_116:
    cmp r8, 0
    je .Lelse_advr_should_announce_117
    xor eax, eax
    jmp .Lret_advr_should_announce_114
.Lelse_advr_should_announce_117:
    mov rax, 1
.Lret_advr_should_announce_114:
    ret

    .globl advr_should_toast
    .type advr_should_toast, @function
advr_should_toast:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov rdi, rbx
    call advr_valid_frame
    cmp rax, 0
    jne .Lelse_advr_should_toast_119
    xor eax, eax
    jmp .Lret_advr_should_toast_118
.Lelse_advr_should_toast_119:
    cmp r12, 0
    je .Lelse_advr_should_toast_120
    cmp r13, 0
    jne .Lelse_advr_should_toast_120
    xor eax, eax
    jmp .Lret_advr_should_toast_118
.Lelse_advr_should_toast_120:
    cmp rbx, 2
    jne .Lelse_advr_should_toast_121
    cmp r13, 0
    jne .Lelse_advr_should_toast_121
    xor eax, eax
    jmp .Lret_advr_should_toast_118
.Lelse_advr_should_toast_121:
    mov rax, 1
.Lret_advr_should_toast_118:
    pop r13
    pop r12
    pop rbx
    ret

    .globl advr_reward_claimable
    .type advr_reward_claimable, @function
advr_reward_claimable:
    cmp rdi, 0
    jne .Lelse_advr_reward_claimable_123
    xor eax, eax
    jmp .Lret_advr_reward_claimable_122
.Lelse_advr_reward_claimable_123:
    cmp rsi, 0
    je .Lelse_advr_reward_claimable_124
    xor eax, eax
    jmp .Lret_advr_reward_claimable_122
.Lelse_advr_reward_claimable_124:
    mov rax, 1
.Lret_advr_reward_claimable_122:
    ret

    .globl advr_claim_rewards
    .type advr_claim_rewards, @function
advr_claim_rewards:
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
    mov rsi, r12
    call advr_reward_claimable
    cmp rax, 0
    jne .Lelse_advr_claim_rewards_126
    xor eax, eax
    jmp .Lret_advr_claim_rewards_125
.Lelse_advr_claim_rewards_126:
    mov r15, r13
    cmp r13, 0
    jge .Lelse_advr_claim_rewards_127
    xor r15d, r15d
.Lelse_advr_claim_rewards_127:
    cmp r14, 0
    jle .Lelse_advr_claim_rewards_128
    mov rax, r15
    add rax, r14
    mov r15, rax
.Lelse_advr_claim_rewards_128:
    mov rax, r15
.Lret_advr_claim_rewards_125:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl advr_recipe_unlocks
    .type advr_recipe_unlocks, @function
advr_recipe_unlocks:
    cmp rsi, 0
    jne .Lelse_advr_recipe_unlocks_130
    xor eax, eax
    jmp .Lret_advr_recipe_unlocks_129
.Lelse_advr_recipe_unlocks_130:
    cmp rdi, 0
    jge .Lelse_advr_recipe_unlocks_131
    xor eax, eax
    jmp .Lret_advr_recipe_unlocks_129
.Lelse_advr_recipe_unlocks_131:
    mov rax, rdi
.Lret_advr_recipe_unlocks_129:
    ret

    .globl advr_experience_reward
    .type advr_experience_reward, @function
advr_experience_reward:
    cmp rdi, 0
    jne .Lelse_advr_experience_reward_133
    xor eax, eax
    jmp .Lret_advr_experience_reward_132
.Lelse_advr_experience_reward_133:
    cmp rsi, 0
    jge .Lelse_advr_experience_reward_134
    xor eax, eax
    jmp .Lret_advr_experience_reward_132
.Lelse_advr_experience_reward_134:
    mov rax, rsi
.Lret_advr_experience_reward_132:
    ret

    .globl advr_sort_priority
    .type advr_sort_priority, @function
advr_sort_priority:
    cmp rdi, 0
    jge .Lelse_advr_sort_priority_136
    xor edi, edi
.Lelse_advr_sort_priority_136:
    cmp rdi, 2
    jle .Lelse_advr_sort_priority_137
    mov rdi, 2
.Lelse_advr_sort_priority_137:
    mov r8, rdi
    imul r8, r8, 10
    cmp rsi, 0
    jne .Lelse_advr_sort_priority_138
    add r8, 5
.Lelse_advr_sort_priority_138:
    mov rax, r8
.Lret_advr_sort_priority_135:
    ret

    .globl advr_frame_from_name
    .type advr_frame_from_name, @function
advr_frame_from_name:
    cmp rdi, 0
    jge .Lelse_advr_frame_from_name_140
    mov rax, -1
    jmp .Lret_advr_frame_from_name_139
.Lelse_advr_frame_from_name_140:
    cmp rdi, 2
    jle .Lelse_advr_frame_from_name_141
    mov rax, -1
    jmp .Lret_advr_frame_from_name_139
.Lelse_advr_frame_from_name_141:
    mov rax, rdi
.Lret_advr_frame_from_name_139:
    ret

    .globl advr_complete_all
    .type advr_complete_all, @function
advr_complete_all:
    cmp rsi, 0
    jg .Lelse_advr_complete_all_143
    xor eax, eax
    jmp .Lret_advr_complete_all_142
.Lelse_advr_complete_all_143:
    cmp rsi, 62
    jle .Lelse_advr_complete_all_144
    xor eax, eax
    jmp .Lret_advr_complete_all_142
.Lelse_advr_complete_all_144:
    mov rax, 1
    mov rcx, rsi
    shl rax, cl
    sub rax, 1
    mov r8, rax
    mov rax, rdi
    and rax, r8
    cmp rax, r8
    jne .Lelse_advr_complete_all_145
    mov rax, 1
    jmp .Lret_advr_complete_all_142
.Lelse_advr_complete_all_145:
    xor eax, eax
.Lret_advr_complete_all_142:
    ret

    .globl advr_first_incomplete
    .type advr_first_incomplete, @function
advr_first_incomplete:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov r13, rbx
    mov r10, r12
    not r10
    and r13, r10
    mov rdi, r13
    call advr_criteria_lowest
.Lret_advr_first_incomplete_146:
    pop r13
    pop r12
    pop rbx
    ret

    .globl advr_full_mask
    .type advr_full_mask, @function
advr_full_mask:
    cmp rdi, 0
    jg .Lelse_advr_full_mask_148
    xor eax, eax
    jmp .Lret_advr_full_mask_147
.Lelse_advr_full_mask_148:
    cmp rdi, 62
    jle .Lelse_advr_full_mask_149
    xor eax, eax
    jmp .Lret_advr_full_mask_147
.Lelse_advr_full_mask_149:
    mov rax, 1
    mov rcx, rdi
    shl rax, cl
    sub rax, 1
.Lret_advr_full_mask_147:
    ret

    .globl advr_missing_count
    .type advr_missing_count, @function
advr_missing_count:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov r13, r12
    mov r10, rbx
    not r10
    and r13, r10
    mov rdi, r13
    call advr_popcount64
.Lret_advr_missing_count_150:
    pop r13
    pop r12
    pop rbx
    ret

    .globl advr_done_all_criteria
    .type advr_done_all_criteria, @function
advr_done_all_criteria:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    cmp r12, 0
    jne .Lelse_advr_done_all_criteria_152
    mov rax, 1
    jmp .Lret_advr_done_all_criteria_151
.Lelse_advr_done_all_criteria_152:
    mov rdi, rbx
    mov rsi, r12
    call advr_requirements_met
.Lret_advr_done_all_criteria_151:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl advr_hidden_progress_pct
    .type advr_hidden_progress_pct, @function
advr_hidden_progress_pct:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov r14, rcx
    cmp r14, 0
    je .Lelse_advr_hidden_progress_pct_154
    cmp r12, r13
    jge .Lelse_advr_hidden_progress_pct_154
    xor eax, eax
    jmp .Lret_advr_hidden_progress_pct_153
.Lelse_advr_hidden_progress_pct_154:
    mov rdi, r12
    mov rsi, r13
    call advr_progress_percent
.Lret_advr_hidden_progress_pct_153:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl advr_objective_line_width
    .type advr_objective_line_width, @function
advr_objective_line_width:
    mov r8, rdx
    cmp rdi, 0
    jge .Lelse_advr_objective_line_width_156
    xor edi, edi
.Lelse_advr_objective_line_width_156:
    cmp rsi, 0
    jge .Lelse_advr_objective_line_width_157
    xor esi, esi
.Lelse_advr_objective_line_width_157:
    cmp r8, 0
    jge .Lelse_advr_objective_line_width_158
    xor r8d, r8d
.Lelse_advr_objective_line_width_158:
    mov r9, rdi
    add r9, rsi
    add r9, r8
    mov rax, r9
    imul rax, rax, 6
.Lret_advr_objective_line_width_155:
    ret

    .globl advr_challenge_bonus
    .type advr_challenge_bonus, @function
advr_challenge_bonus:
    cmp rdi, 0
    jne .Lelse_advr_challenge_bonus_160
    xor eax, eax
    jmp .Lret_advr_challenge_bonus_159
.Lelse_advr_challenge_bonus_160:
    cmp rsi, 2
    jne .Lelse_advr_challenge_bonus_161
    mov rax, 1
    jmp .Lret_advr_challenge_bonus_159
.Lelse_advr_challenge_bonus_161:
    xor eax, eax
.Lret_advr_challenge_bonus_159:
    ret

    .globl advr_criteria_required_for_display
    .type advr_criteria_required_for_display, @function
advr_criteria_required_for_display:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    cmp r12, 0
    jne .Lelse_advr_criteria_required_for_display_163
    xor eax, eax
    jmp .Lret_advr_criteria_required_for_display_162
.Lelse_advr_criteria_required_for_display_163:
    mov rdi, rbx
    mov rsi, r12
    call advr_requirements_met
    cmp rax, 0
    je .Lelse_advr_criteria_required_for_display_164
    mov rax, 1
    jmp .Lret_advr_criteria_required_for_display_162
.Lelse_advr_criteria_required_for_display_164:
    xor eax, eax
.Lret_advr_criteria_required_for_display_162:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl advr_all_frames_valid
    .type advr_all_frames_valid, @function
advr_all_frames_valid:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov rdi, rbx
    call advr_valid_frame
    cmp rax, 0
    jne .Lelse_advr_all_frames_valid_166
    xor eax, eax
    jmp .Lret_advr_all_frames_valid_165
.Lelse_advr_all_frames_valid_166:
    mov rdi, r12
    call advr_valid_frame
    cmp rax, 0
    jne .Lelse_advr_all_frames_valid_167
    xor eax, eax
    jmp .Lret_advr_all_frames_valid_165
.Lelse_advr_all_frames_valid_167:
    mov rdi, r13
    call advr_valid_frame
    cmp rax, 0
    jne .Lelse_advr_all_frames_valid_168
    xor eax, eax
    jmp .Lret_advr_all_frames_valid_165
.Lelse_advr_all_frames_valid_168:
    mov rax, 1
.Lret_advr_all_frames_valid_165:
    pop r13
    pop r12
    pop rbx
    ret

.section .note.GNU-stack,"",@progbits
