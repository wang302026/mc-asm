.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 16 batch R selftests:
#   cauldron_level, composter_level, beacon_tier, scaffold_distance
# ---------------------------------------------------------------------------

.macro RCHK lbl, val
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16r_chk
.endm

.section .bss
.align 16
s16r_buf:  .skip 64
s16r_buf2: .skip 64

.section .rodata
# cauldron_level
n_cl_cre:  .asciz "cauldron.create.nonnull"
n_cl_z:    .asciz "cauldron.create.zero"
n_cl_fw0:  .asciz "cauldron.fill_water.0_invalid"
n_cl_fw4:  .asciz "cauldron.fill_water.4_invalid"
n_cl_fw2:  .asciz "cauldron.fill_water.2_returns2"
n_cl_l2:   .asciz "cauldron.fill_water.level2"
n_cl_k1:   .asciz "cauldron.fill_water.kind1"
n_cl_fw22: .asciz "cauldron.fill_water.2_capped3"
n_cl_fl:   .asciz "cauldron.fill_lava.on_water_m1"
n_cl_dr0:  .asciz "cauldron.drain.0_invalid"
n_cl_dr4:  .asciz "cauldron.drain.4_invalid"
n_cl_dr1:  .asciz "cauldron.drain.1_returns2"
n_cl_dr2:  .asciz "cauldron.drain.2_to_zero"
n_cl_k0:   .asciz "cauldron.drain.zero.kind0"
n_cl_fla:  .asciz "cauldron.fill_lava.returns3"
n_cl_l3:   .asciz "cauldron.fill_lava.level3"
n_cl_k2:   .asciz "cauldron.fill_lava.kind2"
n_cl_dra:  .asciz "cauldron.drain_lava.returns2"
n_cl_k2b:  .asciz "cauldron.drain_lava.kind2"
n_cl_em:   .asciz "cauldron.empty.1"
n_cl_emz:  .asciz "cauldron.empty.zero"
n_cl_gn:   .asciz "cauldron.gets.null_m1"
n_cl_fwn:  .asciz "cauldron.fill_water.null_m1"
n_cl_fln:  .asciz "cauldron.fill_lava.null_m1"
n_cl_drn:  .asciz "cauldron.drain.null_m1"
n_cl_emn:  .asciz "cauldron.empty.null0"
n_cl_cpn:  .asciz "cauldron.copy.null0"
n_cl_cp:   .asciz "cauldron.copy.1"
n_cl_eq:   .asciz "cauldron.copy.equals1"
n_cl_eq0:  .asciz "cauldron.mutated.equals0"
n_cl_cp2:  .asciz "cauldron.copy.restore1"
n_cl_sern: .asciz "cauldron.ser.null0"
n_cl_serc: .asciz "cauldron.ser.cap23_0"
n_cl_ser:  .asciz "cauldron.ser.len24"
n_cl_mg:   .asciz "cauldron.ser.magic"
n_cl_sl:   .asciz "cauldron.ser.level3"
n_cl_sk:   .asciz "cauldron.ser.kind1"
n_cl_sr1:  .asciz "cauldron.ser.res12_0"
n_cl_sr2:  .asciz "cauldron.ser.res16_0"
n_cl_sr3:  .asciz "cauldron.ser.res20_0"
n_cl_sb1:  .asciz "cauldron.ser.level4_0"
n_cl_sb2:  .asciz "cauldron.ser.zero_level_kind1_0"
n_cl_sb3:  .asciz "cauldron.ser.kind3_0"
n_cl_sb4:  .asciz "cauldron.ser.level1_kind0_0"
n_cl_den:  .asciz "cauldron.deser.len23_0"
n_cl_dem:  .asciz "cauldron.deser.magic0"
n_cl_de1:  .asciz "cauldron.deser.level4_0"
n_cl_de2:  .asciz "cauldron.deser.zero_level_kind1_0"
n_cl_de3:  .asciz "cauldron.deser.kind3_0"
n_cl_de:   .asciz "cauldron.deser.ok"
n_cl_deeq: .asciz "cauldron.deser.equals1"
n_cl_clr:  .asciz "cauldron.clear.resets"

