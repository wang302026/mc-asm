.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 16 batch Y selftests:
#   chest_open_count, brewing_stand_brew, minecart_velocity, note_block_pitch
# ---------------------------------------------------------------------------

.macro Y1 fn, lbl, val
    mov     rdi, r13
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro Y2 fn, arg, lbl, val
    mov     rdi, r13
    mov     esi, \arg
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro Y1N fn, lbl, val
    xor     edi, edi
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro Y2N fn, arg, lbl, val
    xor     edi, edi
    mov     esi, \arg
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro YRAW lbl, val
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro YSER fn, lbl, val
    mov     rdi, r13
    lea     rsi, [rip + s16y_buf]
    mov     edx, 24
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro YSERN fn, lbl, val
    xor     edi, edi
    lea     rsi, [rip + s16y_buf]
    mov     edx, 24
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro YSERC fn, lbl, val
    mov     rdi, r13
    lea     rsi, [rip + s16y_buf]
    mov     edx, 23
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro YWORD lbl, off, val
    mov     eax, dword ptr [rip + s16y_buf + \off]
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.section .bss
.align 16
s16y_buf:  .skip 64

.section .rodata
# chest_open_count
n_ch_cre:   .asciz "chest.create.nonnull"
n_ch_z:     .asciz "chest.create.zero"
n_ch_op:    .asciz "chest.open.1"
n_ch_c1:    .asciz "chest.open.count1"
n_ch_io:    .asciz "chest.open.is_open1"
n_ch_cl:    .asciz "chest.close.1"
n_ch_c0:    .asciz "chest.close.count0"
n_ch_io0:   .asciz "chest.close.is_open0"
n_ch_cl0:   .asciz "chest.close.empty0"
n_ch_c15:   .asciz "chest.open.max15"
n_ch_op2:   .asciz "chest.open.at15_0"
n_ch_c15b:  .asciz "chest.open.stays15"
n_ch_rs:    .asciz "chest.reset.1"
n_ch_gn:    .asciz "chest.null.get_m1"
n_ch_ion:   .asciz "chest.null.is_open0"
n_ch_opn:   .asciz "chest.null.open0"
n_ch_cln:   .asciz "chest.null.close0"
n_ch_rsn:   .asciz "chest.null.reset0"
n_ch_cpn:   .asciz "chest.copy.null0"
n_ch_cp:    .asciz "chest.copy.1"
n_ch_eq:    .asciz "chest.copy.equals1"
n_ch_eq0:   .asciz "chest.mutated.equals0"
n_ch_cp2:   .asciz "chest.copy.restore1"
n_ch_sern:  .asciz "chest.ser.null0"
n_ch_serc:  .asciz "chest.ser.cap23_0"
n_ch_ser:   .asciz "chest.ser.len24"
n_ch_mg:    .asciz "chest.ser.magic"
n_ch_sc:    .asciz "chest.ser.count3"
n_ch_sr1:   .asciz "chest.ser.res8_0"
n_ch_sr2:   .asciz "chest.ser.res12_0"
n_ch_sr3:   .asciz "chest.ser.res16_0"
n_ch_sr4:   .asciz "chest.ser.res20_0"
n_ch_sb1:   .asciz "chest.ser.count16_0"
n_ch_den:   .asciz "chest.deser.len23_0"
n_ch_dem:   .asciz "chest.deser.magic0"
n_ch_dv:    .asciz "chest.deser.count16_0"
n_ch_de:    .asciz "chest.deser.ok"
n_ch_deeq:  .asciz "chest.deser.equals1"
n_ch_clr:   .asciz "chest.clear.zero"

