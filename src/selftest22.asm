.intel_syntax noprefix

# Slice 22 self-test: combat math, spawn rules, oak tree generator, container bulk IO.

.section .bss
.align 16
t22_world:   .skip 8
t22_reg:     .skip 8
t22_inv:     .skip 8
t22_chest:   .skip 8
t22_chest2:  .skip 8
t22_stack:   .skip 32

.section .rodata
.align 4
t22_weights: .long 10, 0, 30, 60
t22_zero_w:  .long 0, 0, 0
t22_item1: .asciz "t22_item1"
t22_item2: .asciz "t22_item2"

.macro L22 name
\name\()_lbl: .asciz "\name"
.endm
# define labels compactly
L22 c_armor_dur0
L22 c_armor_dur1
L22 c_armor_dur4
L22 c_armor_dur8
L22 c_armor_dur20
L22 c_armor_durneg
L22 c_mit_10_10_0
L22 c_mit_10_20_0
L22 c_mit_10_10_0_100
L22 c_mit_10_10_t8
L22 c_mit_armor0
L22 c_mit_dmg0
L22 c_mit_armor_neg
L22 c_mit_armor30
L22 c_prot_10_8
L22 c_prot_10_20
L22 c_prot_10_25
L22 c_prot_10_neg
L22 c_prot_dmg0
L22 c_fin_q_10_10_0_8
L22 c_fin_dmg_6
L22 c_fin_dmg_raw10
L22 c_fin_dmg_zero
L22 c_fin_dmg_min1
L22 c_atk_cd0
L22 c_atk_ticks_neg
L22 c_atk_ticks0
L22 c_atk_ticks6
L22 c_atk_ticks11
L22 c_atk_ticks12
L22 c_atk_ticks20
L22 c_scaled_10_6_12
L22 c_crit_none
L22 c_crit_yes
L22 c_crit_sweep
L22 c_crit_5
L22 c_crit_zero
L22 c_kb_1000_250
L22 c_kb_resist_hi
L22 c_kb_resist_neg
L22 c_kb_base_neg
L22 s_light0
L22 s_light1
L22 s_light_neg
L22 s_diff0
L22 s_diff1
L22 s_diff3
L22 s_cap_ok
L22 s_cap_full
L22 s_cap_zero
L22 s_cap_negcount
L22 s_dist_ok
L22 s_dist_lo_edge
L22 s_dist_below
L22 s_dist_hi_edge
L22 s_dist_above
L22 s_dist_max_lt_min
L22 s_allowed_ok
L22 s_allowed_light
L22 s_allowed_diff
L22 s_allowed_cap
L22 s_allowed_near
L22 s_despawn_far
L22 s_despawn_hostile_mid
L22 s_despawn_passive_mid
L22 s_despawn_edge
L22 s_despawn_hostile_edge
L22 s_pack0
L22 s_pack3
L22 s_pack4
L22 s_packneg3
L22 s_packmax0
L22 s_weight0
L22 s_weight9
L22 s_weight10
L22 s_weight39
L22 s_weight40
L22 s_weight99
L22 s_weight100
L22 s_weight_neg
L22 s_weight_null
L22 s_weight_n0
L22 s_weight_zeroarr
L22 s_baby0
L22 s_baby20
L22 s_baby19
L22 s_babyneg20
L22 s_limit_hostile
L22 s_limit_passive
L22 t_expected5
L22 t_expected3
L22 t_expected13
L22 t_expected4
L22 t_can_before
L22 t_can_null
L22 t_can_low
L22 t_can_high
L22 t_place5
L22 t_trunk_bottom
L22 t_trunk_top
L22 t_topcap
L22 t_canopy_skip_corner
L22 t_canopy_edge
L22 t_canopy_trunk
L22 t_layer3_corner
L22 t_layer3_edge
L22 t_layer3_trunk
L22 t_plus_edge
L22 t_plus_corner
L22 t_place_again
L22 t_again_blocked
L22 t_null_world
L22 t_log0
L22 t_height3_place
L22 t_height13_place
L22 t_blocked_can
L22 t_blocked_place
L22 t_leaf_skip_count
L22 t_leaf_keep_stone
L22 t_leaf_new_trunk
L22 t_leaf_new_canopy
L22 t_world_null_get
L22 io_shift_to_chest60
L22 io_chest_item1_40
L22 io_chest_item2_20
L22 io_inv_item1_0
L22 io_inv_item2_0
L22 io_chest_not_empty
L22 io_shift_back60
L22 io_chest_empty
L22 io_inv1_40
L22 io_inv2_20
L22 io_push_item1_70
L22 io_chest_item1_70
L22 io_inv_item1_0b
L22 io_inv_item2_20b
L22 io_hotbar_move10
L22 io_inv_item1_5
L22 io_inv_item2_0b
L22 io_chest2_item2_10
L22 io_chest2_item1_0
L22 io_clamp_move5
L22 io_back15
L22 io_null_shift_chest
L22 io_null_shift_player
L22 io_null_push
L22 io_null_count
L22 io_null_empty
L22 io_shift_end0
L22 io_shift_startgtend
L22 io_shift_neg_start

