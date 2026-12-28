.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 20 - 4x4 double-precision matrix toolkit (row-major)
#
# Matrix layout: 16 IEEE-754 doubles, row-major:
#   [ m0  m1  m2  m3
#     m4  m5  m6  m7
#     m8  m9 m10 m11
#    m12 m13 m14 m15 ]
# Points are column vectors; clip = M * [x y z w]^T.
#
# API:
#   mat4_zero(rdi=out)
#   mat4_identity(rdi=out)
#   mat4_copy(rdi=out, rsi=src)
#   mat4_transpose(rdi=out, rsi=src)
#   mat4_mul(rdi=out, rsi=a, rdx=b)             out = a * b (alias safe)
#   mat4_translate(rdi=out, xmm0=x,xmm1=y,xmm2=z)
#   mat4_scale(rdi=out, xmm0=sx,xmm1=sy,xmm2=sz)
#   mat4_rotate_x(rdi=out, xmm0=radians)
#   mat4_rotate_y(rdi=out, xmm0=radians)
#   mat4_rotate_z(rdi=out, xmm0=radians)
#   mat4_perspective(rdi=out, xmm0=fovyRad, xmm1=aspect,
#                    xmm2=near, xmm3=far)
#   mat4_look_at(rdi=out, rsi=eye3, rdx=target3, rcx=up3)
#   mat4_transform_point(rdi=m, rsi=in3, rdx=out4)   w = 1
#   mat4_transform_dir(rdi=m, rsi=in3, rdx=out3)     w = 0
#   mat4_transform_vec4(rdi=m, rsi=in4, rdx=out4)
#   mat4_nearly_equal(rdi=a, rsi=b, xmm0=eps) -> eax 0/1
#
# All functions are leaf-ish; no global state and no dynamic allocation.
# ---------------------------------------------------------------------------

.section .text

# helper: double sin/cos wrappers around mth_sin/mth_cos (which return f32)
.type m4_sin, @function
m4_sin:
    sub     rsp, 8
    call    mth_sin
    cvtss2sd xmm0, xmm0
    add     rsp, 8
    ret

.type m4_cos, @function
m4_cos:
    sub     rsp, 8
    call    mth_cos
    cvtss2sd xmm0, xmm0
    add     rsp, 8
    ret

# ---------------------------------------------------------------------------
.global mat4_zero
.type mat4_zero, @function
mat4_zero:
    test    rdi, rdi
    jz      .Lm4z_ret
    xor     eax, eax
    mov     ecx, 16
.Lm4z_loop:
    mov     qword ptr [rdi + rax*8], 0
    inc     eax
    cmp     eax, ecx
    jb      .Lm4z_loop
.Lm4z_ret:
    ret

# ---------------------------------------------------------------------------
.global mat4_identity
.type mat4_identity, @function
mat4_identity:
    test    rdi, rdi
    jz      .Lm4i_ret
    xor     eax, eax
    mov     ecx, 16
.Lm4i_zero:
    mov     qword ptr [rdi + rax*8], 0
    inc     eax
    cmp     eax, ecx
    jb      .Lm4i_zero
    mov     rax, 0x3ff0000000000000     # 1.0
    mov     qword ptr [rdi + 0], rax
    mov     qword ptr [rdi + 40], rax
    mov     qword ptr [rdi + 80], rax
    mov     qword ptr [rdi + 120], rax
.Lm4i_ret:
    ret

# ---------------------------------------------------------------------------
.global mat4_copy
.type mat4_copy, @function
mat4_copy:
    test    rdi, rdi
    jz      .Lm4c_ret
    test    rsi, rsi
    jz      .Lm4c_ret
    xor     eax, eax
.Lm4c_loop:
    mov     rdx, qword ptr [rsi + rax*8]
    mov     qword ptr [rdi + rax*8], rdx
    inc     eax
    cmp     eax, 16
    jb      .Lm4c_loop
.Lm4c_ret:
    ret

