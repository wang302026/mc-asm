.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 - A* 3D voxel pathfinding (feet cells, 4 horizontal moves, y +/-1)
#
# Request struct (24 bytes, 6 dwords):
#   +0 sx, +4 sy, +8 sz, +12 gx, +16 gy, +20 gz   (block coordinates of feet)
# Output waypoints: 16 bytes each: +0 x dword, +4 y dword, +8 z dword, +12 0
#   The start cell is NOT included; the final waypoint is the goal cell.
#   Returns number of waypoints, 0 if start == goal, or -1 if unreachable /
#   invalid input / node budget (512 states, 3000 expansions) exceeded.
#
# Movement model:
#   - a cell is passable if physics_solid_at(world, table, x,y,z) == 0
#   - pf_stand_y(x, curY, z) picks the first valid standing feet height:
#       same: support solid at y-1, air at y and y+1
#       up:   support solid at y (step block), air at y+1 and y+2
#       down: support solid at y-2, air at y-1 and y
#     (prefers same level, then step up, then step down; returns -9999 else)
#   - step cost 10 on the same level, 12 for up/down; heuristic is Manhattan
#     distance * 10. Closed nodes may be reopened if a cheaper g is found.
#
# Static state (single-threaded): 512 nodes in .bss.
#
# API:
#   pathfind_find(rdi=world, rsi=blockTable, rdx=request, rcx=out)
#       -> eax steps or -1
# ---------------------------------------------------------------------------

.equ PF_MAX, 512
.equ PF_NONE, -9999

.section .bss
.align 16
pf_x:      .skip PF_MAX*4
pf_y:      .skip PF_MAX*4
pf_z:      .skip PF_MAX*4
pf_g:      .skip PF_MAX*4
pf_f:      .skip PF_MAX*4
pf_parent: .skip PF_MAX*4
pf_state:  .skip PF_MAX
pf_path:   .skip PF_MAX*4
pf_count:  .skip 4

.section .rodata
.align 4
pf_dxdir: .long 1, -1, 0, 0
pf_dzdir: .long 0, 0, 1, -1

.section .text

# ---------------------------------------------------------------
# pf_find_node(edi=x, esi=y, edx=z) -> eax index or -1
# ---------------------------------------------------------------
.type pf_find_node, @function
pf_find_node:
    lea     r8, [rip + pf_x]
    lea     r9, [rip + pf_y]
    lea     r10, [rip + pf_z]
    mov     ecx, dword ptr [rip + pf_count]
    xor     eax, eax
.Lpffn_loop:
    cmp     eax, ecx
    jae     .Lpffn_none
    cmp     dword ptr [r8 + rax*4], edi
    jne     .Lpffn_next
    cmp     dword ptr [r9 + rax*4], esi
    jne     .Lpffn_next
    cmp     dword ptr [r10 + rax*4], edx
    je      .Lpffn_ret
.Lpffn_next:
    inc     eax
    jmp     .Lpffn_loop
.Lpffn_none:
    mov     eax, -1
.Lpffn_ret:
    ret

# ---------------------------------------------------------------
# pf_add_node(edi=x, esi=y, edx=z, ecx=g, r8d=f, r9d=parent)
#             -> eax index or -1
# ---------------------------------------------------------------
.type pf_add_node, @function
pf_add_node:
    mov     eax, dword ptr [rip + pf_count]
    cmp     eax, PF_MAX
    jae     .Lpfan_full
    lea     r10, [rip + pf_x]
    mov     dword ptr [r10 + rax*4], edi
    lea     r10, [rip + pf_y]
    mov     dword ptr [r10 + rax*4], esi
    lea     r10, [rip + pf_z]
    mov     dword ptr [r10 + rax*4], edx
    lea     r10, [rip + pf_g]
    mov     dword ptr [r10 + rax*4], ecx
    lea     r10, [rip + pf_f]
    mov     dword ptr [r10 + rax*4], r8d
    lea     r10, [rip + pf_parent]
    mov     dword ptr [r10 + rax*4], r9d
    lea     r10, [rip + pf_state]
    mov     byte ptr [r10 + rax], 1
    lea     r10, [rip + pf_count]
    lea     ecx, [rax + 1]
    mov     dword ptr [r10], ecx
    ret
