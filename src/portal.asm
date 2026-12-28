.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 - Nether portal frame validation and ignition (axis X or Z)
#
# Block states used (vanilla-shaped ids):
#   air 0, obsidian 49, nether_portal 90
#
# A valid portal is a rectangular frame in a vertical plane:
#   interior width w  in 2..21 (air), interior height h in 3..21 (air)
#   frame ring entirely obsidian, including the 4 corners:
#     bottom/top rows span w+2 blocks (one beyond each side)
#     left/right columns span the h interior rows
#   portal_check_x: plane varies x (width along +x), fixed z
#   portal_check_z: plane varies z (width along +z), fixed x
# out8 receives w at +0 and h at +4 only when validation succeeds.
# portal_fill_* validates first; only on success writes state 90 to every
# interior cell. Returns 1 on success, 0 otherwise (world untouched).
#
# API:
#   portal_check_x(rdi=world, esi=x, edx=y, ecx=z, r8=out8) -> 1/0
#   portal_check_z(rdi=world, esi=x, edx=y, ecx=z, r8=out8) -> 1/0
#   portal_fill_x(rdi=world, esi=x, edx=y, ecx=z) -> 1/0
#   portal_fill_z(rdi=world, esi=x, edx=y, ecx=z) -> 1/0
# ---------------------------------------------------------------------------

.equ PORTAL_AIR, 0
.equ PORTAL_OBSIDIAN, 49
.equ PORTAL_STATE, 90
.equ PORTAL_MAX_W, 21
.equ PORTAL_MAX_H, 21

.section .text

# ===========================================================================
# portal_check_x(rdi=world, esi=x, edx=y, ecx=z, r8=out8) -> 1/0
# ===========================================================================
.global portal_check_x
.type portal_check_x, @function
portal_check_x:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 40
    test    rdi, rdi
    jz      .Lpcx_fail
    test    r8, r8
    jz      .Lpcx_fail
    mov     rbx, rdi
    mov     r12d, esi               # x
    mov     r13d, edx               # y
    mov     r14d, ecx               # z
    mov     qword ptr [rsp + 0], r8 # out
    # width along +x
    xor     ebp, ebp
.Lpcx_w:
    cmp     ebp, PORTAL_MAX_W
    jge     .Lpcx_fail
    mov     rdi, rbx
    lea     rsi, [r12 + rbp]
    mov     edx, r13d
    mov     ecx, r14d
    call    world_get_block
    test    eax, eax
    jnz     .Lpcx_w_done
    inc     ebp
    jmp     .Lpcx_w
.Lpcx_w_done:
    cmp     ebp, 2
    jl      .Lpcx_fail
    mov     r15d, ebp
    # height along +y at x
    xor     ebp, ebp
.Lpcx_h:
    cmp     ebp, PORTAL_MAX_H
    jge     .Lpcx_fail
    mov     rdi, rbx
    mov     esi, r12d
    lea     rdx, [r13 + rbp]
    mov     ecx, r14d
    call    world_get_block
    test    eax, eax
    jnz     .Lpcx_h_done
    inc     ebp
    jmp     .Lpcx_h
.Lpcx_h_done:
    cmp     ebp, 3
    jl      .Lpcx_fail
    mov     dword ptr [rsp + 8], ebp    # h
    # bottom row y-1, x-1..x+w
    xor     ebp, ebp
.Lpcx_bot:
    mov     eax, r15d
    inc     eax
    cmp     ebp, eax
    jge     .Lpcx_bot_done
    mov     rdi, rbx
    lea     rsi, [r12 + rbp - 1]
    lea     rdx, [r13 - 1]
    mov     ecx, r14d
    call    world_get_block
    cmp     eax, PORTAL_OBSIDIAN
    jne     .Lpcx_fail
    inc     ebp
    jmp     .Lpcx_bot
.Lpcx_bot_done:
    # top row y+h, x-1..x+w
    xor     ebp, ebp
.Lpcx_top:
    mov     eax, r15d
    inc     eax
    cmp     ebp, eax
    jge     .Lpcx_top_done
    mov     rdi, rbx
    lea     rsi, [r12 + rbp - 1]
    mov     edx, r13d
    add     edx, dword ptr [rsp + 8]
    mov     ecx, r14d
    call    world_get_block
    cmp     eax, PORTAL_OBSIDIAN
    jne     .Lpcx_fail
    inc     ebp
    jmp     .Lpcx_top
.Lpcx_top_done:
    # left/right columns
    xor     ebp, ebp
