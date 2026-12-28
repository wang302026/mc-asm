.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 16 batch Q selftests:
#   copper_oxidize, ominous_trial, breeze_jump, crafter_slot
# ---------------------------------------------------------------------------

.macro QCHK lbl, val
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16q_chk
.endm

.section .bss
.align 16
s16q_buf:  .skip 64
s16q_buf2: .skip 64

.section .rodata
# copper_oxidize
n_cx_cr0:  .asciz "copper.create.ox4_null"
n_cx_cr1:  .asciz "copper.create.wax2_null"
n_cx_cre:  .asciz "copper.create.nonnull"
n_cx_ox:   .asciz "copper.create.ox3"
n_cx_wx:   .asciz "copper.create.wax1"
n_cx_full: .asciz "copper.create.full1"
n_cx_s1:   .asciz "copper.scrape.wax_removed1"
n_cx_s2:   .asciz "copper.scrape.wax0"
n_cx_s3:   .asciz "copper.scrape.ox_unchanged3"
n_cx_tk0:  .asciz "copper.tick.full0"
n_cx_s4:   .asciz "copper.scrape.ox2_1"
n_cx_s5:   .asciz "copper.scrape.ox1_1"
n_cx_s6:   .asciz "copper.scrape.ox0_1"
n_cx_s7:   .asciz "copper.scrape.ox0_again0"
n_cx_w1:   .asciz "copper.wax.1"
n_cx_w2:   .asciz "copper.wax.again0"
n_cx_tkw:  .asciz "copper.tick.waxed0"
n_cx_rs:   .asciz "copper.reset.1"
n_cx_rs0:  .asciz "copper.reset.zero"
n_cx_gn:   .asciz "copper.gets.null_m1"
n_cx_fn:   .asciz "copper.flags.null0"
n_cx_scn:  .asciz "copper.scrape.null0"
n_cx_wxn:  .asciz "copper.wax.null0"
n_cx_tkn:  .asciz "copper.tick.null_m1"
n_cx_rsn:  .asciz "copper.reset.null0"
n_cx_cpn:  .asciz "copper.copy.null0"
n_cx_cp:   .asciz "copper.copy.1"
n_cx_eq:   .asciz "copper.copy.equals1"
n_cx_eq0:  .asciz "copper.mutated.equals0"
n_cx_cp2:  .asciz "copper.copy.restore1"
n_cx_sern: .asciz "copper.ser.null0"
n_cx_serc: .asciz "copper.ser.cap23_0"
n_cx_ser:  .asciz "copper.ser.len24"
n_cx_mg:   .asciz "copper.ser.magic"
n_cx_sox:  .asciz "copper.ser.ox3"
n_cx_swx:  .asciz "copper.ser.wax0"
n_cx_sr1:  .asciz "copper.ser.res12_0"
n_cx_sr2:  .asciz "copper.ser.res16_0"
n_cx_sr3:  .asciz "copper.ser.res20_0"
n_cx_sb1:  .asciz "copper.ser.ox4_0"
n_cx_sb2:  .asciz "copper.ser.wax2_0"
n_cx_den:  .asciz "copper.deser.len23_0"
n_cx_dem:  .asciz "copper.deser.magic0"
n_cx_deo:  .asciz "copper.deser.ox4_0"
n_cx_dew:  .asciz "copper.deser.wax2_0"
n_cx_de:   .asciz "copper.deser.ok"
n_cx_deeq: .asciz "copper.deser.equals1"
n_cx_clr:  .asciz "copper.clear.resets"

# ominous_trial
n_ot_cre:  .asciz "omen.create.nonnull"
n_ot_z:    .asciz "omen.create.zero"
n_ot_st0:  .asciz "omen.start.level0_0"
n_ot_a0:   .asciz "omen.add.0_invalid"
n_ot_a6:   .asciz "omen.add.6_invalid"
n_ot_a3:   .asciz "omen.add.3_returns3"
n_ot_l3:   .asciz "omen.get.level3"
n_ot_a4:   .asciz "omen.add.4_capped5"
n_ot_l5:   .asciz "omen.get.level5"
n_ot_st1:  .asciz "omen.start.1"
n_ot_ac1:  .asciz "omen.start.active1"
n_ot_tk6:  .asciz "omen.start.ticks6000"
n_ot_st2:  .asciz "omen.start.again0"
n_ot_tk5999: .asciz "omen.tick5999.last0"
n_ot_t1:   .asciz "omen.tick5999.ticks1"
n_ot_ac1b: .asciz "omen.tick5999.active1"
n_ot_tk:   .asciz "omen.tick.ends1"
n_ot_ac0:  .asciz "omen.tick.ends.active0"
n_ot_tk0:  .asciz "omen.tick.ends.ticks0"
n_ot_tk2:  .asciz "omen.tick.idle0"
n_ot_rs:   .asciz "omen.reset.1"
n_ot_rs0:  .asciz "omen.reset.zero"
n_ot_gn:   .asciz "omen.gets.null_m1"
n_ot_fln:  .asciz "omen.flags.null0"
n_ot_an:   .asciz "omen.add.null_m1"
n_ot_stn:  .asciz "omen.start.null0"
n_ot_tkn:  .asciz "omen.tick.null_m1"
n_ot_rsn:  .asciz "omen.reset.null0"
n_ot_cpn:  .asciz "omen.copy.null0"
n_ot_cp:   .asciz "omen.copy.1"
n_ot_eq:   .asciz "omen.copy.equals1"
n_ot_eq0:  .asciz "omen.mutated.equals0"
n_ot_cp2:  .asciz "omen.copy.restore1"
n_ot_sern: .asciz "omen.ser.null0"
n_ot_serc: .asciz "omen.ser.cap23_0"
n_ot_ser:  .asciz "omen.ser.len24"
n_ot_mg:   .asciz "omen.ser.magic"
n_ot_sl:   .asciz "omen.ser.level2"
n_ot_sa:   .asciz "omen.ser.active1"
n_ot_st:   .asciz "omen.ser.ticks6000"
n_ot_sr1:  .asciz "omen.ser.res12_0"
n_ot_sr2:  .asciz "omen.ser.res16_0"
n_ot_sr3:  .asciz "omen.ser.res20_0"
n_ot_sb1:  .asciz "omen.ser.level6_0"
n_ot_sb2:  .asciz "omen.ser.idle_ticks1_0"
n_ot_den:  .asciz "omen.deser.len23_0"
n_ot_dem:  .asciz "omen.deser.magic0"
n_ot_del:  .asciz "omen.deser.level6_0"
n_ot_dei:  .asciz "omen.deser.idle_ticks1_0"
n_ot_de:   .asciz "omen.deser.ok"
n_ot_deeq: .asciz "omen.deser.equals1"
n_ot_clr:  .asciz "omen.clear.resets"

