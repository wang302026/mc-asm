.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 16 batch K selftests: trident, crossbow, fishing_hook, conduit
# ---------------------------------------------------------------------------

.macro KCHK lbl, val
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16k_chk
.endm

.section .bss
.align 16
s16k_buf:  .skip 64
s16k_buf2: .skip 64

.section .rodata
# trident
n_tr_cre: .asciz "trident.create.nonnull"
n_tr_cr4: .asciz "trident.create.loyalty4_null"
n_tr_loy: .asciz "trident.create.loyalty2"
n_tr_th0: .asciz "trident.create.thrown0"
n_tr_tk0: .asciz "trident.create.ticks0"
n_tr_re0: .asciz "trident.reel.idle0"
n_tr_tki: .asciz "trident.tick.idle0"
n_tr_th:  .asciz "trident.throw.1"
n_tr_is1: .asciz "trident.is_thrown1"
n_tr_t20: .asciz "trident.throw.ticks20"
n_tr_th2: .asciz "trident.throw.again0"
n_tr_tk:  .asciz "trident.tick.19_left0"
n_tr_t19: .asciz "trident.tick.ticks19"
n_tr_catch:.asciz "trident.tick.19th_catch1"
n_tr_isc0:.asciz "trident.catch.thrown0"
n_tr_tc0: .asciz "trident.catch.ticks0"
n_tr_th3: .asciz "trident.throw.again_for_reel1"
n_tr_re1: .asciz "trident.reel.1"
n_tr_irc0:.asciz "trident.reel.thrown0"
n_tr_irc1:.asciz "trident.reel.ticks0"
n_tr_l0:  .asciz "trident.loyalty0.thrown1"
n_tr_l0t: .asciz "trident.loyalty0.ticks0"
n_tr_l0tk:.asciz "trident.loyalty0.tick0"
n_tr_l0i: .asciz "trident.loyalty0.still_thrown1"
n_tr_l0r: .asciz "trident.loyalty0.reel1"
n_tr_gn:  .asciz "trident.gets.null_m1"
n_tr_bn:  .asciz "trident.booleans.null0"
n_tr_thn: .asciz "trident.throw.null0"
n_tr_tkn: .asciz "trident.tick.null_m1"
n_tr_ren: .asciz "trident.reel.null0"
n_tr_cpn: .asciz "trident.copy.null0"
n_tr_cp:  .asciz "trident.copy.1"
n_tr_eq:  .asciz "trident.copy.equals1"
n_tr_eq0: .asciz "trident.mutated.equals0"
n_tr_cp2: .asciz "trident.copy.restore1"
n_tr_sern:.asciz "trident.ser.null0"
n_tr_serc:.asciz "trident.ser.cap23_0"
n_tr_ser: .asciz "trident.ser.len24"
n_tr_serm:.asciz "trident.ser.magic"
n_tr_serl:.asciz "trident.ser.loyalty3"
n_tr_sert:.asciz "trident.ser.thrown1"
n_tr_serk:.asciz "trident.ser.ticks30"
n_tr_serr:.asciz "trident.ser.reserved0"
n_tr_serb1:.asciz "trident.ser.loyalty4_0"
n_tr_serb2:.asciz "trident.ser.idle_ticks30_0"
n_tr_serb3:.asciz "trident.ser.lost_ticks10_0"
n_tr_serb4:.asciz "trident.ser.ticks31_0"
n_tr_serb5:.asciz "trident.ser.thrown_ticks0_0"
n_tr_den: .asciz "trident.deser.len23_0"
n_tr_dem: .asciz "trident.deser.bad_magic0"
n_tr_de:  .asciz "trident.deser.ok"
n_tr_deeq:.asciz "trident.deser.equals1"
n_tr_deb1:.asciz "trident.deser.loyalty4_0"
n_tr_deb2:.asciz "trident.deser.idle_ticks30_0"
n_tr_deb3:.asciz "trident.deser.lost_ticks10_0"
n_tr_deb4:.asciz "trident.deser.ticks31_0"
n_tr_clr: .asciz "trident.clear.resets"

# crossbow
n_cb_cre: .asciz "crossbow.create.nonnull"
n_cb_c0:  .asciz "crossbow.create.charge0"
n_cb_ch0: .asciz "crossbow.create.charged0"
n_cb_ld0: .asciz "crossbow.create.loaded0"
n_cb_c24: .asciz "crossbow.charge24.ticks24"
n_cb_ch24:.asciz "crossbow.charge24.charged0"
n_cb_tk1: .asciz "crossbow.25th_tick_returns1"
n_cb_c25: .asciz "crossbow.charged.charge25"
n_cb_ch1: .asciz "crossbow.charged.charged1"
n_cb_tk2: .asciz "crossbow.charged.tick0"
n_cb_c25b:.asciz "crossbow.charged.charge_stays25"
n_cb_f0:  .asciz "crossbow.fire.unloaded_0"
n_cb_still:.asciz "crossbow.fire.unloaded_keeps_charged1"
n_cb_ld:  .asciz "crossbow.load.1"
n_cb_ld2: .asciz "crossbow.load.again0"
n_cb_il1: .asciz "crossbow.is_loaded1"
n_cb_f1:  .asciz "crossbow.fire.loaded_1"
n_cb_ic0: .asciz "crossbow.fire.charged0"
n_cb_ic0b:.asciz "crossbow.fire.charge0"
n_cb_il0: .asciz "crossbow.fire.loaded0"
n_cb_ld3: .asciz "crossbow.load.again1"
n_cb_ul:  .asciz "crossbow.unload.1"
n_cb_il0b:.asciz "crossbow.unload.loaded0"
n_cb_ul2: .asciz "crossbow.unload.again0"
n_cb_tk3: .asciz "crossbow.tick_charge.before_reset1"
n_cb_rst: .asciz "crossbow.reset.1"
n_cb_rc0: .asciz "crossbow.reset.charge0"
n_cb_rch0:.asciz "crossbow.reset.charged0"
n_cb_rld0:.asciz "crossbow.reset.loaded0"
n_cb_gn:  .asciz "crossbow.gets.null_m1"
n_cb_bn:  .asciz "crossbow.booleans.null0"
n_cb_tn:  .asciz "crossbow.tick.null_m1"
n_cb_ln:  .asciz "crossbow.load.null0"
n_cb_un:  .asciz "crossbow.unload.null0"
n_cb_fn:  .asciz "crossbow.fire.null0"
n_cb_rn:  .asciz "crossbow.reset.null0"
n_cb_cpn: .asciz "crossbow.copy.null0"
n_cb_cp:  .asciz "crossbow.copy.1"
n_cb_eq:  .asciz "crossbow.copy.equals1"
n_cb_eq0: .asciz "crossbow.mutated.equals0"
n_cb_cp2: .asciz "crossbow.copy.restore1"
n_cb_sern:.asciz "crossbow.ser.null0"
n_cb_serc:.asciz "crossbow.ser.cap15_0"
n_cb_ser: .asciz "crossbow.ser.len16"
n_cb_serm:.asciz "crossbow.ser.magic"
n_cb_serc1:.asciz "crossbow.ser.charge1"
n_cb_sercd:.asciz "crossbow.ser.charged0"
n_cb_serld:.asciz "crossbow.ser.loaded1"
n_cb_serb1:.asciz "crossbow.ser.charge26_0"
n_cb_serb2:.asciz "crossbow.ser.charged1_charge24_0"
n_cb_serb3:.asciz "crossbow.ser.charged2_0"
n_cb_serb4:.asciz "crossbow.ser.loaded2_0"
n_cb_den: .asciz "crossbow.deser.len15_0"
n_cb_dem: .asciz "crossbow.deser.bad_magic0"
n_cb_de:  .asciz "crossbow.deser.ok"
n_cb_deeq:.asciz "crossbow.deser.equals1"
n_cb_deb1:.asciz "crossbow.deser.charge26_0"
n_cb_deb2:.asciz "crossbow.deser.charged1_charge24_0"
n_cb_deb3:.asciz "crossbow.deser.charged2_0"
n_cb_deb4:.asciz "crossbow.deser.loaded2_0"
n_cb_clr: .asciz "crossbow.clear.resets"