.Lpcx_side:
    cmp     ebp, dword ptr [rsp + 8]
    jge     .Lpcx_sides_done
    mov     rdi, rbx
    lea     rsi, [r12 - 1]
    lea     rdx, [r13 + rbp]
    mov     ecx, r14d
    call    world_get_block
    cmp     eax, PORTAL_OBSIDIAN
    jne     .Lpcx_fail
    mov     rdi, rbx
    lea     rsi, [r12 + r15]
    lea     rdx, [r13 + rbp]
    mov     ecx, r14d
    call    world_get_block
    cmp     eax, PORTAL_OBSIDIAN
    jne     .Lpcx_fail
    inc     ebp
    jmp     .Lpcx_side
.Lpcx_sides_done:
    # interior all air
    xor     ebp, ebp
.Lpcx_ix:
    cmp     ebp, r15d
    jge     .Lpcx_ok
    mov     dword ptr [rsp + 16], 0
.Lpcx_iy:
    mov     eax, dword ptr [rsp + 16]
    cmp     eax, dword ptr [rsp + 8]
    jge     .Lpcx_ix_next
    mov     rdi, rbx
    lea     rsi, [r12 + rbp]
    mov     edx, r13d
    add     edx, eax
    mov     ecx, r14d
    call    world_get_block
    cmp     eax, PORTAL_AIR
    jne     .Lpcx_fail
    inc     dword ptr [rsp + 16]
    jmp     .Lpcx_iy
.Lpcx_ix_next:
    inc     ebp
    jmp     .Lpcx_ix
.Lpcx_ok:
    mov     rax, qword ptr [rsp + 0]
    mov     dword ptr [rax + 0], r15d
    mov     edx, dword ptr [rsp + 8]
    mov     dword ptr [rax + 4], edx
    mov     eax, 1
    jmp     .Lpcx_ret
.Lpcx_fail:
    xor     eax, eax
.Lpcx_ret:
    add     rsp, 40
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ===========================================================================
# portal_check_z(rdi=world, esi=x, edx=y, ecx=z, r8=out8) -> 1/0
# ===========================================================================
.global portal_check_z
.type portal_check_z, @function
portal_check_z:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 40
    test    rdi, rdi
    jz      .Lpcz_fail
    test    r8, r8
    jz      .Lpcz_fail
    mov     rbx, rdi
    mov     r12d, esi               # x fixed
    mov     r13d, edx               # y
    mov     r14d, ecx               # z
    mov     qword ptr [rsp + 0], r8
    # width along +z
    xor     ebp, ebp
.Lpcz_w:
    cmp     ebp, PORTAL_MAX_W
    jge     .Lpcz_fail
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    lea     rcx, [r14 + rbp]
    call    world_get_block
    test    eax, eax
    jnz     .Lpcz_w_done
    inc     ebp
    jmp     .Lpcz_w
.Lpcz_w_done:
    cmp     ebp, 2
    jl      .Lpcz_fail
    mov     r15d, ebp
    # height along +y at z base
    xor     ebp, ebp
.Lpcz_h:
    cmp     ebp, PORTAL_MAX_H
    jge     .Lpcz_fail
    mov     rdi, rbx
    mov     esi, r12d
    lea     rdx, [r13 + rbp]
    mov     ecx, r14d
    call    world_get_block
    test    eax, eax
    jnz     .Lpcz_h_done
    inc     ebp
    jmp     .Lpcz_h
.Lpcz_h_done:
    cmp     ebp, 3
    jl      .Lpcz_fail
    mov     dword ptr [rsp + 8], ebp
    # bottom row y-1, z-1..z+w
    xor     ebp, ebp
.Lpcz_bot:
    mov     eax, r15d
    inc     eax
    cmp     ebp, eax
    jge     .Lpcz_bot_done
    mov     rdi, rbx
    mov     esi, r12d
    lea     rdx, [r13 - 1]
    lea     rcx, [r14 + rbp - 1]
    call    world_get_block
    cmp     eax, PORTAL_OBSIDIAN
    jne     .Lpcz_fail
    inc     ebp
    jmp     .Lpcz_bot
.Lpcz_bot_done:
    # top row y+h
    xor     ebp, ebp
.Lpcz_top:
    mov     eax, r15d
    inc     eax
    cmp     ebp, eax
    jge     .Lpcz_top_done
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    add     edx, dword ptr [rsp + 8]
    lea     rcx, [r14 + rbp - 1]
    call    world_get_block
    cmp     eax, PORTAL_OBSIDIAN
    jne     .Lpcz_fail
    inc     ebp
    jmp     .Lpcz_top
.Lpcz_top_done:
    # side columns z-1 and z+w
    xor     ebp, ebp
