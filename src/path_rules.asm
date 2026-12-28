.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl path_terrain_cost
    .type path_terrain_cost, @function
path_terrain_cost:
    cmp rdi, 21
    jae .Lout_path_terrain_cost
    lea rdx, [rip + .Ltbl_path_terrain_cost]
    movzx eax, word ptr [rdx + rdi*2]
    ret
.Lout_path_terrain_cost:
    xor eax, eax
    ret

    .globl path_node_passable
    .type path_node_passable, @function
path_node_passable:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    call path_terrain_cost
    cmp rax, 0
    jle .Lelse_path_node_passable_3
    mov rax, 1
    jmp .Lret_path_node_passable_2
.Lelse_path_node_passable_3:
    xor eax, eax
.Lret_path_node_passable_2:
    pop rbx
    ret

    .globl path_is_door
    .type path_is_door, @function
path_is_door:
    cmp rdi, 16
    jge .Lelse_path_is_door_5
    xor eax, eax
    jmp .Lret_path_is_door_4
.Lelse_path_is_door_5:
    cmp rdi, 19
    jle .Lelse_path_is_door_6
    xor eax, eax
    jmp .Lret_path_is_door_4
.Lelse_path_is_door_6:
    mov rax, 1
.Lret_path_is_door_4:
    ret

    .globl path_is_closed_door
    .type path_is_closed_door, @function
path_is_closed_door:
    cmp rdi, 17
    je .Lswcase_path_is_closed_door_8
    cmp rdi, 19
    je .Lswcase_path_is_closed_door_8
    xor eax, eax
    jmp .Lret_path_is_closed_door_7
.Lswcase_path_is_closed_door_8:
    mov rax, 1
    jmp .Lret_path_is_closed_door_7
.Lret_path_is_closed_door_7:
    ret

    .globl path_door_traversable
    .type path_door_traversable, @function
path_door_traversable:
    cmp rdi, 16
    jne .Lelse_path_door_traversable_10
    mov rax, 1
    jmp .Lret_path_door_traversable_9
.Lelse_path_door_traversable_10:
    cmp rdi, 18
    jne .Lelse_path_door_traversable_11
    mov rax, 1
    jmp .Lret_path_door_traversable_9
.Lelse_path_door_traversable_11:
    cmp rdi, 17
    jne .Lelse_path_door_traversable_12
    cmp rsi, 0
    je .Lelse_path_door_traversable_13
    mov rax, 1
    jmp .Lret_path_door_traversable_9
.Lelse_path_door_traversable_13:
.Lelse_path_door_traversable_12:
    cmp rdi, 19
    jne .Lelse_path_door_traversable_14
    cmp rsi, 0
    je .Lelse_path_door_traversable_15
    mov rax, 1
    jmp .Lret_path_door_traversable_9
.Lelse_path_door_traversable_15:
.Lelse_path_door_traversable_14:
    xor eax, eax
.Lret_path_door_traversable_9:
    ret

    .globl path_effective_cost
    .type path_effective_cost, @function
path_effective_cost:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call path_is_closed_door
    cmp rax, 0
    je .Lelse_path_effective_cost_17
    mov rdi, rbx
    mov rsi, r12
    call path_door_traversable
    cmp rax, 0
    je .Lelse_path_effective_cost_18
    mov rax, 10
    jmp .Lret_path_effective_cost_16
.Lelse_path_effective_cost_18:
    xor eax, eax
    jmp .Lret_path_effective_cost_16
.Lelse_path_effective_cost_17:
    mov rdi, rbx
    call path_terrain_cost
.Lret_path_effective_cost_16:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl path_is_climbable
    .type path_is_climbable, @function
path_is_climbable:
    cmp rdi, 8
    je .Lswcase_path_is_climbable_20
    cmp rdi, 9
    je .Lswcase_path_is_climbable_20
    cmp rdi, 10
    je .Lswcase_path_is_climbable_20
    xor eax, eax
    jmp .Lret_path_is_climbable_19
.Lswcase_path_is_climbable_20:
    mov rax, 1
    jmp .Lret_path_is_climbable_19
.Lret_path_is_climbable_19:
    ret

    .globl path_is_hazard
    .type path_is_hazard, @function
path_is_hazard:
    cmp rdi, 3
    je .Lswcase_path_is_hazard_22
    cmp rdi, 4
    je .Lswcase_path_is_hazard_22
    cmp rdi, 15
    je .Lswcase_path_is_hazard_22
    xor eax, eax
    jmp .Lret_path_is_hazard_21
.Lswcase_path_is_hazard_22:
    mov rax, 1
    jmp .Lret_path_is_hazard_21
