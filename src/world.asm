.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 10 - World: LevelChunk table + world clock + block/light/tick facade
#
# World (64 bytes, arena):
#   +0  qword Level* (seed / random source owner)
#   +8  dword chunkCount        +12 dword chunkCap
#   +16 qword entries ptr       ; 16-byte entries: cx dword, cz dword, lc ptr
#   +24 qword gameTime          +32 qword dayTime
#   +40 qword drainedTickTotal  +48 qword ticksPlayed
#   +56 qword reserved
#
# World block coordinates use floor division by 16 (arithmetic shift) for
# chunk lookup and world & 15 for local coordinates.
#
# API:
#   world_create(rdi=seed) -> rax=World* or 0
#   world_get_level(rdi=w) -> rax
#   world_get_seed(rdi=w) -> rax
#   world_random(rdi=w) -> rax LegacyRandomSource*
#   world_chunk_count(rdi=w) -> eax
#   world_chunk_at(rdi=w, esi=index) -> rax=entry ptr or 0
#   world_find_chunk_index(rdi=w, esi=cx, edx=cz) -> eax index or -1
#   world_get_chunk(rdi=w, esi=cx, edx=cz) -> rax=LevelChunk* or 0
#   world_get_or_create_chunk(rdi=w, esi=cx, edx=cz) -> rax=LevelChunk* or 0
#   world_unload_chunk(rdi=w, esi=cx, edx=cz) -> eax 1/0
#   world_game_time(rdi=w) -> rax
#   world_day_time(rdi=w) -> rax
#   world_set_time(rdi=w, rsi=gameTime, rdx=dayTime) -> eax 1
#   world_ticks_played(rdi=w) -> rax
#   world_drained_total(rdi=w) -> rax
#   world_tick(rdi=w, esi=ticks) -> eax 1 ok / -1 bad
#   world_get_block(rdi=w, esi=wx, edx=wy, ecx=wz) -> eax state or -1
#       (missing chunk => 0 air, bad y => -1)
#   world_set_block(rdi=w, esi=wx, edx=wy, ecx=wz, r8d=state) -> eax ok
#   world_get_block_light(rdi=w, esi=wx, edx=wy, ecx=wz) -> eax or -1
#   world_set_block_light(rdi=w, esi=wx, edx=wy, ecx=wz, r8d=val) -> eax ok
#   world_get_sky_light(rdi=w, esi=wx, edx=wy, ecx=wz) -> eax or -1
#   world_set_sky_light(rdi=w, esi=wx, edx=wy, ecx=wz, r8d=val) -> eax ok
#   world_schedule_block_tick(rdi=w, rsi=spec32 world coords) -> eax ok
#   world_schedule_fluid_tick(rdi=w, rsi=spec32 world coords) -> eax ok
#   world_clear_dirty_all(rdi=w) -> eax cleared count or -1
#   world_dirty_count(rdi=w) -> eax or -1
#   world_load_chunk_snapshot(rdi=w, rsi=buf, rdx=len) -> rax=LevelChunk* or 0
#   world_save_chunk_snapshot(rdi=w, esi=cx, edx=cz, rcx=out, r8=cap)
#       -> rax=bytes, rdx=ok
# ---------------------------------------------------------------------------

.equ WW_LEVEL, 0
.equ WW_COUNT, 8
.equ WW_CAP, 12
.equ WW_ENTRIES, 16
.equ WW_GAMETIME, 24
.equ WW_DAYTIME, 32
.equ WW_DRAINED, 40
.equ WW_TICKSPLAYED, 48
.equ WW_RESERVED, 56
.equ WW_SIZE, 64
.equ WW_INIT_CAP, 8

.equ WE_CX, 0
.equ WE_CZ, 4
.equ WE_LC, 8
.equ WE_SIZE, 16

.equ W_SPEC_TRIGGER, 0
.equ W_SPEC_X, 8
.equ W_SPEC_Y, 12
.equ W_SPEC_Z, 16
.equ W_SPEC_STATE, 20
.equ W_SPEC_PRIORITY, 24
.equ W_SPEC_SIZE, 32

.section .bss
.align 16
w_tick_scratch: .zero 2560          # 64 drained entries * 40 bytes

.section .text