# breeze_jump
n_bj_cr4:  .asciz "breeze.create.charges4_null"
n_bj_cre:  .asciz "breeze.create.nonnull"
n_bj_c3:   .asciz "breeze.create.charges3"
n_bj_cd0:  .asciz "breeze.create.cd0"
n_bj_can:  .asciz "breeze.can_jump.1"
n_bj_rl0:  .asciz "breeze.reload.full0"
n_bj_jp:   .asciz "breeze.jump.1"
n_bj_c2:   .asciz "breeze.jump.charges2"
n_bj_cd10: .asciz "breeze.jump.cd10"
n_bj_can0: .asciz "breeze.can_jump.cd0"
n_bj_jp0:  .asciz "breeze.jump.cd_block0"
n_bj_tk9:  .asciz "breeze.tick9.returns1"
n_bj_t1:   .asciz "breeze.tick10.returns1"
n_bj_cd0b: .asciz "breeze.tick10.cd0"
n_bj_tk0:  .asciz "breeze.tick.idle0"
n_bj_jp2:  .asciz "breeze.jump.again1"
n_bj_rl1:  .asciz "breeze.reload.1"
n_bj_c2b:  .asciz "breeze.reload.charges2"
n_bj_rl2:  .asciz "breeze.reload.again1"
n_bj_gn:   .asciz "breeze.gets.null_m1"
n_bj_can0n: .asciz "breeze.can_jump.null0"
n_bj_jpn:  .asciz "breeze.jump.null0"
n_bj_tkn:  .asciz "breeze.tick.null_m1"
n_bj_rln:  .asciz "breeze.reload.null0"
n_bj_rsn:  .asciz "breeze.reset.null0"
n_bj_rs:   .asciz "breeze.reset.1"
n_bj_rs0:  .asciz "breeze.reset.zero"
n_bj_cpn:  .asciz "breeze.copy.null0"
n_bj_cp:   .asciz "breeze.copy.1"
n_bj_eq:   .asciz "breeze.copy.equals1"
n_bj_eq0:  .asciz "breeze.mutated.equals0"
n_bj_cp2:  .asciz "breeze.copy.restore1"
n_bj_sern: .asciz "breeze.ser.null0"
n_bj_serc: .asciz "breeze.ser.cap23_0"
n_bj_ser:  .asciz "breeze.ser.len24"
n_bj_mg:   .asciz "breeze.ser.magic"
n_bj_sc:   .asciz "breeze.ser.charges2"
n_bj_scd:  .asciz "breeze.ser.cd10"
n_bj_sr1:  .asciz "breeze.ser.res12_0"
n_bj_sr2:  .asciz "breeze.ser.res16_0"
n_bj_sr3:  .asciz "breeze.ser.res20_0"
n_bj_sb1:  .asciz "breeze.ser.charges4_0"
n_bj_sb2:  .asciz "breeze.ser.cd11_0"
n_bj_den:  .asciz "breeze.deser.len23_0"
n_bj_dem:  .asciz "breeze.deser.magic0"
n_bj_dec:  .asciz "breeze.deser.charges4_0"
n_bj_decd: .asciz "breeze.deser.cd11_0"
n_bj_de:   .asciz "breeze.deser.ok"
n_bj_deeq: .asciz "breeze.deser.equals1"
n_bj_clr:  .asciz "breeze.clear.resets"

