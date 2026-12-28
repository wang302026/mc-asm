.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl cave_mix
    .type cave_mix, @function
cave_mix:
    mov r8, rdx
    mov r9, rdi
    mov r10, rsi
    mov r11, 2654435761
    imul r10, r11
    add r9, r10
    mov r10, r8
    mov r11, 2246822507
    imul r10, r11
    add r9, r10
    mov r10, 4294967295
    and r9, r10
    cmp r9, 0
    jne .Lelse_cave_mix_2
    mov r9, 1821285621
.Lelse_cave_mix_2:
    mov rax, r9
.Lret_cave_mix_1:
    ret

    .globl cave_next
    .type cave_next, @function
cave_next:
    mov rax, rdi
    mov r10, rdi
    shl r10, 13
    xor rax, r10
    mov rdi, rax
    mov rax, rdi
    mov r10, 4294967295
    and rax, r10
    mov rdi, rax
    mov rax, rdi
    mov r10, rdi
    sar r10, 17
    xor rax, r10
    mov rdi, rax
    mov rax, rdi
    mov r10, rdi
    shl r10, 5
    xor rax, r10
    mov rdi, rax
    mov rax, rdi
    mov r10, 4294967295
    and rax, r10
    mov rdi, rax
    mov rax, rdi
.Lret_cave_next_3:
    ret

    .globl cave_try
    .type cave_try, @function
cave_try:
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
    mov rsi, r12
    mov rdx, r13
    mov rcx, r14
    call world_get_block
    cmp rax, r15
    je .Lelse_cave_try_5
    xor eax, eax
    jmp .Lret_cave_try_4
.Lelse_cave_try_5:
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    mov rcx, r14
    mov r8, qword ptr [rbp - 48]
    call world_set_block
    cmp rax, 0
    jne .Lelse_cave_try_6
    xor eax, eax
    jmp .Lret_cave_try_4
.Lelse_cave_try_6:
    mov rax, 1
.Lret_cave_try_4:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl cave_carve_chunk
    .type cave_carve_chunk, @function
cave_carve_chunk:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 88
    mov qword ptr [rbp - 48], rdi
    mov qword ptr [rbp - 56], rsi
    mov qword ptr [rbp - 64], rdx
    mov qword ptr [rbp - 72], rcx
    mov qword ptr [rbp - 80], r8
    mov qword ptr [rbp - 88], r9
    cmp qword ptr [rbp - 48], 0
    jne .Lelse_cave_carve_chunk_8
    mov rax, -1
    jmp .Lret_cave_carve_chunk_7
.Lelse_cave_carve_chunk_8:
    cmp qword ptr [rbp - 80], 0
    jne .Lelse_cave_carve_chunk_9
    mov rax, -1
    jmp .Lret_cave_carve_chunk_7
.Lelse_cave_carve_chunk_9:
    mov rax, qword ptr [rbp - 80]
    cmp rax, qword ptr [rbp - 88]
    jne .Lelse_cave_carve_chunk_10
    mov rax, -1
    jmp .Lret_cave_carve_chunk_7
.Lelse_cave_carve_chunk_10:
    mov rdi, qword ptr [rbp - 72]
    mov rsi, qword ptr [rbp - 56]
    mov rdx, qword ptr [rbp - 64]
    call cave_mix
    mov rbx, rax
    xor r15d, r15d
    xor eax, eax
    mov qword ptr [rbp - 96], rax
.Lwhile_cave_carve_chunk_11:
    cmp qword ptr [rbp - 96], 2
    jge .Lendwhile_cave_carve_chunk_12
    mov rdi, rbx
    call cave_next
    mov rbx, rax
    mov r12, rbx
    sar r12, 8
    and r12, 15
    mov rdi, rbx
    call cave_next
    mov rbx, rax
    mov r14, rbx
    sar r14, 8
    and r14, 15
    mov rdi, rbx
    call cave_next
    mov rbx, rax
    mov r13, 24
    mov rcx, rax
    mov r10, rbx
    sar r10, 8
    mov rax, r10
    mov r11, 48
    cqo
    idiv r11
    mov r10, rdx
    mov rax, rcx
    add r13, r10
    mov rdi, rbx
    call cave_next
    mov rbx, rax
    mov rax, rbx
    sar rax, 8
    mov r10, 3
    cqo
    idiv r10
    mov rax, rdx
    sub rax, 1
    mov qword ptr [rbp - 104], rax
    mov rdi, rbx
    call cave_next
    mov rbx, rax
    mov rax, rbx
    sar rax, 8
    mov r10, 3
    cqo
    idiv r10
    mov rax, rdx
    sub rax, 1
    mov qword ptr [rbp - 112], rax
    mov rdi, rbx
    call cave_next
    mov rbx, rax
    mov rax, rbx
    sar rax, 8
    mov r10, 3
    cqo
    idiv r10
    mov rax, rdx
    sub rax, 1
    mov qword ptr [rbp - 120], rax
    cmp qword ptr [rbp - 104], 0
    jne .Lelse_cave_carve_chunk_13
    cmp qword ptr [rbp - 112], 0
    jne .Lelse_cave_carve_chunk_13
    cmp qword ptr [rbp - 120], 0
    jne .Lelse_cave_carve_chunk_13
    mov rax, 1
    mov qword ptr [rbp - 104], rax
.Lelse_cave_carve_chunk_13:
    xor eax, eax
    mov qword ptr [rbp - 128], rax
