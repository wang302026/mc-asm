.intel_syntax noprefix

# Slice 20 self-test: inventory_grid + client_frame

.section .bss
.align 16
t20f_grid:    .skip 288
t20f_recipe:  .skip 64
t20f_stack:   .skip 32
t20f_reg:     .skip 8
t20f_world:   .skip 8
t20f_table:   .skip 8
t20f_player:  .skip 8
t20f_out2:    .skip 8
t20f_input:   .skip 64
t20f_client:  .skip 768
t20f_fb:      .skip 96 * 72 * 4
t20f_zb:      .skip 96 * 72 * 4
t20f_tmp_zeroed: .skip 768

.section .rodata
.align 16
t20f_abs:
    .quad 0x7fffffffffffffff
    .quad 0x7fffffffffffffff
.align 8
t20f_eps:      .double 0.0005
t20f_zero:     .double 0.0
t20f_one:      .double 1.0
t20f_2:        .double 2.0
t20f_3:        .double 3.0
t20f_4:        .double 4.0
t20f_5:        .double 5.0
t20f_8:        .double 8.0
t20f_25:       .double 25.0
t20f_30:       .double 30.0
t20f_71:       .double 71.0
t20f_72:       .double 72.0
t20f_180:      .double 180.0
t20f_1815:     .double 181.5
t20f_2575:     .double 25.75
t20f_7262:     .double 72.62
t20f_aspect:   .double 1.3333333333333333
t20f_aspect2:  .double 1.3333333333333335
t20f_half:     .double 0.5
t20f_3p0:      .double 3.0

t20f_pat_log:     .long 1,0,0,0,0,0,0,0,0
t20f_pat_sticks:  .long 5,5,0,0,0,0,0,0,0
t20f_pat_table:   .long 5,5,5,5,0,0,0,0,0
t20f_pat_torch:   .long 9,102,0,0,0,0,0,0,0

n20f_reg_create:   .asciz "craft.registry.create.nonnull"
n20f_add0:         .asciz "craft.add.recipe0"
n20f_add1:         .asciz "craft.add.recipe1"
n20f_add2:         .asciz "craft.add.recipe2"
n20f_add3:         .asciz "craft.add.recipe3"
n20f_add_bad:      .asciz "craft.add.invalid.-1"
n20f_reg_count:    .asciz "craft.registry.count.4"
n20f_reg_at0:      .asciz "craft.registry.at0.nonnull"
n20f_reg_at4:      .asciz "craft.registry.at4.null"
n20f_reg_atneg:    .asciz "craft.registry.atneg.null"
n20f_grid_init:    .asciz "craft.grid.init.returns1"
n20f_grid_count0:  .asciz "craft.grid.count0"
n20f_grid_total0:  .asciz "craft.grid.total0"
n20f_grid_set_ok:  .asciz "craft.grid.set.log.ok"
n20f_grid_count1:  .asciz "craft.grid.count1"
n20f_grid_total1:  .asciz "craft.grid.total1"
n20f_grid_slot_item:.asciz "craft.grid.slot.item1"
n20f_bounds_minx:  .asciz "craft.grid.bounds.minx1"
n20f_bounds_miny:  .asciz "craft.grid.bounds.miny1"
n20f_bounds_w:     .asciz "craft.grid.bounds.width1"
n20f_bounds_h:     .asciz "craft.grid.bounds.height1"
n20f_bounds_any:   .asciz "craft.grid.bounds.any1"
n20f_match_log:    .asciz "craft.match.log.recipe0"
n20f_match_out:    .asciz "craft.match.out.recipe.item5"
n20f_can1:         .asciz "craft.can_craft.true1"
n20f_craft_log:    .asciz "craft.craft.log.recipe0"
n20f_out_stack_item:.asciz "craft.out.item5"
n20f_out_stack_cnt:.asciz "craft.out.count4"
n20f_out_stack_dmg:.asciz "craft.out.damage0"
n20f_grid_after:   .asciz "craft.grid.empty.after.log"
n20f_can0:         .asciz "craft.can_craft.false0"
n20f_sticks_match: .asciz "craft.match.sticks.recipe1"
n20f_sticks_craft: .asciz "craft.craft.sticks.recipe1"
n20f_out_sticks:   .asciz "craft.out.sticks.item102"
n20f_out_sticks4:  .asciz "craft.out.sticks.count4"
n20f_table_2x2m:   .asciz "craft.match.table.offset.center.recipe2"
n20f_table_2x2c:   .asciz "craft.craft.table.offset.center"
n20f_out_table:    .asciz "craft.out.table.item103"
n20f_out_table1:   .asciz "craft.out.table.count1"
n20f_torch_m:      .asciz "craft.match.torch.offset.recipe3"
n20f_torch_c:      .asciz "craft.craft.torch.recipe3"
n20f_out_torch:    .asciz "craft.out.torch.item104"
n20f_torch_gridcnt:.asciz "craft.grid.empty.after.torch"
n20f_multi_set0:   .asciz "craft.grid.multi.set0"
n20f_multi_set1:   .asciz "craft.grid.multi.set1"
n20f_multi_c1:     .asciz "craft.craft.sticks.multi1"
n20f_multi_cnt0:   .asciz "craft.grid.slot0.count2"
n20f_multi_cnt1:   .asciz "craft.grid.slot1.cleared"
n20f_multi_count1: .asciz "craft.grid.count1.after.consume"
n20f_multi_total2: .asciz "craft.grid.total2.after.consume"
n20f_multi_c2:     .asciz "craft.craft.sticks.multi2"
n20f_multi_c3:     .asciz "craft.craft.sticks.multi3"
n20f_multi_c4:     .asciz "craft.craft.sticks.multi4.fails"
n20f_set_badidx:   .asciz "craft.grid.set.idx9.0"
n20f_set_badnull:  .asciz "craft.grid.set.null.0"
n20f_damage:       .asciz "craft.grid.set.damage13"
n20f_bounds_null:  .asciz "craft.grid.bounds.null.0"

