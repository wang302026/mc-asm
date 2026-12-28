.intel_syntax noprefix

# ===========================================================================
# Slice 31 self-test: player physics integration, scripted input parser,
# headless single-player host, frame output and Anvil save/load round trip.
# ===========================================================================

.section .bss
.align 16
t31_world:   .skip 8
t31_table:   .skip 8
t31_player:  .skip 8
t31_input:   .skip 32
t31_mouse:   .skip 8
t31_session: .skip 8
t31_srv2:    .skip 8
t31_world2:  .skip 8
t31_flags:   .skip 4
t31_ix:      .skip 4
t31_iy:      .skip 4
t31_iz:      .skip 4
t31_z0:      .skip 8
t31_x0:      .skip 8

.section .rodata
.align 8
t31_d_3_0:  .double 3.0
t31_d_3_1:  .double 3.1
t31_d_3_3:  .double 3.3
t31_d_3_6:  .double 3.6
t31_d_3_8:  .double 3.8
t31_d_4_0:  .double 4.0
t31_d_65:   .double 65.0
t31_d_66:   .double 66.0
t31_d_651:  .double 65.1

s_empty:    .asciz ""
s_comment1: .asciz "# comment"
s_comment2: .asciz "// comment"
s_bogus:    .asciz "bogus"
s_pw:       .asciz "+w"
s_mw:       .asciz "-w"
s_pd_sp:    .asciz "  +d  "
s_md:       .asciz "-d"
s_psp:      .asciz "+space"
s_msp:      .asciz "-space"
s_psh:      .asciz "+shift"
s_msh:      .asciz "-shift"
s_atk_d:    .asciz "attack down"
s_atk_u:    .asciz "attack up"
s_use_d:    .asciz "use down"
s_use_u:    .asciz "use up"
s_mouse:    .asciz "mouse 12 -7"
s_mouse_bad:.asciz "mouse 1"
s_hotbar:   .asciz "hotbar 3"
s_hotbar_neg:.asciz "hotbar -2"
s_hotbar_big:.asciz "hotbar 99999999999"
s_clear:    .asciz "clear"

t31_frame_path: .asciz "/tmp/mc-asm-slice31-frame.ppm"
t31_world_dir:  .asciz "/tmp/mc-asm-slice31-world"

n_ppt_bad0: .asciz "s31.phys.null.player.-1"
n_ppt_bad1: .asciz "s31.phys.null.world.-1"
n_ppt_bad2: .asciz "s31.phys.null.table.-1"
n_land_y:   .asciz "s31.phys.land.y.65"
n_land_vy:  .asciz "s31.phys.land.vy.0"
n_land_g:   .asciz "s31.phys.land.onGround.1"
n_walk_flg: .asciz "s31.phys.walk.flags.2"
n_walk_zgt: .asciz "s31.phys.walk.z>3.1"
n_walk_zlt: .asciz "s31.phys.walk.z<3.3"
n_walk_g:   .asciz "s31.phys.walk.onGround.1"
n_jump_ret: .asciz "s31.phys.jump.ret.1"
n_jump_ygt: .asciz "s31.phys.jump.y>65.1"
n_jump_air: .asciz "s31.phys.jump.onGround.0"
n_jump_y2:  .asciz "s31.phys.jump.land.y.65"
n_jump_g2:  .asciz "s31.phys.jump.land.onGround.1"
n_wall_zgt: .asciz "s31.phys.wall.z>3.6"
n_wall_zlt: .asciz "s31.phys.wall.z<3.8"
n_wall_hit: .asciz "s31.phys.wall.flags.bit2"
n_wall_x:   .asciz "s31.phys.wall.x.3"
n_wall_g:   .asciz "s31.phys.wall.onGround.1"

