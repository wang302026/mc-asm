.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 10 - BlockPos packed-long helpers
#
# Packed layout (matches vanilla 26/12/26 bit layout):
#   bits  0..25  x (signed 26-bit)
#   bits 26..37  y (signed 12-bit)
#   bits 38..63  z (signed 26-bit)
#
# API:
#   blockpos_pack(edi=x, esi=y, edx=z) -> rax
#   blockpos_x / blockpos_y / blockpos_z (rdi=packed) -> eax signed
#   blockpos_offset_xyz(rdi=packed, esi=dx, edx=dy, ecx=dz) -> rax
#   blockpos_with_x(rdi=packed, esi=x) -> rax
#   blockpos_with_y(rdi=packed, esi=y) -> rax
#   blockpos_with_z(rdi=packed, esi=z) -> rax
#   blockpos_offset_dir(rdi=packed, esi=dir, edx=steps) -> rax
#   blockpos_above / blockpos_below (rdi=packed) -> rax
#   blockpos_north / blockpos_south / blockpos_west / blockpos_east (rdi) -> rax
#   blockpos_dist_sqr(rdi=a, rsi=b) -> xmm0 double
#   blockpos_dist_sqr_3d(xmm0=dx, xmm1=dy, xmm2=dz) -> xmm0 double
#   blockpos_manhattan(rdi=a, rsi=b) -> eax
#   blockpos_center_x / blockpos_center_y / blockpos_center_z (rdi) -> xmm0 double
# ---------------------------------------------------------------------------

.section .rodata
.align 8
bp_half:    .double 0.5

.section .text

.global blockpos_pack
.type blockpos_pack, @function
blockpos_pack:
    mov     eax, edi
    movsxd  rax, eax
    and     rax, 0x3FFFFFF
    movsxd  rcx, esi
    and     rcx, 0xFFF
    shl     rcx, 26
    or      rax, rcx
    movsxd  rcx, edx
    and     rcx, 0x3FFFFFF
    shl     rcx, 38
    or      rax, rcx
    ret

.global blockpos_x
.type blockpos_x, @function
blockpos_x:
    mov     rax, rdi
    shl     rax, 38
    sar     rax, 38
    ret

.global blockpos_y
.type blockpos_y, @function
blockpos_y:
    mov     rax, rdi
    shl     rax, 26
    sar     rax, 52
    ret

.global blockpos_z
.type blockpos_z, @function
blockpos_z:
    mov     rax, rdi
    sar     rax, 38
    ret

.global blockpos_offset_xyz
.type blockpos_offset_xyz, @function
blockpos_offset_xyz:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16
    mov     rbx, rdi
    mov     r12d, edx               # dy
    mov     r13d, ecx               # dz
    mov     dword ptr [rsp], esi    # dx
    call    blockpos_x
    add     eax, dword ptr [rsp]
    mov     dword ptr [rsp + 4], eax
    mov     rdi, rbx
    call    blockpos_y
    add     eax, r12d
    mov     dword ptr [rsp + 8], eax
    mov     rdi, rbx
    call    blockpos_z
    add     eax, r13d
    mov     edx, eax
    mov     edi, dword ptr [rsp + 4]
    mov     esi, dword ptr [rsp + 8]
    call    blockpos_pack
    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret

.global blockpos_with_x
.type blockpos_with_x, @function
blockpos_with_x:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    call    blockpos_y
    mov     r13d, eax
    mov     rdi, rbx
    call    blockpos_z
    mov     edx, eax
    mov     edi, r12d
    mov     esi, r13d
    call    blockpos_pack
    pop     r13
    pop     r12
    pop     rbx
    ret

.global blockpos_with_y
.type blockpos_with_y, @function
blockpos_with_y:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    call    blockpos_x
    mov     r13d, eax
    mov     rdi, rbx
    call    blockpos_z
    mov     edx, eax
    mov     edi, r13d
    mov     esi, r12d
    call    blockpos_pack
    pop     r13
    pop     r12
    pop     rbx
    ret

.global blockpos_with_z
.type blockpos_with_z, @function
blockpos_with_z:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    call    blockpos_x
    mov     r13d, eax
    mov     rdi, rbx
    call    blockpos_y
    mov     esi, eax
    mov     edi, r13d
    mov     edx, r12d
    call    blockpos_pack
    pop     r13
    pop     r12
    pop     rbx
    ret

