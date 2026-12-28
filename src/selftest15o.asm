.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 15 selftests: villager gossip
# ---------------------------------------------------------------------------

.section .bss
.align 16
s15o_buf:  .skip 448
s15o_buf2: .skip 448

.section .rodata
.align 16
o_abs16: .quad 0x7FFFFFFFFFFFFFFF, 0x7FFFFFFFFFFFFFFF
.align 8
o_tol: .double 1.0e-9
o_098: .double 0.98
o_0975: .double 0.975
o_090: .double 0.90
o_110: .double 1.10
o_0955: .double 0.955
o_100: .double 1.0

n_o_cre:   .asciz "gossip.create.nonnull"
n_o_cnt0:  .asciz "gossip.create.count0"
n_o_get0:  .asciz "gossip.create.get0"
n_o_w0:    .asciz "gossip.create.weighted0"
n_o_pf1:   .asciz "gossip.create.price_factor1"
n_o_rm0:   .asciz "gossip.create.remove_absent0"

n_o_a1:    .asciz "gossip.add.t42_type3_new_ret2"
n_o_cnt1:  .asciz "gossip.add.count1"
n_o_g1:    .asciz "gossip.add.t42_type3_5"
n_o_w25:   .asciz "gossip.add.t42_weighted25"
n_o_pf0975:.asciz "gossip.add.t42_price0_975"
n_o_a2:    .asciz "gossip.add.t42_type0_existing_ret1"
n_o_g2:    .asciz "gossip.add.t42_type0_2"
n_o_w15:   .asciz "gossip.add.t42_weighted15"
n_o_cnt1b: .asciz "gossip.add.count1_after_existing"
n_o_a3:    .asciz "gossip.add.t42_type1_2"
n_o_w13:   .asciz "gossip.add.t42_weighted13"
n_o_a4:    .asciz "gossip.add.t42_type2_3"
n_o_w16:   .asciz "gossip.add.t42_weighted16"
n_o_a5:    .asciz "gossip.add.t42_type4_4"
n_o_w20:   .asciz "gossip.add.t42_weighted20"
n_o_g0v:   .asciz "gossip.add.t42_type0_value2"
n_o_g1v:   .asciz "gossip.add.t42_type1_value2"
n_o_g2v:   .asciz "gossip.add.t42_type2_value3"
n_o_g3v:   .asciz "gossip.add.t42_type3_value25"
n_o_g4v:   .asciz "gossip.add.t42_type4_value4"
n_o_pf098: .asciz "gossip.add.t42_price0_98"
n_o_find0: .asciz "gossip.add.t42_find_slot0"
n_o_finda: .asciz "gossip.add.absent_find_m1"

n_o_bad1:  .asciz "gossip.add.null_reject"
n_o_bad2:  .asciz "gossip.add.target_neg_reject"
n_o_bad3:  .asciz "gossip.add.type5_reject"
n_o_bad4:  .asciz "gossip.add.type_neg_reject"
n_o_bad5:  .asciz "gossip.add.amount0_reject"
n_o_bad6:  .asciz "gossip.add.amount1001_reject"
n_o_bad7:  .asciz "gossip.get.null_m1"
n_o_bad8:  .asciz "gossip.get.type5_m1"
n_o_bad9:  .asciz "gossip.get.type_neg_m1"
n_o_bad10: .asciz "gossip.get.absent0"
n_o_bad11: .asciz "gossip.weighted.absent0"
n_o_bad12: .asciz "gossip.weighted.null0"
n_o_cnt1c: .asciz "gossip.add.count1_after_invalid"

n_o_a42x:  .asciz "gossip.add.t42_type3_plus20"
n_o_post25: .asciz "gossip.add.t42_type3_after_plus20_25"
n_o_w120:  .asciz "gossip.add.t42_weighted120"
n_o_pf090: .asciz "gossip.add.t42_price_clamped0_90"
n_o_t7:    .asciz "gossip.add.t7_type0_200_new"
n_o_wm1000:.asciz "gossip.add.t7_weighted_m1000"
n_o_pf110: .asciz "gossip.add.t7_price_clamped1_10"
n_o_t8:    .asciz "gossip.add.t8_type0_50_new"
n_o_pf110b:.asciz "gossip.add.t8_price_clamped1_10"
n_o_t9:    .asciz "gossip.add.t9_type3_9_new"
n_o_w45:   .asciz "gossip.add.t9_weighted45"
n_o_pf0955:.asciz "gossip.add.t9_price0_955"
n_o_abs_pf:.asciz "gossip.price.absent1"
n_o_cnt4:  .asciz "gossip.add.count4"

