.intel_syntax noprefix

# hoglin_retreat — 疣猪兽退避计时 0..200 tick
# 内存 16B: +0 timer 0..200; rest reserved
# wire 24B: magic 0x314c4748, +4.. fields; rest 0
.set HGL_SIZE, 16
.set HGL_WIRE, 24
.set HGL_MAGIC, 0x314c4748
.set HGL_TIMER, 0
.set HGL_TIMER_MAX, 200

.section .text

.global hoglin_retreat_create
.type hoglin_retreat_create, @function
hoglin_retreat_create:
    sub     rsp, 8
    mov     edi, HGL_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LHGL_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LHGL_cr_ret:
    add     rsp, 8
    ret

.global hoglin_retreat_get_timer
.type hoglin_retreat_get_timer, @function
hoglin_retreat_get_timer:
    test    rdi, rdi
    jz      .LHGL_g_timer_bad
    mov     eax, dword ptr [rdi + HGL_TIMER]
    ret
.LHGL_g_timer_bad:
    mov     eax, -1
    ret


.global hoglin_retreat_can_attack
.type hoglin_retreat_can_attack, @function
hoglin_retreat_can_attack:
    xor     eax, eax
    test    rdi, rdi
    jz      .LHGL_ca_ret
    cmp     dword ptr [rdi + HGL_TIMER], 0
    jne     .LHGL_ca_ret
    mov     eax, 1
.LHGL_ca_ret:
    ret

.global hoglin_retreat_start
.type hoglin_retreat_start, @function
hoglin_retreat_start:
    xor     eax, eax
    test    rdi, rdi
    jz      .LHGL_st_ret
    cmp     dword ptr [rdi + HGL_TIMER], 0
    jne     .LHGL_st_ret
    mov     dword ptr [rdi + HGL_TIMER], 200
    mov     eax, 1
.LHGL_st_ret:
    ret

.global hoglin_retreat_tick
.type hoglin_retreat_tick, @function
hoglin_retreat_tick:
    test    rdi, rdi
    jz      .LHGL_tk_null
    mov     eax, dword ptr [rdi + HGL_TIMER]
    test    eax, eax
    jz      .LHGL_tk_zero
    dec     eax
    mov     dword ptr [rdi + HGL_TIMER], eax
    test    eax, eax
    jnz     .LHGL_tk_zero
    mov     eax, 1
    ret
.LHGL_tk_zero:
    xor     eax, eax
    ret
.LHGL_tk_null:
    mov     eax, -1
    ret

.global hoglin_retreat_reset
.type hoglin_retreat_reset, @function
hoglin_retreat_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LHGL_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LHGL_rs_ret:
    ret

.global hoglin_retreat_copy
.type hoglin_retreat_copy, @function
hoglin_retreat_copy:
    test    rdi, rdi
    jz      .LHGL_cp_bad
    test    rsi, rsi
    jz      .LHGL_cp_bad
    mov     edx, HGL_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LHGL_cp_bad:
    xor     eax, eax
    ret

.global hoglin_retreat_equals
.type hoglin_retreat_equals, @function
hoglin_retreat_equals:
    cmp     rdi, rsi
    je      .LHGL_eq_yes
    test    rdi, rdi
    jz      .LHGL_eq_no
    test    rsi, rsi
    jz      .LHGL_eq_no
    mov     eax, dword ptr [rdi + HGL_TIMER]
    cmp     eax, dword ptr [rsi + HGL_TIMER]
    jne     .LHGL_eq_no
.LHGL_eq_yes:
    mov     eax, 1
    ret
.LHGL_eq_no:
    xor     eax, eax
    ret

.global hoglin_retreat_clear
.type hoglin_retreat_clear, @function
hoglin_retreat_clear:
    test    rdi, rdi
    jz      .LHGL_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LHGL_cc_ret:
    ret

.global hoglin_retreat_serialize
.type hoglin_retreat_serialize, @function
hoglin_retreat_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LHGL_ser_ret
    test    rsi, rsi
    jz      .LHGL_ser_ret
    cmp     edx, HGL_WIRE
    jl      .LHGL_ser_ret
    mov     ecx, dword ptr [rdi + HGL_TIMER]
    cmp     ecx, HGL_TIMER_MAX
    ja      .LHGL_ser_ret
    mov     dword ptr [rsi + 0], HGL_MAGIC
    mov     ecx, dword ptr [rdi + HGL_TIMER]
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], 0
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, HGL_WIRE
.LHGL_ser_ret:
    ret

.global hoglin_retreat_deserialize
.type hoglin_retreat_deserialize, @function
hoglin_retreat_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LHGL_de_ret
    cmp     esi, HGL_WIRE
    jl      .LHGL_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], HGL_MAGIC
    jne     .LHGL_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, HGL_TIMER_MAX
    ja      .LHGL_de_no
    mov     r12, rcx
    call    hoglin_retreat_create
    test    rax, rax
    jz      .LHGL_de_ret
    mov     dword ptr [rax + HGL_TIMER], r12d
    jmp     .LHGL_de_ret
.LHGL_de_no:
    xor     eax, eax
.LHGL_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
