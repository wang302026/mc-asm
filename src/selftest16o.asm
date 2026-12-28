.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 16 batch O selftests:
#   amethyst_cluster, pointed_dripstone, sweet_berry_bush, lightning_rod
# ---------------------------------------------------------------------------

.macro OCHK lbl, val
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16o_chk
.endm

.section .bss
.align 16
s16o_buf:  .skip 64
s16o_buf2: .skip 64

.section .rodata
# amethyst_cluster
n_a_crn:   .asciz "amethyst.create.neg1_null"
n_a_cr4:   .asciz "amethyst.create.stage4_null"
n_a_crw:   .asciz "amethyst.create.wl2_null"
n_a_cre:   .asciz "amethyst.create.nonnull"
n_a_s2:    .asciz "amethyst.create.stage2"
n_a_w1:    .asciz "amethyst.create.waterlogged1"
n_a_cl0:   .asciz "amethyst.create.cluster0"
n_a_gr:    .asciz "amethyst.grow.cluster1"
n_a_s3:    .asciz "amethyst.grow.stage3"
n_a_cl1:   .asciz "amethyst.grow.cluster1b"
n_a_gr2:   .asciz "amethyst.grow.again0"
n_a_sw0:   .asciz "amethyst.set_waterlogged.0_1"
n_a_sw0b:  .asciz "amethyst.set_waterlogged.changed0"
n_a_sw0c:  .asciz "amethyst.set_waterlogged.again0"
n_a_sw2:   .asciz "amethyst.set_waterlogged.2_invalid"
n_a_rs:    .asciz "amethyst.reset.1"
n_a_rs0:   .asciz "amethyst.reset.zero"
n_a_gn:    .asciz "amethyst.gets.null_m1"
n_a_bn:    .asciz "amethyst.flags.null0"
n_a_grn:   .asciz "amethyst.grow.null0"
n_a_swn:   .asciz "amethyst.set_waterlogged.null0"
n_a_rsn:   .asciz "amethyst.reset.null0"
n_a_cpn:   .asciz "amethyst.copy.null0"
n_a_cp:    .asciz "amethyst.copy.1"
n_a_eq:    .asciz "amethyst.copy.equals1"
n_a_eq0:   .asciz "amethyst.mutated.equals0"
n_a_cp2:   .asciz "amethyst.copy.restore1"
n_a_sern:  .asciz "amethyst.ser.null0"
n_a_serc:  .asciz "amethyst.ser.cap23_0"
n_a_ser:   .asciz "amethyst.ser.len24"
n_a_serm:  .asciz "amethyst.ser.magic"
n_a_sers:  .asciz "amethyst.ser.stage2"
n_a_serw:  .asciz "amethyst.ser.wl1"
n_a_serr1: .asciz "amethyst.ser.res12_0"
n_a_serr2: .asciz "amethyst.ser.res16_0"
n_a_serr3: .asciz "amethyst.ser.res20_0"
n_a_serb1: .asciz "amethyst.ser.stage4_0"
n_a_serb2: .asciz "amethyst.ser.wl2_0"
n_a_den:   .asciz "amethyst.deser.len23_0"
n_a_dem:   .asciz "amethyst.deser.bad_magic0"
n_a_de:    .asciz "amethyst.deser.ok"
n_a_deeq:  .asciz "amethyst.deser.equals1"
n_a_deb1:  .asciz "amethyst.deser.stage4_0"
n_a_deb2:  .asciz "amethyst.deser.wl2_0"
n_a_clr:   .asciz "amethyst.clear.resets"

