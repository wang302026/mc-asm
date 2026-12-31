.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 20 - Client frame orchestrator
#
# Ties input, player control, camera, day/night sky and the software voxel
# renderer into one per-frame entry point.
#
# Client layout (704 bytes; Slice 44):
#   +0   qword world
#   +8   qword blockTable
#   +16  qword player
#   +24  qword framebuffer (ARGB dwords)
#   +32  qword depth buffer (floats, 1.0 = far)
#   +40  dword width
#   +44  dword height
#   +48  qword frameCount
#   +56  qword lastQuads
#   +64  qword lastTriangles
#   +72  qword dayTime (ticks, default 6000 = noon)
#   +80  Camera[544]
#   +624 dword chunkRadius (default 2)
#   +628 dword reserved
#   +632 double mouseSensitivity (default 0.15 deg/pixel)
#   +640 dword HUD enabled
#   +644 dword hotbar selection
#   +648 dword clouds (0 OFF, 1 FAST, 2 FANCY default)
#   +656 qword inventory pointer
#   +664 dword inventory open
#   +672 double rainLevel
#   +680 double thunderLevel
#   +688 dword cloudRange (2..128, default 32)
#   +692 dword fog enabled (Slice 45: 0 OFF, 1 ON default)
#   +696 dword fogFlags (Slice 46: bits0..5 FogParameters flags, bit6 boss overlay)
#   +700 dword fogFluid (Slice 46: 0 auto-detect, 1 water, 2 lava, 3 powder)
#   +704 end
#
# API:
#   client_init(rdi=client, rsi=world, rdx=table, rcx=player, r8=fb,
#               r9=zbuf, [rsp+8]=width, [rsp+16]=height) -> eax 1/0
#   client_sync_camera(rdi=client) -> eax 1/0
#   client_apply_input(rdi=client, rsi=inputState) -> eax 1/0/-1
#   client_set_sensitivity(rdi=client, xmm0=sens) -> eax 1/0
#   client_set_day_time(rdi=client, rsi=ticks) -> eax 1/0
#   client_set_radius(rdi=client, esi=radius 0..16) -> eax 1/0
#   client_resize(rdi=client, esi=w, edx=h) -> eax 1/0
#   client_render(rdi=client) -> eax quads drawn / -1
#   client_frame_step(rdi=client, rsi=inputState) -> eax quads drawn / -1
#   client_set_fog_flags(rdi=client, esi=0..127) -> eax 1/0 (Slice 46)
#   client_get_fog_flags / client_set_fog_fluid / client_get_fog_fluid
#   Slice 47 official fog effect/environment state:
#   client_set_blindness(rdi, xmm0=ticks; <0 infinite, 0 clears) -> eax 1/0
#   client_get_blindness -> xmm0
#   client_set_darkness(rdi, xmm0=blend 0..1) / client_get_darkness
#   client_set_night_vision(rdi, xmm0=scale 0..1) / client_get_night_vision
#   client_set_water_vision(rdi, xmm0=vision 0..1) / client_get_water_vision
#   client_set_darken_world(rdi, xmm0=amount 0..1) / client_get_darken_world
#   client_set_void_range(rdi, xmm0=>0) / client_get_void_range
#   client_set_min_y(rdi, esi) / client_get_min_y -> eax
#   client_set_fog_skylight(rdi, esi=0..15) / client_get_fog_skylight -> eax
#   client_camera_ptr(rdi=client) -> rax Camera* or 0
#   client_frame_count / client_last_quads / client_last_triangles(rdi)
#       -> rax
# ---------------------------------------------------------------------------

.equ CL_WORLD, 0
.equ CL_TABLE, 8
.equ CL_PLAYER, 16
.equ CL_FB, 24
.equ CL_ZBUF, 32
.equ CL_W, 40
.equ CL_H, 44
.equ CL_FRAMES, 48
.equ CL_QUADS, 56
.equ CL_TRIS, 64
.equ CL_DAYTIME, 72
.equ CL_CAM, 80
.equ CL_RADIUS, 624
.equ CL_SENS, 632
.equ CL_HUD, 640
.equ CL_HOTSEL, 644
.equ CL_CLOUDS, 648
.equ CL_INV, 656
.equ CL_INVOPEN, 664
.equ CL_RAIN, 672
.equ CL_THUNDER, 680
.equ CL_CLOUDRANGE, 688
.equ CL_FOG, 692
.equ CL_FOGFLAGS, 696
.equ CL_FOGFLUID, 700
.equ CL_FOG_BLIND_DUR, 704     # Slice 47 double ticks (<0 infinite)
.equ CL_FOG_DARK_BLEND, 712    # Slice 47 double 0..1
.equ CL_FOG_NV_SCALE, 720      # Slice 47 double 0..1
.equ CL_FOG_WATERVISION, 728   # Slice 47 double 0..1 (default 0.0, LocalPlayer.getWaterVision)
.equ CL_FOG_DARKEN, 736        # Slice 47 double 0..1
.equ CL_FOG_VOID_RANGE, 744    # Slice 47 double >0 (default 32.0)
.equ CL_FOG_MINY, 752          # Slice 47 dword (default -64)
.equ CL_FOG_SKYLIGHT, 756      # Slice 47 dword 0..15 (default 15)
.equ CL_FOG_DIM, 760           # Slice 48 dword dimension id 0..2, -1 = no override
.equ CL_WATER_TIME, 764        # Slice 48 dword: bits0..15 waterVisionTime, bit16 auto tick enable
.equ CL_WATER_TIME_MASK, 0xffff
.equ CL_WATER_AUTO_BIT, 0x10000
.equ CL_SIZE, 768

.equ RT_FB, 0
.equ RT_ZBUF, 8
.equ RT_W, 16
.equ RT_H, 20
.equ RT_RADIUS, 24
.equ RT_SKYTOP, 28
.equ RT_SKYBOT, 32
.equ RT_FLAGS, 36
.equ RT_QUADS, 40
.equ RT_TRIS, 48
.equ RT_TIME, 56
.equ RT_RAIN, 64       # Slice 42: double raw rainLevel (flags bit3)
.equ RT_THUNDER, 72    # Slice 42: double raw thunderLevel
.equ RT_CLOUDRANGE, 80 # Slice 44: FANCY cloud range chunks
.equ RT_FOGFLUID, 84   # Slice 46 extended fog (valid with RT flag bit7)
.equ RT_FOGFLAGS, 88
.equ RT_FOGBOSS, 92
.equ RT_FOGDELTA, 96
.equ RT_FOG_WATERVISION, 104  # Slice 47 ext2 (RT flag bit8)
.equ RT_FOG_DARKEN, 112
.equ RT_FOG_VOIDRANGE, 120
.equ RT_FOG_MINY, 128
.equ RT_FOG_SKYLIGHT, 132
.equ RT_FOG_START, 136         # Slice 48 ext3 (RT flag bit9)
.equ RT_FOG_END, 144
.equ RT_SKY_END, 152
.equ RT_CLOUD_END, 160
.equ RT_DIM_ID, 168
.equ RT_SIZE, 192
# DimensionEnv offsets consumed by client_render/client_set_dimension.
.equ DE_ID, 0
.equ DE_MIN_Y, 20
.equ DE_SKY_LIGHT_LEVEL, 56
.equ DE_FOG_START, 72
.equ DE_FOG_END, 80
.equ DE_SKY_FOG_END, 88
.equ DE_CLOUD_FOG_END, 96

.equ CAM_FOV, 40
.equ CAM_NEAR, 56
.equ CAM_FAR, 64

.equ CL_DEFAULT_DAYTIME, 6000
.equ CL_DEFAULT_RADIUS, 2

.section .rodata
.align 8
cf_eye_height:    .double 1.62
cf_pitch_max:     .double 89.0
cf_pitch_min:     .double -89.0
cf_sens_max:      .double 2.0
cf_zero:          .double 0.0
cf_one:           .double 1.0
cf_hotbar_states:
    .long 6, 310, 311, 300, 301, 4, 314, 313, 318
cf_block_names:
    .quad cf_name_grass, cf_name_dirt, cf_name_stone, cf_name_log
    .quad cf_name_leaves, cf_name_sand, cf_name_snow, cf_name_gravel, cf_name_clay
cf_name_grass:  .asciz "Grass Block"
cf_name_dirt:   .asciz "Dirt"
cf_name_stone:  .asciz "Stone"
cf_name_log:    .asciz "Oak Log"
cf_name_leaves: .asciz "Oak Leaves"
cf_name_sand:   .asciz "Sand"
cf_name_snow:   .asciz "Snow"
cf_name_gravel: .asciz "Gravel"
cf_name_clay:   .asciz "Clay"
cf_ui_crafting: .asciz "Crafting"

.section .text

# ---------------------------------------------------------------------------
.global client_init
.type client_init, @function
client_init:
    test    rdi, rdi
    jz      .Lcfi_bad_direct
    test    rsi, rsi
    jz      .Lcfi_bad_direct
    test    rdx, rdx
    jz      .Lcfi_bad_direct
    test    rcx, rcx
    jz      .Lcfi_bad_direct
    test    r8, r8
    jz      .Lcfi_bad_direct
    test    r9, r9
    jz      .Lcfi_bad_direct
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32
    # entry O, new = O-72; O+8 = new+80, O+16 = new+88
    mov     r12d, dword ptr [rsp + 80]   # width
    mov     r13d, dword ptr [rsp + 88]   # height
    test    r12d, r12d
    jle     .Lcfi_bad
    test    r13d, r13d
    jle     .Lcfi_bad
    mov     rbx, rdi
    mov     r14, r8                      # fb
    mov     r15, r9                      # zbuf
    mov     qword ptr [rsp], rcx         # save player across zero loop
    xor     eax, eax
    mov     ecx, CL_SIZE / 8
