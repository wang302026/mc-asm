.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 16 batch M selftests: creeper_swell, ghast_fireball, wolf_anger, sculk_vein
# ---------------------------------------------------------------------------

.macro MCHK lbl, val
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16m_chk
.endm

.section .bss
.align 16
s16m_buf:  .skip 64
s16m_buf2: .skip 64

.section .rodata
# creeper_swell
n_c_cre:   .asciz "creeper.create.nonnull"
n_c_s0:    .asciz "creeper.create.swell0"
n_c_i0:    .asciz "creeper.create.ignited0"
n_c_e0:    .asciz "creeper.create.exploded0"
n_c_df0:   .asciz "creeper.defuse.idle0"
n_c_tk0:   .asciz "creeper.tick.idle0"
n_c_ig:    .asciz "creeper.ignite.1"
n_c_ig1:   .asciz "creeper.ignite.ignited1"
n_c_ig2:   .asciz "creeper.ignite.again0"
n_c_tk28:  .asciz "creeper.tick28.swell28_0"
n_c_s28:   .asciz "creeper.ignited.swell28"
n_c_tk29:  .asciz "creeper.tick29.swell29_0"
n_c_s29:   .asciz "creeper.ignited.swell29"
n_c_tk30:  .asciz "creeper.tick30.explode1"
n_c_s30:   .asciz "creeper.explode.swell30"
n_c_i0b:   .asciz "creeper.explode.ignited0"
n_c_e1:    .asciz "creeper.explode.exploded1"
n_c_tk31:  .asciz "creeper.tick.exploded0"
n_c_df1:   .asciz "creeper.defuse.exploded0"
n_c_ig3:   .asciz "creeper.ignite.exploded0"
n_c_rs:    .asciz "creeper.reset.1"
n_c_rs0:   .asciz "creeper.reset.zero"
n_c_gn:    .asciz "creeper.gets.null_m1"
n_c_bn:    .asciz "creeper.flags.null0"
n_c_ign:   .asciz "creeper.ignite.null0"
n_c_tkn:   .asciz "creeper.tick.null_m1"
n_c_dfn:   .asciz "creeper.defuse.null0"
n_c_rsn:   .asciz "creeper.reset.null0"
n_c_cpn:   .asciz "creeper.copy.null0"
n_c_cp:    .asciz "creeper.copy.1"
n_c_eq:    .asciz "creeper.copy.equals1"
n_c_eq0:   .asciz "creeper.mutated.equals0"
n_c_cp2:   .asciz "creeper.copy.restore1"
n_c_sern:  .asciz "creeper.ser.null0"
n_c_serc:  .asciz "creeper.ser.cap23_0"
n_c_ser:   .asciz "creeper.ser.len24"
n_c_serm:  .asciz "creeper.ser.magic"
n_c_sers:  .asciz "creeper.ser.swell5"
n_c_seri:  .asciz "creeper.ser.ignited1"
n_c_sere:  .asciz "creeper.ser.exploded0"
n_c_serr:  .asciz "creeper.ser.reserved0"
n_c_serb1: .asciz "creeper.ser.swell31_0"
n_c_serb2: .asciz "creeper.ser.ign_and_exp_0"
n_c_serb3: .asciz "creeper.ser.exp_swell29_0"
n_c_serb4: .asciz "creeper.ser.unignited_swell5_0"
n_c_den:   .asciz "creeper.deser.len23_0"
n_c_dem:   .asciz "creeper.deser.bad_magic0"
n_c_de:    .asciz "creeper.deser.ok"
n_c_deeq:  .asciz "creeper.deser.equals1"
n_c_deb1:  .asciz "creeper.deser.swell31_0"
n_c_deb2:  .asciz "creeper.deser.ign_and_exp_0"
n_c_deb3:  .asciz "creeper.deser.exp_swell29_0"
n_c_deb4:  .asciz "creeper.deser.unignited_swell5_0"
n_c_clr:   .asciz "creeper.clear.resets"

# ghast_fireball
n_g_crx:   .asciz "ghast.create.x_out_null"
n_g_cry:   .asciz "ghast.create.y_out_null"
n_g_crz:   .asciz "ghast.create.z_out_null"
n_g_cre:   .asciz "ghast.create.nonnull"
n_g_x:     .asciz "ghast.create.x7"
n_g_y:     .asciz "ghast.create.y8"
n_g_z:     .asciz "ghast.create.z9"
n_g_c0:    .asciz "ghast.create.charge0"
n_g_rd0:   .asciz "ghast.create.ready0"
n_g_tk19:  .asciz "ghast.tick19.charge19_0"
n_g_c19:   .asciz "ghast.tick19.charge19"
n_g_tk20:  .asciz "ghast.tick20.reach20_1"
n_g_c20:   .asciz "ghast.tick20.charge20"
n_g_rd1:   .asciz "ghast.tick20.ready1"
n_g_tk21:  .asciz "ghast.tick21.capped_0"
n_g_c20b:  .asciz "ghast.tick21.charge20"
n_g_rs:    .asciz "ghast.reset.1"
n_g_rs0:   .asciz "ghast.reset.charge0"
n_g_gn:    .asciz "ghast.gets.null_m1"
n_g_rdn:   .asciz "ghast.ready.null0"
n_g_tkn:   .asciz "ghast.tick.null_m1"
n_g_rsn:   .asciz "ghast.reset.null0"
n_g_cpn:   .asciz "ghast.copy.null0"
n_g_cp:    .asciz "ghast.copy.1"
n_g_eq:    .asciz "ghast.copy.equals1"
n_g_eq0:   .asciz "ghast.mutated.equals0"
n_g_cp2:   .asciz "ghast.copy.restore1"
n_g_sern:  .asciz "ghast.ser.null0"
n_g_serc:  .asciz "ghast.ser.cap23_0"
n_g_ser:   .asciz "ghast.ser.len24"
n_g_serm:  .asciz "ghast.ser.magic"
n_g_serx:  .asciz "ghast.ser.x7"
n_g_sery:  .asciz "ghast.ser.y8"
n_g_serz:  .asciz "ghast.ser.z9"
n_g_serc0: .asciz "ghast.ser.charge4"
n_g_serr:  .asciz "ghast.ser.reserved0"
n_g_serb1: .asciz "ghast.ser.x1001_0"
n_g_serb2: .asciz "ghast.ser.y_neg1001_0"
n_g_serb3: .asciz "ghast.ser.charge21_0"
n_g_den:   .asciz "ghast.deser.len23_0"
n_g_dem:   .asciz "ghast.deser.bad_magic0"
n_g_de:    .asciz "ghast.deser.ok"
n_g_deeq:  .asciz "ghast.deser.equals1"
n_g_deb1:  .asciz "ghast.deser.x1001_0"
n_g_deb2:  .asciz "ghast.deser.y_neg1001_0"
n_g_deb3:  .asciz "ghast.deser.charge21_0"
n_g_clr:   .asciz "ghast.clear.resets"

