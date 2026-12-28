.intel_syntax noprefix

# ---------------------------------------------------------------------------
# selftest46b.asm — Slice 46: fog state easing, auto fluid detection, boss
# overlay clamp, client fog effect/fluid controls, extended world_render
# fog parameters, REPL fog fluid/boss commands.
#
# Pure x86-64 GAS Intel syntax. No libc/CRT. Real software-rendered 64x48
# client frames are compared byte-for-byte against direct world_render_frame
# calls with explicit extended fog parameters.
# ---------------------------------------------------------------------------

.equ S46B_W, 64
.equ S46B_H, 48
.equ S46B_BYTES, S46B_W * S46B_H * 4

.section .bss
.align 16
t46b_cam:        .skip 544
t46b_params:     .skip 112
t46b_fog:        .skip 80
t46b_state:      .skip 16
t46b_fb:         .skip S46B_BYTES
t46b_zb:         .skip S46B_BYTES
t46b_save0:      .skip S46B_BYTES
t46b_save1:      .skip S46B_BYTES
t46b_client:     .skip 704
t46b_player:     .skip 128
t46b_tgt:        .skip 112
t46b_world:      .skip 8
t46b_table:      .skip 8
t46b_session:    .skip 8

.section .rodata
.align 8
t46b_one:        .double 1.0
t46b_tenth:      .double 0.1
t46b_02:         .double 0.2
t46b_036:        .double 0.36
t46b_neg32:      .double -32.0
t46b_ee1:        .double 972.8
t46b_neg576:     .double -57.6
t46b_ee2:        .double 931.84
t46b_d32:        .double 32.0
t46b_d512:       .double 512.0
t46b_d96:        .double 96.0
t46b_z:          .double 0.0
.align 16
t46b_abs_mask:   .quad 0x7fffffffffffffff, 0x7fffffffffffffff
t46b_eps:        .double 1e-9

# initial, target, deltaTicks, expected (official updateRainFogState)
.align 8
t46b_rain_cases:
    .double 0.0, 1.0, 1.0, 0.2
    .double 0.2, 1.0, 1.0, 0.36
    .double 0.28, 0.0, 0.5, 0.252
    .double 0.5, 2.0, 1.0, 0.6
    .double 0.5, -1.0, 1.0, 0.4
    .double 0.5, 1.0, -3.0, 0.5

nm46b_state:      .asciz "s46.fog_state"
nm46b_setup_st:   .asciz "s46.fog_setup_state"
nm46b_setup_boss: .asciz "s46.fog_setup_boss"
nm46b_client_ext: .asciz "s46.client.fog_ext"
nm46b_client_auto:.asciz "s46.client.fog_auto"
nm46b_spec:       .asciz "s46.client.spectator"
nm46b_fluid:      .asciz "s46.client.fluid"
nm46b_boss:       .asciz "s46.client.boss"
nm46b_world_state:.asciz "s46.world.fog_state"
nm46b_repl_ext:   .asciz "s46.repl.fog_ext"

s46b_fluid_water: .asciz "fog fluid water"
s46b_fluid_auto:  .asciz "fog fluid auto"
s46b_fluid_bad:   .asciz "fog fluid stone"
s46b_boss_on:     .asciz "fog boss on"
s46b_boss_off:    .asciz "fog boss off"

.section .text

.macro T46B_EQ exp, lbl
    mov     edi, eax
    mov     esi, \exp
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro T46B_MATCH lbl
    lea     rdi, [rip + t46b_save1]
    lea     rsi, [rip + t46b_fb]
    mov     edx, S46B_BYTES
    call    t46b_diff_bytes
    T46B_EQ 0, \lbl
.endm

.macro T46B_DIFF0 lbl
    lea     rdi, [rip + t46b_save0]
    lea     rsi, [rip + t46b_save1]
    mov     edx, S46B_BYTES
    call    t46b_diff_bytes
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + \lbl]
    call    t46b_ge
.endm

# t46b_eq_dbl(rdi=name, xmm0=actual, xmm1=expected)
.type t46b_eq_dbl, @function
t46b_eq_dbl:
    mov     rcx, rdi
    subsd   xmm0, xmm1
    andpd   xmm0, xmmword ptr [rip + t46b_abs_mask]
    xorpd   xmm1, xmm1
    mov     eax, 1
    ucomisd xmm0, xmm1
    jp      .L46b_eqd_bad
    jb      .L46b_eqd_ok
    ucomisd xmm0, qword ptr [rip + t46b_eps]
    jbe     .L46b_eqd_ok
