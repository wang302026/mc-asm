.intel_syntax noprefix

# ---------------------------------------------------------------------------
# selftest46.asm — Slice 45: official 26.3 FogRenderer pipeline
#
# Covers:
#   - fog_linear / fog_total: shader linear_fog_value + max(spherical,
#     cylindrical) branches (boundaries, reversed range, zero range)
#   - fog_atmospheric_color: timeline FOG_COLOR + sunrise sun-facing mix +
#     sky-color mix for 10 reference cases (noon, sunset, sunrise, midnight,
#     rain/thunder, low render distance)
#   - fog_setup: 20 reference cases covering Atmospheric / Water / Lava /
#     PowderedSnow, Blindness finite/infinite, Darkness, spectator, fire
#     resistance, void darkness, darkenWorldAmount, night vision, rain fog,
#     no-precipitation, cloud range clamps; exact FogData fields + packed RGB
#   - fog_pack_rgb / fog_apply_color: GLSL mix + clamp + rounding
#   - fog_apply: synthetic 4x3 camera with per-pixel depth, spherical vs
#     cylindrical max, sky pixels skipped, exact pixel + count + zbuf
#   - invalid argument validation
# ---------------------------------------------------------------------------

.equ T46_W, 4
.equ T46_H, 3
.equ T46_N, T46_W * T46_H
.equ T46_CASE_SIZE, 184
.equ T46_SETUP_N, 20

.section .bss
.align 16
t46_cam:        .skip 544
t46_params:     .skip 112
t46_params_bad: .skip 112
t46_fog:        .skip 80
t46_fog_bad:    .skip 80
t46_fb:         .skip T46_N * 4
t46_zb:         .skip T46_N * 4
t46_expfb:      .skip T46_N * 4
t46_out:        .skip 32
.align 16
t46_fb_s:       .skip 64 * 48 * 4
t46_zb_s:       .skip 64 * 48 * 4
t46_save0:      .skip 64 * 48 * 4
t46_save1:      .skip 64 * 48 * 4
t46_client:     .skip 704
t46_player:     .skip 128
t46_tgt:        .skip 96
t46_world_ptr:  .skip 8
t46_table_ptr:  .skip 8
t46_session:    .skip 8

.section .rodata
.align 16
t46_abs_mask: .quad 0x7fffffffffffffff, 0x7fffffffffffffff
t46_eps:      .double 1e-9

nm46_lin:    .asciz "s46.fog_linear\n"
nm46_total:  .asciz "s46.fog_total"
nm46_atmos:  .asciz "s46.fog_atmos"
nm46_setup:  .asciz "s46.fog_setup"
nm46_pack:   .asciz "s46.fog_pack"
nm46_applyc: .asciz "s46.fog_apply_color"
nm46_apply:  .asciz "s46.fog_apply"
nm46_bad:    .asciz "s46.fog_badargs"
nm46_world:  .asciz "s46.world.create"
nm46_chunk:  .asciz "s46.world.chunk"
nm46_client: .asciz "s46.client.api"
nm46_crender: .asciz "s46.client.render"
nm46_cdiff:  .asciz "s46.client.fog_diff"
nm46_cmatch: .asciz "s46.client.direct_match"
nm46_repl:   .asciz "s46.repl.fog"
s46_fog_off: .asciz "fog off"
s46_fog_on:  .asciz "fog on"
s46_fog_bare:.asciz "fog"
s46_fog_maybe:.asciz "fog maybe"
s46_fog_extra:.asciz "fog on extra"

# 4 doubles each: distance, start, end, expected
.align 8
t46_linear_cases:
    .double -5.0, 0.0, 10.0, 0.0
    .double 0.0, 0.0, 10.0, 0.0
    .double 10.0, 0.0, 10.0, 1.0
    .double 3.0, 0.0, 10.0, 0.3
    .double 5.0, -10.0, 10.0, 0.75
    .double -8.0, -8.0, -8.0, 0.0
    .double 5.0, 5.0, 5.0, 0.0
    .double 12.0, 10.0, 0.0, 1.0

# 7 doubles each: sph, cyl, eStart, eEnd, rStart, rEnd, expected
.align 8
t46_total_cases:
    .double 5.0, 3.0, 0.0, 10.0, 4.0, 8.0, 0.5
    .double 5.0, 7.0, 0.0, 10.0, 4.0, 8.0, 0.75
    .double 20.0, 1.0, 0.0, 10.0, 4.0, 8.0, 1.0
    .double -1.0, -1.0, 0.0, 10.0, 4.0, 8.0, 0.0
    .double 9.0, 8.0, 0.0, 10.0, 4.0, 8.0, 1.0

