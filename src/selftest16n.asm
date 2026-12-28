.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 16 batch N selftests: tnt_primed, frosted_ice, crop_stage, anvil_damage
# ---------------------------------------------------------------------------

.macro NCHK lbl, val
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16n_chk
.endm

.section .bss
.align 16
s16n_buf:  .skip 64
s16n_buf2: .skip 64

.section .rodata
# tnt_primed
n_t_cre:   .asciz "tnt.create.nonnull"
n_t_f0:    .asciz "tnt.create.fuse0"
n_t_i0:    .asciz "tnt.create.ignited0"
n_t_e0:    .asciz "tnt.create.exploded0"
n_t_p0:    .asciz "tnt.prime.0_invalid"
n_t_p81:   .asciz "tnt.prime.81_invalid"
n_t_df0:   .asciz "tnt.defuse.idle0"
n_t_tk0:   .asciz "tnt.tick.idle0"
n_t_p40:   .asciz "tnt.prime.40_1"
n_t_f40:   .asciz "tnt.prime.fuse40"
n_t_i1:    .asciz "tnt.prime.ignited1"
n_t_p2:    .asciz "tnt.prime.again0"
n_t_tk39:  .asciz "tnt.tick39.fuse1_0"
n_t_f1:    .asciz "tnt.tick39.fuse1"
n_t_tk40:  .asciz "tnt.tick40.explode1"
n_t_f0b:   .asciz "tnt.explode.fuse0"
n_t_i0b:   .asciz "tnt.explode.ignited0"
n_t_e1:    .asciz "tnt.explode.exploded1"
n_t_tk41:  .asciz "tnt.tick.exploded0"
n_t_df1:   .asciz "tnt.defuse.exploded0"
n_t_p3:    .asciz "tnt.prime.exploded0"
n_t_rs:    .asciz "tnt.reset.1"
n_t_rs0:   .asciz "tnt.reset.zero"
n_t_gn:    .asciz "tnt.gets.null_m1"
n_t_bn:    .asciz "tnt.flags.null0"
n_t_pn:    .asciz "tnt.prime.null0"
n_t_tkn:   .asciz "tnt.tick.null_m1"
n_t_dfn:   .asciz "tnt.defuse.null0"
n_t_rsn:   .asciz "tnt.reset.null0"
n_t_cpn:   .asciz "tnt.copy.null0"
n_t_cp:    .asciz "tnt.copy.1"
n_t_eq:    .asciz "tnt.copy.equals1"
n_t_eq0:   .asciz "tnt.mutated.equals0"
n_t_cp2:   .asciz "tnt.copy.restore1"
n_t_sern:  .asciz "tnt.ser.null0"
n_t_serc:  .asciz "tnt.ser.cap23_0"
n_t_ser:   .asciz "tnt.ser.len24"
n_t_serm:  .asciz "tnt.ser.magic"
n_t_serf:  .asciz "tnt.ser.fuse10"
n_t_seri:  .asciz "tnt.ser.ignited1"
n_t_sere:  .asciz "tnt.ser.exploded0"
n_t_serr:  .asciz "tnt.ser.reserved0"
n_t_serb1: .asciz "tnt.ser.fuse81_0"
n_t_serb2: .asciz "tnt.ser.ignited_fuse0_0"
n_t_serb3: .asciz "tnt.ser.exploded_fuse5_0"
n_t_serb4: .asciz "tnt.ser.idle_fuse5_0"
n_t_den:   .asciz "tnt.deser.len23_0"
n_t_dem:   .asciz "tnt.deser.bad_magic0"
n_t_de:    .asciz "tnt.deser.ok"
n_t_deeq:  .asciz "tnt.deser.equals1"
n_t_deb1:  .asciz "tnt.deser.fuse81_0"
n_t_deb2:  .asciz "tnt.deser.ignited_fuse0_0"
n_t_deb3:  .asciz "tnt.deser.exploded_fuse5_0"
n_t_deb4:  .asciz "tnt.deser.idle_fuse5_0"
n_t_clr:   .asciz "tnt.clear.resets"

