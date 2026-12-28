.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 11 - Biomes + deterministic noise terrain generator
#
# Biome (64 bytes):
#   +0 dword id, +4 dword flags, +8 qword name
#   +16 float temperature, +20 float downfall
#   +24 float baseHeight, +28 float heightVariation
#   +32 dword surfaceBlock, +36 dword fillerBlock
#   +40 dword waterBlock, +44 dword fogColor
#   +48 dword skyColor, +52 dword waterColor
#   +56 qword reserved
#
# BiomeRegistry (24 bytes): +0 count, +4 cap, +8 entries ptr (Biome* array)
#
# WorldGenerator (96 bytes):
#   +0 qword World* (nullable)
#   +8 qword NoisePerm*
#   +16 qword BiomeRegistry*
#   +24 qword BlockBehaviourTable*
#   +32 qword seed
#   +40 dword seaLevel (default 63)
#   +44 dword baseHeight (default 64)
#   +48 double noiseScale (default 48.0)
#   +56 double heightScale (default 24.0)
#   +64 dword grassBlock (default 6)
#   +68 dword dirtBlock (default 1)
#   +72 dword stoneBlock (default 1)
#   +76 dword waterBlock (default 3)
#   +80 dword bedrockBlock (default 1)
#   +84 dword airBlock (default 0)
#   +88 dword sandBlock (default 4)
#   +92 dword reserved
#   +96 dword snowBlock (default 4)
#   +100 dword gravelBlock (default 1)
#   +104 dword graniteBlock (default 1)
#   +108 dword andesiteBlock (default 1)
#   +112 dword dioriteBlock (default 1)
#   +116 dword clayBlock (default 1)
#
# API:
#   biome_create(rdi=id, rsi=name, xmm0=temperature, xmm1=downfall,
#                edx=surfaceBlock, ecx=fillerBlock) -> rax Biome*
#   biome_id/flags/surface_block/filler_block/water_block/fog_color/
#   biome_sky_color/water_color(rdi) -> eax
#   biome_name(rdi) -> rax
#   biome_temperature/downfall/base_height/height_variation(rdi) -> xmm0
#   biome_set_temperature(rdi, xmm0) -> eax
#   biome_set_downfall(rdi, xmm0) -> eax
#   biome_set_height(rdi, xmm0=base, xmm1=variation) -> eax
#   biome_set_colors(rdi, esi=sky, edx=water, ecx=fog) -> eax
#   biome_registry_create() -> rax
#   biome_register(rdi=reg, rsi=biome) -> eax index / -1
#   biome_registry_count(rdi) -> eax
#   biome_registry_at(rdi, esi=index) -> rax
#   biome_find_by_id(rdi=reg, esi=id) -> eax index / -1
#   biome_find_by_name(rdi=reg, rsi=name) -> eax index / -1
#   biome_registry_get(rdi=reg, esi=id) -> rax Biome* or 0
#   biome_registry_default() -> rax registry with 4 biomes:
#       id 0 ocean, id 1 plains, id 2 desert, id 3 snowy_taiga
#   gen_create(rdi=world, rsi=biomeRegistry, rdx=blockTable, rcx=seed) -> rax
#   gen_noise_perm(rdi=gen) -> rax
#   gen_seed(rdi=gen) -> rax
#   gen_sea_level(rdi=gen) -> eax
#   gen_set_sea_level(rdi, esi) -> eax 1
#   gen_set_block_ids(rdi, esi=grass, edx=dirt, ecx=stone, r8d=water,
#                     r9d=bedrock) -> eax 1
#   gen_set_extra_ids(rdi, esi=snow, edx=gravel, ecx=granite,
#                     r8d=andesite, r9d=diorite, [rsp+8]=clay) -> eax 1
#   gen_height_at(rdi=gen, esi=wx, edx=wz) -> eax surface height
#   gen_biome_id_at(rdi=gen, esi=wx, edx=wz) -> eax biome id (0..3)
#   gen_block_at(rdi=gen, esi=wx, edx=wy, ecx=wz) -> eax block state
#   gen_column(rdi=gen, esi=cx, edx=cz, rcx=LevelChunk*) -> eax 1/0
#   gen_chunk(rdi=gen, esi=cx, edx=cz) -> rax LevelChunk* or 0
#   gen_generate_region(rdi=gen, esi=centerCx, edx=centerCz, ecx=radius)
#       -> eax chunks generated or -1
# ---------------------------------------------------------------------------

.equ BI_ID, 0
.equ BI_FLAGS, 4
.equ BI_NAME, 8
.equ BI_TEMP, 16
.equ BI_DOWNFALL, 20
.equ BI_BASEH, 24
.equ BI_VARH, 28
.equ BI_SURFACE, 32
.equ BI_FILLER, 36
.equ BI_WATER, 40
.equ BI_FOG, 44
.equ BI_SKY, 48
.equ BI_WATERCOL, 52
.equ BI_RESERVED, 56
.equ BI_SIZE, 64

.equ BR_COUNT, 0
.equ BR_CAP, 4
.equ BR_ENTRIES, 8
.equ BR_SIZE, 24
.equ BR_INIT_CAP, 8

