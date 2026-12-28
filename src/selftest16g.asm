.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 16 batch G selftests: portal_cooldown, sleep_state, dragon_fight, end_crystal
# ---------------------------------------------------------------------------

.section .bss
.align 16
s16g_buf:  .skip 64
s16g_buf2: .skip 64

.section .rodata
# portal_cooldown
n_pc_cre: .asciz "portal_cooldown.create.nonnull"
n_pc_rdy0:.asciz "portal_cooldown.create.ready1"
n_pc_g0:  .asciz "portal_cooldown.get.0"
n_pc_s301:.asciz "portal_cooldown.set.301_0"
n_pc_s300:.asciz "portal_cooldown.set.300_1"
n_pc_g300:.asciz "portal_cooldown.get.300"
n_pc_rdy1:.asciz "portal_cooldown.set.ready0"
n_pc_t299:.asciz "portal_cooldown.tick.299"
n_pc_g299:.asciz "portal_cooldown.get.299"
n_pc_s1:  .asciz "portal_cooldown.set.1_1"
n_pc_t0:  .asciz "portal_cooldown.tick.0"
n_pc_rdy2:.asciz "portal_cooldown.tick.ready1"
n_pc_tn:  .asciz "portal_cooldown.tick.null_m1"
n_pc_gn:  .asciz "portal_cooldown.get.null_m1"
n_pc_irn: .asciz "portal_cooldown.is_ready.null_0"
n_pc_rst: .asciz "portal_cooldown.reset.1"
n_pc_rn:  .asciz "portal_cooldown.reset.null_0"
n_pc_sn:  .asciz "portal_cooldown.set.null_0"
n_pc_cpn: .asciz "portal_cooldown.copy.null_0"
n_pc_cp:  .asciz "portal_cooldown.copy.1"
n_pc_eq:  .asciz "portal_cooldown.copy.equals1"
n_pc_eq0: .asciz "portal_cooldown.mutated.equals0"
n_pc_cp2: .asciz "portal_cooldown.copy.restore1"
n_pc_sern:.asciz "portal_cooldown.ser.null_0"
n_pc_serc:.asciz "portal_cooldown.ser.cap15_0"
n_pc_ser: .asciz "portal_cooldown.ser.len16"
n_pc_serm:.asciz "portal_cooldown.ser.magic"
n_pc_sercd:.asciz "portal_cooldown.ser.cooldown77"
n_pc_serr:.asciz "portal_cooldown.ser.reserved0"
n_pc_serb:.asciz "portal_cooldown.ser.cooldown301_0"
n_pc_den: .asciz "portal_cooldown.deser.len15_0"
n_pc_dem: .asciz "portal_cooldown.deser.bad_magic_0"
n_pc_de:  .asciz "portal_cooldown.deser.ok"
n_pc_deeq:.asciz "portal_cooldown.deser.equals1"
n_pc_deb: .asciz "portal_cooldown.deser.cooldown301_0"
n_pc_clr: .asciz "portal_cooldown.clear.resets"

# sleep_state
n_sl_cre: .asciz "sleep_state.create.nonnull"
n_sl_s0:  .asciz "sleep_state.create.sleeping0"
n_sl_t0:  .asciz "sleep_state.create.ticks0"
n_sl_d0:  .asciz "sleep_state.create.deep0"
n_sl_sp0: .asciz "sleep_state.stop.awake_0"
n_sl_st:  .asciz "sleep_state.start.1"
n_sl_s1:  .asciz "sleep_state.start.sleeping1"
n_sl_st2: .asciz "sleep_state.start.again_0"
n_sl_tk0: .asciz "sleep_state.tick.no_deep_0"
n_sl_t99: .asciz "sleep_state.tick.ticks99"
n_sl_tk1: .asciz "sleep_state.tick.enter_deep_1"
n_sl_d1:  .asciz "sleep_state.enter_deep.deep1"
n_sl_t100:.asciz "sleep_state.tick.ticks100"
n_sl_tk2: .asciz "sleep_state.tick.deeper_0"
n_sl_tkn: .asciz "sleep_state.tick.null_m1"
n_sl_sp:  .asciz "sleep_state.stop.1"
n_sl_s0b: .asciz "sleep_state.stop.sleeping0"
n_sl_t0b: .asciz "sleep_state.stop.ticks0"
n_sl_d0b: .asciz "sleep_state.stop.deep0"
n_sl_tka: .asciz "sleep_state.tick.awake_0"
n_sl_isn: .asciz "sleep_state.is_sleeping.null_0"
n_sl_tn:  .asciz "sleep_state.get_ticks.null_m1"
n_sl_dn:  .asciz "sleep_state.is_deep.null_0"
n_sl_stn: .asciz "sleep_state.start.null_0"
n_sl_spn: .asciz "sleep_state.stop.null_0"
n_sl_cpn: .asciz "sleep_state.copy.null_0"
n_sl_cp:  .asciz "sleep_state.copy.1"
n_sl_eq:  .asciz "sleep_state.copy.equals1"
n_sl_eq0: .asciz "sleep_state.mutated.equals0"
n_sl_cp2: .asciz "sleep_state.copy.restore1"
n_sl_sern:.asciz "sleep_state.ser.null_0"
n_sl_serc:.asciz "sleep_state.ser.cap23_0"
n_sl_ser: .asciz "sleep_state.ser.len24"
n_sl_serm:.asciz "sleep_state.ser.magic"
n_sl_sers:.asciz "sleep_state.ser.sleeping1"
n_sl_sert:.asciz "sleep_state.ser.ticks105"
n_sl_serd:.asciz "sleep_state.ser.deep1"
n_sl_serr:.asciz "sleep_state.ser.reserved0"
n_sl_serb1:.asciz "sleep_state.ser.awake_nonzero_0"
n_sl_serb2:.asciz "sleep_state.ser.deep_before100_0"
n_sl_serb3:.asciz "sleep_state.ser.no_deep_after100_0"
n_sl_serb4:.asciz "sleep_state.ser.ticks111_0"
n_sl_den: .asciz "sleep_state.deser.len23_0"
n_sl_dem: .asciz "sleep_state.deser.bad_magic_0"
n_sl_de:  .asciz "sleep_state.deser.ok"
n_sl_deeq:.asciz "sleep_state.deser.equals1"
n_sl_deb1:.asciz "sleep_state.deser.awake_nonzero_0"
n_sl_deb2:.asciz "sleep_state.deser.deep_before100_0"
n_sl_deb3:.asciz "sleep_state.deser.ticks111_0"
n_sl_clr: .asciz "sleep_state.clear.resets"

