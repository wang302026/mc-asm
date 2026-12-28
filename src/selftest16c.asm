.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 16 batch C selftests: sculk_sensor, spawner, written_book, map_item
# ---------------------------------------------------------------------------

.section .bss
.align 16
s16c_buf:  .skip 96
s16c_buf2: .skip 96

.section .rodata
# sculk_sensor
n_ss_cre: .asciz "sculk_sensor.create.nonnull"
n_ss_ph0: .asciz "sculk_sensor.create.phase0"
n_ss_pw0: .asciz "sculk_sensor.create.power0"
n_ss_pt0: .asciz "sculk_sensor.create.pticks0"
n_ss_cd0: .asciz "sculk_sensor.create.cool0"
n_ss_ia0: .asciz "sculk_sensor.create.active0"
n_ss_a16: .asciz "sculk_sensor.activate.16_0"
n_ss_a15: .asciz "sculk_sensor.activate.15_ret1"
n_ss_ph1: .asciz "sculk_sensor.activate.phase1"
n_ss_pw15:.asciz "sculk_sensor.activate.power15"
n_ss_pt40:.asciz "sculk_sensor.activate.pticks40"
n_ss_ia1: .asciz "sculk_sensor.activate.active1"
n_ss_rst: .asciz "sculk_sensor.activate.reactivate_ret1"
n_ss_pw5: .asciz "sculk_sensor.activate.power5"
n_ss_t1:  .asciz "sculk_sensor.tick.active_ret1"
n_ss_pt39:.asciz "sculk_sensor.tick.pticks39"
n_ss_t2:  .asciz "sculk_sensor.tick.to_cooldown_ret2"
n_ss_ph2: .asciz "sculk_sensor.tick.phase2"
n_ss_pw0b:.asciz "sculk_sensor.tick.power0"
n_ss_c1:  .asciz "sculk_sensor.tick.cooldown1"
n_ss_ia0b:.asciz "sculk_sensor.tick.active0"
n_ss_acd: .asciz "sculk_sensor.activate.in_cooldown0"
n_ss_t3:  .asciz "sculk_sensor.tick.to_idle_ret0"
n_ss_ph0b:.asciz "sculk_sensor.tick.phase0"
n_ss_c0:  .asciz "sculk_sensor.tick.cooldown0"
n_ss_a0:  .asciz "sculk_sensor.activate.power0_ret1"
n_ss_an:  .asciz "sculk_sensor.activate.null0"
n_ss_tn:  .asciz "sculk_sensor.tick.null_m1"
n_ss_gn:  .asciz "sculk_sensor.get_phase.null_m1"
n_ss_pn:  .asciz "sculk_sensor.get_power.null_m1"
n_ss_ptn: .asciz "sculk_sensor.get_pticks.null_m1"
n_ss_cn:  .asciz "sculk_sensor.get_cooldown.null_m1"
n_ss_ian: .asciz "sculk_sensor.is_active.null0"
n_ss_cpn: .asciz "sculk_sensor.copy.null0"
n_ss_cp:  .asciz "sculk_sensor.copy.ret1"
n_ss_eq:  .asciz "sculk_sensor.copy.equals1"
n_ss_eq0: .asciz "sculk_sensor.mutated.equals0"
n_ss_cp2: .asciz "sculk_sensor.copy.back_ret1"
n_ss_sern:.asciz "sculk_sensor.ser.null0"
n_ss_serc:.asciz "sculk_sensor.ser.cap31_0"
n_ss_ser: .asciz "sculk_sensor.ser.len32"
n_ss_serm:.asciz "sculk_sensor.ser.magic"
n_ss_serph:.asciz "sculk_sensor.ser.phase1"
n_ss_serpw:.asciz "sculk_sensor.ser.power7"
n_ss_serpt:.asciz "sculk_sensor.ser.pticks33"
n_ss_sercd:.asciz "sculk_sensor.ser.cooldown0"
n_ss_serr:.asciz "sculk_sensor.ser.reserved0"
n_ss_serb1:.asciz "sculk_sensor.ser.phase0_power1_0"
n_ss_serb2:.asciz "sculk_sensor.ser.phase0_pt1_0"
n_ss_serb3:.asciz "sculk_sensor.ser.phase2_cool0_0"
n_ss_serb4:.asciz "sculk_sensor.ser.phase2_power1_0"
n_ss_serb5:.asciz "sculk_sensor.ser.phase3_0"
n_ss_serb6:.asciz "sculk_sensor.ser.power16_0"
n_ss_serb7:.asciz "sculk_sensor.ser.pt41_0"
n_ss_serb8:.asciz "sculk_sensor.ser.cool21_0"
n_ss_serb9:.asciz "sculk_sensor.ser.active_pt0_0"
n_ss_serb10:.asciz "sculk_sensor.ser.active_cool1_0"
n_ss_den: .asciz "sculk_sensor.deser.len31_0"
n_ss_dem: .asciz "sculk_sensor.deser.bad_magic0"
n_ss_de:  .asciz "sculk_sensor.deser.ok"
n_ss_deeq:.asciz "sculk_sensor.deser.equals1"
n_ss_de_ph:.asciz "sculk_sensor.deser.phase1"
n_ss_de_pw:.asciz "sculk_sensor.deser.power7"
n_ss_de_pt:.asciz "sculk_sensor.deser.pticks33"
n_ss_deb1:.asciz "sculk_sensor.deser.phase3_0"
n_ss_deb2:.asciz "sculk_sensor.deser.active_pt0_0"
n_ss_deb3:.asciz "sculk_sensor.deser.phase2_cool0_0"
n_ss_deb4:.asciz "sculk_sensor.deser.phase0_power1_0"
n_ss_deb5:.asciz "sculk_sensor.deser.phase1_cool1_0"

