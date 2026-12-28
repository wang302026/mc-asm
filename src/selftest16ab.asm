.intel_syntax noprefix

# Slice 16 batch AB selftests: decorated_pot_sherd, chiseled_bookshelf, suspicious_brush, daylight_detector

.macro B1 fn, lbl, val
    mov     rdi, r13
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro B2 fn, arg, lbl, val
    mov     rdi, r13
    mov     esi, \arg
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro B1N fn, lbl, val
    xor     edi, edi
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro B2N fn, arg, lbl, val
    xor     edi, edi
    mov     esi, \arg
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro BRAW lbl, val
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro BSER fn, lbl, val
    mov     rdi, r13
    lea     rsi, [rip + s16ab_buf]
    mov     edx, 24
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro BSERN fn, lbl, val
    xor     edi, edi
    lea     rsi, [rip + s16ab_buf]
    mov     edx, 24
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro BSERC fn, lbl, val
    mov     rdi, r13
    lea     rsi, [rip + s16ab_buf]
    mov     edx, 23
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro BWORD lbl, off, val
    mov     eax, dword ptr [rip + s16ab_buf + \off]
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.section .bss
.align 16
s16ab_buf:  .skip 64

.section .rodata
n_ab_cre:    .asciz "ab.create.nonnull"
n_ab_zero:   .asciz "ab.create.zero"
n_ab_clr:    .asciz "ab.clear.zero"
n_ab_gn:     .asciz "ab.null.get_m1"
n_ab_gn0:    .asciz "ab.null.bool0"
n_ab_actn:   .asciz "ab.null.act0"
n_ab_actn2:  .asciz "ab.null.act2_0"
n_ab_rsn:    .asciz "ab.null.reset0"
n_ab_cpn:    .asciz "ab.copy.null0"
n_ab_cp:     .asciz "ab.copy.1"
n_ab_eq:     .asciz "ab.copy.equals1"
n_ab_eq0:    .asciz "ab.mutated.equals0"
n_ab_cp2:    .asciz "ab.copy.restore1"
n_ab_sern:   .asciz "ab.ser.null0"
n_ab_serc:   .asciz "ab.ser.cap23_0"
n_ab_ser:    .asciz "ab.ser.len24"
n_ab_mg:     .asciz "ab.ser.magic"
n_ab_sr8:    .asciz "ab.ser.res8_0"
n_ab_sr12:   .asciz "ab.ser.res12_0"
n_ab_sr16:   .asciz "ab.ser.res16_0"
n_ab_sr20:   .asciz "ab.ser.res20_0"
n_ab_sb1:    .asciz "ab.ser.bad1_0"
n_ab_sb2:    .asciz "ab.ser.bad2_0"
n_ab_den:    .asciz "ab.deser.len23_0"
n_ab_dem:    .asciz "ab.deser.magic0"
n_ab_dv:     .asciz "ab.deser.badval0"
n_ab_de:     .asciz "ab.deser.ok"
n_ab_deeq:   .asciz "ab.deser.equals1"

# pot
n_pt_a0:     .asciz "pot.add.0_1"
n_pt_m1:     .asciz "pot.add.mask1"
n_pt_h0:     .asciz "pot.has0_1"
n_pt_h1:     .asciz "pot.has1_0"
n_pt_a0b:    .asciz "pot.add0_again0"
n_pt_a7:     .asciz "pot.add7_1"
n_pt_m129:   .asciz "pot.add7.mask129"
n_pt_a8:     .asciz "pot.add8_0"
n_pt_rm0:    .asciz "pot.remove0_1"
n_pt_m128:   .asciz "pot.remove0.mask128"
n_pt_rm0b:   .asciz "pot.remove0_again0"
n_pt_ck:     .asciz "pot.crack.1"
n_pt_ck1:    .asciz "pot.crack.cracked1"
n_pt_ck2:    .asciz "pot.crack.again0"
n_pt_sm:     .asciz "pot.ser.mask128"
n_pt_sc:     .asciz "pot.ser.cracked1"
n_pt_sb1:    .asciz "pot.ser.mask256_0"
n_pt_sb2:    .asciz "pot.ser.cracked2_0"