# crafter_slot
n_cf_cr2:  .asciz "crafter.create.enabled2_null"
n_cf_cre:  .asciz "crafter.create.nonnull"
n_cf_en1:  .asciz "crafter.create.enabled1"
n_cf_tr0:  .asciz "crafter.create.trig0"
n_cf_cd0:  .asciz "crafter.create.cd0"
n_cf_tr:   .asciz "crafter.trigger.1"
n_cf_tr1:  .asciz "crafter.trigger.trig1"
n_cf_cd10: .asciz "crafter.trigger.cd10"
n_cf_tr2:  .asciz "crafter.trigger.again0"
n_cf_tk9:  .asciz "crafter.tick9.0"
n_cf_cd1:  .asciz "crafter.tick9.cd1"
n_cf_tr1b: .asciz "crafter.tick9.still_trig1"
n_cf_tk:   .asciz "crafter.tick.ends1"
n_cf_cd0b: .asciz "crafter.tick.ends.cd0"
n_cf_tr0b: .asciz "crafter.tick.ends.trig0"
n_cf_tk0:  .asciz "crafter.tick.idle0"
n_cf_se1:  .asciz "crafter.set_enabled.disable1"
n_cf_trd:  .asciz "crafter.trigger.disabled0"
n_cf_se0:  .asciz "crafter.set_enabled.same0"
n_cf_se2:  .asciz "crafter.set_enabled.bad0"
n_cf_rs:   .asciz "crafter.reset.1"
n_cf_en1b: .asciz "crafter.reset.enabled1"
n_cf_rs2:  .asciz "crafter.reset.enabled2_0"
n_cf_gn:   .asciz "crafter.get_cd.null_m1"
n_cf_fln:  .asciz "crafter.flags.null0"
n_cf_sen:  .asciz "crafter.set_enabled.null0"
n_cf_trn:  .asciz "crafter.trigger.null0"
n_cf_tkn:  .asciz "crafter.tick.null_m1"
n_cf_rsn:  .asciz "crafter.reset.null0"
n_cf_cpn:  .asciz "crafter.copy.null0"
n_cf_cp:   .asciz "crafter.copy.1"
n_cf_eq:   .asciz "crafter.copy.equals1"
n_cf_eq0:  .asciz "crafter.mutated.equals0"
n_cf_cp2:  .asciz "crafter.copy.restore1"
n_cf_sern: .asciz "crafter.ser.null0"
n_cf_serc: .asciz "crafter.ser.cap23_0"
n_cf_ser:  .asciz "crafter.ser.len24"
n_cf_mg:   .asciz "crafter.ser.magic"
n_cf_sen1: .asciz "crafter.ser.enabled1"
n_cf_str1: .asciz "crafter.ser.trig1"
n_cf_scd:  .asciz "crafter.ser.cd10"
n_cf_sr1:  .asciz "crafter.ser.res16_0"
n_cf_sr2:  .asciz "crafter.ser.res20_0"
n_cf_sb1:  .asciz "crafter.ser.enabled2_0"
n_cf_sb2:  .asciz "crafter.ser.trig2_0"
n_cf_sb3:  .asciz "crafter.ser.trig1_cd0_0"
n_cf_sb4:  .asciz "crafter.ser.trig0_cd5_0"
n_cf_den:  .asciz "crafter.deser.len23_0"
n_cf_dem:  .asciz "crafter.deser.magic0"
n_cf_dee:  .asciz "crafter.deser.enabled2_0"
n_cf_det:  .asciz "crafter.deser.trig1_cd0_0"
n_cf_de:   .asciz "crafter.deser.ok"
n_cf_deeq: .asciz "crafter.deser.equals1"
n_cf_clr:  .asciz "crafter.clear.resets"

.section .text

.type t16q_chk, @function
t16q_chk:
    jmp     rt_check_eq

