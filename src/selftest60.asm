.intel_syntax noprefix

# selftest60.asm - Slice 60: PistonMovingBlockEntity tick/entity pushing rules.
# Covers PistonMath.getMovementArea, getMovement, progress offsets,
# collisionRelatedBlockState, collision box progress, slime bounce,
# IGNORE_ENTITY skip, honey stuck entity pull, source piston clip fix.

.set PM_MOVED, 0
.set PM_DIR, 4
.set PM_EXT, 8
.set PM_SRC, 12
.set PM_PROGRESS, 16
.set PM_PROGRESS_O, 20
.set PM_DEATH, 24
.set PM_LAST, 32
.set PM_CTX_WORLD, 0
.set PM_CTX_OPS, 8
.set PM_CTX_PX, 16
.set PM_CTX_PY, 20
.set PM_CTX_PZ, 24
.set PM_CTX_COUNT, 28
.set PM_CTX_BOUNDS, 32
.set PM_CTX_BOXES, 40
.set ENT_X, 24
.set ENT_Y, 32
.set ENT_Z, 40
.set ENT_VX, 48
.set ENT_VY, 56
.set ENT_VZ, 64
.set ENT_WIDTH, 80
.set ENT_HEIGHT, 84
.set ENT_FLAGS, 88

.section .bss
.align 64
s60_state:  .space 64
s60_ctx:    .space 64
s60_box:    .space 48
s60_out:    .space 48
s60_entbox: .space 48
s60_pool:   .space 2048            # 16 x 128-byte Entity
s60_used:   .space 16
s60_move_count: .space 8
s60_last_dx: .space 8
s60_last_dy: .space 8
s60_last_dz: .space 8

.section .data
.align 8
s60_ops:
    .quad s60_query
    .quad s60_move
    .quad s60_reaction
    .quad s60_sim
    .quad s60_support
    .quad 0
s60_fullbox:
    .double 0.0, 0.0, 0.0, 1.0, 1.0, 1.0

.section .rodata
.align 16
s60_abs_mask: .quad 0x7fffffffffffffff, 0x7fffffffffffffff
s60_eps: .double 0.000001
s60_zero: .double 0.0
s60_half: .double 0.5
s60_quarter: .double 0.25
s60_075: .double 0.75
s60_04: .double 0.4
s60_06: .double 0.6
s60_026: .double 0.26
s60_081: .double 0.81
s60_131: .double 1.31
s60_051: .double 0.51
s60_12: .double 1.2
s60_one: .double 1.0
s60_125: .double 1.25
s60_05: .double 0.5
s60_neg025: .double -0.25
s60_5: .double 5.0
s60_9: .double 9.0
s60_6: .double 6.0
s60_8: .double 8.0
s60_7: .double 7.0
s60_neg1: .double -1.0
s60_neg075: .double -0.75
s60_009: .double 0.009
s60_neg_half: .double -0.5
s60_054: .double 0.54
s60_055: .double 0.55
s60_105: .double 1.05
s60_neg12: .double -1.2
s60_neg07: .double -0.7
s60_gm_box: .double 1.0, 2.0, 3.0, 5.0, 6.0, 7.0
s60_gm_ent: .double 0.0, 1.0, 2.0, 10.0, 11.0, 12.0

