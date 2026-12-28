.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 16 batch P selftests:
#   piston_move, bamboo_grow, powder_snow_fall, honey_slide
# ---------------------------------------------------------------------------

.macro PCHK lbl, val
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16p_chk
.endm

.section .bss
.align 16
s16p_buf:  .skip 64
s16p_buf2: .skip 64

.section .rodata
# piston_move
n_p_cre:   .asciz "piston.create.nonnull"
n_p_e0:    .asciz "piston.create.extended0"
n_p_g0:    .asciz "piston.create.progress0"
n_p_m0:    .asciz "piston.create.moving0"
n_p_rt0:   .asciz "piston.retract.idle0"
n_p_tk0:   .asciz "piston.tick.idle0"
n_p_ex:    .asciz "piston.extend.1"
n_p_e1:    .asciz "piston.extend.extended1"
n_p_g0b:   .asciz "piston.extend.progress0"
n_p_ex2:   .asciz "piston.extend.again0"
n_p_tk1:   .asciz "piston.tick1.progress1_0"
n_p_g1:    .asciz "piston.tick1.progress1"
n_p_m1:    .asciz "piston.tick1.moving1"
n_p_tk2:   .asciz "piston.tick2.complete1"
n_p_g2:    .asciz "piston.tick2.progress2"
n_p_m0b:   .asciz "piston.tick2.moving0"
n_p_tk3:   .asciz "piston.tick3.idle0"
n_p_rt:    .asciz "piston.retract.1"
n_p_e0b:   .asciz "piston.retract.extended0"
n_p_g0c:   .asciz "piston.retract.progress0"
n_p_ex3:   .asciz "piston.extend.again1"
n_p_rs:    .asciz "piston.reset.1"
n_p_rs0:   .asciz "piston.reset.zero"
n_p_gn:    .asciz "piston.get_progress.null_m1"
n_p_en:    .asciz "piston.flags.null0"
n_p_exn:   .asciz "piston.extend.null0"
n_p_tkn:   .asciz "piston.tick.null_m1"
n_p_rtn:   .asciz "piston.retract.null0"
n_p_rsn:   .asciz "piston.reset.null0"
n_p_cpn:   .asciz "piston.copy.null0"
n_p_cp:    .asciz "piston.copy.1"
n_p_eq:    .asciz "piston.copy.equals1"
n_p_eq0:   .asciz "piston.mutated.equals0"
n_p_cp2:   .asciz "piston.copy.restore1"
n_p_sern:  .asciz "piston.ser.null0"
n_p_serc:  .asciz "piston.ser.cap23_0"
n_p_ser:   .asciz "piston.ser.len24"
n_p_serm:  .asciz "piston.ser.magic"
n_p_sere:  .asciz "piston.ser.extended1"
n_p_serg:  .asciz "piston.ser.progress1"
n_p_serr1: .asciz "piston.ser.res12_0"
n_p_serr2: .asciz "piston.ser.res16_0"
n_p_serr3: .asciz "piston.ser.res20_0"
n_p_serb1: .asciz "piston.ser.ext2_0"
n_p_serb2: .asciz "piston.ser.ext0_prog1_0"
n_p_den:   .asciz "piston.deser.len23_0"
n_p_dem:   .asciz "piston.deser.bad_magic0"
n_p_de:    .asciz "piston.deser.ok"
n_p_deeq:  .asciz "piston.deser.equals1"
n_p_deb1:  .asciz "piston.deser.ext2_0"
n_p_deb2:  .asciz "piston.deser.ext0_prog1_0"
n_p_clr:   .asciz "piston.clear.resets"

