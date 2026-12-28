.include "src/selftest16common.inc"

# Batch AG: squid_ink, rabbit_hop, camel_dash, parrot_dance

.section .rodata
g_cre:      .asciz "ag.create.nonnull"
g_zero:     .asciz "ag.create.zero"
g_clr:      .asciz "ag.clear.zero"
g_gn:       .asciz "ag.null.get_m1"
g_gn0:      .asciz "ag.null.bool0"
g_actn:     .asciz "ag.null.act0"
g_rsn:      .asciz "ag.null.reset0"
g_cpn:      .asciz "ag.copy.null0"
g_cp:       .asciz "ag.copy.1"
g_eq:       .asciz "ag.copy.equals1"
g_eq0:      .asciz "ag.mutated.equals0"
g_cp2:      .asciz "ag.copy.restore1"
g_sern:     .asciz "ag.ser.null0"
g_serc:     .asciz "ag.ser.cap23_0"
g_ser:      .asciz "ag.ser.len24"
g_mg:       .asciz "ag.ser.magic"
g_r12:      .asciz "ag.ser.res12_0"
g_r16:      .asciz "ag.ser.res16_0"
g_r20:      .asciz "ag.ser.res20_0"
g_den:      .asciz "ag.deser.len23_0"
g_dem:      .asciz "ag.deser.magic0"
g_dv:       .asciz "ag.deser.badval0"
g_de:       .asciz "ag.deser.ok"
g_deeq:     .asciz "ag.deser.equals1"

n_sq_can1:  .asciz "squid.can1"
n_sq_sq:    .asciz "squid.squirt1"
n_sq_cd100: .asciz "squid.cd100"
n_sq_sq2:   .asciz "squid.squirt_busy0"
n_sq_can0:  .asciz "squid.can0"
n_sq_done:  .asciz "squid.tick.last1"
n_sq_cd0:   .asciz "squid.cd0"
n_sq_tk0:   .asciz "squid.tick.idle0"
n_sq_sg:    .asciz "squid.ser.cd100"
n_sq_sb:    .asciz "squid.ser.cd101_0"

n_rh_can1:  .asciz "rabbit.can1"
n_rh_st:    .asciz "rabbit.start1"
n_rh_h10:   .asciz "rabbit.hop10"
n_rh_c20:   .asciz "rabbit.cd20"
n_rh_st2:   .asciz "rabbit.start_again0"
n_rh_done:  .asciz "rabbit.10th_tick1"
n_rh_h1:    .asciz "rabbit.after9_hop1"
n_rh_h0:    .asciz "rabbit.hop0"
n_rh_c10:   .asciz "rabbit.after10_cd10"
n_rh_can0:  .asciz "rabbit.can_during_cd0"
n_rh_sg1:   .asciz "rabbit.ser.hop10"
n_rh_sg2:   .asciz "rabbit.ser.cd20"
n_rh_sb1:   .asciz "rabbit.ser.hop11_0"
n_rh_sb2:   .asciz "rabbit.ser.hop0_cd1_0"

n_cm_can1:  .asciz "camel.can1"
n_cm_st:    .asciz "camel.start1"
n_cm_d10:   .asciz "camel.dash10"
n_cm_c55:   .asciz "camel.cd55"
n_cm_st2:   .asciz "camel.start_again0"
n_cm_dn1:   .asciz "camel.is_dashing1"
n_cm_done:  .asciz "camel.10th_tick1"
n_cm_d1:    .asciz "camel.after9_dash1"
n_cm_d0:    .asciz "camel.dash0"
n_cm_c45:   .asciz "camel.after10_cd45"
n_cm_can0:  .asciz "camel.can_during_cd0"
n_cm_dn0:   .asciz "camel.is_dashing0"
n_cm_sg1:   .asciz "camel.ser.dash10"
n_cm_sg2:   .asciz "camel.ser.cd55"
n_cm_sb1:   .asciz "camel.ser.dash11_0"
n_cm_sb2:   .asciz "camel.ser.dash0_cd1_0"

n_pd_dn0:   .asciz "parrot.dancing0"
n_pd_st:    .asciz "parrot.start1"
n_pd_dn1:   .asciz "parrot.dancing1"
n_pd_t80:   .asciz "parrot.timer80"
n_pd_st2:   .asciz "parrot.start_again0"
n_pd_done:  .asciz "parrot.tick.last1"
n_pd_dn0b:  .asciz "parrot.dancing0_end"
n_pd_t0:    .asciz "parrot.timer0"
n_pd_tk0:   .asciz "parrot.tick.idle0"
n_pd_sg1:   .asciz "parrot.ser.dancing1"
n_pd_sg2:   .asciz "parrot.ser.timer80"
n_pd_sb1:   .asciz "parrot.ser.dancing2_0"
n_pd_sb2:   .asciz "parrot.ser.dancing0_timer1_0"

