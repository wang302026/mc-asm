.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 51 - official 26.3 End gateway beam state + sky beam renderer (A)
#
# Reference: mc-26.3-analysis
#   src/net/minecraft/world/level/block/entity/TheEndGatewayBlockEntity.java
#   src/net/minecraft/client/renderer/blockentity/TheEndGatewayRenderer.java
#   src/net/minecraft/client/renderer/blockentity/BeaconRenderer.java
#   src/net/minecraft/client/renderer/blockentity/state/EndGatewayRenderState.java
#   src/net/minecraft/client/renderer/RenderPipelines.java
#     (BEACON_BEAM_OPAQUE opaque, BEACON_BEAM_TRANSLUCENT SRC_ALPHA/ONE_MINUS_SRC_ALPHA
#      depth write off, BEACON_BEAM_SNIPPET, rendertype_beacon_beam.vsh/fsh)
#   src/net/minecraft/world/item/DyeColor.java
#     (MAGENTA textureDiffuseColor=0xFFC74EBD, PURPLE=0xFF8932B8)
#   assets/minecraft/textures/entity/end_portal/end_gateway_beam.png (16x16, B2 table)
#
# Official state (TheEndGatewayBlockEntity):
#   age (long), teleportCooldown (int)
#   isSpawning()      = age < 200
#   isCoolingDown()   = teleportCooldown > 0
#   spawnPercent(a)   = clamp(((float)age + a) / 200.0F, 0.0F, 1.0F)
#   cooldownPercent(a)= 1.0F - clamp(((float)cooldown - a) / 40.0F, 0.0F, 1.0F)
#   beamAnimationTick: age++; if (cooldown > 0) cooldown--;
#   portalTick:        age++; if (cooldown > 0) cooldown--;
#                      else if (age % 2400 == 0) triggerCooldown (cooldown = 40)
#
# Official renderer state extraction (TheEndGatewayRenderer.extractRenderState):
#   if (spawning || coolingDown) {
#     scale = spawning ? spawnPercent(partial) : cooldownPercent(partial);
#     beamDistance = spawning ? level.getMaxY() : 50.0;   // End maxY = 255
#     scale = Mth.sin(scale * (float)Math.PI);
#     height = Mth.floor(scale * beamDistance);
#     color = spawning ? DyeColor.MAGENTA : DyeColor.PURPLE;
#     animationTime = floorMod(gameTime, 40) + partial;
#   } else { height = 0; }
#   if (height > 0) BeaconRenderer.submitBeaconBeam(..., scale, animationTime,
#       -height, height * 2, color, 0.15F, 0.175F);
#
# BeaconRenderer.submitBeaconBeam geometry:
#   translate(0.5, 0, 0.5); rotateDegrees(YP, animationTime*2.25F - 45.0F)
#   scroll = height < 0 ? animationTime : -animationTime  (height param > 0)
#   texVOff = frac(scroll*0.2F - floor(scroll*0.1F))
#   solid: radius 0.15F, vv2 = -1 + texVOff,
#          vv1 = heightParam * scale * (0.5F / 0.15F) + vv2, color opaque
#   glow:  radius 0.175F, vv2 = -1 + texVOff,
#          vv1 = heightParam * scale + vv2, color = ARGB.color(32, color),
#          BEACON_BEAM_TRANSLUCENT (SRC_ALPHA, ONE_MINUS_SRC_ALPHA, no depth write)
#   four quads: (wn,en), (es,ws), (en,es), (ws,wn)
#   vertex order per quad: first@beamEnd(u2,v1), first@beamStart(u2,v2),
#                          second@beamStart(u1,v2), second@beamEnd(u1,v1)
#   u1=0, u2=1, tex coords repeat along v (OpenGL sampler repeat, nearest here).
#
# Structures:
#   EndGatewayState[16]: +0 qword age, +8 dword teleportCooldown
#   EndGatewayRenderState[16]: +0 dword height, +4 float scale,
#                              +8 dword color (ARGB), +12 float animationTime
#   EndGatewayBeamParams[40]: +0 double x center, +8 double y base,
#                             +16 double z center, +24 dword height,
#                             +28 float scale, +32 float animationTime,
#                             +36 dword color (ARGB)
#
# API:
#   egb_state_init / set_age / get_age / set_cooldown / get_cooldown
#   egb_state_is_spawning / is_cooling_down / trigger_cooldown
#   egb_state_beam_tick / egb_state_portal_tick
#   egb_state_spawn_percent / egb_state_cooldown_percent -> xmm0 float
#   egb_extract_render_state(rdi=out, rsi=state, xmm0=partial float,
#                            rdx=gameTime, ecx=maxY) -> eax height / -1 invalid
#   egb_beam_sample(edi=x, esi=y) -> eax 0x00RRGGBB (addressable texture test)
#   end_gateway_beam_render(rdi=cam, rsi=fb, rdx=zbuf, ecx=w, r8d=h,
#                           r9=params) -> eax 1 drawn / 0 none / -1 invalid
#   global: end_gateway_global_reset / tick_next / set_age / set_cooldown /
#           set_pos / set_gametime / state_ptr / age / cooldown / gametime /
#           get_pos / render
# ---------------------------------------------------------------------------

.equ EGS_AGE, 0
.equ EGS_COOLDOWN, 8
.equ EGS_SIZE, 16

.equ EGRS_HEIGHT, 0
.equ EGRS_SCALE, 4
.equ EGRS_COLOR, 8
.equ EGRS_ANIM, 12
.equ EGRS_SIZE, 16

.equ EGBP_X, 0
.equ EGBP_Y, 8
.equ EGBP_Z, 16
.equ EGBP_HEIGHT, 24
.equ EGBP_SCALE, 28
.equ EGBP_ANIM, 32
.equ EGBP_COLOR, 36
.equ EGBP_SIZE, 40

.equ EGB_SPAWN_TIME, 200
.equ EGB_COOLDOWN_TIME, 40
.equ EGB_ATTENTION_INTERVAL, 2400
.equ EGB_END_MAX_Y, 255
.equ EGB_COLOR_MAGENTA, 0xffc74ebd
.equ EGB_COLOR_PURPLE, 0xff8932b8

.equ CAM_VP, 336
.equ CAM_FWD, 464
.equ CAM_RIGHT, 488
.equ CAM_UP, 512

.section .rodata
.align 16
egb_sign_mask: .quad 0x8000000000000000, 0x8000000000000000
egb_abs_mask:  .quad 0x7fffffffffffffff, 0x7fffffffffffffff
.align 8
egb_zero_d:    .double 0.0
egb_one_d:     .double 1.0
egb_half_d:    .double 0.5
egb_eps_d:     .double 0.0000000001
egb_near_eps:  .double 0.05
egb_neg1_d:    .double -1.0
egb_255_d:     .double 255.0
egb_50_d:      .double 50.0
egb_16_d:      .double 16.0
egb_deg2rad:   .double 0.017453292519943295
.align 4
egb_one_f:     .long 0x3f800000   # 1.0f
egb_half_f:    .long 0x3f000000   # 0.5f
egb_zero_f:    .long 0x00000000   # 0.0f
egb_200_f:     .long 0x43480000   # 200.0f
egb_40_f:      .long 0x42200000   # 40.0f
egb_pi_f:      .long 0x40490fdb   # (float)Math.PI
egb_neg1_f:    .long 0xbf800000   # -1.0f
egb_0_2_f:     .long 0x3e4ccccd   # 0.2f
egb_0_1_f:     .long 0x3dcccccd   # 0.1f
egb_2_25_f:    .long 0x40100000   # 2.25f
egb_45_f:      .long 0x42340000   # 45.0f
egb_deg_f:     .long 0x3c8efa35   # (float)(Math.PI / 180.0)
egb_r_solid_f: .long 0x3e19999a   # 0.15f
egb_r_glow_f:  .long 0x3e333333   # 0.175f

.section .data
.align 16
egb_global_state:
    .quad 200                  # age = 200 dormant default (static init)
    .quad 0                    # teleportCooldown = 0
egb_global_pos:                # +0 x, +4 y, +8 z (block pos)
    .long 0, 64, 0, 0
egb_global_gametime:
    .quad 0


.section .text

# ---------------------------------------------------------------------------
# egb_state_init(rdi=state) -> eax 1/0
# ---------------------------------------------------------------------------
.global egb_state_init
.type egb_state_init, @function
egb_state_init:
    test    rdi, rdi
    jz      .Legb_si_bad
    xor     eax, eax
    mov     qword ptr [rdi + 0], rax
    mov     qword ptr [rdi + 8], rax
    mov     eax, 1
    ret
.Legb_si_bad:
    xor     eax, eax
    ret
.size egb_state_init, . - egb_state_init

# ---------------------------------------------------------------------------
# egb_state_set_age(rdi=state, rsi=age) -> eax 1/0
# ---------------------------------------------------------------------------
.global egb_state_set_age
.type egb_state_set_age, @function
egb_state_set_age:
    test    rdi, rdi
    jz      .Legb_ssa_bad
    mov     qword ptr [rdi + EGS_AGE], rsi
    mov     eax, 1
    ret
.Legb_ssa_bad:
    xor     eax, eax
    ret
.size egb_state_set_age, . - egb_state_set_age

# ---------------------------------------------------------------------------
# egb_state_get_age(rdi=state) -> rax age / -1 if NULL
# ---------------------------------------------------------------------------
.global egb_state_get_age
.type egb_state_get_age, @function
egb_state_get_age:
    test    rdi, rdi
    jz      .Legb_sga_bad
    mov     rax, qword ptr [rdi + EGS_AGE]
    ret
.Legb_sga_bad:
    mov     rax, -1
    ret
.size egb_state_get_age, . - egb_state_get_age

