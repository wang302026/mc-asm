.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 16 batch F selftests: trial_spawner, end_portal_frame, shield, cocoa
# ---------------------------------------------------------------------------

.section .bss
.align 16
s16f_buf:  .skip 64
s16f_buf2: .skip 64

.section .rodata
# trial_spawner
n_ts_cre: .asciz "trial_spawner.create.nonnull"
n_ts_st0: .asciz "trial_spawner.create.state0"
n_ts_c0:  .asciz "trial_spawner.create.cooldown0"
n_ts_a0:  .asciz "trial_spawner.create.active0"
n_ts_t0:  .asciz "trial_spawner.create.total0"
n_ts_p0:  .asciz "trial_spawner.get_players.0"
n_ts_o0:  .asciz "trial_spawner.get_ominous.0"
n_ts_stnp: .asciz "trial_spawner.try_start.players0_0"
n_ts_stnul:.asciz "trial_spawner.try_start.null_0"
n_ts_stp65:.asciz "trial_spawner.try_start.players65_0"
n_ts_ston2:.asciz "trial_spawner.try_start.ominous2_0"
n_ts_st1: .asciz "trial_spawner.try_start.3_1_ret1"
n_ts_s1:  .asciz "trial_spawner.try_start.state1"
n_ts_p3:  .asciz "trial_spawner.try_start.players3"
n_ts_o1:  .asciz "trial_spawner.try_start.ominous1"
n_ts_t270:.asciz "trial_spawner.try_start.total270"
n_ts_a270:.asciz "trial_spawner.try_start.active270"
n_ts_stdup:.asciz "trial_spawner.try_start.again_0"
n_ts_tk0: .asciz "trial_spawner.tick.active_0"
n_ts_a269:.asciz "trial_spawner.tick.active269"
n_ts_tk1: .asciz "trial_spawner.tick.active_to_eject_1"
n_ts_s2:  .asciz "trial_spawner.get_state.2"
n_ts_a0b: .asciz "trial_spawner.eject.active0"
n_ts_fe:  .asciz "trial_spawner.finish_eject.ret1"
n_ts_s3:  .asciz "trial_spawner.finish_eject.state3"
n_ts_c300:.asciz "trial_spawner.finish_eject.cooldown300"
n_ts_fe2: .asciz "trial_spawner.finish_eject.again_0"
n_ts_tk2: .asciz "trial_spawner.tick.cooldown_0"
n_ts_c299:.asciz "trial_spawner.tick.cooldown299"
n_ts_tk3: .asciz "trial_spawner.tick.cooldown_to_idle_1"
n_ts_s0b: .asciz "trial_spawner.tick.idle_state0"
n_ts_p0b: .asciz "trial_spawner.tick.idle_players0"
n_ts_t0b: .asciz "trial_spawner.tick.idle_total0"
n_ts_tkidle:.asciz "trial_spawner.tick.idle_0"
n_ts_tkn: .asciz "trial_spawner.tick.null_m1"
n_ts_reset:.asciz "trial_spawner.reset.ret1"
n_ts_rst0:.asciz "trial_spawner.reset.state0"
n_ts_rstp:.asciz "trial_spawner.reset.players0"
n_ts_resn:.asciz "trial_spawner.reset.null_0"
n_ts_gstn:.asciz "trial_spawner.get_state.null_m1"
n_ts_gcn: .asciz "trial_spawner.get_cooldown.null_m1"
n_ts_gan: .asciz "trial_spawner.get_active.null_m1"
n_ts_gtn: .asciz "trial_spawner.get_total.null_m1"
n_ts_gpn: .asciz "trial_spawner.get_players.null_m1"
n_ts_gon: .asciz "trial_spawner.get_ominous.null_m1"
n_ts_cpn: .asciz "trial_spawner.copy.null_0"
n_ts_cp:  .asciz "trial_spawner.copy.ret1"
n_ts_eq:  .asciz "trial_spawner.copy.equals1"
n_ts_eq0: .asciz "trial_spawner.mutated.equals0"
n_ts_cp2: .asciz "trial_spawner.copy.back_ret1"
n_ts_eqn: .asciz "trial_spawner.equals.null_0"
n_ts_sern:.asciz "trial_spawner.ser.null_0"
n_ts_serc:.asciz "trial_spawner.ser.cap39_0"
n_ts_ser: .asciz "trial_spawner.ser.len40"
n_ts_serm:.asciz "trial_spawner.ser.magic"
n_ts_sers:.asciz "trial_spawner.ser.state1"
n_ts_serc0:.asciz "trial_spawner.ser.cooldown0"
n_ts_sera:.asciz "trial_spawner.ser.active179"
n_ts_sert:.asciz "trial_spawner.ser.total180"
n_ts_serp:.asciz "trial_spawner.ser.players2"
n_ts_sero:.asciz "trial_spawner.ser.ominous0"
n_ts_serr:.asciz "trial_spawner.ser.reserved0"
n_ts_serb1:.asciz "trial_spawner.ser.state4_0"
n_ts_serb2:.asciz "trial_spawner.ser.state0_nonzero_0"
n_ts_serb3:.asciz "trial_spawner.ser.active0_in_state1_0"
n_ts_serb4:.asciz "trial_spawner.ser.active_gt_total_0"
n_ts_serb5:.asciz "trial_spawner.ser.total_wrong_0"
n_ts_serb6:.asciz "trial_spawner.ser.ominous2_0"
n_ts_serb7:.asciz "trial_spawner.ser.players65_0"
n_ts_serb8:.asciz "trial_spawner.ser.state2_cool1_0"
n_ts_serb9:.asciz "trial_spawner.ser.state3_cool0_0"
n_ts_serb10:.asciz "trial_spawner.ser.state3_active1_0"
n_ts_den: .asciz "trial_spawner.deser.len39_0"
n_ts_dem: .asciz "trial_spawner.deser.bad_magic_0"
n_ts_de:  .asciz "trial_spawner.deser.ok"
n_ts_deeq:.asciz "trial_spawner.deser.equals1"
n_ts_deb1:.asciz "trial_spawner.deser.state4_0"
n_ts_deb2:.asciz "trial_spawner.deser.state0_nonzero_0"
n_ts_deb3:.asciz "trial_spawner.deser.active0_state1_0"
n_ts_deb4:.asciz "trial_spawner.deser.total_wrong_0"
n_ts_deb5:.asciz "trial_spawner.deser.ominous2_0"
n_ts_deb6:.asciz "trial_spawner.deser.state2_cool1_0"
n_ts_deb7:.asciz "trial_spawner.deser.state3_cool0_0"
n_ts_deb8:.asciz "trial_spawner.deser.players65_0"

