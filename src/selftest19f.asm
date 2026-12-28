.intel_syntax noprefix

.section .bss
.align 16
t19f_dropA:  .skip 96
t19f_dropB:  .skip 96
t19f_dropC:  .skip 96
t19f_dropD:  .skip 96
t19f_dropE:  .skip 96
t19f_dropF:  .skip 96
t19f_dropG:  .skip 96
t19f_dropH:  .skip 96
t19f_dropI:  .skip 96
t19f_dropX:  .skip 96
t19f_drops:  .skip 384
t19f_stack:  .skip 32
t19f_stack2: .skip 32

.section .rodata
.align 16
t19f_abs: .quad 0x7fffffffffffffff
          .quad 0x7fffffffffffffff
t19f_eps: .double 0.000000001

.align 8
c19f_zero:  .double 0.0
c19f_one:   .double 1.0
c19f_one5:  .double 1.5
c19f_two:   .double 2.0
c19f_two5:  .double 2.5
c19f_three: .double 3.0
c19f_three5: .double 3.5
c19f_ten:   .double 10.0
c19f_point4: .double 0.4
c19f_point2: .double 0.2
c19f_vx:    .double 0.1
c19f_vy:    .double 0.2
c19f_vzm:   .double -0.1
c19f_vx1:   .double 0.098
c19f_vy1:   .double 0.1568
c19f_vz1:   .double -0.098
c19f_x1:    .double 1.098
c19f_y1:    .double 2.1568
c19f_z1:    .double 2.902
c19f_near_r: .double 1.0
c19f_far_r: .double 2.0
c19f_tiny_r: .double 0.1

s19f_item10: .asciz "test_item_10"
s19f_item11: .asciz "test_item_11"
s19f_item12: .asciz "test_item_12"

