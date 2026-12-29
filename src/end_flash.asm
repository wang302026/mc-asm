.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 50 - official 26.3 EndFlashState + End flash sky overlay (pure asm)
#
# Reference: mc-26.3-analysis
#   src/net/minecraft/client/renderer/EndFlashState.java
#   src/net/minecraft/client/renderer/SkyRenderer.java (renderEndFlash,
#     renderQuad, applyCelestialBodyTransform)
#   src/net/minecraft/client/renderer/RenderPipelines.java (CELESTIAL:
#     position_tex, OVERLAY blend = SRC_ALPHA, ONE)
#
# EndFlashState layout (32 bytes, zero-initialised like Java defaults):
#   +0  qword flashSeed      (clockTime / 600)
#   +8  dword offset         (randomBetweenInclusive(rng, 0, 200))
#   +12 dword duration       (100 + nextInt(min(380,600-offset)-100+1))
#   +16 float intensity      current tick intensity
#   +20 float oldIntensity   previous tick intensity (for partial lerp)
#   +24 float xAngle         nextFloat()*70 - 60
#   +28 float yAngle         nextFloat()*360 - 180
#
# Official tick(clockTime):
#   wasZero = oldIntensity == 0.0F; oldIntensity = intensity;
#   newSeed = clockTime / 600;
#   if newSeed != flashSeed:
#       RandomSource rng = createThreadLocalInstance(newSeed);
#       rng.nextFloat(); offset = rng.nextInt(201);
#       i = min(380, 600 - offset); duration = rng.nextInt(i-100+1)+100;
#       xAngle = rng.nextFloat()*70.0F - 60.0F;
#       yAngle = rng.nextFloat()*360.0F - 180.0F;
#       flashSeed = newSeed;
#   within = clockTime % 600;
#   intensity = (within >= offset && within <= offset+duration)
#       ? Mth.sin((float)(within-offset) * (float)PI / duration) : 0.0F;
#   return wasZero && intensity > 0.0F;
#
# Global single-client state lives in .bss and is driven by client_frame_step;
# --repl `endflash clock N` / `endflash reset` allows deterministic capture.
#
# Render: SkyRenderer.renderEndFlash passes ColorModulator
# (intensity,intensity,intensity,intensity) to the OVERLAY pipeline, whose RGB
# blend is SRC_ALPHA/ONE.  Texture alpha is 255, so the final contribution is
# texRGB * intensity * intensity (rounded + clamped) added to the frame.
# The official quad is 60x60 at y=100, transformed Ry(180-yAngle)*Rx(-90-xAngle)
# and textured with the full 64x64 end_flash.png sprite (nearest sampling).
# ---------------------------------------------------------------------------

.equ EF_FLASH_SEED, 0
.equ EF_OFFSET, 8
.equ EF_DURATION, 12
.equ EF_INTENSITY, 16
.equ EF_OLD_INTENSITY, 20
.equ EF_X_ANGLE, 24
.equ EF_Y_ANGLE, 28
.equ EF_SIZE, 32

.section .bss
.align 16
ef_global_state:
    .zero EF_SIZE
ef_global_clock:
    .quad 0

.section .rodata
.align 16
ef_sign_mask:   .quad 0x8000000000000000, 0x8000000000000000
ef_abs_mask:    .quad 0x7fffffffffffffff, 0x7fffffffffffffff
.align 8
ef_zero_d:      .double 0.0
ef_one_d:       .double 1.0
ef_half_d:      .double 0.5
ef_neg90_d:     .double -90.0
ef_180_d:       .double 180.0
ef_deg2rad:     .double 0.017453292519943295
ef_10430_d:     .double 10430.378350470453
ef_eps_d:       .double 0.00001
ef_near_eps:    .double 0.05
ef_60_d:        .double 60.0
ef_100_d:       .double 100.0
ef_tan35:       .double 0.7002075382097097
ef_64_d:        .double 64.0
ef_255_d:       .double 255.0
ef_1e12_d:      .double 0.000000000001
ef_pi_f:        .long 0x40490fdb          # (float)Math.PI = 3.1415927f
ef_70_f:        .long 0x428c0000          # 70.0f
ef_360_f:       .long 0x43b40000          # 360.0f
ef_neg60_f:     .long 0xc2700000          # -60.0f
ef_neg180_f:    .long 0xc3340000          # -180.0f
ef_zero_f:      .long 0
ef_corner_lx:   .double -1.0, 1.0, 1.0, -1.0
ef_corner_lz:   .double -1.0, -1.0, 1.0, 1.0

.section .text

# ---------------------------------------------------------------------------
# end_flash_state_init(rdi=state) -> eax 1/0
# ---------------------------------------------------------------------------
.global end_flash_state_init
.type end_flash_state_init, @function
end_flash_state_init:
    test    rdi, rdi
    jz      .Lefi_bad
    xor     eax, eax
    mov     qword ptr [rdi + 0], rax
    mov     qword ptr [rdi + 8], rax
    mov     qword ptr [rdi + 16], rax
    mov     qword ptr [rdi + 24], rax
    mov     eax, 1
    ret
.Lefi_bad:
    xor     eax, eax
    ret
.size end_flash_state_init, . - end_flash_state_init

# ---------------------------------------------------------------------------
# end_flash_state_tick(rdi=state, rsi=clockTime) -> eax flashStartedThisTick
# ---------------------------------------------------------------------------
.global end_flash_state_tick
.type end_flash_state_tick, @function
end_flash_state_tick:
    test    rdi, rdi
    jz      .Left_bad_direct
    test    rsi, rsi
    js      .Left_bad_direct
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32
    mov     rbx, rdi                    # state
    mov     r12, rsi                    # clockTime
    # oldIntensity = intensity; r13d = (oldIntensity == 0.0F)
    movss   xmm0, dword ptr [rbx + EF_INTENSITY]
    movss   dword ptr [rbx + EF_OLD_INTENSITY], xmm0
    xor     r13d, r13d
    xor     r14d, r14d
    xorpd   xmm1, xmm1
    ucomiss xmm0, xmm1
    sete    r13b
    setnp   r14b
    and     r13d, r14d
    # newSeed = clockTime / 600; within = clockTime % 600
    mov     rax, r12
    xor     edx, edx
    mov     ecx, 600
    div     rcx
    mov     r14, rax                    # newSeed
    mov     r15d, edx                   # within 0..599
    cmp     r14, qword ptr [rbx + EF_FLASH_SEED]
    je      .Left_params_done
    # stack RNG state at [rsp]; official SingleThreadedRandomSource
    lea     rdi, [rsp]
    mov     rsi, r14
    call    legacy_random_set_seed
    lea     rdi, [rsp]
    call    legacy_random_next_float    # discard rng.nextFloat()
    lea     rdi, [rsp]
    mov     esi, 201
    call    legacy_random_next_int_bound
    mov     dword ptr [rbx + EF_OFFSET], eax
    # i = min(380, 600 - offset); duration = nextInt(i - 100 + 1) + 100
    mov     ecx, 600
    sub     ecx, eax
    mov     edx, 380
    cmp     ecx, edx
    cmovg   ecx, edx
    sub     ecx, 99                     # i - 100 + 1
    lea     rdi, [rsp]
    mov     esi, ecx
    call    legacy_random_next_int_bound
    add     eax, 100
    mov     dword ptr [rbx + EF_DURATION], eax
    lea     rdi, [rsp]
    call    legacy_random_next_float
    mulss   xmm0, dword ptr [rip + ef_70_f]
    addss   xmm0, dword ptr [rip + ef_neg60_f]
    movss   dword ptr [rbx + EF_X_ANGLE], xmm0
    lea     rdi, [rsp]
    call    legacy_random_next_float
    mulss   xmm0, dword ptr [rip + ef_360_f]
    addss   xmm0, dword ptr [rip + ef_neg180_f]
    movss   dword ptr [rbx + EF_Y_ANGLE], xmm0
    mov     qword ptr [rbx + EF_FLASH_SEED], r14
