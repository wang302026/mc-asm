.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 9 - LevelChunk facade (chunk pos + block grid + light + heightmaps +
# block/fluid tick queues + ChunkStatus + dirty flag)
#
# Layout (96 bytes, arena):
#   +0  dword chunkX          +4  dword chunkZ
#   +8  qword ChunkGrid*      +16 qword ChunkLight*
#   +24 qword heightmaps[6] (lazily created Heightmap*, types 0..5)
#   +72 qword block TickQueue* +80 qword fluid TickQueue*
#   +88 dword status (0..11)  +92 dword dirty
#
# Coordinates: local block x/z are 0..15; world y is -64..319.
# Heightmaps are primed explicitly via level_chunk_prime_heightmap (needs a
# caller supplied block predicate); set_block only marks the chunk dirty.
#
# ABI:
#   level_chunk_create(rdi=cx, esi=cz) -> rax=lc or 0
#   level_chunk_x(rdi=lc) -> eax
#   level_chunk_z(rdi=lc) -> eax
#   level_chunk_grid(rdi=lc) -> rax ChunkGrid*
#   level_chunk_light(rdi=lc) -> rax ChunkLight*
#   level_chunk_block_ticks(rdi=lc) -> rax TickQueue*
#   level_chunk_fluid_ticks(rdi=lc) -> rax TickQueue*
#   level_chunk_status(rdi=lc) -> eax status or -1
#   level_chunk_set_status(rdi=lc, esi=status 0..11) -> eax ok
#   level_chunk_is_full(rdi=lc) -> eax 0/1 (status == 11 FULL)
#   level_chunk_status_name(edi=status) -> rax ptr, rdx len, rcx ok
#   level_chunk_status_id(rdi=ptr, rsi=len) -> eax id or -1
#   level_chunk_is_dirty(rdi=lc) -> eax 0/1
#   level_chunk_clear_dirty(rdi=lc) -> eax ok
#   level_chunk_heightmap(rdi=lc, esi=type 0..5) -> rax Heightmap* or 0
#   level_chunk_heightmap_ready(rdi=lc, esi=type) -> eax 0/1
#   level_chunk_prime_heightmap(rdi=lc, esi=type, rdx=predicate) -> eax ok
#   level_chunk_get_block(rdi=lc, esi=x, edx=y, ecx=z) -> eax state or -1
#   level_chunk_set_block(rdi=lc, esi=x, edx=y, ecx=z, r8d=state) -> eax ok
#   level_chunk_get_block_light(rdi=lc, esi=x, edx=y, ecx=z) -> eax or -1
#   level_chunk_set_block_light(rdi=lc, esi=x, edx=y, ecx=z, r8d=val) -> eax ok
#   level_chunk_get_sky_light(rdi=lc, esi=x, edx=y, ecx=z) -> eax or -1
#   level_chunk_set_sky_light(rdi=lc, esi=x, edx=y, ecx=z, r8d=val) -> eax ok
#   level_chunk_fill_section(rdi=lc, esi=section, edx=state, ecx=block_light, r8d=sky_light) -> eax ok
#   level_chunk_schedule_block_tick(rdi=lc, rsi=spec) -> eax ok
#   level_chunk_schedule_fluid_tick(rdi=lc, rsi=spec) -> eax ok
#   level_chunk_drain_block_ticks(rdi=lc, rsi=current, rdx=out, ecx=max) -> eax taken or -1
#   level_chunk_drain_fluid_ticks(rdi=lc, rsi=current, rdx=out, ecx=max) -> eax taken or -1
#   level_chunk_next_block_tick(rdi=lc) -> rax trigger or -1
#   level_chunk_next_fluid_tick(rdi=lc) -> rax trigger or -1
#   level_chunk_non_air(rdi=lc) -> eax non-air count or -1
# ---------------------------------------------------------------------------

.equ LC_CX, 0
.equ LC_CZ, 4
.equ LC_GRID, 8
.equ LC_LIGHT, 16
.equ LC_HM, 24
.equ LC_BTICKS, 72
.equ LC_FTICKS, 80
.equ LC_STATUS, 88
.equ LC_DIRTY, 92
.equ LC_SIZE, 96
.equ LC_FULL, 11
.equ LC_NSTATUS, 12

.section .rodata
lc_st0:  .ascii "EMPTY"
lc_st0e:
lc_st1:  .ascii "STRUCTURE_STARTS"
lc_st1e:
lc_st2:  .ascii "STRUCTURE_REFERENCES"
lc_st2e:
lc_st3:  .ascii "BIOMES"
lc_st3e:
lc_st4:  .ascii "NOISE"
lc_st4e:
lc_st5:  .ascii "SURFACE"
lc_st5e:
lc_st6:  .ascii "CARVERS"
lc_st6e:
lc_st7:  .ascii "FEATURES"
lc_st7e:
lc_st8:  .ascii "INITIALIZE_LIGHT"
lc_st8e:
lc_st9:  .ascii "LIGHT"
lc_st9e:
lc_st10: .ascii "SPAWN"
lc_st10e:
lc_st11: .ascii "FULL"
lc_st11e:
.align 8
lc_status_table:
    .quad lc_st0
    .long lc_st0e - lc_st0
    .long 0
    .quad lc_st1
    .long lc_st1e - lc_st1
    .long 0
    .quad lc_st2
    .long lc_st2e - lc_st2
    .long 0
    .quad lc_st3
    .long lc_st3e - lc_st3
    .long 0
    .quad lc_st4
    .long lc_st4e - lc_st4
    .long 0
    .quad lc_st5
    .long lc_st5e - lc_st5
    .long 0
    .quad lc_st6
    .long lc_st6e - lc_st6
    .long 0
    .quad lc_st7
    .long lc_st7e - lc_st7
    .long 0
    .quad lc_st8
    .long lc_st8e - lc_st8
    .long 0
    .quad lc_st9
    .long lc_st9e - lc_st9
    .long 0
    .quad lc_st10
    .long lc_st10e - lc_st10
    .long 0
    .quad lc_st11
    .long lc_st11e - lc_st11
    .long 0

.section .text

.global level_chunk_create
.type level_chunk_create, @function
level_chunk_create:
    push    rbx
    push    r12
    push    r13
    mov     r12d, edi               # cx
    mov     r13d, esi               # cz
    mov     edi, LC_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Llcc_fail
    mov     rbx, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, LC_SIZE
    call    rt_memset
    mov     dword ptr [rbx + LC_CX], r12d
    mov     dword ptr [rbx + LC_CZ], r13d
    call    chunk_grid_create
    test    rax, rax
    jz      .Llcc_fail
    mov     qword ptr [rbx + LC_GRID], rax
    call    chunk_light_create
    test    rax, rax
    jz      .Llcc_fail
    mov     qword ptr [rbx + LC_LIGHT], rax
    mov     edi, 8
    call    tick_queue_create
    test    rax, rax
    jz      .Llcc_fail
    mov     qword ptr [rbx + LC_BTICKS], rax
    mov     edi, 8
    call    tick_queue_create
    test    rax, rax
    jz      .Llcc_fail
    mov     qword ptr [rbx + LC_FTICKS], rax
    mov     rax, rbx
    jmp     .Llcc_ret
.Llcc_fail:
    xor     eax, eax
.Llcc_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global level_chunk_x
.type level_chunk_x, @function
level_chunk_x:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llcx_ret
    movsxd  rax, dword ptr [rdi + LC_CX]
.Llcx_ret:
    ret

.global level_chunk_z
.type level_chunk_z, @function
level_chunk_z:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llcz_ret
    movsxd  rax, dword ptr [rdi + LC_CZ]
.Llcz_ret:
    ret

.global level_chunk_grid
.type level_chunk_grid, @function
level_chunk_grid:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llccg_ret
    mov     rax, qword ptr [rdi + LC_GRID]
.Llccg_ret:
    ret

.global level_chunk_light
.type level_chunk_light, @function
level_chunk_light:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llccl_ret
    mov     rax, qword ptr [rdi + LC_LIGHT]
.Llccl_ret:
    ret

.global level_chunk_block_ticks
.type level_chunk_block_ticks, @function
level_chunk_block_ticks:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llccbt_ret
    mov     rax, qword ptr [rdi + LC_BTICKS]
.Llccbt_ret:
    ret

.global level_chunk_fluid_ticks
.type level_chunk_fluid_ticks, @function
level_chunk_fluid_ticks:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llccft_ret
    mov     rax, qword ptr [rdi + LC_FTICKS]
.Llccft_ret:
    ret

.global level_chunk_status
.type level_chunk_status, @function
level_chunk_status:
    test    rdi, rdi
    jz      .Llccst_bad
    mov     eax, dword ptr [rdi + LC_STATUS]
    ret
.Llccst_bad:
    mov     rax, -1
    ret

.global level_chunk_set_status
.type level_chunk_set_status, @function
level_chunk_set_status:
    test    rdi, rdi
    jz      .Llccss_bad
    cmp     esi, LC_NSTATUS - 1
    ja      .Llccss_bad
    mov     dword ptr [rdi + LC_STATUS], esi
    mov     eax, 1
    ret
.Llccss_bad:
    xor     eax, eax
    ret

.global level_chunk_is_full
.type level_chunk_is_full, @function
level_chunk_is_full:
    test    rdi, rdi
    jz      .Llccif_no
    xor     eax, eax
    cmp     dword ptr [rdi + LC_STATUS], LC_FULL
    sete    al
    movzx   eax, al
    ret
.Llccif_no:
    xor     eax, eax
    ret

.global level_chunk_status_name
.type level_chunk_status_name, @function
level_chunk_status_name:
    cmp     edi, LC_NSTATUS - 1
    ja      .Llccsn_bad
    mov     eax, edi
    shl     rax, 4
    lea     rcx, [rip + lc_status_table]
    add     rcx, rax
    mov     rax, qword ptr [rcx]
    mov     edx, dword ptr [rcx + 8]
    mov     ecx, 1
    ret
.Llccsn_bad:
    xor     eax, eax
    xor     edx, edx
    xor     ecx, ecx
    ret

.global level_chunk_status_id
.type level_chunk_status_id, @function
level_chunk_status_id:
    # rdi=ptr, rsi=len -> eax id or -1
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    xor     r13d, r13d
.Llccsi_loop:
    cmp     r13d, LC_NSTATUS
    jae     .Llccsi_no
    mov     eax, r13d
    shl     rax, 4
    lea     rcx, [rip + lc_status_table]
    add     rcx, rax
    mov     edx, dword ptr [rcx + 8]
    cmp     rdx, r12
    jne     .Llccsi_next
    mov     rdi, rbx
    mov     rsi, qword ptr [rcx]
    mov     rdx, r12
    call    rt_memcmp
    test    eax, eax
    jz      .Llccsi_found
.Llccsi_next:
    inc     r13d
    jmp     .Llccsi_loop
.Llccsi_found:
    mov     eax, r13d
    jmp     .Llccsi_ret
.Llccsi_no:
    mov     rax, -1
.Llccsi_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global level_chunk_is_dirty
.type level_chunk_is_dirty, @function
level_chunk_is_dirty:
    test    rdi, rdi
    jz      .Llccid_no
    xor     eax, eax
    cmp     dword ptr [rdi + LC_DIRTY], 0
    setne   al
    movzx   eax, al
    ret
.Llccid_no:
    xor     eax, eax
    ret

.global level_chunk_clear_dirty
.type level_chunk_clear_dirty, @function
level_chunk_clear_dirty:
    test    rdi, rdi
    jz      .Llcccd_bad
    mov     dword ptr [rdi + LC_DIRTY], 0
    mov     eax, 1
    ret
.Llcccd_bad:
    xor     eax, eax
    ret

.global level_chunk_heightmap
.type level_chunk_heightmap, @function
level_chunk_heightmap:
    # rdi=lc, esi=type 0..5 -> rax=Heightmap* (lazily created) or 0
    push    rbx
    push    r12
    test    rdi, rdi
    jz      .Llchm_fail
    cmp     esi, 5
    ja      .Llchm_fail
    mov     rbx, rdi
    mov     r12d, esi
    mov     rax, qword ptr [rbx + LC_HM + r12 * 8]
    test    rax, rax
    jnz     .Llchm_ret
    mov     edi, -64
    mov     esi, r12d
    call    heightmap_create_type
    test    rax, rax
    jz      .Llchm_fail
    mov     qword ptr [rbx + LC_HM + r12 * 8], rax
.Llchm_ret:
    pop     r12
    pop     rbx
    ret
.Llchm_fail:
    xor     eax, eax
    pop     r12
    pop     rbx
    ret

.global level_chunk_heightmap_ready
.type level_chunk_heightmap_ready, @function
level_chunk_heightmap_ready:
    test    rdi, rdi
    jz      .Llchmr_no
    cmp     esi, 5
    ja      .Llchmr_no
    xor     eax, eax
    cmp     qword ptr [rdi + LC_HM + rsi * 8], 0
    setne   al
    movzx   eax, al
    ret
.Llchmr_no:
    xor     eax, eax
    ret

.global level_chunk_prime_heightmap
.type level_chunk_prime_heightmap, @function
level_chunk_prime_heightmap:
    # rdi=lc, esi=type, rdx=predicate -> eax ok
    push    rbx
    push    r12
    push    r13
    test    rdi, rdi
    jz      .Llchmp_fail
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13, rdx
    mov     rdi, rbx
    mov     esi, r12d
    call    level_chunk_heightmap
    test    rax, rax
    jz      .Llchmp_fail
    mov     rdi, rax
    mov     rsi, qword ptr [rbx + LC_GRID]
    mov     rdx, r13
    call    heightmap_prime_from_grid
    jmp     .Llchmp_ret
.Llchmp_fail:
    xor     eax, eax
.Llchmp_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global level_chunk_get_block
.type level_chunk_get_block, @function
# rdi=lc, esi=x, edx=y, ecx=z (local x/z 0..15) -> rax state or -1
# Hot path: inlined chunk grid lookup without nested calls or register saves.
level_chunk_get_block:
    test    rdi, rdi
    jz      .Llchgb_bad
    mov     eax, esi
    or      eax, ecx
    cmp     eax, 15
    ja      .Llchgb_bad
    mov     r8, qword ptr [rdi + LC_GRID]
    test    r8, r8
    jz      .Llchgb_bad
    lea     eax, [rdx + 64]
    cmp     eax, 384
    jae     .Llchgb_bad
    shr     eax, 4
    mov     r9, qword ptr [r8 + rax * 8]
    test    r9, r9
    jz      .Llchgb_air
    and     edx, 15
    shl     edx, 8
    shl     ecx, 4
    or      edx, ecx
    or      edx, esi
    mov     eax, dword ptr [r9 + rdx * 4]
    ret
.Llchgb_air:
    xor     eax, eax
    ret
.Llchgb_bad:
    mov     rax, -1
    ret

.global level_chunk_set_block
.type level_chunk_set_block, @function
# rdi=lc, esi=x, edx=y, ecx=z, r8d=state -> eax ok
# Hot path: inline section write + dirty flag; missing section delegates to grid.
level_chunk_set_block:
    test    rdi, rdi
    jz      .Llchsb_fail
    mov     eax, esi
    or      eax, ecx
    cmp     eax, 15
    ja      .Llchsb_fail
    lea     eax, [rdx + 64]
    cmp     eax, 384
    jae     .Llchsb_fail
    mov     r9, qword ptr [rdi + LC_GRID]
    test    r9, r9
    jz      .Llchsb_fail
    shr     eax, 4
    mov     r10, qword ptr [r9 + rax * 8]
    test    r10, r10
    jz      .Llchsb_slow
    and     edx, 15
    shl     edx, 8
    shl     ecx, 4
    or      edx, ecx
    or      edx, esi
    mov     eax, dword ptr [r10 + rdx * 4]
    test    eax, eax
    jnz     .Llchsb_old_nonzero
    test    r8d, r8d
    jz      .Llchsb_store
    inc     dword ptr [r9 + 192]        # CG_NONAIR = 192
    jmp     .Llchsb_store
.Llchsb_old_nonzero:
    test    r8d, r8d
    jnz     .Llchsb_store
    dec     dword ptr [r9 + 192]
.Llchsb_store:
    mov     dword ptr [r10 + rdx * 4], r8d
    mov     dword ptr [rdi + LC_DIRTY], 1
    mov     eax, 1
    ret
.Llchsb_slow:
    push    rdi                         # save lc; also aligns stack for call
    mov     rdi, r9
    call    chunk_grid_set_block
    pop     rdi
    test    eax, eax
    jz      .Llchsb_ret
    mov     dword ptr [rdi + LC_DIRTY], 1
.Llchsb_ret:
    ret
.Llchsb_fail:
    xor     eax, eax
    ret

.global level_chunk_get_block_light
.type level_chunk_get_block_light, @function
level_chunk_get_block_light:
    test    rdi, rdi
    jz      .Llchgbl_bad
    mov     rdi, qword ptr [rdi + LC_LIGHT]
    call    chunk_light_get_block_xyz
    movsxd  rax, eax
    ret
.Llchgbl_bad:
    mov     rax, -1
    ret

.global level_chunk_set_block_light
.type level_chunk_set_block_light, @function
level_chunk_set_block_light:
    test    rdi, rdi
    jz      .Llchsbl_bad
    mov     rdi, qword ptr [rdi + LC_LIGHT]
    jmp     chunk_light_set_block_xyz
.Llchsbl_bad:
    xor     eax, eax
    ret

.global level_chunk_get_sky_light
.type level_chunk_get_sky_light, @function
level_chunk_get_sky_light:
    test    rdi, rdi
    jz      .Llchgsl_bad
    mov     rdi, qword ptr [rdi + LC_LIGHT]
    call    chunk_light_get_sky_xyz
    movsxd  rax, eax
    ret
.Llchgsl_bad:
    mov     rax, -1
    ret

.global level_chunk_set_sky_light
.type level_chunk_set_sky_light, @function
level_chunk_set_sky_light:
    test    rdi, rdi
    jz      .Llchssl_bad
    mov     rdi, qword ptr [rdi + LC_LIGHT]
    jmp     chunk_light_set_sky_xyz
.Llchssl_bad:
    xor     eax, eax
    ret

.global level_chunk_fill_section
.type level_chunk_fill_section, @function
level_chunk_fill_section:
    # rdi=lc, esi=section, edx=state, ecx=block_light, r8d=sky_light
    push    rbx
    push    r12
    push    r13
    push    r14
    test    rdi, rdi
    jz      .Llchfs_bad
    cmp     esi, 23
    ja      .Llchfs_bad
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    mov     r12d, esi
    push    r8
    mov     rdi, qword ptr [rbx + LC_GRID]
    mov     esi, r12d
    mov     edx, r13d
    call    chunk_grid_fill_section
    pop     r8
    test    eax, eax
    jz      .Llchfs_bad
    mov     rdi, qword ptr [rbx + LC_LIGHT]
    mov     esi, r12d
    mov     edx, r14d
    mov     ecx, r8d
    call    chunk_light_fill_section
    test    eax, eax
    jz      .Llchfs_bad
    mov     dword ptr [rbx + LC_DIRTY], 1
    mov     eax, 1
    jmp     .Llchfs_ret
.Llchfs_bad:
    xor     eax, eax
.Llchfs_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global level_chunk_schedule_block_tick
.type level_chunk_schedule_block_tick, @function
level_chunk_schedule_block_tick:
    test    rdi, rdi
    jz      .Llchsbt_bad
    mov     rdi, qword ptr [rdi + LC_BTICKS]
    jmp     tick_queue_schedule
.Llchsbt_bad:
    xor     eax, eax
    ret

.global level_chunk_schedule_fluid_tick
.type level_chunk_schedule_fluid_tick, @function
level_chunk_schedule_fluid_tick:
    test    rdi, rdi
    jz      .Llchsft_bad
    mov     rdi, qword ptr [rdi + LC_FTICKS]
    jmp     tick_queue_schedule
.Llchsft_bad:
    xor     eax, eax
    ret

.global level_chunk_drain_block_ticks
.type level_chunk_drain_block_ticks, @function
level_chunk_drain_block_ticks:
    # rdi=lc, rsi=current, rdx=out, ecx=max
    test    rdi, rdi
    jz      .Llchdbt_bad
    mov     rdi, qword ptr [rdi + LC_BTICKS]
    jmp     tick_queue_drain_due
.Llchdbt_bad:
    mov     rax, -1
    ret

.global level_chunk_drain_fluid_ticks
.type level_chunk_drain_fluid_ticks, @function
level_chunk_drain_fluid_ticks:
    test    rdi, rdi
    jz      .Llchdft_bad
    mov     rdi, qword ptr [rdi + LC_FTICKS]
    jmp     tick_queue_drain_due
.Llchdft_bad:
    mov     rax, -1
    ret

.global level_chunk_next_block_tick
.type level_chunk_next_block_tick, @function
level_chunk_next_block_tick:
    test    rdi, rdi
    jz      .Llchnbt_none
    mov     rdi, qword ptr [rdi + LC_BTICKS]
    jmp     tick_queue_next_trigger
.Llchnbt_none:
    mov     rax, -1
    ret

.global level_chunk_next_fluid_tick
.type level_chunk_next_fluid_tick, @function
level_chunk_next_fluid_tick:
    test    rdi, rdi
    jz      .Llchnft_none
    mov     rdi, qword ptr [rdi + LC_FTICKS]
    jmp     tick_queue_next_trigger
.Llchnft_none:
    mov     rax, -1
    ret

.global level_chunk_non_air
.type level_chunk_non_air, @function
level_chunk_non_air:
    test    rdi, rdi
    jz      .Llccna_bad
    mov     rdi, qword ptr [rdi + LC_GRID]
    call    chunk_grid_non_air
    movsxd  rax, eax
    ret
.Llccna_bad:
    mov     rax, -1
    ret

.section .note.GNU-stack,"",@progbits