.text
.global selftest16ag_main
.type selftest16ag_main, @function
selftest16ag_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# squid_ink
    call    squid_ink_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    g_cre, 1
    test    r13, r13
    jz      .Lag1
    X1      squid_ink_get_cooldown, g_zero, 0
    X1      squid_ink_can_squirt, n_sq_can1, 1
    X1      squid_ink_squirt, n_sq_sq, 1
    X1      squid_ink_get_cooldown, n_sq_cd100, 100
    X1      squid_ink_squirt, n_sq_sq2, 0
    X1      squid_ink_can_squirt, n_sq_can0, 0
    mov     r14d, 99
.Lag_sq_l1:
    mov     rdi, r13
    call    squid_ink_tick
    dec     r14d
    jnz     .Lag_sq_l1
    X1      squid_ink_tick, n_sq_done, 1
    X1      squid_ink_get_cooldown, n_sq_cd0, 0
    X1      squid_ink_tick, n_sq_tk0, 0
    X1N     squid_ink_get_cooldown, g_gn, -1
    X1N     squid_ink_can_squirt, g_gn0, 0
    X1N     squid_ink_squirt, g_actn, 0
    X1N     squid_ink_tick, g_actn, -1
    X1N     squid_ink_reset, g_rsn, 0
    X1      squid_ink_squirt, n_sq_sq, 1
    call    squid_ink_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    squid_ink_copy
    mov     edi, eax
    XRAW    g_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    squid_ink_copy
    mov     edi, eax
    XRAW    g_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    squid_ink_equals
    mov     edi, eax
    XRAW    g_eq, 1
    mov     rdi, rbx
    call    squid_ink_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    squid_ink_equals
    mov     edi, eax
    XRAW    g_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    squid_ink_copy
    mov     edi, eax
    XRAW    g_cp2, 1
    XSERN   squid_ink_serialize, g_sern, 0
    XSERC   squid_ink_serialize, g_serc, 0
    XSER    squid_ink_serialize, g_ser, 24
    XWORD   g_mg, 0, 0x31495153
    XWORD   n_sq_sg, 4, 100
    XWORD   g_r12, 12, 0
    XWORD   g_r16, 16, 0
    XWORD   g_r20, 20, 0
    mov     dword ptr [r13 + 0], 101
    XSER    squid_ink_serialize, n_sq_sb, 0
    mov     dword ptr [r13 + 0], 100
    XDEN    squid_ink_deserialize, g_den
    XDMG    squid_ink_deserialize, g_dem, 0x31495154
    XDVAL   squid_ink_deserialize, 4, 101, g_dv
    XSER    squid_ink_serialize, g_ser, 24
    XDOK    squid_ink_deserialize, g_de
    mov     rdi, r12
    mov     rsi, r13
    call    squid_ink_equals
    mov     edi, eax
    XRAW    g_deeq, 1
    mov     rdi, r13
    call    squid_ink_clear
    X1      squid_ink_get_cooldown, g_clr, 0
.Lag1:

# rabbit_hop
    call    rabbit_hop_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    g_cre, 1
    test    r13, r13
    jz      .Lag2
    X1      rabbit_hop_get_hop_ticks, g_zero, 0
    X1      rabbit_hop_get_cooldown, g_zero, 0
    X1      rabbit_hop_can_hop, n_rh_can1, 1
    X1      rabbit_hop_start, n_rh_st, 1
    X1      rabbit_hop_get_hop_ticks, n_rh_h10, 10
    X1      rabbit_hop_get_cooldown, n_rh_c20, 20
    X1      rabbit_hop_start, n_rh_st2, 0
    mov     r14d, 9
.Lag_rh_l1:
    mov     rdi, r13
    call    rabbit_hop_tick
    dec     r14d
    jnz     .Lag_rh_l1
    X1      rabbit_hop_get_hop_ticks, n_rh_h1, 1
    X1      rabbit_hop_get_cooldown, n_rh_c10, 11
    X1      rabbit_hop_tick, n_rh_done, 1
    X1      rabbit_hop_get_hop_ticks, n_rh_h0, 0
    X1      rabbit_hop_get_cooldown, n_rh_c10, 10
    X1      rabbit_hop_can_hop, n_rh_can0, 0
    X1N     rabbit_hop_get_hop_ticks, g_gn, -1
    X1N     rabbit_hop_get_cooldown, g_gn, -1
    X1N     rabbit_hop_can_hop, g_gn0, 0
    X1N     rabbit_hop_start, g_actn, 0
    X1N     rabbit_hop_tick, g_actn, -1
    X1N     rabbit_hop_reset, g_rsn, 0
    mov     r14d, 10
