.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl rs_clamp
    .type rs_clamp, @function
rs_clamp:
    mov r8, rdx
    cmp rdi, rsi
    jge .Lelse_rs_clamp_2
    mov rax, rsi
    jmp .Lret_rs_clamp_1
.Lelse_rs_clamp_2:
    cmp rdi, r8
    jle .Lelse_rs_clamp_3
    mov rax, r8
    jmp .Lret_rs_clamp_1
.Lelse_rs_clamp_3:
    mov rax, rdi
.Lret_rs_clamp_1:
    ret

    .globl rs_repeater_delay
    .type rs_repeater_delay, @function
rs_repeater_delay:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    mov rsi, 1
    mov rdx, 4
    call rs_clamp
.Lret_rs_repeater_delay_4:
    pop rbx
    ret

    .globl rs_repeater_tick
    .type rs_repeater_tick, @function
rs_repeater_tick:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov rdi, rbx
    call rs_repeater_delay
    imul rax, rax, 2
    mov r13, rax
    cmp r12, 0
    jge .Lelse_rs_repeater_tick_6
    mov rax, r13
    jmp .Lret_rs_repeater_tick_5
.Lelse_rs_repeater_tick_6:
    cmp r12, r13
    jl .Lelse_rs_repeater_tick_7
    xor eax, eax
    jmp .Lret_rs_repeater_tick_5
.Lelse_rs_repeater_tick_7:
    mov rax, r13
    sub rax, r12
.Lret_rs_repeater_tick_5:
    pop r13
    pop r12
    pop rbx
    ret

    .globl rs_comparator_output
    .type rs_comparator_output, @function
rs_comparator_output:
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
    mov rdi, r12
    xor esi, esi
    mov rdx, 15
    call rs_clamp
    mov r14, rax
    mov rdi, qword ptr [rbp - 48]
    xor esi, esi
    mov rdx, 15
    call rs_clamp
    mov r15, rax
    cmp rbx, 1
    jne .Lelse_rs_comparator_output_9
    mov rax, r14
    sub rax, r15
    mov r14, rax
    cmp r14, 0
    jge .Lelse_rs_comparator_output_10
    xor eax, eax
    jmp .Lret_rs_comparator_output_8
.Lelse_rs_comparator_output_10:
    mov rax, r14
    jmp .Lret_rs_comparator_output_8
.Lelse_rs_comparator_output_9:
    cmp r13, 0
    je .Lelse_rs_comparator_output_11
    cmp r13, r14
    jle .Lelse_rs_comparator_output_12
    mov rax, r14
    jmp .Lret_rs_comparator_output_8
.Lelse_rs_comparator_output_12:
    mov rax, r13
    jmp .Lret_rs_comparator_output_8
.Lelse_rs_comparator_output_11:
    cmp r14, r15
    jl .Lelse_rs_comparator_output_13
    mov rax, r14
    jmp .Lret_rs_comparator_output_8
.Lelse_rs_comparator_output_13:
    xor eax, eax
.Lret_rs_comparator_output_8:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl rs_torch_lit
    .type rs_torch_lit, @function
rs_torch_lit:
    cmp rdi, 0
    jle .Lelse_rs_torch_lit_15
    xor eax, eax
    jmp .Lret_rs_torch_lit_14
.Lelse_rs_torch_lit_15:
    cmp rsi, 0
    jle .Lelse_rs_torch_lit_16
    xor eax, eax
    jmp .Lret_rs_torch_lit_14
.Lelse_rs_torch_lit_16:
    mov rax, 1
.Lret_rs_torch_lit_14:
    ret

    .globl rs_lamp_delay
    .type rs_lamp_delay, @function
rs_lamp_delay:
    cmp rdi, 0
    je .Lelse_rs_lamp_delay_18
    cmp rsi, 0
    jle .Lelse_rs_lamp_delay_19
    xor eax, eax
    jmp .Lret_rs_lamp_delay_17
.Lelse_rs_lamp_delay_19:
    mov rax, 1
    jmp .Lret_rs_lamp_delay_17
.Lelse_rs_lamp_delay_18:
    cmp rsi, 0
    jle .Lelse_rs_lamp_delay_20
    mov rax, 2
    jmp .Lret_rs_lamp_delay_17
