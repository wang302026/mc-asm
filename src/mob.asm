.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 - Minimal mob entity + target-walking AI + health
#
# Mob struct (96 bytes):
#   +0  Entity*   (created with entity_create; id/type/uuid/pos copied)
#   +8  type dword (0 zombie, 1 skeleton, 2 creeper, 3 slime, default)
#   +12 aiState dword (0 idle, 1 moving to target)
#   +16 targetX double, +24 targetY double, +32 targetZ double
#   +40 moveSpeed double
#   +48 attackDamage dword, +52 attackCooldown dword, +56 sightRange dword
#   +60 health dword, +64 maxHealth dword, +68 ageTicks dword
#   +72 homeX dword, +76 homeZ dword
#   +80 aiMovedTicks dword
#
# Per-type defaults:
#   zombie(0): speed .23 hp 20 atk 3 sight 16
#   skeleton(1): speed .25 hp 20 atk 2 sight 16
#   creeper(2):  speed .20 hp 20 atk 0 sight 16
#   slime(3):    speed .30 hp 16 atk 2 sight 16
#   other:       speed .20 hp 20 atk 2 sight 16
#
# mob_tick(rdi=mob, rsi=world, rdx=blockTable) -> eax:
#   0 idle / no entity / dead / removed (applies gravity only)
#   1 moved toward target this tick
#   2 reached target (horizontal distance < 0.6 and |dy| <= 1) -> state idle
# Movement uses physics_apply_gravity + physics_move_entity; onGround mobs
# have vertical velocity zeroed before the move; Y collisions clear vy.
# No pathfinding inside mob_tick (straight-line steering only).
#
# API:
#   mob_create(edi=id, esi=type, rdx=uuidLo, rcx=uuidHi,
#              xmm0=x, xmm1=y, xmm2=z) -> rax Mob*
#   mob_entity(rdi=m) -> Entity*
#   mob_type(rdi=m) -> eax
#   mob_ai_state(rdi=m) -> eax
#   mob_health(rdi=m) -> eax
#   mob_is_dead(rdi=m) -> eax 0/1
#   mob_damage(rdi=m, esi=amount) -> eax remaining health or -1
#   mob_set_target(rdi=m, xmm0=x, xmm1=y, xmm2=z) -> eax 1/0
#   mob_chase_entity(rdi=m, rsi=targetEntity) -> eax 1/0
#   mob_clear_target(rdi=m) -> eax 1
#   mob_distance_to_target(rdi=m) -> xmm0
#   mob_tick(rdi=m, rsi=world, rdx=table) -> eax 0/1/2
# ---------------------------------------------------------------------------

.equ MB_ENTITY, 0
.equ MB_TYPE, 8
.equ MB_STATE, 12
.equ MB_TX, 16
.equ MB_TY, 24
.equ MB_TZ, 32
.equ MB_SPEED, 40
.equ MB_ATK, 48
.equ MB_ATKCD, 52
.equ MB_SIGHT, 56
.equ MB_HP, 60
.equ MB_MAXHP, 64
.equ MB_AGE, 68
.equ MB_HOMEX, 72
.equ MB_HOMEZ, 76
.equ MB_MOVED, 80
.equ MB_SIZE, 96

.equ ENT_X, 24
.equ ENT_Y, 32
.equ ENT_Z, 40
.equ ENT_VX, 48
.equ ENT_VY, 56
.equ ENT_VZ, 64
.equ ENT_FLAGS, 88
.equ ENT_ON_GROUND, 1
.equ ENT_REMOVED, 4

.section .rodata
.align 8
mb_speed_zombie:   .double 0.23
mb_speed_skeleton: .double 0.25
mb_speed_creeper:  .double 0.20
mb_speed_slime:    .double 0.30
mb_speed_default:  .double 0.20
mb_reach2:         .double 0.36
mb_one:            .double 1.0
mb_zero:           .double 0.0

.section .text

