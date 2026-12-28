.intel_syntax noprefix

# ---------------------------------------------------------------------------
# written_book.asm — 成书元数据（页数、代次、解析状态、作者、标题哈希）
#
# 内存结构（24 字节）：
#   +0  page_count  dword 1..100
#   +4  generation  dword 0..3（0 原版 1 副本 2 副本的副本 3 破损）
#   +8  resolved    dword 0/1
#   +12 author_id   dword >=0（0 未知）
#   +16 title_hash  dword 任意
#   +20 reserved    dword
#
# 线格式（32 字节）：
#   +0  magic dword = 'WBK1' = 0x314B4257
#   +4  page_count
#   +8  generation
#   +12 resolved
#   +16 author_id
#   +20 title_hash
#   +24 reserved qword
#
# API：
#   written_book_create()
#   written_book_set_pages(this, 1..100) / get_pages
#   written_book_set_generation(this, 0..3) / get_generation
#   written_book_set_resolved(this, 0/1) / is_resolved
#   written_book_set_author(this, id>=0) / get_author
#   written_book_set_title_hash(this, h) / get_title_hash
#   written_book_copy_to(this) -> generation+1（<=3 成功返回1；已是3返回0）
#   copy/equals/clear/serialize/deserialize
# ---------------------------------------------------------------------------

.set WB_PAGES, 0
.set WB_GEN,   4
.set WB_RES,   8
.set WB_AUTH,  12
.set WB_HASH,  16
.set WB_SIZE,  24
.set WB_WIRE,  32
.set WB_MAGIC, 0x314B4257

.section .text

.global written_book_create
.type written_book_create, @function
written_book_create:
    sub     rsp, 8
    mov     edi, WB_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lwbcr_ret
    mov     dword ptr [rax + WB_PAGES], 1
    mov     dword ptr [rax + WB_GEN], 0
    mov     dword ptr [rax + WB_RES], 0
    mov     dword ptr [rax + WB_AUTH], 0
    mov     dword ptr [rax + WB_HASH], 0
    mov     dword ptr [rax + 20], 0
.Lwbcr_ret:
    add     rsp, 8
    ret

.global written_book_set_pages
.type written_book_set_pages, @function
written_book_set_pages:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwbsp_ret
    cmp     esi, 1
    jl      .Lwbsp_ret
    cmp     esi, 100
    jg      .Lwbsp_ret
    mov     dword ptr [rdi + WB_PAGES], esi
    mov     eax, 1
.Lwbsp_ret:
    ret

.global written_book_get_pages
.type written_book_get_pages, @function
written_book_get_pages:
    test    rdi, rdi
    jz      .Lwbgp_bad
    mov     eax, dword ptr [rdi + WB_PAGES]
    ret
.Lwbgp_bad:
    mov     eax, -1
    ret

.global written_book_set_generation
.type written_book_set_generation, @function
written_book_set_generation:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwbsg_ret
    cmp     esi, 3
    ja      .Lwbsg_ret
    mov     dword ptr [rdi + WB_GEN], esi
    mov     eax, 1
.Lwbsg_ret:
    ret

.global written_book_get_generation
.type written_book_get_generation, @function
written_book_get_generation:
    test    rdi, rdi
    jz      .Lwbgg_bad
    mov     eax, dword ptr [rdi + WB_GEN]
    ret
.Lwbgg_bad:
    mov     eax, -1
    ret

.global written_book_set_resolved
.type written_book_set_resolved, @function
written_book_set_resolved:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwbsr_ret
    cmp     esi, 1
    ja      .Lwbsr_ret
    mov     dword ptr [rdi + WB_RES], esi
    mov     eax, 1
.Lwbsr_ret:
    ret

.global written_book_is_resolved
.type written_book_is_resolved, @function
written_book_is_resolved:
    test    rdi, rdi
    jz      .Lwbir_no
    mov     eax, dword ptr [rdi + WB_RES]
    ret
.Lwbir_no:
    xor     eax, eax
    ret

.global written_book_set_author
.type written_book_set_author, @function
written_book_set_author:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwbsa_ret
    test    esi, esi
    js      .Lwbsa_ret
    mov     dword ptr [rdi + WB_AUTH], esi
    mov     eax, 1
.Lwbsa_ret:
    ret

.global written_book_get_author
.type written_book_get_author, @function
written_book_get_author:
    test    rdi, rdi
    jz      .Lwbga_bad
    mov     eax, dword ptr [rdi + WB_AUTH]
    ret
.Lwbga_bad:
    mov     eax, -1
    ret

.global written_book_set_title_hash
.type written_book_set_title_hash, @function
written_book_set_title_hash:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwbst_ret
    mov     dword ptr [rdi + WB_HASH], esi
    mov     eax, 1
.Lwbst_ret:
    ret

