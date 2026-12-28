.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 8 - ServerLevel-lite: sparse chunk table + world clock + tick queue
#
# Level (64 bytes, arena):
#   +0  qword seed
#   +8  qword gameTime
#   +16 qword dayTime
#   +24 dword chunkCount
#   +28 dword chunkCap
#   +32 qword chunkEntries ptr (16-byte entries: cx dword, cz dword, grid qword)
#   +40 qword LegacyRandomSource state
#   +48 qword TickQueue ptr
#
# Chunk entry (16 bytes):
#   +0 dword chunkX  +4 dword chunkZ  +8 qword ChunkGrid*
#
# API:
#   level_create(rdi=seed) -> rax=level or 0
#   level_get_seed(rdi) -> rax
#   level_random(rdi) -> rax
#   level_tick_queue(rdi) -> rax TickQueue*
#   level_get_game_time(rdi) -> rax
#   level_set_game_time(rdi, rsi)
#   level_get_day_time(rdi) -> rax
#   level_set_day_time(rdi, rsi)
#   level_chunk_count(rdi) -> eax
#   level_find_chunk_index(rdi=level, esi=cx, edx=cz) -> eax index or -1
#   level_get_chunk(rdi=level, esi=cx, edx=cz) -> rax=grid or 0
#   level_get_or_create_chunk(rdi=level, esi=cx, edx=cz) -> rax=grid or 0
#   level_chunk_entry(rdi=level, esi=index) -> rax=entry ptr or 0
#   level_unload_chunk(rdi=level, esi=cx, edx=cz) -> eax 1 if removed else 0
#   level_get_block(rdi=level, esi=x, edx=y, ecx=z) -> eax state or -1
#       (missing chunk returns 0 air; invalid y returns -1)
#   level_set_block(rdi=level, esi=x, edx=y, ecx=z, r8d=state) -> eax ok
#   level_tick(rdi=level, esi=ticks) -> eax ok
#   level_schedule_tick(rdi=level, rsi=spec32) -> eax ok
#   level_drain_due_ticks(rdi=level, rsi=out_array, edx=max_out) -> eax taken|-1
#   level_next_tick_trigger(rdi=level) -> rax trigger or -1
#   level_next_random_int(rdi=level) -> eax
# ---------------------------------------------------------------------------

.equ LV_SEED, 0
.equ LV_GAMETIME, 8
.equ LV_DAYTIME, 16
.equ LV_CHUNK_COUNT, 24
.equ LV_CHUNK_CAP, 28
.equ LV_CHUNKS, 32
.equ LV_RANDOM, 40
.equ LV_TICKS, 48
.equ LV_SIZE, 64
.equ LV_INIT_CAP, 8

.equ CE_CX, 0
.equ CE_CZ, 4
.equ CE_GRID, 8
.equ CE_SIZE, 16

.section .text

.global level_create
.type level_create, @function
level_create:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     r12, rdi                # seed
    mov     edi, LV_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Llvc_fail
    mov     rbx, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, LV_SIZE
    call    rt_memset
    mov     qword ptr [rbx + LV_SEED], r12
    mov     dword ptr [rbx + LV_CHUNK_CAP], LV_INIT_CAP
    mov     edi, LV_INIT_CAP * CE_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Llvc_fail
    mov     qword ptr [rbx + LV_CHUNKS], rax
    mov     rdi, r12
    call    legacy_random_create
    test    rax, rax
    jz      .Llvc_fail
    mov     qword ptr [rbx + LV_RANDOM], rax
    mov     edi, 16
    call    tick_queue_create
    test    rax, rax
    jz      .Llvc_fail
    mov     qword ptr [rbx + LV_TICKS], rax
    mov     rax, rbx
    jmp     .Llvc_ret
.Llvc_fail:
    xor     eax, eax
.Llvc_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global level_get_seed
.type level_get_seed, @function
level_get_seed:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llvgs_ret
    mov     rax, qword ptr [rdi + LV_SEED]
