.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl tree_abs
    .type tree_abs, @function
tree_abs:
    cmp rdi, 0
    jge .Lelse_tree_abs_2
    mov rax, rdi
    neg rax
    jmp .Lret_tree_abs_1
.Lelse_tree_abs_2:
    mov rax, rdi
.Lret_tree_abs_1:
    ret

    .globl tree_can_place
    .type tree_can_place, @function
tree_can_place:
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
    mov qword ptr [rbp - 48], rcx
    mov r14, r8
    cmp rbx, 0
    jne .Lelse_tree_can_place_4
    xor eax, eax
    jmp .Lret_tree_can_place_3
.Lelse_tree_can_place_4:
    cmp r14, 4
    jge .Lelse_tree_can_place_5
    xor eax, eax
    jmp .Lret_tree_can_place_3
.Lelse_tree_can_place_5:
    cmp r14, 12
    jle .Lelse_tree_can_place_6
    xor eax, eax
    jmp .Lret_tree_can_place_3
.Lelse_tree_can_place_6:
    xor r15d, r15d
.Lwhile_tree_can_place_7:
    cmp r15, r14
    jge .Lendwhile_tree_can_place_8
    mov rax, qword ptr [rbp - 48]
    push rax
    mov rax, r13
    add rax, r15
    push rax
    mov rax, r12
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    pop rcx
    call world_get_block
    cmp rax, 0
    je .Lelse_tree_can_place_9
    xor eax, eax
    jmp .Lret_tree_can_place_3
.Lelse_tree_can_place_9:
    add r15, 1
    jmp .Lwhile_tree_can_place_7
.Lendwhile_tree_can_place_8:
    mov rax, qword ptr [rbp - 48]
    push rax
    mov rax, r13
    add rax, r14
    push rax
    mov rax, r12
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    pop rcx
    call world_get_block
    cmp rax, 0
    je .Lelse_tree_can_place_10
    xor eax, eax
    jmp .Lret_tree_can_place_3
.Lelse_tree_can_place_10:
    mov rax, 1
.Lret_tree_can_place_3:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl tree_leaf_set
    .type tree_leaf_set, @function
tree_leaf_set:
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
    call world_get_block
    cmp rax, 0
    je .Lelse_tree_leaf_set_12
    xor eax, eax
    jmp .Lret_tree_leaf_set_11
.Lelse_tree_leaf_set_12:
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    mov rcx, r14
    mov r8, r15
    call world_set_block
    cmp rax, 0
    jne .Lelse_tree_leaf_set_13
    xor eax, eax
    jmp .Lret_tree_leaf_set_11
.Lelse_tree_leaf_set_13:
    mov rax, 1
.Lret_tree_leaf_set_11:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl tree_place_layer_skip
    .type tree_place_layer_skip, @function
tree_place_layer_skip:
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
    mov qword ptr [rbp - 72], rcx
    mov rbx, r8
    mov qword ptr [rbp - 80], r9
    xor r15d, r15d
    mov r12, rbx
    neg r12
.Lwhile_tree_place_layer_skip_15:
    cmp r12, rbx
    jg .Lendwhile_tree_place_layer_skip_16
    mov r13, rbx
    neg r13
.Lwhile_tree_place_layer_skip_17:
    cmp r13, rbx
    jg .Lendwhile_tree_place_layer_skip_18
    cmp r12, 0
    jne .Landfalse_tree_place_layer_skip_20
    cmp r13, 0
    je .Lelse_tree_place_layer_skip_19
.Landfalse_tree_place_layer_skip_20:
    mov rdi, r12
    call tree_abs
    mov r14, rax
    mov rdi, r13
    call tree_abs
    mov qword ptr [rbp - 88], rax
    cmp r14, rbx
    jne .Landfalse_tree_place_layer_skip_22
    cmp qword ptr [rbp - 88], rbx
    je .Lelse_tree_place_layer_skip_21
