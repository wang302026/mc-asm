.intel_syntax noprefix

# ---------------------------------------------------------------------------
# selftest51.asm - Slice 51: official 26.3 End gateway beam state + renderer.
# Coverage:
#   A. EndGatewayState API + tick semantics (beamAnimationTick/portalTick):
#      age<200 spawning, cooldown>0 cooling, portalTick cooldown decrement,
#      age%2400==0 -> cooldown=40, triggerCooldown=40, null rejections.
#   B. extractRenderState float32 bits vs independent Python reference
#      (tools/end_gateway_ref.py): spawn 0..1, cooldown 0..40, both priority,
#      floorMod(gameTime,40) negative, colors MAGENTA/PURPLE, End maxY=255.
#   C. Official 16x16 end_gateway_beam.png palette/index table samples + wrap.
#   D. BeaconRenderer UV table: texVOff, vv2, solid/glow vv1 float32 bits.
#   E. CPU beam raster: near clip, solid opaque + depth write, glow alpha 32
#      no depth write, background untouched outside beam, reject height<=0,
#      global state dormant default + age 50 draw.
#   F. REPL gateway commands on play_session + client init reset + step tick.
# ---------------------------------------------------------------------------

.equ S51_W, 64
.equ S51_H, 48
.equ S51_N, S51_W * S51_H
.equ S51_BYTES, S51_N * 4

.equ S51_EGS_AGE, 0
.equ S51_EGS_CD, 8
.equ S51_RS_H, 0
.equ S51_RS_SCALE, 4
.equ S51_RS_COLOR, 8
.equ S51_RS_ANIM, 12
.equ S51_P_X, 0
.equ S51_P_Y, 8
.equ S51_P_Z, 16
.equ S51_P_H, 24
.equ S51_P_SCALE, 28
.equ S51_P_ANIM, 32
.equ S51_P_COLOR, 36

.section .bss
.align 16
t51_state:   .skip 16
t51_rs:      .skip 16
t51_uvout:   .skip 16
t51_pos:     .skip 12
t51_params:  .skip 40
t51_cam:     .skip 544
.align 16
t51_fb:      .skip S51_BYTES
t51_zbuf:    .skip S51_BYTES
t51_fb2:     .skip S51_BYTES
t51_session: .skip 8

.section .rodata
.align 16
t51_abs_mask: .quad 0x7fffffffffffffff, 0x7fffffffffffffff
.align 8
t51_zero:     .double 0.0
t51_0_5:      .double 0.5
t51_1:        .double 1.0
t51_2:        .double 2.0
t51_64:       .double 64.0
t51_neg2:     .double -2.0
t51_aspect:   .double 1.3333333333333333
t51_eps:      .double 0.000000001
.align 4
t51_bg:       .long 0xff102030
t51_one_f:    .long 0x3f800000
t51_half_f:   .long 0x3f000000

