.intel_syntax noprefix

# ---------------------------------------------------------------------------
# lightning_bolt.asm — 闪电实体（坐标 + 剩余存活 0..2 tick + 仅视觉标志）
#
# 内存结构（24 字节）：
#   +0  x           dword
#   +4  y           dword
#   +8  z           dword
#   +12 life_ticks  dword 0..2（创建时为 2）
#   +16 visual_only dword 0/1
#   +20 reserved    dword 0
#
# API：
#   lightning_bolt_create(x, y, z, visual 0/1) -> ptr / NULL
#   get_x / get_y / get_z / get_life_ticks / is_visual_only（NULL -1；is_visual_only NULL 0）
#   tick(): life>0 则减 1 返回新值；已为 0 返回 0；NULL -1
#   is_alive(): life>0 返回 1，NULL 0
#   copy/equals/clear/serialize/deserialize
#
# 线格式（32 字节）：
#   +0 magic dword = 'LTB1' = 0x3142544C
#   +4 x, +8 y, +12 z, +16 life_ticks, +20 visual_only, +24 reserved qword 0
# ---------------------------------------------------------------------------

.set LB_X, 0
.set LB_Y, 4
.set LB_Z, 8
.set LB_LIFE, 12
.set LB_VIS, 16
.set LB_SIZE, 24
.set LB_WIRE, 32
.set LB_MAGIC, 0x3142544C
.set LB_LIFE_START, 2

.section .text

.global lightning_bolt_create
.type lightning_bolt_create, @function
lightning_bolt_create:
    xor     eax, eax
    cmp     ecx, 1
    ja      .Llbcr_ret
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r12d, edi
    mov     r13d, esi
    mov     r14d, edx
    mov     r15d, ecx
    mov     edi, LB_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Llbcr_pop
    mov     dword ptr [rax + LB_X], r12d
    mov     dword ptr [rax + LB_Y], r13d
    mov     dword ptr [rax + LB_Z], r14d
    mov     dword ptr [rax + LB_LIFE], LB_LIFE_START
    mov     dword ptr [rax + LB_VIS], r15d
    mov     dword ptr [rax + 20], 0
.Llbcr_pop:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
.Llbcr_ret:
    ret

.global lightning_bolt_get_x
.type lightning_bolt_get_x, @function
lightning_bolt_get_x:
    test    rdi, rdi
    jz      .Llbgx_bad
    mov     eax, dword ptr [rdi + LB_X]
    ret
.Llbgx_bad:
    mov     eax, -1
    ret

.global lightning_bolt_get_y
.type lightning_bolt_get_y, @function
lightning_bolt_get_y:
    test    rdi, rdi
    jz      .Llbgy_bad
    mov     eax, dword ptr [rdi + LB_Y]
    ret
.Llbgy_bad:
    mov     eax, -1
    ret

.global lightning_bolt_get_z
.type lightning_bolt_get_z, @function
lightning_bolt_get_z:
    test    rdi, rdi
    jz      .Llbgz_bad
    mov     eax, dword ptr [rdi + LB_Z]
    ret
.Llbgz_bad:
    mov     eax, -1
    ret

.global lightning_bolt_get_life_ticks
.type lightning_bolt_get_life_ticks, @function
lightning_bolt_get_life_ticks:
    test    rdi, rdi
    jz      .Llbgl_bad
    mov     eax, dword ptr [rdi + LB_LIFE]
    ret
.Llbgl_bad:
    mov     eax, -1
    ret

.global lightning_bolt_is_visual_only
.type lightning_bolt_is_visual_only, @function
lightning_bolt_is_visual_only:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llbiv_ret
    mov     eax, dword ptr [rdi + LB_VIS]
.Llbiv_ret:
    ret

.global lightning_bolt_tick
.type lightning_bolt_tick, @function
lightning_bolt_tick:
    test    rdi, rdi
    jz      .Llbtk_null
    mov     eax, dword ptr [rdi + LB_LIFE]
    test    eax, eax
    jle     .Llbtk_zero
    dec     eax
    mov     dword ptr [rdi + LB_LIFE], eax
    ret
.Llbtk_zero:
    xor     eax, eax
    ret
