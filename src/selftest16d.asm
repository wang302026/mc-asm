.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 16 batch D selftests: experience, food_data, item_cooldown, armor_stand
# ---------------------------------------------------------------------------

.section .bss
.align 16
s16d_buf:  .skip 192
s16d_buf2: .skip 192

.section .rodata
# experience
n_xp_cre: .asciz "experience.create.nonnull"
n_xp_l0:  .asciz "experience.create.level0"
n_xp_p0:  .asciz "experience.create.prog0"
n_xp_t0:  .asciz "experience.create.total0"
n_xp_n0:  .asciz "experience.points_to_next.level0_7"
n_xp_pm0: .asciz "experience.permille.level0_0"
n_xp_nd15:.asciz "experience.xp_needed.15_37"
n_xp_nd16:.asciz "experience.xp_needed.16_42"
n_xp_nd30:.asciz "experience.xp_needed.30_112"
n_xp_nd31:.asciz "experience.xp_needed.31_121"
n_xp_nd99:.asciz "experience.xp_needed.99_733"
n_xp_nd100:.asciz "experience.xp_needed.100_0"
n_xp_ndneg:.asciz "experience.xp_needed.neg_0"
n_xp_add5:.asciz "experience.add_xp.5_gain0"
n_xp_l0b: .asciz "experience.add_xp.5_level0"
n_xp_p5:  .asciz "experience.add_xp.5_prog5"
n_xp_t5:  .asciz "experience.add_xp.5_total5"
n_xp_n2:  .asciz "experience.points_to_next.after5_2"
n_xp_pm714:.asciz "experience.permille.after5_714"
n_xp_add2:.asciz "experience.add_xp.2_gain1"
n_xp_l1:  .asciz "experience.add_xp.2_level1"
n_xp_p0b: .asciz "experience.add_xp.2_prog0"
n_xp_t7:  .asciz "experience.add_xp.2_total7"
n_xp_n1:  .asciz "experience.points_to_next.level1_9"
n_xp_negadd:.asciz "experience.add_xp.neg_0"
n_xp_nulladd:.asciz "experience.add_xp.null_0"
n_xp_setbadp:.asciz "experience.set.bad_prog_0"
n_xp_setbadl:.asciz "experience.set.bad_level_0"
n_xp_setbadt:.asciz "experience.set.bad_total_0"
n_xp_setok:.asciz "experience.set.ok_1"
n_xp_pm333:.asciz "experience.permille.3of9_333"
n_xp_setcap:.asciz "experience.set.cap_1"
n_xp_ncap:.asciz "experience.points_to_next.cap_0"
n_xp_pmcap:.asciz "experience.permille.cap_1000"
n_xp_addcap:.asciz "experience.add_xp.at_cap_gain0"
n_xp_caplevel:.asciz "experience.add_xp.at_cap_level100"
n_xp_capprob: .asciz "experience.add_xp.at_cap_prog0"
n_xp_captotal:.asciz "experience.add_xp.at_cap_total"
n_xp_setcapbad:.asciz "experience.set.cap_extra_prog_0"
n_xp_cpnull: .asciz "experience.copy.null_0"
n_xp_cp:  .asciz "experience.copy.ret1"
n_xp_eq:  .asciz "experience.copy.equals1"
n_xp_eq0: .asciz "experience.mutated.equals0"
n_xp_cp2: .asciz "experience.copy.back_ret1"
n_xp_eqn: .asciz "experience.equals.null_0"
n_xp_sern:.asciz "experience.ser.null_0"
n_xp_serc:.asciz "experience.ser.cap23_0"
n_xp_sercap:.asciz "experience.ser.cap_0"
n_xp_ser: .asciz "experience.ser.len24"
n_xp_serm:.asciz "experience.ser.magic"
n_xp_serl:.asciz "experience.ser.level1"
n_xp_serp:.asciz "experience.ser.prog3"
n_xp_sert:.asciz "experience.ser.total20"
n_xp_serr:.asciz "experience.ser.reserved0"
n_xp_serbl:.asciz "experience.ser.level101_0"
n_xp_serbp:.asciz "experience.ser.prog9_0"
n_xp_serbt:.asciz "experience.ser.total_neg_0"
n_xp_serbc:.asciz "experience.ser.cap_extra_0"
n_xp_den:.asciz "experience.deser.len23_0"
n_xp_dem:.asciz "experience.deser.bad_magic_0"
n_xp_de:  .asciz "experience.deser.ok"
n_xp_deeq:.asciz "experience.deser.equals1"
n_xp_deb1:.asciz "experience.deser.level101_0"
n_xp_deb2:.asciz "experience.deser.prog9_0"
n_xp_deb3:.asciz "experience.deser.total_neg_0"
n_xp_deb4:.asciz "experience.deser.cap_extra_0"

