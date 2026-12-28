.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 20 - Perspective camera (row-major double matrices)
#
# Convention: yaw=0 looks toward +Z, yaw=90 looks toward -X (same as
# player_control). Positive pitch looks down (Minecraft convention).
# Basis:
#   forward = (-sin(yaw)*cos(pitch), -sin(pitch), cos(yaw)*cos(pitch))
#   right   = (-cos(yaw), 0, -sin(yaw))
#   up      = cross(right, forward)
#
# Camera layout (544 bytes):
#   +0   double x, +8 y, +16 z
#   +24  double yawDeg, +32 pitchDeg
#   +40  double fovRad, +48 aspect, +56 near, +64 far
#   +80  double view[16]        row-major 128 B
#   +208 double proj[16]
#   +336 double viewProj[16]
#   +464 double forward[3]
#   +488 double right[3]
#   +512 double up[3]
#
# API:
#   camera_create(xmm0=aspect) -> rax Camera* or 0
#   camera_init(rdi=cam, xmm0=aspect) -> eax 1/0
#   camera_set_position(rdi=cam, xmm0=x,xmm1=y,xmm2=z) -> eax 1/0
#   camera_set_rotation(rdi=cam, xmm0=yawDeg,xmm1=pitchDeg) -> eax 1/0
#   camera_set_projection(rdi=cam, xmm0=fovRad,xmm1=aspect,
#                         xmm2=near,xmm3=far) -> eax 1/0
#   camera_update(rdi=cam) -> eax 1/0
#   camera_turn(rdi=cam, xmm0=dyaw,xmm1=dpitch) -> eax 1/0 (updates)
#   camera_move_local(rdi=cam, xmm0=forward,xmm1=right,xmm2=up) -> eax 1/0
#   camera_get_forward/right/up(rdi=cam, rsi=out3) -> eax 1/0
#   camera_project_point(rdi=cam, xmm0=x,xmm1=y,xmm2=z, rsi=out4)
#       -> eax 1 if w > 0 else 0  (clip coordinates written regardless)
#
# Init defaults: position 0,0,0; yaw=0; pitch=0; fov=70 deg; near=0.05;
# far=256.0; aspect from argument (must be > 0).
# ---------------------------------------------------------------------------

.equ CAM_X, 0
.equ CAM_Y, 8
.equ CAM_Z, 16
.equ CAM_YAW, 24
.equ CAM_PITCH, 32
.equ CAM_FOV, 40
.equ CAM_ASPECT, 48
.equ CAM_NEAR, 56
.equ CAM_FAR, 64
.equ CAM_VIEW, 80
.equ CAM_PROJ, 208
.equ CAM_VP, 336
.equ CAM_FWD, 464
.equ CAM_RIGHT, 488
.equ CAM_UP, 512
.equ CAM_SIZE, 544

.section .rodata
.align 8
cam_deg2rad:  .double 0.017453292519943295
cam_zero:     .double 0.0
cam_one:      .double 1.0
cam_negone:   .double -1.0
cam_fov70:    .double 1.2217304763960306   # 70 degrees in radians
cam_near:     .double 0.05
cam_far:      .double 256.0
cam_pitchlim: .double 89.0
cam_negplim:  .double -89.0
cam_w_eps:    .double 0.000001

.section .text

.type cam_sin_d, @function
cam_sin_d:
    sub     rsp, 8
    call    mth_sin
    cvtss2sd xmm0, xmm0
    add     rsp, 8
    ret

.type cam_cos_d, @function
cam_cos_d:
    sub     rsp, 8
    call    mth_cos
    cvtss2xd_dummy:
    cvtss2sd xmm0, xmm0
    add     rsp, 8
    ret

# ---------------------------------------------------------------------------
.global camera_init
.type camera_init, @function
camera_init:
    test    rdi, rdi
    jz      .Lcam_i_fail
    ucomisd xmm0, qword ptr [rip + cam_zero]
    jbe     .Lcam_i_fail
    push    rbx
    sub     rsp, 16
    mov     rbx, rdi
    movsd   qword ptr [rsp], xmm0        # aspect
    # zero whole 544 bytes: 68 qwords
    xor     eax, eax
    mov     ecx, 68
