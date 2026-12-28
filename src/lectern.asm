.intel_syntax noprefix

# ---------------------------------------------------------------------------
# lectern.asm — 讲台方块实体（书、页码、翻页）
#
# 内存结构（24 字节）：
#   +0  has_book    dword 0/1
#   +4  page        dword 0..total-1
#   +8  book_item   dword 书物品 ID
#   +12 total_pages dword 1..100
#   +16 reserved    qword
#
# 线格式（32 字节）：
#   +0  magic dword = 'LCT1' = 0x3154434C
#   +4  has_book dword 0/1
#   +8  page dword
#   +12 book_item dword
#   +16 total_pages dword
#   +20 reserved 12B
#
# API：
#   lectern_create()
#   lectern_has_book(this) -> 1/0
#   lectern_set_book(this, item, total_pages 1..100) -> 1/0（已有书拒绝）
#   lectern_take_book(this) -> item（无书/ NULL=0/-1 约定：无书0 NULL=-1）
#   lectern_get_page / lectern_get_total_pages / lectern_get_book_item
#   lectern_set_page(this, page 0..total-1) -> 1/0
#   lectern_next_page(this) -> 1 有翻页 / 0 已在末页或无书
#   lectern_prev_page(this) -> 1 / 0
#   copy/equals/clear/serialize/deserialize
# ---------------------------------------------------------------------------

.set LC_HAS,   0
.set LC_PAGE,  4
.set LC_ITEM,  8
.set LC_TOTAL, 12
.set LC_SIZE,  24
.set LC_WIRE,  32
.set LC_MAGIC, 0x3154434C

.section .text

.global lectern_create
.type lectern_create, @function
lectern_create:
    sub     rsp, 8
    mov     edi, LC_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Llccr_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, LC_SIZE
    call    rt_memset
.Llccr_ret:
    add     rsp, 8
    ret

.global lectern_has_book
.type lectern_has_book, @function
lectern_has_book:
    test    rdi, rdi
    jz      .Llchb_no
    mov     eax, dword ptr [rdi + LC_HAS]
    ret
.Llchb_no:
    xor     eax, eax
    ret

.global lectern_set_book
.type lectern_set_book, @function
lectern_set_book:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llcset_ret
    cmp     dword ptr [rdi + LC_HAS], 0
    jne     .Llcset_ret
    test    esi, esi
    jle     .Llcset_ret
    test    edx, edx
    jle     .Llcset_ret
    cmp     edx, 100
    jg      .Llcset_ret
    mov     dword ptr [rdi + LC_HAS], 1
    mov     dword ptr [rdi + LC_PAGE], 0
    mov     dword ptr [rdi + LC_ITEM], esi
    mov     dword ptr [rdi + LC_TOTAL], edx
    mov     eax, 1
.Llcset_ret:
    ret

.global lectern_take_book
.type lectern_take_book, @function
lectern_take_book:
    test    rdi, rdi
    jz      .Llctake_null
    cmp     dword ptr [rdi + LC_HAS], 1
    jne     .Llctake_empty
    mov     eax, dword ptr [rdi + LC_ITEM]
    mov     dword ptr [rdi + LC_HAS], 0
    mov     dword ptr [rdi + LC_PAGE], 0
    mov     dword ptr [rdi + LC_ITEM], 0
    mov     dword ptr [rdi + LC_TOTAL], 0
    ret
.Llctake_empty:
    xor     eax, eax
    ret
.Llctake_null:
    mov     eax, -1
    ret

.global lectern_get_page
.type lectern_get_page, @function
lectern_get_page:
    test    rdi, rdi
    jz      .Llcgp_bad
    mov     eax, dword ptr [rdi + LC_PAGE]
    ret
.Llcgp_bad:
    mov     eax, -1
    ret

.global lectern_get_total_pages
.type lectern_get_total_pages, @function
lectern_get_total_pages:
    test    rdi, rdi
    jz      .Llcgt_bad
    mov     eax, dword ptr [rdi + LC_TOTAL]
    ret
.Llcgt_bad:
    mov     eax, -1
    ret

.global lectern_get_book_item
.type lectern_get_book_item, @function
lectern_get_book_item:
    test    rdi, rdi
    jz      .Llcgi_bad
    mov     eax, dword ptr [rdi + LC_ITEM]
    ret
.Llcgi_bad:
    mov     eax, -1
    ret

.global lectern_set_page
.type lectern_set_page, @function
lectern_set_page:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llcsp_ret
    cmp     dword ptr [rdi + LC_HAS], 1
    jne     .Llcsp_ret
    test    esi, esi
    js      .Llcsp_ret
    cmp     esi, dword ptr [rdi + LC_TOTAL]
    jge     .Llcsp_ret
    mov     dword ptr [rdi + LC_PAGE], esi
    mov     eax, 1
.Llcsp_ret:
    ret

.global lectern_next_page
.type lectern_next_page, @function
lectern_next_page:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llcnp_ret
    cmp     dword ptr [rdi + LC_HAS], 1
    jne     .Llcnp_ret
    mov     ecx, dword ptr [rdi + LC_PAGE]
    inc     ecx
    cmp     ecx, dword ptr [rdi + LC_TOTAL]
    jge     .Llcnp_ret
    mov     dword ptr [rdi + LC_PAGE], ecx
    mov     eax, 1
