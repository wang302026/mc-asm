.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 17 - Beacon pyramid / effect selection
#
# Beacon (16 bytes):
#   +0  tier dword 0..4
#   +4  primary dword 0..6 (0 = none)
#   +8  secondary dword 0..6 (0 = none, only tier 4 with primary set)
#   +12 reserved dword 0
#
# Effect thresholds:
#   1 speed         min tier 1
#   2 haste         min tier 1
#   3 resistance    min tier 2
#   4 jump_boost    min tier 2
#   5 strength      min tier 3
#   6 regeneration  min tier 4
#
# Wire (24 bytes):
#   +0  magic 0x314E4342 ("BCN1")
#   +4  tier
#   +8  primary
#   +12 secondary
#   +16 reserved 8 bytes zero
#
# API:
#   beacon_create() -> ptr
#   beacon_set_tier(rdi, esi 0..4) -> 1/0 (clears effects no longer allowed)
#   beacon_tier(rdi) -> eax / -1
#   beacon_effect_allowed(edi effect 1..6, esi tier 1..4) -> 1/0
#   beacon_set_primary(rdi, esi effect 0..6) -> 1/0
#   beacon_set_secondary(rdi, esi effect 0..6) -> 1/0
#   beacon_get_primary(rdi) -> eax / -1
#   beacon_get_secondary(rdi) -> eax / -1
#   beacon_pyramid_blocks(edi tier 0..4) -> 0,9,34,83,164 / -1
#   beacon_copy(rdi dst, rsi src) -> 1/0
#   beacon_equals(rdi, rsi) -> 1/0
#   beacon_clear(rdi) -> void
#   beacon_serialize(rdi, rsi out, edx cap) -> 24/0
#   beacon_deserialize(rdi buf, rsi len) -> rax beacon / 0
# ---------------------------------------------------------------------------

.equ BC_TIER, 0
.equ BC_PRIMARY, 4
.equ BC_SECONDARY, 8
.equ BC_BYTES, 16
.equ BC_WIRE, 24

.section .rodata
.align 4
beacon_min_tier:
    .long 0, 1, 1, 2, 2, 3, 4
beacon_pyramid_table:
    .long 0, 9, 34, 83, 164

.section .text

.global beacon_create
.type beacon_create, @function
beacon_create:
    sub     rsp, 8
    mov     edi, BC_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lbc_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, BC_BYTES
    call    rt_memset
.Lbc_ret:
    add     rsp, 8
    ret

.global beacon_effect_allowed
.type beacon_effect_allowed, @function
# edi=effect 1..6, esi=tier 1..4 -> 1/0
beacon_effect_allowed:
    xor     eax, eax
    cmp     edi, 1
    jb      .Lbea_ret
    cmp     edi, 6
    ja      .Lbea_ret
    cmp     esi, 1
    jb      .Lbea_ret
    cmp     esi, 4
    ja      .Lbea_ret
    lea     rdx, [rip + beacon_min_tier]
    mov     ecx, dword ptr [rdx + rdi*4]
    cmp     esi, ecx
    jl      .Lbea_ret
    mov     eax, 1
.Lbea_ret:
    ret

.global beacon_tier
.type beacon_tier, @function
beacon_tier:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lbt_ret
    mov     eax, dword ptr [rdi + BC_TIER]
.Lbt_ret:
    ret

.global beacon_set_tier
.type beacon_set_tier, @function
# rdi=beacon, esi=tier 0..4 -> 1/0
beacon_set_tier:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbst_ret
    cmp     esi, 4
    ja      .Lbst_ret
    test    esi, esi
    js      .Lbst_ret
    mov     dword ptr [rdi + BC_TIER], esi
    test    esi, esi
    jz      .Lbst_clear_all
    mov     edx, dword ptr [rdi + BC_PRIMARY]
    test    edx, edx
    jz      .Lbst_after_prim
    lea     r8, [rip + beacon_min_tier]
    mov     ecx, dword ptr [r8 + rdx*4]
    cmp     esi, ecx
    jge     .Lbst_after_prim
    mov     dword ptr [rdi + BC_PRIMARY], 0
    mov     dword ptr [rdi + BC_SECONDARY], 0
.Lbst_after_prim:
    cmp     esi, 4
    je      .Lbst_ok
    mov     dword ptr [rdi + BC_SECONDARY], 0
.Lbst_ok:
    mov     eax, 1
    ret
.Lbst_clear_all:
    mov     dword ptr [rdi + BC_PRIMARY], 0
    mov     dword ptr [rdi + BC_SECONDARY], 0
    mov     eax, 1
.Lbst_ret:
    ret