# names
s60_n_state_size: .asciz "s60 pm_state_size == 40"
s60_n_ctx_size: .asciz "s60 pm_ctx_size == 48"
s60_n_ops_size: .asciz "s60 pm_ops_size == 48"
s60_n_init: .asciz "s60 pm_init returns 1"
s60_n_mvdir_ext: .asciz "s60 movement dir extending east == 5"
s60_n_pushdir_ext: .asciz "s60 push dir extending east == 5"
s60_n_mvdir_ret: .asciz "s60 movement dir retracting east == 4"
s60_n_crs66: .asciz "s60 collisionRelatedState sticky east base p=0 -> head 66"
s60_n_crs67: .asciz "s60 collisionRelatedState sticky east base p=0.5 -> head 67"
s60_n_crs_stone: .asciz "s60 collisionRelatedState stone source stays 1"
s60_n_prog_half: .asciz "s60 getProgress(1) lerp 0.25..0.75 == 0.5"
s60_n_prog_clamp: .asciz "s60 getProgress(1.5) clamped == 0.75"
s60_n_xoff: .asciz "s60 getXoff extending east p=0.25 == -0.75"
s60_n_yoff_up: .asciz "s60 getYoff retracting UP p=0.4 == 0.6"
s60_n_zoff_north: .asciz "s60 getZoff extending NORTH p=0.25 == 0.75"
s60_n_cbox_p0: .asciz "s60 collision box p=0 east ext minX == -1"
s60_n_cbox_p0max: .asciz "s60 collision box p=0 east ext maxX == 0"
s60_n_cbox_p5: .asciz "s60 collision box p=0.5 east ext minX == -0.5"
s60_n_cbox_p5max: .asciz "s60 collision box p=0.5 east ext maxX == 0.5"
s60_n_cbox_p1: .asciz "s60 collision box p=1 east ext minX == 0"
s60_n_cbox_p1max: .asciz "s60 collision box p=1 east ext maxX == 1"
s60_n_cbox_src: .asciz "s60 collision box source returns 0"
s60_n_cbox_ok: .asciz "s60 collision box non-source returns 1"
s60_n_cbox_p5min_half: .asciz "s60 collision box p=0.5 east ext minX == -0.5"
s60_n_ma_east_min: .asciz "s60 movementArea EAST amount .25 minX == 1"
s60_n_ma_east_max: .asciz "s60 movementArea EAST amount .25 maxX == 1.25"
s60_n_ma_west_min: .asciz "s60 movementArea WEST amount .25 minX == -0.25"
s60_n_ma_west_max: .asciz "s60 movementArea WEST amount .25 maxX == 0"
s60_n_ma_up_min: .asciz "s60 movementArea UP amount .25 minY == 1"
s60_n_ma_up_max: .asciz "s60 movementArea UP amount .25 maxY == 1.25"
s60_n_ma_down_min: .asciz "s60 movementArea DOWN amount .25 minY == -0.25"
s60_n_ma_down_max: .asciz "s60 movementArea DOWN amount .25 maxY == 0"
s60_n_ma_north_min: .asciz "s60 movementArea NORTH amount .25 minZ == -0.25"
s60_n_ma_north_max: .asciz "s60 movementArea NORTH amount .25 maxZ == 0"
s60_n_ma_south_min: .asciz "s60 movementArea SOUTH amount .25 minZ == 1"
s60_n_ma_south_max: .asciz "s60 movementArea SOUTH amount .25 maxZ == 1.25"
s60_n_gm_east: .asciz "s60 getMovement EAST == 5"
s60_n_gm_west: .asciz "s60 getMovement WEST == 9"
s60_n_gm_up: .asciz "s60 getMovement UP == 5"
s60_n_gm_down: .asciz "s60 getMovement DOWN == 9"
s60_n_gm_south: .asciz "s60 getMovement SOUTH == 5"
s60_n_gm_north: .asciz "s60 getMovement NORTH == 9"
# push test B
s60_n_t1_ret: .asciz "s60B tick1 returns 0"
s60_n_t1_prog: .asciz "s60B tick1 progress == 0.5"
s60_n_t1_progo: .asciz "s60B tick1 progressO == 0"
s60_n_t1_last: .asciz "s60B tick1 lastTicked == 1234"
s60_n_t1_cnt: .asciz "s60B tick1 one entity move"
s60_n_t1_dx: .asciz "s60B tick1 move dx == 0.26"
s60_n_t1_x: .asciz "s60B tick1 entity x == 0.81"
s60_n_t2_ret: .asciz "s60B tick2 returns 1 (reached 1.0)"
s60_n_t2_prog: .asciz "s60B tick2 progress == 1.0"
s60_n_t2_progo: .asciz "s60B tick2 progressO == 0.5"
s60_n_t2_cnt: .asciz "s60B tick2 two entity moves"
s60_n_t2_dx: .asciz "s60B tick2 move dx == 0.5"
s60_n_t2_x: .asciz "s60B tick2 entity x == 1.31"
s60_n_t3_ret: .asciz "s60B tick3 progressO>=1 returns 2"
s60_n_t3_last: .asciz "s60B tick3 lastTicked == 3000"
s60_n_t3_cnt: .asciz "s60B tick3 no additional entity move"
# ignore / slime
s60_n_ign_x: .asciz "s60C IGNORE_ENTITY entity not moved"
s60_n_ign_cnt: .asciz "s60C IGNORE_ENTITY move count 0"
s60_n_slime_vx: .asciz "s60C slime bounce sets vx = +1"
s60_n_slime_vy: .asciz "s60C slime bounce leaves vy unchanged 8"
s60_n_slime_vz: .asciz "s60C slime bounce leaves vz unchanged 7"
s60_n_slime_x: .asciz "s60C slime entity still pushed to 0.81"
s60_n_nosim_vx: .asciz "s60C canSimulateMovement=0 keeps vx 9"
s60_n_slime_w_vx: .asciz "s60C slime west bounce sets vx = -1"
s60_n_slime_w_x: .asciz "s60C slime west tick moves entity to 0.54"
# honey
s60_n_honey_x: .asciz "s60D honey east tick pulls entity -0.5 -> 0.0"
s60_n_honey_dx: .asciz "s60D honey stuck move dx == 0.5"
s60_n_honey_cnt: .asciz "s60D honey one stuck move"
s60_n_honey_air: .asciz "s60D honey vertical UP ignored"
s60_n_honey_ground: .asciz "s60D honey off-ground entity not moved"
s60_n_honey_reaction: .asciz "s60D honey reaction PUSH(1) not pulled"
s60_n_honey_support: .asciz "s60D honey supported outside center bounds still pulled"
s60_n_honey_nosupport: .asciz "s60D honey unsupported outside center bounds not moved"
# source clip
s60_n_src_cnt: .asciz "s60E retract source performs 2 moves (push + fix)"
s60_n_src_dx2: .asciz "s60E fix move dx == +0.51"
s60_n_src_x: .asciz "s60E entity final x == 1.2"
s60_n_src_prog: .asciz "s60E progress == 0.5"

.macro S60_EQ expect, name
    mov     edi, eax
    mov     esi, \expect
    lea     rdx, [rip + \name]
    call    rt_check_eq
.endm
.macro S60_DBL name, want
    movsd   xmm1, qword ptr [rip + \want]
    lea     rsi, [rip + \name]
    call    s60_dbl_ok
.endm

.section .text

s60_dbl_ok:
    subsd   xmm0, xmm1
    andpd   xmm0, xmmword ptr [rip + s60_abs_mask]
    comisd  xmm0, qword ptr [rip + s60_eps]
    setbe   al
    movzx   eax, al
    mov     rdx, rsi
    mov     esi, 1
    mov     edi, eax
    jmp     rt_check_eq