.global selftest16q_main
.type selftest16q_main, @function
selftest16q_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ================================= copper_oxidize =========================
    mov     edi, 4
    xor     esi, esi
    call    copper_oxidize_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cx_cr0]
    call    t16q_chk
    mov     edi, 0
    mov     esi, 2
    call    copper_oxidize_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cx_cr1]
    call    t16q_chk
    mov     edi, 3
    mov     esi, 1
    call    copper_oxidize_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cx_cre]
    call    t16q_chk
    mov     rdi, rbx
    call    copper_oxidize_get_oxidation
    QCHK    n_cx_ox, 3
    mov     rdi, rbx
    call    copper_oxidize_is_waxed
    QCHK    n_cx_wx, 1
    mov     rdi, rbx
    call    copper_oxidize_is_fully_oxidized
    QCHK    n_cx_full, 1
    mov     rdi, rbx
    call    copper_oxidize_scrape
    QCHK    n_cx_s1, 1
    mov     rdi, rbx
    call    copper_oxidize_is_waxed
    QCHK    n_cx_s2, 0
    mov     rdi, rbx
    call    copper_oxidize_get_oxidation
    QCHK    n_cx_s3, 3
    mov     rdi, rbx
    call    copper_oxidize_tick
    QCHK    n_cx_tk0, 0
    mov     rdi, rbx
    call    copper_oxidize_scrape
    QCHK    n_cx_s4, 1
    mov     rdi, rbx
    call    copper_oxidize_get_oxidation
    QCHK    n_cx_s4, 2
    mov     rdi, rbx
    call    copper_oxidize_scrape
    QCHK    n_cx_s5, 1
    mov     rdi, rbx
    call    copper_oxidize_scrape
    QCHK    n_cx_s6, 1
    mov     rdi, rbx
    call    copper_oxidize_get_oxidation
    QCHK    n_cx_s6, 0
    mov     rdi, rbx
    call    copper_oxidize_scrape
    QCHK    n_cx_s7, 0
    mov     rdi, rbx
    call    copper_oxidize_wax
    QCHK    n_cx_w1, 1
    mov     rdi, rbx
    call    copper_oxidize_wax
    QCHK    n_cx_w2, 0
    mov     rdi, rbx
    call    copper_oxidize_tick
    QCHK    n_cx_tkw, 0
    mov     rdi, rbx
    call    copper_oxidize_reset
    QCHK    n_cx_rs, 1
    mov     rdi, rbx
    call    copper_oxidize_get_oxidation
    QCHK    n_cx_rs0, 0
    mov     rdi, rbx
    call    copper_oxidize_is_waxed
    QCHK    n_cx_rs0, 0
    xor     edi, edi
    call    copper_oxidize_get_oxidation
    QCHK    n_cx_gn, -1
    xor     edi, edi
    call    copper_oxidize_is_waxed
    QCHK    n_cx_fn, 0
    xor     edi, edi
    call    copper_oxidize_is_fully_oxidized
    QCHK    n_cx_fn, 0
    xor     edi, edi
    call    copper_oxidize_scrape
    QCHK    n_cx_scn, 0
    xor     edi, edi
    call    copper_oxidize_wax
    QCHK    n_cx_wxn, 0
    xor     edi, edi
    call    copper_oxidize_tick
    QCHK    n_cx_tkn, -1
    xor     edi, edi
    call    copper_oxidize_reset
    QCHK    n_cx_rsn, 0
    mov     edi, 2
    xor     esi, esi
    call    copper_oxidize_create
    mov     rbx, rax
    mov     rdi, rbx
    call    copper_oxidize_tick
    mov     edi, 0
    xor     esi, esi
    call    copper_oxidize_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    copper_oxidize_copy
    QCHK    n_cx_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    copper_oxidize_copy
    QCHK    n_cx_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    copper_oxidize_equals
    QCHK    n_cx_eq, 1
    mov     rdi, r12
    call    copper_oxidize_scrape
    mov     rdi, r12
    mov     rsi, rbx
    call    copper_oxidize_equals
    QCHK    n_cx_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    copper_oxidize_copy
    QCHK    n_cx_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16q_buf]
    mov     edx, 24
    call    copper_oxidize_serialize
    QCHK    n_cx_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16q_buf]
    mov     edx, 23
    call    copper_oxidize_serialize
    QCHK    n_cx_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16q_buf]
    mov     edx, 24
    call    copper_oxidize_serialize
    QCHK    n_cx_ser, 24
    mov     eax, dword ptr [rip + s16q_buf]
    QCHK    n_cx_mg, 0x31585043
    mov     eax, dword ptr [rip + s16q_buf + 4]
    QCHK    n_cx_sox, 3
    mov     eax, dword ptr [rip + s16q_buf + 8]
    QCHK    n_cx_swx, 0
    mov     eax, dword ptr [rip + s16q_buf + 12]
    QCHK    n_cx_sr1, 0
    mov     eax, dword ptr [rip + s16q_buf + 16]
    QCHK    n_cx_sr2, 0
    mov     eax, dword ptr [rip + s16q_buf + 20]
    QCHK    n_cx_sr3, 0
    mov     edi, 0
    xor     esi, esi
    call    copper_oxidize_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    copper_oxidize_copy
    mov     dword ptr [r13 + 0], 4
    mov     rdi, r13
    lea     rsi, [rip + s16q_buf2]
    mov     edx, 24
    call    copper_oxidize_serialize
    QCHK    n_cx_sb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    copper_oxidize_copy
    mov     dword ptr [r13 + 4], 2
    mov     rdi, r13
    lea     rsi, [rip + s16q_buf2]
    mov     edx, 24
    call    copper_oxidize_serialize
    QCHK    n_cx_sb2, 0
    lea     rdi, [rip + s16q_buf]
    mov     esi, 23
    call    copper_oxidize_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cx_den]
    call    t16q_chk
    lea     rdi, [rip + s16q_buf2]
    lea     rsi, [rip + s16q_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16q_buf2], 0x31585044
    lea     rdi, [rip + s16q_buf2]
    mov     esi, 24
    call    copper_oxidize_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cx_dem]
    call    t16q_chk
    lea     rdi, [rip + s16q_buf2]
    lea     rsi, [rip + s16q_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16q_buf2 + 4], 4
    lea     rdi, [rip + s16q_buf2]
    mov     esi, 24
    call    copper_oxidize_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cx_deo]
    call    t16q_chk
    lea     rdi, [rip + s16q_buf2]
    lea     rsi, [rip + s16q_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16q_buf2 + 8], 2
    lea     rdi, [rip + s16q_buf2]
    mov     esi, 24
    call    copper_oxidize_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cx_dew]
    call    t16q_chk
    lea     rdi, [rip + s16q_buf]
    mov     esi, 24
    call    copper_oxidize_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cx_de]
    call    t16q_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    copper_oxidize_equals
    QCHK    n_cx_deeq, 1
    mov     rdi, rbx
    call    copper_oxidize_clear
    mov     rdi, rbx
    call    copper_oxidize_get_oxidation
    QCHK    n_cx_clr, 0
    mov     rdi, rbx
    call    copper_oxidize_is_waxed
    QCHK    n_cx_clr, 0

