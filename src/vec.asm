.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 5 - net.minecraft.world.phys.Vec3 / AABB core (IEEE-754 double)
#
# Vec3 object (24 bytes, arena):
#   +0 x(double) +8 y(double) +16 z(double)
# AABB object (48 bytes, arena):
#   +0 minX +8 minY +16 minZ +24 maxX +32 maxY +40 maxZ
#
# API Vec3:
#   vec3_create(xmm0=x, xmm1=y, xmm2=z) -> rax=vec3
#   vec3_get_x/y/z(rdi=v) -> xmm0
#   vec3_add/sub(rdi=a, rsi=b) -> rax=new
#   vec3_scale(rdi=a, xmm0=s) -> rax=new
#   vec3_dot(rdi=a, rsi=b) -> xmm0
#   vec3_cross(rdi=a, rsi=b) -> rax=new
#   vec3_length_squared/length(rdi=v) -> xmm0
#   vec3_distance_to_sqr / distance_to(rdi=a, rsi=b) -> xmm0
#   vec3_normalize(rdi=v) -> rax=new
#   vec3_equals(rdi=a, rsi=b) -> eax
#
# API AABB:
#   aabb_create(x1 xmm0,y1 xmm1,z1 xmm2,x2 xmm3,y2 xmm4,z2 xmm5) -> rax=aabb
#   aabb_from_corners(same args) -> rax=aabb (min/max normalized)
#   aabb_get_min_x/min_y/min_z/max_x/max_y/max_z(rdi=a) -> xmm0
#   aabb_get_size_x/y/z(rdi=a) -> xmm0
#   aabb_get_center_x/y/z(rdi=a) -> xmm0
#   aabb_contains(rdi=a, xmm0=x,xmm1=y,xmm2=z) -> eax  (>=min && <max)
#   aabb_intersects(rdi=a, rsi=b) -> eax
#   aabb_inflate(rdi=a, xmm0=dx,xmm1=dy,xmm2=dz) -> rax=new
#   aabb_expand_towards(rdi=a, xmm0=x,xmm1=y,xmm2=z) -> rax=new
#   aabb_move(rdi=a, xmm0=dx,xmm1=dy,xmm2=dz) -> rax=new
# ---------------------------------------------------------------------------

.section .rodata
.align 8
.Lvec_half: .double 0.5

.section .text

# internal: allocate 24 bytes at rsp snapshot (xmm0,xmm1,xmm2) -> rax
.type v3_store, @function
v3_store:
    sub     rsp, 40
    movsd   qword ptr [rsp], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rsp + 16], xmm2
    mov     edi, 24
    call    rt_alloc
    test    rax, rax
    jz      .Lv3s_ret
    mov     rcx, qword ptr [rsp]
    mov     qword ptr [rax], rcx
    mov     rcx, qword ptr [rsp + 8]
    mov     qword ptr [rax + 8], rcx
    mov     rcx, qword ptr [rsp + 16]
    mov     qword ptr [rax + 16], rcx
.Lv3s_ret:
    add     rsp, 40
    ret

.global vec3_create
.type vec3_create, @function
vec3_create:
    jmp     v3_store

.global vec3_get_x
.type vec3_get_x, @function
vec3_get_x:
    movsd   xmm0, qword ptr [rdi]
    ret
.global vec3_get_y
.type vec3_get_y, @function
vec3_get_y:
    movsd   xmm0, qword ptr [rdi + 8]
    ret
.global vec3_get_z
.type vec3_get_z, @function
vec3_get_z:
    movsd   xmm0, qword ptr [rdi + 16]
    ret

.global vec3_add
.type vec3_add, @function
vec3_add:
    movsd   xmm0, qword ptr [rdi]
    addsd   xmm0, qword ptr [rsi]
    movsd   xmm1, qword ptr [rdi + 8]
    addsd   xmm1, qword ptr [rsi + 8]
    movsd   xmm2, qword ptr [rdi + 16]
    addsd   xmm2, qword ptr [rsi + 16]
    jmp     v3_store

