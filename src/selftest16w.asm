.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 16 batch W selftests:
#   warden_anger, goat_ram, wither_skull, slime_size
# ---------------------------------------------------------------------------

.macro W1 fn, lbl, val
    mov     rdi, r13
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16w_chk
.endm

.macro W2 fn, arg, lbl, val
    mov     rdi, r13
    mov     esi, \arg
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16w_chk
.endm

.macro W1N fn, lbl, val
    xor     edi, edi
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16w_chk
.endm

.macro W2N fn, arg, lbl, val
    xor     edi, edi
    mov     esi, \arg
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16w_chk
.endm

.macro WRAW lbl, val
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16w_chk
.endm

.macro WSER fn, lbl, val
    mov     rdi, r13
    lea     rsi, [rip + s16w_buf]
    mov     edx, 24
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16w_chk
.endm

.macro WSERN fn, lbl, val
    xor     edi, edi
    lea     rsi, [rip + s16w_buf]
    mov     edx, 24
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16w_chk
.endm

.macro WSERC fn, lbl, val
    mov     rdi, r13
    lea     rsi, [rip + s16w_buf]
    mov     edx, 23
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16w_chk
.endm

.macro WWORD lbl, off, val
    mov     eax, dword ptr [rip + s16w_buf + \off]
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16w_chk
.endm

.section .bss
.align 16
s16w_buf:  .skip 64

.section .rodata
# warden_anger
n_wa_cre:   .asciz "warden.create.nonnull"
n_wa_z:     .asciz "warden.create.zero"
n_wa_tk0:   .asciz "warden.tick.idle0"
n_wa_ad0:   .asciz "warden.add.0_0"
n_wa_ad151: .asciz "warden.add.151_0"
n_wa_ad34:  .asciz "warden.add.34_1"
n_wa_a34:   .asciz "warden.add.anger34"
n_wa_w1:    .asciz "warden.add.warning1"
n_wa_ad1:   .asciz "warden.add.1to35_1"
n_wa_w2:    .asciz "warden.add.warning2_at35"
n_wa_ad44:  .asciz "warden.add.44to79_1"
n_wa_w2b:   .asciz "warden.add.warning2_at79"
n_wa_ad1b:  .asciz "warden.add.1to80_1"
n_wa_w3:    .asciz "warden.add.warning3_at80"
n_wa_ad39:  .asciz "warden.add.39to119_1"
n_wa_w3b:   .asciz "warden.add.warning3_at119"
n_wa_ad1c:  .asciz "warden.add.1to120_1"
n_wa_w4:    .asciz "warden.add.warning4_at120"
n_wa_ad30:  .asciz "warden.add.30to150_1"
n_wa_a150:  .asciz "warden.add.anger150"
n_wa_w4b:   .asciz "warden.add.warning4_at150"
n_wa_mx1:   .asciz "warden.add.max_angry1"
n_wa_adfull: .asciz "warden.add.at_full0"
n_wa_tkd:   .asciz "warden.tick.dec_returns1"
n_wa_a149:  .asciz "warden.tick.anger149"
n_wa_mx0:   .asciz "warden.tick.max_angry0"
n_wa_rs:    .asciz "warden.reset.1"
n_wa_rsa:   .asciz "warden.reset.anger0"
n_wa_rsw:   .asciz "warden.reset.warning0"
n_wa_gn:    .asciz "warden.null.get_m1"
n_wa_fln:   .asciz "warden.null.flags0"
n_wa_adn:   .asciz "warden.null.add0"
n_wa_tkn:   .asciz "warden.null.tick_m1"
n_wa_rsn:   .asciz "warden.null.reset0"
n_wa_cpn:   .asciz "warden.copy.null0"
n_wa_cp:    .asciz "warden.copy.1"
n_wa_eq:    .asciz "warden.copy.equals1"
n_wa_eq0:   .asciz "warden.mutated.equals0"
n_wa_cp2:   .asciz "warden.copy.restore1"
n_wa_sern:  .asciz "warden.ser.null0"
n_wa_serc:  .asciz "warden.ser.cap23_0"
n_wa_ser:   .asciz "warden.ser.len24"
n_wa_mg:    .asciz "warden.ser.magic"
n_wa_sa:    .asciz "warden.ser.anger50"
n_wa_sr1:   .asciz "warden.ser.res8_0"
n_wa_sr2:   .asciz "warden.ser.res12_0"
n_wa_sr3:   .asciz "warden.ser.res16_0"
n_wa_sr4:   .asciz "warden.ser.res20_0"
n_wa_sb1:   .asciz "warden.ser.anger151_0"
n_wa_den:   .asciz "warden.deser.len23_0"
n_wa_dem:   .asciz "warden.deser.magic0"
n_wa_dv:    .asciz "warden.deser.anger151_0"
n_wa_de:    .asciz "warden.deser.ok"
n_wa_deeq:  .asciz "warden.deser.equals1"
n_wa_clr:   .asciz "warden.clear.zero"