.equ WG_WORLD, 0
.equ WG_PERM, 8
.equ WG_BIOMES, 16
.equ WG_BLOCKS, 24
.equ WG_SEED, 32
.equ WG_SEALEVEL, 40
.equ WG_BASEHEIGHT, 44
.equ WG_NOISESCALE, 48
.equ WG_HEIGHTSCALE, 56
.equ WG_GRASS, 64
.equ WG_DIRT, 68
.equ WG_STONE, 72
.equ WG_WATER, 76
.equ WG_BEDROCK, 80
.equ WG_AIR, 84
.equ WG_SAND, 88
.equ WG_RESERVED, 92
.equ WG_SNOW, 96
.equ WG_GRAVEL, 100
.equ WG_GRANITE, 104
.equ WG_ANDESITE, 108
.equ WG_DIORITE, 112
.equ WG_CLAY, 116
.equ WG_SIZE, 128

.section .rodata
.align 8
wg_g_zero:   .double 0.0
wg_g_one:    .double 1.0
wg_g_two:    .double 2.0
wg_g_half:   .double 0.5
wg_g_48:     .double 48.0
wg_g_24:     .double 24.0
wg_g_256:    .double 256.0
wg_g_0_2:    .double 0.2
wg_g_n0_2:   .double -0.2
wg_g_16:     .double 16.0
wg_g_0_75:   .double 0.75
wg_g_0_6:    .double 0.6
wg_g_n0_5:   .double -0.5
wg_g_180:    .double 180.0
wg_g_56:     .double 56.0
wg_g_110:    .double 110.0
wg_g_30:     .double 30.0
wg_g_14:     .double 14.0
wg_g_70:     .double 70.0
wg_g_63:     .double 63.0
wg_g_67:     .double 67.0
wg_g_1000:   .double 1000.0
wg_g_500:    .double 500.0
wg_g_0_02:   .double 0.02
wg_g_0_35:   .double 0.35
wg_g_3:      .double 3.0
wg_g_n62:    .double -62.0
wg_g_300:    .double 300.0
wg_g_230:    .double 230.0
wg_g_170:    .double 170.0
wg_g_n0_22:  .double -0.22
wg_g_0_20:   .double 0.20
wg_g_n0_30:  .double -0.30
wg_g_0_24:   .double 0.24
wg_g_0_12:   .double 0.12
.align 16
wg_g_abs_mask:
    .quad 0x7fffffffffffffff
    .quad 0x7fffffffffffffff
bname_ocean:  .asciz "ocean"
bname_plains: .asciz "plains"
bname_desert: .asciz "desert"
bname_snowy:  .asciz "snowy_taiga"

.section .text

.global biome_create
.type biome_create, @function
biome_create:
    # rdi=id, rsi=name, xmm0=temp, xmm1=downfall, edx=surface, ecx=filler
    push    rbx
    push    r12
    push    r13
    sub     rsp, 32
    mov     dword ptr [rsp + 0], edi
    mov     r12, rsi
    mov     dword ptr [rsp + 4], edx
    mov     dword ptr [rsp + 8], ecx
    movsd   qword ptr [rsp + 16], xmm0
    movsd   qword ptr [rsp + 24], xmm1
    mov     edi, BI_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lbc_fail
    mov     rbx, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, BI_SIZE
    call    rt_memset
    mov     eax, dword ptr [rsp + 0]
    mov     dword ptr [rbx + BI_ID], eax
    mov     qword ptr [rbx + BI_NAME], r12
    movsd   xmm0, qword ptr [rsp + 16]
    cvtsd2ss xmm1, xmm0
    movss   dword ptr [rbx + BI_TEMP], xmm1
    movsd   xmm0, qword ptr [rsp + 24]
    cvtsd2ss xmm1, xmm0
    movss   dword ptr [rbx + BI_DOWNFALL], xmm1
    mov     eax, dword ptr [rsp + 4]
    mov     dword ptr [rbx + BI_SURFACE], eax
    mov     eax, dword ptr [rsp + 8]
    mov     dword ptr [rbx + BI_FILLER], eax
    mov     rax, rbx
    jmp     .Lbc_ret
.Lbc_fail:
    xor     eax, eax
.Lbc_ret:
    add     rsp, 32
    pop     r13
    pop     r12
    pop     rbx
    ret

.macro BI_GET32 name, off
.global \name
.type \name, @function
\name:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbig_end_\@
    mov     eax, dword ptr [rdi + \off]
.Lbig_end_\@:
    ret
.endm

BI_GET32 biome_id, BI_ID
BI_GET32 biome_flags, BI_FLAGS
BI_GET32 biome_surface_block, BI_SURFACE
BI_GET32 biome_filler_block, BI_FILLER
BI_GET32 biome_water_block, BI_WATER
BI_GET32 biome_fog_color, BI_FOG
BI_GET32 biome_sky_color, BI_SKY
BI_GET32 biome_water_color, BI_WATERCOL

.global biome_name
.type biome_name, @function
biome_name:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbin_ret
    mov     rax, qword ptr [rdi + BI_NAME]
.Lbin_ret:
    ret

.macro BI_GETF name, off
.global \name
.type \name, @function
\name:
    pxor    xmm0, xmm0
    test    rdi, rdi
    jz      .Lbigf_end_\@
    movss   xmm0, dword ptr [rdi + \off]
    cvtss2sd xmm0, xmm0
.Lbigf_end_\@:
    ret
.endm

BI_GETF biome_temperature, BI_TEMP
BI_GETF biome_downfall, BI_DOWNFALL
BI_GETF biome_base_height, BI_BASEH
BI_GETF biome_height_variation, BI_VARH

.macro BI_SETF name, off
.global \name
.type \name, @function
\name:
    test    rdi, rdi
    jz      .Lbisf_fail_\@
    cvtsd2ss xmm1, xmm0
    movss   dword ptr [rdi + \off], xmm1
    mov     eax, 1
    ret