# wolf_anger
n_w_cr2:   .asciz "wolf.create.tame2_null"
n_w_cre:   .asciz "wolf.create.nonnull"
n_w_a0:    .asciz "wolf.create.anger0"
n_w_t0:    .asciz "wolf.create.tame0"
n_w_ia0:   .asciz "wolf.create.is_angry0"
n_w_tame1: .asciz "wolf.create.tame1"
n_w_it1:   .asciz "wolf.create.is_tame1"
n_w_pv0:   .asciz "wolf.provoke.0_invalid"
n_w_pv101: .asciz "wolf.provoke.101_invalid"
n_w_pv20:  .asciz "wolf.provoke.20_returns20"
n_w_a20:   .asciz "wolf.provoke.20_anger20"
n_w_ia20:  .asciz "wolf.provoke.20_not_angry"
n_w_pv30:  .asciz "wolf.provoke.30_returns50"
n_w_a50:   .asciz "wolf.provoke.30_anger50"
n_w_ia50:  .asciz "wolf.provoke.30_angry1"
n_w_cm100: .asciz "wolf.calm.100_returns0"
n_w_cm101: .asciz "wolf.calm.101_invalid"
n_w_pv100: .asciz "wolf.provoke.100_returns100"
n_w_pv5:   .asciz "wolf.provoke.capped100"
n_w_tk:    .asciz "wolf.tick.99"
n_w_rs:    .asciz "wolf.reset.1"
n_w_rs0:   .asciz "wolf.reset.anger0"
n_w_gn:    .asciz "wolf.get_anger.null_m1"
n_w_tn:    .asciz "wolf.get_tame.null0"
n_w_bn:    .asciz "wolf.flags.null0"
n_w_pvn:   .asciz "wolf.provoke.null_m1"
n_w_cmn:   .asciz "wolf.calm.null_m1"
n_w_tkn:   .asciz "wolf.tick.null_m1"
n_w_rsn:   .asciz "wolf.reset.null0"
n_w_cpn:   .asciz "wolf.copy.null0"
n_w_cp:    .asciz "wolf.copy.1"
n_w_eq:    .asciz "wolf.copy.equals1"
n_w_eq0:   .asciz "wolf.mutated.equals0"
n_w_cp2:   .asciz "wolf.copy.restore1"
n_w_sern:  .asciz "wolf.ser.null0"
n_w_serc:  .asciz "wolf.ser.cap23_0"
n_w_ser:   .asciz "wolf.ser.len24"
n_w_serm:  .asciz "wolf.ser.magic"
n_w_sera:  .asciz "wolf.ser.anger40"
n_w_sert:  .asciz "wolf.ser.tame1"
n_w_serr1: .asciz "wolf.ser.res12_0"
n_w_serr2: .asciz "wolf.ser.res16_0"
n_w_serr3: .asciz "wolf.ser.res20_0"
n_w_serb1: .asciz "wolf.ser.anger101_0"
n_w_serb2: .asciz "wolf.ser.tame2_0"
n_w_den:   .asciz "wolf.deser.len23_0"
n_w_dem:   .asciz "wolf.deser.bad_magic0"
n_w_de:    .asciz "wolf.deser.ok"
n_w_deeq:  .asciz "wolf.deser.equals1"
n_w_deb1:  .asciz "wolf.deser.anger101_0"
n_w_deb2:  .asciz "wolf.deser.tame2_0"
n_w_clr:   .asciz "wolf.clear.resets"