# goat_ram
n_go_cre:   .asciz "goat.create.nonnull"
n_go_z:     .asciz "goat.create.zero"
n_go_tk0:   .asciz "goat.tick.idle0"
n_go_sc:    .asciz "goat.start_charge.1"
n_go_cd100: .asciz "goat.start_charge.cd100"
n_go_ch1:   .asciz "goat.start_charge.charging1"
n_go_sc2:   .asciz "goat.start_charge.again0"
n_go_cd1:   .asciz "goat.tick99.cd1"
n_go_ch1b:  .asciz "goat.tick99.charging1"
n_go_tke:   .asciz "goat.tick100.expire1"
n_go_cd0:   .asciz "goat.tick100.cd0"
n_go_ch0:   .asciz "goat.tick100.charging0"
n_go_tkz:   .asciz "goat.tick.idle_again0"
n_go_rs:    .asciz "goat.reset.1"
n_go_gn:    .asciz "goat.null.get_m1"
n_go_scn:   .asciz "goat.null.start_charge0"
n_go_tkn:   .asciz "goat.null.tick_m1"
n_go_rsn:   .asciz "goat.null.reset0"
n_go_cpn:   .asciz "goat.copy.null0"
n_go_cp:    .asciz "goat.copy.1"
n_go_eq:    .asciz "goat.copy.equals1"
n_go_eq0:   .asciz "goat.mutated.equals0"
n_go_cp2:   .asciz "goat.copy.restore1"
n_go_sern:  .asciz "goat.ser.null0"
n_go_serc:  .asciz "goat.ser.cap23_0"
n_go_ser:   .asciz "goat.ser.len24"
n_go_mg:    .asciz "goat.ser.magic"
n_go_scd:   .asciz "goat.ser.cd95"
n_go_sch:   .asciz "goat.ser.charging1"
n_go_sr1:   .asciz "goat.ser.res12_0"
n_go_sr2:   .asciz "goat.ser.res16_0"
n_go_sr3:   .asciz "goat.ser.res20_0"
n_go_sb1:   .asciz "goat.ser.cd101_0"
n_go_sb2:   .asciz "goat.ser.charging2_0"
n_go_sb3:   .asciz "goat.ser.charging_cd0_0"
n_go_den:   .asciz "goat.deser.len23_0"
n_go_dem:   .asciz "goat.deser.magic0"
n_go_dv:    .asciz "goat.deser.charging_cd0_0"
n_go_de:    .asciz "goat.deser.ok"
n_go_deeq:  .asciz "goat.deser.equals1"
n_go_clr:   .asciz "goat.clear.zero"

