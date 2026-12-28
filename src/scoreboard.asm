.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 12 - Scoreboard: objectives, scores, display slots, teams
#
# Scoreboard (64 bytes):
#   +0 dword objectiveCount  +4 dword objectiveCap  +8 qword objectives ptr
#   +16 dword teamCount      +20 dword teamCap      +24 qword teams ptr
#   +32..63 reserved
# Objective (64 bytes):
#   +0 qword name  +8 qword displayName  +16 qword criterion
#   +24 dword scoreCount  +28 dword scoreCap  +32 qword scores ptr
#   +40 dword displaySlot (-1 none)  +44 dword renderType
#   +48 dword flags  +52 dword reserved  +56 qword reserved2
# ScoreEntry (16 bytes): +0 qword holderName, +8 dword score, +12 dword locked
# Team (80 bytes):
#   +0 qword name +8 qword displayName +16 qword prefix +24 qword suffix
#   +32 dword color +36 dword friendlyFire +40 dword seeFriendlyInvisibles
#   +44 dword nameTagVisibility +48 dword collisionRule
#   +52 dword memberCount +56 dword memberCap +60 dword reserved
#   +64 qword members ptr (char*) +72 qword reserved2
#
# API: see docs/ARCHITECTURE.md "scoreboard" section (sb_* prefix):
#   sb_create
#   sb_objective_add/count/at/find_objective/get_objective/remove
#   sb_objective_set_display/get_display, sb_display_objective
#   sb_score_get/set/add/reset/remove/set_locked/is_locked
#   sb_team_add/count/at/find_team/get_team/remove
#   sb_team_add_player/remove_player/has_player/player_count
#   sb_player_team, sb_team_set_color/prefix/suffix/display/friendly_fire/
#   see_invis/collision, sb_clear
# ---------------------------------------------------------------------------

.equ SB_OBJ_COUNT, 0
.equ SB_OBJ_CAP, 4
.equ SB_OBJ_PTR, 8
.equ SB_TEAM_COUNT, 16
.equ SB_TEAM_CAP, 20
.equ SB_TEAM_PTR, 24
.equ SB_SIZE, 64
.equ SB_INIT_CAP, 4

.equ OBJ_NAME, 0
.equ OBJ_DISPLAY, 8
.equ OBJ_CRITERION, 16
.equ OBJ_SCOUNT, 24
.equ OBJ_SCAP, 28
.equ OBJ_SPTR, 32
.equ OBJ_SLOT, 40
.equ OBJ_RENDER, 44
.equ OBJ_FLAGS, 48
.equ OBJ_SIZE_BYTES, 64

.equ SC_HOLDER, 0
.equ SC_SCORE, 8
.equ SC_LOCKED, 12
.equ SC_SIZE, 16

.equ TM_NAME, 0
.equ TM_DISPLAY, 8
.equ TM_PREFIX, 16
.equ TM_SUFFIX, 24
.equ TM_COLOR, 32
.equ TM_FRIENDLY, 36
.equ TM_SEEINVIS, 40
.equ TM_NAMETAG, 44
.equ TM_COLLISION, 48
.equ TM_MCOUNT, 52
.equ TM_MCAP, 56
.equ TM_RESERVED, 60
.equ TM_MPTR, 64
.equ TM_RESERVED2, 72
.equ TM_SIZE_BYTES, 80

.section .rodata
sb_dummy_criterion: .asciz "dummy"
sb_default_always:  .asciz "always"

.section .text

.global sb_create
.type sb_create, @function
sb_create:
    push    rbx
    mov     edi, SB_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lsbcr_fail
    mov     rbx, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, SB_SIZE
    call    rt_memset
    mov     dword ptr [rbx + SB_OBJ_CAP], SB_INIT_CAP
    mov     dword ptr [rbx + SB_TEAM_CAP], SB_INIT_CAP
    mov     edi, SB_INIT_CAP * 8
    call    rt_alloc
    test    rax, rax
    jz      .Lsbcr_fail
    mov     qword ptr [rbx + SB_OBJ_PTR], rax
    mov     edi, SB_INIT_CAP * 8
    call    rt_alloc
    test    rax, rax
    jz      .Lsbcr_fail
    mov     qword ptr [rbx + SB_TEAM_PTR], rax
    mov     rax, rbx
    pop     rbx
    ret
.Lsbcr_fail:
    xor     eax, eax
    pop     rbx
    ret

# ======================= objectives =======================
.global sb_objective_count
.type sb_objective_count, @function
sb_objective_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsboc_ret
    mov     eax, dword ptr [rdi + SB_OBJ_COUNT]
.Lsboc_ret:
    ret

.global sb_objective_at
.type sb_objective_at, @function
sb_objective_at:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsboa_ret
    test    esi, esi
    js      .Lsboa_ret
    cmp     esi, dword ptr [rdi + SB_OBJ_COUNT]
    jae     .Lsboa_ret
    mov     rax, qword ptr [rdi + SB_OBJ_PTR]
    mov     rax, qword ptr [rax + rsi*8]
.Lsboa_ret:
    ret

