.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 44 - official 26.3 CloudRenderer FANCY/FAST 3D cloud mesh + software
# rasterizer (12x4x12 block cells, 256x256 clouds.png, 192.33 base height,
# 0.030000001 blocks/tick drift, 6 face shades, spherical cloud fog, alpha
# blend after terrain with depth test).
#
# API:
#   cloud3d_floor(xmm0=x) -> rax=floor(x)
#   cloud3d_cell(edi=cellX, esi=cellZ) -> eax 0/1 (official alpha>=10 mask)
#   cloud_mesh_build(rdi=faces, esi=maxFaces, edx=centerCellX, ecx=centerCellZ,
#                    r8d=radiusCells, r9d=relativePos 0=ABOVE 1=INSIDE 2=BELOW,
#                    [rsp+8]=extrude 0/1) -> eax faceCount / -1
#       Face record 8 bytes: int16 relX, int16 relZ, u32 dirAndFlags
#       dir 0=DOWN 1=UP 2=NORTH 3=SOUTH 4=WEST 5=EAST; bit4 inside, bit5 top.
#   cloud3d_prepare(rdi=out, rsi=cam, rdx=gameTime, ecx=rangeChunks 2..128)
#                    -> eax 1/0
#       out (56 bytes): +0 cellX, +4 cellZ, +8 radiusCells, +12 relativePos,
#       +16 xInCell, +24 zInCell, +32 bottomY, +40 camY, +48 fogEnd
#   cloud3d_render(rdi=params) -> eax faces rendered / 0 / -1
#       params (72 bytes):
#         +0 qword cam, +8 qword fb, +16 qword zbuf,
#         +24 dword w, +28 dword h,
#         +32 qword dayTime, +40 qword gameTime,
#         +48 double rainRaw, +56 double thunderRaw,
#         +64 dword rangeChunks, +68 dword mode (0 FANCY, 1 FAST)
#
# Uses camera CAM_VP (+336) and CAM_X/Y/Z (+0/+8/+16) from camera.asm.
# Renders after opaque terrain, alpha-blended, with depth test and depth write
# (official CLOUDS pipeline: DepthStencilState.DEFAULT, writeDepth=true, cull on).
# NDC depth z/w is remapped to [0,1] (0.5*z/w+0.5) to match the scene zbuffer
# convention used by world_render.asm / rasterizer.asm.
# ---------------------------------------------------------------------------

.equ CP_CAM, 0
.equ CP_FB, 8
.equ CP_ZBUF, 16
.equ CP_W, 24
.equ CP_H, 28
.equ CP_DAYTIME, 32
.equ CP_GAMETIME, 40
.equ CP_RAIN, 48
.equ CP_THUNDER, 56
.equ CP_RANGE, 64
.equ CP_MODE, 68

.equ CPREP_CENTERX, 0
.equ CPREP_CENTERZ, 4
.equ CPREP_RADIUS, 8
.equ CPREP_RELPOS, 12
.equ CPREP_XINCELL, 16
.equ CPREP_ZINCELL, 24
.equ CPREP_BOTTOMY, 32
.equ CPREP_CAMY, 40
.equ CPREP_FOGEND, 48

.equ RC_FB, 0
.equ RC_ZBUF, 8
.equ RC_W, 16
.equ RC_H, 20
.equ RC_FOGEND, 24
.equ RC_ALPHA, 32
.equ RC_CULL, 40      # 1 = FANCY back-face cull (CLOUDS pipeline), 0 = no cull (FLAT_CLOUDS)

.equ CR_PREP, 0
.equ CR_CTX, 64
.equ CR_VERT, 112
.equ CR_DIST, 208
.equ CR_CLIPIN, 240
.equ CR_CLIPOUT, 368
.equ CR_DISTOUT, 624
.equ CR_SCREEN, 688
.equ CR_PARAM, 1008
.equ CR_FACECOUNT, 1016
.equ CR_FACECOL, 1020
.equ CR_CLIPN, 1024
.equ CR_CLOUDCOL, 1028
.equ CR_RELX, 1032
.equ CR_RELZ, 1036
.equ CR_DIRFLAGS, 1040
.equ CR_DIR, 1044
.equ CR_INSIDE, 1048
.equ CR_USETOP, 1052
.equ CR_BASEX, 1056
.equ CR_BASEY, 1064
.equ CR_BASEZ, 1072
.equ CR_VERTIDX, 1080
.equ CR_K, 1084
.equ CR_FRAME, 1088

.equ RT_X0, 0
.equ RT_Y0, 8
.equ RT_Z0, 16
.equ RT_D0, 24
.equ RT_IW0, 32
.equ RT_X1, 40
.equ RT_Y1, 48
.equ RT_Z1, 56
.equ RT_D1, 64
.equ RT_IW1, 72
.equ RT_X2, 80
.equ RT_Y2, 88
.equ RT_Z2, 96
.equ RT_D2, 104
.equ RT_IW2, 112
.equ RT_AREA, 120
.equ RT_INVA, 128
.equ RT_BX0, 136
.equ RT_BX1, 140
.equ RT_BY0, 144
.equ RT_BY1, 148
.equ RT_W0, 152
.equ RT_W1, 160
.equ RT_W2, 168
.equ RT_DX0, 176
.equ RT_DX1, 184
.equ RT_DX2, 192
.equ RT_DY0, 200
.equ RT_DY1, 208
.equ RT_DY2, 216
.equ RT_Y, 224
.equ RT_COLOR, 228
.equ RT_ZVAL, 232
.equ RT_FRAME, 240

.section .rodata
.align 16
c3d_abs_mask:
    .quad 0x7fffffffffffffff
    .quad 0x7fffffffffffffff
c3d_sign_mask:
    .quad 0x8000000000000000
    .quad 0x8000000000000000
.align 8
c3d_zero:      .double 0.0
c3d_one:       .double 1.0
c3d_half:      .double 0.5
c3d_four:      .double 4.0
c3d_cell:      .double 12.0
c3d_bottom:    .double 192.33
c3d_texblocks: .double 3072.0
c3d_cloudz:    .double 3.96
c3d_drift:     .double 0.030000001
c3d_eps:       .double 0.000000000001
.align 8
c3d_shades:
    .double 0.7, 1.0, 0.8, 0.8, 0.9, 0.9
# Official clouds.vsh vertex() table: 6 directions * 4 vertices * (x,y,z).
.align 8
c3d_face_verts:
    # DOWN 0
    .double 1.0, 0.0, 0.0,  1.0, 0.0, 1.0,  0.0, 0.0, 1.0,  0.0, 0.0, 0.0
    # UP 1
    .double 0.0, 1.0, 0.0,  0.0, 1.0, 1.0,  1.0, 1.0, 1.0,  1.0, 1.0, 0.0
    # NORTH 2
    .double 0.0, 0.0, 0.0,  0.0, 1.0, 0.0,  1.0, 1.0, 0.0,  1.0, 0.0, 0.0
    # SOUTH 3
    .double 1.0, 0.0, 1.0,  1.0, 1.0, 1.0,  0.0, 1.0, 1.0,  0.0, 0.0, 1.0
    # WEST 4
    .double 0.0, 0.0, 1.0,  0.0, 1.0, 1.0,  0.0, 1.0, 0.0,  0.0, 0.0, 0.0
    # EAST 5
    .double 1.0, 0.0, 0.0,  1.0, 1.0, 0.0,  1.0, 1.0, 1.0,  1.0, 0.0, 1.0

.section .bss
.align 16
c3d_faces:
    .skip 131072 * 8

.section .text

# ---------------------------------------------------------------------------
# cloud3d_floor(xmm0=x) -> rax=floor(x)
# ---------------------------------------------------------------------------
.global cloud3d_floor
.type cloud3d_floor, @function
cloud3d_floor:
    cvttsd2si rax, xmm0
    cvtsi2sd xmm1, rax
    ucomisd xmm0, xmm1
    jae     .Lcf_ok
    dec     rax
.Lcf_ok:
    ret
.size cloud3d_floor, . - cloud3d_floor