s60_ent_at:
    # edi=index -> rax ptr
    mov     eax, edi
    shl     rax, 7
    lea     rdx, [rip + s60_pool]
    add     rax, rdx
    ret

s60_ent_reset:
    # edi=index -> rax ptr; zero 128B, w=.6 h=1.8, sim=1, used=1
    mov     r8d, edi
    call    s60_ent_at
    mov     r11, rax
    mov     rdi, r11
    xor     eax, eax
    mov     ecx, 16
    rep     stosq
    mov     dword ptr [r11 + ENT_WIDTH], 0x3f19999a
    mov     dword ptr [r11 + ENT_HEIGHT], 0x3fe66666
    mov     dword ptr [r11 + 116], 1
    lea     rax, [rip + s60_used]
    mov     byte ptr [rax + r8], 1
    mov     rax, r11
    ret

s60_scene_clear:
    lea     rax, [rip + s60_used]
    xor     ecx, ecx
.Ls60sc_z:
    mov     byte ptr [rax + rcx], 0
    inc     ecx
    cmp     ecx, 16
    jb      .Ls60sc_z
    mov     qword ptr [rip + s60_move_count], 0
    mov     qword ptr [rip + s60_last_dx], 0
    mov     qword ptr [rip + s60_last_dy], 0
    mov     qword ptr [rip + s60_last_dz], 0
    ret

s60_set_pos:
    # rdi=ent, xmm0=x, xmm1=y, xmm2=z
    movsd   qword ptr [rdi + ENT_X], xmm0
    movsd   qword ptr [rdi + ENT_Y], xmm1
    movsd   qword ptr [rdi + ENT_Z], xmm2
    ret

# ---------------- mock entity ops ----------------
s60_query:
    # rdi=world, rsi=aabb, rdx=out, ecx=cap -> eax count
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 64
    mov     rbx, rsi
    mov     r12, rdx
    mov     r13d, ecx
    xor     r14d, r14d
    xor     r15d, r15d
.Ls60q_loop:
    lea     rax, [rip + s60_used]
    cmp     byte ptr [rax + r15], 0
    je      .Ls60q_next
    mov     edi, r15d
    call    s60_ent_at
    mov     rdi, rax
    mov     rsi, rsp
    call    entity_aabb
    mov     rdi, rbx
    mov     rsi, rsp
    call    pm_aabb_intersects
    test    eax, eax
    jz      .Ls60q_next
    cmp     r14d, r13d
    jae     .Ls60q_next
    mov     edi, r15d
    call    s60_ent_at
    mov     qword ptr [r12 + r14*8], rax
    inc     r14d
.Ls60q_next:
    inc     r15d
    cmp     r15d, 16
    jb      .Ls60q_loop
    mov     eax, r14d
    add     rsp, 64
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

s60_move:
    # rdi=world, rsi=ent, xmm0 dx, xmm1 dy, xmm2 dz
    inc     qword ptr [rip + s60_move_count]
    movsd   qword ptr [rip + s60_last_dx], xmm0
    movsd   qword ptr [rip + s60_last_dy], xmm1
    movsd   qword ptr [rip + s60_last_dz], xmm2
    addsd   xmm0, qword ptr [rsi + ENT_X]
    movsd   qword ptr [rsi + ENT_X], xmm0
    addsd   xmm1, qword ptr [rsi + ENT_Y]
    movsd   qword ptr [rsi + ENT_Y], xmm1
    addsd   xmm2, qword ptr [rsi + ENT_Z]
    movsd   qword ptr [rsi + ENT_Z], xmm2
    ret

s60_reaction:
    mov     eax, dword ptr [rsi + 112]
    ret
s60_sim:
    mov     eax, dword ptr [rsi + 116]
    ret
s60_support:
    mov     eax, dword ptr [rsi + 120]
    ret

s60_state_init:
    # edi=moved, esi=dir, edx=ext, ecx=src
    mov     r8d, ecx
    mov     ecx, edx
    mov     edx, esi
    mov     esi, edi
    lea     rdi, [rip + s60_state]
    jmp     pm_init

s60_ctx_full:
    # px=py=pz=0, count=1, bounds=boxes=s60_fullbox
    lea     rax, [rip + s60_ctx]
    lea     rcx, [rip + s60_ops]
    mov     qword ptr [rax + PM_CTX_WORLD], 0
    mov     qword ptr [rax + PM_CTX_OPS], rcx
    mov     dword ptr [rax + PM_CTX_PX], 0
    mov     dword ptr [rax + PM_CTX_PY], 0
    mov     dword ptr [rax + PM_CTX_PZ], 0
    mov     dword ptr [rax + PM_CTX_COUNT], 1
    lea     rcx, [rip + s60_fullbox]
    mov     qword ptr [rax + PM_CTX_BOUNDS], rcx
    mov     qword ptr [rax + PM_CTX_BOXES], rcx
    ret

