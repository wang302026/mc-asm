.intel_syntax noprefix

# Slice 24 self-test: auto-generated assertion table (biome/entity_ai/terrain/redstone/anvil).

.section .bss
.align 16
t24_out: .skip 32
t24_out2: .skip 32

.section .rodata
.align 4
t24_nearest: .long 4, 9, 16, 1
t24_spline: .quad 0, 0, 0, 1000, 100, 0, 2000, 50, 0
t24_one: .quad 0, 7, 0

.section .text
.macro CHECK24 val, lab
    mov rdi, rax
    mov rsi, \val
    lea rdx, [rip + \lab]
    call rt_check_eq
.endm

.global selftest24_main
.type selftest24_main, @function
selftest24_main:
    push rbx
    sub rsp, 8
    # bio_temp_1
    mov rdi, 1
    call bio_temperature
    mov rsi, 2000
    lea rdx, [rip + t24_l0]
    mov rdi, rax
    call rt_check_eq
    # bio_temp_4
    mov rdi, 4
    call bio_temperature
    mov rsi, 800
    lea rdx, [rip + t24_l1]
    mov rdi, rax
    call rt_check_eq
    # bio_temp_at_440
    mov rdi, 4
    mov rsi, 100
    call bio_temp_at
    mov rsi, 440
    lea rdx, [rip + t24_l2]
    mov rdi, rax
    call rt_check_eq
    # bio_precip_rain
    mov rdi, 4
    mov rsi, 800
    mov rdx, 64
    call bio_precipitation
    mov rsi, 1
    lea rdx, [rip + t24_l3]
    mov rdi, rax
    call rt_check_eq
    # bio_precip_snow
    mov rdi, 16
    mov rsi, -700
    mov rdx, 64
    call bio_precipitation
    mov rsi, 2
    lea rdx, [rip + t24_l4]
    mov rdi, rax
    call rt_check_eq
    # bio_precip_none
    mov rdi, 1
    mov rsi, 2000
    mov rdx, 64
    call bio_precipitation
    mov rsi, 0
    lea rdx, [rip + t24_l5]
    mov rdi, rax
    call rt_check_eq
    # bio_precip_hot
    mov rdi, 4
    mov rsi, 2000
    mov rdx, 64
    call bio_precipitation
    mov rsi, 0
    lea rdx, [rip + t24_l6]
    mov rdi, rax
    call rt_check_eq
    # bio_water_freeze
    mov rdi, 16
    mov rsi, -700
    mov rdx, 64
    call bio_water_freeze
    mov rsi, 1
    lea rdx, [rip + t24_l7]
    mov rdi, rax
    call rt_check_eq
    # bio_grass_desert
    mov rdi, 1
    call bio_grass_color
    mov rsi, 12564309
    lea rdx, [rip + t24_l8]
    mov rdi, rax
    call rt_check_eq
    # bio_grass_plains
    mov rdi, 4
    call bio_grass_color
    mov rsi, 9551193
    lea rdx, [rip + t24_l9]
    mov rdi, rax
    call rt_check_eq
    # bio_grass_ocean
    mov rdi, 0
    call bio_grass_color
    mov rsi, 7979098
    lea rdx, [rip + t24_l10]
    mov rdi, rax
    call rt_check_eq
    # bio_water_ocean
    mov rdi, 0
    call bio_water_color
    mov rsi, 4159204
    lea rdx, [rip + t24_l11]
    mov rdi, rax
    call rt_check_eq
    # bio_water_nether
    mov rdi, 40
    call bio_water_color
    mov rsi, 9460055
    lea rdx, [rip + t24_l12]
    mov rdi, rax
    call rt_check_eq
    # bio_sky_nether
    mov rdi, 40
    call bio_sky_color
    mov rsi, 3344392
    lea rdx, [rip + t24_l13]
    mov rdi, rax
    call rt_check_eq
    # bio_sky_end
    mov rdi, 45
    call bio_sky_color
    mov rsi, 0
    lea rdx, [rip + t24_l14]
    mov rdi, rax
    call rt_check_eq
    # bio_fog_nether
    mov rdi, 40
    mov rsi, 0
    call bio_fog_color
    mov rsi, 3344392
    lea rdx, [rip + t24_l15]
    mov rdi, rax
    call rt_check_eq
    # bio_fog_end
    mov rdi, 45
    mov rsi, 0
    call bio_fog_color
    mov rsi, 10518688
    lea rdx, [rip + t24_l16]
    mov rdi, rax
    call rt_check_eq
    # bio_fog_rain
    mov rdi, 4
    mov rsi, 1
    call bio_fog_color
    mov rsi, 10531008
    lea rdx, [rip + t24_l17]
    mov rdi, rax
    call rt_check_eq
    # bio_fog_clear
    mov rdi, 4
    mov rsi, 0
    call bio_fog_color
    mov rsi, 12638463
    lea rdx, [rip + t24_l18]
    mov rdi, rax
    call rt_check_eq
    # bio_cloud_clear
    mov rdi, 4
    mov rsi, 0
    mov rdx, 0
    call bio_cloud_color
    mov rsi, 16777215
    lea rdx, [rip + t24_l19]
    mov rdi, rax
    call rt_check_eq
    # bio_cloud_rain
    mov rdi, 4
    mov rsi, 1
    mov rdx, 0
    call bio_cloud_color
    mov rsi, 7635596
    lea rdx, [rip + t24_l20]
    mov rdi, rax
    call rt_check_eq
    # bio_cloud_thunder
    mov rdi, 4
    mov rsi, 1
    mov rdx, 1
    call bio_cloud_color
    mov rsi, 3159100
    lea rdx, [rip + t24_l21]
    mov rdi, rax
    call rt_check_eq
    # bio_spawn_desert
    mov rdi, 1
    mov rsi, 0
    call bio_spawn_weight
    mov rsi, 0
    lea rdx, [rip + t24_l22]
    mov rdi, rax
    call rt_check_eq
    # bio_spawn_plains
    mov rdi, 4
    mov rsi, 0
    call bio_spawn_weight
    mov rsi, 10
    lea rdx, [rip + t24_l23]
    mov rdi, rax
    call rt_check_eq
    # bio_spawn_nether
    mov rdi, 40
    mov rsi, 1
    call bio_spawn_weight
    mov rsi, 1
    lea rdx, [rip + t24_l24]
    mov rdi, rax
    call rt_check_eq
    # bio_spawn_ocean
    mov rdi, 0
    mov rsi, 2
    call bio_spawn_weight
    mov rsi, 8
    lea rdx, [rip + t24_l25]
    mov rdi, rax
    call rt_check_eq
    # bio_spawn_plains_hostile
    mov rdi, 4
    mov rsi, 2
    call bio_spawn_weight
    mov rsi, 0
    lea rdx, [rip + t24_l26]
    mov rdi, rax
    call rt_check_eq
    # bio_spawn_desert_creature
    mov rdi, 1
    mov rsi, 5
    call bio_spawn_weight
    mov rsi, 8
    lea rdx, [rip + t24_l27]
    mov rdi, rax
    call rt_check_eq
    # bio_amb_ocean
    mov rdi, 0
    call bio_ambient_sound
    mov rsi, 1
    lea rdx, [rip + t24_l28]
    mov rdi, rax
    call rt_check_eq
    # bio_amb_nether
    mov rdi, 40
    call bio_ambient_sound
    mov rsi, 4
    lea rdx, [rip + t24_l29]
    mov rdi, rax
    call rt_check_eq
    # bio_amb_end
    mov rdi, 45
    call bio_ambient_sound
    mov rsi, 5
    lea rdx, [rip + t24_l30]
    mov rdi, rax
    call rt_check_eq
    # bio_amb_35
    mov rdi, 35
    call bio_ambient_sound
    mov rsi, 3
    lea rdx, [rip + t24_l31]
    mov rdi, rax
    call rt_check_eq
    # bio_amb_29
    mov rdi, 29
    call bio_ambient_sound
    mov rsi, 6
    lea rdx, [rip + t24_l32]
    mov rdi, rax
    call rt_check_eq
    # bio_amb_plains
    mov rdi, 4
    call bio_ambient_sound
    mov rsi, 0
    lea rdx, [rip + t24_l33]
    mov rdi, rax
    call rt_check_eq
    # bio_rain_desert
    mov rdi, 1
    mov rsi, 1
    mov rdx, 0
    call bio_rain_sound
    mov rsi, 1
    lea rdx, [rip + t24_l34]
    mov rdi, rax
    call rt_check_eq
    # bio_rain_taiga
    mov rdi, 16
    mov rsi, 1
    mov rdx, 0
    call bio_rain_sound
    mov rsi, 3
    lea rdx, [rip + t24_l35]
    mov rdi, rax
    call rt_check_eq
    # bio_rain_plains
    mov rdi, 4
    mov rsi, 1
    mov rdx, 0
    call bio_rain_sound
    mov rsi, 2
    lea rdx, [rip + t24_l36]
    mov rdi, rax
    call rt_check_eq
    # bio_rain_at_thunder
    mov rdi, 4
    mov rsi, 64
    mov rdx, 800
    mov rcx, 1
    mov r8, 2
    call bio_rain_at
    mov rsi, 2
    lea rdx, [rip + t24_l37]
    mov rdi, rax
    call rt_check_eq
    # bio_rain_at_none
    mov rdi, 4
    mov rsi, 64
    mov rdx, 800
    mov rcx, 0
    mov r8, 0
    call bio_rain_at
    mov rsi, 0
    lea rdx, [rip + t24_l38]
    mov rdi, rax
    call rt_check_eq
    # bio_sky_light_nether
    mov rdi, 40
    call bio_sky_light
    mov rsi, 11
    lea rdx, [rip + t24_l39]
    mov rdi, rax
    call rt_check_eq
    # bio_sky_light_end
    mov rdi, 45
    call bio_sky_light
    mov rsi, 10
    lea rdx, [rip + t24_l40]
    mov rdi, rax
    call rt_check_eq
    # bio_sky_light_plains
    mov rdi, 4
    call bio_sky_light
    mov rsi, 15
    lea rdx, [rip + t24_l41]
    mov rdi, rax
    call rt_check_eq
    # bio_cover_desert
    mov rdi, 1
    call bio_has_ground_cover
    mov rsi, 2
    lea rdx, [rip + t24_l42]
    mov rdi, rax
    call rt_check_eq
    # bio_cover_ocean
    mov rdi, 0
    call bio_has_ground_cover
    mov rsi, 0
    lea rdx, [rip + t24_l43]
    mov rdi, rax
    call rt_check_eq
    # bio_snow_full
    mov rdi, 16
    mov rsi, -700
    mov rdx, 1600
    call bio_snow_accumulate
    mov rsi, 8
    lea rdx, [rip + t24_l44]
    mov rdi, rax
    call rt_check_eq
    # bio_snow_16
    mov rdi, 16
    mov rsi, -700
    mov rdx, 16
    call bio_snow_accumulate
    mov rsi, 1
    lea rdx, [rip + t24_l45]
    mov rdi, rax
    call rt_check_eq
    # bio_compat_self
    mov rdi, 4
    mov rsi, 4
    call bio_compat_score
    mov rsi, 11
    lea rdx, [rip + t24_l46]
    mov rdi, rax
    call rt_check_eq
    # bio_nearest_null
    mov rdi, 0
    mov rsi, 4
    mov rdx, 15
    call bio_find_nearest
    mov rsi, -1
    lea rdx, [rip + t24_l47]
    mov rdi, rax
    call rt_check_eq
    # bio_nearest_n0