n20f_world_ok:     .asciz "client.world.created"
n20f_table_ok:     .asciz "client.table.created"
n20f_player_ok:    .asciz "client.player.created"
n20f_input_init:   .asciz "client.input.init"
n20f_client_init:  .asciz "client.init.returns1"
n20f_cam_x:        .asciz "client.camera.x.8"
n20f_cam_y:        .asciz "client.camera.eye.y.72.62"
n20f_cam_z:        .asciz "client.camera.z.30"
n20f_cam_yaw:      .asciz "client.camera.yaw.180"
n20f_cam_pitch:    .asciz "client.camera.pitch.25"
n20f_cam_aspect:   .asciz "client.camera.aspect.4.3"
n20f_cam_ptr_null: .asciz "client.camera_ptr.nonnull"
n20f_frames0:      .asciz "client.frames.init0"
n20f_quads0:       .asciz "client.quads.init0"
n20f_apply:        .asciz "client.apply_input.returns1"
n20f_yaw_after:    .asciz "client.player.yaw.181.5"
n20f_pitch_after:  .asciz "client.player.pitch.25.75"
n20f_mouse_consumed:.asciz "client.mouse.deltas.consumed"
n20f_sync:         .asciz "client.sync_camera.returns1"
n20f_cam_yaw2:     .asciz "client.camera.yaw.181.5"
n20f_cam_pitch2:   .asciz "client.camera.pitch.25.75"
n20f_reset_rot:    .asciz "client.reset.rotation.returns1"
n20f_day_set:      .asciz "client.set_day_time.6000"
n20f_radius_set:   .asciz "client.set_radius.1"
n20f_render_ok:    .asciz "client.render.quads.ge20"
n20f_render_stats: .asciz "client.render.last_quads.matches"
n20f_render_tris:  .asciz "client.render.triangles.ge40"
n20f_render_center: .asciz "client.render.center.not.sky"
n20f_render_pixels: .asciz "client.render.nonzero.pixels.gt100"
n20f_step:         .asciz "client.frame_step.quads.ge20"
n20f_step_frames:  .asciz "client.frame_count.1"
n20f_step_quads:   .asciz "client.frame_step.last_quads.matches"
n20f_resize:       .asciz "client.resize.96x72.returns1"
n20f_resize_w:     .asciz "client.resize.width96"
n20f_resize_h:     .asciz "client.resize.height72"
n20f_resize_asp:   .asciz "client.resize.camera.aspect"
n20f_resize_back:  .asciz "client.resize.back.returns1"
n20f_resize_bw:    .asciz "client.resize.back.width64"
n20f_sens1:        .asciz "client.sens.0.5.returns1"
n20f_sens0:        .asciz "client.sens.0.returns0"
n20f_sens3:        .asciz "client.sens.3.returns0"
n20f_night_set:    .asciz "client.set_day_time.18000"
n20f_night_render: .asciz "client.night.render.ge20"
n20f_night_sky:    .asciz "client.night.sky.top.0x000000"
n20f_init_null:    .asciz "client.init.null.0"
n20f_init_badw:    .asciz "client.init.width0.0"
n20f_apply_null:   .asciz "client.apply_input.null.-1"
n20f_render_null:  .asciz "client.render.null.-1"
n20f_render_zero:  .asciz "client.render.zeroed.-1"
n20f_step_null:    .asciz "client.frame_step.null.-1"
n20f_sync_null:    .asciz "client.sync_camera.null.0"
n20f_resize_null:  .asciz "client.resize.null.0"
n20f_day_null:     .asciz "client.set_day_time.null.0"
n20f_radius_hi:    .asciz "client.set_radius.17.0"
n20f_radius_neg:   .asciz "client.set_radius.neg.0"
n20f_frames_null:  .asciz "client.frame_count.null.0"
n20f_quads_null:   .asciz "client.last_quads.null.0"
n20f_tris_null:    .asciz "client.last_triangles.null.0"

