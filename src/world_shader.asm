.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 32 - Per-block procedural terrain palette / texture shader
#
# world_shader_color(edi=state, esi=face, edx=wx, ecx=wy, r8d=wz)
#   -> eax 0x00RRGGBB
#
# The shader combines:
#   * state/face dependent base material color (grass top vs side vs bottom,
#     dirt, stone, deeper-stone variants, sand, water, snow, log, leaves...)
#   * deterministic per-block hash grain derived from (state, x, y, z)
#   * face directional shading matching world_render (0.55..1.0)
# The renderer additionally enables rasterizer's 2x2 texel grain for fine
# pixel texture inside each block face.
# ---------------------------------------------------------------------------

.section .rodata
.align 4
ws_face_shade:
    .byte 140, 255, 190, 215, 175, 205, 0, 0

.section .text

# ws_brighten(eax=rgb, ecx=signed delta) -> eax=rgb; preserves r9..r13/rbx
.type ws_brighten, @function
ws_brighten:
    add     ecx, 256
    test    ecx, ecx
    jg      .Lwb_okf
    mov     ecx, 1
.Lwb_okf:
    mov     edx, eax
    shr     edx, 16
    and     edx, 255
    imul    edx, ecx
    shr     edx, 8
    cmp     edx, 255
    jbe     .Lwb_r_ok
    mov     edx, 255
.Lwb_r_ok:
    shl     edx, 16
    mov     edi, edx
    mov     edx, eax
    shr     edx, 8
    and     edx, 255
    imul    edx, ecx
    shr     edx, 8
    cmp     edx, 255
    jbe     .Lwb_g_ok
    mov     edx, 255
.Lwb_g_ok:
    shl     edx, 8
    or      edi, edx
    mov     edx, eax
    and     edx, 255
    imul    edx, ecx
    shr     edx, 8
    cmp     edx, 255
    jbe     .Lwb_b_ok
    mov     edx, 255
.Lwb_b_ok:
    or      edi, edx
    mov     eax, edi
    ret

# ws_shade(eax=rgb, r11d=face) -> eax=rgb (exact x/255 shade)
.type ws_shade, @function
ws_shade:
    test    eax, eax
    jz      .Lws_sh_zero
    cmp     r11d, 5
    ja      .Lws_sh_bad
    lea     rsi, [rip + ws_face_shade]
    movzx   ecx, byte ptr [rsi + r11]
    mov     edi, eax
    mov     eax, edi
    shr     eax, 16
    and     eax, 255
    imul    eax, ecx
    mov     edx, eax
    shr     edx, 8
    lea     eax, [rax + rdx + 1]
    shr     eax, 8
    shl     eax, 16
    mov     r8d, eax
    mov     eax, edi
    shr     eax, 8
    and     eax, 255
    imul    eax, ecx
    mov     edx, eax
    shr     edx, 8
    lea     eax, [rax + rdx + 1]
    shr     eax, 8
    shl     eax, 8
    or      r8d, eax
    mov     eax, edi
    and     eax, 255
    imul    eax, ecx
    mov     edx, eax
    shr     edx, 8
    lea     eax, [rax + rdx + 1]
    shr     eax, 8
    or      r8d, eax
    mov     eax, r8d
    ret
.Lws_sh_zero:
    xor     eax, eax
    ret
.Lws_sh_bad:
    xor     eax, eax
    ret

.global world_shader_color
.type world_shader_color, @function
world_shader_color:
    cmp     esi, 5
    ja      .Lwsc_zero
    push    rbx
    push    r12
    push    r13
    mov     r10d, edi                   # state
    mov     r11d, esi                   # face
    mov     ebx, edx                    # wx
    mov     r12d, ecx                   # wy
    mov     r13d, r8d                   # wz
    # deterministic 32-bit hash of (state, x, y, z)
    mov     r9d, edi
    imul    r9d, r9d, 0x9e3779b1
    mov     eax, ebx
    imul    eax, eax, 0x85ebca6b
    xor     r9d, eax
    mov     eax, r12d
    imul    eax, eax, 0xc2b2ae35
    xor     r9d, eax
    mov     eax, r13d
    imul    eax, eax, 0x27d4eb2f
    xor     r9d, eax
    mov     eax, r9d
    shr     eax, 16
    xor     r9d, eax
    imul    r9d, r9d, 0x7feb352d
    mov     eax, r9d
    shr     eax, 15
    xor     r9d, eax
    imul    r9d, r9d, 0x846ca68b
    mov     eax, r9d
    shr     eax, 16
    xor     r9d, eax

    cmp     r10d, 6
    je      .Lcase_grass
    cmp     r10d, 1
    je      .Lcase_stone
    cmp     r10d, 311
    je      .Lcase_stone
    cmp     r10d, 310
    je      .Lcase_dirt
    cmp     r10d, 4
    je      .Lcase_sand
    cmp     r10d, 3
    je      .Lcase_water
    cmp     r10d, 300
    je      .Lcase_log
    cmp     r10d, 301
    je      .Lcase_leaves
    cmp     r10d, 313
    je      .Lcase_gravel
    cmp     r10d, 314
    je      .Lcase_snow
    cmp     r10d, 315
    je      .Lcase_granite
    cmp     r10d, 316
    je      .Lcase_andesite
    cmp     r10d, 317
    je      .Lcase_diorite
    cmp     r10d, 318
    je      .Lcase_clay
    # fallback hashed color
    mov     eax, r9d
    shr     eax, 8
    and     eax, 0x00ffffff
    or      eax, 0x00404040
    jmp     .Lws_apply_shade