# 48-byte atmospheric-color cases:
#   +0 tick qword, +8 rain, +16 thunder, +24 fwdX, +32 render dword, +36 expRGB
.align 8
t46_atmos_cases:
    .quad 6000
    .double 0.0, 0.0, 0.0
    .long 2, 0xadcbff, 0, 0
    .quad 6000
    .double 0.0, 0.0, 0.0
    .long 32, 0xc0d8ff, 0, 0
    .quad 12841
    .double 0.0, 0.0, -1.0
    .long 32, 0xd75c33, 0, 0
    .quad 12841
    .double 0.0, 0.0, -1.0
    .long 2, 0x54627e, 0, 0
    .quad 23300
    .double 0.0, 0.0, 1.0
    .long 32, 0xd96535, 0, 0
    .quad 18000
    .double 0.0, 0.0, 0.0
    .long 12, 0x0a0b13, 0, 0
    .quad 13000
    .double 0.5, 0.25, 0.0
    .long 8, 0x363e51, 0, 0
    .quad 13000
    .double 0.5, 0.5, 0.0
    .long 8, 0x343c4e, 0, 0
    .quad 6000
    .double 0.8, 0.8, 0.0
    .long 32, 0x5c6784, 0, 0
    .quad 6000
    .double 0.8, 0.8, 0.0
    .long 4, 0x566380, 0, 0

# 48-byte apply-color cases: src dword, exp dword, r,g,b,a,fv doubles
.align 8
t46_applyc_cases:
    .long 0x102030, 0x102030
    .double 1.0, 0.0, 0.0, 1.0, 0.0
    .long 0x102030, 0xff0000
    .double 1.0, 0.0, 0.0, 1.0, 1.0
    .long 0x102030, 0x881018
    .double 1.0, 0.0, 0.0, 1.0, 0.5
    .long 0x00ff80, 0x14c28a
    .double 0.2, 0.4, 0.6, 0.5, 0.8
    .long 0x00ff80, 0x00ff80
    .double 0.2, 0.4, 0.6, 0.5, 0.0
    .long 0x00ff80, 0x00ff80
    .double 0.2, 0.4, 0.6, 0.0, 1.0
    .long 0x808080, 0xff0080
    .double 2.0, -1.0, 0.5, 1.0, 1.0
    .long 0x808080, 0x804080
    .double 0.5, 0.25, 0.5, 1.0, 1.0
    .long 0x000000, 0x402040
    .double 0.5, 0.25, 0.5, 1.0, 0.5
    .long 0xffffff, 0x000000
    .double 0.0, 0.0, 0.0, 1.0, 1.0

# fog_pack_rgb cases: r,g,b,a,expRGB
.align 8
t46_pack_cases:
    .double 0.0, 0.0, 0.0, 1.0
    .long 0x000000, 0
    .double 1.0, 1.0, 1.0, 1.0
    .long 0xffffff, 0
    .double 0.5, 0.25, 0.75, 0.5
    .long 0x8040bf, 0
    .double 1.2, -0.3, 0.5, 0.5
    .long 0xff0080, 0

# fog_apply synthetic scene
.align 8
t46_srcs:
    .long 0x13579b, 0x405060, 0x708090, 0xabcdef
    .long 0x112233, 0x445566, 0x778899, 0x00ff00
    .long 0xff0000, 0x0000ff, 0xffffff, 0x123456
t46_depths:
    .float 1.0, 0.5, 0.55, 1.5, 0.65, 0.7, 0.75, 0.8, 0.85, 0.9, 0.95, 0.99
t46_exp_pixels:
    .long 0x13579b, 0x5c4465, 0x876b8d, 0xabcdef
    .long 0x421b43, 0x68456b, 0x956a93, 0x40bf20
    .long 0xff0020, 0x4000df, 0xffbfdf, 0x4d2760