# food_data
n_fd_cre: .asciz "food_data.create.nonnull"
n_fd_f20:.asciz "food_data.create.food20"
n_fd_s10:.asciz "food_data.create.sat10"
n_fd_e0:  .asciz "food_data.create.exh0"
n_fd_t0:  .asciz "food_data.create.timer0"
n_fd_nf:  .asciz "food_data.get_food.null_m1"
n_fd_ns:  .asciz "food_data.get_sat.null_m1"
n_fd_ne:  .asciz "food_data.get_exh.null_m1"
n_fd_nt:  .asciz "food_data.get_timer.null_m1"
n_fd_sf21:.asciz "food_data.set_food.21_0"
n_fd_sfn: .asciz "food_data.set_food.neg_0"
n_fd_sfnul:.asciz "food_data.set_food.null_0"
n_fd_sf19:.asciz "food_data.set_food.19_1"
n_fd_g19: .asciz "food_data.get_food.19"
n_fd_ss41:.asciz "food_data.set_sat.41_0"
n_fd_ssn: .asciz "food_data.set_sat.neg_0"
n_fd_sf0: .asciz "food_data.set_food.0_1"
n_fd_satclr:.asciz "food_data.set_food.0_clears_sat"
n_fd_sswhen0:.asciz "food_data.set_sat.1_at_food0_0"
n_fd_sf20:.asciz "food_data.set_food.20_1"
n_fd_ss10:.asciz "food_data.set_sat.10_1"
n_fd_ae_n:.asciz "food_data.add_exhaustion.neg_0"
n_fd_ae_nul:.asciz "food_data.add_exhaustion.null_0"
n_fd_ae15:.asciz "food_data.add_exhaustion.15_1"
n_fd_tk0: .asciz "food_data.tick.below_threshold_0"
n_fd_exh15:.asciz "food_data.get_exh.15"
n_fd_ae5: .asciz "food_data.add_exhaustion.5_1"
n_fd_exh20:.asciz "food_data.get_exh.20"
n_fd_tk1: .asciz "food_data.tick.ret1"
n_fd_exh4:.asciz "food_data.tick.exh4"
n_fd_sat8:.asciz "food_data.tick.sat8"
n_fd_ae12:.asciz "food_data.add_exhaustion.12_1"
n_fd_tk2: .asciz "food_data.tick.second_ret1"
n_fd_sat6:.asciz "food_data.tick.sat6"
n_fd_ss0: .asciz "food_data.set_sat.0_1"
n_fd_ae16:.asciz "food_data.add_exhaustion.16_1"
n_fd_tk3: .asciz "food_data.tick.food_ret1"
n_fd_food19:.asciz "food_data.tick.food19"
n_fd_sat0:.asciz "food_data.tick.sat0"
n_fd_eatf0:.asciz "food_data.eat.food0_0"
n_fd_eat21:.asciz "food_data.eat.food21_0"
n_fd_eatsat:.asciz "food_data.eat.sat41_0"
n_fd_eatflag:.asciz "food_data.eat.flag2_0"
n_fd_eatnul:.asciz "food_data.eat.null_0"
n_fd_eat: .asciz "food_data.eat.normal_1"
n_fd_f20b:.asciz "food_data.eat.food20"
n_fd_s10b:.asciz "food_data.eat.sat10"
n_fd_eatfull:.asciz "food_data.eat.full_cannot_eat_0"
n_fd_eatalways:.asciz "food_data.eat.full_can_always_1"
n_fd_f20c:.asciz "food_data.eat.always_food20"
n_fd_s15:.asciz "food_data.eat.always_sat15"
n_fd_sprint7:.asciz "food_data.can_sprint.7_1"
n_fd_set7:.asciz "food_data.set_food.7_1"
n_fd_sprint6:.asciz "food_data.can_sprint.6_0"
n_fd_set0:.asciz "food_data.set_food.0_1b"
n_fd_starve: .asciz "food_data.is_starving.0_1"
n_fd_sprintn: .asciz "food_data.can_sprint.null_0"
n_fd_starven:.asciz "food_data.is_starving.null_0"
n_fd_st81:.asciz "food_data.set_timer.81_0"
n_fd_stn:.asciz "food_data.set_timer.neg_0"
n_fd_st80:.asciz "food_data.set_timer.80_1"
n_fd_gt80:.asciz "food_data.get_timer.80"
n_fd_tkn: .asciz "food_data.tick.null_m1"
n_fd_addclamp:.asciz "food_data.add_exhaustion.2000_1"
n_fd_exh1000:.asciz "food_data.get_exh.1000"
n_fd_cpn: .asciz "food_data.copy.null_0"
n_fd_cp:  .asciz "food_data.copy.ret1"
n_fd_eq:  .asciz "food_data.copy.equals1"
n_fd_eq0: .asciz "food_data.mutated.equals0"
n_fd_cp2: .asciz "food_data.copy.back_ret1"
n_fd_sern:.asciz "food_data.ser.null_0"
n_fd_serc:.asciz "food_data.ser.cap31_0"
n_fd_ser: .asciz "food_data.ser.len32"
n_fd_serm:.asciz "food_data.ser.magic"
n_fd_serf:.asciz "food_data.ser.food20"
n_fd_sers:.asciz "food_data.ser.sat10"
n_fd_sere:.asciz "food_data.ser.exh0"
n_fd_sert:.asciz "food_data.ser.timer30"
n_fd_serr:.asciz "food_data.ser.reserved0"
n_fd_serb1:.asciz "food_data.ser.food21_0"
n_fd_serb2:.asciz "food_data.ser.food0_sat10_0"
n_fd_serb3:.asciz "food_data.ser.exh1001_0"
n_fd_serb4:.asciz "food_data.ser.timer81_0"
n_fd_den:.asciz "food_data.deser.len31_0"
n_fd_dem:.asciz "food_data.deser.bad_magic_0"
n_fd_de:  .asciz "food_data.deser.ok"
n_fd_deeq:.asciz "food_data.deser.equals1"
n_fd_det:.asciz "food_data.deser.timer30"
n_fd_deb1:.asciz "food_data.deser.food21_0"
n_fd_deb2:.asciz "food_data.deser.food0_sat1_0"
n_fd_deb3:.asciz "food_data.deser.sat41_0"
n_fd_deb4:.asciz "food_data.deser.exh1001_0"
n_fd_deb5:.asciz "food_data.deser.timer81_0"

# item_cooldown
n_ic_cre: .asciz "item_cooldown.create.nonnull"
n_ic_cnt0:.asciz "item_cooldown.create.count0"
n_ic_get0:.asciz "item_cooldown.get.missing_0"
n_ic_getn:.asciz "item_cooldown.get.null_m1"
n_ic_cool0:.asciz "item_cooldown.is_cooling.missing_0"
n_ic_cooln:.asciz "item_cooldown.is_cooling.null_0"
n_ic_setnul:.asciz "item_cooldown.set.null_0"
n_ic_item0:.asciz "item_cooldown.set.item0_0"
n_ic_ticks0:.asciz "item_cooldown.set.ticks0_0"
n_ic_set1:.asciz "item_cooldown.set.10_5_1"
n_ic_cnt1:.asciz "item_cooldown.set.cnt1"
n_ic_cool1:.asciz "item_cooldown.is_cooling.10_1"
n_ic_get5:.asciz "item_cooldown.get.10_5"
n_ic_upd:.asciz "item_cooldown.set.10_7_update_1"
n_ic_cnt1b:.asciz "item_cooldown.set.update_cnt1"
n_ic_get7:.asciz "item_cooldown.get.10_7"
n_ic_fullset:.asciz "item_cooldown.set.cap_full_0"
n_ic_cnt16:.asciz "item_cooldown.count.16"
n_ic_rem100:.asciz "item_cooldown.remove.100_1"
n_ic_cnt15:.asciz "item_cooldown.count.15"
n_ic_remmiss:.asciz "item_cooldown.remove.missing_0"
n_ic_remnul:.asciz "item_cooldown.remove.null_0"
n_ic_tick15:.asciz "item_cooldown.tick.ret15"
n_ic_get6:.asciz "item_cooldown.tick.10_becomes6"
n_ic_remn:.asciz "item_cooldown.remove.second_1"
n_ic_remn2:.asciz "item_cooldown.remove.third_1"
n_ic_swap_tick:.asciz "item_cooldown.tick.swap_ret1"
n_ic_swap_miss:.asciz "item_cooldown.tick.expired_item0"
n_ic_swap3:.asciz "item_cooldown.tick.swap_item3_gets1"
n_ic_zero_tick:.asciz "item_cooldown.tick.to_zero_ret0"
n_ic_zero_cnt:.asciz "item_cooldown.count.zero"
n_ic_tickn:.asciz "item_cooldown.tick.null_m1"
n_ic_cpn: .asciz "item_cooldown.copy.null_0"
n_ic_cp:  .asciz "item_cooldown.copy.ret1"
n_ic_eq:  .asciz "item_cooldown.copy.equals1"
n_ic_eq0: .asciz "item_cooldown.mutated.equals0"
n_ic_cp2: .asciz "item_cooldown.copy.back_ret1"
n_ic_sern:.asciz "item_cooldown.ser.null_0"
n_ic_serc:.asciz "item_cooldown.ser.cap143_0"
n_ic_ser: .asciz "item_cooldown.ser.len144"
n_ic_serm:.asciz "item_cooldown.ser.magic"
n_ic_sercnt:.asciz "item_cooldown.ser.count2"
n_ic_seri1:.asciz "item_cooldown.ser.item7"
n_ic_sert1:.asciz "item_cooldown.ser.ticks9"
n_ic_seri2:.asciz "item_cooldown.ser.item42"
n_ic_sert2:.asciz "item_cooldown.ser.ticks3"
n_ic_serz:.asciz "item_cooldown.ser.empty_slot0"
n_ic_serr:.asciz "item_cooldown.ser.reserved0"
n_ic_serb1:.asciz "item_cooldown.ser.count17_0"
n_ic_serb2:.asciz "item_cooldown.ser.item0_0"
n_ic_serb3:.asciz "item_cooldown.ser.ticks0_0"
n_ic_den:.asciz "item_cooldown.deser.len143_0"
n_ic_dem:.asciz "item_cooldown.deser.bad_magic_0"
n_ic_de:  .asciz "item_cooldown.deser.ok"
n_ic_deeq:.asciz "item_cooldown.deser.equals1"
n_ic_decnt:.asciz "item_cooldown.deser.count2"
n_ic_de7:.asciz "item_cooldown.deser.item7_9"
n_ic_deb1:.asciz "item_cooldown.deser.count17_0"
n_ic_deb2:.asciz "item_cooldown.deser.item0_0"
n_ic_deb3:.asciz "item_cooldown.deser.ticks0_0"