.Lcfi_zero:
    mov     qword ptr [rbx + rax*8], 0
    inc     eax
    cmp     eax, ecx
    jb      .Lcfi_zero
    mov     rcx, qword ptr [rsp]         # restore player
    mov     qword ptr [rbx + CL_WORLD], rsi
    mov     qword ptr [rbx + CL_TABLE], rdx
    mov     qword ptr [rbx + CL_PLAYER], rcx
    mov     qword ptr [rbx + CL_FB], r14
    mov     qword ptr [rbx + CL_ZBUF], r15
    mov     dword ptr [rbx + CL_W], r12d
    mov     dword ptr [rbx + CL_H], r13d
    mov     qword ptr [rbx + CL_DAYTIME], CL_DEFAULT_DAYTIME
    mov     dword ptr [rbx + CL_RADIUS], CL_DEFAULT_RADIUS
    mov     dword ptr [rbx + CL_CLOUDS], 2         # official default FANCY
    mov     dword ptr [rbx + CL_CLOUDRANGE], 32    # software-render range (2..128)
    mov     dword ptr [rbx + CL_FOG], 1            # Slice 45: official fog pass on by default
    mov     rax, 0x4040000000000000                # 32.0 default voidDarknessOnsetRange
    mov     qword ptr [rbx + CL_FOG_VOID_RANGE], rax
    mov     dword ptr [rbx + CL_FOG_MINY], -64
    mov     dword ptr [rbx + CL_FOG_SKYLIGHT], 15
    mov     dword ptr [rbx + CL_FOG_DIM], -1
    mov     dword ptr [rbx + CL_WATER_TIME], CL_WATER_AUTO_BIT
    mov     rax, 0x3FC3333333333333       # 0.15
    mov     qword ptr [rbx + CL_SENS], rax
    cvtsi2sd xmm0, r12d
    cvtsi2sd xmm1, r13d
    divsd   xmm0, xmm1
    lea     rdi, [rbx + CL_CAM]
    call    camera_init
    test    eax, eax
    jz      .Lcfi_bad
    mov     rdi, rbx
    call    client_sync_camera
    test    eax, eax
    jz      .Lcfi_bad
    # Slice 46: each new client/session starts with zero rainFogMultiplier
    call    world_render_reset_fog_state
    # Slice 50: reset global EndFlashState + THE_END clock to Java defaults
    call    end_flash_global_reset
    # Slice 51: reset global End gateway state (dormant age=200, pos 0,64,0)
    call    end_gateway_global_reset
    mov     eax, 1
    jmp     .Lcfi_done
.Lcfi_bad:
    xor     eax, eax
.Lcfi_done:
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lcfi_bad_direct:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
.global client_camera_ptr
.type client_camera_ptr, @function
client_camera_ptr:
    test    rdi, rdi
    jz      .Lcfcp_none
    lea     rax, [rdi + CL_CAM]
    ret
.Lcfcp_none:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
.global client_sync_camera
.type client_sync_camera, @function
client_sync_camera:
    test    rdi, rdi
    jz      .Lcfsc_bad
    push    rbx
    push    r12
    push    r13
    sub     rsp, 32                     # entry 8 - 24 - 32 = 0 mod16
    mov     rbx, rdi
    mov     r12, qword ptr [rbx + CL_PLAYER]
    test    r12, r12
    jz      .Lcfsc_fail
    lea     r13, [rbx + CL_CAM]
    mov     rdi, r12
    call    player_get_x
    movsd   qword ptr [rsp + 0], xmm0
    mov     rdi, r12
    call    player_get_y
    addsd   xmm0, qword ptr [rip + cf_eye_height]
    movsd   qword ptr [rsp + 8], xmm0
    mov     rdi, r12
    call    player_get_z
    movsd   qword ptr [rsp + 16], xmm0
    mov     rdi, r13
    movsd   xmm0, qword ptr [rsp + 0]
    movsd   xmm1, qword ptr [rsp + 8]
    movsd   xmm2, qword ptr [rsp + 16]
    call    camera_set_position
    test    eax, eax
    jz      .Lcfsc_fail
    mov     rdi, r12
    call    player_get_yaw
    movsd   qword ptr [rsp + 0], xmm0
    mov     rdi, r12
    call    player_get_pitch
    movapd  xmm1, xmm0
    movsd   xmm0, qword ptr [rsp + 0]
    mov     rdi, r13
    call    camera_set_rotation
    test    eax, eax
    jz      .Lcfsc_fail
    mov     eax, 1
    jmp     .Lcfsc_done
.Lcfsc_fail:
    xor     eax, eax
.Lcfsc_done:
    add     rsp, 32
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lcfsc_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
.global client_apply_input
.type client_apply_input, @function
client_apply_input:
    test    rdi, rdi
    jz      .Lcfai_bad
    test    rsi, rsi
    jz      .Lcfai_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 24                     # 8 - 32 - 24 = 0 mod16
    mov     rbx, rdi                    # client
    mov     r12, rsi                    # input
    mov     r13, qword ptr [rbx + CL_PLAYER]
    test    r13, r13
    jz      .Lcfai_bad_restore
    # mouse deltas -> scaled look deltas
    mov     rdi, r12
    mov     rsi, rsp                    # out dx,dy at [rsp]
    call    input_take_mouse
    test    eax, eax
    jz      .Lcfai_bad_restore
    mov     eax, dword ptr [rsp]
    cvtsi2sd xmm0, eax
    mulsd   xmm0, qword ptr [rbx + CL_SENS]
    movsd   qword ptr [rsp + 8], xmm0   # dYaw
    mov     eax, dword ptr [rsp + 4]
    cvtsi2sd xmm0, eax
    mulsd   xmm0, qword ptr [rbx + CL_SENS]
    movsd   qword ptr [rsp + 16], xmm0  # dPitch
    mov     rdi, r13
    call    player_get_yaw
    addsd   xmm0, qword ptr [rsp + 8]
    movsd   qword ptr [rsp + 8], xmm0   # new yaw
    mov     rdi, r13
    call    player_get_pitch
    addsd   xmm0, qword ptr [rsp + 16]
    maxsd   xmm0, qword ptr [rip + cf_pitch_min]
    minsd   xmm0, qword ptr [rip + cf_pitch_max]
    movapd  xmm1, xmm0
    movsd   xmm0, qword ptr [rsp + 8]
    mov     rdi, r13
    call    player_set_rotation
    test    eax, eax
    jz      .Lcfai_bad_restore
    # movement intent
    mov     rdi, r12
    call    input_movement              # eax fwd, edx strafe, ecx flags
    mov     r8d, ecx
    mov     r9d, edx
    mov     esi, eax
    mov     edx, r9d
    mov     ecx, r8d
    mov     rdi, r13
    call    player_control_apply
    test    eax, eax
    js      .Lcfai_bad_restore
    mov     rdi, r12
    call    input_take_hotbar
    test    eax, eax
    jz      .Lcfai_hot_done
    add     eax, dword ptr [rbx + CL_HOTSEL]
    mov     ecx, eax
    mov     eax, ecx
    cdq
    mov     esi, 9
    idiv    esi
    test    edx, edx
    jns     .Lcfai_hot_ok
    add     edx, 9
.Lcfai_hot_ok:
    mov     dword ptr [rbx + CL_HOTSEL], edx
    # Slice 53 fix: keep PlayerInventory selectedSlot in sync with hotbar scroll
    mov     rdi, r13
    mov     esi, edx
    call    player_set_selected_slot
    test    eax, eax
    jz      .Lcfai_bad_restore
.Lcfai_hot_done:
    mov     eax, 1
    jmp     .Lcfai_done
.Lcfai_bad_restore:
    mov     rax, -1
.Lcfai_done:
    add     rsp, 24
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lcfai_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
.global client_set_sensitivity
.type client_set_sensitivity, @function
client_set_sensitivity:
    test    rdi, rdi
    jz      .Lcfss_bad
    ucomisd xmm0, qword ptr [rip + cf_zero]
    jbe     .Lcfss_bad
    ucomisd xmm0, qword ptr [rip + cf_sens_max]
    ja      .Lcfss_bad
    movsd   qword ptr [rdi + CL_SENS], xmm0
    mov     eax, 1
    ret
.Lcfss_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
.global client_set_day_time
.type client_set_day_time, @function
client_set_day_time:
    test    rdi, rdi
    jz      .Lcfdt_bad
    mov     qword ptr [rdi + CL_DAYTIME], rsi
    mov     eax, 1
    ret
.Lcfdt_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# client_set_weather(rdi=client, xmm0=rainRaw, xmm1=thunderRaw) -> eax 1
#   Clamps both levels to [0,1] (Level.setRainLevel / setThunderLevel clamp).
# ---------------------------------------------------------------------------
.global client_set_weather
.type client_set_weather, @function
client_set_weather:
    test    rdi, rdi
    jz      .Lcfwx_bad
    movsd   xmm2, qword ptr [rip + cf_zero]
    movsd   xmm3, qword ptr [rip + cf_one]
    maxsd   xmm0, xmm2
    minsd   xmm0, xmm3
    maxsd   xmm1, xmm2
    minsd   xmm1, xmm3
    movsd   qword ptr [rdi + CL_RAIN], xmm0
    movsd   qword ptr [rdi + CL_THUNDER], xmm1
    mov     eax, 1
    ret
.Lcfwx_bad:
    xor     eax, eax
    ret

.global client_get_rain_level
.type client_get_rain_level, @function
client_get_rain_level:
    xorpd   xmm0, xmm0
    test    rdi, rdi
    jz      .Lcfgr_ret
    movsd   xmm0, qword ptr [rdi + CL_RAIN]
.Lcfgr_ret:
    ret

.global client_get_thunder_level
.type client_get_thunder_level, @function
client_get_thunder_level:
    xorpd   xmm0, xmm0
    test    rdi, rdi
    jz      .Lcfgt_ret
    movsd   xmm0, qword ptr [rdi + CL_THUNDER]
.Lcfgt_ret:
    ret

# ---------------------------------------------------------------------------
# Slice 44 - official CloudStatus.OFF/FAST/FANCY and cloud range (2..128)
# ---------------------------------------------------------------------------
.global client_set_clouds
.type client_set_clouds, @function
client_set_clouds:
    test    rdi, rdi
    jz      .Lcfclds_bad
    cmp     esi, 2
    ja      .Lcfclds_bad
    mov     dword ptr [rdi + CL_CLOUDS], esi
    mov     eax, 1
    ret
.Lcfclds_bad:
    xor     eax, eax
    ret
.size client_set_clouds, . - client_set_clouds

.global client_get_cloud_status
.type client_get_cloud_status, @function
client_get_cloud_status:
    test    rdi, rdi
    jz      .Lcfcg_null
    mov     eax, dword ptr [rdi + CL_CLOUDS]
    ret
.Lcfcg_null:
    mov     eax, -1
    ret
.size client_get_cloud_status, . - client_get_cloud_status

