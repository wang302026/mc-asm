.intel_syntax noprefix

# zombie_villager_cure — 僵尸村民治愈 curing 0/1 / progress 0..2400
# 内存 16B: +0 curing 0..1; +4 progress 0..2400; rest reserved
# wire 24B: magic 0x3143565a, +4.. fields; rest 0
.set ZVC_SIZE, 16
.set ZVC_WIRE, 24
.set ZVC_MAGIC, 0x3143565a
.set ZVC_CURING, 0
.set ZVC_CURING_MAX, 1
.set ZVC_PROGRESS, 4
.set ZVC_PROGRESS_MAX, 2400

.section .text

.global zombie_villager_cure_create
.type zombie_villager_cure_create, @function
zombie_villager_cure_create:
    sub     rsp, 8
    mov     edi, ZVC_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LZVC_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LZVC_cr_ret:
    add     rsp, 8
    ret

.global zombie_villager_cure_get_curing
.type zombie_villager_cure_get_curing, @function
zombie_villager_cure_get_curing:
    test    rdi, rdi
    jz      .LZVC_g_curing_bad
    mov     eax, dword ptr [rdi + ZVC_CURING]
    ret
.LZVC_g_curing_bad:
    mov     eax, -1
    ret

.global zombie_villager_cure_get_progress
.type zombie_villager_cure_get_progress, @function
zombie_villager_cure_get_progress:
    test    rdi, rdi
    jz      .LZVC_g_progress_bad
    mov     eax, dword ptr [rdi + ZVC_PROGRESS]
    ret
.LZVC_g_progress_bad:
    mov     eax, -1
    ret


.global zombie_villager_cure_is_cured
.type zombie_villager_cure_is_cured, @function
zombie_villager_cure_is_cured:
    xor     eax, eax
    test    rdi, rdi
    jz      .LZVC_ic_ret
    cmp     dword ptr [rdi + ZVC_PROGRESS], 2400
    jb      .LZVC_ic_ret
    mov     eax, 1
.LZVC_ic_ret:
    ret

.global zombie_villager_cure_start
.type zombie_villager_cure_start, @function
zombie_villager_cure_start:
    xor     eax, eax
    test    rdi, rdi
    jz      .LZVC_st_ret
    cmp     dword ptr [rdi + ZVC_CURING], 0
    jne     .LZVC_st_ret
    cmp     dword ptr [rdi + ZVC_PROGRESS], 2400
    jae     .LZVC_st_ret
    mov     dword ptr [rdi + ZVC_CURING], 1
    mov     eax, 1
.LZVC_st_ret:
    ret

.global zombie_villager_cure_tick
.type zombie_villager_cure_tick, @function
zombie_villager_cure_tick:
    test    rdi, rdi
    jz      .LZVC_tk_null
    cmp     dword ptr [rdi + ZVC_CURING], 0
    je      .LZVC_tk_zero
    mov     eax, dword ptr [rdi + ZVC_PROGRESS]
    inc     eax
    mov     dword ptr [rdi + ZVC_PROGRESS], eax
    cmp     eax, 2400
    jb      .LZVC_tk_zero
    mov     dword ptr [rdi + ZVC_CURING], 0
    mov     eax, 1
    ret
.LZVC_tk_zero:
    xor     eax, eax
    ret
.LZVC_tk_null:
    mov     eax, -1
    ret

.global zombie_villager_cure_reset
.type zombie_villager_cure_reset, @function
zombie_villager_cure_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LZVC_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LZVC_rs_ret:
    ret

.global zombie_villager_cure_copy
.type zombie_villager_cure_copy, @function
zombie_villager_cure_copy:
    test    rdi, rdi
    jz      .LZVC_cp_bad
    test    rsi, rsi
    jz      .LZVC_cp_bad
    mov     edx, ZVC_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LZVC_cp_bad:
    xor     eax, eax
    ret

.global zombie_villager_cure_equals
.type zombie_villager_cure_equals, @function
zombie_villager_cure_equals:
    cmp     rdi, rsi
    je      .LZVC_eq_yes
    test    rdi, rdi
    jz      .LZVC_eq_no
    test    rsi, rsi
    jz      .LZVC_eq_no
    mov     eax, dword ptr [rdi + ZVC_CURING]
    cmp     eax, dword ptr [rsi + ZVC_CURING]
    jne     .LZVC_eq_no
    mov     eax, dword ptr [rdi + ZVC_PROGRESS]
    cmp     eax, dword ptr [rsi + ZVC_PROGRESS]
    jne     .LZVC_eq_no
.LZVC_eq_yes:
    mov     eax, 1
    ret
.LZVC_eq_no:
    xor     eax, eax
    ret

.global zombie_villager_cure_clear
.type zombie_villager_cure_clear, @function
zombie_villager_cure_clear:
    test    rdi, rdi
    jz      .LZVC_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LZVC_cc_ret:
    ret

.global zombie_villager_cure_serialize
.type zombie_villager_cure_serialize, @function
zombie_villager_cure_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LZVC_ser_ret
    test    rsi, rsi
    jz      .LZVC_ser_ret
    cmp     edx, ZVC_WIRE
    jl      .LZVC_ser_ret
    mov     ecx, dword ptr [rdi + ZVC_CURING]
    cmp     ecx, ZVC_CURING_MAX
    ja      .LZVC_ser_ret
    mov     ecx, dword ptr [rdi + ZVC_PROGRESS]
    cmp     ecx, ZVC_PROGRESS_MAX
    ja      .LZVC_ser_ret
    cmp     dword ptr [rdi + ZVC_CURING], 0
    je      .LZVC_ser_done
    cmp     dword ptr [rdi + ZVC_PROGRESS], 2400
    jae     .LZVC_ser_ret
.LZVC_ser_done:
    mov     dword ptr [rsi + 0], ZVC_MAGIC
    mov     ecx, dword ptr [rdi + ZVC_CURING]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + ZVC_PROGRESS]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, ZVC_WIRE
.LZVC_ser_ret:
    ret

.global zombie_villager_cure_deserialize
.type zombie_villager_cure_deserialize, @function
zombie_villager_cure_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LZVC_de_ret
    cmp     esi, ZVC_WIRE
    jl      .LZVC_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], ZVC_MAGIC
    jne     .LZVC_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, ZVC_CURING_MAX
    ja      .LZVC_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, ZVC_PROGRESS_MAX
    ja      .LZVC_de_no
    mov     r13, rcx
    test    r12, r12
    jz      .LZVC_de_val_ok
    cmp     r13, 2400
    jae     .LZVC_de_no
.LZVC_de_val_ok:
    call    zombie_villager_cure_create
    test    rax, rax
    jz      .LZVC_de_ret
    mov     dword ptr [rax + ZVC_CURING], r12d
    mov     dword ptr [rax + ZVC_PROGRESS], r13d
    jmp     .LZVC_de_ret
.LZVC_de_no:
    xor     eax, eax
.LZVC_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