# sculk_vein
n_s_crn:   .asciz "vein.create.neg1_null"
n_s_cr5:   .asciz "vein.create.charges5_null"
n_s_cre:   .asciz "vein.create.nonnull"
n_s_c3:    .asciz "vein.create.charges3"
n_s_t0:    .asciz "vein.create.ticks0"
n_s_sc5:   .asciz "vein.set_charges.5_0"
n_s_sc0:   .asciz "vein.set_charges.0_1"
n_s_tk0:   .asciz "vein.tick.idle0"
n_s_sc2:   .asciz "vein.set_charges.2_1"
n_s_c2:    .asciz "vein.set_charges.charges2"
n_s_tk98:  .asciz "vein.tick98.ticks98_0"
n_s_t98:   .asciz "vein.tick98.ticks98"
n_s_tk99:  .asciz "vein.tick99.ticks99_0"
n_s_t99:   .asciz "vein.tick99.ticks99"
n_s_tk100: .asciz "vein.tick100.spread1"
n_s_c0:    .asciz "vein.spread.charges0"
n_s_t0b:   .asciz "vein.spread.ticks0"
n_s_rs:    .asciz "vein.reset.1"
n_s_sc4:   .asciz "vein.set_charges.4_1"
n_s_tk1:   .asciz "vein.tick.ticks1_0"
n_s_t1:    .asciz "vein.tick.ticks1"
n_s_sc1:   .asciz "vein.set_charges.1_clears_ticks1"
n_s_t0c:   .asciz "vein.set_charges.ticks0"
n_s_gn:    .asciz "vein.gets.null_m1"
n_s_scn:   .asciz "vein.set_charges.null0"
n_s_tkn:   .asciz "vein.tick.null_m1"
n_s_rsn:   .asciz "vein.reset.null0"
n_s_cpn:   .asciz "vein.copy.null0"
n_s_cp:    .asciz "vein.copy.1"
n_s_eq:    .asciz "vein.copy.equals1"
n_s_eq0:   .asciz "vein.mutated.equals0"
n_s_cp2:   .asciz "vein.copy.restore1"
n_s_sern:  .asciz "vein.ser.null0"
n_s_serc:  .asciz "vein.ser.cap23_0"
n_s_ser:   .asciz "vein.ser.len24"
n_s_serm:  .asciz "vein.ser.magic"
n_s_serc2: .asciz "vein.ser.charges2"
n_s_sert:  .asciz "vein.ser.ticks5"
n_s_serr1: .asciz "vein.ser.res12_0"
n_s_serr2: .asciz "vein.ser.res16_0"
n_s_serr3: .asciz "vein.ser.res20_0"
n_s_serb1: .asciz "vein.ser.charges5_0"
n_s_serb2: .asciz "vein.ser.ticks101_0"
n_s_serb3: .asciz "vein.ser.charges0_ticks1_0"
n_s_den:   .asciz "vein.deser.len23_0"
n_s_dem:   .asciz "vein.deser.bad_magic0"
n_s_de:    .asciz "vein.deser.ok"
n_s_deeq:  .asciz "vein.deser.equals1"
n_s_deb1:  .asciz "vein.deser.charges5_0"
n_s_deb2:  .asciz "vein.deser.ticks101_0"
n_s_deb3:  .asciz "vein.deser.charges0_ticks1_0"
n_s_clr:   .asciz "vein.clear.resets"

.section .text

.type t16m_chk, @function
t16m_chk:
    jmp     rt_check_eq

.global selftest16m_main
.type selftest16m_main, @function
selftest16m_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ============================== creeper_swell ==============================
    call    creeper_swell_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_c_cre]
    call    t16m_chk
    mov     rdi, rbx
    call    creeper_swell_get_swell
    MCHK    n_c_s0, 0
    mov     rdi, rbx
    call    creeper_swell_is_ignited
    MCHK    n_c_i0, 0
    mov     rdi, rbx
    call    creeper_swell_is_exploded
    MCHK    n_c_e0, 0
    mov     rdi, rbx
    call    creeper_swell_defuse
    MCHK    n_c_df0, 0
    mov     rdi, rbx
    call    creeper_swell_tick
    MCHK    n_c_tk0, 0
    mov     rdi, rbx
    call    creeper_swell_ignite
    MCHK    n_c_ig, 1
    mov     rdi, rbx
    call    creeper_swell_is_ignited
    MCHK    n_c_ig1, 1
    mov     rdi, rbx
    call    creeper_swell_ignite
    MCHK    n_c_ig2, 0
    mov     r14d, 28
.Lc_loop:
    mov     rdi, rbx
    call    creeper_swell_tick
    dec     r14d
    jnz     .Lc_loop
    MCHK    n_c_tk28, 0
    mov     rdi, rbx
    call    creeper_swell_get_swell
    MCHK    n_c_s28, 28
    mov     rdi, rbx
    call    creeper_swell_tick
    MCHK    n_c_tk29, 0
    mov     rdi, rbx
    call    creeper_swell_get_swell
    MCHK    n_c_s29, 29
    mov     rdi, rbx
    call    creeper_swell_tick
    MCHK    n_c_tk30, 1
    mov     rdi, rbx
    call    creeper_swell_get_swell
    MCHK    n_c_s30, 30
    mov     rdi, rbx
    call    creeper_swell_is_ignited
    MCHK    n_c_i0b, 0
    mov     rdi, rbx
    call    creeper_swell_is_exploded
    MCHK    n_c_e1, 1
    mov     rdi, rbx
    call    creeper_swell_tick
    MCHK    n_c_tk31, 0
    mov     rdi, rbx
    call    creeper_swell_defuse
    MCHK    n_c_df1, 0
    mov     rdi, rbx
    call    creeper_swell_ignite
    MCHK    n_c_ig3, 0
    mov     rdi, rbx
    call    creeper_swell_reset
    MCHK    n_c_rs, 1
    mov     rdi, rbx
    call    creeper_swell_get_swell
    MCHK    n_c_rs0, 0
    mov     rdi, rbx
    call    creeper_swell_is_exploded
    MCHK    n_c_rs0, 0
    xor     edi, edi
    call    creeper_swell_get_swell
    MCHK    n_c_gn, -1
    xor     edi, edi
    call    creeper_swell_is_ignited
    MCHK    n_c_bn, 0
    xor     edi, edi
    call    creeper_swell_is_exploded
    MCHK    n_c_bn, 0
    xor     edi, edi
    call    creeper_swell_ignite
    MCHK    n_c_ign, 0
    xor     edi, edi
    call    creeper_swell_tick
    MCHK    n_c_tkn, -1
    xor     edi, edi
    call    creeper_swell_defuse
    MCHK    n_c_dfn, 0
    xor     edi, edi
    call    creeper_swell_reset
    MCHK    n_c_rsn, 0
    # state swell5 ignited1
    mov     rdi, rbx
    call    creeper_swell_ignite
    mov     r14d, 5
