.intel_syntax noprefix

# ---------------------------------------------------------------------------
# shulker_peek.asm — 潜影贝开合与探出高度 0..100
#
# 内存结构（16 字节）：
#   +0 peek   dword 0..100（探出进度）
#   +4 closed dword 0/1（1 闭合，0 打开）
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   shulker_peek_create(closed 0/1) -> 越界 NULL；peek0
#   get_peek / is_closed（NULL -1） / is_open（peek==100；NULL 0）
#   open: closed==1 -> closed=0 返回 1；否则 0
#   close: closed==0 -> closed=1 返回 1；否则 0
#   tick: closed==1: peek>0 -> peek--，返回 0；否则 0
#          closed==0: peek<100 -> peek++，升到 100 返回 1；否则 0
#          NULL -1
#   reset(this): peek0、closed1（等价新建闭合）返回 1；NULL 0
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'SHK1' = 0x314B4853
#   +4 peek, +8 closed, +12 reserved, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set SP_PEEK, 0
.set SP_CLOSED, 4
.set SP_SIZE, 16
.set SP_WIRE, 24
.set SP_MAGIC, 0x314B4853
.set SP_MAX, 100

.section .text

.global shulker_peek_create
.type shulker_peek_create, @function
shulker_peek_create:
    cmp     edi, 1
    ja      .Lsp_cr_bad
    push    rbx
    push    r12
    push    r13
    mov     ebx, edi
    mov     edi, SP_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lsp_cr_pop
    mov     dword ptr [rax + SP_PEEK], 0
    mov     dword ptr [rax + SP_CLOSED], ebx
    mov     dword ptr [rax + 8], 0
    mov     dword ptr [rax + 12], 0
.Lsp_cr_pop:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lsp_cr_bad:
    xor     eax, eax
    ret

.global shulker_peek_get_peek
.type shulker_peek_get_peek, @function
shulker_peek_get_peek:
    test    rdi, rdi
    jz      .Lsp_bad
    mov     eax, dword ptr [rdi + SP_PEEK]
    ret
.Lsp_bad:
    mov     eax, -1
    ret

.global shulker_peek_is_closed
.type shulker_peek_is_closed, @function
shulker_peek_is_closed:
    test    rdi, rdi
    jz      .Lsp_bad
    mov     eax, dword ptr [rdi + SP_CLOSED]
    ret

.global shulker_peek_is_open
.type shulker_peek_is_open, @function
shulker_peek_is_open:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsp_io_ret
    cmp     dword ptr [rdi + SP_PEEK], SP_MAX
    jne     .Lsp_io_ret
    mov     eax, 1
.Lsp_io_ret:
    ret

.global shulker_peek_open
.type shulker_peek_open, @function
shulker_peek_open:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsp_op_ret
    cmp     dword ptr [rdi + SP_CLOSED], 0
    je      .Lsp_op_ret
    mov     dword ptr [rdi + SP_CLOSED], 0
    mov     eax, 1
.Lsp_op_ret:
    ret

.global shulker_peek_close
.type shulker_peek_close, @function
shulker_peek_close:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsp_cl_ret
    cmp     dword ptr [rdi + SP_CLOSED], 0
    jne     .Lsp_cl_ret
    mov     dword ptr [rdi + SP_CLOSED], 1
    mov     eax, 1
.Lsp_cl_ret:
    ret

.global shulker_peek_tick
.type shulker_peek_tick, @function
shulker_peek_tick:
    test    rdi, rdi
    jz      .Lsp_tk_null
    cmp     dword ptr [rdi + SP_CLOSED], 0
    je      .Lsp_tk_open
    mov     eax, dword ptr [rdi + SP_PEEK]
    test    eax, eax
    jz      .Lsp_tk_zero
    dec     eax
    mov     dword ptr [rdi + SP_PEEK], eax
    xor     eax, eax
    ret
.Lsp_tk_open:
    mov     eax, dword ptr [rdi + SP_PEEK]
    cmp     eax, SP_MAX
    jae     .Lsp_tk_zero
    inc     eax
    mov     dword ptr [rdi + SP_PEEK], eax
    cmp     eax, SP_MAX
    je      .Lsp_tk_full
    xor     eax, eax
    ret
.Lsp_tk_full:
    mov     eax, 1
    ret
.Lsp_tk_zero:
    xor     eax, eax
    ret
.Lsp_tk_null:
    mov     eax, -1
    ret

.global shulker_peek_reset
.type shulker_peek_reset, @function
shulker_peek_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsp_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     dword ptr [rdi + SP_CLOSED], 1
    mov     eax, 1
.Lsp_rs_ret:
    ret

.global shulker_peek_copy
.type shulker_peek_copy, @function
shulker_peek_copy:
    test    rdi, rdi
    jz      .Lsp_cp_bad
    test    rsi, rsi
    jz      .Lsp_cp_bad
    mov     edx, SP_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lsp_cp_bad:
    xor     eax, eax
    ret

.global shulker_peek_equals
.type shulker_peek_equals, @function
shulker_peek_equals:
    cmp     rdi, rsi
    je      .Lsp_eq_yes
    test    rdi, rdi
    jz      .Lsp_eq_no
    test    rsi, rsi
    jz      .Lsp_eq_no
    mov     eax, dword ptr [rdi + SP_PEEK]
    cmp     eax, dword ptr [rsi + SP_PEEK]
    jne     .Lsp_eq_no
    mov     eax, dword ptr [rdi + SP_CLOSED]
    cmp     eax, dword ptr [rsi + SP_CLOSED]
    jne     .Lsp_eq_no
.Lsp_eq_yes:
    mov     eax, 1
    ret
.Lsp_eq_no:
    xor     eax, eax
    ret

.global shulker_peek_clear
.type shulker_peek_clear, @function
shulker_peek_clear:
    test    rdi, rdi
    jz      .Lsp_clr_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lsp_clr_ret:
    ret

# edi=peek, esi=closed -> eax 1/0
.type sp_fields_valid, @function
sp_fields_valid:
    cmp     edi, SP_MAX
    ja      .Lsp_fv_bad
    cmp     esi, 1
    ja      .Lsp_fv_bad
    mov     eax, 1
    ret
.Lsp_fv_bad:
    xor     eax, eax
    ret

.global shulker_peek_serialize
.type shulker_peek_serialize, @function
shulker_peek_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsp_ser_ret
    test    rsi, rsi
    jz      .Lsp_ser_ret
    cmp     edx, SP_WIRE
    jl      .Lsp_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + SP_PEEK]
    mov     esi, dword ptr [rbx + SP_CLOSED]
    call    sp_fields_valid
    test    eax, eax
    jz      .Lsp_ser_bad
    mov     dword ptr [r12 + 0], SP_MAGIC
    mov     eax, dword ptr [rbx + SP_PEEK]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + SP_CLOSED]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, SP_WIRE
    jmp     .Lsp_ser_pop
.Lsp_ser_bad:
    xor     eax, eax
.Lsp_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lsp_ser_ret:
    ret

.global shulker_peek_deserialize
.type shulker_peek_deserialize, @function
shulker_peek_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsp_de_ret
    cmp     esi, SP_WIRE
    jl      .Lsp_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], SP_MAGIC
    jne     .Lsp_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    sp_fields_valid
    test    eax, eax
    jz      .Lsp_de_no
    mov     edi, dword ptr [rbx + 8]
    call    shulker_peek_create
    test    rax, rax
    jz      .Lsp_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + SP_PEEK], ecx
    jmp     .Lsp_de_ret
.Lsp_de_no:
    xor     eax, eax
.Lsp_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