.Lret_path_is_hazard_21:
    ret

    .globl path_break_penalty
    .type path_break_penalty, @function
path_break_penalty:
    cmp rdi, 5
    jae .Lout_path_break_penalty
    lea rdx, [rip + .Ltbl_path_break_penalty]
    movzx eax, word ptr [rdx + rdi*2]
    ret
.Lout_path_break_penalty:
    xor eax, eax
    ret

    .globl path_water_cost
    .type path_water_cost, @function
path_water_cost:
    cmp rdi, 0
    jg .Lelse_path_water_cost_25
    xor eax, eax
    jmp .Lret_path_water_cost_24
.Lelse_path_water_cost_25:
    cmp rsi, 0
    jne .Lelse_path_water_cost_26
    mov rax, 1000
    jmp .Lret_path_water_cost_24
.Lelse_path_water_cost_26:
    mov rax, 10
    mov r10, rdi
    imul r10, r10, 10
    add rax, r10
.Lret_path_water_cost_24:
    ret

    .globl path_swim_up_cost
    .type path_swim_up_cost, @function
path_swim_up_cost:
    cmp rdi, 0
    jg .Lelse_path_swim_up_cost_28
    xor eax, eax
    jmp .Lret_path_swim_up_cost_27
.Lelse_path_swim_up_cost_28:
    cmp rsi, 0
    jne .Lelse_path_swim_up_cost_29
    mov rax, 1000
    jmp .Lret_path_swim_up_cost_27
.Lelse_path_swim_up_cost_29:
    cmp rdi, 3
    jle .Lelse_path_swim_up_cost_30
    mov rax, 10
    mov r10, rdi
    imul r10, r10, 20
    add rax, r10
    jmp .Lret_path_swim_up_cost_27
.Lelse_path_swim_up_cost_30:
    mov rax, 10
    mov r10, rdi
    imul r10, r10, 10
    add rax, r10
.Lret_path_swim_up_cost_27:
    ret

    .globl path_avoid_water_penalty
    .type path_avoid_water_penalty, @function
path_avoid_water_penalty:
    cmp rdi, 0
    jg .Lelse_path_avoid_water_penalty_32
    xor eax, eax
    jmp .Lret_path_avoid_water_penalty_31
.Lelse_path_avoid_water_penalty_32:
    cmp rsi, 0
    jg .Lelse_path_avoid_water_penalty_33
    mov rax, rdi
    jmp .Lret_path_avoid_water_penalty_31
.Lelse_path_avoid_water_penalty_33:
    mov rax, rdi
    mov r10, rsi
    imul r10, r10, 100
    add rax, r10
.Lret_path_avoid_water_penalty_31:
    ret

    .globl path_apply_penalty
    .type path_apply_penalty, @function
path_apply_penalty:
    cmp rdi, 0
    jg .Lelse_path_apply_penalty_35
    xor eax, eax
    jmp .Lret_path_apply_penalty_34
.Lelse_path_apply_penalty_35:
    cmp rsi, 0
    jg .Lelse_path_apply_penalty_36
    mov rax, rdi
    jmp .Lret_path_apply_penalty_34
.Lelse_path_apply_penalty_36:
    mov rax, rdi
    add rax, rsi
.Lret_path_apply_penalty_34:
    ret

    .globl path_vertical_penalty
    .type path_vertical_penalty, @function
path_vertical_penalty:
    cmp rdi, 0
    jle .Lelse_path_vertical_penalty_38
    mov rax, rdi
    imul rax, rax, 200
    jmp .Lret_path_vertical_penalty_37
.Lelse_path_vertical_penalty_38:
    cmp rdi, 0
    jne .Lelse_path_vertical_penalty_39
    xor eax, eax
    jmp .Lret_path_vertical_penalty_37
.Lelse_path_vertical_penalty_39:
    xor esi, esi
    sub rsi, rdi
    cmp rsi, 3
    jg .Lelse_path_vertical_penalty_40
    mov rax, rsi
    imul rax, rax, 10
    jmp .Lret_path_vertical_penalty_37
.Lelse_path_vertical_penalty_40:
    mov rax, 1000
    mov r10, rsi
    imul r10, r10, 50
    add rax, r10
.Lret_path_vertical_penalty_37:
    ret

    .globl path_move_cost
    .type path_move_cost, @function
path_move_cost:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov rdi, rbx
    mov rsi, r13
    call path_effective_cost
    mov r14, rax
    cmp r14, 0
    jg .Lelse_path_move_cost_42
    xor eax, eax
    jmp .Lret_path_move_cost_41
