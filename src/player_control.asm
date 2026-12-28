.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 19 - Player movement intent (WASD + look yaw) -> entity velocity
#
# Coordinate conventions match Minecraft:
#   yaw 0   -> facing +Z (south)
#   yaw 90  -> facing -X (west)
#   yaw -90 -> facing +X (east)
#   yaw 180 -> facing -Z (north)
#   forward  +1 = W, -1 = S
#   strafe   +1 = D (right), -1 = A (left)
#
# Look vectors:
#   forward = (-sin(yaw), 0,  cos(yaw))
#   right   = (-cos(yaw), 0, -sin(yaw))
#
# Flags (bit field):
#   bit0 sprint  -> speed multiplier 1.30
#   bit1 sneak   -> speed multiplier 0.30 (takes precedence over sprint)
#   bit2 jump    -> if entity is on ground, vy := 0.42 and onGround := false
#
# Speed constants (blocks per tick):
#   walk 0.215, sprint 0.2795, sneak 0.0645
# Diagonal input is normalised to unit length before scaling.  Inputs are
# clamped to [-1, 1].  The vertical velocity is preserved except for jumps.
#
# API:
#   player_control_velocity(edi=forward, esi=strafe, edx=flags,
#                           xmm0=yawDeg) -> xmm0=vx, xmm1=vz
#   player_control_apply(rdi=player, esi=forward, edx=strafe,
#                        ecx=flags) -> eax 1 ok / -1 bad
#   player_control_stop(rdi=player) -> eax 1 ok / -1 bad
#   player_control_jump(rdi=player) -> eax 1 jumped / 0 airborne / -1 bad
# ---------------------------------------------------------------------------

.equ PC_JUMP_VY, 56                  # Entity.vy double offset

.section .rodata
.align 8
pc_walk:     .double 0.215
pc_sprint:   .double 1.3
pc_sneak:    .double 0.3
pc_one:      .double 1.0
pc_zero:     .double 0.0
pc_pi180:    .double 0.017453292519943295
pc_jump_vy:  .double 0.42

.section .text

# ---------------------------------------------------------------------------
# player_control_velocity
# ---------------------------------------------------------------------------
.global player_control_velocity
.type player_control_velocity, @function
player_control_velocity:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 32
    mov     r13d, edx                   # flags
    # clamp forward
    mov     ebx, edi
    cmp     ebx, 1
    jle     .Lpcv_fwd_lo
    mov     ebx, 1
.Lpcv_fwd_lo:
    cmp     ebx, -1
    jge     .Lpcv_fwd_ok
    mov     ebx, -1
.Lpcv_fwd_ok:
    # clamp strafe
    mov     r12d, esi
    cmp     r12d, 1
    jle     .Lpcv_str_lo
    mov     r12d, 1
.Lpcv_str_lo:
    cmp     r12d, -1
    jge     .Lpcv_str_ok
    mov     r12d, -1
.Lpcv_str_ok:
    # radians
    mulsd   xmm0, qword ptr [rip + pc_pi180]
    movsd   qword ptr [rsp + 16], xmm0
    call    mth_sin                     # float in xmm0
    cvtss2sd xmm0, xmm0
    movsd   qword ptr [rsp + 0], xmm0   # sinYaw
    movsd   xmm0, qword ptr [rsp + 16]
    call    mth_cos
    cvtss2sd xmm0, xmm0
    movsd   qword ptr [rsp + 8], xmm0   # cosYaw
    # moveX = -sin*fwd - cos*strafe
    cvtsi2sd xmm1, ebx                  # fwd
    cvtsi2sd xmm2, r12d                 # strafe
    movsd   xmm3, qword ptr [rsp + 0]
    mulsd   xmm3, xmm1                  # sin*fwd
    movsd   xmm4, qword ptr [rsp + 8]
    mulsd   xmm4, xmm2                  # cos*strafe
    addsd   xmm3, xmm4
    xorpd   xmm3, xmmword ptr [rip + pc_neg_mask]  # -(...) = moveX
    movapd  xmm0, xmm3                  # xmm0 = moveX
    # moveZ = cos*fwd - sin*strafe
    movsd   xmm4, qword ptr [rsp + 8]
    mulsd   xmm4, xmm1
    movsd   xmm5, qword ptr [rsp + 0]
    mulsd   xmm5, xmm2
    subsd   xmm4, xmm5
    movapd  xmm1, xmm4                  # xmm1 = moveZ
    # length
    movapd  xmm2, xmm0
    mulsd   xmm2, xmm2
    movapd  xmm3, xmm1
    mulsd   xmm3, xmm3
    addsd   xmm2, xmm3
    sqrtsd  xmm2, xmm2
    ucomisd xmm2, qword ptr [rip + pc_one]
    jbe     .Lpcv_no_norm
    movsd   xmm3, qword ptr [rip + pc_one]
    divsd   xmm3, xmm2
    mulsd   xmm0, xmm3
    mulsd   xmm1, xmm3