.global sb_find_objective
.type sb_find_objective, @function
sb_find_objective:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lsbfo_ret
    test    rsi, rsi
    jz      .Lsbfo_ret
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12, rsi
    xor     r13d, r13d
.Lsbfo_loop:
    cmp     r13d, dword ptr [rbx + SB_OBJ_COUNT]
    jae     .Lsbfo_none
    mov     rax, qword ptr [rbx + SB_OBJ_PTR]
    mov     r14, qword ptr [rax + r13*8]
    test    r14, r14
    jz      .Lsbfo_next
    mov     rdi, qword ptr [r14 + OBJ_NAME]
    mov     rsi, r12
    call    rt_strcmp
    test    eax, eax
    jz      .Lsbfo_found
.Lsbfo_next:
    inc     r13d
    jmp     .Lsbfo_loop
.Lsbfo_found:
    mov     eax, r13d
    jmp     .Lsbfo_pop
.Lsbfo_none:
    mov     eax, -1
.Lsbfo_pop:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
.Lsbfo_ret:
    ret

.global sb_get_objective
.type sb_get_objective, @function
sb_get_objective:
    # rdi=sb, rsi=name -> rax Objective* or 0
    test    rdi, rdi
    jz      .Lsbgo_zero
    test    rsi, rsi
    jz      .Lsbgo_zero
    push    rbx
    mov     rbx, rdi
    call    sb_find_objective
    test    eax, eax
    js      .Lsbgo_pop_zero
    mov     ecx, eax
    mov     rax, qword ptr [rbx + SB_OBJ_PTR]
    mov     rax, qword ptr [rax + rcx*8]
    pop     rbx
    ret
.Lsbgo_pop_zero:
    pop     rbx
.Lsbgo_zero:
    xor     eax, eax
    ret

.global sb_objective_add
.type sb_objective_add, @function
sb_objective_add:
    # rdi=sb, rsi=name, rdx=criterion, rcx=displayName -> eax index / -1
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    test    rdi, rdi
    jz      .Lsboaa_fail
    test    rsi, rsi
    jz      .Lsboaa_fail
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    mov     r14, rcx
    call    sb_find_objective
    test    eax, eax
    js      .Lsboaa_new
    mov     ecx, eax
    mov     rax, qword ptr [rbx + SB_OBJ_PTR]
    mov     r15, qword ptr [rax + rcx*8]
    test    r14, r14
    jz      .Lsboaa_existing
    mov     qword ptr [r15 + OBJ_DISPLAY], r14
    test    r13, r13
    jz      .Lsboaa_existing
    mov     qword ptr [r15 + OBJ_CRITERION], r13
.Lsboaa_existing:
    mov     eax, ecx
    jmp     .Lsboaa_ret
.Lsboaa_new:
    mov     edi, OBJ_SIZE_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lsboaa_fail
    mov     r15, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, OBJ_SIZE_BYTES
    call    rt_memset
    mov     qword ptr [r15 + OBJ_NAME], r12
    test    r13, r13
    jnz     .Lsboaa_crit_ok
    lea     r13, [rip + sb_dummy_criterion]
.Lsboaa_crit_ok:
    mov     qword ptr [r15 + OBJ_CRITERION], r13
    test    r14, r14
    jnz     .Lsboaa_disp_ok
    mov     r14, r12
.Lsboaa_disp_ok:
    mov     qword ptr [r15 + OBJ_DISPLAY], r14
    mov     dword ptr [r15 + OBJ_SLOT], -1
    mov     dword ptr [r15 + OBJ_SCAP], 4
    mov     edi, 4 * SC_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lsboaa_fail
    mov     qword ptr [r15 + OBJ_SPTR], rax
    mov     eax, dword ptr [rbx + SB_OBJ_COUNT]
    cmp     eax, dword ptr [rbx + SB_OBJ_CAP]
    jb      .Lsboaa_append
    mov     ecx, dword ptr [rbx + SB_OBJ_CAP]
    shl     ecx, 1
    mov     dword ptr [rsp + 0], ecx
    mov     edi, ecx
    shl     rdi, 3
    call    rt_alloc
    test    rax, rax
    jz      .Lsboaa_fail
    mov     rdi, rax
    mov     rsi, qword ptr [rbx + SB_OBJ_PTR]
    mov     edx, dword ptr [rbx + SB_OBJ_COUNT]
    shl     rdx, 3
    mov     qword ptr [rsp + 8], rax
    call    rt_memcpy
    mov     rax, qword ptr [rsp + 8]
    mov     qword ptr [rbx + SB_OBJ_PTR], rax
    mov     ecx, dword ptr [rsp + 0]
    mov     dword ptr [rbx + SB_OBJ_CAP], ecx
.Lsboaa_append:
    mov     eax, dword ptr [rbx + SB_OBJ_COUNT]
    mov     rcx, qword ptr [rbx + SB_OBJ_PTR]
    mov     qword ptr [rcx + rax*8], r15
    mov     dword ptr [rsp + 16], eax
    inc     eax
    mov     dword ptr [rbx + SB_OBJ_COUNT], eax
    mov     eax, dword ptr [rsp + 16]
    jmp     .Lsboaa_ret
.Lsboaa_fail:
    mov     eax, -1
