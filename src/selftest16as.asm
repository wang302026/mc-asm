.include "src/selftest16common.inc"

# Batch AS: bamboo_shoot, pink_petals, torchflower_grow, azalea_bloom

.section .rodata
m_cre:      .asciz "as.create.nonnull"
m_zero:     .asciz "as.create.zero"
m_clr:      .asciz "as.clear.zero"
m_gn:       .asciz "as.null.get_m1"
m_gn0:      .asciz "as.null.bool0"
m_actn:     .asciz "as.null.act0"
m_rsn:      .asciz "as.null.reset0"
m_cpn:      .asciz "as.copy.null0"
m_cp:       .asciz "as.copy.1"
m_eq:       .asciz "as.copy.equals1"
m_eq0:      .asciz "as.mutated.equals0"
m_cp2:      .asciz "as.copy.restore1"
m_sern:     .asciz "as.ser.null0"
m_serc:     .asciz "as.ser.cap23_0"
m_ser:      .asciz "as.ser.len24"
m_mg:       .asciz "as.ser.magic"
m_r12:      .asciz "as.ser.res12_0"
m_r16:      .asciz "as.ser.res16_0"
m_r20:      .asciz "as.ser.res20_0"
m_den:      .asciz "as.deser.len23_0"
m_dem:      .asciz "as.deser.magic0"
m_dv:       .asciz "as.deser.badval0"
m_deq:      .asciz "as.deser.equals1"

n_bb_h2:    .asciz "bamboo.height2"
n_bb_l1:    .asciz "bamboo.leaves1"
n_bb_h3:    .asciz "bamboo.height3"
n_bb_gr0:   .asciz "bamboo.grow_at3_0"
n_bb_sg1:   .asciz "bamboo.ser.height2"
n_bb_sg2:   .asciz "bamboo.ser.leaves1"
n_bb_sb1:   .asciz "bamboo.ser.h0_leaves1_0"
n_bb_sb2:   .asciz "bamboo.ser.h4_0"

n_pk_c4:    .asciz "pinkpetals.count4"
n_pk_ad0:   .asciz "pinkpetals.add_at4_0"
n_pk_f3:    .asciz "pinkpetals.facing3"
n_pk_f0:    .asciz "pinkpetals.facing0"
n_pk_sg1:   .asciz "pinkpetals.ser.count3"
n_pk_sg2:   .asciz "pinkpetals.ser.facing1"
n_pk_sb0:   .asciz "pinkpetals.ser.count0_0"
n_pk_sb5:   .asciz "pinkpetals.ser.count5_0"

n_tf_s1:    .asciz "torchflower.stage1"
n_tf_s2:    .asciz "torchflower.stage2"
n_tf_m1:    .asciz "torchflower.mature1"
n_tf_gr0:   .asciz "torchflower.grow_at2_0"
n_tf_sg:    .asciz "torchflower.ser.stage1"
n_tf_sb:    .asciz "torchflower.ser.stage3_0"

n_az_st:    .asciz "azalea.start1"
n_az_b1:    .asciz "azalea.blooming1"
n_az_t40:   .asciz "azalea.timer40"
n_az_st2:   .asciz "azalea.start_again0"
n_az_t1:    .asciz "azalea.timer1"
n_az_done:  .asciz "azalea.last_tick1"
n_az_b0:    .asciz "azalea.blooming0"
n_az_t0:    .asciz "azalea.timer0"
n_az_sg1:   .asciz "azalea.ser.blooming1"
n_az_sg2:   .asciz "azalea.ser.timer39"
n_az_sb1:   .asciz "azalea.ser.blooming0_timer1_0"
n_az_sb2:   .asciz "azalea.ser.timer41_0"