# armor_stand
n_as_cre: .asciz "armor_stand.create.nonnull"
n_as_fl0: .asciz "armor_stand.create.flags0"
n_as_po0: .asciz "armor_stand.create.pose0"
n_as_arm0:.asciz "armor_stand.create.armor0_0"
n_as_gf0: .asciz "armor_stand.get_flag.bit0_0"
n_as_gfbad:.asciz "armor_stand.get_flag.bit5_m1"
n_as_sfbit:.asciz "armor_stand.set_flag.bit5_0"
n_as_sfval:.asciz "armor_stand.set_flag.val2_0"
n_as_sfnul:.asciz "armor_stand.set_flag.null_0"
n_as_sf0: .asciz "armor_stand.set_flag.bit0_1"
n_as_gf1: .asciz "armor_stand.get_flag.bit0_1"
n_as_sf1: .asciz "armor_stand.set_flag.bit1_1"
n_as_sf2: .asciz "armor_stand.set_flag.bit2_1"
n_as_sf3: .asciz "armor_stand.set_flag.bit3_1"
n_as_sf4: .asciz "armor_stand.set_flag.bit4_1"
n_as_fl31: .asciz "armor_stand.get_flags.31"
n_as_sf0b:.asciz "armor_stand.set_flag.bit0_off_1"
n_as_gf0b:.asciz "armor_stand.get_flag.bit0_now0"
n_as_fl30: .asciz "armor_stand.get_flags.30"
n_as_flnull:.asciz "armor_stand.get_flags.null_m1"
n_as_sp16:.asciz "armor_stand.set_pose.16_0"
n_as_sp15:.asciz "armor_stand.set_pose.15_1"
n_as_gp15:.asciz "armor_stand.get_pose.15"
n_as_gpn: .asciz "armor_stand.get_pose.null_m1"
n_as_sa4: .asciz "armor_stand.set_armor.slot4_0"
n_as_san: .asciz "armor_stand.set_armor.item_neg_0"
n_as_sa0: .asciz "armor_stand.set_armor.slot0_100_1"
n_as_g100:.asciz "armor_stand.get_armor.slot0_100"
n_as_sa3: .asciz "armor_stand.set_armor.slot3_200_1"
n_as_g200:.asciz "armor_stand.get_armor.slot3_200"
n_as_gempty:.asciz "armor_stand.get_armor.slot2_0"
n_as_gbad:.asciz "armor_stand.get_armor.slot4_m1"
n_as_any1:.asciz "armor_stand.has_any_armor.1"
n_as_clr0: .asciz "armor_stand.set_armor.slot0_0_1"
n_as_clr3: .asciz "armor_stand.set_armor.slot3_0_1"
n_as_any0:.asciz "armor_stand.has_any_armor.0"
n_as_anyn:.asciz "armor_stand.has_any_armor.null_0"
n_as_sa1: .asciz "armor_stand.set_armor.slot1_5_1"
n_as_cpn: .asciz "armor_stand.copy.null_0"
n_as_cp:  .asciz "armor_stand.copy.ret1"
n_as_eq:  .asciz "armor_stand.copy.equals1"
n_as_eq0: .asciz "armor_stand.mutated.equals0"
n_as_cp2: .asciz "armor_stand.copy.back_ret1"
n_as_sern:.asciz "armor_stand.ser.null_0"
n_as_serc:.asciz "armor_stand.ser.cap39_0"
n_as_ser: .asciz "armor_stand.ser.len40"
n_as_serm:.asciz "armor_stand.ser.magic"
n_as_serf:.asciz "armor_stand.ser.flags30"
n_as_serp:.asciz "armor_stand.ser.pose15"
n_as_sera0:.asciz "armor_stand.ser.armor0_0_armor1_5"
n_as_serb1:.asciz "armor_stand.ser.flags32_0"
n_as_serb2:.asciz "armor_stand.ser.pose16_0"
n_as_serb3:.asciz "armor_stand.ser.armor_neg_0"
n_as_den:.asciz "armor_stand.deser.len39_0"
n_as_dem:.asciz "armor_stand.deser.bad_magic_0"
n_as_de:  .asciz "armor_stand.deser.ok"
n_as_deeq:.asciz "armor_stand.deser.equals1"
n_as_deb1:.asciz "armor_stand.deser.flags32_0"
n_as_deb2:.asciz "armor_stand.deser.pose16_0"
n_as_deb3:.asciz "armor_stand.deser.armor_neg_0"

.section .text

.type t16d_chk, @function
t16d_chk:
    jmp     rt_check_eq