.Lc_t5:
    mov     rdi, rbx
    call    creeper_swell_tick
    dec     r14d
    jnz     .Lc_t5
    call    creeper_swell_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    creeper_swell_copy
    MCHK    n_c_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    creeper_swell_copy
    MCHK    n_c_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    creeper_swell_equals
    MCHK    n_c_eq, 1
    mov     rdi, r12
    call    creeper_swell_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    creeper_swell_equals
    MCHK    n_c_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    creeper_swell_copy
    MCHK    n_c_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16m_buf]
    mov     edx, 24
    call    creeper_swell_serialize
    MCHK    n_c_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16m_buf]
    mov     edx, 23
    call    creeper_swell_serialize
    MCHK    n_c_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16m_buf]
    mov     edx, 24
    call    creeper_swell_serialize
    MCHK    n_c_ser, 24
    mov     eax, dword ptr [rip + s16m_buf]
    MCHK    n_c_serm, 0x31505243
    mov     eax, dword ptr [rip + s16m_buf + 4]
    MCHK    n_c_sers, 5
    mov     eax, dword ptr [rip + s16m_buf + 8]
    MCHK    n_c_seri, 1
    mov     eax, dword ptr [rip + s16m_buf + 12]
    MCHK    n_c_sere, 0
    mov     eax, dword ptr [rip + s16m_buf + 16]
    MCHK    n_c_serr, 0
    mov     eax, dword ptr [rip + s16m_buf + 20]
    MCHK    n_c_serr, 0
    call    creeper_swell_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    creeper_swell_copy
    mov     dword ptr [r13 + 0], 31
    mov     rdi, r13
    lea     rsi, [rip + s16m_buf2]
    mov     edx, 24
    call    creeper_swell_serialize
    MCHK    n_c_serb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    creeper_swell_copy
    mov     dword ptr [r13 + 8], 1
    mov     rdi, r13
    lea     rsi, [rip + s16m_buf2]
    mov     edx, 24
    call    creeper_swell_serialize
    MCHK    n_c_serb2, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    creeper_swell_copy
    mov     dword ptr [r13 + 0], 29
    mov     dword ptr [r13 + 4], 0
    mov     dword ptr [r13 + 8], 1
    mov     rdi, r13
    lea     rsi, [rip + s16m_buf2]
    mov     edx, 24
    call    creeper_swell_serialize
    MCHK    n_c_serb3, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    creeper_swell_copy
    mov     dword ptr [r13 + 4], 0
    mov     rdi, r13
    lea     rsi, [rip + s16m_buf2]
    mov     edx, 24
    call    creeper_swell_serialize
    MCHK    n_c_serb4, 0
    lea     rdi, [rip + s16m_buf]
    mov     esi, 23
    call    creeper_swell_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_c_den]
    call    t16m_chk
    lea     rdi, [rip + s16m_buf2]
    lea     rsi, [rip + s16m_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16m_buf2], 0x31505244
    lea     rdi, [rip + s16m_buf2]
    mov     esi, 24
    call    creeper_swell_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_c_dem]
    call    t16m_chk
    lea     rdi, [rip + s16m_buf]
    mov     esi, 24
    call    creeper_swell_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_c_de]
    call    t16m_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    creeper_swell_equals
    MCHK    n_c_deeq, 1
    lea     rdi, [rip + s16m_buf2]
    lea     rsi, [rip + s16m_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16m_buf2 + 4], 31
    lea     rdi, [rip + s16m_buf2]
    mov     esi, 24
    call    creeper_swell_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_c_deb1]
    call    t16m_chk
    lea     rdi, [rip + s16m_buf2]
    lea     rsi, [rip + s16m_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16m_buf2 + 12], 1
    lea     rdi, [rip + s16m_buf2]
    mov     esi, 24
    call    creeper_swell_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_c_deb2]
    call    t16m_chk
    lea     rdi, [rip + s16m_buf2]
    lea     rsi, [rip + s16m_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16m_buf2 + 4], 29
    mov     dword ptr [rip + s16m_buf2 + 8], 0
    mov     dword ptr [rip + s16m_buf2 + 12], 1
    lea     rdi, [rip + s16m_buf2]
    mov     esi, 24
    call    creeper_swell_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_c_deb3]
    call    t16m_chk
    lea     rdi, [rip + s16m_buf2]
    lea     rsi, [rip + s16m_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16m_buf2 + 8], 0
    lea     rdi, [rip + s16m_buf2]
    mov     esi, 24
    call    creeper_swell_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_c_deb4]
    call    t16m_chk
    mov     rdi, rbx
    call    creeper_swell_clear
    mov     rdi, rbx
    call    creeper_swell_get_swell
    MCHK    n_c_clr, 0
    mov     rdi, rbx
    call    creeper_swell_is_ignited
    MCHK    n_c_clr, 0

