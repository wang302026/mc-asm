.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 55 - 无限区块流式生成 + 矿洞/矿脉/树/地表结构 + 下界/末地维度生成
#
# Stream (64 bytes, arena):
#   +0  qword WorldGenerator*
#   +8  qword World*
#   +16 qword seed
#   +24 dword radius (0..4)
#   +28 dword dimension (0 overworld, 1 nether, 2 end)
#   +32 dword chunksGenerated
#   +36 dword chunksDecorated
#   +40 dword cavesCarved
#   +44 dword featuresPlaced
#   +48 dword lastCx
#   +52 dword lastCz
#   +56 dword reserved / chunksAtLastMove
#   +60 dword reserved
#
# Block state palette (matches tools/gen_vanilla_textures.py textures 16..31):
#   320 netherrack 321 soul_sand 322 nether_bricks 323 lava 324 end_stone
#   325 obsidian 326 beacon 327 coal_ore 328 iron_ore 329 gold_ore
#   330 diamond_ore 331 nether_portal 332 glass 333 glowstone
#   334 quartz_block 335 end_portal_frame
#
# API:
#   cs_hash3(edi=a, esi=b, edx=c) -> eax deterministic avalanche hash
#   stream_create(rdi=gen, rsi=world, rdx=seed, ecx=radius) -> rax Stream*
#   stream_generated / stream_decorated / stream_caves / stream_features
#       (rdi=stream) -> eax
#   stream_dimension / stream_radius (rdi) -> eax
#   stream_set_dimension(rdi, esi 0..2) -> eax 1/0
#   stream_set_radius(rdi, esi 0..4) -> eax 1/0
#   stream_ensure_chunk(rdi=stream, esi=cx, edx=cz) -> rax LevelChunk* or 0
#       On-demand infinite generation. Existing chunks are returned untouched
#       (player edits survive); missing chunks are generated + decorated.
#   stream_ensure_around(rdi=stream, esi=worldX, edx=worldZ) -> eax new chunks
#       Generates a square of (2*radius+1)^2 chunks around the chunk containing
#       (worldX, worldZ). Restores no state; updates lastCx/lastCz.
#   stream_block_at(rdi=stream, esi=wx, edx=wy, ecx=wz) -> eax state or -1
#   stream_surface_y(rdi=stream, esi=wx, edx=wz) -> eax top non-air y or -1
#   stream_chunk_count(rdi=stream) -> eax chunks currently in the bound World
# ---------------------------------------------------------------------------

.equ CS_GEN, 0
.equ CS_WORLD, 8
.equ CS_SEED, 16
.equ CS_RADIUS, 24
.equ CS_DIM, 28
.equ CS_GENERATED, 32
.equ CS_DECORATED, 36
.equ CS_CAVES, 40
.equ CS_FEATURES, 44
.equ CS_LASTCX, 48
.equ CS_LASTCZ, 52
.equ CS_LASTCOUNT, 56
.equ CS_SIZE, 64

.equ ST_AIR, 0
.equ ST_WATER, 3
.equ ST_SAND, 4
.equ ST_GRASS, 6
.equ ST_LOG, 300
.equ ST_LEAVES, 301
.equ ST_DIRT, 1
.equ ST_STONE, 1
.equ ST_GRAVEL, 313
.equ ST_SNOW, 314
.equ ST_GRANITE, 315
.equ ST_ANDESITE, 316
.equ ST_DIORITE, 317
.equ ST_CLAY, 318
.equ ST_BEDROCK, 0xffff
.equ ST_NETHERRACK, 320
.equ ST_SOUL_SAND, 321
.equ ST_NETHER_BRICKS, 322
.equ ST_LAVA, 323
.equ ST_END_STONE, 324
.equ ST_OBSIDIAN, 325
.equ ST_BEACON, 326
.equ ST_COAL_ORE, 327
.equ ST_IRON_ORE, 328
.equ ST_GOLD_ORE, 329
.equ ST_DIAMOND_ORE, 330
.equ ST_NETHER_PORTAL, 331
.equ ST_GLASS, 332
.equ ST_GLOWSTONE, 333
.equ ST_QUARTZ, 334
.equ ST_END_FRAME, 335

.section .rodata
.align 4
cs_seed_cave:   .long 0x1111
cs_seed_ore:    .long 0x2222
cs_seed_tree:   .long 0x3333
cs_seed_struct: .long 0x4444
cs_seed_nether: .long 0x5151
cs_seed_end:    .long 0x6161

.section .text

# ---------------------------------------------------------------------------
.global cs_hash3
.type cs_hash3, @function
cs_hash3:
    mov     eax, edi
    imul    eax, eax, 0x9e3779b1
    mov     ecx, esi
    imul    ecx, ecx, 0x85ebca6b
    xor     eax, ecx
    mov     ecx, edx
    imul    ecx, ecx, 0xc2b2ae35
    xor     eax, ecx
    mov     ecx, eax
    shr     ecx, 16
    xor     eax, ecx
    imul    eax, eax, 0x7feb352d
    mov     ecx, eax
    shr     ecx, 15
    xor     eax, ecx
    imul    eax, eax, 0x846ca68b
    mov     ecx, eax
    shr     ecx, 16
    xor     eax, ecx
    test    eax, eax
    jnz     .Lch_ok
    mov     eax, 1
.Lch_ok:
    ret

# ---------------------------------------------------------------------------
.global stream_create
.type stream_create, @function
stream_create:
    # rdi=gen, rsi=world, rdx=seed, ecx=radius -> rax or 0
    test    rdi, rdi
    jz      .Lsc_bad
    test    rsi, rsi
    jz      .Lsc_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r12, rdi
    mov     r13, rsi
    mov     r14, rdx
    mov     r15d, ecx
    test    r15d, r15d
    jns     .Lsc_r_ok
    xor     r15d, r15d
.Lsc_r_ok:
    cmp     r15d, 4
    jle     .Lsc_r_ok2
    mov     r15d, 4
.Lsc_r_ok2:
    mov     edi, CS_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lsc_fail
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, CS_SIZE
    call    rt_memset
    mov     qword ptr [rbx + CS_GEN], r12
    mov     qword ptr [rbx + CS_WORLD], r13
    mov     qword ptr [rbx + CS_SEED], r14
    mov     dword ptr [rbx + CS_RADIUS], r15d
    mov     dword ptr [rbx + CS_LASTCX], 0x7fffffff
    mov     dword ptr [rbx + CS_LASTCZ], 0x7fffffff
    mov     rax, rbx
    jmp     .Lsc_ret
.Lsc_fail:
    xor     eax, eax
.Lsc_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lsc_bad:
    xor     eax, eax
    ret

.macro STREAM_GETTER name, off
.global \name
.type \name, @function
\name:
    xor     eax, eax
    test    rdi, rdi
    jz      1f
    mov     eax, dword ptr [rdi + \off]
1:
    ret