# ---------------------------------------------------------------------------
# cloud3d_cell(edi=cellX, esi=cellZ) -> eax 0/1
# Official CloudRenderer.isCellEmpty: alpha >= 10 is occupied.
# ---------------------------------------------------------------------------
.global cloud3d_cell
.type cloud3d_cell, @function
cloud3d_cell:
    and     edi, 255
    and     esi, 255
    mov     eax, esi
    shl     eax, 5
    mov     ecx, edi
    shr     ecx, 3
    add     eax, ecx
    lea     rdx, [rip + vs_cloud_mask]
    movzx   eax, byte ptr [rdx + rax]
    mov     ecx, edi
    and     ecx, 7
    shr     eax, cl
    and     eax, 1
    ret
.size cloud3d_cell, . - cloud3d_cell

# ---------------------------------------------------------------------------
# c3d_emit_face(rdi=out, esi=count, edx=max, ecx=relX, r8d=relZ, r9d=flags)
#   -> eax=new count or -1, rdx=new out pointer
# ---------------------------------------------------------------------------
.type c3d_emit_face, @function
c3d_emit_face:
    cmp     esi, edx
    jge     .Lcef_overflow
    mov     word ptr [rdi], cx
    mov     word ptr [rdi + 2], r8w
    mov     dword ptr [rdi + 4], r9d
    lea     rdx, [rdi + 8]
    lea     eax, [esi + 1]
    ret
.Lcef_overflow:
    mov     eax, -1
    xor     edx, edx
    ret
.size c3d_emit_face, . - c3d_emit_face

.macro C3D_EMIT flags
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, dword ptr [rsp + CM_RELX]
    mov     r8d, dword ptr [rsp + CM_Z]
    mov     r9d, \flags
    call    c3d_emit_face
    test    eax, eax
    js      .Lcmb_overflow
    mov     r12d, eax
    mov     rbx, rdx
.endm

.equ CM_EXTRUDE, 0
.equ CM_RADIUS, 4
.equ CM_RELPOS, 8
.equ CM_RING, 12
.equ CM_MAXRING, 16
.equ CM_RELX, 20
.equ CM_AZ, 24
.equ CM_Z, 28
.equ CM_ZNEXT, 32
.equ CM_HASNEXT, 36

# ---------------------------------------------------------------------------
# cloud_mesh_build(rdi=faces, esi=maxFaces, edx=centerCellX, ecx=centerCellZ,
#                  r8d=radiusCells, r9d=relativePos, [rsp+8]=extrude) -> eax
# Official CloudRenderer.buildMesh ring order + buildExtrudedCell/buildFlatCell.
# ---------------------------------------------------------------------------
.global cloud_mesh_build
.type cloud_mesh_build, @function
cloud_mesh_build:
    mov     eax, dword ptr [rsp + 8]
    test    rdi, rdi
    jz      .Lcmb_bad_direct
    test    esi, esi
    jle     .Lcmb_bad_direct
    test    r8d, r8d
    js      .Lcmb_bad_direct
    cmp     r8d, 512
    jg      .Lcmb_bad_direct
    cmp     r9d, 2
    ja      .Lcmb_bad_direct
    cmp     eax, 1
    ja      .Lcmb_bad_direct
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 56
    mov     rbx, rdi                    # current out ptr
    mov     r13d, esi                   # max faces
    xor     r12d, r12d                  # count
    mov     r14d, edx                   # centerCellX
    mov     r15d, ecx                   # centerCellZ
    mov     dword ptr [rsp + CM_EXTRUDE], eax
    mov     dword ptr [rsp + CM_RADIUS], r8d
    mov     dword ptr [rsp + CM_RELPOS], r9d
    mov     dword ptr [rsp + CM_RING], 0
    mov     eax, r8d
    add     eax, eax
    mov     dword ptr [rsp + CM_MAXRING], eax
.Lcmb_ring:
    mov     eax, dword ptr [rsp + CM_RING]
    cmp     eax, dword ptr [rsp + CM_MAXRING]
    jg      .Lcmb_done
    neg     eax
    mov     dword ptr [rsp + CM_RELX], eax
.Lcmb_x:
    mov     eax, dword ptr [rsp + CM_RELX]
    cmp     eax, dword ptr [rsp + CM_RING]
    jg      .Lcmb_ring_next
    mov     ecx, eax
    cdq
    xor     ecx, edx
    sub     ecx, edx                    # |relX|
    mov     edx, dword ptr [rsp + CM_RING]
    sub     edx, ecx                    # az = ring - |relX|
    cmp     edx, dword ptr [rsp + CM_RADIUS]
    jg      .Lcmb_x_next
    test    edx, edx
    js      .Lcmb_x_next
    mov     r10d, eax
    imul    r10d, eax
    mov     r11d, edx
    imul    r11d, edx
    add     r10d, r11d
    mov     ecx, dword ptr [rsp + CM_RADIUS]
    imul    ecx, ecx
    cmp     r10d, ecx
    jg      .Lcmb_x_next
    mov     dword ptr [rsp + CM_AZ], edx
    test    edx, edx
    jz      .Lcmb_one_z
    mov     ecx, edx
    neg     ecx
    mov     dword ptr [rsp + CM_Z], ecx
    mov     dword ptr [rsp + CM_ZNEXT], edx
    mov     dword ptr [rsp + CM_HASNEXT], 1
    jmp     .Lcmb_cell
.Lcmb_one_z:
    mov     dword ptr [rsp + CM_Z], 0
    mov     dword ptr [rsp + CM_HASNEXT], 0
.Lcmb_cell:
    mov     edi, dword ptr [rsp + CM_RELX]
    add     edi, r14d
    mov     esi, dword ptr [rsp + CM_Z]
    add     esi, r15d
    call    cloud3d_cell
    test    eax, eax
    jz      .Lcmb_cell_next
    cmp     dword ptr [rsp + CM_EXTRUDE], 0
    jne     .Lcmb_extruded
    C3D_EMIT 32                         # flat: DOWN | FLAG_USE_TOP_COLOR
    jmp     .Lcmb_cell_next
.Lcmb_extruded:
    cmp     dword ptr [rsp + CM_RELPOS], 2
    je      .Lcmb_no_up
    C3D_EMIT 1                          # UP
.Lcmb_no_up:
    cmp     dword ptr [rsp + CM_RELPOS], 0
    je      .Lcmb_no_down
    C3D_EMIT 0                          # DOWN
.Lcmb_no_down:
    cmp     dword ptr [rsp + CM_Z], 0
    jle     .Lcmb_no_north
    mov     edi, dword ptr [rsp + CM_RELX]
    add     edi, r14d
    mov     esi, dword ptr [rsp + CM_Z]
    add     esi, r15d
    dec     esi
    call    cloud3d_cell
    test    eax, eax
    jnz     .Lcmb_no_north
    C3D_EMIT 2                          # NORTH
.Lcmb_no_north:
    cmp     dword ptr [rsp + CM_Z], 0
    jge     .Lcmb_no_south
    mov     edi, dword ptr [rsp + CM_RELX]
    add     edi, r14d
    mov     esi, dword ptr [rsp + CM_Z]
    add     esi, r15d
    inc     esi
    call    cloud3d_cell
    test    eax, eax
    jnz     .Lcmb_no_south
    C3D_EMIT 3                          # SOUTH
.Lcmb_no_south:
    cmp     dword ptr [rsp + CM_RELX], 0
    jle     .Lcmb_no_west
    mov     edi, dword ptr [rsp + CM_RELX]
    add     edi, r14d
    dec     edi
    mov     esi, dword ptr [rsp + CM_Z]
    add     esi, r15d
    call    cloud3d_cell
    test    eax, eax
    jnz     .Lcmb_no_west
    C3D_EMIT 4                          # WEST
.Lcmb_no_west:
    cmp     dword ptr [rsp + CM_RELX], 0
    jge     .Lcmb_no_east
    mov     edi, dword ptr [rsp + CM_RELX]
    add     edi, r14d
    inc     edi
    mov     esi, dword ptr [rsp + CM_Z]
    add     esi, r15d
    call    cloud3d_cell
    test    eax, eax
    jnz     .Lcmb_no_east
    C3D_EMIT 5                          # EAST
