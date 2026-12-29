.intel_syntax noprefix

# ---------------------------------------------------------------------------
# selftest50.asm — Slice 50: official EndFlashState + End flash overlay.
# Coverage:
#   A. EndFlashState tick vectors exact against Java 26.3 reference
#      (EndFlashRef.java): clock 0..5999, seed/offset/duration/xAngle/yAngle/
#      intensity/oldIntensity float bit patterns; flashStarted transitions;
#      partial-tick float lerp; getters and null rejections.
#   B. Official 64x64 end_flash.png palette/index bank: nearest samples,
#      vef_size, out-of-range rejects.
#   C. end_flash_render geometry for controlled angles (-90,180): exact
#      screen projection, UV sampling, intensity^2 OVERLAY blend, additive
#      clamp, look-away reject, threshold reject, official clock-886 angle,
#      render_state == direct render byte-for-byte.
#   D. sky_env_lightmap_rgb_dim_ef End skyFactor boost (+0.5 -> 0xbc96d0;
#      dim 1 rejects boost; dim 0 legacy; old wrapper unchanged).
#   E. Global state: reset/set_clock/tick_next; sky_render_frame_dim dim 2
#      = end_sky_render + end_flash_render_state(886) byte-for-byte; no
#      flash leaves Slice-49 End sky unchanged.
#   F. REPL `endflash clock N` / `endflash reset` on play_session; client
#      init resets state; play_session_step advances THE_END clock once.
# ---------------------------------------------------------------------------

.equ S50_W, 64
.equ S50_H, 48
.equ S50_N, S50_W * S50_H
.equ S50_BYTES, S50_N * 4

.equ S50_SEED, 0
.equ S50_OFFSET, 8
.equ S50_DURATION, 12
.equ S50_INTENSITY, 16
.equ S50_OLD_INTENSITY, 20
.equ S50_X_ANGLE, 24
.equ S50_Y_ANGLE, 28

.section .bss
.align 16
t50_state:    .skip 32
t50_state2:   .skip 32
t50_cam:      .skip 544
t50_out3:     .skip 24
t50_client:   .skip 768
t50_session:  .skip 8
.align 16
t50_fb0:      .skip S50_BYTES
t50_fb1:      .skip S50_BYTES
t50_fb2:      .skip S50_BYTES
t50_fb3:      .skip S50_BYTES

.section .rodata
.align 16
t50_abs_mask: .quad 0x7fffffffffffffff, 0x7fffffffffffffff
.align 8
t50_zero:     .double 0.0
t50_one:      .double 1.0
t50_half:     .double 0.5
t50_quarter:  .double 0.25
t50_eps:      .double 1e-9
t50_1e5:      .double 0.00001
t50_tan35:    .double 0.7002075382097097
t50_aspect:   .double 1.3333333333333333
t50_40:       .double 40.0
t50_m90:      .double -90.0
t50_180:      .double 180.0
t50_p90:      .double 90.0
t50_x886:     .double -31.479215621948242
t50_y886:     .double -105.22267150878906
t50_i886:     .double 0.999679684638977
t50_p0:       .double 0.999374270439148
t50_p1:       .double 0.999679684638977
t50_ph:       .double 0.9995269775390625

