.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 10 - Player: server-side player state around Entity + PlayerInventory
#
# Player (176 bytes, arena):
#   +0   qword Entity*          +8  qword PlayerInventory*
#   +16  dword gameMode (0 survival,1 creative,2 adventure,3 spectator)
#   +20  dword health           +24 dword maxHealth
#   +28  dword foodLevel        +32 float saturation    +36 float exhaustion
#   +40  dword xpLevel          +44 dword xpTotal
#   +48  dword airSupply        +52 dword fireTicks
#   +56  dword score            +60 dword selectedSlot
#   +64  double x  +72 double y  +80 double z
#   +88  float yaw  +92 float pitch
#   +96  dword onGround         +100 dword mainArm (0 right,1 left, Slice 53)
#   +104 double respawnX +112 double respawnY +120 double respawnZ
#   +128 dword flags            +132 dword ticksAlive
#   +136 dword id               +140 dword reserved2
#   +144 qword extra            +152 qword reserved3 +160 qword reserved4
#   +168 qword reserved5        (size 176)
#
# API:
#   player_create(edi=entityId, esi=entityType, rdx=uuidLo, rcx=uuidHi,
#                 xmm0=x, xmm1=y, xmm2=z) -> rax Player* or 0
#   player_get_entity(rdi) -> rax
#   player_get_inventory(rdi) -> rax
#   player_get_id(rdi) -> eax
#   player_get_game_mode(rdi) -> eax
#   player_set_game_mode(rdi, esi) -> eax 1/0 (0..3)
#   player_is_creative / player_is_survival / player_is_adventure /
#   player_is_spectator (rdi) -> eax 0/1
#   player_get_health / player_get_max_health / player_set_max_health(rdi, esi)
#   player_set_health(rdi, esi) -> eax new health
#   player_heal(rdi, esi) -> eax health after
#   player_damage(rdi, esi) -> eax damage actually applied
#   player_is_dead(rdi) -> eax 0/1
#   player_get_food / player_set_food(rdi, esi)
#   player_add_food(rdi, esi) -> eax clamped food
#   player_eat(rdi, esi=nutrition, xmm0=saturation) -> eax 0/1 (1 if eaten)
#   player_get_saturation / player_set_saturation(rdi, xmm0 double)
#   player_add_exhaustion(rdi, xmm0 double) -> eax 1 if a 4.0 threshold fired
#   player_get_xp_level / player_get_xp_total(rdi) -> eax
#   player_add_xp(rdi, esi) -> eax new level
#   player_get_selected_slot(rdi) -> eax
#   player_set_selected_slot(rdi, esi) -> eax 1/0
#   player_get_held_stack(rdi) -> rax ItemStack* or 0
#   player_get_offhand_stack(rdi) -> rax ItemStack* or 0
#   player_get_hand_stack(rdi, esi=hand 0 main/1 off) -> rax ItemStack* or 0
#   player_get_main_arm(rdi) -> eax 0 right / 1 left
#   player_set_main_arm(rdi, esi=0/1) -> eax 1/0
#   player_swap_offhand(rdi) -> eax 1/0 (vanilla Swap Offhand)
#   player_consume_hand(rdi, esi=hand, edx=count) -> eax removed (exact slot)
#   player_add_to_inventory(rdi=player, rsi=stack, rdx=registry) -> eax moved
#   player_tick(rdi) -> eax ticksAlive
#   player_damage_tick? no
#   player_get_x/y/z (rdi) -> xmm0 double
#   player_get_yaw/pitch (rdi) -> xmm0 double
#   player_teleport(rdi, xmm0=x, xmm1=y, xmm2=z) -> eax 1
#   player_set_rotation(rdi, xmm0=yaw, xmm1=pitch) -> eax 1
#   player_set_respawn(rdi, xmm0=x, xmm1=y, xmm2=z) -> eax 1
#   player_get_respawn_x/y/z (rdi) -> xmm0 double
#   player_respawn(rdi) -> eax 1/0
# ---------------------------------------------------------------------------

