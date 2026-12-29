.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 20 - World scene renderer (voxelmesh -> clip -> rasterizer)
#
# RenderTarget layout (56+ bytes):
#   +0  qword framebuffer (u32 ARGB)
#   +8  qword depth buffer (float, 1/w nearer = smaller)
#   +16 dword width
#   +20 dword height
#   +24 dword chunkRadius (render chunks with |dx|,|dz| <= radius)
#   +28 dword skyTop (0xRRGGBB)
#   +32 dword skyBottom
#   +36 dword flags (bit0 draw sky gradient, bit1 legacy clouds, bit2 official sky,
#                    bit3 weather doubles present at +64/+72,
#                    bit4 FANCY 3D extruded cloud pass after terrain,
#                    bit5 FAST flat CloudRenderer mesh,
#                    bit6 official 26.3 fog pass over depth<1 geometry,
#                    bit7 Slice 46 extended fog fields at +84..+111 are valid,
#                    bit8 Slice 47 fog effects extension at +104..+135 valid)
#   +40 qword quadsDrawn (written)
#   +48 qword trianglesDrawn (written)
#   +56 qword dayTime (flags bit2)
#   +64 double rainLevelRaw (flags bit3, Slice 42)
#   +72 double thunderLevelRaw (flags bit3, Slice 42)
#   +80 dword cloudRangeChunks 2..128 (flags bit4, Slice 44; client default 32)
#   --- Slice 46 extensions, read only when flags bit7 (0x80) is set ---
#   +84 dword fogFluid (0 auto-detect from camera block, 1 water, 2 lava, 3 powder)
#   +88 dword fogFlags (FogParameters flags bit0..5)
#   +92 dword fogBossOverlay (nonzero => FogParameters flag bit6 world fog clamp)
#   +96 double fogDeltaTicks (<0/0 => 1.0 tick)
#   --- Slice 47 extensions, read only when flags bit8 (0x100) is set ---
#   +104 double fogWaterVision (default 1.0 when bit8 clear)
#   +112 double fogDarkenWorld (default 0.0)
#   +120 double fogVoidRange (>0, default 32.0)
#   +128 dword fogMinY (default -64)
#   +132 dword fogSkyLight (0..15, default 15)
#   --- Slice 48 extensions, read only when flags bit9 (0x200) is set ---
#   +136 double fogStartDistance (FOG_START_DISTANCE)
#   +144 double fogEndDistance (FOG_END_DISTANCE)
#   +152 double skyFogEndDistance (SKY_FOG_END_DISTANCE)
#   +160 double cloudFogEndDistance (CLOUD_FOG_END_DISTANCE)
#   +168 dword dimensionId (0 overworld, 1 nether, 2 end)
#
# API:
#   world_render_frame(rdi=world, rsi=blockTable, rdx=camera, rcx=target)
#       -> eax quads drawn / -1 on invalid args
#   world_render_face_color(edi=state, esi=face 0..5) -> eax 0x00RRGGBB
#   world_render_fill_sky(rdi=fb, esi=w, edx=h,
#                         ecx=topColor, r8d=bottomColor) -> eax 1/0
#
# Pipeline:
#   1. sky gradient + depth clear to 1.0
#   2. for each loaded world chunk inside chunkRadius and each section
#      sy=0..23: voxelmesh_section -> quads
#   3. transform 4 corners by camera->viewProj, clip polygon against the
#      near plane (z+w >= 0), perspective divide, viewport transform
#   4. fan triangulate and call raster_triangle with depth test enabled
#
# Face shading multipliers (face code order):
#   -Y 0.55, +Y 1.00, -Z 0.745, +Z 0.843, -X 0.686, +X 0.804
# Static scratch: 12288 quad records (384 KiB) + per-call stack frame.
# ---------------------------------------------------------------------------

.equ WR_T_FB, 0
.equ WR_T_ZBUF, 8
.equ WR_T_W, 16
.equ WR_T_H, 20
.equ WR_T_RADIUS, 24
.equ WR_T_SKYTOP, 28
.equ WR_T_SKYBOT, 32
.equ WR_T_FLAGS, 36
.equ WR_T_QUADS, 40
.equ WR_T_TRIS, 48
.equ WR_T_TIME, 56    # Slice 38: absolute dayTime for sky_render_frame (flags bit2)
.equ WR_T_RAIN, 64    # Slice 42: raw rainLevel for sky_render_frame_wx (flags bit3)
.equ WR_T_THUNDER, 72 # Slice 42: raw thunderLevel
.equ WR_T_CLOUDRANGE, 80 # Slice 44: CloudRenderer range chunks 2..128 (bit4; default 32)
.equ WR_T_FOGFLUID, 84   # Slice 46 extended fog (valid with bit7): 0 auto,1 water,2 lava,3 powder
.equ WR_T_FOGFLAGS, 88   # FogParameters flags bit0..5
.equ WR_T_FOGBOSS, 92    # nonzero => FogParameters flag bit6
.equ WR_T_FOGDELTA, 96   # double deltaTicks (<=0 => 1.0)
.equ WR_T_FOG_WATERVISION, 104 # Slice 47 ext2 (valid with bit8): double
.equ WR_T_FOG_DARKEN, 112       # Slice 47 ext2: double darkenWorldAmount
.equ WR_T_FOG_VOIDRANGE, 120    # Slice 47 ext2: double voidDarknessOnsetRange
.equ WR_T_FOG_MINY, 128         # Slice 47 ext2: dword minY
.equ WR_T_FOG_SKYLIGHT, 132     # Slice 47 ext2: dword skyLight 0..15
.equ WR_T_FOG_START, 136        # Slice 48 ext3: double fogStartDistance
.equ WR_T_FOG_END, 144          # Slice 48 ext3: double fogEndDistance
.equ WR_T_SKY_END, 152          # Slice 48 ext3: double skyFogEndDistance
.equ WR_T_CLOUD_END, 160        # Slice 48 ext3: double cloudFogEndDistance
.equ WR_T_DIM_ID, 168           # Slice 48 ext3: dword dimension id 0..2
.equ WR_T_FLAG_FOG_EXT, 128
.equ WR_T_FLAG_FOG_EXT2, 256
.equ WR_T_FLAG_FOG_EXT3, 512

.equ CAM_X, 0
.equ CAM_Z, 16
.equ CAM_VP, 336

.equ WW_COUNT, 8
.equ WW_ENTRIES, 16

.equ WR_MAX_QUADS, 24576
.equ WR_NSECTIONS, 24
.equ WR_SEC_MINY, -64

.equ WR_CORNERS, 64
.equ WR_CLIPIN, 160
.equ WR_CLIPOUT, 288
.equ WR_VERTS, 480
.equ WR_QOX, 576
.equ WR_QOY, 580
.equ WR_QOZ, 584
.equ WR_QW, 588
.equ WR_QH, 592
.equ WR_ENTRY, 600
.equ WR_CHUNKIDX, 608
.equ WR_SY, 612
.equ WR_QI, 616
.equ WR_QCOUNT, 620
.equ WR_DRAWN, 624
.equ WR_TRI, 628
.equ WR_STATE, 632
.equ WR_FACE, 636
.equ WR_COLOR, 640
.equ WR_CLIPN, 644
.equ WR_CAMCX, 648
.equ WR_CAMCZ, 652
.equ WR_VTXOK, 656
.equ WR_CLIPUV, 672
.equ WR_LM, 660      # Slice 43: terrain lightmap RGB tint (0x00RRGGBB)
.equ WR_CPARAM, 760  # Slice 44: cloud3d_render params (72 bytes, 760..831)
.equ WR_LM_EF, 832   # Slice 50: temp save rain/thunder around End flash intensity call
.equ WR_FRAME, 848

.equ WR_FACE0_SHADE, 140
.equ WR_FACE1_SHADE, 255
.equ WR_FACE2_SHADE, 190
.equ WR_FACE3_SHADE, 215
.equ WR_FACE4_SHADE, 175
.equ WR_FACE5_SHADE, 205

.section .rodata
.align 16
wr_abs_mask:
    .quad 0x7fffffffffffffff
    .quad 0x7fffffffffffffff
.align 8
wr_zero: .double 0.0
wr_one:  .double 1.0
wr_half: .double 0.5
wr_eps:  .double 0.0000000001
wr_16:   .double 16.0
wr_one_d: .double 1.0
wr_tan35: .double 0.7002075382097097
wr_half_w: .double 0.5
wr_cloud_h: .double 36.0
wr_cloud_max: .double 600.0
wr_cloud_inv28: .double 0.03571428571428571
wr_sun_x: .double 0.42
wr_sun_y: .double 0.62
wr_sun_z: .double 0.66
wr_c_sunr: .double 245.0
wr_c_sung: .double 249.0
wr_c_sunb: .double 252.0
wr_c_255: .double 255.0
wr_c_200: .double 200.0
wr_c_135: .double 135.0
wr_c_5: .double 5.0
wr_c_3: .double 3.0
wr_c_2: .double 2.0
wr_c_1: .double 1.0
wr_c_0: .double 0.0
wr_c_0015: .double 0.0015
wr_onef: .long 0x3f800000             # 1.0f
wr_lod_s16: .float 1024.0             # >=32 px edge -> mip 0 (crisp)
wr_lod_s8:  .float 256.0              # >=16 px -> mip 1
wr_lod_s4:  .float 64.0               # >=8 px -> mip 2
wr_lod_s2:  .float 16.0               # >=4 px -> mip 3, else mip 4
.align 8
wr_quad_uv:
    .double 0.0, 0.0
    .double 1.0, 0.0
    .double 1.0, 1.0
    .double 0.0, 1.0