# dragon_fight
n_df_cre: .asciz "dragon_fight.create.nonnull"
n_df_p0:  .asciz "dragon_fight.create.phase0"
n_df_h200:.asciz "dragon_fight.create.health200"
n_df_c10: .asciz "dragon_fight.create.crystals10"
n_df_t0:  .asciz "dragon_fight.create.ticks0"
n_df_alive:.asciz "dragon_fight.create.alive1"
n_df_sp6: .asciz "dragon_fight.set_phase.6_0"
n_df_sp2: .asciz "dragon_fight.set_phase.2_1"
n_df_p2:  .asciz "dragon_fight.set_phase.phase2"
n_df_d100:.asciz "dragon_fight.damage.100_0"
n_df_h100:.asciz "dragon_fight.damage.health100"
n_df_d0:  .asciz "dragon_fight.damage.0_0"
n_df_dn:  .asciz "dragon_fight.damage.null_m1"
n_df_d99:.asciz "dragon_fight.damage.99_0"
n_df_h1:  .asciz "dragon_fight.damage.health1"
n_df_d1:  .asciz "dragon_fight.damage.1_kill1"
n_df_h0:  .asciz "dragon_fight.kill.health0"
n_df_p5:  .asciz "dragon_fight.kill.phase5"
n_df_al0: .asciz "dragon_fight.kill.alive0"
n_df_dd:  .asciz "dragon_fight.damage.dead_0"
n_df_sp3: .asciz "dragon_fight.set_phase.dead_other_0"
n_df_sp5: .asciz "dragon_fight.set_phase.dead5_1"
n_df_tkdead:.asciz "dragon_fight.tick.dead_0"
n_df_cd:  .asciz "dragon_fight.crystal.destroyed1"
n_df_c9:  .asciz "dragon_fight.crystal.crystals9"
n_df_sc11:.asciz "dragon_fight.set_crystals.11_0"
n_df_sc0: .asciz "dragon_fight.set_crystals.0_1"
n_df_cd0: .asciz "dragon_fight.crystal.empty_0"
n_df_sc10:.asciz "dragon_fight.set_crystals.10_1"
n_df_cdn: .asciz "dragon_fight.crystal.null_0"
n_df_gn:  .asciz "dragon_fight.gets.null_m1"
n_df_gn2: .asciz "dragon_fight.gets.null_m1_b"
n_df_spn: .asciz "dragon_fight.set_phase.null_0"
n_df_cpn: .asciz "dragon_fight.copy.null_0"
n_df_cp:  .asciz "dragon_fight.copy.1"
n_df_eq:  .asciz "dragon_fight.copy.equals1"
n_df_eq0: .asciz "dragon_fight.mutated.equals0"
n_df_cp2: .asciz "dragon_fight.copy.restore1"
n_df_sern:.asciz "dragon_fight.ser.null_0"
n_df_serc:.asciz "dragon_fight.ser.cap31_0"
n_df_ser: .asciz "dragon_fight.ser.len32"
n_df_serm:.asciz "dragon_fight.ser.magic"
n_df_serp:.asciz "dragon_fight.ser.phase1"
n_df_serh:.asciz "dragon_fight.ser.health150"
n_df_sercr:.asciz "dragon_fight.ser.crystals7"
n_df_sert:.asciz "dragon_fight.ser.ticks5"
n_df_serb1:.asciz "dragon_fight.ser.phase6_0"
n_df_serb2:.asciz "dragon_fight.ser.alive_health0_0"
n_df_serb3:.asciz "dragon_fight.ser.dead_health1_0"
n_df_serb4:.asciz "dragon_fight.ser.crystals11_0"
n_df_serb5:.asciz "dragon_fight.ser.ticks_gt_max_0"
n_df_den: .asciz "dragon_fight.deser.len31_0"
n_df_dem: .asciz "dragon_fight.deser.bad_magic_0"
n_df_de:  .asciz "dragon_fight.deser.ok"
n_df_deeq:.asciz "dragon_fight.deser.equals1"
n_df_deb1:.asciz "dragon_fight.deser.phase6_0"
n_df_deb2:.asciz "dragon_fight.deser.alive_health0_0"
n_df_deb3:.asciz "dragon_fight.deser.dead_health1_0"
n_df_deb4:.asciz "dragon_fight.deser.crystals11_0"
n_df_clr: .asciz "dragon_fight.clear.resets"

