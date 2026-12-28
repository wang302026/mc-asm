.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl slime_s32
    .type slime_s32, @function
slime_s32:
    mov rax, rdi
    mov r10, 4294967295
    and rax, r10
    mov rdi, rax
    mov rax, rdi
    mov rcx, 2147483648
    cmp rax, rcx
    jl .Lelse_slime_s32_2
    mov rax, rdi
    mov r10, 4294967296
    sub rax, r10
    mov rdi, rax
.Lelse_slime_s32_2:
    mov rax, rdi
.Lret_slime_s32_1:
    ret

    .globl slime_chunk_seed
    .type slime_chunk_seed, @function
slime_chunk_seed:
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
    mov rdi, qword ptr [rbp - 48]
    call slime_s32
    mov r12, rax
    mov rdi, qword ptr [rbp - 56]
    call slime_s32
    mov r13, rax
    mov rdi, r12
    imul rdi, r12
    call slime_s32
    mov r14, rax
    mov rdi, r13
    imul rdi, r13
    call slime_s32
    mov r15, rax
    mov rax, rbx
    mov r10, r14
    imul r10, r10, 4987142
    add rax, r10
    mov r10, r12
    imul r10, r10, 5947611
    add rax, r10
    mov r10, r15
    imul r10, r10, 4392871
    add rax, r10
    mov r10, r13
    imul r10, r10, 389711
    add rax, r10
.Lret_slime_chunk_seed_3:
    add rsp, 24
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl slime_state_init
    .type slime_state_init, @function
slime_state_init:
    mov rax, rdi
    mov r10, 25214903917
    xor rax, r10
    mov r10, 281474976710655
    and rax, r10
.Lret_slime_state_init_4:
    ret

    .globl slime_state_next
    .type slime_state_next, @function
slime_state_next:
    mov rax, rdi
    mov r10, 25214903917
    imul rax, r10
    add rax, 11
    mov r10, 281474976710655
    and rax, r10
.Lret_slime_state_next_5:
    ret

    .globl slime_next_int10
    .type slime_next_int10, @function
slime_next_int10:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi
    mov rdi, rbx
    call slime_state_init
    mov r12, rax
.Lwhile_slime_next_int10_7:
    mov rdi, r12
    call slime_state_next
    mov r12, rax
    mov r13, r12
    sar r13, 17
    mov r11, rax
    mov r14, r13
    mov rax, r14
    mov r10, 10
    cqo
    idiv r10
    mov r14, rdx
    mov rax, r11
    mov rdi, r13
    sub rdi, r14
    add rdi, 9
    call slime_s32
    mov r15, rax
    cmp r15, 0
    jl .Lelse_slime_next_int10_8
    mov rax, r14
    jmp .Lret_slime_next_int10_6
.Lelse_slime_next_int10_8:
    jmp .Lwhile_slime_next_int10_7
.Lret_slime_next_int10_6:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl slime_is_slime_chunk
    .type slime_is_slime_chunk, @function
slime_is_slime_chunk:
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
    call slime_chunk_seed
    mov r14, rax
    mov rdi, r14
    call slime_next_int10
    cmp rax, 0
    jne .Lelse_slime_is_slime_chunk_10
    mov rax, 1
    jmp .Lret_slime_is_slime_chunk_9
.Lelse_slime_is_slime_chunk_10:
    xor eax, eax
.Lret_slime_is_slime_chunk_9:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl slime_chunk_region_count
    .type slime_chunk_region_count, @function
slime_chunk_region_count:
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
    cmp r12, 0
    jge .Lelse_slime_chunk_region_count_12
    mov rax, -1
    jmp .Lret_slime_chunk_region_count_11
.Lelse_slime_chunk_region_count_12:
    cmp r12, 32
    jle .Lelse_slime_chunk_region_count_13
    mov r12, 32
.Lelse_slime_chunk_region_count_13:
    xor r15d, r15d
    mov r13, r12
    neg r13
.Lwhile_slime_chunk_region_count_14:
    cmp r13, r12
    jg .Lendwhile_slime_chunk_region_count_15
    mov r14, r12
    neg r14
.Lwhile_slime_chunk_region_count_16:
    cmp r14, r12
    jg .Lendwhile_slime_chunk_region_count_17
    mov rax, qword ptr [rbp - 56]
    add rax, r14
    push rax
    mov rax, qword ptr [rbp - 48]
    add rax, r13
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    call slime_is_slime_chunk
    cmp rax, 0
    je .Lelse_slime_chunk_region_count_18
    add r15, 1
.Lelse_slime_chunk_region_count_18:
    add r14, 1
    jmp .Lwhile_slime_chunk_region_count_16
.Lendwhile_slime_chunk_region_count_17:
    add r13, 1
    jmp .Lwhile_slime_chunk_region_count_14
.Lendwhile_slime_chunk_region_count_15:
    mov rax, r15
.Lret_slime_chunk_region_count_11:
    add rsp, 24
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

.section .note.GNU-stack,"",@progbits