# brewing_stand_brew
n_br_cre:   .asciz "brew.create.nonnull"
n_br_z:     .asciz "brew.create.zero"
n_br_bf0:   .asciz "brew.begin.nofuel0"
n_br_f0:    .asciz "brew.add_fuel.0_0"
n_br_f21:   .asciz "brew.add_fuel.21_0"
n_br_f15:   .asciz "brew.add_fuel.15_1"
n_br_g15:   .asciz "brew.fuel15"
n_br_f10:   .asciz "brew.add_fuel.10_cap20"
n_br_g20:   .asciz "brew.fuel20"
n_br_f1:    .asciz "brew.add_fuel.1_cap20"
n_br_bg:    .asciz "brew.begin.1"
n_br_t400:  .asciz "brew.begin.time400"
n_br_fu19:  .asciz "brew.begin.fuel19"
n_br_ib:    .asciz "brew.begin.is_brewing1"
n_br_bg2:   .asciz "brew.begin.again0"
n_br_t1:    .asciz "brew.tick399.time1"
n_br_tk:    .asciz "brew.tick400.done1"
n_br_t0:    .asciz "brew.tick400.time0"
n_br_ib0:   .asciz "brew.tick400.is_brewing0"
n_br_tkz:   .asciz "brew.tick.idle0"
n_br_rs:    .asciz "brew.reset.1"
n_br_gn:    .asciz "brew.null.get_m1"
n_br_ibn:   .asciz "brew.null.is_brewing0"
n_br_afn:   .asciz "brew.null.add_fuel0"
n_br_bgn:   .asciz "brew.null.begin0"
n_br_tkn:   .asciz "brew.null.tick_m1"
n_br_rsn:   .asciz "brew.null.reset0"
n_br_cpn:   .asciz "brew.copy.null0"
n_br_cp:    .asciz "brew.copy.1"
n_br_eq:    .asciz "brew.copy.equals1"
n_br_eq0:   .asciz "brew.mutated.equals0"
n_br_cp2:   .asciz "brew.copy.restore1"
n_br_sern:  .asciz "brew.ser.null0"
n_br_serc:  .asciz "brew.ser.cap23_0"
n_br_ser:   .asciz "brew.ser.len24"
n_br_mg:    .asciz "brew.ser.magic"
n_br_st:    .asciz "brew.ser.time395"
n_br_sf:    .asciz "brew.ser.fuel18"
n_br_sr1:   .asciz "brew.ser.res12_0"
n_br_sr2:   .asciz "brew.ser.res16_0"
n_br_sr3:   .asciz "brew.ser.res20_0"
n_br_sb1:   .asciz "brew.ser.time401_0"
n_br_sb2:   .asciz "brew.ser.fuel21_0"
n_br_den:   .asciz "brew.deser.len23_0"
n_br_dem:   .asciz "brew.deser.magic0"
n_br_dv:    .asciz "brew.deser.fuel21_0"
n_br_de:    .asciz "brew.deser.ok"
n_br_deeq:  .asciz "brew.deser.equals1"
n_br_clr:   .asciz "brew.clear.zero"

