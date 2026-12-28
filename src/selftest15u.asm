.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 21 selftests: cauldron
# ---------------------------------------------------------------------------

.section .bss
.align 16
s15u_buf:  .skip 64
s15u_buf2: .skip 64

.section .rodata
n_u_cre:    .asciz "cauldron.create.nonnull"
n_u_k0:     .asciz "cauldron.create.kind0"
n_u_l0:     .asciz "cauldron.create.level0"
n_u_c0:     .asciz "cauldron.create.color0"
n_u_swn:    .asciz "cauldron.set_water.null0"
n_u_sw0:    .asciz "cauldron.set_water.level0_0"
n_u_sw4:    .asciz "cauldron.set_water.level4_0"
n_u_sw2:    .asciz "cauldron.set_water.level2_ret1"
n_u_k1:     .asciz "cauldron.set_water.kind1"
n_u_l2:     .asciz "cauldron.set_water.level2"
n_u_sw3:    .asciz "cauldron.set_water.level3_ret1"
n_u_l3:     .asciz "cauldron.set_water.level3"
n_u_adn:    .asciz "cauldron.add_dye.null0"
n_u_adneg:  .asciz "cauldron.add_dye.neg0"
n_u_ad16:   .asciz "cauldron.add_dye.16_0"
n_u_ad5:    .asciz "cauldron.add_dye.color5_ret1"
n_u_k4:     .asciz "cauldron.add_dye.kind4"
n_u_l1:     .asciz "cauldron.add_dye.level1"
n_u_c5:     .asciz "cauldron.add_dye.color5"
n_u_swdye:  .asciz "cauldron.set_water.on_dye_0"
n_u_spdye:  .asciz "cauldron.set_powder.on_dye_0"
n_u_bfdye:  .asciz "cauldron.bottle_fill.on_dye_0"
n_u_bedy:   .asciz "cauldron.bottle_empty.on_dye_0"
n_u_drdy:   .asciz "cauldron.drain_one.on_dye_0"
n_u_em1:    .asciz "cauldron.empty.ret_on_b"
n_u_k0b:    .asciz "cauldron.empty.kind0"
n_u_lavn:   .asciz "cauldron.set_lava.null0"
n_u_lav1:   .asciz "cauldron.set_lava.empty_ret1"
n_u_k2:     .asciz "cauldron.set_lava.kind2"
n_u_ll1:    .asciz "cauldron.set_lava.level1"
n_u_lav2:   .asciz "cauldron.set_lava.already_lava_0"
n_u_swlav:  .asciz "cauldron.set_water.on_lava_0"
n_u_adlav:  .asciz "cauldron.add_dye.lava_0"
n_u_drlav:  .asciz "cauldron.drain_one.lava_0"
n_u_bflav:  .asciz "cauldron.bottle_fill.lava_0"
n_u_belav:  .asciz "cauldron.bottle_empty.lava_0"
n_u_lav3:   .asciz "cauldron.set_lava.again_after_empty_ret1"
n_u_lav3k:  .asciz "cauldron.set_lava.again_kind2"
n_u_em2:    .asciz "cauldron.empty.lava_ret"
n_u_spn:    .asciz "cauldron.set_powder.null0"
n_u_sp0:    .asciz "cauldron.set_powder.level0_0"
n_u_sp4:    .asciz "cauldron.set_powder.level4_0"
n_u_sp1:    .asciz "cauldron.set_powder.level1_ret1"
n_u_k3:     .asciz "cauldron.set_powder.kind3"
n_u_pl1:    .asciz "cauldron.set_powder.level1"
n_u_be1:    .asciz "cauldron.bottle_empty.powder_ret1"
n_u_pl2:    .asciz "cauldron.bottle_empty.powder_level2"
n_u_be2:    .asciz "cauldron.bottle_empty.powder_ret1_again"
n_u_pl3:    .asciz "cauldron.bottle_empty.powder_level3"
n_u_be0:    .asciz "cauldron.bottle_empty.powder_full_0"
n_u_pl3b:   .asciz "cauldron.bottle_empty.powder_level3_still"
n_u_bfpd:   .asciz "cauldron.bottle_fill.powder_0"
n_u_drp1:   .asciz "cauldron.drain_one.powder_ret1"
n_u_pl2b:   .asciz "cauldron.drain_one.powder_level2"
n_u_drp2:   .asciz "cauldron.drain_one.powder_ret1b"
n_u_pl1b:   .asciz "cauldron.drain_one.powder_level1"
n_u_drp3:   .asciz "cauldron.drain_one.powder_empty_ret1"
n_u_k0c:    .asciz "cauldron.drain_one.powder_empty_kind0"
n_u_drp0:   .asciz "cauldron.drain_one.empty_0"
n_u_sw1:    .asciz "cauldron.water.set1_ret1"
n_u_be_w1:  .asciz "cauldron.water.bottle_empty_ret1"
n_u_wl2:    .asciz "cauldron.water.level2"
n_u_bf_w1:  .asciz "cauldron.water.bottle_fill_ret1"
n_u_wl1:    .asciz "cauldron.water.level1"
n_u_bf_w2:  .asciz "cauldron.water.bottle_fill_last_ret1"
n_u_wk0:    .asciz "cauldron.water.bottle_fill_empties_kind0"
n_u_bf_w0:  .asciz "cauldron.water.bottle_fill_empty_0"
n_u_bgn:    .asciz "cauldron.bottle_fill.null_m1"
n_u_ben:    .asciz "cauldron.bottle_empty.null_m1"
n_u_drn:    .asciz "cauldron.drain_one.null_m1"
n_u_gn:     .asciz "cauldron.get_kind.null_m1"
n_u_ln:     .asciz "cauldron.get_level.null_m1"
n_u_cn:     .asciz "cauldron.get_color.null_m1"
n_u_prep:   .asciz "cauldron.dye_setup_ret1"
n_u_dye7:   .asciz "cauldron.dye.color7"
n_u_cpn:    .asciz "cauldron.copy.null0"
n_u_cp1:    .asciz "cauldron.copy.ret1"
n_u_eq1:    .asciz "cauldron.copy.equals1"
n_u_mut:    .asciz "cauldron.copy.mutate_empty_ret"
n_u_eq0:    .asciz "cauldron.copy.equals0"
n_u_cp2:    .asciz "cauldron.copy.recopy_ret1"
n_u_eq2:    .asciz "cauldron.copy.equals1_again"
n_u_clr:    .asciz "cauldron.clear.b2_kind0"
n_u_eqclr:  .asciz "cauldron.clear.not_equal0"
n_u_cp3:    .asciz "cauldron.copy.back_ret1"
n_u_ser_n:  .asciz "cauldron.ser.null_set0"
n_u_ser_o:  .asciz "cauldron.ser.null_out0"
n_u_ser_c:  .asciz "cauldron.ser.cap23_0"
n_u_ser:    .asciz "cauldron.ser.len24"
n_u_ser_m:  .asciz "cauldron.ser.magic"
n_u_ser_k:  .asciz "cauldron.ser.kind4"
n_u_ser_l:  .asciz "cauldron.ser.level1"
n_u_ser_c2: .asciz "cauldron.ser.color7"
n_u_ser_r:  .asciz "cauldron.ser.reserved0"
n_u_ser_bad:.asciz "cauldron.ser.invalid_water_color3_0"
n_u_deok:   .asciz "cauldron.deser.ok"
n_u_deeq:   .asciz "cauldron.deser.equals1"
n_u_dk4:    .asciz "cauldron.deser.kind4"
n_u_dl1:    .asciz "cauldron.deser.level1"
n_u_dc7:    .asciz "cauldron.deser.color7"
n_u_delen:  .asciz "cauldron.deser.len23_0"
n_u_demag:  .asciz "cauldron.deser.bad_magic0"
n_u_dek5:   .asciz "cauldron.deser.kind5_0"
n_u_dew0:   .asciz "cauldron.deser.water_level0_0"
n_u_dew4:   .asciz "cauldron.deser.water_level4_0"
n_u_dewc:   .asciz "cauldron.deser.water_color1_0"
n_u_dedye16:.asciz "cauldron.deser.dye_color16_0"
n_u_delav2: .asciz "cauldron.deser.lava_level2_0"

