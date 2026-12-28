.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl edit_break_commit
    .type edit_break_commit, @function
edit_break_commit:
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
    mov rdx, r13
    mov rcx, r14
    call world_get_block
    mov r15, rax
    cmp r15, 0
    jge .Lelse_edit_break_commit_2
    mov rax, -1
    jmp .Lret_edit_break_commit_1
.Lelse_edit_break_commit_2:
    cmp r15, 0
    jne .Lelse_edit_break_commit_3
    xor eax, eax
    jmp .Lret_edit_break_commit_1
.Lelse_edit_break_commit_3:
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    mov rcx, r14
    xor r8d, r8d
    call world_set_block
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    mov rcx, r14
    call world_get_block
    cmp rax, 0
    je .Lelse_edit_break_commit_4
    mov rax, -1
    jmp .Lret_edit_break_commit_1
.Lelse_edit_break_commit_4:
    mov rax, r15
.Lret_edit_break_commit_1:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl edit_is_replaceable
    .type edit_is_replaceable, @function
edit_is_replaceable:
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
    mov rdi, rbx
    mov rsi, r13
    mov rdx, r14
    mov rcx, qword ptr [rbp - 48]
    call world_get_block
    mov r15, rax
    cmp r15, 0
    jge .Lelse_edit_is_replaceable_6
    xor eax, eax
    jmp .Lret_edit_is_replaceable_5
.Lelse_edit_is_replaceable_6:
    mov rdi, r12
    mov rsi, r15
    call place_can_replace
.Lret_edit_is_replaceable_5:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl edit_place_try
    .type edit_place_try, @function
edit_place_try:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 56
    mov rbx, rdi
    mov qword ptr [rbp - 48], rsi
    mov r12, rdx
    mov qword ptr [rbp - 56], rcx
    cmp rbx, 0
    jne .Lelse_edit_place_try_8
    mov rax, -1
    jmp .Lret_edit_place_try_7
.Lelse_edit_place_try_8:
    cmp qword ptr [rbp - 48], 0
    jne .Lelse_edit_place_try_9
    mov rax, -1
    jmp .Lret_edit_place_try_7
.Lelse_edit_place_try_9:
    cmp r12, 0
    jne .Lelse_edit_place_try_10
    mov rax, -1
    jmp .Lret_edit_place_try_7
.Lelse_edit_place_try_10:
    mov r13, r12
    add r13, 20
    mov r13d, dword ptr [r13]
    mov r14, r12
    add r14, 24
    mov r14d, dword ptr [r14]
    mov r15, r12
    add r15, 28
    mov r15d, dword ptr [r15]
    mov rax, r12
    mov eax, dword ptr [rax]
    mov qword ptr [rbp - 64], rax
    mov rax, r12
    add rax, 4
    mov eax, dword ptr [rax]
    mov qword ptr [rbp - 72], rax
    mov rax, r12
    add rax, 8
    mov eax, dword ptr [rax]
    mov qword ptr [rbp - 80], rax
    mov rdi, rbx
    mov rsi, r13
    mov rdx, r14
    mov rcx, r15
    call world_get_block
    mov qword ptr [rbp - 88], rax
    cmp qword ptr [rbp - 88], 0
    jge .Lelse_edit_place_try_11
    mov rax, -1
    jmp .Lret_edit_place_try_7
.Lelse_edit_place_try_11:
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 64]
    mov rdx, qword ptr [rbp - 72]
    mov rcx, qword ptr [rbp - 80]
    call world_get_block
    mov qword ptr [rbp - 96], rax
    cmp qword ptr [rbp - 96], 0
    jge .Lelse_edit_place_try_12
    mov rax, -1
    jmp .Lret_edit_place_try_7
.Lelse_edit_place_try_12:
    mov rdi, r12
    mov rsi, qword ptr [rbp - 48]
    mov rdx, qword ptr [rbp - 56]
    mov rcx, qword ptr [rbp - 88]
    mov r8, qword ptr [rbp - 96]
    call place_check
    cmp rax, 0
    jne .Lelse_edit_place_try_13
    xor eax, eax
    jmp .Lret_edit_place_try_7
.Lelse_edit_place_try_13:
    mov rdi, rbx
    mov rsi, r13
    mov rdx, r14
    mov rcx, r15
    mov r8, qword ptr [rbp - 56]
    call world_set_block
    mov rdi, rbx
    mov rsi, r13
    mov rdx, r14
    mov rcx, r15
    call world_get_block
    cmp rax, qword ptr [rbp - 56]
    je .Lelse_edit_place_try_14
    mov rax, -1
    jmp .Lret_edit_place_try_7
.Lelse_edit_place_try_14:
    mov rax, 1
.Lret_edit_place_try_7:
    add rsp, 56
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl edit_place_consume
    .type edit_place_consume, @function
edit_place_consume:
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
    mov qword ptr [rbp - 64], rcx
    mov r12, r8
    cmp r12, 0
    jne .Lelse_edit_place_consume_16
    mov rax, -1
    jmp .Lret_edit_place_consume_15
.Lelse_edit_place_consume_16:
    mov rdi, r12
    call hotbar_selected_stack
    mov r13, rax
    cmp r13, 0
    jne .Lelse_edit_place_consume_17
    xor eax, eax
    jmp .Lret_edit_place_consume_15
.Lelse_edit_place_consume_17:
    mov r14, r13
    add r14, 4
    mov r14d, dword ptr [r14]
    cmp r14, 0
    jg .Lelse_edit_place_consume_18
    xor eax, eax
    jmp .Lret_edit_place_consume_15
.Lelse_edit_place_consume_18:
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 48]
    mov rdx, qword ptr [rbp - 56]
    mov rcx, qword ptr [rbp - 64]
    call edit_place_try
    mov r15, rax
    cmp r15, 1
    je .Lelse_edit_place_consume_19
    mov rax, r15
    jmp .Lret_edit_place_consume_15
.Lelse_edit_place_consume_19:
    mov rdi, r12
    mov rsi, 1
    call hotbar_consume_selected
    mov r15, rax
    cmp r15, 0
    jge .Lelse_edit_place_consume_20
    mov rax, -1
    jmp .Lret_edit_place_consume_15
.Lelse_edit_place_consume_20:
    mov rax, 1
.Lret_edit_place_consume_15:
    add rsp, 24
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl edit_break_consume
    .type edit_break_consume, @function
edit_break_consume:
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
    mov rdi, rbx
    mov rsi, r12
    mov rdx, qword ptr [rbp - 48]
    mov rcx, qword ptr [rbp - 56]
    call edit_break_commit
    mov r14, rax
    cmp r14, 0
    jg .Lelse_edit_break_consume_22
    mov rax, r14
    jmp .Lret_edit_break_consume_21
.Lelse_edit_break_consume_22:
    cmp r13, 0
    je .Lelse_edit_break_consume_23
    mov rdi, r13
    mov rsi, 1
    call hotbar_consume_selected
    mov r15, rax
    cmp r15, 0
    jge .Lelse_edit_break_consume_24
    mov rax, -1
    jmp .Lret_edit_break_consume_21
.Lelse_edit_break_consume_24:
.Lelse_edit_break_consume_23:
    mov rax, r14
.Lret_edit_break_consume_21:
    add rsp, 24
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

.section .note.GNU-stack,"",@progbits