# pointed_dripstone
n_p_cr5:   .asciz "dripstone.create.tip5_null"
n_p_crw:   .asciz "dripstone.create.wl2_null"
n_p_cre:   .asciz "dripstone.create.nonnull"
n_p_t1:    .asciz "dripstone.create.tip1"
n_p_w1:    .asciz "dripstone.create.wl1"
n_p_full0: .asciz "dripstone.create.full0"
n_p_drip0: .asciz "dripstone.create.tipdrip0"
n_p_dr:    .asciz "dripstone.drip.reach_tip0_1"
n_p_t0:    .asciz "dripstone.drip.tip0"
n_p_drip1: .asciz "dripstone.drip.tipdrip1"
n_p_dr2:   .asciz "dripstone.drip.tip0_again0"
n_p_gr1:   .asciz "dripstone.grow.1"
n_p_t1b:   .asciz "dripstone.grow.tip1"
n_p_gr2:   .asciz "dripstone.grow.tip2"
n_p_gr3:   .asciz "dripstone.grow.tip3"
n_p_gr4:   .asciz "dripstone.grow.tip4"
n_p_full1: .asciz "dripstone.grow.full1"
n_p_gr5:   .asciz "dripstone.grow.full_again0"
n_p_sw0:   .asciz "dripstone.waterlogged.0_1"
n_p_sw0a:  .asciz "dripstone.waterlogged.wl0"
n_p_sw0b:  .asciz "dripstone.waterlogged.again0"
n_p_sw2:   .asciz "dripstone.waterlogged.2_invalid"
n_p_rs:    .asciz "dripstone.reset.1"
n_p_rs0:   .asciz "dripstone.reset.zero"
n_p_gn:    .asciz "dripstone.gets.null_m1"
n_p_bn:    .asciz "dripstone.flags.null0"
n_p_grn:   .asciz "dripstone.grow.null0"
n_p_drn:   .asciz "dripstone.drip.null_m1"
n_p_swn:   .asciz "dripstone.set_waterlogged.null0"
n_p_rsn:   .asciz "dripstone.reset.null0"
n_p_cpn:   .asciz "dripstone.copy.null0"
n_p_cp:    .asciz "dripstone.copy.1"
n_p_eq:    .asciz "dripstone.copy.equals1"
n_p_eq0:   .asciz "dripstone.mutated.equals0"
n_p_cp2:   .asciz "dripstone.copy.restore1"
n_p_sern:  .asciz "dripstone.ser.null0"
n_p_serc:  .asciz "dripstone.ser.cap23_0"
n_p_ser:   .asciz "dripstone.ser.len24"
n_p_serm:  .asciz "dripstone.ser.magic"
n_p_sert:  .asciz "dripstone.ser.tip3"
n_p_serw:  .asciz "dripstone.ser.wl0"
n_p_serr1: .asciz "dripstone.ser.res12_0"
n_p_serr2: .asciz "dripstone.ser.res16_0"
n_p_serr3: .asciz "dripstone.ser.res20_0"
n_p_serb1: .asciz "dripstone.ser.tip5_0"
n_p_serb2: .asciz "dripstone.ser.wl2_0"
n_p_den:   .asciz "dripstone.deser.len23_0"
n_p_dem:   .asciz "dripstone.deser.bad_magic0"
n_p_de:    .asciz "dripstone.deser.ok"
n_p_deeq:  .asciz "dripstone.deser.equals1"
n_p_deb1:  .asciz "dripstone.deser.tip5_0"
n_p_deb2:  .asciz "dripstone.deser.wl2_0"
n_p_clr:   .asciz "dripstone.clear.resets"

# sweet_berry_bush
n_b_cre:   .asciz "berry.create.nonnull"
n_b_a0:    .asciz "berry.create.age0"
n_b_p0:    .asciz "berry.create.picked0"
n_b_r0:    .asciz "berry.create.ripe0"
n_b_g1:    .asciz "berry.grow.1"
n_b_a1:    .asciz "berry.grow.age1"
n_b_g2:    .asciz "berry.grow2.age2"
n_b_g3:    .asciz "berry.grow3.age3"
n_b_r1:    .asciz "berry.grow.ripe1"
n_b_g4:    .asciz "berry.grow.ripe_again0"
n_b_hr:    .asciz "berry.harvest.1"
n_b_ah1:   .asciz "berry.harvest.age1"
n_b_hp1:   .asciz "berry.harvest.picked1"
n_b_r0b:   .asciz "berry.harvest.ripe0"
n_b_hr2:   .asciz "berry.harvest.again0"
n_b_rst:   .asciz "berry.reset.1"
n_b_rs0:   .asciz "berry.reset.zero"
n_b_gn:    .asciz "berry.get_age.null_m1"
n_b_pn:    .asciz "berry.flags.null0"
n_b_grn:   .asciz "berry.grow.null0"
n_b_hrn:   .asciz "berry.harvest.null0"
n_b_rsn:   .asciz "berry.reset.null0"
n_b_cpn:   .asciz "berry.copy.null0"
n_b_cp:    .asciz "berry.copy.1"
n_b_eq:    .asciz "berry.copy.equals1"
n_b_eq0:   .asciz "berry.mutated.equals0"
n_b_cp2:   .asciz "berry.copy.restore1"
n_b_sern:  .asciz "berry.ser.null0"
n_b_serc:  .asciz "berry.ser.cap23_0"
n_b_ser:   .asciz "berry.ser.len24"
n_b_serm:  .asciz "berry.ser.magic"
n_b_sera:  .asciz "berry.ser.age1"
n_b_serp:  .asciz "berry.ser.picked1"
n_b_serr1: .asciz "berry.ser.res12_0"
n_b_serr2: .asciz "berry.ser.res16_0"
n_b_serr3: .asciz "berry.ser.res20_0"
n_b_serb1: .asciz "berry.ser.age4_0"
n_b_serb2: .asciz "berry.ser.picked2_0"
n_b_den:   .asciz "berry.deser.len23_0"
n_b_dem:   .asciz "berry.deser.bad_magic0"
n_b_de:    .asciz "berry.deser.ok"
n_b_deeq:  .asciz "berry.deser.equals1"
n_b_deb1:  .asciz "berry.deser.age4_0"
n_b_deb2:  .asciz "berry.deser.picked2_0"
n_b_clr:   .asciz "berry.clear.resets"

