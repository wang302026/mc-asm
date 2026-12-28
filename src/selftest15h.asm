.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 8 selftests: portal frame check + fill
# ---------------------------------------------------------------------------

.section .bss
.align 16
s15h_out: .skip 32

.section .rodata
n_po_cx:     .asciz "portal.x.valid.check"
n_po_cw:     .asciz "portal.x.valid.width"
n_po_ch:     .asciz "portal.x.valid.height"
n_po_z_no:   .asciz "portal.x.plane_z_reject"
n_po_fx:     .asciz "portal.x.fill_ok"
n_po_cnt6:   .asciz "portal.x.fill.count6"
n_po_cell:   .asciz "portal.x.fill.cell_state"
n_po_frame:  .asciz "portal.x.frame_kept"
n_po_fx2:    .asciz "portal.x.refill_reject"
n_po_cx2:    .asciz "portal.x.refill_check_reject"
n_po_holec:  .asciz "portal.hole.check_reject"
n_po_holef:  .asciz "portal.hole.fill_reject"
n_po_holecell:.asciz "portal.hole.interior_untouched"
n_po_fixc:   .asciz "portal.hole.fixed_check"
n_po_fixf:   .asciz "portal.hole.fixed_fill"
n_po_fixcnt: .asciz "portal.hole.fixed_count6"
n_po_wc:     .asciz "portal.wide3x4.check"
n_po_ww:     .asciz "portal.wide3x4.width"
n_po_wh:     .asciz "portal.wide3x4.height"
n_po_wf:     .asciz "portal.wide3x4.fill"
n_po_wcnt:   .asciz "portal.wide3x4.count12"
n_po_wcell:  .asciz "portal.wide3x4.portal_cell"
n_po_wframe: .asciz "portal.wide3x4.frame_kept"
n_po_wz:     .asciz "portal.wide3x4.z_reject"
n_po_zc:     .asciz "portal.z.check"
n_po_zw:     .asciz "portal.z.width"
n_po_zh:     .asciz "portal.z.height"
n_po_zx:     .asciz "portal.z.x_reject"
n_po_zf:     .asciz "portal.z.fill"
n_po_zcnt:   .asciz "portal.z.count9"
n_po_zcell:  .asciz "portal.z.cell_state"
n_po_zframe: .asciz "portal.z.frame_kept"
n_po_zf2:    .asciz "portal.z.refill_reject"
n_po_corner0:.asciz "portal.corner.check_reject"
n_po_corner1:.asciz "portal.corner.fixed_check"
n_po_cornerf:.asciz "portal.corner.fill"
n_po_cornercnt:.asciz "portal.corner.count6"
n_po_nullw:  .asciz "portal.null_world_reject"
n_po_nullo:  .asciz "portal.null_out_reject"

.section .text

# h_build_x_frame(rdi=world, esi=x, edx=y, ecx=z, r8d=w, r9d=h)
.type h_build_x_frame, @function
h_build_x_frame:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    mov     r15d, r8d
    mov     dword ptr [rsp + 0], r9d
    # bottom: bx=-1..w
    mov     ebp, -1
.Lhx_bot:
    cmp     ebp, r15d
    jg      .Lhx_bot_done
    mov     rdi, rbx
    lea     rsi, [r12 + rbp]
    lea     rdx, [r13 - 1]
    mov     ecx, r14d
    mov     r8d, 49
    call    world_set_block
    inc     ebp
    jmp     .Lhx_bot
.Lhx_bot_done:
    mov     ebp, -1
.Lhx_top:
    cmp     ebp, r15d
    jg      .Lhx_top_done
    mov     rdi, rbx
    lea     rsi, [r12 + rbp]
    mov     edx, r13d
    add     edx, dword ptr [rsp + 0]
    mov     ecx, r14d
    mov     r8d, 49
    call    world_set_block
    inc     ebp
    jmp     .Lhx_top
.Lhx_top_done:
    xor     ebp, ebp