.align 8
# clock, seed, offset, duration, xbits, ybits, intbits, oldbits
t50_vectors:
    .quad 0,    0, 0,   0,   0x00000000, 0x00000000, 0x00000000, 0x00000000
    .quad 1,    0, 0,   0,   0x00000000, 0x00000000, 0x00000000, 0x00000000
    .quad 599,  0, 0,   0,   0x00000000, 0x00000000, 0x00000000, 0x00000000
    .quad 600,  1, 133, 311, 0xc1fbd56f, 0xc2d27202, 0x00000000, 0x00000000
    .quad 601,  1, 133, 311, 0xc1fbd56f, 0xc2d27202, 0x00000000, 0x00000000
    .quad 732,  1, 133, 311, 0xc1fbd56f, 0xc2d27202, 0x00000000, 0x00000000
    .quad 733,  1, 133, 311, 0xc1fbd56f, 0xc2d27202, 0x00000000, 0x00000000
    .quad 734,  1, 133, 311, 0xc1fbd56f, 0xc2d27202, 0x3c24ee4b, 0x00000000
    .quad 735,  1, 133, 311, 0xc1fbd56f, 0xc2d27202, 0x3ca4ec27, 0x3c24ee4b
    .quad 886,  1, 133, 311, 0xc1fbd56f, 0xc2d27202, 0x3f7feb02, 0x3f7fd6fe
    .quad 889,  1, 133, 311, 0xc1fbd56f, 0xc2d27202, 0x3f7fff30, 0x3f7fff27
    .quad 1043, 1, 133, 311, 0xc1fbd56f, 0xc2d27202, 0x3c268065, 0x3ca5b52c
    .quad 1044, 1, 133, 311, 0xc1fbd56f, 0xc2d27202, 0x250d3132, 0x3c268065
    .quad 1045, 1, 133, 311, 0xc1fbd56f, 0xc2d27202, 0x00000000, 0x250d3132
    .quad 1199, 1, 133, 311, 0xc1fbd56f, 0xc2d27202, 0x00000000, 0x00000000
    .quad 1200, 2, 138, 296, 0xc26ed618, 0xbf926b00, 0x00000000, 0x00000000
    .quad 1486, 2, 138, 296, 0xc26ed618, 0xbf926b00, 0x3f800000, 0x3f7ffc4a
    .quad 1800, 3, 86,  289, 0xc0687a30, 0xc31bd63a, 0x00000000, 0x00000000
    .quad 2030, 3, 86,  289, 0xc0687a30, 0xc31bd63a, 0x3f7fff05, 0x3f7ff731
    .quad 2400, 4, 178, 204, 0xc04ff560, 0x4316b2d4, 0x00000000, 0x00000000
    .quad 3000, 5, 76,  198, 0xc18961c2, 0xc07fa3c0, 0x00000000, 0x00000000
    .quad 3600, 6, 81,  182, 0xc2359c42, 0x42c82b38, 0x00000000, 0x00000000
    .quad 4200, 7, 29,  334, 0xc26d4dcc, 0xc25a6f1e, 0x00000000, 0x00000000
    .quad 4800, 8, 121, 372, 0xc26bc580, 0xc2d82574, 0x00000000, 0x00000000
    .quad 5400, 9, 19,  242, 0xc03770a0, 0x42c277c4, 0x00000000, 0x00000000
    .quad 5999, 9, 19,  242, 0xc03770a0, 0x42c277c4, 0x00000000, 0x00000000
.equ T50_VEC_COUNT, 26

nm50_init:      .asciz "s50.state.init"
nm50_null:      .asciz "s50.state.null"
nm50_seed:      .asciz "s50.state.seed"
nm50_offset:    .asciz "s50.state.offset"
nm50_duration:  .asciz "s50.state.duration"
nm50_xbits:     .asciz "s50.state.xbits"
nm50_ybits:     .asciz "s50.state.ybits"
nm50_ibits:     .asciz "s50.state.intbits"
nm50_obits:     .asciz "s50.state.oldbits"
nm50_started:   .asciz "s50.state.started"
nm50_lerp:      .asciz "s50.state.partial_lerp"
nm50_xget:      .asciz "s50.state.x_angle"
nm50_yget:      .asciz "s50.state.y_angle"
nm50_oldget:    .asciz "s50.state.old_intensity"
nm50_samp:      .asciz "s50.tex.samples"
nm50_sampbad:   .asciz "s50.tex.out_of_range"
nm50_size:      .asciz "s50.tex.size"
nm50_render_ret:.asciz "s50.render.ret"
nm50_render_ctr:.asciz "s50.render.center_exact"
nm50_render_uv: .asciz "s50.render.uv_projection"
nm50_render_out:.asciz "s50.render.outside_zero"
nm50_render_half:.asciz "s50.render.intensity_squared"
nm50_render_add:.asciz "s50.render.additive"
nm50_render_clamp:.asciz "s50.render.clamp"
nm50_render_bad:.asciz "s50.render.reject"
nm50_render_886:.asciz "s50.render.clock886_center"
nm50_render_cmp:.asciz "s50.render.state_matches_direct"
nm50_render_cnt:.asciz "s50.render.nonzero_pixels"
nm50_lm:        .asciz "s50.lightmap.end_boost"
nm50_lm_old:    .asciz "s50.lightmap.old_wrapper"
nm50_lm_dim1:   .asciz "s50.lightmap.dim1_no_boost"
nm50_lm_dim0:   .asciz "s50.lightmap.dim0_legacy"
nm50_glob_rst:  .asciz "s50.global.reset"
nm50_glob_set:  .asciz "s50.global.set_clock"
nm50_glob_inc:  .asciz "s50.global.tick_next"
nm50_sky_cmp:   .asciz "s50.sky.end_sky_plus_flash"
nm50_sky_nf:    .asciz "s50.sky.no_flash_unchanged"
nm50_diff:      .asciz "s50.diff"
nm50_repl_create:.asciz "s50.repl.create"
nm50_repl_cmd:  .asciz "s50.repl.endflash_cmd"
nm50_repl_step: .asciz "s50.repl.step_clock"
nm50_repl_reset:.asciz "s50.repl.reset"
s50_cmd_dim_e:  .asciz "dimension end"
s50_cmd_ef_600: .asciz "endflash clock 600"
s50_cmd_ef_886: .asciz "endflash clock 886"
s50_cmd_ef_rst: .asciz "endflash reset"