.Lbisf_fail_\@:
    xor     eax, eax
    ret
.endm

BI_SETF biome_set_temperature, BI_TEMP
BI_SETF biome_set_downfall, BI_DOWNFALL

.global biome_set_height
.type biome_set_height, @function
biome_set_height:
    test    rdi, rdi
    jz      .Lbsh_fail
    cvtsd2ss xmm2, xmm0
    movss   dword ptr [rdi + BI_BASEH], xmm2
    cvtsd2ss xmm3, xmm1
    movss   dword ptr [rdi + BI_VARH], xmm3
    mov     eax, 1
    ret
.Lbsh_fail:
    xor     eax, eax
    ret

.global biome_set_colors
.type biome_set_colors, @function
biome_set_colors:
    test    rdi, rdi
    jz      .Lbsc_fail
    mov     dword ptr [rdi + BI_SKY], esi
    mov     dword ptr [rdi + BI_WATERCOL], edx
    mov     dword ptr [rdi + BI_FOG], ecx
    mov     eax, 1
    ret
.Lbsc_fail:
    xor     eax, eax
    ret

# ---------- BiomeRegistry ----------
.global biome_registry_create
.type biome_registry_create, @function
biome_registry_create:
    push    rbx
    mov     edi, BR_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lbrc_fail
    mov     rbx, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, BR_SIZE
    call    rt_memset
    mov     dword ptr [rbx + BR_CAP], BR_INIT_CAP
    mov     edi, BR_INIT_CAP * 8
    call    rt_alloc
    test    rax, rax
    jz      .Lbrc_fail
    mov     qword ptr [rbx + BR_ENTRIES], rax
    mov     rax, rbx
    pop     rbx
    ret
.Lbrc_fail:
    xor     eax, eax
    pop     rbx
    ret

.global biome_registry_count
.type biome_registry_count, @function
biome_registry_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbrcnt_ret
    mov     eax, dword ptr [rdi + BR_COUNT]
.Lbrcnt_ret:
    ret

.global biome_registry_at
.type biome_registry_at, @function
biome_registry_at:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbrat_ret
    test    esi, esi
    js      .Lbrat_ret
    cmp     esi, dword ptr [rdi + BR_COUNT]
    jae     .Lbrat_ret
    mov     rax, qword ptr [rdi + BR_ENTRIES]
    mov     rax, qword ptr [rax + rsi*8]
.Lbrat_ret:
    ret

.global biome_find_by_id
.type biome_find_by_id, @function
biome_find_by_id:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lbfbi_ret
    mov     r8, qword ptr [rdi + BR_ENTRIES]
    mov     ecx, dword ptr [rdi + BR_COUNT]
    xor     r9d, r9d
.Lbfbi_loop:
    cmp     r9d, ecx
    jae     .Lbfbi_none
    mov     rax, qword ptr [r8 + r9*8]
    test    rax, rax
    jz      .Lbfbi_next
    cmp     dword ptr [rax + BI_ID], esi
    je      .Lbfbi_found
.Lbfbi_next:
    inc     r9d
    jmp     .Lbfbi_loop
.Lbfbi_found:
    mov     eax, r9d
    jmp     .Lbfbi_ret
.Lbfbi_none:
    mov     eax, -1
.Lbfbi_ret:
    ret

.global biome_find_by_name
.type biome_find_by_name, @function
biome_find_by_name:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lbfbn_ret
    test    rsi, rsi
    jz      .Lbfbn_ret
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12, rsi
    xor     r13d, r13d
.Lbfbn_loop:
    cmp     r13d, dword ptr [rbx + BR_COUNT]
    jae     .Lbfbn_none
    mov     rax, qword ptr [rbx + BR_ENTRIES]
    mov     r14, qword ptr [rax + r13*8]
    test    r14, r14
    jz      .Lbfbn_next
    mov     rdi, qword ptr [r14 + BI_NAME]
    test    rdi, rdi
    jz      .Lbfbn_next
    mov     rsi, r12
    call    rt_strcmp
    test    eax, eax
    jz      .Lbfbn_found
.Lbfbn_next:
    inc     r13d
    jmp     .Lbfbn_loop
.Lbfbn_found:
    mov     eax, r13d
    jmp     .Lbfbn_pop
.Lbfbn_none:
    mov     eax, -1
.Lbfbn_pop:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
.Lbfbn_ret:
    ret

.global biome_registry_get
.type biome_registry_get, @function
biome_registry_get:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbrg_ret
    push    rbx
    mov     rbx, rdi
    call    biome_find_by_id
    test    eax, eax
    js      .Lbrg_pop
    mov     edx, eax
    mov     rcx, qword ptr [rbx + BR_ENTRIES]
    mov     rax, qword ptr [rcx + rdx*8]
.Lbrg_pop:
    pop     rbx
.Lbrg_ret:
    ret

.global biome_register
.type biome_register, @function
biome_register:
    push    rbx
    push    r12
    push    r13
    push    r14
    test    rdi, rdi
    jz      .Lbr_fail
    test    rsi, rsi
    jz      .Lbr_fail
    mov     rbx, rdi
    mov     r12, rsi
    mov     esi, dword ptr [r12 + BI_ID]
    call    biome_find_by_id
    test    eax, eax
    js      .Lbr_new
    mov     ecx, eax
    mov     rax, qword ptr [rbx + BR_ENTRIES]
    mov     qword ptr [rax + rcx*8], r12
    mov     eax, ecx
    jmp     .Lbr_ret
