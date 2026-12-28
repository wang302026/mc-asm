.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 3 selftests: potion (status effects)
# ---------------------------------------------------------------------------

.section .rodata
.align 8
pc_one:  .double 1.0
pc_eps:  .double 1e-9
pc_exp_12: .double 1.2
pc_exp_14: .double 1.4
pc_exp_119: .double 1.19
pc_exp_13: .double 1.3
pc_exp_16: .double 1.6
pc_exp_20: .double 2.0
pc_d_64: .double 64.0
pc_d_1_5: .double 1.5

pc_name_speed: .asciz "speed"
pc_name_nv:    .asciz "night_vision"
pc_name_ih:    .asciz "instant_health"
pc_name_bad:   .asciz "nope"

n_pc_has0:   .asciz "potion.fresh.has_speed"
n_pc_amp0:   .asciz "potion.fresh.amplifier"
n_pc_dur0:   .asciz "potion.fresh.duration"
n_pc_apply:  .asciz "potion.apply.ret"
n_pc_has1:   .asciz "potion.apply.has"
n_pc_amp1:   .asciz "potion.apply.amplifier"
n_pc_dur1:   .asciz "potion.apply.duration"
n_pc_keepd:  .asciz "potion.reapply.keep_long_duration"
n_pc_keepa:  .asciz "potion.reapply.take_max_amplifier"
n_pc_badid:  .asciz "potion.apply.bad_id"
n_pc_baddur: .asciz "potion.apply.bad_duration"
n_pc_badamp: .asciz "potion.apply.bad_amplifier"
n_pc_full:   .asciz "potion.table.full_reject"
n_pc_rem1:   .asciz "potion.tick.remove1"
n_pc_slow0:  .asciz "potion.tick.slowness_gone"
n_pc_spdur:  .asciz "potion.tick.speed_duration"
n_pc_rem2:   .asciz "potion.tick.remove2"
n_pc_spgone: .asciz "potion.tick.speed_gone"
n_pc_rm:     .asciz "potion.remove.ret"
n_pc_rm2:    .asciz "potion.remove.twice"
n_pc_base:   .asciz "potion.speed.base"
n_pc_sp12:   .asciz "potion.speed.speed1"
n_pc_sp14:   .asciz "potion.speed.speed2"
n_pc_sp119:  .asciz "potion.speed.plus_slowness"
n_pc_dm0:    .asciz "potion.damage.base"
n_pc_dm13:   .asciz "potion.damage.strength1"
n_pc_dm16:   .asciz "potion.damage.strength2"
n_pc_dm14:   .asciz "potion.damage.plus_weakness"
n_pc_dm0c:   .asciz "potion.damage.clamped_zero"
n_pc_jm0:    .asciz "potion.jump.base"
n_pc_jm20:   .asciz "potion.jump.boost2"
n_pc_harm1:  .asciz "potion.is_harmful.slowness"
n_pc_harm2:  .asciz "potion.is_harmful.instant_damage"
n_pc_harm3:  .asciz "potion.is_harmful.bad_luck"
n_pc_harm0:  .asciz "potion.is_harmful.speed"
n_pc_harm4:  .asciz "potion.is_harmful.instant_health"
n_pc_name:   .asciz "potion.name.speed"
n_pc_name0:  .asciz "potion.name.invalid_null"
n_pc_id0:    .asciz "potion.id_by_name.night_vision"
n_pc_id1:    .asciz "potion.id_by_name.instant_health"
n_pc_id2:    .asciz "potion.id_by_name.missing"
n_pc_php:    .asciz "potion.player.instant_health_amp1"
n_pc_php2:   .asciz "potion.player.instant_damage_amp0"
n_pc_phnot:  .asciz "potion.player.instant_not_stored"
n_pc_phgen:  .asciz "potion.player.generic_stored"

.section .text

# t15d_dbl_eq: xmm0 actual, xmm1 expected -> eax 1/0 (abs diff <= 1e-9)
.type t15d_dbl_eq, @function
t15d_dbl_eq:
    subsd   xmm0, xmm1
    pcmpeqd xmm7, xmm7
    psrlq   xmm7, 1
    andpd   xmm0, xmm7
    ucomisd xmm0, qword ptr [rip + pc_eps]
    setbe   al
    movzx   eax, al
    ret