.section .text

.macro T50_EQ exp, lbl
    mov     edi, eax
    mov     esi, \exp
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro T50_DBL clbl, lbl
    movsd   xmm1, qword ptr [rip + \clbl]
    lea     rdi, [rip + \lbl]
    call    t50_eq_dbl
.endm

.type t50_eq_dbl, @function
t50_eq_dbl:
    mov     rcx, rdi
    subsd   xmm0, xmm1
    andpd   xmm0, xmmword ptr [rip + t50_abs_mask]
    xorpd   xmm1, xmm1
    mov     eax, 1
    ucomisd xmm0, xmm1
    jp      .L50_eqd_bad
    jb      .L50_eqd_ok
    ucomisd xmm0, qword ptr [rip + t50_eps]
    jbe     .L50_eqd_ok
.L50_eqd_bad:
    xor     eax, eax
.L50_eqd_ok:
    mov     edi, eax
    mov     esi, 1
    mov     rdx, rcx
    jmp     rt_check_eq
.size t50_eq_dbl, . - t50_eq_dbl

.type t50_zero_buf, @function
t50_zero_buf:
    xor     eax, eax
    mov     ecx, S50_BYTES / 8
.L50_zb:
    mov     qword ptr [rdi], rax
    add     rdi, 8
    dec     ecx
    jnz     .L50_zb
    ret
.size t50_zero_buf, . - t50_zero_buf

.type t50_diff_bytes, @function
t50_diff_bytes:
    xor     eax, eax
    xor     ecx, ecx
.L50_db:
    cmp     ecx, edx
    jge     .L50_db_done
    mov     r8b, byte ptr [rdi + rcx]
    cmp     r8b, byte ptr [rsi + rcx]
    je      .L50_db_next
    inc     eax
.L50_db_next:
    inc     ecx
    jmp     .L50_db
.L50_db_done:
    ret
.size t50_diff_bytes, . - t50_diff_bytes

.type t50_count_nonzero, @function
t50_count_nonzero:
    xor     eax, eax
    xor     ecx, ecx
.L50_cn:
    cmp     ecx, S50_N
    jge     .L50_cn_done
    cmp     dword ptr [rdi + rcx*4], 0
    je      .L50_cn_next
    inc     eax
.L50_cn_next:
    inc     ecx
    jmp     .L50_cn
.L50_cn_done:
    ret
.size t50_count_nonzero, . - t50_count_nonzero

# t50_cam_look(pitch double in xmm0): 64x48, position (0,40,0), yaw=0
.type t50_cam_look, @function
t50_cam_look:
    sub     rsp, 24
    movsd   qword ptr [rsp], xmm0
    lea     rdi, [rip + t50_cam]
    movsd   xmm0, qword ptr [rip + t50_aspect]
    call    camera_init
    lea     rdi, [rip + t50_cam]
    movsd   xmm0, qword ptr [rip + t50_zero]
    movsd   xmm1, qword ptr [rip + t50_40]
    movsd   xmm2, qword ptr [rip + t50_zero]
    call    camera_set_position
    lea     rdi, [rip + t50_cam]
    movsd   xmm0, qword ptr [rip + t50_zero]
    movsd   xmm1, qword ptr [rsp]
    call    camera_set_rotation
    # camera_set_rotation clamps pitch to +/-89; sky tests need exact vertical
    lea     rdi, [rip + t50_cam]
    movsd   xmm0, qword ptr [rsp]
    movsd   qword ptr [rdi + 32], xmm0
    call    camera_update
    add     rsp, 24
    ret
.size t50_cam_look, . - t50_cam_look