# spawner
n_sp_cre: .asciz "spawner.create.nonnull"
n_sp_e0:  .asciz "spawner.defaults.entity0"
n_sp_d20: .asciz "spawner.defaults.delay20"
n_sp_min200:.asciz "spawner.defaults.min200"
n_sp_max800:.asciz "spawner.defaults.max800"
n_sp_cnt4:.asciz "spawner.defaults.count4"
n_sp_nb6: .asciz "spawner.defaults.nearby6"
n_sp_pr16:.asciz "spawner.defaults.prange16"
n_sp_sr4: .asciz "spawner.defaults.srange4"
n_sp_entn:.asciz "spawner.set_entity.neg_0"
n_sp_ent42:.asciz "spawner.set_entity.42_ret1"
n_sp_gent: .asciz "spawner.get_entity.42"
n_sp_dln: .asciz "spawner.set_delays.min_gt_max_0"
n_sp_dlneg:.asciz "spawner.set_delays.neg_0"
n_sp_dlbig:.asciz "spawner.set_delays.1001_0"
n_sp_dl:  .asciz "spawner.set_delays.100_300_ret1"
n_sp_gmin:.asciz "spawner.get_min_delay.100"
n_sp_gmax:.asciz "spawner.get_max_delay.300"
n_sp_sdneg:.asciz "spawner.set_delay.neg_0"
n_sp_sdbig:.asciz "spawner.set_delay.1001_0"
n_sp_sd0: .asciz "spawner.set_delay.0_ret1"
n_sp_cs1: .asciz "spawner.can_spawn.ready1"
n_sp_cs_p0:.asciz "spawner.can_spawn.no_player0"
n_sp_cs_nb:.asciz "spawner.can_spawn.too_many_nearby0"
n_sp_cs_ne:.asciz "spawner.can_spawn.no_entity0"
n_sp_sd1: .asciz "spawner.set_delay.1_ret1"
n_sp_cs_dl:.asciz "spawner.can_spawn.delay1_0"
n_sp_sd2: .asciz "spawner.set_delay.2_ret1"
n_sp_tk1: .asciz "spawner.tick.ret1"
n_sp_tk2: .asciz "spawner.tick.ret0"
n_sp_tk3: .asciz "spawner.tick.floor0"
n_sp_tkn: .asciz "spawner.tick.null_m1"
n_sp_sr_c0:.asciz "spawner.set_ranges.count0_0"
n_sp_sr_nb:.asciz "spawner.set_ranges.nearby101_0"
n_sp_sr_pr:.asciz "spawner.set_ranges.prange129_0"
n_sp_sr_sr:.asciz "spawner.set_ranges.srange0_0"
n_sp_sr:  .asciz "spawner.set_ranges.ret1"
n_sp_r_cnt:.asciz "spawner.set_ranges.count10"
n_sp_r_nb:.asciz "spawner.set_ranges.nearby20"
n_sp_r_pr:.asciz "spawner.set_ranges.prange32"
n_sp_r_sr:.asciz "spawner.set_ranges.srange8"
n_sp_cpn: .asciz "spawner.copy.null0"
n_sp_cp:  .asciz "spawner.copy.ret1"
n_sp_eq:  .asciz "spawner.copy.equals1"
n_sp_eq0: .asciz "spawner.mutated.equals0"
n_sp_cp2: .asciz "spawner.copy.back_ret1"
n_sp_sern:.asciz "spawner.ser.null0"
n_sp_serc:.asciz "spawner.ser.cap47_0"
n_sp_ser: .asciz "spawner.ser.len48"
n_sp_serm:.asciz "spawner.ser.magic"
n_sp_sere:.asciz "spawner.ser.entity77"
n_sp_serd:.asciz "spawner.ser.delay0"
n_sp_sermin:.asciz "spawner.ser.min200"
n_sp_sermax:.asciz "spawner.ser.max800"
n_sp_sercnt:.asciz "spawner.ser.count4"
n_sp_sernb:.asciz "spawner.ser.nearby6"
n_sp_serpr:.asciz "spawner.ser.prange16"
n_sp_sersr:.asciz "spawner.ser.srange4"
n_sp_serrs:.asciz "spawner.ser.reserved0"
n_sp_serb1:.asciz "spawner.ser.entity_neg1_0"
n_sp_serb2:.asciz "spawner.ser.delay1001_0"
n_sp_serb3:.asciz "spawner.ser.min_gt_max_0"
n_sp_serb4:.asciz "spawner.ser.count0_0"
n_sp_serb5:.asciz "spawner.ser.nearby101_0"
n_sp_serb6:.asciz "spawner.ser.prange129_0"
n_sp_serb7:.asciz "spawner.ser.srange0_0"
n_sp_den: .asciz "spawner.deser.len47_0"
n_sp_dem: .asciz "spawner.deser.bad_magic0"
n_sp_de:  .asciz "spawner.deser.ok"
n_sp_deeq:.asciz "spawner.deser.equals1"
n_sp_dee: .asciz "spawner.deser.entity77"
n_sp_deb1:.asciz "spawner.deser.entity_neg1_0"
n_sp_deb2:.asciz "spawner.deser.delay1001_0"
n_sp_deb3:.asciz "spawner.deser.min_gt_max_0"
n_sp_deb4:.asciz "spawner.deser.count0_0"
n_sp_deb5:.asciz "spawner.deser.nearby101_0"
n_sp_deb6:.asciz "spawner.deser.prange129_0"
n_sp_deb7:.asciz "spawner.deser.srange0_0"

# written_book
n_wb_cre: .asciz "written_book.create.nonnull"
n_wb_p1:  .asciz "written_book.create.pages1"
n_wb_g0:  .asciz "written_book.create.gen0"
n_wb_r0:  .asciz "written_book.create.resolved0"
n_wb_a0:  .asciz "written_book.create.author0"
n_wb_h0:  .asciz "written_book.create.hash0"
n_wb_sp0: .asciz "written_book.set_pages.0_0"
n_wb_sp101:.asciz "written_book.set_pages.101_0"
n_wb_sp50:.asciz "written_book.set_pages.50_ret1"
n_wb_gp50:.asciz "written_book.get_pages.50"
n_wb_sg4: .asciz "written_book.set_gen.4_0"
n_wb_sg2: .asciz "written_book.set_gen.2_ret1"
n_wb_gg2: .asciz "written_book.get_gen.2"
n_wb_sr2: .asciz "written_book.set_resolved.2_0"
n_wb_sr1: .asciz "written_book.set_resolved.1_ret1"
n_wb_ir1: .asciz "written_book.is_resolved.1"
n_wb_sa_neg:.asciz "written_book.set_author.neg_0"
n_wb_sa123:.asciz "written_book.set_author.123_ret1"
n_wb_ga123:.asciz "written_book.get_author.123"
n_wb_sh:  .asciz "written_book.set_hash.ret1"
n_wb_gh:  .asciz "written_book.get_hash"
n_wb_cp:  .asciz "written_book.copy_to.gen2_ret1"
n_wb_gg3: .asciz "written_book.get_gen.3"
n_wb_cp0: .asciz "written_book.copy_to.gen3_0"
n_wb_gg3b:.asciz "written_book.get_gen.3b"
n_wb_cpn: .asciz "written_book.copy.null0"
n_wb_cpr: .asciz "written_book.copy.ret1"
n_wb_eq:  .asciz "written_book.copy.equals1"
n_wb_eq0: .asciz "written_book.mutated.equals0"
n_wb_cp2: .asciz "written_book.copy.back_ret1"
n_wb_sern:.asciz "written_book.ser.null0"
n_wb_serc:.asciz "written_book.ser.cap31_0"
n_wb_ser: .asciz "written_book.ser.len32"
n_wb_serm:.asciz "written_book.ser.magic"
n_wb_serp:.asciz "written_book.ser.pages50"
n_wb_serg:.asciz "written_book.ser.gen2"
n_wb_serr:.asciz "written_book.ser.resolved1"
n_wb_sera:.asciz "written_book.ser.author123"
n_wb_serh:.asciz "written_book.ser.hash"
n_wb_serrs:.asciz "written_book.ser.reserved0"
n_wb_serb1:.asciz "written_book.ser.pages0_0"
n_wb_serb2:.asciz "written_book.ser.pages101_0"
n_wb_serb3:.asciz "written_book.ser.gen4_0"
n_wb_serb4:.asciz "written_book.ser.resolved2_0"
n_wb_serb5:.asciz "written_book.ser.author_neg1_0"
n_wb_den: .asciz "written_book.deser.len31_0"
n_wb_dem: .asciz "written_book.deser.bad_magic0"
n_wb_de:  .asciz "written_book.deser.ok"
n_wb_deeq:.asciz "written_book.deser.equals1"
n_wb_dep50:.asciz "written_book.deser.pages50"
n_wb_dep2:.asciz "written_book.deser.gen2"
n_wb_dep1:.asciz "written_book.deser.resolved1"
n_wb_dea123:.asciz "written_book.deser.author123"
n_wb_deb1:.asciz "written_book.deser.pages101_0"
n_wb_deb2:.asciz "written_book.deser.gen4_0"
n_wb_deb3:.asciz "written_book.deser.resolved2_0"
n_wb_deb4:.asciz "written_book.deser.author_neg1_0"

