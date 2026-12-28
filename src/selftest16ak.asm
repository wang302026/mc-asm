.include "src/selftest16common.inc"

# Batch AK: sculk_sensor_listener, frame_rotation, candle_count, door_state

.section .rodata
k_cre:      .asciz "ak.create.nonnull"
k_zero:     .asciz "ak.create.zero"
k_clr:      .asciz "ak.clear.zero"
k_gn:       .asciz "ak.null.get_m1"
k_gn0:      .asciz "ak.null.bool0"
k_actn:     .asciz "ak.null.act0"
k_rsn:      .asciz "ak.null.reset0"
k_cpn:      .asciz "ak.copy.null0"
k_cp:       .asciz "ak.copy.1"
k_eq:       .asciz "ak.copy.equals1"
k_eq0:      .asciz "ak.mutated.equals0"
k_cp2:      .asciz "ak.copy.restore1"
k_sern:     .asciz "ak.ser.null0"
k_serc:     .asciz "ak.ser.cap23_0"
k_ser:      .asciz "ak.ser.len24"
k_mg:       .asciz "ak.ser.magic"
k_r12:      .asciz "ak.ser.res12_0"
k_r16:      .asciz "ak.ser.res16_0"
k_r20:      .asciz "ak.ser.res20_0"
k_den:      .asciz "ak.deser.len23_0"
k_dem:      .asciz "ak.deser.magic0"
k_dv:       .asciz "ak.deser.badval0"
k_de:       .asciz "ak.deser.ok"
k_deeq:     .asciz "ak.deser.equals1"

n_sl_ia0:   .asciz "sculkl.is_active0"
n_sl_h0:    .asciz "sculkl.hear0_0"
n_sl_h20:   .asciz "sculkl.hear20_1"
n_sl_p15:   .asciz "sculkl.power15"
n_sl_cd40:  .asciz "sculkl.cd40"
n_sl_ia1:   .asciz "sculkl.is_active1"
n_sl_hb:    .asciz "sculkl.hear_busy0"
n_sl_p15b:  .asciz "sculkl.after39_power15"
n_sl_cd1:   .asciz "sculkl.after39_cd1"
n_sl_done:  .asciz "sculkl.40th_tick1"
n_sl_p0:    .asciz "sculkl.power0"
n_sl_cd0:   .asciz "sculkl.cd0"
n_sl_tk0:   .asciz "sculkl.tick_idle0"
n_sl_h7:    .asciz "sculkl.hear7_1"
n_sl_sg1:   .asciz "sculkl.ser.power7"
n_sl_sg2:   .asciz "sculkl.ser.cd40"
n_sl_sb1:   .asciz "sculkl.ser.power16_0"
n_sl_sb2:   .asciz "sculkl.ser.power0_cd1_0"

n_fr_rt:    .asciz "frame.rotate1"
n_fr_r1:    .asciz "frame.rotation1"
n_fr_wrap:  .asciz "frame.wrap_after8_to0"
n_fr_set7:  .asciz "frame.set7_1"
n_fr_g7:    .asciz "frame.rotation7"
n_fr_rt2:   .asciz "frame.rotate_wrap1"
n_fr_g0:    .asciz "frame.rotation0"
n_fr_set8:  .asciz "frame.set8_0"
n_fr_same:  .asciz "frame.set_same0"
n_fr_set5:  .asciz "frame.set5_1"
n_fr_g5:    .asciz "frame.rotation5"
n_fr_sg:    .asciz "frame.ser.rotation5"
n_fr_sb:    .asciz "frame.ser.rotation8_0"