# t50_advance_range(rdi=state, esi=fromClock, edx=toClock) -> eax started on toClock
.type t50_advance_range, @function
t50_advance_range:
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, esi
    xor     eax, eax
.L50_adv:
    cmp     r14d, r13d
    jg      .L50_adv_done
    mov     rdi, rbx
    mov     esi, r14d
    call    end_flash_state_tick
    inc     r14d
    jmp     .L50_adv
.L50_adv_done:
    add     rsp, 8
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.size t50_advance_range, . - t50_advance_range

.global selftest50_main
.type selftest50_main, @function
selftest50_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 8

# ===========================================================================
# A. EndFlashState exact Java reference vectors
# ===========================================================================
    lea     rdi, [rip + t50_state]
    call    end_flash_state_init
    T50_EQ 1, nm50_init
    xor     edi, edi
    call    end_flash_state_init
    T50_EQ 0, nm50_null

    xor     r12d, r12d                  # vector row
    xor     r13d, r13d                  # clock
.L50_vec_loop:
    lea     rdi, [rip + t50_state]
    mov     esi, r13d
    call    end_flash_state_tick
    cmp     r12d, T50_VEC_COUNT
    jge     .L50_vec_next
    imul    rax, r12, 64
    lea     r15, [rip + t50_vectors]
    add     r15, rax
    cmp     r13, qword ptr [r15 + 0]
    jne     .L50_vec_next
    mov     rdi, qword ptr [rip + t50_state + S50_SEED]
    mov     rsi, qword ptr [r15 + 8]
    lea     rdx, [rip + nm50_seed]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t50_state + S50_OFFSET]
    mov     esi, dword ptr [r15 + 16]
    lea     rdx, [rip + nm50_offset]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t50_state + S50_DURATION]
    mov     esi, dword ptr [r15 + 24]
    lea     rdx, [rip + nm50_duration]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t50_state + S50_X_ANGLE]
    mov     esi, dword ptr [r15 + 32]
    lea     rdx, [rip + nm50_xbits]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t50_state + S50_Y_ANGLE]
    mov     esi, dword ptr [r15 + 40]
    lea     rdx, [rip + nm50_ybits]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t50_state + S50_INTENSITY]
    mov     esi, dword ptr [r15 + 48]
    lea     rdx, [rip + nm50_ibits]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t50_state + S50_OLD_INTENSITY]
    mov     esi, dword ptr [r15 + 56]
    lea     rdx, [rip + nm50_obits]
    call    rt_check_eq
    inc     r12d
.L50_vec_next:
    inc     r13d
    cmp     r13d, 6000
    jle     .L50_vec_loop

    # null tick and getters
    xor     edi, edi
    xor     esi, esi
    call    end_flash_state_tick
    T50_EQ 0, nm50_null
    xor     edi, edi
    movsd   xmm0, qword ptr [rip + t50_one]
    call    end_flash_state_get_intensity
    T50_DBL t50_zero, nm50_null
    xor     edi, edi
    call    end_flash_state_get_x_angle
    T50_DBL t50_zero, nm50_null

    # started transitions + getters + lerp at the 886 peak
    lea     rdi, [rip + t50_state2]
    call    end_flash_state_init
    lea     rdi, [rip + t50_state2]
    xor     esi, esi
    mov     edx, 733
    call    t50_advance_range
    T50_EQ 0, nm50_started
    lea     rdi, [rip + t50_state2]
    mov     esi, 734
    mov     edx, 734
    call    t50_advance_range
    T50_EQ 1, nm50_started
    lea     rdi, [rip + t50_state2]
    call    end_flash_state_flash_started
    T50_EQ 1, nm50_started
    lea     rdi, [rip + t50_state2]
    mov     esi, 735
    mov     edx, 735
    call    t50_advance_range
    T50_EQ 0, nm50_started
    lea     rdi, [rip + t50_state2]
    call    end_flash_state_flash_started
    T50_EQ 0, nm50_started
    lea     rdi, [rip + t50_state2]
    mov     esi, 736
    mov     edx, 886
    call    t50_advance_range
    lea     rdi, [rip + t50_state2]
    call    end_flash_state_get_seed
    T50_EQ 1, nm50_seed
    lea     rdi, [rip + t50_state2]
    call    end_flash_state_get_offset
    T50_EQ 133, nm50_offset
    lea     rdi, [rip + t50_state2]
    call    end_flash_state_get_duration
    T50_EQ 311, nm50_duration
    lea     rdi, [rip + t50_state2]
    call    end_flash_state_get_x_angle
    T50_DBL t50_x886, nm50_xget
    lea     rdi, [rip + t50_state2]
    call    end_flash_state_get_y_angle
    T50_DBL t50_y886, nm50_yget
    lea     rdi, [rip + t50_state2]
    call    end_flash_state_get_old_intensity
    T50_DBL t50_p0, nm50_oldget
    lea     rdi, [rip + t50_state2]
    xorpd   xmm0, xmm0
    call    end_flash_state_get_intensity
    T50_DBL t50_p0, nm50_lerp
    lea     rdi, [rip + t50_state2]
    movsd   xmm0, qword ptr [rip + t50_half]
    call    end_flash_state_get_intensity
    T50_DBL t50_ph, nm50_lerp
    lea     rdi, [rip + t50_state2]
    movsd   xmm0, qword ptr [rip + t50_one]
    call    end_flash_state_get_intensity
    T50_DBL t50_p1, nm50_lerp

