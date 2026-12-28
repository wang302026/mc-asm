.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 19 - Dropped item lifecycle: free fall, stack merge, player pickup
#
# ItemDrop layout (96 bytes, caller or arena allocated):
#   +0  double x        +8  double y        +16 double z
#   +24 double vx       +32 double vy       +40 double vz
#   +48 dword age (ticks since spawn)
#   +52 dword pickupDelay (ticks before pickup is allowed)
#   +56 dword active (1 = entity alive, 0 = removed)
#   +60 dword reserved
#   +64 ItemStack stack (32 bytes, see item.asm: itemId@64,count@68,damage@72)
#   +96 end
#
# Tick physics (per tick):
#   vy -= 0.04                     (gravity)
#   vx *= 0.98; vy *= 0.98; vz *= 0.98
#   x += vx; y += vy; z += vz
#   age += 1; pickupDelay = max(0, pickupDelay - 1)
#
# Merge rule: two active drops can merge when both stacks match
# (item_stack_can_merge), the distance between their centres is <= 0.5
# blocks, and the target stack has room below its max stack size.  Overflow
# remains in the source drop; an emptied source is deactivated.  Item stacks
# with count <= 0 are never active.
#
# Pickup rule: active && pickupDelay == 0 && count > 0; the stack is inserted
# into the player's inventory via inventory_add_stack, which consumes from
# the stack; an emptied drop is deactivated.  Returns the number of items
# actually moved so a full inventory leaves the remainder on the ground.
#
# API:
#   itemdrop_init(rdi=drop, rsi=stack, xmm0=x, xmm1=y, xmm2=z) -> eax 1/0
#   itemdrop_tick(rdi=drop) -> eax 1 active / 0 dead / -1 bad
#   itemdrop_can_pickup(rdi=drop) -> eax 0/1
#   itemdrop_pickup(rdi=drop, rsi=player, rdx=registry) -> eax moved / -1
#   itemdrop_try_merge(rdi=a, rsi=b, rdx=registry) -> eax moved / 0 / -1
#   itemdrop_pickup_near(rdi=drops, esi=count, rdx=player, rcx=registry,
#                        xmm0=radius) -> eax total moved / -1
#   itemdrop_expire(rdi=drop, esi=maxAge) -> eax 1 expired / 0 kept / -1
# ---------------------------------------------------------------------------

.equ ID_X, 0
.equ ID_Y, 8
.equ ID_Z, 16
.equ ID_VX, 24
.equ ID_VY, 32
.equ ID_VZ, 40
.equ ID_AGE, 48
.equ ID_DELAY, 52
.equ ID_ACTIVE, 56
.equ ID_STACK, 64
.equ ID_SIZE, 96

.equ IDS_ITEM, 0
.equ IDS_COUNT, 4
.equ IDS_DAMAGE, 8

.section .rodata
.align 8
idp_gravity: .double 0.04
idp_drag:    .double 0.98
idp_half_sq: .double 0.25
idp_zero:    .double 0.0

.section .text

# ---------------------------------------------------------------------------
# itemdrop_init
# ---------------------------------------------------------------------------
.global itemdrop_init
.type itemdrop_init, @function
itemdrop_init:
    test    rdi, rdi
    jz      .Lidi_bad
    test    rsi, rsi
    jz      .Lidi_bad
    push    rbx
    push    r12
    sub     rsp, 40
    mov     rbx, rdi
    mov     r12, rsi
    movsd   qword ptr [rsp + 0], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rsp + 16], xmm2
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, ID_SIZE
    call    rt_memset
    movsd   xmm0, qword ptr [rsp + 0]
    movsd   qword ptr [rbx + ID_X], xmm0
    movsd   xmm0, qword ptr [rsp + 8]
    movsd   qword ptr [rbx + ID_Y], xmm0
    movsd   xmm0, qword ptr [rsp + 16]
    movsd   qword ptr [rbx + ID_Z], xmm0
    lea     rdi, [rbx + ID_STACK]
    mov     rsi, r12
    call    item_stack_copy
    mov     dword ptr [rbx + ID_AGE], 0
    mov     dword ptr [rbx + ID_DELAY], 10
    # active only when copied stack has positive count and item id
    mov     eax, dword ptr [rbx + ID_STACK + IDS_COUNT]
    test    eax, eax
    jle     .Lidi_dead
    cmp     dword ptr [rbx + ID_STACK + IDS_ITEM], 0
    je      .Lidi_dead
    mov     dword ptr [rbx + ID_ACTIVE], 1
    mov     eax, 1
    add     rsp, 40
    pop     r12
    pop     rbx
    ret
.Lidi_dead:
    mov     dword ptr [rbx + ID_ACTIVE], 0
    xor     eax, eax
    add     rsp, 40
    pop     r12
    pop     rbx
    ret
