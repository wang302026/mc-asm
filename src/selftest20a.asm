.intel_syntax noprefix

.section .bss
.align 16
t20a_a: .skip 128
t20a_b: .skip 128
t20a_c: .skip 128
t20a_in3: .skip 32
t20a_out4: .skip 32
t20a_out3: .skip 24
t20a_eye: .skip 24
t20a_tgt: .skip 24
t20a_up: .skip 24
t20a_cam: .skip 544

.section .rodata
.align 16
t20a_abs:
    .quad 0x7fffffffffffffff
    .quad 0x7fffffffffffffff
.align 8
t20a_eps:     .double 0.001
t20a_one:     .double 1.0
t20a_two:     .double 2.0
t20a_three:   .double 3.0
t20a_four:    .double 4.0
t20a_five:    .double 5.0
t20a_seven:   .double 7.0
t20a_zero:    .double 0.0
t20a_negone:  .double -1.0
t20a_neg5:    .double -5.0
t20a_pi2:     .double 1.5707963267948966
t20a_alpha:   .double -1.02
t20a_beta:    .double -2.02
t20a_aspect:  .double 1.5
t20a_angle89: .double 0.9998476951563913   # cos(0.5 deg approx) not used maybe
t20a_45:      .double 45.0
t20a_120:     .double 120.0
t20a_89:      .double 89.0
t20a_sin89:   .double 0.9998476951563913
t20a_cos89:   .double 0.01745240643728351
t20a_0_5:     .double 0.5

n20a_ident0:  .asciz "mat4.identity.m0"
n20a_ident5:  .asciz "mat4.identity.m5"
n20a_ident10: .asciz "mat4.identity.m10"
n20a_ident15: .asciz "mat4.identity.m15"
n20a_ident1:  .asciz "mat4.identity.m1.zero"
n20a_trans3:  .asciz "mat4.translate.m3"
n20a_trans7:  .asciz "mat4.translate.m7"
n20a_trans11: .asciz "mat4.translate.m11"
n20a_trans0:  .asciz "mat4.translate.m0"
n20a_scale0:  .asciz "mat4.scale.m0"
n20a_scale5:  .asciz "mat4.scale.m5"
n20a_scale10: .asciz "mat4.scale.m10"
n20a_mul0:    .asciz "mat4.mul.m0"
n20a_mul5:    .asciz "mat4.mul.m5"
n20a_mul10:   .asciz "mat4.mul.m10"
n20a_mul3:    .asciz "mat4.mul.m3"
n20a_mul7:    .asciz "mat4.mul.m7"
n20a_mul11:   .asciz "mat4.mul.m11"
n20a_tp_x:    .asciz "mat4.transform.point.x"
n20a_tp_y:    .asciz "mat4.transform.point.y"
n20a_tp_z:    .asciz "mat4.transform.point.z"
n20a_tp_w:    .asciz "mat4.transform.point.w"
n20a_td_x:    .asciz "mat4.transform.dir.x"
n20a_td_y:    .asciz "mat4.transform.dir.y"
n20a_td_z:    .asciz "mat4.transform.dir.z"
n20a_transp:  .asciz "mat4.transpose.offdiag"
n20a_rotz0:   .asciz "mat4.rotate_z.pi2.cos"
n20a_rotz1:   .asciz "mat4.rotate_z.pi2.sin"
n20a_rotz2:   .asciz "mat4.rotate_z.pi2.neg.sin"
n20a_persp0:  .asciz "mat4.perspective.m0"
n20a_persp5:  .asciz "mat4.perspective.m5"
n20a_persp10: .asciz "mat4.perspective.m10"
n20a_persp11: .asciz "mat4.perspective.m11"
n20a_persp14: .asciz "mat4.perspective.m14"
n20a_persp15: .asciz "mat4.perspective.m15"
n20a_la_z:    .asciz "mat4.look_at.target.z"
n20a_la_w:    .asciz "mat4.look_at.target.w"
n20a_la_x:    .asciz "mat4.look_at.target.x"
n20a_cam_create: .asciz "camera.init.ok"
n20a_cam_fwd_z:  .asciz "camera.yaw0.forward.z"
n20a_cam_fwd_x:  .asciz "camera.yaw0.forward.x"
n20a_cam_rgt_x:  .asciz "camera.yaw0.right.x"
n20a_cam_up_y:   .asciz "camera.yaw0.up.y"
n20a_cam_proj_ret: .asciz "camera.project.returns.1"
n20a_cam_proj_w:   .asciz "camera.project.w.5"
n20a_cam_proj_x:   .asciz "camera.project.x.zero"
n20a_cam_proj_y:   .asciz "camera.project.y.zero"
n20a_cam_yaw90_fx: .asciz "camera.yaw90.forward.x"
n20a_cam_yaw90_fz: .asciz "camera.yaw90.forward.z"
n20a_cam_yaw90_rx: .asciz "camera.yaw90.right.z"
n20a_cam_pitch_clamp: .asciz "camera.pitch.clamped.89"
n20a_cam_pitch_fy: .asciz "camera.pitch89.forward.y"
n20a_cam_pitch_fz: .asciz "camera.pitch89.forward.z"
n20a_cam_move_x: .asciz "camera.move.local.x.zero"
n20a_cam_move_z: .asciz "camera.move.local.z.2"
n20a_cam_turn_yaw: .asciz "camera.turn.yaw"
n20a_cam_far1:  .asciz "camera.far.plane.project.w.5"
n20a_null:      .asciz "camera.null.safe"

