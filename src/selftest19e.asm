.intel_syntax noprefix

.section .bss
.align 16
t19e_vx: .skip 8
t19e_vz: .skip 8

.section .rodata
.align 16
t19e_abs: .quad 0x7fffffffffffffff
          .quad 0x7fffffffffffffff
t19e_eps: .double 0.0001

.align 8
c19e_yaw0:   .double 0.0
c19e_yaw90:  .double 90.0
c19e_yawm90: .double -90.0
c19e_yaw180: .double 180.0
c19e_zero:   .double 0.0
c19e_walk:   .double 0.215
c19e_nwalk:  .double -0.215
c19e_sprint: .double 0.2795
c19e_sneak:  .double 0.0645
c19e_diag:   .double 0.1520279579551077
c19e_ndiag:  .double -0.1520279579551077
c19e_042:    .double 0.42
c19e_1_5:    .double 1.5
c19e_64:     .double 64.0
c19e_2_5:    .double 2.5

n19e_pcreate: .asciz "player_control.player.create"
n19e_entity:  .asciz "player_control.player.entity"
n19e_y0_fwd:  .asciz "player_control.yaw0.forward.x"
n19e_y0_fwdz: .asciz "player_control.yaw0.forward.z"
n19e_y0_back: .asciz "player_control.yaw0.back.z"
n19e_y0_sr:   .asciz "player_control.yaw0.strafe.right.x"
n19e_y0_sr2:  .asciz "player_control.yaw0.strafe.right.z"
n19e_y0_sl:   .asciz "player_control.yaw0.strafe.left.x"
n19e_y0_diagx: .asciz "player_control.yaw0.diag.right.x"
n19e_y0_diagz: .asciz "player_control.yaw0.diag.right.z"
n19e_y0_diag2x: .asciz "player_control.yaw0.diag.left.x"
n19e_y0_diag2z: .asciz "player_control.yaw0.diag.left.z"
n19e_y90x:    .asciz "player_control.yaw90.forward.x"
n19e_y90z:    .asciz "player_control.yaw90.forward.z"
n19e_ym90x:   .asciz "player_control.yawm90.forward.x"
n19e_ym90z:   .asciz "player_control.yawm90.forward.z"
n19e_y180x:   .asciz "player_control.yaw180.forward.x"
n19e_y180z:   .asciz "player_control.yaw180.forward.z"
n19e_sprintx: .asciz "player_control.sprint.x"
n19e_sprintz: .asciz "player_control.sprint.z"
n19e_sneakx:  .asciz "player_control.sneak.x"
n19e_sneakz:  .asciz "player_control.sneak.z"
n19e_bothx:   .asciz "player_control.sneak.over.sprint.x"
n19e_bothz:   .asciz "player_control.sneak.over.sprint.z"
n19e_clampx:  .asciz "player_control.clamp.diag.x"
n19e_clampz:  .asciz "player_control.clamp.diag.z"
n19e_zerox:   .asciz "player_control.zero.x"
n19e_zeroz:   .asciz "player_control.zero.z"
n19e_al_bad:  .asciz "player_control.apply.null"
n19e_al_ok:   .asciz "player_control.apply.returns.1"
n19e_al_vx:   .asciz "player_control.apply.entity.vx"
n19e_al_vz:   .asciz "player_control.apply.entity.vz"
n19e_jump_ok: .asciz "player_control.apply.jump.returns"
n19e_jump_vy: .asciz "player_control.apply.jump.vy.042"
n19e_jump_g:  .asciz "player_control.apply.jump.clears.ground"
n19e_air_vy:  .asciz "player_control.apply.air.jump.vy.kept"
n19e_air_g:   .asciz "player_control.apply.air.stays.air"
n19e_j_fn0:   .asciz "player_control.jump.air.returns.0"
n19e_j_fn1:   .asciz "player_control.jump.ground.returns.1"
n19e_j_fnvy:  .asciz "player_control.jump.sets.vy"
n19e_j_fng:   .asciz "player_control.jump.clears.ground"
n19e_j_bad:   .asciz "player_control.jump.null"
n19e_s_bad:   .asciz "player_control.stop.null"
n19e_s_ok:    .asciz "player_control.stop.returns.1"
n19e_s_vx:    .asciz "player_control.stop.vx.zero"
n19e_s_vz:    .asciz "player_control.stop.vz.zero"
n19e_s_vy:    .asciz "player_control.stop.vy.kept"
n19e_yaw_set: .asciz "player_control.yaw.90.set"
n19e_yawx:    .asciz "player_control.apply.yaw90.vx"
n19e_yawz:    .asciz "player_control.apply.yaw90.vz"

