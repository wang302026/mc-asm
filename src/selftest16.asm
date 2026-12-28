.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 16 batch A selftests: hopper, campfire, candle, respawn_anchor
# ---------------------------------------------------------------------------

.section .bss
.align 16
s16_buf:  .skip 128
s16_buf2: .skip 128
s16_buf3: .skip 128

.section .rodata
# hopper names
n_ha_cre: .asciz "hopper.create.nonnull"
n_ha_en:  .asciz "hopper.create.enabled1"
n_ha_add: .asciz "hopper.add.cap64"
n_ha_cnt: .asciz "hopper.add.count64"
n_ha_it:  .asciz "hopper.add.item10"
n_ha_diff:.asciz "hopper.add.diffitem0"
n_ha_full:.asciz "hopper.add.full0"
n_ha_rm:  .asciz "hopper.remove.10"
n_ha_cnt54:.asciz "hopper.remove.count54"
n_ha_add20:.asciz "hopper.add.accept10"
n_ha_cnt64:.asciz "hopper.add.count64b"
n_ha_rmall:.asciz "hopper.remove.all64"
n_ha_empty:.asciz "hopper.remove.item0"
n_ha_cnt0:.asciz "hopper.remove.count0"
n_ha_badsl:.asciz "hopper.add.badslot0"
n_ha_add3: .asciz "hopper.add.slot1_3"
n_ha_cd:  .asciz "hopper.cooldown.set3_1"
n_ha_can0: .asciz "hopper.can_push.cooling0"
n_ha_t1:  .asciz "hopper.tick.one_ret1"
n_ha_cd2: .asciz "hopper.tick.cd2"
n_ha_t2:  .asciz "hopper.tick.three_total1"
n_ha_cd1: .asciz "hopper.tick.cd1"
n_ha_t3:  .asciz "hopper.tick.four_total1"
n_ha_cd0: .asciz "hopper.tick.cd0"
n_ha_t4:  .asciz "hopper.tick.five_total0"
n_ha_can1: .asciz "hopper.can_push.ready1"
n_ha_disen:.asciz "hopper.set_enabled.0_ret1"
n_ha_isen0:.asciz "hopper.is_enabled.0"
n_ha_cand: .asciz "hopper.can_push.disabled0"
n_ha_cdd: .asciz "hopper.cooldown.disabled_set2_1"
n_ha_td:  .asciz "hopper.tick.disabled0"
n_ha_cdd2: .asciz "hopper.tick.disabled_keeps2"
n_ha_en2: .asciz "hopper.set_enabled.bad2_0"
n_ha_sern:.asciz "hopper.ser.null0"
n_ha_serc:.asciz "hopper.ser.cap95_0"
n_ha_ser: .asciz "hopper.ser.len96"
n_ha_serm: .asciz "hopper.ser.magic"
n_ha_sere: .asciz "hopper.ser.enabled1"
n_ha_serit:.asciz "hopper.ser.item_slot2_30"
n_ha_sercnt:.asciz "hopper.ser.count_slot2_7"
n_ha_sercd:.asciz "hopper.ser.cooldown_slot2_4"
n_ha_serr: .asciz "hopper.ser.reserved0"
n_ha_serb: .asciz "hopper.ser.enabled2_0"
n_ha_den: .asciz "hopper.deser.len95_0"
n_ha_dem: .asciz "hopper.deser.bad_magic0"
n_ha_de:  .asciz "hopper.deser.ok"
n_ha_deeq:.asciz "hopper.deser.equals1"
n_ha_dei: .asciz "hopper.deser.get_item30"
n_ha_dec: .asciz "hopper.deser.get_count7"
n_ha_decd:.asciz "hopper.deser.get_cd4"
n_ha_deb1:.asciz "hopper.deser.item_count0_0"
n_ha_deb2:.asciz "hopper.deser.zero_count1_0"
n_ha_deb3:.asciz "hopper.deser.cd9_0"
n_ha_cpn: .asciz "hopper.copy.null0"
n_ha_cp:  .asciz "hopper.copy.ret1"
n_ha_eq:  .asciz "hopper.copy.equals1"
n_ha_eq0: .asciz "hopper.after_remove.equals0"
n_ha_clr: .asciz "hopper.clear.get_item_m1"
n_ha_cp2: .asciz "hopper.copy.back_ret1"
n_ha_eq2: .asciz "hopper.copy.back_equals1"

