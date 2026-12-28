.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl structure_volume
    .type structure_volume, @function
structure_volume:
    cmp rdi, 0
    jne .Lelse_structure_volume_2
    mov rax, -1
    jmp .Lret_structure_volume_1
.Lelse_structure_volume_2:
    mov rsi, rdi
    mov esi, dword ptr [rsi]
    mov r8, rdi
    add r8, 4
    mov r8d, dword ptr [r8]
    mov r9, rdi
    add r9, 8
    mov r9d, dword ptr [r9]
    cmp rsi, 0
    jle .Lortrue_structure_volume_4
    cmp r8, 0
    jle .Lortrue_structure_volume_4
    cmp r9, 0
    jg .Lelse_structure_volume_3
.Lortrue_structure_volume_4:
    mov rax, -1
    jmp .Lret_structure_volume_1
.Lelse_structure_volume_3:
    cmp rsi, 64
    jg .Lortrue_structure_volume_6
    cmp r8, 64
    jg .Lortrue_structure_volume_6
    cmp r9, 64
    jle .Lelse_structure_volume_5
.Lortrue_structure_volume_6:
    mov rax, -1
    jmp .Lret_structure_volume_1
.Lelse_structure_volume_5:
    mov rax, rsi
    imul rax, r8
    imul rax, r9
.Lret_structure_volume_1:
    ret

    .globl structure_place
    .type structure_place, @function
structure_place:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 120
    mov rbx, rdi
    mov qword ptr [rbp - 48], rsi
    mov qword ptr [rbp - 56], rdx
    mov qword ptr [rbp - 64], rcx
    mov qword ptr [rbp - 72], r8
    mov qword ptr [rbp - 80], r9
    cmp rbx, 0
    jne .Lelse_structure_place_8
    mov rax, -1
    jmp .Lret_structure_place_7
.Lelse_structure_place_8:
    cmp qword ptr [rbp - 48], 0
    jne .Lelse_structure_place_9
    mov rax, -1
    jmp .Lret_structure_place_7
.Lelse_structure_place_9:
    cmp qword ptr [rbp - 64], 0
    jne .Lelse_structure_place_10
    mov rax, -1
    jmp .Lret_structure_place_7
.Lelse_structure_place_10:
    cmp qword ptr [rbp - 72], 0
    jne .Lelse_structure_place_11
    mov rax, -1
    jmp .Lret_structure_place_7
.Lelse_structure_place_11:
    cmp qword ptr [rbp - 80], 0
    jl .Lortrue_structure_place_13
    cmp qword ptr [rbp - 80], 1
    jle .Lelse_structure_place_12
.Lortrue_structure_place_13:
    mov rax, -1
    jmp .Lret_structure_place_7
.Lelse_structure_place_12:
    mov rdi, qword ptr [rbp - 56]
    call structure_volume
    cmp rax, 0
    jge .Lelse_structure_place_14
    mov rax, -1
    jmp .Lret_structure_place_7
.Lelse_structure_place_14:
    mov rax, qword ptr [rbp - 56]
    mov eax, dword ptr [rax]
    mov qword ptr [rbp - 88], rax
    mov rax, qword ptr [rbp - 56]
    add rax, 4
    mov eax, dword ptr [rax]
    mov qword ptr [rbp - 96], rax
    mov rax, qword ptr [rbp - 56]
    add rax, 8
    mov eax, dword ptr [rax]
    mov qword ptr [rbp - 104], rax
    mov rax, qword ptr [rbp - 48]
    mov eax, dword ptr [rax]
    mov qword ptr [rbp - 112], rax
    mov rax, qword ptr [rbp - 48]
    add rax, 4
    mov eax, dword ptr [rax]
    mov qword ptr [rbp - 120], rax
    mov rax, qword ptr [rbp - 48]
    add rax, 8
    mov eax, dword ptr [rax]
    mov qword ptr [rbp - 128], rax
    xor r15d, r15d
    xor eax, eax
    mov qword ptr [rbp - 136], rax
    xor r13d, r13d
