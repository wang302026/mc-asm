.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 9 - VoxelShape (list of axis-aligned boxes, clean-room implementation)
#
# AABB element layout (from vec.asm, 48 bytes, IEEE-754 doubles):
#   +0 minX  +8 minY  +16 minZ  +24 maxX  +32 maxY  +40 maxZ
#
# VoxelShape (16 bytes, arena):
#   +0 dword count   +4 dword capacity   +8 qword boxes ptr (count * 48 bytes)
#
# Degenerate boxes (min >= max on any axis) are ignored by add operations.
# Shapes are immutable-by-caller values; join/optimize/translate return new
# shapes and never modify their inputs.
#
# ABI:
#   voxelshape_create(rdi=cap) -> rax=vs or 0 (cap 0 -> 4)
#   voxelshape_add_box(rdi=vs, rsi=aabb*) -> eax ok
#   voxelshape_add_box6(rdi=vs, xmm0=minX, xmm1=minY, xmm2=minZ,
#                       xmm3=maxX, xmm4=maxY, xmm5=maxZ) -> eax ok
#   voxelshape_count(rdi=vs) -> eax
#   voxelshape_box(rdi=vs, esi=index) -> rax=AABB* or 0
#   voxelshape_is_empty(rdi=vs) -> eax 0/1
#   voxelshape_copy(rdi=vs) -> rax=new vs or 0
#   voxelshape_translate(rdi=vs, xmm0=dx, xmm1=dy, xmm2=dz) -> rax=new vs or 0
#   voxelshape_min_x/min_y/min_z/max_x/max_y/max_z(rdi=vs) -> xmm0
#   voxelshape_intersects(rdi=a, rsi=b) -> eax 0/1
#   voxelshape_contains_point(rdi=vs, xmm0=x, xmm1=y, xmm2=z) -> eax 0/1
#   voxelshape_join(rdi=a, rsi=b) -> rax=new vs (all boxes of a then b) or 0
#   voxelshape_optimize(rdi=vs) -> rax=new vs with face-adjacent boxes merged
# ---------------------------------------------------------------------------

.equ VS_COUNT, 0
.equ VS_CAP, 4
.equ VS_BOXES, 8
.equ VS_SIZE, 16
.equ VS_BOX_BYTES, 48

.section .text

# internal copy one 48-byte box: rdi=dst, rsi=src
.type vs_copy_box, @function
vs_copy_box:
    mov     rax, qword ptr [rsi]
    mov     qword ptr [rdi], rax
    mov     rax, qword ptr [rsi + 8]
    mov     qword ptr [rdi + 8], rax
    mov     rax, qword ptr [rsi + 16]
    mov     qword ptr [rdi + 16], rax
    mov     rax, qword ptr [rsi + 24]
    mov     qword ptr [rdi + 24], rax
    mov     rax, qword ptr [rsi + 32]
    mov     qword ptr [rdi + 32], rax
    mov     rax, qword ptr [rsi + 40]
    mov     qword ptr [rdi + 40], rax
    ret

# internal box address: rdi=vs, esi=index -> rax = vs->boxes + index*48
.type vs_box_ptr, @function
vs_box_ptr:
    mov     eax, esi
    imul    rax, rax, VS_BOX_BYTES
    add     rax, qword ptr [rdi + VS_BOXES]
    ret

.global voxelshape_create
.type voxelshape_create, @function
voxelshape_create:
    push    rbx
    push    r12
    mov     r12d, edi
    test    r12d, r12d
    jg      .Lvsc_capok
    mov     r12d, 4
.Lvsc_capok:
    mov     edi, VS_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lvsc_ret
    mov     rbx, rax
    mov     dword ptr [rbx + VS_COUNT], 0
    mov     dword ptr [rbx + VS_CAP], r12d
    mov     edi, r12d
    imul    rdi, rdi, VS_BOX_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lvsc_fail
    mov     qword ptr [rbx + VS_BOXES], rax
    mov     rax, rbx
    jmp     .Lvsc_ret
.Lvsc_fail:
    xor     eax, eax
.Lvsc_ret:
    pop     r12
    pop     rbx
    ret