# ================================= ominous_trial ==========================
    call    ominous_trial_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ot_cre]
    call    t16q_chk
    mov     rdi, rbx
    call    ominous_trial_get_level
    QCHK    n_ot_z, 0
    mov     rdi, rbx
    call    ominous_trial_get_ticks
    QCHK    n_ot_z, 0
    mov     rdi, rbx
    call    ominous_trial_is_active
    QCHK    n_ot_z, 0
    mov     rdi, rbx
    call    ominous_trial_start
    QCHK    n_ot_st0, 0
    mov     rdi, rbx
    xor     esi, esi
    call    ominous_trial_add_omen
    QCHK    n_ot_a0, -1
    mov     rdi, rbx
    mov     esi, 6
    call    ominous_trial_add_omen
    QCHK    n_ot_a6, -1
    mov     rdi, rbx
    mov     esi, 3
    call    ominous_trial_add_omen
    QCHK    n_ot_a3, 3
    mov     rdi, rbx
    call    ominous_trial_get_level
    QCHK    n_ot_l3, 3
    mov     rdi, rbx
    mov     esi, 4
    call    ominous_trial_add_omen
    QCHK    n_ot_a4, 5
    mov     rdi, rbx
    call    ominous_trial_get_level
    QCHK    n_ot_l5, 5
    mov     rdi, rbx
    call    ominous_trial_start
    QCHK    n_ot_st1, 1
    mov     rdi, rbx
    call    ominous_trial_is_active
    QCHK    n_ot_ac1, 1
    mov     rdi, rbx
    call    ominous_trial_get_ticks
    QCHK    n_ot_tk6, 6000
    mov     rdi, rbx
    call    ominous_trial_start
    QCHK    n_ot_st2, 0
    mov     r14d, 5999
.Lot_loop:
    mov     rdi, rbx
    call    ominous_trial_tick
    dec     r14d
    jnz     .Lot_loop
    QCHK    n_ot_tk5999, 0
    mov     rdi, rbx
    call    ominous_trial_get_ticks
    QCHK    n_ot_t1, 1
    mov     rdi, rbx
    call    ominous_trial_is_active
    QCHK    n_ot_ac1b, 1
    mov     rdi, rbx
    call    ominous_trial_tick
    QCHK    n_ot_tk, 1
    mov     rdi, rbx
    call    ominous_trial_is_active
    QCHK    n_ot_ac0, 0
    mov     rdi, rbx
    call    ominous_trial_get_ticks
    QCHK    n_ot_tk0, 0
    mov     rdi, rbx
    call    ominous_trial_tick
    QCHK    n_ot_tk2, 0
    mov     rdi, rbx
    call    ominous_trial_reset
    QCHK    n_ot_rs, 1
    mov     rdi, rbx
    call    ominous_trial_get_level
    QCHK    n_ot_rs0, 0
    mov     rdi, rbx
    call    ominous_trial_get_ticks
    QCHK    n_ot_rs0, 0
    xor     edi, edi
    call    ominous_trial_get_level
    QCHK    n_ot_gn, -1
    xor     edi, edi
    call    ominous_trial_get_ticks
    QCHK    n_ot_gn, -1
    xor     edi, edi
    call    ominous_trial_is_active
    QCHK    n_ot_fln, 0
    xor     edi, edi
    mov     esi, 1
    call    ominous_trial_add_omen
    QCHK    n_ot_an, -1
    xor     edi, edi
    call    ominous_trial_start
    QCHK    n_ot_stn, 0
    xor     edi, edi
    call    ominous_trial_tick
    QCHK    n_ot_tkn, -1
    xor     edi, edi
    call    ominous_trial_reset
    QCHK    n_ot_rsn, 0
    call    ominous_trial_create
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, 2
    call    ominous_trial_add_omen
    mov     rdi, rbx
    call    ominous_trial_start
    call    ominous_trial_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    ominous_trial_copy
    QCHK    n_ot_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    ominous_trial_copy
    QCHK    n_ot_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    ominous_trial_equals
    QCHK    n_ot_eq, 1
    mov     rdi, r12
    call    ominous_trial_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    ominous_trial_equals
    QCHK    n_ot_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    ominous_trial_copy
    QCHK    n_ot_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16q_buf]
    mov     edx, 24
    call    ominous_trial_serialize
    QCHK    n_ot_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16q_buf]
    mov     edx, 23
    call    ominous_trial_serialize
    QCHK    n_ot_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16q_buf]
    mov     edx, 24
    call    ominous_trial_serialize
    QCHK    n_ot_ser, 24
    mov     eax, dword ptr [rip + s16q_buf]
    QCHK    n_ot_mg, 0x31544D4F
    mov     eax, dword ptr [rip + s16q_buf + 4]
    QCHK    n_ot_sl, 2
    mov     eax, dword ptr [rip + s16q_buf + 8]
    QCHK    n_ot_sa, 1
    mov     eax, dword ptr [rip + s16q_buf + 12]
    QCHK    n_ot_st, 6000
    mov     eax, dword ptr [rip + s16q_buf + 16]
    QCHK    n_ot_sr1, 0
    mov     eax, dword ptr [rip + s16q_buf + 20]
    QCHK    n_ot_sr2, 0
    call    ominous_trial_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    ominous_trial_copy
    mov     dword ptr [r13 + 0], 6
    mov     rdi, r13
    lea     rsi, [rip + s16q_buf2]
    mov     edx, 24
    call    ominous_trial_serialize
    QCHK    n_ot_sb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    ominous_trial_copy
    mov     dword ptr [r13 + 4], 0
    mov     dword ptr [r13 + 8], 1
    mov     rdi, r13
    lea     rsi, [rip + s16q_buf2]
    mov     edx, 24
    call    ominous_trial_serialize
    QCHK    n_ot_sb2, 0
    lea     rdi, [rip + s16q_buf]
    mov     esi, 23
    call    ominous_trial_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ot_den]
    call    t16q_chk
    lea     rdi, [rip + s16q_buf2]
    lea     rsi, [rip + s16q_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16q_buf2], 0x31544D50
    lea     rdi, [rip + s16q_buf2]
    mov     esi, 24
    call    ominous_trial_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ot_dem]
    call    t16q_chk
    lea     rdi, [rip + s16q_buf2]
    lea     rsi, [rip + s16q_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16q_buf2 + 4], 6
    lea     rdi, [rip + s16q_buf2]
    mov     esi, 24
    call    ominous_trial_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ot_del]
    call    t16q_chk
    lea     rdi, [rip + s16q_buf2]
    lea     rsi, [rip + s16q_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16q_buf2 + 8], 0
    mov     dword ptr [rip + s16q_buf2 + 12], 1
    lea     rdi, [rip + s16q_buf2]
    mov     esi, 24
    call    ominous_trial_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ot_dei]
    call    t16q_chk
    lea     rdi, [rip + s16q_buf]
    mov     esi, 24
    call    ominous_trial_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ot_de]
    call    t16q_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    ominous_trial_equals
    QCHK    n_ot_deeq, 1
    mov     rdi, rbx
    call    ominous_trial_clear
    mov     rdi, rbx
    call    ominous_trial_get_level
    QCHK    n_ot_clr, 0
    mov     rdi, rbx
    call    ominous_trial_get_ticks
    QCHK    n_ot_clr, 0