# campfire names
n_cf_cre: .asciz "campfire.create.nonnull"
n_cf_l0:  .asciz "campfire.create.lit0"
n_cf_s0:  .asciz "campfire.create.signal0"
n_cf_l2:  .asciz "campfire.set_lit.2_0"
n_cf_l1:  .asciz "campfire.set_lit.1_ret1"
n_cf_l1b: .asciz "campfire.set_lit.lit1"
n_cf_s1:  .asciz "campfire.set_signal.1_ret1"
n_cf_s1b: .asciz "campfire.set_signal.signal1"
n_cf_p1:  .asciz "campfire.place.slot0_ret1"
n_cf_pdup:.asciz "campfire.place.occupied0"
n_cf_pbad:.asciz "campfire.place.badslot0"
n_cf_pit0:.asciz "campfire.place.item0_0"
n_cf_gi:  .asciz "campfire.get_item.slot0_100"
n_cf_gib: .asciz "campfire.get_item.invalid_m1"
n_cf_gt0: .asciz "campfire.get_time.slot0_0"
n_cf_rd0: .asciz "campfire.is_ready.slot0_0"
n_cf_tk0: .asciz "campfire.take.unready0"
n_cf_tk1: .asciz "campfire.tick.progress_0"
n_cf_tm1: .asciz "campfire.tick.time1"
n_cf_tk2: .asciz "campfire.tick.ready_mask1"
n_cf_tm600:.asciz "campfire.tick.time600"
n_cf_rd1: .asciz "campfire.is_ready.slot0_1"
n_cf_tk3: .asciz "campfire.tick.stays_ready_mask1"
n_cf_tk4: .asciz "campfire.take.ready_100"
n_cf_gi0: .asciz "campfire.take.cleared_item0"
n_cf_gt0b:.asciz "campfire.take.cleared_time0"
n_cf_tk5: .asciz "campfire.take.again0"
n_cf_off: .asciz "campfire.tick.unlit_0"
n_cf_offt:.asciz "campfire.tick.unlit_time_unchanged599"
n_cf_onm: .asciz "campfire.tick.relit_mask2"
n_cf_tk6: .asciz "campfire.take.slot1_200"
n_cf_rd2: .asciz "campfire.tick.pre_ready_mask4"
n_cf_cpn: .asciz "campfire.copy.null0"
n_cf_cp:  .asciz "campfire.copy.ret1"
n_cf_eq:  .asciz "campfire.copy.equals1"
n_cf_clr: .asciz "campfire.clear.is_lit0"
n_cf_eq0: .asciz "campfire.clear.not_equal0"
n_cf_cp2: .asciz "campfire.copy.back_ret1"
n_cf_sern:.asciz "campfire.ser.null0"
n_cf_serc:.asciz "campfire.ser.cap63_0"
n_cf_ser: .asciz "campfire.ser.len64"
n_cf_serm:.asciz "campfire.ser.magic"
n_cf_serl:.asciz "campfire.ser.lit1"
n_cf_sers:.asciz "campfire.ser.signal1"
n_cf_seri0:.asciz "campfire.ser.item0_7"
n_cf_seri3:.asciz "campfire.ser.item3_8"
n_cf_sert0:.asciz "campfire.ser.time0_12"
n_cf_sert3:.asciz "campfire.ser.time3_600"
n_cf_serr:.asciz "campfire.ser.reserved0"
n_cf_serb1:.asciz "campfire.ser.item0_time5_0"
n_cf_serb2:.asciz "campfire.ser.time601_0"
n_cf_serb3:.asciz "campfire.ser.lit2_0"
n_cf_serb4:.asciz "campfire.ser.signal2_0"
n_cf_den: .asciz "campfire.deser.len63_0"
n_cf_dem: .asciz "campfire.deser.bad_magic0"
n_cf_de:  .asciz "campfire.deser.ok"
n_cf_deeq:.asciz "campfire.deser.equals1"
n_cf_dei0:.asciz "campfire.deser.item0_7"
n_cf_det3:.asciz "campfire.deser.time3_600"
n_cf_deb: .asciz "campfire.deser.item0_time5_0"

# candle names
n_cd_cre: .asciz "candle.create.nonnull"
n_cd_c1:  .asciz "candle.create.candles1"
n_cd_l0:  .asciz "candle.create.lit0"
n_cd_w0:  .asciz "candle.create.water0"
n_cd_sc0: .asciz "candle.set_candles.0_0"
n_cd_sc5: .asciz "candle.set_candles.5_0"
n_cd_sc4: .asciz "candle.set_candles.4_ret1"
n_cd_gc4: .asciz "candle.set_candles.get4"
n_cd_sl2: .asciz "candle.set_lit.2_0"
n_cd_l0b: .asciz "candle.set_lit.stays0"
n_cd_lt1: .asciz "candle.light.ret1"
n_cd_l1:  .asciz "candle.light.lit1"
n_cd_lt0: .asciz "candle.light.already_lit0"
n_cd_sl0: .asciz "candle.set_lit.0_ret1"
n_cd_l0c: .asciz "candle.set_lit.lit0"
n_cd_ex0: .asciz "candle.extinguish.already_off0"
n_cd_lt1b:.asciz "candle.light.ret1b"
n_cd_ex1: .asciz "candle.extinguish.ret1"
n_cd_l0d: .asciz "candle.extinguish.lit0"
n_cd_ex0b:.asciz "candle.extinguish.again0"
n_cd_sw2: .asciz "candle.set_water.2_0"
n_cd_sw1: .asciz "candle.set_water.1_ret1"
n_cd_w1:  .asciz "candle.set_water.water1"
n_cd_sw0: .asciz "candle.set_water.0_ret1"
n_cd_w0b: .asciz "candle.set_water.water0"
n_cd_sern:.asciz "candle.ser.null0"
n_cd_serc:.asciz "candle.ser.cap15_0"
n_cd_ser: .asciz "candle.ser.len16"
n_cd_serm:.asciz "candle.ser.magic"
n_cd_serc4:.asciz "candle.ser.candles4"
n_cd_serf:.asciz "candle.ser.flags3"
n_cd_serr:.asciz "candle.ser.reserved0"
n_cd_serb1:.asciz "candle.ser.badflags4_0"
n_cd_serb2:.asciz "candle.ser.candles0_0"
n_cd_ltbad:.asciz "candle.light.invalid_candles0_0"
n_cd_cpn: .asciz "candle.copy.null0"
n_cd_cp:  .asciz "candle.copy.ret1"
n_cd_eq:  .asciz "candle.copy.equals1"
n_cd_eq0: .asciz "candle.copy.mutated_equals0"
n_cd_cp2: .asciz "candle.copy.back_ret1"
n_cd_den: .asciz "candle.deser.len15_0"
n_cd_dem: .asciz "candle.deser.bad_magic0"
n_cd_def: .asciz "candle.deser.flags4_0"
n_cd_dec5:.asciz "candle.deser.candles5_0"
n_cd_de:  .asciz "candle.deser.ok"
n_cd_deeq:.asciz "candle.deser.equals1"
n_cd_dec4:.asciz "candle.deser.candles4"
n_cd_del1:.asciz "candle.deser.lit1"
n_cd_dew1:.asciz "candle.deser.water1"

