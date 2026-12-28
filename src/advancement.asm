.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 - Advancement manager (definitions, criteria progress, completion,
# parent gating, chain propagation, XP totals)
#
# Manager (336 bytes):
#   +0 count dword (0..8), +4 pad
#   +8 defs[8], each 32 bytes:
#       +0 id dword, +4 parentId dword (-1 root), +8 criteriaMask dword,
#       +12 xpReward dword (0..10000), +16 name qword, +24 pad[8]
#   +264 progress[8] dwords (criteria bits seen)
#   +296 completed[8] dwords (0/1)
#
# Completion requires all criteria bits in progress AND a completed parent
# (or parentId == -1). Progress can be recorded while the parent is still
# incomplete; adv_propagate then completes ready descendants in passes.
#
# adv_grant return codes:
#   0 invalid index or zero bit mask
#   1 progress updated, not complete yet (criteria or parent missing)
#   2 newly completed
#   3 already completed before this call (no change)
#
# API:
#   adv_create() -> Mgr*
#   adv_create_builtin() -> Mgr* with 5 advancements:
#       0  "root"         parent -1 criteria 1 xp 0
#       10 "mine_stone"   parent 0  criteria 1 xp 100
#       11 "mine_iron"    parent 10 criteria 3 xp 250
#       12 "smelt_iron"   parent 10 criteria 1 xp 150
#       13 "craft_armor"  parent 12 criteria 6 xp 500
#   adv_add(rdi=mgr, esi=id, edx=parentId, ecx=criteriaMask,
#           r8d=xpReward, r9=name) -> eax index or -1
#   adv_find(rdi=mgr, esi=id) -> eax index or -1
#   adv_grant(rdi=mgr, esi=idx, edx=bitMask) -> eax 0..3
#   adv_propagate(rdi=mgr) -> eax newly completed count
#   adv_is_complete(rdi=mgr, esi=idx) -> eax 0/1
#   adv_progress(rdi=mgr, esi=idx) -> eax progress or -1
#   adv_completed_count(rdi=mgr) -> eax
#   adv_total_xp(rdi=mgr) -> eax
#   adv_reset(rdi=mgr) -> void
# ---------------------------------------------------------------------------

.equ AD_COUNT, 0
.equ AD_DEFS, 8
.equ AD_DEF_SIZE, 32
.equ AD_PROGRESS, 264
.equ AD_COMPLETED, 296
.equ AD_BYTES, 336
.equ AD_MAX, 8

.equ DF_ID, 0
.equ DF_PARENT, 4
.equ DF_CRIT, 8
.equ DF_XP, 12
.equ DF_NAME, 16

.section .rodata
a_root:     .asciz "root"
a_stone:    .asciz "mine_stone"
a_iron:     .asciz "mine_iron"
a_smelt:    .asciz "smelt_iron"
a_armor:    .asciz "craft_armor"
a_x:        .asciz "x"

.section .text

.global adv_create
.type adv_create, @function
adv_create:
    push    rbx
    sub     rsp, 16
    mov     edi, AD_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Ladc_ret
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, AD_BYTES
    call    rt_memset
    mov     rax, rbx
.Ladc_ret:
    add     rsp, 16
    pop     rbx
    ret

.global adv_find
.type adv_find, @function
# rdi=mgr, esi=id -> eax index or -1
adv_find:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ladf_bad
    xor     ecx, ecx
    mov     edx, dword ptr [rdi + AD_COUNT]
.Ladf_loop:
    cmp     ecx, edx
    jge     .Ladf_bad
    mov     r8, rcx
    shl     r8, 5
    lea     r8, [rdi + r8 + AD_DEFS]
    cmp     dword ptr [r8 + DF_ID], esi
    je      .Ladf_found
    inc     ecx
    jmp     .Ladf_loop
.Ladf_found:
    mov     eax, ecx
    ret
.Ladf_bad:
    mov     eax, -1
    ret

# adv_def_ptr(rdi=mgr, esi=idx) -> rax or 0 (internal)
.type adv_def_ptr, @function
adv_def_ptr:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ladp_ret
    test    esi, esi
    js      .Ladp_ret
    cmp     esi, dword ptr [rdi + AD_COUNT]
    jae     .Ladp_ret
    mov     eax, esi
    shl     rax, 5
    lea     rax, [rdi + rax + AD_DEFS]
.Ladp_ret:
    ret

# adv_add(rdi=mgr, esi=id, edx=parentId, ecx=criteriaMask, r8d=xpReward,
#         r9=name) -> eax index or -1
.global adv_add
.type adv_add, @function
adv_add:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    mov     r15d, r8d
    mov     rbp, r9
    test    rbx, rbx
    jz      .Lada_fail
    test    r12d, r12d
    js      .Lada_fail
    test    rbp, rbp
    jz      .Lada_fail
    test    r14d, r14d
    jz      .Lada_fail
    test    r15d, r15d
    js      .Lada_fail
    cmp     r15d, 10000
    ja      .Lada_fail
    mov     eax, dword ptr [rbx + AD_COUNT]
    cmp     eax, AD_MAX
    jae     .Lada_fail
    # unique id
    mov     rdi, rbx
    mov     esi, r12d
    call    adv_find
    test    eax, eax
    jns     .Lada_fail
    # parent must exist unless -1
    cmp     r13d, -1
    je      .Lada_parent_ok
    mov     rdi, rbx
    mov     esi, r13d
    call    adv_find
    test    eax, eax
    js      .Lada_fail
.Lada_parent_ok:
    mov     eax, dword ptr [rbx + AD_COUNT]
    mov     r10d, eax
    mov     rdx, rax
    shl     rdx, 5
    lea     rdx, [rbx + rdx + AD_DEFS]
    mov     dword ptr [rdx + DF_ID], r12d
    mov     dword ptr [rdx + DF_PARENT], r13d
    mov     dword ptr [rdx + DF_CRIT], r14d
    mov     dword ptr [rdx + DF_XP], r15d
    mov     qword ptr [rdx + DF_NAME], rbp
    # progress and completed arrays were zeroed at create
    mov     dword ptr [rbx + AD_PROGRESS + r10*4], 0
    mov     dword ptr [rbx + AD_COMPLETED + r10*4], 0
    inc     eax
    mov     dword ptr [rbx + AD_COUNT], eax
    mov     eax, r10d
    jmp     .Lada_ret
.Lada_fail:
    mov     eax, -1
.Lada_ret:
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global adv_is_complete
.type adv_is_complete, @function
adv_is_complete:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ladic_ret
    test    esi, esi
    js      .Ladic_ret
    cmp     esi, dword ptr [rdi + AD_COUNT]
    jae     .Ladic_ret
    mov     rax, rsi
    mov     eax, dword ptr [rdi + AD_COMPLETED + rsi*4]
    and     eax, 1
.Ladic_ret:
    ret

.global adv_progress
.type adv_progress, @function
adv_progress:
    mov     eax, -1
    test    rdi, rdi
    jz      .Ladpr_ret
    test    esi, esi
    js      .Ladpr_ret
    cmp     esi, dword ptr [rdi + AD_COUNT]
    jae     .Ladpr_ret
    mov     eax, dword ptr [rdi + AD_PROGRESS + rsi*4]
.Ladpr_ret:
    ret

# adv_parent_done(rdi=mgr, esi=defIdx) -> eax 1/0 (internal)
.type adv_parent_done, @function
adv_parent_done:
    mov     r8, rsi
    shl     r8, 5
    lea     r8, [rdi + r8 + AD_DEFS]
    mov     ecx, dword ptr [r8 + DF_PARENT]
    cmp     ecx, -1
    je      .Ladpd_yes
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdi
    mov     esi, ecx
    call    adv_find
    test    eax, eax
    js      .Ladpd_no_pop
    mov     eax, dword ptr [rbx + AD_COMPLETED + rax*4]
    and     eax, 1
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Ladpd_no_pop:
    xor     eax, eax
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Ladpd_yes:
    mov     eax, 1
    ret

# adv_grant(rdi=mgr, esi=idx, edx=bitMask) -> eax 0/1/2/3
.global adv_grant
.type adv_grant, @function
adv_grant:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    test    rbx, rbx
    jz      .Ladg_zero
    test    r12d, r12d
    js      .Ladg_zero
    cmp     r12d, dword ptr [rbx + AD_COUNT]
    jae     .Ladg_zero
    test    r13d, r13d
    jz      .Ladg_zero
    # already completed?
    mov     eax, dword ptr [rbx + AD_COMPLETED + r12*4]
    and     eax, 1
    jnz     .Ladg_already
    mov     r14, r12
    shl     r14, 5
    lea     r14, [rbx + r14 + AD_DEFS]
    # progress |= bitMask & criteriaMask
    mov     eax, dword ptr [r14 + DF_CRIT]
    and     eax, r13d
    or      dword ptr [rbx + AD_PROGRESS + r12*4], eax
    # full criteria?
    mov     ecx, dword ptr [rbx + AD_PROGRESS + r12*4]
    and     ecx, dword ptr [r14 + DF_CRIT]
    cmp     ecx, dword ptr [r14 + DF_CRIT]
    jne     .Ladg_progress
    # parent complete?
    mov     rdi, rbx
    mov     esi, r12d
    call    adv_parent_done
    test    eax, eax
    jz      .Ladg_progress
    mov     dword ptr [rbx + AD_COMPLETED + r12*4], 1
    mov     eax, 2
    jmp     .Ladg_ret
.Ladg_progress:
    mov     eax, 1
    jmp     .Ladg_ret
.Ladg_already:
    mov     eax, 3
    jmp     .Ladg_ret
.Ladg_zero:
    xor     eax, eax
.Ladg_ret:
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# adv_propagate(rdi=mgr) -> eax newly completed count
.global adv_propagate
.type adv_propagate, @function
adv_propagate:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    xor     r12d, r12d              # total newly completed
    test    rbx, rbx
    jz      .Ladpp_done
.Ladpp_pass:
    xor     r13d, r13d              # changed flag
    xor     r14d, r14d              # index
    mov     r15d, dword ptr [rbx + AD_COUNT]
.Ladpp_loop:
    cmp     r14d, r15d
    jge     .Ladpp_pass_done
    mov     eax, dword ptr [rbx + AD_COMPLETED + r14*4]
    and     eax, 1
    jnz     .Ladpp_next
    mov     r8, r14
    shl     r8, 5
    lea     r8, [rbx + r8 + AD_DEFS]
    mov     ecx, dword ptr [rbx + AD_PROGRESS + r14*4]
    and     ecx, dword ptr [r8 + DF_CRIT]
    cmp     ecx, dword ptr [r8 + DF_CRIT]
    jne     .Ladpp_next
    mov     rdi, rbx
    mov     esi, r14d
    call    adv_parent_done
    test    eax, eax
    jz      .Ladpp_next
    mov     dword ptr [rbx + AD_COMPLETED + r14*4], 1
    inc     r12d
    mov     r13d, 1
.Ladpp_next:
    inc     r14d
    jmp     .Ladpp_loop
.Ladpp_pass_done:
    test    r13d, r13d
    jnz     .Ladpp_pass
.Ladpp_done:
    mov     eax, r12d
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global adv_completed_count
.type adv_completed_count, @function
adv_completed_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ladcc_ret
    xor     ecx, ecx
    mov     edx, dword ptr [rdi + AD_COUNT]
.Ladcc_loop:
    cmp     ecx, edx
    jge     .Ladcc_ret
    mov     r8d, dword ptr [rdi + AD_COMPLETED + rcx*4]
    and     r8d, 1
    add     eax, r8d
    inc     ecx
    jmp     .Ladcc_loop
.Ladcc_ret:
    ret

.global adv_total_xp
.type adv_total_xp, @function
adv_total_xp:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ladtx_ret
    xor     ecx, ecx
    mov     edx, dword ptr [rdi + AD_COUNT]
.Ladtx_loop:
    cmp     ecx, edx
    jge     .Ladtx_ret
    mov     r8d, dword ptr [rdi + AD_COMPLETED + rcx*4]
    and     r8d, 1
    jz      .Ladtx_next
    mov     r9, rcx
    shl     r9, 5
    lea     r9, [rdi + r9 + AD_DEFS]
    add     eax, dword ptr [r9 + DF_XP]
.Ladtx_next:
    inc     ecx
    jmp     .Ladtx_loop
.Ladtx_ret:
    ret

.global adv_reset
.type adv_reset, @function
adv_reset:
    test    rdi, rdi
    jz      .Ladr_ret
    xor     ecx, ecx
.Ladr_loop:
    cmp     ecx, AD_MAX
    jge     .Ladr_ret
    mov     dword ptr [rdi + AD_PROGRESS + rcx*4], 0
    mov     dword ptr [rdi + AD_COMPLETED + rcx*4], 0
    inc     ecx
    jmp     .Ladr_loop
.Ladr_ret:
    ret

# adv_create_builtin() -> Mgr*
.global adv_create_builtin
.type adv_create_builtin, @function
adv_create_builtin:
    push    rbx
    sub     rsp, 16
    call    adv_create
    test    rax, rax
    jz      .Ladb_ret
    mov     rbx, rax
    # root 0, parent -1, crit1, xp0
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, -1
    mov     ecx, 1
    xor     r8d, r8d
    lea     r9, [rip + a_root]
    call    adv_add
    # 10 mine_stone parent0 crit1 xp100
    mov     rdi, rbx
    mov     esi, 10
    xor     edx, edx
    mov     ecx, 1
    mov     r8d, 100
    lea     r9, [rip + a_stone]
    call    adv_add
    # 11 mine_iron parent10 crit3 xp250
    mov     rdi, rbx
    mov     esi, 11
    mov     edx, 10
    mov     ecx, 3
    mov     r8d, 250
    lea     r9, [rip + a_iron]
    call    adv_add
    # 12 smelt_iron parent10 crit1 xp150
    mov     rdi, rbx
    mov     esi, 12
    mov     edx, 10
    mov     ecx, 1
    mov     r8d, 150
    lea     r9, [rip + a_smelt]
    call    adv_add
    # 13 craft_armor parent12 crit6 xp500
    mov     rdi, rbx
    mov     esi, 13
    mov     edx, 12
    mov     ecx, 6
    mov     r8d, 500
    lea     r9, [rip + a_armor]
    call    adv_add
    mov     rax, rbx
.Ladb_ret:
    add     rsp, 16
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