# ---------------------------------------------------------------------------
# egb_state_set_cooldown(rdi=state, esi=cd >= 0) -> eax 1/0
# ---------------------------------------------------------------------------
.global egb_state_set_cooldown
.type egb_state_set_cooldown, @function
egb_state_set_cooldown:
    test    rdi, rdi
    jz      .Legb_ssc_bad
    test    esi, esi
    js      .Legb_ssc_bad
    mov     dword ptr [rdi + EGS_COOLDOWN], esi
    mov     eax, 1
    ret
.Legb_ssc_bad:
    xor     eax, eax
    ret
.size egb_state_set_cooldown, . - egb_state_set_cooldown

# ---------------------------------------------------------------------------
# egb_state_get_cooldown(rdi=state) -> eax / -1 if NULL
# ---------------------------------------------------------------------------
.global egb_state_get_cooldown
.type egb_state_get_cooldown, @function
egb_state_get_cooldown:
    test    rdi, rdi
    jz      .Legb_sgc_bad
    mov     eax, dword ptr [rdi + EGS_COOLDOWN]
    ret
.Legb_sgc_bad:
    mov     eax, -1
    ret
.size egb_state_get_cooldown, . - egb_state_get_cooldown

# ---------------------------------------------------------------------------
# egb_state_is_spawning(rdi=state) -> eax 1 if age < 200 / 0 or -1 NULL
# ---------------------------------------------------------------------------
.global egb_state_is_spawning
.type egb_state_is_spawning, @function
egb_state_is_spawning:
    test    rdi, rdi
    jz      .Legb_sis_bad
    cmp     qword ptr [rdi + EGS_AGE], EGB_SPAWN_TIME
    setl    al
    movzx   eax, al
    ret
.Legb_sis_bad:
    mov     eax, -1
    ret
.size egb_state_is_spawning, . - egb_state_is_spawning

# ---------------------------------------------------------------------------
# egb_state_is_cooling_down(rdi=state) -> eax 1 if cooldown > 0 / 0 or -1
# ---------------------------------------------------------------------------
.global egb_state_is_cooling_down
.type egb_state_is_cooling_down, @function
egb_state_is_cooling_down:
    test    rdi, rdi
    jz      .Legb_sic_bad
    xor     eax, eax
    cmp     dword ptr [rdi + EGS_COOLDOWN], 0
    setg    al
    ret
.Legb_sic_bad:
    mov     eax, -1
    ret
.size egb_state_is_cooling_down, . - egb_state_is_cooling_down

# ---------------------------------------------------------------------------
# egb_state_trigger_cooldown(rdi=state) -> eax 1/0
# ---------------------------------------------------------------------------
.global egb_state_trigger_cooldown
.type egb_state_trigger_cooldown, @function
egb_state_trigger_cooldown:
    test    rdi, rdi
    jz      .Legb_stc_bad
    mov     dword ptr [rdi + EGS_COOLDOWN], EGB_COOLDOWN_TIME
    mov     eax, 1
    ret
.Legb_stc_bad:
    xor     eax, eax
    ret
.size egb_state_trigger_cooldown, . - egb_state_trigger_cooldown

# ---------------------------------------------------------------------------
# egb_state_beam_tick(rdi=state) -> eax 1/0
#   age++; if (cooldown > 0) cooldown--;
# ---------------------------------------------------------------------------
.global egb_state_beam_tick
.type egb_state_beam_tick, @function
egb_state_beam_tick:
    test    rdi, rdi
    jz      .Legb_sbt_bad
    inc     qword ptr [rdi + EGS_AGE]
    mov     eax, dword ptr [rdi + EGS_COOLDOWN]
    test    eax, eax
    jle     .Legb_sbt_done
    dec     eax
    mov     dword ptr [rdi + EGS_COOLDOWN], eax
.Legb_sbt_done:
    mov     eax, 1
    ret
.Legb_sbt_bad:
    xor     eax, eax
    ret
.size egb_state_beam_tick, . - egb_state_beam_tick

# ---------------------------------------------------------------------------
# egb_state_portal_tick(rdi=state) -> eax 1 if (spawning||cooling) changed
# ---------------------------------------------------------------------------
.global egb_state_portal_tick
.type egb_state_portal_tick, @function
egb_state_portal_tick:
    test    rdi, rdi
    jz      .Legb_spt_bad
    push    rbx
    mov     rbx, rdi
    # old spawning flag in r8b, old cooling in r9b
    xor     r8d, r8d
    cmp     qword ptr [rbx + EGS_AGE], EGB_SPAWN_TIME
    setl    r8b
    xor     r9d, r9d
    cmp     dword ptr [rbx + EGS_COOLDOWN], 0
    setg    r9b
    inc     qword ptr [rbx + EGS_AGE]
    mov     eax, dword ptr [rbx + EGS_COOLDOWN]
    test    eax, eax
    jle     .Legb_spt_idle
    dec     eax
    mov     dword ptr [rbx + EGS_COOLDOWN], eax
    jmp     .Legb_spt_compare
.Legb_spt_idle:
    # else if (age % 2400 == 0) cooldown = 40
    mov     rax, qword ptr [rbx + EGS_AGE]
    cqo
    mov     rcx, EGB_ATTENTION_INTERVAL
    idiv    rcx
    test    rdx, rdx
    jnz     .Legb_spt_compare
    mov     dword ptr [rbx + EGS_COOLDOWN], EGB_COOLDOWN_TIME
.Legb_spt_compare:
    xor     ecx, ecx
    cmp     qword ptr [rbx + EGS_AGE], EGB_SPAWN_TIME
    setl    cl
    xor     edx, edx
    cmp     dword ptr [rbx + EGS_COOLDOWN], 0
    setg    dl
    xor     ecx, r8d
    xor     edx, r9d
    or      ecx, edx
    mov     eax, ecx
    pop     rbx
    ret
.Legb_spt_bad:
    mov     eax, -1
    ret
.size egb_state_portal_tick, . - egb_state_portal_tick

# ---------------------------------------------------------------------------
# egb_state_spawn_percent(rdi=state, xmm0=partial float) -> xmm0 float
# ---------------------------------------------------------------------------
.global egb_state_spawn_percent
.type egb_state_spawn_percent, @function
egb_state_spawn_percent:
    test    rdi, rdi
    jz      .Legb_ssp_bad
    cvtsi2ss xmm1, qword ptr [rdi + EGS_AGE]
    addss   xmm1, xmm0
    divss   xmm1, dword ptr [rip + egb_200_f]
    # explicit clamp: if (x < 0) x = 0; if (x > 1) x = 1 (Java Mth.clamp)
    movss   xmm2, dword ptr [rip + egb_zero_f]
    ucomiss xmm1, xmm2
    jae     .Legb_ssp_lo_ok
    movaps  xmm1, xmm2
.Legb_ssp_lo_ok:
    movss   xmm2, dword ptr [rip + egb_one_f]
    ucomiss xmm2, xmm1                 # max vs value: if value <= max ok
    jae     .Legb_ssp_hi_ok
    movaps  xmm1, xmm2
.Legb_ssp_hi_ok:
    movaps  xmm0, xmm1
    ret
.Legb_ssp_bad:
    movss   xmm0, dword ptr [rip + egb_zero_f]
    ret
.size egb_state_spawn_percent, . - egb_state_spawn_percent

# ---------------------------------------------------------------------------
# egb_state_cooldown_percent(rdi=state, xmm0=partial float) -> xmm0 float
# ---------------------------------------------------------------------------
.global egb_state_cooldown_percent
.type egb_state_cooldown_percent, @function
egb_state_cooldown_percent:
    test    rdi, rdi
    jz      .Legb_scp_bad
    cvtsi2ss xmm1, dword ptr [rdi + EGS_COOLDOWN]
    subss   xmm1, xmm0
    divss   xmm1, dword ptr [rip + egb_40_f]
    movss   xmm2, dword ptr [rip + egb_zero_f]
    ucomiss xmm1, xmm2
    jae     .Legb_scp_lo_ok
    movaps  xmm1, xmm2
.Legb_scp_lo_ok:
    movss   xmm2, dword ptr [rip + egb_one_f]
    ucomiss xmm2, xmm1
    jae     .Legb_scp_hi_ok
    movaps  xmm1, xmm2
.Legb_scp_hi_ok:
    movss   xmm2, dword ptr [rip + egb_one_f]
    subss   xmm2, xmm1
    movaps  xmm0, xmm2
    ret
.Legb_scp_bad:
    movss   xmm0, dword ptr [rip + egb_one_f]
    ret
.size egb_state_cooldown_percent, . - egb_state_cooldown_percent

# ---------------------------------------------------------------------------
# egb_extract_render_state(rdi=out, rsi=state, xmm0=partial float,
#                          rdx=gameTime long, ecx=maxY int)
#   -> eax height (>=0) or -1 invalid
# ---------------------------------------------------------------------------
.global egb_extract_render_state
.type egb_extract_render_state, @function
egb_extract_render_state:
    test    rdi, rdi
    jz      .Legb_ers_bad
    test    rsi, rsi
    jz      .Legb_ers_bad
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 40
    mov     rbx, rdi                   # out
    mov     rbp, rsi                   # state
    mov     r12, rdx                   # gameTime
    mov     r13d, ecx                  # maxY
    movss   dword ptr [rsp + 0], xmm0  # partial
    # zero out
    mov     qword ptr [rbx + 0], 0
    mov     qword ptr [rbx + 8], 0
    # spawning = age < 200; cooling = cooldown > 0
    xor     r14d, r14d
    cmp     qword ptr [rbp + EGS_AGE], EGB_SPAWN_TIME
    setl    r14b
    xor     r15d, r15d
    cmp     dword ptr [rbp + EGS_COOLDOWN], 0
    setg    r15b
    mov     eax, r14d
    or      eax, r15d
    jz      .Legb_ers_zero
    # p = spawning ? spawnPercent : cooldownPercent
    mov     rdi, rbp
    movss   xmm0, dword ptr [rsp + 0]
    test    r14d, r14d
    jz      .Legb_ers_cool_p
    call    egb_state_spawn_percent
    jmp     .Legb_ers_have_p
