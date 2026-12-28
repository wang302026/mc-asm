.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 18 selftests: firework
# ---------------------------------------------------------------------------

.section .bss
.align 16
s15r_buf:  .skip 96
s15r_buf2: .skip 96

.section .rodata
n_r_cre:    .asciz "firework.create.nonnull"
n_r_f0:     .asciz "firework.create.flight0"
n_r_s0:     .asciz "firework.create.shape0"
n_r_t0:     .asciz "firework.create.trail0"
n_r_tw0:    .asciz "firework.create.twinkle0"
n_r_c0:     .asciz "firework.create.color_m1"
n_r_fd0:    .asciz "firework.create.fade_m1"
n_r_fln:    .asciz "firework.set_flight.null0"
n_r_flneg:  .asciz "firework.set_flight.neg0"
n_r_fl4:    .asciz "firework.set_flight.4_0"
n_r_fl3:    .asciz "firework.set_flight.3_1"
n_r_gf3:    .asciz "firework.get_flight.3"
n_r_shneg:  .asciz "firework.set_shape.neg0"
n_r_sh5:    .asciz "firework.set_shape.5_0"
n_r_sh4:    .asciz "firework.set_shape.4_1"
n_r_gs4:    .asciz "firework.get_shape.4"
n_r_tr2:    .asciz "firework.set_trail.2_0"
n_r_trneg:  .asciz "firework.set_trail.neg0"
n_r_tr1:    .asciz "firework.set_trail.1_1"
n_r_gt1:    .asciz "firework.get_trail.1"
n_r_tw2:    .asciz "firework.set_twinkle.2_0"
n_r_twneg:  .asciz "firework.set_twinkle.neg0"
n_r_tw1:    .asciz "firework.set_twinkle.1_1"
n_r_gtw1:   .asciz "firework.get_twinkle.1"
n_r_acn:    .asciz "firework.add_color.null0"
n_r_acneg:  .asciz "firework.add_color.neg0"
n_r_ac16:   .asciz "firework.add_color.16_0"
n_r_ac1:    .asciz "firework.add_color.c1_ret1"
n_r_ac3:    .asciz "firework.add_color.c3_ret1"
n_r_ac14:   .asciz "firework.add_color.c14_ret1"
n_r_ac15:   .asciz "firework.add_color.c15_ret1"
n_r_ac0:    .asciz "firework.add_color.c0_ret1"
n_r_ac7:    .asciz "firework.add_color.c7_ret1"
n_r_ac8:    .asciz "firework.add_color.c8_ret1"
n_r_ac12:   .asciz "firework.add_color.c12_ret1"
n_r_ac9:    .asciz "firework.add_color.ninth_0"
n_r_gc0:    .asciz "firework.get_color.idx0_1"
n_r_gc7:    .asciz "firework.get_color.idx7_12"
n_r_gc8:    .asciz "firework.get_color.idx8_m1"
n_r_gcneg:  .asciz "firework.get_color.idxneg_m1"
n_r_afn:    .asciz "firework.add_fade.null0"
n_r_afneg:  .asciz "firework.add_fade.neg0"
n_r_af16:   .asciz "firework.add_fade.16_0"
n_r_af15:   .asciz "firework.add_fade.15_ret1"
n_r_af14:   .asciz "firework.add_fade.14_ret1"
n_r_af13:   .asciz "firework.add_fade.13_ret1"
n_r_gf0:    .asciz "firework.get_fade.idx0_15"
n_r_gf2:    .asciz "firework.get_fade.idx2_13"
n_r_gfd3:    .asciz "firework.get_fade.idx3_m1"
n_r_ccn:    .asciz "firework.clear_colors.null0"
n_r_cc1:    .asciz "firework.clear_colors.ret1"
n_r_ccg:    .asciz "firework.clear_colors.get0_m1"
n_r_ac9b:   .asciz "firework.clear_colors.add9_ret1"
n_r_gc9:    .asciz "firework.clear_colors.get0_9"
n_r_af8:    .asciz "firework.add_fade.c8_ret1"
n_r_gf3b:   .asciz "firework.get_fade.idx3_8"
n_r_cfn:    .asciz "firework.clear_fades.null0"
n_r_cpn:    .asciz "firework.copy.null0"
n_r_cp1:    .asciz "firework.copy.ret1"
n_r_eq1:    .asciz "firework.copy.equals1"
n_r_mut:    .asciz "firework.copy.mutate_shape_ret1"
n_r_eq0:    .asciz "firework.copy.equals0"
n_r_res:    .asciz "firework.copy.restore_shape_ret1"
n_r_eq2:    .asciz "firework.copy.equals1_again"
n_r_clr:    .asciz "firework.clear.ret_on_b2"
n_r_eqclr:  .asciz "firework.clear.b2_not_equal0"
n_r_cp2:    .asciz "firework.copy.back_ret1"
n_r_ser_n:  .asciz "firework.ser.null_set0"
n_r_ser_o:  .asciz "firework.ser.null_out0"
n_r_ser_c:  .asciz "firework.ser.cap47_0"
n_r_ser:    .asciz "firework.ser.len48"
n_r_ser_m:  .asciz "firework.ser.magic"
n_r_ser_fl: .asciz "firework.ser.flight3"
n_r_ser_sh: .asciz "firework.ser.shape4"
n_r_ser_tr: .asciz "firework.ser.trail1"
n_r_ser_tw: .asciz "firework.ser.twinkle1"
n_r_ser_cc: .asciz "firework.ser.ccount1"
n_r_ser_fc: .asciz "firework.ser.fcount4"
n_r_ser_c0: .asciz "firework.ser.color0_9"
n_r_ser_c1: .asciz "firework.ser.color1_zero"
n_r_ser_f0: .asciz "firework.ser.fade0_15"
n_r_ser_f1: .asciz "firework.ser.fade1_14"
n_r_ser_f2: .asciz "firework.ser.fade2_13"
n_r_ser_f3: .asciz "firework.ser.fade3_8"
n_r_ser_bad:.asciz "firework.ser.invalid_count9_0"
n_r_deok:   .asciz "firework.deser.ok"
n_r_deeq:   .asciz "firework.deser.equals1"
n_r_def:    .asciz "firework.deser.flight3"
n_r_des:    .asciz "firework.deser.shape4"
n_r_detr:   .asciz "firework.deser.trail1"
n_r_detw:   .asciz "firework.deser.twinkle1"
n_r_dec0:   .asciz "firework.deser.color0_9"
n_r_def3:   .asciz "firework.deser.fade3_8"
n_r_def4:   .asciz "firework.deser.fade4_m1"
n_r_delen:  .asciz "firework.deser.len47_0"
n_r_demag:  .asciz "firework.deser.bad_magic0"
n_r_defl:   .asciz "firework.deser.flight4_0"
n_r_desh:   .asciz "firework.deser.shape5_0"
n_r_detr2:  .asciz "firework.deser.trail2_0"
n_r_detw2:  .asciz "firework.deser.twinkle2_0"
n_r_decc9:  .asciz "firework.deser.ccount9_0"
n_r_defc9:  .asciz "firework.deser.fcount9_0"
n_r_dec16:  .asciz "firework.deser.used_color16_0"
n_r_def16:  .asciz "firework.deser.used_fade16_0"
n_r_deunused:.asciz "firework.deser.unused_bytes_ignored_ok"

