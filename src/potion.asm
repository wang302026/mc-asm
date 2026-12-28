.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 - Status effect (potion) table + player application + modifiers
#
# Effect ids (0..27):
#   0 speed            1 slowness          2 haste            3 mining_fatigue
#   4 strength         5 instant_health    6 instant_damage   7 jump_boost
#   8 nausea           9 regeneration      10 resistance      11 fire_resistance
#   12 water_breathing 13 invisibility     14 blindness       15 night_vision
#   16 hunger          17 weakness         18 poison          19 wither
#   20 health_boost    21 absorption       22 saturation      23 glowing
#   24 levitation      25 luck             26 bad_luck        27 slow_falling
#
# Effects table: 8 slots x 16 bytes = 128 bytes
#   +0 id dword (-1 = empty), +4 amplifier dword, +8 duration dword,
#   +12 flags dword (0)
# New effect with same id keeps longest duration and highest amplifier.
#
# Instant effects when applied to a player:
#   instant_health (5): player_heal(player, 4 << amplifier)
#   instant_damage (6): player_damage(player, 6 << amplifier)
# Other effects are stored in the table only. potion_tick decrements stored
# durations and removes expired slots (returns removed count).
#
# Modifiers (simplified scalar factors, not full vanilla attribute math):
#   speed:     base 1 + 0.2*(amp+1); slowness multiplies by
#              max(0, 1 - 0.15*(amp+1))
#   damage:    1 + 0.3*(strength amp+1) - 0.2*(weakness amp+1), clamped >= 0
#   jump:      1 + 0.5*(jump_boost amp+1)
#
# API:
#   potion_table_create() -> Effects*
#   potion_apply(rdi=t, esi=id, edx=duration, ecx=amplifier) -> eax 1/0
#   potion_apply_to_player(rdi=t, rsi=player, edx=id, ecx=duration,
#                          r8d=amplifier) -> eax 1/0
#   potion_has(rdi=t, esi=id) -> eax 0/1
#   potion_amplifier(rdi=t, esi=id) -> eax amp or -1
#   potion_duration(rdi=t, esi=id) -> eax duration or 0
#   potion_remove(rdi=t, esi=id) -> eax 1/0
#   potion_tick(rdi=t) -> eax removed count
#   potion_speed_multiplier(rdi=t) -> xmm0
#   potion_damage_multiplier(rdi=t) -> xmm0
#   potion_jump_multiplier(rdi=t) -> xmm0
#   potion_is_harmful(edi=id) -> eax 0/1
#   potion_name(edi=id) -> rax cstr or 0
#   potion_id_by_name(rdi=name) -> eax id or -1
# ---------------------------------------------------------------------------

.equ PT_SLOTS, 8
.equ PT_SLOT_SIZE, 16
.equ PT_SIZE, 128
.equ PT_ID, 0
.equ PT_AMP, 4
.equ PT_DUR, 8
.equ PT_FLAGS, 12
.equ PT_MAX_ID, 27

.section .rodata
.align 8
pt_one:   .double 1.0
pt_zero:  .double 0.0
pt_p02:   .double 0.2
pt_p015:  .double 0.15
pt_p03:   .double 0.3
pt_p05:   .double 0.5

pt_names:
    .quad pt_n0, pt_n1, pt_n2, pt_n3, pt_n4, pt_n5, pt_n6, pt_n7
    .quad pt_n8, pt_n9, pt_n10, pt_n11, pt_n12, pt_n13, pt_n14, pt_n15
    .quad pt_n16, pt_n17, pt_n18, pt_n19, pt_n20, pt_n21, pt_n22, pt_n23
    .quad pt_n24, pt_n25, pt_n26, pt_n27
pt_n0:  .asciz "speed"
pt_n1:  .asciz "slowness"
pt_n2:  .asciz "haste"
pt_n3:  .asciz "mining_fatigue"
pt_n4:  .asciz "strength"
pt_n5:  .asciz "instant_health"
pt_n6:  .asciz "instant_damage"
pt_n7:  .asciz "jump_boost"
pt_n8:  .asciz "nausea"
pt_n9:  .asciz "regeneration"
pt_n10: .asciz "resistance"
pt_n11: .asciz "fire_resistance"
pt_n12: .asciz "water_breathing"
pt_n13: .asciz "invisibility"
pt_n14: .asciz "blindness"
pt_n15: .asciz "night_vision"
pt_n16: .asciz "hunger"
pt_n17: .asciz "weakness"
pt_n18: .asciz "poison"
pt_n19: .asciz "wither"
pt_n20: .asciz "health_boost"
pt_n21: .asciz "absorption"
pt_n22: .asciz "saturation"
pt_n23: .asciz "glowing"
pt_n24: .asciz "levitation"
pt_n25: .asciz "luck"
pt_n26: .asciz "bad_luck"
pt_n27: .asciz "slow_falling"