.global beacon_set_primary
.type beacon_set_primary, @function
# rdi=beacon, esi=effect 0..6 -> 1/0
beacon_set_primary:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    xor     eax, eax
    test    rbx, rbx
    jz      .Lbsp_ret
    test    r12d, r12d
    jz      .Lbsp_clear
    cmp     r12d, 6
    ja      .Lbsp_ret
    mov     edi, r12d
    mov     esi, dword ptr [rbx + BC_TIER]
    test    esi, esi
    jz      .Lbsp_ret
    call    beacon_effect_allowed
    test    eax, eax
    jz      .Lbsp_bad
    mov     dword ptr [rbx + BC_PRIMARY], r12d
    mov     eax, 1
    jmp     .Lbsp_ret
.Lbsp_clear:
    mov     dword ptr [rbx + BC_PRIMARY], 0
    mov     dword ptr [rbx + BC_SECONDARY], 0
    mov     eax, 1
    jmp     .Lbsp_ret
.Lbsp_bad:
    xor     eax, eax
.Lbsp_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global beacon_set_secondary
.type beacon_set_secondary, @function
# rdi=beacon, esi=effect 0..6 -> 1/0
beacon_set_secondary:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    xor     eax, eax
    test    rbx, rbx
    jz      .Lbss_ret
    test    r12d, r12d
    jz      .Lbss_clear
    cmp     r12d, 6
    ja      .Lbss_ret
    cmp     dword ptr [rbx + BC_TIER], 4
    jne     .Lbss_ret
    cmp     dword ptr [rbx + BC_PRIMARY], 0
    je      .Lbss_ret
    mov     edi, r12d
    mov     esi, 4
    call    beacon_effect_allowed
    test    eax, eax
    jz      .Lbss_bad
    mov     dword ptr [rbx + BC_SECONDARY], r12d
    mov     eax, 1
    jmp     .Lbss_ret
.Lbss_clear:
    mov     dword ptr [rbx + BC_SECONDARY], 0
    mov     eax, 1
    jmp     .Lbss_ret
.Lbss_bad:
    xor     eax, eax
.Lbss_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global beacon_get_primary
.type beacon_get_primary, @function
beacon_get_primary:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lbgp_ret
    mov     eax, dword ptr [rdi + BC_PRIMARY]
.Lbgp_ret:
    ret

.global beacon_get_secondary
.type beacon_get_secondary, @function
beacon_get_secondary:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lbgs_ret
    mov     eax, dword ptr [rdi + BC_SECONDARY]
.Lbgs_ret:
    ret

.global beacon_pyramid_blocks
.type beacon_pyramid_blocks, @function
# edi=tier 0..4 -> blocks or -1
beacon_pyramid_blocks:
    mov     eax, -1
    cmp     edi, 4
    ja      .Lbpb_ret
    test    edi, edi
    js      .Lbpb_ret
    lea     rdx, [rip + beacon_pyramid_table]
    mov     eax, dword ptr [rdx + rdi*4]
.Lbpb_ret:
    ret

# internal validate: rdi=beacon -> 1/0
.type beacon_validate, @function
beacon_validate:
    test    rdi, rdi
    jz      .Lbv_bad
    mov     ecx, dword ptr [rdi + BC_TIER]
    cmp     ecx, 4
    ja      .Lbv_bad
    mov     edx, dword ptr [rdi + BC_PRIMARY]
    cmp     edx, 6
    ja      .Lbv_bad
    mov     r8d, dword ptr [rdi + BC_SECONDARY]
    cmp     r8d, 6
    ja      .Lbv_bad
    cmp     dword ptr [rdi + 12], 0
    jne     .Lbv_bad
    # primary must be allowed for tier when nonzero
    test    edx, edx
    jz      .Lbv_sec
    test    ecx, ecx
    jz      .Lbv_bad
    lea     r9, [rip + beacon_min_tier]
    mov     eax, dword ptr [r9 + rdx*4]
    cmp     ecx, eax
    jl      .Lbv_bad
.Lbv_sec:
    test    r8d, r8d
    jz      .Lbv_ok
    cmp     ecx, 4
    jne     .Lbv_bad
    test    edx, edx
    jz      .Lbv_bad
.Lbv_ok:
    mov     eax, 1
    ret
.Lbv_bad:
    xor     eax, eax
    ret

.global beacon_copy
.type beacon_copy, @function
# rdi=dst, rsi=src -> 1/0
beacon_copy:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbcp_ret
    test    rsi, rsi
    jz      .Lbcp_ret
    cmp     rdi, rsi
    je      .Lbcp_one
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     rdi, rsi
    call    beacon_validate
    test    eax, eax
    jz      .Lbcp_bad2
    mov     eax, dword ptr [r12]
    mov     dword ptr [rbx], eax
    mov     eax, dword ptr [r12 + 4]
    mov     dword ptr [rbx + 4], eax
    mov     eax, dword ptr [r12 + 8]
    mov     dword ptr [rbx + 8], eax
    mov     dword ptr [rbx + 12], 0
    mov     eax, 1