.Lelse_rs_lamp_delay_20:
    mov rax, 1
.Lret_rs_lamp_delay_17:
    ret

    .globl rs_piston_speed
    .type rs_piston_speed, @function
rs_piston_speed:
    mov r8, rdx
    mov r9, 1000
    cmp rdi, 0
    je .Lelse_rs_piston_speed_22
    mov r9, 800
.Lelse_rs_piston_speed_22:
    cmp r8, 0
    jle .Lelse_rs_piston_speed_23
    mov rax, r9
    imul rax, rax, 90
    mov r10, 100
    cqo
    idiv r10
    mov r9, rax
.Lelse_rs_piston_speed_23:
    cmp rsi, 0
    je .Lelse_rs_piston_speed_24
    mov rax, r9
    imul rax, rax, 95
    mov r10, 100
    cqo
    idiv r10
    mov r9, rax
.Lelse_rs_piston_speed_24:
    mov rax, r9
.Lret_rs_piston_speed_21:
    ret

    .globl rs_observer_delay
    .type rs_observer_delay, @function
rs_observer_delay:
    mov rax, 2
.Lret_rs_observer_delay_25:
    ret

    .globl rs_tripwire_signal
    .type rs_tripwire_signal, @function
rs_tripwire_signal:
    cmp rdi, 0
    jge .Lelse_rs_tripwire_signal_27
    xor edi, edi
.Lelse_rs_tripwire_signal_27:
    cmp rdi, 15
    jle .Lelse_rs_tripwire_signal_28
    mov rdi, 15
.Lelse_rs_tripwire_signal_28:
    mov r8, rdi
    cmp r8, 0
    jne .Lelse_rs_tripwire_signal_29
    cmp rsi, 0
    jle .Lelse_rs_tripwire_signal_29
    mov r8, 1
.Lelse_rs_tripwire_signal_29:
    mov rax, r8
.Lret_rs_tripwire_signal_26:
    ret

    .globl rs_daylight_signal
    .type rs_daylight_signal, @function
rs_daylight_signal:
    push rbx
    push r12
    mov r8, rdx
    mov r9, rcx
    mov r11, rax
    mov r12, rdi
    mov rax, r12
    mov r10, 24000
    cqo
    idiv r10
    mov r12, rdx
    mov rax, r11
    cmp r12, 0
    jge .Lelse_rs_daylight_signal_31
    add r12, 24000
.Lelse_rs_daylight_signal_31:
    cmp r12, 6000
    jg .Lelse_rs_daylight_signal_32
    mov rbx, 15
    mov rcx, rax
    mov r10, r12
    mov rax, r10
    mov r11, 1500
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    sub rbx, r10
    jmp .Lendif_rs_daylight_signal_33
.Lelse_rs_daylight_signal_32:
    cmp r12, 12000
    jge .Lelse_rs_daylight_signal_34
    mov rbx, 12
    mov rcx, rax
    mov r10, r12
    sub r10, 6000
    mov rax, r10
    mov r11, 500
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    sub rbx, r10
    jmp .Lendif_rs_daylight_signal_35
.Lelse_rs_daylight_signal_34:
    xor ebx, ebx
.Lendif_rs_daylight_signal_35:
.Lendif_rs_daylight_signal_33:
    cmp rbx, 0
    jge .Lelse_rs_daylight_signal_36
    xor ebx, ebx
.Lelse_rs_daylight_signal_36:
    cmp rsi, 0
    je .Lelse_rs_daylight_signal_37
    mov rax, rbx
    imul rax, rax, 4
    mov r10, 5
    cqo
    idiv r10
    mov rbx, rax
.Lelse_rs_daylight_signal_37:
    cmp r8, 0
    je .Lelse_rs_daylight_signal_38
    mov rax, rbx
    imul rax, rax, 2
    mov r10, 3
    cqo
    idiv r10
    mov rbx, rax
.Lelse_rs_daylight_signal_38:
    cmp r9, 0
    je .Lelse_rs_daylight_signal_39
    mov rax, 15
    sub rax, rbx
    mov rbx, rax
.Lelse_rs_daylight_signal_39:
    mov rax, rbx