# composter_level
n_cp_cre:  .asciz "composter.create.nonnull"
n_cp_z:    .asciz "composter.create.zero"
n_cp_h0:   .asciz "composter.harvest.empty0"
n_cp_a6:   .asciz "composter.add6.not_ready0"
n_cp_l6:   .asciz "composter.add6.level6"
n_cp_a7:   .asciz "composter.add7.not_ready0"
n_cp_l7:   .asciz "composter.add7.level7"
n_cp_rd0:  .asciz "composter.level7.not_ready"
n_cp_a8:   .asciz "composter.add8.ready1"
n_cp_l8:   .asciz "composter.add8.level8"
n_cp_rd1:  .asciz "composter.level8.ready1"
n_cp_a9:   .asciz "composter.add9.full_m1"
n_cp_l8b:  .asciz "composter.add9.level8"
n_cp_h1:   .asciz "composter.harvest.1"
n_cp_l0:   .asciz "composter.harvest.level0"
n_cp_h2:   .asciz "composter.harvest.again0"
n_cp_a1:   .asciz "composter.add.not_ready0"
n_cp_rs:   .asciz "composter.reset.1"
n_cp_rs0:  .asciz "composter.reset.level0"
n_cp_gn:   .asciz "composter.get.null_m1"
n_cp_rdn:  .asciz "composter.ready.null0"
n_cp_an:   .asciz "composter.add.null_m1"
n_cp_hn:   .asciz "composter.harvest.null0"
n_cp_rsn:  .asciz "composter.reset.null0"
n_cp_cpn:  .asciz "composter.copy.null0"
n_cp_cp:   .asciz "composter.copy.1"
n_cp_eq:   .asciz "composter.copy.equals1"
n_cp_eq0:  .asciz "composter.mutated.equals0"
n_cp_cp2:  .asciz "composter.copy.restore1"
n_cp_sern: .asciz "composter.ser.null0"
n_cp_serc: .asciz "composter.ser.cap23_0"
n_cp_ser:  .asciz "composter.ser.len24"
n_cp_mg:   .asciz "composter.ser.magic"
n_cp_sl:   .asciz "composter.ser.level3"
n_cp_sr1:  .asciz "composter.ser.res8_0"
n_cp_sr2:  .asciz "composter.ser.res12_0"
n_cp_sr3:  .asciz "composter.ser.res16_0"
n_cp_sr4:  .asciz "composter.ser.res20_0"
n_cp_sb1:  .asciz "composter.ser.level9_0"
n_cp_den:  .asciz "composter.deser.len23_0"
n_cp_dem:  .asciz "composter.deser.magic0"
n_cp_del:  .asciz "composter.deser.level9_0"
n_cp_de:   .asciz "composter.deser.ok"
n_cp_deeq: .asciz "composter.deser.equals1"
n_cp_clr:  .asciz "composter.clear.resets"

# beacon_tier
n_bt_cr5:  .asciz "beacon.create.tier5_null"
n_bt_cre:  .asciz "beacon.create.nonnull"
n_bt_t2:   .asciz "beacon.create.tier2"
n_bt_z:    .asciz "beacon.create.zero_slots"
n_bt_he0:  .asciz "beacon.has_effect.none0"
n_bt_ss0:  .asciz "beacon.set_secondary.tier2_0"
n_bt_sp6:  .asciz "beacon.set_primary.6_0"
n_bt_sp3:  .asciz "beacon.set_primary.3_1"
n_bt_p3:   .asciz "beacon.set_primary.primary3"
n_bt_he1:  .asciz "beacon.has_effect.1"
n_bt_sp3b: .asciz "beacon.set_primary.same0"
n_bt_sp0:  .asciz "beacon.set_primary.0_1"
n_bt_he0b: .asciz "beacon.has_effect.after_clear0"
n_bt_sp2:  .asciz "beacon.set_primary.2_1"
n_bt_st3:  .asciz "beacon.set_tier.3_1"
n_bt_st4:  .asciz "beacon.set_tier.4_1"
n_bt_ss5:  .asciz "beacon.set_secondary.5_1"
n_bt_ss5b: .asciz "beacon.set_secondary.same0"
n_bt_ss6:  .asciz "beacon.set_secondary.6_0"
n_bt_ss0b: .asciz "beacon.set_secondary.0_1"
n_bt_ss4:  .asciz "beacon.set_secondary.4_1"
n_bt_st2:  .asciz "beacon.set_tier.2_1"
n_bt_sec0: .asciz "beacon.set_tier.clears_secondary0"
n_bt_p2:   .asciz "beacon.set_tier.primary_kept2"
n_bt_st0:  .asciz "beacon.set_tier.0_1"
n_bt_p0:   .asciz "beacon.set_tier.clears_primary0"
n_bt_sp_at0: .asciz "beacon.set_primary.tier0_0"
n_bt_st0b: .asciz "beacon.set_tier.same0"
n_bt_rs:   .asciz "beacon.reset.1"
n_bt_rs0:  .asciz "beacon.reset.zero"
n_bt_gn:   .asciz "beacon.gets.null_m1"
n_bt_hen:  .asciz "beacon.has_effect.null0"
n_bt_stn:  .asciz "beacon.set_tier.null0"
n_bt_spn:  .asciz "beacon.set_primary.null0"
n_bt_ssn:  .asciz "beacon.set_secondary.null0"
n_bt_rsn:  .asciz "beacon.reset.null0"
n_bt_cpn:  .asciz "beacon.copy.null0"
n_bt_cp:   .asciz "beacon.copy.1"
n_bt_eq:   .asciz "beacon.copy.equals1"
n_bt_eq0:  .asciz "beacon.mutated.equals0"
n_bt_cp2:  .asciz "beacon.copy.restore1"
n_bt_sern: .asciz "beacon.ser.null0"
n_bt_serc: .asciz "beacon.ser.cap23_0"
n_bt_ser:  .asciz "beacon.ser.len24"
n_bt_mg:   .asciz "beacon.ser.magic"
n_bt_stier: .asciz "beacon.ser.tier4"
n_bt_sprim: .asciz "beacon.ser.primary3"
n_bt_ssec:  .asciz "beacon.ser.secondary4"
n_bt_sr1:   .asciz "beacon.ser.res16_0"
n_bt_sr2:   .asciz "beacon.ser.res20_0"
n_bt_sb1:   .asciz "beacon.ser.tier5_0"
n_bt_sb2:   .asciz "beacon.ser.tier0_primary1_0"
n_bt_sb3:   .asciz "beacon.ser.tier3_secondary1_0"
n_bt_sb4:   .asciz "beacon.ser.primary6_0"
n_bt_sb5:   .asciz "beacon.ser.secondary6_0"
n_bt_den:   .asciz "beacon.deser.len23_0"
n_bt_dem:   .asciz "beacon.deser.magic0"
n_bt_de1:   .asciz "beacon.deser.tier5_0"
n_bt_de2:   .asciz "beacon.deser.tier0_primary1_0"
n_bt_de3:   .asciz "beacon.deser.tier3_secondary1_0"
n_bt_de:    .asciz "beacon.deser.ok"
n_bt_deeq:  .asciz "beacon.deser.equals1"
n_bt_clr:   .asciz "beacon.clear.resets"

