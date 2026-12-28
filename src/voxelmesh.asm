.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 19 - Greedy voxel mesher for a 16 x 16 x 16 world section
#
# Converts solid blocks in one section into merged rectangular faces.  For
# every axis (X/Y/Z) the mesher visits the 17 boundary planes and builds a
# 16 x 16 mask: a face exists when exactly one side of the plane is solid.
# Adjacent mask cells with the same block state and facing direction are
# greedily merged into the largest rectangle.  Faces that touch a non-solid
# block (including blocks in adjacent sections) are emitted; faces buried
# between two solid blocks are culled.
#
# API:
#   voxelmesh_section(rdi=world, rsi=blockTable,
#                     edx=cx, ecx=sy(0..23), r8d=cz,
#                     r9=out, [rsp+8]=maxQuads) -> eax quads or -1
#
# Output quad record (32 bytes, all dwords):
#   +0  origin X (world block coordinate of rectangle corner)
#   +4  origin Y
#   +8  origin Z
#   +12 width  (u extent)
#   +16 height (v extent)
#   +20 block state id
#   +24 face code: 0=-Y 1=+Y 2=-Z 3=+Z 4=-X 5=+X
#   +28 reserved (0)
#
# Face corner layout (vertex = origin + du*width + dv*height):
#   -Y/+Y faces: u=+X, v=+Z, plane at origin Y
#   -Z/+Z faces: u=+X, v=+Y, plane at origin Z
#   -X/+X faces: u=+Z, v=+Y, plane at origin X
#
# Examples:
#   single cube  -> 6 quads (1x1)
#   full 16^3    -> 6 quads (16x16)
#   two cubes    -> 10 quads (shared face culled)
#
# Static state (single-threaded): 1 KiB face mask in .bss.
# ---------------------------------------------------------------------------

.equ VM_CTX_WORLD, 0
.equ VM_CTX_TABLE, 8
.equ VM_CTX_BX, 16
.equ VM_CTX_BY, 20
.equ VM_CTX_BZ, 24
.equ VM_CTX_AXIS, 28
.equ VM_CTX_PLANE, 32
.equ VM_CTX_U, 36
.equ VM_CTX_V, 40
.equ VM_CTX_SIZE, 48

.section .bss
.align 16
vm_mask:
    .skip 1024
vm_no_merge:
    .byte 0

.section .text

# ---------------------------------------------------------------------------
# vm_local_to_world(rdi=ctx, esi=axisCoord)
#   -> eax=wx, edx=wy, ecx=wz   (leaf, custom 3-register return)
# ---------------------------------------------------------------------------
.type vm_local_to_world, @function
vm_local_to_world:
    mov     eax, dword ptr [rdi + VM_CTX_BX]
    mov     edx, dword ptr [rdi + VM_CTX_BY]
    mov     ecx, dword ptr [rdi + VM_CTX_BZ]
    mov     r8d, dword ptr [rdi + VM_CTX_AXIS]
    cmp     r8d, 1
    je      .Lvlw_y
    ja      .Lvlw_z
    # axis X: (coord, v, u)
    add     eax, esi
    add     edx, dword ptr [rdi + VM_CTX_V]
    add     ecx, dword ptr [rdi + VM_CTX_U]
    ret
.Lvlw_y:
    # axis Y: (u, coord, v)
    add     eax, dword ptr [rdi + VM_CTX_U]
    add     edx, esi
    add     ecx, dword ptr [rdi + VM_CTX_V]
    ret
.Lvlw_z:
    # axis Z: (u, v, coord)
    add     eax, dword ptr [rdi + VM_CTX_U]
    add     edx, dword ptr [rdi + VM_CTX_V]
    add     ecx, esi
    ret

# ---------------------------------------------------------------------------
# vm_state_solid(rdi=ctx, esi=axisCoord)
#   -> eax=block state, edx=solid flag (0/1)
# ---------------------------------------------------------------------------
.type vm_state_solid, @function
vm_state_solid:
    push    rbx
    sub     rsp, 16
    mov     rbx, rdi
    call    vm_local_to_world
    mov     rdi, qword ptr [rbx + VM_CTX_WORLD]
    mov     esi, eax
    # edx and ecx already hold wy / wz
    call    world_get_block
    mov     dword ptr [rsp], eax
    test    eax, eax
    jle     .Lvss_not_solid
    mov     rdi, qword ptr [rbx + VM_CTX_TABLE]
    mov     esi, eax
    call    bb_is_solid
    test    eax, eax
    jnz     .Lvss_solid_done
    mov     rdi, qword ptr [rbx + VM_CTX_TABLE]
    mov     esi, dword ptr [rsp]
    call    bb_is_liquid
