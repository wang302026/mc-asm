.include "src/selftest16common.inc"

# Batch AO: wire_signal, glow_lichen, portal_wait, slime_bounce

.section .rodata
m_cre:      .asciz "ao.create.nonnull"
m_zero:     .asciz "ao.create.zero"
m_clr:      .asciz "ao.clear.zero"
m_gn:       .asciz "ao.null.get_m1"
m_gn0:      .asciz "ao.null.bool0"
m_actn:     .asciz "ao.null.act0"
m_rsn:      .asciz "ao.null.reset0"
m_cpn:      .asciz "ao.copy.null0"
m_cp:       .asciz "ao.copy.1"
m_eq:       .asciz "ao.copy.equals1"
m_eq0:      .asciz "ao.mutated.equals0"
m_cp2:      .asciz "ao.copy.restore1"
m_sern:     .asciz "ao.ser.null0"
m_serc:     .asciz "ao.ser.cap23_0"
m_ser:      .asciz "ao.ser.len24"
m_mg:       .asciz "ao.ser.magic"
m_r12:      .asciz "ao.ser.res12_0"
m_r16:      .asciz "ao.ser.res16_0"
m_r20:      .asciz "ao.ser.res20_0"
m_den:      .asciz "ao.deser.len23_0"
m_dem:      .asciz "ao.deser.magic0"
m_dv:       .asciz "ao.deser.badval0"
m_de:       .asciz "ao.deser.ok"
m_deeq:     .asciz "ao.deser.equals1"

n_ws_sp16:  .asciz "wire.set_power16_0"
n_ws_sp7:   .asciz "wire.set_power7_1"
n_ws_p7:    .asciz "wire.power7"
n_ws_sp7b:  .asciz "wire.set_power7_again0"
n_ws_rd:    .asciz "wire.request_decay1"
n_ws_d1:    .asciz "wire.decay1"
n_ws_rd2:   .asciz "wire.request_decay_again0"
n_ws_p6:    .asciz "wire.power6"
n_ws_p1:    .asciz "wire.power1"
n_ws_done:  .asciz "wire.last_tick1"
n_ws_p0:    .asciz "wire.power0"
n_ws_d0:    .asciz "wire.decay0"
n_ws_tk0:   .asciz "wire.tick_idle0"
n_ws_rst:   .asciz "wire.reset1"
n_ws_sg1:   .asciz "wire.ser.power5"
n_ws_sg2:   .asciz "wire.ser.decay1"
n_ws_sb1:   .asciz "wire.ser.decay1_power0_0"
n_ws_sb2:   .asciz "wire.ser.power16_0"

n_gl_hf0:   .asciz "lichen.has_face0_0"
n_gl_af6:   .asciz "lichen.add_face6_0"
n_gl_ss0:   .asciz "lichen.start_spread_empty_0"
n_gl_af2:   .asciz "lichen.add_face2_1"
n_gl_hf2:   .asciz "lichen.has_face2_1"
n_gl_af2b:  .asciz "lichen.add_face2_again0"
n_gl_ss1:   .asciz "lichen.start_spread1"
n_gl_cd20:  .asciz "lichen.cooldown20"
n_gl_ss2:   .asciz "lichen.start_spread_again0"
n_gl_cd1:   .asciz "lichen.cooldown1"
n_gl_done:  .asciz "lichen.tick_last1"
n_gl_cd0:   .asciz "lichen.cooldown0"
n_gl_f63:   .asciz "lichen.faces63"
n_gl_ss63:  .asciz "lichen.start_spread_full_0"
n_gl_rst:   .asciz "lichen.reset1"
n_gl_sg1:   .asciz "lichen.ser.faces1"
n_gl_sg2:   .asciz "lichen.ser.cooldown20"
n_gl_sb1:   .asciz "lichen.ser.faces64_0"
n_gl_sb2:   .asciz "lichen.ser.cooldown21_0"

n_pw_st:    .asciz "portalwait.start1"
n_pw_act1:  .asciz "portalwait.active1"
n_pw_t80:   .asciz "portalwait.timer80"
n_pw_st2:   .asciz "portalwait.start_again0"
n_pw_t1:    .asciz "portalwait.timer1"
n_pw_done:  .asciz "portalwait.last_tick1"
n_pw_act0:  .asciz "portalwait.active0"
n_pw_t0:    .asciz "portalwait.timer0"
n_pw_ab0:   .asciz "portalwait.abort_inactive0"
n_pw_st3:   .asciz "portalwait.start_again1"
n_pw_ab1:   .asciz "portalwait.abort1"
n_pw_tk0:   .asciz "portalwait.tick_idle0"
n_pw_sg1:   .asciz "portalwait.ser.active1"
n_pw_sg2:   .asciz "portalwait.ser.timer79"
n_pw_sb1:   .asciz "portalwait.ser.active0_timer1_0"
n_pw_sb2:   .asciz "portalwait.ser.timer81_0"