.global vec3_sub
.type vec3_sub, @function
vec3_sub:
    movsd   xmm0, qword ptr [rdi]
    subsd   xmm0, qword ptr [rsi]
    movsd   xmm1, qword ptr [rdi + 8]
    subsd   xmm1, qword ptr [rsi + 8]
    movsd   xmm2, qword ptr [rdi + 16]
    subsd   xmm2, qword ptr [rsi + 16]
    jmp     v3_store

.global vec3_scale
.type vec3_scale, @function
vec3_scale:
    movsd   xmm1, qword ptr [rdi]
    mulsd   xmm1, xmm0
    movsd   xmm2, qword ptr [rdi + 8]
    mulsd   xmm2, xmm0
    movsd   xmm3, qword ptr [rdi + 16]
    mulsd   xmm3, xmm0
    movaps  xmm0, xmm1
    movaps  xmm1, xmm2
    movaps  xmm2, xmm3
    jmp     v3_store

.global vec3_dot
.type vec3_dot, @function
vec3_dot:
    movsd   xmm0, qword ptr [rdi]
    mulsd   xmm0, qword ptr [rsi]
    movsd   xmm1, qword ptr [rdi + 8]
    mulsd   xmm1, qword ptr [rsi + 8]
    addsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rdi + 16]
    mulsd   xmm1, qword ptr [rsi + 16]
    addsd   xmm0, xmm1
    ret

.global vec3_cross
.type vec3_cross, @function
vec3_cross:
    movsd   xmm0, qword ptr [rdi + 8]
    mulsd   xmm0, qword ptr [rsi + 16]
    movsd   xmm3, qword ptr [rdi + 16]
    mulsd   xmm3, qword ptr [rsi + 8]
    subsd   xmm0, xmm3
    movsd   xmm1, qword ptr [rdi + 16]
    mulsd   xmm1, qword ptr [rsi]
    movsd   xmm3, qword ptr [rdi]
    mulsd   xmm3, qword ptr [rsi + 16]
    subsd   xmm1, xmm3
    movsd   xmm2, qword ptr [rdi]
    mulsd   xmm2, qword ptr [rsi + 8]
    movsd   xmm3, qword ptr [rdi + 8]
    mulsd   xmm3, qword ptr [rsi]
    subsd   xmm2, xmm3
    jmp     v3_store

.global vec3_length_squared
.type vec3_length_squared, @function
vec3_length_squared:
    movsd   xmm0, qword ptr [rdi]
    mulsd   xmm0, xmm0
    movsd   xmm1, qword ptr [rdi + 8]
    mulsd   xmm1, xmm1
    addsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rdi + 16]
    mulsd   xmm1, xmm1
    addsd   xmm0, xmm1
    ret

.global vec3_length
.type vec3_length, @function
vec3_length:
    movsd   xmm0, qword ptr [rdi]
    mulsd   xmm0, xmm0
    movsd   xmm1, qword ptr [rdi + 8]
    mulsd   xmm1, xmm1
    addsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rdi + 16]
    mulsd   xmm1, xmm1
    addsd   xmm0, xmm1
    sqrtsd  xmm0, xmm0
    ret

.global vec3_distance_to_sqr
.type vec3_distance_to_sqr, @function
vec3_distance_to_sqr:
    movsd   xmm0, qword ptr [rdi]
    subsd   xmm0, qword ptr [rsi]
    mulsd   xmm0, xmm0
    movsd   xmm1, qword ptr [rdi + 8]
    subsd   xmm1, qword ptr [rsi + 8]
    mulsd   xmm1, xmm1
    addsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rdi + 16]
    subsd   xmm1, qword ptr [rsi + 16]
    mulsd   xmm1, xmm1
    addsd   xmm0, xmm1
    ret

.global vec3_distance_to
.type vec3_distance_to, @function
vec3_distance_to:
    movsd   xmm0, qword ptr [rdi]
    subsd   xmm0, qword ptr [rsi]
    mulsd   xmm0, xmm0
    movsd   xmm1, qword ptr [rdi + 8]
    subsd   xmm1, qword ptr [rsi + 8]
    mulsd   xmm1, xmm1
    addsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rdi + 16]
    subsd   xmm1, qword ptr [rsi + 16]
    mulsd   xmm1, xmm1
    addsd   xmm0, xmm1
    sqrtsd  xmm0, xmm0
    ret

