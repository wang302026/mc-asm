.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl combat_armor_durability
    .type combat_armor_durability, @function
combat_armor_durability:
    cmp rdi, 0
    jg .Lelse_combat_armor_durability_2
    xor eax, eax
    jmp .Lret_combat_armor_durability_1
.Lelse_combat_armor_durability_2:
    mov r11, rax
    mov rsi, rdi
    mov rax, rsi
    mov r10, 4
    cqo
    idiv r10
    mov rsi, rax
    mov rax, r11
    cmp rsi, 1
    jge .Lelse_combat_armor_durability_3
    mov rsi, 1
.Lelse_combat_armor_durability_3:
    mov rax, rsi
.Lret_combat_armor_durability_1:
    ret

    .globl combat_armor_mitigate_q1000
    .type combat_armor_mitigate_q1000, @function
combat_armor_mitigate_q1000:
    push rbx
    push r12
    push r13
    push r14
    mov r8, rdx
    cmp rdi, 0
    jg .Lelse_combat_armor_mitigate_q1000_5
    xor eax, eax
    jmp .Lret_combat_armor_mitigate_q1000_4
.Lelse_combat_armor_mitigate_q1000_5:
    cmp rsi, 0
    jge .Lelse_combat_armor_mitigate_q1000_6
    xor esi, esi
.Lelse_combat_armor_mitigate_q1000_6:
    cmp r8, 0
    jge .Lelse_combat_armor_mitigate_q1000_7
    xor r8d, r8d
.Lelse_combat_armor_mitigate_q1000_7:
    mov r12, 32
    add r12, r8
    mov r9, rsi
    imul r9, r9, 256
    mov rcx, rax
    mov r10, rdi
    imul r10, r10, 4096
    mov rax, r10
    mov r11, r12
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    sub r9, r10
    mov r11, rax
    mov rbx, rsi
    imul rbx, rbx, 256
    mov rax, rbx
    mov r10, 5
    cqo
    idiv r10
    mov rbx, rax
    mov rax, r11
    cmp r9, rbx
    jge .Lelse_combat_armor_mitigate_q1000_8
    mov r9, rbx
.Lelse_combat_armor_mitigate_q1000_8:
    cmp r9, 5120
    jle .Lelse_combat_armor_mitigate_q1000_9
    mov r9, 5120
.Lelse_combat_armor_mitigate_q1000_9:
    mov r13, 6400
    sub r13, r9
    mov rax, rdi
    imul rax, r13
    imul rax, rax, 1000
    mov r10, 6400
    cqo
    idiv r10
.Lret_combat_armor_mitigate_q1000_4:
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl combat_protection_q1000
    .type combat_protection_q1000, @function
combat_protection_q1000:
    cmp rdi, 0
    jg .Lelse_combat_protection_q1000_11
    xor eax, eax
    jmp .Lret_combat_protection_q1000_10
.Lelse_combat_protection_q1000_11:
    cmp rsi, 0
    jge .Lelse_combat_protection_q1000_12
    xor esi, esi
.Lelse_combat_protection_q1000_12:
    cmp rsi, 20
    jle .Lelse_combat_protection_q1000_13
    mov rsi, 20
.Lelse_combat_protection_q1000_13:
    mov rax, rdi
    mov r10, 25
    sub r10, rsi
    imul rax, r10
    imul rax, rax, 40
.Lret_combat_protection_q1000_10:
    ret

    .globl combat_final_damage_q1000
    .type combat_final_damage_q1000, @function
combat_final_damage_q1000:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov r14, rcx
    cmp rbx, 0
    jg .Lelse_combat_final_damage_q1000_15
    xor eax, eax
    jmp .Lret_combat_final_damage_q1000_14
.Lelse_combat_final_damage_q1000_15:
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    call combat_armor_mitigate_q1000
    mov r15, rax
    cmp r14, 0
    jge .Lelse_combat_final_damage_q1000_16
    xor r14d, r14d
.Lelse_combat_final_damage_q1000_16:
    cmp r14, 20
    jle .Lelse_combat_final_damage_q1000_17
    mov r14, 20
.Lelse_combat_final_damage_q1000_17:
    mov rax, r15
    mov r10, 25
    sub r10, r14
    imul rax, r10
    mov r10, 25
    cqo
    idiv r10
.Lret_combat_final_damage_q1000_14:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl combat_final_damage
    .type combat_final_damage, @function