# scaffold_distance
n_sd_cr8:  .asciz "scaffold.create.8_null"
n_sd_cre:  .asciz "scaffold.create.nonnull"
n_sd_z:    .asciz "scaffold.create.zero"
n_sd_bb0:  .asciz "scaffold.break_bottom.0_m1"
n_sd_pl:   .asciz "scaffold.place.returns1to7"
n_sd_d7:   .asciz "scaffold.place.distance7"
n_sd_mx1:  .asciz "scaffold.place.max1"
n_sd_pl8:  .asciz "scaffold.place.at_max_m1"
n_sd_rs3:  .asciz "scaffold.reset.3_1"
n_sd_d3:   .asciz "scaffold.reset.distance3"
n_sd_rs8:  .asciz "scaffold.reset.8_0"
n_sd_d3b:  .asciz "scaffold.reset.unchanged3"
n_sd_bb:   .asciz "scaffold.break_bottom.returns2"
n_sd_d2:   .asciz "scaffold.break_bottom.distance2"
n_sd_gn:   .asciz "scaffold.get.null_m1"
n_sd_mxn:  .asciz "scaffold.max.null0"
n_sd_pln:  .asciz "scaffold.place.null_m1"
n_sd_bbn:  .asciz "scaffold.break_bottom.null_m1"
n_sd_rsn:  .asciz "scaffold.reset.null0"
n_sd_cpn:  .asciz "scaffold.copy.null0"
n_sd_cp:   .asciz "scaffold.copy.1"
n_sd_eq:   .asciz "scaffold.copy.equals1"
n_sd_eq0:  .asciz "scaffold.mutated.equals0"
n_sd_cp2:  .asciz "scaffold.copy.restore1"
n_sd_sern: .asciz "scaffold.ser.null0"
n_sd_serc: .asciz "scaffold.ser.cap23_0"
n_sd_ser:  .asciz "scaffold.ser.len24"
n_sd_mg:   .asciz "scaffold.ser.magic"
n_sd_sd:   .asciz "scaffold.ser.distance5"
n_sd_sr1:  .asciz "scaffold.ser.res8_0"
n_sd_sr2:  .asciz "scaffold.ser.res12_0"
n_sd_sr3:  .asciz "scaffold.ser.res16_0"
n_sd_sr4:  .asciz "scaffold.ser.res20_0"
n_sd_sb1:  .asciz "scaffold.ser.distance8_0"
n_sd_den:  .asciz "scaffold.deser.len23_0"
n_sd_dem:  .asciz "scaffold.deser.magic0"
n_sd_ded:  .asciz "scaffold.deser.distance8_0"
n_sd_de:   .asciz "scaffold.deser.ok"
n_sd_deeq: .asciz "scaffold.deser.equals1"
n_sd_clr:  .asciz "scaffold.clear.resets"

.section .text

.type t16r_chk, @function
t16r_chk:
    jmp     rt_check_eq