.Lsboaa_ret:
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global sb_objective_remove
.type sb_objective_remove, @function
sb_objective_remove:
    test    rdi, rdi
    jz      .Lsbor_fail
    test    rsi, rsi
    jz      .Lsbor_fail
    push    rbx
    mov     rbx, rdi
    call    sb_find_objective
    test    eax, eax
    js      .Lsbor_pop_fail
    mov     ecx, eax
    mov     edx, dword ptr [rbx + SB_OBJ_COUNT]
    dec     edx
    cmp     ecx, edx
    je      .Lsbor_dec
    mov     rax, qword ptr [rbx + SB_OBJ_PTR]
    mov     r8, qword ptr [rax + rdx*8]
    mov     qword ptr [rax + rcx*8], r8
.Lsbor_dec:
    dec     dword ptr [rbx + SB_OBJ_COUNT]
    mov     eax, 1
    pop     rbx
    ret
.Lsbor_pop_fail:
    xor     eax, eax
    pop     rbx
    ret
.Lsbor_fail:
    xor     eax, eax
    ret

.global sb_objective_set_display
.type sb_objective_set_display, @function
sb_objective_set_display:
    # rdi=sb, rsi=name, edx=slot -> eax 1/0 (slot<0 clears)
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, edx
    call    sb_get_objective
    test    rax, rax
    jz      .Lsbosd_fail
    mov     r14, rax
    xor     ecx, ecx
.Lsbosd_loop:
    cmp     ecx, dword ptr [rbx + SB_OBJ_COUNT]
    jae     .Lsbosd_apply
    mov     rax, qword ptr [rbx + SB_OBJ_PTR]
    mov     rdx, qword ptr [rax + rcx*8]
    cmp     rdx, r14
    je      .Lsbosd_next
    test    r13d, r13d
    js      .Lsbosd_next
    cmp     dword ptr [rdx + OBJ_SLOT], r13d
    jne     .Lsbosd_next
    mov     dword ptr [rdx + OBJ_SLOT], -1
.Lsbosd_next:
    inc     ecx
    jmp     .Lsbosd_loop
.Lsbosd_apply:
    mov     dword ptr [r14 + OBJ_SLOT], r13d
    mov     eax, 1
    jmp     .Lsbosd_ret
.Lsbosd_fail:
    xor     eax, eax
.Lsbosd_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global sb_objective_get_display
.type sb_objective_get_display, @function
sb_objective_get_display:
    # rdi=sb, esi=slot -> eax objective index or -1
    mov     eax, -1
    test    rdi, rdi
    jz      .Lsboogd_ret
    mov     r8, qword ptr [rdi + SB_OBJ_PTR]
    xor     ecx, ecx
.Lsboogd_loop:
    cmp     ecx, dword ptr [rdi + SB_OBJ_COUNT]
    jae     .Lsboogd_ret
    mov     rdx, qword ptr [r8 + rcx*8]
    test    rdx, rdx
    jz      .Lsboogd_next
    cmp     dword ptr [rdx + OBJ_SLOT], esi
    je      .Lsboogd_found
.Lsboogd_next:
    inc     ecx
    jmp     .Lsboogd_loop
.Lsboogd_found:
    mov     eax, ecx
.Lsboogd_ret:
    ret

.global sb_display_objective
.type sb_display_objective, @function
sb_display_objective:
    # rdi=sb, esi=slot -> rax Objective* or 0
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsbdobj_ret
    xor     ecx, ecx
    mov     r8, qword ptr [rdi + SB_OBJ_PTR]
.Lsbdobj_loop:
    cmp     ecx, dword ptr [rdi + SB_OBJ_COUNT]
    jae     .Lsbdobj_ret
    mov     rdx, qword ptr [r8 + rcx*8]
    test    rdx, rdx
    jz      .Lsbdobj_next
    cmp     dword ptr [rdx + OBJ_SLOT], esi
    je      .Lsbdobj_found
.Lsbdobj_next:
    inc     ecx
    jmp     .Lsbdobj_loop
.Lsbdobj_found:
    mov     rax, rdx
.Lsbdobj_ret:
    ret

# ======================= scores =======================
# internal: rdi=Objective*, rsi=holder -> rax=ScoreEntry* or 0
.type sb_score_find, @function
sb_score_find:
    push    rbx
    push    r12
    push    r13
    push    r14
    xor     eax, eax
    test    rdi, rdi
    jz      .Lssf_ret
    test    rsi, rsi
    jz      .Lssf_ret
    mov     rbx, rdi
    mov     r12, rsi
    xor     r13d, r13d
.Lssf_loop:
    cmp     r13d, dword ptr [rbx + OBJ_SCOUNT]
    jae     .Lssf_none
    mov     rax, r13
    shl     rax, 4
    add     rax, qword ptr [rbx + OBJ_SPTR]
    mov     r14, rax
    mov     rdi, qword ptr [rax + SC_HOLDER]
    mov     rsi, r12
    call    rt_strcmp
    test    eax, eax
    jz      .Lssf_found
    inc     r13d
    jmp     .Lssf_loop
.Lssf_found:
    mov     rax, r14
    jmp     .Lssf_ret