.Lelse_path_move_cost_42:
    mov rax, r14
    push rax
    mov rdi, r12
    sub rsp, 8
    call path_vertical_penalty
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
.Lret_path_move_cost_41:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl path_step_cost
    .type path_step_cost, @function
path_step_cost:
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
    mov rdi, rbx
    mov rsi, r13
    call path_effective_cost
    mov r14, rax
    mov rdi, r12
    mov rsi, r13
    call path_effective_cost
    mov r15, rax
    cmp r14, 0
    jg .Lelse_path_step_cost_44
    xor eax, eax
    jmp .Lret_path_step_cost_43
.Lelse_path_step_cost_44:
    cmp r15, 0
    jg .Lelse_path_step_cost_45
    xor eax, eax
    jmp .Lret_path_step_cost_43
.Lelse_path_step_cost_45:
    mov rax, r14
    add rax, r15
    mov r10, 2
    cqo
    idiv r10
    push rax
    mov rdi, qword ptr [rbp - 48]
    sub rsp, 8
    call path_vertical_penalty
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
.Lret_path_step_cost_43:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl path_abs
    .type path_abs, @function
path_abs:
    cmp rdi, 0
    jge .Lelse_path_abs_47
    xor eax, eax
    sub rax, rdi
    jmp .Lret_path_abs_46
.Lelse_path_abs_47:
    mov rax, rdi
.Lret_path_abs_46:
    ret

    .globl path_heuristic_manhattan
    .type path_heuristic_manhattan, @function
path_heuristic_manhattan:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov rdi, rbx
    call path_abs
    push rax
    mov rdi, r12
    sub rsp, 8
    call path_abs
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    push rax
    mov rdi, r13
    sub rsp, 8
    call path_abs
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
.Lret_path_heuristic_manhattan_48:
    pop r13
    pop r12
    pop rbx
    ret

    .globl path_heuristic_chebyshev
    .type path_heuristic_chebyshev, @function
path_heuristic_chebyshev:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 24
    mov rbx, rdi
    mov qword ptr [rbp - 48], rsi
    mov qword ptr [rbp - 56], rdx
    mov rdi, rbx
    call path_abs
    mov r12, rax
    mov rdi, qword ptr [rbp - 48]
    call path_abs
    mov r13, rax
    mov rdi, qword ptr [rbp - 56]
    call path_abs
    mov r14, rax
    mov r15, r12
    cmp r13, r15
    jle .Lelse_path_heuristic_chebyshev_50
    mov r15, r13
.Lelse_path_heuristic_chebyshev_50:
    cmp r14, r15
    jle .Lelse_path_heuristic_chebyshev_51
    mov r15, r14
.Lelse_path_heuristic_chebyshev_51:
    mov rax, r15
.Lret_path_heuristic_chebyshev_49:
    add rsp, 24
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl path_heuristic_octile1000
    .type path_heuristic_octile1000, @function
path_heuristic_octile1000:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 56
    mov qword ptr [rbp - 48], rdi
    mov qword ptr [rbp - 56], rsi
    mov qword ptr [rbp - 64], rdx
    mov rdi, qword ptr [rbp - 48]
    call path_abs
    mov rbx, rax
    mov rdi, qword ptr [rbp - 56]
    call path_abs
    mov r12, rax
    mov rdi, qword ptr [rbp - 64]
    call path_abs
    mov r13, rax
    mov r14, rbx
    cmp r12, r14
    jge .Lelse_path_heuristic_octile1000_53
    mov r14, r12
.Lelse_path_heuristic_octile1000_53:
    cmp r13, r14
    jge .Lelse_path_heuristic_octile1000_54
    mov r14, r13
.Lelse_path_heuristic_octile1000_54:
    mov r15, rbx
    cmp r12, r15
    jle .Lelse_path_heuristic_octile1000_55
    mov r15, r12
.Lelse_path_heuristic_octile1000_55:
    cmp r13, r15
    jle .Lelse_path_heuristic_octile1000_56
    mov r15, r13
.Lelse_path_heuristic_octile1000_56:
    mov rax, rbx
    add rax, r12
    add rax, r13
    mov qword ptr [rbp - 88], rax
    mov rax, qword ptr [rbp - 88]
    sub rax, r14
    sub rax, r15
    mov qword ptr [rbp - 80], rax
    mov rax, r15
    imul rax, rax, 1000
    mov r10, qword ptr [rbp - 80]
    imul r10, r10, 414
    add rax, r10
    mov r10, r14
    imul r10, r10, 318
    add rax, r10
