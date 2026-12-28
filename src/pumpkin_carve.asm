.intel_syntax noprefix

# pumpkin_carve — 雕刻南瓜 carved 0/1 / face 0..3
# 内存 16B: +0 carved 0..1; +4 face 0..3; rest reserved
# wire 24B: magic 0x31434b50, +4.. fields; rest 0
.set PKC_SIZE, 16
.set PKC_WIRE, 24
.set PKC_MAGIC, 0x31434b50
.set PKC_CARVED, 0
.set PKC_CARVED_MAX, 1
.set PKC_FACE, 4
.set PKC_FACE_MAX, 3

.section .text

.global pumpkin_carve_create
.type pumpkin_carve_create, @function
pumpkin_carve_create:
    sub     rsp, 8
    mov     edi, PKC_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LPKC_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LPKC_cr_ret:
    add     rsp, 8
    ret

.global pumpkin_carve_get_carved
.type pumpkin_carve_get_carved, @function
pumpkin_carve_get_carved:
    test    rdi, rdi
    jz      .LPKC_g_carved_bad
    mov     eax, dword ptr [rdi + PKC_CARVED]
    ret
.LPKC_g_carved_bad:
    mov     eax, -1
    ret

.global pumpkin_carve_get_face
.type pumpkin_carve_get_face, @function
pumpkin_carve_get_face:
    test    rdi, rdi
    jz      .LPKC_g_face_bad
    mov     eax, dword ptr [rdi + PKC_FACE]
    ret
.LPKC_g_face_bad:
    mov     eax, -1
    ret


.global pumpkin_carve_is_carved
.type pumpkin_carve_is_carved, @function
pumpkin_carve_is_carved:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPKC_ic_ret
    cmp     dword ptr [rdi + PKC_CARVED], 0
    je      .LPKC_ic_ret
    mov     eax, 1
.LPKC_ic_ret:
    ret

.global pumpkin_carve_carve
.type pumpkin_carve_carve, @function
pumpkin_carve_carve:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPKC_cv_ret
    cmp     esi, 3
    ja      .LPKC_cv_ret
    cmp     dword ptr [rdi + PKC_CARVED], 0
    jne     .LPKC_cv_ret
    mov     dword ptr [rdi + PKC_CARVED], 1
    mov     dword ptr [rdi + PKC_FACE], esi
    mov     eax, 1
.LPKC_cv_ret:
    ret

.global pumpkin_carve_reset
.type pumpkin_carve_reset, @function
pumpkin_carve_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPKC_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LPKC_rs_ret:
    ret

.global pumpkin_carve_copy
.type pumpkin_carve_copy, @function
pumpkin_carve_copy:
    test    rdi, rdi
    jz      .LPKC_cp_bad
    test    rsi, rsi
    jz      .LPKC_cp_bad
    mov     edx, PKC_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LPKC_cp_bad:
    xor     eax, eax
    ret

.global pumpkin_carve_equals
.type pumpkin_carve_equals, @function
pumpkin_carve_equals:
    cmp     rdi, rsi
    je      .LPKC_eq_yes
    test    rdi, rdi
    jz      .LPKC_eq_no
    test    rsi, rsi
    jz      .LPKC_eq_no
    mov     eax, dword ptr [rdi + PKC_CARVED]
    cmp     eax, dword ptr [rsi + PKC_CARVED]
    jne     .LPKC_eq_no
    mov     eax, dword ptr [rdi + PKC_FACE]
    cmp     eax, dword ptr [rsi + PKC_FACE]
    jne     .LPKC_eq_no
.LPKC_eq_yes:
    mov     eax, 1
    ret
.LPKC_eq_no:
    xor     eax, eax
    ret

.global pumpkin_carve_clear
.type pumpkin_carve_clear, @function
pumpkin_carve_clear:
    test    rdi, rdi
    jz      .LPKC_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LPKC_cc_ret:
    ret

.global pumpkin_carve_serialize
.type pumpkin_carve_serialize, @function
pumpkin_carve_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPKC_ser_ret
    test    rsi, rsi
    jz      .LPKC_ser_ret
    cmp     edx, PKC_WIRE
    jl      .LPKC_ser_ret
    mov     ecx, dword ptr [rdi + PKC_CARVED]
    cmp     ecx, PKC_CARVED_MAX
    ja      .LPKC_ser_ret
    mov     ecx, dword ptr [rdi + PKC_FACE]
    cmp     ecx, PKC_FACE_MAX
    ja      .LPKC_ser_ret
    cmp     dword ptr [rdi + PKC_CARVED], 0
    jne     .LPKC_ser_done
    cmp     dword ptr [rdi + PKC_FACE], 0
    jne     .LPKC_ser_ret
.LPKC_ser_done:
    mov     dword ptr [rsi + 0], PKC_MAGIC
    mov     ecx, dword ptr [rdi + PKC_CARVED]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + PKC_FACE]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, PKC_WIRE
.LPKC_ser_ret:
    ret

.global pumpkin_carve_deserialize
.type pumpkin_carve_deserialize, @function
pumpkin_carve_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LPKC_de_ret
    cmp     esi, PKC_WIRE
    jl      .LPKC_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], PKC_MAGIC
    jne     .LPKC_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, PKC_CARVED_MAX
    ja      .LPKC_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, PKC_FACE_MAX
    ja      .LPKC_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LPKC_de_val_ok
    test    r13, r13
    jnz     .LPKC_de_no
.LPKC_de_val_ok:
    call    pumpkin_carve_create
    test    rax, rax
    jz      .LPKC_de_ret
    mov     dword ptr [rax + PKC_CARVED], r12d
    mov     dword ptr [rax + PKC_FACE], r13d
    jmp     .LPKC_de_ret
.LPKC_de_no:
    xor     eax, eax
.LPKC_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
