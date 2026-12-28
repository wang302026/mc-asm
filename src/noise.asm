.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 11 - Improved Perlin noise (2D/3D) + fractal Brownian motion
#
# NoisePerm (544 bytes, arena):
#   +0 qword seed
#   +8 dword originX, +12 dword originY, +16 dword originZ, +20 dword reserved
#   +24 byte perm[512] (duplicated 0..255 permutation)
#   +536..543 padding
#
# Hash/gradient follows Ken Perlin's improved noise: gradient selected by
# (hash & 15) for 3D and (hash & 7) for 2D.
#
# API:
#   noise_perm_create(rdi=seed) -> rax NoisePerm* or 0
#   noise_perm_seed(rdi=perm) -> rax
#   noise_perm_origin_x/y/z(rdi=perm) -> eax
#   noise_perm_set_origin(rdi=perm, esi=x, edx=y, ecx=z) -> eax 1
#   noise_perm_byte(rdi=perm, esi=i) -> eax unsigned byte at perm[i & 255]
#   noise_fade(xmm0=x) -> xmm0 = 6x^5 - 15x^4 + 10x^3
#   noise_lerp(xmm0=a, xmm1=b, xmm2=t) -> xmm0
#   noise_grad2(edi=hash, xmm0=x, xmm1=y) -> xmm0
#   noise_grad3(edi=hash, xmm0=x, xmm1=y, xmm2=z) -> xmm0
#   perlin2(rdi=perm, xmm0=x, xmm1=y) -> xmm0 (approx [-1,1])
#   perlin3(rdi=perm, xmm0=x, xmm1=y, xmm2=z) -> xmm0 (approx [-1,1])
#   fbm2(rdi=perm, xmm0=x, xmm1=y, esi=octaves, xmm2=lacunarity,
#        xmm3=persistence) -> xmm0
#   fbm3(rdi=perm, xmm0=x, xmm1=y, xmm2=z, esi=octaves, xmm3=lacunarity,
#        xmm4=persistence) -> xmm0
#   noise_value_2d(rdi=perm, xmm0=x, xmm1=y, esi=octaves) -> xmm0
#       convenience wrapper: lacunarity 2.0, persistence 0.5
# ---------------------------------------------------------------------------

.equ NP_SEED, 0
.equ NP_ORIGIN_X, 8
.equ NP_ORIGIN_Y, 12
.equ NP_ORIGIN_Z, 16
.equ NP_RESERVED, 20
.equ NP_PERM, 24
.equ NP_SIZE, 544

.section .rodata
.align 8
nz_6:       .double 6.0
nz_15:      .double 15.0
nz_10:      .double 10.0
nz_one:     .double 1.0
nz_two:     .double 2.0
nz_half:    .double 0.5
.align 8
# 8 gradient directions for 2D: (gx, gy)
nz_grad2_table:
    .double  1.0,  1.0
    .double -1.0,  1.0
    .double  1.0, -1.0
    .double -1.0, -1.0
    .double  1.0,  0.0
    .double -1.0,  0.0
    .double  0.0,  1.0
    .double  0.0, -1.0
.align 8
# 16 gradient directions for 3D: (gx, gy, gz)
nz_grad3_table:
    .double  1.0,  1.0,  0.0
    .double -1.0,  1.0,  0.0
    .double  1.0, -1.0,  0.0
    .double -1.0, -1.0,  0.0
    .double  1.0,  0.0,  1.0
    .double -1.0,  0.0,  1.0
    .double  1.0,  0.0, -1.0
    .double -1.0,  0.0, -1.0
    .double  0.0,  1.0,  1.0
    .double  0.0, -1.0,  1.0
    .double  0.0,  1.0, -1.0
    .double  0.0, -1.0, -1.0
    .double  1.0,  1.0,  0.0
    .double  0.0, -1.0,  1.0
    .double -1.0,  1.0,  0.0
    .double  0.0, -1.0, -1.0

.section .text

