.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 16 batch H selftests: bow, ominous_bottle, wind_charge, vault
# ---------------------------------------------------------------------------

.section .bss
.align 16
s16h_buf:  .skip 64
s16h_buf2: .skip 64

.section .rodata
# bow
n_bw_cre: .asciz "bow.create.nonnull"
n_bw_c0:  .asciz "bow.create.charge0"
n_bw_p0:  .asciz "bow.create.power0"
n_bw_ic0: .asciz "bow.create.is_charged0"
n_bw_t20: .asciz "bow.tick.charge20"
n_bw_p10: .asciz "bow.charge20.power10"
n_bw_ic1: .asciz "bow.charge20.is_charged1"
n_bw_p9:  .asciz "bow.charge19.power9"
n_bw_ic0b:.asciz "bow.charge19.is_charged0"
n_bw_rel: .asciz "bow.release.power9"
n_bw_c0b: .asciz "bow.release.charge0"
n_bw_rst: .asciz "bow.reset.1"
n_bw_rst0:.asciz "bow.reset.charge0"
n_bw_rstn:.asciz "bow.reset.null0"
n_bw_gn:  .asciz "bow.gets.null_m1"
n_bw_tn:  .asciz "bow.tick.null_m1"
n_bw_icn: .asciz "bow.is_charged.null0"
n_bw_cpn: .asciz "bow.copy.null0"
n_bw_cp:  .asciz "bow.copy.1"
n_bw_eq:  .asciz "bow.copy.equals1"
n_bw_eq0: .asciz "bow.mutated.equals0"
n_bw_cp2: .asciz "bow.copy.restore1"
n_bw_sern:.asciz "bow.ser.null0"
n_bw_serc:.asciz "bow.ser.cap15_0"
n_bw_ser: .asciz "bow.ser.len16"
n_bw_serm:.asciz "bow.ser.magic"
n_bw_sercd:.asciz "bow.ser.charge37"
n_bw_serr:.asciz "bow.ser.reserved0"
n_bw_serb:.asciz "bow.ser.charge72001_0"
n_bw_den: .asciz "bow.deser.len15_0"
n_bw_dem: .asciz "bow.deser.bad_magic0"
n_bw_de:  .asciz "bow.deser.ok"
n_bw_deeq:.asciz "bow.deser.equals1"
n_bw_deb: .asciz "bow.deser.charge72001_0"
n_bw_clr: .asciz "bow.clear.resets"

# ominous_bottle
n_ob_cre: .asciz "ominous_bottle.create.nonnull"
n_ob_a0:  .asciz "ominous_bottle.create.amp0"
n_ob_e0:  .asciz "ominous_bottle.create.empty0"
n_ob_sa5: .asciz "ominous_bottle.set_amp.5_0"
n_ob_sa3: .asciz "ominous_bottle.set_amp.3_1"
n_ob_a3:  .asciz "ominous_bottle.get_amp.3"
n_ob_dr:  .asciz "ominous_bottle.drink.3"
n_ob_e1:  .asciz "ominous_bottle.drink.empty1"
n_ob_dr2: .asciz "ominous_bottle.drink.again_m1"
n_ob_sa4: .asciz "ominous_bottle.set_amp.empty4_1"
n_ob_a4:  .asciz "ominous_bottle.get_amp.4"
n_ob_rf:  .asciz "ominous_bottle.refill.2_1"
n_ob_e0b: .asciz "ominous_bottle.refill.empty0"
n_ob_a2:  .asciz "ominous_bottle.refill.amp2"
n_ob_rf5: .asciz "ominous_bottle.refill.5_0"
n_ob_gn:  .asciz "ominous_bottle.get_amp.null_m1"
n_ob_en:  .asciz "ominous_bottle.is_empty.null0"
n_ob_sn:  .asciz "ominous_bottle.set_amp.null0"
n_ob_drn: .asciz "ominous_bottle.drink.null_m1"
n_ob_rfn: .asciz "ominous_bottle.refill.null0"
n_ob_cpn: .asciz "ominous_bottle.copy.null0"
n_ob_cp:  .asciz "ominous_bottle.copy.1"
n_ob_eq:  .asciz "ominous_bottle.copy.equals1"
n_ob_eq0: .asciz "ominous_bottle.mutated.equals0"
n_ob_cp2: .asciz "ominous_bottle.copy.restore1"
n_ob_sern:.asciz "ominous_bottle.ser.null0"
n_ob_serc:.asciz "ominous_bottle.ser.cap15_0"
n_ob_ser: .asciz "ominous_bottle.ser.len16"
n_ob_serm:.asciz "ominous_bottle.ser.magic"
n_ob_sera:.asciz "ominous_bottle.ser.amp2"
n_ob_sere:.asciz "ominous_bottle.ser.empty0"
n_ob_serr:.asciz "ominous_bottle.ser.reserved0"
n_ob_serb1:.asciz "ominous_bottle.ser.empty2_0"
n_ob_serb2:.asciz "ominous_bottle.ser.amp5_0"
n_ob_den: .asciz "ominous_bottle.deser.len15_0"
n_ob_dem: .asciz "ominous_bottle.deser.bad_magic0"
n_ob_de:  .asciz "ominous_bottle.deser.ok"
n_ob_deeq:.asciz "ominous_bottle.deser.equals1"
n_ob_deb1:.asciz "ominous_bottle.deser.empty2_0"
n_ob_deb2:.asciz "ominous_bottle.deser.amp5_0"
n_ob_clr: .asciz "ominous_bottle.clear.resets"