n_sb_st:    .asciz "slime.start1"
n_sb_b1:    .asciz "slime.bounce1"
n_sb_s10:   .asciz "slime.squish10"
n_sb_st2:   .asciz "slime.start_again0"
n_sb_s1:    .asciz "slime.squish1"
n_sb_done:  .asciz "slime.last_tick1"
n_sb_b0:    .asciz "slime.bounce0"
n_sb_s0:    .asciz "slime.squish0"
n_sb_tk0:   .asciz "slime.tick_idle0"
n_sb_sg1:   .asciz "slime.ser.bounce1"
n_sb_sg2:   .asciz "slime.ser.squish10"
n_sb_sb1:   .asciz "slime.ser.bounce0_squish1_0"
n_sb_sb2:   .asciz "slime.ser.squish11_0"

.text
.global selftest16ao_main
.type selftest16ao_main, @function
selftest16ao_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# wire_signal
    call    wire_signal_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Lao1
    X1      wire_signal_get_power, m_zero, 0
    X1      wire_signal_get_should_decay, m_zero, 0
    X2      wire_signal_set_power, 16, n_ws_sp16, 0
    X2      wire_signal_set_power, 7, n_ws_sp7, 1
    X1      wire_signal_get_power, n_ws_p7, 7
    X2      wire_signal_set_power, 7, n_ws_sp7b, 0
    X1      wire_signal_request_decay, n_ws_rd, 1
    X1      wire_signal_get_should_decay, n_ws_d1, 1
    X1      wire_signal_request_decay, n_ws_rd2, 0
    X1      wire_signal_tick, n_ws_d1, 1
    X1      wire_signal_get_power, n_ws_p6, 6
    mov     r14d, 5
.Lao_ws_l1:
    mov     rdi, r13
    call    wire_signal_tick
    dec     r14d
    jnz     .Lao_ws_l1
    X1      wire_signal_get_power, n_ws_p1, 1
    X1      wire_signal_tick, n_ws_done, 1
    X1      wire_signal_get_power, n_ws_p0, 0
    X1      wire_signal_get_should_decay, n_ws_d0, 0
    X1      wire_signal_tick, n_ws_tk0, 0
    X1      wire_signal_request_decay, n_ws_tk0, 0
    X1      wire_signal_reset, n_ws_rst, 1
    X1N     wire_signal_get_power, m_gn, -1
    X1N     wire_signal_get_should_decay, m_gn, -1
    X2N     wire_signal_set_power, 1, m_actn, 0
    X1N     wire_signal_request_decay, m_actn, 0
    X1N     wire_signal_tick, m_actn, 0
    X1N     wire_signal_reset, m_rsn, 0
    X2      wire_signal_set_power, 5, n_ws_sp7, 1
    X1      wire_signal_request_decay, n_ws_rd, 1
    call    wire_signal_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    wire_signal_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    wire_signal_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    wire_signal_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    wire_signal_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    wire_signal_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    wire_signal_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   wire_signal_serialize, m_sern, 0
    XSERC   wire_signal_serialize, m_serc, 0
    XSER    wire_signal_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x31475357
    XWORD   n_ws_sg1, 4, 5
    XWORD   n_ws_sg2, 8, 1
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 0
    XSER    wire_signal_serialize, n_ws_sb1, 0
    mov     dword ptr [r13 + 0], 16
    mov     dword ptr [r13 + 4], 0
    XSER    wire_signal_serialize, n_ws_sb2, 0
    mov     dword ptr [r13 + 0], 5
    mov     dword ptr [r13 + 4], 1
    XDEN    wire_signal_deserialize, m_den
    XDMG    wire_signal_deserialize, m_dem, 0x31475358
    XDVAL   wire_signal_deserialize, 4, 16, m_dv
    XSER    wire_signal_serialize, m_ser, 24
    XDOK    wire_signal_deserialize, m_de
    mov     rdi, r12
    mov     rsi, r13
    call    wire_signal_equals
    mov     edi, eax
    XRAW    m_deeq, 1
    mov     rdi, r13
    call    wire_signal_clear
    X1      wire_signal_get_power, m_clr, 0
    X1      wire_signal_get_should_decay, m_clr, 0
.Lao1:

# glow_lichen
    call    glow_lichen_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Lao2
    X1      glow_lichen_get_faces, m_zero, 0
    X1      glow_lichen_has_face, n_gl_hf0, 0
    X2      glow_lichen_add_face, 6, n_gl_af6, 0
    X1      glow_lichen_start_spread, n_gl_ss0, 0
    X2      glow_lichen_add_face, 2, n_gl_af2, 1
    X2      glow_lichen_has_face, 2, n_gl_hf2, 1
    X2      glow_lichen_add_face, 2, n_gl_af2b, 0
    X1      glow_lichen_start_spread, n_gl_ss1, 1
    X1      glow_lichen_get_cooldown, n_gl_cd20, 20
    X1      glow_lichen_start_spread, n_gl_ss2, 0
    mov     r14d, 19
.Lao_gl_l1:
    mov     rdi, r13
    call    glow_lichen_tick
    dec     r14d
    jnz     .Lao_gl_l1
    X1      glow_lichen_get_cooldown, n_gl_cd1, 1
    X1      glow_lichen_tick, n_gl_done, 1
    X1      glow_lichen_get_cooldown, n_gl_cd0, 0
    X1      glow_lichen_tick, n_gl_done, 0
    X2      glow_lichen_add_face, 0, n_gl_af2, 1
    X2      glow_lichen_add_face, 1, n_gl_af2, 1
    X2      glow_lichen_add_face, 3, n_gl_af2, 1
    X2      glow_lichen_add_face, 4, n_gl_af2, 1
    X2      glow_lichen_add_face, 5, n_gl_af2, 1
    X1      glow_lichen_get_faces, n_gl_f63, 63
    X1      glow_lichen_start_spread, n_gl_ss63, 0
    X1      glow_lichen_reset, n_gl_rst, 1
    X1N     glow_lichen_get_faces, m_gn, -1
    X1N     glow_lichen_get_cooldown, m_gn, -1
    X1N     glow_lichen_start_spread, m_actn, 0
    X1N     glow_lichen_tick, m_actn, -1
    X2N     glow_lichen_add_face, 0, m_actn, 0
    X2N     glow_lichen_has_face, 0, m_gn0, 0
    X1N     glow_lichen_reset, m_rsn, 0
    X2      glow_lichen_add_face, 0, n_gl_af2, 1
    X1      glow_lichen_start_spread, n_gl_ss1, 1
    call    glow_lichen_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    glow_lichen_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    glow_lichen_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    glow_lichen_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    glow_lichen_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    glow_lichen_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    glow_lichen_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   glow_lichen_serialize, m_sern, 0
    XSERC   glow_lichen_serialize, m_serc, 0
    XSER    glow_lichen_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x314E4C47
    XWORD   n_gl_sg1, 4, 1
    XWORD   n_gl_sg2, 8, 20
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 64
    XSER    glow_lichen_serialize, n_gl_sb1, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 21
    XSER    glow_lichen_serialize, n_gl_sb2, 0
    mov     dword ptr [r13 + 4], 20
    XDEN    glow_lichen_deserialize, m_den
    XDMG    glow_lichen_deserialize, m_dem, 0x314E4C48
    XDVAL   glow_lichen_deserialize, 4, 64, m_dv
    XSER    glow_lichen_serialize, m_ser, 24
    XDOK    glow_lichen_deserialize, m_de
    mov     rdi, r12
    mov     rsi, r13
    call    glow_lichen_equals
    mov     edi, eax
    XRAW    m_deeq, 1
    mov     rdi, r13
    call    glow_lichen_clear
    X1      glow_lichen_get_faces, m_clr, 0
    X1      glow_lichen_get_cooldown, m_clr, 0
.Lao2:

# portal_wait
    call    portal_wait_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Lao3
    X1      portal_wait_get_active, m_zero, 0
    X1      portal_wait_get_timer, m_zero, 0
    X1      portal_wait_is_active, n_pw_act0, 0
    X1      portal_wait_abort, n_pw_ab0, 0
    X1      portal_wait_tick, n_pw_tk0, 0
    X1      portal_wait_start, n_pw_st, 1
    X1      portal_wait_get_active, n_pw_act1, 1
    X1      portal_wait_get_timer, n_pw_t80, 80
    X1      portal_wait_is_active, n_pw_act1, 1
    X1      portal_wait_start, n_pw_st2, 0
    mov     r14d, 79
