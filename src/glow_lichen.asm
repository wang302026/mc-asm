.intel_syntax noprefix

# glow_lichen — 发光地衣 faces 0..63 / cooldown 0..20
# 内存 16B: +0 faces 0..63; +4 cooldown 0..20; rest reserved
# wire 24B: magic 0x314e4c47, +4.. fields; rest 0
.set GLN_SIZE, 16
.set GLN_WIRE, 24
.set GLN_MAGIC, 0x314e4c47
.set GLN_FACES, 0
.set GLN_FACES_MAX, 63
.set GLN_COOLDOWN, 4
.set GLN_COOLDOWN_MAX, 20

.section .text

.global glow_lichen_create
.type glow_lichen_create, @function
glow_lichen_create:
    sub     rsp, 8
    mov     edi, GLN_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LGLN_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LGLN_cr_ret:
    add     rsp, 8
    ret

.global glow_lichen_get_faces
.type glow_lichen_get_faces, @function
glow_lichen_get_faces:
    test    rdi, rdi
    jz      .LGLN_g_faces_bad
    mov     eax, dword ptr [rdi + GLN_FACES]
    ret
.LGLN_g_faces_bad:
    mov     eax, -1
    ret

.global glow_lichen_get_cooldown
.type glow_lichen_get_cooldown, @function
glow_lichen_get_cooldown:
    test    rdi, rdi
    jz      .LGLN_g_cooldown_bad
    mov     eax, dword ptr [rdi + GLN_COOLDOWN]
    ret
.LGLN_g_cooldown_bad:
    mov     eax, -1
    ret


.global glow_lichen_add_face
.type glow_lichen_add_face, @function
glow_lichen_add_face:
    xor     eax, eax
    test    rdi, rdi
    jz      .LGLN_af_ret
    cmp     esi, 5
    ja      .LGLN_af_ret
    mov     ecx, esi
    mov     edx, 1
    shl     edx, cl
    mov     eax, dword ptr [rdi + GLN_FACES]
    test    eax, edx
    jnz     .LGLN_af_zero
    or      eax, edx
    mov     dword ptr [rdi + GLN_FACES], eax
    mov     eax, 1
    ret
.LGLN_af_zero:
    xor     eax, eax
.LGLN_af_ret:
    ret

.global glow_lichen_has_face
.type glow_lichen_has_face, @function
glow_lichen_has_face:
    xor     eax, eax
    test    rdi, rdi
    jz      .LGLN_hf_ret
    cmp     esi, 5
    ja      .LGLN_hf_ret
    mov     ecx, esi
    mov     edx, dword ptr [rdi + GLN_FACES]
    shr     edx, cl
    and     edx, 1
    mov     eax, edx
.LGLN_hf_ret:
    ret

.global glow_lichen_start_spread
.type glow_lichen_start_spread, @function
glow_lichen_start_spread:
    xor     eax, eax
    test    rdi, rdi
    jz      .LGLN_ss_ret
    cmp     dword ptr [rdi + GLN_COOLDOWN], 0
    jne     .LGLN_ss_ret
    mov     ecx, dword ptr [rdi + GLN_FACES]
    test    ecx, ecx
    jz      .LGLN_ss_ret
    cmp     ecx, 63
    je      .LGLN_ss_ret
    mov     dword ptr [rdi + GLN_COOLDOWN], 20
    mov     eax, 1
.LGLN_ss_ret:
    ret

.global glow_lichen_tick
.type glow_lichen_tick, @function
glow_lichen_tick:
    test    rdi, rdi
    jz      .LGLN_tk_null
    mov     eax, dword ptr [rdi + GLN_COOLDOWN]
    test    eax, eax
    jz      .LGLN_tk_zero
    dec     eax
    mov     dword ptr [rdi + GLN_COOLDOWN], eax
    test    eax, eax
    jnz     .LGLN_tk_zero
    mov     eax, 1
    ret
.LGLN_tk_zero:
    xor     eax, eax
    ret
.LGLN_tk_null:
    mov     eax, -1
    ret

.global glow_lichen_reset
.type glow_lichen_reset, @function
glow_lichen_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LGLN_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LGLN_rs_ret:
    ret

.global glow_lichen_copy
.type glow_lichen_copy, @function
glow_lichen_copy:
    test    rdi, rdi
    jz      .LGLN_cp_bad
    test    rsi, rsi
    jz      .LGLN_cp_bad
    mov     edx, GLN_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LGLN_cp_bad:
    xor     eax, eax
    ret

.global glow_lichen_equals
.type glow_lichen_equals, @function
glow_lichen_equals:
    cmp     rdi, rsi
    je      .LGLN_eq_yes
    test    rdi, rdi
    jz      .LGLN_eq_no
    test    rsi, rsi
    jz      .LGLN_eq_no
    mov     eax, dword ptr [rdi + GLN_FACES]
    cmp     eax, dword ptr [rsi + GLN_FACES]
    jne     .LGLN_eq_no
    mov     eax, dword ptr [rdi + GLN_COOLDOWN]
    cmp     eax, dword ptr [rsi + GLN_COOLDOWN]
    jne     .LGLN_eq_no
.LGLN_eq_yes:
    mov     eax, 1
    ret
.LGLN_eq_no:
    xor     eax, eax
    ret

.global glow_lichen_clear
.type glow_lichen_clear, @function
glow_lichen_clear:
    test    rdi, rdi
    jz      .LGLN_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LGLN_cc_ret:
    ret

.global glow_lichen_serialize
.type glow_lichen_serialize, @function
glow_lichen_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LGLN_ser_ret
    test    rsi, rsi
    jz      .LGLN_ser_ret
    cmp     edx, GLN_WIRE
    jl      .LGLN_ser_ret
    mov     ecx, dword ptr [rdi + GLN_FACES]
    cmp     ecx, GLN_FACES_MAX
    ja      .LGLN_ser_ret
    mov     ecx, dword ptr [rdi + GLN_COOLDOWN]
    cmp     ecx, GLN_COOLDOWN_MAX
    ja      .LGLN_ser_ret
    mov     dword ptr [rsi + 0], GLN_MAGIC
    mov     ecx, dword ptr [rdi + GLN_FACES]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + GLN_COOLDOWN]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, GLN_WIRE
.LGLN_ser_ret:
    ret

.global glow_lichen_deserialize
.type glow_lichen_deserialize, @function
glow_lichen_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LGLN_de_ret
    cmp     esi, GLN_WIRE
    jl      .LGLN_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], GLN_MAGIC
    jne     .LGLN_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, GLN_FACES_MAX
    ja      .LGLN_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, GLN_COOLDOWN_MAX
    ja      .LGLN_de_no
    mov     r13, rcx
    call    glow_lichen_create
    test    rax, rax
    jz      .LGLN_de_ret
    mov     dword ptr [rax + GLN_FACES], r12d
    mov     dword ptr [rax + GLN_COOLDOWN], r13d
    jmp     .LGLN_de_ret
.LGLN_de_no:
    xor     eax, eax
.LGLN_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