combat_final_damage:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov r14, rcx
    cmp rbx, 0
    jg .Lelse_combat_final_damage_19
    xor eax, eax
    jmp .Lret_combat_final_damage_18
.Lelse_combat_final_damage_19:
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    mov rcx, r14
    call combat_final_damage_q1000
    mov r15, rax
    mov rax, r15
    add rax, 999
    mov r10, 1000
    cqo
    idiv r10
    mov r15, rax
    cmp r15, 1
    jge .Lelse_combat_final_damage_20
    mov r15, 1
.Lelse_combat_final_damage_20:
    mov rax, r15
.Lret_combat_final_damage_18:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl combat_attack_strength_q1000
    .type combat_attack_strength_q1000, @function
combat_attack_strength_q1000:
    cmp rsi, 0
    jg .Lelse_combat_attack_strength_q1000_22
    mov rax, 1000
    jmp .Lret_combat_attack_strength_q1000_21
.Lelse_combat_attack_strength_q1000_22:
    cmp rdi, 0
    jg .Lelse_combat_attack_strength_q1000_23
    mov rax, 200
    jmp .Lret_combat_attack_strength_q1000_21
.Lelse_combat_attack_strength_q1000_23:
    cmp rdi, rsi
    jl .Lelse_combat_attack_strength_q1000_24
    mov rax, 1000
    jmp .Lret_combat_attack_strength_q1000_21
.Lelse_combat_attack_strength_q1000_24:
    mov r11, rax
    mov r8, rdi
    imul r8, r8, 1000
    mov rax, r8
    mov r10, rsi
    cqo
    idiv r10
    mov r8, rax
    mov rax, r11
    mov r11, rax
    mov r9, r8
    imul r9, r8
    mov rax, r9
    mov r10, 1000
    cqo
    idiv r10
    mov r9, rax
    mov rax, r11
    mov rax, 200
    mov rcx, rax
    mov r10, r9
    imul r10, r10, 800
    mov rax, r10
    mov r11, 1000
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add rax, r10
.Lret_combat_attack_strength_q1000_21:
    ret

    .globl combat_scaled_attack
    .type combat_scaled_attack, @function
combat_scaled_attack:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    cmp rbx, 0
    jg .Lelse_combat_scaled_attack_26
    xor eax, eax
    jmp .Lret_combat_scaled_attack_25
.Lelse_combat_scaled_attack_26:
    mov rdi, r12
    mov rsi, r13
    call combat_attack_strength_q1000
    mov r14, rax
    mov rax, rbx
    imul rax, r14
    mov r10, 1000
    cqo
    idiv r10
.Lret_combat_scaled_attack_25:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl combat_crit_damage
    .type combat_crit_damage, @function
combat_crit_damage:
    mov r8, rdx
    cmp rdi, 0
    jg .Lelse_combat_crit_damage_28
    xor eax, eax
    jmp .Lret_combat_crit_damage_27
.Lelse_combat_crit_damage_28:
    cmp rsi, 0
    jne .Lelse_combat_crit_damage_29
    mov rax, rdi
    jmp .Lret_combat_crit_damage_27
.Lelse_combat_crit_damage_29:
    cmp r8, 0
    je .Lelse_combat_crit_damage_30
    mov rax, rdi
    jmp .Lret_combat_crit_damage_27
.Lelse_combat_crit_damage_30:
    mov rax, rdi
    imul rax, rax, 3
    mov r10, 2
    cqo
    idiv r10
.Lret_combat_crit_damage_27:
    ret

    .globl combat_knockback_q1000
    .type combat_knockback_q1000, @function
combat_knockback_q1000:
    cmp rdi, 0
    jg .Lelse_combat_knockback_q1000_32
    xor eax, eax
    jmp .Lret_combat_knockback_q1000_31
.Lelse_combat_knockback_q1000_32:
    cmp rsi, 0
    jge .Lelse_combat_knockback_q1000_33
    xor esi, esi
.Lelse_combat_knockback_q1000_33:
    cmp rsi, 1000
    jle .Lelse_combat_knockback_q1000_34
    mov rsi, 1000
.Lelse_combat_knockback_q1000_34:
    mov rax, rdi
    mov r10, 1000
    sub r10, rsi
    imul rax, r10
    mov r10, 1000
    cqo
    idiv r10
.Lret_combat_knockback_q1000_31:
    ret

.section .note.GNU-stack,"",@progbits