.macro C20F reg, val, lbl
    mov     rdi, \reg
    mov     rsi, \val
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro C32F reg, val, lbl
    mov     edi, \reg
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t20f_eq32
.endm

.macro GE64F reg, val, lbl
    mov     rdi, \reg
    mov     rsi, \val
    lea     rdx, [rip + \lbl]
    call    t20f_ge64
.endm

.macro GE32F reg, val, lbl
    mov     edi, \reg
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t20f_ge32
.endm

.macro NEAR20F xmmreg, constlbl, lbl
    movapd  xmm1, \xmmreg
    subsd   xmm1, qword ptr [rip + \constlbl]
    andpd   xmm1, xmmword ptr [rip + t20f_abs]
    movq    rdi, xmm1
    mov     rsi, qword ptr [rip + t20f_eps]
    lea     rdx, [rip + \lbl]
    call    t20f_le
.endm

.macro SETBLKF x, y, z, st
    mov     rdi, qword ptr [rip + t20f_world]
    mov     esi, \x
    mov     edx, \y
    mov     ecx, \z
    mov     r8d, \st
    call    world_set_block
.endm

.section .text

.type t20f_eq32, @function
t20f_eq32:
    cmp     edi, esi
    sete    dil
    movzx   edi, dil
    mov     esi, 1
    sub     rsp, 8
    call    rt_check_eq
    add     rsp, 8
    ret

.type t20f_ge32, @function
t20f_ge32:
    cmp     edi, esi
    setge   dil
    movzx   edi, dil
    mov     esi, 1
    sub     rsp, 8
    call    rt_check_eq
    add     rsp, 8
    ret

.type t20f_ge64, @function
t20f_ge64:
    cmp     rdi, rsi
    setge   al
    movzx   edi, al
    mov     esi, 1
    sub     rsp, 8
    call    rt_check_eq
    add     rsp, 8
    ret

.type t20f_le, @function
t20f_le:
    movq    xmm0, rdi
    movq    xmm1, rsi
    ucomisd xmm0, xmm1
    setbe   al
    movzx   edi, al
    mov     esi, 1
    sub     rsp, 8
    call    rt_check_eq
    add     rsp, 8
    ret

# eax = count of nonzero dwords in rdi[0..esi-1]
.type t20f_count_nonzero, @function
t20f_count_nonzero:
    xor     eax, eax
    xor     ecx, ecx
.Ltfcn_loop:
    cmp     ecx, esi
    jge     .Ltfcn_done
    cmp     dword ptr [rdi + rcx*4], 0
    je      .Ltfcn_next
    inc     eax
.Ltfcn_next:
    inc     ecx
    jmp     .Ltfcn_loop
.Ltfcn_done:
    ret