.Lret_path_heuristic_octile1000_52:
    add rsp, 56
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl path_heuristic_euclid_sq
    .type path_heuristic_euclid_sq, @function
path_heuristic_euclid_sq:
    mov r8, rdx
    mov rax, rdi
    imul rax, rdi
    mov r10, rsi
    imul r10, rsi
    add rax, r10
    mov r10, r8
    imul r10, r8
    add rax, r10
.Lret_path_heuristic_euclid_sq_57:
    ret

    .globl path_heuristic
    .type path_heuristic, @function
path_heuristic:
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
    jne .Lelse_path_heuristic_59
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    call path_heuristic_manhattan
    jmp .Lret_path_heuristic_58
.Lelse_path_heuristic_59:
    cmp r14, 1
    jne .Lelse_path_heuristic_60
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    call path_heuristic_chebyshev
    jmp .Lret_path_heuristic_58
.Lelse_path_heuristic_60:
    cmp r14, 2
    jne .Lelse_path_heuristic_61
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    call path_heuristic_octile1000
    jmp .Lret_path_heuristic_58
.Lelse_path_heuristic_61:
    cmp r14, 3
    jne .Lelse_path_heuristic_62
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    call path_heuristic_euclid_sq
    jmp .Lret_path_heuristic_58
.Lelse_path_heuristic_62:
    xor eax, eax
.Lret_path_heuristic_58:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl path_euclid_within
    .type path_euclid_within, @function
path_euclid_within:
    push rbx
    push r12
    mov r8, rdx
    mov r9, rcx
    cmp r9, 0
    jge .Lelse_path_euclid_within_64
    xor eax, eax
    jmp .Lret_path_euclid_within_63
.Lelse_path_euclid_within_64:
    mov rbx, rdi
    imul rbx, rdi
    mov r10, rsi
    imul r10, rsi
    add rbx, r10
    mov r10, r8
    imul r10, r8
    add rbx, r10
    mov r12, r9
    imul r12, r9
    cmp rbx, r12
    jg .Lelse_path_euclid_within_65
    mov rax, 1
    jmp .Lret_path_euclid_within_63
.Lelse_path_euclid_within_65:
    xor eax, eax
.Lret_path_euclid_within_63:
    pop r12
    pop rbx
    ret

    .globl path_is_diagonal
    .type path_is_diagonal, @function
path_is_diagonal:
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
    mov rdi, rbx
    call path_abs
    mov r15, rax
    mov rdi, r12
    call path_abs
    mov qword ptr [rbp - 48], rax
    mov rdi, r13
    call path_abs
    mov qword ptr [rbp - 56], rax
    cmp r15, 1
    jle .Lelse_path_is_diagonal_67
    xor eax, eax
    jmp .Lret_path_is_diagonal_66
.Lelse_path_is_diagonal_67:
    cmp qword ptr [rbp - 48], 1
    jle .Lelse_path_is_diagonal_68
    xor eax, eax
    jmp .Lret_path_is_diagonal_66
.Lelse_path_is_diagonal_68:
    cmp qword ptr [rbp - 56], 1
    jle .Lelse_path_is_diagonal_69
    xor eax, eax
    jmp .Lret_path_is_diagonal_66
.Lelse_path_is_diagonal_69:
    xor r14d, r14d
    cmp rbx, 0
    je .Lelse_path_is_diagonal_70
    add r14, 1
.Lelse_path_is_diagonal_70:
    cmp r12, 0
    je .Lelse_path_is_diagonal_71
    add r14, 1
.Lelse_path_is_diagonal_71:
    cmp r13, 0
    je .Lelse_path_is_diagonal_72
    add r14, 1
.Lelse_path_is_diagonal_72:
    cmp r14, 2
    jl .Lelse_path_is_diagonal_73
    mov rax, 1
    jmp .Lret_path_is_diagonal_66
.Lelse_path_is_diagonal_73:
    xor eax, eax
.Lret_path_is_diagonal_66:
    add rsp, 24
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl path_corner_ok
    .type path_corner_ok, @function
path_corner_ok:
    cmp rdi, 0
    jne .Lelse_path_corner_ok_75
    xor eax, eax
    jmp .Lret_path_corner_ok_74
.Lelse_path_corner_ok_75:
    cmp rsi, 0
    jne .Lelse_path_corner_ok_76
    xor eax, eax
    jmp .Lret_path_corner_ok_74
.Lelse_path_corner_ok_76:
    mov rax, 1
.Lret_path_corner_ok_74:
    ret

    .globl path_diagonal_cost
    .type path_diagonal_cost, @function
