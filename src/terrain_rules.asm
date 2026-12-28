.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl tr_hash2
    .type tr_hash2, @function
tr_hash2:
    mov r8, rdx
    mov r9, rdi
    mov r10, rsi
    imul r10, r10, 374761393
    xor r9, r10
    mov r10, r8
    imul r10, r10, 668265263
    xor r9, r10
    mov rax, r9
    mov r10, r9
    sar r10, 13
    xor rax, r10
    imul rax, rax, 1274126177
    mov r9, rax
    mov rax, r9
    mov r10, r9
    sar r10, 16
    xor rax, r10
    mov r9, rax
    mov rax, r9
    mov r10, 9223372036854775807
    and rax, r10
.Lret_tr_hash2_1:
    ret

    .globl tr_hash3
    .type tr_hash3, @function
tr_hash3:
    push rbx
    mov r8, rdx
    mov r9, rcx
    mov rbx, rdi
    mov r10, rsi
    imul r10, r10, 374761393
    xor rbx, r10
    mov r10, r8
    imul r10, r10, 1103515245
    xor rbx, r10
    mov r10, r9
    imul r10, r10, 668265263
    xor rbx, r10
    mov rax, rbx
    mov r10, rbx
    sar r10, 13
    xor rax, r10
    imul rax, rax, 1274126177
    mov rbx, rax
    mov rax, rbx
    mov r10, rbx
    sar r10, 16
    xor rax, r10
    mov rbx, rax
    mov rax, rbx
    mov r10, 9223372036854775807
    and rax, r10
.Lret_tr_hash3_2:
    pop rbx
    ret

    .globl tr_abs
    .type tr_abs, @function
tr_abs:
    cmp rdi, 0
    jge .Lelse_tr_abs_4
    mov rax, rdi
    neg rax
    jmp .Lret_tr_abs_3
.Lelse_tr_abs_4:
    mov rax, rdi
.Lret_tr_abs_3:
    ret

    .globl tr_lerp
    .type tr_lerp, @function
tr_lerp:
    mov r8, rdx
    mov r9, rcx
    cmp r9, 0
    jne .Lelse_tr_lerp_6
    mov rax, rdi
    jmp .Lret_tr_lerp_5
.Lelse_tr_lerp_6:
    mov rax, rdi
    mov rcx, rax
    mov r10, rsi
    sub r10, rdi
    imul r10, r8
    mov rax, r10
    mov r11, r9
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add rax, r10
.Lret_tr_lerp_5:
    ret

    .globl tr_smooth
    .type tr_smooth, @function
tr_smooth:
    cmp rdi, 0
    jge .Lelse_tr_smooth_8
    xor edi, edi
.Lelse_tr_smooth_8:
    cmp rdi, 1000
    jle .Lelse_tr_smooth_9
    mov rdi, 1000
.Lelse_tr_smooth_9:
    mov rax, rdi
    imul rax, rdi
    mov r10, 3000
    mov r11, 2
    imul r11, rdi
    sub r10, r11
    imul rax, r10
    mov r10, 1000000
    cqo
    idiv r10
.Lret_tr_smooth_7:
    ret

    .globl tr_val_noise2
    .type tr_val_noise2, @function
tr_val_noise2:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 88
    mov rbx, rdi
    mov r12, rsi
    mov qword ptr [rbp - 48], rdx
    mov r13, rcx
    cmp r13, 0
    jg .Lelse_tr_val_noise2_11
    xor eax, eax
    jmp .Lret_tr_val_noise2_10
.Lelse_tr_val_noise2_11:
    mov r11, rax
    mov r14, r12
    mov rax, r14
    mov r10, r13
    cqo
    idiv r10
    mov r14, rax
    mov rax, r11
    cmp r12, 0
    jge .Lelse_tr_val_noise2_12
    mov rax, r12
    mov r10, r13
    cqo
    idiv r10
    mov rax, rdx
    cmp rax, 0
    je .Lelse_tr_val_noise2_12
    sub r14, 1
.Lelse_tr_val_noise2_12:
    mov r11, rax
    mov r15, qword ptr [rbp - 48]
    mov rax, r15
    mov r10, r13
    cqo
    idiv r10
    mov r15, rax
    mov rax, r11
    cmp qword ptr [rbp - 48], 0
    jge .Lelse_tr_val_noise2_13
    mov rax, qword ptr [rbp - 48]
    mov r10, r13
    cqo
    idiv r10
    mov rax, rdx
    cmp rax, 0
    je .Lelse_tr_val_noise2_13
    sub r15, 1
.Lelse_tr_val_noise2_13:
    mov rax, r12
    mov r10, r14
    imul r10, r13
    sub rax, r10
    mov qword ptr [rbp - 56], rax
    mov rax, qword ptr [rbp - 48]
    mov r10, r15
    imul r10, r13
    sub rax, r10
    mov qword ptr [rbp - 64], rax
    mov r11, rax
    mov rdi, qword ptr [rbp - 56]
    imul rdi, rdi, 1000
    mov rax, rdi
    mov r10, r13
    cqo
    idiv r10
    mov rdi, rax
    mov rax, r11
    call tr_smooth
    mov qword ptr [rbp - 72], rax
    mov r11, rax
    mov rdi, qword ptr [rbp - 64]
    imul rdi, rdi, 1000
    mov rax, rdi
    mov r10, r13
    cqo
    idiv r10
    mov rdi, rax
    mov rax, r11
    call tr_smooth
    mov qword ptr [rbp - 80], rax
    mov rdi, rbx
    mov rsi, r14
    mov rdx, r15
    call tr_hash2
    mov rcx, 2001
    cqo
    idiv rcx
    mov rax, rdx
    sub rax, 1000
    mov qword ptr [rbp - 88], rax
    mov rax, r15
    push rax
    mov rax, r14
    add rax, 1
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    call tr_hash2
    mov rcx, 2001
    cqo
    idiv rcx
    mov rax, rdx
    sub rax, 1000
    mov qword ptr [rbp - 96], rax
    mov rax, r15
    add rax, 1
    push rax
    mov rax, r14
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    call tr_hash2
    mov rcx, 2001
    cqo
    idiv rcx
    mov rax, rdx
    sub rax, 1000
    mov qword ptr [rbp - 104], rax
    mov rax, r15
    add rax, 1
    push rax
    mov rax, r14
    add rax, 1
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    call tr_hash2
    mov rcx, 2001
    cqo
    idiv rcx
    mov rax, rdx
    sub rax, 1000
    mov qword ptr [rbp - 112], rax
    mov rdi, qword ptr [rbp - 88]
    mov rsi, qword ptr [rbp - 96]
    mov rdx, qword ptr [rbp - 72]
    mov rcx, 1000
    call tr_lerp
    mov qword ptr [rbp - 120], rax
    mov rdi, qword ptr [rbp - 104]
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 72]
    mov rcx, 1000
    call tr_lerp
    mov qword ptr [rbp - 128], rax
    mov rdi, qword ptr [rbp - 120]
    mov rsi, qword ptr [rbp - 128]
    mov rdx, qword ptr [rbp - 80]
    mov rcx, 1000
    call tr_lerp