# bookshelf
n_cb_i0:     .asciz "bookshelf.insert0_1"
n_cb_m1:     .asciz "bookshelf.insert.mask1"
n_cb_c1:     .asciz "bookshelf.insert.count1"
n_cb_i0b:    .asciz "bookshelf.insert0_again0"
n_cb_i5:     .asciz "bookshelf.insert5_1"
n_cb_m33:    .asciz "bookshelf.insert5.mask33"
n_cb_c2:     .asciz "bookshelf.insert.count2"
n_cb_o0:     .asciz "bookshelf.occupied0_1"
n_cb_o4:     .asciz "bookshelf.occupied4_0"
n_cb_i6:     .asciz "bookshelf.insert6_0"
n_cb_rm0:    .asciz "bookshelf.remove0_1"
n_cb_m32:    .asciz "bookshelf.remove0.mask32"
n_cb_c1b:    .asciz "bookshelf.remove.count1"
n_cb_rm0b:   .asciz "bookshelf.remove0_again0"
n_cb_o6:     .asciz "bookshelf.occupied6_m1"
n_cb_sm:     .asciz "bookshelf.ser.mask32"
n_cb_sb:     .asciz "bookshelf.ser.mask64_0"

# brush
n_sb_st:     .asciz "brush.start.1"
n_sb_br1:    .asciz "brush.start.brushing1"
n_sb_p0:     .asciz "brush.start.progress0"
n_sb_st2:    .asciz "brush.start.again0"
n_sb_p9:     .asciz "brush.tick9.progress9"
n_sb_done:   .asciz "brush.tick10.done1"
n_sb_p0b:    .asciz "brush.tick10.progress0"
n_sb_br0:    .asciz "brush.tick10.brushing0"
n_sb_dust1:  .asciz "brush.tick10.dusted1"
n_sb_tk0:    .asciz "brush.tick.idle0"
n_sb_d3:     .asciz "brush.third.dusted3"
n_sb_st3:    .asciz "brush.start.dusted3_0"
n_sb_spr:    .asciz "brush.ser.progress5"
n_sb_sdu:    .asciz "brush.ser.dusted1"
n_sb_sbr:    .asciz "brush.ser.brushing1"
n_sb_sb1:    .asciz "brush.ser.progress5_idle_0"
n_sb_sb2:    .asciz "brush.ser.dusted4_0"
n_sb_sb3:    .asciz "brush.ser.dusted3_brushing_0"

# daylight
n_dd_u7:     .asciz "daylight.update7_1"
n_dd_p7:     .asciz "daylight.update.power7"
n_dd_u7b:    .asciz "daylight.update7_again0"
n_dd_u15:    .asciz "daylight.update15_1"
n_dd_p15:    .asciz "daylight.update.power15"
n_dd_inv:    .asciz "daylight.set_inv1_1"
n_dd_inv1:   .asciz "daylight.set_inv.inv1"
n_dd_u15b:   .asciz "daylight.inv.update15_1"
n_dd_p0:     .asciz "daylight.inv.power0"
n_dd_u7b2:   .asciz "daylight.inv.update7_1"
n_dd_p8:     .asciz "daylight.inv.power8"
n_dd_inv0:   .asciz "daylight.set_inv0_1"
n_dd_u7c:    .asciz "daylight.norm.update7_1"
n_dd_u16:    .asciz "daylight.update16_0"
n_dd_inv2:   .asciz "daylight.set_inv2_0"
n_dd_sp:     .asciz "daylight.ser.power8"
n_dd_si:     .asciz "daylight.ser.inv1"
n_dd_sb1:    .asciz "daylight.ser.power16_0"
n_dd_sb2:    .asciz "daylight.ser.inv2_0"