.equ PL_ENTITY, 0
.equ PL_INV, 8
.equ PL_GAMEMODE, 16
.equ PL_HEALTH, 20
.equ PL_MAXHEALTH, 24
.equ PL_FOOD, 28
.equ PL_SATURATION, 32
.equ PL_EXHAUSTION, 36
.equ PL_XPLEVEL, 40
.equ PL_XPTOTAL, 44
.equ PL_AIR, 48
.equ PL_FIRE, 52
.equ PL_SCORE, 56
.equ PL_SELECTED, 60
.equ PL_X, 64
.equ PL_Y, 72
.equ PL_Z, 80
.equ PL_YAW, 88
.equ PL_PITCH, 92
.equ PL_ON_GROUND, 96
.equ PL_MAIN_ARM, 100
.equ PL_RESPAWN_X, 104
.equ PL_RESPAWN_Y, 112
.equ PL_RESPAWN_Z, 120
.equ PL_FLAGS, 128
.equ PL_TICKS, 132
.equ PL_ID, 136
.equ PL_RESERVED2, 140
.equ PL_EXTRA, 144
.equ PL_RESERVED3, 152
.equ PL_RESERVED4, 160
.equ PL_RESERVED5, 168
.equ PL_SIZE, 176

.equ ENT_FLAGS, 88
.equ ENT_X, 24
.equ ENT_Y, 32
.equ ENT_Z, 40
.equ ENT_YAW, 72
.equ ENT_PITCH, 76

.equ PL_GM_SURVIVAL, 0
.equ PL_GM_CREATIVE, 1
.equ PL_GM_ADVENTURE, 2
.equ PL_GM_SPECTATOR, 3

.section .rodata
.align 8
pl_zero:       .double 0.0
pl_one:        .double 1.0
pl_four:       .double 4.0
pl_sat_init:   .double 5.0

.section .text

.global player_create
.type player_create, @function
player_create:
    # edi=id, esi=type, rdx=uuidLo, rcx=uuidHi, xmm0..2 pos
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 80
    mov     dword ptr [rsp + 0], edi
    mov     dword ptr [rsp + 4], esi
    mov     qword ptr [rsp + 8], rdx
    mov     qword ptr [rsp + 16], rcx
    movsd   qword ptr [rsp + 24], xmm0
    movsd   qword ptr [rsp + 32], xmm1
    movsd   qword ptr [rsp + 40], xmm2
    mov     edi, PL_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lpc_fail
    mov     rbx, rax                # player
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, PL_SIZE
    call    rt_memset
    call    inventory_create
    test    rax, rax
    jz      .Lpc_fail
    mov     qword ptr [rbx + PL_INV], rax
    mov     edi, dword ptr [rsp + 0]
    mov     esi, dword ptr [rsp + 4]
    mov     rdx, qword ptr [rsp + 8]
    mov     rcx, qword ptr [rsp + 16]
    movsd   xmm0, qword ptr [rsp + 24]
    movsd   xmm1, qword ptr [rsp + 32]
    movsd   xmm2, qword ptr [rsp + 40]
    call    entity_create
    test    rax, rax
    jz      .Lpc_fail
    mov     qword ptr [rbx + PL_ENTITY], rax
    mov     dword ptr [rbx + PL_GAMEMODE], PL_GM_SURVIVAL
    mov     dword ptr [rbx + PL_HEALTH], 20
    mov     dword ptr [rbx + PL_MAXHEALTH], 20
    mov     dword ptr [rbx + PL_FOOD], 20
    mov     eax, 0x40A00000         # 5.0f
    mov     dword ptr [rbx + PL_SATURATION], eax
    mov     dword ptr [rbx + PL_AIR], 300
    mov     eax, dword ptr [rsp + 0]
    mov     dword ptr [rbx + PL_ID], eax
    movsd   xmm0, qword ptr [rsp + 24]
    movsd   qword ptr [rbx + PL_X], xmm0
    movsd   xmm0, qword ptr [rsp + 32]
    movsd   qword ptr [rbx + PL_Y], xmm0
    movsd   xmm0, qword ptr [rsp + 40]
    movsd   qword ptr [rbx + PL_Z], xmm0
    movsd   xmm0, qword ptr [rsp + 24]
    movsd   qword ptr [rbx + PL_RESPAWN_X], xmm0
    movsd   xmm0, qword ptr [rsp + 32]
    movsd   qword ptr [rbx + PL_RESPAWN_Y], xmm0
    movsd   xmm0, qword ptr [rsp + 40]
    movsd   qword ptr [rbx + PL_RESPAWN_Z], xmm0
    mov     rax, rbx
    jmp     .Lpc_ret