# wind_charge
n_wc_cre: .asciz "wind_charge.create.nonnull"
n_wc_x:   .asciz "wind_charge.get_x.-3"
n_wc_y:   .asciz "wind_charge.get_y.64"
n_wc_z:   .asciz "wind_charge.get_z.-5"
n_wc_a0:  .asciz "wind_charge.create.age0"
n_wc_tk1: .asciz "wind_charge.tick.age1"
n_wc_ex:  .asciz "wind_charge.explode.1"
n_wc_a200:.asciz "wind_charge.explode.age200"
n_wc_exp1:.asciz "wind_charge.explode.expired1"
n_wc_ex0: .asciz "wind_charge.explode.again0"
n_wc_tk0: .asciz "wind_charge.tick.expired0"
n_wc_gn:  .asciz "wind_charge.gets.null_m1"
n_wc_tkn: .asciz "wind_charge.tick.null_m1"
n_wc_exn: .asciz "wind_charge.explode.null0"
n_wc_exp0:.asciz "wind_charge.expired.null0"
n_wc_cpn: .asciz "wind_charge.copy.null0"
n_wc_cp:  .asciz "wind_charge.copy.1"
n_wc_eq:  .asciz "wind_charge.copy.equals1"
n_wc_eq0: .asciz "wind_charge.mutated.equals0"
n_wc_cp2: .asciz "wind_charge.copy.restore1"
n_wc_sern:.asciz "wind_charge.ser.null0"
n_wc_serc:.asciz "wind_charge.ser.cap23_0"
n_wc_ser: .asciz "wind_charge.ser.len24"
n_wc_serm:.asciz "wind_charge.ser.magic"
n_wc_serx:.asciz "wind_charge.ser.x-3"
n_wc_sery:.asciz "wind_charge.ser.y64"
n_wc_serz:.asciz "wind_charge.ser.z-5"
n_wc_sera:.asciz "wind_charge.ser.age7"
n_wc_serr:.asciz "wind_charge.ser.reserved0"
n_wc_serb:.asciz "wind_charge.ser.age201_0"
n_wc_den: .asciz "wind_charge.deser.len23_0"
n_wc_dem: .asciz "wind_charge.deser.bad_magic0"
n_wc_de:  .asciz "wind_charge.deser.ok"
n_wc_deeq:.asciz "wind_charge.deser.equals1"
n_wc_deb: .asciz "wind_charge.deser.age201_0"
n_wc_clr: .asciz "wind_charge.clear.resets"

# vault
n_vt_cre: .asciz "vault.create.nonnull"
n_vt_st0: .asciz "vault.create.state0"
n_vt_om0: .asciz "vault.create.ominous0"
n_vt_pl0: .asciz "vault.create.players0"
n_vt_ac0: .asciz "vault.create.active0"
n_vt_to0: .asciz "vault.create.total0"
n_vt_cd0: .asciz "vault.create.cooldown0"
n_vt_msk: .asciz "vault.create.maskFFFF"
n_vt_sm1: .asciz "vault.set_mask.10000_0"
n_vt_sm2: .asciz "vault.set_mask.F0_1"
n_vt_gm:  .asciz "vault.get_mask.F0"
n_vt_acp0:.asciz "vault.activate.players0_0"
n_vt_acp65:.asciz "vault.activate.players65_0"
n_vt_aco2:.asciz "vault.activate.ominous2_0"
n_vt_ac1: .asciz "vault.activate.4_1_ret1"
n_vt_st1: .asciz "vault.activate.state1"
n_vt_pl4: .asciz "vault.activate.players4"
n_vt_to320:.asciz "vault.activate.total320"
n_vt_ac320:.asciz "vault.activate.active320"
n_vt_om1: .asciz "vault.activate.ominous1"
n_vt_cd0b:.asciz "vault.activate.cooldown0"
n_vt_mf0: .asciz "vault.activate.maskF0"
n_vt_ac2: .asciz "vault.activate.again_0"
n_vt_tk0: .asciz "vault.tick.active_0"
n_vt_ac319:.asciz "vault.tick.active319"
n_vt_fe0: .asciz "vault.finish_eject.early_0"
n_vt_tk1: .asciz "vault.tick.active_to_eject_1"
n_vt_st2: .asciz "vault.get_state.2"
n_vt_ac0b:.asciz "vault.eject.active0"
n_vt_tk2: .asciz "vault.tick.eject_0"
n_vt_cl4: .asciz "vault.claim.slot4_1"
n_vt_mfE0:.asciz "vault.claim.maskE0"
n_vt_cl42:.asciz "vault.claim.slot4_again_0"
n_vt_cl15:.asciz "vault.claim.slot15_0"
n_vt_cl16:.asciz "vault.claim.slot16_0"
n_vt_fe1: .asciz "vault.finish_eject.1"
n_vt_st3: .asciz "vault.finish_eject.state3"
n_vt_cd300:.asciz "vault.finish_eject.cooldown300"
n_vt_fe2: .asciz "vault.finish_eject.again_0"
n_vt_tk3: .asciz "vault.tick.cooldown_0"
n_vt_cd299:.asciz "vault.tick.cooldown299"
n_vt_tk4: .asciz "vault.tick.cooldown_to_idle_1"
n_vt_st0b:.asciz "vault.tick.idle.state0"
n_vt_pl0b:.asciz "vault.tick.idle.players0"
n_vt_to0b:.asciz "vault.tick.idle.total0"
n_vt_om0b:.asciz "vault.tick.idle.ominous0"
n_vt_cd0c:.asciz "vault.tick.idle.cooldown0"
n_vt_mfE0b:.asciz "vault.tick.idle.maskE0"
n_vt_tk5: .asciz "vault.tick.idle_0"
n_vt_rst: .asciz "vault.reset.1"
n_vt_rstm:.asciz "vault.reset.maskFFFF"
n_vt_resn:.asciz "vault.reset.null0"
n_vt_gn:  .asciz "vault.gets.null_m1"
n_vt_gn2: .asciz "vault.gets.null_m1_b"
n_vt_acn: .asciz "vault.activate.null0"
n_vt_tkn: .asciz "vault.tick.null_m1"
n_vt_fen: .asciz "vault.finish_eject.null0"
n_vt_cln: .asciz "vault.claim.null0"
n_vt_smn: .asciz "vault.set_mask.null0"
n_vt_cpn: .asciz "vault.copy.null0"
n_vt_cp:  .asciz "vault.copy.1"
n_vt_eq:  .asciz "vault.copy.equals1"
n_vt_eq0: .asciz "vault.mutated.equals0"
n_vt_cp2: .asciz "vault.copy.restore1"
n_vt_sern:.asciz "vault.ser.null0"
n_vt_serc:.asciz "vault.ser.cap39_0"
n_vt_ser: .asciz "vault.ser.len40"
n_vt_serm:.asciz "vault.ser.magic"
n_vt_serst:.asciz "vault.ser.state1"
n_vt_serom:.asciz "vault.ser.ominous0"
n_vt_serpl:.asciz "vault.ser.players2"
n_vt_serac:.asciz "vault.ser.active160"
n_vt_serto:.asciz "vault.ser.total160"
n_vt_sercd:.asciz "vault.ser.cooldown0"
n_vt_sermk:.asciz "vault.ser.mask1234"
n_vt_serr:.asciz "vault.ser.reserved0"
n_vt_serb1:.asciz "vault.ser.state4_0"
n_vt_serb2:.asciz "vault.ser.state0_players1_0"
n_vt_serb3:.asciz "vault.ser.state1_active0_0"
n_vt_serb4:.asciz "vault.ser.state1_total161_0"
n_vt_serb5:.asciz "vault.ser.state1_ominous2_0"
n_vt_serb6:.asciz "vault.ser.state2_cooldown1_0"
n_vt_serb7:.asciz "vault.ser.state3_cooldown0_0"
n_vt_serb8:.asciz "vault.ser.state3_active1_0"
n_vt_den: .asciz "vault.deser.len39_0"
n_vt_dem: .asciz "vault.deser.bad_magic0"
n_vt_de:  .asciz "vault.deser.ok"
n_vt_deeq:.asciz "vault.deser.equals1"
n_vt_deb1:.asciz "vault.deser.state4_0"
n_vt_deb2:.asciz "vault.deser.state0_players1_0"
n_vt_deb3:.asciz "vault.deser.state1_active0_0"
n_vt_deb4:.asciz "vault.deser.state1_total161_0"
n_vt_deb5:.asciz "vault.deser.state1_ominous2_0"
n_vt_deb6:.asciz "vault.deser.state2_cooldown1_0"
n_vt_deb7:.asciz "vault.deser.state3_cooldown0_0"
n_vt_deb8:.asciz "vault.deser.state3_active1_0"
n_vt_clr: .asciz "vault.clear.resets"

