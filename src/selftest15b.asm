.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 2 selftests: weather, stats, chest, features, redstone,
# mob, pathfind
# ---------------------------------------------------------------------------

.section .bss
.align 16
t15b_buf:      .skip 512
t15b_stackA:   .skip 64
t15b_stackB:   .skip 64
t15b_outstack: .skip 64
t15b_rg:       .skip 8
t15b_ireg:     .skip 8
t15b_weather:  .skip 8
t15b_weather2: .skip 8
t15b_stats:    .skip 8
t15b_stats2:   .skip 8
t15b_chest:    .skip 8
t15b_table:    .skip 8
t15b_mob:      .skip 8
t15b_mob2:     .skip 8
t15b_ent:      .skip 8
t15b_req:      .skip 64
t15b_path:     .skip 4096

.section .rodata
.align 8
b_d_1_5:  .double 1.5
b_d_3_5:  .double 3.5
b_d_5_5:  .double 5.5
b_d_6_5:  .double 6.5
b_d_30:   .double 30.0
b_d_64:   .double 64.0
b_d_4_9:  .double 4.9
b_d_6_1:  .double 6.1
b_d_1_1:  .double 1.1

b_item1: .asciz "stone"
b_item2: .asciz "dirt"
b_stat0: .asciz "mob_kills"
b_stat1: .asciz "deaths"
b_stat2: .asciz "no_such_stat"

n_wx_type:    .asciz "weather.initial.type"
n_wx_rain:    .asciz "weather.set.rain"
n_wx_thunder: .asciz "weather.set.thunder"
n_wx_int:     .asciz "weather.rain.intensity"
n_wx_dark:    .asciz "weather.sky.darken.rain"
n_wx_darkt:   .asciz "weather.sky.darken.thunder"
n_wx_expire:  .asciz "weather.rain.expire_flags"
n_wx_clear:   .asciz "weather.rain.expire_clear"
n_wx_lt:      .asciz "weather.thunder.lightning_flags"
n_wx_lc:      .asciz "weather.lightning.count"
n_wx_bad:     .asciz "weather.set.bad_type"
n_wx_rand:    .asciz "weather.rand.deterministic"

n_st_zero:    .asciz "stats.initial_zero"
n_st_set:     .asciz "stats.set.get"
n_st_clamp:   .asciz "stats.add.clamp_zero"
n_st_add:     .asciz "stats.add.value"
n_st_inc:     .asciz "stats.inc.value"
n_st_lookup0: .asciz "stats.index_of.mob_kills"
n_st_lookup1: .asciz "stats.index_of.deaths"
n_st_lookup2: .asciz "stats.index_of.missing"
n_st_badidx:  .asciz "stats.get.bad_index"
n_st_ser:     .asciz "stats.serialize.len"
n_st_magic:   .asciz "stats.serialize.magic"
n_st_de:      .asciz "stats.deserialize.value"
n_st_debad:   .asciz "stats.deserialize.short_reject"
n_st_demagic: .asciz "stats.deserialize.magic_reject"
n_st_reset:   .asciz "stats.reset.zero"

n_ch_empty0:  .asciz "chest.initial_empty"
n_ch_cnt27:   .asciz "chest.slot_count.27"
n_ch_add40:   .asciz "chest.add.moved40"
n_ch_empty1:  .asciz "chest.not_empty"
n_ch_rem10:   .asciz "chest.remove.10"
n_ch_out10:   .asciz "chest.remove.out_count"
n_ch_outid:   .asciz "chest.remove.out_item"
n_ch_rem30:   .asciz "chest.remove.remaining"
n_ch_empty2:  .asciz "chest.after_remove_empty"
n_ch_merge:   .asciz "chest.merge_split.moved"
n_ch_slot0:   .asciz "chest.merge_split.slot0"
n_ch_slot1:   .asciz "chest.merge_split.slot1"
n_ch_movep:   .asciz "chest.move_to_player.moved"
n_ch_invp:    .asciz "chest.move_to_player.inv_count"
n_ch_fromp:   .asciz "chest.add_from_slot.moved"
n_ch_frompc:  .asciz "chest.add_from_slot.inv_left"
n_ch_double:  .asciz "chest.slot_count.54"