.Lssf_none:
    xor     eax, eax
.Lssf_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global sb_score_get
.type sb_score_get, @function
sb_score_get:
    # rdi=sb, rsi=objName, rdx=holder -> eax score (0 absent)
    push    rbx
    mov     rbx, rdx
    call    sb_get_objective
    test    rax, rax
    jz      .Lsbscg_zero
    mov     rdi, rax
    mov     rsi, rbx
    call    sb_score_find
    test    rax, rax
    jz      .Lsbscg_zero
    mov     eax, dword ptr [rax + SC_SCORE]
    pop     rbx
    ret
.Lsbscg_zero:
    xor     eax, eax
    pop     rbx
    ret

.global sb_score_set
.type sb_score_set, @function
sb_score_set:
    # rdi=sb, rsi=objName, rdx=holder, ecx=score -> eax 1/0
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    test    rdi, rdi
    jz      .Lsbscs_fail
    test    rdx, rdx
    jz      .Lsbscs_fail
    mov     rbx, rdi
    mov     r12, rdx                # holder
    mov     r13d, ecx               # score
    call    sb_get_objective
    test    rax, rax
    jz      .Lsbscs_fail
    mov     r14, rax                # objective
    mov     rdi, r14
    mov     rsi, r12
    call    sb_score_find
    test    rax, rax
    jz      .Lsbscs_new
    mov     dword ptr [rax + SC_SCORE], r13d
    mov     dword ptr [rax + SC_LOCKED], 0
    mov     eax, 1
    jmp     .Lsbscs_ret
.Lsbscs_new:
    mov     eax, dword ptr [r14 + OBJ_SCOUNT]
    cmp     eax, dword ptr [r14 + OBJ_SCAP]
    jb      .Lsbscs_append
    mov     ecx, dword ptr [r14 + OBJ_SCAP]
    shl     ecx, 1
    mov     dword ptr [rsp + 0], ecx
    mov     edi, ecx
    shl     rdi, 4
    call    rt_alloc
    test    rax, rax
    jz      .Lsbscs_fail
    mov     rdi, rax
    mov     rsi, qword ptr [r14 + OBJ_SPTR]
    mov     edx, dword ptr [r14 + OBJ_SCOUNT]
    shl     rdx, 4
    mov     qword ptr [rsp + 8], rax
    call    rt_memcpy
    mov     rax, qword ptr [rsp + 8]
    mov     qword ptr [r14 + OBJ_SPTR], rax
    mov     ecx, dword ptr [rsp + 0]
    mov     dword ptr [r14 + OBJ_SCAP], ecx
.Lsbscs_append:
    mov     eax, dword ptr [r14 + OBJ_SCOUNT]
    mov     rdx, rax
    shl     rdx, 4
    add     rdx, qword ptr [r14 + OBJ_SPTR]
    mov     qword ptr [rdx + SC_HOLDER], r12
    mov     dword ptr [rdx + SC_SCORE], r13d
    mov     dword ptr [rdx + SC_LOCKED], 0
    inc     eax
    mov     dword ptr [r14 + OBJ_SCOUNT], eax
    mov     eax, 1
    jmp     .Lsbscs_ret
.Lsbscs_fail:
    xor     eax, eax
.Lsbscs_ret:
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global sb_score_add
.type sb_score_add, @function
sb_score_add:
    # rdi=sb, rsi=objName, rdx=holder, ecx=delta -> eax new score
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12, rdx                # holder
    mov     r13d, ecx               # delta
    call    sb_get_objective
    test    rax, rax
    jz      .Lsbsca_zero
    mov     r14, rax
    mov     rdi, r14
    mov     rsi, r12
    call    sb_score_find
    test    rax, rax
    jz      .Lsbsca_new
    test    dword ptr [rax + SC_LOCKED], 1
    jnz     .Lsbsca_locked
    mov     rcx, rax
    mov     eax, dword ptr [rcx + SC_SCORE]
    add     eax, r13d
    mov     dword ptr [rcx + SC_SCORE], eax
    jmp     .Lsbsca_ret
.Lsbsca_locked:
    mov     eax, dword ptr [rax + SC_SCORE]
    jmp     .Lsbsca_ret
.Lsbsca_new:
    mov     rdi, rbx
    mov     rsi, r12
    mov     ecx, r13d
    # call sb_score_set needs objName in rsi; save objective name not handy; use direct init
    mov     eax, dword ptr [r14 + OBJ_SCOUNT]
    cmp     eax, dword ptr [r14 + OBJ_SCAP]
    jb      .Lsbsca_append
    mov     ecx, dword ptr [r14 + OBJ_SCAP]
    shl     ecx, 1
    mov     r15d, ecx
    mov     edi, ecx
    shl     rdi, 4
    call    rt_alloc
    test    rax, rax
    jz      .Lsbsca_zero
    mov     rdi, rax
    mov     rsi, qword ptr [r14 + OBJ_SPTR]
    mov     edx, dword ptr [r14 + OBJ_SCOUNT]
    shl     rdx, 4
    mov     r15, rax
    call    rt_memcpy
    mov     qword ptr [r14 + OBJ_SPTR], r15
    mov     eax, dword ptr [r14 + OBJ_SCAP]
    shl     eax, 1
    mov     dword ptr [r14 + OBJ_SCAP], eax