.Lbr_new:
    mov     eax, dword ptr [rbx + BR_COUNT]
    cmp     eax, dword ptr [rbx + BR_CAP]
    jb      .Lbr_append
    mov     r13d, dword ptr [rbx + BR_CAP]
    shl     r13d, 1
    mov     edi, r13d
    shl     rdi, 3
    call    rt_alloc
    test    rax, rax
    jz      .Lbr_fail
    mov     rdi, rax
    mov     rsi, qword ptr [rbx + BR_ENTRIES]
    mov     edx, dword ptr [rbx + BR_COUNT]
    shl     rdx, 3
    mov     r14, rax
    call    rt_memcpy
    mov     qword ptr [rbx + BR_ENTRIES], r14
    mov     dword ptr [rbx + BR_CAP], r13d
.Lbr_append:
    mov     eax, dword ptr [rbx + BR_COUNT]
    mov     rcx, qword ptr [rbx + BR_ENTRIES]
    mov     qword ptr [rcx + rax*8], r12
    mov     r13d, eax
    inc     eax
    mov     dword ptr [rbx + BR_COUNT], eax
    mov     eax, r13d
    jmp     .Lbr_ret
.Lbr_fail:
    mov     eax, -1
.Lbr_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global biome_registry_default
.type biome_registry_default, @function
biome_registry_default:
    push    rbx
    push    r12
    sub     rsp, 40
    call    biome_registry_create
    test    rax, rax
    jz      .Lbrd_fail
    mov     rbx, rax
    # ocean id 0 temp 0.5 downfall 0.5 surface 4 filler 1
    mov     edi, 0
    lea     rsi, [rip + bname_ocean]
    movsd   xmm0, qword ptr [rip + wg_g_half]
    movsd   xmm1, qword ptr [rip + wg_g_half]
    mov     edx, 4
    mov     ecx, 1
    call    biome_create
    test    rax, rax
    jz      .Lbrd_fail
    mov     rdi, rbx
    mov     rsi, rax
    call    biome_register
    # plains id 1 temp 0.8 downfall 0.4 surface 6 filler 1
    mov     edi, 1
    lea     rsi, [rip + bname_plains]
    movsd   xmm0, qword ptr [rip + wg_g_0_75]
    movsd   xmm1, qword ptr [rip + wg_g_half]
    mov     edx, 6
    mov     ecx, 1
    call    biome_create
    test    rax, rax
    jz      .Lbrd_fail
    mov     rdi, rbx
    mov     rsi, rax
    call    biome_register
    # desert id 2 temp 2.0 downfall 0.0 surface 4 filler 4
    mov     edi, 2
    lea     rsi, [rip + bname_desert]
    movsd   xmm0, qword ptr [rip + wg_g_two]
    pxor    xmm1, xmm1
    mov     edx, 4
    mov     ecx, 4
    call    biome_create
    test    rax, rax
    jz      .Lbrd_fail
    mov     rdi, rbx
    mov     rsi, rax
    call    biome_register
    # snowy_taiga id 3 temp -0.5 downfall 0.4 surface 6 filler 1
    mov     edi, 3
    lea     rsi, [rip + bname_snowy]
    movsd   xmm0, qword ptr [rip + wg_g_n0_5]
    movsd   xmm1, qword ptr [rip + wg_g_half]
    mov     edx, 6
    mov     ecx, 1
    call    biome_create
    test    rax, rax
    jz      .Lbrd_fail
    mov     rdi, rbx
    mov     rsi, rax
    call    biome_register
    mov     rax, rbx
    jmp     .Lbrd_ret
.Lbrd_fail:
    xor     eax, eax
.Lbrd_ret:
    add     rsp, 40
    pop     r12
    pop     rbx
    ret

# ---------- WorldGenerator ----------
.global gen_create
.type gen_create, @function
gen_create:
    # rdi=world, rsi=biomes, rdx=blocks, rcx=seed
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    mov     qword ptr [rsp + 0], rdi
    mov     qword ptr [rsp + 8], rsi
    mov     qword ptr [rsp + 16], rdx
    mov     r15, rcx
    mov     edi, WG_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lgc_fail
    mov     rbx, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, WG_SIZE
    call    rt_memset
    mov     rax, qword ptr [rsp + 0]
    mov     qword ptr [rbx + WG_WORLD], rax
    mov     rax, qword ptr [rsp + 8]
    mov     qword ptr [rbx + WG_BIOMES], rax
    mov     rax, qword ptr [rsp + 16]
    mov     qword ptr [rbx + WG_BLOCKS], rax
    mov     qword ptr [rbx + WG_SEED], r15
    mov     rdi, r15
    call    noise_perm_create
    test    rax, rax
    jz      .Lgc_fail
    mov     qword ptr [rbx + WG_PERM], rax
    mov     dword ptr [rbx + WG_SEALEVEL], 63
    mov     dword ptr [rbx + WG_BASEHEIGHT], 64
    movsd   xmm0, qword ptr [rip + wg_g_48]
    movsd   qword ptr [rbx + WG_NOISESCALE], xmm0
    movsd   xmm0, qword ptr [rip + wg_g_24]
    movsd   qword ptr [rbx + WG_HEIGHTSCALE], xmm0
    mov     dword ptr [rbx + WG_GRASS], 6
    mov     dword ptr [rbx + WG_DIRT], 1
    mov     dword ptr [rbx + WG_STONE], 1
    mov     dword ptr [rbx + WG_WATER], 3
    mov     dword ptr [rbx + WG_BEDROCK], 1
    mov     dword ptr [rbx + WG_AIR], 0
    mov     dword ptr [rbx + WG_SAND], 4
    mov     dword ptr [rbx + WG_SNOW], 4
    mov     dword ptr [rbx + WG_GRAVEL], 1
    mov     dword ptr [rbx + WG_GRANITE], 1
    mov     dword ptr [rbx + WG_ANDESITE], 1
    mov     dword ptr [rbx + WG_DIORITE], 1
    mov     dword ptr [rbx + WG_CLAY], 1
    mov     rax, rbx
    jmp     .Lgc_ret