# ---------------------------------------------------------------------------
.global mat4_transpose
.type mat4_transpose, @function
mat4_transpose:
    test    rdi, rdi
    jz      .Lm4t_ret
    test    rsi, rsi
    jz      .Lm4t_ret
    sub     rsp, 136
    xor     ecx, ecx                    # row
.Lm4t_row:
    xor     edx, edx                    # col
.Lm4t_col:
    mov     eax, ecx
    shl     eax, 2
    add     eax, edx                    # src index row*4+col
    mov     r8, qword ptr [rsi + rax*8]
    mov     r9d, edx
    shl     r9d, 2
    add     r9d, ecx                    # dst index col*4+row
    mov     qword ptr [rsp + r9*8], r8
    inc     edx
    cmp     edx, 4
    jb      .Lm4t_col
    inc     ecx
    cmp     ecx, 4
    jb      .Lm4t_row
    xor     eax, eax
.Lm4t_copy:
    mov     rdx, qword ptr [rsp + rax*8]
    mov     qword ptr [rdi + rax*8], rdx
    inc     eax
    cmp     eax, 16
    jb      .Lm4t_copy
    add     rsp, 136
.Lm4t_ret:
    ret

# ---------------------------------------------------------------------------
# mat4_mul(out, a, b)  row-major C = A * B
# ---------------------------------------------------------------------------
.global mat4_mul
.type mat4_mul, @function
mat4_mul:
    test    rdi, rdi
    jz      .Lm4m_ret
    test    rsi, rsi
    jz      .Lm4m_ret
    test    rdx, rdx
    jz      .Lm4m_ret
    push    rbp
    mov     rbp, rsp
    sub     rsp, 176                    # 128 temp + 16 locals + align
    mov     qword ptr [rsp + 128], rdi  # out
    mov     qword ptr [rsp + 136], rdx  # b
    xor     ecx, ecx                    # i
.Lm4m_i:
    xor     r8d, r8d                    # j
.Lm4m_j:
    # xmm0 = A[i][0]*B[0][j] + ... + A[i][3]*B[3][j]
    mov     eax, ecx
    shl     eax, 5                      # i*32 bytes
    mov     r9d, r8d
    shl     r9d, 3                      # j*8
    mov     r10, qword ptr [rsp + 136]  # b
    movsd   xmm0, qword ptr [rsi + rax]
    mulsd   xmm0, qword ptr [r10 + r9]
    movsd   xmm1, qword ptr [rsi + rax + 8]
    mulsd   xmm1, qword ptr [r10 + r9 + 32]
    addsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rsi + rax + 16]
    mulsd   xmm1, qword ptr [r10 + r9 + 64]
    addsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rsi + rax + 24]
    mulsd   xmm1, qword ptr [r10 + r9 + 96]
    addsd   xmm0, xmm1
    mov     eax, ecx
    shl     eax, 2
    add     eax, r8d
    movsd   qword ptr [rsp + rax*8], xmm0
    inc     r8d
    cmp     r8d, 4
    jb      .Lm4m_j
    inc     ecx
    cmp     ecx, 4
    jb      .Lm4m_i
    mov     rdi, qword ptr [rsp + 128]
    xor     eax, eax
.Lm4m_copy:
    mov     rdx, qword ptr [rsp + rax*8]
    mov     qword ptr [rdi + rax*8], rdx
    inc     eax
    cmp     eax, 16
    jb      .Lm4m_copy
    leave
.Lm4m_ret:
    ret

# ---------------------------------------------------------------------------
.global mat4_translate
.type mat4_translate, @function
mat4_translate:
    test    rdi, rdi
    jz      .Lm4tr_ret
    push    rbx
    mov     rbx, rdi
    movsd   qword ptr [rsp - 8], xmm0
    movsd   qword ptr [rsp - 16], xmm1
    movsd   qword ptr [rsp - 24], xmm2
    sub     rsp, 32
    call    mat4_identity
    movsd   xmm0, qword ptr [rsp + 24]
    movsd   qword ptr [rbx + 24], xmm0
    movsd   xmm0, qword ptr [rsp + 16]
    movsd   qword ptr [rbx + 56], xmm0
    movsd   xmm0, qword ptr [rsp + 8]
    movsd   qword ptr [rbx + 88], xmm0
    add     rsp, 32
    pop     rbx