n_is_empty: .asciz "s31.iscript.empty.0"
n_is_com1:  .asciz "s31.iscript.comment.hash.0"
n_is_com2:  .asciz "s31.iscript.comment.slash.0"
n_is_bad:   .asciz "s31.iscript.bogus.-1"
n_is_pw:    .asciz "s31.iscript.+w.1"
n_is_pw_h:  .asciz "s31.iscript.+w.held.1"
n_is_mw:    .asciz "s31.iscript.-w.1"
n_is_mw_h:  .asciz "s31.iscript.-w.held.0"
n_is_pd_sp: .asciz "s31.iscript.trim.+d.1"
n_is_pd_h:  .asciz "s31.iscript.trim.heldD.1"
n_is_md:    .asciz "s31.iscript.-d.1"
n_is_psp:   .asciz "s31.iscript.+space.1"
n_is_psp_h: .asciz "s31.iscript.+space.held.1"
n_is_msp:   .asciz "s31.iscript.-space.1"
n_is_psh:   .asciz "s31.iscript.+shift.1"
n_is_psh_h: .asciz "s31.iscript.+shift.held.1"
n_is_msh:   .asciz "s31.iscript.-shift.1"
n_is_atkd:  .asciz "s31.iscript.attack.down.1"
n_is_atkd_h:.asciz "s31.iscript.attack.held.1"
n_is_atkd_e:.asciz "s31.iscript.attack.edge.1"
n_is_atkd_e2:.asciz "s31.iscript.attack.edge.cleared.0"
n_is_atku:  .asciz "s31.iscript.attack.up.1"
n_is_atku_h:.asciz "s31.iscript.attack.released.0"
n_is_used:  .asciz "s31.iscript.use.down.1"
n_is_used_h:.asciz "s31.iscript.use.held.1"
n_is_useu:  .asciz "s31.iscript.use.up.1"
n_is_useu_h:.asciz "s31.iscript.use.released.0"
n_is_mouse: .asciz "s31.iscript.mouse.1"
n_is_mdx:   .asciz "s31.iscript.mouse.dx.12"
n_is_mdy:   .asciz "s31.iscript.mouse.dy.-7"
n_is_mbad:  .asciz "s31.iscript.mouse.bad.-1"
n_is_hot:   .asciz "s31.iscript.hotbar.1"
n_is_hot_v: .asciz "s31.iscript.hotbar.val.3"
n_is_hotn:  .asciz "s31.iscript.hotbar.neg.1"
n_is_hotn_v:.asciz "s31.iscript.hotbar.neg.-2"
n_is_hotbig:.asciz "s31.iscript.hotbar.big.-1"
n_is_clear: .asciz "s31.iscript.clear.1"
n_is_clear_h:.asciz "s31.iscript.clear.held.0"
n_is_clear_m:.asciz "s31.iscript.clear.mouse.0"

n_ph_badw:  .asciz "s31.host.bad.width.0"
n_ph_badh:  .asciz "s31.host.bad.height.0"
n_ph_badr:  .asciz "s31.host.bad.radius.0"
n_ph_create:.asciz "s31.host.create.nonnull"
n_ph_w:     .asciz "s31.host.width.64"
n_ph_h:     .asciz "s31.host.height.48"
n_ph_r:     .asciz "s31.host.radius.1"
n_ph_chunks:.asciz "s31.host.chunks.9"
n_ph_frames0:.asciz "s31.host.frames.0"
n_ph_ticks0:.asciz "s31.host.ticks.0"
n_ph_player:.asciz "s31.host.player.nonnull"
n_ph_client:.asciz "s31.host.client.nonnull"
n_ph_decor: .asciz "s31.host.decorate.placed>0"
n_ph_step1: .asciz "s31.host.step.quads>0"
n_ph_frames1:.asciz "s31.host.frames.1"
n_ph_ticks1:.asciz "s31.host.ticks.1"
n_ph_lq:    .asciz "s31.host.lastQuads>0"
n_ph_lt:    .asciz "s31.host.lastTris>0"
n_ph_apply: .asciz "s31.host.apply.+w.1"
n_ph_step2: .asciz "s31.host.step2.quads>0"
n_ph_apply2:.asciz "s31.host.apply.+shift.1"
n_ph_step3: .asciz "s31.host.step3.quads>0"
n_ph_zmove: .asciz "s31.host.player.z.moved"
n_ph_ppm:   .asciz "s31.host.write.frame.1"
n_ph_ppmbad:.asciz "s31.host.write.null.0"
n_ph_save:  .asciz "s31.host.save.regions.4"
n_ph_load:  .asciz "s31.host.load.regions.4"
n_ph_lchunks:.asciz "s31.host.load.chunks.9"
n_ph_lblock:.asciz "s31.host.load.bedrock.1"
n_ph_applybad:.asciz "s31.host.apply.null.-1"
n_ph_applyblank:.asciz "s31.host.apply.blank.0"