# ===========================================================================
# B. Official end_flash texture bank samples
# ===========================================================================
    mov     edi, 32
    mov     esi, 32
    call    end_flash_sample
    T50_EQ 0x7b5b93, nm50_samp
    xor     edi, edi
    xor     esi, esi
    call    end_flash_sample
    T50_EQ 0, nm50_samp
    mov     edi, 7
    mov     esi, 40
    call    end_flash_sample
    T50_EQ 0x020103, nm50_samp
    mov     edi, 20
    mov     esi, 5
    call    end_flash_sample
    T50_EQ 0x000001, nm50_samp
    mov     edi, -1
    xor     esi, esi
    call    end_flash_sample
    T50_EQ 0, nm50_sampbad
    mov     edi, 64
    xor     esi, esi
    call    end_flash_sample
    T50_EQ 0, nm50_sampbad
    xor     edi, edi
    mov     esi, 64
    call    end_flash_sample
    T50_EQ 0, nm50_sampbad
    mov     eax, dword ptr [rip + vef_size]
    T50_EQ 64, nm50_size

# ===========================================================================
# C. end_flash_render controlled geometry + blending
# ===========================================================================
    movsd   xmm0, qword ptr [rip + t50_m90]
    call    t50_cam_look
    lea     rdi, [rip + t50_fb0]
    call    t50_zero_buf
    lea     rdi, [rip + t50_cam]
    lea     rsi, [rip + t50_fb0]
    mov     edx, S50_W
    mov     ecx, S50_H
    movsd   xmm0, qword ptr [rip + t50_one]
    movsd   xmm1, qword ptr [rip + t50_m90]
    movsd   xmm2, qword ptr [rip + t50_180]
    call    end_flash_render
    T50_EQ 1, nm50_render_ret
    # center pixel (32,24): u=v=0.5 -> texel (32,32) = 0x7b5b93
    mov     eax, dword ptr [rip + t50_fb0 + 6272]
    T50_EQ 0x007a5a92, nm50_render_ctr
    # pixel (20,24): u maps to texel (49,32)
    mov     edi, 49
    mov     esi, 32
    call    end_flash_sample
    mov     esi, dword ptr [rip + t50_fb0 + 6224]
    mov     edi, eax
    lea     rdx, [rip + nm50_render_uv]
    call    rt_check_eq
    # outside pixel (2,2) untouched
    mov     eax, dword ptr [rip + t50_fb0 + 520]
    T50_EQ 0, nm50_render_out
    # count nonzero pixels > 1000
    lea     rdi, [rip + t50_fb0]
    call    t50_count_nonzero
    cmp     eax, 1000
    setge   al
    movzx   eax, al
    T50_EQ 1, nm50_render_cnt

    # intensity 0.5 -> squared 0.25: round(tex*0.25)
    lea     rdi, [rip + t50_fb0]
    call    t50_zero_buf
    lea     rdi, [rip + t50_cam]
    lea     rsi, [rip + t50_fb0]
    mov     edx, S50_W
    mov     ecx, S50_H
    movsd   xmm0, qword ptr [rip + t50_half]
    movsd   xmm1, qword ptr [rip + t50_m90]
    movsd   xmm2, qword ptr [rip + t50_180]
    call    end_flash_render
    T50_EQ 1, nm50_render_ret
    mov     eax, dword ptr [rip + t50_fb0 + 6272]
    T50_EQ 0x001f1725, nm50_render_half

    # additive + clamp
    lea     rdi, [rip + t50_fb0]
    call    t50_zero_buf
    mov     dword ptr [rip + t50_fb0 + 6272], 0x00102030
    lea     rdi, [rip + t50_cam]
    lea     rsi, [rip + t50_fb0]
    mov     edx, S50_W
    mov     ecx, S50_H
    movsd   xmm0, qword ptr [rip + t50_one]
    movsd   xmm1, qword ptr [rip + t50_m90]
    movsd   xmm2, qword ptr [rip + t50_180]
    call    end_flash_render
    T50_EQ 1, nm50_render_ret
    mov     eax, dword ptr [rip + t50_fb0 + 6272]
    T50_EQ 0x008a7ac2, nm50_render_add

    lea     rdi, [rip + t50_fb0]
    call    t50_zero_buf
    mov     dword ptr [rip + t50_fb0 + 6272], 0x00f0f0f0
    lea     rdi, [rip + t50_cam]
    lea     rsi, [rip + t50_fb0]
    mov     edx, S50_W
    mov     ecx, S50_H
    movsd   xmm0, qword ptr [rip + t50_one]
    movsd   xmm1, qword ptr [rip + t50_m90]
    movsd   xmm2, qword ptr [rip + t50_180]
    call    end_flash_render
    mov     eax, dword ptr [rip + t50_fb0 + 6272]
    T50_EQ 0x00ffffff, nm50_render_clamp

    # rejects: threshold, null fb, looking down
    lea     rdi, [rip + t50_fb0]
    call    t50_zero_buf
    lea     rdi, [rip + t50_cam]
    lea     rsi, [rip + t50_fb0]
    mov     edx, S50_W
    mov     ecx, S50_H
    movsd   xmm0, qword ptr [rip + t50_1e5]
    movsd   xmm1, qword ptr [rip + t50_m90]
    movsd   xmm2, qword ptr [rip + t50_180]
    call    end_flash_render
    T50_EQ 0, nm50_render_bad
    lea     rdi, [rip + t50_cam]
    xor     esi, esi
    mov     edx, S50_W
    mov     ecx, S50_H
    movsd   xmm0, qword ptr [rip + t50_one]
    movsd   xmm1, qword ptr [rip + t50_m90]
    movsd   xmm2, qword ptr [rip + t50_180]
    call    end_flash_render
    T50_EQ 0, nm50_render_bad
    movsd   xmm0, qword ptr [rip + t50_p90]
    call    t50_cam_look
    lea     rdi, [rip + t50_fb0]
    call    t50_zero_buf
    lea     rdi, [rip + t50_cam]
    lea     rsi, [rip + t50_fb0]
    mov     edx, S50_W
    mov     ecx, S50_H
    movsd   xmm0, qword ptr [rip + t50_one]
    movsd   xmm1, qword ptr [rip + t50_m90]
    movsd   xmm2, qword ptr [rip + t50_180]
    call    end_flash_render
    T50_EQ 0, nm50_render_bad
    mov     eax, dword ptr [rip + t50_fb0 + 6272]
    T50_EQ 0, nm50_render_out

    # official clock-886 angles, camera looking up
    movsd   xmm0, qword ptr [rip + t50_m90]
    call    t50_cam_look
    lea     rdi, [rip + t50_fb0]
    call    t50_zero_buf
    lea     rdi, [rip + t50_cam]
    lea     rsi, [rip + t50_fb0]
    mov     edx, S50_W
    mov     ecx, S50_H
    movsd   xmm0, qword ptr [rip + t50_i886]
    movsd   xmm1, qword ptr [rip + t50_x886]
    movsd   xmm2, qword ptr [rip + t50_y886]
    call    end_flash_render
    T50_EQ 1, nm50_render_ret
    mov     eax, dword ptr [rip + t50_fb0 + 6272]
    T50_EQ 0x00795991, nm50_render_886
    lea     rdi, [rip + t50_fb0]
    call    t50_count_nonzero
    cmp     eax, 500
    setge   al
    movzx   eax, al
    T50_EQ 1, nm50_render_cnt
    # render_state == direct render byte-for-byte
    lea     rdi, [rip + t50_fb1]
    call    t50_zero_buf
    lea     rdi, [rip + t50_cam]
    lea     rsi, [rip + t50_fb1]
    mov     edx, S50_W
    mov     ecx, S50_H
    lea     r8, [rip + t50_state2]
    movsd   xmm0, qword ptr [rip + t50_one]
    call    end_flash_render_state
    T50_EQ 1, nm50_render_ret
    lea     rdi, [rip + t50_fb0]
    lea     rsi, [rip + t50_fb1]
    mov     edx, S50_BYTES
    call    t50_diff_bytes
    T50_EQ 0, nm50_render_cmp