# 184-byte fog_setup cases (see generator: FogParameters 0..111, camY +112,
# camFwdX +120, expRGB +128, expected FogData doubles +136..+183)
.align 8
t46_setup_cases:
    # case A: clear noon, radius 2 (renderBlocks 32)
    .quad 6000
    .double 0.0, 0.0, 0.0, 0.0, 32.0, 0.0, 0.0
    .long 2, 0, 0, 15, 32, -64
    .double 0.0
    .quad 0, 0
    .double 80.0, 0.0
    .long 0xadcbff, 0
    .double -0.0, 1024.0, 28.0, 32.0, 32.0, 512.0
    # case B: noon? no tick 13000, rain .5 thunder .25, radius 8
    .quad 13000
    .double 0.5, 0.25, 0.0, 0.0, 32.0, 0.0, 0.0
    .long 8, 0, 0, 15, 32, -64
    .double 0.0
    .quad 0, 0
    .double 80.0, 0.0
    .long 0x363e51, 0
    .double -80.0, 896.0, 115.2, 128.0, 128.0, 512.0
    # case C: water vision .6, radius 4
    .quad 6000
    .double 0.0, 0.0, 0.0, 0.6, 32.0, 0.0, 0.0
    .long 4, 1, 0, 15, 32, -64
    .double 0.0
    .quad 0, 0
    .double 80.0, 0.0
    .long 0x1111ad, 0
    .double -8.0, 57.599999999999994, 57.6, 64.0, 57.599999999999994, 57.599999999999994
    # case D: water vision 0 -> min .25, radius 2
    .quad 6000
    .double 0.0, 0.0, 0.0, 0.0, 32.0, 0.0, 0.0
    .long 2, 1, 0, 15, 32, -64
    .double 0.0
    .quad 0, 0
    .double 80.0, 0.0
    .long 0x050533, 0
    .double -8.0, 24.0, 28.0, 32.0, 24.0, 24.0
    # case E: lava default, radius 2
    .quad 6000
    .double 0.0, 0.0, 0.0, 0.0, 32.0, 0.0, 0.0
    .long 2, 2, 0, 15, 32, -64
    .double 0.0
    .quad 0, 0
    .double 80.0, 0.0
    .long 0x991900, 0
    .double 0.25, 1.0, 28.0, 32.0, 1.0, 1.0
    # case F: lava fire resistance 0..5, radius 4
    .quad 6000
    .double 0.0, 0.0, 0.0, 0.0, 32.0, 0.0, 0.0
    .long 4, 2, 2, 15, 32, -64
    .double 0.0
    .quad 0, 0
    .double 80.0, 0.0
    .long 0x991900, 0
    .double 0.0, 5.0, 57.6, 64.0, 5.0, 5.0
    # case G: lava spectator, radius 4
    .quad 6000
    .double 0.0, 0.0, 0.0, 0.0, 32.0, 0.0, 0.0
    .long 4, 2, 1, 15, 32, -64
    .double 0.0
    .quad 0, 0
    .double 80.0, 0.0
    .long 0x991900, 0
    .double -8.0, 32.0, 57.6, 64.0, 32.0, 32.0
    # case H: powder snow default 0..2, radius 2
    .quad 6000
    .double 0.0, 0.0, 0.0, 0.0, 32.0, 0.0, 0.0
    .long 2, 3, 0, 15, 32, -64
    .double 0.0
    .quad 0, 0
    .double 80.0, 0.0
    .long 0x9fbbcc, 0
    .double 0.0, 2.0, 28.0, 32.0, 2.0, 2.0
    # case I: powder snow spectator, radius 4
    .quad 6000
    .double 0.0, 0.0, 0.0, 0.0, 32.0, 0.0, 0.0
    .long 4, 3, 1, 15, 32, -64
    .double 0.0
    .quad 0, 0
    .double 80.0, 0.0
    .long 0x9fbbcc, 0
    .double -8.0, 32.0, 57.6, 64.0, 32.0, 32.0
    # case J: blindness finite 10 ticks, radius 4
    .quad 6000
    .double 0.0, 0.0, 0.0, 0.0, 32.0, 10.0, 0.0
    .long 4, 0, 4, 15, 32, -64
    .double 0.0
    .quad 0, 0
    .double 80.0, 0.0
    .long 0x2c3340, 0
    .double 8.625, 34.5, 57.6, 64.0, 27.6, 27.6
    # case K: blindness infinite (-1), radius 4 -> black
    .quad 6000
    .double 0.0, 0.0, 0.0, 0.0, 32.0, -1.0, 0.0
    .long 4, 0, 4, 15, 32, -64
    .double 0.0
    .quad 0, 0
    .double 80.0, 0.0
    .long 0x000000, 0
    .double 1.25, 5.0, 57.6, 64.0, 4.0, 4.0
    # case L: darkness blend .5, radius 8
    .quad 6000
    .double 0.0, 0.0, 0.0, 0.0, 32.0, 0.0, 0.5
    .long 8, 0, 8, 15, 32, -64
    .double 0.0
    .quad 0, 0
    .double 80.0, 0.0
    .long 0x2d3440, 0
    .double 53.625, 71.5, 115.2, 128.0, 71.5, 71.5
    # case M: void darkness cam y=-60 minY=-64 range 32 -> .875
    .quad 6000
    .double 0.0, 0.0, 0.0, 0.0, 32.0, 0.0, 0.0
    .long 2, 0, 0, 15, 32, -64
    .double 0.0
    .quad 0, 0
    .double -60.0, 0.0
    .long 0x030304, 0
    .double -0.0, 1024.0, 28.0, 32.0, 32.0, 512.0
    # case N: darkenWorldAmount .5
    .quad 6000
    .double 0.0, 0.0, 0.5, 0.0, 32.0, 0.0, 0.0
    .long 2, 0, 0, 15, 32, -64
    .double 0.0
    .quad 0, 0
    .double 80.0, 0.0
    .long 0x93a3cc, 0
    .double -0.0, 1024.0, 28.0, 32.0, 32.0, 512.0
    # case O: night vision .5 brighten
    .quad 6000
    .double 0.0, 0.0, 0.0, 0.0, 32.0, 0.0, 0.0
    .long 2, 0, 16, 15, 32, -64
    .double 0.5
    .quad 0, 0
    .double 80.0, 0.0
    .long 0xadcbff, 0
    .double -0.0, 1024.0, 28.0, 32.0, 32.0, 512.0
    # case P: darkness effect at 0 render distance -> 24, blocks night vision
    .quad 6000
    .double 0.0, 0.0, 0.0, 0.0, 32.0, 0.0, 0.0
    .long 2, 0, 24, 15, 32, -64
    .double 0.5
    .quad 0, 0
    .double 80.0, 0.0
    .long 0xadcbff, 0
    .double 24.0, 32.0, 28.0, 32.0, 32.0, 32.0
    # case Q: rain .8 no precipitation flag -> half multiplier
    .quad 6000
    .double 0.8, 0.0, 0.0, 0.0, 32.0, 0.0, 0.0
    .long 2, 0, 32, 15, 32, -64
    .double 0.0
    .quad 0, 0
    .double 80.0, 0.0
    .long 0x7180aa, 0
    .double -64.0, 921.6, 28.0, 32.0, 32.0, 512.0
    # case R: rain .8 skylight 10 -> (10-8)/7
    .quad 6000
    .double 0.8, 0.0, 0.0, 0.0, 32.0, 0.0, 0.0
    .long 2, 0, 0, 10, 32, -64
    .double 0.0
    .quad 0, 0
    .double 80.0, 0.0
    .long 0x7180aa, 0
    .double -36.57142857142857, 965.4857142857143, 28.0, 32.0, 32.0, 512.0
    # case S: cloud range 128 chunks -> 2048
    .quad 6000
    .double 0.0, 0.0, 0.0, 0.0, 32.0, 0.0, 0.0
    .long 4, 0, 0, 15, 128, -64
    .double 0.0
    .quad 0, 0
    .double 80.0, 0.0
    .long 0xafcdff, 0
    .double -0.0, 1024.0, 57.6, 64.0, 64.0, 2048.0
    # case T: cloud range 2 chunks -> 32
    .quad 6000
    .double 0.0, 0.0, 0.0, 0.0, 32.0, 0.0, 0.0
    .long 4, 0, 0, 15, 2, -64
    .double 0.0
    .quad 0, 0
    .double 80.0, 0.0
    .long 0xafcdff, 0
    .double -0.0, 1024.0, 57.6, 64.0, 64.0, 32.0

