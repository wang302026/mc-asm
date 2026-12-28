.intel_syntax noprefix

.equ SYS_read, 0
.equ SYS_close, 3
.equ SYS_openat, 257

.section .bss
.align 16
t20b_fb:   .skip 32 * 32 * 4
t20b_zb:   .skip 32 * 32 * 4
t20b_fb4:  .skip 4 * 2 * 4
t20b_file: .skip 64

.section .rodata
.align 16
t20b_v0: .float 0.0, 0.0, 0.5
          .long 0x00ff0000
t20b_v1: .float 8.0, 0.0, 0.5
          .long 0x00ff0000
t20b_v2: .float 0.0, 8.0, 0.5
          .long 0x00ff0000
t20b_v1r: .float 0.0, 8.0, 0.5
          .long 0x00ff0000
t20b_v2r: .float 8.0, 0.0, 0.5
          .long 0x00ff0000
t20b_v0r: .float 0.0, 0.0, 0.5
          .long 0x00ff0000
t20b_big0: .float -100.0, -100.0, 0.2
           .long 0x0000ff00
t20b_big1: .float 200.0, -100.0, 0.2
           .long 0x0000ff00
t20b_big2: .float -100.0, 200.0, 0.2
           .long 0x0000ff00
t20b_big0n: .float -100.0, -100.0, 0.1
            .long 0x000000ff
t20b_big1n: .float 200.0, -100.0, 0.1
            .long 0x000000ff
t20b_big2n: .float -100.0, 200.0, 0.1
            .long 0x000000ff
t20b_big0f: .float -100.0, -100.0, 0.5
            .long 0x00ffffff
t20b_big1f: .float 200.0, -100.0, 0.5
            .long 0x00ffffff
t20b_big2f: .float -100.0, 200.0, 0.5
            .long 0x00ffffff
t20b_big0o: .float -100.0, -100.0, 1.5
            .long 0x00abcdef
t20b_big1o: .float 200.0, -100.0, 1.5
            .long 0x00abcdef
t20b_big2o: .float -100.0, 200.0, 1.5
            .long 0x00abcdef
t20b_depth_half: .long 0x3f000000
t20b_depth_one:  .long 0x3f800000
t20b_depth_01:   .long 0x3dcccccd
t20b_ppm_path:   .asciz "/tmp/mc-asm-ppm-selftest.ppm"

n_b_clear: .asciz "raster.clear.returns.1024"
n_b_clear0: .asciz "raster.clear.first.pixel"
n_b_clear1: .asciz "raster.clear.last.pixel"
n_b_depth: .asciz "raster.depth.clear.returns.1024"
n_b_depth0: .asciz "raster.depth.clear.first.float"
n_b_rect: .asciz "raster.rect.clipped.count.12"
n_b_rect00: .asciz "raster.rect.pixel.0.0"
n_b_rect32: .asciz "raster.rect.pixel.3.2"
n_b_rectoutx: .asciz "raster.rect.outside.x.4"
n_b_rectouty: .asciz "raster.rect.outside.y.3"
n_b_rectempty: .asciz "raster.rect.fully.outside.zero"
n_b_rectempty2: .asciz "raster.rect.beyond.zero"
n_b_hline: .asciz "raster.line.horizontal.count.4"
n_b_hline0: .asciz "raster.line.horizontal.pixel.2.2"
n_b_hline1: .asciz "raster.line.horizontal.pixel.5.2"
n_b_hline2: .asciz "raster.line.horizontal.pixel.6.2.empty"
n_b_vline: .asciz "raster.line.vertical.count.4"
n_b_vline0: .asciz "raster.line.vertical.pixel.1.4"
n_b_dline: .asciz "raster.line.diagonal.count.5"
n_b_dline0: .asciz "raster.line.diagonal.pixel.4.4"
n_b_dline1: .asciz "raster.line.diagonal.pixel.2.2"
n_b_cline: .asciz "raster.line.clipped.count.3"
n_b_cline0: .asciz "raster.line.clipped.pixel.0.0"
n_b_cline1: .asciz "raster.line.clipped.pixel.2.0"
n_b_tri: .asciz "raster.triangle.simple.count.36"
n_b_tri00: .asciz "raster.triangle.simple.pixel.0.0.red"
n_b_tri33: .asciz "raster.triangle.simple.pixel.3.3.red"
n_b_tri71: .asciz "raster.triangle.simple.pixel.7.1.empty"
n_b_wind: .asciz "raster.triangle.reversed.winding.36"
n_b_big: .asciz "raster.triangle.big.count.1024"
n_b_near: .asciz "raster.triangle.nearer.count.1024"
n_b_nearcol: .asciz "raster.triangle.nearer.blue"
n_b_far: .asciz "raster.triangle.farther.rejected.0"
n_b_farcol: .asciz "raster.triangle.farther.keeps.blue"
n_b_farz: .asciz "raster.triangle.farther.keeps.z"
n_b_nodepth: .asciz "raster.triangle.null.zbuf.still.draws.1024"
n_b_zout: .asciz "raster.triangle.z.outside.rejected.0"
n_b_badfb: .asciz "raster.triangle.null.fb.-1"
n_b_badv: .asciz "raster.triangle.null.v1.-1"
n_b_badrect: .asciz "raster.rect.null.fb.-1"
n_b_badline: .asciz "raster.line.null.fb.-1"
n_b_badclear: .asciz "raster.clear.bad.-1"
n_b_ppmbad: .asciz "ppm.bad.args.zero"
n_b_ppmok: .asciz "ppm.write.returns.1"
n_b_open: .asciz "ppm.open.ok"
n_b_read: .asciz "ppm.read.header.bytes"
n_b_magic: .asciz "ppm.header.magic.P6"
n_b_dims: .asciz "ppm.header.dims.4.2"
n_b_max: .asciz "ppm.header.max.255"
n_b_px0: .asciz "ppm.pixel0.rgb"
n_b_px1: .asciz "ppm.pixel1.rgb"
n_b_px4: .asciz "ppm.pixel4.rgb"

