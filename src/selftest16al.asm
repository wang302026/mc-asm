.include "src/selftest16common.inc"

# Batch AL: slab_state, stairs_state, piston_progress, redstone_lamp

.section .rodata
l_cre:      .asciz "al.create.nonnull"
l_zero:     .asciz "al.create.zero"
l_clr:      .asciz "al.clear.zero"
l_gn:       .asciz "al.null.get_m1"
l_gn0:      .asciz "al.null.bool0"
l_actn:     .asciz "al.null.act0"
l_rsn:      .asciz "al.null.reset0"
l_cpn:      .asciz "al.copy.null0"
l_cp:       .asciz "al.copy.1"
l_eq:       .asciz "al.copy.equals1"
l_eq0:      .asciz "al.mutated.equals0"
l_cp2:      .asciz "al.copy.restore1"
l_sern:     .asciz "al.ser.null0"
l_serc:     .asciz "al.ser.cap23_0"
l_ser:      .asciz "al.ser.len24"
l_mg:       .asciz "al.ser.magic"
l_r12:      .asciz "al.ser.res12_0"
l_r16:      .asciz "al.ser.res16_0"
l_r20:      .asciz "al.ser.res20_0"
l_den:      .asciz "al.deser.len23_0"
l_dem:      .asciz "al.deser.magic0"
l_dv:       .asciz "al.deser.badval0"
l_de:       .asciz "al.deser.ok"
l_deeq:     .asciz "al.deser.equals1"

n_sl_t1:    .asciz "slab.set_type1_1"
n_sl_t2:    .asciz "slab.set_type2_1"
n_sl_gt2:   .asciz "slab.get_type2"
n_sl_t3:    .asciz "slab.set_type3_0"
n_sl_w1:    .asciz "slab.set_water1_1"
n_sl_w1g:   .asciz "slab.get_water1"
n_sl_w1b:   .asciz "slab.set_water1_again0"
n_sl_w2:    .asciz "slab.set_water2_same1_0"
n_sl_w0:    .asciz "slab.set_water0_1"
n_sl_w0g:   .asciz "slab.get_water0"
n_sl_w1c:   .asciz "slab.set_water1_restore1"
n_sl_sg1:   .asciz "slab.ser.type2"
n_sl_sg2:   .asciz "slab.ser.water1"
n_sl_sb1:   .asciz "slab.ser.type3_0"
n_sl_sb2:   .asciz "slab.ser.water2_0"

n_st_s4:    .asciz "stairs.set_shape4_1"
n_st_s4g:   .asciz "stairs.shape4"
n_st_s5:    .asciz "stairs.set_shape5_0"
n_st_s1:    .asciz "stairs.set_shape1_1"
n_st_h1:    .asciz "stairs.set_half1_1"
n_st_h1g:   .asciz "stairs.half1"
n_st_h2:    .asciz "stairs.set_half2_0"
n_st_h0:    .asciz "stairs.set_half0_1"
n_st_s5b:   .asciz "stairs.set_shape5_again0"
n_st_s4b:   .asciz "stairs.shape4_restore1"
n_st_h1b:   .asciz "stairs.half1_restore1"
n_st_sg1:   .asciz "stairs.ser.shape4"
n_st_sg2:   .asciz "stairs.ser.half1"
n_st_sb1:   .asciz "stairs.ser.shape5_0"
n_st_sb2:   .asciz "stairs.ser.half2_0"

n_pp_ie0:   .asciz "pprog.is_extended0"
n_pp_ex:    .asciz "pprog.extend1"
n_pp_ie1:   .asciz "pprog.is_extended1"
n_pp_ex2:   .asciz "pprog.extend_again0"
n_pp_p0:    .asciz "pprog.progress0"
n_pp_p3:    .asciz "pprog.after3_progress3"
n_pp_done:  .asciz "pprog.4th_tick1"
n_pp_p4:    .asciz "pprog.progress4"
n_pp_tk0:   .asciz "pprog.tick_full0"
n_pp_rt:    .asciz "pprog.retract1"
n_pp_ie0b:  .asciz "pprog.is_extended0_retract"
n_pp_p0b:   .asciz "pprog.progress0_retract"
n_pp_rt2:   .asciz "pprog.retract_again0"
n_pp_sg1:   .asciz "pprog.ser.extended1"
n_pp_sg2:   .asciz "pprog.ser.progress4"
n_pp_sb1:   .asciz "pprog.ser.ext0_progress1_0"
n_pp_sb2:   .asciz "pprog.ser.ext2_0"