# minecart_velocity
n_mv_cre:   .asciz "minecart.create.nonnull"
n_mv_z:     .asciz "minecart.create.zero"
n_mv_ac0:   .asciz "minecart.accel.0_0"
n_mv_ac1001: .asciz "minecart.accel.1001_0"
n_mv_ac300: .asciz "minecart.accel.300_1"
n_mv_v300:  .asciz "minecart.accel.vel300"
n_mv_im:    .asciz "minecart.accel.moving1"
n_mv_ac800: .asciz "minecart.accel.800_cap1000"
n_mv_v1000: .asciz "minecart.accel.vel1000"
n_mv_dc0:   .asciz "minecart.decel.0_0"
n_mv_dc1001: .asciz "minecart.decel.1001_0"
n_mv_dc250: .asciz "minecart.decel.250_1"
n_mv_v750:  .asciz "minecart.decel.vel750"
n_mv_dc800: .asciz "minecart.decel.800_clamp0_1"
n_mv_v0:    .asciz "minecart.decel.vel0"
n_mv_im0:   .asciz "minecart.decel.moving0"
n_mv_dc0b:  .asciz "minecart.decel.at0_0"
n_mv_rs:    .asciz "minecart.reset.1"
n_mv_gn:    .asciz "minecart.null.get_m1"
n_mv_imn:   .asciz "minecart.null.moving0"
n_mv_acn:   .asciz "minecart.null.accel0"
n_mv_dcn:   .asciz "minecart.null.decel0"
n_mv_rsn:   .asciz "minecart.null.reset0"
n_mv_cpn:   .asciz "minecart.copy.null0"
n_mv_cp:    .asciz "minecart.copy.1"
n_mv_eq:    .asciz "minecart.copy.equals1"
n_mv_eq0:   .asciz "minecart.mutated.equals0"
n_mv_cp2:   .asciz "minecart.copy.restore1"
n_mv_sern:  .asciz "minecart.ser.null0"
n_mv_serc:  .asciz "minecart.ser.cap23_0"
n_mv_ser:   .asciz "minecart.ser.len24"
n_mv_mg:    .asciz "minecart.ser.magic"
n_mv_sv:    .asciz "minecart.ser.vel500"
n_mv_sr1:   .asciz "minecart.ser.res8_0"
n_mv_sr2:   .asciz "minecart.ser.res12_0"
n_mv_sr3:   .asciz "minecart.ser.res16_0"
n_mv_sr4:   .asciz "minecart.ser.res20_0"
n_mv_sb1:   .asciz "minecart.ser.vel1001_0"
n_mv_den:   .asciz "minecart.deser.len23_0"
n_mv_dem:   .asciz "minecart.deser.magic0"
n_mv_dv:    .asciz "minecart.deser.vel1001_0"
n_mv_de:    .asciz "minecart.deser.ok"
n_mv_deeq:  .asciz "minecart.deser.equals1"
n_mv_clr:   .asciz "minecart.clear.zero"

# note_block_pitch
n_np_cre:   .asciz "note.create.nonnull"
n_np_z:     .asciz "note.create.zero"
n_np_si16:  .asciz "note.set_instrument.16_0"
n_np_si5:   .asciz "note.set_instrument.5_1"
n_np_si5b:  .asciz "note.set_instrument.same0"
n_np_i5:    .asciz "note.set_instrument.inst5"
n_np_sp25:  .asciz "note.set_pitch.25_0"
n_np_sp7:   .asciz "note.set_pitch.7_1"
n_np_p7:    .asciz "note.set_pitch.pitch7"
n_np_sp24:  .asciz "note.set_pitch.24_1"
n_np_p24:   .asciz "note.set_pitch.pitch24"
n_np_cy:    .asciz "note.cycle.wrap_1"
n_np_p0:    .asciz "note.cycle.pitch0"
n_np_cy2:   .asciz "note.cycle.pitch1_1"
n_np_p1:    .asciz "note.cycle.pitch1"
n_np_rs:    .asciz "note.reset.1"
n_np_gn:    .asciz "note.null.get_m1"
n_np_sin:   .asciz "note.null.set_instrument0"
n_np_spn:   .asciz "note.null.set_pitch0"
n_np_cyn:   .asciz "note.null.cycle0"
n_np_rsn:   .asciz "note.null.reset0"
n_np_cpn:   .asciz "note.copy.null0"
n_np_cp:    .asciz "note.copy.1"
n_np_eq:    .asciz "note.copy.equals1"
n_np_eq0:   .asciz "note.mutated.equals0"
n_np_cp2:   .asciz "note.copy.restore1"
n_np_sern:  .asciz "note.ser.null0"
n_np_serc:  .asciz "note.ser.cap23_0"
n_np_ser:   .asciz "note.ser.len24"
n_np_mg:    .asciz "note.ser.magic"
n_np_si:    .asciz "note.ser.inst5"
n_np_sp:    .asciz "note.ser.pitch12"
n_np_sr1:   .asciz "note.ser.res12_0"
n_np_sr2:   .asciz "note.ser.res16_0"
n_np_sr3:   .asciz "note.ser.res20_0"
n_np_sb1:   .asciz "note.ser.inst16_0"
n_np_sb2:   .asciz "note.ser.pitch25_0"
n_np_den:   .asciz "note.deser.len23_0"
n_np_dem:   .asciz "note.deser.magic0"
n_np_dv:    .asciz "note.deser.pitch25_0"
n_np_de:    .asciz "note.deser.ok"
n_np_deeq:  .asciz "note.deser.equals1"
n_np_clr:   .asciz "note.clear.zero"

