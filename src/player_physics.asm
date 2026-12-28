.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 31 - Player physics integration tick
#
# Connects the per-frame movement intent (player_control_apply writes entity
# velocity) to the swept AABB physics engine and mirrors the resulting
# position / on-ground flag back into the Player facade.
#
# Per tick:
#   1. physics_apply_gravity(entity)        (respects ETF_NO_GRAVITY)
#   2. physics_move_entity(entity, world, table, vx, vy, vz)
#   3. zero velocity components that collided (bit0 X, bit1 Y, bit2 Z)
#   4. copy entity x/y/z and on-ground flag into Player
#
# API:
#   player_physics_tick(rdi=player, rsi=world, rdx=blockTable)
#       -> eax collision flags (bit0 X, bit1 Y, bit2 Z) or -1 on bad input
# ---------------------------------------------------------------------------

.equ PL_ENTITY, 0
.equ PL_X, 64
.equ PL_Y, 72
.equ PL_Z, 80
.equ PL_ON_GROUND, 96

.equ ENT_X, 24
.equ ENT_Y, 32
.equ ENT_Z, 40
.equ ENT_VX, 48
.equ ENT_VY, 56
.equ ENT_VZ, 64

.section .text

.global player_physics_tick
.type player_physics_tick, @function
player_physics_tick:
    test    rdi, rdi
    jz      .Lppt_bad_direct
    test    rsi, rsi
    jz      .Lppt_bad_direct
    test    rdx, rdx
    jz      .Lppt_bad_direct
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi                    # player
    mov     r12, rsi                    # world
    mov     r13, rdx                    # block table
    call    player_get_entity
    test    rax, rax
    jz      .Lppt_bad
    mov     r14, rax                    # entity
    mov     rdi, r14
    call    physics_apply_gravity        # updates entity.vy, returns vy
    mov     rdi, r14
    movsd   xmm0, qword ptr [r14 + ENT_VX]
    movsd   xmm1, qword ptr [r14 + ENT_VY]
    movsd   xmm2, qword ptr [r14 + ENT_VZ]
    mov     rsi, r12
    mov     rdx, r13
    call    physics_move_entity
    test    eax, eax
    js      .Lppt_bad
    mov     r15d, eax                   # collision flags
    pxor    xmm0, xmm0
    test    r15d, 1
    jz      .Lppt_vx_ok
    movsd   qword ptr [r14 + ENT_VX], xmm0
.Lppt_vx_ok:
    test    r15d, 2
    jz      .Lppt_vy_ok
    movsd   qword ptr [r14 + ENT_VY], xmm0
.Lppt_vy_ok:
    test    r15d, 4
    jz      .Lppt_vz_ok
    movsd   qword ptr [r14 + ENT_VZ], xmm0
.Lppt_vz_ok:
    mov     rax, qword ptr [r14 + ENT_X]
    mov     qword ptr [rbx + PL_X], rax
    mov     rax, qword ptr [r14 + ENT_Y]
    mov     qword ptr [rbx + PL_Y], rax
    mov     rax, qword ptr [r14 + ENT_Z]
    mov     qword ptr [rbx + PL_Z], rax
    mov     rdi, r14
    call    entity_is_on_ground
    mov     dword ptr [rbx + PL_ON_GROUND], eax
    mov     eax, r15d
    jmp     .Lppt_done
.Lppt_bad:
    mov     eax, -1
.Lppt_done:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lppt_bad_direct:
    mov     eax, -1
    ret

.section .note.GNU-stack,"",@progbits