.Left_params_done:
    mov     dword ptr [rbx + EF_INTENSITY], 0
    mov     eax, dword ptr [rbx + EF_OFFSET]
    cmp     r15d, eax
    jb      .Left_after_intensity
    mov     ecx, dword ptr [rbx + EF_DURATION]
    lea     edx, [eax + ecx]
    cmp     r15d, edx
    ja      .Left_after_intensity
    test    ecx, ecx
    jle     .Left_after_intensity
    sub     r15d, eax                   # within - offset
    cvtsi2ss xmm0, r15d
    mulss   xmm0, dword ptr [rip + ef_pi_f]
    cvtsi2ss xmm1, ecx
    divss   xmm0, xmm1
    cvtss2sd xmm0, xmm0
    mulsd   xmm0, qword ptr [rip + ef_10430_d]
    cvttsd2si rax, xmm0
    and     eax, 65535
    lea     rcx, [rip + mth_sin_table]
    movss   xmm0, dword ptr [rcx + rax * 4]
    movss   dword ptr [rbx + EF_INTENSITY], xmm0
.Left_after_intensity:
    xor     eax, eax
    test    r13d, r13d
    jz      .Left_ret
    movss   xmm0, dword ptr [rbx + EF_INTENSITY]
    ucomiss xmm0, dword ptr [rip + ef_zero_f]
    jbe     .Left_ret
    mov     eax, 1
.Left_ret:
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Left_bad_direct:
    xor     eax, eax
    ret
.size end_flash_state_tick, . - end_flash_state_tick

# ---------------------------------------------------------------------------
# end_flash_state_get_intensity(rdi=state, xmm0=partialTicks double)
#   -> xmm0 double = float Mth.lerp((float)partial, oldIntensity, intensity)
# ---------------------------------------------------------------------------
.global end_flash_state_get_intensity
.type end_flash_state_get_intensity, @function
end_flash_state_get_intensity:
    test    rdi, rdi
    jz      .Lefgi_zero
    cvtsd2ss xmm0, xmm0
    movss   xmm1, dword ptr [rdi + EF_OLD_INTENSITY]
    movss   xmm2, dword ptr [rdi + EF_INTENSITY]
    subss   xmm2, xmm1
    mulss   xmm0, xmm2
    addss   xmm0, xmm1
    cvtss2sd xmm0, xmm0
    ret
.Lefgi_zero:
    xorpd   xmm0, xmm0
    ret
.size end_flash_state_get_intensity, . - end_flash_state_get_intensity

.global end_flash_state_get_old_intensity
.type end_flash_state_get_old_intensity, @function
end_flash_state_get_old_intensity:
    test    rdi, rdi
    jz      .Lefgo_zero
    movss   xmm0, dword ptr [rdi + EF_OLD_INTENSITY]
    cvtss2sd xmm0, xmm0
    ret
.Lefgo_zero:
    xorpd   xmm0, xmm0
    ret
.size end_flash_state_get_old_intensity, . - end_flash_state_get_old_intensity

.global end_flash_state_get_x_angle
.type end_flash_state_get_x_angle, @function
end_flash_state_get_x_angle:
    test    rdi, rdi
    jz      .Lefgx_zero
    movss   xmm0, dword ptr [rdi + EF_X_ANGLE]
    cvtss2sd xmm0, xmm0
    ret
.Lefgx_zero:
    xorpd   xmm0, xmm0
    ret
.size end_flash_state_get_x_angle, . - end_flash_state_get_x_angle

.global end_flash_state_get_y_angle
.type end_flash_state_get_y_angle, @function
end_flash_state_get_y_angle:
    test    rdi, rdi
    jz      .Lefgy_zero
    movss   xmm0, dword ptr [rdi + EF_Y_ANGLE]
    cvtss2sd xmm0, xmm0
    ret
.Lefgy_zero:
    xorpd   xmm0, xmm0
    ret
.size end_flash_state_get_y_angle, . - end_flash_state_get_y_angle

.global end_flash_state_get_seed
.type end_flash_state_get_seed, @function
end_flash_state_get_seed:
    test    rdi, rdi
    jz      .Lefgs_zero
    mov     rax, qword ptr [rdi + EF_FLASH_SEED]
    ret
.Lefgs_zero:
    xor     eax, eax
    ret
.size end_flash_state_get_seed, . - end_flash_state_get_seed

.global end_flash_state_get_offset
.type end_flash_state_get_offset, @function
end_flash_state_get_offset:
    test    rdi, rdi
    jz      .Lefgp_zero
    mov     eax, dword ptr [rdi + EF_OFFSET]
    ret
.Lefgp_zero:
    xor     eax, eax
    ret
.size end_flash_state_get_offset, . - end_flash_state_get_offset

.global end_flash_state_get_duration
.type end_flash_state_get_duration, @function
end_flash_state_get_duration:
    test    rdi, rdi
    jz      .Lefgd_zero
    mov     eax, dword ptr [rdi + EF_DURATION]
    ret
.Lefgd_zero:
    xor     eax, eax
    ret
.size end_flash_state_get_duration, . - end_flash_state_get_duration