# frosted_ice
n_f_cre:   .asciz "ice.create.nonnull"
n_f_a0:    .asciz "ice.create.age0"
n_f_m0:    .asciz "ice.create.melted0"
n_f_tk1:   .asciz "ice.tick1.age1_0"
n_f_a1:    .asciz "ice.tick1.age1"
n_f_tk2:   .asciz "ice.tick2.age2_0"
n_f_a2:    .asciz "ice.tick2.age2"
n_f_tk3:   .asciz "ice.tick3.melt1"
n_f_a3:    .asciz "ice.melt.age3"
n_f_m1:    .asciz "ice.melt.melted1"
n_f_tk4:   .asciz "ice.tick.melted0"
n_f_rs:    .asciz "ice.reset.1"
n_f_rs0:   .asciz "ice.reset.zero"
n_f_gn:    .asciz "ice.get_age.null_m1"
n_f_mn:    .asciz "ice.melted.null0"
n_f_tkn:   .asciz "ice.tick.null_m1"
n_f_rsn:   .asciz "ice.reset.null0"
n_f_cpn:   .asciz "ice.copy.null0"
n_f_cp:    .asciz "ice.copy.1"
n_f_eq:    .asciz "ice.copy.equals1"
n_f_eq0:   .asciz "ice.mutated.equals0"
n_f_cp2:   .asciz "ice.copy.restore1"
n_f_sern:  .asciz "ice.ser.null0"
n_f_serc:  .asciz "ice.ser.cap23_0"
n_f_ser:   .asciz "ice.ser.len24"
n_f_serm:  .asciz "ice.ser.magic"
n_f_sera:  .asciz "ice.ser.age2"
n_f_serm0: .asciz "ice.ser.melted0"
n_f_serr1: .asciz "ice.ser.res12_0"
n_f_serr2: .asciz "ice.ser.res16_0"
n_f_serr3: .asciz "ice.ser.res20_0"
n_f_serb1: .asciz "ice.ser.age4_0"
n_f_serb2: .asciz "ice.ser.melted_age2_0"
n_f_serb3: .asciz "ice.ser.unmelted_age3_0"
n_f_den:   .asciz "ice.deser.len23_0"
n_f_dem:   .asciz "ice.deser.bad_magic0"
n_f_de:    .asciz "ice.deser.ok"
n_f_deeq:  .asciz "ice.deser.equals1"
n_f_deb1:  .asciz "ice.deser.age4_0"
n_f_deb2:  .asciz "ice.deser.melted_age2_0"
n_f_deb3:  .asciz "ice.deser.unmelted_age3_0"
n_f_clr:   .asciz "ice.clear.resets"

# crop_stage
n_r_cre:   .asciz "crop.create.nonnull"
n_r_a0:    .asciz "crop.create.age0"
n_r_m0:    .asciz "crop.create.mature0"
n_r_h0:    .asciz "crop.create.harvested0"
n_r_g1:    .asciz "crop.grow.1"
n_r_a1:    .asciz "crop.grow.age1"
n_r_bm1:   .asciz "crop.bonemeal.age3"
n_r_bm2:   .asciz "crop.bonemeal.age5"
n_r_bm3:   .asciz "crop.bonemeal.age7"
n_r_m1:    .asciz "crop.mature1"
n_r_g0:    .asciz "crop.grow.mature0"
n_r_bm4:   .asciz "crop.bonemeal.mature_stays7"
n_r_hr:    .asciz "crop.harvest.1"
n_r_a0b:   .asciz "crop.harvest.age0"
n_r_h1:    .asciz "crop.harvest.harvested1"
n_r_hr2:   .asciz "crop.harvest.again0"
n_r_rs:    .asciz "crop.reset.1"
n_r_rs0:   .asciz "crop.reset.zero"
n_r_gn:    .asciz "crop.get_age.null_m1"
n_r_hn:    .asciz "crop.flags.null0"
n_r_grn:   .asciz "crop.grow.null0"
n_r_bmn:   .asciz "crop.bonemeal.null_m1"
n_r_hrn:   .asciz "crop.harvest.null0"
n_r_rsn:   .asciz "crop.reset.null0"
n_r_cpn:   .asciz "crop.copy.null0"
n_r_cp:    .asciz "crop.copy.1"
n_r_eq:    .asciz "crop.copy.equals1"
n_r_eq0:   .asciz "crop.mutated.equals0"
n_r_cp2:   .asciz "crop.copy.restore1"
n_r_sern:  .asciz "crop.ser.null0"
n_r_serc:  .asciz "crop.ser.cap23_0"
n_r_ser:   .asciz "crop.ser.len24"
n_r_serm:  .asciz "crop.ser.magic"
n_r_sera:  .asciz "crop.ser.age2"
n_r_serh:  .asciz "crop.ser.harvested0"
n_r_serr1: .asciz "crop.ser.res12_0"
n_r_serr2: .asciz "crop.ser.res16_0"
n_r_serr3: .asciz "crop.ser.res20_0"
n_r_serb1: .asciz "crop.ser.age8_0"
n_r_serb2: .asciz "crop.ser.harvested2_0"
n_r_den:   .asciz "crop.deser.len23_0"
n_r_dem:   .asciz "crop.deser.bad_magic0"
n_r_de:    .asciz "crop.deser.ok"
n_r_deeq:  .asciz "crop.deser.equals1"
n_r_deb1:  .asciz "crop.deser.age8_0"
n_r_deb2:  .asciz "crop.deser.harvested2_0"
n_r_clr:   .asciz "crop.clear.resets"