.global vec3_normalize
.type vec3_normalize, @function
vec3_normalize:
    movsd   xmm4, qword ptr [rdi]
    movsd   xmm5, qword ptr [rdi + 8]
    movsd   xmm6, qword ptr [rdi + 16]
    movsd   xmm0, xmm4
    mulsd   xmm0, xmm0
    movsd   xmm1, xmm5
    mulsd   xmm1, xmm1
    addsd   xmm0, xmm1
    movsd   xmm1, xmm6
    mulsd   xmm1, xmm1
    addsd   xmm0, xmm1
    sqrtsd  xmm0, xmm0
    divsd   xmm4, xmm0
    divsd   xmm5, xmm0
    divsd   xmm6, xmm0
    movaps  xmm0, xmm4
    movaps  xmm1, xmm5
    movaps  xmm2, xmm6
    jmp     v3_store

.global vec3_equals
.type vec3_equals, @function
vec3_equals:
    movsd   xmm0, qword ptr [rdi]
    movq    rax, xmm0
    movsd   xmm1, qword ptr [rsi]
    movq    rcx, xmm1
    cmp     rax, rcx
    jne     .Lv3eq_no
    movsd   xmm0, qword ptr [rdi + 8]
    movq    rax, xmm0
    movsd   xmm1, qword ptr [rsi + 8]
    movq    rcx, xmm1
    cmp     rax, rcx
    jne     .Lv3eq_no
    movsd   xmm0, qword ptr [rdi + 16]
    movq    rax, xmm0
    movsd   xmm1, qword ptr [rsi + 16]
    movq    rcx, xmm1
    cmp     rax, rcx
    jne     .Lv3eq_no
    mov     eax, 1
    ret
.Lv3eq_no:
    xor     eax, eax
    ret

# ---------------- AABB ----------------

# internal: allocate 48 bytes and store xmm0..xmm5 -> rax
.type aabb_store6, @function
aabb_store6:
    sub     rsp, 56
    movsd   qword ptr [rsp], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rsp + 16], xmm2
    movsd   qword ptr [rsp + 24], xmm3
    movsd   qword ptr [rsp + 32], xmm4
    movsd   qword ptr [rsp + 40], xmm5
    mov     edi, 48
    call    rt_alloc
    test    rax, rax
    jz      .Las6_ret
    mov     rcx, qword ptr [rsp]
    mov     qword ptr [rax], rcx
    mov     rcx, qword ptr [rsp + 8]
    mov     qword ptr [rax + 8], rcx
    mov     rcx, qword ptr [rsp + 16]
    mov     qword ptr [rax + 16], rcx
    mov     rcx, qword ptr [rsp + 24]
    mov     qword ptr [rax + 24], rcx
    mov     rcx, qword ptr [rsp + 32]
    mov     qword ptr [rax + 32], rcx
    mov     rcx, qword ptr [rsp + 40]
    mov     qword ptr [rax + 40], rcx
.Las6_ret:
    add     rsp, 56
    ret

.global aabb_create
.type aabb_create, @function
aabb_create:
    jmp     aabb_store6

.global aabb_from_corners
.type aabb_from_corners, @function
aabb_from_corners:
    sub     rsp, 56
    movsd   qword ptr [rsp], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rsp + 16], xmm2
    movsd   qword ptr [rsp + 24], xmm3
    movsd   qword ptr [rsp + 32], xmm4
    movsd   qword ptr [rsp + 40], xmm5
    movsd   xmm0, qword ptr [rsp]
    movsd   xmm3, qword ptr [rsp + 24]
    minsd   xmm0, xmm3
    movsd   xmm6, qword ptr [rsp]
    maxsd   xmm6, xmm3
    movsd   xmm3, xmm6
    movsd   xmm1, qword ptr [rsp + 8]
    movsd   xmm4, qword ptr [rsp + 32]
    minsd   xmm1, xmm4
    movsd   xmm6, qword ptr [rsp + 8]
    maxsd   xmm6, xmm4
    movsd   xmm4, xmm6
    movsd   xmm2, qword ptr [rsp + 16]
    movsd   xmm5, qword ptr [rsp + 40]
    minsd   xmm2, xmm5
    movsd   xmm6, qword ptr [rsp + 16]
    maxsd   xmm6, xmm5
    movsd   xmm5, xmm6
    add     rsp, 56
    jmp     aabb_store6