.Lgc_fail:
    xor     eax, eax
.Lgc_ret:
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global gen_noise_perm
.type gen_noise_perm, @function
gen_noise_perm:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgnp_ret
    mov     rax, qword ptr [rdi + WG_PERM]
.Lgnp_ret:
    ret

.global gen_seed
.type gen_seed, @function
gen_seed:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgs_ret
    mov     rax, qword ptr [rdi + WG_SEED]
.Lgs_ret:
    ret

.global gen_sea_level
.type gen_sea_level, @function
gen_sea_level:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgsl_ret
    mov     eax, dword ptr [rdi + WG_SEALEVEL]
.Lgsl_ret:
    ret

.global gen_set_sea_level
.type gen_set_sea_level, @function
gen_set_sea_level:
    test    rdi, rdi
    jz      .Lgssl_fail
    mov     dword ptr [rdi + WG_SEALEVEL], esi
    mov     eax, 1
    ret
.Lgssl_fail:
    xor     eax, eax
    ret

.global gen_set_block_ids
.type gen_set_block_ids, @function
gen_set_block_ids:
    # rdi=gen, esi=grass, edx=dirt, ecx=stone, r8d=water, r9d=bedrock
    test    rdi, rdi
    jz      .Lgsbi_fail
    mov     dword ptr [rdi + WG_GRASS], esi
    mov     dword ptr [rdi + WG_DIRT], edx
    mov     dword ptr [rdi + WG_STONE], ecx
    mov     dword ptr [rdi + WG_WATER], r8d
    mov     dword ptr [rdi + WG_BEDROCK], r9d
    mov     eax, 1
    ret
.Lgsbi_fail:
    xor     eax, eax
    ret

.global gen_set_extra_ids
.type gen_set_extra_ids, @function
gen_set_extra_ids:
    # rdi=gen, esi=snow, edx=gravel, ecx=granite, r8d=andesite, r9d=diorite,
    # [rsp+8]=clay
    test    rdi, rdi
    jz      .Lgsei_fail
    mov     dword ptr [rdi + WG_SNOW], esi
    mov     dword ptr [rdi + WG_GRAVEL], edx
    mov     dword ptr [rdi + WG_GRANITE], ecx
    mov     dword ptr [rdi + WG_ANDESITE], r8d
    mov     dword ptr [rdi + WG_DIORITE], r9d
    mov     eax, dword ptr [rsp + 8]
    mov     dword ptr [rdi + WG_CLAY], eax
    mov     eax, 1
    ret
.Lgsei_fail:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# wg_surface_for(rdi=gen, esi=wx, edx=wz, ecx=h, r8d=biome)
#   -> eax=surface state, edx=filler state
# ---------------------------------------------------------------------------
.type wg_surface_for, @function
wg_surface_for:
    mov     eax, ecx
    # high-altitude rock and snow cap (Minecraft-style mountain zones)
    cmp     eax, 114
    jl      .Lwsf_check_rock
    mov     eax, dword ptr [rdi + WG_SNOW]
    mov     edx, dword ptr [rdi + WG_STONE]
    ret
.Lwsf_check_rock:
    cmp     eax, 108
    jl      .Lwsf_low
    mov     eax, dword ptr [rdi + WG_STONE]
    mov     edx, dword ptr [rdi + WG_STONE]
    ret
.Lwsf_low:
    mov     eax, ecx
    cmp     eax, dword ptr [rdi + WG_SEALEVEL]
    jle     .Lwsf_sand
    inc     eax
    cmp     eax, dword ptr [rdi + WG_SEALEVEL]
    jle     .Lwsf_sand
    cmp     r8d, 2
    je      .Lwsf_sand
    cmp     r8d, 3
    je      .Lwsf_snow
    mov     eax, dword ptr [rdi + WG_GRASS]
    mov     edx, dword ptr [rdi + WG_DIRT]
    ret
.Lwsf_snow:
    mov     eax, dword ptr [rdi + WG_SNOW]
    mov     edx, dword ptr [rdi + WG_DIRT]
    ret
.Lwsf_sand:
    mov     eax, dword ptr [rdi + WG_SAND]
    mov     edx, dword ptr [rdi + WG_SAND]
    ret

# ---------------------------------------------------------------------------
# wg_stone_variant(rdi=gen, esi=wx, edx=wy, ecx=wz) -> eax state
# Deterministic 3D stone/granite/andesite/diorite strata mix.
# ---------------------------------------------------------------------------
.type wg_stone_variant, @function
wg_stone_variant:
    mov     eax, esi
    imul    eax, eax, 374761393
    mov     r8d, edx
    imul    r8d, r8d, 668265263
    xor     eax, r8d
    mov     r8d, ecx
    imul    r8d, r8d, 2147483629
    xor     eax, r8d
    mov     r8d, eax
    shr     r8d, 13
    xor     eax, r8d
    imul    eax, eax, 1274126177
    mov     r8d, eax
    shr     r8d, 16
    xor     eax, r8d
    and     eax, 255
    cmp     eax, 178
    jb      .Lwsv_stone
    cmp     eax, 218
    jb      .Lwsv_andesite
    cmp     eax, 237
    jb      .Lwsv_granite
    cmp     eax, 247
    jb      .Lwsv_diorite
    mov     eax, dword ptr [rdi + WG_GRAVEL]
    ret