# xorshift64* step: rdi=state -> rax=new state? helper updates memory
.type noise_xorshift, @function
noise_xorshift:
    mov     rax, qword ptr [rdi]
    mov     rcx, rax
    shl     rcx, 13
    xor     rax, rcx
    mov     rcx, rax
    shr     rcx, 7
    xor     rax, rcx
    mov     rcx, rax
    shl     rcx, 17
    xor     rax, rcx
    mov     qword ptr [rdi], rax
    ret

.global noise_perm_create
.type noise_perm_create, @function
noise_perm_create:
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 24
    test    rdi, rdi
    jnz     .Lnpc_seed_ok
    mov     rdi, 1
.Lnpc_seed_ok:
    mov     qword ptr [rsp], rdi
    mov     edi, NP_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lnpc_fail
    mov     rbx, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, NP_SIZE
    call    rt_memset
    mov     rax, qword ptr [rsp]
    mov     qword ptr [rbx + NP_SEED], rax
    # init perm[0..255] = i
    xor     r12d, r12d
.Lnpc_init_loop:
    cmp     r12d, 256
    jae     .Lnpc_shuffle
    mov     byte ptr [rbx + NP_PERM + r12], r12b
    inc     r12d
    jmp     .Lnpc_init_loop
.Lnpc_shuffle:
    # Fisher-Yates for i=255..1 using xorshift state in [rsp+8]
    mov     rax, qword ptr [rbx + NP_SEED]
    mov     rcx, 0x9E3779B97F4A7C15
    xor     rax, rcx
    test    rax, rax
    jnz     .Lnpc_state_ok
    mov     rax, 0x123456789ABCDEF
.Lnpc_state_ok:
    mov     qword ptr [rsp + 8], rax
    mov     r12d, 255
.Lnpc_shuf_loop:
    cmp     r12d, 1
    jb      .Lnpc_dup
    lea     rdi, [rsp + 8]
    call    noise_xorshift
    xor     edx, edx
    mov     ecx, r12d
    inc     ecx
    div     rcx                     # rdx = state % (i+1)
    movzx   eax, byte ptr [rbx + NP_PERM + r12]
    movzx   ecx, byte ptr [rbx + NP_PERM + rdx]
    mov     byte ptr [rbx + NP_PERM + r12], cl
    mov     byte ptr [rbx + NP_PERM + rdx], al
    dec     r12d
    jmp     .Lnpc_shuf_loop
.Lnpc_dup:
    xor     r12d, r12d
.Lnpc_dup_loop:
    cmp     r12d, 256
    jae     .Lnpc_done
    movzx   eax, byte ptr [rbx + NP_PERM + r12]
    mov     byte ptr [rbx + NP_PERM + 256 + r12], al
    inc     r12d
    jmp     .Lnpc_dup_loop
.Lnpc_done:
    mov     rax, rbx
    jmp     .Lnpc_ret
.Lnpc_fail:
    xor     eax, eax
.Lnpc_ret:
    add     rsp, 24
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global noise_perm_seed
.type noise_perm_seed, @function
noise_perm_seed:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lnps_ret
    mov     rax, qword ptr [rdi + NP_SEED]
.Lnps_ret:
    ret

.macro NP_GET32 name, off
.global \name
.type \name, @function
\name:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lnpg_end_\@
    mov     eax, dword ptr [rdi + \off]
.Lnpg_end_\@:
    ret
.endm

NP_GET32 noise_perm_origin_x, NP_ORIGIN_X
NP_GET32 noise_perm_origin_y, NP_ORIGIN_Y
NP_GET32 noise_perm_origin_z, NP_ORIGIN_Z

.global noise_perm_set_origin
.type noise_perm_set_origin, @function
noise_perm_set_origin:
    test    rdi, rdi
    jz      .Lnpo_fail
    mov     dword ptr [rdi + NP_ORIGIN_X], esi
    mov     dword ptr [rdi + NP_ORIGIN_Y], edx
    mov     dword ptr [rdi + NP_ORIGIN_Z], ecx
    mov     eax, 1
    ret
.Lnpo_fail:
    xor     eax, eax
    ret