# bamboo_grow
n_b_cr17:  .asciz "bamboo.create.17_null"
n_b_cre:   .asciz "bamboo.create.nonnull"
n_b_h15:   .asciz "bamboo.create.height15"
n_b_a0:    .asciz "bamboo.create.age0"
n_b_m0:    .asciz "bamboo.create.max0"
n_b_tk1:   .asciz "bamboo.tick.age1_0"
n_b_a1:    .asciz "bamboo.tick.age1"
n_b_tk2:   .asciz "bamboo.tick.age2_0"
n_b_a2:    .asciz "bamboo.tick.age2"
n_b_tk3:   .asciz "bamboo.tick3.grow1"
n_b_h16:   .asciz "bamboo.grow.height16"
n_b_a0b:   .asciz "bamboo.grow.age0"
n_b_m1:    .asciz "bamboo.grow.max1"
n_b_tk4:   .asciz "bamboo.tick.max_again0"
n_b_fg0:   .asciz "bamboo.force.max0"
n_b_rs:    .asciz "bamboo.reset14.1"
n_b_h14:   .asciz "bamboo.reset14.height14"
n_b_fg1:   .asciz "bamboo.force.1"
n_b_h15b:  .asciz "bamboo.force.height15"
n_b_fg2:   .asciz "bamboo.force.again1"
n_b_h16b:  .asciz "bamboo.force.height16"
n_b_fg3:   .asciz "bamboo.force.max0"
n_b_rs17:  .asciz "bamboo.reset17.invalid0"
n_b_h16c:  .asciz "bamboo.reset17.unchanged16"
n_b_gn:    .asciz "bamboo.gets.null_m1"
n_b_mn:    .asciz "bamboo.flags.null0"
n_b_tkn:   .asciz "bamboo.tick.null_m1"
n_b_fgn:   .asciz "bamboo.force.null0"
n_b_rsn:   .asciz "bamboo.reset.null0"
n_b_cpn:   .asciz "bamboo.copy.null0"
n_b_cp:    .asciz "bamboo.copy.1"
n_b_eq:    .asciz "bamboo.copy.equals1"
n_b_eq0:   .asciz "bamboo.mutated.equals0"
n_b_cp2:   .asciz "bamboo.copy.restore1"
n_b_sern:  .asciz "bamboo.ser.null0"
n_b_serc:  .asciz "bamboo.ser.cap23_0"
n_b_ser:   .asciz "bamboo.ser.len24"
n_b_serm:  .asciz "bamboo.ser.magic"
n_b_serh:  .asciz "bamboo.ser.height2"
n_b_sera:  .asciz "bamboo.ser.age2"
n_b_serr1: .asciz "bamboo.ser.res12_0"
n_b_serr2: .asciz "bamboo.ser.res16_0"
n_b_serr3: .asciz "bamboo.ser.res20_0"
n_b_serb1: .asciz "bamboo.ser.height17_0"
n_b_serb2: .asciz "bamboo.ser.age3_0"
n_b_den:   .asciz "bamboo.deser.len23_0"
n_b_dem:   .asciz "bamboo.deser.bad_magic0"
n_b_de:    .asciz "bamboo.deser.ok"
n_b_deeq:  .asciz "bamboo.deser.equals1"
n_b_deb1:  .asciz "bamboo.deser.height17_0"
n_b_deb2:  .asciz "bamboo.deser.age3_0"
n_b_clr:   .asciz "bamboo.clear.resets"

# powder_snow_fall
n_s_cre:   .asciz "snow.create.nonnull"
n_s_f0:    .asciz "snow.create.fall0"
n_s_t0:    .asciz "snow.create.ticks0"
n_s_fr0:   .asciz "snow.create.frozen0"
n_s_ad0:   .asciz "snow.add.0_invalid"
n_s_ad257: .asciz "snow.add.257_invalid"
n_s_ad100: .asciz "snow.add.100_returns100"
n_s_f100:  .asciz "snow.add.fall100"
n_s_ad200: .asciz "snow.add.200_capped256"
n_s_f256:  .asciz "snow.add.fall256"
n_s_tk139: .asciz "snow.tick139.ticks139_0"
n_s_t139:  .asciz "snow.tick139.ticks139"
n_s_fr0b:  .asciz "snow.tick139.not_frozen"
n_s_tk140: .asciz "snow.tick140.frozen1"
n_s_t140:  .asciz "snow.tick140.ticks140"
n_s_fr1:   .asciz "snow.tick140.frozen1b"
n_s_tk141: .asciz "snow.tick141.capped_0"
n_s_t140b: .asciz "snow.tick141.ticks140"
n_s_rs:    .asciz "snow.reset.1"
n_s_rs0:   .asciz "snow.reset.zero"
n_s_gn:    .asciz "snow.gets.null_m1"
n_s_frn:   .asciz "snow.frozen.null0"
n_s_adn:   .asciz "snow.add.null_m1"
n_s_tkn:   .asciz "snow.tick.null_m1"
n_s_rsn:   .asciz "snow.reset.null0"
n_s_cpn:   .asciz "snow.copy.null0"
n_s_cp:    .asciz "snow.copy.1"
n_s_eq:    .asciz "snow.copy.equals1"
n_s_eq0:   .asciz "snow.mutated.equals0"
n_s_cp2:   .asciz "snow.copy.restore1"
n_s_sern:  .asciz "snow.ser.null0"
n_s_serc:  .asciz "snow.ser.cap23_0"
n_s_ser:   .asciz "snow.ser.len24"
n_s_serm:  .asciz "snow.ser.magic"
n_s_serf:  .asciz "snow.ser.fall40"
n_s_sert:  .asciz "snow.ser.ticks3"
n_s_serr1: .asciz "snow.ser.res12_0"
n_s_serr2: .asciz "snow.ser.res16_0"
n_s_serr3: .asciz "snow.ser.res20_0"
n_s_serb1: .asciz "snow.ser.fall257_0"
n_s_serb2: .asciz "snow.ser.ticks141_0"
n_s_den:   .asciz "snow.deser.len23_0"
n_s_dem:   .asciz "snow.deser.bad_magic0"
n_s_de:    .asciz "snow.deser.ok"
n_s_deeq:  .asciz "snow.deser.equals1"
n_s_deb1:  .asciz "snow.deser.fall257_0"
n_s_deb2:  .asciz "snow.deser.ticks141_0"
n_s_clr:   .asciz "snow.clear.resets"