.Lcam_i_zero:
    mov     qword ptr [rbx + rax*8], 0
    inc     eax
    cmp     eax, ecx
    jb      .Lcam_i_zero
    movsd   xmm0, qword ptr [rsp]
    movsd   qword ptr [rbx + CAM_ASPECT], xmm0
    movsd   xmm0, qword ptr [rip + cam_fov70]
    movsd   qword ptr [rbx + CAM_FOV], xmm0
    movsd   xmm0, qword ptr [rip + cam_near]
    movsd   qword ptr [rbx + CAM_NEAR], xmm0
    movsd   xmm0, qword ptr [rip + cam_far]
    movsd   qword ptr [rbx + CAM_FAR], xmm0
    mov     rdi, rbx
    call    camera_update
    mov     eax, 1
    add     rsp, 16
    pop     rbx
    ret
.Lcam_i_fail:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
.global camera_create
.type camera_create, @function
camera_create:
    sub     rsp, 24
    movsd   qword ptr [rsp], xmm0
    mov     edi, CAM_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lcam_c_fail
    mov     rdi, rax
    movsd   xmm0, qword ptr [rsp]
    push    rax
    sub     rsp, 8
    call    camera_init
    add     rsp, 8
    pop     rdx
    test    eax, eax
    jz      .Lcam_c_fail
    mov     rax, rdx
    add     rsp, 24
    ret
.Lcam_c_fail:
    xor     eax, eax
    add     rsp, 24
    ret

# ---------------------------------------------------------------------------
.global camera_set_position
.type camera_set_position, @function
camera_set_position:
    test    rdi, rdi
    jz      .Lcam_sp_fail
    movsd   qword ptr [rdi + CAM_X], xmm0
    movsd   qword ptr [rdi + CAM_Y], xmm1
    movsd   qword ptr [rdi + CAM_Z], xmm2
    sub     rsp, 8
    call    camera_update
    add     rsp, 8
    ret
.Lcam_sp_fail:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
.global camera_set_rotation
.type camera_set_rotation, @function
camera_set_rotation:
    test    rdi, rdi
    jz      .Lcam_sr_fail
    ucomisd xmm1, qword ptr [rip + cam_pitchlim]
    jbe     .Lcam_sr_lo
    movsd   xmm1, qword ptr [rip + cam_pitchlim]
.Lcam_sr_lo:
    ucomisd xmm1, qword ptr [rip + cam_negplim]
    jae     .Lcam_sr_ok
    movsd   xmm1, qword ptr [rip + cam_negplim]
.Lcam_sr_ok:
    movsd   qword ptr [rdi + CAM_YAW], xmm0
    movsd   qword ptr [rdi + CAM_PITCH], xmm1
    sub     rsp, 8
    call    camera_update
    add     rsp, 8
    ret
.Lcam_sr_fail:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
.global camera_set_projection
.type camera_set_projection, @function
camera_set_projection:
    test    rdi, rdi
    jz      .Lcam_spj_fail
    ucomisd xmm0, qword ptr [rip + cam_zero]
    jbe     .Lcam_spj_fail
    ucomisd xmm1, qword ptr [rip + cam_zero]
    jbe     .Lcam_spj_fail
    ucomisd xmm2, qword ptr [rip + cam_zero]
    jbe     .Lcam_spj_fail
    ucomisd xmm3, xmm2
    jbe     .Lcam_spj_fail
    movsd   qword ptr [rdi + CAM_FOV], xmm0
    movsd   qword ptr [rdi + CAM_ASPECT], xmm1
    movsd   qword ptr [rdi + CAM_NEAR], xmm2
    movsd   qword ptr [rdi + CAM_FAR], xmm3
    sub     rsp, 8
    call    camera_update
    add     rsp, 8
    ret