.Legb_ers_cool_p:
    call    egb_state_cooldown_percent
.Legb_ers_have_p:
    # arg = p * (float)PI, passed as double to Mth.sin table
    mulss   xmm0, dword ptr [rip + egb_pi_f]
    cvtss2sd xmm0, xmm0
    call    mth_sin
    movss   dword ptr [rbx + EGRS_SCALE], xmm0
    movss   dword ptr [rsp + 4], xmm0  # save scale
    # height = floor((double)scale * (spawning ? maxY : 50.0))
    cvtss2sd xmm0, xmm0
    test    r14d, r14d
    jz      .Legb_ers_dist_cool
    cvtsi2sd xmm1, r13d
    jmp     .Legb_ers_dist_ok
.Legb_ers_dist_cool:
    movsd   xmm1, qword ptr [rip + egb_50_d]
.Legb_ers_dist_ok:
    mulsd   xmm0, xmm1
    call    mth_floor_d
    mov     dword ptr [rbx + EGRS_HEIGHT], eax
    mov     dword ptr [rsp + 8], eax   # save height
    # color
    mov     eax, EGB_COLOR_MAGENTA
    test    r14d, r14d
    jnz     .Legb_ers_color_ok
    mov     eax, EGB_COLOR_PURPLE
.Legb_ers_color_ok:
    mov     dword ptr [rbx + EGRS_COLOR], eax
    # animationTime = floorMod(gameTime, 40) + partial (float)
    mov     rax, r12
    cqo
    mov     rcx, 40
    idiv    rcx
    test    rdx, rdx
    jns     .Legb_ers_mod_ok
    add     rdx, 40
.Legb_ers_mod_ok:
    cvtsi2ss xmm0, rdx
    addss   xmm0, dword ptr [rsp + 0]
    movss   dword ptr [rbx + EGRS_ANIM], xmm0
    mov     eax, dword ptr [rsp + 8]
    jmp     .Legb_ers_ret
.Legb_ers_zero:
    xor     eax, eax
.Legb_ers_ret:
    add     rsp, 40
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Legb_ers_bad:
    mov     eax, -1
    ret
.size egb_extract_render_state, . - egb_extract_render_state

# ---------------------------------------------------------------------------
# egb_beam_sample(edi=x, esi=y) -> eax 0x00RRGGBB (wraps mod 16)
# ---------------------------------------------------------------------------
.global egb_beam_sample
.type egb_beam_sample, @function
egb_beam_sample:
    mov     eax, edi
    and     eax, 15
    mov     ecx, esi
    and     ecx, 15
    shl     ecx, 4
    add     ecx, eax
    lea     rdx, [rip + veg_indices]
    movzx   eax, byte ptr [rdx + rcx]
    lea     rdx, [rip + veg_palette]
    add     rdx, rax
    add     rdx, rax
    add     rdx, rax
    movzx   ecx, byte ptr [rdx]
    shl     ecx, 16
    movzx   eax, byte ptr [rdx + 1]
    shl     eax, 8
    or      ecx, eax
    movzx   eax, byte ptr [rdx + 2]
    or      eax, ecx
    ret
.size egb_beam_sample, . - egb_beam_sample

# ---------------------------------------------------------------------------
# Global client gateway state
# ---------------------------------------------------------------------------
.global end_gateway_global_reset
.type end_gateway_global_reset, @function
end_gateway_global_reset:
    lea     rdi, [rip + egb_global_state]
    call    egb_state_init
    mov     qword ptr [rip + egb_global_state + EGS_AGE], 200   # dormant (age >= 200, cd=0)
    mov     dword ptr [rip + egb_global_state + EGS_COOLDOWN], 0
    mov     dword ptr [rip + egb_global_pos], 0
    mov     dword ptr [rip + egb_global_pos + 4], 64
    mov     dword ptr [rip + egb_global_pos + 8], 0
    mov     qword ptr [rip + egb_global_gametime], 0
    mov     eax, 1
    ret
.size end_gateway_global_reset, . - end_gateway_global_reset

.global end_gateway_global_tick_next
.type end_gateway_global_tick_next, @function
end_gateway_global_tick_next:
    lea     rdi, [rip + egb_global_state]
    call    egb_state_beam_tick
    inc     qword ptr [rip + egb_global_gametime]
    mov     eax, 1
    ret
.size end_gateway_global_tick_next, . - end_gateway_global_tick_next

.global end_gateway_global_set_age
.type end_gateway_global_set_age, @function
end_gateway_global_set_age:
    lea     rax, [rip + egb_global_state]
    mov     qword ptr [rax + EGS_AGE], rdi
    mov     eax, 1
    ret
.size end_gateway_global_set_age, . - end_gateway_global_set_age

.global end_gateway_global_set_cooldown
.type end_gateway_global_set_cooldown, @function
end_gateway_global_set_cooldown:
    test    edi, edi
    js      .Legb_gsc_bad
    lea     rax, [rip + egb_global_state]
    mov     dword ptr [rax + EGS_COOLDOWN], edi
    mov     eax, 1
    ret
.Legb_gsc_bad:
    xor     eax, eax
    ret
.size end_gateway_global_set_cooldown, . - end_gateway_global_set_cooldown

.global end_gateway_global_set_pos
.type end_gateway_global_set_pos, @function
end_gateway_global_set_pos:
    cmp     edi, -30000000
    jl      .Legb_gsp_bad
    cmp     edi, 30000000
    jg      .Legb_gsp_bad
    cmp     esi, -30000000
    jl      .Legb_gsp_bad
    cmp     esi, 30000000
    jg      .Legb_gsp_bad
    cmp     edx, -30000000
    jl      .Legb_gsp_bad
    cmp     edx, 30000000
    jg      .Legb_gsp_bad
    lea     rax, [rip + egb_global_pos]
    mov     dword ptr [rax + 0], edi
    mov     dword ptr [rax + 4], esi
    mov     dword ptr [rax + 8], edx
    mov     eax, 1
    ret
.Legb_gsp_bad:
    xor     eax, eax
    ret
.size end_gateway_global_set_pos, . - end_gateway_global_set_pos

.global end_gateway_global_set_gametime
.type end_gateway_global_set_gametime, @function
end_gateway_global_set_gametime:
    mov     qword ptr [rip + egb_global_gametime], rdi
    mov     eax, 1
    ret
.size end_gateway_global_set_gametime, . - end_gateway_global_set_gametime

.global end_gateway_global_state_ptr
.type end_gateway_global_state_ptr, @function
end_gateway_global_state_ptr:
    lea     rax, [rip + egb_global_state]
    ret
.size end_gateway_global_state_ptr, . - end_gateway_global_state_ptr

.global end_gateway_global_age
.type end_gateway_global_age, @function
end_gateway_global_age:
    mov     rax, qword ptr [rip + egb_global_state + EGS_AGE]
    ret
.size end_gateway_global_age, . - end_gateway_global_age

.global end_gateway_global_cooldown
.type end_gateway_global_cooldown, @function
end_gateway_global_cooldown:
    mov     eax, dword ptr [rip + egb_global_state + EGS_COOLDOWN]
    ret
.size end_gateway_global_cooldown, . - end_gateway_global_cooldown

.global end_gateway_global_gametime
.type end_gateway_global_gametime, @function
end_gateway_global_gametime:
    mov     rax, qword ptr [rip + egb_global_gametime]
    ret
.size end_gateway_global_gametime, . - end_gateway_global_gametime

.global end_gateway_global_get_pos
.type end_gateway_global_get_pos, @function
end_gateway_global_get_pos:
    test    rdi, rdi
    jz      .Legb_ggp_bad
    lea     rax, [rip + egb_global_pos]
    mov     ecx, dword ptr [rax + 0]
    mov     dword ptr [rdi + 0], ecx
    mov     ecx, dword ptr [rax + 4]
    mov     dword ptr [rdi + 4], ecx
    mov     ecx, dword ptr [rax + 8]
    mov     dword ptr [rdi + 8], ecx
    mov     eax, 1
    ret
.Legb_ggp_bad:
    xor     eax, eax
    ret
.size end_gateway_global_get_pos, . - end_gateway_global_get_pos
# ---------------------------------------------------------------------------
# eb_copy6(rdi=src, rsi=dst): copy clip vertex (6 doubles: x,y,z,w,u,v)
# ---------------------------------------------------------------------------
.type eb_copy6, @function
eb_copy6:
    mov     rax, qword ptr [rdi + 0]
    mov     qword ptr [rsi + 0], rax
    mov     rax, qword ptr [rdi + 8]
    mov     qword ptr [rsi + 8], rax
    mov     rax, qword ptr [rdi + 16]
    mov     qword ptr [rsi + 16], rax
    mov     rax, qword ptr [rdi + 24]
    mov     qword ptr [rsi + 24], rax
    mov     rax, qword ptr [rdi + 32]
    mov     qword ptr [rsi + 32], rax
    mov     rax, qword ptr [rdi + 40]
    mov     qword ptr [rsi + 40], rax
    ret
.size eb_copy6, . - eb_copy6

