.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 10 - cross-chunk light propagation over a LightWorld chunk table
#
# LightWorld (32 bytes, arena):
#   +0 dword chunkCount  +4 dword chunkCap
#   +8 qword entries ptr (16-byte entries: cx dword, cz dword, ChunkLight*)
#   +16..31 reserved
#
# Light is stored per 16x384x16 chunk in ChunkLight (slice 8).  This module
# indexes several loaded chunks by chunk coordinates, converts world block
# coordinates into chunk-local coordinates (floor division by 16, local =
# world & 15) and runs monotone fixed-point propagation across chunk borders.
#
# Emitter record (16 bytes): +0 wx dword, +4 y dword, +8 wz dword,
#                             +12 level dword (1..15, >15 clamped, <=0 skip)
#
# API:
#   lw_create() -> rax=LightWorld* or 0
#   lw_chunk_count(rdi=lw) -> eax
#   lw_chunk_at(rdi=lw, esi=index) -> rax=entry ptr or 0
#   lw_find_chunk_index(rdi=lw, esi=cx, edx=cz) -> eax index or -1
#   lw_find_chunk(rdi=lw, esi=cx, edx=cz) -> rax=ChunkLight* or 0
#   lw_add_chunk(rdi=lw, esi=cx, edx=cz, rcx=cl) -> eax 1 ok / 0 bad
#   lw_get_block(rdi=lw, esi=wx, edx=y, ecx=wz) -> eax 0..15 or -1
#   lw_set_block(rdi=lw, esi=wx, edx=y, ecx=wz, r8d=val) -> eax ok
#   lw_get_sky(rdi=lw, esi=wx, edx=y, ecx=wz) -> eax 0..15 or -1
#   lw_set_sky(rdi=lw, esi=wx, edx=y, ecx=wz, r8d=val) -> eax ok
#   lw_try_raise_block(rdi=lw, esi=wx, edx=y, ecx=wz, r8d=level) -> eax 1/0
#   lw_try_raise_sky(rdi=lw, esi=wx, edx=y, ecx=wz, r8d=level) -> eax 1/0
#   lw_count_block_lit(rdi=lw) -> eax
#   lw_count_sky_lit(rdi=lw) -> eax
#   lw_clear_all(rdi=lw) -> eax 1 ok / 0 bad
#   light_world_propagate_block(rdi=lw, rsi=emitters, edx=count) -> rax 1/-1
#   light_world_propagate_sky(rdi=lw) -> rax 1/-1
#   light_world_propagate_all(rdi=lw, rsi=emitters, edx=count) -> rax 1/-1
#
# Propagation rules: block light loses 1 per step in all 6 directions;
# sky light keeps its level straight down (y-1) and loses 1 in the other
# five directions.  Unloaded chunks read as 0 and reject writes.  Fixed-point
# sweeps repeat until a full pass makes no change.
# ---------------------------------------------------------------------------

.equ LW_COUNT, 0
.equ LW_CAP, 4
.equ LW_ENTRIES, 8
.equ LW_SIZE, 32
.equ LWE_CX, 0
.equ LWE_CZ, 4
.equ LWE_CL, 8
.equ LWE_SIZE, 16
.equ LW_INIT_CAP, 8

.section .text

.global lw_create
.type lw_create, @function
lw_create:
    push    rbx
    push    r12
    mov     edi, LW_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Llwc_fail
    mov     rbx, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, LW_SIZE
    call    rt_memset
    mov     dword ptr [rbx + LW_CAP], LW_INIT_CAP
    mov     edi, LW_INIT_CAP * LWE_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Llwc_fail
    mov     qword ptr [rbx + LW_ENTRIES], rax
    mov     rax, rbx
    pop     r12
    pop     rbx
    ret
.Llwc_fail:
    xor     eax, eax
    pop     r12
    pop     rbx
    ret

.global lw_chunk_count
.type lw_chunk_count, @function
lw_chunk_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llwcc_ret
    mov     eax, dword ptr [rdi + LW_COUNT]
.Llwcc_ret:
    ret