.Lcmb_no_east:
    mov     eax, dword ptr [rsp + CM_RELX]
    mov     ecx, eax
    cdq
    xor     ecx, edx
    sub     ecx, edx
    cmp     ecx, 1
    jg      .Lcmb_cell_next
    mov     eax, dword ptr [rsp + CM_Z]
    mov     ecx, eax
    cdq
    xor     ecx, edx
    sub     ecx, edx
    cmp     ecx, 1
    jg      .Lcmb_cell_next
    C3D_EMIT 16
    C3D_EMIT 17
    C3D_EMIT 18
    C3D_EMIT 19
    C3D_EMIT 20
    C3D_EMIT 21
.Lcmb_cell_next:
    cmp     dword ptr [rsp + CM_HASNEXT], 0
    je      .Lcmb_x_next
    mov     dword ptr [rsp + CM_HASNEXT], 0
    mov     eax, dword ptr [rsp + CM_ZNEXT]
    mov     dword ptr [rsp + CM_Z], eax
    jmp     .Lcmb_cell
.Lcmb_x_next:
    inc     dword ptr [rsp + CM_RELX]
    jmp     .Lcmb_x
.Lcmb_ring_next:
    inc     dword ptr [rsp + CM_RING]
    jmp     .Lcmb_ring
.Lcmb_done:
    mov     eax, r12d
    jmp     .Lcmb_ret
.Lcmb_overflow:
    mov     eax, -1
.Lcmb_ret:
    add     rsp, 56
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lcmb_bad_direct:
    mov     eax, -1
    ret
.size cloud_mesh_build, . - cloud_mesh_build

# ---------------------------------------------------------------------------
# cloud3d_prepare(rdi=out, rsi=cam, rdx=gameTime, ecx=rangeChunks) -> eax 1/0
# CloudRenderer.prepare + RelativeCameraPos classification.
# ---------------------------------------------------------------------------
.global cloud3d_prepare
.type cloud3d_prepare, @function
cloud3d_prepare:
    test    rdi, rdi
    jz      .Lcp_bad
    test    rsi, rsi
    jz      .Lcp_bad
    cmp     ecx, 2
    jb      .Lcp_bad
    cmp     ecx, 128
    ja      .Lcp_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 48
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    mov     r14d, ecx
    mov     rax, r13
    cqo
    mov     rcx, 102400
    idiv    rcx
    test    rdx, rdx
    jns     .Lcp_off_ok
    add     rdx, rcx
.Lcp_off_ok:
    cvtsi2sd xmm0, rdx
    mulsd   xmm0, qword ptr [rip + c3d_drift]
    addsd   xmm0, qword ptr [r12]
    movsd   qword ptr [rsp], xmm0
    movsd   xmm0, qword ptr [r12 + 16]
    addsd   xmm0, qword ptr [rip + c3d_cloudz]
    movsd   qword ptr [rsp + 8], xmm0
    # wrap cloudX into [0, 3072)
    movsd   xmm0, qword ptr [rsp]
    divsd   xmm0, qword ptr [rip + c3d_texblocks]
    call    cloud3d_floor
    cvtsi2sd xmm0, rax
    mulsd   xmm0, qword ptr [rip + c3d_texblocks]
    movsd   xmm1, qword ptr [rsp]
    subsd   xmm1, xmm0
    movsd   qword ptr [rsp], xmm1
    # wrap cloudZ
    movsd   xmm0, qword ptr [rsp + 8]
    divsd   xmm0, qword ptr [rip + c3d_texblocks]
    call    cloud3d_floor
    cvtsi2sd xmm0, rax
    mulsd   xmm0, qword ptr [rip + c3d_texblocks]
    movsd   xmm1, qword ptr [rsp + 8]
    subsd   xmm1, xmm0
    movsd   qword ptr [rsp + 8], xmm1
    # cellX / xInCell
    movsd   xmm0, qword ptr [rsp]
    divsd   xmm0, qword ptr [rip + c3d_cell]
    call    cloud3d_floor
    mov     dword ptr [rsp + 32], eax
    cvtsi2sd xmm0, rax
    mulsd   xmm0, qword ptr [rip + c3d_cell]
    movsd   xmm1, qword ptr [rsp]
    subsd   xmm1, xmm0
    movsd   qword ptr [rsp + 16], xmm1
    # cellZ / zInCell
    movsd   xmm0, qword ptr [rsp + 8]
    divsd   xmm0, qword ptr [rip + c3d_cell]
    call    cloud3d_floor
    mov     dword ptr [rsp + 36], eax
    cvtsi2sd xmm0, rax
    mulsd   xmm0, qword ptr [rip + c3d_cell]
    movsd   xmm1, qword ptr [rsp + 8]
    subsd   xmm1, xmm0
    movsd   qword ptr [rsp + 24], xmm1
    # relative camera position
    movsd   xmm0, qword ptr [rip + c3d_bottom]
    subsd   xmm0, qword ptr [r12 + 8]
    movapd  xmm1, xmm0
    addsd   xmm1, qword ptr [rip + c3d_four]
    xor     eax, eax
    ucomisd xmm1, qword ptr [rip + c3d_zero]
    jb      .Lcp_rel_done
    mov     eax, 2
    ucomisd xmm0, qword ptr [rip + c3d_zero]
    ja      .Lcp_rel_done
    mov     eax, 1
.Lcp_rel_done:
    mov     dword ptr [rsp + 40], eax
    # radiusCells = ceil(range*16/12) = (range*16 + 11) / 12
    mov     eax, r14d
    shl     eax, 4
    add     eax, 11
    xor     edx, edx
    mov     ecx, 12
    div     ecx
    mov     dword ptr [rsp + 44], eax
    mov     eax, dword ptr [rsp + 32]
    mov     dword ptr [rbx + CPREP_CENTERX], eax
    mov     eax, dword ptr [rsp + 36]
    mov     dword ptr [rbx + CPREP_CENTERZ], eax
    mov     eax, dword ptr [rsp + 44]
    mov     dword ptr [rbx + CPREP_RADIUS], eax
    mov     eax, dword ptr [rsp + 40]
    mov     dword ptr [rbx + CPREP_RELPOS], eax
    mov     rax, qword ptr [rsp + 16]
    mov     qword ptr [rbx + CPREP_XINCELL], rax
    mov     rax, qword ptr [rsp + 24]
    mov     qword ptr [rbx + CPREP_ZINCELL], rax
    movsd   xmm0, qword ptr [rip + c3d_bottom]
    movsd   qword ptr [rbx + CPREP_BOTTOMY], xmm0
    movsd   xmm0, qword ptr [r12 + 8]
    movsd   qword ptr [rbx + CPREP_CAMY], xmm0
    mov     eax, r14d
    shl     eax, 4
    cmp     eax, 2048
    jle     .Lcp_fog_ok
    mov     eax, 2048
.Lcp_fog_ok:
    cvtsi2sd xmm0, eax
    movsd   qword ptr [rbx + CPREP_FOGEND], xmm0
    mov     eax, 1
.Lcp_ret:
    add     rsp, 48
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lcp_bad:
    xor     eax, eax
    ret
.size cloud3d_prepare, . - cloud3d_prepare

# ---------------------------------------------------------------------------
# c3d_clip_near(rdi=in4*, esi=count, rdx=out6*, rcx=distIn, r8=distOut)
#   -> eax out count.  Clips homogeneous clip-space polygon (4 doubles each)
#   against z + w >= 0 while linearly interpolating the distance attribute.
# ---------------------------------------------------------------------------
.type c3d_clip_near, @function
c3d_clip_near:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    mov     r12, rdi                    # in
    mov     r13, rdx                    # out cursor
    mov     r14d, esi                   # in count
    mov     rbp, rcx                    # dist in
    mov     qword ptr [rsp], r8         # dist out
    xor     r15d, r15d                  # out count
    xor     ebx, ebx                    # i
.Lcn_loop:
    mov     eax, ebx
    dec     eax
    jns     .Lcn_prev_ok
    add     eax, r14d