wr_face_shade:
    .byte WR_FACE0_SHADE, WR_FACE1_SHADE, WR_FACE2_SHADE
    .byte WR_FACE3_SHADE, WR_FACE4_SHADE, WR_FACE5_SHADE, 0, 0
.align 4
wr_state_colors:
    .long 0x000000, 0x7f7f7f, 0xcfe8ff, 0x3f76e4
    .long 0xd8c98a, 0xffcc55, 0x4c8a2e, 0xa07030
    .long 0x8a5a2b, 0x9c7a4c, 0x3f7a2e, 0x964b3c
    .long 0xf0f4f8, 0x9ad0ff, 0xff6a1a, 0xf2c94c

.section .bss
.align 16
wr_quadbuf:
    .skip WR_MAX_QUADS * 32
.align 16
wr_fog_params:
    .skip 160
.align 16
wr_fog_data:
    .skip 80
.align 16
.global wr_fog_state
wr_fog_state:
    .skip 16

.section .text

# ---------------------------------------------------------------------------
# wr_copy4(rdi=dst, rsi=src) -> rax=dst+32
# ---------------------------------------------------------------------------
.type wr_copy4, @function
wr_copy4:
    mov     rax, qword ptr [rsi]
    mov     qword ptr [rdi], rax
    mov     rax, qword ptr [rsi + 8]
    mov     qword ptr [rdi + 8], rax
    mov     rax, qword ptr [rsi + 16]
    mov     qword ptr [rdi + 16], rax
    mov     rax, qword ptr [rsi + 24]
    mov     qword ptr [rdi + 24], rax
    lea     rax, [rdi + 32]
    ret

# ---------------------------------------------------------------------------
# wr_lerp4(rdi=dst, rsi=a, rdx=b, xmm0=t) -> rax=dst+32
# ---------------------------------------------------------------------------
.type wr_lerp4, @function
wr_lerp4:
    xor     ecx, ecx
.Lwl4_loop:
    movsd   xmm1, qword ptr [rsi + rcx*8]
    movsd   xmm2, qword ptr [rdx + rcx*8]
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm0
    addsd   xmm1, xmm2
    movsd   qword ptr [rdi + rcx*8], xmm1
    inc     ecx
    cmp     ecx, 4
    jb      .Lwl4_loop
    lea     rax, [rdi + 32]
    ret

# ---------------------------------------------------------------------------
# wr_clip_near(rdi=in4*, esi=count 3..4, rdx=out5*) -> eax out count
# Clips a convex polygon in homogeneous clip space against z + w >= 0.
# Vertices are 4 doubles (x,y,z,w). Output capacity must be count+2.
# ---------------------------------------------------------------------------
.type wr_clip_near, @function
wr_clip_near:
    # rdi=in clip4*, esi=count 3..4, rdx=out clip5*, rcx=inUV*, r8=outUV*
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    mov     qword ptr [rsp], rcx           # inUV base
    mov     qword ptr [rsp + 8], r8        # outUV base
    mov     r12, rdi
    mov     r13, rdx
    mov     r14d, esi
    xor     r15d, r15d                     # out count
    xor     ebx, ebx                       # i
.Lwcn_loop:
    mov     eax, ebx
    dec     eax
    jns     .Lwcn_sidx_ok
    add     eax, r14d
.Lwcn_sidx_ok:
    mov     r10d, eax                      # prev index
    shl     rax, 5
    lea     rsi, [r12 + rax]               # S clip ptr
    mov     eax, ebx
    shl     rax, 5
    lea     rdx, [r12 + rax]               # E clip ptr
    movsd   xmm5, qword ptr [rsi + 16]
    addsd   xmm5, qword ptr [rsi + 24]     # ds
    movsd   xmm6, qword ptr [rdx + 16]
    addsd   xmm6, qword ptr [rdx + 24]     # de
    xor     r8d, r8d
    ucomisd xmm5, qword ptr [rip + wr_zero]
    setae   r8b                            # S inside
    xor     r9d, r9d
    ucomisd xmm6, qword ptr [rip + wr_zero]
    setae   r9b                            # E inside
    test    r9d, r9d
    jz      .Lwcn_e_out
    test    r8d, r8d
    jnz     .Lwcn_copy_e
    # intersection = lerp(S, E, t), t = ds/(ds-de)
    movapd  xmm0, xmm5
    subsd   xmm0, xmm6
    divsd   xmm5, xmm0
    movapd  xmm0, xmm5
    mov     rdi, r13
    call    wr_lerp4
    mov     r13, rax
    # UV intersection
    mov     rax, qword ptr [rsp]           # inUV
    mov     rcx, r10
    shl     rcx, 4
    movsd   xmm1, qword ptr [rax + rcx]      # uS
    movsd   xmm2, qword ptr [rax + rcx + 16] # uE
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm0
    addsd   xmm1, xmm2
    mov     r9, qword ptr [rsp + 8]
    mov     rax, r15
    shl     rax, 4
    movsd   qword ptr [r9 + rax], xmm1
    movsd   xmm1, qword ptr [rsp]          # reload base (careful reg)
    mov     rcx, r10
    shl     rcx, 4
    movsd   xmm1, qword ptr [rsi]
    # use clip==UV? no: recompute v from inUV
    mov     rax, qword ptr [rsp]
    mov     rcx, r10
    shl     rcx, 4
    movsd   xmm1, qword ptr [rax + rcx + 8]
    movsd   xmm2, qword ptr [rax + rcx + 24]
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm0
    addsd   xmm1, xmm2
    mov     r9, qword ptr [rsp + 8]
    mov     rax, r15
    shl     rax, 4
    movsd   qword ptr [r9 + rax + 8], xmm1
    inc     r15d
.Lwcn_copy_e:
    shl     rbx, 5
    lea     rsi, [r12 + rbx]
    shr     rbx, 5
    mov     rdi, r13
    call    wr_copy4
    mov     r13, rax
    # copy UV[i] -> outUV[out]
    mov     rax, qword ptr [rsp]
    mov     rcx, rbx
    shl     rcx, 4
    movsd   xmm1, qword ptr [rax + rcx]
    movsd   xmm2, qword ptr [rax + rcx + 8]
    mov     r9, qword ptr [rsp + 8]
    mov     rax, r15
    shl     rax, 4
    movsd   qword ptr [r9 + rax], xmm1
    movsd   qword ptr [r9 + rax + 8], xmm2
    inc     r15d
    jmp     .Lwcn_next
.Lwcn_e_out:
    test    r8d, r8d
    jz      .Lwcn_next
    # S inside, E outside: intersection only
    movapd  xmm0, xmm5
    subsd   xmm0, xmm6
    divsd   xmm5, xmm0
    movapd  xmm0, xmm5
    mov     rdi, r13
    call    wr_lerp4
    mov     r13, rax
    mov     rax, qword ptr [rsp]
    mov     rcx, r10
    shl     rcx, 4
    movsd   xmm1, qword ptr [rax + rcx]
    movsd   xmm2, qword ptr [rax + rcx + 16]
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm0
    addsd   xmm1, xmm2
    mov     r9, qword ptr [rsp + 8]
    mov     rax, r15
    shl     rax, 4
    movsd   qword ptr [r9 + rax], xmm1
    mov     rax, qword ptr [rsp]
    mov     rcx, r10
    shl     rcx, 4
    movsd   xmm1, qword ptr [rax + rcx + 8]
    movsd   xmm2, qword ptr [rax + rcx + 24]
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm0
    addsd   xmm1, xmm2
    mov     r9, qword ptr [rsp + 8]
    mov     rax, r15
    shl     rax, 4
    movsd   qword ptr [r9 + rax + 8], xmm1
    inc     r15d
.Lwcn_next:
    inc     ebx
    cmp     ebx, r14d
    jb      .Lwcn_loop
    mov     eax, r15d
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# world_render_face_color(edi=state, esi=face) -> eax=0x00RRGGBB
# ---------------------------------------------------------------------------
.global world_render_face_color
.type world_render_face_color, @function
world_render_face_color:
    cmp     esi, 5
    ja      .Lwfc_badface
    cmp     edi, 15
    ja      .Lwfc_hash
    lea     rcx, [rip + wr_state_colors]
    mov     eax, dword ptr [rcx + rdi*4]
    jmp     .Lwfc_shade
.Lwfc_hash:
    mov     eax, edi
    imul    eax, eax, 0x9e3779b1
    shr     eax, 8
    and     eax, 0x00ffffff
    or      eax, 0x00404040             # keep hashed colors visible
.Lwfc_shade:
    lea     rcx, [rip + wr_face_shade]
    movzx   ecx, byte ptr [rcx + rsi]
    mov     r10d, eax                   # source RGB
    # Exact x/255 for 0..65025: (x + 1 + (x >> 8)) >> 8
    mov     eax, r10d
    shr     eax, 16
    imul    eax, ecx
    mov     edx, eax
    shr     edx, 8
    lea     eax, [rax + rdx + 1]
    shr     eax, 8
    shl     eax, 16
    mov     r8d, eax
    mov     eax, r10d
    shr     eax, 8
    and     eax, 255
    imul    eax, ecx
    mov     edx, eax
    shr     edx, 8
    lea     eax, [rax + rdx + 1]
    shr     eax, 8
    shl     eax, 8
    or      r8d, eax
    mov     eax, r10d
    and     eax, 255
    imul    eax, ecx
    mov     edx, eax
    shr     edx, 8
    lea     eax, [rax + rdx + 1]
    shr     eax, 8
    or      r8d, eax
    mov     eax, r8d
    ret