.global lw_chunk_at
.type lw_chunk_at, @function
lw_chunk_at:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llwca_ret
    test    esi, esi
    js      .Llwca_ret
    cmp     esi, dword ptr [rdi + LW_COUNT]
    jae     .Llwca_ret
    mov     eax, esi
    shl     rax, 4
    add     rax, qword ptr [rdi + LW_ENTRIES]
.Llwca_ret:
    ret

.global lw_find_chunk_index
.type lw_find_chunk_index, @function
lw_find_chunk_index:
    mov     eax, -1
    test    rdi, rdi
    jz      .Llwfci_ret
    mov     r8, qword ptr [rdi + LW_ENTRIES]
    mov     ecx, dword ptr [rdi + LW_COUNT]
    xor     r9d, r9d
.Llwfci_loop:
    cmp     r9d, ecx
    jae     .Llwfci_none
    mov     rax, r9
    shl     rax, 4
    add     rax, r8
    cmp     dword ptr [rax + LWE_CX], esi
    jne     .Llwfci_next
    cmp     dword ptr [rax + LWE_CZ], edx
    je      .Llwfci_found
.Llwfci_next:
    inc     r9d
    jmp     .Llwfci_loop
.Llwfci_found:
    mov     eax, r9d
    ret
.Llwfci_none:
    mov     eax, -1
.Llwfci_ret:
    ret

.global lw_find_chunk
.type lw_find_chunk, @function
lw_find_chunk:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llwfc_ret
    push    rbx
    mov     rbx, rdi
    call    lw_find_chunk_index
    test    eax, eax
    js      .Llwfc_none
    mov     ecx, eax
    mov     rax, rcx
    shl     rax, 4
    add     rax, qword ptr [rbx + LW_ENTRIES]
    mov     rax, qword ptr [rax + LWE_CL]
    jmp     .Llwfc_pop
.Llwfc_none:
    xor     eax, eax
.Llwfc_pop:
    pop     rbx
.Llwfc_ret:
    ret

.global lw_add_chunk
.type lw_add_chunk, @function
lw_add_chunk:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    test    rdi, rdi
    jz      .Llwac_fail
    test    rcx, rcx
    jz      .Llwac_fail
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14, rcx
    call    lw_find_chunk_index
    test    eax, eax
    js      .Llwac_new
    mov     ecx, eax
    shl     rcx, 4
    add     rcx, qword ptr [rbx + LW_ENTRIES]
    mov     qword ptr [rcx + LWE_CL], r14
    mov     eax, 1
    jmp     .Llwac_ret
.Llwac_new:
    mov     eax, dword ptr [rbx + LW_COUNT]
    cmp     eax, dword ptr [rbx + LW_CAP]
    jb      .Llwac_append
    mov     r15d, dword ptr [rbx + LW_CAP]
    shl     r15d, 1
    mov     edi, r15d
    shl     rdi, 4
    call    rt_alloc
    test    rax, rax
    jz      .Llwac_fail
    mov     rdi, rax
    mov     rsi, qword ptr [rbx + LW_ENTRIES]
    mov     edx, dword ptr [rbx + LW_COUNT]
    shl     rdx, 4
    mov     r15, rax
    call    rt_memcpy
    mov     qword ptr [rbx + LW_ENTRIES], r15
    mov     eax, dword ptr [rbx + LW_CAP]
    shl     eax, 1
    mov     dword ptr [rbx + LW_CAP], eax
.Llwac_append:
    mov     eax, dword ptr [rbx + LW_COUNT]
    mov     edx, eax
    shl     rdx, 4
    add     rdx, qword ptr [rbx + LW_ENTRIES]
    mov     dword ptr [rdx + LWE_CX], r12d
    mov     dword ptr [rdx + LWE_CZ], r13d
    mov     qword ptr [rdx + LWE_CL], r14
    inc     eax
    mov     dword ptr [rbx + LW_COUNT], eax
    mov     eax, 1
    jmp     .Llwac_ret
.Llwac_fail:
    xor     eax, eax