.Lcn_prev_ok:
    mov     dword ptr [rsp + 8], eax    # prev index
    mov     rcx, rax
    shl     rcx, 5
    lea     rsi, [r12 + rcx]            # S ptr
    mov     rdx, rbx
    shl     rdx, 5
    lea     rdi, [r12 + rdx]            # E ptr
    movsd   xmm5, qword ptr [rsi + 16]
    addsd   xmm5, qword ptr [rsi + 24]  # ds
    movsd   xmm6, qword ptr [rdi + 16]
    addsd   xmm6, qword ptr [rdi + 24]  # de
    xor     r8d, r8d
    ucomisd xmm5, qword ptr [rip + c3d_zero]
    setae   r8b
    xor     r9d, r9d
    ucomisd xmm6, qword ptr [rip + c3d_zero]
    setae   r9b
    test    r9d, r9d
    jz      .Lcn_e_out
    test    r8d, r8d
    jnz     .Lcn_copy_e
    # E inside, S outside: emit intersection
    movapd  xmm7, xmm5
    subsd   xmm7, xmm6
    divsd   xmm5, xmm7
    movapd  xmm0, xmm5
    movsd   xmm1, qword ptr [rsi]
    movsd   xmm2, qword ptr [rdi]
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm0
    addsd   xmm1, xmm2
    movsd   qword ptr [r13], xmm1
    movsd   xmm1, qword ptr [rsi + 8]
    movsd   xmm2, qword ptr [rdi + 8]
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm0
    addsd   xmm1, xmm2
    movsd   qword ptr [r13 + 8], xmm1
    movsd   xmm1, qword ptr [rsi + 16]
    movsd   xmm2, qword ptr [rdi + 16]
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm0
    addsd   xmm1, xmm2
    movsd   qword ptr [r13 + 16], xmm1
    movsd   xmm1, qword ptr [rsi + 24]
    movsd   xmm2, qword ptr [rdi + 24]
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm0
    addsd   xmm1, xmm2
    movsd   qword ptr [r13 + 24], xmm1
    mov     eax, dword ptr [rsp + 8]
    movsd   xmm1, qword ptr [rbp + rax*8]
    movsd   xmm2, qword ptr [rbp + rbx*8]
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm0
    addsd   xmm1, xmm2
    mov     rdx, qword ptr [rsp]
    movsd   qword ptr [rdx + r15*8], xmm1
    add     r13, 32
    inc     r15d
.Lcn_copy_e:
    mov     rax, qword ptr [rdi]
    mov     qword ptr [r13], rax
    mov     rax, qword ptr [rdi + 8]
    mov     qword ptr [r13 + 8], rax
    mov     rax, qword ptr [rdi + 16]
    mov     qword ptr [r13 + 16], rax
    mov     rax, qword ptr [rdi + 24]
    mov     qword ptr [r13 + 24], rax
    mov     rdx, qword ptr [rsp]
    movsd   xmm1, qword ptr [rbp + rbx*8]
    movsd   qword ptr [rdx + r15*8], xmm1
    add     r13, 32
    inc     r15d
    jmp     .Lcn_next
.Lcn_e_out:
    test    r8d, r8d
    jz      .Lcn_next
    movapd  xmm7, xmm5
    subsd   xmm7, xmm6
    divsd   xmm5, xmm7
    movapd  xmm0, xmm5
    movsd   xmm1, qword ptr [rsi]
    movsd   xmm2, qword ptr [rdi]
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm0
    addsd   xmm1, xmm2
    movsd   qword ptr [r13], xmm1
    movsd   xmm1, qword ptr [rsi + 8]
    movsd   xmm2, qword ptr [rdi + 8]
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm0
    addsd   xmm1, xmm2
    movsd   qword ptr [r13 + 8], xmm1
    movsd   xmm1, qword ptr [rsi + 16]
    movsd   xmm2, qword ptr [rdi + 16]
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm0
    addsd   xmm1, xmm2
    movsd   qword ptr [r13 + 16], xmm1
    movsd   xmm1, qword ptr [rsi + 24]
    movsd   xmm2, qword ptr [rdi + 24]
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm0
    addsd   xmm1, xmm2
    movsd   qword ptr [r13 + 24], xmm1
    mov     eax, dword ptr [rsp + 8]
    movsd   xmm1, qword ptr [rbp + rax*8]
    movsd   xmm2, qword ptr [rbp + rbx*8]
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm0
    addsd   xmm1, xmm2
    mov     rdx, qword ptr [rsp]
    movsd   qword ptr [rdx + r15*8], xmm1
    add     r13, 32
    inc     r15d
.Lcn_next:
    inc     ebx
    cmp     ebx, r14d
    jb      .Lcn_loop
    mov     eax, r15d
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.size c3d_clip_near, . - c3d_clip_near

# ---------------------------------------------------------------------------
# c3d_raster_tri(rdi=ctx, rsi=v0, rdx=v1, rcx=v2, r8d=colorRGB) -> eax 1/0
# Vertex layout (40 bytes): +0 sx, +8 sy, +16 zNdc, +24 dist, +32 invW.
# ctx: +0 fb, +8 zbuf, +16 w, +20 h, +24 fogEnd, +32 cloudAlpha(0..255 d).
# Tests depth against scene zbuffer (<=), blends with 8-bit alpha
# round(cloudAlpha*(1-dist/fogEnd)), never writes depth.
# ---------------------------------------------------------------------------
.type c3d_raster_tri, @function
c3d_raster_tri:
    test    rdi, rdi
    jz      .Lrk_bad_direct
    test    rsi, rsi
    jz      .Lrk_bad_direct
    test    rdx, rdx
    jz      .Lrk_bad_direct
    test    rcx, rcx
    jz      .Lrk_bad_direct
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, RT_FRAME
    mov     r12, rdi
    mov     dword ptr [rsp + RT_COLOR], r8d
    mov     rax, qword ptr [r12 + RC_FB]
    mov     rbp, rax
    mov     rax, qword ptr [r12 + RC_ZBUF]
    mov     r15, rax
    # load vertices
    movsd   xmm0, qword ptr [rsi]
    movsd   qword ptr [rsp + RT_X0], xmm0
    movsd   xmm0, qword ptr [rsi + 8]
    movsd   qword ptr [rsp + RT_Y0], xmm0
    movsd   xmm0, qword ptr [rsi + 16]
    movsd   qword ptr [rsp + RT_Z0], xmm0
    movsd   xmm0, qword ptr [rsi + 24]
    movsd   qword ptr [rsp + RT_D0], xmm0
    movsd   xmm0, qword ptr [rsi + 32]
    movsd   qword ptr [rsp + RT_IW0], xmm0
    movsd   xmm0, qword ptr [rdx]
    movsd   qword ptr [rsp + RT_X1], xmm0
    movsd   xmm0, qword ptr [rdx + 8]
    movsd   qword ptr [rsp + RT_Y1], xmm0
    movsd   xmm0, qword ptr [rdx + 16]
    movsd   qword ptr [rsp + RT_Z1], xmm0
    movsd   xmm0, qword ptr [rdx + 24]
    movsd   qword ptr [rsp + RT_D1], xmm0
    movsd   xmm0, qword ptr [rdx + 32]
    movsd   qword ptr [rsp + RT_IW1], xmm0
    movsd   xmm0, qword ptr [rcx]
    movsd   qword ptr [rsp + RT_X2], xmm0
    movsd   xmm0, qword ptr [rcx + 8]
    movsd   qword ptr [rsp + RT_Y2], xmm0
    movsd   xmm0, qword ptr [rcx + 16]
    movsd   qword ptr [rsp + RT_Z2], xmm0
    movsd   xmm0, qword ptr [rcx + 24]
    movsd   qword ptr [rsp + RT_D2], xmm0
    movsd   xmm0, qword ptr [rcx + 32]
    movsd   qword ptr [rsp + RT_IW2], xmm0
    # early fade: all vertices at or beyond fog end
    movsd   xmm7, qword ptr [r12 + RC_FOGEND]
    movsd   xmm0, qword ptr [rsp + RT_D0]
    ucomisd xmm0, xmm7
    jb      .Lrk_visible
    movsd   xmm0, qword ptr [rsp + RT_D1]
    ucomisd xmm0, xmm7
    jb      .Lrk_visible
    movsd   xmm0, qword ptr [rsp + RT_D2]
    ucomisd xmm0, xmm7
    jb      .Lrk_visible
    xor     eax, eax
    jmp     .Lrk_ret