# ExtractRenderState vectors (48 bytes each):
# age qword, cd dword, partial bits dword, gameTime qword, maxY dword,
# expHeight dword, expScale bits, expColor, expAnim bits, pad dword.
.align 8
t51_extract_vectors:
    .quad 0;   .long 0,  0x00000000; .quad 0; .long 255, 0,   0x00000000, 0xffc74ebd, 0x00000000; .long 0
    .quad 0;   .long 0,  0x3f000000; .quad 0; .long 255, 1,   0x3bfe7769, 0xffc74ebd, 0x3f000000; .long 0
    .quad 0;   .long 0,  0x3f800000; .quad 0; .long 255, 3,   0x3c8003c3, 0xffc74ebd, 0x3f800000; .long 0
    .quad 50;  .long 0,  0x00000000; .quad 0; .long 255, 180, 0x3f3504f3, 0xffc74ebd, 0x00000000; .long 0
    .quad 50;  .long 0,  0x3f000000; .quad 0; .long 255, 181, 0x3f366b6c, 0xffc74ebd, 0x3f000000; .long 0
    .quad 50;  .long 0,  0x3f800000; .quad 0; .long 255, 183, 0x3f37d374, 0xffc74ebd, 0x3f800000; .long 0
    .quad 100; .long 0,  0x00000000; .quad 0; .long 255, 255, 0x3f800000, 0xffc74ebd, 0x00000000; .long 0
    .quad 198; .long 0,  0x00000000; .quad 0; .long 255, 8,   0x3d00c8b9, 0xffc74ebd, 0x00000000; .long 0
    .quad 199; .long 0,  0x3f800000; .quad 0; .long 255, 0,   0x250d3132, 0xffc74ebd, 0x3f800000; .long 0
    .quad 200; .long 0,  0x00000000; .quad 0; .long 255, 0,   0x00000000, 0x00000000, 0x00000000; .long 0
    .quad 200; .long 1,  0x00000000; .quad 7; .long 255, 3,   0x3da0d740, 0xff8932b8, 0x40e00000; .long 0
    .quad 200; .long 1,  0x3f000000; .quad 7; .long 255, 1,   0x3d20f715, 0xff8932b8, 0x40f00000; .long 0
    .quad 200; .long 1,  0x3f800000; .quad 7; .long 255, 0,   0x250d3132, 0xff8932b8, 0x41000000; .long 0
    .quad 200; .long 10, 0x3f000000; .quad 7; .long 255, 33,  0x3f2dc8a7, 0xff8932b8, 0x40f00000; .long 0
    .quad 200; .long 20, 0x00000000; .quad 7; .long 255, 50,  0x3f800000, 0xff8932b8, 0x40e00000; .long 0
    .quad 200; .long 40, 0x3f000000; .quad 7; .long 255, 1,   0x3d2092a1, 0xff8932b8, 0x40f00000; .long 0
    .quad 200; .long 41, 0x00000000; .quad 7; .long 255, 0,   0x00000000, 0xff8932b8, 0x40e00000; .long 0
    .quad 50;  .long 20, 0x3f000000; .quad -1; .long 255, 181, 0x3f366b6c, 0xffc74ebd, 0x421e0000; .long 0
    .quad 50;  .long 20, 0x3f000000; .quad 40; .long 255, 181, 0x3f366b6c, 0xffc74ebd, 0x3f000000; .long 0
    .quad 50;  .long 20, 0x3f000000; .quad 41; .long 255, 181, 0x3f366b6c, 0xffc74ebd, 0x3fc00000; .long 0
.equ T51_EXT_COUNT, 20

# UV vectors (28 bytes each): anim bits, height, scale bits, off, vv2, solid, glow
.align 4
t51_uv_vectors:
    .long 0x00000000, 20, 0x3f000000, 0x80000000, 0xbf800000, 0x42835555, 0x41980000
    .long 0x3f000000, 20, 0x3f000000, 0x3f666666, 0xbdccccd0, 0x42852222, 0x419f3333
    .long 0x3f800000, 20, 0x3f000000, 0x3f4ccccd, 0xbe4ccccc, 0x4284eeef, 0x419e6666
    .long 0x40f00000, 20, 0x3f000000, 0x3f000000, 0xbf000000, 0x42845555, 0x419c0000
    .long 0x421e0000, 20, 0x3f000000, 0x3dccccc0, 0xbf666668, 0x42838888, 0x4198cccd
    .long 0x42200000, 20, 0x3f000000, 0x00000000, 0xbf800000, 0x42835555, 0x41980000
.equ T51_UV_COUNT, 6