# respawn anchor names
n_ra_cre: .asciz "respawn_anchor.create.nonnull"
n_ra_g0:  .asciz "respawn_anchor.create.get0"
n_ra_ic0: .asciz "respawn_anchor.create.charged0"
n_ra_nd4: .asciz "respawn_anchor.create.needed4"
n_ra_ex1: .asciz "respawn_anchor.create.explodes1"
n_ra_co0: .asciz "respawn_anchor.consume.empty0"
n_ra_ch1: .asciz "respawn_anchor.charge.ret1"
n_ra_g1:  .asciz "respawn_anchor.charge.get1"
n_ra_nd3: .asciz "respawn_anchor.charge.needed3"
n_ra_ex0: .asciz "respawn_anchor.charge.explodes0"
n_ra_co1: .asciz "respawn_anchor.consume.ret1"
n_ra_g0b: .asciz "respawn_anchor.consume.get0"
n_ra_loop:.asciz "respawn_anchor.charge.four_ret1"
n_ra_full:.asciz "respawn_anchor.charge.full0"
n_ra_g4:  .asciz "respawn_anchor.charge.get4"
n_ra_nd0: .asciz "respawn_anchor.charge.needed0"
n_ra_co4: .asciz "respawn_anchor.consume.ret1b"
n_ra_g3:  .asciz "respawn_anchor.consume.get3"
n_ra_s5:  .asciz "respawn_anchor.set.5_0"
n_ra_sn:  .asciz "respawn_anchor.set.neg_0"
n_ra_s2:  .asciz "respawn_anchor.set.2_ret1"
n_ra_g2:  .asciz "respawn_anchor.set.get2"
n_ra_s0:  .asciz "respawn_anchor.set.0_ret1"
n_ra_gn:  .asciz "respawn_anchor.get.null_m1"
n_ra_ndn: .asciz "respawn_anchor.needed.null_m1"
n_ra_chn: .asciz "respawn_anchor.charge.null0"
n_ra_con: .asciz "respawn_anchor.consume.null0"
n_ra_icn: .asciz "respawn_anchor.charged.null0"
n_ra_exn: .asciz "respawn_anchor.explodes.null0"
n_ra_cpn: .asciz "respawn_anchor.copy.null0"
n_ra_cp:  .asciz "respawn_anchor.copy.ret1"
n_ra_eq:  .asciz "respawn_anchor.copy.equals1"
n_ra_eq0: .asciz "respawn_anchor.mutated.equals0"
n_ra_cp2: .asciz "respawn_anchor.copy.back_ret1"
n_ra_sern:.asciz "respawn_anchor.ser.null0"
n_ra_serc:.asciz "respawn_anchor.ser.cap15_0"
n_ra_ser: .asciz "respawn_anchor.ser.len16"
n_ra_serm:.asciz "respawn_anchor.ser.magic"
n_ra_serc4:.asciz "respawn_anchor.ser.charges4"
n_ra_serr:.asciz "respawn_anchor.ser.reserved0"
n_ra_serb:.asciz "respawn_anchor.ser.charges5_0"
n_ra_den: .asciz "respawn_anchor.deser.len15_0"
n_ra_dem: .asciz "respawn_anchor.deser.bad_magic0"
n_ra_deb: .asciz "respawn_anchor.deser.charges5_0"
n_ra_de:  .asciz "respawn_anchor.deser.ok"
n_ra_deeq:.asciz "respawn_anchor.deser.equals1"
n_ra_deg4:.asciz "respawn_anchor.deser.get4"

.section .text

# rdi = actual, esi = expected, rdx = name
.type t16a_chk, @function
t16a_chk:
    jmp     rt_check_eq

.global selftest16_main
.type selftest16_main, @function
selftest16_main:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16