.global aabb_get_min_x
.type aabb_get_min_x, @function
aabb_get_min_x:
    movsd   xmm0, qword ptr [rdi]
    ret
.global aabb_get_min_y
.type aabb_get_min_y, @function
aabb_get_min_y:
    movsd   xmm0, qword ptr [rdi + 8]
    ret
.global aabb_get_min_z
.type aabb_get_min_z, @function
aabb_get_min_z:
    movsd   xmm0, qword ptr [rdi + 16]
    ret
.global aabb_get_max_x
.type aabb_get_max_x, @function
aabb_get_max_x:
    movsd   xmm0, qword ptr [rdi + 24]
    ret
.global aabb_get_max_y
.type aabb_get_max_y, @function
aabb_get_max_y:
    movsd   xmm0, qword ptr [rdi + 32]
    ret
.global aabb_get_max_z
.type aabb_get_max_z, @function
aabb_get_max_z:
    movsd   xmm0, qword ptr [rdi + 40]
    ret

.global aabb_get_size_x
.type aabb_get_size_x, @function
aabb_get_size_x:
    movsd   xmm0, qword ptr [rdi + 24]
    subsd   xmm0, qword ptr [rdi]
    ret
.global aabb_get_size_y
.type aabb_get_size_y, @function
aabb_get_size_y:
    movsd   xmm0, qword ptr [rdi + 32]
    subsd   xmm0, qword ptr [rdi + 8]
    ret
.global aabb_get_size_z
.type aabb_get_size_z, @function
aabb_get_size_z:
    movsd   xmm0, qword ptr [rdi + 40]
    subsd   xmm0, qword ptr [rdi + 16]
    ret

.global aabb_get_center_x
.type aabb_get_center_x, @function
aabb_get_center_x:
    movsd   xmm0, qword ptr [rdi + 24]
    addsd   xmm0, qword ptr [rdi]
    mulsd   xmm0, qword ptr [rip + .Lvec_half]
    ret
.global aabb_get_center_y
.type aabb_get_center_y, @function
aabb_get_center_y:
    movsd   xmm0, qword ptr [rdi + 32]
    addsd   xmm0, qword ptr [rdi + 8]
    mulsd   xmm0, qword ptr [rip + .Lvec_half]
    ret
.global aabb_get_center_z
.type aabb_get_center_z, @function
aabb_get_center_z:
    movsd   xmm0, qword ptr [rdi + 40]
    addsd   xmm0, qword ptr [rdi + 16]
    mulsd   xmm0, qword ptr [rip + .Lvec_half]
    ret

.global aabb_contains
.type aabb_contains, @function
aabb_contains:
    comisd  xmm0, qword ptr [rdi]
    jb      .Lac_no
    comisd  xmm0, qword ptr [rdi + 24]
    jae     .Lac_no
    comisd  xmm1, qword ptr [rdi + 8]
    jb      .Lac_no
    comisd  xmm1, qword ptr [rdi + 32]
    jae     .Lac_no
    comisd  xmm2, qword ptr [rdi + 16]
    jb      .Lac_no
    comisd  xmm2, qword ptr [rdi + 40]
    jae     .Lac_no
    mov     eax, 1
    ret
.Lac_no:
    xor     eax, eax
    ret

.global aabb_intersects
.type aabb_intersects, @function
aabb_intersects:
    movsd   xmm0, qword ptr [rdi + 24]
    comisd  xmm0, qword ptr [rsi]
    jbe     .Lai_no
    movsd   xmm0, qword ptr [rdi]
    comisd  xmm0, qword ptr [rsi + 24]
    jae     .Lai_no
    movsd   xmm0, qword ptr [rdi + 32]
    comisd  xmm0, qword ptr [rsi + 8]
    jbe     .Lai_no
    movsd   xmm0, qword ptr [rdi + 8]
    comisd  xmm0, qword ptr [rsi + 32]
    jae     .Lai_no
    movsd   xmm0, qword ptr [rdi + 40]
    comisd  xmm0, qword ptr [rsi + 16]
    jbe     .Lai_no
    movsd   xmm0, qword ptr [rdi + 16]
    comisd  xmm0, qword ptr [rsi + 40]
    jae     .Lai_no
    mov     eax, 1
    ret
