.intel_syntax noprefix

# book_page — 书页 current 0..15 / total 1..16
# 内存 16B: +0 current 0..15; +4 total 0..15; rest reserved
# wire 24B: magic 0x31504b42, +4.. fields; rest 0
.set BKP_SIZE, 16
.set BKP_WIRE, 24
.set BKP_MAGIC, 0x31504b42
.set BKP_CURRENT, 0
.set BKP_CURRENT_MAX, 15
.set BKP_TOTAL, 4
.set BKP_TOTAL_MAX, 16

.section .text

.global book_page_create
.type book_page_create, @function
book_page_create:
    sub     rsp, 8
    mov     edi, BKP_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LBKP_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
    mov     dword ptr [rax + 4], 1
.LBKP_cr_ret:
    add     rsp, 8
    ret

.global book_page_get_current
.type book_page_get_current, @function
book_page_get_current:
    test    rdi, rdi
    jz      .LBKP_g_current_bad
    mov     eax, dword ptr [rdi + BKP_CURRENT]
    ret
.LBKP_g_current_bad:
    mov     eax, -1
    ret

.global book_page_get_total
.type book_page_get_total, @function
book_page_get_total:
    test    rdi, rdi
    jz      .LBKP_g_total_bad
    mov     eax, dword ptr [rdi + BKP_TOTAL]
    ret
.LBKP_g_total_bad:
    mov     eax, -1
    ret


.global book_page_next
.type book_page_next, @function
book_page_next:
    test    rdi, rdi
    jz      .LBKP_nx_zero
    mov     eax, dword ptr [rdi + BKP_CURRENT]
    inc     eax
    cmp     eax, dword ptr [rdi + BKP_TOTAL]
    jae     .LBKP_nx_zero
    mov     dword ptr [rdi + BKP_CURRENT], eax
    mov     eax, 1
    ret
.LBKP_nx_zero:
    xor     eax, eax
    ret

.global book_page_prev
.type book_page_prev, @function
book_page_prev:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBKP_pv_ret
    mov     eax, dword ptr [rdi + BKP_CURRENT]
    test    eax, eax
    jz      .LBKP_pv_ret
    dec     eax
    mov     dword ptr [rdi + BKP_CURRENT], eax
    mov     eax, 1
.LBKP_pv_ret:
    ret

.global book_page_goto
.type book_page_goto, @function
book_page_goto:
    test    rdi, rdi
    jz      .LBKP_gt_zero
    cmp     esi, dword ptr [rdi + BKP_TOTAL]
    jae     .LBKP_gt_zero
    mov     eax, dword ptr [rdi + BKP_CURRENT]
    cmp     eax, esi
    je      .LBKP_gt_zero
    mov     dword ptr [rdi + BKP_CURRENT], esi
    mov     eax, 1
    ret
.LBKP_gt_zero:
    xor     eax, eax
    ret

.global book_page_set_total
.type book_page_set_total, @function
book_page_set_total:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBKP_st_ret
    cmp     esi, 1
    jb      .LBKP_st_ret
    cmp     esi, 16
    ja      .LBKP_st_ret
    cmp     dword ptr [rdi + BKP_TOTAL], esi
    je      .LBKP_st_ret
    mov     dword ptr [rdi + BKP_TOTAL], esi
    mov     eax, dword ptr [rdi + BKP_CURRENT]
    cmp     eax, esi
    jb      .LBKP_st_ok
    lea     eax, [esi - 1]
    mov     dword ptr [rdi + BKP_CURRENT], eax
.LBKP_st_ok:
    mov     eax, 1
.LBKP_st_ret:
    ret

.global book_page_reset
.type book_page_reset, @function
book_page_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBKP_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     dword ptr [rdi + 4], 1
    mov     eax, 1
.LBKP_rs_ret:
    ret

.global book_page_copy
.type book_page_copy, @function
book_page_copy:
    test    rdi, rdi
    jz      .LBKP_cp_bad
    test    rsi, rsi
    jz      .LBKP_cp_bad
    mov     edx, BKP_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LBKP_cp_bad:
    xor     eax, eax
    ret

.global book_page_equals
.type book_page_equals, @function
book_page_equals:
    cmp     rdi, rsi
    je      .LBKP_eq_yes
    test    rdi, rdi
    jz      .LBKP_eq_no
    test    rsi, rsi
    jz      .LBKP_eq_no
    mov     eax, dword ptr [rdi + BKP_CURRENT]
    cmp     eax, dword ptr [rsi + BKP_CURRENT]
    jne     .LBKP_eq_no
    mov     eax, dword ptr [rdi + BKP_TOTAL]
    cmp     eax, dword ptr [rsi + BKP_TOTAL]
    jne     .LBKP_eq_no
.LBKP_eq_yes:
    mov     eax, 1
    ret
.LBKP_eq_no:
    xor     eax, eax
    ret

.global book_page_clear
.type book_page_clear, @function
book_page_clear:
    test    rdi, rdi
    jz      .LBKP_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LBKP_cc_ret:
    ret

.global book_page_serialize
.type book_page_serialize, @function
book_page_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBKP_ser_ret
    test    rsi, rsi
    jz      .LBKP_ser_ret
    cmp     edx, BKP_WIRE
    jl      .LBKP_ser_ret
    mov     ecx, dword ptr [rdi + BKP_CURRENT]
    cmp     ecx, BKP_CURRENT_MAX
    ja      .LBKP_ser_ret
    mov     ecx, dword ptr [rdi + BKP_TOTAL]
    cmp     ecx, BKP_TOTAL_MAX
    ja      .LBKP_ser_ret
    cmp     dword ptr [rdi + BKP_TOTAL], 1
    jb      .LBKP_ser_ret
    mov     ecx, dword ptr [rdi + BKP_TOTAL]
    cmp     dword ptr [rdi + BKP_CURRENT], ecx
    jae     .LBKP_ser_ret
    mov     dword ptr [rsi + 0], BKP_MAGIC
    mov     ecx, dword ptr [rdi + BKP_CURRENT]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + BKP_TOTAL]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, BKP_WIRE
.LBKP_ser_ret:
    ret

.global book_page_deserialize
.type book_page_deserialize, @function
book_page_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LBKP_de_ret
    cmp     esi, BKP_WIRE
    jl      .LBKP_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], BKP_MAGIC
    jne     .LBKP_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, BKP_CURRENT_MAX
    ja      .LBKP_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, BKP_TOTAL_MAX
    ja      .LBKP_de_no
    mov     r13, rcx
    cmp     r13, 1
    jb      .LBKP_de_no
    cmp     r12, r13
    jae     .LBKP_de_no
    call    book_page_create
    test    rax, rax
    jz      .LBKP_de_ret
    mov     dword ptr [rax + BKP_CURRENT], r12d
    mov     dword ptr [rax + BKP_TOTAL], r13d
    jmp     .LBKP_de_ret
.LBKP_de_no:
    xor     eax, eax
.LBKP_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