# ============================== ghast_fireball =============================
    mov     edi, 1001
    xor     esi, esi
    xor     edx, edx
    call    ghast_fireball_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_g_crx]
    call    t16m_chk
    xor     edi, edi
    mov     esi, -1001
    xor     edx, edx
    call    ghast_fireball_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_g_cry]
    call    t16m_chk
    xor     edi, edi
    xor     esi, esi
    mov     edx, 1001
    call    ghast_fireball_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_g_crz]
    call    t16m_chk
    mov     edi, 7
    mov     esi, 8
    mov     edx, 9
    call    ghast_fireball_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_g_cre]
    call    t16m_chk
    mov     rdi, rbx
    call    ghast_fireball_get_x
    MCHK    n_g_x, 7
    mov     rdi, rbx
    call    ghast_fireball_get_y
    MCHK    n_g_y, 8
    mov     rdi, rbx
    call    ghast_fireball_get_z
    MCHK    n_g_z, 9
    mov     rdi, rbx
    call    ghast_fireball_get_charge
    MCHK    n_g_c0, 0
    mov     rdi, rbx
    call    ghast_fireball_is_ready
    MCHK    n_g_rd0, 0
    mov     r14d, 19
.Lg_loop:
    mov     rdi, rbx
    call    ghast_fireball_tick_charge
    dec     r14d
    jnz     .Lg_loop
    MCHK    n_g_tk19, 0
    mov     rdi, rbx
    call    ghast_fireball_get_charge
    MCHK    n_g_c19, 19
    mov     rdi, rbx
    call    ghast_fireball_tick_charge
    MCHK    n_g_tk20, 1
    mov     rdi, rbx
    call    ghast_fireball_get_charge
    MCHK    n_g_c20, 20
    mov     rdi, rbx
    call    ghast_fireball_is_ready
    MCHK    n_g_rd1, 1
    mov     rdi, rbx
    call    ghast_fireball_tick_charge
    MCHK    n_g_tk21, 0
    mov     rdi, rbx
    call    ghast_fireball_get_charge
    MCHK    n_g_c20b, 20
    mov     rdi, rbx
    call    ghast_fireball_reset
    MCHK    n_g_rs, 1
    mov     rdi, rbx
    call    ghast_fireball_get_charge
    MCHK    n_g_rs0, 0
    xor     edi, edi
    call    ghast_fireball_get_x
    MCHK    n_g_gn, -1
    xor     edi, edi
    call    ghast_fireball_get_y
    MCHK    n_g_gn, -1
    xor     edi, edi
    call    ghast_fireball_get_z
    MCHK    n_g_gn, -1
    xor     edi, edi
    call    ghast_fireball_get_charge
    MCHK    n_g_gn, -1
    xor     edi, edi
    call    ghast_fireball_is_ready
    MCHK    n_g_rdn, 0
    xor     edi, edi
    call    ghast_fireball_tick_charge
    MCHK    n_g_tkn, -1
    xor     edi, edi
    call    ghast_fireball_reset
    MCHK    n_g_rsn, 0
    mov     r14d, 4
.Lg_t4:
    mov     rdi, rbx
    call    ghast_fireball_tick_charge
    dec     r14d
    jnz     .Lg_t4
    mov     edi, 1
    mov     esi, 2
    mov     edx, 3
    call    ghast_fireball_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    ghast_fireball_copy
    MCHK    n_g_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    ghast_fireball_copy
    MCHK    n_g_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    ghast_fireball_equals
    MCHK    n_g_eq, 1
    mov     rdi, r12
    call    ghast_fireball_tick_charge
    mov     rdi, r12
    mov     rsi, rbx
    call    ghast_fireball_equals
    MCHK    n_g_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    ghast_fireball_copy
    MCHK    n_g_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16m_buf]
    mov     edx, 24
    call    ghast_fireball_serialize
    MCHK    n_g_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16m_buf]
    mov     edx, 23
    call    ghast_fireball_serialize
    MCHK    n_g_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16m_buf]
    mov     edx, 24
    call    ghast_fireball_serialize
    MCHK    n_g_ser, 24
    mov     eax, dword ptr [rip + s16m_buf]
    MCHK    n_g_serm, 0x31464847
    mov     eax, dword ptr [rip + s16m_buf + 4]
    MCHK    n_g_serx, 7
    mov     eax, dword ptr [rip + s16m_buf + 8]
    MCHK    n_g_sery, 8
    mov     eax, dword ptr [rip + s16m_buf + 12]
    MCHK    n_g_serz, 9
    mov     eax, dword ptr [rip + s16m_buf + 16]
    MCHK    n_g_serc0, 4
    mov     eax, dword ptr [rip + s16m_buf + 20]
    MCHK    n_g_serr, 0
    mov     edi, 7
    mov     esi, 8
    mov     edx, 9
    call    ghast_fireball_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    ghast_fireball_copy
    mov     dword ptr [r13 + 0], 1001
    mov     rdi, r13
    lea     rsi, [rip + s16m_buf2]
    mov     edx, 24
    call    ghast_fireball_serialize
    MCHK    n_g_serb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    ghast_fireball_copy
    mov     dword ptr [r13 + 4], -1001
    mov     rdi, r13
    lea     rsi, [rip + s16m_buf2]
    mov     edx, 24
    call    ghast_fireball_serialize
    MCHK    n_g_serb2, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    ghast_fireball_copy
    mov     dword ptr [r13 + 12], 21
    mov     rdi, r13
    lea     rsi, [rip + s16m_buf2]
    mov     edx, 24
    call    ghast_fireball_serialize
    MCHK    n_g_serb3, 0
    lea     rdi, [rip + s16m_buf]
    mov     esi, 23
    call    ghast_fireball_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_g_den]
    call    t16m_chk
    lea     rdi, [rip + s16m_buf2]
    lea     rsi, [rip + s16m_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16m_buf2], 0x31464848
    lea     rdi, [rip + s16m_buf2]
    mov     esi, 24
    call    ghast_fireball_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_g_dem]
    call    t16m_chk
    lea     rdi, [rip + s16m_buf]
    mov     esi, 24
    call    ghast_fireball_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_g_de]
    call    t16m_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    ghast_fireball_equals
    MCHK    n_g_deeq, 1
    lea     rdi, [rip + s16m_buf2]
    lea     rsi, [rip + s16m_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16m_buf2 + 4], 1001
    lea     rdi, [rip + s16m_buf2]
    mov     esi, 24
    call    ghast_fireball_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_g_deb1]
    call    t16m_chk
    lea     rdi, [rip + s16m_buf2]
    lea     rsi, [rip + s16m_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16m_buf2 + 8], -1001
    lea     rdi, [rip + s16m_buf2]
    mov     esi, 24
    call    ghast_fireball_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_g_deb2]
    call    t16m_chk
    lea     rdi, [rip + s16m_buf2]
    lea     rsi, [rip + s16m_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16m_buf2 + 16], 21
    lea     rdi, [rip + s16m_buf2]
    mov     esi, 24
    call    ghast_fireball_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_g_deb3]
    call    t16m_chk
    mov     rdi, rbx
    call    ghast_fireball_clear
    mov     rdi, rbx
    call    ghast_fireball_get_x
    MCHK    n_g_clr, 0
    mov     rdi, rbx
    call    ghast_fireball_is_ready
    MCHK    n_g_clr, 0

