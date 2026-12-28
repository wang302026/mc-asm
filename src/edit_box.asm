.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl edit_box_volume
    .type edit_box_volume, @function
edit_box_volume:
    cmp rdi, 0
    jne .Lelse_edit_box_volume_2
    mov rax, -1
    jmp .Lret_edit_box_volume_1
.Lelse_edit_box_volume_2:
    mov rsi, rdi
    add rsi, 12
    mov esi, dword ptr [rsi]
    mov r10, rdi
    mov r10d, dword ptr [r10]
    sub rsi, r10
    add rsi, 1
    mov r8, rdi
    add r8, 16
    mov r8d, dword ptr [r8]
    mov r10, rdi
    add r10, 4
    mov r10d, dword ptr [r10]
    sub r8, r10
    add r8, 1
    mov r9, rdi
    add r9, 20
    mov r9d, dword ptr [r9]
    mov r10, rdi
    add r10, 8
    mov r10d, dword ptr [r10]
    sub r9, r10
    add r9, 1
    cmp rsi, 0
    jg .Lelse_edit_box_volume_3
    xor eax, eax
    jmp .Lret_edit_box_volume_1
.Lelse_edit_box_volume_3:
    cmp r8, 0
    jg .Lelse_edit_box_volume_4
    xor eax, eax
    jmp .Lret_edit_box_volume_1
.Lelse_edit_box_volume_4:
    cmp r9, 0
    jg .Lelse_edit_box_volume_5
    xor eax, eax
    jmp .Lret_edit_box_volume_1
.Lelse_edit_box_volume_5:
    mov rax, rsi
    imul rax, r8
    imul rax, r9
.Lret_edit_box_volume_1:
    ret

    .globl edit_fill_box
    .type edit_fill_box, @function
edit_fill_box:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 40
    mov qword ptr [rbp - 48], rdi
    mov rbx, rsi
    mov qword ptr [rbp - 56], rdx
    cmp qword ptr [rbp - 48], 0
    jne .Lelse_edit_fill_box_7
    mov rax, -1
    jmp .Lret_edit_fill_box_6
.Lelse_edit_fill_box_7:
    cmp rbx, 0
    jne .Lelse_edit_fill_box_8
    mov rax, -1
    jmp .Lret_edit_fill_box_6
.Lelse_edit_fill_box_8:
    mov rax, rbx
    add rax, 12
    mov eax, dword ptr [rax]
    mov qword ptr [rbp - 64], rax
    mov rax, rbx
    add rax, 16
    mov eax, dword ptr [rax]
    mov qword ptr [rbp - 72], rax
    mov rax, rbx
    add rax, 20
    mov eax, dword ptr [rax]
    mov qword ptr [rbp - 80], rax
    xor r15d, r15d
    mov r12, rbx
    mov r12d, dword ptr [r12]
.Lwhile_edit_fill_box_9:
    cmp r12, qword ptr [rbp - 64]
    jg .Lendwhile_edit_fill_box_10
    mov r13, rbx
    add r13, 4
    mov r13d, dword ptr [r13]
.Lwhile_edit_fill_box_11:
    cmp r13, qword ptr [rbp - 72]
    jg .Lendwhile_edit_fill_box_12
    mov r14, rbx
    add r14, 8
    mov r14d, dword ptr [r14]
.Lwhile_edit_fill_box_13:
    cmp r14, qword ptr [rbp - 80]
    jg .Lendwhile_edit_fill_box_14
    mov rdi, qword ptr [rbp - 48]
    mov rsi, r12
    mov rdx, r13
    mov rcx, r14
    mov r8, qword ptr [rbp - 56]
    call world_set_block
    add r15, 1
    add r14, 1
    jmp .Lwhile_edit_fill_box_13
.Lendwhile_edit_fill_box_14:
    add r13, 1
    jmp .Lwhile_edit_fill_box_11
.Lendwhile_edit_fill_box_12:
    add r12, 1
    jmp .Lwhile_edit_fill_box_9
.Lendwhile_edit_fill_box_10:
    mov rax, r15
.Lret_edit_fill_box_6:
    add rsp, 40
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl edit_count_box
    .type edit_count_box, @function
edit_count_box:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 40
    mov qword ptr [rbp - 48], rdi
    mov rbx, rsi
    mov qword ptr [rbp - 56], rdx
    cmp qword ptr [rbp - 48], 0
    jne .Lelse_edit_count_box_16
    mov rax, -1
    jmp .Lret_edit_count_box_15
.Lelse_edit_count_box_16:
    cmp rbx, 0
    jne .Lelse_edit_count_box_17
    mov rax, -1
    jmp .Lret_edit_count_box_15