# ---------------- Test A: accessors / geometry ----------------
s60_test_a:
    sub     rsp, 8
    call    pm_state_size
    S60_EQ 40, s60_n_state_size
    call    pm_ctx_size
    S60_EQ 48, s60_n_ctx_size
    call    pm_ops_size
    S60_EQ 48, s60_n_ops_size
    mov     edi, 1
    mov     esi, 5
    mov     edx, 1
    xor     ecx, ecx
    call    s60_state_init
    S60_EQ 1, s60_n_init
    lea     rdi, [rip + s60_state]
    call    pm_get_movement_direction
    S60_EQ 5, s60_n_mvdir_ext
    lea     rdi, [rip + s60_state]
    call    pm_get_push_direction
    S60_EQ 5, s60_n_pushdir_ext
    lea     rdi, [rip + s60_state]
    mov     dword ptr [rdi + PM_EXT], 0
    call    pm_get_movement_direction
    S60_EQ 4, s60_n_mvdir_ret
    # collisionRelatedState 42 sticky east retracted base, source
    mov     edi, 42
    mov     esi, 5
    xor     edx, edx
    mov     ecx, 1
    call    s60_state_init
    lea     rdi, [rip + s60_state]
    call    pm_collision_related_state
    S60_EQ 66, s60_n_crs66
    lea     rdi, [rip + s60_state]
    mov     dword ptr [rdi + PM_PROGRESS], 0x3f000000
    call    pm_collision_related_state
    S60_EQ 67, s60_n_crs67
    mov     edi, 1
    mov     esi, 5
    xor     edx, edx
    mov     ecx, 1
    call    s60_state_init
    lea     rdi, [rip + s60_state]
    call    pm_collision_related_state
    S60_EQ 1, s60_n_crs_stone
    # progress lerp
    lea     rdi, [rip + s60_state]
    mov     dword ptr [rdi + PM_PROGRESS_O], 0x3e800000   # 0.25
    mov     dword ptr [rdi + PM_PROGRESS], 0x3f400000     # 0.75
    movsd   xmm0, qword ptr [rip + s60_half]
    call    pm_get_progress
    S60_DBL s60_n_prog_half, s60_half
    lea     rdi, [rip + s60_state]
    movsd   xmm0, qword ptr [rip + s60_125]
    addsd   xmm0, qword ptr [rip + s60_quarter]           # 1.5
    call    pm_get_progress
    S60_DBL s60_n_prog_clamp, s60_075
    # xoff: ext east p=.25
    mov     edi, 1
    mov     esi, 5
    mov     edx, 1
    xor     ecx, ecx
    call    s60_state_init
    lea     rdi, [rip + s60_state]
    mov     dword ptr [rdi + PM_PROGRESS_O], 0x3e800000
    mov     dword ptr [rdi + PM_PROGRESS], 0x3e800000
    movsd   xmm0, qword ptr [rip + s60_one]
    call    pm_get_xoff
    S60_DBL s60_n_xoff, s60_neg075
    # yoff: retract UP p=.4
    mov     edi, 1
    mov     esi, 1
    xor     edx, edx
    xor     ecx, ecx
    call    s60_state_init
    lea     rdi, [rip + s60_state]
    mov     dword ptr [rdi + PM_PROGRESS_O], 0x3ecccccd   # 0.4
    mov     dword ptr [rdi + PM_PROGRESS], 0x3ecccccd
    movsd   xmm0, qword ptr [rip + s60_one]
    call    pm_get_yoff
    S60_DBL s60_n_yoff_up, s60_06
    # zoff: ext NORTH p=.25 -> extended -0.75 * stepZ(-1) = 0.75
    mov     edi, 1
    mov     esi, 2
    mov     edx, 1
    xor     ecx, ecx
    call    s60_state_init
    lea     rdi, [rip + s60_state]
    mov     dword ptr [rdi + PM_PROGRESS_O], 0x3e800000
    mov     dword ptr [rdi + PM_PROGRESS], 0x3e800000
    movsd   xmm0, qword ptr [rip + s60_one]
    call    pm_get_zoff
    S60_DBL s60_n_zoff_north, s60_075
    # collision box progression east ext non-source
    mov     edi, 1
    mov     esi, 5
    mov     edx, 1
    xor     ecx, ecx
    call    s60_state_init
    lea     rdi, [rip + s60_state]
    lea     rsi, [rip + s60_out]
    xor     edx, edx
    xor     ecx, ecx
    xor     r8d, r8d
    call    pm_get_collision_box
    S60_EQ 1, s60_n_cbox_ok
    movsd   xmm0, qword ptr [rip + s60_out + 0]
    S60_DBL s60_n_cbox_p0, s60_neg1
    movsd   xmm0, qword ptr [rip + s60_out + 24]
    S60_DBL s60_n_cbox_p0max, s60_zero
    lea     rdi, [rip + s60_state]
    mov     dword ptr [rdi + PM_PROGRESS], 0x3f000000
    lea     rsi, [rip + s60_out]
    xor     edx, edx
    xor     ecx, ecx
    xor     r8d, r8d
    call    pm_get_collision_box
    movsd   xmm0, qword ptr [rip + s60_out + 0]
    S60_DBL s60_n_cbox_p5, s60_neg_half
    movsd   xmm0, qword ptr [rip + s60_out + 24]
    S60_DBL s60_n_cbox_p5max, s60_half
    lea     rdi, [rip + s60_state]
    mov     dword ptr [rdi + PM_PROGRESS], 0x3f800000
    lea     rsi, [rip + s60_out]
    xor     edx, edx
    xor     ecx, ecx
    xor     r8d, r8d
    call    pm_get_collision_box
    movsd   xmm0, qword ptr [rip + s60_out + 0]
    S60_DBL s60_n_cbox_p1, s60_zero
    movsd   xmm0, qword ptr [rip + s60_out + 24]
    S60_DBL s60_n_cbox_p1max, s60_one
    lea     rdi, [rip + s60_state]
    mov     dword ptr [rdi + PM_SRC], 1
    lea     rsi, [rip + s60_out]
    xor     edx, edx
    xor     ecx, ecx
    xor     r8d, r8d
    call    pm_get_collision_box
    S60_EQ 0, s60_n_cbox_src
    # ---- movement area ----
    lea     rdi, [rip + s60_box]
    lea     rsi, [rip + s60_fullbox]
    mov     ecx, 6
    rep     movsq
    lea     rdi, [rip + s60_box]
    lea     rsi, [rip + s60_out]
    mov     edx, 5
    movsd   xmm0, qword ptr [rip + s60_quarter]
    call    pm_movement_area
    movsd   xmm0, qword ptr [rip + s60_out + 0]
    S60_DBL s60_n_ma_east_min, s60_one
    movsd   xmm0, qword ptr [rip + s60_out + 24]
    S60_DBL s60_n_ma_east_max, s60_125
    lea     rdi, [rip + s60_box]
    lea     rsi, [rip + s60_fullbox]
    mov     ecx, 6
    rep     movsq
    lea     rdi, [rip + s60_box]
    lea     rsi, [rip + s60_out]
    mov     edx, 4
    movsd   xmm0, qword ptr [rip + s60_quarter]
    call    pm_movement_area
    movsd   xmm0, qword ptr [rip + s60_out + 0]
    S60_DBL s60_n_ma_west_min, s60_neg025
    movsd   xmm0, qword ptr [rip + s60_out + 24]
    S60_DBL s60_n_ma_west_max, s60_zero
    lea     rdi, [rip + s60_box]
    lea     rsi, [rip + s60_fullbox]
    mov     ecx, 6
    rep     movsq
    lea     rdi, [rip + s60_box]
    lea     rsi, [rip + s60_out]
    mov     edx, 1
    movsd   xmm0, qword ptr [rip + s60_quarter]
    call    pm_movement_area
    movsd   xmm0, qword ptr [rip + s60_out + 8]
    S60_DBL s60_n_ma_up_min, s60_one
    movsd   xmm0, qword ptr [rip + s60_out + 32]
    S60_DBL s60_n_ma_up_max, s60_125
    lea     rdi, [rip + s60_box]
    lea     rsi, [rip + s60_fullbox]
    mov     ecx, 6
    rep     movsq
    lea     rdi, [rip + s60_box]
    lea     rsi, [rip + s60_out]
    xor     edx, edx
    movsd   xmm0, qword ptr [rip + s60_quarter]
    call    pm_movement_area
    movsd   xmm0, qword ptr [rip + s60_out + 8]
    S60_DBL s60_n_ma_down_min, s60_neg025
    movsd   xmm0, qword ptr [rip + s60_out + 32]
    S60_DBL s60_n_ma_down_max, s60_zero
    lea     rdi, [rip + s60_box]
    lea     rsi, [rip + s60_fullbox]
    mov     ecx, 6
    rep     movsq
    lea     rdi, [rip + s60_box]
    lea     rsi, [rip + s60_out]
    mov     edx, 2
    movsd   xmm0, qword ptr [rip + s60_quarter]
    call    pm_movement_area
    movsd   xmm0, qword ptr [rip + s60_out + 16]
    S60_DBL s60_n_ma_north_min, s60_neg025
    movsd   xmm0, qword ptr [rip + s60_out + 40]
    S60_DBL s60_n_ma_north_max, s60_zero
    lea     rdi, [rip + s60_box]
    lea     rsi, [rip + s60_fullbox]
    mov     ecx, 6
    rep     movsq
    lea     rdi, [rip + s60_box]
    lea     rsi, [rip + s60_out]
    mov     edx, 3
    movsd   xmm0, qword ptr [rip + s60_quarter]
    call    pm_movement_area
    movsd   xmm0, qword ptr [rip + s60_out + 16]
    S60_DBL s60_n_ma_south_min, s60_one
    movsd   xmm0, qword ptr [rip + s60_out + 40]
    S60_DBL s60_n_ma_south_max, s60_125
    # ---- getMovement ----
    lea     rdi, [rip + s60_gm_box]
    lea     rsi, [rip + s60_gm_ent]
    mov     edx, 5
    call    pm_get_movement
    S60_DBL s60_n_gm_east, s60_5
    lea     rdi, [rip + s60_gm_box]
    lea     rsi, [rip + s60_gm_ent]
    mov     edx, 4
    call    pm_get_movement
    S60_DBL s60_n_gm_west, s60_9
    lea     rdi, [rip + s60_gm_box]
    lea     rsi, [rip + s60_gm_ent]
    mov     edx, 1
    call    pm_get_movement
    S60_DBL s60_n_gm_up, s60_5
    lea     rdi, [rip + s60_gm_box]
    lea     rsi, [rip + s60_gm_ent]
    xor     edx, edx
    call    pm_get_movement
    S60_DBL s60_n_gm_down, s60_9
    lea     rdi, [rip + s60_gm_box]
    lea     rsi, [rip + s60_gm_ent]
    mov     edx, 3
    call    pm_get_movement
    S60_DBL s60_n_gm_south, s60_5
    lea     rdi, [rip + s60_gm_box]
    lea     rsi, [rip + s60_gm_ent]
    mov     edx, 2
    call    pm_get_movement
    S60_DBL s60_n_gm_north, s60_9
    add     rsp, 8
    ret