.L46b_eqd_bad:
    xor     eax, eax
.L46b_eqd_ok:
    mov     edi, eax
    mov     esi, 1
    mov     rdx, rcx
    jmp     rt_check_eq
.size t46b_eq_dbl, . - t46b_eq_dbl

# t46b_ge(rdi=got, rsi=min, rdx=name)
.type t46b_ge, @function
t46b_ge:
    cmp     rdi, rsi
    setge   al
    movzx   edi, al
    mov     esi, 1
    jmp     rt_check_eq
.size t46b_ge, . - t46b_ge

# t46b_copy_bytes(rdi=dst, rsi=src, edx=len)
.type t46b_copy_bytes, @function
t46b_copy_bytes:
    xor     ecx, ecx
.L46b_cp:
    cmp     ecx, edx
    jge     .L46b_cp_done
    mov     al, byte ptr [rsi + rcx]
    mov     byte ptr [rdi + rcx], al
    inc     ecx
    jmp     .L46b_cp
.L46b_cp_done:
    ret
.size t46b_copy_bytes, . - t46b_copy_bytes

# t46b_diff_bytes(rdi=a, rsi=b, edx=len) -> eax count
.type t46b_diff_bytes, @function
t46b_diff_bytes:
    xor     eax, eax
    xor     ecx, ecx
.L46b_db:
    cmp     ecx, edx
    jge     .L46b_db_done
    mov     r8b, byte ptr [rdi + rcx]
    cmp     r8b, byte ptr [rsi + rcx]
    je      .L46b_db_next
    inc     eax
.L46b_db_next:
    inc     ecx
    jmp     .L46b_db
.L46b_db_done:
    ret
.size t46b_diff_bytes, . - t46b_diff_bytes

# t46b_copy_fb_to(rdi=dst)
.type t46b_copy_fb_to, @function
t46b_copy_fb_to:
    lea     rsi, [rip + t46b_fb]
    mov     edx, S46B_BYTES
    jmp     t46b_copy_bytes
.size t46b_copy_fb_to, . - t46b_copy_fb_to

# t46b_render_direct_client(): render t46b_tgt with flags 0xCD and extended
# fog fields copied from the current t46b_client state (fluid, fog flags,
# boss bit, spectator game mode, deltaTicks=1.0). Output -> fb/zb.
.type t46b_render_direct_client, @function
t46b_render_direct_client:
    sub     rsp, 8
    lea     rdi, [rip + t46b_tgt]
    xor     eax, eax
    mov     ecx, 14
    rep stosq
    lea     rax, [rip + t46b_fb]
    mov     qword ptr [rip + t46b_tgt + 0], rax
    lea     rax, [rip + t46b_zb]
    mov     qword ptr [rip + t46b_tgt + 8], rax
    mov     dword ptr [rip + t46b_tgt + 16], S46B_W
    mov     dword ptr [rip + t46b_tgt + 20], S46B_H
    mov     dword ptr [rip + t46b_tgt + 24], 2
    mov     dword ptr [rip + t46b_tgt + 36], 0xcd
    mov     qword ptr [rip + t46b_tgt + 56], 6000
    movsd   xmm0, qword ptr [rip + t46b_client + 672]
    movsd   qword ptr [rip + t46b_tgt + 64], xmm0
    movsd   xmm0, qword ptr [rip + t46b_client + 680]
    movsd   qword ptr [rip + t46b_tgt + 72], xmm0
    mov     dword ptr [rip + t46b_tgt + 80], 32
    mov     eax, dword ptr [rip + t46b_client + 700]
    mov     dword ptr [rip + t46b_tgt + 84], eax
    mov     eax, dword ptr [rip + t46b_client + 696]
    mov     edx, eax
    shr     edx, 6
    and     edx, 1
    mov     dword ptr [rip + t46b_tgt + 92], edx
    and     eax, 63
    mov     dword ptr [rip + t46b_tgt + 88], eax
    lea     rdi, [rip + t46b_player]
    call    player_get_game_mode
    cmp     eax, 3
    jne     .L46b_rdc_nospec
    or      dword ptr [rip + t46b_tgt + 88], 1