.global blockpos_offset_dir
.type blockpos_offset_dir, @function
blockpos_offset_dir:
    # rdi=pos, esi=dir, edx=steps
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16
    mov     rbx, rdi
    mov     r12d, esi               # dir
    mov     r13d, edx               # steps
    mov     edi, r12d
    call    dir_x
    imul    eax, r13d
    mov     dword ptr [rsp], eax
    mov     edi, r12d
    call    dir_y
    imul    eax, r13d
    mov     dword ptr [rsp + 4], eax
    mov     edi, r12d
    call    dir_z
    imul    eax, r13d
    mov     dword ptr [rsp + 8], eax
    mov     rdi, rbx
    mov     esi, dword ptr [rsp]
    mov     edx, dword ptr [rsp + 4]
    mov     ecx, dword ptr [rsp + 8]
    call    blockpos_offset_xyz
    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret

.macro BP_STEP_WRAP name, dx, dy, dz
.global \name
.type \name, @function
\name:
    mov     esi, \dx
    mov     edx, \dy
    mov     ecx, \dz
    jmp     blockpos_offset_xyz
.endm

BP_STEP_WRAP blockpos_above, 0, 1, 0
BP_STEP_WRAP blockpos_below, 0, -1, 0
BP_STEP_WRAP blockpos_north, 0, 0, -1
BP_STEP_WRAP blockpos_south, 0, 0, 1
BP_STEP_WRAP blockpos_west, -1, 0, 0
BP_STEP_WRAP blockpos_east, 1, 0, 0

.global blockpos_dist_sqr_3d
.type blockpos_dist_sqr_3d, @function
blockpos_dist_sqr_3d:
    mulsd   xmm0, xmm0
    mulsd   xmm1, xmm1
    mulsd   xmm2, xmm2
    addsd   xmm0, xmm1
    addsd   xmm0, xmm2
    ret

.global blockpos_dist_sqr
.type blockpos_dist_sqr, @function
blockpos_dist_sqr:
    # rdi=a, rsi=b
    push    rbx
    push    r12
    push    r13
    sub     rsp, 24
    mov     rbx, rdi
    mov     r12, rsi
    call    blockpos_x
    mov     r13d, eax
    mov     rdi, r12
    call    blockpos_x
    sub     r13d, eax
    cvtsi2sd xmm0, r13d
    movsd   qword ptr [rsp], xmm0      # dx
    mov     rdi, rbx
    call    blockpos_y
    mov     r13d, eax
    mov     rdi, r12
    call    blockpos_y
    sub     r13d, eax
    cvtsi2sd xmm1, r13d
    movsd   qword ptr [rsp + 8], xmm1  # dy
    mov     rdi, rbx
    call    blockpos_z
    mov     r13d, eax
    mov     rdi, r12
    call    blockpos_z
    sub     r13d, eax
    cvtsi2sd xmm2, r13d
    movsd   xmm0, qword ptr [rsp]
    movsd   xmm1, qword ptr [rsp + 8]
    call    blockpos_dist_sqr_3d
    add     rsp, 24
    pop     r13
    pop     r12
    pop     rbx
    ret

.global blockpos_manhattan
.type blockpos_manhattan, @function
blockpos_manhattan:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12, rsi
    call    blockpos_x
    mov     r13d, eax
    mov     rdi, r12
    call    blockpos_x
    sub     r13d, eax
    mov     edi, r13d
    call    dir_abs_i32
    mov     r14d, eax
    mov     rdi, rbx
    call    blockpos_y
    mov     r13d, eax
    mov     rdi, r12
    call    blockpos_y
    sub     r13d, eax
    mov     edi, r13d
    call    dir_abs_i32
    add     r14d, eax
    mov     rdi, rbx
    call    blockpos_z
    mov     r13d, eax
    mov     rdi, r12
    call    blockpos_z
    sub     r13d, eax
    mov     edi, r13d
    call    dir_abs_i32
    add     eax, r14d
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.macro BP_CENTER_FN name, coordfn
.global \name
.type \name, @function
\name:
    sub     rsp, 8
    call    \coordfn
    cvtsi2sd xmm0, eax
    addsd   xmm0, qword ptr [rip + bp_half]
    add     rsp, 8
    ret
.endm

BP_CENTER_FN blockpos_center_x, blockpos_x
BP_CENTER_FN blockpos_center_y, blockpos_y
BP_CENTER_FN blockpos_center_z, blockpos_z

.section .note.GNU-stack,"",@progbits
