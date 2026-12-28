.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl container_shift_to_chest
    .type container_shift_to_chest, @function
container_shift_to_chest:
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
    mov r12, rcx
    mov r13, r8
    cmp rbx, 0
    jne .Lelse_container_shift_to_chest_2
    mov rax, -1
    jmp .Lret_container_shift_to_chest_1
.Lelse_container_shift_to_chest_2:
    cmp qword ptr [rbp - 48], 0
    jne .Lelse_container_shift_to_chest_3
    mov rax, -1
    jmp .Lret_container_shift_to_chest_1
.Lelse_container_shift_to_chest_3:
    cmp qword ptr [rbp - 56], 0
    jne .Lelse_container_shift_to_chest_4
    mov rax, -1
    jmp .Lret_container_shift_to_chest_1
.Lelse_container_shift_to_chest_4:
    cmp r12, 0
    jge .Lelse_container_shift_to_chest_5
    xor r12d, r12d
.Lelse_container_shift_to_chest_5:
    cmp r13, 36
    jle .Lelse_container_shift_to_chest_6
    mov r13, 36
.Lelse_container_shift_to_chest_6:
    xor r15d, r15d
    mov r14, r12
.Lwhile_container_shift_to_chest_7:
    cmp r14, r13
    jge .Lendwhile_container_shift_to_chest_8
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 48]
    mov rdx, r14
    mov rcx, qword ptr [rbp - 56]
    call chest_add_from_slot
    mov qword ptr [rbp - 64], rax
    mov rax, r15
    add rax, qword ptr [rbp - 64]
    mov r15, rax
    add r14, 1
    jmp .Lwhile_container_shift_to_chest_7
.Lendwhile_container_shift_to_chest_8:
    mov rax, r15
.Lret_container_shift_to_chest_1:
    add rsp, 24
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl container_shift_to_player
    .type container_shift_to_player, @function
container_shift_to_player:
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
    cmp rbx, 0
    jne .Lelse_container_shift_to_player_10
    mov rax, -1
    jmp .Lret_container_shift_to_player_9
.Lelse_container_shift_to_player_10:
    cmp r12, 0
    jne .Lelse_container_shift_to_player_11
    mov rax, -1
    jmp .Lret_container_shift_to_player_9
.Lelse_container_shift_to_player_11:
    cmp r13, 0
    jne .Lelse_container_shift_to_player_12
    mov rax, -1
    jmp .Lret_container_shift_to_player_9
.Lelse_container_shift_to_player_12:
    mov rdi, rbx
    call chest_slot_count
    mov qword ptr [rbp - 48], rax
    xor r15d, r15d
    xor r14d, r14d
.Lwhile_container_shift_to_player_13:
    cmp r14, qword ptr [rbp - 48]
    jge .Lendwhile_container_shift_to_player_14
    mov rdi, rbx
    mov rsi, r14
    mov rdx, r12
    mov rcx, r13
    call chest_move_to_player
    mov qword ptr [rbp - 56], rax
    mov rax, r15
    add rax, qword ptr [rbp - 56]
    mov r15, rax
    add r14, 1
    jmp .Lwhile_container_shift_to_player_13
.Lendwhile_container_shift_to_player_14:
    mov rax, r15
.Lret_container_shift_to_player_9:
    add rsp, 24
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl container_push_item
    .type container_push_item, @function
container_push_item:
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
    jne .Lelse_container_push_item_16
    mov rax, -1
    jmp .Lret_container_push_item_15
.Lelse_container_push_item_16:
    cmp r12, 0
    jne .Lelse_container_push_item_17
    mov rax, -1
    jmp .Lret_container_push_item_15
.Lelse_container_push_item_17:
    cmp qword ptr [rbp - 48], 0
    jne .Lelse_container_push_item_18
    mov rax, -1
    jmp .Lret_container_push_item_15
.Lelse_container_push_item_18:
    xor r15d, r15d
    xor r13d, r13d
.Lwhile_container_push_item_19:
    cmp r13, 36
    jge .Lendwhile_container_push_item_20
    mov rdi, r12
    mov rsi, r13
    call inventory_slot_ptr
    mov r14, rax
    cmp r14, 0
    je .Lelse_container_push_item_21
    mov rax, r14
    add rax, 4
    mov eax, dword ptr [rax]
    cmp rax, 0
    setg al
    movzx eax, al
    mov r10, r14
    mov r10d, dword ptr [r10]
    cmp r10, qword ptr [rbp - 56]
    sete r10b
    movzx r10d, r10b
    and rax, r10
    test rax, rax
    jz .Lelse_container_push_item_22
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    mov rcx, qword ptr [rbp - 48]
    call chest_add_from_slot
    mov qword ptr [rbp - 64], rax
    mov rax, r15
    add rax, qword ptr [rbp - 64]
    mov r15, rax