.section .text

# ---------------------------------------------------------------
# potion_table_create() -> Effects* (all slots empty, id = -1)
# ---------------------------------------------------------------
.global potion_table_create
.type potion_table_create, @function
potion_table_create:
    push    rbx
    mov     edi, PT_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lptc_ret
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, 0xFF
    mov     edx, PT_SIZE
    call    rt_memset
    mov     rax, rbx
.Lptc_ret:
    pop     rbx
    ret

# ---------------------------------------------------------------
# pt_find(rdi=table, esi=id) -> rax slot ptr or 0
# ---------------------------------------------------------------
.type pt_find, @function
pt_find:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lptf_ret
    xor     ecx, ecx
.Lptf_loop:
    cmp     ecx, PT_SLOTS
    jae     .Lptf_ret
    mov     edx, ecx
    shl     rdx, 4
    add     rdx, rdi
    cmp     dword ptr [rdx + PT_ID], esi
    je      .Lptf_found
    inc     ecx
    jmp     .Lptf_loop
.Lptf_found:
    mov     rax, rdx
.Lptf_ret:
    ret

# ---------------------------------------------------------------
# potion_has(rdi=t, esi=id) -> eax 0/1
# ---------------------------------------------------------------
.global potion_has
.type potion_has, @function
potion_has:
    push    rbx
    call    pt_find
    test    rax, rax
    setne   al
    movzx   eax, al
    pop     rbx
    ret

# ---------------------------------------------------------------
# potion_amplifier(rdi=t, esi=id) -> eax amp or -1
# ---------------------------------------------------------------
.global potion_amplifier
.type potion_amplifier, @function
potion_amplifier:
    push    rbx
    call    pt_find
    test    rax, rax
    jz      .Lpta_none
    mov     eax, dword ptr [rax + PT_AMP]
    pop     rbx
    ret
.Lpta_none:
    mov     eax, -1
    pop     rbx
    ret

# ---------------------------------------------------------------
# potion_duration(rdi=t, esi=id) -> eax duration or 0
# ---------------------------------------------------------------
.global potion_duration
.type potion_duration, @function
potion_duration:
    push    rbx
    call    pt_find
    test    rax, rax
    jz      .Lptd_none
    mov     eax, dword ptr [rax + PT_DUR]
    pop     rbx
    ret
.Lptd_none:
    xor     eax, eax
    pop     rbx
    ret

# ---------------------------------------------------------------
# potion_apply(rdi=t, esi=id, edx=duration, ecx=amplifier) -> 1/0
# ---------------------------------------------------------------
.global potion_apply
.type potion_apply, @function
potion_apply:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    test    rbx, rbx
    jz      .Lptap_fail
    cmp     r12d, PT_MAX_ID
    ja      .Lptap_fail
    test    r13d, r13d
    jle     .Lptap_fail
    cmp     r14d, 255
    ja      .Lptap_fail
    # existing?
    mov     rdi, rbx
    mov     esi, r12d
    call    pt_find
    test    rax, rax
    jz      .Lptap_new
    # keep longer duration, higher amplifier
    cmp     r13d, dword ptr [rax + PT_DUR]
    jle     .Lptap_amp
    mov     dword ptr [rax + PT_DUR], r13d
.Lptap_amp:
    cmp     r14d, dword ptr [rax + PT_AMP]
    jle     .Lptap_ok
    mov     dword ptr [rax + PT_AMP], r14d
.Lptap_ok:
    mov     eax, 1
    jmp     .Lptap_ret
.Lptap_new:
    xor     ecx, ecx
.Lptap_scan:
    cmp     ecx, PT_SLOTS
    jae     .Lptap_fail
    mov     edx, ecx
    shl     rdx, 4
    add     rdx, rbx
    cmp     dword ptr [rdx + PT_ID], -1
    je      .Lptap_store
    inc     ecx
    jmp     .Lptap_scan
.Lptap_store:
    mov     dword ptr [rdx + PT_ID], r12d
    mov     dword ptr [rdx + PT_AMP], r14d
    mov     dword ptr [rdx + PT_DUR], r13d
    mov     dword ptr [rdx + PT_FLAGS], 0
    mov     eax, 1
    jmp     .Lptap_ret
.Lptap_fail:
    xor     eax, eax