# map_item
n_mi_cre: .asciz "map_item.create.nonnull"
n_mi_i0:  .asciz "map_item.create.id0"
n_mi_s0:  .asciz "map_item.create.scale0"
n_mi_f0:  .asciz "map_item.create.flags0"
n_mi_sin: .asciz "map_item.set_id.neg_0"
n_mi_si7: .asciz "map_item.set_id.7_ret1"
n_mi_gi7: .asciz "map_item.get_id.7"
n_mi_ss5: .asciz "map_item.set_scale.5_0"
n_mi_ss2: .asciz "map_item.set_scale.2_ret1"
n_mi_gs2: .asciz "map_item.get_scale.2"
n_mi_su1: .asciz "map_item.scale_up.ret1"
n_mi_gs3: .asciz "map_item.scale_up.scale3"
n_mi_su2: .asciz "map_item.scale_up.second_ret1"
n_mi_gs4: .asciz "map_item.scale_up.scale4"
n_mi_su0: .asciz "map_item.scale_up.max0"
n_mi_sl2: .asciz "map_item.set_locked.2_0"
n_mi_sl1: .asciz "map_item.set_locked.1_ret1"
n_mi_il1: .asciz "map_item.is_locked.1"
n_mi_st1: .asciz "map_item.set_tracking.1_ret1"
n_mi_it1: .asciz "map_item.is_tracking.1"
n_mi_sun1:.asciz "map_item.set_unlimited.1_ret1"
n_mi_iun1:.asciz "map_item.is_unlimited.1"
n_mi_st0: .asciz "map_item.set_tracking.0_ret1"
n_mi_it0: .asciz "map_item.is_tracking.0"
n_mi_il1b:.asciz "map_item.is_locked.still1"
n_mi_ste1:.asciz "map_item.set_tracking.1_again"
n_mi_sern:.asciz "map_item.ser.null0"
n_mi_serc:.asciz "map_item.ser.cap23_0"
n_mi_ser: .asciz "map_item.ser.len24"
n_mi_serm:.asciz "map_item.ser.magic"
n_mi_seri:.asciz "map_item.ser.id7"
n_mi_sers:.asciz "map_item.ser.scale4"
n_mi_serf:.asciz "map_item.ser.flags7"
n_mi_serr:.asciz "map_item.ser.reserved0"
n_mi_serb1:.asciz "map_item.ser.flags8_0"
n_mi_serb2:.asciz "map_item.ser.scale5_0"
n_mi_serb3:.asciz "map_item.ser.id_neg1_0"
n_mi_den: .asciz "map_item.deser.len23_0"
n_mi_dem: .asciz "map_item.deser.bad_magic0"
n_mi_de:  .asciz "map_item.deser.ok"
n_mi_deeq:.asciz "map_item.deser.equals1"
n_mi_dei:.asciz "map_item.deser.id7"
n_mi_des:.asciz "map_item.deser.scale4"
n_mi_def:.asciz "map_item.deser.flags7"
n_mi_deb1:.asciz "map_item.deser.flags8_0"
n_mi_deb2:.asciz "map_item.deser.scale5_0"
n_mi_deb3:.asciz "map_item.deser.id_neg1_0"
n_mi_cpn: .asciz "map_item.copy.null0"
n_mi_cp:  .asciz "map_item.copy.ret1"
n_mi_eq:  .asciz "map_item.copy.equals1"
n_mi_eq0: .asciz "map_item.mutated.equals0"
n_mi_cp2: .asciz "map_item.copy.back_ret1"

.section .text

.type t16c_chk, @function
t16c_chk:
    jmp     rt_check_eq

.global selftest16c_main
.type selftest16c_main, @function
selftest16c_main:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16