.Lao_pw_l1:
    mov     rdi, r13
    call    portal_wait_tick
    dec     r14d
    jnz     .Lao_pw_l1
    X1      portal_wait_get_timer, n_pw_t1, 1
    X1      portal_wait_get_active, n_pw_act1, 1
    X1      portal_wait_tick, n_pw_done, 1
    X1      portal_wait_get_timer, n_pw_t0, 0
    X1      portal_wait_get_active, n_pw_act0, 0
    X1      portal_wait_tick, n_pw_tk0, 0
    X1      portal_wait_start, n_pw_st3, 1
    X1      portal_wait_abort, n_pw_ab1, 1
    X1      portal_wait_get_timer, n_pw_t0, 0
    X1      portal_wait_get_active, n_pw_act0, 0
    X1      portal_wait_abort, n_pw_ab0, 0
    X1      portal_wait_reset, n_pw_st, 1
    X1N     portal_wait_get_active, m_gn, -1
    X1N     portal_wait_get_timer, m_gn, -1
    X1N     portal_wait_is_active, m_gn0, 0
    X1N     portal_wait_start, m_actn, 0
    X1N     portal_wait_abort, m_actn, 0
    X1N     portal_wait_tick, m_actn, -1
    X1N     portal_wait_reset, m_rsn, 0
    X1      portal_wait_start, n_pw_st, 1
    mov     rdi, r13
    call    portal_wait_tick
    call    portal_wait_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    portal_wait_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    portal_wait_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    portal_wait_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    portal_wait_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    portal_wait_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    portal_wait_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   portal_wait_serialize, m_sern, 0
    XSERC   portal_wait_serialize, m_serc, 0
    XSER    portal_wait_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x31545750
    XWORD   n_pw_sg1, 4, 1
    XWORD   n_pw_sg2, 8, 79
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 0
    XSER    portal_wait_serialize, n_pw_sb1, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 81
    XSER    portal_wait_serialize, n_pw_sb2, 0
    mov     dword ptr [r13 + 4], 79
    XDEN    portal_wait_deserialize, m_den
    XDMG    portal_wait_deserialize, m_dem, 0x31545751
    XDVAL   portal_wait_deserialize, 8, 81, m_dv
    XSER    portal_wait_serialize, m_ser, 24
    XDOK    portal_wait_deserialize, m_de
    mov     rdi, r12
    mov     rsi, r13
    call    portal_wait_equals
    mov     edi, eax
    XRAW    m_deeq, 1
    mov     rdi, r13
    call    portal_wait_clear
    X1      portal_wait_get_active, m_clr, 0
    X1      portal_wait_get_timer, m_clr, 0
.Lao3:

# slime_bounce
    call    slime_bounce_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Lao4
    X1      slime_bounce_get_bounce, m_zero, 0
    X1      slime_bounce_get_squish, m_zero, 0
    X1      slime_bounce_tick, n_sb_tk0, 0
    X1      slime_bounce_start, n_sb_st, 1
    X1      slime_bounce_get_bounce, n_sb_b1, 1
    X1      slime_bounce_get_squish, n_sb_s10, 10
    X1      slime_bounce_start, n_sb_st2, 0
    mov     r14d, 9
.Lao_sb_l1:
    mov     rdi, r13
    call    slime_bounce_tick
    dec     r14d
    jnz     .Lao_sb_l1
    X1      slime_bounce_get_squish, n_sb_s1, 1
    X1      slime_bounce_get_bounce, n_sb_b1, 1
    X1      slime_bounce_tick, n_sb_done, 1
    X1      slime_bounce_get_squish, n_sb_s0, 0
    X1      slime_bounce_get_bounce, n_sb_b0, 0
    X1      slime_bounce_tick, n_sb_tk0, 0
    X1      slime_bounce_reset, n_sb_st, 1
    X1N     slime_bounce_get_bounce, m_gn, -1
    X1N     slime_bounce_get_squish, m_gn, -1
    X1N     slime_bounce_start, m_actn, 0
    X1N     slime_bounce_tick, m_actn, -1
    X1N     slime_bounce_reset, m_rsn, 0
    X1      slime_bounce_start, n_sb_st, 1
    call    slime_bounce_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    slime_bounce_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    slime_bounce_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    slime_bounce_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    slime_bounce_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    slime_bounce_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    slime_bounce_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   slime_bounce_serialize, m_sern, 0
    XSERC   slime_bounce_serialize, m_serc, 0
    XSER    slime_bounce_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x31424D53
    XWORD   n_sb_sg1, 4, 1
    XWORD   n_sb_sg2, 8, 10
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 0
    XSER    slime_bounce_serialize, n_sb_sb1, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 11
    XSER    slime_bounce_serialize, n_sb_sb2, 0
    mov     dword ptr [r13 + 4], 10
    XDEN    slime_bounce_deserialize, m_den
    XDMG    slime_bounce_deserialize, m_dem, 0x31424D54
    XDVAL   slime_bounce_deserialize, 8, 11, m_dv
    XSER    slime_bounce_serialize, m_ser, 24
    XDOK    slime_bounce_deserialize, m_de
    mov     rdi, r12
    mov     rsi, r13
    call    slime_bounce_equals
    mov     edi, eax
    XRAW    m_deeq, 1
    mov     rdi, r13
    call    slime_bounce_clear
    X1      slime_bounce_get_bounce, m_clr, 0
    X1      slime_bounce_get_squish, m_clr, 0
.Lao4:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