.Lag_rh_l2:
    mov     rdi, r13
    call    rabbit_hop_tick
    dec     r14d
    jnz     .Lag_rh_l2
    X1      rabbit_hop_can_hop, n_rh_can1, 1
    X1      rabbit_hop_start, n_rh_st, 1
    call    rabbit_hop_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    rabbit_hop_copy
    mov     edi, eax
    XRAW    g_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    rabbit_hop_copy
    mov     edi, eax
    XRAW    g_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    rabbit_hop_equals
    mov     edi, eax
    XRAW    g_eq, 1
    mov     rdi, rbx
    call    rabbit_hop_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    rabbit_hop_equals
    mov     edi, eax
    XRAW    g_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    rabbit_hop_copy
    mov     edi, eax
    XRAW    g_cp2, 1
    XSERN   rabbit_hop_serialize, g_sern, 0
    XSERC   rabbit_hop_serialize, g_serc, 0
    XSER    rabbit_hop_serialize, g_ser, 24
    XWORD   g_mg, 0, 0x31484252
    XWORD   n_rh_sg1, 4, 10
    XWORD   n_rh_sg2, 8, 20
    XWORD   g_r12, 12, 0
    XWORD   g_r16, 16, 0
    XWORD   g_r20, 20, 0
    mov     dword ptr [r13 + 0], 11
    XSER    rabbit_hop_serialize, n_rh_sb1, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    XSER    rabbit_hop_serialize, n_rh_sb2, 0
    mov     dword ptr [r13 + 0], 10
    mov     dword ptr [r13 + 4], 20
    XDEN    rabbit_hop_deserialize, g_den
    XDMG    rabbit_hop_deserialize, g_dem, 0x31484253
    XDVAL   rabbit_hop_deserialize, 4, 0, g_dv
    XSER    rabbit_hop_serialize, g_ser, 24
    XDOK    rabbit_hop_deserialize, g_de
    mov     rdi, r12
    mov     rsi, r13
    call    rabbit_hop_equals
    mov     edi, eax
    XRAW    g_deeq, 1
    mov     rdi, r13
    call    rabbit_hop_clear
    X1      rabbit_hop_get_hop_ticks, g_clr, 0
    X1      rabbit_hop_get_cooldown, g_clr, 0
.Lag2:

# camel_dash
    call    camel_dash_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    g_cre, 1
    test    r13, r13
    jz      .Lag3
    X1      camel_dash_get_dash_ticks, g_zero, 0
    X1      camel_dash_get_cooldown, g_zero, 0
    X1      camel_dash_is_dashing, n_cm_dn0, 0
    X1      camel_dash_can_dash, n_cm_can1, 1
    X1      camel_dash_start, n_cm_st, 1
    X1      camel_dash_get_dash_ticks, n_cm_d10, 10
    X1      camel_dash_get_cooldown, n_cm_c55, 55
    X1      camel_dash_is_dashing, n_cm_dn1, 1
    X1      camel_dash_start, n_cm_st2, 0
    mov     r14d, 9
.Lag_cm_l1:
    mov     rdi, r13
    call    camel_dash_tick
    dec     r14d
    jnz     .Lag_cm_l1
    X1      camel_dash_get_dash_ticks, n_cm_d1, 1
    X1      camel_dash_tick, n_cm_done, 1
    X1      camel_dash_get_dash_ticks, n_cm_d0, 0
    X1      camel_dash_get_cooldown, n_cm_c45, 45
    X1      camel_dash_is_dashing, n_cm_dn0, 0
    X1      camel_dash_can_dash, n_cm_can0, 0
    X1N     camel_dash_get_dash_ticks, g_gn, -1
    X1N     camel_dash_get_cooldown, g_gn, -1
    X1N     camel_dash_is_dashing, g_gn0, 0
    X1N     camel_dash_can_dash, g_gn0, 0
    X1N     camel_dash_start, g_actn, 0
    X1N     camel_dash_tick, g_actn, -1
    X1N     camel_dash_reset, g_rsn, 0
    mov     r14d, 45