.Lret_tr_val_noise2_10:
    add rsp, 88
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl tr_val_noise3
    .type tr_val_noise3, @function
tr_val_noise3:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 104
    mov rbx, rdi
    mov qword ptr [rbp - 48], rsi
    mov qword ptr [rbp - 56], rdx
    mov qword ptr [rbp - 64], rcx
    mov r12, r8
    cmp r12, 0
    jg .Lelse_tr_val_noise3_15
    xor eax, eax
    jmp .Lret_tr_val_noise3_14
.Lelse_tr_val_noise3_15:
    mov r11, rax
    mov r13, qword ptr [rbp - 48]
    mov rax, r13
    mov r10, r12
    cqo
    idiv r10
    mov r13, rax
    mov rax, r11
    cmp qword ptr [rbp - 48], 0
    jge .Lelse_tr_val_noise3_16
    mov rax, qword ptr [rbp - 48]
    mov r10, r12
    cqo
    idiv r10
    mov rax, rdx
    cmp rax, 0
    je .Lelse_tr_val_noise3_16
    sub r13, 1
.Lelse_tr_val_noise3_16:
    mov r11, rax
    mov r14, qword ptr [rbp - 56]
    mov rax, r14
    mov r10, r12
    cqo
    idiv r10
    mov r14, rax
    mov rax, r11
    cmp qword ptr [rbp - 56], 0
    jge .Lelse_tr_val_noise3_17
    mov rax, qword ptr [rbp - 56]
    mov r10, r12
    cqo
    idiv r10
    mov rax, rdx
    cmp rax, 0
    je .Lelse_tr_val_noise3_17
    sub r14, 1
.Lelse_tr_val_noise3_17:
    mov r11, rax
    mov r15, qword ptr [rbp - 64]
    mov rax, r15
    mov r10, r12
    cqo
    idiv r10
    mov r15, rax
    mov rax, r11
    cmp qword ptr [rbp - 64], 0
    jge .Lelse_tr_val_noise3_18
    mov rax, qword ptr [rbp - 64]
    mov r10, r12
    cqo
    idiv r10
    mov rax, rdx
    cmp rax, 0
    je .Lelse_tr_val_noise3_18
    sub r15, 1
.Lelse_tr_val_noise3_18:
    mov rax, qword ptr [rbp - 48]
    mov r10, r13
    imul r10, r12
    sub rax, r10
    mov qword ptr [rbp - 72], rax
    mov rax, qword ptr [rbp - 56]
    mov r10, r14
    imul r10, r12
    sub rax, r10
    mov qword ptr [rbp - 80], rax
    mov rax, qword ptr [rbp - 64]
    mov r10, r15
    imul r10, r12
    sub rax, r10
    mov qword ptr [rbp - 88], rax
    mov r11, rax
    mov rdi, qword ptr [rbp - 72]
    imul rdi, rdi, 1000
    mov rax, rdi
    mov r10, r12
    cqo
    idiv r10
    mov rdi, rax
    mov rax, r11
    call tr_smooth
    mov qword ptr [rbp - 96], rax
    mov r11, rax
    mov rdi, qword ptr [rbp - 80]
    imul rdi, rdi, 1000
    mov rax, rdi
    mov r10, r12
    cqo
    idiv r10
    mov rdi, rax
    mov rax, r11
    call tr_smooth
    mov qword ptr [rbp - 104], rax
    mov r11, rax
    mov rdi, qword ptr [rbp - 88]
    imul rdi, rdi, 1000
    mov rax, rdi
    mov r10, r12
    cqo
    idiv r10
    mov rdi, rax
    mov rax, r11
    call tr_smooth
    mov qword ptr [rbp - 112], rax
    mov rax, 1000
    push rax
    mov rax, qword ptr [rbp - 96]
    push rax
    mov rax, r15
    push rax
    mov rax, r14
    push rax
    mov rax, r13
    add rax, 1
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    pop rcx
    call tr_hash3
    mov rcx, 2001
    cqo
    idiv rcx
    mov rax, rdx
    sub rax, 1000
    push rax
    mov rdi, rbx
    mov rsi, r13
    mov rdx, r14
    mov rcx, r15
    sub rsp, 8
    call tr_hash3
    add rsp, 8
    mov rcx, 2001
    cqo
    idiv rcx
    mov rax, rdx
    sub rax, 1000
    mov rdi, rax
    pop rsi
    pop rdx
    pop rcx
    call tr_lerp
    mov qword ptr [rbp - 120], rax
    mov rax, 1000
    push rax
    mov rax, qword ptr [rbp - 96]
    push rax
    mov rax, r15
    add rax, 1
    push rax
    mov rax, r14
    push rax
    mov rax, r13
    add rax, 1
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    pop rcx
    call tr_hash3
    mov rcx, 2001
    cqo
    idiv rcx
    mov rax, rdx
    sub rax, 1000
    push rax
    mov rax, r15
    add rax, 1
    push rax
    mov rax, r14
    push rax
    mov rax, r13
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    pop rcx
    sub rsp, 8
    call tr_hash3
    add rsp, 8
    mov rcx, 2001
    cqo
    idiv rcx
    mov rax, rdx
    sub rax, 1000
    mov rdi, rax
    pop rsi
    pop rdx
    pop rcx
    call tr_lerp
    mov qword ptr [rbp - 128], rax
    mov rax, 1000
    push rax
    mov rax, qword ptr [rbp - 96]
    push rax
    mov rax, r15
    push rax
    mov rax, r14
    add rax, 1
    push rax
    mov rax, r13
    add rax, 1
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    pop rcx
    call tr_hash3
    mov rcx, 2001
    cqo
    idiv rcx
    mov rax, rdx
    sub rax, 1000
    push rax
    mov rax, r15
    push rax
    mov rax, r14
    add rax, 1
    push rax
    mov rax, r13
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    pop rcx
    sub rsp, 8
    call tr_hash3
    add rsp, 8
    mov rcx, 2001
    cqo
    idiv rcx
    mov rax, rdx
    sub rax, 1000
    mov rdi, rax
    pop rsi
    pop rdx
    pop rcx
    call tr_lerp
    mov qword ptr [rbp - 136], rax
    mov rax, 1000
    push rax
    mov rax, qword ptr [rbp - 96]
    push rax
    mov rax, r15
    add rax, 1
    push rax
    mov rax, r14
    add rax, 1
    push rax
    mov rax, r13
    add rax, 1
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    pop rcx
    call tr_hash3
    mov rcx, 2001
    cqo
    idiv rcx
    mov rax, rdx
    sub rax, 1000
    push rax
    mov rax, r15
    add rax, 1
    push rax
    mov rax, r14
    add rax, 1
    push rax
    mov rax, r13
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    pop rcx
    sub rsp, 8
    call tr_hash3
    add rsp, 8
    mov rcx, 2001
    cqo
    idiv rcx
    mov rax, rdx
    sub rax, 1000
    mov rdi, rax
    pop rsi
    pop rdx
    pop rcx
    call tr_lerp
    mov qword ptr [rbp - 144], rax
    mov rdi, qword ptr [rbp - 120]
    mov rsi, qword ptr [rbp - 128]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, 1000
    call tr_lerp
    mov qword ptr [rbp - 120], rax
    mov rdi, qword ptr [rbp - 136]
    mov rsi, qword ptr [rbp - 144]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, 1000
    call tr_lerp
    mov qword ptr [rbp - 136], rax
    mov rdi, qword ptr [rbp - 120]
    mov rsi, qword ptr [rbp - 136]
    mov rdx, qword ptr [rbp - 104]
    mov rcx, 1000
    call tr_lerp