.Llvgs_ret:
    ret

.global level_random
.type level_random, @function
level_random:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llvr_ret
    mov     rax, qword ptr [rdi + LV_RANDOM]
.Llvr_ret:
    ret

.global level_tick_queue
.type level_tick_queue, @function
level_tick_queue:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llvtq_ret
    mov     rax, qword ptr [rdi + LV_TICKS]
.Llvtq_ret:
    ret

.global level_get_game_time
.type level_get_game_time, @function
level_get_game_time:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llvggt_ret
    mov     rax, qword ptr [rdi + LV_GAMETIME]
.Llvggt_ret:
    ret

.global level_set_game_time
.type level_set_game_time, @function
level_set_game_time:
    test    rdi, rdi
    jz      .Llvssgt_ret
    mov     qword ptr [rdi + LV_GAMETIME], rsi
.Llvssgt_ret:
    ret

.global level_get_day_time
.type level_get_day_time, @function
level_get_day_time:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llvggd_ret
    mov     rax, qword ptr [rdi + LV_DAYTIME]
.Llvggd_ret:
    ret

.global level_set_day_time
.type level_set_day_time, @function
level_set_day_time:
    test    rdi, rdi
    jz      .Llvssdt_ret
    mov     qword ptr [rdi + LV_DAYTIME], rsi
.Llvssdt_ret:
    ret

.global level_chunk_count
.type level_chunk_count, @function
level_chunk_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llvcc_ret
    mov     eax, dword ptr [rdi + LV_CHUNK_COUNT]
.Llvcc_ret:
    ret

.global level_find_chunk_index
.type level_find_chunk_index, @function
level_find_chunk_index:
    test    rdi, rdi
    jz      .Llvfci_no
    mov     r8d, dword ptr [rdi + LV_CHUNK_COUNT]
    mov     r9, qword ptr [rdi + LV_CHUNKS]
    xor     eax, eax
.Llvfci_loop:
    cmp     eax, r8d
    jae     .Llvfci_no
    mov     ecx, eax
    shl     rcx, 4
    cmp     dword ptr [r9 + rcx + CE_CX], esi
    jne     .Llvfci_next
    cmp     dword ptr [r9 + rcx + CE_CZ], edx
    je      .Llvfci_ret
.Llvfci_next:
    inc     eax
    jmp     .Llvfci_loop
.Llvfci_no:
    mov     rax, -1
.Llvfci_ret:
    ret

.global level_get_chunk
.type level_get_chunk, @function
level_get_chunk:
    test    rdi, rdi
    jz      .Llvgtc_no
    mov     r8d, dword ptr [rdi + LV_CHUNK_COUNT]
    mov     r9, qword ptr [rdi + LV_CHUNKS]
    xor     eax, eax
.Llvgtc_loop:
    cmp     eax, r8d
    jae     .Llvgtc_no
    mov     ecx, eax
    shl     rcx, 4
    cmp     dword ptr [r9 + rcx + CE_CX], esi
    jne     .Llvgtc_next
    cmp     dword ptr [r9 + rcx + CE_CZ], edx
    je      .Llvgtc_found
.Llvgtc_next:
    inc     eax
    jmp     .Llvgtc_loop
.Llvgtc_found:
    mov     rax, qword ptr [r9 + rcx + CE_GRID]
    ret
.Llvgtc_no:
    xor     eax, eax
    ret

.global level_chunk_entry
.type level_chunk_entry, @function
level_chunk_entry:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llvce_ret
    cmp     esi, dword ptr [rdi + LV_CHUNK_COUNT]
    jae     .Llvce_ret
    mov     rax, qword ptr [rdi + LV_CHUNKS]
    mov     ecx, esi
    shl     rcx, 4
    add     rax, rcx
.Llvce_ret:
    ret