.Lret_rs_daylight_signal_30:
    pop r12
    pop rbx
    ret

    .globl rs_target_signal
    .type rs_target_signal, @function
rs_target_signal:
    mov r8, rdi
    cmp rsi, 0
    jg .Lelse_rs_target_signal_41
    sub r8, 1
.Lelse_rs_target_signal_41:
    cmp rsi, 4
    jne .Lelse_rs_target_signal_42
    mov r8, 15
.Lelse_rs_target_signal_42:
    cmp r8, 0
    jge .Lelse_rs_target_signal_43
    xor r8d, r8d
.Lelse_rs_target_signal_43:
    cmp r8, 15
    jle .Lelse_rs_target_signal_44
    mov r8, 15
.Lelse_rs_target_signal_44:
    mov rax, r8
.Lret_rs_target_signal_40:
    ret

    .globl rs_sculk_signal
    .type rs_sculk_signal, @function
rs_sculk_signal:
    cmp rdi, 1
    jl .Lortrue_rs_sculk_signal_47
    cmp rdi, 15
    jle .Lelse_rs_sculk_signal_46
.Lortrue_rs_sculk_signal_47:
    xor eax, eax
    jmp .Lret_rs_sculk_signal_45
.Lelse_rs_sculk_signal_46:
    cmp rsi, 0
    jle .Lelse_rs_sculk_signal_48
    xor eax, eax
    jmp .Lret_rs_sculk_signal_45
.Lelse_rs_sculk_signal_48:
    mov r8, rdi
    mov rax, r8
.Lret_rs_sculk_signal_45:
    ret

    .globl rs_wire_next
    .type rs_wire_next, @function
rs_wire_next:
    mov r8, rsi
    cmp r8, 15
    jle .Lelse_rs_wire_next_50
    mov r8, 15
.Lelse_rs_wire_next_50:
    cmp r8, 0
    jge .Lelse_rs_wire_next_51
    xor r8d, r8d
.Lelse_rs_wire_next_51:
    cmp r8, 0
    jne .Lelse_rs_wire_next_52
    xor eax, eax
    jmp .Lret_rs_wire_next_49
.Lelse_rs_wire_next_52:
    mov rax, r8
    sub rax, 1
    cmp rax, rdi
    jge .Lelse_rs_wire_next_53
    mov rax, r8
    sub rax, 1
    jmp .Lret_rs_wire_next_49
.Lelse_rs_wire_next_53:
    mov rax, rdi
.Lret_rs_wire_next_49:
    ret

    .globl rs_wire_decay
    .type rs_wire_decay, @function
rs_wire_decay:
    cmp rdi, 0
    jg .Lelse_rs_wire_decay_55
    xor eax, eax
    jmp .Lret_rs_wire_decay_54
.Lelse_rs_wire_decay_55:
    mov rax, rdi
    sub rax, 1
.Lret_rs_wire_decay_54:
    ret

    .globl rs_strong_power
    .type rs_strong_power, @function
rs_strong_power:
    cmp rsi, rdi
    jne .Lelse_rs_strong_power_57
    mov rax, 1
    jmp .Lret_rs_strong_power_56
.Lelse_rs_strong_power_57:
    xor eax, eax
.Lret_rs_strong_power_56:
    ret

    .globl rs_weak_power
    .type rs_weak_power, @function
rs_weak_power:
    cmp rsi, rdi
    jne .Lelse_rs_weak_power_59
    xor eax, eax
    jmp .Lret_rs_weak_power_58
.Lelse_rs_weak_power_59:
    mov rax, 1
.Lret_rs_weak_power_58:
    ret

    .globl rs_quasi_connected
    .type rs_quasi_connected, @function
rs_quasi_connected:
    cmp rdi, 1
    jg .Lelse_rs_quasi_connected_61
    mov rax, 1
    jmp .Lret_rs_quasi_connected_60
.Lelse_rs_quasi_connected_61:
    cmp rdi, rsi
    jg .Lelse_rs_quasi_connected_62
    mov rax, 1
    jmp .Lret_rs_quasi_connected_60
.Lelse_rs_quasi_connected_62:
    xor eax, eax
.Lret_rs_quasi_connected_60:
    ret

    .globl rs_signal_color
    .type rs_signal_color, @function