# end_flash_state_flash_started(rdi=state) -> eax 1/0
.global end_flash_state_flash_started
.type end_flash_state_flash_started, @function
end_flash_state_flash_started:
    test    rdi, rdi
    jz      .Leffs_no
    movss   xmm0, dword ptr [rdi + EF_OLD_INTENSITY]
    movss   xmm1, dword ptr [rdi + EF_INTENSITY]
    xorpd   xmm2, xmm2
    ucomiss xmm0, xmm2
    jne     .Leffs_no
    jp      .Leffs_no
    ucomiss xmm1, xmm2
    jbe     .Leffs_no
    mov     eax, 1
    ret
.Leffs_no:
    xor     eax, eax
    ret
.size end_flash_state_flash_started, . - end_flash_state_flash_started

# ---------------------------------------------------------------------------
# Global single-client state wrappers
# ---------------------------------------------------------------------------
.global end_flash_global_reset
.type end_flash_global_reset, @function
end_flash_global_reset:
    lea     rdi, [rip + ef_global_state]
    xor     eax, eax
    mov     qword ptr [rdi + 0], rax
    mov     qword ptr [rdi + 8], rax
    mov     qword ptr [rdi + 16], rax
    mov     qword ptr [rdi + 24], rax
    mov     qword ptr [rip + ef_global_clock], rax
    mov     eax, 1
    ret
.size end_flash_global_reset, . - end_flash_global_reset

# end_flash_global_set_clock(rdi=clockTime) -> eax flashStarted
.global end_flash_global_set_clock
.type end_flash_global_set_clock, @function
end_flash_global_set_clock:
    test    rdi, rdi
    js      .Lefgsc_bad
    mov     qword ptr [rip + ef_global_clock], rdi
    mov     rsi, rdi
    lea     rdi, [rip + ef_global_state]
    jmp     end_flash_state_tick
.Lefgsc_bad:
    xor     eax, eax
    ret
.size end_flash_global_set_clock, . - end_flash_global_set_clock

# end_flash_global_tick_next() -> eax flashStarted
.global end_flash_global_tick_next
.type end_flash_global_tick_next, @function
end_flash_global_tick_next:
    mov     rsi, qword ptr [rip + ef_global_clock]
    inc     rsi
    mov     qword ptr [rip + ef_global_clock], rsi
    lea     rdi, [rip + ef_global_state]
    jmp     end_flash_state_tick
.size end_flash_global_tick_next, . - end_flash_global_tick_next

.global end_flash_global_state_ptr
.type end_flash_global_state_ptr, @function
end_flash_global_state_ptr:
    lea     rax, [rip + ef_global_state]
    ret
.size end_flash_global_state_ptr, . - end_flash_global_state_ptr

.global end_flash_global_clock
.type end_flash_global_clock, @function
end_flash_global_clock:
    mov     rax, qword ptr [rip + ef_global_clock]
    ret
.size end_flash_global_clock, . - end_flash_global_clock

# end_flash_global_get_intensity(xmm0=partial double) -> xmm0 double
.global end_flash_global_get_intensity
.type end_flash_global_get_intensity, @function
end_flash_global_get_intensity:
    lea     rdi, [rip + ef_global_state]
    jmp     end_flash_state_get_intensity
.size end_flash_global_get_intensity, . - end_flash_global_get_intensity

.global end_flash_global_get_x_angle
.type end_flash_global_get_x_angle, @function
end_flash_global_get_x_angle:
    lea     rdi, [rip + ef_global_state]
    jmp     end_flash_state_get_x_angle
.size end_flash_global_get_x_angle, . - end_flash_global_get_x_angle

.global end_flash_global_get_y_angle
.type end_flash_global_get_y_angle, @function
end_flash_global_get_y_angle:
    lea     rdi, [rip + ef_global_state]
    jmp     end_flash_state_get_y_angle
.size end_flash_global_get_y_angle, . - end_flash_global_get_y_angle

# ---------------------------------------------------------------------------
# end_flash_sample(edi=u 0..63, esi=v 0..63) -> eax 0x00RRGGBB / 0 invalid
# ---------------------------------------------------------------------------
.global end_flash_sample
.type end_flash_sample, @function
end_flash_sample:
    cmp     edi, 0
    jl      .Lefs_bad
    cmp     edi, 63
    jg      .Lefs_bad
    cmp     esi, 0
    jl      .Lefs_bad
    cmp     esi, 63
    jg      .Lefs_bad
    mov     eax, esi
    shl     eax, 6
    add     eax, edi
    lea     rcx, [rip + vef_indices]
    movzx   edx, byte ptr [rcx + rax]
    lea     rcx, [rip + vef_palette]
    lea     rcx, [rcx + rdx * 2]
    add     rcx, rdx                    # idx*3
    movzx   eax, byte ptr [rcx]
    shl     eax, 16
    movzx   edx, byte ptr [rcx + 1]
    shl     edx, 8
    or      eax, edx
    movzx   edx, byte ptr [rcx + 2]
    or      eax, edx
    ret
.Lefs_bad:
    xor     eax, eax
    ret
.size end_flash_sample, . - end_flash_sample

# ---------------------------------------------------------------------------
# Internal clip helpers for end_flash_render.
# Vertex = 48 bytes: x,y,z,u,v,zcam (6 doubles).
# ef_copy_vertex(rdi=src, rsi=dst)
# ---------------------------------------------------------------------------
.type ef_copy_vertex, @function
ef_copy_vertex:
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
.size ef_copy_vertex, . - ef_copy_vertex

# ef_clip_interp(rdi=A, rsi=B, rdx=out): near-plane intersection at z=eps
.type ef_clip_interp, @function
ef_clip_interp:
    movsd   xmm0, qword ptr [rdi + 40]          # zA
    movsd   xmm1, qword ptr [rsi + 40]          # zB
    movsd   xmm2, xmm1
    subsd   xmm2, xmm0                          # zB - zA
    movsd   xmm3, qword ptr [rip + ef_near_eps]
    subsd   xmm3, xmm0
    divsd   xmm3, xmm2                          # t = (eps-zA)/(zB-zA)
    xor     eax, eax
.Lefci_loop:
    cmp     eax, 5
    jge     .Lefci_done
    cvtsi2sd xmm0, eax
    mulsd   xmm0, qword ptr [rip + ef_8_d]
    cvttsd2si rcx, xmm0
    movsd   xmm4, qword ptr [rsi + rcx]
    subsd   xmm4, qword ptr [rdi + rcx]
    mulsd   xmm4, xmm3
    addsd   xmm4, qword ptr [rdi + rcx]
    movsd   qword ptr [rdx + rcx], xmm4
    inc     eax
    jmp     .Lefci_loop
.Lefci_done:
    movsd   xmm4, qword ptr [rip + ef_near_eps]
    movsd   qword ptr [rdx + 40], xmm4
    ret
.size ef_clip_interp, . - ef_clip_interp

.align 8
ef_8_d: .double 8.0

