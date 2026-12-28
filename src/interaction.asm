.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 - Player block interaction (reach / break / place / attack check)
#
# Reach sphere is centered on the player's eye (feet y + 1.62) with radius
# 4.5 blocks (squared 20.25), measured to the target block center.
#   interaction_can_reach(player, bx,by,bz) -> eax 1/0
#   interaction_break(player, world, x,y,z) -> eax removed block state or 0
#       (refuses air, out of reach, missing world; clears block via
#        world_set_block(world,x,y,z,0))
#   interaction_place(player, world, x,y,z,state) -> eax 1/0
#       (requires state != 0, in reach, target currently air)
#   interaction_place_item(player, world, x,y,z,state, [rsp+8]=itemId) -> 1/0
#       (as interaction_place, plus consumes one itemId from the inventory
#        unless the player is in creative mode; requires count >= 1)
#   interaction_attack_reach(player, entity) -> eax 1/0
#       (entity not removed and its AABB center within 3.5 blocks of eye;
#        Entity has no health field yet so no damage is applied here)
# ---------------------------------------------------------------------------

.equ PL_ENTITY, 0
.equ PL_INV, 8
.equ PL_X, 64
.equ PL_Y, 72
.equ PL_Z, 80
.equ ENT_FLAGS, 88
.equ ENT_REMOVED, 4
.equ ENT_X, 24
.equ ENT_Y, 32
.equ ENT_Z, 40

.section .rodata
.align 8
int_eye_h:     .double 1.62
int_half:      .double 0.5
int_reach2:    .double 20.25
int_attack2:   .double 12.25

.section .text

# ---------------------------------------------------------------
# interaction_can_reach(rdi=player, esi=bx, edx=by, ecx=bz) -> eax 1/0
# ---------------------------------------------------------------
.global interaction_can_reach
.type interaction_can_reach, @function
interaction_can_reach:
    xor     eax, eax
    test    rdi, rdi
    jz      .Licr_ret
    # dx = px - (bx+0.5)
    cvtsi2sd xmm0, esi
    addsd   xmm0, qword ptr [rip + int_half]
    movsd   xmm1, qword ptr [rdi + PL_X]
    subsd   xmm1, xmm0
    mulsd   xmm1, xmm1
    # dy = (py+1.62) - (by+0.5)
    cvtsi2sd xmm0, edx
    addsd   xmm0, qword ptr [rip + int_half]
    movsd   xmm2, qword ptr [rdi + PL_Y]
    addsd   xmm2, qword ptr [rip + int_eye_h]
    subsd   xmm2, xmm0
    mulsd   xmm2, xmm2
    # dz = pz - (bz+0.5)
    cvtsi2sd xmm0, ecx
    addsd   xmm0, qword ptr [rip + int_half]
    movsd   xmm3, qword ptr [rdi + PL_Z]
    subsd   xmm3, xmm0
    mulsd   xmm3, xmm3
    addsd   xmm1, xmm2
    addsd   xmm1, xmm3
    ucomisd xmm1, qword ptr [rip + int_reach2]
    ja      .Licr_ret
    mov     eax, 1
.Licr_ret:
    ret

# ---------------------------------------------------------------
# interaction_break(rdi=player, rsi=world, edx=x, ecx=y, r8d=z)
#                   -> eax removed state or 0
# ---------------------------------------------------------------
.global interaction_break
.type interaction_break, @function
interaction_break:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi               # player
    mov     r12, rsi               # world
    mov     r13d, edx              # x
    mov     r14d, ecx              # y
    mov     r15d, r8d              # z
    test    rbx, rbx
    jz      .Lib_fail
    test    r12, r12
    jz      .Lib_fail
    mov     rdi, rbx
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, r15d
    call    interaction_can_reach
    test    eax, eax
    jz      .Lib_fail
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, r15d
    call    world_get_block
    test    eax, eax
    jz      .Lib_fail
    mov     ebp, eax               # old state
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, r15d
    xor     r8d, r8d
    call    world_set_block
    test    eax, eax
    jz      .Lib_fail
    mov     eax, ebp
    jmp     .Lib_ret
.Lib_fail:
    xor     eax, eax
.Lib_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------
# interaction_place(rdi=player, rsi=world, edx=x, ecx=y, r8d=z, r9d=state)
#                   -> eax 1/0
# ---------------------------------------------------------------
.global interaction_place
.type interaction_place, @function
interaction_place:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, edx
    mov     r14d, ecx
    mov     r15d, r8d
    mov     ebp, r9d               # state
    mov     dword ptr [rsp], ebp
    test    rbx, rbx
    jz      .Lip_fail
    test    r12, r12
    jz      .Lip_fail
    test    ebp, ebp
    jz      .Lip_fail
    mov     rdi, rbx
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, r15d
    call    interaction_can_reach
    test    eax, eax
    jz      .Lip_fail
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, r15d
    call    world_get_block
    test    eax, eax
    jnz     .Lip_fail              # target must be air
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, r15d
    mov     r8d, dword ptr [rsp]
    call    world_set_block
    test    eax, eax
    jz      .Lip_fail
    mov     eax, 1
    jmp     .Lip_ret