.Lpc_fail:
    xor     eax, eax
.Lpc_ret:
    add     rsp, 80
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global player_get_entity
.type player_get_entity, @function
player_get_entity:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpge_ret
    mov     rax, qword ptr [rdi + PL_ENTITY]
.Lpge_ret:
    ret

.global player_get_inventory
.type player_get_inventory, @function
player_get_inventory:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpgi_ret
    mov     rax, qword ptr [rdi + PL_INV]
.Lpgi_ret:
    ret

.global player_get_id
.type player_get_id, @function
player_get_id:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpgid_ret
    mov     eax, dword ptr [rdi + PL_ID]
.Lpgid_ret:
    ret

.global player_get_game_mode
.type player_get_game_mode, @function
player_get_game_mode:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpgm_ret
    mov     eax, dword ptr [rdi + PL_GAMEMODE]
.Lpgm_ret:
    ret

.global player_set_game_mode
.type player_set_game_mode, @function
player_set_game_mode:
    test    rdi, rdi
    jz      .Lspgm_fail
    cmp     esi, 3
    ja      .Lspgm_fail
    mov     dword ptr [rdi + PL_GAMEMODE], esi
    mov     eax, 1
    ret
.Lspgm_fail:
    xor     eax, eax
    ret

.macro PL_GM_CHECK name, gm
.global \name
.type \name, @function
\name:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpgc_end_\@
    cmp     dword ptr [rdi + PL_GAMEMODE], \gm
    sete    al
    movzx   eax, al
.Lpgc_end_\@:
    ret
.endm

PL_GM_CHECK player_is_survival, PL_GM_SURVIVAL
PL_GM_CHECK player_is_creative, PL_GM_CREATIVE
PL_GM_CHECK player_is_adventure, PL_GM_ADVENTURE
PL_GM_CHECK player_is_spectator, PL_GM_SPECTATOR

.macro PL_GET_I32 name, off
.global \name
.type \name, @function
\name:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpgi_end_\@
    mov     eax, dword ptr [rdi + \off]
.Lpgi_end_\@:
    ret
.endm

PL_GET_I32 player_get_health, PL_HEALTH
PL_GET_I32 player_get_max_health, PL_MAXHEALTH
PL_GET_I32 player_get_food, PL_FOOD
PL_GET_I32 player_get_xp_level, PL_XPLEVEL
PL_GET_I32 player_get_xp_total, PL_XPTOTAL
PL_GET_I32 player_get_selected_slot, PL_SELECTED
PL_GET_I32 player_get_ticks, PL_TICKS

.global player_set_max_health
.type player_set_max_health, @function
player_set_max_health:
    test    rdi, rdi
    jz      .Lpsmh_fail
    test    esi, esi
    jle     .Lpsmh_fail
    mov     dword ptr [rdi + PL_MAXHEALTH], esi
    mov     eax, esi
    mov     ecx, dword ptr [rdi + PL_HEALTH]
    cmp     ecx, eax
    jle     .Lpsmh_ret
    mov     dword ptr [rdi + PL_HEALTH], eax