# ---------------------------------------------------------------------------
# ef_raster_tri(rdi=p0, rsi=p1, rdx=p2, rcx=fb, r8d=w, r9d=h, xmm0=I2)
# Projected vertex = 40 bytes: sx,sy,invz,u,v (5 doubles).
# Adds texRGB * I2 (rounded, clamped) into framebuffer pixels.
# ---------------------------------------------------------------------------
.equ ERT_I2, 0
.equ ERT_BX0, 16
.equ ERT_BX1, 20
.equ ERT_BY0, 24
.equ ERT_BY1, 28
.equ ERT_X, 32
.equ ERT_Y, 36
.equ ERT_PX, 40
.equ ERT_PY, 48
.equ ERT_ROWBYTES, 56
.equ ERT_FRAME, 72                  # after 6 pushes? see prologue

.type ef_raster_tri, @function
ef_raster_tri:
    test    rdi, rdi
    jz      .Lert_bad_direct
    test    rsi, rsi
    jz      .Lert_bad_direct
    test    rdx, rdx
    jz      .Lert_bad_direct
    test    rcx, rcx
    jz      .Lert_bad_direct
    test    r8d, r8d
    jle     .Lert_bad_direct
    test    r9d, r9d
    jle     .Lert_bad_direct
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 80                 # 6 pushes -> rsp%16=8; 80 -> 8? 80%16=0 -> still 8
    # no calls inside, alignment irrelevant; keep frame offsets
    mov     rbx, rdi                # p0
    mov     rbp, rsi                # p1
    mov     r15, rdx                # p2
    mov     r12, rcx                # fb
    mov     r13d, r8d               # w
    mov     r14d, r9d               # h
    movsd   qword ptr [rsp + ERT_I2], xmm0
    # area = (x1-x0)*(y2-y0) - (y1-y0)*(x2-x0)
    movsd   xmm1, qword ptr [rbp + 0]
    subsd   xmm1, qword ptr [rbx + 0]       # x1-x0
    movsd   xmm2, qword ptr [r15 + 8]
    subsd   xmm2, qword ptr [rbx + 8]       # y2-y0
    mulsd   xmm1, xmm2
    movsd   xmm3, qword ptr [rbp + 8]
    subsd   xmm3, qword ptr [rbx + 8]       # y1-y0
    movsd   xmm4, qword ptr [r15 + 0]
    subsd   xmm4, qword ptr [rbx + 0]       # x2-x0
    mulsd   xmm3, xmm4
    subsd   xmm1, xmm3                      # area
    movsd   xmm0, xmm1
    andpd   xmm0, xmmword ptr [rip + ef_abs_mask]
    ucomisd xmm0, qword ptr [rip + ef_1e12_d]
    jbe     .Lert_done
    ucomisd xmm1, qword ptr [rip + ef_zero_d]
    ja      .Lert_area_pos
    # negative area: swap p1/p2 and negate area
    mov     rax, rbp
    mov     rbp, r15
    mov     r15, rax
    xorpd   xmm1, xmmword ptr [rip + ef_sign_mask]
.Lert_area_pos:
    # bounding box min/max
    movsd   xmm2, qword ptr [rbx + 0]
    movsd   xmm3, qword ptr [rbp + 0]
    minsd   xmm2, xmm3
    movsd   xmm3, qword ptr [r15 + 0]
    minsd   xmm2, xmm3                      # minx
    movsd   xmm4, qword ptr [rbx + 0]
    movsd   xmm3, qword ptr [rbp + 0]
    maxsd   xmm4, xmm3
    movsd   xmm3, qword ptr [r15 + 0]
    maxsd   xmm4, xmm3                      # maxx
    roundsd xmm2, xmm2, 1                   # floor(minx)
    roundsd xmm4, xmm4, 2                   # ceil(maxx)
    cvttsd2si eax, xmm2
    cvttsd2si ecx, xmm4
    test    eax, eax
    jns     .Lert_x0ok
    xor     eax, eax
.Lert_x0ok:
    cmp     eax, r13d
    jle     .Lert_x0in
    mov     eax, r13d
.Lert_x0in:
    test    ecx, ecx
    jns     .Lert_x1ok
    xor     ecx, ecx
.Lert_x1ok:
    cmp     ecx, r13d
    jle     .Lert_x1in
    mov     ecx, r13d
.Lert_x1in:
    mov     dword ptr [rsp + ERT_BX0], eax
    mov     dword ptr [rsp + ERT_BX1], ecx
    cmp     eax, ecx
    jge     .Lert_done
    # y bounds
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
    jns     .Lert_y0ok
    xor     eax, eax
.Lert_y0ok:
    cmp     eax, r14d
    jle     .Lert_y0in
    mov     eax, r14d
.Lert_y0in:
    test    ecx, ecx
    jns     .Lert_y1ok
    xor     ecx, ecx
.Lert_y1ok:
    cmp     ecx, r14d
    jle     .Lert_y1in
    mov     ecx, r14d
.Lert_y1in:
    mov     dword ptr [rsp + ERT_BY0], eax
    mov     dword ptr [rsp + ERT_BY1], ecx
    cmp     eax, ecx
    jge     .Lert_done
    # row bytes = w*4
    mov     eax, r13d
    shl     eax, 2
    mov     dword ptr [rsp + ERT_ROWBYTES], eax
    mov     eax, dword ptr [rsp + ERT_BY0]
    mov     dword ptr [rsp + ERT_Y], eax
.Lert_row:
    mov     eax, dword ptr [rsp + ERT_Y]
    cmp     eax, dword ptr [rsp + ERT_BY1]
    jge     .Lert_done
    cvtsi2sd xmm6, eax
    addsd   xmm6, qword ptr [rip + ef_half_d]     # py = y+0.5
    movsd   qword ptr [rsp + ERT_PY], xmm6
    mov     eax, dword ptr [rsp + ERT_BX0]
    mov     dword ptr [rsp + ERT_X], eax
.Lert_col:
    mov     eax, dword ptr [rsp + ERT_X]
    cmp     eax, dword ptr [rsp + ERT_BX1]
    jge     .Lert_next_row
    cvtsi2sd xmm5, eax
    addsd   xmm5, qword ptr [rip + ef_half_d]     # px = x+0.5
    movsd   qword ptr [rsp + ERT_PX], xmm5
    # e0 = edge(p1,p2): (x2-x1)*(py-y1) - (y2-y1)*(px-x1)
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
    subsd   xmm0, xmm2                      # e0
    movsd   qword ptr [rsp + 64], xmm0
    # e0 sign / top-left test: a=p1,b=p2
    ucomisd xmm0, qword ptr [rip + ef_zero_d]
    ja      .Lert_e0_ok
    jb      .Lert_next_col
    jp      .Lert_next_col
    # e0 == 0: top-left if dy>0 or (dy==0 && dx>0)
    movsd   xmm1, qword ptr [r15 + 8]
    subsd   xmm1, qword ptr [rbp + 8]
    ucomisd xmm1, qword ptr [rip + ef_zero_d]
    ja      .Lert_e0_ok
    jb      .Lert_next_col
    movsd   xmm2, qword ptr [r15 + 0]
    subsd   xmm2, qword ptr [rbp + 0]
    ucomisd xmm2, qword ptr [rip + ef_zero_d]
    jbe     .Lert_next_col
