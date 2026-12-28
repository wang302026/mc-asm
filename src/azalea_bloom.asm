.intel_syntax noprefix

# azalea_bloom — 杜鹃花丛 blooming 0/1 / timer 0..40
# 内存 16B: +0 blooming 0..1; +4 timer 0..40; rest reserved
# wire 24B: magic 0x31425a41, +4.. fields; rest 0
.set AZB_SIZE, 16
.set AZB_WIRE, 24
.set AZB_MAGIC, 0x31425a41
.set AZB_BLOOMING, 0
.set AZB_BLOOMING_MAX, 1
.set AZB_TIMER, 4
.set AZB_TIMER_MAX, 40

.section .text

.global azalea_bloom_create
.type azalea_bloom_create, @function
azalea_bloom_create:
    sub     rsp, 8
    mov     edi, AZB_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LAZB_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LAZB_cr_ret:
    add     rsp, 8
    ret

.global azalea_bloom_get_blooming
.type azalea_bloom_get_blooming, @function
azalea_bloom_get_blooming:
    test    rdi, rdi
    jz      .LAZB_g_blooming_bad
    mov     eax, dword ptr [rdi + AZB_BLOOMING]
    ret
.LAZB_g_blooming_bad:
    mov     eax, -1
    ret

.global azalea_bloom_get_timer
.type azalea_bloom_get_timer, @function
azalea_bloom_get_timer:
    test    rdi, rdi
    jz      .LAZB_g_timer_bad
    mov     eax, dword ptr [rdi + AZB_TIMER]
    ret
.LAZB_g_timer_bad:
    mov     eax, -1
    ret


.global azalea_bloom_start
.type azalea_bloom_start, @function
azalea_bloom_start:
    xor     eax, eax
    test    rdi, rdi
    jz      .LAZB_st_ret
    cmp     dword ptr [rdi + AZB_BLOOMING], 0
    jne     .LAZB_st_ret
    mov     dword ptr [rdi + AZB_BLOOMING], 1
    mov     dword ptr [rdi + AZB_TIMER], 40
    mov     eax, 1
.LAZB_st_ret:
    ret

.global azalea_bloom_tick
.type azalea_bloom_tick, @function
azalea_bloom_tick:
    test    rdi, rdi
    jz      .LAZB_tk_null
    cmp     dword ptr [rdi + AZB_BLOOMING], 0
    je      .LAZB_tk_zero
    cmp     dword ptr [rdi + AZB_TIMER], 0
    je      .LAZB_tk_zero
    dec     dword ptr [rdi + AZB_TIMER]
    cmp     dword ptr [rdi + AZB_TIMER], 0
    jne     .LAZB_tk_zero
    mov     dword ptr [rdi + AZB_BLOOMING], 0
    mov     eax, 1
    ret
.LAZB_tk_zero:
    xor     eax, eax
    ret
.LAZB_tk_null:
    mov     eax, -1
    ret

.global azalea_bloom_reset
.type azalea_bloom_reset, @function
azalea_bloom_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LAZB_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LAZB_rs_ret:
    ret

.global azalea_bloom_copy
.type azalea_bloom_copy, @function
azalea_bloom_copy:
    test    rdi, rdi
    jz      .LAZB_cp_bad
    test    rsi, rsi
    jz      .LAZB_cp_bad
    mov     edx, AZB_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LAZB_cp_bad:
    xor     eax, eax
    ret

.global azalea_bloom_equals
.type azalea_bloom_equals, @function
azalea_bloom_equals:
    cmp     rdi, rsi
    je      .LAZB_eq_yes
    test    rdi, rdi
    jz      .LAZB_eq_no
    test    rsi, rsi
    jz      .LAZB_eq_no
    mov     eax, dword ptr [rdi + AZB_BLOOMING]
    cmp     eax, dword ptr [rsi + AZB_BLOOMING]
    jne     .LAZB_eq_no
    mov     eax, dword ptr [rdi + AZB_TIMER]
    cmp     eax, dword ptr [rsi + AZB_TIMER]
    jne     .LAZB_eq_no
.LAZB_eq_yes:
    mov     eax, 1
    ret
.LAZB_eq_no:
    xor     eax, eax
    ret

.global azalea_bloom_clear
.type azalea_bloom_clear, @function
azalea_bloom_clear:
    test    rdi, rdi
    jz      .LAZB_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LAZB_cc_ret:
    ret

.global azalea_bloom_serialize
.type azalea_bloom_serialize, @function
azalea_bloom_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LAZB_ser_ret
    test    rsi, rsi
    jz      .LAZB_ser_ret
    cmp     edx, AZB_WIRE
    jl      .LAZB_ser_ret
    mov     ecx, dword ptr [rdi + AZB_BLOOMING]
    cmp     ecx, AZB_BLOOMING_MAX
    ja      .LAZB_ser_ret
    mov     ecx, dword ptr [rdi + AZB_TIMER]
    cmp     ecx, AZB_TIMER_MAX
    ja      .LAZB_ser_ret
    cmp     dword ptr [rdi + AZB_BLOOMING], 0
    jne     .LAZB_ser_done
    cmp     dword ptr [rdi + AZB_TIMER], 0
    jne     .LAZB_ser_ret
.LAZB_ser_done:
    mov     dword ptr [rsi + 0], AZB_MAGIC
    mov     ecx, dword ptr [rdi + AZB_BLOOMING]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + AZB_TIMER]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, AZB_WIRE
.LAZB_ser_ret:
    ret

.global azalea_bloom_deserialize
.type azalea_bloom_deserialize, @function
azalea_bloom_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LAZB_de_ret
    cmp     esi, AZB_WIRE
    jl      .LAZB_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], AZB_MAGIC
    jne     .LAZB_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, AZB_BLOOMING_MAX
    ja      .LAZB_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, AZB_TIMER_MAX
    ja      .LAZB_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LAZB_de_val_ok
    test    r13, r13
    jnz     .LAZB_de_no
.LAZB_de_val_ok:
    call    azalea_bloom_create
    test    rax, rax
    jz      .LAZB_de_ret
    mov     dword ptr [rax + AZB_BLOOMING], r12d
    mov     dword ptr [rax + AZB_TIMER], r13d
    jmp     .LAZB_de_ret
.LAZB_de_no:
    xor     eax, eax
.LAZB_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