.Lwhile_structure_place_15:
    cmp r13, qword ptr [rbp - 96]
    jge .Lendwhile_structure_place_16
    xor r12d, r12d
.Lwhile_structure_place_17:
    cmp r12, qword ptr [rbp - 88]
    jge .Lendwhile_structure_place_18
    xor r14d, r14d
.Lwhile_structure_place_19:
    cmp r14, qword ptr [rbp - 104]
    jge .Lendwhile_structure_place_20
    mov rax, qword ptr [rbp - 64]
    add rax, qword ptr [rbp - 136]
    movzx eax, byte ptr [rax]
    mov qword ptr [rbp - 144], rax
    add qword ptr [rbp - 136], 1
    cmp qword ptr [rbp - 144], 0
    je .Lelse_structure_place_21
    mov rax, qword ptr [rbp - 72]
    mov r10, qword ptr [rbp - 144]
    sub r10, 1
    imul r10, r10, 4
    add rax, r10
    mov eax, dword ptr [rax]
    mov qword ptr [rbp - 152], rax
    cmp qword ptr [rbp - 152], 0
    je .Lelse_structure_place_22
    cmp qword ptr [rbp - 80], 0
    jne .Lelse_structure_place_23
    mov rax, qword ptr [rbp - 152]
    push rax
    mov rax, qword ptr [rbp - 128]
    add rax, r14
    push rax
    mov rax, qword ptr [rbp - 120]
    add rax, r13
    push rax
    mov rax, qword ptr [rbp - 112]
    add rax, r12
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    pop rcx
    pop r8
    call world_set_block
    cmp rax, 0
    je .Lelse_structure_place_24
    add r15, 1
.Lelse_structure_place_24:
    jmp .Lendif_structure_place_25
.Lelse_structure_place_23:
    mov rax, qword ptr [rbp - 128]
    add rax, r14
    push rax
    mov rax, qword ptr [rbp - 120]
    add rax, r13
    push rax
    mov rax, qword ptr [rbp - 112]
    add rax, r12
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    pop rcx
    call world_get_block
    mov qword ptr [rbp - 160], rax
    cmp qword ptr [rbp - 160], 0
    jne .Lelse_structure_place_26
    mov rax, qword ptr [rbp - 152]
    push rax
    mov rax, qword ptr [rbp - 128]
    add rax, r14
    push rax
    mov rax, qword ptr [rbp - 120]
    add rax, r13
    push rax
    mov rax, qword ptr [rbp - 112]
    add rax, r12
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    pop rcx
    pop r8
    call world_set_block
    cmp rax, 0
    je .Lelse_structure_place_27
    add r15, 1
.Lelse_structure_place_27:
.Lelse_structure_place_26:
.Lendif_structure_place_25:
.Lelse_structure_place_22:
.Lelse_structure_place_21:
    add r14, 1
    jmp .Lwhile_structure_place_19
.Lendwhile_structure_place_20:
    add r12, 1
    jmp .Lwhile_structure_place_17
.Lendwhile_structure_place_18:
    add r13, 1
    jmp .Lwhile_structure_place_15
.Lendwhile_structure_place_16:
    mov rax, r15
.Lret_structure_place_7:
    add rsp, 120
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl structure_hut_put
    .type structure_hut_put, @function
structure_hut_put:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov r14, rcx
    mov r15, r8
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    mov rcx, r14
    mov r8, r15
    call world_set_block
    cmp rax, 0
    je .Lelse_structure_hut_put_29
    mov rax, 1
    jmp .Lret_structure_hut_put_28
.Lelse_structure_hut_put_29:
    xor eax, eax
.Lret_structure_hut_put_28:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl structure_place_hut
    .type structure_place_hut, @function
structure_place_hut:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 40
    mov rbx, rdi
    mov qword ptr [rbp - 48], rsi
    mov qword ptr [rbp - 56], rdx
    mov qword ptr [rbp - 64], rcx
    mov qword ptr [rbp - 72], r8
    mov qword ptr [rbp - 80], r9
    cmp rbx, 0
    jne .Lelse_structure_place_hut_31
    mov rax, -1
    jmp .Lret_structure_place_hut_30