.Lpsmh_ret:
    mov     eax, 1
    ret
.Lpsmh_fail:
    xor     eax, eax
    ret

.global player_set_health
.type player_set_health, @function
player_set_health:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpsh_ret
    mov     ecx, dword ptr [rdi + PL_MAXHEALTH]
    test    ecx, ecx
    jg      .Lpsh_clamp
    mov     ecx, 20
.Lpsh_clamp:
    test    esi, esi
    jns     .Lpsh_hi
    xor     esi, esi
.Lpsh_hi:
    cmp     esi, ecx
    jle     .Lpsh_store
    mov     esi, ecx
.Lpsh_store:
    mov     dword ptr [rdi + PL_HEALTH], esi
    mov     eax, esi
    test    esi, esi
    jnz     .Lpsh_ret
    mov     rdi, qword ptr [rdi + PL_ENTITY]
    test    rdi, rdi
    jz      .Lpsh_ret
    call    entity_discard
    xor     eax, eax
.Lpsh_ret:
    ret

.global player_is_dead
.type player_is_dead, @function
player_is_dead:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpisd_ret
    cmp     dword ptr [rdi + PL_HEALTH], 0
    jle     .Lpisd_yes
    ret
.Lpisd_yes:
    mov     eax, 1
.Lpisd_ret:
    ret

.global player_heal
.type player_heal, @function
player_heal:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpheal_ret
    mov     eax, dword ptr [rdi + PL_HEALTH]
    test    eax, eax
    jle     .Lpheal_ret
    test    esi, esi
    jle     .Lpheal_ret
    mov     ecx, dword ptr [rdi + PL_MAXHEALTH]
    cmp     eax, ecx
    jge     .Lpheal_dead
    add     eax, esi
    cmp     eax, ecx
    jle     .Lpheal_store
    mov     eax, ecx
.Lpheal_store:
    mov     dword ptr [rdi + PL_HEALTH], eax
    ret
.Lpheal_dead:
    xor     eax, eax
.Lpheal_ret:
    ret

.global player_damage
.type player_damage, @function
player_damage:
    # rdi=player, esi=amount -> eax applied
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpdmg_ret
    test    esi, esi
    jle     .Lpdmg_ret
    cmp     dword ptr [rdi + PL_GAMEMODE], PL_GM_CREATIVE
    je      .Lpdmg_ret
    cmp     dword ptr [rdi + PL_GAMEMODE], PL_GM_SPECTATOR
    je      .Lpdmg_ret
    mov     ecx, dword ptr [rdi + PL_HEALTH]
    test    ecx, ecx
    jle     .Lpdmg_ret
    cmp     esi, ecx
    jle     .Lpdmg_apply
    mov     esi, ecx
.Lpdmg_apply:
    sub     ecx, esi
    mov     dword ptr [rdi + PL_HEALTH], ecx
    mov     eax, esi
    test    ecx, ecx
    jnz     .Lpdmg_ret
    push    rax
    mov     rdi, qword ptr [rdi + PL_ENTITY]
    test    rdi, rdi
    jz      .Lpdmg_pop
    call    entity_discard
.Lpdmg_pop:
    pop     rax
.Lpdmg_ret:
    ret

.global player_set_food
.type player_set_food, @function
player_set_food:
    test    rdi, rdi
    jz      .Lpsf_fail
    test    esi, esi
    js      .Lpsf_fail
    cmp     esi, 20
    jle     .Lpsf_store
    mov     esi, 20
.Lpsf_store:
    mov     dword ptr [rdi + PL_FOOD], esi
    mov     eax, 1
    ret
.Lpsf_fail:
    xor     eax, eax
    ret