.Lret_tr_val_noise3_14:
    add rsp, 104
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl tr_fbm2
    .type tr_fbm2, @function
tr_fbm2:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 40
    mov qword ptr [rbp - 48], rdi
    mov qword ptr [rbp - 56], rsi
    mov qword ptr [rbp - 64], rdx
    mov rbx, rcx
    cmp rbx, 1
    jge .Lelse_tr_fbm2_20
    xor eax, eax
    jmp .Lret_tr_fbm2_19
.Lelse_tr_fbm2_20:
    cmp rbx, 8
    jle .Lelse_tr_fbm2_21
    mov rbx, 8
.Lelse_tr_fbm2_21:
    xor r12d, r12d
    mov r13, 1000
    xor r15d, r15d
    mov r14, 64
.Lwhile_tr_fbm2_22:
    cmp rbx, 0
    jle .Lendwhile_tr_fbm2_23
    mov rdi, qword ptr [rbp - 48]
    mov rsi, qword ptr [rbp - 56]
    mov rdx, qword ptr [rbp - 64]
    mov rcx, r14
    call tr_val_noise2
    mov qword ptr [rbp - 72], rax
    mov rax, r12
    mov rcx, rax
    mov r10, qword ptr [rbp - 72]
    imul r10, r13
    mov rax, r10
    mov r11, 1000
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add rax, r10
    mov r12, rax
    mov rax, r15
    add rax, r13
    mov r15, rax
    mov rax, r13
    imul rax, rax, 500
    mov r10, 1000
    cqo
    idiv r10
    mov r13, rax
    mov rax, r14
    mov r10, 2
    cqo
    idiv r10
    mov r14, rax
    cmp r14, 1
    jge .Lelse_tr_fbm2_24
    mov r14, 1
.Lelse_tr_fbm2_24:
    sub rbx, 1
    jmp .Lwhile_tr_fbm2_22
.Lendwhile_tr_fbm2_23:
    cmp r15, 0
    jg .Lelse_tr_fbm2_25
    xor eax, eax
    jmp .Lret_tr_fbm2_19
.Lelse_tr_fbm2_25:
    mov rax, r12
    imul rax, rax, 1000
    mov r10, r15
    cqo
    idiv r10
.Lret_tr_fbm2_19:
    add rsp, 40
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl tr_fbm3
    .type tr_fbm3, @function
tr_fbm3:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 40
    mov qword ptr [rbp - 48], rdi
    mov qword ptr [rbp - 56], rsi
    mov qword ptr [rbp - 64], rdx
    mov qword ptr [rbp - 72], rcx
    mov rbx, r8
    cmp rbx, 1
    jge .Lelse_tr_fbm3_27
    xor eax, eax
    jmp .Lret_tr_fbm3_26
.Lelse_tr_fbm3_27:
    cmp rbx, 6
    jle .Lelse_tr_fbm3_28
    mov rbx, 6
.Lelse_tr_fbm3_28:
    xor r12d, r12d
    mov r13, 1000
    xor r15d, r15d
    mov r14, 32
.Lwhile_tr_fbm3_29:
    cmp rbx, 0
    jle .Lendwhile_tr_fbm3_30
    mov rax, r12
    push rax
    mov rdi, qword ptr [rbp - 48]
    mov rsi, qword ptr [rbp - 56]
    mov rdx, qword ptr [rbp - 64]
    mov rcx, qword ptr [rbp - 72]
    mov r8, r14
    sub rsp, 8
    call tr_val_noise3
    add rsp, 8
    imul rax, r13
    mov rcx, 1000
    cqo
    idiv rcx
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r12, rax
    mov rax, r15
    add rax, r13
    mov r15, rax
    mov rax, r13
    mov r10, 2
    cqo
    idiv r10
    mov r13, rax
    mov rax, r14
    mov r10, 2
    cqo
    idiv r10
    mov r14, rax
    cmp r14, 1
    jge .Lelse_tr_fbm3_31
    mov r14, 1
.Lelse_tr_fbm3_31:
    sub rbx, 1
    jmp .Lwhile_tr_fbm3_29
.Lendwhile_tr_fbm3_30:
    cmp r15, 0
    jg .Lelse_tr_fbm3_32
    xor eax, eax
    jmp .Lret_tr_fbm3_26
.Lelse_tr_fbm3_32:
    mov rax, r12
    imul rax, rax, 1000
    mov r10, r15
    cqo
    idiv r10
.Lret_tr_fbm3_26:
    add rsp, 40
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl tr_ridge
    .type tr_ridge, @function
tr_ridge:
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
    mov rcx, 4
    call tr_fbm2
    mov r14, rax
    mov rax, 1000
    push rax
    mov rdi, r14
    sub rsp, 8
    call tr_abs
    add rsp, 8
    mov rcx, rax
    pop rax
    sub rax, rcx
    mov r14, rax
    mov rax, r14
    imul rax, r14
    mov r10, 1000
    cqo
    idiv r10
.Lret_tr_ridge_33:
    add rsp, 8
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl tr_continental
    .type tr_continental, @function
tr_continental:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov rax, 5
    push rax
    mov rax, r13
    push rax
    mov rax, r12
    push rax
    mov rdi, rbx
    add rdi, 101
    pop rsi
    pop rdx
    pop rcx
    call tr_fbm2
    imul rax, rax, 2
.Lret_tr_continental_34:
    pop r13
    pop r12
    pop rbx
    ret

    .globl tr_erosion
    .type tr_erosion, @function
tr_erosion:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov rax, 4
    push rax
    mov rax, r13
    push rax
    mov rax, r12
    push rax
    mov rdi, rbx
    add rdi, 211
    pop rsi
    pop rdx
    pop rcx
    call tr_fbm2
    imul rax, rax, 3
    mov rcx, 2
    cqo
    idiv rcx