.text
.global selftest16ab_main
.type selftest16ab_main, @function
selftest16ab_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ============================== decorated_pot_sherd ==============================
    call    decorated_pot_sherd_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    BRAW    n_ab_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lab_pt_skip
    B1      decorated_pot_sherd_get_mask, n_ab_zero, 0
    B1      decorated_pot_sherd_is_cracked, n_ab_zero, 0
    B2      decorated_pot_sherd_add_sherd, 0, n_pt_a0, 1
    B1      decorated_pot_sherd_get_mask, n_pt_m1, 1
    B2      decorated_pot_sherd_has_sherd, 0, n_pt_h0, 1
    B2      decorated_pot_sherd_has_sherd, 1, n_pt_h1, 0
    B2      decorated_pot_sherd_add_sherd, 0, n_pt_a0b, 0
    B2      decorated_pot_sherd_add_sherd, 7, n_pt_a7, 1
    B1      decorated_pot_sherd_get_mask, n_pt_m129, 129
    B2      decorated_pot_sherd_add_sherd, 8, n_pt_a8, 0
    B2      decorated_pot_sherd_remove_sherd, 0, n_pt_rm0, 1
    B1      decorated_pot_sherd_get_mask, n_pt_m128, 128
    B2      decorated_pot_sherd_remove_sherd, 0, n_pt_rm0b, 0
    B1      decorated_pot_sherd_crack, n_pt_ck, 1
    B1      decorated_pot_sherd_is_cracked, n_pt_ck1, 1
    B1      decorated_pot_sherd_crack, n_pt_ck2, 0
    B1N     decorated_pot_sherd_get_mask, n_ab_gn, -1
    B1N     decorated_pot_sherd_is_cracked, n_ab_gn, -1
    B2N     decorated_pot_sherd_has_sherd, 0, n_ab_gn, -1
    B2N     decorated_pot_sherd_add_sherd, 0, n_ab_actn, 0
    B2N     decorated_pot_sherd_remove_sherd, 0, n_ab_actn, 0
    B1N     decorated_pot_sherd_crack, n_ab_actn, 0
    B1N     decorated_pot_sherd_reset, n_ab_rsn, 0

    call    decorated_pot_sherd_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    decorated_pot_sherd_copy
    mov     edi, eax
    BRAW    n_ab_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    decorated_pot_sherd_copy
    mov     edi, eax
    BRAW    n_ab_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    decorated_pot_sherd_equals
    mov     edi, eax
    BRAW    n_ab_eq, 1
    mov     rdi, rbx
    mov     esi, 1
    call    decorated_pot_sherd_add_sherd
    mov     rdi, rbx
    mov     rsi, r13
    call    decorated_pot_sherd_equals
    mov     edi, eax
    BRAW    n_ab_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    decorated_pot_sherd_copy
    mov     edi, eax
    BRAW    n_ab_cp2, 1

    BSERN   decorated_pot_sherd_serialize, n_ab_sern, 0
    BSERC   decorated_pot_sherd_serialize, n_ab_serc, 0
    BSER    decorated_pot_sherd_serialize, n_ab_ser, 24
    BWORD   n_ab_mg, 0, 0x31544F50
    BWORD   n_pt_sm, 4, 128
    BWORD   n_pt_sc, 8, 1
    BWORD   n_ab_sr12, 12, 0
    BWORD   n_ab_sr16, 16, 0
    BWORD   n_ab_sr20, 20, 0
    mov     dword ptr [r13 + 0], 256
    BSER    decorated_pot_sherd_serialize, n_pt_sb1, 0
    mov     dword ptr [r13 + 0], 128
    mov     dword ptr [r13 + 4], 2
    BSER    decorated_pot_sherd_serialize, n_pt_sb2, 0
    mov     dword ptr [r13 + 4], 1
    lea     rdi, [rip + s16ab_buf]
    mov     esi, 23
    call    decorated_pot_sherd_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    BRAW    n_ab_den, 1
    mov     dword ptr [rip + s16ab_buf], 0x31544F51
    lea     rdi, [rip + s16ab_buf]
    mov     esi, 24
    call    decorated_pot_sherd_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    BRAW    n_ab_dem, 1
    mov     dword ptr [rip + s16ab_buf + 4], 256
    lea     rdi, [rip + s16ab_buf]
    mov     esi, 24
    call    decorated_pot_sherd_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    BRAW    n_ab_dv, 1
    BSER    decorated_pot_sherd_serialize, n_ab_ser, 24
    lea     rdi, [rip + s16ab_buf]
    mov     esi, 24
    call    decorated_pot_sherd_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    BRAW    n_ab_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    decorated_pot_sherd_equals
    mov     edi, eax
    BRAW    n_ab_deeq, 1
    mov     rdi, r13
    call    decorated_pot_sherd_clear
    B1      decorated_pot_sherd_get_mask, n_ab_clr, 0
.Lab_pt_skip:

# ============================== chiseled_bookshelf ==============================
    call    chiseled_bookshelf_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    BRAW    n_ab_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lab_cb_skip
    B1      chiseled_bookshelf_get_mask, n_ab_zero, 0
    B1      chiseled_bookshelf_get_count, n_ab_zero, 0
    B2      chiseled_bookshelf_insert, 0, n_cb_i0, 1
    B1      chiseled_bookshelf_get_mask, n_cb_m1, 1
    B1      chiseled_bookshelf_get_count, n_cb_c1, 1
    B2      chiseled_bookshelf_insert, 0, n_cb_i0b, 0
    B2      chiseled_bookshelf_insert, 5, n_cb_i5, 1
    B1      chiseled_bookshelf_get_mask, n_cb_m33, 33
    B1      chiseled_bookshelf_get_count, n_cb_c2, 2
    B2      chiseled_bookshelf_is_occupied, 0, n_cb_o0, 1
    B2      chiseled_bookshelf_is_occupied, 4, n_cb_o4, 0
    B2      chiseled_bookshelf_insert, 6, n_cb_i6, 0
    B2      chiseled_bookshelf_remove, 0, n_cb_rm0, 1
    B1      chiseled_bookshelf_get_mask, n_cb_m32, 32
    B1      chiseled_bookshelf_get_count, n_cb_c1b, 1
    B2      chiseled_bookshelf_remove, 0, n_cb_rm0b, 0
    B2      chiseled_bookshelf_is_occupied, 6, n_cb_o6, -1
    B1N     chiseled_bookshelf_get_mask, n_ab_gn, -1
    B1N     chiseled_bookshelf_get_count, n_ab_gn, -1
    B2N     chiseled_bookshelf_is_occupied, 0, n_ab_gn, -1
    B2N     chiseled_bookshelf_insert, 0, n_ab_actn, 0
    B2N     chiseled_bookshelf_remove, 0, n_ab_actn, 0
    B1N     chiseled_bookshelf_reset, n_ab_rsn, 0

    call    chiseled_bookshelf_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    chiseled_bookshelf_copy
    mov     edi, eax
    BRAW    n_ab_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    chiseled_bookshelf_copy
    mov     edi, eax
    BRAW    n_ab_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    chiseled_bookshelf_equals
    mov     edi, eax
    BRAW    n_ab_eq, 1
    mov     rdi, rbx
    mov     esi, 0
    call    chiseled_bookshelf_insert
    mov     rdi, rbx
    mov     rsi, r13
    call    chiseled_bookshelf_equals
    mov     edi, eax
    BRAW    n_ab_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    chiseled_bookshelf_copy
    mov     edi, eax
    BRAW    n_ab_cp2, 1

    BSERN   chiseled_bookshelf_serialize, n_ab_sern, 0
    BSERC   chiseled_bookshelf_serialize, n_ab_serc, 0
    BSER    chiseled_bookshelf_serialize, n_ab_ser, 24
    BWORD   n_ab_mg, 0, 0x31534243
    BWORD   n_cb_sm, 4, 32
    BWORD   n_ab_sr8, 8, 0
    BWORD   n_ab_sr12, 12, 0
    BWORD   n_ab_sr16, 16, 0
    BWORD   n_ab_sr20, 20, 0
    mov     dword ptr [r13 + 0], 64
    BSER    chiseled_bookshelf_serialize, n_cb_sb, 0
    mov     dword ptr [r13 + 0], 32
    lea     rdi, [rip + s16ab_buf]
    mov     esi, 23
    call    chiseled_bookshelf_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    BRAW    n_ab_den, 1
    mov     dword ptr [rip + s16ab_buf], 0x31534244
    lea     rdi, [rip + s16ab_buf]
    mov     esi, 24
    call    chiseled_bookshelf_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    BRAW    n_ab_dem, 1
    mov     dword ptr [rip + s16ab_buf + 4], 64
    lea     rdi, [rip + s16ab_buf]
    mov     esi, 24
    call    chiseled_bookshelf_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    BRAW    n_ab_dv, 1
    BSER    chiseled_bookshelf_serialize, n_ab_ser, 24
    lea     rdi, [rip + s16ab_buf]
    mov     esi, 24
    call    chiseled_bookshelf_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    BRAW    n_ab_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    chiseled_bookshelf_equals
    mov     edi, eax
    BRAW    n_ab_deeq, 1
    mov     rdi, r13
    call    chiseled_bookshelf_clear
    B1      chiseled_bookshelf_get_mask, n_ab_clr, 0
.Lab_cb_skip:

# ============================== suspicious_brush ==============================
    call    suspicious_brush_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    BRAW    n_ab_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lab_sb_skip
    B1      suspicious_brush_get_progress, n_ab_zero, 0
    B1      suspicious_brush_get_dusted, n_ab_zero, 0
    B1      suspicious_brush_is_brushing, n_ab_zero, 0
    B1      suspicious_brush_tick, n_sb_tk0, 0
    B1      suspicious_brush_start_brush, n_sb_st, 1
    B1      suspicious_brush_is_brushing, n_sb_br1, 1
    B1      suspicious_brush_get_progress, n_sb_p0, 0
    B1      suspicious_brush_start_brush, n_sb_st2, 0
    mov     r14d, 9