.endm
STREAM_GETTER stream_generated, CS_GENERATED
STREAM_GETTER stream_decorated, CS_DECORATED
STREAM_GETTER stream_caves, CS_CAVES
STREAM_GETTER stream_features, CS_FEATURES
STREAM_GETTER stream_dimension, CS_DIM
STREAM_GETTER stream_radius, CS_RADIUS

.global stream_set_dimension
.type stream_set_dimension, @function
stream_set_dimension:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lssd_ret
    cmp     esi, 2
    ja      .Lssd_ret
    mov     dword ptr [rdi + CS_DIM], esi
    mov     dword ptr [rdi + CS_LASTCX], 0x7fffffff
    mov     dword ptr [rdi + CS_LASTCZ], 0x7fffffff
    mov     eax, 1
.Lssd_ret:
    ret

.global stream_set_radius
.type stream_set_radius, @function
stream_set_radius:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lssr_ret
    test    esi, esi
    js      .Lssr_ret
    cmp     esi, 4
    jg      .Lssr_ret
    mov     dword ptr [rdi + CS_RADIUS], esi
    mov     eax, 1
.Lssr_ret:
    ret

.global stream_chunk_count
.type stream_chunk_count, @function
stream_chunk_count:
    test    rdi, rdi
    jz      .Lscc_bad
    mov     rdi, qword ptr [rdi + CS_WORLD]
    test    rdi, rdi
    jz      .Lscc_bad
    jmp     world_chunk_count
.Lscc_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# Internal: cs_put_air_if_soft
# rdi=grid, esi=lx, edx=y, ecx=lz -> eax 1 if carved else 0
# Carves stone/dirt/granite/andesite/diorite/gravel/sand/clay only.
# ---------------------------------------------------------------------------
.type cs_put_air_if_soft, @function
cs_put_air_if_soft:
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    call    chunk_grid_get_block
    cmp     eax, ST_STONE
    je      .Lcais_carve
    cmp     eax, ST_DIRT
    je      .Lcais_carve
    cmp     eax, ST_GRANITE
    je      .Lcais_carve
    cmp     eax, ST_ANDESITE
    je      .Lcais_carve
    cmp     eax, ST_DIORITE
    je      .Lcais_carve
    cmp     eax, ST_GRAVEL
    je      .Lcais_carve
    cmp     eax, ST_SAND
    je      .Lcais_carve
    cmp     eax, ST_CLAY
    je      .Lcais_carve
.Lcais_no:
    xor     eax, eax
    jmp     .Lcais_ret
.Lcais_carve:
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, r14d
    xor     r8d, r8d
    call    chunk_grid_set_block
    test    eax, eax
    jz      .Lcais_no
    mov     eax, 1
.Lcais_ret:
    add     rsp, 8
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# Internal: cs_decorate_overworld(rdi=stream, esi=cx, edx=cz, rcx=lc)
# Deterministic caves, ore blobs, trees and rare surface structures.
# All writes stay inside this 16x16 chunk.
# ---------------------------------------------------------------------------
.type cs_decorate_overworld, @function
cs_decorate_overworld:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 88
    # locals:
    # 0 stream, 8 grid, 16 cx, 20 cz, 24 loop i, 28 caves, 32 features
    # 36 lx, 40 lz, 44 y, 48 h/hash, 52 r, 56 dx, 60 dy, 64 dz, 68 tmp
    # 72 center lx, 76 center lz, 80 top y, 84 seedmix
    mov     qword ptr [rsp + 0], rdi
    mov     dword ptr [rsp + 16], esi
    mov     dword ptr [rsp + 20], edx
    mov     rdi, rcx
    call    level_chunk_grid
    test    rax, rax
    jz      .Ldow_done
    mov     qword ptr [rsp + 8], rax
    mov     dword ptr [rsp + 28], 0
    mov     dword ptr [rsp + 32], 0

    # ---- caves: 2..3 ellipsoid caverns per chunk ----
    mov     rax, qword ptr [rsp + 0]
    mov     edi, dword ptr [rax + CS_SEED]
    xor     edi, dword ptr [rip + cs_seed_cave]
    mov     esi, dword ptr [rsp + 16]
    mov     edx, dword ptr [rsp + 20]
    call    cs_hash3
    mov     dword ptr [rsp + 48], eax
    and     eax, 1
    add     eax, 2
    mov     dword ptr [rsp + 68], eax       # n caves (reuse tmp)
    mov     dword ptr [rsp + 24], 0
.Ldow_cave_loop:
    mov     eax, dword ptr [rsp + 24]
    cmp     eax, dword ptr [rsp + 68]
    jge     .Ldow_caves_done
    # h2 = hash3(seed + i*0x9e37, cx*31+i, cz*17-i)
    mov     eax, dword ptr [rsp + 24]
    imul    eax, eax, 0x9e37
    mov     edi, dword ptr [rsp + 0]
    mov     edi, dword ptr [rdi + CS_SEED]
    add     edi, eax
    mov     esi, dword ptr [rsp + 16]
    imul    esi, esi, 31
    add     esi, dword ptr [rsp + 24]
    mov     edx, dword ptr [rsp + 20]
    imul    edx, edx, 17
    sub     edx, dword ptr [rsp + 24]
    call    cs_hash3
    mov     dword ptr [rsp + 48], eax
    # lx = 2 + ((h>>4) % 12) (keeps 2 margin for r<=3 -> actually 3 margin)
    mov     eax, dword ptr [rsp + 48]
    shr     eax, 4
    xor     edx, edx
    mov     ecx, 11
    div     ecx
    add     edx, 2
    mov     dword ptr [rsp + 72], edx       # clx 2..12
    mov     eax, dword ptr [rsp + 48]
    shr     eax, 8
    xor     edx, edx
    mov     ecx, 11
    div     ecx
    add     edx, 2
    mov     dword ptr [rsp + 76], edx       # clz 2..12
    mov     eax, dword ptr [rsp + 48]
    shr     eax, 12
    xor     edx, edx
    mov     ecx, 46
    div     ecx
    add     edx, 8
    mov     dword ptr [rsp + 44], edx       # cy 8..53
    mov     eax, dword ptr [rsp + 48]
    shr     eax, 20
    and     eax, 1
    add     eax, 2
    mov     dword ptr [rsp + 52], eax       # r 2..3 (fits 2..12)
    mov     dword ptr [rsp + 56], -3
.Ldow_cdx:
    mov     eax, dword ptr [rsp + 56]
    cmp     eax, 3
    jg      .Ldow_cave_next
    mov     dword ptr [rsp + 64], -3
.Ldow_cdz:
    mov     eax, dword ptr [rsp + 64]
    cmp     eax, 3
    jg      .Ldow_cdx_next
    mov     dword ptr [rsp + 60], -2
