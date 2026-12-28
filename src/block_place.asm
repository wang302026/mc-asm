.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 20 - Block placement context and placement rules
#
# Placement context (48 bytes):
#   +0  dword hitX          +4  dword hitY        +8  dword hitZ
#   +12 dword face          (0..5, raycast face codes)
#   +16 dword sneak         (0/1)
#   +20 dword targetX       +24 dword targetY     +28 dword targetZ
#   +32 dword valid
#   +36 dword flags         (reserved)
#   +40 qword reserved
#
# Face codes follow raycast_block: 0=-Y, 1=+Y, 2=-Z, 3=+Z, 4=-X, 5=+X.
# Placement target = hit + faceNormal, or hit itself while sneaking.
#
# API:
#   place_face_normal(edi=face, rsi=out int32[3]) -> eax 1/0
#   place_context_init(rdi=ctx, esi=hx, edx=hy, ecx=hz, r8d=face, r9d=sneak)
#       -> eax 1 ok / 0 bad
#   place_context_target_ptr(rdi=ctx) -> rax=&ctx.targetXYZ or 0
#   place_context_get_target(rdi=ctx, rsi=out int32[3]) -> eax 1/0
#   place_context_set_sneak(rdi=ctx, esi=sneak) -> eax 1/0 (recomputes)
#   place_can_replace(rdi=table, esi=blockState) -> eax 1/0
#       replaceable = air or liquid (from BlockBehaviour flags)
#   place_check(rdi=ctx, rsi=table, edx=placedState, ecx=targetState,
#               r8d=hitState) -> eax 1/0
#       valid ctx + target replaceable + placed exists and is solid +
#       hit block is solid (needs a face to attach to)
# ---------------------------------------------------------------------------

.equ PL_HITX, 0
.equ PL_HITY, 4
.equ PL_HITZ, 8
.equ PL_FACE, 12
.equ PL_SNEAK, 16
.equ PL_TX, 20
.equ PL_TY, 24
.equ PL_TZ, 28
.equ PL_VALID, 32
.equ PL_FLAGS, 36
.equ PL_RESERVED, 40
.equ PL_SIZE, 48

.equ BB_FLAGS_OFF, 4
.equ BB_F_SOLID, 0x01
.equ BB_F_LIQUID, 0x08
.equ BB_F_AIR, 0x10

.section .rodata
.align 4
pl_normals:
    .long 0, -1, 0      # 0: -Y
    .long 0, 1, 0       # 1: +Y
    .long 0, 0, -1      # 2: -Z
    .long 0, 0, 1       # 3: +Z
    .long -1, 0, 0      # 4: -X
    .long 1, 0, 0       # 5: +X

.section .text

.global place_face_normal
.type place_face_normal, @function
place_face_normal:
    test    rsi, rsi
    jz      .Lpln_bad
    cmp     edi, 0
    jb      .Lpln_bad
    cmp     edi, 6
    jae     .Lpln_bad
    lea     rcx, [rip + pl_normals]
    lea     rdx, [rdi + rdi*2]
    shl     rdx, 2                       # face * 12
    add     rcx, rdx
    mov     eax, dword ptr [rcx + 0]
    mov     dword ptr [rsi + 0], eax
    mov     eax, dword ptr [rcx + 4]
    mov     dword ptr [rsi + 4], eax
    mov     eax, dword ptr [rcx + 8]
    mov     dword ptr [rsi + 8], eax
    mov     eax, 1
    ret
.Lpln_bad:
    xor     eax, eax
    ret

# Internal recompute target from hit/face/sneak. rdi=ctx (already validated)
.type place_recompute, @function
place_recompute:
    mov     esi, dword ptr [rdi + PL_FACE]
    cmp     esi, 0
    jb      .Lplr_bad
    cmp     esi, 6
    jae     .Lplr_bad
    lea     rcx, [rip + pl_normals]
    lea     rdx, [rsi + rsi*2]
    shl     rdx, 2                       # face * 12
    add     rcx, rdx
    mov     eax, dword ptr [rdi + PL_HITX]
    add     eax, dword ptr [rcx + 0]
    mov     dword ptr [rdi + PL_TX], eax
    mov     eax, dword ptr [rdi + PL_HITY]
    add     eax, dword ptr [rcx + 4]
    mov     dword ptr [rdi + PL_TY], eax
    mov     eax, dword ptr [rdi + PL_HITZ]
    add     eax, dword ptr [rcx + 8]
    mov     dword ptr [rdi + PL_TZ], eax
    mov     eax, 1
    ret
.Lplr_bad:
    xor     eax, eax
    ret