# wither_skull
n_wk_cre:   .asciz "wither.create.nonnull"
n_wk_z:     .asciz "wither.create.zero"
n_wk_tk0:   .asciz "wither.tick.inactive0"
n_wk_ex0:   .asciz "wither.explode.inactive0"
n_wk_ln:    .asciz "wither.launch.1"
n_wk_act1:  .asciz "wither.launch.active1"
n_wk_t600:  .asciz "wither.launch.ticks600"
n_wk_ln2:   .asciz "wither.launch.again0"
n_wk_tk1:   .asciz "wither.tick599.ticks1"
n_wk_act1b: .asciz "wither.tick599.active1"
n_wk_end:   .asciz "wither.tick600.expire1"
n_wk_act0:  .asciz "wither.tick600.active0"
n_wk_t0:    .asciz "wither.tick600.ticks0"
n_wk_tkz:   .asciz "wither.tick.idle_again0"
n_wk_ex:    .asciz "wither.explode.1"
n_wk_ex2:   .asciz "wither.explode.again0"
n_wk_rs:    .asciz "wither.reset.1"
n_wk_gn:    .asciz "wither.null.get_m1"
n_wk_actn:  .asciz "wither.null.active0"
n_wk_lnn:   .asciz "wither.null.launch0"
n_wk_tkn:   .asciz "wither.null.tick_m1"
n_wk_exn:   .asciz "wither.null.explode0"
n_wk_rsn:   .asciz "wither.null.reset0"
n_wk_cpn:   .asciz "wither.copy.null0"
n_wk_cp:    .asciz "wither.copy.1"
n_wk_eq:    .asciz "wither.copy.equals1"
n_wk_eq0:   .asciz "wither.mutated.equals0"
n_wk_cp2:   .asciz "wither.copy.restore1"
n_wk_sern:  .asciz "wither.ser.null0"
n_wk_serc:  .asciz "wither.ser.cap23_0"
n_wk_ser:   .asciz "wither.ser.len24"
n_wk_mg:    .asciz "wither.ser.magic"
n_wk_sa:    .asciz "wither.ser.active1"
n_wk_st:    .asciz "wither.ser.ticks595"
n_wk_sr1:   .asciz "wither.ser.res12_0"
n_wk_sr2:   .asciz "wither.ser.res16_0"
n_wk_sr3:   .asciz "wither.ser.res20_0"
n_wk_sb1:   .asciz "wither.ser.active2_0"
n_wk_sb2:   .asciz "wither.ser.inactive_ticks1_0"
n_wk_sb3:   .asciz "wither.ser.active_ticks601_0"
n_wk_den:   .asciz "wither.deser.len23_0"
n_wk_dem:   .asciz "wither.deser.magic0"
n_wk_dv:    .asciz "wither.deser.inactive_ticks1_0"
n_wk_de:    .asciz "wither.deser.ok"
n_wk_deeq:  .asciz "wither.deser.equals1"
n_wk_clr:   .asciz "wither.clear.zero"

# slime_size
n_sl_cr128: .asciz "slime.create.128_null"
n_sl_cre:   .asciz "slime.create.nonnull"
n_sl_z:     .asciz "slime.create.zero"
n_sl_sp0:   .asciz "slime.create.split0"
n_sl_ss1:   .asciz "slime.set_size.1_1"
n_sl_s1:    .asciz "slime.set_size.size1"
n_sl_t1:    .asciz "slime.set_size.is_tiny1"
n_sl_b0:    .asciz "slime.set_size.is_baby0"
n_sl_sp1:   .asciz "slime.size1.split0"
n_sl_ss5:   .asciz "slime.set_size.5_1"
n_sl_sp2:   .asciz "slime.size5.split_1"
n_sl_s2:    .asciz "slime.size5.size2"
n_sl_sp3:   .asciz "slime.size2.split_1"
n_sl_s1b:   .asciz "slime.size2.size1"
n_sl_rs:    .asciz "slime.reset.1"
n_sl_rs0:   .asciz "slime.reset.size0"
n_sl_rsb:   .asciz "slime.reset.is_baby1"
n_sl_ss127: .asciz "slime.set_size.127_1"
n_sl_ss128: .asciz "slime.set_size.128_0"
n_sl_s127:  .asciz "slime.set_size.unchanged127"
n_sl_same:  .asciz "slime.set_size.same0"
n_sl_gn:    .asciz "slime.null.get_m1"
n_sl_fln:   .asciz "slime.null.flags0"
n_sl_spn:   .asciz "slime.null.split0"
n_sl_ssn:   .asciz "slime.null.set_size0"
n_sl_rsn:   .asciz "slime.null.reset0"
n_sl_cpn:   .asciz "slime.copy.null0"
n_sl_cp:    .asciz "slime.copy.1"
n_sl_eq:    .asciz "slime.copy.equals1"
n_sl_eq0:   .asciz "slime.mutated.equals0"
n_sl_cp2:   .asciz "slime.copy.restore1"
n_sl_sern:  .asciz "slime.ser.null0"
n_sl_serc:  .asciz "slime.ser.cap23_0"
n_sl_ser:   .asciz "slime.ser.len24"
n_sl_mg:    .asciz "slime.ser.magic"
n_sl_ss:    .asciz "slime.ser.size4"
n_sl_sr1:   .asciz "slime.ser.res8_0"
n_sl_sr2:   .asciz "slime.ser.res12_0"
n_sl_sr3:   .asciz "slime.ser.res16_0"
n_sl_sr4:   .asciz "slime.ser.res20_0"
n_sl_sb1:   .asciz "slime.ser.size128_0"
n_sl_den:   .asciz "slime.deser.len23_0"
n_sl_dem:   .asciz "slime.deser.magic0"
n_sl_dv:    .asciz "slime.deser.size128_0"
n_sl_de:    .asciz "slime.deser.ok"
n_sl_deeq:  .asciz "slime.deser.equals1"
n_sl_clr:   .asciz "slime.clear.zero"