# anvil_damage
n_v_cre:   .asciz "anvil.create.nonnull"
n_v_s0:    .asciz "anvil.create.stage0"
n_v_u0:    .asciz "anvil.create.used0"
n_v_b0:    .asciz "anvil.create.broken0"
n_v_rp0:   .asciz "anvil.repair.idle0"
n_v_u1:    .asciz "anvil.use.1"
n_v_s1:    .asciz "anvil.use.stage1"
n_v_c1:    .asciz "anvil.use.used1"
n_v_u2:    .asciz "anvil.use.second_1"
n_v_s2:    .asciz "anvil.use.stage2"
n_v_c2:    .asciz "anvil.use.used2"
n_v_b1:    .asciz "anvil.use.broken1"
n_v_u3:    .asciz "anvil.use.broken_0"
n_v_s2b:   .asciz "anvil.use.broken_stage2"
n_v_c3:    .asciz "anvil.use.broken_used3"
n_v_rp1:   .asciz "anvil.repair.to1"
n_v_s1b:   .asciz "anvil.repair.stage1"
n_v_rp2:   .asciz "anvil.repair.to0"
n_v_s0b:   .asciz "anvil.repair.stage0"
n_v_rp3:   .asciz "anvil.repair.again0"
n_v_rs:    .asciz "anvil.reset.1"
n_v_rs0:   .asciz "anvil.reset.stage0"
n_v_rsu:   .asciz "anvil.reset.used0"
n_v_gn:    .asciz "anvil.gets.null_m1"
n_v_bn:    .asciz "anvil.flags.null0"
n_v_usn:   .asciz "anvil.use.null0"
n_v_rpn:   .asciz "anvil.repair.null0"
n_v_rsn:   .asciz "anvil.reset.null0"
n_v_cpn:   .asciz "anvil.copy.null0"
n_v_cp:    .asciz "anvil.copy.1"
n_v_eq:    .asciz "anvil.copy.equals1"
n_v_eq0:   .asciz "anvil.mutated.equals0"
n_v_cp2:   .asciz "anvil.copy.restore1"
n_v_sern:  .asciz "anvil.ser.null0"
n_v_serc:  .asciz "anvil.ser.cap23_0"
n_v_ser:   .asciz "anvil.ser.len24"
n_v_serm:  .asciz "anvil.ser.magic"
n_v_sers:  .asciz "anvil.ser.stage2"
n_v_seru:  .asciz "anvil.ser.used2"
n_v_serr1: .asciz "anvil.ser.res12_0"
n_v_serr2: .asciz "anvil.ser.res16_0"
n_v_serr3: .asciz "anvil.ser.res20_0"
n_v_serb1: .asciz "anvil.ser.stage3_0"
n_v_serb2: .asciz "anvil.ser.used1000001_0"
n_v_den:   .asciz "anvil.deser.len23_0"
n_v_dem:   .asciz "anvil.deser.bad_magic0"
n_v_de:    .asciz "anvil.deser.ok"
n_v_deeq:  .asciz "anvil.deser.equals1"
n_v_deb1:  .asciz "anvil.deser.stage3_0"
n_v_deb2:  .asciz "anvil.deser.used1000001_0"
n_v_clr:   .asciz "anvil.clear.resets"

.section .text

.type t16n_chk, @function
t16n_chk:
    jmp     rt_check_eq

.global selftest16n_main
.type selftest16n_main, @function
selftest16n_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ================================= tnt_primed ===============================
    call    tnt_primed_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_t_cre]
    call    t16n_chk
    mov     rdi, rbx
    call    tnt_primed_get_fuse
    NCHK    n_t_f0, 0
    mov     rdi, rbx
    call    tnt_primed_is_ignited
    NCHK    n_t_i0, 0
    mov     rdi, rbx
    call    tnt_primed_is_exploded
    NCHK    n_t_e0, 0
    mov     rdi, rbx
    xor     esi, esi
    call    tnt_primed_prime
    NCHK    n_t_p0, 0
    mov     rdi, rbx
    mov     esi, 81
    call    tnt_primed_prime
    NCHK    n_t_p81, 0
    mov     rdi, rbx
    call    tnt_primed_defuse
    NCHK    n_t_df0, 0
    mov     rdi, rbx
    call    tnt_primed_tick
    NCHK    n_t_tk0, 0
    mov     rdi, rbx
    mov     esi, 40
    call    tnt_primed_prime
    NCHK    n_t_p40, 1
    mov     rdi, rbx
    call    tnt_primed_get_fuse
    NCHK    n_t_f40, 40
    mov     rdi, rbx
    call    tnt_primed_is_ignited
    NCHK    n_t_i1, 1
    mov     rdi, rbx
    mov     esi, 2
    call    tnt_primed_prime
    NCHK    n_t_p2, 0
    mov     r14d, 39