.macro T31_EAX exp, lbl
    mov     edi, eax
    mov     esi, \exp
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro T31_RAX exp, lbl
    mov     rdi, rax
    mov     rsi, \exp
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.section .text
.global selftest31_main
.type selftest31_main, @function
selftest31_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16

    # ---------------- player_physics_tick input validation ----------------
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    call    player_physics_tick
    T31_EAX 0xFFFFFFFF, n_ppt_bad0

    # ---------------- build flat test world ----------------
    mov     edi, 4321
    call    world_create
    mov     qword ptr [rip + t31_world], rax
    test    rax, rax
    jz      .Lt31_done
    call    bb_builtin_table
    mov     qword ptr [rip + t31_table], rax
    test    rax, rax
    jz      .Lt31_done
    # floor y=64, x=0..5, z=0..6, stone state 1
    mov     dword ptr [rip + t31_ix], 0
.Lt31_floor_x:
    cmp     dword ptr [rip + t31_ix], 5
    jg      .Lt31_floor_done
    mov     dword ptr [rip + t31_iz], 0
.Lt31_floor_z:
    cmp     dword ptr [rip + t31_iz], 6
    jg      .Lt31_floor_xnext
    mov     rdi, qword ptr [rip + t31_world]
    mov     esi, dword ptr [rip + t31_ix]
    mov     edx, 64
    mov     ecx, dword ptr [rip + t31_iz]
    mov     r8d, 1
    call    world_set_block
    inc     dword ptr [rip + t31_iz]
    jmp     .Lt31_floor_z
.Lt31_floor_xnext:
    inc     dword ptr [rip + t31_ix]
    jmp     .Lt31_floor_x
.Lt31_floor_done:
    mov     edi, 1
    mov     esi, 1
    xor     edx, edx
    xor     ecx, ecx
    movsd   xmm0, qword ptr [rip + t31_d_3_0]
    movsd   xmm1, qword ptr [rip + t31_d_66]
    movsd   xmm2, qword ptr [rip + t31_d_3_0]
    call    player_create
    mov     qword ptr [rip + t31_player], rax
    test    rax, rax
    jz      .Lt31_done
    mov     rdi, rax
    pxor    xmm0, xmm0
    pxor    xmm1, xmm1
    call    player_set_rotation

    mov     rdi, qword ptr [rip + t31_player]
    xor     esi, esi
    xor     edx, edx
    call    player_physics_tick
    T31_EAX 0xFFFFFFFF, n_ppt_bad1
    mov     rdi, qword ptr [rip + t31_player]
    mov     rsi, qword ptr [rip + t31_world]
    xor     edx, edx
    call    player_physics_tick
    T31_EAX 0xFFFFFFFF, n_ppt_bad2

    # ---------------- gravity + landing ----------------
    mov     r12d, 40