.section .text

.macro C20B reg, val, lbl
    mov     rdi, \reg
    mov     rsi, \val
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro PIX x, y, val, lbl
    mov     eax, \y
    shl     eax, 5
    add     eax, \x
    mov     edi, dword ptr [r12 + rax*4]
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro BYTE off, val, lbl
    movzx   edi, byte ptr [rbx + \off]
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro TRI va, vb, vc, flags, exp, lbl
    mov     rdi, r12
    mov     esi, 32
    mov     edx, 32
    mov     rcx, r13
    lea     r8, [rip + \va]
    lea     r9, [rip + \vb]
    sub     rsp, 16
    lea     rax, [rip + \vc]
    mov     qword ptr [rsp], rax
    mov     qword ptr [rsp + 8], \flags
    call    raster_triangle
    add     rsp, 16
    C20B    rax, \exp, \lbl
.endm

.macro RECTW x0, y0, x1, y1, col, exp, lbl
    mov     rdi, r12
    mov     esi, 32
    mov     edx, 32
    mov     ecx, \x0
    mov     r8d, \y0
    mov     r9d, \x1
    sub     rsp, 16
    mov     dword ptr [rsp], \y1
    mov     dword ptr [rsp + 8], \col
    call    raster_fill_rect
    add     rsp, 16
    C20B    rax, \exp, \lbl
.endm

.macro LINEW x0, y0, x1, y1, col, exp, lbl
    mov     rdi, r12
    mov     esi, 32
    mov     edx, 32
    mov     ecx, \x0
    mov     r8d, \y0
    mov     r9d, \x1
    sub     rsp, 16
    mov     dword ptr [rsp], \y1
    mov     dword ptr [rsp + 8], \col
    call    raster_draw_line
    add     rsp, 16
    C20B    rax, \exp, \lbl
.endm