# end_portal_frame
n_ef_cre: .asciz "end_portal_frame.create.nonnull"
n_ef_e0:  .asciz "end_portal_frame.has_eye.0"
n_ef_f0:  .asciz "end_portal_frame.get_facing.0"
n_ef_se2: .asciz "end_portal_frame.set_eye.2_0"
n_ef_se1: .asciz "end_portal_frame.set_eye.1_1"
n_ef_he1: .asciz "end_portal_frame.has_eye.1"
n_ef_ca1: .asciz "end_portal_frame.can_activate.1"
n_ef_se0: .asciz "end_portal_frame.set_eye.0_1"
n_ef_he0: .asciz "end_portal_frame.has_eye.0b"
n_ef_sf4: .asciz "end_portal_frame.set_facing.4_0"
n_ef_sf3: .asciz "end_portal_frame.set_facing.3_1"
n_ef_gf3: .asciz "end_portal_frame.get_facing.3"
n_ef_gn:  .asciz "end_portal_frame.get_facing.null_m1"
n_ef_can: .asciz "end_portal_frame.can_activate.null_0"
n_ef_cpn: .asciz "end_portal_frame.copy.null_0"
n_ef_cp:  .asciz "end_portal_frame.copy.ret1"
n_ef_eq:  .asciz "end_portal_frame.copy.equals1"
n_ef_eq0: .asciz "end_portal_frame.mutated.equals0"
n_ef_cp2: .asciz "end_portal_frame.copy.back_ret1"
n_ef_sern:.asciz "end_portal_frame.ser.null_0"
n_ef_serc:.asciz "end_portal_frame.ser.cap15_0"
n_ef_ser: .asciz "end_portal_frame.ser.len16"
n_ef_serm:.asciz "end_portal_frame.ser.magic"
n_ef_sere:.asciz "end_portal_frame.ser.eye0"
n_ef_serf:.asciz "end_portal_frame.ser.facing3"
n_ef_serr:.asciz "end_portal_frame.ser.reserved0"
n_ef_serb1:.asciz "end_portal_frame.ser.eye2_0"
n_ef_serb2:.asciz "end_portal_frame.ser.facing4_0"
n_ef_den: .asciz "end_portal_frame.deser.len15_0"
n_ef_dem: .asciz "end_portal_frame.deser.bad_magic_0"
n_ef_de:  .asciz "end_portal_frame.deser.ok"
n_ef_deeq:.asciz "end_portal_frame.deser.equals1"
n_ef_deb1:.asciz "end_portal_frame.deser.eye2_0"
n_ef_deb2:.asciz "end_portal_frame.deser.facing4_0"

# shield
n_sd_cre: .asciz "shield.create.nonnull"
n_sd_b0:  .asciz "shield.create.blocking0"
n_sd_d0:  .asciz "shield.create.disabled0"
n_sd_stop0:.asciz "shield.stop_block.not_blocking_0"
n_sd_start:.asciz "shield.start_block.ret1"
n_sd_b1:  .asciz "shield.is_blocking.1"
n_sd_start2:.asciz "shield.start_block.already_0"
n_sd_dis0:.asciz "shield.disable.0_0"
n_sd_dis201:.asciz "shield.disable.201_0"
n_sd_dis100:.asciz "shield.disable.100_1"
n_sd_b0b: .asciz "shield.disable.clears_blocking_0"
n_sd_d100:.asciz "shield.get_disabled.100"
n_sd_start3:.asciz "shield.start_block.while_disabled_0"
n_sd_tk99:.asciz "shield.tick.disabled99"
n_sd_d99:.asciz "shield.get_disabled.99"
n_sd_tk0: .asciz "shield.tick.to_zero_0"
n_sd_d0b: .asciz "shield.get_disabled.0"
n_sd_start4:.asciz "shield.start_block.after_disabled_1"
n_sd_stop:.asciz "shield.stop_block.ret1"
n_sd_b0c: .asciz "shield.stop_block.blocking0"
n_sd_tkidle:.asciz "shield.tick.idle_0"
n_sd_tkn: .asciz "shield.tick.null_m1"
n_sd_bn:  .asciz "shield.is_blocking.null_m1"
n_sd_dn:  .asciz "shield.get_disabled.null_m1"
n_sd_stn: .asciz "shield.start_block.null_0"
n_sd_dnull:.asciz "shield.disable.null_0"
n_sd_cpn: .asciz "shield.copy.null_0"
n_sd_cp:  .asciz "shield.copy.ret1"
n_sd_eq:  .asciz "shield.copy.equals1"
n_sd_eq0: .asciz "shield.mutated.equals0"
n_sd_cp2: .asciz "shield.copy.back_ret1"
n_sd_sern:.asciz "shield.ser.null_0"
n_sd_serc:.asciz "shield.ser.cap15_0"
n_sd_ser: .asciz "shield.ser.len16"
n_sd_serm:.asciz "shield.ser.magic"
n_sd_serb:.asciz "shield.ser.blocking0"
n_sd_serd:.asciz "shield.ser.disabled50"
n_sd_serr:.asciz "shield.ser.reserved0"
n_sd_serb1:.asciz "shield.ser.blocking2_0"
n_sd_serb2:.asciz "shield.ser.blocking_with_disabled_0"
n_sd_serb3:.asciz "shield.ser.disabled201_0"
n_sd_den: .asciz "shield.deser.len15_0"
n_sd_dem: .asciz "shield.deser.bad_magic_0"
n_sd_de:  .asciz "shield.deser.ok"
n_sd_deeq:.asciz "shield.deser.equals1"
n_sd_deb1:.asciz "shield.deser.blocking2_0"
n_sd_deb2:.asciz "shield.deser.blocking_with_disabled_0"
n_sd_deb3:.asciz "shield.deser.disabled201_0"
n_sd_clr: .asciz "shield.clear.resets"