.global player_add_food
.type player_add_food, @function
player_add_food:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpaf_ret
    mov     eax, dword ptr [rdi + PL_FOOD]
    test    esi, esi
    jle     .Lpaf_ret
    add     eax, esi
    cmp     eax, 20
    jle     .Lpaf_store
    mov     eax, 20
.Lpaf_store:
    mov     dword ptr [rdi + PL_FOOD], eax
.Lpaf_ret:
    ret

.global player_eat
.type player_eat, @function
player_eat:
    # rdi=player, esi=nutrition, xmm0=saturation -> eax 1 if eaten
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpeat_ret
    cmp     dword ptr [rdi + PL_FOOD], 20
    jge     .Lpeat_ret
    push    rbx
    sub     rsp, 16
    mov     rbx, rdi
    movsd   qword ptr [rsp], xmm0
    call    player_add_food
    movss   xmm1, dword ptr [rbx + PL_SATURATION]
    cvtss2sd xmm1, xmm1
    addsd   xmm1, qword ptr [rsp]
    cvtsd2ss xmm1, xmm1
    movss   dword ptr [rbx + PL_SATURATION], xmm1
    mov     eax, 1
    add     rsp, 16
    pop     rbx
.Lpeat_ret:
    ret

.global player_get_saturation
.type player_get_saturation, @function
player_get_saturation:
    pxor    xmm0, xmm0
    test    rdi, rdi
    jz      .Lpgs_ret
    movss   xmm0, dword ptr [rdi + PL_SATURATION]
    cvtss2sd xmm0, xmm0
.Lpgs_ret:
    ret

.global player_set_saturation
.type player_set_saturation, @function
player_set_saturation:
    test    rdi, rdi
    jz      .Lpss_fail
    pxor    xmm1, xmm1
    ucomisd xmm0, xmm1
    jae     .Lpss_nonneg
    pxor    xmm0, xmm0
.Lpss_nonneg:
    cvtsd2ss xmm1, xmm0
    movss   dword ptr [rdi + PL_SATURATION], xmm1
    mov     eax, 1
    ret
.Lpss_fail:
    xor     eax, eax
    ret

.global player_add_exhaustion
.type player_add_exhaustion, @function
player_add_exhaustion:
    # rdi=player, xmm0=amount -> eax 1 if threshold consumed
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpae_ret
    movss   xmm1, dword ptr [rdi + PL_EXHAUSTION]
    cvtss2sd xmm1, xmm1
    addsd   xmm1, xmm0
    ucomisd xmm1, qword ptr [rip + pl_four]
    jb      .Lpae_store
    subsd   xmm1, qword ptr [rip + pl_four]
    cvtsd2ss xmm2, xmm1
    movss   dword ptr [rdi + PL_EXHAUSTION], xmm2
    # saturation -= 1.0; if <= 0 then food--
    movss   xmm2, dword ptr [rdi + PL_SATURATION]
    cvtss2sd xmm2, xmm2
    subsd   xmm2, qword ptr [rip + pl_one]
    ucomisd xmm2, qword ptr [rip + pl_zero]
    jae     .Lpae_sat_ok
    pxor    xmm2, xmm2
    mov     ecx, dword ptr [rdi + PL_FOOD]
    test    ecx, ecx
    jle     .Lpae_sat_ok
    dec     dword ptr [rdi + PL_FOOD]
.Lpae_sat_ok:
    cvtsd2ss xmm2, xmm2
    movss   dword ptr [rdi + PL_SATURATION], xmm2
    mov     eax, 1
    ret
.Lpae_store:
    cvtsd2ss xmm2, xmm1
    movss   dword ptr [rdi + PL_EXHAUSTION], xmm2
.Lpae_ret:
    ret

.global player_add_xp
.type player_add_xp, @function
player_add_xp:
    # rdi=player, esi=amount -> eax new level
    mov     eax, 0
    test    rdi, rdi
    jz      .Lpax_ret
    test    esi, esi
    jle     .Lpax_ret_level
    add     dword ptr [rdi + PL_XPTOTAL], esi