.Ldow_cdy:
    mov     eax, dword ptr [rsp + 60]
    cmp     eax, 2
    jg      .Ldow_cdz_next
    # ellipsoid: dx^2 + dz^2 + 2*dy^2 <= r^2
    mov     eax, dword ptr [rsp + 56]
    imul    eax, eax
    mov     ecx, dword ptr [rsp + 64]
    imul    ecx, ecx
    add     eax, ecx
    mov     ecx, dword ptr [rsp + 60]
    imul    ecx, ecx
    shl     ecx, 1
    add     eax, ecx
    mov     ecx, dword ptr [rsp + 52]
    imul    ecx, ecx
    cmp     eax, ecx
    jg      .Ldow_cdy_next
    mov     esi, dword ptr [rsp + 72]
    add     esi, dword ptr [rsp + 56]
    mov     edx, dword ptr [rsp + 44]
    add     edx, dword ptr [rsp + 60]
    mov     ecx, dword ptr [rsp + 76]
    add     ecx, dword ptr [rsp + 64]
    mov     rdi, qword ptr [rsp + 8]
    call    cs_put_air_if_soft
    add     dword ptr [rsp + 28], eax
.Ldow_cdy_next:
    inc     dword ptr [rsp + 60]
    jmp     .Ldow_cdy
.Ldow_cdz_next:
    inc     dword ptr [rsp + 64]
    jmp     .Ldow_cdz
.Ldow_cdx_next:
    inc     dword ptr [rsp + 56]
    jmp     .Ldow_cdx
.Ldow_cave_next:
    inc     dword ptr [rsp + 24]
    jmp     .Ldow_cave_loop
.Ldow_caves_done:

    # ---- ore blobs: 5 blobs, state depends on depth ----
    mov     dword ptr [rsp + 24], 0
.Ldow_ore_loop:
    cmp     dword ptr [rsp + 24], 5
    jge     .Ldow_ores_done
    mov     eax, dword ptr [rsp + 24]
    imul    eax, eax, 0x45d9
    mov     edi, dword ptr [rsp + 0]
    mov     edi, dword ptr [rdi + CS_SEED]
    xor     edi, dword ptr [rip + cs_seed_ore]
    add     edi, eax
    mov     esi, dword ptr [rsp + 16]
    add     esi, dword ptr [rsp + 24]
    mov     edx, dword ptr [rsp + 20]
    sub     edx, dword ptr [rsp + 24]
    call    cs_hash3
    mov     dword ptr [rsp + 48], eax
    mov     edx, eax
    shr     edx, 4
    xor     ecx, ecx
    mov     eax, edx
    mov     ecx, 12
    xor     edx, edx
    div     ecx
    add     edx, 2
    mov     dword ptr [rsp + 72], edx       # lx 2..13
    mov     eax, dword ptr [rsp + 48]
    shr     eax, 8
    xor     edx, edx
    mov     ecx, 12
    div     ecx
    add     edx, 2
    mov     dword ptr [rsp + 76], edx       # lz 2..13
    mov     eax, dword ptr [rsp + 48]
    shr     eax, 12
    xor     edx, edx
    mov     ecx, 62
    div     ecx
    add     edx, 6
    mov     dword ptr [rsp + 44], edx       # y 6..67
    # ore state by depth
    cmp     edx, 16
    jl      .Ldow_ore_diamond
    cmp     edx, 32
    jl      .Ldow_ore_gold
    cmp     edx, 48
    jl      .Ldow_ore_iron
    mov     eax, ST_COAL_ORE
    jmp     .Ldow_ore_state
.Ldow_ore_diamond:
    mov     eax, ST_DIAMOND_ORE
    jmp     .Ldow_ore_state
.Ldow_ore_gold:
    mov     eax, ST_GOLD_ORE
    jmp     .Ldow_ore_state
.Ldow_ore_iron:
    mov     eax, ST_IRON_ORE
.Ldow_ore_state:
    mov     dword ptr [rsp + 52], eax       # ore state
    # 2x2x2 blob starting at (lx,lz,y), only replace stone
    mov     dword ptr [rsp + 56], 0
.Ldow_ore_dx:
    cmp     dword ptr [rsp + 56], 1
    jg      .Ldow_ore_next
    mov     dword ptr [rsp + 64], 0
.Ldow_ore_dz:
    cmp     dword ptr [rsp + 64], 1
    jg      .Ldow_ore_dx_next
    mov     dword ptr [rsp + 60], 0
.Ldow_ore_dy:
    cmp     dword ptr [rsp + 60], 1
    jg      .Ldow_ore_dz_next
    mov     esi, dword ptr [rsp + 72]
    add     esi, dword ptr [rsp + 56]
    mov     edx, dword ptr [rsp + 44]
    add     edx, dword ptr [rsp + 60]
    mov     ecx, dword ptr [rsp + 76]
    add     ecx, dword ptr [rsp + 64]
    mov     rdi, qword ptr [rsp + 8]
    call    chunk_grid_get_block
    cmp     eax, ST_STONE
    jne     .Ldow_ore_dy_next
    mov     rdi, qword ptr [rsp + 8]
    mov     esi, dword ptr [rsp + 72]
    add     esi, dword ptr [rsp + 56]
    mov     edx, dword ptr [rsp + 44]
    add     edx, dword ptr [rsp + 60]
    mov     ecx, dword ptr [rsp + 76]
    add     ecx, dword ptr [rsp + 64]
    mov     r8d, dword ptr [rsp + 52]
    call    chunk_grid_set_block
    add     dword ptr [rsp + 32], eax
.Ldow_ore_dy_next:
    inc     dword ptr [rsp + 60]
    jmp     .Ldow_ore_dy
.Ldow_ore_dz_next:
    inc     dword ptr [rsp + 64]
    jmp     .Ldow_ore_dz
.Ldow_ore_dx_next:
    inc     dword ptr [rsp + 56]
    jmp     .Ldow_ore_dx
.Ldow_ore_next:
    inc     dword ptr [rsp + 24]
    jmp     .Ldow_ore_loop
.Ldow_ores_done:

    # ---- trees: 1..3 per suitable chunk ----
    mov     rax, qword ptr [rsp + 0]
    mov     edi, dword ptr [rax + CS_SEED]
    xor     edi, dword ptr [rip + cs_seed_tree]
    mov     esi, dword ptr [rsp + 16]
    mov     edx, dword ptr [rsp + 20]
    call    cs_hash3
    mov     dword ptr [rsp + 48], eax
    and     eax, 3
    jz      .Ldow_trees_done              # 25% chunks have no trees
    and     eax, 1
    add     eax, 1                        # 1..2 trees
    mov     dword ptr [rsp + 68], eax
    mov     dword ptr [rsp + 24], 0