.Lhx_side:
    cmp     ebp, dword ptr [rsp + 0]
    jge     .Lhx_done
    mov     rdi, rbx
    lea     rsi, [r12 - 1]
    lea     rdx, [r13 + rbp]
    mov     ecx, r14d
    mov     r8d, 49
    call    world_set_block
    mov     rdi, rbx
    lea     rsi, [r12 + r15]
    lea     rdx, [r13 + rbp]
    mov     ecx, r14d
    mov     r8d, 49
    call    world_set_block
    inc     ebp
    jmp     .Lhx_side
.Lhx_done:
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# h_build_z_frame(rdi=world, esi=x, edx=y, ecx=z, r8d=w, r9d=h)
.type h_build_z_frame, @function
h_build_z_frame:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    mov     r15d, r8d
    mov     dword ptr [rsp + 0], r9d
    mov     ebp, -1
.Lhz_bot:
    cmp     ebp, r15d
    jg      .Lhz_bot_done
    mov     rdi, rbx
    mov     esi, r12d
    lea     rdx, [r13 - 1]
    lea     rcx, [r14 + rbp]
    mov     r8d, 49
    call    world_set_block
    inc     ebp
    jmp     .Lhz_bot
.Lhz_bot_done:
    mov     ebp, -1
.Lhz_top:
    cmp     ebp, r15d
    jg      .Lhz_top_done
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    add     edx, dword ptr [rsp + 0]
    lea     rcx, [r14 + rbp]
    mov     r8d, 49
    call    world_set_block
    inc     ebp
    jmp     .Lhz_top
.Lhz_top_done:
    xor     ebp, ebp
.Lhz_side:
    cmp     ebp, dword ptr [rsp + 0]
    jge     .Lhz_done
    mov     rdi, rbx
    mov     esi, r12d
    lea     rdx, [r13 + rbp]
    lea     rcx, [r14 - 1]
    mov     r8d, 49
    call    world_set_block
    mov     rdi, rbx
    mov     esi, r12d
    lea     rdx, [r13 + rbp]
    lea     rcx, [r14 + r15]
    mov     r8d, 49
    call    world_set_block
    inc     ebp
    jmp     .Lhz_side
.Lhz_done:
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# h_count_state(rdi=world, esi=x0, edx=y0, ecx=z0, r8d=x1, r9d=y1,
#               [rsp+8]=z1, [rsp+16]=state) -> eax count
.type h_count_state, @function
h_count_state:
    push    rbp
    mov     rbp, rsp
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 40
    mov     rbx, rdi
    mov     dword ptr [rsp + 0], esi    # x0 / ix
    mov     dword ptr [rsp + 4], edx    # y0
    mov     dword ptr [rsp + 8], ecx    # z0
    mov     dword ptr [rsp + 12], r8d   # x1
    mov     dword ptr [rsp + 16], r9d   # y1
    mov     eax, dword ptr [rbp + 24]
    mov     dword ptr [rsp + 20], eax   # z1
    mov     eax, dword ptr [rbp + 16]
    mov     dword ptr [rsp + 24], eax   # target state
    mov     dword ptr [rsp + 28], 0     # count
.Lhcs_x:
    mov     eax, dword ptr [rsp + 0]
    cmp     eax, dword ptr [rsp + 12]
    jg      .Lhcs_done
    mov     dword ptr [rsp + 32], 0     # y offset
.Lhcs_y:
    mov     eax, dword ptr [rsp + 32]
    add     eax, dword ptr [rsp + 4]
    cmp     eax, dword ptr [rsp + 16]
    jg      .Lhcs_x_next
    mov     dword ptr [rsp + 36], 0     # z offset
.Lhcs_z:
    mov     ecx, dword ptr [rsp + 36]
    add     ecx, dword ptr [rsp + 8]
    cmp     ecx, dword ptr [rsp + 20]
    jg      .Lhcs_y_next
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + 0]
    mov     edx, dword ptr [rsp + 4]
    add     edx, dword ptr [rsp + 32]
    call    world_get_block
    cmp     eax, dword ptr [rsp + 24]
    jne     .Lhcs_z_next
    inc     dword ptr [rsp + 28]
.Lhcs_z_next:
    inc     dword ptr [rsp + 36]
    jmp     .Lhcs_z
.Lhcs_y_next:
    inc     dword ptr [rsp + 32]
    jmp     .Lhcs_y