# fishing_hook
n_fh_cre: .asciz "fishing.create.nonnull"
n_fh_cr6: .asciz "fishing.create.luck6_null"
n_fh_s0:  .asciz "fishing.create.state0"
n_fh_b0:  .asciz "fishing.create.bite0"
n_fh_l3:  .asciz "fishing.create.luck3"
n_fh_ib0: .asciz "fishing.create.biting0"
n_fh_bi0: .asciz "fishing.bite.idle0"
n_fh_tk0: .asciz "fishing.tick.idle0"
n_fh_re0: .asciz "fishing.reel.idle0"
n_fh_ca:  .asciz "fishing.cast.1"
n_fh_s1:  .asciz "fishing.cast.state1"
n_fh_ca2: .asciz "fishing.cast.again0"
n_fh_bi:  .asciz "fishing.bite.1"
n_fh_s2:  .asciz "fishing.bite.state2"
n_fh_b60: .asciz "fishing.bite.ticks60"
n_fh_ib1: .asciz "fishing.bite.biting1"
n_fh_bi2: .asciz "fishing.bite.again0"
n_fh_tk:  .asciz "fishing.tick.0"
n_fh_b59: .asciz "fishing.tick.ticks59"
n_fh_tk2: .asciz "fishing.tick.last_catch1"
n_fh_s1b: .asciz "fishing.catch.state1"
n_fh_b0b: .asciz "fishing.catch.bite0"
n_fh_ib0b:.asciz "fishing.catch.biting0"
n_fh_re:  .asciz "fishing.reel.1"
n_fh_s0b: .asciz "fishing.reel.state0"
n_fh_gn:  .asciz "fishing.gets.null_m1"
n_fh_bn:  .asciz "fishing.biting.null0"
n_fh_can: .asciz "fishing.cast.null0"
n_fh_bin: .asciz "fishing.bite.null0"
n_fh_tn:  .asciz "fishing.tick.null_m1"
n_fh_ren: .asciz "fishing.reel.null0"
n_fh_cpn: .asciz "fishing.copy.null0"
n_fh_cp:  .asciz "fishing.copy.1"
n_fh_eq:  .asciz "fishing.copy.equals1"
n_fh_eq0: .asciz "fishing.mutated.equals0"
n_fh_cp2: .asciz "fishing.copy.restore1"
n_fh_sern:.asciz "fishing.ser.null0"
n_fh_serc:.asciz "fishing.ser.cap23_0"
n_fh_ser: .asciz "fishing.ser.len24"
n_fh_serm:.asciz "fishing.ser.magic"
n_fh_sers:.asciz "fishing.ser.state2"
n_fh_serb:.asciz "fishing.ser.bite60"
n_fh_serl:.asciz "fishing.ser.luck3"
n_fh_serr:.asciz "fishing.ser.reserved0"
n_fh_serb1:.asciz "fishing.ser.state3_0"
n_fh_serb2:.asciz "fishing.ser.luck6_0"
n_fh_serb3:.asciz "fishing.ser.idle_bite1_0"
n_fh_serb4:.asciz "fishing.ser.bite_state_bite0_0"
n_fh_serb5:.asciz "fishing.ser.bite61_0"
n_fh_den: .asciz "fishing.deser.len23_0"
n_fh_dem: .asciz "fishing.deser.bad_magic0"
n_fh_de:  .asciz "fishing.deser.ok"
n_fh_deeq:.asciz "fishing.deser.equals1"
n_fh_deb1:.asciz "fishing.deser.state3_0"
n_fh_deb2:.asciz "fishing.deser.luck6_0"
n_fh_deb3:.asciz "fishing.deser.idle_bite1_0"
n_fh_deb4:.asciz "fishing.deser.bite_state_bite0_0"
n_fh_deb5:.asciz "fishing.deser.bite61_0"
n_fh_clr: .asciz "fishing.clear.resets"