.global selftest16r_main
.type selftest16r_main, @function
selftest16r_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ================================= cauldron_level ==========================
    call    cauldron_level_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cl_cre]
    call    t16r_chk
    mov     rdi, rbx
    call    cauldron_level_get_level
    RCHK    n_cl_z, 0
    mov     rdi, rbx
    call    cauldron_level_get_kind
    RCHK    n_cl_z, 0
    mov     rdi, rbx
    xor     esi, esi
    call    cauldron_level_fill_water
    RCHK    n_cl_fw0, -1
    mov     rdi, rbx
    mov     esi, 4
    call    cauldron_level_fill_water
    RCHK    n_cl_fw4, -1
    mov     rdi, rbx
    mov     esi, 2
    call    cauldron_level_fill_water
    RCHK    n_cl_fw2, 2
    mov     rdi, rbx
    call    cauldron_level_get_level
    RCHK    n_cl_l2, 2
    mov     rdi, rbx
    call    cauldron_level_get_kind
    RCHK    n_cl_k1, 1
    mov     rdi, rbx
    mov     esi, 2
    call    cauldron_level_fill_water
    RCHK    n_cl_fw22, 3
    mov     rdi, rbx
    call    cauldron_level_fill_lava
    RCHK    n_cl_fl, -1
    mov     rdi, rbx
    xor     esi, esi
    call    cauldron_level_drain
    RCHK    n_cl_dr0, -1
    mov     rdi, rbx
    mov     esi, 4
    call    cauldron_level_drain
    RCHK    n_cl_dr4, -1
    mov     rdi, rbx
    mov     esi, 1
    call    cauldron_level_drain
    RCHK    n_cl_dr1, 2
    mov     rdi, rbx
    mov     esi, 2
    call    cauldron_level_drain
    RCHK    n_cl_dr2, 0
    mov     rdi, rbx
    call    cauldron_level_get_kind
    RCHK    n_cl_k0, 0
    mov     rdi, rbx
    call    cauldron_level_fill_lava
    RCHK    n_cl_fla, 3
    mov     rdi, rbx
    call    cauldron_level_get_level
    RCHK    n_cl_l3, 3
    mov     rdi, rbx
    call    cauldron_level_get_kind
    RCHK    n_cl_k2, 2
    mov     rdi, rbx
    mov     esi, 1
    call    cauldron_level_drain
    RCHK    n_cl_dra, 2
    mov     rdi, rbx
    call    cauldron_level_get_kind
    RCHK    n_cl_k2b, 2
    mov     rdi, rbx
    call    cauldron_level_empty
    RCHK    n_cl_em, 1
    mov     rdi, rbx
    call    cauldron_level_get_level
    RCHK    n_cl_emz, 0
    mov     rdi, rbx
    call    cauldron_level_get_kind
    RCHK    n_cl_emz, 0
    mov     rdi, rbx
    call    cauldron_level_empty
    RCHK    n_cl_emz, 1
    xor     edi, edi
    call    cauldron_level_get_level
    RCHK    n_cl_gn, -1
    xor     edi, edi
    call    cauldron_level_get_kind
    RCHK    n_cl_gn, -1
    xor     edi, edi
    mov     esi, 1
    call    cauldron_level_fill_water
    RCHK    n_cl_fwn, -1
    xor     edi, edi
    call    cauldron_level_fill_lava
    RCHK    n_cl_fln, -1
    xor     edi, edi
    mov     esi, 1
    call    cauldron_level_drain
    RCHK    n_cl_drn, -1
    xor     edi, edi
    call    cauldron_level_empty
    RCHK    n_cl_emn, 0
    mov     rdi, rbx
    mov     esi, 3
    call    cauldron_level_fill_water
    call    cauldron_level_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    cauldron_level_copy
    RCHK    n_cl_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    cauldron_level_copy
    RCHK    n_cl_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    cauldron_level_equals
    RCHK    n_cl_eq, 1
    mov     rdi, r12
    mov     esi, 1
    call    cauldron_level_drain
    mov     rdi, r12
    mov     rsi, rbx
    call    cauldron_level_equals
    RCHK    n_cl_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    cauldron_level_copy
    RCHK    n_cl_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16r_buf]
    mov     edx, 24
    call    cauldron_level_serialize
    RCHK    n_cl_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16r_buf]
    mov     edx, 23
    call    cauldron_level_serialize
    RCHK    n_cl_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16r_buf]
    mov     edx, 24
    call    cauldron_level_serialize
    RCHK    n_cl_ser, 24
    mov     eax, dword ptr [rip + s16r_buf]
    RCHK    n_cl_mg, 0x31554143
    mov     eax, dword ptr [rip + s16r_buf + 4]
    RCHK    n_cl_sl, 3
    mov     eax, dword ptr [rip + s16r_buf + 8]
    RCHK    n_cl_sk, 1
    mov     eax, dword ptr [rip + s16r_buf + 12]
    RCHK    n_cl_sr1, 0
    mov     eax, dword ptr [rip + s16r_buf + 16]
    RCHK    n_cl_sr2, 0
    mov     eax, dword ptr [rip + s16r_buf + 20]
    RCHK    n_cl_sr3, 0
    call    cauldron_level_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    cauldron_level_copy
    mov     dword ptr [r13 + 0], 4
    mov     rdi, r13
    lea     rsi, [rip + s16r_buf2]
    mov     edx, 24
    call    cauldron_level_serialize
    RCHK    n_cl_sb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    cauldron_level_copy
    mov     dword ptr [r13 + 0], 0
    mov     rdi, r13
    lea     rsi, [rip + s16r_buf2]
    mov     edx, 24
    call    cauldron_level_serialize
    RCHK    n_cl_sb2, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    cauldron_level_copy
    mov     dword ptr [r13 + 4], 3
    mov     rdi, r13
    lea     rsi, [rip + s16r_buf2]
    mov     edx, 24
    call    cauldron_level_serialize
    RCHK    n_cl_sb3, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    cauldron_level_copy
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 0
    mov     rdi, r13
    lea     rsi, [rip + s16r_buf2]
    mov     edx, 24
    call    cauldron_level_serialize
    RCHK    n_cl_sb4, 0
    lea     rdi, [rip + s16r_buf]
    mov     esi, 23
    call    cauldron_level_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cl_den]
    call    t16r_chk
    lea     rdi, [rip + s16r_buf2]
    lea     rsi, [rip + s16r_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16r_buf2], 0x31554144
    lea     rdi, [rip + s16r_buf2]
    mov     esi, 24
    call    cauldron_level_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cl_dem]
    call    t16r_chk
    lea     rdi, [rip + s16r_buf2]
    lea     rsi, [rip + s16r_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16r_buf2 + 4], 4
    lea     rdi, [rip + s16r_buf2]
    mov     esi, 24
    call    cauldron_level_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cl_de1]
    call    t16r_chk
    lea     rdi, [rip + s16r_buf2]
    lea     rsi, [rip + s16r_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16r_buf2 + 4], 0
    mov     dword ptr [rip + s16r_buf2 + 8], 1
    lea     rdi, [rip + s16r_buf2]
    mov     esi, 24
    call    cauldron_level_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cl_de2]
    call    t16r_chk
    lea     rdi, [rip + s16r_buf2]
    lea     rsi, [rip + s16r_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16r_buf2 + 8], 3
    lea     rdi, [rip + s16r_buf2]
    mov     esi, 24
    call    cauldron_level_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cl_de3]
    call    t16r_chk
    lea     rdi, [rip + s16r_buf]
    mov     esi, 24
    call    cauldron_level_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cl_de]
    call    t16r_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    cauldron_level_equals
    RCHK    n_cl_deeq, 1
    mov     rdi, rbx
    call    cauldron_level_clear
    mov     rdi, rbx
    call    cauldron_level_get_level
    RCHK    n_cl_clr, 0
    mov     rdi, rbx
    call    cauldron_level_get_kind
    RCHK    n_cl_clr, 0