.global selftest20f_main
.type selftest20f_main, @function
selftest20f_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24

    # ================= inventory_grid =================
    call    craft_registry_create
    test    rax, rax
    setne   al
    movzx   eax, al
    C20F    rax, 1, n20f_reg_create
    call    craft_registry_create
    mov     qword ptr [rip + t20f_reg], rax
    mov     rbx, rax                    # reg

    mov     rdi, rbx
    lea     rsi, [rip + t20f_pat_log]
    mov     edx, 1
    mov     ecx, 1
    mov     r8d, 5
    mov     r9d, 4
    call    craft_registry_add
    C20F    rax, 0, n20f_add0
    mov     rdi, rbx
    lea     rsi, [rip + t20f_pat_sticks]
    mov     edx, 2
    mov     ecx, 1
    mov     r8d, 102
    mov     r9d, 4
    call    craft_registry_add
    C20F    rax, 1, n20f_add1
    mov     rdi, rbx
    lea     rsi, [rip + t20f_pat_table]
    mov     edx, 2
    mov     ecx, 2
    mov     r8d, 103
    mov     r9d, 1
    call    craft_registry_add
    C20F    rax, 2, n20f_add2
    mov     rdi, rbx
    lea     rsi, [rip + t20f_pat_torch]
    mov     edx, 1
    mov     ecx, 2
    mov     r8d, 104
    mov     r9d, 4
    call    craft_registry_add
    C20F    rax, 3, n20f_add3
    # invalid recipe width 0
    mov     rdi, rbx
    lea     rsi, [rip + t20f_pat_log]
    xor     edx, edx
    mov     ecx, 1
    mov     r8d, 5
    mov     r9d, 4
    call    craft_registry_add
    C20F    rax, -1, n20f_add_bad
    mov     rdi, rbx
    call    craft_registry_count
    C20F    rax, 4, n20f_reg_count
    mov     rdi, rbx
    xor     esi, esi
    call    craft_registry_at
    test    rax, rax
    setne   al
    movzx   eax, al
    C20F    rax, 1, n20f_reg_at0
    mov     rdi, rbx
    mov     esi, 4
    call    craft_registry_at
    C20F    rax, 0, n20f_reg_at4
    mov     rdi, rbx
    mov     esi, -1
    call    craft_registry_at
    C20F    rax, 0, n20f_reg_atneg

    lea     rdi, [rip + t20f_grid]
    call    craft_grid_init
    C20F    rax, 1, n20f_grid_init
    lea     rdi, [rip + t20f_grid]
    call    craft_grid_count
    C20F    rax, 0, n20f_grid_count0
    lea     rdi, [rip + t20f_grid]
    call    craft_grid_total
    C20F    rax, 0, n20f_grid_total0

    # put one log in center slot 4
    lea     rdi, [rip + t20f_grid]
    mov     esi, 4
    mov     edx, 1
    mov     ecx, 1
    xor     r8d, r8d
    call    craft_grid_set
    C20F    rax, 1, n20f_grid_set_ok
    lea     rdi, [rip + t20f_grid]
    call    craft_grid_count
    C20F    rax, 1, n20f_grid_count1
    lea     rdi, [rip + t20f_grid]
    call    craft_grid_total
    C20F    rax, 1, n20f_grid_total1
    lea     rdi, [rip + t20f_grid]
    mov     esi, 4
    call    craft_grid_slot
    mov     rdi, rax
    call    item_stack_get_item
    C20F    rax, 1, n20f_grid_slot_item
    lea     rdi, [rip + t20f_grid]
    lea     rsi, [rip + t20f_recipe]    # reuse as bounds temp
    call    craft_grid_bounds
    C20F    rax, 1, n20f_bounds_any
    mov     eax, dword ptr [rip + t20f_recipe + 0]
    C32F    eax, 1, n20f_bounds_minx
    mov     eax, dword ptr [rip + t20f_recipe + 4]
    C32F    eax, 1, n20f_bounds_miny
    mov     eax, dword ptr [rip + t20f_recipe + 8]
    C32F    eax, 1, n20f_bounds_w
    mov     eax, dword ptr [rip + t20f_recipe + 12]
    C32F    eax, 1, n20f_bounds_h

    mov     rdi, rbx
    lea     rsi, [rip + t20f_grid]
    lea     rdx, [rip + t20f_recipe]
    call    craft_registry_match
    C20F    rax, 0, n20f_match_log
    mov     eax, dword ptr [rip + t20f_recipe + 8]
    C32F    eax, 5, n20f_match_out
    mov     rdi, rbx
    lea     rsi, [rip + t20f_grid]
    call    craft_grid_can_craft
    C20F    rax, 1, n20f_can1
    mov     rdi, rbx
    lea     rsi, [rip + t20f_grid]
    lea     rdx, [rip + t20f_stack]
    call    craft_grid_craft
    C20F    rax, 0, n20f_craft_log
    lea     rdi, [rip + t20f_stack]
    call    item_stack_get_item
    C20F    rax, 5, n20f_out_stack_item
    lea     rdi, [rip + t20f_stack]
    call    item_stack_get_count
    C20F    rax, 4, n20f_out_stack_cnt
    lea     rdi, [rip + t20f_stack]
    call    item_stack_get_damage
    C20F    rax, 0, n20f_out_stack_dmg
    lea     rdi, [rip + t20f_grid]
    call    craft_grid_count
    C20F    rax, 0, n20f_grid_after
    mov     rdi, rbx
    lea     rsi, [rip + t20f_grid]
    call    craft_grid_can_craft
    C20F    rax, 0, n20f_can0

    # sticks: 2 planks in row0
    lea     rdi, [rip + t20f_grid]
    xor     esi, esi
    mov     edx, 5
    mov     ecx, 1
    xor     r8d, r8d
    call    craft_grid_set
    lea     rdi, [rip + t20f_grid]
    mov     esi, 1
    mov     edx, 5
    mov     ecx, 1
    xor     r8d, r8d
    call    craft_grid_set
    mov     rdi, rbx
    lea     rsi, [rip + t20f_grid]
    xor     edx, edx
    call    craft_registry_match
    C20F    rax, 1, n20f_sticks_match
    mov     rdi, rbx
    lea     rsi, [rip + t20f_grid]
    lea     rdx, [rip + t20f_stack]
    call    craft_grid_craft
    C20F    rax, 1, n20f_sticks_craft
    lea     rdi, [rip + t20f_stack]
    call    item_stack_get_item
    C20F    rax, 102, n20f_out_sticks
    lea     rdi, [rip + t20f_stack]
    call    item_stack_get_count
    C20F    rax, 4, n20f_out_sticks4

    # 2x2 table moved to center offset (slots 4,5,7,8) -> trims to recipe 2
    lea     rdi, [rip + t20f_grid]
    mov     esi, 4
    mov     edx, 5
    mov     ecx, 1
    xor     r8d, r8d
    call    craft_grid_set
    lea     rdi, [rip + t20f_grid]
    mov     esi, 5
    mov     edx, 5
    mov     ecx, 1
    xor     r8d, r8d
    call    craft_grid_set
    lea     rdi, [rip + t20f_grid]
    mov     esi, 7
    mov     edx, 5
    mov     ecx, 1
    xor     r8d, r8d
    call    craft_grid_set
    lea     rdi, [rip + t20f_grid]
    mov     esi, 8
    mov     edx, 5
    mov     ecx, 1
    xor     r8d, r8d
    call    craft_grid_set
    mov     rdi, rbx
    lea     rsi, [rip + t20f_grid]
    xor     edx, edx
    call    craft_registry_match
    C20F    rax, 2, n20f_table_2x2m
    mov     rdi, rbx
    lea     rsi, [rip + t20f_grid]
    lea     rdx, [rip + t20f_stack]
    call    craft_grid_craft
    C20F    rax, 2, n20f_table_2x2c
    lea     rdi, [rip + t20f_stack]
    call    item_stack_get_item
    C20F    rax, 103, n20f_out_table
    lea     rdi, [rip + t20f_stack]
    call    item_stack_get_count
    C20F    rax, 1, n20f_out_table1

    # torch: coal(9) above stick(102) at column x=2, rows 0 and 1 (slots 2,5)
    lea     rdi, [rip + t20f_grid]
    mov     esi, 2
    mov     edx, 9
    mov     ecx, 1
    xor     r8d, r8d
    call    craft_grid_set
    lea     rdi, [rip + t20f_grid]
    mov     esi, 5
    mov     edx, 102
    mov     ecx, 1
    xor     r8d, r8d
    call    craft_grid_set
    mov     rdi, rbx
    lea     rsi, [rip + t20f_grid]
    xor     edx, edx
    call    craft_registry_match
    C20F    rax, 3, n20f_torch_m
    mov     rdi, rbx
    lea     rsi, [rip + t20f_grid]
    lea     rdx, [rip + t20f_stack]
    call    craft_grid_craft
    C20F    rax, 3, n20f_torch_c
    lea     rdi, [rip + t20f_stack]
    call    item_stack_get_item
    C20F    rax, 104, n20f_out_torch
    lea     rdi, [rip + t20f_grid]
    call    craft_grid_count
    C20F    rax, 0, n20f_torch_gridcnt

    # stack consumption: 3 planks + 1 plank -> 3 crafts possible
    lea     rdi, [rip + t20f_grid]
    xor     esi, esi
    mov     edx, 5
    mov     ecx, 3
    xor     r8d, r8d
    call    craft_grid_set
    C20F    rax, 1, n20f_multi_set0
    lea     rdi, [rip + t20f_grid]
    mov     esi, 1
    mov     edx, 5
    mov     ecx, 3
    xor     r8d, r8d
    call    craft_grid_set
    C20F    rax, 1, n20f_multi_set1
    mov     rdi, rbx
    lea     rsi, [rip + t20f_grid]
    lea     rdx, [rip + t20f_stack]
    call    craft_grid_craft
    C20F    rax, 1, n20f_multi_c1
    lea     rdi, [rip + t20f_grid]
    xor     esi, esi
    call    craft_grid_slot
    mov     rdi, rax
    call    item_stack_get_count
    C20F    rax, 2, n20f_multi_cnt0
    lea     rdi, [rip + t20f_grid]
    mov     esi, 1
    call    craft_grid_slot
    mov     rdi, rax
    call    item_stack_get_count
    C20F    rax, 2, n20f_multi_cnt1
    lea     rdi, [rip + t20f_grid]
    call    craft_grid_count
    C20F    rax, 2, n20f_multi_count1
    lea     rdi, [rip + t20f_grid]
    call    craft_grid_total
    C20F    rax, 4, n20f_multi_total2
    mov     rdi, rbx
    lea     rsi, [rip + t20f_grid]
    lea     rdx, [rip + t20f_stack]
    call    craft_grid_craft
    C20F    rax, 1, n20f_multi_c2
    mov     rdi, rbx
    lea     rsi, [rip + t20f_grid]
    lea     rdx, [rip + t20f_stack]
    call    craft_grid_craft
    C20F    rax, 1, n20f_multi_c3
    mov     rdi, rbx
    lea     rsi, [rip + t20f_grid]
    lea     rdx, [rip + t20f_stack]
    call    craft_grid_craft
    C20F    rax, -1, n20f_multi_c4

    # invalid grid set
    lea     rdi, [rip + t20f_grid]
    mov     esi, 9
    mov     edx, 1
    mov     ecx, 1
    xor     r8d, r8d
    call    craft_grid_set
    C20F    rax, 0, n20f_set_badidx
    xor     edi, edi
    xor     esi, esi
    mov     edx, 1
    mov     ecx, 1
    xor     r8d, r8d
    call    craft_grid_set
    C20F    rax, 0, n20f_set_badnull
    lea     rdi, [rip + t20f_grid]
    xor     esi, esi
    mov     edx, 7
    mov     ecx, 1
    mov     r8d, 13
    call    craft_grid_set
    lea     rdi, [rip + t20f_grid]
    xor     esi, esi
    call    craft_grid_slot
    mov     rdi, rax
    call    item_stack_get_damage
    C20F    rax, 13, n20f_damage
    lea     rdi, [rip + t20f_grid]
    call    craft_grid_clear
    lea     rdi, [rip + t20f_grid]
    xor     esi, esi
    xor     edx, edx
    call    craft_grid_bounds
    C20F    rax, 0, n20f_bounds_null

    # ================= client_frame =================
    mov     edi, 2021
    call    world_create
    mov     qword ptr [rip + t20f_world], rax
    test    rax, rax
    setne   al
    movzx   eax, al
    C20F    rax, 1, n20f_world_ok
    call    bb_builtin_table
    mov     qword ptr [rip + t20f_table], rax
    test    rax, rax
    setne   al
    movzx   eax, al
    C20F    rax, 1, n20f_table_ok
    mov     rdi, qword ptr [rip + t20f_world]
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk

    # platform 16x16 stone at y=63
    xor     r12d, r12d