.Lelse_container_push_item_22:
.Lelse_container_push_item_21:
    add r13, 1
    jmp .Lwhile_container_push_item_19
.Lendwhile_container_push_item_20:
    mov rax, r15
.Lret_container_push_item_15:
    add rsp, 24
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl container_count_item
    .type container_count_item, @function
container_count_item:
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
    cmp rbx, 0
    jne .Lelse_container_count_item_24
    mov rax, -1
    jmp .Lret_container_count_item_23
.Lelse_container_count_item_24:
    cmp qword ptr [rbp - 48], 0
    jne .Lelse_container_count_item_25
    mov rax, -1
    jmp .Lret_container_count_item_23
.Lelse_container_count_item_25:
    xor r14d, r14d
    mov rdi, rbx
    call chest_slot_count
    mov qword ptr [rbp - 64], rax
    xor r12d, r12d
.Lwhile_container_count_item_26:
    cmp r12, qword ptr [rbp - 64]
    jge .Lendwhile_container_count_item_27
    mov rdi, rbx
    mov rsi, r12
    call chest_slot_ptr
    mov r13, rax
    cmp r13, 0
    je .Lelse_container_count_item_28
    mov rax, r13
    mov eax, dword ptr [rax]
    cmp rax, qword ptr [rbp - 56]
    jne .Lelse_container_count_item_29
    mov r15, r13
    add r15, 4
    mov r15d, dword ptr [r15]
    cmp r15, 0
    jle .Lelse_container_count_item_30
    mov rax, r14
    add rax, r15
    mov r14, rax
.Lelse_container_count_item_30:
.Lelse_container_count_item_29:
.Lelse_container_count_item_28:
    add r12, 1
    jmp .Lwhile_container_count_item_26
.Lendwhile_container_count_item_27:
    xor r12d, r12d
.Lwhile_container_count_item_31:
    cmp r12, 36
    jge .Lendwhile_container_count_item_32
    mov rdi, qword ptr [rbp - 48]
    mov rsi, r12
    call inventory_slot_ptr
    mov r13, rax
    cmp r13, 0
    je .Lelse_container_count_item_33
    mov rax, r13
    mov eax, dword ptr [rax]
    cmp rax, qword ptr [rbp - 56]
    jne .Lelse_container_count_item_34
    mov r15, r13
    add r15, 4
    mov r15d, dword ptr [r15]
    cmp r15, 0
    jle .Lelse_container_count_item_35
    mov rax, r14
    add rax, r15
    mov r14, rax
.Lelse_container_count_item_35:
.Lelse_container_count_item_34:
.Lelse_container_count_item_33:
    add r12, 1
    jmp .Lwhile_container_count_item_31
.Lendwhile_container_count_item_32:
    mov rax, r14
.Lret_container_count_item_23:
    add rsp, 24
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl container_is_empty
    .type container_is_empty, @function
container_is_empty:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    cmp rbx, 0
    jne .Lelse_container_is_empty_37
    mov rax, -1
    jmp .Lret_container_is_empty_36
.Lelse_container_is_empty_37:
    mov rdi, rbx
    call chest_slot_count
    mov r13, rax
    xor r12d, r12d
.Lwhile_container_is_empty_38:
    cmp r12, r13
    jge .Lendwhile_container_is_empty_39
    mov rdi, rbx
    mov rsi, r12
    call chest_slot_ptr
    mov r14, rax
    cmp r14, 0
    je .Lelse_container_is_empty_40
    mov rax, r14
    add rax, 4
    mov eax, dword ptr [rax]
    cmp rax, 0
    jle .Lelse_container_is_empty_41
    xor eax, eax
    jmp .Lret_container_is_empty_36
.Lelse_container_is_empty_41:
.Lelse_container_is_empty_40:
    add r12, 1
    jmp .Lwhile_container_is_empty_38
.Lendwhile_container_is_empty_39:
    mov rax, 1
.Lret_container_is_empty_36:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

.section .note.GNU-stack,"",@progbits