.Lcam_spj_fail:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# camera_update(cam)
# ---------------------------------------------------------------------------
.global camera_update
.type camera_update, @function
camera_update:
    test    rdi, rdi
    jz      .Lcam_u_fail
    push    rbx
    sub     rsp, 64
    mov     rbx, rdi
    # yaw rad
    movsd   xmm0, qword ptr [rbx + CAM_YAW]
    mulsd   xmm0, qword ptr [rip + cam_deg2rad]
    movsd   qword ptr [rsp], xmm0
    call    cam_sin_d
    movsd   qword ptr [rsp + 16], xmm0   # sy
    movsd   xmm0, qword ptr [rsp]
    call    cam_cos_d
    movsd   qword ptr [rsp + 24], xmm0   # cy
    # pitch rad
    movsd   xmm0, qword ptr [rbx + CAM_PITCH]
    mulsd   xmm0, qword ptr [rip + cam_deg2rad]
    movsd   qword ptr [rsp + 8], xmm0
    call    cam_sin_d
    movsd   qword ptr [rsp + 32], xmm0   # sp
    movsd   xmm0, qword ptr [rsp + 8]
    call    cam_cos_d
    movsd   qword ptr [rsp + 40], xmm0   # cp
    # forward = (-sy*cp, -sp, cy*cp)
    movsd   xmm1, qword ptr [rsp + 16]
    mulsd   xmm1, xmm0                   # sy*cp
    xorpd   xmm2, xmm2
    subsd   xmm2, xmm1
    movsd   qword ptr [rbx + CAM_FWD], xmm2
    movsd   xmm1, qword ptr [rsp + 32]
    xorpd   xmm2, xmm2
    subsd   xmm2, xmm1
    movsd   qword ptr [rbx + CAM_FWD + 8], xmm2
    movsd   xmm1, qword ptr [rsp + 24]
    mulsd   xmm1, xmm0
    movsd   qword ptr [rbx + CAM_FWD + 16], xmm1
    # right = (-cy, 0, -sy)
    movsd   xmm1, qword ptr [rsp + 24]
    xorpd   xmm2, xmm2
    subsd   xmm2, xmm1
    movsd   qword ptr [rbx + CAM_RIGHT], xmm2
    mov     rax, 0
    mov     qword ptr [rbx + CAM_RIGHT + 8], rax
    movsd   xmm1, qword ptr [rsp + 16]
    xorpd   xmm2, xmm2
    subsd   xmm2, xmm1
    movsd   qword ptr [rbx + CAM_RIGHT + 16], xmm2
    # up = cross(right, forward)
    # ux = ry*fz - rz*fy
    movsd   xmm0, qword ptr [rbx + CAM_RIGHT + 8]
    mulsd   xmm0, qword ptr [rbx + CAM_FWD + 16]
    movsd   xmm1, qword ptr [rbx + CAM_RIGHT + 16]
    mulsd   xmm1, qword ptr [rbx + CAM_FWD + 8]
    subsd   xmm0, xmm1
    movsd   qword ptr [rbx + CAM_UP], xmm0
    # uy = rz*fx - rx*fz
    movsd   xmm0, qword ptr [rbx + CAM_RIGHT + 16]
    mulsd   xmm0, qword ptr [rbx + CAM_FWD]
    movsd   xmm1, qword ptr [rbx + CAM_RIGHT]
    mulsd   xmm1, qword ptr [rbx + CAM_FWD + 16]
    subsd   xmm0, xmm1
    movsd   qword ptr [rbx + CAM_UP + 8], xmm0
    # uz = rx*fy - ry*fx
    movsd   xmm0, qword ptr [rbx + CAM_RIGHT]
    mulsd   xmm0, qword ptr [rbx + CAM_FWD + 8]
    movsd   xmm1, qword ptr [rbx + CAM_RIGHT + 8]
    mulsd   xmm1, qword ptr [rbx + CAM_FWD]
    subsd   xmm0, xmm1
    movsd   qword ptr [rbx + CAM_UP + 16], xmm0
    # view = identity then fill rows
    lea     rdi, [rbx + CAM_VIEW]
    call    mat4_identity
    # row0 = right, -dot(right,pos)
    movsd   xmm0, qword ptr [rbx + CAM_RIGHT]
    movsd   qword ptr [rbx + CAM_VIEW], xmm0
    movsd   xmm0, qword ptr [rbx + CAM_RIGHT + 8]
    movsd   qword ptr [rbx + CAM_VIEW + 8], xmm0
    movsd   xmm0, qword ptr [rbx + CAM_RIGHT + 16]
    movsd   qword ptr [rbx + CAM_VIEW + 16], xmm0
    # dot right pos
    call    cam_dot_right_pos
    xorpd   xmm1, xmm1
    subsd   xmm1, xmm0
    movsd   qword ptr [rbx + CAM_VIEW + 24], xmm1
    # row1 = up
    movsd   xmm0, qword ptr [rbx + CAM_UP]
    movsd   qword ptr [rbx + CAM_VIEW + 32], xmm0
    movsd   xmm0, qword ptr [rbx + CAM_UP + 8]
    movsd   qword ptr [rbx + CAM_VIEW + 40], xmm0
    movsd   xmm0, qword ptr [rbx + CAM_UP + 16]
    movsd   qword ptr [rbx + CAM_VIEW + 48], xmm0
    call    cam_dot_up_pos
    xorpd   xmm1, xmm1
    subsd   xmm1, xmm0
    movsd   qword ptr [rbx + CAM_VIEW + 56], xmm1
    # row2 = -forward
    movsd   xmm0, qword ptr [rbx + CAM_FWD]
    xorpd   xmm1, xmm1
    subsd   xmm1, xmm0
    movsd   qword ptr [rbx + CAM_VIEW + 64], xmm1
    movsd   xmm0, qword ptr [rbx + CAM_FWD + 8]
    xorpd   xmm1, xmm1
    subsd   xmm1, xmm0
    movsd   qword ptr [rbx + CAM_VIEW + 72], xmm1
    movsd   xmm0, qword ptr [rbx + CAM_FWD + 16]
    xorpd   xmm1, xmm1
    subsd   xmm1, xmm0
    movsd   qword ptr [rbx + CAM_VIEW + 80], xmm1
    call    cam_dot_fwd_pos
    movsd   qword ptr [rbx + CAM_VIEW + 88], xmm0
    # projection
    lea     rdi, [rbx + CAM_PROJ]
    movsd   xmm0, qword ptr [rbx + CAM_FOV]
    movsd   xmm1, qword ptr [rbx + CAM_ASPECT]
    movsd   xmm2, qword ptr [rbx + CAM_NEAR]
    movsd   xmm3, qword ptr [rbx + CAM_FAR]
    call    mat4_perspective
    # viewProj = proj * view
    lea     rdi, [rbx + CAM_VP]
    lea     rsi, [rbx + CAM_PROJ]
    lea     rdx, [rbx + CAM_VIEW]
    call    mat4_mul
    mov     eax, 1
    add     rsp, 64
    pop     rbx
    ret