# ---------------------------------------------------------------
# mob_create(edi=id, esi=type, rdx=uuidLo, rcx=uuidHi,
#            xmm0=x, xmm1=y, xmm2=z) -> Mob*
# ---------------------------------------------------------------
.global mob_create
.type mob_create, @function
mob_create:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 48
    mov     r12d, edi              # id
    mov     r13d, esi              # type
    mov     r14, rdx               # uuid lo
    mov     r15, rcx               # uuid hi
    movsd   qword ptr [rsp + 0], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rsp + 16], xmm2
    mov     edi, MB_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lmbcr_fail
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, MB_SIZE
    call    rt_memset
    mov     edi, r12d
    mov     esi, r13d
    mov     rdx, r14
    mov     rcx, r15
    movsd   xmm0, qword ptr [rsp + 0]
    movsd   xmm1, qword ptr [rsp + 8]
    movsd   xmm2, qword ptr [rsp + 16]
    call    entity_create
    test    rax, rax
    jz      .Lmbcr_fail
    mov     qword ptr [rbx + MB_ENTITY], rax
    mov     dword ptr [rbx + MB_TYPE], r13d
    # defaults
    mov     dword ptr [rbx + MB_HP], 20
    mov     dword ptr [rbx + MB_MAXHP], 20
    mov     dword ptr [rbx + MB_ATK], 2
    mov     dword ptr [rbx + MB_SIGHT], 16
    movsd   xmm0, qword ptr [rip + mb_speed_default]
    movsd   qword ptr [rbx + MB_SPEED], xmm0
    cmp     r13d, 0
    je      .Lmbcr_zombie
    cmp     r13d, 1
    je      .Lmbcr_skeleton
    cmp     r13d, 2
    je      .Lmbcr_creeper
    cmp     r13d, 3
    je      .Lmbcr_slime
    jmp     .Lmbcr_home
.Lmbcr_zombie:
    movsd   xmm0, qword ptr [rip + mb_speed_zombie]
    movsd   qword ptr [rbx + MB_SPEED], xmm0
    mov     dword ptr [rbx + MB_ATK], 3
    jmp     .Lmbcr_home
.Lmbcr_skeleton:
    movsd   xmm0, qword ptr [rip + mb_speed_skeleton]
    movsd   qword ptr [rbx + MB_SPEED], xmm0
    mov     dword ptr [rbx + MB_ATK], 2
    jmp     .Lmbcr_home
.Lmbcr_creeper:
    movsd   xmm0, qword ptr [rip + mb_speed_creeper]
    movsd   qword ptr [rbx + MB_SPEED], xmm0
    mov     dword ptr [rbx + MB_ATK], 0
    jmp     .Lmbcr_home
.Lmbcr_slime:
    movsd   xmm0, qword ptr [rip + mb_speed_slime]
    movsd   qword ptr [rbx + MB_SPEED], xmm0
    mov     dword ptr [rbx + MB_HP], 16
    mov     dword ptr [rbx + MB_MAXHP], 16
    mov     dword ptr [rbx + MB_ATK], 2
.Lmbcr_home:
    # home block coords = trunc(x), trunc(z)
    mov     rcx, qword ptr [rbx + MB_ENTITY]
    cvttsd2si eax, qword ptr [rcx + ENT_X]
    mov     dword ptr [rbx + MB_HOMEX], eax
    cvttsd2si eax, qword ptr [rcx + ENT_Z]
    mov     dword ptr [rbx + MB_HOMEZ], eax
    mov     rax, rbx
    jmp     .Lmbcr_ret
.Lmbcr_fail:
    xor     eax, eax
.Lmbcr_ret:
    add     rsp, 48
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global mob_entity
.type mob_entity, @function
mob_entity:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lmbe_ret
    mov     rax, qword ptr [rdi + MB_ENTITY]
.Lmbe_ret:
    ret

.global mob_type
.type mob_type, @function
mob_type:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lmbt_ret
    mov     eax, dword ptr [rdi + MB_TYPE]
.Lmbt_ret:
    ret

.global mob_ai_state
.type mob_ai_state, @function
mob_ai_state:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lmbas_ret
    mov     eax, dword ptr [rdi + MB_STATE]
.Lmbas_ret:
    ret

.global mob_health
.type mob_health, @function
mob_health:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lmbh_ret
    mov     eax, dword ptr [rdi + MB_HP]
.Lmbh_ret:
    ret

.global mob_is_dead
.type mob_is_dead, @function
mob_is_dead:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lmbd_ret
    cmp     dword ptr [rdi + MB_HP], 0
    setle   al
.Lmbd_ret:
    ret

# ---------------------------------------------------------------
# mob_damage(rdi=m, esi=amount) -> eax remaining health or -1
# ---------------------------------------------------------------
.global mob_damage
.type mob_damage, @function
mob_damage:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lmbdm_ret
    test    esi, esi
    jle     .Lmbdm_ret
    mov     eax, dword ptr [rdi + MB_HP]
    sub     eax, esi
    jns     .Lmbdm_store
    xor     eax, eax
.Lmbdm_store:
    mov     dword ptr [rdi + MB_HP], eax
.Lmbdm_ret:
    ret