path_diagonal_cost:
    cmp rdi, 0
    jg .Lelse_path_diagonal_cost_78
    mov rax, -1
    jmp .Lret_path_diagonal_cost_77
.Lelse_path_diagonal_cost_78:
    cmp rsi, 0
    jne .Lelse_path_diagonal_cost_79
    mov rax, -1
    jmp .Lret_path_diagonal_cost_77
.Lelse_path_diagonal_cost_79:
    mov rax, rdi
    imul rax, rax, 1414
    mov r10, 1000
    cqo
    idiv r10
.Lret_path_diagonal_cost_77:
    ret

    .globl path_f_cost
    .type path_f_cost, @function
path_f_cost:
    mov rax, rdi
    add rax, rsi
.Lret_path_f_cost_80:
    ret

    .globl path_tie_better
    .type path_tie_better, @function
path_tie_better:
    push rbx
    push r12
    mov r8, rdx
    mov r9, rcx
    mov rbx, rdi
    add rbx, rsi
    mov r12, r8
    add r12, r9
    cmp rbx, r12
    jge .Lelse_path_tie_better_82
    mov rax, 1
    jmp .Lret_path_tie_better_81
.Lelse_path_tie_better_82:
    cmp rbx, r12
    jle .Lelse_path_tie_better_83
    xor eax, eax
    jmp .Lret_path_tie_better_81
.Lelse_path_tie_better_83:
    cmp rdi, r8
    jle .Lelse_path_tie_better_84
    mov rax, 1
    jmp .Lret_path_tie_better_81
.Lelse_path_tie_better_84:
    cmp rdi, r8
    jge .Lelse_path_tie_better_85
    xor eax, eax
    jmp .Lret_path_tie_better_81
.Lelse_path_tie_better_85:
    xor eax, eax
.Lret_path_tie_better_81:
    pop r12
    pop rbx
    ret

    .globl path_f_weighted
    .type path_f_weighted, @function
path_f_weighted:
    mov r8, rdx
    cmp r8, 100
    jge .Lelse_path_f_weighted_87
    mov r8, 100
.Lelse_path_f_weighted_87:
    cmp r8, 3000
    jle .Lelse_path_f_weighted_88
    mov r8, 3000
.Lelse_path_f_weighted_88:
    mov rax, rdi
    imul rax, rax, 1000
    mov r10, rsi
    imul r10, r8
    add rax, r10
.Lret_path_f_weighted_86:
    ret

    .globl path_priority_better
    .type path_priority_better, @function
path_priority_better:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 24
    mov rbx, rdi
    mov qword ptr [rbp - 48], rsi
    mov r12, rdx
    mov r13, rcx
    mov qword ptr [rbp - 56], r8
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 48]
    mov rdx, r12
    call path_f_weighted
    mov r14, rax
    mov rdi, r13
    mov rsi, qword ptr [rbp - 56]
    mov rdx, r12
    call path_f_weighted
    mov r15, rax
    cmp r14, r15
    jge .Lelse_path_priority_better_90
    mov rax, 1
    jmp .Lret_path_priority_better_89
.Lelse_path_priority_better_90:
    cmp r14, r15
    jle .Lelse_path_priority_better_91
    xor eax, eax
    jmp .Lret_path_priority_better_89
.Lelse_path_priority_better_91:
    cmp rbx, r13
    jle .Lelse_path_priority_better_92
    mov rax, 1
    jmp .Lret_path_priority_better_89
.Lelse_path_priority_better_92:
    xor eax, eax
.Lret_path_priority_better_89:
    add rsp, 24
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl path_max_iterations
    .type path_max_iterations, @function
path_max_iterations:
    cmp rdi, 0
    jge .Lelse_path_max_iterations_94
    mov rax, 100
    jmp .Lret_path_max_iterations_93
.Lelse_path_max_iterations_94:
    cmp rsi, 0
    jge .Lelse_path_max_iterations_95
    xor esi, esi
.Lelse_path_max_iterations_95:
    mov r8, rdi
    imul r8, r8, 4
    mov r10, rsi
    imul r10, r10, 2
    add r8, r10
    cmp r8, 100
    jge .Lelse_path_max_iterations_96
    mov rax, 100
    jmp .Lret_path_max_iterations_93
.Lelse_path_max_iterations_96:
    cmp r8, 20000
    jle .Lelse_path_max_iterations_97
    mov rax, 20000
    jmp .Lret_path_max_iterations_93
.Lelse_path_max_iterations_97:
    mov rax, r8
.Lret_path_max_iterations_93:
    ret

    .globl path_stuck
    .type path_stuck, @function