.global client_set_cloud_range
.type client_set_cloud_range, @function
client_set_cloud_range:
    test    rdi, rdi
    jz      .Lcfcr_bad
    cmp     esi, 2
    jb      .Lcfcr_bad
    cmp     esi, 128
    ja      .Lcfcr_bad
    mov     dword ptr [rdi + CL_CLOUDRANGE], esi
    mov     eax, 1
    ret
.Lcfcr_bad:
    xor     eax, eax
    ret
.size client_set_cloud_range, . - client_set_cloud_range

.global client_get_cloud_range
.type client_get_cloud_range, @function
client_get_cloud_range:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcfgr_range_ret
    mov     eax, dword ptr [rdi + CL_CLOUDRANGE]
.Lcfgr_range_ret:
    ret
.size client_get_cloud_range, . - client_get_cloud_range

# ---------------------------------------------------------------------------
# Slice 45 - official 26.3 fog pass toggle (default on)
# ---------------------------------------------------------------------------
.global client_set_fog
.type client_set_fog, @function
client_set_fog:
    test    rdi, rdi
    jz      .Lcfog_bad
    cmp     esi, 0
    je      .Lcfog_ok
    cmp     esi, 1
    jne     .Lcfog_bad
.Lcfog_ok:
    mov     dword ptr [rdi + CL_FOG], esi
    mov     eax, 1
    ret
.Lcfog_bad:
    xor     eax, eax
    ret
.size client_set_fog, . - client_set_fog

.global client_get_fog
.type client_get_fog, @function
client_get_fog:
    test    rdi, rdi
    jz      .Lcfog_null
    mov     eax, dword ptr [rdi + CL_FOG]
    ret
.Lcfog_null:
    mov     eax, -1
    ret
.size client_get_fog, . - client_get_fog

# ---------------------------------------------------------------------------
# Slice 46 - fog effect flag / fluid override controls
# ---------------------------------------------------------------------------
.global client_set_fog_flags
.type client_set_fog_flags, @function
client_set_fog_flags:
    test    rdi, rdi
    jz      .Lcffg_bad
    cmp     esi, 127
    ja      .Lcffg_bad
    test    esi, esi
    js      .Lcffg_bad
    mov     dword ptr [rdi + CL_FOGFLAGS], esi
    mov     eax, 1
    ret
.Lcffg_bad:
    xor     eax, eax
    ret
.size client_set_fog_flags, . - client_set_fog_flags

.global client_get_fog_flags
.type client_get_fog_flags, @function
client_get_fog_flags:
    test    rdi, rdi
    jz      .Lcffgg_null
    mov     eax, dword ptr [rdi + CL_FOGFLAGS]
    ret
.Lcffgg_null:
    mov     eax, -1
    ret
.size client_get_fog_flags, . - client_get_fog_flags

.global client_set_fog_fluid
.type client_set_fog_fluid, @function
client_set_fog_fluid:
    test    rdi, rdi
    jz      .Lcfff_bad
    cmp     esi, 3
    ja      .Lcfff_bad
    test    esi, esi
    js      .Lcfff_bad
    mov     dword ptr [rdi + CL_FOGFLUID], esi
    mov     eax, 1
    ret
.Lcfff_bad:
    xor     eax, eax
    ret
.size client_set_fog_fluid, . - client_set_fog_fluid

.global client_get_fog_fluid
.type client_get_fog_fluid, @function
client_get_fog_fluid:
    test    rdi, rdi
    jz      .Lcfffg_null
    mov     eax, dword ptr [rdi + CL_FOGFLUID]
    ret
.Lcfffg_null:
    mov     eax, -1
    ret
.size client_get_fog_fluid, . - client_get_fog_fluid

# ---------------------------------------------------------------------------
# Slice 47 - complete official fog effect / environment state controls
# ---------------------------------------------------------------------------
.global client_set_blindness
.type client_set_blindness, @function
client_set_blindness:
    test    rdi, rdi
    jz      .Lcsb_bad
    ucomisd xmm0, xmm0
    jp      .Lcsb_bad
    xorpd   xmm1, xmm1
    ucomisd xmm0, xmm1
    je      .Lcsb_clear
    movsd   qword ptr [rdi + CL_FOG_BLIND_DUR], xmm0
    or      dword ptr [rdi + CL_FOGFLAGS], 4
    mov     eax, 1
    ret
.Lcsb_clear:
    movsd   qword ptr [rdi + CL_FOG_BLIND_DUR], xmm1
    and     dword ptr [rdi + CL_FOGFLAGS], 0xfffffffb
    mov     eax, 1
    ret
.Lcsb_bad:
    xor     eax, eax
    ret
.size client_set_blindness, . - client_set_blindness

.global client_get_blindness
.type client_get_blindness, @function
client_get_blindness:
    test    rdi, rdi
    jz      .Lcgb_null
    movsd   xmm0, qword ptr [rdi + CL_FOG_BLIND_DUR]
    ret
.Lcgb_null:
    xorpd   xmm0, xmm0
    ret
.size client_get_blindness, . - client_get_blindness

.global client_set_darkness
.type client_set_darkness, @function
client_set_darkness:
    test    rdi, rdi
    jz      .Lcsdk_bad
    ucomisd xmm0, xmm0
    jp      .Lcsdk_bad
    maxsd   xmm0, qword ptr [rip + cf_zero]
    minsd   xmm0, qword ptr [rip + cf_one]
    movsd   qword ptr [rdi + CL_FOG_DARK_BLEND], xmm0
    xorpd   xmm1, xmm1
    ucomisd xmm0, xmm1
    je      .Lcsdk_clear
    or      dword ptr [rdi + CL_FOGFLAGS], 8
    mov     eax, 1
    ret
.Lcsdk_clear:
    and     dword ptr [rdi + CL_FOGFLAGS], 0xfffffff7
    mov     eax, 1
    ret
.Lcsdk_bad:
    xor     eax, eax
    ret
.size client_set_darkness, . - client_set_darkness

.global client_get_darkness
.type client_get_darkness, @function
client_get_darkness:
    test    rdi, rdi
    jz      .Lcgdk_null
    movsd   xmm0, qword ptr [rdi + CL_FOG_DARK_BLEND]
    ret
.Lcgdk_null:
    xorpd   xmm0, xmm0
    ret
.size client_get_darkness, . - client_get_darkness

.global client_set_night_vision
.type client_set_night_vision, @function
client_set_night_vision:
    test    rdi, rdi
    jz      .Lcsnv_bad
    ucomisd xmm0, xmm0
    jp      .Lcsnv_bad
    maxsd   xmm0, qword ptr [rip + cf_zero]
    minsd   xmm0, qword ptr [rip + cf_one]
    movsd   qword ptr [rdi + CL_FOG_NV_SCALE], xmm0
    xorpd   xmm1, xmm1
    ucomisd xmm0, xmm1
    je      .Lcsnv_clear
    or      dword ptr [rdi + CL_FOGFLAGS], 16
    mov     eax, 1
    ret
.Lcsnv_clear:
    and     dword ptr [rdi + CL_FOGFLAGS], 0xffffffef
    mov     eax, 1
    ret
.Lcsnv_bad:
    xor     eax, eax
    ret
.size client_set_night_vision, . - client_set_night_vision

.global client_get_night_vision
.type client_get_night_vision, @function
client_get_night_vision:
    test    rdi, rdi
    jz      .Lcgnv_null
    movsd   xmm0, qword ptr [rdi + CL_FOG_NV_SCALE]
    ret
.Lcgnv_null:
    xorpd   xmm0, xmm0
    ret
.size client_get_night_vision, . - client_get_night_vision

.global client_set_water_vision
.type client_set_water_vision, @function
client_set_water_vision:
    test    rdi, rdi
    jz      .Lcswv_bad
    ucomisd xmm0, xmm0
    jp      .Lcswv_bad
    maxsd   xmm0, qword ptr [rip + cf_zero]
    minsd   xmm0, qword ptr [rip + cf_one]
    movsd   qword ptr [rdi + CL_FOG_WATERVISION], xmm0
    mov     eax, 1
    ret
.Lcswv_bad:
    xor     eax, eax
    ret
.size client_set_water_vision, . - client_set_water_vision

.global client_get_water_vision
.type client_get_water_vision, @function
client_get_water_vision:
    test    rdi, rdi
    jz      .Lcgwv_null
    movsd   xmm0, qword ptr [rdi + CL_FOG_WATERVISION]
    ret
.Lcgwv_null:
    xorpd   xmm0, xmm0
    ret
.size client_get_water_vision, . - client_get_water_vision

.global client_set_darken_world
.type client_set_darken_world, @function
client_set_darken_world:
    test    rdi, rdi
    jz      .Lcsdw_bad
    ucomisd xmm0, xmm0
    jp      .Lcsdw_bad
    maxsd   xmm0, qword ptr [rip + cf_zero]
    minsd   xmm0, qword ptr [rip + cf_one]
    movsd   qword ptr [rdi + CL_FOG_DARKEN], xmm0
    mov     eax, 1
    ret
.Lcsdw_bad:
    xor     eax, eax
    ret
.size client_set_darken_world, . - client_set_darken_world

.global client_get_darken_world
.type client_get_darken_world, @function
client_get_darken_world:
    test    rdi, rdi
    jz      .Lcgdw_null
    movsd   xmm0, qword ptr [rdi + CL_FOG_DARKEN]
    ret
.Lcgdw_null:
    xorpd   xmm0, xmm0
    ret
.size client_get_darken_world, . - client_get_darken_world

.global client_set_void_range
.type client_set_void_range, @function
client_set_void_range:
    test    rdi, rdi
    jz      .Lcsvr_bad
    ucomisd xmm0, xmm0
    jp      .Lcsvr_bad
    xorpd   xmm1, xmm1
    ucomisd xmm0, xmm1
    jbe     .Lcsvr_bad
    movsd   qword ptr [rdi + CL_FOG_VOID_RANGE], xmm0
    mov     eax, 1
    ret
.Lcsvr_bad:
    xor     eax, eax
    ret
.size client_set_void_range, . - client_set_void_range

.global client_get_void_range
.type client_get_void_range, @function
client_get_void_range:
    test    rdi, rdi
    jz      .Lcgvr_null
    movsd   xmm0, qword ptr [rdi + CL_FOG_VOID_RANGE]
    ret
.Lcgvr_null:
    xorpd   xmm0, xmm0
    ret