# end_crystal
n_ec_cre: .asciz "end_crystal.create.nonnull"
n_ec_cr0: .asciz "end_crystal.create.flags4_null"
n_ec_x:   .asciz "end_crystal.get_x.-123"
n_ec_y:   .asciz "end_crystal.get_y.456"
n_ec_z:   .asciz "end_crystal.get_z.-789"
n_ec_fl:  .asciz "end_crystal.get_flags.1"
n_ec_sb1: .asciz "end_crystal.show_bottom.1"
n_ec_bm0: .asciz "end_crystal.has_beam.0"
n_ec_sf1: .asciz "end_crystal.set_flag.beam1_1"
n_ec_bm1: .asciz "end_crystal.has_beam.1"
n_ec_sf2: .asciz "end_crystal.set_flag.bit2_0"
n_ec_sf3: .asciz "end_crystal.set_flag.val2_0"
n_ec_sf4: .asciz "end_crystal.set_flag.bit1_val0_1"
n_ec_bm0b:.asciz "end_crystal.has_beam.0b"
n_ec_gfn: .asciz "end_crystal.get_flag.null_m1"
n_ec_gx:  .asciz "end_crystal.get_x.null_m1"
n_ec_gy:  .asciz "end_crystal.get_y.null_m1"
n_ec_gz:  .asciz "end_crystal.get_z.null_m1"
n_ec_gfl: .asciz "end_crystal.get_flags.null_m1"
n_ec_sfn: .asciz "end_crystal.set_flag.null_0"
n_ec_cpn: .asciz "end_crystal.copy.null_0"
n_ec_cp:  .asciz "end_crystal.copy.1"
n_ec_eq:  .asciz "end_crystal.copy.equals1"
n_ec_eq0: .asciz "end_crystal.mutated.equals0"
n_ec_cp2: .asciz "end_crystal.copy.restore1"
n_ec_sern:.asciz "end_crystal.ser.null_0"
n_ec_serc:.asciz "end_crystal.ser.cap23_0"
n_ec_ser: .asciz "end_crystal.ser.len24"
n_ec_serm:.asciz "end_crystal.ser.magic"
n_ec_serx:.asciz "end_crystal.ser.x-123"
n_ec_sery:.asciz "end_crystal.ser.y456"
n_ec_serz:.asciz "end_crystal.ser.z-789"
n_ec_serf:.asciz "end_crystal.ser.flags3"
n_ec_serr:.asciz "end_crystal.ser.reserved0"
n_ec_serb:.asciz "end_crystal.ser.flags4_0"
n_ec_den: .asciz "end_crystal.deser.len23_0"
n_ec_dem: .asciz "end_crystal.deser.bad_magic_0"
n_ec_de:  .asciz "end_crystal.deser.ok"
n_ec_deeq:.asciz "end_crystal.deser.equals1"
n_ec_deb:.asciz "end_crystal.deser.flags4_0"
n_ec_clr: .asciz "end_crystal.clear.resets"

.section .text

.type t16g_chk, @function
t16g_chk:
    jmp     rt_check_eq

.global selftest16g_main
.type selftest16g_main, @function
selftest16g_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ============================ portal_cooldown ==============================
    call    portal_cooldown_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pc_cre]
    call    t16g_chk
    mov     rdi, rbx
    call    portal_cooldown_is_ready
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_rdy0]
    call    t16g_chk
    mov     rdi, rbx
    call    portal_cooldown_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_g0]
    call    t16g_chk
    mov     rdi, rbx
    mov     esi, 301
    call    portal_cooldown_set
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_s301]
    call    t16g_chk
    mov     rdi, rbx
    mov     esi, 300
    call    portal_cooldown_set
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_s300]
    call    t16g_chk
    mov     rdi, rbx
    call    portal_cooldown_get
    mov     edi, eax
    mov     esi, 300
    lea     rdx, [rip + n_pc_g300]
    call    t16g_chk
    mov     rdi, rbx
    call    portal_cooldown_is_ready
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_rdy1]
    call    t16g_chk
    mov     rdi, rbx
    call    portal_cooldown_tick
    mov     edi, eax
    mov     esi, 299
    lea     rdx, [rip + n_pc_t299]
    call    t16g_chk
    mov     rdi, rbx
    call    portal_cooldown_get
    mov     edi, eax
    mov     esi, 299
    lea     rdx, [rip + n_pc_g299]
    call    t16g_chk
    mov     dword ptr [rbx + 0], 1
    mov     rdi, rbx
    call    portal_cooldown_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_t0]
    call    t16g_chk
    mov     rdi, rbx
    call    portal_cooldown_is_ready
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_rdy2]
    call    t16g_chk
    xor     edi, edi
    call    portal_cooldown_tick
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_pc_tn]
    call    t16g_chk
    xor     edi, edi
    call    portal_cooldown_get
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_pc_gn]
    call    t16g_chk
    xor     edi, edi
    call    portal_cooldown_is_ready
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_irn]
    call    t16g_chk
    mov     rdi, rbx
    mov     esi, 5
    call    portal_cooldown_set
    mov     rdi, rbx
    call    portal_cooldown_reset
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_rst]
    call    t16g_chk
    mov     rdi, rbx
    call    portal_cooldown_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_rst]
    call    t16g_chk
    xor     edi, edi
    call    portal_cooldown_reset
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_rn]
    call    t16g_chk
    xor     edi, edi
    mov     esi, 1
    call    portal_cooldown_set
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_sn]
    call    t16g_chk
    mov     rdi, rbx
    mov     esi, 77
    call    portal_cooldown_set
    call    portal_cooldown_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    portal_cooldown_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_cpn]
    call    t16g_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    portal_cooldown_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_cp]
    call    t16g_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    portal_cooldown_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_eq]
    call    t16g_chk
    mov     rdi, r12
    call    portal_cooldown_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    portal_cooldown_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_eq0]
    call    t16g_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    portal_cooldown_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_cp2]
    call    t16g_chk
    xor     edi, edi
    lea     rsi, [rip + s16g_buf]
    mov     edx, 16
    call    portal_cooldown_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_sern]
    call    t16g_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16g_buf]
    mov     edx, 15
    call    portal_cooldown_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_serc]
    call    t16g_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16g_buf]
    mov     edx, 16
    call    portal_cooldown_serialize
    mov     edi, eax
    mov     esi, 16
    lea     rdx, [rip + n_pc_ser]
    call    t16g_chk
    mov     edi, dword ptr [rip + s16g_buf]
    mov     esi, 0x31444350
    lea     rdx, [rip + n_pc_serm]
    call    t16g_chk
    mov     edi, dword ptr [rip + s16g_buf + 4]
    mov     esi, 77
    lea     rdx, [rip + n_pc_sercd]
    call    t16g_chk
    mov     edi, dword ptr [rip + s16g_buf + 8]
    xor     esi, esi
    lea     rdx, [rip + n_pc_serr]
    call    t16g_chk
    mov     dword ptr [rbx + 0], 301
    mov     rdi, rbx
    lea     rsi, [rip + s16g_buf2]
    mov     edx, 16
    call    portal_cooldown_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_serb]
    call    t16g_chk
    mov     dword ptr [rbx + 0], 77
    lea     rdi, [rip + s16g_buf]
    mov     esi, 15
    call    portal_cooldown_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pc_den]
    call    t16g_chk
    lea     rdi, [rip + s16g_buf2]
    lea     rsi, [rip + s16g_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16g_buf2], 0x31444351
    lea     rdi, [rip + s16g_buf2]
    mov     esi, 16
    call    portal_cooldown_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pc_dem]
    call    t16g_chk
    lea     rdi, [rip + s16g_buf]
    mov     esi, 16
    call    portal_cooldown_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pc_de]
    call    t16g_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    portal_cooldown_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_deeq]
    call    t16g_chk
    lea     rdi, [rip + s16g_buf2]
    lea     rsi, [rip + s16g_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16g_buf2 + 4], 301
    lea     rdi, [rip + s16g_buf2]
    mov     esi, 16
    call    portal_cooldown_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pc_deb]
    call    t16g_chk
    mov     rdi, rbx
    call    portal_cooldown_clear
    mov     rdi, rbx
    call    portal_cooldown_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_clr]
    call    t16g_chk