.Lptap_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# potion_apply_to_player(rdi=t, rsi=player, edx=id, ecx=duration,
#                        r8d=amplifier) -> eax 1/0
# ---------------------------------------------------------------
.global potion_apply_to_player
.type potion_apply_to_player, @function
potion_apply_to_player:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, edx
    mov     r14d, ecx
    mov     r15d, r8d
    test    rbx, rbx
    jz      .Lptp_fail
    test    r12, r12
    jz      .Lptp_fail
    cmp     r13d, PT_MAX_ID
    ja      .Lptp_fail
    cmp     r13d, 5
    je      .Lptp_heal
    cmp     r13d, 6
    je      .Lptp_harm
    # generic stored effect
    mov     rdi, rbx
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, r15d
    call    potion_apply
    jmp     .Lptp_ret
.Lptp_heal:
    mov     ecx, r15d
    mov     eax, 4
    shl     eax, cl                 # 4 << amplifier
    mov     rdi, r12
    mov     esi, eax
    call    player_heal
    mov     eax, 1
    jmp     .Lptp_ret
.Lptp_harm:
    mov     ecx, r15d
    mov     eax, 6
    shl     eax, cl                 # 6 << amplifier
    mov     rdi, r12
    mov     esi, eax
    call    player_damage
    mov     eax, 1
    jmp     .Lptp_ret
.Lptp_fail:
    xor     eax, eax
.Lptp_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# potion_remove(rdi=t, esi=id) -> eax 1/0
# ---------------------------------------------------------------
.global potion_remove
.type potion_remove, @function
potion_remove:
    push    rbx
    call    pt_find
    test    rax, rax
    jz      .Lptrm_none
    mov     dword ptr [rax + PT_ID], -1
    mov     dword ptr [rax + PT_AMP], 0
    mov     dword ptr [rax + PT_DUR], 0
    mov     dword ptr [rax + PT_FLAGS], 0
    mov     eax, 1
    pop     rbx
    ret
.Lptrm_none:
    xor     eax, eax
    pop     rbx
    ret

# ---------------------------------------------------------------
# potion_tick(rdi=t) -> eax removed count
# ---------------------------------------------------------------
.global potion_tick
.type potion_tick, @function
potion_tick:
    push    rbx
    mov     rbx, rdi
    xor     r8d, r8d
    test    rbx, rbx
    jz      .Lptk_done
    xor     ecx, ecx
.Lptk_loop:
    cmp     ecx, PT_SLOTS
    jae     .Lptk_done
    mov     edx, ecx
    shl     rdx, 4
    add     rdx, rbx
    cmp     dword ptr [rdx + PT_ID], -1
    je      .Lptk_next
    dec     dword ptr [rdx + PT_DUR]
    cmp     dword ptr [rdx + PT_DUR], 0
    jg      .Lptk_next
    mov     dword ptr [rdx + PT_ID], -1
    mov     dword ptr [rdx + PT_AMP], 0
    mov     dword ptr [rdx + PT_DUR], 0
    mov     dword ptr [rdx + PT_FLAGS], 0
    inc     r8d
.Lptk_next:
    inc     ecx
    jmp     .Lptk_loop
.Lptk_done:
    mov     eax, r8d
    pop     rbx
    ret

# ---------------------------------------------------------------
# potion_speed_multiplier(rdi=t) -> xmm0
# ---------------------------------------------------------------
.global potion_speed_multiplier
.type potion_speed_multiplier, @function
potion_speed_multiplier:
    push    rbx
    mov     rbx, rdi
    movsd   xmm1, qword ptr [rip + pt_one]
    test    rbx, rbx
    jz      .Lptsm_done
    # speed id 0
    mov     rdi, rbx
    xor     esi, esi
    call    pt_find
    test    rax, rax
    jz      .Lptsm_slow
    mov     ecx, dword ptr [rax + PT_AMP]
    inc     ecx
    cvtsi2sd xmm2, ecx
    mulsd   xmm2, qword ptr [rip + pt_p02]
    addsd   xmm1, xmm2
.Lptsm_slow:
    mov     rdi, rbx
    mov     esi, 1
    call    pt_find
    test    rax, rax
    jz      .Lptsm_done
    mov     ecx, dword ptr [rax + PT_AMP]
    inc     ecx
    cvtsi2sd xmm2, ecx
    mulsd   xmm2, qword ptr [rip + pt_p015]
    movsd   xmm3, qword ptr [rip + pt_one]
    subsd   xmm3, xmm2
    pxor    xmm4, xmm4
    ucomisd xmm3, xmm4
    jae     .Lptsm_slow_ok
    movapd  xmm3, xmm4
.Lptsm_slow_ok:
    mulsd   xmm1, xmm3
.Lptsm_done:
    movapd  xmm0, xmm1
    pop     rbx
    ret