.global selftest16d_main
.type selftest16d_main, @function
selftest16d_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ============================== experience =================================
    call    experience_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_xp_cre]
    call    t16d_chk
    mov     rdi, rbx
    call    experience_get_level
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_l0]
    call    t16d_chk
    mov     rdi, rbx
    call    experience_get_progress
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_p0]
    call    t16d_chk
    mov     rdi, rbx
    call    experience_get_total
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_t0]
    call    t16d_chk
    mov     rdi, rbx
    call    experience_points_to_next
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + n_xp_n0]
    call    t16d_chk
    mov     rdi, rbx
    call    experience_progress_permille
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_pm0]
    call    t16d_chk
    mov     edi, 15
    call    experience_xp_needed
    mov     edi, eax
    mov     esi, 37
    lea     rdx, [rip + n_xp_nd15]
    call    t16d_chk
    mov     edi, 16
    call    experience_xp_needed
    mov     edi, eax
    mov     esi, 42
    lea     rdx, [rip + n_xp_nd16]
    call    t16d_chk
    mov     edi, 30
    call    experience_xp_needed
    mov     edi, eax
    mov     esi, 112
    lea     rdx, [rip + n_xp_nd30]
    call    t16d_chk
    mov     edi, 31
    call    experience_xp_needed
    mov     edi, eax
    mov     esi, 121
    lea     rdx, [rip + n_xp_nd31]
    call    t16d_chk
    mov     edi, 99
    call    experience_xp_needed
    mov     edi, eax
    mov     esi, 733
    lea     rdx, [rip + n_xp_nd99]
    call    t16d_chk
    mov     edi, 100
    call    experience_xp_needed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_nd100]
    call    t16d_chk
    mov     edi, -1
    call    experience_xp_needed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_ndneg]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 5
    call    experience_add_xp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_add5]
    call    t16d_chk
    mov     rdi, rbx
    call    experience_get_level
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_l0b]
    call    t16d_chk
    mov     rdi, rbx
    call    experience_get_progress
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_xp_p5]
    call    t16d_chk
    mov     rdi, rbx
    call    experience_get_total
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_xp_t5]
    call    t16d_chk
    mov     rdi, rbx
    call    experience_points_to_next
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_xp_n2]
    call    t16d_chk
    mov     rdi, rbx
    call    experience_progress_permille
    mov     edi, eax
    mov     esi, 714
    lea     rdx, [rip + n_xp_pm714]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 2
    call    experience_add_xp
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_xp_add2]
    call    t16d_chk
    mov     rdi, rbx
    call    experience_get_level
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_xp_l1]
    call    t16d_chk
    mov     rdi, rbx
    call    experience_get_progress
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_p0b]
    call    t16d_chk
    mov     rdi, rbx
    call    experience_get_total
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + n_xp_t7]
    call    t16d_chk
    mov     rdi, rbx
    call    experience_points_to_next
    mov     edi, eax
    mov     esi, 9
    lea     rdx, [rip + n_xp_n1]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, -1
    call    experience_add_xp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_negadd]
    call    t16d_chk
    xor     edi, edi
    mov     esi, 1
    call    experience_add_xp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_nulladd]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 9
    mov     ecx, 20
    call    experience_set
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_setbadp]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 101
    mov     edx, 0
    mov     ecx, 1
    call    experience_set
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_setbadl]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 3
    mov     ecx, -1
    call    experience_set
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_setbadt]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 3
    mov     ecx, 20
    call    experience_set
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_xp_setok]
    call    t16d_chk
    mov     rdi, rbx
    call    experience_progress_permille
    mov     edi, eax
    mov     esi, 333
    lea     rdx, [rip + n_xp_pm333]
    call    t16d_chk
    # copy/equals on r12 before mutating rbx
    call    experience_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    experience_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_cpnull]
    call    t16d_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    experience_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_xp_cp]
    call    t16d_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    experience_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_xp_eq]
    call    t16d_chk
    mov     rdi, r12
    mov     esi, 1
    call    experience_add_xp
    mov     rdi, r12
    mov     rsi, rbx
    call    experience_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_eq0]
    call    t16d_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    experience_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_xp_cp2]
    call    t16d_chk
    xor     edi, edi
    mov     rsi, rbx
    call    experience_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_eqn]
    call    t16d_chk
    # serialize rbx level1 prog3 total20
    xor     edi, edi
    lea     rsi, [rip + s16d_buf]
    mov     edx, 24
    call    experience_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_sern]
    call    t16d_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16d_buf]
    mov     edx, 23
    call    experience_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_serc]
    call    t16d_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16d_buf]
    mov     edx, 24
    call    experience_serialize
    mov     edi, eax
    mov     esi, 24
    lea     rdx, [rip + n_xp_ser]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf]
    mov     esi, 0x31475058
    lea     rdx, [rip + n_xp_serm]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf + 4]
    mov     esi, 1
    lea     rdx, [rip + n_xp_serl]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf + 8]
    mov     esi, 3
    lea     rdx, [rip + n_xp_serp]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf + 12]
    mov     esi, 20
    lea     rdx, [rip + n_xp_sert]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf + 16]
    xor     esi, esi
    lea     rdx, [rip + n_xp_serr]
    call    t16d_chk
    # invalid serialize via r13 copy of rbx
    call    experience_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    experience_copy
    mov     dword ptr [r13 + 0], 101
    mov     rdi, r13
    lea     rsi, [rip + s16d_buf2]
    mov     edx, 24
    call    experience_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_serbl]
    call    t16d_chk
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 9
    mov     rdi, r13
    lea     rsi, [rip + s16d_buf2]
    mov     edx, 24
    call    experience_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_serbp]
    call    t16d_chk
    mov     dword ptr [r13 + 4], 3
    mov     dword ptr [r13 + 8], -1
    mov     rdi, r13
    lea     rsi, [rip + s16d_buf2]
    mov     edx, 24
    call    experience_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_serbt]
    call    t16d_chk
    mov     dword ptr [r13 + 8], 20
    mov     dword ptr [r13 + 0], 100
    mov     dword ptr [r13 + 4], 1
    mov     rdi, r13
    lea     rsi, [rip + s16d_buf2]
    mov     edx, 24
    call    experience_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_serbc]
    call    t16d_chk
    # deser
    lea     rdi, [rip + s16d_buf]
    mov     esi, 23
    call    experience_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_xp_den]
    call    t16d_chk
    lea     rdi, [rip + s16d_buf2]
    lea     rsi, [rip + s16d_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16d_buf2], 0x31475059
    lea     rdi, [rip + s16d_buf2]
    mov     esi, 24
    call    experience_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_xp_dem]
    call    t16d_chk
    lea     rdi, [rip + s16d_buf]
    mov     esi, 24
    call    experience_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_xp_de]
    call    t16d_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    experience_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_xp_deeq]
    call    t16d_chk
    # invalid deser
    lea     rdi, [rip + s16d_buf2]
    lea     rsi, [rip + s16d_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16d_buf2 + 4], 101
    lea     rdi, [rip + s16d_buf2]
    mov     esi, 24
    call    experience_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_xp_deb1]
    call    t16d_chk
    lea     rdi, [rip + s16d_buf2]
    lea     rsi, [rip + s16d_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16d_buf2 + 8], 9
    lea     rdi, [rip + s16d_buf2]
    mov     esi, 24
    call    experience_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_xp_deb2]
    call    t16d_chk
    lea     rdi, [rip + s16d_buf2]
    lea     rsi, [rip + s16d_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16d_buf2 + 12], -1
    lea     rdi, [rip + s16d_buf2]
    mov     esi, 24
    call    experience_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_xp_deb3]
    call    t16d_chk
    lea     rdi, [rip + s16d_buf2]
    lea     rsi, [rip + s16d_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16d_buf2 + 4], 100
    mov     dword ptr [rip + s16d_buf2 + 8], 1
    lea     rdi, [rip + s16d_buf2]
    mov     esi, 24
    call    experience_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_xp_deb4]
    call    t16d_chk
    # cap behavior on rbx
    mov     rdi, rbx
    mov     esi, 100
    mov     edx, 0
    mov     ecx, 999
    call    experience_set
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_xp_setcap]
    call    t16d_chk
    mov     rdi, rbx
    call    experience_points_to_next
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_ncap]
    call    t16d_chk
    mov     rdi, rbx
    call    experience_progress_permille
    mov     edi, eax
    mov     esi, 1000
    lea     rdx, [rip + n_xp_pmcap]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 10
    call    experience_add_xp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_addcap]
    call    t16d_chk
    mov     rdi, rbx
    call    experience_get_level
    mov     edi, eax
    mov     esi, 100
    lea     rdx, [rip + n_xp_caplevel]
    call    t16d_chk
    mov     rdi, rbx
    call    experience_get_progress
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_capprob]
    call    t16d_chk
    mov     rdi, rbx
    call    experience_get_total
    mov     edi, eax
    mov     esi, 1009
    lea     rdx, [rip + n_xp_captotal]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 100
    mov     edx, 1
    mov     ecx, 1009
    call    experience_set
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xp_setcapbad]
    call    t16d_chk