.Lwfc_badface:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# world_render_fill_sky(fb, w, h, topColor, bottomColor) -> 1/0
# ---------------------------------------------------------------------------
.global world_render_fill_sky
.type world_render_fill_sky, @function
world_render_fill_sky:
    test    rdi, rdi
    jz      .Lwfs_bad
    test    esi, esi
    jle     .Lwfs_bad
    test    edx, edx
    jle     .Lwfs_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r12, rdi                    # fb / advancing row pointer
    mov     r13d, esi                   # w
    mov     r14d, edx                   # h
    mov     r15d, ecx                   # top color
    mov     ebx, r8d                    # bottom color
    xor     r9d, r9d                    # y
    mov     rdi, r12                    # row pointer
.Lwfs_row:
    test    r9d, r9d
    jnz     .Lwfs_ratio
    xor     r10d, r10d                  # t = 0 (also covers h == 1)
    jmp     .Lwfs_t_done
.Lwfs_ratio:
    cmp     r14d, 1
    je      .Lwfs_t_zero
    mov     eax, r9d
    imul    eax, eax, 255
    xor     edx, edx
    mov     ecx, r14d
    dec     ecx
    div     ecx
    mov     r10d, eax                   # t 0..255
    jmp     .Lwfs_t_done
.Lwfs_t_zero:
    xor     r10d, r10d
.Lwfs_t_done:
    # color = top + trunc_adjusted((bottom-top)*t / 255), exact original order
    xor     r11d, r11d
    # R
    mov     eax, r15d
    shr     eax, 16
    and     eax, 255
    mov     ecx, ebx
    shr     ecx, 16
    and     ecx, 255
    sub     ecx, eax
    imul    ecx, r10d
    mov     edx, ecx
    sar     edx, 31
    and     edx, 255
    add     ecx, edx
    mov     eax, ecx
    cdq
    mov     ecx, 255
    idiv    ecx
    mov     edx, r15d
    shr     edx, 16
    and     edx, 255
    add     eax, edx
    shl     eax, 16
    or      r11d, eax
    # G
    mov     eax, r15d
    shr     eax, 8
    and     eax, 255
    mov     ecx, ebx
    shr     ecx, 8
    and     ecx, 255
    sub     ecx, eax
    imul    ecx, r10d
    mov     edx, ecx
    sar     edx, 31
    and     edx, 255
    add     ecx, edx
    mov     eax, ecx
    cdq
    mov     ecx, 255
    idiv    ecx
    mov     edx, r15d
    shr     edx, 8
    and     edx, 255
    add     eax, edx
    shl     eax, 8
    or      r11d, eax
    # B
    mov     eax, r15d
    and     eax, 255
    mov     ecx, ebx
    and     ecx, 255
    sub     ecx, eax
    imul    ecx, r10d
    mov     edx, ecx
    sar     edx, 31
    and     edx, 255
    add     ecx, edx
    mov     eax, ecx
    cdq
    mov     ecx, 255
    idiv    ecx
    mov     edx, r15d
    and     edx, 255
    add     eax, edx
    or      r11d, eax
    mov     eax, r11d
    mov     ecx, r13d
    rep stosd
    inc     r9d
    cmp     r9d, r14d
    jl      .Lwfs_row
    mov     eax, 1
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lwfs_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# world_render_frame(world, blockTable, camera, target) -> eax quads / -1
# ---------------------------------------------------------------------------
.global world_render_frame
.type world_render_frame, @function
world_render_frame:
    test    rdi, rdi
    jz      .Lwrf_bad
    test    rsi, rsi
    jz      .Lwrf_bad
    test    rdx, rdx
    jz      .Lwrf_bad
    test    rcx, rcx
    jz      .Lwrf_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, WR_FRAME
    mov     r12, rdi                    # world
    mov     r13, rsi                    # table
    mov     r14, rdx                    # camera
    mov     r15, rcx                    # target
    mov     qword ptr [r15 + WR_T_QUADS], 0
    mov     qword ptr [r15 + WR_T_TRIS], 0
    mov     dword ptr [rsp + WR_DRAWN], 0
    mov     dword ptr [rsp + WR_TRI], 0
    # validate target fields
    cmp     qword ptr [r15 + WR_T_FB], 0
    je      .Lwrf_fail
    cmp     qword ptr [r15 + WR_T_ZBUF], 0
    je      .Lwrf_fail
    mov     eax, dword ptr [r15 + WR_T_W]
    test    eax, eax
    jle     .Lwrf_fail
    mov     edx, dword ptr [r15 + WR_T_H]
    test    edx, edx
    jle     .Lwrf_fail
    # sky
    test    dword ptr [r15 + WR_T_FLAGS], 1
    jz      .Lwrf_nosky
    mov     rdi, qword ptr [r15 + WR_T_FB]
    mov     esi, dword ptr [r15 + WR_T_W]
    mov     edx, dword ptr [r15 + WR_T_H]
    mov     ecx, dword ptr [r15 + WR_T_SKYTOP]
    mov     r8d, dword ptr [r15 + WR_T_SKYBOT]
    call    world_render_fill_sky
    # bit2 (Slice 38): official sky layer (stars, sun, 8-phase moon, cloud mask)
    test    dword ptr [r15 + WR_T_FLAGS], 4
    jz      .Lwrf_try_legacy_sky
    # Slice 44: FANCY 3D clouds replace the flat mask plane for the sky pass
    test    dword ptr [r15 + WR_T_FLAGS], 16
    jz      .Lwrf_sky_flat_ok
    xor     edi, edi
    call    sky_set_flat_cloud
.Lwrf_sky_flat_ok:
    mov     rdi, r14
    mov     rsi, qword ptr [r15 + WR_T_FB]
    mov     edx, dword ptr [r15 + WR_T_W]
    mov     ecx, dword ptr [r15 + WR_T_H]
    mov     r8, qword ptr [r15 + WR_T_TIME]
    xorpd   xmm0, xmm0
    xorpd   xmm1, xmm1
    test    dword ptr [r15 + WR_T_FLAGS], 8
    jz      .Lwrf_sky_weather_ready
    movsd   xmm0, qword ptr [r15 + WR_T_RAIN]
    movsd   xmm1, qword ptr [r15 + WR_T_THUNDER]
.Lwrf_sky_weather_ready:
    # Slice 49: RenderTarget ext3 (bit9) dimension-aware sky pass
    test    dword ptr [r15 + WR_T_FLAGS], WR_T_FLAG_FOG_EXT3
    jz      .Lwrf_sky_legacy
    mov     r9d, dword ptr [r15 + WR_T_DIM_ID]
    cmp     r9d, 2
    ja      .Lwrf_sky_legacy
    call    sky_render_frame_dim
    jmp     .Lwrf_sky_after
.Lwrf_sky_legacy:
    test    dword ptr [r15 + WR_T_FLAGS], 8
    jz      .Lwrf_sky_no_wx
    call    sky_render_frame_wx
    jmp     .Lwrf_sky_after
.Lwrf_sky_no_wx:
    call    sky_render_frame
.Lwrf_sky_after:
    test    dword ptr [r15 + WR_T_FLAGS], 16
    jz      .Lwrf_depth
    mov     edi, 1
    call    sky_set_flat_cloud
    jmp     .Lwrf_depth
.Lwrf_try_legacy_sky:
    # bit1: optional blocky clouds + sun (disabled in legacy render tests)
    test    dword ptr [r15 + WR_T_FLAGS], 2
    jz      .Lwrf_depth
    mov     rdi, r14
    mov     rsi, qword ptr [r15 + WR_T_FB]
    mov     edx, dword ptr [r15 + WR_T_W]
    mov     ecx, dword ptr [r15 + WR_T_H]
    call    world_render_sky_clouds
    jmp     .Lwrf_depth
.Lwrf_nosky:
    mov     rdi, qword ptr [r15 + WR_T_FB]
    mov     esi, dword ptr [r15 + WR_T_W]
    mov     edx, dword ptr [r15 + WR_T_H]
    mov     ecx, dword ptr [r15 + WR_T_SKYTOP]
    call    raster_clear
.Lwrf_depth:
    mov     rdi, qword ptr [r15 + WR_T_ZBUF]
    mov     esi, dword ptr [r15 + WR_T_W]
    mov     edx, dword ptr [r15 + WR_T_H]
    movss   xmm0, dword ptr [rip + wr_onef]
    call    raster_clear_depth
    # Slice 43: official 26.3 sky lightmap tint for terrain pixels
    mov     dword ptr [rsp + WR_LM], 0x00ffffff
    test    dword ptr [r15 + WR_T_FLAGS], 4
    jz      .Lwrf_lm_done
    mov     rdi, qword ptr [r15 + WR_T_TIME]
    xorpd   xmm0, xmm0
    xorpd   xmm1, xmm1
    test    dword ptr [r15 + WR_T_FLAGS], 8
    jz      .Lwrf_lm_weather_ready
    movsd   xmm0, qword ptr [r15 + WR_T_RAIN]
    movsd   xmm1, qword ptr [r15 + WR_T_THUNDER]
.Lwrf_lm_weather_ready:
    # Slice 49: dimension base AMBIENT / SKY_LIGHT_COLOR / SKY_LIGHT_FACTOR
    test    dword ptr [r15 + WR_T_FLAGS], WR_T_FLAG_FOG_EXT3
    jz      .Lwrf_lm_call
    mov     edi, dword ptr [r15 + WR_T_DIM_ID]
    cmp     edi, 2
    ja      .Lwrf_lm_call
    mov     rsi, qword ptr [r15 + WR_T_TIME]
    xorpd   xmm2, xmm2
    cmp     edi, 2
    jne     .Lwrf_lm_dim_go
    # Slice 50: EndFlashState intensity boosts End lightmap skyFactor
    movsd   qword ptr [rsp + WR_LM_EF], xmm0
    movsd   qword ptr [rsp + WR_LM_EF + 8], xmm1
    movsd   xmm0, qword ptr [rip + wr_one_d]
    call    end_flash_global_get_intensity
    movapd  xmm2, xmm0
    movsd   xmm0, qword ptr [rsp + WR_LM_EF]
    movsd   xmm1, qword ptr [rsp + WR_LM_EF + 8]