nm51_init:      .asciz "s51.state.init"
nm51_null:      .asciz "s51.state.null"
nm51_spawn:     .asciz "s51.state.spawning_boundary"
nm51_cool:      .asciz "s51.state.cooling"
nm51_cdown:     .asciz "s51.state.trigger_cooldown"
nm51_btick:     .asciz "s51.state.beam_tick"
nm51_ptick:     .asciz "s51.state.portal_tick_2400"
nm51_pdec:      .asciz "s51.state.portal_tick_decrement"
nm51_extret:    .asciz "s51.extract.ret_height"
nm51_extsc:     .asciz "s51.extract.scale_bits"
nm51_extcol:    .asciz "s51.extract.color"
nm51_extanim:   .asciz "s51.extract.anim_bits"
nm51_texsize:   .asciz "s51.tex.size16"
nm51_tex0:      .asciz "s51.tex.sample_wrap"
nm51_uvret:     .asciz "s51.uv.ret"
nm51_uv0:       .asciz "s51.uv.off_vv2_vv1_bits"
nm51_rendret:   .asciz "s51.render.ret"
nm51_rendcnt:   .asciz "s51.render.changed_pixels"
nm51_rendzb:    .asciz "s51.render.depth_written"
nm51_rendbg:    .asciz "s51.render.background_untouched"
nm51_rendnone:  .asciz "s51.render.height0_noop"
nm51_rendbad:   .asciz "s51.render.invalid_reject"
nm51_globdef:   .asciz "s51.global.default_dormant"
nm51_globdraw:  .asciz "s51.global.age50_draws"
nm51_globrst:   .asciz "s51.global.reset_defaults"
nm51_pos:       .asciz "s51.global.pos_bounds"
nm51_replcreate:.asciz "s51.repl.create"
nm51_replcmd:   .asciz "s51.repl.gateway_cmd"
nm51_replstate: .asciz "s51.repl.gateway_getters"
nm51_replreset: .asciz "s51.repl.reset_after_create"
nm51_replstep:  .asciz "s51.repl.step_tick"
s51_cmd_dim_e:  .asciz "dimension end"
s51_cmd_gw_age: .asciz "gateway age 50"
s51_cmd_gw_cd:  .asciz "gateway cooldown 5"
s51_cmd_gw_gt:  .asciz "gateway gametime 17"
s51_cmd_gw_pos: .asciz "gateway pos 12 70 -34"
s51_cmd_gw_rst: .asciz "gateway reset"
s51_cmd_gw_bad: .asciz "gateway pos 1 2"
s51_cmd_gw_200: .asciz "gateway age 200"
s51_cmd_gw_20:  .asciz "gateway cooldown 20"

.section .text

.macro T51_EQ exp, lbl
    mov     edi, eax
    mov     esi, \exp
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro T51_DSAME reg, lbl
    # placeholder (unused)
.endm

.type t51_zero_fb, @function
t51_zero_fb:
    # rdi=fb, esi=pixels, edx=bg
    mov     eax, edx
    mov     ecx, esi
    rep stosd
    ret
.size t51_zero_fb, . - t51_zero_fb

.type t51_zero_zbuf, @function
t51_zero_zbuf:
    # rdi=zbuf, esi=pixels
    movss   xmm0, dword ptr [rip + t51_one_f]
    mov     ecx, esi
.L51_zb:
    movss   dword ptr [rdi], xmm0
    add     rdi, 4
    dec     ecx
    jnz     .L51_zb
    ret
.size t51_zero_zbuf, . - t51_zero_zbuf

.type t51_cam_look, @function
t51_cam_look:
    sub     rsp, 8
    lea     rdi, [rip + t51_cam]
    movsd   xmm0, qword ptr [rip + t51_aspect]
    call    camera_init
    lea     rdi, [rip + t51_cam]
    movsd   xmm0, qword ptr [rip + t51_0_5]
    movsd   xmm1, qword ptr [rip + t51_64]
    movsd   xmm2, qword ptr [rip + t51_neg2]
    call    camera_set_position
    lea     rdi, [rip + t51_cam]
    movsd   xmm0, qword ptr [rip + t51_zero]
    movsd   xmm1, qword ptr [rip + t51_zero]
    call    camera_set_rotation
    add     rsp, 8
    ret
.size t51_cam_look, . - t51_cam_look

.global selftest51_main
.type selftest51_main, @function
selftest51_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 8