n_ft_placed:  .asciz "features.tree.placed"
n_ft_log:     .asciz "features.tree.log_start"
n_ft_h:       .asciz "features.tree.height_range"
n_ft_leaf:    .asciz "features.tree.leaf"
n_ft_det:     .asciz "features.tree.deterministic"
n_ft_vein:    .asciz "features.vein.placed"
n_ft_veinb:   .asciz "features.vein.start_block"
n_ft_patch:   .asciz "features.patch.placed"

n_rs_src:     .asciz "redstone.source.power"
n_rs_pre:     .asciz "redstone.wire.before_update"
n_rs_upd:     .asciz "redstone.update.changes"
n_rs_w1:      .asciz "redstone.wire.power14"
n_rs_w2:      .asciz "redstone.wire.power13"
n_rs_w3:      .asciz "redstone.wire.power12"
n_rs_lamp:    .asciz "redstone.lamp.lit_block"
n_rs_lit:     .asciz "redstone.lamp.is_lit"
n_rs_clear:   .asciz "redstone.remove.changes"
n_rs_w0:      .asciz "redstone.wire.power0_after_remove"
n_rs_lamp0:   .asciz "redstone.lamp.unlit_block"
n_rs_torchw:  .asciz "redstone.torch.wire14"

n_mb_type:    .asciz "mob.type"
n_mb_hp:      .asciz "mob.health.initial"
n_mb_state0:  .asciz "mob.initial.idle"
n_mb_target:  .asciz "mob.set_target"
n_mb_reached: .asciz "mob.reached_target"
n_mb_finalx:  .asciz "mob.final_x_min"
n_mb_finalx2: .asciz "mob.final_x_max"
n_mb_idle:    .asciz "mob.after_reach.idle"
n_mb_dmg:     .asciz "mob.damage.5"
n_mb_dead:    .asciz "mob.damage.kill"
n_mb_isdead:  .asciz "mob.is_dead"
n_mb_deadtick:.asciz "mob.dead_no_tick"
n_mb_chase:   .asciz "mob.chase.in_sight"
n_mb_chase_s: .asciz "mob.chase.state"
n_mb_far:     .asciz "mob.chase.out_of_sight"

n_pf_flat:    .asciz "pathfind.flat.steps"
n_pf_flatgoal:.asciz "pathfind.flat.goal"
n_pf_wall:    .asciz "pathfind.wall.unreachable"
n_pf_step_n:  .asciz "pathfind.stepup.has_path"
n_pf_step_gx: .asciz "pathfind.stepup.goal_x"
n_pf_step_gy: .asciz "pathfind.stepup.goal_y"
n_pf_step_gz: .asciz "pathfind.stepup.goal_z"

.section .text

# t15b_fill_floor(rdi=world, esi=xmax, edx=zmax, ecx=y, r8d=state)
t15b_fill_floor:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12d, esi              # xmax
    mov     r13d, edx              # zmax
    mov     r14d, ecx              # y
    mov     r15d, r8d              # state
    xor     ebp, ebp               # x
.Ltff_x:
    cmp     ebp, r12d
    jg      .Ltff_done
    mov     dword ptr [rsp - 4], 0 # not used (keeps frame simple)
    push    rbp
    xor     ebp, ebp
.Ltff_z:
    cmp     ebp, r13d
    jg      .Ltff_z_done
    mov     rdi, rbx
    mov     esi, dword ptr [rsp]
    mov     edx, r14d
    mov     ecx, ebp
    mov     r8d, r15d
    call    world_set_block
    inc     ebp
    jmp     .Ltff_z
.Ltff_z_done:
    pop     rbp
    inc     ebp
    jmp     .Ltff_x
.Ltff_done:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global selftest15b_main
.type selftest15b_main, @function
selftest15b_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 96

