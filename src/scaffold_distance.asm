.intel_syntax noprefix

# ---------------------------------------------------------------------------
# scaffold_distance.asm — 脚手架距支撑方块的距离（0..7）
#
# 内存结构（16 字节）：
#   +0 distance dword 0..7
#   +4 reserved dword 0
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   scaffold_distance_create(distance 0..7) -> 越界 NULL
#   scaffold_distance_get（NULL -1） / is_max（distance==7）
#   scaffold_distance_place(this): distance<7 -> distance++ 返回新值；否则返回 -1；NULL -1
#   scaffold_distance_break_bottom(this): distance>0 -> distance-- 返回新值；否则 -1；NULL -1
#   scaffold_distance_reset(this, distance 0..7): 非法 0；否则设置返回 1；NULL 0
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'SCF1' = 0x31464353
#   +4 distance, +8..+23 reserved（全 0）
# ---------------------------------------------------------------------------

.set SD_DIST, 0
.set SD_SIZE, 16
.set SD_WIRE, 24
.set SD_MAGIC, 0x31464353
.set SD_MAX, 7

.section .text

.global scaffold_distance_create
.type scaffold_distance_create, @function
scaffold_distance_create:
    cmp     edi, SD_MAX
    ja      .Lsd_cr_bad
    push    rbx
    push    r12
    push    r13
    mov     ebx, edi
    mov     edi, SD_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lsd_cr_pop
    mov     dword ptr [rax + SD_DIST], ebx
    mov     dword ptr [rax + 4], 0
    mov     dword ptr [rax + 8], 0
    mov     dword ptr [rax + 12], 0
.Lsd_cr_pop:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lsd_cr_bad:
    xor     eax, eax
    ret

.global scaffold_distance_get
.type scaffold_distance_get, @function
scaffold_distance_get:
    test    rdi, rdi
    jz      .Lsd_bad
    mov     eax, dword ptr [rdi + SD_DIST]
    ret
.Lsd_bad:
    mov     eax, -1
    ret

.global scaffold_distance_is_max
.type scaffold_distance_is_max, @function
scaffold_distance_is_max:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsd_im_ret
    cmp     dword ptr [rdi + SD_DIST], SD_MAX
    jne     .Lsd_im_ret
    mov     eax, 1
.Lsd_im_ret:
    ret

.global scaffold_distance_place
.type scaffold_distance_place, @function
scaffold_distance_place:
    test    rdi, rdi
    jz      .Lsd_pl_bad
    mov     eax, dword ptr [rdi + SD_DIST]
    cmp     eax, SD_MAX
    jae     .Lsd_pl_bad
    inc     eax
    mov     dword ptr [rdi + SD_DIST], eax
    ret
.Lsd_pl_bad:
    mov     eax, -1
    ret

.global scaffold_distance_break_bottom
.type scaffold_distance_break_bottom, @function
scaffold_distance_break_bottom:
    test    rdi, rdi
    jz      .Lsd_bb_bad
    mov     eax, dword ptr [rdi + SD_DIST]
    test    eax, eax
    jz      .Lsd_bb_bad
    dec     eax
    mov     dword ptr [rdi + SD_DIST], eax
    ret
.Lsd_bb_bad:
    mov     eax, -1
    ret

.global scaffold_distance_reset
.type scaffold_distance_reset, @function
scaffold_distance_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsd_rs_ret
    cmp     esi, SD_MAX
    ja      .Lsd_rs_ret
    mov     dword ptr [rdi + SD_DIST], esi
    mov     eax, 1
.Lsd_rs_ret:
    ret

.global scaffold_distance_copy
.type scaffold_distance_copy, @function
scaffold_distance_copy:
    test    rdi, rdi
    jz      .Lsd_cp_bad
    test    rsi, rsi
    jz      .Lsd_cp_bad
    mov     edx, SD_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lsd_cp_bad:
    xor     eax, eax
    ret

.global scaffold_distance_equals
.type scaffold_distance_equals, @function
scaffold_distance_equals:
    cmp     rdi, rsi
    je      .Lsd_eq_yes
    test    rdi, rdi
    jz      .Lsd_eq_no
    test    rsi, rsi
    jz      .Lsd_eq_no
    mov     eax, dword ptr [rdi + SD_DIST]
    cmp     eax, dword ptr [rsi + SD_DIST]
    jne     .Lsd_eq_no
.Lsd_eq_yes:
    mov     eax, 1
    ret
.Lsd_eq_no:
    xor     eax, eax
    ret

.global scaffold_distance_clear
.type scaffold_distance_clear, @function
scaffold_distance_clear:
    test    rdi, rdi
    jz      .Lsd_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lsd_cl_ret:
    ret

.global scaffold_distance_serialize
.type scaffold_distance_serialize, @function
scaffold_distance_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsd_ser_ret
    test    rsi, rsi
    jz      .Lsd_ser_ret
    cmp     edx, SD_WIRE
    jl      .Lsd_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     ecx, dword ptr [rbx + SD_DIST]
    cmp     ecx, SD_MAX
    ja      .Lsd_ser_bad
    mov     dword ptr [r12 + 0], SD_MAGIC
    mov     dword ptr [r12 + 4], ecx
    mov     dword ptr [r12 + 8], 0
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, SD_WIRE
    jmp     .Lsd_ser_pop
.Lsd_ser_bad:
    xor     eax, eax
.Lsd_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lsd_ser_ret:
    ret

.global scaffold_distance_deserialize
.type scaffold_distance_deserialize, @function
scaffold_distance_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsd_de_ret
    cmp     esi, SD_WIRE
    jl      .Lsd_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], SD_MAGIC
    jne     .Lsd_de_no
    mov     edi, dword ptr [rbx + 4]
    cmp     edi, SD_MAX
    ja      .Lsd_de_no
    call    scaffold_distance_create
    jmp     .Lsd_de_ret
.Lsd_de_no:
    xor     eax, eax
.Lsd_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
