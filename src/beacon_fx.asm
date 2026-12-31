.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 55 - 信标效果接线：beacon 槽位 -> 药水效果 -> 粒子束
#
# Beacon effect ids (beacon.asm / beacon_tier.asm):
#   1 speed, 2 haste, 3 resistance, 4 jump_boost, 5 strength, 6 regeneration
# Potion table ids (potion.asm):
#   0 speed, 2 haste, 10 resistance, 7 jump_boost, 4 strength, 9 regeneration
#
# API:
#   beacon_effect_to_potion(edi=effect 1..6) -> eax potion id or -1
#   beacon_fx_apply(rdi=player, rsi=beacon, rdx=potionTable, ecx=duration)
#       -> eax primary effect id applied (1..6), 0 if beacon inactive/no
#          primary, -1 invalid args. Tier 4 applies secondary at amplifier 0;
#          primary amplifier is 1 for tier 4, else 0.
#   beacon_fx_particles(rdi=particleSys, esi=count 1..16,
#                       xmm0=x, xmm1=y, xmm2=z) -> eax spawned count or -1
#   beacon_fx_tick(rdi=player, rsi=beacon, rdx=potionTable,
#                  rcx=particleSys, r8=xyz_ptr(3 doubles), r9d=duration)
#       -> eax primary effect applied, or 0/-1; also spawns 4 beam particles.
# ---------------------------------------------------------------------------

.section .rodata
.align 8
bfx_dx:    .double 0.05
bfx_dy:    .double 0.4
bfx_z:     .double 0.0
bfx_vx:    .double 0.01
bfx_vy:    .double 0.3
bfx_vz:    .double -0.02
bfx_xoff:  .double -0.15
bfx_yoff:  .double 2.0

.section .text

.global beacon_effect_to_potion
.type beacon_effect_to_potion, @function
beacon_effect_to_potion:
    cmp     edi, 1
    je      .Lbfp_speed
    cmp     edi, 2
    je      .Lbfp_haste
    cmp     edi, 3
    je      .Lbfp_res
    cmp     edi, 4
    je      .Lbfp_jump
    cmp     edi, 5
    je      .Lbfp_str
    cmp     edi, 6
    je      .Lbfp_regen
    mov     eax, -1
    ret
.Lbfp_speed:
    xor     eax, eax
    ret
.Lbfp_haste:
    mov     eax, 2
    ret
.Lbfp_res:
    mov     eax, 10
    ret
.Lbfp_jump:
    mov     eax, 7
    ret
.Lbfp_str:
    mov     eax, 4
    ret
.Lbfp_regen:
    mov     eax, 9
    ret

# ---------------------------------------------------------------------------
.global beacon_fx_apply
.type beacon_fx_apply, @function
beacon_fx_apply:
    # rdi=player, rsi=beacon, rdx=potionTable, ecx=duration
    test    rdi, rdi
    jz      .Lbfa_bad
    test    rsi, rsi
    jz      .Lbfa_bad
    test    rdx, rdx
    jz      .Lbfa_bad
    test    ecx, ecx
    jle     .Lbfa_bad
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    mov     r12, rdi                    # player
    mov     r13, rsi                    # beacon
    mov     r14, rdx                    # potions
    mov     r15d, ecx                   # duration
    mov     rdi, r13
    call    beacon_tier
    test    eax, eax
    jle     .Lbfa_none
    mov     ebx, eax                    # tier 1..4
    mov     rdi, r13
    call    beacon_get_primary
    test    eax, eax
    jle     .Lbfa_none
    mov     ebp, eax                    # primary effect 1..6
    mov     edi, ebp
    call    beacon_effect_to_potion
    test    eax, eax
    js      .Lbfa_none
    mov     dword ptr [rsp + 0], eax    # potion id
    # amplifier = (tier >= 4) ? 1 : 0
    xor     r8d, r8d
    cmp     ebx, 4
    jl      .Lbfa_no_amp
    mov     r8d, 1