# cocoa
n_co_cre: .asciz "cocoa.create.nonnull"
n_co_a0:  .asciz "cocoa.create.age0"
n_co_f0:  .asciz "cocoa.create.facing0"
n_co_sa3: .asciz "cocoa.set_age.3_0"
n_co_sa1: .asciz "cocoa.set_age.1_1"
n_co_ga1: .asciz "cocoa.get_age.1"
n_co_gr:  .asciz "cocoa.grow.ret1"
n_co_ga2: .asciz "cocoa.get_age.2"
n_co_gr0: .asciz "cocoa.grow.mature_0"
n_co_mat: .asciz "cocoa.is_mature.1"
n_co_sf4: .asciz "cocoa.set_facing.4_0"
n_co_sf2: .asciz "cocoa.set_facing.2_1"
n_co_gf2: .asciz "cocoa.get_facing.2"
n_co_gn:  .asciz "cocoa.get_facing.null_m1"
n_co_an:  .asciz "cocoa.get_age.null_m1"
n_co_matn:.asciz "cocoa.is_mature.null_0"
n_co_cpn: .asciz "cocoa.copy.null_0"
n_co_cp:  .asciz "cocoa.copy.ret1"
n_co_eq:  .asciz "cocoa.copy.equals1"
n_co_eq0: .asciz "cocoa.mutated.equals0"
n_co_cp2: .asciz "cocoa.copy.back_ret1"
n_co_sern:.asciz "cocoa.ser.null_0"
n_co_serc:.asciz "cocoa.ser.cap15_0"
n_co_ser: .asciz "cocoa.ser.len16"
n_co_serm:.asciz "cocoa.ser.magic"
n_co_sera:.asciz "cocoa.ser.age2"
n_co_serf:.asciz "cocoa.ser.facing2"
n_co_serr:.asciz "cocoa.ser.reserved0"
n_co_serb1:.asciz "cocoa.ser.age3_0"
n_co_serb2:.asciz "cocoa.ser.facing4_0"
n_co_den: .asciz "cocoa.deser.len15_0"
n_co_dem: .asciz "cocoa.deser.bad_magic_0"
n_co_de:  .asciz "cocoa.deser.ok"
n_co_deeq:.asciz "cocoa.deser.equals1"
n_co_deb1:.asciz "cocoa.deser.age3_0"
n_co_deb2:.asciz "cocoa.deser.facing4_0"
n_co_clr: .asciz "cocoa.clear.resets_age0"

.section .text

.type t16f_chk, @function
t16f_chk:
    jmp     rt_check_eq