.Lt_loop:
    mov     rdi, rbx
    call    tnt_primed_tick
    dec     r14d
    jnz     .Lt_loop
    NCHK    n_t_tk39, 0
    mov     rdi, rbx
    call    tnt_primed_get_fuse
    NCHK    n_t_f1, 1
    mov     rdi, rbx
    call    tnt_primed_tick
    NCHK    n_t_tk40, 1
    mov     rdi, rbx
    call    tnt_primed_get_fuse
    NCHK    n_t_f0b, 0
    mov     rdi, rbx
    call    tnt_primed_is_ignited
    NCHK    n_t_i0b, 0
    mov     rdi, rbx
    call    tnt_primed_is_exploded
    NCHK    n_t_e1, 1
    mov     rdi, rbx
    call    tnt_primed_tick
    NCHK    n_t_tk41, 0
    mov     rdi, rbx
    call    tnt_primed_defuse
    NCHK    n_t_df1, 0
    mov     rdi, rbx
    mov     esi, 1
    call    tnt_primed_prime
    NCHK    n_t_p3, 0
    mov     rdi, rbx
    call    tnt_primed_reset
    NCHK    n_t_rs, 1
    mov     rdi, rbx
    call    tnt_primed_get_fuse
    NCHK    n_t_rs0, 0
    mov     rdi, rbx
    call    tnt_primed_is_exploded
    NCHK    n_t_rs0, 0
    xor     edi, edi
    call    tnt_primed_get_fuse
    NCHK    n_t_gn, -1
    xor     edi, edi
    call    tnt_primed_is_ignited
    NCHK    n_t_bn, 0
    xor     edi, edi
    call    tnt_primed_is_exploded
    NCHK    n_t_bn, 0
    xor     edi, edi
    mov     esi, 10
    call    tnt_primed_prime
    NCHK    n_t_pn, 0
    xor     edi, edi
    call    tnt_primed_tick
    NCHK    n_t_tkn, -1
    xor     edi, edi
    call    tnt_primed_defuse
    NCHK    n_t_dfn, 0
    xor     edi, edi
    call    tnt_primed_reset
    NCHK    n_t_rsn, 0
    mov     rdi, rbx
    mov     esi, 10
    call    tnt_primed_prime
    call    tnt_primed_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    tnt_primed_copy
    NCHK    n_t_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    tnt_primed_copy
    NCHK    n_t_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    tnt_primed_equals
    NCHK    n_t_eq, 1
    mov     rdi, r12
    call    tnt_primed_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    tnt_primed_equals
    NCHK    n_t_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    tnt_primed_copy
    NCHK    n_t_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16n_buf]
    mov     edx, 24
    call    tnt_primed_serialize
    NCHK    n_t_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16n_buf]
    mov     edx, 23
    call    tnt_primed_serialize
    NCHK    n_t_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16n_buf]
    mov     edx, 24
    call    tnt_primed_serialize
    NCHK    n_t_ser, 24
    mov     eax, dword ptr [rip + s16n_buf]
    NCHK    n_t_serm, 0x31544E54
    mov     eax, dword ptr [rip + s16n_buf + 4]
    NCHK    n_t_serf, 10
    mov     eax, dword ptr [rip + s16n_buf + 8]
    NCHK    n_t_seri, 1
    mov     eax, dword ptr [rip + s16n_buf + 12]
    NCHK    n_t_sere, 0
    mov     eax, dword ptr [rip + s16n_buf + 16]
    NCHK    n_t_serr, 0
    mov     eax, dword ptr [rip + s16n_buf + 20]
    NCHK    n_t_serr, 0
    call    tnt_primed_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    tnt_primed_copy
    mov     dword ptr [r13 + 0], 81
    mov     rdi, r13
    lea     rsi, [rip + s16n_buf2]
    mov     edx, 24
    call    tnt_primed_serialize
    NCHK    n_t_serb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    tnt_primed_copy
    mov     dword ptr [r13 + 0], 0
    mov     rdi, r13
    lea     rsi, [rip + s16n_buf2]
    mov     edx, 24
    call    tnt_primed_serialize
    NCHK    n_t_serb2, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    tnt_primed_copy
    mov     dword ptr [r13 + 0], 5
    mov     dword ptr [r13 + 4], 0
    mov     dword ptr [r13 + 8], 1
    mov     rdi, r13
    lea     rsi, [rip + s16n_buf2]
    mov     edx, 24
    call    tnt_primed_serialize
    NCHK    n_t_serb3, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    tnt_primed_copy
    mov     dword ptr [r13 + 4], 0
    mov     dword ptr [r13 + 8], 0
    mov     rdi, r13
    lea     rsi, [rip + s16n_buf2]
    mov     edx, 24
    call    tnt_primed_serialize
    NCHK    n_t_serb4, 0
    lea     rdi, [rip + s16n_buf]
    mov     esi, 23
    call    tnt_primed_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_t_den]
    call    t16n_chk
    lea     rdi, [rip + s16n_buf2]
    lea     rsi, [rip + s16n_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16n_buf2], 0x31544E55
    lea     rdi, [rip + s16n_buf2]
    mov     esi, 24
    call    tnt_primed_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_t_dem]
    call    t16n_chk
    lea     rdi, [rip + s16n_buf]
    mov     esi, 24
    call    tnt_primed_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_t_de]
    call    t16n_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    tnt_primed_equals
    NCHK    n_t_deeq, 1
    lea     rdi, [rip + s16n_buf2]
    lea     rsi, [rip + s16n_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16n_buf2 + 4], 81
    lea     rdi, [rip + s16n_buf2]
    mov     esi, 24
    call    tnt_primed_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_t_deb1]
    call    t16n_chk
    lea     rdi, [rip + s16n_buf2]
    lea     rsi, [rip + s16n_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16n_buf2 + 4], 0
    lea     rdi, [rip + s16n_buf2]
    mov     esi, 24
    call    tnt_primed_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_t_deb2]
    call    t16n_chk
    lea     rdi, [rip + s16n_buf2]
    lea     rsi, [rip + s16n_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16n_buf2 + 4], 5
    mov     dword ptr [rip + s16n_buf2 + 8], 0
    mov     dword ptr [rip + s16n_buf2 + 12], 1
    lea     rdi, [rip + s16n_buf2]
    mov     esi, 24
    call    tnt_primed_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_t_deb3]
    call    t16n_chk
    lea     rdi, [rip + s16n_buf2]
    lea     rsi, [rip + s16n_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16n_buf2 + 8], 0
    mov     dword ptr [rip + s16n_buf2 + 12], 0
    lea     rdi, [rip + s16n_buf2]
    mov     esi, 24
    call    tnt_primed_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_t_deb4]
    call    t16n_chk
    mov     rdi, rbx
    call    tnt_primed_clear
    mov     rdi, rbx
    call    tnt_primed_get_fuse
    NCHK    n_t_clr, 0
    mov     rdi, rbx
    call    tnt_primed_is_ignited
    NCHK    n_t_clr, 0