n19f_reg:    .asciz "itemdrop.registry.create"
n19f_type10: .asciz "itemdrop.type10.create"
n19f_type11: .asciz "itemdrop.type11.create"
n19f_type12: .asciz "itemdrop.type12.create"
n19f_reg10:  .asciz "itemdrop.register.type10"
n19f_reg11:  .asciz "itemdrop.register.type11"
n19f_reg12:  .asciz "itemdrop.register.type12"
n19f_init:   .asciz "itemdrop.init.returns.1"
n19f_init_act: .asciz "itemdrop.init.active.1"
n19f_init_delay: .asciz "itemdrop.init.delay.10"
n19f_init_age: .asciz "itemdrop.init.age.0"
n19f_init_zero: .asciz "itemdrop.init.empty.stack.returns.0"
n19f_init_bad: .asciz "itemdrop.init.null.returns.-1"
n19f_cp_delay: .asciz "itemdrop.can_pickup.false.during.delay"
n19f_tick_ret: .asciz "itemdrop.tick.returns.1"
n19f_tick_vx: .asciz "itemdrop.tick.vx"
n19f_tick_vy: .asciz "itemdrop.tick.vy"
n19f_tick_vz: .asciz "itemdrop.tick.vz"
n19f_tick_x:  .asciz "itemdrop.tick.x"
n19f_tick_y:  .asciz "itemdrop.tick.y"
n19f_tick_z:  .asciz "itemdrop.tick.z"
n19f_tick_age: .asciz "itemdrop.tick.age.1"
n19f_tick_delay: .asciz "itemdrop.tick.delay.9"
n19f_tick_nine: .asciz "itemdrop.nine.more.ticks.returns"
n19f_age10:   .asciz "itemdrop.age.10"
n19f_delay0:  .asciz "itemdrop.delay.0"
n19f_cp_ok:   .asciz "itemdrop.can_pickup.ready"
n19f_pick_bad_d: .asciz "itemdrop.pickup.null.drop"
n19f_pick_bad_p: .asciz "itemdrop.pickup.null.player"
n19f_pick_bad_r: .asciz "itemdrop.pickup.null.registry"
n19f_pick_moved: .asciz "itemdrop.pickup.moved.20"
n19f_pick_inactive: .asciz "itemdrop.pickup.deactivates.empty"
n19f_pick_cp0: .asciz "itemdrop.pickup.second.can_pickup.0"
n19f_pick_again: .asciz "itemdrop.pickup.second.returns.0"
n19f_inv20:   .asciz "itemdrop.inventory.has.20"
n19f_player:  .asciz "itemdrop.player.create"
n19f_inv:     .asciz "itemdrop.inventory.ptr"
n19f_merge44: .asciz "itemdrop.merge.moves.44"
n19f_b64:     .asciz "itemdrop.merge.target.64"
n19f_c6:      .asciz "itemdrop.merge.source.6.active"
n19f_merge_full: .asciz "itemdrop.merge.full.returns.0"
n19f_merge_far: .asciz "itemdrop.merge.too.far.0"
n19f_d10:     .asciz "itemdrop.merge.far.untouched.10"
n19f_merge_mismatch: .asciz "itemdrop.merge.mismatch.0"
n19f_e5:      .asciz "itemdrop.merge.mismatch.untouched.5"
n19f_merge62: .asciz "itemdrop.merge.overflow.moves.2"
n19f_g0:      .asciz "itemdrop.merge.overflow.source.0"
n19f_gdead:   .asciz "itemdrop.merge.overflow.source.inactive"
n19f_merge6:  .asciz "itemdrop.merge.small.stack.moves.6"
n19f_i4:      .asciz "itemdrop.merge.small.stack.remains.4"
n19f_inear:   .asciz "itemdrop.pickup_near.returns.8"
n19f_n1dead:  .asciz "itemdrop.pickup_near.near.inactive"
n19f_n2cnt:   .asciz "itemdrop.pickup_near.far.kept.7"
n19f_n3cnt:   .asciz "itemdrop.pickup_near.delayed.kept.100"
n19f_n4dead:  .asciz "itemdrop.pickup_near.item11.inactive"
n19f_inv25:   .asciz "itemdrop.pickup_near.inventory.25"
n19f_inv11_3: .asciz "itemdrop.pickup_near.inventory.item11.3"
n19f_wide:    .asciz "itemdrop.pickup_near.wide.returns.7"
n19f_inv32:   .asciz "itemdrop.pickup_near.inventory.32"
n19f_delaypick: .asciz "itemdrop.pickup_near.after.delay.returns.100"
n19f_inv132:  .asciz "itemdrop.pickup_near.inventory.132"
n19f_near_bad: .asciz "itemdrop.pickup_near.bad.returns.-1"
n19f_exp0:    .asciz "itemdrop.expire.before.age.0"
n19f_exp1:    .asciz "itemdrop.expire.at.age.1"
n19f_expdead: .asciz "itemdrop.expire.deactivated"
n19f_expbad:  .asciz "itemdrop.expire.bad.returns.-1"
n19f_tickbad: .asciz "itemdrop.tick.null.returns.-1"

.section .text

.macro C19F reg, val, lbl
    mov     rdi, \reg
    mov     rsi, \val
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.type t19f_near, @function
t19f_near:
    subsd   xmm0, xmm1
    andpd   xmm0, xmmword ptr [rip + t19f_abs]
    ucomisd xmm0, qword ptr [rip + t19f_eps]
    setb    al
    movzx   eax, al
    ret