.global selftest16f_main
.type selftest16f_main, @function
selftest16f_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ============================== trial_spawner ===============================
    call    trial_spawner_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ts_cre]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_get_state
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_st0]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_get_cooldown
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_c0]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_get_active_ticks
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_a0]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_get_total_ticks
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_t0]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_get_players
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_p0]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_get_ominous
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_o0]
    call    t16f_chk
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    call    trial_spawner_try_start
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_stnp]
    call    t16f_chk
    xor     edi, edi
    mov     esi, 1
    xor     edx, edx
    call    trial_spawner_try_start
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_stnul]
    call    t16f_chk
    mov     rdi, rbx
    mov     esi, 65
    xor     edx, edx
    call    trial_spawner_try_start
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_stp65]
    call    t16f_chk
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 2
    call    trial_spawner_try_start
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_ston2]
    call    t16f_chk
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 1
    call    trial_spawner_try_start
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ts_st1]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_get_state
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ts_s1]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_get_players
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_ts_p3]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_get_ominous
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ts_o1]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_get_total_ticks
    mov     edi, eax
    mov     esi, 270
    lea     rdx, [rip + n_ts_t270]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_get_active_ticks
    mov     edi, eax
    mov     esi, 270
    lea     rdx, [rip + n_ts_a270]
    call    t16f_chk
    mov     rdi, rbx
    mov     esi, 1
    xor     edx, edx
    call    trial_spawner_try_start
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_stdup]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_tk0]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_get_active_ticks
    mov     edi, eax
    mov     esi, 269
    lea     rdx, [rip + n_ts_a269]
    call    t16f_chk
    mov     dword ptr [rbx + 8], 1
    mov     rdi, rbx
    call    trial_spawner_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ts_tk1]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_get_state
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_ts_s2]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_get_active_ticks
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_a0b]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_finish_eject
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ts_fe]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_get_state
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_ts_s3]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_get_cooldown
    mov     edi, eax
    mov     esi, 300
    lea     rdx, [rip + n_ts_c300]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_finish_eject
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_fe2]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_tk2]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_get_cooldown
    mov     edi, eax
    mov     esi, 299
    lea     rdx, [rip + n_ts_c299]
    call    t16f_chk
    mov     dword ptr [rbx + 4], 1
    mov     rdi, rbx
    call    trial_spawner_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ts_tk3]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_get_state
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_s0b]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_get_players
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_p0b]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_get_total_ticks
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_t0b]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_tkidle]
    call    t16f_chk
    xor     edi, edi
    call    trial_spawner_tick
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ts_tkn]
    call    t16f_chk
    mov     rdi, rbx
    mov     esi, 2
    xor     edx, edx
    call    trial_spawner_try_start
    mov     rdi, rbx
    call    trial_spawner_reset
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ts_reset]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_get_state
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_rst0]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_get_players
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_rstp]
    call    t16f_chk
    xor     edi, edi
    call    trial_spawner_reset
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_resn]
    call    t16f_chk
    xor     edi, edi
    call    trial_spawner_get_state
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ts_gstn]
    call    t16f_chk
    xor     edi, edi
    call    trial_spawner_get_cooldown
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ts_gcn]
    call    t16f_chk
    xor     edi, edi
    call    trial_spawner_get_active_ticks
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ts_gan]
    call    t16f_chk
    xor     edi, edi
    call    trial_spawner_get_total_ticks
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ts_gtn]
    call    t16f_chk
    xor     edi, edi
    call    trial_spawner_get_players
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ts_gpn]
    call    t16f_chk
    xor     edi, edi
    call    trial_spawner_get_ominous
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ts_gon]
    call    t16f_chk
    # active state for copy/equals: try_start(2,0) -> active 180
    mov     rdi, rbx
    mov     esi, 2
    xor     edx, edx
    call    trial_spawner_try_start
    call    trial_spawner_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    trial_spawner_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_cpn]
    call    t16f_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    trial_spawner_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ts_cp]
    call    t16f_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    trial_spawner_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ts_eq]
    call    t16f_chk
    mov     rdi, rbx
    call    trial_spawner_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    trial_spawner_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_eq0]
    call    t16f_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    trial_spawner_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ts_cp2]
    call    t16f_chk
    xor     edi, edi
    mov     rsi, rbx
    call    trial_spawner_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_eqn]
    call    t16f_chk
    # serialize rbx state1 players2 total180 active179 ominous0
    xor     edi, edi
    lea     rsi, [rip + s16f_buf]
    mov     edx, 40
    call    trial_spawner_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_sern]
    call    t16f_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16f_buf]
    mov     edx, 39
    call    trial_spawner_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_serc]
    call    t16f_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16f_buf]
    mov     edx, 40
    call    trial_spawner_serialize
    mov     edi, eax
    mov     esi, 40
    lea     rdx, [rip + n_ts_ser]
    call    t16f_chk
    mov     edi, dword ptr [rip + s16f_buf]
    mov     esi, 0x31535254
    lea     rdx, [rip + n_ts_serm]
    call    t16f_chk
    mov     edi, dword ptr [rip + s16f_buf + 4]
    mov     esi, 1
    lea     rdx, [rip + n_ts_sers]
    call    t16f_chk
    mov     edi, dword ptr [rip + s16f_buf + 8]
    xor     esi, esi
    lea     rdx, [rip + n_ts_serc0]
    call    t16f_chk
    mov     edi, dword ptr [rip + s16f_buf + 12]
    mov     esi, 179
    lea     rdx, [rip + n_ts_sera]
    call    t16f_chk
    mov     edi, dword ptr [rip + s16f_buf + 16]
    mov     esi, 180
    lea     rdx, [rip + n_ts_sert]
    call    t16f_chk
    mov     edi, dword ptr [rip + s16f_buf + 20]
    mov     esi, 2
    lea     rdx, [rip + n_ts_serp]
    call    t16f_chk
    mov     edi, dword ptr [rip + s16f_buf + 24]
    xor     esi, esi
    lea     rdx, [rip + n_ts_sero]
    call    t16f_chk
    mov     edi, dword ptr [rip + s16f_buf + 28]
    xor     esi, esi
    lea     rdx, [rip + n_ts_serr]
    call    t16f_chk
    mov     edi, dword ptr [rip + s16f_buf + 36]
    xor     esi, esi
    lea     rdx, [rip + n_ts_serr]
    call    t16f_chk
    # invalid serialize via r13
    call    trial_spawner_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    trial_spawner_copy
    mov     dword ptr [r13 + 0], 4
    mov     rdi, r13
    lea     rsi, [rip + s16f_buf2]
    mov     edx, 40
    call    trial_spawner_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_serb1]
    call    t16f_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    trial_spawner_copy
    mov     dword ptr [r13 + 0], 0
    mov     rdi, r13
    lea     rsi, [rip + s16f_buf2]
    mov     edx, 40
    call    trial_spawner_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_serb2]
    call    t16f_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    trial_spawner_copy
    mov     dword ptr [r13 + 8], 0
    mov     rdi, r13
    lea     rsi, [rip + s16f_buf2]
    mov     edx, 40
    call    trial_spawner_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_serb3]
    call    t16f_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    trial_spawner_copy
    mov     dword ptr [r13 + 8], 181
    mov     rdi, r13
    lea     rsi, [rip + s16f_buf2]
    mov     edx, 40
    call    trial_spawner_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_serb4]
    call    t16f_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    trial_spawner_copy
    mov     dword ptr [r13 + 12], 181
    mov     rdi, r13
    lea     rsi, [rip + s16f_buf2]
    mov     edx, 40
    call    trial_spawner_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_serb5]
    call    t16f_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    trial_spawner_copy
    mov     dword ptr [r13 + 20], 2
    mov     rdi, r13
    lea     rsi, [rip + s16f_buf2]
    mov     edx, 40
    call    trial_spawner_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_serb6]
    call    t16f_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    trial_spawner_copy
    mov     dword ptr [r13 + 16], 65
    mov     dword ptr [r13 + 12], 5850
    mov     rdi, r13
    lea     rsi, [rip + s16f_buf2]
    mov     edx, 40
    call    trial_spawner_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_serb7]
    call    t16f_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    trial_spawner_copy
    mov     dword ptr [r13 + 0], 2
    mov     dword ptr [r13 + 8], 0
    mov     dword ptr [r13 + 4], 1
    mov     rdi, r13
    lea     rsi, [rip + s16f_buf2]
    mov     edx, 40
    call    trial_spawner_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_serb8]
    call    t16f_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    trial_spawner_copy
    mov     dword ptr [r13 + 0], 3
    mov     dword ptr [r13 + 8], 0
    mov     dword ptr [r13 + 4], 0
    mov     rdi, r13
    lea     rsi, [rip + s16f_buf2]
    mov     edx, 40
    call    trial_spawner_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_serb9]
    call    t16f_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    trial_spawner_copy
    mov     dword ptr [r13 + 0], 3
    mov     dword ptr [r13 + 8], 1
    mov     dword ptr [r13 + 4], 10
    mov     rdi, r13
    lea     rsi, [rip + s16f_buf2]
    mov     edx, 40
    call    trial_spawner_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ts_serb10]
    call    t16f_chk
    # deser
    lea     rdi, [rip + s16f_buf]
    mov     esi, 39
    call    trial_spawner_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ts_den]
    call    t16f_chk
    lea     rdi, [rip + s16f_buf2]
    lea     rsi, [rip + s16f_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     dword ptr [rip + s16f_buf2], 0x31535255
    lea     rdi, [rip + s16f_buf2]
    mov     esi, 40
    call    trial_spawner_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ts_dem]
    call    t16f_chk
    lea     rdi, [rip + s16f_buf]
    mov     esi, 40
    call    trial_spawner_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ts_de]
    call    t16f_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    trial_spawner_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ts_deeq]
    call    t16f_chk
    lea     rdi, [rip + s16f_buf2]
    lea     rsi, [rip + s16f_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     dword ptr [rip + s16f_buf2 + 4], 4
    lea     rdi, [rip + s16f_buf2]
    mov     esi, 40
    call    trial_spawner_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ts_deb1]
    call    t16f_chk
    lea     rdi, [rip + s16f_buf2]
    lea     rsi, [rip + s16f_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     dword ptr [rip + s16f_buf2 + 4], 0
    lea     rdi, [rip + s16f_buf2]
    mov     esi, 40
    call    trial_spawner_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ts_deb2]
    call    t16f_chk
    lea     rdi, [rip + s16f_buf2]
    lea     rsi, [rip + s16f_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     dword ptr [rip + s16f_buf2 + 12], 0
    lea     rdi, [rip + s16f_buf2]
    mov     esi, 40
    call    trial_spawner_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ts_deb3]
    call    t16f_chk
    lea     rdi, [rip + s16f_buf2]
    lea     rsi, [rip + s16f_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     dword ptr [rip + s16f_buf2 + 16], 181
    lea     rdi, [rip + s16f_buf2]
    mov     esi, 40
    call    trial_spawner_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ts_deb4]
    call    t16f_chk
    lea     rdi, [rip + s16f_buf2]
    lea     rsi, [rip + s16f_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     dword ptr [rip + s16f_buf2 + 24], 2
    lea     rdi, [rip + s16f_buf2]
    mov     esi, 40
    call    trial_spawner_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ts_deb5]
    call    t16f_chk
    lea     rdi, [rip + s16f_buf2]
    lea     rsi, [rip + s16f_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     dword ptr [rip + s16f_buf2 + 4], 2
    mov     dword ptr [rip + s16f_buf2 + 8], 1
    mov     dword ptr [rip + s16f_buf2 + 12], 0
    lea     rdi, [rip + s16f_buf2]
    mov     esi, 40
    call    trial_spawner_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ts_deb6]
    call    t16f_chk
    lea     rdi, [rip + s16f_buf2]
    lea     rsi, [rip + s16f_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     dword ptr [rip + s16f_buf2 + 4], 3
    mov     dword ptr [rip + s16f_buf2 + 8], 0
    mov     dword ptr [rip + s16f_buf2 + 12], 0
    lea     rdi, [rip + s16f_buf2]
    mov     esi, 40
    call    trial_spawner_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ts_deb7]
    call    t16f_chk
    lea     rdi, [rip + s16f_buf2]
    lea     rsi, [rip + s16f_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     dword ptr [rip + s16f_buf2 + 20], 65
    lea     rdi, [rip + s16f_buf2]
    mov     esi, 40
    call    trial_spawner_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ts_deb8]
    call    t16f_chk