# ================================ frosted_ice ==============================
    call    frosted_ice_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_f_cre]
    call    t16n_chk
    mov     rdi, rbx
    call    frosted_ice_get_age
    NCHK    n_f_a0, 0
    mov     rdi, rbx
    call    frosted_ice_is_melted
    NCHK    n_f_m0, 0
    mov     rdi, rbx
    call    frosted_ice_tick
    NCHK    n_f_tk1, 0
    mov     rdi, rbx
    call    frosted_ice_get_age
    NCHK    n_f_a1, 1
    mov     rdi, rbx
    call    frosted_ice_tick
    NCHK    n_f_tk2, 0
    mov     rdi, rbx
    call    frosted_ice_get_age
    NCHK    n_f_a2, 2
    mov     rdi, rbx
    call    frosted_ice_tick
    NCHK    n_f_tk3, 1
    mov     rdi, rbx
    call    frosted_ice_get_age
    NCHK    n_f_a3, 3
    mov     rdi, rbx
    call    frosted_ice_is_melted
    NCHK    n_f_m1, 1
    mov     rdi, rbx
    call    frosted_ice_tick
    NCHK    n_f_tk4, 0
    mov     rdi, rbx
    call    frosted_ice_reset
    NCHK    n_f_rs, 1
    mov     rdi, rbx
    call    frosted_ice_get_age
    NCHK    n_f_rs0, 0
    mov     rdi, rbx
    call    frosted_ice_is_melted
    NCHK    n_f_rs0, 0
    xor     edi, edi
    call    frosted_ice_get_age
    NCHK    n_f_gn, -1
    xor     edi, edi
    call    frosted_ice_is_melted
    NCHK    n_f_mn, 0
    xor     edi, edi
    call    frosted_ice_tick
    NCHK    n_f_tkn, -1
    xor     edi, edi
    call    frosted_ice_reset
    NCHK    n_f_rsn, 0
    mov     rdi, rbx
    call    frosted_ice_tick
    mov     rdi, rbx
    call    frosted_ice_tick
    call    frosted_ice_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    frosted_ice_copy
    NCHK    n_f_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    frosted_ice_copy
    NCHK    n_f_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    frosted_ice_equals
    NCHK    n_f_eq, 1
    mov     rdi, r12
    call    frosted_ice_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    frosted_ice_equals
    NCHK    n_f_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    frosted_ice_copy
    NCHK    n_f_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16n_buf]
    mov     edx, 24
    call    frosted_ice_serialize
    NCHK    n_f_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16n_buf]
    mov     edx, 23
    call    frosted_ice_serialize
    NCHK    n_f_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16n_buf]
    mov     edx, 24
    call    frosted_ice_serialize
    NCHK    n_f_ser, 24
    mov     eax, dword ptr [rip + s16n_buf]
    NCHK    n_f_serm, 0x31434946
    mov     eax, dword ptr [rip + s16n_buf + 4]
    NCHK    n_f_sera, 2
    mov     eax, dword ptr [rip + s16n_buf + 8]
    NCHK    n_f_serm0, 0
    mov     eax, dword ptr [rip + s16n_buf + 12]
    NCHK    n_f_serr1, 0
    mov     eax, dword ptr [rip + s16n_buf + 16]
    NCHK    n_f_serr2, 0
    mov     eax, dword ptr [rip + s16n_buf + 20]
    NCHK    n_f_serr3, 0
    call    frosted_ice_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    frosted_ice_copy
    mov     dword ptr [r13 + 0], 4
    mov     rdi, r13
    lea     rsi, [rip + s16n_buf2]
    mov     edx, 24
    call    frosted_ice_serialize
    NCHK    n_f_serb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    frosted_ice_copy
    mov     dword ptr [r13 + 4], 1
    mov     rdi, r13
    lea     rsi, [rip + s16n_buf2]
    mov     edx, 24
    call    frosted_ice_serialize
    NCHK    n_f_serb2, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    frosted_ice_copy
    mov     dword ptr [r13 + 0], 3
    mov     dword ptr [r13 + 4], 0
    mov     rdi, r13
    lea     rsi, [rip + s16n_buf2]
    mov     edx, 24
    call    frosted_ice_serialize
    NCHK    n_f_serb3, 0
    lea     rdi, [rip + s16n_buf]
    mov     esi, 23
    call    frosted_ice_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_f_den]
    call    t16n_chk
    lea     rdi, [rip + s16n_buf2]
    lea     rsi, [rip + s16n_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16n_buf2], 0x31434947
    lea     rdi, [rip + s16n_buf2]
    mov     esi, 24
    call    frosted_ice_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_f_dem]
    call    t16n_chk
    lea     rdi, [rip + s16n_buf]
    mov     esi, 24
    call    frosted_ice_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_f_de]
    call    t16n_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    frosted_ice_equals
    NCHK    n_f_deeq, 1
    lea     rdi, [rip + s16n_buf2]
    lea     rsi, [rip + s16n_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16n_buf2 + 4], 4
    lea     rdi, [rip + s16n_buf2]
    mov     esi, 24
    call    frosted_ice_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_f_deb1]
    call    t16n_chk
    lea     rdi, [rip + s16n_buf2]
    lea     rsi, [rip + s16n_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16n_buf2 + 8], 1
    lea     rdi, [rip + s16n_buf2]
    mov     esi, 24
    call    frosted_ice_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_f_deb2]
    call    t16n_chk
    lea     rdi, [rip + s16n_buf2]
    lea     rsi, [rip + s16n_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16n_buf2 + 4], 3
    mov     dword ptr [rip + s16n_buf2 + 8], 0
    lea     rdi, [rip + s16n_buf2]
    mov     esi, 24
    call    frosted_ice_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_f_deb3]
    call    t16n_chk
    mov     rdi, rbx
    call    frosted_ice_clear
    mov     rdi, rbx
    call    frosted_ice_get_age
    NCHK    n_f_clr, 0
    mov     rdi, rbx
    call    frosted_ice_is_melted
    NCHK    n_f_clr, 0