.global level_get_or_create_chunk
.type level_get_or_create_chunk, @function
level_get_or_create_chunk:
    # rdi=level, esi=cx, edx=cz
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12d, esi               # cx
    mov     r13d, edx               # cz
    test    rbx, rbx
    jz      .Llvgoc_fail
    # existing?
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    call    level_get_chunk
    test    rax, rax
    jnz     .Llvgoc_ret
    # capacity grows when count == cap
    mov     eax, dword ptr [rbx + LV_CHUNK_COUNT]
    cmp     eax, dword ptr [rbx + LV_CHUNK_CAP]
    jb      .Llvgoc_alloc_grid
    mov     r14d, dword ptr [rbx + LV_CHUNK_CAP]
    shl     r14d, 1
    mov     edi, r14d
    shl     edi, 4                  # *16
    call    rt_alloc
    test    rax, rax
    jz      .Llvgoc_fail
    mov     rbp, rax
    mov     rdi, rax
    mov     rsi, qword ptr [rbx + LV_CHUNKS]
    mov     edx, dword ptr [rbx + LV_CHUNK_COUNT]
    shl     edx, 4
    call    rt_memcpy
    mov     qword ptr [rbx + LV_CHUNKS], rbp
    mov     dword ptr [rbx + LV_CHUNK_CAP], r14d
.Llvgoc_alloc_grid:
    call    chunk_grid_create
    test    rax, rax
    jz      .Llvgoc_fail
    mov     rbp, rax                # grid
    mov     ecx, dword ptr [rbx + LV_CHUNK_COUNT]
    mov     rdx, qword ptr [rbx + LV_CHUNKS]
    mov     eax, ecx
    shl     rax, 4
    add     rdx, rax
    mov     dword ptr [rdx + CE_CX], r12d
    mov     dword ptr [rdx + CE_CZ], r13d
    mov     qword ptr [rdx + CE_GRID], rbp
    inc     ecx
    mov     dword ptr [rbx + LV_CHUNK_COUNT], ecx
    mov     rax, rbp
    jmp     .Llvgoc_ret
.Llvgoc_fail:
    xor     eax, eax
.Llvgoc_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global level_unload_chunk
.type level_unload_chunk, @function
level_unload_chunk:
    # rdi=level, esi=cx, edx=cz -> 1 removed, 0 not found/bad
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    test    rbx, rbx
    jz      .Llvuc_no
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    call    level_find_chunk_index
    test    eax, eax
    js      .Llvuc_no
    mov     ecx, dword ptr [rbx + LV_CHUNK_COUNT]
    dec     ecx
    mov     dword ptr [rbx + LV_CHUNK_COUNT], ecx
    # move last entry into removed slot (if not last)
    cmp     eax, ecx
    je      .Llvuc_ok
    mov     rdx, qword ptr [rbx + LV_CHUNKS]
    mov     r8d, eax
    shl     r8, 4
    mov     r9d, ecx
    shl     r9, 4
    mov     r10, qword ptr [rdx + r9]
    mov     qword ptr [rdx + r8], r10
    mov     r10, qword ptr [rdx + r9 + 8]
    mov     qword ptr [rdx + r8 + 8], r10
.Llvuc_ok:
    mov     eax, 1
    jmp     .Llvuc_ret
.Llvuc_no:
    xor     eax, eax
.Llvuc_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global level_get_block
.type level_get_block, @function
level_get_block:
    # rdi=level, esi=x, edx=y, ecx=z -> eax state or -1; missing chunk => 0
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12d, esi               # x
    mov     r13d, edx               # y
    mov     r14d, ecx               # z
    test    rbx, rbx
    jz      .Llvgb_bad
    mov     edi, r13d
    call    chunk_grid_y_to_section
    test    eax, eax
    js      .Llvgb_bad
    # cx = x >> 4, cz = z >> 4, lx = x & 15, lz = z & 15
    mov     esi, r12d
    sar     esi, 4
    mov     edx, r14d
    sar     edx, 4
    mov     rdi, rbx
    call    level_get_chunk
    test    rax, rax
    jz      .Llvgb_air
    mov     r15, rax
    mov     rdi, r15
    mov     esi, r12d
    and     esi, 15
    mov     edx, r13d
    mov     ecx, r14d
    and     ecx, 15
    call    chunk_grid_get_block
    jmp     .Llvgb_ret