# =============================== sleep_state ================================
    call    sleep_state_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sl_cre]
    call    t16g_chk
    mov     rdi, rbx
    call    sleep_state_is_sleeping
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sl_s0]
    call    t16g_chk
    mov     rdi, rbx
    call    sleep_state_get_sleep_ticks
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sl_t0]
    call    t16g_chk
    mov     rdi, rbx
    call    sleep_state_is_deep_sleep
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sl_d0]
    call    t16g_chk
    mov     rdi, rbx
    call    sleep_state_stop
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sl_sp0]
    call    t16g_chk
    mov     rdi, rbx
    call    sleep_state_start
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sl_st]
    call    t16g_chk
    mov     rdi, rbx
    call    sleep_state_is_sleeping
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sl_s1]
    call    t16g_chk
    mov     rdi, rbx
    call    sleep_state_start
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sl_st2]
    call    t16g_chk
    mov     rdi, rbx
    call    sleep_state_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sl_tk0]
    call    t16g_chk
    mov     dword ptr [rbx + 4], 99
    mov     rdi, rbx
    call    sleep_state_get_sleep_ticks
    mov     edi, eax
    mov     esi, 99
    lea     rdx, [rip + n_sl_t99]
    call    t16g_chk
    mov     rdi, rbx
    call    sleep_state_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sl_tk1]
    call    t16g_chk
    mov     rdi, rbx
    call    sleep_state_is_deep_sleep
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sl_d1]
    call    t16g_chk
    mov     rdi, rbx
    call    sleep_state_get_sleep_ticks
    mov     edi, eax
    mov     esi, 100
    lea     rdx, [rip + n_sl_t100]
    call    t16g_chk
    mov     rdi, rbx
    call    sleep_state_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sl_tk2]
    call    t16g_chk
    xor     edi, edi
    call    sleep_state_tick
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_sl_tkn]
    call    t16g_chk
    mov     rdi, rbx
    call    sleep_state_stop
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sl_sp]
    call    t16g_chk
    mov     rdi, rbx
    call    sleep_state_is_sleeping
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sl_s0b]
    call    t16g_chk
    mov     rdi, rbx
    call    sleep_state_get_sleep_ticks
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sl_t0b]
    call    t16g_chk
    mov     rdi, rbx
    call    sleep_state_is_deep_sleep
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sl_d0b]
    call    t16g_chk
    mov     rdi, rbx
    call    sleep_state_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sl_tka]
    call    t16g_chk
    xor     edi, edi
    call    sleep_state_is_sleeping
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sl_isn]
    call    t16g_chk
    xor     edi, edi
    call    sleep_state_get_sleep_ticks
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_sl_tn]
    call    t16g_chk
    xor     edi, edi
    call    sleep_state_is_deep_sleep
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sl_dn]
    call    t16g_chk
    xor     edi, edi
    call    sleep_state_start
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sl_stn]
    call    t16g_chk
    xor     edi, edi
    call    sleep_state_stop
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sl_spn]
    call    t16g_chk
    # prepare sleeping ticks105 deep1
    mov     rdi, rbx
    call    sleep_state_start
    mov     dword ptr [rbx + 4], 105
    mov     dword ptr [rbx + 8], 1
    call    sleep_state_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    sleep_state_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sl_cpn]
    call    t16g_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    sleep_state_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sl_cp]
    call    t16g_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    sleep_state_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sl_eq]
    call    t16g_chk
    mov     rdi, r12
    call    sleep_state_stop
    mov     rdi, r12
    mov     rsi, rbx
    call    sleep_state_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sl_eq0]
    call    t16g_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    sleep_state_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sl_cp2]
    call    t16g_chk
    xor     edi, edi
    lea     rsi, [rip + s16g_buf]
    mov     edx, 24
    call    sleep_state_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sl_sern]
    call    t16g_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16g_buf]
    mov     edx, 23
    call    sleep_state_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sl_serc]
    call    t16g_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16g_buf]
    mov     edx, 24
    call    sleep_state_serialize
    mov     edi, eax
    mov     esi, 24
    lea     rdx, [rip + n_sl_ser]
    call    t16g_chk
    mov     edi, dword ptr [rip + s16g_buf]
    mov     esi, 0x31504C53
    lea     rdx, [rip + n_sl_serm]
    call    t16g_chk
    mov     edi, dword ptr [rip + s16g_buf + 4]
    mov     esi, 1
    lea     rdx, [rip + n_sl_sers]
    call    t16g_chk
    mov     edi, dword ptr [rip + s16g_buf + 8]
    mov     esi, 105
    lea     rdx, [rip + n_sl_sert]
    call    t16g_chk
    mov     edi, dword ptr [rip + s16g_buf + 12]
    mov     esi, 1
    lea     rdx, [rip + n_sl_serd]
    call    t16g_chk
    mov     edi, dword ptr [rip + s16g_buf + 16]
    xor     esi, esi
    lea     rdx, [rip + n_sl_serr]
    call    t16g_chk
    mov     edi, dword ptr [rip + s16g_buf + 20]
    xor     esi, esi
    lea     rdx, [rip + n_sl_serr]
    call    t16g_chk
    call    sleep_state_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    sleep_state_copy
    mov     dword ptr [r13 + 0], 0
    mov     rdi, r13
    lea     rsi, [rip + s16g_buf2]
    mov     edx, 24
    call    sleep_state_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sl_serb1]
    call    t16g_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    sleep_state_copy
    mov     dword ptr [r13 + 4], 99
    mov     rdi, r13
    lea     rsi, [rip + s16g_buf2]
    mov     edx, 24
    call    sleep_state_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sl_serb2]
    call    t16g_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    sleep_state_copy
    mov     dword ptr [r13 + 8], 0
    mov     rdi, r13
    lea     rsi, [rip + s16g_buf2]
    mov     edx, 24
    call    sleep_state_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sl_serb3]
    call    t16g_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    sleep_state_copy
    mov     dword ptr [r13 + 4], 111
    mov     rdi, r13
    lea     rsi, [rip + s16g_buf2]
    mov     edx, 24
    call    sleep_state_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sl_serb4]
    call    t16g_chk
    lea     rdi, [rip + s16g_buf]
    mov     esi, 23
    call    sleep_state_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sl_den]
    call    t16g_chk
    lea     rdi, [rip + s16g_buf2]
    lea     rsi, [rip + s16g_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16g_buf2], 0x31504C54
    lea     rdi, [rip + s16g_buf2]
    mov     esi, 24
    call    sleep_state_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sl_dem]
    call    t16g_chk
    lea     rdi, [rip + s16g_buf]
    mov     esi, 24
    call    sleep_state_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sl_de]
    call    t16g_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    sleep_state_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sl_deeq]
    call    t16g_chk
    lea     rdi, [rip + s16g_buf2]
    lea     rsi, [rip + s16g_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16g_buf2 + 4], 0
    lea     rdi, [rip + s16g_buf2]
    mov     esi, 24
    call    sleep_state_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sl_deb1]
    call    t16g_chk
    lea     rdi, [rip + s16g_buf2]
    lea     rsi, [rip + s16g_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16g_buf2 + 8], 99
    lea     rdi, [rip + s16g_buf2]
    mov     esi, 24
    call    sleep_state_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sl_deb2]
    call    t16g_chk
    lea     rdi, [rip + s16g_buf2]
    lea     rsi, [rip + s16g_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16g_buf2 + 8], 111
    lea     rdi, [rip + s16g_buf2]
    mov     esi, 24
    call    sleep_state_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sl_deb3]
    call    t16g_chk
    mov     rdi, rbx
    call    sleep_state_clear
    mov     rdi, rbx
    call    sleep_state_is_sleeping
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sl_clr]
    call    t16g_chk
    mov     rdi, rbx
    call    sleep_state_get_sleep_ticks
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sl_clr]
    call    t16g_chk
    mov     rdi, rbx
    call    sleep_state_is_deep_sleep
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sl_clr]
    call    t16g_chk

