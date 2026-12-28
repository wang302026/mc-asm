.include "src/selftest16common.inc"

# Batch AP: mud_drying, farmland_moisture, leaf_decay, chorus_flower

.section .rodata
m_cre:      .asciz "ap.create.nonnull"
m_zero:     .asciz "ap.create.zero"
m_clr:      .asciz "ap.clear.zero"
m_gn:       .asciz "ap.null.get_m1"
m_gn0:      .asciz "ap.null.bool0"
m_actn:     .asciz "ap.null.act0"
m_rsn:      .asciz "ap.null.reset0"
m_cpn:      .asciz "ap.copy.null0"
m_cp:       .asciz "ap.copy.1"
m_eq:       .asciz "ap.copy.equals1"
m_eq0:      .asciz "ap.mutated.equals0"
m_cp2:      .asciz "ap.copy.restore1"
m_sern:     .asciz "ap.ser.null0"
m_serc:     .asciz "ap.ser.cap23_0"
m_ser:      .asciz "ap.ser.len24"
m_mg:       .asciz "ap.ser.magic"
m_r12:      .asciz "ap.ser.res12_0"
m_r16:      .asciz "ap.ser.res16_0"
m_r20:      .asciz "ap.ser.res20_0"
m_den:      .asciz "ap.deser.len23_0"
m_dem:      .asciz "ap.deser.magic0"
m_dv:       .asciz "ap.deser.badval0"
m_de:       .asciz "ap.deser.ok"
m_deeq:     .asciz "ap.deser.equals1"

n_md_id0:   .asciz "mud.is_drying0"
n_md_tk0:   .asciz "mud.tick_idle0"
n_md_st:    .asciz "mud.start1"
n_md_d1:    .asciz "mud.drying1"
n_md_t10:   .asciz "mud.timer10"
n_md_id1:   .asciz "mud.is_drying1"
n_md_st2:   .asciz "mud.start_again0"
n_md_t1:    .asciz "mud.timer1"
n_md_done:  .asciz "mud.last_tick1"
n_md_d0:    .asciz "mud.drying0_end"
n_md_t0:    .asciz "mud.timer0"
n_md_sg1:   .asciz "mud.ser.drying1"
n_md_sg2:   .asciz "mud.ser.timer9"
n_md_sb1:   .asciz "mud.ser.drying0_timer1_0"
n_md_sb2:   .asciz "mud.ser.timer11_0"

n_fm_iw0:   .asciz "farmland.is_wet0"
n_fm_hy:    .asciz "farmland.hydrate1"
n_fm_m7:    .asciz "farmland.moisture7"
n_fm_iw1:   .asciz "farmland.is_wet1"
n_fm_hy2:   .asciz "farmland.hydrate_again0"
n_fm_m1:    .asciz "farmland.moisture1"
n_fm_done:  .asciz "farmland.last_tick1"
n_fm_m0:    .asciz "farmland.moisture0"
n_fm_iw2:   .asciz "farmland.is_wet_after0"
n_fm_sg:    .asciz "farmland.ser.moisture7"
n_fm_sb:    .asciz "farmland.ser.moisture8_0"

n_ld_id0:   .asciz "leaf.is_decaying0"
n_ld_tk0:   .asciz "leaf.tick_idle0"
n_ld_st:    .asciz "leaf.start1"
n_ld_dc1:   .asciz "leaf.decaying1"
n_ld_id1:   .asciz "leaf.is_decaying1"
n_ld_st2:   .asciz "leaf.start_again0"
n_ld_dist1: .asciz "leaf.distance1"
n_ld_done:  .asciz "leaf.last_tick1"
n_ld_dist0: .asciz "leaf.distance0"
n_ld_dc0:   .asciz "leaf.decaying0_end"
n_ld_st0:   .asciz "leaf.start_at0_0"
n_ld_tk1:   .asciz "leaf.tick_after_0"
n_ld_sg1:   .asciz "leaf.ser.distance6"
n_ld_sg2:   .asciz "leaf.ser.decaying1"
n_ld_sb1:   .asciz "leaf.ser.distance0_decaying1_0"
n_ld_sb2:   .asciz "leaf.ser.distance8_0"