.text
.global selftest16y_main
.type selftest16y_main, @function
selftest16y_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ============================== chest_open_count ==============================
    call    chest_open_count_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    YRAW    n_ch_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lch_skip_cr
    Y1      chest_open_count_get_open_count, n_ch_z, 0
    Y1      chest_open_count_is_open, n_ch_z, 0
    Y1      chest_open_count_open, n_ch_op, 1
    Y1      chest_open_count_get_open_count, n_ch_c1, 1
    Y1      chest_open_count_is_open, n_ch_io, 1
    Y1      chest_open_count_close, n_ch_cl, 1
    Y1      chest_open_count_get_open_count, n_ch_c0, 0
    Y1      chest_open_count_is_open, n_ch_io0, 0
    Y1      chest_open_count_close, n_ch_cl0, 0
    mov     r14d, 15
.Lch_l1:
    mov     rdi, r13
    call    chest_open_count_open
    dec     r14d
    jnz     .Lch_l1
    Y1      chest_open_count_get_open_count, n_ch_c15, 15
    Y1      chest_open_count_open, n_ch_op2, 0
    Y1      chest_open_count_get_open_count, n_ch_c15b, 15
    Y1      chest_open_count_reset, n_ch_rs, 1
    Y1      chest_open_count_get_open_count, n_ch_c0, 0
    Y1N     chest_open_count_get_open_count, n_ch_gn, -1
    Y1N     chest_open_count_is_open, n_ch_ion, 0
    Y1N     chest_open_count_open, n_ch_opn, 0
    Y1N     chest_open_count_close, n_ch_cln, 0
    Y1N     chest_open_count_reset, n_ch_rsn, 0

    Y1      chest_open_count_open, n_ch_op, 1
    Y1      chest_open_count_open, n_ch_op, 1
    Y1      chest_open_count_open, n_ch_op, 1
    call    chest_open_count_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    chest_open_count_copy
    mov     edi, eax
    YRAW    n_ch_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    chest_open_count_copy
    mov     edi, eax
    YRAW    n_ch_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    chest_open_count_equals
    mov     edi, eax
    YRAW    n_ch_eq, 1
    mov     rdi, rbx
    call    chest_open_count_open
    mov     rdi, rbx
    mov     rsi, r13
    call    chest_open_count_equals
    mov     edi, eax
    YRAW    n_ch_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    chest_open_count_copy
    mov     edi, eax
    YRAW    n_ch_cp2, 1

    YSERN   chest_open_count_serialize, n_ch_sern, 0
    YSERC   chest_open_count_serialize, n_ch_serc, 0
    YSER    chest_open_count_serialize, n_ch_ser, 24
    YWORD   n_ch_mg, 0, 0x31434843
    YWORD   n_ch_sc, 4, 3
    YWORD   n_ch_sr1, 8, 0
    YWORD   n_ch_sr2, 12, 0
    YWORD   n_ch_sr3, 16, 0
    YWORD   n_ch_sr4, 20, 0
    mov     dword ptr [r13 + 0], 16
    YSER    chest_open_count_serialize, n_ch_sb1, 0
    mov     dword ptr [r13 + 0], 3
    lea     rdi, [rip + s16y_buf]
    mov     esi, 23
    call    chest_open_count_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    YRAW    n_ch_den, 1
    mov     dword ptr [rip + s16y_buf], 0x31434844
    lea     rdi, [rip + s16y_buf]
    mov     esi, 24
    call    chest_open_count_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    YRAW    n_ch_dem, 1
    mov     dword ptr [rip + s16y_buf + 4], 16
    lea     rdi, [rip + s16y_buf]
    mov     esi, 24
    call    chest_open_count_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    YRAW    n_ch_dv, 1
    YSER    chest_open_count_serialize, n_ch_ser, 24
    lea     rdi, [rip + s16y_buf]
    mov     esi, 24
    call    chest_open_count_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    YRAW    n_ch_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    chest_open_count_equals
    mov     edi, eax
    YRAW    n_ch_deeq, 1
    mov     rdi, r13
    call    chest_open_count_clear
    Y1      chest_open_count_get_open_count, n_ch_clr, 0