.section .text

.macro T46_EQ exp, lbl
    mov     edi, eax
    mov     esi, \exp
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

# t46_color_check(edi=actual, esi=expected, rdx=name): per-channel |d|<=1
.type t46_color_check, @function
t46_color_check:
    mov     r8, rdx
    xor     ecx, ecx
    mov     r9d, 1
.L46cc_loop:
    mov     eax, edi
    shr     eax, cl
    and     eax, 255
    mov     r10d, esi
    shr     r10d, cl
    and     r10d, 255
    sub     eax, r10d
    jge     .L46cc_abs
    neg     eax
.L46cc_abs:
    cmp     eax, 1
    jle     .L46cc_ok
    xor     r9d, r9d
.L46cc_ok:
    add     ecx, 8
    cmp     ecx, 24
    jl      .L46cc_loop
    mov     edi, r9d
    mov     esi, 1
    mov     rdx, r8
    jmp     rt_check_eq

# t46_eq_dbl(rdi=name, xmm0=actual, xmm1=expected)
.type t46_eq_dbl, @function
t46_eq_dbl:
    mov     rcx, rdi
    subsd   xmm0, xmm1
    andpd   xmm0, xmmword ptr [rip + t46_abs_mask]
    xorpd   xmm1, xmm1
    mov     eax, 1
    ucomisd xmm0, xmm1
    jp      .L46d_bad
    jb      .L46d_ok
    ucomisd xmm0, qword ptr [rip + t46_eps]
    jbe     .L46d_ok
.L46d_bad:
    xor     eax, eax
.L46d_ok:
    mov     edi, eax
    mov     esi, 1
    mov     rdx, rcx
    jmp     rt_check_eq

# t46_copy_bytes(rdi=dst, rsi=src, edx=len)
.type t46_copy_bytes, @function
t46_copy_bytes:
    xor     ecx, ecx
.L46cp_loop:
    cmp     ecx, edx
    jge     .L46cp_done
    mov     al, byte ptr [rsi + rcx]
    mov     byte ptr [rdi + rcx], al
    inc     ecx
    jmp     .L46cp_loop
.L46cp_done:
    ret

# t46_diff_bytes(rdi=a, rsi=b, edx=len) -> eax count
.type t46_diff_bytes, @function
t46_diff_bytes:
    xor     eax, eax
    xor     ecx, ecx
.L46db_loop:
    cmp     ecx, edx
    jge     .L46db_done
    mov     r8b, byte ptr [rdi + rcx]
    cmp     r8b, byte ptr [rsi + rcx]
    je      .L46db_next
    inc     eax
.L46db_next:
    inc     ecx
    jmp     .L46db_loop
.L46db_done:
    ret

# t46_ge(rdi=got, rsi=min) -> boolean via rt_check_eq
.type t46_ge, @function
t46_ge:
    cmp     rdi, rsi
    setge   al
    movzx   edi, al
    mov     esi, 1
    # rdx already name
    jmp     rt_check_eq

.global selftest46_main
.type selftest46_main, @function
selftest46_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 8

    # ---------------- fog_linear ----------------
    lea     r12, [rip + t46_linear_cases]
    mov     r13d, 8
.L46_lin_loop:
    movsd   xmm0, qword ptr [r12 + 0]
    movsd   xmm1, qword ptr [r12 + 8]
    movsd   xmm2, qword ptr [r12 + 16]
    call    fog_linear
    movsd   xmm1, qword ptr [r12 + 24]
    lea     rdi, [rip + nm46_lin]
    call    t46_eq_dbl
    add     r12, 32
    dec     r13d
    jnz     .L46_lin_loop
    lea     rdi, [rip + nm46_lin]
    call    rt_print_cstr

    # ---------------- fog_total ----------------
    lea     r12, [rip + t46_total_cases]
    mov     r13d, 5