.global noise_perm_byte
.type noise_perm_byte, @function
noise_perm_byte:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lnpb_ret
    mov     eax, esi
    and     eax, 255
    movzx   eax, byte ptr [rdi + NP_PERM + rax]
.Lnpb_ret:
    ret

.global noise_fade
.type noise_fade, @function
noise_fade:
    # xmm0 = x*x*x*(x*(x*6 - 15) + 10)
    movsd   xmm1, xmm0
    mulsd   xmm1, qword ptr [rip + nz_6]
    subsd   xmm1, qword ptr [rip + nz_15]
    mulsd   xmm1, xmm0
    addsd   xmm1, qword ptr [rip + nz_10]
    mulsd   xmm1, xmm0
    mulsd   xmm1, xmm0
    mulsd   xmm1, xmm0
    movsd   xmm0, xmm1
    ret

.global noise_lerp
.type noise_lerp, @function
noise_lerp:
    # xmm0=a, xmm1=b, xmm2=t -> a + t*(b-a)
    subsd   xmm1, xmm0
    mulsd   xmm1, xmm2
    addsd   xmm0, xmm1
    ret

.global noise_grad2
.type noise_grad2, @function
noise_grad2:
    # edi=hash, xmm0=x, xmm1=y
    and     edi, 7
    lea     rcx, [rip + nz_grad2_table]
    mov     eax, edi
    shl     rax, 4                  # 16 bytes per entry (2 doubles)
    movsd   xmm2, qword ptr [rcx + rax]
    movsd   xmm3, qword ptr [rcx + rax + 8]
    mulsd   xmm2, xmm0
    mulsd   xmm3, xmm1
    movsd   xmm0, xmm2
    addsd   xmm0, xmm3
    ret

.global noise_grad3
.type noise_grad3, @function
noise_grad3:
    # edi=hash, xmm0=x, xmm1=y, xmm2=z
    and     edi, 15
    lea     rcx, [rip + nz_grad3_table]
    mov     eax, edi
    imul    rax, rax, 24
    movsd   xmm3, qword ptr [rcx + rax]
    movsd   xmm4, qword ptr [rcx + rax + 8]
    movsd   xmm5, qword ptr [rcx + rax + 16]
    mulsd   xmm3, xmm0
    mulsd   xmm4, xmm1
    mulsd   xmm5, xmm2
    addsd   xmm3, xmm4
    addsd   xmm3, xmm5
    movsd   xmm0, xmm3
    ret