# ============================ sculk_sensor ==================================
    call    sculk_sensor_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ss_cre]
    call    t16c_chk
    mov     rdi, rbx
    call    sculk_sensor_get_phase
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_ph0]
    call    t16c_chk
    mov     rdi, rbx
    call    sculk_sensor_get_power
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_pw0]
    call    t16c_chk
    mov     rdi, rbx
    call    sculk_sensor_get_phase_ticks
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_pt0]
    call    t16c_chk
    mov     rdi, rbx
    call    sculk_sensor_get_cooldown
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_cd0]
    call    t16c_chk
    mov     rdi, rbx
    call    sculk_sensor_is_active
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_ia0]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 16
    call    sculk_sensor_activate
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_a16]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 15
    call    sculk_sensor_activate
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ss_a15]
    call    t16c_chk
    mov     rdi, rbx
    call    sculk_sensor_get_phase
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ss_ph1]
    call    t16c_chk
    mov     rdi, rbx
    call    sculk_sensor_get_power
    mov     edi, eax
    mov     esi, 15
    lea     rdx, [rip + n_ss_pw15]
    call    t16c_chk
    mov     rdi, rbx
    call    sculk_sensor_get_phase_ticks
    mov     edi, eax
    mov     esi, 40
    lea     rdx, [rip + n_ss_pt40]
    call    t16c_chk
    mov     rdi, rbx
    call    sculk_sensor_is_active
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ss_ia1]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 5
    call    sculk_sensor_activate
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ss_rst]
    call    t16c_chk
    mov     rdi, rbx
    call    sculk_sensor_get_power
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_ss_pw5]
    call    t16c_chk
    mov     rdi, rbx
    call    sculk_sensor_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ss_t1]
    call    t16c_chk
    mov     rdi, rbx
    call    sculk_sensor_get_phase_ticks
    mov     edi, eax
    mov     esi, 39
    lea     rdx, [rip + n_ss_pt39]
    call    t16c_chk
    mov     dword ptr [rbx + 8], 1
    mov     rdi, rbx
    call    sculk_sensor_tick
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_ss_t2]
    call    t16c_chk
    mov     rdi, rbx
    call    sculk_sensor_get_phase
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_ss_ph2]
    call    t16c_chk
    mov     rdi, rbx
    call    sculk_sensor_get_power
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_pw0b]
    call    t16c_chk
    mov     rdi, rbx
    call    sculk_sensor_get_cooldown
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ss_c1]
    call    t16c_chk
    mov     rdi, rbx
    call    sculk_sensor_is_active
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_ia0b]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 3
    call    sculk_sensor_activate
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_acd]
    call    t16c_chk
    mov     rdi, rbx
    call    sculk_sensor_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_t3]
    call    t16c_chk
    mov     rdi, rbx
    call    sculk_sensor_get_phase
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_ph0b]
    call    t16c_chk
    mov     rdi, rbx
    call    sculk_sensor_get_cooldown
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_c0]
    call    t16c_chk
    mov     rdi, rbx
    xor     esi, esi
    call    sculk_sensor_activate
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ss_a0]
    call    t16c_chk
    xor     edi, edi
    xor     esi, esi
    call    sculk_sensor_activate
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_an]
    call    t16c_chk
    xor     edi, edi
    call    sculk_sensor_tick
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ss_tn]
    call    t16c_chk
    xor     edi, edi
    call    sculk_sensor_get_phase
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ss_gn]
    call    t16c_chk
    xor     edi, edi
    call    sculk_sensor_get_power
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ss_pn]
    call    t16c_chk
    xor     edi, edi
    call    sculk_sensor_get_phase_ticks
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ss_ptn]
    call    t16c_chk
    xor     edi, edi
    call    sculk_sensor_get_cooldown
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ss_cn]
    call    t16c_chk
    xor     edi, edi
    call    sculk_sensor_is_active
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_ian]
    call    t16c_chk
    # copy/equals
    call    sculk_sensor_create
    mov     r12, rax
    mov     rdi, rbx
    mov     esi, 7
    call    sculk_sensor_activate
    mov     dword ptr [rbx + 8], 33
    xor     edi, edi
    mov     rsi, rbx
    call    sculk_sensor_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_cpn]
    call    t16c_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    sculk_sensor_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ss_cp]
    call    t16c_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    sculk_sensor_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ss_eq]
    call    t16c_chk
    mov     rdi, r12
    call    sculk_sensor_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    sculk_sensor_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_eq0]
    call    t16c_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    sculk_sensor_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ss_cp2]
    call    t16c_chk
    # serialize rbx active power7 pt33
    xor     edi, edi
    lea     rsi, [rip + s16c_buf]
    mov     edx, 32
    call    sculk_sensor_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_sern]
    call    t16c_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16c_buf]
    mov     edx, 31
    call    sculk_sensor_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_serc]
    call    t16c_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16c_buf]
    mov     edx, 32
    call    sculk_sensor_serialize
    mov     edi, eax
    mov     esi, 32
    lea     rdx, [rip + n_ss_ser]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf]
    mov     esi, 0x31534353
    lea     rdx, [rip + n_ss_serm]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf + 4]
    mov     esi, 1
    lea     rdx, [rip + n_ss_serph]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf + 8]
    mov     esi, 7
    lea     rdx, [rip + n_ss_serpw]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf + 12]
    mov     esi, 33
    lea     rdx, [rip + n_ss_serpt]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf + 16]
    xor     esi, esi
    lea     rdx, [rip + n_ss_sercd]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf + 20]
    xor     esi, esi
    lea     rdx, [rip + n_ss_serr]
    call    t16c_chk
    # invalid serialize variants via fresh object r13
    call    sculk_sensor_create
    mov     r13, rax
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    mov     rdi, r13
    lea     rsi, [rip + s16c_buf2]
    mov     edx, 32
    call    sculk_sensor_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_serb1]
    call    t16c_chk
    mov     dword ptr [r13 + 4], 0
    mov     dword ptr [r13 + 8], 1
    mov     rdi, r13
    lea     rsi, [rip + s16c_buf2]
    mov     edx, 32
    call    sculk_sensor_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_serb2]
    call    t16c_chk
    mov     dword ptr [r13 + 8], 0
    mov     dword ptr [r13 + 0], 2
    mov     dword ptr [r13 + 12], 0
    mov     rdi, r13
    lea     rsi, [rip + s16c_buf2]
    mov     edx, 32
    call    sculk_sensor_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_serb3]
    call    t16c_chk
    mov     dword ptr [r13 + 12], 1
    mov     dword ptr [r13 + 4], 1
    mov     rdi, r13
    lea     rsi, [rip + s16c_buf2]
    mov     edx, 32
    call    sculk_sensor_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_serb4]
    call    t16c_chk
    mov     dword ptr [r13 + 4], 0
    mov     dword ptr [r13 + 12], 1
    mov     dword ptr [r13 + 0], 3
    mov     rdi, r13
    lea     rsi, [rip + s16c_buf2]
    mov     edx, 32
    call    sculk_sensor_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_serb5]
    call    t16c_chk
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 16
    mov     dword ptr [r13 + 8], 5
    mov     dword ptr [r13 + 12], 0
    mov     rdi, r13
    lea     rsi, [rip + s16c_buf2]
    mov     edx, 32
    call    sculk_sensor_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_serb6]
    call    t16c_chk
    mov     dword ptr [r13 + 4], 1
    mov     dword ptr [r13 + 8], 41
    mov     rdi, r13
    lea     rsi, [rip + s16c_buf2]
    mov     edx, 32
    call    sculk_sensor_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_serb7]
    call    t16c_chk
    mov     dword ptr [r13 + 8], 5
    mov     dword ptr [r13 + 12], 21
    mov     rdi, r13
    lea     rsi, [rip + s16c_buf2]
    mov     edx, 32
    call    sculk_sensor_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_serb8]
    call    t16c_chk
    mov     dword ptr [r13 + 12], 0
    mov     dword ptr [r13 + 8], 0
    mov     rdi, r13
    lea     rsi, [rip + s16c_buf2]
    mov     edx, 32
    call    sculk_sensor_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_serb9]
    call    t16c_chk
    mov     dword ptr [r13 + 8], 5
    mov     dword ptr [r13 + 12], 1
    mov     rdi, r13
    lea     rsi, [rip + s16c_buf2]
    mov     edx, 32
    call    sculk_sensor_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ss_serb10]
    call    t16c_chk
    # deser
    lea     rdi, [rip + s16c_buf]
    mov     esi, 31
    call    sculk_sensor_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ss_den]
    call    t16c_chk
    lea     rdi, [rip + s16c_buf2]
    lea     rsi, [rip + s16c_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16c_buf2], 0x31534354
    lea     rdi, [rip + s16c_buf2]
    mov     esi, 32
    call    sculk_sensor_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ss_dem]
    call    t16c_chk
    lea     rdi, [rip + s16c_buf]
    mov     esi, 32
    call    sculk_sensor_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ss_de]
    call    t16c_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    sculk_sensor_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ss_deeq]
    call    t16c_chk
    mov     rdi, r12
    call    sculk_sensor_get_phase
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ss_de_ph]
    call    t16c_chk
    mov     rdi, r12
    call    sculk_sensor_get_power
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + n_ss_de_pw]
    call    t16c_chk
    mov     rdi, r12
    call    sculk_sensor_get_phase_ticks
    mov     edi, eax
    mov     esi, 33
    lea     rdx, [rip + n_ss_de_pt]
    call    t16c_chk
    # invalid deser variants
    lea     rdi, [rip + s16c_buf2]
    lea     rsi, [rip + s16c_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16c_buf2 + 4], 3
    lea     rdi, [rip + s16c_buf2]
    mov     esi, 32
    call    sculk_sensor_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ss_deb1]
    call    t16c_chk
    lea     rdi, [rip + s16c_buf2]
    lea     rsi, [rip + s16c_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16c_buf2 + 12], 0
    lea     rdi, [rip + s16c_buf2]
    mov     esi, 32
    call    sculk_sensor_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ss_deb2]
    call    t16c_chk
    lea     rdi, [rip + s16c_buf2]
    lea     rsi, [rip + s16c_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16c_buf2 + 4], 2
    mov     dword ptr [rip + s16c_buf2 + 8], 0
    mov     dword ptr [rip + s16c_buf2 + 12], 0
    mov     dword ptr [rip + s16c_buf2 + 16], 0
    lea     rdi, [rip + s16c_buf2]
    mov     esi, 32
    call    sculk_sensor_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ss_deb3]
    call    t16c_chk
    lea     rdi, [rip + s16c_buf2]
    lea     rsi, [rip + s16c_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16c_buf2 + 4], 0
    mov     dword ptr [rip + s16c_buf2 + 8], 1
    mov     dword ptr [rip + s16c_buf2 + 12], 0
    mov     dword ptr [rip + s16c_buf2 + 16], 0
    lea     rdi, [rip + s16c_buf2]
    mov     esi, 32
    call    sculk_sensor_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ss_deb4]
    call    t16c_chk
    lea     rdi, [rip + s16c_buf2]
    lea     rsi, [rip + s16c_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16c_buf2 + 16], 1
    lea     rdi, [rip + s16c_buf2]
    mov     esi, 32
    call    sculk_sensor_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ss_deb5]
    call    t16c_chk