.L46_tot_loop:
    movsd   xmm0, qword ptr [r12 + 0]
    movsd   xmm1, qword ptr [r12 + 8]
    movsd   xmm2, qword ptr [r12 + 16]
    movsd   xmm3, qword ptr [r12 + 24]
    movsd   xmm4, qword ptr [r12 + 32]
    movsd   xmm5, qword ptr [r12 + 40]
    call    fog_total
    movsd   xmm1, qword ptr [r12 + 48]
    lea     rdi, [rip + nm46_total]
    call    t46_eq_dbl
    add     r12, 56
    dec     r13d
    jnz     .L46_tot_loop

    # ---------------- fog_atmospheric_color ----------------
    lea     r12, [rip + t46_atmos_cases]
    mov     r13d, 10
.L46_atm_loop:
    # zero params (112) and cam (544) via rep stosq
    lea     rdi, [rip + t46_params]
    xor     eax, eax
    mov     ecx, 14
    rep stosq
    lea     rdi, [rip + t46_cam]
    xor     eax, eax
    mov     ecx, 68
    rep stosq
    mov     rax, qword ptr [r12 + 0]
    mov     qword ptr [rip + t46_params + 0], rax
    movsd   xmm0, qword ptr [r12 + 8]
    movsd   qword ptr [rip + t46_params + 8], xmm0
    movsd   xmm0, qword ptr [r12 + 16]
    movsd   qword ptr [rip + t46_params + 16], xmm0
    mov     eax, dword ptr [r12 + 32]
    mov     dword ptr [rip + t46_params + 64], eax
    movsd   xmm0, qword ptr [r12 + 24]
    movsd   qword ptr [rip + t46_cam + 464], xmm0
    lea     rdi, [rip + t46_cam]
    lea     rsi, [rip + t46_params]
    lea     rdx, [rip + t46_out]
    call    fog_atmospheric_color
    T46_EQ  1, nm46_atmos
    movsd   xmm0, qword ptr [rip + t46_out + 0]
    movsd   qword ptr [rip + t46_fog + 0], xmm0
    movsd   xmm0, qword ptr [rip + t46_out + 8]
    movsd   qword ptr [rip + t46_fog + 8], xmm0
    movsd   xmm0, qword ptr [rip + t46_out + 16]
    movsd   qword ptr [rip + t46_fog + 16], xmm0
    mov     rax, 0x3ff0000000000000
    mov     qword ptr [rip + t46_fog + 24], rax
    lea     rdi, [rip + t46_fog]
    call    fog_pack_rgb
    mov     esi, dword ptr [r12 + 36]
    mov     edi, eax
    lea     rdx, [rip + nm46_atmos]
    call    t46_color_check
    add     r12, 48
    dec     r13d
    jnz     .L46_atm_loop

    # ---------------- fog_setup 20 cases ----------------
    lea     r12, [rip + t46_setup_cases]
    mov     r13d, T46_SETUP_N
.L46_set_loop:
    lea     rdi, [rip + t46_params]
    mov     rsi, r12
    mov     ecx, 14
    rep movsq
    lea     rdi, [rip + t46_fog]
    xor     eax, eax
    mov     ecx, 10
    rep stosq
    lea     rdi, [rip + t46_cam]
    xor     eax, eax
    mov     ecx, 68
    rep stosq
    movsd   xmm0, qword ptr [r12 + 112]
    movsd   qword ptr [rip + t46_cam + 8], xmm0
    movsd   xmm0, qword ptr [r12 + 120]
    movsd   qword ptr [rip + t46_cam + 464], xmm0
    lea     rdi, [rip + t46_cam]
    lea     rsi, [rip + t46_params]
    lea     rdx, [rip + t46_fog]
    call    fog_setup
    T46_EQ  1, nm46_setup
    lea     rdi, [rip + t46_fog]
    call    fog_pack_rgb
    mov     esi, dword ptr [r12 + 128]
    mov     edi, eax
    lea     rdx, [rip + nm46_setup]
    call    t46_color_check
    xor     ebx, ebx
.L46_set_fields:
    lea     r14, [rip + t46_fog + 32]
    movsd   xmm0, qword ptr [r14 + rbx*8]
    lea     rax, [rbx + 17]
    movsd   xmm1, qword ptr [r12 + rax*8]
    lea     rdi, [rip + nm46_setup]
    call    t46_eq_dbl
    inc     ebx
    cmp     ebx, 6
    jl      .L46_set_fields
    add     r12, T46_CASE_SIZE
    dec     r13d
    jnz     .L46_set_loop

    # ---------------- fog_pack_rgb ----------------
    lea     r12, [rip + t46_pack_cases]
    mov     r13d, 4
.L46_pk_loop:
    movsd   xmm0, qword ptr [r12 + 0]
    movsd   qword ptr [rip + t46_fog + 0], xmm0
    movsd   xmm0, qword ptr [r12 + 8]
    movsd   qword ptr [rip + t46_fog + 8], xmm0
    movsd   xmm0, qword ptr [r12 + 16]
    movsd   qword ptr [rip + t46_fog + 16], xmm0
    movsd   xmm0, qword ptr [r12 + 24]
    movsd   qword ptr [rip + t46_fog + 24], xmm0
    lea     rdi, [rip + t46_fog]
    call    fog_pack_rgb
    mov     esi, dword ptr [r12 + 32]
    mov     edi, eax
    lea     rdx, [rip + nm46_pack]
    call    rt_check_eq
    add     r12, 40
    dec     r13d
    jnz     .L46_pk_loop

    # ---------------- fog_apply_color ----------------
    lea     r12, [rip + t46_applyc_cases]
    mov     r13d, 10