.Lpfan_full:
    mov     eax, -1
    ret

# ---------------------------------------------------------------
# pf_solid(rdi=world, rsi=table, edx=x, ecx=y, r8d=z) -> eax 0/1
# ---------------------------------------------------------------
.type pf_solid, @function
pf_solid:
    jmp     physics_solid_at

# ---------------------------------------------------------------
# pf_passable(rdi=world, rsi=table, edx=x, ecx=y, r8d=z) -> eax 0/1
# ---------------------------------------------------------------
.type pf_passable, @function
pf_passable:
    call    physics_solid_at
    xor     eax, 1
    ret

# ---------------------------------------------------------------
# pf_stand_y(rdi=world, rsi=table, edx=x, ecx=curY, r8d=z)
#            -> eax feet Y or -9999
# ---------------------------------------------------------------
.type pf_stand_y, @function
pf_stand_y:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi               # world
    mov     rbp, rsi               # table
    mov     r12d, edx              # x
    mov     r13d, ecx              # curY
    mov     r14d, r8d              # z
    # ---- same level: solid(y-1), passable(y), passable(y+1) ----
    mov     rdi, rbx
    mov     rsi, rbp
    mov     edx, r12d
    lea     ecx, [r13 - 1]
    mov     r8d, r14d
    call    pf_solid
    test    eax, eax
    jz      .Lpfsy_try_up
    mov     rdi, rbx
    mov     rsi, rbp
    mov     edx, r12d
    mov     ecx, r13d
    mov     r8d, r14d
    call    pf_passable
    test    eax, eax
    jz      .Lpfsy_try_up
    mov     rdi, rbx
    mov     rsi, rbp
    mov     edx, r12d
    lea     ecx, [r13 + 1]
    mov     r8d, r14d
    call    pf_passable
    test    eax, eax
    jz      .Lpfsy_try_up
    mov     eax, r13d
    jmp     .Lpfsy_ret
.Lpfsy_try_up:
    # ---- step up: solid(y), passable(y+1), passable(y+2) ----
    mov     rdi, rbx
    mov     rsi, rbp
    mov     edx, r12d
    mov     ecx, r13d
    mov     r8d, r14d
    call    pf_solid
    test    eax, eax
    jz      .Lpfsy_try_down
    mov     rdi, rbx
    mov     rsi, rbp
    mov     edx, r12d
    lea     ecx, [r13 + 1]
    mov     r8d, r14d
    call    pf_passable
    test    eax, eax
    jz      .Lpfsy_try_down
    mov     rdi, rbx
    mov     rsi, rbp
    mov     edx, r12d
    lea     ecx, [r13 + 2]
    mov     r8d, r14d
    call    pf_passable
    test    eax, eax
    jz      .Lpfsy_try_down
    lea     eax, [r13 + 1]
    jmp     .Lpfsy_ret
.Lpfsy_try_down:
    # ---- step down: solid(y-2), passable(y-1), passable(y) ----
    mov     rdi, rbx
    mov     rsi, rbp
    mov     edx, r12d
    lea     ecx, [r13 - 2]
    mov     r8d, r14d
    call    pf_solid
    test    eax, eax
    jz      .Lpfsy_none
    mov     rdi, rbx
    mov     rsi, rbp
    mov     edx, r12d
    lea     ecx, [r13 - 1]
    mov     r8d, r14d
    call    pf_passable
    test    eax, eax
    jz      .Lpfsy_none
    mov     rdi, rbx
    mov     rsi, rbp
    mov     edx, r12d
    mov     ecx, r13d
    mov     r8d, r14d
    call    pf_passable
    test    eax, eax
    jz      .Lpfsy_none
    lea     eax, [r13 - 1]
    jmp     .Lpfsy_ret
.Lpfsy_none:
    mov     eax, PF_NONE