n_ch_gr:    .asciz "chorus.grow_1"
n_ch_a4:    .asciz "chorus.age4"
n_ch_gr5:   .asciz "chorus.grow_to5_1"
n_ch_a5:    .asciz "chorus.age5"
n_ch_m1:    .asciz "chorus.mature1"
n_ch_gr6:   .asciz "chorus.grow_at5_0"
n_ch_sg:    .asciz "chorus.ser.age2"
n_ch_sb:    .asciz "chorus.ser.age6_0"

.text
.global selftest16ap_main
.type selftest16ap_main, @function
selftest16ap_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# mud_drying
    call    mud_drying_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Lap1
    X1      mud_drying_get_drying, m_zero, 0
    X1      mud_drying_get_dry_timer, m_zero, 0
    X1      mud_drying_is_drying, n_md_id0, 0
    X1      mud_drying_tick, n_md_tk0, 0
    X1      mud_drying_start, n_md_st, 1
    X1      mud_drying_get_drying, n_md_d1, 1
    X1      mud_drying_get_dry_timer, n_md_t10, 10
    X1      mud_drying_is_drying, n_md_id1, 1
    X1      mud_drying_start, n_md_st2, 0
    mov     r14d, 9
.Lap_md_l1:
    mov     rdi, r13
    call    mud_drying_tick
    dec     r14d
    jnz     .Lap_md_l1
    X1      mud_drying_get_dry_timer, n_md_t1, 1
    X1      mud_drying_get_drying, n_md_d1, 1
    X1      mud_drying_tick, n_md_done, 1
    X1      mud_drying_get_dry_timer, n_md_t0, 0
    X1      mud_drying_get_drying, n_md_d0, 0
    X1      mud_drying_tick, n_md_tk0, 0
    X1      mud_drying_reset, n_md_st, 1
    X1N     mud_drying_get_drying, m_gn, -1
    X1N     mud_drying_get_dry_timer, m_gn, -1
    X1N     mud_drying_is_drying, m_gn0, 0
    X1N     mud_drying_start, m_actn, 0
    X1N     mud_drying_tick, m_actn, -1
    X1N     mud_drying_reset, m_rsn, 0
    X1      mud_drying_start, n_md_st, 1
    mov     rdi, r13
    call    mud_drying_tick
    call    mud_drying_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    mud_drying_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    mud_drying_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    mud_drying_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    mud_drying_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    mud_drying_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    mud_drying_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   mud_drying_serialize, m_sern, 0
    XSERC   mud_drying_serialize, m_serc, 0
    XSER    mud_drying_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x3144444D
    XWORD   n_md_sg1, 4, 1
    XWORD   n_md_sg2, 8, 9
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 0
    XSER    mud_drying_serialize, n_md_sb1, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 11
    XSER    mud_drying_serialize, n_md_sb2, 0
    mov     dword ptr [r13 + 4], 9
    XDEN    mud_drying_deserialize, m_den
    XDMG    mud_drying_deserialize, m_dem, 0x3144444E
    XDVAL   mud_drying_deserialize, 8, 11, m_dv
    XSER    mud_drying_serialize, m_ser, 24
    XDOK    mud_drying_deserialize, m_de
    mov     rdi, r12
    mov     rsi, r13
    call    mud_drying_equals
    mov     edi, eax
    XRAW    m_deeq, 1
    mov     rdi, r13
    call    mud_drying_clear
    X1      mud_drying_get_drying, m_clr, 0
    X1      mud_drying_get_dry_timer, m_clr, 0
.Lap1:

# farmland_moisture
    call    farmland_moisture_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Lap2
    X1      farmland_moisture_get_moisture, m_zero, 0
    X1      farmland_moisture_is_wet, n_fm_iw0, 0
    X1      farmland_moisture_tick, m_zero, 0
    X1      farmland_moisture_hydrate, n_fm_hy, 1
    X1      farmland_moisture_get_moisture, n_fm_m7, 7
    X1      farmland_moisture_is_wet, n_fm_iw1, 1
    X1      farmland_moisture_hydrate, n_fm_hy2, 0
    mov     r14d, 6
.Lap_fm_l1:
    mov     rdi, r13
    call    farmland_moisture_tick
    dec     r14d
    jnz     .Lap_fm_l1
    X1      farmland_moisture_get_moisture, n_fm_m1, 1
    X1      farmland_moisture_tick, n_fm_done, 1
    X1      farmland_moisture_get_moisture, n_fm_m0, 0
    X1      farmland_moisture_is_wet, n_fm_iw2, 0
    X1      farmland_moisture_tick, m_zero, 0
    X1      farmland_moisture_reset, n_fm_hy, 1
    X1N     farmland_moisture_get_moisture, m_gn, -1
    X1N     farmland_moisture_is_wet, m_gn0, 0
    X1N     farmland_moisture_hydrate, m_actn, 0
    X1N     farmland_moisture_tick, m_actn, -1
    X1N     farmland_moisture_reset, m_rsn, 0
    X1      farmland_moisture_hydrate, n_fm_hy, 1
    call    farmland_moisture_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    farmland_moisture_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    farmland_moisture_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    farmland_moisture_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    farmland_moisture_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    farmland_moisture_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    farmland_moisture_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   farmland_moisture_serialize, m_sern, 0
    XSERC   farmland_moisture_serialize, m_serc, 0
    XSER    farmland_moisture_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x31534D46
    XWORD   n_fm_sg, 4, 7
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 8
    XSER    farmland_moisture_serialize, n_fm_sb, 0
    mov     dword ptr [r13 + 0], 7
    XDEN    farmland_moisture_deserialize, m_den
    XDMG    farmland_moisture_deserialize, m_dem, 0x31534D47
    XDVAL   farmland_moisture_deserialize, 4, 8, m_dv
    XSER    farmland_moisture_serialize, m_ser, 24
    XDOK    farmland_moisture_deserialize, m_de
    mov     rdi, r12
    mov     rsi, r13
    call    farmland_moisture_equals
    mov     edi, eax
    XRAW    m_deeq, 1
    mov     rdi, r13
    call    farmland_moisture_clear
    X1      farmland_moisture_get_moisture, m_clr, 0
.Lap2:

# leaf_decay
    call    leaf_decay_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Lap3
    X1      leaf_decay_get_distance, n_fm_m7, 7
    X1      leaf_decay_get_decaying, m_zero, 0
    X1      leaf_decay_is_decaying, n_ld_id0, 0
    X1      leaf_decay_tick, n_ld_tk0, 0
    X1      leaf_decay_start, n_ld_st, 1
    X1      leaf_decay_get_decaying, n_ld_dc1, 1
    X1      leaf_decay_is_decaying, n_ld_id1, 1
    X1      leaf_decay_start, n_ld_st2, 0
    mov     r14d, 6