.L46b_rdc_nospec:
    movsd   xmm0, qword ptr [rip + t46b_one]
    movsd   qword ptr [rip + t46b_tgt + 96], xmm0
    lea     rdi, [rip + t46b_client]
    call    client_camera_ptr
    mov     rdx, rax
    mov     rdi, qword ptr [rip + t46b_world]
    mov     rsi, qword ptr [rip + t46b_table]
    lea     rcx, [rip + t46b_tgt]
    call    world_render_frame
    add     rsp, 8
    ret
.size t46b_render_direct_client, . - t46b_render_direct_client

# t46b_client_render_copy_save1(): client_render -> copy frame to save1
.type t46b_client_render_copy_save1, @function
t46b_client_render_copy_save1:
    sub     rsp, 8
    lea     rdi, [rip + t46b_client]
    call    client_render
    lea     rdi, [rip + t46b_save1]
    call    t46b_copy_fb_to
    add     rsp, 8
    ret
.size t46b_client_render_copy_save1, . - t46b_client_render_copy_save1

# t46b_zero_params_cam()
.type t46b_zero_params_cam, @function
t46b_zero_params_cam:
    lea     rdi, [rip + t46b_params]
    xor     eax, eax
    mov     ecx, 14
    rep stosq
    lea     rdi, [rip + t46b_cam]
    xor     eax, eax
    mov     ecx, 68
    rep stosq
    ret
.size t46b_zero_params_cam, . - t46b_zero_params_cam

# t46b_setup_fog_setup() -> eax fog_setup(cam, params, fog)
.type t46b_fog_setup_call, @function
t46b_fog_setup_call:
    lea     rdi, [rip + t46b_cam]
    lea     rsi, [rip + t46b_params]
    lea     rdx, [rip + t46b_fog]
    jmp     fog_setup
.size t46b_fog_setup_call, . - t46b_fog_setup_call

.global selftest46b_main
.type selftest46b_main, @function
selftest46b_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 8

    # ================= A. FogState API + easing formula =================
    lea     rdi, [rip + t46b_state]
    call    fog_state_init
    T46B_EQ 1, nm46b_state
    xor     edi, edi
    call    fog_state_init
    T46B_EQ 0, nm46b_state
    xor     edi, edi
    call    fog_state_get_rain
    movq    rax, xmm0
    mov     edi, eax
    T46B_EQ 0, nm46b_state
    xor     edi, edi
    movsd   xmm0, qword ptr [rip + t46b_one]
    movsd   xmm1, qword ptr [rip + t46b_one]
    call    fog_rain_update
    movq    rax, xmm0
    mov     edi, eax
    T46B_EQ 0, nm46b_state

    lea     r12, [rip + t46b_rain_cases]
    mov     r13d, 6