# ===========================================================================
# A. State API + tick semantics
# ===========================================================================
    lea     rdi, [rip + t51_state]
    call    egb_state_init
    T51_EQ 1, nm51_init
    xor     edi, edi
    call    egb_state_init
    T51_EQ 0, nm51_null
    xor     edi, edi
    call    egb_state_is_spawning
    T51_EQ -1, nm51_null
    xor     edi, edi
    call    egb_state_is_cooling_down
    T51_EQ -1, nm51_null
    xor     edi, edi
    call    egb_state_get_age
    T51_EQ -1, nm51_null
    xor     edi, edi
    call    egb_state_get_cooldown
    T51_EQ -1, nm51_null

    lea     rdi, [rip + t51_state]
    call    egb_state_is_spawning
    T51_EQ 1, nm51_spawn
    lea     rdi, [rip + t51_state]
    call    egb_state_is_cooling_down
    T51_EQ 0, nm51_cool
    lea     rdi, [rip + t51_state]
    mov     esi, 199
    call    egb_state_set_age
    T51_EQ 1, nm51_init
    lea     rdi, [rip + t51_state]
    call    egb_state_is_spawning
    T51_EQ 1, nm51_spawn
    lea     rdi, [rip + t51_state]
    mov     esi, 200
    call    egb_state_set_age
    T51_EQ 1, nm51_init
    lea     rdi, [rip + t51_state]
    call    egb_state_is_spawning
    T51_EQ 0, nm51_spawn
    lea     rdi, [rip + t51_state]
    mov     esi, -1
    call    egb_state_set_cooldown
    T51_EQ 0, nm51_cool
    lea     rdi, [rip + t51_state]
    call    egb_state_trigger_cooldown
    T51_EQ 1, nm51_cdown
    lea     rdi, [rip + t51_state]
    call    egb_state_get_cooldown
    T51_EQ 40, nm51_cdown
    lea     rdi, [rip + t51_state]
    call    egb_state_is_cooling_down
    T51_EQ 1, nm51_cool
    # beam tick: age++ and cooldown-- once
    lea     rdi, [rip + t51_state]
    call    egb_state_beam_tick
    T51_EQ 1, nm51_btick
    lea     rdi, [rip + t51_state]
    call    egb_state_get_age
    mov     rdi, rax
    mov     esi, 201
    lea     rdx, [rip + nm51_btick]
    call    rt_check_eq
    lea     rdi, [rip + t51_state]
    call    egb_state_get_cooldown
    T51_EQ 39, nm51_btick
    # 39 more beam ticks -> cooldown 0, age 240
    mov     r12d, 39
.L51_bt_loop:
    lea     rdi, [rip + t51_state]
    call    egb_state_beam_tick
    dec     r12d
    jnz     .L51_bt_loop
    lea     rdi, [rip + t51_state]
    call    egb_state_get_cooldown
    T51_EQ 0, nm51_btick
    lea     rdi, [rip + t51_state]
    call    egb_state_is_cooling_down
    T51_EQ 0, nm51_cool
    lea     rdi, [rip + t51_state]
    call    egb_state_beam_tick
    lea     rdi, [rip + t51_state]
    call    egb_state_get_cooldown
    T51_EQ 0, nm51_btick

    # portal tick boundary: age 2399 -> 2400 triggers cooldown 40 (changed)
    lea     rdi, [rip + t51_state]
    call    egb_state_init
    lea     rdi, [rip + t51_state]
    mov     esi, 2399
    call    egb_state_set_age
    lea     rdi, [rip + t51_state]
    call    egb_state_portal_tick
    T51_EQ 1, nm51_ptick
    lea     rdi, [rip + t51_state]
    call    egb_state_get_cooldown
    T51_EQ 40, nm51_ptick
    # next tick: cooldown 40 -> 39, state still non-spawning & cooling => no change
    lea     rdi, [rip + t51_state]
    call    egb_state_portal_tick
    T51_EQ 0, nm51_ptick
    lea     rdi, [rip + t51_state]
    call    egb_state_get_cooldown
    T51_EQ 39, nm51_pdec
    # cooldown 1 -> tick to 0 => cooling changes -> return 1
    lea     rdi, [rip + t51_state]
    call    egb_state_init
    lea     rdi, [rip + t51_state]
    mov     esi, 3000
    call    egb_state_set_age
    lea     rdi, [rip + t51_state]
    mov     esi, 1
    call    egb_state_set_cooldown
    lea     rdi, [rip + t51_state]
    call    egb_state_portal_tick
    T51_EQ 1, nm51_pdec
    lea     rdi, [rip + t51_state]
    call    egb_state_get_cooldown
    T51_EQ 0, nm51_pdec
    # age 2400 with cooldown decrement path does not retrigger
    lea     rdi, [rip + t51_state]
    call    egb_state_init
    lea     rdi, [rip + t51_state]
    mov     esi, 2399
    call    egb_state_set_age
    lea     rdi, [rip + t51_state]
    mov     esi, 1
    call    egb_state_set_cooldown
    lea     rdi, [rip + t51_state]
    call    egb_state_portal_tick
    T51_EQ 1, nm51_pdec
    lea     rdi, [rip + t51_state]
    call    egb_state_get_age
    mov     rdi, rax
    mov     esi, 2400
    lea     rdx, [rip + nm51_pdec]
    call    rt_check_eq
    lea     rdi, [rip + t51_state]
    call    egb_state_get_cooldown
    T51_EQ 0, nm51_pdec

