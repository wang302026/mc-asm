.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl sbrd_valid_color
    .type sbrd_valid_color, @function
sbrd_valid_color:
    cmp rdi, 0
    jge .Lelse_sbrd_valid_color_2
    xor eax, eax
    jmp .Lret_sbrd_valid_color_1
.Lelse_sbrd_valid_color_2:
    cmp rdi, 15
    jle .Lelse_sbrd_valid_color_3
    xor eax, eax
    jmp .Lret_sbrd_valid_color_1
.Lelse_sbrd_valid_color_3:
    mov rax, 1
.Lret_sbrd_valid_color_1:
    ret

    .globl sbrd_clamp_color
    .type sbrd_clamp_color, @function
sbrd_clamp_color:
    cmp rdi, 0
    jge .Lelse_sbrd_clamp_color_5
    xor eax, eax
    jmp .Lret_sbrd_clamp_color_4
.Lelse_sbrd_clamp_color_5:
    cmp rdi, 15
    jle .Lelse_sbrd_clamp_color_6
    mov rax, 15
    jmp .Lret_sbrd_clamp_color_4
.Lelse_sbrd_clamp_color_6:
    mov rax, rdi
.Lret_sbrd_clamp_color_4:
    ret

    .globl sbrd_color_rgb
    .type sbrd_color_rgb, @function
sbrd_color_rgb:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov rdi, rbx
    call sbrd_clamp_color
    mov r12, rax
    cmp r12, 15
    jae .Lswout_sbrd_color_rgb_8
    lea rdx, [rip + .Ltbl_sbrd_color_rgb_0]
    mov eax, dword ptr [rdx + r12*4]
    jmp .Lret_sbrd_color_rgb_7
.Lswout_sbrd_color_rgb_8:
    mov rax, 16777215
    jmp .Lret_sbrd_color_rgb_7
.Lret_sbrd_color_rgb_7:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl sbrd_color_code
    .type sbrd_color_code, @function
sbrd_color_code:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov rdi, rbx
    call sbrd_clamp_color
    mov r12, rax
    cmp r12, 10
    jge .Lelse_sbrd_color_code_10
    mov rax, 48
    add rax, r12
    jmp .Lret_sbrd_color_code_9
.Lelse_sbrd_color_code_10:
    mov rax, 87
    add rax, r12
.Lret_sbrd_color_code_9:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl sbrd_color_is_dark
    .type sbrd_color_is_dark, @function
sbrd_color_is_dark:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov rdi, rbx
    call sbrd_clamp_color
    mov r12, rax
    cmp r12, 8
    jge .Lelse_sbrd_color_is_dark_12
    mov rax, 1
    jmp .Lret_sbrd_color_is_dark_11
.Lelse_sbrd_color_is_dark_12:
    xor eax, eax
.Lret_sbrd_color_is_dark_11:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl sbrd_color_luma
    .type sbrd_color_luma, @function
sbrd_color_luma:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 8
    mov qword ptr [rbp - 48], rdi
    mov rdi, qword ptr [rbp - 48]
    call sbrd_color_rgb
    mov rbx, rax
    mov r12, rbx
    sar r12, 16
    and r12, 255
    mov r13, rbx
    sar r13, 8
    and r13, 255
    mov r14, rbx
    and r14, 255
    mov r15, r12
    imul r15, r15, 299
    mov r10, r13
    imul r10, r10, 587
    add r15, r10
    mov r10, r14
    imul r10, r10, 114
    add r15, r10
    mov rax, r15
    mov r10, 1000
    cqo
    idiv r10
.Lret_sbrd_color_luma_13:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl sbrd_color_brightness_bucket
    .type sbrd_color_brightness_bucket, @function
sbrd_color_brightness_bucket:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov rdi, rbx
    call sbrd_color_luma
    mov r12, rax
    mov rax, r12
    mov r10, 64
    cqo
    idiv r10
.Lret_sbrd_color_brightness_bucket_14:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl sbrd_display_slot_valid
    .type sbrd_display_slot_valid, @function
sbrd_display_slot_valid:
    cmp rdi, 0
    jge .Lelse_sbrd_display_slot_valid_16
    xor eax, eax
    jmp .Lret_sbrd_display_slot_valid_15
.Lelse_sbrd_display_slot_valid_16:
    cmp rdi, 2
    jle .Lelse_sbrd_display_slot_valid_17
    xor eax, eax
    jmp .Lret_sbrd_display_slot_valid_15
.Lelse_sbrd_display_slot_valid_17:
    mov rax, 1
.Lret_sbrd_display_slot_valid_15:
    ret

    .globl sbrd_slot_is_list
    .type sbrd_slot_is_list, @function
sbrd_slot_is_list:
    cmp rdi, 0
    jne .Lelse_sbrd_slot_is_list_19
    mov rax, 1
    jmp .Lret_sbrd_slot_is_list_18
.Lelse_sbrd_slot_is_list_19:
    xor eax, eax
.Lret_sbrd_slot_is_list_18:
    ret

    .globl sbrd_slot_is_sidebar
    .type sbrd_slot_is_sidebar, @function
sbrd_slot_is_sidebar:
    cmp rdi, 1
    jne .Lelse_sbrd_slot_is_sidebar_21
    mov rax, 1
    jmp .Lret_sbrd_slot_is_sidebar_20
.Lelse_sbrd_slot_is_sidebar_21:
    xor eax, eax
.Lret_sbrd_slot_is_sidebar_20:
    ret

    .globl sbrd_slot_is_below_name
    .type sbrd_slot_is_below_name, @function
sbrd_slot_is_below_name:
    cmp rdi, 2
    jne .Lelse_sbrd_slot_is_below_name_23
    mov rax, 1
    jmp .Lret_sbrd_slot_is_below_name_22
.Lelse_sbrd_slot_is_below_name_23:
    xor eax, eax
.Lret_sbrd_slot_is_below_name_22:
    ret

    .globl sbrd_should_render_sidebar
    .type sbrd_should_render_sidebar, @function