# ================================ wolf_anger ================================
    mov     edi, 2
    call    wolf_anger_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_w_cr2]
    call    t16m_chk
    xor     edi, edi
    call    wolf_anger_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_w_cre]
    call    t16m_chk
    mov     rdi, rbx
    call    wolf_anger_get_anger
    MCHK    n_w_a0, 0
    mov     rdi, rbx
    call    wolf_anger_get_tame
    MCHK    n_w_t0, 0
    mov     rdi, rbx
    call    wolf_anger_is_angry
    MCHK    n_w_ia0, 0
    mov     edi, 1
    call    wolf_anger_create
    mov     r12, rax
    mov     rdi, r12
    call    wolf_anger_get_tame
    MCHK    n_w_tame1, 1
    mov     rdi, r12
    call    wolf_anger_is_tame
    MCHK    n_w_it1, 1
    mov     rdi, rbx
    xor     esi, esi
    call    wolf_anger_provoke
    MCHK    n_w_pv0, -1
    mov     rdi, rbx
    mov     esi, 101
    call    wolf_anger_provoke
    MCHK    n_w_pv101, -1
    mov     rdi, rbx
    mov     esi, 20
    call    wolf_anger_provoke
    MCHK    n_w_pv20, 20
    mov     rdi, rbx
    call    wolf_anger_get_anger
    MCHK    n_w_a20, 20
    mov     rdi, rbx
    call    wolf_anger_is_angry
    MCHK    n_w_ia20, 0
    mov     rdi, rbx
    mov     esi, 30
    call    wolf_anger_provoke
    MCHK    n_w_pv30, 50
    mov     rdi, rbx
    call    wolf_anger_get_anger
    MCHK    n_w_a50, 50
    mov     rdi, rbx
    call    wolf_anger_is_angry
    MCHK    n_w_ia50, 1
    mov     rdi, rbx
    mov     esi, 100
    call    wolf_anger_calm
    MCHK    n_w_cm100, 0
    mov     rdi, rbx
    mov     esi, 101
    call    wolf_anger_calm
    MCHK    n_w_cm101, -1
    mov     rdi, rbx
    mov     esi, 100
    call    wolf_anger_provoke
    MCHK    n_w_pv100, 100
    mov     rdi, rbx
    mov     esi, 5
    call    wolf_anger_provoke
    MCHK    n_w_pv5, 100
    mov     rdi, rbx
    call    wolf_anger_tick
    MCHK    n_w_tk, 99
    mov     rdi, rbx
    call    wolf_anger_reset
    MCHK    n_w_rs, 1
    mov     rdi, rbx
    call    wolf_anger_get_anger
    MCHK    n_w_rs0, 0
    xor     edi, edi
    call    wolf_anger_get_anger
    MCHK    n_w_gn, -1
    xor     edi, edi
    call    wolf_anger_get_tame
    MCHK    n_w_tn, 0
    xor     edi, edi
    call    wolf_anger_is_tame
    MCHK    n_w_bn, 0
    xor     edi, edi
    call    wolf_anger_is_angry
    MCHK    n_w_bn, 0
    xor     edi, edi
    mov     esi, 10
    call    wolf_anger_provoke
    MCHK    n_w_pvn, -1
    xor     edi, edi
    mov     esi, 10
    call    wolf_anger_calm
    MCHK    n_w_cmn, -1
    xor     edi, edi
    call    wolf_anger_tick
    MCHK    n_w_tkn, -1
    xor     edi, edi
    call    wolf_anger_reset
    MCHK    n_w_rsn, 0
    # state rbx: tame0; r12 tame1. use r12 for canonical anger40
    mov     rdi, r12
    mov     esi, 40
    call    wolf_anger_provoke
    xor     edi, edi
    call    wolf_anger_create
    mov     r13, rax
    xor     edi, edi
    mov     rsi, r12
    call    wolf_anger_copy
    MCHK    n_w_cpn, 0
    mov     rdi, r13
    mov     rsi, r12
    call    wolf_anger_copy
    MCHK    n_w_cp, 1
    mov     rdi, r13
    mov     rsi, r12
    call    wolf_anger_equals
    MCHK    n_w_eq, 1
    mov     rdi, r13
    call    wolf_anger_tick
    mov     rdi, r13
    mov     rsi, r12
    call    wolf_anger_equals
    MCHK    n_w_eq0, 0
    mov     rdi, r13
    mov     rsi, r12
    call    wolf_anger_copy
    MCHK    n_w_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16m_buf]
    mov     edx, 24
    call    wolf_anger_serialize
    MCHK    n_w_sern, 0
    mov     rdi, r12
    lea     rsi, [rip + s16m_buf]
    mov     edx, 23
    call    wolf_anger_serialize
    MCHK    n_w_serc, 0
    mov     rdi, r12
    lea     rsi, [rip + s16m_buf]
    mov     edx, 24
    call    wolf_anger_serialize
    MCHK    n_w_ser, 24
    mov     eax, dword ptr [rip + s16m_buf]
    MCHK    n_w_serm, 0x31464C57
    mov     eax, dword ptr [rip + s16m_buf + 4]
    MCHK    n_w_sera, 40
    mov     eax, dword ptr [rip + s16m_buf + 8]
    MCHK    n_w_sert, 1
    mov     eax, dword ptr [rip + s16m_buf + 12]
    MCHK    n_w_serr1, 0
    mov     eax, dword ptr [rip + s16m_buf + 16]
    MCHK    n_w_serr2, 0
    mov     eax, dword ptr [rip + s16m_buf + 20]
    MCHK    n_w_serr3, 0
    mov     edi, 1
    call    wolf_anger_create
    mov     r14, rax
    mov     rdi, r14
    mov     rsi, r12
    call    wolf_anger_copy
    mov     dword ptr [r14 + 0], 101
    mov     rdi, r14
    lea     rsi, [rip + s16m_buf2]
    mov     edx, 24
    call    wolf_anger_serialize
    MCHK    n_w_serb1, 0
    mov     rdi, r14
    mov     rsi, r12
    call    wolf_anger_copy
    mov     dword ptr [r14 + 4], 2
    mov     rdi, r14
    lea     rsi, [rip + s16m_buf2]
    mov     edx, 24
    call    wolf_anger_serialize
    MCHK    n_w_serb2, 0
    lea     rdi, [rip + s16m_buf]
    mov     esi, 23
    call    wolf_anger_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_w_den]
    call    t16m_chk
    lea     rdi, [rip + s16m_buf2]
    lea     rsi, [rip + s16m_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16m_buf2], 0x31464C58
    lea     rdi, [rip + s16m_buf2]
    mov     esi, 24
    call    wolf_anger_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_w_dem]
    call    t16m_chk
    lea     rdi, [rip + s16m_buf]
    mov     esi, 24
    call    wolf_anger_deserialize
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_w_de]
    call    t16m_chk
    mov     rdi, r13
    mov     rsi, r12
    call    wolf_anger_equals
    MCHK    n_w_deeq, 1
    lea     rdi, [rip + s16m_buf2]
    lea     rsi, [rip + s16m_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16m_buf2 + 4], 101
    lea     rdi, [rip + s16m_buf2]
    mov     esi, 24
    call    wolf_anger_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_w_deb1]
    call    t16m_chk
    lea     rdi, [rip + s16m_buf2]
    lea     rsi, [rip + s16m_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16m_buf2 + 8], 2
    lea     rdi, [rip + s16m_buf2]
    mov     esi, 24
    call    wolf_anger_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_w_deb2]
    call    t16m_chk
    mov     rdi, r12
    call    wolf_anger_clear
    mov     rdi, r12
    call    wolf_anger_get_anger
    MCHK    n_w_clr, 0
    mov     rdi, r12
    call    wolf_anger_get_tame
    MCHK    n_w_clr, 0