# ============================== food_data ==================================
    call    food_data_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_fd_cre]
    call    t16d_chk
    mov     rdi, rbx
    call    food_data_get_food
    mov     edi, eax
    mov     esi, 20
    lea     rdx, [rip + n_fd_f20]
    call    t16d_chk
    mov     rdi, rbx
    call    food_data_get_saturation
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + n_fd_s10]
    call    t16d_chk
    mov     rdi, rbx
    call    food_data_get_exhaustion
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_e0]
    call    t16d_chk
    mov     rdi, rbx
    call    food_data_get_timer
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_t0]
    call    t16d_chk
    xor     edi, edi
    call    food_data_get_food
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_fd_nf]
    call    t16d_chk
    xor     edi, edi
    call    food_data_get_saturation
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_fd_ns]
    call    t16d_chk
    xor     edi, edi
    call    food_data_get_exhaustion
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_fd_ne]
    call    t16d_chk
    xor     edi, edi
    call    food_data_get_timer
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_fd_nt]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 21
    call    food_data_set_food
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_sf21]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, -1
    call    food_data_set_food
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_sfn]
    call    t16d_chk
    xor     edi, edi
    mov     esi, 5
    call    food_data_set_food
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_sfnul]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 19
    call    food_data_set_food
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_sf19]
    call    t16d_chk
    mov     rdi, rbx
    call    food_data_get_food
    mov     edi, eax
    mov     esi, 19
    lea     rdx, [rip + n_fd_g19]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 41
    call    food_data_set_saturation
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_ss41]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, -1
    call    food_data_set_saturation
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_ssn]
    call    t16d_chk
    mov     rdi, rbx
    xor     esi, esi
    call    food_data_set_food
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_sf0]
    call    t16d_chk
    mov     rdi, rbx
    call    food_data_get_saturation
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_satclr]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 1
    call    food_data_set_saturation
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_sswhen0]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 20
    call    food_data_set_food
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_sf20]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 10
    call    food_data_set_saturation
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_ss10]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, -1
    call    food_data_add_exhaustion
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_ae_n]
    call    t16d_chk
    xor     edi, edi
    mov     esi, 1
    call    food_data_add_exhaustion
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_ae_nul]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 15
    call    food_data_add_exhaustion
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_ae15]
    call    t16d_chk
    mov     rdi, rbx
    call    food_data_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_tk0]
    call    t16d_chk
    mov     rdi, rbx
    call    food_data_get_exhaustion
    mov     edi, eax
    mov     esi, 15
    lea     rdx, [rip + n_fd_exh15]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 5
    call    food_data_add_exhaustion
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_ae5]
    call    t16d_chk
    mov     rdi, rbx
    call    food_data_get_exhaustion
    mov     edi, eax
    mov     esi, 20
    lea     rdx, [rip + n_fd_exh20]
    call    t16d_chk
    mov     rdi, rbx
    call    food_data_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_tk1]
    call    t16d_chk
    mov     rdi, rbx
    call    food_data_get_exhaustion
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_fd_exh4]
    call    t16d_chk
    mov     rdi, rbx
    call    food_data_get_saturation
    mov     edi, eax
    mov     esi, 8
    lea     rdx, [rip + n_fd_sat8]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 12
    call    food_data_add_exhaustion
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_ae12]
    call    t16d_chk
    mov     rdi, rbx
    call    food_data_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_tk2]
    call    t16d_chk
    mov     rdi, rbx
    call    food_data_get_saturation
    mov     edi, eax
    mov     esi, 6
    lea     rdx, [rip + n_fd_sat6]
    call    t16d_chk
    mov     rdi, rbx
    xor     esi, esi
    call    food_data_set_saturation
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_ss0]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 16
    call    food_data_add_exhaustion
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_ae16]
    call    t16d_chk
    mov     rdi, rbx
    call    food_data_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_tk3]
    call    t16d_chk
    mov     rdi, rbx
    call    food_data_get_food
    mov     edi, eax
    mov     esi, 19
    lea     rdx, [rip + n_fd_food19]
    call    t16d_chk
    mov     rdi, rbx
    call    food_data_get_saturation
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_sat0]
    call    t16d_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 5
    xor     ecx, ecx
    call    food_data_eat
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_eatf0]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 21
    mov     edx, 5
    xor     ecx, ecx
    call    food_data_eat
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_eat21]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, 41
    xor     ecx, ecx
    call    food_data_eat
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_eatsat]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, 5
    mov     ecx, 2
    call    food_data_eat
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_eatflag]
    call    t16d_chk
    xor     edi, edi
    mov     esi, 5
    mov     edx, 5
    xor     ecx, ecx
    call    food_data_eat
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_eatnul]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, 10
    xor     ecx, ecx
    call    food_data_eat
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_eat]
    call    t16d_chk
    mov     rdi, rbx
    call    food_data_get_food
    mov     edi, eax
    mov     esi, 20
    lea     rdx, [rip + n_fd_f20b]
    call    t16d_chk
    mov     rdi, rbx
    call    food_data_get_saturation
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + n_fd_s10b]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, 5
    xor     ecx, ecx
    call    food_data_eat
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_eatfull]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, 5
    mov     ecx, 1
    call    food_data_eat
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_eatalways]
    call    t16d_chk
    mov     rdi, rbx
    call    food_data_get_food
    mov     edi, eax
    mov     esi, 20
    lea     rdx, [rip + n_fd_f20c]
    call    t16d_chk
    mov     rdi, rbx
    call    food_data_get_saturation
    mov     edi, eax
    mov     esi, 15
    lea     rdx, [rip + n_fd_s15]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 7
    call    food_data_set_food
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_set7]
    call    t16d_chk
    mov     rdi, rbx
    call    food_data_can_sprint
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_sprint7]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 6
    call    food_data_set_food
    mov     rdi, rbx
    call    food_data_can_sprint
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_sprint6]
    call    t16d_chk
    mov     rdi, rbx
    xor     esi, esi
    call    food_data_set_food
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_set0]
    call    t16d_chk
    mov     rdi, rbx
    call    food_data_is_starving
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_starve]
    call    t16d_chk
    xor     edi, edi
    call    food_data_can_sprint
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_sprintn]
    call    t16d_chk
    xor     edi, edi
    call    food_data_is_starving
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_starven]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 81
    call    food_data_set_timer
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_st81]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, -1
    call    food_data_set_timer
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_stn]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 80
    call    food_data_set_timer
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_st80]
    call    t16d_chk
    mov     rdi, rbx
    call    food_data_get_timer
    mov     edi, eax
    mov     esi, 80
    lea     rdx, [rip + n_fd_gt80]
    call    t16d_chk
    xor     edi, edi
    call    food_data_tick
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_fd_tkn]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 2000
    call    food_data_add_exhaustion
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_addclamp]
    call    t16d_chk
    mov     rdi, rbx
    call    food_data_get_exhaustion
    mov     edi, eax
    mov     esi, 1000
    lea     rdx, [rip + n_fd_exh1000]
    call    t16d_chk
    # copy/equals
    call    food_data_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    food_data_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_cpn]
    call    t16d_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    food_data_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_cp]
    call    t16d_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    food_data_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_eq]
    call    t16d_chk
    mov     rdi, r12
    mov     esi, 1
    call    food_data_set_timer
    mov     rdi, r12
    mov     rsi, rbx
    call    food_data_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_eq0]
    call    t16d_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    food_data_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_cp2]
    call    t16d_chk
    # valid serialize: rebuild rbx clean + timer30
    call    food_data_create
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, 30
    call    food_data_set_timer
    xor     edi, edi
    lea     rsi, [rip + s16d_buf]
    mov     edx, 32
    call    food_data_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_sern]
    call    t16d_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16d_buf]
    mov     edx, 31
    call    food_data_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_serc]
    call    t16d_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16d_buf]
    mov     edx, 32
    call    food_data_serialize
    mov     edi, eax
    mov     esi, 32
    lea     rdx, [rip + n_fd_ser]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf]
    mov     esi, 0x31444F46
    lea     rdx, [rip + n_fd_serm]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf + 4]
    mov     esi, 20
    lea     rdx, [rip + n_fd_serf]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf + 8]
    mov     esi, 10
    lea     rdx, [rip + n_fd_sers]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf + 12]
    xor     esi, esi
    lea     rdx, [rip + n_fd_sere]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf + 16]
    mov     esi, 30
    lea     rdx, [rip + n_fd_sert]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf + 20]
    xor     esi, esi
    lea     rdx, [rip + n_fd_serr]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf + 28]
    xor     esi, esi
    lea     rdx, [rip + n_fd_serr]
    call    t16d_chk
    # invalid serialize r13
    call    food_data_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    food_data_copy
    mov     dword ptr [r13 + 0], 21
    mov     rdi, r13
    lea     rsi, [rip + s16d_buf2]
    mov     edx, 32
    call    food_data_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_serb1]
    call    t16d_chk
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 10
    mov     rdi, r13
    lea     rsi, [rip + s16d_buf2]
    mov     edx, 32
    call    food_data_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_serb2]
    call    t16d_chk
    mov     dword ptr [r13 + 0], 20
    mov     dword ptr [r13 + 8], 1001
    mov     rdi, r13
    lea     rsi, [rip + s16d_buf2]
    mov     edx, 32
    call    food_data_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_serb3]
    call    t16d_chk
    mov     dword ptr [r13 + 8], 0
    mov     dword ptr [r13 + 12], 81
    mov     rdi, r13
    lea     rsi, [rip + s16d_buf2]
    mov     edx, 32
    call    food_data_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_serb4]
    call    t16d_chk
    # deser
    lea     rdi, [rip + s16d_buf]
    mov     esi, 31
    call    food_data_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_fd_den]
    call    t16d_chk
    lea     rdi, [rip + s16d_buf2]
    lea     rsi, [rip + s16d_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16d_buf2], 0x31444F47
    lea     rdi, [rip + s16d_buf2]
    mov     esi, 32
    call    food_data_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_fd_dem]
    call    t16d_chk
    lea     rdi, [rip + s16d_buf]
    mov     esi, 32
    call    food_data_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_fd_de]
    call    t16d_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    food_data_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_deeq]
    call    t16d_chk
    mov     rdi, r12
    call    food_data_get_timer
    mov     edi, eax
    mov     esi, 30
    lea     rdx, [rip + n_fd_det]
    call    t16d_chk
    lea     rdi, [rip + s16d_buf2]
    lea     rsi, [rip + s16d_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16d_buf2 + 4], 21
    lea     rdi, [rip + s16d_buf2]
    mov     esi, 32
    call    food_data_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_fd_deb1]
    call    t16d_chk
    lea     rdi, [rip + s16d_buf2]
    lea     rsi, [rip + s16d_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16d_buf2 + 4], 0
    mov     dword ptr [rip + s16d_buf2 + 8], 1
    lea     rdi, [rip + s16d_buf2]
    mov     esi, 32
    call    food_data_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_fd_deb2]
    call    t16d_chk
    lea     rdi, [rip + s16d_buf2]
    lea     rsi, [rip + s16d_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16d_buf2 + 8], 41
    lea     rdi, [rip + s16d_buf2]
    mov     esi, 32
    call    food_data_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_fd_deb3]
    call    t16d_chk
    lea     rdi, [rip + s16d_buf2]
    lea     rsi, [rip + s16d_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16d_buf2 + 12], 1001
    lea     rdi, [rip + s16d_buf2]
    mov     esi, 32
    call    food_data_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_fd_deb4]
    call    t16d_chk
    lea     rdi, [rip + s16d_buf2]
    lea     rsi, [rip + s16d_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16d_buf2 + 16], 81
    lea     rdi, [rip + s16d_buf2]
    mov     esi, 32
    call    food_data_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_fd_deb5]
    call    t16d_chk