# ======================= weather =======================
    mov     edi, 123
    call    weather_create
    mov     rbx, rax
    mov     rdi, rbx
    call    weather_type
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wx_type]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 3
    call    weather_set
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_wx_rain]
    call    rt_check_eq
    mov     rdi, rbx
    call    weather_type
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_wx_rain]
    call    rt_check_eq
    mov     rdi, rbx
    call    weather_intensity
    mov     edi, eax
    mov     esi, 1000
    lea     rdx, [rip + n_wx_int]
    call    rt_check_eq
    mov     rdi, rbx
    call    weather_sky_darken
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_wx_dark]
    call    rt_check_eq
    # tick 2 times -> still rain (remaining 1), flags 0
    mov     rdi, rbx
    call    weather_tick
    mov     rdi, rbx
    call    weather_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wx_expire]
    call    rt_check_eq
    mov     rdi, rbx
    call    weather_type
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_wx_expire]
    call    rt_check_eq
    # 3rd tick reaches 0, 4th tick expires -> clear, flags bit0
    mov     rdi, rbx
    call    weather_tick
    mov     rdi, rbx
    call    weather_tick
    and     eax, 1
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_wx_expire]
    call    rt_check_eq
    mov     rdi, rbx
    call    weather_type
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wx_clear]
    call    rt_check_eq
    # thunder
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 100
    call    weather_set
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_wx_thunder]
    call    rt_check_eq
    mov     rdi, rbx
    call    weather_sky_darken
    mov     edi, eax
    mov     esi, 8
    lea     rdx, [rip + n_wx_darkt]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    weather_set_lightning_timer
    mov     rdi, rbx
    call    weather_tick
    and     eax, 2
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_wx_lt]
    call    rt_check_eq
    mov     rdi, rbx
    call    weather_lightning_count
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_wx_lc]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, 10
    call    weather_set
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_wx_bad]
    call    rt_check_eq
    # deterministic rand streams
    mov     edi, 999
    call    weather_create
    mov     r12, rax
    mov     edi, 999
    call    weather_create
    mov     r13, rax
    mov     rdi, r12
    call    weather_rand
    mov     r14d, eax
    mov     rdi, r13
    call    weather_rand
    mov     edi, eax
    mov     esi, r14d
    lea     rdx, [rip + n_wx_rand]
    call    rt_check_eq
    mov     rdi, r12
    call    weather_rand
    mov     r14d, eax
    mov     rdi, r13
    call    weather_rand
    mov     edi, eax
    mov     esi, r14d
    lea     rdx, [rip + n_wx_rand]
    call    rt_check_eq
    mov     rdi, r12
    call    weather_rand
    mov     r14d, eax
    mov     rdi, r13
    call    weather_rand
    mov     edi, eax
    mov     esi, r14d
    lea     rdx, [rip + n_wx_rand]
    call    rt_check_eq

# ======================= stats =======================
    call    stats_create
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    call    stats_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_st_zero]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 5
    call    stats_set
    mov     rdi, rbx
    xor     esi, esi
    call    stats_get
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_st_set]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, -10
    call    stats_add
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_st_clamp]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 7
    call    stats_add
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + n_st_add]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    call    stats_inc
    mov     edi, eax
    mov     esi, 8
    lea     rdx, [rip + n_st_inc]
    call    rt_check_eq
    lea     rdi, [rip + b_stat0]
    call    stats_index_of
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_st_lookup0]
    call    rt_check_eq
    lea     rdi, [rip + b_stat1]
    call    stats_index_of
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_st_lookup1]
    call    rt_check_eq
    lea     rdi, [rip + b_stat2]
    call    stats_index_of
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_st_lookup2]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 32
    call    stats_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_st_badidx]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + t15b_buf]
    mov     edx, 512
    call    stats_serialize
    mov     edi, eax
    mov     esi, 140
    lea     rdx, [rip + n_st_ser]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15b_buf]
    mov     esi, 0x54415453
    lea     rdx, [rip + n_st_magic]
    call    rt_check_eq
    call    stats_create
    mov     r12, rax
    mov     rdi, r12
    lea     rsi, [rip + t15b_buf]
    mov     edx, 140
    call    stats_deserialize
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_st_de]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 3
    call    stats_get
    mov     edi, eax
    mov     esi, 8
    lea     rdx, [rip + n_st_de]
    call    rt_check_eq
    mov     rdi, r12
    lea     rsi, [rip + t15b_buf]
    mov     edx, 139
    call    stats_deserialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_st_debad]
    call    rt_check_eq
    mov     dword ptr [rip + t15b_buf], 0x54415454
    mov     rdi, r12
    lea     rsi, [rip + t15b_buf]
    mov     edx, 140
    call    stats_deserialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_st_demagic]
    call    rt_check_eq
    mov     rdi, r12
    call    stats_reset
    mov     rdi, r12
    mov     esi, 3
    call    stats_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_st_reset]
    call    rt_check_eq