.Lwrf_lm_dim_go:
    call    sky_env_lightmap_rgb_dim_ef
    jmp     .Lwrf_lm_store
.Lwrf_lm_call:
    call    sky_env_lightmap_rgb
.Lwrf_lm_store:
    mov     dword ptr [rsp + WR_LM], eax
.Lwrf_lm_done:
    # camera chunk coordinates
    movsd   xmm0, qword ptr [r14 + CAM_X]
    divsd   xmm0, qword ptr [rip + wr_16]
    call    mth_floor_d
    mov     dword ptr [rsp + WR_CAMCX], eax
    movsd   xmm0, qword ptr [r14 + CAM_Z]
    divsd   xmm0, qword ptr [rip + wr_16]
    call    mth_floor_d
    mov     dword ptr [rsp + WR_CAMCZ], eax
    xor     edi, edi
    call    raster_set_texture
    lea     rdi, [rip + world_texel_rgba]
    call    raster_set_sampler
    mov     edi, 1
    call    raster_set_alpha_test
    mov     edi, dword ptr [rsp + WR_LM]
    call    raster_set_tint
    # iterate chunks
    mov     dword ptr [rsp + WR_CHUNKIDX], 0
.Lwrf_chunk:
    mov     eax, dword ptr [rsp + WR_CHUNKIDX]
    cmp     eax, dword ptr [r12 + WW_COUNT]
    jge     .Lwrf_done
    mov     rdx, qword ptr [r12 + WW_ENTRIES]
    mov     rcx, rax
    shl     rcx, 4
    add     rdx, rcx
    mov     qword ptr [rsp + WR_ENTRY], rdx
    # |cx - camCx| <= radius
    mov     eax, dword ptr [rdx]
    sub     eax, dword ptr [rsp + WR_CAMCX]
    mov     ecx, eax
    sar     ecx, 31
    xor     eax, ecx
    sub     eax, ecx
    cmp     eax, dword ptr [r15 + WR_T_RADIUS]
    jg      .Lwrf_next_chunk
    mov     rdx, qword ptr [rsp + WR_ENTRY]
    mov     eax, dword ptr [rdx + 4]
    sub     eax, dword ptr [rsp + WR_CAMCZ]
    mov     ecx, eax
    sar     ecx, 31
    xor     eax, ecx
    sub     eax, ecx
    cmp     eax, dword ptr [r15 + WR_T_RADIUS]
    jg      .Lwrf_next_chunk
    # sections
    mov     dword ptr [rsp + WR_SY], 0
.Lwrf_sy:
    mov     rdx, qword ptr [rsp + WR_ENTRY]
    mov     rdi, r12
    mov     rsi, r13
    mov     edx, dword ptr [rdx]        # cx
    mov     ecx, dword ptr [rsp + WR_SY]
    mov     r8, qword ptr [rsp + WR_ENTRY]
    mov     r8d, dword ptr [r8 + 4]     # cz
    lea     r9, [rip + wr_quadbuf]
    sub     rsp, 16
    mov     dword ptr [rsp], WR_MAX_QUADS
    call    voxelmesh_section_textured
    add     rsp, 16
    test    eax, eax
    js      .Lwrf_next_sy
    mov     dword ptr [rsp + WR_QCOUNT], eax
    mov     dword ptr [rsp + WR_QI], 0
.Lwrf_quad:
    mov     eax, dword ptr [rsp + WR_QI]
    cmp     eax, dword ptr [rsp + WR_QCOUNT]
    jge     .Lwrf_next_sy
    mov     ecx, eax
    shl     rcx, 5
    lea     rbx, [rip + wr_quadbuf]
    add     rbx, rcx
    mov     eax, dword ptr [rbx + 0]
    mov     dword ptr [rsp + WR_QOX], eax
    mov     eax, dword ptr [rbx + 4]
    mov     dword ptr [rsp + WR_QOY], eax
    mov     eax, dword ptr [rbx + 8]
    mov     dword ptr [rsp + WR_QOZ], eax
    mov     eax, dword ptr [rbx + 12]
    mov     dword ptr [rsp + WR_QW], eax
    mov     eax, dword ptr [rbx + 16]
    mov     dword ptr [rsp + WR_QH], eax
    mov     eax, dword ptr [rbx + 20]
    mov     dword ptr [rsp + WR_STATE], eax
    mov     eax, dword ptr [rbx + 24]
    mov     dword ptr [rsp + WR_FACE], eax
    # build 4 world-space corners
    cvtsi2sd xmm0, dword ptr [rsp + WR_QOX]   # x
    cvtsi2sd xmm1, dword ptr [rsp + WR_QOY]   # y
    cvtsi2sd xmm2, dword ptr [rsp + WR_QOZ]   # z
    cvtsi2sd xmm3, dword ptr [rsp + WR_QW]    # w
    cvtsi2sd xmm4, dword ptr [rsp + WR_QH]    # h
    mov     eax, dword ptr [rsp + WR_FACE]
    cmp     eax, 1
    jbe     .Lwrf_face_y
    cmp     eax, 3
    jbe     .Lwrf_face_z
    # X faces: A(x,y,z) B(x,y,z+w) C(x,y+h,z+w) D(x,y+h,z)
    movsd   qword ptr [rsp + WR_CORNERS + 0], xmm0
    movsd   qword ptr [rsp + WR_CORNERS + 8], xmm1
    movsd   qword ptr [rsp + WR_CORNERS + 16], xmm2
    movsd   qword ptr [rsp + WR_CORNERS + 24], xmm0
    movsd   qword ptr [rsp + WR_CORNERS + 32], xmm1
    movapd  xmm5, xmm2
    addsd   xmm5, xmm3
    movsd   qword ptr [rsp + WR_CORNERS + 40], xmm5
    movapd  xmm6, xmm1
    addsd   xmm6, xmm4
    movsd   qword ptr [rsp + WR_CORNERS + 48], xmm0
    movsd   qword ptr [rsp + WR_CORNERS + 56], xmm6
    movsd   qword ptr [rsp + WR_CORNERS + 64], xmm5
    movsd   qword ptr [rsp + WR_CORNERS + 72], xmm0
    movsd   qword ptr [rsp + WR_CORNERS + 80], xmm6
    movsd   qword ptr [rsp + WR_CORNERS + 88], xmm2
    jmp     .Lwrf_corners_done
.Lwrf_face_y:
    # Y faces: A(x,y,z) B(x+w,y,z) C(x+w,y,z+h) D(x,y,z+h)
    movapd  xmm5, xmm0
    addsd   xmm5, xmm3
    movsd   qword ptr [rsp + WR_CORNERS + 0], xmm0
    movsd   qword ptr [rsp + WR_CORNERS + 8], xmm1
    movsd   qword ptr [rsp + WR_CORNERS + 16], xmm2
    movsd   qword ptr [rsp + WR_CORNERS + 24], xmm5
    movsd   qword ptr [rsp + WR_CORNERS + 32], xmm1
    movsd   qword ptr [rsp + WR_CORNERS + 40], xmm2
    movapd  xmm6, xmm2
    addsd   xmm6, xmm4
    movsd   qword ptr [rsp + WR_CORNERS + 48], xmm5
    movsd   qword ptr [rsp + WR_CORNERS + 56], xmm1
    movsd   qword ptr [rsp + WR_CORNERS + 64], xmm6
    movsd   qword ptr [rsp + WR_CORNERS + 72], xmm0
    movsd   qword ptr [rsp + WR_CORNERS + 80], xmm1
    movsd   qword ptr [rsp + WR_CORNERS + 88], xmm6
    jmp     .Lwrf_corners_done
.Lwrf_face_z:
    # Z faces: A(x,y,z) B(x+w,y,z) C(x+w,y+h,z) D(x,y+h,z)
    movapd  xmm5, xmm0
    addsd   xmm5, xmm3
    movapd  xmm6, xmm1
    addsd   xmm6, xmm4
    movsd   qword ptr [rsp + WR_CORNERS + 0], xmm0
    movsd   qword ptr [rsp + WR_CORNERS + 8], xmm1
    movsd   qword ptr [rsp + WR_CORNERS + 16], xmm2
    movsd   qword ptr [rsp + WR_CORNERS + 24], xmm5
    movsd   qword ptr [rsp + WR_CORNERS + 32], xmm1
    movsd   qword ptr [rsp + WR_CORNERS + 40], xmm2
    movsd   qword ptr [rsp + WR_CORNERS + 48], xmm5
    movsd   qword ptr [rsp + WR_CORNERS + 56], xmm6
    movsd   qword ptr [rsp + WR_CORNERS + 64], xmm2
    movsd   qword ptr [rsp + WR_CORNERS + 72], xmm0
    movsd   qword ptr [rsp + WR_CORNERS + 80], xmm6
    movsd   qword ptr [rsp + WR_CORNERS + 88], xmm2