sbrd_should_render_sidebar:
    cmp rdi, 1
    je .Lelse_sbrd_should_render_sidebar_25
    xor eax, eax
    jmp .Lret_sbrd_should_render_sidebar_24
.Lelse_sbrd_should_render_sidebar_25:
    cmp rsi, 0
    jne .Lelse_sbrd_should_render_sidebar_26
    xor eax, eax
    jmp .Lret_sbrd_should_render_sidebar_24
.Lelse_sbrd_should_render_sidebar_26:
    mov rax, 1
.Lret_sbrd_should_render_sidebar_24:
    ret

    .globl sbrd_should_render_list
    .type sbrd_should_render_list, @function
sbrd_should_render_list:
    cmp rdi, 0
    je .Lelse_sbrd_should_render_list_28
    xor eax, eax
    jmp .Lret_sbrd_should_render_list_27
.Lelse_sbrd_should_render_list_28:
    cmp rsi, 0
    jne .Lelse_sbrd_should_render_list_29
    xor eax, eax
    jmp .Lret_sbrd_should_render_list_27
.Lelse_sbrd_should_render_list_29:
    mov rax, 1
.Lret_sbrd_should_render_list_27:
    ret

    .globl sbrd_should_render_below_name
    .type sbrd_should_render_below_name, @function
sbrd_should_render_below_name:
    cmp rdi, 2
    je .Lelse_sbrd_should_render_below_name_31
    xor eax, eax
    jmp .Lret_sbrd_should_render_below_name_30
.Lelse_sbrd_should_render_below_name_31:
    cmp rsi, 0
    jne .Lelse_sbrd_should_render_below_name_32
    xor eax, eax
    jmp .Lret_sbrd_should_render_below_name_30
.Lelse_sbrd_should_render_below_name_32:
    mov rax, 1
.Lret_sbrd_should_render_below_name_30:
    ret

    .globl sbrd_objective_criteria_valid
    .type sbrd_objective_criteria_valid, @function
sbrd_objective_criteria_valid:
    cmp rdi, 0
    jge .Lelse_sbrd_objective_criteria_valid_34
    xor eax, eax
    jmp .Lret_sbrd_objective_criteria_valid_33
.Lelse_sbrd_objective_criteria_valid_34:
    cmp rdi, 10
    jle .Lelse_sbrd_objective_criteria_valid_35
    xor eax, eax
    jmp .Lret_sbrd_objective_criteria_valid_33
.Lelse_sbrd_objective_criteria_valid_35:
    mov rax, 1
.Lret_sbrd_objective_criteria_valid_33:
    ret

    .globl sbrd_criteria_is_dummy
    .type sbrd_criteria_is_dummy, @function
sbrd_criteria_is_dummy:
    cmp rdi, 0
    jne .Lelse_sbrd_criteria_is_dummy_37
    mov rax, 1
    jmp .Lret_sbrd_criteria_is_dummy_36
.Lelse_sbrd_criteria_is_dummy_37:
    xor eax, eax
.Lret_sbrd_criteria_is_dummy_36:
    ret

    .globl sbrd_criteria_is_trigger
    .type sbrd_criteria_is_trigger, @function
sbrd_criteria_is_trigger:
    cmp rdi, 1
    jne .Lelse_sbrd_criteria_is_trigger_39
    mov rax, 1
    jmp .Lret_sbrd_criteria_is_trigger_38
.Lelse_sbrd_criteria_is_trigger_39:
    xor eax, eax
.Lret_sbrd_criteria_is_trigger_38:
    ret

    .globl sbrd_criteria_auto_updated
    .type sbrd_criteria_auto_updated, @function
sbrd_criteria_auto_updated:
    lea rax, [rdi - 2]
    cmp rax, 8
    jae .Lout_sbrd_criteria_auto_updated
    lea rdx, [rip + .Ltbl_sbrd_criteria_auto_updated]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_sbrd_criteria_auto_updated:
    xor eax, eax
    ret

    .globl sbrd_criteria_default_value
    .type sbrd_criteria_default_value, @function
sbrd_criteria_default_value:
    lea rax, [rdi - 4]
    cmp rax, 6
    jae .Lout_sbrd_criteria_default_value
    lea rdx, [rip + .Ltbl_sbrd_criteria_default_value]
    movzx eax, word ptr [rdx + rax*2]
    ret
.Lout_sbrd_criteria_default_value:
    xor eax, eax
    ret

    .globl sbrd_render_type_valid
    .type sbrd_render_type_valid, @function
sbrd_render_type_valid:
    cmp rdi, 0
    je .Lswcase_sbrd_render_type_valid_43
    cmp rdi, 1
    je .Lswcase_sbrd_render_type_valid_43
    xor eax, eax
    jmp .Lret_sbrd_render_type_valid_42
.Lswcase_sbrd_render_type_valid_43:
    mov rax, 1
    jmp .Lret_sbrd_render_type_valid_42
.Lret_sbrd_render_type_valid_42:
    ret

    .globl sbrd_hearts_from_score
    .type sbrd_hearts_from_score, @function
sbrd_hearts_from_score:
    cmp rsi, 0
    jg .Lelse_sbrd_hearts_from_score_45
    xor eax, eax
    jmp .Lret_sbrd_hearts_from_score_44
.Lelse_sbrd_hearts_from_score_45:
    cmp rdi, 0
    jg .Lelse_sbrd_hearts_from_score_46
    xor eax, eax
    jmp .Lret_sbrd_hearts_from_score_44
.Lelse_sbrd_hearts_from_score_46:
    cmp rdi, rsi
    jle .Lelse_sbrd_hearts_from_score_47
    mov rax, rsi
    jmp .Lret_sbrd_hearts_from_score_44
.Lelse_sbrd_hearts_from_score_47:
    mov rax, rdi
.Lret_sbrd_hearts_from_score_44:
    ret

    .globl sbrd_heart_color
    .type sbrd_heart_color, @function
sbrd_heart_color:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    cmp rbx, 0
    jg .Lelse_sbrd_heart_color_49
    mov rax, 5592405
    jmp .Lret_sbrd_heart_color_48