.Lbcp_bad2:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lbcp_one:
    mov     eax, 1
.Lbcp_ret:
    ret

.global beacon_equals
.type beacon_equals, @function
# rdi=a, rsi=b -> 1/0
beacon_equals:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbeq_ret
    test    rsi, rsi
    jz      .Lbeq_ret
    mov     edx, dword ptr [rdi]
    cmp     edx, dword ptr [rsi]
    jne     .Lbeq_ret
    mov     edx, dword ptr [rdi + 4]
    cmp     edx, dword ptr [rsi + 4]
    jne     .Lbeq_ret
    mov     edx, dword ptr [rdi + 8]
    cmp     edx, dword ptr [rsi + 8]
    jne     .Lbeq_ret
    mov     eax, 1
.Lbeq_ret:
    ret

.global beacon_clear
.type beacon_clear, @function
beacon_clear:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbcl_ret
    mov     dword ptr [rdi], 0
    mov     dword ptr [rdi + 4], 0
    mov     dword ptr [rdi + 8], 0
    mov     dword ptr [rdi + 12], 0
    mov     eax, 1
.Lbcl_ret:
    ret

.global beacon_serialize
.type beacon_serialize, @function
# rdi=beacon, rsi=out, edx=cap -> 24/0
beacon_serialize:
    push    rbx
    push    rbp
    push    r12
    mov     rbx, rdi
    mov     rbp, rsi
    mov     r12d, edx
    xor     eax, eax
    test    rbx, rbx
    jz      .Lbser_ret
    test    rbp, rbp
    jz      .Lbser_ret
    cmp     r12d, BC_WIRE
    jb      .Lbser_ret
    mov     rdi, rbx
    call    beacon_validate
    test    eax, eax
    jz      .Lbser_bad
    mov     rdi, rbp
    xor     esi, esi
    mov     edx, BC_WIRE
    call    rt_memset
    mov     dword ptr [rbp], 0x314E4342
    mov     eax, dword ptr [rbx]
    mov     dword ptr [rbp + 4], eax
    mov     eax, dword ptr [rbx + 4]
    mov     dword ptr [rbp + 8], eax
    mov     eax, dword ptr [rbx + 8]
    mov     dword ptr [rbp + 12], eax
    mov     eax, BC_WIRE
    jmp     .Lbser_ret
.Lbser_bad:
    xor     eax, eax
.Lbser_ret:
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global beacon_deserialize
.type beacon_deserialize, @function
# rdi=buf, rsi=len -> rax beacon or 0
beacon_deserialize:
    push    rbx
    push    rbp
    push    r12
    mov     rbx, rdi
    mov     rbp, rsi
    xor     eax, eax
    test    rbx, rbx
    jz      .Lbde_ret
    cmp     rbp, BC_WIRE
    jb      .Lbde_ret
    cmp     dword ptr [rbx], 0x314E4342
    jne     .Lbde_ret
    # validate wire fields before allocating
    mov     r12d, dword ptr [rbx + 4]   # tier
    cmp     r12d, 4
    ja      .Lbde_bad
    mov     ecx, dword ptr [rbx + 8]    # primary
    cmp     ecx, 6
    ja      .Lbde_bad
    mov     edx, dword ptr [rbx + 12]   # secondary
    cmp     edx, 6
    ja      .Lbde_bad
    test    ecx, ecx
    jz      .Lbde_sec
    test    r12d, r12d
    jz      .Lbde_bad
    lea     r8, [rip + beacon_min_tier]
    mov     eax, dword ptr [r8 + rcx*4]
    cmp     r12d, eax
    jl      .Lbde_bad
.Lbde_sec:
    test    edx, edx
    jz      .Lbde_valid
    cmp     r12d, 4
    jne     .Lbde_bad
    test    ecx, ecx
    jz      .Lbde_bad
.Lbde_valid:
    mov     edi, BC_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lbde_ret
    mov     r12, rax
    mov     rdi, r12
    xor     esi, esi
    mov     edx, BC_BYTES
    call    rt_memset
    mov     eax, dword ptr [rbx + 4]
    mov     dword ptr [r12], eax
    mov     eax, dword ptr [rbx + 8]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + 12]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     rax, r12
    jmp     .Lbde_ret
.Lbde_bad:
    xor     eax, eax
.Lbde_ret:
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
