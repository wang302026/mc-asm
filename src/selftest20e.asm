.intel_syntax noprefix

# Slice 20 self-test: daynight + block_break

.section .bss
.align 16
t20e_state:  .skip 64
t20e_spec:   .skip 64
t20e_sun:    .skip 24
t20e_table:  .skip 8

.section .rodata
.align 16
t20e_abs:
    .quad 0x7fffffffffffffff
    .quad 0x7fffffffffffffff
.align 8
t20e_eps:     .double 0.0001
t20e_zero:    .double 0.0
t20e_one:     .double 1.0
t20e_negone:  .double -1.0
t20e_half:    .double 0.5
t20e_pi2:     .double 1.5707963267948966
t20e_45:      .double 45.0
t20e_225:     .double 22.5
t20e_224:     .double 22.4
t20e_225c:    .double 22.5
t20e_005:     .double 0.05
t20e_011:     .double 0.11
t20e_226:     .double 2.26
t20e_torch_dt:.double 0.01
t20e_p997:    .double 0.9977777777777778
t20e_nine:    .double 9.0
t20e_45c:     .double 4.5
t20e_225s:    .double 2.25
t20e_75:      .double 75.0
t20e_2:       .double 2.0
t20e_1:       .double 1.0

n_e_mod_neg:     .asciz "daynight.mod_time.-1.23999"
n_e_mod_wrap:    .asciz "daynight.mod_time.24000.0"
n_e_mod_one:     .asciz "daynight.mod_time.24001.1"
n_e_mod_negwrap: .asciz "daynight.mod_time.-24001.23999"
n_e_angle_noon:  .asciz "daynight.sun_angle.6000.pi2"
n_e_height_noon:.asciz "daynight.sun_height.6000.1"
n_e_height_mid:  .asciz "daynight.sun_height.18000.-1"
n_e_height_rise: .asciz "daynight.sun_height.0.0"
n_e_height_set:  .asciz "daynight.sun_height.12000.0"
n_e_factor_noon: .asciz "daynight.factor.6000.1"
n_e_factor_mid:  .asciz "daynight.factor.18000.0"
n_e_factor_rise: .asciz "daynight.factor.0.0.5"
n_e_light_noon:  .asciz "daynight.sky_light.noon.15"
n_e_light_mid:   .asciz "daynight.sky_light.midnight.4"
n_e_light_rise:  .asciz "daynight.sky_light.sunrise.7"
n_e_light_set:   .asciz "daynight.sky_light.sunset.7"
n_e_night_mid:   .asciz "daynight.is_night.18000.1"
n_e_night_noon:  .asciz "daynight.is_night.6000.0"
n_e_night_rise:  .asciz "daynight.is_night.0.0"
n_e_hour_0:      .asciz "daynight.hour.0.6"
n_e_hour_6k:     .asciz "daynight.hour.6000.12"
n_e_hour_12k:    .asciz "daynight.hour.12000.18"
n_e_hour_18k:    .asciz "daynight.hour.18000.0"
n_e_hour_24k:    .asciz "daynight.hour.24000.6"
n_e_hour_1k:     .asciz "daynight.hour.1000.7"
n_e_top_noon:    .asciz "daynight.sky_top.noon.day"
n_e_top_mid:     .asciz "daynight.sky_top.midnight.night"
n_e_bot_noon:    .asciz "daynight.sky_bottom.noon.day"
n_e_bot_mid:     .asciz "daynight.sky_bottom.midnight.night"
n_e_top_rise:    .asciz "daynight.sky_top.sunrise.mid"
n_e_bot_rise:    .asciz "daynight.sky_bottom.sunrise.mid"
n_e_sun_x0:      .asciz "daynight.sun_dir.0.x.1"
n_e_sun_y0:      .asciz "daynight.sun_dir.0.y.0"
n_e_sun_z0:      .asciz "daynight.sun_dir.0.z.0"
n_e_sun_x6:      .asciz "daynight.sun_dir.6000.x.0"
n_e_sun_y6:      .asciz "daynight.sun_dir.6000.y.1"
n_e_sunnull:     .asciz "daynight.sun_dir.null.0"