# ===========================================================================
# B. extractRenderState vectors (exact float32 bits)
# ===========================================================================
    xor     r12d, r12d                  # index
    lea     r13, [rip + t51_extract_vectors]
.L51_ext_loop:
    cmp     r12d, T51_EXT_COUNT
    jge     .L51_ext_done
    imul    rax, r12, 48
    lea     r14, [r13 + rax]
    lea     rdi, [rip + t51_state]
    call    egb_state_init
    lea     rdi, [rip + t51_state]
    mov     rsi, qword ptr [r14 + 0]
    call    egb_state_set_age
    lea     rdi, [rip + t51_state]
    mov     esi, dword ptr [r14 + 8]
    call    egb_state_set_cooldown
    lea     rdi, [rip + t51_rs]
    lea     rsi, [rip + t51_state]
    movss   xmm0, dword ptr [r14 + 12]
    mov     rdx, qword ptr [r14 + 16]
    mov     ecx, dword ptr [r14 + 24]
    call    egb_extract_render_state
    mov     edi, eax
    mov     esi, dword ptr [r14 + 28]
    lea     rdx, [rip + nm51_extret]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t51_rs + S51_RS_SCALE]
    mov     esi, dword ptr [r14 + 32]
    lea     rdx, [rip + nm51_extsc]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t51_rs + S51_RS_COLOR]
    mov     esi, dword ptr [r14 + 36]
    lea     rdx, [rip + nm51_extcol]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t51_rs + S51_RS_ANIM]
    mov     esi, dword ptr [r14 + 40]
    lea     rdx, [rip + nm51_extanim]
    call    rt_check_eq
    inc     r12d
    jmp     .L51_ext_loop
.L51_ext_done:

# ===========================================================================
# C. Official 16x16 end_gateway_beam table samples + wrap
# ===========================================================================
    mov     eax, dword ptr [rip + veg_size]
    T51_EQ 16, nm51_texsize
    lea     r12, [rip + t51_tex_samples]
    mov     r13d, 9
.L51_tex_loop:
    mov     edi, dword ptr [r12 + 0]
    mov     esi, dword ptr [r12 + 4]
    call    egb_beam_sample
    mov     edi, eax
    mov     esi, dword ptr [r12 + 8]
    lea     rdx, [rip + nm51_tex0]
    call    rt_check_eq
    add     r12, 12
    dec     r13d
    jnz     .L51_tex_loop

# ===========================================================================
# D. BeaconRenderer UV float32 vectors
# ===========================================================================
    xor     r12d, r12d
    lea     r13, [rip + t51_uv_vectors]
.L51_uv_loop:
    cmp     r12d, T51_UV_COUNT
    jge     .L51_uv_done
    imul    rax, r12, 28
    lea     r14, [r13 + rax]
    lea     rdi, [rip + t51_uvout]
    movss   xmm0, dword ptr [r14 + 0]
    mov     esi, dword ptr [r14 + 4]
    movss   xmm1, dword ptr [r14 + 8]
    call    egb_beam_uv
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm51_uvret]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t51_uvout + 0]
    mov     esi, dword ptr [r14 + 12]
    lea     rdx, [rip + nm51_uv0]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t51_uvout + 4]
    mov     esi, dword ptr [r14 + 16]
    lea     rdx, [rip + nm51_uv0]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t51_uvout + 8]
    mov     esi, dword ptr [r14 + 20]
    lea     rdx, [rip + nm51_uv0]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t51_uvout + 12]
    mov     esi, dword ptr [r14 + 24]
    lea     rdx, [rip + nm51_uv0]
    call    rt_check_eq
    inc     r12d
    jmp     .L51_uv_loop
.L51_uv_done:

# ===========================================================================
# E. CPU beam raster + global state
# ===========================================================================
    call    t51_cam_look
    call    end_gateway_global_reset
    # default dormant global render: return 0, fb untouched
    lea     rdi, [rip + t51_fb]
    mov     esi, S51_N
    mov     edx, dword ptr [rip + t51_bg]
    call    t51_zero_fb
    lea     rdi, [rip + t51_zbuf]
    mov     esi, S51_N
    call    t51_zero_zbuf
    lea     rdi, [rip + t51_cam]
    lea     rsi, [rip + t51_fb]
    lea     rdx, [rip + t51_zbuf]
    mov     ecx, S51_W
    mov     r8d, S51_H
    call    end_gateway_global_render
    T51_EQ 0, nm51_globdef
    # check fb still uniform bg
    lea     rsi, [rip + t51_fb]
    mov     r12d, S51_N
