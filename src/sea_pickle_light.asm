.intel_syntax noprefix

# sea_pickle_light — 海泡菜 pickles 1..4 / lit 0/1
# 内存 16B: +0 pickles 0..4; +4 lit 0..1; rest reserved
# wire 24B: magic 0x314c5053, +4.. fields; rest 0
.set SPL_SIZE, 16
.set SPL_WIRE, 24
.set SPL_MAGIC, 0x314c5053
.set SPL_PICKLES, 0
.set SPL_PICKLES_MAX, 4
.set SPL_LIT, 4
.set SPL_LIT_MAX, 1

.section .text

.global sea_pickle_light_create
.type sea_pickle_light_create, @function
sea_pickle_light_create:
    sub     rsp, 8
    mov     edi, SPL_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LSPL_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
    mov     dword ptr [rax + 0], 1
.LSPL_cr_ret:
    add     rsp, 8
    ret

.global sea_pickle_light_get_pickles
.type sea_pickle_light_get_pickles, @function
sea_pickle_light_get_pickles:
    test    rdi, rdi
    jz      .LSPL_g_pickles_bad
    mov     eax, dword ptr [rdi + SPL_PICKLES]
    ret
.LSPL_g_pickles_bad:
    mov     eax, -1
    ret

.global sea_pickle_light_get_lit
.type sea_pickle_light_get_lit, @function
sea_pickle_light_get_lit:
    test    rdi, rdi
    jz      .LSPL_g_lit_bad
    mov     eax, dword ptr [rdi + SPL_LIT]
    ret
.LSPL_g_lit_bad:
    mov     eax, -1
    ret


.global sea_pickle_light_is_lit
.type sea_pickle_light_is_lit, @function
sea_pickle_light_is_lit:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSPL_il_ret
    cmp     dword ptr [rdi + SPL_LIT], 0
    je      .LSPL_il_ret
    mov     eax, 1
.LSPL_il_ret:
    ret

.global sea_pickle_light_add
.type sea_pickle_light_add, @function
sea_pickle_light_add:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSPL_ad_ret
    cmp     dword ptr [rdi + SPL_PICKLES], 4
    jae     .LSPL_ad_ret
    inc     dword ptr [rdi + SPL_PICKLES]
    mov     eax, 1
.LSPL_ad_ret:
    ret

.global sea_pickle_light_set_lit
.type sea_pickle_light_set_lit, @function
sea_pickle_light_set_lit:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSPL_sl_ret
    test    esi, esi
    jz      .LSPL_sl_off
    mov     esi, 1
    jmp     .LSPL_sl_cmp
.LSPL_sl_off:
    xor     esi, esi
.LSPL_sl_cmp:
    mov     eax, dword ptr [rdi + SPL_LIT]
    cmp     eax, esi
    je      .LSPL_sl_zero
    mov     dword ptr [rdi + SPL_LIT], esi
    mov     eax, 1
    ret
.LSPL_sl_zero:
    xor     eax, eax
.LSPL_sl_ret:
    ret

.global sea_pickle_light_reset
.type sea_pickle_light_reset, @function
sea_pickle_light_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSPL_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     dword ptr [rdi + 0], 1
    mov     eax, 1
.LSPL_rs_ret:
    ret

.global sea_pickle_light_copy
.type sea_pickle_light_copy, @function
sea_pickle_light_copy:
    test    rdi, rdi
    jz      .LSPL_cp_bad
    test    rsi, rsi
    jz      .LSPL_cp_bad
    mov     edx, SPL_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LSPL_cp_bad:
    xor     eax, eax
    ret

.global sea_pickle_light_equals
.type sea_pickle_light_equals, @function
sea_pickle_light_equals:
    cmp     rdi, rsi
    je      .LSPL_eq_yes
    test    rdi, rdi
    jz      .LSPL_eq_no
    test    rsi, rsi
    jz      .LSPL_eq_no
    mov     eax, dword ptr [rdi + SPL_PICKLES]
    cmp     eax, dword ptr [rsi + SPL_PICKLES]
    jne     .LSPL_eq_no
    mov     eax, dword ptr [rdi + SPL_LIT]
    cmp     eax, dword ptr [rsi + SPL_LIT]
    jne     .LSPL_eq_no
.LSPL_eq_yes:
    mov     eax, 1
    ret
.LSPL_eq_no:
    xor     eax, eax
    ret

.global sea_pickle_light_clear
.type sea_pickle_light_clear, @function
sea_pickle_light_clear:
    test    rdi, rdi
    jz      .LSPL_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LSPL_cc_ret:
    ret

.global sea_pickle_light_serialize
.type sea_pickle_light_serialize, @function
sea_pickle_light_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSPL_ser_ret
    test    rsi, rsi
    jz      .LSPL_ser_ret
    cmp     edx, SPL_WIRE
    jl      .LSPL_ser_ret
    mov     ecx, dword ptr [rdi + SPL_PICKLES]
    cmp     ecx, SPL_PICKLES_MAX
    ja      .LSPL_ser_ret
    mov     ecx, dword ptr [rdi + SPL_LIT]
    cmp     ecx, SPL_LIT_MAX
    ja      .LSPL_ser_ret
    cmp     dword ptr [rdi + SPL_PICKLES], 1
    jb      .LSPL_ser_ret
    cmp     dword ptr [rdi + SPL_PICKLES], 4
    ja      .LSPL_ser_ret
    mov     dword ptr [rsi + 0], SPL_MAGIC
    mov     ecx, dword ptr [rdi + SPL_PICKLES]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + SPL_LIT]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, SPL_WIRE
.LSPL_ser_ret:
    ret

.global sea_pickle_light_deserialize
.type sea_pickle_light_deserialize, @function
sea_pickle_light_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LSPL_de_ret
    cmp     esi, SPL_WIRE
    jl      .LSPL_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], SPL_MAGIC
    jne     .LSPL_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, SPL_PICKLES_MAX
    ja      .LSPL_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, SPL_LIT_MAX
    ja      .LSPL_de_no
    mov     r13, rcx
    test    r12, r12
    jz      .LSPL_de_no
    cmp     r12, 1
    jb      .LSPL_de_no
    cmp     r12, 4
    ja      .LSPL_de_no
    call    sea_pickle_light_create
    test    rax, rax
    jz      .LSPL_de_ret
    mov     dword ptr [rax + SPL_PICKLES], r12d
    mov     dword ptr [rax + SPL_LIT], r13d
    jmp     .LSPL_de_ret
.LSPL_de_no:
    xor     eax, eax
.LSPL_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