# honey_slide
n_h_cre:   .asciz "honey.create.nonnull"
n_h_s0:    .asciz "honey.create.speed0"
n_h_st0:   .asciz "honey.create.stuck0"
n_h_b0:    .asciz "honey.boost.0_invalid"
n_h_b6:    .asciz "honey.boost.6_invalid"
n_h_b3:    .asciz "honey.boost.3_returns3"
n_h_s3:    .asciz "honey.boost.speed3"
n_h_b5a:   .asciz "honey.boost.5_returns8"
n_h_b5b:   .asciz "honey.boost.5_returns13"
n_h_b5c:   .asciz "honey.boost.5_returns18"
n_h_b5d:   .asciz "honey.boost.5_capped20"
n_h_b1:    .asciz "honey.boost.1_capped20"
n_h_s20:   .asciz "honey.boost.speed20"
n_h_tk1:   .asciz "honey.tick.returns19"
n_h_tk2:   .asciz "honey.tick.returns18"
n_h_st:    .asciz "honey.stick.1"
n_h_st1:   .asciz "honey.stick.stuck1"
n_h_sts0:  .asciz "honey.stick.speed0"
n_h_bst:   .asciz "honey.boost.stuck_m1"
n_h_tkst:  .asciz "honey.tick.stuck0"
n_h_st2:   .asciz "honey.stick.again0"
n_h_us:    .asciz "honey.unstick.1"
n_h_us0:   .asciz "honey.unstick.stuck0"
n_h_us2:   .asciz "honey.unstick.again0"
n_h_rs:    .asciz "honey.reset.1"
n_h_rs0:   .asciz "honey.reset.zero"
n_h_gn:    .asciz "honey.get_speed.null_m1"
n_h_sn:    .asciz "honey.is_stuck.null0"
n_h_bn:    .asciz "honey.boost.null_m1"
n_h_tkn:   .asciz "honey.tick.null_m1"
n_h_stn:   .asciz "honey.stick.null0"
n_h_usn:   .asciz "honey.unstick.null0"
n_h_rsn:   .asciz "honey.reset.null0"
n_h_cpn:   .asciz "honey.copy.null0"
n_h_cp:    .asciz "honey.copy.1"
n_h_eq:    .asciz "honey.copy.equals1"
n_h_eq0:   .asciz "honey.mutated.equals0"
n_h_cp2:   .asciz "honey.copy.restore1"
n_h_sern:  .asciz "honey.ser.null0"
n_h_serc:  .asciz "honey.ser.cap23_0"
n_h_ser:   .asciz "honey.ser.len24"
n_h_serm:  .asciz "honey.ser.magic"
n_h_sers:  .asciz "honey.ser.speed10"
n_h_serk:  .asciz "honey.ser.stuck0"
n_h_serr1: .asciz "honey.ser.res12_0"
n_h_serr2: .asciz "honey.ser.res16_0"
n_h_serr3: .asciz "honey.ser.res20_0"
n_h_serb1: .asciz "honey.ser.speed21_0"
n_h_serb2: .asciz "honey.ser.stuck2_0"
n_h_serb3: .asciz "honey.ser.stuck1_speed5_0"
n_h_den:   .asciz "honey.deser.len23_0"
n_h_dem:   .asciz "honey.deser.bad_magic0"
n_h_de:    .asciz "honey.deser.ok"
n_h_deeq:  .asciz "honey.deser.equals1"
n_h_deb1:  .asciz "honey.deser.speed21_0"
n_h_deb2:  .asciz "honey.deser.stuck2_0"
n_h_deb3:  .asciz "honey.deser.stuck1_speed5_0"
n_h_clr:   .asciz "honey.clear.resets"

.section .text

.type t16p_chk, @function
t16p_chk:
    jmp     rt_check_eq