.Lap_ld_l1:
    mov     rdi, r13
    call    leaf_decay_tick
    dec     r14d
    jnz     .Lap_ld_l1
    X1      leaf_decay_get_distance, n_ld_dist1, 1
    X1      leaf_decay_get_decaying, n_ld_dc1, 1
    X1      leaf_decay_tick, n_ld_done, 1
    X1      leaf_decay_get_distance, n_ld_dist0, 0
    X1      leaf_decay_get_decaying, n_ld_dc0, 0
    X1      leaf_decay_start, n_ld_st0, 0
    X1      leaf_decay_tick, n_ld_tk1, 0
    X1      leaf_decay_reset, n_ld_st, 1
    X1N     leaf_decay_get_distance, m_gn, -1
    X1N     leaf_decay_get_decaying, m_gn, -1
    X1N     leaf_decay_is_decaying, m_gn0, 0
    X1N     leaf_decay_start, m_actn, 0
    X1N     leaf_decay_tick, m_actn, -1
    X1N     leaf_decay_reset, m_rsn, 0
    X1      leaf_decay_start, n_ld_st, 1
    mov     rdi, r13
    call    leaf_decay_tick
    call    leaf_decay_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    leaf_decay_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    leaf_decay_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    leaf_decay_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    leaf_decay_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    leaf_decay_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    leaf_decay_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   leaf_decay_serialize, m_sern, 0
    XSERC   leaf_decay_serialize, m_serc, 0
    XSER    leaf_decay_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x3144464C
    XWORD   n_ld_sg1, 4, 6
    XWORD   n_ld_sg2, 8, 1
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 0
    XSER    leaf_decay_serialize, n_ld_sb1, 0
    mov     dword ptr [r13 + 0], 8
    mov     dword ptr [r13 + 4], 0
    XSER    leaf_decay_serialize, n_ld_sb2, 0
    mov     dword ptr [r13 + 0], 6
    mov     dword ptr [r13 + 4], 1
    XDEN    leaf_decay_deserialize, m_den
    XDMG    leaf_decay_deserialize, m_dem, 0x3144464D
    XDVAL   leaf_decay_deserialize, 4, 8, m_dv
    XSER    leaf_decay_serialize, m_ser, 24
    XDOK    leaf_decay_deserialize, m_de
    mov     rdi, r12
    mov     rsi, r13
    call    leaf_decay_equals
    mov     edi, eax
    XRAW    m_deeq, 1
    mov     rdi, r13
    call    leaf_decay_clear
    X1      leaf_decay_get_distance, m_clr, 0
    X1      leaf_decay_get_decaying, m_clr, 0
.Lap3:

# chorus_flower
    call    chorus_flower_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Lap4
    X1      chorus_flower_get_age, m_zero, 0
    X1      chorus_flower_is_mature, m_zero, 0
    mov     r14d, 4
.Lap_ch_l1:
    mov     rdi, r13
    call    chorus_flower_grow
    dec     r14d
    jnz     .Lap_ch_l1
    X1      chorus_flower_get_age, n_ch_a4, 4
    X1      chorus_flower_grow, n_ch_gr5, 1
    X1      chorus_flower_get_age, n_ch_a5, 5
    X1      chorus_flower_is_mature, n_ch_m1, 1
    X1      chorus_flower_grow, n_ch_gr6, 0
    X1N     chorus_flower_get_age, m_gn, -1
    X1N     chorus_flower_is_mature, m_gn0, 0
    X1N     chorus_flower_grow, m_actn, 0
    X1N     chorus_flower_reset, m_rsn, 0
    X1      chorus_flower_reset, n_ch_gr, 1
    X1      chorus_flower_grow, n_ch_gr, 1
    X1      chorus_flower_grow, n_ch_gr, 1
    call    chorus_flower_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    chorus_flower_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    chorus_flower_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    chorus_flower_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    chorus_flower_grow
    mov     rdi, rbx
    mov     rsi, r13
    call    chorus_flower_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    chorus_flower_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   chorus_flower_serialize, m_sern, 0
    XSERC   chorus_flower_serialize, m_serc, 0
    XSER    chorus_flower_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x31464843
    XWORD   n_ch_sg, 4, 2
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 6
    XSER    chorus_flower_serialize, n_ch_sb, 0
    mov     dword ptr [r13 + 0], 2
    XDEN    chorus_flower_deserialize, m_den
    XDMG    chorus_flower_deserialize, m_dem, 0x31464844
    XDVAL   chorus_flower_deserialize, 4, 6, m_dv
    XSER    chorus_flower_serialize, m_ser, 24
    XDOK    chorus_flower_deserialize, m_de
    mov     rdi, r12
    mov     rsi, r13
    call    chorus_flower_equals
    mov     edi, eax
    XRAW    m_deeq, 1
    mov     rdi, r13
    call    chorus_flower_clear
    X1      chorus_flower_get_age, m_clr, 0
.Lap4:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