# decay set
n_o_d_cre: .asciz "gossip.decay.create"
n_o_d_t1:  .asciz "gossip.decay.target1_new"
n_o_d_w0:  .asciz "gossip.decay.weighted_m450"
n_o_d_d1:  .asciz "gossip.decay.day1_changed5"
n_o_d_v0:  .asciz "gossip.decay.day1_type0_99"
n_o_d_v1:  .asciz "gossip.decay.day1_type1_48"
n_o_d_v2:  .asciz "gossip.decay.day1_type2_0"
n_o_d_v3:  .asciz "gossip.decay.day1_type3_0"
n_o_d_v4:  .asciz "gossip.decay.day1_type4_0"
n_o_d_w1:  .asciz "gossip.decay.day1_weighted_m543"
n_o_d_d2:  .asciz "gossip.decay.day2_changed1"
n_o_d_v0b: .asciz "gossip.decay.day2_type0_99"
n_o_d_v1b: .asciz "gossip.decay.day2_type1_46"
n_o_d_rm:  .asciz "gossip.decay.remove_target_ret1"
n_o_d_cnt0:.asciz "gossip.decay.remove_count0"
n_o_d_get0:.asciz "gossip.decay.remove_get0"
n_o_d_w0b: .asciz "gossip.decay.remove_weighted0"
n_o_d_pf1: .asciz "gossip.decay.remove_price1"
n_o_d_rm2: .asciz "gossip.decay.remove_again0"
n_o_n_cnt: .asciz "gossip.null.count_m1"
n_o_n_add: .asciz "gossip.null.add0"
n_o_n_get: .asciz "gossip.null.get_m1"
n_o_n_w:   .asciz "gossip.null.weighted0"
n_o_n_dec: .asciz "gossip.null.decay0"
n_o_n_rm:  .asciz "gossip.null.remove0"
n_o_n_pf:  .asciz "gossip.null.price1"

# capacity and serialization
n_o_c0:    .asciz "gossip.cap.t100_new"
n_o_c1:    .asciz "gossip.cap.t101_new"
n_o_c2:    .asciz "gossip.cap.t102_new"
n_o_c3:    .asciz "gossip.cap.t103_new"
n_o_c4:    .asciz "gossip.cap.t104_new"
n_o_c5:    .asciz "gossip.cap.t105_new"
n_o_c6:    .asciz "gossip.cap.t106_new"
n_o_c7:    .asciz "gossip.cap.t107_new"
n_o_c8:    .asciz "gossip.cap.t108_new"
n_o_c9:    .asciz "gossip.cap.t109_new"
n_o_c10:   .asciz "gossip.cap.t110_new"
n_o_c11:   .asciz "gossip.cap.t111_new"
n_o_cnt16: .asciz "gossip.cap.count16"
n_o_full:  .asciz "gossip.cap.t112_full_m1"
n_o_cnt16b:.asciz "gossip.cap.count16_after_full"
n_o_c_ex:  .asciz "gossip.cap.t100_existing_update_ret1"
n_o_c_val: .asciz "gossip.cap.t100_type2_2"
n_o_c_slot:.asciz "gossip.cap.t100_slot4"
n_o_ser:   .asciz "gossip.ser.len400"
n_o_mag:   .asciz "gossip.ser.magic"
n_o_sercap:.asciz "gossip.ser.cap399_reject"
n_o_sercn: .asciz "gossip.ser.null_sys_reject"
n_o_serno: .asciz "gossip.ser.null_out_reject"
n_o_de:    .asciz "gossip.deser.ok"
n_o_decnt: .asciz "gossip.deser.count16"
n_o_de_g3: .asciz "gossip.deser.t42_type3_25"
n_o_de_100:.asciz "gossip.deser.t100_type2_2"
n_o_de_w42: .asciz "gossip.deser.t42_weighted120"
n_o_de_pf42:.asciz "gossip.deser.t42_price0_90"
n_o_de_w7: .asciz "gossip.deser.t7_weighted_m1000"
n_o_de_pf7: .asciz "gossip.deser.t7_price1_10"
n_o_de_112:.asciz "gossip.deser.t112_absent0"
n_o_delen: .asciz "gossip.deser.len399_reject"
n_o_demag: .asciz "gossip.deser.bad_magic_reject"
n_o_demask:.asciz "gossip.deser.bad_mask_reject"
n_o_detneg:.asciz "gossip.deser.entry0_target_neg_reject"
n_o_devhi: .asciz "gossip.deser.entry0_value1001_reject"
n_o_devneg:.asciz "gossip.deser.entry0_value_neg_reject"
n_o_dev4hi:.asciz "gossip.deser.entry0_type4_1001_reject"
n_o_de0ok: .asciz "gossip.deser.empty_ok"
n_o_de0cnt:.asciz "gossip.deser.empty_count0"