.Lidi_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
# itemdrop_tick(rdi=drop) -> 1 active / 0 dead / -1 bad
# ---------------------------------------------------------------------------
.global itemdrop_tick
.type itemdrop_tick, @function
itemdrop_tick:
    test    rdi, rdi
    jz      .Lidt_bad
    cmp     dword ptr [rdi + ID_ACTIVE], 0
    je      .Lidt_dead
    movsd   xmm0, qword ptr [rdi + ID_VY]
    subsd   xmm0, qword ptr [rip + idp_gravity]
    mulsd   xmm0, qword ptr [rip + idp_drag]
    movsd   qword ptr [rdi + ID_VY], xmm0
    movsd   xmm1, qword ptr [rdi + ID_VX]
    mulsd   xmm1, qword ptr [rip + idp_drag]
    movsd   qword ptr [rdi + ID_VX], xmm1
    movsd   xmm2, qword ptr [rdi + ID_VZ]
    mulsd   xmm2, qword ptr [rip + idp_drag]
    movsd   qword ptr [rdi + ID_VZ], xmm2
    movsd   xmm3, qword ptr [rdi + ID_X]
    addsd   xmm3, xmm1
    movsd   qword ptr [rdi + ID_X], xmm3
    movsd   xmm3, qword ptr [rdi + ID_Y]
    addsd   xmm3, xmm0
    movsd   qword ptr [rdi + ID_Y], xmm3
    movsd   xmm3, qword ptr [rdi + ID_Z]
    addsd   xmm3, xmm2
    movsd   qword ptr [rdi + ID_Z], xmm3
    inc     dword ptr [rdi + ID_AGE]
    mov     eax, dword ptr [rdi + ID_DELAY]
    test    eax, eax
    jle     .Lidt_ok
    dec     eax
    mov     dword ptr [rdi + ID_DELAY], eax
.Lidt_ok:
    mov     eax, 1
    ret
.Lidt_dead:
    xor     eax, eax
    ret
.Lidt_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
# itemdrop_can_pickup(rdi=drop) -> eax 0/1
# ---------------------------------------------------------------------------
.global itemdrop_can_pickup
.type itemdrop_can_pickup, @function
itemdrop_can_pickup:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lidcp_ret
    cmp     dword ptr [rdi + ID_ACTIVE], 0
    je      .Lidcp_ret
    cmp     dword ptr [rdi + ID_DELAY], 0
    jne     .Lidcp_ret
    cmp     dword ptr [rdi + ID_STACK + IDS_COUNT], 0
    jle     .Lidcp_ret
    mov     eax, 1
.Lidcp_ret:
    ret

# ---------------------------------------------------------------------------
# itemdrop_pickup(rdi=drop, rsi=player, rdx=registry) -> eax moved / -1
# ---------------------------------------------------------------------------
.global itemdrop_pickup
.type itemdrop_pickup, @function
itemdrop_pickup:
    test    rdi, rdi
    jz      .Lidp_bad
    test    rsi, rsi
    jz      .Lidp_bad
    test    rdx, rdx
    jz      .Lidp_bad
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi                    # drop
    mov     r12, rsi                    # player
    mov     r13, rdx                    # registry
    call    itemdrop_can_pickup
    test    eax, eax
    jz      .Lidp_none
    mov     rdi, r12
    call    player_get_inventory
    test    rax, rax
    jz      .Lidp_none
    mov     rdi, rax
    lea     rsi, [rbx + ID_STACK]
    mov     rdx, r13
    call    inventory_add_stack
    test    eax, eax
    jle     .Lidp_none
    # inventory_add_stack consumed moved items from stack; deactivate if empty
    cmp     dword ptr [rbx + ID_STACK + IDS_COUNT], 0
    jg      .Lidp_done
    mov     dword ptr [rbx + ID_ACTIVE], 0
.Lidp_done:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lidp_none:
    xor     eax, eax
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lidp_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
# itemdrop_try_merge(rdi=a, rsi=b, rdx=registry) -> eax moved / 0 / -1
# ---------------------------------------------------------------------------
.global itemdrop_try_merge
.type itemdrop_try_merge, @function
itemdrop_try_merge:
    test    rdi, rdi
    jz      .Lidm_bad
    test    rsi, rsi
    jz      .Lidm_bad
    test    rdx, rdx
    jz      .Lidm_bad
    cmp     rdi, rsi
    je      .Lidm_zero_early
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16
    mov     rbx, rdi                    # a
    mov     r12, rsi                    # b
    mov     r13, rdx                    # registry
    cmp     dword ptr [rbx + ID_ACTIVE], 0
    je      .Lidm_zero
    cmp     dword ptr [r12 + ID_ACTIVE], 0
    je      .Lidm_zero
    # distance squared <= 0.25
    movsd   xmm0, qword ptr [rbx + ID_X]
    subsd   xmm0, qword ptr [r12 + ID_X]
    mulsd   xmm0, xmm0
    movsd   xmm1, qword ptr [rbx + ID_Y]
    subsd   xmm1, qword ptr [r12 + ID_Y]
    mulsd   xmm1, xmm1
    addsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rbx + ID_Z]
    subsd   xmm1, qword ptr [r12 + ID_Z]
    mulsd   xmm1, xmm1
    addsd   xmm0, xmm1
    ucomisd xmm0, qword ptr [rip + idp_half_sq]
    ja      .Lidm_zero
    # stack compatibility: same item+damage and stackable (partial merge ok)
    lea     rdi, [rbx + ID_STACK]
    lea     rsi, [r12 + ID_STACK]
    call    item_stack_matches
    test    eax, eax
    jz      .Lidm_zero
    lea     rdi, [rbx + ID_STACK]
    mov     rsi, r13
    call    item_stack_is_stackable
    test    eax, eax
    jz      .Lidm_zero
    lea     rdi, [rbx + ID_STACK]
    mov     rsi, r13
    call    item_stack_max_stack
    test    eax, eax
    jle     .Lidm_zero
    mov     r14d, eax                   # max stack
    mov     eax, dword ptr [rbx + ID_STACK + IDS_COUNT]
    mov     ecx, r14d
    sub     ecx, eax                    # room in a
    jle     .Lidm_zero
    mov     edx, dword ptr [r12 + ID_STACK + IDS_COUNT]
    mov     r15d, ecx
    cmp     edx, r15d
    jge     .Lidm_calc
    mov     r15d, edx                   # moved = min(room, b.count)