.Lpax_ret_level:
    mov     eax, dword ptr [rdi + PL_XPTOTAL]
    test    eax, eax
    jns     .Lpax_div
    xor     eax, eax
.Lpax_div:
    xor     edx, edx
    mov     ecx, 7
    div     ecx
    mov     dword ptr [rdi + PL_XPLEVEL], eax
.Lpax_ret:
    ret

.global player_set_selected_slot
.type player_set_selected_slot, @function
player_set_selected_slot:
    test    rdi, rdi
    jz      .Lpsss_fail
    cmp     esi, 8
    ja      .Lpsss_fail
    mov     dword ptr [rdi + PL_SELECTED], esi
    mov     rdi, qword ptr [rdi + PL_INV]
    test    rdi, rdi
    jz      .Lpsss_fail
    call    inventory_set_selected
    ret
.Lpsss_fail:
    xor     eax, eax
    ret

.global player_get_held_stack
.type player_get_held_stack, @function
player_get_held_stack:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpghs_ret
    mov     rdi, qword ptr [rdi + PL_INV]
    test    rdi, rdi
    jz      .Lpghs_ret
    jmp     inventory_get_selected_slot
.Lpghs_ret:
    ret

.global player_get_offhand_stack
.type player_get_offhand_stack, @function
player_get_offhand_stack:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpghos_ret
    mov     rdi, qword ptr [rdi + PL_INV]
    test    rdi, rdi
    jz      .Lpghos_ret
    mov     esi, 40
    jmp     inventory_slot_ptr
.Lpghos_ret:
    ret

.global player_get_hand_stack
.type player_get_hand_stack, @function
player_get_hand_stack:
    # rdi=player, esi=hand (0 main, 1 offhand) -> rax ItemStack* or 0
    test    rdi, rdi
    jz      .Lpghst_null
    cmp     esi, 0
    je      .Lpghst_main
    cmp     esi, 1
    jne     .Lpghst_null
    jmp     player_get_offhand_stack
.Lpghst_main:
    jmp     player_get_held_stack
.Lpghst_null:
    xor     eax, eax
    ret

.global player_get_main_arm
.type player_get_main_arm, @function
player_get_main_arm:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpgma_ret
    mov     eax, dword ptr [rdi + PL_MAIN_ARM]
    cmp     eax, 1
    jbe     .Lpgma_ret
    xor     eax, eax
.Lpgma_ret:
    ret

.global player_set_main_arm
.type player_set_main_arm, @function
player_set_main_arm:
    test    rdi, rdi
    jz      .Lpsma_bad
    cmp     esi, 1
    ja      .Lpsma_bad
    mov     dword ptr [rdi + PL_MAIN_ARM], esi
    mov     eax, 1
    ret
.Lpsma_bad:
    xor     eax, eax
    ret

.global player_swap_offhand
.type player_swap_offhand, @function
player_swap_offhand:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpso_ret
    push    rbx
    mov     rbx, rdi
    mov     rdi, qword ptr [rbx + PL_INV]
    test    rdi, rdi
    jz      .Lpso_fail
    call    inventory_swap_selected_offhand
.Lpso_fail:
    pop     rbx
.Lpso_ret:
    ret

.global player_consume_hand
.type player_consume_hand, @function
player_consume_hand:
    # rdi=player, esi=hand (0 main/1 off), edx=count -> eax removed
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpch_ret
    mov     rdi, qword ptr [rdi + PL_INV]
    test    rdi, rdi
    jz      .Lpch_ret
    cmp     esi, 0
    je      .Lpch_main
    cmp     esi, 1
    jne     .Lpch_ret
    mov     esi, 40
    jmp     inventory_consume_slot
.Lpch_main:
    mov     esi, dword ptr [rdi + 1312]
    jmp     inventory_consume_slot
.Lpch_ret:
    ret