.Lt31_fall_loop:
    mov     rdi, qword ptr [rip + t31_player]
    mov     rsi, qword ptr [rip + t31_world]
    mov     rdx, qword ptr [rip + t31_table]
    call    player_physics_tick
    dec     r12d
    jnz     .Lt31_fall_loop
    mov     rdi, qword ptr [rip + t31_player]
    call    player_get_y
    movq    rax, xmm0
    mov     rdi, rax
    mov     rsi, 0x4050400000000000       # 65.0
    lea     rdx, [rip + n_land_y]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t31_player]
    call    player_get_entity
    mov     r15, rax                      # entity
    mov     rdi, r15
    call    entity_vy
    movq    rax, xmm0
    T31_RAX 0, n_land_vy
    mov     rdi, r15
    call    entity_is_on_ground
    T31_EAX 1, n_land_g

    # ---------------- walk one tick (+Z at yaw 0) ----------------
    mov     rdi, qword ptr [rip + t31_player]
    mov     esi, 1
    xor     edx, edx
    xor     ecx, ecx
    call    player_control_apply
    mov     rdi, qword ptr [rip + t31_player]
    mov     rsi, qword ptr [rip + t31_world]
    mov     rdx, qword ptr [rip + t31_table]
    call    player_physics_tick
    T31_EAX 2, n_walk_flg
    mov     rdi, qword ptr [rip + t31_player]
    call    player_get_z
    movsd   qword ptr [rsp + 0], xmm0
    ucomisd xmm0, qword ptr [rip + t31_d_3_1]
    seta    al
    movzx   eax, al
    T31_EAX 1, n_walk_zgt
    movsd   xmm0, qword ptr [rsp + 0]
    ucomisd xmm0, qword ptr [rip + t31_d_3_3]
    setb    al
    movzx   eax, al
    T31_EAX 1, n_walk_zlt
    mov     rdi, qword ptr [rip + t31_player]
    call    player_get_entity
    mov     rdi, rax
    call    entity_is_on_ground
    T31_EAX 1, n_walk_g

    # ---------------- jump + land under gravity ----------------
    mov     rdi, qword ptr [rip + t31_player]
    call    player_control_stop
    mov     rdi, qword ptr [rip + t31_player]
    call    player_control_jump
    T31_EAX 1, n_jump_ret
    mov     rdi, qword ptr [rip + t31_player]
    mov     rsi, qword ptr [rip + t31_world]
    mov     rdx, qword ptr [rip + t31_table]
    call    player_physics_tick
    mov     rdi, qword ptr [rip + t31_player]
    call    player_get_y
    ucomisd xmm0, qword ptr [rip + t31_d_651]
    seta    al
    movzx   eax, al
    T31_EAX 1, n_jump_ygt
    mov     rdi, qword ptr [rip + t31_player]
    call    player_get_entity
    mov     rdi, rax
    call    entity_is_on_ground
    T31_EAX 0, n_jump_air
    mov     r12d, 40
.Lt31_jump_land:
    mov     rdi, qword ptr [rip + t31_player]
    mov     rsi, qword ptr [rip + t31_world]
    mov     rdx, qword ptr [rip + t31_table]
    call    player_physics_tick
    dec     r12d
    jnz     .Lt31_jump_land
    mov     rdi, qword ptr [rip + t31_player]
    call    player_get_y
    movq    rax, xmm0
    mov     rdi, rax
    mov     rsi, 0x4050400000000000
    lea     rdx, [rip + n_jump_y2]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t31_player]
    call    player_get_entity
    mov     rdi, rax
    call    entity_is_on_ground
    T31_EAX 1, n_jump_g2

    # ---------------- wall collision at z=4 ----------------
    mov     dword ptr [rip + t31_ix], 1
.Lt31_wall_x:
    cmp     dword ptr [rip + t31_ix], 5
    jg      .Lt31_wall_done
    mov     dword ptr [rip + t31_iy], 65
.Lt31_wall_y:
    cmp     dword ptr [rip + t31_iy], 66
    jg      .Lt31_wall_xnext
    mov     rdi, qword ptr [rip + t31_world]
    mov     esi, dword ptr [rip + t31_ix]
    mov     edx, dword ptr [rip + t31_iy]
    mov     ecx, 4
    mov     r8d, 1
    call    world_set_block
    inc     dword ptr [rip + t31_iy]
    jmp     .Lt31_wall_y