# lightning_rod
n_r_cre:   .asciz "rod.create.nonnull"
n_r_p0:    .asciz "rod.create.powered0"
n_r_c0:    .asciz "rod.create.cooldown0"
n_r_st:    .asciz "rod.strike.1"
n_r_p1:    .asciz "rod.strike.powered1"
n_r_c200:  .asciz "rod.strike.cooldown200"
n_r_st2:   .asciz "rod.strike.again0"
n_r_tk199: .asciz "rod.tick199.cooldown_0"
n_r_c1:    .asciz "rod.tick199.cooldown1"
n_r_p1b:   .asciz "rod.tick199.still_powered1"
n_r_tk200: .asciz "rod.tick200.end1"
n_r_p0b:   .asciz "rod.tick200.powered0"
n_r_c0b:   .asciz "rod.tick200.cooldown0"
n_r_tk201: .asciz "rod.tick201.idle0"
n_r_st3:   .asciz "rod.strike.again_after_cooldown1"
n_r_rs:    .asciz "rod.reset.1"
n_r_rs0:   .asciz "rod.reset.zero"
n_r_gn:    .asciz "rod.get_cooldown.null_m1"
n_r_pn:    .asciz "rod.get_powered.null0"
n_r_stn:   .asciz "rod.strike.null0"
n_r_tkn:   .asciz "rod.tick.null_m1"
n_r_rsn:   .asciz "rod.reset.null0"
n_r_cpn:   .asciz "rod.copy.null0"
n_r_cp:    .asciz "rod.copy.1"
n_r_eq:    .asciz "rod.copy.equals1"
n_r_eq0:   .asciz "rod.mutated.equals0"
n_r_cp2:   .asciz "rod.copy.restore1"
n_r_sern:  .asciz "rod.ser.null0"
n_r_serc:  .asciz "rod.ser.cap23_0"
n_r_ser:   .asciz "rod.ser.len24"
n_r_serm:  .asciz "rod.ser.magic"
n_r_serp:  .asciz "rod.ser.powered1"
n_r_serc2: .asciz "rod.ser.cooldown200"
n_r_serr1: .asciz "rod.ser.res12_0"
n_r_serr2: .asciz "rod.ser.res16_0"
n_r_serr3: .asciz "rod.ser.res20_0"
n_r_serb1: .asciz "rod.ser.powered2_0"
n_r_serb2: .asciz "rod.ser.powered1_cooldown0_0"
n_r_serb3: .asciz "rod.ser.powered0_cooldown5_0"
n_r_den:   .asciz "rod.deser.len23_0"
n_r_dem:   .asciz "rod.deser.bad_magic0"
n_r_de:    .asciz "rod.deser.ok"
n_r_deeq:  .asciz "rod.deser.equals1"
n_r_deb1:  .asciz "rod.deser.powered2_0"
n_r_deb2:  .asciz "rod.deser.powered1_cooldown0_0"
n_r_deb3:  .asciz "rod.deser.powered0_cooldown5_0"
n_r_clr:   .asciz "rod.clear.resets"

.section .text

.type t16o_chk, @function
t16o_chk:
    jmp     rt_check_eq

