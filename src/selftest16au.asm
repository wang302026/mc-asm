.include "src/selftest16common.inc"

# Batch AU: composter_fill, campfire_progress, cauldron_water, hive_honey

.section .rodata
m_au_cre:  .asciz "au.create.nonnull"
m_au_zero: .asciz "au.create.zero"
m_au_clr:  .asciz "au.clear.zero"
m_au_gn:   .asciz "au.null.get_m1"
m_au_gn0:  .asciz "au.null.bool0"
m_au_actn: .asciz "au.null.act0"
m_au_rsn:  .asciz "au.null.reset0"
m_au_cpn:  .asciz "au.copy.null0"
m_au_cp:   .asciz "au.copy.1"
m_au_eq:   .asciz "au.copy.equals1"
m_au_eq0:  .asciz "au.mutated.equals0"
m_au_cp2:  .asciz "au.copy.restore1"
m_au_sern: .asciz "au.ser.null0"
m_au_serc: .asciz "au.ser.cap23_0"
m_au_ser:  .asciz "au.ser.len24"
m_au_mg:   .asciz "au.ser.magic"
m_au_r12:  .asciz "au.ser.res12_0"
m_au_r16:  .asciz "au.ser.res16_0"
m_au_r20:  .asciz "au.ser.res20_0"
m_au_den:  .asciz "au.deser.len23_0"
m_au_dem:  .asciz "au.deser.magic0"
m_au_dv:   .asciz "au.deser.badval0"
m_au_deq:  .asciz "au.deser.equals1"

c_add1:    .asciz "composter.add1_0"
c_add8:    .asciz "composter.add8_1"
c_lv8:     .asciz "composter.level8"
c_ready1:  .asciz "composter.ready1"
c_addov:   .asciz "composter.add_full_0"
c_lv8b:    .asciz "composter.level8_after"
c_empty:   .asciz "composter.empty1"
c_lv0:     .asciz "composter.level0"
c_rdy0:    .asciz "composter.ready0"
c_sg:      .asciz "composter.ser.level8"
c_sb:      .asciz "composter.ser.level9_0"

f_tk29:    .asciz "campfire.tick29_0"
f_ct29:    .asciz "campfire.cook29"
f_tk30:    .asciz "campfire.tick30_1"
f_ct30:    .asciz "campfire.cook30"
f_tk31:    .asciz "campfire.tick_done_0"
f_ext:     .asciz "campfire.extinguish1"
f_lit0:    .asciz "campfire.lit0"
f_ct0:     .asciz "campfire.cook0_ext"
f_tkoff:   .asciz "campfire.tick_off_0"
f_rel:     .asciz "campfire.relight1"
f_lit1:    .asciz "campfire.lit1"
f_rck:     .asciz "campfire.reset_cook1"
f_ct0b:    .asciz "campfire.cook0"
f_sg1:     .asciz "campfire.ser.cook0"
f_sg2:     .asciz "campfire.ser.lit1"
f_sb1:     .asciz "campfire.ser.lit0_cook1_0"
f_sb2:     .asciz "campfire.ser.cook31_0"
f_dv:      .asciz "campfire.deser.lit0_cook1_0"

k_db0:     .asciz "cauldron.drain_empty0"
k_ad1:     .asciz "cauldron.add1_1"
k_lv1:     .asciz "cauldron.level1"
k_ad2:     .asciz "cauldron.add2_1"
k_ad3:     .asciz "cauldron.add3_1"
k_lv3:     .asciz "cauldron.level3"
k_ad4:     .asciz "cauldron.add4_0"
k_dr1:     .asciz "cauldron.drain1_1"
k_lv2:     .asciz "cauldron.level2"
k_clr:     .asciz "cauldron.clear1"
k_lv0:     .asciz "cauldron.level0"
k_sg:      .asciz "cauldron.ser.level3"
k_sb:      .asciz "cauldron.ser.level4_0"