# internal ensure capacity: rdi=vs, esi=need -> eax ok
.type vs_ensure, @function
vs_ensure:
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     r12d, esi
    cmp     r12d, dword ptr [rbx + VS_CAP]
    jbe     .Lvse_ok
    mov     eax, dword ptr [rbx + VS_CAP]
    shl     eax, 1
    cmp     eax, r12d
    jae     .Lvse_have
    mov     eax, r12d
.Lvse_have:
    mov     r12d, eax
    mov     edi, eax
    imul    rdi, rdi, VS_BOX_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lvse_fail
    push    rax
    mov     rdi, rax
    mov     rsi, qword ptr [rbx + VS_BOXES]
    mov     edx, dword ptr [rbx + VS_COUNT]
    imul    edx, edx, VS_BOX_BYTES
    call    rt_memcpy
    pop     rax
    mov     qword ptr [rbx + VS_BOXES], rax
    mov     dword ptr [rbx + VS_CAP], r12d
.Lvse_ok:
    mov     eax, 1
    jmp     .Lvse_ret
.Lvse_fail:
    xor     eax, eax
.Lvse_ret:
    pop     r12
    pop     rbx
    ret

.global voxelshape_add_box
.type voxelshape_add_box, @function
voxelshape_add_box:
    # rdi=vs, rsi=aabb* -> eax 1 ok (degenerate ignored), 0 bad
    push    rbx
    push    r12
    push    r13
    test    rdi, rdi
    jz      .Lvsab_fail
    test    rsi, rsi
    jz      .Lvsab_fail
    mov     rbx, rdi
    mov     r12, rsi
    movsd   xmm0, qword ptr [r12]
    comisd  xmm0, qword ptr [r12 + 24]
    jae     .Lvsab_skip
    movsd   xmm0, qword ptr [r12 + 8]
    comisd  xmm0, qword ptr [r12 + 32]
    jae     .Lvsab_skip
    movsd   xmm0, qword ptr [r12 + 16]
    comisd  xmm0, qword ptr [r12 + 40]
    jae     .Lvsab_skip
    mov     r13d, dword ptr [rbx + VS_COUNT]
    lea     esi, [r13d + 1]
    mov     rdi, rbx
    call    vs_ensure
    test    eax, eax
    jz      .Lvsab_fail
    mov     rdi, rbx
    mov     esi, r13d
    call    vs_box_ptr
    mov     rdi, rax
    mov     rsi, r12
    call    vs_copy_box
    inc     r13d
    mov     dword ptr [rbx + VS_COUNT], r13d
.Lvsab_skip:
    mov     eax, 1
    jmp     .Lvsab_ret
.Lvsab_fail:
    xor     eax, eax
.Lvsab_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global voxelshape_add_box6
.type voxelshape_add_box6, @function
voxelshape_add_box6:
    # rdi=vs, xmm0..xmm5 min/max
    sub     rsp, 56
    movsd   qword ptr [rsp], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rsp + 16], xmm2
    movsd   qword ptr [rsp + 24], xmm3
    movsd   qword ptr [rsp + 32], xmm4
    movsd   qword ptr [rsp + 40], xmm5
    lea     rsi, [rsp]
    call    voxelshape_add_box
    add     rsp, 56
    ret

.global voxelshape_count
.type voxelshape_count, @function
voxelshape_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lvscnt_ret
    mov     eax, dword ptr [rdi + VS_COUNT]
.Lvscnt_ret:
    ret

.global voxelshape_box
.type voxelshape_box, @function
voxelshape_box:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lvsbox_ret
    cmp     esi, dword ptr [rdi + VS_COUNT]
    jae     .Lvsbox_ret
    jmp     vs_box_ptr
.Lvsbox_ret:
    ret

.global voxelshape_is_empty
.type voxelshape_is_empty, @function
voxelshape_is_empty:
    test    rdi, rdi
    jz      .Lvsie_yes
    xor     eax, eax
    cmp     dword ptr [rdi + VS_COUNT], 0
    sete    al
    movzx   eax, al
    ret
.Lvsie_yes:
    mov     eax, 1
    ret