# eb_clip_interp(rdi=A, rsi=B, rdx=out): intersection with near plane z+w=0
.type eb_clip_interp, @function
eb_clip_interp:
    movsd   xmm0, qword ptr [rdi + 16]      # zA
    addsd   xmm0, qword ptr [rdi + 24]      # dA = zA + wA
    movsd   xmm1, qword ptr [rsi + 16]      # zB
    addsd   xmm1, qword ptr [rsi + 24]      # dB = zB + wB
    movsd   xmm2, xmm0
    subsd   xmm2, xmm1                      # dA - dB
    divsd   xmm0, xmm2                      # t = dA / (dA - dB)
    # interpolate x,y,z,w,u,v
    movsd   xmm3, qword ptr [rsi + 0]
    subsd   xmm3, qword ptr [rdi + 0]
    mulsd   xmm3, xmm0
    addsd   xmm3, qword ptr [rdi + 0]
    movsd   qword ptr [rdx + 0], xmm3
    movsd   xmm3, qword ptr [rsi + 8]
    subsd   xmm3, qword ptr [rdi + 8]
    mulsd   xmm3, xmm0
    addsd   xmm3, qword ptr [rdi + 8]
    movsd   qword ptr [rdx + 8], xmm3
    movsd   xmm3, qword ptr [rsi + 16]
    subsd   xmm3, qword ptr [rdi + 16]
    mulsd   xmm3, xmm0
    addsd   xmm3, qword ptr [rdi + 16]
    movsd   qword ptr [rdx + 16], xmm3
    movsd   xmm3, qword ptr [rsi + 24]
    subsd   xmm3, qword ptr [rdi + 24]
    mulsd   xmm3, xmm0
    addsd   xmm3, qword ptr [rdi + 24]
    movsd   qword ptr [rdx + 24], xmm3
    # u, v
    movsd   xmm3, qword ptr [rsi + 32]
    subsd   xmm3, qword ptr [rdi + 32]
    mulsd   xmm3, xmm0
    addsd   xmm3, qword ptr [rdi + 32]
    movsd   qword ptr [rdx + 32], xmm3
    movsd   xmm3, qword ptr [rsi + 40]
    subsd   xmm3, qword ptr [rdi + 40]
    mulsd   xmm3, xmm0
    addsd   xmm3, qword ptr [rdi + 40]
    movsd   qword ptr [rdx + 40], xmm3
    ret
.size eb_clip_interp, . - eb_clip_interp

# ---------------------------------------------------------------------------
# eb_clip_near(rdi=in*, esi=count 3..4, rdx=out*) -> eax out count
# Clip vertex = 48 bytes: x,y,z,w,u,v (clip space + uv).
# Plane: z + w >= 0 (GL/Minecraft near plane; camera w > 0 in front).
# ---------------------------------------------------------------------------
.type eb_clip_near, @function
eb_clip_near:
    test    rdi, rdi
    jz      .Lebcn_bad
    test    rdx, rdx
    jz      .Lebcn_bad
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    mov     r12, rdi                    # in
    mov     r13, rdx                    # out
    mov     r14d, esi                   # count
    xor     r15d, r15d                  # out count
    xor     ebx, ebx                    # cur index
.Lebcn_loop:
    mov     ebp, ebx
    dec     ebp
    jns     .Lebcn_prev_ok
    mov     ebp, r14d
    dec     ebp
.Lebcn_prev_ok:
    imul    rax, rbp, 48
    lea     rsi, [r12 + rax]            # S
    imul    rax, rbx, 48
    lea     rdi, [r12 + rax]            # E
    movsd   xmm0, qword ptr [rsi + 16]
    addsd   xmm0, qword ptr [rsi + 24]  # dS
    movsd   xmm1, qword ptr [rdi + 16]
    addsd   xmm1, qword ptr [rdi + 24]  # dE
    xor     r8d, r8d
    ucomisd xmm0, qword ptr [rip + egb_zero_d]
    setae   r8b                         # inS
    xor     r9d, r9d
    ucomisd xmm1, qword ptr [rip + egb_zero_d]
    setae   r9b                         # inE
    test    r9d, r9d
    jz      .Lebcn_e_out
    test    r8d, r8d
    jnz     .Lebcn_emit_e
    # prev out, cur in: emit intersection
    mov     qword ptr [rsp + 0], rsi
    mov     qword ptr [rsp + 8], rdi
    lea     rdx, [rbp * 1]
    mov     rax, qword ptr [rsp + 0]
    mov     rsi, qword ptr [rsp + 8]
    mov     rdi, rax
    imul    rax, r15, 48
    lea     rdx, [r13 + rax]
    call    eb_clip_interp
    inc     r15d
.Lebcn_emit_e:
    imul    rax, rbx, 48
    lea     rdi, [r12 + rax]
    imul    rax, r15, 48
    lea     rsi, [r13 + rax]
    call    eb_copy6
    inc     r15d
    jmp     .Lebcn_next
.Lebcn_e_out:
    test    r8d, r8d
    jz      .Lebcn_next
    # prev in, cur out: emit intersection
    mov     qword ptr [rsp + 0], rsi
    mov     qword ptr [rsp + 8], rdi
    mov     rdi, qword ptr [rsp + 0]
    mov     rsi, qword ptr [rsp + 8]
    imul    rax, r15, 48
    lea     rdx, [r13 + rax]
    call    eb_clip_interp
    inc     r15d
.Lebcn_next:
    inc     ebx
    cmp     ebx, r14d
    jl      .Lebcn_loop
    mov     eax, r15d
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lebcn_bad:
    xor     eax, eax
    ret
.size eb_clip_near, . - eb_clip_near

# ---------------------------------------------------------------------------
# eb_raster_tri(rdi=p0, rsi=p1, rdx=p2, rcx=context)
# Projected vertex (48 B): +0 sx, +8 sy, +16 invw, +24 z01, +32 u, +40 v.
# Context (48 B): +0 fb, +8 zbuf, +16 w, +20 h, +24 color, +28 mode(0 solid,
#                 1 glow), +32 alpha, +36 rowbytes.
# Depth test: z01 in [0,1], accept z <= zbuf; solid writes depth, glow does not.
# ---------------------------------------------------------------------------
.equ ERT_AREA, 0
.equ ERT_BX0, 8
.equ ERT_BX1, 12
.equ ERT_BY0, 16
.equ ERT_BY1, 20
.equ ERT_X, 24
.equ ERT_Y, 28
.equ ERT_FB, 32
.equ ERT_ZBUF, 40
.equ ERT_COLOR, 48
.equ ERT_MODE, 52
.equ ERT_ROWBYTES, 56
.equ ERT_PX, 64
.equ ERT_PY, 72
.equ ERT_E0, 80
.equ ERT_E1, 88
.equ ERT_PIDX, 96
.equ ERT_Z, 104
.equ ERT_IZ, 112
.equ ERT_FRAME, 128

.type eb_raster_tri, @function
eb_raster_tri:
    test    rdi, rdi
    jz      .Lert51_bad
    test    rsi, rsi
    jz      .Lert51_bad
    test    rdx, rdx
    jz      .Lert51_bad
    test    rcx, rcx
    jz      .Lert51_bad
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, ERT_FRAME
    mov     rbx, rdi                    # p0
    mov     rbp, rsi                    # p1
    mov     r15, rdx                    # p2
    mov     r12, rcx                    # ctx
    mov     rax, qword ptr [r12 + 0]
    mov     qword ptr [rsp + ERT_FB], rax
    mov     rax, qword ptr [r12 + 8]
    mov     qword ptr [rsp + ERT_ZBUF], rax
    mov     eax, dword ptr [r12 + 24]
    mov     dword ptr [rsp + ERT_COLOR], eax
    mov     eax, dword ptr [r12 + 28]
    mov     dword ptr [rsp + ERT_MODE], eax
    mov     eax, dword ptr [r12 + 16]
    shl     eax, 2
    mov     dword ptr [rsp + ERT_ROWBYTES], eax
    mov     r13d, dword ptr [r12 + 16]  # w
    mov     r14d, dword ptr [r12 + 20]  # h
    # area = (x1-x0)*(y2-y0) - (y1-y0)*(x2-x0)
    movsd   xmm1, qword ptr [rbp + 0]
    subsd   xmm1, qword ptr [rbx + 0]
    movsd   xmm2, qword ptr [r15 + 8]
    subsd   xmm2, qword ptr [rbx + 8]
    mulsd   xmm1, xmm2
    movsd   xmm3, qword ptr [rbp + 8]
    subsd   xmm3, qword ptr [rbx + 8]
    movsd   xmm4, qword ptr [r15 + 0]
    subsd   xmm4, qword ptr [rbx + 0]
    mulsd   xmm3, xmm4
    subsd   xmm1, xmm3
    movsd   xmm0, xmm1
    andpd   xmm0, xmmword ptr [rip + egb_abs_mask]
    ucomisd xmm0, qword ptr [rip + egb_eps_d]
    jbe     .Lert51_done
    ucomisd xmm1, qword ptr [rip + egb_zero_d]
    ja      .Lert51_area_pos
    mov     rax, rbp
    mov     rbp, r15
    mov     r15, rax
    xorpd   xmm1, xmmword ptr [rip + egb_sign_mask]
.Lert51_area_pos:
    movsd   qword ptr [rsp + ERT_AREA], xmm1
    # bbox x
    movsd   xmm2, qword ptr [rbx + 0]
    movsd   xmm3, qword ptr [rbp + 0]
    minsd   xmm2, xmm3
    movsd   xmm3, qword ptr [r15 + 0]
    minsd   xmm2, xmm3
    movsd   xmm4, qword ptr [rbx + 0]
    movsd   xmm3, qword ptr [rbp + 0]
    maxsd   xmm4, xmm3
    movsd   xmm3, qword ptr [r15 + 0]
    maxsd   xmm4, xmm3
    roundsd xmm2, xmm2, 1
    roundsd xmm4, xmm4, 2
    cvttsd2si eax, xmm2
    cvttsd2si ecx, xmm4
    test    eax, eax
    jns     .Lert51_x0ok
    xor     eax, eax
.Lert51_x0ok:
    cmp     eax, r13d
    jle     .Lert51_x0in
    mov     eax, r13d