.Lwhile_cave_carve_chunk_14:
    cmp qword ptr [rbp - 128], 36
    jge .Lendwhile_cave_carve_chunk_15
    mov rax, r15
    push rax
    mov rdi, qword ptr [rbp - 48]
    mov rsi, r12
    mov rdx, r13
    mov rcx, r14
    mov r8, qword ptr [rbp - 80]
    mov r9, qword ptr [rbp - 88]
    sub rsp, 8
    call cave_try
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r15, rax
    mov rax, r15
    push rax
    mov rax, qword ptr [rbp - 88]
    push rax
    mov rax, qword ptr [rbp - 80]
    push rax
    mov rax, r14
    push rax
    mov rax, r13
    push rax
    mov rax, r12
    add rax, 1
    push rax
    mov rdi, qword ptr [rbp - 48]
    pop rsi
    pop rdx
    pop rcx
    pop r8
    pop r9
    sub rsp, 8
    call cave_try
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r15, rax
    mov rax, r15
    push rax
    mov rax, qword ptr [rbp - 88]
    push rax
    mov rax, qword ptr [rbp - 80]
    push rax
    mov rax, r14
    push rax
    mov rax, r13
    push rax
    mov rax, r12
    sub rax, 1
    push rax
    mov rdi, qword ptr [rbp - 48]
    pop rsi
    pop rdx
    pop rcx
    pop r8
    pop r9
    sub rsp, 8
    call cave_try
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r15, rax
    mov rax, r15
    push rax
    mov rax, qword ptr [rbp - 88]
    push rax
    mov rax, qword ptr [rbp - 80]
    push rax
    mov rax, r14
    add rax, 1
    push rax
    mov rax, r13
    push rax
    mov rax, r12
    push rax
    mov rdi, qword ptr [rbp - 48]
    pop rsi
    pop rdx
    pop rcx
    pop r8
    pop r9
    sub rsp, 8
    call cave_try
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r15, rax
    mov rax, r15
    push rax
    mov rax, qword ptr [rbp - 88]
    push rax
    mov rax, qword ptr [rbp - 80]
    push rax
    mov rax, r14
    sub rax, 1
    push rax
    mov rax, r13
    push rax
    mov rax, r12
    push rax
    mov rdi, qword ptr [rbp - 48]
    pop rsi
    pop rdx
    pop rcx
    pop r8
    pop r9
    sub rsp, 8
    call cave_try
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r15, rax
    mov rax, r15
    push rax
    mov rax, qword ptr [rbp - 88]
    push rax
    mov rax, qword ptr [rbp - 80]
    push rax
    mov rax, r14
    push rax
    mov rax, r13
    add rax, 1
    push rax
    mov rax, r12
    push rax
    mov rdi, qword ptr [rbp - 48]
    pop rsi
    pop rdx
    pop rcx
    pop r8
    pop r9
    sub rsp, 8
    call cave_try
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r15, rax
    mov rax, r15
    push rax
    mov rax, qword ptr [rbp - 88]
    push rax
    mov rax, qword ptr [rbp - 80]
    push rax
    mov rax, r14
    push rax
    mov rax, r13
    sub rax, 1
    push rax
    mov rax, r12
    push rax
    mov rdi, qword ptr [rbp - 48]
    pop rsi
    pop rdx
    pop rcx
    pop r8
    pop r9
    sub rsp, 8
    call cave_try
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r15, rax
    mov rax, r12
    add rax, qword ptr [rbp - 104]
    mov r12, rax
    mov rax, r13
    add rax, qword ptr [rbp - 112]
    mov r13, rax
    mov rax, r14
    add rax, qword ptr [rbp - 120]
    mov r14, rax
    cmp r12, 1
    jge .Lelse_cave_carve_chunk_16
    mov r12, 1
    mov rax, qword ptr [rbp - 104]
    neg rax
    mov qword ptr [rbp - 104], rax
.Lelse_cave_carve_chunk_16:
    cmp r12, 14
    jle .Lelse_cave_carve_chunk_17
    mov r12, 14
    mov rax, qword ptr [rbp - 104]
    neg rax
    mov qword ptr [rbp - 104], rax
.Lelse_cave_carve_chunk_17:
    cmp r14, 1
    jge .Lelse_cave_carve_chunk_18
    mov r14, 1
    mov rax, qword ptr [rbp - 120]
    neg rax
    mov qword ptr [rbp - 120], rax
.Lelse_cave_carve_chunk_18:
    cmp r14, 14
    jle .Lelse_cave_carve_chunk_19
    mov r14, 14
    mov rax, qword ptr [rbp - 120]
    neg rax
    mov qword ptr [rbp - 120], rax
.Lelse_cave_carve_chunk_19:
    cmp r13, 2
    jge .Lelse_cave_carve_chunk_20
    mov r13, 2
    mov rax, qword ptr [rbp - 112]
    neg rax
    mov qword ptr [rbp - 112], rax
.Lelse_cave_carve_chunk_20:
    cmp r13, 100
    jle .Lelse_cave_carve_chunk_21
    mov r13, 100
    mov rax, qword ptr [rbp - 112]
    neg rax
    mov qword ptr [rbp - 112], rax
.Lelse_cave_carve_chunk_21:
    add qword ptr [rbp - 128], 1
    jmp .Lwhile_cave_carve_chunk_14
.Lendwhile_cave_carve_chunk_15:
    add qword ptr [rbp - 96], 1
    jmp .Lwhile_cave_carve_chunk_11
.Lendwhile_cave_carve_chunk_12:
    mov rax, r15
.Lret_cave_carve_chunk_7:
    add rsp, 88
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

.section .note.GNU-stack,"",@progbits