# ---------------------------------------------------------------
# mob_set_target(rdi=m, xmm0=x, xmm1=y, xmm2=z) -> eax 1/0
# ---------------------------------------------------------------
.global mob_set_target
.type mob_set_target, @function
mob_set_target:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lmbst_ret
    movsd   qword ptr [rdi + MB_TX], xmm0
    movsd   qword ptr [rdi + MB_TY], xmm1
    movsd   qword ptr [rdi + MB_TZ], xmm2
    mov     dword ptr [rdi + MB_STATE], 1
    mov     eax, 1
.Lmbst_ret:
    ret

.global mob_clear_target
.type mob_clear_target, @function
mob_clear_target:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lmbct_ret
    mov     dword ptr [rdi + MB_STATE], 0
    mov     eax, 1
.Lmbct_ret:
    ret

# ---------------------------------------------------------------
# mob_chase_entity(rdi=m, rsi=targetEntity) -> eax 1/0
# ---------------------------------------------------------------
.global mob_chase_entity
.type mob_chase_entity, @function
mob_chase_entity:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lmbce_ret
    test    rsi, rsi
    jz      .Lmbce_ret
    test    dword ptr [rsi + ENT_FLAGS], ENT_REMOVED
    jnz     .Lmbce_ret
    mov     rcx, qword ptr [rdi + MB_ENTITY]
    test    rcx, rcx
    jz      .Lmbce_ret
    # sight range check using squared distance
    movsd   xmm0, qword ptr [rsi + ENT_X]
    subsd   xmm0, qword ptr [rcx + ENT_X]
    mulsd   xmm0, xmm0
    movsd   xmm1, qword ptr [rsi + ENT_Y]
    subsd   xmm1, qword ptr [rcx + ENT_Y]
    mulsd   xmm1, xmm1
    movsd   xmm2, qword ptr [rsi + ENT_Z]
    subsd   xmm2, qword ptr [rcx + ENT_Z]
    mulsd   xmm2, xmm2
    addsd   xmm0, xmm1
    addsd   xmm0, xmm2
    cvtsi2sd xmm3, dword ptr [rdi + MB_SIGHT]
    mulsd   xmm3, xmm3
    ucomisd xmm0, xmm3
    ja      .Lmbce_ret
    movsd   xmm0, qword ptr [rsi + ENT_X]
    movsd   xmm1, qword ptr [rsi + ENT_Y]
    movsd   xmm2, qword ptr [rsi + ENT_Z]
    jmp     mob_set_target
.Lmbce_ret:
    ret

# ---------------------------------------------------------------
# mob_distance_to_target(rdi=m) -> xmm0
# ---------------------------------------------------------------
.global mob_distance_to_target
.type mob_distance_to_target, @function
mob_distance_to_target:
    pxor    xmm0, xmm0
    test    rdi, rdi
    jz      .Lmbdt_ret
    mov     rcx, qword ptr [rdi + MB_ENTITY]
    test    rcx, rcx
    jz      .Lmbdt_ret
    movsd   xmm0, qword ptr [rdi + MB_TX]
    subsd   xmm0, qword ptr [rcx + ENT_X]
    mulsd   xmm0, xmm0
    movsd   xmm1, qword ptr [rdi + MB_TY]
    subsd   xmm1, qword ptr [rcx + ENT_Y]
    mulsd   xmm1, xmm1
    movsd   xmm2, qword ptr [rdi + MB_TZ]
    subsd   xmm2, qword ptr [rcx + ENT_Z]
    mulsd   xmm2, xmm2
    addsd   xmm0, xmm1
    addsd   xmm0, xmm2
    sqrtsd  xmm0, xmm0
.Lmbdt_ret:
    ret

# ---------------------------------------------------------------
# mob_tick(rdi=m, rsi=world, rdx=table) -> eax 0/1/2
# stack locals: 0 dx, 8 dz, 16 len, 24 dy, 32 flags, 40 vx, 48 vz
# ---------------------------------------------------------------
.global mob_tick
.type mob_tick, @function
mob_tick:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 64
    mov     rbx, rdi               # mob
    mov     r12, rsi               # world
    mov     r13, rdx               # table
    xor     r14d, r14d             # result
    test    rbx, rbx
    jz      .Lmbtk_done
    mov     r15, qword ptr [rbx + MB_ENTITY]
    test    r15, r15
    jz      .Lmbtk_done
    test    dword ptr [r15 + ENT_FLAGS], ENT_REMOVED
    jnz     .Lmbtk_done
    cmp     dword ptr [rbx + MB_HP], 0
    jle     .Lmbtk_done
    inc     dword ptr [rbx + MB_AGE]
    cmp     dword ptr [rbx + MB_ATKCD], 0
    jle     .Lmbtk_gravity
    dec     dword ptr [rbx + MB_ATKCD]