.Lelse_sbrd_heart_color_49:
    cmp r12, 0
    jg .Lelse_sbrd_heart_color_50
    mov rax, 16777215
    jmp .Lret_sbrd_heart_color_48
.Lelse_sbrd_heart_color_50:
    mov rdi, rbx
    mov rsi, r12
    call sbrd_hearts_from_score
    mov r13, rax
    mov rax, r13
    imul rax, rax, 100
    mov r10, r12
    cqo
    idiv r10
    mov r13, rax
    cmp r13, 50
    jle .Lelse_sbrd_heart_color_51
    mov rax, 5635925
    jmp .Lret_sbrd_heart_color_48
.Lelse_sbrd_heart_color_51:
    cmp r13, 25
    jle .Lelse_sbrd_heart_color_52
    mov rax, 16777045
    jmp .Lret_sbrd_heart_color_48
.Lelse_sbrd_heart_color_52:
    mov rax, 16733525
.Lret_sbrd_heart_color_48:
    pop r13
    pop r12
    pop rbx
    ret

    .globl sbrd_clamp32
    .type sbrd_clamp32, @function
sbrd_clamp32:
    cmp rdi, 2147483647
    jle .Lelse_sbrd_clamp32_54
    mov rax, 2147483647
    jmp .Lret_sbrd_clamp32_53
.Lelse_sbrd_clamp32_54:
    cmp rdi, -2147483648
    jge .Lelse_sbrd_clamp32_55
    mov rax, -2147483648
    jmp .Lret_sbrd_clamp32_53
.Lelse_sbrd_clamp32_55:
    mov rax, rdi
.Lret_sbrd_clamp32_53:
    ret

    .globl sbrd_score_add_sat
    .type sbrd_score_add_sat, @function
sbrd_score_add_sat:
    mov r8, rdi
    add r8, rsi
    cmp r8, 2147483647
    jle .Lelse_sbrd_score_add_sat_57
    mov rax, 2147483647
    jmp .Lret_sbrd_score_add_sat_56
.Lelse_sbrd_score_add_sat_57:
    cmp r8, -2147483648
    jge .Lelse_sbrd_score_add_sat_58
    mov rax, -2147483648
    jmp .Lret_sbrd_score_add_sat_56
.Lelse_sbrd_score_add_sat_58:
    mov rax, r8
.Lret_sbrd_score_add_sat_56:
    ret

    .globl sbrd_score_sub_sat
    .type sbrd_score_sub_sat, @function
sbrd_score_sub_sat:
    mov r8, rdi
    sub r8, rsi
    cmp r8, 2147483647
    jle .Lelse_sbrd_score_sub_sat_60
    mov rax, 2147483647
    jmp .Lret_sbrd_score_sub_sat_59
.Lelse_sbrd_score_sub_sat_60:
    cmp r8, -2147483648
    jge .Lelse_sbrd_score_sub_sat_61
    mov rax, -2147483648
    jmp .Lret_sbrd_score_sub_sat_59
.Lelse_sbrd_score_sub_sat_61:
    mov rax, r8
.Lret_sbrd_score_sub_sat_59:
    ret

    .globl sbrd_sort_order_valid
    .type sbrd_sort_order_valid, @function
sbrd_sort_order_valid:
    cmp rdi, 0
    je .Lswcase_sbrd_sort_order_valid_63
    cmp rdi, 1
    je .Lswcase_sbrd_sort_order_valid_63
    xor eax, eax
    jmp .Lret_sbrd_sort_order_valid_62
.Lswcase_sbrd_sort_order_valid_63:
    mov rax, 1
    jmp .Lret_sbrd_sort_order_valid_62
.Lret_sbrd_sort_order_valid_62:
    ret

    .globl sbrd_default_sort_order
    .type sbrd_default_sort_order, @function
sbrd_default_sort_order:
    mov rax, 1
.Lret_sbrd_default_sort_order_64:
    ret

    .globl sbrd_sort_compare
    .type sbrd_sort_compare, @function
sbrd_sort_compare:
    mov r8, rdx
    cmp rsi, r8
    jne .Lelse_sbrd_sort_compare_66
    xor eax, eax
    jmp .Lret_sbrd_sort_compare_65
.Lelse_sbrd_sort_compare_66:
    cmp rdi, 0
    jne .Lelse_sbrd_sort_compare_67
    cmp rsi, r8
    jge .Lelse_sbrd_sort_compare_68
    mov rax, -1
    jmp .Lret_sbrd_sort_compare_65
.Lelse_sbrd_sort_compare_68:
    mov rax, 1
    jmp .Lret_sbrd_sort_compare_65
.Lelse_sbrd_sort_compare_67:
    cmp rsi, r8
    jle .Lelse_sbrd_sort_compare_69
    mov rax, -1
    jmp .Lret_sbrd_sort_compare_65
.Lelse_sbrd_sort_compare_69:
    mov rax, 1
.Lret_sbrd_sort_compare_65:
    ret

    .globl sbrd_sort_is_descending
    .type sbrd_sort_is_descending, @function
sbrd_sort_is_descending:
    cmp rdi, 1
    jne .Lelse_sbrd_sort_is_descending_71
    mov rax, 1
    jmp .Lret_sbrd_sort_is_descending_70
.Lelse_sbrd_sort_is_descending_71:
    xor eax, eax
.Lret_sbrd_sort_is_descending_70:
    ret

    .globl sbrd_insert_after
    .type sbrd_insert_after, @function
sbrd_insert_after:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    call sbrd_sort_compare
    mov r14, rax
    cmp r14, 0
    jg .Lelse_sbrd_insert_after_73
    mov rax, 1
    jmp .Lret_sbrd_insert_after_72
.Lelse_sbrd_insert_after_73:
    xor eax, eax
.Lret_sbrd_insert_after_72:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl sbrd_sidebar_capacity
    .type sbrd_sidebar_capacity, @function