.Lwsv_stone:
    mov     eax, dword ptr [rdi + WG_STONE]
    ret
.Lwsv_andesite:
    mov     eax, dword ptr [rdi + WG_ANDESITE]
    ret
.Lwsv_granite:
    mov     eax, dword ptr [rdi + WG_GRANITE]
    ret
.Lwsv_diorite:
    mov     eax, dword ptr [rdi + WG_DIORITE]
    ret

.global gen_height_at
.type gen_height_at, @function
gen_height_at:
    # rdi=gen, esi=wx, edx=wz -> eax surface height
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgha_ret
    push    rbx
    push    r12
    push    r13
    sub     rsp, 64
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    # continentalness: 3 octaves @ 1/180
    cvtsi2sd xmm0, r12d
    divsd   xmm0, qword ptr [rip + wg_g_180]
    cvtsi2sd xmm1, r13d
    divsd   xmm1, qword ptr [rip + wg_g_180]
    mov     rdi, qword ptr [rbx + WG_PERM]
    mov     esi, 3
    movsd   xmm2, qword ptr [rip + wg_g_two]
    movsd   xmm3, qword ptr [rip + wg_g_half]
    call    fbm2
    movsd   qword ptr [rsp + 0], xmm0   # c
    # detail: 4 octaves @ 1/56
    cvtsi2sd xmm0, r12d
    divsd   xmm0, qword ptr [rip + wg_g_56]
    cvtsi2sd xmm1, r13d
    divsd   xmm1, qword ptr [rip + wg_g_56]
    mov     rdi, qword ptr [rbx + WG_PERM]
    mov     esi, 4
    movsd   xmm2, qword ptr [rip + wg_g_two]
    movsd   xmm3, qword ptr [rip + wg_g_half]
    call    fbm2
    movsd   qword ptr [rsp + 8], xmm0   # d
    # ridge noise: 3 octaves @ 1/110, ridge = clamp(1-|r|,0,1)^2
    cvtsi2sd xmm0, r12d
    divsd   xmm0, qword ptr [rip + wg_g_110]
    cvtsi2sd xmm1, r13d
    divsd   xmm1, qword ptr [rip + wg_g_110]
    mov     rdi, qword ptr [rbx + WG_PERM]
    mov     esi, 3
    movsd   xmm2, qword ptr [rip + wg_g_two]
    movsd   xmm3, qword ptr [rip + wg_g_half]
    call    fbm2
    andpd   xmm0, xmmword ptr [rip + wg_g_abs_mask]
    movsd   xmm1, qword ptr [rip + wg_g_one]
    subsd   xmm1, xmm0
    maxsd   xmm1, qword ptr [rip + wg_g_zero]
    minsd   xmm1, qword ptr [rip + wg_g_one]
    mulsd   xmm1, xmm1
    movsd   qword ptr [rsp + 16], xmm1  # ridge^2
    # base = 67 + c*30 + d*14
    movsd   xmm0, qword ptr [rsp + 0]
    mulsd   xmm0, qword ptr [rip + wg_g_30]
    movsd   xmm1, qword ptr [rsp + 8]
    mulsd   xmm1, qword ptr [rip + wg_g_14]
    addsd   xmm0, xmm1
    addsd   xmm0, qword ptr [rip + wg_g_67]
    # mountain mask m = clamp((c-0.02)/0.35, 0, 1), smoothstep
    movsd   xmm1, qword ptr [rsp + 0]
    subsd   xmm1, qword ptr [rip + wg_g_0_02]
    divsd   xmm1, qword ptr [rip + wg_g_0_35]
    maxsd   xmm1, qword ptr [rip + wg_g_zero]
    minsd   xmm1, qword ptr [rip + wg_g_one]
    movapd  xmm2, xmm1
    mulsd   xmm2, xmm1                  # m^2
    movsd   xmm3, qword ptr [rip + wg_g_3]
    movapd  xmm4, xmm1
    addsd   xmm4, xmm1
    subsd   xmm3, xmm4                  # 3 - 2m
    mulsd   xmm2, xmm3                  # smoothstep
    # peaks = ridge^2 * 70 * m
    movsd   xmm3, qword ptr [rsp + 16]
    mulsd   xmm3, xmm2
    mulsd   xmm3, qword ptr [rip + wg_g_70]
    addsd   xmm0, xmm3
    # clamp height to [-62, 300]
    maxsd   xmm0, qword ptr [rip + wg_g_n62]
    minsd   xmm0, qword ptr [rip + wg_g_300]
    call    mth_floor_d
    add     rsp, 64
    pop     r13
    pop     r12
    pop     rbx
.Lgha_ret:
    ret