# ============================ spawner ======================================
    call    spawner_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sp_cre]
    call    t16c_chk
    mov     edi, dword ptr [rbx + 0]
    xor     esi, esi
    lea     rdx, [rip + n_sp_e0]
    call    t16c_chk
    mov     edi, dword ptr [rbx + 4]
    mov     esi, 20
    lea     rdx, [rip + n_sp_d20]
    call    t16c_chk
    mov     edi, dword ptr [rbx + 8]
    mov     esi, 200
    lea     rdx, [rip + n_sp_min200]
    call    t16c_chk
    mov     edi, dword ptr [rbx + 12]
    mov     esi, 800
    lea     rdx, [rip + n_sp_max800]
    call    t16c_chk
    mov     edi, dword ptr [rbx + 16]
    mov     esi, 4
    lea     rdx, [rip + n_sp_cnt4]
    call    t16c_chk
    mov     edi, dword ptr [rbx + 20]
    mov     esi, 6
    lea     rdx, [rip + n_sp_nb6]
    call    t16c_chk
    mov     edi, dword ptr [rbx + 24]
    mov     esi, 16
    lea     rdx, [rip + n_sp_pr16]
    call    t16c_chk
    mov     edi, dword ptr [rbx + 28]
    mov     esi, 4
    lea     rdx, [rip + n_sp_sr4]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, -1
    call    spawner_set_entity
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_entn]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 42
    call    spawner_set_entity
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sp_ent42]
    call    t16c_chk
    mov     rdi, rbx
    call    spawner_get_entity
    mov     edi, eax
    mov     esi, 42
    lea     rdx, [rip + n_sp_gent]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 500
    mov     edx, 300
    call    spawner_set_delays
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_dln]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, -1
    mov     edx, 300
    call    spawner_set_delays
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_dlneg]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 100
    mov     edx, 1001
    call    spawner_set_delays
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_dlbig]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 100
    mov     edx, 300
    call    spawner_set_delays
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sp_dl]
    call    t16c_chk
    mov     rdi, rbx
    call    spawner_get_min_delay
    mov     edi, eax
    mov     esi, 100
    lea     rdx, [rip + n_sp_gmin]
    call    t16c_chk
    mov     rdi, rbx
    call    spawner_get_max_delay
    mov     edi, eax
    mov     esi, 300
    lea     rdx, [rip + n_sp_gmax]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, -1
    call    spawner_set_delay
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_sdneg]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 1001
    call    spawner_set_delay
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_sdbig]
    call    t16c_chk
    mov     rdi, rbx
    xor     esi, esi
    call    spawner_set_delay
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sp_sd0]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 5
    call    spawner_can_spawn
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sp_cs1]
    call    t16c_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 5
    call    spawner_can_spawn
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_cs_p0]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 6
    call    spawner_can_spawn
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_cs_nb]
    call    t16c_chk
    mov     rdi, rbx
    xor     esi, esi
    call    spawner_set_entity
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 5
    call    spawner_can_spawn
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_cs_ne]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 42
    call    spawner_set_entity
    mov     rdi, rbx
    mov     esi, 1
    call    spawner_set_delay
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sp_sd1]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 5
    call    spawner_can_spawn
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_cs_dl]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 2
    call    spawner_set_delay
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sp_sd2]
    call    t16c_chk
    mov     rdi, rbx
    call    spawner_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sp_tk1]
    call    t16c_chk
    mov     rdi, rbx
    call    spawner_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_tk2]
    call    t16c_chk
    mov     rdi, rbx
    call    spawner_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_tk3]
    call    t16c_chk
    xor     edi, edi
    call    spawner_tick
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_sp_tkn]
    call    t16c_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 5
    mov     ecx, 16
    mov     r8d, 4
    call    spawner_set_ranges
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_sr_c0]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 101
    mov     ecx, 16
    mov     r8d, 4
    call    spawner_set_ranges
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_sr_nb]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 6
    mov     ecx, 129
    mov     r8d, 4
    call    spawner_set_ranges
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_sr_pr]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 6
    mov     ecx, 16
    xor     r8d, r8d
    call    spawner_set_ranges
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_sr_sr]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 10
    mov     edx, 20
    mov     ecx, 32
    mov     r8d, 8
    call    spawner_set_ranges
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sp_sr]
    call    t16c_chk
    mov     edi, dword ptr [rbx + 16]
    mov     esi, 10
    lea     rdx, [rip + n_sp_r_cnt]
    call    t16c_chk
    mov     edi, dword ptr [rbx + 20]
    mov     esi, 20
    lea     rdx, [rip + n_sp_r_nb]
    call    t16c_chk
    mov     edi, dword ptr [rbx + 24]
    mov     esi, 32
    lea     rdx, [rip + n_sp_r_pr]
    call    t16c_chk
    mov     edi, dword ptr [rbx + 28]
    mov     esi, 8
    lea     rdx, [rip + n_sp_r_sr]
    call    t16c_chk
    # copy/equals
    call    spawner_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    spawner_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_cpn]
    call    t16c_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    spawner_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sp_cp]
    call    t16c_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    spawner_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sp_eq]
    call    t16c_chk
    mov     rdi, r12
    xor     esi, esi
    call    spawner_set_entity
    mov     rdi, r12
    mov     rsi, rbx
    call    spawner_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_eq0]
    call    t16c_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    spawner_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sp_cp2]
    call    t16c_chk
    # serialize fresh r12 with entity77 delay0 defaults
    mov     rdi, r12
    call    spawner_clear
    mov     rdi, r12
    mov     esi, 77
    call    spawner_set_entity
    mov     rdi, r12
    mov     esi, 20
    call    spawner_set_delay
    mov     rdi, r12
    mov     esi, 200
    mov     edx, 800
    call    spawner_set_delays
    mov     rdi, r12
    mov     esi, 4
    mov     edx, 6
    mov     ecx, 16
    mov     r8d, 4
    call    spawner_set_ranges
    mov     rdi, r12
    xor     esi, esi
    call    spawner_set_delay
    xor     edi, edi
    lea     rsi, [rip + s16c_buf]
    mov     edx, 48
    call    spawner_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_sern]
    call    t16c_chk
    mov     rdi, r12
    lea     rsi, [rip + s16c_buf]
    mov     edx, 47
    call    spawner_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_serc]
    call    t16c_chk
    mov     rdi, r12
    lea     rsi, [rip + s16c_buf]
    mov     edx, 48
    call    spawner_serialize
    mov     edi, eax
    mov     esi, 48
    lea     rdx, [rip + n_sp_ser]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf]
    mov     esi, 0x31575053
    lea     rdx, [rip + n_sp_serm]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf + 4]
    mov     esi, 77
    lea     rdx, [rip + n_sp_sere]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf + 8]
    xor     esi, esi
    lea     rdx, [rip + n_sp_serd]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf + 12]
    mov     esi, 200
    lea     rdx, [rip + n_sp_sermin]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf + 16]
    mov     esi, 800
    lea     rdx, [rip + n_sp_sermax]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf + 20]
    mov     esi, 4
    lea     rdx, [rip + n_sp_sercnt]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf + 24]
    mov     esi, 6
    lea     rdx, [rip + n_sp_sernb]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf + 28]
    mov     esi, 16
    lea     rdx, [rip + n_sp_serpr]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf + 32]
    mov     esi, 4
    lea     rdx, [rip + n_sp_sersr]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf + 36]
    xor     esi, esi
    lea     rdx, [rip + n_sp_serrs]
    call    t16c_chk
    # invalid serialize variants
    mov     dword ptr [r12 + 0], -1
    mov     rdi, r12
    lea     rsi, [rip + s16c_buf2]
    mov     edx, 48
    call    spawner_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_serb1]
    call    t16c_chk
    mov     dword ptr [r12 + 0], 77
    mov     dword ptr [r12 + 4], 1001
    mov     rdi, r12
    lea     rsi, [rip + s16c_buf2]
    mov     edx, 48
    call    spawner_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_serb2]
    call    t16c_chk
    mov     dword ptr [r12 + 4], 0
    mov     dword ptr [r12 + 8], 500
    mov     dword ptr [r12 + 12], 300
    mov     rdi, r12
    lea     rsi, [rip + s16c_buf2]
    mov     edx, 48
    call    spawner_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_serb3]
    call    t16c_chk
    mov     dword ptr [r12 + 8], 200
    mov     dword ptr [r12 + 12], 800
    mov     dword ptr [r12 + 16], 0
    mov     rdi, r12
    lea     rsi, [rip + s16c_buf2]
    mov     edx, 48
    call    spawner_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_serb4]
    call    t16c_chk
    mov     dword ptr [r12 + 16], 4
    mov     dword ptr [r12 + 20], 101
    mov     rdi, r12
    lea     rsi, [rip + s16c_buf2]
    mov     edx, 48
    call    spawner_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_serb5]
    call    t16c_chk
    mov     dword ptr [r12 + 20], 6
    mov     dword ptr [r12 + 24], 129
    mov     rdi, r12
    lea     rsi, [rip + s16c_buf2]
    mov     edx, 48
    call    spawner_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_serb6]
    call    t16c_chk
    mov     dword ptr [r12 + 24], 16
    mov     dword ptr [r12 + 28], 0
    mov     rdi, r12
    lea     rsi, [rip + s16c_buf2]
    mov     edx, 48
    call    spawner_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_sp_serb7]
    call    t16c_chk
    mov     dword ptr [r12 + 28], 4
    # restore valid from buf via deser
    lea     rdi, [rip + s16c_buf]
    mov     esi, 47
    call    spawner_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sp_den]
    call    t16c_chk
    lea     rdi, [rip + s16c_buf2]
    lea     rsi, [rip + s16c_buf]
    mov     edx, 48
    call    rt_memcpy
    mov     dword ptr [rip + s16c_buf2], 0x31575054
    lea     rdi, [rip + s16c_buf2]
    mov     esi, 48
    call    spawner_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sp_dem]
    call    t16c_chk
    lea     rdi, [rip + s16c_buf]
    mov     esi, 48
    call    spawner_deserialize
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sp_de]
    call    t16c_chk
    mov     rdi, r13
    mov     rsi, r12
    call    spawner_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_sp_deeq]
    call    t16c_chk
    mov     rdi, r13
    call    spawner_get_entity
    mov     edi, eax
    mov     esi, 77
    lea     rdx, [rip + n_sp_dee]
    call    t16c_chk
    # invalid deser variants (s16c_buf2 copied from valid s16c_buf each time)
    lea     rdi, [rip + s16c_buf2]
    lea     rsi, [rip + s16c_buf]
    mov     edx, 48
    call    rt_memcpy
    mov     dword ptr [rip + s16c_buf2 + 4], -1
    lea     rdi, [rip + s16c_buf2]
    mov     esi, 48
    call    spawner_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sp_deb1]
    call    t16c_chk
    lea     rdi, [rip + s16c_buf2]
    lea     rsi, [rip + s16c_buf]
    mov     edx, 48
    call    rt_memcpy
    mov     dword ptr [rip + s16c_buf2 + 8], 1001
    lea     rdi, [rip + s16c_buf2]
    mov     esi, 48
    call    spawner_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sp_deb2]
    call    t16c_chk
    lea     rdi, [rip + s16c_buf2]
    lea     rsi, [rip + s16c_buf]
    mov     edx, 48
    call    rt_memcpy
    mov     dword ptr [rip + s16c_buf2 + 12], 500
    mov     dword ptr [rip + s16c_buf2 + 16], 300
    lea     rdi, [rip + s16c_buf2]
    mov     esi, 48
    call    spawner_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sp_deb3]
    call    t16c_chk
    lea     rdi, [rip + s16c_buf2]
    lea     rsi, [rip + s16c_buf]
    mov     edx, 48
    call    rt_memcpy
    mov     dword ptr [rip + s16c_buf2 + 20], 0
    lea     rdi, [rip + s16c_buf2]
    mov     esi, 48
    call    spawner_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sp_deb4]
    call    t16c_chk
    lea     rdi, [rip + s16c_buf2]
    lea     rsi, [rip + s16c_buf]
    mov     edx, 48
    call    rt_memcpy
    mov     dword ptr [rip + s16c_buf2 + 24], 101
    lea     rdi, [rip + s16c_buf2]
    mov     esi, 48
    call    spawner_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sp_deb5]
    call    t16c_chk
    lea     rdi, [rip + s16c_buf2]
    lea     rsi, [rip + s16c_buf]
    mov     edx, 48
    call    rt_memcpy
    mov     dword ptr [rip + s16c_buf2 + 28], 129
    lea     rdi, [rip + s16c_buf2]
    mov     esi, 48
    call    spawner_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sp_deb6]
    call    t16c_chk
    lea     rdi, [rip + s16c_buf2]
    lea     rsi, [rip + s16c_buf]
    mov     edx, 48
    call    rt_memcpy
    mov     dword ptr [rip + s16c_buf2 + 32], 0
    lea     rdi, [rip + s16c_buf2]
    mov     esi, 48
    call    spawner_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sp_deb7]
    call    t16c_chk