.Lsbsca_append:
    mov     eax, dword ptr [r14 + OBJ_SCOUNT]
    mov     rdx, rax
    shl     rdx, 4
    add     rdx, qword ptr [r14 + OBJ_SPTR]
    mov     qword ptr [rdx + SC_HOLDER], r12
    mov     dword ptr [rdx + SC_SCORE], r13d
    mov     dword ptr [rdx + SC_LOCKED], 0
    inc     eax
    mov     dword ptr [r14 + OBJ_SCOUNT], eax
    mov     eax, r13d
    jmp     .Lsbsca_ret
.Lsbsca_zero:
    xor     eax, eax
.Lsbsca_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global sb_score_reset
.type sb_score_reset, @function
sb_score_reset:
    # rdi=sb, rsi=objName, rdx=holder -> eax 1/0
    push    rbx
    mov     rbx, rdx
    call    sb_get_objective
    test    rax, rax
    jz      .Lsbscr_zero
    mov     rdi, rax
    mov     rsi, rbx
    call    sb_score_find
    test    rax, rax
    jz      .Lsbscr_zero
    mov     dword ptr [rax + SC_SCORE], 0
    mov     eax, 1
    pop     rbx
    ret
.Lsbscr_zero:
    xor     eax, eax
    pop     rbx
    ret

.global sb_score_remove
.type sb_score_remove, @function
sb_score_remove:
    # rdi=sb, rsi=objName, rdx=holder -> eax 1/0
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdx
    call    sb_get_objective
    test    rax, rax
    jz      .Lsbscr_rem_fail
    mov     r12, rax                # objective
    mov     rdi, r12
    mov     rsi, rbx
    call    sb_score_find
    test    rax, rax
    jz      .Lsbscr_rem_fail
    sub     rax, qword ptr [r12 + OBJ_SPTR]
    shr     rax, 4
    mov     r13d, eax               # index
    mov     ecx, dword ptr [r12 + OBJ_SCOUNT]
    dec     ecx
    cmp     r13d, ecx
    je      .Lsbscr_rem_dec
    mov     rax, qword ptr [r12 + OBJ_SPTR]
    mov     rdx, rcx
    shl     rdx, 4
    add     rdx, rax
    mov     r8, qword ptr [rdx + 0]
    mov     r9, qword ptr [rdx + 8]
    mov     r10d, r13d
    shl     r10, 4
    add     r10, rax
    mov     qword ptr [r10 + 0], r8
    mov     qword ptr [r10 + 8], r9
.Lsbscr_rem_dec:
    dec     dword ptr [r12 + OBJ_SCOUNT]
    mov     eax, 1
    jmp     .Lsbscr_rem_ret
.Lsbscr_rem_fail:
    xor     eax, eax
.Lsbscr_rem_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global sb_score_set_locked
.type sb_score_set_locked, @function
sb_score_set_locked:
    # rdi=sb, rsi=objName, rdx=holder, ecx=locked -> eax 1/0
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdx
    mov     r12d, ecx
    call    sb_get_objective
    test    rax, rax
    jz      .Lsbssl_fail
    mov     rdi, rax
    mov     rsi, rbx
    call    sb_score_find
    test    rax, rax
    jz      .Lsbssl_fail
    xor     edx, edx
    test    r12d, r12d
    setne   dl
    mov     dword ptr [rax + SC_LOCKED], edx
    mov     eax, 1
    jmp     .Lsbssl_ret
.Lsbssl_fail:
    xor     eax, eax
.Lsbssl_ret:
    add     rsp, 8
    pop     r12
    pop     rbx
    ret

.global sb_score_is_locked
.type sb_score_is_locked, @function
sb_score_is_locked:
    push    rbx
    mov     rbx, rdx
    call    sb_get_objective
    test    rax, rax
    jz      .Lsbssil_no
    mov     rdi, rax
    mov     rsi, rbx
    call    sb_score_find
    test    rax, rax
    jz      .Lsbssil_no
    mov     eax, dword ptr [rax + SC_LOCKED]
    and     eax, 1
    pop     rbx
    ret
.Lsbssil_no:
    xor     eax, eax
    pop     rbx
    ret

# ======================= teams =======================
.global sb_team_count
.type sb_team_count, @function
sb_team_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsbtc_ret
    mov     eax, dword ptr [rdi + SB_TEAM_COUNT]
.Lsbtc_ret:
    ret

.global sb_team_at
.type sb_team_at, @function
sb_team_at:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsbtat_ret
    test    esi, esi
    js      .Lsbtat_ret
    cmp     esi, dword ptr [rdi + SB_TEAM_COUNT]
    jae     .Lsbtat_ret
    mov     rax, qword ptr [rdi + SB_TEAM_PTR]
    mov     rax, qword ptr [rax + rsi*8]
.Lsbtat_ret:
    ret

.global sb_find_team
.type sb_find_team, @function
sb_find_team:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lsbtft_ret
    test    rsi, rsi
    jz      .Lsbtft_ret
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12, rsi
    xor     r13d, r13d