# ============================ hopper =======================================
    call    hopper_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ha_cre]
    call    t16a_chk
    mov     rdi, rbx
    call    hopper_is_enabled
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ha_en]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 10
    mov     ecx, 100
    call    hopper_add
    mov     edi, eax
    mov     esi, 64
    lea     rdx, [rip + n_ha_add]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    call    hopper_get_count
    mov     edi, eax
    mov     esi, 64
    lea     rdx, [rip + n_ha_cnt]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    call    hopper_get_item
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + n_ha_it]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 11
    mov     ecx, 1
    call    hopper_add
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ha_diff]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 10
    mov     ecx, 5
    call    hopper_add
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ha_full]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 10
    call    hopper_remove
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + n_ha_rm]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    call    hopper_get_count
    mov     edi, eax
    mov     esi, 54
    lea     rdx, [rip + n_ha_cnt54]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 10
    mov     ecx, 20
    call    hopper_add
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + n_ha_add20]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 99
    call    hopper_remove
    mov     edi, eax
    mov     esi, 64
    lea     rdx, [rip + n_ha_rmall]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    call    hopper_get_item
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ha_empty]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    call    hopper_get_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ha_cnt0]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, 10
    mov     ecx, 1
    call    hopper_add
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ha_badsl]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 20
    mov     ecx, 3
    call    hopper_add
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_ha_add3]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 3
    call    hopper_set_cooldown
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ha_cd]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 1
    call    hopper_can_push
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ha_can0]
    call    t16a_chk
    mov     rdi, rbx
    call    hopper_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ha_t1]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 1
    call    hopper_get_cooldown
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_ha_cd2]
    call    t16a_chk
    mov     rdi, rbx
    call    hopper_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ha_t2]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 1
    call    hopper_get_cooldown
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ha_cd1]
    call    t16a_chk
    mov     rdi, rbx
    call    hopper_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ha_t3]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 1
    call    hopper_get_cooldown
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ha_cd0]
    call    t16a_chk
    mov     rdi, rbx
    call    hopper_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ha_t4]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 1
    call    hopper_can_push
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ha_can1]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    call    hopper_set_enabled
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ha_disen]
    call    t16a_chk
    mov     rdi, rbx
    call    hopper_is_enabled
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ha_isen0]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 1
    call    hopper_can_push
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ha_cand]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 2
    call    hopper_set_cooldown
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ha_cdd]
    call    t16a_chk
    mov     rdi, rbx
    call    hopper_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ha_td]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 1
    call    hopper_get_cooldown
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_ha_cdd2]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 2
    call    hopper_set_enabled
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ha_en2]
    call    t16a_chk

    # fresh object for serialization
    call    hopper_create
    mov     r12, rax
    mov     rdi, r12
    mov     esi, 2
    mov     edx, 30
    mov     ecx, 7
    call    hopper_add
    mov     rdi, r12
    mov     esi, 2
    mov     edx, 4
    call    hopper_set_cooldown
    xor     edi, edi
    lea     rsi, [rip + s16_buf]
    mov     edx, 96
    call    hopper_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ha_sern]
    call    t16a_chk
    mov     rdi, r12
    lea     rsi, [rip + s16_buf]
    mov     edx, 95
    call    hopper_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ha_serc]
    call    t16a_chk
    mov     rdi, r12
    lea     rsi, [rip + s16_buf]
    mov     edx, 96
    call    hopper_serialize
    mov     edi, eax
    mov     esi, 96
    lea     rdx, [rip + n_ha_ser]
    call    t16a_chk
    mov     edi, dword ptr [rip + s16_buf]
    mov     esi, 0x31525048
    lea     rdx, [rip + n_ha_serm]
    call    t16a_chk
    mov     edi, dword ptr [rip + s16_buf + 4]
    mov     esi, 1
    lea     rdx, [rip + n_ha_sere]
    call    t16a_chk
    mov     edi, dword ptr [rip + s16_buf + 16]
    mov     esi, 30
    lea     rdx, [rip + n_ha_serit]
    call    t16a_chk
    mov     edi, dword ptr [rip + s16_buf + 36]
    mov     esi, 7
    lea     rdx, [rip + n_ha_sercnt]
    call    t16a_chk
    mov     edi, dword ptr [rip + s16_buf + 56]
    mov     esi, 4
    lea     rdx, [rip + n_ha_sercd]
    call    t16a_chk
    mov     edi, dword ptr [rip + s16_buf + 68]
    xor     esi, esi
    lea     rdx, [rip + n_ha_serr]
    call    t16a_chk
    mov     dword ptr [r12 + 60], 2
    mov     rdi, r12
    lea     rsi, [rip + s16_buf2]
    mov     edx, 96
    call    hopper_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ha_serb]
    call    t16a_chk
    mov     dword ptr [r12 + 60], 1
    # deser checks
    lea     rdi, [rip + s16_buf]
    mov     esi, 95
    call    hopper_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ha_den]
    call    t16a_chk
    lea     rdi, [rip + s16_buf2]
    lea     rsi, [rip + s16_buf]
    mov     edx, 96
    call    rt_memcpy
    mov     dword ptr [rip + s16_buf2], 0x31525049
    lea     rdi, [rip + s16_buf2]
    mov     esi, 96
    call    hopper_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ha_dem]
    call    t16a_chk
    lea     rdi, [rip + s16_buf]
    mov     esi, 96
    call    hopper_deserialize
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ha_de]
    call    t16a_chk
    mov     rdi, r13
    mov     rsi, r12
    call    hopper_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ha_deeq]
    call    t16a_chk
    mov     rdi, r13
    mov     esi, 2
    call    hopper_get_item
    mov     edi, eax
    mov     esi, 30
    lea     rdx, [rip + n_ha_dei]
    call    t16a_chk
    mov     rdi, r13
    mov     esi, 2
    call    hopper_get_count
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + n_ha_dec]
    call    t16a_chk
    mov     rdi, r13
    mov     esi, 2
    call    hopper_get_cooldown
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_ha_decd]
    call    t16a_chk
    # invalid wire variants
    lea     rdi, [rip + s16_buf2]
    lea     rsi, [rip + s16_buf]
    mov     edx, 96
    call    rt_memcpy
    mov     dword ptr [rip + s16_buf2 + 16], 30
    mov     dword ptr [rip + s16_buf2 + 36], 0
    lea     rdi, [rip + s16_buf2]
    mov     esi, 96
    call    hopper_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ha_deb1]
    call    t16a_chk
    lea     rdi, [rip + s16_buf2]
    lea     rsi, [rip + s16_buf]
    mov     edx, 96
    call    rt_memcpy
    mov     dword ptr [rip + s16_buf2 + 16], 0
    mov     dword ptr [rip + s16_buf2 + 36], 1
    lea     rdi, [rip + s16_buf2]
    mov     esi, 96
    call    hopper_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ha_deb2]
    call    t16a_chk
    lea     rdi, [rip + s16_buf2]
    lea     rsi, [rip + s16_buf]
    mov     edx, 96
    call    rt_memcpy
    mov     dword ptr [rip + s16_buf2 + 56], 9
    lea     rdi, [rip + s16_buf2]
    mov     esi, 96
    call    hopper_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ha_deb3]
    call    t16a_chk
    # copy/equals/clear
    call    hopper_create
    mov     r13, rax
    xor     edi, edi
    mov     rsi, r12
    call    hopper_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ha_cpn]
    call    t16a_chk
    mov     rdi, r13
    mov     rsi, r12
    call    hopper_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ha_cp]
    call    t16a_chk
    mov     rdi, r13
    mov     rsi, r12
    call    hopper_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ha_eq]
    call    t16a_chk
    mov     rdi, r13
    mov     esi, 2
    mov     edx, 1
    call    hopper_remove
    mov     rdi, r13
    mov     rsi, r12
    call    hopper_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ha_eq0]
    call    t16a_chk
    mov     rdi, r13
    call    hopper_clear
    mov     rdi, r13
    xor     esi, esi
    call    hopper_get_item
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ha_clr]
    call    t16a_chk
    mov     rdi, r13
    mov     rsi, r12
    call    hopper_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ha_cp2]
    call    t16a_chk
    mov     rdi, r13
    mov     rsi, r12
    call    hopper_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ha_eq2]
    call    t16a_chk