.Llwac_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# internal coordinate lookup: rdi=lw, esi=wx, edx=wz -> rax=cl or 0,
# ecx=localX, r8d=localZ.  Caller must not rely on rdi/rsi/rdx afterwards.
.type lw_lookup_xyz, @function
lw_lookup_xyz:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     esi, esi
    sar     esi, 4
    mov     edx, edx
    sar     edx, 4
    call    lw_find_chunk
    test    rax, rax
    jz      .Lllx_done
    mov     ecx, r12d
    and     ecx, 15
    mov     r8d, r13d
    and     r8d, 15
.Lllx_done:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global lw_get_block
.type lw_get_block, @function
lw_get_block:
    test    rdi, rdi
    jz      .Llwgb_bad
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, edx                # y
    mov     r13d, ecx                # wz
    mov     edx, ecx                 # wz for lookup
    call    lw_lookup_xyz
    test    rax, rax
    jz      .Llwgb_zero
    mov     rdi, rax
    mov     esi, ecx
    mov     edx, r12d
    mov     ecx, r8d
    call    chunk_light_get_block_xyz
    jmp     .Llwgb_pop
.Llwgb_zero:
    xor     eax, eax
.Llwgb_pop:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Llwgb_bad:
    mov     rax, -1
    ret

.global lw_set_block
.type lw_set_block, @function
lw_set_block:
    test    rdi, rdi
    jz      .Llwsb_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12d, edx                # y
    mov     r13d, ecx                # wz
    mov     r14d, r8d                # value
    mov     edx, ecx
    call    lw_lookup_xyz
    test    rax, rax
    jz      .Llwsb_fail
    mov     rdi, rax
    mov     esi, ecx
    mov     edx, r12d
    mov     ecx, r8d
    mov     r8d, r14d
    call    chunk_light_set_block_xyz
    jmp     .Llwsb_pop
.Llwsb_fail:
    xor     eax, eax
.Llwsb_pop:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Llwsb_bad:
    xor     eax, eax
    ret

.global lw_get_sky
.type lw_get_sky, @function
lw_get_sky:
    test    rdi, rdi
    jz      .Llwgsk_bad
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, edx
    mov     r13d, ecx
    mov     edx, ecx
    call    lw_lookup_xyz
    test    rax, rax
    jz      .Llwgsk_zero
    mov     rdi, rax
    mov     esi, ecx
    mov     edx, r12d
    mov     ecx, r8d
    call    chunk_light_get_sky_xyz
    jmp     .Llwgsk_pop
.Llwgsk_zero:
    xor     eax, eax
.Llwgsk_pop:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Llwgsk_bad:
    mov     rax, -1
    ret

.global lw_set_sky
.type lw_set_sky, @function
lw_set_sky:
    test    rdi, rdi
    jz      .Llwssk_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12d, edx
    mov     r13d, ecx
    mov     r14d, r8d
    mov     edx, ecx
    call    lw_lookup_xyz
    test    rax, rax
    jz      .Llwssk_fail
    mov     rdi, rax
    mov     esi, ecx
    mov     edx, r12d
    mov     ecx, r8d
    mov     r8d, r14d
    call    chunk_light_set_sky_xyz
    jmp     .Llwssk_pop
.Llwssk_fail:
    xor     eax, eax
.Llwssk_pop:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Llwssk_bad:
    xor     eax, eax
    ret

.global lw_try_raise_block
.type lw_try_raise_block, @function
lw_try_raise_block:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    test    rdi, rdi
    jz      .Llwtrb_no
    test    r8d, r8d
    jle     .Llwtrb_no
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    mov     r15d, r8d
    call    lw_get_block
    test    eax, eax
    js      .Llwtrb_no
    cmp     eax, r15d
    jge     .Llwtrb_no
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, r14d
    mov     r8d, r15d
    call    lw_set_block
    jmp     .Llwtrb_ret
.Llwtrb_no:
    xor     eax, eax
.Llwtrb_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global lw_try_raise_sky
.type lw_try_raise_sky, @function
lw_try_raise_sky:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    test    rdi, rdi
    jz      .Llwtrs_no
    test    r8d, r8d
    jle     .Llwtrs_no
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    mov     r15d, r8d
    call    lw_get_sky
    test    eax, eax
    js      .Llwtrs_no
    cmp     eax, r15d
    jge     .Llwtrs_no
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, r14d
    mov     r8d, r15d
    call    lw_set_sky
    jmp     .Llwtrs_ret