.Llvgb_air:
    xor     eax, eax
    jmp     .Llvgb_ret
.Llvgb_bad:
    mov     rax, -1
.Llvgb_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global level_set_block
.type level_set_block, @function
level_set_block:
    # rdi=level, esi=x, edx=y, ecx=z, r8d=state -> eax ok
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12d, esi               # x
    mov     r13d, edx               # y
    mov     r14d, ecx               # z
    mov     r15d, r8d               # state
    test    rbx, rbx
    jz      .Llvsb_fail
    mov     edi, r13d
    call    chunk_grid_y_to_section
    test    eax, eax
    js      .Llvsb_fail
    mov     esi, r12d
    sar     esi, 4
    mov     edx, r14d
    sar     edx, 4
    mov     rdi, rbx
    call    level_get_or_create_chunk
    test    rax, rax
    jz      .Llvsb_fail
    mov     rbp, rax
    mov     rdi, rbp
    mov     esi, r12d
    and     esi, 15
    mov     edx, r13d
    mov     ecx, r14d
    and     ecx, 15
    mov     r8d, r15d
    call    chunk_grid_set_block
    jmp     .Llvsb_ret
.Llvsb_fail:
    xor     eax, eax
.Llvsb_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global level_tick
.type level_tick, @function
level_tick:
    test    rdi, rdi
    jz      .Llvtick_bad
    test    esi, esi
    js      .Llvtick_bad
    movsxd  rax, esi
    add     qword ptr [rdi + LV_GAMETIME], rax
    add     qword ptr [rdi + LV_DAYTIME], rax
    mov     eax, 1
    ret
.Llvtick_bad:
    xor     eax, eax
    ret

.global level_schedule_tick
.type level_schedule_tick, @function
level_schedule_tick:
    # rdi=level, rsi=spec32
    test    rdi, rdi
    jz      .Llvst_bad
    mov     rdi, qword ptr [rdi + LV_TICKS]
    test    rdi, rdi
    jz      .Llvst_bad
    jmp     tick_queue_schedule
.Llvst_bad:
    xor     eax, eax
    ret

.global level_drain_due_ticks
.type level_drain_due_ticks, @function
level_drain_due_ticks:
    # rdi=level, rsi=out_array, edx=max_out -> eax taken or -1
    test    rdi, rdi
    jz      .Llvddt_bad
    mov     rax, qword ptr [rdi + LV_TICKS]
    test    rax, rax
    jz      .Llvddt_bad
    mov     ecx, edx
    mov     rdx, rsi
    mov     rsi, qword ptr [rdi + LV_GAMETIME]
    mov     rdi, rax
    jmp     tick_queue_drain_due
.Llvddt_bad:
    mov     rax, -1
    ret

.global level_next_tick_trigger
.type level_next_tick_trigger, @function
level_next_tick_trigger:
    test    rdi, rdi
    jz      .Llvntt_none
    mov     rdi, qword ptr [rdi + LV_TICKS]
    jmp     tick_queue_next_trigger
.Llvntt_none:
    mov     rax, -1
    ret

.global level_next_random_int
.type level_next_random_int, @function
level_next_random_int:
    test    rdi, rdi
    jz      .Llvnri_zero
    mov     rdi, qword ptr [rdi + LV_RANDOM]
    jmp     legacy_random_next_int
.Llvnri_zero:
    xor     eax, eax
    ret

.section .note.GNU-stack,"",@progbits
