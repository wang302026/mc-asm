.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 48 - official 26.3 DimensionType profiles and environment attributes
# (pure x86-64 assembly, clean-room implementation from local 26.3 analysis)
#
# Reference:
#   mc-26.3-analysis/src/net/minecraft/world/level/dimension/DimensionType.java
#   mc-26.3-analysis/src/net/minecraft/world/attribute/EnvironmentAttributes.java
#   mc-26.3-analysis/src/data/minecraft/dimension_type/{overworld,the_nether,the_end}.json
#
# DimensionEnv (fixed 144-byte record):
#   +0   dword id (0 overworld, 1 nether, 2 end)
#   +4   dword hasFixedTime
#   +8   dword hasSkyLight
#   +12  dword hasCeiling
#   +16  dword hasEnderDragonFight
#   +20  dword minY
#   +24  dword height
#   +28  dword logicalHeight
#   +32  double ambientLight        (float32-dimension value widened)
#   +40  double coordinateScale
#   +48  dword skybox               (0 OVERWORLD, 1 NONE, 2 END)
#   +52  dword cardinalLight        (0 DEFAULT, 1 NETHER)
#   +56  double skyLightLevel       (EnvironmentAttributes.SKY_LIGHT_LEVEL)
#   +64  double skyLightFactor      (EnvironmentAttributes.SKY_LIGHT_FACTOR)
#   +72  double fogStartDistance    (FOG_START_DISTANCE)
#   +80  double fogEndDistance      (FOG_END_DISTANCE)
#   +88  double skyFogEndDistance   (SKY_FOG_END_DISTANCE)
#   +96  double cloudFogEndDistance (CLOUD_FOG_END_DISTANCE)
#   +104 double cloudHeight         (-1.0 = attribute absent, default cloud renderer)
#   +112 dword fogColor             (0x00RRGGBB, -1 = absent/use timeline)
#   +116 dword skyColor             (0x00RRGGBB, -1 = absent)
#   +120 dword ambientLightColor    (0x00RRGGBB)
#   +124 dword cloudColor           (ARGB, -1 = absent)
#   +128 dword skyLightColor        (0x00RRGGBB)
#   +132 dword monsterSpawnBlockLightLimit
#   +136 dword monsterSpawnLightMin
#   +140 dword monsterSpawnLightMax
#   = 144 bytes
#
# Defaults not overridden by a dimension JSON come from EnvironmentAttributes:
#   fogStart=0, fogEnd=1024, skyFogEnd=512, cloudFogEnd=2048,
#   skyLightLevel=15, skyLightFactor=1, skyLightColor=0xffffff,
#   ambientLightColor=0x000000, cloudHeight=192.33f.
#
# API:
#   dimension_env_count() -> eax = 3
#   dimension_env_get(edi=id) -> rax = const DimensionEnv* or 0
#   dimension_env_id_valid(edi=id) -> eax 1/0
#   dimension_env_copy(rdi=dst, esi=id) -> eax 1/0 (144 bytes)
#   dimension_env_validate(rdi=env) -> eax 1/0 (DimensionType constructor rules)
#   dimension_env_apply_fog(rdi=env, rsi=FogParameters* 160 B) -> eax 1/0
#       writes FP_MINY (+84), FP_SKYLIGHT (+76), ext3 fields (+112..+144)
#       and sets FP_FLAGS (+72) bit7 (0x80 = FPF_DIM_ENV).
#   getters: rdi=DimensionEnv*; pointer getters return eax, double getters xmm0.
#       A null env pointer returns 0 / 0.0 / -1.0 (cloudHeight).
# ---------------------------------------------------------------------------

.equ DE_ID, 0
.equ DE_HAS_FIXED_TIME, 4
.equ DE_HAS_SKYLIGHT, 8
.equ DE_HAS_CEILING, 12
.equ DE_HAS_DRAGON, 16
.equ DE_MIN_Y, 20
.equ DE_HEIGHT, 24
.equ DE_LOGICAL_HEIGHT, 28
.equ DE_AMBIENT_LIGHT, 32
.equ DE_COORD_SCALE, 40
.equ DE_SKYBOX, 48
.equ DE_CARDINAL, 52
.equ DE_SKY_LIGHT_LEVEL, 56
.equ DE_SKY_LIGHT_FACTOR, 64
.equ DE_FOG_START, 72
.equ DE_FOG_END, 80
.equ DE_SKY_FOG_END, 88
.equ DE_CLOUD_FOG_END, 96
.equ DE_CLOUD_HEIGHT, 104
.equ DE_FOG_COLOR, 112
.equ DE_SKY_COLOR, 116
.equ DE_AMBIENT_LIGHT_COLOR, 120
.equ DE_CLOUD_COLOR, 124
.equ DE_SKY_LIGHT_COLOR, 128
.equ DE_MONSTER_BLOCK_LIMIT, 132
.equ DE_MONSTER_LIGHT_MIN, 136
.equ DE_MONSTER_LIGHT_MAX, 140
.equ DE_SIZE, 144