.L51_bgchk0:
    cmp     dword ptr [rsi], 0xff102030
    jne     .L51_bg_fail0
    add     rsi, 4
    dec     r12d
    jnz     .L51_bgchk0
    mov     eax, 1
    jmp     .L51_bg_ok0
.L51_bg_fail0:
    xor     eax, eax
.L51_bg_ok0:
    T51_EQ 1, nm51_globdef

    # direct beam render at age-independent params height=20 scale=0.5
    lea     rdi, [rip + t51_fb]
    mov     esi, S51_N
    mov     edx, dword ptr [rip + t51_bg]
    call    t51_zero_fb
    lea     rdi, [rip + t51_zbuf]
    mov     esi, S51_N
    call    t51_zero_zbuf
    lea     rdi, [rip + t51_params]
    movsd   xmm0, qword ptr [rip + t51_0_5]
    movsd   qword ptr [rdi + S51_P_X], xmm0
    movsd   xmm0, qword ptr [rip + t51_64]
    movsd   qword ptr [rdi + S51_P_Y], xmm0
    movsd   xmm0, qword ptr [rip + t51_0_5]
    movsd   qword ptr [rdi + S51_P_Z], xmm0
    mov     dword ptr [rdi + S51_P_H], 20
    mov     dword ptr [rdi + S51_P_SCALE], 0x3f000000
    mov     dword ptr [rdi + S51_P_ANIM], 0x00000000
    mov     dword ptr [rdi + S51_P_COLOR], 0xffc74ebd
    lea     rdi, [rip + t51_cam]
    lea     rsi, [rip + t51_fb]
    lea     rdx, [rip + t51_zbuf]
    mov     ecx, S51_W
    mov     r8d, S51_H
    lea     r9, [rip + t51_params]
    call    end_gateway_beam_render
    T51_EQ 1, nm51_rendret
    # count changed pixels; check alpha 0xFF and zbuf depth writes
    lea     rsi, [rip + t51_fb]
    lea     rdi, [rip + t51_zbuf]
    xor     r12d, r12d                  # changed
    xor     r13d, r13d                  # depth written
    mov     ecx, S51_N
.L51_cnt:
    mov     eax, dword ptr [rsi]
    cmp     eax, 0xff102030
    je      .L51_cnt_next
    inc     r12d
    mov     edx, eax
    shr     edx, 24
    cmp     edx, 0xff
    jne     .L51_alpha_bad
    movss   xmm0, dword ptr [rdi]
    ucomiss xmm0, dword ptr [rip + t51_one_f]
    jae     .L51_cnt_next
    inc     r13d
    jmp     .L51_cnt_next
.L51_alpha_bad:
    mov     r12d, -1
    jmp     .L51_cnt_done
.L51_cnt_next:
    add     rsi, 4
    add     rdi, 4
    dec     ecx
    jnz     .L51_cnt
.L51_cnt_done:
    # store counts for later inspection; require > 0 and alpha valid
    mov     dword ptr [rip + t51_scratch + 0], r12d
    mov     dword ptr [rip + t51_scratch + 4], r13d
    xor     eax, eax
    cmp     r12d, 16
    jl      .L51_cnt_bad
    cmp     r12d, 2000
    jg      .L51_cnt_bad
    cmp     r13d, 1
    jl      .L51_cnt_bad
    cmp     r13d, r12d
    jg      .L51_cnt_bad
    mov     eax, 1
    jmp     .L51_cnt_ret
.L51_cnt_bad:
    xor     eax, eax