.Lpfsy_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------
# pf_heuristic(edi=x, esi=y, edx=z, rcx=req) -> eax manhattan*10
# ---------------------------------------------------------------
.type pf_heuristic, @function
pf_heuristic:
    mov     r10d, edx              # save z before cdq clobbers edx
    mov     eax, edi
    sub     eax, dword ptr [rcx + 12]
    cdq
    xor     eax, edx
    sub     eax, edx
    mov     r8d, esi
    sub     r8d, dword ptr [rcx + 16]
    mov     r9d, r8d
    sar     r9d, 31
    xor     r8d, r9d
    sub     r8d, r9d
    add     eax, r8d
    mov     r8d, r10d
    sub     r8d, dword ptr [rcx + 20]
    mov     r9d, r8d
    sar     r9d, 31
    xor     r8d, r9d
    sub     r8d, r9d
    add     eax, r8d
    imul    eax, eax, 10
    ret

# ---------------------------------------------------------------
# pathfind_find(rdi=world, rsi=table, rdx=req, rcx=out) -> eax steps/-1
# ---------------------------------------------------------------
.global pathfind_find
.type pathfind_find, @function
pathfind_find:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 128
    mov     rbp, rdi               # world
    mov     r12, rsi               # table
    mov     r13, rdx               # req
    mov     r14, rcx               # out
    mov     dword ptr [rip + pf_count], 0
    test    rbp, rbp
    jz      .Lpff_fail
    test    r12, r12
    jz      .Lpff_fail
    test    r13, r13
    jz      .Lpff_fail
    test    r14, r14
    jz      .Lpff_fail
    # copy request
    mov     eax, dword ptr [r13 + 0]
    mov     dword ptr [rsp + 0], eax
    mov     eax, dword ptr [r13 + 4]
    mov     dword ptr [rsp + 4], eax
    mov     eax, dword ptr [r13 + 8]
    mov     dword ptr [rsp + 8], eax
    mov     eax, dword ptr [r13 + 12]
    mov     dword ptr [rsp + 12], eax
    mov     eax, dword ptr [r13 + 16]
    mov     dword ptr [rsp + 16], eax
    mov     eax, dword ptr [r13 + 20]
    mov     dword ptr [rsp + 20], eax
    # validate start passable and goal passable
    mov     rdi, rbp
    mov     rsi, r12
    mov     edx, dword ptr [rsp + 0]
    mov     ecx, dword ptr [rsp + 4]
    mov     r8d, dword ptr [rsp + 8]
    call    pf_passable
    test    eax, eax
    jz      .Lpff_fail
    mov     rdi, rbp
    mov     rsi, r12
    mov     edx, dword ptr [rsp + 12]
    mov     ecx, dword ptr [rsp + 16]
    mov     r8d, dword ptr [rsp + 20]
    call    pf_passable
    test    eax, eax
    jz      .Lpff_fail
    # start == goal?
    mov     eax, dword ptr [rsp + 0]
    cmp     eax, dword ptr [rsp + 12]
    jne     .Lpff_start
    mov     eax, dword ptr [rsp + 4]
    cmp     eax, dword ptr [rsp + 16]
    jne     .Lpff_start
    mov     eax, dword ptr [rsp + 8]
    cmp     eax, dword ptr [rsp + 20]
    je      .Lpff_zero
.Lpff_start:
    # heuristic for start
    mov     edi, dword ptr [rsp + 0]
    mov     esi, dword ptr [rsp + 4]
    mov     edx, dword ptr [rsp + 8]
    mov     rcx, r13
    call    pf_heuristic
    # add start node(parent=-1)
    mov     edi, dword ptr [rsp + 0]
    mov     esi, dword ptr [rsp + 4]
    mov     edx, dword ptr [rsp + 8]
    xor     ecx, ecx
    mov     r8d, eax
    mov     r9d, -1
    call    pf_add_node
    test    eax, eax
    js      .Lpff_fail
    mov     dword ptr [rsp + 64], 0     # expansions