.section .text

.type t15r_chk, @function
t15r_chk:
    jmp     rt_check_eq

# rdi=fw, esi=expected, rdx=name -> compare firework_get_color idx0? no: use generic getter fw, fn index
# t15r_get(rdi=fw, esi=idx, rdx=expected, rcx=name, r8d=kind 0 color 1 fade 2 flight 3 shape 4 trail 5 twinkle)
.type t15r_get, @function
t15r_get:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rcx
    mov     r12d, edx
    cmp     r8d, 0
    jne     .Lg1
    call    firework_get_color
    jmp     .Lgcmp
.Lg1:
    cmp     r8d, 1
    jne     .Lg2
    call    firework_get_fade
    jmp     .Lgcmp
.Lg2:
    cmp     r8d, 2
    jne     .Lg3
    call    firework_get_flight
    jmp     .Lgcmp
.Lg3:
    cmp     r8d, 3
    jne     .Lg4
    call    firework_get_shape
    jmp     .Lgcmp
.Lg4:
    cmp     r8d, 4
    jne     .Lg5
    call    firework_get_trail
    jmp     .Lgcmp
.Lg5:
    call    firework_get_twinkle
.Lgcmp:
    mov     edi, eax
    mov     esi, r12d
    mov     rdx, rbx
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

.global selftest15r_main
.type selftest15r_main, @function
selftest15r_main:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16

    call    firework_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_r_cre]
    call    t15r_chk
    mov     rdi, rbx
    mov     esi, 0
    mov     edx, 0
    lea     rcx, [rip + n_r_f0]
    mov     r8d, 2
    call    t15r_get
    mov     rdi, rbx
    mov     esi, 0
    mov     edx, 0
    lea     rcx, [rip + n_r_s0]
    mov     r8d, 3
    call    t15r_get
    mov     rdi, rbx
    mov     esi, 0
    mov     edx, 0
    lea     rcx, [rip + n_r_t0]
    mov     r8d, 4
    call    t15r_get
    mov     rdi, rbx
    mov     esi, 0
    mov     edx, 0
    lea     rcx, [rip + n_r_tw0]
    mov     r8d, 5
    call    t15r_get
    mov     rdi, rbx
    mov     esi, 0
    mov     edx, -1
    lea     rcx, [rip + n_r_c0]
    mov     r8d, 0
    call    t15r_get
    mov     rdi, rbx
    mov     esi, 0
    mov     edx, -1
    lea     rcx, [rip + n_r_fd0]
    mov     r8d, 1
    call    t15r_get

    # flight/shape/trail/twinkle validation
    xor     edi, edi
    mov     esi, 2
    call    firework_set_flight
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_fln]
    call    t15r_chk
    mov     rdi, rbx
    mov     esi, -1
    call    firework_set_flight
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_flneg]
    call    t15r_chk
    mov     rdi, rbx
    mov     esi, 4
    call    firework_set_flight
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_fl4]
    call    t15r_chk
    mov     rdi, rbx
    mov     esi, 3
    call    firework_set_flight
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_fl3]
    call    t15r_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 3
    lea     rcx, [rip + n_r_gf3]
    mov     r8d, 2
    call    t15r_get
    mov     rdi, rbx
    mov     esi, -1
    call    firework_set_shape
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_shneg]
    call    t15r_chk
    mov     rdi, rbx
    mov     esi, 5
    call    firework_set_shape
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_sh5]
    call    t15r_chk
    mov     rdi, rbx
    mov     esi, 4
    call    firework_set_shape
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_sh4]
    call    t15r_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 4
    lea     rcx, [rip + n_r_gs4]
    mov     r8d, 3
    call    t15r_get
    mov     rdi, rbx
    mov     esi, 2
    call    firework_set_trail
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_tr2]
    call    t15r_chk
    mov     rdi, rbx
    mov     esi, -1
    call    firework_set_trail
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_trneg]
    call    t15r_chk
    mov     rdi, rbx
    mov     esi, 1
    call    firework_set_trail
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_tr1]
    call    t15r_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 1
    lea     rcx, [rip + n_r_gt1]
    mov     r8d, 4
    call    t15r_get
    mov     rdi, rbx
    mov     esi, 2
    call    firework_set_twinkle
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_tw2]
    call    t15r_chk
    mov     rdi, rbx
    mov     esi, -1
    call    firework_set_twinkle
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_twneg]
    call    t15r_chk
    mov     rdi, rbx
    mov     esi, 1
    call    firework_set_twinkle
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_tw1]
    call    t15r_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 1
    lea     rcx, [rip + n_r_gtw1]
    mov     r8d, 5
    call    t15r_get

    # add colors validation and fill
    xor     edi, edi
    xor     esi, esi
    call    firework_add_color
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_acn]
    call    t15r_chk
    mov     rdi, rbx
    mov     esi, -1
    call    firework_add_color
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_acneg]
    call    t15r_chk
    mov     rdi, rbx
    mov     esi, 16
    call    firework_add_color
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_ac16]
    call    t15r_chk
    mov     rdi, rbx
    mov     esi, 1
    call    firework_add_color
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_ac1]
    call    t15r_chk
    mov     rdi, rbx
    mov     esi, 3
    call    firework_add_color
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_ac3]
    call    t15r_chk
    mov     rdi, rbx
    mov     esi, 14
    call    firework_add_color
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_ac14]
    call    t15r_chk
    mov     rdi, rbx
    mov     esi, 15
    call    firework_add_color
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_ac15]
    call    t15r_chk
    mov     rdi, rbx
    xor     esi, esi
    call    firework_add_color
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_ac0]
    call    t15r_chk
    mov     rdi, rbx
    mov     esi, 7
    call    firework_add_color
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_ac7]
    call    t15r_chk
    mov     rdi, rbx
    mov     esi, 8
    call    firework_add_color
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_ac8]
    call    t15r_chk
    mov     rdi, rbx
    mov     esi, 12
    call    firework_add_color
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_ac12]
    call    t15r_chk
    mov     rdi, rbx
    mov     esi, 9
    call    firework_add_color
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_ac9]
    call    t15r_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 1
    lea     rcx, [rip + n_r_gc0]
    mov     r8d, 0
    call    t15r_get
    mov     rdi, rbx
    mov     esi, 7
    mov     edx, 12
    lea     rcx, [rip + n_r_gc7]
    mov     r8d, 0
    call    t15r_get
    mov     rdi, rbx
    mov     esi, 8
    mov     edx, -1
    lea     rcx, [rip + n_r_gc8]
    mov     r8d, 0
    call    t15r_get
    mov     rdi, rbx
    mov     esi, -1
    mov     edx, -1
    lea     rcx, [rip + n_r_gcneg]
    mov     r8d, 0
    call    t15r_get

    # fades
    xor     edi, edi
    xor     esi, esi
    call    firework_add_fade
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_afn]
    call    t15r_chk
    mov     rdi, rbx
    mov     esi, -1
    call    firework_add_fade
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_afneg]
    call    t15r_chk
    mov     rdi, rbx
    mov     esi, 16
    call    firework_add_fade
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_af16]
    call    t15r_chk
    mov     rdi, rbx
    mov     esi, 15
    call    firework_add_fade
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_af15]
    call    t15r_chk
    mov     rdi, rbx
    mov     esi, 14
    call    firework_add_fade
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_af14]
    call    t15r_chk
    mov     rdi, rbx
    mov     esi, 13
    call    firework_add_fade
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_af13]
    call    t15r_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 15
    lea     rcx, [rip + n_r_gf0]
    mov     r8d, 1
    call    t15r_get
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 13
    lea     rcx, [rip + n_r_gf2]
    mov     r8d, 1
    call    t15r_get
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, -1
    lea     rcx, [rip + n_r_gfd3]
    mov     r8d, 1
    call    t15r_get

    # clear colors then repopulate
    xor     edi, edi
    call    firework_clear_colors
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_ccn]
    call    t15r_chk
    mov     rdi, rbx
    call    firework_clear_colors
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_cc1]
    call    t15r_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, -1
    lea     rcx, [rip + n_r_ccg]
    mov     r8d, 0
    call    t15r_get
    mov     rdi, rbx
    mov     esi, 9
    call    firework_add_color
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_ac9b]
    call    t15r_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 9
    lea     rcx, [rip + n_r_gc9]
    mov     r8d, 0
    call    t15r_get
    mov     rdi, rbx
    mov     esi, 8
    call    firework_add_fade
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_af8]
    call    t15r_chk
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 8
    lea     rcx, [rip + n_r_gf3b]
    mov     r8d, 1
    call    t15r_get
    xor     edi, edi
    call    firework_clear_fades
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_cfn]
    call    t15r_chk

    # copy / equals / clear
    call    firework_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    firework_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_cpn]
    call    t15r_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    firework_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_cp1]
    call    t15r_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    firework_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_eq1]
    call    t15r_chk
    mov     rdi, r12
    mov     esi, 2
    call    firework_set_shape
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_mut]
    call    t15r_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    firework_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_eq0]
    call    t15r_chk
    mov     rdi, r12
    mov     esi, 4
    call    firework_set_shape
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_res]
    call    t15r_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    firework_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_eq2]
    call    t15r_chk
    mov     rdi, r12
    call    firework_clear
    mov     rdi, r12
    mov     rsi, rbx
    call    firework_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_eqclr]
    call    t15r_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    firework_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_cp2]
    call    t15r_chk

    # serialize
    xor     edi, edi
    lea     rsi, [rip + s15r_buf]
    mov     edx, 48
    call    firework_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_ser_n]
    call    t15r_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 48
    call    firework_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_ser_o]
    call    t15r_chk
    mov     rdi, rbx
    lea     rsi, [rip + s15r_buf]
    mov     edx, 47
    call    firework_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_ser_c]
    call    t15r_chk
    mov     rdi, rbx
    lea     rsi, [rip + s15r_buf]
    mov     edx, 48
    call    firework_serialize
    mov     edi, eax
    mov     esi, 48
    lea     rdx, [rip + n_r_ser]
    call    t15r_chk
    mov     edi, dword ptr [rip + s15r_buf]
    mov     esi, 0x314B5746
    lea     rdx, [rip + n_r_ser_m]
    call    t15r_chk
    mov     edi, dword ptr [rip + s15r_buf + 4]
    mov     esi, 3
    lea     rdx, [rip + n_r_ser_fl]
    call    t15r_chk
    mov     edi, dword ptr [rip + s15r_buf + 8]
    mov     esi, 4
    lea     rdx, [rip + n_r_ser_sh]
    call    t15r_chk
    mov     edi, dword ptr [rip + s15r_buf + 12]
    mov     esi, 1
    lea     rdx, [rip + n_r_ser_tr]
    call    t15r_chk
    mov     edi, dword ptr [rip + s15r_buf + 16]
    mov     esi, 1
    lea     rdx, [rip + n_r_ser_tw]
    call    t15r_chk
    mov     edi, dword ptr [rip + s15r_buf + 20]
    mov     esi, 1
    lea     rdx, [rip + n_r_ser_cc]
    call    t15r_chk
    mov     edi, dword ptr [rip + s15r_buf + 24]
    mov     esi, 4
    lea     rdx, [rip + n_r_ser_fc]
    call    t15r_chk
    movzx   edi, byte ptr [rip + s15r_buf + 28]
    mov     esi, 9
    lea     rdx, [rip + n_r_ser_c0]
    call    t15r_chk
    movzx   edi, byte ptr [rip + s15r_buf + 29]
    xor     esi, esi
    lea     rdx, [rip + n_r_ser_c1]
    call    t15r_chk
    movzx   edi, byte ptr [rip + s15r_buf + 36]
    mov     esi, 15
    lea     rdx, [rip + n_r_ser_f0]
    call    t15r_chk
    movzx   edi, byte ptr [rip + s15r_buf + 37]
    mov     esi, 14
    lea     rdx, [rip + n_r_ser_f1]
    call    t15r_chk
    movzx   edi, byte ptr [rip + s15r_buf + 38]
    mov     esi, 13
    lea     rdx, [rip + n_r_ser_f2]
    call    t15r_chk
    movzx   edi, byte ptr [rip + s15r_buf + 39]
    mov     esi, 8
    lea     rdx, [rip + n_r_ser_f3]
    call    t15r_chk
    call    firework_create
    mov     r13, rax
    mov     dword ptr [r13 + 16], 9
    mov     rdi, r13
    lea     rsi, [rip + s15r_buf2]
    mov     edx, 48
    call    firework_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_ser_bad]
    call    t15r_chk

    # deserialize valid
    lea     rdi, [rip + s15r_buf]
    mov     esi, 48
    call    firework_deserialize
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_r_deok]
    call    t15r_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    firework_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_deeq]
    call    t15r_chk
    mov     rdi, r13
    xor     esi, esi
    mov     edx, 3
    lea     rcx, [rip + n_r_def]
    mov     r8d, 2
    call    t15r_get
    mov     rdi, r13
    xor     esi, esi
    mov     edx, 4
    lea     rcx, [rip + n_r_des]
    mov     r8d, 3
    call    t15r_get
    mov     rdi, r13
    xor     esi, esi
    mov     edx, 1
    lea     rcx, [rip + n_r_detr]
    mov     r8d, 4
    call    t15r_get
    mov     rdi, r13
    xor     esi, esi
    mov     edx, 1
    lea     rcx, [rip + n_r_detw]
    mov     r8d, 5
    call    t15r_get
    mov     rdi, r13
    xor     esi, esi
    mov     edx, 9
    lea     rcx, [rip + n_r_dec0]
    mov     r8d, 0
    call    t15r_get
    mov     rdi, r13
    mov     esi, 3
    mov     edx, 8
    lea     rcx, [rip + n_r_def3]
    mov     r8d, 1
    call    t15r_get
    mov     rdi, r13
    mov     esi, 4
    mov     edx, -1
    lea     rcx, [rip + n_r_def4]
    mov     r8d, 1
    call    t15r_get

    # invalid deserialize
    lea     rdi, [rip + s15r_buf]
    mov     esi, 47
    call    firework_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_r_delen]
    call    t15r_chk

    # helper blocks buf2 = buf then mutate dword offset (r12d=offset? use inline)
    # bad magic
    lea     rdi, [rip + s15r_buf2]
    lea     rsi, [rip + s15r_buf]
    mov     edx, 48
    call    rt_memcpy
    mov     dword ptr [rip + s15r_buf2], 0x314B5747
    lea     rdi, [rip + s15r_buf2]
    mov     esi, 48
    call    firework_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_r_demag]
    call    t15r_chk
    # flight4
    lea     rdi, [rip + s15r_buf2]
    lea     rsi, [rip + s15r_buf]
    mov     edx, 48
    call    rt_memcpy
    mov     dword ptr [rip + s15r_buf2 + 4], 4
    lea     rdi, [rip + s15r_buf2]
    mov     esi, 48
    call    firework_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_r_defl]
    call    t15r_chk
    # shape5
    lea     rdi, [rip + s15r_buf2]
    lea     rsi, [rip + s15r_buf]
    mov     edx, 48
    call    rt_memcpy
    mov     dword ptr [rip + s15r_buf2 + 8], 5
    lea     rdi, [rip + s15r_buf2]
    mov     esi, 48
    call    firework_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_r_desh]
    call    t15r_chk
    # trail2
    lea     rdi, [rip + s15r_buf2]
    lea     rsi, [rip + s15r_buf]
    mov     edx, 48
    call    rt_memcpy
    mov     dword ptr [rip + s15r_buf2 + 12], 2
    lea     rdi, [rip + s15r_buf2]
    mov     esi, 48
    call    firework_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_r_detr2]
    call    t15r_chk
    # twinkle2
    lea     rdi, [rip + s15r_buf2]
    lea     rsi, [rip + s15r_buf]
    mov     edx, 48
    call    rt_memcpy
    mov     dword ptr [rip + s15r_buf2 + 16], 2
    lea     rdi, [rip + s15r_buf2]
    mov     esi, 48
    call    firework_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_r_detw2]
    call    t15r_chk
    # ccount9
    lea     rdi, [rip + s15r_buf2]
    lea     rsi, [rip + s15r_buf]
    mov     edx, 48
    call    rt_memcpy
    mov     dword ptr [rip + s15r_buf2 + 20], 9
    lea     rdi, [rip + s15r_buf2]
    mov     esi, 48
    call    firework_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_r_decc9]
    call    t15r_chk
    # fcount9
    lea     rdi, [rip + s15r_buf2]
    lea     rsi, [rip + s15r_buf]
    mov     edx, 48
    call    rt_memcpy
    mov     dword ptr [rip + s15r_buf2 + 24], 9
    lea     rdi, [rip + s15r_buf2]
    mov     esi, 48
    call    firework_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_r_defc9]
    call    t15r_chk
    # used color16
    lea     rdi, [rip + s15r_buf2]
    lea     rsi, [rip + s15r_buf]
    mov     edx, 48
    call    rt_memcpy
    mov     byte ptr [rip + s15r_buf2 + 28], 16
    lea     rdi, [rip + s15r_buf2]
    mov     esi, 48
    call    firework_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_r_dec16]
    call    t15r_chk
    # used fade16
    lea     rdi, [rip + s15r_buf2]
    lea     rsi, [rip + s15r_buf]
    mov     edx, 48
    call    rt_memcpy
    mov     byte ptr [rip + s15r_buf2 + 36], 16
    lea     rdi, [rip + s15r_buf2]
    mov     esi, 48
    call    firework_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_r_def16]
    call    t15r_chk
    # unused bytes ignored
    lea     rdi, [rip + s15r_buf2]
    lea     rsi, [rip + s15r_buf]
    mov     edx, 48
    call    rt_memcpy
    mov     dword ptr [rip + s15r_buf2 + 20], 1
    mov     dword ptr [rip + s15r_buf2 + 24], 0
    mov     byte ptr [rip + s15r_buf2 + 29], 99
    mov     byte ptr [rip + s15r_buf2 + 36], 99
    lea     rdi, [rip + s15r_buf2]
    mov     esi, 48
    call    firework_deserialize
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_r_deunused]
    call    t15r_chk

    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