.Lsbtft_loop:
    cmp     r13d, dword ptr [rbx + SB_TEAM_COUNT]
    jae     .Lsbtft_none
    mov     rax, qword ptr [rbx + SB_TEAM_PTR]
    mov     r14, qword ptr [rax + r13*8]
    test    r14, r14
    jz      .Lsbtft_next
    mov     rdi, qword ptr [r14 + TM_NAME]
    mov     rsi, r12
    call    rt_strcmp
    test    eax, eax
    jz      .Lsbtft_found
.Lsbtft_next:
    inc     r13d
    jmp     .Lsbtft_loop
.Lsbtft_found:
    mov     eax, r13d
    jmp     .Lsbtft_pop
.Lsbtft_none:
    mov     eax, -1
.Lsbtft_pop:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
.Lsbtft_ret:
    ret

.global sb_get_team
.type sb_get_team, @function
sb_get_team:
    test    rdi, rdi
    jz      .Lsbtg_zero
    test    rsi, rsi
    jz      .Lsbtg_zero
    push    rbx
    mov     rbx, rdi
    call    sb_find_team
    test    eax, eax
    js      .Lsbtg_pop_zero
    mov     ecx, eax
    mov     rax, qword ptr [rbx + SB_TEAM_PTR]
    mov     rax, qword ptr [rax + rcx*8]
    pop     rbx
    ret
.Lsbtg_pop_zero:
    pop     rbx
.Lsbtg_zero:
    xor     eax, eax
    ret

.global sb_team_add
.type sb_team_add, @function
sb_team_add:
    # rdi=sb, rsi=name, rdx=displayName, rcx=prefix, r8=suffix, r9d=color
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 40
    test    rdi, rdi
    jz      .Lsbta_fail
    test    rsi, rsi
    jz      .Lsbta_fail
    mov     rbx, rdi
    mov     r12, rsi
    mov     qword ptr [rsp + 0], rdx     # display
    mov     qword ptr [rsp + 8], rcx     # prefix
    mov     qword ptr [rsp + 16], r8     # suffix
    mov     dword ptr [rsp + 24], r9d    # color
    call    sb_find_team
    test    eax, eax
    js      .Lsbta_new
    mov     ecx, eax
    mov     rax, qword ptr [rbx + SB_TEAM_PTR]
    mov     r15, qword ptr [rax + rcx*8]
    mov     rax, qword ptr [rsp + 0]
    test    rax, rax
    jz      .Lsbta_upd_prefix
    mov     qword ptr [r15 + TM_DISPLAY], rax
.Lsbta_upd_prefix:
    mov     rax, qword ptr [rsp + 8]
    test    rax, rax
    jz      .Lsbta_upd_suffix
    mov     qword ptr [r15 + TM_PREFIX], rax
.Lsbta_upd_suffix:
    mov     rax, qword ptr [rsp + 16]
    test    rax, rax
    jz      .Lsbta_upd_color
    mov     qword ptr [r15 + TM_SUFFIX], rax
.Lsbta_upd_color:
    mov     eax, dword ptr [rsp + 24]
    mov     dword ptr [r15 + TM_COLOR], eax
    mov     eax, ecx
    jmp     .Lsbta_ret
.Lsbta_new:
    mov     edi, TM_SIZE_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lsbta_fail
    mov     r15, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, TM_SIZE_BYTES
    call    rt_memset
    mov     qword ptr [r15 + TM_NAME], r12
    mov     rax, qword ptr [rsp + 0]
    test    rax, rax
    jnz     .Lsbta_disp_ok
    mov     rax, r12
.Lsbta_disp_ok:
    mov     qword ptr [r15 + TM_DISPLAY], rax
    mov     qword ptr [r15 + TM_PREFIX], 0
    mov     rax, qword ptr [rsp + 8]
    mov     qword ptr [r15 + TM_PREFIX], rax
    mov     rax, qword ptr [rsp + 16]
    mov     qword ptr [r15 + TM_SUFFIX], rax
    mov     eax, dword ptr [rsp + 24]
    mov     dword ptr [r15 + TM_COLOR], eax
    mov     dword ptr [r15 + TM_FRIENDLY], 1
    mov     dword ptr [r15 + TM_SEEINVIS], 0
    lea     rax, [rip + sb_default_always]
    mov     dword ptr [r15 + TM_NAMETAG], 0
    mov     dword ptr [r15 + TM_COLLISION], 0
    mov     dword ptr [r15 + TM_MCAP], 4
    mov     edi, 4 * 8
    call    rt_alloc
    test    rax, rax
    jz      .Lsbta_fail
    mov     qword ptr [r15 + TM_MPTR], rax
    # grow team array
    mov     eax, dword ptr [rbx + SB_TEAM_COUNT]
    cmp     eax, dword ptr [rbx + SB_TEAM_CAP]
    jb      .Lsbta_append
    mov     ecx, dword ptr [rbx + SB_TEAM_CAP]
    shl     ecx, 1
    mov     dword ptr [rsp + 32], ecx
    mov     edi, ecx
    shl     rdi, 3
    call    rt_alloc
    test    rax, rax
    jz      .Lsbta_fail
    mov     rdi, rax
    mov     rsi, qword ptr [rbx + SB_TEAM_PTR]
    mov     edx, dword ptr [rbx + SB_TEAM_COUNT]
    shl     rdx, 3
    mov     qword ptr [rsp + 24], rax
    call    rt_memcpy
    mov     rax, qword ptr [rsp + 24]
    mov     qword ptr [rbx + SB_TEAM_PTR], rax
    mov     ecx, dword ptr [rsp + 32]
    mov     dword ptr [rbx + SB_TEAM_CAP], ecx