# ============================== end_portal_frame ===========================
    call    end_portal_frame_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ef_cre]
    call    t16f_chk
    mov     rdi, rbx
    call    end_portal_frame_has_eye
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ef_e0]
    call    t16f_chk
    mov     rdi, rbx
    call    end_portal_frame_get_facing
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ef_f0]
    call    t16f_chk
    mov     rdi, rbx
    mov     esi, 2
    call    end_portal_frame_set_eye
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ef_se2]
    call    t16f_chk
    mov     rdi, rbx
    mov     esi, 1
    call    end_portal_frame_set_eye
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ef_se1]
    call    t16f_chk
    mov     rdi, rbx
    call    end_portal_frame_has_eye
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ef_he1]
    call    t16f_chk
    mov     rdi, rbx
    call    end_portal_frame_can_activate
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ef_ca1]
    call    t16f_chk
    mov     rdi, rbx
    xor     esi, esi
    call    end_portal_frame_set_eye
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ef_se0]
    call    t16f_chk
    mov     rdi, rbx
    call    end_portal_frame_has_eye
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ef_he0]
    call    t16f_chk
    mov     rdi, rbx
    mov     esi, 4
    call    end_portal_frame_set_facing
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ef_sf4]
    call    t16f_chk
    mov     rdi, rbx
    mov     esi, 3
    call    end_portal_frame_set_facing
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ef_sf3]
    call    t16f_chk
    mov     rdi, rbx
    call    end_portal_frame_get_facing
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_ef_gf3]
    call    t16f_chk
    xor     edi, edi
    call    end_portal_frame_get_facing
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ef_gn]
    call    t16f_chk
    xor     edi, edi
    call    end_portal_frame_can_activate
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ef_can]
    call    t16f_chk
    call    end_portal_frame_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    end_portal_frame_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ef_cpn]
    call    t16f_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    end_portal_frame_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ef_cp]
    call    t16f_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    end_portal_frame_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ef_eq]
    call    t16f_chk
    mov     rdi, r12
    mov     esi, 2
    call    end_portal_frame_set_facing
    mov     rdi, r12
    mov     rsi, rbx
    call    end_portal_frame_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ef_eq0]
    call    t16f_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    end_portal_frame_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ef_cp2]
    call    t16f_chk
    # serialize rbx eye0 facing3
    xor     edi, edi
    lea     rsi, [rip + s16f_buf]
    mov     edx, 16
    call    end_portal_frame_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ef_sern]
    call    t16f_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16f_buf]
    mov     edx, 15
    call    end_portal_frame_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ef_serc]
    call    t16f_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16f_buf]
    mov     edx, 16
    call    end_portal_frame_serialize
    mov     edi, eax
    mov     esi, 16
    lea     rdx, [rip + n_ef_ser]
    call    t16f_chk
    mov     edi, dword ptr [rip + s16f_buf]
    mov     esi, 0x31465045
    lea     rdx, [rip + n_ef_serm]
    call    t16f_chk
    mov     edi, dword ptr [rip + s16f_buf + 4]
    xor     esi, esi
    lea     rdx, [rip + n_ef_sere]
    call    t16f_chk
    mov     edi, dword ptr [rip + s16f_buf + 8]
    mov     esi, 3
    lea     rdx, [rip + n_ef_serf]
    call    t16f_chk
    mov     edi, dword ptr [rip + s16f_buf + 12]
    xor     esi, esi
    lea     rdx, [rip + n_ef_serr]
    call    t16f_chk
    call    end_portal_frame_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    end_portal_frame_copy
    mov     dword ptr [r13 + 0], 2
    mov     rdi, r13
    lea     rsi, [rip + s16f_buf2]
    mov     edx, 16
    call    end_portal_frame_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ef_serb1]
    call    t16f_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    end_portal_frame_copy
    mov     dword ptr [r13 + 4], 4
    mov     rdi, r13
    lea     rsi, [rip + s16f_buf2]
    mov     edx, 16
    call    end_portal_frame_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ef_serb2]
    call    t16f_chk
    lea     rdi, [rip + s16f_buf]
    mov     esi, 15
    call    end_portal_frame_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ef_den]
    call    t16f_chk
    lea     rdi, [rip + s16f_buf2]
    lea     rsi, [rip + s16f_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16f_buf2], 0x31465046
    lea     rdi, [rip + s16f_buf2]
    mov     esi, 16
    call    end_portal_frame_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ef_dem]
    call    t16f_chk
    lea     rdi, [rip + s16f_buf]
    mov     esi, 16
    call    end_portal_frame_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ef_de]
    call    t16f_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    end_portal_frame_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ef_deeq]
    call    t16f_chk
    lea     rdi, [rip + s16f_buf2]
    lea     rsi, [rip + s16f_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16f_buf2 + 4], 2
    lea     rdi, [rip + s16f_buf2]
    mov     esi, 16
    call    end_portal_frame_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ef_deb1]
    call    t16f_chk
    lea     rdi, [rip + s16f_buf2]
    lea     rsi, [rip + s16f_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16f_buf2 + 8], 4
    lea     rdi, [rip + s16f_buf2]
    mov     esi, 16
    call    end_portal_frame_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ef_deb2]
    call    t16f_chk