.Lidm_calc:
    test    r15d, r15d
    jle     .Lidm_zero
    add     dword ptr [rbx + ID_STACK + IDS_COUNT], r15d
    sub     dword ptr [r12 + ID_STACK + IDS_COUNT], r15d
    jg      .Lidm_ret
    mov     dword ptr [r12 + ID_ACTIVE], 0
.Lidm_ret:
    mov     eax, r15d
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lidm_zero:
    xor     eax, eax
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lidm_zero_early:
    xor     eax, eax
    ret
.Lidm_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
# itemdrop_pickup_near(rdi=drops, esi=count, rdx=player, rcx=registry,
#                      xmm0=radius) -> eax total items moved / -1
# ---------------------------------------------------------------------------
.global itemdrop_pickup_near
.type itemdrop_pickup_near, @function
itemdrop_pickup_near:
    test    rdi, rdi
    jz      .Lidn_bad
    test    rdx, rdx
    jz      .Lidn_bad
    test    rcx, rcx
    jz      .Lidn_bad
    test    esi, esi
    jle     .Lidn_bad
    pxor    xmm1, xmm1
    ucomisd xmm0, xmm1
    jb      .Lidn_bad
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 40
    mov     rbx, rdi                    # drops
    mov     r12d, esi                   # count
    mov     r13, rdx                    # player
    mov     r14, rcx                    # registry
    mulsd   xmm0, xmm0
    movsd   qword ptr [rsp + 0], xmm0   # radius^2
    mov     dword ptr [rsp + 8], 0      # total moved
    # cache player position
    mov     rdi, r13
    call    player_get_x
    movsd   qword ptr [rsp + 16], xmm0
    mov     rdi, r13
    call    player_get_y
    movsd   qword ptr [rsp + 24], xmm0
    mov     rdi, r13
    call    player_get_z
    movsd   qword ptr [rsp + 32], xmm0
    xor     r15d, r15d                  # index
.Lidn_loop:
    cmp     r15d, r12d
    jge     .Lidn_done
    mov     eax, r15d
    imul    rax, rax, ID_SIZE
    lea     rbp, [rbx + rax]            # drop ptr
    cmp     dword ptr [rbp + ID_ACTIVE], 0
    je      .Lidn_next
    # distance squared
    movsd   xmm0, qword ptr [rbp + ID_X]
    subsd   xmm0, qword ptr [rsp + 16]
    mulsd   xmm0, xmm0
    movsd   xmm1, qword ptr [rbp + ID_Y]
    subsd   xmm1, qword ptr [rsp + 24]
    mulsd   xmm1, xmm1
    addsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rbp + ID_Z]
    subsd   xmm1, qword ptr [rsp + 32]
    mulsd   xmm1, xmm1
    addsd   xmm0, xmm1
    ucomisd xmm0, qword ptr [rsp + 0]
    ja      .Lidn_next
    mov     rdi, rbp
    mov     rsi, r13
    mov     rdx, r14
    call    itemdrop_pickup
    test    eax, eax
    jle     .Lidn_next
    add     dword ptr [rsp + 8], eax
.Lidn_next:
    inc     r15d
    jmp     .Lidn_loop
.Lidn_done:
    mov     eax, dword ptr [rsp + 8]
    add     rsp, 40
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lidn_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
# itemdrop_expire(rdi=drop, esi=maxAge) -> eax 1 expired / 0 kept / -1 bad
# ---------------------------------------------------------------------------
.global itemdrop_expire
.type itemdrop_expire, @function
itemdrop_expire:
    test    rdi, rdi
    jz      .Lide_bad
    test    esi, esi
    jle     .Lide_bad
    cmp     dword ptr [rdi + ID_ACTIVE], 0
    je      .Lide_kept
    cmp     dword ptr [rdi + ID_AGE], esi
    jl      .Lide_kept
    mov     dword ptr [rdi + ID_ACTIVE], 0
    mov     eax, 1
    ret
.Lide_kept:
    xor     eax, eax
    ret
.Lide_bad:
    mov     rax, -1
    ret

.section .note.GNU-stack,"",@progbits