.section .text

.type t15u_chk, @function
t15u_chk:
    jmp     rt_check_eq

# rdi=obj, esi=expected, rdx=name, ecx=kind (0 kind,1 level,2 color)
.type t15u_get, @function
t15u_get:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdx
    mov     r12d, esi
    cmp     ecx, 0
    jne     .Lg1
    call    cauldron_get_kind
    jmp     .Lgcmp
.Lg1:
    cmp     ecx, 1
    jne     .Lg2
    call    cauldron_get_level
    jmp     .Lgcmp
.Lg2:
    call    cauldron_get_color
.Lgcmp:
    mov     edi, eax
    mov     esi, r12d
    mov     rdx, rbx
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

# rdi=obj, esi=expected, rdx=name -> compares cauldron_bottle_empty/fill? use plain helper:
.type t15u_ret, @function
# rdi=obj, esi=expected, rdx=name, ecx=fn (0 fill,1 empty,2 drain,3 set_lava)
t15u_ret:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdx
    mov     r12d, esi
    cmp     ecx, 0
    jne     .Lr1
    call    cauldron_bottle_fill
    jmp     .Lrcmp
.Lr1:
    cmp     ecx, 1
    jne     .Lr2
    call    cauldron_bottle_empty
    jmp     .Lrcmp