.Lm4tr_ret:
    ret

# ---------------------------------------------------------------------------
.global mat4_scale
.type mat4_scale, @function
mat4_scale:
    test    rdi, rdi
    jz      .Lm4sc_ret
    push    rbx
    mov     rbx, rdi
    sub     rsp, 32
    movsd   qword ptr [rsp], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rsp + 16], xmm2
    call    mat4_identity
    movsd   xmm0, qword ptr [rsp]
    movsd   qword ptr [rbx + 0], xmm0
    movsd   xmm0, qword ptr [rsp + 8]
    movsd   qword ptr [rbx + 40], xmm0
    movsd   xmm0, qword ptr [rsp + 16]
    movsd   qword ptr [rbx + 80], xmm0
    add     rsp, 32
    pop     rbx
.Lm4sc_ret:
    ret

# ---------------------------------------------------------------------------
# mat4_rotate_x(out, rad)
# [1 0 0 0; 0 c -s 0; 0 s c 0; 0 0 0 1]
# ---------------------------------------------------------------------------
.global mat4_rotate_x
.type mat4_rotate_x, @function
mat4_rotate_x:
    test    rdi, rdi
    jz      .Lm4rx_ret
    push    rbx
    sub     rsp, 16
    mov     rbx, rdi
    movsd   qword ptr [rsp], xmm0
    call    m4_sin
    movsd   qword ptr [rsp + 8], xmm0    # s
    mov     rdi, rbx
    call    mat4_identity
    movsd   xmm0, qword ptr [rsp]
    call    m4_cos                          # c
    movsd   xmm1, qword ptr [rsp + 8]    # s
    movsd   qword ptr [rbx + 40], xmm0   # m5 = c
    movsd   qword ptr [rbx + 80], xmm0   # m10 = c
    xorpd   xmm2, xmm2
    subsd   xmm2, xmm1                   # -s
    movsd   qword ptr [rbx + 48], xmm2   # m6 = -s
    movsd   qword ptr [rbx + 72], xmm1   # m9 = s
    add     rsp, 16
    pop     rbx
.Lm4rx_ret:
    ret

# ---------------------------------------------------------------------------
# mat4_rotate_y(out, rad)
# [ c 0 s 0; 0 1 0 0; -s 0 c 0; 0 0 0 1]
# ---------------------------------------------------------------------------
.global mat4_rotate_y
.type mat4_rotate_y, @function
mat4_rotate_y:
    test    rdi, rdi
    jz      .Lm4ry_ret
    push    rbx
    sub     rsp, 16
    mov     rbx, rdi
    movsd   qword ptr [rsp], xmm0
    call    m4_sin
    movsd   qword ptr [rsp + 8], xmm0    # s
    mov     rdi, rbx
    call    mat4_identity
    movsd   xmm0, qword ptr [rsp]
    call    m4_cos
    movsd   xmm1, qword ptr [rsp + 8]
    movsd   qword ptr [rbx + 0], xmm0    # m0 = c
    movsd   qword ptr [rbx + 10 * 8], xmm0 # m10 = c
    movsd   qword ptr [rbx + 2 * 8], xmm1  # m2 = s
    xorpd   xmm2, xmm2
    subsd   xmm2, xmm1
    movsd   qword ptr [rbx + 8 * 8], xmm2  # m8 = -s
    add     rsp, 16
    pop     rbx
.Lm4ry_ret:
    ret