.text
.global selftest16as_main
.type selftest16as_main, @function
selftest16as_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# bamboo_shoot
    call    bamboo_shoot_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Las1
    X1      bamboo_shoot_get_height, m_zero, 0
    X1      bamboo_shoot_get_leaves, m_zero, 0
    X1      bamboo_shoot_grow, m_zero, 1
    X1      bamboo_shoot_get_height, m_zero, 1
    X1      bamboo_shoot_get_leaves, m_zero, 0
    X1      bamboo_shoot_grow, m_zero, 1
    X1      bamboo_shoot_get_height, n_bb_h2, 2
    X1      bamboo_shoot_get_leaves, n_bb_l1, 1
    X1      bamboo_shoot_grow, m_zero, 1
    X1      bamboo_shoot_get_height, n_bb_h3, 3
    X1      bamboo_shoot_grow, n_bb_gr0, 0
    X1N     bamboo_shoot_get_height, m_gn, -1
    X1N     bamboo_shoot_get_leaves, m_gn, -1
    X1N     bamboo_shoot_grow, m_actn, 0
    X1N     bamboo_shoot_reset, m_rsn, 0
    X1      bamboo_shoot_reset, m_zero, 1
    X1      bamboo_shoot_grow, m_zero, 1
    X1      bamboo_shoot_grow, m_zero, 1
    call    bamboo_shoot_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    bamboo_shoot_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    bamboo_shoot_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    bamboo_shoot_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    bamboo_shoot_grow
    mov     rdi, rbx
    mov     rsi, r13
    call    bamboo_shoot_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    bamboo_shoot_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   bamboo_shoot_serialize, m_sern, 0
    XSERC   bamboo_shoot_serialize, m_serc, 0
    XSER    bamboo_shoot_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x31534242
    XWORD   n_bb_sg1, 4, 2
    XWORD   n_bb_sg2, 8, 1
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 0
    XSER    bamboo_shoot_serialize, n_bb_sb1, 0
    mov     dword ptr [r13 + 0], 4
    XSER    bamboo_shoot_serialize, n_bb_sb2, 0
    mov     dword ptr [r13 + 0], 2
    XDEN    bamboo_shoot_deserialize, m_den
    XDMG    bamboo_shoot_deserialize, m_dem, 0x31534243
    XDVAL   bamboo_shoot_deserialize, 4, 4, m_dv
    XSER    bamboo_shoot_serialize, m_ser, 24
    XDOK    bamboo_shoot_deserialize, m_deq
    mov     rdi, r12
    mov     rsi, r13
    call    bamboo_shoot_equals
    mov     edi, eax
    XRAW    m_deq, 1
    mov     rdi, r13
    call    bamboo_shoot_clear
    X1      bamboo_shoot_get_height, m_clr, 0
    X1      bamboo_shoot_get_leaves, m_clr, 0
.Las1:

# pink_petals
    call    pink_petals_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Las2
    X1      pink_petals_get_count, m_zero, 1
    X1      pink_petals_get_facing, m_zero, 0
    mov     r14d, 3
.Las_pk_l1:
    mov     rdi, r13
    call    pink_petals_add
    dec     r14d
    jnz     .Las_pk_l1
    X1      pink_petals_get_count, n_pk_c4, 4
    X1      pink_petals_add, n_pk_ad0, 0
    mov     r14d, 3
.Las_pk_l2:
    mov     rdi, r13
    call    pink_petals_rotate
    dec     r14d
    jnz     .Las_pk_l2
    X1      pink_petals_get_facing, n_pk_f3, 3
    X1      pink_petals_rotate, m_zero, 1
    X1      pink_petals_get_facing, n_pk_f0, 0
    X1N     pink_petals_get_count, m_gn, -1
    X1N     pink_petals_get_facing, m_gn, -1
    X1N     pink_petals_add, m_actn, 0
    X1N     pink_petals_rotate, m_actn, 0
    X1N     pink_petals_reset, m_rsn, 0
    X1      pink_petals_reset, m_zero, 1
    mov     rdi, r13
    call    pink_petals_add
    mov     rdi, r13
    call    pink_petals_add
    mov     rdi, r13
    call    pink_petals_rotate
    call    pink_petals_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    pink_petals_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    pink_petals_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    pink_petals_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    pink_petals_add
    mov     rdi, rbx
    mov     rsi, r13
    call    pink_petals_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    pink_petals_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   pink_petals_serialize, m_sern, 0
    XSERC   pink_petals_serialize, m_serc, 0
    XSER    pink_petals_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x31504B50
    XWORD   n_pk_sg1, 4, 3
    XWORD   n_pk_sg2, 8, 1
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 0
    XSER    pink_petals_serialize, n_pk_sb0, 0
    mov     dword ptr [r13 + 0], 5
    XSER    pink_petals_serialize, n_pk_sb5, 0
    mov     dword ptr [r13 + 0], 3
    XDEN    pink_petals_deserialize, m_den
    XDMG    pink_petals_deserialize, m_dem, 0x31504B51
    XDVAL   pink_petals_deserialize, 4, 5, m_dv
    XSER    pink_petals_serialize, m_ser, 24
    XDOK    pink_petals_deserialize, m_deq
    mov     rdi, r12
    mov     rsi, r13
    call    pink_petals_equals
    mov     edi, eax
    XRAW    m_deq, 1
    mov     rdi, r13
    call    pink_petals_clear
    X1      pink_petals_get_count, m_clr, 0
    X1      pink_petals_get_facing, m_clr, 0
.Las2:

# torchflower_grow
    call    torchflower_grow_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Las3
    X1      torchflower_grow_get_stage, m_zero, 0
    X1      torchflower_grow_is_mature, m_zero, 0
    X1      torchflower_grow_grow, n_tf_s1, 1
    X1      torchflower_grow_get_stage, n_tf_s1, 1
    X1      torchflower_grow_grow, n_tf_s2, 1
    X1      torchflower_grow_get_stage, n_tf_s2, 2
    X1      torchflower_grow_is_mature, n_tf_m1, 1
    X1      torchflower_grow_grow, n_tf_gr0, 0
    X1N     torchflower_grow_get_stage, m_gn, -1
    X1N     torchflower_grow_is_mature, m_gn0, 0
    X1N     torchflower_grow_grow, m_actn, 0
    X1N     torchflower_grow_reset, m_rsn, 0
    X1      torchflower_grow_reset, m_zero, 1
    X1      torchflower_grow_grow, n_tf_s1, 1
    call    torchflower_grow_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    torchflower_grow_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    torchflower_grow_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    torchflower_grow_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    torchflower_grow_grow
    mov     rdi, rbx
    mov     rsi, r13
    call    torchflower_grow_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    torchflower_grow_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   torchflower_grow_serialize, m_sern, 0
    XSERC   torchflower_grow_serialize, m_serc, 0
    XSER    torchflower_grow_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x31474654
    XWORD   n_tf_sg, 4, 1
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 3
    XSER    torchflower_grow_serialize, n_tf_sb, 0
    mov     dword ptr [r13 + 0], 1
    XDEN    torchflower_grow_deserialize, m_den
    XDMG    torchflower_grow_deserialize, m_dem, 0x31474655
    XDVAL   torchflower_grow_deserialize, 4, 3, m_dv
    XSER    torchflower_grow_serialize, m_ser, 24
    XDOK    torchflower_grow_deserialize, m_deq
    mov     rdi, r12
    mov     rsi, r13
    call    torchflower_grow_equals
    mov     edi, eax
    XRAW    m_deq, 1
    mov     rdi, r13
    call    torchflower_grow_clear
    X1      torchflower_grow_get_stage, m_clr, 0
.Las3:

# azalea_bloom
    call    azalea_bloom_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    XRAW    m_cre, 1
    test    r13, r13
    jz      .Las4
    X1      azalea_bloom_get_blooming, m_zero, 0
    X1      azalea_bloom_get_timer, m_zero, 0
    X1      azalea_bloom_tick, m_zero, 0
    X1      azalea_bloom_start, n_az_st, 1
    X1      azalea_bloom_get_blooming, n_az_b1, 1
    X1      azalea_bloom_get_timer, n_az_t40, 40
    X1      azalea_bloom_start, n_az_st2, 0
    mov     r14d, 39
.Las_az_l1:
    mov     rdi, r13
    call    azalea_bloom_tick
    dec     r14d
    jnz     .Las_az_l1
    X1      azalea_bloom_get_timer, n_az_t1, 1
    X1      azalea_bloom_get_blooming, n_az_b1, 1
    X1      azalea_bloom_tick, n_az_done, 1
    X1      azalea_bloom_get_timer, n_az_t0, 0
    X1      azalea_bloom_get_blooming, n_az_b0, 0
    X1      azalea_bloom_tick, m_zero, 0
    X1      azalea_bloom_reset, n_az_st, 1
    X1N     azalea_bloom_get_blooming, m_gn, -1
    X1N     azalea_bloom_get_timer, m_gn, -1
    X1N     azalea_bloom_start, m_actn, 0
    X1N     azalea_bloom_tick, m_actn, -1
    X1N     azalea_bloom_reset, m_rsn, 0
    X1      azalea_bloom_start, n_az_st, 1
    mov     rdi, r13
    call    azalea_bloom_tick
    call    azalea_bloom_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    azalea_bloom_copy
    mov     edi, eax
    XRAW    m_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    azalea_bloom_copy
    mov     edi, eax
    XRAW    m_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    azalea_bloom_equals
    mov     edi, eax
    XRAW    m_eq, 1
    mov     rdi, rbx
    call    azalea_bloom_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    azalea_bloom_equals
    mov     edi, eax
    XRAW    m_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    azalea_bloom_copy
    mov     edi, eax
    XRAW    m_cp2, 1
    XSERN   azalea_bloom_serialize, m_sern, 0
    XSERC   azalea_bloom_serialize, m_serc, 0
    XSER    azalea_bloom_serialize, m_ser, 24
    XWORD   m_mg, 0, 0x31425A41
    XWORD   n_az_sg1, 4, 1
    XWORD   n_az_sg2, 8, 39
    XWORD   m_r12, 12, 0
    XWORD   m_r16, 16, 0
    XWORD   m_r20, 20, 0
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    XSER    azalea_bloom_serialize, n_az_sb1, 0
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 4], 41
    XSER    azalea_bloom_serialize, n_az_sb2, 0
    mov     dword ptr [r13 + 4], 39
    XDEN    azalea_bloom_deserialize, m_den
    XDMG    azalea_bloom_deserialize, m_dem, 0x31425A42
    XDVAL   azalea_bloom_deserialize, 8, 41, m_dv
    XSER    azalea_bloom_serialize, m_ser, 24
    XDOK    azalea_bloom_deserialize, m_deq
    mov     rdi, r12
    mov     rsi, r13
    call    azalea_bloom_equals
    mov     edi, eax
    XRAW    m_deq, 1
    mov     rdi, r13
    call    azalea_bloom_clear
    X1      azalea_bloom_get_blooming, m_clr, 0
    X1      azalea_bloom_get_timer, m_clr, 0
.Las4:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