.section .text

.type t16h_chk, @function
t16h_chk:
    jmp     rt_check_eq

.global selftest16h_main
.type selftest16h_main, @function
selftest16h_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# =================================== bow ===================================
    call    bow_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bw_cre]
    call    t16h_chk
    mov     rdi, rbx
    call    bow_get_charge
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bw_c0]
    call    t16h_chk
    mov     rdi, rbx
    call    bow_get_power
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bw_p0]
    call    t16h_chk
    mov     rdi, rbx
    call    bow_is_charged
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bw_ic0]
    call    t16h_chk
    xor     r12d, r12d
.Lbw_loop:
    mov     rdi, rbx
    call    bow_tick_charge
    inc     r12d
    cmp     r12d, 20
    jl      .Lbw_loop
    mov     rdi, rbx
    call    bow_get_charge
    mov     edi, eax
    mov     esi, 20
    lea     rdx, [rip + n_bw_t20]
    call    t16h_chk
    mov     rdi, rbx
    call    bow_get_power
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + n_bw_p10]
    call    t16h_chk
    mov     rdi, rbx
    call    bow_is_charged
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bw_ic1]
    call    t16h_chk
    mov     dword ptr [rbx + 0], 19
    mov     rdi, rbx
    call    bow_get_power
    mov     edi, eax
    mov     esi, 9
    lea     rdx, [rip + n_bw_p9]
    call    t16h_chk
    mov     rdi, rbx
    call    bow_is_charged
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bw_ic0b]
    call    t16h_chk
    mov     rdi, rbx
    call    bow_release
    mov     edi, eax
    mov     esi, 9
    lea     rdx, [rip + n_bw_rel]
    call    t16h_chk
    mov     rdi, rbx
    call    bow_get_charge
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bw_c0b]
    call    t16h_chk
    mov     dword ptr [rbx + 0], 5
    mov     rdi, rbx
    call    bow_reset
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bw_rst]
    call    t16h_chk
    mov     rdi, rbx
    call    bow_get_charge
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bw_rst0]
    call    t16h_chk
    xor     edi, edi
    call    bow_reset
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bw_rstn]
    call    t16h_chk
    xor     edi, edi
    call    bow_get_charge
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_bw_gn]
    call    t16h_chk
    xor     edi, edi
    call    bow_tick_charge
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_bw_tn]
    call    t16h_chk
    xor     edi, edi
    call    bow_get_power
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_bw_gn]
    call    t16h_chk
    xor     edi, edi
    call    bow_is_charged
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bw_icn]
    call    t16h_chk
    xor     edi, edi
    call    bow_release
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_bw_gn]
    call    t16h_chk
    mov     dword ptr [rbx + 0], 37
    call    bow_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    bow_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bw_cpn]
    call    t16h_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    bow_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bw_cp]
    call    t16h_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    bow_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bw_eq]
    call    t16h_chk
    mov     rdi, r12
    call    bow_tick_charge
    mov     rdi, r12
    mov     rsi, rbx
    call    bow_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bw_eq0]
    call    t16h_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    bow_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bw_cp2]
    call    t16h_chk
    xor     edi, edi
    lea     rsi, [rip + s16h_buf]
    mov     edx, 16
    call    bow_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bw_sern]
    call    t16h_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16h_buf]
    mov     edx, 15
    call    bow_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bw_serc]
    call    t16h_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16h_buf]
    mov     edx, 16
    call    bow_serialize
    mov     edi, eax
    mov     esi, 16
    lea     rdx, [rip + n_bw_ser]
    call    t16h_chk
    mov     edi, dword ptr [rip + s16h_buf]
    mov     esi, 0x31574F42
    lea     rdx, [rip + n_bw_serm]
    call    t16h_chk
    mov     edi, dword ptr [rip + s16h_buf + 4]
    mov     esi, 37
    lea     rdx, [rip + n_bw_sercd]
    call    t16h_chk
    mov     edi, dword ptr [rip + s16h_buf + 8]
    xor     esi, esi
    lea     rdx, [rip + n_bw_serr]
    call    t16h_chk
    mov     edi, dword ptr [rip + s16h_buf + 12]
    xor     esi, esi
    lea     rdx, [rip + n_bw_serr]
    call    t16h_chk
    mov     dword ptr [rbx + 0], 72001
    mov     rdi, rbx
    lea     rsi, [rip + s16h_buf2]
    mov     edx, 16
    call    bow_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bw_serb]
    call    t16h_chk
    mov     dword ptr [rbx + 0], 37
    lea     rdi, [rip + s16h_buf]
    mov     esi, 15
    call    bow_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bw_den]
    call    t16h_chk
    lea     rdi, [rip + s16h_buf2]
    lea     rsi, [rip + s16h_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16h_buf2], 0x31574F43
    lea     rdi, [rip + s16h_buf2]
    mov     esi, 16
    call    bow_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bw_dem]
    call    t16h_chk
    lea     rdi, [rip + s16h_buf]
    mov     esi, 16
    call    bow_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bw_de]
    call    t16h_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    bow_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bw_deeq]
    call    t16h_chk
    lea     rdi, [rip + s16h_buf2]
    lea     rsi, [rip + s16h_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16h_buf2 + 4], 72001
    lea     rdi, [rip + s16h_buf2]
    mov     esi, 16
    call    bow_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bw_deb]
    call    t16h_chk
    mov     rdi, rbx
    call    bow_clear
    mov     rdi, rbx
    call    bow_get_charge
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bw_clr]
    call    t16h_chk