.Lert51_x0in:
    test    ecx, ecx
    jns     .Lert51_x1ok
    xor     ecx, ecx
.Lert51_x1ok:
    cmp     ecx, r13d
    jle     .Lert51_x1in
    mov     ecx, r13d
.Lert51_x1in:
    mov     dword ptr [rsp + ERT_BX0], eax
    mov     dword ptr [rsp + ERT_BX1], ecx
    cmp     eax, ecx
    jge     .Lert51_done
    # bbox y
    movsd   xmm2, qword ptr [rbx + 8]
    movsd   xmm3, qword ptr [rbp + 8]
    minsd   xmm2, xmm3
    movsd   xmm3, qword ptr [r15 + 8]
    minsd   xmm2, xmm3
    movsd   xmm4, qword ptr [rbx + 8]
    movsd   xmm3, qword ptr [rbp + 8]
    maxsd   xmm4, xmm3
    movsd   xmm3, qword ptr [r15 + 8]
    maxsd   xmm4, xmm3
    roundsd xmm2, xmm2, 1
    roundsd xmm4, xmm4, 2
    cvttsd2si eax, xmm2
    cvttsd2si ecx, xmm4
    test    eax, eax
    jns     .Lert51_y0ok
    xor     eax, eax
.Lert51_y0ok:
    cmp     eax, r14d
    jle     .Lert51_y0in
    mov     eax, r14d
.Lert51_y0in:
    test    ecx, ecx
    jns     .Lert51_y1ok
    xor     ecx, ecx
.Lert51_y1ok:
    cmp     ecx, r14d
    jle     .Lert51_y1in
    mov     ecx, r14d
.Lert51_y1in:
    mov     dword ptr [rsp + ERT_BY0], eax
    mov     dword ptr [rsp + ERT_BY1], ecx
    cmp     eax, ecx
    jge     .Lert51_done
    mov     eax, dword ptr [rsp + ERT_BY0]
    mov     dword ptr [rsp + ERT_Y], eax
.Lert51_row:
    mov     eax, dword ptr [rsp + ERT_Y]
    cmp     eax, dword ptr [rsp + ERT_BY1]
    jge     .Lert51_done
    cvtsi2sd xmm6, eax
    addsd   xmm6, qword ptr [rip + egb_half_d]
    movsd   qword ptr [rsp + ERT_PY], xmm6
    mov     eax, dword ptr [rsp + ERT_BX0]
    mov     dword ptr [rsp + ERT_X], eax
.Lert51_col:
    mov     eax, dword ptr [rsp + ERT_X]
    cmp     eax, dword ptr [rsp + ERT_BX1]
    jge     .Lert51_next_row
    cvtsi2sd xmm5, eax
    addsd   xmm5, qword ptr [rip + egb_half_d]
    movsd   qword ptr [rsp + ERT_PX], xmm5
    # e0 = edge(p1,p2,P)
    movsd   xmm0, qword ptr [r15 + 0]
    subsd   xmm0, qword ptr [rbp + 0]
    movsd   xmm1, qword ptr [rsp + ERT_PY]
    subsd   xmm1, qword ptr [rbp + 8]
    mulsd   xmm0, xmm1
    movsd   xmm2, qword ptr [r15 + 8]
    subsd   xmm2, qword ptr [rbp + 8]
    movsd   xmm3, qword ptr [rsp + ERT_PX]
    subsd   xmm3, qword ptr [rbp + 0]
    mulsd   xmm2, xmm3
    subsd   xmm0, xmm2
    movsd   qword ptr [rsp + ERT_E0], xmm0
    ucomisd xmm0, qword ptr [rip + egb_zero_d]
    ja      .Lert51_e0_ok
    jb      .Lert51_next_col
    jp      .Lert51_next_col
    movsd   xmm1, qword ptr [r15 + 8]
    subsd   xmm1, qword ptr [rbp + 8]
    ucomisd xmm1, qword ptr [rip + egb_zero_d]
    ja      .Lert51_e0_ok
    jb      .Lert51_next_col
    movsd   xmm2, qword ptr [r15 + 0]
    subsd   xmm2, qword ptr [rbp + 0]
    ucomisd xmm2, qword ptr [rip + egb_zero_d]
    jbe     .Lert51_next_col
.Lert51_e0_ok:
    # e1 = edge(p2,p0,P)
    movsd   xmm0, qword ptr [rbx + 0]
    subsd   xmm0, qword ptr [r15 + 0]
    movsd   xmm1, qword ptr [rsp + ERT_PY]
    subsd   xmm1, qword ptr [r15 + 8]
    mulsd   xmm0, xmm1
    movsd   xmm2, qword ptr [rbx + 8]
    subsd   xmm2, qword ptr [r15 + 8]
    movsd   xmm3, qword ptr [rsp + ERT_PX]
    subsd   xmm3, qword ptr [r15 + 0]
    mulsd   xmm2, xmm3
    subsd   xmm0, xmm2
    movsd   qword ptr [rsp + ERT_E1], xmm0
    ucomisd xmm0, qword ptr [rip + egb_zero_d]
    ja      .Lert51_e1_ok
    jb      .Lert51_next_col
    jp      .Lert51_next_col
    movsd   xmm1, qword ptr [rbx + 8]
    subsd   xmm1, qword ptr [r15 + 8]
    ucomisd xmm1, qword ptr [rip + egb_zero_d]
    ja      .Lert51_e1_ok
    jb      .Lert51_next_col
    movsd   xmm2, qword ptr [rbx + 0]
    subsd   xmm2, qword ptr [r15 + 0]
    ucomisd xmm2, qword ptr [rip + egb_zero_d]
    jbe     .Lert51_next_col
.Lert51_e1_ok:
    # e2 = edge(p0,p1,P)
    movsd   xmm0, qword ptr [rbp + 0]
    subsd   xmm0, qword ptr [rbx + 0]
    movsd   xmm1, qword ptr [rsp + ERT_PY]
    subsd   xmm1, qword ptr [rbx + 8]
    mulsd   xmm0, xmm1
    movsd   xmm2, qword ptr [rbp + 8]
    subsd   xmm2, qword ptr [rbx + 8]
    movsd   xmm3, qword ptr [rsp + ERT_PX]
    subsd   xmm3, qword ptr [rbx + 0]
    mulsd   xmm2, xmm3
    subsd   xmm0, xmm2
    ucomisd xmm0, qword ptr [rip + egb_zero_d]
    ja      .Lert51_e2_ok
    jb      .Lert51_next_col
    jp      .Lert51_next_col
    movsd   xmm1, qword ptr [rbp + 8]
    subsd   xmm1, qword ptr [rbx + 8]
    ucomisd xmm1, qword ptr [rip + egb_zero_d]
    ja      .Lert51_e2_ok
    jb      .Lert51_next_col
    movsd   xmm2, qword ptr [rbp + 0]
    subsd   xmm2, qword ptr [rbx + 0]
    ucomisd xmm2, qword ptr [rip + egb_zero_d]
    jbe     .Lert51_next_col
.Lert51_e2_ok:
    movsd   xmm4, qword ptr [rsp + ERT_E0]
    movsd   xmm5, qword ptr [rsp + ERT_E1]
    movsd   xmm6, xmm0
    # iz = sum(e_i * invw_i) / area
    movsd   xmm1, qword ptr [rbx + 16]
    mulsd   xmm1, xmm4
    movsd   xmm2, qword ptr [rbp + 16]
    mulsd   xmm2, xmm5
    addsd   xmm1, xmm2
    movsd   xmm2, qword ptr [r15 + 16]
    mulsd   xmm2, xmm6
    addsd   xmm1, xmm2
    divsd   xmm1, qword ptr [rsp + ERT_AREA]
    movsd   qword ptr [rsp + ERT_IZ], xmm1
    # z = sum(e_i * z_i) / area
    movsd   xmm7, qword ptr [rbx + 24]
    mulsd   xmm7, xmm4
    movsd   xmm2, qword ptr [rbp + 24]
    mulsd   xmm2, xmm5
    addsd   xmm7, xmm2
    movsd   xmm2, qword ptr [r15 + 24]
    mulsd   xmm2, xmm6
    addsd   xmm7, xmm2
    divsd   xmm7, qword ptr [rsp + ERT_AREA]
    movsd   qword ptr [rsp + ERT_Z], xmm7
    ucomisd xmm7, qword ptr [rip + egb_zero_d]
    jb      .Lert51_next_col
    ucomisd xmm7, qword ptr [rip + egb_one_d]
    ja      .Lert51_next_col
    # pixel index = y*w + x
    mov     eax, dword ptr [rsp + ERT_Y]
    imul    eax, r13d
    mov     ecx, dword ptr [rsp + ERT_X]
    add     eax, ecx
    mov     dword ptr [rsp + ERT_PIDX], eax
    # depth test
    mov     r8, qword ptr [rsp + ERT_ZBUF]
    test    r8, r8
    jz      .Lert51_depth_ok
    movss   xmm1, dword ptr [r8 + rax * 4]
    cvtss2sd xmm1, xmm1
    ucomisd xmm7, xmm1
    ja      .Lert51_next_col