path_stuck:
    mov r8, rdx
    cmp rdi, 0
    jle .Lelse_path_stuck_99
    xor eax, eax
    jmp .Lret_path_stuck_98
.Lelse_path_stuck_99:
    cmp r8, 0
    jg .Lelse_path_stuck_100
    xor eax, eax
    jmp .Lret_path_stuck_98
.Lelse_path_stuck_100:
    cmp rsi, r8
    jl .Lelse_path_stuck_101
    mov rax, 1
    jmp .Lret_path_stuck_98
.Lelse_path_stuck_101:
    xor eax, eax
.Lret_path_stuck_98:
    ret

    .globl path_should_recalc
    .type path_should_recalc, @function
path_should_recalc:
    mov r8, rdx
    cmp r8, 0
    je .Lelse_path_should_recalc_103
    mov rax, 1
    jmp .Lret_path_should_recalc_102
.Lelse_path_should_recalc_103:
    cmp rdi, 0
    jg .Lelse_path_should_recalc_104
    xor eax, eax
    jmp .Lret_path_should_recalc_102
.Lelse_path_should_recalc_104:
    mov rax, rsi
    mov r10, rdi
    cqo
    idiv r10
    mov rax, rdx
    cmp rax, 0
    jne .Lelse_path_should_recalc_105
    mov rax, 1
    jmp .Lret_path_should_recalc_102
.Lelse_path_should_recalc_105:
    xor eax, eax
.Lret_path_should_recalc_102:
    ret

    .globl path_can_step_up
    .type path_can_step_up, @function
path_can_step_up:
    cmp rsi, 0
    jge .Lelse_path_can_step_up_107
    xor eax, eax
    jmp .Lret_path_can_step_up_106
.Lelse_path_can_step_up_107:
    cmp rdi, 0
    jge .Lelse_path_can_step_up_108
    mov rax, 1
    jmp .Lret_path_can_step_up_106
.Lelse_path_can_step_up_108:
    cmp rdi, rsi
    jg .Lelse_path_can_step_up_109
    mov rax, 1
    jmp .Lret_path_can_step_up_106
.Lelse_path_can_step_up_109:
    xor eax, eax
.Lret_path_can_step_up_106:
    ret

    .globl path_can_drop
    .type path_can_drop, @function
path_can_drop:
    cmp rdi, 0
    jge .Lelse_path_can_drop_111
    xor eax, eax
    jmp .Lret_path_can_drop_110
.Lelse_path_can_drop_111:
    cmp rsi, 0
    jge .Lelse_path_can_drop_112
    xor eax, eax
    jmp .Lret_path_can_drop_110
.Lelse_path_can_drop_112:
    cmp rdi, rsi
    jg .Lelse_path_can_drop_113
    mov rax, 1
    jmp .Lret_path_can_drop_110
.Lelse_path_can_drop_113:
    xor eax, eax
.Lret_path_can_drop_110:
    ret

    .globl path_pack
    .type path_pack, @function
path_pack:
    mov r8, rdx
    mov r9, rdi
    and r9, 2097151
    shl r9, 42
    mov rax, r9
    mov r10, rsi
    and r10, 4095
    shl r10, 30
    or rax, r10
    mov r9, rax
    mov rax, r9
    mov r10, r8
    and r10, 1073741823
    or rax, r10
    mov r9, rax
    mov rax, r9
.Lret_path_pack_114:
    ret

    .globl path_unpack_x
    .type path_unpack_x, @function
path_unpack_x:
    mov rax, rdi
    sar rax, 42
    and rax, 2097151
.Lret_path_unpack_x_115:
    ret

    .globl path_unpack_y
    .type path_unpack_y, @function
path_unpack_y:
    mov rax, rdi
    sar rax, 30
    and rax, 4095
.Lret_path_unpack_y_116:
    ret

    .globl path_unpack_z
    .type path_unpack_z, @function
path_unpack_z:
    mov rax, rdi
    and rax, 1073741823
.Lret_path_unpack_z_117:
    ret

    .globl path_dir8
    .type path_dir8, @function
path_dir8:
    cmp rdi, 0
    jne .Lelse_path_dir8_119
    cmp rsi, 0
    jne .Lelse_path_dir8_119
    mov rax, -1
    jmp .Lret_path_dir8_118
.Lelse_path_dir8_119:
    cmp rdi, 0
    jne .Lelse_path_dir8_120
    cmp rsi, 0
    jge .Lelse_path_dir8_121
    xor eax, eax
    jmp .Lret_path_dir8_118
.Lelse_path_dir8_121:
    mov rax, 4
    jmp .Lret_path_dir8_118