n_e_bbinit:      .asciz "block_break.init.returns1"
n_e_bbprog0:     .asciz "block_break.init.progress0"
n_e_bbact0:      .asciz "block_break.init.inactive"
n_e_bbcomp0:     .asciz "block_break.init.not.complete"
n_e_bbstage0:    .asciz "block_break.init.stage0"
n_e_begin_stone: .asciz "block_break.begin.stone.1"
n_e_act1:        .asciz "block_break.stone.active1"
n_e_exp45:       .asciz "block_break.stone.expected.45"
n_e_rem45:       .asciz "block_break.stone.remaining.45"
n_e_tick_half:   .asciz "block_break.stone.tick22.5.busy0"
n_e_prog_half:   .asciz "block_break.stone.progress.0.5"
n_e_stage5:      .asciz "block_break.stone.stage5"
n_e_rem_half:    .asciz "block_break.stone.remaining.22.5"
n_e_tick_more:   .asciz "block_break.stone.tick22.4.busy0"
n_e_prog_more:   .asciz "block_break.stone.progress.0.9977"
n_e_stage9:      .asciz "block_break.stone.stage9"
n_e_tick_done:   .asciz "block_break.stone.tick0.1.complete1"
n_e_complete1:   .asciz "block_break.stone.complete1"
n_e_active0:     .asciz "block_break.stone.active0.after.done"
n_e_prog1:       .asciz "block_break.stone.progress1"
n_e_rem0:        .asciz "block_break.stone.remaining0"
n_e_tick_after:  .asciz "block_break.stone.tick.after.done.0"
n_e_cancel_begin:.asciz "block_break.cancel.begin.1"
n_e_cancel:      .asciz "block_break.cancel.returns1"
n_e_cancel_prog: .asciz "block_break.cancel.progress0"
n_e_cancel_act:  .asciz "block_break.cancel.inactive"
n_e_cancel_comp: .asciz "block_break.cancel.not.complete"
n_e_torch_begin: .asciz "block_break.torch.begin.1"
n_e_torch_tick:  .asciz "block_break.torch.tick.complete1"
n_e_torch_prog:  .asciz "block_break.torch.progress1"
n_e_glass_begin: .asciz "block_break.glass.begin.1"
n_e_glass_exp9:  .asciz "block_break.glass.expected.9"
n_e_speed2:      .asciz "block_break.glass.speed2.returns1"
n_e_glass_exp45: .asciz "block_break.glass.expected.4.5"
n_e_glass_tick:  .asciz "block_break.glass.tick2.25.busy0"
n_e_glass_prog:  .asciz "block_break.glass.progress.0.5"
n_e_glass_rem:   .asciz "block_break.glass.remaining.2.25"
n_e_glass_done:  .asciz "block_break.glass.tick2.25.complete1"
n_e_glass_compl: .asciz "block_break.glass.complete1"
n_e_chest_exp:   .asciz "block_break.chest.expected.75"
n_e_missing:     .asciz "block_break.begin.missing.0"
n_e_unbreak:     .asciz "block_break.begin.unbreakable.0"
n_e_speedbad:    .asciz "block_break.set_speed.zero.0"
n_e_tickbad:     .asciz "block_break.tick.negative.-1"
n_e_null:        .asciz "block_break.begin.null.-1"

.macro C20E reg, val, lbl
    mov     rdi, \reg
    mov     rsi, \val
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro NEAR20E xmmreg, constlbl, lbl
    movapd  xmm1, \xmmreg
    subsd   xmm1, qword ptr [rip + \constlbl]
    andpd   xmm1, xmmword ptr [rip + t20e_abs]
    movq    rdi, xmm1
    mov     rsi, qword ptr [rip + t20e_eps]
    lea     rdx, [rip + \lbl]
    call    t20e_le
.endm

.section .text

.type t20e_le, @function
t20e_le:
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

