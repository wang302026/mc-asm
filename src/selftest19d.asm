.intel_syntax noprefix

.section .bss
.align 16
t19d_out: .skip 16384
t19d_mask: .skip 8

.section .rodata
n19d_w:        .asciz "voxelmesh.world.create"
n19d_table:    .asciz "voxelmesh.table.get"
n19d_empty:    .asciz "voxelmesh.empty.zero.quads"
n19d_single:   .asciz "voxelmesh.single.six.quads"
n19d_third:    .asciz "voxelmesh.single.third.face.mask"
n19d_w1:       .asciz "voxelmesh.single.width.one"
n19d_h1:       .asciz "voxelmesh.single.height.one"
n19d_state1:   .asciz "voxelmesh.single.state.stone"
n19d_pair:     .asciz "voxelmesh.pair.merged.six.quads"
n19d_topcnt:   .asciz "voxelmesh.pair.one.top.quad"
n19d_topw:     .asciz "voxelmesh.pair.top.width.two"
n19d_toph:     .asciz "voxelmesh.pair.top.height.one"
n19d_topx:     .asciz "voxelmesh.pair.top.origin.x"
n19d_topy:     .asciz "voxelmesh.pair.top.origin.y"
n19d_topz:     .asciz "voxelmesh.pair.top.origin.z"
n19d_tops:     .asciz "voxelmesh.pair.top.state"
n19d_diff:     .asciz "voxelmesh.different.states.twelve.quads"
n19d_cull:     .asciz "voxelmesh.boundary.top.culled.five"
n19d_nocull:   .asciz "voxelmesh.boundary.no.plusy.face"
n19d_neg:      .asciz "voxelmesh.negative.block.six.quads"
n19d_negtop:   .asciz "voxelmesh.negative.top.face1.count"
n19d_negtopx:  .asciz "voxelmesh.negative.top.origin.x"
n19d_negtopy:  .asciz "voxelmesh.negative.top.origin.y"
n19d_negtopz:  .asciz "voxelmesh.negative.top.origin.z"
n19d_glass:    .asciz "voxelmesh.glass.single.six"
n19d_torch:    .asciz "voxelmesh.torch.non.solid.zero"
n19d_stonetorch: .asciz "voxelmesh.stone.plus.torch.stone.six"
n19d_cap:      .asciz "voxelmesh.small.cap.overflows"
n19d_badw:     .asciz "voxelmesh.null.world"
n19d_badt:     .asciz "voxelmesh.null.table"
n19d_bado:     .asciz "voxelmesh.null.out"
n19d_badsy:    .asciz "voxelmesh.sy.out.of.range"
n19d_badcap:   .asciz "voxelmesh.cap.zero"
n19d_full:     .asciz "voxelmesh.full.section.six.quads"
n19d_fullw:    .asciz "voxelmesh.full.section.width.16"
n19d_fullh:    .asciz "voxelmesh.full.section.height.16"
n19d_fullmask: .asciz "voxelmesh.full.section.face.mask"

.section .text

.macro C19D reg, val, lbl
    mov     rdi, \reg
    mov     rsi, \val
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

# mesh(world, table, cx, sy, cz, cap) -> count in eax; uses t19d_out
.macro MESH19D cx, sy, cz, cap, exp, lbl
    mov     rdi, rbx
    mov     rsi, rbp
    mov     edx, \cx
    mov     ecx, \sy
    mov     r8d, \cz
    lea     r9, [rip + t19d_out]
    sub     rsp, 16
    mov     dword ptr [rsp], \cap
    call    voxelmesh_section
    add     rsp, 16
    C19D    rax, \exp, \lbl
.endm