.Llcnp_ret:
    ret

.global lectern_prev_page
.type lectern_prev_page, @function
lectern_prev_page:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llcpv_ret
    cmp     dword ptr [rdi + LC_HAS], 1
    jne     .Llcpv_ret
    mov     ecx, dword ptr [rdi + LC_PAGE]
    test    ecx, ecx
    jle     .Llcpv_ret
    dec     ecx
    mov     dword ptr [rdi + LC_PAGE], ecx
    mov     eax, 1
.Llcpv_ret:
    ret

.global lectern_copy
.type lectern_copy, @function
lectern_copy:
    test    rdi, rdi
    jz      .Llccp_bad
    test    rsi, rsi
    jz      .Llccp_bad
    mov     edx, LC_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Llccp_bad:
    xor     eax, eax
    ret

.global lectern_equals
.type lectern_equals, @function
lectern_equals:
    cmp     rdi, rsi
    je      .Llceq_yes
    test    rdi, rdi
    jz      .Llceq_no
    test    rsi, rsi
    jz      .Llceq_no
    mov     eax, dword ptr [rdi + LC_HAS]
    cmp     eax, dword ptr [rsi + LC_HAS]
    jne     .Llceq_no
    mov     eax, dword ptr [rdi + LC_PAGE]
    cmp     eax, dword ptr [rsi + LC_PAGE]
    jne     .Llceq_no
    mov     eax, dword ptr [rdi + LC_ITEM]
    cmp     eax, dword ptr [rsi + LC_ITEM]
    jne     .Llceq_no
    mov     eax, dword ptr [rdi + LC_TOTAL]
    cmp     eax, dword ptr [rsi + LC_TOTAL]
    jne     .Llceq_no
.Llceq_yes:
    mov     eax, 1
    ret
.Llceq_no:
    xor     eax, eax
    ret

.global lectern_clear
.type lectern_clear, @function
lectern_clear:
    test    rdi, rdi
    jz      .Llccl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     qword ptr [rdi + 16], 0
.Llccl_ret:
    ret

.global lectern_serialize
.type lectern_serialize, @function
lectern_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llcser_ret
    test    rsi, rsi
    jz      .Llcser_ret
    cmp     edx, LC_WIRE
    jl      .Llcser_ret
    mov     ecx, dword ptr [rdi + LC_HAS]
    cmp     ecx, 1
    ja      .Llcser_ret
    mov     r8d, dword ptr [rdi + LC_PAGE]
    mov     r9d, dword ptr [rdi + LC_ITEM]
    mov     r10d, dword ptr [rdi + LC_TOTAL]
    test    ecx, ecx
    jz      .Llcser_empty
    test    r9d, r9d
    jle     .Llcser_ret
    test    r10d, r10d
    jle     .Llcser_ret
    cmp     r10d, 100
    jg      .Llcser_ret
    test    r8d, r8d
    js      .Llcser_ret
    cmp     r8d, r10d
    jge     .Llcser_ret
    jmp     .Llcser_ok
.Llcser_empty:
    test    r8d, r8d
    jnz     .Llcser_ret
    test    r9d, r9d
    jnz     .Llcser_ret
    test    r10d, r10d
    jnz     .Llcser_ret
.Llcser_ok:
    mov     dword ptr [rsi + 0], LC_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], r8d
    mov     dword ptr [rsi + 12], r9d
    mov     dword ptr [rsi + 16], r10d
    mov     dword ptr [rsi + 20], 0
    mov     qword ptr [rsi + 24], 0
    mov     eax, LC_WIRE
.Llcser_ret:
    ret

.global lectern_deserialize
.type lectern_deserialize, @function
lectern_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Llcd_ret
    cmp     esi, LC_WIRE
    jl      .Llcd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], LC_MAGIC
    jne     .Llcd_no
    mov     r12d, dword ptr [rbx + 4]
    cmp     r12d, 1
    ja      .Llcd_no
    mov     ecx, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    mov     r8d, dword ptr [rbx + 16]
    test    r12d, r12d
    jz      .Llcd_empty
    test    edx, edx
    jle     .Llcd_no
    test    r8d, r8d
    jle     .Llcd_no
    cmp     r8d, 100
    jg      .Llcd_no
    test    ecx, ecx
    js      .Llcd_no
    cmp     ecx, r8d
    jge     .Llcd_no
    jmp     .Llcd_ok
.Llcd_empty:
    test    ecx, ecx
    jnz     .Llcd_no
    test    edx, edx
    jnz     .Llcd_no
    test    r8d, r8d
    jnz     .Llcd_no
.Llcd_ok:
    call    lectern_create
    test    rax, rax
    jz      .Llcd_ret
    mov     dword ptr [rax + LC_HAS], r12d
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + LC_PAGE], ecx
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [rax + LC_ITEM], ecx
    mov     ecx, dword ptr [rbx + 16]
    mov     dword ptr [rax + LC_TOTAL], ecx
    jmp     .Llcd_ret
.Llcd_no:
    xor     eax, eax
.Llcd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