# ============================== ominous_bottle =============================
    call    ominous_bottle_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ob_cre]
    call    t16h_chk
    mov     rdi, rbx
    call    ominous_bottle_get_amplifier
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ob_a0]
    call    t16h_chk
    mov     rdi, rbx
    call    ominous_bottle_is_empty
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ob_e0]
    call    t16h_chk
    mov     rdi, rbx
    mov     esi, 5
    call    ominous_bottle_set_amplifier
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ob_sa5]
    call    t16h_chk
    mov     rdi, rbx
    mov     esi, 3
    call    ominous_bottle_set_amplifier
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ob_sa3]
    call    t16h_chk
    mov     rdi, rbx
    call    ominous_bottle_get_amplifier
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_ob_a3]
    call    t16h_chk
    mov     rdi, rbx
    call    ominous_bottle_drink
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_ob_dr]
    call    t16h_chk
    mov     rdi, rbx
    call    ominous_bottle_is_empty
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ob_e1]
    call    t16h_chk
    mov     rdi, rbx
    call    ominous_bottle_drink
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ob_dr2]
    call    t16h_chk
    mov     rdi, rbx
    mov     esi, 4
    call    ominous_bottle_set_amplifier
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ob_sa4]
    call    t16h_chk
    mov     rdi, rbx
    call    ominous_bottle_get_amplifier
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_ob_a4]
    call    t16h_chk
    mov     rdi, rbx
    mov     esi, 2
    call    ominous_bottle_refill
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ob_rf]
    call    t16h_chk
    mov     rdi, rbx
    call    ominous_bottle_is_empty
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ob_e0b]
    call    t16h_chk
    mov     rdi, rbx
    call    ominous_bottle_get_amplifier
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_ob_a2]
    call    t16h_chk
    mov     rdi, rbx
    mov     esi, 5
    call    ominous_bottle_refill
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ob_rf5]
    call    t16h_chk
    xor     edi, edi
    call    ominous_bottle_get_amplifier
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ob_gn]
    call    t16h_chk
    xor     edi, edi
    call    ominous_bottle_is_empty
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ob_en]
    call    t16h_chk
    xor     edi, edi
    mov     esi, 1
    call    ominous_bottle_set_amplifier
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ob_sn]
    call    t16h_chk
    xor     edi, edi
    call    ominous_bottle_drink
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ob_drn]
    call    t16h_chk
    xor     edi, edi
    mov     esi, 1
    call    ominous_bottle_refill
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ob_rfn]
    call    t16h_chk
    call    ominous_bottle_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    ominous_bottle_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ob_cpn]
    call    t16h_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    ominous_bottle_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ob_cp]
    call    t16h_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    ominous_bottle_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ob_eq]
    call    t16h_chk
    mov     rdi, r12
    call    ominous_bottle_drink
    mov     rdi, r12
    mov     rsi, rbx
    call    ominous_bottle_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ob_eq0]
    call    t16h_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    ominous_bottle_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ob_cp2]
    call    t16h_chk
    xor     edi, edi
    lea     rsi, [rip + s16h_buf]
    mov     edx, 16
    call    ominous_bottle_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ob_sern]
    call    t16h_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16h_buf]
    mov     edx, 15
    call    ominous_bottle_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ob_serc]
    call    t16h_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16h_buf]
    mov     edx, 16
    call    ominous_bottle_serialize
    mov     edi, eax
    mov     esi, 16
    lea     rdx, [rip + n_ob_ser]
    call    t16h_chk
    mov     edi, dword ptr [rip + s16h_buf]
    mov     esi, 0x31424D4F
    lea     rdx, [rip + n_ob_serm]
    call    t16h_chk
    mov     edi, dword ptr [rip + s16h_buf + 4]
    mov     esi, 2
    lea     rdx, [rip + n_ob_sera]
    call    t16h_chk
    mov     edi, dword ptr [rip + s16h_buf + 8]
    xor     esi, esi
    lea     rdx, [rip + n_ob_sere]
    call    t16h_chk
    mov     edi, dword ptr [rip + s16h_buf + 12]
    xor     esi, esi
    lea     rdx, [rip + n_ob_serr]
    call    t16h_chk
    call    ominous_bottle_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    ominous_bottle_copy
    mov     dword ptr [r13 + 4], 2
    mov     rdi, r13
    lea     rsi, [rip + s16h_buf2]
    mov     edx, 16
    call    ominous_bottle_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ob_serb1]
    call    t16h_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    ominous_bottle_copy
    mov     dword ptr [r13 + 0], 5
    mov     rdi, r13
    lea     rsi, [rip + s16h_buf2]
    mov     edx, 16
    call    ominous_bottle_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ob_serb2]
    call    t16h_chk
    lea     rdi, [rip + s16h_buf]
    mov     esi, 15
    call    ominous_bottle_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ob_den]
    call    t16h_chk
    lea     rdi, [rip + s16h_buf2]
    lea     rsi, [rip + s16h_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16h_buf2], 0x31424D50
    lea     rdi, [rip + s16h_buf2]
    mov     esi, 16
    call    ominous_bottle_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ob_dem]
    call    t16h_chk
    lea     rdi, [rip + s16h_buf]
    mov     esi, 16
    call    ominous_bottle_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ob_de]
    call    t16h_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    ominous_bottle_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ob_deeq]
    call    t16h_chk
    lea     rdi, [rip + s16h_buf2]
    lea     rsi, [rip + s16h_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16h_buf2 + 8], 2
    lea     rdi, [rip + s16h_buf2]
    mov     esi, 16
    call    ominous_bottle_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ob_deb1]
    call    t16h_chk
    lea     rdi, [rip + s16h_buf2]
    lea     rsi, [rip + s16h_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16h_buf2 + 4], 5
    lea     rdi, [rip + s16h_buf2]
    mov     esi, 16
    call    ominous_bottle_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ob_deb2]
    call    t16h_chk
    mov     rdi, rbx
    call    ominous_bottle_clear
    mov     rdi, rbx
    call    ominous_bottle_get_amplifier
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ob_clr]
    call    t16h_chk
    mov     rdi, rbx
    call    ominous_bottle_is_empty
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ob_clr]
    call    t16h_chk