# ================================ sculk_vein ===============================
    mov     edi, -1
    call    sculk_vein_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_s_crn]
    call    t16m_chk
    mov     edi, 5
    call    sculk_vein_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_s_cr5]
    call    t16m_chk
    mov     edi, 3
    call    sculk_vein_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_s_cre]
    call    t16m_chk
    mov     rdi, rbx
    call    sculk_vein_get_charges
    MCHK    n_s_c3, 3
    mov     rdi, rbx
    call    sculk_vein_get_ticks
    MCHK    n_s_t0, 0
    mov     rdi, rbx
    mov     esi, 5
    call    sculk_vein_set_charges
    MCHK    n_s_sc5, 0
    mov     rdi, rbx
    xor     esi, esi
    call    sculk_vein_set_charges
    MCHK    n_s_sc0, 1
    mov     rdi, rbx
    call    sculk_vein_tick
    MCHK    n_s_tk0, 0
    mov     rdi, rbx
    mov     esi, 2
    call    sculk_vein_set_charges
    MCHK    n_s_sc2, 1
    mov     rdi, rbx
    call    sculk_vein_get_charges
    MCHK    n_s_c2, 2
    mov     r14d, 98
.Ls_loop:
    mov     rdi, rbx
    call    sculk_vein_tick
    dec     r14d
    jnz     .Ls_loop
    MCHK    n_s_tk98, 0
    mov     rdi, rbx
    call    sculk_vein_get_ticks
    MCHK    n_s_t98, 98
    mov     rdi, rbx
    call    sculk_vein_tick
    MCHK    n_s_tk99, 0
    mov     rdi, rbx
    call    sculk_vein_get_ticks
    MCHK    n_s_t99, 99
    mov     rdi, rbx
    call    sculk_vein_tick
    MCHK    n_s_tk100, 1
    mov     rdi, rbx
    call    sculk_vein_get_charges
    MCHK    n_s_c0, 0
    mov     rdi, rbx
    call    sculk_vein_get_ticks
    MCHK    n_s_t0b, 0
    mov     rdi, rbx
    call    sculk_vein_reset
    MCHK    n_s_rs, 1
    mov     rdi, rbx
    mov     esi, 4
    call    sculk_vein_set_charges
    MCHK    n_s_sc4, 1
    mov     rdi, rbx
    call    sculk_vein_tick
    MCHK    n_s_tk1, 0
    mov     rdi, rbx
    call    sculk_vein_get_ticks
    MCHK    n_s_t1, 1
    mov     rdi, rbx
    mov     esi, 1
    call    sculk_vein_set_charges
    MCHK    n_s_sc1, 1
    mov     rdi, rbx
    call    sculk_vein_get_ticks
    MCHK    n_s_t0c, 0
    xor     edi, edi
    call    sculk_vein_get_charges
    MCHK    n_s_gn, -1
    xor     edi, edi
    call    sculk_vein_get_ticks
    MCHK    n_s_gn, -1
    xor     edi, edi
    mov     esi, 1
    call    sculk_vein_set_charges
    MCHK    n_s_scn, 0
    xor     edi, edi
    call    sculk_vein_tick
    MCHK    n_s_tkn, -1
    xor     edi, edi
    call    sculk_vein_reset
    MCHK    n_s_rsn, 0
    mov     rdi, rbx
    mov     esi, 2
    call    sculk_vein_set_charges
    mov     r14d, 5