# ===========================================================================
# D. sky_env_lightmap_rgb_dim_ef End boost
# ===========================================================================
    mov     edi, 2
    mov     esi, 6000
    xorpd   xmm0, xmm0
    xorpd   xmm1, xmm1
    movsd   xmm2, qword ptr [rip + t50_half]
    call    sky_env_lightmap_rgb_dim_ef
    T50_EQ 0x00bc96d0, nm50_lm
    mov     edi, 2
    mov     esi, 6000
    xorpd   xmm0, xmm0
    xorpd   xmm1, xmm1
    xorpd   xmm2, xmm2
    call    sky_env_lightmap_rgb_dim_ef
    T50_EQ 0x00728072, nm50_lm
    mov     edi, 2
    mov     esi, 6000
    xorpd   xmm0, xmm0
    xorpd   xmm1, xmm1
    call    sky_env_lightmap_rgb_dim
    T50_EQ 0x00728072, nm50_lm_old
    mov     edi, 1
    mov     esi, 6000
    xorpd   xmm0, xmm0
    xorpd   xmm1, xmm1
    movsd   xmm2, qword ptr [rip + t50_half]
    call    sky_env_lightmap_rgb_dim_ef
    T50_EQ 0x00605042, nm50_lm_dim1
    mov     edi, 0
    mov     esi, 6000
    xorpd   xmm0, xmm0
    xorpd   xmm1, xmm1
    movsd   xmm2, qword ptr [rip + t50_quarter]
    call    sky_env_lightmap_rgb_dim_ef
    T50_EQ 0x00ffffff, nm50_lm_dim0