# =============================== wind_charge ===============================
    mov     edi, -3
    mov     esi, 64
    mov     edx, -5
    call    wind_charge_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_wc_cre]
    call    t16h_chk
    mov     rdi, rbx
    call    wind_charge_get_x
    mov     edi, eax
    mov     esi, -3
    lea     rdx, [rip + n_wc_x]
    call    t16h_chk
    mov     rdi, rbx
    call    wind_charge_get_y
    mov     edi, eax
    mov     esi, 64
    lea     rdx, [rip + n_wc_y]
    call    t16h_chk
    mov     rdi, rbx
    call    wind_charge_get_z
    mov     edi, eax
    mov     esi, -5
    lea     rdx, [rip + n_wc_z]
    call    t16h_chk
    mov     rdi, rbx
    call    wind_charge_get_age
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wc_a0]
    call    t16h_chk
    mov     rdi, rbx
    call    wind_charge_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_wc_tk1]
    call    t16h_chk
    mov     rdi, rbx
    call    wind_charge_explode
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_wc_ex]
    call    t16h_chk
    mov     rdi, rbx
    call    wind_charge_get_age
    mov     edi, eax
    mov     esi, 200
    lea     rdx, [rip + n_wc_a200]
    call    t16h_chk
    mov     rdi, rbx
    call    wind_charge_is_expired
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_wc_exp1]
    call    t16h_chk
    mov     rdi, rbx
    call    wind_charge_explode
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wc_ex0]
    call    t16h_chk
    mov     rdi, rbx
    call    wind_charge_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wc_tk0]
    call    t16h_chk
    xor     edi, edi
    call    wind_charge_get_x
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_wc_gn]
    call    t16h_chk
    xor     edi, edi
    call    wind_charge_get_y
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_wc_gn]
    call    t16h_chk
    xor     edi, edi
    call    wind_charge_get_z
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_wc_gn]
    call    t16h_chk
    xor     edi, edi
    call    wind_charge_get_age
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_wc_gn]
    call    t16h_chk
    xor     edi, edi
    call    wind_charge_tick
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_wc_tkn]
    call    t16h_chk
    xor     edi, edi
    call    wind_charge_explode
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wc_exn]
    call    t16h_chk
    xor     edi, edi
    call    wind_charge_is_expired
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wc_exp0]
    call    t16h_chk
    mov     dword ptr [rbx + 12], 7
    mov     edi, -3
    mov     esi, 64
    mov     edx, -5
    call    wind_charge_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    wind_charge_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wc_cpn]
    call    t16h_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    wind_charge_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_wc_cp]
    call    t16h_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    wind_charge_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_wc_eq]
    call    t16h_chk
    mov     rdi, r12
    call    wind_charge_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    wind_charge_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wc_eq0]
    call    t16h_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    wind_charge_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_wc_cp2]
    call    t16h_chk
    xor     edi, edi
    lea     rsi, [rip + s16h_buf]
    mov     edx, 24
    call    wind_charge_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wc_sern]
    call    t16h_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16h_buf]
    mov     edx, 23
    call    wind_charge_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wc_serc]
    call    t16h_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16h_buf]
    mov     edx, 24
    call    wind_charge_serialize
    mov     edi, eax
    mov     esi, 24
    lea     rdx, [rip + n_wc_ser]
    call    t16h_chk
    mov     edi, dword ptr [rip + s16h_buf]
    mov     esi, 0x31484357
    lea     rdx, [rip + n_wc_serm]
    call    t16h_chk
    mov     edi, dword ptr [rip + s16h_buf + 4]
    mov     esi, -3
    lea     rdx, [rip + n_wc_serx]
    call    t16h_chk
    mov     edi, dword ptr [rip + s16h_buf + 8]
    mov     esi, 64
    lea     rdx, [rip + n_wc_sery]
    call    t16h_chk
    mov     edi, dword ptr [rip + s16h_buf + 12]
    mov     esi, -5
    lea     rdx, [rip + n_wc_serz]
    call    t16h_chk
    mov     edi, dword ptr [rip + s16h_buf + 16]
    mov     esi, 7
    lea     rdx, [rip + n_wc_sera]
    call    t16h_chk
    mov     edi, dword ptr [rip + s16h_buf + 20]
    xor     esi, esi
    lea     rdx, [rip + n_wc_serr]
    call    t16h_chk
    mov     dword ptr [rbx + 12], 201
    mov     rdi, rbx
    lea     rsi, [rip + s16h_buf2]
    mov     edx, 24
    call    wind_charge_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wc_serb]
    call    t16h_chk
    mov     dword ptr [rbx + 12], 7
    lea     rdi, [rip + s16h_buf]
    mov     esi, 23
    call    wind_charge_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_wc_den]
    call    t16h_chk
    lea     rdi, [rip + s16h_buf2]
    lea     rsi, [rip + s16h_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16h_buf2], 0x31484358
    lea     rdi, [rip + s16h_buf2]
    mov     esi, 24
    call    wind_charge_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_wc_dem]
    call    t16h_chk
    lea     rdi, [rip + s16h_buf]
    mov     esi, 24
    call    wind_charge_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_wc_de]
    call    t16h_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    wind_charge_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_wc_deeq]
    call    t16h_chk
    lea     rdi, [rip + s16h_buf2]
    lea     rsi, [rip + s16h_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16h_buf2 + 16], 201
    lea     rdi, [rip + s16h_buf2]
    mov     esi, 24
    call    wind_charge_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_wc_deb]
    call    t16h_chk
    mov     rdi, rbx
    call    wind_charge_clear
    mov     rdi, rbx
    call    wind_charge_get_x
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wc_clr]
    call    t16h_chk
    mov     rdi, rbx
    call    wind_charge_get_age
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wc_clr]
    call    t16h_chk