.Lwrf_corners_done:
    # transform 4 corners by viewProj
    lea     rdi, [r14 + CAM_VP]
    lea     rsi, [rsp + WR_CORNERS]
    lea     rdx, [rsp + WR_CLIPIN]
    call    mat4_transform_point
    lea     rdi, [r14 + CAM_VP]
    lea     rsi, [rsp + WR_CORNERS + 24]
    lea     rdx, [rsp + WR_CLIPIN + 32]
    call    mat4_transform_point
    lea     rdi, [r14 + CAM_VP]
    lea     rsi, [rsp + WR_CORNERS + 48]
    lea     rdx, [rsp + WR_CLIPIN + 64]
    call    mat4_transform_point
    lea     rdi, [r14 + CAM_VP]
    lea     rsi, [rsp + WR_CORNERS + 72]
    lea     rdx, [rsp + WR_CLIPIN + 96]
    call    mat4_transform_point
    # near clip (clip position and face UV together)
    lea     rdi, [rsp + WR_CLIPIN]
    mov     esi, 4
    lea     rdx, [rsp + WR_CLIPOUT]
    lea     rcx, [rip + wr_quad_uv]
    lea     r8, [rsp + WR_CLIPUV]
    call    wr_clip_near
    mov     dword ptr [rsp + WR_CLIPN], eax
    cmp     eax, 3
    jl      .Lwrf_quad_next
    # per-block textured face color
    mov     edi, dword ptr [rsp + WR_STATE]
    mov     esi, dword ptr [rsp + WR_FACE]
    mov     edx, dword ptr [rsp + WR_QOX]
    mov     ecx, dword ptr [rsp + WR_QOY]
    mov     r8d, dword ptr [rsp + WR_QOZ]
    call    world_shader_color
    mov     dword ptr [rsp + WR_COLOR], eax
    # sampler state: state 1 below y=-63 renders as bedrock (-1 marker)
    mov     edi, dword ptr [rsp + WR_STATE]
    cmp     edi, 1
    jne     .Lwrf_texstate_ok
    cmp     dword ptr [rsp + WR_QOY], -63
    jg      .Lwrf_texstate_ok
    mov     edi, 0xffff
.Lwrf_texstate_ok:
    mov     esi, dword ptr [rsp + WR_FACE]
    call    raster_set_tex_state
    # tile texture once per block across greedy-meshed quad spans
    mov     edi, dword ptr [rsp + WR_QW]
    mov     esi, dword ptr [rsp + WR_QH]
    call    raster_set_uv_scale
    # viewport transform each vertex
    mov     dword ptr [rsp + WR_VTXOK], 1
    xor     ecx, ecx
.Lwrf_vp:
    cmp     ecx, dword ptr [rsp + WR_CLIPN]
    jge     .Lwrf_vp_done
    mov     eax, ecx
    shl     rax, 5
    lea     rsi, [rsp + WR_CLIPOUT + rax]
    movsd   xmm0, qword ptr [rsi + 24]  # w
    ucomisd xmm0, qword ptr [rip + wr_eps]
    jbe     .Lwrf_vp_bad
    movsd   xmm7, qword ptr [rip + wr_one]
    divsd   xmm7, xmm0                  # invW
    # ndc x, y, z
    movsd   xmm1, qword ptr [rsi]
    mulsd   xmm1, xmm7                  # ndc.x
    mulsd   xmm1, qword ptr [rip + wr_half]
    addsd   xmm1, qword ptr [rip + wr_half]
    cvtsi2sd xmm2, dword ptr [r15 + WR_T_W]
    mulsd   xmm1, xmm2                  # sx
    movsd   xmm2, qword ptr [rsi + 8]
    mulsd   xmm2, xmm7                  # ndc.y
    mulsd   xmm2, qword ptr [rip + wr_half]
    movsd   xmm3, qword ptr [rip + wr_half]
    subsd   xmm3, xmm2                  # 0.5 - ndc.y*0.5
    cvtsi2sd xmm2, dword ptr [r15 + WR_T_H]
    mulsd   xmm3, xmm2                  # sy
    movsd   xmm4, qword ptr [rsi + 16]
    mulsd   xmm4, xmm7                  # ndc.z
    mulsd   xmm4, qword ptr [rip + wr_half]
    addsd   xmm4, qword ptr [rip + wr_half]
    # pack float vertex at WR_VERTS + ecx*16
    mov     eax, ecx
    shl     rax, 4
    lea     rdi, [rsp + WR_VERTS + rax]
    cvtsd2ss xmm1, xmm1
    movss   dword ptr [rdi], xmm1
    cvtsd2ss xmm3, xmm3
    movss   dword ptr [rdi + 4], xmm3
    cvtsd2ss xmm4, xmm4
    movss   dword ptr [rdi + 8], xmm4
    mov     edx, dword ptr [rsp + WR_COLOR]
    mov     dword ptr [rdi + 12], edx
    inc     ecx
    jmp     .Lwrf_vp
.Lwrf_vp_bad:
    mov     dword ptr [rsp + WR_VTXOK], 0
.Lwrf_vp_done:
    cmp     dword ptr [rsp + WR_VTXOK], 0
    je      .Lwrf_quad_next
    # Estimate projected quad edge length (px) and pick a mip lod 0..4.
    lea     rsi, [rsp + WR_VERTS]
    movss   xmm0, dword ptr [rsi]
    subss   xmm0, dword ptr [rsi + 16]
    mulss   xmm0, xmm0
    movss   xmm1, dword ptr [rsi + 4]
    subss   xmm1, dword ptr [rsi + 20]
    mulss   xmm1, xmm1
    addss   xmm0, xmm1
    movss   xmm2, dword ptr [rsi + 16]
    subss   xmm2, dword ptr [rsi + 32]
    mulss   xmm2, xmm2
    movss   xmm3, dword ptr [rsi + 20]
    subss   xmm3, dword ptr [rsi + 36]
    mulss   xmm3, xmm3
    addss   xmm2, xmm3
    maxss   xmm0, xmm2
    cmp     dword ptr [rsp + WR_CLIPN], 4
    jl      .Lwrf_lod_pick
    movss   xmm2, dword ptr [rsi + 32]
    subss   xmm2, dword ptr [rsi + 48]
    mulss   xmm2, xmm2
    movss   xmm3, dword ptr [rsi + 36]
    subss   xmm3, dword ptr [rsi + 52]
    mulss   xmm3, xmm3
    addss   xmm2, xmm3
    maxss   xmm0, xmm2
.Lwrf_lod_pick:
    mov     edi, 4
    ucomiss xmm0, dword ptr [rip + wr_lod_s16]
    jb      .Lwrf_lod_lt16
    xor     edi, edi
    jmp     .Lwrf_lod_set
.Lwrf_lod_lt16:
    ucomiss xmm0, dword ptr [rip + wr_lod_s8]
    jb      .Lwrf_lod_lt8
    mov     edi, 1
    jmp     .Lwrf_lod_set
.Lwrf_lod_lt8:
    ucomiss xmm0, dword ptr [rip + wr_lod_s4]
    jb      .Lwrf_lod_lt4
    mov     edi, 2
    jmp     .Lwrf_lod_set
.Lwrf_lod_lt4:
    ucomiss xmm0, dword ptr [rip + wr_lod_s2]
    jb      .Lwrf_lod_set
    mov     edi, 3
.Lwrf_lod_set:
    call    world_set_tex_lod
    # fan triangles
    # use stack at WR_QCOUNT+4 = 624? occupied drawn. use WR_FRAME-8
    mov     dword ptr [rsp + WR_FRAME - 8], 1
.Lwrf_fan:
    mov     eax, dword ptr [rsp + WR_FRAME - 8]
    mov     ecx, dword ptr [rsp + WR_CLIPN]
    dec     ecx
    cmp     eax, ecx
    jge     .Lwrf_fan_done
    # fan triangle: v0=vert[0], v1=vert[i], v2=vert[i+1] with face UVs
    mov     eax, dword ptr [rsp + WR_FRAME - 8]
    shl     rax, 4
    sub     rsp, 48
    lea     r8, [rsp + 48 + WR_VERTS]
    lea     r9, [r8 + rax]
    lea     r10, [r9 + 16]
    mov     qword ptr [rsp], r10
    mov     qword ptr [rsp + 8], 1
    lea     r10, [rsp + 48 + WR_CLIPUV]
    mov     qword ptr [rsp + 16], r10
    add     r10, rax
    mov     qword ptr [rsp + 24], r10
    add     r10, 16
    mov     qword ptr [rsp + 32], r10
    mov     edi, dword ptr [r15 + WR_T_FB]
    mov     esi, dword ptr [r15 + WR_T_W]
    mov     edx, dword ptr [r15 + WR_T_H]
    mov     rcx, qword ptr [r15 + WR_T_ZBUF]
    call    raster_triangle
    add     rsp, 48
    inc     dword ptr [rsp + WR_TRI]
    inc     dword ptr [rsp + WR_FRAME - 8]
    jmp     .Lwrf_fan
.Lwrf_fan_done:
    inc     dword ptr [rsp + WR_DRAWN]
.Lwrf_quad_next:
    inc     dword ptr [rsp + WR_QI]
    jmp     .Lwrf_quad
.Lwrf_next_sy:
    inc     dword ptr [rsp + WR_SY]
    cmp     dword ptr [rsp + WR_SY], WR_NSECTIONS
    jl      .Lwrf_sy
.Lwrf_next_chunk:
    inc     dword ptr [rsp + WR_CHUNKIDX]
    jmp     .Lwrf_chunk