.Lvss_solid_done:
    mov     edx, eax
    mov     eax, dword ptr [rsp]
    add     rsp, 16
    pop     rbx
    ret
.Lvss_not_solid:
    xor     edx, edx
    mov     eax, dword ptr [rsp]
    add     rsp, 16
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# vm_cell_key(rdi=ctx) -> eax mask key (0 = no face)
#   key = blockState * 2 + dirBit
#   dirBit 0 => face normal points toward negative axis
#   dirBit 1 => face normal points toward positive axis
# ---------------------------------------------------------------------------
.type vm_cell_key, @function
vm_cell_key:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     eax, dword ptr [rbx + VM_CTX_PLANE]
    test    eax, eax
    jz      .Lvck_plane0
    cmp     eax, 16
    je      .Lvck_plane16
    # interior plane: A at p-1, B at p
    mov     rdi, rbx
    lea     esi, [eax - 1]
    call    vm_state_solid
    mov     r12d, eax                   # stateA
    mov     r13d, edx                   # solidA
    mov     rdi, rbx
    mov     esi, dword ptr [rbx + VM_CTX_PLANE]
    call    vm_state_solid
    mov     r14d, eax                   # stateB
    mov     r15d, edx                   # solidB
    cmp     r13d, r15d
    je      .Lvck_zero
    test    r13d, r13d
    jnz     .Lvck_positive_a
    # B solid only -> negative-facing face
    lea     eax, [r14d + r14d]
    jmp     .Lvck_ret
.Lvck_positive_a:
    # A solid only -> positive-facing face
    lea     eax, [r12d + r12d + 1]
    jmp     .Lvck_ret
.Lvck_plane0:
    # only side B (coord 0) belongs to this section
    mov     rdi, rbx
    xor     esi, esi
    call    vm_state_solid
    mov     r12d, eax
    mov     r13d, edx
    test    r13d, r13d
    jz      .Lvck_zero
    mov     rdi, rbx
    mov     esi, -1
    call    vm_state_solid
    test    edx, edx
    jnz     .Lvck_zero
    lea     eax, [r12d + r12d]
    jmp     .Lvck_ret
.Lvck_plane16:
    # only side A (coord 15) belongs to this section
    mov     rdi, rbx
    mov     esi, 15
    call    vm_state_solid
    mov     r12d, eax
    mov     r13d, edx
    test    r13d, r13d
    jz      .Lvck_zero
    mov     rdi, rbx
    mov     esi, 16
    call    vm_state_solid
    test    edx, edx
    jnz     .Lvck_zero
    lea     eax, [r12d + r12d + 1]
    jmp     .Lvck_ret
.Lvck_zero:
    xor     eax, eax
.Lvck_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# voxelmesh_section
# ---------------------------------------------------------------------------
.global voxelmesh_section
.type voxelmesh_section, @function
voxelmesh_section:
    test    rdi, rdi
    jz      .Lvm_bad_early
    test    rsi, rsi
    jz      .Lvm_bad_early
    test    r9, r9
    jz      .Lvm_bad_early
    cmp     ecx, 23
    ja      .Lvm_bad_early
    cmp     dword ptr [rsp + 8], 1
    jl      .Lvm_bad_early
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 120
    mov     rbx, rdi                    # world
    mov     rbp, rsi                    # table
    mov     r12, r9                     # out
    mov     r13d, dword ptr [rsp + 176] # maxQuads (ret + 6 pushes + 120)
    xor     r14d, r14d                  # quad count
    # fill context
    mov     qword ptr [rsp + VM_CTX_WORLD], rbx
    mov     qword ptr [rsp + VM_CTX_TABLE], rbp
    shl     edx, 4
    mov     dword ptr [rsp + VM_CTX_BX], edx
    shl     ecx, 4
    sub     ecx, 64
    mov     dword ptr [rsp + VM_CTX_BY], ecx
    shl     r8d, 4
    mov     dword ptr [rsp + VM_CTX_BZ], r8d
    mov     dword ptr [rsp + 44], 0     # padding

    mov     dword ptr [rsp + VM_CTX_AXIS], 0
.Lvm_axis:
    mov     eax, dword ptr [rsp + VM_CTX_AXIS]
    cmp     eax, 3
    jge     .Lvm_done
    mov     dword ptr [rsp + VM_CTX_PLANE], 0
.Lvm_plane:
    mov     eax, dword ptr [rsp + VM_CTX_PLANE]
    cmp     eax, 17
    jge     .Lvm_next_axis

    # ---------------- build 16x16 mask ----------------
    mov     dword ptr [rsp + VM_CTX_V], 0
.Lvm_build_v:
    mov     eax, dword ptr [rsp + VM_CTX_V]
    cmp     eax, 16
    jge     .Lvm_build_done
    mov     dword ptr [rsp + VM_CTX_U], 0