.Llbtk_null:
    mov     eax, -1
    ret

.global lightning_bolt_is_alive
.type lightning_bolt_is_alive, @function
lightning_bolt_is_alive:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llbia_ret
    cmp     dword ptr [rdi + LB_LIFE], 0
    jle     .Llbia_ret
    mov     eax, 1
.Llbia_ret:
    ret

.global lightning_bolt_copy
.type lightning_bolt_copy, @function
lightning_bolt_copy:
    test    rdi, rdi
    jz      .Llbcp_bad
    test    rsi, rsi
    jz      .Llbcp_bad
    mov     edx, LB_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Llbcp_bad:
    xor     eax, eax
    ret

.global lightning_bolt_equals
.type lightning_bolt_equals, @function
lightning_bolt_equals:
    cmp     rdi, rsi
    je      .Llbeq_yes
    test    rdi, rdi
    jz      .Llbeq_no
    test    rsi, rsi
    jz      .Llbeq_no
    mov     eax, dword ptr [rdi + LB_X]
    cmp     eax, dword ptr [rsi + LB_X]
    jne     .Llbeq_no
    mov     eax, dword ptr [rdi + LB_Y]
    cmp     eax, dword ptr [rsi + LB_Y]
    jne     .Llbeq_no
    mov     eax, dword ptr [rdi + LB_Z]
    cmp     eax, dword ptr [rsi + LB_Z]
    jne     .Llbeq_no
    mov     eax, dword ptr [rdi + LB_LIFE]
    cmp     eax, dword ptr [rsi + LB_LIFE]
    jne     .Llbeq_no
    mov     eax, dword ptr [rdi + LB_VIS]
    cmp     eax, dword ptr [rsi + LB_VIS]
    jne     .Llbeq_no
.Llbeq_yes:
    mov     eax, 1
    ret
.Llbeq_no:
    xor     eax, eax
    ret

.global lightning_bolt_clear
.type lightning_bolt_clear, @function
lightning_bolt_clear:
    test    rdi, rdi
    jz      .Llbcl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     qword ptr [rdi + 16], 0
.Llbcl_ret:
    ret

.global lightning_bolt_serialize
.type lightning_bolt_serialize, @function
lightning_bolt_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llbser_ret
    test    rsi, rsi
    jz      .Llbser_ret
    cmp     edx, LB_WIRE
    jl      .Llbser_ret
    mov     ecx, dword ptr [rdi + LB_LIFE]
    cmp     ecx, LB_LIFE_START
    ja      .Llbser_ret
    mov     r8d, dword ptr [rdi + LB_VIS]
    cmp     r8d, 1
    ja      .Llbser_ret
    mov     dword ptr [rsi + 0], LB_MAGIC
    mov     eax, dword ptr [rdi + LB_X]
    mov     dword ptr [rsi + 4], eax
    mov     eax, dword ptr [rdi + LB_Y]
    mov     dword ptr [rsi + 8], eax
    mov     eax, dword ptr [rdi + LB_Z]
    mov     dword ptr [rsi + 12], eax
    mov     dword ptr [rsi + 16], ecx
    mov     dword ptr [rsi + 20], r8d
    mov     qword ptr [rsi + 24], 0
    mov     eax, LB_WIRE
.Llbser_ret:
    ret

.global lightning_bolt_deserialize
.type lightning_bolt_deserialize, @function
lightning_bolt_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Llbd_ret
    cmp     esi, LB_WIRE
    jl      .Llbd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], LB_MAGIC
    jne     .Llbd_no
    mov     ecx, dword ptr [rbx + 16]
    cmp     ecx, LB_LIFE_START
    ja      .Llbd_no
    mov     ecx, dword ptr [rbx + 20]
    cmp     ecx, 1
    ja      .Llbd_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    mov     ecx, dword ptr [rbx + 20]
    call    lightning_bolt_create
    test    rax, rax
    jz      .Llbd_ret
    mov     ecx, dword ptr [rbx + 16]
    mov     dword ptr [rax + LB_LIFE], ecx
    jmp     .Llbd_ret
.Llbd_no:
    xor     eax, eax
.Llbd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