.global written_book_get_title_hash
.type written_book_get_title_hash, @function
written_book_get_title_hash:
    test    rdi, rdi
    jz      .Lwbgt_bad
    mov     eax, dword ptr [rdi + WB_HASH]
    ret
.Lwbgt_bad:
    mov     eax, -1
    ret

.global written_book_copy_to
.type written_book_copy_to, @function
written_book_copy_to:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwbct_ret
    mov     ecx, dword ptr [rdi + WB_GEN]
    cmp     ecx, 3
    jae     .Lwbct_ret
    inc     ecx
    mov     dword ptr [rdi + WB_GEN], ecx
    mov     eax, 1
.Lwbct_ret:
    ret

.global written_book_copy
.type written_book_copy, @function
written_book_copy:
    test    rdi, rdi
    jz      .Lwbcp_bad
    test    rsi, rsi
    jz      .Lwbcp_bad
    mov     edx, WB_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lwbcp_bad:
    xor     eax, eax
    ret

.global written_book_equals
.type written_book_equals, @function
written_book_equals:
    cmp     rdi, rsi
    je      .Lwbeq_yes
    test    rdi, rdi
    jz      .Lwbeq_no
    test    rsi, rsi
    jz      .Lwbeq_no
    mov     eax, dword ptr [rdi + WB_PAGES]
    cmp     eax, dword ptr [rsi + WB_PAGES]
    jne     .Lwbeq_no
    mov     eax, dword ptr [rdi + WB_GEN]
    cmp     eax, dword ptr [rsi + WB_GEN]
    jne     .Lwbeq_no
    mov     eax, dword ptr [rdi + WB_RES]
    cmp     eax, dword ptr [rsi + WB_RES]
    jne     .Lwbeq_no
    mov     eax, dword ptr [rdi + WB_AUTH]
    cmp     eax, dword ptr [rsi + WB_AUTH]
    jne     .Lwbeq_no
    mov     eax, dword ptr [rdi + WB_HASH]
    cmp     eax, dword ptr [rsi + WB_HASH]
    jne     .Lwbeq_no
.Lwbeq_yes:
    mov     eax, 1
    ret
.Lwbeq_no:
    xor     eax, eax
    ret

.global written_book_clear
.type written_book_clear, @function
written_book_clear:
    test    rdi, rdi
    jz      .Lwbcl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     qword ptr [rdi + 16], 0
.Lwbcl_ret:
    ret

.global written_book_serialize
.type written_book_serialize, @function
written_book_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwbser_ret
    test    rsi, rsi
    jz      .Lwbser_ret
    cmp     edx, WB_WIRE
    jl      .Lwbser_ret
    mov     ecx, dword ptr [rdi + WB_PAGES]
    cmp     ecx, 1
    jl      .Lwbser_ret
    cmp     ecx, 100
    jg      .Lwbser_ret
    mov     r8d, dword ptr [rdi + WB_GEN]
    cmp     r8d, 3
    ja      .Lwbser_ret
    mov     r9d, dword ptr [rdi + WB_RES]
    cmp     r9d, 1
    ja      .Lwbser_ret
    mov     r10d, dword ptr [rdi + WB_AUTH]
    test    r10d, r10d
    js      .Lwbser_ret
    mov     r11d, dword ptr [rdi + WB_HASH]
    mov     dword ptr [rsi + 0], WB_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], r8d
    mov     dword ptr [rsi + 12], r9d
    mov     dword ptr [rsi + 16], r10d
    mov     dword ptr [rsi + 20], r11d
    mov     qword ptr [rsi + 24], 0
    mov     eax, WB_WIRE
.Lwbser_ret:
    ret

.global written_book_deserialize
.type written_book_deserialize, @function
written_book_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwbd_ret
    cmp     esi, WB_WIRE
    jl      .Lwbd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], WB_MAGIC
    jne     .Lwbd_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, 1
    jl      .Lwbd_no
    cmp     ecx, 100
    jg      .Lwbd_no
    mov     edx, dword ptr [rbx + 8]
    cmp     edx, 3
    ja      .Lwbd_no
    mov     r8d, dword ptr [rbx + 12]
    cmp     r8d, 1
    ja      .Lwbd_no
    cmp     dword ptr [rbx + 16], 0
    jl      .Lwbd_no
    call    written_book_create
    test    rax, rax
    jz      .Lwbd_ret
    mov     r12, rax
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [r12 + WB_PAGES], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [r12 + WB_GEN], ecx
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [r12 + WB_RES], ecx
    mov     ecx, dword ptr [rbx + 16]
    mov     dword ptr [r12 + WB_AUTH], ecx
    mov     ecx, dword ptr [rbx + 20]
    mov     dword ptr [r12 + WB_HASH], ecx
    mov     rax, r12
    jmp     .Lwbd_ret
.Lwbd_no:
    xor     eax, eax
.Lwbd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