# ---------------------------------------------------------------------------
# mat4_rotate_z(out, rad)
# [ c -s 0 0; s c 0 0; 0 0 1 0; 0 0 0 1]
# ---------------------------------------------------------------------------
.global mat4_rotate_z
.type mat4_rotate_z, @function
mat4_rotate_z:
    test    rdi, rdi
    jz      .Lm4rz_ret
    push    rbx
    sub     rsp, 16
    mov     rbx, rdi
    movsd   qword ptr [rsp], xmm0
    call    m4_sin
    movsd   qword ptr [rsp + 8], xmm0
    mov     rdi, rbx
    call    mat4_identity
    movsd   xmm0, qword ptr [rsp]
    call    m4_cos
    movsd   xmm1, qword ptr [rsp + 8]
    movsd   qword ptr [rbx + 0], xmm0
    movsd   qword ptr [rbx + 40], xmm0
    xorpd   xmm2, xmm2
    subsd   xmm2, xmm1
    movsd   qword ptr [rbx + 8], xmm2
    movsd   qword ptr [rbx + 32], xmm1
    add     rsp, 16
    pop     rbx
.Lm4rz_ret:
    ret

# ---------------------------------------------------------------------------
# mat4_perspective(out, fovyRad, aspect, near, far)
# ---------------------------------------------------------------------------
.global mat4_perspective
.type mat4_perspective, @function
mat4_perspective:
    test    rdi, rdi
    jz      .Lm4p_ret
    push    rbx
    sub     rsp, 64
    mov     rbx, rdi
    movsd   qword ptr [rsp], xmm0        # fovy
    movsd   qword ptr [rsp + 8], xmm1    # aspect
    movsd   qword ptr [rsp + 16], xmm2   # near
    movsd   qword ptr [rsp + 24], xmm3   # far
    # half = fovy * 0.5, sin(half), cos(half)
    mulsd   xmm0, qword ptr [rip + m4_half]
    movsd   qword ptr [rsp + 32], xmm0
    call    m4_sin
    movsd   qword ptr [rsp + 40], xmm0   # s
    movsd   xmm0, qword ptr [rsp + 32]
    call    m4_cos
    divsd   xmm0, qword ptr [rsp + 40]   # f = cos / sin
    movsd   qword ptr [rsp + 48], xmm0   # f
    mov     rdi, rbx
    call    mat4_zero
    movsd   xmm0, qword ptr [rsp + 48]   # f
    divsd   xmm0, qword ptr [rsp + 8]    # f / aspect
    movsd   qword ptr [rbx + 0], xmm0
    movsd   xmm0, qword ptr [rsp + 48]
    movsd   qword ptr [rbx + 40], xmm0   # m5 = f
    movsd   xmm1, qword ptr [rsp + 24]   # far
    movsd   xmm2, qword ptr [rsp + 16]   # near
    movsd   xmm3, xmm1
    addsd   xmm3, xmm2                   # far + near
    movsd   xmm4, xmm2
    subsd   xmm4, xmm1                   # near - far
    divsd   xmm3, xmm4
    movsd   qword ptr [rbx + 80], xmm3   # m10 = A
    movsd   xmm5, xmm1
    mulsd   xmm5, xmm2
    addsd   xmm5, xmm5
    divsd   xmm5, xmm4
    movsd   qword ptr [rbx + 88], xmm5   # m11 = B
    mov     rax, 0xbff0000000000000      # -1.0
    mov     qword ptr [rbx + 112], rax   # m14 = -1
    add     rsp, 64
    pop     rbx
.Lm4p_ret:
    ret

.section .rodata
.align 8
m4_half: .double 0.5
m4_one:  .double 1.0

.section .text