# ============================ campfire =====================================
    call    campfire_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cf_cre]
    call    t16a_chk
    mov     rdi, rbx
    call    campfire_is_lit
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cf_l0]
    call    t16a_chk
    mov     rdi, rbx
    call    campfire_is_signal
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cf_s0]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 2
    call    campfire_set_lit
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cf_l2]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 1
    call    campfire_set_lit
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cf_l1]
    call    t16a_chk
    mov     rdi, rbx
    call    campfire_is_lit
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cf_l1b]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 1
    call    campfire_set_signal
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cf_s1]
    call    t16a_chk
    mov     rdi, rbx
    call    campfire_is_signal
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cf_s1b]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 100
    call    campfire_place
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cf_p1]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 101
    call    campfire_place
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cf_pdup]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 101
    call    campfire_place
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cf_pbad]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 1
    xor     edx, edx
    call    campfire_place
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cf_pit0]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    call    campfire_get_item
    mov     edi, eax
    mov     esi, 100
    lea     rdx, [rip + n_cf_gi]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, -1
    call    campfire_get_item
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_cf_gib]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    call    campfire_get_time
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cf_gt0]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    call    campfire_is_ready
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cf_rd0]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    call    campfire_take
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cf_tk0]
    call    t16a_chk
    mov     rdi, rbx
    call    campfire_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cf_tk1]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    call    campfire_get_time
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cf_tm1]
    call    t16a_chk
    mov     dword ptr [rbx + 24], 599
    mov     rdi, rbx
    call    campfire_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cf_tk2]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    call    campfire_get_time
    mov     edi, eax
    mov     esi, 600
    lea     rdx, [rip + n_cf_tm600]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    call    campfire_is_ready
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cf_rd1]
    call    t16a_chk
    mov     rdi, rbx
    call    campfire_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cf_tk3]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    call    campfire_take
    mov     edi, eax
    mov     esi, 100
    lea     rdx, [rip + n_cf_tk4]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    call    campfire_get_item
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cf_gi0]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    call    campfire_get_time
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cf_gt0b]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    call    campfire_take
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cf_tk5]
    call    t16a_chk
    # unlit tick
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 200
    call    campfire_place
    mov     dword ptr [rbx + 28], 599
    mov     rdi, rbx
    xor     esi, esi
    call    campfire_set_lit
    mov     rdi, rbx
    call    campfire_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cf_off]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 1
    call    campfire_get_time
    mov     edi, eax
    mov     esi, 599
    lea     rdx, [rip + n_cf_offt]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 1
    call    campfire_set_lit
    mov     rdi, rbx
    call    campfire_tick
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_cf_onm]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 1
    call    campfire_take
    mov     edi, eax
    mov     esi, 200
    lea     rdx, [rip + n_cf_tk6]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 300
    call    campfire_place
    mov     dword ptr [rbx + 32], 600
    mov     rdi, rbx
    call    campfire_tick
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_cf_rd2]
    call    t16a_chk
    # copy/equals/clear
    call    campfire_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    campfire_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cf_cpn]
    call    t16a_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    campfire_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cf_cp]
    call    t16a_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    campfire_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cf_eq]
    call    t16a_chk
    mov     rdi, r12
    call    campfire_clear
    mov     rdi, r12
    call    campfire_is_lit
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cf_clr]
    call    t16a_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    campfire_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cf_eq0]
    call    t16a_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    campfire_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cf_cp2]
    call    t16a_chk
    # serialize state: slot0=7 t12, slot3=8 t600; lit=1 signal=1
    mov     rdi, rbx
    call    campfire_clear
    mov     rdi, rbx
    mov     esi, 1
    call    campfire_set_lit
    mov     rdi, rbx
    mov     esi, 1
    call    campfire_set_signal
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 7
    call    campfire_place
    mov     dword ptr [rbx + 24], 12
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 8
    call    campfire_place
    mov     dword ptr [rbx + 36], 600
    xor     edi, edi
    lea     rsi, [rip + s16_buf]
    mov     edx, 64
    call    campfire_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cf_sern]
    call    t16a_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16_buf]
    mov     edx, 63
    call    campfire_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cf_serc]
    call    t16a_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16_buf]
    mov     edx, 64
    call    campfire_serialize
    mov     edi, eax
    mov     esi, 64
    lea     rdx, [rip + n_cf_ser]
    call    t16a_chk
    mov     edi, dword ptr [rip + s16_buf]
    mov     esi, 0x31464D43
    lea     rdx, [rip + n_cf_serm]
    call    t16a_chk
    mov     edi, dword ptr [rip + s16_buf + 4]
    mov     esi, 1
    lea     rdx, [rip + n_cf_serl]
    call    t16a_chk
    mov     edi, dword ptr [rip + s16_buf + 8]
    mov     esi, 1
    lea     rdx, [rip + n_cf_sers]
    call    t16a_chk
    mov     edi, dword ptr [rip + s16_buf + 12]
    mov     esi, 7
    lea     rdx, [rip + n_cf_seri0]
    call    t16a_chk
    mov     edi, dword ptr [rip + s16_buf + 24]
    mov     esi, 8
    lea     rdx, [rip + n_cf_seri3]
    call    t16a_chk
    mov     edi, dword ptr [rip + s16_buf + 28]
    mov     esi, 12
    lea     rdx, [rip + n_cf_sert0]
    call    t16a_chk
    mov     edi, dword ptr [rip + s16_buf + 40]
    mov     esi, 600
    lea     rdx, [rip + n_cf_sert3]
    call    t16a_chk
    mov     edi, dword ptr [rip + s16_buf + 44]
    xor     esi, esi
    lea     rdx, [rip + n_cf_serr]
    call    t16a_chk
    # invalid variants via memcpy
    lea     rdi, [rip + s16_buf2]
    lea     rsi, [rip + s16_buf]
    mov     edx, 64
    call    rt_memcpy
    mov     dword ptr [rip + s16_buf2 + 12], 0
    mov     dword ptr [rip + s16_buf2 + 28], 5
    lea     rdi, [rip + s16_buf2]
    lea     rsi, [rip + s16_buf2 + 64]
    mov     edx, 64
    call    campfire_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cf_serb1]
    call    t16a_chk
    lea     rdi, [rip + s16_buf2]
    lea     rsi, [rip + s16_buf]
    mov     edx, 64
    call    rt_memcpy
    mov     dword ptr [rip + s16_buf2 + 40], 601
    lea     rdi, [rip + s16_buf2]
    lea     rsi, [rip + s16_buf2 + 64]
    mov     edx, 64
    call    campfire_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cf_serb2]
    call    t16a_chk
    lea     rdi, [rip + s16_buf2]
    lea     rsi, [rip + s16_buf]
    mov     edx, 64
    call    rt_memcpy
    mov     dword ptr [rip + s16_buf2 + 4], 2
    lea     rdi, [rip + s16_buf2]
    mov     esi, 64
    call    campfire_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cf_serb3]
    call    t16a_chk
    lea     rdi, [rip + s16_buf2]
    lea     rsi, [rip + s16_buf]
    mov     edx, 64
    call    rt_memcpy
    mov     dword ptr [rip + s16_buf2 + 8], 2
    lea     rdi, [rip + s16_buf2]
    mov     esi, 64
    call    campfire_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cf_serb4]
    call    t16a_chk
    # deser valid/invalid
    lea     rdi, [rip + s16_buf]
    mov     esi, 63
    call    campfire_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cf_den]
    call    t16a_chk
    lea     rdi, [rip + s16_buf2]
    lea     rsi, [rip + s16_buf]
    mov     edx, 64
    call    rt_memcpy
    mov     dword ptr [rip + s16_buf2], 0x31464D44
    lea     rdi, [rip + s16_buf2]
    mov     esi, 64
    call    campfire_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cf_dem]
    call    t16a_chk
    lea     rdi, [rip + s16_buf]
    mov     esi, 64
    call    campfire_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cf_de]
    call    t16a_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    campfire_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cf_deeq]
    call    t16a_chk
    mov     rdi, r12
    xor     esi, esi
    call    campfire_get_item
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + n_cf_dei0]
    call    t16a_chk
    mov     rdi, r12
    mov     esi, 3
    call    campfire_get_time
    mov     edi, eax
    mov     esi, 600
    lea     rdx, [rip + n_cf_det3]
    call    t16a_chk
    lea     rdi, [rip + s16_buf2]
    lea     rsi, [rip + s16_buf]
    mov     edx, 64
    call    rt_memcpy
    mov     dword ptr [rip + s16_buf2 + 12], 0
    mov     dword ptr [rip + s16_buf2 + 28], 5
    lea     rdi, [rip + s16_buf2]
    mov     esi, 64
    call    campfire_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cf_deb]
    call    t16a_chk