.Lch_skip_cr:

# ============================== brewing_stand_brew ==============================
    call    brewing_stand_brew_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    YRAW    n_br_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lbr_skip_cr
    Y1      brewing_stand_brew_get_brew_time, n_br_z, 0
    Y1      brewing_stand_brew_get_fuel, n_br_z, 0
    Y1      brewing_stand_brew_is_brewing, n_br_z, 0
    Y1      brewing_stand_brew_begin, n_br_bf0, 0
    Y2      brewing_stand_brew_add_fuel, 0, n_br_f0, 0
    Y2      brewing_stand_brew_add_fuel, 21, n_br_f21, 0
    Y2      brewing_stand_brew_add_fuel, 15, n_br_f15, 1
    Y1      brewing_stand_brew_get_fuel, n_br_g15, 15
    Y2      brewing_stand_brew_add_fuel, 10, n_br_f10, 1
    Y1      brewing_stand_brew_get_fuel, n_br_g20, 20
    Y2      brewing_stand_brew_add_fuel, 1, n_br_f1, 1
    Y1      brewing_stand_brew_get_fuel, n_br_g20, 20
    Y1      brewing_stand_brew_begin, n_br_bg, 1
    Y1      brewing_stand_brew_get_brew_time, n_br_t400, 400
    Y1      brewing_stand_brew_get_fuel, n_br_fu19, 19
    Y1      brewing_stand_brew_is_brewing, n_br_ib, 1
    Y1      brewing_stand_brew_begin, n_br_bg2, 0
    mov     r14d, 399
.Lbr_l1:
    mov     rdi, r13
    call    brewing_stand_brew_tick
    dec     r14d
    jnz     .Lbr_l1
    Y1      brewing_stand_brew_get_brew_time, n_br_t1, 1
    Y1      brewing_stand_brew_tick, n_br_tk, 1
    Y1      brewing_stand_brew_get_brew_time, n_br_t0, 0
    Y1      brewing_stand_brew_is_brewing, n_br_ib0, 0
    Y1      brewing_stand_brew_tick, n_br_tkz, 0
    Y1      brewing_stand_brew_reset, n_br_rs, 1
    Y1      brewing_stand_brew_get_fuel, n_br_z, 0
    Y1N     brewing_stand_brew_get_brew_time, n_br_gn, -1
    Y1N     brewing_stand_brew_get_fuel, n_br_gn, -1
    Y1N     brewing_stand_brew_is_brewing, n_br_ibn, 0
    Y2N     brewing_stand_brew_add_fuel, 5, n_br_afn, 0
    Y1N     brewing_stand_brew_begin, n_br_bgn, 0
    Y1N     brewing_stand_brew_tick, n_br_tkn, -1
    Y1N     brewing_stand_brew_reset, n_br_rsn, 0

    Y2      brewing_stand_brew_add_fuel, 19, n_br_f15, 1
    Y1      brewing_stand_brew_begin, n_br_bg, 1
    mov     r14d, 5