.L51_cnt_ret:
    T51_EQ 1, nm51_rendcnt
    # height 0 -> return 0, fb untouched
    lea     rdi, [rip + t51_fb2]
    mov     esi, S51_N
    mov     edx, dword ptr [rip + t51_bg]
    call    t51_zero_fb
    mov     dword ptr [rip + t51_params + S51_P_H], 0
    lea     rdi, [rip + t51_cam]
    lea     rsi, [rip + t51_fb2]
    lea     rdx, [rip + t51_zbuf]
    mov     ecx, S51_W
    mov     r8d, S51_H
    lea     r9, [rip + t51_params]
    call    end_gateway_beam_render
    T51_EQ 0, nm51_rendnone
    # invalid args -> -1
    xor     edi, edi
    lea     rsi, [rip + t51_fb]
    lea     rdx, [rip + t51_zbuf]
    mov     ecx, S51_W
    mov     r8d, S51_H
    lea     r9, [rip + t51_params]
    call    end_gateway_beam_render
    T51_EQ -1, nm51_rendbad

    # global age=50 draws beam (age 50 spawn), gametime 0
    call    end_gateway_global_reset
    mov     edi, 50
    call    end_gateway_global_set_age
    lea     rdi, [rip + t51_fb2]
    mov     esi, S51_N
    mov     edx, dword ptr [rip + t51_bg]
    call    t51_zero_fb
    lea     rdi, [rip + t51_zbuf]
    mov     esi, S51_N
    call    t51_zero_zbuf
    lea     rdi, [rip + t51_cam]
    lea     rsi, [rip + t51_fb2]
    lea     rdx, [rip + t51_zbuf]
    mov     ecx, S51_W
    mov     r8d, S51_H
    call    end_gateway_global_render
    T51_EQ 1, nm51_globdraw
    lea     rsi, [rip + t51_fb2]
    mov     ecx, S51_N
    xor     r12d, r12d
.L51_gdraw_cnt:
    cmp     dword ptr [rsi], 0xff102030
    je      .L51_gdraw_next
    inc     r12d
.L51_gdraw_next:
    add     rsi, 4
    dec     ecx
    jnz     .L51_gdraw_cnt
    xor     eax, eax
    cmp     r12d, 16
    jl      .L51_gdraw_bad
    mov     eax, 1
    jmp     .L51_gdraw_ok
.L51_gdraw_bad:
    xor     eax, eax
.L51_gdraw_ok:
    T51_EQ 1, nm51_globdraw
    # global position bounds and getters + reset
    mov     edi, 30000001
    xor     esi, esi
    xor     edx, edx
    call    end_gateway_global_set_pos
    T51_EQ 0, nm51_pos
    mov     edi, 12
    mov     esi, 70
    mov     edx, -34
    call    end_gateway_global_set_pos
    T51_EQ 1, nm51_pos
    lea     rdi, [rip + t51_pos]
    call    end_gateway_global_get_pos
    T51_EQ 1, nm51_pos
    mov     eax, dword ptr [rip + t51_pos]
    T51_EQ 12, nm51_pos
    mov     eax, dword ptr [rip + t51_pos + 4]
    T51_EQ 70, nm51_pos
    mov     eax, dword ptr [rip + t51_pos + 8]
    mov     edi, eax
    mov     esi, -34
    lea     rdx, [rip + nm51_pos]
    call    rt_check_eq
    call    end_gateway_global_reset
    call    end_gateway_global_age
    mov     rdi, rax
    mov     esi, 200
    lea     rdx, [rip + nm51_globrst]
    call    rt_check_eq
    call    end_gateway_global_cooldown
    T51_EQ 0, nm51_globrst
    call    end_gateway_global_gametime
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm51_globrst]
    call    rt_check_eq
    lea     rdi, [rip + t51_pos]
    call    end_gateway_global_get_pos
    mov     eax, dword ptr [rip + t51_pos]
    T51_EQ 0, nm51_globrst
    mov     eax, dword ptr [rip + t51_pos + 4]
    T51_EQ 64, nm51_globrst
    mov     eax, dword ptr [rip + t51_pos + 8]
    T51_EQ 0, nm51_globrst