.Llwtrs_no:
    xor     eax, eax
.Llwtrs_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global lw_count_block_lit
.type lw_count_block_lit, @function
lw_count_block_lit:
    test    rdi, rdi
    jz      .Llwcbl_zero
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    xor     r12d, r12d
    xor     r13d, r13d
.Llwcbl_loop:
    cmp     r12d, dword ptr [rbx + LW_COUNT]
    jae     .Llwcbl_done
    mov     rax, r12
    shl     rax, 4
    add     rax, qword ptr [rbx + LW_ENTRIES]
    mov     rdi, qword ptr [rax + LWE_CL]
    call    light_engine_count_block_lit
    add     r13d, eax
    inc     r12d
    jmp     .Llwcbl_loop
.Llwcbl_done:
    mov     eax, r13d
    pop     r13
    pop     r12
    pop     rbx
    ret
.Llwcbl_zero:
    xor     eax, eax
    ret

.global lw_count_sky_lit
.type lw_count_sky_lit, @function
lw_count_sky_lit:
    test    rdi, rdi
    jz      .Llwcsl_zero
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    xor     r12d, r12d
    xor     r13d, r13d
.Llwcsl_loop:
    cmp     r12d, dword ptr [rbx + LW_COUNT]
    jae     .Llwcsl_done
    mov     rax, r12
    shl     rax, 4
    add     rax, qword ptr [rbx + LW_ENTRIES]
    mov     rdi, qword ptr [rax + LWE_CL]
    call    light_engine_count_sky_lit
    add     r13d, eax
    inc     r12d
    jmp     .Llwcsl_loop
.Llwcsl_done:
    mov     eax, r13d
    pop     r13
    pop     r12
    pop     rbx
    ret
.Llwcsl_zero:
    xor     eax, eax
    ret

.global lw_clear_all
.type lw_clear_all, @function
lw_clear_all:
    test    rdi, rdi
    jz      .Llwca_bad
    push    rbx
    push    r12
    mov     rbx, rdi
    xor     r12d, r12d
.Llwca_loop:
    cmp     r12d, dword ptr [rbx + LW_COUNT]
    jae     .Llwca_ok
    mov     rax, r12
    shl     rax, 4
    add     rax, qword ptr [rbx + LW_ENTRIES]
    mov     rdi, qword ptr [rax + LWE_CL]
    call    chunk_light_clear_block
    mov     rax, r12
    shl     rax, 4
    add     rax, qword ptr [rbx + LW_ENTRIES]
    mov     rdi, qword ptr [rax + LWE_CL]
    call    chunk_light_clear_sky
    inc     r12d
    jmp     .Llwca_loop
.Llwca_ok:
    mov     eax, 1
    pop     r12
    pop     rbx
    ret
.Llwca_bad:
    xor     eax, eax
    ret

.global light_world_propagate_block
.type light_world_propagate_block, @function
light_world_propagate_block:
    # rdi=lw, rsi=emitters, edx=count
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 112
    test    rdi, rdi
    jz      .Lpb_bad
    test    edx, edx
    js      .Lpb_bad
    test    edx, edx
    jz      .Lpb_args_ok
    test    rsi, rsi
    jz      .Lpb_bad
.Lpb_args_ok:
    mov     r12, rdi
    mov     qword ptr [rsp + 8], rsi
    mov     dword ptr [rsp + 16], edx
    # ---- seed emitters ----
    xor     r13d, r13d
.Lpb_seed:
    cmp     r13d, dword ptr [rsp + 16]
    jae     .Lpb_sweep_start
    mov     rax, r13
    shl     rax, 4
    add     rax, qword ptr [rsp + 8]
    mov     ecx, dword ptr [rax + 4]
    add     ecx, 64
    cmp     ecx, 384
    jae     .Lpb_seed_next
    mov     r14d, dword ptr [rax + 12]
    test    r14d, r14d
    jle     .Lpb_seed_next
    cmp     r14d, 15
    jle     .Lpb_seed_lv_ok
    mov     r14d, 15