.global selftest16p_main
.type selftest16p_main, @function
selftest16p_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ================================= piston_move =============================
    call    piston_move_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_cre]
    call    t16p_chk
    mov     rdi, rbx
    call    piston_move_is_extended
    PCHK    n_p_e0, 0
    mov     rdi, rbx
    call    piston_move_get_progress
    PCHK    n_p_g0, 0
    mov     rdi, rbx
    call    piston_move_is_moving
    PCHK    n_p_m0, 0
    mov     rdi, rbx
    call    piston_move_retract
    PCHK    n_p_rt0, 0
    mov     rdi, rbx
    call    piston_move_tick
    PCHK    n_p_tk0, 0
    mov     rdi, rbx
    call    piston_move_extend
    PCHK    n_p_ex, 1
    mov     rdi, rbx
    call    piston_move_is_extended
    PCHK    n_p_e1, 1
    mov     rdi, rbx
    call    piston_move_get_progress
    PCHK    n_p_g0b, 0
    mov     rdi, rbx
    call    piston_move_extend
    PCHK    n_p_ex2, 0
    mov     rdi, rbx
    call    piston_move_tick
    PCHK    n_p_tk1, 0
    mov     rdi, rbx
    call    piston_move_get_progress
    PCHK    n_p_g1, 1
    mov     rdi, rbx
    call    piston_move_is_moving
    PCHK    n_p_m1, 1
    mov     rdi, rbx
    call    piston_move_tick
    PCHK    n_p_tk2, 1
    mov     rdi, rbx
    call    piston_move_get_progress
    PCHK    n_p_g2, 2
    mov     rdi, rbx
    call    piston_move_is_moving
    PCHK    n_p_m0b, 0
    mov     rdi, rbx
    call    piston_move_tick
    PCHK    n_p_tk3, 0
    mov     rdi, rbx
    call    piston_move_retract
    PCHK    n_p_rt, 1
    mov     rdi, rbx
    call    piston_move_is_extended
    PCHK    n_p_e0b, 0
    mov     rdi, rbx
    call    piston_move_get_progress
    PCHK    n_p_g0c, 0
    mov     rdi, rbx
    call    piston_move_extend
    PCHK    n_p_ex3, 1
    mov     rdi, rbx
    call    piston_move_reset
    PCHK    n_p_rs, 1
    mov     rdi, rbx
    call    piston_move_is_extended
    PCHK    n_p_rs0, 0
    mov     rdi, rbx
    call    piston_move_get_progress
    PCHK    n_p_rs0, 0
    xor     edi, edi
    call    piston_move_get_progress
    PCHK    n_p_gn, -1
    xor     edi, edi
    call    piston_move_is_extended
    PCHK    n_p_en, 0
    xor     edi, edi
    call    piston_move_is_moving
    PCHK    n_p_en, 0
    xor     edi, edi
    call    piston_move_extend
    PCHK    n_p_exn, 0
    xor     edi, edi
    call    piston_move_tick
    PCHK    n_p_tkn, -1
    xor     edi, edi
    call    piston_move_retract
    PCHK    n_p_rtn, 0
    xor     edi, edi
    call    piston_move_reset
    PCHK    n_p_rsn, 0
    mov     rdi, rbx
    call    piston_move_extend
    mov     rdi, rbx
    call    piston_move_tick
    call    piston_move_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    piston_move_copy
    PCHK    n_p_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    piston_move_copy
    PCHK    n_p_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    piston_move_equals
    PCHK    n_p_eq, 1
    mov     rdi, r12
    call    piston_move_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    piston_move_equals
    PCHK    n_p_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    piston_move_copy
    PCHK    n_p_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16p_buf]
    mov     edx, 24
    call    piston_move_serialize
    PCHK    n_p_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16p_buf]
    mov     edx, 23
    call    piston_move_serialize
    PCHK    n_p_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16p_buf]
    mov     edx, 24
    call    piston_move_serialize
    PCHK    n_p_ser, 24
    mov     eax, dword ptr [rip + s16p_buf]
    PCHK    n_p_serm, 0x31545350
    mov     eax, dword ptr [rip + s16p_buf + 4]
    PCHK    n_p_sere, 1
    mov     eax, dword ptr [rip + s16p_buf + 8]
    PCHK    n_p_serg, 1
    mov     eax, dword ptr [rip + s16p_buf + 12]
    PCHK    n_p_serr1, 0
    mov     eax, dword ptr [rip + s16p_buf + 16]
    PCHK    n_p_serr2, 0
    mov     eax, dword ptr [rip + s16p_buf + 20]
    PCHK    n_p_serr3, 0
    call    piston_move_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    piston_move_copy
    mov     dword ptr [r13 + 0], 2
    mov     rdi, r13
    lea     rsi, [rip + s16p_buf2]
    mov     edx, 24
    call    piston_move_serialize
    PCHK    n_p_serb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    piston_move_copy
    mov     dword ptr [r13 + 0], 0
    mov     rdi, r13
    lea     rsi, [rip + s16p_buf2]
    mov     edx, 24
    call    piston_move_serialize
    PCHK    n_p_serb2, 0
    lea     rdi, [rip + s16p_buf]
    mov     esi, 23
    call    piston_move_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_den]
    call    t16p_chk
    lea     rdi, [rip + s16p_buf2]
    lea     rsi, [rip + s16p_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16p_buf2], 0x31545351
    lea     rdi, [rip + s16p_buf2]
    mov     esi, 24
    call    piston_move_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_dem]
    call    t16p_chk
    lea     rdi, [rip + s16p_buf]
    mov     esi, 24
    call    piston_move_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_de]
    call    t16p_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    piston_move_equals
    PCHK    n_p_deeq, 1
    lea     rdi, [rip + s16p_buf2]
    lea     rsi, [rip + s16p_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16p_buf2 + 4], 2
    lea     rdi, [rip + s16p_buf2]
    mov     esi, 24
    call    piston_move_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_deb1]
    call    t16p_chk
    lea     rdi, [rip + s16p_buf2]
    lea     rsi, [rip + s16p_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16p_buf2 + 4], 0
    lea     rdi, [rip + s16p_buf2]
    mov     esi, 24
    call    piston_move_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_deb2]
    call    t16p_chk
    mov     rdi, rbx
    call    piston_move_clear
    mov     rdi, rbx
    call    piston_move_is_extended
    PCHK    n_p_clr, 0
    mov     rdi, rbx
    call    piston_move_get_progress
    PCHK    n_p_clr, 0