.global voxelshape_copy
.type voxelshape_copy, @function
voxelshape_copy:
    push    rbx
    push    r12
    push    r13
    test    rdi, rdi
    jz      .Lvscpy_fail
    mov     rbx, rdi
    mov     r12d, dword ptr [rbx + VS_COUNT]
    mov     edi, r12d
    test    edi, edi
    jnz     .Lvscpy_cap
    mov     edi, 1
.Lvscpy_cap:
    call    voxelshape_create
    test    rax, rax
    jz      .Lvscpy_fail
    mov     r13, rax
    test    r12d, r12d
    jz      .Lvscpy_done
    mov     rdi, qword ptr [r13 + VS_BOXES]
    mov     rsi, qword ptr [rbx + VS_BOXES]
    mov     edx, r12d
    imul    edx, edx, VS_BOX_BYTES
    call    rt_memcpy
    mov     dword ptr [r13 + VS_COUNT], r12d
.Lvscpy_done:
    mov     rax, r13
    jmp     .Lvscpy_ret
.Lvscpy_fail:
    xor     eax, eax
.Lvscpy_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global voxelshape_translate
.type voxelshape_translate, @function
voxelshape_translate:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 24
    movsd   qword ptr [rsp], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rsp + 16], xmm2
    call    voxelshape_copy
    test    rax, rax
    jz      .Lvstr_ret
    mov     rbx, rax
    mov     r12d, dword ptr [rbx + VS_COUNT]
    xor     r13d, r13d
.Lvstr_loop:
    cmp     r13d, r12d
    jae     .Lvstr_done
    mov     rdi, rbx
    mov     esi, r13d
    call    vs_box_ptr
    movsd   xmm0, qword ptr [rax]
    addsd   xmm0, qword ptr [rsp]
    movsd   qword ptr [rax], xmm0
    movsd   xmm0, qword ptr [rax + 8]
    addsd   xmm0, qword ptr [rsp + 8]
    movsd   qword ptr [rax + 8], xmm0
    movsd   xmm0, qword ptr [rax + 16]
    addsd   xmm0, qword ptr [rsp + 16]
    movsd   qword ptr [rax + 16], xmm0
    movsd   xmm0, qword ptr [rax + 24]
    addsd   xmm0, qword ptr [rsp]
    movsd   qword ptr [rax + 24], xmm0
    movsd   xmm0, qword ptr [rax + 32]
    addsd   xmm0, qword ptr [rsp + 8]
    movsd   qword ptr [rax + 32], xmm0
    movsd   xmm0, qword ptr [rax + 40]
    addsd   xmm0, qword ptr [rsp + 16]
    movsd   qword ptr [rax + 40], xmm0
    inc     r13d
    jmp     .Lvstr_loop
.Lvstr_done:
    mov     rax, rbx
.Lvstr_ret:
    add     rsp, 24
    pop     r13
    pop     r12
    pop     rbx
    ret

# internal bounds helper: rdi=vs, esi=offset -> xmm0
.type vs_bound_min, @function
vs_bound_min:
    test    rdi, rdi
    jz      .Lvsbmin_zero
    mov     ecx, dword ptr [rdi + VS_COUNT]
    test    ecx, ecx
    jz      .Lvsbmin_zero
    mov     rdx, qword ptr [rdi + VS_BOXES]
    mov     eax, esi
    movsd   xmm0, qword ptr [rdx + rax]
    mov     r8d, 1
.Lvsbmin_loop:
    cmp     r8d, ecx
    jae     .Lvsbmin_ret
    add     rax, VS_BOX_BYTES
    movsd   xmm1, qword ptr [rdx + rax]
    minsd   xmm0, xmm1
    inc     r8d
    jmp     .Lvsbmin_loop
.Lvsbmin_ret:
    ret
.Lvsbmin_zero:
    pxor    xmm0, xmm0
    ret

.type vs_bound_max, @function
vs_bound_max:
    test    rdi, rdi
    jz      .Lvsbmax_zero
    mov     ecx, dword ptr [rdi + VS_COUNT]
    test    ecx, ecx
    jz      .Lvsbmax_zero
    mov     rdx, qword ptr [rdi + VS_BOXES]
    mov     eax, esi
    movsd   xmm0, qword ptr [rdx + rax]
    mov     r8d, 1