# ================================== vault ==================================
    call    vault_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_vt_cre]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_state
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_st0]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_ominous
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_om0]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_players
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_pl0]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_active_ticks
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_ac0]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_total_ticks
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_to0]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_cooldown
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_cd0]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_reward_mask
    mov     edi, eax
    mov     esi, 0xFFFF
    lea     rdx, [rip + n_vt_msk]
    call    t16h_chk
    mov     rdi, rbx
    mov     esi, 0x10000
    call    vault_set_reward_mask
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_sm1]
    call    t16h_chk
    mov     rdi, rbx
    mov     esi, 0xF0
    call    vault_set_reward_mask
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_vt_sm2]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_reward_mask
    mov     edi, eax
    mov     esi, 0xF0
    lea     rdx, [rip + n_vt_gm]
    call    t16h_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 1
    call    vault_activate
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_acp0]
    call    t16h_chk
    mov     rdi, rbx
    mov     esi, 65
    mov     edx, 1
    call    vault_activate
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_acp65]
    call    t16h_chk
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 2
    call    vault_activate
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_aco2]
    call    t16h_chk
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 1
    call    vault_activate
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_vt_ac1]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_state
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_vt_st1]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_players
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_vt_pl4]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_total_ticks
    mov     edi, eax
    mov     esi, 320
    lea     rdx, [rip + n_vt_to320]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_active_ticks
    mov     edi, eax
    mov     esi, 320
    lea     rdx, [rip + n_vt_ac320]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_ominous
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_vt_om1]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_cooldown
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_cd0b]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_reward_mask
    mov     edi, eax
    mov     esi, 0xF0
    lea     rdx, [rip + n_vt_mf0]
    call    t16h_chk
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 0
    call    vault_activate
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_ac2]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_tk0]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_active_ticks
    mov     edi, eax
    mov     esi, 319
    lea     rdx, [rip + n_vt_ac319]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_finish_eject
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_fe0]
    call    t16h_chk
    mov     dword ptr [rbx + 12], 1
    mov     rdi, rbx
    call    vault_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_vt_tk1]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_state
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_vt_st2]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_active_ticks
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_ac0b]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_tk2]
    call    t16h_chk
    mov     rdi, rbx
    mov     esi, 4
    call    vault_claim_reward
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_vt_cl4]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_reward_mask
    mov     edi, eax
    mov     esi, 0xE0
    lea     rdx, [rip + n_vt_mfE0]
    call    t16h_chk
    mov     rdi, rbx
    mov     esi, 4
    call    vault_claim_reward
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_cl42]
    call    t16h_chk
    mov     rdi, rbx
    mov     esi, 15
    call    vault_claim_reward
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_cl15]
    call    t16h_chk
    mov     rdi, rbx
    mov     esi, 16
    call    vault_claim_reward
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_cl16]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_finish_eject
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_vt_fe1]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_state
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_vt_st3]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_cooldown
    mov     edi, eax
    mov     esi, 300
    lea     rdx, [rip + n_vt_cd300]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_finish_eject
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_fe2]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_tk3]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_cooldown
    mov     edi, eax
    mov     esi, 299
    lea     rdx, [rip + n_vt_cd299]
    call    t16h_chk
    mov     dword ptr [rbx + 20], 1
    mov     rdi, rbx
    call    vault_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_vt_tk4]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_state
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_st0b]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_players
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_pl0b]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_total_ticks
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_to0b]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_ominous
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_om0b]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_cooldown
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_cd0c]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_reward_mask
    mov     edi, eax
    mov     esi, 0xE0
    lea     rdx, [rip + n_vt_mfE0b]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_tk5]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_reset
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_vt_rst]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_reward_mask
    mov     edi, eax
    mov     esi, 0xFFFF
    lea     rdx, [rip + n_vt_rstm]
    call    t16h_chk
    xor     edi, edi
    call    vault_reset
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_resn]
    call    t16h_chk
    xor     edi, edi
    call    vault_get_state
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_vt_gn]
    call    t16h_chk
    xor     edi, edi
    call    vault_get_ominous
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_vt_gn]
    call    t16h_chk
    xor     edi, edi
    call    vault_get_players
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_vt_gn]
    call    t16h_chk
    xor     edi, edi
    call    vault_get_active_ticks
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_vt_gn]
    call    t16h_chk
    xor     edi, edi
    call    vault_get_total_ticks
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_vt_gn]
    call    t16h_chk
    xor     edi, edi
    call    vault_get_cooldown
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_vt_gn]
    call    t16h_chk
    xor     edi, edi
    call    vault_get_reward_mask
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_vt_gn2]
    call    t16h_chk
    xor     edi, edi
    mov     esi, 1
    mov     edx, 0
    call    vault_activate
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_acn]
    call    t16h_chk
    xor     edi, edi
    call    vault_tick
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_vt_tkn]
    call    t16h_chk
    xor     edi, edi
    call    vault_finish_eject
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_fen]
    call    t16h_chk
    xor     edi, edi
    xor     esi, esi
    call    vault_claim_reward
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_cln]
    call    t16h_chk
    xor     edi, edi
    mov     esi, 1
    call    vault_set_reward_mask
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_smn]
    call    t16h_chk
    # canonical state1: players2 total160 active160 om0 cooldown0 mask0x1234
    mov     rdi, rbx
    mov     esi, 0x1234
    call    vault_set_reward_mask
    mov     rdi, rbx
    mov     esi, 2
    xor     edx, edx
    call    vault_activate
    call    vault_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    vault_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_cpn]
    call    t16h_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    vault_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_vt_cp]
    call    t16h_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    vault_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_vt_eq]
    call    t16h_chk
    mov     rdi, r12
    call    vault_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    vault_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_eq0]
    call    t16h_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    vault_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_vt_cp2]
    call    t16h_chk
    xor     edi, edi
    lea     rsi, [rip + s16h_buf]
    mov     edx, 40
    call    vault_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_sern]
    call    t16h_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16h_buf]
    mov     edx, 39
    call    vault_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_serc]
    call    t16h_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16h_buf]
    mov     edx, 40
    call    vault_serialize
    mov     edi, eax
    mov     esi, 40
    lea     rdx, [rip + n_vt_ser]
    call    t16h_chk
    mov     edi, dword ptr [rip + s16h_buf + 0]
    mov     esi, 0x31544C56
    lea     rdx, [rip + n_vt_serm]
    call    t16h_chk
    mov     edi, dword ptr [rip + s16h_buf + 4]
    mov     esi, 1
    lea     rdx, [rip + n_vt_serst]
    call    t16h_chk
    mov     edi, dword ptr [rip + s16h_buf + 8]
    xor     esi, esi
    lea     rdx, [rip + n_vt_serom]
    call    t16h_chk
    mov     edi, dword ptr [rip + s16h_buf + 12]
    mov     esi, 2
    lea     rdx, [rip + n_vt_serpl]
    call    t16h_chk
    mov     edi, dword ptr [rip + s16h_buf + 16]
    mov     esi, 160
    lea     rdx, [rip + n_vt_serac]
    call    t16h_chk
    mov     edi, dword ptr [rip + s16h_buf + 20]
    mov     esi, 160
    lea     rdx, [rip + n_vt_serto]
    call    t16h_chk
    mov     edi, dword ptr [rip + s16h_buf + 24]
    xor     esi, esi
    lea     rdx, [rip + n_vt_sercd]
    call    t16h_chk
    mov     edi, dword ptr [rip + s16h_buf + 28]
    mov     esi, 0x1234
    lea     rdx, [rip + n_vt_sermk]
    call    t16h_chk
    mov     edi, dword ptr [rip + s16h_buf + 32]
    xor     esi, esi
    lea     rdx, [rip + n_vt_serr]
    call    t16h_chk
    mov     edi, dword ptr [rip + s16h_buf + 36]
    xor     esi, esi
    lea     rdx, [rip + n_vt_serr]
    call    t16h_chk
    # invalid serialize via r13
    call    vault_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    vault_copy
    mov     dword ptr [r13 + 0], 4
    mov     rdi, r13
    lea     rsi, [rip + s16h_buf2]
    mov     edx, 40
    call    vault_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_serb1]
    call    t16h_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    vault_copy
    mov     dword ptr [r13 + 0], 0
    mov     rdi, r13
    lea     rsi, [rip + s16h_buf2]
    mov     edx, 40
    call    vault_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_serb2]
    call    t16h_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    vault_copy
    mov     dword ptr [r13 + 12], 0
    mov     rdi, r13
    lea     rsi, [rip + s16h_buf2]
    mov     edx, 40
    call    vault_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_serb3]
    call    t16h_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    vault_copy
    mov     dword ptr [r13 + 12], 159
    mov     dword ptr [r13 + 16], 161
    mov     rdi, r13
    lea     rsi, [rip + s16h_buf2]
    mov     edx, 40
    call    vault_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_serb4]
    call    t16h_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    vault_copy
    mov     dword ptr [r13 + 4], 2
    mov     rdi, r13
    lea     rsi, [rip + s16h_buf2]
    mov     edx, 40
    call    vault_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_serb5]
    call    t16h_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    vault_copy
    mov     dword ptr [r13 + 0], 2
    mov     dword ptr [r13 + 12], 0
    mov     dword ptr [r13 + 20], 1
    mov     rdi, r13
    lea     rsi, [rip + s16h_buf2]
    mov     edx, 40
    call    vault_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_serb6]
    call    t16h_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    vault_copy
    mov     dword ptr [r13 + 0], 3
    mov     dword ptr [r13 + 12], 0
    mov     dword ptr [r13 + 20], 0
    mov     rdi, r13
    lea     rsi, [rip + s16h_buf2]
    mov     edx, 40
    call    vault_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_serb7]
    call    t16h_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    vault_copy
    mov     dword ptr [r13 + 0], 3
    mov     dword ptr [r13 + 12], 1
    mov     dword ptr [r13 + 20], 10
    mov     rdi, r13
    lea     rsi, [rip + s16h_buf2]
    mov     edx, 40
    call    vault_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_serb8]
    call    t16h_chk
    # deserialize
    lea     rdi, [rip + s16h_buf]
    mov     esi, 39
    call    vault_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_vt_den]
    call    t16h_chk
    lea     rdi, [rip + s16h_buf2]
    lea     rsi, [rip + s16h_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     dword ptr [rip + s16h_buf2], 0x31544C57
    lea     rdi, [rip + s16h_buf2]
    mov     esi, 40
    call    vault_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_vt_dem]
    call    t16h_chk
    lea     rdi, [rip + s16h_buf]
    mov     esi, 40
    call    vault_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_vt_de]
    call    t16h_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    vault_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_vt_deeq]
    call    t16h_chk
    # invalid deserialize cases
    lea     rdi, [rip + s16h_buf2]
    lea     rsi, [rip + s16h_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     dword ptr [rip + s16h_buf2 + 4], 4
    lea     rdi, [rip + s16h_buf2]
    mov     esi, 40
    call    vault_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_vt_deb1]
    call    t16h_chk
    lea     rdi, [rip + s16h_buf2]
    lea     rsi, [rip + s16h_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     dword ptr [rip + s16h_buf2 + 4], 0
    lea     rdi, [rip + s16h_buf2]
    mov     esi, 40
    call    vault_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_vt_deb2]
    call    t16h_chk
    lea     rdi, [rip + s16h_buf2]
    lea     rsi, [rip + s16h_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     dword ptr [rip + s16h_buf2 + 16], 0
    lea     rdi, [rip + s16h_buf2]
    mov     esi, 40
    call    vault_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_vt_deb3]
    call    t16h_chk
    lea     rdi, [rip + s16h_buf2]
    lea     rsi, [rip + s16h_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     dword ptr [rip + s16h_buf2 + 16], 159
    mov     dword ptr [rip + s16h_buf2 + 20], 161
    lea     rdi, [rip + s16h_buf2]
    mov     esi, 40
    call    vault_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_vt_deb4]
    call    t16h_chk
    lea     rdi, [rip + s16h_buf2]
    lea     rsi, [rip + s16h_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     dword ptr [rip + s16h_buf2 + 8], 2
    lea     rdi, [rip + s16h_buf2]
    mov     esi, 40
    call    vault_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_vt_deb5]
    call    t16h_chk
    lea     rdi, [rip + s16h_buf2]
    lea     rsi, [rip + s16h_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     dword ptr [rip + s16h_buf2 + 4], 2
    mov     dword ptr [rip + s16h_buf2 + 16], 0
    mov     dword ptr [rip + s16h_buf2 + 24], 1
    lea     rdi, [rip + s16h_buf2]
    mov     esi, 40
    call    vault_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_vt_deb6]
    call    t16h_chk
    lea     rdi, [rip + s16h_buf2]
    lea     rsi, [rip + s16h_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     dword ptr [rip + s16h_buf2 + 4], 3
    mov     dword ptr [rip + s16h_buf2 + 16], 0
    mov     dword ptr [rip + s16h_buf2 + 24], 0
    lea     rdi, [rip + s16h_buf2]
    mov     esi, 40
    call    vault_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_vt_deb7]
    call    t16h_chk
    lea     rdi, [rip + s16h_buf2]
    lea     rsi, [rip + s16h_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     dword ptr [rip + s16h_buf2 + 4], 3
    mov     dword ptr [rip + s16h_buf2 + 16], 1
    mov     dword ptr [rip + s16h_buf2 + 24], 10
    lea     rdi, [rip + s16h_buf2]
    mov     esi, 40
    call    vault_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_vt_deb8]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_clear
    mov     rdi, rbx
    call    vault_get_state
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_clr]
    call    t16h_chk
    mov     rdi, rbx
    call    vault_get_reward_mask
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vt_clr]
    call    t16h_chk

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