.equ DE_COUNT, 3

# FogParameters offsets touched by dimension_env_apply_fog (Slice 48 layout).
.equ FP_FLAGS, 72
.equ FP_SKYLIGHT, 76
.equ FP_MINY, 84
.equ FP_FOG_START, 112
.equ FP_FOG_END, 120
.equ FP_SKY_END, 128
.equ FP_CLOUD_END, 136
.equ FP_DIM_ID, 144
.equ FPF_DIM_ENV, 128

.section .rodata
.align 8
de_one:        .double 1.0
de_zero:       .double 0.0
de_neg_one:    .double -1.0
de_15:         .double 15.0

# Profiles are ordered by dimension id 0..2.  Each entry is exactly 144 bytes.
.align 8
dimension_env_table:
    # ---- 0: minecraft:overworld ----
    .long 0, 0, 1, 0, 0
    .long -64, 384, 384
    .double 0.0
    .double 1.0
    .long 0, 0
    .double 15.0
    .double 1.0
    .double 0.0, 1024.0, 512.0, 2048.0
    .double 192.3300018310547
    .long 0x00c0d8ff, 0x0078a7ff, 0x000a0a0a, 0xccffffff, 0x00ffffff
    .long 0, 0, 7
    # ---- 1: minecraft:the_nether ----
    .long 1, 1, 0, 1, 0
    .long 0, 256, 128
    .double 0.10000000149011612
    .double 8.0
    .long 1, 1
    .double 4.0
    .double 0.0
    .double 10.0, 96.0, 512.0, 2048.0
    .double -1.0
    .long 0xffffffff, 0xffffffff, 0x00302821, 0xffffffff, 0x007a7aff
    .long 15, 7, 7
    # ---- 2: minecraft:the_end ----
    .long 2, 1, 1, 0, 1
    .long 0, 256, 256
    .double 0.25
    .double 1.0
    .long 2, 0
    .double 15.0
    .double 0.0
    .double 0.0, 1024.0, 512.0, 2048.0
    .double -1.0
    .long 0x00181318, 0x00000000, 0x003f473f, 0xffffffff, 0x00ac60cd
    .long 0, 15, 15

.section .text

.global dimension_env_count
.type dimension_env_count, @function
dimension_env_count:
    mov     eax, DE_COUNT
    ret
.size dimension_env_count, . - dimension_env_count

.global dimension_env_get
.type dimension_env_get, @function
dimension_env_get:
    cmp     edi, DE_COUNT - 1
    ja      .Ldeg_null
    mov     eax, edi
    imul    rax, rax, DE_SIZE
    lea     rcx, [rip + dimension_env_table]
    add     rax, rcx
    ret
.Ldeg_null:
    xor     eax, eax
    ret
.size dimension_env_get, . - dimension_env_get

.global dimension_env_id_valid
.type dimension_env_id_valid, @function
dimension_env_id_valid:
    cmp     edi, DE_COUNT - 1
    setbe   al
    movzx   eax, al
    ret
.size dimension_env_id_valid, . - dimension_env_id_valid

# dimension_env_copy(rdi=dst, esi=id) -> eax 1/0
.global dimension_env_copy
.type dimension_env_copy, @function
dimension_env_copy:
    test    rdi, rdi
    jz      .Ldec_bad
    cmp     esi, DE_COUNT - 1
    ja      .Ldec_bad
    mov     eax, esi
    imul    rax, rax, DE_SIZE
    lea     rcx, [rip + dimension_env_table]
    add     rcx, rax
    mov     rax, rdi
    mov     edx, DE_SIZE / 8
.Ldec_loop:
    mov     r8, qword ptr [rcx]
    mov     qword ptr [rax], r8
    add     rcx, 8
    add     rax, 8
    dec     edx
    jnz     .Ldec_loop
    mov     eax, 1
    ret
.Ldec_bad:
    xor     eax, eax
    ret
.size dimension_env_copy, . - dimension_env_copy