# ============================ candle =======================================
    call    candle_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cd_cre]
    call    t16a_chk
    mov     rdi, rbx
    call    candle_get_candles
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cd_c1]
    call    t16a_chk
    mov     rdi, rbx
    call    candle_is_lit
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cd_l0]
    call    t16a_chk
    mov     rdi, rbx
    call    candle_is_waterlogged
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cd_w0]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    call    candle_set_candles
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cd_sc0]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 5
    call    candle_set_candles
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cd_sc5]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 4
    call    candle_set_candles
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cd_sc4]
    call    t16a_chk
    mov     rdi, rbx
    call    candle_get_candles
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_cd_gc4]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 2
    call    candle_set_lit
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cd_sl2]
    call    t16a_chk
    mov     rdi, rbx
    call    candle_is_lit
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cd_l0b]
    call    t16a_chk
    mov     rdi, rbx
    call    candle_light
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cd_lt1]
    call    t16a_chk
    mov     rdi, rbx
    call    candle_is_lit
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cd_l1]
    call    t16a_chk
    mov     rdi, rbx
    call    candle_light
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cd_lt0]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    call    candle_set_lit
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cd_sl0]
    call    t16a_chk
    mov     rdi, rbx
    call    candle_is_lit
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cd_l0c]
    call    t16a_chk
    mov     rdi, rbx
    call    candle_extinguish
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cd_ex0]
    call    t16a_chk
    mov     rdi, rbx
    call    candle_light
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cd_lt1b]
    call    t16a_chk
    mov     rdi, rbx
    call    candle_extinguish
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cd_ex1]
    call    t16a_chk
    mov     rdi, rbx
    call    candle_is_lit
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cd_l0d]
    call    t16a_chk
    mov     rdi, rbx
    call    candle_extinguish
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cd_ex0b]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 2
    call    candle_set_waterlogged
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cd_sw2]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 1
    call    candle_set_waterlogged
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cd_sw1]
    call    t16a_chk
    mov     rdi, rbx
    call    candle_is_waterlogged
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_cd_w1]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    call    candle_set_waterlogged
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cd_sw0]
    call    t16a_chk
    mov     rdi, rbx
    call    candle_is_waterlogged
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cd_w0b]
    call    t16a_chk
    # set water1 + lit1 for serialization flags 3
    mov     rdi, rbx
    mov     esi, 1
    call    candle_set_waterlogged
    mov     rdi, rbx
    call    candle_light
    xor     edi, edi
    lea     rsi, [rip + s16_buf]
    mov     edx, 16
    call    candle_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cd_sern]
    call    t16a_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16_buf]
    mov     edx, 15
    call    candle_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cd_serc]
    call    t16a_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16_buf]
    mov     edx, 16
    call    candle_serialize
    mov     edi, eax
    mov     esi, 16
    lea     rdx, [rip + n_cd_ser]
    call    t16a_chk
    mov     edi, dword ptr [rip + s16_buf]
    mov     esi, 0x31444E43
    lea     rdx, [rip + n_cd_serm]
    call    t16a_chk
    mov     edi, dword ptr [rip + s16_buf + 4]
    mov     esi, 4
    lea     rdx, [rip + n_cd_serc4]
    call    t16a_chk
    mov     edi, dword ptr [rip + s16_buf + 8]
    mov     esi, 3
    lea     rdx, [rip + n_cd_serf]
    call    t16a_chk
    mov     edi, dword ptr [rip + s16_buf + 12]
    xor     esi, esi
    lea     rdx, [rip + n_cd_serr]
    call    t16a_chk
    call    candle_create
    mov     r12, rax
    mov     dword ptr [r12 + 4], 4
    mov     rdi, r12
    lea     rsi, [rip + s16_buf2]
    mov     edx, 16
    call    candle_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cd_serb1]
    call    t16a_chk
    mov     dword ptr [r12 + 4], 0
    mov     dword ptr [r12 + 0], 0
    mov     rdi, r12
    lea     rsi, [rip + s16_buf2]
    mov     edx, 16
    call    candle_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cd_serb2]
    call    t16a_chk
    mov     rdi, r12
    call    candle_light
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cd_ltbad]
    call    t16a_chk
    # copy/equals/clear
    xor     edi, edi
    mov     rsi, rbx
    call    candle_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cd_cpn]
    call    t16a_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    candle_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cd_cp]
    call    t16a_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    candle_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cd_eq]
    call    t16a_chk
    mov     rdi, r12
    xor     esi, esi
    call    candle_set_lit
    mov     rdi, r12
    mov     rsi, rbx
    call    candle_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cd_eq0]
    call    t16a_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    candle_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cd_cp2]
    call    t16a_chk
    # deser
    lea     rdi, [rip + s16_buf]
    mov     esi, 15
    call    candle_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cd_den]
    call    t16a_chk
    lea     rdi, [rip + s16_buf2]
    lea     rsi, [rip + s16_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16_buf2], 0x31444E44
    lea     rdi, [rip + s16_buf2]
    mov     esi, 16
    call    candle_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cd_dem]
    call    t16a_chk
    lea     rdi, [rip + s16_buf2]
    lea     rsi, [rip + s16_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16_buf2 + 8], 4
    lea     rdi, [rip + s16_buf2]
    mov     esi, 16
    call    candle_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cd_def]
    call    t16a_chk
    lea     rdi, [rip + s16_buf2]
    lea     rsi, [rip + s16_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16_buf2 + 4], 5
    lea     rdi, [rip + s16_buf2]
    mov     esi, 16
    call    candle_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cd_dec5]
    call    t16a_chk
    lea     rdi, [rip + s16_buf]
    mov     esi, 16
    call    candle_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cd_de]
    call    t16a_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    candle_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cd_deeq]
    call    t16a_chk
    mov     rdi, r12
    call    candle_get_candles
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_cd_dec4]
    call    t16a_chk
    mov     rdi, r12
    call    candle_is_lit
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cd_del1]
    call    t16a_chk
    mov     rdi, r12
    call    candle_is_waterlogged
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_cd_dew1]
    call    t16a_chk