.Lpb_seed_lv_ok:
    mov     rdi, r12
    mov     esi, dword ptr [rax]
    mov     edx, dword ptr [rax + 4]
    mov     ecx, dword ptr [rax + 8]
    call    lw_get_block
    test    eax, eax
    js      .Lpb_seed_next
    cmp     eax, r14d
    jge     .Lpb_seed_next
    mov     rax, r13
    shl     rax, 4
    add     rax, qword ptr [rsp + 8]
    mov     rdi, r12
    mov     esi, dword ptr [rax]
    mov     edx, dword ptr [rax + 4]
    mov     ecx, dword ptr [rax + 8]
    mov     r8d, r14d
    call    lw_set_block
.Lpb_seed_next:
    inc     r13d
    jmp     .Lpb_seed

    # ---- fixed-point sweeps ----
.Lpb_sweep_start:
    xor     ebp, ebp                # changed
    xor     r13d, r13d              # chunk index
.Lpb_chunk:
    cmp     r13d, dword ptr [r12 + LW_COUNT]
    jae     .Lpb_sweep_end
    mov     rax, r13
    shl     rax, 4
    add     rax, qword ptr [r12 + LW_ENTRIES]
    mov     qword ptr [rsp + 40], rax       # entry ptr
    mov     eax, dword ptr [rax + LWE_CX]
    shl     eax, 4
    mov     dword ptr [rsp + 52], eax       # chunk base X
    mov     rax, qword ptr [rsp + 40]
    mov     eax, dword ptr [rax + LWE_CZ]
    shl     eax, 4
    mov     dword ptr [rsp + 56], eax       # chunk base Z
    mov     rax, qword ptr [rsp + 40]
    mov     rbx, qword ptr [rax + LWE_CL]
    xor     r14d, r14d              # section
.Lpb_sec:
    cmp     r14d, 24
    jae     .Lpb_chunk_next
    xor     r15d, r15d              # index
.Lpb_idx:
    cmp     r15d, 4096
    jae     .Lpb_sec_next
    mov     rdi, rbx
    mov     esi, r14d
    mov     edx, r15d
    call    chunk_light_get_block
    cmp     eax, 1
    jle     .Lpb_idx_next
    mov     dword ptr [rsp + 64], eax       # v
    dec     eax
    mov     dword ptr [rsp + 68], eax       # v-1
    mov     eax, r15d
    and     eax, 15
    add     eax, dword ptr [rsp + 52]
    mov     dword ptr [rsp + 80], eax       # world x
    mov     eax, r15d
    shr     eax, 4
    and     eax, 15
    add     eax, dword ptr [rsp + 56]
    mov     dword ptr [rsp + 84], eax       # world z
    mov     eax, r15d
    shr     eax, 8
    and     eax, 15
    mov     ecx, r14d
    shl     ecx, 4
    sub     ecx, 64
    add     eax, ecx
    mov     dword ptr [rsp + 76], eax       # world y
    # X-1
    mov     rdi, r12
    mov     esi, dword ptr [rsp + 80]
    dec     esi
    mov     edx, dword ptr [rsp + 76]
    mov     ecx, dword ptr [rsp + 84]
    mov     r8d, dword ptr [rsp + 68]
    call    lw_try_raise_block
    or      ebp, eax
    # X+1
    mov     rdi, r12
    mov     esi, dword ptr [rsp + 80]
    inc     esi
    mov     edx, dword ptr [rsp + 76]
    mov     ecx, dword ptr [rsp + 84]
    mov     r8d, dword ptr [rsp + 68]
    call    lw_try_raise_block
    or      ebp, eax
    # Z-1
    mov     rdi, r12
    mov     esi, dword ptr [rsp + 80]
    mov     edx, dword ptr [rsp + 76]
    mov     ecx, dword ptr [rsp + 84]
    dec     ecx
    mov     r8d, dword ptr [rsp + 68]
    call    lw_try_raise_block
    or      ebp, eax
    # Z+1
    mov     rdi, r12
    mov     esi, dword ptr [rsp + 80]
    mov     edx, dword ptr [rsp + 76]
    mov     ecx, dword ptr [rsp + 84]
    inc     ecx
    mov     r8d, dword ptr [rsp + 68]
    call    lw_try_raise_block
    or      ebp, eax
    # Y-1
    mov     rdi, r12
    mov     esi, dword ptr [rsp + 80]
    mov     edx, dword ptr [rsp + 76]
    dec     edx
    mov     ecx, dword ptr [rsp + 84]
    mov     r8d, dword ptr [rsp + 68]
    call    lw_try_raise_block
    or      ebp, eax
    # Y+1
    mov     rdi, r12
    mov     esi, dword ptr [rsp + 80]
    mov     edx, dword ptr [rsp + 76]
    inc     edx
    mov     ecx, dword ptr [rsp + 84]
    mov     r8d, dword ptr [rsp + 68]
    call    lw_try_raise_block
    or      ebp, eax