sbrd_sidebar_capacity:
    cmp rdi, 0
    jge .Lelse_sbrd_sidebar_capacity_75
    xor eax, eax
    jmp .Lret_sbrd_sidebar_capacity_74
.Lelse_sbrd_sidebar_capacity_75:
    cmp rdi, 15
    jle .Lelse_sbrd_sidebar_capacity_76
    mov rax, 15
    jmp .Lret_sbrd_sidebar_capacity_74
.Lelse_sbrd_sidebar_capacity_76:
    mov rax, rdi
.Lret_sbrd_sidebar_capacity_74:
    ret

    .globl sbrd_sidebar_line_number
    .type sbrd_sidebar_line_number, @function
sbrd_sidebar_line_number:
    cmp rdi, 0
    jge .Lelse_sbrd_sidebar_line_number_78
    mov rax, 1
    jmp .Lret_sbrd_sidebar_line_number_77
.Lelse_sbrd_sidebar_line_number_78:
    cmp rdi, 14
    jle .Lelse_sbrd_sidebar_line_number_79
    mov rax, 15
    jmp .Lret_sbrd_sidebar_line_number_77
.Lelse_sbrd_sidebar_line_number_79:
    mov rax, rdi
    add rax, 1
.Lret_sbrd_sidebar_line_number_77:
    ret

    .globl sbrd_sidebar_red_number
    .type sbrd_sidebar_red_number, @function
sbrd_sidebar_red_number:
    cmp rsi, 0
    jg .Lelse_sbrd_sidebar_red_number_81
    xor eax, eax
    jmp .Lret_sbrd_sidebar_red_number_80
.Lelse_sbrd_sidebar_red_number_81:
    cmp rdi, 0
    jge .Lelse_sbrd_sidebar_red_number_82
    mov rax, rsi
    jmp .Lret_sbrd_sidebar_red_number_80
.Lelse_sbrd_sidebar_red_number_82:
    cmp rdi, rsi
    jl .Lelse_sbrd_sidebar_red_number_83
    xor eax, eax
    jmp .Lret_sbrd_sidebar_red_number_80
.Lelse_sbrd_sidebar_red_number_83:
    mov rax, rsi
    sub rax, rdi
.Lret_sbrd_sidebar_red_number_80:
    ret

    .globl sbrd_number_digits
    .type sbrd_number_digits, @function
sbrd_number_digits:
    cmp rdi, 0
    jne .Lelse_sbrd_number_digits_85
    mov rax, 1
    jmp .Lret_sbrd_number_digits_84
.Lelse_sbrd_number_digits_85:
    xor esi, esi
    cmp rdi, 0
    jge .Lelse_sbrd_number_digits_86
    mov rsi, 1
    xor r8d, r8d
    sub r8, rdi
    jmp .Lendif_sbrd_number_digits_87
.Lelse_sbrd_number_digits_86:
    mov r8, rdi
.Lendif_sbrd_number_digits_87:
.Lwhile_sbrd_number_digits_88:
    cmp r8, 0
    jle .Lendwhile_sbrd_number_digits_89
    mov rax, r8
    mov r10, 10
    cqo
    idiv r10
    mov r8, rax
    add rsi, 1
    jmp .Lwhile_sbrd_number_digits_88
.Lendwhile_sbrd_number_digits_89:
    mov rax, rsi
.Lret_sbrd_number_digits_84:
    ret

    .globl sbrd_sidebar_line_width
    .type sbrd_sidebar_line_width, @function
sbrd_sidebar_line_width:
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
    jge .Lelse_sbrd_sidebar_line_width_91
    xor ebx, ebx
.Lelse_sbrd_sidebar_line_width_91:
    cmp r12, 0
    jge .Lelse_sbrd_sidebar_line_width_92
    xor r12d, r12d
.Lelse_sbrd_sidebar_line_width_92:
    cmp r13, 0
    jge .Lelse_sbrd_sidebar_line_width_93
    xor r13d, r13d
.Lelse_sbrd_sidebar_line_width_93:
    mov rax, rbx
    add rax, r12
    add rax, r13
    push rax
    mov rdi, r14
    sub rsp, 8
    call sbrd_number_digits
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r15, rax
    mov rax, r15
    imul rax, rax, 6
.Lret_sbrd_sidebar_line_width_90:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl sbrd_name_length_ok
    .type sbrd_name_length_ok, @function
sbrd_name_length_ok:
    cmp rdi, 0
    jge .Lelse_sbrd_name_length_ok_95
    xor eax, eax
    jmp .Lret_sbrd_name_length_ok_94
.Lelse_sbrd_name_length_ok_95:
    cmp rsi, 0
    jge .Lelse_sbrd_name_length_ok_96
    xor eax, eax
    jmp .Lret_sbrd_name_length_ok_94
.Lelse_sbrd_name_length_ok_96:
    cmp rdi, rsi
    jg .Lelse_sbrd_name_length_ok_97
    mov rax, 1
    jmp .Lret_sbrd_name_length_ok_94
.Lelse_sbrd_name_length_ok_97:
    xor eax, eax
.Lret_sbrd_name_length_ok_94:
    ret

    .globl sbrd_clamp_name_length
    .type sbrd_clamp_name_length, @function
sbrd_clamp_name_length:
    cmp rdi, 0
    jge .Lelse_sbrd_clamp_name_length_99
    xor eax, eax
    jmp .Lret_sbrd_clamp_name_length_98
.Lelse_sbrd_clamp_name_length_99:
    cmp rsi, 0
    jge .Lelse_sbrd_clamp_name_length_100
    xor eax, eax
    jmp .Lret_sbrd_clamp_name_length_98
.Lelse_sbrd_clamp_name_length_100:
    cmp rdi, rsi
    jle .Lelse_sbrd_clamp_name_length_101
    mov rax, rsi
    jmp .Lret_sbrd_clamp_name_length_98
.Lelse_sbrd_clamp_name_length_101:
    mov rax, rdi
.Lret_sbrd_clamp_name_length_98:
    ret

    .globl sbrd_collision_rule_valid
    .type sbrd_collision_rule_valid, @function