# ======================= chest =======================
    call    item_registry_create
    mov     qword ptr [rip + t15b_ireg], rax
    mov     edi, 1
    lea     rsi, [rip + b_item1]
    mov     edx, 64
    xor     ecx, ecx
    xor     r8d, r8d
    xor     r9d, r9d
    call    item_type_create
    mov     rdi, qword ptr [rip + t15b_ireg]
    mov     rsi, rax
    call    item_register
    mov     edi, 2
    lea     rsi, [rip + b_item2]
    mov     edx, 64
    xor     ecx, ecx
    xor     r8d, r8d
    xor     r9d, r9d
    call    item_type_create
    mov     rdi, qword ptr [rip + t15b_ireg]
    mov     rsi, rax
    call    item_register
    xor     edi, edi
    call    chest_create
    mov     rbx, rax
    mov     rdi, rbx
    call    chest_slot_count
    mov     edi, eax
    mov     esi, 27
    lea     rdx, [rip + n_ch_cnt27]
    call    rt_check_eq
    mov     rdi, rbx
    call    chest_is_empty
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ch_empty0]
    call    rt_check_eq
    lea     rdi, [rip + t15b_stackA]
    mov     esi, 1
    mov     edx, 40
    xor     ecx, ecx
    call    item_stack_init
    mov     rdi, rbx
    lea     rsi, [rip + t15b_stackA]
    mov     rdx, qword ptr [rip + t15b_ireg]
    call    chest_add_stack
    mov     edi, eax
    mov     esi, 40
    lea     rdx, [rip + n_ch_add40]
    call    rt_check_eq
    mov     rdi, rbx
    call    chest_is_empty
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ch_empty1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 10
    lea     rcx, [rip + t15b_outstack]
    call    chest_remove_item
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + n_ch_rem10]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15b_outstack + 4]
    mov     esi, 10
    lea     rdx, [rip + n_ch_out10]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15b_outstack + 0]
    mov     esi, 1
    lea     rdx, [rip + n_ch_outid]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 30
    lea     rcx, [rip + t15b_outstack]
    call    chest_remove_item
    mov     edi, eax
    mov     esi, 30
    lea     rdx, [rip + n_ch_rem30]
    call    rt_check_eq
    mov     rdi, rbx
    call    chest_is_empty
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ch_empty2]
    call    rt_check_eq
    # merge/split: add 50 item1 then 20 item1 -> slot0=64, slot1=6
    lea     rdi, [rip + t15b_stackA]
    mov     esi, 1
    mov     edx, 50
    xor     ecx, ecx
    call    item_stack_init
    mov     rdi, rbx
    lea     rsi, [rip + t15b_stackA]
    mov     rdx, qword ptr [rip + t15b_ireg]
    call    chest_add_stack
    lea     rdi, [rip + t15b_stackB]
    mov     esi, 1
    mov     edx, 20
    xor     ecx, ecx
    call    item_stack_init
    mov     rdi, rbx
    lea     rsi, [rip + t15b_stackB]
    mov     rdx, qword ptr [rip + t15b_ireg]
    call    chest_add_stack
    mov     edi, eax
    mov     esi, 20
    lea     rdx, [rip + n_ch_merge]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    chest_slot_ptr
    mov     edi, dword ptr [rax + 4]
    mov     esi, 64
    lea     rdx, [rip + n_ch_slot0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    chest_slot_ptr
    mov     edi, dword ptr [rax + 4]
    mov     esi, 6
    lea     rdx, [rip + n_ch_slot1]
    call    rt_check_eq
    # move slot 0 to player inventory
    mov     edi, 1
    mov     esi, 1
    mov     edx, 0x3333
    mov     ecx, 0x4444
    movsd   xmm0, qword ptr [rip + b_d_1_5]
    movsd   xmm1, qword ptr [rip + b_d_64]
    movsd   xmm2, qword ptr [rip + b_d_1_5]
    call    player_create
    mov     r12, rax
    mov     rdi, r12
    call    player_get_inventory
    mov     r13, rax
    mov     rdi, rbx
    xor     esi, esi
    mov     rdx, r13
    mov     rcx, qword ptr [rip + t15b_ireg]
    call    chest_move_to_player
    mov     edi, eax
    mov     esi, 64
    lea     rdx, [rip + n_ch_movep]
    call    rt_check_eq
    mov     rdi, r13
    mov     esi, 1
    call    inventory_count_item
    mov     edi, eax
    mov     esi, 64
    lea     rdx, [rip + n_ch_invp]
    call    rt_check_eq
    # put 5 item2 in inventory slot 9, add from slot to chest
    mov     rdi, r13
    mov     esi, 9
    call    inventory_slot_ptr
    mov     rdi, rax
    mov     esi, 2
    mov     edx, 5
    xor     ecx, ecx
    call    item_stack_init
    mov     rdi, rbx
    mov     rsi, r13
    mov     edx, 9
    mov     rcx, qword ptr [rip + t15b_ireg]
    call    chest_add_from_slot
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_ch_fromp]
    call    rt_check_eq
    mov     rdi, r13
    mov     esi, 2
    call    inventory_count_item
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ch_frompc]
    call    rt_check_eq
    mov     edi, 54
    call    chest_create
    mov     rdi, rax
    call    chest_slot_count
    mov     edi, eax
    mov     esi, 54
    lea     rdx, [rip + n_ch_double]
    call    rt_check_eq