.Lelse_path_dir8_120:
    cmp rsi, 0
    jne .Lelse_path_dir8_122
    cmp rdi, 0
    jle .Lelse_path_dir8_123
    mov rax, 2
    jmp .Lret_path_dir8_118
.Lelse_path_dir8_123:
    mov rax, 6
    jmp .Lret_path_dir8_118
.Lelse_path_dir8_122:
    cmp rdi, 0
    jle .Lelse_path_dir8_124
    cmp rsi, 0
    jge .Lelse_path_dir8_125
    mov rax, 1
    jmp .Lret_path_dir8_118
.Lelse_path_dir8_125:
    mov rax, 3
    jmp .Lret_path_dir8_118
.Lelse_path_dir8_124:
    cmp rsi, 0
    jge .Lelse_path_dir8_126
    mov rax, 7
    jmp .Lret_path_dir8_118
.Lelse_path_dir8_126:
    mov rax, 5
.Lret_path_dir8_118:
    ret

    .globl path_dir_dx
    .type path_dir_dx, @function
path_dir_dx:
    lea rax, [rdi - 1]
    cmp rax, 7
    jae .Lout_path_dir_dx
    lea rdx, [rip + .Ltbl_path_dir_dx]
    movsx rax, byte ptr [rdx + rax]
    ret
.Lout_path_dir_dx:
    xor eax, eax
    ret

    .globl path_dir_dz
    .type path_dir_dz, @function
path_dir_dz:
    cmp rdi, 8
    jae .Lout_path_dir_dz
    lea rdx, [rip + .Ltbl_path_dir_dz]
    movsx rax, byte ptr [rdx + rdi]
    ret
.Lout_path_dir_dz:
    xor eax, eax
    ret

    .globl path_rotate_dir
    .type path_rotate_dir, @function
path_rotate_dir:
    cmp rdi, 0
    jge .Lelse_path_rotate_dir_130
    mov rax, -1
    jmp .Lret_path_rotate_dir_129
.Lelse_path_rotate_dir_130:
    cmp rdi, 7
    jle .Lelse_path_rotate_dir_131
    mov rax, -1
    jmp .Lret_path_rotate_dir_129
.Lelse_path_rotate_dir_131:
    mov rax, rsi
    mov r10, 8
    cqo
    idiv r10
    mov rax, rdx
    mov rsi, rax
    mov r8, rdi
    add r8, rsi
    mov rax, r8
    mov r10, 8
    cqo
    idiv r10
    mov rax, rdx
    mov r8, rax
    cmp r8, 0
    jge .Lelse_path_rotate_dir_132
    add r8, 8
.Lelse_path_rotate_dir_132:
    mov rax, r8
.Lret_path_rotate_dir_129:
    ret

    .globl path_opposite_dir
    .type path_opposite_dir, @function
path_opposite_dir:
    push rbx
    mov rbx, rdi
    cmp rbx, 0
    jge .Lelse_path_opposite_dir_134
    mov rax, -1
    jmp .Lret_path_opposite_dir_133
.Lelse_path_opposite_dir_134:
    cmp rbx, 7
    jle .Lelse_path_opposite_dir_135
    mov rax, -1
    jmp .Lret_path_opposite_dir_133
.Lelse_path_opposite_dir_135:
    mov rdi, rbx
    mov rsi, 4
    call path_rotate_dir
.Lret_path_opposite_dir_133:
    pop rbx
    ret

    .globl path_chunk_of
    .type path_chunk_of, @function
path_chunk_of:
    mov rax, rdi
    sar rax, 4
.Lret_path_chunk_of_136:
    ret

    .globl path_local_of
    .type path_local_of, @function
path_local_of:
    mov rax, rdi
    and rax, 15
.Lret_path_local_of_137:
    ret

    .globl path_region_of
    .type path_region_of, @function
path_region_of:
    mov rax, rdi
    sar rax, 9
.Lret_path_region_of_138:
    ret

    .globl path_region_local
    .type path_region_local, @function
path_region_local:
    mov rax, rdi
    and rax, 511
.Lret_path_region_local_139:
    ret

    .globl path_region_key
    .type path_region_key, @function
path_region_key:
    mov rax, rdi
    mov r10, 4294967295
    and rax, r10
    shl rax, 32
    mov r10, rsi
    mov r11, 4294967295
    and r10, r11
    or rax, r10
.Lret_path_region_key_140:
    ret

    .globl path_region_key_x
    .type path_region_key_x, @function
path_region_key_x:
    mov rax, rdi
    sar rax, 32
    mov r10, 4294967295
    and rax, r10