b_ad1:     .asciz "beehive.add1_1"
b_ad2:     .asciz "beehive.add2_1"
b_ad3:     .asciz "beehive.add3_1"
b_ad4:     .asciz "beehive.add4_1"
b_ad5:     .asciz "beehive.add5_1"
b_h5:      .asciz "beehive.honey5"
b_full1:   .asciz "beehive.full1"
b_ad6:     .asciz "beehive.add_at_full_0"
b_hv1:     .asciz "beehive.harvest1"
b_h0:      .asciz "beehive.honey0"
b_f0:      .asciz "beehive.full0"
b_hv0:     .asciz "beehive.harvest_empty_0"
b_sg1:     .asciz "beehive.ser.honey5"
b_sg2:     .asciz "beehive.ser.full1"
b_sb1:     .asciz "beehive.ser.honey5_full0_0"
b_sb2:     .asciz "beehive.ser.honey4_full1_0"
b_sb3:     .asciz "beehive.ser.honey6_0"

.text
.global selftest16au_main
.type selftest16au_main, @function
selftest16au_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# composter_fill
    call    composter_fill_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_au_cre, 1
    test    r13, r13
    jz      .Lau1
    X1      composter_fill_get_level, m_au_zero, 0
    X1      composter_fill_is_ready, c_rdy0, 0
    mov     r14d, 7
.Lau_cp_l:
    mov     rdi, r13
    call    composter_fill_add_compost
    dec     r14d
    jnz     .Lau_cp_l
    X1      composter_fill_get_level, c_add1, 7
    X1      composter_fill_add_compost, c_add8, 1
    X1      composter_fill_get_level, c_lv8, 8
    X1      composter_fill_is_ready, c_ready1, 1
    X1      composter_fill_add_compost, c_addov, 0
    X1      composter_fill_get_level, c_lv8b, 8
    X1      composter_fill_empty_bin, c_empty, 1
    X1      composter_fill_get_level, c_lv0, 0
    X1N     composter_fill_get_level, m_au_gn, -1
    X1N     composter_fill_is_ready, m_au_gn0, 0
    X1N     composter_fill_add_compost, m_au_actn, 0
    X1N     composter_fill_empty_bin, m_au_actn, 0
    X1N     composter_fill_reset, m_au_rsn, 0
    mov     dword ptr [r13 + 0], 8
    call    composter_fill_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    composter_fill_copy
    mov     edi, eax
    XRAW    m_au_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    composter_fill_copy
    mov     edi, eax
    XRAW    m_au_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    composter_fill_equals
    mov     edi, eax
    XRAW    m_au_eq, 1
    mov     rdi, rbx
    call    composter_fill_empty_bin
    mov     rdi, rbx
    mov     rsi, r13
    call    composter_fill_equals
    mov     edi, eax
    XRAW    m_au_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    composter_fill_copy
    mov     edi, eax
    XRAW    m_au_cp2, 1
    XSERN   composter_fill_serialize, m_au_sern, 0
    XSERC   composter_fill_serialize, m_au_serc, 0
    XSER    composter_fill_serialize, m_au_ser, 24
    XWORD   m_au_mg, 0, 0x31464C43
    XWORD   c_sg, 4, 8
    XWORD   m_au_r12, 12, 0
    XWORD   m_au_r16, 16, 0
    XWORD   m_au_r20, 20, 0
    mov     dword ptr [r13 + 0], 9
    XSER    composter_fill_serialize, c_sb, 0
    mov     dword ptr [r13 + 0], 8
    XDEN    composter_fill_deserialize, m_au_den
    XDMG    composter_fill_deserialize, m_au_dem, 0x31464C44
    XDVAL   composter_fill_deserialize, 4, 9, m_au_dv
    XSER    composter_fill_serialize, m_au_ser, 24
    XDOK    composter_fill_deserialize, m_au_deq
    mov     rdi, r12
    mov     rsi, r13
    call    composter_fill_equals
    mov     edi, eax
    XRAW    m_au_deq, 1
    mov     rdi, r13
    call    composter_fill_clear
    X1      composter_fill_get_level, m_au_clr, 0