n_cd_c1:    .asciz "candle.candles1"
n_cd_ct0:   .asciz "candle.lit0"
n_cd_il0:   .asciz "candle.is_lit0"
n_cd_ad:    .asciz "candle.add_1"
n_cd_2:     .asciz "candle.candles2"
n_cd_3:     .asciz "candle.candles3"
n_cd_4:     .asciz "candle.candles4"
n_cd_ad0:   .asciz "candle.add_at4_0"
n_cd_sl0:   .asciz "candle.set_lit0_same0"
n_cd_sl1:   .asciz "candle.set_lit1_1"
n_cd_l1:    .asciz "candle.lit1"
n_cd_il1:   .asciz "candle.is_lit1"
n_cd_sl1b:  .asciz "candle.set_lit1_again0"
n_cd_sl2:   .asciz "candle.set_lit2_same1_0"
n_cd_off:   .asciz "candle.set_lit0_1"
n_cd_l0:    .asciz "candle.lit0_off"
n_cd_sg1:   .asciz "candle.ser.candles4"
n_cd_sg2:   .asciz "candle.ser.lit1"
n_cd_sb1:   .asciz "candle.ser.candles0_0"
n_cd_sb2:   .asciz "candle.ser.candles5_0"

n_dr_io0:   .asciz "door.is_open0"
n_dr_tg1:   .asciz "door.toggle1"
n_dr_o1:    .asciz "door.open1"
n_dr_io1:   .asciz "door.is_open1"
n_dr_tg2:   .asciz "door.toggle_again1"
n_dr_o0:    .asciz "door.open0"
n_dr_tg3:   .asciz "door.toggle_back1"
n_dr_o1b:   .asciz "door.open1_again"
n_dr_pw1:   .asciz "door.set_powered1_1"
n_dr_pwv1:  .asciz "door.powered1"
n_dr_pw1b:  .asciz "door.set_powered1_again0"
n_dr_pw2:   .asciz "door.set_powered2_0"
n_dr_pw0:   .asciz "door.set_powered0_1"
n_dr_pwv0:  .asciz "door.powered0"
n_dr_sg1:   .asciz "door.ser.open1"
n_dr_sg2:   .asciz "door.ser.powered0"
n_dr_sb1:   .asciz "door.ser.open2_0"
n_dr_sb2:   .asciz "door.ser.powered2_0"

.text
.global selftest16ak_main
.type selftest16ak_main, @function
selftest16ak_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# sculk_sensor_listener
    call    sculk_sensor_listener_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    k_cre, 1
    test    r13, r13
    jz      .Lak1
    X1      sculk_sensor_listener_get_power, k_zero, 0
    X1      sculk_sensor_listener_get_cooldown, k_zero, 0
    X1      sculk_sensor_listener_is_active, n_sl_ia0, 0
    X1      sculk_sensor_listener_tick, k_zero, 0
    X2      sculk_sensor_listener_hear, 0, n_sl_h0, 0
    X2      sculk_sensor_listener_hear, 20, n_sl_h20, 1
    X1      sculk_sensor_listener_get_power, n_sl_p15, 15
    X1      sculk_sensor_listener_get_cooldown, n_sl_cd40, 40
    X1      sculk_sensor_listener_is_active, n_sl_ia1, 1
    X2      sculk_sensor_listener_hear, 5, n_sl_hb, 0
    mov     r14d, 39
