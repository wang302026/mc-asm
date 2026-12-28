.intel_syntax noprefix

# ---------------------------------------------------------------------------
# L0 world base primitives (core subsets of 26.3 BlockPos / Direction)
#
# BlockPos packed long layout (26.3):
#   bits  0..11  Y (12-bit signed, sign-extended to 32-bit int)
#   bits 12..37  Z (26-bit signed)
#   bits 38..63  X (26-bit signed)
#   masks: X/Z = 0x03FFFFFF, Y = 0x00000FFF
#
# Direction ids match enum/data3d values:
#   0=DOWN, 1=UP, 2=NORTH, 3=SOUTH, 4=WEST, 5=EAST
#   Axis ids: X=0, Y=1, Z=2
# ---------------------------------------------------------------------------

.equ BP_X_MASK, 0x03FFFFFF
.equ BP_Y_MASK, 0x00000FFF

.section .rodata
dir_step_x_table:
    .byte 0, 0, 0, 0, -1, 1
dir_step_y_table:
    .byte -1, 1, 0, 0, 0, 0
dir_step_z_table:
    .byte 0, 0, -1, 1, 0, 0
dir_opposite_table:
    .byte 1, 0, 3, 2, 5, 4
dir_axis_table:
    .byte 1, 1, 2, 2, 0, 0        # Axis: X=0 Y=1 Z=2
dir_axis_dir_table:
    .byte -1, 1, -1, 1, -1, 1     # AxisDirection step: +/-1
dir_2d_table:
    .long -1, -1, 2, 0, 1, 3      # data2d: vertical = -1

.section .text

# ---------------------------------------------------------------------------
# BlockPos
# ---------------------------------------------------------------------------
.global blockpos_as_long
.type blockpos_as_long, @function
# (edi=x, esi=y, edx=z) -> rax=packed
blockpos_as_long:
    mov     eax, edi
    and     rax, BP_X_MASK
    shl     rax, 38
    mov     ecx, esi
    and     rcx, BP_Y_MASK
    or      rax, rcx
    mov     edx, edx
    and     rdx, BP_X_MASK
    shl     rdx, 12
    or      rax, rdx
    ret

.global blockpos_get_x
.type blockpos_get_x, @function
blockpos_get_x:
    mov     rax, rdi
    sar     rax, 38
    ret

.global blockpos_get_y
.type blockpos_get_y, @function
blockpos_get_y:
    mov     rax, rdi
    shl     rax, 52
    sar     rax, 52
    ret

.global blockpos_get_z
.type blockpos_get_z, @function
blockpos_get_z:
    mov     rax, rdi
    shl     rax, 26
    sar     rax, 38
    ret

# (rdi=packed, esi=dx, edx=dy, ecx=dz) -> rax=new packed
.global blockpos_offset
.type blockpos_offset, @function
blockpos_offset:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    # new x
    mov     rax, rdi
    sar     rax, 38
    add     eax, esi
    mov     r12d, eax
    # new y
    mov     rax, rbx
    shl     rax, 52
    sar     rax, 52
    add     eax, edx
    mov     r13d, eax
    # new z
    mov     rax, rbx
    shl     rax, 26
    sar     rax, 38
    add     eax, ecx
    mov     r14d, eax
    mov     edi, r12d
    mov     esi, r13d
    mov     edx, r14d
    call    blockpos_as_long
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# rdi=packed -> rax = packed & -16 (flat index, y bits cleared)
.global blockpos_get_flat_index
.type blockpos_get_flat_index, @function
blockpos_get_flat_index:
    mov     rax, rdi
    and     rax, -16
    ret

# ---------------------------------------------------------------------------
# Direction (core subset)
# ---------------------------------------------------------------------------
# normalize data via Mth.abs(data % 6) -> eax in 0..5
.type direction_normalize, @function
direction_normalize:
    mov     eax, edi
    cdq
    mov     ecx, 6
    idiv    ecx
    mov     eax, edx
    mov     ecx, eax
    sar     ecx, 31
    xor     eax, ecx
    sub     eax, ecx
    ret

.global direction_step_x
.type direction_step_x, @function
direction_step_x:
    call    direction_normalize
    lea     rcx, [rip + dir_step_x_table]
    movsx   eax, byte ptr [rcx + rax]
    ret

.global direction_step_y
.type direction_step_y, @function
direction_step_y:
    call    direction_normalize
    lea     rcx, [rip + dir_step_y_table]
    movsx   eax, byte ptr [rcx + rax]
    ret

.global direction_step_z
.type direction_step_z, @function
direction_step_z:
    call    direction_normalize
    lea     rcx, [rip + dir_step_z_table]
    movsx   eax, byte ptr [rcx + rax]
    ret

.global direction_opposite
.type direction_opposite, @function
direction_opposite:
    call    direction_normalize
    lea     rcx, [rip + dir_opposite_table]
    movzx   eax, byte ptr [rcx + rax]
    ret

.global direction_get_axis
.type direction_get_axis, @function
direction_get_axis:
    call    direction_normalize
    lea     rcx, [rip + dir_axis_table]
    movzx   eax, byte ptr [rcx + rax]
    ret

.global direction_get_axis_direction
.type direction_get_axis_direction, @function
direction_get_axis_direction:
    call    direction_normalize
    lea     rcx, [rip + dir_axis_dir_table]
    movsx   eax, byte ptr [rcx + rax]
    ret

.global direction_get_2d_data
.type direction_get_2d_data, @function
direction_get_2d_data:
    call    direction_normalize
    lea     rcx, [rip + dir_2d_table]
    mov     eax, dword ptr [rcx + rax * 4]
    ret

.global direction_is_horizontal
.type direction_is_horizontal, @function
direction_is_horizontal:
    call    direction_normalize
    cmp     eax, 2
    setae   al
    movzx   eax, al
    ret

.section .note.GNU-stack,"",@progbits