.Lcase_stone:
    cmp     r12d, -63
    jle     .Lcase_bedrock
    mov     eax, 0x84878d
    mov     ecx, r9d
    shr     ecx, 8
    and     ecx, 31
    sub     ecx, 15
    call    ws_brighten
    # dark cracks / speckles
    test    r9d, 31
    jnz     .Lws_apply_shade
    mov     ecx, -55
    call    ws_brighten
    jmp     .Lws_apply_shade
.Lcase_bedrock:
    mov     eax, 0x2b2b30
    mov     ecx, r9d
    shr     ecx, 12
    and     ecx, 31
    sub     ecx, 15
    call    ws_brighten
    jmp     .Lws_apply_shade

.Lcase_dirt:
    cmp     r11d, 1
    je      .Lcase_dirt_top
    mov     eax, 0x7a5334
    jmp     .Lcase_dirt_go
.Lcase_dirt_top:
    mov     eax, 0x855d3b
.Lcase_dirt_go:
    mov     ecx, r9d
    shr     ecx, 8
    and     ecx, 31
    sub     ecx, 15
    add     ecx, ecx                    # +/-30 clump variation
    call    ws_brighten
    jmp     .Lws_apply_shade

.Lcase_grass:
    cmp     r11d, 1
    je      .Lcase_grass_top
    cmp     r11d, 0
    je      .Lcase_grass_bottom
    # side: dirt with a greenish turf tint
    mov     eax, 0x6f7a3a
    mov     ecx, r9d
    shr     ecx, 8
    and     ecx, 31
    sub     ecx, 15
    call    ws_brighten
    jmp     .Lws_apply_shade
.Lcase_grass_bottom:
    mov     eax, 0x775233
    mov     ecx, r9d
    shr     ecx, 8
    and     ecx, 31
    sub     ecx, 15
    call    ws_brighten
    jmp     .Lws_apply_shade
.Lcase_grass_top:
    # patchy meadow palette: lush green vs sun-dried yellow-green
    mov     eax, ebx
    imul    eax, eax, 3
    mov     ecx, r13d
    imul    ecx, ecx, 5
    add     eax, ecx
    xor     eax, r12d
    and     eax, 7
    cmp     eax, 1
    ja      .Lcase_grass_lush
    mov     eax, 0x7fa84a
    jmp     .Lcase_grass_go
.Lcase_grass_lush:
    mov     eax, 0x579c36
.Lcase_grass_go:
    mov     ecx, r9d
    shr     ecx, 8
    and     ecx, 31
    sub     ecx, 15
    add     ecx, ecx
    call    ws_brighten
    jmp     .Lws_apply_shade

.Lcase_sand:
    mov     eax, 0xd9cd8e
    mov     ecx, ebx
    add     ecx, r13d
    add     ecx, r12d
    and     ecx, 3
    cmp     ecx, 1
    jne     .Lcase_sand_var
    mov     eax, 0xc8b97a
.Lcase_sand_var:
    mov     ecx, r9d
    shr     ecx, 8
    and     ecx, 31
    sub     ecx, 15
    call    ws_brighten
    jmp     .Lws_apply_shade

.Lcase_water:
    cmp     r11d, 1
    je      .Lcase_water_top
    mov     eax, 0x3563c7
    jmp     .Lcase_water_var
.Lcase_water_top:
    # animated-looking wave bands from world coordinates
    mov     eax, ebx
    add     eax, r13d
    add     eax, r13d
    add     eax, r12d
    and     eax, 7
    cmp     eax, 2
    jb      .Lcase_water_light
    mov     eax, 0x3f76e4
    jmp     .Lcase_water_var
.Lcase_water_light:
    mov     eax, 0x6fa4f4
.Lcase_water_var:
    mov     ecx, r9d
    shr     ecx, 8
    and     ecx, 15
    sub     ecx, 7
    call    ws_brighten
    jmp     .Lws_apply_shade