# ================================= breeze_jump ============================
    mov     edi, 4
    call    breeze_jump_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bj_cr4]
    call    t16q_chk
    mov     edi, 3
    call    breeze_jump_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bj_cre]
    call    t16q_chk
    mov     rdi, rbx
    call    breeze_jump_get_charges
    QCHK    n_bj_c3, 3
    mov     rdi, rbx
    call    breeze_jump_get_cooldown
    QCHK    n_bj_cd0, 0
    mov     rdi, rbx
    call    breeze_jump_can_jump
    QCHK    n_bj_can, 1
    mov     rdi, rbx
    call    breeze_jump_reload
    QCHK    n_bj_rl0, 0
    mov     rdi, rbx
    call    breeze_jump_jump
    QCHK    n_bj_jp, 1
    mov     rdi, rbx
    call    breeze_jump_get_charges
    QCHK    n_bj_c2, 2
    mov     rdi, rbx
    call    breeze_jump_get_cooldown
    QCHK    n_bj_cd10, 10
    mov     rdi, rbx
    call    breeze_jump_can_jump
    QCHK    n_bj_can0, 0
    mov     rdi, rbx
    call    breeze_jump_jump
    QCHK    n_bj_jp0, 0
    mov     r14d, 9
.Lbj_loop:
    mov     rdi, rbx
    call    breeze_jump_tick
    dec     r14d
    jnz     .Lbj_loop
    QCHK    n_bj_tk9, 1
    mov     rdi, rbx
    call    breeze_jump_tick
    QCHK    n_bj_t1, 1
    mov     rdi, rbx
    call    breeze_jump_get_cooldown
    QCHK    n_bj_cd0b, 0
    mov     rdi, rbx
    call    breeze_jump_tick
    QCHK    n_bj_tk0, 0
    mov     rdi, rbx
    call    breeze_jump_jump
    QCHK    n_bj_jp2, 1
    mov     r14d, 10