.Lwrf_done:
    mov     edi, 0x00ffffff
    call    raster_set_tint
    xor     edi, edi
    call    raster_set_texture
    xor     edi, edi
    call    raster_set_sampler
    xor     edi, edi
    call    raster_set_alpha_test
    mov     edi, 1
    mov     esi, 1
    call    raster_set_uv_scale
    xor     edi, edi
    call    world_set_tex_lod
    # Slice 44: CloudRenderer FANCY 3D (bit5=0) / FAST flat mesh (bit5=1)
    # after terrain (translucent, depth test+write, official CLOUDS/FLAT_CLOUDS)
    mov     eax, dword ptr [r15 + WR_T_FLAGS]
    and     eax, 0x14
    cmp     eax, 0x14
    jne     .Lwrf_no_cloud3d
    mov     qword ptr [rsp + WR_CPARAM + 0], r14
    mov     rax, qword ptr [r15 + WR_T_FB]
    mov     qword ptr [rsp + WR_CPARAM + 8], rax
    mov     rax, qword ptr [r15 + WR_T_ZBUF]
    mov     qword ptr [rsp + WR_CPARAM + 16], rax
    mov     eax, dword ptr [r15 + WR_T_W]
    mov     dword ptr [rsp + WR_CPARAM + 24], eax
    mov     eax, dword ptr [r15 + WR_T_H]
    mov     dword ptr [rsp + WR_CPARAM + 28], eax
    mov     rax, qword ptr [r15 + WR_T_TIME]
    mov     qword ptr [rsp + WR_CPARAM + 32], rax
    mov     qword ptr [rsp + WR_CPARAM + 40], rax
    xorpd   xmm0, xmm0
    xorpd   xmm1, xmm1
    test    dword ptr [r15 + WR_T_FLAGS], 8
    jz      .Lwrf_cloud_no_wx
    movsd   xmm0, qword ptr [r15 + WR_T_RAIN]
    movsd   xmm1, qword ptr [r15 + WR_T_THUNDER]
.Lwrf_cloud_no_wx:
    movsd   qword ptr [rsp + WR_CPARAM + 48], xmm0
    movsd   qword ptr [rsp + WR_CPARAM + 56], xmm1
    mov     eax, dword ptr [r15 + WR_T_CLOUDRANGE]
    mov     dword ptr [rsp + WR_CPARAM + 64], eax
    # bit5 selects FAST flat CloudRenderer mesh (mode 1, no cull), else FANCY
    mov     eax, dword ptr [r15 + WR_T_FLAGS]
    shr     eax, 5
    and     eax, 1
    mov     dword ptr [rsp + WR_CPARAM + 68], eax
    lea     rdi, [rsp + WR_CPARAM]
    # Slice 49: Nether/End have CLOUD_COLOR alpha 0 -> no 3D clouds
    test    dword ptr [r15 + WR_T_FLAGS], WR_T_FLAG_FOG_EXT3
    jz      .Lwrf_cloud_legacy
    mov     esi, dword ptr [r15 + WR_T_DIM_ID]
    cmp     esi, 2
    ja      .Lwrf_cloud_legacy
    call    cloud3d_render_dim
    jmp     .Lwrf_no_cloud3d
.Lwrf_cloud_legacy:
    call    cloud3d_render
.Lwrf_no_cloud3d:
    # Slice 51: official 26.3 End gateway beam pass (THE_END dim 2 only),
    # after terrain + clouds and before the FogRenderer pass.  Dormant global
    # state (age=200, cd=0) draws nothing, keeping all earlier frames identical.
    test    dword ptr [r15 + WR_T_FLAGS], WR_T_FLAG_FOG_EXT3
    jz      .Lwrf_no_gateway
    cmp     dword ptr [r15 + WR_T_DIM_ID], 2
    jne     .Lwrf_no_gateway
    mov     rdi, r14
    mov     rsi, qword ptr [r15 + WR_T_FB]
    mov     rdx, qword ptr [r15 + WR_T_ZBUF]
    mov     ecx, dword ptr [r15 + WR_T_W]
    mov     r8d, dword ptr [r15 + WR_T_H]
    call    end_gateway_global_render
.Lwrf_no_gateway:
    # Slice 45: official 26.3 FogRenderer pass (flags bit6), after terrain and
    # clouds, over every pixel with depth < 1.0 (sky pixels untouched).
    test    dword ptr [r15 + WR_T_FLAGS], 64
    jz      .Lwrf_no_fog
    lea     rdi, [rip + wr_fog_params]
    xor     eax, eax
    mov     ecx, 20
    rep stosq
    lea     rsi, [rip + wr_fog_params]
    mov     rax, qword ptr [r15 + WR_T_TIME]
    mov     qword ptr [rsi + 0], rax
    test    dword ptr [r15 + WR_T_FLAGS], 8
    jz      .Lwrf_fog_nowx
    movsd   xmm0, qword ptr [r15 + WR_T_RAIN]
    movsd   qword ptr [rsi + 8], xmm0
    movsd   xmm0, qword ptr [r15 + WR_T_THUNDER]
    movsd   qword ptr [rsi + 16], xmm0
.Lwrf_fog_nowx:
    mov     eax, dword ptr [r15 + WR_T_RADIUS]
    test    eax, eax
    jg      .Lwrf_fog_rad_ok
    mov     eax, 2
.Lwrf_fog_rad_ok:
    mov     dword ptr [rsi + 64], eax
    mov     dword ptr [rsi + 68], 0
    mov     dword ptr [rsi + 72], 0
    mov     dword ptr [rsi + 76], 15
    mov     eax, dword ptr [r15 + WR_T_CLOUDRANGE]
    test    eax, eax
    jg      .Lwrf_fog_cr_ok
    mov     eax, 32
.Lwrf_fog_cr_ok:
    mov     dword ptr [rsi + 80], eax
    mov     dword ptr [rsi + 84], -64
    mov     rax, 0x4040000000000000       # 32.0 voidDarknessOnsetRange
    mov     qword ptr [rsi + 40], rax
    # Slice 47: LocalPlayer.getWaterVision() default 0.0 (only ramps while
    # the eye is in water; non-water entities use 0.0 as well).
    mov     qword ptr [rsi + 32], 0
    # Slice 46: stateful per-frame rain easing is always active
    lea     rax, [rip + wr_fog_state]
    mov     qword ptr [rsi + 96], rax
    movsd   xmm0, qword ptr [rip + wr_one_d]
    movsd   qword ptr [rsi + 104], xmm0
    test    dword ptr [r15 + WR_T_FLAGS], WR_T_FLAG_FOG_EXT
    jz      .Lwrf_fog_ext2_chk
    # extended fog fields (flags bit7): fluid/flags/boss/delta
    mov     eax, dword ptr [r15 + WR_T_FOGFLAGS]
    and     eax, 63
    mov     dword ptr [rsi + 72], eax
    cmp     dword ptr [r15 + WR_T_FOGBOSS], 0
    je      .Lwrf_fog_noboss
    or      dword ptr [rsi + 72], 64
.Lwrf_fog_noboss:
    movsd   xmm0, qword ptr [r15 + WR_T_FOGDELTA]
    xorpd   xmm1, xmm1
    ucomisd xmm0, xmm1
    jbe     .Lwrf_fog_delta_ok
    movsd   qword ptr [rsi + 104], xmm0
.Lwrf_fog_delta_ok:
    mov     eax, dword ptr [r15 + WR_T_FOGFLUID]
    and     eax, 3
    jnz     .Lwrf_fog_fluid_set
    # auto-detect fluid at camera eye block (builtin state low byte 3=water, 8=lava, 9=powder_snow)
    movsd   xmm0, qword ptr [r14 + CAM_X]
    call    mth_floor_d
    mov     dword ptr [rsp + WR_STATE], eax
    movsd   xmm0, qword ptr [r14 + 8]
    call    mth_floor_d
    mov     dword ptr [rsp + WR_FACE], eax
    movsd   xmm0, qword ptr [r14 + CAM_Z]
    call    mth_floor_d
    mov     dword ptr [rsp + WR_COLOR], eax
    mov     rdi, r12
    mov     esi, dword ptr [rsp + WR_STATE]
    mov     edx, dword ptr [rsp + WR_FACE]
    mov     ecx, dword ptr [rsp + WR_COLOR]
    call    world_get_block
    and     eax, 255
    xor     ecx, ecx
    cmp     eax, 3
    jne     .Lwrf_fog_chk_lava
    mov     ecx, 1
    jmp     .Lwrf_fog_auto_done
.Lwrf_fog_chk_lava:
    cmp     eax, 8
    jne     .Lwrf_fog_chk_powder
    mov     ecx, 2
    jmp     .Lwrf_fog_auto_done
.Lwrf_fog_chk_powder:
    cmp     eax, 9
    jne     .Lwrf_fog_auto_done
    mov     ecx, 3
.Lwrf_fog_auto_done:
    lea     rsi, [rip + wr_fog_params]
    mov     dword ptr [rsi + 68], ecx
    jmp     .Lwrf_fog_ext2_chk
.Lwrf_fog_fluid_set:
    mov     dword ptr [rsi + 68], eax
.Lwrf_fog_ext2_chk:
    test    dword ptr [r15 + WR_T_FLAGS], WR_T_FLAG_FOG_EXT2
    jz      .Lwrf_fog_ext3_chk
    lea     rsi, [rip + wr_fog_params]
    movsd   xmm0, qword ptr [r15 + WR_T_FOG_WATERVISION]
    movsd   qword ptr [rsi + 32], xmm0
    movsd   xmm0, qword ptr [r15 + WR_T_FOG_DARKEN]
    movsd   qword ptr [rsi + 24], xmm0
    movsd   xmm0, qword ptr [r15 + WR_T_FOG_VOIDRANGE]
    xorpd   xmm1, xmm1
    ucomisd xmm0, xmm1
    jbe     .Lwrf_fog_vr_default
    movsd   qword ptr [rsi + 40], xmm0
.Lwrf_fog_vr_default:
    mov     eax, dword ptr [r15 + WR_T_FOG_MINY]
    mov     dword ptr [rsi + 84], eax
    mov     eax, dword ptr [r15 + WR_T_FOG_SKYLIGHT]
    test    eax, eax
    jns     .Lwrf_fog_skl_pos
    xor     eax, eax