.text
.type t16w_chk, @function
t16w_chk:
    jmp     rt_check_eq

.global selftest16w_main
.type selftest16w_main, @function
selftest16w_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ============================== warden_anger ==============================
    call    warden_anger_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    WRAW    n_wa_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lwa_skip_cr
    W1      warden_anger_get_anger, n_wa_z, 0
    W1      warden_anger_get_warning, n_wa_z, 0
    W1      warden_anger_is_max_angry, n_wa_z, 0
    W1      warden_anger_tick, n_wa_tk0, 0
    W2      warden_anger_add_anger, 0, n_wa_ad0, 0
    W2      warden_anger_add_anger, 151, n_wa_ad151, 0
    W2      warden_anger_add_anger, 34, n_wa_ad34, 1
    W1      warden_anger_get_anger, n_wa_a34, 34
    W1      warden_anger_get_warning, n_wa_w1, 1
    W2      warden_anger_add_anger, 1, n_wa_ad1, 1
    W1      warden_anger_get_warning, n_wa_w2, 2
    W2      warden_anger_add_anger, 44, n_wa_ad44, 1
    W1      warden_anger_get_warning, n_wa_w2b, 2
    W2      warden_anger_add_anger, 1, n_wa_ad1b, 1
    W1      warden_anger_get_warning, n_wa_w3, 3
    W2      warden_anger_add_anger, 39, n_wa_ad39, 1
    W1      warden_anger_get_warning, n_wa_w3b, 3
    W2      warden_anger_add_anger, 1, n_wa_ad1c, 1
    W1      warden_anger_get_warning, n_wa_w4, 4
    W2      warden_anger_add_anger, 30, n_wa_ad30, 1
    W1      warden_anger_get_anger, n_wa_a150, 150
    W1      warden_anger_get_warning, n_wa_w4b, 4
    W1      warden_anger_is_max_angry, n_wa_mx1, 1
    W2      warden_anger_add_anger, 1, n_wa_adfull, 0
    W1      warden_anger_tick, n_wa_tkd, 1
    W1      warden_anger_get_anger, n_wa_a149, 149
    W1      warden_anger_is_max_angry, n_wa_mx0, 0
    W1      warden_anger_reset, n_wa_rs, 1
    W1      warden_anger_get_anger, n_wa_rsa, 0
    W1      warden_anger_get_warning, n_wa_rsw, 0
    W1N     warden_anger_get_anger, n_wa_gn, -1
    W1N     warden_anger_get_warning, n_wa_gn, -1
    W1N     warden_anger_is_max_angry, n_wa_fln, 0
    W2N     warden_anger_add_anger, 1, n_wa_adn, 0
    W1N     warden_anger_tick, n_wa_tkn, -1
    W1N     warden_anger_reset, n_wa_rsn, 0

    W2      warden_anger_add_anger, 50, n_wa_ad34, 1
    call    warden_anger_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    warden_anger_copy
    mov     edi, eax
    WRAW    n_wa_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    warden_anger_copy
    mov     edi, eax
    WRAW    n_wa_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    warden_anger_equals
    mov     edi, eax
    WRAW    n_wa_eq, 1
    mov     rdi, rbx
    call    warden_anger_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    warden_anger_equals
    mov     edi, eax
    WRAW    n_wa_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    warden_anger_copy
    mov     edi, eax
    WRAW    n_wa_cp2, 1

    WSERN   warden_anger_serialize, n_wa_sern, 0
    WSERC   warden_anger_serialize, n_wa_serc, 0
    WSER    warden_anger_serialize, n_wa_ser, 24
    WWORD   n_wa_mg, 0, 0x31445257
    WWORD   n_wa_sa, 4, 50
    WWORD   n_wa_sr1, 8, 0
    WWORD   n_wa_sr2, 12, 0
    WWORD   n_wa_sr3, 16, 0
    WWORD   n_wa_sr4, 20, 0
    call    warden_anger_create
    mov     r12, rax
    mov     rdi, r12
    mov     rsi, r13
    call    warden_anger_copy
    mov     dword ptr [r12 + 0], 151
    mov     rdi, r12
    lea     rsi, [rip + s16w_buf]
    mov     edx, 24
    call    warden_anger_serialize
    mov     edi, eax
    WRAW    n_wa_sb1, 0
    lea     rdi, [rip + s16w_buf]
    mov     esi, 23
    call    warden_anger_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    WRAW    n_wa_den, 1
    mov     dword ptr [rip + s16w_buf], 0x31445258
    lea     rdi, [rip + s16w_buf]
    mov     esi, 24
    call    warden_anger_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    WRAW    n_wa_dem, 1
    lea     rdi, [rip + s16w_buf]
    mov     esi, 24
    call    warden_anger_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    WRAW    n_wa_dv, 1
    WSER    warden_anger_serialize, n_wa_ser, 24
    lea     rdi, [rip + s16w_buf]
    mov     esi, 24
    call    warden_anger_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    WRAW    n_wa_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    warden_anger_equals
    mov     edi, eax
    WRAW    n_wa_deeq, 1
    mov     rdi, r13
    call    warden_anger_clear
    W1      warden_anger_get_anger, n_wa_clr, 0
    W1      warden_anger_get_warning, n_wa_clr, 0