# ---------------------------------------------------------------------------
# perlin2
# locals (rsp-relative):
#   0  x, 8 y, 16 fx, 24 fy, 32 u, 40 v
#   48 g00, 56 g10, 64 g01, 72 g11
#   80 tmp1, 88 tmp2
#   96 A, 100 B, 104 AA, 108 AB, 112 BA, 116 BB
# ---------------------------------------------------------------------------
.global perlin2
.type perlin2, @function
perlin2:
    test    rdi, rdi
    jz      .Lp2_zero
    push    rbx
    push    r12
    sub     rsp, 136
    mov     rbx, rdi
    movsd   qword ptr [rsp + 0], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    # floor x, y
    call    mth_floor_d
    mov     dword ptr [rsp + 120], eax
    movsd   xmm2, qword ptr [rsp + 0]
    mov     eax, dword ptr [rsp + 120]
    cvtsi2sd xmm3, eax
    subsd   xmm2, xmm3
    movsd   qword ptr [rsp + 16], xmm2      # fx
    movsd   xmm0, qword ptr [rsp + 8]
    call    mth_floor_d
    mov     dword ptr [rsp + 124], eax
    movsd   xmm2, qword ptr [rsp + 8]
    mov     eax, dword ptr [rsp + 124]
    cvtsi2sd xmm3, eax
    subsd   xmm2, xmm3
    movsd   qword ptr [rsp + 24], xmm2      # fy
    mov     eax, dword ptr [rsp + 120]
    and     eax, 255
    mov     dword ptr [rsp + 120], eax      # X
    mov     eax, dword ptr [rsp + 124]
    and     eax, 255
    mov     dword ptr [rsp + 124], eax      # Y
    # fade(fx), fade(fy)
    movsd   xmm0, qword ptr [rsp + 16]
    call    noise_fade
    movsd   qword ptr [rsp + 32], xmm0      # u
    movsd   xmm0, qword ptr [rsp + 24]
    call    noise_fade
    movsd   qword ptr [rsp + 40], xmm0      # v
    # hashes
    mov     eax, dword ptr [rsp + 120]
    movzx   eax, byte ptr [rbx + NP_PERM + rax]
    mov     dword ptr [rsp + 96], eax       # A
    mov     ecx, dword ptr [rsp + 120]
    inc     ecx
    movzx   ecx, byte ptr [rbx + NP_PERM + rcx]
    mov     dword ptr [rsp + 100], ecx      # B
    mov     edx, dword ptr [rsp + 124]      # Y
    lea     r8d, [rax + rdx]
    movzx   r8d, byte ptr [rbx + NP_PERM + r8]
    mov     dword ptr [rsp + 104], r8d      # AA
    lea     r8d, [rax + rdx + 1]
    movzx   r8d, byte ptr [rbx + NP_PERM + r8]
    mov     dword ptr [rsp + 108], r8d      # AB
    lea     r8d, [rcx + rdx]
    movzx   r8d, byte ptr [rbx + NP_PERM + r8]
    mov     dword ptr [rsp + 112], r8d      # BA
    lea     r8d, [rcx + rdx + 1]
    movzx   r8d, byte ptr [rbx + NP_PERM + r8]
    mov     dword ptr [rsp + 116], r8d      # BB
    # g00 = grad2(AA, fx, fy)
    mov     edi, dword ptr [rsp + 104]
    movsd   xmm0, qword ptr [rsp + 16]
    movsd   xmm1, qword ptr [rsp + 24]
    call    noise_grad2
    movsd   qword ptr [rsp + 48], xmm0
    # g10 = grad2(BA, fx-1, fy)
    mov     edi, dword ptr [rsp + 112]
    movsd   xmm0, qword ptr [rsp + 16]
    subsd   xmm0, qword ptr [rip + nz_one]
    movsd   xmm1, qword ptr [rsp + 24]
    call    noise_grad2
    movsd   qword ptr [rsp + 56], xmm0
    # g01 = grad2(AB, fx, fy-1)
    mov     edi, dword ptr [rsp + 108]
    movsd   xmm0, qword ptr [rsp + 16]
    movsd   xmm1, qword ptr [rsp + 24]
    subsd   xmm1, qword ptr [rip + nz_one]
    call    noise_grad2
    movsd   qword ptr [rsp + 64], xmm0
    # g11 = grad2(BB, fx-1, fy-1)
    mov     edi, dword ptr [rsp + 116]
    movsd   xmm0, qword ptr [rsp + 16]
    subsd   xmm0, qword ptr [rip + nz_one]
    movsd   xmm1, qword ptr [rsp + 24]
    subsd   xmm1, qword ptr [rip + nz_one]
    call    noise_grad2
    movsd   qword ptr [rsp + 72], xmm0
    # lerp
    movsd   xmm0, qword ptr [rsp + 48]
    movsd   xmm1, qword ptr [rsp + 56]
    movsd   xmm2, qword ptr [rsp + 32]
    call    noise_lerp
    movsd   qword ptr [rsp + 80], xmm0
    movsd   xmm0, qword ptr [rsp + 64]
    movsd   xmm1, qword ptr [rsp + 72]
    movsd   xmm2, qword ptr [rsp + 32]
    call    noise_lerp
    movsd   qword ptr [rsp + 88], xmm0
    movsd   xmm0, qword ptr [rsp + 80]
    movsd   xmm1, qword ptr [rsp + 88]
    movsd   xmm2, qword ptr [rsp + 40]
    call    noise_lerp
    add     rsp, 136
    pop     r12
    pop     rbx
    ret
.Lp2_zero:
    pxor    xmm0, xmm0
    ret