# conduit
n_cd_cre: .asciz "conduit.create.nonnull"
n_cd_a0:  .asciz "conduit.create.active0"
n_cd_t0:  .asciz "conduit.create.targets0"
n_cd_k0:  .asciz "conduit.create.ticks0"
n_cd_r0:  .asciz "conduit.refresh.inactive0"
n_cd_tk0: .asciz "conduit.tick.inactive0"
n_cd_ac0: .asciz "conduit.activate.0_0"
n_cd_ac65:.asciz "conduit.activate.65_0"
n_cd_ac3: .asciz "conduit.activate.3_1"
n_cd_a1:  .asciz "conduit.activate.active1"
n_cd_t3:  .asciz "conduit.activate.targets3"
n_cd_k0b: .asciz "conduit.activate.ticks0"
n_cd_ac2: .asciz "conduit.activate.again0"
n_cd_rf0: .asciz "conduit.refresh.0_0"
n_cd_rf65:.asciz "conduit.refresh.65_0"
n_cd_rf5: .asciz "conduit.refresh.5_1"
n_cd_t5:  .asciz "conduit.refresh.targets5"
n_cd_k0c: .asciz "conduit.refresh.ticks0"
n_cd_tk1: .asciz "conduit.tick.expire1"
n_cd_ia0: .asciz "conduit.expire.active0"
n_cd_it0: .asciz "conduit.expire.targets0"
n_cd_ik0: .asciz "conduit.expire.ticks0"
n_cd_tk2: .asciz "conduit.tick.idle0"
n_cd_ac4: .asciz "conduit.activate.4_1"
n_cd_de:  .asciz "conduit.deactivate.1"
n_cd_ia0b:.asciz "conduit.deactivate.active0"
n_cd_it0b:.asciz "conduit.deactivate.targets0"
n_cd_ik0b:.asciz "conduit.deactivate.ticks0"
n_cd_de0: .asciz "conduit.deactivate.again0"
n_cd_gn:  .asciz "conduit.gets.null_m1"
n_cd_an:  .asciz "conduit.get_active.null0"
n_cd_acn: .asciz "conduit.activate.null0"
n_cd_rfn: .asciz "conduit.refresh.null0"
n_cd_tkn: .asciz "conduit.tick.null_m1"
n_cd_del: .asciz "conduit.deactivate.null0"
n_cd_cpn: .asciz "conduit.copy.null0"
n_cd_cp:  .asciz "conduit.copy.1"
n_cd_eq:  .asciz "conduit.copy.equals1"
n_cd_eq0: .asciz "conduit.mutated.equals0"
n_cd_cp2: .asciz "conduit.copy.restore1"
n_cd_sern:.asciz "conduit.ser.null0"
n_cd_serc:.asciz "conduit.ser.cap23_0"
n_cd_ser: .asciz "conduit.ser.len24"
n_cd_serm:.asciz "conduit.ser.magic"
n_cd_sera:.asciz "conduit.ser.active1"
n_cd_sert:.asciz "conduit.ser.targets4"
n_cd_serk:.asciz "conduit.ser.ticks50"
n_cd_serr:.asciz "conduit.ser.reserved0"
n_cd_serb1:.asciz "conduit.ser.active2_0"
n_cd_serb2:.asciz "conduit.ser.idle_targets1_0"
n_cd_serb3:.asciz "conduit.ser.idle_ticks1_0"
n_cd_serb4:.asciz "conduit.ser.active_targets0_0"
n_cd_serb5:.asciz "conduit.ser.active_targets65_0"
n_cd_serb6:.asciz "conduit.ser.active_ticks120_0"
n_cd_den: .asciz "conduit.deser.len23_0"
n_cd_dem: .asciz "conduit.deser.bad_magic0"
n_cd_de2: .asciz "conduit.deser.ok"
n_cd_deeq:.asciz "conduit.deser.equals1"
n_cd_deb1:.asciz "conduit.deser.active2_0"
n_cd_deb2:.asciz "conduit.deser.idle_targets1_0"
n_cd_deb3:.asciz "conduit.deser.idle_ticks1_0"
n_cd_deb4:.asciz "conduit.deser.active_targets0_0"
n_cd_deb5:.asciz "conduit.deser.active_targets65_0"
n_cd_deb6:.asciz "conduit.deser.active_ticks120_0"
n_cd_clr: .asciz "conduit.clear.resets"

.section .text

.type t16k_chk, @function
t16k_chk:
    jmp     rt_check_eq

.global selftest16k_main
.type selftest16k_main, @function
selftest16k_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ================================= trident =================================
    mov     edi, 4
    call    trident_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_tr_cr4]
    call    t16k_chk
    mov     edi, 2
    call    trident_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_tr_cre]
    call    t16k_chk
    mov     rdi, rbx
    call    trident_get_loyalty
    KCHK    n_tr_loy, 2
    mov     rdi, rbx
    call    trident_is_thrown
    KCHK    n_tr_th0, 0
    mov     rdi, rbx
    call    trident_get_return_ticks
    KCHK    n_tr_tk0, 0
    mov     rdi, rbx
    call    trident_reel
    KCHK    n_tr_re0, 0
    mov     rdi, rbx
    call    trident_tick
    KCHK    n_tr_tki, 0
    mov     rdi, rbx
    call    trident_throw
    KCHK    n_tr_th, 1
    mov     rdi, rbx
    call    trident_is_thrown
    KCHK    n_tr_is1, 1
    mov     rdi, rbx
    call    trident_get_return_ticks
    KCHK    n_tr_t20, 20
    mov     rdi, rbx
    call    trident_throw
    KCHK    n_tr_th2, 0
    mov     rdi, rbx
    call    trident_tick
    KCHK    n_tr_tk, 0
    mov     rdi, rbx
    call    trident_get_return_ticks
    KCHK    n_tr_t19, 19
    mov     r14d, 18