.global selftest19d_main
.type selftest19d_main, @function
selftest19d_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 40

    mov     edi, 1921
    xor     esi, esi
    xor     edx, edx
    call    world_create
    mov     rbx, rax
    test    rbx, rbx
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n19d_w]
    call    rt_check_eq
    call    bb_builtin_table
    mov     rbp, rax
    test    rbp, rbp
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n19d_table]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    mov     rdi, rbx
    mov     esi, -1
    mov     edx, -1
    call    world_get_or_create_chunk

    # ---------------- empty world ----------------
    MESH19D 0, 4, 0, 256, 0, n19d_empty

    # ---------------- single stone at (0,0,0), section sy=4 baseY=0 ----------------
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 1
    call    world_set_block
    MESH19D 0, 4, 0, 256, 6, n19d_single

    # inspect six quads: face mask, w/h/state
    xor     r12d, r12d                  # mask
    xor     r13d, r13d                  # i
    mov     r14d, 6
    lea     r15, [rip + t19d_out]
.L19d_single_loop:
    cmp     r13d, r14d
    jge     .L19d_single_done
    mov     eax, r13d
    shl     rax, 5
    lea     rcx, [r15 + rax]
    mov     edx, dword ptr [rcx + 24]   # face
    cmp     edx, 6
    jae     .L19d_single_skip
    mov     eax, 1
    mov     ecx, edx
    shl     eax, cl
    or      r12d, eax
.L19d_single_skip:
    inc     r13d
    jmp     .L19d_single_loop
.L19d_single_done:
    C19D    r12, 0x3f, n19d_third

    # width, height, state for each of 6 quads must be 1,1,1
    xor     r12d, r12d
.L19d_single_fields:
    cmp     r12d, 6
    jge     .L19d_single_fields_done
    mov     eax, r12d
    shl     rax, 5
    lea     rcx, [r15 + rax]
    mov     edi, dword ptr [rcx + 12]
    C19D    rdi, 1, n19d_w1
    mov     edi, dword ptr [rcx + 16]
    C19D    rdi, 1, n19d_h1
    mov     edi, dword ptr [rcx + 20]
    C19D    rdi, 1, n19d_state1
    inc     r12d
    jmp     .L19d_single_fields
.L19d_single_fields_done:

    # clear world block (0,0,0)
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    xor     r8d, r8d
    call    world_set_block

    # ---------------- pair of stone blocks at (5,0,5),(6,0,5) ----------------
    mov     rdi, rbx
    mov     esi, 5
    xor     edx, edx
    mov     ecx, 5
    mov     r8d, 1
    call    world_set_block
    mov     rdi, rbx
    mov     esi, 6
    xor     edx, edx
    mov     ecx, 5
    mov     r8d, 1
    call    world_set_block
    MESH19D 0, 4, 0, 256, 6, n19d_pair
    # locate +Y face
    xor     r12d, r12d                  # count top quads
    xor     r13d, r13d                  # top ptr
    xor     ecx, ecx
.L19d_top_find:
    cmp     ecx, 6
    jge     .L19d_top_done
    mov     eax, ecx
    shl     rax, 5
    lea     rdx, [r15 + rax]
    cmp     dword ptr [rdx + 24], 1
    jne     .L19d_top_next
    inc     r12d
    mov     r13, rdx
.L19d_top_next:
    inc     ecx
    jmp     .L19d_top_find
.L19d_top_done:
    C19D    r12, 1, n19d_topcnt
    mov     edi, dword ptr [r13 + 12]
    C19D    rdi, 2, n19d_topw
    mov     edi, dword ptr [r13 + 16]
    C19D    rdi, 1, n19d_toph
    mov     edi, dword ptr [r13 + 0]
    C19D    rdi, 5, n19d_topx
    mov     edi, dword ptr [r13 + 4]
    C19D    rdi, 1, n19d_topy
    mov     edi, dword ptr [r13 + 8]
    C19D    rdi, 5, n19d_topz
    mov     edi, dword ptr [r13 + 20]
    C19D    rdi, 1, n19d_tops

    # ---------------- different states do not merge: (6,0,5)=glass ----------------
    mov     rdi, rbx
    mov     esi, 6
    xor     edx, edx
    mov     ecx, 5
    mov     r8d, 2
    call    world_set_block
    MESH19D 0, 4, 0, 256, 10, n19d_diff
    # reset (6,0,5) stone then clear pair
    mov     rdi, rbx
    mov     esi, 5
    xor     edx, edx
    mov     ecx, 5
    xor     r8d, r8d
    call    world_set_block
    mov     rdi, rbx
    mov     esi, 6
    xor     edx, edx
    mov     ecx, 5
    xor     r8d, r8d
    call    world_set_block

    # ---------------- glass single (2,0,2) state 2 is solid ----------------
    mov     rdi, rbx
    mov     esi, 2
    xor     edx, edx
    mov     ecx, 2
    mov     r8d, 2
    call    world_set_block
    MESH19D 0, 4, 0, 256, 6, n19d_glass
    mov     rdi, rbx
    mov     esi, 2
    xor     edx, edx
    mov     ecx, 2
    xor     r8d, r8d
    call    world_set_block

    # ---------------- boundary culling across sections ----------------
    mov     rdi, rbx
    mov     esi, 7
    mov     edx, 15
    mov     ecx, 7
    mov     r8d, 1
    call    world_set_block
    mov     rdi, rbx
    mov     esi, 7
    mov     edx, 16
    mov     ecx, 7
    mov     r8d, 1
    call    world_set_block
    MESH19D 0, 4, 0, 256, 5, n19d_cull
    # ensure no +Y face among 5 quads
    xor     r12d, r12d
    xor     ecx, ecx