# ============================ respawn_anchor ===============================
    call    respawn_anchor_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ra_cre]
    call    t16a_chk
    mov     rdi, rbx
    call    respawn_anchor_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ra_g0]
    call    t16a_chk
    mov     rdi, rbx
    call    respawn_anchor_is_charged
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ra_ic0]
    call    t16a_chk
    mov     rdi, rbx
    call    respawn_anchor_needed
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_ra_nd4]
    call    t16a_chk
    mov     rdi, rbx
    call    respawn_anchor_explodes_on_use
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ra_ex1]
    call    t16a_chk
    mov     rdi, rbx
    call    respawn_anchor_consume
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ra_co0]
    call    t16a_chk
    mov     rdi, rbx
    call    respawn_anchor_charge
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ra_ch1]
    call    t16a_chk
    mov     rdi, rbx
    call    respawn_anchor_get
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ra_g1]
    call    t16a_chk
    mov     rdi, rbx
    call    respawn_anchor_needed
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_ra_nd3]
    call    t16a_chk
    mov     rdi, rbx
    call    respawn_anchor_explodes_on_use
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ra_ex0]
    call    t16a_chk
    mov     rdi, rbx
    call    respawn_anchor_consume
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ra_co1]
    call    t16a_chk
    mov     rdi, rbx
    call    respawn_anchor_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ra_g0b]
    call    t16a_chk
    xor     r12d, r12d