# ===========================================================================
# E. Global state + sky_render_frame_dim dim2 integration
# ===========================================================================
    call    end_flash_global_reset
    call    end_flash_global_clock
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm50_glob_rst]
    call    rt_check_eq
    movsd   xmm0, qword ptr [rip + t50_one]
    call    end_flash_global_get_intensity
    T50_DBL t50_zero, nm50_glob_rst
    mov     edi, 886
    call    end_flash_global_set_clock
    T50_EQ 1, nm50_glob_set
    call    end_flash_global_clock
    mov     rdi, rax
    mov     esi, 886
    lea     rdx, [rip + nm50_glob_set]
    call    rt_check_eq
    movsd   xmm0, qword ptr [rip + t50_one]
    call    end_flash_global_get_intensity
    T50_DBL t50_i886, nm50_glob_set

    # dim2 sky with global clock 886 -> fb0
    lea     rdi, [rip + t50_fb0]
    call    t50_zero_buf
    lea     rdi, [rip + t50_cam]
    lea     rsi, [rip + t50_fb0]
    mov     edx, S50_W
    mov     ecx, S50_H
    mov     r8d, 6000
    mov     r9d, 2
    xorpd   xmm0, xmm0
    xorpd   xmm1, xmm1
    call    sky_render_frame_dim
    T50_EQ 1, nm50_render_ret
    # manual end_sky + flash at state2 (886) -> fb1
    lea     rdi, [rip + t50_fb1]
    call    t50_zero_buf
    lea     rdi, [rip + t50_cam]
    lea     rsi, [rip + t50_fb1]
    mov     edx, S50_W
    mov     ecx, S50_H
    call    end_sky_render
    lea     rdi, [rip + t50_cam]
    lea     rsi, [rip + t50_fb1]
    mov     edx, S50_W
    mov     ecx, S50_H
    lea     r8, [rip + t50_state2]
    movsd   xmm0, qword ptr [rip + t50_one]
    call    end_flash_render_state
    lea     rdi, [rip + t50_fb0]
    lea     rsi, [rip + t50_fb1]
    mov     edx, S50_BYTES
    call    t50_diff_bytes
    T50_EQ 0, nm50_sky_cmp

    # reset global -> dim2 sky equals Slice-49 end_sky_render exactly
    call    end_flash_global_reset
    lea     rdi, [rip + t50_fb2]
    call    t50_zero_buf
    lea     rdi, [rip + t50_cam]
    lea     rsi, [rip + t50_fb2]
    mov     edx, S50_W
    mov     ecx, S50_H
    mov     r8d, 6000
    mov     r9d, 2
    xorpd   xmm0, xmm0
    xorpd   xmm1, xmm1
    call    sky_render_frame_dim
    lea     rdi, [rip + t50_fb3]
    call    t50_zero_buf
    lea     rdi, [rip + t50_cam]
    lea     rsi, [rip + t50_fb3]
    mov     edx, S50_W
    mov     ecx, S50_H
    call    end_sky_render
    lea     rdi, [rip + t50_fb2]
    lea     rsi, [rip + t50_fb3]
    mov     edx, S50_BYTES
    call    t50_diff_bytes
    T50_EQ 0, nm50_sky_nf

    call    end_flash_global_reset
    call    end_flash_global_tick_next
    call    end_flash_global_clock
    mov     rdi, rax
    mov     esi, 1
    lea     rdx, [rip + nm50_glob_inc]
    call    rt_check_eq
    movsd   xmm0, qword ptr [rip + t50_one]
    call    end_flash_global_get_intensity
    T50_DBL t50_zero, nm50_glob_inc