.section .text

.macro C20A reg, val, lbl
    mov     rdi, \reg
    mov     rsi, \val
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.type t20a_le, @function
t20a_le:
    # rdi = diff double bits, rsi = eps double bits, rdx = name
    movq    xmm0, rdi
    movq    xmm1, rsi
    ucomisd xmm0, xmm1
    setbe   al
    movzx   edi, al
    mov     esi, 1
    call    rt_check_eq
    ret

.macro NEARDBL xmmreg, constlbl, lbl
    movapd  xmm1, \xmmreg
    subsd   xmm1, qword ptr [rip + \constlbl]
    andpd   xmm1, xmmword ptr [rip + t20a_abs]
    movq    rdi, xmm1
    mov     rsi, qword ptr [rip + t20a_eps]
    lea     rdx, [rip + \lbl]
    call    t20a_le
.endm

.macro NEARMEM base, off, constlbl, lbl
    movsd   xmm0, qword ptr [rip + \base + \off]
    NEARDBL xmm0, \constlbl, \lbl
.endm

.macro CFG artoff, constlbl, lbl
    movsd   xmm0, qword ptr [rbx + \artoff]
    NEARDBL xmm0, \constlbl, \lbl
.endm

.global selftest20a_main
.type selftest20a_main, @function
selftest20a_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24

    # identity
    lea     rdi, [rip + t20a_a]
    call    mat4_identity
    NEARMEM t20a_a, 0, t20a_one, n20a_ident0
    NEARMEM t20a_a, 40, t20a_one, n20a_ident5
    NEARMEM t20a_a, 80, t20a_one, n20a_ident10
    NEARMEM t20a_a, 120, t20a_one, n20a_ident15
    NEARMEM t20a_a, 8, t20a_zero, n20a_ident1

    # translate A(1,2,3)
    lea     rdi, [rip + t20a_a]
    movsd   xmm0, qword ptr [rip + t20a_one]
    movsd   xmm1, qword ptr [rip + t20a_two]
    movsd   xmm2, qword ptr [rip + t20a_three]
    call    mat4_translate
    NEARMEM t20a_a, 24, t20a_one, n20a_trans3
    NEARMEM t20a_a, 56, t20a_two, n20a_trans7
    NEARMEM t20a_a, 88, t20a_three, n20a_trans11
    NEARMEM t20a_a, 0, t20a_one, n20a_trans0

    # scale B(2,3,4)
    lea     rdi, [rip + t20a_b]
    movsd   xmm0, qword ptr [rip + t20a_two]
    movsd   xmm1, qword ptr [rip + t20a_three]
    movsd   xmm2, qword ptr [rip + t20a_four]
    call    mat4_scale
    NEARMEM t20a_b, 0, t20a_two, n20a_scale0
    NEARMEM t20a_b, 40, t20a_three, n20a_scale5
    NEARMEM t20a_b, 80, t20a_four, n20a_scale10

    # C = A * B
    lea     rdi, [rip + t20a_c]
    lea     rsi, [rip + t20a_a]
    lea     rdx, [rip + t20a_b]
    call    mat4_mul
    NEARMEM t20a_c, 0, t20a_two, n20a_mul0
    NEARMEM t20a_c, 40, t20a_three, n20a_mul5
    NEARMEM t20a_c, 80, t20a_four, n20a_mul10
    NEARMEM t20a_c, 24, t20a_one, n20a_mul3
    NEARMEM t20a_c, 56, t20a_two, n20a_mul7
    NEARMEM t20a_c, 88, t20a_three, n20a_mul11

    # point (1,1,1) -> (3,4,7,1)
    mov     rax, qword ptr [rip + t20a_one]
    mov     qword ptr [rip + t20a_in3], rax
    mov     qword ptr [rip + t20a_in3 + 8], rax
    mov     qword ptr [rip + t20a_in3 + 16], rax
    lea     rdi, [rip + t20a_c]
    lea     rsi, [rip + t20a_in3]
    lea     rdx, [rip + t20a_out4]
    call    mat4_transform_point
    NEARMEM t20a_out4, 0, t20a_three, n20a_tp_x
    NEARMEM t20a_out4, 8, t20a_five, n20a_tp_y
    NEARMEM t20a_out4, 16, t20a_seven, n20a_tp_z
    NEARMEM t20a_out4, 24, t20a_one, n20a_tp_w

    # direction (0,0,1) through scale B -> (0,0,4)
    mov     qword ptr [rip + t20a_in3], 0
    mov     qword ptr [rip + t20a_in3 + 8], 0
    mov     rax, qword ptr [rip + t20a_one]
    mov     qword ptr [rip + t20a_in3 + 16], rax
    lea     rdi, [rip + t20a_b]
    lea     rsi, [rip + t20a_in3]
    lea     rdx, [rip + t20a_out3]
    call    mat4_transform_dir
    NEARMEM t20a_out3, 0, t20a_zero, n20a_td_x
    NEARMEM t20a_out3, 8, t20a_zero, n20a_td_y
    NEARMEM t20a_out3, 16, t20a_four, n20a_td_z

    # transpose A: m[1]=0, m[4]=0, m[3]=1 -> transposed m[12]=1, m[7]=2
    lea     rdi, [rip + t20a_c]
    lea     rsi, [rip + t20a_a]
    call    mat4_transpose
    NEARMEM t20a_c, 96, t20a_one, n20a_transp
    NEARMEM t20a_c, 104, t20a_two, n20a_transp

    # rotate_z(pi/2)
    lea     rdi, [rip + t20a_a]
    movsd   xmm0, qword ptr [rip + t20a_pi2]
    call    mat4_rotate_z
    NEARMEM t20a_a, 0, t20a_zero, n20a_rotz0
    NEARMEM t20a_a, 8, t20a_negone, n20a_rotz1
    NEARMEM t20a_a, 32, t20a_one, n20a_rotz2

    # perspective 90deg, aspect 2, near 1, far 101
    lea     rdi, [rip + t20a_a]
    movsd   xmm0, qword ptr [rip + t20a_pi2]
    movsd   xmm1, qword ptr [rip + t20a_two]
    movsd   xmm2, qword ptr [rip + t20a_one]
    movsd   xmm3, qword ptr [rip + t20a_alpha]   # temp far placeholder
    movsd   xmm3, qword ptr [rip + t20a_far101]
    call    mat4_perspective
    NEARMEM t20a_a, 0, t20a_0_5, n20a_persp0
    NEARMEM t20a_a, 40, t20a_one, n20a_persp5
    NEARMEM t20a_a, 80, t20a_alpha, n20a_persp10
    NEARMEM t20a_a, 88, t20a_beta, n20a_persp11
    NEARMEM t20a_a, 112, t20a_negone, n20a_persp14
    NEARMEM t20a_a, 120, t20a_zero, n20a_persp15

    # look_at eye(0,0,-5), target(0,0,0), up(0,1,0)
    mov     qword ptr [rip + t20a_eye], 0
    mov     qword ptr [rip + t20a_eye + 8], 0
    mov     rax, qword ptr [rip + t20a_neg5]
    mov     qword ptr [rip + t20a_eye + 16], rax
    mov     qword ptr [rip + t20a_tgt], 0
    mov     qword ptr [rip + t20a_tgt + 8], 0
    mov     qword ptr [rip + t20a_tgt + 16], 0
    mov     qword ptr [rip + t20a_up], 0
    mov     rax, qword ptr [rip + t20a_one]
    mov     qword ptr [rip + t20a_up + 8], rax
    mov     qword ptr [rip + t20a_up + 16], 0
    lea     rdi, [rip + t20a_a]
    lea     rsi, [rip + t20a_eye]
    lea     rdx, [rip + t20a_tgt]
    lea     rcx, [rip + t20a_up]
    call    mat4_look_at
    mov     qword ptr [rip + t20a_in3], 0
    mov     qword ptr [rip + t20a_in3 + 8], 0
    mov     qword ptr [rip + t20a_in3 + 16], 0
    lea     rdi, [rip + t20a_a]
    lea     rsi, [rip + t20a_in3]
    lea     rdx, [rip + t20a_out4]
    call    mat4_transform_point
    NEARMEM t20a_out4, 0, t20a_zero, n20a_la_x
    NEARMEM t20a_out4, 16, t20a_neg5, n20a_la_z
    NEARMEM t20a_out4, 24, t20a_one, n20a_la_w

    # camera init
    lea     rdi, [rip + t20a_cam]
    movsd   xmm0, qword ptr [rip + t20a_aspect]
    call    camera_init
    C20A    rax, 1, n20a_cam_create
    lea     rbx, [rip + t20a_cam]
    CFG     464, t20a_zero, n20a_cam_fwd_x
    CFG     472, t20a_zero, n20a_cam_fwd_x
    CFG     480, t20a_one, n20a_cam_fwd_z
    CFG     488, t20a_negone, n20a_cam_rgt_x
    CFG     520, t20a_one, n20a_cam_up_y

    # project point (0,0,5)
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rip + t20a_zero]
    movsd   xmm1, qword ptr [rip + t20a_zero]
    movsd   xmm2, qword ptr [rip + t20a_five]
    lea     rsi, [rip + t20a_out4]
    call    camera_project_point
    C20A    rax, 1, n20a_cam_proj_ret
    NEARMEM t20a_out4, 24, t20a_five, n20a_cam_proj_w
    NEARMEM t20a_out4, 0, t20a_zero, n20a_cam_proj_x
    NEARMEM t20a_out4, 8, t20a_zero, n20a_cam_proj_y

    # yaw 90 -> forward -X, right.z = -1
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rip + t20a_90]
    movsd   xmm1, qword ptr [rip + t20a_zero]
    call    camera_set_rotation
    CFG     464, t20a_negone, n20a_cam_yaw90_fx
    CFG     472, t20a_zero, n20a_cam_yaw90_fx
    CFG     480, t20a_zero, n20a_cam_yaw90_fz
    CFG     504, t20a_negone, n20a_cam_yaw90_rx

    # pitch clamp 120 -> 89
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rip + t20a_zero]
    movsd   xmm1, qword ptr [rip + t20a_120]
    call    camera_set_rotation
    movsd   xmm0, qword ptr [rbx + 32]
    NEARDBL xmm0, t20a_89, n20a_cam_pitch_clamp
    CFG     472, t20a_sinneg89, n20a_cam_pitch_fy
    CFG     480, t20a_cos89, n20a_cam_pitch_fz

    # reset yaw0 pitch0 and move forward 2
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rip + t20a_zero]
    movsd   xmm1, qword ptr [rip + t20a_zero]
    call    camera_set_rotation
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rip + t20a_two]
    movsd   xmm1, qword ptr [rip + t20a_zero]
    movsd   xmm2, qword ptr [rip + t20a_zero]
    call    camera_move_local
    CFG     0, t20a_zero, n20a_cam_move_x
    CFG     16, t20a_two, n20a_cam_move_z

    # turn yaw +45 from 0 -> 45
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rip + t20a_45]
    movsd   xmm1, qword ptr [rip + t20a_zero]
    call    camera_turn
    movsd   xmm0, qword ptr [rbx + 24]
    NEARDBL xmm0, t20a_45, n20a_cam_turn_yaw

    # null safety
    xor     edi, edi
    call    camera_update
    C20A    rax, 0, n20a_null

    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .rodata
.align 8
t20a_far101:    .double 101.0
t20a_90:        .double 90.0
t20a_sinneg89:  .double -0.9998476951563913

.section .note.GNU-stack,"",@progbits
.section .note.GNU-stack,"",@progbits