.Lret_path_region_key_x_141:
    ret

    .globl path_region_key_z
    .type path_region_key_z, @function
path_region_key_z:
    mov rax, rdi
    mov r10, 4294967295
    and rax, r10
.Lret_path_region_key_z_142:
    ret

    .globl path_pos_manhattan
    .type path_pos_manhattan, @function
path_pos_manhattan:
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
    mov r15, r8
    mov qword ptr [rbp - 48], r9
    mov rdi, rbx
    sub rdi, r14
    call path_abs
    push rax
    mov rdi, r12
    sub rdi, r15
    sub rsp, 8
    call path_abs
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    push rax
    mov rdi, r13
    sub rdi, qword ptr [rbp - 48]
    sub rsp, 8
    call path_abs
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
.Lret_path_pos_manhattan_143:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl path_waypoint_reached
    .type path_waypoint_reached, @function
path_waypoint_reached:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov r14, rcx
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    mov rcx, r14
    call path_euclid_within
.Lret_path_waypoint_reached_144:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl path_repath_needed
    .type path_repath_needed, @function
path_repath_needed:
    mov r8, rdx
    cmp r8, 0
    jge .Lelse_path_repath_needed_146
    xor eax, eax
    jmp .Lret_path_repath_needed_145
.Lelse_path_repath_needed_146:
    mov rax, rdi
    imul rax, rdi
    mov r10, rsi
    imul r10, rsi
    add rax, r10
    cmp rax, r8
    jle .Lelse_path_repath_needed_147
    mov rax, 1
    jmp .Lret_path_repath_needed_145
.Lelse_path_repath_needed_147:
    xor eax, eax
.Lret_path_repath_needed_145:
    ret

    .globl path_max_drop_by_diff
    .type path_max_drop_by_diff, @function
path_max_drop_by_diff:
    cmp rdi, 0
    jge .Lelse_path_max_drop_by_diff_149
    xor eax, eax
    jmp .Lret_path_max_drop_by_diff_148
.Lelse_path_max_drop_by_diff_149:
    cmp rdi, 3
    jle .Lelse_path_max_drop_by_diff_150
    mov rax, 4
    jmp .Lret_path_max_drop_by_diff_148
.Lelse_path_max_drop_by_diff_150:
    mov rax, 1
    add rax, rdi
.Lret_path_max_drop_by_diff_148:
    ret

    .globl path_node_open
    .type path_node_open, @function
path_node_open:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    mov rsi, r12
    call path_effective_cost
    cmp rax, 0
    jle .Lelse_path_node_open_152
    mov rax, 1
    jmp .Lret_path_node_open_151
.Lelse_path_node_open_152:
    xor eax, eax
.Lret_path_node_open_151:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl path_door_open_ticks
    .type path_door_open_ticks, @function
path_door_open_ticks:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call path_is_closed_door
    cmp rax, 0
    jne .Lelse_path_door_open_ticks_154
    xor eax, eax
    jmp .Lret_path_door_open_ticks_153
.Lelse_path_door_open_ticks_154:
    cmp r12, 0
    jne .Lelse_path_door_open_ticks_155
    xor eax, eax
    jmp .Lret_path_door_open_ticks_153
.Lelse_path_door_open_ticks_155:
    mov rax, 10
.Lret_path_door_open_ticks_153:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl path_budget_ok
    .type path_budget_ok, @function
path_budget_ok:
    cmp rsi, 0
    jge .Lelse_path_budget_ok_157
    xor eax, eax
    jmp .Lret_path_budget_ok_156
.Lelse_path_budget_ok_157:
    cmp rdi, 0
    jge .Lelse_path_budget_ok_158
    xor eax, eax
    jmp .Lret_path_budget_ok_156
.Lelse_path_budget_ok_158:
    cmp rdi, rsi
    jg .Lelse_path_budget_ok_159
    mov rax, 1
    jmp .Lret_path_budget_ok_156
.Lelse_path_budget_ok_159:
    xor eax, eax
.Lret_path_budget_ok_156:
    ret

.section .rodata

.Ltbl_path_terrain_cost:
    .word 10, 10, 20, 400, 160, 250, 80, 20, 10, 10, 10, 5, 10, 6, 4, 10, 10, 0, 10, 0, 10
.Ltbl_path_break_penalty:
    .word 20, 40, 150, 1000, 80
.Ltbl_path_dir_dx:
    .byte 1, 1, 1, 0, -1, -1, -1
.Ltbl_path_dir_dz:
    .byte -1, -1, 0, 1, 1, 1, 0, -1

.section .note.GNU-stack,"",@progbits