.macro NEARF base, off, constlbl, lbl
    movsd   xmm0, qword ptr [rip + \base + \off]
    movsd   xmm1, qword ptr [rip + \constlbl]
    call    t19f_near
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.global selftest19f_main
.type selftest19f_main, @function
selftest19f_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 40

    # ---------------- registry + item types ----------------
    call    item_registry_create
    mov     rbx, rax
    test    rbx, rbx
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n19f_reg]
    call    rt_check_eq
    mov     edi, 10
    lea     rsi, [rip + s19f_item10]
    mov     edx, 64
    xor     ecx, ecx
    xor     r8d, r8d
    xor     r9d, r9d
    call    item_type_create
    mov     r12, rax
    test    r12, r12
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n19f_type10]
    call    rt_check_eq
    mov     rdi, rbx
    mov     rsi, r12
    call    item_register
    C19F    rax, 0, n19f_reg10
    mov     edi, 11
    lea     rsi, [rip + s19f_item11]
    mov     edx, 64
    xor     ecx, ecx
    xor     r8d, r8d
    xor     r9d, r9d
    call    item_type_create
    mov     r12, rax
    test    r12, r12
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n19f_type11]
    call    rt_check_eq
    mov     rdi, rbx
    mov     rsi, r12
    call    item_register
    C19F    rax, 1, n19f_reg11
    mov     edi, 12
    lea     rsi, [rip + s19f_item12]
    mov     edx, 16
    xor     ecx, ecx
    xor     r8d, r8d
    xor     r9d, r9d
    call    item_type_create
    mov     r12, rax
    test    r12, r12
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n19f_type12]
    call    rt_check_eq
    mov     rdi, rbx
    mov     rsi, r12
    call    item_register
    C19F    rax, 2, n19f_reg12

    # stack item10 x20
    lea     rdi, [rip + t19f_stack]
    mov     esi, 10
    mov     edx, 20
    xor     ecx, ecx
    call    item_stack_init

    # ---------------- init + tick physics ----------------
    # init dropA
    lea     rdi, [rip + t19f_dropA]
    lea     rsi, [rip + t19f_stack]
    movsd   xmm0, qword ptr [rip + c19f_one]
    movsd   xmm1, qword ptr [rip + c19f_two]
    movsd   xmm2, qword ptr [rip + c19f_three]
    call    itemdrop_init
    C19F    rax, 1, n19f_init
    mov     edi, dword ptr [rip + t19f_dropA + 56]
    C19F    rdi, 1, n19f_init_act
    mov     edi, dword ptr [rip + t19f_dropA + 52]
    C19F    rdi, 10, n19f_init_delay
    mov     edi, dword ptr [rip + t19f_dropA + 48]
    C19F    rdi, 0, n19f_init_age
    # empty stack init -> 0
    lea     rdi, [rip + t19f_stack2]
    mov     esi, 10
    xor     edx, edx
    xor     ecx, ecx
    call    item_stack_init
    lea     rdi, [rip + t19f_dropX]
    lea     rsi, [rip + t19f_stack2]
    pxor    xmm0, xmm0
    pxor    xmm1, xmm1
    pxor    xmm2, xmm2
    call    itemdrop_init
    C19F    rax, 0, n19f_init_zero
    mov     edi, dword ptr [rip + t19f_dropX + 56]
    C19F    rdi, 0, n19f_init_act
    xor     edi, edi
    lea     rsi, [rip + t19f_stack]
    pxor    xmm0, xmm0
    pxor    xmm1, xmm1
    pxor    xmm2, xmm2
    call    itemdrop_init
    C19F    rax, -1, n19f_init_bad

    lea     rdi, [rip + t19f_dropA]
    call    itemdrop_can_pickup
    C19F    rax, 0, n19f_cp_delay

    # set velocity 0.1, 0.2, -0.1
    movsd   xmm0, qword ptr [rip + c19f_vx]
    movsd   qword ptr [rip + t19f_dropA + 24], xmm0
    movsd   xmm0, qword ptr [rip + c19f_vy]
    movsd   qword ptr [rip + t19f_dropA + 32], xmm0
    movsd   xmm0, qword ptr [rip + c19f_vzm]
    movsd   qword ptr [rip + t19f_dropA + 40], xmm0
    lea     rdi, [rip + t19f_dropA]
    call    itemdrop_tick
    C19F    rax, 1, n19f_tick_ret
    NEARF t19f_dropA, 24, c19f_vx1, n19f_tick_vx
    NEARF t19f_dropA, 32, c19f_vy1, n19f_tick_vy
    NEARF t19f_dropA, 40, c19f_vz1, n19f_tick_vz
    NEARF t19f_dropA, 0, c19f_x1, n19f_tick_x
    NEARF t19f_dropA, 8, c19f_y1, n19f_tick_y
    NEARF t19f_dropA, 16, c19f_z1, n19f_tick_z
    mov     edi, dword ptr [rip + t19f_dropA + 48]
    C19F    rdi, 1, n19f_tick_age
    mov     edi, dword ptr [rip + t19f_dropA + 52]
    C19F    rdi, 9, n19f_tick_delay

    mov     r12d, 9
