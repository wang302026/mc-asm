.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 49 - official 26.3 dimension visual profile resolution (pure asm)
#
# Bridges the Slice 48 DimensionEnv profile table to renderer-consumable
# visual attributes.  Sources (mc-26.3-analysis):
#   src/net/minecraft/data/worldgen/DimensionTypes.java
#   src/net/minecraft/world/attribute/EnvironmentAttributes.java
#   src/data/minecraft/worldgen/biome/nether_wastes.json
#   src/data/minecraft/worldgen/biome/the_end.json
#
# Profile table behaviour:
#   overworld (0): fog #C0D8FF, sky #78A7FF, cloud #CCFFFFFF, skyLight #FFFFFF,
#                  skyLevel 15, skyFactor 1.0, ambient #0A0A0A, skybox 0
#   nether    (1): dimension fog/sky/cloud attributes are absent; default
#                  sky #000000, cloud 0x00000000; the default Nether biome
#                  (nether_wastes) overrides FOG_COLOR to #330808.  skyLight
#                  #7A7AFF, skyLevel 4, skyFactor 0.0, ambient #302821,
#                  skybox 1 NONE.  General biome attribute blending is not yet
#                  implemented, so all Nether positions use this default-biome
#                  fog colour (documented boundary).
#   end       (2): fog #181318, sky #000000, cloud absent 0x00000000,
#                  skyLight #AC60CD, skyLevel 15, skyFactor 0.0,
#                  ambient #3F473F, skybox 2 END.
#
# API (edi = dimension id 0..2):
#   dimension_visual_fog_color        -> eax 0x00RRGGBB or -1 invalid
#   dimension_visual_sky_color        -> eax 0x00RRGGBB or -1 invalid
#   dimension_visual_cloud_color      -> eax 0xAARRGGBB or -1 invalid
#   dimension_visual_sky_light_color  -> eax 0x00RRGGBB or -1 invalid
#   dimension_visual_sky_light_factor -> xmm0 double (0 invalid)
#   dimension_visual_sky_light_level  -> xmm0 double (0 invalid)
#   dimension_visual_ambient_color    -> eax 0x00RRGGBB or -1 invalid
#   dimension_visual_skybox           -> eax 0/1/2 or -1 invalid
#   dimension_visual_cloud_height     -> xmm0 double (default 192.33 if absent,
#                                        -1.0 invalid)
#   dimension_visual_fixed_time       -> eax 0/1 or -1 invalid
#
# Invalid ids are rejected with -1 / 0.0 / -1.0 (never dereference NULL).
# ---------------------------------------------------------------------------

.equ DE_ID, 0
.equ DE_HAS_FIXED_TIME, 4
.equ DE_SKYBOX, 48
.equ DE_SKY_LIGHT_LEVEL, 56
.equ DE_SKY_LIGHT_FACTOR, 64
.equ DE_CLOUD_HEIGHT, 104
.equ DE_FOG_COLOR, 112
.equ DE_SKY_COLOR, 116
.equ DE_AMBIENT_LIGHT_COLOR, 120
.equ DE_CLOUD_COLOR, 124
.equ DE_SKY_LIGHT_COLOR, 128
.equ DE_COUNT, 3

.section .rodata
.align 8
dv_zero:    .double 0.0
dv_neg1:    .double -1.0
dv_192_33:  .double 192.3300018310547   # 192.33F widened to double
.align 4
dv_nether_fog: .long 0x00330808         # nether_wastes biome FOG_COLOR override

.section .text

# dv_env(edi=dim) -> rax DimensionEnv* or 0 (internal; preserves nothing)
.type dv_env, @function
dv_env:
    cmp     edi, DE_COUNT - 1
    ja      .Ldve_bad
    sub     rsp, 8
    call    dimension_env_get
    add     rsp, 8
    ret
.Ldve_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# dimension_visual_fog_color(edi=dim) -> eax RGB / -1
# ---------------------------------------------------------------------------
.global dimension_visual_fog_color
.type dimension_visual_fog_color, @function
dimension_visual_fog_color:
    test    edi, edi
    jz      .Ldvfc_env
    cmp     edi, 1
    je      .Ldvfc_nether
    cmp     edi, 2
    jne     .Ldvfc_bad
.Ldvfc_env:
    sub     rsp, 8
    call    dv_env
    add     rsp, 8
    test    rax, rax
    jz      .Ldvfc_bad
    mov     eax, dword ptr [rax + DE_FOG_COLOR]
    ret
.Ldvfc_nether:
    mov     eax, dword ptr [rip + dv_nether_fog]
    ret
.Ldvfc_bad:
    mov     eax, -1
    ret
.size dimension_visual_fog_color, . - dimension_visual_fog_color

# ---------------------------------------------------------------------------
# dimension_visual_sky_color(edi=dim) -> eax RGB / -1
# ---------------------------------------------------------------------------
.global dimension_visual_sky_color
.type dimension_visual_sky_color, @function
dimension_visual_sky_color:
    sub     rsp, 8
    call    dv_env
    add     rsp, 8
    test    rax, rax
    jz      .Ldvsc_bad
    mov     eax, dword ptr [rax + DE_SKY_COLOR]
    cmp     eax, -1
    jne     .Ldvsc_done
    xor     eax, eax                    # attribute absent -> default #000000
.Ldvsc_done:
    ret
.Ldvsc_bad:
    mov     eax, -1
    ret
.size dimension_visual_sky_color, . - dimension_visual_sky_color