.Lpb_idx_next:
    inc     r15d
    jmp     .Lpb_idx
.Lpb_sec_next:
    inc     r14d
    jmp     .Lpb_sec
.Lpb_chunk_next:
    inc     r13d
    jmp     .Lpb_chunk
.Lpb_sweep_end:
    test    ebp, ebp
    jnz     .Lpb_sweep_start
    mov     eax, 1
    jmp     .Lpb_ret
.Lpb_bad:
    mov     rax, -1
.Lpb_ret:
    add     rsp, 112
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global light_world_propagate_sky
.type light_world_propagate_sky, @function
light_world_propagate_sky:
    # rdi=lw -> 1 ok / -1 bad
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 112
    test    rdi, rdi
    jz      .Lps_bad
    mov     r12, rdi
    # clear sky on every chunk
    xor     r13d, r13d
.Lps_clear:
    cmp     r13d, dword ptr [r12 + LW_COUNT]
    jae     .Lps_seed_start
    mov     rax, r13
    shl     rax, 4
    add     rax, qword ptr [r12 + LW_ENTRIES]
    mov     rdi, qword ptr [rax + LWE_CL]
    call    chunk_light_clear_sky
    inc     r13d
    jmp     .Lps_clear
    # seed top layer y=319 for all columns of all chunks
.Lps_seed_start:
    xor     r13d, r13d
.Lps_seed_chunk:
    cmp     r13d, dword ptr [r12 + LW_COUNT]
    jae     .Lps_sweep_start
    mov     rax, r13
    shl     rax, 4
    add     rax, qword ptr [r12 + LW_ENTRIES]
    mov     rbx, qword ptr [rax + LWE_CL]
    xor     r14d, r14d              # x
.Lps_seed_x:
    cmp     r14d, 16
    jae     .Lps_seed_chunk_next
    xor     r15d, r15d              # z
.Lps_seed_z:
    cmp     r15d, 16
    jae     .Lps_seed_x_next
    mov     rdi, rbx
    mov     esi, r14d
    mov     edx, 319
    mov     ecx, r15d
    mov     r8d, 15
    call    chunk_light_set_sky_xyz
    inc     r15d
    jmp     .Lps_seed_z
.Lps_seed_x_next:
    inc     r14d
    jmp     .Lps_seed_x
.Lps_seed_chunk_next:
    inc     r13d
    jmp     .Lps_seed_chunk

.Lps_sweep_start:
    xor     ebp, ebp
    xor     r13d, r13d
.Lps_chunk:
    cmp     r13d, dword ptr [r12 + LW_COUNT]
    jae     .Lps_sweep_end
    mov     rax, r13
    shl     rax, 4
    add     rax, qword ptr [r12 + LW_ENTRIES]
    mov     qword ptr [rsp + 40], rax
    mov     eax, dword ptr [rax + LWE_CX]
    shl     eax, 4
    mov     dword ptr [rsp + 52], eax
    mov     rax, qword ptr [rsp + 40]
    mov     eax, dword ptr [rax + LWE_CZ]
    shl     eax, 4
    mov     dword ptr [rsp + 56], eax
    mov     rax, qword ptr [rsp + 40]
    mov     rbx, qword ptr [rax + LWE_CL]
    mov     r14d, 23                # section 23 -> 0