# ---------------------------------------------------------------------------
# mat4_look_at(out, eye3*, target3*, up3*)
# ---------------------------------------------------------------------------
.global mat4_look_at
.type mat4_look_at, @function
mat4_look_at:
    test    rdi, rdi
    jz      .Lm4la_ret
    test    rsi, rsi
    jz      .Lm4la_ret
    test    rdx, rdx
    jz      .Lm4la_ret
    test    rcx, rcx
    jz      .Lm4la_ret
    push    rbp
    mov     rbp, rsp
    sub     rsp, 128
    mov     qword ptr [rbp - 8], rdi     # out
    mov     qword ptr [rbp - 16], rsi    # eye
    # f = normalize(target - eye), store at rsp+0..23
    movsd   xmm0, qword ptr [rdx]
    subsd   xmm0, qword ptr [rsi]
    movsd   qword ptr [rsp], xmm0
    movsd   xmm0, qword ptr [rdx + 8]
    subsd   xmm0, qword ptr [rsi + 8]
    movsd   qword ptr [rsp + 8], xmm0
    movsd   xmm0, qword ptr [rdx + 16]
    subsd   xmm0, qword ptr [rsi + 16]
    movsd   qword ptr [rsp + 16], xmm0
    mov     rdi, rsp
    call    m4_normalize3
    # s = normalize(cross(f, up)), store rsp+24..47
    movsd   xmm0, qword ptr [rsp + 8]    # f.y
    mulsd   xmm0, qword ptr [rcx + 16]   # up.z
    movsd   xmm1, qword ptr [rsp + 16]   # f.z
    mulsd   xmm1, qword ptr [rcx + 8]    # up.y
    subsd   xmm0, xmm1
    movsd   qword ptr [rsp + 24], xmm0
    movsd   xmm0, qword ptr [rsp + 16]
    mulsd   xmm0, qword ptr [rcx]        # up.x
    movsd   xmm1, qword ptr [rsp]
    mulsd   xmm1, qword ptr [rcx + 16]
    subsd   xmm0, xmm1
    movsd   qword ptr [rsp + 32], xmm0
    movsd   xmm0, qword ptr [rsp]
    mulsd   xmm0, qword ptr [rcx + 8]
    movsd   xmm1, qword ptr [rsp + 8]
    mulsd   xmm1, qword ptr [rcx]
    subsd   xmm0, xmm1
    movsd   qword ptr [rsp + 40], xmm0
    lea     rdi, [rsp + 24]
    call    m4_normalize3
    # u = cross(s, f), store rsp+48..71
    movsd   xmm0, qword ptr [rsp + 32]
    mulsd   xmm0, qword ptr [rsp + 16]
    movsd   xmm1, qword ptr [rsp + 40]
    mulsd   xmm1, qword ptr [rsp + 8]
    subsd   xmm0, xmm1
    movsd   qword ptr [rsp + 48], xmm0
    movsd   xmm0, qword ptr [rsp + 40]
    mulsd   xmm0, qword ptr [rsp]
    movsd   xmm1, qword ptr [rsp + 24]
    mulsd   xmm1, qword ptr [rsp + 16]
    subsd   xmm0, xmm1
    movsd   qword ptr [rsp + 56], xmm0
    movsd   xmm0, qword ptr [rsp + 24]
    mulsd   xmm0, qword ptr [rsp + 8]
    movsd   xmm1, qword ptr [rsp + 32]
    mulsd   xmm1, qword ptr [rsp]
    subsd   xmm0, xmm1
    movsd   qword ptr [rsp + 64], xmm0
    mov     rdi, qword ptr [rbp - 8]
    call    mat4_identity
    mov     rdi, qword ptr [rbp - 8]
    # rows 0..2
    movsd   xmm0, qword ptr [rsp + 24]
    movsd   qword ptr [rdi + 0], xmm0
    movsd   xmm0, qword ptr [rsp + 32]
    movsd   qword ptr [rdi + 8], xmm0
    movsd   xmm0, qword ptr [rsp + 40]
    movsd   qword ptr [rdi + 16], xmm0
    movsd   xmm0, qword ptr [rsp + 48]
    movsd   qword ptr [rdi + 32], xmm0
    movsd   xmm0, qword ptr [rsp + 56]
    movsd   qword ptr [rdi + 40], xmm0
    movsd   xmm0, qword ptr [rsp + 64]
    movsd   qword ptr [rdi + 48], xmm0
    movsd   xmm0, qword ptr [rsp + 0]
    xorpd   xmm1, xmm1
    subsd   xmm1, xmm0
    movsd   qword ptr [rdi + 64], xmm1
    movsd   xmm0, qword ptr [rsp + 8]
    xorpd   xmm1, xmm1
    subsd   xmm1, xmm0
    movsd   qword ptr [rdi + 72], xmm1
    movsd   xmm0, qword ptr [rsp + 16]
    xorpd   xmm1, xmm1
    subsd   xmm1, xmm0
    movsd   qword ptr [rdi + 80], xmm1
    mov     r8, qword ptr [rbp - 16]     # eye
    # m3 = -dot(s, eye), m7 = -dot(u, eye), m11 = dot(f, eye)
    movsd   xmm0, qword ptr [rsp + 24]
    mulsd   xmm0, qword ptr [r8]
    movsd   xmm1, qword ptr [rsp + 32]
    mulsd   xmm1, qword ptr [r8 + 8]
    addsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rsp + 40]
    mulsd   xmm1, qword ptr [r8 + 16]
    addsd   xmm0, xmm1
    xorpd   xmm2, xmm2
    subsd   xmm2, xmm0
    movsd   qword ptr [rdi + 24], xmm2
    movsd   xmm0, qword ptr [rsp + 48]
    mulsd   xmm0, qword ptr [r8]
    movsd   xmm1, qword ptr [rsp + 56]
    mulsd   xmm1, qword ptr [r8 + 8]
    addsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rsp + 64]
    mulsd   xmm1, qword ptr [r8 + 16]
    addsd   xmm0, xmm1
    xorpd   xmm2, xmm2
    subsd   xmm2, xmm0
    movsd   qword ptr [rdi + 56], xmm2
    movsd   xmm0, qword ptr [rsp]
    mulsd   xmm0, qword ptr [r8]
    movsd   xmm1, qword ptr [rsp + 8]
    mulsd   xmm1, qword ptr [r8 + 8]
    addsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rsp + 16]
    mulsd   xmm1, qword ptr [r8 + 16]
    addsd   xmm0, xmm1
    movsd   qword ptr [rdi + 88], xmm0
    leave