.size client_get_void_range, . - client_get_void_range

.global client_set_min_y
.type client_set_min_y, @function
client_set_min_y:
    test    rdi, rdi
    jz      .Lcsmy_bad
    mov     dword ptr [rdi + CL_FOG_MINY], esi
    mov     eax, 1
    ret
.Lcsmy_bad:
    xor     eax, eax
    ret
.size client_set_min_y, . - client_set_min_y

.global client_get_min_y
.type client_get_min_y, @function
client_get_min_y:
    test    rdi, rdi
    jz      .Lcgmy_null
    mov     eax, dword ptr [rdi + CL_FOG_MINY]
    ret
.Lcgmy_null:
    mov     eax, -1
    ret
.size client_get_min_y, . - client_get_min_y

.global client_set_fog_skylight
.type client_set_fog_skylight, @function
client_set_fog_skylight:
    test    rdi, rdi
    jz      .Lcssl_bad
    cmp     esi, 15
    ja      .Lcssl_bad
    mov     dword ptr [rdi + CL_FOG_SKYLIGHT], esi
    mov     eax, 1
    ret
.Lcssl_bad:
    xor     eax, eax
    ret
.size client_set_fog_skylight, . - client_set_fog_skylight

.global client_get_fog_skylight
.type client_get_fog_skylight, @function
client_get_fog_skylight:
    test    rdi, rdi
    jz      .Lcgsl_null
    mov     eax, dword ptr [rdi + CL_FOG_SKYLIGHT]
    ret
.Lcgsl_null:
    mov     eax, -1
    ret
.size client_get_fog_skylight, . - client_get_fog_skylight

# ---------------------------------------------------------------------------
.global client_set_radius
.type client_set_radius, @function
client_set_radius:
    test    rdi, rdi
    jz      .Lcfsr_bad
    cmp     esi, 16
    ja      .Lcfsr_bad
    test    esi, esi
    js      .Lcfsr_bad
    mov     dword ptr [rdi + CL_RADIUS], esi
    mov     eax, 1
    ret
.Lcfsr_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
.global client_resize
.type client_resize, @function
client_resize:
    test    rdi, rdi
    jz      .Lcfrs_bad_direct
    test    esi, esi
    jle     .Lcfrs_bad_direct
    test    edx, edx
    jle     .Lcfrs_bad_direct
    push    rbx
    push    r12
    push    r13
    # entry 8 - 24 = 0 mod16
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    cvtsi2sd xmm1, r12d
    cvtsi2sd xmm0, r13d
    divsd   xmm1, xmm0                  # aspect = w/h
    lea     rdi, [rbx + CL_CAM]
    movsd   xmm0, qword ptr [rdi + CAM_FOV]
    movsd   xmm2, qword ptr [rdi + CAM_NEAR]
    movsd   xmm3, qword ptr [rdi + CAM_FAR]
    call    camera_set_projection
    test    eax, eax
    jz      .Lcfrs_bad
    mov     dword ptr [rbx + CL_W], r12d
    mov     dword ptr [rbx + CL_H], r13d
    mov     eax, 1
    jmp     .Lcfrs_done
.Lcfrs_bad:
    xor     eax, eax
.Lcfrs_done:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lcfrs_bad_direct:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
.global client_render
.type client_render, @function
client_render:
    test    rdi, rdi
    jz      .Lcfr_bad_direct
    push    rbx
    sub     rsp, 224                    # entry 8 - 8 - 224 = 0 mod16; RT(192)+temps
    mov     rbx, rdi
    cmp     qword ptr [rbx + CL_WORLD], 0
    je      .Lcfr_bad
    cmp     qword ptr [rbx + CL_TABLE], 0
    je      .Lcfr_bad
    cmp     qword ptr [rbx + CL_FB], 0
    je      .Lcfr_bad
    cmp     qword ptr [rbx + CL_ZBUF], 0
    je      .Lcfr_bad
    mov     rdi, qword ptr [rbx + CL_DAYTIME]
    call    daynight_sky_top
    mov     dword ptr [rsp + 64], eax   # sky top
    mov     rdi, qword ptr [rbx + CL_DAYTIME]
    call    daynight_sky_bottom
    mov     dword ptr [rsp + 68], eax   # sky bottom
    # fill RenderTarget at rsp+0..63
    mov     rax, qword ptr [rbx + CL_FB]
    mov     qword ptr [rsp + RT_FB], rax
    mov     rax, qword ptr [rbx + CL_ZBUF]
    mov     qword ptr [rsp + RT_ZBUF], rax
    mov     eax, dword ptr [rbx + CL_W]
    mov     dword ptr [rsp + RT_W], eax
    mov     eax, dword ptr [rbx + CL_H]
    mov     dword ptr [rsp + RT_H], eax
    mov     eax, dword ptr [rbx + CL_RADIUS]
    mov     dword ptr [rsp + RT_RADIUS], eax
    mov     eax, dword ptr [rsp + 64]
    mov     dword ptr [rsp + RT_SKYTOP], eax
    mov     eax, dword ptr [rsp + 68]
    mov     dword ptr [rsp + RT_SKYBOT], eax
    mov     eax, dword ptr [rbx + CL_CLOUDRANGE]
    mov     dword ptr [rsp + RT_CLOUDRANGE], eax
    # Slice 47: copy fog effect/environment state to RT ext2
    movsd   xmm0, qword ptr [rbx + CL_FOG_WATERVISION]
    movsd   qword ptr [rsp + RT_FOG_WATERVISION], xmm0
    movsd   xmm0, qword ptr [rbx + CL_FOG_DARKEN]
    movsd   qword ptr [rsp + RT_FOG_DARKEN], xmm0
    movsd   xmm0, qword ptr [rbx + CL_FOG_VOID_RANGE]
    movsd   qword ptr [rsp + RT_FOG_VOIDRANGE], xmm0
    mov     eax, dword ptr [rbx + CL_FOG_MINY]
    mov     dword ptr [rsp + RT_FOG_MINY], eax
    mov     eax, dword ptr [rbx + CL_FOG_SKYLIGHT]
    mov     dword ptr [rsp + RT_FOG_SKYLIGHT], eax
    # Slice 46: zero extended fog fields and default deltaTicks=1.0
    mov     qword ptr [rsp + RT_FOGFLUID], 0    # fluid + flags dwords
    mov     dword ptr [rsp + RT_FOGBOSS], 0
    movsd   xmm0, qword ptr [rip + cf_one]
    movsd   qword ptr [rsp + RT_FOGDELTA], xmm0
    mov     eax, 5                              # bit0 gradient + bit2 official sky
    cmp     dword ptr [rbx + CL_FOG], 0
    je      .Lcfr_no_fogbit
    or      eax, 64                             # Slice 45: bit6 official fog pass
    or      eax, 128                            # Slice 46: bit7 extended fog fields valid
    or      eax, 256                            # Slice 47: bit8 fog effects extension valid
.Lcfr_no_fogbit:
    mov     ecx, dword ptr [rbx + CL_CLOUDS]
    test    ecx, ecx
    jz      .Lcfr_flags_ok                      # OFF: no CloudRenderer pass
    or      eax, 16                             # bit4 CloudRenderer FANCY/FAST geometry
    cmp     ecx, 1
    jne     .Lcfr_flags_ok
    or      eax, 32                             # bit5 FAST: flat mesh, cull off
.Lcfr_flags_ok:
    mov     dword ptr [rsp + RT_FLAGS], eax
    # Slice 48: when a dimension profile is active copy its EnvironmentAttributes
    # distances into RT ext3 and set flags bit9 (0x200).
    mov     edi, dword ptr [rbx + CL_FOG_DIM]
    test    edi, edi
    js      .Lcfr_no_dim
    call    dimension_env_get
    test    rax, rax
    jz      .Lcfr_no_dim
    movsd   xmm0, qword ptr [rax + DE_FOG_START]
    movsd   qword ptr [rsp + RT_FOG_START], xmm0
    movsd   xmm0, qword ptr [rax + DE_FOG_END]
    movsd   qword ptr [rsp + RT_FOG_END], xmm0
    movsd   xmm0, qword ptr [rax + DE_SKY_FOG_END]
    movsd   qword ptr [rsp + RT_SKY_END], xmm0
    movsd   xmm0, qword ptr [rax + DE_CLOUD_FOG_END]
    movsd   qword ptr [rsp + RT_CLOUD_END], xmm0
    mov     edx, dword ptr [rax + DE_ID]
    mov     dword ptr [rsp + RT_DIM_ID], edx
    or      dword ptr [rsp + RT_FLAGS], 512
.Lcfr_no_dim:
    # Slice 46: propagate fog fluid override and effect flags; spectator game
    # mode automatically adds FogParameters flag bit0.
    mov     eax, dword ptr [rbx + CL_FOGFLUID]
    mov     dword ptr [rsp + RT_FOGFLUID], eax
    mov     eax, dword ptr [rbx + CL_FOGFLAGS]
    and     eax, 127
    test    eax, 64
    jz      .Lcfr_no_boss
    mov     dword ptr [rsp + RT_FOGBOSS], 1
.Lcfr_no_boss:
    and     eax, 63
    mov     dword ptr [rsp + RT_FOGFLAGS], eax
    mov     rdi, qword ptr [rbx + CL_PLAYER]
    test    rdi, rdi
    jz      .Lcfr_no_spec
    call    player_get_game_mode
    cmp     eax, 3
    jne     .Lcfr_no_spec
    or      dword ptr [rsp + RT_FOGFLAGS], 1
.Lcfr_no_spec:
    mov     qword ptr [rsp + RT_QUADS], 0
    mov     qword ptr [rsp + RT_TRIS], 0
    mov     rax, qword ptr [rbx + CL_DAYTIME]
    mov     qword ptr [rsp + RT_TIME], rax
    test    dword ptr [rsp + RT_FLAGS], 4
    jz      .Lcfr_no_wx
    movsd   xmm0, qword ptr [rbx + CL_RAIN]
    movsd   qword ptr [rsp + RT_RAIN], xmm0
    movsd   xmm1, qword ptr [rbx + CL_THUNDER]
    movsd   qword ptr [rsp + RT_THUNDER], xmm1
    or      dword ptr [rsp + RT_FLAGS], 8
