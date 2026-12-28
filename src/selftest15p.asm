.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 16 selftests: banner
# ---------------------------------------------------------------------------

.section .bss
.align 16
s15p_buf:  .skip 96
s15p_buf2: .skip 96

.section .rodata
n_p_cre:    .asciz "banner.create.nonnull"
n_p_cnt0:   .asciz "banner.create.count0"
n_p_base0:  .asciz "banner.create.base0"
n_p_lp0:    .asciz "banner.create.layer_pattern_m1"
n_p_lc0:    .asciz "banner.create.layer_color_m1"
n_p_sbn:    .asciz "banner.set_base.null0"
n_p_sbneg:  .asciz "banner.set_base.neg0"
n_p_sb16:   .asciz "banner.set_base.16_0"
n_p_sb0:    .asciz "banner.set_base.0_1"
n_p_baseb0: .asciz "banner.set_base.base0"
n_p_sb15:   .asciz "banner.set_base.15_1"
n_p_sb14:   .asciz "banner.set_base.14_1"
n_p_base14: .asciz "banner.set_base.base14"
n_p_apn:    .asciz "banner.add_pattern.null0"
n_p_apneg:  .asciz "banner.add_pattern.patneg0"
n_p_ap42:   .asciz "banner.add_pattern.pat42_0"
n_p_acneg:  .asciz "banner.add_pattern.colneg0"
n_p_ac16:   .asciz "banner.add_pattern.col16_0"
n_p_cnt0b:  .asciz "banner.add_pattern.invalid_count0"
n_p_ap0:    .asciz "banner.add_pattern.p0c1_ret1"
n_p_cnt1:   .asciz "banner.add_pattern.count1"
n_p_lp0b:   .asciz "banner.add_pattern.layer0_pat0"
n_p_lc0b:   .asciz "banner.add_pattern.layer0_col1"
n_p_ap41:   .asciz "banner.add_pattern.p41c15_ret1"
n_p_cnt2:   .asciz "banner.add_pattern.count2"
n_p_lp1:    .asciz "banner.add_pattern.layer1_pat41"
n_p_lc1:    .asciz "banner.add_pattern.layer1_col15"
n_p_lp2:    .asciz "banner.add_pattern.layer2_m1"
n_p_lc2:    .asciz "banner.add_pattern.layer2_col_m1"
n_p_cpn:    .asciz "banner.copy.null0"
n_p_cp1:    .asciz "banner.copy.ret1"
n_p_eq1:    .asciz "banner.copy.equals1"
n_p_eqb0:   .asciz "banner.copy.mutate_base_not_equal0"
n_p_eqb1:   .asciz "banner.copy.restore_base_equal1"
n_p_eqp0:   .asciz "banner.copy.mutate_pat_not_equal0"
n_p_eqp1:   .asciz "banner.copy.restore_pat_equal1"
n_p_clr:    .asciz "banner.clear.b2_count0"
n_p_clrb:   .asciz "banner.clear.b2_base0"
n_p_eqclr:  .asciz "banner.clear.not_equal1_to_0"
n_p_cp2:    .asciz "banner.copy.b2_from_b_ret1"
n_p_f2:     .asciz "banner.fill.p1c2_ret1"
n_p_f3:     .asciz "banner.fill.p2c3_ret1"
n_p_f4:     .asciz "banner.fill.p3c4_ret1"
n_p_f5:     .asciz "banner.fill.p4c5_ret1"
n_p_cnt6:   .asciz "banner.fill.count6"
n_p_full:   .asciz "banner.fill.seventh_ret0"
n_p_cnt6b:  .asciz "banner.fill.count6_still"
n_p_rm1:    .asciz "banner.remove_last.ret1"
n_p_cnt5:   .asciz "banner.remove_last.count5"
n_p_l4:     .asciz "banner.remove_last.layer4_pat4"
n_p_l4c:    .asciz "banner.remove_last.layer4_col5"
n_p_l5:     .asciz "banner.remove_last.layer5_m1"
n_p_re5:    .asciz "banner.remove_last.readd_p5c6_ret1"
n_p_cnt6c:  .asciz "banner.remove_last.count6_again"
n_p_l5b:    .asciz "banner.remove_last.layer5_pat5"
n_p_l5c:    .asciz "banner.remove_last.layer5_col6"
n_p_rm2:    .asciz "banner.remove_last.ret1_twice"
n_p_cnt5b:  .asciz "banner.remove_last.count5_after"
n_p_rm3:    .asciz "banner.remove_last.ret1_thrice"
n_p_cnt4:   .asciz "banner.remove_last.count4_final"
n_p_l3:     .asciz "banner.remove_last.layer3_pat2"
n_p_rm4:    .asciz "banner.remove_last.empty_ret0"
n_p_rmn:    .asciz "banner.remove_last.null0"
n_p_cn:     .asciz "banner.count.null_m1"
n_p_rgb0:   .asciz "banner.rgb.color0"
n_p_rgb1:   .asciz "banner.rgb.color1"
n_p_rgb7:   .asciz "banner.rgb.color7"
n_p_rgb14:  .asciz "banner.rgb.color14"
n_p_rgb15:  .asciz "banner.rgb.color15"
n_p_rgbneg: .asciz "banner.rgb.neg_m1"
n_p_rgb16:  .asciz "banner.rgb.16_m1"
n_p_sern:   .asciz "banner.ser.null_set0"
n_p_sero:   .asciz "banner.ser.null_out0"
n_p_sercap: .asciz "banner.ser.cap39_0"
n_p_ser:    .asciz "banner.ser.len40"
n_p_sermag: .asciz "banner.ser.magic"
n_p_serbase:.asciz "banner.ser.base14"
n_p_serlay: .asciz "banner.ser.layers4"
n_p_serl0:  .asciz "banner.ser.layer0_p0c1"
n_p_serl3:  .asciz "banner.ser.layer3_p2c3"
n_p_serpad: .asciz "banner.ser.entry4_zero"
n_p_deok:   .asciz "banner.deser.ok"
n_p_deeq:   .asciz "banner.deser.equals1"
n_p_decnt:  .asciz "banner.deser.count4"
n_p_debase: .asciz "banner.deser.base14"
n_p_del3:   .asciz "banner.deser.layer3_pat2"
n_p_del3c:  .asciz "banner.deser.layer3_col3"
n_p_del4:   .asciz "banner.deser.layer4_m1"
n_p_delen:  .asciz "banner.deser.len39_0"
n_p_demag:  .asciz "banner.deser.bad_magic0"
n_p_debase16:.asciz "banner.deser.base16_0"
n_p_delayers7:.asciz "banner.deser.layers7_0"
n_p_depat42:.asciz "banner.deser.pat42_0"
n_p_decol16:.asciz "banner.deser.col16_0"
n_p_deunused:.asciz "banner.deser.unused_bad_layer_ignored"
n_p_deunused_eq:.asciz "banner.deser.unused_bad_layer_equals1"