sbrd_collision_rule_valid:
    cmp rdi, 0
    jge .Lelse_sbrd_collision_rule_valid_103
    xor eax, eax
    jmp .Lret_sbrd_collision_rule_valid_102
.Lelse_sbrd_collision_rule_valid_103:
    cmp rdi, 3
    jle .Lelse_sbrd_collision_rule_valid_104
    xor eax, eax
    jmp .Lret_sbrd_collision_rule_valid_102
.Lelse_sbrd_collision_rule_valid_104:
    mov rax, 1
.Lret_sbrd_collision_rule_valid_102:
    ret

    .globl sbrd_collision_push
    .type sbrd_collision_push, @function
sbrd_collision_push:
    mov r8, rdx
    cmp rdi, 0
    jne .Lelse_sbrd_collision_push_106
    mov rax, 1
    jmp .Lret_sbrd_collision_push_105
.Lelse_sbrd_collision_push_106:
    cmp rdi, 1
    jne .Lelse_sbrd_collision_push_107
    xor eax, eax
    jmp .Lret_sbrd_collision_push_105
.Lelse_sbrd_collision_push_107:
    cmp rdi, 2
    jne .Lelse_sbrd_collision_push_108
    cmp rsi, 0
    je .Lelse_sbrd_collision_push_109
    mov rax, 1
    jmp .Lret_sbrd_collision_push_105
.Lelse_sbrd_collision_push_109:
    xor eax, eax
    jmp .Lret_sbrd_collision_push_105
.Lelse_sbrd_collision_push_108:
    cmp rdi, 3
    jne .Lelse_sbrd_collision_push_110
    cmp r8, 0
    je .Lelse_sbrd_collision_push_111
    mov rax, 1
    jmp .Lret_sbrd_collision_push_105
.Lelse_sbrd_collision_push_111:
    xor eax, eax
    jmp .Lret_sbrd_collision_push_105
.Lelse_sbrd_collision_push_110:
    xor eax, eax
.Lret_sbrd_collision_push_105:
    ret

    .globl sbrd_can_see_friendly_invisibles
    .type sbrd_can_see_friendly_invisibles, @function
sbrd_can_see_friendly_invisibles:
    cmp rdi, 0
    jne .Lelse_sbrd_can_see_friendly_invisibles_113
    mov rax, 1
    jmp .Lret_sbrd_can_see_friendly_invisibles_112
.Lelse_sbrd_can_see_friendly_invisibles_113:
    cmp rdi, 1
    jne .Lelse_sbrd_can_see_friendly_invisibles_114
    xor eax, eax
    jmp .Lret_sbrd_can_see_friendly_invisibles_112
.Lelse_sbrd_can_see_friendly_invisibles_114:
    cmp rdi, 2
    jne .Lelse_sbrd_can_see_friendly_invisibles_115
    cmp rsi, 0
    je .Lelse_sbrd_can_see_friendly_invisibles_116
    mov rax, 1
    jmp .Lret_sbrd_can_see_friendly_invisibles_112
.Lelse_sbrd_can_see_friendly_invisibles_116:
    xor eax, eax
    jmp .Lret_sbrd_can_see_friendly_invisibles_112
.Lelse_sbrd_can_see_friendly_invisibles_115:
    cmp rdi, 3
    jne .Lelse_sbrd_can_see_friendly_invisibles_117
    cmp rsi, 0
    je .Lelse_sbrd_can_see_friendly_invisibles_118
    xor eax, eax
    jmp .Lret_sbrd_can_see_friendly_invisibles_112
.Lelse_sbrd_can_see_friendly_invisibles_118:
    mov rax, 1
    jmp .Lret_sbrd_can_see_friendly_invisibles_112
.Lelse_sbrd_can_see_friendly_invisibles_117:
    xor eax, eax
.Lret_sbrd_can_see_friendly_invisibles_112:
    ret

    .globl sbrd_name_tag_visible
    .type sbrd_name_tag_visible, @function
sbrd_name_tag_visible:
    cmp rdi, 0
    jne .Lelse_sbrd_name_tag_visible_120
    mov rax, 1
    jmp .Lret_sbrd_name_tag_visible_119
.Lelse_sbrd_name_tag_visible_120:
    cmp rdi, 1
    jne .Lelse_sbrd_name_tag_visible_121
    xor eax, eax
    jmp .Lret_sbrd_name_tag_visible_119
.Lelse_sbrd_name_tag_visible_121:
    cmp rdi, 2
    jne .Lelse_sbrd_name_tag_visible_122
    cmp rsi, 0
    je .Lelse_sbrd_name_tag_visible_123
    mov rax, 1
    jmp .Lret_sbrd_name_tag_visible_119
.Lelse_sbrd_name_tag_visible_123:
    xor eax, eax
    jmp .Lret_sbrd_name_tag_visible_119
.Lelse_sbrd_name_tag_visible_122:
    cmp rdi, 3
    jne .Lelse_sbrd_name_tag_visible_124
    cmp rsi, 0
    je .Lelse_sbrd_name_tag_visible_125
    xor eax, eax
    jmp .Lret_sbrd_name_tag_visible_119
.Lelse_sbrd_name_tag_visible_125:
    mov rax, 1
    jmp .Lret_sbrd_name_tag_visible_119
.Lelse_sbrd_name_tag_visible_124:
    xor eax, eax
.Lret_sbrd_name_tag_visible_119:
    ret

    .globl sbrd_prefix_visible
    .type sbrd_prefix_visible, @function
sbrd_prefix_visible:
    cmp rdi, 0
    jne .Lelse_sbrd_prefix_visible_127
    mov rax, 1
    jmp .Lret_sbrd_prefix_visible_126
.Lelse_sbrd_prefix_visible_127:
    cmp rdi, 1
    jne .Lelse_sbrd_prefix_visible_128
    cmp rsi, 0
    je .Lelse_sbrd_prefix_visible_129
    mov rax, 1
    jmp .Lret_sbrd_prefix_visible_126