n_rl_il0:   .asciz "rlamp.is_lit0"
n_rl_u1:    .asciz "rlamp.update1_1"
n_rl_il1:   .asciz "rlamp.is_lit1"
n_rl_u1b:   .asciz "rlamp.update1_again0"
n_rl_u0:    .asciz "rlamp.update0_schedule0"
n_rl_l1:    .asciz "rlamp.lit_stays1"
n_rl_d4:    .asciz "rlamp.delay4"
n_rl_u0b:   .asciz "rlamp.update0_again0"
n_rl_u1c:   .asciz "rlamp.update1_cancel1"
n_rl_d0:    .asciz "rlamp.delay_cancelled0"
n_rl_l1b:   .asciz "rlamp.lit1_after_cancel"
n_rl_u0c:   .asciz "rlamp.update0_reschedule0"
n_rl_d4b:   .asciz "rlamp.delay4_again"
n_rl_d1:    .asciz "rlamp.after3_delay1"
n_rl_done:  .asciz "rlamp.4th_tick1"
n_rl_l0:    .asciz "rlamp.lit0_off"
n_rl_d0b:   .asciz "rlamp.delay0_off"
n_rl_tk0:   .asciz "rlamp.tick_idle0"
n_rl_u1d:   .asciz "rlamp.update1_restore1"
n_rl_u0d:   .asciz "rlamp.update0_for_serial0"
n_rl_sg1:   .asciz "rlamp.ser.lit1"
n_rl_sg2:   .asciz "rlamp.ser.delay4"
n_rl_sb1:   .asciz "rlamp.ser.lit0_delay1_0"
n_rl_sb2:   .asciz "rlamp.ser.lit2_0"

.text
.global selftest16al_main
.type selftest16al_main, @function
selftest16al_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# slab_state
    call    slab_state_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    l_cre, 1
    test    r13, r13
    jz      .Lal1
    X1      slab_state_get_type, l_zero, 0
    X1      slab_state_get_waterlogged, l_zero, 0
    X2      slab_state_set_type, 0, l_zero, 0
    X2      slab_state_set_type, 1, n_sl_t1, 1
    X2      slab_state_set_type, 2, n_sl_t2, 1
    X1      slab_state_get_type, n_sl_gt2, 2
    X2      slab_state_set_type, 3, n_sl_t3, 0
    X2      slab_state_set_waterlogged, 1, n_sl_w1, 1
    X1      slab_state_get_waterlogged, n_sl_w1g, 1
    X2      slab_state_set_waterlogged, 1, n_sl_w1b, 0
    X2      slab_state_set_waterlogged, 2, n_sl_w2, 0
    X2      slab_state_set_waterlogged, 0, n_sl_w0, 1
    X1      slab_state_get_waterlogged, n_sl_w0g, 0
    X1N     slab_state_get_type, l_gn, -1
    X1N     slab_state_get_waterlogged, l_gn, -1
    X2N     slab_state_set_type, 1, l_actn, 0
    X2N     slab_state_set_waterlogged, 1, l_actn, 0
    X1N     slab_state_reset, l_rsn, 0
    X2      slab_state_set_waterlogged, 1, n_sl_w1c, 1
    call    slab_state_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    slab_state_copy
    mov     edi, eax
    XRAW    l_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    slab_state_copy
    mov     edi, eax
    XRAW    l_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    slab_state_equals
    mov     edi, eax
    XRAW    l_eq, 1
    mov     rdi, rbx
    call    slab_state_reset
    mov     rdi, rbx
    mov     rsi, r13
    call    slab_state_equals
    mov     edi, eax
    XRAW    l_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    slab_state_copy
    mov     edi, eax
    XRAW    l_cp2, 1
    XSERN   slab_state_serialize, l_sern, 0
    XSERC   slab_state_serialize, l_serc, 0
    XSER    slab_state_serialize, l_ser, 24
    XWORD   l_mg, 0, 0x31424C53
    XWORD   n_sl_sg1, 4, 2
    XWORD   n_sl_sg2, 8, 1
    XWORD   l_r12, 12, 0
    XWORD   l_r16, 16, 0
    XWORD   l_r20, 20, 0
    mov     dword ptr [r13 + 0], 3
    XSER    slab_state_serialize, n_sl_sb1, 0
    mov     dword ptr [r13 + 0], 2
    mov     dword ptr [r13 + 4], 2
    XSER    slab_state_serialize, n_sl_sb2, 0
    mov     dword ptr [r13 + 4], 1
    XDEN    slab_state_deserialize, l_den
    XDMG    slab_state_deserialize, l_dem, 0x31424C54
    XDVAL   slab_state_deserialize, 4, 3, l_dv
    XSER    slab_state_serialize, l_ser, 24
    XDOK    slab_state_deserialize, l_de
    mov     rdi, r12
    mov     rsi, r13
    call    slab_state_equals
    mov     edi, eax
    XRAW    l_deeq, 1
    mov     rdi, r13
    call    slab_state_clear
    X1      slab_state_get_type, l_clr, 0
    X1      slab_state_get_waterlogged, l_clr, 0