.Lcfr_no_wx:
    # Slice 44: OFF/FAST/FANCY all use the official sky pass; world_render_frame
    # disables the legacy flat mask when flags bit4 is set and runs CloudRenderer
    # (FANCY extruded or FAST flat mesh) after terrain.  The global flat switch
    # is left untouched/restored to 1 by world_render_frame.
    # OFF disables the legacy flat cloud plane for the sky pass; FAST/FANCY
    # let world_render_frame suppress it around the official sky pass via bit4.
    xor     edi, edi
    cmp     dword ptr [rbx + CL_CLOUDS], 0
    setne   dil
    call    sky_set_flat_cloud
    mov     rdi, qword ptr [rbx + CL_WORLD]
    mov     rsi, qword ptr [rbx + CL_TABLE]
    lea     rdx, [rbx + CL_CAM]
    mov     rcx, rsp
    call    world_render_frame
    mov     dword ptr [rsp + 192], eax
    mov     edi, 1
    call    sky_set_flat_cloud
    mov     eax, dword ptr [rsp + 192]
    test    eax, eax
    js      .Lcfr_bad
    mov     rdx, qword ptr [rsp + RT_QUADS]
    mov     qword ptr [rbx + CL_QUADS], rdx
    mov     rdx, qword ptr [rsp + RT_TRIS]
    mov     qword ptr [rbx + CL_TRIS], rdx
    mov     dword ptr [rsp + 196], eax  # preserve quads return across HUD
    cmp     dword ptr [rbx + CL_HUD], 0
    je      .Lcfr_done
    mov     rdi, rbx
    call    .Lcfr_draw_hud
    mov     eax, dword ptr [rsp + 196]
    jmp     .Lcfr_done
.Lcfr_bad:
    mov     rax, -1
.Lcfr_done:
    add     rsp, 224
    pop     rbx
    ret
.Lcfr_bad_direct:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
.global client_frame_step
.type client_frame_step, @function
client_frame_step:
    test    rdi, rdi
    jz      .Lcffs_bad_direct
    test    rsi, rsi
    jz      .Lcffs_bad_direct
    push    rbx
    push    r12
    sub     rsp, 8                      # 8 - 16 - 8 = 0 mod16
    mov     rbx, rdi
    mov     r12, rsi
    mov     rdi, rbx
    mov     rsi, r12
    call    client_apply_input
    test    eax, eax
    jle     .Lcffs_bad
    mov     rdi, rbx
    call    client_sync_camera
    test    eax, eax
    jz      .Lcffs_bad
    # Slice 48: official LocalPlayer waterVisionTime update + getWaterVision
    mov     rdi, rbx
    call    client_water_vision_tick
    # Slice 50: advance THE_END clock and tick official EndFlashState
    call    end_flash_global_tick_next
    # Slice 51: tick global End gateway beamAnimationTick + gameTime
    call    end_gateway_global_tick_next
    mov     rdi, rbx
    call    client_render
    test    eax, eax
    js      .Lcffs_bad
    inc     qword ptr [rbx + CL_FRAMES]
    jmp     .Lcffs_done
.Lcffs_bad:
    mov     rax, -1
.Lcffs_done:
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Lcffs_bad_direct:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
.global client_frame_count
.type client_frame_count, @function
client_frame_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcfcount_ret
    mov     rax, qword ptr [rdi + CL_FRAMES]
.Lcfcount_ret:
    ret

.global client_last_quads
.type client_last_quads, @function
client_last_quads:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcfq_ret
    mov     rax, qword ptr [rdi + CL_QUADS]
.Lcfq_ret:
    ret

.global client_last_triangles
.type client_last_triangles, @function
client_last_triangles:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcft_ret
    mov     rax, qword ptr [rdi + CL_TRIS]
.Lcft_ret:
    ret

# ---------------------------------------------------------------------------
.global client_set_inventory
.type client_set_inventory, @function
client_set_inventory:
    test    rdi, rdi
    jz      .Lcsi_bad
    mov     qword ptr [rdi + CL_INV], rsi
    mov     eax, 1
    ret
.Lcsi_bad:
    xor     eax, eax
    ret

.global client_toggle_inventory
.type client_toggle_inventory, @function
client_toggle_inventory:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcti_ret
    mov     eax, dword ptr [rdi + CL_INVOPEN]
    xor     eax, 1
    mov     dword ptr [rdi + CL_INVOPEN], eax
.Lcti_ret:
    ret

.global client_enable_hud
.type client_enable_hud, @function
client_enable_hud:
    test    rdi, rdi
    jz      .Lceh_bad
    mov     dword ptr [rdi + CL_HUD], 1
    mov     dword ptr [rdi + CL_CLOUDS], 2
    mov     eax, 1
    ret
.Lceh_bad:
    xor     eax, eax
    ret

.global client_get_hotbar
.type client_get_hotbar, @function
client_get_hotbar:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcgh_ret
    mov     eax, dword ptr [rdi + CL_HOTSEL]
.Lcgh_ret:
    ret

.global client_set_hotbar
.type client_set_hotbar, @function
client_set_hotbar:
    test    rdi, rdi
    jz      .Lcsh_bad
    cmp     esi, 9
    jae     .Lcsh_bad
    mov     dword ptr [rdi + CL_HOTSEL], esi
    mov     eax, 1
    ret
.Lcsh_bad:
    xor     eax, eax
    ret

# Public HUD-only entry (used by selftest34 and headless preview tools).
.global client_paint_hud
.type client_paint_hud, @function
client_paint_hud:
    test    rdi, rdi
    jz      .Lcph_bad
    jmp     .Lcfr_draw_hud
.Lcph_bad:
    xor     eax, eax
    ret

# Internal HUD painter: rdi=client.  Draws crosshair, 9-slot hotbar,
# block icons/counts, selected block name tooltip and first-person held block.
.Lcfr_draw_hud:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 96
    mov     rbx, qword ptr [rdi + CL_FB]
    mov     r12d, dword ptr [rdi + CL_W]
    mov     r13d, dword ptr [rdi + CL_H]
    mov     r14d, dword ptr [rdi + CL_HOTSEL]
    mov     r15, qword ptr [rdi + CL_INV]
    mov     rax, qword ptr [rdi + CL_PLAYER]
    mov     qword ptr [rsp + 88], rax          # Slice 55: player for survival HUD
    mov     eax, dword ptr [rdi + CL_INVOPEN]
    mov     dword ptr [rsp + 0], eax
    # Slice 53: main arm (0 right / 1 left) from Player+PL_MAIN_ARM
    xor     eax, eax
    mov     rcx, qword ptr [rdi + CL_PLAYER]
    test    rcx, rcx
    jz      .Lhud_arm_ready
    mov     eax, dword ptr [rcx + 100]
    cmp     eax, 1
    jbe     .Lhud_arm_ready
    xor     eax, eax
.Lhud_arm_ready:
    mov     dword ptr [rsp + 64], eax
    # inventory screen replaces the in-world HUD (vanilla screen overlay)
    mov     eax, dword ptr [rsp + 0]
    test    eax, eax
    jz      .Lhud_world_ui
    test    r15, r15
    jz      .Lhud_world_ui
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     rcx, r15
    call    .Lcfr_draw_inv_screen
    jmp     .Lhud_done
.Lhud_world_ui:
    # Slice 55: survival HUD (armor/hearts/hunger/XP/boss bar) under the HUD
    mov     rcx, qword ptr [rsp + 88]
    test    rcx, rcx
    jz      .Lhud_no_survival
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    call    hud_survival_draw
.Lhud_no_survival:
    # official crosshair (15x15), centered
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, r12d
    sub     ecx, 15
    sar     ecx, 1
    mov     r8d, r13d
    sub     r8d, 15
    sar     r8d, 1
    mov     r9d, 2
    call    gui_draw_sprite
    # official hotbar (182x22) bottom-centered + selection (24x23)
    mov     eax, r12d
    sub     eax, 182
    sar     eax, 1
    mov     dword ptr [rsp + 4], eax          # hotbar x0
    mov     eax, r13d
    sub     eax, 22
    mov     dword ptr [rsp + 8], eax          # hotbar y0
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, dword ptr [rsp + 4]
    mov     r8d, dword ptr [rsp + 8]
    xor     r9d, r9d
    call    gui_draw_sprite
    mov     ecx, dword ptr [rsp + 4]
    dec     ecx
    imul    eax, r14d, 20
    add     ecx, eax
    mov     r8d, dword ptr [rsp + 8]
    dec     r8d
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     r9d, 1
    call    gui_draw_sprite
    # Slice 53: offhand HUD slot (official hotbar_offhand_left/right.png)
    test    r15, r15
    jz      .Lhud_hotbar_icons
    mov     eax, dword ptr [r15 + 40 * 32 + 4]
    test    eax, eax
    jle     .Lhud_hotbar_icons
    mov     dword ptr [rsp + 80], eax          # offhand count
    mov     eax, dword ptr [r15 + 40 * 32 + 0]
    mov     dword ptr [rsp + 84], eax          # offhand itemId
    mov     eax, dword ptr [rsp + 64]          # mainArm
    xor     eax, 1                             # offhandArm: 1=left,0=right
    test    eax, eax
    jnz     .Lhud_off_left
    # offhand on the right: sprite x=w/2+91, icon x=w/2+101, y=h-19
    mov     ecx, r12d
    sar     ecx, 1
    add     ecx, 91
    mov     r8d, r13d
    sub     r8d, 23
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     r9d, 6
    call    gui_draw_sprite
    mov     eax, r12d
    sar     eax, 1
    add     eax, 101
    mov     dword ptr [rsp + 72], eax
    jmp     .Lhud_off_icon
.Lhud_off_left:
    # offhand on the left: sprite x=w/2-120, icon x=w/2-117, y=h-19
    mov     ecx, r12d
    sar     ecx, 1
    sub     ecx, 120
    mov     r8d, r13d
    sub     r8d, 23
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     r9d, 5
    call    gui_draw_sprite
    mov     eax, r12d
    sar     eax, 1
    sub     eax, 117
    mov     dword ptr [rsp + 72], eax
.Lhud_off_icon:
    mov     eax, r13d
    sub     eax, 19
    mov     dword ptr [rsp + 76], eax
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, dword ptr [rsp + 72]
    mov     r8d, dword ptr [rsp + 76]
    mov     r9d, dword ptr [rsp + 84]
    call    gui_draw_icon
    lea     rdi, [rsp + 32]
    mov     esi, dword ptr [rsp + 80]
    call    dbg_u32_to_dec
    lea     rdi, [rsp + 32]
    mov     esi, 1
    call    gui_text_width
    mov     ecx, dword ptr [rsp + 72]
    add     ecx, 17
    sub     ecx, eax
    mov     r8d, dword ptr [rsp + 76]
    add     r8d, 9
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    lea     r9, [rsp + 32]
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00ffffff
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    gui_draw_text
    add     rsp, 32