# dimension_env_validate(rdi=env) -> eax 1/0
# Mirrors DimensionType compact-constructor invariants:
#   height >= 16, height <= 4064, height % 16 == 0, logicalHeight <= height,
#   minY % 16 == 0, id/skybox/cardinal in range, visual attributes in range.
.global dimension_env_validate
.type dimension_env_validate, @function
dimension_env_validate:
    test    rdi, rdi
    jz      .Ldev_bad
    mov     eax, dword ptr [rdi + DE_ID]
    cmp     eax, DE_COUNT - 1
    ja      .Ldev_bad
    mov     ecx, dword ptr [rdi + DE_HEIGHT]
    cmp     ecx, 16
    jl      .Ldev_bad
    cmp     ecx, 4064
    jg      .Ldev_bad
    test    ecx, 15
    jnz     .Ldev_bad
    mov     edx, dword ptr [rdi + DE_LOGICAL_HEIGHT]
    test    edx, edx
    js      .Ldev_bad
    cmp     edx, ecx
    jg      .Ldev_bad
    mov     edx, dword ptr [rdi + DE_MIN_Y]
    test    edx, 15
    jnz     .Ldev_bad
    cmp     edx, -2048
    jl      .Ldev_bad
    add     edx, ecx
    cmp     edx, 2032
    jg      .Ldev_bad
    mov     eax, dword ptr [rdi + DE_SKYBOX]
    cmp     eax, 2
    ja      .Ldev_bad
    mov     eax, dword ptr [rdi + DE_CARDINAL]
    cmp     eax, 1
    ja      .Ldev_bad
    # coordinateScale > 0 (and finite)
    movsd   xmm0, qword ptr [rdi + DE_COORD_SCALE]
    ucomisd xmm0, qword ptr [rip + de_zero]
    jp      .Ldev_bad
    jbe     .Ldev_bad
    # ambientLight in [0,1]
    movsd   xmm0, qword ptr [rdi + DE_AMBIENT_LIGHT]
    ucomisd xmm0, qword ptr [rip + de_zero]
    jp      .Ldev_bad
    jb      .Ldev_bad
    ucomisd xmm0, qword ptr [rip + de_one]
    ja      .Ldev_bad
    # skyLightLevel in [0,15]
    movsd   xmm0, qword ptr [rdi + DE_SKY_LIGHT_LEVEL]
    ucomisd xmm0, qword ptr [rip + de_zero]
    jp      .Ldev_bad
    jb      .Ldev_bad
    movsd   xmm1, qword ptr [rip + de_15]
    ucomisd xmm0, xmm1
    ja      .Ldev_bad
    # skyLightFactor in [0,1]
    movsd   xmm0, qword ptr [rdi + DE_SKY_LIGHT_FACTOR]
    ucomisd xmm0, qword ptr [rip + de_zero]
    jp      .Ldev_bad
    jb      .Ldev_bad
    ucomisd xmm0, qword ptr [rip + de_one]
    ja      .Ldev_bad
    # non-negative fog distances
    movsd   xmm0, qword ptr [rdi + DE_FOG_START]
    ucomisd xmm0, qword ptr [rip + de_zero]
    jp      .Ldev_bad
    jb      .Ldev_bad
    movsd   xmm0, qword ptr [rdi + DE_FOG_END]
    ucomisd xmm0, qword ptr [rip + de_zero]
    jp      .Ldev_bad
    jb      .Ldev_bad
    movsd   xmm0, qword ptr [rdi + DE_SKY_FOG_END]
    ucomisd xmm0, qword ptr [rip + de_zero]
    jp      .Ldev_bad
    jb      .Ldev_bad
    movsd   xmm0, qword ptr [rdi + DE_CLOUD_FOG_END]
    ucomisd xmm0, qword ptr [rip + de_zero]
    jp      .Ldev_bad
    jb      .Ldev_bad
    mov     eax, 1
    ret
.Ldev_bad:
    xor     eax, eax
    ret
.size dimension_env_validate, . - dimension_env_validate

# dimension_env_apply_fog(rdi=env, rsi=FogParameters*) -> eax 1/0
.global dimension_env_apply_fog
.type dimension_env_apply_fog, @function
dimension_env_apply_fog:
    test    rsi, rsi
    jz      .Ldeaf_bad_direct
    push    rbx
    push    r12
    sub     rsp, 8                      # entry 8 - 16 - 8 = 0 mod16
    mov     rbx, rsi
    mov     r12, rdi
    call    dimension_env_validate
    test    eax, eax
    jz      .Ldeaf_bad
    mov     eax, dword ptr [r12 + DE_MIN_Y]
    mov     dword ptr [rbx + FP_MINY], eax
    cvttsd2si eax, qword ptr [r12 + DE_SKY_LIGHT_LEVEL]
    test    eax, eax
    jns     .Ldeaf_skl_pos
    xor     eax, eax
.Ldeaf_skl_pos:
    cmp     eax, 15
    jle     .Ldeaf_skl_ok
    mov     eax, 15