.Lert_e0_ok:
    # e1 = edge(p2,p0)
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
    subsd   xmm0, xmm2                      # e1
    movsd   qword ptr [rsp + 72], xmm0
    ucomisd xmm0, qword ptr [rip + ef_zero_d]
    ja      .Lert_e1_ok
    jb      .Lert_next_col
    jp      .Lert_next_col
    movsd   xmm1, qword ptr [rbx + 8]
    subsd   xmm1, qword ptr [r15 + 8]
    ucomisd xmm1, qword ptr [rip + ef_zero_d]
    ja      .Lert_e1_ok
    jb      .Lert_next_col
    movsd   xmm2, qword ptr [rbx + 0]
    subsd   xmm2, qword ptr [r15 + 0]
    ucomisd xmm2, qword ptr [rip + ef_zero_d]
    jbe     .Lert_next_col
.Lert_e1_ok:
    # e2 = edge(p0,p1)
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
    subsd   xmm0, xmm2                      # e2
    ucomisd xmm0, qword ptr [rip + ef_zero_d]
    ja      .Lert_e2_ok
    jb      .Lert_next_col
    jp      .Lert_next_col
    movsd   xmm1, qword ptr [rbp + 8]
    subsd   xmm1, qword ptr [rbx + 8]
    ucomisd xmm1, qword ptr [rip + ef_zero_d]
    ja      .Lert_e2_ok
    jb      .Lert_next_col
    movsd   xmm2, qword ptr [rbp + 0]
    subsd   xmm2, qword ptr [rbx + 0]
    ucomisd xmm2, qword ptr [rip + ef_zero_d]
    jbe     .Lert_next_col
.Lert_e2_ok:
    # e0 in xmm4, e1 in xmm5, e2 in xmm6 (e2 is in xmm0 now)
    movsd   xmm4, qword ptr [rsp + 64]
    movsd   xmm5, qword ptr [rsp + 72]
    movsd   xmm6, xmm0
    # iz = e0*iz0 + e1*iz1 + e2*iz2
    movsd   xmm1, qword ptr [rbx + 16]
    mulsd   xmm1, xmm4
    movsd   xmm2, qword ptr [rbp + 16]
    mulsd   xmm2, xmm5
    addsd   xmm1, xmm2
    movsd   xmm2, qword ptr [r15 + 16]
    mulsd   xmm2, xmm6
    addsd   xmm1, xmm2                      # iz (area-scaled)
    # u_num = sum e_i * u_i * iz_i
    movsd   xmm2, qword ptr [rbx + 24]
    mulsd   xmm2, qword ptr [rbx + 16]
    mulsd   xmm2, xmm4
    movsd   xmm3, qword ptr [rbp + 24]
    mulsd   xmm3, qword ptr [rbp + 16]
    mulsd   xmm3, xmm5
    addsd   xmm2, xmm3
    movsd   xmm3, qword ptr [r15 + 24]
    mulsd   xmm3, qword ptr [r15 + 16]
    mulsd   xmm3, xmm6
    addsd   xmm2, xmm3
    divsd   xmm2, xmm1                      # u
    # v_num
    movsd   xmm3, qword ptr [rbx + 32]
    mulsd   xmm3, qword ptr [rbx + 16]
    mulsd   xmm3, xmm4
    movsd   xmm7, qword ptr [rbp + 32]
    mulsd   xmm7, qword ptr [rbp + 16]
    mulsd   xmm7, xmm5
    addsd   xmm3, xmm7
    movsd   xmm7, qword ptr [r15 + 32]
    mulsd   xmm7, qword ptr [r15 + 16]
    mulsd   xmm7, xmm6
    addsd   xmm3, xmm7
    divsd   xmm3, xmm1                      # v
    # clamp u,v to [0,1]
    maxsd   xmm2, qword ptr [rip + ef_zero_d]
    minsd   xmm2, qword ptr [rip + ef_one_d]
    maxsd   xmm3, qword ptr [rip + ef_zero_d]
    minsd   xmm3, qword ptr [rip + ef_one_d]
    # iu = min(63, trunc(u*64)); iv likewise
    mulsd   xmm2, qword ptr [rip + ef_64_d]
    mulsd   xmm3, qword ptr [rip + ef_64_d]
    cvttsd2si eax, xmm2
    cmp     eax, 63
    jle     .Lert_iu_ok
    mov     eax, 63
.Lert_iu_ok:
    cvttsd2si ecx, xmm3
    cmp     ecx, 63
    jle     .Lert_iv_ok
    mov     ecx, 63
.Lert_iv_ok:
    shl     ecx, 6
    add     ecx, eax
    lea     rdx, [rip + vef_indices]
    movzx   eax, byte ptr [rdx + rcx]
    lea     rdx, [rip + vef_palette]
    lea     rdx, [rdx + rax * 2]
    add     rdx, rax                        # palette + idx*3
    movzx   r8d, byte ptr [rdx]             # R
    movzx   r9d, byte ptr [rdx + 1]         # G
    movzx   r10d, byte ptr [rdx + 2]        # B
    movsd   xmm7, qword ptr [rsp + ERT_I2]
    cvtsi2sd xmm0, r8d
    mulsd   xmm0, xmm7
    addsd   xmm0, qword ptr [rip + ef_half_d]
    cvttsd2si r8d, xmm0
    cvtsi2sd xmm0, r9d
    mulsd   xmm0, xmm7
    addsd   xmm0, qword ptr [rip + ef_half_d]
    cvttsd2si r9d, xmm0
    cvtsi2sd xmm0, r10d
    mulsd   xmm0, xmm7
    addsd   xmm0, qword ptr [rip + ef_half_d]
    cvttsd2si r10d, xmm0
    # framebuffer pointer = fb + y*rowbytes + x*4
    mov     eax, dword ptr [rsp + ERT_Y]
    imul    eax, dword ptr [rsp + ERT_ROWBYTES]
    mov     ecx, dword ptr [rsp + ERT_X]
    lea     eax, [eax + ecx * 4]
    movsxd  rax, eax
    lea     rdi, [r12 + rax]
    mov     eax, dword ptr [rdi]
    mov     r11d, eax
    and     r11d, 0xff000000
    mov     ecx, eax
    shr     ecx, 16
    and     ecx, 255
    add     ecx, r8d
    cmp     ecx, 255
    jle     .Lert_r_ok
    mov     ecx, 255