.Ldow_tree_loop:
    mov     eax, dword ptr [rsp + 24]
    cmp     eax, dword ptr [rsp + 68]
    jge     .Ldow_trees_done
    mov     eax, dword ptr [rsp + 24]
    imul    eax, eax, 0x7f4a
    mov     edi, dword ptr [rsp + 48]
    add     edi, eax
    mov     esi, dword ptr [rsp + 16]
    add     esi, dword ptr [rsp + 24]
    mov     edx, dword ptr [rsp + 20]
    add     edx, dword ptr [rsp + 24]
    call    cs_hash3
    mov     dword ptr [rsp + 52], eax       # tree hash
    mov     eax, eax
    shr     eax, 4
    xor     edx, edx
    mov     ecx, 14
    div     ecx
    add     edx, 1
    mov     dword ptr [rsp + 72], edx       # lx 1..14
    mov     eax, dword ptr [rsp + 52]
    shr     eax, 8
    xor     edx, edx
    mov     ecx, 14
    div     ecx
    add     edx, 1
    mov     dword ptr [rsp + 76], edx       # lz 1..14
    mov     rdi, qword ptr [rsp + 8]
    mov     esi, dword ptr [rsp + 72]
    mov     edx, dword ptr [rsp + 76]
    call    chunk_grid_top_non_air_y
    test    eax, eax
    js      .Ldow_tree_next
    cmp     eax, 300
    jg      .Ldow_tree_next
    mov     dword ptr [rsp + 80], eax       # top y
    mov     rdi, qword ptr [rsp + 8]
    mov     esi, dword ptr [rsp + 72]
    mov     edx, eax
    mov     ecx, dword ptr [rsp + 76]
    call    chunk_grid_get_block
    cmp     eax, ST_GRASS
    je      .Ldow_tree_ok
    cmp     eax, ST_SNOW
    jne     .Ldow_tree_next
.Ldow_tree_ok:
    # trunk height = 4 + (hash & 3) -> 4..7
    mov     eax, dword ptr [rsp + 52]
    and     eax, 3
    add     eax, 4
    mov     dword ptr [rsp + 44], eax       # height
    mov     dword ptr [rsp + 60], 1         # dy = 1..height
.Ldow_trunk_loop:
    mov     eax, dword ptr [rsp + 60]
    cmp     eax, dword ptr [rsp + 44]
    jg      .Ldow_canopy
    mov     edx, dword ptr [rsp + 80]
    add     edx, eax
    cmp     edx, 318
    jg      .Ldow_canopy
    mov     rdi, qword ptr [rsp + 8]
    mov     esi, dword ptr [rsp + 72]
    mov     ecx, dword ptr [rsp + 76]
    call    chunk_grid_get_block
    test    eax, eax
    jnz     .Ldow_trunk_next
    mov     rdi, qword ptr [rsp + 8]
    mov     esi, dword ptr [rsp + 72]
    mov     edx, dword ptr [rsp + 80]
    add     edx, dword ptr [rsp + 60]
    mov     ecx, dword ptr [rsp + 76]
    mov     r8d, ST_LOG
    call    chunk_grid_set_block
    add     dword ptr [rsp + 32], eax
.Ldow_trunk_next:
    inc     dword ptr [rsp + 60]
    jmp     .Ldow_trunk_loop
.Ldow_canopy:
    # leaves 3x3 layers at top-1..top+1 around trunk, clipped to 1..14
    mov     dword ptr [rsp + 60], -1        # dy
.Ldow_leaf_dy:
    cmp     dword ptr [rsp + 60], 1
    jg      .Ldow_tree_next
    mov     dword ptr [rsp + 56], -2        # dx
.Ldow_leaf_dx:
    cmp     dword ptr [rsp + 56], 2
    jg      .Ldow_leaf_dy_next
    mov     dword ptr [rsp + 64], -2        # dz
.Ldow_leaf_dz:
    cmp     dword ptr [rsp + 64], 2
    jg      .Ldow_leaf_dx_next
    # skip corners at |dx|==2 and |dz|==2, and random thinning
    mov     eax, dword ptr [rsp + 56]
    cdq
    xor     eax, edx
    sub     eax, edx
    cmp     eax, 2
    jne     .Ldow_leaf_ok
    mov     eax, dword ptr [rsp + 64]
    cdq
    xor     eax, edx
    sub     eax, edx
    cmp     eax, 2
    je      .Ldow_leaf_dz_next
.Ldow_leaf_ok:
    mov     esi, dword ptr [rsp + 72]
    add     esi, dword ptr [rsp + 56]
    mov     ecx, dword ptr [rsp + 76]
    add     ecx, dword ptr [rsp + 64]
    cmp     esi, 1
    jl      .Ldow_leaf_dz_next
    cmp     esi, 14
    jg      .Ldow_leaf_dz_next
    cmp     ecx, 1
    jl      .Ldow_leaf_dz_next
    cmp     ecx, 14
    jg      .Ldow_leaf_dz_next
    mov     edx, dword ptr [rsp + 80]
    add     edx, dword ptr [rsp + 44]
    add     edx, dword ptr [rsp + 60]
    cmp     edx, 318
    jg      .Ldow_leaf_dz_next
    mov     rdi, qword ptr [rsp + 8]
    call    chunk_grid_get_block
    test    eax, eax
    jnz     .Ldow_leaf_dz_next
    mov     rdi, qword ptr [rsp + 8]
    mov     esi, dword ptr [rsp + 72]
    add     esi, dword ptr [rsp + 56]
    mov     edx, dword ptr [rsp + 80]
    add     edx, dword ptr [rsp + 44]
    add     edx, dword ptr [rsp + 60]
    mov     ecx, dword ptr [rsp + 76]
    add     ecx, dword ptr [rsp + 64]
    mov     r8d, ST_LEAVES
    call    chunk_grid_set_block
    add     dword ptr [rsp + 32], eax
.Ldow_leaf_dz_next:
    inc     dword ptr [rsp + 64]
    jmp     .Ldow_leaf_dz
.Ldow_leaf_dx_next:
    inc     dword ptr [rsp + 56]
    jmp     .Ldow_leaf_dx
.Ldow_leaf_dy_next:
    inc     dword ptr [rsp + 60]
    jmp     .Ldow_leaf_dy
.Ldow_tree_next:
    inc     dword ptr [rsp + 24]
    jmp     .Ldow_tree_loop
.Ldow_trees_done:

    # ---- village-style hut structure in roughly every 12th chunk ----
    mov     rax, qword ptr [rsp + 0]
    mov     edi, dword ptr [rax + CS_SEED]
    xor     edi, dword ptr [rip + cs_seed_struct]
    mov     esi, dword ptr [rsp + 16]
    mov     edx, dword ptr [rsp + 20]
    call    cs_hash3
    mov     dword ptr [rsp + 48], eax
    xor     edx, edx
    mov     ecx, 12
    div     ecx
    test    edx, edx
    jnz     .Ldow_struct_done
    # center column local 8,8
    mov     rdi, qword ptr [rsp + 8]
    mov     esi, 8
    mov     edx, 8
    call    chunk_grid_top_non_air_y
    test    eax, eax
    js      .Ldow_struct_done
    cmp     eax, 62
    jl      .Ldow_struct_done                 # avoid ocean floors
    cmp     eax, 309
    jg      .Ldow_struct_done
    mov     dword ptr [rsp + 80], eax
    # floor y = top+1; fill 5x5 quartz floor, corner logs 4 high, roof leaves
    mov     dword ptr [rsp + 56], -2