# ============================== item_cooldown ===============================
    call    item_cooldown_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ic_cre]
    call    t16d_chk
    mov     rdi, rbx
    call    item_cooldown_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ic_cnt0]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 10
    call    item_cooldown_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ic_get0]
    call    t16d_chk
    xor     edi, edi
    mov     esi, 10
    call    item_cooldown_get
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ic_getn]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 10
    call    item_cooldown_is_cooling
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ic_cool0]
    call    t16d_chk
    xor     edi, edi
    mov     esi, 10
    call    item_cooldown_is_cooling
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ic_cooln]
    call    t16d_chk
    xor     edi, edi
    mov     esi, 10
    mov     edx, 5
    call    item_cooldown_set
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ic_setnul]
    call    t16d_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 5
    call    item_cooldown_set
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ic_item0]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 10
    xor     edx, edx
    call    item_cooldown_set
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ic_ticks0]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 10
    mov     edx, 5
    call    item_cooldown_set
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ic_set1]
    call    t16d_chk
    mov     rdi, rbx
    call    item_cooldown_count
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ic_cnt1]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 10
    call    item_cooldown_is_cooling
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ic_cool1]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 10
    call    item_cooldown_get
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_ic_get5]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 10
    mov     edx, 7
    call    item_cooldown_set
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ic_upd]
    call    t16d_chk
    mov     rdi, rbx
    call    item_cooldown_count
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ic_cnt1b]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 10
    call    item_cooldown_get
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + n_ic_get7]
    call    t16d_chk
    mov     r14d, 1
.Lic_fill:
    cmp     r14d, 16
    jg      .Lic_filled
    mov     rdi, rbx
    lea     esi, [r14d + 100]
    lea     edx, [r14d + 20]
    call    item_cooldown_set
    inc     r14d
    jmp     .Lic_fill