# ---------------------------------------------------------------------------
# perlin3
# locals:
#   0 x, 8 y, 16 z, 24 fx, 32 fy, 40 fz, 48 u, 56 v, 64 w
#   72 fx-1, 80 fy-1, 88 fz-1
#   96 n000,104 n100,112 n010,120 n110,128 n001,136 n101,144 n011,152 n111
#   160 t00, 168 t10, 176 t01, 184 t11
#   192 A,196 B,200 AA,204 AB,208 BA,212 BB
#   216 AA+Z, 220 AA+Z+1, 224 AB+Z, 228 AB+Z+1, 232 BA+Z, 236 BA+Z+1,
#   240 BB+Z, 244 BB+Z+1, 248 X, 252 Y, 256 Z, 260 i, 264 tmp
# total 280
# ---------------------------------------------------------------------------
.global perlin3
.type perlin3, @function
perlin3:
    test    rdi, rdi
    jz      .Lp3_zero
    push    rbx
    push    r12
    sub     rsp, 296
    mov     rbx, rdi
    movsd   qword ptr [rsp + 0], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rsp + 16], xmm2
    call    mth_floor_d
    mov     dword ptr [rsp + 248], eax
    movsd   xmm1, qword ptr [rsp + 0]
    cvtsi2sd xmm2, eax
    subsd   xmm1, xmm2
    movsd   qword ptr [rsp + 24], xmm1
    movsd   xmm0, qword ptr [rsp + 8]
    call    mth_floor_d
    mov     dword ptr [rsp + 252], eax
    movsd   xmm1, qword ptr [rsp + 8]
    cvtsi2sd xmm2, eax
    subsd   xmm1, xmm2
    movsd   qword ptr [rsp + 32], xmm1
    movsd   xmm0, qword ptr [rsp + 16]
    call    mth_floor_d
    mov     dword ptr [rsp + 256], eax
    movsd   xmm1, qword ptr [rsp + 16]
    cvtsi2sd xmm2, eax
    subsd   xmm1, xmm2
    movsd   qword ptr [rsp + 40], xmm1
    and     dword ptr [rsp + 248], 255
    and     dword ptr [rsp + 252], 255
    and     dword ptr [rsp + 256], 255
    # fades
    movsd   xmm0, qword ptr [rsp + 24]
    call    noise_fade
    movsd   qword ptr [rsp + 48], xmm0
    movsd   xmm0, qword ptr [rsp + 32]
    call    noise_fade
    movsd   qword ptr [rsp + 56], xmm0
    movsd   xmm0, qword ptr [rsp + 40]
    call    noise_fade
    movsd   qword ptr [rsp + 64], xmm0
    # frac-1
    movsd   xmm0, qword ptr [rsp + 24]
    subsd   xmm0, qword ptr [rip + nz_one]
    movsd   qword ptr [rsp + 72], xmm0
    movsd   xmm0, qword ptr [rsp + 32]
    subsd   xmm0, qword ptr [rip + nz_one]
    movsd   qword ptr [rsp + 80], xmm0
    movsd   xmm0, qword ptr [rsp + 40]
    subsd   xmm0, qword ptr [rip + nz_one]
    movsd   qword ptr [rsp + 88], xmm0
    # hashes
    mov     eax, dword ptr [rsp + 248]
    movzx   eax, byte ptr [rbx + NP_PERM + rax]
    mov     dword ptr [rsp + 192], eax      # A
    mov     ecx, dword ptr [rsp + 248]
    inc     ecx
    movzx   ecx, byte ptr [rbx + NP_PERM + rcx]
    mov     dword ptr [rsp + 196], ecx      # B
    mov     edx, dword ptr [rsp + 252]      # Y
    lea     r8d, [rax + rdx]
    movzx   r9d, byte ptr [rbx + NP_PERM + r8]
    mov     dword ptr [rsp + 200], r9d      # AA
    lea     r10d, [r8 + 1]
    movzx   r10d, byte ptr [rbx + NP_PERM + r10]
    mov     dword ptr [rsp + 204], r10d     # AB
    lea     r8d, [rcx + rdx]
    movzx   r11d, byte ptr [rbx + NP_PERM + r8]
    mov     dword ptr [rsp + 208], r11d     # BA
    lea     r10d, [r8 + 1]
    movzx   r10d, byte ptr [rbx + NP_PERM + r10]
    mov     dword ptr [rsp + 212], r10d     # BB
    mov     edx, dword ptr [rsp + 256]      # Z
    # 8 corner hashes
    mov     eax, r9d
    add     eax, edx
    movzx   eax, byte ptr [rbx + NP_PERM + rax]
    mov     dword ptr [rsp + 216], eax
    mov     eax, r9d
    add     eax, edx
    inc     eax
    movzx   eax, byte ptr [rbx + NP_PERM + rax]
    mov     dword ptr [rsp + 220], eax
    mov     eax, dword ptr [rsp + 204]
    add     eax, edx
    movzx   eax, byte ptr [rbx + NP_PERM + rax]
    mov     dword ptr [rsp + 224], eax
    mov     eax, dword ptr [rsp + 204]
    add     eax, edx
    inc     eax
    movzx   eax, byte ptr [rbx + NP_PERM + rax]
    mov     dword ptr [rsp + 228], eax
    mov     eax, r11d
    add     eax, edx
    movzx   eax, byte ptr [rbx + NP_PERM + rax]
    mov     dword ptr [rsp + 232], eax
    mov     eax, r11d
    add     eax, edx
    inc     eax
    movzx   eax, byte ptr [rbx + NP_PERM + rax]
    mov     dword ptr [rsp + 236], eax
    mov     eax, dword ptr [rsp + 212]
    add     eax, edx
    movzx   eax, byte ptr [rbx + NP_PERM + rax]
    mov     dword ptr [rsp + 240], eax
    mov     eax, dword ptr [rsp + 212]
    add     eax, edx
    inc     eax
    movzx   eax, byte ptr [rbx + NP_PERM + rax]
    mov     dword ptr [rsp + 244], eax
    # n000 = grad3(hash216, fx, fy, fz)
    mov     edi, dword ptr [rsp + 216]
    movsd   xmm0, qword ptr [rsp + 24]
    movsd   xmm1, qword ptr [rsp + 32]
    movsd   xmm2, qword ptr [rsp + 40]
    call    noise_grad3
    movsd   qword ptr [rsp + 96], xmm0
    # n100 = grad3(232, fx-1, fy, fz)
    mov     edi, dword ptr [rsp + 232]
    movsd   xmm0, qword ptr [rsp + 72]
    movsd   xmm1, qword ptr [rsp + 32]
    movsd   xmm2, qword ptr [rsp + 40]
    call    noise_grad3
    movsd   qword ptr [rsp + 104], xmm0
    # n010 = grad3(224, fx, fy-1, fz)
    mov     edi, dword ptr [rsp + 224]
    movsd   xmm0, qword ptr [rsp + 24]
    movsd   xmm1, qword ptr [rsp + 80]
    movsd   xmm2, qword ptr [rsp + 40]
    call    noise_grad3
    movsd   qword ptr [rsp + 112], xmm0
    # n110 = grad3(240, fx-1, fy-1, fz)
    mov     edi, dword ptr [rsp + 240]
    movsd   xmm0, qword ptr [rsp + 72]
    movsd   xmm1, qword ptr [rsp + 80]
    movsd   xmm2, qword ptr [rsp + 40]
    call    noise_grad3
    movsd   qword ptr [rsp + 120], xmm0
    # n001 = grad3(220, fx, fy, fz-1)
    mov     edi, dword ptr [rsp + 220]
    movsd   xmm0, qword ptr [rsp + 24]
    movsd   xmm1, qword ptr [rsp + 32]
    movsd   xmm2, qword ptr [rsp + 88]
    call    noise_grad3
    movsd   qword ptr [rsp + 128], xmm0
    # n101 = grad3(236, fx-1, fy, fz-1)
    mov     edi, dword ptr [rsp + 236]
    movsd   xmm0, qword ptr [rsp + 72]
    movsd   xmm1, qword ptr [rsp + 32]
    movsd   xmm2, qword ptr [rsp + 88]
    call    noise_grad3
    movsd   qword ptr [rsp + 136], xmm0
    # n011 = grad3(228, fx, fy-1, fz-1)
    mov     edi, dword ptr [rsp + 228]
    movsd   xmm0, qword ptr [rsp + 24]
    movsd   xmm1, qword ptr [rsp + 80]
    movsd   xmm2, qword ptr [rsp + 88]
    call    noise_grad3
    movsd   qword ptr [rsp + 144], xmm0
    # n111 = grad3(244, fx-1, fy-1, fz-1)
    mov     edi, dword ptr [rsp + 244]
    movsd   xmm0, qword ptr [rsp + 72]
    movsd   xmm1, qword ptr [rsp + 80]
    movsd   xmm2, qword ptr [rsp + 88]
    call    noise_grad3
    movsd   qword ptr [rsp + 152], xmm0
    # interpolate along X
    movsd   xmm0, qword ptr [rsp + 96]
    movsd   xmm1, qword ptr [rsp + 104]
    movsd   xmm2, qword ptr [rsp + 48]
    call    noise_lerp
    movsd   qword ptr [rsp + 160], xmm0      # t00
    movsd   xmm0, qword ptr [rsp + 112]
    movsd   xmm1, qword ptr [rsp + 120]
    movsd   xmm2, qword ptr [rsp + 48]
    call    noise_lerp
    movsd   qword ptr [rsp + 168], xmm0      # t10
    movsd   xmm0, qword ptr [rsp + 128]
    movsd   xmm1, qword ptr [rsp + 136]
    movsd   xmm2, qword ptr [rsp + 48]
    call    noise_lerp
    movsd   qword ptr [rsp + 176], xmm0      # t01
    movsd   xmm0, qword ptr [rsp + 144]
    movsd   xmm1, qword ptr [rsp + 152]
    movsd   xmm2, qword ptr [rsp + 48]
    call    noise_lerp
    movsd   qword ptr [rsp + 184], xmm0      # t11
    # interpolate along Y
    movsd   xmm0, qword ptr [rsp + 160]
    movsd   xmm1, qword ptr [rsp + 168]
    movsd   xmm2, qword ptr [rsp + 56]
    call    noise_lerp
    movsd   qword ptr [rsp + 96], xmm0
    movsd   xmm0, qword ptr [rsp + 176]
    movsd   xmm1, qword ptr [rsp + 184]
    movsd   xmm2, qword ptr [rsp + 56]
    call    noise_lerp
    movsd   qword ptr [rsp + 104], xmm0
    # interpolate along Z
    movsd   xmm0, qword ptr [rsp + 96]
    movsd   xmm1, qword ptr [rsp + 104]
    movsd   xmm2, qword ptr [rsp + 64]
    call    noise_lerp
    add     rsp, 296
    pop     r12
    pop     rbx
    ret