.Lbr_l2:
    mov     rdi, r13
    call    brewing_stand_brew_tick
    dec     r14d
    jnz     .Lbr_l2
    call    brewing_stand_brew_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    brewing_stand_brew_copy
    mov     edi, eax
    YRAW    n_br_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    brewing_stand_brew_copy
    mov     edi, eax
    YRAW    n_br_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    brewing_stand_brew_equals
    mov     edi, eax
    YRAW    n_br_eq, 1
    mov     rdi, rbx
    call    brewing_stand_brew_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    brewing_stand_brew_equals
    mov     edi, eax
    YRAW    n_br_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    brewing_stand_brew_copy
    mov     edi, eax
    YRAW    n_br_cp2, 1

    YSERN   brewing_stand_brew_serialize, n_br_sern, 0
    YSERC   brewing_stand_brew_serialize, n_br_serc, 0
    YSER    brewing_stand_brew_serialize, n_br_ser, 24
    YWORD   n_br_mg, 0, 0x31575242
    YWORD   n_br_st, 4, 395
    YWORD   n_br_sf, 8, 18
    YWORD   n_br_sr1, 12, 0
    YWORD   n_br_sr2, 16, 0
    YWORD   n_br_sr3, 20, 0
    mov     dword ptr [r13 + 0], 401
    YSER    brewing_stand_brew_serialize, n_br_sb1, 0
    mov     dword ptr [r13 + 0], 395
    mov     dword ptr [r13 + 4], 21
    YSER    brewing_stand_brew_serialize, n_br_sb2, 0
    mov     dword ptr [r13 + 4], 19
    lea     rdi, [rip + s16y_buf]
    mov     esi, 23
    call    brewing_stand_brew_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    YRAW    n_br_den, 1
    mov     dword ptr [rip + s16y_buf], 0x31575243
    lea     rdi, [rip + s16y_buf]
    mov     esi, 24
    call    brewing_stand_brew_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    YRAW    n_br_dem, 1
    mov     dword ptr [rip + s16y_buf + 8], 21
    lea     rdi, [rip + s16y_buf]
    mov     esi, 24
    call    brewing_stand_brew_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    YRAW    n_br_dv, 1
    YSER    brewing_stand_brew_serialize, n_br_ser, 24
    lea     rdi, [rip + s16y_buf]
    mov     esi, 24
    call    brewing_stand_brew_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    YRAW    n_br_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    brewing_stand_brew_equals
    mov     edi, eax
    YRAW    n_br_deeq, 1
    mov     rdi, r13
    call    brewing_stand_brew_clear
    Y1      brewing_stand_brew_get_brew_time, n_br_clr, 0
    Y1      brewing_stand_brew_get_fuel, n_br_clr, 0
.Lbr_skip_cr:

# ============================== minecart_velocity ==============================
    call    minecart_velocity_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    YRAW    n_mv_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lmv_skip_cr
    Y1      minecart_velocity_get_velocity, n_mv_z, 0
    Y1      minecart_velocity_is_moving, n_mv_z, 0
    Y2      minecart_velocity_accelerate, 0, n_mv_ac0, 0
    Y2      minecart_velocity_accelerate, 1001, n_mv_ac1001, 0
    Y2      minecart_velocity_accelerate, 300, n_mv_ac300, 1
    Y1      minecart_velocity_get_velocity, n_mv_v300, 300
    Y1      minecart_velocity_is_moving, n_mv_im, 1
    Y2      minecart_velocity_accelerate, 800, n_mv_ac800, 1
    Y1      minecart_velocity_get_velocity, n_mv_v1000, 1000
    Y2      minecart_velocity_decelerate, 0, n_mv_dc0, 0
    Y2      minecart_velocity_decelerate, 1001, n_mv_dc1001, 0
    Y2      minecart_velocity_decelerate, 250, n_mv_dc250, 1
    Y1      minecart_velocity_get_velocity, n_mv_v750, 750
    Y2      minecart_velocity_decelerate, 800, n_mv_dc800, 1
    Y1      minecart_velocity_get_velocity, n_mv_v0, 0
    Y1      minecart_velocity_is_moving, n_mv_im0, 0
    Y2      minecart_velocity_decelerate, 1, n_mv_dc0b, 0
    Y1      minecart_velocity_reset, n_mv_rs, 1
    Y1N     minecart_velocity_get_velocity, n_mv_gn, -1
    Y1N     minecart_velocity_is_moving, n_mv_imn, 0
    Y2N     minecart_velocity_accelerate, 1, n_mv_acn, 0
    Y2N     minecart_velocity_decelerate, 1, n_mv_dcn, 0
    Y1N     minecart_velocity_reset, n_mv_rsn, 0

    Y2      minecart_velocity_accelerate, 500, n_mv_ac300, 1
    call    minecart_velocity_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    minecart_velocity_copy
    mov     edi, eax
    YRAW    n_mv_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    minecart_velocity_copy
    mov     edi, eax
    YRAW    n_mv_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    minecart_velocity_equals
    mov     edi, eax
    YRAW    n_mv_eq, 1
    mov     rdi, rbx
    mov     esi, 1
    call    minecart_velocity_decelerate
    mov     rdi, rbx
    mov     rsi, r13
    call    minecart_velocity_equals
    mov     edi, eax
    YRAW    n_mv_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    minecart_velocity_copy
    mov     edi, eax
    YRAW    n_mv_cp2, 1

    YSERN   minecart_velocity_serialize, n_mv_sern, 0
    YSERC   minecart_velocity_serialize, n_mv_serc, 0
    YSER    minecart_velocity_serialize, n_mv_ser, 24
    YWORD   n_mv_mg, 0, 0x3156434D
    YWORD   n_mv_sv, 4, 500
    YWORD   n_mv_sr1, 8, 0
    YWORD   n_mv_sr2, 12, 0
    YWORD   n_mv_sr3, 16, 0
    YWORD   n_mv_sr4, 20, 0
    mov     dword ptr [r13 + 0], 1001
    YSER    minecart_velocity_serialize, n_mv_sb1, 0
    mov     dword ptr [r13 + 0], 500
    lea     rdi, [rip + s16y_buf]
    mov     esi, 23
    call    minecart_velocity_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    YRAW    n_mv_den, 1
    mov     dword ptr [rip + s16y_buf], 0x3156434E
    lea     rdi, [rip + s16y_buf]
    mov     esi, 24
    call    minecart_velocity_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    YRAW    n_mv_dem, 1
    mov     dword ptr [rip + s16y_buf + 4], 1001
    lea     rdi, [rip + s16y_buf]
    mov     esi, 24
    call    minecart_velocity_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    YRAW    n_mv_dv, 1
    YSER    minecart_velocity_serialize, n_mv_ser, 24
    lea     rdi, [rip + s16y_buf]
    mov     esi, 24
    call    minecart_velocity_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    YRAW    n_mv_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    minecart_velocity_equals
    mov     edi, eax
    YRAW    n_mv_deeq, 1
    mov     rdi, r13
    call    minecart_velocity_clear
    Y1      minecart_velocity_get_velocity, n_mv_clr, 0
.Lmv_skip_cr:

# ============================== note_block_pitch ==============================
    call    note_block_pitch_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    YRAW    n_np_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lnp_skip_cr
    Y1      note_block_pitch_get_instrument, n_np_z, 0
    Y1      note_block_pitch_get_pitch, n_np_z, 0
    Y2      note_block_pitch_set_instrument, 16, n_np_si16, 0
    Y2      note_block_pitch_set_instrument, 5, n_np_si5, 1
    Y2      note_block_pitch_set_instrument, 5, n_np_si5b, 0
    Y1      note_block_pitch_get_instrument, n_np_i5, 5
    Y2      note_block_pitch_set_pitch, 25, n_np_sp25, 0
    Y2      note_block_pitch_set_pitch, 7, n_np_sp7, 1
    Y1      note_block_pitch_get_pitch, n_np_p7, 7
    Y2      note_block_pitch_set_pitch, 24, n_np_sp24, 1
    Y1      note_block_pitch_get_pitch, n_np_p24, 24
    Y1      note_block_pitch_cycle_pitch, n_np_cy, 1
    Y1      note_block_pitch_get_pitch, n_np_p0, 0
    Y1      note_block_pitch_cycle_pitch, n_np_cy2, 1
    Y1      note_block_pitch_get_pitch, n_np_p1, 1
    Y1      note_block_pitch_reset, n_np_rs, 1
    Y1      note_block_pitch_get_instrument, n_np_z, 0
    Y1      note_block_pitch_get_pitch, n_np_z, 0
    Y1N     note_block_pitch_get_instrument, n_np_gn, -1
    Y1N     note_block_pitch_get_pitch, n_np_gn, -1
    Y2N     note_block_pitch_set_instrument, 1, n_np_sin, 0
    Y2N     note_block_pitch_set_pitch, 1, n_np_spn, 0
    Y1N     note_block_pitch_cycle_pitch, n_np_cyn, 0
    Y1N     note_block_pitch_reset, n_np_rsn, 0

    Y2      note_block_pitch_set_instrument, 5, n_np_si5, 1
    Y2      note_block_pitch_set_pitch, 12, n_np_sp7, 1
    call    note_block_pitch_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    note_block_pitch_copy
    mov     edi, eax
    YRAW    n_np_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    note_block_pitch_copy
    mov     edi, eax
    YRAW    n_np_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    note_block_pitch_equals
    mov     edi, eax
    YRAW    n_np_eq, 1
    mov     rdi, rbx
    call    note_block_pitch_cycle_pitch
    mov     rdi, rbx
    mov     rsi, r13
    call    note_block_pitch_equals
    mov     edi, eax
    YRAW    n_np_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    note_block_pitch_copy
    mov     edi, eax
    YRAW    n_np_cp2, 1

    YSERN   note_block_pitch_serialize, n_np_sern, 0
    YSERC   note_block_pitch_serialize, n_np_serc, 0
    YSER    note_block_pitch_serialize, n_np_ser, 24
    YWORD   n_np_mg, 0, 0x3150544E
    YWORD   n_np_si, 4, 5
    YWORD   n_np_sp, 8, 12
    YWORD   n_np_sr1, 12, 0
    YWORD   n_np_sr2, 16, 0
    YWORD   n_np_sr3, 20, 0
    mov     dword ptr [r13 + 0], 16
    YSER    note_block_pitch_serialize, n_np_sb1, 0
    mov     dword ptr [r13 + 0], 5
    mov     dword ptr [r13 + 4], 25
    YSER    note_block_pitch_serialize, n_np_sb2, 0
    mov     dword ptr [r13 + 4], 12
    lea     rdi, [rip + s16y_buf]
    mov     esi, 23
    call    note_block_pitch_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    YRAW    n_np_den, 1
    mov     dword ptr [rip + s16y_buf], 0x3150544F
    lea     rdi, [rip + s16y_buf]
    mov     esi, 24
    call    note_block_pitch_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    YRAW    n_np_dem, 1
    mov     dword ptr [rip + s16y_buf + 8], 25
    lea     rdi, [rip + s16y_buf]
    mov     esi, 24
    call    note_block_pitch_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    YRAW    n_np_dv, 1
    YSER    note_block_pitch_serialize, n_np_ser, 24
    lea     rdi, [rip + s16y_buf]
    mov     esi, 24
    call    note_block_pitch_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    YRAW    n_np_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    note_block_pitch_equals
    mov     edi, eax
    YRAW    n_np_deeq, 1
    mov     rdi, r13
    call    note_block_pitch_clear
    Y1      note_block_pitch_get_instrument, n_np_clr, 0
    Y1      note_block_pitch_get_pitch, n_np_clr, 0
.Lnp_skip_cr:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