.Lps_sec:
    test    r14d, r14d
    js      .Lps_chunk_next
    mov     r15d, 4095              # idx 4095 -> 0
.Lps_idx:
    test    r15d, r15d
    js      .Lps_sec_next
    mov     rdi, rbx
    mov     esi, r14d
    mov     edx, r15d
    call    chunk_light_get_sky
    cmp     eax, 1
    jl      .Lps_idx_next
    mov     dword ptr [rsp + 64], eax       # v
    dec     eax
    mov     dword ptr [rsp + 68], eax       # v-1
    mov     eax, r15d
    and     eax, 15
    add     eax, dword ptr [rsp + 52]
    mov     dword ptr [rsp + 80], eax
    mov     eax, r15d
    shr     eax, 4
    and     eax, 15
    add     eax, dword ptr [rsp + 56]
    mov     dword ptr [rsp + 84], eax
    mov     eax, r15d
    shr     eax, 8
    and     eax, 15
    mov     ecx, r14d
    shl     ecx, 4
    sub     ecx, 64
    add     eax, ecx
    mov     dword ptr [rsp + 76], eax
    # X-1, X+1, Z-1, Z+1, Y+1 lose 1; Y-1 keeps v
    mov     rdi, r12
    mov     esi, dword ptr [rsp + 80]
    dec     esi
    mov     edx, dword ptr [rsp + 76]
    mov     ecx, dword ptr [rsp + 84]
    mov     r8d, dword ptr [rsp + 68]
    call    lw_try_raise_sky
    or      ebp, eax
    mov     rdi, r12
    mov     esi, dword ptr [rsp + 80]
    inc     esi
    mov     edx, dword ptr [rsp + 76]
    mov     ecx, dword ptr [rsp + 84]
    mov     r8d, dword ptr [rsp + 68]
    call    lw_try_raise_sky
    or      ebp, eax
    mov     rdi, r12
    mov     esi, dword ptr [rsp + 80]
    mov     edx, dword ptr [rsp + 76]
    mov     ecx, dword ptr [rsp + 84]
    dec     ecx
    mov     r8d, dword ptr [rsp + 68]
    call    lw_try_raise_sky
    or      ebp, eax
    mov     rdi, r12
    mov     esi, dword ptr [rsp + 80]
    mov     edx, dword ptr [rsp + 76]
    mov     ecx, dword ptr [rsp + 84]
    inc     ecx
    mov     r8d, dword ptr [rsp + 68]
    call    lw_try_raise_sky
    or      ebp, eax
    mov     rdi, r12
    mov     esi, dword ptr [rsp + 80]
    mov     edx, dword ptr [rsp + 76]
    inc     edx
    mov     ecx, dword ptr [rsp + 84]
    mov     r8d, dword ptr [rsp + 68]
    call    lw_try_raise_sky
    or      ebp, eax
    # down: full v
    mov     rdi, r12
    mov     esi, dword ptr [rsp + 80]
    mov     edx, dword ptr [rsp + 76]
    dec     edx
    mov     ecx, dword ptr [rsp + 84]
    mov     r8d, dword ptr [rsp + 64]
    call    lw_try_raise_sky
    or      ebp, eax
.Lps_idx_next:
    dec     r15d
    jmp     .Lps_idx
.Lps_sec_next:
    dec     r14d
    jmp     .Lps_sec
.Lps_chunk_next:
    inc     r13d
    jmp     .Lps_chunk
.Lps_sweep_end:
    test    ebp, ebp
    jnz     .Lps_sweep_start
    mov     eax, 1
    jmp     .Lps_ret
.Lps_bad:
    mov     rax, -1
.Lps_ret:
    add     rsp, 112
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global light_world_propagate_all
.type light_world_propagate_all, @function
light_world_propagate_all:
    push    rbx
    push    r12
    push    r13
    test    rdi, rdi
    jz      .Lpa_bad
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, edx
    call    light_world_propagate_block
    test    rax, rax
    js      .Lpa_bad
    mov     rdi, rbx
    call    light_world_propagate_sky
    jmp     .Lpa_ret
.Lpa_bad:
    mov     rax, -1
.Lpa_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