.global gen_biome_id_at
.type gen_biome_id_at, @function
gen_biome_id_at:
    # rdi=gen, esi=wx, edx=wz -> eax 0..3 (0 ocean,1 plains,2 desert,3 snowy)
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgbia_ret
    push    rbx
    push    r12
    push    r13
    sub     rsp, 32
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    call    gen_height_at
    cmp     eax, dword ptr [rbx + WG_SEALEVEL]
    jle     .Lgbia_ocean
    # temperature noise @ 1/230, 2 octaves
    cvtsi2sd xmm0, r12d
    divsd   xmm0, qword ptr [rip + wg_g_230]
    cvtsi2sd xmm1, r13d
    divsd   xmm1, qword ptr [rip + wg_g_230]
    mov     rdi, qword ptr [rbx + WG_PERM]
    mov     esi, 2
    movsd   xmm2, qword ptr [rip + wg_g_two]
    movsd   xmm3, qword ptr [rip + wg_g_half]
    call    fbm2
    movsd   qword ptr [rsp + 0], xmm0   # temperature
    # moisture noise @ 1/170, 3 octaves, offset coordinates
    cvtsi2sd xmm0, r12d
    addsd   xmm0, qword ptr [rip + wg_g_1000]
    divsd   xmm0, qword ptr [rip + wg_g_170]
    cvtsi2sd xmm1, r13d
    subsd   xmm1, qword ptr [rip + wg_g_500]
    divsd   xmm1, qword ptr [rip + wg_g_170]
    mov     rdi, qword ptr [rbx + WG_PERM]
    mov     esi, 3
    movsd   xmm2, qword ptr [rip + wg_g_two]
    movsd   xmm3, qword ptr [rip + wg_g_half]
    call    fbm2
    movsd   qword ptr [rsp + 8], xmm0   # moisture
    movsd   xmm0, qword ptr [rsp + 0]
    ucomisd xmm0, qword ptr [rip + wg_g_n0_30]
    jb      .Lgbia_snowy
    ucomisd xmm0, qword ptr [rip + wg_g_0_24]
    jbe     .Lgbia_plains
    movsd   xmm1, qword ptr [rsp + 8]
    ucomisd xmm1, qword ptr [rip + wg_g_0_12]
    jb      .Lgbia_desert
.Lgbia_plains:
    mov     eax, 1
    jmp     .Lgbia_pop
.Lgbia_desert:
    mov     eax, 2
    jmp     .Lgbia_pop
.Lgbia_snowy:
    mov     eax, 3
    jmp     .Lgbia_pop
.Lgbia_ocean:
    xor     eax, eax
.Lgbia_pop:
    add     rsp, 32
    pop     r13
    pop     r12
    pop     rbx
.Lgbia_ret:
    ret

.global gen_block_at
.type gen_block_at, @function
gen_block_at:
    # rdi=gen, esi=wx, edx=wy, ecx=wz -> eax state
    test    rdi, rdi
    jz      .Lgba_zero
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    mov     edx, r14d
    call    gen_height_at
    mov     r15d, eax                # height
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r14d
    call    gen_biome_id_at
    mov     dword ptr [rsp + 0], eax # biome
    cmp     r13d, r15d
    jg      .Lgba_above
    je      .Lgba_surface
    # below surface
    cmp     r13d, -64
    je      .Lgba_bedrock
    mov     eax, r15d
    sub     eax, r13d
    cmp     eax, 3
    jg      .Lgba_stone
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r14d
    mov     ecx, r15d
    mov     r8d, dword ptr [rsp + 0]
    call    wg_surface_for
    mov     eax, edx                 # filler
    jmp     .Lgba_ret
.Lgba_stone:
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, r14d
    call    wg_stone_variant
    jmp     .Lgba_ret
.Lgba_bedrock:
    mov     eax, dword ptr [rbx + WG_BEDROCK]
    jmp     .Lgba_ret
.Lgba_surface:
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r14d
    mov     ecx, r15d
    mov     r8d, dword ptr [rsp + 0]
    call    wg_surface_for
    jmp     .Lgba_ret
.Lgba_above:
    cmp     r13d, dword ptr [rbx + WG_SEALEVEL]
    jg      .Lgba_air
    mov     eax, dword ptr [rbx + WG_WATER]
    jmp     .Lgba_ret
.Lgba_air:
    mov     eax, dword ptr [rbx + WG_AIR]
.Lgba_ret:
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lgba_zero:
    xor     eax, eax
    ret

.global gen_column
.type gen_column, @function
gen_column:
    # rdi=gen, esi=cx, edx=cz, rcx=lc -> eax 1/0
    test    rdi, rdi
    jz      .Lgcol_fail
    test    rcx, rcx
    jz      .Lgcol_fail
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 88
    mov     rbx, rdi                 # gen
    mov     r12d, esi                # cx
    mov     r13d, edx                # cz
    mov     r14, rcx                 # lc
    mov     rdi, rcx
    call    level_chunk_grid
    mov     qword ptr [rsp + 0], rax # grid
    mov     dword ptr [rsp + 8], 0   # lx
.Lgcol_lx:
    cmp     dword ptr [rsp + 8], 16
    jge     .Lgcol_done
    mov     dword ptr [rsp + 12], 0  # lz
.Lgcol_lz:
    cmp     dword ptr [rsp + 12], 16
    jge     .Lgcol_next_lx
    mov     eax, r12d
    shl     eax, 4
    add     eax, dword ptr [rsp + 8]
    mov     dword ptr [rsp + 16], eax    # wx
    mov     eax, r13d
    shl     eax, 4
    add     eax, dword ptr [rsp + 12]
    mov     dword ptr [rsp + 20], eax    # wz
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + 16]
    mov     edx, dword ptr [rsp + 20]
    call    gen_height_at
    mov     dword ptr [rsp + 24], eax    # height
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + 16]
    mov     edx, dword ptr [rsp + 20]
    call    gen_biome_id_at
    mov     dword ptr [rsp + 28], eax    # biome
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + 16]
    mov     edx, dword ptr [rsp + 20]
    mov     ecx, dword ptr [rsp + 24]
    mov     r8d, dword ptr [rsp + 28]
    call    wg_surface_for
    mov     dword ptr [rsp + 32], eax    # surface state
    mov     dword ptr [rsp + 36], edx    # filler state
    mov     dword ptr [rsp + 40], -64    # y
