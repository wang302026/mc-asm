.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .bss
.align 16
.global frame_stats_buf
frame_stats_buf:
    .skip 544

.section .text

    .globl fs_reset
    .type fs_reset, @function
fs_reset:
    cmp rdi, 0
    jg .Lelse_fs_reset_2
    mov rdi, 64
.Lelse_fs_reset_2:
    cmp rdi, 64
    jle .Lelse_fs_reset_3
    mov rdi, 64
.Lelse_fs_reset_3:
    lea rsi, [rip + frame_stats_buf]
    mov rax, rsi
    push rax
    mov rax, rdi
    mov rcx, rax
    pop rax
    mov dword ptr [rax], ecx
    mov rax, rsi
    add rax, 4
    push rax
    xor eax, eax
    mov rcx, rax
    pop rax
    mov dword ptr [rax], ecx
    mov rax, rsi
    add rax, 8
    push rax
    xor eax, eax
    mov rcx, rax
    pop rax
    mov dword ptr [rax], ecx
    mov rax, rsi
    add rax, 12
    push rax
    xor eax, eax
    mov rcx, rax
    pop rax
    mov dword ptr [rax], ecx
    mov rax, rsi
    add rax, 16
    push rax
    xor eax, eax
    mov rcx, rax
    pop rax
    mov qword ptr [rax], rcx
    mov rax, rsi
    add rax, 24
    push rax
    xor eax, eax
    mov rcx, rax
    pop rax
    mov qword ptr [rax], rcx
    mov rax, rdi
.Lret_fs_reset_1:
    ret

    .globl fs_record
    .type fs_record, @function
fs_record:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi
    cmp rbx, 0
    jge .Lelse_fs_record_5
    mov rax, -1
    jmp .Lret_fs_record_4
.Lelse_fs_record_5:
    lea r12, [rip + frame_stats_buf]
    mov r13, r12
    mov r13d, dword ptr [r13]
    cmp r13, 0
    jne .Lelse_fs_record_6
    mov rdi, 64
    call fs_reset
.Lelse_fs_record_6:
    mov r13, r12
    mov r13d, dword ptr [r13]
    mov r14, r12
    add r14, 8
    mov r14d, dword ptr [r14]
    mov rax, r12
    add rax, 32
    mov r10, r14
    imul r10, r10, 8
    add rax, r10
    push rax
    mov rax, rbx
    mov rcx, rax
    pop rax
    mov qword ptr [rax], rcx
    add r14, 1
    cmp r14, r13
    jl .Lelse_fs_record_7
    xor r14d, r14d
.Lelse_fs_record_7:
    mov rax, r12
    add rax, 8
    push rax
    mov rax, r14
    mov rcx, rax
    pop rax
    mov dword ptr [rax], ecx
    mov r15, r12
    add r15, 4
    mov r15d, dword ptr [r15]
    cmp r15, r13
    jge .Lelse_fs_record_8
    mov rax, r12
    add rax, 4
    push rax
    mov rax, r15
    add rax, 1
    mov rcx, rax
    pop rax
    mov dword ptr [rax], ecx
.Lelse_fs_record_8:
    mov rax, r12
    add rax, 12
    push rax
    mov rax, r12
    add rax, 12
    mov eax, dword ptr [rax]
    add rax, 1
    mov rcx, rax
    pop rax
    mov dword ptr [rax], ecx
    mov rax, r12
    add rax, 16
    push rax
    mov rax, r12
    add rax, 16
    mov rax, qword ptr [rax]
    add rax, rbx
    mov rcx, rax
    pop rax
    mov qword ptr [rax], rcx
    mov rax, r12
    add rax, 24
    push rax
    mov rax, rbx
    mov rcx, rax
    pop rax
    mov qword ptr [rax], rcx
    mov rax, r12
    add rax, 12
    mov eax, dword ptr [rax]
.Lret_fs_record_4:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

    .globl fs_count
    .type fs_count, @function
fs_count:
    lea rdi, [rip + frame_stats_buf]
    mov rax, rdi
    add rax, 4
    mov eax, dword ptr [rax]
.Lret_fs_count_9:
    ret

    .globl fs_last
    .type fs_last, @function
fs_last:
    lea rdi, [rip + frame_stats_buf]
    mov rax, rdi
    add rax, 24
    mov rax, qword ptr [rax]