.Lcam_u_fail:
    xor     eax, eax
    ret

# local dot helpers: use rbx=cam, return xmm0
.type cam_dot_right_pos, @function
cam_dot_right_pos:
    movsd   xmm0, qword ptr [rbx + CAM_RIGHT]
    mulsd   xmm0, qword ptr [rbx + CAM_X]
    movsd   xmm1, qword ptr [rbx + CAM_RIGHT + 8]
    mulsd   xmm1, qword ptr [rbx + CAM_Y]
    addsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rbx + CAM_RIGHT + 16]
    mulsd   xmm1, qword ptr [rbx + CAM_Z]
    addsd   xmm0, xmm1
    ret

.type cam_dot_up_pos, @function
cam_dot_up_pos:
    movsd   xmm0, qword ptr [rbx + CAM_UP]
    mulsd   xmm0, qword ptr [rbx + CAM_X]
    movsd   xmm1, qword ptr [rbx + CAM_UP + 8]
    mulsd   xmm1, qword ptr [rbx + CAM_Y]
    addsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rbx + CAM_UP + 16]
    mulsd   xmm1, qword ptr [rbx + CAM_Z]
    addsd   xmm0, xmm1
    ret

.type cam_dot_fwd_pos, @function
cam_dot_fwd_pos:
    movsd   xmm0, qword ptr [rbx + CAM_FWD]
    mulsd   xmm0, qword ptr [rbx + CAM_X]
    movsd   xmm1, qword ptr [rbx + CAM_FWD + 8]
    mulsd   xmm1, qword ptr [rbx + CAM_Y]
    addsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rbx + CAM_FWD + 16]
    mulsd   xmm1, qword ptr [rbx + CAM_Z]
    addsd   xmm0, xmm1
    ret

# ---------------------------------------------------------------------------
.global camera_turn
.type camera_turn, @function
camera_turn:
    test    rdi, rdi
    jz      .Lcam_t_fail
    addsd   xmm0, qword ptr [rdi + CAM_YAW]
    addsd   xmm1, qword ptr [rdi + CAM_PITCH]
    sub     rsp, 8
    call    camera_set_rotation
    add     rsp, 8
    ret