.Lrk_visible:
    # area = (x1-x0)*(y2-y0) - (y1-y0)*(x2-x0)
    movsd   xmm0, qword ptr [rsp + RT_X1]
    subsd   xmm0, qword ptr [rsp + RT_X0]
    movsd   xmm1, qword ptr [rsp + RT_Y2]
    subsd   xmm1, qword ptr [rsp + RT_Y0]
    mulsd   xmm0, xmm1
    movsd   xmm2, qword ptr [rsp + RT_Y1]
    subsd   xmm2, qword ptr [rsp + RT_Y0]
    movsd   xmm3, qword ptr [rsp + RT_X2]
    subsd   xmm3, qword ptr [rsp + RT_X0]
    mulsd   xmm2, xmm3
    subsd   xmm0, xmm2
    movapd  xmm4, xmm0
    andpd   xmm4, xmmword ptr [rip + c3d_abs_mask]
    ucomisd xmm4, qword ptr [rip + c3d_eps]
    jb      .Lrk_zero
    # Back-face culling convention: official pipeline culls back faces; with
    # OpenGL-style NDC (y up) front faces are CCW in NDC.  Our screen y is
    # flipped (down), so front faces have NEGATIVE screen area.  Cull keeps
    # only negative-area triangles and flips them for the rasterizer.
    cmp     dword ptr [r12 + RC_CULL], 0
    je      .Lrk_orient
    ucomisd xmm0, qword ptr [rip + c3d_zero]
    jae     .Lrk_zero
    jmp     .Lrk_flip
.Lrk_orient:
    ucomisd xmm0, qword ptr [rip + c3d_zero]
    jae     .Lrk_ccw
.Lrk_flip:
    xorpd   xmm0, xmmword ptr [rip + c3d_sign_mask]
    # swap v1/v2 attributes
    movsd   xmm1, qword ptr [rsp + RT_X1]
    movsd   xmm2, qword ptr [rsp + RT_X2]
    movsd   qword ptr [rsp + RT_X1], xmm2
    movsd   qword ptr [rsp + RT_X2], xmm1
    movsd   xmm1, qword ptr [rsp + RT_Y1]
    movsd   xmm2, qword ptr [rsp + RT_Y2]
    movsd   qword ptr [rsp + RT_Y1], xmm2
    movsd   qword ptr [rsp + RT_Y2], xmm1
    movsd   xmm1, qword ptr [rsp + RT_Z1]
    movsd   xmm2, qword ptr [rsp + RT_Z2]
    movsd   qword ptr [rsp + RT_Z1], xmm2
    movsd   qword ptr [rsp + RT_Z2], xmm1
    movsd   xmm1, qword ptr [rsp + RT_D1]
    movsd   xmm2, qword ptr [rsp + RT_D2]
    movsd   qword ptr [rsp + RT_D1], xmm2
    movsd   qword ptr [rsp + RT_D2], xmm1
    movsd   xmm1, qword ptr [rsp + RT_IW1]
    movsd   xmm2, qword ptr [rsp + RT_IW2]
    movsd   qword ptr [rsp + RT_IW1], xmm2
    movsd   qword ptr [rsp + RT_IW2], xmm1
.Lrk_ccw:
    movsd   qword ptr [rsp + RT_AREA], xmm0
    movsd   xmm1, qword ptr [rip + c3d_one]
    divsd   xmm1, xmm0
    movsd   qword ptr [rsp + RT_INVA], xmm1
    # bbox
    movsd   xmm0, qword ptr [rsp + RT_X0]
    movsd   xmm1, qword ptr [rsp + RT_X1]
    movsd   xmm2, qword ptr [rsp + RT_X2]
    movapd  xmm3, xmm0
    minsd   xmm3, xmm1
    minsd   xmm3, xmm2                  # xmin
    movapd  xmm4, xmm0
    maxsd   xmm4, xmm1
    maxsd   xmm4, xmm2                  # xmax
    movsd   xmm0, qword ptr [rsp + RT_Y0]
    movsd   xmm1, qword ptr [rsp + RT_Y1]
    movsd   xmm2, qword ptr [rsp + RT_Y2]
    movapd  xmm5, xmm0
    minsd   xmm5, xmm1
    minsd   xmm5, xmm2                  # ymin
    movapd  xmm6, xmm0
    maxsd   xmm6, xmm1
    maxsd   xmm6, xmm2                  # ymax
    ucomisd xmm4, qword ptr [rip + c3d_zero]
    jb      .Lrk_zero
    cvtsi2sd xmm7, dword ptr [r12 + RC_W]
    ucomisd xmm3, xmm7
    jae     .Lrk_zero
    ucomisd xmm6, qword ptr [rip + c3d_zero]
    jb      .Lrk_zero
    cvtsi2sd xmm7, dword ptr [r12 + RC_H]
    ucomisd xmm5, xmm7
    jae     .Lrk_zero
    maxsd   xmm3, qword ptr [rip + c3d_zero]
    cvtsi2sd xmm7, dword ptr [r12 + RC_W]
    subsd   xmm7, qword ptr [rip + c3d_one]
    minsd   xmm4, xmm7
    maxsd   xmm5, qword ptr [rip + c3d_zero]
    cvtsi2sd xmm7, dword ptr [r12 + RC_H]
    subsd   xmm7, qword ptr [rip + c3d_one]
    minsd   xmm6, xmm7
    cvttsd2si eax, xmm3
    cvttsd2si ecx, xmm4
    cmp     ecx, eax
    jl      .Lrk_zero
    mov     dword ptr [rsp + RT_BX0], eax
    mov     dword ptr [rsp + RT_BX1], ecx
    cvttsd2si eax, xmm5
    cvttsd2si ecx, xmm6
    cmp     ecx, eax
    jl      .Lrk_zero
    mov     dword ptr [rsp + RT_BY0], eax
    mov     dword ptr [rsp + RT_BY1], ecx
    # edge derivatives
    movsd   xmm0, qword ptr [rsp + RT_Y2]
    subsd   xmm0, qword ptr [rsp + RT_Y1]
    xorpd   xmm0, xmmword ptr [rip + c3d_sign_mask]
    movsd   qword ptr [rsp + RT_DX0], xmm0
    movsd   xmm0, qword ptr [rsp + RT_Y0]
    subsd   xmm0, qword ptr [rsp + RT_Y2]
    xorpd   xmm0, xmmword ptr [rip + c3d_sign_mask]
    movsd   qword ptr [rsp + RT_DX1], xmm0
    movsd   xmm0, qword ptr [rsp + RT_Y1]
    subsd   xmm0, qword ptr [rsp + RT_Y0]
    xorpd   xmm0, xmmword ptr [rip + c3d_sign_mask]
    movsd   qword ptr [rsp + RT_DX2], xmm0
    movsd   xmm0, qword ptr [rsp + RT_X2]
    subsd   xmm0, qword ptr [rsp + RT_X1]
    movsd   qword ptr [rsp + RT_DY0], xmm0
    movsd   xmm0, qword ptr [rsp + RT_X0]
    subsd   xmm0, qword ptr [rsp + RT_X2]
    movsd   qword ptr [rsp + RT_DY1], xmm0
    movsd   xmm0, qword ptr [rsp + RT_X1]
    subsd   xmm0, qword ptr [rsp + RT_X0]
    movsd   qword ptr [rsp + RT_DY2], xmm0
    # initial w at pixel center (bx0+0.5, by0+0.5)
    cvtsi2sd xmm4, dword ptr [rsp + RT_BX0]
    addsd   xmm4, qword ptr [rip + c3d_half]
    cvtsi2sd xmm5, dword ptr [rsp + RT_BY0]
    addsd   xmm5, qword ptr [rip + c3d_half]
    movsd   xmm0, qword ptr [rsp + RT_X2]
    subsd   xmm0, qword ptr [rsp + RT_X1]
    movsd   xmm1, xmm5
    subsd   xmm1, qword ptr [rsp + RT_Y1]
    mulsd   xmm0, xmm1
    movsd   xmm2, qword ptr [rsp + RT_Y2]
    subsd   xmm2, qword ptr [rsp + RT_Y1]
    movsd   xmm3, xmm4
    subsd   xmm3, qword ptr [rsp + RT_X1]
    mulsd   xmm2, xmm3
    subsd   xmm0, xmm2
    movsd   qword ptr [rsp + RT_W0], xmm0
    movsd   xmm0, qword ptr [rsp + RT_X0]
    subsd   xmm0, qword ptr [rsp + RT_X2]
    movsd   xmm1, xmm5
    subsd   xmm1, qword ptr [rsp + RT_Y2]
    mulsd   xmm0, xmm1
    movsd   xmm2, qword ptr [rsp + RT_Y0]
    subsd   xmm2, qword ptr [rsp + RT_Y2]
    movsd   xmm3, xmm4
    subsd   xmm3, qword ptr [rsp + RT_X2]
    mulsd   xmm2, xmm3
    subsd   xmm0, xmm2
    movsd   qword ptr [rsp + RT_W1], xmm0
    movsd   xmm0, qword ptr [rsp + RT_X1]
    subsd   xmm0, qword ptr [rsp + RT_X0]
    movsd   xmm1, xmm5
    subsd   xmm1, qword ptr [rsp + RT_Y0]
    mulsd   xmm0, xmm1
    movsd   xmm2, qword ptr [rsp + RT_Y1]
    subsd   xmm2, qword ptr [rsp + RT_Y0]
    movsd   xmm3, xmm4
    subsd   xmm3, qword ptr [rsp + RT_X0]
    mulsd   xmm2, xmm3
    subsd   xmm0, xmm2
    movsd   qword ptr [rsp + RT_W2], xmm0
    mov     eax, dword ptr [rsp + RT_BY0]
    mov     dword ptr [rsp + RT_Y], eax