.global world_create
.type world_create, @function
world_create:
    push    rbx
    push    r12
    mov     r12, rdi                # seed
    mov     edi, WW_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lwwc_fail
    mov     rbx, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, WW_SIZE
    call    rt_memset
    mov     dword ptr [rbx + WW_CAP], WW_INIT_CAP
    mov     edi, WW_INIT_CAP * WE_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lwwc_fail
    mov     qword ptr [rbx + WW_ENTRIES], rax
    mov     rdi, r12
    call    level_create
    test    rax, rax
    jz      .Lwwc_fail
    mov     qword ptr [rbx + WW_LEVEL], rax
    mov     rax, rbx
    pop     r12
    pop     rbx
    ret
.Lwwc_fail:
    xor     eax, eax
    pop     r12
    pop     rbx
    ret

.global world_get_level
.type world_get_level, @function
world_get_level:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwwgl_ret
    mov     rax, qword ptr [rdi + WW_LEVEL]
.Lwwgl_ret:
    ret

.global world_get_seed
.type world_get_seed, @function
world_get_seed:
    test    rdi, rdi
    jz      .Lwwgs_zero
    mov     rdi, qword ptr [rdi + WW_LEVEL]
    test    rdi, rdi
    jz      .Lwwgs_zero
    jmp     level_get_seed
.Lwwgs_zero:
    xor     eax, eax
    ret

.global world_random
.type world_random, @function
world_random:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwwr_ret
    mov     rdi, qword ptr [rdi + WW_LEVEL]
    test    rdi, rdi
    jz      .Lwwr_ret
    jmp     level_random
.Lwwr_ret:
    ret

.global world_chunk_count
.type world_chunk_count, @function
world_chunk_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwwcc_ret
    mov     eax, dword ptr [rdi + WW_COUNT]
.Lwwcc_ret:
    ret

.global world_chunk_at
.type world_chunk_at, @function
world_chunk_at:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwwca_ret
    test    esi, esi
    js      .Lwwca_ret
    cmp     esi, dword ptr [rdi + WW_COUNT]
    jae     .Lwwca_ret
    mov     eax, esi
    shl     rax, 4
    add     rax, qword ptr [rdi + WW_ENTRIES]
.Lwwca_ret:
    ret

.global world_find_chunk_index
.type world_find_chunk_index, @function
world_find_chunk_index:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lwwfci_ret
    mov     r8, qword ptr [rdi + WW_ENTRIES]
    mov     ecx, dword ptr [rdi + WW_COUNT]
    xor     r9d, r9d
.Lwwfci_loop:
    cmp     r9d, ecx
    jae     .Lwwfci_none
    mov     rax, r9
    shl     rax, 4
    add     rax, r8
    cmp     dword ptr [rax + WE_CX], esi
    jne     .Lwwfci_next
    cmp     dword ptr [rax + WE_CZ], edx
    je      .Lwwfci_found
.Lwwfci_next:
    inc     r9d
    jmp     .Lwwfci_loop
.Lwwfci_found:
    mov     eax, r9d
    jmp     .Lwwfci_ret
.Lwwfci_none:
    mov     eax, -1
.Lwwfci_ret:
    ret

.global world_get_chunk
.type world_get_chunk, @function
world_get_chunk:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwwgc_ret
    push    rbx
    mov     rbx, rdi
    call    world_find_chunk_index
    test    eax, eax
    js      .Lwwgc_none
    mov     ecx, eax
    mov     rax, rcx
    shl     rax, 4
    add     rax, qword ptr [rbx + WW_ENTRIES]
    mov     rax, qword ptr [rax + WE_LC]
    jmp     .Lwwgc_pop
.Lwwgc_none:
    xor     eax, eax
.Lwwgc_pop:
    pop     rbx
.Lwwgc_ret:
    ret

.global world_get_or_create_chunk
.type world_get_or_create_chunk, @function
world_get_or_create_chunk:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    test    rdi, rdi
    jz      .Lwwgoc_fail
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    call    world_find_chunk_index
    test    eax, eax
    js      .Lwwgoc_new
    mov     ecx, eax
    mov     rax, rcx
    shl     rax, 4
    add     rax, qword ptr [rbx + WW_ENTRIES]
    mov     rax, qword ptr [rax + WE_LC]
    jmp     .Lwwgoc_ret