# ================================= composter_level ========================
    call    composter_level_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cp_cre]
    call    t16r_chk
    mov     rdi, rbx
    call    composter_level_get_level
    RCHK    n_cp_z, 0
    mov     rdi, rbx
    call    composter_level_is_ready
    RCHK    n_cp_z, 0
    mov     rdi, rbx
    call    composter_level_harvest
    RCHK    n_cp_h0, 0
    mov     r14d, 6
.Lcp_loop1:
    mov     rdi, rbx
    call    composter_level_add_item
    dec     r14d
    jnz     .Lcp_loop1
    RCHK    n_cp_a6, 0
    mov     rdi, rbx
    call    composter_level_get_level
    RCHK    n_cp_l6, 6
    mov     rdi, rbx
    call    composter_level_add_item
    RCHK    n_cp_a7, 0
    mov     rdi, rbx
    call    composter_level_get_level
    RCHK    n_cp_l7, 7
    mov     rdi, rbx
    call    composter_level_is_ready
    RCHK    n_cp_rd0, 0
    mov     rdi, rbx
    call    composter_level_add_item
    RCHK    n_cp_a8, 1
    mov     rdi, rbx
    call    composter_level_get_level
    RCHK    n_cp_l8, 8
    mov     rdi, rbx
    call    composter_level_is_ready
    RCHK    n_cp_rd1, 1
    mov     rdi, rbx
    call    composter_level_add_item
    RCHK    n_cp_a9, -1
    mov     rdi, rbx
    call    composter_level_get_level
    RCHK    n_cp_l8b, 8
    mov     rdi, rbx
    call    composter_level_harvest
    RCHK    n_cp_h1, 1
    mov     rdi, rbx
    call    composter_level_get_level
    RCHK    n_cp_l0, 0
    mov     rdi, rbx
    call    composter_level_harvest
    RCHK    n_cp_h2, 0
    mov     rdi, rbx
    call    composter_level_add_item
    RCHK    n_cp_a1, 0
    mov     rdi, rbx
    call    composter_level_reset
    RCHK    n_cp_rs, 1
    mov     rdi, rbx
    call    composter_level_get_level
    RCHK    n_cp_rs0, 0
    xor     edi, edi
    call    composter_level_get_level
    RCHK    n_cp_gn, -1
    xor     edi, edi
    call    composter_level_is_ready
    RCHK    n_cp_rdn, 0
    xor     edi, edi
    call    composter_level_add_item
    RCHK    n_cp_an, -1
    xor     edi, edi
    call    composter_level_harvest
    RCHK    n_cp_hn, 0
    xor     edi, edi
    call    composter_level_reset
    RCHK    n_cp_rsn, 0
    mov     r14d, 3
.Lcp_loop2:
    mov     rdi, rbx
    call    composter_level_add_item
    dec     r14d
    jnz     .Lcp_loop2
    call    composter_level_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    composter_level_copy
    RCHK    n_cp_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    composter_level_copy
    RCHK    n_cp_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    composter_level_equals
    RCHK    n_cp_eq, 1
    mov     rdi, r12
    call    composter_level_add_item
    mov     rdi, r12
    mov     rsi, rbx
    call    composter_level_equals
    RCHK    n_cp_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    composter_level_copy
    RCHK    n_cp_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16r_buf]
    mov     edx, 24
    call    composter_level_serialize
    RCHK    n_cp_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16r_buf]
    mov     edx, 23
    call    composter_level_serialize
    RCHK    n_cp_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16r_buf]
    mov     edx, 24
    call    composter_level_serialize
    RCHK    n_cp_ser, 24
    mov     eax, dword ptr [rip + s16r_buf]
    RCHK    n_cp_mg, 0x31504D43
    mov     eax, dword ptr [rip + s16r_buf + 4]
    RCHK    n_cp_sl, 3
    mov     eax, dword ptr [rip + s16r_buf + 8]
    RCHK    n_cp_sr1, 0
    mov     eax, dword ptr [rip + s16r_buf + 12]
    RCHK    n_cp_sr2, 0
    mov     eax, dword ptr [rip + s16r_buf + 16]
    RCHK    n_cp_sr3, 0
    mov     eax, dword ptr [rip + s16r_buf + 20]
    RCHK    n_cp_sr4, 0
    call    composter_level_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    composter_level_copy
    mov     dword ptr [r13 + 0], 9
    mov     rdi, r13
    lea     rsi, [rip + s16r_buf2]
    mov     edx, 24
    call    composter_level_serialize
    RCHK    n_cp_sb1, 0
    lea     rdi, [rip + s16r_buf]
    mov     esi, 23
    call    composter_level_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cp_den]
    call    t16r_chk
    lea     rdi, [rip + s16r_buf2]
    lea     rsi, [rip + s16r_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16r_buf2], 0x31504D44
    lea     rdi, [rip + s16r_buf2]
    mov     esi, 24
    call    composter_level_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cp_dem]
    call    t16r_chk
    lea     rdi, [rip + s16r_buf2]
    lea     rsi, [rip + s16r_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16r_buf2 + 4], 9
    lea     rdi, [rip + s16r_buf2]
    mov     esi, 24
    call    composter_level_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cp_del]
    call    t16r_chk
    lea     rdi, [rip + s16r_buf]
    mov     esi, 24
    call    composter_level_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cp_de]
    call    t16r_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    composter_level_equals
    RCHK    n_cp_deeq, 1
    mov     rdi, rbx
    call    composter_level_clear
    mov     rdi, rbx
    call    composter_level_get_level
    RCHK    n_cp_clr, 0