# ================================= bamboo_grow =============================
    mov     edi, 17
    call    bamboo_grow_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_b_cr17]
    call    t16p_chk
    mov     edi, 15
    call    bamboo_grow_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_b_cre]
    call    t16p_chk
    mov     rdi, rbx
    call    bamboo_grow_get_height
    PCHK    n_b_h15, 15
    mov     rdi, rbx
    call    bamboo_grow_get_age
    PCHK    n_b_a0, 0
    mov     rdi, rbx
    call    bamboo_grow_is_max
    PCHK    n_b_m0, 0
    mov     rdi, rbx
    call    bamboo_grow_tick
    PCHK    n_b_tk1, 0
    mov     rdi, rbx
    call    bamboo_grow_get_age
    PCHK    n_b_a1, 1
    mov     rdi, rbx
    call    bamboo_grow_tick
    PCHK    n_b_tk2, 0
    mov     rdi, rbx
    call    bamboo_grow_get_age
    PCHK    n_b_a2, 2
    mov     rdi, rbx
    call    bamboo_grow_tick
    PCHK    n_b_tk3, 1
    mov     rdi, rbx
    call    bamboo_grow_get_height
    PCHK    n_b_h16, 16
    mov     rdi, rbx
    call    bamboo_grow_get_age
    PCHK    n_b_a0b, 0
    mov     rdi, rbx
    call    bamboo_grow_is_max
    PCHK    n_b_m1, 1
    mov     rdi, rbx
    call    bamboo_grow_tick
    PCHK    n_b_tk4, 0
    mov     rdi, rbx
    call    bamboo_grow_force_grow
    PCHK    n_b_fg0, 0
    mov     rdi, rbx
    mov     esi, 14
    call    bamboo_grow_reset
    PCHK    n_b_rs, 1
    mov     rdi, rbx
    call    bamboo_grow_get_height
    PCHK    n_b_h14, 14
    mov     rdi, rbx
    call    bamboo_grow_force_grow
    PCHK    n_b_fg1, 1
    mov     rdi, rbx
    call    bamboo_grow_get_height
    PCHK    n_b_h15b, 15
    mov     rdi, rbx
    call    bamboo_grow_force_grow
    PCHK    n_b_fg2, 1
    mov     rdi, rbx
    call    bamboo_grow_get_height
    PCHK    n_b_h16b, 16
    mov     rdi, rbx
    call    bamboo_grow_force_grow
    PCHK    n_b_fg3, 0
    mov     rdi, rbx
    mov     esi, 17
    call    bamboo_grow_reset
    PCHK    n_b_rs17, 0
    mov     rdi, rbx
    call    bamboo_grow_get_height
    PCHK    n_b_h16c, 16
    xor     edi, edi
    call    bamboo_grow_get_height
    PCHK    n_b_gn, -1
    xor     edi, edi
    call    bamboo_grow_get_age
    PCHK    n_b_gn, -1
    xor     edi, edi
    call    bamboo_grow_is_max
    PCHK    n_b_mn, 0
    xor     edi, edi
    call    bamboo_grow_tick
    PCHK    n_b_tkn, -1
    xor     edi, edi
    call    bamboo_grow_force_grow
    PCHK    n_b_fgn, 0
    xor     edi, edi
    xor     esi, esi
    call    bamboo_grow_reset
    PCHK    n_b_rsn, 0
    mov     edi, 2
    call    bamboo_grow_create
    mov     rbx, rax
    mov     rdi, rbx
    call    bamboo_grow_tick
    mov     rdi, rbx
    call    bamboo_grow_tick
    mov     edi, 0
    call    bamboo_grow_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    bamboo_grow_copy
    PCHK    n_b_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    bamboo_grow_copy
    PCHK    n_b_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    bamboo_grow_equals
    PCHK    n_b_eq, 1
    mov     rdi, r12
    call    bamboo_grow_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    bamboo_grow_equals
    PCHK    n_b_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    bamboo_grow_copy
    PCHK    n_b_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16p_buf]
    mov     edx, 24
    call    bamboo_grow_serialize
    PCHK    n_b_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16p_buf]
    mov     edx, 23
    call    bamboo_grow_serialize
    PCHK    n_b_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16p_buf]
    mov     edx, 24
    call    bamboo_grow_serialize
    PCHK    n_b_ser, 24
    mov     eax, dword ptr [rip + s16p_buf]
    PCHK    n_b_serm, 0x31424D42
    mov     eax, dword ptr [rip + s16p_buf + 4]
    PCHK    n_b_serh, 2
    mov     eax, dword ptr [rip + s16p_buf + 8]
    PCHK    n_b_sera, 2
    mov     eax, dword ptr [rip + s16p_buf + 12]
    PCHK    n_b_serr1, 0
    mov     eax, dword ptr [rip + s16p_buf + 16]
    PCHK    n_b_serr2, 0
    mov     eax, dword ptr [rip + s16p_buf + 20]
    PCHK    n_b_serr3, 0
    mov     edi, 0
    call    bamboo_grow_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    bamboo_grow_copy
    mov     dword ptr [r13 + 0], 17
    mov     rdi, r13
    lea     rsi, [rip + s16p_buf2]
    mov     edx, 24
    call    bamboo_grow_serialize
    PCHK    n_b_serb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    bamboo_grow_copy
    mov     dword ptr [r13 + 4], 3
    mov     rdi, r13
    lea     rsi, [rip + s16p_buf2]
    mov     edx, 24
    call    bamboo_grow_serialize
    PCHK    n_b_serb2, 0
    lea     rdi, [rip + s16p_buf]
    mov     esi, 23
    call    bamboo_grow_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_b_den]
    call    t16p_chk
    lea     rdi, [rip + s16p_buf2]
    lea     rsi, [rip + s16p_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16p_buf2], 0x31424D43
    lea     rdi, [rip + s16p_buf2]
    mov     esi, 24
    call    bamboo_grow_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_b_dem]
    call    t16p_chk
    lea     rdi, [rip + s16p_buf]
    mov     esi, 24
    call    bamboo_grow_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_b_de]
    call    t16p_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    bamboo_grow_equals
    PCHK    n_b_deeq, 1
    lea     rdi, [rip + s16p_buf2]
    lea     rsi, [rip + s16p_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16p_buf2 + 4], 17
    lea     rdi, [rip + s16p_buf2]
    mov     esi, 24
    call    bamboo_grow_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_b_deb1]
    call    t16p_chk
    lea     rdi, [rip + s16p_buf2]
    lea     rsi, [rip + s16p_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16p_buf2 + 8], 3
    lea     rdi, [rip + s16p_buf2]
    mov     esi, 24
    call    bamboo_grow_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_b_deb2]
    call    t16p_chk
    mov     rdi, rbx
    call    bamboo_grow_clear
    mov     rdi, rbx
    call    bamboo_grow_get_height
    PCHK    n_b_clr, 0
    mov     rdi, rbx
    call    bamboo_grow_get_age
    PCHK    n_b_clr, 0