# ---------------- Test B: tick + entity push ----------------
s60_test_b:
    sub     rsp, 8
    call    s60_scene_clear
    xor     edi, edi
    call    s60_ent_reset
    mov     rdi, rax
    movsd   xmm0, qword ptr [rip + s60_055]
    movsd   xmm1, qword ptr [rip + s60_zero]
    movsd   xmm2, qword ptr [rip + s60_half]
    call    s60_set_pos
    call    s60_ctx_full
    mov     edi, 1
    mov     esi, 5
    mov     edx, 1
    xor     ecx, ecx
    call    s60_state_init
    lea     rdi, [rip + s60_state]
    lea     rsi, [rip + s60_ctx]
    mov     edx, 1234
    call    pm_tick_advance
    S60_EQ 0, s60_n_t1_ret
    lea     rdi, [rip + s60_state]
    movss   xmm0, dword ptr [rdi + PM_PROGRESS]
    cvtss2sd xmm0, xmm0
    S60_DBL s60_n_t1_prog, s60_half
    lea     rdi, [rip + s60_state]
    movss   xmm0, dword ptr [rdi + PM_PROGRESS_O]
    cvtss2sd xmm0, xmm0
    S60_DBL s60_n_t1_progo, s60_zero
    lea     rdi, [rip + s60_state]
    mov     rax, qword ptr [rdi + PM_LAST]
    S60_EQ 1234, s60_n_t1_last
    mov     rax, qword ptr [rip + s60_move_count]
    S60_EQ 1, s60_n_t1_cnt
    movsd   xmm0, qword ptr [rip + s60_last_dx]
    S60_DBL s60_n_t1_dx, s60_026
    xor     edi, edi
    call    s60_ent_at
    movsd   xmm0, qword ptr [rax + ENT_X]
    S60_DBL s60_n_t1_x, s60_081
    # tick 2
    lea     rdi, [rip + s60_state]
    lea     rsi, [rip + s60_ctx]
    mov     edx, 2000
    call    pm_tick_advance
    S60_EQ 1, s60_n_t2_ret
    lea     rdi, [rip + s60_state]
    movss   xmm0, dword ptr [rdi + PM_PROGRESS]
    cvtss2sd xmm0, xmm0
    S60_DBL s60_n_t2_prog, s60_one
    lea     rdi, [rip + s60_state]
    movss   xmm0, dword ptr [rdi + PM_PROGRESS_O]
    cvtss2sd xmm0, xmm0
    S60_DBL s60_n_t2_progo, s60_half
    mov     rax, qword ptr [rip + s60_move_count]
    S60_EQ 2, s60_n_t2_cnt
    movsd   xmm0, qword ptr [rip + s60_last_dx]
    S60_DBL s60_n_t2_dx, s60_half
    xor     edi, edi
    call    s60_ent_at
    movsd   xmm0, qword ptr [rax + ENT_X]
    S60_DBL s60_n_t2_x, s60_131
    # tick 3 progressO=1 -> return 2, no moves
    lea     rdi, [rip + s60_state]
    lea     rsi, [rip + s60_ctx]
    mov     edx, 3000
    call    pm_tick_advance
    S60_EQ 2, s60_n_t3_ret
    lea     rdi, [rip + s60_state]
    mov     rax, qword ptr [rdi + PM_LAST]
    S60_EQ 3000, s60_n_t3_last
    mov     rax, qword ptr [rip + s60_move_count]
    S60_EQ 2, s60_n_t3_cnt
    add     rsp, 8
    ret