.Lcase_log:
    cmp     r11d, 0
    je      .Lcase_log_ring
    cmp     r11d, 1
    je      .Lcase_log_ring
    # bark: vertical dark/light striations keyed by column and y
    mov     eax, ebx
    imul    eax, eax, 7
    mov     ecx, r13d
    imul    ecx, ecx, 11
    add     eax, ecx
    mov     ecx, r12d
    add     eax, ecx
    and     eax, 7
    cmp     eax, 2
    ja      .Lcase_log_bark_light
    mov     eax, 0x51351d
    jmp     .Lcase_log_bark_var
.Lcase_log_bark_light:
    mov     eax, 0x75522e
.Lcase_log_bark_var:
    mov     ecx, r9d
    shr     ecx, 8
    and     ecx, 15
    sub     ecx, 7
    call    ws_brighten
    jmp     .Lws_apply_shade
.Lcase_log_ring:
    mov     eax, ebx
    imul    eax, eax, 7
    mov     ecx, r13d
    imul    ecx, ecx, 11
    add     eax, ecx
    and     eax, 3
    cmp     eax, 0
    jne     .Lcase_log_ring_l
    mov     eax, 0x8d6b3e
    jmp     .Lcase_log_ring_var
.Lcase_log_ring_l:
    mov     eax, 0xb5915b
.Lcase_log_ring_var:
    mov     ecx, r9d
    shr     ecx, 8
    and     ecx, 15
    sub     ecx, 7
    call    ws_brighten
    jmp     .Lws_apply_shade

.Lcase_leaves:
    mov     eax, 0x3d7c2c
    mov     ecx, r9d
    shr     ecx, 8
    and     ecx, 31
    sub     ecx, 15
    add     ecx, ecx
    add     ecx, ecx                    # +/-60 foliage mottling
    call    ws_brighten
    test    r9d, 7
    jnz     .Lcase_leaves_light
    mov     ecx, -45
    call    ws_brighten
    jmp     .Lws_apply_shade
.Lcase_leaves_light:
    test    r9d, 8
    jz      .Lws_apply_shade
    mov     ecx, 22
    call    ws_brighten
    jmp     .Lws_apply_shade

.Lcase_gravel:
    mov     eax, 0x8c8781
    mov     ecx, r9d
    shr     ecx, 8
    and     ecx, 63
    sub     ecx, 31
    add     ecx, ecx
    call    ws_brighten
    jmp     .Lws_apply_shade

.Lcase_snow:
    mov     eax, 0xeaf0f6
    mov     ecx, r9d
    shr     ecx, 8
    and     ecx, 7
    cmp     ecx, 0
    jne     .Lcase_snow_var
    mov     eax, 0xc6d9ec
.Lcase_snow_var:
    mov     ecx, r9d
    shr     ecx, 12
    and     ecx, 15
    sub     ecx, 7
    call    ws_brighten
    jmp     .Lws_apply_shade

.Lcase_granite:
    mov     eax, 0x9c6b5b
    mov     ecx, r9d
    shr     ecx, 8
    and     ecx, 31
    sub     ecx, 15
    add     ecx, ecx
    call    ws_brighten
    test    r9d, 16
    jz      .Lws_apply_shade
    mov     ecx, 28
    call    ws_brighten
    jmp     .Lws_apply_shade

.Lcase_andesite:
    mov     eax, 0x878c90
    mov     ecx, r9d
    shr     ecx, 8
    and     ecx, 31
    sub     ecx, 15
    add     ecx, ecx
    call    ws_brighten
    jmp     .Lws_apply_shade

.Lcase_diorite:
    mov     eax, 0xc7c9ce
    mov     ecx, r9d
    shr     ecx, 8
    and     ecx, 31
    sub     ecx, 15
    add     ecx, ecx
    call    ws_brighten
    test    r9d, 8
    jz      .Lws_apply_shade
    mov     ecx, -40
    call    ws_brighten
    jmp     .Lws_apply_shade

.Lcase_clay:
    mov     eax, 0xa5a9b9
    mov     ecx, r9d
    shr     ecx, 8
    and     ecx, 15
    sub     ecx, 7
    call    ws_brighten
    jmp     .Lws_apply_shade

.Lws_apply_shade:
    call    ws_shade
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lwsc_zero:
    xor     eax, eax
    ret