.Lhud_hotbar_icons:
    # 9 hotbar slots: icon x = w/2 - 88 + i*20, y = h - 19
    mov     dword ptr [rsp + 12], 0
.Lhud_slot:
    cmp     dword ptr [rsp + 12], 9
    jge     .Lhud_name
    mov     eax, dword ptr [rsp + 12]
    imul    ecx, eax, 20
    mov     edx, r12d
    sar     edx, 1
    sub     edx, 88
    add     edx, ecx
    mov     dword ptr [rsp + 16], edx         # ix
    mov     edx, r13d
    sub     edx, 19
    mov     dword ptr [rsp + 20], edx         # iy
    mov     eax, dword ptr [rsp + 12]
    lea     rcx, [rip + cf_hotbar_states]
    mov     eax, dword ptr [rcx + rax*4]
    mov     dword ptr [rsp + 24], eax         # state
    test    r15, r15
    jz      .Lhud_draw_icon
    mov     eax, dword ptr [rsp + 12]
    shl     rax, 5
    lea     rcx, [r15 + rax]
    mov     edx, dword ptr [rcx + 4]
    test    edx, edx
    jle     .Lhud_slot_next
    mov     dword ptr [rsp + 28], edx         # count
.Lhud_draw_icon:
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, dword ptr [rsp + 16]
    mov     r8d, dword ptr [rsp + 20]
    mov     r9d, dword ptr [rsp + 24]
    call    gui_draw_icon
    test    r15, r15
    jz      .Lhud_slot_next
    mov     esi, dword ptr [rsp + 28]
    test    esi, esi
    jle     .Lhud_slot_next
    lea     rdi, [rsp + 32]
    call    dbg_u32_to_dec
    lea     rdi, [rsp + 32]
    mov     esi, 1
    call    gui_text_width
    mov     ecx, dword ptr [rsp + 16]
    add     ecx, 17
    sub     ecx, eax
    mov     r8d, dword ptr [rsp + 20]
    add     r8d, 9
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    lea     r9, [rsp + 32]
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00ffffff
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    gui_draw_text
    add     rsp, 32
.Lhud_slot_next:
    inc     dword ptr [rsp + 12]
    jmp     .Lhud_slot
.Lhud_name:
    # selected block name (vanilla font, centered above hotbar)
    lea     rax, [rip + cf_block_names]
    mov     r9, qword ptr [rax + r14*8]
    mov     qword ptr [rsp + 48], r9
    mov     rdi, r9
    mov     esi, 1
    call    gui_text_width
    mov     ecx, r12d
    sub     ecx, eax
    sar     ecx, 1
    mov     r8d, r13d
    sub     r8d, 45
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     r9, qword ptr [rsp + 48]
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00ffffff
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    gui_draw_text
    add     rsp, 32
    # first-person held block (main-hand side) when screen is tall enough
    cmp     r13d, 120
    jl      .Lhud_done
    cmp     r12d, 160
    jl      .Lhud_done
    test    r15, r15
    jz      .Lhud_done
    mov     eax, r14d
    shl     rax, 5
    lea     rcx, [r15 + rax]
    cmp     dword ptr [rcx + 4], 0
    jle     .Lhud_off_held
    mov     edx, dword ptr [rcx + 0]           # actual selected itemId
    xor     r8d, r8d
.Lhud_mh_scan:
    cmp     r8d, 9
    jge     .Lhud_off_held
    lea     rax, [rip + cf_hotbar_states]
    cmp     dword ptr [rax + r8*4], edx
    je      .Lhud_mh_found
    inc     r8d
    jmp     .Lhud_mh_scan
.Lhud_mh_found:
    mov     ecx, dword ptr [rax + r8*4]
    mov     r9d, dword ptr [rsp + 64]          # side = mainArm
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    call    .Lcfr_draw_held
.Lhud_off_held:
    # Slice 53: offhand first-person held block on the opposite side
    mov     eax, dword ptr [r15 + 40 * 32 + 4]
    test    eax, eax
    jle     .Lhud_done
    mov     ecx, dword ptr [r15 + 40 * 32 + 0] # offhand itemId
    xor     edx, edx
.Lhud_oh_scan:
    cmp     edx, 9
    jge     .Lhud_done
    lea     rax, [rip + cf_hotbar_states]
    cmp     dword ptr [rax + rdx*4], ecx
    je      .Lhud_oh_found
    inc     edx
    jmp     .Lhud_oh_scan
.Lhud_oh_found:
    lea     rax, [rip + cf_hotbar_states]
    mov     ecx, dword ptr [rax + rdx*4]
    mov     r9d, dword ptr [rsp + 64]
    xor     r9d, 1                             # offhand side
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    call    .Lcfr_draw_held
.Lhud_done:
    add     rsp, 96
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# Draw an isometric textured held block anchored near the bottom-right.
# rdi=fb, esi=w, edx=h, ecx=blockState
.Lcfr_draw_held:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 64
    mov     r12, rdi
    mov     r13d, esi
    mov     r14d, edx
    mov     r15d, ecx
    mov     qword ptr [rsp + 0], r12
    mov     dword ptr [rsp + 8], r13d
    mov     dword ptr [rsp + 12], r14d
    mov     dword ptr [rsp + 16], r15d
    mov     dword ptr [rsp + 60], r9d   # side: 0 right anchor, 1 left anchor
    mov     eax, r13d
    sub     eax, 78
    cmp     dword ptr [rsp + 60], 0
    je      .Lheld_x0_ok
    mov     eax, 20                     # left-handed anchor
.Lheld_x0_ok:
    mov     dword ptr [rsp + 20], eax   # x0
    mov     eax, r14d
    sub     eax, 88
    mov     dword ptr [rsp + 24], eax   # y0
    # py = y0 - 1
    mov     eax, dword ptr [rsp + 24]
    dec     eax
    mov     dword ptr [rsp + 32], eax
.Lheld_row:
    mov     eax, dword ptr [rsp + 32]
    mov     ecx, dword ptr [rsp + 24]
    add     ecx, 66
    cmp     eax, ecx
    jge     .Lheld_done
    cmp     eax, 0
    jl      .Lheld_next_row
    cmp     eax, dword ptr [rsp + 12]
    jge     .Lheld_next_row
    mov     eax, dword ptr [rsp + 20]
    dec     eax
    mov     dword ptr [rsp + 28], eax
.Lheld_col:
    mov     eax, dword ptr [rsp + 28]
    mov     ecx, dword ptr [rsp + 20]
    add     ecx, 58
    cmp     eax, ecx
    jge     .Lheld_next_row
    cmp     eax, 0
    jl      .Lheld_next_col
    cmp     eax, dword ptr [rsp + 8]
    jge     .Lheld_next_col
    # dx = px - x0, dy = py - y0
    sub     eax, dword ptr [rsp + 20]
    mov     dword ptr [rsp + 36], eax   # dx
    mov     ecx, dword ptr [rsp + 32]
    sub     ecx, dword ptr [rsp + 24]
    mov     dword ptr [rsp + 40], ecx   # dy
    mov     dword ptr [rsp + 44], 0     # face
    # ---- top diamond: |dx-28| + 2*|dy-14| <= 28, dy in 0..28 ----
    cmp     ecx, 0
    jl      .Lheld_try_left
    cmp     ecx, 28
    jg      .Lheld_try_left
    mov     eax, dword ptr [rsp + 36]
    sub     eax, 28
    mov     edx, eax
    sar     edx, 31
    xor     eax, edx
    sub     eax, edx                    # |dx-28|
    mov     edx, ecx
    sub     edx, 14
    mov     esi, edx
    sar     esi, 31
    xor     edx, esi
    sub     edx, esi
    shl     edx, 1
    add     eax, edx
    cmp     eax, 28
    jg      .Lheld_try_left
    # top face: face=1
    mov     dword ptr [rsp + 44], 1
    # halfw = dy<=14 ? dy : 28-dy
    mov     eax, ecx
    cmp     eax, 14
    jle     .Lheld_top_hw
    mov     eax, 28
    sub     eax, ecx
.Lheld_top_hw:
    test    eax, eax
    jle     .Lheld_top_center
    # u = (dx - (28-halfw)) * 15 / (2*halfw)
    mov     edx, 28
    sub     edx, eax
    mov     esi, dword ptr [rsp + 36]
    sub     esi, edx
    imul    esi, esi, 15
    add     eax, eax
    mov     edi, esi
    add     eax, eax
    mov     ecx, eax
    mov     eax, edi
    cdq
    idiv    ecx
    jmp     .Lheld_top_u
.Lheld_top_center:
    mov     eax, 7
.Lheld_top_u:
    # clamp u 0..15
    test    eax, eax
    jns     .Lheld_u_pos
    xor     eax, eax
.Lheld_u_pos:
    cmp     eax, 15
    jle     .Lheld_u_ok
    mov     eax, 15
.Lheld_u_ok:
    mov     dword ptr [rsp + 48], eax   # u
    mov     eax, dword ptr [rsp + 40]
    imul    eax, eax, 15
    mov     ecx, 28
    cdq
    idiv    ecx
    cmp     eax, 15
    jle     .Lheld_v_ok
    mov     eax, 15
.Lheld_v_ok:
    mov     dword ptr [rsp + 52], eax   # v
    jmp     .Lheld_pixel
.Lheld_try_left:
    mov     edx, dword ptr [rsp + 36]
    cmp     edx, 0
    jl      .Lheld_next_col
    cmp     edx, 28
    jge     .Lheld_try_right
    mov     eax, edx
    sar     eax, 1
    add     eax, 14                      # topY = 14 + dx/2
    mov     ecx, dword ptr [rsp + 40]
    cmp     ecx, eax
    jl      .Lheld_next_col
    lea     esi, [rax + 36]
    cmp     ecx, esi
    jge     .Lheld_next_col
    mov     dword ptr [rsp + 56], eax   # topY
    mov     dword ptr [rsp + 44], 4
    mov     eax, edx
    imul    eax, eax, 15
    cdq
    mov     esi, 28
    idiv    esi
    mov     dword ptr [rsp + 48], eax   # u
    mov     eax, dword ptr [rsp + 40]
    sub     eax, dword ptr [rsp + 56]
    imul    eax, eax, 15
    cdq
    mov     ecx, 36
    idiv    ecx
    mov     dword ptr [rsp + 52], eax   # v
    jmp     .Lheld_pixel