# ======================= features =======================
    mov     edi, 9000
    call    world_create
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 5
    mov     r8d, 42
    call    feature_generate_tree
    mov     r12d, eax
    test    eax, eax
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ft_placed]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 5
    call    world_get_block
    mov     edi, eax
    mov     esi, 300
    lea     rdx, [rip + n_ft_log]
    call    rt_check_eq
    # measure trunk height
    xor     r13d, r13d
.Lft_h:
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, 64
    add     edx, r13d
    mov     ecx, 5
    call    world_get_block
    cmp     eax, 300
    jne     .Lft_h_done
    inc     r13d
    jmp     .Lft_h
.Lft_h_done:
    cmp     r13d, 4
    setge   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ft_h]
    call    rt_check_eq
    cmp     r13d, 6
    setle   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ft_h]
    call    rt_check_eq
    # leaf at (6, 64+h-1, 5)
    mov     rdi, rbx
    mov     esi, 6
    mov     edx, 64
    add     edx, r13d
    dec     edx
    mov     ecx, 5
    call    world_get_block
    mov     edi, eax
    mov     esi, 301
    lea     rdx, [rip + n_ft_leaf]
    call    rt_check_eq
    # deterministic tree in second world
    mov     edi, 9001
    call    world_create
    mov     r14, rax
    mov     rdi, r14
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    mov     rdi, r14
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 5
    mov     r8d, 42
    call    feature_generate_tree
    mov     edi, eax
    mov     esi, r12d
    lea     rdx, [rip + n_ft_det]
    call    rt_check_eq
    # vein
    mov     rdi, rbx
    mov     esi, 8
    mov     edx, 64
    mov     ecx, 8
    mov     r8d, 310
    mov     r9d, 77
    mov     eax, 20
    push    rax
    call    feature_generate_vein
    add     rsp, 8
    mov     r12d, eax
    test    eax, eax
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ft_vein]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 8
    mov     edx, 64
    mov     ecx, 8
    call    world_get_block
    mov     edi, eax
    mov     esi, 310
    lea     rdx, [rip + n_ft_veinb]
    call    rt_check_eq
    # patch: radius 4, count 10
    mov     rdi, rbx
    mov     esi, 8
    mov     edx, 70
    mov     ecx, 8
    mov     r8d, 311
    mov     r9d, 5
    mov     eax, 10
    push    rax
    mov     eax, 4
    push    rax
    call    feature_scatter_patch
    add     rsp, 16
    test    eax, eax
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ft_patch]
    call    rt_check_eq