.Lmbtk_gravity:
    test    r12, r12
    jz      .Lmbtk_done
    test    r13, r13
    jz      .Lmbtk_done
    # gravity: vy = physics_apply_gravity(entity); if onGround -> 0
    mov     rdi, r15
    call    physics_apply_gravity
    test    dword ptr [r15 + ENT_FLAGS], ENT_ON_GROUND
    jz      .Lmbtk_vy_ok
    movsd   xmm0, qword ptr [rip + mb_zero]
.Lmbtk_vy_ok:
    movsd   qword ptr [r15 + ENT_VY], xmm0
    movsd   qword ptr [rsp + 24], xmm0   # dy
    # idle?
    cmp     dword ptr [rbx + MB_STATE], 1
    jne     .Lmbtk_idle_move
    # dx = tx - ex, dz = tz - ez
    movsd   xmm0, qword ptr [rbx + MB_TX]
    subsd   xmm0, qword ptr [r15 + ENT_X]
    movsd   qword ptr [rsp + 0], xmm0
    movsd   xmm1, qword ptr [rbx + MB_TZ]
    subsd   xmm1, qword ptr [r15 + ENT_Z]
    movsd   qword ptr [rsp + 8], xmm1
    # distSq horizontal
    movapd  xmm2, xmm0
    mulsd   xmm2, xmm2
    movapd  xmm3, xmm1
    mulsd   xmm3, xmm3
    addsd   xmm2, xmm3
    # reached if distSq < 0.36 and |ty - ey| <= 1.0
    movsd   xmm4, qword ptr [rip + mb_reach2]
    ucomisd xmm2, xmm4
    jae     .Lmbtk_move
    movsd   xmm0, qword ptr [rbx + MB_TY]
    subsd   xmm0, qword ptr [r15 + ENT_Y]
    movapd  xmm1, xmm0
    # abs(dy) <= 1.0
    pxor    xmm2, xmm2
    ucomisd xmm0, xmm2
    jae     .Lmbtk_abs_ok
    subsd   xmm2, xmm0
    movapd  xmm0, xmm2
.Lmbtk_abs_ok:
    ucomisd xmm0, qword ptr [rip + mb_one]
    ja      .Lmbtk_move
    # reached
    mov     dword ptr [rbx + MB_STATE], 0
    mov     r14d, 2
    jmp     .Lmbtk_done
.Lmbtk_move:
    sqrtsd  xmm0, xmm2
    movsd   qword ptr [rsp + 16], xmm0   # horizontal length
    movsd   xmm1, qword ptr [rsp + 0]
    divsd   xmm1, xmm0
    movsd   xmm2, qword ptr [rsp + 8]
    divsd   xmm2, xmm0
    movsd   xmm3, qword ptr [rbx + MB_SPEED]
    mulsd   xmm1, xmm3               # vx
    mulsd   xmm2, xmm3               # vz
    movsd   qword ptr [rsp + 40], xmm1
    movsd   qword ptr [rsp + 48], xmm2
    movsd   qword ptr [r15 + ENT_VX], xmm1
    movsd   qword ptr [r15 + ENT_VZ], xmm2
    # move_entity(entity, world, table, vx, dy, vz)
    mov     rdi, r15
    mov     rsi, r12
    mov     rdx, r13
    movsd   xmm0, qword ptr [rsp + 40]
    movsd   xmm1, qword ptr [rsp + 24]
    movsd   xmm2, qword ptr [rsp + 48]
    call    physics_move_entity
    mov     dword ptr [rsp + 32], eax
    # clear vy on downward Y collision
    test    eax, 2
    jz      .Lmbtk_moved
    movsd   xmm0, qword ptr [r15 + ENT_VY]
    pxor    xmm1, xmm1
    ucomisd xmm0, xmm1
    jae     .Lmbtk_moved
    movsd   qword ptr [r15 + ENT_VY], xmm1
.Lmbtk_moved:
    inc     dword ptr [rbx + MB_MOVED]
    mov     r14d, 1
    jmp     .Lmbtk_done
.Lmbtk_idle_move:
    # idle: gravity only (dx=0,dz=0)
    mov     rdi, r15
    mov     rsi, r12
    mov     rdx, r13
    pxor    xmm0, xmm0
    movsd   xmm1, qword ptr [rsp + 24]
    pxor    xmm2, xmm2
    call    physics_move_entity
    test    eax, 2
    jz      .Lmbtk_done
    movsd   xmm0, qword ptr [r15 + ENT_VY]
    pxor    xmm1, xmm1
    ucomisd xmm0, xmm1
    jae     .Lmbtk_done
    movsd   qword ptr [r15 + ENT_VY], xmm1
.Lmbtk_done:
    mov     eax, r14d
    add     rsp, 64
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