.Lret_tr_erosion_35:
    pop r13
    pop r12
    pop rbx
    ret

    .globl tr_weirdness
    .type tr_weirdness, @function
tr_weirdness:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov rax, 3
    push rax
    mov rax, r13
    push rax
    mov rax, r12
    push rax
    mov rdi, rbx
    add rdi, 307
    pop rsi
    pop rdx
    pop rcx
    call tr_fbm2
    imul rax, rax, 2
.Lret_tr_weirdness_36:
    pop r13
    pop r12
    pop rbx
    ret

    .globl tr_peaks
    .type tr_peaks, @function
tr_peaks:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov rax, r13
    push rax
    mov rax, r12
    push rax
    mov rdi, rbx
    add rdi, 409
    pop rsi
    pop rdx
    call tr_ridge
.Lret_tr_peaks_37:
    pop r13
    pop r12
    pop rbx
    ret

    .globl tr_spline
    .type tr_spline, @function
tr_spline:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 8
    mov r8, rdx
    cmp rdi, 0
    jne .Lelse_tr_spline_39
    xor eax, eax
    jmp .Lret_tr_spline_38
.Lelse_tr_spline_39:
    cmp rsi, 0
    jg .Lelse_tr_spline_40
    xor eax, eax
    jmp .Lret_tr_spline_38
.Lelse_tr_spline_40:
    cmp rsi, 1
    jne .Lelse_tr_spline_41
    mov rax, rdi
    add rax, 8
    mov rax, qword ptr [rax]
    jmp .Lret_tr_spline_38
.Lelse_tr_spline_41:
    xor r9d, r9d
.Lwhile_tr_spline_42:
    mov rax, r9
    push rax
    mov rax, rsi
    sub rax, 1
    mov rcx, rax
    pop rax
    cmp rax, rcx
    jge .Lendwhile_tr_spline_43
    mov rbx, rdi
    mov r10, r9
    imul r10, r10, 24
    add rbx, r10
    mov rbx, qword ptr [rbx]
    mov r13, rdi
    mov r10, r9
    add r10, 1
    imul r10, r10, 24
    add r13, r10
    mov r13, qword ptr [r13]
    cmp r8, rbx
    jg .Lelse_tr_spline_44
    mov rax, rdi
    mov r10, r9
    imul r10, r10, 24
    add rax, r10
    add rax, 8
    mov rax, qword ptr [rax]
    jmp .Lret_tr_spline_38
.Lelse_tr_spline_44:
    cmp r8, r13
    jg .Lelse_tr_spline_45
    mov r12, rdi
    mov r10, r9
    imul r10, r10, 24
    add r12, r10
    add r12, 8
    mov r12, qword ptr [r12]
    mov r14, rdi
    mov r10, r9
    add r10, 1
    imul r10, r10, 24
    add r14, r10
    add r14, 8
    mov r14, qword ptr [r14]
    mov r15, r13
    sub r15, rbx
    cmp r15, 0
    jg .Lelse_tr_spline_46
    mov rax, r14
    jmp .Lret_tr_spline_38
.Lelse_tr_spline_46:
    mov rax, r8
    sub rax, rbx
    mov qword ptr [rbp - 48], rax
    mov rax, r12
    mov rcx, rax
    mov r10, r14
    sub r10, r12
    imul r10, qword ptr [rbp - 48]
    mov rax, r10
    mov r11, r15
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add rax, r10
    jmp .Lret_tr_spline_38
.Lelse_tr_spline_45:
    add r9, 1
    jmp .Lwhile_tr_spline_42
.Lendwhile_tr_spline_43:
    mov rax, rdi
    mov r10, rsi
    sub r10, 1
    imul r10, r10, 24
    add rax, r10
    add rax, 8
    mov rax, qword ptr [rax]
.Lret_tr_spline_38:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl tr_base_height
    .type tr_base_height, @function
tr_base_height:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov r8, rdx
    mov r9, rcx
    cmp rdi, -3000
    jge .Lelse_tr_base_height_48
    mov rbx, 62
    mov rcx, rax
    mov r10, rdi
    mov rax, r10
    mov r11, 60
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add rbx, r10
    cmp rbx, 20
    jge .Lelse_tr_base_height_49
    mov rbx, 20
.Lelse_tr_base_height_49:
    mov rax, rbx
    jmp .Lret_tr_base_height_47
.Lelse_tr_base_height_48:
    mov r12, 64
    mov rcx, rax
    mov r10, rdi
    mov rax, r10
    mov r11, 80
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add r12, r10
    mov r14, 64
    mov rcx, rax
    mov r10, rdi
    mov rax, r10
    mov r11, 30
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add r14, r10
    mov rcx, rax
    mov r10, rsi
    mov rax, r10
    mov r11, 20
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add r14, r10
    cmp rsi, -1000
    jge .Lelse_tr_base_height_50
    mov r11, rax
    mov r15, r8
    xor r10d, r10d
    sub r10, rsi
    imul r15, r10
    mov rax, r15
    mov r10, 4000
    cqo
    idiv r10
    mov r15, rax
    mov rax, r11
    mov r11, rax
    mov r13, r15
    mov rax, r13
    mov r10, 8
    cqo
    idiv r10
    mov r13, rax
    mov rax, r11
    jmp .Lendif_tr_base_height_51
.Lelse_tr_base_height_50:
    xor r13d, r13d
.Lendif_tr_base_height_51:
    mov rbx, r14
    cmp rdi, 3000
    jle .Lelse_tr_base_height_52
    mov rbx, r14
    mov rcx, rax
    mov r10, r8
    mov r11, rdi
    sub r11, 3000
    imul r10, r11
    mov rax, r10
    mov r11, 6000
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add rbx, r10
    add rbx, r13
.Lelse_tr_base_height_52:
    cmp rbx, r12
    jge .Lelse_tr_base_height_53
    mov rbx, r12
.Lelse_tr_base_height_53:
    cmp rbx, 5
    jge .Lelse_tr_base_height_54
    mov rbx, 5
.Lelse_tr_base_height_54:
    cmp rbx, 300
    jle .Lelse_tr_base_height_55
    mov rbx, 300
.Lelse_tr_base_height_55:
    mov rax, rbx
.Lret_tr_base_height_47:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl tr_depth
    .type tr_depth, @function
tr_depth:
    mov r8, rdx
    mov rax, rdi
    mov r10, rsi
    sub r10, r8
    sub rax, r10
.Lret_tr_depth_56:
    ret

    .globl tr_is_ocean
    .type tr_is_ocean, @function
tr_is_ocean:
    mov r8, rdx
    cmp rdi, -2000
    jge .Lelse_tr_is_ocean_58
    mov rax, 1
    jmp .Lret_tr_is_ocean_57