.global selftest16o_main
.type selftest16o_main, @function
selftest16o_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ============================== amethyst_cluster ===========================
    mov     edi, -1
    xor     esi, esi
    call    amethyst_cluster_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_a_crn]
    call    t16o_chk
    mov     edi, 4
    xor     esi, esi
    call    amethyst_cluster_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_a_cr4]
    call    t16o_chk
    xor     edi, edi
    mov     esi, 2
    call    amethyst_cluster_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_a_crw]
    call    t16o_chk
    mov     edi, 2
    mov     esi, 1
    call    amethyst_cluster_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_a_cre]
    call    t16o_chk
    mov     rdi, rbx
    call    amethyst_cluster_get_stage
    OCHK    n_a_s2, 2
    mov     rdi, rbx
    call    amethyst_cluster_is_waterlogged
    OCHK    n_a_w1, 1
    mov     rdi, rbx
    call    amethyst_cluster_is_cluster
    OCHK    n_a_cl0, 0
    mov     rdi, rbx
    call    amethyst_cluster_grow
    OCHK    n_a_gr, 1
    mov     rdi, rbx
    call    amethyst_cluster_get_stage
    OCHK    n_a_s3, 3
    mov     rdi, rbx
    call    amethyst_cluster_is_cluster
    OCHK    n_a_cl1, 1
    mov     rdi, rbx
    call    amethyst_cluster_grow
    OCHK    n_a_gr2, 0
    mov     rdi, rbx
    xor     esi, esi
    call    amethyst_cluster_set_waterlogged
    OCHK    n_a_sw0, 1
    mov     rdi, rbx
    call    amethyst_cluster_is_waterlogged
    OCHK    n_a_sw0b, 0
    mov     rdi, rbx
    xor     esi, esi
    call    amethyst_cluster_set_waterlogged
    OCHK    n_a_sw0c, 0
    mov     rdi, rbx
    mov     esi, 2
    call    amethyst_cluster_set_waterlogged
    OCHK    n_a_sw2, 0
    mov     rdi, rbx
    call    amethyst_cluster_reset
    OCHK    n_a_rs, 1
    mov     rdi, rbx
    call    amethyst_cluster_get_stage
    OCHK    n_a_rs0, 0
    mov     rdi, rbx
    call    amethyst_cluster_is_waterlogged
    OCHK    n_a_rs0, 0
    xor     edi, edi
    call    amethyst_cluster_get_stage
    OCHK    n_a_gn, -1
    xor     edi, edi
    call    amethyst_cluster_is_waterlogged
    OCHK    n_a_bn, 0
    xor     edi, edi
    call    amethyst_cluster_is_cluster
    OCHK    n_a_bn, 0
    xor     edi, edi
    call    amethyst_cluster_grow
    OCHK    n_a_grn, 0
    xor     edi, edi
    xor     esi, esi
    call    amethyst_cluster_set_waterlogged
    OCHK    n_a_swn, 0
    xor     edi, edi
    call    amethyst_cluster_reset
    OCHK    n_a_rsn, 0
    mov     edi, 1
    mov     esi, 1
    call    amethyst_cluster_create
    mov     rbx, rax
    mov     rdi, rbx
    call    amethyst_cluster_grow
    mov     edi, 0
    xor     esi, esi
    call    amethyst_cluster_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    amethyst_cluster_copy
    OCHK    n_a_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    amethyst_cluster_copy
    OCHK    n_a_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    amethyst_cluster_equals
    OCHK    n_a_eq, 1
    mov     rdi, r12
    call    amethyst_cluster_grow
    mov     rdi, r12
    mov     rsi, rbx
    call    amethyst_cluster_equals
    OCHK    n_a_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    amethyst_cluster_copy
    OCHK    n_a_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16o_buf]
    mov     edx, 24
    call    amethyst_cluster_serialize
    OCHK    n_a_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16o_buf]
    mov     edx, 23
    call    amethyst_cluster_serialize
    OCHK    n_a_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16o_buf]
    mov     edx, 24
    call    amethyst_cluster_serialize
    OCHK    n_a_ser, 24
    mov     eax, dword ptr [rip + s16o_buf]
    OCHK    n_a_serm, 0x31434D41
    mov     eax, dword ptr [rip + s16o_buf + 4]
    OCHK    n_a_sers, 2
    mov     eax, dword ptr [rip + s16o_buf + 8]
    OCHK    n_a_serw, 1
    mov     eax, dword ptr [rip + s16o_buf + 12]
    OCHK    n_a_serr1, 0
    mov     eax, dword ptr [rip + s16o_buf + 16]
    OCHK    n_a_serr2, 0
    mov     eax, dword ptr [rip + s16o_buf + 20]
    OCHK    n_a_serr3, 0
    mov     edi, 0
    xor     esi, esi
    call    amethyst_cluster_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    amethyst_cluster_copy
    mov     dword ptr [r13 + 0], 4
    mov     rdi, r13
    lea     rsi, [rip + s16o_buf2]
    mov     edx, 24
    call    amethyst_cluster_serialize
    OCHK    n_a_serb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    amethyst_cluster_copy
    mov     dword ptr [r13 + 4], 2
    mov     rdi, r13
    lea     rsi, [rip + s16o_buf2]
    mov     edx, 24
    call    amethyst_cluster_serialize
    OCHK    n_a_serb2, 0
    lea     rdi, [rip + s16o_buf]
    mov     esi, 23
    call    amethyst_cluster_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_a_den]
    call    t16o_chk
    lea     rdi, [rip + s16o_buf2]
    lea     rsi, [rip + s16o_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16o_buf2], 0x31434D42
    lea     rdi, [rip + s16o_buf2]
    mov     esi, 24
    call    amethyst_cluster_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_a_dem]
    call    t16o_chk
    lea     rdi, [rip + s16o_buf]
    mov     esi, 24
    call    amethyst_cluster_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_a_de]
    call    t16o_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    amethyst_cluster_equals
    OCHK    n_a_deeq, 1
    lea     rdi, [rip + s16o_buf2]
    lea     rsi, [rip + s16o_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16o_buf2 + 4], 4
    lea     rdi, [rip + s16o_buf2]
    mov     esi, 24
    call    amethyst_cluster_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_a_deb1]
    call    t16o_chk
    lea     rdi, [rip + s16o_buf2]
    lea     rsi, [rip + s16o_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16o_buf2 + 8], 2
    lea     rdi, [rip + s16o_buf2]
    mov     esi, 24
    call    amethyst_cluster_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_a_deb2]
    call    t16o_chk
    mov     rdi, rbx
    call    amethyst_cluster_clear
    mov     rdi, rbx
    call    amethyst_cluster_get_stage
    OCHK    n_a_clr, 0
    mov     rdi, rbx
    call    amethyst_cluster_is_waterlogged
    OCHK    n_a_clr, 0