.Lelse_sbrd_prefix_visible_129:
    xor eax, eax
    jmp .Lret_sbrd_prefix_visible_126
.Lelse_sbrd_prefix_visible_128:
    cmp rdi, 2
    jne .Lelse_sbrd_prefix_visible_130
    cmp rsi, 0
    je .Lelse_sbrd_prefix_visible_131
    xor eax, eax
    jmp .Lret_sbrd_prefix_visible_126
.Lelse_sbrd_prefix_visible_131:
    mov rax, 1
    jmp .Lret_sbrd_prefix_visible_126
.Lelse_sbrd_prefix_visible_130:
    cmp rdi, 3
    jne .Lelse_sbrd_prefix_visible_132
    xor eax, eax
    jmp .Lret_sbrd_prefix_visible_126
.Lelse_sbrd_prefix_visible_132:
    xor eax, eax
.Lret_sbrd_prefix_visible_126:
    ret

    .globl sbrd_death_message_visible
    .type sbrd_death_message_visible, @function
sbrd_death_message_visible:
    cmp rdi, 0
    jne .Lelse_sbrd_death_message_visible_134
    mov rax, 1
    jmp .Lret_sbrd_death_message_visible_133
.Lelse_sbrd_death_message_visible_134:
    cmp rdi, 1
    jne .Lelse_sbrd_death_message_visible_135
    xor eax, eax
    jmp .Lret_sbrd_death_message_visible_133
.Lelse_sbrd_death_message_visible_135:
    cmp rdi, 2
    jne .Lelse_sbrd_death_message_visible_136
    cmp rsi, 0
    je .Lelse_sbrd_death_message_visible_137
    mov rax, 1
    jmp .Lret_sbrd_death_message_visible_133
.Lelse_sbrd_death_message_visible_137:
    xor eax, eax
    jmp .Lret_sbrd_death_message_visible_133
.Lelse_sbrd_death_message_visible_136:
    cmp rdi, 3
    jne .Lelse_sbrd_death_message_visible_138
    cmp rsi, 0
    je .Lelse_sbrd_death_message_visible_139
    xor eax, eax
    jmp .Lret_sbrd_death_message_visible_133
.Lelse_sbrd_death_message_visible_139:
    mov rax, 1
    jmp .Lret_sbrd_death_message_visible_133
.Lelse_sbrd_death_message_visible_138:
    xor eax, eax
.Lret_sbrd_death_message_visible_133:
    ret

    .globl sbrd_visibility_rule_valid
    .type sbrd_visibility_rule_valid, @function
sbrd_visibility_rule_valid:
    cmp rdi, 0
    jge .Lelse_sbrd_visibility_rule_valid_141
    xor eax, eax
    jmp .Lret_sbrd_visibility_rule_valid_140
.Lelse_sbrd_visibility_rule_valid_141:
    cmp rdi, 3
    jle .Lelse_sbrd_visibility_rule_valid_142
    xor eax, eax
    jmp .Lret_sbrd_visibility_rule_valid_140
.Lelse_sbrd_visibility_rule_valid_142:
    mov rax, 1
.Lret_sbrd_visibility_rule_valid_140:
    ret

    .globl sbrd_friendly_fire_allowed
    .type sbrd_friendly_fire_allowed, @function
sbrd_friendly_fire_allowed:
    cmp rdi, 0
    je .Lelse_sbrd_friendly_fire_allowed_144
    mov rax, 1
    jmp .Lret_sbrd_friendly_fire_allowed_143
.Lelse_sbrd_friendly_fire_allowed_144:
    xor eax, eax
.Lret_sbrd_friendly_fire_allowed_143:
    ret

    .globl sbrd_team_line_parts
    .type sbrd_team_line_parts, @function
sbrd_team_line_parts:
    mov r8, rdx
    cmp rdi, 0
    jge .Lelse_sbrd_team_line_parts_146
    xor edi, edi
.Lelse_sbrd_team_line_parts_146:
    cmp rsi, 0
    jge .Lelse_sbrd_team_line_parts_147
    xor esi, esi
.Lelse_sbrd_team_line_parts_147:
    cmp r8, 0
    jge .Lelse_sbrd_team_line_parts_148
    xor r8d, r8d
.Lelse_sbrd_team_line_parts_148:
    mov r9, rdi
    add r9, rsi
    add r9, r8
    mov rax, r9
.Lret_sbrd_team_line_parts_145:
    ret

    .globl sbrd_team_text_width
    .type sbrd_team_text_width, @function
sbrd_team_text_width:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    call sbrd_team_line_parts
    imul rax, rax, 6
.Lret_sbrd_team_text_width_149:
    pop r13
    pop r12
    pop rbx
    ret

    .globl sbrd_score_visible_in_list
    .type sbrd_score_visible_in_list, @function
sbrd_score_visible_in_list:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call sbrd_objective_criteria_valid
    cmp rax, 0
    jne .Lelse_sbrd_score_visible_in_list_151
    xor eax, eax
    jmp .Lret_sbrd_score_visible_in_list_150
.Lelse_sbrd_score_visible_in_list_151:
    cmp r12, 0
    jne .Lelse_sbrd_score_visible_in_list_152
    xor eax, eax
    jmp .Lret_sbrd_score_visible_in_list_150
.Lelse_sbrd_score_visible_in_list_152:
    mov rax, 1
.Lret_sbrd_score_visible_in_list_150:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl sbrd_score_visible_always
    .type sbrd_score_visible_always, @function
sbrd_score_visible_always:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call sbrd_objective_criteria_valid
    cmp rax, 0
    jne .Lelse_sbrd_score_visible_always_154
    xor eax, eax
    jmp .Lret_sbrd_score_visible_always_153
.Lelse_sbrd_score_visible_always_154:
    mov rax, 1
.Lret_sbrd_score_visible_always_153:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl sbrd_display_slot_index
    .type sbrd_display_slot_index, @function
sbrd_display_slot_index:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call sbrd_display_slot_valid
    cmp rax, 0
    jne .Lelse_sbrd_display_slot_index_156
    mov rax, -1
    jmp .Lret_sbrd_display_slot_index_155
