.intel_syntax noprefix

# ===========================================================================
# Slice 34 self-test: HUD (crosshair/hotbar/icons), hotbar selection wiring,
# place_hotbar block mapping and sky clouds + sun.
# ===========================================================================

.equ T34_CL_FB, 24
.equ T34_CL_W, 40
.equ T34_CL_H, 44

.section .bss
.align 16
t34_client: .skip 768
t34_fb:     .skip 128*72*4
t34_cloud:  .skip 64*48*4
t34_cam:    .skip 544

.section .rodata
.align 8
t34_yaw0:   .double 0.0
t34_up50:   .double -50.0
t34_aspect: .double 1.3333333333333333
n34_hud:    .asciz "s34.client.enable_hud"
n34_hud0:   .asciz "s34.client.enable_hud.null0"
n34_cross:  .asciz "s34.hud.crosshair.center.white"
n34_icon:   .asciz "s34.hud.hotbar.slot4.leaves.icon"
n34_hb0:    .asciz "s34.hotbar.initial0"
n34_set3:   .asciz "s34.hotbar.set3"
n34_get3:   .asciz "s34.hotbar.get3"
n34_badset: .asciz "s34.hotbar.set9.rejected"
n34_keep3:  .asciz "s34.hotbar.invalid.keeps3"
n34_sesh:   .asciz "s34.session.enable_hud"
n34_apply:  .asciz "s34.session.apply.hotbar2"
n34_step:   .asciz "s34.session.step"
n34_hb5:    .asciz "s34.hotbar.wrap.to5"
n34_m0:     .asciz "s34.map.slot0.grass6"
n34_m2:     .asciz "s34.map.slot2.stone311"
n34_m6:     .asciz "s34.map.slot6.snow314"
n34_m8:     .asciz "s34.map.slot8.clay318"
n34_mbad:   .asciz "s34.map.slot9.zero"
n34_cloud:  .asciz "s34.sky.clouds.returns1"
n34_cpix:   .asciz "s34.sky.clouds.changed>20"
s_hotbar2:  .asciz "hotbar 2"

.macro T34_EQ exp, lbl
    mov     edi, eax
    mov     esi, \exp
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.section .text
.global selftest34_main
.type selftest34_main, @function
selftest34_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 72

    # ---- fake client for pure HUD painting ----
    lea     rdi, [rip + t34_client]
    xor     esi, esi
    mov     edx, 688
    call    rt_memset
    lea     rax, [rip + t34_fb]
    mov     qword ptr [rip + t34_client + T34_CL_FB], rax
    mov     dword ptr [rip + t34_client + T34_CL_W], 128
    mov     dword ptr [rip + t34_client + T34_CL_H], 72
    lea     rdi, [rip + t34_client]
    call    client_enable_hud
    T34_EQ  1, n34_hud
    xor     edi, edi
    call    client_enable_hud
    T34_EQ  0, n34_hud0

    # fill fb with 0x00123456, paint HUD
    lea     rdi, [rip + t34_fb]
    mov     ecx, 128*72
    mov     eax, 0x00123456
    rep stosd
    lea     rdi, [rip + t34_client]
    call    client_paint_hud
    lea     r13, [rip + t34_fb]
    # official 15x15 crosshair -> x0=(128-15)/2=56, y0=(72-15)/2=28; center (63,35)
    mov     eax, dword ptr [r13 + (35*128+63)*4]
    T34_EQ  0x00ffffff, n34_cross
    # slot4 is oak leaves (icon 10): ix=64-88+80=56, iy=72-19=53; compare icon bank (0,4)
    lea     rax, [rip + vg_icon_bank]
    mov     edi, dword ptr [r13 + (57*128+56)*4]
    mov     esi, dword ptr [rax + (10*256 + 4*16 + 0)*4]
    and     esi, 0x00ffffff
    lea     rdx, [rip + n34_icon]
    call    rt_check_eq

    # ---- direct hotbar get/set ----
    lea     r14, [rip + t34_client]
    mov     rdi, r14
    call    client_get_hotbar
    T34_EQ  0, n34_hb0
    mov     rdi, r14
    mov     esi, 3
    call    client_set_hotbar
    T34_EQ  1, n34_set3
    mov     rdi, r14
    call    client_get_hotbar
    T34_EQ  3, n34_get3
    mov     rdi, r14
    mov     esi, 9
    call    client_set_hotbar
    T34_EQ  0, n34_badset
    mov     rdi, r14
    call    client_get_hotbar
    T34_EQ  3, n34_keep3

    # ---- reuse the live session from selftest32 ----
    mov     r12, qword ptr [rip + t32_session]
    test    r12, r12
    jz      .Lt34_no_sess
    mov     rdi, r12
    call    play_session_enable_hud
    mov     rdi, r12
    mov     esi, 3
    # enable_hud returns 1; also force hotbar back to slot 3
    mov     ebx, eax
    call    play_session_client
    mov     r14, rax
    mov     rdi, r14
    mov     esi, 3
    call    client_set_hotbar
    mov     eax, ebx
    T34_EQ  1, n34_sesh
    mov     rdi, r12
    lea     rsi, [rip + s_hotbar2]
    call    play_session_apply_line
    test    eax, eax
    setns   al
    movzx   eax, al
    T34_EQ  1, n34_apply
    mov     rdi, r12
    call    play_session_step
    test    eax, eax
    setge   al
    movzx   eax, al
    T34_EQ  1, n34_step
    mov     rdi, r14
    call    client_get_hotbar
    T34_EQ  5, n34_hb5
    jmp     .Lt34_maps
.Lt34_no_sess:
    xor     eax, eax
    T34_EQ  1, n34_sesh
.Lt34_maps:
    mov     edi, 0
    call    play_session_hotbar_state
    T34_EQ  6, n34_m0
    mov     edi, 2
    call    play_session_hotbar_state
    T34_EQ  311, n34_m2
    mov     edi, 6
    call    play_session_hotbar_state
    T34_EQ  314, n34_m6
    mov     edi, 8
    call    play_session_hotbar_state
    T34_EQ  318, n34_m8
    mov     edi, 9
    call    play_session_hotbar_state
    T34_EQ  0, n34_mbad

    # ---- sky clouds on a static camera looking up ----
    lea     rdi, [rip + t34_cam]
    movsd   xmm0, qword ptr [rip + t34_aspect]
    call    camera_init
    lea     rdi, [rip + t34_cam]
    movsd   xmm0, qword ptr [rip + t34_yaw0]
    movsd   xmm1, qword ptr [rip + t34_up50]
    call    camera_set_rotation
    lea     rdi, [rip + t34_cloud]
    mov     ecx, 64*48
    mov     eax, 0x004080c0
    rep stosd
    lea     rdi, [rip + t34_cam]
    lea     rsi, [rip + t34_cloud]
    mov     edx, 64
    mov     ecx, 48
    call    world_render_sky_clouds
    T34_EQ  1, n34_cloud
    lea     rsi, [rip + t34_cloud]
    xor     ecx, ecx
    xor     ebx, ebx
.Lt34_count:
    cmp     ecx, 64*48
    jge     .Lt34_count_done
    cmp     dword ptr [rsi + rcx*4], 0x004080c0
    je      .Lt34_count_next
    inc     ebx
.Lt34_count_next:
    inc     ecx
    jmp     .Lt34_count
.Lt34_count_done:
    xor     eax, eax
    cmp     ebx, 20
    setg    al
    T34_EQ  1, n34_cpix

    add     rsp, 72
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