.global selftest15c_main
.type selftest15c_main, @function
selftest15c_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 64

    call    potion_table_create
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    call    potion_has
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_has0]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    potion_amplifier
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_pc_amp0]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    potion_duration
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_dur0]
    call    rt_check_eq
    # apply speed 100 amp0
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 100
    xor     ecx, ecx
    call    potion_apply
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_apply]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    potion_has
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_has1]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    potion_amplifier
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_amp1]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    potion_duration
    mov     edi, eax
    mov     esi, 100
    lea     rdx, [rip + n_pc_dur1]
    call    rt_check_eq
    # reapply shorter duration amp2: duration stays 100, amp -> 2
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 50
    mov     ecx, 2
    call    potion_apply
    mov     rdi, rbx
    xor     esi, esi
    call    potion_duration
    mov     edi, eax
    mov     esi, 100
    lea     rdx, [rip + n_pc_keepd]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    potion_amplifier
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_pc_keepa]
    call    rt_check_eq
    # invalid args
    mov     rdi, rbx
    mov     esi, 28
    mov     edx, 10
    xor     ecx, ecx
    call    potion_apply
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_badid]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    xor     edx, edx
    xor     ecx, ecx
    call    potion_apply
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_baddur]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 10
    mov     ecx, 256
    call    potion_apply
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_badamp]
    call    rt_check_eq
    # fill remaining 7 slots with ids 1..7, then id 8 rejected
    mov     r12d, 1
.Lpc_fill:
    cmp     r12d, 7
    jg      .Lpc_filled
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, 10
    xor     ecx, ecx
    call    potion_apply
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_apply]
    call    rt_check_eq
    inc     r12d
    jmp     .Lpc_fill