.Lpff_main:
    cmp     dword ptr [rsp + 64], 3000
    jae     .Lpff_fail
    # pick open node with lowest f
    mov     dword ptr [rsp + 32], -1    # best
    mov     dword ptr [rsp + 36], 0x7fffffff
    mov     ecx, dword ptr [rip + pf_count]
    lea     r8, [rip + pf_state]
    lea     r9, [rip + pf_f]
    xor     eax, eax
.Lpff_pick:
    cmp     eax, ecx
    jae     .Lpff_pick_done
    cmp     byte ptr [r8 + rax], 1
    jne     .Lpff_pick_next
    mov     edx, dword ptr [r9 + rax*4]
    cmp     edx, dword ptr [rsp + 36]
    jge     .Lpff_pick_next
    mov     dword ptr [rsp + 36], edx
    mov     dword ptr [rsp + 32], eax
.Lpff_pick_next:
    inc     eax
    jmp     .Lpff_pick
.Lpff_pick_done:
    mov     eax, dword ptr [rsp + 32]
    test    eax, eax
    js      .Lpff_fail
    mov     dword ptr [rsp + 24], eax    # curIdx
    # goal test
    lea     r8, [rip + pf_x]
    mov     ecx, dword ptr [r8 + rax*4]
    cmp     ecx, dword ptr [rsp + 12]
    jne     .Lpff_expand
    lea     r8, [rip + pf_y]
    mov     ecx, dword ptr [r8 + rax*4]
    cmp     ecx, dword ptr [rsp + 16]
    jne     .Lpff_expand
    lea     r8, [rip + pf_z]
    mov     ecx, dword ptr [r8 + rax*4]
    cmp     ecx, dword ptr [rsp + 20]
    je      .Lpff_found
.Lpff_expand:
    # mark closed
    lea     r8, [rip + pf_state]
    mov     eax, dword ptr [rsp + 24]
    mov     byte ptr [r8 + rax], 2
    # curG
    lea     r8, [rip + pf_g]
    mov     ecx, dword ptr [r8 + rax*4]
    mov     dword ptr [rsp + 28], ecx
    # curY / curX / curZ stored in locals 68,72,76
    lea     r8, [rip + pf_y]
    mov     ecx, dword ptr [r8 + rax*4]
    mov     dword ptr [rsp + 68], ecx    # curY
    lea     r8, [rip + pf_x]
    mov     ecx, dword ptr [r8 + rax*4]
    mov     dword ptr [rsp + 72], ecx    # curX
    lea     r8, [rip + pf_z]
    mov     ecx, dword ptr [r8 + rax*4]
    mov     dword ptr [rsp + 76], ecx    # curZ
    mov     dword ptr [rsp + 40], 0      # dir
.Lpff_dirs:
    cmp     dword ptr [rsp + 40], 4
    jge     .Lpff_dirs_done
    mov     ecx, dword ptr [rsp + 40]
    lea     r8, [rip + pf_dxdir]
    mov     eax, dword ptr [r8 + rcx*4]
    add     eax, dword ptr [rsp + 72]
    mov     dword ptr [rsp + 44], eax    # nx
    lea     r8, [rip + pf_dzdir]
    mov     eax, dword ptr [r8 + rcx*4]
    add     eax, dword ptr [rsp + 76]
    mov     dword ptr [rsp + 52], eax    # nz
    # stand_y
    mov     rdi, rbp
    mov     rsi, r12
    mov     edx, dword ptr [rsp + 44]
    mov     ecx, dword ptr [rsp + 68]
    mov     r8d, dword ptr [rsp + 52]
    call    pf_stand_y
    cmp     eax, PF_NONE
    je      .Lpff_dir_next
    mov     dword ptr [rsp + 48], eax    # ny
    # cost 10 or 12
    mov     ecx, 10
    cmp     eax, dword ptr [rsp + 68]
    je      .Lpff_cost_ok
    mov     ecx, 12