.Lhcs_x_next:
    inc     dword ptr [rsp + 0]
    jmp     .Lhcs_x
.Lhcs_done:
    mov     eax, dword ptr [rsp + 28]
    add     rsp, 40
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    pop     rbp
    ret

.global selftest15h_main
.type selftest15h_main, @function
selftest15h_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 56

    mov     edi, 9100
    call    world_create
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk

    # ---- plane X 2x3 at (3,64,5) ----
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 5
    mov     r8d, 2
    mov     r9d, 3
    call    h_build_x_frame
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 5
    lea     r8, [rip + s15h_out]
    call    portal_check_x
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_po_cx]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15h_out + 0]
    mov     esi, 2
    lea     rdx, [rip + n_po_cw]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15h_out + 4]
    mov     esi, 3
    lea     rdx, [rip + n_po_ch]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 5
    lea     r8, [rip + s15h_out]
    call    portal_check_z
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_po_z_no]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 5
    call    portal_fill_x
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_po_fx]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 5
    mov     r8d, 4
    mov     r9d, 66
    mov     eax, 5
    push    rax                     # z1
    mov     eax, 90
    push    rax                     # state
    call    h_count_state
    add     rsp, 16
    mov     edi, eax
    mov     esi, 6
    lea     rdx, [rip + n_po_cnt6]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 66
    mov     ecx, 5
    call    world_get_block
    mov     edi, eax
    mov     esi, 90
    lea     rdx, [rip + n_po_cell]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 64
    mov     ecx, 5
    call    world_get_block
    mov     edi, eax
    mov     esi, 49
    lea     rdx, [rip + n_po_frame]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 5
    call    portal_fill_x
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_po_fx2]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 5
    lea     r8, [rip + s15h_out]
    call    portal_check_x
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_po_cx2]
    call    rt_check_eq

    # ---- hole test 2x3 at (10,70,8) ----
    mov     rdi, rbx
    mov     esi, 10
    mov     edx, 70
    mov     ecx, 8
    mov     r8d, 2
    mov     r9d, 3
    call    h_build_x_frame
    mov     rdi, rbx
    mov     esi, 9
    mov     edx, 71
    mov     ecx, 8
    xor     r8d, r8d
    call    world_set_block
    mov     rdi, rbx
    mov     esi, 10
    mov     edx, 70
    mov     ecx, 8
    lea     r8, [rip + s15h_out]
    call    portal_check_x
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_po_holec]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 10
    mov     edx, 70
    mov     ecx, 8
    call    portal_fill_x
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_po_holef]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 10
    mov     edx, 70
    mov     ecx, 8
    call    world_get_block
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_po_holecell]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 9
    mov     edx, 71
    mov     ecx, 8
    mov     r8d, 49
    call    world_set_block
    mov     rdi, rbx
    mov     esi, 10
    mov     edx, 70
    mov     ecx, 8
    lea     r8, [rip + s15h_out]
    call    portal_check_x
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_po_fixc]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 10
    mov     edx, 70
    mov     ecx, 8
    call    portal_fill_x
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_po_fixf]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 10
    mov     edx, 70
    mov     ecx, 8
    mov     r8d, 11
    mov     r9d, 72
    mov     eax, 8
    push    rax
    mov     eax, 90
    push    rax
    call    h_count_state
    add     rsp, 16
    mov     edi, eax
    mov     esi, 6
    lea     rdx, [rip + n_po_fixcnt]
    call    rt_check_eq

    # ---- wide X 3x4 at (10,70,12) ----
    mov     rdi, rbx
    mov     esi, 10
    mov     edx, 70
    mov     ecx, 12
    mov     r8d, 3
    mov     r9d, 4
    call    h_build_x_frame
    mov     rdi, rbx
    mov     esi, 10
    mov     edx, 70
    mov     ecx, 12
    lea     r8, [rip + s15h_out]
    call    portal_check_x
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_po_wc]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15h_out + 0]
    mov     esi, 3
    lea     rdx, [rip + n_po_ww]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15h_out + 4]
    mov     esi, 4
    lea     rdx, [rip + n_po_wh]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 10
    mov     edx, 70
    mov     ecx, 12
    call    portal_fill_x
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_po_wf]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 10
    mov     edx, 70
    mov     ecx, 12
    mov     r8d, 12
    mov     r9d, 73
    mov     eax, 12
    push    rax
    mov     eax, 90
    push    rax
    call    h_count_state
    add     rsp, 16
    mov     edi, eax
    mov     esi, 12
    lea     rdx, [rip + n_po_wcnt]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 12
    mov     edx, 73
    mov     ecx, 12
    call    world_get_block
    mov     edi, eax
    mov     esi, 90
    lea     rdx, [rip + n_po_wcell]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 9
    mov     edx, 74
    mov     ecx, 12
    call    world_get_block
    mov     edi, eax
    mov     esi, 49
    lea     rdx, [rip + n_po_wframe]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 10
    mov     edx, 70
    mov     ecx, 12
    lea     r8, [rip + s15h_out]
    call    portal_check_z
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_po_wz]
    call    rt_check_eq

    # ---- plane Z 3x3 at x=6,y=64,z=3 ----
    mov     rdi, rbx
    mov     esi, 6
    mov     edx, 64
    mov     ecx, 3
    mov     r8d, 3
    mov     r9d, 3
    call    h_build_z_frame
    mov     rdi, rbx
    mov     esi, 6
    mov     edx, 64
    mov     ecx, 3
    lea     r8, [rip + s15h_out]
    call    portal_check_z
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_po_zc]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15h_out + 0]
    mov     esi, 3
    lea     rdx, [rip + n_po_zw]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15h_out + 4]
    mov     esi, 3
    lea     rdx, [rip + n_po_zh]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 6
    mov     edx, 64
    mov     ecx, 3
    lea     r8, [rip + s15h_out]
    call    portal_check_x
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_po_zx]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 6
    mov     edx, 64
    mov     ecx, 3
    call    portal_fill_z
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_po_zf]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 6
    mov     edx, 64
    mov     ecx, 3
    mov     r8d, 6
    mov     r9d, 66
    mov     eax, 5
    push    rax
    mov     eax, 90
    push    rax
    call    h_count_state
    add     rsp, 16
    mov     edi, eax
    mov     esi, 9
    lea     rdx, [rip + n_po_zcnt]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 6
    mov     edx, 64
    mov     ecx, 5
    call    world_get_block
    mov     edi, eax
    mov     esi, 90
    lea     rdx, [rip + n_po_zcell]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 6
    mov     edx, 63
    mov     ecx, 2
    call    world_get_block
    mov     edi, eax
    mov     esi, 49
    lea     rdx, [rip + n_po_zframe]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 6
    mov     edx, 64
    mov     ecx, 3
    call    portal_fill_z
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_po_zf2]
    call    rt_check_eq

    # ---- missing corner 2x3 at (3,80,14) ----
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 80
    mov     ecx, 14
    mov     r8d, 2
    mov     r9d, 3
    call    h_build_x_frame
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 83
    mov     ecx, 14
    xor     r8d, r8d
    call    world_set_block
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 80
    mov     ecx, 14
    lea     r8, [rip + s15h_out]
    call    portal_check_x
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_po_corner0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 83
    mov     ecx, 14
    mov     r8d, 49
    call    world_set_block
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 80
    mov     ecx, 14
    lea     r8, [rip + s15h_out]
    call    portal_check_x
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_po_corner1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 80
    mov     ecx, 14
    call    portal_fill_x
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_po_cornerf]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 80
    mov     ecx, 14
    mov     r8d, 4
    mov     r9d, 82
    mov     eax, 14
    push    rax
    mov     eax, 90
    push    rax
    call    h_count_state
    add     rsp, 16
    mov     edi, eax
    mov     esi, 6
    lea     rdx, [rip + n_po_cornercnt]
    call    rt_check_eq

    # ---- invalid args ----
    xor     edi, edi
    mov     esi, 1
    mov     edx, 2
    mov     ecx, 3
    lea     r8, [rip + s15h_out]
    call    portal_check_x
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_po_nullw]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 5
    xor     r8d, r8d
    call    portal_check_z
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_po_nullo]
    call    rt_check_eq

    add     rsp, 56
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