.section .text

.type t15o_add, @function
# rdi=set, esi=target, edx=type, ecx=amount, r8d=expected, r9=name
t15o_add:
    push    rbx
    push    r12
    push    r13
    mov     rbx, r9
    mov     r12d, r8d
    call    gossip_add
    mov     edi, eax
    mov     esi, r12d
    mov     rdx, rbx
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

.type t15o_get, @function
# rdi=set, esi=target, edx=type, ecx=expected, r8=name
t15o_get:
    push    rbx
    push    r12
    mov     rbx, r8
    mov     r12d, ecx
    call    gossip_get
    mov     edi, eax
    mov     esi, r12d
    mov     rdx, rbx
    call    rt_check_eq
    pop     r12
    pop     rbx
    ret

.type t15o_w, @function
# rdi=set, esi=target, edx=expected, rcx=name
t15o_w:
    push    rbx
    push    r12
    mov     rbx, rcx
    mov     r12d, edx
    call    gossip_weighted_value
    mov     edi, eax
    mov     esi, r12d
    mov     rdx, rbx
    call    rt_check_eq
    pop     r12
    pop     rbx
    ret

.type t15o_pf, @function
# rdi=set, esi=target, xmm0=expected, rdx=name
t15o_pf:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdx
    movq    r12, xmm0
    call    gossip_price_factor
    movq    xmm1, r12
    subsd   xmm0, xmm1
    andpd   xmm0, xmmword ptr [rip + o_abs16]
    ucomisd xmm0, qword ptr [rip + o_tol]
    setbe   al
    setnp   cl
    and     al, cl
    movzx   edi, al
    mov     esi, 1
    mov     rdx, rbx
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

.type t15o_cnt, @function
# rdi=set, esi=expected, rdx=name
t15o_cnt:
    push    rbx
    push    r12
    mov     rbx, rdx
    mov     r12d, esi
    call    gossip_count
    mov     edi, eax
    mov     esi, r12d
    mov     rdx, rbx
    call    rt_check_eq
    pop     r12
    pop     rbx
    ret

.type t15o_dec, @function
# rdi=set, esi=expected, rdx=name
t15o_dec:
    push    rbx
    push    r12
    mov     rbx, rdx
    mov     r12d, esi
    call    gossip_decay_one_day
    mov     edi, eax
    mov     esi, r12d
    mov     rdx, rbx
    call    rt_check_eq
    pop     r12
    pop     rbx
    ret

# copy buf -> buf2 (400 bytes)
.type t15o_reset_buf2, @function
t15o_reset_buf2:
    lea     rdi, [rip + s15o_buf2]
    lea     rsi, [rip + s15o_buf]
    mov     edx, 400
    call    rt_memcpy
    ret