.Lm4la_ret:
    ret

# local normalize3(rdi=ptr3): len = sqrt(x^2+y^2+z^2); if len>0 divide.
.type m4_normalize3, @function
m4_normalize3:
    movsd   xmm0, qword ptr [rdi]
    mulsd   xmm0, xmm0
    movsd   xmm1, qword ptr [rdi + 8]
    mulsd   xmm1, xmm1
    addsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rdi + 16]
    mulsd   xmm1, xmm1
    addsd   xmm0, xmm1
    sqrtsd  xmm0, xmm0
    ucomisd xmm0, qword ptr [rip + m4_eps]
    jbe     .Lm4n3_zero
    movsd   xmm1, qword ptr [rdi]
    divsd   xmm1, xmm0
    movsd   qword ptr [rdi], xmm1
    movsd   xmm1, qword ptr [rdi + 8]
    divsd   xmm1, xmm0
    movsd   qword ptr [rdi + 8], xmm1
    movsd   xmm1, qword ptr [rdi + 16]
    divsd   xmm1, xmm0
    movsd   qword ptr [rdi + 16], xmm1
    ret
.Lm4n3_zero:
    movsd   qword ptr [rdi], xmm0
    movsd   qword ptr [rdi + 8], xmm0
    movsd   qword ptr [rdi + 16], xmm0
    ret

.section .rodata
.align 8
m4_eps: .double 0.0000000001
.section .text

# ---------------------------------------------------------------------------
# mat4_transform_vec4(rdi=m, rsi=in4, rdx=out4)
# ---------------------------------------------------------------------------
.global mat4_transform_vec4
.type mat4_transform_vec4, @function
mat4_transform_vec4:
    test    rdi, rdi
    jz      .Lm4tv_ret
    test    rsi, rsi
    jz      .Lm4tv_ret
    test    rdx, rdx
    jz      .Lm4tv_ret
    movsd   xmm4, qword ptr [rsi]
    movsd   xmm5, qword ptr [rsi + 8]
    movsd   xmm6, qword ptr [rsi + 16]
    movsd   xmm7, qword ptr [rsi + 24]
    xor     ecx, ecx