.L46_ac_loop:
    movsd   xmm0, qword ptr [r12 + 8]
    movsd   qword ptr [rip + t46_fog + 0], xmm0
    movsd   xmm0, qword ptr [r12 + 16]
    movsd   qword ptr [rip + t46_fog + 8], xmm0
    movsd   xmm0, qword ptr [r12 + 24]
    movsd   qword ptr [rip + t46_fog + 16], xmm0
    movsd   xmm0, qword ptr [r12 + 32]
    movsd   qword ptr [rip + t46_fog + 24], xmm0
    mov     edi, dword ptr [r12 + 0]
    lea     rsi, [rip + t46_fog]
    movsd   xmm0, qword ptr [r12 + 40]
    call    fog_apply_color
    mov     esi, dword ptr [r12 + 4]
    mov     edi, eax
    lea     rdx, [rip + nm46_applyc]
    call    rt_check_eq
    add     r12, 48
    dec     r13d
    jnz     .L46_ac_loop

    # ---------------- fog_apply synthetic ----------------
    lea     rdi, [rip + t46_cam]
    xor     eax, eax
    mov     ecx, 68
    rep stosq
    lea     rdi, [rip + t46_fog]
    mov     ecx, 10
    rep stosq
    # projection m00=1, m11=1, near .5 far 10 -> A, B
    mov     rax, 0x3ff0000000000000
    mov     qword ptr [rip + t46_cam + 208], rax
    mov     qword ptr [rip + t46_cam + 248], rax
    mov     rax, 0xbff1af286bca1af3
    mov     qword ptr [rip + t46_cam + 288], rax
    mov     rax, 0xbff0d79435e50d79
    mov     qword ptr [rip + t46_cam + 296], rax
    mov     rax, 0xbff0000000000000
    mov     qword ptr [rip + t46_cam + 488], rax
    mov     rax, 0x3ff0000000000000
    mov     qword ptr [rip + t46_cam + 520], rax
    mov     qword ptr [rip + t46_cam + 480], rax
    # fog color (1,0,.5), alpha .25, ranges 0..2 and 1.5..3
    mov     qword ptr [rip + t46_fog + 0], rax
    mov     qword ptr [rip + t46_fog + 8], 0
    mov     rax, 0x3fe0000000000000
    mov     qword ptr [rip + t46_fog + 16], rax
    mov     rax, 0x3fd0000000000000
    mov     qword ptr [rip + t46_fog + 24], rax
    mov     qword ptr [rip + t46_fog + 32], 0
    mov     rax, 0x4000000000000000
    mov     qword ptr [rip + t46_fog + 40], rax
    mov     rax, 0x3ff8000000000000
    mov     qword ptr [rip + t46_fog + 48], rax
    mov     rax, 0x4008000000000000
    mov     qword ptr [rip + t46_fog + 56], rax
    # copy srcs and depths
    lea     rdi, [rip + t46_fb]
    lea     rsi, [rip + t46_srcs]
    mov     ecx, 48
    rep movsb
    lea     rdi, [rip + t46_zb]
    lea     rsi, [rip + t46_depths]
    mov     ecx, 48
    rep movsb
    lea     rdi, [rip + t46_cam]
    lea     rsi, [rip + t46_fb]
    lea     rdx, [rip + t46_zb]
    mov     ecx, T46_W
    mov     r8d, T46_H
    lea     r9, [rip + t46_fog]
    call    fog_apply
    T46_EQ  10, nm46_apply
    # compare pixels
    xor     ebx, ebx
