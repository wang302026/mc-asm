.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 17 selftests: beacon
# ---------------------------------------------------------------------------

.section .bss
.align 16
s15q_buf:  .skip 64
s15q_buf2: .skip 64

.section .rodata
n_q_cre:    .asciz "beacon.create.nonnull"
n_q_t0:     .asciz "beacon.create.tier0"
n_q_p0:     .asciz "beacon.create.primary0"
n_q_s0:     .asciz "beacon.create.secondary0"
n_q_ea0:    .asciz "beacon.allowed.effect0_0"
n_q_ea10:   .asciz "beacon.allowed.e1_tier0_0"
n_q_ea11:   .asciz "beacon.allowed.e1_tier1_1"
n_q_ea21:   .asciz "beacon.allowed.e2_tier1_1"
n_q_ea31:   .asciz "beacon.allowed.e3_tier1_0"
n_q_ea32:   .asciz "beacon.allowed.e3_tier2_1"
n_q_ea42:   .asciz "beacon.allowed.e4_tier2_1"
n_q_ea52:   .asciz "beacon.allowed.e5_tier2_0"
n_q_ea53:   .asciz "beacon.allowed.e5_tier3_1"
n_q_ea63:   .asciz "beacon.allowed.e6_tier3_0"
n_q_ea64:   .asciz "beacon.allowed.e6_tier4_1"
n_q_ea74:   .asciz "beacon.allowed.e7_tier4_0"
n_q_ea15:   .asciz "beacon.allowed.e1_tier5_0"
n_q_pb0:    .asciz "beacon.pyramid.tier0_0"
n_q_pb1:    .asciz "beacon.pyramid.tier1_9"
n_q_pb2:    .asciz "beacon.pyramid.tier2_34"
n_q_pb3:    .asciz "beacon.pyramid.tier3_83"
n_q_pb4:    .asciz "beacon.pyramid.tier4_164"
n_q_pbneg:  .asciz "beacon.pyramid.tierneg_m1"
n_q_pb5:    .asciz "beacon.pyramid.tier5_m1"
n_q_stn:    .asciz "beacon.set_tier.null0"
n_q_stneg:  .asciz "beacon.set_tier.neg0"
n_q_st5:    .asciz "beacon.set_tier.5_0"
n_q_st1:    .asciz "beacon.set_tier.1_1"
n_q_t1:     .asciz "beacon.set_tier.tier1"
n_q_ptn:    .asciz "beacon.primary.null0"
n_q_pc:     .asciz "beacon.primary.clear_ret1"
n_q_p3t1:   .asciz "beacon.primary.e3_t1_reject0"
n_q_p1t1:   .asciz "beacon.primary.e1_t1_ret1"
n_q_gp1:    .asciz "beacon.primary.get1"
n_q_p7t1:   .asciz "beacon.primary.e7_reject0"
n_q_pnegt1: .asciz "beacon.primary.neg_reject0"
n_q_sec_t1: .asciz "beacon.secondary.e1_t1_reject0"
n_q_st2:    .asciz "beacon.set_tier.tier2_ret1"
n_q_p1keep: .asciz "beacon.primary.kept_after_tier2"
n_q_p3t2:   .asciz "beacon.primary.e3_t2_ret1"
n_q_sec_t2: .asciz "beacon.secondary.e4_t2_reject0"
n_q_st3:    .asciz "beacon.set_tier.tier3_ret1"
n_q_p3keep: .asciz "beacon.primary.kept_after_tier3"
n_q_p5t3:   .asciz "beacon.primary.e5_t3_ret1"
n_q_st2b:   .asciz "beacon.set_tier.tier2_from3_ret1"
n_q_p5clr:  .asciz "beacon.primary.e5_cleared_on_lower_tier"
n_q_st4:    .asciz "beacon.set_tier.tier4_ret1"
n_q_p5t4:   .asciz "beacon.primary.e5_t4_ret1"
n_q_p6t4:   .asciz "beacon.primary.e6_t4_ret1"
n_q_s6t4:   .asciz "beacon.secondary.e6_t4_ret1"
n_q_s5t4:   .asciz "beacon.secondary.e5_t4_ret1"
n_q_gs5:    .asciz "beacon.secondary.get5"
n_q_p6keep: .asciz "beacon.secondary.primary_kept6"
n_q_pclr:   .asciz "beacon.primary.clear_clears_ret1"
n_q_p0b:    .asciz "beacon.primary.after_clear0"
n_q_s0b:    .asciz "beacon.secondary.after_clear0"
n_q_s2np:   .asciz "beacon.secondary.e2_without_primary_reject0"
n_q_p6t4b:  .asciz "beacon.primary.e6_t4_again_ret1"
n_q_sclr:   .asciz "beacon.secondary.clear_ret1"
n_q_sc0:    .asciz "beacon.secondary.cleared0"
n_q_p6keep2:.asciz "beacon.secondary.primary_still6"
n_q_st3b:   .asciz "beacon.set_tier.tier3_from4_ret1"
n_q_p6clr:  .asciz "beacon.primary.e6_cleared_on_tier3"
n_q_st4b:   .asciz "beacon.set_tier.tier4_again_ret1"
n_q_p2:     .asciz "beacon.primary.e2_t4_ret1"
n_q_s3:     .asciz "beacon.secondary.e3_t4_ret1"
n_q_st1b:   .asciz "beacon.set_tier.tier1_from4_ret1"
n_q_p2keep: .asciz "beacon.primary.e2_kept_on_tier1"
n_q_s3clr:  .asciz "beacon.secondary.cleared_on_tier1"
n_q_st0:    .asciz "beacon.set_tier.tier0_ret1"
n_q_p0c:    .asciz "beacon.primary.cleared_on_tier0"
n_q_s0c:    .asciz "beacon.secondary.cleared_on_tier0"
n_q_setup:  .asciz "beacon.copy.setup_ret1"
n_q_cpn:    .asciz "beacon.copy.null0"
n_q_cp1:    .asciz "beacon.copy.ret1"
n_q_eq1:    .asciz "beacon.copy.equals1"
n_q_mut:    .asciz "beacon.copy.mutate_secondary_ret1"
n_q_eq0:    .asciz "beacon.copy.equals0"
n_q_cp2:    .asciz "beacon.copy.recopy_ret1"
n_q_eq2:    .asciz "beacon.copy.equals1_again"
n_q_clr1:   .asciz "beacon.clear.ret_on_b2"
n_q_cnt0:   .asciz "beacon.clear.b2_tier0"
n_q_eqclr:  .asciz "beacon.clear.equals0"
n_q_cp3:    .asciz "beacon.copy.back_ret1"
n_q_titlen: .asciz "beacon.tier.null_m1"
n_q_gpn:    .asciz "beacon.primary.get_null_m1"
n_q_gsn:    .asciz "beacon.secondary.get_null_m1"
n_q_ser_n:  .asciz "beacon.ser.null_set0"
n_q_ser_o:  .asciz "beacon.ser.null_out0"
n_q_ser_c:  .asciz "beacon.ser.cap23_0"
n_q_ser:    .asciz "beacon.ser.len24"
n_q_ser_m:  .asciz "beacon.ser.magic"
n_q_ser_t:  .asciz "beacon.ser.tier4"
n_q_ser_p:  .asciz "beacon.ser.primary5"
n_q_ser_s:  .asciz "beacon.ser.secondary6"
n_q_ser_bad:.asciz "beacon.ser.invalid_struct0"
n_q_deok:   .asciz "beacon.deser.ok"
n_q_deeq:   .asciz "beacon.deser.equals1"
n_q_det:    .asciz "beacon.deser.tier4"
n_q_dep:    .asciz "beacon.deser.primary5"
n_q_des:    .asciz "beacon.deser.secondary6"
n_q_delen:  .asciz "beacon.deser.len23_0"
n_q_demag:  .asciz "beacon.deser.bad_magic0"
n_q_deti5:  .asciz "beacon.deser.tier5_0"
n_q_dep7:   .asciz "beacon.deser.primary7_0"
n_q_des7:   .asciz "beacon.deser.secondary7_0"
n_q_deprim: .asciz "beacon.deser.primary6_at_tier3_0"
n_q_deslow: .asciz "beacon.deser.secondary_at_tier2_0"
n_q_desnop: .asciz "beacon.deser.secondary_without_primary_0"
n_q_deempty:.asciz "beacon.deser.tier4_no_effects_ok"
n_q_deempty0:.asciz "beacon.deser.empty_equals_cleared1"