.Lret_fs_last_10:
    ret

    .globl fs_average
    .type fs_average, @function
fs_average:
    lea r9, [rip + frame_stats_buf]
    mov rsi, r9
    add rsi, 4
    mov esi, dword ptr [rsi]
    cmp rsi, 0
    jg .Lelse_fs_average_12
    xor eax, eax
    jmp .Lret_fs_average_11
.Lelse_fs_average_12:
    xor r8d, r8d
    xor edi, edi
.Lwhile_fs_average_13:
    cmp rdi, rsi
    jge .Lendwhile_fs_average_14
    mov rax, r8
    mov r10, r9
    add r10, 32
    mov r11, rdi
    imul r11, r11, 8
    add r10, r11
    mov r10, qword ptr [r10]
    add rax, r10
    mov r8, rax
    add rdi, 1
    jmp .Lwhile_fs_average_13
.Lendwhile_fs_average_14:
    mov rax, r8
    mov r10, rsi
    cqo
    idiv r10
.Lret_fs_average_11:
    ret

    .globl fs_max_sample
    .type fs_max_sample, @function
fs_max_sample:
    push rbx
    lea rsi, [rip + frame_stats_buf]
    mov r9, rsi
    add r9, 4
    mov r9d, dword ptr [r9]
    cmp r9, 0
    jg .Lelse_fs_max_sample_16
    xor eax, eax
    jmp .Lret_fs_max_sample_15
.Lelse_fs_max_sample_16:
    mov r8, rsi
    add r8, 32
    mov r8, qword ptr [r8]
    mov rdi, 1
.Lwhile_fs_max_sample_17:
    cmp rdi, r9
    jge .Lendwhile_fs_max_sample_18
    mov rbx, rsi
    add rbx, 32
    mov r10, rdi
    imul r10, r10, 8
    add rbx, r10
    mov rbx, qword ptr [rbx]
    cmp rbx, r8
    jle .Lelse_fs_max_sample_19
    mov r8, rbx
.Lelse_fs_max_sample_19:
    add rdi, 1
    jmp .Lwhile_fs_max_sample_17
.Lendwhile_fs_max_sample_18:
    mov rax, r8
.Lret_fs_max_sample_15:
    pop rbx
    ret

    .globl fs_min_sample
    .type fs_min_sample, @function
fs_min_sample:
    push rbx
    lea rsi, [rip + frame_stats_buf]
    mov r9, rsi
    add r9, 4
    mov r9d, dword ptr [r9]
    cmp r9, 0
    jg .Lelse_fs_min_sample_21
    xor eax, eax
    jmp .Lret_fs_min_sample_20
.Lelse_fs_min_sample_21:
    mov r8, rsi
    add r8, 32
    mov r8, qword ptr [r8]
    mov rdi, 1
.Lwhile_fs_min_sample_22:
    cmp rdi, r9
    jge .Lendwhile_fs_min_sample_23
    mov rbx, rsi
    add rbx, 32
    mov r10, rdi
    imul r10, r10, 8
    add rbx, r10
    mov rbx, qword ptr [rbx]
    cmp rbx, r8
    jge .Lelse_fs_min_sample_24
    mov r8, rbx
.Lelse_fs_min_sample_24:
    add rdi, 1
    jmp .Lwhile_fs_min_sample_22
.Lendwhile_fs_min_sample_23:
    mov rax, r8
.Lret_fs_min_sample_20:
    pop rbx
    ret

    .globl fs_fps_milli
    .type fs_fps_milli, @function
fs_fps_milli:
    push rbx
    call fs_average
    mov rbx, rax
    cmp rbx, 0
    jg .Lelse_fs_fps_milli_26
    xor eax, eax
    jmp .Lret_fs_fps_milli_25
.Lelse_fs_fps_milli_26:
    mov rax, 1000000000000
    mov r10, rbx
    cqo
    idiv r10
.Lret_fs_fps_milli_25:
    pop rbx
    ret

    .globl fs_total_frames
    .type fs_total_frames, @function
fs_total_frames:
    lea rdi, [rip + frame_stats_buf]
    mov rax, rdi
    add rax, 12
    mov eax, dword ptr [rax]
.Lret_fs_total_frames_27:
    ret

.section .note.GNU-stack,"",@progbits