# ============================== powder_snow_fall ===========================
    call    powder_snow_fall_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_s_cre]
    call    t16p_chk
    mov     rdi, rbx
    call    powder_snow_fall_get_fall_distance
    PCHK    n_s_f0, 0
    mov     rdi, rbx
    call    powder_snow_fall_get_frozen_ticks
    PCHK    n_s_t0, 0
    mov     rdi, rbx
    call    powder_snow_fall_is_frozen
    PCHK    n_s_fr0, 0
    mov     rdi, rbx
    xor     esi, esi
    call    powder_snow_fall_add
    PCHK    n_s_ad0, -1
    mov     rdi, rbx
    mov     esi, 257
    call    powder_snow_fall_add
    PCHK    n_s_ad257, -1
    mov     rdi, rbx
    mov     esi, 100
    call    powder_snow_fall_add
    PCHK    n_s_ad100, 100
    mov     rdi, rbx
    call    powder_snow_fall_get_fall_distance
    PCHK    n_s_f100, 100
    mov     rdi, rbx
    mov     esi, 200
    call    powder_snow_fall_add
    PCHK    n_s_ad200, 256
    mov     rdi, rbx
    call    powder_snow_fall_get_fall_distance
    PCHK    n_s_f256, 256
    mov     r14d, 139
.Ls_loop:
    mov     rdi, rbx
    call    powder_snow_fall_tick
    dec     r14d
    jnz     .Ls_loop
    PCHK    n_s_tk139, 0
    mov     rdi, rbx
    call    powder_snow_fall_get_frozen_ticks
    PCHK    n_s_t139, 139
    mov     rdi, rbx
    call    powder_snow_fall_is_frozen
    PCHK    n_s_fr0b, 0
    mov     rdi, rbx
    call    powder_snow_fall_tick
    PCHK    n_s_tk140, 1
    mov     rdi, rbx
    call    powder_snow_fall_get_frozen_ticks
    PCHK    n_s_t140, 140
    mov     rdi, rbx
    call    powder_snow_fall_is_frozen
    PCHK    n_s_fr1, 1
    mov     rdi, rbx
    call    powder_snow_fall_tick
    PCHK    n_s_tk141, 0
    mov     rdi, rbx
    call    powder_snow_fall_get_frozen_ticks
    PCHK    n_s_t140b, 140
    mov     rdi, rbx
    call    powder_snow_fall_reset
    PCHK    n_s_rs, 1
    mov     rdi, rbx
    call    powder_snow_fall_get_fall_distance
    PCHK    n_s_rs0, 0
    mov     rdi, rbx
    call    powder_snow_fall_get_frozen_ticks
    PCHK    n_s_rs0, 0
    xor     edi, edi
    call    powder_snow_fall_get_fall_distance
    PCHK    n_s_gn, -1
    xor     edi, edi
    call    powder_snow_fall_get_frozen_ticks
    PCHK    n_s_gn, -1
    xor     edi, edi
    call    powder_snow_fall_is_frozen
    PCHK    n_s_frn, 0
    xor     edi, edi
    mov     esi, 1
    call    powder_snow_fall_add
    PCHK    n_s_adn, -1
    xor     edi, edi
    call    powder_snow_fall_tick
    PCHK    n_s_tkn, -1
    xor     edi, edi
    call    powder_snow_fall_reset
    PCHK    n_s_rsn, 0
    mov     rdi, rbx
    mov     esi, 40
    call    powder_snow_fall_add
    mov     r14d, 3