.Lip_fail:
    xor     eax, eax
.Lip_ret:
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------
# interaction_place_item(rdi=player, rsi=world, edx=x, ecx=y, r8d=z,
#                        r9d=state, [rsp+8]=itemId at entry) -> eax 1/0
# ---------------------------------------------------------------
.global interaction_place_item
.type interaction_place_item, @function
interaction_place_item:
    mov     rax, qword ptr [rsp + 8]   # 7th arg: itemId
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, edx
    mov     r14d, ecx
    mov     r15d, r8d
    mov     dword ptr [rsp + 0], r9d   # state
    mov     dword ptr [rsp + 4], eax   # itemId
    test    rbx, rbx
    jz      .Lipi_fail
    test    r12, r12
    jz      .Lipi_fail
    cmp     dword ptr [rsp + 0], 0
    je      .Lipi_fail
    mov     rdi, rbx
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, r15d
    call    interaction_can_reach
    test    eax, eax
    jz      .Lipi_fail
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, r15d
    call    world_get_block
    test    eax, eax
    jnz     .Lipi_fail
    # fetch inventory pointer (also validates player)
    mov     rdi, rbx
    call    player_get_inventory
    mov     qword ptr [rsp + 8], rax   # inv
    test    rax, rax
    jz      .Lipi_fail
    # creative?
    mov     rdi, rbx
    call    player_is_creative
    mov     dword ptr [rsp + 16], eax  # creative flag
    # if itemId != 0 and not creative -> count >= 1
    cmp     dword ptr [rsp + 4], 0
    je      .Lipi_place
    test    eax, eax
    jnz     .Lipi_place
    mov     rdi, qword ptr [rsp + 8]
    mov     esi, dword ptr [rsp + 4]
    call    inventory_count_item
    test    eax, eax
    jz      .Lipi_fail
.Lipi_place:
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, r15d
    mov     r8d, dword ptr [rsp + 0]
    call    world_set_block
    test    eax, eax
    jz      .Lipi_fail
    # consume item unless creative or itemId == 0
    cmp     dword ptr [rsp + 4], 0
    je      .Lipi_ok
    cmp     dword ptr [rsp + 16], 0
    jne     .Lipi_ok
    mov     rdi, qword ptr [rsp + 8]
    mov     esi, dword ptr [rsp + 4]
    mov     edx, 1
    call    inventory_remove_item
.Lipi_ok:
    mov     eax, 1
    jmp     .Lipi_ret
.Lipi_fail:
    xor     eax, eax
.Lipi_ret:
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------
# interaction_attack_reach(rdi=player, rsi=entity) -> eax 1/0
# ---------------------------------------------------------------
.global interaction_attack_reach
.type interaction_attack_reach, @function
interaction_attack_reach:
    xor     eax, eax
    test    rdi, rdi
    jz      .Liar_ret
    test    rsi, rsi
    jz      .Liar_ret
    test    dword ptr [rsi + ENT_FLAGS], ENT_REMOVED
    jnz     .Liar_ret
    # entity center (x, y+height/2, z) approximated with entity aabb center
    push    rbx
    push    r12
    sub     rsp, 48
    mov     rbx, rdi
    mov     r12, rsi
    mov     rdi, r12
    lea     rsi, [rsp + 0]
    call    entity_aabb
    # center = (min + max) / 2 each axis
    movsd   xmm0, qword ptr [rsp + 0]
    addsd   xmm0, qword ptr [rsp + 24]
    mulsd   xmm0, qword ptr [rip + int_half]
    subsd   xmm0, qword ptr [rbx + PL_X]
    mulsd   xmm0, xmm0
    movsd   xmm1, qword ptr [rsp + 8]
    addsd   xmm1, qword ptr [rsp + 32]
    mulsd   xmm1, qword ptr [rip + int_half]
    movsd   xmm2, qword ptr [rbx + PL_Y]
    addsd   xmm2, qword ptr [rip + int_eye_h]
    subsd   xmm1, xmm2
    mulsd   xmm1, xmm1
    movsd   xmm3, qword ptr [rsp + 16]
    addsd   xmm3, qword ptr [rsp + 40]
    mulsd   xmm3, qword ptr [rip + int_half]
    subsd   xmm3, qword ptr [rbx + PL_Z]
    mulsd   xmm3, xmm3
    addsd   xmm0, xmm1
    addsd   xmm0, xmm3
    xor     eax, eax
    ucomisd xmm0, qword ptr [rip + int_attack2]
    ja      .Liar_pop
    mov     eax, 1
.Liar_pop:
    add     rsp, 48
    pop     r12
    pop     rbx
.Liar_ret:
    ret

.section .note.GNU-stack,"",@progbits