.Ldow_hut_fx:
    cmp     dword ptr [rsp + 56], 2
    jg      .Ldow_hut_roof
    mov     dword ptr [rsp + 64], -2
.Ldow_hut_fz:
    cmp     dword ptr [rsp + 64], 2
    jg      .Ldow_hut_fx_next
    mov     esi, 8
    add     esi, dword ptr [rsp + 56]
    mov     ecx, 8
    add     ecx, dword ptr [rsp + 64]
    mov     edx, dword ptr [rsp + 80]
    inc     edx
    mov     rdi, qword ptr [rsp + 8]
    mov     r8d, ST_QUARTZ
    call    chunk_grid_set_block
    add     dword ptr [rsp + 32], eax
    # corner? |dx|==2 && |dz|==2 -> log pillar y+1..y+4
    mov     eax, dword ptr [rsp + 56]
    cdq
    xor     eax, edx
    sub     eax, edx
    cmp     eax, 2
    jne     .Ldow_hut_fz_next
    mov     eax, dword ptr [rsp + 64]
    cdq
    xor     eax, edx
    sub     eax, edx
    cmp     eax, 2
    jne     .Ldow_hut_fz_next
    mov     dword ptr [rsp + 60], 1
.Ldow_hut_pillar:
    cmp     dword ptr [rsp + 60], 4
    jg      .Ldow_hut_fz_next
    mov     rdi, qword ptr [rsp + 8]
    mov     esi, 8
    add     esi, dword ptr [rsp + 56]
    mov     edx, dword ptr [rsp + 80]
    add     edx, dword ptr [rsp + 60]
    mov     ecx, 8
    add     ecx, dword ptr [rsp + 64]
    mov     r8d, ST_LOG
    call    chunk_grid_set_block
    add     dword ptr [rsp + 32], eax
    inc     dword ptr [rsp + 60]
    jmp     .Ldow_hut_pillar
.Ldow_hut_fz_next:
    inc     dword ptr [rsp + 64]
    jmp     .Ldow_hut_fz
.Ldow_hut_fx_next:
    inc     dword ptr [rsp + 56]
    jmp     .Ldow_hut_fx
.Ldow_hut_roof:
    # roof at y=top+5, 5x5 leaves
    mov     dword ptr [rsp + 56], -2
.Ldow_hut_rx:
    cmp     dword ptr [rsp + 56], 2
    jg      .Ldow_hut_beacon
    mov     dword ptr [rsp + 64], -2
.Ldow_hut_rz:
    cmp     dword ptr [rsp + 64], 2
    jg      .Ldow_hut_rx_next
    mov     rdi, qword ptr [rsp + 8]
    mov     esi, 8
    add     esi, dword ptr [rsp + 56]
    mov     edx, dword ptr [rsp + 80]
    add     edx, 5
    mov     ecx, 8
    add     ecx, dword ptr [rsp + 64]
    mov     r8d, ST_LEAVES
    call    chunk_grid_set_block
    add     dword ptr [rsp + 32], eax
    inc     dword ptr [rsp + 64]
    jmp     .Ldow_hut_rz
.Ldow_hut_rx_next:
    inc     dword ptr [rsp + 56]
    jmp     .Ldow_hut_rx
.Ldow_hut_beacon:
    # beacon is placed inside the floor center cell above floor: y=top+2
    mov     rdi, qword ptr [rsp + 8]
    mov     esi, 8
    mov     edx, dword ptr [rsp + 80]
    add     edx, 2
    mov     ecx, 8
    mov     r8d, ST_BEACON
    call    chunk_grid_set_block
    add     dword ptr [rsp + 32], eax
.Ldow_struct_done:

    mov     rax, qword ptr [rsp + 0]
    mov     ecx, dword ptr [rsp + 28]
    add     dword ptr [rax + CS_CAVES], ecx
    mov     ecx, dword ptr [rsp + 32]
    add     dword ptr [rax + CS_FEATURES], ecx
.Ldow_done:
    add     rsp, 88
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret


# ---------------------------------------------------------------------------
# Internal: cs_generate_nether(rdi=stream, esi=cx, edx=cz, rcx=lc)
# Nether wastes: netherrack terrain, lava sea <=31, soul sand patches,
# glowstone ceiling clusters, nether-brick fortress every 5x5 chunks.
# ---------------------------------------------------------------------------
.type cs_generate_nether, @function
cs_generate_nether:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 56
    # 0 stream, 8 grid, 16 cx, 20 cz, 24 lx, 28 lz, 32 height, 36 hash
    # 40 y, 44 state, 48 tmp, 52 placed
    mov     qword ptr [rsp + 0], rdi
    mov     dword ptr [rsp + 16], esi
    mov     dword ptr [rsp + 20], edx
    mov     rdi, rcx
    call    level_chunk_grid
    test    rax, rax
    jz      .Lgn_done
    mov     qword ptr [rsp + 8], rax
    mov     dword ptr [rsp + 52], 0
    mov     dword ptr [rsp + 24], 0
.Lgn_lx:
    cmp     dword ptr [rsp + 24], 16
    jge     .Lgn_fortress
    mov     dword ptr [rsp + 28], 0
.Lgn_lz:
    cmp     dword ptr [rsp + 28], 16
    jge     .Lgn_next_lx
    # column hash using world coords
    mov     eax, dword ptr [rsp + 24]
    mov     edx, dword ptr [rsp + 16]
    shl     edx, 4
    add     eax, edx
    mov     esi, eax                        # wx
    mov     eax, dword ptr [rsp + 28]
    mov     edx, dword ptr [rsp + 20]
    shl     edx, 4
    add     eax, edx
    mov     edx, eax                        # wz
    mov     rdi, qword ptr [rsp + 0]
    mov     edi, dword ptr [rdi + CS_SEED]
    xor     edi, dword ptr [rip + cs_seed_nether]
    call    cs_hash3
    mov     dword ptr [rsp + 36], eax
    # height = 36 + hash%40 (36..75)
    shr     eax, 4
    xor     edx, edx
    mov     ecx, 40
    div     ecx
    add     edx, 36
    mov     dword ptr [rsp + 32], edx
    mov     dword ptr [rsp + 40], 0
.Lgn_y:
    cmp     dword ptr [rsp + 40], 127
    jg      .Lgn_next_lz
    mov     edx, dword ptr [rsp + 40]
    test    edx, edx
    jz      .Lgn_bedrock
    cmp     edx, 127
    je      .Lgn_bedrock
    cmp     edx, dword ptr [rsp + 32]
    jl      .Lgn_ground
    je      .Lgn_top
    cmp     edx, 31
    jle     .Lgn_lava
    # sparse glowstone ceiling: y 96..118, only if hash bits match
    cmp     edx, 96
    jl      .Lgn_air
    mov     eax, dword ptr [rsp + 36]
    shr     eax, 12
    and     eax, 31
    add     eax, 0
    cmp     edx, 100
    jl      .Lgn_air
    # glowstone if (hash>>12)%23 == y-100? use hash on y
    mov     edi, dword ptr [rsp + 36]
    xor     edi, edx
    imul    edi, edi, 0x9e3779b1
    shr     edi, 27
    cmp     edi, 1
    je      .Lgn_glow