# ================================= beacon_tier ============================
    mov     edi, 5
    call    beacon_tier_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bt_cr5]
    call    t16r_chk
    mov     edi, 2
    call    beacon_tier_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bt_cre]
    call    t16r_chk
    mov     rdi, rbx
    call    beacon_tier_get_tier
    RCHK    n_bt_t2, 2
    mov     rdi, rbx
    call    beacon_tier_get_primary
    RCHK    n_bt_z, 0
    mov     rdi, rbx
    call    beacon_tier_get_secondary
    RCHK    n_bt_z, 0
    mov     rdi, rbx
    call    beacon_tier_has_effect
    RCHK    n_bt_he0, 0
    mov     rdi, rbx
    mov     esi, 1
    call    beacon_tier_set_secondary
    RCHK    n_bt_ss0, 0
    mov     rdi, rbx
    mov     esi, 6
    call    beacon_tier_set_primary
    RCHK    n_bt_sp6, 0
    mov     rdi, rbx
    mov     esi, 3
    call    beacon_tier_set_primary
    RCHK    n_bt_sp3, 1
    mov     rdi, rbx
    call    beacon_tier_get_primary
    RCHK    n_bt_p3, 3
    mov     rdi, rbx
    call    beacon_tier_has_effect
    RCHK    n_bt_he1, 1
    mov     rdi, rbx
    mov     esi, 3
    call    beacon_tier_set_primary
    RCHK    n_bt_sp3b, 0
    mov     rdi, rbx
    xor     esi, esi
    call    beacon_tier_set_primary
    RCHK    n_bt_sp0, 1
    mov     rdi, rbx
    call    beacon_tier_has_effect
    RCHK    n_bt_he0b, 0
    mov     rdi, rbx
    mov     esi, 2
    call    beacon_tier_set_primary
    RCHK    n_bt_sp2, 1
    mov     rdi, rbx
    mov     esi, 3
    call    beacon_tier_set_tier
    RCHK    n_bt_st3, 1
    mov     rdi, rbx
    mov     esi, 4
    call    beacon_tier_set_tier
    RCHK    n_bt_st4, 1
    mov     rdi, rbx
    mov     esi, 5
    call    beacon_tier_set_secondary
    RCHK    n_bt_ss5, 1
    mov     rdi, rbx
    mov     esi, 5
    call    beacon_tier_set_secondary
    RCHK    n_bt_ss5b, 0
    mov     rdi, rbx
    mov     esi, 6
    call    beacon_tier_set_secondary
    RCHK    n_bt_ss6, 0
    mov     rdi, rbx
    xor     esi, esi
    call    beacon_tier_set_secondary
    RCHK    n_bt_ss0b, 1
    mov     rdi, rbx
    mov     esi, 4
    call    beacon_tier_set_secondary
    RCHK    n_bt_ss4, 1
    mov     rdi, rbx
    mov     esi, 2
    call    beacon_tier_set_tier
    RCHK    n_bt_st2, 1
    mov     rdi, rbx
    call    beacon_tier_get_secondary
    RCHK    n_bt_sec0, 0
    mov     rdi, rbx
    call    beacon_tier_get_primary
    RCHK    n_bt_p2, 2
    mov     rdi, rbx
    xor     esi, esi
    call    beacon_tier_set_tier
    RCHK    n_bt_st0, 1
    mov     rdi, rbx
    call    beacon_tier_get_primary
    RCHK    n_bt_p0, 0
    mov     rdi, rbx
    mov     esi, 1
    call    beacon_tier_set_primary
    RCHK    n_bt_sp_at0, 0
    mov     rdi, rbx
    xor     esi, esi
    call    beacon_tier_set_tier
    RCHK    n_bt_st0b, 0
    mov     rdi, rbx
    call    beacon_tier_reset
    RCHK    n_bt_rs, 1
    mov     rdi, rbx
    call    beacon_tier_get_tier
    RCHK    n_bt_rs0, 0
    mov     rdi, rbx
    call    beacon_tier_get_primary
    RCHK    n_bt_rs0, 0
    mov     rdi, rbx
    call    beacon_tier_get_secondary
    RCHK    n_bt_rs0, 0
    xor     edi, edi
    call    beacon_tier_get_tier
    RCHK    n_bt_gn, -1
    xor     edi, edi
    call    beacon_tier_get_primary
    RCHK    n_bt_gn, -1
    xor     edi, edi
    call    beacon_tier_get_secondary
    RCHK    n_bt_gn, -1
    xor     edi, edi
    call    beacon_tier_has_effect
    RCHK    n_bt_hen, 0
    xor     edi, edi
    mov     esi, 1
    call    beacon_tier_set_tier
    RCHK    n_bt_stn, 0
    xor     edi, edi
    mov     esi, 1
    call    beacon_tier_set_primary
    RCHK    n_bt_spn, 0
    xor     edi, edi
    mov     esi, 1
    call    beacon_tier_set_secondary
    RCHK    n_bt_ssn, 0
    xor     edi, edi
    call    beacon_tier_reset
    RCHK    n_bt_rsn, 0
    mov     edi, 4
    call    beacon_tier_create
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, 3
    call    beacon_tier_set_primary
    mov     rdi, rbx
    mov     esi, 4
    call    beacon_tier_set_secondary
    xor     edi, edi
    call    beacon_tier_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    beacon_tier_copy
    RCHK    n_bt_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    beacon_tier_copy
    RCHK    n_bt_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    beacon_tier_equals
    RCHK    n_bt_eq, 1
    mov     rdi, r12
    mov     esi, 3
    call    beacon_tier_set_tier
    mov     rdi, r12
    mov     rsi, rbx
    call    beacon_tier_equals
    RCHK    n_bt_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    beacon_tier_copy
    RCHK    n_bt_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16r_buf]
    mov     edx, 24
    call    beacon_tier_serialize
    RCHK    n_bt_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16r_buf]
    mov     edx, 23
    call    beacon_tier_serialize
    RCHK    n_bt_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16r_buf]
    mov     edx, 24
    call    beacon_tier_serialize
    RCHK    n_bt_ser, 24
    mov     eax, dword ptr [rip + s16r_buf]
    RCHK    n_bt_mg, 0x314E4342
    mov     eax, dword ptr [rip + s16r_buf + 4]
    RCHK    n_bt_stier, 4
    mov     eax, dword ptr [rip + s16r_buf + 8]
    RCHK    n_bt_sprim, 3
    mov     eax, dword ptr [rip + s16r_buf + 12]
    RCHK    n_bt_ssec, 4
    mov     eax, dword ptr [rip + s16r_buf + 16]
    RCHK    n_bt_sr1, 0
    mov     eax, dword ptr [rip + s16r_buf + 20]
    RCHK    n_bt_sr2, 0
    xor     edi, edi
    call    beacon_tier_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    beacon_tier_copy
    mov     dword ptr [r13 + 0], 5
    mov     rdi, r13
    lea     rsi, [rip + s16r_buf2]
    mov     edx, 24
    call    beacon_tier_serialize
    RCHK    n_bt_sb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    beacon_tier_copy
    mov     dword ptr [r13 + 0], 0
    mov     rdi, r13
    lea     rsi, [rip + s16r_buf2]
    mov     edx, 24
    call    beacon_tier_serialize
    RCHK    n_bt_sb2, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    beacon_tier_copy
    mov     dword ptr [r13 + 0], 3
    mov     dword ptr [r13 + 8], 1
    mov     rdi, r13
    lea     rsi, [rip + s16r_buf2]
    mov     edx, 24
    call    beacon_tier_serialize
    RCHK    n_bt_sb3, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    beacon_tier_copy
    mov     dword ptr [r13 + 4], 6
    mov     rdi, r13
    lea     rsi, [rip + s16r_buf2]
    mov     edx, 24
    call    beacon_tier_serialize
    RCHK    n_bt_sb4, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    beacon_tier_copy
    mov     dword ptr [r13 + 8], 6
    mov     rdi, r13
    lea     rsi, [rip + s16r_buf2]
    mov     edx, 24
    call    beacon_tier_serialize
    RCHK    n_bt_sb5, 0
    lea     rdi, [rip + s16r_buf]
    mov     esi, 23
    call    beacon_tier_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bt_den]
    call    t16r_chk
    lea     rdi, [rip + s16r_buf2]
    lea     rsi, [rip + s16r_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16r_buf2], 0x314E4343
    lea     rdi, [rip + s16r_buf2]
    mov     esi, 24
    call    beacon_tier_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bt_dem]
    call    t16r_chk
    lea     rdi, [rip + s16r_buf2]
    lea     rsi, [rip + s16r_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16r_buf2 + 4], 5
    lea     rdi, [rip + s16r_buf2]
    mov     esi, 24
    call    beacon_tier_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bt_de1]
    call    t16r_chk
    lea     rdi, [rip + s16r_buf2]
    lea     rsi, [rip + s16r_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16r_buf2 + 4], 0
    mov     dword ptr [rip + s16r_buf2 + 8], 1
    lea     rdi, [rip + s16r_buf2]
    mov     esi, 24
    call    beacon_tier_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bt_de2]
    call    t16r_chk
    lea     rdi, [rip + s16r_buf2]
    lea     rsi, [rip + s16r_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16r_buf2 + 4], 3
    mov     dword ptr [rip + s16r_buf2 + 12], 1
    lea     rdi, [rip + s16r_buf2]
    mov     esi, 24
    call    beacon_tier_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bt_de3]
    call    t16r_chk
    lea     rdi, [rip + s16r_buf]
    mov     esi, 24
    call    beacon_tier_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bt_de]
    call    t16r_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    beacon_tier_equals
    RCHK    n_bt_deeq, 1
    mov     rdi, rbx
    call    beacon_tier_clear
    mov     rdi, rbx
    call    beacon_tier_get_tier
    RCHK    n_bt_clr, 0
    mov     rdi, rbx
    call    beacon_tier_get_primary
    RCHK    n_bt_clr, 0