.Lpc_filled:
    mov     rdi, rbx
    mov     esi, 8
    mov     edx, 10
    xor     ecx, ecx
    call    potion_apply
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_full]
    call    rt_check_eq

    # tick / expiry table
    call    potion_table_create
    mov     r13, rax
    mov     rdi, r13
    xor     esi, esi
    mov     edx, 5
    xor     ecx, ecx
    call    potion_apply
    mov     rdi, r13
    mov     esi, 1
    mov     edx, 3
    mov     ecx, 1
    call    potion_apply
    mov     rdi, r13
    call    potion_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_rem1]
    call    rt_check_eq
    mov     rdi, r13
    mov     esi, 1
    call    potion_has
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_rem1]
    call    rt_check_eq
    mov     rdi, r13
    call    potion_tick
    mov     rdi, r13
    call    potion_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_rem2]
    call    rt_check_eq
    mov     rdi, r13
    mov     esi, 1
    call    potion_has
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_slow0]
    call    rt_check_eq
    mov     rdi, r13
    xor     esi, esi
    call    potion_duration
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_pc_spdur]
    call    rt_check_eq
    mov     rdi, r13
    call    potion_tick
    mov     rdi, r13
    call    potion_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_rem2]
    call    rt_check_eq
    mov     rdi, r13
    xor     esi, esi
    call    potion_has
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_spgone]
    call    rt_check_eq
    # remove
    mov     rdi, r13
    mov     esi, 2
    mov     edx, 10
    xor     ecx, ecx
    call    potion_apply
    mov     rdi, r13
    mov     esi, 2
    call    potion_remove
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_rm]
    call    rt_check_eq
    mov     rdi, r13
    mov     esi, 2
    call    potion_remove
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_rm2]
    call    rt_check_eq

    # speed multiplier
    mov     rdi, r13
    call    potion_speed_multiplier
    movsd   xmm1, qword ptr [rip + pc_one]
    call    t15d_dbl_eq
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_base]
    call    rt_check_eq
    mov     rdi, r13
    xor     esi, esi
    mov     edx, 100
    xor     ecx, ecx
    call    potion_apply
    mov     rdi, r13
    call    potion_speed_multiplier
    movsd   xmm1, qword ptr [rip + pc_exp_12]
    call    t15d_dbl_eq
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_sp12]
    call    rt_check_eq
    mov     rdi, r13
    xor     esi, esi
    mov     edx, 100
    mov     ecx, 1
    call    potion_apply
    mov     rdi, r13
    call    potion_speed_multiplier
    movsd   xmm1, qword ptr [rip + pc_exp_14]
    call    t15d_dbl_eq
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_sp14]
    call    rt_check_eq
    mov     rdi, r13
    mov     esi, 1
    mov     edx, 100
    xor     ecx, ecx
    call    potion_apply
    mov     rdi, r13
    call    potion_speed_multiplier
    movsd   xmm1, qword ptr [rip + pc_exp_119]
    call    t15d_dbl_eq
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_sp119]
    call    rt_check_eq

    # damage multiplier on clean table
    call    potion_table_create
    mov     r14, rax
    mov     rdi, r14
    call    potion_damage_multiplier
    movsd   xmm1, qword ptr [rip + pc_one]
    call    t15d_dbl_eq
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_dm0]
    call    rt_check_eq
    mov     rdi, r14
    mov     esi, 4
    mov     edx, 50
    xor     ecx, ecx
    call    potion_apply
    mov     rdi, r14
    call    potion_damage_multiplier
    movsd   xmm1, qword ptr [rip + pc_exp_13]
    call    t15d_dbl_eq
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_dm13]
    call    rt_check_eq
    mov     rdi, r14
    mov     esi, 4
    mov     edx, 50
    mov     ecx, 1
    call    potion_apply
    mov     rdi, r14
    call    potion_damage_multiplier
    movsd   xmm1, qword ptr [rip + pc_exp_16]
    call    t15d_dbl_eq
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_dm16]
    call    rt_check_eq
    mov     rdi, r14
    mov     esi, 17
    mov     edx, 50
    xor     ecx, ecx
    call    potion_apply
    mov     rdi, r14
    call    potion_damage_multiplier
    movsd   xmm1, qword ptr [rip + pc_exp_14]
    call    t15d_dbl_eq
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_dm14]
    call    rt_check_eq
    mov     rdi, r14
    mov     esi, 17
    mov     edx, 50
    mov     ecx, 9
    call    potion_apply
    mov     rdi, r14
    call    potion_damage_multiplier
    pxor    xmm1, xmm1
    call    t15d_dbl_eq
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_dm0c]
    call    rt_check_eq

    # jump multiplier
    call    potion_table_create
    mov     r15, rax
    mov     rdi, r15
    call    potion_jump_multiplier
    movsd   xmm1, qword ptr [rip + pc_one]
    call    t15d_dbl_eq
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_jm0]
    call    rt_check_eq
    mov     rdi, r15
    mov     esi, 7
    mov     edx, 40
    mov     ecx, 1
    call    potion_apply
    mov     rdi, r15
    call    potion_jump_multiplier
    movsd   xmm1, qword ptr [rip + pc_exp_20]
    call    t15d_dbl_eq
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_jm20]
    call    rt_check_eq

    # harmful flags
    mov     edi, 1
    call    potion_is_harmful
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_harm1]
    call    rt_check_eq
    mov     edi, 6
    call    potion_is_harmful
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_harm2]
    call    rt_check_eq
    mov     edi, 26
    call    potion_is_harmful
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_harm3]
    call    rt_check_eq
    xor     edi, edi
    call    potion_is_harmful
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_harm0]
    call    rt_check_eq
    mov     edi, 5
    call    potion_is_harmful
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_harm4]
    call    rt_check_eq

    # names
    xor     edi, edi
    call    potion_name
    mov     rdi, rax
    lea     rsi, [rip + pc_name_speed]
    call    rt_strcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_name]
    call    rt_check_eq
    mov     edi, 99
    call    potion_name
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pc_name0]
    call    rt_check_eq
    lea     rdi, [rip + pc_name_nv]
    call    potion_id_by_name
    mov     edi, eax
    mov     esi, 15
    lea     rdx, [rip + n_pc_id0]
    call    rt_check_eq
    lea     rdi, [rip + pc_name_ih]
    call    potion_id_by_name
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_pc_id1]
    call    rt_check_eq
    lea     rdi, [rip + pc_name_bad]
    call    potion_id_by_name
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_pc_id2]
    call    rt_check_eq

    # apply_to_player: instant effects modify health, not stored; generic stored
    call    potion_table_create
    mov     r13, rax
    mov     edi, 5
    mov     esi, 1
    mov     edx, 7
    mov     ecx, 8
    movsd   xmm0, qword ptr [rip + pc_d_1_5]
    movsd   xmm1, qword ptr [rip + pc_d_64]
    movsd   xmm2, qword ptr [rip + pc_d_1_5]
    call    player_create
    mov     r12, rax
    mov     rdi, r12
    mov     esi, 15
    call    player_damage
    mov     rdi, r13
    mov     rsi, r12
    mov     edx, 5
    mov     ecx, 1
    mov     r8d, 1                 # instant_health amp1 -> heal 8
    call    potion_apply_to_player
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_php]
    call    rt_check_eq
    mov     rdi, r12
    call    player_get_health
    mov     edi, eax
    mov     esi, 13
    lea     rdx, [rip + n_pc_php]
    call    rt_check_eq
    mov     rdi, r13
    mov     rsi, r12
    mov     edx, 6
    mov     ecx, 1
    xor     r8d, r8d               # instant_damage amp0 -> damage 6
    call    potion_apply_to_player
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_php2]
    call    rt_check_eq
    mov     rdi, r12
    call    player_get_health
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + n_pc_php2]
    call    rt_check_eq
    mov     rdi, r13
    mov     esi, 6
    call    potion_has
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pc_phnot]
    call    rt_check_eq
    mov     rdi, r13
    mov     rsi, r12
    mov     edx, 0
    mov     ecx, 60
    xor     r8d, r8d
    call    potion_apply_to_player
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_phgen]
    call    rt_check_eq
    mov     rdi, r13
    xor     esi, esi
    call    potion_has
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pc_phgen]
    call    rt_check_eq
    mov     rdi, r13
    xor     esi, esi
    call    potion_duration
    mov     edi, eax
    mov     esi, 60
    lea     rdx, [rip + n_pc_phgen]
    call    rt_check_eq

    add     rsp, 64
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