.Lheld_try_right:
    mov     edx, dword ptr [rsp + 36]
    cmp     edx, 28
    jl      .Lheld_next_col
    cmp     edx, 56
    jge     .Lheld_next_col
    mov     eax, edx
    sub     eax, 28
    sar     eax, 1
    mov     ecx, 28
    sub     ecx, eax
    mov     dword ptr [rsp + 56], ecx   # topY = 28 - (dx-28)/2
    mov     eax, ecx
    mov     ecx, dword ptr [rsp + 40]
    cmp     ecx, eax
    jl      .Lheld_next_col
    lea     esi, [rax + 36]
    cmp     ecx, esi
    jge     .Lheld_next_col
    mov     dword ptr [rsp + 44], 5
    mov     eax, edx
    sub     eax, 28
    imul    eax, eax, 15
    cdq
    mov     esi, 28
    idiv    esi
    mov     dword ptr [rsp + 48], eax   # u
    mov     eax, dword ptr [rsp + 40]
    sub     eax, dword ptr [rsp + 56]
    imul    eax, eax, 15
    cdq
    mov     ecx, 36
    idiv    ecx
    mov     dword ptr [rsp + 52], eax   # v
.Lheld_pixel:
    mov     edi, dword ptr [rsp + 16]
    mov     esi, dword ptr [rsp + 44]
    mov     edx, dword ptr [rsp + 48]
    mov     ecx, dword ptr [rsp + 52]
    call    world_texel_color
    mov     rdx, qword ptr [rsp + 0]
    mov     ecx, dword ptr [rsp + 32]
    imul    ecx, dword ptr [rsp + 8]
    add     ecx, dword ptr [rsp + 28]
    mov     dword ptr [rdx + rcx*4], eax
.Lheld_next_col:
    inc     dword ptr [rsp + 28]
    jmp     .Lheld_col
.Lheld_next_row:
    inc     dword ptr [rsp + 32]
    jmp     .Lheld_row
.Lheld_done:
    add     rsp, 64
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# Draw the 27-slot backpack screen (main inventory slots 9..35) above the
# hotbar.  rdi=fb, esi=w, edx=h, rcx=inventory.
.Lcfr_draw_inv_screen:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 160
    test    rdi, rdi
    jz      .Lcfr_is_ret
    test    rcx, rcx
    jz      .Lcfr_is_ret
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14, rcx
    # vanilla translucent screen backdrop, then official inventory panel
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, 0xC0101010
    call    gui_dim_screen
    mov     eax, r12d
    sub     eax, 176
    sar     eax, 1
    mov     dword ptr [rsp + 0], eax          # x0
    mov     eax, r13d
    sub     eax, 166
    sar     eax, 1
    mov     dword ptr [rsp + 4], eax          # y0
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, dword ptr [rsp + 0]
    mov     r8d, dword ptr [rsp + 4]
    mov     r9d, 3
    call    gui_draw_sprite
    # official inventory label: InventoryScreen.titleLabelX=97, titleLabelY=6
    mov     ecx, dword ptr [rsp + 0]
    add     ecx, 97
    mov     r8d, dword ptr [rsp + 4]
    add     r8d, 6
    lea     r9, [rip + cf_ui_crafting]
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00404040
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 0
    call    gui_draw_text
    add     rsp, 32
    # player preview paper doll (official Steve skin) inside (26,8)-(75,78)
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, dword ptr [rsp + 0]
    add     ecx, 34
    mov     r8d, dword ptr [rsp + 4]
    add     r8d, 11
    mov     r9d, 4
    call    gui_draw_sprite
    # main 27 slots: row 0..2, col 0..8 -> slot 9+row*9+col
    mov     dword ptr [rsp + 8], 0
.Lcfr_is_row:
    cmp     dword ptr [rsp + 8], 3
    jge     .Lcfr_is_hotbar_row
    mov     dword ptr [rsp + 12], 0
.Lcfr_is_col:
    cmp     dword ptr [rsp + 12], 9
    jge     .Lcfr_is_next_row
    mov     eax, dword ptr [rsp + 8]
    imul    eax, eax, 9
    add     eax, dword ptr [rsp + 12]
    add     eax, 9
    mov     dword ptr [rsp + 16], eax         # slot
    mov     eax, dword ptr [rsp + 12]
    imul    eax, eax, 18
    add     eax, dword ptr [rsp + 0]
    add     eax, 8
    mov     dword ptr [rsp + 20], eax         # ix
    mov     eax, dword ptr [rsp + 8]
    imul    eax, eax, 18
    add     eax, dword ptr [rsp + 4]
    add     eax, 84
    mov     dword ptr [rsp + 24], eax         # iy
    mov     eax, dword ptr [rsp + 16]
    shl     rax, 5
    lea     r15, [r14 + rax]
    mov     edx, dword ptr [r15 + 4]
    test    edx, edx
    jle     .Lcfr_is_next_col
    mov     eax, dword ptr [r15 + 0]
    mov     dword ptr [rsp + 32], eax         # state
    mov     dword ptr [rsp + 36], edx         # count
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, dword ptr [rsp + 20]
    mov     r8d, dword ptr [rsp + 24]
    mov     r9d, dword ptr [rsp + 32]
    call    gui_draw_icon
    lea     rdi, [rsp + 48]
    mov     esi, dword ptr [rsp + 36]
    call    dbg_u32_to_dec
    lea     rdi, [rsp + 48]
    mov     esi, 1
    call    gui_text_width
    mov     ecx, dword ptr [rsp + 20]
    add     ecx, 17
    sub     ecx, eax
    mov     r8d, dword ptr [rsp + 24]
    add     r8d, 9
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    lea     r9, [rsp + 48]
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00ffffff
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    gui_draw_text
    add     rsp, 32
.Lcfr_is_next_col:
    inc     dword ptr [rsp + 12]
    jmp     .Lcfr_is_col
.Lcfr_is_next_row:
    inc     dword ptr [rsp + 8]
    jmp     .Lcfr_is_row
.Lcfr_is_hotbar_row:
    # hotbar row: col 0..8 -> slot 0..8 at y0+142
    mov     dword ptr [rsp + 12], 0
.Lcfr_is_hb:
    cmp     dword ptr [rsp + 12], 9
    jge     .Lcfr_is_offhand
    mov     eax, dword ptr [rsp + 12]
    mov     dword ptr [rsp + 16], eax         # slot
    imul    eax, eax, 18
    add     eax, dword ptr [rsp + 0]
    add     eax, 8
    mov     dword ptr [rsp + 20], eax
    mov     eax, dword ptr [rsp + 4]
    add     eax, 142
    mov     dword ptr [rsp + 24], eax
    mov     eax, dword ptr [rsp + 16]
    shl     rax, 5
    lea     r15, [r14 + rax]
    mov     edx, dword ptr [r15 + 4]
    test    edx, edx
    jle     .Lcfr_is_next_hb
    mov     eax, dword ptr [r15 + 0]
    mov     dword ptr [rsp + 32], eax
    mov     dword ptr [rsp + 36], edx
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, dword ptr [rsp + 20]
    mov     r8d, dword ptr [rsp + 24]
    mov     r9d, dword ptr [rsp + 32]
    call    gui_draw_icon
    lea     rdi, [rsp + 48]
    mov     esi, dword ptr [rsp + 36]
    call    dbg_u32_to_dec
    lea     rdi, [rsp + 48]
    mov     esi, 1
    call    gui_text_width
    mov     ecx, dword ptr [rsp + 20]
    add     ecx, 17
    sub     ecx, eax
    mov     r8d, dword ptr [rsp + 24]
    add     r8d, 9
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    lea     r9, [rsp + 48]
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00ffffff
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    gui_draw_text
    add     rsp, 32
.Lcfr_is_next_hb:
    inc     dword ptr [rsp + 12]
    jmp     .Lcfr_is_hb
.Lcfr_is_offhand:
    # Slice 53: vanilla offhand slot at panel (77,62), slot 40
    mov     edx, dword ptr [r14 + 40 * 32 + 4]
    test    edx, edx
    jle     .Lcfr_is_ret
    mov     eax, dword ptr [r14 + 40 * 32 + 0]
    mov     dword ptr [rsp + 32], eax
    mov     dword ptr [rsp + 36], edx
    mov     ecx, dword ptr [rsp + 0]
    add     ecx, 77
    mov     dword ptr [rsp + 20], ecx
    mov     r8d, dword ptr [rsp + 4]
    add     r8d, 62
    mov     dword ptr [rsp + 24], r8d
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     r9d, dword ptr [rsp + 32]
    call    gui_draw_icon
    lea     rdi, [rsp + 48]
    mov     esi, dword ptr [rsp + 36]
    call    dbg_u32_to_dec
    lea     rdi, [rsp + 48]
    mov     esi, 1
    call    gui_text_width
    mov     ecx, dword ptr [rsp + 20]
    add     ecx, 17
    sub     ecx, eax
    mov     r8d, dword ptr [rsp + 24]
    add     r8d, 9
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    lea     r9, [rsp + 48]
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00ffffff
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    gui_draw_text
    add     rsp, 32
.Lcfr_is_ret:
    add     rsp, 160
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret


# ---------------------------------------------------------------------------
# Slice 48: official DimensionType application + LocalPlayer water vision
# ---------------------------------------------------------------------------

# client_set_dimension(rdi=client, esi=id 0..2) -> eax 1/0
.global client_set_dimension
.type client_set_dimension, @function
client_set_dimension:
    test    rdi, rdi
    jz      .Lcsd_bad_direct
    push    rbx
    mov     rbx, rdi
    mov     edi, esi
    call    dimension_env_get
    test    rax, rax
    jz      .Lcsd_bad
    mov     edx, dword ptr [rax + DE_ID]
    mov     dword ptr [rbx + CL_FOG_DIM], edx
    mov     edx, dword ptr [rax + DE_MIN_Y]
    mov     dword ptr [rbx + CL_FOG_MINY], edx
    cvttsd2si edx, qword ptr [rax + DE_SKY_LIGHT_LEVEL]
    test    edx, edx
    jns     .Lcsd_skl_pos
    xor     edx, edx