.Lvsbmax_loop:
    cmp     r8d, ecx
    jae     .Lvsbmax_ret
    add     rax, VS_BOX_BYTES
    movsd   xmm1, qword ptr [rdx + rax]
    maxsd   xmm0, xmm1
    inc     r8d
    jmp     .Lvsbmax_loop
.Lvsbmax_ret:
    ret
.Lvsbmax_zero:
    pxor    xmm0, xmm0
    ret

.global voxelshape_min_x
.type voxelshape_min_x, @function
voxelshape_min_x:
    xor     esi, esi
    jmp     vs_bound_min
.global voxelshape_min_y
.type voxelshape_min_y, @function
voxelshape_min_y:
    mov     esi, 8
    jmp     vs_bound_min
.global voxelshape_min_z
.type voxelshape_min_z, @function
voxelshape_min_z:
    mov     esi, 16
    jmp     vs_bound_min
.global voxelshape_max_x
.type voxelshape_max_x, @function
voxelshape_max_x:
    mov     esi, 24
    jmp     vs_bound_max
.global voxelshape_max_y
.type voxelshape_max_y, @function
voxelshape_max_y:
    mov     esi, 32
    jmp     vs_bound_max
.global voxelshape_max_z
.type voxelshape_max_z, @function
voxelshape_max_z:
    mov     esi, 40
    jmp     vs_bound_max

.global voxelshape_intersects
.type voxelshape_intersects, @function
voxelshape_intersects:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16
    test    rdi, rdi
    jz      .Lvsint_no
    test    rsi, rsi
    jz      .Lvsint_no
    mov     rbx, rdi
    mov     rbp, rsi
    mov     r12d, dword ptr [rbx + VS_COUNT]
    mov     r13d, dword ptr [rbp + VS_COUNT]
    xor     r14d, r14d
.Lvsint_i:
    cmp     r14d, r12d
    jae     .Lvsint_no
    xor     r15d, r15d
.Lvsint_j:
    cmp     r15d, r13d
    jae     .Lvsint_inext
    mov     rdi, rbx
    mov     esi, r14d
    call    vs_box_ptr
    mov     qword ptr [rsp], rax    # boxA
    mov     rdi, rbp
    mov     esi, r15d
    call    vs_box_ptr
    mov     rsi, rax                # boxB
    mov     rdi, qword ptr [rsp]    # boxA
    call    aabb_intersects
    test    eax, eax
    jnz     .Lvsint_yes
    inc     r15d
    jmp     .Lvsint_j
.Lvsint_inext:
    inc     r14d
    jmp     .Lvsint_i
.Lvsint_yes:
    mov     eax, 1
    jmp     .Lvsint_ret
.Lvsint_no:
    xor     eax, eax
.Lvsint_ret:
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global voxelshape_contains_point
.type voxelshape_contains_point, @function
voxelshape_contains_point:
    # rdi=vs, xmm0..2 point
    push    rbx
    push    r12
    push    r13
    sub     rsp, 24
    movsd   qword ptr [rsp], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rsp + 16], xmm2
    test    rdi, rdi
    jz      .Lvspt_no
    mov     rbx, rdi
    xor     r12d, r12d
.Lvspt_loop:
    cmp     r12d, dword ptr [rbx + VS_COUNT]
    jae     .Lvspt_no
    mov     rdi, rbx
    mov     esi, r12d
    call    vs_box_ptr
    mov     rdi, rax
    movsd   xmm0, qword ptr [rsp]
    movsd   xmm1, qword ptr [rsp + 8]
    movsd   xmm2, qword ptr [rsp + 16]
    call    aabb_contains
    test    eax, eax
    jnz     .Lvspt_yes
    inc     r12d
    jmp     .Lvspt_loop
.Lvspt_yes:
    mov     eax, 1
    jmp     .Lvspt_ret
.Lvspt_no:
    xor     eax, eax
.Lvspt_ret:
    add     rsp, 24
    pop     r13
    pop     r12
    pop     rbx
    ret