.Lwwgoc_new:
    mov     edi, r12d
    mov     esi, r13d
    call    level_chunk_create
    test    rax, rax
    jz      .Lwwgoc_fail
    mov     r14, rax
    mov     eax, dword ptr [rbx + WW_COUNT]
    cmp     eax, dword ptr [rbx + WW_CAP]
    jb      .Lwwgoc_append
    mov     r15d, dword ptr [rbx + WW_CAP]
    shl     r15d, 1
    mov     edi, r15d
    shl     rdi, 4
    call    rt_alloc
    test    rax, rax
    jz      .Lwwgoc_fail
    mov     rdi, rax
    mov     rsi, qword ptr [rbx + WW_ENTRIES]
    mov     edx, dword ptr [rbx + WW_COUNT]
    shl     rdx, 4
    mov     r15, rax
    call    rt_memcpy
    mov     qword ptr [rbx + WW_ENTRIES], r15
    mov     eax, dword ptr [rbx + WW_CAP]
    shl     eax, 1
    mov     dword ptr [rbx + WW_CAP], eax
.Lwwgoc_append:
    mov     eax, dword ptr [rbx + WW_COUNT]
    mov     edx, eax
    shl     rdx, 4
    add     rdx, qword ptr [rbx + WW_ENTRIES]
    mov     dword ptr [rdx + WE_CX], r12d
    mov     dword ptr [rdx + WE_CZ], r13d
    mov     qword ptr [rdx + WE_LC], r14
    inc     eax
    mov     dword ptr [rbx + WW_COUNT], eax
    mov     rax, r14
    jmp     .Lwwgoc_ret
.Lwwgoc_fail:
    xor     eax, eax
.Lwwgoc_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global world_unload_chunk
.type world_unload_chunk, @function
world_unload_chunk:
    push    rbx
    push    r12
    push    r13
    test    rdi, rdi
    jz      .Lwwuc_fail
    mov     rbx, rdi
    call    world_find_chunk_index
    test    eax, eax
    js      .Lwwuc_fail
    mov     r12d, eax
    mov     r13d, dword ptr [rbx + WW_COUNT]
    dec     r13d
    cmp     r12d, r13d
    je      .Lwwuc_dec
    mov     edx, r13d
    shl     rdx, 4
    add     rdx, qword ptr [rbx + WW_ENTRIES]
    mov     eax, r12d
    shl     rax, 4
    add     rax, qword ptr [rbx + WW_ENTRIES]
    mov     rcx, qword ptr [rdx]
    mov     qword ptr [rax], rcx
    mov     rcx, qword ptr [rdx + 8]
    mov     qword ptr [rax + 8], rcx
.Lwwuc_dec:
    dec     dword ptr [rbx + WW_COUNT]
    mov     eax, 1
    jmp     .Lwwuc_ret
.Lwwuc_fail:
    xor     eax, eax
.Lwwuc_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global world_game_time
.type world_game_time, @function
world_game_time:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwwgt_ret
    mov     rax, qword ptr [rdi + WW_GAMETIME]
.Lwwgt_ret:
    ret

.global world_day_time
.type world_day_time, @function
world_day_time:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwwdt_ret
    mov     rax, qword ptr [rdi + WW_DAYTIME]
.Lwwdt_ret:
    ret

.global world_ticks_played
.type world_ticks_played, @function
world_ticks_played:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwwtp_ret
    mov     rax, qword ptr [rdi + WW_TICKSPLAYED]
.Lwwtp_ret:
    ret

.global world_drained_total
.type world_drained_total, @function
world_drained_total:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwwdtot_ret
    mov     rax, qword ptr [rdi + WW_DRAINED]
.Lwwdtot_ret:
    ret

.global world_set_time
.type world_set_time, @function
world_set_time:
    test    rdi, rdi
    jz      .Lwwst_fail
    mov     qword ptr [rdi + WW_GAMETIME], rsi
    mov     qword ptr [rdi + WW_DAYTIME], rdx
    mov     eax, 1
    ret
.Lwwst_fail:
    xor     eax, eax
    ret

.global world_tick
.type world_tick, @function
world_tick:
    # rdi=w, esi=ticks -> eax 1 / -1
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    test    rdi, rdi
    jz      .Lwwt_bad
    test    esi, esi
    js      .Lwwt_bad
    mov     rbx, rdi
    mov     r12d, esi