.global place_context_init
.type place_context_init, @function
place_context_init:
    test    rdi, rdi
    jz      .Lplci_bad
    cmp     r8d, 0
    jb      .Lplci_bad
    cmp     r8d, 6
    jae     .Lplci_bad
    mov     dword ptr [rdi + PL_HITX], esi
    mov     dword ptr [rdi + PL_HITY], edx
    mov     dword ptr [rdi + PL_HITZ], ecx
    mov     dword ptr [rdi + PL_FACE], r8d
    test    r9d, r9d
    setne   al
    movzx   eax, al
    mov     dword ptr [rdi + PL_SNEAK], eax
    mov     dword ptr [rdi + PL_VALID], 1
    mov     dword ptr [rdi + PL_FLAGS], 0
    mov     qword ptr [rdi + PL_RESERVED], 0
    test    eax, eax
    jnz     .Lplci_sneak
    jmp     place_recompute
.Lplci_sneak:
    mov     eax, dword ptr [rdi + PL_HITX]
    mov     dword ptr [rdi + PL_TX], eax
    mov     eax, dword ptr [rdi + PL_HITY]
    mov     dword ptr [rdi + PL_TY], eax
    mov     eax, dword ptr [rdi + PL_HITZ]
    mov     dword ptr [rdi + PL_TZ], eax
    mov     eax, 1
    ret
.Lplci_bad:
    xor     eax, eax
    ret

.global place_context_target_ptr
.type place_context_target_ptr, @function
place_context_target_ptr:
    test    rdi, rdi
    jz      .Lplct_none
    cmp     dword ptr [rdi + PL_VALID], 0
    je      .Lplct_none
    lea     rax, [rdi + PL_TX]
    ret
.Lplct_none:
    xor     eax, eax
    ret

.global place_context_get_target
.type place_context_get_target, @function
place_context_get_target:
    test    rdi, rdi
    jz      .Lplcg_bad
    test    rsi, rsi
    jz      .Lplcg_bad
    cmp     dword ptr [rdi + PL_VALID], 0
    je      .Lplcg_bad
    mov     eax, dword ptr [rdi + PL_TX]
    mov     dword ptr [rsi + 0], eax
    mov     eax, dword ptr [rdi + PL_TY]
    mov     dword ptr [rsi + 4], eax
    mov     eax, dword ptr [rdi + PL_TZ]
    mov     dword ptr [rsi + 8], eax
    mov     eax, 1
    ret
.Lplcg_bad:
    xor     eax, eax
    ret

.global place_context_set_sneak
.type place_context_set_sneak, @function
place_context_set_sneak:
    test    rdi, rdi
    jz      .Lplcs_bad
    cmp     dword ptr [rdi + PL_VALID], 0
    je      .Lplcs_bad
    test    esi, esi
    setne   al
    movzx   eax, al
    mov     dword ptr [rdi + PL_SNEAK], eax
    test    eax, eax
    jnz     .Lplcs_sneak
    jmp     place_recompute
.Lplcs_sneak:
    mov     eax, dword ptr [rdi + PL_HITX]
    mov     dword ptr [rdi + PL_TX], eax
    mov     eax, dword ptr [rdi + PL_HITY]
    mov     dword ptr [rdi + PL_TY], eax
    mov     eax, dword ptr [rdi + PL_HITZ]
    mov     dword ptr [rdi + PL_TZ], eax
    mov     eax, 1
    ret
.Lplcs_bad:
    xor     eax, eax
    ret

.global place_can_replace
.type place_can_replace, @function
place_can_replace:
    test    rdi, rdi
    jz      .Lplcr_no
    call    bb_get
    test    rax, rax
    jz      .Lplcr_no
    mov     ecx, dword ptr [rax + BB_FLAGS_OFF]
    test    ecx, BB_F_AIR
    jnz     .Lplcr_yes
    test    ecx, BB_F_LIQUID
    jnz     .Lplcr_yes
.Lplcr_no:
    xor     eax, eax
    ret
.Lplcr_yes:
    mov     eax, 1
    ret

.global place_check
.type place_check, @function
place_check:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    test    rdi, rdi
    jz      .Lplchk_no
    test    rsi, rsi
    jz      .Lplchk_no
    cmp     dword ptr [rdi + PL_VALID], 0
    je      .Lplchk_no
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, edx
    mov     r14d, ecx
    mov     r15d, r8d
    # target block must be replaceable (air / liquid)
    mov     rdi, r12
    mov     esi, r14d
    call    place_can_replace
    test    eax, eax
    jz      .Lplchk_no
    # placed block must exist and be solid
    mov     rdi, r12
    mov     esi, r13d
    call    bb_get
    test    rax, rax
    jz      .Lplchk_no
    test    dword ptr [rax + BB_FLAGS_OFF], BB_F_SOLID
    jz      .Lplchk_no
    # hit block (the face support) must be solid
    mov     rdi, r12
    mov     esi, r15d
    call    bb_get
    test    rax, rax
    jz      .Lplchk_no
    test    dword ptr [rax + BB_FLAGS_OFF], BB_F_SOLID
    jz      .Lplchk_no
    mov     eax, 1
    jmp     .Lplchk_ret
.Lplchk_no:
    xor     eax, eax
.Lplchk_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