.Lpcz_side:
    cmp     ebp, dword ptr [rsp + 8]
    jge     .Lpcz_sides_done
    mov     rdi, rbx
    mov     esi, r12d
    lea     rdx, [r13 + rbp]
    lea     rcx, [r14 - 1]
    call    world_get_block
    cmp     eax, PORTAL_OBSIDIAN
    jne     .Lpcz_fail
    mov     rdi, rbx
    mov     esi, r12d
    lea     rdx, [r13 + rbp]
    lea     rcx, [r14 + r15]
    call    world_get_block
    cmp     eax, PORTAL_OBSIDIAN
    jne     .Lpcz_fail
    inc     ebp
    jmp     .Lpcz_side
.Lpcz_sides_done:
    # interior air
    xor     ebp, ebp
.Lpcz_iz:
    cmp     ebp, r15d
    jge     .Lpcz_ok
    mov     dword ptr [rsp + 16], 0
.Lpcz_iy:
    mov     eax, dword ptr [rsp + 16]
    cmp     eax, dword ptr [rsp + 8]
    jge     .Lpcz_iz_next
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    add     edx, eax
    lea     rcx, [r14 + rbp]
    call    world_get_block
    cmp     eax, PORTAL_AIR
    jne     .Lpcz_fail
    inc     dword ptr [rsp + 16]
    jmp     .Lpcz_iy
.Lpcz_iz_next:
    inc     ebp
    jmp     .Lpcz_iz
.Lpcz_ok:
    mov     rax, qword ptr [rsp + 0]
    mov     dword ptr [rax + 0], r15d
    mov     edx, dword ptr [rsp + 8]
    mov     dword ptr [rax + 4], edx
    mov     eax, 1
    jmp     .Lpcz_ret
.Lpcz_fail:
    xor     eax, eax
.Lpcz_ret:
    add     rsp, 40
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ===========================================================================
# portal_fill_x(rdi=world, esi=x, edx=y, ecx=z) -> 1/0
# ===========================================================================
.global portal_fill_x
.type portal_fill_x, @function
portal_fill_x:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 40
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    mov     r8, rsp
    call    portal_check_x
    test    eax, eax
    jz      .Lpfx_fail
    mov     r15d, dword ptr [rsp + 0]   # w
    mov     dword ptr [rsp + 16], 0     # fail flag
    xor     ebp, ebp
.Lpfx_ix:
    cmp     ebp, r15d
    jge     .Lpfx_done
    mov     dword ptr [rsp + 8], 0      # iy
.Lpfx_iy:
    mov     eax, dword ptr [rsp + 8]
    cmp     eax, dword ptr [rsp + 4]
    jge     .Lpfx_ix_next
    mov     rdi, rbx
    lea     rsi, [r12 + rbp]
    mov     edx, r13d
    add     edx, eax
    mov     ecx, r14d
    mov     r8d, PORTAL_STATE
    call    world_set_block
    test    eax, eax
    jnz     .Lpfx_okwrite
    mov     dword ptr [rsp + 16], 1
.Lpfx_okwrite:
    inc     dword ptr [rsp + 8]
    jmp     .Lpfx_iy
.Lpfx_ix_next:
    inc     ebp
    jmp     .Lpfx_ix
.Lpfx_done:
    mov     eax, dword ptr [rsp + 16]
    xor     eax, 1
    jmp     .Lpfx_ret
.Lpfx_fail:
    xor     eax, eax
.Lpfx_ret:
    add     rsp, 40
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ===========================================================================
# portal_fill_z(rdi=world, esi=x, edx=y, ecx=z) -> 1/0
# ===========================================================================
.global portal_fill_z
.type portal_fill_z, @function
portal_fill_z:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 40
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    mov     r8, rsp
    call    portal_check_z
    test    eax, eax
    jz      .Lpfz_fail
    mov     r15d, dword ptr [rsp + 0]   # w along z
    mov     dword ptr [rsp + 16], 0
    xor     ebp, ebp
.Lpfz_iz:
    cmp     ebp, r15d
    jge     .Lpfz_done
    mov     dword ptr [rsp + 8], 0
.Lpfz_iy:
    mov     eax, dword ptr [rsp + 8]
    cmp     eax, dword ptr [rsp + 4]
    jge     .Lpfz_iz_next
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    add     edx, eax
    lea     rcx, [r14 + rbp]
    mov     r8d, PORTAL_STATE
    call    world_set_block
    test    eax, eax
    jnz     .Lpfz_okwrite
    mov     dword ptr [rsp + 16], 1
.Lpfz_okwrite:
    inc     dword ptr [rsp + 8]
    jmp     .Lpfz_iy
.Lpfz_iz_next:
    inc     ebp
    jmp     .Lpfz_iz
.Lpfz_done:
    mov     eax, dword ptr [rsp + 16]
    xor     eax, 1
    jmp     .Lpfz_ret
.Lpfz_fail:
    xor     eax, eax
.Lpfz_ret:
    add     rsp, 40
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