.section .text

.type t15q_chk, @function
t15q_chk:
    jmp     rt_check_eq

# rdi=beacon, esi=expected, rdx=name -> compares beacon_tier
.type t15q_tier, @function
t15q_tier:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdx
    mov     r12d, esi
    call    beacon_tier
    mov     edi, eax
    mov     esi, r12d
    mov     rdx, rbx
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

.type t15q_prim, @function
t15q_prim:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdx
    mov     r12d, esi
    call    beacon_get_primary
    mov     edi, eax
    mov     esi, r12d
    mov     rdx, rbx
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

.type t15q_sec, @function
t15q_sec:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdx
    mov     r12d, esi
    call    beacon_get_secondary
    mov     edi, eax
    mov     esi, r12d
    mov     rdx, rbx
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

# rdi=beacon, esi=expected_ret, rdx=effect; tail calls? simple wrapper set_primary
.type t15q_sp, @function
t15q_sp:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdx
    mov     r12d, ecx
    call    beacon_set_primary
    mov     edi, eax
    mov     esi, r12d
    mov     rdx, rbx
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

.type t15q_ss, @function
t15q_ss:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdx
    mov     r12d, ecx
    call    beacon_set_secondary
    mov     edi, eax
    mov     esi, r12d
    mov     rdx, rbx
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

