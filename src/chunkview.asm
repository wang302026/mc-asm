.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 19 - ASCII chunk viewer (terminal/debug map renderer)
#
# Built-in block glyphs (state id):
#   0 air ' ', 1 stone '#', 2 glass 'G', 3 water '~',
#   4 sand 's', 5 torch 'i', 6 grass_block 'g', 7 chest 'c',
#   other '?'
#
# Output format is always 16 rows x 16 columns separated by '\n' (272 bytes)
# followed by a NUL terminator.
#
# API:
#   chunkview_glyph(edi=state) -> eax ascii byte
#   chunkview_scan_height(rdi=world, esi=wx, edx=wz, ecx=minY, r8d=maxY)
#       -> eax highest non-air y in [minY,maxY] or -1
#   chunkview_render_slice(rdi=world, esi=cx, edx=cz, ecx=y, r8=out,
#                          r9d=cap) -> eax bytes written (272) or -1
#       horizontal slice at world y; out must hold >=273 bytes.
#   chunkview_render_surface(rdi=world, esi=cx, edx=cz, ecx=minY,
#                            r8d=maxY, r9=out) -> eax bytes (272) or -1
#       top-down map of column highest non-air block in [minY,maxY];
#       out must hold >=273 bytes. minY/maxY must be within [-64,319].
#
# Rows are world z increasing (north to south); columns are world x
# increasing (west to east), matching vanilla map orientation.
# ---------------------------------------------------------------------------

.equ CV_WIDTH, 16
.equ CV_HEIGHT, 16
.equ CV_OUTPUT_BYTES, 272            # 16 * (16 + 1)
.equ CV_MIN_WORLD_Y, -64
.equ CV_MAX_WORLD_Y, 319

.section .rodata
cv_glyph_table:
    .ascii " #G~sigc"
cv_glyph_unknown:
    .byte '?'

.section .text

# ---------------------------------------------------------------------------
# chunkview_glyph(edi=state) -> eax ascii
# ---------------------------------------------------------------------------
.global chunkview_glyph
.type chunkview_glyph, @function
chunkview_glyph:
    cmp     edi, 0
    jl      .Lcv_g_unknown
    cmp     edi, 7
    jg      .Lcv_g_unknown
    lea     rax, [rip + cv_glyph_table]
    movsxd  rcx, edi
    movzx   eax, byte ptr [rax + rcx]
    ret
.Lcv_g_unknown:
    movzx   eax, byte ptr [rip + cv_glyph_unknown]
    ret

# ---------------------------------------------------------------------------
# chunkview_scan_height(rdi=world, esi=wx, edx=wz, ecx=minY, r8d=maxY)
#   -> eax y or -1
# ---------------------------------------------------------------------------
.global chunkview_scan_height
.type chunkview_scan_height, @function
chunkview_scan_height:
    test    rdi, rdi
    jz      .Lcv_sh_none
    cmp     ecx, CV_MIN_WORLD_Y
    jl      .Lcv_sh_none
    cmp     r8d, CV_MAX_WORLD_Y
    jg      .Lcv_sh_none
    cmp     ecx, r8d
    jg      .Lcv_sh_none
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16
    mov     rbx, rdi                    # world
    mov     r12d, esi                   # wx
    mov     r13d, edx                   # wz
    mov     dword ptr [rsp + 0], ecx    # minY
    mov     r14d, r8d                   # current y = maxY
.Lcv_sh_loop:
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r14d
    mov     ecx, r13d
    call    world_get_block
    test    eax, eax
    jg      .Lcv_sh_found
    mov     eax, dword ptr [rsp + 0]
    cmp     r14d, eax
    jle     .Lcv_sh_none_pop
    dec     r14d
    jmp     .Lcv_sh_loop
.Lcv_sh_found:
    mov     eax, r14d
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lcv_sh_none_pop:
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
.Lcv_sh_none:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
# chunkview_render_slice
#   Stack frame 32: cap @0, wx0 @4, wz0 @8, row @12, col @16, outpos @24
# ---------------------------------------------------------------------------
.global chunkview_render_slice
.type chunkview_render_slice, @function
chunkview_render_slice:
    test    rdi, rdi
    jz      .Lcv_rs_bad
    test    r8, r8
    jz      .Lcv_rs_bad
    cmp     r9d, CV_OUTPUT_BYTES + 1
    jl      .Lcv_rs_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32
    mov     rbx, rdi                    # world
    mov     r15, r8                     # out
    mov     dword ptr [rsp + 0], r9d    # cap
    mov     eax, esi
    shl     eax, 4
    mov     dword ptr [rsp + 4], eax    # wx0 = cx*16
    mov     eax, edx
    shl     eax, 4
    mov     dword ptr [rsp + 8], eax    # wz0 = cz*16
    mov     r12d, ecx                   # y
    mov     dword ptr [rsp + 12], 0     # row
    mov     qword ptr [rsp + 24], 0     # outpos
