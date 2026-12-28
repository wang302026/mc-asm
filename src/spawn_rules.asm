.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl spawn_hostile_light_ok
    .type spawn_hostile_light_ok, @function
spawn_hostile_light_ok:
    cmp rdi, 0
    jne .Lelse_spawn_hostile_light_ok_2
    mov rax, 1
    jmp .Lret_spawn_hostile_light_ok_1
.Lelse_spawn_hostile_light_ok_2:
    xor eax, eax
.Lret_spawn_hostile_light_ok_1:
    ret

    .globl spawn_difficulty_allows_hostile
    .type spawn_difficulty_allows_hostile, @function
spawn_difficulty_allows_hostile:
    cmp rdi, 0
    jle .Lelse_spawn_difficulty_allows_hostile_4
    mov rax, 1
    jmp .Lret_spawn_difficulty_allows_hostile_3
.Lelse_spawn_difficulty_allows_hostile_4:
    xor eax, eax
.Lret_spawn_difficulty_allows_hostile_3:
    ret

    .globl spawn_cap_allows
    .type spawn_cap_allows, @function
spawn_cap_allows:
    cmp rsi, 0
    jg .Lelse_spawn_cap_allows_6
    xor eax, eax
    jmp .Lret_spawn_cap_allows_5
.Lelse_spawn_cap_allows_6:
    cmp rdi, 0
    jge .Lelse_spawn_cap_allows_7
    xor eax, eax
    jmp .Lret_spawn_cap_allows_5
.Lelse_spawn_cap_allows_7:
    cmp rdi, rsi
    jge .Lelse_spawn_cap_allows_8
    mov rax, 1
    jmp .Lret_spawn_cap_allows_5
.Lelse_spawn_cap_allows_8:
    xor eax, eax
.Lret_spawn_cap_allows_5:
    ret

    .globl spawn_distance_ok
    .type spawn_distance_ok, @function
spawn_distance_ok:
    push rbx
    mov r8, rdx
    cmp rsi, 0
    jge .Lelse_spawn_distance_ok_10
    xor esi, esi
.Lelse_spawn_distance_ok_10:
    cmp r8, 0
    jge .Lelse_spawn_distance_ok_11
    xor eax, eax
    jmp .Lret_spawn_distance_ok_9
.Lelse_spawn_distance_ok_11:
    cmp r8, rsi
    jge .Lelse_spawn_distance_ok_12
    xor eax, eax
    jmp .Lret_spawn_distance_ok_9
.Lelse_spawn_distance_ok_12:
    mov r9, rsi
    imul r9, rsi
    mov rbx, r8
    imul rbx, r8
    cmp rdi, r9
    jge .Lelse_spawn_distance_ok_13
    xor eax, eax
    jmp .Lret_spawn_distance_ok_9
.Lelse_spawn_distance_ok_13:
    cmp rdi, rbx
    jle .Lelse_spawn_distance_ok_14
    xor eax, eax
    jmp .Lret_spawn_distance_ok_9
.Lelse_spawn_distance_ok_14:
    mov rax, 1
.Lret_spawn_distance_ok_9:
    pop rbx
    ret

    .globl spawn_hostile_allowed
    .type spawn_hostile_allowed, @function
spawn_hostile_allowed:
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
    call spawn_hostile_light_ok
    cmp rax, 0
    jne .Lelse_spawn_hostile_allowed_16
    xor eax, eax
    jmp .Lret_spawn_hostile_allowed_15
.Lelse_spawn_hostile_allowed_16:
    mov rdi, r12
    call spawn_difficulty_allows_hostile
    cmp rax, 0
    jne .Lelse_spawn_hostile_allowed_17
    xor eax, eax
    jmp .Lret_spawn_hostile_allowed_15
.Lelse_spawn_hostile_allowed_17:
    mov rdi, r13
    mov rsi, r14
    call spawn_cap_allows
    cmp rax, 0
    jne .Lelse_spawn_hostile_allowed_18
    xor eax, eax
    jmp .Lret_spawn_hostile_allowed_15
.Lelse_spawn_hostile_allowed_18:
    mov rdi, r15
    mov rsi, qword ptr [rbp - 48]
    mov rdx, 128
    call spawn_distance_ok
    cmp rax, 0
    jne .Lelse_spawn_hostile_allowed_19
    xor eax, eax
    jmp .Lret_spawn_hostile_allowed_15
.Lelse_spawn_hostile_allowed_19:
    mov rax, 1
.Lret_spawn_hostile_allowed_15:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl spawn_despawn_action
    .type spawn_despawn_action, @function
spawn_despawn_action:
    cmp rdi, 16384
    jle .Lelse_spawn_despawn_action_21
    mov rax, 2
    jmp .Lret_spawn_despawn_action_20