.L46b_rain:
    movsd   xmm0, qword ptr [r12]
    movsd   qword ptr [rip + t46b_state], xmm0
    mov     qword ptr [rip + t46b_state + 8], 0
    movsd   xmm0, qword ptr [r12 + 8]
    movsd   xmm1, qword ptr [r12 + 16]
    lea     rdi, [rip + t46b_state]
    call    fog_rain_update
    movsd   xmm1, qword ptr [r12 + 24]
    lea     rdi, [rip + nm46b_state]
    call    t46b_eq_dbl
    lea     rdi, [rip + t46b_state]
    call    fog_state_get_rain
    movsd   xmm1, qword ptr [r12 + 24]
    lea     rdi, [rip + nm46b_state]
    call    t46b_eq_dbl
    add     r12, 32
    dec     r13d
    jnz     .L46b_rain

    # ================= B. fog_setup stateful + boss clamp =================
    call    t46b_zero_params_cam
    lea     rdi, [rip + t46b_state]
    call    fog_state_init
    mov     dword ptr [rip + t46b_params + 64], 2
    mov     rax, qword ptr [rip + t46b_one]
    mov     qword ptr [rip + t46b_params + 8], rax
    mov     dword ptr [rip + t46b_params + 76], 15
    lea     rax, [rip + t46b_state]
    mov     qword ptr [rip + t46b_params + 96], rax
    mov     rax, qword ptr [rip + t46b_one]
    mov     qword ptr [rip + t46b_params + 104], rax
    call    t46b_fog_setup_call
    T46B_EQ 1, nm46b_setup_st
    movsd   xmm0, qword ptr [rip + t46b_fog + 32]
    movsd   xmm1, qword ptr [rip + t46b_neg32]
    lea     rdi, [rip + nm46b_setup_st]
    call    t46b_eq_dbl
    movsd   xmm0, qword ptr [rip + t46b_fog + 40]
    movsd   xmm1, qword ptr [rip + t46b_ee1]
    lea     rdi, [rip + nm46b_setup_st]
    call    t46b_eq_dbl
    movsd   xmm0, qword ptr [rip + t46b_fog + 64]
    movsd   xmm1, qword ptr [rip + t46b_d32]
    lea     rdi, [rip + nm46b_setup_st]
    call    t46b_eq_dbl
    movsd   xmm0, qword ptr [rip + t46b_fog + 72]
    movsd   xmm1, qword ptr [rip + t46b_d512]
    lea     rdi, [rip + nm46b_setup_st]
    call    t46b_eq_dbl
    lea     rdi, [rip + t46b_state]
    call    fog_state_get_rain
    movsd   xmm1, qword ptr [rip + t46b_02]
    lea     rdi, [rip + nm46b_setup_st]
    call    t46b_eq_dbl
    # second frame: 0.2 -> 0.36
    call    t46b_fog_setup_call
    T46B_EQ 1, nm46b_setup_st
    movsd   xmm0, qword ptr [rip + t46b_fog + 32]
    movsd   xmm1, qword ptr [rip + t46b_neg576]
    lea     rdi, [rip + nm46b_setup_st]
    call    t46b_eq_dbl
    movsd   xmm0, qword ptr [rip + t46b_fog + 40]
    movsd   xmm1, qword ptr [rip + t46b_ee2]
    lea     rdi, [rip + nm46b_setup_st]
    call    t46b_eq_dbl
    lea     rdi, [rip + t46b_state]
    call    fog_state_get_rain
    movsd   xmm1, qword ptr [rip + t46b_036]
    lea     rdi, [rip + nm46b_setup_st]
    call    t46b_eq_dbl

    # boss overlay: clear weather, envStart=0, envEnd=sky=cloud=96
    call    t46b_zero_params_cam
    mov     dword ptr [rip + t46b_params + 64], 2
    mov     dword ptr [rip + t46b_params + 72], 64
    mov     dword ptr [rip + t46b_params + 76], 15
    call    t46b_fog_setup_call
    T46B_EQ 1, nm46b_setup_boss
    movsd   xmm0, qword ptr [rip + t46b_fog + 32]
    movsd   xmm1, qword ptr [rip + t46b_z]
    lea     rdi, [rip + nm46b_setup_boss]
    call    t46b_eq_dbl
    movsd   xmm0, qword ptr [rip + t46b_fog + 40]
    movsd   xmm1, qword ptr [rip + t46b_d96]
    lea     rdi, [rip + nm46b_setup_boss]
    call    t46b_eq_dbl
    movsd   xmm0, qword ptr [rip + t46b_fog + 64]
    movsd   xmm1, qword ptr [rip + t46b_d96]
    lea     rdi, [rip + nm46b_setup_boss]
    call    t46b_eq_dbl
    movsd   xmm0, qword ptr [rip + t46b_fog + 72]
    movsd   xmm1, qword ptr [rip + t46b_d96]
    lea     rdi, [rip + nm46b_setup_boss]
    call    t46b_eq_dbl

    # ================= C. build 1-chunk platform world + client =================
    mov     edi, 2064
    call    world_create
    mov     qword ptr [rip + t46b_world], rax
    test    rax, rax
    setne   al
    movzx   eax, al
    T46B_EQ 1, nm46b_world_state
    call    bb_builtin_table
    mov     qword ptr [rip + t46b_table], rax
    test    rax, rax
    setne   al
    movzx   eax, al
    T46B_EQ 1, nm46b_world_state
    mov     rdi, qword ptr [rip + t46b_world]
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    test    rax, rax
    setne   al
    movzx   eax, al
    T46B_EQ 1, nm46b_world_state
    xor     r12d, r12d
.L46b_plat_x:
    xor     r13d, r13d