.Lbfa_no_amp:
    mov     rdi, r14
    mov     rsi, r12
    mov     edx, dword ptr [rsp + 0]
    mov     ecx, r15d
    call    potion_apply_to_player
    test    eax, eax
    jz      .Lbfa_none
    # secondary effect only at tier 4
    cmp     ebx, 4
    jl      .Lbfa_ok
    mov     rdi, r13
    call    beacon_get_secondary
    test    eax, eax
    jle     .Lbfa_ok
    cmp     eax, ebp
    je      .Lbfa_ok
    mov     edi, eax
    call    beacon_effect_to_potion
    test    eax, eax
    js      .Lbfa_ok
    mov     rdi, r14
    mov     rsi, r12
    mov     edx, eax
    mov     ecx, r15d
    xor     r8d, r8d
    call    potion_apply_to_player
.Lbfa_ok:
    mov     eax, ebp
    jmp     .Lbfa_ret
.Lbfa_none:
    xor     eax, eax
    jmp     .Lbfa_ret
.Lbfa_bad:
    mov     eax, -1
    ret
.Lbfa_ret:
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------------------
.global beacon_fx_particles
.type beacon_fx_particles, @function
beacon_fx_particles:
    # rdi=sys, esi=count 1..16, xmm0=x, xmm1=y, xmm2=z -> eax spawned or -1
    test    rdi, rdi
    jz      .Lbfp_bad
    test    esi, esi
    jle     .Lbfp_bad
    cmp     esi, 16
    jg      .Lbfp_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 48
    mov     rbx, rdi
    mov     r12d, esi
    movsd   qword ptr [rsp + 0], xmm0     # x
    movsd   qword ptr [rsp + 8], xmm1     # y
    movsd   qword ptr [rsp + 16], xmm2    # z
    xor     r13d, r13d                   # i
    xor     r14d, r14d                   # spawned
.Lbfp_loop:
    cmp     r13d, r12d
    jge     .Lbfp_done
    # x + (-0.15 + i*0.05)
    cvtsi2sd xmm0, r13d
    mulsd   xmm0, qword ptr [rip + bfx_dx]
    addsd   xmm0, qword ptr [rip + bfx_xoff]
    addsd   xmm0, qword ptr [rsp + 0]
    # y + 2.0 + i*0.4
    cvtsi2sd xmm1, r13d
    mulsd   xmm1, qword ptr [rip + bfx_dy]
    addsd   xmm1, qword ptr [rip + bfx_yoff]
    addsd   xmm1, qword ptr [rsp + 8]
    movsd   xmm2, qword ptr [rsp + 16]
    movsd   xmm3, qword ptr [rip + bfx_vx]
    movsd   xmm4, qword ptr [rip + bfx_vy]
    movsd   xmm5, qword ptr [rip + bfx_vz]
    mov     rdi, rbx
    mov     esi, 3                       # beam particle type
    lea     edx, [r13d + 20]             # lifetime 20..35
    call    particle_spawn
    test    eax, eax
    js      .Lbfp_next
    inc     r14d
.Lbfp_next:
    inc     r13d
    jmp     .Lbfp_loop
.Lbfp_done:
    mov     eax, r14d
    add     rsp, 48
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lbfp_bad:
    mov     eax, -1
    ret

# ---------------------------------------------------------------------------
.global beacon_fx_tick
.type beacon_fx_tick, @function
beacon_fx_tick:
    # rdi=player, rsi=beacon, rdx=potions, rcx=particles,
    # r8=xyz_ptr(3 doubles), r9d=duration -> eax primary effect or 0/-1
    test    rcx, rcx
    jz      .Lbft_no_part
    test    r8, r8
    jz      .Lbft_no_part
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    mov     r12, rdi
    mov     r13, rsi
    mov     r14, rdx
    mov     r15, rcx
    mov     rbx, r8
    mov     ebp, r9d
    mov     rdi, r12
    mov     rsi, r13
    mov     rdx, r14
    mov     ecx, ebp
    call    beacon_fx_apply
    mov     dword ptr [rsp + 0], eax
    test    eax, eax
    jle     .Lbft_ret
    # spawn 4 beam particles at xyz_ptr
    mov     rdi, r15
    mov     esi, 4
    movsd   xmm0, qword ptr [rbx + 0]
    movsd   xmm1, qword ptr [rbx + 8]
    movsd   xmm2, qword ptr [rbx + 16]
    call    beacon_fx_particles
    mov     eax, dword ptr [rsp + 0]
.Lbft_ret:
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lbft_no_part:
    jmp     beacon_fx_apply

.section .note.GNU-stack,"",@progbits