.Lbj_loop2:
    mov     rdi, rbx
    call    breeze_jump_tick
    dec     r14d
    jnz     .Lbj_loop2
    mov     rdi, rbx
    call    breeze_jump_reload
    QCHK    n_bj_rl1, 1
    mov     rdi, rbx
    call    breeze_jump_get_charges
    QCHK    n_bj_c2b, 2
    mov     rdi, rbx
    call    breeze_jump_reload
    QCHK    n_bj_rl2, 1
    xor     edi, edi
    call    breeze_jump_get_charges
    QCHK    n_bj_gn, -1
    xor     edi, edi
    call    breeze_jump_get_cooldown
    QCHK    n_bj_gn, -1
    xor     edi, edi
    call    breeze_jump_can_jump
    QCHK    n_bj_can0n, 0
    xor     edi, edi
    call    breeze_jump_jump
    QCHK    n_bj_jpn, 0
    xor     edi, edi
    call    breeze_jump_tick
    QCHK    n_bj_tkn, -1
    xor     edi, edi
    call    breeze_jump_reload
    QCHK    n_bj_rln, 0
    xor     edi, edi
    call    breeze_jump_reset
    QCHK    n_bj_rsn, 0
    mov     edi, 3
    call    breeze_jump_create
    mov     rbx, rax
    mov     rdi, rbx
    call    breeze_jump_jump
    xor     edi, edi
    call    breeze_jump_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    breeze_jump_copy
    QCHK    n_bj_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    breeze_jump_copy
    QCHK    n_bj_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    breeze_jump_equals
    QCHK    n_bj_eq, 1
    mov     rdi, r12
    call    breeze_jump_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    breeze_jump_equals
    QCHK    n_bj_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    breeze_jump_copy
    QCHK    n_bj_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16q_buf]
    mov     edx, 24
    call    breeze_jump_serialize
    QCHK    n_bj_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16q_buf]
    mov     edx, 23
    call    breeze_jump_serialize
    QCHK    n_bj_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16q_buf]
    mov     edx, 24
    call    breeze_jump_serialize
    QCHK    n_bj_ser, 24
    mov     eax, dword ptr [rip + s16q_buf]
    QCHK    n_bj_mg, 0x315A5242
    mov     eax, dword ptr [rip + s16q_buf + 4]
    QCHK    n_bj_sc, 2
    mov     eax, dword ptr [rip + s16q_buf + 8]
    QCHK    n_bj_scd, 10
    mov     eax, dword ptr [rip + s16q_buf + 12]
    QCHK    n_bj_sr1, 0
    mov     eax, dword ptr [rip + s16q_buf + 16]
    QCHK    n_bj_sr2, 0
    mov     eax, dword ptr [rip + s16q_buf + 20]
    QCHK    n_bj_sr3, 0
    call    breeze_jump_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    breeze_jump_copy
    mov     dword ptr [r13 + 0], 4
    mov     rdi, r13
    lea     rsi, [rip + s16q_buf2]
    mov     edx, 24
    call    breeze_jump_serialize
    QCHK    n_bj_sb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    breeze_jump_copy
    mov     dword ptr [r13 + 4], 11
    mov     rdi, r13
    lea     rsi, [rip + s16q_buf2]
    mov     edx, 24
    call    breeze_jump_serialize
    QCHK    n_bj_sb2, 0
    lea     rdi, [rip + s16q_buf]
    mov     esi, 23
    call    breeze_jump_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bj_den]
    call    t16q_chk
    lea     rdi, [rip + s16q_buf2]
    lea     rsi, [rip + s16q_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16q_buf2], 0x315A5243
    lea     rdi, [rip + s16q_buf2]
    mov     esi, 24
    call    breeze_jump_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bj_dem]
    call    t16q_chk
    lea     rdi, [rip + s16q_buf2]
    lea     rsi, [rip + s16q_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16q_buf2 + 4], 4
    lea     rdi, [rip + s16q_buf2]
    mov     esi, 24
    call    breeze_jump_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bj_dec]
    call    t16q_chk
    lea     rdi, [rip + s16q_buf2]
    lea     rsi, [rip + s16q_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16q_buf2 + 8], 11
    lea     rdi, [rip + s16q_buf2]
    mov     esi, 24
    call    breeze_jump_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bj_decd]
    call    t16q_chk
    lea     rdi, [rip + s16q_buf]
    mov     esi, 24
    call    breeze_jump_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bj_de]
    call    t16q_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    breeze_jump_equals
    QCHK    n_bj_deeq, 1
    mov     rdi, rbx
    call    breeze_jump_reset
    QCHK    n_bj_rs, 1
    mov     rdi, rbx
    call    breeze_jump_get_charges
    QCHK    n_bj_rs0, 0
    mov     rdi, rbx
    call    breeze_jump_get_cooldown
    QCHK    n_bj_rs0, 0
    mov     rdi, rbx
    call    breeze_jump_clear
    mov     rdi, rbx
    call    breeze_jump_get_charges
    QCHK    n_bj_clr, 0

# ================================= crafter_slot ===========================
    mov     edi, 2
    call    crafter_slot_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cf_cr2]
    call    t16q_chk
    mov     edi, 1
    call    crafter_slot_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cf_cre]
    call    t16q_chk
    mov     rdi, rbx
    call    crafter_slot_is_enabled
    QCHK    n_cf_en1, 1
    mov     rdi, rbx
    call    crafter_slot_is_triggered
    QCHK    n_cf_tr0, 0
    mov     rdi, rbx
    call    crafter_slot_get_cooldown
    QCHK    n_cf_cd0, 0
    mov     rdi, rbx
    call    crafter_slot_trigger
    QCHK    n_cf_tr, 1
    mov     rdi, rbx
    call    crafter_slot_is_triggered
    QCHK    n_cf_tr1, 1
    mov     rdi, rbx
    call    crafter_slot_get_cooldown
    QCHK    n_cf_cd10, 10
    mov     rdi, rbx
    call    crafter_slot_trigger
    QCHK    n_cf_tr2, 0
    mov     r14d, 9