.Lgcol_y:
    cmp     dword ptr [rsp + 40], 319
    jg      .Lgcol_next_lz
    mov     eax, dword ptr [rsp + 40]
    cmp     eax, -64
    je      .Lgcol_y_bedrock
    cmp     eax, dword ptr [rsp + 24]
    jg      .Lgcol_y_above
    je      .Lgcol_y_surface
    mov     ecx, dword ptr [rsp + 24]
    sub     ecx, eax
    cmp     ecx, 3
    jle     .Lgcol_y_filler
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + 16]
    mov     edx, dword ptr [rsp + 40]
    mov     ecx, dword ptr [rsp + 20]
    call    wg_stone_variant
    mov     r8d, eax
    jmp     .Lgcol_set
.Lgcol_y_bedrock:
    mov     r8d, dword ptr [rbx + WG_BEDROCK]
    jmp     .Lgcol_set
.Lgcol_y_filler:
    mov     r8d, dword ptr [rsp + 36]
    jmp     .Lgcol_set
.Lgcol_y_surface:
    mov     r8d, dword ptr [rsp + 32]
    jmp     .Lgcol_set
.Lgcol_y_above:
    cmp     eax, dword ptr [rbx + WG_SEALEVEL]
    jg      .Lgcol_y_air
    mov     r8d, dword ptr [rbx + WG_WATER]
    jmp     .Lgcol_set
.Lgcol_y_air:
    xor     r8d, r8d
.Lgcol_set:
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, dword ptr [rsp + 8]
    mov     edx, dword ptr [rsp + 40]
    mov     ecx, dword ptr [rsp + 12]
    call    chunk_grid_set_block
    test    eax, eax
    jz      .Lgcol_fail_pop
    inc     dword ptr [rsp + 40]
    jmp     .Lgcol_y
.Lgcol_next_lz:
    inc     dword ptr [rsp + 12]
    jmp     .Lgcol_lz
.Lgcol_next_lx:
    inc     dword ptr [rsp + 8]
    jmp     .Lgcol_lx
.Lgcol_done:
    mov     eax, 1
    jmp     .Lgcol_ret
.Lgcol_fail_pop:
    xor     eax, eax
.Lgcol_ret:
    add     rsp, 88
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lgcol_fail:
    xor     eax, eax
    ret

.global gen_chunk
.type gen_chunk, @function
gen_chunk:
    # rdi=gen, esi=cx, edx=cz -> rax LevelChunk* or 0
    test    rdi, rdi
    jz      .Lgch_fail
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     edi, esi
    mov     esi, edx
    call    level_chunk_create
    test    rax, rax
    jz      .Lgch_pop_fail
    push    rax
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     rcx, rax
    call    gen_column
    pop     rcx
    test    eax, eax
    jz      .Lgch_pop_fail
    push    rcx
    mov     rdi, rcx
    mov     esi, 11
    call    level_chunk_set_status
    pop     rax
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lgch_pop_fail:
    xor     eax, eax
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lgch_fail:
    xor     eax, eax
    ret

.global gen_generate_region
.type gen_generate_region, @function
gen_generate_region:
    # rdi=gen, esi=ccx, edx=ccz, ecx=radius -> eax generated count or -1
    test    rdi, rdi
    jz      .Lggr_bad
    test    ecx, ecx
    js      .Lggr_bad
    mov     rax, qword ptr [rdi + WG_WORLD]
    test    rax, rax
    jz      .Lggr_bad
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 40
    mov     rbx, rdi
    mov     r12d, esi                # center cx
    mov     r13d, edx                # center cz
    mov     r14d, ecx                # radius
    mov     dword ptr [rsp + 0], 0   # generated
    mov     eax, r14d
    neg     eax
    mov     dword ptr [rsp + 4], eax # dz
.Lggr_dz:
    mov     eax, dword ptr [rsp + 4]
    cmp     eax, r14d
    jg      .Lggr_done
    mov     eax, r14d
    neg     eax
    mov     dword ptr [rsp + 8], eax # dx
.Lggr_dx:
    mov     eax, dword ptr [rsp + 8]
    cmp     eax, r14d
    jg      .Lggr_next_dz
    mov     esi, r12d
    add     esi, dword ptr [rsp + 8]
    mov     edx, r13d
    add     edx, dword ptr [rsp + 4]
    mov     dword ptr [rsp + 12], esi
    mov     dword ptr [rsp + 16], edx
    mov     rdi, qword ptr [rbx + WG_WORLD]
    call    world_get_or_create_chunk
    test    rax, rax
    jz      .Lggr_next_dx
    mov     r15, rax
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + 12]
    mov     edx, dword ptr [rsp + 16]
    mov     rcx, r15
    call    gen_column
    test    eax, eax
    jz      .Lggr_next_dx
    mov     rdi, r15
    mov     esi, 11
    call    level_chunk_set_status
    inc     dword ptr [rsp + 0]
.Lggr_next_dx:
    inc     dword ptr [rsp + 8]
    jmp     .Lggr_dx
.Lggr_next_dz:
    inc     dword ptr [rsp + 4]
    jmp     .Lggr_dz
.Lggr_done:
    mov     eax, dword ptr [rsp + 0]
    add     rsp, 40
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lggr_bad:
    mov     eax, -1
    ret

.section .note.GNU-stack,"",@progbits