# =============================== dragon_fight ==============================
    call    dragon_fight_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_df_cre]
    call    t16g_chk
    mov     rdi, rbx
    call    dragon_fight_get_phase
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_p0]
    call    t16g_chk
    mov     rdi, rbx
    call    dragon_fight_get_health
    mov     edi, eax
    mov     esi, 200
    lea     rdx, [rip + n_df_h200]
    call    t16g_chk
    mov     rdi, rbx
    call    dragon_fight_get_crystals
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + n_df_c10]
    call    t16g_chk
    mov     rdi, rbx
    call    dragon_fight_get_ticks
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_t0]
    call    t16g_chk
    mov     rdi, rbx
    call    dragon_fight_is_dead
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_alive]
    call    t16g_chk
    mov     rdi, rbx
    mov     esi, 6
    call    dragon_fight_set_phase
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_sp6]
    call    t16g_chk
    mov     rdi, rbx
    mov     esi, 2
    call    dragon_fight_set_phase
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_df_sp2]
    call    t16g_chk
    mov     rdi, rbx
    call    dragon_fight_get_phase
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_df_p2]
    call    t16g_chk
    mov     rdi, rbx
    mov     esi, 100
    call    dragon_fight_damage
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_d100]
    call    t16g_chk
    mov     rdi, rbx
    call    dragon_fight_get_health
    mov     edi, eax
    mov     esi, 100
    lea     rdx, [rip + n_df_h100]
    call    t16g_chk
    mov     rdi, rbx
    xor     esi, esi
    call    dragon_fight_damage
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_d0]
    call    t16g_chk
    xor     edi, edi
    mov     esi, 5
    call    dragon_fight_damage
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_df_dn]
    call    t16g_chk
    mov     rdi, rbx
    mov     esi, 99
    call    dragon_fight_damage
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_d99]
    call    t16g_chk
    mov     rdi, rbx
    call    dragon_fight_get_health
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_df_h1]
    call    t16g_chk
    mov     rdi, rbx
    mov     esi, 1
    call    dragon_fight_damage
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_df_d1]
    call    t16g_chk
    mov     rdi, rbx
    call    dragon_fight_get_health
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_h0]
    call    t16g_chk
    mov     rdi, rbx
    call    dragon_fight_get_phase
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_df_p5]
    call    t16g_chk
    mov     rdi, rbx
    call    dragon_fight_is_dead
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_df_al0]
    call    t16g_chk
    mov     rdi, rbx
    mov     esi, 50
    call    dragon_fight_damage
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_dd]
    call    t16g_chk
    mov     rdi, rbx
    mov     esi, 3
    call    dragon_fight_set_phase
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_sp3]
    call    t16g_chk
    mov     rdi, rbx
    mov     esi, 5
    call    dragon_fight_set_phase
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_df_sp5]
    call    t16g_chk
    mov     rdi, rbx
    call    dragon_fight_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_tkdead]
    call    t16g_chk
    mov     rdi, rbx
    call    dragon_fight_crystal_destroyed
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_df_cd]
    call    t16g_chk
    mov     rdi, rbx
    call    dragon_fight_get_crystals
    mov     edi, eax
    mov     esi, 9
    lea     rdx, [rip + n_df_c9]
    call    t16g_chk
    mov     rdi, rbx
    mov     esi, 11
    call    dragon_fight_set_crystals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_sc11]
    call    t16g_chk
    mov     rdi, rbx
    xor     esi, esi
    call    dragon_fight_set_crystals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_df_sc0]
    call    t16g_chk
    mov     rdi, rbx
    call    dragon_fight_crystal_destroyed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_cd0]
    call    t16g_chk
    mov     rdi, rbx
    mov     esi, 10
    call    dragon_fight_set_crystals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_df_sc10]
    call    t16g_chk
    xor     edi, edi
    call    dragon_fight_crystal_destroyed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_cdn]
    call    t16g_chk
    xor     edi, edi
    call    dragon_fight_get_phase
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_df_gn]
    call    t16g_chk
    xor     edi, edi
    call    dragon_fight_get_health
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_df_gn]
    call    t16g_chk
    xor     edi, edi
    call    dragon_fight_get_crystals
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_df_gn]
    call    t16g_chk
    xor     edi, edi
    call    dragon_fight_get_ticks
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_df_gn2]
    call    t16g_chk
    xor     edi, edi
    mov     esi, 1
    call    dragon_fight_set_phase
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_spn]
    call    t16g_chk
    # new live dragon for copy/serialize: phase1 health150 crystals7 ticks5
    call    dragon_fight_create
    mov     r12, rax
    mov     dword ptr [r12 + 0], 1
    mov     dword ptr [r12 + 4], 150
    mov     dword ptr [r12 + 8], 7
    mov     dword ptr [r12 + 12], 5
    call    dragon_fight_create
    mov     r13, rax
    xor     edi, edi
    mov     rsi, r12
    call    dragon_fight_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_cpn]
    call    t16g_chk
    mov     rdi, r13
    mov     rsi, r12
    call    dragon_fight_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_df_cp]
    call    t16g_chk
    mov     rdi, r13
    mov     rsi, r12
    call    dragon_fight_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_df_eq]
    call    t16g_chk
    mov     rdi, r12
    call    dragon_fight_tick
    mov     rdi, r13
    mov     rsi, r12
    call    dragon_fight_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_eq0]
    call    t16g_chk
    mov     rdi, r13
    mov     rsi, r12
    call    dragon_fight_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_df_cp2]
    call    t16g_chk
    # r12 now phase1 health150 crystals7 ticks6; set back ticks5 for expected values
    mov     dword ptr [r12 + 12], 5
    xor     edi, edi
    lea     rsi, [rip + s16g_buf]
    mov     edx, 32
    call    dragon_fight_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_sern]
    call    t16g_chk
    mov     rdi, r12
    lea     rsi, [rip + s16g_buf]
    mov     edx, 31
    call    dragon_fight_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_serc]
    call    t16g_chk
    mov     rdi, r12
    lea     rsi, [rip + s16g_buf]
    mov     edx, 32
    call    dragon_fight_serialize
    mov     edi, eax
    mov     esi, 32
    lea     rdx, [rip + n_df_ser]
    call    t16g_chk
    mov     edi, dword ptr [rip + s16g_buf]
    mov     esi, 0x31475244
    lea     rdx, [rip + n_df_serm]
    call    t16g_chk
    mov     edi, dword ptr [rip + s16g_buf + 4]
    mov     esi, 1
    lea     rdx, [rip + n_df_serp]
    call    t16g_chk
    mov     edi, dword ptr [rip + s16g_buf + 8]
    mov     esi, 150
    lea     rdx, [rip + n_df_serh]
    call    t16g_chk
    mov     edi, dword ptr [rip + s16g_buf + 12]
    mov     esi, 7
    lea     rdx, [rip + n_df_sercr]
    call    t16g_chk
    mov     edi, dword ptr [rip + s16g_buf + 16]
    mov     esi, 5
    lea     rdx, [rip + n_df_sert]
    call    t16g_chk
    call    dragon_fight_create
    mov     r14, rax
    mov     rdi, r14
    mov     rsi, r12
    call    dragon_fight_copy
    mov     dword ptr [r14 + 0], 6
    mov     rdi, r14
    lea     rsi, [rip + s16g_buf2]
    mov     edx, 32
    call    dragon_fight_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_serb1]
    call    t16g_chk
    mov     rdi, r14
    mov     rsi, r12
    call    dragon_fight_copy
    mov     dword ptr [r14 + 4], 0
    mov     rdi, r14
    lea     rsi, [rip + s16g_buf2]
    mov     edx, 32
    call    dragon_fight_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_serb2]
    call    t16g_chk
    mov     rdi, r14
    mov     rsi, r12
    call    dragon_fight_copy
    mov     dword ptr [r14 + 0], 5
    mov     rdi, r14
    lea     rsi, [rip + s16g_buf2]
    mov     edx, 32
    call    dragon_fight_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_serb3]
    call    t16g_chk
    mov     rdi, r14
    mov     rsi, r12
    call    dragon_fight_copy
    mov     dword ptr [r14 + 8], 11
    mov     rdi, r14
    lea     rsi, [rip + s16g_buf2]
    mov     edx, 32
    call    dragon_fight_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_serb4]
    call    t16g_chk
    mov     rdi, r14
    mov     rsi, r12
    call    dragon_fight_copy
    mov     dword ptr [r14 + 12], 1000001
    mov     rdi, r14
    lea     rsi, [rip + s16g_buf2]
    mov     edx, 32
    call    dragon_fight_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_serb5]
    call    t16g_chk
    lea     rdi, [rip + s16g_buf]
    mov     esi, 31
    call    dragon_fight_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_df_den]
    call    t16g_chk
    lea     rdi, [rip + s16g_buf2]
    lea     rsi, [rip + s16g_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16g_buf2], 0x31475245
    lea     rdi, [rip + s16g_buf2]
    mov     esi, 32
    call    dragon_fight_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_df_dem]
    call    t16g_chk
    lea     rdi, [rip + s16g_buf]
    mov     esi, 32
    call    dragon_fight_deserialize
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_df_de]
    call    t16g_chk
    mov     rdi, r13
    mov     rsi, r12
    call    dragon_fight_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_df_deeq]
    call    t16g_chk
    lea     rdi, [rip + s16g_buf2]
    lea     rsi, [rip + s16g_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16g_buf2 + 4], 6
    lea     rdi, [rip + s16g_buf2]
    mov     esi, 32
    call    dragon_fight_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_df_deb1]
    call    t16g_chk
    lea     rdi, [rip + s16g_buf2]
    lea     rsi, [rip + s16g_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16g_buf2 + 8], 0
    lea     rdi, [rip + s16g_buf2]
    mov     esi, 32
    call    dragon_fight_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_df_deb2]
    call    t16g_chk
    lea     rdi, [rip + s16g_buf2]
    lea     rsi, [rip + s16g_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16g_buf2 + 4], 5
    lea     rdi, [rip + s16g_buf2]
    mov     esi, 32
    call    dragon_fight_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_df_deb3]
    call    t16g_chk
    lea     rdi, [rip + s16g_buf2]
    lea     rsi, [rip + s16g_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16g_buf2 + 12], 11
    lea     rdi, [rip + s16g_buf2]
    mov     esi, 32
    call    dragon_fight_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_df_deb4]
    call    t16g_chk
    mov     rdi, r12
    call    dragon_fight_clear
    mov     rdi, r12
    call    dragon_fight_get_phase
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_clr]
    call    t16g_chk
    mov     rdi, r12
    call    dragon_fight_get_health
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_clr]
    call    t16g_chk
    mov     rdi, r12
    call    dragon_fight_get_crystals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_df_clr]
    call    t16g_chk