.Lak_sl_l1:
    mov     rdi, r13
    call    sculk_sensor_listener_tick
    dec     r14d
    jnz     .Lak_sl_l1
    X1      sculk_sensor_listener_get_power, n_sl_p15b, 15
    X1      sculk_sensor_listener_get_cooldown, n_sl_cd1, 1
    X1      sculk_sensor_listener_tick, n_sl_done, 1
    X1      sculk_sensor_listener_get_power, n_sl_p0, 0
    X1      sculk_sensor_listener_get_cooldown, n_sl_cd0, 0
    X1      sculk_sensor_listener_tick, n_sl_tk0, 0
    X1N     sculk_sensor_listener_get_power, k_gn, -1
    X1N     sculk_sensor_listener_get_cooldown, k_gn, -1
    X1N     sculk_sensor_listener_is_active, k_gn0, 0
    X2N     sculk_sensor_listener_hear, 5, k_actn, 0
    X1N     sculk_sensor_listener_tick, k_actn, -1
    X1N     sculk_sensor_listener_reset, k_rsn, 0
    X2      sculk_sensor_listener_hear, 7, n_sl_h7, 1
    call    sculk_sensor_listener_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    sculk_sensor_listener_copy
    mov     edi, eax
    XRAW    k_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    sculk_sensor_listener_copy
    mov     edi, eax
    XRAW    k_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    sculk_sensor_listener_equals
    mov     edi, eax
    XRAW    k_eq, 1
    mov     rdi, rbx
    call    sculk_sensor_listener_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    sculk_sensor_listener_equals
    mov     edi, eax
    XRAW    k_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    sculk_sensor_listener_copy
    mov     edi, eax
    XRAW    k_cp2, 1
    XSERN   sculk_sensor_listener_serialize, k_sern, 0
    XSERC   sculk_sensor_listener_serialize, k_serc, 0
    XSER    sculk_sensor_listener_serialize, k_ser, 24
    XWORD   k_mg, 0, 0x314C5353
    XWORD   n_sl_sg1, 4, 7
    XWORD   n_sl_sg2, 8, 40
    XWORD   k_r12, 12, 0
    XWORD   k_r16, 16, 0
    XWORD   k_r20, 20, 0
    mov     dword ptr [r13 + 0], 16
    XSER    sculk_sensor_listener_serialize, n_sl_sb1, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    XSER    sculk_sensor_listener_serialize, n_sl_sb2, 0
    mov     dword ptr [r13 + 0], 7
    mov     dword ptr [r13 + 4], 40
    XDEN    sculk_sensor_listener_deserialize, k_den
    XDMG    sculk_sensor_listener_deserialize, k_dem, 0x314C5354
    XDVAL   sculk_sensor_listener_deserialize, 4, 16, k_dv
    XSER    sculk_sensor_listener_serialize, k_ser, 24
    XDOK    sculk_sensor_listener_deserialize, k_de
    mov     rdi, r12
    mov     rsi, r13
    call    sculk_sensor_listener_equals
    mov     edi, eax
    XRAW    k_deeq, 1
    mov     rdi, r13
    call    sculk_sensor_listener_clear
    X1      sculk_sensor_listener_get_power, k_clr, 0
    X1      sculk_sensor_listener_get_cooldown, k_clr, 0
.Lak1:

# frame_rotation
    call    frame_rotation_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    k_cre, 1
    test    r13, r13
    jz      .Lak2
    X1      frame_rotation_get_rotation, k_zero, 0
    X1      frame_rotation_rotate, n_fr_rt, 1
    X1      frame_rotation_get_rotation, n_fr_r1, 1
    mov     r14d, 7
.Lak_fr_l1:
    mov     rdi, r13
    call    frame_rotation_rotate
    dec     r14d
    jnz     .Lak_fr_l1
    X1      frame_rotation_get_rotation, n_fr_wrap, 0
    X2      frame_rotation_set, 7, n_fr_set7, 1
    X1      frame_rotation_get_rotation, n_fr_g7, 7
    X1      frame_rotation_rotate, n_fr_rt2, 1
    X1      frame_rotation_get_rotation, n_fr_g0, 0
    X2      frame_rotation_set, 8, n_fr_set8, 0
    X2      frame_rotation_set, 0, n_fr_same, 0
    X2      frame_rotation_set, 5, n_fr_set5, 1
    X1      frame_rotation_get_rotation, n_fr_g5, 5
    X1N     frame_rotation_get_rotation, k_gn, -1
    X1N     frame_rotation_rotate, k_actn, -1
    X2N     frame_rotation_set, 1, k_actn, 0
    X1N     frame_rotation_reset, k_rsn, 0
    call    frame_rotation_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    frame_rotation_copy
    mov     edi, eax
    XRAW    k_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    frame_rotation_copy
    mov     edi, eax
    XRAW    k_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    frame_rotation_equals
    mov     edi, eax
    XRAW    k_eq, 1
    mov     rdi, rbx
    call    frame_rotation_rotate
    mov     rdi, rbx
    mov     rsi, r13
    call    frame_rotation_equals
    mov     edi, eax
    XRAW    k_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    frame_rotation_copy
    mov     edi, eax
    XRAW    k_cp2, 1
    XSERN   frame_rotation_serialize, k_sern, 0
    XSERC   frame_rotation_serialize, k_serc, 0
    XSER    frame_rotation_serialize, k_ser, 24
    XWORD   k_mg, 0, 0x314D5246
    XWORD   n_fr_sg, 4, 5
    XWORD   k_r12, 12, 0
    XWORD   k_r16, 16, 0
    XWORD   k_r20, 20, 0
    mov     dword ptr [r13 + 0], 8
    XSER    frame_rotation_serialize, n_fr_sb, 0
    mov     dword ptr [r13 + 0], 5
    XDEN    frame_rotation_deserialize, k_den
    XDMG    frame_rotation_deserialize, k_dem, 0x314D5247
    XDVAL   frame_rotation_deserialize, 4, 8, k_dv
    XSER    frame_rotation_serialize, k_ser, 24
    XDOK    frame_rotation_deserialize, k_de
    mov     rdi, r12
    mov     rsi, r13
    call    frame_rotation_equals
    mov     edi, eax
    XRAW    k_deeq, 1
    mov     rdi, r13
    call    frame_rotation_clear
    X1      frame_rotation_get_rotation, k_clr, 0