.global player_add_to_inventory
.type player_add_to_inventory, @function
player_add_to_inventory:
    test    rdi, rdi
    jz      .Lpati_fail
    mov     rdi, qword ptr [rdi + PL_INV]
    test    rdi, rdi
    jz      .Lpati_fail
    jmp     inventory_add_stack
.Lpati_fail:
    xor     eax, eax
    ret

.global player_tick
.type player_tick, @function
player_tick:
    # rdi=player -> eax ticks alive
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpt_ret
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdi
    mov     rdi, qword ptr [rbx + PL_ENTITY]
    test    rdi, rdi
    jz      .Lpt_after_entity
    call    entity_tick
.Lpt_after_entity:
    inc     dword ptr [rbx + PL_TICKS]
    cmp     dword ptr [rbx + PL_GAMEMODE], PL_GM_CREATIVE
    je      .Lpt_done
    cmp     dword ptr [rbx + PL_GAMEMODE], PL_GM_SPECTATOR
    je      .Lpt_done
    mov     eax, dword ptr [rbx + PL_TICKS]
    mov     ecx, 80
    xor     edx, edx
    div     ecx
    test    edx, edx
    jnz     .Lpt_done
    # every 80 ticks: regen or starve
    mov     eax, dword ptr [rbx + PL_HEALTH]
    test    eax, eax
    jle     .Lpt_done
    cmp     dword ptr [rbx + PL_FOOD], 18
    jl      .Lpt_check_starve
    mov     ecx, dword ptr [rbx + PL_MAXHEALTH]
    cmp     eax, ecx
    jge     .Lpt_done
    mov     rdi, rbx
    mov     esi, 1
    call    player_heal
    jmp     .Lpt_done
.Lpt_check_starve:
    cmp     dword ptr [rbx + PL_FOOD], 0
    jne     .Lpt_done
    mov     rdi, rbx
    mov     esi, 1
    call    player_damage
.Lpt_done:
    mov     eax, dword ptr [rbx + PL_TICKS]
    add     rsp, 8
    pop     r12
    pop     rbx
.Lpt_ret:
    ret

.macro PL_GET_D name, off
.global \name
.type \name, @function
\name:
    pxor    xmm0, xmm0
    test    rdi, rdi
    jz      .Lpgd_end_\@
    movsd   xmm0, qword ptr [rdi + \off]
.Lpgd_end_\@:
    ret
.endm

PL_GET_D player_get_x, PL_X
PL_GET_D player_get_y, PL_Y
PL_GET_D player_get_z, PL_Z
PL_GET_D player_get_respawn_x, PL_RESPAWN_X
PL_GET_D player_get_respawn_y, PL_RESPAWN_Y
PL_GET_D player_get_respawn_z, PL_RESPAWN_Z

.global player_get_yaw
.type player_get_yaw, @function
player_get_yaw:
    pxor    xmm0, xmm0
    test    rdi, rdi
    jz      .Lpgy_ret
    movss   xmm0, dword ptr [rdi + PL_YAW]
    cvtss2sd xmm0, xmm0
.Lpgy_ret:
    ret

.global player_get_pitch
.type player_get_pitch, @function
player_get_pitch:
    pxor    xmm0, xmm0
    test    rdi, rdi
    jz      .Lpgp_ret
    movss   xmm0, dword ptr [rdi + PL_PITCH]
    cvtss2sd xmm0, xmm0
.Lpgp_ret:
    ret

.global player_teleport
.type player_teleport, @function
player_teleport:
    test    rdi, rdi
    jz      .Lptp_fail
    push    rbx
    sub     rsp, 16
    mov     rbx, rdi
    movsd   qword ptr [rsp], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rbx + PL_X], xmm0
    movsd   qword ptr [rbx + PL_Y], xmm1
    movsd   qword ptr [rbx + PL_Z], xmm2
    mov     rdi, qword ptr [rbx + PL_ENTITY]
    test    rdi, rdi
    jz      .Lptp_done
    call    entity_set_pos