.Lra_loop:
    mov     rdi, rbx
    call    respawn_anchor_charge
    cmp     eax, 1
    jne     .Lra_loop_fail
    inc     r12d
    cmp     r12d, 4
    jl      .Lra_loop
    mov     edi, 1
    mov     esi, 1
    lea     rdx, [rip + n_ra_loop]
    call    t16a_chk
    jmp     .Lra_loop_done
.Lra_loop_fail:
    xor     edi, edi
    mov     esi, 1
    lea     rdx, [rip + n_ra_loop]
    call    t16a_chk
.Lra_loop_done:
    mov     rdi, rbx
    call    respawn_anchor_charge
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ra_full]
    call    t16a_chk
    mov     rdi, rbx
    call    respawn_anchor_get
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_ra_g4]
    call    t16a_chk
    mov     rdi, rbx
    call    respawn_anchor_needed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ra_nd0]
    call    t16a_chk
    mov     rdi, rbx
    call    respawn_anchor_consume
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ra_co4]
    call    t16a_chk
    mov     rdi, rbx
    call    respawn_anchor_get
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_ra_g3]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 5
    call    respawn_anchor_set
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ra_s5]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, -1
    call    respawn_anchor_set
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ra_sn]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 2
    call    respawn_anchor_set
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ra_s2]
    call    t16a_chk
    mov     rdi, rbx
    call    respawn_anchor_get
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_ra_g2]
    call    t16a_chk
    mov     rdi, rbx
    xor     esi, esi
    call    respawn_anchor_set
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ra_s0]
    call    t16a_chk
    xor     edi, edi
    call    respawn_anchor_get
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ra_gn]
    call    t16a_chk
    xor     edi, edi
    call    respawn_anchor_needed
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ra_ndn]
    call    t16a_chk
    xor     edi, edi
    call    respawn_anchor_charge
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ra_chn]
    call    t16a_chk
    xor     edi, edi
    call    respawn_anchor_consume
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ra_con]
    call    t16a_chk
    xor     edi, edi
    call    respawn_anchor_is_charged
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ra_icn]
    call    t16a_chk
    xor     edi, edi
    call    respawn_anchor_explodes_on_use
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ra_exn]
    call    t16a_chk
    # copy/equals
    call    respawn_anchor_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    respawn_anchor_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ra_cpn]
    call    t16a_chk
    mov     rdi, rbx
    mov     esi, 3
    call    respawn_anchor_set
    mov     rdi, r12
    mov     rsi, rbx
    call    respawn_anchor_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ra_cp]
    call    t16a_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    respawn_anchor_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ra_eq]
    call    t16a_chk
    mov     rdi, r12
    xor     esi, esi
    call    respawn_anchor_set
    mov     rdi, r12
    mov     rsi, rbx
    call    respawn_anchor_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ra_eq0]
    call    t16a_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    respawn_anchor_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ra_cp2]
    call    t16a_chk
    # serialize
    xor     edi, edi
    lea     rsi, [rip + s16_buf]
    mov     edx, 16
    call    respawn_anchor_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ra_sern]
    call    t16a_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16_buf]
    mov     edx, 15
    call    respawn_anchor_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ra_serc]
    call    t16a_chk
    mov     rdi, rbx
    call    respawn_anchor_charge
    mov     rdi, rbx
    lea     rsi, [rip + s16_buf]
    mov     edx, 16
    call    respawn_anchor_serialize
    mov     edi, eax
    mov     esi, 16
    lea     rdx, [rip + n_ra_ser]
    call    t16a_chk
    mov     edi, dword ptr [rip + s16_buf]
    mov     esi, 0x31415352
    lea     rdx, [rip + n_ra_serm]
    call    t16a_chk
    mov     edi, dword ptr [rip + s16_buf + 4]
    mov     esi, 4
    lea     rdx, [rip + n_ra_serc4]
    call    t16a_chk
    mov     edi, dword ptr [rip + s16_buf + 8]
    xor     esi, esi
    lea     rdx, [rip + n_ra_serr]
    call    t16a_chk
    call    respawn_anchor_create
    mov     r13, rax
    mov     dword ptr [r13], 5
    mov     rdi, r13
    lea     rsi, [rip + s16_buf2]
    mov     edx, 16
    call    respawn_anchor_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ra_serb]
    call    t16a_chk
    lea     rdi, [rip + s16_buf]
    mov     esi, 15
    call    respawn_anchor_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ra_den]
    call    t16a_chk
    lea     rdi, [rip + s16_buf2]
    lea     rsi, [rip + s16_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16_buf2], 0x31415353
    lea     rdi, [rip + s16_buf2]
    mov     esi, 16
    call    respawn_anchor_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ra_dem]
    call    t16a_chk
    lea     rdi, [rip + s16_buf2]
    lea     rsi, [rip + s16_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16_buf2 + 4], 5
    lea     rdi, [rip + s16_buf2]
    mov     esi, 16
    call    respawn_anchor_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ra_deb]
    call    t16a_chk
    lea     rdi, [rip + s16_buf]
    mov     esi, 16
    call    respawn_anchor_deserialize
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ra_de]
    call    t16a_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    respawn_anchor_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ra_deeq]
    call    t16a_chk
    mov     rdi, r13
    call    respawn_anchor_get
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_ra_deg4]
    call    t16a_chk

    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