.Lau1:

# campfire_progress
    call    campfire_progress_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_au_cre, 1
    test    r13, r13
    jz      .Lau2
    X1      campfire_progress_get_cook_time, m_au_zero, 0
    mov     r14d, 29
.Lau_cf_l:
    mov     rdi, r13
    call    campfire_progress_tick
    mov     edi, eax
    XRAW    f_tk29, 0
    dec     r14d
    jnz     .Lau_cf_l
    X1      campfire_progress_get_cook_time, f_ct29, 29
    X1      campfire_progress_tick, f_tk30, 1
    X1      campfire_progress_get_cook_time, f_ct30, 30
    X1      campfire_progress_tick, f_tk31, 0
    X1      campfire_progress_extinguish, f_ext, 1
    X1      campfire_progress_get_lit, f_lit0, 0
    X1      campfire_progress_get_cook_time, f_ct0, 0
    X1      campfire_progress_tick, f_tkoff, 0
    X1      campfire_progress_relight, f_rel, 1
    X1      campfire_progress_get_lit, f_lit1, 1
    X1      campfire_progress_reset_cook, f_rck, 1
    X1      campfire_progress_get_cook_time, f_ct0b, 0
    X1N     campfire_progress_get_cook_time, m_au_gn, -1
    X1N     campfire_progress_get_lit, m_au_gn, -1
    X1N     campfire_progress_tick, m_au_actn, 0
    X1N     campfire_progress_extinguish, m_au_actn, 0
    X1N     campfire_progress_relight, m_au_actn, 0
    X1N     campfire_progress_reset_cook, m_au_actn, 0
    X1N     campfire_progress_reset, m_au_rsn, 0
    call    campfire_progress_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    campfire_progress_copy
    mov     edi, eax
    XRAW    m_au_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    campfire_progress_copy
    mov     edi, eax
    XRAW    m_au_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    campfire_progress_equals
    mov     edi, eax
    XRAW    m_au_eq, 1
    mov     rdi, rbx
    call    campfire_progress_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    campfire_progress_equals
    mov     edi, eax
    XRAW    m_au_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    campfire_progress_copy
    mov     edi, eax
    XRAW    m_au_cp2, 1
    XSERN   campfire_progress_serialize, m_au_sern, 0
    XSERC   campfire_progress_serialize, m_au_serc, 0
    XSER    campfire_progress_serialize, m_au_ser, 24
    XWORD   m_au_mg, 0, 0x31504643
    XWORD   f_sg1, 4, 0
    XWORD   f_sg2, 8, 1
    XWORD   m_au_r12, 12, 0
    XWORD   m_au_r16, 16, 0
    XWORD   m_au_r20, 20, 0
    mov     dword ptr [r13 + 4], 0
    mov     dword ptr [r13 + 0], 1
    XSER    campfire_progress_serialize, f_sb1, 0
    mov     dword ptr [r13 + 4], 1
    mov     dword ptr [r13 + 0], 31
    XSER    campfire_progress_serialize, f_sb2, 0
    mov     dword ptr [r13 + 0], 0
    XDEN    campfire_progress_deserialize, m_au_den
    XDMG    campfire_progress_deserialize, m_au_dem, 0x31504644
    XDVAL   campfire_progress_deserialize, 8, 2, m_au_dv
    XSER    campfire_progress_serialize, m_au_ser, 24
    mov     dword ptr [x16_buf + 8], 0
    mov     dword ptr [x16_buf + 4], 1
    lea     rdi, [rip + x16_buf]
    mov     esi, 24
    call    campfire_progress_deserialize
    mov     edi, eax
    XRAW    f_dv, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    XSER    campfire_progress_serialize, m_au_ser, 24
    XDOK    campfire_progress_deserialize, m_au_deq
    mov     rdi, r12
    mov     rsi, r13
    call    campfire_progress_equals
    mov     edi, eax
    XRAW    m_au_deq, 1
    mov     rdi, r13
    call    campfire_progress_clear
    X1      campfire_progress_get_cook_time, m_au_clr, 0
    X1      campfire_progress_get_lit, m_au_clr, 0