.Lwwt_tick_loop:
    test    r12d, r12d
    jz      .Lwwt_done
    inc     qword ptr [rbx + WW_GAMETIME]
    inc     qword ptr [rbx + WW_DAYTIME]
    inc     qword ptr [rbx + WW_TICKSPLAYED]
    xor     r13d, r13d              # chunk index
.Lwwt_chunk_loop:
    cmp     r13d, dword ptr [rbx + WW_COUNT]
    jae     .Lwwt_tick_next
    mov     rax, r13
    shl     rax, 4
    add     rax, qword ptr [rbx + WW_ENTRIES]
    mov     r14, qword ptr [rax + WE_LC]
    mov     rdi, r14
    mov     rsi, qword ptr [rbx + WW_GAMETIME]
    lea     rdx, [rip + w_tick_scratch]
    mov     ecx, 64
    call    level_chunk_drain_block_ticks
    test    eax, eax
    jle     .Lwwt_fluid
    cdqe
    add     qword ptr [rbx + WW_DRAINED], rax
.Lwwt_fluid:
    mov     rdi, r14
    mov     rsi, qword ptr [rbx + WW_GAMETIME]
    lea     rdx, [rip + w_tick_scratch]
    mov     ecx, 64
    call    level_chunk_drain_fluid_ticks
    test    eax, eax
    jle     .Lwwt_chunk_next
    cdqe
    add     qword ptr [rbx + WW_DRAINED], rax
.Lwwt_chunk_next:
    inc     r13d
    jmp     .Lwwt_chunk_loop
.Lwwt_tick_next:
    dec     r12d
    jmp     .Lwwt_tick_loop
.Lwwt_done:
    mov     eax, 1
    jmp     .Lwwt_ret
.Lwwt_bad:
    mov     rax, -1
.Lwwt_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# internal: rdi=w, esi=wx, edx=wz -> rax=lc or 0
.type world_chunk_for_block, @function
world_chunk_for_block:
    mov     eax, esi
    sar     eax, 4
    mov     ecx, edx
    sar     ecx, 4
    mov     esi, eax
    mov     edx, ecx
    jmp     world_get_chunk

.global world_get_block
.type world_get_block, @function
world_get_block:
    test    rdi, rdi
    jz      .Lwwgb_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12d, esi                # wx
    mov     r13d, edx                # wy
    mov     r14d, ecx                # wz
    mov     edx, r14d
    call    world_chunk_for_block
    test    rax, rax
    jz      .Lwwgb_zero
    mov     rdi, rax
    mov     esi, r12d
    and     esi, 15
    mov     edx, r13d
    mov     ecx, r14d
    and     ecx, 15
    call    level_chunk_get_block
    jmp     .Lwwgb_pop
.Lwwgb_zero:
    xor     eax, eax
.Lwwgb_pop:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lwwgb_bad:
    mov     rax, -1
    ret

.global world_set_block
.type world_set_block, @function
world_set_block:
    test    rdi, rdi
    jz      .Lwwsb_fail
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    mov     r15d, r8d
    mov     esi, r12d
    sar     esi, 4
    mov     edx, r14d
    sar     edx, 4
    call    world_get_or_create_chunk
    test    rax, rax
    jz      .Lwwsb_fail_pop
    mov     rdi, rax
    mov     esi, r12d
    and     esi, 15
    mov     edx, r13d
    mov     ecx, r14d
    and     ecx, 15
    mov     r8d, r15d
    call    level_chunk_set_block
    jmp     .Lwwsb_pop
.Lwwsb_fail_pop:
    xor     eax, eax
.Lwwsb_pop:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lwwsb_fail:
    xor     eax, eax
    ret

.macro WORLD_LIGHT_FN name, lcget, lcset, is_set
.global \name
.type \name, @function
\name:
.if \is_set
    test    rdi, rdi
    jz      .Lbad_\@
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    mov     r15d, r8d
    mov     esi, r12d
    mov     edx, r14d
    call    world_chunk_for_block
    test    rax, rax
    jz      .Lzero_\@
    mov     rdi, rax
    mov     esi, r12d
    and     esi, 15
    mov     edx, r13d
    mov     ecx, r14d
    and     ecx, 15
    mov     r8d, r15d
    call    \lcset
    jmp     .Lpop_\@
.Lzero_\@:
    xor     eax, eax