.Lp3_zero:
    pxor    xmm0, xmm0
    ret

# ---------------------------------------------------------------------------
# fbm2(rdi=perm, xmm0=x, xmm1=y, esi=octaves, xmm2=lacunarity, xmm3=persistence)
# locals: 0 x, 8 y, 16 lac, 24 pers, 32 amp, 40 sum, 48 freq
# ---------------------------------------------------------------------------
.global fbm2
.type fbm2, @function
fbm2:
    test    rdi, rdi
    jz      .Lf2_zero
    test    esi, esi
    jle     .Lf2_zero
    push    rbx
    push    r12
    push    r13
    sub     rsp, 80
    mov     rbx, rdi
    mov     r12d, esi
    movsd   qword ptr [rsp + 0], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rsp + 16], xmm2
    movsd   qword ptr [rsp + 24], xmm3
    movsd   xmm0, qword ptr [rip + nz_one]
    movsd   qword ptr [rsp + 32], xmm0      # amp
    pxor    xmm0, xmm0
    movsd   qword ptr [rsp + 40], xmm0      # sum
    xor     r13d, r13d
.Lf2_loop:
    cmp     r13d, r12d
    jge     .Lf2_done
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rsp + 0]
    movsd   xmm1, qword ptr [rsp + 8]
    call    perlin2
    mulsd   xmm0, qword ptr [rsp + 32]
    addsd   xmm0, qword ptr [rsp + 40]
    movsd   qword ptr [rsp + 40], xmm0
    # x *= lac, y *= lac, amp *= pers
    movsd   xmm0, qword ptr [rsp + 0]
    mulsd   xmm0, qword ptr [rsp + 16]
    movsd   qword ptr [rsp + 0], xmm0
    movsd   xmm0, qword ptr [rsp + 8]
    mulsd   xmm0, qword ptr [rsp + 16]
    movsd   qword ptr [rsp + 8], xmm0
    movsd   xmm0, qword ptr [rsp + 32]
    mulsd   xmm0, qword ptr [rsp + 24]
    movsd   qword ptr [rsp + 32], xmm0
    inc     r13d
    jmp     .Lf2_loop