.Lwrf_fog_skl_pos:
    cmp     eax, 15
    jle     .Lwrf_fog_skl_ok
    mov     eax, 15
.Lwrf_fog_skl_ok:
    mov     dword ptr [rsi + 76], eax
.Lwrf_fog_ext3_chk:
    test    dword ptr [r15 + WR_T_FLAGS], WR_T_FLAG_FOG_EXT3
    jz      .Lwrf_fog_ext_done
    # Slice 48: official DimensionType profile overrides minY/skyLight and
    # supplies EnvironmentAttributes fog distances (FogParameters flags bit7).
    mov     edi, dword ptr [r15 + WR_T_DIM_ID]
    call    dimension_env_get
    test    rax, rax
    jz      .Lwrf_fog_ext_done
    mov     rdi, rax
    lea     rsi, [rip + wr_fog_params]
    call    dimension_env_apply_fog
.Lwrf_fog_ext_done:
    mov     rdi, r14
    lea     rdx, [rip + wr_fog_data]
    call    fog_setup
    test    eax, eax
    jz      .Lwrf_no_fog
    mov     rdi, r14
    mov     rsi, qword ptr [r15 + WR_T_FB]
    mov     rdx, qword ptr [r15 + WR_T_ZBUF]
    mov     ecx, dword ptr [r15 + WR_T_W]
    mov     r8d, dword ptr [r15 + WR_T_H]
    lea     r9, [rip + wr_fog_data]
    call    fog_apply
.Lwrf_no_fog:
    mov     eax, dword ptr [rsp + WR_DRAWN]
    mov     qword ptr [r15 + WR_T_QUADS], rax
    mov     ecx, dword ptr [rsp + WR_TRI]
    mov     qword ptr [r15 + WR_T_TRIS], rcx
    add     rsp, WR_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lwrf_fail:
    mov     edi, 0x00ffffff
    call    raster_set_tint
    xor     edi, edi
    call    raster_set_texture
    xor     edi, edi
    call    raster_set_sampler
    xor     edi, edi
    call    raster_set_alpha_test
    mov     edi, 1
    mov     esi, 1
    call    raster_set_uv_scale
    xor     edi, edi
    call    world_set_tex_lod
    mov     rax, -1
    add     rsp, WR_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lwrf_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
# world_render_reset_fog_state() -> eax 1
# Slice 46: clears the persistent per-level rain fog multiplier (FogState).
# ---------------------------------------------------------------------------
.global world_render_reset_fog_state
.type world_render_reset_fog_state, @function
world_render_reset_fog_state:
    lea     rax, [rip + wr_fog_state]
    mov     qword ptr [rax + 0], 0
    mov     qword ptr [rax + 8], 0
    mov     eax, 1
    ret
.size world_render_reset_fog_state, . - world_render_reset_fog_state

# ---------------------------------------------------------------------------
# world_render_sky_clouds(cam, fb, w, h) -> eax 1/0
# Draws blocky 2D value-noise clouds on the upper sky + a square sun.
# ---------------------------------------------------------------------------
.global world_render_sky_clouds
.type world_render_sky_clouds, @function
world_render_sky_clouds:
    test    rdi, rdi
    jz      .Lwrc_bad
    test    rsi, rsi
    jz      .Lwrc_bad
    test    edx, edx
    jle     .Lwrc_bad
    test    ecx, ecx
    jle     .Lwrc_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 320
    mov     r12, rdi                    # cam
    mov     r13, rsi                    # fb
    mov     r14d, edx                   # w
    mov     r15d, ecx                   # h
    # copy camera basis
    movsd   xmm0, qword ptr [r12 + 0]
    movsd   qword ptr [rsp + 0], xmm0   # camX
    movsd   xmm0, qword ptr [r12 + 8]
    movsd   qword ptr [rsp + 8], xmm0   # camY
    movsd   xmm0, qword ptr [r12 + 16]
    movsd   qword ptr [rsp + 16], xmm0  # camZ
    movsd   xmm0, qword ptr [r12 + 464]
    movsd   qword ptr [rsp + 24], xmm0
    movsd   xmm0, qword ptr [r12 + 472]
    movsd   qword ptr [rsp + 32], xmm0
    movsd   xmm0, qword ptr [r12 + 480]
    movsd   qword ptr [rsp + 40], xmm0
    movsd   xmm0, qword ptr [r12 + 488]
    movsd   qword ptr [rsp + 48], xmm0
    movsd   xmm0, qword ptr [r12 + 496]
    movsd   qword ptr [rsp + 56], xmm0
    movsd   xmm0, qword ptr [r12 + 504]
    movsd   qword ptr [rsp + 64], xmm0
    movsd   xmm0, qword ptr [r12 + 512]
    movsd   qword ptr [rsp + 72], xmm0
    movsd   xmm0, qword ptr [r12 + 520]
    movsd   qword ptr [rsp + 80], xmm0
    movsd   xmm0, qword ptr [r12 + 528]
    movsd   qword ptr [rsp + 88], xmm0
    # atan = tan35 * aspect
    movsd   xmm0, qword ptr [rip + wr_tan35]
    movsd   qword ptr [rsp + 96], xmm0
    mulsd   xmm0, qword ptr [r12 + 48]
    movsd   qword ptr [rsp + 104], xmm0
    # step = right * (2*atan / w)
    addsd   xmm0, xmm0
    cvtsi2sd xmm1, r14d
    divsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rsp + 48]
    mulsd   xmm1, xmm0
    movsd   qword ptr [rsp + 112], xmm1
    movsd   xmm1, qword ptr [rsp + 56]
    mulsd   xmm1, xmm0
    movsd   qword ptr [rsp + 120], xmm1
    movsd   xmm1, qword ptr [rsp + 64]
    mulsd   xmm1, xmm0
    movsd   qword ptr [rsp + 128], xmm1
    # cloudY = camY + 36
    movsd   xmm0, qword ptr [rsp + 8]
    addsd   xmm0, qword ptr [rip + wr_cloud_h]
    movsd   qword ptr [rsp + 136], xmm0
    # y = 0
    mov     dword ptr [rsp + 184], 0
.Lwrc_row:
    mov     eax, dword ptr [rsp + 184]
    cmp     eax, r15d
    jge     .Lwrc_sun
    # factorY = (1 - (2*y+1)/h) * tan
    cvtsi2sd xmm0, eax
    addsd   xmm0, xmm0
    addsd   xmm0, qword ptr [rip + wr_c_1]
    cvtsi2sd xmm1, r15d
    divsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rip + wr_c_1]
    subsd   xmm1, xmm0
    mulsd   xmm1, qword ptr [rsp + 96]  # * tan
    # ray = fwd + up*factorY + right * ((1/w - 1)*atan)
    movsd   xmm2, qword ptr [rsp + 24]
    movsd   xmm3, qword ptr [rsp + 72]
    mulsd   xmm3, xmm1
    addsd   xmm2, xmm3
    movsd   xmm3, qword ptr [rsp + 32]
    movsd   xmm4, qword ptr [rsp + 80]
    mulsd   xmm4, xmm1
    addsd   xmm3, xmm4
    movsd   xmm4, qword ptr [rsp + 40]
    movsd   xmm5, qword ptr [rsp + 88]
    mulsd   xmm5, xmm1
    addsd   xmm4, xmm5
    # xFactor = (1/w - 1) * atan
    movsd   xmm5, qword ptr [rip + wr_c_1]
    cvtsi2sd xmm6, r14d
    divsd   xmm5, xmm6
    subsd   xmm5, qword ptr [rip + wr_c_1]
    mulsd   xmm5, qword ptr [rsp + 104]
    # ray += right * xFactor
    movsd   xmm6, qword ptr [rsp + 48]
    mulsd   xmm6, xmm5
    addsd   xmm2, xmm6
    movsd   xmm6, qword ptr [rsp + 56]
    mulsd   xmm6, xmm5
    addsd   xmm3, xmm6
    movsd   xmm6, qword ptr [rsp + 64]
    mulsd   xmm6, xmm5
    addsd   xmm4, xmm6
    movsd   qword ptr [rsp + 144], xmm2
    movsd   qword ptr [rsp + 152], xmm3
    movsd   qword ptr [rsp + 160], xmm4
    mov     dword ptr [rsp + 188], 0
.Lwrc_col:
    mov     eax, dword ptr [rsp + 188]
    cmp     eax, r14d
    jge     .Lwrc_next_row
    # rayY > 0.0015 ?
    movsd   xmm0, qword ptr [rsp + 152]
    ucomisd xmm0, qword ptr [rip + wr_c_0015]
    jbe     .Lwrc_next_col
    # t = (cloudY - camY) / rayY = 36/rayY
    movsd   xmm1, qword ptr [rip + wr_cloud_h]
    divsd   xmm1, xmm0
    ucomisd xmm1, qword ptr [rip + wr_cloud_max]
    ja      .Lwrc_next_col
    # px = camX + rayX*t, pz = camZ + rayZ*t
    movsd   xmm2, qword ptr [rsp + 144]
    mulsd   xmm2, xmm1
    addsd   xmm2, qword ptr [rsp + 0]
    movsd   qword ptr [rsp + 168], xmm2
    movsd   xmm2, qword ptr [rsp + 160]
    mulsd   xmm2, xmm1
    addsd   xmm2, qword ptr [rsp + 16]
    movsd   qword ptr [rsp + 176], xmm2
    # grid coords gx = px/28, gz = pz/28
    movsd   xmm0, qword ptr [rsp + 168]
    mulsd   xmm0, qword ptr [rip + wr_cloud_inv28]
    movsd   xmm1, qword ptr [rsp + 176]
    mulsd   xmm1, qword ptr [rip + wr_cloud_inv28]
    # floor(gx) -> ix at [rsp+200], fx at [rsp+208]
    cvttsd2si eax, xmm0
    cvtsi2sd xmm2, eax
    ucomisd xmm0, xmm2
    jae     .Lwrc_flx_ok
    dec     eax
    subsd   xmm2, qword ptr [rip + wr_c_1]