.Lcv_rs_row:
    mov     eax, dword ptr [rsp + 12]
    cmp     eax, CV_HEIGHT
    jge     .Lcv_rs_done
    mov     dword ptr [rsp + 16], 0     # col
.Lcv_rs_col:
    mov     ecx, dword ptr [rsp + 16]
    cmp     ecx, CV_WIDTH
    jge     .Lcv_rs_newline
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + 4]
    add     esi, ecx                    # wx
    mov     edx, r12d                   # y
    mov     eax, dword ptr [rsp + 8]
    add     eax, dword ptr [rsp + 12]   # wz
    mov     ecx, eax
    call    world_get_block
    mov     edi, eax
    call    chunkview_glyph
    mov     rcx, qword ptr [rsp + 24]
    mov     byte ptr [r15 + rcx], al
    inc     rcx
    mov     qword ptr [rsp + 24], rcx
    inc     dword ptr [rsp + 16]
    jmp     .Lcv_rs_col
.Lcv_rs_newline:
    mov     rcx, qword ptr [rsp + 24]
    mov     byte ptr [r15 + rcx], 10
    inc     rcx
    mov     qword ptr [rsp + 24], rcx
    inc     dword ptr [rsp + 12]
    jmp     .Lcv_rs_row
.Lcv_rs_done:
    mov     rcx, qword ptr [rsp + 24]
    mov     byte ptr [r15 + rcx], 0
    mov     eax, ecx
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lcv_rs_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
# chunkview_render_surface
#   Stack frame 48: wx0 @0, wz0 @4, minY @8, maxY @12, row @16, col @20,
#                   outpos @24, scanY @32, found @36
# ---------------------------------------------------------------------------
.global chunkview_render_surface
.type chunkview_render_surface, @function
chunkview_render_surface:
    test    rdi, rdi
    jz      .Lcv_sf_bad
    test    r9, r9
    jz      .Lcv_sf_bad
    cmp     ecx, CV_MIN_WORLD_Y
    jl      .Lcv_sf_bad
    cmp     r8d, CV_MAX_WORLD_Y
    jg      .Lcv_sf_bad
    cmp     ecx, r8d
    jg      .Lcv_sf_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 48
    mov     rbx, rdi                    # world
    mov     r14, r9                     # out
    mov     eax, esi
    shl     eax, 4
    mov     dword ptr [rsp + 0], eax
    mov     eax, edx
    shl     eax, 4
    mov     dword ptr [rsp + 4], eax
    mov     dword ptr [rsp + 8], ecx    # minY
    mov     dword ptr [rsp + 12], r8d   # maxY
    mov     dword ptr [rsp + 16], 0     # row
    mov     qword ptr [rsp + 24], 0     # outpos
.Lcv_sf_row:
    mov     eax, dword ptr [rsp + 16]
    cmp     eax, CV_HEIGHT
    jge     .Lcv_sf_done
    mov     dword ptr [rsp + 20], 0     # col
.Lcv_sf_col:
    mov     eax, dword ptr [rsp + 20]
    cmp     eax, CV_WIDTH
    jge     .Lcv_sf_newline
    mov     eax, dword ptr [rsp + 12]
    mov     dword ptr [rsp + 32], eax   # scanY = maxY
    mov     dword ptr [rsp + 36], 0     # found = 0
.Lcv_sf_scan:
    mov     eax, dword ptr [rsp + 32]
    cmp     eax, dword ptr [rsp + 8]
    jl      .Lcv_sf_none
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + 0]
    add     esi, dword ptr [rsp + 20]   # wx
    mov     edx, eax                    # y
    mov     ecx, dword ptr [rsp + 4]
    add     ecx, dword ptr [rsp + 16]   # wz
    call    world_get_block
    test    eax, eax
    jg      .Lcv_sf_hit
    dec     dword ptr [rsp + 32]
    jmp     .Lcv_sf_scan
.Lcv_sf_hit:
    mov     edi, eax
    call    chunkview_glyph
    mov     dword ptr [rsp + 36], 1
    jmp     .Lcv_sf_emit
.Lcv_sf_none:
    mov     edi, 0
    call    chunkview_glyph
.Lcv_sf_emit:
    mov     rcx, qword ptr [rsp + 24]
    mov     byte ptr [r14 + rcx], al
    inc     rcx
    mov     qword ptr [rsp + 24], rcx
    inc     dword ptr [rsp + 20]
    jmp     .Lcv_sf_col
.Lcv_sf_newline:
    mov     rcx, qword ptr [rsp + 24]
    mov     byte ptr [r14 + rcx], 10
    inc     rcx
    mov     qword ptr [rsp + 24], rcx
    inc     dword ptr [rsp + 16]
    jmp     .Lcv_sf_row
.Lcv_sf_done:
    mov     rcx, qword ptr [rsp + 24]
    mov     byte ptr [r14 + rcx], 0
    mov     eax, ecx
    add     rsp, 48
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lcv_sf_bad:
    mov     rax, -1
    ret

.section .note.GNU-stack,"",@progbits