# ======================= redstone =======================
    mov     edi, 7000
    call    world_create
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 64
    mov     ecx, 2
    mov     r8d, 1
    call    redstone_set_source
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 2
    call    redstone_place_wire
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 64
    mov     ecx, 2
    call    redstone_place_wire
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 2
    call    redstone_place_wire
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 64
    mov     ecx, 3
    call    redstone_place_lamp
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 64
    mov     ecx, 2
    call    redstone_power_at
    mov     edi, eax
    mov     esi, 15
    lea     rdx, [rip + n_rs_src]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 2
    call    redstone_power_at
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rs_pre]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 64
    mov     ecx, 2
    mov     r8d, 3
    call    redstone_update
    test    eax, eax
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_rs_upd]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 2
    call    redstone_power_at
    mov     edi, eax
    mov     esi, 14
    lea     rdx, [rip + n_rs_w1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 64
    mov     ecx, 2
    call    redstone_power_at
    mov     edi, eax
    mov     esi, 13
    lea     rdx, [rip + n_rs_w2]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 2
    call    redstone_power_at
    mov     edi, eax
    mov     esi, 12
    lea     rdx, [rip + n_rs_w3]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 64
    mov     ecx, 3
    call    world_get_block
    mov     r14d, eax
    mov     edi, eax
    mov     esi, 2201
    lea     rdx, [rip + n_rs_lamp]
    call    rt_check_eq
    mov     edi, r14d
    call    redstone_is_lit
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_rs_lit]
    call    rt_check_eq
    # remove source
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 64
    mov     ecx, 2
    xor     r8d, r8d
    call    redstone_set_source
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 64
    mov     ecx, 2
    mov     r8d, 3
    call    redstone_update
    test    eax, eax
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_rs_clear]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 2
    call    redstone_power_at
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rs_w0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 64
    mov     ecx, 3
    call    world_get_block
    mov     edi, eax
    mov     esi, 2200
    lea     rdx, [rip + n_rs_lamp0]
    call    rt_check_eq
    # torch source at (1,64,2), wire at (2,64,2) -> 14
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 64
    mov     ecx, 2
    mov     r8d, 2
    call    redstone_set_source
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 64
    mov     ecx, 2
    call    redstone_place_wire
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 64
    mov     ecx, 2
    mov     r8d, 2
    call    redstone_update
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 64
    mov     ecx, 2
    call    redstone_power_at
    mov     edi, eax
    mov     esi, 14
    lea     rdx, [rip + n_rs_torchw]
    call    rt_check_eq

# ======================= mob =======================
    call    bb_builtin_table
    mov     qword ptr [rip + t15b_table], rax
    mov     edi, 8000
    call    world_create
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    # floor stone y=63 x=0..12 z=0..4
    mov     rdi, rbx
    mov     esi, 12
    mov     edx, 4
    mov     ecx, 63
    mov     r8d, 1
    call    t15b_fill_floor
    mov     edi, 10
    xor     esi, esi                # zombie
    mov     rdx, 1
    mov     rcx, 2
    movsd   xmm0, qword ptr [rip + b_d_1_5]
    movsd   xmm1, qword ptr [rip + b_d_64]
    movsd   xmm2, qword ptr [rip + b_d_1_5]
    call    mob_create
    mov     qword ptr [rip + t15b_mob], rax
    mov     r12, rax
    mov     rdi, r12
    call    mob_health
    mov     edi, eax
    mov     esi, 20
    lea     rdx, [rip + n_mb_hp]
    call    rt_check_eq
    mov     rdi, r12
    call    mob_ai_state
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_mb_state0]
    call    rt_check_eq
    mov     rdi, r12
    movsd   xmm0, qword ptr [rip + b_d_5_5]
    movsd   xmm1, qword ptr [rip + b_d_64]
    movsd   xmm2, qword ptr [rip + b_d_1_5]
    call    mob_set_target
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_mb_target]
    call    rt_check_eq
    xor     r14d, r14d
    mov     r15d, 30