.section .text

.macro C22 reg, val, name
    mov     rdi, \reg
    mov     rsi, \val
    lea     rdx, [rip + \name\()_lbl]
    call    rt_check_eq
.endm

.macro C32 reg32, val, name
    mov     edi, \reg32
    mov     rsi, \val
    lea     rdx, [rip + \name\()_lbl]
    call    rt_check_eq
.endm

.macro SET22 x, y, z, st
    mov     rdi, qword ptr [rip + t22_world]
    mov     esi, \x
    mov     edx, \y
    mov     ecx, \z
    mov     r8d, \st
    call    world_set_block
.endm

.macro GET22 x, y, z, want, name
    mov     rdi, qword ptr [rip + t22_world]
    mov     esi, \x
    mov     edx, \y
    mov     ecx, \z
    call    world_get_block
    mov     rdi, rax
    mov     rsi, \want
    lea     rdx, [rip + \name\()_lbl]
    call    rt_check_eq
.endm

.macro CALL2 name, a, b
    mov     edi, \a
    mov     esi, \b
    call    \name
.endm

.macro CALL3 name, a, b, c
    mov     edi, \a
    mov     esi, \b
    mov     edx, \c
    call    \name
.endm

.macro CALL4 name, a, b, c, d
    mov     edi, \a
    mov     esi, \b
    mov     edx, \c
    mov     ecx, \d
    call    \name
.endm