# ============================= pointed_dripstone ===========================
    mov     edi, 5
    xor     esi, esi
    call    pointed_dripstone_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_cr5]
    call    t16o_chk
    xor     edi, edi
    mov     esi, 2
    call    pointed_dripstone_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_crw]
    call    t16o_chk
    mov     edi, 1
    mov     esi, 1
    call    pointed_dripstone_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_cre]
    call    t16o_chk
    mov     rdi, rbx
    call    pointed_dripstone_get_tip
    OCHK    n_p_t1, 1
    mov     rdi, rbx
    call    pointed_dripstone_is_waterlogged
    OCHK    n_p_w1, 1
    mov     rdi, rbx
    call    pointed_dripstone_is_full
    OCHK    n_p_full0, 0
    mov     rdi, rbx
    call    pointed_dripstone_is_tip_drip
    OCHK    n_p_drip0, 0
    mov     rdi, rbx
    call    pointed_dripstone_drip
    OCHK    n_p_dr, 1
    mov     rdi, rbx
    call    pointed_dripstone_get_tip
    OCHK    n_p_t0, 0
    mov     rdi, rbx
    call    pointed_dripstone_is_tip_drip
    OCHK    n_p_drip1, 1
    mov     rdi, rbx
    call    pointed_dripstone_drip
    OCHK    n_p_dr2, 0
    mov     rdi, rbx
    call    pointed_dripstone_grow
    OCHK    n_p_gr1, 1
    mov     rdi, rbx
    call    pointed_dripstone_get_tip
    OCHK    n_p_t1b, 1
    mov     rdi, rbx
    call    pointed_dripstone_grow
    OCHK    n_p_gr2, 1
    mov     rdi, rbx
    call    pointed_dripstone_grow
    OCHK    n_p_gr3, 1
    mov     rdi, rbx
    call    pointed_dripstone_grow
    OCHK    n_p_gr4, 1
    mov     rdi, rbx
    call    pointed_dripstone_is_full
    OCHK    n_p_full1, 1
    mov     rdi, rbx
    call    pointed_dripstone_grow
    OCHK    n_p_gr5, 0
    mov     rdi, rbx
    xor     esi, esi
    call    pointed_dripstone_set_waterlogged
    OCHK    n_p_sw0, 1
    mov     rdi, rbx
    call    pointed_dripstone_is_waterlogged
    OCHK    n_p_sw0a, 0
    mov     rdi, rbx
    xor     esi, esi
    call    pointed_dripstone_set_waterlogged
    OCHK    n_p_sw0b, 0
    mov     rdi, rbx
    mov     esi, 2
    call    pointed_dripstone_set_waterlogged
    OCHK    n_p_sw2, 0
    mov     rdi, rbx
    call    pointed_dripstone_reset
    OCHK    n_p_rs, 1
    mov     rdi, rbx
    call    pointed_dripstone_get_tip
    OCHK    n_p_rs0, 0
    mov     rdi, rbx
    call    pointed_dripstone_is_waterlogged
    OCHK    n_p_rs0, 0
    xor     edi, edi
    call    pointed_dripstone_get_tip
    OCHK    n_p_gn, -1
    xor     edi, edi
    call    pointed_dripstone_is_waterlogged
    OCHK    n_p_bn, 0
    xor     edi, edi
    call    pointed_dripstone_is_full
    OCHK    n_p_bn, 0
    xor     edi, edi
    call    pointed_dripstone_grow
    OCHK    n_p_grn, 0
    xor     edi, edi
    call    pointed_dripstone_drip
    OCHK    n_p_drn, -1
    xor     edi, edi
    xor     esi, esi
    call    pointed_dripstone_set_waterlogged
    OCHK    n_p_swn, 0
    xor     edi, edi
    call    pointed_dripstone_reset
    OCHK    n_p_rsn, 0
    mov     edi, 2
    xor     esi, esi
    call    pointed_dripstone_create
    mov     rbx, rax
    mov     rdi, rbx
    call    pointed_dripstone_grow
    xor     edi, edi
    xor     esi, esi
    call    pointed_dripstone_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    pointed_dripstone_copy
    OCHK    n_p_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    pointed_dripstone_copy
    OCHK    n_p_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    pointed_dripstone_equals
    OCHK    n_p_eq, 1
    mov     rdi, r12
    call    pointed_dripstone_drip
    mov     rdi, r12
    mov     rsi, rbx
    call    pointed_dripstone_equals
    OCHK    n_p_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    pointed_dripstone_copy
    OCHK    n_p_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16o_buf]
    mov     edx, 24
    call    pointed_dripstone_serialize
    OCHK    n_p_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16o_buf]
    mov     edx, 23
    call    pointed_dripstone_serialize
    OCHK    n_p_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16o_buf]
    mov     edx, 24
    call    pointed_dripstone_serialize
    OCHK    n_p_ser, 24
    mov     eax, dword ptr [rip + s16o_buf]
    OCHK    n_p_serm, 0x31505244
    mov     eax, dword ptr [rip + s16o_buf + 4]
    OCHK    n_p_sert, 3
    mov     eax, dword ptr [rip + s16o_buf + 8]
    OCHK    n_p_serw, 0
    mov     eax, dword ptr [rip + s16o_buf + 12]
    OCHK    n_p_serr1, 0
    mov     eax, dword ptr [rip + s16o_buf + 16]
    OCHK    n_p_serr2, 0
    mov     eax, dword ptr [rip + s16o_buf + 20]
    OCHK    n_p_serr3, 0
    mov     edi, 0
    xor     esi, esi
    call    pointed_dripstone_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    pointed_dripstone_copy
    mov     dword ptr [r13 + 0], 5
    mov     rdi, r13
    lea     rsi, [rip + s16o_buf2]
    mov     edx, 24
    call    pointed_dripstone_serialize
    OCHK    n_p_serb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    pointed_dripstone_copy
    mov     dword ptr [r13 + 4], 2
    mov     rdi, r13
    lea     rsi, [rip + s16o_buf2]
    mov     edx, 24
    call    pointed_dripstone_serialize
    OCHK    n_p_serb2, 0
    lea     rdi, [rip + s16o_buf]
    mov     esi, 23
    call    pointed_dripstone_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_den]
    call    t16o_chk
    lea     rdi, [rip + s16o_buf2]
    lea     rsi, [rip + s16o_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16o_buf2], 0x31505245
    lea     rdi, [rip + s16o_buf2]
    mov     esi, 24
    call    pointed_dripstone_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_dem]
    call    t16o_chk
    lea     rdi, [rip + s16o_buf]
    mov     esi, 24
    call    pointed_dripstone_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_de]
    call    t16o_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    pointed_dripstone_equals
    OCHK    n_p_deeq, 1
    lea     rdi, [rip + s16o_buf2]
    lea     rsi, [rip + s16o_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16o_buf2 + 4], 5
    lea     rdi, [rip + s16o_buf2]
    mov     esi, 24
    call    pointed_dripstone_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_deb1]
    call    t16o_chk
    lea     rdi, [rip + s16o_buf2]
    lea     rsi, [rip + s16o_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16o_buf2 + 8], 2
    lea     rdi, [rip + s16o_buf2]
    mov     esi, 24
    call    pointed_dripstone_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_deb2]
    call    t16o_chk
    mov     rdi, rbx
    call    pointed_dripstone_clear
    mov     rdi, rbx
    call    pointed_dripstone_get_tip
    OCHK    n_p_clr, 0
    mov     rdi, rbx
    call    pointed_dripstone_is_waterlogged
    OCHK    n_p_clr, 0