.global selftest20b_main
.type selftest20b_main, @function
selftest20b_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    lea     r12, [rip + t20b_fb]
    lea     r13, [rip + t20b_zb]

    # clear color
    mov     rdi, r12
    mov     esi, 32
    mov     edx, 32
    mov     ecx, 0x112233
    call    raster_clear
    C20B    rax, 1024, n_b_clear
    PIX     0, 0, 0x112233, n_b_clear0
    PIX     31, 31, 0x112233, n_b_clear1

    # clear depth to 0.5f
    mov     rdi, r13
    mov     esi, 32
    mov     edx, 32
    movss   xmm0, dword ptr [rip + t20b_depth_half]
    call    raster_clear_depth
    C20B    rax, 1024, n_b_depth
    mov     edi, dword ptr [r13]
    mov     esi, dword ptr [rip + t20b_depth_half]
    lea     rdx, [rip + n_b_depth0]
    call    rt_check_eq

    # rect fill clipped (-2,-1)-(4,3) -> 4*3=12
    mov     rdi, r12
    mov     esi, 32
    mov     edx, 32
    mov     ecx, 0x445566
    call    raster_clear
    RECTW   -2, -1, 4, 3, 0x00aabbcc, 12, n_b_rect
    PIX     0, 0, 0x00aabbcc, n_b_rect00
    PIX     3, 2, 0x00aabbcc, n_b_rect32
    PIX     4, 0, 0x00445566, n_b_rectoutx
    PIX     0, 3, 0x00445566, n_b_rectouty
    RECTW   -9, -9, -1, -1, 0x00ffffff, 0, n_b_rectempty
    RECTW   40, 40, 50, 50, 0x00ffffff, 0, n_b_rectempty2

    # lines
    mov     rdi, r12
    mov     esi, 32
    mov     edx, 32
    mov     ecx, 0
    call    raster_clear
    LINEW   2, 2, 5, 2, 0x00ff00, 4, n_b_hline
    PIX     2, 2, 0x00ff00, n_b_hline0
    PIX     5, 2, 0x00ff00, n_b_hline1
    PIX     6, 2, 0, n_b_hline2
    mov     rdi, r12
    mov     esi, 32
    mov     edx, 32
    mov     ecx, 0
    call    raster_clear
    LINEW   1, 1, 1, 4, 0x00ff00, 4, n_b_vline
    PIX     1, 4, 0x00ff00, n_b_vline0
    mov     rdi, r12
    mov     esi, 32
    mov     edx, 32
    mov     ecx, 0
    call    raster_clear
    LINEW   0, 0, 4, 4, 0x00ff00, 5, n_b_dline
    PIX     4, 4, 0x00ff00, n_b_dline0
    PIX     2, 2, 0x00ff00, n_b_dline1
    mov     rdi, r12
    mov     esi, 32
    mov     edx, 32
    mov     ecx, 0
    call    raster_clear
    LINEW   -2, 0, 2, 0, 0x00ff00, 3, n_b_cline
    PIX     0, 0, 0x00ff00, n_b_cline0
    PIX     2, 0, 0x00ff00, n_b_cline1

    # triangle: 36 pixels
    mov     rdi, r12
    mov     esi, 32
    mov     edx, 32
    mov     ecx, 0
    call    raster_clear
    mov     rdi, r13
    mov     esi, 32
    mov     edx, 32
    movss   xmm0, dword ptr [rip + t20b_depth_one]
    call    raster_clear_depth
    TRI     t20b_v0, t20b_v1, t20b_v2, 1, 36, n_b_tri
    PIX     0, 0, 0x00ff0000, n_b_tri00
    PIX     3, 3, 0x00ff0000, n_b_tri33
    PIX     7, 1, 0x00000000, n_b_tri71

    # reversed winding
    mov     rdi, r12
    mov     esi, 32
    mov     edx, 32
    mov     ecx, 0
    call    raster_clear
    mov     rdi, r13
    mov     esi, 32
    mov     edx, 32
    movss   xmm0, dword ptr [rip + t20b_depth_one]
    call    raster_clear_depth
    TRI     t20b_v0r, t20b_v1r, t20b_v2r, 1, 36, n_b_wind

    # big green z=0.2 covers all 32*32
    mov     rdi, r12
    mov     esi, 32
    mov     edx, 32
    mov     ecx, 0
    call    raster_clear
    mov     rdi, r13
    mov     esi, 32
    mov     edx, 32
    movss   xmm0, dword ptr [rip + t20b_depth_one]
    call    raster_clear_depth
    TRI     t20b_big0, t20b_big1, t20b_big2, 1, 1024, n_b_big

    # nearer blue z=0.1 replaces
    TRI     t20b_big0n, t20b_big1n, t20b_big2n, 1, 1024, n_b_near
    PIX     10, 10, 0x000000ff, n_b_nearcol

    # farther white z=0.5 rejected
    TRI     t20b_big0f, t20b_big1f, t20b_big2f, 1, 0, n_b_far
    PIX     10, 10, 0x000000ff, n_b_farcol
    mov     edi, dword ptr [r13 + (10*32+10)*4]
    mov     esi, dword ptr [rip + t20b_depth_01]
    lea     rdx, [rip + n_b_farz]
    call    rt_check_eq

    # null zbuf still draws (no depth test)
    mov     rdi, r12
    mov     esi, 32
    mov     edx, 32
    mov     ecx, 0
    call    raster_clear
    mov     rdi, r12
    mov     esi, 32
    mov     edx, 32
    xor     ecx, ecx
    lea     r8, [rip + t20b_v0]
    lea     r9, [rip + t20b_v1]
    sub     rsp, 16
    lea     rax, [rip + t20b_v2]
    mov     qword ptr [rsp], rax
    mov     qword ptr [rsp + 8], 1
    call    raster_triangle
    add     rsp, 16
    C20B    rax, 36, n_b_nodepth

    # z outside [0,1] rejected with depth enabled
    mov     rdi, r12
    mov     esi, 32
    mov     edx, 32
    mov     ecx, 0
    call    raster_clear
    mov     rdi, r13
    mov     esi, 32
    mov     edx, 32
    movss   xmm0, dword ptr [rip + t20b_depth_one]
    call    raster_clear_depth
    TRI     t20b_big0o, t20b_big1o, t20b_big2o, 1, 0, n_b_zout

    # bad args
    xor     edi, edi
    mov     esi, 32
    mov     edx, 32
    xor     ecx, ecx
    lea     r8, [rip + t20b_v0]
    lea     r9, [rip + t20b_v1]
    sub     rsp, 16
    lea     rax, [rip + t20b_v2]
    mov     qword ptr [rsp], rax
    mov     qword ptr [rsp + 8], 1
    call    raster_triangle
    add     rsp, 16
    C20B    rax, -1, n_b_badfb
    mov     rdi, r12
    mov     esi, 32
    mov     edx, 32
    mov     rcx, r13
    lea     r8, [rip + t20b_v0]
    xor     r9d, r9d
    sub     rsp, 16
    lea     rax, [rip + t20b_v2]
    mov     qword ptr [rsp], rax
    mov     qword ptr [rsp + 8], 1
    call    raster_triangle
    add     rsp, 16
    C20B    rax, -1, n_b_badv
    xor     edi, edi
    call    raster_fill_rect
    C20B    rax, -1, n_b_badrect
    xor     edi, edi
    call    raster_draw_line
    C20B    rax, -1, n_b_badline
    xor     edi, edi
    call    raster_clear
    C20B    rax, -1, n_b_badclear

    # PPM 4x2 known pixels
    lea     r14, [rip + t20b_fb4]
    mov     dword ptr [r14 + 0], 0x112233
    mov     dword ptr [r14 + 4], 0x445566
    mov     dword ptr [r14 + 8], 0x778899
    mov     dword ptr [r14 + 12], 0xaabbcc
    mov     dword ptr [r14 + 16], 0x102030
    mov     dword ptr [r14 + 20], 0x405060
    mov     dword ptr [r14 + 24], 0x708090
    mov     dword ptr [r14 + 28], 0x0a0b0c
    # bad args
    xor     edi, edi
    lea     rsi, [rip + t20b_fb4]
    mov     edx, 4
    mov     ecx, 2
    call    ppm_write
    C20B    rax, 0, n_b_ppmbad
    lea     rdi, [rip + t20b_ppm_path]
    lea     rsi, [rip + t20b_fb4]
    mov     edx, 5000
    mov     ecx, 2
    call    ppm_write
    C20B    rax, 0, n_b_ppmbad
    # good
    lea     rdi, [rip + t20b_ppm_path]
    lea     rsi, [rip + t20b_fb4]
    mov     edx, 4
    mov     ecx, 2
    call    ppm_write
    C20B    rax, 1, n_b_ppmok
    # read file
    mov     eax, SYS_openat
    mov     rdi, -100
    lea     rsi, [rip + t20b_ppm_path]
    xor     edx, edx
    xor     r10d, r10d
    syscall
    mov     r15, rax
    test    rax, rax
    setns   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_b_open]
    call    rt_check_eq
    mov     eax, SYS_read
    mov     rdi, r15
    lea     rsi, [rip + t20b_file]
    mov     edx, 64
    syscall
    C20B    rax, 35, n_b_read
    mov     eax, SYS_close
    mov     rdi, r15
    syscall
    lea     rbx, [rip + t20b_file]
    BYTE    0, 0x50, n_b_magic
    BYTE    1, 0x36, n_b_magic
    BYTE    2, 0x0a, n_b_dims
    BYTE    3, 0x34, n_b_dims
    BYTE    4, 0x20, n_b_dims
    BYTE    5, 0x32, n_b_dims
    BYTE    6, 0x0a, n_b_dims
    BYTE    7, 0x32, n_b_max
    BYTE    8, 0x35, n_b_max
    BYTE    9, 0x35, n_b_max
    BYTE    10, 0x0a, n_b_max
    BYTE    11, 0x11, n_b_px0
    BYTE    12, 0x22, n_b_px0
    BYTE    13, 0x33, n_b_px0
    BYTE    14, 0x44, n_b_px1
    BYTE    15, 0x55, n_b_px1
    BYTE    16, 0x66, n_b_px1
    BYTE    23, 0x10, n_b_px4
    BYTE    24, 0x20, n_b_px4
    BYTE    25, 0x30, n_b_px4

    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