.Lsb_l1:
    mov     rdi, r13
    call    suspicious_brush_tick
    dec     r14d
    jnz     .Lsb_l1
    B1      suspicious_brush_get_progress, n_sb_p9, 9
    B1      suspicious_brush_tick, n_sb_done, 1
    B1      suspicious_brush_get_progress, n_sb_p0b, 0
    B1      suspicious_brush_is_brushing, n_sb_br0, 0
    B1      suspicious_brush_get_dusted, n_sb_dust1, 1
    B1      suspicious_brush_tick, n_sb_tk0, 0
    mov     r14d, 2
.Lsb_l2:
    mov     rdi, r13
    call    suspicious_brush_start_brush
    mov     r15d, 10
.Lsb_l3:
    mov     rdi, r13
    call    suspicious_brush_tick
    dec     r15d
    jnz     .Lsb_l3
    dec     r14d
    jnz     .Lsb_l2
    B1      suspicious_brush_get_dusted, n_sb_d3, 3
    B1      suspicious_brush_start_brush, n_sb_st3, 0
    B1N     suspicious_brush_get_progress, n_ab_gn, -1
    B1N     suspicious_brush_get_dusted, n_ab_gn, -1
    B1N     suspicious_brush_is_brushing, n_ab_gn, -1
    B1N     suspicious_brush_start_brush, n_ab_actn, 0
    B1N     suspicious_brush_tick, n_ab_actn2, -1
    B1N     suspicious_brush_reset, n_ab_rsn, 0

    B1      suspicious_brush_reset, n_ab_actn, 1
    B1      suspicious_brush_start_brush, n_sb_st, 1
    mov     r14d, 5
.Lsb_l4:
    mov     rdi, r13
    call    suspicious_brush_tick
    dec     r14d
    jnz     .Lsb_l4
    call    suspicious_brush_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    suspicious_brush_copy
    mov     edi, eax
    BRAW    n_ab_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    suspicious_brush_copy
    mov     edi, eax
    BRAW    n_ab_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    suspicious_brush_equals
    mov     edi, eax
    BRAW    n_ab_eq, 1
    mov     rdi, rbx
    call    suspicious_brush_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    suspicious_brush_equals
    mov     edi, eax
    BRAW    n_ab_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    suspicious_brush_copy
    mov     edi, eax
    BRAW    n_ab_cp2, 1

    BSERN   suspicious_brush_serialize, n_ab_sern, 0
    BSERC   suspicious_brush_serialize, n_ab_serc, 0
    BSER    suspicious_brush_serialize, n_ab_ser, 24
    BWORD   n_ab_mg, 0, 0x31535242
    BWORD   n_sb_spr, 4, 5
    BWORD   n_sb_sdu, 8, 0
    BWORD   n_sb_sbr, 12, 1
    BWORD   n_ab_sr16, 16, 0
    BWORD   n_ab_sr20, 20, 0
    mov     dword ptr [r13 + 8], 0
    BSER    suspicious_brush_serialize, n_sb_sb1, 0
    mov     dword ptr [r13 + 8], 1
    mov     dword ptr [r13 + 4], 4
    BSER    suspicious_brush_serialize, n_sb_sb2, 0
    mov     dword ptr [r13 + 4], 3
    BSER    suspicious_brush_serialize, n_sb_sb3, 0
    mov     dword ptr [r13 + 4], 0
    lea     rdi, [rip + s16ab_buf]
    mov     esi, 23
    call    suspicious_brush_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    BRAW    n_ab_den, 1
    mov     dword ptr [rip + s16ab_buf], 0x31535243
    lea     rdi, [rip + s16ab_buf]
    mov     esi, 24
    call    suspicious_brush_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    BRAW    n_ab_dem, 1
    mov     dword ptr [rip + s16ab_buf + 12], 0
    mov     dword ptr [rip + s16ab_buf + 4], 5
    lea     rdi, [rip + s16ab_buf]
    mov     esi, 24
    call    suspicious_brush_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    BRAW    n_ab_dv, 1
    BSER    suspicious_brush_serialize, n_ab_ser, 24
    lea     rdi, [rip + s16ab_buf]
    mov     esi, 24
    call    suspicious_brush_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    BRAW    n_ab_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    suspicious_brush_equals
    mov     edi, eax
    BRAW    n_ab_deeq, 1
    mov     rdi, r13
    call    suspicious_brush_clear
    B1      suspicious_brush_get_progress, n_ab_clr, 0
    B1      suspicious_brush_get_dusted, n_ab_clr, 0
    B1      suspicious_brush_is_brushing, n_ab_clr, 0