.Lgn_air:
    xor     eax, eax
    jmp     .Lgn_store
.Lgn_bedrock:
    mov     eax, ST_BEDROCK
    jmp     .Lgn_store
.Lgn_ground:
    mov     eax, ST_NETHERRACK
    jmp     .Lgn_store
.Lgn_top:
    mov     eax, dword ptr [rsp + 36]
    test    eax, 0x100
    jz      .Lgn_ground
    mov     eax, ST_SOUL_SAND
    jmp     .Lgn_store
.Lgn_lava:
    mov     eax, ST_LAVA
    jmp     .Lgn_store
.Lgn_glow:
    mov     eax, ST_GLOWSTONE
.Lgn_store:
    mov     rdi, qword ptr [rsp + 8]
    mov     esi, dword ptr [rsp + 24]
    mov     edx, dword ptr [rsp + 40]
    mov     ecx, dword ptr [rsp + 28]
    mov     r8d, eax
    call    chunk_grid_set_block
    add     dword ptr [rsp + 52], eax
    inc     dword ptr [rsp + 40]
    jmp     .Lgn_y
.Lgn_next_lz:
    inc     dword ptr [rsp + 28]
    jmp     .Lgn_lz
.Lgn_next_lx:
    inc     dword ptr [rsp + 24]
    jmp     .Lgn_lx

.Lgn_fortress:
    # nether brick fortress platform at y=72 in chunks where cx%5==0,cz%5==0
    mov     eax, dword ptr [rsp + 16]
    test    eax, eax
    jns     .Lgn_fx_pos
    add     eax, 4
.Lgn_fx_pos:
    xor     edx, edx
    mov     ecx, 5
    div     ecx
    test    edx, edx
    jnz     .Lgn_finish
    mov     eax, dword ptr [rsp + 20]
    test    eax, eax
    jns     .Lgn_fz_pos
    add     eax, 4
.Lgn_fz_pos:
    xor     edx, edx
    mov     ecx, 5
    div     ecx
    test    edx, edx
    jnz     .Lgn_finish
    # 16x5 platform at z=5..9, y=72, nether bricks; walls at z=5 and z=9? battlements
    mov     dword ptr [rsp + 24], 0
.Lgn_fx:
    cmp     dword ptr [rsp + 24], 16
    jge     .Lgn_f_portal
    mov     dword ptr [rsp + 28], 5
.Lgn_fz:
    cmp     dword ptr [rsp + 28], 9
    jg      .Lgn_fx_next
    mov     rdi, qword ptr [rsp + 8]
    mov     esi, dword ptr [rsp + 24]
    mov     edx, 72
    mov     ecx, dword ptr [rsp + 28]
    mov     r8d, ST_NETHER_BRICKS
    call    chunk_grid_set_block
    add     dword ptr [rsp + 52], eax
    # battlements on edges z=5/9 every 2 columns, y=73..74
    cmp     dword ptr [rsp + 28], 5
    je      .Lgn_batt
    cmp     dword ptr [rsp + 28], 9
    jne     .Lgn_fz_next
.Lgn_batt:
    test    dword ptr [rsp + 24], 1
    jnz     .Lgn_fz_next
    mov     rdi, qword ptr [rsp + 8]
    mov     esi, dword ptr [rsp + 24]
    mov     edx, 73
    mov     ecx, dword ptr [rsp + 28]
    mov     r8d, ST_NETHER_BRICKS
    call    chunk_grid_set_block
    add     dword ptr [rsp + 52], eax
    mov     rdi, qword ptr [rsp + 8]
    mov     esi, dword ptr [rsp + 24]
    mov     edx, 74
    mov     ecx, dword ptr [rsp + 28]
    mov     r8d, ST_NETHER_BRICKS
    call    chunk_grid_set_block
    add     dword ptr [rsp + 52], eax
.Lgn_fz_next:
    inc     dword ptr [rsp + 28]
    jmp     .Lgn_fz
.Lgn_fx_next:
    inc     dword ptr [rsp + 24]
    jmp     .Lgn_fx
.Lgn_f_portal:
    # small nether portal frame + portal blocks at center (8,73..76,7)
    mov     dword ptr [rsp + 40], 0
.Lgn_p_loop:
    mov     eax, dword ptr [rsp + 40]
    cmp     eax, 4
    jge     .Lgn_finish
    mov     rdi, qword ptr [rsp + 8]
    mov     esi, 8
    mov     edx, 73
    add     edx, eax
    mov     ecx, 7
    mov     r8d, ST_NETHER_PORTAL
    call    chunk_grid_set_block
    add     dword ptr [rsp + 52], eax
    inc     dword ptr [rsp + 40]
    jmp     .Lgn_p_loop
.Lgn_finish:
    mov     rax, qword ptr [rsp + 0]
    mov     ecx, dword ptr [rsp + 52]
    add     dword ptr [rax + CS_FEATURES], ecx
.Lgn_done:
    add     rsp, 56
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# Internal: cs_generate_end(rdi=stream, esi=cx, edx=cz, rcx=lc)
# End dimension: origin island with exit portal + obsidian pillars; outer
# chunks contain deterministic end-stone islands floating in the void.
# ---------------------------------------------------------------------------
.type cs_generate_end, @function
cs_generate_end:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 72
    # 0 stream, 8 grid, 16 cx, 20 cz, 24 lx, 28 lz, 32 h, 36 hash
    # 40 y, 44 y0, 48 y1, 52 placed, 56 wx, 60 wz, 64 d2
    mov     qword ptr [rsp + 0], rdi
    mov     dword ptr [rsp + 16], esi
    mov     dword ptr [rsp + 20], edx
    mov     rdi, rcx
    call    level_chunk_grid
    test    rax, rax
    jz      .Lge_done
    mov     qword ptr [rsp + 8], rax
    mov     dword ptr [rsp + 52], 0
    mov     dword ptr [rsp + 24], 0
.Lge_lx:
    cmp     dword ptr [rsp + 24], 16
    jge     .Lge_pillars
    mov     dword ptr [rsp + 28], 0