.Lt31_wall_xnext:
    inc     dword ptr [rip + t31_ix]
    jmp     .Lt31_wall_x
.Lt31_wall_done:
    mov     rdi, qword ptr [rip + t31_player]
    movsd   xmm0, qword ptr [rip + t31_d_3_0]
    movsd   xmm1, qword ptr [rip + t31_d_65]
    movsd   xmm2, qword ptr [rip + t31_d_3_0]
    call    player_teleport
    mov     rdi, qword ptr [rip + t31_player]
    pxor    xmm0, xmm0
    pxor    xmm1, xmm1
    call    player_set_rotation
    mov     r12d, 12
.Lt31_wall_loop:
    mov     rdi, qword ptr [rip + t31_player]
    mov     esi, 1
    xor     edx, edx
    xor     ecx, ecx
    call    player_control_apply
    mov     rdi, qword ptr [rip + t31_player]
    mov     rsi, qword ptr [rip + t31_world]
    mov     rdx, qword ptr [rip + t31_table]
    call    player_physics_tick
    mov     dword ptr [rip + t31_flags], eax
    dec     r12d
    jnz     .Lt31_wall_loop
    mov     rdi, qword ptr [rip + t31_player]
    call    player_get_z
    movsd   qword ptr [rsp + 0], xmm0
    ucomisd xmm0, qword ptr [rip + t31_d_3_6]
    seta    al
    movzx   eax, al
    T31_EAX 1, n_wall_zgt
    movsd   xmm0, qword ptr [rsp + 0]
    ucomisd xmm0, qword ptr [rip + t31_d_3_8]
    setb    al
    movzx   eax, al
    T31_EAX 1, n_wall_zlt
    mov     eax, dword ptr [rip + t31_flags]
    and     eax, 4
    setne   al
    movzx   eax, al
    T31_EAX 1, n_wall_hit
    mov     rdi, qword ptr [rip + t31_player]
    call    player_get_x
    movq    rax, xmm0
    mov     rdi, rax
    mov     rsi, 0x4008000000000000       # 3.0
    lea     rdx, [rip + n_wall_x]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t31_player]
    call    player_get_entity
    mov     rdi, rax
    call    entity_is_on_ground
    T31_EAX 1, n_wall_g

    # ---------------- input_script_apply ----------------
    lea     rdi, [rip + t31_input]
    call    input_init
    lea     rdi, [rip + t31_input]
    lea     rsi, [rip + s_empty]
    call    input_script_apply
    T31_EAX 0, n_is_empty
    lea     rdi, [rip + t31_input]
    lea     rsi, [rip + s_comment1]
    call    input_script_apply
    T31_EAX 0, n_is_com1
    lea     rdi, [rip + t31_input]
    lea     rsi, [rip + s_comment2]
    call    input_script_apply
    T31_EAX 0, n_is_com2
    lea     rdi, [rip + t31_input]
    lea     rsi, [rip + s_bogus]
    call    input_script_apply
    T31_EAX 0xFFFFFFFF, n_is_bad

    lea     rdi, [rip + t31_input]
    lea     rsi, [rip + s_pw]
    call    input_script_apply
    T31_EAX 1, n_is_pw
    lea     rdi, [rip + t31_input]
    xor     esi, esi
    call    input_is_held
    T31_EAX 1, n_is_pw_h
    lea     rdi, [rip + t31_input]
    lea     rsi, [rip + s_mw]
    call    input_script_apply
    T31_EAX 1, n_is_mw
    lea     rdi, [rip + t31_input]
    xor     esi, esi
    call    input_is_held
    T31_EAX 0, n_is_mw_h

    lea     rdi, [rip + t31_input]
    lea     rsi, [rip + s_pd_sp]
    call    input_script_apply
    T31_EAX 1, n_is_pd_sp
    lea     rdi, [rip + t31_input]
    mov     esi, 3
    call    input_is_held
    T31_EAX 1, n_is_pd_h
    lea     rdi, [rip + t31_input]
    lea     rsi, [rip + s_md]
    call    input_script_apply
    T31_EAX 1, n_is_md

    lea     rdi, [rip + t31_input]
    lea     rsi, [rip + s_psp]
    call    input_script_apply
    T31_EAX 1, n_is_psp
    lea     rdi, [rip + t31_input]
    mov     esi, 4
    call    input_is_held
    T31_EAX 1, n_is_psp_h
    lea     rdi, [rip + t31_input]
    lea     rsi, [rip + s_msp]
    call    input_script_apply
    T31_EAX 1, n_is_msp
    lea     rdi, [rip + t31_input]
    lea     rsi, [rip + s_psh]
    call    input_script_apply
    T31_EAX 1, n_is_psh
    lea     rdi, [rip + t31_input]
    mov     esi, 5
    call    input_is_held
    T31_EAX 1, n_is_psh_h
    lea     rdi, [rip + t31_input]
    lea     rsi, [rip + s_msh]
    call    input_script_apply
    T31_EAX 1, n_is_msh

    lea     rdi, [rip + t31_input]
    lea     rsi, [rip + s_atk_d]
    call    input_script_apply
    T31_EAX 1, n_is_atkd
    lea     rdi, [rip + t31_input]
    xor     esi, esi
    call    input_is_button_held
    T31_EAX 1, n_is_atkd_h
    lea     rdi, [rip + t31_input]
    xor     esi, esi
    call    input_take_click
    T31_EAX 1, n_is_atkd_e
    lea     rdi, [rip + t31_input]
    xor     esi, esi
    call    input_take_click
    T31_EAX 0, n_is_atkd_e2
    lea     rdi, [rip + t31_input]
    lea     rsi, [rip + s_atk_u]
    call    input_script_apply
    T31_EAX 1, n_is_atku
    lea     rdi, [rip + t31_input]
    xor     esi, esi
    call    input_is_button_held
    T31_EAX 0, n_is_atku_h
    lea     rdi, [rip + t31_input]
    lea     rsi, [rip + s_use_d]
    call    input_script_apply
    T31_EAX 1, n_is_used
    lea     rdi, [rip + t31_input]
    mov     esi, 1
    call    input_is_button_held
    T31_EAX 1, n_is_used_h
    lea     rdi, [rip + t31_input]
    lea     rsi, [rip + s_use_u]
    call    input_script_apply
    T31_EAX 1, n_is_useu
    lea     rdi, [rip + t31_input]
    mov     esi, 1
    call    input_is_button_held
    T31_EAX 0, n_is_useu_h

    lea     rdi, [rip + t31_input]
    lea     rsi, [rip + s_mouse]
    call    input_script_apply
    T31_EAX 1, n_is_mouse
    lea     rdi, [rip + t31_input]
    lea     rsi, [rip + t31_mouse]
    call    input_take_mouse
    mov     eax, dword ptr [rip + t31_mouse]
    T31_EAX 12, n_is_mdx
    mov     eax, dword ptr [rip + t31_mouse + 4]
    T31_EAX 0xFFFFFFF9, n_is_mdy
    lea     rdi, [rip + t31_input]
    lea     rsi, [rip + s_mouse_bad]
    call    input_script_apply
    T31_EAX 0xFFFFFFFF, n_is_mbad

    lea     rdi, [rip + t31_input]
    lea     rsi, [rip + s_hotbar]
    call    input_script_apply
    T31_EAX 1, n_is_hot
    lea     rdi, [rip + t31_input]
    call    input_take_hotbar
    T31_EAX 3, n_is_hot_v
    lea     rdi, [rip + t31_input]
    lea     rsi, [rip + s_hotbar_neg]
    call    input_script_apply
    T31_EAX 1, n_is_hotn
    lea     rdi, [rip + t31_input]
    call    input_take_hotbar
    T31_EAX 0xFFFFFFFE, n_is_hotn_v
    lea     rdi, [rip + t31_input]
    lea     rsi, [rip + s_hotbar_big]
    call    input_script_apply
    T31_EAX 0xFFFFFFFF, n_is_hotbig

    lea     rdi, [rip + t31_input]
    lea     rsi, [rip + s_mouse]
    call    input_script_apply
    lea     rdi, [rip + t31_input]
    lea     rsi, [rip + s_clear]
    call    input_script_apply
    T31_EAX 1, n_is_clear
    lea     rdi, [rip + t31_input]
    xor     esi, esi
    call    input_is_held
    T31_EAX 0, n_is_clear_h
    lea     rdi, [rip + t31_input]
    lea     rsi, [rip + t31_mouse]
    call    input_take_mouse
    mov     eax, dword ptr [rip + t31_mouse]
    T31_EAX 0, n_is_clear_m

    # ---------------- play_host ----------------
    mov     edi, 1
    mov     esi, 8
    mov     edx, 48
    mov     ecx, 1
    call    play_session_create
    test    rax, rax
    sete    al
    movzx   eax, al
    T31_EAX 1, n_ph_badw
    mov     edi, 1
    mov     esi, 64
    mov     edx, 4
    mov     ecx, 1
    call    play_session_create
    test    rax, rax
    sete    al
    movzx   eax, al
    T31_EAX 1, n_ph_badh
    mov     edi, 1
    mov     esi, 64
    mov     edx, 48
    mov     ecx, -1
    call    play_session_create
    test    rax, rax
    sete    al
    movzx   eax, al
    T31_EAX 1, n_ph_badr

    mov     edi, 26
    mov     esi, 64
    mov     edx, 48
    mov     ecx, 1
    call    play_session_create
    mov     qword ptr [rip + t31_session], rax
    test    rax, rax
    setne   al
    movzx   eax, al
    T31_EAX 1, n_ph_create
    mov     rdi, qword ptr [rip + t31_session]
    test    rdi, rdi
    jz      .Lt31_done
    call    play_session_width
    T31_EAX 64, n_ph_w
    mov     rdi, qword ptr [rip + t31_session]
    call    play_session_height
    T31_EAX 48, n_ph_h
    mov     rdi, qword ptr [rip + t31_session]
    call    play_session_radius
    T31_EAX 1, n_ph_r
    mov     rdi, qword ptr [rip + t31_session]
    call    play_session_chunk_count
    T31_EAX 9, n_ph_chunks
    mov     rdi, qword ptr [rip + t31_session]
    call    play_session_frame_count
    T31_EAX 0, n_ph_frames0
    mov     rdi, qword ptr [rip + t31_session]
    call    play_session_tick_count
    T31_EAX 0, n_ph_ticks0
    mov     rdi, qword ptr [rip + t31_session]
    call    play_session_player
    test    rax, rax
    setne   al
    movzx   eax, al
    T31_EAX 1, n_ph_player
    mov     rdi, qword ptr [rip + t31_session]
    call    play_session_client
    test    rax, rax
    setne   al
    movzx   eax, al
    T31_EAX 1, n_ph_client

    mov     rdi, qword ptr [rip + t31_session]
    call    play_session_decorate
    test    eax, eax
    setg    al
    movzx   eax, al
    T31_EAX 1, n_ph_decor

    mov     rdi, qword ptr [rip + t31_session]
    call    play_session_step
    test    eax, eax
    setg    al
    movzx   eax, al
    T31_EAX 1, n_ph_step1
    mov     rdi, qword ptr [rip + t31_session]
    call    play_session_frame_count
    T31_EAX 1, n_ph_frames1
    mov     rdi, qword ptr [rip + t31_session]
    call    play_session_tick_count
    T31_EAX 1, n_ph_ticks1
    mov     rdi, qword ptr [rip + t31_session]
    call    play_session_last_quads
    test    rax, rax
    setne   al
    movzx   eax, al
    T31_EAX 1, n_ph_lq
    mov     rdi, qword ptr [rip + t31_session]
    call    play_session_last_triangles
    test    rax, rax
    setne   al
    movzx   eax, al
    T31_EAX 1, n_ph_lt

    # record z before movement
    mov     rdi, qword ptr [rip + t31_session]
    call    play_session_player
    mov     rdi, rax
    call    player_get_z
    movsd   qword ptr [rip + t31_z0], xmm0
    mov     rdi, qword ptr [rip + t31_session]
    call    play_session_player
    mov     rdi, rax
    call    player_get_x
    movsd   qword ptr [rip + t31_x0], xmm0

    mov     rdi, qword ptr [rip + t31_session]
    lea     rsi, [rip + s_pw]
    call    play_session_apply_line
    T31_EAX 1, n_ph_apply
    mov     rdi, qword ptr [rip + t31_session]
    call    play_session_step
    test    eax, eax
    setg    al
    movzx   eax, al
    T31_EAX 1, n_ph_step2
    mov     rdi, qword ptr [rip + t31_session]
    lea     rsi, [rip + s_psh]
    call    play_session_apply_line
    T31_EAX 1, n_ph_apply2
    mov     rdi, qword ptr [rip + t31_session]
    call    play_session_step
    test    eax, eax
    setg    al
    movzx   eax, al
    T31_EAX 1, n_ph_step3
    mov     rdi, qword ptr [rip + t31_session]
    call    play_session_player
    mov     rdi, rax
    call    player_get_z
    ucomisd xmm0, qword ptr [rip + t31_z0]
    jne     .Ls31_moved
    mov     rdi, qword ptr [rip + t31_session]
    call    play_session_player
    mov     rdi, rax
    call    player_get_x
    ucomisd xmm0, qword ptr [rip + t31_x0]
    jne     .Ls31_moved
    xor     eax, eax
    jmp     .Ls31_move_chk