.Lab_sb_skip:

# ============================== daylight_detector ==============================
    call    daylight_detector_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    BRAW    n_ab_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lab_dd_skip
    B1      daylight_detector_get_power, n_ab_zero, 0
    B1      daylight_detector_is_inverted, n_ab_zero, 0
    B2      daylight_detector_update, 7, n_dd_u7, 1
    B1      daylight_detector_get_power, n_dd_p7, 7
    B2      daylight_detector_update, 7, n_dd_u7b, 0
    B2      daylight_detector_update, 15, n_dd_u15, 1
    B1      daylight_detector_get_power, n_dd_p15, 15
    B2      daylight_detector_set_inverted, 1, n_dd_inv, 1
    B1      daylight_detector_is_inverted, n_dd_inv1, 1
    B2      daylight_detector_update, 15, n_dd_u15b, 1
    B1      daylight_detector_get_power, n_dd_p0, 0
    B2      daylight_detector_update, 7, n_dd_u7b2, 1
    B1      daylight_detector_get_power, n_dd_p8, 8
    B2      daylight_detector_set_inverted, 0, n_dd_inv0, 1
    B2      daylight_detector_update, 7, n_dd_u7c, 1
    B2      daylight_detector_update, 16, n_dd_u16, 0
    B2      daylight_detector_set_inverted, 2, n_dd_inv2, 0
    B1N     daylight_detector_get_power, n_ab_gn, -1
    B1N     daylight_detector_is_inverted, n_ab_gn, -1
    B2N     daylight_detector_update, 7, n_ab_actn, 0
    B2N     daylight_detector_set_inverted, 1, n_ab_actn, 0
    B1N     daylight_detector_reset, n_ab_rsn, 0

    B2      daylight_detector_set_inverted, 1, n_dd_inv, 1
    B2      daylight_detector_update, 7, n_dd_u7b2, 1
    call    daylight_detector_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    daylight_detector_copy
    mov     edi, eax
    BRAW    n_ab_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    daylight_detector_copy
    mov     edi, eax
    BRAW    n_ab_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    daylight_detector_equals
    mov     edi, eax
    BRAW    n_ab_eq, 1
    mov     rdi, rbx
    mov     esi, 15
    call    daylight_detector_update
    mov     rdi, rbx
    mov     rsi, r13
    call    daylight_detector_equals
    mov     edi, eax
    BRAW    n_ab_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    daylight_detector_copy
    mov     edi, eax
    BRAW    n_ab_cp2, 1

    BSERN   daylight_detector_serialize, n_ab_sern, 0
    BSERC   daylight_detector_serialize, n_ab_serc, 0
    BSER    daylight_detector_serialize, n_ab_ser, 24
    BWORD   n_ab_mg, 0, 0x31444C44
    BWORD   n_dd_sp, 4, 8
    BWORD   n_dd_si, 8, 1
    BWORD   n_ab_sr12, 12, 0
    BWORD   n_ab_sr16, 16, 0
    BWORD   n_ab_sr20, 20, 0
    mov     dword ptr [r13 + 0], 16
    BSER    daylight_detector_serialize, n_dd_sb1, 0
    mov     dword ptr [r13 + 0], 8
    mov     dword ptr [r13 + 4], 2
    BSER    daylight_detector_serialize, n_dd_sb2, 0
    mov     dword ptr [r13 + 4], 1
    lea     rdi, [rip + s16ab_buf]
    mov     esi, 23
    call    daylight_detector_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    BRAW    n_ab_den, 1
    mov     dword ptr [rip + s16ab_buf], 0x31444C45
    lea     rdi, [rip + s16ab_buf]
    mov     esi, 24
    call    daylight_detector_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    BRAW    n_ab_dem, 1
    mov     dword ptr [rip + s16ab_buf + 4], 16
    lea     rdi, [rip + s16ab_buf]
    mov     esi, 24
    call    daylight_detector_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    BRAW    n_ab_dv, 1
    BSER    daylight_detector_serialize, n_ab_ser, 24
    lea     rdi, [rip + s16ab_buf]
    mov     esi, 24
    call    daylight_detector_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    BRAW    n_ab_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    daylight_detector_equals
    mov     edi, eax
    BRAW    n_ab_deeq, 1
    mov     rdi, r13
    call    daylight_detector_clear
    B1      daylight_detector_get_power, n_ab_clr, 0
.Lab_dd_skip:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