.Lert51_depth_ok:
    # u = (sum e_i*u_i*invw_i) / (sum e_i*invw_i)  (area cancels via iz)
    # numerator scaled by area; denominator = iz*area -> divide by iz*area
    movsd   xmm1, qword ptr [rsp + ERT_IZ]
    mulsd   xmm1, qword ptr [rsp + ERT_AREA]   # denom = sum e*invw
    movsd   xmm2, qword ptr [rbx + 32]
    mulsd   xmm2, qword ptr [rbx + 16]
    mulsd   xmm2, xmm4
    movsd   xmm3, qword ptr [rbp + 32]
    mulsd   xmm3, qword ptr [rbp + 16]
    mulsd   xmm3, xmm5
    addsd   xmm2, xmm3
    movsd   xmm3, qword ptr [r15 + 32]
    mulsd   xmm3, qword ptr [r15 + 16]
    mulsd   xmm3, xmm6
    addsd   xmm2, xmm3
    divsd   xmm2, xmm1
    # v
    movsd   xmm3, qword ptr [rbx + 40]
    mulsd   xmm3, qword ptr [rbx + 16]
    mulsd   xmm3, xmm4
    movsd   xmm7, qword ptr [rbp + 40]
    mulsd   xmm7, qword ptr [rbp + 16]
    mulsd   xmm7, xmm5
    addsd   xmm3, xmm7
    movsd   xmm7, qword ptr [r15 + 40]
    mulsd   xmm7, qword ptr [r15 + 16]
    mulsd   xmm7, xmm6
    addsd   xmm3, xmm7
    divsd   xmm3, xmm1
    # wrap u,v to [0,1): x - floor(x)
    roundsd xmm4, xmm2, 1
    subsd   xmm2, xmm4
    roundsd xmm5, xmm3, 1
    subsd   xmm3, xmm5
    mulsd   xmm2, qword ptr [rip + egb_16_d]
    mulsd   xmm3, qword ptr [rip + egb_16_d]
    cvttsd2si eax, xmm2
    cvttsd2si ecx, xmm3
    test    eax, eax
    jns     .Lert51_tx_lo
    xor     eax, eax
.Lert51_tx_lo:
    cmp     eax, 15
    jle     .Lert51_tx_hi
    mov     eax, 15
.Lert51_tx_hi:
    test    ecx, ecx
    jns     .Lert51_ty_lo
    xor     ecx, ecx
.Lert51_ty_lo:
    cmp     ecx, 15
    jle     .Lert51_ty_hi
    mov     ecx, 15
.Lert51_ty_hi:
    shl     ecx, 4
    add     ecx, eax
    lea     rdx, [rip + veg_indices]
    movzx   eax, byte ptr [rdx + rcx]
    lea     rdx, [rip + veg_palette]
    add     rdx, rax
    add     rdx, rax
    add     rdx, rax
    movzx   r8d, byte ptr [rdx]         # tex R
    movzx   r9d, byte ptr [rdx + 1]     # tex G
    movzx   r10d, byte ptr [rdx + 2]    # tex B
    # beam color components
    mov     r11d, dword ptr [rsp + ERT_COLOR]
    mov     eax, r11d
    shr     eax, 16
    and     eax, 255                    # cr
    imul    r8d, eax
    mov     ecx, r8d
    add     ecx, 128
    mov     eax, ecx
    shr     eax, 8
    add     ecx, eax
    shr     ecx, 8
    mov     r8d, ecx                    # src R
    mov     eax, r11d
    shr     eax, 8
    and     eax, 255
    imul    r9d, eax
    mov     ecx, r9d
    add     ecx, 128
    mov     eax, ecx
    shr     eax, 8
    add     ecx, eax
    shr     ecx, 8
    mov     r9d, ecx                    # src G
    mov     eax, r11d
    and     eax, 255
    imul    r10d, eax
    mov     ecx, r10d
    add     ecx, 128
    mov     eax, ecx
    shr     eax, 8
    add     ecx, eax
    shr     ecx, 8
    mov     r10d, ecx                   # src B
    mov     r14d, dword ptr [rsp + ERT_PIDX]
    mov     rdx, qword ptr [rsp + ERT_FB]
    lea     rdx, [rdx + r14 * 4]
    cmp     dword ptr [rsp + ERT_MODE], 0
    jne     .Lert51_glow
    # solid: opaque write
    mov     eax, r8d
    shl     eax, 16
    or      eax, 0xff000000
    mov     ecx, r9d
    shl     ecx, 8
    or      eax, ecx
    or      eax, r10d
    mov     dword ptr [rdx], eax
    # write depth for solid
    mov     r8, qword ptr [rsp + ERT_ZBUF]
    test    r8, r8
    jz      .Lert51_next_col
    movsd   xmm0, qword ptr [rsp + ERT_Z]
    cvtsd2ss xmm0, xmm0
    movss   dword ptr [r8 + r14 * 4], xmm0
    jmp     .Lert51_next_col
.Lert51_glow:
    # glow: SRC_ALPHA (32/255), ONE_MINUS_SRC_ALPHA (223/255)
    mov     r11d, dword ptr [rdx]       # dst pixel
    mov     eax, r11d
    shr     eax, 16
    and     eax, 255                    # dst R
    imul    r8d, r8d, 32
    imul    eax, eax, 223
    add     r8d, eax
    add     r8d, 127
    mov     eax, r8d
    shr     eax, 8
    add     r8d, eax
    shr     r8d, 8
    mov     eax, r11d
    shr     eax, 8
    and     eax, 255                    # dst G
    imul    r9d, r9d, 32
    imul    eax, eax, 223
    add     r9d, eax
    add     r9d, 127
    mov     eax, r9d
    shr     eax, 8
    add     r9d, eax
    shr     r9d, 8
    mov     eax, r11d
    and     eax, 255                    # dst B
    imul    r10d, r10d, 32
    imul    eax, eax, 223
    add     r10d, eax
    add     r10d, 127
    mov     eax, r10d
    shr     eax, 8
    add     r10d, eax
    shr     r10d, 8
    mov     eax, r8d
    shl     eax, 16
    or      eax, 0xff000000
    mov     ecx, r9d
    shl     ecx, 8
    or      eax, ecx
    or      eax, r10d
    mov     dword ptr [rdx], eax
.Lert51_next_col:
    inc     dword ptr [rsp + ERT_X]
    jmp     .Lert51_col
.Lert51_next_row:
    inc     dword ptr [rsp + ERT_Y]
    jmp     .Lert51_row
.Lert51_done:
    add     rsp, ERT_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lert51_bad:
    xor     eax, eax
    ret
.size eb_raster_tri, . - eb_raster_tri

.section .rodata
.align 16
egb_sign_f:    .long 0x80000000, 0, 0, 0
.align 8
egb_q_first_x:  .double 0.0, 0.0, 1.0, -1.0
egb_q_first_z:  .double 1.0, -1.0, 0.0, 0.0
egb_q_second_x: .double 1.0, -1.0, 0.0, 0.0
egb_q_second_z: .double 0.0, 0.0, -1.0, 1.0

.section .text
.equ EBR_V, 0
.equ EBR_CV, 192
.equ EBR_PV, 576
.equ EBR_CTX, 960
.equ EBR_SCR, 1008
.equ EBR_FRAME, 1176

.equ EBS_X, 0
.equ EBS_Y, 8
.equ EBS_Z, 16
.equ EBS_H, 24
.equ EBS_SCALE, 28
.equ EBS_ANIM, 32
.equ EBS_COLOR, 36
.equ EBS_SIN, 40
.equ EBS_COS, 48
.equ EBS_YSTART, 56
.equ EBS_YEND, 64
.equ EBS_UV, 72
.equ EBS_TMPF, 80
.equ EBS_TMPF2, 84
.equ EBS_RADIUS_D, 88
.equ EBS_RADIUS_F, 96
.equ EBS_VV1, 100
.equ EBS_VV2, 104
.equ EBS_TMPF3, 108
.equ EBS_WORLD, 112
.equ EBS_Q, 136
.equ EBS_I, 140
.equ EBS_CNT, 144
.equ EBS_TMPQ, 152