.Landfalse_tree_place_layer_skip_22:
    mov rax, qword ptr [rbp - 80]
    push rax
    mov rax, qword ptr [rbp - 72]
    add rax, r13
    push rax
    mov rax, qword ptr [rbp - 64]
    push rax
    mov rax, qword ptr [rbp - 56]
    add rax, r12
    push rax
    mov rdi, qword ptr [rbp - 48]
    pop rsi
    pop rdx
    pop rcx
    pop r8
    call tree_leaf_set
    cmp rax, 0
    je .Lelse_tree_place_layer_skip_23
    add r15, 1
.Lelse_tree_place_layer_skip_23:
.Lelse_tree_place_layer_skip_21:
.Lelse_tree_place_layer_skip_19:
    add r13, 1
    jmp .Lwhile_tree_place_layer_skip_17
.Lendwhile_tree_place_layer_skip_18:
    add r12, 1
    jmp .Lwhile_tree_place_layer_skip_15
.Lendwhile_tree_place_layer_skip_16:
    mov rax, r15
.Lret_tree_place_layer_skip_14:
    add rsp, 56
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl tree_place_layer_full
    .type tree_place_layer_full, @function
tree_place_layer_full:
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
    mov r12, r8
    mov qword ptr [rbp - 72], r9
    xor r15d, r15d
    mov r13, r12
    neg r13
.Lwhile_tree_place_layer_full_25:
    cmp r13, r12
    jg .Lendwhile_tree_place_layer_full_26
    mov r14, r12
    neg r14
.Lwhile_tree_place_layer_full_27:
    cmp r14, r12
    jg .Lendwhile_tree_place_layer_full_28
    cmp r13, 0
    jne .Landfalse_tree_place_layer_full_30
    cmp r14, 0
    je .Lelse_tree_place_layer_full_29
.Landfalse_tree_place_layer_full_30:
    mov rax, qword ptr [rbp - 72]
    push rax
    mov rax, qword ptr [rbp - 64]
    add rax, r14
    push rax
    mov rax, qword ptr [rbp - 56]
    push rax
    mov rax, qword ptr [rbp - 48]
    add rax, r13
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    pop rcx
    pop r8
    call tree_leaf_set
    cmp rax, 0
    je .Lelse_tree_place_layer_full_31
    add r15, 1
.Lelse_tree_place_layer_full_31:
.Lelse_tree_place_layer_full_29:
    add r14, 1
    jmp .Lwhile_tree_place_layer_full_27
.Lendwhile_tree_place_layer_full_28:
    add r13, 1
    jmp .Lwhile_tree_place_layer_full_25
.Lendwhile_tree_place_layer_full_26:
    mov rax, r15
.Lret_tree_place_layer_full_24:
    add rsp, 40
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl tree_place_oak
    .type tree_place_oak, @function
tree_place_oak:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 40
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov qword ptr [rbp - 48], rcx
    mov r14, r8
    mov qword ptr [rbp - 56], r9
    mov rax, qword ptr [rbp - 56]
    add rax, 1
    mov qword ptr [rbp - 72], rax
    cmp rbx, 0
    jne .Lelse_tree_place_oak_33
    mov rax, -1
    jmp .Lret_tree_place_oak_32
.Lelse_tree_place_oak_33:
    cmp qword ptr [rbp - 56], 0
    jne .Lelse_tree_place_oak_34
    mov rax, -1
    jmp .Lret_tree_place_oak_32
.Lelse_tree_place_oak_34:
    cmp r14, 4
    jge .Lelse_tree_place_oak_35
    mov rax, -1
    jmp .Lret_tree_place_oak_32
.Lelse_tree_place_oak_35:
    cmp r14, 12
    jle .Lelse_tree_place_oak_36
    mov rax, -1
    jmp .Lret_tree_place_oak_32
