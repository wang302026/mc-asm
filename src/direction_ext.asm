.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 10 - Direction extras (Mojang Direction ordinals)
#   0 DOWN, 1 UP, 2 NORTH, 3 SOUTH, 4 WEST, 5 EAST
#
# API:
#   dir_opposite(edi) -> eax
#   dir_x / dir_y / dir_z (edi) -> eax (-1/0/1)
#   dir_step_x / dir_step_y / dir_step_z (edi=dir, esi=steps) -> eax
#   dir_axis(edi) -> eax 0=X 1=Y 2=Z
#   dir_is_horizontal(edi) -> eax 0/1
#   dir_rotate_clockwise(edi) / dir_rotate_counterclockwise(edi) -> eax
#   dir_from_normal(edi=nx, esi=ny, edx=nz) -> eax
#   dir_from_step(edi=dx, esi=dy, edx=dz) -> eax  (same dominance rule)
# Dominance rule (matches Direction.fromNormal):
#   if |ny| >= |nx| and |ny| >= |nz|: ny > 0 ? UP : DOWN
#   else if |nx| >= |nz|: nx > 0 ? EAST : WEST
#   else: nz > 0 ? SOUTH : NORTH
# ---------------------------------------------------------------------------

.section .rodata
dir_opp_table:      .byte 1, 0, 3, 2, 5, 4
dir_x_table:        .long 0, 0, 0, 0, -1, 1
dir_y_table:        .long -1, 1, 0, 0, 0, 0
dir_z_table:        .long 0, 0, -1, 1, 0, 0
dir_axis_table:     .byte 1, 1, 2, 2, 0, 0
dir_cw_table:       .byte 1, 0, 5, 4, 2, 3
dir_ccw_table:      .byte 1, 0, 4, 5, 3, 2

.section .text

.global dir_opposite
.type dir_opposite, @function
dir_opposite:
    xor     eax, eax
    cmp     edi, 5
    ja      .Ldir_opp_ret
    lea     rcx, [rip + dir_opp_table]
    movzx   eax, byte ptr [rcx + rdi]
.Ldir_opp_ret:
    ret

.macro DIR_TABLE_FN name, table
.global \name
.type \name, @function
\name:
    xor     eax, eax
    cmp     edi, 5
    ja      .Ldtf_end_\@
    lea     rcx, [rip + \table]
    mov     eax, dword ptr [rcx + rdi*4]
.Ldtf_end_\@:
    ret
.endm

DIR_TABLE_FN dir_x, dir_x_table
DIR_TABLE_FN dir_y, dir_y_table
DIR_TABLE_FN dir_z, dir_z_table

.macro DIR_STEP_FN name, delta
.global \name
.type \name, @function
\name:
    push    rbx
    mov     ebx, esi
    call    \delta
    imul    eax, ebx
    pop     rbx
    ret
.endm

DIR_STEP_FN dir_step_x, dir_x
DIR_STEP_FN dir_step_y, dir_y
DIR_STEP_FN dir_step_z, dir_z

.global dir_axis
.type dir_axis, @function
dir_axis:
    xor     eax, eax
    cmp     edi, 5
    ja      .Ldir_axis_ret
    lea     rcx, [rip + dir_axis_table]
    movzx   eax, byte ptr [rcx + rdi]
.Ldir_axis_ret:
    ret

.global dir_is_horizontal
.type dir_is_horizontal, @function
dir_is_horizontal:
    cmp     edi, 5
    ja      .Ldir_ih_no
    cmp     edi, 2
    setae   al
    movzx   eax, al
    ret
.Ldir_ih_no:
    xor     eax, eax
    ret

.macro DIR_ROT_FN name, table
.global \name
.type \name, @function
\name:
    cmp     edi, 5
    ja      .Ldrf_bad_\@
    lea     rcx, [rip + \table]
    movzx   eax, byte ptr [rcx + rdi]
    ret
.Ldrf_bad_\@:
    mov     eax, edi
    ret
.endm

DIR_ROT_FN dir_rotate_clockwise, dir_cw_table
DIR_ROT_FN dir_rotate_counterclockwise, dir_ccw_table

# abs helper: edi -> eax
.global dir_abs_i32
.type dir_abs_i32, @function
dir_abs_i32:
    mov     eax, edi
    test    eax, eax
    jns     .Ldai_ret
    neg     eax
.Ldai_ret:
    ret

.global dir_from_normal
.type dir_from_normal, @function
dir_from_normal:
    # edi=nx, esi=ny, edx=nz
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 8
    mov     ebx, edi                # nx
    mov     r12d, esi               # ny
    mov     r13d, edx               # nz
    call    dir_abs_i32
    mov     r14d, eax               # |nx|
    mov     edi, r12d
    call    dir_abs_i32
    mov     r15d, eax               # |ny|
    mov     edi, r13d
    call    dir_abs_i32
    mov     dword ptr [rsp], eax    # |nz|
    # y dominant?
    cmp     r15d, r14d
    jb      .Ldfn_x_or_z
    cmp     r15d, dword ptr [rsp]
    jb      .Ldfn_x_or_z
    test    r12d, r12d
    jg      .Ldfn_up
    xor     eax, eax                # DOWN
    jmp     .Ldfn_ret
.Ldfn_up:
    mov     eax, 1
    jmp     .Ldfn_ret
.Ldfn_x_or_z:
    cmp     r14d, dword ptr [rsp]
    jb      .Ldfn_z
    test    ebx, ebx
    jg      .Ldfn_east
    mov     eax, 4                  # WEST
    jmp     .Ldfn_ret
.Ldfn_east:
    mov     eax, 5                  # EAST
    jmp     .Ldfn_ret
.Ldfn_z:
    test    r13d, r13d
    jg      .Ldfn_south
    mov     eax, 2                  # NORTH
    jmp     .Ldfn_ret
.Ldfn_south:
    mov     eax, 3                  # SOUTH
.Ldfn_ret:
    add     rsp, 8
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global dir_from_step
.type dir_from_step, @function
dir_from_step:
    jmp     dir_from_normal

.section .note.GNU-stack,"",@progbits