.L19d_cull_loop:
    cmp     ecx, 5
    jge     .L19d_cull_done
    mov     eax, ecx
    shl     rax, 5
    lea     rdx, [r15 + rax]
    cmp     dword ptr [rdx + 24], 1
    sete    al
    movzx   eax, al
    add     r12d, eax
    inc     ecx
    jmp     .L19d_cull_loop
.L19d_cull_done:
    C19D    r12, 0, n19d_nocull
    # clear y15 and y16 blocks
    mov     rdi, rbx
    mov     esi, 7
    mov     edx, 15
    mov     ecx, 7
    xor     r8d, r8d
    call    world_set_block
    mov     rdi, rbx
    mov     esi, 7
    mov     edx, 16
    mov     ecx, 7
    xor     r8d, r8d
    call    world_set_block

    # ---------------- negative chunk block (-1,0,-1) ----------------
    mov     rdi, rbx
    mov     esi, -1
    xor     edx, edx
    mov     ecx, -1
    mov     r8d, 1
    call    world_set_block
    MESH19D -1, 4, -1, 256, 6, n19d_neg
    xor     r12d, r12d                  # top count
    xor     r13d, r13d                  # top ptr
    xor     ecx, ecx
.L19d_neg_find:
    cmp     ecx, 6
    jge     .L19d_neg_done
    mov     eax, ecx
    shl     rax, 5
    lea     rdx, [r15 + rax]
    cmp     dword ptr [rdx + 24], 1
    jne     .L19d_neg_next
    inc     r12d
    mov     r13, rdx
.L19d_neg_next:
    inc     ecx
    jmp     .L19d_neg_find