.Lwa_skip_cr:

# ============================== goat_ram ==============================
    call    goat_ram_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    WRAW    n_go_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lgo_skip_cr
    W1      goat_ram_get_cooldown, n_go_z, 0
    W1      goat_ram_is_charging, n_go_z, 0
    W1      goat_ram_tick, n_go_tk0, 0
    W1      goat_ram_start_charge, n_go_sc, 1
    W1      goat_ram_get_cooldown, n_go_cd100, 100
    W1      goat_ram_is_charging, n_go_ch1, 1
    W1      goat_ram_start_charge, n_go_sc2, 0
    mov     r14d, 99
.Lgo_l1:
    mov     rdi, r13
    call    goat_ram_tick
    dec     r14d
    jnz     .Lgo_l1
    W1      goat_ram_get_cooldown, n_go_cd1, 1
    W1      goat_ram_is_charging, n_go_ch1b, 1
    W1      goat_ram_tick, n_go_tke, 1
    W1      goat_ram_get_cooldown, n_go_cd0, 0
    W1      goat_ram_is_charging, n_go_ch0, 0
    W1      goat_ram_tick, n_go_tkz, 0
    W1      goat_ram_reset, n_go_rs, 1
    W1N     goat_ram_get_cooldown, n_go_gn, -1
    W1N     goat_ram_is_charging, n_go_gn, -1
    W1N     goat_ram_start_charge, n_go_scn, 0
    W1N     goat_ram_tick, n_go_tkn, -1
    W1N     goat_ram_reset, n_go_rsn, 0

    W1      goat_ram_start_charge, n_go_sc, 1
    mov     r14d, 5