# ============================= sweet_berry_bush ============================
    call    sweet_berry_bush_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_b_cre]
    call    t16o_chk
    mov     rdi, rbx
    call    sweet_berry_bush_get_age
    OCHK    n_b_a0, 0
    mov     rdi, rbx
    call    sweet_berry_bush_was_picked
    OCHK    n_b_p0, 0
    mov     rdi, rbx
    call    sweet_berry_bush_is_ripe
    OCHK    n_b_r0, 0
    mov     rdi, rbx
    call    sweet_berry_bush_grow
    OCHK    n_b_g1, 1
    mov     rdi, rbx
    call    sweet_berry_bush_get_age
    OCHK    n_b_a1, 1
    mov     rdi, rbx
    call    sweet_berry_bush_grow
    mov     rdi, rbx
    call    sweet_berry_bush_get_age
    OCHK    n_b_g2, 2
    mov     rdi, rbx
    call    sweet_berry_bush_grow
    mov     rdi, rbx
    call    sweet_berry_bush_get_age
    OCHK    n_b_g3, 3
    mov     rdi, rbx
    call    sweet_berry_bush_is_ripe
    OCHK    n_b_r1, 1
    mov     rdi, rbx
    call    sweet_berry_bush_grow
    OCHK    n_b_g4, 0
    mov     rdi, rbx
    call    sweet_berry_bush_harvest
    OCHK    n_b_hr, 1
    mov     rdi, rbx
    call    sweet_berry_bush_get_age
    OCHK    n_b_ah1, 1
    mov     rdi, rbx
    call    sweet_berry_bush_was_picked
    OCHK    n_b_hp1, 1
    mov     rdi, rbx
    call    sweet_berry_bush_is_ripe
    OCHK    n_b_r0b, 0
    mov     rdi, rbx
    call    sweet_berry_bush_harvest
    OCHK    n_b_hr2, 0
    mov     rdi, rbx
    call    sweet_berry_bush_reset
    OCHK    n_b_rst, 1
    mov     rdi, rbx
    call    sweet_berry_bush_get_age
    OCHK    n_b_rs0, 0
    mov     rdi, rbx
    call    sweet_berry_bush_was_picked
    OCHK    n_b_rs0, 0
    xor     edi, edi
    call    sweet_berry_bush_get_age
    OCHK    n_b_gn, -1
    xor     edi, edi
    call    sweet_berry_bush_was_picked
    OCHK    n_b_pn, 0
    xor     edi, edi
    call    sweet_berry_bush_is_ripe
    OCHK    n_b_pn, 0
    xor     edi, edi
    call    sweet_berry_bush_grow
    OCHK    n_b_grn, 0
    xor     edi, edi
    call    sweet_berry_bush_harvest
    OCHK    n_b_hrn, 0
    xor     edi, edi
    call    sweet_berry_bush_reset
    OCHK    n_b_rsn, 0
    mov     rdi, rbx
    call    sweet_berry_bush_grow
    mov     rdi, rbx
    call    sweet_berry_bush_grow
    mov     rdi, rbx
    call    sweet_berry_bush_grow
    mov     rdi, rbx
    call    sweet_berry_bush_harvest
    call    sweet_berry_bush_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    sweet_berry_bush_copy
    OCHK    n_b_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    sweet_berry_bush_copy
    OCHK    n_b_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    sweet_berry_bush_equals
    OCHK    n_b_eq, 1
    mov     rdi, r12
    call    sweet_berry_bush_grow
    mov     rdi, r12
    mov     rsi, rbx
    call    sweet_berry_bush_equals
    OCHK    n_b_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    sweet_berry_bush_copy
    OCHK    n_b_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16o_buf]
    mov     edx, 24
    call    sweet_berry_bush_serialize
    OCHK    n_b_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16o_buf]
    mov     edx, 23
    call    sweet_berry_bush_serialize
    OCHK    n_b_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16o_buf]
    mov     edx, 24
    call    sweet_berry_bush_serialize
    OCHK    n_b_ser, 24
    mov     eax, dword ptr [rip + s16o_buf]
    OCHK    n_b_serm, 0x31425653
    mov     eax, dword ptr [rip + s16o_buf + 4]
    OCHK    n_b_sera, 1
    mov     eax, dword ptr [rip + s16o_buf + 8]
    OCHK    n_b_serp, 1
    mov     eax, dword ptr [rip + s16o_buf + 12]
    OCHK    n_b_serr1, 0
    mov     eax, dword ptr [rip + s16o_buf + 16]
    OCHK    n_b_serr2, 0
    mov     eax, dword ptr [rip + s16o_buf + 20]
    OCHK    n_b_serr3, 0
    call    sweet_berry_bush_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    sweet_berry_bush_copy
    mov     dword ptr [r13 + 0], 4
    mov     rdi, r13
    lea     rsi, [rip + s16o_buf2]
    mov     edx, 24
    call    sweet_berry_bush_serialize
    OCHK    n_b_serb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    sweet_berry_bush_copy
    mov     dword ptr [r13 + 4], 2
    mov     rdi, r13
    lea     rsi, [rip + s16o_buf2]
    mov     edx, 24
    call    sweet_berry_bush_serialize
    OCHK    n_b_serb2, 0
    lea     rdi, [rip + s16o_buf]
    mov     esi, 23
    call    sweet_berry_bush_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_b_den]
    call    t16o_chk
    lea     rdi, [rip + s16o_buf2]
    lea     rsi, [rip + s16o_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16o_buf2], 0x31425654
    lea     rdi, [rip + s16o_buf2]
    mov     esi, 24
    call    sweet_berry_bush_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_b_dem]
    call    t16o_chk
    lea     rdi, [rip + s16o_buf]
    mov     esi, 24
    call    sweet_berry_bush_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_b_de]
    call    t16o_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    sweet_berry_bush_equals
    OCHK    n_b_deeq, 1
    lea     rdi, [rip + s16o_buf2]
    lea     rsi, [rip + s16o_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16o_buf2 + 4], 4
    lea     rdi, [rip + s16o_buf2]
    mov     esi, 24
    call    sweet_berry_bush_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_b_deb1]
    call    t16o_chk
    lea     rdi, [rip + s16o_buf2]
    lea     rsi, [rip + s16o_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16o_buf2 + 8], 2
    lea     rdi, [rip + s16o_buf2]
    mov     esi, 24
    call    sweet_berry_bush_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_b_deb2]
    call    t16o_chk
    mov     rdi, rbx
    call    sweet_berry_bush_clear
    mov     rdi, rbx
    call    sweet_berry_bush_get_age
    OCHK    n_b_clr, 0
    mov     rdi, rbx
    call    sweet_berry_bush_was_picked
    OCHK    n_b_clr, 0