.Lpop_\@:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lbad_\@:
    xor     eax, eax
    ret
.else
    test    rdi, rdi
    jz      .Lbad_\@
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    mov     esi, r12d
    mov     edx, r14d
    call    world_chunk_for_block
    test    rax, rax
    jz      .Lzero_\@
    mov     rdi, rax
    mov     esi, r12d
    and     esi, 15
    mov     edx, r13d
    mov     ecx, r14d
    and     ecx, 15
    call    \lcget
    jmp     .Lpop_\@
.Lzero_\@:
    xor     eax, eax
.Lpop_\@:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lbad_\@:
    mov     rax, -1
    ret
.endif
.endm

WORLD_LIGHT_FN world_get_block_light, level_chunk_get_block_light, level_chunk_set_block_light, 0
WORLD_LIGHT_FN world_set_block_light, level_chunk_get_block_light, level_chunk_set_block_light, 1
WORLD_LIGHT_FN world_get_sky_light, level_chunk_get_sky_light, level_chunk_set_sky_light, 0
WORLD_LIGHT_FN world_set_sky_light, level_chunk_get_sky_light, level_chunk_set_sky_light, 1

# internal tick scheduler: rdi=w, rsi=spec32, edx=kind 0 block 1 fluid -> eax ok
.type world_schedule_common, @function
world_schedule_common:
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 40
    test    rdi, rdi
    jz      .Lwsc_fail
    test    rsi, rsi
    jz      .Lwsc_fail
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, edx
    mov     esi, dword ptr [r12 + W_SPEC_X]
    mov     edx, dword ptr [r12 + W_SPEC_Z]
    call    world_chunk_for_block
    test    rax, rax
    jz      .Lwsc_fail
    mov     r14, rax
    # build local TickSpec at rsp
    mov     rax, qword ptr [r12 + W_SPEC_TRIGGER]
    mov     qword ptr [rsp + 0], rax
    mov     eax, dword ptr [r12 + W_SPEC_X]
    and     eax, 15
    mov     dword ptr [rsp + 8], eax
    mov     eax, dword ptr [r12 + W_SPEC_Y]
    mov     dword ptr [rsp + 12], eax
    mov     eax, dword ptr [r12 + W_SPEC_Z]
    and     eax, 15
    mov     dword ptr [rsp + 16], eax
    mov     eax, dword ptr [r12 + W_SPEC_STATE]
    mov     dword ptr [rsp + 20], eax
    mov     eax, dword ptr [r12 + W_SPEC_PRIORITY]
    mov     dword ptr [rsp + 24], eax
    mov     rdi, r14
    lea     rsi, [rsp]
    test    r13d, r13d
    jnz     .Lwsc_fluid
    call    level_chunk_schedule_block_tick
    jmp     .Lwsc_ret
.Lwsc_fluid:
    call    level_chunk_schedule_fluid_tick
    jmp     .Lwsc_ret
.Lwsc_fail:
    xor     eax, eax
.Lwsc_ret:
    add     rsp, 40
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global world_schedule_block_tick
.type world_schedule_block_tick, @function
world_schedule_block_tick:
    xor     edx, edx
    jmp     world_schedule_common

.global world_schedule_fluid_tick
.type world_schedule_fluid_tick, @function
world_schedule_fluid_tick:
    mov     edx, 1
    jmp     world_schedule_common

.global world_clear_dirty_all
.type world_clear_dirty_all, @function
world_clear_dirty_all:
    test    rdi, rdi
    jz      .Lwwcd_bad
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    xor     r12d, r12d
    xor     r13d, r13d
.Lwwcd_loop:
    cmp     r12d, dword ptr [rbx + WW_COUNT]
    jae     .Lwwcd_done
    mov     rax, r12
    shl     rax, 4
    add     rax, qword ptr [rbx + WW_ENTRIES]
    mov     rdi, qword ptr [rax + WE_LC]
    call    level_chunk_is_dirty
    test    eax, eax
    jz      .Lwwcd_next
    mov     rax, r12
    shl     rax, 4
    add     rax, qword ptr [rbx + WW_ENTRIES]
    mov     rdi, qword ptr [rax + WE_LC]
    call    level_chunk_clear_dirty
    inc     r13d
.Lwwcd_next:
    inc     r12d
    jmp     .Lwwcd_loop