lea rdi, [rip + t24_nearest]
    mov rsi, 0
    mov rdx, 15
    call bio_find_nearest
    mov rsi, -1
    lea rdx, [rip + t24_l48]
    mov rdi, rax
    call rt_check_eq
    # bio_select_ocean
    mov rdi, -5000
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    call bio_select
    mov rsi, 0
    lea rdx, [rip + t24_l49]
    mov rdi, rax
    call rt_check_eq
    # bio_select_deep
    mov rdi, 0
    mov rsi, 0
    mov rdx, 2500
    mov rcx, 0
    call bio_select
    mov rsi, 24
    lea rdx, [rip + t24_l50]
    mov rdi, rax
    call rt_check_eq
    # bio_select_deep_neg
    mov rdi, -3000
    mov rsi, 0
    mov rdx, 2500
    mov rcx, 0
    call bio_select
    mov rsi, 0
    lea rdx, [rip + t24_l51]
    mov rdi, rax
    call rt_check_eq
    # bio_select_shore
    mov rdi, -1500
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    call bio_select
    mov rsi, 3
    lea rdx, [rip + t24_l52]
    mov rdi, rax
    call rt_check_eq
    # bio_select_peaks
    mov rdi, 6000
    mov rsi, -3000
    mov rdx, 0
    mov rcx, 0
    call bio_select
    mov rsi, 5
    lea rdx, [rip + t24_l53]
    mov rdi, rax
    call rt_check_eq
    # bio_select_12
    mov rdi, 3500
    mov rsi, -1
    mov rdx, 0
    mov rcx, 0
    call bio_select
    mov rsi, 12
    lea rdx, [rip + t24_l54]
    mov rdi, rax
    call rt_check_eq
    # bio_select_13
    mov rdi, 3500
    mov rsi, 4000
    mov rdx, 0
    mov rcx, 0
    call bio_select
    mov rsi, 13
    lea rdx, [rip + t24_l55]
    mov rdi, rax
    call rt_check_eq
    # bio_select_17
    mov rdi, 0
    mov rsi, 5000
    mov rdx, 0
    mov rcx, 4600
    call bio_select
    mov rsi, 17
    lea rdx, [rip + t24_l56]
    mov rdi, rax
    call rt_check_eq
    # bio_select_18
    mov rdi, 0
    mov rsi, 5000
    mov rdx, 0
    mov rcx, 3000
    call bio_select
    mov rsi, 18
    lea rdx, [rip + t24_l57]
    mov rdi, rax
    call rt_check_eq
    # bio_select_19
    mov rdi, 0
    mov rsi, 5000
    mov rdx, 0
    mov rcx, 1000
    call bio_select
    mov rsi, 19
    lea rdx, [rip + t24_l58]
    mov rdi, rax
    call rt_check_eq
    # bio_select_14
    mov rdi, 0
    mov rsi, -4000
    mov rdx, 0
    mov rcx, 4100
    call bio_select
    mov rsi, 14
    lea rdx, [rip + t24_l59]
    mov rdi, rax
    call rt_check_eq
    # bio_select_5
    mov rdi, 0
    mov rsi, -4000
    mov rdx, 0
    mov rcx, 0
    call bio_select
    mov rsi, 5
    lea rdx, [rip + t24_l60]
    mov rdi, rax
    call rt_check_eq
    # bio_select_28
    mov rdi, 0
    mov rsi, 0
    mov rdx, 800
    mov rcx, 4300
    call bio_select
    mov rsi, 28
    lea rdx, [rip + t24_l61]
    mov rdi, rax
    call rt_check_eq
    # bio_select_29
    mov rdi, 0
    mov rsi, 0
    mov rdx, 600
    mov rcx, 4300
    call bio_select
    mov rsi, 29
    lea rdx, [rip + t24_l62]
    mov rdi, rax
    call rt_check_eq
    # bio_select_20
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, 3000
    call bio_select
    mov rsi, 20
    lea rdx, [rip + t24_l63]
    mov rdi, rax
    call rt_check_eq
    # bio_select_21
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, 2000
    call bio_select
    mov rsi, 21
    lea rdx, [rip + t24_l64]
    mov rdi, rax
    call rt_check_eq
    # bio_select_22
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, 1000
    call bio_select
    mov rsi, 22
    lea rdx, [rip + t24_l65]
    mov rdi, rax
    call rt_check_eq
    # ai_undead_21
    mov rdi, 21
    call ai_is_undead
    mov rsi, 1
    lea rdx, [rip + t24_l66]
    mov rdi, rax
    call rt_check_eq
    # ai_undead_6
    mov rdi, 6
    call ai_is_undead
    mov rsi, 0
    lea rdx, [rip + t24_l67]
    mov rdi, rax
    call rt_check_eq
    # ai_arthro_3
    mov rdi, 3
    call ai_is_arthropod
    mov rsi, 1
    lea rdx, [rip + t24_l68]
    mov rdi, rax
    call rt_check_eq
    # ai_illager_40
    mov rdi, 40
    call ai_is_illager
    mov rsi, 1
    lea rdx, [rip + t24_l69]
    mov rdi, rax
    call rt_check_eq
    # ai_illager_45
    mov rdi, 45
    call ai_is_illager
    mov rsi, 0
    lea rdx, [rip + t24_l70]
    mov rdi, rax
    call rt_check_eq
    # ai_aquatic_50
    mov rdi, 50
    call ai_is_aquatic
    mov rsi, 1
    lea rdx, [rip + t24_l71]
    mov rdi, rax
    call rt_check_eq
    # ai_aquatic_60
    mov rdi, 60
    call ai_is_aquatic
    mov rsi, 0
    lea rdx, [rip + t24_l72]
    mov rdi, rax
    call rt_check_eq
    # ai_fly_60
    mov rdi, 60
    call ai_is_flying
    mov rsi, 1
    lea rdx, [rip + t24_l73]
    mov rdi, rax
    call rt_check_eq
    # ai_fly_0
    mov rdi, 0
    call ai_is_flying
    mov rsi, 0
    lea rdx, [rip + t24_l74]
    mov rdi, rax
    call rt_check_eq
    # ai_boss_22
    mov rdi, 22
    call ai_is_boss
    mov rsi, 1
    lea rdx, [rip + t24_l75]
    mov rdi, rax
    call rt_check_eq
    # ai_boss_0
    mov rdi, 0
    call ai_is_boss
    mov rsi, 0
    lea rdx, [rip + t24_l76]
    mov rdi, rax
    call rt_check_eq
    # ai_neutral_11
    mov rdi, 11
    call ai_is_neutral
    mov rsi, 1
    lea rdx, [rip + t24_l77]
    mov rdi, rax
    call rt_check_eq
    # ai_neutral_0
    mov rdi, 0
    call ai_is_neutral
    mov rsi, 0
    lea rdx, [rip + t24_l78]
    mov rdi, rax
    call rt_check_eq
    # ai_tame_9
    mov rdi, 9
    call ai_is_tameable
    mov rsi, 1
    lea rdx, [rip + t24_l79]
    mov rdi, rax
    call rt_check_eq
    # ai_tame_0
    mov rdi, 0
    call ai_is_tameable
    mov rsi, 0
    lea rdx, [rip + t24_l80]
    mov rdi, rax
    call rt_check_eq
    # ai_breed_6
    mov rdi, 6
    call ai_is_breedable
    mov rsi, 1
    lea rdx, [rip + t24_l81]
    mov rdi, rax
    call rt_check_eq
    # ai_breed_9
    mov rdi, 9
    call ai_is_breedable
    mov rsi, 0
    lea rdx, [rip + t24_l82]
    mov rdi, rax
    call rt_check_eq
    # ai_fire_12
    mov rdi, 12
    call ai_fire_immune
    mov rsi, 1
    lea rdx, [rip + t24_l83]
    mov rdi, rax
    call rt_check_eq
    # ai_fire_0
    mov rdi, 0
    call ai_fire_immune
    mov rsi, 0
    lea rdx, [rip + t24_l84]
    mov rdi, rax
    call rt_check_eq
    # ai_swim_0
    mov rdi, 0
    call ai_can_swim
    mov rsi, 0
    lea rdx, [rip + t24_l85]
    mov rdi, rax
    call rt_check_eq
    # ai_swim_4
    mov rdi, 4
    call ai_can_swim
    mov rsi, 1
    lea rdx, [rip + t24_l86]
    mov rdi, rax
    call rt_check_eq
    # ai_canfly_60
    mov rdi, 60
    call ai_can_fly
    mov rsi, 1
    lea rdx, [rip + t24_l87]
    mov rdi, rax
    call rt_check_eq
    # ai_follow_9
    mov rdi, 9
    call ai_follow_range
    mov rsi, 16
    lea rdx, [rip + t24_l88]
    mov rdi, rax
    call rt_check_eq
    # ai_follow_11
    mov rdi, 11
    call ai_follow_range
    mov rsi, 32
    lea rdx, [rip + t24_l89]
    mov rdi, rax
    call rt_check_eq
    # ai_follow_20
    mov rdi, 20
    call ai_follow_range
    mov rsi, 24
    lea rdx, [rip + t24_l90]
    mov rdi, rax
    call rt_check_eq
    # ai_follow_21
    mov rdi, 21
    call ai_follow_range
    mov rsi, 64
    lea rdx, [rip + t24_l91]
    mov rdi, rax
    call rt_check_eq
    # ai_follow_0
    mov rdi, 0
    call ai_follow_range
    mov rsi, 16
    lea rdx, [rip + t24_l92]
    mov rdi, rax
    call rt_check_eq
    # ai_health_0
    mov rdi, 0
    call ai_health
    mov rsi, 20
    lea rdx, [rip + t24_l93]
    mov rdi, rax
    call rt_check_eq
    # ai_health_4
    mov rdi, 4
    call ai_health
    mov rsi, 40
    lea rdx, [rip + t24_l94]
    mov rdi, rax
    call rt_check_eq
    # ai_health_11
    mov rdi, 11
    call ai_health
    mov rsi, 100
    lea rdx, [rip + t24_l95]
    mov rdi, rax
    call rt_check_eq
    # ai_health_20
    mov rdi, 20
    call ai_health
    mov rsi, 500
    lea rdx, [rip + t24_l96]
    mov rdi, rax
    call rt_check_eq
    # ai_health_22
    mov rdi, 22
    call ai_health
    mov rsi, 200
    lea rdx, [rip + t24_l97]
    mov rdi, rax
    call rt_check_eq
    # ai_health_50
    mov rdi, 50
    call ai_health
    mov rsi, 10
    lea rdx, [rip + t24_l98]
    mov rdi, rax
    call rt_check_eq
    # ai_armor_0
    mov rdi, 0
    call ai_armor
    mov rsi, 2
    lea rdx, [rip + t24_l99]
    mov rdi, rax
    call rt_check_eq
    # ai_armor_11
    mov rdi, 11
    call ai_armor
    mov rsi, 10
    lea rdx, [rip + t24_l100]
    mov rdi, rax
    call rt_check_eq
    # ai_armor_20
    mov rdi, 20
    call ai_armor
    mov rsi, 8
    lea rdx, [rip + t24_l101]
    mov rdi, rax
    call rt_check_eq
    # ai_dmg_0_0
    mov rdi, 0
    mov rsi, 0
    call ai_attack_damage
    mov rsi, 1
    lea rdx, [rip + t24_l102]
    mov rdi, rax
    call rt_check_eq
    # ai_dmg_0_2
    mov rdi, 0
    mov rsi, 2
    call ai_attack_damage
    mov rsi, 3
    lea rdx, [rip + t24_l103]
    mov rdi, rax
    call rt_check_eq
    # ai_dmg_0_3
    mov rdi, 0
    mov rsi, 3
    call ai_attack_damage
    mov rsi, 4
    lea rdx, [rip + t24_l104]
    mov rdi, rax
    call rt_check_eq
    # ai_dmg_20_1
    mov rdi, 20
    mov rsi, 1
    call ai_attack_damage
    mov rsi, 30
    lea rdx, [rip + t24_l105]
    mov rdi, rax
    call rt_check_eq
    # ai_dmg_11_3
    mov rdi, 11
    mov rsi, 3
    call ai_attack_damage
    mov rsi, 31
    lea rdx, [rip + t24_l106]
    mov rdi, rax
    call rt_check_eq
    # ai_dmg_6_3
    mov rdi, 6
    mov rsi, 3
    call ai_attack_damage
    mov rsi, 1
    lea rdx, [rip + t24_l107]
    mov rdi, rax
    call rt_check_eq
    # ai_speed_6
    mov rdi, 6
    call ai_move_speed_q1000
    mov rsi, 200
    lea rdx, [rip + t24_l108]
    mov rdi, rax
    call rt_check_eq
    # ai_speed_10
    mov rdi, 10
    call ai_move_speed_q1000
    mov rsi, 500
    lea rdx, [rip + t24_l109]
    mov rdi, rax
    call rt_check_eq
    # ai_speed_1
    mov rdi, 1
    call ai_move_speed_q1000
    mov rsi, 250
    lea rdx, [rip + t24_l110]
    mov rdi, rax
    call rt_check_eq
    # ai_kb_5
    mov rdi, 5
    call ai_knockback_resist_q1000
    mov rsi, 500
    lea rdx, [rip + t24_l111]
    mov rdi, rax
    call rt_check_eq
    # ai_kb_62
    mov rdi, 62
    call ai_knockback_resist_q1000
    mov rsi, 600
    lea rdx, [rip + t24_l112]
    mov rdi, rax
    call rt_check_eq
    # ai_kb_0
    mov rdi, 0
    call ai_knockback_resist_q1000
    mov rsi, 0
    lea rdx, [rip + t24_l113]
    mov rdi, rax
    call rt_check_eq
    # ai_xp_22
    mov rdi, 22
    call ai_xp_reward
    mov rsi, 12000
    lea rdx, [rip + t24_l114]
    mov rdi, rax
    call rt_check_eq
    # ai_xp_0
    mov rdi, 0
    call ai_xp_reward
    mov rsi, 5
    lea rdx, [rip + t24_l115]
    mov rdi, rax
    call rt_check_eq
    # ai_xp_6
    mov rdi, 6
    call ai_xp_reward
    mov rsi, 2
    lea rdx, [rip + t24_l116]
    mov rdi, rax
    call rt_check_eq
    # ai_xp_12
    mov rdi, 12
    call ai_xp_reward
    mov rsi, 10
    lea rdx, [rip + t24_l117]
    mov rdi, rax
    call rt_check_eq
    # ai_xp_40
    mov rdi, 40
    call ai_xp_reward
    mov rsi, 5
    lea rdx, [rip + t24_l118]
    mov rdi, rax
    call rt_check_eq
    # ai_xp_50
    mov rdi, 50
    call ai_xp_reward
    mov rsi, 3
    lea rdx, [rip + t24_l119]
    mov rdi, rax
    call rt_check_eq
    # ai_xp_99
    mov rdi, 99
    call ai_xp_reward
    mov rsi, 1
    lea rdx, [rip + t24_l120]
    mov rdi, rax
    call rt_check_eq
    # ai_cd_20
    mov rdi, 20
    call ai_attack_cooldown
    mov rsi, 40
    lea rdx, [rip + t24_l121]
    mov rdi, rax
    call rt_check_eq
    # ai_cd_0
    mov rdi, 0
    call ai_attack_cooldown
    mov rsi, 20
    lea rdx, [rip + t24_l122]
    mov rdi, rax
    call rt_check_eq
    # ai_dr_0
    mov rdi, 0
    mov rsi, 0
    call ai_detect_range
    mov rsi, 16
    lea rdx, [rip + t24_l123]
    mov rdi, rax
    call rt_check_eq
    # ai_dr_0_sneak
    mov rdi, 0
    mov rsi, 1
    call ai_detect_range
    mov rsi, 9
    lea rdx, [rip + t24_l124]
    mov rdi, rax
    call rt_check_eq
    # ai_dr_11
    mov rdi, 11
    mov rsi, 0
    call ai_detect_range
    mov rsi, 16
    lea rdx, [rip + t24_l125]
    mov rdi, rax
    call rt_check_eq
    # ai_dp_1
    mov rdi, 0
    mov rsi, 256
    mov rdx, 1
    mov rcx, 0
    mov r8, 0
    call ai_detect_player
    mov rsi, 1
    lea rdx, [rip + t24_l126]
    mov rdi, rax
    call rt_check_eq
    # ai_dp_257
    mov rdi, 0
    mov rsi, 257
    mov rdx, 1
    mov rcx, 0
    mov r8, 0
    call ai_detect_player
    mov rsi, 0
    lea rdx, [rip + t24_l127]
    mov rdi, rax
    call rt_check_eq
    # ai_dp_los0
    mov rdi, 0
    mov rsi, 256
    mov rdx, 0
    mov rcx, 0
    mov r8, 0
    call ai_detect_player
    mov rsi, 0
    lea rdx, [rip + t24_l128]
    mov rdi, rax
    call rt_check_eq
    # ai_dp_inv25
    mov rdi, 0
    mov rsi, 25
    mov rdx, 1
    mov rcx, 0
    mov r8, 1
    call ai_detect_player
    mov rsi, 1
    lea rdx, [rip + t24_l129]
    mov rdi, rax
    call rt_check_eq
    # ai_dp_inv26
    mov rdi, 0
    mov rsi, 26
    mov rdx, 1
    mov rcx, 0
    mov r8, 1
    call ai_detect_player
    mov rsi, 0
    lea rdx, [rip + t24_l130]
    mov rdi, rax
    call rt_check_eq
    # ai_dp_sneak81
    mov rdi, 0
    mov rsi, 81
    mov rdx, 1
    mov rcx, 1
    mov r8, 0
    call ai_detect_player
    mov rsi, 1
    lea rdx, [rip + t24_l131]
    mov rdi, rax
    call rt_check_eq
    # ai_dp_sneak82
    mov rdi, 0
    mov rsi, 82
    mov rdx, 1
    mov rcx, 1
    mov r8, 0
    call ai_detect_player
    mov rsi, 0
    lea rdx, [rip + t24_l132]
    mov rdi, rax
    call rt_check_eq
    # ai_des_boss
    mov rdi, 21
    mov rsi, 99999999
    mov rdx, 1
    mov rcx, 3
    call ai_should_despawn
    mov rsi, 0
    lea rdx, [rip + t24_l133]
    mov rdi, rax
    call rt_check_eq
    # ai_des_neutral
    mov rdi, 11
    mov rsi, 99999999
    mov rdx, 1
    mov rcx, 3
    call ai_should_despawn
    mov rsi, 0
    lea rdx, [rip + t24_l134]
    mov rdi, rax
    call rt_check_eq
    # ai_des_far
    mov rdi, 0
    mov rsi, 16385
    mov rdx, 0
    mov rcx, 1
    call ai_should_despawn
    mov rsi, 2
    lea rdx, [rip + t24_l135]
    mov rdi, rax
    call rt_check_eq
    # ai_des_day
    mov rdi, 0
    mov rsi, 300
    mov rdx, 1
    mov rcx, 1
    call ai_should_despawn
    mov rsi, 1
    lea rdx, [rip + t24_l136]
    mov rdi, rax
    call rt_check_eq
    # ai_des_near
    mov rdi, 0
    mov rsi, 1000
    mov rdx, 0
    mov rcx, 1
    call ai_should_despawn
    mov rsi, 0
    lea rdx, [rip + t24_l137]
    mov rdi, rax
    call rt_check_eq
    # ai_des_mult
    mov rdi, 0
    mov rsi, 2000
    mov rdx, 0
    mov rcx, 1
    call ai_should_despawn
    mov rsi, 1
    lea rdx, [rip + t24_l138]
    mov rdi, rax
    call rt_check_eq
    # ai_des_peace
    mov rdi, 0
    mov rsi, 100
    mov rdx, 0
    mov rcx, 0
    call ai_should_despawn
    mov rsi, 1
    lea rdx, [rip + t24_l139]
    mov rdi, rax
    call rt_check_eq
    # ai_pmin_0
    mov rdi, 0
    call ai_pack_min
    mov rsi, 2
    lea rdx, [rip + t24_l140]
    mov rdi, rax
    call rt_check_eq
    # ai_pmin_6
    mov rdi, 6
    call ai_pack_min
    mov rsi, 2
    lea rdx, [rip + t24_l141]
    mov rdi, rax
    call rt_check_eq
    # ai_pmin_40
    mov rdi, 40
    call ai_pack_min
    mov rsi, 1
    lea rdx, [rip + t24_l142]
    mov rdi, rax
    call rt_check_eq
    # ai_pmin_50
    mov rdi, 50
    call ai_pack_min
    mov rsi, 2
    lea rdx, [rip + t24_l143]
    mov rdi, rax
    call rt_check_eq
    # ai_pmin_99
    mov rdi, 99
    call ai_pack_min
    mov rsi, 1
    lea rdx, [rip + t24_l144]
    mov rdi, rax
    call rt_check_eq
    # ai_pmax_0
    mov rdi, 0
    call ai_pack_max
    mov rsi, 4
    lea rdx, [rip + t24_l145]
    mov rdi, rax
    call rt_check_eq
    # ai_pmax_6
    mov rdi, 6
    call ai_pack_max
    mov rsi, 4
    lea rdx, [rip + t24_l146]
    mov rdi, rax
    call rt_check_eq
    # ai_pmax_50
    mov rdi, 50
    call ai_pack_max
    mov rsi, 5
    lea rdx, [rip + t24_l147]
    mov rdi, rax
    call rt_check_eq
    # ai_pmax_40
    mov rdi, 40
    call ai_pack_max
    mov rsi, 3
    lea rdx, [rip + t24_l148]
    mov rdi, rax
    call rt_check_eq
    # ai_pmax_99
    mov rdi, 99
    call ai_pack_max
    mov rsi, 4
    lea rdx, [rip + t24_l149]
    mov rdi, rax
    call rt_check_eq
    # ai_tempt_9
    mov rdi, 9
    call ai_tempt_range
    mov rsi, 10
    lea rdx, [rip + t24_l150]
    mov rdi, rax
    call rt_check_eq
    # ai_tempt_65
    mov rdi, 65
    call ai_tempt_range
    mov rsi, 10
    lea rdx, [rip + t24_l151]
    mov rdi, rax
    call rt_check_eq
    # ai_tempt_10
    mov rdi, 10
    call ai_tempt_range
    mov rsi, 16
    lea rdx, [rip + t24_l152]
    mov rdi, rax
    call rt_check_eq
    # ai_tempt_0
    mov rdi, 0
    call ai_tempt_range
    mov rsi, 0
    lea rdx, [rip + t24_l153]
    mov rdi, rax
    call rt_check_eq
    # ai_bxp_6
    mov rdi, 6
    call ai_breed_xp
    mov rsi, 7
    lea rdx, [rip + t24_l154]
    mov rdi, rax
    call rt_check_eq
    # ai_bxp_10
    mov rdi, 10
    call ai_breed_xp
    mov rsi, 10
    lea rdx, [rip + t24_l155]
    mov rdi, rax
    call rt_check_eq
    # ai_bxp_9
    mov rdi, 9
    call ai_breed_xp
    mov rsi, 0
    lea rdx, [rip + t24_l156]
    mov rdi, rax
    call rt_check_eq
    # ai_scale_m24000
    mov rdi, -24000
    call ai_child_scale_q1000
    mov rsi, 1000
    lea rdx, [rip + t24_l157]
    mov rdi, rax
    call rt_check_eq
    # ai_scale_0
    mov rdi, 0
    call ai_child_scale_q1000
    mov rsi, 500
    lea rdx, [rip + t24_l158]
    mov rdi, rax
    call rt_check_eq
    # ai_scale_12000
    mov rdi, 12000
    call ai_child_scale_q1000
    mov rsi, 750
    lea rdx, [rip + t24_l159]
    mov rdi, rax
    call rt_check_eq
    # ai_scale_m12000
    mov rdi, -12000
    call ai_child_scale_q1000
    mov rsi, 750
    lea rdx, [rip + t24_l160]
    mov rdi, rax
    call rt_check_eq
    # ai_sun_0
    mov rdi, 0
    call ai_avoid_sun
    mov rsi, 1
    lea rdx, [rip + t24_l161]
    mov rdi, rax
    call rt_check_eq
    # ai_sun_6
    mov rdi, 6
    call ai_avoid_sun
    mov rsi, 0
    lea rdx, [rip + t24_l162]
    mov rdi, rax
    call rt_check_eq
    # ai_sun_30
    mov rdi, 30
    call ai_avoid_sun
    mov rsi, 0
    lea rdx, [rip + t24_l163]
    mov rdi, rax
    call rt_check_eq
    # ai_burn_20
    mov rdi, 0
    mov rsi, 1
    mov rdx, 0
    mov rcx, 0
    call ai_sun_burn_interval
    mov rsi, 20
    lea rdx, [rip + t24_l164]
    mov rdi, rax
    call rt_check_eq
    # ai_burn_day0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    call ai_sun_burn_interval
    mov rsi, 0
    lea rdx, [rip + t24_l165]
    mov rdi, rax
    call rt_check_eq
    # ai_burn_rain
    mov rdi, 0
    mov rsi, 1
    mov rdx, 1
    mov rcx, 0
    call ai_sun_burn_interval
    mov rsi, 0
    lea rdx, [rip + t24_l166]
    mov rdi, rax
    call rt_check_eq
    # ai_burn_helmet
    mov rdi, 0
    mov rsi, 1
    mov rdx, 0
    mov rcx, 1
    call ai_sun_burn_interval
    mov rsi, 0
    lea rdx, [rip + t24_l167]
    mov rdi, rax
    call rt_check_eq
    # ai_panic_6
    mov rdi, 6
    call ai_panic_speed_mult_q1000
    mov rsi, 2100
    lea rdx, [rip + t24_l168]
    mov rdi, rax
    call rt_check_eq
    # ai_panic_10
    mov rdi, 10
    call ai_panic_speed_mult_q1000
    mov rsi, 1600
    lea rdx, [rip + t24_l169]
    mov rdi, rax
    call rt_check_eq
    # ai_panic_0
    mov rdi, 0
    call ai_panic_speed_mult_q1000
    mov rsi, 1000
    lea rdx, [rip + t24_l170]
    mov rdi, rax
    call rt_check_eq
    # ai_fs_9
    mov rdi, 9
    call ai_follow_start_dist
    mov rsi, 10
    lea rdx, [rip + t24_l171]
    mov rdi, rax
    call rt_check_eq
    # ai_fs_10
    mov rdi, 10
    call ai_follow_start_dist
    mov rsi, 8
    lea rdx, [rip + t24_l172]
    mov rdi, rax
    call rt_check_eq
    # ai_fs_65
    mov rdi, 65
    call ai_follow_start_dist
    mov rsi, 10
    lea rdx, [rip + t24_l173]
    mov rdi, rax
    call rt_check_eq
    # ai_fs_0
    mov rdi, 0
    call ai_follow_start_dist
    mov rsi, 6
    lea rdx, [rip + t24_l174]
    mov rdi, rax
    call rt_check_eq
    # ai_fp_9
    mov rdi, 9
    call ai_follow_stop_dist
    mov rsi, 2
    lea rdx, [rip + t24_l175]
    mov rdi, rax
    call rt_check_eq
    # ai_fp_10
    mov rdi, 10
    call ai_follow_stop_dist
    mov rsi, 3
    lea rdx, [rip + t24_l176]
    mov rdi, rax
    call rt_check_eq
    # ai_fp_65
    mov rdi, 65
    call ai_follow_stop_dist
    mov rsi, 3
    lea rdx, [rip + t24_l177]
    mov rdi, rax
    call rt_check_eq
    # ai_fp_0
    mov rdi, 0
    call ai_follow_stop_dist
    mov rsi, 2
    lea rdx, [rip + t24_l178]
    mov rdi, rax
    call rt_check_eq
    # ai_sqrt_0
    mov rdi, 0
    call ai_int_sqrt
    mov rsi, 0
    lea rdx, [rip + t24_l179]
    mov rdi, rax
    call rt_check_eq
    # ai_sqrt_1
    mov rdi, 1
    call ai_int_sqrt
    mov rsi, 1
    lea rdx, [rip + t24_l180]
    mov rdi, rax
    call rt_check_eq
    # ai_sqrt_9
    mov rdi, 9
    call ai_int_sqrt
    mov rsi, 3
    lea rdx, [rip + t24_l181]
    mov rdi, rax
    call rt_check_eq
    # ai_sqrt_15
    mov rdi, 15
    call ai_int_sqrt
    mov rsi, 3
    lea rdx, [rip + t24_l182]
    mov rdi, rax
    call rt_check_eq
    # ai_sqrt_16
    mov rdi, 16
    call ai_int_sqrt
    mov rsi, 4
    lea rdx, [rip + t24_l183]
    mov rdi, rax
    call rt_check_eq
    # ai_sqrt_1m
    mov rdi, 1000000
    call ai_int_sqrt
    mov rsi, 1000
    lea rdx, [rip + t24_l184]
    mov rdi, rax
    call rt_check_eq
    # ai_sqrt_neg
    mov rdi, -4
    call ai_int_sqrt
    mov rsi, 0
    lea rdx, [rip + t24_l185]
    mov rdi, rax
    call rt_check_eq
    # ai_atan_00
    mov rdi, 0
    mov rsi, 0
    call ai_atan2_deg
    mov rsi, 0
    lea rdx, [rip + t24_l186]
    mov rdi, rax
    call rt_check_eq
    # ai_atan_10
    mov rdi, 1
    mov rsi, 0
    call ai_atan2_deg
    mov rsi, 0
    lea rdx, [rip + t24_l187]
    mov rdi, rax
    call rt_check_eq
    # ai_atan_01
    mov rdi, 0
    mov rsi, 1
    call ai_atan2_deg
    mov rsi, 90
    lea rdx, [rip + t24_l188]
    mov rdi, rax
    call rt_check_eq
    # ai_atan_0m1
    mov rdi, 0
    mov rsi, -1
    call ai_atan2_deg
    mov rsi, -90
    lea rdx, [rip + t24_l189]
    mov rdi, rax
    call rt_check_eq
    # ai_atan_11
    mov rdi, 1
    mov rsi, 1
    call ai_atan2_deg
    mov rsi, 45
    lea rdx, [rip + t24_l190]
    mov rdi, rax
    call rt_check_eq
    # ai_atan_m11
    mov rdi, -1
    mov rsi, 1
    call ai_atan2_deg
    mov rsi, 135
    lea rdx, [rip + t24_l191]
    mov rdi, rax
    call rt_check_eq
    # ai_atan_m1m1
    mov rdi, -1
    mov rsi, -1
    call ai_atan2_deg
    mov rsi, -135
    lea rdx, [rip + t24_l192]
    mov rdi, rax
    call rt_check_eq
    # ai_atan_1m1
    mov rdi, 1
    mov rsi, -1
    call ai_atan2_deg
    mov rsi, -45
    lea rdx, [rip + t24_l193]
    mov rdi, rax
    call rt_check_eq
    # ai_score_100
    mov rdi, 0
    mov rsi, 100
    mov rdx, 1
    mov rcx, 0
    call ai_target_score
    mov rsi, 30
    lea rdx, [rip + t24_l194]
    mov rdi, rax
    call rt_check_eq
    # ai_score_64
    mov rdi, 0
    mov rsi, 64
    mov rdx, 1
    mov rcx, 0
    call ai_target_score
    mov rsi, 40
    lea rdx, [rip + t24_l195]
    mov rdi, rax
    call rt_check_eq
    # ai_score_los0
    mov rdi, 0
    mov rsi, 64
    mov rdx, 0
    mov rcx, 0
    call ai_target_score
    mov rsi, 0
    lea rdx, [rip + t24_l196]
    mov rdi, rax
    call rt_check_eq
    # ai_score_neutral
    mov rdi, 11
    mov rsi, 100
    mov rdx, 1
    mov rcx, 5
    call ai_target_score
    mov rsi, 55
    lea rdx, [rip + t24_l197]
    mov rdi, rax
    call rt_check_eq
    # ai_score_neutral0
    mov rdi, 11
    mov rsi, 100
    mov rdx, 1
    mov rcx, 0
    call ai_target_score
    mov rsi, 25
    lea rdx, [rip + t24_l198]
    mov rdi, rax
    call rt_check_eq
    # ai_score_far
    mov rdi, 0
    mov rsi, 2000
    mov rdx, 1
    mov rcx, 0
    call ai_target_score
    mov rsi, 15
    lea rdx, [rip + t24_l199]
    mov rdi, rax
    call rt_check_eq
    # ai_wander_null
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, 2
    mov r8, 0
    call ai_wander_target
    mov rsi, 0
    lea rdx, [rip + t24_l200]
    mov rdi, rax
    call rt_check_eq
    # ai_panic_150
    mov rdi, 250
    mov rsi, 100
    call ai_panic_ticks
    mov rsi, 150
    lea rdx, [rip + t24_l201]
    mov rdi, rax
    call rt_check_eq
    # ai_panic_101
    mov rdi, -1
    mov rsi, 100
    call ai_panic_ticks
    mov rsi, 101
    lea rdx, [rip + t24_l202]
    mov rdi, rax
    call rt_check_eq
    # ai_panic_0
    mov rdi, 0
    mov rsi, 0
    call ai_panic_ticks
    mov rsi, 0
    lea rdx, [rip + t24_l203]
    mov rdi, rax
    call rt_check_eq
    # ai_leash_9
    mov rdi, 9
    call ai_leash_distance
    mov rsi, 10
    lea rdx, [rip + t24_l204]
    mov rdi, rax
    call rt_check_eq
    # ai_leash_10
    mov rdi, 10
    call ai_leash_distance
    mov rsi, 16
    lea rdx, [rip + t24_l205]
    mov rdi, rax
    call rt_check_eq
    # ai_leash_0
    mov rdi, 0
    call ai_leash_distance
    mov rsi, 16
    lea rdx, [rip + t24_l206]
    mov rdi, rax
    call rt_check_eq
    # ai_tame_330
    mov rdi, 9
    mov rsi, 1
    call ai_tame_chance_q1000
    mov rsi, 330
    lea rdx, [rip + t24_l207]
    mov rdi, rax
    call rt_check_eq
    # ai_tame_0
    mov rdi, 9
    mov rsi, 0
    call ai_tame_chance_q1000
    mov rsi, 0
    lea rdx, [rip + t24_l208]
    mov rdi, rax
    call rt_check_eq
    # ai_tame_500
    mov rdi, 62
    mov rsi, 1
    call ai_tame_chance_q1000
    mov rsi, 500
    lea rdx, [rip + t24_l209]
    mov rdi, rax
    call rt_check_eq
    # ai_tame_250
    mov rdi, 63
    mov rsi, 1
    call ai_tame_chance_q1000
    mov rsi, 250
    lea rdx, [rip + t24_l210]
    mov rdi, rax
    call rt_check_eq
    # ai_tame_x0
    mov rdi, 0
    mov rsi, 1
    call ai_tame_chance_q1000
    mov rsi, 0
    lea rdx, [rip + t24_l211]
    mov rdi, rax
    call rt_check_eq
    # ai_bcd_6
    mov rdi, 6
    call ai_breed_cooldown
    mov rsi, 6000
    lea rdx, [rip + t24_l212]
    mov rdi, rax
    call rt_check_eq
    # ai_bcd_9
    mov rdi, 9
    call ai_breed_cooldown
    mov rsi, 0
    lea rdx, [rip + t24_l213]
    mov rdi, rax
    call rt_check_eq
    # ai_reach_11
    mov rdi, 11
    call ai_attack_reach
    mov rsi, 3
    lea rdx, [rip + t24_l214]
    mov rdi, rax
    call rt_check_eq
    # ai_reach_13
    mov rdi, 13
    call ai_attack_reach
    mov rsi, 8
    lea rdx, [rip + t24_l215]
    mov rdi, rax
    call rt_check_eq
    # ai_reach_20
    mov rdi, 20
    call ai_attack_reach
    mov rsi, 3
    lea rdx, [rip + t24_l216]
    mov rdi, rax
    call rt_check_eq
    # ai_reach_0
    mov rdi, 0
    call ai_attack_reach
    mov rsi, 2
    lea rdx, [rip + t24_l217]
    mov rdi, rax
    call rt_check_eq
    # ai_kbout_same
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    mov r8, 1000
    mov r9, 0
    call ai_knockback_out
    mov rsi, 0
    lea rdx, [rip + t24_l218]
    mov rdi, rax
    call rt_check_eq
    # ai_eye_20
    mov rdi, 20
    call ai_eye_height_q1000
    mov rsi, 3100
    lea rdx, [rip + t24_l219]
    mov rdi, rax
    call rt_check_eq
    # ai_eye_22
    mov rdi, 22
    call ai_eye_height_q1000
    mov rsi, 6000
    lea rdx, [rip + t24_l220]
    mov rdi, rax
    call rt_check_eq
    # ai_eye_50
    mov rdi, 50
    call ai_eye_height_q1000
    mov rsi, 300
    lea rdx, [rip + t24_l221]
    mov rdi, rax
    call rt_check_eq
    # ai_width_13
    mov rdi, 13
    call ai_hitbox_width_q1000
    mov rsi, 4000
    lea rdx, [rip + t24_l222]
    mov rdi, rax
    call rt_check_eq
    # ai_width_22
    mov rdi, 22
    call ai_hitbox_width_q1000
    mov rsi, 16000
    lea rdx, [rip + t24_l223]
    mov rdi, rax
    call rt_check_eq
    # ai_height_22
    mov rdi, 22
    call ai_hitbox_height_q1000
    mov rsi, 8000
    lea rdx, [rip + t24_l224]
    mov rdi, rax
    call rt_check_eq
    # ai_height_20
    mov rdi, 20
    call ai_hitbox_height_q1000
    mov rsi, 2900
    lea rdx, [rip + t24_l225]
    mov rdi, rax
    call rt_check_eq
    # tr_abs
    mov rdi, -5
    call tr_abs
    mov rsi, 5
    lea rdx, [rip + t24_l226]
    mov rdi, rax
    call rt_check_eq
    # tr_lerp
    mov rdi, 0
    mov rsi, 100
    mov rdx, 1
    mov rcx, 4
    call tr_lerp
    mov rsi, 25
    lea rdx, [rip + t24_l227]
    mov rdi, rax
    call rt_check_eq
    # tr_smooth_0
    mov rdi, 0
    call tr_smooth
    mov rsi, 0
    lea rdx, [rip + t24_l228]
    mov rdi, rax
    call rt_check_eq
    # tr_smooth_1000
    mov rdi, 1000
    call tr_smooth
    mov rsi, 1000
    lea rdx, [rip + t24_l229]
    mov rdi, rax
    call rt_check_eq
    # tr_smooth_500
    mov rdi, 500
    call tr_smooth
    mov rsi, 500
    lea rdx, [rip + t24_l230]
    mov rdi, rax
    call rt_check_eq
    # tr_hash2_a
    mov rdi, 12345
    mov rsi, 0
    mov rdx, 0
    call tr_hash2
    mov rsi, 15727716263813
    lea rdx, [rip + t24_l231]
    mov rdi, rax
    call rt_check_eq
    # tr_hash2_b
    mov rdi, 12345
    mov rsi, 10
    mov rdx, 20
    call tr_hash2
    mov rsi, 2157029112093230833
    lea rdx, [rip + t24_l232]
    mov rdi, rax
    call rt_check_eq
    # tr_noise2_00
    mov rdi, 12345
    mov rsi, 0
    mov rdx, 0
    mov rcx, 64
    call tr_val_noise2
    mov rsi, 646
    lea rdx, [rip + t24_l233]
    mov rdi, rax
    call rt_check_eq
    # tr_spline_null
    mov rdi, 0
    mov rsi, 3
    mov rdx, 500
    call tr_spline
    mov rsi, 0
    lea rdx, [rip + t24_l234]
    mov rdi, rax
    call rt_check_eq
    # tr_base_m6000
    mov rdi, -6000
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    call tr_base_height
    mov rsi, 20
    lea rdx, [rip + t24_l235]
    mov rdi, rax
    call rt_check_eq
    # tr_base_m3000
    mov rdi, -3000
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    call tr_base_height
    mov rsi, 27
    lea rdx, [rip + t24_l236]
    mov rdi, rax
    call rt_check_eq
    # tr_base_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    call tr_base_height
    mov rsi, 64
    lea rdx, [rip + t24_l237]
    mov rdi, rax
    call rt_check_eq
    # tr_base_3000
    mov rdi, 3000
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    call tr_base_height
    mov rsi, 164
    lea rdx, [rip + t24_l238]
    mov rdi, rax
    call rt_check_eq
    # tr_base_4500
    mov rdi, 4500
    mov rsi, 0
    mov rdx, 1000
    mov rcx, 0
    call tr_base_height
    mov rsi, 300
    lea rdx, [rip + t24_l239]
    mov rdi, rax
    call rt_check_eq
    # tr_depth
    mov rdi, 100
    mov rsi, 80
    mov rdx, 63
    call tr_depth
    mov rsi, 83
    lea rdx, [rip + t24_l240]
    mov rdi, rax
    call rt_check_eq
    # tr_ocean_a
    mov rdi, -3000
    mov rsi, 100
    mov rdx, 63
    call tr_is_ocean
    mov rsi, 1
    lea rdx, [rip + t24_l241]
    mov rdi, rax
    call rt_check_eq
    # tr_ocean_b
    mov rdi, 0
    mov rsi, 50
    mov rdx, 63
    call tr_is_ocean
    mov rsi, 1
    lea rdx, [rip + t24_l242]
    mov rdi, rax
    call rt_check_eq
    # tr_ocean_c
    mov rdi, 0
    mov rsi, 64
    mov rdx, 63
    call tr_is_ocean
    mov rsi, 0
    lea rdx, [rip + t24_l243]
    mov rdi, rax
    call rt_check_eq
    # tr_beach_a
    mov rdi, 0
    mov rsi, 60
    mov rdx, 63
    call tr_is_beach
    mov rsi, 1
    lea rdx, [rip + t24_l244]
    mov rdi, rax
    call rt_check_eq
    # tr_beach_b
    mov rdi, 0
    mov rsi, 55
    mov rdx, 63
    call tr_is_beach
    mov rsi, 0
    lea rdx, [rip + t24_l245]
    mov rdi, rax
    call rt_check_eq
    # tr_mount_a
    mov rdi, 140
    mov rsi, 63
    call tr_is_mountain
    mov rsi, 1
    lea rdx, [rip + t24_l246]
    mov rdi, rax
    call rt_check_eq
    # tr_mount_b
    mov rdi, 64
    mov rsi, 63
    call tr_is_mountain
    mov rsi, 0
    lea rdx, [rip + t24_l247]
    mov rdi, rax
    call rt_check_eq
    # tr_surf_grass
    mov rdi, 4
    mov rsi, 70
    mov rdx, 70
    mov rcx, 63
    mov r8, 0
    call tr_surface_block
    mov rsi, 6
    lea rdx, [rip + t24_l248]
    mov rdi, rax
    call rt_check_eq
    # tr_surf_dirt
    mov rdi, 4
    mov rsi, 69
    mov rdx, 70
    mov rcx, 63
    mov r8, 0
    call tr_surface_block
    mov rsi, 1
    lea rdx, [rip + t24_l249]
    mov rdi, rax
    call rt_check_eq
    # tr_surf_stone
    mov rdi, 4
    mov rsi, 60
    mov rdx, 70
    mov rcx, 63
    mov r8, 0
    call tr_surface_block
    mov rsi, 2
    lea rdx, [rip + t24_l250]
    mov rdi, rax
    call rt_check_eq
    # tr_surf_air
    mov rdi, 4
    mov rsi, 75
    mov rdx, 70
    mov rcx, 63
    mov r8, 0
    call tr_surface_block
    mov rsi, 0
    lea rdx, [rip + t24_l251]
    mov rdi, rax
    call rt_check_eq
    # tr_surf_neg
    mov rdi, 4
    mov rsi, -1
    mov rdx, 70
    mov rcx, 63
    mov r8, 0
    call tr_surface_block
    mov rsi, 96
    lea rdx, [rip + t24_l252]
    mov rdi, rax
    call rt_check_eq
    # tr_surf_mesa
    mov rdi, 10
    mov rsi, 70
    mov rdx, 70
    mov rcx, 63
    mov r8, 0
    call tr_surface_block
    mov rsi, 94
    lea rdx, [rip + t24_l253]
    mov rdi, rax
    call rt_check_eq
    # tr_surf_snow
    mov rdi, 5
    mov rsi, 70
    mov rdx, 70
    mov rcx, 63
    mov r8, 0
    call tr_surface_block
    mov rsi, 97
    lea rdx, [rip + t24_l254]
    mov rdi, rax
    call rt_check_eq
    # tr_surf_snowy
    mov rdi, 4
    mov rsi, 70
    mov rdx, 70
    mov rcx, 63
    mov r8, 1
    call tr_surface_block
    mov rsi, 97
    lea rdx, [rip + t24_l255]
    mov rdi, rax
    call rt_check_eq
    # tr_rock_m1
    mov rdi, -1
    mov rsi, 63
    call tr_rock_layer
    mov rsi, 96
    lea rdx, [rip + t24_l256]
    mov rdi, rax
    call rt_check_eq
    # tr_rock_10
    mov rdi, 10
    mov rsi, 63
    call tr_rock_layer
    mov rsi, 94
    lea rdx, [rip + t24_l257]
    mov rdi, rax
    call rt_check_eq
    # tr_rock_60
    mov rdi, 60
    mov rsi, 63
    call tr_rock_layer
    mov rsi, 2
    lea rdx, [rip + t24_l258]
    mov rdi, rax
    call rt_check_eq
    # tr_rock_62
    mov rdi, 62
    mov rsi, 63
    call tr_rock_layer
    mov rsi, 2
    lea rdx, [rip + t24_l259]
    mov rdi, rax
    call rt_check_eq
    # tr_omin_0
    mov rdi, 0
    call tr_ore_min_y
    mov rsi, -64
    lea rdx, [rip + t24_l260]
    mov rdi, rax
    call rt_check_eq
    # tr_omin_3
    mov rdi, 3
    call tr_ore_min_y
    mov rsi, -16
    lea rdx, [rip + t24_l261]
    mov rdi, rax
    call rt_check_eq
    # tr_omin_9
    mov rdi, 9
    call tr_ore_min_y
    mov rsi, 0
    lea rdx, [rip + t24_l262]
    mov rdi, rax
    call rt_check_eq
    # tr_omax_0
    mov rdi, 0
    call tr_ore_max_y
    mov rsi, 72
    lea rdx, [rip + t24_l263]
    mov rdi, rax
    call rt_check_eq
    # tr_omax_3
    mov rdi, 3
    call tr_ore_max_y
    mov rsi, 480
    lea rdx, [rip + t24_l264]
    mov rdi, rax
    call rt_check_eq
    # tr_omax_9
    mov rdi, 9
    call tr_ore_max_y
    mov rsi, 0
    lea rdx, [rip + t24_l265]
    mov rdi, rax
    call rt_check_eq
    # tr_vein_0
    mov rdi, 0
    call tr_ore_vein_size
    mov rsi, 9
    lea rdx, [rip + t24_l266]
    mov rdi, rax
    call rt_check_eq
    # tr_vein_3
    mov rdi, 3
    call tr_ore_vein_size
    mov rsi, 4
    lea rdx, [rip + t24_l267]
    mov rdi, rax
    call rt_check_eq
    # tr_vein_6
    mov rdi, 6
    call tr_ore_vein_size
    mov rsi, 12
    lea rdx, [rip + t24_l268]
    mov rdi, rax
    call rt_check_eq
    # tr_vein_9
    mov rdi, 9
    call tr_ore_vein_size
    mov rsi, 1
    lea rdx, [rip + t24_l269]
    mov rdi, rax
    call rt_check_eq
    # tr_tries_0
    mov rdi, 0
    call tr_ore_tries
    mov rsi, 20
    lea rdx, [rip + t24_l270]
    mov rdi, rax
    call rt_check_eq
    # tr_tries_3
    mov rdi, 3
    call tr_ore_tries
    mov rsi, 2
    lea rdx, [rip + t24_l271]
    mov rdi, rax
    call rt_check_eq
    # tr_tries_6
    mov rdi, 6
    call tr_ore_tries
    mov rsi, 20
    lea rdx, [rip + t24_l272]
    mov rdi, rax
    call rt_check_eq
    # tr_tries_9
    mov rdi, 9
    call tr_ore_tries
    mov rsi, 1
    lea rdx, [rip + t24_l273]
    mov rdi, rax
    call rt_check_eq
    # tr_disc_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 63
    call tr_ore_discard_chance
    mov rsi, 0
    lea rdx, [rip + t24_l274]
    mov rdi, rax
    call rt_check_eq
    # tr_disc_73
    mov rdi, 0
    mov rsi, 73
    mov rdx, 63
    call tr_ore_discard_chance
    mov rsi, 1000
    lea rdx, [rip + t24_l275]
    mov rdi, rax
    call rt_check_eq
    # tr_disc_1_16
    mov rdi, 1
    mov rsi, 16
    mov rdx, 63
    call tr_ore_discard_chance
    mov rsi, 500
    lea rdx, [rip + t24_l276]
    mov rdi, rax
    call rt_check_eq
    # tr_disc_1_32
    mov rdi, 1
    mov rsi, 32
    mov rdx, 63
    call tr_ore_discard_chance
    mov rsi, 1000
    lea rdx, [rip + t24_l277]
    mov rdi, rax
    call rt_check_eq
    # tr_disc_2_100
    mov rdi, 2
    mov rsi, 100
    mov rdx, 63
    call tr_ore_discard_chance
    mov rsi, 0
    lea rdx, [rip + t24_l278]
    mov rdi, rax
    call rt_check_eq
    # tr_disc_2_113
    mov rdi, 2
    mov rsi, 113
    mov rdx, 63
    call tr_ore_discard_chance
    mov rsi, 1000
    lea rdx, [rip + t24_l279]
    mov rdi, rax
    call rt_check_eq
    # tr_valid_0_m64
    mov rdi, 0
    mov rsi, -64
    call tr_ore_valid_y
    mov rsi, 1
    lea rdx, [rip + t24_l280]
    mov rdi, rax
    call rt_check_eq
    # tr_valid_0_m65
    mov rdi, 0
    mov rsi, -65
    call tr_ore_valid_y
    mov rsi, 0
    lea rdx, [rip + t24_l281]
    mov rdi, rax
    call rt_check_eq
    # tr_valid_0_72
    mov rdi, 0
    mov rsi, 72
    call tr_ore_valid_y
    mov rsi, 1
    lea rdx, [rip + t24_l282]
    mov rdi, rax
    call rt_check_eq
    # tr_valid_0_73
    mov rdi, 0
    mov rsi, 73
    call tr_ore_valid_y
    mov rsi, 0
    lea rdx, [rip + t24_l283]
    mov rdi, rax
    call rt_check_eq
    # tr_valid_3_480
    mov rdi, 3
    mov rsi, 480
    call tr_ore_valid_y
    mov rsi, 1
    lea rdx, [rip + t24_l284]
    mov rdi, rax
    call rt_check_eq
    # tr_valid_3_481
    mov rdi, 3
    mov rsi, 481
    call tr_ore_valid_y
    mov rsi, 0
    lea rdx, [rip + t24_l285]
    mov rdi, rax
    call rt_check_eq
    # tr_cave_351
    mov rdi, 351
    mov rsi, 0
    mov rdx, -54
    call tr_is_cave
    mov rsi, 1
    lea rdx, [rip + t24_l286]
    mov rdi, rax
    call rt_check_eq
    # tr_cave_350
    mov rdi, 350
    mov rsi, 0
    mov rdx, -54
    call tr_is_cave
    mov rsi, 0
    lea rdx, [rip + t24_l287]
    mov rdi, rax
    call rt_check_eq
    # tr_cave_lava
    mov rdi, 500
    mov rsi, -54
    mov rdx, -54
    call tr_is_cave
    mov rsi, 0
    lea rdx, [rip + t24_l288]
    mov rdi, rax
    call rt_check_eq
    # tr_dirt_1
    mov rdi, 1
    call tr_dirt_depth
    mov rsi, 1
    lea rdx, [rip + t24_l289]
    mov rdi, rax
    call rt_check_eq
    # tr_dirt_5
    mov rdi, 5
    call tr_dirt_depth
    mov rsi, 0
    lea rdx, [rip + t24_l290]
    mov rdi, rax
    call rt_check_eq
    # tr_dirt_4
    mov rdi, 4
    call tr_dirt_depth
    mov rsi, 3
    lea rdx, [rip + t24_l291]
    mov rdi, rax
    call rt_check_eq
    # tr_tree_5
    mov rdi, 5
    call tr_tree_density
    mov rsi, 10
    lea rdx, [rip + t24_l292]
    mov rdi, rax
    call rt_check_eq
    # tr_tree_4
    mov rdi, 4
    call tr_tree_density
    mov rsi, 6
    lea rdx, [rip + t24_l293]
    mov rdi, rax
    call rt_check_eq
    # tr_tree_1
    mov rdi, 1
    call tr_tree_density
    mov rsi, 0
    lea rdx, [rip + t24_l294]
    mov rdi, rax
    call rt_check_eq
    # tr_tree_0
    mov rdi, 0
    call tr_tree_density
    mov rsi, 2
    lea rdx, [rip + t24_l295]
    mov rdi, rax
    call rt_check_eq
    # tr_snow_120
    mov rdi, 120
    mov rsi, 1000
    mov rdx, 63
    call tr_can_snow
    mov rsi, 1
    lea rdx, [rip + t24_l296]
    mov rdi, rax
    call rt_check_eq
    # tr_snow_64
    mov rdi, 64
    mov rsi, 100
    mov rdx, 63
    call tr_can_snow
    mov rsi, 1
    lea rdx, [rip + t24_l297]
    mov rdi, rax
    call rt_check_eq
    # tr_snow_hot
    mov rdi, 64
    mov rsi, 1000
    mov rdx, 63
    call tr_can_snow
    mov rsi, 0
    lea rdx, [rip + t24_l298]
    mov rdi, rax
    call rt_check_eq
    # tr_snow_mid
    mov rdi, 120
    mov rsi, 300
    mov rdx, 63
    call tr_can_snow
    mov rsi, 1
    lea rdx, [rip + t24_l299]
    mov rdi, rax
    call rt_check_eq
    # tr_pen_0
    mov rdi, 0
    call tr_slope_penalty
    mov rsi, 0
    lea rdx, [rip + t24_l300]
    mov rdi, rax
    call rt_check_eq
    # tr_pen_1
    mov rdi, 1
    call tr_slope_penalty
    mov rsi, 0
    lea rdx, [rip + t24_l301]
    mov rdi, rax
    call rt_check_eq
    # tr_pen_2
    mov rdi, 2
    call tr_slope_penalty
    mov rsi, 100
    lea rdx, [rip + t24_l302]
    mov rdi, rax
    call rt_check_eq
    # tr_pen_4
    mov rdi, 4
    call tr_slope_penalty
    mov rsi, 300
    lea rdx, [rip + t24_l303]
    mov rdi, rax
    call rt_check_eq
    # tr_pen_7
    mov rdi, 7
    call tr_slope_penalty
    mov rsi, 600
    lea rdx, [rip + t24_l304]
    mov rdi, rax
    call rt_check_eq
    # rs_clamp_hi
    mov rdi, 5
    mov rsi, 0
    mov rdx, 3
    call rs_clamp
    mov rsi, 3
    lea rdx, [rip + t24_l305]
    mov rdi, rax
    call rt_check_eq
    # rs_clamp_lo
    mov rdi, -1
    mov rsi, 0
    mov rdx, 3
    call rs_clamp
    mov rsi, 0
    lea rdx, [rip + t24_l306]
    mov rdi, rax
    call rt_check_eq
    # rs_clamp_mid
    mov rdi, 2
    mov rsi, 0
    mov rdx, 3
    call rs_clamp
    mov rsi, 2
    lea rdx, [rip + t24_l307]
    mov rdi, rax
    call rt_check_eq
    # rs_rd_0
    mov rdi, 0
    call rs_repeater_delay
    mov rsi, 1
    lea rdx, [rip + t24_l308]
    mov rdi, rax
    call rt_check_eq
    # rs_rd_2
    mov rdi, 2
    call rs_repeater_delay
    mov rsi, 2
    lea rdx, [rip + t24_l309]
    mov rdi, rax
    call rt_check_eq
    # rs_rd_9
    mov rdi, 9
    call rs_repeater_delay
    mov rsi, 4
    lea rdx, [rip + t24_l310]
    mov rdi, rax
    call rt_check_eq
    # rs_rt_1
    mov rdi, 2
    mov rsi, 1
    call rs_repeater_tick
    mov rsi, 3
    lea rdx, [rip + t24_l311]
    mov rdi, rax
    call rt_check_eq
    # rs_rt_4
    mov rdi, 2
    mov rsi, 4
    call rs_repeater_tick
    mov rsi, 0
    lea rdx, [rip + t24_l312]
    mov rdi, rax
    call rt_check_eq
    # rs_rt_5
    mov rdi, 2
    mov rsi, 5
    call rs_repeater_tick
    mov rsi, 0
    lea rdx, [rip + t24_l313]
    mov rdi, rax
    call rt_check_eq
    # rs_rt_0
    mov rdi, 2
    mov rsi, 0
    call rs_repeater_tick
    mov rsi, 4
    lea rdx, [rip + t24_l314]
    mov rdi, rax
    call rt_check_eq
    # rs_cmp_10
    mov rdi, 0
    mov rsi, 10
    mov rdx, 8
    mov rcx, 0
    call rs_comparator_output
    mov rsi, 10
    lea rdx, [rip + t24_l315]
    mov rdi, rax
    call rt_check_eq
    # rs_cmp_0
    mov rdi, 0
    mov rsi, 8
    mov rdx, 10
    mov rcx, 0
    call rs_comparator_output
    mov rsi, 0
    lea rdx, [rip + t24_l316]
    mov rdi, rax
    call rt_check_eq
    # rs_cmp_5
    mov rdi, 0
    mov rsi, 10
    mov rdx, 8
    mov rcx, 5
    call rs_comparator_output
    mov rsi, 5
    lea rdx, [rip + t24_l317]
    mov rdi, rax
    call rt_check_eq
    # rs_cmp_15
    mov rdi, 0
    mov rsi, 10
    mov rdx, 8
    mov rcx, 15
    call rs_comparator_output
    mov rsi, 10
    lea rdx, [rip + t24_l318]
    mov rdi, rax
    call rt_check_eq
    # rs_cmp_sub7
    mov rdi, 1
    mov rsi, 10
    mov rdx, 3
    mov rcx, 0
    call rs_comparator_output
    mov rsi, 7
    lea rdx, [rip + t24_l319]
    mov rdi, rax
    call rt_check_eq
    # rs_cmp_sub0
    mov rdi, 1
    mov rsi, 3
    mov rdx, 10
    mov rcx, 0
    call rs_comparator_output
    mov rsi, 0
    lea rdx, [rip + t24_l320]
    mov rdi, rax
    call rt_check_eq
    # rs_torch_1
    mov rdi, 0
    mov rsi, 0
    call rs_torch_lit
    mov rsi, 1
    lea rdx, [rip + t24_l321]
    mov rdi, rax
    call rt_check_eq
    # rs_torch_0a
    mov rdi, 1
    mov rsi, 0
    call rs_torch_lit
    mov rsi, 0
    lea rdx, [rip + t24_l322]
    mov rdi, rax
    call rt_check_eq
    # rs_torch_0b
    mov rdi, 0
    mov rsi, 1
    call rs_torch_lit
    mov rsi, 0
    lea rdx, [rip + t24_l323]
    mov rdi, rax
    call rt_check_eq
    # rs_lamp_10
    mov rdi, 1
    mov rsi, 0
    call rs_lamp_delay
    mov rsi, 1
    lea rdx, [rip + t24_l324]
    mov rdi, rax
    call rt_check_eq
    # rs_lamp_11
    mov rdi, 1
    mov rsi, 1
    call rs_lamp_delay
    mov rsi, 0
    lea rdx, [rip + t24_l325]
    mov rdi, rax
    call rt_check_eq
    # rs_lamp_01
    mov rdi, 0
    mov rsi, 1
    call rs_lamp_delay
    mov rsi, 2
    lea rdx, [rip + t24_l326]
    mov rdi, rax
    call rt_check_eq
    # rs_lamp_00
    mov rdi, 0
    mov rsi, 0
    call rs_lamp_delay
    mov rsi, 1
    lea rdx, [rip + t24_l327]
    mov rdi, rax
    call rt_check_eq
    # rs_pist_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call rs_piston_speed
    mov rsi, 1000
    lea rdx, [rip + t24_l328]
    mov rdi, rax
    call rt_check_eq
    # rs_pist_1
    mov rdi, 1
    mov rsi, 0
    mov rdx, 0
    call rs_piston_speed
    mov rsi, 800
    lea rdx, [rip + t24_l329]
    mov rdi, rax
    call rt_check_eq
    # rs_pist_2
    mov rdi, 0
    mov rsi, 0
    mov rdx, 1
    call rs_piston_speed
    mov rsi, 900
    lea rdx, [rip + t24_l330]
    mov rdi, rax
    call rt_check_eq
    # rs_pist_3
    mov rdi, 1
    mov rsi, 1
    mov rdx, 1
    call rs_piston_speed
    mov rsi, 684
    lea rdx, [rip + t24_l331]
    mov rdi, rax
    call rt_check_eq
    # rs_trip_3
    mov rdi, 3
    mov rsi, 0
    call rs_tripwire_signal
    mov rsi, 3
    lea rdx, [rip + t24_l332]
    mov rdi, rax
    call rt_check_eq
    # rs_trip_hang
    mov rdi, 0
    mov rsi, 1
    call rs_tripwire_signal
    mov rsi, 1
    lea rdx, [rip + t24_l333]
    mov rdi, rax
    call rt_check_eq
    # rs_trip_15
    mov rdi, 20
    mov rsi, 0
    call rs_tripwire_signal
    mov rsi, 15
    lea rdx, [rip + t24_l334]
    mov rdi, rax
    call rt_check_eq
    # rs_trip_0
    mov rdi, -1
    mov rsi, 0
    call rs_tripwire_signal
    mov rsi, 0
    lea rdx, [rip + t24_l335]
    mov rdi, rax
    call rt_check_eq
    # rs_day_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    call rs_daylight_signal
    mov rsi, 15
    lea rdx, [rip + t24_l336]
    mov rdi, rax
    call rt_check_eq
    # rs_day_6000
    mov rdi, 6000
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    call rs_daylight_signal
    mov rsi, 11
    lea rdx, [rip + t24_l337]
    mov rdi, rax
    call rt_check_eq
    # rs_day_9000
    mov rdi, 9000
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    call rs_daylight_signal
    mov rsi, 6
    lea rdx, [rip + t24_l338]
    mov rdi, rax
    call rt_check_eq
    # rs_day_12000
    mov rdi, 12000
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    call rs_daylight_signal
    mov rsi, 0
    lea rdx, [rip + t24_l339]
    mov rdi, rax
    call rt_check_eq
    # rs_day_m1
    mov rdi, -1
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    call rs_daylight_signal
    mov rsi, 0
    lea rdx, [rip + t24_l340]
    mov rdi, rax
    call rt_check_eq
    # rs_day_rain
    mov rdi, 0
    mov rsi, 1
    mov rdx, 0
    mov rcx, 0
    call rs_daylight_signal
    mov rsi, 12
    lea rdx, [rip + t24_l341]
    mov rdi, rax
    call rt_check_eq
    # rs_day_thunder
    mov rdi, 0
    mov rsi, 1
    mov rdx, 1
    mov rcx, 0
    call rs_daylight_signal
    mov rsi, 8
    lea rdx, [rip + t24_l342]
    mov rdi, rax
    call rt_check_eq
    # rs_day_inv
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, 1
    call rs_daylight_signal
    mov rsi, 0
    lea rdx, [rip + t24_l343]
    mov rdi, rax
    call rt_check_eq
    # rs_tgt_0
    mov rdi, 0
    mov rsi, 0
    call rs_target_signal
    mov rsi, 0
    lea rdx, [rip + t24_l344]
    mov rdi, rax
    call rt_check_eq
    # rs_tgt_15
    mov rdi, 5
    mov rsi, 4
    call rs_target_signal
    mov rsi, 15
    lea rdx, [rip + t24_l345]
    mov rdi, rax
    call rt_check_eq
    # rs_tgt_14
    mov rdi, 15
    mov rsi, 1
    call rs_target_signal
    mov rsi, 15
    lea rdx, [rip + t24_l346]
    mov rdi, rax
    call rt_check_eq
    # rs_tgt_14b
    mov rdi, 15
    mov rsi, 0
    call rs_target_signal
    mov rsi, 14
    lea rdx, [rip + t24_l347]
    mov rdi, rax
    call rt_check_eq
    # rs_tgt_hit
    mov rdi, 0
    mov rsi, 4
    call rs_target_signal
    mov rsi, 15
    lea rdx, [rip + t24_l348]
    mov rdi, rax
    call rt_check_eq
    # rs_sc_5
    mov rdi, 5
    mov rsi, 0
    call rs_sculk_signal
    mov rsi, 5
    lea rdx, [rip + t24_l349]
    mov rdi, rax
    call rt_check_eq
    # rs_sc_0
    mov rdi, 0
    mov rsi, 0
    call rs_sculk_signal
    mov rsi, 0
    lea rdx, [rip + t24_l350]
    mov rdi, rax
    call rt_check_eq
    # rs_sc_cd
    mov rdi, 5
    mov rsi, 1
    call rs_sculk_signal
    mov rsi, 0
    lea rdx, [rip + t24_l351]
    mov rdi, rax
    call rt_check_eq
    # rs_sc_16
    mov rdi, 16
    mov rsi, 0
    call rs_sculk_signal
    mov rsi, 0
    lea rdx, [rip + t24_l352]
    mov rdi, rax
    call rt_check_eq
    # rs_wn_5
    mov rdi, 5
    mov rsi, 10
    call rs_wire_next
    mov rsi, 5
    lea rdx, [rip + t24_l353]
    mov rdi, rax
    call rt_check_eq
    # rs_wn_4
    mov rdi, 12
    mov rsi, 5
    call rs_wire_next
    mov rsi, 4
    lea rdx, [rip + t24_l354]
    mov rdi, rax
    call rt_check_eq
    # rs_wn_0
    mov rdi, 0
    mov rsi, 0
    call rs_wire_next
    mov rsi, 0
    lea rdx, [rip + t24_l355]
    mov rdi, rax
    call rt_check_eq
    # rs_wn_1
    mov rdi, 5
    mov rsi, 1
    call rs_wire_next
    mov rsi, 0
    lea rdx, [rip + t24_l356]
    mov rdi, rax
    call rt_check_eq
    # rs_wd_0
    mov rdi, 0
    call rs_wire_decay
    mov rsi, 0
    lea rdx, [rip + t24_l357]
    mov rdi, rax
    call rt_check_eq
    # rs_wd_4
    mov rdi, 5
    call rs_wire_decay
    mov rsi, 4
    lea rdx, [rip + t24_l358]
    mov rdi, rax
    call rt_check_eq
    # rs_qc_0
    mov rdi, 0
    mov rsi, 2
    call rs_quasi_connected
    mov rsi, 1
    lea rdx, [rip + t24_l359]
    mov rdi, rax
    call rt_check_eq
    # rs_qc_2
    mov rdi, 2
    mov rsi, 2
    call rs_quasi_connected
    mov rsi, 1
    lea rdx, [rip + t24_l360]
    mov rdi, rax
    call rt_check_eq
    # rs_qc_3
    mov rdi, 3
    mov rsi, 2
    call rs_quasi_connected
    mov rsi, 0
    lea rdx, [rip + t24_l361]
    mov rdi, rax
    call rt_check_eq
    # rs_col_0
    mov rdi, 0
    call rs_signal_color
    mov rsi, 4849664
    lea rdx, [rip + t24_l362]
    mov rdi, rax
    call rt_check_eq
    # rs_col_3
    mov rdi, 3
    call rs_signal_color
    mov rsi, 7012352
    lea rdx, [rip + t24_l363]
    mov rdi, rax
    call rt_check_eq
    # rs_col_4
    mov rdi, 4
    call rs_signal_color
    mov rsi, 9371648
    lea rdx, [rip + t24_l364]
    mov rdi, rax
    call rt_check_eq
    # rs_col_8
    mov rdi, 8
    call rs_signal_color
    mov rsi, 12058624
    lea rdx, [rip + t24_l365]
    mov rdi, rax
    call rt_check_eq
    # rs_col_12
    mov rdi, 12
    call rs_signal_color
    mov rsi, 14680064
    lea rdx, [rip + t24_l366]
    mov rdi, rax
    call rt_check_eq
    # rs_col_15
    mov rdi, 15
    call rs_signal_color
    mov rsi, 16711680
    lea rdx, [rip + t24_l367]
    mov rdi, rax
    call rt_check_eq
    # rs_order
    mov rdi, 2
    mov rsi, 10
    call rs_update_order
    mov rsi, 2010
    lea rdx, [rip + t24_l368]
    mov rdi, rax
    call rt_check_eq
    # rs_order_neg
    mov rdi, -5
    mov rsi, 3
    call rs_update_order
    mov rsi, 0
    lea rdx, [rip + t24_l369]
    mov rdi, rax
    call rt_check_eq
    # rs_tick_1
    mov rdi, 5
    mov rsi, 5
    call rs_should_tick
    mov rsi, 1
    lea rdx, [rip + t24_l370]
    mov rdi, rax
    call rt_check_eq
    # rs_tick_0
    mov rdi, 6
    mov rsi, 5
    call rs_should_tick
    mov rsi, 0
    lea rdx, [rip + t24_l371]
    mov rdi, rax
    call rt_check_eq
    # rs_src_0
    mov rdi, 0
    call rs_is_power_source
    mov rsi, 1
    lea rdx, [rip + t24_l372]
    mov rdi, rax
    call rt_check_eq
    # rs_src_1
    mov rdi, 1
    call rs_is_power_source
    mov rsi, 0
    lea rdx, [rip + t24_l373]
    mov rdi, rax
    call rt_check_eq
    # rs_src_10
    mov rdi, 10
    call rs_is_power_source
    mov rsi, 1
    lea rdx, [rip + t24_l374]
    mov rdi, rax
    call rt_check_eq
    # rs_src_20
    mov rdi, 20
    call rs_is_power_source
    mov rsi, 1
    lea rdx, [rip + t24_l375]
    mov rdi, rax
    call rt_check_eq
    # rs_src_5
    mov rdi, 5
    call rs_is_power_source
    mov rsi, 0
    lea rdx, [rip + t24_l376]
    mov rdi, rax
    call rt_check_eq
    # rs_rail_0
    mov rdi, 0
    call rs_rail_shape
    mov rsi, 0
    lea rdx, [rip + t24_l377]
    mov rdi, rax
    call rt_check_eq
    # rs_rail_1
    mov rdi, 1
    call rs_rail_shape
    mov rsi, 1
    lea rdx, [rip + t24_l378]
    mov rdi, rax
    call rt_check_eq
    # rs_rail_5
    mov rdi, 5
    call rs_rail_shape
    mov rsi, 5
    lea rdx, [rip + t24_l379]
    mov rdi, rax
    call rt_check_eq
    # rs_rail_6
    mov rdi, 6
    call rs_rail_shape
    mov rsi, 6
    lea rdx, [rip + t24_l380]
    mov rdi, rax
    call rt_check_eq
    # rs_rail_15
    mov rdi, 15
    call rs_rail_shape
    mov rsi, 6
    lea rdx, [rip + t24_l381]
    mov rdi, rax
    call rt_check_eq
    # rs_prs_0
    mov rdi, 0
    mov rsi, 0
    call rs_powered_rail_speed
    mov rsi, 400
    lea rdx, [rip + t24_l382]
    mov rdi, rax
    call rt_check_eq
    # rs_prs_1
    mov rdi, 1
    mov rsi, 0
    call rs_powered_rail_speed
    mov rsi, 4000
    lea rdx, [rip + t24_l383]
    mov rdi, rax
    call rt_check_eq
    # rs_prs_2
    mov rdi, 0
    mov rsi, 1
    call rs_powered_rail_speed
    mov rsi, 1200
    lea rdx, [rip + t24_l384]
    mov rdi, rax
    call rt_check_eq
    # rs_prs_3
    mov rdi, 1
    mov rsi, 1
    call rs_powered_rail_speed
    mov rsi, 4800
    lea rdx, [rip + t24_l385]
    mov rdi, rax
    call rt_check_eq
    # rs_cond_0
    mov rdi, 0
    call rs_redstone_block_conducts
    mov rsi, 0
    lea rdx, [rip + t24_l386]
    mov rdi, rax
    call rt_check_eq
    # rs_cond_1
    mov rdi, 1
    call rs_redstone_block_conducts
    mov rsi, 1
    lea rdx, [rip + t24_l387]
    mov rdi, rax
    call rt_check_eq
    # rs_cond_2
    mov rdi, 2
    call rs_redstone_block_conducts
    mov rsi, 0
    lea rdx, [rip + t24_l388]
    mov rdi, rax
    call rt_check_eq
    # rs_cond_3
    mov rdi, 3
    call rs_redstone_block_conducts
    mov rsi, 1
    lea rdx, [rip + t24_l389]
    mov rdi, rax
    call rt_check_eq
    # rs_cond_9
    mov rdi, 9
    call rs_redstone_block_conducts
    mov rsi, 0
    lea rdx, [rip + t24_l390]
    mov rdi, rax
    call rt_check_eq
    # rs_nand_00
    mov rdi, 0
    mov rsi, 0
    call rs_gate_nand
    mov rsi, 1
    lea rdx, [rip + t24_l391]
    mov rdi, rax
    call rt_check_eq
    # rs_nand_10
    mov rdi, 1
    mov rsi, 0
    call rs_gate_nand
    mov rsi, 1
    lea rdx, [rip + t24_l392]
    mov rdi, rax
    call rt_check_eq
    # rs_nand_11
    mov rdi, 1
    mov rsi, 1
    call rs_gate_nand
    mov rsi, 0
    lea rdx, [rip + t24_l393]
    mov rdi, rax
    call rt_check_eq
    # rs_xor_00
    mov rdi, 0
    mov rsi, 0
    call rs_gate_xor
    mov rsi, 0
    lea rdx, [rip + t24_l394]
    mov rdi, rax
    call rt_check_eq
    # rs_xor_11
    mov rdi, 1
    mov rsi, 1
    call rs_gate_xor
    mov rsi, 0
    lea rdx, [rip + t24_l395]
    mov rdi, rax
    call rt_check_eq
    # rs_xor_10
    mov rdi, 1
    mov rsi, 0
    call rs_gate_xor
    mov rsi, 1
    lea rdx, [rip + t24_l396]
    mov rdi, rax
    call rt_check_eq
    # rs_xor_01
    mov rdi, 0
    mov rsi, 1
    call rs_gate_xor
    mov rsi, 1
    lea rdx, [rip + t24_l397]
    mov rdi, rax
    call rt_check_eq
    # rs_mux_0
    mov rdi, 1
    mov rsi, 2
    mov rdx, 0
    call rs_gate_mux
    mov rsi, 1
    lea rdx, [rip + t24_l398]
    mov rdi, rax
    call rt_check_eq
    # rs_mux_1
    mov rdi, 1
    mov rsi, 2
    mov rdx, 1
    call rs_gate_mux
    mov rsi, 2
    lea rdx, [rip + t24_l399]
    mov rdi, rax
    call rt_check_eq
    # rs_pfs_0
    mov rdi, -1
    mov rsi, 15
    call rs_power_from_state
    mov rsi, 0
    lea rdx, [rip + t24_l400]
    mov rdi, rax
    call rt_check_eq
    # rs_pfs_15
    mov rdi, 20
    mov rsi, 15
    call rs_power_from_state
    mov rsi, 15
    lea rdx, [rip + t24_l401]
    mov rdi, rax
    call rt_check_eq
    # rs_pfs_7
    mov rdi, 7
    mov rsi, 15
    call rs_power_from_state
    mov rsi, 7
    lea rdx, [rip + t24_l402]
    mov rdi, rax
    call rt_check_eq
    # rs_ppl_1
    mov rdi, 5
    mov rsi, 0
    mov rdx, 0
    call rs_piston_push_limit
    mov rsi, 1
    lea rdx, [rip + t24_l403]
    mov rdi, rax
    call rt_check_eq
    # rs_ppl_0a
    mov rdi, 13
    mov rsi, 0
    mov rdx, 0
    call rs_piston_push_limit
    mov rsi, 0
    lea rdx, [rip + t24_l404]
    mov rdi, rax
    call rt_check_eq
    # rs_ppl_0b
    mov rdi, 5
    mov rsi, 0
    mov rdx, 1
    call rs_piston_push_limit
    mov rsi, 0
    lea rdx, [rip + t24_l405]
    mov rdi, rax
    call rt_check_eq
    # rs_ppl_0c
    mov rdi, 10
    mov rsi, 2
    mov rdx, 0
    call rs_piston_push_limit
    mov rsi, 0
    lea rdx, [rip + t24_l406]
    mov rdi, rax
    call rt_check_eq
    # rs_ppl_1b
    mov rdi, 5
    mov rsi, 2
    mov rdx, 0
    call rs_piston_push_limit
    mov rsi, 1
    lea rdx, [rip + t24_l407]
    mov rdi, rax
    call rt_check_eq
    # rs_la_1
    mov rdi, 5
    mov rsi, 4
    call rs_lamp_lit_after
    mov rsi, 1
    lea rdx, [rip + t24_l408]
    mov rdi, rax
    call rt_check_eq
    # rs_la_0
    mov rdi, 3
    mov rsi, 4
    call rs_lamp_lit_after
    mov rsi, 0
    lea rdx, [rip + t24_l409]
    mov rdi, rax
    call rt_check_eq
    # rs_la_m1
    mov rdi, -1
    mov rsi, 4
    call rs_lamp_lit_after
    mov rsi, 0
    lea rdx, [rip + t24_l410]
    mov rdi, rax
    call rt_check_eq
    # rs_cr_0
    mov rdi, 0
    mov rsi, 27
    call rs_comparator_reading
    mov rsi, 0
    lea rdx, [rip + t24_l411]
    mov rdi, rax
    call rt_check_eq
    # rs_cr_15
    mov rdi, 27
    mov rsi, 27
    call rs_comparator_reading
    mov rsi, 15
    lea rdx, [rip + t24_l412]
    mov rdi, rax
    call rt_check_eq
    # rs_cr_1
    mov rdi, 1
    mov rsi, 27
    call rs_comparator_reading
    mov rsi, 1
    lea rdx, [rip + t24_l413]
    mov rdi, rax
    call rt_check_eq
    # rs_cr_8
    mov rdi, 14
    mov rsi, 27
    call rs_comparator_reading
    mov rsi, 8
    lea rdx, [rip + t24_l414]
    mov rdi, rax
    call rt_check_eq
    # an_prior_0
    mov rdi, 0
    call an_prior_work_penalty
    mov rsi, 0
    lea rdx, [rip + t24_l415]
    mov rdi, rax
    call rt_check_eq
    # an_prior_1
    mov rdi, 1
    call an_prior_work_penalty
    mov rsi, 2
    lea rdx, [rip + t24_l416]
    mov rdi, rax
    call rt_check_eq
    # an_prior_2
    mov rdi, 2
    call an_prior_work_penalty
    mov rsi, 4
    lea rdx, [rip + t24_l417]
    mov rdi, rax
    call rt_check_eq
    # an_prior_10
    mov rdi, 10
    call an_prior_work_penalty
    mov rsi, 1024
    lea rdx, [rip + t24_l418]
    mov rdi, rax
    call rt_check_eq
    # an_rename_1
    mov rdi, 1
    mov rsi, 0
    call an_rename_cost
    mov rsi, 1
    lea rdx, [rip + t24_l419]
    mov rdi, rax
    call rt_check_eq
    # an_rename_0a
    mov rdi, 1
    mov rsi, 1
    call an_rename_cost
    mov rsi, 0
    lea rdx, [rip + t24_l420]
    mov rdi, rax
    call rt_check_eq
    # an_rename_0b
    mov rdi, 0
    mov rsi, 0
    call an_rename_cost
    mov rsi, 0
    lea rdx, [rip + t24_l421]
    mov rdi, rax
    call rt_check_eq
    # an_rep_2
    mov rdi, 10
    mov rsi, 50
    mov rdx, 100
    mov rcx, 0
    call an_repair_cost
    mov rsi, 2
    lea rdx, [rip + t24_l422]
    mov rdi, rax
    call rt_check_eq
    # an_rep_3
    mov rdi, 10
    mov rsi, 50
    mov rdx, 100
    mov rcx, 2
    call an_repair_cost
    mov rsi, 3
    lea rdx, [rip + t24_l423]
    mov rdi, rax
    call rt_check_eq
    # an_rep_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 100
    mov rcx, 0
    call an_repair_cost
    mov rsi, 0
    lea rdx, [rip + t24_l424]
    mov rdi, rax
    call rt_check_eq
    # an_rep_3b
    mov rdi, 0
    mov rsi, 0
    mov rdx, 100
    mov rcx, 4
    call an_repair_cost
    mov rsi, 3
    lea rdx, [rip + t24_l425]
    mov rdi, rax
    call rt_check_eq
    # an_dur_75
    mov rdi, 10
    mov rsi, 20
    mov rdx, 100
    call an_durability_after_repair
    mov rsi, 75
    lea rdx, [rip + t24_l426]
    mov rdi, rax
    call rt_check_eq
    # an_dur_100
    mov rdi, 0
    mov rsi, 0
    mov rdx, 100
    call an_durability_after_repair
    mov rsi, 100
    lea rdx, [rip + t24_l427]
    mov rdi, rax
    call rt_check_eq
    # an_dur_1
    mov rdi, 0
    mov rsi, 200
    mov rdx, 100
    call an_durability_after_repair
    mov rsi, 1
    lea rdx, [rip + t24_l428]
    mov rdi, rax
    call rt_check_eq
    # an_mat_25
    mov rdi, 50
    mov rsi, 100
    mov rdx, 1
    call an_durability_after_material
    mov rsi, 25
    lea rdx, [rip + t24_l429]
    mov rdi, rax
    call rt_check_eq
    # an_mat_50
    mov rdi, 50
    mov rsi, 100
    mov rdx, 0
    call an_durability_after_material
    mov rsi, 50
    lea rdx, [rip + t24_l430]
    mov rdi, rax
    call rt_check_eq
    # an_mat_1
    mov rdi, 10
    mov rsi, 100
    mov rdx, 5
    call an_durability_after_material
    mov rsi, 1
    lea rdx, [rip + t24_l431]
    mov rdi, rax
    call rt_check_eq
    # an_ec_2
    mov rdi, 1
    mov rsi, 0
    mov rdx, 100
    call an_enchant_cost
    mov rsi, 2
    lea rdx, [rip + t24_l432]
    mov rdi, rax
    call rt_check_eq
    # an_ec_7
    mov rdi, 2
    mov rsi, 1
    mov rdx, 150
    call an_enchant_cost
    mov rsi, 7
    lea rdx, [rip + t24_l433]
    mov rdi, rax
    call rt_check_eq
    # an_ec_7b
    mov rdi, 1
    mov rsi, 3
    mov rdx, 100
    call an_enchant_cost
    mov rsi, 7
    lea rdx, [rip + t24_l434]
    mov rdi, rax
    call rt_check_eq
    # an_ec_2b
    mov rdi, 1
    mov rsi, 0
    mov rdx, 0
    call an_enchant_cost
    mov rsi, 2
    lea rdx, [rip + t24_l435]
    mov rdi, rax
    call rt_check_eq
    # an_em_100
    mov rdi, 1
    mov rsi, 0
    call an_enchant_anvil_mult
    mov rsi, 100
    lea rdx, [rip + t24_l436]
    mov rdi, rax
    call rt_check_eq
    # an_em_200
    mov rdi, 2
    mov rsi, 0
    call an_enchant_anvil_mult
    mov rsi, 200
    lea rdx, [rip + t24_l437]
    mov rdi, rax
    call rt_check_eq
    # an_em_400
    mov rdi, 3
    mov rsi, 0
    call an_enchant_anvil_mult
    mov rsi, 400
    lea rdx, [rip + t24_l438]
    mov rdi, rax
    call rt_check_eq
    # an_em_800
    mov rdi, 4
    mov rsi, 0
    call an_enchant_anvil_mult
    mov rsi, 800
    lea rdx, [rip + t24_l439]
    mov rdi, rax
    call rt_check_eq
    # an_em_100b
    mov rdi, 5
    mov rsi, 0
    call an_enchant_anvil_mult
    mov rsi, 100
    lea rdx, [rip + t24_l440]
    mov rdi, rax
    call rt_check_eq
    # an_em_50
    mov rdi, 1
    mov rsi, 1
    call an_enchant_anvil_mult
    mov rsi, 50
    lea rdx, [rip + t24_l441]
    mov rdi, rax
    call rt_check_eq
    # an_em_100c
    mov rdi, 2
    mov rsi, 1
    call an_enchant_anvil_mult
    mov rsi, 100
    lea rdx, [rip + t24_l442]
    mov rdi, rax
    call rt_check_eq
    # an_max_0
    mov rdi, 0
    call an_enchant_max_level
    mov rsi, 5
    lea rdx, [rip + t24_l443]
    mov rdi, rax
    call rt_check_eq
    # an_max_5
    mov rdi, 5
    call an_enchant_max_level
    mov rsi, 2
    lea rdx, [rip + t24_l444]
    mov rdi, rax
    call rt_check_eq
    # an_max_6
    mov rdi, 6
    call an_enchant_max_level
    mov rsi, 1
    lea rdx, [rip + t24_l445]
    mov rdi, rax
    call rt_check_eq
    # an_max_7
    mov rdi, 7
    call an_enchant_max_level
    mov rsi, 4
    lea rdx, [rip + t24_l446]
    mov rdi, rax
    call rt_check_eq
    # an_max_11
    mov rdi, 11
    call an_enchant_max_level
    mov rsi, 5
    lea rdx, [rip + t24_l447]
    mov rdi, rax
    call rt_check_eq
    # an_max_19
    mov rdi, 19
    call an_enchant_max_level
    mov rsi, 1
    lea rdx, [rip + t24_l448]
    mov rdi, rax
    call rt_check_eq
    # an_max_20
    mov rdi, 20
    call an_enchant_max_level
    mov rsi, 3
    lea rdx, [rip + t24_l449]
    mov rdi, rax
    call rt_check_eq
    # an_max_99
    mov rdi, 99
    call an_enchant_max_level
    mov rsi, 1
    lea rdx, [rip + t24_l450]
    mov rdi, rax
    call rt_check_eq
    # an_rar_0
    mov rdi, 0
    call an_enchant_rarity
    mov rsi, 1
    lea rdx, [rip + t24_l451]
    mov rdi, rax
    call rt_check_eq
    # an_rar_14
    mov rdi, 14
    call an_enchant_rarity
    mov rsi, 3
    lea rdx, [rip + t24_l452]
    mov rdi, rax
    call rt_check_eq
    # an_rar_19
    mov rdi, 19
    call an_enchant_rarity
    mov rsi, 4
    lea rdx, [rip + t24_l453]
    mov rdi, rax
    call rt_check_eq
    # an_w_0
    mov rdi, 0
    call an_enchant_rarity_weight
    mov rsi, 10
    lea rdx, [rip + t24_l454]
    mov rdi, rax
    call rt_check_eq
    # an_w_1
    mov rdi, 1
    call an_enchant_rarity_weight
    mov rsi, 5
    lea rdx, [rip + t24_l455]
    mov rdi, rax
    call rt_check_eq
    # an_w_2
    mov rdi, 2
    call an_enchant_rarity_weight
    mov rsi, 2
    lea rdx, [rip + t24_l456]
    mov rdi, rax
    call rt_check_eq
    # an_w_3
    mov rdi, 3
    call an_enchant_rarity_weight
    mov rsi, 1
    lea rdx, [rip + t24_l457]
    mov rdi, rax
    call rt_check_eq
    # an_w_4
    mov rdi, 4
    call an_enchant_rarity_weight
    mov rsi, 1
    lea rdx, [rip + t24_l458]
    mov rdi, rax
    call rt_check_eq
    # an_mask_0
    mov rdi, 0
    call an_enchant_slot_mask
    mov rsi, 1
    lea rdx, [rip + t24_l459]
    mov rdi, rax
    call rt_check_eq
    # an_mask_6
    mov rdi, 6
    call an_enchant_slot_mask
    mov rsi, 5
    lea rdx, [rip + t24_l460]
    mov rdi, rax
    call rt_check_eq
    # an_mask_9
    mov rdi, 9
    call an_enchant_slot_mask
    mov rsi, 2
    lea rdx, [rip + t24_l461]
    mov rdi, rax
    call rt_check_eq
    # an_mask_13
    mov rdi, 13
    call an_enchant_slot_mask
    mov rsi, 6
    lea rdx, [rip + t24_l462]
    mov rdi, rax
    call rt_check_eq
    # an_mask_16
    mov rdi, 16
    call an_enchant_slot_mask
    mov rsi, 240
    lea rdx, [rip + t24_l463]
    mov rdi, rax
    call rt_check_eq
    # an_mask_17
    mov rdi, 17
    call an_enchant_slot_mask
    mov rsi, 112
    lea rdx, [rip + t24_l464]
    mov rdi, rax
    call rt_check_eq
    # an_mask_99
    mov rdi, 99
    call an_enchant_slot_mask
    mov rsi, 255
    lea rdx, [rip + t24_l465]
    mov rdi, rax
    call rt_check_eq
    # an_comp_0
    mov rdi, 1
    mov rsi, 2
    call an_enchant_compatible
    mov rsi, 0
    lea rdx, [rip + t24_l466]
    mov rdi, rax
    call rt_check_eq
    # an_comp_1
    mov rdi, 2
    mov rsi, 3
    call an_enchant_compatible
    mov rsi, 1
    lea rdx, [rip + t24_l467]
    mov rdi, rax
    call rt_check_eq
    # an_comp_2
    mov rdi, 4
    mov rsi, 5
    call an_enchant_compatible
    mov rsi, 0
    lea rdx, [rip + t24_l468]
    mov rdi, rax
    call rt_check_eq
    # an_comp_3
    mov rdi, 4
    mov rsi, 6
    call an_enchant_compatible
    mov rsi, 1
    lea rdx, [rip + t24_l469]
    mov rdi, rax
    call rt_check_eq
    # an_comp_4
    mov rdi, 9
    mov rsi, 10
    call an_enchant_compatible
    mov rsi, 0
    lea rdx, [rip + t24_l470]
    mov rdi, rax
    call rt_check_eq
    # an_comp_5
    mov rdi, 17
    mov rsi, 18
    call an_enchant_compatible
    mov rsi, 0
    lea rdx, [rip + t24_l471]
    mov rdi, rax
    call rt_check_eq
    # an_comp_6
    mov rdi, 16
    mov rsi, 17
    call an_enchant_compatible
    mov rsi, 0
    lea rdx, [rip + t24_l472]
    mov rdi, rax
    call rt_check_eq
    # an_comp_7
    mov rdi, 0
    mov rsi, 0
    call an_enchant_compatible
    mov rsi, 1
    lea rdx, [rip + t24_l473]
    mov rdi, rax
    call rt_check_eq
    # an_comb_2
    mov rdi, 0
    mov rsi, 1
    mov rdx, 0
    mov rcx, 0
    call an_combine_enchant_cost
    mov rsi, 2
    lea rdx, [rip + t24_l474]
    mov rdi, rax
    call rt_check_eq
    # an_comb_6
    mov rdi, 1
    mov rsi, 1
    mov rdx, 0
    mov rcx, 0
    call an_combine_enchant_cost
    mov rsi, 6
    lea rdx, [rip + t24_l475]
    mov rdi, rax
    call rt_check_eq
    # an_comb_1
    mov rdi, 0
    mov rsi, 1
    mov rdx, 1
    mov rcx, 0
    call an_combine_enchant_cost
    mov rsi, 1
    lea rdx, [rip + t24_l476]
    mov rdi, rax
    call rt_check_eq
    # an_total_8
    mov rdi, 1
    mov rsi, 2
    mov rdx, 3
    mov rcx, 1
    call an_total_cost
    mov rsi, 8
    lea rdx, [rip + t24_l477]
    mov rdi, rax
    call rt_check_eq
    # an_exp_0
    mov rdi, 40
    mov rsi, 40
    mov rdx, 0
    call an_too_expensive
    mov rsi, 0
    lea rdx, [rip + t24_l478]
    mov rdi, rax
    call rt_check_eq
    # an_exp_1
    mov rdi, 40
    mov rsi, 30
    mov rdx, 0
    call an_too_expensive
    mov rsi, 1
    lea rdx, [rip + t24_l479]
    mov rdi, rax
    call rt_check_eq
    # an_exp_2
    mov rdi, 40
    mov rsi, 30
    mov rdx, 1
    call an_too_expensive
    mov rsi, 0
    lea rdx, [rip + t24_l480]
    mov rdi, rax
    call rt_check_eq
    # an_exp_3
    mov rdi, 39
    mov rsi, 0
    mov rdx, 0
    call an_too_expensive
    mov rsi, 0
    lea rdx, [rip + t24_l481]
    mov rdi, rax
    call rt_check_eq
    # an_pen_1
    mov rdi, 0
    call an_apply_penalty
    mov rsi, 1
    lea rdx, [rip + t24_l482]
    mov rdi, rax
    call rt_check_eq
    # an_pen_10
    mov rdi, 10
    call an_apply_penalty
    mov rsi, 10
    lea rdx, [rip + t24_l483]
    mov rdi, rax
    call rt_check_eq
    # an_pen_0
    mov rdi, -1
    call an_apply_penalty
    mov rsi, 0
    lea rdx, [rip + t24_l484]
    mov rdi, rax
    call rt_check_eq
    # xp_tot_0
    mov rdi, 0
    call xp_total_for_level
    mov rsi, 0
    lea rdx, [rip + t24_l485]
    mov rdi, rax
    call rt_check_eq
    # xp_tot_16
    mov rdi, 16
    call xp_total_for_level
    mov rsi, 352
    lea rdx, [rip + t24_l486]
    mov rdi, rax
    call rt_check_eq
    # xp_tot_17
    mov rdi, 17
    call xp_total_for_level
    mov rsi, 389
    lea rdx, [rip + t24_l487]
    mov rdi, rax
    call rt_check_eq
    # xp_tot_31
    mov rdi, 31
    call xp_total_for_level
    mov rsi, 1019
    lea rdx, [rip + t24_l488]
    mov rdi, rax
    call rt_check_eq
    # xp_tot_32
    mov rdi, 32
    call xp_total_for_level
    mov rsi, 1628
    lea rdx, [rip + t24_l489]
    mov rdi, rax
    call rt_check_eq
    # xp_lv_0
    mov rdi, 0
    call xp_level_for_total
    mov rsi, 0
    lea rdx, [rip + t24_l490]
    mov rdi, rax
    call rt_check_eq
    # xp_lv_351
    mov rdi, 351
    call xp_level_for_total
    mov rsi, 15
    lea rdx, [rip + t24_l491]
    mov rdi, rax
    call rt_check_eq
    # xp_lv_352
    mov rdi, 352
    call xp_level_for_total
    mov rsi, 16
    lea rdx, [rip + t24_l492]
    mov rdi, rax
    call rt_check_eq
    # xp_lv_388
    mov rdi, 388
    call xp_level_for_total
    mov rsi, 16
    lea rdx, [rip + t24_l493]
    mov rdi, rax
    call rt_check_eq
    # xp_lv_389
    mov rdi, 389
    call xp_level_for_total
    mov rsi, 17
    lea rdx, [rip + t24_l494]
    mov rdi, rax
    call rt_check_eq
    # xp_lv_1019
    mov rdi, 1019
    call xp_level_for_total
    mov rsi, 31
    lea rdx, [rip + t24_l495]
    mov rdi, rax
    call rt_check_eq
    # xp_lv_1628
    mov rdi, 1628
    call xp_level_for_total
    mov rsi, 32
    lea rdx, [rip + t24_l496]
    mov rdi, rax
    call rt_check_eq
    # xp_d_0
    mov rdi, 0
    call xp_delta_for_level
    mov rsi, 7
    lea rdx, [rip + t24_l497]
    mov rdi, rax
    call rt_check_eq
    # xp_d_15
    mov rdi, 15
    call xp_delta_for_level
    mov rsi, 37
    lea rdx, [rip + t24_l498]
    mov rdi, rax
    call rt_check_eq
    # xp_d_16
    mov rdi, 16
    call xp_delta_for_level
    mov rsi, 42
    lea rdx, [rip + t24_l499]
    mov rdi, rax
    call rt_check_eq
    # xp_d_30
    mov rdi, 30
    call xp_delta_for_level
    mov rsi, 112
    lea rdx, [rip + t24_l500]
    mov rdi, rax
    call rt_check_eq
    # xp_d_31
    mov rdi, 31
    call xp_delta_for_level
    mov rsi, 121
    lea rdx, [rip + t24_l501]
    mov rdi, rax
    call rt_check_eq
    # xp_d_32
    mov rdi, 32
    call xp_delta_for_level
    mov rsi, 130
    lea rdx, [rip + t24_l502]
    mov rdi, rax
    call rt_check_eq
    # gs_cost_0
    mov rdi, 0
    mov rsi, 0
    call grindstone_cost
    mov rsi, 0
    lea rdx, [rip + t24_l503]
    mov rdi, rax
    call rt_check_eq
    # gs_cost_2
    mov rdi, 2
    mov rsi, 0
    call grindstone_cost
    mov rsi, 2
    lea rdx, [rip + t24_l504]
    mov rdi, rax
    call rt_check_eq
    # gs_cost_3
    mov rdi, 3
    mov rsi, 1
    call grindstone_cost
    mov rsi, 3
    lea rdx, [rip + t24_l505]
    mov rdi, rax
    call rt_check_eq
    # gs_cost_39
    mov rdi, 100
    mov rsi, 1
    call grindstone_cost
    mov rsi, 39
    lea rdx, [rip + t24_l506]
    mov rdi, rax
    call rt_check_eq
    # gs_xp_0
    mov rdi, 0
    mov rsi, 0
    call grindstone_xp
    mov rsi, 0
    lea rdx, [rip + t24_l507]
    mov rdi, rax
    call rt_check_eq
    # gs_xp_6
    mov rdi, 3
    mov rsi, 0
    call grindstone_xp
    mov rsi, 6
    lea rdx, [rip + t24_l508]
    mov rdi, rax
    call rt_check_eq
    # gs_xp_5
    mov rdi, 3
    mov rsi, 1
    call grindstone_xp
    mov rsi, 5
    lea rdx, [rip + t24_l509]
    mov rdi, rax
    call rt_check_eq
    # gs_xp_0b
    mov rdi, 1
    mov rsi, 3
    call grindstone_xp
    mov rsi, 0
    lea rdx, [rip + t24_l510]
    mov rdi, rax
    call rt_check_eq
    # sm_1
    mov rdi, 1
    mov rsi, 1
    mov rdx, 1
    call smithing_cost
    mov rsi, 1
    lea rdx, [rip + t24_l511]
    mov rdi, rax
    call rt_check_eq
    # sm_m1
    mov rdi, 1
    mov rsi, 0
    mov rdx, 1
    call smithing_cost
    mov rsi, -1
    lea rdx, [rip + t24_l512]
    mov rdi, rax
    call rt_check_eq
    # an_cat_0
    mov rdi, 0
    call an_enchant_slot_category
    mov rsi, 0
    lea rdx, [rip + t24_l513]
    mov rdi, rax
    call rt_check_eq
    # an_cat_1
    mov rdi, 1
    call an_enchant_slot_category
    mov rsi, 1
    lea rdx, [rip + t24_l514]
    mov rdi, rax
    call rt_check_eq
    # an_cat_4
    mov rdi, 4
    call an_enchant_slot_category
    mov rsi, 1
    lea rdx, [rip + t24_l515]
    mov rdi, rax
    call rt_check_eq
    # an_cat_5
    mov rdi, 5
    call an_enchant_slot_category
    mov rsi, 2
    lea rdx, [rip + t24_l516]
    mov rdi, rax
    call rt_check_eq
    # an_cat_6
    mov rdi, 6
    call an_enchant_slot_category
    mov rsi, 3
    lea rdx, [rip + t24_l517]
    mov rdi, rax
    call rt_check_eq
    # an_cat_7
    mov rdi, 7
    call an_enchant_slot_category
    mov rsi, 4
    lea rdx, [rip + t24_l518]
    mov rdi, rax
    call rt_check_eq
    # an_lr_5
    mov rdi, 0
    mov rsi, 32
    call an_enchant_level_range
    mov rsi, 5
    lea rdx, [rip + t24_l519]
    mov rdi, rax
    call rt_check_eq
    # an_lr_1
    mov rdi, 0
    mov rsi, 1
    call an_enchant_level_range
    mov rsi, 1
    lea rdx, [rip + t24_l520]
    mov rdi, rax
    call rt_check_eq
    # an_lr_6
    mov rdi, 6
    mov rsi, 32
    call an_enchant_level_range
    mov rsi, 1
    lea rdx, [rip + t24_l521]
    mov rdi, rax
    call rt_check_eq
    # an_lr_0
    mov rdi, 0
    mov rsi, 0
    call an_enchant_level_range
    mov rsi, 1
    lea rdx, [rip + t24_l522]
    mov rdi, rax
    call rt_check_eq

    # pointer tests: bio_find_nearest
    lea rdi, [rip + t24_nearest]
    mov esi, 4
    mov edx, 15
    call bio_find_nearest
    CHECK24 2, t24_pt_nearest15
    lea rdi, [rip + t24_nearest]
    mov esi, 4
    xor edx, edx
    call bio_find_nearest
    CHECK24 3, t24_pt_nearest0
    # tr_spline linear interpolation
    lea rdi, [rip + t24_spline]
    mov esi, 3
    mov edx, 500
    call tr_spline
    CHECK24 50, t24_pt_spline500
    lea rdi, [rip + t24_spline]
    mov esi, 3
    mov edx, 1000
    call tr_spline
    CHECK24 100, t24_pt_spline1000
    lea rdi, [rip + t24_spline]
    mov esi, 3
    mov edx, 1500
    call tr_spline
    CHECK24 75, t24_pt_spline1500
    lea rdi, [rip + t24_spline]
    mov esi, 3
    mov edx, 2500
    call tr_spline
    CHECK24 50, t24_pt_spline2500
    lea rdi, [rip + t24_spline]
    mov esi, 3
    mov rdx, -10
    call tr_spline
    CHECK24 0, t24_pt_spline_neg
    lea rdi, [rip + t24_one]
    mov esi, 1
    mov edx, 123
    call tr_spline
    CHECK24 7, t24_pt_spline_one
    # ai_wander_target
    xor edi, edi
    xor esi, esi
    xor edx, edx
    mov ecx, 2
    lea r8, [rip + t24_out]
    call ai_wander_target
    CHECK24 1, t24_pt_wander_ret
    movsxd rax, dword ptr [rip + t24_out]
    CHECK24 -1, t24_pt_wander_x
    movsxd rax, dword ptr [rip + t24_out + 4]
    CHECK24 -1, t24_pt_wander_z
    # ai_knockback_out
    xor edi, edi
    xor esi, esi
    mov edx, 3
    mov ecx, 4
    mov r8d, 1000
    lea r9, [rip + t24_out2]
    call ai_knockback_out
    CHECK24 1, t24_pt_kb_ret
    movsxd rax, dword ptr [rip + t24_out2]
    CHECK24 600, t24_pt_kb_x
    movsxd rax, dword ptr [rip + t24_out2 + 4]
    CHECK24 800, t24_pt_kb_z
    xor edi, edi
    xor esi, esi
    mov edx, 3
    mov ecx, 4
    mov r8d, 500
    lea r9, [rip + t24_out2]
    call ai_knockback_out
    CHECK24 1, t24_pt_kb2_ret
    movsxd rax, dword ptr [rip + t24_out2]
    CHECK24 300, t24_pt_kb2_x
    movsxd rax, dword ptr [rip + t24_out2 + 4]
    CHECK24 400, t24_pt_kb2_z

    add rsp, 8
    pop rbx
    ret