.Lvm_build_u:
    mov     eax, dword ptr [rsp + VM_CTX_U]
    cmp     eax, 16
    jge     .Lvm_build_next_v
    lea     rdi, [rsp]
    call    vm_cell_key
    mov     ecx, dword ptr [rsp + VM_CTX_V]
    shl     ecx, 4
    add     ecx, dword ptr [rsp + VM_CTX_U]
    lea     rdx, [rip + vm_mask]
    mov     dword ptr [rdx + rcx*4], eax
    inc     dword ptr [rsp + VM_CTX_U]
    jmp     .Lvm_build_u
.Lvm_build_next_v:
    inc     dword ptr [rsp + VM_CTX_V]
    jmp     .Lvm_build_v
.Lvm_build_done:

    # ---------------- greedy rectangle scan ----------------
    mov     dword ptr [rsp + VM_CTX_V], 0
.Lvm_scan_v:
    mov     eax, dword ptr [rsp + VM_CTX_V]
    cmp     eax, 16
    jge     .Lvm_next_plane
    mov     dword ptr [rsp + VM_CTX_U], 0
.Lvm_scan_u:
    mov     eax, dword ptr [rsp + VM_CTX_U]
    cmp     eax, 16
    jge     .Lvm_scan_next_v
    mov     ecx, dword ptr [rsp + VM_CTX_V]
    shl     ecx, 4
    add     ecx, eax
    lea     rdx, [rip + vm_mask]
    mov     r8d, dword ptr [rdx + rcx*4]   # key
    test    r8d, r8d
    jnz     .Lvm_found
    inc     dword ptr [rsp + VM_CTX_U]
    jmp     .Lvm_scan_u
.Lvm_found:
    cmp     byte ptr [rip + vm_no_merge], 0
    je      .Lvm_merge_normal
    mov     r9d, 1
    mov     r10d, 1
    mov     dword ptr [rsp + 48], r9d
    mov     dword ptr [rsp + 52], r10d
    jmp     .Lvm_emit_check
.Lvm_merge_normal:
    # width: expand along u while key matches
    mov     r9d, 1                          # w
.Lvm_w_loop:
    mov     eax, dword ptr [rsp + VM_CTX_U]
    add     eax, r9d
    cmp     eax, 16
    jge     .Lvm_w_done
    mov     ecx, dword ptr [rsp + VM_CTX_V]
    shl     ecx, 4
    add     ecx, eax
    cmp     dword ptr [rdx + rcx*4], r8d
    jne     .Lvm_w_done
    inc     r9d
    jmp     .Lvm_w_loop
.Lvm_w_done:
    mov     dword ptr [rsp + 48], r9d       # w
    # height: expand along v while all w cells match key
    mov     r10d, 1                         # h
.Lvm_h_loop:
    mov     eax, dword ptr [rsp + VM_CTX_V]
    add     eax, r10d
    cmp     eax, 16
    jge     .Lvm_h_done
    shl     eax, 4
    add     eax, dword ptr [rsp + VM_CTX_U]
    xor     ecx, ecx
.Lvm_h_cells:
    cmp     ecx, r9d
    jge     .Lvm_h_ok
    cmp     dword ptr [rdx + rax*4], r8d
    jne     .Lvm_h_done
    inc     eax
    inc     ecx
    jmp     .Lvm_h_cells
.Lvm_h_ok:
    inc     r10d
    jmp     .Lvm_h_loop
.Lvm_h_done:
    mov     dword ptr [rsp + 52], r10d      # h

.Lvm_emit_check:
    # capacity check before touching output
    cmp     r14d, r13d
    jge     .Lvm_overflow

    # emit quad at out + count*32
    mov     eax, r14d
    shl     rax, 5
    lea     r11, [r12 + rax]
    mov     eax, dword ptr [rsp + VM_CTX_AXIS]
    mov     esi, dword ptr [rsp + VM_CTX_PLANE]  # p
    mov     ecx, dword ptr [rsp + VM_CTX_U]      # u
    mov     edi, dword ptr [rsp + VM_CTX_V]      # v
    cmp     eax, 1
    je      .Lvm_emit_y
    ja      .Lvm_emit_z
    # ---- X faces: origin (bx+p, by+v, bz+u), w along Z, h along Y
    mov     eax, dword ptr [rsp + VM_CTX_BX]
    add     eax, esi
    mov     dword ptr [r11 + 0], eax
    mov     eax, dword ptr [rsp + VM_CTX_BY]
    add     eax, edi
    mov     dword ptr [r11 + 4], eax
    mov     eax, dword ptr [rsp + VM_CTX_BZ]
    add     eax, ecx
    mov     dword ptr [r11 + 8], eax
    mov     eax, dword ptr [rsp + 48]
    mov     dword ptr [r11 + 12], eax       # w = Z extent
    mov     eax, dword ptr [rsp + 52]
    mov     dword ptr [r11 + 16], eax       # h = Y extent
    mov     eax, r8d
    and     eax, 1
    add     eax, 4                          # face 4/5
    jmp     .Lvm_emit_tail