# ================================= crop_stage ===============================
    call    crop_stage_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_r_cre]
    call    t16n_chk
    mov     rdi, rbx
    call    crop_stage_get_age
    NCHK    n_r_a0, 0
    mov     rdi, rbx
    call    crop_stage_is_mature
    NCHK    n_r_m0, 0
    mov     rdi, rbx
    call    crop_stage_is_harvested
    NCHK    n_r_h0, 0
    mov     rdi, rbx
    call    crop_stage_grow
    NCHK    n_r_g1, 1
    mov     rdi, rbx
    call    crop_stage_get_age
    NCHK    n_r_a1, 1
    mov     rdi, rbx
    call    crop_stage_bonemeal
    NCHK    n_r_bm1, 3
    mov     rdi, rbx
    call    crop_stage_bonemeal
    NCHK    n_r_bm2, 5
    mov     rdi, rbx
    call    crop_stage_bonemeal
    NCHK    n_r_bm3, 7
    mov     rdi, rbx
    call    crop_stage_is_mature
    NCHK    n_r_m1, 1
    mov     rdi, rbx
    call    crop_stage_grow
    NCHK    n_r_g0, 0
    mov     rdi, rbx
    call    crop_stage_bonemeal
    NCHK    n_r_bm4, 7
    mov     rdi, rbx
    call    crop_stage_harvest
    NCHK    n_r_hr, 1
    mov     rdi, rbx
    call    crop_stage_get_age
    NCHK    n_r_a0b, 0
    mov     rdi, rbx
    call    crop_stage_is_harvested
    NCHK    n_r_h1, 1
    mov     rdi, rbx
    call    crop_stage_harvest
    NCHK    n_r_hr2, 0
    mov     rdi, rbx
    call    crop_stage_reset
    NCHK    n_r_rs, 1
    mov     rdi, rbx
    call    crop_stage_get_age
    NCHK    n_r_rs0, 0
    mov     rdi, rbx
    call    crop_stage_is_harvested
    NCHK    n_r_rs0, 0
    xor     edi, edi
    call    crop_stage_get_age
    NCHK    n_r_gn, -1
    xor     edi, edi
    call    crop_stage_is_harvested
    NCHK    n_r_hn, 0
    xor     edi, edi
    call    crop_stage_is_mature
    NCHK    n_r_hn, 0
    xor     edi, edi
    call    crop_stage_grow
    NCHK    n_r_grn, 0
    xor     edi, edi
    call    crop_stage_bonemeal
    NCHK    n_r_bmn, -1
    xor     edi, edi
    call    crop_stage_harvest
    NCHK    n_r_hrn, 0
    xor     edi, edi
    call    crop_stage_reset
    NCHK    n_r_rsn, 0
    mov     rdi, rbx
    call    crop_stage_grow
    mov     rdi, rbx
    call    crop_stage_grow
    call    crop_stage_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    crop_stage_copy
    NCHK    n_r_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    crop_stage_copy
    NCHK    n_r_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    crop_stage_equals
    NCHK    n_r_eq, 1
    mov     rdi, r12
    call    crop_stage_grow
    mov     rdi, r12
    mov     rsi, rbx
    call    crop_stage_equals
    NCHK    n_r_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    crop_stage_copy
    NCHK    n_r_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16n_buf]
    mov     edx, 24
    call    crop_stage_serialize
    NCHK    n_r_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16n_buf]
    mov     edx, 23
    call    crop_stage_serialize
    NCHK    n_r_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16n_buf]
    mov     edx, 24
    call    crop_stage_serialize
    NCHK    n_r_ser, 24
    mov     eax, dword ptr [rip + s16n_buf]
    NCHK    n_r_serm, 0x31535243
    mov     eax, dword ptr [rip + s16n_buf + 4]
    NCHK    n_r_sera, 2
    mov     eax, dword ptr [rip + s16n_buf + 8]
    NCHK    n_r_serh, 0
    mov     eax, dword ptr [rip + s16n_buf + 12]
    NCHK    n_r_serr1, 0
    mov     eax, dword ptr [rip + s16n_buf + 16]
    NCHK    n_r_serr2, 0
    mov     eax, dword ptr [rip + s16n_buf + 20]
    NCHK    n_r_serr3, 0
    call    crop_stage_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    crop_stage_copy
    mov     dword ptr [r13 + 0], 8
    mov     rdi, r13
    lea     rsi, [rip + s16n_buf2]
    mov     edx, 24
    call    crop_stage_serialize
    NCHK    n_r_serb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    crop_stage_copy
    mov     dword ptr [r13 + 4], 2
    mov     rdi, r13
    lea     rsi, [rip + s16n_buf2]
    mov     edx, 24
    call    crop_stage_serialize
    NCHK    n_r_serb2, 0
    lea     rdi, [rip + s16n_buf]
    mov     esi, 23
    call    crop_stage_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_r_den]
    call    t16n_chk
    lea     rdi, [rip + s16n_buf2]
    lea     rsi, [rip + s16n_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16n_buf2], 0x31535244
    lea     rdi, [rip + s16n_buf2]
    mov     esi, 24
    call    crop_stage_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_r_dem]
    call    t16n_chk
    lea     rdi, [rip + s16n_buf]
    mov     esi, 24
    call    crop_stage_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_r_de]
    call    t16n_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    crop_stage_equals
    NCHK    n_r_deeq, 1
    lea     rdi, [rip + s16n_buf2]
    lea     rsi, [rip + s16n_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16n_buf2 + 4], 8
    lea     rdi, [rip + s16n_buf2]
    mov     esi, 24
    call    crop_stage_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_r_deb1]
    call    t16n_chk
    lea     rdi, [rip + s16n_buf2]
    lea     rsi, [rip + s16n_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16n_buf2 + 8], 2
    lea     rdi, [rip + s16n_buf2]
    mov     esi, 24
    call    crop_stage_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_r_deb2]
    call    t16n_chk
    mov     rdi, rbx
    call    crop_stage_clear
    mov     rdi, rbx
    call    crop_stage_get_age
    NCHK    n_r_clr, 0
    mov     rdi, rbx
    call    crop_stage_is_harvested
    NCHK    n_r_clr, 0