.Ls_t3:
    mov     rdi, rbx
    call    powder_snow_fall_tick
    dec     r14d
    jnz     .Ls_t3
    call    powder_snow_fall_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    powder_snow_fall_copy
    PCHK    n_s_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    powder_snow_fall_copy
    PCHK    n_s_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    powder_snow_fall_equals
    PCHK    n_s_eq, 1
    mov     rdi, r12
    call    powder_snow_fall_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    powder_snow_fall_equals
    PCHK    n_s_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    powder_snow_fall_copy
    PCHK    n_s_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16p_buf]
    mov     edx, 24
    call    powder_snow_fall_serialize
    PCHK    n_s_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16p_buf]
    mov     edx, 23
    call    powder_snow_fall_serialize
    PCHK    n_s_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16p_buf]
    mov     edx, 24
    call    powder_snow_fall_serialize
    PCHK    n_s_ser, 24
    mov     eax, dword ptr [rip + s16p_buf]
    PCHK    n_s_serm, 0x31535750
    mov     eax, dword ptr [rip + s16p_buf + 4]
    PCHK    n_s_serf, 40
    mov     eax, dword ptr [rip + s16p_buf + 8]
    PCHK    n_s_sert, 3
    mov     eax, dword ptr [rip + s16p_buf + 12]
    PCHK    n_s_serr1, 0
    mov     eax, dword ptr [rip + s16p_buf + 16]
    PCHK    n_s_serr2, 0
    mov     eax, dword ptr [rip + s16p_buf + 20]
    PCHK    n_s_serr3, 0
    call    powder_snow_fall_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    powder_snow_fall_copy
    mov     dword ptr [r13 + 0], 257
    mov     rdi, r13
    lea     rsi, [rip + s16p_buf2]
    mov     edx, 24
    call    powder_snow_fall_serialize
    PCHK    n_s_serb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    powder_snow_fall_copy
    mov     dword ptr [r13 + 4], 141
    mov     rdi, r13
    lea     rsi, [rip + s16p_buf2]
    mov     edx, 24
    call    powder_snow_fall_serialize
    PCHK    n_s_serb2, 0
    lea     rdi, [rip + s16p_buf]
    mov     esi, 23
    call    powder_snow_fall_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_s_den]
    call    t16p_chk
    lea     rdi, [rip + s16p_buf2]
    lea     rsi, [rip + s16p_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16p_buf2], 0x31535751
    lea     rdi, [rip + s16p_buf2]
    mov     esi, 24
    call    powder_snow_fall_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_s_dem]
    call    t16p_chk
    lea     rdi, [rip + s16p_buf]
    mov     esi, 24
    call    powder_snow_fall_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_s_de]
    call    t16p_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    powder_snow_fall_equals
    PCHK    n_s_deeq, 1
    lea     rdi, [rip + s16p_buf2]
    lea     rsi, [rip + s16p_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16p_buf2 + 4], 257
    lea     rdi, [rip + s16p_buf2]
    mov     esi, 24
    call    powder_snow_fall_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_s_deb1]
    call    t16p_chk
    lea     rdi, [rip + s16p_buf2]
    lea     rsi, [rip + s16p_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16p_buf2 + 8], 141
    lea     rdi, [rip + s16p_buf2]
    mov     esi, 24
    call    powder_snow_fall_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_s_deb2]
    call    t16p_chk
    mov     rdi, rbx
    call    powder_snow_fall_clear
    mov     rdi, rbx
    call    powder_snow_fall_get_fall_distance
    PCHK    n_s_clr, 0
    mov     rdi, rbx
    call    powder_snow_fall_get_frozen_ticks
    PCHK    n_s_clr, 0