.Lgo_l2:
    mov     rdi, r13
    call    goat_ram_tick
    dec     r14d
    jnz     .Lgo_l2
    call    goat_ram_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    goat_ram_copy
    mov     edi, eax
    WRAW    n_go_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    goat_ram_copy
    mov     edi, eax
    WRAW    n_go_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    goat_ram_equals
    mov     edi, eax
    WRAW    n_go_eq, 1
    mov     rdi, rbx
    call    goat_ram_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    goat_ram_equals
    mov     edi, eax
    WRAW    n_go_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    goat_ram_copy
    mov     edi, eax
    WRAW    n_go_cp2, 1

    WSERN   goat_ram_serialize, n_go_sern, 0
    WSERC   goat_ram_serialize, n_go_serc, 0
    WSER    goat_ram_serialize, n_go_ser, 24
    WWORD   n_go_mg, 0, 0x31544F47
    WWORD   n_go_scd, 4, 95
    WWORD   n_go_sch, 8, 1
    WWORD   n_go_sr1, 12, 0
    WWORD   n_go_sr2, 16, 0
    WWORD   n_go_sr3, 20, 0
    call    goat_ram_create
    mov     r12, rax
    mov     rdi, r12
    mov     rsi, r13
    call    goat_ram_copy
    mov     dword ptr [r12 + 0], 101
    mov     rdi, r12
    lea     rsi, [rip + s16w_buf]
    mov     edx, 24
    call    goat_ram_serialize
    mov     edi, eax
    WRAW    n_go_sb1, 0
    mov     rdi, r12
    mov     rsi, r13
    call    goat_ram_copy
    mov     dword ptr [r12 + 4], 2
    mov     rdi, r12
    lea     rsi, [rip + s16w_buf]
    mov     edx, 24
    call    goat_ram_serialize
    mov     edi, eax
    WRAW    n_go_sb2, 0
    mov     rdi, r12
    mov     rsi, r13
    call    goat_ram_copy
    mov     dword ptr [r12 + 0], 0
    mov     dword ptr [r12 + 4], 1
    mov     rdi, r12
    lea     rsi, [rip + s16w_buf]
    mov     edx, 24
    call    goat_ram_serialize
    mov     edi, eax
    WRAW    n_go_sb3, 0
    lea     rdi, [rip + s16w_buf]
    mov     esi, 23
    call    goat_ram_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    WRAW    n_go_den, 1
    mov     dword ptr [rip + s16w_buf], 0x31544F48
    lea     rdi, [rip + s16w_buf]
    mov     esi, 24
    call    goat_ram_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    WRAW    n_go_dem, 1
    mov     dword ptr [rip + s16w_buf + 8], 0
    mov     dword ptr [rip + s16w_buf + 4], 1
    lea     rdi, [rip + s16w_buf]
    mov     esi, 24
    call    goat_ram_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    WRAW    n_go_dv, 1
    WSER    goat_ram_serialize, n_go_ser, 24
    lea     rdi, [rip + s16w_buf]
    mov     esi, 24
    call    goat_ram_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    WRAW    n_go_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    goat_ram_equals
    mov     edi, eax
    WRAW    n_go_deeq, 1
    mov     rdi, r13
    call    goat_ram_clear
    W1      goat_ram_get_cooldown, n_go_clr, 0
    W1      goat_ram_is_charging, n_go_clr, 0
.Lgo_skip_cr:

# ============================== wither_skull ==============================
    call    wither_skull_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    WRAW    n_wk_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lwk_skip_cr
    W1      wither_skull_is_active, n_wk_z, 0
    W1      wither_skull_get_ticks, n_wk_z, 0
    W1      wither_skull_tick, n_wk_tk0, 0
    W1      wither_skull_explode, n_wk_ex0, 0
    W1      wither_skull_launch, n_wk_ln, 1
    W1      wither_skull_is_active, n_wk_act1, 1
    W1      wither_skull_get_ticks, n_wk_t600, 600
    W1      wither_skull_launch, n_wk_ln2, 0
    mov     r14d, 599
.Lwk_l1:
    mov     rdi, r13
    call    wither_skull_tick
    dec     r14d
    jnz     .Lwk_l1
    W1      wither_skull_get_ticks, n_wk_tk1, 1
    W1      wither_skull_is_active, n_wk_act1b, 1
    W1      wither_skull_tick, n_wk_end, 1
    W1      wither_skull_is_active, n_wk_act0, 0
    W1      wither_skull_get_ticks, n_wk_t0, 0
    W1      wither_skull_tick, n_wk_tkz, 0
    W1      wither_skull_launch, n_wk_ln, 1
    W1      wither_skull_explode, n_wk_ex, 1
    W1      wither_skull_is_active, n_wk_act0, 0
    W1      wither_skull_get_ticks, n_wk_t0, 0
    W1      wither_skull_explode, n_wk_ex2, 0
    W1      wither_skull_reset, n_wk_rs, 1
    W1N     wither_skull_is_active, n_wk_actn, 0
    W1N     wither_skull_get_ticks, n_wk_gn, -1
    W1N     wither_skull_launch, n_wk_lnn, 0
    W1N     wither_skull_tick, n_wk_tkn, -1
    W1N     wither_skull_explode, n_wk_exn, 0
    W1N     wither_skull_reset, n_wk_rsn, 0

    W1      wither_skull_launch, n_wk_ln, 1
    mov     r14d, 5