.Lpcv_no_norm:
    # choose speed multiplier
    test    r13d, 2                     # sneak
    jz      .Lpcv_check_sprint
    movsd   xmm2, qword ptr [rip + pc_sneak]
    jmp     .Lpcv_scale
.Lpcv_check_sprint:
    movsd   xmm2, qword ptr [rip + pc_one]
    test    r13d, 1
    jz      .Lpcv_scale
    movsd   xmm2, qword ptr [rip + pc_sprint]
.Lpcv_scale:
    mulsd   xmm2, qword ptr [rip + pc_walk]
    mulsd   xmm0, xmm2
    mulsd   xmm1, xmm2
    add     rsp, 32
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .rodata
.align 16
pc_neg_mask:
    .quad 0x8000000000000000
    .quad 0x0000000000000000

.section .text

# ---------------------------------------------------------------------------
# player_control_jump(rdi=player) -> eax 1 jumped / 0 airborne / -1 bad
# ---------------------------------------------------------------------------
.global player_control_jump
.type player_control_jump, @function
player_control_jump:
    test    rdi, rdi
    jz      .Lpcj_bad
    push    rbx
    call    player_get_entity
    test    rax, rax
    jz      .Lpcj_bad_pop
    mov     rbx, rax
    mov     rdi, rbx
    call    entity_is_on_ground
    test    eax, eax
    jz      .Lpcj_air
    movsd   xmm0, qword ptr [rip + pc_jump_vy]
    movsd   qword ptr [rbx + PC_JUMP_VY], xmm0
    mov     rdi, rbx
    xor     esi, esi
    call    entity_set_on_ground
    mov     eax, 1
    pop     rbx
    ret
.Lpcj_air:
    xor     eax, eax
    pop     rbx
    ret
.Lpcj_bad_pop:
    pop     rbx
.Lpcj_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
# player_control_apply(rdi=player, esi=forward, edx=strafe, ecx=flags)
# ---------------------------------------------------------------------------
.global player_control_apply
.type player_control_apply, @function
player_control_apply:
    test    rdi, rdi
    jz      .Lpca_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi                    # player
    mov     r12d, esi                   # forward
    mov     r13d, edx                   # strafe
    mov     r14d, ecx                   # flags
    call    player_get_entity
    test    rax, rax
    jz      .Lpca_bad_pop
    mov     r15, rax                    # entity
    mov     rdi, rbx
    call    player_get_yaw
    mov     edi, r12d
    mov     esi, r13d
    mov     edx, r14d
    call    player_control_velocity
    # xmm0=vx, xmm1=vz; preserve vy
    movapd  xmm2, xmm1
    movsd   xmm1, qword ptr [r15 + PC_JUMP_VY]
    mov     rdi, r15
    call    entity_set_motion
    test    r14d, 4
    jz      .Lpca_ok
    # jump only if grounded
    mov     rdi, r15
    call    entity_is_on_ground
    test    eax, eax
    jz      .Lpca_ok
    movsd   xmm0, qword ptr [rip + pc_jump_vy]
    movsd   qword ptr [r15 + PC_JUMP_VY], xmm0
    mov     rdi, r15
    xor     esi, esi
    call    entity_set_on_ground
.Lpca_ok:
    mov     eax, 1
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lpca_bad_pop:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
.Lpca_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
# player_control_stop(rdi=player) -> eax 1 / -1
# ---------------------------------------------------------------------------
.global player_control_stop
.type player_control_stop, @function
player_control_stop:
    test    rdi, rdi
    jz      .Lpcs_bad
    push    rbx
    call    player_get_entity
    test    rax, rax
    jz      .Lpcs_bad_pop
    mov     rbx, rax
    pxor    xmm0, xmm0
    movsd   xmm1, qword ptr [rbx + PC_JUMP_VY]
    pxor    xmm2, xmm2
    mov     rdi, rbx
    call    entity_set_motion
    mov     eax, 1
    pop     rbx
    ret
.Lpcs_bad_pop:
    pop     rbx
.Lpcs_bad:
    mov     rax, -1
    ret

.section .note.GNU-stack,"",@progbits