# ---------------------------------------------------------------------------
# dimension_visual_cloud_color(edi=dim) -> eax ARGB / -1
# ---------------------------------------------------------------------------
.global dimension_visual_cloud_color
.type dimension_visual_cloud_color, @function
dimension_visual_cloud_color:
    sub     rsp, 8
    call    dv_env
    add     rsp, 8
    test    rax, rax
    jz      .Ldvcc_bad
    mov     eax, dword ptr [rax + DE_CLOUD_COLOR]
    cmp     eax, -1
    jne     .Ldvcc_done
    xor     eax, eax                    # absent cloud colour -> transparent black
.Ldvcc_done:
    ret
.Ldvcc_bad:
    mov     eax, -1
    ret
.size dimension_visual_cloud_color, . - dimension_visual_cloud_color

# ---------------------------------------------------------------------------
# dimension_visual_sky_light_color(edi=dim) -> eax RGB / -1
# ---------------------------------------------------------------------------
.global dimension_visual_sky_light_color
.type dimension_visual_sky_light_color, @function
dimension_visual_sky_light_color:
    sub     rsp, 8
    call    dv_env
    add     rsp, 8
    test    rax, rax
    jz      .Ldvslc_bad
    mov     eax, dword ptr [rax + DE_SKY_LIGHT_COLOR]
    ret
.Ldvslc_bad:
    mov     eax, -1
    ret
.size dimension_visual_sky_light_color, . - dimension_visual_sky_light_color

# ---------------------------------------------------------------------------
# dimension_visual_sky_light_factor(edi=dim) -> xmm0 double
# ---------------------------------------------------------------------------
.global dimension_visual_sky_light_factor
.type dimension_visual_sky_light_factor, @function
dimension_visual_sky_light_factor:
    sub     rsp, 8
    call    dv_env
    add     rsp, 8
    test    rax, rax
    jz      .Ldvslf_zero
    movsd   xmm0, qword ptr [rax + DE_SKY_LIGHT_FACTOR]
    ret
.Ldvslf_zero:
    xorpd   xmm0, xmm0
    ret
.size dimension_visual_sky_light_factor, . - dimension_visual_sky_light_factor

# ---------------------------------------------------------------------------
# dimension_visual_sky_light_level(edi=dim) -> xmm0 double
# ---------------------------------------------------------------------------
.global dimension_visual_sky_light_level
.type dimension_visual_sky_light_level, @function
dimension_visual_sky_light_level:
    sub     rsp, 8
    call    dv_env
    add     rsp, 8
    test    rax, rax
    jz      .Ldvslvl_zero
    movsd   xmm0, qword ptr [rax + DE_SKY_LIGHT_LEVEL]
    ret
.Ldvslvl_zero:
    xorpd   xmm0, xmm0
    ret
.size dimension_visual_sky_light_level, . - dimension_visual_sky_light_level

# ---------------------------------------------------------------------------
# dimension_visual_ambient_color(edi=dim) -> eax RGB / -1
# ---------------------------------------------------------------------------
.global dimension_visual_ambient_color
.type dimension_visual_ambient_color, @function
dimension_visual_ambient_color:
    sub     rsp, 8
    call    dv_env
    add     rsp, 8
    test    rax, rax
    jz      .Ldvac_bad
    mov     eax, dword ptr [rax + DE_AMBIENT_LIGHT_COLOR]
    ret
.Ldvac_bad:
    mov     eax, -1
    ret
.size dimension_visual_ambient_color, . - dimension_visual_ambient_color

# ---------------------------------------------------------------------------
# dimension_visual_skybox(edi=dim) -> eax 0/1/2 (OVERWORLD/NONE/END) or -1
# ---------------------------------------------------------------------------
.global dimension_visual_skybox
.type dimension_visual_skybox, @function
dimension_visual_skybox:
    sub     rsp, 8
    call    dv_env
    add     rsp, 8
    test    rax, rax
    jz      .Ldvsb_bad
    mov     eax, dword ptr [rax + DE_SKYBOX]
    ret
.Ldvsb_bad:
    mov     eax, -1
    ret
.size dimension_visual_skybox, . - dimension_visual_skybox

# ---------------------------------------------------------------------------
# dimension_visual_cloud_height(edi=dim) -> xmm0 double
#   absent (-1.0 sentinel) resolves to EnvironmentAttributes default 192.33F.
# ---------------------------------------------------------------------------
.global dimension_visual_cloud_height
.type dimension_visual_cloud_height, @function
dimension_visual_cloud_height:
    sub     rsp, 8
    call    dv_env
    add     rsp, 8
    test    rax, rax
    jz      .Ldvch_bad
    movsd   xmm0, qword ptr [rax + DE_CLOUD_HEIGHT]
    ucomisd xmm0, qword ptr [rip + dv_zero]
    jae     .Ldvch_done
    movsd   xmm0, qword ptr [rip + dv_192_33]
.Ldvch_done:
    ret
.Ldvch_bad:
    movsd   xmm0, qword ptr [rip + dv_neg1]
    ret
.size dimension_visual_cloud_height, . - dimension_visual_cloud_height

# ---------------------------------------------------------------------------
# dimension_visual_fixed_time(edi=dim) -> eax 0/1 or -1 invalid
# ---------------------------------------------------------------------------
.global dimension_visual_fixed_time
.type dimension_visual_fixed_time, @function
dimension_visual_fixed_time:
    sub     rsp, 8
    call    dv_env
    add     rsp, 8
    test    rax, rax
    jz      .Ldvft_bad
    mov     eax, dword ptr [rax + DE_HAS_FIXED_TIME]
    ret
.Ldvft_bad:
    mov     eax, -1
    ret
.size dimension_visual_fixed_time, . - dimension_visual_fixed_time

.section .note.GNU-stack,"",@progbits