.Lrk_row:
    mov     eax, dword ptr [rsp + RT_Y]
    cmp     eax, dword ptr [rsp + RT_BY1]
    jg      .Lrk_done
    mov     ecx, dword ptr [r12 + RC_W]
    imul    eax, ecx
    mov     r13d, eax                   # row pixel base
    mov     eax, dword ptr [rsp + RT_BX0]
    mov     r14d, eax                   # col
    movsd   xmm8, qword ptr [rsp + RT_W0]
    movsd   xmm9, qword ptr [rsp + RT_W1]
    movsd   xmm10, qword ptr [rsp + RT_W2]
    movsd   xmm11, qword ptr [rsp + RT_DX0]
    movsd   xmm12, qword ptr [rsp + RT_DX1]
    movsd   xmm13, qword ptr [rsp + RT_DX2]
.Lrk_col:
    mov     eax, dword ptr [rsp + RT_BX1]
    cmp     r14d, eax
    jg      .Lrk_row_next
    ucomisd xmm8, qword ptr [rip + c3d_zero]
    jb      .Lrk_col_next
    ucomisd xmm9, qword ptr [rip + c3d_zero]
    jb      .Lrk_col_next
    ucomisd xmm10, qword ptr [rip + c3d_zero]
    jb      .Lrk_col_next
    mov     ebx, r13d
    add     ebx, r14d
    # depth
    movapd  xmm0, xmm8
    mulsd   xmm0, qword ptr [rsp + RT_Z0]
    movapd  xmm1, xmm9
    mulsd   xmm1, qword ptr [rsp + RT_Z1]
    addsd   xmm0, xmm1
    movapd  xmm1, xmm10
    mulsd   xmm1, qword ptr [rsp + RT_Z2]
    addsd   xmm0, xmm1
    mulsd   xmm0, qword ptr [rsp + RT_INVA]
    ucomisd xmm0, qword ptr [rip + c3d_zero]
    jb      .Lrk_col_next
    ucomisd xmm0, qword ptr [rip + c3d_one]
    ja      .Lrk_col_next
    movss   xmm1, dword ptr [r15 + rbx*4]
    cvtss2sd xmm1, xmm1
    ucomisd xmm0, xmm1
    ja      .Lrk_col_next
    cvtsd2ss xmm1, xmm0
    movss   dword ptr [rsp + RT_ZVAL], xmm1
    # perspective-correct distance
    movapd  xmm0, xmm8
    mulsd   xmm0, qword ptr [rsp + RT_IW0]
    movapd  xmm1, xmm9
    mulsd   xmm1, qword ptr [rsp + RT_IW1]
    movapd  xmm2, xmm10
    mulsd   xmm2, qword ptr [rsp + RT_IW2]
    movapd  xmm3, xmm0
    addsd   xmm3, xmm1
    addsd   xmm3, xmm2
    ucomisd xmm3, qword ptr [rip + c3d_eps]
    jbe     .Lrk_col_next
    mulsd   xmm0, qword ptr [rsp + RT_D0]
    mulsd   xmm1, qword ptr [rsp + RT_D1]
    mulsd   xmm2, qword ptr [rsp + RT_D2]
    addsd   xmm0, xmm1
    addsd   xmm0, xmm2
    divsd   xmm0, xmm3
    divsd   xmm0, qword ptr [r12 + RC_FOGEND]
    maxsd   xmm0, qword ptr [rip + c3d_zero]
    minsd   xmm0, qword ptr [rip + c3d_one]
    movsd   xmm1, qword ptr [rip + c3d_one]
    subsd   xmm1, xmm0
    mulsd   xmm1, qword ptr [r12 + RC_ALPHA]
    addsd   xmm1, qword ptr [rip + c3d_half]
    cvttsd2si edx, xmm1
    test    edx, edx
    jle     .Lrk_col_next
    cmp     edx, 255
    jle     .Lrk_alpha_ok
    mov     edx, 255
.Lrk_alpha_ok:
    # inline gui_blend_pixel-equivalent 8-bit alpha blend
    mov     r8d, 255
    sub     r8d, edx
    mov     r10d, dword ptr [rsp + RT_COLOR]
    mov     edi, dword ptr [rbp + rbx*4]
    mov     eax, r10d
    shr     eax, 16
    and     eax, 255
    imul    eax, edx
    mov     ecx, edi
    shr     ecx, 16
    and     ecx, 255
    imul    ecx, r8d
    add     eax, ecx
    imul    eax, eax, 257
    add     eax, 32768
    shr     eax, 16
    shl     eax, 16
    mov     r9d, eax
    mov     eax, r10d
    shr     eax, 8
    and     eax, 255
    imul    eax, edx
    mov     ecx, edi
    shr     ecx, 8
    and     ecx, 255
    imul    ecx, r8d
    add     eax, ecx
    imul    eax, eax, 257
    add     eax, 32768
    shr     eax, 16
    shl     eax, 8
    or      r9d, eax
    mov     eax, r10d
    and     eax, 255
    imul    eax, edx
    mov     ecx, edi
    and     ecx, 255
    imul    ecx, r8d
    add     eax, ecx
    imul    eax, eax, 257
    add     eax, 32768
    shr     eax, 16
    or      r9d, eax
    mov     dword ptr [rbp + rbx*4], r9d
    movss   xmm0, dword ptr [rsp + RT_ZVAL]
    movss   dword ptr [r15 + rbx*4], xmm0
.Lrk_col_next:
    addsd   xmm8, xmm11
    addsd   xmm9, xmm12
    addsd   xmm10, xmm13
    inc     r14d
    jmp     .Lrk_col
.Lrk_row_next:
    movsd   xmm0, qword ptr [rsp + RT_W0]
    addsd   xmm0, qword ptr [rsp + RT_DY0]
    movsd   qword ptr [rsp + RT_W0], xmm0
    movsd   xmm0, qword ptr [rsp + RT_W1]
    addsd   xmm0, qword ptr [rsp + RT_DY1]
    movsd   qword ptr [rsp + RT_W1], xmm0
    movsd   xmm0, qword ptr [rsp + RT_W2]
    addsd   xmm0, qword ptr [rsp + RT_DY2]
    movsd   qword ptr [rsp + RT_W2], xmm0
    inc     dword ptr [rsp + RT_Y]
    jmp     .Lrk_row