.Lpff_cost_ok:
    add     ecx, dword ptr [rsp + 28]
    mov     dword ptr [rsp + 56], ecx    # newG
    # find existing node
    mov     edi, dword ptr [rsp + 44]
    mov     esi, dword ptr [rsp + 48]
    mov     edx, dword ptr [rsp + 52]
    call    pf_find_node
    mov     dword ptr [rsp + 80], eax    # node index
    test    eax, eax
    jns     .Lpff_update_existing
    # new node: h and f
    mov     edi, dword ptr [rsp + 44]
    mov     esi, dword ptr [rsp + 48]
    mov     edx, dword ptr [rsp + 52]
    mov     rcx, r13
    call    pf_heuristic
    add     eax, dword ptr [rsp + 56]
    mov     r8d, eax
    mov     edi, dword ptr [rsp + 44]
    mov     esi, dword ptr [rsp + 48]
    mov     edx, dword ptr [rsp + 52]
    mov     ecx, dword ptr [rsp + 56]
    mov     r9d, dword ptr [rsp + 24]
    call    pf_add_node
    jmp     .Lpff_dir_next
.Lpff_update_existing:
    mov     eax, dword ptr [rsp + 80]
    lea     r8, [rip + pf_g]
    mov     ecx, dword ptr [r8 + rax*4]
    cmp     dword ptr [rsp + 56], ecx
    jge     .Lpff_dir_next
    mov     ecx, dword ptr [rsp + 56]
    mov     dword ptr [r8 + rax*4], ecx
    lea     r8, [rip + pf_parent]
    mov     ecx, dword ptr [rsp + 24]
    mov     dword ptr [r8 + rax*4], ecx
    lea     r8, [rip + pf_state]
    mov     byte ptr [r8 + rax], 1
    # recompute f
    mov     dword ptr [rsp + 80], eax
    mov     edi, dword ptr [rsp + 44]
    mov     esi, dword ptr [rsp + 48]
    mov     edx, dword ptr [rsp + 52]
    mov     rcx, r13
    call    pf_heuristic
    add     eax, dword ptr [rsp + 56]
    mov     ecx, dword ptr [rsp + 80]
    lea     r8, [rip + pf_f]
    mov     dword ptr [r8 + rcx*4], eax
.Lpff_dir_next:
    inc     dword ptr [rsp + 40]
    jmp     .Lpff_dirs
.Lpff_dirs_done:
    inc     dword ptr [rsp + 64]
    jmp     .Lpff_main
.Lpff_found:
    # reconstruct path from curIdx back to root
    xor     r8d, r8d               # len
    mov     eax, dword ptr [rsp + 24]
    lea     r9, [rip + pf_path]
    lea     r10, [rip + pf_parent]
.Lpff_back:
    mov     dword ptr [r9 + r8*4], eax
    inc     r8d
    mov     eax, dword ptr [r10 + rax*4]
    test    eax, eax
    jns     .Lpff_back
    # output waypoints in reverse, excluding start (index len-1)
    sub     r8d, 2
    js      .Lpff_zero
    xor     r10d, r10d             # outCount
    lea     r11, [rip + pf_x]
    lea     rbx, [rip + pf_y]
    lea     r12, [rip + pf_z]
.Lpff_out:
    test    r8d, r8d
    js      .Lpff_out_done
    mov     eax, dword ptr [r9 + r8*4]
    mov     ecx, dword ptr [r11 + rax*4]
    mov     edx, dword ptr [rbx + rax*4]
    mov     esi, dword ptr [r12 + rax*4]
    mov     rax, r10
    shl     rax, 4
    add     rax, r14
    mov     dword ptr [rax + 0], ecx
    mov     dword ptr [rax + 4], edx
    mov     dword ptr [rax + 8], esi
    mov     dword ptr [rax + 12], 0
    inc     r10d
    dec     r8d
    jmp     .Lpff_out
.Lpff_out_done:
    mov     eax, r10d
    jmp     .Lpff_ret
.Lpff_zero:
    xor     eax, eax
    jmp     .Lpff_ret
.Lpff_fail:
    mov     eax, -1
.Lpff_ret:
    add     rsp, 128
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