.Lge_lz:
    cmp     dword ptr [rsp + 28], 16
    jge     .Lge_next_lx
    # world coords
    mov     eax, dword ptr [rsp + 16]
    shl     eax, 4
    add     eax, dword ptr [rsp + 24]
    mov     dword ptr [rsp + 56], eax
    mov     eax, dword ptr [rsp + 20]
    shl     eax, 4
    add     eax, dword ptr [rsp + 28]
    mov     dword ptr [rsp + 60], eax
    # origin island if |wx|,|wz| <= 28
    mov     eax, dword ptr [rsp + 56]
    mov     edx, eax
    sar     edx, 31
    xor     eax, edx
    sub     eax, edx
    cmp     eax, 28
    jg      .Lge_outer
    mov     eax, dword ptr [rsp + 60]
    mov     edx, eax
    sar     edx, 31
    xor     eax, edx
    sub     eax, edx
    cmp     eax, 28
    jg      .Lge_outer
    # d2 = wx^2 + wz^2
    mov     eax, dword ptr [rsp + 56]
    imul    eax, eax
    mov     ecx, dword ptr [rsp + 60]
    imul    ecx, ecx
    add     eax, ecx
    mov     dword ptr [rsp + 64], eax
    cmp     eax, 784                     # 28^2
    jg      .Lge_air_only
    # height = 64 - sqrt(d2)/5 + noise; approximate sqrt via loop? use d2/160
    mov     eax, dword ptr [rsp + 64]
    xor     edx, edx
    mov     ecx, 160
    div     ecx
    mov     ecx, 64
    sub     ecx, eax
    # hash jitter +-1
    mov     edi, dword ptr [rsp + 0]
    mov     edi, dword ptr [rdi + CS_SEED]
    mov     esi, dword ptr [rsp + 56]
    mov     edx, dword ptr [rsp + 60]
    mov     dword ptr [rsp + 44], ecx
    call    cs_hash3
    and     eax, 1
    mov     ecx, dword ptr [rsp + 44]
    add     ecx, eax
    mov     dword ptr [rsp + 48], ecx     # y1 top
    sub     ecx, 7
    mov     dword ptr [rsp + 44], ecx     # y0 bottom (top-7)
    jmp     .Lge_fill_col
.Lge_outer:
    # outer island: chunk hash decides if this chunk has an island (50%)
    mov     edi, dword ptr [rsp + 0]
    mov     edi, dword ptr [rdi + CS_SEED]
    xor     edi, dword ptr [rip + cs_seed_end]
    mov     esi, dword ptr [rsp + 16]
    mov     edx, dword ptr [rsp + 20]
    call    cs_hash3
    mov     dword ptr [rsp + 36], eax
    test    eax, 1
    jz      .Lge_air_only
    # island disc: local center 8,8 radius 5 + (hash>>1 & 1); elliptical distance
    mov     eax, dword ptr [rsp + 24]
    sub     eax, 8
    imul    eax, eax
    mov     ecx, dword ptr [rsp + 28]
    sub     ecx, 8
    imul    ecx, ecx
    add     eax, ecx
    mov     dword ptr [rsp + 64], eax
    mov     ecx, dword ptr [rsp + 36]
    shr     ecx, 1
    and     ecx, 3
    add     ecx, 5                     # radius 5..8
    imul    ecx, ecx
    cmp     eax, ecx
    jg      .Lge_air_only
    # height = 56 + ((hash>>8)%16) - d2/12
    mov     eax, dword ptr [rsp + 36]
    shr     eax, 8
    and     eax, 15
    add     eax, 56
    mov     ecx, dword ptr [rsp + 64]
    shr     ecx, 3
    sub     eax, ecx
    mov     dword ptr [rsp + 48], eax
    sub     eax, 4
    mov     dword ptr [rsp + 44], eax
    jmp     .Lge_fill_col
.Lge_air_only:
    inc     dword ptr [rsp + 28]
    jmp     .Lge_lz
.Lge_fill_col:
    # clamp y0 >= 1, y1 <= 200
    cmp     dword ptr [rsp + 44], 1
    jge     .Lge_y0_ok
    mov     dword ptr [rsp + 44], 1
.Lge_y0_ok:
    cmp     dword ptr [rsp + 48], 200
    jle     .Lge_y1_ok
    mov     dword ptr [rsp + 48], 200
.Lge_y1_ok:
    mov     eax, dword ptr [rsp + 44]
    mov     dword ptr [rsp + 40], eax
.Lge_fill_y:
    mov     eax, dword ptr [rsp + 40]
    cmp     eax, dword ptr [rsp + 48]
    jg      .Lge_next_lz
    mov     rdi, qword ptr [rsp + 8]
    mov     esi, dword ptr [rsp + 24]
    mov     edx, dword ptr [rsp + 40]
    mov     ecx, dword ptr [rsp + 28]
    mov     r8d, ST_END_STONE
    call    chunk_grid_set_block
    add     dword ptr [rsp + 52], eax
    inc     dword ptr [rsp + 40]
    jmp     .Lge_fill_y
.Lge_next_lz:
    inc     dword ptr [rsp + 28]
    jmp     .Lge_lz
.Lge_next_lx:
    inc     dword ptr [rsp + 24]
    jmp     .Lge_lx

.Lge_pillars:
    # obsidian pillars on the origin island: chunk (0,0) has 4 pillars at
    # local (4,4),(11,4),(4,11),(11,11); adjacent chunks get ring pillars too.
    # Only chunk 0,0 for simplicity, top y=84, height from surface 64 -> 84.
    cmp     dword ptr [rsp + 16], 0
    jne     .Lge_portal
    cmp     dword ptr [rsp + 20], 0
    jne     .Lge_portal
    mov     dword ptr [rsp + 24], 0
.Lge_pil_loop:
    cmp     dword ptr [rsp + 24], 4
    jge     .Lge_portal
    mov     eax, dword ptr [rsp + 24]
    lea     rcx, [rip + cs_end_pillars]
    mov     esi, dword ptr [rcx + rax*8]
    mov     ecx, dword ptr [rcx + rax*8 + 4]
    mov     dword ptr [rsp + 40], 62
.Lge_pil_y:
    cmp     dword ptr [rsp + 40], 88
    jg      .Lge_pil_next
    mov     eax, dword ptr [rsp + 24]
    lea     rcx, [rip + cs_end_pillars]
    mov     esi, dword ptr [rcx + rax*8]
    mov     ecx, dword ptr [rcx + rax*8 + 4]
    mov     rdi, qword ptr [rsp + 8]
    mov     edx, dword ptr [rsp + 40]
    mov     r8d, ST_OBSIDIAN
    call    chunk_grid_set_block
    add     dword ptr [rsp + 52], eax
    inc     dword ptr [rsp + 40]
    jmp     .Lge_pil_y
.Lge_pil_next:
    inc     dword ptr [rsp + 24]
    jmp     .Lge_pil_loop
.Lge_portal:
    # exit portal ring at (8,64..66,8) in chunk 0,0: frame ring + 1 portal core
    cmp     dword ptr [rsp + 16], 0
    jne     .Lge_finish
    cmp     dword ptr [rsp + 20], 0
    jne     .Lge_finish
    mov     dword ptr [rsp + 40], 0