.Lvm_emit_y:
    # ---- Y faces: origin (bx+u, by+p, bz+v), w along X, h along Z
    mov     eax, dword ptr [rsp + VM_CTX_BX]
    add     eax, ecx
    mov     dword ptr [r11 + 0], eax
    mov     eax, dword ptr [rsp + VM_CTX_BY]
    add     eax, esi
    mov     dword ptr [r11 + 4], eax
    mov     eax, dword ptr [rsp + VM_CTX_BZ]
    add     eax, edi
    mov     dword ptr [r11 + 8], eax
    mov     eax, dword ptr [rsp + 48]
    mov     dword ptr [r11 + 12], eax       # w = X extent
    mov     eax, dword ptr [rsp + 52]
    mov     dword ptr [r11 + 16], eax       # h = Z extent
    mov     eax, r8d
    and     eax, 1                          # face 0/1
    jmp     .Lvm_emit_tail
.Lvm_emit_z:
    # ---- Z faces: origin (bx+u, by+v, bz+p), w along X, h along Y
    mov     eax, dword ptr [rsp + VM_CTX_BX]
    add     eax, ecx
    mov     dword ptr [r11 + 0], eax
    mov     eax, dword ptr [rsp + VM_CTX_BY]
    add     eax, edi
    mov     dword ptr [r11 + 4], eax
    mov     eax, dword ptr [rsp + VM_CTX_BZ]
    add     eax, esi
    mov     dword ptr [r11 + 8], eax
    mov     eax, dword ptr [rsp + 48]
    mov     dword ptr [r11 + 12], eax       # w = X extent
    mov     eax, dword ptr [rsp + 52]
    mov     dword ptr [r11 + 16], eax       # h = Y extent
    mov     eax, r8d
    and     eax, 1
    add     eax, 2                          # face 2/3
.Lvm_emit_tail:
    mov     dword ptr [r11 + 24], eax       # face
    mov     eax, r8d
    shr     eax, 1
    mov     dword ptr [r11 + 20], eax       # block state
    mov     dword ptr [r11 + 28], 0
    inc     r14d

    # clear consumed rectangle
    xor     esi, esi                        # row offset 0..h-1
.Lvm_clear_v:
    cmp     esi, dword ptr [rsp + 52]
    jge     .Lvm_clear_done
    mov     eax, dword ptr [rsp + VM_CTX_V]
    add     eax, esi
    shl     eax, 4
    add     eax, dword ptr [rsp + VM_CTX_U]
    xor     ecx, ecx
.Lvm_clear_u:
    cmp     ecx, dword ptr [rsp + 48]
    jge     .Lvm_clear_next_v
    mov     dword ptr [rdx + rax*4], 0
    inc     eax
    inc     ecx
    jmp     .Lvm_clear_u
.Lvm_clear_next_v:
    inc     esi
    jmp     .Lvm_clear_v
.Lvm_clear_done:
    mov     eax, dword ptr [rsp + VM_CTX_U]
    add     eax, dword ptr [rsp + 48]
    mov     dword ptr [rsp + VM_CTX_U], eax
    jmp     .Lvm_scan_u
.Lvm_scan_next_v:
    inc     dword ptr [rsp + VM_CTX_V]
    jmp     .Lvm_scan_v
.Lvm_next_plane:
    inc     dword ptr [rsp + VM_CTX_PLANE]
    jmp     .Lvm_plane
.Lvm_next_axis:
    inc     dword ptr [rsp + VM_CTX_AXIS]
    jmp     .Lvm_axis

.Lvm_done:
    mov     eax, r14d
    add     rsp, 120
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lvm_overflow:
    mov     rax, -1
    add     rsp, 120
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lvm_bad_early:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
# voxelmesh_section_textured(...same args...) -> eax quads or -1
# Same visibility rules as voxelmesh_section, but emits 1x1 block faces so
# the world shader can vary each block face (per-block procedural texture).
# ---------------------------------------------------------------------------
.global voxelmesh_section_textured
.type voxelmesh_section_textured, @function
voxelmesh_section_textured:
    mov     rax, qword ptr [rsp + 8]
    mov     byte ptr [rip + vm_no_merge], 1
    sub     rsp, 16
    mov     qword ptr [rsp], rax
    call    voxelmesh_section
    add     rsp, 16
    mov     byte ptr [rip + vm_no_merge], 0
    ret

.section .note.GNU-stack,"",@progbits