.L19f_tick9:
    test    r12d, r12d
    jle     .L19f_tick9_done
    lea     rdi, [rip + t19f_dropA]
    call    itemdrop_tick
    dec     r12d
    jmp     .L19f_tick9
.L19f_tick9_done:
    mov     edi, dword ptr [rip + t19f_dropA + 48]
    C19F    rdi, 10, n19f_age10
    mov     edi, dword ptr [rip + t19f_dropA + 52]
    C19F    rdi, 0, n19f_delay0
    lea     rdi, [rip + t19f_dropA]
    call    itemdrop_can_pickup
    C19F    rax, 1, n19f_cp_ok

    # ---------------- player + pickup ----------------
    mov     edi, 3
    mov     esi, 1
    mov     rdx, 0x1234
    mov     rcx, 0x5678
    movsd   xmm0, qword ptr [rip + c19f_one5]
    movsd   xmm1, qword ptr [rip + c19f_two]
    movsd   xmm2, qword ptr [rip + c19f_three5]
    call    player_create
    mov     r13, rax
    test    r13, r13
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n19f_player]
    call    rt_check_eq
    mov     rdi, r13
    call    player_get_inventory
    mov     r14, rax
    test    r14, r14
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n19f_inv]
    call    rt_check_eq

    lea     rdi, [rip + t19f_dropA]
    mov     rsi, r13
    mov     rdx, rbx
    call    itemdrop_pickup
    C19F    rax, 20, n19f_pick_moved
    mov     edi, dword ptr [rip + t19f_dropA + 56]
    C19F    rdi, 0, n19f_pick_inactive
    lea     rdi, [rip + t19f_dropA]
    call    itemdrop_can_pickup
    C19F    rax, 0, n19f_pick_cp0
    lea     rdi, [rip + t19f_dropA]
    mov     rsi, r13
    mov     rdx, rbx
    call    itemdrop_pickup
    C19F    rax, 0, n19f_pick_again
    mov     rdi, r14
    mov     esi, 10
    call    inventory_count_item
    C19F    rax, 20, n19f_inv20
    # invalid args
    xor     edi, edi
    mov     rsi, r13
    mov     rdx, rbx
    call    itemdrop_pickup
    C19F    rax, -1, n19f_pick_bad_d
    lea     rdi, [rip + t19f_dropA]
    xor     esi, esi
    mov     rdx, rbx
    call    itemdrop_pickup
    C19F    rax, -1, n19f_pick_bad_p
    lea     rdi, [rip + t19f_dropA]
    mov     rsi, r13
    xor     edx, edx
    call    itemdrop_pickup
    C19F    rax, -1, n19f_pick_bad_r

    # ---------------- merge: 20 + 50 -> target 64, source 6 ----------------
    lea     rdi, [rip + t19f_stack]
    mov     esi, 10
    mov     edx, 20
    xor     ecx, ecx
    call    item_stack_init
    lea     rdi, [rip + t19f_dropB]
    lea     rsi, [rip + t19f_stack]
    pxor    xmm0, xmm0
    pxor    xmm1, xmm1
    pxor    xmm2, xmm2
    call    itemdrop_init
    lea     rdi, [rip + t19f_stack]
    mov     esi, 10
    mov     edx, 50
    xor     ecx, ecx
    call    item_stack_init
    lea     rdi, [rip + t19f_dropC]
    lea     rsi, [rip + t19f_stack]
    movsd   xmm0, qword ptr [rip + c19f_point4]
    pxor    xmm1, xmm1
    pxor    xmm2, xmm2
    call    itemdrop_init
    lea     rdi, [rip + t19f_dropB]
    lea     rsi, [rip + t19f_dropC]
    mov     rdx, rbx
    call    itemdrop_try_merge
    C19F    rax, 44, n19f_merge44
    mov     edi, dword ptr [rip + t19f_dropB + 68]
    C19F    rdi, 64, n19f_b64
    mov     edi, dword ptr [rip + t19f_dropC + 68]
    C19F    rdi, 6, n19f_c6
    mov     edi, dword ptr [rip + t19f_dropC + 56]
    C19F    rdi, 1, n19f_c6
    lea     rdi, [rip + t19f_dropB]
    lea     rsi, [rip + t19f_dropC]
    mov     rdx, rbx
    call    itemdrop_try_merge
    C19F    rax, 0, n19f_merge_full

    # far drop untouched
    lea     rdi, [rip + t19f_stack]
    mov     esi, 10
    mov     edx, 10
    xor     ecx, ecx
    call    item_stack_init
    lea     rdi, [rip + t19f_dropD]
    lea     rsi, [rip + t19f_stack]
    movsd   xmm0, qword ptr [rip + c19f_ten]
    pxor    xmm1, xmm1
    pxor    xmm2, xmm2
    call    itemdrop_init
    lea     rdi, [rip + t19f_dropB]
    lea     rsi, [rip + t19f_dropD]
    mov     rdx, rbx
    call    itemdrop_try_merge
    C19F    rax, 0, n19f_merge_far
    mov     edi, dword ptr [rip + t19f_dropD + 68]
    C19F    rdi, 10, n19f_d10

    # mismatch item id
    lea     rdi, [rip + t19f_stack]
    mov     esi, 11
    mov     edx, 5
    xor     ecx, ecx
    call    item_stack_init
    lea     rdi, [rip + t19f_dropE]
    lea     rsi, [rip + t19f_stack]
    pxor    xmm0, xmm0
    pxor    xmm1, xmm1
    pxor    xmm2, xmm2
    call    itemdrop_init
    lea     rdi, [rip + t19f_dropB]
    lea     rsi, [rip + t19f_dropE]
    mov     rdx, rbx
    call    itemdrop_try_merge
    C19F    rax, 0, n19f_merge_mismatch
    mov     edi, dword ptr [rip + t19f_dropE + 68]
    C19F    rdi, 5, n19f_e5

    # overflow deactivation: 62 + 2 -> source empty & inactive
    lea     rdi, [rip + t19f_stack]
    mov     esi, 10
    mov     edx, 62
    xor     ecx, ecx
    call    item_stack_init
    lea     rdi, [rip + t19f_dropF]
    lea     rsi, [rip + t19f_stack]
    pxor    xmm0, xmm0
    pxor    xmm1, xmm1
    pxor    xmm2, xmm2
    call    itemdrop_init
    lea     rdi, [rip + t19f_stack]
    mov     esi, 10
    mov     edx, 2
    xor     ecx, ecx
    call    item_stack_init
    lea     rdi, [rip + t19f_dropG]
    lea     rsi, [rip + t19f_stack]
    movsd   xmm0, qword ptr [rip + c19f_point2]
    pxor    xmm1, xmm1
    pxor    xmm2, xmm2
    call    itemdrop_init
    lea     rdi, [rip + t19f_dropF]
    lea     rsi, [rip + t19f_dropG]
    mov     rdx, rbx
    call    itemdrop_try_merge
    C19F    rax, 2, n19f_merge62
    mov     edi, dword ptr [rip + t19f_dropG + 68]
    C19F    rdi, 0, n19f_g0
    mov     edi, dword ptr [rip + t19f_dropG + 56]
    C19F    rdi, 0, n19f_gdead

    # small max stack (16): 10 + 10 -> moves 6, source remains 4
    lea     rdi, [rip + t19f_stack]
    mov     esi, 12
    mov     edx, 10
    xor     ecx, ecx
    call    item_stack_init
    lea     rdi, [rip + t19f_dropH]
    lea     rsi, [rip + t19f_stack]
    pxor    xmm0, xmm0
    pxor    xmm1, xmm1
    pxor    xmm2, xmm2
    call    itemdrop_init
    lea     rdi, [rip + t19f_dropI]
    lea     rsi, [rip + t19f_stack]
    pxor    xmm0, xmm0
    pxor    xmm1, xmm1
    pxor    xmm2, xmm2
    call    itemdrop_init
    lea     rdi, [rip + t19f_dropH]
    lea     rsi, [rip + t19f_dropI]
    mov     rdx, rbx
    call    itemdrop_try_merge
    C19F    rax, 6, n19f_merge6
    mov     edi, dword ptr [rip + t19f_dropI + 68]
    C19F    rdi, 4, n19f_i4

    # ---------------- pickup_near with 4 drops ----------------
    # drop 0: item10 x5 at (2,2,3.5), delay 0
    lea     rdi, [rip + t19f_stack]
    mov     esi, 10
    mov     edx, 5
    xor     ecx, ecx
    call    item_stack_init
    lea     rdi, [rip + t19f_drops]
    lea     rsi, [rip + t19f_stack]
    movsd   xmm0, qword ptr [rip + c19f_two]
    movsd   xmm1, qword ptr [rip + c19f_two]
    movsd   xmm2, qword ptr [rip + c19f_three5]
    call    itemdrop_init
    mov     dword ptr [rip + t19f_drops + 52], 0
    # drop 1: item10 x7 at (3,2,3.5), delay 0
    lea     rdi, [rip + t19f_stack]
    mov     esi, 10
    mov     edx, 7
    xor     ecx, ecx
    call    item_stack_init
    lea     rdi, [rip + t19f_drops + 96]
    lea     rsi, [rip + t19f_stack]
    movsd   xmm0, qword ptr [rip + c19f_three]
    movsd   xmm1, qword ptr [rip + c19f_two]
    movsd   xmm2, qword ptr [rip + c19f_three5]
    call    itemdrop_init
    mov     dword ptr [rip + t19f_drops + 96 + 52], 0
    # drop 2: item10 x100 at player pos, delay 5
    lea     rdi, [rip + t19f_stack]
    mov     esi, 10
    mov     edx, 100
    xor     ecx, ecx
    call    item_stack_init
    lea     rdi, [rip + t19f_drops + 192]
    lea     rsi, [rip + t19f_stack]
    movsd   xmm0, qword ptr [rip + c19f_one5]
    movsd   xmm1, qword ptr [rip + c19f_two]
    movsd   xmm2, qword ptr [rip + c19f_three5]
    call    itemdrop_init
    mov     dword ptr [rip + t19f_drops + 192 + 52], 5
    # drop 3: item11 x3 at player pos, delay 0
    lea     rdi, [rip + t19f_stack]
    mov     esi, 11
    mov     edx, 3
    xor     ecx, ecx
    call    item_stack_init
    lea     rdi, [rip + t19f_drops + 288]
    lea     rsi, [rip + t19f_stack]
    movsd   xmm0, qword ptr [rip + c19f_one5]
    movsd   xmm1, qword ptr [rip + c19f_two]
    movsd   xmm2, qword ptr [rip + c19f_three5]
    call    itemdrop_init
    mov     dword ptr [rip + t19f_drops + 288 + 52], 0

    lea     rdi, [rip + t19f_drops]
    mov     esi, 4
    mov     rdx, r13
    mov     rcx, rbx
    movsd   xmm0, qword ptr [rip + c19f_near_r]
    call    itemdrop_pickup_near
    C19F    rax, 8, n19f_inear
    mov     edi, dword ptr [rip + t19f_drops + 56]
    C19F    rdi, 0, n19f_n1dead
    mov     edi, dword ptr [rip + t19f_drops + 96 + 68]
    C19F    rdi, 7, n19f_n2cnt
    mov     edi, dword ptr [rip + t19f_drops + 192 + 56]
    C19F    rdi, 1, n19f_n3cnt
    mov     edi, dword ptr [rip + t19f_drops + 192 + 68]
    C19F    rdi, 100, n19f_n3cnt
    mov     edi, dword ptr [rip + t19f_drops + 288 + 56]
    C19F    rdi, 0, n19f_n4dead
    mov     rdi, r14
    mov     esi, 10
    call    inventory_count_item
    C19F    rax, 25, n19f_inv25
    mov     rdi, r14
    mov     esi, 11
    call    inventory_count_item
    C19F    rax, 3, n19f_inv11_3

    # wider radius picks drop1 (7)
    lea     rdi, [rip + t19f_drops]
    mov     esi, 4
    mov     rdx, r13
    mov     rcx, rbx
    movsd   xmm0, qword ptr [rip + c19f_far_r]
    call    itemdrop_pickup_near
    C19F    rax, 7, n19f_wide
    mov     rdi, r14
    mov     esi, 10
    call    inventory_count_item
    C19F    rax, 32, n19f_inv32

    # clear delay on drop2 and pick with tiny radius
    mov     dword ptr [rip + t19f_drops + 192 + 52], 0
    lea     rdi, [rip + t19f_drops]
    mov     esi, 4
    mov     rdx, r13
    mov     rcx, rbx
    movsd   xmm0, qword ptr [rip + c19f_tiny_r]
    call    itemdrop_pickup_near
    C19F    rax, 100, n19f_delaypick
    mov     rdi, r14
    mov     esi, 10
    call    inventory_count_item
    C19F    rax, 132, n19f_inv132

    # bad args pickup_near
    xor     edi, edi
    mov     esi, 4
    mov     rdx, r13
    mov     rcx, rbx
    movsd   xmm0, qword ptr [rip + c19f_near_r]
    call    itemdrop_pickup_near
    C19F    rax, -1, n19f_near_bad

    # ---------------- expiry ----------------
    lea     rdi, [rip + t19f_dropX]
    lea     rsi, [rip + t19f_stack]
    pxor    xmm0, xmm0
    pxor    xmm1, xmm1
    pxor    xmm2, xmm2
    call    itemdrop_init
    mov     dword ptr [rip + t19f_dropX + 48], 5999
    lea     rdi, [rip + t19f_dropX]
    mov     esi, 6000
    call    itemdrop_expire
    C19F    rax, 0, n19f_exp0
    mov     edi, dword ptr [rip + t19f_dropX + 56]
    C19F    rdi, 1, n19f_exp0
    mov     dword ptr [rip + t19f_dropX + 48], 6000
    lea     rdi, [rip + t19f_dropX]
    mov     esi, 6000
    call    itemdrop_expire
    C19F    rax, 1, n19f_exp1
    mov     edi, dword ptr [rip + t19f_dropX + 56]
    C19F    rdi, 0, n19f_expdead
    lea     rdi, [rip + t19f_dropX]
    xor     esi, esi
    call    itemdrop_expire
    C19F    rax, -1, n19f_expbad
    xor     edi, edi
    call    itemdrop_tick
    C19F    rax, -1, n19f_tickbad

    add     rsp, 40
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