.section .text

# tail wrapper for a simple check: rdi=actual, esi=expected, rdx=name
.type t15p_chk, @function
t15p_chk:
    jmp     rt_check_eq

# rdi=ban, esi=pattern, edx=color, ecx=expected, r8=name
.type t15p_add, @function
t15p_add:
    push    rbx
    push    r12
    push    r13
    mov     rbx, r8
    mov     r12d, ecx
    call    banner_add_pattern
    mov     edi, eax
    mov     esi, r12d
    mov     rdx, rbx
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

# rdi=ban, esi=idx -> eax; compare with edx expected, name rcx
.type t15p_pat, @function
t15p_pat:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rcx
    mov     r12d, edx
    call    banner_layer_pattern
    mov     edi, eax
    mov     esi, r12d
    mov     rdx, rbx
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

.type t15p_col, @function
t15p_col:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rcx
    mov     r12d, edx
    call    banner_layer_color
    mov     edi, eax
    mov     esi, r12d
    mov     rdx, rbx
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

.global selftest15p_main
.type selftest15p_main, @function
selftest15p_main:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16

    call    banner_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_cre]
    call    t15p_chk
    mov     rdi, rbx
    call    banner_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_p_cnt0]
    call    t15p_chk
    mov     rdi, rbx
    call    banner_base
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_p_base0]
    call    t15p_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, -1
    lea     rcx, [rip + n_p_lp0]
    call    t15p_pat
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, -1
    lea     rcx, [rip + n_p_lc0]
    call    t15p_col

    # set_base validation
    xor     edi, edi
    mov     esi, 3
    call    banner_set_base
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_p_sbn]
    call    t15p_chk
    mov     rdi, rbx
    mov     esi, -1
    call    banner_set_base
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_p_sbneg]
    call    t15p_chk
    mov     rdi, rbx
    mov     esi, 16
    call    banner_set_base
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_p_sb16]
    call    t15p_chk
    mov     rdi, rbx
    xor     esi, esi
    call    banner_set_base
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_p_sb0]
    call    t15p_chk
    mov     rdi, rbx
    call    banner_base
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_p_baseb0]
    call    t15p_chk
    mov     rdi, rbx
    mov     esi, 15
    call    banner_set_base
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_p_sb15]
    call    t15p_chk
    mov     rdi, rbx
    mov     esi, 14
    call    banner_set_base
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_p_sb14]
    call    t15p_chk
    mov     rdi, rbx
    call    banner_base
    mov     edi, eax
    mov     esi, 14
    lea     rdx, [rip + n_p_base14]
    call    t15p_chk

    # add validation
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    call    banner_add_pattern
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_p_apn]
    call    t15p_chk
    mov     rdi, rbx
    mov     esi, -1
    xor     edx, edx
    call    banner_add_pattern
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_p_apneg]
    call    t15p_chk
    mov     rdi, rbx
    mov     esi, 42
    xor     edx, edx
    call    banner_add_pattern
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_p_ap42]
    call    t15p_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, -1
    call    banner_add_pattern
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_p_acneg]
    call    t15p_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 16
    call    banner_add_pattern
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_p_ac16]
    call    t15p_chk
    mov     rdi, rbx
    call    banner_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_p_cnt0b]
    call    t15p_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 1
    mov     ecx, 1
    lea     r8, [rip + n_p_ap0]
    call    t15p_add
    mov     rdi, rbx
    call    banner_count
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_p_cnt1]
    call    t15p_chk
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    lea     rcx, [rip + n_p_lp0b]
    call    t15p_pat
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 1
    lea     rcx, [rip + n_p_lc0b]
    call    t15p_col
    mov     rdi, rbx
    mov     esi, 41
    mov     edx, 15
    mov     ecx, 1
    lea     r8, [rip + n_p_ap41]
    call    t15p_add
    mov     rdi, rbx
    call    banner_count
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_p_cnt2]
    call    t15p_chk
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 41
    lea     rcx, [rip + n_p_lp1]
    call    t15p_pat
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 15
    lea     rcx, [rip + n_p_lc1]
    call    t15p_col
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, -1
    lea     rcx, [rip + n_p_lp2]
    call    t15p_pat
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, -1
    lea     rcx, [rip + n_p_lc2]
    call    t15p_col

    # copy / equals / clear
    call    banner_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    banner_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_p_cpn]
    call    t15p_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    banner_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_p_cp1]
    call    t15p_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    banner_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_p_eq1]
    call    t15p_chk
    mov     rdi, r12
    mov     esi, 15
    call    banner_set_base
    mov     rdi, r12
    mov     rsi, rbx
    call    banner_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_p_eqb0]
    call    t15p_chk
    mov     rdi, r12
    mov     esi, 14
    call    banner_set_base
    mov     rdi, r12
    mov     rsi, rbx
    call    banner_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_p_eqb1]
    call    t15p_chk
    # mutate b2 layer0 pattern to 40 using full copy from a crafted b? use b2 struct directly
    mov     word ptr [r12 + 8], 40
    mov     rdi, r12
    mov     rsi, rbx
    call    banner_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_p_eqp0]
    call    t15p_chk
    mov     word ptr [r12 + 8], 0
    mov     rdi, r12
    mov     rsi, rbx
    call    banner_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_p_eqp1]
    call    t15p_chk
    mov     rdi, r12
    call    banner_clear
    mov     rdi, r12
    call    banner_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_p_clr]
    call    t15p_chk
    mov     rdi, r12
    call    banner_base
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_p_clrb]
    call    t15p_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    banner_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_p_eqclr]
    call    t15p_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    banner_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_p_cp2]
    call    t15p_chk

    # fill layers to 6
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 2
    mov     ecx, 1
    lea     r8, [rip + n_p_f2]
    call    t15p_add
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 3
    mov     ecx, 1
    lea     r8, [rip + n_p_f3]
    call    t15p_add
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 4
    mov     ecx, 1
    lea     r8, [rip + n_p_f4]
    call    t15p_add
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 5
    mov     ecx, 1
    lea     r8, [rip + n_p_f5]
    call    t15p_add
    mov     rdi, rbx
    call    banner_count
    mov     edi, eax
    mov     esi, 6
    lea     rdx, [rip + n_p_cnt6]
    call    t15p_chk
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, 6
    mov     ecx, 0
    lea     r8, [rip + n_p_full]
    call    t15p_add
    mov     rdi, rbx
    call    banner_count
    mov     edi, eax
    mov     esi, 6
    lea     rdx, [rip + n_p_cnt6b]
    call    t15p_chk
    mov     rdi, rbx
    call    banner_remove_last
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_p_rm1]
    call    t15p_chk
    mov     rdi, rbx
    call    banner_count
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_p_cnt5]
    call    t15p_chk
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 3
    lea     rcx, [rip + n_p_l4]
    call    t15p_pat
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 4
    lea     rcx, [rip + n_p_l4c]
    call    t15p_col
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, -1
    lea     rcx, [rip + n_p_l5]
    call    t15p_pat
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, 6
    mov     ecx, 1
    lea     r8, [rip + n_p_re5]
    call    t15p_add
    mov     rdi, rbx
    call    banner_count
    mov     edi, eax
    mov     esi, 6
    lea     rdx, [rip + n_p_cnt6c]
    call    t15p_chk
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, 5
    lea     rcx, [rip + n_p_l5b]
    call    t15p_pat
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, 6
    lea     rcx, [rip + n_p_l5c]
    call    t15p_col
    mov     rdi, rbx
    call    banner_remove_last
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_p_rm2]
    call    t15p_chk
    mov     rdi, rbx
    call    banner_count
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_p_cnt5b]
    call    t15p_chk
    mov     rdi, rbx
    call    banner_remove_last
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_p_rm3]
    call    t15p_chk
    mov     rdi, rbx
    call    banner_count
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_p_cnt4]
    call    t15p_chk
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 2
    lea     rcx, [rip + n_p_l3]
    call    t15p_pat
    mov     rdi, r12
    call    banner_clear
    mov     rdi, r12
    call    banner_remove_last
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_p_rm4]
    call    t15p_chk
    xor     edi, edi
    call    banner_remove_last
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_p_rmn]
    call    t15p_chk
    xor     edi, edi
    call    banner_count
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_p_cn]
    call    t15p_chk

    # RGB palette
    xor     edi, edi
    call    banner_color_rgb
    mov     edi, eax
    mov     esi, 0xF9FFFE
    lea     rdx, [rip + n_p_rgb0]
    call    t15p_chk
    mov     edi, 1
    call    banner_color_rgb
    mov     edi, eax
    mov     esi, 0xF9801D
    lea     rdx, [rip + n_p_rgb1]
    call    t15p_chk
    mov     edi, 7
    call    banner_color_rgb
    mov     edi, eax
    mov     esi, 0x474F52
    lea     rdx, [rip + n_p_rgb7]
    call    t15p_chk
    mov     edi, 14
    call    banner_color_rgb
    mov     edi, eax
    mov     esi, 0xB02E26
    lea     rdx, [rip + n_p_rgb14]
    call    t15p_chk
    mov     edi, 15
    call    banner_color_rgb
    mov     edi, eax
    mov     esi, 0x1D1D21
    lea     rdx, [rip + n_p_rgb15]
    call    t15p_chk
    mov     edi, -1
    call    banner_color_rgb
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_p_rgbneg]
    call    t15p_chk
    mov     edi, 16
    call    banner_color_rgb
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_p_rgb16]
    call    t15p_chk

    # serialize
    xor     edi, edi
    lea     rsi, [rip + s15p_buf]
    mov     edx, 40
    call    banner_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_p_sern]
    call    t15p_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 40
    call    banner_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_p_sero]
    call    t15p_chk
    mov     rdi, rbx
    lea     rsi, [rip + s15p_buf]
    mov     edx, 39
    call    banner_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_p_sercap]
    call    t15p_chk
    mov     rdi, rbx
    lea     rsi, [rip + s15p_buf]
    mov     edx, 40
    call    banner_serialize
    mov     edi, eax
    mov     esi, 40
    lea     rdx, [rip + n_p_ser]
    call    t15p_chk
    mov     edi, dword ptr [rip + s15p_buf]
    mov     esi, 0x31524E42
    lea     rdx, [rip + n_p_sermag]
    call    t15p_chk
    mov     edi, dword ptr [rip + s15p_buf + 4]
    mov     esi, 14
    lea     rdx, [rip + n_p_serbase]
    call    t15p_chk
    mov     edi, dword ptr [rip + s15p_buf + 8]
    mov     esi, 4
    lea     rdx, [rip + n_p_serlay]
    call    t15p_chk
    mov     edi, dword ptr [rip + s15p_buf + 16]
    mov     esi, 0x00010000
    lea     rdx, [rip + n_p_serl0]
    call    t15p_chk
    mov     edi, dword ptr [rip + s15p_buf + 16 + 12]
    mov     esi, 0x00030002
    lea     rdx, [rip + n_p_serl3]
    call    t15p_chk
    mov     edi, dword ptr [rip + s15p_buf + 16 + 16]
    xor     esi, esi
    lea     rdx, [rip + n_p_serpad]
    call    t15p_chk

    # deserialize valid
    lea     rdi, [rip + s15p_buf]
    mov     esi, 40
    call    banner_deserialize
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_deok]
    call    t15p_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    banner_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_p_deeq]
    call    t15p_chk
    mov     rdi, r13
    call    banner_count
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_p_decnt]
    call    t15p_chk
    mov     rdi, r13
    call    banner_base
    mov     edi, eax
    mov     esi, 14
    lea     rdx, [rip + n_p_debase]
    call    t15p_chk
    mov     rdi, r13
    mov     esi, 3
    mov     edx, 2
    lea     rcx, [rip + n_p_del3]
    call    t15p_pat
    mov     rdi, r13
    mov     esi, 3
    mov     edx, 3
    lea     rcx, [rip + n_p_del3c]
    call    t15p_col
    mov     rdi, r13
    mov     esi, 4
    mov     edx, -1
    lea     rcx, [rip + n_p_del4]
    call    t15p_pat

    # deserialize invalid
    lea     rdi, [rip + s15p_buf]
    mov     esi, 39
    call    banner_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_delen]
    call    t15p_chk

    # helper macro-like blocks copy buf to buf2 and mutate
    lea     rdi, [rip + s15p_buf2]
    lea     rsi, [rip + s15p_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     dword ptr [rip + s15p_buf2], 0x31524E43
    lea     rdi, [rip + s15p_buf2]
    mov     esi, 40
    call    banner_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_demag]
    call    t15p_chk
    lea     rdi, [rip + s15p_buf2]
    lea     rsi, [rip + s15p_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     dword ptr [rip + s15p_buf2 + 4], 16
    lea     rdi, [rip + s15p_buf2]
    mov     esi, 40
    call    banner_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_debase16]
    call    t15p_chk
    lea     rdi, [rip + s15p_buf2]
    lea     rsi, [rip + s15p_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     dword ptr [rip + s15p_buf2 + 8], 7
    lea     rdi, [rip + s15p_buf2]
    mov     esi, 40
    call    banner_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_delayers7]
    call    t15p_chk
    lea     rdi, [rip + s15p_buf2]
    lea     rsi, [rip + s15p_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     word ptr [rip + s15p_buf2 + 16 + 4], 42
    lea     rdi, [rip + s15p_buf2]
    mov     esi, 40
    call    banner_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_depat42]
    call    t15p_chk
    lea     rdi, [rip + s15p_buf2]
    lea     rsi, [rip + s15p_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     byte ptr [rip + s15p_buf2 + 16 + 8 + 2], 16
    lea     rdi, [rip + s15p_buf2]
    mov     esi, 40
    call    banner_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_decol16]
    call    t15p_chk
    # garbage beyond layerCount must be ignored
    lea     rdi, [rip + s15p_buf2]
    lea     rsi, [rip + s15p_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     word ptr [rip + s15p_buf2 + 16 + 16], 999
    mov     byte ptr [rip + s15p_buf2 + 16 + 16 + 2], 99
    lea     rdi, [rip + s15p_buf2]
    mov     esi, 40
    call    banner_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_deunused]
    call    t15p_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    banner_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_p_deunused_eq]
    call    t15p_chk

    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