# ============================ written_book =================================
    call    written_book_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_wb_cre]
    call    t16c_chk
    mov     rdi, rbx
    call    written_book_get_pages
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_wb_p1]
    call    t16c_chk
    mov     rdi, rbx
    call    written_book_get_generation
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wb_g0]
    call    t16c_chk
    mov     rdi, rbx
    call    written_book_is_resolved
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wb_r0]
    call    t16c_chk
    mov     rdi, rbx
    call    written_book_get_author
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wb_a0]
    call    t16c_chk
    mov     rdi, rbx
    call    written_book_get_title_hash
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wb_h0]
    call    t16c_chk
    mov     rdi, rbx
    xor     esi, esi
    call    written_book_set_pages
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wb_sp0]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 101
    call    written_book_set_pages
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wb_sp101]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 50
    call    written_book_set_pages
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_wb_sp50]
    call    t16c_chk
    mov     rdi, rbx
    call    written_book_get_pages
    mov     edi, eax
    mov     esi, 50
    lea     rdx, [rip + n_wb_gp50]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 4
    call    written_book_set_generation
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wb_sg4]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 2
    call    written_book_set_generation
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_wb_sg2]
    call    t16c_chk
    mov     rdi, rbx
    call    written_book_get_generation
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_wb_gg2]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 2
    call    written_book_set_resolved
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wb_sr2]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 1
    call    written_book_set_resolved
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_wb_sr1]
    call    t16c_chk
    mov     rdi, rbx
    call    written_book_is_resolved
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_wb_ir1]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, -1
    call    written_book_set_author
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wb_sa_neg]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 123
    call    written_book_set_author
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_wb_sa123]
    call    t16c_chk
    mov     rdi, rbx
    call    written_book_get_author
    mov     edi, eax
    mov     esi, 123
    lea     rdx, [rip + n_wb_ga123]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 0x12345678
    call    written_book_set_title_hash
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_wb_sh]
    call    t16c_chk
    mov     rdi, rbx
    call    written_book_get_title_hash
    mov     edi, eax
    mov     esi, 0x12345678
    lea     rdx, [rip + n_wb_gh]
    call    t16c_chk
    mov     rdi, rbx
    call    written_book_copy_to
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_wb_cp]
    call    t16c_chk
    mov     rdi, rbx
    call    written_book_get_generation
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_wb_gg3]
    call    t16c_chk
    mov     rdi, rbx
    call    written_book_copy_to
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wb_cp0]
    call    t16c_chk
    mov     rdi, rbx
    call    written_book_get_generation
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_wb_gg3b]
    call    t16c_chk
    # copy/equals on r12
    call    written_book_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    written_book_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wb_cpn]
    call    t16c_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    written_book_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_wb_cpr]
    call    t16c_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    written_book_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_wb_eq]
    call    t16c_chk
    mov     rdi, r12
    mov     esi, 51
    call    written_book_set_pages
    mov     rdi, r12
    mov     rsi, rbx
    call    written_book_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wb_eq0]
    call    t16c_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    written_book_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_wb_cp2]
    call    t16c_chk
    # serialize rbx pages50 gen3? set gen2 for expected
    mov     rdi, rbx
    mov     esi, 2
    call    written_book_set_generation
    xor     edi, edi
    lea     rsi, [rip + s16c_buf]
    mov     edx, 32
    call    written_book_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wb_sern]
    call    t16c_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16c_buf]
    mov     edx, 31
    call    written_book_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wb_serc]
    call    t16c_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16c_buf]
    mov     edx, 32
    call    written_book_serialize
    mov     edi, eax
    mov     esi, 32
    lea     rdx, [rip + n_wb_ser]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf]
    mov     esi, 0x314B4257
    lea     rdx, [rip + n_wb_serm]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf + 4]
    mov     esi, 50
    lea     rdx, [rip + n_wb_serp]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf + 8]
    mov     esi, 2
    lea     rdx, [rip + n_wb_serg]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf + 12]
    mov     esi, 1
    lea     rdx, [rip + n_wb_serr]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf + 16]
    mov     esi, 123
    lea     rdx, [rip + n_wb_sera]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf + 20]
    mov     esi, 0x12345678
    lea     rdx, [rip + n_wb_serh]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf + 24]
    xor     esi, esi
    lea     rdx, [rip + n_wb_serrs]
    call    t16c_chk
    # invalid serialize
    mov     dword ptr [rbx + 0], 0
    mov     rdi, rbx
    lea     rsi, [rip + s16c_buf2]
    mov     edx, 32
    call    written_book_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wb_serb1]
    call    t16c_chk
    mov     dword ptr [rbx + 0], 101
    mov     rdi, rbx
    lea     rsi, [rip + s16c_buf2]
    mov     edx, 32
    call    written_book_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wb_serb2]
    call    t16c_chk
    mov     dword ptr [rbx + 0], 50
    mov     dword ptr [rbx + 4], 4
    mov     rdi, rbx
    lea     rsi, [rip + s16c_buf2]
    mov     edx, 32
    call    written_book_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wb_serb3]
    call    t16c_chk
    mov     dword ptr [rbx + 4], 2
    mov     dword ptr [rbx + 8], 2
    mov     rdi, rbx
    lea     rsi, [rip + s16c_buf2]
    mov     edx, 32
    call    written_book_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wb_serb4]
    call    t16c_chk
    mov     dword ptr [rbx + 8], 1
    mov     dword ptr [rbx + 12], -1
    mov     rdi, rbx
    lea     rsi, [rip + s16c_buf2]
    mov     edx, 32
    call    written_book_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wb_serb5]
    call    t16c_chk
    mov     dword ptr [rbx + 0], 50
    mov     dword ptr [rbx + 4], 2
    mov     dword ptr [rbx + 8], 1
    mov     dword ptr [rbx + 12], 123
    # deser
    lea     rdi, [rip + s16c_buf]
    mov     esi, 31
    call    written_book_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_wb_den]
    call    t16c_chk
    lea     rdi, [rip + s16c_buf2]
    lea     rsi, [rip + s16c_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16c_buf2], 0x314B4258
    lea     rdi, [rip + s16c_buf2]
    mov     esi, 32
    call    written_book_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_wb_dem]
    call    t16c_chk
    lea     rdi, [rip + s16c_buf]
    mov     esi, 32
    call    written_book_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_wb_de]
    call    t16c_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    written_book_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_wb_deeq]
    call    t16c_chk
    mov     rdi, r12
    call    written_book_get_pages
    mov     edi, eax
    mov     esi, 50
    lea     rdx, [rip + n_wb_dep50]
    call    t16c_chk
    mov     rdi, r12
    call    written_book_get_generation
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_wb_dep2]
    call    t16c_chk
    mov     rdi, r12
    call    written_book_is_resolved
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_wb_dep1]
    call    t16c_chk
    mov     rdi, r12
    call    written_book_get_author
    mov     edi, eax
    mov     esi, 123
    lea     rdx, [rip + n_wb_dea123]
    call    t16c_chk
    # invalid deser variants
    lea     rdi, [rip + s16c_buf2]
    lea     rsi, [rip + s16c_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16c_buf2 + 4], 101
    lea     rdi, [rip + s16c_buf2]
    mov     esi, 32
    call    written_book_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_wb_deb1]
    call    t16c_chk
    lea     rdi, [rip + s16c_buf2]
    lea     rsi, [rip + s16c_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16c_buf2 + 8], 4
    lea     rdi, [rip + s16c_buf2]
    mov     esi, 32
    call    written_book_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_wb_deb2]
    call    t16c_chk
    lea     rdi, [rip + s16c_buf2]
    lea     rsi, [rip + s16c_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16c_buf2 + 12], 2
    lea     rdi, [rip + s16c_buf2]
    mov     esi, 32
    call    written_book_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_wb_deb3]
    call    t16c_chk
    lea     rdi, [rip + s16c_buf2]
    lea     rsi, [rip + s16c_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16c_buf2 + 16], -1
    lea     rdi, [rip + s16c_buf2]
    mov     esi, 32
    call    written_book_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_wb_deb4]
    call    t16c_chk