# ===========================================================================
# F. REPL play_session endflash commands + client tick
# ===========================================================================
    call    rt_arena_init
    mov     edi, 48
    mov     esi, S50_W
    mov     edx, S50_H
    mov     ecx, 1
    call    play_session_create
    mov     qword ptr [rip + t50_session], rax
    test    rax, rax
    setne   al
    movzx   eax, al
    T50_EQ 1, nm50_repl_create
    mov     r15, qword ptr [rip + t50_session]
    test    r15, r15
    jz      .L50_repl_done
    # client_init must have reset global clock/state
    call    end_flash_global_clock
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm50_repl_reset]
    call    rt_check_eq
    # dimension end
    mov     rdi, r15
    lea     rsi, [rip + s50_cmd_dim_e]
    call    play_session_apply_line
    T50_EQ 1, nm50_repl_cmd
    # endflash clock 600 -> seed 1/offset 133
    mov     rdi, r15
    lea     rsi, [rip + s50_cmd_ef_600]
    call    play_session_apply_line
    T50_EQ 1, nm50_repl_cmd
    # copy global state via getters: clock + seed + offset
    call    end_flash_global_clock
    mov     rdi, rax
    mov     esi, 600
    lea     rdx, [rip + nm50_repl_cmd]
    call    rt_check_eq
    call    end_flash_global_state_ptr
    mov     rdi, qword ptr [rax + S50_SEED]
    mov     rsi, 1
    lea     rdx, [rip + nm50_repl_cmd]
    call    rt_check_eq
    call    end_flash_global_state_ptr
    mov     edi, dword ptr [rax + S50_OFFSET]
    mov     esi, 133
    lea     rdx, [rip + nm50_repl_cmd]
    call    rt_check_eq
    # endflash clock 886 -> intensity
    mov     rdi, r15
    lea     rsi, [rip + s50_cmd_ef_886]
    call    play_session_apply_line
    T50_EQ 1, nm50_repl_cmd
    movsd   xmm0, qword ptr [rip + t50_one]
    call    end_flash_global_get_intensity
    T50_DBL t50_i886, nm50_repl_cmd
    # reset
    mov     rdi, r15
    lea     rsi, [rip + s50_cmd_ef_rst]
    call    play_session_apply_line
    T50_EQ 1, nm50_repl_reset
    call    end_flash_global_clock
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm50_repl_reset]
    call    rt_check_eq
    # one simulation step advances THE_END clock from 0 to 1
    mov     rdi, r15
    call    play_session_step
    test    eax, eax
    setg    al
    movzx   eax, al
    T50_EQ 1, nm50_repl_step
    call    end_flash_global_clock
    mov     rdi, rax
    mov     esi, 1
    lea     rdx, [rip + nm50_repl_step]
    call    rt_check_eq
    # step again -> 2
    mov     rdi, r15
    call    play_session_step
    call    end_flash_global_clock
    mov     rdi, rax
    mov     esi, 2
    lea     rdx, [rip + nm50_repl_step]
    call    rt_check_eq
.L50_repl_done:
    # leave global state clean for any later tests
    call    end_flash_global_reset

    add     rsp, 8
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.size selftest50_main, . - selftest50_main

.section .note.GNU-stack,"",@progbits