# ---------------- Test C: IGNORE_ENTITY + slime bounce ----------------
s60_test_c:
    sub     rsp, 8
    # ignore entity
    call    s60_scene_clear
    xor     edi, edi
    call    s60_ent_reset
    mov     dword ptr [rax + 112], 4
    mov     rdi, rax
    movsd   xmm0, qword ptr [rip + s60_055]
    movsd   xmm1, qword ptr [rip + s60_zero]
    movsd   xmm2, qword ptr [rip + s60_half]
    call    s60_set_pos
    call    s60_ctx_full
    mov     edi, 1
    mov     esi, 5
    mov     edx, 1
    xor     ecx, ecx
    call    s60_state_init
    lea     rdi, [rip + s60_state]
    lea     rsi, [rip + s60_ctx]
    mov     edx, 1
    call    pm_tick_advance
    xor     edi, edi
    call    s60_ent_at
    movsd   xmm0, qword ptr [rax + ENT_X]
    S60_DBL s60_n_ign_x, s60_055
    mov     rax, qword ptr [rip + s60_move_count]
    S60_EQ 0, s60_n_ign_cnt
    # slime east bounce
    call    s60_scene_clear
    xor     edi, edi
    call    s60_ent_reset
    mov     rdi, rax
    movsd   xmm0, qword ptr [rip + s60_055]
    movsd   xmm1, qword ptr [rip + s60_zero]
    movsd   xmm2, qword ptr [rip + s60_half]
    call    s60_set_pos
    xor     edi, edi
    call    s60_ent_at
    movsd   xmm0, qword ptr [rip + s60_9]
    movsd   qword ptr [rax + ENT_VX], xmm0
    movsd   xmm0, qword ptr [rip + s60_8]
    movsd   qword ptr [rax + ENT_VY], xmm0
    movsd   xmm0, qword ptr [rip + s60_7]
    movsd   qword ptr [rax + ENT_VZ], xmm0
    call    s60_ctx_full
    mov     edi, 2
    mov     esi, 5
    mov     edx, 1
    xor     ecx, ecx
    call    s60_state_init
    lea     rdi, [rip + s60_state]
    lea     rsi, [rip + s60_ctx]
    mov     edx, 10
    call    pm_tick_advance
    xor     edi, edi
    call    s60_ent_at
    movsd   xmm0, qword ptr [rax + ENT_VX]
    S60_DBL s60_n_slime_vx, s60_one
    xor     edi, edi
    call    s60_ent_at
    movsd   xmm0, qword ptr [rax + ENT_VY]
    S60_DBL s60_n_slime_vy, s60_8
    xor     edi, edi
    call    s60_ent_at
    movsd   xmm0, qword ptr [rax + ENT_VZ]
    S60_DBL s60_n_slime_vz, s60_7
    xor     edi, edi
    call    s60_ent_at
    movsd   xmm0, qword ptr [rax + ENT_X]
    S60_DBL s60_n_slime_x, s60_081
    # canSimulateMovement = 0 -> vx unchanged
    call    s60_scene_clear
    xor     edi, edi
    call    s60_ent_reset
    mov     dword ptr [rax + 116], 0
    mov     rdi, rax
    movsd   xmm0, qword ptr [rip + s60_055]
    movsd   xmm1, qword ptr [rip + s60_zero]
    movsd   xmm2, qword ptr [rip + s60_half]
    call    s60_set_pos
    xor     edi, edi
    call    s60_ent_at
    movsd   xmm0, qword ptr [rip + s60_9]
    movsd   qword ptr [rax + ENT_VX], xmm0
    xor     edi, edi
    mov     esi, 5
    mov     edx, 1
    xor     ecx, ecx
    call    s60_state_init
    lea     rdi, [rip + s60_state]
    lea     rsi, [rip + s60_ctx]
    xor     edx, edx
    call    pm_tick_advance
    xor     edi, edi
    call    s60_ent_at
    movsd   xmm0, qword ptr [rax + ENT_VX]
    S60_DBL s60_n_nosim_vx, s60_9
    # slime west bounce: entity at x=1.05, dir=4(WEST), ext=1 -> aabb at pos+1
    call    s60_scene_clear
    xor     edi, edi
    call    s60_ent_reset
    mov     rdi, rax
    movsd   xmm0, qword ptr [rip + s60_105]
    movsd   xmm1, qword ptr [rip + s60_zero]
    movsd   xmm2, qword ptr [rip + s60_half]
    call    s60_set_pos
    xor     edi, edi
    call    s60_ent_at
    movsd   xmm0, qword ptr [rip + s60_9]
    movsd   qword ptr [rax + ENT_VX], xmm0
    mov     edi, 2
    mov     esi, 4
    mov     edx, 1
    xor     ecx, ecx
    call    s60_state_init
    lea     rdi, [rip + s60_state]
    lea     rsi, [rip + s60_ctx]
    mov     edx, 20
    call    pm_tick_advance
    xor     edi, edi
    call    s60_ent_at
    movsd   xmm0, qword ptr [rax + ENT_VX]
    S60_DBL s60_n_slime_w_vx, s60_neg1
    xor     edi, edi
    call    s60_ent_at
    movsd   xmm0, qword ptr [rax + ENT_X]
    S60_DBL s60_n_slime_w_x, s60_054
    add     rsp, 8
    ret