.Lal1:

# stairs_state
    call    stairs_state_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    l_cre, 1
    test    r13, r13
    jz      .Lal2
    X1      stairs_state_get_shape, l_zero, 0
    X1      stairs_state_get_half, l_zero, 0
    X2      stairs_state_set_shape, 4, n_st_s4, 1
    X1      stairs_state_get_shape, n_st_s4g, 4
    X2      stairs_state_set_shape, 5, n_st_s5, 0
    X2      stairs_state_set_shape, 1, n_st_s1, 1
    X2      stairs_state_set_half, 1, n_st_h1, 1
    X1      stairs_state_get_half, n_st_h1g, 1
    X2      stairs_state_set_half, 2, n_st_h2, 0
    X2      stairs_state_set_half, 0, n_st_h0, 1
    X2      stairs_state_set_shape, 5, n_st_s5b, 0
    X2      stairs_state_set_shape, 4, n_st_s4b, 1
    X2      stairs_state_set_half, 1, n_st_h1b, 1
    X1N     stairs_state_get_shape, l_gn, -1
    X1N     stairs_state_get_half, l_gn, -1
    X2N     stairs_state_set_shape, 1, l_actn, 0
    X2N     stairs_state_set_half, 1, l_actn, 0
    X1N     stairs_state_reset, l_rsn, 0
    call    stairs_state_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    stairs_state_copy
    mov     edi, eax
    XRAW    l_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    stairs_state_copy
    mov     edi, eax
    XRAW    l_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    stairs_state_equals
    mov     edi, eax
    XRAW    l_eq, 1
    mov     rdi, rbx
    call    stairs_state_reset
    mov     rdi, rbx
    mov     rsi, r13
    call    stairs_state_equals
    mov     edi, eax
    XRAW    l_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    stairs_state_copy
    mov     edi, eax
    XRAW    l_cp2, 1
    XSERN   stairs_state_serialize, l_sern, 0
    XSERC   stairs_state_serialize, l_serc, 0
    XSER    stairs_state_serialize, l_ser, 24
    XWORD   l_mg, 0, 0x31495353
    XWORD   n_st_sg1, 4, 4
    XWORD   n_st_sg2, 8, 1
    XWORD   l_r12, 12, 0
    XWORD   l_r16, 16, 0
    XWORD   l_r20, 20, 0
    mov     dword ptr [r13 + 0], 5
    XSER    stairs_state_serialize, n_st_sb1, 0
    mov     dword ptr [r13 + 0], 4
    mov     dword ptr [r13 + 4], 2
    XSER    stairs_state_serialize, n_st_sb2, 0
    mov     dword ptr [r13 + 4], 1
    XDEN    stairs_state_deserialize, l_den
    XDMG    stairs_state_deserialize, l_dem, 0x31495354
    XDVAL   stairs_state_deserialize, 4, 5, l_dv
    XSER    stairs_state_serialize, l_ser, 24
    XDOK    stairs_state_deserialize, l_de
    mov     rdi, r12
    mov     rsi, r13
    call    stairs_state_equals
    mov     edi, eax
    XRAW    l_deeq, 1
    mov     rdi, r13
    call    stairs_state_clear
    X1      stairs_state_get_shape, l_clr, 0
    X1      stairs_state_get_half, l_clr, 0