# =============================== anvil_damage ==============================
    call    anvil_damage_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_v_cre]
    call    t16n_chk
    mov     rdi, rbx
    call    anvil_damage_get_stage
    NCHK    n_v_s0, 0
    mov     rdi, rbx
    call    anvil_damage_get_used
    NCHK    n_v_u0, 0
    mov     rdi, rbx
    call    anvil_damage_is_broken
    NCHK    n_v_b0, 0
    mov     rdi, rbx
    call    anvil_damage_repair
    NCHK    n_v_rp0, 0
    mov     rdi, rbx
    call    anvil_damage_use
    NCHK    n_v_u1, 1
    mov     rdi, rbx
    call    anvil_damage_get_stage
    NCHK    n_v_s1, 1
    mov     rdi, rbx
    call    anvil_damage_get_used
    NCHK    n_v_c1, 1
    mov     rdi, rbx
    call    anvil_damage_use
    NCHK    n_v_u2, 1
    mov     rdi, rbx
    call    anvil_damage_get_stage
    NCHK    n_v_s2, 2
    mov     rdi, rbx
    call    anvil_damage_get_used
    NCHK    n_v_c2, 2
    mov     rdi, rbx
    call    anvil_damage_is_broken
    NCHK    n_v_b1, 1
    mov     rdi, rbx
    call    anvil_damage_use
    NCHK    n_v_u3, 0
    mov     rdi, rbx
    call    anvil_damage_get_stage
    NCHK    n_v_s2b, 2
    mov     rdi, rbx
    call    anvil_damage_get_used
    NCHK    n_v_c3, 3
    mov     rdi, rbx
    call    anvil_damage_repair
    NCHK    n_v_rp1, 1
    mov     rdi, rbx
    call    anvil_damage_get_stage
    NCHK    n_v_s1b, 1
    mov     rdi, rbx
    call    anvil_damage_repair
    NCHK    n_v_rp2, 1
    mov     rdi, rbx
    call    anvil_damage_get_stage
    NCHK    n_v_s0b, 0
    mov     rdi, rbx
    call    anvil_damage_repair
    NCHK    n_v_rp3, 0
    mov     rdi, rbx
    call    anvil_damage_reset
    NCHK    n_v_rs, 1
    mov     rdi, rbx
    call    anvil_damage_get_stage
    NCHK    n_v_rs0, 0
    mov     rdi, rbx
    call    anvil_damage_get_used
    NCHK    n_v_rsu, 0
    xor     edi, edi
    call    anvil_damage_get_stage
    NCHK    n_v_gn, -1
    xor     edi, edi
    call    anvil_damage_get_used
    NCHK    n_v_gn, -1
    xor     edi, edi
    call    anvil_damage_is_broken
    NCHK    n_v_bn, 0
    xor     edi, edi
    call    anvil_damage_use
    NCHK    n_v_usn, 0
    xor     edi, edi
    call    anvil_damage_repair
    NCHK    n_v_rpn, 0
    xor     edi, edi
    call    anvil_damage_reset
    NCHK    n_v_rsn, 0
    mov     rdi, rbx
    call    anvil_damage_use
    mov     rdi, rbx
    call    anvil_damage_use
    call    anvil_damage_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    anvil_damage_copy
    NCHK    n_v_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    anvil_damage_copy
    NCHK    n_v_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    anvil_damage_equals
    NCHK    n_v_eq, 1
    mov     rdi, r12
    call    anvil_damage_repair
    mov     rdi, r12
    mov     rsi, rbx
    call    anvil_damage_equals
    NCHK    n_v_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    anvil_damage_copy
    NCHK    n_v_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16n_buf]
    mov     edx, 24
    call    anvil_damage_serialize
    NCHK    n_v_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16n_buf]
    mov     edx, 23
    call    anvil_damage_serialize
    NCHK    n_v_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16n_buf]
    mov     edx, 24
    call    anvil_damage_serialize
    NCHK    n_v_ser, 24
    mov     eax, dword ptr [rip + s16n_buf]
    NCHK    n_v_serm, 0x31564E41
    mov     eax, dword ptr [rip + s16n_buf + 4]
    NCHK    n_v_sers, 2
    mov     eax, dword ptr [rip + s16n_buf + 8]
    NCHK    n_v_seru, 2
    mov     eax, dword ptr [rip + s16n_buf + 12]
    NCHK    n_v_serr1, 0
    mov     eax, dword ptr [rip + s16n_buf + 16]
    NCHK    n_v_serr2, 0
    mov     eax, dword ptr [rip + s16n_buf + 20]
    NCHK    n_v_serr3, 0
    call    anvil_damage_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    anvil_damage_copy
    mov     dword ptr [r13 + 0], 3
    mov     rdi, r13
    lea     rsi, [rip + s16n_buf2]
    mov     edx, 24
    call    anvil_damage_serialize
    NCHK    n_v_serb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    anvil_damage_copy
    mov     dword ptr [r13 + 4], 1000001
    mov     rdi, r13
    lea     rsi, [rip + s16n_buf2]
    mov     edx, 24
    call    anvil_damage_serialize
    NCHK    n_v_serb2, 0
    lea     rdi, [rip + s16n_buf]
    mov     esi, 23
    call    anvil_damage_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_v_den]
    call    t16n_chk
    lea     rdi, [rip + s16n_buf2]
    lea     rsi, [rip + s16n_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16n_buf2], 0x31564E42
    lea     rdi, [rip + s16n_buf2]
    mov     esi, 24
    call    anvil_damage_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_v_dem]
    call    t16n_chk
    lea     rdi, [rip + s16n_buf]
    mov     esi, 24
    call    anvil_damage_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_v_de]
    call    t16n_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    anvil_damage_equals
    NCHK    n_v_deeq, 1
    lea     rdi, [rip + s16n_buf2]
    lea     rsi, [rip + s16n_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16n_buf2 + 4], 3
    lea     rdi, [rip + s16n_buf2]
    mov     esi, 24
    call    anvil_damage_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_v_deb1]
    call    t16n_chk
    lea     rdi, [rip + s16n_buf2]
    lea     rsi, [rip + s16n_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16n_buf2 + 8], 1000001
    lea     rdi, [rip + s16n_buf2]
    mov     esi, 24
    call    anvil_damage_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_v_deb2]
    call    t16n_chk
    mov     rdi, rbx
    call    anvil_damage_clear
    mov     rdi, rbx
    call    anvil_damage_get_stage
    NCHK    n_v_clr, 0
    mov     rdi, rbx
    call    anvil_damage_get_used
    NCHK    n_v_clr, 0

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