.Lelse_edit_count_box_17:
    mov rax, rbx
    add rax, 12
    mov eax, dword ptr [rax]
    mov qword ptr [rbp - 64], rax
    mov rax, rbx
    add rax, 16
    mov eax, dword ptr [rax]
    mov qword ptr [rbp - 72], rax
    mov rax, rbx
    add rax, 20
    mov eax, dword ptr [rax]
    mov qword ptr [rbp - 80], rax
    xor r15d, r15d
    mov r12, rbx
    mov r12d, dword ptr [r12]
.Lwhile_edit_count_box_18:
    cmp r12, qword ptr [rbp - 64]
    jg .Lendwhile_edit_count_box_19
    mov r13, rbx
    add r13, 4
    mov r13d, dword ptr [r13]
.Lwhile_edit_count_box_20:
    cmp r13, qword ptr [rbp - 72]
    jg .Lendwhile_edit_count_box_21
    mov r14, rbx
    add r14, 8
    mov r14d, dword ptr [r14]
.Lwhile_edit_count_box_22:
    cmp r14, qword ptr [rbp - 80]
    jg .Lendwhile_edit_count_box_23
    mov rdi, qword ptr [rbp - 48]
    mov rsi, r12
    mov rdx, r13
    mov rcx, r14
    call world_get_block
    cmp rax, qword ptr [rbp - 56]
    jne .Lelse_edit_count_box_24
    add r15, 1
.Lelse_edit_count_box_24:
    add r14, 1
    jmp .Lwhile_edit_count_box_22
.Lendwhile_edit_count_box_23:
    add r13, 1
    jmp .Lwhile_edit_count_box_20
.Lendwhile_edit_count_box_21:
    add r12, 1
    jmp .Lwhile_edit_count_box_18
.Lendwhile_edit_count_box_19:
    mov rax, r15
.Lret_edit_count_box_15:
    add rsp, 40
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl edit_replace_box
    .type edit_replace_box, @function
edit_replace_box:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 56
    mov qword ptr [rbp - 48], rdi
    mov rbx, rsi
    mov qword ptr [rbp - 56], rdx
    mov qword ptr [rbp - 64], rcx
    cmp qword ptr [rbp - 48], 0
    jne .Lelse_edit_replace_box_26
    mov rax, -1
    jmp .Lret_edit_replace_box_25
.Lelse_edit_replace_box_26:
    cmp rbx, 0
    jne .Lelse_edit_replace_box_27
    mov rax, -1
    jmp .Lret_edit_replace_box_25
.Lelse_edit_replace_box_27:
    mov rax, rbx
    add rax, 12
    mov eax, dword ptr [rax]
    mov qword ptr [rbp - 72], rax
    mov rax, rbx
    add rax, 16
    mov eax, dword ptr [rax]
    mov qword ptr [rbp - 80], rax
    mov rax, rbx
    add rax, 20
    mov eax, dword ptr [rax]
    mov qword ptr [rbp - 88], rax
    xor r15d, r15d
    mov r12, rbx
    mov r12d, dword ptr [r12]
.Lwhile_edit_replace_box_28:
    cmp r12, qword ptr [rbp - 72]
    jg .Lendwhile_edit_replace_box_29
    mov r13, rbx
    add r13, 4
    mov r13d, dword ptr [r13]
.Lwhile_edit_replace_box_30:
    cmp r13, qword ptr [rbp - 80]
    jg .Lendwhile_edit_replace_box_31
    mov r14, rbx
    add r14, 8
    mov r14d, dword ptr [r14]
.Lwhile_edit_replace_box_32:
    cmp r14, qword ptr [rbp - 88]
    jg .Lendwhile_edit_replace_box_33
    mov rdi, qword ptr [rbp - 48]
    mov rsi, r12
    mov rdx, r13
    mov rcx, r14
    call world_get_block
    mov qword ptr [rbp - 96], rax
    mov rax, qword ptr [rbp - 96]
    cmp rax, qword ptr [rbp - 56]
    jne .Lelse_edit_replace_box_34
    mov rdi, qword ptr [rbp - 48]
    mov rsi, r12
    mov rdx, r13
    mov rcx, r14
    mov r8, qword ptr [rbp - 64]
    call world_set_block
    add r15, 1
.Lelse_edit_replace_box_34:
    add r14, 1
    jmp .Lwhile_edit_replace_box_32
.Lendwhile_edit_replace_box_33:
    add r13, 1
    jmp .Lwhile_edit_replace_box_30
.Lendwhile_edit_replace_box_31:
    add r12, 1
    jmp .Lwhile_edit_replace_box_28
.Lendwhile_edit_replace_box_29:
    mov rax, r15
.Lret_edit_replace_box_25:
    add rsp, 56
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

.section .note.GNU-stack,"",@progbits
