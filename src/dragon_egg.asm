.intel_syntax noprefix

# ---------------------------------------------------------------------------
# dragon_egg.asm — 龙蛋传送 + 孵化计时
#
# 内存结构（16 字节）：
#   +0 x, +4 y, +8 z（-1000..1000）
#   +12 hatch_ticks dword 0..240（>0 表示正在孵化；到 240 孵化完成）
#
# API：
#   dragon_egg_create(x,y,z) -> 越界 NULL；hatch_ticks=0
#   dragon_egg_start_hatch(this): ticks==0 时置 1 返回 1；否则 0
#   dragon_egg_tick_hatch(this): ticks>0 且 <240 时 ++；本次到 240 返回 1；否则 0；NULL -1
#   dragon_egg_is_hatching: ticks 1..239 返回 1（240 视为完成非孵化中）
#   dragon_egg_is_hatched: ticks==240
#   dragon_egg_reset(this): ticks=0 返回 1
#   get_hatch_ticks / get_x/get_y/get_z
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'DGE1' = 0x31454744
#   +4 x, +8 y, +12 z, +16 hatch_ticks, +20 reserved 0
# ---------------------------------------------------------------------------

.set DGE_X, 0
.set DGE_Y, 4
.set DGE_Z, 8
.set DGE_TICKS, 12
.set DGE_SIZE, 16
.set DGE_WIRE, 24
.set DGE_MAGIC, 0x31454744
.set DGE_MAX, 240

.section .text

.type dge_coord_ok, @function
dge_coord_ok:
    cmp     edi, -1000
    jl      .Ldge_c_bad
    cmp     edi, 1000
    jg      .Ldge_c_bad
    mov     eax, 1
    ret
.Ldge_c_bad:
    xor     eax, eax
    ret

.global dragon_egg_create
.type dragon_egg_create, @function
dragon_egg_create:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     ebx, edi
    mov     r12d, esi
    mov     r13d, edx
    mov     edi, ebx
    call    dge_coord_ok
    test    eax, eax
    jz      .Ldge_cr_fail
    mov     edi, r12d
    call    dge_coord_ok
    test    eax, eax
    jz      .Ldge_cr_fail
    mov     edi, r13d
    call    dge_coord_ok
    test    eax, eax
    jz      .Ldge_cr_fail
    mov     edi, DGE_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Ldge_cr_done
    mov     dword ptr [rax + DGE_X], ebx
    mov     dword ptr [rax + DGE_Y], r12d
    mov     dword ptr [rax + DGE_Z], r13d
    mov     dword ptr [rax + DGE_TICKS], 0
    jmp     .Ldge_cr_done
.Ldge_cr_fail:
    xor     eax, eax
.Ldge_cr_done:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global dragon_egg_get_x
.type dragon_egg_get_x, @function
dragon_egg_get_x:
    test    rdi, rdi
    jz      .Ldge_bad
    mov     eax, dword ptr [rdi + DGE_X]
    ret
.Ldge_bad:
    mov     eax, -1
    ret

.global dragon_egg_get_y
.type dragon_egg_get_y, @function
dragon_egg_get_y:
    test    rdi, rdi
    jz      .Ldge_bad
    mov     eax, dword ptr [rdi + DGE_Y]
    ret

.global dragon_egg_get_z
.type dragon_egg_get_z, @function
dragon_egg_get_z:
    test    rdi, rdi
    jz      .Ldge_bad
    mov     eax, dword ptr [rdi + DGE_Z]
    ret

.global dragon_egg_get_hatch_ticks
.type dragon_egg_get_hatch_ticks, @function
dragon_egg_get_hatch_ticks:
    test    rdi, rdi
    jz      .Ldge_bad
    mov     eax, dword ptr [rdi + DGE_TICKS]
    ret

.global dragon_egg_is_hatching
.type dragon_egg_is_hatching, @function
dragon_egg_is_hatching:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldge_ih_ret
    mov     ecx, dword ptr [rdi + DGE_TICKS]
    test    ecx, ecx
    jz      .Ldge_ih_ret
    cmp     ecx, DGE_MAX
    jae     .Ldge_ih_ret
    mov     eax, 1
.Ldge_ih_ret:
    ret

.global dragon_egg_is_hatched
.type dragon_egg_is_hatched, @function
dragon_egg_is_hatched:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldge_ihd_ret
    cmp     dword ptr [rdi + DGE_TICKS], DGE_MAX
    jne     .Ldge_ihd_ret
    mov     eax, 1
.Ldge_ihd_ret:
    ret

.global dragon_egg_start_hatch
.type dragon_egg_start_hatch, @function
dragon_egg_start_hatch:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldge_sh_ret
    cmp     dword ptr [rdi + DGE_TICKS], 0
    jne     .Ldge_sh_ret
    mov     dword ptr [rdi + DGE_TICKS], 1
    mov     eax, 1
.Ldge_sh_ret:
    ret