.Lau2:

# cauldron_water
    call    cauldron_water_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_au_cre, 1
    test    r13, r13
    jz      .Lau3
    X1      cauldron_water_get_level, m_au_zero, 0
    X1      cauldron_water_drain_bucket, k_db0, 0
    X1      cauldron_water_add_bucket, k_ad1, 1
    X1      cauldron_water_get_level, k_lv1, 1
    X1      cauldron_water_add_bucket, k_ad2, 1
    X1      cauldron_water_add_bucket, k_ad3, 1
    X1      cauldron_water_get_level, k_lv3, 3
    X1      cauldron_water_add_bucket, k_ad4, 0
    X1      cauldron_water_drain_bucket, k_dr1, 1
    X1      cauldron_water_get_level, k_lv2, 2
    X1      cauldron_water_empty_cauldron, k_clr, 1
    X1      cauldron_water_get_level, k_lv0, 0
    X1N     cauldron_water_get_level, m_au_gn, -1
    X1N     cauldron_water_add_bucket, m_au_actn, 0
    X1N     cauldron_water_drain_bucket, m_au_actn, 0
    X1N     cauldron_water_empty_cauldron, m_au_actn, 0
    X1N     cauldron_water_reset, m_au_rsn, 0
    X1      cauldron_water_add_bucket, k_ad1, 1
    X1      cauldron_water_add_bucket, k_ad1, 1
    X1      cauldron_water_add_bucket, k_ad1, 1
    call    cauldron_water_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    cauldron_water_copy
    mov     edi, eax
    XRAW    m_au_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    cauldron_water_copy
    mov     edi, eax
    XRAW    m_au_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    cauldron_water_equals
    mov     edi, eax
    XRAW    m_au_eq, 1
    mov     rdi, rbx
    call    cauldron_water_clear
    mov     rdi, rbx
    mov     rsi, r13
    call    cauldron_water_equals
    mov     edi, eax
    XRAW    m_au_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    cauldron_water_copy
    mov     edi, eax
    XRAW    m_au_cp2, 1
    XSERN   cauldron_water_serialize, m_au_sern, 0
    XSERC   cauldron_water_serialize, m_au_serc, 0
    XSER    cauldron_water_serialize, m_au_ser, 24
    XWORD   m_au_mg, 0, 0x31574143
    XWORD   k_sg, 4, 3
    XWORD   m_au_r12, 12, 0
    XWORD   m_au_r16, 16, 0
    XWORD   m_au_r20, 20, 0
    mov     dword ptr [r13 + 0], 4
    XSER    cauldron_water_serialize, k_sb, 0
    mov     dword ptr [r13 + 0], 3
    XDEN    cauldron_water_deserialize, m_au_den
    XDMG    cauldron_water_deserialize, m_au_dem, 0x31574144
    XDVAL   cauldron_water_deserialize, 4, 4, m_au_dv
    XSER    cauldron_water_serialize, m_au_ser, 24
    XDOK    cauldron_water_deserialize, m_au_deq
    mov     rdi, r12
    mov     rsi, r13
    call    cauldron_water_equals
    mov     edi, eax
    XRAW    m_au_deq, 1
    mov     rdi, r13
    call    cauldron_water_clear
    X1      cauldron_water_get_level, m_au_clr, 0
.Lau3:

# hive_honey
    call    hive_honey_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_au_cre, 1
    test    r13, r13
    jz      .Lau4
    X1      hive_honey_get_honey, m_au_zero, 0
    X1      hive_honey_get_full, m_au_zero, 0
    X1      hive_honey_harvest, b_hv0, 0
    X1      hive_honey_add_honey, b_ad1, 1
    X1      hive_honey_add_honey, b_ad2, 1
    X1      hive_honey_add_honey, b_ad3, 1
    X1      hive_honey_add_honey, b_ad4, 1
    X1      hive_honey_add_honey, b_ad5, 1
    X1      hive_honey_get_honey, b_h5, 5
    X1      hive_honey_get_full, b_full1, 1
    X1      hive_honey_add_honey, b_ad6, 0
    X1      hive_honey_harvest, b_hv1, 1
    X1      hive_honey_get_honey, b_h0, 0
    X1      hive_honey_get_full, b_f0, 0
    X1      hive_honey_harvest, b_hv0, 0
    X1N     hive_honey_get_honey, m_au_gn, -1
    X1N     hive_honey_get_full, m_au_gn, -1
    X1N     hive_honey_add_honey, m_au_actn, 0
    X1N     hive_honey_harvest, m_au_actn, 0
    X1N     hive_honey_reset, m_au_rsn, 0
    call    hive_honey_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    hive_honey_copy
    mov     edi, eax
    XRAW    m_au_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    hive_honey_copy
    mov     edi, eax
    XRAW    m_au_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    hive_honey_equals
    mov     edi, eax
    XRAW    m_au_eq, 1
    mov     rdi, rbx
    call    hive_honey_add_honey
    mov     rdi, rbx
    mov     rsi, r13
    call    hive_honey_equals
    mov     edi, eax
    XRAW    m_au_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    hive_honey_copy
    mov     edi, eax
    XRAW    m_au_cp2, 1
    XSERN   hive_honey_serialize, m_au_sern, 0
    XSERC   hive_honey_serialize, m_au_serc, 0
    mov     dword ptr [r13 + 0], 5
    mov     dword ptr [r13 + 4], 1
    XSER    hive_honey_serialize, m_au_ser, 24
    XWORD   m_au_mg, 0, 0x31484542
    XWORD   b_sg1, 4, 5
    XWORD   b_sg2, 8, 1
    XWORD   m_au_r12, 12, 0
    XWORD   m_au_r16, 16, 0
    XWORD   m_au_r20, 20, 0
    mov     dword ptr [r13 + 4], 0
    XSER    hive_honey_serialize, b_sb1, 0
    mov     dword ptr [r13 + 0], 4
    mov     dword ptr [r13 + 4], 1
    XSER    hive_honey_serialize, b_sb2, 0
    mov     dword ptr [r13 + 0], 6
    mov     dword ptr [r13 + 4], 1
    XSER    hive_honey_serialize, b_sb3, 0
    mov     dword ptr [r13 + 0], 5
    mov     dword ptr [r13 + 4], 1
    XSER    hive_honey_serialize, m_au_ser, 24
    XDEN    hive_honey_deserialize, m_au_den
    XDMG    hive_honey_deserialize, m_au_dem, 0x31484543
    XDVAL   hive_honey_deserialize, 4, 6, m_au_dv
    XSER    hive_honey_serialize, m_au_ser, 24
    mov     dword ptr [x16_buf + 8], 0
    lea     rdi, [rip + x16_buf]
    mov     esi, 24
    call    hive_honey_deserialize
    mov     edi, eax
    XRAW    m_au_dv, 0
    XSER    hive_honey_serialize, m_au_ser, 24
    XDOK    hive_honey_deserialize, m_au_deq
    mov     rdi, r12
    mov     rsi, r13
    call    hive_honey_equals
    mov     edi, eax
    XRAW    m_au_deq, 1
    mov     rdi, r13
    call    hive_honey_clear
    X1      hive_honey_get_honey, m_au_clr, 0
    X1      hive_honey_get_full, m_au_clr, 0
.Lau4:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