.L19d_neg_done:
    C19D    r12, 1, n19d_negtop
    mov     edi, dword ptr [r13 + 0]
    C19D    rdi, 0xffffffff, n19d_negtopx
    mov     edi, dword ptr [r13 + 4]
    C19D    rdi, 1, n19d_negtopy
    mov     edi, dword ptr [r13 + 8]
    C19D    rdi, 0xffffffff, n19d_negtopz

    # ---------------- torch non-solid, stone next to torch ----------------
    mov     rdi, rbx
    mov     esi, 10
    xor     edx, edx
    mov     ecx, 10
    mov     r8d, 5
    call    world_set_block
    MESH19D 0, 4, 0, 256, 0, n19d_torch
    mov     rdi, rbx
    mov     esi, 11
    xor     edx, edx
    mov     ecx, 10
    mov     r8d, 1
    call    world_set_block
    MESH19D 0, 4, 0, 256, 6, n19d_stonetorch
    # cleanup torch & stone
    mov     rdi, rbx
    mov     esi, 10
    xor     edx, edx
    mov     ecx, 10
    xor     r8d, r8d
    call    world_set_block
    mov     rdi, rbx
    mov     esi, 11
    xor     edx, edx
    mov     ecx, 10
    xor     r8d, r8d
    call    world_set_block

    # ---------------- capacity overflow & bad arguments ----------------
    mov     rdi, rbx
    mov     esi, 12
    xor     edx, edx
    mov     ecx, 12
    mov     r8d, 1
    call    world_set_block
    mov     rdi, rbx
    mov     rsi, rbp
    xor     edx, edx
    mov     ecx, 4
    xor     r8d, r8d
    lea     r9, [rip + t19d_out]
    sub     rsp, 16
    mov     dword ptr [rsp], 5
    call    voxelmesh_section
    add     rsp, 16
    C19D    rax, -1, n19d_cap
    mov     rdi, rbx
    mov     esi, 12
    xor     edx, edx
    mov     ecx, 12
    xor     r8d, r8d
    call    world_set_block

    xor     edi, edi
    mov     rsi, rbp
    xor     edx, edx
    mov     ecx, 4
    xor     r8d, r8d
    lea     r9, [rip + t19d_out]
    sub     rsp, 16
    mov     dword ptr [rsp], 16
    call    voxelmesh_section
    add     rsp, 16
    C19D    rax, -1, n19d_badw

    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 4
    xor     r8d, r8d
    lea     r9, [rip + t19d_out]
    sub     rsp, 16
    mov     dword ptr [rsp], 16
    call    voxelmesh_section
    add     rsp, 16
    C19D    rax, -1, n19d_badt

    mov     rdi, rbx
    mov     rsi, rbp
    xor     edx, edx
    mov     ecx, 4
    xor     r8d, r8d
    xor     r9d, r9d
    sub     rsp, 16
    mov     dword ptr [rsp], 16
    call    voxelmesh_section
    add     rsp, 16
    C19D    rax, -1, n19d_bado

    mov     rdi, rbx
    mov     rsi, rbp
    xor     edx, edx
    mov     ecx, 24
    xor     r8d, r8d
    lea     r9, [rip + t19d_out]
    sub     rsp, 16
    mov     dword ptr [rsp], 16
    call    voxelmesh_section
    add     rsp, 16
    C19D    rax, -1, n19d_badsy

    mov     rdi, rbx
    mov     rsi, rbp
    xor     edx, edx
    mov     ecx, 4
    xor     r8d, r8d
    lea     r9, [rip + t19d_out]
    sub     rsp, 16
    mov     dword ptr [rsp], 0
    call    voxelmesh_section
    add     rsp, 16
    C19D    rax, -1, n19d_badcap

    # ---------------- full 16^3 stone section ----------------
    xor     r12d, r12d                  # x
.L19d_fill_x:
    cmp     r12d, 16
    jge     .L19d_fill_done
    xor     r13d, r13d                  # y
.L19d_fill_y:
    cmp     r13d, 16
    jge     .L19d_fill_next_x
    xor     r14d, r14d                  # z
.L19d_fill_z:
    cmp     r14d, 16
    jge     .L19d_fill_next_y
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, r14d
    mov     r8d, 1
    call    world_set_block
    inc     r14d
    jmp     .L19d_fill_z
.L19d_fill_next_y:
    inc     r13d
    jmp     .L19d_fill_y
.L19d_fill_next_x:
    inc     r12d
    jmp     .L19d_fill_x
.L19d_fill_done:
    MESH19D 0, 4, 0, 256, 6, n19d_full
    xor     r12d, r12d                  # face mask
    xor     r13d, r13d                  # i
.L19d_full_loop:
    cmp     r13d, 6
    jge     .L19d_full_done
    mov     eax, r13d
    shl     rax, 5
    lea     rcx, [r15 + rax]
    mov     edi, dword ptr [rcx + 12]
    C19D    rdi, 16, n19d_fullw
    mov     edi, dword ptr [rcx + 16]
    C19D    rdi, 16, n19d_fullh
    mov     edx, dword ptr [rcx + 24]
    cmp     edx, 6
    jae     .L19d_full_skip
    mov     eax, 1
    mov     ecx, edx
    shl     eax, cl
    or      r12d, eax
.L19d_full_skip:
    inc     r13d
    jmp     .L19d_full_loop
.L19d_full_done:
    C19D    r12, 0x3f, n19d_fullmask

    add     rsp, 40
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