.Lelse_tr_is_ocean_58:
    mov rax, rsi
    push rax
    mov rax, r8
    sub rax, 8
    mov rcx, rax
    pop rax
    cmp rax, rcx
    jge .Lelse_tr_is_ocean_59
    mov rax, 1
    jmp .Lret_tr_is_ocean_57
.Lelse_tr_is_ocean_59:
    xor eax, eax
.Lret_tr_is_ocean_57:
    ret

    .globl tr_is_beach
    .type tr_is_beach, @function
tr_is_beach:
    mov r8, rdx
    cmp rdi, -2000
    jge .Lelse_tr_is_beach_61
    xor eax, eax
    jmp .Lret_tr_is_beach_60
.Lelse_tr_is_beach_61:
    mov rax, rsi
    push rax
    mov rax, r8
    sub rax, 4
    mov rcx, rax
    pop rax
    cmp rax, rcx
    jl .Lelse_tr_is_beach_62
    mov rax, rsi
    push rax
    mov rax, r8
    add rax, 2
    mov rcx, rax
    pop rax
    cmp rax, rcx
    jg .Lelse_tr_is_beach_62
    mov rax, 1
    jmp .Lret_tr_is_beach_60
.Lelse_tr_is_beach_62:
    xor eax, eax
.Lret_tr_is_beach_60:
    ret

    .globl tr_is_river
    .type tr_is_river, @function
tr_is_river:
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
    mov rax, 4
    push rax
    mov rax, r13
    push rax
    mov rax, r12
    push rax
    mov rdi, rbx
    add rdi, 733
    pop rsi
    pop rdx
    pop rcx
    call tr_fbm2
    mov rdi, rax
    call tr_abs
    mov r15, rax
    mov rax, r14
    push rax
    mov rax, qword ptr [rbp - 48]
    add rax, 2
    mov rcx, rax
    pop rax
    cmp rax, rcx
    jg .Lelse_tr_is_river_64
    cmp r15, 60
    jge .Lelse_tr_is_river_64
    mov rax, 1
    jmp .Lret_tr_is_river_63
.Lelse_tr_is_river_64:
    xor eax, eax
.Lret_tr_is_river_63:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl tr_is_mountain
    .type tr_is_mountain, @function
tr_is_mountain:
    mov rax, rdi
    push rax
    mov rax, rsi
    add rax, 70
    mov rcx, rax
    pop rax
    cmp rax, rcx
    jle .Lelse_tr_is_mountain_66
    mov rax, 1
    jmp .Lret_tr_is_mountain_65
.Lelse_tr_is_mountain_66:
    xor eax, eax
.Lret_tr_is_mountain_65:
    ret

    .globl tr_surface_block
    .type tr_surface_block, @function
tr_surface_block:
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
    cmp r12, r13
    jle .Lelse_tr_surface_block_68
    xor eax, eax
    jmp .Lret_tr_surface_block_67
.Lelse_tr_surface_block_68:
    cmp r12, r13
    jne .Lelse_tr_surface_block_69
    xor edi, edi
    mov rsi, r13
    mov rdx, r14
    call tr_is_ocean
    cmp rax, 0
    je .Lelse_tr_surface_block_70
    mov rax, 4
    jmp .Lret_tr_surface_block_67
.Lelse_tr_surface_block_70:
    xor edi, edi
    mov rsi, r13
    mov rdx, r14
    call tr_is_beach
    cmp rax, 0
    je .Lelse_tr_surface_block_71
    mov rax, 4
    jmp .Lret_tr_surface_block_67
.Lelse_tr_surface_block_71:
    cmp rbx, 1
    jne .Lelse_tr_surface_block_72
    mov rax, 4
    jmp .Lret_tr_surface_block_67
.Lelse_tr_surface_block_72:
    cmp rbx, 5
    jne .Lelse_tr_surface_block_73
    mov rax, 97
    jmp .Lret_tr_surface_block_67
.Lelse_tr_surface_block_73:
    cmp r15, 0
    je .Lelse_tr_surface_block_74
    mov rax, 97
    jmp .Lret_tr_surface_block_67
.Lelse_tr_surface_block_74:
    lea rax, [rbx - 10]
    cmp rax, 26
    jae .Lswout_tr_surface_block_75
    lea rdx, [rip + .Ltbl_tr_surface_block_0]
    movzx eax, byte ptr [rdx + rax]
    jmp .Lret_tr_surface_block_67
.Lswout_tr_surface_block_75:
    mov rax, 6
    jmp .Lret_tr_surface_block_67
.Lelse_tr_surface_block_69:
    mov rax, r13
    sub rax, r12
    mov qword ptr [rbp - 48], rax
    cmp qword ptr [rbp - 48], 3
    jg .Lelse_tr_surface_block_76
    cmp rbx, 1
    jne .Lelse_tr_surface_block_77
    mov rax, 4
    jmp .Lret_tr_surface_block_67
.Lelse_tr_surface_block_77:
    cmp rbx, 5
    jne .Lelse_tr_surface_block_78
    mov rax, 97
    jmp .Lret_tr_surface_block_67
.Lelse_tr_surface_block_78:
    cmp r15, 0
    je .Lelse_tr_surface_block_79
    mov rax, 90
    jmp .Lret_tr_surface_block_67
.Lelse_tr_surface_block_79:
    cmp rbx, 29
    je .Lortrue_tr_surface_block_81
    cmp rbx, 30
    jne .Lelse_tr_surface_block_80
.Lortrue_tr_surface_block_81:
    mov rax, 95
    jmp .Lret_tr_surface_block_67
.Lelse_tr_surface_block_80:
    mov rax, 1
    jmp .Lret_tr_surface_block_67
.Lelse_tr_surface_block_76:
    cmp r12, 0
    jge .Lelse_tr_surface_block_82
    mov rax, 96
    jmp .Lret_tr_surface_block_67
.Lelse_tr_surface_block_82:
    mov rax, 2
.Lret_tr_surface_block_67:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl tr_rock_layer
    .type tr_rock_layer, @function
tr_rock_layer:
    cmp rdi, 0
    jge .Lelse_tr_rock_layer_84
    mov rax, 96
    jmp .Lret_tr_rock_layer_83
.Lelse_tr_rock_layer_84:
    mov rax, rdi
    push rax
    mov rax, rsi
    sub rax, 8
    mov rcx, rax
    pop rax
    cmp rax, rcx
    jge .Lelse_tr_rock_layer_85
    mov rax, 94
    jmp .Lret_tr_rock_layer_83
.Lelse_tr_rock_layer_85:
    mov rax, 2
.Lret_tr_rock_layer_83:
    ret

    .globl tr_ore_min_y
    .type tr_ore_min_y, @function