.Lptp_done:
    mov     eax, 1
    add     rsp, 16
    pop     rbx
    ret
.Lptp_fail:
    xor     eax, eax
    ret

.global player_set_rotation
.type player_set_rotation, @function
player_set_rotation:
    test    rdi, rdi
    jz      .Lpsrot_fail
    push    rbx
    sub     rsp, 16
    mov     rbx, rdi
    movsd   qword ptr [rsp], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    cvtsd2ss xmm2, xmm0
    movss   dword ptr [rbx + PL_YAW], xmm2
    cvtsd2ss xmm3, xmm1
    movss   dword ptr [rbx + PL_PITCH], xmm3
    mov     rdi, qword ptr [rbx + PL_ENTITY]
    test    rdi, rdi
    jz      .Lpsrot_done
    movsd   xmm0, qword ptr [rsp]
    movsd   xmm1, qword ptr [rsp + 8]
    call    entity_set_rotation
.Lpsrot_done:
    mov     eax, 1
    add     rsp, 16
    pop     rbx
    ret
.Lpsrot_fail:
    xor     eax, eax
    ret

.global player_set_respawn
.type player_set_respawn, @function
player_set_respawn:
    test    rdi, rdi
    jz      .Lpsr_fail
    movsd   qword ptr [rdi + PL_RESPAWN_X], xmm0
    movsd   qword ptr [rdi + PL_RESPAWN_Y], xmm1
    movsd   qword ptr [rdi + PL_RESPAWN_Z], xmm2
    mov     eax, 1
    ret
.Lpsr_fail:
    xor     eax, eax
    ret

.global player_respawn
.type player_respawn, @function
player_respawn:
    test    rdi, rdi
    jz      .Lpr_fail
    push    rbx
    sub     rsp, 16
    mov     rbx, rdi
    mov     eax, dword ptr [rbx + PL_MAXHEALTH]
    test    eax, eax
    jg      .Lpr_hp
    mov     eax, 20
    mov     dword ptr [rbx + PL_MAXHEALTH], eax
.Lpr_hp:
    mov     dword ptr [rbx + PL_HEALTH], eax
    mov     dword ptr [rbx + PL_FOOD], 20
    mov     eax, 0x40A00000
    mov     dword ptr [rbx + PL_SATURATION], eax
    mov     dword ptr [rbx + PL_EXHAUSTION], 0
    mov     dword ptr [rbx + PL_AIR], 300
    mov     dword ptr [rbx + PL_FIRE], 0
    mov     rdi, qword ptr [rbx + PL_INV]
    test    rdi, rdi
    jz      .Lpr_entity
    call    inventory_clear
.Lpr_entity:
    mov     rdi, qword ptr [rbx + PL_ENTITY]
    test    rdi, rdi
    jz      .Lpr_pos
    and     dword ptr [rdi + ENT_FLAGS], ~4     # clear removed flag
    movsd   xmm0, qword ptr [rbx + PL_RESPAWN_X]
    movsd   xmm1, qword ptr [rbx + PL_RESPAWN_Y]
    movsd   xmm2, qword ptr [rbx + PL_RESPAWN_Z]
    call    entity_set_pos
.Lpr_pos:
    movsd   xmm0, qword ptr [rbx + PL_RESPAWN_X]
    movsd   qword ptr [rbx + PL_X], xmm0
    movsd   xmm0, qword ptr [rbx + PL_RESPAWN_Y]
    movsd   qword ptr [rbx + PL_Y], xmm0
    movsd   xmm0, qword ptr [rbx + PL_RESPAWN_Z]
    movsd   qword ptr [rbx + PL_Z], xmm0
    mov     eax, 1
    add     rsp, 16
    pop     rbx
    ret
.Lpr_fail:
    xor     eax, eax
    ret

.section .note.GNU-stack,"",@progbits