.Lic_filled:
    mov     rdi, rbx
    call    item_cooldown_count
    mov     edi, eax
    mov     esi, 16
    lea     rdx, [rip + n_ic_cnt16]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 999
    mov     edx, 1
    call    item_cooldown_set
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ic_fullset]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 101
    call    item_cooldown_remove
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ic_rem100]
    call    t16d_chk
    mov     rdi, rbx
    call    item_cooldown_count
    mov     edi, eax
    mov     esi, 15
    lea     rdx, [rip + n_ic_cnt15]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 999
    call    item_cooldown_remove
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ic_remmiss]
    call    t16d_chk
    xor     edi, edi
    mov     esi, 10
    call    item_cooldown_remove
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ic_remnul]
    call    t16d_chk
    mov     rdi, rbx
    call    item_cooldown_tick
    mov     edi, eax
    mov     esi, 15
    lea     rdx, [rip + n_ic_tick15]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 10
    call    item_cooldown_get
    mov     edi, eax
    mov     esi, 6
    lea     rdx, [rip + n_ic_get6]
    call    t16d_chk
    # swap/expiry scenario r12
    call    item_cooldown_create
    mov     r12, rax
    mov     rdi, r12
    mov     esi, 1
    mov     edx, 1
    call    item_cooldown_set
    mov     rdi, r12
    mov     esi, 2
    mov     edx, 2
    call    item_cooldown_set
    mov     rdi, r12
    mov     esi, 3
    mov     edx, 3
    call    item_cooldown_set
    mov     rdi, r12
    call    item_cooldown_tick
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_ic_swap_tick]
    call    t16d_chk
    mov     rdi, r12
    mov     esi, 1
    call    item_cooldown_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ic_swap_miss]
    call    t16d_chk
    mov     rdi, r12
    mov     esi, 3
    call    item_cooldown_get
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_ic_swap3]
    call    t16d_chk
    mov     rdi, r12
    call    item_cooldown_tick
    mov     rdi, r12
    call    item_cooldown_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ic_zero_tick]
    call    t16d_chk
    mov     rdi, r12
    call    item_cooldown_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ic_zero_cnt]
    call    t16d_chk
    xor     edi, edi
    call    item_cooldown_tick
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ic_tickn]
    call    t16d_chk
    # valid object r12: clear and set 7->9, 42->3
    mov     rdi, r12
    call    item_cooldown_clear
    mov     rdi, r12
    mov     esi, 7
    mov     edx, 9
    call    item_cooldown_set
    mov     rdi, r12
    mov     esi, 42
    mov     edx, 3
    call    item_cooldown_set
    # copy/equals with r13
    call    item_cooldown_create
    mov     r13, rax
    xor     edi, edi
    mov     rsi, r12
    call    item_cooldown_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ic_cpn]
    call    t16d_chk
    mov     rdi, r13
    mov     rsi, r12
    call    item_cooldown_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ic_cp]
    call    t16d_chk
    mov     rdi, r13
    mov     rsi, r12
    call    item_cooldown_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ic_eq]
    call    t16d_chk
    mov     rdi, r13
    mov     esi, 5
    mov     edx, 1
    call    item_cooldown_set
    mov     rdi, r13
    mov     rsi, r12
    call    item_cooldown_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ic_eq0]
    call    t16d_chk
    mov     rdi, r13
    mov     rsi, r12
    call    item_cooldown_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ic_cp2]
    call    t16d_chk
    # serialize r12
    xor     edi, edi
    lea     rsi, [rip + s16d_buf]
    mov     edx, 144
    call    item_cooldown_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ic_sern]
    call    t16d_chk
    mov     rdi, r12
    lea     rsi, [rip + s16d_buf]
    mov     edx, 143
    call    item_cooldown_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ic_serc]
    call    t16d_chk
    mov     rdi, r12
    lea     rsi, [rip + s16d_buf]
    mov     edx, 144
    call    item_cooldown_serialize
    mov     edi, eax
    mov     esi, 144
    lea     rdx, [rip + n_ic_ser]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf]
    mov     esi, 0x31444349
    lea     rdx, [rip + n_ic_serm]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf + 4]
    mov     esi, 2
    lea     rdx, [rip + n_ic_sercnt]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf + 8]
    mov     esi, 7
    lea     rdx, [rip + n_ic_seri1]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf + 12]
    mov     esi, 9
    lea     rdx, [rip + n_ic_sert1]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf + 16]
    mov     esi, 42
    lea     rdx, [rip + n_ic_seri2]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf + 20]
    mov     esi, 3
    lea     rdx, [rip + n_ic_sert2]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf + 24]
    xor     esi, esi
    lea     rdx, [rip + n_ic_serz]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf + 136]
    xor     esi, esi
    lea     rdx, [rip + n_ic_serr]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf + 140]
    xor     esi, esi
    lea     rdx, [rip + n_ic_serr]
    call    t16d_chk
    # invalid serialize r13 (copy r12)
    mov     rdi, r13
    mov     rsi, r12
    call    item_cooldown_copy
    mov     dword ptr [r13 + 128], 17
    mov     rdi, r13
    lea     rsi, [rip + s16d_buf2]
    mov     edx, 144
    call    item_cooldown_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ic_serb1]
    call    t16d_chk
    mov     rdi, r13
    mov     rsi, r12
    call    item_cooldown_copy
    mov     dword ptr [r13 + 0], 0
    mov     rdi, r13
    lea     rsi, [rip + s16d_buf2]
    mov     edx, 144
    call    item_cooldown_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ic_serb2]
    call    t16d_chk
    mov     rdi, r13
    mov     rsi, r12
    call    item_cooldown_copy
    mov     dword ptr [r13 + 4], 0
    mov     rdi, r13
    lea     rsi, [rip + s16d_buf2]
    mov     edx, 144
    call    item_cooldown_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ic_serb3]
    call    t16d_chk
    # deser
    lea     rdi, [rip + s16d_buf]
    mov     esi, 143
    call    item_cooldown_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ic_den]
    call    t16d_chk
    lea     rdi, [rip + s16d_buf2]
    lea     rsi, [rip + s16d_buf]
    mov     edx, 144
    call    rt_memcpy
    mov     dword ptr [rip + s16d_buf2], 0x3144434A
    lea     rdi, [rip + s16d_buf2]
    mov     esi, 144
    call    item_cooldown_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ic_dem]
    call    t16d_chk
    lea     rdi, [rip + s16d_buf]
    mov     esi, 144
    call    item_cooldown_deserialize
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ic_de]
    call    t16d_chk
    mov     rdi, r13
    mov     rsi, r12
    call    item_cooldown_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ic_deeq]
    call    t16d_chk
    mov     rdi, r13
    call    item_cooldown_count
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_ic_decnt]
    call    t16d_chk
    mov     rdi, r13
    mov     esi, 7
    call    item_cooldown_get
    mov     edi, eax
    mov     esi, 9
    lea     rdx, [rip + n_ic_de7]
    call    t16d_chk
    lea     rdi, [rip + s16d_buf2]
    lea     rsi, [rip + s16d_buf]
    mov     edx, 144
    call    rt_memcpy
    mov     dword ptr [rip + s16d_buf2 + 4], 17
    lea     rdi, [rip + s16d_buf2]
    mov     esi, 144
    call    item_cooldown_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ic_deb1]
    call    t16d_chk
    lea     rdi, [rip + s16d_buf2]
    lea     rsi, [rip + s16d_buf]
    mov     edx, 144
    call    rt_memcpy
    mov     dword ptr [rip + s16d_buf2 + 8], 0
    lea     rdi, [rip + s16d_buf2]
    mov     esi, 144
    call    item_cooldown_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ic_deb2]
    call    t16d_chk
    lea     rdi, [rip + s16d_buf2]
    lea     rsi, [rip + s16d_buf]
    mov     edx, 144
    call    rt_memcpy
    mov     dword ptr [rip + s16d_buf2 + 12], 0
    lea     rdi, [rip + s16d_buf2]
    mov     esi, 144
    call    item_cooldown_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ic_deb3]
    call    t16d_chk