# ---------------------------------------------------------------------------
# end_gateway_beam_render(rdi=cam, rsi=fb, rdx=zbuf, ecx=w, r8d=h, r9=params)
#   -> eax 1 drawn / 0 height<=0 / -1 invalid
# SoftGL-style CPU raster: official VP matrix, near clip z+w>=0, nearest
# texel from official 16x16 end_gateway_beam.png table (B2), two passes
# (solid opaque depth-write, glow alpha 32/255 no depth-write).
# ---------------------------------------------------------------------------
.global end_gateway_beam_render
.type end_gateway_beam_render, @function
end_gateway_beam_render:
    test    rdi, rdi
    jz      .Legbr_bad
    test    rsi, rsi
    jz      .Legbr_bad
    test    r9, r9
    jz      .Legbr_bad
    test    ecx, ecx
    jle     .Legbr_bad
    test    r8d, r8d
    jle     .Legbr_bad
    cmp     ecx, 8192
    jg      .Legbr_bad
    cmp     r8d, 8192
    jg      .Legbr_bad
    cmp     dword ptr [r9 + EGBP_HEIGHT], 0
    jle     .Legbr_none
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, EBR_FRAME
    mov     rbx, rdi                    # cam
    mov     rbp, rsi                    # fb
    mov     r12, rdx                    # zbuf (may be NULL)
    mov     r13d, ecx                   # w
    mov     r14d, r8d                   # h
    mov     r15, r9                     # params
    # copy params into stack scratch
    mov     rax, qword ptr [r15 + EGBP_X]
    mov     qword ptr [rsp + EBR_SCR + EBS_X], rax
    mov     rax, qword ptr [r15 + EGBP_Y]
    mov     qword ptr [rsp + EBR_SCR + EBS_Y], rax
    mov     rax, qword ptr [r15 + EGBP_Z]
    mov     qword ptr [rsp + EBR_SCR + EBS_Z], rax
    mov     eax, dword ptr [r15 + EGBP_HEIGHT]
    mov     dword ptr [rsp + EBR_SCR + EBS_H], eax
    mov     eax, dword ptr [r15 + EGBP_SCALE]
    mov     dword ptr [rsp + EBR_SCR + EBS_SCALE], eax
    mov     eax, dword ptr [r15 + EGBP_ANIM]
    mov     dword ptr [rsp + EBR_SCR + EBS_ANIM], eax
    mov     eax, dword ptr [r15 + EGBP_COLOR]
    mov     dword ptr [rsp + EBR_SCR + EBS_COLOR], eax
    # context
    lea     rcx, [rsp + EBR_CTX]
    mov     qword ptr [rcx + 0], rbp
    mov     qword ptr [rcx + 8], r12
    mov     dword ptr [rcx + 16], r13d
    mov     dword ptr [rcx + 20], r14d
    mov     eax, dword ptr [rsp + EBR_SCR + EBS_COLOR]
    mov     dword ptr [rcx + 24], eax
    mov     dword ptr [rcx + 28], 0
    mov     dword ptr [rcx + 32], 32
    mov     eax, r13d
    shl     eax, 2
    mov     dword ptr [rcx + 36], eax
    # beamStartY = y - height, beamEndY = y + height (height int -> double)
    cvtsi2sd xmm0, dword ptr [rsp + EBR_SCR + EBS_H]
    movsd   xmm1, qword ptr [rsp + EBR_SCR + EBS_Y]
    movsd   xmm2, xmm1
    subsd   xmm2, xmm0
    movsd   qword ptr [rsp + EBR_SCR + EBS_YSTART], xmm2
    addsd   xmm1, xmm0
    movsd   qword ptr [rsp + EBR_SCR + EBS_YEND], xmm1
    # angle = anim * 2.25f - 45.0f; rad = angle * (float)(PI/180)
    movss   xmm0, dword ptr [rsp + EBR_SCR + EBS_ANIM]
    mulss   xmm0, dword ptr [rip + egb_2_25_f]
    subss   xmm0, dword ptr [rip + egb_45_f]
    mulss   xmm0, dword ptr [rip + egb_deg_f]
    movss   dword ptr [rsp + EBR_SCR + EBS_TMPF], xmm0
    cvtss2sd xmm0, xmm0
    call    mth_sin
    cvtss2sd xmm0, xmm0
    movsd   qword ptr [rsp + EBR_SCR + EBS_SIN], xmm0
    movss   xmm0, dword ptr [rsp + EBR_SCR + EBS_TMPF]
    cvtss2sd xmm0, xmm0
    call    mth_cos
    cvtss2sd xmm0, xmm0
    movsd   qword ptr [rsp + EBR_SCR + EBS_COS], xmm0
    # official BeaconRenderer UV interpolation (heightParam = 2 * state.height)
    lea     rdi, [rsp + EBR_SCR + EBS_UV]
    movss   xmm0, dword ptr [rsp + EBR_SCR + EBS_ANIM]
    mov     esi, dword ptr [rsp + EBR_SCR + EBS_H]
    movss   xmm1, dword ptr [rsp + EBR_SCR + EBS_SCALE]
    call    egb_beam_uv
    # pass loop: 0 solid, 1 glow
    mov     dword ptr [rsp + EBR_SCR + EBS_TMPQ], 0
.Legbr_pass:
    mov     eax, dword ptr [rsp + EBR_SCR + EBS_TMPQ]
    cmp     eax, 2
    jge     .Legbr_done
    lea     rcx, [rsp + EBR_CTX]
    mov     dword ptr [rcx + 28], eax   # mode = pass
    # radius
    test    eax, eax
    jnz     .Legbr_glow_radius
    movss   xmm0, dword ptr [rip + egb_r_solid_f]
    jmp     .Legbr_radius_ok
.Legbr_glow_radius:
    movss   xmm0, dword ptr [rip + egb_r_glow_f]
.Legbr_radius_ok:
    movss   dword ptr [rsp + EBR_SCR + EBS_RADIUS_F], xmm0
    cvtss2sd xmm1, xmm0
    movsd   qword ptr [rsp + EBR_SCR + EBS_RADIUS_D], xmm1
    # vv2 = uv[1]; vv1 = pass ? uv[3] : uv[2]
    movss   xmm0, dword ptr [rsp + EBR_SCR + EBS_UV + 4]
    movss   dword ptr [rsp + EBR_SCR + EBS_VV2], xmm0
    movss   xmm0, dword ptr [rsp + EBR_SCR + EBS_UV + 8]
    cmp     eax, 1
    jne     .Legbr_vv1_ok
    movss   xmm0, dword ptr [rsp + EBR_SCR + EBS_UV + 12]
.Legbr_vv1_ok:
    movss   dword ptr [rsp + EBR_SCR + EBS_VV1], xmm0
    # quad loop
    mov     dword ptr [rsp + EBR_SCR + EBS_Q], 0
.Legbr_quad:
    cmp     dword ptr [rsp + EBR_SCR + EBS_Q], 4
    jge     .Legbr_next_pass
    mov     dword ptr [rsp + EBR_SCR + EBS_I], 0
.Legbr_vert:
    mov     eax, dword ptr [rsp + EBR_SCR + EBS_I]
    cmp     eax, 4
    jge     .Legbr_vert_done
    mov     ecx, dword ptr [rsp + EBR_SCR + EBS_Q]
    # select first/second corner table based on i < 2
    cmp     eax, 2
    jge     .Legbr_second
    lea     rdx, [rip + egb_q_first_x]
    lea     rsi, [rip + egb_q_first_z]
    jmp     .Legbr_tables
.Legbr_second:
    lea     rdx, [rip + egb_q_second_x]
    lea     rsi, [rip + egb_q_second_z]
.Legbr_tables:
    movsd   xmm0, qword ptr [rdx + rcx * 8]
    mulsd   xmm0, qword ptr [rsp + EBR_SCR + EBS_RADIUS_D]  # lx
    movsd   xmm1, qword ptr [rsi + rcx * 8]
    mulsd   xmm1, qword ptr [rsp + EBR_SCR + EBS_RADIUS_D]  # lz
    # wx = X + lx*cos + lz*sin
    movsd   xmm2, qword ptr [rsp + EBR_SCR + EBS_COS]
    mulsd   xmm2, xmm0
    movsd   xmm3, qword ptr [rsp + EBR_SCR + EBS_SIN]
    mulsd   xmm3, xmm1
    addsd   xmm2, xmm3
    addsd   xmm2, qword ptr [rsp + EBR_SCR + EBS_X]
    movsd   qword ptr [rsp + EBR_SCR + EBS_WORLD + 0], xmm2
    # wz = Z - lx*sin + lz*cos
    movsd   xmm2, qword ptr [rsp + EBR_SCR + EBS_SIN]
    mulsd   xmm2, xmm0
    movsd   xmm3, qword ptr [rsp + EBR_SCR + EBS_COS]
    mulsd   xmm3, xmm1
    subsd   xmm3, xmm2
    addsd   xmm3, qword ptr [rsp + EBR_SCR + EBS_Z]
    movsd   qword ptr [rsp + EBR_SCR + EBS_WORLD + 16], xmm3
    # wy: i==0 or i==3 -> beamEnd, else beamStart
    mov     eax, dword ptr [rsp + EBR_SCR + EBS_I]
    test    eax, eax
    jz      .Legbr_wy_end
    cmp     eax, 3
    je      .Legbr_wy_end
    movsd   xmm4, qword ptr [rsp + EBR_SCR + EBS_YSTART]
    jmp     .Legbr_wy_ok
.Legbr_wy_end:
    movsd   xmm4, qword ptr [rsp + EBR_SCR + EBS_YEND]
.Legbr_wy_ok:
    movsd   qword ptr [rsp + EBR_SCR + EBS_WORLD + 8], xmm4
    # clip = VP * world
    lea     rdi, [rbx + CAM_VP]
    lea     rsi, [rsp + EBR_SCR + EBS_WORLD]
    mov     eax, dword ptr [rsp + EBR_SCR + EBS_I]
    imul    rax, rax, 48
    lea     rdx, [rsp + EBR_V + rax]
    call    mat4_transform_point
    # uv
    mov     eax, dword ptr [rsp + EBR_SCR + EBS_I]
    imul    rax, rax, 48
    lea     rcx, [rsp + EBR_V + rax]
    cmp     eax, eax                    # no-op preserve flags? compute u
    mov     eax, dword ptr [rsp + EBR_SCR + EBS_I]
    cmp     eax, 2
    jl      .Legbr_u1
    movsd   xmm0, qword ptr [rip + egb_zero_d]
    jmp     .Legbr_u_ok
.Legbr_u1:
    movsd   xmm0, qword ptr [rip + egb_one_d]
.Legbr_u_ok:
    movsd   qword ptr [rcx + 32], xmm0
    mov     eax, dword ptr [rsp + EBR_SCR + EBS_I]
    test    eax, eax
    jz      .Legbr_v1
    cmp     eax, 3
    je      .Legbr_v1
    movss   xmm0, dword ptr [rsp + EBR_SCR + EBS_VV2]
    jmp     .Legbr_v_ok
.Legbr_v1:
    movss   xmm0, dword ptr [rsp + EBR_SCR + EBS_VV1]
.Legbr_v_ok:
    cvtss2sd xmm0, xmm0
    movsd   qword ptr [rcx + 40], xmm0
    inc     dword ptr [rsp + EBR_SCR + EBS_I]
    jmp     .Legbr_vert
.Legbr_vert_done:
    # clip near
    lea     rdi, [rsp + EBR_V]
    mov     esi, 4
    lea     rdx, [rsp + EBR_CV]
    call    eb_clip_near
    mov     dword ptr [rsp + EBR_SCR + EBS_CNT], eax
    cmp     eax, 3
    jl      .Legbr_next_quad
    # project clipped vertices into PV
    mov     dword ptr [rsp + EBR_SCR + EBS_I], 0