.Lert_r_ok:
    shl     ecx, 16
    or      r11d, ecx
    mov     ecx, eax
    shr     ecx, 8
    and     ecx, 255
    add     ecx, r9d
    cmp     ecx, 255
    jle     .Lert_g_ok
    mov     ecx, 255
.Lert_g_ok:
    shl     ecx, 8
    or      r11d, ecx
    mov     ecx, eax
    and     ecx, 255
    add     ecx, r10d
    cmp     ecx, 255
    jle     .Lert_b_ok
    mov     ecx, 255
.Lert_b_ok:
    or      r11d, ecx
    mov     dword ptr [rdi], r11d
.Lert_next_col:
    inc     dword ptr [rsp + ERT_X]
    jmp     .Lert_col
.Lert_next_row:
    inc     dword ptr [rsp + ERT_Y]
    jmp     .Lert_row
.Lert_done:
    add     rsp, 80
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lert_bad_direct:
    xor     eax, eax
    ret
.size ef_raster_tri, . - ef_raster_tri

# ---------------------------------------------------------------------------
# end_flash_render(rdi=cam, rsi=fb, edx=w, ecx=h,
#                  xmm0=intensity, xmm1=xAngle deg, xmm2=yAngle deg)
#   -> eax 1 processed/drawn, 0 invalid or intensity <= 1e-5 or fully behind
# ---------------------------------------------------------------------------
.equ EFR_V, 0                # 4 vertices * 48 = 192
.equ EFR_CV, 192             # 8 vertices * 48 = 384 (->576)
.equ EFR_PV, 576             # 8 projected * 40 = 320 (->896)
.equ EFR_I2, 896             # double
.equ EFR_TMP, 904            # 128 bytes (->1032)
.equ EFR_FRAME, 1040         # 1040 % 16 == 0

# TMP slots
.equ EFT_SINX, 0
.equ EFT_COSX, 8
.equ EFT_SINY, 16
.equ EFT_COSY, 24
.equ EFT_THETAX, 32
.equ EFT_THETAY, 40
.equ EFT_TAN, 48
.equ EFT_ATAN, 56
.equ EFT_HALFW, 64
.equ EFT_HALFH, 72

.global end_flash_render
.type end_flash_render, @function
end_flash_render:
    test    rdi, rdi
    jz      .Lefr_bad_direct
    test    rsi, rsi
    jz      .Lefr_bad_direct
    test    edx, edx
    jle     .Lefr_bad_direct
    test    ecx, ecx
    jle     .Lefr_bad_direct
    ucomisd xmm0, xmm0
    jp      .Lefr_bad_direct
    ucomisd xmm0, qword ptr [rip + ef_eps_d]
    jbe     .Lefr_bad_direct
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, EFR_FRAME
    mov     r12, rdi                    # cam
    mov     r13, rsi                    # fb
    mov     r14d, edx                   # w
    mov     r15d, ecx                   # h
    # I2 = intensity * intensity
    movsd   xmm3, xmm0
    mulsd   xmm3, xmm3
    movsd   qword ptr [rsp + EFR_I2], xmm3
    # thetaX = (-90 - xAngle) * rad; thetaY = (180 - yAngle) * rad
    movsd   xmm3, qword ptr [rip + ef_neg90_d]
    subsd   xmm3, xmm1
    mulsd   xmm3, qword ptr [rip + ef_deg2rad]
    movsd   qword ptr [rsp + EFR_TMP + EFT_THETAX], xmm3
    movsd   xmm3, qword ptr [rip + ef_180_d]
    subsd   xmm3, xmm2
    mulsd   xmm3, qword ptr [rip + ef_deg2rad]
    movsd   qword ptr [rsp + EFR_TMP + EFT_THETAY], xmm3
    movsd   xmm0, qword ptr [rsp + EFR_TMP + EFT_THETAX]
    call    mth_sin
    cvtss2sd xmm0, xmm0
    movsd   qword ptr [rsp + EFR_TMP + EFT_SINX], xmm0
    movsd   xmm0, qword ptr [rsp + EFR_TMP + EFT_THETAX]
    call    mth_cos
    cvtss2sd xmm0, xmm0
    movsd   qword ptr [rsp + EFR_TMP + EFT_COSX], xmm0
    movsd   xmm0, qword ptr [rsp + EFR_TMP + EFT_THETAY]
    call    mth_sin
    cvtss2sd xmm0, xmm0
    movsd   qword ptr [rsp + EFR_TMP + EFT_SINY], xmm0
    movsd   xmm0, qword ptr [rsp + EFR_TMP + EFT_THETAY]
    call    mth_cos
    cvtss2sd xmm0, xmm0
    movsd   qword ptr [rsp + EFR_TMP + EFT_COSY], xmm0
    # 4 corners local (-1,-1),(1,-1),(1,1),(-1,1)
    xor     ebx, ebx