.L20f_plat_x:
    xor     r13d, r13d
.L20f_plat_z:
    SETBLKF r12d, 63, r13d, 1
    inc     r13d
    cmp     r13d, 16
    jl      .L20f_plat_z
    inc     r12d
    cmp     r12d, 16
    jl      .L20f_plat_x
    # grass 8x8 at y=64
    xor     r12d, r12d
.L20f_grass_x:
    xor     r13d, r13d
.L20f_grass_z:
    SETBLKF r12d, 64, r13d, 6
    inc     r13d
    cmp     r13d, 8
    jl      .L20f_grass_z
    inc     r12d
    cmp     r12d, 8
    jl      .L20f_grass_x
    # pillar x10,z8 y64..69
    mov     r12d, 64
.L20f_pillar:
    SETBLKF 10, r12d, 8, 1
    inc     r12d
    cmp     r12d, 70
    jl      .L20f_pillar
    SETBLKF 5, 65, 5, 2
    SETBLKF 6, 65, 6, 7

    # player at (8, 71, 30), yaw 180, pitch 25
    mov     edi, 1
    mov     esi, 1
    mov     rdx, 0x1111
    mov     rcx, 0x2222
    movsd   xmm0, qword ptr [rip + t20f_8]
    movsd   xmm1, qword ptr [rip + t20f_71]
    movsd   xmm2, qword ptr [rip + t20f_30]
    call    player_create
    mov     qword ptr [rip + t20f_player], rax
    test    rax, rax
    setne   al
    movzx   eax, al
    C20F    rax, 1, n20f_player_ok
    mov     rdi, qword ptr [rip + t20f_player]
    movsd   xmm0, qword ptr [rip + t20f_180]
    movsd   xmm1, qword ptr [rip + t20f_25]
    call    player_set_rotation

    lea     rdi, [rip + t20f_input]
    call    input_init
    C20F    rax, 1, n20f_input_init

    # client_init(client, world, table, player, fb, zbuf, 64, 48)
    sub     rsp, 16
    mov     dword ptr [rsp + 0], 64
    mov     dword ptr [rsp + 8], 48
    lea     rdi, [rip + t20f_client]
    mov     rsi, qword ptr [rip + t20f_world]
    mov     rdx, qword ptr [rip + t20f_table]
    mov     rcx, qword ptr [rip + t20f_player]
    lea     r8, [rip + t20f_fb]
    lea     r9, [rip + t20f_zb]
    call    client_init
    add     rsp, 16
    C20F    rax, 1, n20f_client_init
    lea     rdi, [rip + t20f_client]
    call    client_camera_ptr
    mov     r15, rax
    test    r15, r15
    setne   al
    movzx   eax, al
    C20F    rax, 1, n20f_cam_ptr_null
    # validate camera values
    movsd   xmm0, qword ptr [r15 + 0]
    NEAR20F xmm0, t20f_8, n20f_cam_x
    movsd   xmm0, qword ptr [r15 + 8]
    NEAR20F xmm0, t20f_7262, n20f_cam_y
    movsd   xmm0, qword ptr [r15 + 16]
    NEAR20F xmm0, t20f_30, n20f_cam_z
    movsd   xmm0, qword ptr [r15 + 24]
    NEAR20F xmm0, t20f_180, n20f_cam_yaw
    movsd   xmm0, qword ptr [r15 + 32]
    NEAR20F xmm0, t20f_25, n20f_cam_pitch
    movsd   xmm0, qword ptr [r15 + 48]
    NEAR20F xmm0, t20f_aspect, n20f_cam_aspect
    lea     rdi, [rip + t20f_client]
    call    client_frame_count
    C20F    rax, 0, n20f_frames0
    lea     rdi, [rip + t20f_client]
    call    client_last_quads
    C20F    rax, 0, n20f_quads0

    # apply input: W + mouse (10,5) -> yaw+1.5, pitch+0.75
    lea     rdi, [rip + t20f_input]
    xor     esi, esi
    mov     edx, 1
    call    input_set_key
    lea     rdi, [rip + t20f_input]
    mov     esi, 10
    mov     edx, 5
    call    input_mouse_move
    lea     rdi, [rip + t20f_client]
    lea     rsi, [rip + t20f_input]
    call    client_apply_input
    C20F    rax, 1, n20f_apply
    mov     rdi, qword ptr [rip + t20f_player]
    call    player_get_yaw
    NEAR20F xmm0, t20f_1815, n20f_yaw_after
    mov     rdi, qword ptr [rip + t20f_player]
    call    player_get_pitch
    NEAR20F xmm0, t20f_2575, n20f_pitch_after
    lea     rdi, [rip + t20f_input]
    lea     rsi, [rip + t20f_out2]
    call    input_take_mouse
    C20F    "qword ptr [rip + t20f_out2]", 0, n20f_mouse_consumed
    lea     rdi, [rip + t20f_client]
    call    client_sync_camera
    C20F    rax, 1, n20f_sync
    movsd   xmm0, qword ptr [r15 + 24]
    NEAR20F xmm0, t20f_1815, n20f_cam_yaw2
    movsd   xmm0, qword ptr [r15 + 32]
    NEAR20F xmm0, t20f_2575, n20f_cam_pitch2

    # reset rotation for deterministic render
    mov     rdi, qword ptr [rip + t20f_player]
    movsd   xmm0, qword ptr [rip + t20f_180]
    movsd   xmm1, qword ptr [rip + t20f_25]
    call    player_set_rotation
    C20F    rax, 1, n20f_reset_rot
    lea     rdi, [rip + t20f_client]
    call    client_sync_camera
    lea     rdi, [rip + t20f_client]
    mov     esi, 6000
    call    client_set_day_time
    C20F    rax, 1, n20f_day_set
    lea     rdi, [rip + t20f_client]
    mov     esi, 1
    call    client_set_radius
    C20F    rax, 1, n20f_radius_set

    lea     rdi, [rip + t20f_client]
    call    client_render
    movsxd  r12, eax
    GE64F   r12, 20, n20f_render_ok
    lea     rdi, [rip + t20f_client]
    call    client_last_quads
    mov     rdi, rax
    mov     rsi, r12
    lea     rdx, [rip + n20f_render_stats]
    call    rt_check_eq
    lea     rdi, [rip + t20f_client]
    call    client_last_triangles
    GE64F   rax, 40, n20f_render_tris
    # center pixel must differ from sky top 0x4A7BD8
    lea     r14, [rip + t20f_fb]
    mov     edi, dword ptr [r14 + (24*64+32)*4]
    mov     esi, 0x4A7BD8
    lea     rdx, [rip + n20f_render_center]
    call    t20f_ne
    # nonzero pixels > 100
    lea     rdi, [rip + t20f_fb]
    mov     esi, 64 * 48
    call    t20f_count_nonzero
    GE32F   eax, 100, n20f_render_pixels

    # frame step
    lea     rdi, [rip + t20f_client]
    lea     rsi, [rip + t20f_input]
    call    client_frame_step
    movsxd  r12, eax
    GE64F   r12, 20, n20f_step
    lea     rdi, [rip + t20f_client]
    call    client_frame_count
    C20F    rax, 1, n20f_step_frames
    lea     rdi, [rip + t20f_client]
    call    client_last_quads
    C20F    rax, r12, n20f_step_quads

    # resize
    lea     rdi, [rip + t20f_client]
    mov     esi, 96
    mov     edx, 72
    call    client_resize
    C20F    rax, 1, n20f_resize
    mov     eax, dword ptr [rip + t20f_client + 40]
    C32F    eax, 96, n20f_resize_w
    mov     eax, dword ptr [rip + t20f_client + 44]
    C32F    eax, 72, n20f_resize_h
    movsd   xmm0, qword ptr [r15 + 48]
    NEAR20F xmm0, t20f_aspect2, n20f_resize_asp
    lea     rdi, [rip + t20f_client]
    mov     esi, 64
    mov     edx, 48
    call    client_resize
    C20F    rax, 1, n20f_resize_back
    mov     eax, dword ptr [rip + t20f_client + 40]
    C32F    eax, 64, n20f_resize_bw

    # sensitivity validation
    lea     rdi, [rip + t20f_client]
    movsd   xmm0, qword ptr [rip + t20f_half]
    call    client_set_sensitivity
    C20F    rax, 1, n20f_sens1
    lea     rdi, [rip + t20f_client]
    xorpd   xmm0, xmm0
    call    client_set_sensitivity
    C20F    rax, 0, n20f_sens0
    lea     rdi, [rip + t20f_client]
    movsd   xmm0, qword ptr [rip + t20f_3p0]
    call    client_set_sensitivity
    C20F    rax, 0, n20f_sens3

    # night sky (Slice 44: disable official FANCY clouds to isolate gradient)
    lea     rdi, [rip + t20f_client]
    xor     esi, esi
    call    client_set_clouds
    lea     rdi, [rip + t20f_client]
    mov     esi, 18000
    call    client_set_day_time
    C20F    rax, 1, n20f_night_set
    lea     rdi, [rip + t20f_client]
    call    client_render
    movsxd  r12, eax
    GE64F   r12, 20, n20f_night_render
    mov     eax, dword ptr [r14 + 0]
    C32F    eax, 0x000000, n20f_night_sky

    # invalid calls
    xor     edi, edi
    mov     esi, 2021
    mov     edx, 1
    mov     ecx, 1
    lea     r8, [rip + t20f_fb]
    lea     r9, [rip + t20f_zb]
    sub     rsp, 16
    mov     dword ptr [rsp], 64
    mov     dword ptr [rsp + 8], 48
    call    client_init
    add     rsp, 16
    C20F    rax, 0, n20f_init_null
    lea     rdi, [rip + t20f_client]
    mov     rsi, qword ptr [rip + t20f_world]
    mov     rdx, qword ptr [rip + t20f_table]
    mov     rcx, qword ptr [rip + t20f_player]
    lea     r8, [rip + t20f_fb]
    lea     r9, [rip + t20f_zb]
    sub     rsp, 16
    mov     dword ptr [rsp], 0
    mov     dword ptr [rsp + 8], 48
    call    client_init
    add     rsp, 16
    C20F    rax, 0, n20f_init_badw

    xor     edi, edi
    lea     rsi, [rip + t20f_input]
    call    client_apply_input
    C20F    rax, -1, n20f_apply_null
    xor     edi, edi
    call    client_render
    C20F    rax, -1, n20f_render_null
    lea     rdi, [rip + t20f_tmp_zeroed]
    call    client_render
    C20F    rax, -1, n20f_render_zero
    xor     edi, edi
    lea     rsi, [rip + t20f_input]
    call    client_frame_step
    C20F    rax, -1, n20f_step_null
    xor     edi, edi
    call    client_sync_camera
    C20F    rax, 0, n20f_sync_null
    xor     edi, edi
    mov     esi, 64
    mov     edx, 48
    call    client_resize
    C20F    rax, 0, n20f_resize_null
    xor     edi, edi
    mov     esi, 6000
    call    client_set_day_time
    C20F    rax, 0, n20f_day_null
    lea     rdi, [rip + t20f_client]
    mov     esi, 17
    call    client_set_radius
    C20F    rax, 0, n20f_radius_hi
    lea     rdi, [rip + t20f_client]
    mov     esi, -1
    call    client_set_radius
    C20F    rax, 0, n20f_radius_neg
    xor     edi, edi
    call    client_frame_count
    C20F    rax, 0, n20f_frames_null
    xor     edi, edi
    call    client_last_quads
    C20F    rax, 0, n20f_quads_null
    xor     edi, edi
    call    client_last_triangles
    C20F    rax, 0, n20f_tris_null

    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .text
.type t20f_ne, @function
t20f_ne:
    cmp     edi, esi
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    sub     rsp, 8
    call    rt_check_eq
    add     rsp, 8
    ret

.section .note.GNU-stack,"",@progbits