.Ltr_loop:
    mov     rdi, rbx
    call    trident_tick
    dec     r14d
    jnz     .Ltr_loop
    mov     rdi, rbx
    call    trident_tick
    KCHK    n_tr_catch, 1
    mov     rdi, rbx
    call    trident_is_thrown
    KCHK    n_tr_isc0, 0
    mov     rdi, rbx
    call    trident_get_return_ticks
    KCHK    n_tr_tc0, 0
    mov     rdi, rbx
    call    trident_throw
    KCHK    n_tr_th3, 1
    mov     rdi, rbx
    call    trident_reel
    KCHK    n_tr_re1, 1
    mov     rdi, rbx
    call    trident_is_thrown
    KCHK    n_tr_irc0, 0
    mov     rdi, rbx
    call    trident_get_return_ticks
    KCHK    n_tr_irc1, 0
    xor     edi, edi
    call    trident_create
    mov     r12, rax
    mov     rdi, r12
    call    trident_throw
    KCHK    n_tr_l0, 1
    mov     rdi, r12
    call    trident_get_return_ticks
    KCHK    n_tr_l0t, 0
    mov     rdi, r12
    call    trident_tick
    KCHK    n_tr_l0tk, 0
    mov     rdi, r12
    call    trident_is_thrown
    KCHK    n_tr_l0i, 1
    mov     rdi, r12
    call    trident_reel
    KCHK    n_tr_l0r, 1
    xor     edi, edi
    call    trident_get_loyalty
    KCHK    n_tr_gn, -1
    xor     edi, edi
    call    trident_get_return_ticks
    KCHK    n_tr_gn, -1
    xor     edi, edi
    call    trident_is_thrown
    KCHK    n_tr_bn, 0
    xor     edi, edi
    call    trident_throw
    KCHK    n_tr_thn, 0
    xor     edi, edi
    call    trident_tick
    KCHK    n_tr_tkn, -1
    xor     edi, edi
    call    trident_reel
    KCHK    n_tr_ren, 0
    mov     edi, 3
    call    trident_create
    mov     rbx, rax
    mov     rdi, rbx
    call    trident_throw
    mov     edi, 1
    call    trident_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    trident_copy
    KCHK    n_tr_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    trident_copy
    KCHK    n_tr_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    trident_equals
    KCHK    n_tr_eq, 1
    mov     rdi, r12
    call    trident_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    trident_equals
    KCHK    n_tr_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    trident_copy
    KCHK    n_tr_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16k_buf]
    mov     edx, 24
    call    trident_serialize
    KCHK    n_tr_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16k_buf]
    mov     edx, 23
    call    trident_serialize
    KCHK    n_tr_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16k_buf]
    mov     edx, 24
    call    trident_serialize
    KCHK    n_tr_ser, 24
    mov     eax, dword ptr [rip + s16k_buf]
    KCHK    n_tr_serm, 0x31495254
    mov     eax, dword ptr [rip + s16k_buf + 4]
    KCHK    n_tr_serl, 3
    mov     eax, dword ptr [rip + s16k_buf + 8]
    KCHK    n_tr_sert, 1
    mov     eax, dword ptr [rip + s16k_buf + 12]
    KCHK    n_tr_serk, 30
    mov     eax, dword ptr [rip + s16k_buf + 16]
    KCHK    n_tr_serr, 0
    mov     eax, dword ptr [rip + s16k_buf + 20]
    KCHK    n_tr_serr, 0
    call    trident_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    trident_copy
    mov     dword ptr [r13 + 0], 4
    mov     rdi, r13
    lea     rsi, [rip + s16k_buf2]
    mov     edx, 24
    call    trident_serialize
    KCHK    n_tr_serb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    trident_copy
    mov     dword ptr [r13 + 4], 0
    mov     rdi, r13
    lea     rsi, [rip + s16k_buf2]
    mov     edx, 24
    call    trident_serialize
    KCHK    n_tr_serb2, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    trident_copy
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 8], 10
    mov     rdi, r13
    lea     rsi, [rip + s16k_buf2]
    mov     edx, 24
    call    trident_serialize
    KCHK    n_tr_serb3, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    trident_copy
    mov     dword ptr [r13 + 8], 31
    mov     rdi, r13
    lea     rsi, [rip + s16k_buf2]
    mov     edx, 24
    call    trident_serialize
    KCHK    n_tr_serb4, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    trident_copy
    mov     dword ptr [r13 + 8], 0
    mov     rdi, r13
    lea     rsi, [rip + s16k_buf2]
    mov     edx, 24
    call    trident_serialize
    KCHK    n_tr_serb5, 0
    lea     rdi, [rip + s16k_buf]
    mov     esi, 23
    call    trident_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_tr_den]
    call    t16k_chk
    lea     rdi, [rip + s16k_buf2]
    lea     rsi, [rip + s16k_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16k_buf2], 0x31495255
    lea     rdi, [rip + s16k_buf2]
    mov     esi, 24
    call    trident_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_tr_dem]
    call    t16k_chk
    lea     rdi, [rip + s16k_buf]
    mov     esi, 24
    call    trident_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_tr_de]
    call    t16k_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    trident_equals
    KCHK    n_tr_deeq, 1
    # invalid deserialize x5
    lea     rdi, [rip + s16k_buf2]
    lea     rsi, [rip + s16k_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16k_buf2 + 4], 4
    lea     rdi, [rip + s16k_buf2]
    mov     esi, 24
    call    trident_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_tr_deb1]
    call    t16k_chk
    lea     rdi, [rip + s16k_buf2]
    lea     rsi, [rip + s16k_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16k_buf2 + 8], 0
    lea     rdi, [rip + s16k_buf2]
    mov     esi, 24
    call    trident_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_tr_deb2]
    call    t16k_chk
    lea     rdi, [rip + s16k_buf2]
    lea     rsi, [rip + s16k_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16k_buf2 + 4], 0
    mov     dword ptr [rip + s16k_buf2 + 12], 10
    lea     rdi, [rip + s16k_buf2]
    mov     esi, 24
    call    trident_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_tr_deb3]
    call    t16k_chk
    lea     rdi, [rip + s16k_buf2]
    lea     rsi, [rip + s16k_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16k_buf2 + 12], 31
    lea     rdi, [rip + s16k_buf2]
    mov     esi, 24
    call    trident_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_tr_deb4]
    call    t16k_chk
    mov     rdi, rbx
    call    trident_clear
    mov     rdi, rbx
    call    trident_is_thrown
    KCHK    n_tr_clr, 0
    mov     rdi, rbx
    call    trident_get_return_ticks
    KCHK    n_tr_clr, 0

# ================================= crossbow ================================
    call    crossbow_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cb_cre]
    call    t16k_chk
    mov     rdi, rbx
    call    crossbow_get_charge_ticks
    KCHK    n_cb_c0, 0
    mov     rdi, rbx
    call    crossbow_is_charged
    KCHK    n_cb_ch0, 0
    mov     rdi, rbx
    call    crossbow_is_loaded
    KCHK    n_cb_ld0, 0
    mov     r14d, 24