.global selftest15q_main
.type selftest15q_main, @function
selftest15q_main:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16

    call    beacon_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_q_cre]
    call    t15q_chk
    mov     rdi, rbx
    call    beacon_tier
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_q_t0]
    call    t15q_chk
    mov     rdi, rbx
    call    beacon_get_primary
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_q_p0]
    call    t15q_chk
    mov     rdi, rbx
    call    beacon_get_secondary
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_q_s0]
    call    t15q_chk

    # effect_allowed matrix
    xor     edi, edi
    mov     esi, 1
    call    beacon_effect_allowed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_q_ea0]
    call    t15q_chk
    mov     edi, 1
    xor     esi, esi
    call    beacon_effect_allowed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_q_ea10]
    call    t15q_chk
    mov     edi, 1
    mov     esi, 1
    call    beacon_effect_allowed
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_q_ea11]
    call    t15q_chk
    mov     edi, 2
    mov     esi, 1
    call    beacon_effect_allowed
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_q_ea21]
    call    t15q_chk
    mov     edi, 3
    mov     esi, 1
    call    beacon_effect_allowed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_q_ea31]
    call    t15q_chk
    mov     edi, 3
    mov     esi, 2
    call    beacon_effect_allowed
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_q_ea32]
    call    t15q_chk
    mov     edi, 4
    mov     esi, 2
    call    beacon_effect_allowed
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_q_ea42]
    call    t15q_chk
    mov     edi, 5
    mov     esi, 2
    call    beacon_effect_allowed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_q_ea52]
    call    t15q_chk
    mov     edi, 5
    mov     esi, 3
    call    beacon_effect_allowed
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_q_ea53]
    call    t15q_chk
    mov     edi, 6
    mov     esi, 3
    call    beacon_effect_allowed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_q_ea63]
    call    t15q_chk
    mov     edi, 6
    mov     esi, 4
    call    beacon_effect_allowed
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_q_ea64]
    call    t15q_chk
    mov     edi, 7
    mov     esi, 4
    call    beacon_effect_allowed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_q_ea74]
    call    t15q_chk
    mov     edi, 1
    mov     esi, 5
    call    beacon_effect_allowed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_q_ea15]
    call    t15q_chk

    # pyramid block counts
    xor     edi, edi
    call    beacon_pyramid_blocks
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_q_pb0]
    call    t15q_chk
    mov     edi, 1
    call    beacon_pyramid_blocks
    mov     edi, eax
    mov     esi, 9
    lea     rdx, [rip + n_q_pb1]
    call    t15q_chk
    mov     edi, 2
    call    beacon_pyramid_blocks
    mov     edi, eax
    mov     esi, 34
    lea     rdx, [rip + n_q_pb2]
    call    t15q_chk
    mov     edi, 3
    call    beacon_pyramid_blocks
    mov     edi, eax
    mov     esi, 83
    lea     rdx, [rip + n_q_pb3]
    call    t15q_chk
    mov     edi, 4
    call    beacon_pyramid_blocks
    mov     edi, eax
    mov     esi, 164
    lea     rdx, [rip + n_q_pb4]
    call    t15q_chk
    mov     edi, -1
    call    beacon_pyramid_blocks
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_q_pbneg]
    call    t15q_chk
    mov     edi, 5
    call    beacon_pyramid_blocks
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_q_pb5]
    call    t15q_chk

    # tier validation
    xor     edi, edi
    mov     esi, 1
    call    beacon_set_tier
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_q_stn]
    call    t15q_chk
    mov     rdi, rbx
    mov     esi, -1
    call    beacon_set_tier
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_q_stneg]
    call    t15q_chk
    mov     rdi, rbx
    mov     esi, 5
    call    beacon_set_tier
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_q_st5]
    call    t15q_chk
    mov     rdi, rbx
    mov     esi, 1
    call    beacon_set_tier
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_q_st1]
    call    t15q_chk
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_q_t1]
    call    t15q_tier

    # primary / secondary gating
    xor     edi, edi
    xor     esi, esi
    call    beacon_set_primary
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_q_ptn]
    call    t15q_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     ecx, 1
    lea     rdx, [rip + n_q_pc]
    call    t15q_sp
    mov     rdi, rbx
    mov     esi, 3
    mov     ecx, 0
    lea     rdx, [rip + n_q_p3t1]
    call    t15q_sp
    mov     rdi, rbx
    mov     esi, 1
    mov     ecx, 1
    lea     rdx, [rip + n_q_p1t1]
    call    t15q_sp
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_q_gp1]
    call    t15q_prim
    mov     rdi, rbx
    mov     esi, 7
    mov     ecx, 0
    lea     rdx, [rip + n_q_p7t1]
    call    t15q_sp
    mov     rdi, rbx
    mov     esi, -1
    mov     ecx, 0
    lea     rdx, [rip + n_q_pnegt1]
    call    t15q_sp
    mov     rdi, rbx
    mov     esi, 1
    mov     ecx, 0
    lea     rdx, [rip + n_q_sec_t1]
    call    t15q_ss
    mov     rdi, rbx
    mov     esi, 2
    call    beacon_set_tier
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_q_st2]
    call    t15q_chk
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_q_p1keep]
    call    t15q_prim
    mov     rdi, rbx
    mov     esi, 3
    mov     ecx, 1
    lea     rdx, [rip + n_q_p3t2]
    call    t15q_sp
    mov     rdi, rbx
    mov     esi, 4
    mov     ecx, 0
    lea     rdx, [rip + n_q_sec_t2]
    call    t15q_ss
    mov     rdi, rbx
    mov     esi, 3
    call    beacon_set_tier
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_q_st3]
    call    t15q_chk
    mov     rdi, rbx
    mov     esi, 3
    lea     rdx, [rip + n_q_p3keep]
    call    t15q_prim
    mov     rdi, rbx
    mov     esi, 5
    mov     ecx, 1
    lea     rdx, [rip + n_q_p5t3]
    call    t15q_sp
    mov     rdi, rbx
    mov     esi, 2
    call    beacon_set_tier
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_q_st2b]
    call    t15q_chk
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_q_p5clr]
    call    t15q_prim
    mov     rdi, rbx
    mov     esi, 4
    call    beacon_set_tier
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_q_st4]
    call    t15q_chk
    mov     rdi, rbx
    mov     esi, 5
    mov     ecx, 1
    lea     rdx, [rip + n_q_p5t4]
    call    t15q_sp
    mov     rdi, rbx
    mov     esi, 6
    mov     ecx, 1
    lea     rdx, [rip + n_q_p6t4]
    call    t15q_sp
    mov     rdi, rbx
    mov     esi, 6
    mov     ecx, 1
    lea     rdx, [rip + n_q_s6t4]
    call    t15q_ss
    mov     rdi, rbx
    mov     esi, 5
    mov     ecx, 1
    lea     rdx, [rip + n_q_s5t4]
    call    t15q_ss
    mov     rdi, rbx
    mov     esi, 5
    lea     rdx, [rip + n_q_gs5]
    call    t15q_sec
    mov     rdi, rbx
    mov     esi, 6
    lea     rdx, [rip + n_q_p6keep]
    call    t15q_prim
    mov     rdi, rbx
    xor     esi, esi
    mov     ecx, 1
    lea     rdx, [rip + n_q_pclr]
    call    t15q_sp
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_q_p0b]
    call    t15q_prim
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_q_s0b]
    call    t15q_sec
    mov     rdi, rbx
    mov     esi, 2
    mov     ecx, 0
    lea     rdx, [rip + n_q_s2np]
    call    t15q_ss
    mov     rdi, rbx
    mov     esi, 6
    mov     ecx, 1
    lea     rdx, [rip + n_q_p6t4b]
    call    t15q_sp
    mov     rdi, rbx
    xor     esi, esi
    mov     ecx, 1
    lea     rdx, [rip + n_q_sclr]
    call    t15q_ss
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_q_sc0]
    call    t15q_sec
    mov     rdi, rbx
    mov     esi, 6
    lea     rdx, [rip + n_q_p6keep2]
    call    t15q_prim
    mov     rdi, rbx
    mov     esi, 3
    call    beacon_set_tier
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_q_st3b]
    call    t15q_chk
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_q_p6clr]
    call    t15q_prim
    mov     rdi, rbx
    mov     esi, 4
    call    beacon_set_tier
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_q_st4b]
    call    t15q_chk
    mov     rdi, rbx
    mov     esi, 2
    mov     ecx, 1
    lea     rdx, [rip + n_q_p2]
    call    t15q_sp
    mov     rdi, rbx
    mov     esi, 3
    mov     ecx, 1
    lea     rdx, [rip + n_q_s3]
    call    t15q_ss
    mov     rdi, rbx
    mov     esi, 1
    call    beacon_set_tier
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_q_st1b]
    call    t15q_chk
    mov     rdi, rbx
    mov     esi, 2
    lea     rdx, [rip + n_q_p2keep]
    call    t15q_prim
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_q_s3clr]
    call    t15q_sec
    mov     rdi, rbx
    xor     esi, esi
    call    beacon_set_tier
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_q_st0]
    call    t15q_chk
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_q_p0c]
    call    t15q_prim
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_q_s0c]
    call    t15q_sec

    # prepare tier4 primary5 secondary6
    mov     rdi, rbx
    mov     esi, 4
    call    beacon_set_tier
    mov     rdi, rbx
    mov     esi, 5
    call    beacon_set_primary
    mov     rdi, rbx
    mov     esi, 6
    call    beacon_set_secondary
    # copy / equals / clear
    call    beacon_create
    mov     r12, rax
    call    beacon_create
    mov     r13, rax
    xor     edi, edi
    mov     rsi, rbx
    call    beacon_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_q_cpn]
    call    t15q_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    beacon_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_q_cp1]
    call    t15q_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    beacon_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_q_eq1]
    call    t15q_chk
    mov     rdi, r12
    xor     esi, esi
    call    beacon_set_secondary
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_q_mut]
    call    t15q_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    beacon_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_q_eq0]
    call    t15q_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    beacon_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_q_cp2]
    call    t15q_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    beacon_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_q_eq2]
    call    t15q_chk
    mov     rdi, r12
    call    beacon_clear
    mov     rdi, r12
    call    beacon_tier
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_q_cnt0]
    call    t15q_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    beacon_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_q_eqclr]
    call    t15q_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    beacon_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_q_cp3]
    call    t15q_chk

    # null getters
    xor     edi, edi
    call    beacon_tier
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_q_titlen]
    call    t15q_chk
    xor     edi, edi
    call    beacon_get_primary
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_q_gpn]
    call    t15q_chk
    xor     edi, edi
    call    beacon_get_secondary
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_q_gsn]
    call    t15q_chk

    # serialize
    xor     edi, edi
    lea     rsi, [rip + s15q_buf]
    mov     edx, 24
    call    beacon_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_q_ser_n]
    call    t15q_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 24
    call    beacon_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_q_ser_o]
    call    t15q_chk
    mov     rdi, rbx
    lea     rsi, [rip + s15q_buf]
    mov     edx, 23
    call    beacon_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_q_ser_c]
    call    t15q_chk
    mov     rdi, rbx
    lea     rsi, [rip + s15q_buf]
    mov     edx, 24
    call    beacon_serialize
    mov     edi, eax
    mov     esi, 24
    lea     rdx, [rip + n_q_ser]
    call    t15q_chk
    mov     edi, dword ptr [rip + s15q_buf]
    mov     esi, 0x314E4342
    lea     rdx, [rip + n_q_ser_m]
    call    t15q_chk
    mov     edi, dword ptr [rip + s15q_buf + 4]
    mov     esi, 4
    lea     rdx, [rip + n_q_ser_t]
    call    t15q_chk
    mov     edi, dword ptr [rip + s15q_buf + 8]
    mov     esi, 5
    lea     rdx, [rip + n_q_ser_p]
    call    t15q_chk
    mov     edi, dword ptr [rip + s15q_buf + 12]
    mov     esi, 6
    lea     rdx, [rip + n_q_ser_s]
    call    t15q_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    beacon_copy
    mov     dword ptr [r13], 1
    mov     rdi, r13
    lea     rsi, [rip + s15q_buf2]
    mov     edx, 24
    call    beacon_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_q_ser_bad]
    call    t15q_chk

    # deserialize valid
    lea     rdi, [rip + s15q_buf]
    mov     esi, 24
    call    beacon_deserialize
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_q_deok]
    call    t15q_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    beacon_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_q_deeq]
    call    t15q_chk
    mov     rdi, r13
    mov     esi, 4
    lea     rdx, [rip + n_q_det]
    call    t15q_tier
    mov     rdi, r13
    mov     esi, 5
    lea     rdx, [rip + n_q_dep]
    call    t15q_prim
    mov     rdi, r13
    mov     esi, 6
    lea     rdx, [rip + n_q_des]
    call    t15q_sec

    # invalid deserialize
    lea     rdi, [rip + s15q_buf]
    mov     esi, 23
    call    beacon_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_q_delen]
    call    t15q_chk

    # buf2 helper: copy buf then mutate
    lea     rdi, [rip + s15q_buf2]
    lea     rsi, [rip + s15q_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s15q_buf2], 0x314E4343
    lea     rdi, [rip + s15q_buf2]
    mov     esi, 24
    call    beacon_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_q_demag]
    call    t15q_chk
    lea     rdi, [rip + s15q_buf2]
    lea     rsi, [rip + s15q_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s15q_buf2 + 4], 5
    lea     rdi, [rip + s15q_buf2]
    mov     esi, 24
    call    beacon_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_q_deti5]
    call    t15q_chk
    lea     rdi, [rip + s15q_buf2]
    lea     rsi, [rip + s15q_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s15q_buf2 + 8], 7
    lea     rdi, [rip + s15q_buf2]
    mov     esi, 24
    call    beacon_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_q_dep7]
    call    t15q_chk
    lea     rdi, [rip + s15q_buf2]
    lea     rsi, [rip + s15q_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s15q_buf2 + 12], 7
    lea     rdi, [rip + s15q_buf2]
    mov     esi, 24
    call    beacon_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_q_des7]
    call    t15q_chk
    lea     rdi, [rip + s15q_buf2]
    lea     rsi, [rip + s15q_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s15q_buf2 + 4], 3
    lea     rdi, [rip + s15q_buf2]
    mov     esi, 24
    call    beacon_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_q_deprim]
    call    t15q_chk
    lea     rdi, [rip + s15q_buf2]
    lea     rsi, [rip + s15q_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s15q_buf2 + 8], 1
    mov     dword ptr [rip + s15q_buf2 + 4], 2
    lea     rdi, [rip + s15q_buf2]
    mov     esi, 24
    call    beacon_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_q_deslow]
    call    t15q_chk
    lea     rdi, [rip + s15q_buf2]
    lea     rsi, [rip + s15q_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s15q_buf2 + 8], 0
    lea     rdi, [rip + s15q_buf2]
    mov     esi, 24
    call    beacon_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_q_desnop]
    call    t15q_chk

    # tier4 with no effects is valid
    lea     rdi, [rip + s15q_buf2]
    lea     rsi, [rip + s15q_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s15q_buf2 + 8], 0
    mov     dword ptr [rip + s15q_buf2 + 12], 0
    lea     rdi, [rip + s15q_buf2]
    mov     esi, 24
    call    beacon_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_q_deempty]
    call    t15q_chk
    mov     rdi, r12
    call    beacon_tier
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_q_deempty0]
    call    t15q_chk

    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