.Lak2:

# candle_count
    call    candle_count_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    k_cre, 1
    test    r13, r13
    jz      .Lak3
    X1      candle_count_get_candles, n_cd_c1, 1
    X1      candle_count_get_lit, n_cd_ct0, 0
    X1      candle_count_is_lit, n_cd_il0, 0
    X1      candle_count_add, n_cd_ad, 1
    X1      candle_count_get_candles, n_cd_2, 2
    X1      candle_count_add, n_cd_ad, 1
    X1      candle_count_get_candles, n_cd_3, 3
    X1      candle_count_add, n_cd_ad, 1
    X1      candle_count_get_candles, n_cd_4, 4
    X1      candle_count_add, n_cd_ad0, 0
    X2      candle_count_set_lit, 0, n_cd_sl0, 0
    X2      candle_count_set_lit, 1, n_cd_sl1, 1
    X1      candle_count_get_lit, n_cd_l1, 1
    X1      candle_count_is_lit, n_cd_il1, 1
    X2      candle_count_set_lit, 1, n_cd_sl1b, 0
    X2      candle_count_set_lit, 2, n_cd_sl2, 0
    X2      candle_count_set_lit, 0, n_cd_off, 1
    X1      candle_count_get_lit, n_cd_l0, 0
    X1N     candle_count_get_candles, k_gn, -1
    X1N     candle_count_get_lit, k_gn, -1
    X1N     candle_count_is_lit, k_gn0, 0
    X1N     candle_count_add, k_actn, 0
    X2N     candle_count_set_lit, 1, k_actn, 0
    X1N     candle_count_reset, k_rsn, 0
    X2      candle_count_set_lit, 1, n_cd_sl1, 1
    call    candle_count_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    candle_count_copy
    mov     edi, eax
    XRAW    k_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    candle_count_copy
    mov     edi, eax
    XRAW    k_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    candle_count_equals
    mov     edi, eax
    XRAW    k_eq, 1
    mov     rdi, rbx
    mov     esi, 0
    call    candle_count_set_lit
    mov     rdi, rbx
    mov     rsi, r13
    call    candle_count_equals
    mov     edi, eax
    XRAW    k_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    candle_count_copy
    mov     edi, eax
    XRAW    k_cp2, 1
    XSERN   candle_count_serialize, k_sern, 0
    XSERC   candle_count_serialize, k_serc, 0
    XSER    candle_count_serialize, k_ser, 24
    XWORD   k_mg, 0, 0x31434443
    XWORD   n_cd_sg1, 4, 4
    XWORD   n_cd_sg2, 8, 1
    XWORD   k_r12, 12, 0
    XWORD   k_r16, 16, 0
    XWORD   k_r20, 20, 0
    mov     dword ptr [r13 + 0], 0
    XSER    candle_count_serialize, n_cd_sb1, 0
    mov     dword ptr [r13 + 0], 5
    XSER    candle_count_serialize, n_cd_sb2, 0
    mov     dword ptr [r13 + 0], 4
    XDEN    candle_count_deserialize, k_den
    XDMG    candle_count_deserialize, k_dem, 0x31434444
    XDVAL   candle_count_deserialize, 4, 0, k_dv
    XSER    candle_count_serialize, k_ser, 24
    XDOK    candle_count_deserialize, k_de
    mov     rdi, r12
    mov     rsi, r13
    call    candle_count_equals
    mov     edi, eax
    XRAW    k_deeq, 1
    mov     rdi, r13
    call    candle_count_clear
    X1      candle_count_get_candles, k_clr, 0
    X1      candle_count_get_lit, k_clr, 0