.global voxelshape_join
.type voxelshape_join, @function
voxelshape_join:
    # rdi=a, rsi=b -> new shape or 0
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    test    rdi, rdi
    jz      .Lvsj_fail
    test    rsi, rsi
    jz      .Lvsj_fail
    mov     rbx, rdi
    mov     rbp, rsi
    mov     r12d, dword ptr [rbx + VS_COUNT]
    mov     r13d, dword ptr [rbp + VS_COUNT]
    lea     r14d, [r12d + r13d]
    mov     edi, r14d
    test    edi, edi
    jnz     .Lvsj_cap
    mov     edi, 1
.Lvsj_cap:
    call    voxelshape_create
    test    rax, rax
    jz      .Lvsj_fail
    mov     r15, rax
    test    r12d, r12d
    jz      .Lvsj_copy_b
    mov     rdi, qword ptr [r15 + VS_BOXES]
    mov     rsi, qword ptr [rbx + VS_BOXES]
    mov     edx, r12d
    imul    edx, edx, VS_BOX_BYTES
    call    rt_memcpy
.Lvsj_copy_b:
    test    r13d, r13d
    jz      .Lvsj_done
    mov     rdi, qword ptr [r15 + VS_BOXES]
    mov     eax, r12d
    imul    rax, rax, VS_BOX_BYTES
    add     rdi, rax
    mov     rsi, qword ptr [rbp + VS_BOXES]
    mov     edx, r13d
    imul    edx, edx, VS_BOX_BYTES
    call    rt_memcpy
.Lvsj_done:
    mov     dword ptr [r15 + VS_COUNT], r14d
    mov     rax, r15
    jmp     .Lvsj_ret
.Lvsj_fail:
    xor     eax, eax
.Lvsj_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# internal: try merge b into a (face-adjacent, same extents on other axes)
# rdi=a box, rsi=b box -> eax 1 merged into a, 0 not mergeable
.type vs_try_merge, @function
vs_try_merge:
    # --- X axis ---
    mov     rax, qword ptr [rdi + 8]
    cmp     rax, qword ptr [rsi + 8]
    jne     .Lvtm_y
    mov     rax, qword ptr [rdi + 16]
    cmp     rax, qword ptr [rsi + 16]
    jne     .Lvtm_y
    mov     rax, qword ptr [rdi + 32]
    cmp     rax, qword ptr [rsi + 32]
    jne     .Lvtm_y
    mov     rax, qword ptr [rdi + 40]
    cmp     rax, qword ptr [rsi + 40]
    jne     .Lvtm_y
    mov     rax, qword ptr [rdi + 24]
    cmp     rax, qword ptr [rsi]
    je      .Lvtm_merge_x
    mov     rax, qword ptr [rsi + 24]
    cmp     rax, qword ptr [rdi]
    je      .Lvtm_merge_x
    jmp     .Lvtm_y
.Lvtm_merge_x:
    movsd   xmm0, qword ptr [rdi]
    minsd   xmm0, qword ptr [rsi]
    movsd   qword ptr [rdi], xmm0
    movsd   xmm1, qword ptr [rdi + 24]
    maxsd   xmm1, qword ptr [rsi + 24]
    movsd   qword ptr [rdi + 24], xmm1
    mov     eax, 1
    ret
    # --- Y axis ---
.Lvtm_y:
    mov     rax, qword ptr [rdi]
    cmp     rax, qword ptr [rsi]
    jne     .Lvtm_z
    mov     rax, qword ptr [rdi + 16]
    cmp     rax, qword ptr [rsi + 16]
    jne     .Lvtm_z
    mov     rax, qword ptr [rdi + 24]
    cmp     rax, qword ptr [rsi + 24]
    jne     .Lvtm_z
    mov     rax, qword ptr [rdi + 40]
    cmp     rax, qword ptr [rsi + 40]
    jne     .Lvtm_z
    mov     rax, qword ptr [rdi + 32]
    cmp     rax, qword ptr [rsi + 8]
    je      .Lvtm_merge_y
    mov     rax, qword ptr [rsi + 32]
    cmp     rax, qword ptr [rdi + 8]
    je      .Lvtm_merge_y
    jmp     .Lvtm_z