# ================================== shield =================================
    call    shield_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sd_cre]
    call    t16f_chk
    mov     rdi, rbx
    call    shield_is_blocking
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sd_b0]
    call    t16f_chk
    mov     rdi, rbx
    call    shield_get_disabled
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sd_d0]
    call    t16f_chk
    mov     rdi, rbx
    call    shield_stop_block
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sd_stop0]
    call    t16f_chk
    mov     rdi, rbx
    call    shield_start_block
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sd_start]
    call    t16f_chk
    mov     rdi, rbx
    call    shield_is_blocking
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sd_b1]
    call    t16f_chk
    mov     rdi, rbx
    call    shield_start_block
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sd_start2]
    call    t16f_chk
    mov     rdi, rbx
    xor     esi, esi
    call    shield_disable
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sd_dis0]
    call    t16f_chk
    mov     rdi, rbx
    mov     esi, 201
    call    shield_disable
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sd_dis201]
    call    t16f_chk
    mov     rdi, rbx
    mov     esi, 100
    call    shield_disable
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sd_dis100]
    call    t16f_chk
    mov     rdi, rbx
    call    shield_is_blocking
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sd_b0b]
    call    t16f_chk
    mov     rdi, rbx
    call    shield_get_disabled
    mov     edi, eax
    mov     esi, 100
    lea     rdx, [rip + n_sd_d100]
    call    t16f_chk
    mov     rdi, rbx
    call    shield_start_block
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sd_start3]
    call    t16f_chk
    mov     rdi, rbx
    call    shield_tick
    mov     edi, eax
    mov     esi, 99
    lea     rdx, [rip + n_sd_tk99]
    call    t16f_chk
    mov     rdi, rbx
    call    shield_get_disabled
    mov     edi, eax
    mov     esi, 99
    lea     rdx, [rip + n_sd_d99]
    call    t16f_chk
    mov     dword ptr [rbx + 4], 1
    mov     rdi, rbx
    call    shield_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sd_tk0]
    call    t16f_chk
    mov     rdi, rbx
    call    shield_get_disabled
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sd_d0b]
    call    t16f_chk
    mov     rdi, rbx
    call    shield_start_block
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sd_start4]
    call    t16f_chk
    mov     rdi, rbx
    call    shield_stop_block
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sd_stop]
    call    t16f_chk
    mov     rdi, rbx
    call    shield_is_blocking
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sd_b0c]
    call    t16f_chk
    mov     rdi, rbx
    call    shield_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sd_tkidle]
    call    t16f_chk
    xor     edi, edi
    call    shield_tick
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_sd_tkn]
    call    t16f_chk
    xor     edi, edi
    call    shield_is_blocking
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_sd_bn]
    call    t16f_chk
    xor     edi, edi
    call    shield_get_disabled
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_sd_dn]
    call    t16f_chk
    xor     edi, edi
    call    shield_start_block
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sd_stn]
    call    t16f_chk
    xor     edi, edi
    mov     esi, 10
    call    shield_disable
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sd_dnull]
    call    t16f_chk
    call    shield_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    shield_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sd_cpn]
    call    t16f_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    shield_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sd_cp]
    call    t16f_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    shield_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sd_eq]
    call    t16f_chk
    mov     rdi, r12
    call    shield_start_block
    mov     rdi, r12
    mov     rsi, rbx
    call    shield_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sd_eq0]
    call    t16f_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    shield_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sd_cp2]
    call    t16f_chk
    # serialize rbx idle disabled50
    mov     rdi, rbx
    mov     esi, 50
    call    shield_disable
    xor     edi, edi
    lea     rsi, [rip + s16f_buf]
    mov     edx, 16
    call    shield_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sd_sern]
    call    t16f_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16f_buf]
    mov     edx, 15
    call    shield_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sd_serc]
    call    t16f_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16f_buf]
    mov     edx, 16
    call    shield_serialize
    mov     edi, eax
    mov     esi, 16
    lea     rdx, [rip + n_sd_ser]
    call    t16f_chk
    mov     edi, dword ptr [rip + s16f_buf]
    mov     esi, 0x31444853
    lea     rdx, [rip + n_sd_serm]
    call    t16f_chk
    mov     edi, dword ptr [rip + s16f_buf + 4]
    xor     esi, esi
    lea     rdx, [rip + n_sd_serb]
    call    t16f_chk
    mov     edi, dword ptr [rip + s16f_buf + 8]
    mov     esi, 50
    lea     rdx, [rip + n_sd_serd]
    call    t16f_chk
    mov     edi, dword ptr [rip + s16f_buf + 12]
    xor     esi, esi
    lea     rdx, [rip + n_sd_serr]
    call    t16f_chk
    call    shield_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    shield_copy
    mov     dword ptr [r13 + 0], 2
    mov     rdi, r13
    lea     rsi, [rip + s16f_buf2]
    mov     edx, 16
    call    shield_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sd_serb1]
    call    t16f_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    shield_copy
    mov     dword ptr [r13 + 0], 1
    mov     rdi, r13
    lea     rsi, [rip + s16f_buf2]
    mov     edx, 16
    call    shield_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sd_serb2]
    call    t16f_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    shield_copy
    mov     dword ptr [r13 + 4], 201
    mov     rdi, r13
    lea     rsi, [rip + s16f_buf2]
    mov     edx, 16
    call    shield_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sd_serb3]
    call    t16f_chk
    lea     rdi, [rip + s16f_buf]
    mov     esi, 15
    call    shield_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sd_den]
    call    t16f_chk
    lea     rdi, [rip + s16f_buf2]
    lea     rsi, [rip + s16f_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16f_buf2], 0x31444854
    lea     rdi, [rip + s16f_buf2]
    mov     esi, 16
    call    shield_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sd_dem]
    call    t16f_chk
    lea     rdi, [rip + s16f_buf]
    mov     esi, 16
    call    shield_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sd_de]
    call    t16f_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    shield_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sd_deeq]
    call    t16f_chk
    lea     rdi, [rip + s16f_buf2]
    lea     rsi, [rip + s16f_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16f_buf2 + 4], 2
    lea     rdi, [rip + s16f_buf2]
    mov     esi, 16
    call    shield_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sd_deb1]
    call    t16f_chk
    lea     rdi, [rip + s16f_buf2]
    lea     rsi, [rip + s16f_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16f_buf2 + 4], 1
    lea     rdi, [rip + s16f_buf2]
    mov     esi, 16
    call    shield_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sd_deb2]
    call    t16f_chk
    lea     rdi, [rip + s16f_buf2]
    lea     rsi, [rip + s16f_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16f_buf2 + 8], 201
    lea     rdi, [rip + s16f_buf2]
    mov     esi, 16
    call    shield_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sd_deb3]
    call    t16f_chk
    mov     rdi, rbx
    call    shield_clear
    mov     rdi, rbx
    call    shield_get_disabled
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sd_clr]
    call    t16f_chk