.Legbr_proj:
    mov     eax, dword ptr [rsp + EBR_SCR + EBS_I]
    cmp     eax, dword ptr [rsp + EBR_SCR + EBS_CNT]
    jge     .Legbr_proj_done
    imul    rax, rax, 48
    lea     rcx, [rsp + EBR_CV + rax]
    movsd   xmm4, qword ptr [rcx + 24]  # w
    ucomisd xmm4, qword ptr [rip + egb_eps_d]
    jbe     .Legbr_next_quad           # behind eye; discard quad
    movsd   xmm0, qword ptr [rip + egb_one_d]
    divsd   xmm0, xmm4                  # invw
    movsd   xmm1, qword ptr [rcx + 0]
    mulsd   xmm1, xmm0                  # ndcx
    movsd   xmm2, qword ptr [rcx + 8]
    mulsd   xmm2, xmm0                  # ndcy
    movsd   xmm3, qword ptr [rcx + 16]
    mulsd   xmm3, xmm0                  # ndcz
    # sx = (ndcx*0.5 + 0.5) * W
    mulsd   xmm1, qword ptr [rip + egb_half_d]
    addsd   xmm1, qword ptr [rip + egb_half_d]
    cvtsi2sd xmm5, r13d
    mulsd   xmm1, xmm5
    # sy = (0.5 - ndcy*0.5) * H
    mulsd   xmm2, qword ptr [rip + egb_half_d]
    movsd   xmm6, qword ptr [rip + egb_half_d]
    subsd   xmm6, xmm2
    cvtsi2sd xmm5, r14d
    mulsd   xmm6, xmm5
    # z01 = ndcz*0.5 + 0.5
    mulsd   xmm3, qword ptr [rip + egb_half_d]
    addsd   xmm3, qword ptr [rip + egb_half_d]
    mov     eax, dword ptr [rsp + EBR_SCR + EBS_I]
    imul    rax, rax, 48
    lea     rdx, [rsp + EBR_PV + rax]
    movsd   qword ptr [rdx + 0], xmm1
    movsd   qword ptr [rdx + 8], xmm6
    movsd   qword ptr [rdx + 16], xmm0
    movsd   qword ptr [rdx + 24], xmm3
    movsd   xmm1, qword ptr [rcx + 32]
    movsd   qword ptr [rdx + 32], xmm1
    movsd   xmm1, qword ptr [rcx + 40]
    movsd   qword ptr [rdx + 40], xmm1
    inc     dword ptr [rsp + EBR_SCR + EBS_I]
    jmp     .Legbr_proj
.Legbr_proj_done:
    # fan triangles
    mov     dword ptr [rsp + EBR_SCR + EBS_I], 1
.Legbr_fan:
    mov     eax, dword ptr [rsp + EBR_SCR + EBS_I]
    inc     eax
    cmp     eax, dword ptr [rsp + EBR_SCR + EBS_CNT]
    jge     .Legbr_next_quad
    lea     rdi, [rsp + EBR_PV]
    mov     eax, dword ptr [rsp + EBR_SCR + EBS_I]
    imul    rax, rax, 48
    lea     rsi, [rsp + EBR_PV + rax]
    mov     eax, dword ptr [rsp + EBR_SCR + EBS_I]
    inc     eax
    imul    rax, rax, 48
    lea     rdx, [rsp + EBR_PV + rax]
    lea     rcx, [rsp + EBR_CTX]
    call    eb_raster_tri
    inc     dword ptr [rsp + EBR_SCR + EBS_I]
    jmp     .Legbr_fan
.Legbr_next_quad:
    inc     dword ptr [rsp + EBR_SCR + EBS_Q]
    jmp     .Legbr_quad
.Legbr_next_pass:
    inc     dword ptr [rsp + EBR_SCR + EBS_TMPQ]
    jmp     .Legbr_pass
.Legbr_done:
    mov     eax, 1
    add     rsp, EBR_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Legbr_none:
    xor     eax, eax
    ret
.Legbr_bad:
    mov     eax, -1
    ret
.size end_gateway_beam_render, . - end_gateway_beam_render

# ---------------------------------------------------------------------------
# end_gateway_global_render(rdi=cam, rsi=fb, rdx=zbuf, ecx=w, r8d=h)
#   -> eax 1 drawn / 0 none / -1 invalid
# Uses global gateway state/pos/gametime; partial=0.0f, maxY=255 (End).
# ---------------------------------------------------------------------------
.global end_gateway_global_render
.type end_gateway_global_render, @function
end_gateway_global_render:
    test    rdi, rdi
    jz      .Leggr_bad
    test    rsi, rsi
    jz      .Leggr_bad
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 72
    mov     rbx, rdi                    # cam
    mov     rbp, rsi                    # fb
    mov     r12, rdx                    # zbuf
    mov     r13d, ecx                   # w
    mov     r14d, r8d                   # h
    # extract official render state into rsp+0 (16 bytes)
    lea     rax, [rip + egb_global_state]
    mov     rsi, rax
    mov     rdi, rsp
    mov     rdx, qword ptr [rip + egb_global_gametime]
    mov     ecx, EGB_END_MAX_Y
    xorps   xmm0, xmm0
    call    egb_extract_render_state
    test    eax, eax
    jle     .Leggr_none
    mov     r15d, eax                   # height
    lea     rdi, [rsp + 56]
    call    end_gateway_global_get_pos
    # params at rsp+16
    mov     eax, dword ptr [rsp + 56]
    cvtsi2sd xmm0, eax
    addsd   xmm0, qword ptr [rip + egb_half_d]
    movsd   qword ptr [rsp + 16 + EGBP_X], xmm0
    mov     eax, dword ptr [rsp + 60]
    cvtsi2sd xmm0, eax
    movsd   qword ptr [rsp + 16 + EGBP_Y], xmm0
    mov     eax, dword ptr [rsp + 64]
    cvtsi2sd xmm0, eax
    addsd   xmm0, qword ptr [rip + egb_half_d]
    movsd   qword ptr [rsp + 16 + EGBP_Z], xmm0
    mov     dword ptr [rsp + 16 + EGBP_HEIGHT], r15d
    mov     eax, dword ptr [rsp + EGRS_SCALE]
    mov     dword ptr [rsp + 16 + EGBP_SCALE], eax
    mov     eax, dword ptr [rsp + EGRS_ANIM]
    mov     dword ptr [rsp + 16 + EGBP_ANIM], eax
    mov     eax, dword ptr [rsp + EGRS_COLOR]
    mov     dword ptr [rsp + 16 + EGBP_COLOR], eax
    mov     rdi, rbx
    mov     rsi, rbp
    mov     rdx, r12
    mov     ecx, r13d
    mov     r8d, r14d
    lea     r9, [rsp + 16]
    call    end_gateway_beam_render
    jmp     .Leggr_ret
.Leggr_none:
    xor     eax, eax
.Leggr_ret:
    add     rsp, 72
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Leggr_bad:
    mov     eax, -1
    ret
.size end_gateway_global_render, . - end_gateway_global_render

# ---------------------------------------------------------------------------
# egb_beam_uv(rdi=out float[4], xmm0=anim float, esi=height int,
#             xmm1=scale float) -> eax 1/0
# out[0]=texVOff, out[1]=vv2, out[2]=solid vv1, out[3]=glow vv1.
# BeaconRenderer.submitBeaconBeam receives heightParam = state.height * 2.
# All steps are IEEE-754 binary32 to match Java 26.3 float evaluation.
# ---------------------------------------------------------------------------
.global egb_beam_uv
.type egb_beam_uv, @function
egb_beam_uv:
    test    rdi, rdi
    jz      .Legb_uv_bad
    push    rbx
    sub     rsp, 32
    mov     rbx, rdi
    movss   dword ptr [rsp + 0], xmm0   # anim
    movss   dword ptr [rsp + 4], xmm1   # scale
    mov     dword ptr [rsp + 8], esi    # height (state height)
    # scroll = -anim
    xorps   xmm0, xmmword ptr [rip + egb_sign_f]
    movss   dword ptr [rsp + 12], xmm0
    mulss   xmm0, dword ptr [rip + egb_0_2_f]
    movss   dword ptr [rsp + 16], xmm0  # t1 = scroll*0.2
    movss   xmm0, dword ptr [rsp + 12]
    mulss   xmm0, dword ptr [rip + egb_0_1_f]
    cvtss2sd xmm0, xmm0
    call    mth_floor_d
    cvtsi2ss xmm1, eax
    movss   xmm2, dword ptr [rsp + 16]
    subss   xmm2, xmm1
    movss   dword ptr [rsp + 16], xmm2  # t
    cvtss2sd xmm0, xmm2
    call    mth_floor_d
    cvtsi2ss xmm1, eax
    movss   xmm2, dword ptr [rsp + 16]
    subss   xmm2, xmm1                  # texVOff
    movss   dword ptr [rbx + 0], xmm2
    addss   xmm2, dword ptr [rip + egb_neg1_f]
    movss   dword ptr [rbx + 4], xmm2   # vv2
    # hparam = (float)(height * 2); prod = hparam * scale
    mov     eax, dword ptr [rsp + 8]
    add     eax, eax
    cvtsi2ss xmm0, eax
    mulss   xmm0, dword ptr [rsp + 4]
    movaps  xmm3, xmm0
    # solid vv1 = prod * (0.5f / 0.15f) + vv2
    movss   xmm1, dword ptr [rip + egb_half_f]
    divss   xmm1, dword ptr [rip + egb_r_solid_f]
    mulss   xmm0, xmm1
    addss   xmm0, xmm2
    movss   dword ptr [rbx + 8], xmm0
    # glow vv1 = prod + vv2
    addss   xmm3, xmm2
    movss   dword ptr [rbx + 12], xmm3
    mov     eax, 1
    add     rsp, 32
    pop     rbx
    ret
.Legb_uv_bad:
    xor     eax, eax
    ret
.size egb_beam_uv, . - egb_beam_uv

.section .note.GNU-stack,"",@progbits