.L46_pix_loop:
    lea     rax, [rip + t46_exp_pixels]
    mov     esi, dword ptr [rax + rbx*4]
    lea     rax, [rip + t46_fb]
    mov     edi, dword ptr [rax + rbx*4]
    lea     rdx, [rip + nm46_apply]
    call    rt_check_eq
    inc     ebx
    cmp     ebx, T46_N
    jl      .L46_pix_loop
    # zbuf must be untouched
    lea     rdi, [rip + t46_zb]
    lea     rsi, [rip + t46_depths]
    mov     edx, 48
    call    rt_memcmp
    T46_EQ  0, nm46_apply

    # ---------------- invalid argument validation ----------------
    lea     rdi, [rip + t46_cam]
    lea     rsi, [rip + t46_params]
    lea     rdx, [rip + t46_out]
    xor     edi, edi
    call    fog_atmospheric_color
    T46_EQ  0, nm46_bad
    lea     rdi, [rip + t46_cam]
    lea     rsi, [rip + t46_params]
    xor     edx, edx
    call    fog_atmospheric_color
    T46_EQ  0, nm46_bad
    # fog_setup: zero renderChunks
    lea     rdi, [rip + t46_params_bad]
    xor     eax, eax
    mov     ecx, 14
    rep stosq
    mov     dword ptr [rip + t46_params_bad + 64], 0
    lea     rdi, [rip + t46_cam]
    lea     rsi, [rip + t46_params_bad]
    lea     rdx, [rip + t46_fog_bad]
    call    fog_setup
    T46_EQ  0, nm46_bad
    mov     dword ptr [rip + t46_params_bad + 64], 65
    lea     rdi, [rip + t46_cam]
    lea     rsi, [rip + t46_params_bad]
    lea     rdx, [rip + t46_fog_bad]
    call    fog_setup
    T46_EQ  0, nm46_bad
    mov     dword ptr [rip + t46_params_bad + 64], 2
    mov     dword ptr [rip + t46_params_bad + 68], 4
    lea     rdi, [rip + t46_cam]
    lea     rsi, [rip + t46_params_bad]
    lea     rdx, [rip + t46_fog_bad]
    call    fog_setup
    T46_EQ  0, nm46_bad
    mov     dword ptr [rip + t46_params_bad + 68], 0
    lea     rdi, [rip + t46_cam]
    lea     rsi, [rip + t46_params_bad]
    xor     edx, edx
    call    fog_setup
    T46_EQ  0, nm46_bad
    # fog_apply invalid: null cam / w=0 / h=0
    xor     edi, edi
    lea     rsi, [rip + t46_fb]
    lea     rdx, [rip + t46_zb]
    mov     ecx, T46_W
    mov     r8d, T46_H
    lea     r9, [rip + t46_fog]
    call    fog_apply
    T46_EQ  -1, nm46_bad
    lea     rdi, [rip + t46_cam]
    lea     rsi, [rip + t46_fb]
    lea     rdx, [rip + t46_zb]
    xor     ecx, ecx
    mov     r8d, T46_H
    lea     r9, [rip + t46_fog]
    call    fog_apply
    T46_EQ  -1, nm46_bad
    lea     rdi, [rip + t46_cam]
    lea     rsi, [rip + t46_fb]
    lea     rdx, [rip + t46_zb]
    mov     ecx, T46_W
    xor     r8d, r8d
    lea     r9, [rip + t46_fog]
    call    fog_apply
    T46_EQ  -1, nm46_bad

    # ---------------- Slice 45 world_render / client / REPL wiring ----------------
    # Build a 1-chunk platform world (16x16 stone at y=63).
    mov     edi, 2020
    call    world_create
    mov     qword ptr [rip + t46_world_ptr], rax
    test    rax, rax
    setne   al
    movzx   eax, al
    T46_EQ  1, nm46_world
    call    bb_builtin_table
    mov     qword ptr [rip + t46_table_ptr], rax
    test    rax, rax
    setne   al
    movzx   eax, al
    T46_EQ  1, nm46_world
    mov     rdi, qword ptr [rip + t46_world_ptr]
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    test    rax, rax
    setne   al
    movzx   eax, al
    T46_EQ  1, nm46_chunk
    xor     r12d, r12d
.L46_plat_x:
    xor     r13d, r13d