.Lsbta_append:
    mov     eax, dword ptr [rbx + SB_TEAM_COUNT]
    mov     rcx, qword ptr [rbx + SB_TEAM_PTR]
    mov     qword ptr [rcx + rax*8], r15
    mov     dword ptr [rsp + 32], eax
    inc     eax
    mov     dword ptr [rbx + SB_TEAM_COUNT], eax
    mov     eax, dword ptr [rsp + 32]
    jmp     .Lsbta_ret
.Lsbta_fail:
    mov     eax, -1
.Lsbta_ret:
    add     rsp, 40
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global sb_team_remove
.type sb_team_remove, @function
sb_team_remove:
    test    rdi, rdi
    jz      .Lsbtrem_fail
    test    rsi, rsi
    jz      .Lsbtrem_fail
    push    rbx
    mov     rbx, rdi
    call    sb_find_team
    test    eax, eax
    js      .Lsbtrem_pop_fail
    mov     ecx, eax
    mov     edx, dword ptr [rbx + SB_TEAM_COUNT]
    dec     edx
    cmp     ecx, edx
    je      .Lsbtrem_dec
    mov     rax, qword ptr [rbx + SB_TEAM_PTR]
    mov     r8, qword ptr [rax + rdx*8]
    mov     qword ptr [rax + rcx*8], r8
.Lsbtrem_dec:
    dec     dword ptr [rbx + SB_TEAM_COUNT]
    mov     eax, 1
    pop     rbx
    ret
.Lsbtrem_pop_fail:
    xor     eax, eax
    pop     rbx
    ret
.Lsbtrem_fail:
    xor     eax, eax
    ret

# internal: rdi=Team*, rsi=playerName -> eax index or -1
.type sb_team_member_index, @function
sb_team_member_index:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lstmi_ret
    test    rsi, rsi
    jz      .Lstmi_ret
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12, rsi
    xor     r13d, r13d
.Lstmi_loop:
    cmp     r13d, dword ptr [rbx + TM_MCOUNT]
    jae     .Lstmi_none
    mov     rax, qword ptr [rbx + TM_MPTR]
    mov     rdi, qword ptr [rax + r13*8]
    mov     rsi, r12
    call    rt_strcmp
    test    eax, eax
    jz      .Lstmi_found
    inc     r13d
    jmp     .Lstmi_loop
.Lstmi_found:
    mov     eax, r13d
    jmp     .Lstmi_pop
.Lstmi_none:
    mov     eax, -1
.Lstmi_pop:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
.Lstmi_ret:
    ret

.global sb_team_add_player
.type sb_team_add_player, @function
sb_team_add_player:
    # rdi=sb, rsi=teamName, rdx=playerName -> eax 1/0
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     r12, rdx
    call    sb_get_team
    test    rax, rax
    jz      .Lsbtap_fail
    mov     rbx, rax
    mov     rdi, rbx
    mov     rsi, r12
    call    sb_team_member_index
    test    eax, eax
    jns     .Lsbtap_fail             # already a member
    mov     eax, dword ptr [rbx + TM_MCOUNT]
    cmp     eax, dword ptr [rbx + TM_MCAP]
    jb      .Lsbtap_append
    mov     r13d, dword ptr [rbx + TM_MCAP]
    shl     r13d, 1
    mov     edi, r13d
    shl     rdi, 3
    call    rt_alloc
    test    rax, rax
    jz      .Lsbtap_fail
    mov     rdi, rax
    mov     rsi, qword ptr [rbx + TM_MPTR]
    mov     edx, dword ptr [rbx + TM_MCOUNT]
    shl     rdx, 3
    mov     r14, rax
    call    rt_memcpy
    mov     qword ptr [rbx + TM_MPTR], r14
    mov     dword ptr [rbx + TM_MCAP], r13d
.Lsbtap_append:
    mov     eax, dword ptr [rbx + TM_MCOUNT]
    mov     rcx, qword ptr [rbx + TM_MPTR]
    mov     qword ptr [rcx + rax*8], r12
    inc     eax
    mov     dword ptr [rbx + TM_MCOUNT], eax
    mov     eax, 1
    jmp     .Lsbtap_ret
.Lsbtap_fail:
    xor     eax, eax