.Lmb_loop:
    mov     rdi, r12
    mov     rsi, rbx
    mov     rdx, qword ptr [rip + t15b_table]
    call    mob_tick
    cmp     eax, 2
    jne     .Lmb_noreach
    mov     r14d, 1
.Lmb_noreach:
    dec     r15d
    jnz     .Lmb_loop
    mov     edi, r14d
    mov     esi, 1
    lea     rdx, [rip + n_mb_reached]
    call    rt_check_eq
    mov     rdi, r12
    call    mob_ai_state
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_mb_idle]
    call    rt_check_eq
    mov     rdi, r12
    call    mob_entity
    movsd   xmm0, qword ptr [rax + 24]
    ucomisd xmm0, qword ptr [rip + b_d_4_9]
    seta    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_mb_finalx]
    call    rt_check_eq
    mov     rdi, r12
    call    mob_entity
    movsd   xmm0, qword ptr [rax + 24]
    ucomisd xmm0, qword ptr [rip + b_d_6_1]
    setbe   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_mb_finalx2]
    call    rt_check_eq
    # damage
    mov     rdi, r12
    mov     esi, 5
    call    mob_damage
    mov     edi, eax
    mov     esi, 15
    lea     rdx, [rip + n_mb_dmg]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 20
    call    mob_damage
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_mb_dead]
    call    rt_check_eq
    mov     rdi, r12
    call    mob_is_dead
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_mb_isdead]
    call    rt_check_eq
    mov     rdi, r12
    mov     rsi, rbx
    mov     rdx, qword ptr [rip + t15b_table]
    call    mob_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_mb_deadtick]
    call    rt_check_eq
    # chase in sight
    mov     edi, 11
    mov     esi, 1
    mov     rdx, 3
    mov     rcx, 4
    movsd   xmm0, qword ptr [rip + b_d_1_5]
    movsd   xmm1, qword ptr [rip + b_d_64]
    movsd   xmm2, qword ptr [rip + b_d_3_5]
    call    mob_create
    mov     r12, rax
    mov     edi, 99
    mov     esi, 1
    xor     edx, edx
    xor     ecx, ecx
    movsd   xmm0, qword ptr [rip + b_d_6_5]
    movsd   xmm1, qword ptr [rip + b_d_64]
    movsd   xmm2, qword ptr [rip + b_d_3_5]
    call    entity_create
    mov     r13, rax
    mov     rdi, r12
    mov     rsi, r13
    call    mob_chase_entity
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_mb_chase]
    call    rt_check_eq
    mov     rdi, r12
    call    mob_ai_state
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_mb_chase_s]
    call    rt_check_eq
    mov     rdi, r12
    call    mob_clear_target
    mov     edi, 100
    mov     esi, 1
    xor     edx, edx
    xor     ecx, ecx
    movsd   xmm0, qword ptr [rip + b_d_30]
    movsd   xmm1, qword ptr [rip + b_d_64]
    movsd   xmm2, qword ptr [rip + b_d_3_5]
    call    entity_create
    mov     r13, rax
    mov     rdi, r12
    mov     rsi, r13
    call    mob_chase_entity
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_mb_far]
    call    rt_check_eq

# ======================= pathfind =======================
    # flat path
    mov     edi, 8500
    call    world_create
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    mov     rdi, rbx
    mov     esi, 10
    mov     edx, 4
    mov     ecx, 63
    mov     r8d, 1
    call    t15b_fill_floor
    mov     dword ptr [rip + t15b_req + 0], 1
    mov     dword ptr [rip + t15b_req + 4], 64
    mov     dword ptr [rip + t15b_req + 8], 1
    mov     dword ptr [rip + t15b_req + 12], 5
    mov     dword ptr [rip + t15b_req + 16], 64
    mov     dword ptr [rip + t15b_req + 20], 1
    mov     rdi, rbx
    mov     rsi, qword ptr [rip + t15b_table]
    lea     rdx, [rip + t15b_req]
    lea     rcx, [rip + t15b_path]
    call    pathfind_find
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_pf_flat]
    call    rt_check_eq
    # last waypoint = (5,64,1) at offset 3*16
    mov     edi, dword ptr [rip + t15b_path + 48]
    mov     esi, 5
    lea     rdx, [rip + n_pf_flatgoal]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15b_path + 52]
    mov     esi, 64
    lea     rdx, [rip + n_pf_flatgoal]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15b_path + 56]
    mov     esi, 1
    lea     rdx, [rip + n_pf_flatgoal]
    call    rt_check_eq

    # wall impossible: floor x0..8 z0..4, wall x=3 y=64..67 z0..4
    mov     edi, 8501
    call    world_create
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    mov     rdi, rbx
    mov     esi, 8
    mov     edx, 4
    mov     ecx, 63
    mov     r8d, 1
    call    t15b_fill_floor
    xor     r12d, r12d             # y 64..67