.Lm4tv_row:
    mov     rax, rcx
    shl     rax, 5
    movsd   xmm0, qword ptr [rdi + rax]
    mulsd   xmm0, xmm4
    movsd   xmm1, qword ptr [rdi + rax + 8]
    mulsd   xmm1, xmm5
    addsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rdi + rax + 16]
    mulsd   xmm1, xmm6
    addsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rdi + rax + 24]
    mulsd   xmm1, xmm7
    addsd   xmm0, xmm1
    movsd   qword ptr [rdx + rcx*8], xmm0
    inc     ecx
    cmp     ecx, 4
    jb      .Lm4tv_row
.Lm4tv_ret:
    ret

# ---------------------------------------------------------------------------
# mat4_transform_point(rdi=m, rsi=in3, rdx=out4)
# ---------------------------------------------------------------------------
.global mat4_transform_point
.type mat4_transform_point, @function
mat4_transform_point:
    test    rdi, rdi
    jz      .Lm4tp_ret
    test    rsi, rsi
    jz      .Lm4tp_ret
    test    rdx, rdx
    jz      .Lm4tp_ret
    sub     rsp, 40
    mov     rax, qword ptr [rsi]
    mov     qword ptr [rsp], rax
    mov     rax, qword ptr [rsi + 8]
    mov     qword ptr [rsp + 8], rax
    mov     rax, qword ptr [rsi + 16]
    mov     qword ptr [rsp + 16], rax
    mov     rax, 0x3ff0000000000000
    mov     qword ptr [rsp + 24], rax
    mov     rsi, rsp
    call    mat4_transform_vec4
    add     rsp, 40
.Lm4tp_ret:
    ret

# ---------------------------------------------------------------------------
# mat4_transform_dir(rdi=m, rsi=in3, rdx=out3)  (w=0, drops .w)
# ---------------------------------------------------------------------------
.global mat4_transform_dir
.type mat4_transform_dir, @function
mat4_transform_dir:
    test    rdi, rdi
    jz      .Lm4td_ret
    test    rsi, rsi
    jz      .Lm4td_ret
    test    rdx, rdx
    jz      .Lm4td_ret
    sub     rsp, 104
    mov     qword ptr [rsp + 64], rdx    # out3
    mov     rax, qword ptr [rsi]
    mov     qword ptr [rsp], rax
    mov     rax, qword ptr [rsi + 8]
    mov     qword ptr [rsp + 8], rax
    mov     rax, qword ptr [rsi + 16]
    mov     qword ptr [rsp + 16], rax
    mov     qword ptr [rsp + 24], 0
    lea     rsi, [rsp]
    lea     rdx, [rsp + 32]
    call    mat4_transform_vec4
    mov     rdx, qword ptr [rsp + 64]
    mov     rax, qword ptr [rsp + 32]
    mov     qword ptr [rdx], rax
    mov     rax, qword ptr [rsp + 40]
    mov     qword ptr [rdx + 8], rax
    mov     rax, qword ptr [rsp + 48]
    mov     qword ptr [rdx + 16], rax
    add     rsp, 104
.Lm4td_ret:
    ret

# ---------------------------------------------------------------------------
# mat4_nearly_equal(rdi=a, rsi=b, xmm0=eps) -> eax 1 if all |a-b| <= eps
# ---------------------------------------------------------------------------
.global mat4_nearly_equal
.type mat4_nearly_equal, @function
mat4_nearly_equal:
    test    rdi, rdi
    jz      .Lm4ne_no
    test    rsi, rsi
    jz      .Lm4ne_no
    xor     ecx, ecx
.Lm4ne_loop:
    movsd   xmm1, qword ptr [rdi + rcx*8]
    subsd   xmm1, qword ptr [rsi + rcx*8]
    andpd   xmm1, xmmword ptr [rip + m4_abs_mask]
    ucomisd xmm1, xmm0
    ja      .Lm4ne_no
    inc     ecx
    cmp     ecx, 16
    jb      .Lm4ne_loop
    mov     eax, 1
    ret
.Lm4ne_no:
    xor     eax, eax
    ret

.section .rodata
.align 16
m4_abs_mask:
    .quad 0x7fffffffffffffff
    .quad 0x7fffffffffffffff

.section .note.GNU-stack,"",@progbits