.Lelse_spawn_despawn_action_21:
    cmp rsi, 0
    je .Lelse_spawn_despawn_action_22
    cmp rdi, 1024
    jle .Lelse_spawn_despawn_action_23
    mov rax, 1
    jmp .Lret_spawn_despawn_action_20
.Lelse_spawn_despawn_action_23:
.Lelse_spawn_despawn_action_22:
    xor eax, eax
.Lret_spawn_despawn_action_20:
    ret

    .globl spawn_pack_count
    .type spawn_pack_count, @function
spawn_pack_count:
    cmp rsi, 0
    jg .Lelse_spawn_pack_count_25
    mov rax, 1
    jmp .Lret_spawn_pack_count_24
.Lelse_spawn_pack_count_25:
    mov r8, rdi
    cmp r8, 0
    jge .Lelse_spawn_pack_count_26
    neg r8
.Lelse_spawn_pack_count_26:
    mov rax, r8
    mov r10, rsi
    cqo
    idiv r10
    mov rax, rdx
    add rax, 1
.Lret_spawn_pack_count_24:
    ret

    .globl spawn_weight_pick
    .type spawn_weight_pick, @function
spawn_weight_pick:
    push rbx
    push r12
    push r13
    push r14
    mov r8, rdx
    cmp rsi, 0
    jne .Lelse_spawn_weight_pick_28
    mov rax, -1
    jmp .Lret_spawn_weight_pick_27
.Lelse_spawn_weight_pick_28:
    cmp r8, 0
    jg .Lelse_spawn_weight_pick_29
    mov rax, -1
    jmp .Lret_spawn_weight_pick_27
.Lelse_spawn_weight_pick_29:
    cmp rdi, 0
    jge .Lelse_spawn_weight_pick_30
    mov rax, -1
    jmp .Lret_spawn_weight_pick_27
.Lelse_spawn_weight_pick_30:
    xor r12d, r12d
    xor r9d, r9d
.Lwhile_spawn_weight_pick_31:
    cmp r9, r8
    jge .Lendwhile_spawn_weight_pick_32
    mov rbx, rsi
    mov r10, r9
    imul r10, r10, 4
    add rbx, r10
    mov ebx, dword ptr [rbx]
    cmp rbx, 0
    jle .Lelse_spawn_weight_pick_33
    mov rax, r12
    add rax, rbx
    mov r12, rax
.Lelse_spawn_weight_pick_33:
    add r9, 1
    jmp .Lwhile_spawn_weight_pick_31
.Lendwhile_spawn_weight_pick_32:
    cmp r12, 0
    jg .Lelse_spawn_weight_pick_34
    mov rax, -1
    jmp .Lret_spawn_weight_pick_27
.Lelse_spawn_weight_pick_34:
    mov r11, rax
    mov r14, rdi
    mov rax, r14
    mov r10, r12
    cqo
    idiv r10
    mov r14, rdx
    mov rax, r11
    xor r13d, r13d
    xor r9d, r9d
.Lwhile_spawn_weight_pick_35:
    cmp r9, r8
    jge .Lendwhile_spawn_weight_pick_36
    mov rbx, rsi
    mov r10, r9
    imul r10, r10, 4
    add rbx, r10
    mov ebx, dword ptr [rbx]
    cmp rbx, 0
    jle .Lelse_spawn_weight_pick_37
    mov rax, r13
    add rax, rbx
    mov r13, rax
    cmp r14, r13
    jge .Lelse_spawn_weight_pick_38
    mov rax, r9
    jmp .Lret_spawn_weight_pick_27
.Lelse_spawn_weight_pick_38:
.Lelse_spawn_weight_pick_37:
    add r9, 1
    jmp .Lwhile_spawn_weight_pick_35
.Lendwhile_spawn_weight_pick_36:
    mov rax, -1
.Lret_spawn_weight_pick_27:
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl spawn_baby_chance
    .type spawn_baby_chance, @function
spawn_baby_chance:
    mov rsi, rdi
    cmp rsi, 0
    jge .Lelse_spawn_baby_chance_40
    neg rsi
.Lelse_spawn_baby_chance_40:
    mov rax, rsi
    mov r10, 20
    cqo
    idiv r10
    mov rax, rdx
    cmp rax, 0
    jne .Lelse_spawn_baby_chance_41
    mov rax, 1
    jmp .Lret_spawn_baby_chance_39
.Lelse_spawn_baby_chance_41:
    xor eax, eax
.Lret_spawn_baby_chance_39:
    ret

    .globl spawn_despawn_distance_limit
    .type spawn_despawn_distance_limit, @function
spawn_despawn_distance_limit:
    cmp rdi, 0
    je .Lelse_spawn_despawn_distance_limit_43
    mov rax, 128
    jmp .Lret_spawn_despawn_distance_limit_42
.Lelse_spawn_despawn_distance_limit_43:
    mov rax, 32
.Lret_spawn_despawn_distance_limit_42:
    ret

.section .note.GNU-stack,"",@progbits