.Lpf_wy:
    cmp     r12d, 4
    jae     .Lpf_wall_done
    xor     r13d, r13d             # z 0..4
.Lpf_wz:
    cmp     r13d, 4
    ja      .Lpf_wy_next
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 64
    add     edx, r12d
    mov     ecx, r13d
    mov     r8d, 1
    call    world_set_block
    inc     r13d
    jmp     .Lpf_wz
.Lpf_wy_next:
    inc     r12d
    jmp     .Lpf_wy
.Lpf_wall_done:
    mov     dword ptr [rip + t15b_req + 0], 0
    mov     dword ptr [rip + t15b_req + 4], 64
    mov     dword ptr [rip + t15b_req + 8], 1
    mov     dword ptr [rip + t15b_req + 12], 5
    mov     dword ptr [rip + t15b_req + 16], 64
    mov     dword ptr [rip + t15b_req + 20], 1
    mov     rdi, rbx
    mov     rsi, qword ptr [rip + t15b_table]
    lea     rdx, [rip + t15b_req]
    lea     rcx, [rip + t15b_path]
    call    pathfind_find
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_pf_wall]
    call    rt_check_eq

    # step-up: floor x0..8 z0..4; barrier x=2 y=64 z0..4; goal pillar x=4 y=64 z=2
    mov     edi, 8502
    call    world_create
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    mov     rdi, rbx
    mov     esi, 8
    mov     edx, 4
    mov     ecx, 63
    mov     r8d, 1
    call    t15b_fill_floor
    xor     r13d, r13d
.Lpf_by:
    cmp     r13d, 4
    ja      .Lpf_bar_done
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 64
    mov     ecx, r13d
    mov     r8d, 1
    call    world_set_block
    inc     r13d
    jmp     .Lpf_by
.Lpf_bar_done:
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 64
    mov     ecx, 2
    mov     r8d, 1
    call    world_set_block
    mov     dword ptr [rip + t15b_req + 0], 0
    mov     dword ptr [rip + t15b_req + 4], 64
    mov     dword ptr [rip + t15b_req + 8], 2
    mov     dword ptr [rip + t15b_req + 12], 4
    mov     dword ptr [rip + t15b_req + 16], 65
    mov     dword ptr [rip + t15b_req + 20], 2
    mov     rdi, rbx
    mov     rsi, qword ptr [rip + t15b_table]
    lea     rdx, [rip + t15b_req]
    lea     rcx, [rip + t15b_path]
    call    pathfind_find
    mov     r12d, eax
    test    eax, eax
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pf_step_n]
    call    rt_check_eq
    # last waypoint = (4,65,2) at offset (count-1)*16
    test    r12d, r12d
    jle     .Lpf_step_skip
    dec     r12d
    shl     r12d, 4
    lea     r13, [rip + t15b_path]
    mov     edi, dword ptr [r13 + r12 + 0]
    mov     esi, 4
    lea     rdx, [rip + n_pf_step_gx]
    call    rt_check_eq
    mov     edi, dword ptr [r13 + r12 + 4]
    mov     esi, 65
    lea     rdx, [rip + n_pf_step_gy]
    call    rt_check_eq
    mov     edi, dword ptr [r13 + r12 + 8]
    mov     esi, 2
    lea     rdx, [rip + n_pf_step_gz]
    call    rt_check_eq
.Lpf_step_skip:

    add     rsp, 96
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