.Lelse_sbrd_display_slot_index_156:
    mov rax, rbx
.Lret_sbrd_display_slot_index_155:
    pop rbx
    ret

    .globl sbrd_objective_has_criteria
    .type sbrd_objective_has_criteria, @function
sbrd_objective_has_criteria:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call sbrd_objective_criteria_valid
    cmp rax, 0
    jne .Lelse_sbrd_objective_has_criteria_158
    xor eax, eax
    jmp .Lret_sbrd_objective_has_criteria_157
.Lelse_sbrd_objective_has_criteria_158:
    cmp r12, 0
    jg .Lelse_sbrd_objective_has_criteria_159
    xor eax, eax
    jmp .Lret_sbrd_objective_has_criteria_157
.Lelse_sbrd_objective_has_criteria_159:
    mov rax, 1
.Lret_sbrd_objective_has_criteria_157:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl sbrd_team_color_from_hex
    .type sbrd_team_color_from_hex, @function
sbrd_team_color_from_hex:
    cmp rdi, 0
    je .Lswcase_sbrd_team_color_from_hex_161
    cmp rdi, 170
    je .Lswcase_sbrd_team_color_from_hex_162
    cmp rdi, 43520
    je .Lswcase_sbrd_team_color_from_hex_163
    cmp rdi, 43690
    je .Lswcase_sbrd_team_color_from_hex_164
    cmp rdi, 5592405
    je .Lswcase_sbrd_team_color_from_hex_165
    cmp rdi, 5592575
    je .Lswcase_sbrd_team_color_from_hex_166
    cmp rdi, 5635925
    je .Lswcase_sbrd_team_color_from_hex_167
    cmp rdi, 5636095
    je .Lswcase_sbrd_team_color_from_hex_168
    cmp rdi, 11141120
    je .Lswcase_sbrd_team_color_from_hex_169
    cmp rdi, 11141290
    je .Lswcase_sbrd_team_color_from_hex_170
    cmp rdi, 11184810
    je .Lswcase_sbrd_team_color_from_hex_171
    cmp rdi, 16733525
    je .Lswcase_sbrd_team_color_from_hex_172
    cmp rdi, 16733695
    je .Lswcase_sbrd_team_color_from_hex_173
    cmp rdi, 16755200
    je .Lswcase_sbrd_team_color_from_hex_174
    cmp rdi, 16777045
    je .Lswcase_sbrd_team_color_from_hex_175
    cmp rdi, 16777215
    je .Lswcase_sbrd_team_color_from_hex_176
    mov rax, -1
    jmp .Lret_sbrd_team_color_from_hex_160
.Lswcase_sbrd_team_color_from_hex_161:
    xor eax, eax
    jmp .Lret_sbrd_team_color_from_hex_160
.Lswcase_sbrd_team_color_from_hex_162:
    mov rax, 1
    jmp .Lret_sbrd_team_color_from_hex_160
.Lswcase_sbrd_team_color_from_hex_163:
    mov rax, 2
    jmp .Lret_sbrd_team_color_from_hex_160
.Lswcase_sbrd_team_color_from_hex_164:
    mov rax, 3
    jmp .Lret_sbrd_team_color_from_hex_160
.Lswcase_sbrd_team_color_from_hex_165:
    mov rax, 8
    jmp .Lret_sbrd_team_color_from_hex_160
.Lswcase_sbrd_team_color_from_hex_166:
    mov rax, 9
    jmp .Lret_sbrd_team_color_from_hex_160
.Lswcase_sbrd_team_color_from_hex_167:
    mov rax, 10
    jmp .Lret_sbrd_team_color_from_hex_160
.Lswcase_sbrd_team_color_from_hex_168:
    mov rax, 11
    jmp .Lret_sbrd_team_color_from_hex_160
.Lswcase_sbrd_team_color_from_hex_169:
    mov rax, 4
    jmp .Lret_sbrd_team_color_from_hex_160
.Lswcase_sbrd_team_color_from_hex_170:
    mov rax, 5
    jmp .Lret_sbrd_team_color_from_hex_160
.Lswcase_sbrd_team_color_from_hex_171:
    mov rax, 7
    jmp .Lret_sbrd_team_color_from_hex_160
.Lswcase_sbrd_team_color_from_hex_172:
    mov rax, 12
    jmp .Lret_sbrd_team_color_from_hex_160
.Lswcase_sbrd_team_color_from_hex_173:
    mov rax, 13
    jmp .Lret_sbrd_team_color_from_hex_160
.Lswcase_sbrd_team_color_from_hex_174:
    mov rax, 6
    jmp .Lret_sbrd_team_color_from_hex_160
.Lswcase_sbrd_team_color_from_hex_175:
    mov rax, 14
    jmp .Lret_sbrd_team_color_from_hex_160
.Lswcase_sbrd_team_color_from_hex_176:
    mov rax, 15
    jmp .Lret_sbrd_team_color_from_hex_160
.Lret_sbrd_team_color_from_hex_160:
    ret

    .globl sbrd_health_display_ticks
    .type sbrd_health_display_ticks, @function
sbrd_health_display_ticks:
    cmp rdi, 0
    jg .Lelse_sbrd_health_display_ticks_178
    xor eax, eax
    jmp .Lret_sbrd_health_display_ticks_177
.Lelse_sbrd_health_display_ticks_178:
    mov rsi, rdi
    imul rsi, rsi, 10
    cmp rsi, 200
    jle .Lelse_sbrd_health_display_ticks_179
    mov rax, 200
    jmp .Lret_sbrd_health_display_ticks_177
.Lelse_sbrd_health_display_ticks_179:
    mov rax, rsi
.Lret_sbrd_health_display_ticks_177:
    ret

    .globl sbrd_sidebar_has_room
    .type sbrd_sidebar_has_room, @function
sbrd_sidebar_has_room:
    cmp rdi, 0
    jge .Lelse_sbrd_sidebar_has_room_181
    mov rax, 1
    jmp .Lret_sbrd_sidebar_has_room_180