.Lcb_loop:
    mov     rdi, rbx
    call    crossbow_tick_charge
    dec     r14d
    jnz     .Lcb_loop
    mov     rdi, rbx
    call    crossbow_get_charge_ticks
    KCHK    n_cb_c24, 24
    mov     rdi, rbx
    call    crossbow_is_charged
    KCHK    n_cb_ch24, 0
    mov     rdi, rbx
    call    crossbow_tick_charge
    KCHK    n_cb_tk1, 1
    mov     rdi, rbx
    call    crossbow_get_charge_ticks
    KCHK    n_cb_c25, 25
    mov     rdi, rbx
    call    crossbow_is_charged
    KCHK    n_cb_ch1, 1
    mov     rdi, rbx
    call    crossbow_tick_charge
    KCHK    n_cb_tk2, 0
    mov     rdi, rbx
    call    crossbow_get_charge_ticks
    KCHK    n_cb_c25b, 25
    mov     rdi, rbx
    call    crossbow_fire
    KCHK    n_cb_f0, 0
    mov     rdi, rbx
    call    crossbow_is_charged
    KCHK    n_cb_still, 1
    mov     rdi, rbx
    call    crossbow_load
    KCHK    n_cb_ld, 1
    mov     rdi, rbx
    call    crossbow_load
    KCHK    n_cb_ld2, 0
    mov     rdi, rbx
    call    crossbow_is_loaded
    KCHK    n_cb_il1, 1
    mov     rdi, rbx
    call    crossbow_fire
    KCHK    n_cb_f1, 1
    mov     rdi, rbx
    call    crossbow_is_charged
    KCHK    n_cb_ic0, 0
    mov     rdi, rbx
    call    crossbow_get_charge_ticks
    KCHK    n_cb_ic0b, 0
    mov     rdi, rbx
    call    crossbow_is_loaded
    KCHK    n_cb_il0, 0
    mov     rdi, rbx
    call    crossbow_load
    KCHK    n_cb_ld3, 1
    mov     rdi, rbx
    call    crossbow_unload
    KCHK    n_cb_ul, 1
    mov     rdi, rbx
    call    crossbow_is_loaded
    KCHK    n_cb_il0b, 0
    mov     rdi, rbx
    call    crossbow_unload
    KCHK    n_cb_ul2, 0
    mov     rdi, rbx
    call    crossbow_tick_charge
    KCHK    n_cb_tk3, 0
    mov     rdi, rbx
    call    crossbow_reset
    KCHK    n_cb_rst, 1
    mov     rdi, rbx
    call    crossbow_get_charge_ticks
    KCHK    n_cb_rc0, 0
    mov     rdi, rbx
    call    crossbow_is_charged
    KCHK    n_cb_rch0, 0
    mov     rdi, rbx
    call    crossbow_is_loaded
    KCHK    n_cb_rld0, 0
    xor     edi, edi
    call    crossbow_get_charge_ticks
    KCHK    n_cb_gn, -1
    xor     edi, edi
    call    crossbow_is_charged
    KCHK    n_cb_bn, 0
    xor     edi, edi
    call    crossbow_is_loaded
    KCHK    n_cb_bn, 0
    xor     edi, edi
    call    crossbow_tick_charge
    KCHK    n_cb_tn, -1
    xor     edi, edi
    call    crossbow_load
    KCHK    n_cb_ln, 0
    xor     edi, edi
    call    crossbow_unload
    KCHK    n_cb_un, 0
    xor     edi, edi
    call    crossbow_fire
    KCHK    n_cb_fn, 0
    xor     edi, edi
    call    crossbow_reset
    KCHK    n_cb_rn, 0
    mov     rdi, rbx
    call    crossbow_tick_charge
    mov     rdi, rbx
    call    crossbow_load
    call    crossbow_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    crossbow_copy
    KCHK    n_cb_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    crossbow_copy
    KCHK    n_cb_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    crossbow_equals
    KCHK    n_cb_eq, 1
    mov     rdi, r12
    call    crossbow_tick_charge
    mov     rdi, r12
    mov     rsi, rbx
    call    crossbow_equals
    KCHK    n_cb_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    crossbow_copy
    KCHK    n_cb_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16k_buf]
    mov     edx, 16
    call    crossbow_serialize
    KCHK    n_cb_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16k_buf]
    mov     edx, 15
    call    crossbow_serialize
    KCHK    n_cb_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16k_buf]
    mov     edx, 16
    call    crossbow_serialize
    KCHK    n_cb_ser, 16
    mov     eax, dword ptr [rip + s16k_buf]
    KCHK    n_cb_serm, 0x31425243
    mov     eax, dword ptr [rip + s16k_buf + 4]
    KCHK    n_cb_serc1, 1
    mov     eax, dword ptr [rip + s16k_buf + 8]
    KCHK    n_cb_sercd, 0
    mov     eax, dword ptr [rip + s16k_buf + 12]
    KCHK    n_cb_serld, 1
    call    crossbow_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    crossbow_copy
    mov     dword ptr [r13 + 0], 26
    mov     rdi, r13
    lea     rsi, [rip + s16k_buf2]
    mov     edx, 16
    call    crossbow_serialize
    KCHK    n_cb_serb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    crossbow_copy
    mov     dword ptr [r13 + 0], 24
    mov     dword ptr [r13 + 4], 1
    mov     rdi, r13
    lea     rsi, [rip + s16k_buf2]
    mov     edx, 16
    call    crossbow_serialize
    KCHK    n_cb_serb2, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    crossbow_copy
    mov     dword ptr [r13 + 4], 2
    mov     rdi, r13
    lea     rsi, [rip + s16k_buf2]
    mov     edx, 16
    call    crossbow_serialize
    KCHK    n_cb_serb3, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    crossbow_copy
    mov     dword ptr [r13 + 8], 2
    mov     rdi, r13
    lea     rsi, [rip + s16k_buf2]
    mov     edx, 16
    call    crossbow_serialize
    KCHK    n_cb_serb4, 0
    lea     rdi, [rip + s16k_buf]
    mov     esi, 15
    call    crossbow_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cb_den]
    call    t16k_chk
    lea     rdi, [rip + s16k_buf2]
    lea     rsi, [rip + s16k_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16k_buf2], 0x31425244
    lea     rdi, [rip + s16k_buf2]
    mov     esi, 16
    call    crossbow_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cb_dem]
    call    t16k_chk
    lea     rdi, [rip + s16k_buf]
    mov     esi, 16
    call    crossbow_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cb_de]
    call    t16k_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    crossbow_equals
    KCHK    n_cb_deeq, 1
    lea     rdi, [rip + s16k_buf2]
    lea     rsi, [rip + s16k_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16k_buf2 + 4], 26
    lea     rdi, [rip + s16k_buf2]
    mov     esi, 16
    call    crossbow_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cb_deb1]
    call    t16k_chk
    lea     rdi, [rip + s16k_buf2]
    lea     rsi, [rip + s16k_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16k_buf2 + 4], 24
    mov     dword ptr [rip + s16k_buf2 + 8], 1
    lea     rdi, [rip + s16k_buf2]
    mov     esi, 16
    call    crossbow_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cb_deb2]
    call    t16k_chk
    lea     rdi, [rip + s16k_buf2]
    lea     rsi, [rip + s16k_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16k_buf2 + 8], 2
    lea     rdi, [rip + s16k_buf2]
    mov     esi, 16
    call    crossbow_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cb_deb3]
    call    t16k_chk
    lea     rdi, [rip + s16k_buf2]
    lea     rsi, [rip + s16k_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16k_buf2 + 12], 2
    lea     rdi, [rip + s16k_buf2]
    mov     esi, 16
    call    crossbow_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cb_deb4]
    call    t16k_chk
    mov     rdi, rbx
    call    crossbow_clear
    mov     rdi, rbx
    call    crossbow_get_charge_ticks
    KCHK    n_cb_clr, 0
    mov     rdi, rbx
    call    crossbow_is_loaded
    KCHK    n_cb_clr, 0