.Ldeaf_skl_ok:
    mov     dword ptr [rbx + FP_SKYLIGHT], eax
    movsd   xmm0, qword ptr [r12 + DE_FOG_START]
    movsd   qword ptr [rbx + FP_FOG_START], xmm0
    movsd   xmm0, qword ptr [r12 + DE_FOG_END]
    movsd   qword ptr [rbx + FP_FOG_END], xmm0
    movsd   xmm0, qword ptr [r12 + DE_SKY_FOG_END]
    movsd   qword ptr [rbx + FP_SKY_END], xmm0
    movsd   xmm0, qword ptr [r12 + DE_CLOUD_FOG_END]
    movsd   qword ptr [rbx + FP_CLOUD_END], xmm0
    mov     eax, dword ptr [r12 + DE_ID]
    mov     dword ptr [rbx + FP_DIM_ID], eax
    or      dword ptr [rbx + FP_FLAGS], FPF_DIM_ENV
    mov     eax, 1
    jmp     .Ldeaf_done
.Ldeaf_bad:
    xor     eax, eax
.Ldeaf_done:
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Ldeaf_bad_direct:
    xor     eax, eax
    ret
.size dimension_env_apply_fog, . - dimension_env_apply_fog

# ---------------------------------------------------------------------------
# Field getters (rdi = DimensionEnv*)
# ---------------------------------------------------------------------------
.macro DE_GET_I name, off
.global \name
.type \name, @function
\name:
    test    rdi, rdi
    jz      .Lgv_null\@
    mov     eax, dword ptr [rdi + \off]
    ret
.Lgv_null\@:
    xor     eax, eax
    ret
.size \name, . - \name
.endm

.macro DE_GET_D name, off
.global \name
.type \name, @function
\name:
    test    rdi, rdi
    jz      .Lgd_null\@
    movsd   xmm0, qword ptr [rdi + \off]
    ret
.Lgd_null\@:
    xorpd   xmm0, xmm0
    ret
.size \name, . - \name
.endm

DE_GET_I dimension_get_id, DE_ID
DE_GET_I dimension_has_fixed_time, DE_HAS_FIXED_TIME
DE_GET_I dimension_has_skylight, DE_HAS_SKYLIGHT
DE_GET_I dimension_has_ceiling, DE_HAS_CEILING
DE_GET_I dimension_has_ender_dragon_fight, DE_HAS_DRAGON
DE_GET_I dimension_min_y, DE_MIN_Y
DE_GET_I dimension_height, DE_HEIGHT
DE_GET_I dimension_logical_height, DE_LOGICAL_HEIGHT
DE_GET_I dimension_skybox, DE_SKYBOX
DE_GET_I dimension_cardinal_light, DE_CARDINAL
DE_GET_I dimension_fog_color, DE_FOG_COLOR
DE_GET_I dimension_sky_color, DE_SKY_COLOR
DE_GET_I dimension_ambient_light_color, DE_AMBIENT_LIGHT_COLOR
DE_GET_I dimension_cloud_color, DE_CLOUD_COLOR
DE_GET_I dimension_sky_light_color, DE_SKY_LIGHT_COLOR
DE_GET_I dimension_monster_spawn_block_light_limit, DE_MONSTER_BLOCK_LIMIT
DE_GET_I dimension_monster_spawn_light_min, DE_MONSTER_LIGHT_MIN
DE_GET_I dimension_monster_spawn_light_max, DE_MONSTER_LIGHT_MAX

DE_GET_D dimension_ambient_light, DE_AMBIENT_LIGHT
DE_GET_D dimension_coordinate_scale, DE_COORD_SCALE
DE_GET_D dimension_sky_light_level, DE_SKY_LIGHT_LEVEL
DE_GET_D dimension_sky_light_factor, DE_SKY_LIGHT_FACTOR
DE_GET_D dimension_fog_start_distance, DE_FOG_START
DE_GET_D dimension_fog_end_distance, DE_FOG_END
DE_GET_D dimension_sky_fog_end_distance, DE_SKY_FOG_END
DE_GET_D dimension_cloud_fog_end_distance, DE_CLOUD_FOG_END
DE_GET_D dimension_cloud_height, DE_CLOUD_HEIGHT

# cloudHeight null sentinel is -1.0, matching an absent attribute.
.global dimension_get_cloud_height
.type dimension_get_cloud_height, @function
dimension_get_cloud_height:
    test    rdi, rdi
    jz      .Lgd_ch_null
    movsd   xmm0, qword ptr [rdi + DE_CLOUD_HEIGHT]
    ret
.Lgd_ch_null:
    movsd   xmm0, qword ptr [rip + de_neg_one]
    ret
.size dimension_get_cloud_height, . - dimension_get_cloud_height

.section .note.GNU-stack,"",@progbits
