.intel_syntax noprefix

# ---------------------------------------------------------------------------
# glow_squid_glow.asm — 发光鱿鱼发光计时 0..100
#
# 内存结构（16 字节）：
#   +0 glow_ticks dword 0..100
#   +4 reserved dword 0
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   glow_squid_glow_create() -> 全 0
#   get_glow_ticks / is_glowing（>0）（NULL -1/0）
#   start_glow(this): glow_ticks!=0 返回 0；否则置 100 返回 1；NULL 0
#   tick(this): glow_ticks==0 返回 0；否则递减，减到 0 返回 1；NULL -1
#   reset(this): 全 0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'GSQ1' = 0x31515347
#   +4 glow_ticks, +8..+23 reserved（全 0）
# ---------------------------------------------------------------------------

.set GS_TICKS, 0
.set GS_SIZE, 16
.set GS_WIRE, 24
.set GS_MAGIC, 0x31515347
.set GS_MAX, 100

.section .text

.global glow_squid_glow_create
.type glow_squid_glow_create, @function
glow_squid_glow_create:
    sub     rsp, 8
    mov     edi, GS_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lgs_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lgs_cr_ret:
    add     rsp, 8
    ret

.global glow_squid_glow_get_glow_ticks
.type glow_squid_glow_get_glow_ticks, @function
glow_squid_glow_get_glow_ticks:
    test    rdi, rdi
    jz      .Lgs_bad
    mov     eax, dword ptr [rdi + GS_TICKS]
    ret
.Lgs_bad:
    mov     eax, -1
    ret

.global glow_squid_glow_is_glowing
.type glow_squid_glow_is_glowing, @function
glow_squid_glow_is_glowing:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgs_ig_ret
    cmp     dword ptr [rdi + GS_TICKS], 0
    jne     .Lgs_ig_yes
    ret
.Lgs_ig_yes:
    mov     eax, 1
.Lgs_ig_ret:
    ret

.global glow_squid_glow_start_glow
.type glow_squid_glow_start_glow, @function
glow_squid_glow_start_glow:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgs_sg_ret
    cmp     dword ptr [rdi + GS_TICKS], 0
    jne     .Lgs_sg_ret
    mov     dword ptr [rdi + GS_TICKS], GS_MAX
    mov     eax, 1
.Lgs_sg_ret:
    ret

.global glow_squid_glow_tick
.type glow_squid_glow_tick, @function
glow_squid_glow_tick:
    test    rdi, rdi
    jz      .Lgs_tk_null
    mov     eax, dword ptr [rdi + GS_TICKS]
    test    eax, eax
    jz      .Lgs_tk_zero
    dec     eax
    mov     dword ptr [rdi + GS_TICKS], eax
    test    eax, eax
    jnz     .Lgs_tk_zero
    mov     eax, 1
    ret
.Lgs_tk_zero:
    xor     eax, eax
    ret
.Lgs_tk_null:
    mov     eax, -1
    ret

.global glow_squid_glow_reset
.type glow_squid_glow_reset, @function
glow_squid_glow_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgs_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lgs_rs_ret:
    ret

.global glow_squid_glow_copy
.type glow_squid_glow_copy, @function
glow_squid_glow_copy:
    test    rdi, rdi
    jz      .Lgs_cp_bad
    test    rsi, rsi
    jz      .Lgs_cp_bad
    mov     edx, GS_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lgs_cp_bad:
    xor     eax, eax
    ret

.global glow_squid_glow_equals
.type glow_squid_glow_equals, @function
glow_squid_glow_equals:
    cmp     rdi, rsi
    je      .Lgs_eq_yes
    test    rdi, rdi
    jz      .Lgs_eq_no
    test    rsi, rsi
    jz      .Lgs_eq_no
    mov     eax, dword ptr [rdi + GS_TICKS]
    cmp     eax, dword ptr [rsi + GS_TICKS]
    jne     .Lgs_eq_no
.Lgs_eq_yes:
    mov     eax, 1
    ret
.Lgs_eq_no:
    xor     eax, eax
    ret

.global glow_squid_glow_clear
.type glow_squid_glow_clear, @function
glow_squid_glow_clear:
    test    rdi, rdi
    jz      .Lgs_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lgs_cc_ret:
    ret

.global glow_squid_glow_serialize
.type glow_squid_glow_serialize, @function
glow_squid_glow_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgs_ser_ret
    test    rsi, rsi
    jz      .Lgs_ser_ret
    cmp     edx, GS_WIRE
    jl      .Lgs_ser_ret
    mov     ecx, dword ptr [rdi + GS_TICKS]
    cmp     ecx, GS_MAX
    ja      .Lgs_ser_ret
    mov     dword ptr [rsi + 0], GS_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], 0
    mov     dword ptr [rsi + 12], 0
    mov     qword ptr [rsi + 16], 0
    mov     eax, GS_WIRE
.Lgs_ser_ret:
    ret

.global glow_squid_glow_deserialize
.type glow_squid_glow_deserialize, @function
glow_squid_glow_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgs_de_ret
    cmp     esi, GS_WIRE
    jl      .Lgs_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], GS_MAGIC
    jne     .Lgs_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, GS_MAX
    ja      .Lgs_de_no
    call    glow_squid_glow_create
    test    rax, rax
    jz      .Lgs_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + GS_TICKS], ecx
    jmp     .Lgs_de_ret
.Lgs_de_no:
    xor     eax, eax
.Lgs_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