.global selftest20e_main
.type selftest20e_main, @function
selftest20e_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24

    # ---------------- daynight ----------------
    mov     rdi, -1
    call    daynight_mod_time
    C20E    rax, 23999, n_e_mod_neg
    mov     rdi, 24000
    call    daynight_mod_time
    C20E    rax, 0, n_e_mod_wrap
    mov     rdi, 24001
    call    daynight_mod_time
    C20E    rax, 1, n_e_mod_one
    mov     rdi, -24001
    call    daynight_mod_time
    C20E    rax, 23999, n_e_mod_negwrap

    mov     rdi, 6000
    call    daynight_sun_angle
    NEAR20E xmm0, t20e_pi2, n_e_angle_noon
    mov     rdi, 6000
    call    daynight_sun_height
    NEAR20E xmm0, t20e_one, n_e_height_noon
    mov     rdi, 18000
    call    daynight_sun_height
    NEAR20E xmm0, t20e_negone, n_e_height_mid
    mov     rdi, 0
    call    daynight_sun_height
    NEAR20E xmm0, t20e_zero, n_e_height_rise
    mov     rdi, 12000
    call    daynight_sun_height
    NEAR20E xmm0, t20e_zero, n_e_height_set

    mov     rdi, 6000
    call    daynight_factor
    NEAR20E xmm0, t20e_one, n_e_factor_noon
    mov     rdi, 18000
    call    daynight_factor
    NEAR20E xmm0, t20e_zero, n_e_factor_mid
    mov     rdi, 0
    call    daynight_factor
    NEAR20E xmm0, t20e_half, n_e_factor_rise

    mov     rdi, 6000
    call    daynight_sky_light
    C20E    rax, 15, n_e_light_noon
    mov     rdi, 18000
    call    daynight_sky_light
    C20E    rax, 4, n_e_light_mid
    mov     rdi, 0
    call    daynight_sky_light
    C20E    rax, 7, n_e_light_rise
    mov     rdi, 12000
    call    daynight_sky_light
    C20E    rax, 7, n_e_light_set

    mov     rdi, 18000
    call    daynight_is_night
    C20E    rax, 1, n_e_night_mid
    mov     rdi, 6000
    call    daynight_is_night
    C20E    rax, 0, n_e_night_noon
    mov     rdi, 0
    call    daynight_is_night
    C20E    rax, 0, n_e_night_rise

    mov     rdi, 0
    call    daynight_hour
    C20E    rax, 6, n_e_hour_0
    mov     rdi, 6000
    call    daynight_hour
    C20E    rax, 12, n_e_hour_6k
    mov     rdi, 12000
    call    daynight_hour
    C20E    rax, 18, n_e_hour_12k
    mov     rdi, 18000
    call    daynight_hour
    C20E    rax, 0, n_e_hour_18k
    mov     rdi, 24000
    call    daynight_hour
    C20E    rax, 6, n_e_hour_24k
    mov     rdi, 1000
    call    daynight_hour
    C20E    rax, 7, n_e_hour_1k

    mov     rdi, 6000
    call    daynight_sky_top
    C20E    rax, 0x4A7BD8, n_e_top_noon
    mov     rdi, 18000
    call    daynight_sky_top
    C20E    rax, 0x050818, n_e_top_mid
    mov     rdi, 6000
    call    daynight_sky_bottom
    C20E    rax, 0xB8D8F0, n_e_bot_noon
    mov     rdi, 18000
    call    daynight_sky_bottom
    C20E    rax, 0x101A38, n_e_bot_mid
    mov     rdi, 0
    call    daynight_sky_top
    C20E    rax, 0x284278, n_e_top_rise
    mov     rdi, 0
    call    daynight_sky_bottom
    C20E    rax, 0x647994, n_e_bot_rise

    mov     rdi, 0
    lea     rsi, [rip + t20e_sun]
    call    daynight_sun_dir
    C20E    rax, 1, n_e_sunnull
    # overwrite result test: rax should be 1 (last test is poorly named; fixed below)
    # validate direction components
    movsd   xmm0, qword ptr [rip + t20e_sun + 0]
    NEAR20E xmm0, t20e_one, n_e_sun_x0
    movsd   xmm0, qword ptr [rip + t20e_sun + 8]
    NEAR20E xmm0, t20e_zero, n_e_sun_y0
    movsd   xmm0, qword ptr [rip + t20e_sun + 16]
    NEAR20E xmm0, t20e_zero, n_e_sun_z0
    mov     rdi, 6000
    lea     rsi, [rip + t20e_sun]
    call    daynight_sun_dir
    C20E    rax, 1, n_e_sunnull
    movsd   xmm0, qword ptr [rip + t20e_sun + 0]
    NEAR20E xmm0, t20e_zero, n_e_sun_x6
    movsd   xmm0, qword ptr [rip + t20e_sun + 8]
    NEAR20E xmm0, t20e_one, n_e_sun_y6
    mov     rdi, 6000
    xor     esi, esi
    call    daynight_sun_dir
    C20E    rax, 0, n_e_sunnull

    # ---------------- block_break ----------------
    lea     rdi, [rip + t20e_state]
    call    block_break_init
    C20E    rax, 1, n_e_bbinit
    lea     rbx, [rip + t20e_state]
    movsd   xmm0, qword ptr [rbx + 0]
    NEAR20E xmm0, t20e_zero, n_e_bbprog0
    lea     rdi, [rip + t20e_state]
    call    block_break_is_active
    C20E    rax, 0, n_e_bbact0
    lea     rdi, [rip + t20e_state]
    call    block_break_is_complete
    C20E    rax, 0, n_e_bbcomp0
    lea     rdi, [rip + t20e_state]
    call    block_break_stage
    C20E    rax, 0, n_e_bbstage0

    # builtin table
    call    bb_builtin_table
    mov     qword ptr [rip + t20e_table], rax
    test    rax, rax
    setne   al
    movzx   eax, al
    C20E    rax, 1, n_e_bbinit
    # begin stone (state 1)
    lea     rdi, [rip + t20e_state]
    mov     rsi, qword ptr [rip + t20e_table]
    mov     edx, 1
    call    block_break_begin
    C20E    rax, 1, n_e_begin_stone
    lea     rdi, [rip + t20e_state]
    call    block_break_is_active
    C20E    rax, 1, n_e_act1
    lea     rdi, [rip + t20e_state]
    call    block_break_expected_seconds
    NEAR20E xmm0, t20e_45, n_e_exp45
    lea     rdi, [rip + t20e_state]
    call    block_break_remaining_seconds
    NEAR20E xmm0, t20e_45, n_e_rem45

    lea     rdi, [rip + t20e_state]
    movsd   xmm0, qword ptr [rip + t20e_225]
    call    block_break_tick
    C20E    rax, 0, n_e_tick_half
    lea     rdi, [rip + t20e_state]
    call    block_break_progress
    NEAR20E xmm0, t20e_half, n_e_prog_half
    lea     rdi, [rip + t20e_state]
    call    block_break_stage
    C20E    rax, 5, n_e_stage5
    lea     rdi, [rip + t20e_state]
    call    block_break_remaining_seconds
    NEAR20E xmm0, t20e_225, n_e_rem_half

    lea     rdi, [rip + t20e_state]
    movsd   xmm0, qword ptr [rip + t20e_224]
    call    block_break_tick
    C20E    rax, 0, n_e_tick_more
    lea     rdi, [rip + t20e_state]
    call    block_break_progress
    NEAR20E xmm0, t20e_p997, n_e_prog_more
    lea     rdi, [rip + t20e_state]
    call    block_break_stage
    C20E    rax, 9, n_e_stage9

    lea     rdi, [rip + t20e_state]
    movsd   xmm0, qword ptr [rip + t20e_011]
    call    block_break_tick
    C20E    rax, 1, n_e_tick_done
    lea     rdi, [rip + t20e_state]
    call    block_break_is_complete
    C20E    rax, 1, n_e_complete1
    lea     rdi, [rip + t20e_state]
    call    block_break_is_active
    C20E    rax, 0, n_e_active0
    lea     rdi, [rip + t20e_state]
    call    block_break_progress
    NEAR20E xmm0, t20e_one, n_e_prog1
    lea     rdi, [rip + t20e_state]
    call    block_break_remaining_seconds
    NEAR20E xmm0, t20e_zero, n_e_rem0
    lea     rdi, [rip + t20e_state]
    movsd   xmm0, qword ptr [rip + t20e_005]
    call    block_break_tick
    C20E    rax, 0, n_e_tick_after

    # cancel
    lea     rdi, [rip + t20e_state]
    mov     rsi, qword ptr [rip + t20e_table]
    mov     edx, 1
    call    block_break_begin
    C20E    rax, 1, n_e_cancel_begin
    lea     rdi, [rip + t20e_state]
    movsd   xmm0, qword ptr [rip + t20e_one]
    call    block_break_tick
    lea     rdi, [rip + t20e_state]
    call    block_break_cancel
    C20E    rax, 1, n_e_cancel
    lea     rdi, [rip + t20e_state]
    call    block_break_progress
    NEAR20E xmm0, t20e_zero, n_e_cancel_prog
    lea     rdi, [rip + t20e_state]
    call    block_break_is_active
    C20E    rax, 0, n_e_cancel_act
    lea     rdi, [rip + t20e_state]
    call    block_break_is_complete
    C20E    rax, 0, n_e_cancel_comp

    # torch hardness 0
    lea     rdi, [rip + t20e_state]
    mov     rsi, qword ptr [rip + t20e_table]
    mov     edx, 5
    call    block_break_begin
    C20E    rax, 1, n_e_torch_begin
    lea     rdi, [rip + t20e_state]
    movsd   xmm0, qword ptr [rip + t20e_torch_dt]
    call    block_break_tick
    C20E    rax, 1, n_e_torch_tick
    lea     rdi, [rip + t20e_state]
    call    block_break_progress
    NEAR20E xmm0, t20e_one, n_e_torch_prog

    # glass hardness 0.3, speed 2
    lea     rdi, [rip + t20e_state]
    mov     rsi, qword ptr [rip + t20e_table]
    mov     edx, 2
    call    block_break_begin
    C20E    rax, 1, n_e_glass_begin
    lea     rdi, [rip + t20e_state]
    call    block_break_expected_seconds
    NEAR20E xmm0, t20e_nine, n_e_glass_exp9
    lea     rdi, [rip + t20e_state]
    movsd   xmm0, qword ptr [rip + t20e_2]
    call    block_break_set_speed
    C20E    rax, 1, n_e_speed2
    lea     rdi, [rip + t20e_state]
    call    block_break_expected_seconds
    NEAR20E xmm0, t20e_45c, n_e_glass_exp45
    lea     rdi, [rip + t20e_state]
    movsd   xmm0, qword ptr [rip + t20e_225s]
    call    block_break_tick
    C20E    rax, 0, n_e_glass_tick
    lea     rdi, [rip + t20e_state]
    call    block_break_progress
    NEAR20E xmm0, t20e_half, n_e_glass_prog
    lea     rdi, [rip + t20e_state]
    call    block_break_remaining_seconds
    NEAR20E xmm0, t20e_225s, n_e_glass_rem
    lea     rdi, [rip + t20e_state]
    movsd   xmm0, qword ptr [rip + t20e_226]
    call    block_break_tick
    C20E    rax, 1, n_e_glass_done
    lea     rdi, [rip + t20e_state]
    call    block_break_is_complete
    C20E    rax, 1, n_e_glass_compl

    # chest 2.5 -> 75s
    lea     rdi, [rip + t20e_state]
    mov     rsi, qword ptr [rip + t20e_table]
    mov     edx, 7
    call    block_break_begin
    C20E    rax, 1, n_e_glass_begin
    lea     rdi, [rip + t20e_state]
    call    block_break_expected_seconds
    NEAR20E xmm0, t20e_75, n_e_chest_exp

    # missing state 99
    lea     rdi, [rip + t20e_state]
    mov     rsi, qword ptr [rip + t20e_table]
    mov     edx, 99
    call    block_break_begin
    C20E    rax, 0, n_e_missing

    # unbreakable custom state 42, hardness -1.0 (0xBF800000)
    lea     rdi, [rip + t20e_spec]
    xor     eax, eax
    mov     ecx, 64 / 8