.Lge_portal_loop:
    cmp     dword ptr [rsp + 40], 8
    jge     .Lge_portal_core
    lea     rcx, [rip + cs_end_ring]
    mov     eax, dword ptr [rsp + 40]
    mov     esi, dword ptr [rcx + rax*8]
    add     esi, 8
    mov     ecx, dword ptr [rcx + rax*8 + 4]
    add     ecx, 8
    mov     rdi, qword ptr [rsp + 8]
    mov     edx, 65
    mov     r8d, ST_END_FRAME
    call    chunk_grid_set_block
    add     dword ptr [rsp + 52], eax
    inc     dword ptr [rsp + 40]
    jmp     .Lge_portal_loop
.Lge_portal_core:
    mov     rdi, qword ptr [rsp + 8]
    mov     esi, 8
    mov     edx, 65
    mov     ecx, 8
    mov     r8d, ST_NETHER_PORTAL
    call    chunk_grid_set_block
    add     dword ptr [rsp + 52], eax
.Lge_finish:
    mov     rax, qword ptr [rsp + 0]
    mov     ecx, dword ptr [rsp + 52]
    add     dword ptr [rax + CS_FEATURES], ecx
.Lge_done:
    add     rsp, 72
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .rodata
.align 4
cs_end_pillars:
    .long 4, 4, 11, 4, 4, 11, 11, 11
cs_end_ring:
    .long -1, -1, 0, -1, 1, -1, 1, 0
    .long 1, 1, 0, 1, -1, 1, -1, 0
.section .text

# ---------------------------------------------------------------------------
.global stream_ensure_chunk
.type stream_ensure_chunk, @function
stream_ensure_chunk:
    # rdi=stream, esi=cx, edx=cz -> rax lc or 0
    test    rdi, rdi
    jz      .Lsec_bad_direct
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
    mov     rdi, qword ptr [rbx + CS_WORLD]
    call    world_get_chunk
    test    rax, rax
    jnz     .Lsec_ret                        # existing chunk: keep edits
    mov     rdi, qword ptr [rbx + CS_WORLD]
    mov     esi, r12d
    mov     edx, r13d
    call    world_get_or_create_chunk
    test    rax, rax
    jz      .Lsec_fail
    mov     r14, rax                        # lc
    mov     eax, dword ptr [rbx + CS_DIM]
    cmp     eax, 1
    je      .Lsec_nether
    cmp     eax, 2
    je      .Lsec_end
    # Overworld: base terrain from WorldGenerator then deterministic decorate
    mov     rdi, qword ptr [rbx + CS_GEN]
    mov     esi, r12d
    mov     edx, r13d
    mov     rcx, r14
    call    gen_column
    test    eax, eax
    jz      .Lsec_fail
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     rcx, r14
    call    cs_decorate_overworld
    jmp     .Lsec_generated
.Lsec_nether:
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     rcx, r14
    call    cs_generate_nether
    jmp     .Lsec_generated
.Lsec_end:
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     rcx, r14
    call    cs_generate_end
.Lsec_generated:
    mov     rdi, r14
    mov     esi, 11
    call    level_chunk_set_status
    inc     dword ptr [rbx + CS_GENERATED]
    inc     dword ptr [rbx + CS_DECORATED]
    mov     rax, r14
    jmp     .Lsec_ret
.Lsec_fail:
    xor     eax, eax
.Lsec_ret:
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lsec_bad_direct:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
.global stream_ensure_around
.type stream_ensure_around, @function
stream_ensure_around:
    # rdi=stream, esi=worldX, edx=worldZ -> eax new chunks generated or -1
    test    rdi, rdi
    jz      .Lsea_bad
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    mov     rbx, rdi
    mov     eax, esi
    sar     eax, 4
    mov     dword ptr [rsp + 0], eax        # ccx
    mov     eax, edx
    sar     eax, 4
    mov     dword ptr [rsp + 4], eax        # ccz
    mov     eax, dword ptr [rbx + CS_GENERATED]
    mov     dword ptr [rsp + 8], eax        # before
    mov     r12d, dword ptr [rbx + CS_RADIUS]
    neg     r12d                            # dz
.Lsea_dz:
    cmp     r12d, dword ptr [rbx + CS_RADIUS]
    jg      .Lsea_done
    mov     r13d, dword ptr [rbx + CS_RADIUS]
    neg     r13d                            # dx
.Lsea_dx:
    cmp     r13d, dword ptr [rbx + CS_RADIUS]
    jg      .Lsea_next_dz
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + 0]
    add     esi, r13d
    mov     edx, dword ptr [rsp + 4]
    add     edx, r12d
    call    stream_ensure_chunk
    inc     r13d
    jmp     .Lsea_dx
.Lsea_next_dz:
    inc     r12d
    jmp     .Lsea_dz
.Lsea_done:
    mov     eax, dword ptr [rbx + CS_GENERATED]
    sub     eax, dword ptr [rsp + 8]
    mov     ecx, dword ptr [rsp + 0]
    mov     dword ptr [rbx + CS_LASTCX], ecx
    mov     ecx, dword ptr [rsp + 4]
    mov     dword ptr [rbx + CS_LASTCZ], ecx
    mov     ecx, dword ptr [rbx + CS_GENERATED]
    mov     dword ptr [rbx + CS_LASTCOUNT], ecx
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lsea_bad:
    mov     eax, -1
    ret

# ---------------------------------------------------------------------------
.global stream_block_at
.type stream_block_at, @function
stream_block_at:
    # rdi=stream, esi=wx, edx=wy, ecx=wz -> eax state or -1
    test    rdi, rdi
    jz      .Lsba_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    mov     esi, r12d
    sar     esi, 4
    mov     edx, r14d
    sar     edx, 4
    call    stream_ensure_chunk
    test    rax, rax
    jz      .Lsba_fail
    mov     rdi, qword ptr [rbx + CS_WORLD]
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, r14d
    call    world_get_block
    jmp     .Lsba_ret
.Lsba_fail:
    mov     eax, -1
.Lsba_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lsba_bad:
    mov     eax, -1
    ret

# ---------------------------------------------------------------------------
.global stream_surface_y
.type stream_surface_y, @function
stream_surface_y:
    # rdi=stream, esi=wx, edx=wz -> eax top non-air y or -1
    test    rdi, rdi
    jz      .Lssy_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     esi, r12d
    sar     esi, 4
    mov     edx, r13d
    sar     edx, 4
    call    stream_ensure_chunk
    test    rax, rax
    jz      .Lssy_fail
    mov     rdi, rax
    call    level_chunk_grid
    test    rax, rax
    jz      .Lssy_fail
    mov     rdi, rax
    mov     esi, r12d
    and     esi, 15
    mov     edx, r13d
    and     edx, 15
    call    chunk_grid_top_non_air_y
    jmp     .Lssy_ret
.Lssy_fail:
    mov     eax, -1
.Lssy_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lssy_bad:
    mov     eax, -1
    ret

.section .note.GNU-stack,"",@progbits