.global selftest22_main
.type selftest22_main, @function
selftest22_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16

    # ================= combat =================
    CALL2 combat_armor_durability, 0, 0
    C32 eax, 0, c_armor_dur0
    CALL2 combat_armor_durability, 1, 0
    C32 eax, 1, c_armor_dur1
    CALL2 combat_armor_durability, 4, 0
    C32 eax, 1, c_armor_dur4
    CALL2 combat_armor_durability, 8, 0
    C32 eax, 2, c_armor_dur8
    CALL2 combat_armor_durability, 20, 0
    C32 eax, 5, c_armor_dur20
    mov     rdi, -3
    xor     esi, esi
    call    combat_armor_durability
    C32 eax, 0, c_armor_durneg

    CALL3 combat_armor_mitigate_q1000, 10, 10, 0
    C32 eax, 8000, c_mit_10_10_0
    CALL3 combat_armor_mitigate_q1000, 10, 20, 0
    C32 eax, 4000, c_mit_10_20_0
    # armor 10, damage 100, toughness 0 -> eff clamps to armor/5=2 -> 92%
    CALL3 combat_armor_mitigate_q1000, 100, 10, 0
    C32 eax, 92000, c_mit_10_10_0_100
    CALL3 combat_armor_mitigate_q1000, 10, 10, 8
    C32 eax, 7600, c_mit_10_10_t8
    CALL3 combat_armor_mitigate_q1000, 10, 0, 0
    C32 eax, 10000, c_mit_armor0
    CALL3 combat_armor_mitigate_q1000, 0, 10, 0
    C32 eax, 0, c_mit_dmg0
    mov     edi, 10
    mov     rsi, -5
    xor     edx, edx
    call    combat_armor_mitigate_q1000
    C32 eax, 10000, c_mit_armor_neg
    CALL3 combat_armor_mitigate_q1000, 10, 30, 0
    C32 eax, 2000, c_mit_armor30

    CALL2 combat_protection_q1000, 10, 8
    C32 eax, 6800, c_prot_10_8
    CALL2 combat_protection_q1000, 10, 20
    C32 eax, 2000, c_prot_10_20
    CALL2 combat_protection_q1000, 10, 25
    C32 eax, 2000, c_prot_10_25
    mov     edi, 10
    mov     rsi, -4
    call    combat_protection_q1000
    C32 eax, 10000, c_prot_10_neg
    CALL2 combat_protection_q1000, 0, 8
    C32 eax, 0, c_prot_dmg0

    CALL4 combat_final_damage_q1000, 10, 10, 0, 8
    C32 eax, 5440, c_fin_q_10_10_0_8
    CALL4 combat_final_damage, 10, 10, 0, 8
    C32 eax, 6, c_fin_dmg_6
    CALL4 combat_final_damage, 10, 0, 0, 0
    C32 eax, 10, c_fin_dmg_raw10
    CALL4 combat_final_damage, 0, 10, 0, 8
    C32 eax, 0, c_fin_dmg_zero
    CALL4 combat_final_damage, 1, 20, 0, 0
    C32 eax, 1, c_fin_dmg_min1

    CALL2 combat_attack_strength_q1000, 5, 0
    C32 eax, 1000, c_atk_cd0
    mov     rdi, -1
    mov     esi, 12
    call    combat_attack_strength_q1000
    C32 eax, 200, c_atk_ticks_neg
    CALL2 combat_attack_strength_q1000, 0, 12
    C32 eax, 200, c_atk_ticks0
    CALL2 combat_attack_strength_q1000, 6, 12
    C32 eax, 400, c_atk_ticks6
    CALL2 combat_attack_strength_q1000, 11, 12
    C32 eax, 871, c_atk_ticks11
    CALL2 combat_attack_strength_q1000, 12, 12
    C32 eax, 1000, c_atk_ticks12
    CALL2 combat_attack_strength_q1000, 20, 12
    C32 eax, 1000, c_atk_ticks20
    CALL3 combat_scaled_attack, 10, 6, 12
    C32 eax, 4, c_scaled_10_6_12
    CALL3 combat_crit_damage, 10, 0, 0
    C32 eax, 10, c_crit_none
    CALL3 combat_crit_damage, 10, 1, 0
    C32 eax, 15, c_crit_yes
    CALL3 combat_crit_damage, 10, 1, 1
    C32 eax, 10, c_crit_sweep
    CALL3 combat_crit_damage, 5, 1, 0
    C32 eax, 7, c_crit_5
    CALL3 combat_crit_damage, 0, 1, 0
    C32 eax, 0, c_crit_zero
    CALL2 combat_knockback_q1000, 1000, 250
    C32 eax, 750, c_kb_1000_250
    CALL2 combat_knockback_q1000, 1000, 1500
    C32 eax, 0, c_kb_resist_hi
    mov     edi, 1000
    mov     rsi, -5
    call    combat_knockback_q1000
    C32 eax, 1000, c_kb_resist_neg
    CALL2 combat_knockback_q1000, 0, 250
    C32 eax, 0, c_kb_base_neg

    # ================= spawn rules =================
    CALL2 spawn_hostile_light_ok, 0, 0
    C32 eax, 1, s_light0
    CALL2 spawn_hostile_light_ok, 1, 0
    C32 eax, 0, s_light1
    mov     rdi, -1
    xor     esi, esi
    call    spawn_hostile_light_ok
    C32 eax, 0, s_light_neg
    CALL2 spawn_difficulty_allows_hostile, 0, 0
    C32 eax, 0, s_diff0
    CALL2 spawn_difficulty_allows_hostile, 1, 0
    C32 eax, 1, s_diff1
    CALL2 spawn_difficulty_allows_hostile, 3, 0
    C32 eax, 1, s_diff3
    CALL2 spawn_cap_allows, 69, 70
    C32 eax, 1, s_cap_ok
    CALL2 spawn_cap_allows, 70, 70
    C32 eax, 0, s_cap_full
    CALL2 spawn_cap_allows, 0, 0
    C32 eax, 0, s_cap_zero
    CALL2 spawn_cap_allows, -1, 70
    C32 eax, 0, s_cap_negcount
    CALL3 spawn_distance_ok, 100, 5, 10
    C32 eax, 1, s_dist_ok
    CALL3 spawn_distance_ok, 25, 5, 10
    C32 eax, 1, s_dist_lo_edge
    CALL3 spawn_distance_ok, 24, 5, 10
    C32 eax, 0, s_dist_below
    CALL3 spawn_distance_ok, 100, 5, 10
    C32 eax, 1, s_dist_hi_edge
    CALL3 spawn_distance_ok, 101, 5, 10
    C32 eax, 0, s_dist_above
    CALL3 spawn_distance_ok, 50, 10, 5
    C32 eax, 0, s_dist_max_lt_min

    # spawn_hostile_allowed(light,difficulty,count,cap,d2,minD): 6 args
    sub     rsp, 16
    mov     dword ptr [rsp + 0], 5
    mov     edi, 0
    mov     esi, 1
    mov     edx, 0
    mov     ecx, 70
    mov     r8d, 400
    mov     r9d, 5
    call    spawn_hostile_allowed
    add     rsp, 16
    C32 eax, 1, s_allowed_ok
    sub     rsp, 16
    mov     dword ptr [rsp + 0], 5
    mov     edi, 1
    mov     esi, 1
    mov     edx, 0
    mov     ecx, 70
    mov     r8d, 400
    mov     r9d, 5
    call    spawn_hostile_allowed
    add     rsp, 16
    C32 eax, 0, s_allowed_light
    sub     rsp, 16
    mov     dword ptr [rsp + 0], 5
    mov     edi, 0
    mov     esi, 0
    mov     edx, 0
    mov     ecx, 70
    mov     r8d, 400
    mov     r9d, 5
    call    spawn_hostile_allowed
    add     rsp, 16
    C32 eax, 0, s_allowed_diff
    sub     rsp, 16
    mov     dword ptr [rsp + 0], 5
    mov     edi, 0
    mov     esi, 1
    mov     edx, 70
    mov     ecx, 70
    mov     r8d, 400
    mov     r9d, 5
    call    spawn_hostile_allowed
    add     rsp, 16
    C32 eax, 0, s_allowed_cap
    sub     rsp, 16
    mov     dword ptr [rsp + 0], 5
    mov     edi, 0
    mov     esi, 1
    mov     edx, 0
    mov     ecx, 70
    mov     r8d, 16
    mov     r9d, 5
    call    spawn_hostile_allowed
    add     rsp, 16
    C32 eax, 0, s_allowed_near

    CALL2 spawn_despawn_action, 20000, 0
    C32 eax, 2, s_despawn_far
    CALL2 spawn_despawn_action, 2000, 1
    C32 eax, 1, s_despawn_hostile_mid
    CALL2 spawn_despawn_action, 2000, 0
    C32 eax, 0, s_despawn_passive_mid
    CALL2 spawn_despawn_action, 1024, 1
    C32 eax, 0, s_despawn_edge
    CALL2 spawn_despawn_action, 16384, 1
    C32 eax, 1, s_despawn_hostile_edge

    CALL2 spawn_pack_count, 0, 4
    C32 eax, 1, s_pack0
    CALL2 spawn_pack_count, 3, 4
    C32 eax, 4, s_pack3
    CALL2 spawn_pack_count, 4, 4
    C32 eax, 1, s_pack4
    mov     rdi, -3
    mov     esi, 4
    call    spawn_pack_count
    C32 eax, 4, s_packneg3
    CALL2 spawn_pack_count, 7, 0
    C32 eax, 1, s_packmax0

    # spawn_weight_pick(roll, weights, n)
    xor     edi, edi
    lea     rsi, [rip + t22_weights]
    mov     edx, 4
    call    spawn_weight_pick
    C32 eax, 0, s_weight0
    mov     edi, 9
    lea     rsi, [rip + t22_weights]
    mov     edx, 4
    call    spawn_weight_pick
    C32 eax, 0, s_weight9
    mov     edi, 10
    lea     rsi, [rip + t22_weights]
    mov     edx, 4
    call    spawn_weight_pick
    C32 eax, 2, s_weight10
    mov     edi, 39
    lea     rsi, [rip + t22_weights]
    mov     edx, 4
    call    spawn_weight_pick
    C32 eax, 2, s_weight39
    mov     edi, 40
    lea     rsi, [rip + t22_weights]
    mov     edx, 4
    call    spawn_weight_pick
    C32 eax, 3, s_weight40
    mov     edi, 99
    lea     rsi, [rip + t22_weights]
    mov     edx, 4
    call    spawn_weight_pick
    C32 eax, 3, s_weight99
    mov     edi, 100
    lea     rsi, [rip + t22_weights]
    mov     edx, 4
    call    spawn_weight_pick
    C32 eax, 0, s_weight100
    mov     rdi, -1
    lea     rsi, [rip + t22_weights]
    mov     edx, 4
    call    spawn_weight_pick
    C22 rax, -1, s_weight_neg
    mov     edi, 5
    xor     esi, esi
    mov     edx, 4
    call    spawn_weight_pick
    C22 rax, -1, s_weight_null
    mov     edi, 5
    lea     rsi, [rip + t22_weights]
    xor     edx, edx
    call    spawn_weight_pick
    C22 rax, -1, s_weight_n0
    mov     edi, 5
    lea     rsi, [rip + t22_zero_w]
    mov     edx, 3
    call    spawn_weight_pick
    C22 rax, -1, s_weight_zeroarr

    CALL2 spawn_baby_chance, 0, 0
    C32 eax, 1, s_baby0
    CALL2 spawn_baby_chance, 20, 0
    C32 eax, 1, s_baby20
    CALL2 spawn_baby_chance, 19, 0
    C32 eax, 0, s_baby19
    mov     rdi, -20
    xor     esi, esi
    call    spawn_baby_chance
    C32 eax, 1, s_babyneg20
    CALL2 spawn_despawn_distance_limit, 1, 0
    C32 eax, 128, s_limit_hostile
    CALL2 spawn_despawn_distance_limit, 0, 0
    C32 eax, 32, s_limit_passive

    # ================= tree_gen =================
    CALL2 tree_oak_expected_count, 5, 0
    C32 eax, 58, t_expected5
    CALL2 tree_oak_expected_count, 3, 0
    C32 eax, 0, t_expected3
    CALL2 tree_oak_expected_count, 13, 0
    C32 eax, 0, t_expected13
    CALL2 tree_oak_expected_count, 4, 0
    C32 eax, 57, t_expected4

    mov     edi, 2027
    call    world_create
    mov     qword ptr [rip + t22_world], rax
    mov     rdi, rax
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk

    mov     rdi, qword ptr [rip + t22_world]
    mov     esi, 8
    mov     edx, 60
    mov     ecx, 8
    mov     r8d, 5
    call    tree_can_place
    C32 eax, 1, t_can_before
    xor     edi, edi
    call    tree_can_place
    C32 eax, 0, t_can_null
    mov     rdi, qword ptr [rip + t22_world]
    mov     esi, 8
    mov     edx, 60
    mov     ecx, 8
    mov     r8d, 3
    call    tree_can_place
    C32 eax, 0, t_can_low
    mov     rdi, qword ptr [rip + t22_world]
    mov     esi, 8
    mov     edx, 60
    mov     ecx, 8
    mov     r8d, 13
    call    tree_can_place
    C32 eax, 0, t_can_high

    mov     rdi, qword ptr [rip + t22_world]
    mov     esi, 8
    mov     edx, 60
    mov     ecx, 8
    mov     r8d, 5
    mov     r9d, 1
    call    tree_place_oak
    C32 eax, 58, t_place5
    GET22 8, 60, 8, 1, t_trunk_bottom
    GET22 8, 64, 8, 1, t_trunk_top
    GET22 8, 66, 8, 2, t_topcap
    GET22 6, 62, 6, 0, t_canopy_skip_corner
    GET22 8, 62, 10, 2, t_canopy_edge
    GET22 8, 62, 8, 1, t_canopy_trunk
    GET22 7, 64, 7, 2, t_layer3_corner
    GET22 8, 64, 9, 2, t_layer3_edge
    GET22 8, 64, 8, 1, t_layer3_trunk
    GET22 8, 65, 9, 2, t_plus_edge
    GET22 7, 65, 7, 0, t_plus_corner

    mov     rdi, qword ptr [rip + t22_world]
    mov     esi, 8
    mov     edx, 60
    mov     ecx, 8
    mov     r8d, 5
    mov     r9d, 1
    call    tree_place_oak
    C32 eax, 0, t_place_again
    mov     rdi, qword ptr [rip + t22_world]
    mov     esi, 8
    mov     edx, 60
    mov     ecx, 8
    mov     r8d, 5
    call    tree_can_place
    C32 eax, 0, t_again_blocked
    xor     edi, edi
    mov     esi, 8
    mov     edx, 60
    mov     ecx, 8
    mov     r8d, 5
    mov     r9d, 1
    call    tree_place_oak
    C22 rax, -1, t_null_world
    mov     rdi, qword ptr [rip + t22_world]
    mov     esi, 20
    mov     edx, 60
    mov     ecx, 20
    mov     r8d, 5
    xor     r9d, r9d
    call    tree_place_oak
    C22 rax, -1, t_log0
    mov     rdi, qword ptr [rip + t22_world]
    mov     esi, 20
    mov     edx, 60
    mov     ecx, 20
    mov     r8d, 3
    mov     r9d, 1
    call    tree_place_oak
    C22 rax, -1, t_height3_place
    mov     rdi, qword ptr [rip + t22_world]
    mov     esi, 20
    mov     edx, 60
    mov     ecx, 20
    mov     r8d, 13
    mov     r9d, 1
    call    tree_place_oak
    C22 rax, -1, t_height13_place

    # blocked trunk at (4,60,4)
    SET22 4, 60, 4, 3
    mov     rdi, qword ptr [rip + t22_world]
    mov     esi, 4
    mov     edx, 60
    mov     ecx, 4
    mov     r8d, 5
    call    tree_can_place
    C32 eax, 0, t_blocked_can
    mov     rdi, qword ptr [rip + t22_world]
    mov     esi, 4
    mov     edx, 60
    mov     ecx, 4
    mov     r8d, 5
    mov     r9d, 1
    call    tree_place_oak
    C32 eax, 0, t_blocked_place

    # pre-existing leaf spot at (10,62,12) for tree at (12,60,12): count 57
    SET22 10, 62, 12, 3
    mov     rdi, qword ptr [rip + t22_world]
    mov     esi, 12
    mov     edx, 60
    mov     ecx, 12
    mov     r8d, 5
    mov     r9d, 1
    call    tree_place_oak
    C32 eax, 57, t_leaf_skip_count
    GET22 10, 62, 12, 3, t_leaf_keep_stone
    GET22 12, 62, 12, 1, t_leaf_new_trunk
    GET22 12, 62, 10, 2, t_leaf_new_canopy
    xor     edi, edi
    mov     esi, 1
    mov     edx, 60
    mov     ecx, 1
    call    world_get_block
    mov     rdi, rax
    mov     rsi, -1
    lea     rdx, [rip + t_world_null_get_lbl]
    call    rt_check_eq

    # ================= container_io =================
    call    item_registry_create
    mov     qword ptr [rip + t22_reg], rax
    mov     edi, 1
    lea     rsi, [rip + t22_item1]
    mov     edx, 64
    xor     ecx, ecx
    xor     r8d, r8d
    xor     r9d, r9d
    call    item_type_create
    mov     rdi, qword ptr [rip + t22_reg]
    mov     rsi, rax
    call    item_register
    mov     edi, 2
    lea     rsi, [rip + t22_item2]
    mov     edx, 64
    xor     ecx, ecx
    xor     r8d, r8d
    xor     r9d, r9d
    call    item_type_create
    mov     rdi, qword ptr [rip + t22_reg]
    mov     rsi, rax
    call    item_register
    call    inventory_create
    mov     qword ptr [rip + t22_inv], rax
    xor     edi, edi
    call    chest_create
    mov     qword ptr [rip + t22_chest], rax
    xor     edi, edi
    call    chest_create
    mov     qword ptr [rip + t22_chest2], rax

    # add item1 40 and item2 20 to inventory
    lea     rdi, [rip + t22_stack]
    mov     esi, 1
    mov     edx, 40
    xor     ecx, ecx
    call    item_stack_init
    mov     rdi, qword ptr [rip + t22_inv]
    lea     rsi, [rip + t22_stack]
    mov     rdx, qword ptr [rip + t22_reg]
    call    inventory_add_stack
    lea     rdi, [rip + t22_stack]
    mov     esi, 2
    mov     edx, 20
    xor     ecx, ecx
    call    item_stack_init
    mov     rdi, qword ptr [rip + t22_inv]
    lea     rsi, [rip + t22_stack]
    mov     rdx, qword ptr [rip + t22_reg]
    call    inventory_add_stack

    # shift slots [0,36) to chest -> 60
    mov     rdi, qword ptr [rip + t22_chest]
    mov     rsi, qword ptr [rip + t22_inv]
    mov     rdx, qword ptr [rip + t22_reg]
    xor     ecx, ecx
    mov     r8d, 36
    call    container_shift_to_chest
    C32 eax, 60, io_shift_to_chest60
    mov     rdi, qword ptr [rip + t22_chest]
    mov     rsi, qword ptr [rip + t22_inv]
    mov     edx, 1
    call    container_count_item
    C32 eax, 40, io_chest_item1_40
    mov     rdi, qword ptr [rip + t22_chest]
    mov     rsi, qword ptr [rip + t22_inv]
    mov     edx, 2
    call    container_count_item
    C32 eax, 20, io_chest_item2_20
    mov     rdi, qword ptr [rip + t22_inv]
    mov     esi, 1
    call    inventory_count_item
    C32 eax, 0, io_inv_item1_0
    mov     rdi, qword ptr [rip + t22_inv]
    mov     esi, 2
    call    inventory_count_item
    C32 eax, 0, io_inv_item2_0
    mov     rdi, qword ptr [rip + t22_chest]
    call    container_is_empty
    C32 eax, 0, io_chest_not_empty

    # shift all back -> 60
    mov     rdi, qword ptr [rip + t22_chest]
    mov     rsi, qword ptr [rip + t22_inv]
    mov     rdx, qword ptr [rip + t22_reg]
    call    container_shift_to_player
    C32 eax, 60, io_shift_back60
    mov     rdi, qword ptr [rip + t22_chest]
    call    container_is_empty
    C32 eax, 1, io_chest_empty
    mov     rdi, qword ptr [rip + t22_inv]
    mov     esi, 1
    call    inventory_count_item
    C32 eax, 40, io_inv1_40
    mov     rdi, qword ptr [rip + t22_inv]
    mov     esi, 2
    call    inventory_count_item
    C32 eax, 20, io_inv2_20

    # push only item1 after adding 30 -> 70 item1 into chest, item2 stays 20
    lea     rdi, [rip + t22_stack]
    mov     esi, 1
    mov     edx, 30
    xor     ecx, ecx
    call    item_stack_init
    mov     rdi, qword ptr [rip + t22_inv]
    lea     rsi, [rip + t22_stack]
    mov     rdx, qword ptr [rip + t22_reg]
    call    inventory_add_stack
    mov     rdi, qword ptr [rip + t22_chest]
    mov     rsi, qword ptr [rip + t22_inv]
    mov     rdx, qword ptr [rip + t22_reg]
    mov     ecx, 1
    call    container_push_item
    C32 eax, 70, io_push_item1_70
    mov     rdi, qword ptr [rip + t22_chest]
    mov     rsi, qword ptr [rip + t22_inv]
    mov     edx, 1
    call    container_count_item
    C32 eax, 70, io_chest_item1_70
    mov     rdi, qword ptr [rip + t22_inv]
    mov     esi, 1
    call    inventory_count_item
    C32 eax, 0, io_inv_item1_0b
    mov     rdi, qword ptr [rip + t22_inv]
    mov     esi, 2
    call    inventory_count_item
    C32 eax, 20, io_inv_item2_20b

    # hotbar range [0,1): only slot0 item2 10 moves
    mov     rdi, qword ptr [rip + t22_inv]
    call    inventory_clear
    lea     rdi, [rip + t22_stack]
    mov     esi, 2
    mov     edx, 10
    xor     ecx, ecx
    call    item_stack_init
    mov     rdi, qword ptr [rip + t22_inv]
    lea     rsi, [rip + t22_stack]
    mov     rdx, qword ptr [rip + t22_reg]
    call    inventory_add_stack
    lea     rdi, [rip + t22_stack]
    mov     esi, 1
    mov     edx, 5
    xor     ecx, ecx
    call    item_stack_init
    mov     rdi, qword ptr [rip + t22_inv]
    lea     rsi, [rip + t22_stack]
    mov     rdx, qword ptr [rip + t22_reg]
    call    inventory_add_stack
    mov     rdi, qword ptr [rip + t22_chest2]
    mov     rsi, qword ptr [rip + t22_inv]
    mov     rdx, qword ptr [rip + t22_reg]
    xor     ecx, ecx
    mov     r8d, 1
    call    container_shift_to_chest
    C32 eax, 10, io_hotbar_move10
    mov     rdi, qword ptr [rip + t22_inv]
    mov     esi, 1
    call    inventory_count_item
    C32 eax, 5, io_inv_item1_5
    mov     rdi, qword ptr [rip + t22_inv]
    mov     esi, 2
    call    inventory_count_item
    C32 eax, 0, io_inv_item2_0b
    mov     rdi, qword ptr [rip + t22_chest2]
    mov     rsi, qword ptr [rip + t22_inv]
    mov     edx, 2
    call    container_count_item
    C32 eax, 10, io_chest2_item2_10
    mov     rdi, qword ptr [rip + t22_chest2]
    mov     rsi, qword ptr [rip + t22_inv]
    mov     edx, 1
    call    container_count_item
    # chest2 holds 0 item1, inventory still holds 5 -> total 5
    C32 eax, 5, io_chest2_item1_0
    # clamped range [-5,100] moves remaining item1 5
    mov     rdi, qword ptr [rip + t22_chest2]
    mov     rsi, qword ptr [rip + t22_inv]
    mov     rdx, qword ptr [rip + t22_reg]
    mov     rcx, -5
    mov     r8d, 100
    call    container_shift_to_chest
    C32 eax, 5, io_clamp_move5
    mov     rdi, qword ptr [rip + t22_chest2]
    mov     rsi, qword ptr [rip + t22_inv]
    mov     rdx, qword ptr [rip + t22_reg]
    call    container_shift_to_player
    C32 eax, 15, io_back15

    # null and boundary args
    xor     edi, edi
    mov     rsi, qword ptr [rip + t22_inv]
    mov     rdx, qword ptr [rip + t22_reg]
    xor     ecx, ecx
    mov     r8d, 36
    call    container_shift_to_chest
    C22 rax, -1, io_null_shift_chest
    xor     edi, edi
    mov     rsi, qword ptr [rip + t22_inv]
    mov     rdx, qword ptr [rip + t22_reg]
    call    container_shift_to_player
    C22 rax, -1, io_null_shift_player
    xor     edi, edi
    mov     rsi, qword ptr [rip + t22_inv]
    mov     rdx, qword ptr [rip + t22_reg]
    mov     ecx, 1
    call    container_push_item
    C22 rax, -1, io_null_push
    xor     edi, edi
    mov     rsi, qword ptr [rip + t22_inv]
    mov     edx, 1
    call    container_count_item
    C22 rax, -1, io_null_count
    xor     edi, edi
    call    container_is_empty
    C22 rax, -1, io_null_empty
    mov     rdi, qword ptr [rip + t22_chest2]
    mov     rsi, qword ptr [rip + t22_inv]
    mov     rdx, qword ptr [rip + t22_reg]
    xor     ecx, ecx
    xor     r8d, r8d
    call    container_shift_to_chest
    C32 eax, 0, io_shift_end0
    mov     rdi, qword ptr [rip + t22_chest2]
    mov     rsi, qword ptr [rip + t22_inv]
    mov     rdx, qword ptr [rip + t22_reg]
    mov     ecx, 10
    mov     r8d, 5
    call    container_shift_to_chest
    C32 eax, 0, io_shift_startgtend
    mov     rdi, qword ptr [rip + t22_chest2]
    mov     rsi, qword ptr [rip + t22_inv]
    mov     rdx, qword ptr [rip + t22_reg]
    mov     rcx, -3
    mov     r8d, 0
    call    container_shift_to_chest
    C32 eax, 0, io_shift_neg_start

    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