.global dragon_egg_tick_hatch
.type dragon_egg_tick_hatch, @function
dragon_egg_tick_hatch:
    test    rdi, rdi
    jz      .Ldge_tk_null
    mov     eax, dword ptr [rdi + DGE_TICKS]
    test    eax, eax
    jz      .Ldge_tk_zero
    cmp     eax, DGE_MAX
    jae     .Ldge_tk_zero
    inc     eax
    mov     dword ptr [rdi + DGE_TICKS], eax
    cmp     eax, DGE_MAX
    jne     .Ldge_tk_zero
    mov     eax, 1
    ret
.Ldge_tk_zero:
    xor     eax, eax
    ret
.Ldge_tk_null:
    mov     eax, -1
    ret

.global dragon_egg_reset
.type dragon_egg_reset, @function
dragon_egg_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldge_rs_ret
    mov     dword ptr [rdi + DGE_TICKS], 0
    mov     eax, 1
.Ldge_rs_ret:
    ret

.global dragon_egg_copy
.type dragon_egg_copy, @function
dragon_egg_copy:
    test    rdi, rdi
    jz      .Ldge_cp_bad
    test    rsi, rsi
    jz      .Ldge_cp_bad
    mov     edx, DGE_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Ldge_cp_bad:
    xor     eax, eax
    ret

.global dragon_egg_equals
.type dragon_egg_equals, @function
dragon_egg_equals:
    cmp     rdi, rsi
    je      .Ldge_eq_yes
    test    rdi, rdi
    jz      .Ldge_eq_no
    test    rsi, rsi
    jz      .Ldge_eq_no
    mov     eax, dword ptr [rdi + DGE_X]
    cmp     eax, dword ptr [rsi + DGE_X]
    jne     .Ldge_eq_no
    mov     eax, dword ptr [rdi + DGE_Y]
    cmp     eax, dword ptr [rsi + DGE_Y]
    jne     .Ldge_eq_no
    mov     eax, dword ptr [rdi + DGE_Z]
    cmp     eax, dword ptr [rsi + DGE_Z]
    jne     .Ldge_eq_no
    mov     eax, dword ptr [rdi + DGE_TICKS]
    cmp     eax, dword ptr [rsi + DGE_TICKS]
    jne     .Ldge_eq_no
.Ldge_eq_yes:
    mov     eax, 1
    ret
.Ldge_eq_no:
    xor     eax, eax
    ret

.global dragon_egg_clear
.type dragon_egg_clear, @function
dragon_egg_clear:
    test    rdi, rdi
    jz      .Ldge_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Ldge_cl_ret:
    ret

# edi=x, esi=y, edx=z, ecx=ticks -> eax 1/0
.type dge_full_valid, @function
dge_full_valid:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     ebx, edi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    mov     edi, ebx
    call    dge_coord_ok
    test    eax, eax
    jz      .Ldge_fv_bad
    mov     edi, r12d
    call    dge_coord_ok
    test    eax, eax
    jz      .Ldge_fv_bad
    mov     edi, r13d
    call    dge_coord_ok
    test    eax, eax
    jz      .Ldge_fv_bad
    cmp     r14d, DGE_MAX
    ja      .Ldge_fv_bad
    mov     eax, 1
    jmp     .Ldge_fv_done
.Ldge_fv_bad:
    xor     eax, eax
.Ldge_fv_done:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global dragon_egg_serialize
.type dragon_egg_serialize, @function
dragon_egg_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldge_ser_ret
    test    rsi, rsi
    jz      .Ldge_ser_ret
    cmp     edx, DGE_WIRE
    jl      .Ldge_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + DGE_X]
    mov     esi, dword ptr [rbx + DGE_Y]
    mov     edx, dword ptr [rbx + DGE_Z]
    mov     ecx, dword ptr [rbx + DGE_TICKS]
    call    dge_full_valid
    test    eax, eax
    jz      .Ldge_ser_bad
    mov     dword ptr [r12 + 0], DGE_MAGIC
    mov     eax, dword ptr [rbx + DGE_X]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + DGE_Y]
    mov     dword ptr [r12 + 8], eax
    mov     eax, dword ptr [rbx + DGE_Z]
    mov     dword ptr [r12 + 12], eax
    mov     eax, dword ptr [rbx + DGE_TICKS]
    mov     dword ptr [r12 + 16], eax
    mov     dword ptr [r12 + 20], 0
    mov     eax, DGE_WIRE
    jmp     .Ldge_ser_pop
.Ldge_ser_bad:
    xor     eax, eax
.Ldge_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Ldge_ser_ret:
    ret

.global dragon_egg_deserialize
.type dragon_egg_deserialize, @function
dragon_egg_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldge_de_ret
    cmp     esi, DGE_WIRE
    jl      .Ldge_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], DGE_MAGIC
    jne     .Ldge_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    mov     ecx, dword ptr [rbx + 16]
    call    dge_full_valid
    test    eax, eax
    jz      .Ldge_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    call    dragon_egg_create
    test    rax, rax
    jz      .Ldge_de_ret
    mov     ecx, dword ptr [rbx + 16]
    mov     dword ptr [rax + DGE_TICKS], ecx
    jmp     .Ldge_de_ret
.Ldge_de_no:
    xor     eax, eax
.Ldge_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