.Lag_cm_l2:
    mov     rdi, r13
    call    camel_dash_tick
    dec     r14d
    jnz     .Lag_cm_l2
    X1      camel_dash_can_dash, n_cm_can1, 1
    X1      camel_dash_start, n_cm_st, 1
    call    camel_dash_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    camel_dash_copy
    mov     edi, eax
    XRAW    g_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    camel_dash_copy
    mov     edi, eax
    XRAW    g_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    camel_dash_equals
    mov     edi, eax
    XRAW    g_eq, 1
    mov     rdi, rbx
    call    camel_dash_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    camel_dash_equals
    mov     edi, eax
    XRAW    g_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    camel_dash_copy
    mov     edi, eax
    XRAW    g_cp2, 1
    XSERN   camel_dash_serialize, g_sern, 0
    XSERC   camel_dash_serialize, g_serc, 0
    XSER    camel_dash_serialize, g_ser, 24
    XWORD   g_mg, 0, 0x31444D43
    XWORD   n_cm_sg1, 4, 10
    XWORD   n_cm_sg2, 8, 55
    XWORD   g_r12, 12, 0
    XWORD   g_r16, 16, 0
    XWORD   g_r20, 20, 0
    mov     dword ptr [r13 + 0], 11
    XSER    camel_dash_serialize, n_cm_sb1, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    XSER    camel_dash_serialize, n_cm_sb2, 0
    mov     dword ptr [r13 + 0], 10
    mov     dword ptr [r13 + 4], 55
    XDEN    camel_dash_deserialize, g_den
    XDMG    camel_dash_deserialize, g_dem, 0x31444D44
    XDVAL   camel_dash_deserialize, 4, 0, g_dv
    XSER    camel_dash_serialize, g_ser, 24
    XDOK    camel_dash_deserialize, g_de
    mov     rdi, r12
    mov     rsi, r13
    call    camel_dash_equals
    mov     edi, eax
    XRAW    g_deeq, 1
    mov     rdi, r13
    call    camel_dash_clear
    X1      camel_dash_get_dash_ticks, g_clr, 0
    X1      camel_dash_get_cooldown, g_clr, 0
.Lag3:

# parrot_dance
    call    parrot_dance_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    g_cre, 1
    test    r13, r13
    jz      .Lag4
    X1      parrot_dance_get_dancing, g_zero, 0
    X1      parrot_dance_get_timer, g_zero, 0
    X1      parrot_dance_is_dancing, n_pd_dn0, 0
    X1      parrot_dance_start, n_pd_st, 1
    X1      parrot_dance_get_dancing, n_pd_dn1, 1
    X1      parrot_dance_get_timer, n_pd_t80, 80
    X1      parrot_dance_start, n_pd_st2, 0
    mov     r14d, 79
.Lag_pd_l1:
    mov     rdi, r13
    call    parrot_dance_tick
    dec     r14d
    jnz     .Lag_pd_l1
    X1      parrot_dance_tick, n_pd_done, 1
    X1      parrot_dance_get_dancing, n_pd_dn0b, 0
    X1      parrot_dance_get_timer, n_pd_t0, 0
    X1      parrot_dance_tick, n_pd_tk0, 0
    X1N     parrot_dance_get_dancing, g_gn, -1
    X1N     parrot_dance_get_timer, g_gn, -1
    X1N     parrot_dance_is_dancing, g_gn0, 0
    X1N     parrot_dance_start, g_actn, 0
    X1N     parrot_dance_tick, g_actn, -1
    X1N     parrot_dance_reset, g_rsn, 0
    X1      parrot_dance_start, n_pd_st, 1
    call    parrot_dance_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    parrot_dance_copy
    mov     edi, eax
    XRAW    g_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    parrot_dance_copy
    mov     edi, eax
    XRAW    g_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    parrot_dance_equals
    mov     edi, eax
    XRAW    g_eq, 1
    mov     rdi, rbx
    call    parrot_dance_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    parrot_dance_equals
    mov     edi, eax
    XRAW    g_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    parrot_dance_copy
    mov     edi, eax
    XRAW    g_cp2, 1
    XSERN   parrot_dance_serialize, g_sern, 0
    XSERC   parrot_dance_serialize, g_serc, 0
    XSER    parrot_dance_serialize, g_ser, 24
    XWORD   g_mg, 0, 0x31445250
    XWORD   n_pd_sg1, 4, 1
    XWORD   n_pd_sg2, 8, 80
    XWORD   g_r12, 12, 0
    XWORD   g_r16, 16, 0
    XWORD   g_r20, 20, 0
    mov     dword ptr [r13 + 0], 2
    XSER    parrot_dance_serialize, n_pd_sb1, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    XSER    parrot_dance_serialize, n_pd_sb2, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 80
    XDEN    parrot_dance_deserialize, g_den
    XDMG    parrot_dance_deserialize, g_dem, 0x31445251
    XDVAL   parrot_dance_deserialize, 4, 2, g_dv
    XSER    parrot_dance_serialize, g_ser, 24
    XDOK    parrot_dance_deserialize, g_de
    mov     rdi, r12
    mov     rsi, r13
    call    parrot_dance_equals
    mov     edi, eax
    XRAW    g_deeq, 1
    mov     rdi, r13
    call    parrot_dance_clear
    X1      parrot_dance_get_dancing, g_clr, 0
    X1      parrot_dance_get_timer, g_clr, 0
.Lag4:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