tr_ore_min_y:
    cmp rdi, 10
    jae .Lout_tr_ore_min_y
    lea rdx, [rip + .Ltbl_tr_ore_min_y]
    movsx rax, byte ptr [rdx + rdi]
    ret
.Lout_tr_ore_min_y:
    mov rax, -64
    ret

    .globl tr_ore_max_y
    .type tr_ore_max_y, @function
tr_ore_max_y:
    cmp rdi, 10
    jae .Lout_tr_ore_max_y
    lea rdx, [rip + .Ltbl_tr_ore_max_y]
    movzx eax, word ptr [rdx + rdi*2]
    ret
.Lout_tr_ore_max_y:
    mov rax, 64
    ret

    .globl tr_ore_vein_size
    .type tr_ore_vein_size, @function
tr_ore_vein_size:
    cmp rdi, 10
    jae .Lout_tr_ore_vein_size
    lea rdx, [rip + .Ltbl_tr_ore_vein_size]
    movzx eax, byte ptr [rdx + rdi]
    ret
.Lout_tr_ore_vein_size:
    mov rax, 1
    ret

    .globl tr_ore_tries
    .type tr_ore_tries, @function
tr_ore_tries:
    cmp rdi, 10
    jae .Lout_tr_ore_tries
    lea rdx, [rip + .Ltbl_tr_ore_tries]
    movzx eax, byte ptr [rdx + rdi]
    ret
.Lout_tr_ore_tries:
    mov rax, 1
    ret

    .globl tr_ore_discard_chance
    .type tr_ore_discard_chance, @function
tr_ore_discard_chance:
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
    mov rdi, rbx
    call tr_ore_min_y
    mov r14, rax
    mov rdi, rbx
    call tr_ore_max_y
    mov r15, rax
    cmp r12, r14
    jl .Lortrue_tr_ore_discard_chance_92
    cmp r12, r15
    jle .Lelse_tr_ore_discard_chance_91
.Lortrue_tr_ore_discard_chance_92:
    mov rax, 1000
    jmp .Lret_tr_ore_discard_chance_90
.Lelse_tr_ore_discard_chance_91:
    cmp rbx, 2
    jne .Lelse_tr_ore_discard_chance_93
    mov r13, r12
    cmp r13, 112
    jle .Lelse_tr_ore_discard_chance_94
    mov rax, 1000
    jmp .Lret_tr_ore_discard_chance_90
.Lelse_tr_ore_discard_chance_94:
    xor eax, eax
    jmp .Lret_tr_ore_discard_chance_90
.Lelse_tr_ore_discard_chance_93:
    cmp rbx, 1
    jne .Lelse_tr_ore_discard_chance_95
    mov rax, r12
    imul rax, rax, 1000
    mov r10, 32
    cqo
    idiv r10
    jmp .Lret_tr_ore_discard_chance_90
.Lelse_tr_ore_discard_chance_95:
    xor eax, eax
.Lret_tr_ore_discard_chance_90:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl tr_ore_valid_y
    .type tr_ore_valid_y, @function
tr_ore_valid_y:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov rax, r12
    push rax
    mov rdi, rbx
    sub rsp, 8
    call tr_ore_min_y
    add rsp, 8
    mov rcx, rax
    pop rax
    cmp rax, rcx
    jge .Lelse_tr_ore_valid_y_97
    xor eax, eax
    jmp .Lret_tr_ore_valid_y_96
.Lelse_tr_ore_valid_y_97:
    mov rax, r12
    push rax
    mov rdi, rbx
    sub rsp, 8
    call tr_ore_max_y
    add rsp, 8
    mov rcx, rax
    pop rax
    cmp rax, rcx
    jle .Lelse_tr_ore_valid_y_98
    xor eax, eax
    jmp .Lret_tr_ore_valid_y_96
.Lelse_tr_ore_valid_y_98:
    mov rax, 1
.Lret_tr_ore_valid_y_96:
    add rsp, 8
    pop r12
    pop rbx
    ret

    .globl tr_cave_density
    .type tr_cave_density, @function
tr_cave_density:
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
    mov r12, rdx
    mov qword ptr [rbp - 56], rcx
    mov qword ptr [rbp - 64], r8
    mov rax, 4
    push rax
    mov rax, qword ptr [rbp - 56]
    push rax
    mov rax, r12
    imul rax, rax, 2
    push rax
    mov rax, qword ptr [rbp - 48]
    push rax
    mov rdi, rbx
    add rdi, 911
    pop rsi
    pop rdx
    pop rcx
    pop r8
    call tr_fbm3
    mov r13, rax
    mov r15, r12
    sub r15, qword ptr [rbp - 64]
    xor r14d, r14d
    cmp r15, -40
    jge .Lelse_tr_cave_density_100
    mov r14, 250
.Lelse_tr_cave_density_100:
    cmp r12, -50
    jge .Lelse_tr_cave_density_101
    add r14, 200
.Lelse_tr_cave_density_101:
    cmp r12, -60
    jge .Lelse_tr_cave_density_102
    sub r14, 400
.Lelse_tr_cave_density_102:
    mov rax, r13
    add rax, r14
.Lret_tr_cave_density_99:
    add rsp, 24
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl tr_is_cave
    .type tr_is_cave, @function
tr_is_cave:
    mov r8, rdx
    cmp rsi, r8
    jg .Lelse_tr_is_cave_104
    xor eax, eax
    jmp .Lret_tr_is_cave_103
.Lelse_tr_is_cave_104:
    cmp rdi, 350
    jle .Lelse_tr_is_cave_105
    mov rax, 1
    jmp .Lret_tr_is_cave_103
.Lelse_tr_is_cave_105:
    xor eax, eax
.Lret_tr_is_cave_103:
    ret

    .globl tr_aquifer_level
    .type tr_aquifer_level, @function
tr_aquifer_level:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov r14, rcx
    mov rax, 48
    push rax
    mov rax, r13
    push rax
    mov rax, r12
    push rax
    mov rdi, rbx
    add rdi, 1313
    pop rsi
    pop rdx
    pop rcx
    call tr_val_noise2
    mov r15, rax
    cmp r15, -200
    jge .Lelse_tr_aquifer_level_107
    mov rax, -54
    jmp .Lret_tr_aquifer_level_106
.Lelse_tr_aquifer_level_107:
    mov rax, r14
    sub rax, 8
    mov rcx, rax
    mov r10, r15
    mov rax, r10
    mov r11, 100
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add rax, r10
.Lret_tr_aquifer_level_106:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl tr_slope
    .type tr_slope, @function