.Lcsd_skl_pos:
    cmp     edx, 15
    jle     .Lcsd_skl_ok
    mov     edx, 15
.Lcsd_skl_ok:
    mov     dword ptr [rbx + CL_FOG_SKYLIGHT], edx
    mov     eax, 1
    jmp     .Lcsd_done
.Lcsd_bad:
    xor     eax, eax
.Lcsd_done:
    pop     rbx
    ret
.Lcsd_bad_direct:
    xor     eax, eax
    ret
.size client_set_dimension, . - client_set_dimension

# client_get_dimension(rdi=client) -> eax id or -1 (null -> -1)
.global client_get_dimension
.type client_get_dimension, @function
client_get_dimension:
    test    rdi, rdi
    jz      .Lcgd_null
    mov     eax, dword ptr [rdi + CL_FOG_DIM]
    ret
.Lcgd_null:
    mov     eax, -1
    ret
.size client_get_dimension, . - client_get_dimension

# client_set_water_auto(rdi=client, esi=0/1) -> eax 1/0
.global client_set_water_auto
.type client_set_water_auto, @function
client_set_water_auto:
    test    rdi, rdi
    jz      .Lcswa_bad
    mov     eax, dword ptr [rdi + CL_WATER_TIME]
    test    esi, esi
    jz      .Lcswa_off
    or      eax, CL_WATER_AUTO_BIT
    jmp     .Lcswa_store
.Lcswa_off:
    and     eax, CL_WATER_TIME_MASK
.Lcswa_store:
    mov     dword ptr [rdi + CL_WATER_TIME], eax
    mov     eax, 1
    ret
.Lcswa_bad:
    xor     eax, eax
    ret
.size client_set_water_auto, . - client_set_water_auto

# client_get_water_auto(rdi=client) -> eax 1/0 (null -> 0)
.global client_get_water_auto
.type client_get_water_auto, @function
client_get_water_auto:
    test    rdi, rdi
    jz      .Lcgwa_no
    mov     eax, dword ptr [rdi + CL_WATER_TIME]
    shr     eax, 16
    and     eax, 1
    ret
.Lcgwa_no:
    xor     eax, eax
    ret
.size client_get_water_auto, . - client_get_water_auto

# client_get_water_vision_time(rdi=client) -> eax 0..600
.global client_get_water_vision_time
.type client_get_water_vision_time, @function
client_get_water_vision_time:
    test    rdi, rdi
    jz      .Lcgwt_null
    mov     eax, dword ptr [rdi + CL_WATER_TIME]
    and     eax, CL_WATER_TIME_MASK
    ret
.Lcgwt_null:
    xor     eax, eax
    ret
.size client_get_water_vision_time, . - client_get_water_vision_time

# client_set_water_vision_time(rdi=client, esi=ticks) -> eax 1/0 (clamp 0..600)
.global client_set_water_vision_time
.type client_set_water_vision_time, @function
client_set_water_vision_time:
    test    rdi, rdi
    jz      .Lcswt_bad
    test    esi, esi
    jns     .Lcswt_pos
    xor     esi, esi
.Lcswt_pos:
    cmp     esi, 600
    jle     .Lcswt_ok
    mov     esi, 600
.Lcswt_ok:
    mov     eax, dword ptr [rdi + CL_WATER_TIME]
    and     eax, CL_WATER_AUTO_BIT
    or      eax, esi
    mov     dword ptr [rdi + CL_WATER_TIME], eax
    mov     eax, 1
    ret
.Lcswt_bad:
    xor     eax, eax
    ret
.size client_set_water_vision_time, . - client_set_water_vision_time

# client_update_water_vision(rdi=client, esi=inWater!=0, edx=spectator!=0) -> eax new time
# LocalPlayer.updatePlayerPose: eye in water => +10 spectator else +1,
# clamp 0..600; otherwise if waterVisionTime > 0 => -10 clamp 0..600.
.global client_update_water_vision
.type client_update_water_vision, @function
client_update_water_vision:
    test    rdi, rdi
    jz      .Lcuwv_null
    mov     eax, dword ptr [rdi + CL_WATER_TIME]
    and     eax, CL_WATER_TIME_MASK
    test    esi, esi
    jz      .Lcuwv_out
    mov     ecx, 1
    test    edx, edx
    jz      .Lcuwv_in_add
    mov     ecx, 10
.Lcuwv_in_add:
    add     eax, ecx
    cmp     eax, 600
    jle     .Lcuwv_store
    mov     eax, 600
    jmp     .Lcuwv_store
.Lcuwv_out:
    test    eax, eax
    jz      .Lcuwv_store
    sub     eax, 10
    jns     .Lcuwv_store
    xor     eax, eax
.Lcuwv_store:
    mov     ecx, dword ptr [rdi + CL_WATER_TIME]
    and     ecx, CL_WATER_AUTO_BIT
    or      ecx, eax
    mov     dword ptr [rdi + CL_WATER_TIME], ecx
    ret
.Lcuwv_null:
    xor     eax, eax
    ret
.size client_update_water_vision, . - client_update_water_vision

# client_get_water_vision_auto(rdi=client, esi=inWater!=0) -> xmm0
# LocalPlayer.getWaterVision():
#   if !isEyeInFluid(WATER) return 0;
#   if waterVisionTime >= 600 return 1;
#   a = clamp(t/100, 0, 1); b = t<100 ? 0 : clamp((t-100)/500, 0, 1);
#   return a*0.6f + b*0.39999998f.
.global client_get_water_vision_auto
.type client_get_water_vision_auto, @function
client_get_water_vision_auto:
    test    rdi, rdi
    jz      .Lcgwa_zero
    test    esi, esi
    jz      .Lcgwa_zero
    mov     eax, dword ptr [rdi + CL_WATER_TIME]
    and     eax, CL_WATER_TIME_MASK
    cmp     eax, 600
    jge     .Lcgwa_one
    cvtsi2sd xmm2, eax                  # t
    movsd   xmm0, xmm2
    divsd   xmm0, qword ptr [rip + cf_100]
    maxsd   xmm0, qword ptr [rip + cf_zero]
    minsd   xmm0, qword ptr [rip + cf_one]
    mulsd   xmm0, qword ptr [rip + cf_wv_a]   # a * 0.6f
    cmp     eax, 100
    jl      .Lcgwa_ret
    movsd   xmm1, xmm2
    subsd   xmm1, qword ptr [rip + cf_100]
    divsd   xmm1, qword ptr [rip + cf_500]
    maxsd   xmm1, qword ptr [rip + cf_zero]
    minsd   xmm1, qword ptr [rip + cf_one]
    mulsd   xmm1, qword ptr [rip + cf_wv_b]   # b * 0.39999998f
    addsd   xmm0, xmm1
.Lcgwa_ret:
    ret
.Lcgwa_one:
    movsd   xmm0, qword ptr [rip + cf_one]
    ret
.Lcgwa_zero:
    xorpd   xmm0, xmm0
    ret
.size client_get_water_vision_auto, . - client_get_water_vision_auto

# client_eye_in_water(rdi=client) -> eax 1/0
# Official isEyeInFluid(WATER): floor(camera eye position) block low byte == 3.
.global client_eye_in_water
.type client_eye_in_water, @function
client_eye_in_water:
    test    rdi, rdi
    jz      .Lceiw_no_direct
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 8                      # entry 8 - 32 - 8 = 0 mod16
    mov     rbx, rdi
    cmp     qword ptr [rbx + CL_WORLD], 0
    je      .Lceiw_no
    movsd   xmm0, qword ptr [rbx + CL_CAM + 0]
    call    mth_floor_d
    mov     r12d, eax
    movsd   xmm0, qword ptr [rbx + CL_CAM + 8]
    call    mth_floor_d
    mov     r13d, eax
    movsd   xmm0, qword ptr [rbx + CL_CAM + 16]
    call    mth_floor_d
    mov     r14d, eax
    mov     rdi, qword ptr [rbx + CL_WORLD]
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, r14d
    call    world_get_block
    and     eax, 255
    cmp     eax, 3
    sete    al
    movzx   eax, al
    jmp     .Lceiw_done
.Lceiw_no:
    xor     eax, eax
.Lceiw_done:
    add     rsp, 8
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lceiw_no_direct:
    xor     eax, eax
    ret
.size client_eye_in_water, . - client_eye_in_water

# client_water_vision_tick(rdi=client) -> eax current time
# Only active when CL_WATER_TIME auto bit is set.  Updates waterVisionTime and
# writes LocalPlayer.getWaterVision() into CL_FOG_WATERVISION.
.global client_water_vision_tick
.type client_water_vision_tick, @function
client_water_vision_tick:
    test    rdi, rdi
    jz      .Lcwvt_null_direct
    mov     eax, dword ptr [rdi + CL_WATER_TIME]
    test    eax, CL_WATER_AUTO_BIT
    jnz     .Lcwvt_auto
    and     eax, CL_WATER_TIME_MASK
    ret
.Lcwvt_auto:
    push    rbx
    push    r12
    sub     rsp, 8                      # entry 8 - 16 - 8 = 0 mod16
    mov     rbx, rdi
    call    client_eye_in_water
    mov     r12d, eax                   # inWater
    xor     edx, edx                    # spectator = false
    mov     rdi, qword ptr [rbx + CL_PLAYER]
    test    rdi, rdi
    jz      .Lcwvt_nospec
    call    player_get_game_mode
    cmp     eax, 3
    sete    dl
    movzx   edx, dl
.Lcwvt_nospec:
    mov     rdi, rbx
    mov     esi, r12d
    call    client_update_water_vision
    mov     dword ptr [rsp], eax        # save new time
    mov     rdi, rbx
    mov     esi, r12d
    call    client_get_water_vision_auto
    movsd   qword ptr [rbx + CL_FOG_WATERVISION], xmm0
    mov     eax, dword ptr [rsp]
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Lcwvt_null_direct:
    xor     eax, eax
    ret
.size client_water_vision_tick, . - client_water_vision_tick

.section .rodata
.align 8
cf_100:           .double 100.0
cf_500:           .double 500.0
cf_wv_a:          .quad 0x3fe3333340000000    # float32 0.6f
cf_wv_b:          .quad 0x3fd9999980000000    # float32 0.39999998f

.section .note.GNU-stack,"",@progbits