.Lelse_structure_place_hut_31:
    cmp qword ptr [rbp - 72], 0
    jne .Lelse_structure_place_hut_32
    mov rax, -1
    jmp .Lret_structure_place_hut_30
.Lelse_structure_place_hut_32:
    cmp qword ptr [rbp - 80], 0
    jne .Lelse_structure_place_hut_33
    mov rax, -1
    jmp .Lret_structure_place_hut_30
.Lelse_structure_place_hut_33:
    xor r15d, r15d
    xor r12d, r12d
.Lwhile_structure_place_hut_34:
    cmp r12, 5
    jge .Lendwhile_structure_place_hut_35
    xor r14d, r14d
.Lwhile_structure_place_hut_36:
    cmp r14, 5
    jge .Lendwhile_structure_place_hut_37
    mov rax, r15
    push rax
    mov rax, qword ptr [rbp - 72]
    push rax
    mov rax, qword ptr [rbp - 64]
    add rax, r14
    push rax
    mov rax, qword ptr [rbp - 56]
    push rax
    mov rax, qword ptr [rbp - 48]
    add rax, r12
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    pop rcx
    pop r8
    sub rsp, 8
    call structure_hut_put
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r15, rax
    mov rax, r15
    push rax
    mov rax, qword ptr [rbp - 80]
    push rax
    mov rax, qword ptr [rbp - 64]
    add rax, r14
    push rax
    mov rax, qword ptr [rbp - 56]
    add rax, 4
    push rax
    mov rax, qword ptr [rbp - 48]
    add rax, r12
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    pop rcx
    pop r8
    sub rsp, 8
    call structure_hut_put
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r15, rax
    add r14, 1
    jmp .Lwhile_structure_place_hut_36
.Lendwhile_structure_place_hut_37:
    add r12, 1
    jmp .Lwhile_structure_place_hut_34
.Lendwhile_structure_place_hut_35:
    mov r13, 1
.Lwhile_structure_place_hut_38:
    cmp r13, 4
    jge .Lendwhile_structure_place_hut_39
    xor r12d, r12d
.Lwhile_structure_place_hut_40:
    cmp r12, 5
    jge .Lendwhile_structure_place_hut_41
    xor r14d, r14d
.Lwhile_structure_place_hut_42:
    cmp r14, 5
    jge .Lendwhile_structure_place_hut_43
    cmp r12, 0
    je .Lortrue_structure_place_hut_45
    cmp r12, 4
    je .Lortrue_structure_place_hut_45
    cmp r14, 0
    je .Lortrue_structure_place_hut_45
    cmp r14, 4
    jne .Lelse_structure_place_hut_44
.Lortrue_structure_place_hut_45:
    cmp r12, 2
    jne .Landfalse_structure_place_hut_47
    cmp r14, 0
    jne .Landfalse_structure_place_hut_47
    cmp r13, 1
    je .Lelse_structure_place_hut_46
.Landfalse_structure_place_hut_47:
    mov rax, r15
    push rax
    mov rax, qword ptr [rbp - 72]
    push rax
    mov rax, qword ptr [rbp - 64]
    add rax, r14
    push rax
    mov rax, qword ptr [rbp - 56]
    add rax, r13
    push rax
    mov rax, qword ptr [rbp - 48]
    add rax, r12
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    pop rcx
    pop r8
    sub rsp, 8
    call structure_hut_put
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r15, rax
.Lelse_structure_place_hut_46:
.Lelse_structure_place_hut_44:
    add r14, 1
    jmp .Lwhile_structure_place_hut_42
.Lendwhile_structure_place_hut_43:
    add r12, 1
    jmp .Lwhile_structure_place_hut_40
.Lendwhile_structure_place_hut_41:
    add r13, 1
    jmp .Lwhile_structure_place_hut_38
.Lendwhile_structure_place_hut_39:
    mov rax, r15
.Lret_structure_place_hut_30:
    add rsp, 40
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

.section .note.GNU-stack,"",@progbits