.section .rodata
t24_l0: .asciz "bio_temp_1"
t24_l1: .asciz "bio_temp_4"
t24_l2: .asciz "bio_temp_at_440"
t24_l3: .asciz "bio_precip_rain"
t24_l4: .asciz "bio_precip_snow"
t24_l5: .asciz "bio_precip_none"
t24_l6: .asciz "bio_precip_hot"
t24_l7: .asciz "bio_water_freeze"
t24_l8: .asciz "bio_grass_desert"
t24_l9: .asciz "bio_grass_plains"
t24_l10: .asciz "bio_grass_ocean"
t24_l11: .asciz "bio_water_ocean"
t24_l12: .asciz "bio_water_nether"
t24_l13: .asciz "bio_sky_nether"
t24_l14: .asciz "bio_sky_end"
t24_l15: .asciz "bio_fog_nether"
t24_l16: .asciz "bio_fog_end"
t24_l17: .asciz "bio_fog_rain"
t24_l18: .asciz "bio_fog_clear"
t24_l19: .asciz "bio_cloud_clear"
t24_l20: .asciz "bio_cloud_rain"
t24_l21: .asciz "bio_cloud_thunder"
t24_l22: .asciz "bio_spawn_desert"
t24_l23: .asciz "bio_spawn_plains"
t24_l24: .asciz "bio_spawn_nether"
t24_l25: .asciz "bio_spawn_ocean"
t24_l26: .asciz "bio_spawn_plains_hostile"
t24_l27: .asciz "bio_spawn_desert_creature"
t24_l28: .asciz "bio_amb_ocean"
t24_l29: .asciz "bio_amb_nether"
t24_l30: .asciz "bio_amb_end"
t24_l31: .asciz "bio_amb_35"
t24_l32: .asciz "bio_amb_29"
t24_l33: .asciz "bio_amb_plains"
t24_l34: .asciz "bio_rain_desert"
t24_l35: .asciz "bio_rain_taiga"
t24_l36: .asciz "bio_rain_plains"
t24_l37: .asciz "bio_rain_at_thunder"
t24_l38: .asciz "bio_rain_at_none"
t24_l39: .asciz "bio_sky_light_nether"
t24_l40: .asciz "bio_sky_light_end"
t24_l41: .asciz "bio_sky_light_plains"
t24_l42: .asciz "bio_cover_desert"
t24_l43: .asciz "bio_cover_ocean"
t24_l44: .asciz "bio_snow_full"
t24_l45: .asciz "bio_snow_16"
t24_l46: .asciz "bio_compat_self"
t24_l47: .asciz "bio_nearest_null"
t24_l48: .asciz "bio_nearest_n0"
t24_l49: .asciz "bio_select_ocean"
t24_l50: .asciz "bio_select_deep"
t24_l51: .asciz "bio_select_deep_neg"
t24_l52: .asciz "bio_select_shore"
t24_l53: .asciz "bio_select_peaks"
t24_l54: .asciz "bio_select_12"
t24_l55: .asciz "bio_select_13"
t24_l56: .asciz "bio_select_17"
t24_l57: .asciz "bio_select_18"
t24_l58: .asciz "bio_select_19"
t24_l59: .asciz "bio_select_14"
t24_l60: .asciz "bio_select_5"
t24_l61: .asciz "bio_select_28"
t24_l62: .asciz "bio_select_29"
t24_l63: .asciz "bio_select_20"
t24_l64: .asciz "bio_select_21"
t24_l65: .asciz "bio_select_22"
t24_l66: .asciz "ai_undead_21"
t24_l67: .asciz "ai_undead_6"
t24_l68: .asciz "ai_arthro_3"
t24_l69: .asciz "ai_illager_40"
t24_l70: .asciz "ai_illager_45"
t24_l71: .asciz "ai_aquatic_50"
t24_l72: .asciz "ai_aquatic_60"
t24_l73: .asciz "ai_fly_60"
t24_l74: .asciz "ai_fly_0"
t24_l75: .asciz "ai_boss_22"
t24_l76: .asciz "ai_boss_0"
t24_l77: .asciz "ai_neutral_11"
t24_l78: .asciz "ai_neutral_0"
t24_l79: .asciz "ai_tame_9"
t24_l80: .asciz "ai_tame_0"
t24_l81: .asciz "ai_breed_6"
t24_l82: .asciz "ai_breed_9"
t24_l83: .asciz "ai_fire_12"
t24_l84: .asciz "ai_fire_0"
t24_l85: .asciz "ai_swim_0"
t24_l86: .asciz "ai_swim_4"
t24_l87: .asciz "ai_canfly_60"
t24_l88: .asciz "ai_follow_9"
t24_l89: .asciz "ai_follow_11"
t24_l90: .asciz "ai_follow_20"
t24_l91: .asciz "ai_follow_21"
t24_l92: .asciz "ai_follow_0"
t24_l93: .asciz "ai_health_0"
t24_l94: .asciz "ai_health_4"
t24_l95: .asciz "ai_health_11"
t24_l96: .asciz "ai_health_20"
t24_l97: .asciz "ai_health_22"
t24_l98: .asciz "ai_health_50"
t24_l99: .asciz "ai_armor_0"
t24_l100: .asciz "ai_armor_11"
t24_l101: .asciz "ai_armor_20"
t24_l102: .asciz "ai_dmg_0_0"
t24_l103: .asciz "ai_dmg_0_2"
t24_l104: .asciz "ai_dmg_0_3"
t24_l105: .asciz "ai_dmg_20_1"
t24_l106: .asciz "ai_dmg_11_3"
t24_l107: .asciz "ai_dmg_6_3"
t24_l108: .asciz "ai_speed_6"
t24_l109: .asciz "ai_speed_10"
t24_l110: .asciz "ai_speed_1"
t24_l111: .asciz "ai_kb_5"
t24_l112: .asciz "ai_kb_62"
t24_l113: .asciz "ai_kb_0"
t24_l114: .asciz "ai_xp_22"
t24_l115: .asciz "ai_xp_0"
t24_l116: .asciz "ai_xp_6"
t24_l117: .asciz "ai_xp_12"
t24_l118: .asciz "ai_xp_40"
t24_l119: .asciz "ai_xp_50"
t24_l120: .asciz "ai_xp_99"
t24_l121: .asciz "ai_cd_20"
t24_l122: .asciz "ai_cd_0"
t24_l123: .asciz "ai_dr_0"
t24_l124: .asciz "ai_dr_0_sneak"
t24_l125: .asciz "ai_dr_11"
t24_l126: .asciz "ai_dp_1"
t24_l127: .asciz "ai_dp_257"
t24_l128: .asciz "ai_dp_los0"
t24_l129: .asciz "ai_dp_inv25"
t24_l130: .asciz "ai_dp_inv26"
t24_l131: .asciz "ai_dp_sneak81"
t24_l132: .asciz "ai_dp_sneak82"
t24_l133: .asciz "ai_des_boss"
t24_l134: .asciz "ai_des_neutral"
t24_l135: .asciz "ai_des_far"
t24_l136: .asciz "ai_des_day"
t24_l137: .asciz "ai_des_near"
t24_l138: .asciz "ai_des_mult"
t24_l139: .asciz "ai_des_peace"
t24_l140: .asciz "ai_pmin_0"
t24_l141: .asciz "ai_pmin_6"
t24_l142: .asciz "ai_pmin_40"
t24_l143: .asciz "ai_pmin_50"
t24_l144: .asciz "ai_pmin_99"
t24_l145: .asciz "ai_pmax_0"
t24_l146: .asciz "ai_pmax_6"
t24_l147: .asciz "ai_pmax_50"
t24_l148: .asciz "ai_pmax_40"
t24_l149: .asciz "ai_pmax_99"
t24_l150: .asciz "ai_tempt_9"
t24_l151: .asciz "ai_tempt_65"
t24_l152: .asciz "ai_tempt_10"
t24_l153: .asciz "ai_tempt_0"
t24_l154: .asciz "ai_bxp_6"
t24_l155: .asciz "ai_bxp_10"
t24_l156: .asciz "ai_bxp_9"
t24_l157: .asciz "ai_scale_m24000"
t24_l158: .asciz "ai_scale_0"
t24_l159: .asciz "ai_scale_12000"
t24_l160: .asciz "ai_scale_m12000"
t24_l161: .asciz "ai_sun_0"
t24_l162: .asciz "ai_sun_6"
t24_l163: .asciz "ai_sun_30"
t24_l164: .asciz "ai_burn_20"
t24_l165: .asciz "ai_burn_day0"
t24_l166: .asciz "ai_burn_rain"
t24_l167: .asciz "ai_burn_helmet"
t24_l168: .asciz "ai_panic_6"
t24_l169: .asciz "ai_panic_10"
t24_l170: .asciz "ai_panic_0"
t24_l171: .asciz "ai_fs_9"
t24_l172: .asciz "ai_fs_10"
t24_l173: .asciz "ai_fs_65"
t24_l174: .asciz "ai_fs_0"
t24_l175: .asciz "ai_fp_9"
t24_l176: .asciz "ai_fp_10"
t24_l177: .asciz "ai_fp_65"
t24_l178: .asciz "ai_fp_0"
t24_l179: .asciz "ai_sqrt_0"
t24_l180: .asciz "ai_sqrt_1"
t24_l181: .asciz "ai_sqrt_9"
t24_l182: .asciz "ai_sqrt_15"
t24_l183: .asciz "ai_sqrt_16"
t24_l184: .asciz "ai_sqrt_1m"
t24_l185: .asciz "ai_sqrt_neg"
t24_l186: .asciz "ai_atan_00"
t24_l187: .asciz "ai_atan_10"
t24_l188: .asciz "ai_atan_01"
t24_l189: .asciz "ai_atan_0m1"
t24_l190: .asciz "ai_atan_11"
t24_l191: .asciz "ai_atan_m11"
t24_l192: .asciz "ai_atan_m1m1"
t24_l193: .asciz "ai_atan_1m1"
t24_l194: .asciz "ai_score_100"
t24_l195: .asciz "ai_score_64"
t24_l196: .asciz "ai_score_los0"
t24_l197: .asciz "ai_score_neutral"
t24_l198: .asciz "ai_score_neutral0"
t24_l199: .asciz "ai_score_far"
t24_l200: .asciz "ai_wander_null"
t24_l201: .asciz "ai_panic_150"
t24_l202: .asciz "ai_panic_101"
t24_l203: .asciz "ai_panic_0"
t24_l204: .asciz "ai_leash_9"
t24_l205: .asciz "ai_leash_10"
t24_l206: .asciz "ai_leash_0"
t24_l207: .asciz "ai_tame_330"
t24_l208: .asciz "ai_tame_0"
t24_l209: .asciz "ai_tame_500"
t24_l210: .asciz "ai_tame_250"
t24_l211: .asciz "ai_tame_x0"
t24_l212: .asciz "ai_bcd_6"
t24_l213: .asciz "ai_bcd_9"
t24_l214: .asciz "ai_reach_11"
t24_l215: .asciz "ai_reach_13"
t24_l216: .asciz "ai_reach_20"
t24_l217: .asciz "ai_reach_0"
t24_l218: .asciz "ai_kbout_same"
t24_l219: .asciz "ai_eye_20"
t24_l220: .asciz "ai_eye_22"
t24_l221: .asciz "ai_eye_50"
t24_l222: .asciz "ai_width_13"
t24_l223: .asciz "ai_width_22"
t24_l224: .asciz "ai_height_22"
t24_l225: .asciz "ai_height_20"
t24_l226: .asciz "tr_abs"
t24_l227: .asciz "tr_lerp"
t24_l228: .asciz "tr_smooth_0"
t24_l229: .asciz "tr_smooth_1000"
t24_l230: .asciz "tr_smooth_500"
t24_l231: .asciz "tr_hash2_a"
t24_l232: .asciz "tr_hash2_b"
t24_l233: .asciz "tr_noise2_00"
t24_l234: .asciz "tr_spline_null"
t24_l235: .asciz "tr_base_m6000"
t24_l236: .asciz "tr_base_m3000"
t24_l237: .asciz "tr_base_0"
t24_l238: .asciz "tr_base_3000"
t24_l239: .asciz "tr_base_4500"
t24_l240: .asciz "tr_depth"
t24_l241: .asciz "tr_ocean_a"
t24_l242: .asciz "tr_ocean_b"
t24_l243: .asciz "tr_ocean_c"
t24_l244: .asciz "tr_beach_a"
t24_l245: .asciz "tr_beach_b"
t24_l246: .asciz "tr_mount_a"
t24_l247: .asciz "tr_mount_b"
t24_l248: .asciz "tr_surf_grass"
t24_l249: .asciz "tr_surf_dirt"
t24_l250: .asciz "tr_surf_stone"
t24_l251: .asciz "tr_surf_air"
t24_l252: .asciz "tr_surf_neg"
t24_l253: .asciz "tr_surf_mesa"
t24_l254: .asciz "tr_surf_snow"
t24_l255: .asciz "tr_surf_snowy"
t24_l256: .asciz "tr_rock_m1"
t24_l257: .asciz "tr_rock_10"
t24_l258: .asciz "tr_rock_60"
t24_l259: .asciz "tr_rock_62"
t24_l260: .asciz "tr_omin_0"
t24_l261: .asciz "tr_omin_3"
t24_l262: .asciz "tr_omin_9"
t24_l263: .asciz "tr_omax_0"
t24_l264: .asciz "tr_omax_3"
t24_l265: .asciz "tr_omax_9"
t24_l266: .asciz "tr_vein_0"
t24_l267: .asciz "tr_vein_3"
t24_l268: .asciz "tr_vein_6"
t24_l269: .asciz "tr_vein_9"
t24_l270: .asciz "tr_tries_0"
t24_l271: .asciz "tr_tries_3"
t24_l272: .asciz "tr_tries_6"
t24_l273: .asciz "tr_tries_9"
t24_l274: .asciz "tr_disc_0"
t24_l275: .asciz "tr_disc_73"
t24_l276: .asciz "tr_disc_1_16"
t24_l277: .asciz "tr_disc_1_32"
t24_l278: .asciz "tr_disc_2_100"
t24_l279: .asciz "tr_disc_2_113"
t24_l280: .asciz "tr_valid_0_m64"
t24_l281: .asciz "tr_valid_0_m65"
t24_l282: .asciz "tr_valid_0_72"
t24_l283: .asciz "tr_valid_0_73"
t24_l284: .asciz "tr_valid_3_480"
t24_l285: .asciz "tr_valid_3_481"
t24_l286: .asciz "tr_cave_351"
t24_l287: .asciz "tr_cave_350"
t24_l288: .asciz "tr_cave_lava"
t24_l289: .asciz "tr_dirt_1"
t24_l290: .asciz "tr_dirt_5"
t24_l291: .asciz "tr_dirt_4"
t24_l292: .asciz "tr_tree_5"
t24_l293: .asciz "tr_tree_4"
t24_l294: .asciz "tr_tree_1"
t24_l295: .asciz "tr_tree_0"
t24_l296: .asciz "tr_snow_120"
t24_l297: .asciz "tr_snow_64"
t24_l298: .asciz "tr_snow_hot"
t24_l299: .asciz "tr_snow_mid"
t24_l300: .asciz "tr_pen_0"
t24_l301: .asciz "tr_pen_1"
t24_l302: .asciz "tr_pen_2"
t24_l303: .asciz "tr_pen_4"
t24_l304: .asciz "tr_pen_7"
t24_l305: .asciz "rs_clamp_hi"
t24_l306: .asciz "rs_clamp_lo"
t24_l307: .asciz "rs_clamp_mid"
t24_l308: .asciz "rs_rd_0"
t24_l309: .asciz "rs_rd_2"
t24_l310: .asciz "rs_rd_9"
t24_l311: .asciz "rs_rt_1"
t24_l312: .asciz "rs_rt_4"
t24_l313: .asciz "rs_rt_5"
t24_l314: .asciz "rs_rt_0"
t24_l315: .asciz "rs_cmp_10"
t24_l316: .asciz "rs_cmp_0"
t24_l317: .asciz "rs_cmp_5"
t24_l318: .asciz "rs_cmp_15"
t24_l319: .asciz "rs_cmp_sub7"
t24_l320: .asciz "rs_cmp_sub0"
t24_l321: .asciz "rs_torch_1"
t24_l322: .asciz "rs_torch_0a"
t24_l323: .asciz "rs_torch_0b"
t24_l324: .asciz "rs_lamp_10"
t24_l325: .asciz "rs_lamp_11"
t24_l326: .asciz "rs_lamp_01"
t24_l327: .asciz "rs_lamp_00"
t24_l328: .asciz "rs_pist_0"
t24_l329: .asciz "rs_pist_1"
t24_l330: .asciz "rs_pist_2"
t24_l331: .asciz "rs_pist_3"
t24_l332: .asciz "rs_trip_3"
t24_l333: .asciz "rs_trip_hang"
t24_l334: .asciz "rs_trip_15"
t24_l335: .asciz "rs_trip_0"
t24_l336: .asciz "rs_day_0"
t24_l337: .asciz "rs_day_6000"
t24_l338: .asciz "rs_day_9000"
t24_l339: .asciz "rs_day_12000"
t24_l340: .asciz "rs_day_m1"
t24_l341: .asciz "rs_day_rain"
t24_l342: .asciz "rs_day_thunder"
t24_l343: .asciz "rs_day_inv"
t24_l344: .asciz "rs_tgt_0"
t24_l345: .asciz "rs_tgt_15"
t24_l346: .asciz "rs_tgt_14"
t24_l347: .asciz "rs_tgt_14b"
t24_l348: .asciz "rs_tgt_hit"
t24_l349: .asciz "rs_sc_5"
t24_l350: .asciz "rs_sc_0"
t24_l351: .asciz "rs_sc_cd"
t24_l352: .asciz "rs_sc_16"
t24_l353: .asciz "rs_wn_5"
t24_l354: .asciz "rs_wn_4"
t24_l355: .asciz "rs_wn_0"
t24_l356: .asciz "rs_wn_1"
t24_l357: .asciz "rs_wd_0"
t24_l358: .asciz "rs_wd_4"
t24_l359: .asciz "rs_qc_0"
t24_l360: .asciz "rs_qc_2"
t24_l361: .asciz "rs_qc_3"
t24_l362: .asciz "rs_col_0"
t24_l363: .asciz "rs_col_3"
t24_l364: .asciz "rs_col_4"
t24_l365: .asciz "rs_col_8"
t24_l366: .asciz "rs_col_12"
t24_l367: .asciz "rs_col_15"
t24_l368: .asciz "rs_order"
t24_l369: .asciz "rs_order_neg"
t24_l370: .asciz "rs_tick_1"
t24_l371: .asciz "rs_tick_0"
t24_l372: .asciz "rs_src_0"
t24_l373: .asciz "rs_src_1"
t24_l374: .asciz "rs_src_10"
t24_l375: .asciz "rs_src_20"
t24_l376: .asciz "rs_src_5"
t24_l377: .asciz "rs_rail_0"
t24_l378: .asciz "rs_rail_1"
t24_l379: .asciz "rs_rail_5"
t24_l380: .asciz "rs_rail_6"
t24_l381: .asciz "rs_rail_15"
t24_l382: .asciz "rs_prs_0"
t24_l383: .asciz "rs_prs_1"
t24_l384: .asciz "rs_prs_2"
t24_l385: .asciz "rs_prs_3"
t24_l386: .asciz "rs_cond_0"
t24_l387: .asciz "rs_cond_1"
t24_l388: .asciz "rs_cond_2"
t24_l389: .asciz "rs_cond_3"
t24_l390: .asciz "rs_cond_9"
t24_l391: .asciz "rs_nand_00"
t24_l392: .asciz "rs_nand_10"
t24_l393: .asciz "rs_nand_11"
t24_l394: .asciz "rs_xor_00"
t24_l395: .asciz "rs_xor_11"
t24_l396: .asciz "rs_xor_10"
t24_l397: .asciz "rs_xor_01"
t24_l398: .asciz "rs_mux_0"
t24_l399: .asciz "rs_mux_1"
t24_l400: .asciz "rs_pfs_0"
t24_l401: .asciz "rs_pfs_15"
t24_l402: .asciz "rs_pfs_7"
t24_l403: .asciz "rs_ppl_1"
t24_l404: .asciz "rs_ppl_0a"
t24_l405: .asciz "rs_ppl_0b"
t24_l406: .asciz "rs_ppl_0c"
t24_l407: .asciz "rs_ppl_1b"
t24_l408: .asciz "rs_la_1"
t24_l409: .asciz "rs_la_0"
t24_l410: .asciz "rs_la_m1"
t24_l411: .asciz "rs_cr_0"
t24_l412: .asciz "rs_cr_15"
t24_l413: .asciz "rs_cr_1"
t24_l414: .asciz "rs_cr_8"
t24_l415: .asciz "an_prior_0"
t24_l416: .asciz "an_prior_1"
t24_l417: .asciz "an_prior_2"
t24_l418: .asciz "an_prior_10"
t24_l419: .asciz "an_rename_1"
t24_l420: .asciz "an_rename_0a"
t24_l421: .asciz "an_rename_0b"
t24_l422: .asciz "an_rep_2"
t24_l423: .asciz "an_rep_3"
t24_l424: .asciz "an_rep_0"
t24_l425: .asciz "an_rep_3b"
t24_l426: .asciz "an_dur_75"
t24_l427: .asciz "an_dur_100"
t24_l428: .asciz "an_dur_1"
t24_l429: .asciz "an_mat_25"
t24_l430: .asciz "an_mat_50"
t24_l431: .asciz "an_mat_1"
t24_l432: .asciz "an_ec_2"
t24_l433: .asciz "an_ec_7"
t24_l434: .asciz "an_ec_7b"
t24_l435: .asciz "an_ec_2b"
t24_l436: .asciz "an_em_100"
t24_l437: .asciz "an_em_200"
t24_l438: .asciz "an_em_400"
t24_l439: .asciz "an_em_800"
t24_l440: .asciz "an_em_100b"
t24_l441: .asciz "an_em_50"
t24_l442: .asciz "an_em_100c"
t24_l443: .asciz "an_max_0"
t24_l444: .asciz "an_max_5"
t24_l445: .asciz "an_max_6"
t24_l446: .asciz "an_max_7"
t24_l447: .asciz "an_max_11"
t24_l448: .asciz "an_max_19"
t24_l449: .asciz "an_max_20"
t24_l450: .asciz "an_max_99"
t24_l451: .asciz "an_rar_0"
t24_l452: .asciz "an_rar_14"
t24_l453: .asciz "an_rar_19"
t24_l454: .asciz "an_w_0"
t24_l455: .asciz "an_w_1"
t24_l456: .asciz "an_w_2"
t24_l457: .asciz "an_w_3"
t24_l458: .asciz "an_w_4"
t24_l459: .asciz "an_mask_0"
t24_l460: .asciz "an_mask_6"
t24_l461: .asciz "an_mask_9"
t24_l462: .asciz "an_mask_13"
t24_l463: .asciz "an_mask_16"
t24_l464: .asciz "an_mask_17"
t24_l465: .asciz "an_mask_99"
t24_l466: .asciz "an_comp_0"
t24_l467: .asciz "an_comp_1"
t24_l468: .asciz "an_comp_2"
t24_l469: .asciz "an_comp_3"
t24_l470: .asciz "an_comp_4"
t24_l471: .asciz "an_comp_5"
t24_l472: .asciz "an_comp_6"
t24_l473: .asciz "an_comp_7"
t24_l474: .asciz "an_comb_2"
t24_l475: .asciz "an_comb_6"
t24_l476: .asciz "an_comb_1"
t24_l477: .asciz "an_total_8"
t24_l478: .asciz "an_exp_0"
t24_l479: .asciz "an_exp_1"
t24_l480: .asciz "an_exp_2"
t24_l481: .asciz "an_exp_3"
t24_l482: .asciz "an_pen_1"
t24_l483: .asciz "an_pen_10"
t24_l484: .asciz "an_pen_0"
t24_l485: .asciz "xp_tot_0"
t24_l486: .asciz "xp_tot_16"
t24_l487: .asciz "xp_tot_17"
t24_l488: .asciz "xp_tot_31"
t24_l489: .asciz "xp_tot_32"
t24_l490: .asciz "xp_lv_0"
t24_l491: .asciz "xp_lv_351"
t24_l492: .asciz "xp_lv_352"
t24_l493: .asciz "xp_lv_388"
t24_l494: .asciz "xp_lv_389"
t24_l495: .asciz "xp_lv_1019"
t24_l496: .asciz "xp_lv_1628"
t24_l497: .asciz "xp_d_0"
t24_l498: .asciz "xp_d_15"
t24_l499: .asciz "xp_d_16"
t24_l500: .asciz "xp_d_30"
t24_l501: .asciz "xp_d_31"
t24_l502: .asciz "xp_d_32"
t24_l503: .asciz "gs_cost_0"
t24_l504: .asciz "gs_cost_2"
t24_l505: .asciz "gs_cost_3"
t24_l506: .asciz "gs_cost_39"
t24_l507: .asciz "gs_xp_0"
t24_l508: .asciz "gs_xp_6"
t24_l509: .asciz "gs_xp_5"
t24_l510: .asciz "gs_xp_0b"
t24_l511: .asciz "sm_1"
t24_l512: .asciz "sm_m1"
t24_l513: .asciz "an_cat_0"
t24_l514: .asciz "an_cat_1"
t24_l515: .asciz "an_cat_4"
t24_l516: .asciz "an_cat_5"
t24_l517: .asciz "an_cat_6"
t24_l518: .asciz "an_cat_7"
t24_l519: .asciz "an_lr_5"
t24_l520: .asciz "an_lr_1"
t24_l521: .asciz "an_lr_6"
t24_l522: .asciz "an_lr_0"

t24_pt_nearest15: .asciz "bio_nearest_15"
t24_pt_nearest0: .asciz "bio_nearest_0"
t24_pt_spline500: .asciz "tr_spline_500"
t24_pt_spline1000: .asciz "tr_spline_1000"
t24_pt_spline1500: .asciz "tr_spline_1500"
t24_pt_spline2500: .asciz "tr_spline_2500"
t24_pt_spline_neg: .asciz "tr_spline_neg"
t24_pt_spline_one: .asciz "tr_spline_one"
t24_pt_wander_ret: .asciz "ai_wander_ret"
t24_pt_wander_x: .asciz "ai_wander_x"
t24_pt_wander_z: .asciz "ai_wander_z"
t24_pt_kb_ret: .asciz "ai_kb_ret"
t24_pt_kb_x: .asciz "ai_kb_x"
t24_pt_kb_z: .asciz "ai_kb_z"
t24_pt_kb2_ret: .asciz "ai_kb2_ret"
t24_pt_kb2_x: .asciz "ai_kb2_x"
t24_pt_kb2_z: .asciz "ai_kb2_z"
.section .note.GNU-stack,"",@progbits