.Lelse_sbrd_sidebar_has_room_181:
    cmp rdi, 15
    jge .Lelse_sbrd_sidebar_has_room_182
    mov rax, 1
    jmp .Lret_sbrd_sidebar_has_room_180
.Lelse_sbrd_sidebar_has_room_182:
    xor eax, eax
.Lret_sbrd_sidebar_has_room_180:
    ret

    .globl sbrd_objective_priority
    .type sbrd_objective_priority, @function
sbrd_objective_priority:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call sbrd_objective_criteria_valid
    cmp rax, 0
    jne .Lelse_sbrd_objective_priority_184
    mov rax, -1
    jmp .Lret_sbrd_objective_priority_183
.Lelse_sbrd_objective_priority_184:
    lea rax, [rbx - 2]
    cmp rax, 8
    jae .Lswout_sbrd_objective_priority_185
    lea rdx, [rip + .Ltbl_sbrd_objective_priority_3]
    movzx eax, byte ptr [rdx + rax]
    jmp .Lret_sbrd_objective_priority_183
.Lswout_sbrd_objective_priority_185:
    xor eax, eax
    jmp .Lret_sbrd_objective_priority_183
.Lret_sbrd_objective_priority_183:
    pop rbx
    ret

    .globl sbrd_score_display_value
    .type sbrd_score_display_value, @function
sbrd_score_display_value:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    cmp rbx, 0
    jne .Lelse_sbrd_score_display_value_187
    mov rax, r12
    jmp .Lret_sbrd_score_display_value_186
.Lelse_sbrd_score_display_value_187:
    cmp rbx, 1
    jne .Lelse_sbrd_score_display_value_188
    mov rdi, r12
    mov rsi, r13
    call sbrd_hearts_from_score
    jmp .Lret_sbrd_score_display_value_186
.Lelse_sbrd_score_display_value_188:
    mov rax, r12
.Lret_sbrd_score_display_value_186:
    pop r13
    pop r12
    pop rbx
    ret

    .globl sbrd_team_rule_is_restrictive
    .type sbrd_team_rule_is_restrictive, @function
sbrd_team_rule_is_restrictive:
    cmp rdi, 0
    jne .Lelse_sbrd_team_rule_is_restrictive_190
    xor eax, eax
    jmp .Lret_sbrd_team_rule_is_restrictive_189
.Lelse_sbrd_team_rule_is_restrictive_190:
    mov rax, 1
.Lret_sbrd_team_rule_is_restrictive_189:
    ret

    .globl sbrd_sidebar_red_number_enabled
    .type sbrd_sidebar_red_number_enabled, @function
sbrd_sidebar_red_number_enabled:
    cmp rdi, 0
    je .Lelse_sbrd_sidebar_red_number_enabled_192
    mov rax, 1
    jmp .Lret_sbrd_sidebar_red_number_enabled_191
.Lelse_sbrd_sidebar_red_number_enabled_192:
    xor eax, eax
.Lret_sbrd_sidebar_red_number_enabled_191:
    ret

    .globl sbrd_team_name_merge
    .type sbrd_team_name_merge, @function
sbrd_team_name_merge:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    call sbrd_team_line_parts
.Lret_sbrd_team_name_merge_193:
    pop r13
    pop r12
    pop rbx
    ret

    .globl sbrd_score_range_valid
    .type sbrd_score_range_valid, @function
sbrd_score_range_valid:
    cmp rdi, rsi
    jle .Lelse_sbrd_score_range_valid_195
    xor eax, eax
    jmp .Lret_sbrd_score_range_valid_194
.Lelse_sbrd_score_range_valid_195:
    mov rax, 1
.Lret_sbrd_score_range_valid_194:
    ret

    .globl sbrd_score_in_range
    .type sbrd_score_in_range, @function
sbrd_score_in_range:
    mov r8, rdx
    cmp rdi, rsi
    jge .Lelse_sbrd_score_in_range_197
    xor eax, eax
    jmp .Lret_sbrd_score_in_range_196
.Lelse_sbrd_score_in_range_197:
    cmp rdi, r8
    jle .Lelse_sbrd_score_in_range_198
    xor eax, eax
    jmp .Lret_sbrd_score_in_range_196
.Lelse_sbrd_score_in_range_198:
    mov rax, 1
.Lret_sbrd_score_in_range_196:
    ret

    .globl sbrd_team_members_hidden
    .type sbrd_team_members_hidden, @function
sbrd_team_members_hidden:
    cmp rdi, 1
    je .Lortrue_sbrd_team_members_hidden_201
    cmp rdi, 3
    jne .Lelse_sbrd_team_members_hidden_200
.Lortrue_sbrd_team_members_hidden_201:
    mov rax, 1
    jmp .Lret_sbrd_team_members_hidden_199
.Lelse_sbrd_team_members_hidden_200:
    xor eax, eax
.Lret_sbrd_team_members_hidden_199:
    ret

    .globl sbrd_color_count
    .type sbrd_color_count, @function
sbrd_color_count:
    mov rax, 16
.Lret_sbrd_color_count_202:
    ret

    .globl sbrd_max_sidebar_lines
    .type sbrd_max_sidebar_lines, @function
sbrd_max_sidebar_lines:
    mov rax, 15
.Lret_sbrd_max_sidebar_lines_203:
    ret

.section .rodata

    .p2align 2
.Ltbl_sbrd_color_rgb_0:
    .long 0, 170, 43520, 43690, 11141120, 11141290, 16755200, 11184810, 5592405, 5592575, 5635925, 5636095, 16733525, 16733695, 16777045
.Ltbl_sbrd_criteria_auto_updated:
    .byte 1, 1, 1, 1, 1, 1, 1, 1
.Ltbl_sbrd_criteria_default_value:
    .word 20, 20, 300, 0, 0, 0
.Ltbl_sbrd_objective_priority_3:
    .byte 1, 1, 2, 2, 2, 2, 2, 2

.section .note.GNU-stack,"",@progbits