.Lefr_corner_loop:
    lea     rax, [rip + ef_corner_lx]
    movsd   xmm0, qword ptr [rax + rbx * 8]          # lx
    lea     rax, [rip + ef_corner_lz]
    movsd   xmm1, qword ptr [rax + rbx * 8]          # lz
    # z1 = lz*cosX; y1 = -lz*sinX
    movsd   xmm2, xmm1
    mulsd   xmm2, qword ptr [rsp + EFR_TMP + EFT_COSX]   # z1
    movsd   xmm3, xmm1
    mulsd   xmm3, qword ptr [rsp + EFR_TMP + EFT_SINX]
    xorpd   xmm3, xmmword ptr [rip + ef_sign_mask]        # y1
    # x2 = cosY*lx + sinY*z1
    movsd   xmm4, xmm0
    mulsd   xmm4, qword ptr [rsp + EFR_TMP + EFT_COSY]
    movsd   xmm5, xmm2
    mulsd   xmm5, qword ptr [rsp + EFR_TMP + EFT_SINY]
    addsd   xmm4, xmm5
    # z2 = -sinY*lx + cosY*z1
    movsd   xmm5, xmm0
    mulsd   xmm5, qword ptr [rsp + EFR_TMP + EFT_SINY]
    xorpd   xmm5, xmmword ptr [rip + ef_sign_mask]
    movsd   xmm6, xmm2
    mulsd   xmm6, qword ptr [rsp + EFR_TMP + EFT_COSY]
    addsd   xmm5, xmm6
    # world = scale 60, translate y+100
    mulsd   xmm4, qword ptr [rip + ef_60_d]          # wx
    mulsd   xmm3, qword ptr [rip + ef_60_d]
    addsd   xmm3, qword ptr [rip + ef_100_d]         # wy
    mulsd   xmm5, qword ptr [rip + ef_60_d]          # wz
    # destination vertex at EFR_V + i*48
    imul    rcx, rbx, 48
    lea     rdi, [rsp + rcx + EFR_V]
    movsd   qword ptr [rdi + 0], xmm4
    movsd   qword ptr [rdi + 8], xmm3
    movsd   qword ptr [rdi + 16], xmm5
    # u = lx*0.5 + 0.5, v = lz*0.5 + 0.5
    mulsd   xmm0, qword ptr [rip + ef_half_d]
    addsd   xmm0, qword ptr [rip + ef_half_d]
    movsd   qword ptr [rdi + 24], xmm0
    mulsd   xmm1, qword ptr [rip + ef_half_d]
    addsd   xmm1, qword ptr [rip + ef_half_d]
    movsd   qword ptr [rdi + 32], xmm1
    # zcam = wx*fx + wy*fy + wz*fz (cam +464/472/480)
    movsd   xmm6, xmm4
    mulsd   xmm6, qword ptr [r12 + 464]
    movsd   xmm7, xmm3
    mulsd   xmm7, qword ptr [r12 + 472]
    addsd   xmm6, xmm7
    movsd   xmm7, xmm5
    mulsd   xmm7, qword ptr [r12 + 480]
    addsd   xmm6, xmm7
    movsd   qword ptr [rdi + 40], xmm6
    inc     ebx
    cmp     ebx, 4
    jl      .Lefr_corner_loop
    # inside mask of 4 corners
    xor     r8d, r8d                    # inside count
    xor     r9d, r9d                    # inside mask bits
    xor     ebx, ebx
.Lefr_in_loop:
    imul    rcx, rbx, 48
    movsd   xmm0, qword ptr [rsp + rcx + EFR_V + 40]
    ucomisd xmm0, qword ptr [rip + ef_near_eps]
    jb      .Lefr_in_next
    bts     r9d, ebx
    inc     r8d
.Lefr_in_next:
    inc     ebx
    cmp     ebx, 4
    jl      .Lefr_in_loop
    test    r8d, r8d
    jz      .Lefr_zero
    cmp     r8d, 4
    jne     .Lefr_clip
    # all inside: copy 4 vertices EFR_V -> EFR_CV
    mov     r10d, 4
    jmp     .Lefr_copy_direct
.Lefr_clip:
    # Sutherland-Hodgman against zcam >= near_eps
    xor     r8d, r8d                    # nout
    mov     ebx, 3                      # prev = 3
    xor     r9d, r9d                    # cur = 0..3
.Lefr_clip_loop:
    # inPrev = bit ebx of mask? mask not saved after loop; recompute z
    imul    rcx, rbx, 48
    movsd   xmm0, qword ptr [rsp + rcx + EFR_V + 40]
    ucomisd xmm0, qword ptr [rip + ef_near_eps]
    setae   r10b                        # inPrev
    imul    rcx, r9, 48
    movsd   xmm1, qword ptr [rsp + rcx + EFR_V + 40]
    ucomisd xmm1, qword ptr [rip + ef_near_eps]
    setae   r11b                        # inCur
    test    r11b, r11b
    jz      .Lefr_clip_cur_out
    # cur in
    test    r10b, r10b
    jnz     .Lefr_clip_emit_cur
    # prev out, cur in: emit intersection(prev,cur)
    imul    rax, rbx, 48
    lea     rdi, [rsp + rax + EFR_V]
    imul    rax, r9, 48
    lea     rsi, [rsp + rax + EFR_V]
    imul    rax, r8, 48
    lea     rdx, [rsp + rax + EFR_CV]
    call    ef_clip_interp
    inc     r8d
.Lefr_clip_emit_cur:
    imul    rax, r9, 48
    lea     rdi, [rsp + rax + EFR_V]
    imul    rax, r8, 48
    lea     rsi, [rsp + rax + EFR_CV]
    call    ef_copy_vertex
    inc     r8d
    jmp     .Lefr_clip_next
.Lefr_clip_cur_out:
    test    r10b, r10b
    jz      .Lefr_clip_next
    # prev in, cur out: emit intersection(prev,cur)
    imul    rax, rbx, 48
    lea     rdi, [rsp + rax + EFR_V]
    imul    rax, r9, 48
    lea     rsi, [rsp + rax + EFR_V]
    imul    rax, r8, 48
    lea     rdx, [rsp + rax + EFR_CV]
    call    ef_clip_interp
    inc     r8d
.Lefr_clip_next:
    mov     ebx, r9d
    inc     r9d
    cmp     r9d, 4
    jl      .Lefr_clip_loop
    mov     r10d, r8d                   # vertex count
    cmp     r10d, 3
    jl      .Lefr_zero
    jmp     .Lefr_have_verts
.Lefr_copy_direct:
    xor     ebx, ebx
.Lefr_copy_direct_loop:
    imul    rax, rbx, 48
    lea     rdi, [rsp + rax + EFR_V]
    lea     rsi, [rsp + rax + EFR_CV]
    call    ef_copy_vertex
    inc     ebx
    cmp     ebx, 4
    jl      .Lefr_copy_direct_loop
.Lefr_have_verts:
    # save vertex count at TMP+80
    mov     dword ptr [rsp + EFR_TMP + 80], r10d
    # tan35, atan = tan * w/h, half_w = w/2, half_h = h/2
    movsd   xmm0, qword ptr [rip + ef_tan35]
    movsd   qword ptr [rsp + EFR_TMP + EFT_TAN], xmm0
    cvtsi2sd xmm1, r14d
    cvtsi2sd xmm2, r15d
    divsd   xmm1, xmm2
    mulsd   xmm0, xmm1
    movsd   qword ptr [rsp + EFR_TMP + EFT_ATAN], xmm0
    cvtsi2sd xmm1, r14d
    mulsd   xmm1, qword ptr [rip + ef_half_d]
    movsd   qword ptr [rsp + EFR_TMP + EFT_HALFW], xmm1
    cvtsi2sd xmm1, r15d
    mulsd   xmm1, qword ptr [rip + ef_half_d]
    movsd   qword ptr [rsp + EFR_TMP + EFT_HALFH], xmm1
    # project clipped vertices EFR_CV -> EFR_PV
    xor     ebx, ebx