.Lelse_tree_place_oak_36:
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    mov rcx, qword ptr [rbp - 48]
    mov r8, r14
    call tree_can_place
    cmp rax, 0
    jne .Lelse_tree_place_oak_37
    xor eax, eax
    jmp .Lret_tree_place_oak_32
.Lelse_tree_place_oak_37:
    xor r15d, r15d
    xor eax, eax
    mov qword ptr [rbp - 64], rax
.Lwhile_tree_place_oak_38:
    cmp qword ptr [rbp - 64], r14
    jge .Lendwhile_tree_place_oak_39
    mov rax, qword ptr [rbp - 56]
    push rax
    mov rax, qword ptr [rbp - 48]
    push rax
    mov rax, r13
    add rax, qword ptr [rbp - 64]
    push rax
    mov rax, r12
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    pop rcx
    pop r8
    call world_set_block
    cmp rax, 0
    je .Lelse_tree_place_oak_40
    add r15, 1
.Lelse_tree_place_oak_40:
    add qword ptr [rbp - 64], 1
    jmp .Lwhile_tree_place_oak_38
.Lendwhile_tree_place_oak_39:
    mov rax, r15
    push rax
    mov rax, qword ptr [rbp - 72]
    push rax
    mov rax, 2
    push rax
    mov rax, qword ptr [rbp - 48]
    push rax
    mov rax, r13
    add rax, r14
    sub rax, 3
    push rax
    mov rax, r12
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    pop rcx
    pop r8
    pop r9
    sub rsp, 8
    call tree_place_layer_skip
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r15, rax
    mov rax, r15
    push rax
    mov rax, qword ptr [rbp - 72]
    push rax
    mov rax, 2
    push rax
    mov rax, qword ptr [rbp - 48]
    push rax
    mov rax, r13
    add rax, r14
    sub rax, 2
    push rax
    mov rax, r12
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    pop rcx
    pop r8
    pop r9
    sub rsp, 8
    call tree_place_layer_skip
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r15, rax
    mov rax, r15
    push rax
    mov rax, qword ptr [rbp - 72]
    push rax
    mov rax, 1
    push rax
    mov rax, qword ptr [rbp - 48]
    push rax
    mov rax, r13
    add rax, r14
    sub rax, 1
    push rax
    mov rax, r12
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    pop rcx
    pop r8
    pop r9
    sub rsp, 8
    call tree_place_layer_full
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r15, rax
    mov rax, r15
    push rax
    mov rax, qword ptr [rbp - 72]
    push rax
    mov rax, 1
    push rax
    mov rax, qword ptr [rbp - 48]
    push rax
    mov rax, r13
    add rax, r14
    push rax
    mov rax, r12
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    pop rcx
    pop r8
    pop r9
    sub rsp, 8
    call tree_place_layer_skip
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r15, rax
    mov rax, r15
    push rax
    mov rax, qword ptr [rbp - 72]
    push rax
    mov rax, qword ptr [rbp - 48]
    push rax
    mov rax, r13
    add rax, r14
    add rax, 1
    push rax
    mov rax, r12
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    pop rcx
    pop r8
    sub rsp, 8
    call tree_leaf_set
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r15, rax
    mov rax, r15
.Lret_tree_place_oak_32:
    add rsp, 40
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl tree_oak_expected_count
    .type tree_oak_expected_count, @function
tree_oak_expected_count:
    cmp rdi, 4
    jge .Lelse_tree_oak_expected_count_42
    xor eax, eax
    jmp .Lret_tree_oak_expected_count_41
.Lelse_tree_oak_expected_count_42:
    cmp rdi, 12
    jle .Lelse_tree_oak_expected_count_43
    xor eax, eax
    jmp .Lret_tree_oak_expected_count_41
.Lelse_tree_oak_expected_count_43:
    mov rax, rdi
    add rax, 20
    add rax, 20
    add rax, 8
    add rax, 4
    add rax, 1
.Lret_tree_oak_expected_count_41:
    ret

.section .note.GNU-stack,"",@progbits