.Lr2:
    cmp     ecx, 2
    jne     .Lr3
    call    cauldron_drain_one
    jmp     .Lrcmp
.Lr3:
    call    cauldron_set_lava
.Lrcmp:
    mov     edi, eax
    mov     esi, r12d
    mov     rdx, rbx
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

.global selftest15u_main
.type selftest15u_main, @function
selftest15u_main:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16

    call    cauldron_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_u_cre]
    call    t15u_chk
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_u_k0]
    xor     ecx, ecx
    call    t15u_get
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_u_l0]
    mov     ecx, 1
    call    t15u_get
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_u_c0]
    mov     ecx, 2
    call    t15u_get

    # water validation and dye
    xor     edi, edi
    mov     esi, 2
    call    cauldron_set_water
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_u_swn]
    call    t15u_chk
    mov     rdi, rbx
    xor     esi, esi
    call    cauldron_set_water
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_u_sw0]
    call    t15u_chk
    mov     rdi, rbx
    mov     esi, 4
    call    cauldron_set_water
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_u_sw4]
    call    t15u_chk
    mov     rdi, rbx
    mov     esi, 2
    call    cauldron_set_water
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_u_sw2]
    call    t15u_chk
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_u_k1]
    xor     ecx, ecx
    call    t15u_get
    mov     rdi, rbx
    mov     esi, 2
    lea     rdx, [rip + n_u_l2]
    mov     ecx, 1
    call    t15u_get
    mov     rdi, rbx
    mov     esi, 3
    call    cauldron_set_water
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_u_sw3]
    call    t15u_chk
    mov     rdi, rbx
    mov     esi, 3
    lea     rdx, [rip + n_u_l3]
    mov     ecx, 1
    call    t15u_get
    xor     edi, edi
    mov     esi, 5
    call    cauldron_add_dye
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_u_adn]
    call    t15u_chk
    mov     rdi, rbx
    mov     esi, -1
    call    cauldron_add_dye
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_u_adneg]
    call    t15u_chk
    mov     rdi, rbx
    mov     esi, 16
    call    cauldron_add_dye
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_u_ad16]
    call    t15u_chk
    mov     rdi, rbx
    mov     esi, 5
    call    cauldron_add_dye
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_u_ad5]
    call    t15u_chk
    mov     rdi, rbx
    mov     esi, 4
    lea     rdx, [rip + n_u_k4]
    xor     ecx, ecx
    call    t15u_get
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_u_l1]
    mov     ecx, 1
    call    t15u_get
    mov     rdi, rbx
    mov     esi, 5
    lea     rdx, [rip + n_u_c5]
    mov     ecx, 2
    call    t15u_get
    mov     rdi, rbx
    mov     esi, 1
    call    cauldron_set_water
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_u_swdye]
    call    t15u_chk
    mov     rdi, rbx
    mov     esi, 1
    call    cauldron_set_powder_snow
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_u_spdye]
    call    t15u_chk
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_u_bfdye]
    xor     ecx, ecx
    call    t15u_ret
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_u_bedy]
    mov     ecx, 1
    call    t15u_ret
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_u_drdy]
    mov     ecx, 2
    call    t15u_ret
    mov     rdi, rbx
    call    cauldron_empty
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_u_k0b]
    xor     ecx, ecx
    call    t15u_get

    # lava
    xor     edi, edi
    lea     rdx, [rip + n_u_lavn]
    mov     ecx, 3
    call    t15u_ret
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_u_lav1]
    mov     ecx, 3
    call    t15u_ret
    mov     rdi, rbx
    mov     esi, 2
    lea     rdx, [rip + n_u_k2]
    xor     ecx, ecx
    call    t15u_get
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_u_ll1]
    mov     ecx, 1
    call    t15u_get
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_u_lav2]
    mov     ecx, 3
    call    t15u_ret
    mov     rdi, rbx
    mov     esi, 1
    call    cauldron_set_water
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_u_swlav]
    call    t15u_chk
    mov     rdi, rbx
    mov     esi, 5
    call    cauldron_add_dye
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_u_adlav]
    call    t15u_chk
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_u_drlav]
    mov     ecx, 2
    call    t15u_ret
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_u_bflav]
    xor     ecx, ecx
    call    t15u_ret
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_u_belav]
    mov     ecx, 1
    call    t15u_ret
    mov     rdi, rbx
    call    cauldron_empty
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_u_lav3]
    mov     ecx, 3
    call    t15u_ret
    mov     rdi, rbx
    mov     esi, 2
    lea     rdx, [rip + n_u_lav3k]
    xor     ecx, ecx
    call    t15u_get
    mov     rdi, rbx
    call    cauldron_empty

    # powder snow and bottle/drain
    xor     edi, edi
    mov     esi, 1
    call    cauldron_set_powder_snow
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_u_spn]
    call    t15u_chk
    mov     rdi, rbx
    xor     esi, esi
    call    cauldron_set_powder_snow
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_u_sp0]
    call    t15u_chk
    mov     rdi, rbx
    mov     esi, 4
    call    cauldron_set_powder_snow
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_u_sp4]
    call    t15u_chk
    mov     rdi, rbx
    mov     esi, 1
    call    cauldron_set_powder_snow
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_u_sp1]
    call    t15u_chk
    mov     rdi, rbx
    mov     esi, 3
    lea     rdx, [rip + n_u_k3]
    xor     ecx, ecx
    call    t15u_get
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_u_pl1]
    mov     ecx, 1
    call    t15u_get
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_u_be1]
    mov     ecx, 1
    call    t15u_ret
    mov     rdi, rbx
    mov     esi, 2
    lea     rdx, [rip + n_u_pl2]
    mov     ecx, 1
    call    t15u_get
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_u_be2]
    mov     ecx, 1
    call    t15u_ret
    mov     rdi, rbx
    mov     esi, 3
    lea     rdx, [rip + n_u_pl3]
    mov     ecx, 1
    call    t15u_get
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_u_be0]
    mov     ecx, 1
    call    t15u_ret
    mov     rdi, rbx
    mov     esi, 3
    lea     rdx, [rip + n_u_pl3b]
    mov     ecx, 1
    call    t15u_get
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_u_bfpd]
    xor     ecx, ecx
    call    t15u_ret
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_u_drp1]
    mov     ecx, 2
    call    t15u_ret
    mov     rdi, rbx
    mov     esi, 2
    lea     rdx, [rip + n_u_pl2b]
    mov     ecx, 1
    call    t15u_get
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_u_drp2]
    mov     ecx, 2
    call    t15u_ret
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_u_pl1b]
    mov     ecx, 1
    call    t15u_get
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_u_drp3]
    mov     ecx, 2
    call    t15u_ret
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_u_k0c]
    xor     ecx, ecx
    call    t15u_get
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_u_drp0]
    mov     ecx, 2
    call    t15u_ret

    # water bottle fill/empty
    mov     rdi, rbx
    mov     esi, 1
    call    cauldron_set_water
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_u_sw1]
    call    t15u_chk
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_u_be_w1]
    mov     ecx, 1
    call    t15u_ret
    mov     rdi, rbx
    mov     esi, 2
    lea     rdx, [rip + n_u_wl2]
    mov     ecx, 1
    call    t15u_get
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_u_bf_w1]
    xor     ecx, ecx
    call    t15u_ret
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_u_wl1]
    mov     ecx, 1
    call    t15u_get
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_u_bf_w2]
    xor     ecx, ecx
    call    t15u_ret
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_u_wk0]
    xor     ecx, ecx
    call    t15u_get
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_u_bf_w0]
    xor     ecx, ecx
    call    t15u_ret

    # null helpers
    xor     edi, edi
    lea     rdx, [rip + n_u_bgn]
    mov     ecx, 0
    mov     esi, -1
    call    t15u_ret
    xor     edi, edi
    lea     rdx, [rip + n_u_ben]
    mov     ecx, 1
    mov     esi, -1
    call    t15u_ret
    xor     edi, edi
    lea     rdx, [rip + n_u_drn]
    mov     ecx, 2
    mov     esi, -1
    call    t15u_ret
    xor     edi, edi
    call    cauldron_get_kind
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_u_gn]
    call    t15u_chk
    xor     edi, edi
    call    cauldron_get_level
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_u_ln]
    call    t15u_chk
    xor     edi, edi
    call    cauldron_get_color
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_u_cn]
    call    t15u_chk

    # prepare dye color7
    mov     rdi, rbx
    mov     esi, 2
    call    cauldron_set_water
    mov     rdi, rbx
    mov     esi, 7
    call    cauldron_add_dye
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_u_prep]
    call    t15u_chk
    mov     rdi, rbx
    mov     esi, 7
    lea     rdx, [rip + n_u_dye7]
    mov     ecx, 2
    call    t15u_get

    # copy/equals/clear
    call    cauldron_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    cauldron_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_u_cpn]
    call    t15u_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    cauldron_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_u_cp1]
    call    t15u_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    cauldron_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_u_eq1]
    call    t15u_chk
    mov     rdi, r12
    call    cauldron_empty
    mov     rdi, r12
    mov     rsi, rbx
    call    cauldron_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_u_eq0]
    call    t15u_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    cauldron_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_u_cp2]
    call    t15u_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    cauldron_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_u_eq2]
    call    t15u_chk
    mov     rdi, r12
    call    cauldron_clear
    mov     rdi, r12
    xor     esi, esi
    lea     rdx, [rip + n_u_clr]
    xor     ecx, ecx
    call    t15u_get
    mov     rdi, r12
    mov     rsi, rbx
    call    cauldron_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_u_eqclr]
    call    t15u_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    cauldron_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_u_cp3]
    call    t15u_chk

    # serialize (dye kind4 level1 color7)
    xor     edi, edi
    lea     rsi, [rip + s15u_buf]
    mov     edx, 24
    call    cauldron_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_u_ser_n]
    call    t15u_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 24
    call    cauldron_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_u_ser_o]
    call    t15u_chk
    mov     rdi, rbx
    lea     rsi, [rip + s15u_buf]
    mov     edx, 23
    call    cauldron_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_u_ser_c]
    call    t15u_chk
    mov     rdi, rbx
    lea     rsi, [rip + s15u_buf]
    mov     edx, 24
    call    cauldron_serialize
    mov     edi, eax
    mov     esi, 24
    lea     rdx, [rip + n_u_ser]
    call    t15u_chk
    mov     edi, dword ptr [rip + s15u_buf]
    mov     esi, 0x31444C43
    lea     rdx, [rip + n_u_ser_m]
    call    t15u_chk
    mov     edi, dword ptr [rip + s15u_buf + 4]
    mov     esi, 4
    lea     rdx, [rip + n_u_ser_k]
    call    t15u_chk
    mov     edi, dword ptr [rip + s15u_buf + 8]
    mov     esi, 1
    lea     rdx, [rip + n_u_ser_l]
    call    t15u_chk
    mov     edi, dword ptr [rip + s15u_buf + 12]
    mov     esi, 7
    lea     rdx, [rip + n_u_ser_c2]
    call    t15u_chk
    mov     edi, dword ptr [rip + s15u_buf + 16]
    xor     esi, esi
    lea     rdx, [rip + n_u_ser_r]
    call    t15u_chk
    call    cauldron_create
    mov     r13, rax
    mov     rdi, r13
    mov     esi, 1
    call    cauldron_set_water
    mov     dword ptr [r13 + 8], 3
    mov     rdi, r13
    lea     rsi, [rip + s15u_buf2]
    mov     edx, 24
    call    cauldron_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_u_ser_bad]
    call    t15u_chk

    # deserialize valid
    lea     rdi, [rip + s15u_buf]
    mov     esi, 24
    call    cauldron_deserialize
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_u_deok]
    call    t15u_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    cauldron_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_u_deeq]
    call    t15u_chk
    mov     rdi, r13
    mov     esi, 4
    lea     rdx, [rip + n_u_dk4]
    xor     ecx, ecx
    call    t15u_get
    mov     rdi, r13
    mov     esi, 1
    lea     rdx, [rip + n_u_dl1]
    mov     ecx, 1
    call    t15u_get
    mov     rdi, r13
    mov     esi, 7
    lea     rdx, [rip + n_u_dc7]
    mov     ecx, 2
    call    t15u_get

    # invalid deserialize
    lea     rdi, [rip + s15u_buf]
    mov     esi, 23
    call    cauldron_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_u_delen]
    call    t15u_chk
    lea     rdi, [rip + s15u_buf2]
    lea     rsi, [rip + s15u_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s15u_buf2], 0x31444C44
    lea     rdi, [rip + s15u_buf2]
    mov     esi, 24
    call    cauldron_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_u_demag]
    call    t15u_chk
    lea     rdi, [rip + s15u_buf2]
    lea     rsi, [rip + s15u_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s15u_buf2 + 4], 5
    lea     rdi, [rip + s15u_buf2]
    mov     esi, 24
    call    cauldron_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_u_dek5]
    call    t15u_chk
    lea     rdi, [rip + s15u_buf2]
    lea     rsi, [rip + s15u_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s15u_buf2 + 4], 1
    mov     dword ptr [rip + s15u_buf2 + 12], 0
    mov     dword ptr [rip + s15u_buf2 + 8], 0
    lea     rdi, [rip + s15u_buf2]
    mov     esi, 24
    call    cauldron_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_u_dew0]
    call    t15u_chk
    lea     rdi, [rip + s15u_buf2]
    lea     rsi, [rip + s15u_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s15u_buf2 + 4], 1
    mov     dword ptr [rip + s15u_buf2 + 8], 4
    mov     dword ptr [rip + s15u_buf2 + 12], 0
    lea     rdi, [rip + s15u_buf2]
    mov     esi, 24
    call    cauldron_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_u_dew4]
    call    t15u_chk
    lea     rdi, [rip + s15u_buf2]
    lea     rsi, [rip + s15u_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s15u_buf2 + 4], 1
    mov     dword ptr [rip + s15u_buf2 + 8], 2
    mov     dword ptr [rip + s15u_buf2 + 12], 1
    lea     rdi, [rip + s15u_buf2]
    mov     esi, 24
    call    cauldron_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_u_dewc]
    call    t15u_chk
    lea     rdi, [rip + s15u_buf2]
    lea     rsi, [rip + s15u_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s15u_buf2 + 12], 16
    lea     rdi, [rip + s15u_buf2]
    mov     esi, 24
    call    cauldron_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_u_dedye16]
    call    t15u_chk
    lea     rdi, [rip + s15u_buf2]
    lea     rsi, [rip + s15u_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s15u_buf2 + 4], 2
    mov     dword ptr [rip + s15u_buf2 + 8], 2
    mov     dword ptr [rip + s15u_buf2 + 12], 0
    lea     rdi, [rip + s15u_buf2]
    mov     esi, 24
    call    cauldron_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_u_delav2]
    call    t15u_chk

    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