# ================================== cocoa ==================================
    call    cocoa_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_co_cre]
    call    t16f_chk
    mov     rdi, rbx
    call    cocoa_get_age
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_co_a0]
    call    t16f_chk
    mov     rdi, rbx
    call    cocoa_get_facing
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_co_f0]
    call    t16f_chk
    mov     rdi, rbx
    mov     esi, 3
    call    cocoa_set_age
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_co_sa3]
    call    t16f_chk
    mov     rdi, rbx
    mov     esi, 1
    call    cocoa_set_age
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_co_sa1]
    call    t16f_chk
    mov     rdi, rbx
    call    cocoa_get_age
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_co_ga1]
    call    t16f_chk
    mov     rdi, rbx
    call    cocoa_grow
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_co_gr]
    call    t16f_chk
    mov     rdi, rbx
    call    cocoa_get_age
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_co_ga2]
    call    t16f_chk
    mov     rdi, rbx
    call    cocoa_grow
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_co_gr0]
    call    t16f_chk
    mov     rdi, rbx
    call    cocoa_is_mature
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_co_mat]
    call    t16f_chk
    mov     rdi, rbx
    mov     esi, 4
    call    cocoa_set_facing
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_co_sf4]
    call    t16f_chk
    mov     rdi, rbx
    mov     esi, 2
    call    cocoa_set_facing
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_co_sf2]
    call    t16f_chk
    mov     rdi, rbx
    call    cocoa_get_facing
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_co_gf2]
    call    t16f_chk
    xor     edi, edi
    call    cocoa_get_facing
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_co_gn]
    call    t16f_chk
    xor     edi, edi
    call    cocoa_get_age
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_co_an]
    call    t16f_chk
    xor     edi, edi
    call    cocoa_is_mature
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_co_matn]
    call    t16f_chk
    call    cocoa_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    cocoa_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_co_cpn]
    call    t16f_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    cocoa_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_co_cp]
    call    t16f_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    cocoa_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_co_eq]
    call    t16f_chk
    mov     rdi, r12
    mov     esi, 3
    call    cocoa_set_facing
    mov     rdi, r12
    mov     rsi, rbx
    call    cocoa_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_co_eq0]
    call    t16f_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    cocoa_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_co_cp2]
    call    t16f_chk
    xor     edi, edi
    lea     rsi, [rip + s16f_buf]
    mov     edx, 16
    call    cocoa_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_co_sern]
    call    t16f_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16f_buf]
    mov     edx, 15
    call    cocoa_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_co_serc]
    call    t16f_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16f_buf]
    mov     edx, 16
    call    cocoa_serialize
    mov     edi, eax
    mov     esi, 16
    lea     rdx, [rip + n_co_ser]
    call    t16f_chk
    mov     edi, dword ptr [rip + s16f_buf]
    mov     esi, 0x31434F43
    lea     rdx, [rip + n_co_serm]
    call    t16f_chk
    mov     edi, dword ptr [rip + s16f_buf + 4]
    mov     esi, 2
    lea     rdx, [rip + n_co_sera]
    call    t16f_chk
    mov     edi, dword ptr [rip + s16f_buf + 8]
    mov     esi, 2
    lea     rdx, [rip + n_co_serf]
    call    t16f_chk
    mov     edi, dword ptr [rip + s16f_buf + 12]
    xor     esi, esi
    lea     rdx, [rip + n_co_serr]
    call    t16f_chk
    call    cocoa_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    cocoa_copy
    mov     dword ptr [r13 + 0], 3
    mov     rdi, r13
    lea     rsi, [rip + s16f_buf2]
    mov     edx, 16
    call    cocoa_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_co_serb1]
    call    t16f_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    cocoa_copy
    mov     dword ptr [r13 + 4], 4
    mov     rdi, r13
    lea     rsi, [rip + s16f_buf2]
    mov     edx, 16
    call    cocoa_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_co_serb2]
    call    t16f_chk
    lea     rdi, [rip + s16f_buf]
    mov     esi, 15
    call    cocoa_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_co_den]
    call    t16f_chk
    lea     rdi, [rip + s16f_buf2]
    lea     rsi, [rip + s16f_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16f_buf2], 0x31434F44
    lea     rdi, [rip + s16f_buf2]
    mov     esi, 16
    call    cocoa_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_co_dem]
    call    t16f_chk
    lea     rdi, [rip + s16f_buf]
    mov     esi, 16
    call    cocoa_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_co_de]
    call    t16f_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    cocoa_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_co_deeq]
    call    t16f_chk
    lea     rdi, [rip + s16f_buf2]
    lea     rsi, [rip + s16f_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16f_buf2 + 4], 3
    lea     rdi, [rip + s16f_buf2]
    mov     esi, 16
    call    cocoa_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_co_deb1]
    call    t16f_chk
    lea     rdi, [rip + s16f_buf2]
    lea     rsi, [rip + s16f_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16f_buf2 + 8], 4
    lea     rdi, [rip + s16f_buf2]
    mov     esi, 16
    call    cocoa_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_co_deb2]
    call    t16f_chk
    mov     rdi, rbx
    call    cocoa_clear
    mov     rdi, rbx
    call    cocoa_get_age
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_co_clr]
    call    t16f_chk

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