.Lcf_loop:
    mov     rdi, rbx
    call    crafter_slot_tick
    dec     r14d
    jnz     .Lcf_loop
    QCHK    n_cf_tk9, 0
    mov     rdi, rbx
    call    crafter_slot_get_cooldown
    QCHK    n_cf_cd1, 1
    mov     rdi, rbx
    call    crafter_slot_is_triggered
    QCHK    n_cf_tr1b, 1
    mov     rdi, rbx
    call    crafter_slot_tick
    QCHK    n_cf_tk, 1
    mov     rdi, rbx
    call    crafter_slot_get_cooldown
    QCHK    n_cf_cd0b, 0
    mov     rdi, rbx
    call    crafter_slot_is_triggered
    QCHK    n_cf_tr0b, 0
    mov     rdi, rbx
    call    crafter_slot_tick
    QCHK    n_cf_tk0, 0
    mov     rdi, rbx
    xor     esi, esi
    call    crafter_slot_set_enabled
    QCHK    n_cf_se1, 1
    mov     rdi, rbx
    call    crafter_slot_trigger
    QCHK    n_cf_trd, 0
    mov     rdi, rbx
    xor     esi, esi
    call    crafter_slot_set_enabled
    QCHK    n_cf_se0, 0
    mov     rdi, rbx
    mov     esi, 2
    call    crafter_slot_set_enabled
    QCHK    n_cf_se2, 0
    mov     rdi, rbx
    mov     esi, 1
    call    crafter_slot_reset
    QCHK    n_cf_rs, 1
    mov     rdi, rbx
    call    crafter_slot_is_enabled
    QCHK    n_cf_en1b, 1
    mov     rdi, rbx
    mov     esi, 2
    call    crafter_slot_reset
    QCHK    n_cf_rs2, 0
    mov     rdi, rbx
    call    crafter_slot_is_enabled
    QCHK    n_cf_en1b, 1
    xor     edi, edi
    call    crafter_slot_get_cooldown
    QCHK    n_cf_gn, -1
    xor     edi, edi
    call    crafter_slot_is_enabled
    QCHK    n_cf_fln, 0
    xor     edi, edi
    call    crafter_slot_is_triggered
    QCHK    n_cf_fln, 0
    xor     edi, edi
    mov     esi, 1
    call    crafter_slot_set_enabled
    QCHK    n_cf_sen, 0
    xor     edi, edi
    call    crafter_slot_trigger
    QCHK    n_cf_trn, 0
    xor     edi, edi
    call    crafter_slot_tick
    QCHK    n_cf_tkn, -1
    xor     edi, edi
    xor     esi, esi
    call    crafter_slot_reset
    QCHK    n_cf_rsn, 0
    mov     edi, 1
    call    crafter_slot_create
    mov     rbx, rax
    mov     rdi, rbx
    call    crafter_slot_trigger
    xor     edi, edi
    call    crafter_slot_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    crafter_slot_copy
    QCHK    n_cf_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    crafter_slot_copy
    QCHK    n_cf_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    crafter_slot_equals
    QCHK    n_cf_eq, 1
    mov     rdi, r12
    call    crafter_slot_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    crafter_slot_equals
    QCHK    n_cf_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    crafter_slot_copy
    QCHK    n_cf_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16q_buf]
    mov     edx, 24
    call    crafter_slot_serialize
    QCHK    n_cf_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16q_buf]
    mov     edx, 23
    call    crafter_slot_serialize
    QCHK    n_cf_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16q_buf]
    mov     edx, 24
    call    crafter_slot_serialize
    QCHK    n_cf_ser, 24
    mov     eax, dword ptr [rip + s16q_buf]
    QCHK    n_cf_mg, 0x31465243
    mov     eax, dword ptr [rip + s16q_buf + 4]
    QCHK    n_cf_sen1, 1
    mov     eax, dword ptr [rip + s16q_buf + 8]
    QCHK    n_cf_str1, 1
    mov     eax, dword ptr [rip + s16q_buf + 12]
    QCHK    n_cf_scd, 10
    mov     eax, dword ptr [rip + s16q_buf + 16]
    QCHK    n_cf_sr1, 0
    mov     eax, dword ptr [rip + s16q_buf + 20]
    QCHK    n_cf_sr2, 0
    call    crafter_slot_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    crafter_slot_copy
    mov     dword ptr [r13 + 0], 2
    mov     rdi, r13
    lea     rsi, [rip + s16q_buf2]
    mov     edx, 24
    call    crafter_slot_serialize
    QCHK    n_cf_sb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    crafter_slot_copy
    mov     dword ptr [r13 + 4], 2
    mov     rdi, r13
    lea     rsi, [rip + s16q_buf2]
    mov     edx, 24
    call    crafter_slot_serialize
    QCHK    n_cf_sb2, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    crafter_slot_copy
    mov     dword ptr [r13 + 4], 1
    mov     dword ptr [r13 + 8], 0
    mov     rdi, r13
    lea     rsi, [rip + s16q_buf2]
    mov     edx, 24
    call    crafter_slot_serialize
    QCHK    n_cf_sb3, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    crafter_slot_copy
    mov     dword ptr [r13 + 4], 0
    mov     dword ptr [r13 + 8], 5
    mov     rdi, r13
    lea     rsi, [rip + s16q_buf2]
    mov     edx, 24
    call    crafter_slot_serialize
    QCHK    n_cf_sb4, 0
    lea     rdi, [rip + s16q_buf]
    mov     esi, 23
    call    crafter_slot_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cf_den]
    call    t16q_chk
    lea     rdi, [rip + s16q_buf2]
    lea     rsi, [rip + s16q_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16q_buf2], 0x31465244
    lea     rdi, [rip + s16q_buf2]
    mov     esi, 24
    call    crafter_slot_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cf_dem]
    call    t16q_chk
    lea     rdi, [rip + s16q_buf2]
    lea     rsi, [rip + s16q_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16q_buf2 + 4], 2
    lea     rdi, [rip + s16q_buf2]
    mov     esi, 24
    call    crafter_slot_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cf_dee]
    call    t16q_chk
    lea     rdi, [rip + s16q_buf2]
    lea     rsi, [rip + s16q_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16q_buf2 + 8], 1
    mov     dword ptr [rip + s16q_buf2 + 12], 0
    lea     rdi, [rip + s16q_buf2]
    mov     esi, 24
    call    crafter_slot_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cf_det]
    call    t16q_chk
    lea     rdi, [rip + s16q_buf]
    mov     esi, 24
    call    crafter_slot_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cf_de]
    call    t16q_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    crafter_slot_equals
    QCHK    n_cf_deeq, 1
    mov     rdi, rbx
    call    crafter_slot_clear
    mov     rdi, rbx
    call    crafter_slot_is_enabled
    QCHK    n_cf_clr, 0
    mov     rdi, rbx
    call    crafter_slot_is_triggered
    QCHK    n_cf_clr, 0

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