.type t15o_de_bad, @function
# rdi=name
t15o_de_bad:
    push    rbx
    mov     rbx, rdi
    lea     rdi, [rip + s15o_buf2]
    mov     esi, 400
    call    gossip_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    mov     rdx, rbx
    call    rt_check_eq
    pop     rbx
    ret

.global selftest15o_main
.type selftest15o_main, @function
selftest15o_main:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16

    call    gossip_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_o_cre]
    call    rt_check_eq
    mov     rdi, rbx
    call    gossip_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_o_cnt0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 42
    xor     edx, edx
    call    gossip_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_o_get0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 42
    call    gossip_weighted_value
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_o_w0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 42
    movsd   xmm0, qword ptr [rip + o_100]
    lea     rdx, [rip + n_o_pf1]
    call    t15o_pf
    mov     rdi, rbx
    mov     esi, 42
    call    gossip_remove_target
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_o_rm0]
    call    rt_check_eq

    # add gossip
    mov     rdi, rbx
    mov     esi, 42
    mov     edx, 3
    mov     ecx, 5
    mov     r8d, 2
    lea     r9, [rip + n_o_a1]
    call    t15o_add
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_o_cnt1]
    call    t15o_cnt
    mov     rdi, rbx
    mov     esi, 42
    mov     edx, 3
    mov     ecx, 5
    lea     r8, [rip + n_o_g1]
    call    t15o_get
    mov     rdi, rbx
    mov     esi, 42
    mov     edx, 25
    lea     rcx, [rip + n_o_w25]
    call    t15o_w
    mov     rdi, rbx
    mov     esi, 42
    movsd   xmm0, qword ptr [rip + o_0975]
    lea     rdx, [rip + n_o_pf0975]
    call    t15o_pf
    mov     rdi, rbx
    mov     esi, 42
    xor     edx, edx
    mov     ecx, 2
    mov     r8d, 1
    lea     r9, [rip + n_o_a2]
    call    t15o_add
    mov     rdi, rbx
    mov     esi, 42
    xor     edx, edx
    mov     ecx, 2
    lea     r8, [rip + n_o_g2]
    call    t15o_get
    mov     rdi, rbx
    mov     esi, 42
    mov     edx, 15
    lea     rcx, [rip + n_o_w15]
    call    t15o_w
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_o_cnt1b]
    call    t15o_cnt
    mov     rdi, rbx
    mov     esi, 42
    mov     edx, 1
    mov     ecx, 2
    mov     r8d, 1
    lea     r9, [rip + n_o_a3]
    call    t15o_add
    mov     rdi, rbx
    mov     esi, 42
    mov     edx, 13
    lea     rcx, [rip + n_o_w13]
    call    t15o_w
    mov     rdi, rbx
    mov     esi, 42
    mov     edx, 2
    mov     ecx, 3
    mov     r8d, 1
    lea     r9, [rip + n_o_a4]
    call    t15o_add
    mov     rdi, rbx
    mov     esi, 42
    mov     edx, 16
    lea     rcx, [rip + n_o_w16]
    call    t15o_w
    mov     rdi, rbx
    mov     esi, 42
    mov     edx, 4
    mov     ecx, 4
    mov     r8d, 1
    lea     r9, [rip + n_o_a5]
    call    t15o_add
    mov     rdi, rbx
    mov     esi, 42
    mov     edx, 20
    lea     rcx, [rip + n_o_w20]
    call    t15o_w
    mov     rdi, rbx
    mov     esi, 42
    xor     edx, edx
    mov     ecx, 2
    lea     r8, [rip + n_o_g0v]
    call    t15o_get
    mov     rdi, rbx
    mov     esi, 42
    mov     edx, 1
    mov     ecx, 2
    lea     r8, [rip + n_o_g1v]
    call    t15o_get
    mov     rdi, rbx
    mov     esi, 42
    mov     edx, 2
    mov     ecx, 3
    lea     r8, [rip + n_o_g2v]
    call    t15o_get
    mov     rdi, rbx
    mov     esi, 42
    mov     edx, 3
    mov     ecx, 5
    lea     r8, [rip + n_o_g3v]
    call    t15o_get
    mov     rdi, rbx
    mov     esi, 42
    mov     edx, 4
    mov     ecx, 4
    lea     r8, [rip + n_o_g4v]
    call    t15o_get
    mov     rdi, rbx
    mov     esi, 42
    movsd   xmm0, qword ptr [rip + o_098]
    lea     rdx, [rip + n_o_pf098]
    call    t15o_pf
    mov     rdi, rbx
    mov     esi, 42
    call    gossip_find_slot
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_o_find0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 999
    call    gossip_find_slot
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_o_finda]
    call    rt_check_eq

    # invalid calls
    xor     edi, edi
    mov     esi, 1
    xor     edx, edx
    mov     ecx, 1
    call    gossip_add
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_o_bad1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, -1
    xor     edx, edx
    mov     ecx, 1
    call    gossip_add
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_o_bad2]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 50
    mov     edx, 5
    mov     ecx, 1
    call    gossip_add
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_o_bad3]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 50
    mov     edx, -1
    mov     ecx, 1
    call    gossip_add
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_o_bad4]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 50
    xor     edx, edx
    xor     ecx, ecx
    call    gossip_add
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_o_bad5]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 50
    xor     edx, edx
    mov     ecx, 1001
    call    gossip_add
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_o_bad6]
    call    rt_check_eq
    xor     edi, edi
    mov     esi, 1
    xor     edx, edx
    call    gossip_get
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_o_bad7]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 42
    mov     edx, 5
    call    gossip_get
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_o_bad8]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 42
    mov     edx, -1
    call    gossip_get
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_o_bad9]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 999
    xor     edx, edx
    call    gossip_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_o_bad10]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 999
    call    gossip_weighted_value
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_o_bad11]
    call    rt_check_eq
    xor     edi, edi
    mov     esi, 999
    call    gossip_weighted_value
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_o_bad12]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_o_cnt1c]
    call    t15o_cnt

    # reputation clamp tests
    mov     rdi, rbx
    mov     esi, 42
    mov     edx, 3
    mov     ecx, 20
    mov     r8d, 1
    lea     r9, [rip + n_o_a42x]
    call    t15o_add
    mov     rdi, rbx
    mov     esi, 42
    mov     edx, 3
    mov     ecx, 25
    lea     r8, [rip + n_o_post25]
    call    t15o_get
    mov     rdi, rbx
    mov     esi, 42
    mov     edx, 120
    lea     rcx, [rip + n_o_w120]
    call    t15o_w
    mov     rdi, rbx
    mov     esi, 42
    movsd   xmm0, qword ptr [rip + o_090]
    lea     rdx, [rip + n_o_pf090]
    call    t15o_pf
    mov     rdi, rbx
    mov     esi, 7
    xor     edx, edx
    mov     ecx, 200
    mov     r8d, 2
    lea     r9, [rip + n_o_t7]
    call    t15o_add
    mov     rdi, rbx
    mov     esi, 7
    mov     edx, -1000
    lea     rcx, [rip + n_o_wm1000]
    call    t15o_w
    mov     rdi, rbx
    mov     esi, 7
    movsd   xmm0, qword ptr [rip + o_110]
    lea     rdx, [rip + n_o_pf110]
    call    t15o_pf
    mov     rdi, rbx
    mov     esi, 8
    xor     edx, edx
    mov     ecx, 50
    mov     r8d, 2
    lea     r9, [rip + n_o_t8]
    call    t15o_add
    mov     rdi, rbx
    mov     esi, 8
    movsd   xmm0, qword ptr [rip + o_110]
    lea     rdx, [rip + n_o_pf110b]
    call    t15o_pf
    mov     rdi, rbx
    mov     esi, 9
    mov     edx, 3
    mov     ecx, 9
    mov     r8d, 2
    lea     r9, [rip + n_o_t9]
    call    t15o_add
    mov     rdi, rbx
    mov     esi, 9
    mov     edx, 45
    lea     rcx, [rip + n_o_w45]
    call    t15o_w
    mov     rdi, rbx
    mov     esi, 9
    movsd   xmm0, qword ptr [rip + o_0955]
    lea     rdx, [rip + n_o_pf0955]
    call    t15o_pf
    mov     rdi, rbx
    mov     esi, 999
    movsd   xmm0, qword ptr [rip + o_100]
    lea     rdx, [rip + n_o_abs_pf]
    call    t15o_pf
    mov     rdi, rbx
    mov     esi, 4
    lea     rdx, [rip + n_o_cnt4]
    call    t15o_cnt

    # separate gossip set for decay
    call    gossip_create
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_o_d_cre]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    xor     edx, edx
    mov     ecx, 100
    mov     r8d, 2
    lea     r9, [rip + n_o_d_t1]
    call    t15o_add
    mov     rdi, r12
    mov     esi, 1
    mov     edx, 1
    mov     ecx, 50
    mov     r8d, 1
    lea     r9, [rip + n_o_d_t1]
    call    t15o_add
    mov     rdi, r12
    mov     esi, 1
    mov     edx, 2
    mov     ecx, 20
    mov     r8d, 1
    lea     r9, [rip + n_o_d_t1]
    call    t15o_add
    mov     rdi, r12
    mov     esi, 1
    mov     edx, 3
    mov     ecx, 10
    mov     r8d, 1
    lea     r9, [rip + n_o_d_t1]
    call    t15o_add
    mov     rdi, r12
    mov     esi, 1
    mov     edx, 4
    mov     ecx, 30
    mov     r8d, 1
    lea     r9, [rip + n_o_d_t1]
    call    t15o_add
    mov     rdi, r12
    mov     esi, 1
    mov     edx, -450
    lea     rcx, [rip + n_o_d_w0]
    call    t15o_w
    mov     rdi, r12
    mov     esi, 5
    lea     rdx, [rip + n_o_d_d1]
    call    t15o_dec
    mov     rdi, r12
    mov     esi, 1
    xor     edx, edx
    mov     ecx, 99
    lea     r8, [rip + n_o_d_v0]
    call    t15o_get
    mov     rdi, r12
    mov     esi, 1
    mov     edx, 1
    mov     ecx, 48
    lea     r8, [rip + n_o_d_v1]
    call    t15o_get
    mov     rdi, r12
    mov     esi, 1
    mov     edx, 2
    xor     ecx, ecx
    lea     r8, [rip + n_o_d_v2]
    call    t15o_get
    mov     rdi, r12
    mov     esi, 1
    mov     edx, 3
    xor     ecx, ecx
    lea     r8, [rip + n_o_d_v3]
    call    t15o_get
    mov     rdi, r12
    mov     esi, 1
    mov     edx, 4
    xor     ecx, ecx
    lea     r8, [rip + n_o_d_v4]
    call    t15o_get
    mov     rdi, r12
    mov     esi, 1
    mov     edx, -543
    lea     rcx, [rip + n_o_d_w1]
    call    t15o_w
    mov     rdi, r12
    mov     esi, 1
    lea     rdx, [rip + n_o_d_d2]
    call    t15o_dec
    mov     rdi, r12
    mov     esi, 1
    xor     edx, edx
    mov     ecx, 99
    lea     r8, [rip + n_o_d_v0b]
    call    t15o_get
    mov     rdi, r12
    mov     esi, 1
    mov     edx, 1
    mov     ecx, 46
    lea     r8, [rip + n_o_d_v1b]
    call    t15o_get
    mov     rdi, r12
    mov     esi, 1
    call    gossip_remove_target
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_o_d_rm]
    call    rt_check_eq
    mov     rdi, r12
    call    gossip_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_o_d_cnt0]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    xor     edx, edx
    call    gossip_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_o_d_get0]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    call    gossip_weighted_value
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_o_d_w0b]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    movsd   xmm0, qword ptr [rip + o_100]
    lea     rdx, [rip + n_o_d_pf1]
    call    t15o_pf
    mov     rdi, r12
    mov     esi, 1
    call    gossip_remove_target
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_o_d_rm2]
    call    rt_check_eq

    # null handling
    xor     edi, edi
    call    gossip_count
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_o_n_cnt]
    call    rt_check_eq
    xor     edi, edi
    mov     esi, 1
    xor     edx, edx
    mov     ecx, 1
    call    gossip_add
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_o_n_add]
    call    rt_check_eq
    xor     edi, edi
    mov     esi, 1
    xor     edx, edx
    call    gossip_get
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_o_n_get]
    call    rt_check_eq
    xor     edi, edi
    mov     esi, 1
    call    gossip_weighted_value
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_o_n_w]
    call    rt_check_eq
    xor     edi, edi
    call    gossip_decay_one_day
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_o_n_dec]
    call    rt_check_eq
    xor     edi, edi
    mov     esi, 1
    call    gossip_remove_target
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_o_n_rm]
    call    rt_check_eq
    xor     edi, edi
    mov     esi, 1
    movsd   xmm0, qword ptr [rip + o_100]
    lea     rdx, [rip + n_o_n_pf]
    call    t15o_pf

    # fill capacity: current rbx holds 42,7,8,9 (4 slots)
    mov     rdi, rbx
    mov     esi, 100
    mov     edx, 2
    mov     ecx, 1
    mov     r8d, 2
    lea     r9, [rip + n_o_c0]
    call    t15o_add
    mov     rdi, rbx
    mov     esi, 101
    mov     edx, 2
    mov     ecx, 1
    mov     r8d, 2
    lea     r9, [rip + n_o_c1]
    call    t15o_add
    mov     rdi, rbx
    mov     esi, 102
    mov     edx, 2
    mov     ecx, 1
    mov     r8d, 2
    lea     r9, [rip + n_o_c2]
    call    t15o_add
    mov     rdi, rbx
    mov     esi, 103
    mov     edx, 2
    mov     ecx, 1
    mov     r8d, 2
    lea     r9, [rip + n_o_c3]
    call    t15o_add
    mov     rdi, rbx
    mov     esi, 104
    mov     edx, 2
    mov     ecx, 1
    mov     r8d, 2
    lea     r9, [rip + n_o_c4]
    call    t15o_add
    mov     rdi, rbx
    mov     esi, 105
    mov     edx, 2
    mov     ecx, 1
    mov     r8d, 2
    lea     r9, [rip + n_o_c5]
    call    t15o_add
    mov     rdi, rbx
    mov     esi, 106
    mov     edx, 2
    mov     ecx, 1
    mov     r8d, 2
    lea     r9, [rip + n_o_c6]
    call    t15o_add
    mov     rdi, rbx
    mov     esi, 107
    mov     edx, 2
    mov     ecx, 1
    mov     r8d, 2
    lea     r9, [rip + n_o_c7]
    call    t15o_add
    mov     rdi, rbx
    mov     esi, 108
    mov     edx, 2
    mov     ecx, 1
    mov     r8d, 2
    lea     r9, [rip + n_o_c8]
    call    t15o_add
    mov     rdi, rbx
    mov     esi, 109
    mov     edx, 2
    mov     ecx, 1
    mov     r8d, 2
    lea     r9, [rip + n_o_c9]
    call    t15o_add
    mov     rdi, rbx
    mov     esi, 110
    mov     edx, 2
    mov     ecx, 1
    mov     r8d, 2
    lea     r9, [rip + n_o_c10]
    call    t15o_add
    mov     rdi, rbx
    mov     esi, 111
    mov     edx, 2
    mov     ecx, 1
    mov     r8d, 2
    lea     r9, [rip + n_o_c11]
    call    t15o_add
    mov     rdi, rbx
    mov     esi, 16
    lea     rdx, [rip + n_o_cnt16]
    call    t15o_cnt
    mov     rdi, rbx
    mov     esi, 112
    mov     edx, 2
    mov     ecx, 1
    mov     r8d, -1
    lea     r9, [rip + n_o_full]
    call    t15o_add
    mov     rdi, rbx
    mov     esi, 16
    lea     rdx, [rip + n_o_cnt16b]
    call    t15o_cnt
    mov     rdi, rbx
    mov     esi, 100
    mov     edx, 2
    mov     ecx, 1
    mov     r8d, 1
    lea     r9, [rip + n_o_c_ex]
    call    t15o_add
    mov     rdi, rbx
    mov     esi, 100
    mov     edx, 2
    mov     ecx, 2
    lea     r8, [rip + n_o_c_val]
    call    t15o_get
    mov     rdi, rbx
    mov     esi, 100
    call    gossip_find_slot
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_o_c_slot]
    call    rt_check_eq

    # serialize / deserialize
    mov     rdi, rbx
    lea     rsi, [rip + s15o_buf]
    mov     edx, 400
    call    gossip_serialize
    mov     edi, eax
    mov     esi, 400
    lea     rdx, [rip + n_o_ser]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15o_buf]
    mov     esi, 0x31505347
    lea     rdx, [rip + n_o_mag]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + s15o_buf]
    mov     edx, 399
    call    gossip_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_o_sercap]
    call    rt_check_eq
    xor     edi, edi
    lea     rsi, [rip + s15o_buf]
    mov     edx, 400
    call    gossip_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_o_sercn]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 400
    call    gossip_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_o_serno]
    call    rt_check_eq

    lea     rdi, [rip + s15o_buf]
    mov     esi, 400
    call    gossip_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_o_de]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 16
    lea     rdx, [rip + n_o_decnt]
    call    t15o_cnt
    mov     rdi, r12
    mov     esi, 42
    mov     edx, 3
    mov     ecx, 25
    lea     r8, [rip + n_o_de_g3]
    call    t15o_get
    mov     rdi, r12
    mov     esi, 100
    mov     edx, 2
    mov     ecx, 2
    lea     r8, [rip + n_o_de_100]
    call    t15o_get
    mov     rdi, r12
    mov     esi, 42
    mov     edx, 120
    lea     rcx, [rip + n_o_de_w42]
    call    t15o_w
    mov     rdi, r12
    mov     esi, 42
    movsd   xmm0, qword ptr [rip + o_090]
    lea     rdx, [rip + n_o_de_pf42]
    call    t15o_pf
    mov     rdi, r12
    mov     esi, 7
    mov     edx, -1000
    lea     rcx, [rip + n_o_de_w7]
    call    t15o_w
    mov     rdi, r12
    mov     esi, 7
    movsd   xmm0, qword ptr [rip + o_110]
    lea     rdx, [rip + n_o_de_pf7]
    call    t15o_pf
    mov     rdi, r12
    mov     esi, 112
    mov     edx, 2
    xor     ecx, ecx
    lea     r8, [rip + n_o_de_112]
    call    t15o_get

    # deserialize invalid
    lea     rdi, [rip + s15o_buf]
    mov     esi, 399
    call    gossip_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_o_delen]
    call    rt_check_eq
    call    t15o_reset_buf2
    mov     dword ptr [rip + s15o_buf2], 0x31505348
    lea     rdi, [rip + n_o_demag]
    call    t15o_de_bad
    call    t15o_reset_buf2
    mov     qword ptr [rip + s15o_buf2 + 8], 0x10000
    lea     rdi, [rip + n_o_demask]
    call    t15o_de_bad
    call    t15o_reset_buf2
    mov     dword ptr [rip + s15o_buf2 + 16], -1
    lea     rdi, [rip + n_o_detneg]
    call    t15o_de_bad
    call    t15o_reset_buf2
    mov     dword ptr [rip + s15o_buf2 + 20], 1001
    lea     rdi, [rip + n_o_devhi]
    call    t15o_de_bad
    call    t15o_reset_buf2
    mov     dword ptr [rip + s15o_buf2 + 20], -1
    lea     rdi, [rip + n_o_devneg]
    call    t15o_de_bad
    call    t15o_reset_buf2
    mov     dword ptr [rip + s15o_buf2 + 36], 1001
    lea     rdi, [rip + n_o_dev4hi]
    call    t15o_de_bad

    call    t15o_reset_buf2
    mov     qword ptr [rip + s15o_buf2 + 8], 0
    lea     rdi, [rip + s15o_buf2]
    mov     esi, 400
    call    gossip_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_o_de0ok]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 0
    lea     rdx, [rip + n_o_de0cnt]
    call    t15o_cnt

    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