# ============================== armor_stand =================================
    call    armor_stand_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_as_cre]
    call    t16d_chk
    mov     rdi, rbx
    call    armor_stand_get_flags
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_as_fl0]
    call    t16d_chk
    mov     rdi, rbx
    call    armor_stand_get_pose
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_as_po0]
    call    t16d_chk
    mov     rdi, rbx
    xor     esi, esi
    call    armor_stand_get_armor
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_as_arm0]
    call    t16d_chk
    mov     rdi, rbx
    xor     esi, esi
    call    armor_stand_get_flag
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_as_gf0]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 5
    call    armor_stand_get_flag
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_as_gfbad]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, 1
    call    armor_stand_set_flag
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_as_sfbit]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 2
    call    armor_stand_set_flag
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_as_sfval]
    call    t16d_chk
    xor     edi, edi
    xor     esi, esi
    mov     edx, 1
    call    armor_stand_set_flag
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_as_sfnul]
    call    t16d_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 1
    call    armor_stand_set_flag
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_as_sf0]
    call    t16d_chk
    mov     rdi, rbx
    xor     esi, esi
    call    armor_stand_get_flag
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_as_gf1]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 1
    call    armor_stand_set_flag
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 1
    call    armor_stand_set_flag
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 1
    call    armor_stand_set_flag
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 1
    call    armor_stand_set_flag
    mov     rdi, rbx
    call    armor_stand_get_flags
    mov     edi, eax
    mov     esi, 31
    lea     rdx, [rip + n_as_fl31]
    call    t16d_chk
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    call    armor_stand_set_flag
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_as_sf0b]
    call    t16d_chk
    mov     rdi, rbx
    xor     esi, esi
    call    armor_stand_get_flag
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_as_gf0b]
    call    t16d_chk
    mov     rdi, rbx
    call    armor_stand_get_flags
    mov     edi, eax
    mov     esi, 30
    lea     rdx, [rip + n_as_fl30]
    call    t16d_chk
    xor     edi, edi
    call    armor_stand_get_flags
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_as_flnull]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 16
    call    armor_stand_set_pose
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_as_sp16]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 15
    call    armor_stand_set_pose
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_as_sp15]
    call    t16d_chk
    mov     rdi, rbx
    call    armor_stand_get_pose
    mov     edi, eax
    mov     esi, 15
    lea     rdx, [rip + n_as_gp15]
    call    t16d_chk
    xor     edi, edi
    call    armor_stand_get_pose
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_as_gpn]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 100
    call    armor_stand_set_armor
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_as_sa4]
    call    t16d_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, -1
    call    armor_stand_set_armor
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_as_san]
    call    t16d_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 100
    call    armor_stand_set_armor
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_as_sa0]
    call    t16d_chk
    mov     rdi, rbx
    xor     esi, esi
    call    armor_stand_get_armor
    mov     edi, eax
    mov     esi, 100
    lea     rdx, [rip + n_as_g100]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 200
    call    armor_stand_set_armor
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_as_sa3]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 3
    call    armor_stand_get_armor
    mov     edi, eax
    mov     esi, 200
    lea     rdx, [rip + n_as_g200]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 2
    call    armor_stand_get_armor
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_as_gempty]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 4
    call    armor_stand_get_armor
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_as_gbad]
    call    t16d_chk
    mov     rdi, rbx
    call    armor_stand_has_any_armor
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_as_any1]
    call    t16d_chk
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    call    armor_stand_set_armor
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_as_clr0]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 3
    xor     edx, edx
    call    armor_stand_set_armor
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_as_clr3]
    call    t16d_chk
    mov     rdi, rbx
    call    armor_stand_has_any_armor
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_as_any0]
    call    t16d_chk
    xor     edi, edi
    call    armor_stand_has_any_armor
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_as_anyn]
    call    t16d_chk
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 5
    call    armor_stand_set_armor
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_as_sa1]
    call    t16d_chk
    # copy/equals
    call    armor_stand_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    armor_stand_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_as_cpn]
    call    t16d_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    armor_stand_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_as_cp]
    call    t16d_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    armor_stand_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_as_eq]
    call    t16d_chk
    mov     rdi, r12
    mov     esi, 1
    xor     edx, edx
    call    armor_stand_set_flag
    mov     rdi, r12
    mov     rsi, rbx
    call    armor_stand_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_as_eq0]
    call    t16d_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    armor_stand_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_as_cp2]
    call    t16d_chk
    # serialize rbx flags30 pose15 armor[1]=5
    xor     edi, edi
    lea     rsi, [rip + s16d_buf]
    mov     edx, 40
    call    armor_stand_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_as_sern]
    call    t16d_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16d_buf]
    mov     edx, 39
    call    armor_stand_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_as_serc]
    call    t16d_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16d_buf]
    mov     edx, 40
    call    armor_stand_serialize
    mov     edi, eax
    mov     esi, 40
    lea     rdx, [rip + n_as_ser]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf]
    mov     esi, 0x31535241
    lea     rdx, [rip + n_as_serm]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf + 4]
    mov     esi, 30
    lea     rdx, [rip + n_as_serf]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf + 8]
    mov     esi, 15
    lea     rdx, [rip + n_as_serp]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf + 12]
    xor     esi, esi
    lea     rdx, [rip + n_as_sera0]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf + 16]
    mov     esi, 5
    lea     rdx, [rip + n_as_sera0]
    call    t16d_chk
    mov     edi, dword ptr [rip + s16d_buf + 28]
    xor     esi, esi
    lea     rdx, [rip + n_as_sera0]
    call    t16d_chk
    # invalid serialize r13
    call    armor_stand_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    armor_stand_copy
    mov     dword ptr [r13 + 0], 32
    mov     rdi, r13
    lea     rsi, [rip + s16d_buf2]
    mov     edx, 40
    call    armor_stand_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_as_serb1]
    call    t16d_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    armor_stand_copy
    mov     dword ptr [r13 + 4], 16
    mov     rdi, r13
    lea     rsi, [rip + s16d_buf2]
    mov     edx, 40
    call    armor_stand_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_as_serb2]
    call    t16d_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    armor_stand_copy
    mov     dword ptr [r13 + 8], -1
    mov     rdi, r13
    lea     rsi, [rip + s16d_buf2]
    mov     edx, 40
    call    armor_stand_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_as_serb3]
    call    t16d_chk
    # deser
    lea     rdi, [rip + s16d_buf]
    mov     esi, 39
    call    armor_stand_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_as_den]
    call    t16d_chk
    lea     rdi, [rip + s16d_buf2]
    lea     rsi, [rip + s16d_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     dword ptr [rip + s16d_buf2], 0x31535242
    lea     rdi, [rip + s16d_buf2]
    mov     esi, 40
    call    armor_stand_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_as_dem]
    call    t16d_chk
    lea     rdi, [rip + s16d_buf]
    mov     esi, 40
    call    armor_stand_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_as_de]
    call    t16d_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    armor_stand_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_as_deeq]
    call    t16d_chk
    lea     rdi, [rip + s16d_buf2]
    lea     rsi, [rip + s16d_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     dword ptr [rip + s16d_buf2 + 4], 32
    lea     rdi, [rip + s16d_buf2]
    mov     esi, 40
    call    armor_stand_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_as_deb1]
    call    t16d_chk
    lea     rdi, [rip + s16d_buf2]
    lea     rsi, [rip + s16d_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     dword ptr [rip + s16d_buf2 + 8], 16
    lea     rdi, [rip + s16d_buf2]
    mov     esi, 40
    call    armor_stand_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_as_deb2]
    call    t16d_chk
    lea     rdi, [rip + s16d_buf2]
    lea     rsi, [rip + s16d_buf]
    mov     edx, 40
    call    rt_memcpy
    mov     dword ptr [rip + s16d_buf2 + 12], -1
    lea     rdi, [rip + s16d_buf2]
    mov     esi, 40
    call    armor_stand_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_as_deb3]
    call    t16d_chk

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