.Lt20e_zero_spec:
    mov     qword ptr [rdi + rax*8], 0
    inc     eax
    cmp     eax, ecx
    jb      .Lt20e_zero_spec
    mov     dword ptr [rip + t20e_spec + 0], 42
    mov     dword ptr [rip + t20e_spec + 4], 1      # solid
    mov     dword ptr [rip + t20e_spec + 8], 0xBF800000
    mov     rdi, qword ptr [rip + t20e_table]
    lea     rsi, [rip + t20e_spec]
    call    bb_define
    C20E    rax, 1, n_e_cancel
    lea     rdi, [rip + t20e_state]
    mov     rsi, qword ptr [rip + t20e_table]
    mov     edx, 42
    call    block_break_begin
    C20E    rax, 0, n_e_unbreak

    # speed 0 invalid
    lea     rdi, [rip + t20e_state]
    xorpd   xmm0, xmm0
    call    block_break_set_speed
    C20E    rax, 0, n_e_speedbad
    # negative dt invalid
    lea     rdi, [rip + t20e_state]
    movsd   xmm0, qword ptr [rip + t20e_negone]
    call    block_break_tick
    C20E    rax, -1, n_e_tickbad
    # null state
    xor     edi, edi
    mov     rsi, qword ptr [rip + t20e_table]
    mov     edx, 1
    call    block_break_begin
    C20E    rax, -1, n_e_null

    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