.Lal2:

# piston_progress
    call    piston_progress_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    l_cre, 1
    test    r13, r13
    jz      .Lal3
    X1      piston_progress_get_extended, l_zero, 0
    X1      piston_progress_get_progress, l_zero, 0
    X1      piston_progress_is_extended, n_pp_ie0, 0
    X1      piston_progress_tick, l_zero, 0
    X1      piston_progress_extend, n_pp_ex, 1
    X1      piston_progress_get_extended, n_pp_ie1, 1
    X1      piston_progress_get_progress, n_pp_p0, 0
    X1      piston_progress_extend, n_pp_ex2, 0
    mov     r14d, 3
.Lal_pp_l1:
    mov     rdi, r13
    call    piston_progress_tick
    dec     r14d
    jnz     .Lal_pp_l1
    X1      piston_progress_get_progress, n_pp_p3, 3
    X1      piston_progress_tick, n_pp_done, 1
    X1      piston_progress_get_progress, n_pp_p4, 4
    X1      piston_progress_tick, n_pp_tk0, 0
    X1N     piston_progress_get_extended, l_gn, -1
    X1N     piston_progress_get_progress, l_gn, -1
    X1N     piston_progress_is_extended, l_gn0, 0
    X1N     piston_progress_extend, l_actn, 0
    X1N     piston_progress_retract, l_actn, 0
    X1N     piston_progress_tick, l_actn, -1
    X1N     piston_progress_reset, l_rsn, 0
    call    piston_progress_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    piston_progress_copy
    mov     edi, eax
    XRAW    l_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    piston_progress_copy
    mov     edi, eax
    XRAW    l_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    piston_progress_equals
    mov     edi, eax
    XRAW    l_eq, 1
    mov     rdi, rbx
    call    piston_progress_retract
    mov     rdi, rbx
    mov     rsi, r13
    call    piston_progress_equals
    mov     edi, eax
    XRAW    l_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    piston_progress_copy
    mov     edi, eax
    XRAW    l_cp2, 1
    XSERN   piston_progress_serialize, l_sern, 0
    XSERC   piston_progress_serialize, l_serc, 0
    XSER    piston_progress_serialize, l_ser, 24
    XWORD   l_mg, 0, 0x31505350
    XWORD   n_pp_sg1, 4, 1
    XWORD   n_pp_sg2, 8, 4
    XWORD   l_r12, 12, 0
    XWORD   l_r16, 16, 0
    XWORD   l_r20, 20, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    XSER    piston_progress_serialize, n_pp_sb1, 0
    mov     dword ptr [r13 + 0], 2
    mov     dword ptr [r13 + 4], 0
    XSER    piston_progress_serialize, n_pp_sb2, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 4
    XDEN    piston_progress_deserialize, l_den
    XDMG    piston_progress_deserialize, l_dem, 0x31505351
    XDVAL   piston_progress_deserialize, 4, 0, l_dv
    XSER    piston_progress_serialize, l_ser, 24
    XDOK    piston_progress_deserialize, l_de
    mov     rdi, r12
    mov     rsi, r13
    call    piston_progress_equals
    mov     edi, eax
    XRAW    l_deeq, 1
    mov     rdi, r13
    call    piston_progress_clear
    X1      piston_progress_get_extended, l_clr, 0
    X1      piston_progress_get_progress, l_clr, 0
.Lal3:

# redstone_lamp
    call    redstone_lamp_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    l_cre, 1
    test    r13, r13
    jz      .Lal4
    X1      redstone_lamp_get_lit, l_zero, 0
    X1      redstone_lamp_get_off_delay, l_zero, 0
    X1      redstone_lamp_is_lit, n_rl_il0, 0
    X2      redstone_lamp_update, 1, n_rl_u1, 1
    X1      redstone_lamp_get_lit, n_rl_l1, 1
    X1      redstone_lamp_is_lit, n_rl_il1, 1
    X2      redstone_lamp_update, 1, n_rl_u1b, 0
    X2      redstone_lamp_update, 0, n_rl_u0, 0
    X1      redstone_lamp_get_lit, n_rl_l1, 1
    X1      redstone_lamp_get_off_delay, n_rl_d4, 4
    X2      redstone_lamp_update, 0, n_rl_u0b, 0
    X2      redstone_lamp_update, 1, n_rl_u1c, 1
    X1      redstone_lamp_get_off_delay, n_rl_d0, 0
    X1      redstone_lamp_get_lit, n_rl_l1b, 1
    X2      redstone_lamp_update, 0, n_rl_u0c, 0
    X1      redstone_lamp_get_off_delay, n_rl_d4b, 4
    mov     r14d, 3
.Lal_rl_l1:
    mov     rdi, r13
    call    redstone_lamp_tick
    dec     r14d
    jnz     .Lal_rl_l1
    X1      redstone_lamp_get_off_delay, n_rl_d1, 1
    X1      redstone_lamp_tick, n_rl_done, 1
    X1      redstone_lamp_get_lit, n_rl_l0, 0
    X1      redstone_lamp_get_off_delay, n_rl_d0b, 0
    X1      redstone_lamp_tick, n_rl_tk0, 0
    X1N     redstone_lamp_get_lit, l_gn, -1
    X1N     redstone_lamp_get_off_delay, l_gn, -1
    X1N     redstone_lamp_is_lit, l_gn0, 0
    X2N     redstone_lamp_update, 1, l_actn, 0
    X1N     redstone_lamp_tick, l_actn, -1
    X1N     redstone_lamp_reset, l_rsn, 0
    X2      redstone_lamp_update, 1, n_rl_u1d, 1
    X2      redstone_lamp_update, 0, n_rl_u0d, 0
    call    redstone_lamp_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    redstone_lamp_copy
    mov     edi, eax
    XRAW    l_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    redstone_lamp_copy
    mov     edi, eax
    XRAW    l_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    redstone_lamp_equals
    mov     edi, eax
    XRAW    l_eq, 1
    mov     rdi, rbx
    call    redstone_lamp_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    redstone_lamp_equals
    mov     edi, eax
    XRAW    l_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    redstone_lamp_copy
    mov     edi, eax
    XRAW    l_cp2, 1
    XSERN   redstone_lamp_serialize, l_sern, 0
    XSERC   redstone_lamp_serialize, l_serc, 0
    XSER    redstone_lamp_serialize, l_ser, 24
    XWORD   l_mg, 0, 0x314C5352
    XWORD   n_rl_sg1, 4, 1
    XWORD   n_rl_sg2, 8, 4
    XWORD   l_r12, 12, 0
    XWORD   l_r16, 16, 0
    XWORD   l_r20, 20, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    XSER    redstone_lamp_serialize, n_rl_sb1, 0
    mov     dword ptr [r13 + 0], 2
    mov     dword ptr [r13 + 4], 0
    XSER    redstone_lamp_serialize, n_rl_sb2, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 4
    XDEN    redstone_lamp_deserialize, l_den
    XDMG    redstone_lamp_deserialize, l_dem, 0x314C5353
    XDVAL   redstone_lamp_deserialize, 4, 0, l_dv
    XSER    redstone_lamp_serialize, l_ser, 24
    XDOK    redstone_lamp_deserialize, l_de
    mov     rdi, r12
    mov     rsi, r13
    call    redstone_lamp_equals
    mov     edi, eax
    XRAW    l_deeq, 1
    mov     rdi, r13
    call    redstone_lamp_clear
    X1      redstone_lamp_get_lit, l_clr, 0
    X1      redstone_lamp_get_off_delay, l_clr, 0
.Lal4:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