rs_signal_color:
    cmp rdi, 0
    jg .Lelse_rs_signal_color_64
    mov rax, 4849664
    jmp .Lret_rs_signal_color_63
.Lelse_rs_signal_color_64:
    cmp rdi, 4
    jge .Lelse_rs_signal_color_65
    mov rax, 7012352
    jmp .Lret_rs_signal_color_63
.Lelse_rs_signal_color_65:
    cmp rdi, 8
    jge .Lelse_rs_signal_color_66
    mov rax, 9371648
    jmp .Lret_rs_signal_color_63
.Lelse_rs_signal_color_66:
    cmp rdi, 12
    jge .Lelse_rs_signal_color_67
    mov rax, 12058624
    jmp .Lret_rs_signal_color_63
.Lelse_rs_signal_color_67:
    cmp rdi, 15
    jge .Lelse_rs_signal_color_68
    mov rax, 14680064
    jmp .Lret_rs_signal_color_63
.Lelse_rs_signal_color_68:
    mov rax, 16711680
.Lret_rs_signal_color_63:
    ret

    .globl rs_update_order
    .type rs_update_order, @function
rs_update_order:
    mov r8, rdi
    imul r8, r8, 1000
    add r8, rsi
    cmp r8, 0
    jge .Lelse_rs_update_order_70
    xor r8d, r8d
.Lelse_rs_update_order_70:
    mov rax, r8
.Lret_rs_update_order_69:
    ret

    .globl rs_should_tick
    .type rs_should_tick, @function
rs_should_tick:
    cmp rdi, rsi
    jg .Lelse_rs_should_tick_72
    mov rax, 1
    jmp .Lret_rs_should_tick_71
.Lelse_rs_should_tick_72:
    xor eax, eax
.Lret_rs_should_tick_71:
    ret

    .globl rs_is_power_source
    .type rs_is_power_source, @function
rs_is_power_source:
    cmp rdi, 21
    jae .Lout_rs_is_power_source
    lea rdx, [rip + .Ltbl_rs_is_power_source]
    movzx eax, byte ptr [rdx + rdi]
    ret
.Lout_rs_is_power_source:
    xor eax, eax
    ret

    .globl rs_rail_shape
    .type rs_rail_shape, @function
rs_rail_shape:
    mov rsi, rdi
    and rsi, 15
    cmp rsi, 6
    jae .Lswout_rs_rail_shape_75
    lea rdx, [rip + .Ltbl_rs_rail_shape_1]
    movzx eax, byte ptr [rdx + rsi]
    jmp .Lret_rs_rail_shape_74
.Lswout_rs_rail_shape_75:
    mov rax, 6
    jmp .Lret_rs_rail_shape_74
.Lret_rs_rail_shape_74:
    ret

    .globl rs_powered_rail_speed
    .type rs_powered_rail_speed, @function
rs_powered_rail_speed:
    mov r8, 400
    cmp rdi, 0
    je .Lelse_rs_powered_rail_speed_77
    add r8, 3600
.Lelse_rs_powered_rail_speed_77:
    cmp rsi, 0
    je .Lelse_rs_powered_rail_speed_78
    add r8, 800
.Lelse_rs_powered_rail_speed_78:
    cmp r8, 8000
    jle .Lelse_rs_powered_rail_speed_79
    mov r8, 8000
.Lelse_rs_powered_rail_speed_79:
    mov rax, r8
.Lret_rs_powered_rail_speed_76:
    ret

    .globl rs_redstone_block_conducts
    .type rs_redstone_block_conducts, @function
rs_redstone_block_conducts:
    cmp rdi, 4
    jae .Lout_rs_redstone_block_conducts
    lea rdx, [rip + .Ltbl_rs_redstone_block_conducts]
    movzx eax, byte ptr [rdx + rdi]
    ret
.Lout_rs_redstone_block_conducts:
    xor eax, eax
    ret

    .globl rs_gate_nand
    .type rs_gate_nand, @function
rs_gate_nand:
    cmp rdi, 0
    je .Lortrue_rs_gate_nand_83
    cmp rsi, 0
    jne .Lelse_rs_gate_nand_82
.Lortrue_rs_gate_nand_83:
    mov rax, 1
    jmp .Lret_rs_gate_nand_81
