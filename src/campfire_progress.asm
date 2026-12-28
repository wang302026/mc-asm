.intel_syntax noprefix

# campfire_progress — 营火烹饪进度 0..30 / lit 0/1
# 内存 16B: +0 cook_time 0..30; +4 lit 0..1; rest reserved
# wire 24B: magic 0x31504643, +4.. fields; rest 0
.set CFP_SIZE, 16
.set CFP_WIRE, 24
.set CFP_MAGIC, 0x31504643
.set CFP_COOK_TIME, 0
.set CFP_COOK_TIME_MAX, 30
.set CFP_LIT, 4
.set CFP_LIT_MAX, 1

.section .text

.global campfire_progress_create
.type campfire_progress_create, @function
campfire_progress_create:
    sub     rsp, 8
    mov     edi, CFP_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LCFP_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
    mov     dword ptr [rax + 4], 1
.LCFP_cr_ret:
    add     rsp, 8
    ret

.global campfire_progress_get_cook_time
.type campfire_progress_get_cook_time, @function
campfire_progress_get_cook_time:
    test    rdi, rdi
    jz      .LCFP_g_cook_time_bad
    mov     eax, dword ptr [rdi + CFP_COOK_TIME]
    ret
.LCFP_g_cook_time_bad:
    mov     eax, -1
    ret

.global campfire_progress_get_lit
.type campfire_progress_get_lit, @function
campfire_progress_get_lit:
    test    rdi, rdi
    jz      .LCFP_g_lit_bad
    mov     eax, dword ptr [rdi + CFP_LIT]
    ret
.LCFP_g_lit_bad:
    mov     eax, -1
    ret


.global campfire_progress_tick
.type campfire_progress_tick, @function
campfire_progress_tick:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCFP_tk_ret
    cmp     dword ptr [rdi + CFP_LIT], 0
    je      .LCFP_tk_ret
    mov     ecx, dword ptr [rdi + CFP_COOK_TIME]
    cmp     ecx, 30
    jae     .LCFP_tk_ret
    inc     ecx
    mov     dword ptr [rdi + CFP_COOK_TIME], ecx
    cmp     ecx, 30
    jne     .LCFP_tk_ret
    mov     eax, 1
.LCFP_tk_ret:
    ret

.global campfire_progress_extinguish
.type campfire_progress_extinguish, @function
campfire_progress_extinguish:
    mov     eax, 1
    test    rdi, rdi
    jz      .LCFP_ex_ret
    mov     dword ptr [rdi + CFP_LIT], 0
    mov     dword ptr [rdi + CFP_COOK_TIME], 0
    ret
.LCFP_ex_ret:
    xor     eax, eax
    ret

.global campfire_progress_relight
.type campfire_progress_relight, @function
campfire_progress_relight:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCFP_rl_ret
    mov     dword ptr [rdi + CFP_LIT], 1
    mov     eax, 1
.LCFP_rl_ret:
    ret

.global campfire_progress_reset_cook
.type campfire_progress_reset_cook, @function
campfire_progress_reset_cook:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCFP_rc_ret
    mov     dword ptr [rdi + CFP_COOK_TIME], 0
    mov     eax, 1
.LCFP_rc_ret:
    ret

.global campfire_progress_reset
.type campfire_progress_reset, @function
campfire_progress_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCFP_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     dword ptr [rdi + 4], 1
    mov     eax, 1
.LCFP_rs_ret:
    ret

.global campfire_progress_copy
.type campfire_progress_copy, @function
campfire_progress_copy:
    test    rdi, rdi
    jz      .LCFP_cp_bad
    test    rsi, rsi
    jz      .LCFP_cp_bad
    mov     edx, CFP_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LCFP_cp_bad:
    xor     eax, eax
    ret

.global campfire_progress_equals
.type campfire_progress_equals, @function
campfire_progress_equals:
    cmp     rdi, rsi
    je      .LCFP_eq_yes
    test    rdi, rdi
    jz      .LCFP_eq_no
    test    rsi, rsi
    jz      .LCFP_eq_no
    mov     eax, dword ptr [rdi + CFP_COOK_TIME]
    cmp     eax, dword ptr [rsi + CFP_COOK_TIME]
    jne     .LCFP_eq_no
    mov     eax, dword ptr [rdi + CFP_LIT]
    cmp     eax, dword ptr [rsi + CFP_LIT]
    jne     .LCFP_eq_no
.LCFP_eq_yes:
    mov     eax, 1
    ret
.LCFP_eq_no:
    xor     eax, eax
    ret

.global campfire_progress_clear
.type campfire_progress_clear, @function
campfire_progress_clear:
    test    rdi, rdi
    jz      .LCFP_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LCFP_cc_ret:
    ret

.global campfire_progress_serialize
.type campfire_progress_serialize, @function
campfire_progress_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCFP_ser_ret
    test    rsi, rsi
    jz      .LCFP_ser_ret
    cmp     edx, CFP_WIRE
    jl      .LCFP_ser_ret
    mov     ecx, dword ptr [rdi + CFP_COOK_TIME]
    cmp     ecx, CFP_COOK_TIME_MAX
    ja      .LCFP_ser_ret
    mov     ecx, dword ptr [rdi + CFP_LIT]
    cmp     ecx, CFP_LIT_MAX
    ja      .LCFP_ser_ret
    cmp     ecx, 0
    jne     .LCFP_ser_ok
    cmp     dword ptr [rdi + CFP_COOK_TIME], 0
    jne     .LCFP_ser_ret
.LCFP_ser_ok:
    mov     dword ptr [rsi + 0], CFP_MAGIC
    mov     ecx, dword ptr [rdi + CFP_COOK_TIME]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + CFP_LIT]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, CFP_WIRE
.LCFP_ser_ret:
    ret

.global campfire_progress_deserialize
.type campfire_progress_deserialize, @function
campfire_progress_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LCFP_de_ret
    cmp     esi, CFP_WIRE
    jl      .LCFP_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CFP_MAGIC
    jne     .LCFP_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, CFP_COOK_TIME_MAX
    ja      .LCFP_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, CFP_LIT_MAX
    ja      .LCFP_de_no
    mov     r13, rcx
    test    r13d, r13d
    jnz     .LCFP_de_ok
    test    r12d, r12d
    jnz     .LCFP_de_no
.LCFP_de_ok:
    call    campfire_progress_create
    test    rax, rax
    jz      .LCFP_de_ret
    mov     dword ptr [rax + CFP_COOK_TIME], r12d
    mov     dword ptr [rax + CFP_LIT], r13d
    jmp     .LCFP_de_ret
.LCFP_de_no:
    xor     eax, eax
.LCFP_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