.Lefr_proj_loop:
    cmp     ebx, r10d
    jge     .Lefr_proj_done
    imul    rax, rbx, 48
    lea     rsi, [rsp + rax + EFR_CV]
    movsd   xmm0, qword ptr [rsi + 0]       # x
    movsd   xmm1, qword ptr [rsi + 8]       # y
    movsd   xmm2, qword ptr [rsi + 16]      # z
    movsd   xmm3, qword ptr [rsi + 40]      # cz
    # cx = x*rx + y*ry + z*rz
    movsd   xmm4, xmm0
    mulsd   xmm4, qword ptr [r12 + 488]
    movsd   xmm5, xmm1
    mulsd   xmm5, qword ptr [r12 + 496]
    addsd   xmm4, xmm5
    movsd   xmm5, xmm2
    mulsd   xmm5, qword ptr [r12 + 504]
    addsd   xmm4, xmm5
    # cy = x*ux + y*uy + z*uz
    movsd   xmm5, xmm0
    mulsd   xmm5, qword ptr [r12 + 512]
    movsd   xmm6, xmm1
    mulsd   xmm6, qword ptr [r12 + 520]
    addsd   xmm5, xmm6
    movsd   xmm6, xmm2
    mulsd   xmm6, qword ptr [r12 + 528]
    addsd   xmm5, xmm6
    # ndcX = cx / cz / atan ; ndcY = cy / cz / tan
    divsd   xmm4, xmm3
    divsd   xmm4, qword ptr [rsp + EFR_TMP + EFT_ATAN]
    divsd   xmm5, xmm3
    divsd   xmm5, qword ptr [rsp + EFR_TMP + EFT_TAN]
    # sx = (ndcX + 1) * half_w
    addsd   xmm4, qword ptr [rip + ef_one_d]
    mulsd   xmm4, qword ptr [rsp + EFR_TMP + EFT_HALFW]
    # sy = (1 - ndcY) * half_h
    movsd   xmm0, qword ptr [rip + ef_one_d]
    subsd   xmm0, xmm5
    mulsd   xmm0, qword ptr [rsp + EFR_TMP + EFT_HALFH]
    # invz = 1/cz
    movsd   xmm1, qword ptr [rip + ef_one_d]
    divsd   xmm1, xmm3
    imul    rax, rbx, 40
    lea     rdi, [rsp + rax + EFR_PV]
    movsd   qword ptr [rdi + 0], xmm4
    movsd   qword ptr [rdi + 8], xmm0
    movsd   qword ptr [rdi + 16], xmm1
    movsd   xmm2, qword ptr [rsi + 24]
    movsd   qword ptr [rdi + 24], xmm2
    movsd   xmm2, qword ptr [rsi + 32]
    movsd   qword ptr [rdi + 32], xmm2
    inc     ebx
    jmp     .Lefr_proj_loop
.Lefr_proj_done:
    # fan triangles (0, i, i+1)
    mov     eax, dword ptr [rsp + EFR_TMP + 80]
    mov     dword ptr [rsp + EFR_TMP + 84], eax
    mov     ebx, 1
.Lefr_tri_loop:
    mov     eax, dword ptr [rsp + EFR_TMP + 84]
    dec     eax
    cmp     ebx, eax
    jge     .Lefr_success
    lea     rdi, [rsp + EFR_PV]
    imul    rax, rbx, 40
    lea     rsi, [rsp + rax + EFR_PV]
    lea     rdx, [rsp + rax + EFR_PV + 40]
    mov     rcx, r13
    mov     r8d, r14d
    mov     r9d, r15d
    movsd   xmm0, qword ptr [rsp + EFR_I2]
    call    ef_raster_tri
    inc     ebx
    jmp     .Lefr_tri_loop
.Lefr_success:
    mov     eax, 1
    add     rsp, EFR_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lefr_zero:
    xor     eax, eax
    add     rsp, EFR_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lefr_bad_direct:
    xor     eax, eax
    ret
.size end_flash_render, . - end_flash_render

# ---------------------------------------------------------------------------
# end_flash_render_state(rdi=cam, rsi=fb, edx=w, ecx=h, r8=state,
#                        xmm0=partialTicks double) -> eax 1/0
# ---------------------------------------------------------------------------
.global end_flash_render_state
.type end_flash_render_state, @function
end_flash_render_state:
    test    r8, r8
    jz      .Lefrs_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 48
    mov     r12, rdi                    # cam
    mov     r13, rsi                    # fb
    mov     r14d, edx                   # w
    mov     r15d, ecx                   # h
    mov     rbx, r8                     # state
    movsd   qword ptr [rsp + 0], xmm0   # partial
    mov     rdi, rbx
    call    end_flash_state_get_intensity
    movsd   qword ptr [rsp + 8], xmm0   # intensity
    mov     rdi, rbx
    call    end_flash_state_get_x_angle
    movsd   qword ptr [rsp + 16], xmm0
    mov     rdi, rbx
    call    end_flash_state_get_y_angle
    movsd   xmm2, xmm0
    movsd   xmm0, qword ptr [rsp + 8]
    movsd   xmm1, qword ptr [rsp + 16]
    mov     rdi, r12
    mov     rsi, r13
    mov     edx, r14d
    mov     ecx, r15d
    add     rsp, 48
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    jmp     end_flash_render
.Lefrs_bad:
    xor     eax, eax
    ret
.size end_flash_render_state, . - end_flash_render_state

# ---------------------------------------------------------------------------
# end_flash_render_global(rdi=cam, rsi=fb, edx=w, ecx=h) -> eax 1/0
# Renders the global EndFlashState at partialTicks=1.0 (the frame after tick).
# ---------------------------------------------------------------------------
.global end_flash_render_global
.type end_flash_render_global, @function
end_flash_render_global:
    test    rdi, rdi
    jz      .Lefrg_bad
    test    rsi, rsi
    jz      .Lefrg_bad
    test    edx, edx
    jle     .Lefrg_bad
    test    ecx, ecx
    jle     .Lefrg_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 24
    mov     r12, rdi
    mov     r13, rsi
    mov     r14d, edx
    mov     ebx, ecx
    movsd   xmm0, qword ptr [rip + ef_one_d]
    call    end_flash_global_get_intensity
    movsd   qword ptr [rsp + 0], xmm0
    call    end_flash_global_get_x_angle
    movsd   qword ptr [rsp + 8], xmm0
    call    end_flash_global_get_y_angle
    movsd   xmm2, xmm0
    movsd   xmm0, qword ptr [rsp + 0]
    movsd   xmm1, qword ptr [rsp + 8]
    mov     rdi, r12
    mov     rsi, r13
    mov     edx, r14d
    mov     ecx, ebx
    add     rsp, 24
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    jmp     end_flash_render
.Lefrg_bad:
    xor     eax, eax
    ret
.size end_flash_render_global, . - end_flash_render_global

.section .note.GNU-stack,"",@progbits