.L46b_plat_z:
    mov     rdi, qword ptr [rip + t46b_world]
    mov     esi, r12d
    mov     edx, 63
    mov     ecx, r13d
    mov     r8d, 1
    call    world_set_block
    inc     r13d
    cmp     r13d, 16
    jl      .L46b_plat_z
    inc     r12d
    cmp     r12d, 16
    jl      .L46b_plat_x

    lea     rdi, [rip + t46b_player]
    xor     eax, eax
    mov     ecx, 16
    rep stosq
    mov     rax, 0x4020000000000000       # x=8.0
    mov     qword ptr [rip + t46b_player + 64], rax
    mov     rax, 0x4052000000000000       # y=72.0
    mov     qword ptr [rip + t46b_player + 72], rax
    mov     rax, 0x403e000000000000       # z=30.0
    mov     qword ptr [rip + t46b_player + 80], rax
    mov     dword ptr [rip + t46b_player + 88], 0x43340000  # yaw 180
    mov     dword ptr [rip + t46b_player + 92], 0x41c80000  # pitch 25
    lea     rdi, [rip + t46b_client]
    xor     eax, eax
    mov     ecx, 88
    rep stosq
    lea     rdi, [rip + t46b_client]
    mov     rsi, qword ptr [rip + t46b_world]
    mov     rdx, qword ptr [rip + t46b_table]
    lea     rcx, [rip + t46b_player]
    lea     r8, [rip + t46b_fb]
    lea     r9, [rip + t46b_zb]
    sub     rsp, 16
    mov     dword ptr [rsp], S46B_W
    mov     dword ptr [rsp + 8], S46B_H
    call    client_init
    add     rsp, 16
    T46B_EQ 1, nm46b_state
    lea     rdi, [rip + t46b_client]
    mov     esi, 0
    call    client_set_clouds
    T46B_EQ 1, nm46b_state

    # ================= D. client API boundaries =================
    lea     rdi, [rip + t46b_client]
    call    client_get_fog_flags
    T46B_EQ 0, nm46b_client_ext
    lea     rdi, [rip + t46b_client]
    call    client_get_fog_fluid
    T46B_EQ 0, nm46b_client_ext
    xor     edi, edi
    call    client_get_fog_flags
    T46B_EQ -1, nm46b_client_ext
    xor     edi, edi
    call    client_get_fog_fluid
    T46B_EQ -1, nm46b_client_ext
    xor     edi, edi
    mov     esi, 1
    call    client_set_fog_flags
    T46B_EQ 0, nm46b_client_ext
    xor     edi, edi
    mov     esi, 1
    call    client_set_fog_fluid
    T46B_EQ 0, nm46b_client_ext
    lea     rdi, [rip + t46b_client]
    mov     esi, 128
    call    client_set_fog_flags
    T46B_EQ 0, nm46b_client_ext
    lea     rdi, [rip + t46b_client]
    mov     esi, -1
    call    client_set_fog_fluid
    T46B_EQ 0, nm46b_client_ext
    lea     rdi, [rip + t46b_client]
    mov     esi, 127
    call    client_set_fog_flags
    T46B_EQ 1, nm46b_client_ext
    lea     rdi, [rip + t46b_client]
    call    client_get_fog_flags
    T46B_EQ 127, nm46b_client_ext
    lea     rdi, [rip + t46b_client]
    xor     esi, esi
    call    client_set_fog_flags
    T46B_EQ 1, nm46b_client_ext
    lea     rdi, [rip + t46b_client]
    mov     esi, 3
    call    client_set_fog_fluid
    T46B_EQ 1, nm46b_client_ext
    lea     rdi, [rip + t46b_client]
    call    client_get_fog_fluid
    T46B_EQ 3, nm46b_client_ext
    lea     rdi, [rip + t46b_client]
    xor     esi, esi
    call    client_set_fog_fluid
    T46B_EQ 1, nm46b_client_ext

    # baseline: clear weather, survival, flags 0, fluid auto
    lea     rdi, [rip + t46b_player]
    xor     esi, esi
    call    player_set_game_mode
    T46B_EQ 1, nm46b_client_ext
    lea     rdi, [rip + t46b_client]
    xorpd   xmm0, xmm0
    xorpd   xmm1, xmm1
    call    client_set_weather
    T46B_EQ 1, nm46b_client_ext
    lea     rdi, [rip + t46b_client]
    call    client_render
    test    eax, eax
    setns   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm46b_client_ext]
    call    rt_check_eq
    lea     rdi, [rip + t46b_save0]
    call    t46b_copy_fb_to

    # ---- blindness flag bit2 ----
    lea     rdi, [rip + t46b_client]
    mov     esi, 4
    call    client_set_fog_flags
    T46B_EQ 1, nm46b_client_ext
    call    t46b_client_render_copy_save1
    call    t46b_render_direct_client
    T46B_MATCH nm46b_client_ext
    lea     rdi, [rip + t46b_client]
    xor     esi, esi
    call    client_set_fog_flags
    T46B_EQ 1, nm46b_client_ext

    # ---- spectator game mode auto bit0 (use lava override so the bit matters) ----
    lea     rdi, [rip + t46b_player]
    mov     esi, 3
    call    player_set_game_mode
    T46B_EQ 1, nm46b_client_ext
    lea     rdi, [rip + t46b_client]
    mov     esi, 2
    call    client_set_fog_fluid
    T46B_EQ 1, nm46b_client_ext
    call    t46b_client_render_copy_save1
    call    t46b_render_direct_client
    T46B_MATCH nm46b_spec
    T46B_DIFF0 nm46b_spec
    lea     rdi, [rip + t46b_client]
    xor     esi, esi
    call    client_set_fog_fluid
    T46B_EQ 1, nm46b_client_ext
    lea     rdi, [rip + t46b_player]
    xor     esi, esi
    call    player_set_game_mode
    T46B_EQ 1, nm46b_client_ext

    # ---- forced fluid overrides water/lava/powder ----
    mov     r13d, 1