.Ls31_moved:
    mov     eax, 1
.Ls31_move_chk:
    T31_EAX 1, n_ph_zmove

    mov     rdi, qword ptr [rip + t31_session]
    lea     rsi, [rip + t31_frame_path]
    call    play_session_write_frame
    T31_EAX 1, n_ph_ppm
    mov     rdi, qword ptr [rip + t31_session]
    xor     esi, esi
    call    play_session_write_frame
    T31_EAX 0, n_ph_ppmbad
    mov     rdi, qword ptr [rip + t31_session]
    lea     rsi, [rip + t31_world_dir]
    call    play_session_save
    T31_EAX 4, n_ph_save

    mov     edi, 999
    call    server_create
    mov     qword ptr [rip + t31_srv2], rax
    test    rax, rax
    jz      .Lt31_done
    mov     rdi, rax
    call    server_get_world
    mov     qword ptr [rip + t31_world2], rax
    mov     rdi, rax
    lea     rsi, [rip + t31_world_dir]
    call    world_store_load
    T31_EAX 4, n_ph_load
    mov     rdi, qword ptr [rip + t31_world2]
    call    world_chunk_count
    T31_EAX 9, n_ph_lchunks
    mov     rdi, qword ptr [rip + t31_world2]
    xor     esi, esi
    mov     edx, -64
    xor     ecx, ecx
    call    world_get_block
    T31_EAX 1, n_ph_lblock

    xor     edi, edi
    lea     rsi, [rip + s_pw]
    call    play_session_apply_line
    T31_EAX 0xFFFFFFFF, n_ph_applybad
    mov     rdi, qword ptr [rip + t31_session]
    lea     rsi, [rip + s_empty]
    call    play_session_apply_line
    T31_EAX 0, n_ph_applyblank

.Lt31_done:
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