# ================================ end_crystal ==============================
    mov     edi, -123
    mov     esi, 456
    mov     edx, -789
    mov     ecx, 1
    call    end_crystal_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ec_cre]
    call    t16g_chk
    mov     edi, 0
    mov     esi, 0
    mov     edx, 0
    mov     ecx, 4
    call    end_crystal_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ec_cr0]
    call    t16g_chk
    mov     rdi, rbx
    call    end_crystal_get_x
    mov     edi, eax
    mov     esi, -123
    lea     rdx, [rip + n_ec_x]
    call    t16g_chk
    mov     rdi, rbx
    call    end_crystal_get_y
    mov     edi, eax
    mov     esi, 456
    lea     rdx, [rip + n_ec_y]
    call    t16g_chk
    mov     rdi, rbx
    call    end_crystal_get_z
    mov     edi, eax
    mov     esi, -789
    lea     rdx, [rip + n_ec_z]
    call    t16g_chk
    mov     rdi, rbx
    call    end_crystal_get_flags
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ec_fl]
    call    t16g_chk
    mov     rdi, rbx
    call    end_crystal_show_bottom
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ec_sb1]
    call    t16g_chk
    mov     rdi, rbx
    call    end_crystal_has_beam
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ec_bm0]
    call    t16g_chk
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 1
    call    end_crystal_set_flag
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ec_sf1]
    call    t16g_chk
    mov     rdi, rbx
    call    end_crystal_has_beam
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ec_bm1]
    call    t16g_chk
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 1
    call    end_crystal_set_flag
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ec_sf2]
    call    t16g_chk
    mov     rdi, rbx
    mov     esi, 0
    mov     edx, 2
    call    end_crystal_set_flag
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ec_sf3]
    call    t16g_chk
    mov     rdi, rbx
    mov     esi, 1
    xor     edx, edx
    call    end_crystal_set_flag
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ec_sf4]
    call    t16g_chk
    mov     rdi, rbx
    call    end_crystal_has_beam
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ec_bm0b]
    call    t16g_chk
    xor     edi, edi
    mov     esi, 1
    call    end_crystal_get_flag
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ec_gfn]
    call    t16g_chk
    xor     edi, edi
    call    end_crystal_get_x
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ec_gx]
    call    t16g_chk
    xor     edi, edi
    call    end_crystal_get_y
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ec_gy]
    call    t16g_chk
    xor     edi, edi
    call    end_crystal_get_z
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ec_gz]
    call    t16g_chk
    xor     edi, edi
    call    end_crystal_get_flags
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ec_gfl]
    call    t16g_chk
    xor     edi, edi
    xor     esi, esi
    mov     edx, 1
    call    end_crystal_set_flag
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ec_sfn]
    call    t16g_chk
    call    end_crystal_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    end_crystal_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ec_cpn]
    call    t16g_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    end_crystal_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ec_cp]
    call    t16g_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    end_crystal_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ec_eq]
    call    t16g_chk
    mov     rdi, r12
    mov     esi, 1
    mov     edx, 1
    call    end_crystal_set_flag
    mov     rdi, r12
    mov     rsi, rbx
    call    end_crystal_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ec_eq0]
    call    t16g_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    end_crystal_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ec_cp2]
    call    t16g_chk
    # rbx flags1 (show_bottom only)
    xor     edi, edi
    lea     rsi, [rip + s16g_buf]
    mov     edx, 24
    call    end_crystal_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ec_sern]
    call    t16g_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16g_buf]
    mov     edx, 23
    call    end_crystal_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ec_serc]
    call    t16g_chk
    # set flags3 for serialization expected flags3
    mov     dword ptr [rbx + 12], 3
    mov     rdi, rbx
    lea     rsi, [rip + s16g_buf]
    mov     edx, 24
    call    end_crystal_serialize
    mov     edi, eax
    mov     esi, 24
    lea     rdx, [rip + n_ec_ser]
    call    t16g_chk
    mov     edi, dword ptr [rip + s16g_buf]
    mov     esi, 0x31524345
    lea     rdx, [rip + n_ec_serm]
    call    t16g_chk
    mov     edi, dword ptr [rip + s16g_buf + 4]
    mov     esi, -123
    lea     rdx, [rip + n_ec_serx]
    call    t16g_chk
    mov     edi, dword ptr [rip + s16g_buf + 8]
    mov     esi, 456
    lea     rdx, [rip + n_ec_sery]
    call    t16g_chk
    mov     edi, dword ptr [rip + s16g_buf + 12]
    mov     esi, -789
    lea     rdx, [rip + n_ec_serz]
    call    t16g_chk
    mov     edi, dword ptr [rip + s16g_buf + 16]
    mov     esi, 3
    lea     rdx, [rip + n_ec_serf]
    call    t16g_chk
    mov     edi, dword ptr [rip + s16g_buf + 20]
    xor     esi, esi
    lea     rdx, [rip + n_ec_serr]
    call    t16g_chk
    mov     dword ptr [rbx + 12], 4
    mov     rdi, rbx
    lea     rsi, [rip + s16g_buf2]
    mov     edx, 24
    call    end_crystal_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ec_serb]
    call    t16g_chk
    mov     dword ptr [rbx + 12], 3
    lea     rdi, [rip + s16g_buf]
    mov     esi, 23
    call    end_crystal_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ec_den]
    call    t16g_chk
    lea     rdi, [rip + s16g_buf2]
    lea     rsi, [rip + s16g_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16g_buf2], 0x31524346
    lea     rdi, [rip + s16g_buf2]
    mov     esi, 24
    call    end_crystal_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ec_dem]
    call    t16g_chk
    lea     rdi, [rip + s16g_buf]
    mov     esi, 24
    call    end_crystal_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ec_de]
    call    t16g_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    end_crystal_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ec_deeq]
    call    t16g_chk
    lea     rdi, [rip + s16g_buf2]
    lea     rsi, [rip + s16g_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16g_buf2 + 16], 4
    lea     rdi, [rip + s16g_buf2]
    mov     esi, 24
    call    end_crystal_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ec_deb]
    call    t16g_chk
    mov     rdi, rbx
    call    end_crystal_clear
    mov     rdi, rbx
    call    end_crystal_get_x
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ec_clr]
    call    t16g_chk
    mov     rdi, rbx
    call    end_crystal_get_y
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ec_clr]
    call    t16g_chk
    mov     rdi, rbx
    call    end_crystal_get_z
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ec_clr]
    call    t16g_chk
    mov     rdi, rbx
    call    end_crystal_get_flags
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ec_clr]
    call    t16g_chk

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