# =============================== fishing_hook ==============================
    mov     edi, 6
    call    fishing_hook_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_fh_cr6]
    call    t16k_chk
    mov     edi, 3
    call    fishing_hook_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_fh_cre]
    call    t16k_chk
    mov     rdi, rbx
    call    fishing_hook_get_state
    KCHK    n_fh_s0, 0
    mov     rdi, rbx
    call    fishing_hook_get_bite_ticks
    KCHK    n_fh_b0, 0
    mov     rdi, rbx
    call    fishing_hook_get_luck
    KCHK    n_fh_l3, 3
    mov     rdi, rbx
    call    fishing_hook_is_biting
    KCHK    n_fh_ib0, 0
    mov     rdi, rbx
    call    fishing_hook_bite
    KCHK    n_fh_bi0, 0
    mov     rdi, rbx
    call    fishing_hook_tick
    KCHK    n_fh_tk0, 0
    mov     rdi, rbx
    call    fishing_hook_reel
    KCHK    n_fh_re0, 0
    mov     rdi, rbx
    call    fishing_hook_cast
    KCHK    n_fh_ca, 1
    mov     rdi, rbx
    call    fishing_hook_get_state
    KCHK    n_fh_s1, 1
    mov     rdi, rbx
    call    fishing_hook_cast
    KCHK    n_fh_ca2, 0
    mov     rdi, rbx
    call    fishing_hook_bite
    KCHK    n_fh_bi, 1
    mov     rdi, rbx
    call    fishing_hook_get_state
    KCHK    n_fh_s2, 2
    mov     rdi, rbx
    call    fishing_hook_get_bite_ticks
    KCHK    n_fh_b60, 60
    mov     rdi, rbx
    call    fishing_hook_is_biting
    KCHK    n_fh_ib1, 1
    mov     rdi, rbx
    call    fishing_hook_bite
    KCHK    n_fh_bi2, 0
    mov     rdi, rbx
    call    fishing_hook_tick
    KCHK    n_fh_tk, 0
    mov     rdi, rbx
    call    fishing_hook_get_bite_ticks
    KCHK    n_fh_b59, 59
    mov     dword ptr [rbx + 4], 1
    mov     rdi, rbx
    call    fishing_hook_tick
    KCHK    n_fh_tk2, 1
    mov     rdi, rbx
    call    fishing_hook_get_state
    KCHK    n_fh_s1b, 1
    mov     rdi, rbx
    call    fishing_hook_get_bite_ticks
    KCHK    n_fh_b0b, 0
    mov     rdi, rbx
    call    fishing_hook_is_biting
    KCHK    n_fh_ib0b, 0
    mov     rdi, rbx
    call    fishing_hook_reel
    KCHK    n_fh_re, 1
    mov     rdi, rbx
    call    fishing_hook_get_state
    KCHK    n_fh_s0b, 0
    xor     edi, edi
    call    fishing_hook_get_state
    KCHK    n_fh_gn, -1
    xor     edi, edi
    call    fishing_hook_get_bite_ticks
    KCHK    n_fh_gn, -1
    xor     edi, edi
    call    fishing_hook_get_luck
    KCHK    n_fh_gn, -1
    xor     edi, edi
    call    fishing_hook_is_biting
    KCHK    n_fh_bn, 0
    xor     edi, edi
    call    fishing_hook_cast
    KCHK    n_fh_can, 0
    xor     edi, edi
    call    fishing_hook_bite
    KCHK    n_fh_bin, 0
    xor     edi, edi
    call    fishing_hook_tick
    KCHK    n_fh_tn, -1
    xor     edi, edi
    call    fishing_hook_reel
    KCHK    n_fh_ren, 0
    mov     rdi, rbx
    call    fishing_hook_cast
    mov     rdi, rbx
    call    fishing_hook_bite
    mov     edi, 3
    call    fishing_hook_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    fishing_hook_copy
    KCHK    n_fh_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    fishing_hook_copy
    KCHK    n_fh_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    fishing_hook_equals
    KCHK    n_fh_eq, 1
    mov     rdi, r12
    call    fishing_hook_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    fishing_hook_equals
    KCHK    n_fh_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    fishing_hook_copy
    KCHK    n_fh_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16k_buf]
    mov     edx, 24
    call    fishing_hook_serialize
    KCHK    n_fh_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16k_buf]
    mov     edx, 23
    call    fishing_hook_serialize
    KCHK    n_fh_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16k_buf]
    mov     edx, 24
    call    fishing_hook_serialize
    KCHK    n_fh_ser, 24
    mov     eax, dword ptr [rip + s16k_buf]
    KCHK    n_fh_serm, 0x31485346
    mov     eax, dword ptr [rip + s16k_buf + 4]
    KCHK    n_fh_sers, 2
    mov     eax, dword ptr [rip + s16k_buf + 8]
    KCHK    n_fh_serb, 60
    mov     eax, dword ptr [rip + s16k_buf + 12]
    KCHK    n_fh_serl, 3
    mov     eax, dword ptr [rip + s16k_buf + 16]
    KCHK    n_fh_serr, 0
    mov     eax, dword ptr [rip + s16k_buf + 20]
    KCHK    n_fh_serr, 0
    call    fishing_hook_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    fishing_hook_copy
    mov     dword ptr [r13 + 0], 3
    mov     rdi, r13
    lea     rsi, [rip + s16k_buf2]
    mov     edx, 24
    call    fishing_hook_serialize
    KCHK    n_fh_serb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    fishing_hook_copy
    mov     dword ptr [r13 + 8], 6
    mov     rdi, r13
    lea     rsi, [rip + s16k_buf2]
    mov     edx, 24
    call    fishing_hook_serialize
    KCHK    n_fh_serb2, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    fishing_hook_copy
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    mov     rdi, r13
    lea     rsi, [rip + s16k_buf2]
    mov     edx, 24
    call    fishing_hook_serialize
    KCHK    n_fh_serb3, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    fishing_hook_copy
    mov     dword ptr [r13 + 4], 0
    mov     rdi, r13
    lea     rsi, [rip + s16k_buf2]
    mov     edx, 24
    call    fishing_hook_serialize
    KCHK    n_fh_serb4, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    fishing_hook_copy
    mov     dword ptr [r13 + 4], 61
    mov     rdi, r13
    lea     rsi, [rip + s16k_buf2]
    mov     edx, 24
    call    fishing_hook_serialize
    KCHK    n_fh_serb5, 0
    lea     rdi, [rip + s16k_buf]
    mov     esi, 23
    call    fishing_hook_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_fh_den]
    call    t16k_chk
    lea     rdi, [rip + s16k_buf2]
    lea     rsi, [rip + s16k_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16k_buf2], 0x31485347
    lea     rdi, [rip + s16k_buf2]
    mov     esi, 24
    call    fishing_hook_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_fh_dem]
    call    t16k_chk
    lea     rdi, [rip + s16k_buf]
    mov     esi, 24
    call    fishing_hook_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_fh_de]
    call    t16k_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    fishing_hook_equals
    KCHK    n_fh_deeq, 1
    lea     rdi, [rip + s16k_buf2]
    lea     rsi, [rip + s16k_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16k_buf2 + 4], 3
    lea     rdi, [rip + s16k_buf2]
    mov     esi, 24
    call    fishing_hook_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_fh_deb1]
    call    t16k_chk
    lea     rdi, [rip + s16k_buf2]
    lea     rsi, [rip + s16k_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16k_buf2 + 12], 6
    lea     rdi, [rip + s16k_buf2]
    mov     esi, 24
    call    fishing_hook_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_fh_deb2]
    call    t16k_chk
    lea     rdi, [rip + s16k_buf2]
    lea     rsi, [rip + s16k_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16k_buf2 + 4], 0
    mov     dword ptr [rip + s16k_buf2 + 8], 1
    lea     rdi, [rip + s16k_buf2]
    mov     esi, 24
    call    fishing_hook_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_fh_deb3]
    call    t16k_chk
    lea     rdi, [rip + s16k_buf2]
    lea     rsi, [rip + s16k_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16k_buf2 + 8], 0
    lea     rdi, [rip + s16k_buf2]
    mov     esi, 24
    call    fishing_hook_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_fh_deb4]
    call    t16k_chk
    lea     rdi, [rip + s16k_buf2]
    lea     rsi, [rip + s16k_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16k_buf2 + 8], 61
    lea     rdi, [rip + s16k_buf2]
    mov     esi, 24
    call    fishing_hook_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_fh_deb5]
    call    t16k_chk
    mov     rdi, rbx
    call    fishing_hook_clear
    mov     rdi, rbx
    call    fishing_hook_get_state
    KCHK    n_fh_clr, 0
    mov     rdi, rbx
    call    fishing_hook_get_bite_ticks
    KCHK    n_fh_clr, 0
    mov     rdi, rbx
    call    fishing_hook_get_luck
    KCHK    n_fh_clr, 0