.Lrk_done:
    mov     eax, 1
    jmp     .Lrk_ret
.Lrk_zero:
    xor     eax, eax
.Lrk_ret:
    add     rsp, RT_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lrk_bad_direct:
    xor     eax, eax
    ret
.size c3d_raster_tri, . - c3d_raster_tri

# ---------------------------------------------------------------------------
# cloud3d_render(rdi=params) -> eax faces rendered / 0 / -1
# ---------------------------------------------------------------------------
.global cloud3d_render
.type cloud3d_render, @function
cloud3d_render:
    test    rdi, rdi
    jz      .Lcr_bad_direct
    cmp     qword ptr [rdi + CP_CAM], 0
    je      .Lcr_bad_direct
    cmp     qword ptr [rdi + CP_FB], 0
    je      .Lcr_bad_direct
    cmp     qword ptr [rdi + CP_ZBUF], 0
    je      .Lcr_bad_direct
    mov     eax, dword ptr [rdi + CP_W]
    test    eax, eax
    jle     .Lcr_bad_direct
    mov     eax, dword ptr [rdi + CP_H]
    test    eax, eax
    jle     .Lcr_bad_direct
    mov     eax, dword ptr [rdi + CP_RANGE]
    cmp     eax, 2
    jb      .Lcr_bad_direct
    cmp     eax, 128
    ja      .Lcr_bad_direct
    cmp     dword ptr [rdi + CP_MODE], 1
    ja      .Lcr_bad_direct
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, CR_FRAME
    mov     rbx, rdi
    # prepare geometry metadata
    lea     rdi, [rsp + CR_PREP]
    mov     rsi, qword ptr [rbx + CP_CAM]
    mov     rdx, qword ptr [rbx + CP_GAMETIME]
    mov     ecx, dword ptr [rbx + CP_RANGE]
    call    cloud3d_prepare
    test    eax, eax
    jz      .Lcr_fail
    # cloud color (timeline + WeatherAttributes)
    mov     rdi, qword ptr [rbx + CP_DAYTIME]
    movsd   xmm0, qword ptr [rbx + CP_RAIN]
    movsd   xmm1, qword ptr [rbx + CP_THUNDER]
    call    sky_weather_cloud_color
    mov     dword ptr [rsp + CR_CLOUDCOL], eax
    mov     ecx, eax
    shr     ecx, 24
    and     ecx, 255
    test    ecx, ecx
    jz      .Lcr_zero
    # build face mesh
    lea     rdi, [rip + c3d_faces]
    mov     esi, 131072
    mov     edx, dword ptr [rsp + CR_PREP + CPREP_CENTERX]
    mov     ecx, dword ptr [rsp + CR_PREP + CPREP_CENTERZ]
    mov     r8d, dword ptr [rsp + CR_PREP + CPREP_RADIUS]
    mov     r9d, dword ptr [rsp + CR_PREP + CPREP_RELPOS]
    xor     eax, eax
    cmp     dword ptr [rbx + CP_MODE], 0
    sete    al
    sub     rsp, 16
    mov     dword ptr [rsp], eax
    call    cloud_mesh_build
    add     rsp, 16
    test    eax, eax
    js      .Lcr_fail
    jz      .Lcr_zero
    mov     r13d, eax
    mov     dword ptr [rsp + CR_FACECOUNT], eax
    # raster context
    mov     rax, qword ptr [rbx + CP_FB]
    mov     qword ptr [rsp + CR_CTX + RC_FB], rax
    mov     rax, qword ptr [rbx + CP_ZBUF]
    mov     qword ptr [rsp + CR_CTX + RC_ZBUF], rax
    mov     eax, dword ptr [rbx + CP_W]
    mov     dword ptr [rsp + CR_CTX + RC_W], eax
    mov     eax, dword ptr [rbx + CP_H]
    mov     dword ptr [rsp + CR_CTX + RC_H], eax
    mov     rax, qword ptr [rsp + CR_PREP + CPREP_FOGEND]
    mov     qword ptr [rsp + CR_CTX + RC_FOGEND], rax
    mov     eax, dword ptr [rsp + CR_CLOUDCOL]
    shr     eax, 24
    and     eax, 255
    cvtsi2sd xmm0, eax
    movsd   qword ptr [rsp + CR_CTX + RC_ALPHA], xmm0
    xor     eax, eax
    cmp     dword ptr [rbx + CP_MODE], 0
    sete    al
    mov     dword ptr [rsp + CR_CTX + RC_CULL], eax
    # loop faces
    xor     r12d, r12d
.Lcr_face:
    cmp     r12d, dword ptr [rsp + CR_FACECOUNT]
    jge     .Lcr_done
    lea     rax, [rip + c3d_faces]
    mov     rdx, r12
    shl     rdx, 3
    add     rax, rdx
    movsx   r8d, word ptr [rax]
    movsx   r9d, word ptr [rax + 2]
    mov     r10d, dword ptr [rax + 4]
    mov     dword ptr [rsp + CR_RELX], r8d
    mov     dword ptr [rsp + CR_RELZ], r9d
    mov     dword ptr [rsp + CR_DIRFLAGS], r10d
    mov     eax, r10d
    and     eax, 7
    mov     dword ptr [rsp + CR_DIR], eax
    mov     ecx, r10d
    shr     ecx, 4
    and     ecx, 1
    mov     dword ptr [rsp + CR_INSIDE], ecx
    mov     edx, r10d
    shr     edx, 5
    and     edx, 1
    mov     dword ptr [rsp + CR_USETOP], edx
    test    edx, edx
    jnz     .Lcr_use_top
    mov     edx, eax
    jmp     .Lcr_shade_ok
.Lcr_use_top:
    mov     edx, 1
.Lcr_shade_ok:
    lea     rcx, [rip + c3d_shades]
    movsd   xmm7, qword ptr [rcx + rdx*8]
    # shaded RGB = round(channel * shade)
    mov     r11d, dword ptr [rsp + CR_CLOUDCOL]
    mov     ecx, r11d
    shr     ecx, 16
    and     ecx, 255
    cvtsi2sd xmm0, ecx
    mulsd   xmm0, xmm7
    addsd   xmm0, qword ptr [rip + c3d_half]
    cvttsd2si eax, xmm0
    cmp     eax, 255
    jle     .Lcr_r_ok
    mov     eax, 255
.Lcr_r_ok:
    shl     eax, 16
    mov     r8d, eax
    mov     ecx, r11d
    shr     ecx, 8
    and     ecx, 255
    cvtsi2sd xmm0, ecx
    mulsd   xmm0, xmm7
    addsd   xmm0, qword ptr [rip + c3d_half]
    cvttsd2si eax, xmm0
    cmp     eax, 255
    jle     .Lcr_g_ok
    mov     eax, 255
.Lcr_g_ok:
    shl     eax, 8
    or      r8d, eax
    mov     ecx, r11d
    and     ecx, 255
    cvtsi2sd xmm0, ecx
    mulsd   xmm0, xmm7
    addsd   xmm0, qword ptr [rip + c3d_half]
    cvttsd2si eax, xmm0
    cmp     eax, 255
    jle     .Lcr_b_ok
    mov     eax, 255
.Lcr_b_ok:
    or      r8d, eax
    mov     dword ptr [rsp + CR_FACECOL], r8d
    # cell base position
    mov     rsi, qword ptr [rbx + CP_CAM]
    movsd   xmm10, qword ptr [rsi]
    cvtsi2sd xmm0, dword ptr [rsp + CR_RELX]
    mulsd   xmm0, qword ptr [rip + c3d_cell]
    addsd   xmm10, xmm0
    subsd   xmm10, qword ptr [rsp + CR_PREP + CPREP_XINCELL]
    movsd   qword ptr [rsp + CR_BASEX], xmm10
    movsd   xmm10, qword ptr [rsi + 16]
    cvtsi2sd xmm0, dword ptr [rsp + CR_RELZ]
    mulsd   xmm0, qword ptr [rip + c3d_cell]
    addsd   xmm10, xmm0
    subsd   xmm10, qword ptr [rsp + CR_PREP + CPREP_ZINCELL]
    movsd   qword ptr [rsp + CR_BASEZ], xmm10
    movsd   xmm10, qword ptr [rsp + CR_PREP + CPREP_BOTTOMY]
    movsd   qword ptr [rsp + CR_BASEY], xmm10
    # 4 corners
    mov     dword ptr [rsp + CR_VERTIDX], 0