# ================================= honey_slide =============================
    call    honey_slide_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_h_cre]
    call    t16p_chk
    mov     rdi, rbx
    call    honey_slide_get_speed
    PCHK    n_h_s0, 0
    mov     rdi, rbx
    call    honey_slide_is_stuck
    PCHK    n_h_st0, 0
    mov     rdi, rbx
    xor     esi, esi
    call    honey_slide_boost
    PCHK    n_h_b0, -1
    mov     rdi, rbx
    mov     esi, 6
    call    honey_slide_boost
    PCHK    n_h_b6, -1
    mov     rdi, rbx
    mov     esi, 3
    call    honey_slide_boost
    PCHK    n_h_b3, 3
    mov     rdi, rbx
    call    honey_slide_get_speed
    PCHK    n_h_s3, 3
    mov     rdi, rbx
    mov     esi, 5
    call    honey_slide_boost
    PCHK    n_h_b5a, 8
    mov     rdi, rbx
    mov     esi, 5
    call    honey_slide_boost
    PCHK    n_h_b5b, 13
    mov     rdi, rbx
    mov     esi, 5
    call    honey_slide_boost
    PCHK    n_h_b5c, 18
    mov     rdi, rbx
    mov     esi, 5
    call    honey_slide_boost
    PCHK    n_h_b5d, 20
    mov     rdi, rbx
    mov     esi, 1
    call    honey_slide_boost
    PCHK    n_h_b1, 20
    mov     rdi, rbx
    call    honey_slide_get_speed
    PCHK    n_h_s20, 20
    mov     rdi, rbx
    call    honey_slide_tick
    PCHK    n_h_tk1, 19
    mov     rdi, rbx
    call    honey_slide_tick
    PCHK    n_h_tk2, 18
    mov     rdi, rbx
    call    honey_slide_stick
    PCHK    n_h_st, 1
    mov     rdi, rbx
    call    honey_slide_is_stuck
    PCHK    n_h_st1, 1
    mov     rdi, rbx
    call    honey_slide_get_speed
    PCHK    n_h_sts0, 0
    mov     rdi, rbx
    mov     esi, 3
    call    honey_slide_boost
    PCHK    n_h_bst, -1
    mov     rdi, rbx
    call    honey_slide_tick
    PCHK    n_h_tkst, 0
    mov     rdi, rbx
    call    honey_slide_stick
    PCHK    n_h_st2, 0
    mov     rdi, rbx
    call    honey_slide_unstick
    PCHK    n_h_us, 1
    mov     rdi, rbx
    call    honey_slide_is_stuck
    PCHK    n_h_us0, 0
    mov     rdi, rbx
    call    honey_slide_unstick
    PCHK    n_h_us2, 0
    mov     rdi, rbx
    call    honey_slide_reset
    PCHK    n_h_rs, 1
    mov     rdi, rbx
    call    honey_slide_get_speed
    PCHK    n_h_rs0, 0
    mov     rdi, rbx
    call    honey_slide_is_stuck
    PCHK    n_h_rs0, 0
    xor     edi, edi
    call    honey_slide_get_speed
    PCHK    n_h_gn, -1
    xor     edi, edi
    call    honey_slide_is_stuck
    PCHK    n_h_sn, 0
    xor     edi, edi
    mov     esi, 1
    call    honey_slide_boost
    PCHK    n_h_bn, -1
    xor     edi, edi
    call    honey_slide_tick
    PCHK    n_h_tkn, -1
    xor     edi, edi
    call    honey_slide_stick
    PCHK    n_h_stn, 0
    xor     edi, edi
    call    honey_slide_unstick
    PCHK    n_h_usn, 0
    xor     edi, edi
    call    honey_slide_reset
    PCHK    n_h_rsn, 0
    mov     rdi, rbx
    mov     esi, 5
    call    honey_slide_boost
    mov     rdi, rbx
    mov     esi, 5
    call    honey_slide_boost
    call    honey_slide_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    honey_slide_copy
    PCHK    n_h_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    honey_slide_copy
    PCHK    n_h_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    honey_slide_equals
    PCHK    n_h_eq, 1
    mov     rdi, r12
    call    honey_slide_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    honey_slide_equals
    PCHK    n_h_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    honey_slide_copy
    PCHK    n_h_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16p_buf]
    mov     edx, 24
    call    honey_slide_serialize
    PCHK    n_h_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16p_buf]
    mov     edx, 23
    call    honey_slide_serialize
    PCHK    n_h_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16p_buf]
    mov     edx, 24
    call    honey_slide_serialize
    PCHK    n_h_ser, 24
    mov     eax, dword ptr [rip + s16p_buf]
    PCHK    n_h_serm, 0x31594E48
    mov     eax, dword ptr [rip + s16p_buf + 4]
    PCHK    n_h_sers, 10
    mov     eax, dword ptr [rip + s16p_buf + 8]
    PCHK    n_h_serk, 0
    mov     eax, dword ptr [rip + s16p_buf + 12]
    PCHK    n_h_serr1, 0
    mov     eax, dword ptr [rip + s16p_buf + 16]
    PCHK    n_h_serr2, 0
    mov     eax, dword ptr [rip + s16p_buf + 20]
    PCHK    n_h_serr3, 0
    call    honey_slide_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    honey_slide_copy
    mov     dword ptr [r13 + 0], 21
    mov     rdi, r13
    lea     rsi, [rip + s16p_buf2]
    mov     edx, 24
    call    honey_slide_serialize
    PCHK    n_h_serb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    honey_slide_copy
    mov     dword ptr [r13 + 4], 2
    mov     rdi, r13
    lea     rsi, [rip + s16p_buf2]
    mov     edx, 24
    call    honey_slide_serialize
    PCHK    n_h_serb2, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    honey_slide_copy
    mov     dword ptr [r13 + 4], 1
    mov     dword ptr [r13 + 0], 5
    mov     rdi, r13
    lea     rsi, [rip + s16p_buf2]
    mov     edx, 24
    call    honey_slide_serialize
    PCHK    n_h_serb3, 0
    lea     rdi, [rip + s16p_buf]
    mov     esi, 23
    call    honey_slide_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_h_den]
    call    t16p_chk
    lea     rdi, [rip + s16p_buf2]
    lea     rsi, [rip + s16p_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16p_buf2], 0x31594E49
    lea     rdi, [rip + s16p_buf2]
    mov     esi, 24
    call    honey_slide_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_h_dem]
    call    t16p_chk
    lea     rdi, [rip + s16p_buf]
    mov     esi, 24
    call    honey_slide_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_h_de]
    call    t16p_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    honey_slide_equals
    PCHK    n_h_deeq, 1
    lea     rdi, [rip + s16p_buf2]
    lea     rsi, [rip + s16p_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16p_buf2 + 4], 21
    lea     rdi, [rip + s16p_buf2]
    mov     esi, 24
    call    honey_slide_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_h_deb1]
    call    t16p_chk
    lea     rdi, [rip + s16p_buf2]
    lea     rsi, [rip + s16p_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16p_buf2 + 8], 2
    lea     rdi, [rip + s16p_buf2]
    mov     esi, 24
    call    honey_slide_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_h_deb2]
    call    t16p_chk
    lea     rdi, [rip + s16p_buf2]
    lea     rsi, [rip + s16p_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16p_buf2 + 8], 1
    mov     dword ptr [rip + s16p_buf2 + 4], 5
    lea     rdi, [rip + s16p_buf2]
    mov     esi, 24
    call    honey_slide_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_h_deb3]
    call    t16p_chk
    mov     rdi, rbx
    call    honey_slide_clear
    mov     rdi, rbx
    call    honey_slide_get_speed
    PCHK    n_h_clr, 0
    mov     rdi, rbx
    call    honey_slide_is_stuck
    PCHK    n_h_clr, 0

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