.Lcam_t_fail:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# camera_move_local(cam, forward, right, up)
# ---------------------------------------------------------------------------
.global camera_move_local
.type camera_move_local, @function
camera_move_local:
    test    rdi, rdi
    jz      .Lcam_ml_fail
    push    rbx
    sub     rsp, 48
    mov     rbx, rdi
    movsd   qword ptr [rsp], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rsp + 16], xmm2
    # delta = fwd*forward + right*right + up*up
    movsd   xmm0, qword ptr [rbx + CAM_FWD]
    mulsd   xmm0, qword ptr [rsp]
    movsd   xmm1, qword ptr [rbx + CAM_RIGHT]
    mulsd   xmm1, qword ptr [rsp + 8]
    addsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rbx + CAM_UP]
    mulsd   xmm1, qword ptr [rsp + 16]
    addsd   xmm0, xmm1
    addsd   xmm0, qword ptr [rbx + CAM_X]
    movsd   qword ptr [rsp + 24], xmm0
    movsd   xmm0, qword ptr [rbx + CAM_FWD + 8]
    mulsd   xmm0, qword ptr [rsp]
    movsd   xmm1, qword ptr [rbx + CAM_RIGHT + 8]
    mulsd   xmm1, qword ptr [rsp + 8]
    addsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rbx + CAM_UP + 8]
    mulsd   xmm1, qword ptr [rsp + 16]
    addsd   xmm0, xmm1
    addsd   xmm0, qword ptr [rbx + CAM_Y]
    movsd   qword ptr [rsp + 32], xmm0
    movsd   xmm0, qword ptr [rbx + CAM_FWD + 16]
    mulsd   xmm0, qword ptr [rsp]
    movsd   xmm1, qword ptr [rbx + CAM_RIGHT + 16]
    mulsd   xmm1, qword ptr [rsp + 8]
    addsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rbx + CAM_UP + 16]
    mulsd   xmm1, qword ptr [rsp + 16]
    addsd   xmm0, xmm1
    addsd   xmm0, qword ptr [rbx + CAM_Z]
    movsd   qword ptr [rsp + 40], xmm0
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rsp + 24]
    movsd   xmm1, qword ptr [rsp + 32]
    movsd   xmm2, qword ptr [rsp + 40]
    call    camera_set_position
    add     rsp, 48
    pop     rbx
    ret
.Lcam_ml_fail:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# camera_get_forward/right/up(cam, out3)
# ---------------------------------------------------------------------------
.global camera_get_forward
.type camera_get_forward, @function
camera_get_forward:
    lea     rax, [rdi + CAM_FWD]
    jmp     cam_copy3
.global camera_get_right
.type camera_get_right, @function
camera_get_right:
    lea     rax, [rdi + CAM_RIGHT]
    jmp     cam_copy3
.global camera_get_up
.type camera_get_up, @function
camera_get_up:
    lea     rax, [rdi + CAM_UP]
    jmp     cam_copy3
.type cam_copy3, @function
cam_copy3:
    test    rdi, rdi
    jz      .Lcam_c3_fail
    test    rsi, rsi
    jz      .Lcam_c3_fail
    mov     rdx, qword ptr [rax]
    mov     qword ptr [rsi], rdx
    mov     rdx, qword ptr [rax + 8]
    mov     qword ptr [rsi + 8], rdx
    mov     rdx, qword ptr [rax + 16]
    mov     qword ptr [rsi + 16], rdx
    mov     eax, 1
    ret
.Lcam_c3_fail:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# camera_project_point(cam, x,y,z, out4) -> eax 1 if w > eps else 0
# ---------------------------------------------------------------------------
.global camera_project_point
.type camera_project_point, @function
camera_project_point:
    test    rdi, rdi
    jz      .Lcam_pp_fail
    test    rsi, rsi
    jz      .Lcam_pp_fail
    push    rbx
    sub     rsp, 32
    mov     rbx, rsi
    movsd   qword ptr [rsp], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rsp + 16], xmm2
    lea     rsi, [rsp]
    lea     rdi, [rdi + CAM_VP]
    mov     rdx, rbx
    call    mat4_transform_point
    movsd   xmm0, qword ptr [rbx + 24]
    xor     eax, eax
    ucomisd xmm0, qword ptr [rip + cam_w_eps]
    seta    al
    add     rsp, 32
    pop     rbx
    ret
.Lcam_pp_fail:
    xor     eax, eax
    ret

.section .note.GNU-stack,"",@progbits