# ---------------------------------------------------------------
# potion_damage_multiplier(rdi=t) -> xmm0
# ---------------------------------------------------------------
.global potion_damage_multiplier
.type potion_damage_multiplier, @function
potion_damage_multiplier:
    push    rbx
    mov     rbx, rdi
    movsd   xmm1, qword ptr [rip + pt_one]
    test    rbx, rbx
    jz      .Lptdm_done
    mov     rdi, rbx
    mov     esi, 4                 # strength
    call    pt_find
    test    rax, rax
    jz      .Lptdm_weak
    mov     ecx, dword ptr [rax + PT_AMP]
    inc     ecx
    cvtsi2sd xmm2, ecx
    mulsd   xmm2, qword ptr [rip + pt_p03]
    addsd   xmm1, xmm2
.Lptdm_weak:
    mov     rdi, rbx
    mov     esi, 17                # weakness
    call    pt_find
    test    rax, rax
    jz      .Lptdm_done
    mov     ecx, dword ptr [rax + PT_AMP]
    inc     ecx
    cvtsi2sd xmm2, ecx
    mulsd   xmm2, qword ptr [rip + pt_p02]
    subsd   xmm1, xmm2
    pxor    xmm3, xmm3
    ucomisd xmm1, xmm3
    jae     .Lptdm_done
    movapd  xmm1, xmm3
.Lptdm_done:
    movapd  xmm0, xmm1
    pop     rbx
    ret

# ---------------------------------------------------------------
# potion_jump_multiplier(rdi=t) -> xmm0
# ---------------------------------------------------------------
.global potion_jump_multiplier
.type potion_jump_multiplier, @function
potion_jump_multiplier:
    push    rbx
    mov     rbx, rdi
    movsd   xmm1, qword ptr [rip + pt_one]
    test    rbx, rbx
    jz      .Lptjm_done
    mov     rdi, rbx
    mov     esi, 7                 # jump_boost
    call    pt_find
    test    rax, rax
    jz      .Lptjm_done
    mov     ecx, dword ptr [rax + PT_AMP]
    inc     ecx
    cvtsi2sd xmm2, ecx
    mulsd   xmm2, qword ptr [rip + pt_p05]
    addsd   xmm1, xmm2
.Lptjm_done:
    movapd  xmm0, xmm1
    pop     rbx
    ret

# ---------------------------------------------------------------
# potion_is_harmful(edi=id) -> eax 0/1
# harmful: 1 slowness, 3 mining_fatigue, 6 instant_damage, 8 nausea,
#          14 blindness, 16 hunger, 17 weakness, 18 poison, 19 wither,
#          26 bad_luck
# ---------------------------------------------------------------
.global potion_is_harmful
.type potion_is_harmful, @function
potion_is_harmful:
    xor     eax, eax
    cmp     edi, 1
    je      .Lpth_yes
    cmp     edi, 3
    je      .Lpth_yes
    cmp     edi, 6
    je      .Lpth_yes
    cmp     edi, 8
    je      .Lpth_yes
    cmp     edi, 14
    je      .Lpth_yes
    cmp     edi, 16
    je      .Lpth_yes
    cmp     edi, 17
    je      .Lpth_yes
    cmp     edi, 18
    je      .Lpth_yes
    cmp     edi, 19
    je      .Lpth_yes
    cmp     edi, 26
    je      .Lpth_yes
    ret
.Lpth_yes:
    mov     eax, 1
    ret

# ---------------------------------------------------------------
# potion_name(edi=id) -> rax cstr or 0
# ---------------------------------------------------------------
.global potion_name
.type potion_name, @function
potion_name:
    xor     eax, eax
    cmp     edi, PT_MAX_ID
    ja      .Lptn_ret
    mov     edx, edi
    lea     rax, [rip + pt_names]
    mov     rax, qword ptr [rax + rdx*8]
.Lptn_ret:
    ret

# ---------------------------------------------------------------
# potion_id_by_name(rdi=name) -> eax id or -1
# ---------------------------------------------------------------
.global potion_id_by_name
.type potion_id_by_name, @function
potion_id_by_name:
    push    rbx
    push    r12
    mov     rbx, rdi
    xor     r12d, r12d
    test    rbx, rbx
    jz      .Lptib_fail
.Lptib_loop:
    cmp     r12d, PT_MAX_ID
    ja      .Lptib_fail
    mov     rdi, rbx
    lea     rax, [rip + pt_names]
    mov     rsi, qword ptr [rax + r12*8]
    call    rt_strcmp
    test    eax, eax
    jz      .Lptib_found
    inc     r12d
    jmp     .Lptib_loop
.Lptib_found:
    mov     eax, r12d
    jmp     .Lptib_ret
.Lptib_fail:
    mov     eax, -1
.Lptib_ret:
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