.Lelse_rs_gate_nand_82:
    xor eax, eax
.Lret_rs_gate_nand_81:
    ret

    .globl rs_gate_xor
    .type rs_gate_xor, @function
rs_gate_xor:
    cmp rdi, rsi
    jne .Lelse_rs_gate_xor_85
    xor eax, eax
    jmp .Lret_rs_gate_xor_84
.Lelse_rs_gate_xor_85:
    mov rax, 1
.Lret_rs_gate_xor_84:
    ret

    .globl rs_gate_mux
    .type rs_gate_mux, @function
rs_gate_mux:
    mov r8, rdx
    cmp r8, 0
    je .Lelse_rs_gate_mux_87
    mov rax, rsi
    jmp .Lret_rs_gate_mux_86
.Lelse_rs_gate_mux_87:
    mov rax, rdi
.Lret_rs_gate_mux_86:
    ret

    .globl rs_power_from_state
    .type rs_power_from_state, @function
rs_power_from_state:
    mov r8, rdi
    cmp r8, 0
    jge .Lelse_rs_power_from_state_89
    xor r8d, r8d
.Lelse_rs_power_from_state_89:
    cmp r8, rsi
    jle .Lelse_rs_power_from_state_90
    mov r8, rsi
.Lelse_rs_power_from_state_90:
    mov rax, r8
.Lret_rs_power_from_state_88:
    ret

    .globl rs_piston_push_limit
    .type rs_piston_push_limit, @function
rs_piston_push_limit:
    mov r8, rdx
    cmp r8, 0
    je .Lelse_rs_piston_push_limit_92
    xor eax, eax
    jmp .Lret_rs_piston_push_limit_91
.Lelse_rs_piston_push_limit_92:
    mov r9, rdi
    cmp rsi, 0
    jle .Lelse_rs_piston_push_limit_93
    mov rax, r9
    mov r10, rsi
    imul r10, r10, 2
    add rax, r10
    mov r9, rax
.Lelse_rs_piston_push_limit_93:
    cmp r9, 12
    jle .Lelse_rs_piston_push_limit_94
    xor eax, eax
    jmp .Lret_rs_piston_push_limit_91
.Lelse_rs_piston_push_limit_94:
    mov rax, 1
.Lret_rs_piston_push_limit_91:
    ret

    .globl rs_lamp_lit_after
    .type rs_lamp_lit_after, @function
rs_lamp_lit_after:
    cmp rdi, 0
    jge .Lelse_rs_lamp_lit_after_96
    xor eax, eax
    jmp .Lret_rs_lamp_lit_after_95
.Lelse_rs_lamp_lit_after_96:
    cmp rdi, rsi
    jl .Lelse_rs_lamp_lit_after_97
    mov rax, 1
    jmp .Lret_rs_lamp_lit_after_95
.Lelse_rs_lamp_lit_after_97:
    xor eax, eax
.Lret_rs_lamp_lit_after_95:
    ret

    .globl rs_comparator_reading
    .type rs_comparator_reading, @function
rs_comparator_reading:
    cmp rsi, 0
    jg .Lelse_rs_comparator_reading_99
    xor eax, eax
    jmp .Lret_rs_comparator_reading_98
.Lelse_rs_comparator_reading_99:
    cmp rdi, 0
    jg .Lelse_rs_comparator_reading_100
    xor eax, eax
    jmp .Lret_rs_comparator_reading_98
.Lelse_rs_comparator_reading_100:
    cmp rdi, rsi
    jl .Lelse_rs_comparator_reading_101
    mov rax, 15
    jmp .Lret_rs_comparator_reading_98
.Lelse_rs_comparator_reading_101:
    mov rax, 1
    mov rcx, rax
    mov r10, rdi
    imul r10, r10, 14
    mov rax, r10
    mov r11, rsi
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add rax, r10
.Lret_rs_comparator_reading_98:
    ret

.section .rodata

.Ltbl_rs_is_power_source:
    .byte 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 1
.Ltbl_rs_rail_shape_1:
    .byte 0, 1, 2, 3, 4, 5
.Ltbl_rs_redstone_block_conducts:
    .byte 0, 1, 0, 1

.section .note.GNU-stack,"",@progbits