tr_slope:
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
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    call tr_weirdness
    push rax
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    sub rsp, 8
    call tr_peaks
    add rsp, 8
    push rax
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    call tr_erosion
    push rax
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    sub rsp, 8
    call tr_continental
    add rsp, 8
    mov rdi, rax
    pop rsi
    pop rdx
    pop rcx
    call tr_base_height
    mov r14, rax
    mov rax, r13
    push rax
    mov rax, r12
    add rax, 1
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    call tr_weirdness
    push rax
    mov rax, r13
    push rax
    mov rax, r12
    add rax, 1
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    sub rsp, 8
    call tr_peaks
    add rsp, 8
    push rax
    mov rax, r13
    push rax
    mov rax, r12
    add rax, 1
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    call tr_erosion
    push rax
    mov rax, r13
    push rax
    mov rax, r12
    add rax, 1
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    sub rsp, 8
    call tr_continental
    add rsp, 8
    mov rdi, rax
    pop rsi
    pop rdx
    pop rcx
    call tr_base_height
    mov r15, rax
    mov rax, r13
    add rax, 1
    push rax
    mov rax, r12
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    call tr_weirdness
    push rax
    mov rax, r13
    add rax, 1
    push rax
    mov rax, r12
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    sub rsp, 8
    call tr_peaks
    add rsp, 8
    push rax
    mov rax, r13
    add rax, 1
    push rax
    mov rax, r12
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    call tr_erosion
    push rax
    mov rax, r13
    add rax, 1
    push rax
    mov rax, r12
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    sub rsp, 8
    call tr_continental
    add rsp, 8
    mov rdi, rax
    pop rsi
    pop rdx
    pop rcx
    call tr_base_height
    mov qword ptr [rbp - 48], rax
    mov rdi, r15
    sub rdi, r14
    call tr_abs
    push rax
    mov rdi, qword ptr [rbp - 48]
    sub rdi, r14
    sub rsp, 8
    call tr_abs
    add rsp, 8
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r14, rax
    mov rax, r14
.Lret_tr_slope_108:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl tr_slope_penalty
    .type tr_slope_penalty, @function
tr_slope_penalty:
    cmp rdi, 1
    jg .Lelse_tr_slope_penalty_110
    xor eax, eax
    jmp .Lret_tr_slope_penalty_109
.Lelse_tr_slope_penalty_110:
    cmp rdi, 3
    jg .Lelse_tr_slope_penalty_111
    mov rax, 100
    jmp .Lret_tr_slope_penalty_109
.Lelse_tr_slope_penalty_111:
    cmp rdi, 6
    jg .Lelse_tr_slope_penalty_112
    mov rax, 300
    jmp .Lret_tr_slope_penalty_109
.Lelse_tr_slope_penalty_112:
    mov rax, 600
.Lret_tr_slope_penalty_109:
    ret

    .globl tr_height_at
    .type tr_height_at, @function
tr_height_at:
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
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    call tr_continental
    mov r14, rax
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    call tr_erosion
    mov r15, rax
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    call tr_peaks
    mov qword ptr [rbp - 48], rax
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    call tr_weirdness
    mov qword ptr [rbp - 56], rax
    mov rdi, r14
    mov rsi, r15
    mov rdx, qword ptr [rbp - 48]
    mov rcx, qword ptr [rbp - 56]
    call tr_base_height
    mov qword ptr [rbp - 64], rax
    mov rax, qword ptr [rbp - 64]
.Lret_tr_height_at_113:
    add rsp, 40
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl tr_dirt_depth
    .type tr_dirt_depth, @function
tr_dirt_depth:
    lea rax, [rdi - 1]
    cmp rax, 35
    jae .Lout_tr_dirt_depth
    lea rdx, [rip + .Ltbl_tr_dirt_depth]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_tr_dirt_depth:
    mov rax, 3
    ret

    .globl tr_tree_density
    .type tr_tree_density, @function
tr_tree_density:
    lea rax, [rdi - 1]
    cmp rax, 30
    jae .Lout_tr_tree_density
    lea rdx, [rip + .Ltbl_tr_tree_density]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_tr_tree_density:
    mov rax, 2
    ret

    .globl tr_grass_patch
    .type tr_grass_patch, @function
tr_grass_patch:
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
    mov rdi, r12
    call tr_tree_density
    mov r14, rax
    cmp r14, 0
    jg .Lelse_tr_grass_patch_117
    xor eax, eax
    jmp .Lret_tr_grass_patch_116
.Lelse_tr_grass_patch_117:
    mov rax, qword ptr [rbp - 48]
    push rax
    mov rax, r13
    push rax
    mov rdi, rbx
    add rdi, 1701
    pop rsi
    pop rdx
    call tr_hash2
    mov rcx, 1000
    cqo
    idiv rcx
    mov rax, rdx
    mov r15, rax
    mov rax, r15
    push rax
    mov rax, r14
    imul rax, rax, 5
    mov rcx, rax
    pop rax
    cmp rax, rcx
    jge .Lelse_tr_grass_patch_118
    mov rax, 1
    jmp .Lret_tr_grass_patch_116
.Lelse_tr_grass_patch_118:
    xor eax, eax
.Lret_tr_grass_patch_116:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl tr_can_snow
    .type tr_can_snow, @function
tr_can_snow:
    mov r8, rdx
    cmp rdi, 110
    jle .Lelse_tr_can_snow_120
    mov rax, 1
    jmp .Lret_tr_can_snow_119
.Lelse_tr_can_snow_120:
    cmp rsi, 150
    jge .Lelse_tr_can_snow_121
    mov rax, 1
    jmp .Lret_tr_can_snow_119
.Lelse_tr_can_snow_121:
    mov rax, rdi
    push rax
    mov rax, r8
    add rax, 40
    mov rcx, rax
    pop rax
    cmp rax, rcx
    jle .Lelse_tr_can_snow_122
    cmp rsi, 500
    jge .Lelse_tr_can_snow_122
    mov rax, 1
    jmp .Lret_tr_can_snow_119
.Lelse_tr_can_snow_122:
    xor eax, eax
.Lret_tr_can_snow_119:
    ret

    .globl tr_spawn_offset
    .type tr_spawn_offset, @function
tr_spawn_offset:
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
    cmp r13, 0
    jne .Lelse_tr_spawn_offset_124
    xor eax, eax
    jmp .Lret_tr_spawn_offset_123