.Lai_no:
    xor     eax, eax
    ret

.global aabb_inflate
.type aabb_inflate, @function
aabb_inflate:
    sub     rsp, 24
    movsd   qword ptr [rsp], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rsp + 16], xmm2
    movsd   xmm0, qword ptr [rdi]
    subsd   xmm0, qword ptr [rsp]
    movsd   xmm1, qword ptr [rdi + 8]
    subsd   xmm1, qword ptr [rsp + 8]
    movsd   xmm2, qword ptr [rdi + 16]
    subsd   xmm2, qword ptr [rsp + 16]
    movsd   xmm3, qword ptr [rdi + 24]
    addsd   xmm3, qword ptr [rsp]
    movsd   xmm4, qword ptr [rdi + 32]
    addsd   xmm4, qword ptr [rsp + 8]
    movsd   xmm5, qword ptr [rdi + 40]
    addsd   xmm5, qword ptr [rsp + 16]
    add     rsp, 24
    jmp     aabb_store6

.global aabb_expand_towards
.type aabb_expand_towards, @function
aabb_expand_towards:
    sub     rsp, 40
    movsd   qword ptr [rsp], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rsp + 16], xmm2
    pxor    xmm6, xmm6
    # x
    movsd   xmm7, qword ptr [rsp]
    minsd   xmm0, xmm6
    movsd   xmm8, qword ptr [rsp]
    maxsd   xmm8, xmm6
    movsd   xmm3, xmm8
    # y
    movsd   xmm7, qword ptr [rsp + 8]
    minsd   xmm1, xmm6
    movsd   xmm8, qword ptr [rsp + 8]
    maxsd   xmm8, xmm6
    movsd   xmm4, xmm8
    # z
    movsd   xmm7, qword ptr [rsp + 16]
    minsd   xmm2, xmm6
    movsd   xmm8, qword ptr [rsp + 16]
    maxsd   xmm8, xmm6
    movsd   xmm5, xmm8
    # min + min(d,0), max + max(d,0)
    movsd   xmm6, qword ptr [rdi]
    addsd   xmm6, xmm0
    movaps  xmm0, xmm6
    movsd   xmm6, qword ptr [rdi + 8]
    addsd   xmm6, xmm1
    movaps  xmm1, xmm6
    movsd   xmm6, qword ptr [rdi + 16]
    addsd   xmm6, xmm2
    movaps  xmm2, xmm6
    movsd   xmm6, qword ptr [rdi + 24]
    addsd   xmm6, xmm3
    movaps  xmm3, xmm6
    movsd   xmm6, qword ptr [rdi + 32]
    addsd   xmm6, xmm4
    movaps  xmm4, xmm6
    movsd   xmm6, qword ptr [rdi + 40]
    addsd   xmm6, xmm5
    movaps  xmm5, xmm6
    add     rsp, 40
    jmp     aabb_store6

.global aabb_move
.type aabb_move, @function
aabb_move:
    sub     rsp, 24
    movsd   qword ptr [rsp], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rsp + 16], xmm2
    movsd   xmm0, qword ptr [rdi]
    addsd   xmm0, qword ptr [rsp]
    movsd   xmm1, qword ptr [rdi + 8]
    addsd   xmm1, qword ptr [rsp + 8]
    movsd   xmm2, qword ptr [rdi + 16]
    addsd   xmm2, qword ptr [rsp + 16]
    movsd   xmm3, qword ptr [rdi + 24]
    addsd   xmm3, qword ptr [rsp]
    movsd   xmm4, qword ptr [rdi + 32]
    addsd   xmm4, qword ptr [rsp + 8]
    movsd   xmm5, qword ptr [rdi + 40]
    addsd   xmm5, qword ptr [rsp + 16]
    add     rsp, 24
    jmp     aabb_store6

.section .note.GNU-stack,"",@progbits