# ============================ map_item =====================================
    call    map_item_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_mi_cre]
    call    t16c_chk
    mov     rdi, rbx
    call    map_item_get_id
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_mi_i0]
    call    t16c_chk
    mov     rdi, rbx
    call    map_item_get_scale
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_mi_s0]
    call    t16c_chk
    mov     edi, dword ptr [rbx + 8]
    xor     esi, esi
    lea     rdx, [rip + n_mi_f0]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, -1
    call    map_item_set_id
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_mi_sin]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 7
    call    map_item_set_id
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_mi_si7]
    call    t16c_chk
    mov     rdi, rbx
    call    map_item_get_id
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + n_mi_gi7]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 5
    call    map_item_set_scale
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_mi_ss5]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 2
    call    map_item_set_scale
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_mi_ss2]
    call    t16c_chk
    mov     rdi, rbx
    call    map_item_get_scale
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_mi_gs2]
    call    t16c_chk
    mov     rdi, rbx
    call    map_item_scale_up
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_mi_su1]
    call    t16c_chk
    mov     rdi, rbx
    call    map_item_get_scale
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_mi_gs3]
    call    t16c_chk
    mov     rdi, rbx
    call    map_item_scale_up
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_mi_su2]
    call    t16c_chk
    mov     rdi, rbx
    call    map_item_get_scale
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_mi_gs4]
    call    t16c_chk
    mov     rdi, rbx
    call    map_item_scale_up
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_mi_su0]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 2
    call    map_item_set_locked
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_mi_sl2]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 1
    call    map_item_set_locked
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_mi_sl1]
    call    t16c_chk
    mov     rdi, rbx
    call    map_item_is_locked
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_mi_il1]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 1
    call    map_item_set_tracking
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_mi_st1]
    call    t16c_chk
    mov     rdi, rbx
    call    map_item_is_tracking
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_mi_it1]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 1
    call    map_item_set_unlimited
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_mi_sun1]
    call    t16c_chk
    mov     rdi, rbx
    call    map_item_is_unlimited
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_mi_iun1]
    call    t16c_chk
    mov     rdi, rbx
    xor     esi, esi
    call    map_item_set_tracking
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_mi_st0]
    call    t16c_chk
    mov     rdi, rbx
    call    map_item_is_tracking
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_mi_it0]
    call    t16c_chk
    mov     rdi, rbx
    call    map_item_is_locked
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_mi_il1b]
    call    t16c_chk
    mov     rdi, rbx
    mov     esi, 1
    call    map_item_set_tracking
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_mi_ste1]
    call    t16c_chk
    # serialize flags=7
    xor     edi, edi
    lea     rsi, [rip + s16c_buf]
    mov     edx, 24
    call    map_item_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_mi_sern]
    call    t16c_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16c_buf]
    mov     edx, 23
    call    map_item_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_mi_serc]
    call    t16c_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16c_buf]
    mov     edx, 24
    call    map_item_serialize
    mov     edi, eax
    mov     esi, 24
    lea     rdx, [rip + n_mi_ser]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf]
    mov     esi, 0x3150414D
    lea     rdx, [rip + n_mi_serm]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf + 4]
    mov     esi, 7
    lea     rdx, [rip + n_mi_seri]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf + 8]
    mov     esi, 4
    lea     rdx, [rip + n_mi_sers]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf + 12]
    mov     esi, 7
    lea     rdx, [rip + n_mi_serf]
    call    t16c_chk
    mov     edi, dword ptr [rip + s16c_buf + 16]
    xor     esi, esi
    lea     rdx, [rip + n_mi_serr]
    call    t16c_chk
    # invalid serialize
    call    map_item_create
    mov     r13, rax
    mov     dword ptr [r13 + 8], 8
    mov     rdi, r13
    lea     rsi, [rip + s16c_buf2]
    mov     edx, 24
    call    map_item_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_mi_serb1]
    call    t16c_chk
    mov     dword ptr [r13 + 8], 0
    mov     dword ptr [r13 + 4], 5
    mov     rdi, r13
    lea     rsi, [rip + s16c_buf2]
    mov     edx, 24
    call    map_item_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_mi_serb2]
    call    t16c_chk
    mov     dword ptr [r13 + 4], 0
    mov     dword ptr [r13 + 0], -1
    mov     rdi, r13
    lea     rsi, [rip + s16c_buf2]
    mov     edx, 24
    call    map_item_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_mi_serb3]
    call    t16c_chk
    # copy/equals
    call    map_item_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    map_item_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_mi_cpn]
    call    t16c_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    map_item_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_mi_cp]
    call    t16c_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    map_item_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_mi_eq]
    call    t16c_chk
    mov     rdi, r12
    xor     esi, esi
    call    map_item_set_locked
    mov     rdi, r12
    mov     rsi, rbx
    call    map_item_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_mi_eq0]
    call    t16c_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    map_item_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_mi_cp2]
    call    t16c_chk
    # deser
    lea     rdi, [rip + s16c_buf]
    mov     esi, 23
    call    map_item_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_mi_den]
    call    t16c_chk
    lea     rdi, [rip + s16c_buf2]
    lea     rsi, [rip + s16c_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16c_buf2], 0x3150414E
    lea     rdi, [rip + s16c_buf2]
    mov     esi, 24
    call    map_item_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_mi_dem]
    call    t16c_chk
    lea     rdi, [rip + s16c_buf]
    mov     esi, 24
    call    map_item_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_mi_de]
    call    t16c_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    map_item_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_mi_deeq]
    call    t16c_chk
    mov     rdi, r12
    call    map_item_get_id
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + n_mi_dei]
    call    t16c_chk
    mov     rdi, r12
    call    map_item_get_scale
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_mi_des]
    call    t16c_chk
    mov     edi, dword ptr [r12 + 8]
    mov     esi, 7
    lea     rdx, [rip + n_mi_def]
    call    t16c_chk
    lea     rdi, [rip + s16c_buf2]
    lea     rsi, [rip + s16c_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16c_buf2 + 12], 8
    lea     rdi, [rip + s16c_buf2]
    mov     esi, 24
    call    map_item_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_mi_deb1]
    call    t16c_chk
    lea     rdi, [rip + s16c_buf2]
    lea     rsi, [rip + s16c_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16c_buf2 + 8], 5
    lea     rdi, [rip + s16c_buf2]
    mov     esi, 24
    call    map_item_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_mi_deb2]
    call    t16c_chk
    lea     rdi, [rip + s16c_buf2]
    lea     rsi, [rip + s16c_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16c_buf2 + 4], -1
    lea     rdi, [rip + s16c_buf2]
    mov     esi, 24
    call    map_item_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_mi_deb3]
    call    t16c_chk

    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