.Lf2_done:
    movsd   xmm0, qword ptr [rsp + 40]
    add     rsp, 80
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lf2_zero:
    pxor    xmm0, xmm0
    ret

# ---------------------------------------------------------------------------
# fbm3(rdi=perm, xmm0=x, xmm1=y, xmm2=z, esi=octaves, xmm3=lac, xmm4=pers)
# locals: 0 x, 8 y, 16 z, 24 lac, 32 pers, 40 amp, 48 sum
# ---------------------------------------------------------------------------
.global fbm3
.type fbm3, @function
fbm3:
    test    rdi, rdi
    jz      .Lf3_zero
    test    esi, esi
    jle     .Lf3_zero
    push    rbx
    push    r12
    push    r13
    sub     rsp, 80
    mov     rbx, rdi
    mov     r12d, esi
    movsd   qword ptr [rsp + 0], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rsp + 16], xmm2
    movsd   qword ptr [rsp + 24], xmm3
    movsd   qword ptr [rsp + 32], xmm4
    movsd   xmm0, qword ptr [rip + nz_one]
    movsd   qword ptr [rsp + 40], xmm0
    pxor    xmm0, xmm0
    movsd   qword ptr [rsp + 48], xmm0
    xor     r13d, r13d
.Lf3_loop:
    cmp     r13d, r12d
    jge     .Lf3_done
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rsp + 0]
    movsd   xmm1, qword ptr [rsp + 8]
    movsd   xmm2, qword ptr [rsp + 16]
    call    perlin3
    mulsd   xmm0, qword ptr [rsp + 40]
    addsd   xmm0, qword ptr [rsp + 48]
    movsd   qword ptr [rsp + 48], xmm0
    movsd   xmm0, qword ptr [rsp + 0]
    mulsd   xmm0, qword ptr [rsp + 24]
    movsd   qword ptr [rsp + 0], xmm0
    movsd   xmm0, qword ptr [rsp + 8]
    mulsd   xmm0, qword ptr [rsp + 24]
    movsd   qword ptr [rsp + 8], xmm0
    movsd   xmm0, qword ptr [rsp + 16]
    mulsd   xmm0, qword ptr [rsp + 24]
    movsd   qword ptr [rsp + 16], xmm0
    movsd   xmm0, qword ptr [rsp + 40]
    mulsd   xmm0, qword ptr [rsp + 32]
    movsd   qword ptr [rsp + 40], xmm0
    inc     r13d
    jmp     .Lf3_loop
.Lf3_done:
    movsd   xmm0, qword ptr [rsp + 48]
    add     rsp, 80
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lf3_zero:
    pxor    xmm0, xmm0
    ret

.global noise_value_2d
.type noise_value_2d, @function
noise_value_2d:
    movsd   xmm2, qword ptr [rip + nz_two]
    movsd   xmm3, qword ptr [rip + nz_half]
    jmp     fbm2

.section .note.GNU-stack,"",@progbits