.Lelse_tr_spawn_offset_124:
    mov rax, r12
    imul rax, rax, 17
    push rax
    mov rax, r12
    push rax
    mov rdi, rbx
    add rdi, 2001
    add rdi, r12
    pop rsi
    pop rdx
    call tr_hash2
    mov rcx, 2000
    cqo
    idiv rcx
    mov rax, rdx
    sub rax, 1000
    mov r14, rax
    mov rax, r12
    push rax
    mov rax, r12
    imul rax, rax, 31
    push rax
    mov rdi, rbx
    add rdi, 3001
    add rdi, r12
    pop rsi
    pop rdx
    call tr_hash2
    mov rcx, 2000
    cqo
    idiv rcx
    mov rax, rdx
    sub rax, 1000
    mov qword ptr [rbp - 48], rax
    mov rax, 500
    push rax
    mov rax, 7
    push rax
    mov rax, r12
    push rax
    mov rdi, rbx
    add rdi, 4001
    pop rsi
    pop rdx
    sub rsp, 8
    call tr_hash2
    add rsp, 8
    mov rcx, 1000
    cqo
    idiv rcx
    mov rax, rdx
    mov rcx, rax
    pop rax
    add rax, rcx
    mov r15, rax
    mov rax, r13
    push rax
    mov rax, r14
    imul rax, r15
    mov r10, 1000
    cqo
    idiv r10
    mov rcx, rax
    pop rax
    mov dword ptr [rax], ecx
    mov rax, r13
    add rax, 4
    push rax
    mov rax, qword ptr [rbp - 48]
    imul rax, r15
    mov r10, 1000
    cqo
    idiv r10
    mov rcx, rax
    pop rax
    mov dword ptr [rax], ecx
    mov rax, 1
.Lret_tr_spawn_offset_123:
    add rsp, 24
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl tr_find_spawn
    .type tr_find_spawn, @function
tr_find_spawn:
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
    mov qword ptr [rbp - 48], rdx
    mov r13, rcx
    cmp r13, 0
    jne .Lelse_tr_find_spawn_126
    xor eax, eax
    jmp .Lret_tr_find_spawn_125
.Lelse_tr_find_spawn_126:
    cmp r12, 1
    jge .Lelse_tr_find_spawn_127
    mov r12, 1
.Lelse_tr_find_spawn_127:
    cmp qword ptr [rbp - 48], 1
    jge .Lelse_tr_find_spawn_128
    mov rax, 1
    mov qword ptr [rbp - 48], rax
.Lelse_tr_find_spawn_128:
    xor r14d, r14d
.Lwhile_tr_find_spawn_129:
    cmp r14, qword ptr [rbp - 48]
    jge .Lendwhile_tr_find_spawn_130
    mov rax, 3
    push rax
    mov rax, r14
    push rax
    mov rdi, rbx
    add rdi, 5001
    pop rsi
    pop rdx
    call tr_hash2
    push rax
    mov rax, r12
    imul rax, rax, 2
    add rax, 1
    mov rcx, rax
    pop rax
    cqo
    idiv rcx
    mov rax, rdx
    sub rax, r12
    mov r15, rax
    mov rax, 11
    push rax
    mov rax, r14
    imul rax, rax, 7
    push rax
    mov rdi, rbx
    add rdi, 5009
    pop rsi
    pop rdx
    call tr_hash2
    push rax
    mov rax, r12
    imul rax, rax, 2
    add rax, 1
    mov rcx, rax
    pop rax
    cqo
    idiv rcx
    mov rax, rdx
    sub rax, r12
    mov qword ptr [rbp - 56], rax
    mov rdi, rbx
    mov rsi, r15
    mov rdx, qword ptr [rbp - 56]
    call tr_height_at
    mov qword ptr [rbp - 64], rax
    cmp qword ptr [rbp - 64], 67
    jl .Lelse_tr_find_spawn_131
    cmp qword ptr [rbp - 64], 107
    jg .Lelse_tr_find_spawn_131
    mov rdi, rbx
    mov rsi, r15
    mov rdx, qword ptr [rbp - 56]
    call tr_slope
    cmp rax, 3
    jg .Lelse_tr_find_spawn_132
    mov rax, r13
    push rax
    mov rax, r15
    mov rcx, rax
    pop rax
    mov dword ptr [rax], ecx
    mov rax, r13
    add rax, 4
    push rax
    mov rax, qword ptr [rbp - 64]
    add rax, 1
    mov rcx, rax
    pop rax
    mov dword ptr [rax], ecx
    mov rax, r13
    add rax, 8
    push rax
    mov rax, qword ptr [rbp - 56]
    mov rcx, rax
    pop rax
    mov dword ptr [rax], ecx
    mov rax, 1
    jmp .Lret_tr_find_spawn_125
.Lelse_tr_find_spawn_132:
.Lelse_tr_find_spawn_131:
    add r14, 1
    jmp .Lwhile_tr_find_spawn_129
.Lendwhile_tr_find_spawn_130:
    xor eax, eax
.Lret_tr_find_spawn_125:
    add rsp, 40
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl tr_biome_layers
    .type tr_biome_layers, @function
tr_biome_layers:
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
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    call tr_continental
    mov r14, rax
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    call tr_erosion
    mov qword ptr [rbp - 48], rax
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    call tr_height_at
    mov r15, rax
    mov rdi, r14
    mov rsi, r15
    mov rdx, 63
    call tr_is_ocean
    cmp rax, 0
    je .Lelse_tr_biome_layers_134
    xor eax, eax
    jmp .Lret_tr_biome_layers_133
.Lelse_tr_biome_layers_134:
    mov rdi, r14
    mov rsi, r15
    mov rdx, 63
    call tr_is_beach
    cmp rax, 0
    je .Lelse_tr_biome_layers_135
    mov rax, 3
    jmp .Lret_tr_biome_layers_133
.Lelse_tr_biome_layers_135:
    mov rdi, r15
    mov rsi, 63
    call tr_is_mountain
    cmp rax, 0
    je .Lelse_tr_biome_layers_136
    mov rax, 2
    jmp .Lret_tr_biome_layers_133
.Lelse_tr_biome_layers_136:
    cmp r14, 2500
    jle .Lelse_tr_biome_layers_137
    mov rax, 1
    jmp .Lret_tr_biome_layers_133
.Lelse_tr_biome_layers_137:
    mov rax, 4
.Lret_tr_biome_layers_133:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

.section .rodata

.Ltbl_tr_surface_block_0:
    .byte 94, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 95, 95, 6, 6, 6, 6, 94
.Ltbl_tr_ore_min_y:
    .byte -64, -64, -64, -16, -64, 0, 0, 0, -64, 0
.Ltbl_tr_ore_max_y:
    .word 72, 16, 112, 480, 64, 64, 16, 128, 32, 0
.Ltbl_tr_ore_vein_size:
    .byte 9, 4, 8, 4, 9, 4, 12, 9, 8, 1
.Ltbl_tr_ore_tries:
    .byte 20, 10, 20, 2, 10, 2, 20, 20, 5, 1
.Ltbl_tr_dirt_depth:
    .byte 1, 3, 3, 3, 0, 3, 3, 3, 3, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0, 0, 3, 3
    .byte 3, 3, 0
.Ltbl_tr_tree_density:
    .byte 0, 2, 2, 6, 10, 2, 2, 2, 2, 2, 2, 2, 2, 8, 2, 9, 0, 2, 2, 2, 7, 2, 2, 2, 2, 2, 2, 2, 9, 9

.section .note.GNU-stack,"",@progbits