.Lwk_l2:
    mov     rdi, r13
    call    wither_skull_tick
    dec     r14d
    jnz     .Lwk_l2
    call    wither_skull_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    wither_skull_copy
    mov     edi, eax
    WRAW    n_wk_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    wither_skull_copy
    mov     edi, eax
    WRAW    n_wk_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    wither_skull_equals
    mov     edi, eax
    WRAW    n_wk_eq, 1
    mov     rdi, rbx
    call    wither_skull_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    wither_skull_equals
    mov     edi, eax
    WRAW    n_wk_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    wither_skull_copy
    mov     edi, eax
    WRAW    n_wk_cp2, 1

    WSERN   wither_skull_serialize, n_wk_sern, 0
    WSERC   wither_skull_serialize, n_wk_serc, 0
    WSER    wither_skull_serialize, n_wk_ser, 24
    WWORD   n_wk_mg, 0, 0x314B5357
    WWORD   n_wk_sa, 4, 1
    WWORD   n_wk_st, 8, 595
    WWORD   n_wk_sr1, 12, 0
    WWORD   n_wk_sr2, 16, 0
    WWORD   n_wk_sr3, 20, 0
    call    wither_skull_create
    mov     r12, rax
    mov     rdi, r12
    mov     rsi, r13
    call    wither_skull_copy
    mov     dword ptr [r12 + 0], 2
    mov     rdi, r12
    lea     rsi, [rip + s16w_buf]
    mov     edx, 24
    call    wither_skull_serialize
    mov     edi, eax
    WRAW    n_wk_sb1, 0
    mov     rdi, r12
    mov     rsi, r13
    call    wither_skull_copy
    mov     dword ptr [r12 + 0], 0
    mov     dword ptr [r12 + 4], 1
    mov     rdi, r12
    lea     rsi, [rip + s16w_buf]
    mov     edx, 24
    call    wither_skull_serialize
    mov     edi, eax
    WRAW    n_wk_sb2, 0
    mov     rdi, r12
    mov     rsi, r13
    call    wither_skull_copy
    mov     dword ptr [r12 + 4], 601
    mov     rdi, r12
    lea     rsi, [rip + s16w_buf]
    mov     edx, 24
    call    wither_skull_serialize
    mov     edi, eax
    WRAW    n_wk_sb3, 0
    lea     rdi, [rip + s16w_buf]
    mov     esi, 23
    call    wither_skull_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    WRAW    n_wk_den, 1
    mov     dword ptr [rip + s16w_buf], 0x314B5358
    lea     rdi, [rip + s16w_buf]
    mov     esi, 24
    call    wither_skull_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    WRAW    n_wk_dem, 1
    mov     dword ptr [rip + s16w_buf + 4], 0
    mov     dword ptr [rip + s16w_buf + 8], 1
    lea     rdi, [rip + s16w_buf]
    mov     esi, 24
    call    wither_skull_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    WRAW    n_wk_dv, 1
    WSER    wither_skull_serialize, n_wk_ser, 24
    lea     rdi, [rip + s16w_buf]
    mov     esi, 24
    call    wither_skull_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    WRAW    n_wk_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    wither_skull_equals
    mov     edi, eax
    WRAW    n_wk_deeq, 1
    mov     rdi, r13
    call    wither_skull_clear
    W1      wither_skull_is_active, n_wk_clr, 0
    W1      wither_skull_get_ticks, n_wk_clr, 0
.Lwk_skip_cr:

# ============================== slime_size ==============================
    mov     edi, 128
    call    slime_size_create
    test    rax, rax
    sete    al
    movzx   edi, al
    WRAW    n_sl_cr128, 1
    xor     edi, edi
    call    slime_size_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    WRAW    n_sl_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lsl_skip_cr
    W1      slime_size_get_size, n_sl_z, 0
    W1      slime_size_is_baby, n_sl_z, 1
    W1      slime_size_is_tiny, n_sl_z, 0
    W1      slime_size_split, n_sl_sp0, 0
    W2      slime_size_set_size, 1, n_sl_ss1, 1
    W1      slime_size_get_size, n_sl_s1, 1
    W1      slime_size_is_tiny, n_sl_t1, 1
    W1      slime_size_is_baby, n_sl_b0, 0
    W1      slime_size_split, n_sl_sp1, 0
    W2      slime_size_set_size, 5, n_sl_ss5, 1
    W1      slime_size_split, n_sl_sp2, 1
    W1      slime_size_get_size, n_sl_s2, 2
    W1      slime_size_split, n_sl_sp3, 1
    W1      slime_size_get_size, n_sl_s1b, 1
    W1      slime_size_reset, n_sl_rs, 1
    W1      slime_size_get_size, n_sl_rs0, 0
    W1      slime_size_is_baby, n_sl_rsb, 1
    W2      slime_size_set_size, 127, n_sl_ss127, 1
    W2      slime_size_set_size, 128, n_sl_ss128, 0
    W1      slime_size_get_size, n_sl_s127, 127
    W2      slime_size_set_size, 127, n_sl_same, 0
    W1N     slime_size_get_size, n_sl_gn, -1
    W1N     slime_size_is_tiny, n_sl_fln, 0
    W1N     slime_size_is_baby, n_sl_fln, 0
    W1N     slime_size_split, n_sl_spn, 0
    W2N     slime_size_set_size, 1, n_sl_ssn, 0
    W1N     slime_size_reset, n_sl_rsn, 0

    mov     edi, 8
    call    slime_size_create
    mov     r13, rax
    mov     rdi, r13
    call    slime_size_split
    xor     edi, edi
    call    slime_size_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    slime_size_copy
    mov     edi, eax
    WRAW    n_sl_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    slime_size_copy
    mov     edi, eax
    WRAW    n_sl_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    slime_size_equals
    mov     edi, eax
    WRAW    n_sl_eq, 1
    mov     rdi, rbx
    call    slime_size_split
    mov     rdi, rbx
    mov     rsi, r13
    call    slime_size_equals
    mov     edi, eax
    WRAW    n_sl_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    slime_size_copy
    mov     edi, eax
    WRAW    n_sl_cp2, 1

    WSERN   slime_size_serialize, n_sl_sern, 0
    WSERC   slime_size_serialize, n_sl_serc, 0
    WSER    slime_size_serialize, n_sl_ser, 24
    WWORD   n_sl_mg, 0, 0x314D4C53
    WWORD   n_sl_ss, 4, 4
    WWORD   n_sl_sr1, 8, 0
    WWORD   n_sl_sr2, 12, 0
    WWORD   n_sl_sr3, 16, 0
    WWORD   n_sl_sr4, 20, 0
    mov     edi, 1
    call    slime_size_create
    mov     r12, rax
    mov     dword ptr [r12 + 0], 128
    mov     rdi, r12
    lea     rsi, [rip + s16w_buf]
    mov     edx, 24
    call    slime_size_serialize
    mov     edi, eax
    WRAW    n_sl_sb1, 0
    lea     rdi, [rip + s16w_buf]
    mov     esi, 23
    call    slime_size_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    WRAW    n_sl_den, 1
    mov     dword ptr [rip + s16w_buf], 0x314D4C54
    lea     rdi, [rip + s16w_buf]
    mov     esi, 24
    call    slime_size_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    WRAW    n_sl_dem, 1
    mov     dword ptr [rip + s16w_buf + 4], 128
    lea     rdi, [rip + s16w_buf]
    mov     esi, 24
    call    slime_size_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    WRAW    n_sl_dv, 1
    WSER    slime_size_serialize, n_sl_ser, 24
    lea     rdi, [rip + s16w_buf]
    mov     esi, 24
    call    slime_size_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    WRAW    n_sl_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    slime_size_equals
    mov     edi, eax
    WRAW    n_sl_deeq, 1
    mov     rdi, r13
    call    slime_size_clear
    W1      slime_size_get_size, n_sl_clr, 0
    W1      slime_size_is_baby, n_sl_clr, 1
.Lsl_skip_cr:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