.L46_plat_z:
    mov     rdi, qword ptr [rip + t46_world_ptr]
    mov     esi, r12d
    mov     edx, 63
    mov     ecx, r13d
    mov     r8d, 1
    call    world_set_block
    inc     r13d
    cmp     r13d, 16
    jl      .L46_plat_z
    inc     r12d
    cmp     r12d, 16
    jl      .L46_plat_x

    # player at (8,72,30), yaw 180, pitch +25 (looking down at platform)
    lea     rdi, [rip + t46_player]
    xor     eax, eax
    mov     ecx, 16
    rep stosq
    mov     rax, 0x4020000000000000
    mov     qword ptr [rip + t46_player + 64], rax
    mov     rax, 0x4052000000000000
    mov     qword ptr [rip + t46_player + 72], rax
    mov     rax, 0x403e000000000000
    mov     qword ptr [rip + t46_player + 80], rax
    mov     dword ptr [rip + t46_player + 88], 0x43340000
    mov     dword ptr [rip + t46_player + 92], 0x41c80000
    lea     rdi, [rip + t46_client]
    xor     eax, eax
    mov     ecx, 88
    rep stosq
    lea     rdi, [rip + t46_client]
    mov     rsi, qword ptr [rip + t46_world_ptr]
    mov     rdx, qword ptr [rip + t46_table_ptr]
    lea     rcx, [rip + t46_player]
    lea     r8, [rip + t46_fb_s]
    lea     r9, [rip + t46_zb_s]
    sub     rsp, 16
    mov     dword ptr [rsp], 64
    mov     dword ptr [rsp + 8], 48
    call    client_init
    add     rsp, 16
    T46_EQ  1, nm46_client
    lea     rdi, [rip + t46_client]
    call    client_get_fog
    T46_EQ  1, nm46_client
    lea     rdi, [rip + t46_client]
    mov     esi, 0
    call    client_set_fog
    T46_EQ  1, nm46_client
    lea     rdi, [rip + t46_client]
    call    client_get_fog
    T46_EQ  0, nm46_client
    lea     rdi, [rip + t46_client]
    mov     esi, 2
    call    client_set_fog
    T46_EQ  0, nm46_client
    lea     rdi, [rip + t46_client]
    call    client_get_fog
    T46_EQ  0, nm46_client
    xor     edi, edi
    call    client_get_fog
    T46_EQ  -1, nm46_client
    xor     edi, edi
    mov     esi, 1
    call    client_set_fog
    T46_EQ  0, nm46_client
    lea     rdi, [rip + t46_client]
    mov     esi, 1
    call    client_set_fog
    T46_EQ  1, nm46_client
    lea     rdi, [rip + t46_client]
    mov     esi, 0
    call    client_set_clouds
    T46_EQ  1, nm46_client

    # client render fog ON -> save1
    lea     rdi, [rip + t46_client]
    call    client_render
    test    eax, eax
    setns   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm46_crender]
    call    rt_check_eq
    lea     rdi, [rip + t46_save1]
    lea     rsi, [rip + t46_fb_s]
    mov     edx, 64 * 48 * 4
    call    t46_copy_bytes
    # client render fog OFF -> save0
    lea     rdi, [rip + t46_client]
    mov     esi, 0
    call    client_set_fog
    T46_EQ  1, nm46_client
    lea     rdi, [rip + t46_client]
    call    client_render
    test    eax, eax
    setns   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm46_crender]
    call    rt_check_eq
    lea     rdi, [rip + t46_save0]
    lea     rsi, [rip + t46_fb_s]
    mov     edx, 64 * 48 * 4
    call    t46_copy_bytes
    # fog on/off must change real terrain pixels
    lea     rdi, [rip + t46_save0]
    lea     rsi, [rip + t46_save1]
    mov     edx, 64 * 48 * 4
    call    t46_diff_bytes
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm46_cdiff]
    call    t46_ge

    # direct world_render flags 0x0d (fog off) must match client output
    lea     rdi, [rip + t46_tgt]
    xor     eax, eax
    mov     ecx, 12
    rep stosq
    lea     rax, [rip + t46_fb_s]
    mov     qword ptr [rip + t46_tgt + 0], rax
    lea     rax, [rip + t46_zb_s]
    mov     qword ptr [rip + t46_tgt + 8], rax
    mov     dword ptr [rip + t46_tgt + 16], 64
    mov     dword ptr [rip + t46_tgt + 20], 48
    mov     dword ptr [rip + t46_tgt + 24], 2
    mov     dword ptr [rip + t46_tgt + 36], 0x0d
    mov     qword ptr [rip + t46_tgt + 56], 6000
    mov     dword ptr [rip + t46_tgt + 80], 32
    lea     rdi, [rip + t46_client]
    call    client_camera_ptr
    mov     r14, rax
    mov     rdi, qword ptr [rip + t46_world_ptr]
    mov     rsi, qword ptr [rip + t46_table_ptr]
    mov     rdx, r14
    lea     rcx, [rip + t46_tgt]
    call    world_render_frame
    test    eax, eax
    setge   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm46_crender]
    call    rt_check_eq
    lea     rdi, [rip + t46_save0]
    lea     rsi, [rip + t46_fb_s]
    mov     edx, 64 * 48 * 4
    call    t46_diff_bytes
    T46_EQ  0, nm46_cmatch
    # direct world_render flags 0x4d (fog on) must match client fog-on output
    mov     dword ptr [rip + t46_tgt + 36], 0x4d
    mov     rdi, qword ptr [rip + t46_world_ptr]
    mov     rsi, qword ptr [rip + t46_table_ptr]
    mov     rdx, r14
    lea     rcx, [rip + t46_tgt]
    call    world_render_frame
    test    eax, eax
    setge   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm46_crender]
    call    rt_check_eq
    lea     rdi, [rip + t46_save1]
    lea     rsi, [rip + t46_fb_s]
    mov     edx, 64 * 48 * 4
    call    t46_diff_bytes
    T46_EQ  0, nm46_cmatch

    # REPL fog on/off command
    call    rt_arena_init
    mov     edi, 26
    mov     esi, 64
    mov     edx, 48
    mov     ecx, 1
    call    play_session_create
    mov     qword ptr [rip + t46_session], rax
    test    rax, rax
    setne   al
    movzx   eax, al
    T46_EQ  1, nm46_repl
    mov     r15, qword ptr [rip + t46_session]
    test    r15, r15
    jz      .L46_repl_skip
    mov     rdi, r15
    call    play_session_client
    mov     r14, rax
    mov     rdi, r14
    call    client_get_fog
    T46_EQ  1, nm46_repl
    mov     rdi, r15
    lea     rsi, [rip + s46_fog_off]
    call    play_session_apply_line
    T46_EQ  1, nm46_repl
    mov     rdi, r14
    call    client_get_fog
    T46_EQ  0, nm46_repl
    mov     rdi, r15
    lea     rsi, [rip + s46_fog_on]
    call    play_session_apply_line
    T46_EQ  1, nm46_repl
    mov     rdi, r14
    call    client_get_fog
    T46_EQ  1, nm46_repl
    mov     rdi, r15
    lea     rsi, [rip + s46_fog_bare]
    call    play_session_apply_line
    T46_EQ  -1, nm46_repl
    mov     rdi, r15
    lea     rsi, [rip + s46_fog_maybe]
    call    play_session_apply_line
    T46_EQ  -1, nm46_repl
    mov     rdi, r15
    lea     rsi, [rip + s46_fog_extra]
    call    play_session_apply_line
    T46_EQ  -1, nm46_repl
    mov     rdi, r14
    call    client_get_fog
    T46_EQ  1, nm46_repl
.L46_repl_skip:

    add     rsp, 8
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.size selftest46_main, . - selftest46_main

.section .note.GNU-stack,"",@progbits