.Ls_t5:
    mov     rdi, rbx
    call    sculk_vein_tick
    dec     r14d
    jnz     .Ls_t5
    mov     edi, 1
    call    sculk_vein_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    sculk_vein_copy
    MCHK    n_s_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    sculk_vein_copy
    MCHK    n_s_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    sculk_vein_equals
    MCHK    n_s_eq, 1
    mov     rdi, r12
    call    sculk_vein_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    sculk_vein_equals
    MCHK    n_s_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    sculk_vein_copy
    MCHK    n_s_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16m_buf]
    mov     edx, 24
    call    sculk_vein_serialize
    MCHK    n_s_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16m_buf]
    mov     edx, 23
    call    sculk_vein_serialize
    MCHK    n_s_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16m_buf]
    mov     edx, 24
    call    sculk_vein_serialize
    MCHK    n_s_ser, 24
    mov     eax, dword ptr [rip + s16m_buf]
    MCHK    n_s_serm, 0x31564353
    mov     eax, dword ptr [rip + s16m_buf + 4]
    MCHK    n_s_serc2, 2
    mov     eax, dword ptr [rip + s16m_buf + 8]
    MCHK    n_s_sert, 5
    mov     eax, dword ptr [rip + s16m_buf + 12]
    MCHK    n_s_serr1, 0
    mov     eax, dword ptr [rip + s16m_buf + 16]
    MCHK    n_s_serr2, 0
    mov     eax, dword ptr [rip + s16m_buf + 20]
    MCHK    n_s_serr3, 0
    mov     edi, 0
    call    sculk_vein_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    sculk_vein_copy
    mov     dword ptr [r13 + 0], 5
    mov     rdi, r13
    lea     rsi, [rip + s16m_buf2]
    mov     edx, 24
    call    sculk_vein_serialize
    MCHK    n_s_serb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    sculk_vein_copy
    mov     dword ptr [r13 + 4], 101
    mov     rdi, r13
    lea     rsi, [rip + s16m_buf2]
    mov     edx, 24
    call    sculk_vein_serialize
    MCHK    n_s_serb2, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    sculk_vein_copy
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    mov     rdi, r13
    lea     rsi, [rip + s16m_buf2]
    mov     edx, 24
    call    sculk_vein_serialize
    MCHK    n_s_serb3, 0
    lea     rdi, [rip + s16m_buf]
    mov     esi, 23
    call    sculk_vein_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_s_den]
    call    t16m_chk
    lea     rdi, [rip + s16m_buf2]
    lea     rsi, [rip + s16m_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16m_buf2], 0x31564354
    lea     rdi, [rip + s16m_buf2]
    mov     esi, 24
    call    sculk_vein_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_s_dem]
    call    t16m_chk
    lea     rdi, [rip + s16m_buf]
    mov     esi, 24
    call    sculk_vein_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_s_de]
    call    t16m_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    sculk_vein_equals
    MCHK    n_s_deeq, 1
    lea     rdi, [rip + s16m_buf2]
    lea     rsi, [rip + s16m_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16m_buf2 + 4], 5
    lea     rdi, [rip + s16m_buf2]
    mov     esi, 24
    call    sculk_vein_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_s_deb1]
    call    t16m_chk
    lea     rdi, [rip + s16m_buf2]
    lea     rsi, [rip + s16m_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16m_buf2 + 8], 101
    lea     rdi, [rip + s16m_buf2]
    mov     esi, 24
    call    sculk_vein_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_s_deb2]
    call    t16m_chk
    lea     rdi, [rip + s16m_buf2]
    lea     rsi, [rip + s16m_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16m_buf2 + 4], 0
    mov     dword ptr [rip + s16m_buf2 + 8], 1
    lea     rdi, [rip + s16m_buf2]
    mov     esi, 24
    call    sculk_vein_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_s_deb3]
    call    t16m_chk
    mov     rdi, rbx
    call    sculk_vein_clear
    mov     rdi, rbx
    call    sculk_vein_get_charges
    MCHK    n_s_clr, 0
    mov     rdi, rbx
    call    sculk_vein_get_ticks
    MCHK    n_s_clr, 0

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