# ---------------------------------------------------------------------------
# Slice 36 - Official 16x16 vanilla block textures (cutout-capable)
#
# world_texel_rgba(edi=state, esi=face, edx=u 0..15, ecx=v 0..15)
#   -> eax 0xAARRGGBB (official texture bank + directional face shading)
# world_texel_color(...) -> eax 0x00RRGGBB (same RGB, alpha masked for HUD
#   icons and legacy callers).  v=0 is the bottom texel row, v=15 the top row.
# Texture ids + mip chain live in src/vanilla_textures.asm (generated from 26.3 assets).
# ---------------------------------------------------------------------------
.section .data
.align 4
wt_tex_lod:
    .long 0

.section .text
# world_set_tex_lod(edi=lod 0..4) -> eax 1
.global world_set_tex_lod
.type world_set_tex_lod, @function
world_set_tex_lod:
    test    edi, edi
    jge     .Lwtlod_lo_ok
    xor     edi, edi
.Lwtlod_lo_ok:
    cmp     edi, 4
    jle     .Lwtlod_hi_ok
    mov     edi, 4
.Lwtlod_hi_ok:
    mov     dword ptr [rip + wt_tex_lod], edi
    mov     eax, 1
    ret

.global world_texel_rgba
.type world_texel_rgba, @function
world_texel_rgba:
    mov     r11d, esi                   # keep face for ws_shade
    # Map block state (+face for grass/log) to official texture id 0..15.
    cmp     edi, 6
    je      .Lwt2_grass
    cmp     edi, 1
    je      .Lwt2_stone
    cmp     edi, 311
    je      .Lwt2_stone
    cmp     edi, 0xffff
    je      .Lwt2_bedrock
    cmp     edi, 310
    je      .Lwt2_dirt
    cmp     edi, 4
    je      .Lwt2_sand
    cmp     edi, 3
    je      .Lwt2_water
    cmp     edi, 300
    je      .Lwt2_log
    cmp     edi, 301
    je      .Lwt2_leaves
    cmp     edi, 313
    je      .Lwt2_gravel
    cmp     edi, 314
    je      .Lwt2_snow
    cmp     edi, 315
    je      .Lwt2_granite
    cmp     edi, 316
    je      .Lwt2_andesite
    cmp     edi, 317
    je      .Lwt2_diorite
    cmp     edi, 318
    je      .Lwt2_clay
    # unknown state: opaque neutral grey (matches pre-texture fallback)
    mov     eax, 0x00787878
    mov     r9d, 255
    jmp     .Lwt2_shade
.Lwt2_grass:
    cmp     esi, 1
    je      .Lwt2_grass_top
    cmp     esi, 0
    je      .Lwt2_dirt
    mov     edi, 1                      # grass_block_side (baked turf fringe)
    jmp     .Lwt2_sample
.Lwt2_grass_top:
    xor     edi, edi                    # grass_block_top (tinted)
    jmp     .Lwt2_sample
.Lwt2_dirt:
    mov     edi, 2
    jmp     .Lwt2_sample
.Lwt2_stone:
    mov     edi, 3
    jmp     .Lwt2_sample
.Lwt2_bedrock:
    mov     edi, 4
    jmp     .Lwt2_sample
.Lwt2_sand:
    mov     edi, 5
    jmp     .Lwt2_sample
.Lwt2_water:
    mov     edi, 6
    jmp     .Lwt2_sample
.Lwt2_snow:
    mov     edi, 7
    jmp     .Lwt2_sample
.Lwt2_log:
    cmp     esi, 1
    jbe     .Lwt2_log_top
    mov     edi, 9                      # oak_log bark
    jmp     .Lwt2_sample
.Lwt2_log_top:
    mov     edi, 8                      # oak_log_top rings (top & bottom)
    jmp     .Lwt2_sample
.Lwt2_leaves:
    mov     edi, 10                     # oak_leaves (foliage tint + cutout)
    jmp     .Lwt2_sample
.Lwt2_gravel:
    mov     edi, 11
    jmp     .Lwt2_sample
.Lwt2_granite:
    mov     edi, 12
    jmp     .Lwt2_sample
.Lwt2_andesite:
    mov     edi, 13
    jmp     .Lwt2_sample
.Lwt2_diorite:
    mov     edi, 14
    jmp     .Lwt2_sample
.Lwt2_clay:
    mov     edi, 15
.Lwt2_sample:
    mov     esi, edx                    # u
    mov     edx, ecx                    # v
    mov     ecx, dword ptr [rip + wt_tex_lod]
    call    vt_texel_rgba_lod
    mov     r9d, eax
    shr     r9d, 24                     # alpha byte
    and     eax, 0x00ffffff
.Lwt2_shade:
    call    ws_shade                    # r11d=face, preserves r9d
    shl     r9d, 24
    or      eax, r9d
    ret

.global world_texel_color
.type world_texel_color, @function
world_texel_color:
    call    world_texel_rgba
    and     eax, 0x00ffffff
    ret

.section .note.GNU-stack,"",@progbits