.Lwrc_flx_ok:
    mov     dword ptr [rsp + 200], eax
    movsd   xmm3, xmm0
    subsd   xmm3, xmm2
    # smoothstep fx
    movapd  xmm4, xmm3
    mulsd   xmm4, xmm3
    movsd   xmm5, qword ptr [rip + wr_c_3]
    movapd  xmm6, xmm3
    addsd   xmm6, xmm6
    subsd   xmm5, xmm6
    mulsd   xmm4, xmm5
    movsd   qword ptr [rsp + 208], xmm4
    # floor(gz)
    cvttsd2si eax, xmm1
    cvtsi2sd xmm2, eax
    ucomisd xmm1, xmm2
    jae     .Lwrc_flz_ok
    dec     eax
    subsd   xmm2, qword ptr [rip + wr_c_1]
.Lwrc_flz_ok:
    mov     dword ptr [rsp + 204], eax
    movsd   xmm3, xmm1
    subsd   xmm3, xmm2
    movapd  xmm4, xmm3
    mulsd   xmm4, xmm3
    movsd   xmm5, qword ptr [rip + wr_c_3]
    movapd  xmm6, xmm3
    addsd   xmm6, xmm6
    subsd   xmm5, xmm6
    mulsd   xmm4, xmm5
    movsd   qword ptr [rsp + 216], xmm4   # smooth fz
    # h00..h11
    mov     edi, dword ptr [rsp + 200]
    mov     esi, dword ptr [rsp + 204]
    call    .Lwrc_hash2d
    cvtsi2sd xmm8, eax
    mov     edi, dword ptr [rsp + 200]
    inc     edi
    mov     esi, dword ptr [rsp + 204]
    call    .Lwrc_hash2d
    cvtsi2sd xmm9, eax
    mov     edi, dword ptr [rsp + 200]
    mov     esi, dword ptr [rsp + 204]
    inc     esi
    call    .Lwrc_hash2d
    cvtsi2sd xmm10, eax
    mov     edi, dword ptr [rsp + 200]
    inc     edi
    mov     esi, dword ptr [rsp + 204]
    inc     esi
    call    .Lwrc_hash2d
    cvtsi2sd xmm11, eax
    # bilinear
    movsd   xmm0, qword ptr [rsp + 208]   # fx
    movsd   xmm1, qword ptr [rsp + 216]   # fz
    movapd  xmm2, xmm9
    subsd   xmm2, xmm8
    mulsd   xmm2, xmm0
    addsd   xmm2, xmm8                     # top
    movapd  xmm3, xmm11
    subsd   xmm3, xmm10
    mulsd   xmm3, xmm0
    addsd   xmm3, xmm10                    # bot
    subsd   xmm3, xmm2
    mulsd   xmm3, xmm1
    addsd   xmm3, xmm2                     # v 0..255
    ucomisd xmm3, qword ptr [rip + wr_c_135]
    jbe     .Lwrc_next_col
    subsd   xmm3, qword ptr [rip + wr_c_135]
    mulsd   xmm3, qword ptr [rip + wr_c_5]
    ucomisd xmm3, qword ptr [rip + wr_c_200]
    jbe     .Lwrc_alpha_ok
    movsd   xmm3, qword ptr [rip + wr_c_200]
.Lwrc_alpha_ok:
    cvttsd2si r9d, xmm3                  # alpha
    # pixel index = y*w + x
    mov     eax, dword ptr [rsp + 184]
    imul    eax, r14d
    add     eax, dword ptr [rsp + 188]
    mov     r10d, eax
    mov     eax, dword ptr [r13 + r10*4]
    mov     ecx, eax
    shr     ecx, 16
    and     ecx, 255                     # r
    mov     edx, eax
    shr     edx, 8
    and     edx, 255                     # g
    and     eax, 255                     # b
    # r = r + ((245 - r) * alpha >> 8)
    mov     r8d, 245
    sub     r8d, ecx
    imul    r8d, r9d
    sar     r8d, 8
    add     ecx, r8d
    mov     r8d, 249
    sub     r8d, edx
    imul    r8d, r9d
    sar     r8d, 8
    add     edx, r8d
    mov     r8d, 252
    sub     r8d, eax
    imul    r8d, r9d
    sar     r8d, 8
    add     eax, r8d
    shl     ecx, 16
    shl     edx, 8
    or      ecx, edx
    or      ecx, eax
    mov     dword ptr [r13 + r10*4], ecx
.Lwrc_next_col:
    movsd   xmm0, qword ptr [rsp + 144]
    addsd   xmm0, qword ptr [rsp + 112]
    movsd   qword ptr [rsp + 144], xmm0
    movsd   xmm0, qword ptr [rsp + 152]
    addsd   xmm0, qword ptr [rsp + 120]
    movsd   qword ptr [rsp + 152], xmm0
    movsd   xmm0, qword ptr [rsp + 160]
    addsd   xmm0, qword ptr [rsp + 128]
    movsd   qword ptr [rsp + 160], xmm0
    inc     dword ptr [rsp + 188]
    jmp     .Lwrc_col
.Lwrc_next_row:
    inc     dword ptr [rsp + 184]
    jmp     .Lwrc_row
.Lwrc_sun:
    # project fixed sun direction onto camera basis
    movsd   xmm0, qword ptr [rsp + 48]
    mulsd   xmm0, qword ptr [rip + wr_sun_x]
    movsd   xmm1, qword ptr [rsp + 56]
    mulsd   xmm1, qword ptr [rip + wr_sun_y]
    addsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rsp + 64]
    mulsd   xmm1, qword ptr [rip + wr_sun_z]
    addsd   xmm0, xmm1                   # dotR
    movsd   xmm1, qword ptr [rsp + 72]
    mulsd   xmm1, qword ptr [rip + wr_sun_x]
    movsd   xmm2, qword ptr [rsp + 80]
    mulsd   xmm2, qword ptr [rip + wr_sun_y]
    addsd   xmm1, xmm2
    movsd   xmm2, qword ptr [rsp + 88]
    mulsd   xmm2, qword ptr [rip + wr_sun_z]
    addsd   xmm1, xmm2                   # dotU
    movsd   xmm2, qword ptr [rsp + 24]
    mulsd   xmm2, qword ptr [rip + wr_sun_x]
    movsd   xmm3, qword ptr [rsp + 32]
    mulsd   xmm3, qword ptr [rip + wr_sun_y]
    addsd   xmm2, xmm3
    movsd   xmm3, qword ptr [rsp + 40]
    mulsd   xmm3, qword ptr [rip + wr_sun_z]
    addsd   xmm2, xmm3                   # dotF
    ucomisd xmm2, qword ptr [rip + wr_eps]
    jbe     .Lwrc_done
    divsd   xmm0, xmm2                   # ndcX raw / atan
    divsd   xmm0, qword ptr [rsp + 104]
    divsd   xmm1, xmm2
    divsd   xmm1, qword ptr [rsp + 96]
    addsd   xmm0, qword ptr [rip + wr_c_1]
    mulsd   xmm0, qword ptr [rip + wr_half_w]
    cvtsi2sd xmm4, r14d
    mulsd   xmm0, xmm4
    movsd   xmm4, qword ptr [rip + wr_c_1]
    subsd   xmm4, xmm1
    mulsd   xmm4, qword ptr [rip + wr_half_w]
    cvtsi2sd xmm5, r15d
    mulsd   xmm4, xmm5
    cvttsd2si ebx, xmm0                  # sx
    cvttsd2si r11d, xmm4                 # sy
    # sun glow 46x46, core 28x28, hot center 14x14
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    lea     ecx, [rbx - 23]
    lea     r8d, [r11 - 23]
    lea     r9d, [rbx + 23]
    sub     rsp, 16
    lea     eax, [r11 + 23]
    mov     dword ptr [rsp], eax
    mov     dword ptr [rsp + 8], 0xfff2c8
    call    raster_fill_rect
    add     rsp, 16
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    lea     ecx, [rbx - 14]
    lea     r8d, [r11 - 14]
    lea     r9d, [rbx + 14]
    sub     rsp, 16
    lea     eax, [r11 + 14]
    mov     dword ptr [rsp], eax
    mov     dword ptr [rsp + 8], 0xffffdc
    call    raster_fill_rect
    add     rsp, 16
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    lea     ecx, [rbx - 7]
    lea     r8d, [r11 - 7]
    lea     r9d, [rbx + 7]
    sub     rsp, 16
    lea     eax, [r11 + 7]
    mov     dword ptr [rsp], eax
    mov     dword ptr [rsp + 8], 0xffffff
    call    raster_fill_rect
    add     rsp, 16
.Lwrc_done:
    mov     eax, 1
    add     rsp, 320
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lwrc_bad:
    xor     eax, eax
    ret

# hash2d(edi=ix, esi=iz) -> eax 0..255 (clobbers eax/ecx/edx only)
.Lwrc_hash2d:
    mov     eax, edi
    imul    eax, eax, 374761393
    mov     ecx, esi
    imul    ecx, ecx, 668265263
    add     eax, ecx
    xor     eax, 0x5bd1e995
    mov     ecx, eax
    shr     ecx, 13
    xor     eax, ecx
    imul    eax, eax, 1274126177
    mov     ecx, eax
    shr     ecx, 16
    xor     eax, ecx
    and     eax, 255
    ret

.section .note.GNU-stack,"",@progbits