.section .text

.macro C19E reg, val, lbl
    mov     rdi, \reg
    mov     rsi, \val
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.type t19e_near, @function
t19e_near:
    subsd   xmm0, xmm1
    andpd   xmm0, xmmword ptr [rip + t19e_abs]
    ucomisd xmm0, qword ptr [rip + t19e_eps]
    setb    al
    movzx   eax, al
    ret

.macro NEAR constlbl, lbl
    movsd   xmm0, qword ptr [rip + t19e_vx]
    movsd   xmm1, qword ptr [rip + \constlbl]
    call    t19e_near
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro NEARZ constlbl, lbl
    movsd   xmm0, qword ptr [rip + t19e_vz]
    movsd   xmm1, qword ptr [rip + \constlbl]
    call    t19e_near
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro VEL fwd, str, flags, yawlbl, xlbl, zlbl, namex, namez
    mov     edi, \fwd
    mov     esi, \str
    mov     edx, \flags
    movsd   xmm0, qword ptr [rip + \yawlbl]
    call    player_control_velocity
    movsd   qword ptr [rip + t19e_vx], xmm0
    movsd   qword ptr [rip + t19e_vz], xmm1
    NEAR    \xlbl, \namex
    NEARZ   \zlbl, \namez
.endm

.global selftest19e_main
.type selftest19e_main, @function
selftest19e_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24

    # ---------------- pure movement vectors ----------------
    VEL 1, 0, 0, c19e_yaw0, c19e_zero, c19e_walk, n19e_y0_fwd, n19e_y0_fwdz
    VEL -1, 0, 0, c19e_yaw0, c19e_zero, c19e_nwalk, n19e_zeroz, n19e_y0_back
    # reuse labels carefully: back test already checks x via zeroz label (duplicate ok)
    VEL 0, 1, 0, c19e_yaw0, c19e_nwalk, c19e_zero, n19e_y0_sr, n19e_y0_sr2
    VEL 0, -1, 0, c19e_yaw0, c19e_walk, c19e_zero, n19e_y0_sl, n19e_zeroz
    VEL 1, 1, 0, c19e_yaw0, c19e_ndiag, c19e_diag, n19e_y0_diagx, n19e_y0_diagz
    VEL 1, -1, 0, c19e_yaw0, c19e_diag, c19e_diag, n19e_y0_diag2x, n19e_y0_diag2z
    VEL 1, 0, 0, c19e_yaw90, c19e_nwalk, c19e_zero, n19e_y90x, n19e_y90z
    VEL 1, 0, 0, c19e_yawm90, c19e_walk, c19e_zero, n19e_ym90x, n19e_ym90z
    VEL 1, 0, 0, c19e_yaw180, c19e_zero, c19e_nwalk, n19e_y180x, n19e_y180z
    VEL 1, 0, 1, c19e_yaw0, c19e_zero, c19e_sprint, n19e_sprintx, n19e_sprintz
    VEL 1, 0, 2, c19e_yaw0, c19e_zero, c19e_sneak, n19e_sneakx, n19e_sneakz
    VEL 1, 0, 3, c19e_yaw0, c19e_zero, c19e_sneak, n19e_bothx, n19e_bothz
    VEL 5, -5, 0, c19e_yaw0, c19e_diag, c19e_diag, n19e_clampx, n19e_clampz
    VEL 0, 0, 0, c19e_yaw0, c19e_zero, c19e_zero, n19e_zerox, n19e_zeroz

    # ---------------- player entity setup ----------------
    mov     edi, 7
    mov     esi, 1
    mov     rdx, 0x1122334455667788
    mov     rcx, 0x99aabbccddeeff00
    movsd   xmm0, qword ptr [rip + c19e_1_5]
    movsd   xmm1, qword ptr [rip + c19e_64]
    movsd   xmm2, qword ptr [rip + c19e_2_5]
    call    player_create
    mov     rbx, rax
    test    rbx, rbx
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n19e_pcreate]
    call    rt_check_eq
    mov     rdi, rbx
    call    player_get_entity
    mov     rbp, rax
    test    rbp, rbp
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n19e_entity]
    call    rt_check_eq

    # apply forward with yaw 0
    xor     edi, edi
    call    player_control_apply
    C19E    rax, -1, n19e_al_bad

    pxor    xmm0, xmm0
    pxor    xmm1, xmm1
    mov     rdi, rbx
    call    player_set_rotation
    mov     rdi, rbx
    mov     esi, 1
    xor     edx, edx
    xor     ecx, ecx
    call    player_control_apply
    C19E    rax, 1, n19e_al_ok
    mov     rdi, rbp
    call    entity_vx
    movsd   qword ptr [rip + t19e_vx], xmm0
    mov     rdi, rbp
    call    entity_vz
    movsd   qword ptr [rip + t19e_vz], xmm0
    NEAR    c19e_zero, n19e_al_vx
    NEARZ   c19e_walk, n19e_al_vz

    # jump while grounded
    mov     rdi, rbp
    mov     esi, 1
    call    entity_set_on_ground
    mov     rdi, rbx
    mov     esi, 1
    xor     edx, edx
    mov     ecx, 4
    call    player_control_apply
    C19E    rax, 1, n19e_jump_ok
    mov     rdi, qword ptr [rbp + 56]
    mov     rsi, qword ptr [rip + c19e_042]
    lea     rdx, [rip + n19e_jump_vy]
    call    rt_check_eq
    mov     rdi, rbp
    call    entity_is_on_ground
    C19E    rax, 0, n19e_jump_g

    # jump again while airborne: vy stays 0.42, still airborne
    mov     rdi, rbx
    mov     esi, 1
    xor     edx, edx
    mov     ecx, 4
    call    player_control_apply
    C19E    rax, 1, n19e_jump_ok
    mov     rdi, qword ptr [rbp + 56]
    mov     rsi, qword ptr [rip + c19e_042]
    lea     rdx, [rip + n19e_air_vy]
    call    rt_check_eq
    mov     rdi, rbp
    call    entity_is_on_ground
    C19E    rax, 0, n19e_air_g

    # direct jump helper: airborne -> 0, grounded -> 1
    mov     rdi, rbx
    call    player_control_jump
    C19E    rax, 0, n19e_j_fn0
    mov     rdi, rbp
    mov     esi, 1
    call    entity_set_on_ground
    mov     rdi, rbx
    call    player_control_jump
    C19E    rax, 1, n19e_j_fn1
    mov     rdi, qword ptr [rbp + 56]
    mov     rsi, qword ptr [rip + c19e_042]
    lea     rdx, [rip + n19e_j_fnvy]
    call    rt_check_eq
    mov     rdi, rbp
    call    entity_is_on_ground
    C19E    rax, 0, n19e_j_fng
    xor     edi, edi
    call    player_control_jump
    C19E    rax, -1, n19e_j_bad

    # stop keeps vertical velocity and zeroes horizontal
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    player_control_stop
    C19E    rax, 1, n19e_s_ok
    mov     rdi, rbp
    call    entity_vx
    movsd   qword ptr [rip + t19e_vx], xmm0
    mov     rdi, rbp
    call    entity_vz
    movsd   qword ptr [rip + t19e_vz], xmm0
    NEAR    c19e_zero, n19e_s_vx
    NEARZ   c19e_zero, n19e_s_vz
    mov     rdi, qword ptr [rbp + 56]
    mov     rsi, qword ptr [rip + c19e_042]
    lea     rdx, [rip + n19e_s_vy]
    call    rt_check_eq
    xor     edi, edi
    call    player_control_stop
    C19E    rax, -1, n19e_s_bad

    # rotate to yaw 90 and apply forward
    movsd   xmm0, qword ptr [rip + c19e_yaw90]
    pxor    xmm1, xmm1
    mov     rdi, rbx
    call    player_set_rotation
    mov     rdi, rbx
    call    player_get_yaw
    subsd   xmm0, qword ptr [rip + c19e_yaw90]
    andpd   xmm0, xmmword ptr [rip + t19e_abs]
    ucomisd xmm0, qword ptr [rip + t19e_eps]
    setb    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n19e_yaw_set]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    xor     edx, edx
    xor     ecx, ecx
    call    player_control_apply
    C19E    rax, 1, n19e_al_ok
    mov     rdi, rbp
    call    entity_vx
    movsd   qword ptr [rip + t19e_vx], xmm0
    mov     rdi, rbp
    call    entity_vz
    movsd   qword ptr [rip + t19e_vz], xmm0
    NEAR    c19e_nwalk, n19e_yawx
    NEARZ   c19e_zero, n19e_yawz

    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