# ---------------- Test D: honey stuck entities ----------------
s60_test_d:
    sub     rsp, 8
    # east honey pulls entity at x=-0.5 -> 0.0
    call    s60_scene_clear
    xor     edi, edi
    call    s60_ent_reset
    mov     dword ptr [rax + ENT_FLAGS], 1          # onGround
    mov     rdi, rax
    movsd   xmm0, qword ptr [rip + s60_neg_half]
    movsd   xmm1, qword ptr [rip + s60_zero]
    movsd   xmm2, qword ptr [rip + s60_half]
    call    s60_set_pos
    call    s60_ctx_full
    mov     edi, 3
    mov     esi, 5
    mov     edx, 1
    xor     ecx, ecx
    call    s60_state_init
    lea     rdi, [rip + s60_state]
    lea     rsi, [rip + s60_ctx]
    xor     edx, edx
    call    pm_tick_advance
    xor     edi, edi
    call    s60_ent_at
    movsd   xmm0, qword ptr [rax + ENT_X]
    S60_DBL s60_n_honey_x, s60_zero
    movsd   xmm0, qword ptr [rip + s60_last_dx]
    S60_DBL s60_n_honey_dx, s60_half
    mov     rax, qword ptr [rip + s60_move_count]
    S60_EQ 1, s60_n_honey_cnt
    # vertical UP ignored
    call    s60_scene_clear
    xor     edi, edi
    call    s60_ent_reset
    mov     dword ptr [rax + ENT_FLAGS], 1
    mov     rdi, rax
    movsd   xmm0, qword ptr [rip + s60_neg_half]
    movsd   xmm1, qword ptr [rip + s60_zero]
    movsd   xmm2, qword ptr [rip + s60_half]
    call    s60_set_pos
    mov     edi, 3
    mov     esi, 1
    mov     edx, 1
    xor     ecx, ecx
    call    s60_state_init
    lea     rdi, [rip + s60_state]
    lea     rsi, [rip + s60_ctx]
    xor     edx, edx
    call    pm_tick_advance
    mov     rax, qword ptr [rip + s60_move_count]
    S60_EQ 0, s60_n_honey_air
    # off-ground ignored
    call    s60_scene_clear
    xor     edi, edi
    call    s60_ent_reset
    mov     rdi, rax
    movsd   xmm0, qword ptr [rip + s60_neg_half]
    movsd   xmm1, qword ptr [rip + s60_zero]
    movsd   xmm2, qword ptr [rip + s60_half]
    call    s60_set_pos
    mov     edi, 3
    mov     esi, 5
    mov     edx, 1
    xor     ecx, ecx
    call    s60_state_init
    lea     rdi, [rip + s60_state]
    lea     rsi, [rip + s60_ctx]
    xor     edx, edx
    call    pm_tick_advance
    mov     rax, qword ptr [rip + s60_move_count]
    S60_EQ 0, s60_n_honey_ground
    # reaction PUSH(1) ignored
    call    s60_scene_clear
    xor     edi, edi
    call    s60_ent_reset
    mov     dword ptr [rax + ENT_FLAGS], 1
    mov     dword ptr [rax + 112], 1
    mov     rdi, rax
    movsd   xmm0, qword ptr [rip + s60_neg_half]
    movsd   xmm1, qword ptr [rip + s60_zero]
    movsd   xmm2, qword ptr [rip + s60_half]
    call    s60_set_pos
    mov     edi, 3
    mov     esi, 5
    mov     edx, 1
    xor     ecx, ecx
    call    s60_state_init
    lea     rdi, [rip + s60_state]
    lea     rsi, [rip + s60_ctx]
    xor     edx, edx
    call    pm_tick_advance
    mov     rax, qword ptr [rip + s60_move_count]
    S60_EQ 0, s60_n_honey_reaction
    # supported outside center bounds: x=-1.2 (bbox intersects [-1..0]), support=1
    call    s60_scene_clear
    xor     edi, edi
    call    s60_ent_reset
    mov     dword ptr [rax + ENT_FLAGS], 1
    mov     dword ptr [rax + 120], 1
    mov     rdi, rax
    movsd   xmm0, qword ptr [rip + s60_neg12]
    movsd   xmm1, qword ptr [rip + s60_zero]
    movsd   xmm2, qword ptr [rip + s60_half]
    call    s60_set_pos
    mov     edi, 3
    mov     esi, 5
    mov     edx, 1
    xor     ecx, ecx
    call    s60_state_init
    lea     rdi, [rip + s60_state]
    lea     rsi, [rip + s60_ctx]
    xor     edx, edx
    call    pm_tick_advance
    xor     edi, edi
    call    s60_ent_at
    movsd   xmm0, qword ptr [rax + ENT_X]
    S60_DBL s60_n_honey_support, s60_neg07
    # same position support=0 -> not moved
    call    s60_scene_clear
    xor     edi, edi
    call    s60_ent_reset
    mov     dword ptr [rax + ENT_FLAGS], 1
    mov     rdi, rax
    movsd   xmm0, qword ptr [rip + s60_neg12]
    movsd   xmm1, qword ptr [rip + s60_zero]
    movsd   xmm2, qword ptr [rip + s60_half]
    call    s60_set_pos
    mov     edi, 3
    mov     esi, 5
    mov     edx, 1
    xor     ecx, ecx
    call    s60_state_init
    lea     rdi, [rip + s60_state]
    lea     rsi, [rip + s60_ctx]
    xor     edx, edx
    call    pm_tick_advance
    mov     rax, qword ptr [rip + s60_move_count]
    S60_EQ 0, s60_n_honey_nosupport
    add     rsp, 8
    ret