# ================================= conduit =================================
    call    conduit_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cd_cre]
    call    t16k_chk
    mov     rdi, rbx
    call    conduit_get_active
    KCHK    n_cd_a0, 0
    mov     rdi, rbx
    call    conduit_get_targets
    KCHK    n_cd_t0, 0
    mov     rdi, rbx
    call    conduit_get_ticks
    KCHK    n_cd_k0, 0
    mov     rdi, rbx
    mov     esi, 3
    call    conduit_refresh
    KCHK    n_cd_r0, 0
    mov     rdi, rbx
    call    conduit_tick
    KCHK    n_cd_tk0, 0
    mov     rdi, rbx
    xor     esi, esi
    call    conduit_activate
    KCHK    n_cd_ac0, 0
    mov     rdi, rbx
    mov     esi, 65
    call    conduit_activate
    KCHK    n_cd_ac65, 0
    mov     rdi, rbx
    mov     esi, 3
    call    conduit_activate
    KCHK    n_cd_ac3, 1
    mov     rdi, rbx
    call    conduit_get_active
    KCHK    n_cd_a1, 1
    mov     rdi, rbx
    call    conduit_get_targets
    KCHK    n_cd_t3, 3
    mov     rdi, rbx
    call    conduit_get_ticks
    KCHK    n_cd_k0b, 0
    mov     rdi, rbx
    mov     esi, 2
    call    conduit_activate
    KCHK    n_cd_ac2, 0
    mov     rdi, rbx
    xor     esi, esi
    call    conduit_refresh
    KCHK    n_cd_rf0, 0
    mov     rdi, rbx
    mov     esi, 65
    call    conduit_refresh
    KCHK    n_cd_rf65, 0
    mov     rdi, rbx
    mov     esi, 5
    call    conduit_refresh
    KCHK    n_cd_rf5, 1
    mov     rdi, rbx
    call    conduit_get_targets
    KCHK    n_cd_t5, 5
    mov     rdi, rbx
    call    conduit_get_ticks
    KCHK    n_cd_k0c, 0
    mov     dword ptr [rbx + 8], 119
    mov     rdi, rbx
    call    conduit_tick
    KCHK    n_cd_tk1, 1
    mov     rdi, rbx
    call    conduit_get_active
    KCHK    n_cd_ia0, 0
    mov     rdi, rbx
    call    conduit_get_targets
    KCHK    n_cd_it0, 0
    mov     rdi, rbx
    call    conduit_get_ticks
    KCHK    n_cd_ik0, 0
    mov     rdi, rbx
    call    conduit_tick
    KCHK    n_cd_tk2, 0
    mov     rdi, rbx
    mov     esi, 4
    call    conduit_activate
    KCHK    n_cd_ac4, 1
    mov     rdi, rbx
    call    conduit_deactivate
    KCHK    n_cd_de, 1
    mov     rdi, rbx
    call    conduit_get_active
    KCHK    n_cd_ia0b, 0
    mov     rdi, rbx
    call    conduit_get_targets
    KCHK    n_cd_it0b, 0
    mov     rdi, rbx
    call    conduit_get_ticks
    KCHK    n_cd_ik0b, 0
    mov     rdi, rbx
    call    conduit_deactivate
    KCHK    n_cd_de0, 0
    xor     edi, edi
    call    conduit_get_targets
    KCHK    n_cd_gn, -1
    xor     edi, edi
    call    conduit_get_ticks
    KCHK    n_cd_gn, -1
    xor     edi, edi
    call    conduit_get_active
    KCHK    n_cd_an, 0
    xor     edi, edi
    mov     esi, 1
    call    conduit_activate
    KCHK    n_cd_acn, 0
    xor     edi, edi
    mov     esi, 1
    call    conduit_refresh
    KCHK    n_cd_rfn, 0
    xor     edi, edi
    call    conduit_tick
    KCHK    n_cd_tkn, -1
    xor     edi, edi
    call    conduit_deactivate
    KCHK    n_cd_del, 0
    mov     rdi, rbx
    mov     esi, 4
    call    conduit_activate
    mov     dword ptr [rbx + 8], 50
    call    conduit_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    conduit_copy
    KCHK    n_cd_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    conduit_copy
    KCHK    n_cd_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    conduit_equals
    KCHK    n_cd_eq, 1
    mov     rdi, r12
    call    conduit_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    conduit_equals
    KCHK    n_cd_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    conduit_copy
    KCHK    n_cd_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16k_buf]
    mov     edx, 24
    call    conduit_serialize
    KCHK    n_cd_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16k_buf]
    mov     edx, 23
    call    conduit_serialize
    KCHK    n_cd_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16k_buf]
    mov     edx, 24
    call    conduit_serialize
    KCHK    n_cd_ser, 24
    mov     eax, dword ptr [rip + s16k_buf]
    KCHK    n_cd_serm, 0x31444E43
    mov     eax, dword ptr [rip + s16k_buf + 4]
    KCHK    n_cd_sera, 1
    mov     eax, dword ptr [rip + s16k_buf + 8]
    KCHK    n_cd_sert, 4
    mov     eax, dword ptr [rip + s16k_buf + 12]
    KCHK    n_cd_serk, 50
    mov     eax, dword ptr [rip + s16k_buf + 16]
    KCHK    n_cd_serr, 0
    mov     eax, dword ptr [rip + s16k_buf + 20]
    KCHK    n_cd_serr, 0
    call    conduit_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    conduit_copy
    mov     dword ptr [r13 + 0], 2
    mov     rdi, r13
    lea     rsi, [rip + s16k_buf2]
    mov     edx, 24
    call    conduit_serialize
    KCHK    n_cd_serb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    conduit_copy
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    mov     dword ptr [r13 + 8], 0
    mov     rdi, r13
    lea     rsi, [rip + s16k_buf2]
    mov     edx, 24
    call    conduit_serialize
    KCHK    n_cd_serb2, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    conduit_copy
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 0
    mov     dword ptr [r13 + 8], 1
    mov     rdi, r13
    lea     rsi, [rip + s16k_buf2]
    mov     edx, 24
    call    conduit_serialize
    KCHK    n_cd_serb3, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    conduit_copy
    mov     dword ptr [r13 + 4], 0
    mov     rdi, r13
    lea     rsi, [rip + s16k_buf2]
    mov     edx, 24
    call    conduit_serialize
    KCHK    n_cd_serb4, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    conduit_copy
    mov     dword ptr [r13 + 4], 65
    mov     rdi, r13
    lea     rsi, [rip + s16k_buf2]
    mov     edx, 24
    call    conduit_serialize
    KCHK    n_cd_serb5, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    conduit_copy
    mov     dword ptr [r13 + 8], 120
    mov     rdi, r13
    lea     rsi, [rip + s16k_buf2]
    mov     edx, 24
    call    conduit_serialize
    KCHK    n_cd_serb6, 0
    lea     rdi, [rip + s16k_buf]
    mov     esi, 23
    call    conduit_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cd_den]
    call    t16k_chk
    lea     rdi, [rip + s16k_buf2]
    lea     rsi, [rip + s16k_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16k_buf2], 0x31444E44
    lea     rdi, [rip + s16k_buf2]
    mov     esi, 24
    call    conduit_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cd_dem]
    call    t16k_chk
    lea     rdi, [rip + s16k_buf]
    mov     esi, 24
    call    conduit_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cd_de2]
    call    t16k_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    conduit_equals
    KCHK    n_cd_deeq, 1
    lea     rdi, [rip + s16k_buf2]
    lea     rsi, [rip + s16k_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16k_buf2 + 4], 2
    lea     rdi, [rip + s16k_buf2]
    mov     esi, 24
    call    conduit_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cd_deb1]
    call    t16k_chk
    lea     rdi, [rip + s16k_buf2]
    lea     rsi, [rip + s16k_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16k_buf2 + 4], 0
    mov     dword ptr [rip + s16k_buf2 + 8], 1
    mov     dword ptr [rip + s16k_buf2 + 12], 0
    lea     rdi, [rip + s16k_buf2]
    mov     esi, 24
    call    conduit_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cd_deb2]
    call    t16k_chk
    lea     rdi, [rip + s16k_buf2]
    lea     rsi, [rip + s16k_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16k_buf2 + 4], 0
    mov     dword ptr [rip + s16k_buf2 + 8], 0
    mov     dword ptr [rip + s16k_buf2 + 12], 1
    lea     rdi, [rip + s16k_buf2]
    mov     esi, 24
    call    conduit_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cd_deb3]
    call    t16k_chk
    lea     rdi, [rip + s16k_buf2]
    lea     rsi, [rip + s16k_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16k_buf2 + 8], 0
    lea     rdi, [rip + s16k_buf2]
    mov     esi, 24
    call    conduit_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cd_deb4]
    call    t16k_chk
    lea     rdi, [rip + s16k_buf2]
    lea     rsi, [rip + s16k_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16k_buf2 + 8], 65
    lea     rdi, [rip + s16k_buf2]
    mov     esi, 24
    call    conduit_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cd_deb5]
    call    t16k_chk
    lea     rdi, [rip + s16k_buf2]
    lea     rsi, [rip + s16k_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16k_buf2 + 12], 120
    lea     rdi, [rip + s16k_buf2]
    mov     esi, 24
    call    conduit_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cd_deb6]
    call    t16k_chk
    mov     rdi, rbx
    call    conduit_clear
    mov     rdi, rbx
    call    conduit_get_active
    KCHK    n_cd_clr, 0
    mov     rdi, rbx
    call    conduit_get_targets
    KCHK    n_cd_clr, 0
    mov     rdi, rbx
    call    conduit_get_ticks
    KCHK    n_cd_clr, 0

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