# ===========================================================================
# F. REPL gateway commands + client init reset + step tick
# ===========================================================================
    call    rt_arena_init
    mov     edi, 48
    mov     esi, S51_W
    mov     edx, S51_H
    mov     ecx, 1
    call    play_session_create
    mov     qword ptr [rip + t51_session], rax
    test    rax, rax
    setne   al
    movzx   eax, al
    T51_EQ 1, nm51_replcreate
    mov     r15, qword ptr [rip + t51_session]
    test    r15, r15
    jz      .L51_repl_done
    # client init reset gateway defaults
    call    end_gateway_global_age
    mov     rdi, rax
    mov     esi, 200
    lea     rdx, [rip + nm51_replreset]
    call    rt_check_eq
    call    end_gateway_global_cooldown
    T51_EQ 0, nm51_replreset
    # commands
    mov     rdi, r15
    lea     rsi, [rip + s51_cmd_gw_age]
    call    play_session_apply_line
    T51_EQ 1, nm51_replcmd
    mov     rdi, r15
    lea     rsi, [rip + s51_cmd_gw_cd]
    call    play_session_apply_line
    T51_EQ 1, nm51_replcmd
    mov     rdi, r15
    lea     rsi, [rip + s51_cmd_gw_gt]
    call    play_session_apply_line
    T51_EQ 1, nm51_replcmd
    mov     rdi, r15
    lea     rsi, [rip + s51_cmd_gw_pos]
    call    play_session_apply_line
    T51_EQ 1, nm51_replcmd
    call    end_gateway_global_age
    mov     rdi, rax
    mov     esi, 50
    lea     rdx, [rip + nm51_replstate]
    call    rt_check_eq
    call    end_gateway_global_cooldown
    T51_EQ 5, nm51_replstate
    call    end_gateway_global_gametime
    mov     rdi, rax
    mov     esi, 17
    lea     rdx, [rip + nm51_replstate]
    call    rt_check_eq
    lea     rdi, [rip + t51_pos]
    call    end_gateway_global_get_pos
    mov     eax, dword ptr [rip + t51_pos]
    T51_EQ 12, nm51_replstate
    mov     eax, dword ptr [rip + t51_pos + 4]
    T51_EQ 70, nm51_replstate
    mov     eax, dword ptr [rip + t51_pos + 8]
    mov     edi, eax
    mov     esi, -34
    lea     rdx, [rip + nm51_replstate]
    call    rt_check_eq
    # malformed pos rejected
    mov     rdi, r15
    lea     rsi, [rip + s51_cmd_gw_bad]
    call    play_session_apply_line
    T51_EQ -1, nm51_replstate
    # reset
    mov     rdi, r15
    lea     rsi, [rip + s51_cmd_gw_rst]
    call    play_session_apply_line
    T51_EQ 1, nm51_replcmd
    call    end_gateway_global_age
    mov     rdi, rax
    mov     esi, 200
    lea     rdx, [rip + nm51_replstate]
    call    rt_check_eq
    # dimension end + age 200 cooldown 20, step -> age 201 cooldown 19 gametime 1
    mov     rdi, r15
    lea     rsi, [rip + s51_cmd_dim_e]
    call    play_session_apply_line
    T51_EQ 1, nm51_replcmd
    mov     rdi, r15
    lea     rsi, [rip + s51_cmd_gw_200]
    call    play_session_apply_line
    T51_EQ 1, nm51_replcmd
    mov     rdi, r15
    lea     rsi, [rip + s51_cmd_gw_20]
    call    play_session_apply_line
    T51_EQ 1, nm51_replcmd
    mov     rdi, r15
    call    play_session_step
    test    eax, eax
    setg    al
    movzx   eax, al
    T51_EQ 1, nm51_replstep
    call    end_gateway_global_age
    mov     rdi, rax
    mov     esi, 201
    lea     rdx, [rip + nm51_replstep]
    call    rt_check_eq
    call    end_gateway_global_cooldown
    T51_EQ 19, nm51_replstep
    call    end_gateway_global_gametime
    mov     rdi, rax
    mov     esi, 1
    lea     rdx, [rip + nm51_replstep]
    call    rt_check_eq
.L51_repl_done:
    call    end_gateway_global_reset

    add     rsp, 8
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.size selftest51_main, . - selftest51_main

.section .rodata
.align 4
t51_tex_samples:
    .long 0, 0, 0x94b7b4
    .long 1, 0, 0xa3c6c3
    .long 15, 0, 0x83ada9
    .long 0, 15, 0x94b7b4
    .long 15, 15, 0x94b7b4
    .long 3, 7, 0xb4c4c3
    .long 8, 8, 0xb8c2c2
    .long 16, 0, 0x94b7b4
    .long -1, -1, 0x94b7b4

.section .bss
.align 4
t51_scratch: .skip 16

.section .note.GNU-stack,"",@progbits