.Lsbtap_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global sb_team_remove_player
.type sb_team_remove_player, @function
sb_team_remove_player:
    # rdi=sb, rsi=teamName, rdx=playerName -> eax 1/0
    push    rbx
    push    r12
    sub     rsp, 8
    mov     r12, rdx
    call    sb_get_team
    test    rax, rax
    jz      .Lsbtremp_fail
    mov     rbx, rax
    mov     rdi, rbx
    mov     rsi, r12
    call    sb_team_member_index
    test    eax, eax
    js      .Lsbtremp_fail
    mov     ecx, dword ptr [rbx + TM_MCOUNT]
    dec     ecx
    cmp     eax, ecx
    je      .Lsbtremp_dec
    mov     rdx, qword ptr [rbx + TM_MPTR]
    mov     r8, qword ptr [rdx + rcx*8]
    mov     edx, eax
    mov     r9, qword ptr [rbx + TM_MPTR]
    mov     qword ptr [r9 + rdx*8], r8
.Lsbtremp_dec:
    dec     dword ptr [rbx + TM_MCOUNT]
    mov     eax, 1
    jmp     .Lsbtremp_ret
.Lsbtremp_fail:
    xor     eax, eax
.Lsbtremp_ret:
    add     rsp, 8
    pop     r12
    pop     rbx
    ret

.global sb_team_has_player
.type sb_team_has_player, @function
sb_team_has_player:
    # rdi=sb, rsi=teamName, rdx=playerName -> eax 0/1
    push    rbx
    mov     rbx, rdx
    call    sb_get_team
    test    rax, rax
    jz      .Lsbmhp_no
    mov     rdi, rax
    mov     rsi, rbx
    call    sb_team_member_index
    test    eax, eax
    js      .Lsbmhp_no
    mov     eax, 1
    pop     rbx
    ret
.Lsbmhp_no:
    xor     eax, eax
    pop     rbx
    ret

.global sb_team_player_count
.type sb_team_player_count, @function
sb_team_player_count:
    push    rbx
    call    sb_get_team
    test    rax, rax
    jz      .Lsbtpc_bad
    mov     eax, dword ptr [rax + TM_MCOUNT]
    pop     rbx
    ret
.Lsbtpc_bad:
    mov     eax, -1
    pop     rbx
    ret

.global sb_player_team
.type sb_player_team, @function
sb_player_team:
    # rdi=sb, rsi=playerName -> rax teamName or 0
    test    rdi, rdi
    jz      .Lsbpt_no
    test    rsi, rsi
    jz      .Lsbpt_no
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12, rsi
    xor     r13d, r13d
.Lsbpt_loop:
    cmp     r13d, dword ptr [rbx + SB_TEAM_COUNT]
    jae     .Lsbpt_none
    mov     rax, qword ptr [rbx + SB_TEAM_PTR]
    mov     r14, qword ptr [rax + r13*8]
    test    r14, r14
    jz      .Lsbpt_next
    mov     rdi, r14
    mov     rsi, r12
    call    sb_team_member_index
    test    eax, eax
    jns     .Lsbpt_found
.Lsbpt_next:
    inc     r13d
    jmp     .Lsbpt_loop
.Lsbpt_found:
    mov     rax, qword ptr [r14 + TM_NAME]
    jmp     .Lsbpt_pop
.Lsbpt_none:
    xor     eax, eax
.Lsbpt_pop:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lsbpt_no:
    xor     eax, eax
    ret

.macro SB_TEAM_SET_D name, off
.global \name
.type \name, @function
\name:
    # rdi=sb, rsi=teamName, rdx=value -> eax 1/0
    push    rbx
    mov     rbx, rdx
    call    sb_get_team
    test    rax, rax
    jz      .Lstsd_fail_\@
    mov     qword ptr [rax + \off], rbx
    mov     eax, 1
    pop     rbx
    ret
.Lstsd_fail_\@:
    xor     eax, eax
    pop     rbx
    ret
.endm

SB_TEAM_SET_D sb_team_set_prefix, TM_PREFIX
SB_TEAM_SET_D sb_team_set_suffix, TM_SUFFIX
SB_TEAM_SET_D sb_team_set_display, TM_DISPLAY

.macro SB_TEAM_SET_I name, off
.global \name
.type \name, @function
\name:
    # rdi=sb, rsi=teamName, edx=value -> eax 1/0
    push    rbx
    push    r12
    sub     rsp, 8
    mov     r12d, edx
    call    sb_get_team
    test    rax, rax
    jz      .Lstsi_fail_\@
    mov     dword ptr [rax + \off], r12d
    mov     eax, 1
    jmp     .Lstsi_ret_\@
.Lstsi_fail_\@:
    xor     eax, eax
.Lstsi_ret_\@:
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.endm

SB_TEAM_SET_I sb_team_set_color, TM_COLOR
SB_TEAM_SET_I sb_team_set_friendly_fire, TM_FRIENDLY
SB_TEAM_SET_I sb_team_set_see_invis, TM_SEEINVIS
SB_TEAM_SET_I sb_team_set_collision, TM_COLLISION
SB_TEAM_SET_I sb_team_set_nametag, TM_NAMETAG

.global sb_clear
.type sb_clear, @function
sb_clear:
    test    rdi, rdi
    jz      .Lsbc_fail
    mov     dword ptr [rdi + SB_OBJ_COUNT], 0
    mov     dword ptr [rdi + SB_TEAM_COUNT], 0
    mov     eax, 1
    ret
.Lsbc_fail:
    xor     eax, eax
    ret

.section .note.GNU-stack,"",@progbits