.Lcr_vtx:
    mov     eax, dword ptr [rsp + CR_VERTIDX]
    cmp     eax, 4
    jge     .Lcr_vtx_done
    cmp     dword ptr [rsp + CR_INSIDE], 0
    je      .Lcr_vidx_ok
    mov     ecx, 3
    sub     ecx, eax
    mov     eax, ecx
.Lcr_vidx_ok:
    mov     ecx, dword ptr [rsp + CR_DIR]
    shl     ecx, 2
    add     eax, ecx
    imul    rax, rax, 24
    lea     rsi, [rip + c3d_face_verts]
    add     rsi, rax
    movsd   xmm0, qword ptr [rsi]
    mulsd   xmm0, qword ptr [rip + c3d_cell]
    addsd   xmm0, qword ptr [rsp + CR_BASEX]
    movsd   xmm1, qword ptr [rsi + 8]
    mulsd   xmm1, qword ptr [rip + c3d_four]
    addsd   xmm1, qword ptr [rsp + CR_BASEY]
    movsd   xmm2, qword ptr [rsi + 16]
    mulsd   xmm2, qword ptr [rip + c3d_cell]
    addsd   xmm2, qword ptr [rsp + CR_BASEZ]
    mov     eax, dword ptr [rsp + CR_VERTIDX]
    imul    eax, eax, 24
    lea     rdi, [rsp + CR_VERT + rax]
    movsd   qword ptr [rdi], xmm0
    movsd   qword ptr [rdi + 8], xmm1
    movsd   qword ptr [rdi + 16], xmm2
    mov     rdx, qword ptr [rbx + CP_CAM]
    movapd  xmm3, xmm0
    subsd   xmm3, qword ptr [rdx]
    movapd  xmm4, xmm1
    subsd   xmm4, qword ptr [rdx + 8]
    movapd  xmm5, xmm2
    subsd   xmm5, qword ptr [rdx + 16]
    mulsd   xmm3, xmm3
    mulsd   xmm4, xmm4
    mulsd   xmm5, xmm5
    addsd   xmm3, xmm4
    addsd   xmm3, xmm5
    sqrtsd  xmm3, xmm3
    mov     eax, dword ptr [rsp + CR_VERTIDX]
    lea     rcx, [rsp + CR_DIST]
    movsd   qword ptr [rcx + rax*8], xmm3
    add     rdx, 336
    mov     rdi, rdx
    mov     ecx, dword ptr [rsp + CR_VERTIDX]
    imul    ecx, ecx, 24
    lea     rsi, [rsp + CR_VERT + rcx]
    mov     ecx, dword ptr [rsp + CR_VERTIDX]
    shl     ecx, 5
    lea     rdx, [rsp + CR_CLIPIN + rcx]
    call    mat4_transform_point
    inc     dword ptr [rsp + CR_VERTIDX]
    jmp     .Lcr_vtx
.Lcr_vtx_done:
    lea     rdi, [rsp + CR_CLIPIN]
    mov     esi, 4
    lea     rdx, [rsp + CR_CLIPOUT]
    lea     rcx, [rsp + CR_DIST]
    lea     r8, [rsp + CR_DISTOUT]
    call    c3d_clip_near
    cmp     eax, 3
    jl      .Lcr_next_face
    mov     dword ptr [rsp + CR_CLIPN], eax
    # project clipped vertices
    mov     dword ptr [rsp + CR_K], 0
.Lcr_proj:
    mov     eax, dword ptr [rsp + CR_K]
    cmp     eax, dword ptr [rsp + CR_CLIPN]
    jge     .Lcr_proj_done
    shl     eax, 5
    lea     rsi, [rsp + CR_CLIPOUT + rax]
    movsd   xmm0, qword ptr [rsi + 24]
    ucomisd xmm0, qword ptr [rip + c3d_eps]
    jbe     .Lcr_proj_bad
    movsd   xmm7, qword ptr [rip + c3d_one]
    divsd   xmm7, xmm0
    movsd   xmm1, qword ptr [rsi]
    mulsd   xmm1, xmm7
    mulsd   xmm1, qword ptr [rip + c3d_half]
    addsd   xmm1, qword ptr [rip + c3d_half]
    cvtsi2sd xmm2, dword ptr [rbx + CP_W]
    mulsd   xmm1, xmm2
    movsd   xmm3, qword ptr [rsi + 8]
    mulsd   xmm3, xmm7
    mulsd   xmm3, qword ptr [rip + c3d_half]
    movsd   xmm2, qword ptr [rip + c3d_half]
    subsd   xmm2, xmm3
    cvtsi2sd xmm4, dword ptr [rbx + CP_H]
    mulsd   xmm2, xmm4
    movsd   xmm3, qword ptr [rsi + 16]
    mulsd   xmm3, xmm7
    mulsd   xmm3, qword ptr [rip + c3d_half]
    addsd   xmm3, qword ptr [rip + c3d_half]
    mov     ecx, dword ptr [rsp + CR_K]
    lea     rdx, [rsp + CR_DISTOUT]
    movsd   xmm4, qword ptr [rdx + rcx*8]
    imul    ecx, ecx, 40
    lea     rdi, [rsp + CR_SCREEN + rcx]
    movsd   qword ptr [rdi], xmm1
    movsd   qword ptr [rdi + 8], xmm2
    movsd   qword ptr [rdi + 16], xmm3
    movsd   qword ptr [rdi + 24], xmm4
    movsd   qword ptr [rdi + 32], xmm7
    inc     dword ptr [rsp + CR_K]
    jmp     .Lcr_proj
.Lcr_proj_bad:
    mov     dword ptr [rsp + CR_CLIPN], 0
    jmp     .Lcr_proj_done
.Lcr_proj_done:
    cmp     dword ptr [rsp + CR_CLIPN], 3
    jl      .Lcr_next_face
    mov     dword ptr [rsp + CR_K], 1
.Lcr_fan:
    mov     eax, dword ptr [rsp + CR_K]
    mov     ecx, dword ptr [rsp + CR_CLIPN]
    dec     ecx
    cmp     eax, ecx
    jge     .Lcr_next_face
    lea     rsi, [rsp + CR_SCREEN]
    imul    eax, eax, 40
    lea     rdx, [rsp + CR_SCREEN + rax]
    lea     rcx, [rdx + 40]
    lea     rdi, [rsp + CR_CTX]
    mov     r8d, dword ptr [rsp + CR_FACECOL]
    call    c3d_raster_tri
    inc     dword ptr [rsp + CR_K]
    jmp     .Lcr_fan
.Lcr_next_face:
    inc     r12d
    jmp     .Lcr_face
.Lcr_done:
    mov     eax, dword ptr [rsp + CR_FACECOUNT]
    jmp     .Lcr_ret
.Lcr_zero:
    xor     eax, eax
    jmp     .Lcr_ret
.Lcr_fail:
    mov     eax, -1
.Lcr_ret:
    add     rsp, CR_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lcr_bad_direct:
    mov     eax, -1
    ret
.size cloud3d_render, . - cloud3d_render

# ---------------------------------------------------------------------------
# Slice 49: cloud3d_render_dim(rdi=params, esi=dimId) -> eax faces / 0 / -1
#   Nether (1) / End (2) have CLOUD_COLOR alpha 0 (attribute absent), so the
#   official CloudRenderer produces no visible faces -> return 0 without
#   touching params.  dim 0 / negative (legacy) tail-jumps cloud3d_render.
#   Invalid dim > 2 -> 0 (no cloud pass).
# ---------------------------------------------------------------------------
.global cloud3d_render_dim
.type cloud3d_render_dim, @function
cloud3d_render_dim:
    cmp     esi, 0
    jle     cloud3d_render
    xor     eax, eax
    ret
.size cloud3d_render_dim, . - cloud3d_render_dim

.section .note.GNU-stack,"",@progbits