# ---------------- Test E: source piston retract clip fix ----------------
s60_test_e:
    sub     rsp, 8
    call    s60_scene_clear
    xor     edi, edi
    call    s60_ent_reset
    mov     rdi, rax
    movsd   xmm0, qword ptr [rip + s60_12]
    movsd   xmm1, qword ptr [rip + s60_zero]
    movsd   xmm2, qword ptr [rip + s60_half]
    call    s60_set_pos
    call    s60_ctx_full
    mov     edi, 42
    mov     esi, 5
    xor     edx, edx
    mov     ecx, 1
    call    s60_state_init
    lea     rdi, [rip + s60_state]
    lea     rsi, [rip + s60_ctx]
    mov     edx, 1
    call    pm_tick_advance
    mov     rax, qword ptr [rip + s60_move_count]
    S60_EQ 2, s60_n_src_cnt
    movsd   xmm0, qword ptr [rip + s60_last_dx]
    S60_DBL s60_n_src_dx2, s60_051
    xor     edi, edi
    call    s60_ent_at
    movsd   xmm0, qword ptr [rax + ENT_X]
    S60_DBL s60_n_src_x, s60_12
    lea     rdi, [rip + s60_state]
    movss   xmm0, dword ptr [rdi + PM_PROGRESS]
    cvtss2sd xmm0, xmm0
    S60_DBL s60_n_src_prog, s60_half
    add     rsp, 8
    ret

.global selftest60_main
.type selftest60_main, @function
selftest60_main:
    sub     rsp, 8
    call    s60_test_a
    call    s60_test_b
    call    s60_test_c
    call    s60_test_d
    call    s60_test_e
    add     rsp, 8
    ret
.size selftest60_main, . - selftest60_main

.section .note.GNU-stack,"",@progbits