.Lvtm_merge_y:
    movsd   xmm0, qword ptr [rdi + 8]
    minsd   xmm0, qword ptr [rsi + 8]
    movsd   qword ptr [rdi + 8], xmm0
    movsd   xmm1, qword ptr [rdi + 32]
    maxsd   xmm1, qword ptr [rsi + 32]
    movsd   qword ptr [rdi + 32], xmm1
    mov     eax, 1
    ret
    # --- Z axis ---
.Lvtm_z:
    mov     rax, qword ptr [rdi]
    cmp     rax, qword ptr [rsi]
    jne     .Lvtm_no
    mov     rax, qword ptr [rdi + 8]
    cmp     rax, qword ptr [rsi + 8]
    jne     .Lvtm_no
    mov     rax, qword ptr [rdi + 24]
    cmp     rax, qword ptr [rsi + 24]
    jne     .Lvtm_no
    mov     rax, qword ptr [rdi + 32]
    cmp     rax, qword ptr [rsi + 32]
    jne     .Lvtm_no
    mov     rax, qword ptr [rdi + 40]
    cmp     rax, qword ptr [rsi + 16]
    je      .Lvtm_merge_z
    mov     rax, qword ptr [rsi + 40]
    cmp     rax, qword ptr [rdi + 16]
    je      .Lvtm_merge_z
    jmp     .Lvtm_no
.Lvtm_merge_z:
    movsd   xmm0, qword ptr [rdi + 16]
    minsd   xmm0, qword ptr [rsi + 16]
    movsd   qword ptr [rdi + 16], xmm0
    movsd   xmm1, qword ptr [rdi + 40]
    maxsd   xmm1, qword ptr [rsi + 40]
    movsd   qword ptr [rdi + 40], xmm1
    mov     eax, 1
    ret
.Lvtm_no:
    xor     eax, eax
    ret

.global voxelshape_optimize
.type voxelshape_optimize, @function
voxelshape_optimize:
    # rdi=vs -> new optimized shape or 0
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    test    rdi, rdi
    jz      .Lvso_fail
    call    voxelshape_copy
    test    rax, rax
    jz      .Lvso_fail
    mov     rbx, rax                # result shape
.Lvso_outer:
    mov     r12d, dword ptr [rbx + VS_COUNT]
    cmp     r12d, 2
    jb      .Lvso_done
    xor     r13d, r13d              # i
.Lvso_i:
    mov     r12d, dword ptr [rbx + VS_COUNT]
    mov     eax, r12d
    dec     eax
    cmp     r13d, eax
    jae     .Lvso_done
    lea     r14d, [r13d + 1]        # j
.Lvso_j:
    cmp     r14d, r12d
    jae     .Lvso_inext
    mov     rbp, qword ptr [rbx + VS_BOXES]
    mov     eax, r13d
    imul    rax, rax, VS_BOX_BYTES
    add     rbp, rax                # box i
    mov     eax, r14d
    imul    rax, rax, VS_BOX_BYTES
    mov     rsi, qword ptr [rbx + VS_BOXES]
    add     rsi, rax                # box j
    mov     rdi, rbp
    call    vs_try_merge
    test    eax, eax
    jnz     .Lvso_merged
    inc     r14d
    jmp     .Lvso_j
.Lvso_inext:
    inc     r13d
    jmp     .Lvso_i
.Lvso_merged:
    # remove box j: move last box into j, count--
    mov     r12d, dword ptr [rbx + VS_COUNT]
    dec     r12d
    mov     dword ptr [rbx + VS_COUNT], r12d
    cmp     r14d, r12d
    je      .Lvso_outer
    # dst = boxes + j*48; src = boxes + newcount*48
    mov     rdi, qword ptr [rbx + VS_BOXES]
    mov     eax, r14d
    imul    rax, rax, VS_BOX_BYTES
    add     rdi, rax
    mov     rsi, qword ptr [rbx + VS_BOXES]
    mov     eax, r12d
    imul    rax, rax, VS_BOX_BYTES
    add     rsi, rax
    call    vs_copy_box
    jmp     .Lvso_outer
.Lvso_done:
    mov     rax, rbx
    jmp     .Lvso_ret
.Lvso_fail:
    xor     eax, eax
.Lvso_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