.Lak3:

# door_state
    call    door_state_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    k_cre, 1
    test    r13, r13
    jz      .Lak4
    X1      door_state_get_open, k_zero, 0
    X1      door_state_get_powered, k_zero, 0
    X1      door_state_is_open, n_dr_io0, 0
    X1      door_state_toggle, n_dr_tg1, 1
    X1      door_state_get_open, n_dr_o1, 1
    X1      door_state_is_open, n_dr_io1, 1
    X1      door_state_toggle, n_dr_tg2, 1
    X1      door_state_get_open, n_dr_o0, 0
    X1      door_state_toggle, n_dr_tg3, 1
    X1      door_state_get_open, n_dr_o1b, 1
    X2      door_state_set_powered, 1, n_dr_pw1, 1
    X1      door_state_get_powered, n_dr_pwv1, 1
    X2      door_state_set_powered, 1, n_dr_pw1b, 0
    X2      door_state_set_powered, 2, n_dr_pw2, 0
    X2      door_state_set_powered, 0, n_dr_pw0, 1
    X1      door_state_get_powered, n_dr_pwv0, 0
    X1N     door_state_get_open, k_gn, -1
    X1N     door_state_get_powered, k_gn, -1
    X1N     door_state_is_open, k_gn0, 0
    X1N     door_state_toggle, k_actn, -1
    X2N     door_state_set_powered, 1, k_actn, 0
    X1N     door_state_reset, k_rsn, 0
    call    door_state_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    door_state_copy
    mov     edi, eax
    XRAW    k_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    door_state_copy
    mov     edi, eax
    XRAW    k_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    door_state_equals
    mov     edi, eax
    XRAW    k_eq, 1
    mov     rdi, rbx
    call    door_state_toggle
    mov     rdi, rbx
    mov     rsi, r13
    call    door_state_equals
    mov     edi, eax
    XRAW    k_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    door_state_copy
    mov     edi, eax
    XRAW    k_cp2, 1
    XSERN   door_state_serialize, k_sern, 0
    XSERC   door_state_serialize, k_serc, 0
    XSER    door_state_serialize, k_ser, 24
    XWORD   k_mg, 0, 0x31524F44
    XWORD   n_dr_sg1, 4, 1
    XWORD   n_dr_sg2, 8, 0
    XWORD   k_r12, 12, 0
    XWORD   k_r16, 16, 0
    XWORD   k_r20, 20, 0
    mov     dword ptr [r13 + 0], 2
    XSER    door_state_serialize, n_dr_sb1, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 2
    XSER    door_state_serialize, n_dr_sb2, 0
    mov     dword ptr [r13 + 4], 0
    XDEN    door_state_deserialize, k_den
    XDMG    door_state_deserialize, k_dem, 0x31524F45
    XDVAL   door_state_deserialize, 4, 2, k_dv
    XSER    door_state_serialize, k_ser, 24
    XDOK    door_state_deserialize, k_de
    mov     rdi, r12
    mov     rsi, r13
    call    door_state_equals
    mov     edi, eax
    XRAW    k_deeq, 1
    mov     rdi, r13
    call    door_state_clear
    X1      door_state_get_open, k_clr, 0
    X1      door_state_get_powered, k_clr, 0
.Lak4:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