# =============================== lightning_rod =============================
    call    lightning_rod_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_r_cre]
    call    t16o_chk
    mov     rdi, rbx
    call    lightning_rod_get_powered
    OCHK    n_r_p0, 0
    mov     rdi, rbx
    call    lightning_rod_get_cooldown
    OCHK    n_r_c0, 0
    mov     rdi, rbx
    call    lightning_rod_strike
    OCHK    n_r_st, 1
    mov     rdi, rbx
    call    lightning_rod_get_powered
    OCHK    n_r_p1, 1
    mov     rdi, rbx
    call    lightning_rod_get_cooldown
    OCHK    n_r_c200, 200
    mov     rdi, rbx
    call    lightning_rod_strike
    OCHK    n_r_st2, 0
    mov     r14d, 199
.Lr_loop:
    mov     rdi, rbx
    call    lightning_rod_tick
    dec     r14d
    jnz     .Lr_loop
    OCHK    n_r_tk199, 0
    mov     rdi, rbx
    call    lightning_rod_get_cooldown
    OCHK    n_r_c1, 1
    mov     rdi, rbx
    call    lightning_rod_get_powered
    OCHK    n_r_p1b, 1
    mov     rdi, rbx
    call    lightning_rod_tick
    OCHK    n_r_tk200, 1
    mov     rdi, rbx
    call    lightning_rod_get_powered
    OCHK    n_r_p0b, 0
    mov     rdi, rbx
    call    lightning_rod_get_cooldown
    OCHK    n_r_c0b, 0
    mov     rdi, rbx
    call    lightning_rod_tick
    OCHK    n_r_tk201, 0
    mov     rdi, rbx
    call    lightning_rod_strike
    OCHK    n_r_st3, 1
    mov     rdi, rbx
    call    lightning_rod_reset
    OCHK    n_r_rs, 1
    mov     rdi, rbx
    call    lightning_rod_get_powered
    OCHK    n_r_rs0, 0
    mov     rdi, rbx
    call    lightning_rod_get_cooldown
    OCHK    n_r_rs0, 0
    xor     edi, edi
    call    lightning_rod_get_cooldown
    OCHK    n_r_gn, -1
    xor     edi, edi
    call    lightning_rod_get_powered
    OCHK    n_r_pn, 0
    xor     edi, edi
    call    lightning_rod_is_powered
    OCHK    n_r_pn, 0
    xor     edi, edi
    call    lightning_rod_strike
    OCHK    n_r_stn, 0
    xor     edi, edi
    call    lightning_rod_tick
    OCHK    n_r_tkn, -1
    xor     edi, edi
    call    lightning_rod_reset
    OCHK    n_r_rsn, 0
    mov     rdi, rbx
    call    lightning_rod_strike
    call    lightning_rod_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    lightning_rod_copy
    OCHK    n_r_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    lightning_rod_copy
    OCHK    n_r_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    lightning_rod_equals
    OCHK    n_r_eq, 1
    mov     rdi, r12
    call    lightning_rod_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    lightning_rod_equals
    OCHK    n_r_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    lightning_rod_copy
    OCHK    n_r_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16o_buf]
    mov     edx, 24
    call    lightning_rod_serialize
    OCHK    n_r_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16o_buf]
    mov     edx, 23
    call    lightning_rod_serialize
    OCHK    n_r_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16o_buf]
    mov     edx, 24
    call    lightning_rod_serialize
    OCHK    n_r_ser, 24
    mov     eax, dword ptr [rip + s16o_buf]
    OCHK    n_r_serm, 0x3144524C
    mov     eax, dword ptr [rip + s16o_buf + 4]
    OCHK    n_r_serp, 1
    mov     eax, dword ptr [rip + s16o_buf + 8]
    OCHK    n_r_serc2, 200
    mov     eax, dword ptr [rip + s16o_buf + 12]
    OCHK    n_r_serr1, 0
    mov     eax, dword ptr [rip + s16o_buf + 16]
    OCHK    n_r_serr2, 0
    mov     eax, dword ptr [rip + s16o_buf + 20]
    OCHK    n_r_serr3, 0
    call    lightning_rod_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    lightning_rod_copy
    mov     dword ptr [r13 + 0], 2
    mov     rdi, r13
    lea     rsi, [rip + s16o_buf2]
    mov     edx, 24
    call    lightning_rod_serialize
    OCHK    n_r_serb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    lightning_rod_copy
    mov     dword ptr [r13 + 4], 0
    mov     rdi, r13
    lea     rsi, [rip + s16o_buf2]
    mov     edx, 24
    call    lightning_rod_serialize
    OCHK    n_r_serb2, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    lightning_rod_copy
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 5
    mov     rdi, r13
    lea     rsi, [rip + s16o_buf2]
    mov     edx, 24
    call    lightning_rod_serialize
    OCHK    n_r_serb3, 0
    lea     rdi, [rip + s16o_buf]
    mov     esi, 23
    call    lightning_rod_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_r_den]
    call    t16o_chk
    lea     rdi, [rip + s16o_buf2]
    lea     rsi, [rip + s16o_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16o_buf2], 0x3144524D
    lea     rdi, [rip + s16o_buf2]
    mov     esi, 24
    call    lightning_rod_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_r_dem]
    call    t16o_chk
    lea     rdi, [rip + s16o_buf]
    mov     esi, 24
    call    lightning_rod_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_r_de]
    call    t16o_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    lightning_rod_equals
    OCHK    n_r_deeq, 1
    lea     rdi, [rip + s16o_buf2]
    lea     rsi, [rip + s16o_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16o_buf2 + 4], 2
    lea     rdi, [rip + s16o_buf2]
    mov     esi, 24
    call    lightning_rod_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_r_deb1]
    call    t16o_chk
    lea     rdi, [rip + s16o_buf2]
    lea     rsi, [rip + s16o_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16o_buf2 + 8], 0
    lea     rdi, [rip + s16o_buf2]
    mov     esi, 24
    call    lightning_rod_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_r_deb2]
    call    t16o_chk
    lea     rdi, [rip + s16o_buf2]
    lea     rsi, [rip + s16o_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16o_buf2 + 4], 0
    mov     dword ptr [rip + s16o_buf2 + 8], 5
    lea     rdi, [rip + s16o_buf2]
    mov     esi, 24
    call    lightning_rod_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_r_deb3]
    call    t16o_chk
    mov     rdi, rbx
    call    lightning_rod_clear
    mov     rdi, rbx
    call    lightning_rod_get_powered
    OCHK    n_r_clr, 0
    mov     rdi, rbx
    call    lightning_rod_get_cooldown
    OCHK    n_r_clr, 0

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