.Lwwcd_done:
    mov     eax, r13d
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lwwcd_bad:
    mov     rax, -1
    ret

.global world_dirty_count
.type world_dirty_count, @function
world_dirty_count:
    test    rdi, rdi
    jz      .Lwwdc_bad
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    xor     r12d, r12d
    xor     r13d, r13d
.Lwwdc_loop:
    cmp     r12d, dword ptr [rbx + WW_COUNT]
    jae     .Lwwdc_done
    mov     rax, r12
    shl     rax, 4
    add     rax, qword ptr [rbx + WW_ENTRIES]
    mov     rdi, qword ptr [rax + WE_LC]
    call    level_chunk_is_dirty
    add     r13d, eax
    inc     r12d
    jmp     .Lwwdc_loop
.Lwwdc_done:
    mov     eax, r13d
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lwwdc_bad:
    mov     rax, -1
    ret

.global world_load_chunk_snapshot
.type world_load_chunk_snapshot, @function
world_load_chunk_snapshot:
    # rdi=w, rsi=buf, rdx=len -> rax=lc or 0
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    test    rdi, rdi
    jz      .Lwwlcs_fail
    mov     rbx, rdi
    mov     rdi, rsi
    mov     rsi, rdx
    call    chunk_deserialize
    test    rax, rax
    jz      .Lwwlcs_fail
    mov     r12, rax
    mov     rdi, r12
    call    level_chunk_x
    mov     r13d, eax
    mov     rdi, r12
    call    level_chunk_z
    mov     r14d, eax
    mov     rdi, rbx
    mov     esi, r13d
    mov     edx, r14d
    call    world_find_chunk_index
    test    eax, eax
    js      .Lwwlcs_append
    mov     ecx, eax
    mov     rax, rcx
    shl     rax, 4
    add     rax, qword ptr [rbx + WW_ENTRIES]
    mov     qword ptr [rax + WE_LC], r12
    mov     rax, r12
    jmp     .Lwwlcs_ret
.Lwwlcs_append:
    mov     eax, dword ptr [rbx + WW_COUNT]
    cmp     eax, dword ptr [rbx + WW_CAP]
    jb      .Lwwlcs_do_append
    mov     r15d, dword ptr [rbx + WW_CAP]
    shl     r15d, 1
    mov     edi, r15d
    shl     rdi, 4
    call    rt_alloc
    test    rax, rax
    jz      .Lwwlcs_fail
    mov     rdi, rax
    mov     rsi, qword ptr [rbx + WW_ENTRIES]
    mov     edx, dword ptr [rbx + WW_COUNT]
    shl     rdx, 4
    mov     r15, rax
    call    rt_memcpy
    mov     qword ptr [rbx + WW_ENTRIES], r15
    mov     eax, dword ptr [rbx + WW_CAP]
    shl     eax, 1
    mov     dword ptr [rbx + WW_CAP], eax
.Lwwlcs_do_append:
    mov     eax, dword ptr [rbx + WW_COUNT]
    mov     edx, eax
    shl     rdx, 4
    add     rdx, qword ptr [rbx + WW_ENTRIES]
    mov     dword ptr [rdx + WE_CX], r13d
    mov     dword ptr [rdx + WE_CZ], r14d
    mov     qword ptr [rdx + WE_LC], r12
    inc     eax
    mov     dword ptr [rbx + WW_COUNT], eax
    mov     rax, r12
    jmp     .Lwwlcs_ret
.Lwwlcs_fail:
    xor     eax, eax
.Lwwlcs_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global world_save_chunk_snapshot
.type world_save_chunk_snapshot, @function
world_save_chunk_snapshot:
    # rdi=w, esi=cx, edx=cz, rcx=out, r8=cap -> rax=bytes, rdx=ok
    push    rbx
    push    r12
    push    r13
    test    rdi, rdi
    jz      .Lwwscs_fail
    mov     rbx, rcx
    mov     r12, r8
    call    world_get_chunk
    test    rax, rax
    jz      .Lwwscs_fail
    mov     rdi, rax
    mov     rsi, rbx
    mov     rdx, r12
    call    chunk_snapshot
    jmp     .Lwwscs_ret
.Lwwscs_fail:
    xor     eax, eax
    xor     edx, edx
.Lwwscs_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
