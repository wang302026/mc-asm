.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 20 - Composter (levels 0..8)
#
# Composter (8 bytes):
#   +0 level dword 0..8
#   +4 reserved dword 0
#
# Wire (16 bytes):
#   +0 magic 0x31504D43 ("CMP1")
#   +4 level
#   +8 reserved 8 bytes zero
#
# API:
#   composter_create() -> ptr
#   composter_level(rdi) -> eax / -1
#   composter_add(rdi, esi chance 1..100, edx roll 0..99) -> 1 / 0 / -1
#   composter_extract(rdi) -> 1 harvested / 0 not ready / -1 invalid
#   composter_is_ready(rdi) -> 1 / 0 / -1
#   composter_copy(rdi dst, rsi src) -> 1/0
#   composter_equals(rdi, rsi) -> 1/0
#   composter_clear(rdi) -> void
#   composter_serialize(rdi, rsi out, edx cap) -> 16/0
#   composter_deserialize(rdi buf, rsi len) -> rax ptr / 0
# ---------------------------------------------------------------------------

.equ CMP_LEVEL, 0
.equ CMP_BYTES, 8
.equ CMP_WIRE, 16

.section .text

.global composter_create
.type composter_create, @function
composter_create:
    sub     rsp, 8
    mov     edi, CMP_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lccr_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, CMP_BYTES
    call    rt_memset
.Lccr_ret:
    add     rsp, 8
    ret

.global composter_level
.type composter_level, @function
composter_level:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lclv_ret
    mov     eax, dword ptr [rdi + CMP_LEVEL]
.Lclv_ret:
    ret

.global composter_add
.type composter_add, @function
# rdi=composter, esi=chance 1..100, edx=roll 0..99 -> 1 increased, 0 no, -1 invalid/full
composter_add:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lca_ret
    cmp     esi, 1
    jb      .Lca_ret
    cmp     esi, 100
    ja      .Lca_ret
    test    edx, edx
    js      .Lca_ret
    cmp     edx, 99
    ja      .Lca_ret
    mov     ecx, dword ptr [rdi + CMP_LEVEL]
    cmp     ecx, 8
    ja      .Lca_ret
    cmp     ecx, 8
    je      .Lca_full
    cmp     edx, esi
    jb      .Lca_inc
    xor     eax, eax
    ret
.Lca_inc:
    inc     ecx
    mov     dword ptr [rdi + CMP_LEVEL], ecx
    mov     eax, 1
    ret
.Lca_full:
    xor     eax, eax
.Lca_ret:
    ret

.global composter_is_ready
.type composter_is_ready, @function
composter_is_ready:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lcir_ret
    mov     ecx, dword ptr [rdi + CMP_LEVEL]
    cmp     ecx, 8
    ja      .Lcir_ret
    xor     eax, eax
    cmp     ecx, 8
    sete    al
.Lcir_ret:
    ret

.global composter_extract
.type composter_extract, @function
# rdi=composter -> 1 harvested & reset, 0 not ready, -1 invalid
composter_extract:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lce_ret
    mov     ecx, dword ptr [rdi + CMP_LEVEL]
    cmp     ecx, 8
    ja      .Lce_ret
    cmp     ecx, 8
    jne     .Lce_no
    mov     dword ptr [rdi + CMP_LEVEL], 0
    mov     eax, 1
    ret
.Lce_no:
    xor     eax, eax
.Lce_ret:
    ret

# internal validate -> eax 1/0
.type composter_validate, @function
composter_validate:
    test    rdi, rdi
    jz      .Lcv_bad
    cmp     dword ptr [rdi + CMP_LEVEL], 8
    ja      .Lcv_bad
    cmp     dword ptr [rdi + 4], 0
    jne     .Lcv_bad
    mov     eax, 1
    ret
.Lcv_bad:
    xor     eax, eax
    ret

.global composter_copy
.type composter_copy, @function
# rdi=dst, rsi=src -> 1/0
composter_copy:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lccp_ret
    test    rsi, rsi
    jz      .Lccp_ret
    cmp     rdi, rsi
    je      .Lccp_one
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     rdi, rsi
    call    composter_validate
    test    eax, eax
    jz      .Lccp_bad2
    mov     eax, dword ptr [r12 + CMP_LEVEL]
    mov     dword ptr [rbx + CMP_LEVEL], eax
    mov     dword ptr [rbx + 4], 0
    mov     eax, 1
.Lccp_bad2:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lccp_one:
    mov     eax, 1
.Lccp_ret:
    ret

.global composter_equals
.type composter_equals, @function
composter_equals:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lceq_ret
    test    rsi, rsi
    jz      .Lceq_ret
    mov     ecx, dword ptr [rdi + CMP_LEVEL]
    cmp     ecx, dword ptr [rsi + CMP_LEVEL]
    jne     .Lceq_ret
    mov     eax, 1
.Lceq_ret:
    ret

.global composter_clear
.type composter_clear, @function
composter_clear:
    test    rdi, rdi
    jz      .Lccl_ret
    mov     qword ptr [rdi], 0
.Lccl_ret:
    ret

.global composter_serialize
.type composter_serialize, @function
# rdi=comp, rsi=out, edx=cap -> 16/0
composter_serialize:
    push    rbx
    push    rbp
    push    r12
    mov     rbx, rdi
    mov     rbp, rsi
    mov     r12d, edx
    xor     eax, eax
    test    rbx, rbx
    jz      .Lcser_ret
    test    rbp, rbp
    jz      .Lcser_ret
    cmp     r12d, CMP_WIRE
    jb      .Lcser_ret
    mov     rdi, rbx
    call    composter_validate
    test    eax, eax
    jz      .Lcser_bad
    mov     rdi, rbp
    xor     esi, esi
    mov     edx, CMP_WIRE
    call    rt_memset
    mov     dword ptr [rbp], 0x31504D43
    mov     eax, dword ptr [rbx + CMP_LEVEL]
    mov     dword ptr [rbp + 4], eax
    mov     eax, CMP_WIRE
    jmp     .Lcser_ret
.Lcser_bad:
    xor     eax, eax
.Lcser_ret:
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global composter_deserialize
.type composter_deserialize, @function
# rdi=buf, rsi=len -> rax composter or 0
composter_deserialize:
    push    rbx
    push    rbp
    push    r12
    mov     rbx, rdi
    mov     rbp, rsi
    xor     eax, eax
    test    rbx, rbx
    jz      .Lcde_ret
    cmp     rbp, CMP_WIRE
    jb      .Lcde_ret
    cmp     dword ptr [rbx], 0x31504D43
    jne     .Lcde_ret
    cmp     dword ptr [rbx + 4], 8
    ja      .Lcde_bad
    mov     edi, CMP_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lcde_ret
    mov     r12, rax
    mov     rdi, r12
    xor     esi, esi
    mov     edx, CMP_BYTES
    call    rt_memset
    mov     eax, dword ptr [rbx + 4]
    mov     dword ptr [r12 + CMP_LEVEL], eax
    mov     dword ptr [r12 + 4], 0
    mov     rax, r12
    jmp     .Lcde_ret
.Lcde_bad:
    xor     eax, eax
.Lcde_ret:
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