# ================================= scaffold_distance ======================
    mov     edi, 8
    call    scaffold_distance_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sd_cr8]
    call    t16r_chk
    xor     edi, edi
    call    scaffold_distance_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sd_cre]
    call    t16r_chk
    mov     rdi, rbx
    call    scaffold_distance_get
    RCHK    n_sd_z, 0
    mov     rdi, rbx
    call    scaffold_distance_is_max
    RCHK    n_sd_z, 0
    mov     rdi, rbx
    call    scaffold_distance_break_bottom
    RCHK    n_sd_bb0, -1
    mov     r14d, 7
.Lsd_loop:
    mov     rdi, rbx
    call    scaffold_distance_place
    dec     r14d
    jnz     .Lsd_loop
    RCHK    n_sd_pl, 7
    mov     rdi, rbx
    call    scaffold_distance_get
    RCHK    n_sd_d7, 7
    mov     rdi, rbx
    call    scaffold_distance_is_max
    RCHK    n_sd_mx1, 1
    mov     rdi, rbx
    call    scaffold_distance_place
    RCHK    n_sd_pl8, -1
    mov     rdi, rbx
    mov     esi, 3
    call    scaffold_distance_reset
    RCHK    n_sd_rs3, 1
    mov     rdi, rbx
    call    scaffold_distance_get
    RCHK    n_sd_d3, 3
    mov     rdi, rbx
    mov     esi, 8
    call    scaffold_distance_reset
    RCHK    n_sd_rs8, 0
    mov     rdi, rbx
    call    scaffold_distance_get
    RCHK    n_sd_d3b, 3
    mov     rdi, rbx
    call    scaffold_distance_break_bottom
    RCHK    n_sd_bb, 2
    mov     rdi, rbx
    call    scaffold_distance_get
    RCHK    n_sd_d2, 2
    xor     edi, edi
    call    scaffold_distance_get
    RCHK    n_sd_gn, -1
    xor     edi, edi
    call    scaffold_distance_is_max
    RCHK    n_sd_mxn, 0
    xor     edi, edi
    call    scaffold_distance_place
    RCHK    n_sd_pln, -1
    xor     edi, edi
    call    scaffold_distance_break_bottom
    RCHK    n_sd_bbn, -1
    xor     edi, edi
    xor     esi, esi
    call    scaffold_distance_reset
    RCHK    n_sd_rsn, 0
    mov     edi, 5
    call    scaffold_distance_create
    mov     rbx, rax
    xor     edi, edi
    call    scaffold_distance_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    scaffold_distance_copy
    RCHK    n_sd_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    scaffold_distance_copy
    RCHK    n_sd_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    scaffold_distance_equals
    RCHK    n_sd_eq, 1
    mov     rdi, r12
    call    scaffold_distance_place
    mov     rdi, r12
    mov     rsi, rbx
    call    scaffold_distance_equals
    RCHK    n_sd_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    scaffold_distance_copy
    RCHK    n_sd_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16r_buf]
    mov     edx, 24
    call    scaffold_distance_serialize
    RCHK    n_sd_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16r_buf]
    mov     edx, 23
    call    scaffold_distance_serialize
    RCHK    n_sd_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16r_buf]
    mov     edx, 24
    call    scaffold_distance_serialize
    RCHK    n_sd_ser, 24
    mov     eax, dword ptr [rip + s16r_buf]
    RCHK    n_sd_mg, 0x31464353
    mov     eax, dword ptr [rip + s16r_buf + 4]
    RCHK    n_sd_sd, 5
    mov     eax, dword ptr [rip + s16r_buf + 8]
    RCHK    n_sd_sr1, 0
    mov     eax, dword ptr [rip + s16r_buf + 12]
    RCHK    n_sd_sr2, 0
    mov     eax, dword ptr [rip + s16r_buf + 16]
    RCHK    n_sd_sr3, 0
    mov     eax, dword ptr [rip + s16r_buf + 20]
    RCHK    n_sd_sr4, 0
    xor     edi, edi
    call    scaffold_distance_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    scaffold_distance_copy
    mov     dword ptr [r13 + 0], 8
    mov     rdi, r13
    lea     rsi, [rip + s16r_buf2]
    mov     edx, 24
    call    scaffold_distance_serialize
    RCHK    n_sd_sb1, 0
    lea     rdi, [rip + s16r_buf]
    mov     esi, 23
    call    scaffold_distance_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sd_den]
    call    t16r_chk
    lea     rdi, [rip + s16r_buf2]
    lea     rsi, [rip + s16r_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16r_buf2], 0x31464354
    lea     rdi, [rip + s16r_buf2]
    mov     esi, 24
    call    scaffold_distance_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sd_dem]
    call    t16r_chk
    lea     rdi, [rip + s16r_buf2]
    lea     rsi, [rip + s16r_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16r_buf2 + 4], 8
    lea     rdi, [rip + s16r_buf2]
    mov     esi, 24
    call    scaffold_distance_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sd_ded]
    call    t16r_chk
    lea     rdi, [rip + s16r_buf]
    mov     esi, 24
    call    scaffold_distance_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sd_de]
    call    t16r_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    scaffold_distance_equals
    RCHK    n_sd_deeq, 1
    mov     rdi, rbx
    call    scaffold_distance_clear
    mov     rdi, rbx
    call    scaffold_distance_get
    RCHK    n_sd_clr, 0

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