.L46b_fluid:
    lea     rdi, [rip + t46b_client]
    mov     esi, r13d
    call    client_set_fog_fluid
    T46B_EQ 1, nm46b_client_ext
    lea     rdi, [rip + t46b_client]
    call    client_get_fog_fluid
    cmp     eax, r13d
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm46b_client_ext]
    call    rt_check_eq
    call    t46b_client_render_copy_save1
    call    t46b_render_direct_client
    T46B_MATCH nm46b_client_ext
    T46B_DIFF0 nm46b_fluid
    inc     r13d
    cmp     r13d, 3
    jle     .L46b_fluid
    lea     rdi, [rip + t46b_client]
    xor     esi, esi
    call    client_set_fog_fluid
    T46B_EQ 1, nm46b_client_ext

    # ---- auto fluid detection: water at eye block (8,73,30) ----
    mov     rdi, qword ptr [rip + t46b_world]
    mov     esi, 8
    mov     edx, 73
    mov     ecx, 30
    mov     r8d, 3
    call    world_set_block
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm46b_client_auto]
    call    rt_check_eq
    call    t46b_client_render_copy_save1
    call    t46b_render_direct_client
    T46B_MATCH nm46b_client_auto
    T46B_DIFF0 nm46b_client_auto
    # restore air & confirm baseline match
    mov     rdi, qword ptr [rip + t46b_world]
    mov     esi, 8
    mov     edx, 73
    mov     ecx, 30
    xor     r8d, r8d
    call    world_set_block
    lea     rdi, [rip + t46b_client]
    call    client_render
    lea     rdi, [rip + t46b_save0]
    lea     rsi, [rip + t46b_fb]
    mov     edx, S46B_BYTES
    call    t46b_diff_bytes
    T46B_EQ 0, nm46b_client_auto

    # ---- boss overlay bit6 via client ----
    lea     rdi, [rip + t46b_client]
    mov     esi, 64
    call    client_set_fog_flags
    T46B_EQ 1, nm46b_client_ext
    call    t46b_client_render_copy_save1
    call    t46b_render_direct_client
    T46B_MATCH nm46b_client_ext
    T46B_DIFF0 nm46b_boss
    lea     rdi, [rip + t46b_client]
    xor     esi, esi
    call    client_set_fog_flags
    T46B_EQ 1, nm46b_client_ext

    # ================= E. stateful rain fog across frames =================
    call    world_render_reset_fog_state
    T46B_EQ 1, nm46b_world_state
    lea     rdi, [rip + t46b_client]
    movsd   xmm0, qword ptr [rip + t46b_one]
    xorpd   xmm1, xmm1
    call    client_set_weather
    T46B_EQ 1, nm46b_world_state
    lea     rdi, [rip + t46b_client]
    call    client_render
    lea     rdi, [rip + t46b_save0]
    call    t46b_copy_fb_to
    lea     rdi, [rip + t46b_client]
    call    client_render
    lea     rdi, [rip + t46b_save1]
    call    t46b_copy_fb_to
    T46B_DIFF0 nm46b_world_state
    # reset: client frame1 (0.2) then direct frame2 (0.36) == client frame2
    call    world_render_reset_fog_state
    lea     rdi, [rip + t46b_client]
    call    client_render
    call    t46b_render_direct_client
    T46B_MATCH nm46b_world_state
    # restore clear weather
    lea     rdi, [rip + t46b_client]
    xorpd   xmm0, xmm0
    xorpd   xmm1, xmm1
    call    client_set_weather
    call    world_render_reset_fog_state

    # ---- direct extended fogDeltaTicks=0.5 => state 0.1 ----
    call    world_render_reset_fog_state
    lea     rdi, [rip + t46b_tgt]
    xor     eax, eax
    mov     ecx, 14
    rep stosq
    lea     rax, [rip + t46b_fb]
    mov     qword ptr [rip + t46b_tgt + 0], rax
    lea     rax, [rip + t46b_zb]
    mov     qword ptr [rip + t46b_tgt + 8], rax
    mov     dword ptr [rip + t46b_tgt + 16], S46B_W
    mov     dword ptr [rip + t46b_tgt + 20], S46B_H
    mov     dword ptr [rip + t46b_tgt + 24], 2
    mov     dword ptr [rip + t46b_tgt + 36], 0xcd
    mov     qword ptr [rip + t46b_tgt + 56], 6000
    mov     rax, qword ptr [rip + t46b_one]
    mov     qword ptr [rip + t46b_tgt + 64], rax
    mov     dword ptr [rip + t46b_tgt + 80], 32
    mov     rax, 0x3fe0000000000000        # 0.5
    mov     qword ptr [rip + t46b_tgt + 96], rax
    lea     rdi, [rip + t46b_client]
    call    client_camera_ptr
    mov     rdx, rax
    mov     rdi, qword ptr [rip + t46b_world]
    mov     rsi, qword ptr [rip + t46b_table]
    lea     rcx, [rip + t46b_tgt]
    call    world_render_frame
    lea     rdi, [rip + wr_fog_state]
    call    fog_state_get_rain
    movsd   xmm1, qword ptr [rip + t46b_tenth]
    lea     rdi, [rip + nm46b_world_state]
    call    t46b_eq_dbl
    call    world_render_reset_fog_state

    # ================= F. REPL fog fluid / boss commands =================
    call    rt_arena_init
    mov     edi, 46
    mov     esi, S46B_W
    mov     edx, S46B_H
    mov     ecx, 1
    call    play_session_create
    mov     qword ptr [rip + t46b_session], rax
    test    rax, rax
    setne   al
    movzx   eax, al
    T46B_EQ 1, nm46b_repl_ext
    mov     r15, qword ptr [rip + t46b_session]
    test    r15, r15
    jz      .L46b_repl_skip
    mov     rdi, r15
    call    play_session_client
    mov     r14, rax
    mov     rdi, r15
    lea     rsi, [rip + s46b_fluid_water]
    call    play_session_apply_line
    T46B_EQ 1, nm46b_repl_ext
    mov     rdi, r14
    call    client_get_fog_fluid
    T46B_EQ 1, nm46b_repl_ext
    mov     rdi, r15
    lea     rsi, [rip + s46b_boss_on]
    call    play_session_apply_line
    T46B_EQ 1, nm46b_repl_ext
    mov     rdi, r14
    call    client_get_fog_flags
    T46B_EQ 64, nm46b_repl_ext
    mov     rdi, r15
    lea     rsi, [rip + s46b_fluid_bad]
    call    play_session_apply_line
    T46B_EQ -1, nm46b_repl_ext
    mov     rdi, r15
    lea     rsi, [rip + s46b_fluid_auto]
    call    play_session_apply_line
    T46B_EQ 1, nm46b_repl_ext
    mov     rdi, r14
    call    client_get_fog_fluid
    T46B_EQ 0, nm46b_repl_ext
    mov     rdi, r15
    lea     rsi, [rip + s46b_boss_off]
    call    play_session_apply_line
    T46B_EQ 1, nm46b_repl_ext
    mov     rdi, r14
    call    client_get_fog_flags
    T46B_EQ 0, nm46b_repl_ext
.L46b_repl_skip:

    add     rsp, 8
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.size selftest46b_main, . - selftest46b_main

.section .note.GNU-stack,"",@progbits
