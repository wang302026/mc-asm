.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 16 batch L selftests: eye_of_ender, end_gateway, portal_block, dragon_egg
# ---------------------------------------------------------------------------

.macro LCHK lbl, val
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16l_chk
.endm

.macro LNULL lbl, fn
    xor     edi, edi
    call    \fn
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + \lbl]
    call    t16l_chk
.endm

.section .bss
.align 16
s16l_buf:  .skip 64
s16l_buf2: .skip 64

.section .rodata
# eye_of_ender
n_e_crx:  .asciz "eye.create.x_out_null"
n_e_cry:  .asciz "eye.create.y_out_null"
n_e_crz:  .asciz "eye.create.z_out_null"
n_e_cre:  .asciz "eye.create.nonnull"
n_e_x:    .asciz "eye.create.x1"
n_e_y:    .asciz "eye.create.y2"
n_e_z:    .asciz "eye.create.z3"
n_e_age0: .asciz "eye.create.age0"
n_e_exp0: .asciz "eye.create.expired0"
n_e_tk78: .asciz "eye.tick78.age78_0"
n_e_tk79: .asciz "eye.tick79.age79_0"
n_e_tk80: .asciz "eye.tick80.reach80_1"
n_e_age80:.asciz "eye.tick80.age80"
n_e_exp1: .asciz "eye.tick80.expired1"
n_e_tk81: .asciz "eye.tick81.capped_0"
n_e_age81:.asciz "eye.tick81.age80"
n_e_rs:   .asciz "eye.reset.1"
n_e_rs0:  .asciz "eye.reset.age0"
n_e_gn:   .asciz "eye.gets.null_m1"
n_e_expn: .asciz "eye.expired.null0"
n_e_tkn:  .asciz "eye.tick.null_m1"
n_e_rsn:  .asciz "eye.reset.null0"
n_e_cpn:  .asciz "eye.copy.null0"
n_e_cp:   .asciz "eye.copy.1"
n_e_eq:   .asciz "eye.copy.equals1"
n_e_eq0:  .asciz "eye.mutated.equals0"
n_e_cp2:  .asciz "eye.copy.restore1"
n_e_sern: .asciz "eye.ser.null0"
n_e_serc: .asciz "eye.ser.cap23_0"
n_e_ser:  .asciz "eye.ser.len24"
n_e_serm: .asciz "eye.ser.magic"
n_e_serx: .asciz "eye.ser.x1"
n_e_sery: .asciz "eye.ser.y2"
n_e_serz: .asciz "eye.ser.z3"
n_e_sera: .asciz "eye.ser.age5"
n_e_serr: .asciz "eye.ser.reserved0"
n_e_serb1:.asciz "eye.ser.x1001_0"
n_e_serb2:.asciz "eye.ser.y_neg1001_0"
n_e_serb3:.asciz "eye.ser.age81_0"
n_e_den:  .asciz "eye.deser.len23_0"
n_e_dem:  .asciz "eye.deser.bad_magic0"
n_e_de:   .asciz "eye.deser.ok"
n_e_deeq: .asciz "eye.deser.equals1"
n_e_deb1: .asciz "eye.deser.x1001_0"
n_e_deb2: .asciz "eye.deser.y_neg1001_0"
n_e_deb3: .asciz "eye.deser.age81_0"
n_e_clr:  .asciz "eye.clear.resets"

# end_gateway
n_g_crx:  .asciz "gateway.create.x_out_null"
n_g_cry:  .asciz "gateway.create.y_out_null"
n_g_crz:  .asciz "gateway.create.z_out_null"
n_g_cre:  .asciz "gateway.create.nonnull"
n_g_x:    .asciz "gateway.create.x10"
n_g_y:    .asciz "gateway.create.y20"
n_g_z:    .asciz "gateway.create.z30"
n_g_age0: .asciz "gateway.create.age0"
n_g_exp0: .asciz "gateway.create.expired0"
n_g_tk198:.asciz "gateway.tick198.age198_0"
n_g_tk199:.asciz "gateway.tick199.age199_0"
n_g_tk200:.asciz "gateway.tick200.reach200_1"
n_g_age200:.asciz "gateway.tick200.age200"
n_g_exp1: .asciz "gateway.tick200.expired1"
n_g_tk201:.asciz "gateway.tick201.capped_0"
n_g_rs:   .asciz "gateway.reset.1"
n_g_rs0:  .asciz "gateway.reset.age0"
n_g_gn:   .asciz "gateway.gets.null_m1"
n_g_expn: .asciz "gateway.expired.null0"
n_g_tkn:  .asciz "gateway.tick.null_m1"
n_g_rsn:  .asciz "gateway.reset.null0"
n_g_cpn:  .asciz "gateway.copy.null0"
n_g_cp:   .asciz "gateway.copy.1"
n_g_eq:   .asciz "gateway.copy.equals1"
n_g_eq0:  .asciz "gateway.mutated.equals0"
n_g_cp2:  .asciz "gateway.copy.restore1"
n_g_sern: .asciz "gateway.ser.null0"
n_g_serc: .asciz "gateway.ser.cap23_0"
n_g_ser:  .asciz "gateway.ser.len24"
n_g_serm: .asciz "gateway.ser.magic"
n_g_serx: .asciz "gateway.ser.x10"
n_g_sery: .asciz "gateway.ser.y20"
n_g_serz: .asciz "gateway.ser.z30"
n_g_sera: .asciz "gateway.ser.age5"
n_g_serr: .asciz "gateway.ser.reserved0"
n_g_serb1:.asciz "gateway.ser.x1001_0"
n_g_serb2:.asciz "gateway.ser.z_neg1001_0"
n_g_serb3:.asciz "gateway.ser.age201_0"
n_g_den:  .asciz "gateway.deser.len23_0"
n_g_dem:  .asciz "gateway.deser.bad_magic0"
n_g_de:   .asciz "gateway.deser.ok"
n_g_deeq: .asciz "gateway.deser.equals1"
n_g_deb1: .asciz "gateway.deser.x1001_0"
n_g_deb2: .asciz "gateway.deser.z_neg1001_0"
n_g_deb3: .asciz "gateway.deser.age201_0"
n_g_clr:  .asciz "gateway.clear.resets"

# portal_block
n_p_crbad:.asciz "portal.create.neg1_null"
n_p_cr2:  .asciz "portal.create.axis2_null"
n_p_cre:  .asciz "portal.create.nonnull"
n_p_axis: .asciz "portal.create.axis1"
n_p_age0: .asciz "portal.create.age0"
n_p_act1: .asciz "portal.create.active1"
n_p_tk79: .asciz "portal.tick79.age79_0"
n_p_tk80: .asciz "portal.tick80.reach80_1"
n_p_age80:.asciz "portal.tick80.age80"
n_p_tk81: .asciz "portal.tick81.capped_0"
n_p_off:  .asciz "portal.set_active0.1"
n_p_offa: .asciz "portal.set_active0.active0"
n_p_offg: .asciz "portal.set_active0.age0"
n_p_off2: .asciz "portal.set_active0.again0"
n_p_itk:  .asciz "portal.tick.inactive0"
n_p_on:   .asciz "portal.set_active1.1"
n_p_ona:  .asciz "portal.set_active1.active1"
n_p_on2:  .asciz "portal.set_active1.again0"
n_p_onb:  .asciz "portal.set_active2.invalid0"
n_p_tk1:  .asciz "portal.tick.active1_0"
n_p_age1: .asciz "portal.tick.age1"
n_p_rs:   .asciz "portal.reset.1"
n_p_rs0:  .asciz "portal.reset.age0"
n_p_gn:   .asciz "portal.gets.null_m1"
n_p_an:   .asciz "portal.is_active.null0"
n_p_tkn:  .asciz "portal.tick.null_m1"
n_p_san:  .asciz "portal.set_active.null0"
n_p_rsn:  .asciz "portal.reset.null0"
n_p_cpn:  .asciz "portal.copy.null0"
n_p_cp:   .asciz "portal.copy.1"
n_p_eq:   .asciz "portal.copy.equals1"
n_p_eq0:  .asciz "portal.mutated.equals0"
n_p_cp2:  .asciz "portal.copy.restore1"
n_p_sern: .asciz "portal.ser.null0"
n_p_serc: .asciz "portal.ser.cap23_0"
n_p_ser:  .asciz "portal.ser.len24"
n_p_serm: .asciz "portal.ser.magic"
n_p_sera: .asciz "portal.ser.axis0"
n_p_serag:.asciz "portal.ser.age1"
n_p_serac:.asciz "portal.ser.active1"
n_p_serr: .asciz "portal.ser.reserved0"
n_p_serb1:.asciz "portal.ser.axis2_0"
n_p_serb2:.asciz "portal.ser.age81_0"
n_p_serb3:.asciz "portal.ser.active2_0"
n_p_serb4:.asciz "portal.ser.inactive_age1_0"
n_p_den:  .asciz "portal.deser.len23_0"
n_p_dem:  .asciz "portal.deser.bad_magic0"
n_p_de:   .asciz "portal.deser.ok"
n_p_deeq: .asciz "portal.deser.equals1"
n_p_deb1: .asciz "portal.deser.axis2_0"
n_p_deb2: .asciz "portal.deser.age81_0"
n_p_deb3: .asciz "portal.deser.active2_0"
n_p_deb4: .asciz "portal.deser.inactive_age1_0"
n_p_clr:  .asciz "portal.clear.resets"

# dragon_egg
n_d_crx:  .asciz "dragon_egg.create.x_out_null"
n_d_cry:  .asciz "dragon_egg.create.y_out_null"
n_d_crz:  .asciz "dragon_egg.create.z_out_null"
n_d_cre:  .asciz "dragon_egg.create.nonnull"
n_d_x:    .asciz "dragon_egg.create.x4"
n_d_y:    .asciz "dragon_egg.create.y5"
n_d_z:    .asciz "dragon_egg.create.z6"
n_d_t0:   .asciz "dragon_egg.create.ticks0"
n_d_ih0:  .asciz "dragon_egg.create.hatching0"
n_d_ihd0: .asciz "dragon_egg.create.hatched0"
n_d_st:   .asciz "dragon_egg.start.1"
n_d_t1:   .asciz "dragon_egg.start.ticks1"
n_d_ih1:  .asciz "dragon_egg.start.hatching1"
n_d_st2:  .asciz "dragon_egg.start.again0"
n_d_tk238:.asciz "dragon_egg.tick238.ticks239_0"
n_d_t239: .asciz "dragon_egg.tick.ticks239"
n_d_tk240:.asciz "dragon_egg.tick239th_reach240_1"
n_d_t240: .asciz "dragon_egg.tick.ticks240"
n_d_ihd1: .asciz "dragon_egg.hatched1"
n_d_ih240:.asciz "dragon_egg.hatching_at240_0"
n_d_tk241:.asciz "dragon_egg.tick241_0"
n_d_t240b:.asciz "dragon_egg.tick241.ticks240"
n_d_rs:   .asciz "dragon_egg.reset.1"
n_d_rs0:  .asciz "dragon_egg.reset.ticks0"
n_d_gn:   .asciz "dragon_egg.gets.null_m1"
n_d_ihn:  .asciz "dragon_egg.flags.null0"
n_d_shn:  .asciz "dragon_egg.start.null0"
n_d_tkn:  .asciz "dragon_egg.tick.null_m1"
n_d_rsn:  .asciz "dragon_egg.reset.null0"
n_d_cpn:  .asciz "dragon_egg.copy.null0"
n_d_cp:   .asciz "dragon_egg.copy.1"
n_d_eq:   .asciz "dragon_egg.copy.equals1"
n_d_eq0:  .asciz "dragon_egg.mutated.equals0"
n_d_cp2:  .asciz "dragon_egg.copy.restore1"
n_d_sern: .asciz "dragon_egg.ser.null0"
n_d_serc: .asciz "dragon_egg.ser.cap23_0"
n_d_ser:  .asciz "dragon_egg.ser.len24"
n_d_serm: .asciz "dragon_egg.ser.magic"
n_d_serx: .asciz "dragon_egg.ser.x4"
n_d_sery: .asciz "dragon_egg.ser.y5"
n_d_serz: .asciz "dragon_egg.ser.z6"
n_d_sert: .asciz "dragon_egg.ser.ticks10"
n_d_serr: .asciz "dragon_egg.ser.reserved0"
n_d_serb1:.asciz "dragon_egg.ser.x1001_0"
n_d_serb2:.asciz "dragon_egg.ser.y_neg1001_0"
n_d_serb3:.asciz "dragon_egg.ser.ticks241_0"
n_d_den:  .asciz "dragon_egg.deser.len23_0"
n_d_dem:  .asciz "dragon_egg.deser.bad_magic0"
n_d_de:   .asciz "dragon_egg.deser.ok"
n_d_deeq: .asciz "dragon_egg.deser.equals1"
n_d_deb1: .asciz "dragon_egg.deser.x1001_0"
n_d_deb2: .asciz "dragon_egg.deser.y_neg1001_0"
n_d_deb3: .asciz "dragon_egg.deser.ticks241_0"
n_d_clr:  .asciz "dragon_egg.clear.resets"

.section .text

.type t16l_chk, @function
t16l_chk:
    jmp     rt_check_eq

.global selftest16l_main
.type selftest16l_main, @function
selftest16l_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ============================== eye_of_ender ===============================
    mov     edi, 5000
    xor     esi, esi
    xor     edx, edx
    call    eye_of_ender_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_e_crx]
    call    t16l_chk
    xor     edi, edi
    mov     esi, -1001
    xor     edx, edx
    call    eye_of_ender_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_e_cry]
    call    t16l_chk
    xor     edi, edi
    xor     esi, esi
    mov     edx, 1001
    call    eye_of_ender_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_e_crz]
    call    t16l_chk
    mov     edi, 1
    mov     esi, 2
    mov     edx, 3
    call    eye_of_ender_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_e_cre]
    call    t16l_chk
    mov     rdi, rbx
    call    eye_of_ender_get_x
    LCHK    n_e_x, 1
    mov     rdi, rbx
    call    eye_of_ender_get_y
    LCHK    n_e_y, 2
    mov     rdi, rbx
    call    eye_of_ender_get_z
    LCHK    n_e_z, 3
    mov     rdi, rbx
    call    eye_of_ender_get_age
    LCHK    n_e_age0, 0
    mov     rdi, rbx
    call    eye_of_ender_is_expired
    LCHK    n_e_exp0, 0
    mov     r14d, 78
.Le_loop:
    mov     rdi, rbx
    call    eye_of_ender_tick
    dec     r14d
    jnz     .Le_loop
    LCHK    n_e_tk78, 0
    mov     rdi, rbx
    call    eye_of_ender_tick
    LCHK    n_e_tk79, 0
    mov     rdi, rbx
    call    eye_of_ender_tick
    LCHK    n_e_tk80, 1
    mov     rdi, rbx
    call    eye_of_ender_get_age
    LCHK    n_e_age80, 80
    mov     rdi, rbx
    call    eye_of_ender_is_expired
    LCHK    n_e_exp1, 1
    mov     rdi, rbx
    call    eye_of_ender_tick
    LCHK    n_e_tk81, 0
    mov     rdi, rbx
    call    eye_of_ender_get_age
    LCHK    n_e_age81, 80
    mov     rdi, rbx
    call    eye_of_ender_reset
    LCHK    n_e_rs, 1
    mov     rdi, rbx
    call    eye_of_ender_get_age
    LCHK    n_e_rs0, 0
    xor     edi, edi
    call    eye_of_ender_get_x
    LCHK    n_e_gn, -1
    xor     edi, edi
    call    eye_of_ender_get_y
    LCHK    n_e_gn, -1
    xor     edi, edi
    call    eye_of_ender_get_z
    LCHK    n_e_gn, -1
    xor     edi, edi
    call    eye_of_ender_get_age
    LCHK    n_e_gn, -1
    xor     edi, edi
    call    eye_of_ender_is_expired
    LCHK    n_e_expn, 0
    xor     edi, edi
    call    eye_of_ender_tick
    LCHK    n_e_tkn, -1
    xor     edi, edi
    call    eye_of_ender_reset
    LCHK    n_e_rsn, 0
    # copy/equals/ser with age5
    mov     r14d, 5
.Le_t5:
    mov     rdi, rbx
    call    eye_of_ender_tick
    dec     r14d
    jnz     .Le_t5
    mov     edi, 9
    mov     esi, 9
    mov     edx, 9
    call    eye_of_ender_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    eye_of_ender_copy
    LCHK    n_e_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    eye_of_ender_copy
    LCHK    n_e_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    eye_of_ender_equals
    LCHK    n_e_eq, 1
    mov     rdi, r12
    call    eye_of_ender_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    eye_of_ender_equals
    LCHK    n_e_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    eye_of_ender_copy
    LCHK    n_e_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16l_buf]
    mov     edx, 24
    call    eye_of_ender_serialize
    LCHK    n_e_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16l_buf]
    mov     edx, 23
    call    eye_of_ender_serialize
    LCHK    n_e_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16l_buf]
    mov     edx, 24
    call    eye_of_ender_serialize
    LCHK    n_e_ser, 24
    mov     eax, dword ptr [rip + s16l_buf]
    LCHK    n_e_serm, 0x31454F45
    mov     eax, dword ptr [rip + s16l_buf + 4]
    LCHK    n_e_serx, 1
    mov     eax, dword ptr [rip + s16l_buf + 8]
    LCHK    n_e_sery, 2
    mov     eax, dword ptr [rip + s16l_buf + 12]
    LCHK    n_e_serz, 3
    mov     eax, dword ptr [rip + s16l_buf + 16]
    LCHK    n_e_sera, 5
    mov     eax, dword ptr [rip + s16l_buf + 20]
    LCHK    n_e_serr, 0
    mov     edi, 1
    mov     esi, 2
    mov     edx, 3
    call    eye_of_ender_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    eye_of_ender_copy
    mov     dword ptr [r13 + 0], 1001
    mov     rdi, r13
    lea     rsi, [rip + s16l_buf2]
    mov     edx, 24
    call    eye_of_ender_serialize
    LCHK    n_e_serb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    eye_of_ender_copy
    mov     dword ptr [r13 + 4], -1001
    mov     rdi, r13
    lea     rsi, [rip + s16l_buf2]
    mov     edx, 24
    call    eye_of_ender_serialize
    LCHK    n_e_serb2, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    eye_of_ender_copy
    mov     dword ptr [r13 + 12], 81
    mov     rdi, r13
    lea     rsi, [rip + s16l_buf2]
    mov     edx, 24
    call    eye_of_ender_serialize
    LCHK    n_e_serb3, 0
    lea     rdi, [rip + s16l_buf]
    mov     esi, 23
    call    eye_of_ender_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_e_den]
    call    t16l_chk
    lea     rdi, [rip + s16l_buf2]
    lea     rsi, [rip + s16l_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16l_buf2], 0x31454F46
    lea     rdi, [rip + s16l_buf2]
    mov     esi, 24
    call    eye_of_ender_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_e_dem]
    call    t16l_chk
    lea     rdi, [rip + s16l_buf]
    mov     esi, 24
    call    eye_of_ender_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_e_de]
    call    t16l_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    eye_of_ender_equals
    LCHK    n_e_deeq, 1
    lea     rdi, [rip + s16l_buf2]
    lea     rsi, [rip + s16l_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16l_buf2 + 4], 1001
    lea     rdi, [rip + s16l_buf2]
    mov     esi, 24
    call    eye_of_ender_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_e_deb1]
    call    t16l_chk
    lea     rdi, [rip + s16l_buf2]
    lea     rsi, [rip + s16l_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16l_buf2 + 8], -1001
    lea     rdi, [rip + s16l_buf2]
    mov     esi, 24
    call    eye_of_ender_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_e_deb2]
    call    t16l_chk
    lea     rdi, [rip + s16l_buf2]
    lea     rsi, [rip + s16l_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16l_buf2 + 16], 81
    lea     rdi, [rip + s16l_buf2]
    mov     esi, 24
    call    eye_of_ender_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_e_deb3]
    call    t16l_chk
    mov     rdi, rbx
    call    eye_of_ender_clear
    mov     rdi, rbx
    call    eye_of_ender_get_x
    LCHK    n_e_clr, 0
    mov     rdi, rbx
    call    eye_of_ender_get_age
    LCHK    n_e_clr, 0

# ============================== end_gateway ================================
    mov     edi, -1001
    xor     esi, esi
    xor     edx, edx
    call    end_gateway_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_g_crx]
    call    t16l_chk
    mov     edi, 1
    mov     esi, 1001
    xor     edx, edx
    call    end_gateway_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_g_cry]
    call    t16l_chk
    xor     edi, edi
    mov     esi, 2
    mov     edx, -1001
    call    end_gateway_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_g_crz]
    call    t16l_chk
    mov     edi, 10
    mov     esi, 20
    mov     edx, 30
    call    end_gateway_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_g_cre]
    call    t16l_chk
    mov     rdi, rbx
    call    end_gateway_get_x
    LCHK    n_g_x, 10
    mov     rdi, rbx
    call    end_gateway_get_y
    LCHK    n_g_y, 20
    mov     rdi, rbx
    call    end_gateway_get_z
    LCHK    n_g_z, 30
    mov     rdi, rbx
    call    end_gateway_get_age
    LCHK    n_g_age0, 0
    mov     rdi, rbx
    call    end_gateway_is_expired
    LCHK    n_g_exp0, 0
    mov     r14d, 198
.Lg_loop:
    mov     rdi, rbx
    call    end_gateway_tick
    dec     r14d
    jnz     .Lg_loop
    LCHK    n_g_tk198, 0
    mov     rdi, rbx
    call    end_gateway_tick
    LCHK    n_g_tk199, 0
    mov     rdi, rbx
    call    end_gateway_tick
    LCHK    n_g_tk200, 1
    mov     rdi, rbx
    call    end_gateway_get_age
    LCHK    n_g_age200, 200
    mov     rdi, rbx
    call    end_gateway_is_expired
    LCHK    n_g_exp1, 1
    mov     rdi, rbx
    call    end_gateway_tick
    LCHK    n_g_tk201, 0
    mov     rdi, rbx
    call    end_gateway_get_age
    LCHK    n_g_tk201, 200
    mov     rdi, rbx
    call    end_gateway_reset
    LCHK    n_g_rs, 1
    mov     rdi, rbx
    call    end_gateway_get_age
    LCHK    n_g_rs0, 0
    xor     edi, edi
    call    end_gateway_get_x
    LCHK    n_g_gn, -1
    xor     edi, edi
    call    end_gateway_get_y
    LCHK    n_g_gn, -1
    xor     edi, edi
    call    end_gateway_get_z
    LCHK    n_g_gn, -1
    xor     edi, edi
    call    end_gateway_get_age
    LCHK    n_g_gn, -1
    xor     edi, edi
    call    end_gateway_is_expired
    LCHK    n_g_expn, 0
    xor     edi, edi
    call    end_gateway_tick
    LCHK    n_g_tkn, -1
    xor     edi, edi
    call    end_gateway_reset
    LCHK    n_g_rsn, 0
    mov     r14d, 5
.Lg_t5:
    mov     rdi, rbx
    call    end_gateway_tick
    dec     r14d
    jnz     .Lg_t5
    mov     edi, 9
    mov     esi, 9
    mov     edx, 9
    call    end_gateway_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    end_gateway_copy
    LCHK    n_g_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    end_gateway_copy
    LCHK    n_g_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    end_gateway_equals
    LCHK    n_g_eq, 1
    mov     rdi, r12
    call    end_gateway_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    end_gateway_equals
    LCHK    n_g_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    end_gateway_copy
    LCHK    n_g_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16l_buf]
    mov     edx, 24
    call    end_gateway_serialize
    LCHK    n_g_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16l_buf]
    mov     edx, 23
    call    end_gateway_serialize
    LCHK    n_g_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16l_buf]
    mov     edx, 24
    call    end_gateway_serialize
    LCHK    n_g_ser, 24
    mov     eax, dword ptr [rip + s16l_buf]
    LCHK    n_g_serm, 0x31574745
    mov     eax, dword ptr [rip + s16l_buf + 4]
    LCHK    n_g_serx, 10
    mov     eax, dword ptr [rip + s16l_buf + 8]
    LCHK    n_g_sery, 20
    mov     eax, dword ptr [rip + s16l_buf + 12]
    LCHK    n_g_serz, 30
    mov     eax, dword ptr [rip + s16l_buf + 16]
    LCHK    n_g_sera, 5
    mov     eax, dword ptr [rip + s16l_buf + 20]
    LCHK    n_g_serr, 0
    mov     edi, 10
    mov     esi, 20
    mov     edx, 30
    call    end_gateway_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    end_gateway_copy
    mov     dword ptr [r13 + 0], 1001
    mov     rdi, r13
    lea     rsi, [rip + s16l_buf2]
    mov     edx, 24
    call    end_gateway_serialize
    LCHK    n_g_serb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    end_gateway_copy
    mov     dword ptr [r13 + 8], -1001
    mov     rdi, r13
    lea     rsi, [rip + s16l_buf2]
    mov     edx, 24
    call    end_gateway_serialize
    LCHK    n_g_serb2, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    end_gateway_copy
    mov     dword ptr [r13 + 12], 201
    mov     rdi, r13
    lea     rsi, [rip + s16l_buf2]
    mov     edx, 24
    call    end_gateway_serialize
    LCHK    n_g_serb3, 0
    lea     rdi, [rip + s16l_buf]
    mov     esi, 23
    call    end_gateway_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_g_den]
    call    t16l_chk
    lea     rdi, [rip + s16l_buf2]
    lea     rsi, [rip + s16l_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16l_buf2], 0x31574746
    lea     rdi, [rip + s16l_buf2]
    mov     esi, 24
    call    end_gateway_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_g_dem]
    call    t16l_chk
    lea     rdi, [rip + s16l_buf]
    mov     esi, 24
    call    end_gateway_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_g_de]
    call    t16l_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    end_gateway_equals
    LCHK    n_g_deeq, 1
    lea     rdi, [rip + s16l_buf2]
    lea     rsi, [rip + s16l_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16l_buf2 + 4], 1001
    lea     rdi, [rip + s16l_buf2]
    mov     esi, 24
    call    end_gateway_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_g_deb1]
    call    t16l_chk
    lea     rdi, [rip + s16l_buf2]
    lea     rsi, [rip + s16l_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16l_buf2 + 12], -1001
    lea     rdi, [rip + s16l_buf2]
    mov     esi, 24
    call    end_gateway_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_g_deb2]
    call    t16l_chk
    lea     rdi, [rip + s16l_buf2]
    lea     rsi, [rip + s16l_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16l_buf2 + 16], 201
    lea     rdi, [rip + s16l_buf2]
    mov     esi, 24
    call    end_gateway_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_g_deb3]
    call    t16l_chk
    mov     rdi, rbx
    call    end_gateway_clear
    mov     rdi, rbx
    call    end_gateway_get_x
    LCHK    n_g_clr, 0
    mov     rdi, rbx
    call    end_gateway_get_age
    LCHK    n_g_clr, 0

# =============================== portal_block ==============================
    mov     edi, -1
    call    portal_block_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_crbad]
    call    t16l_chk
    mov     edi, 2
    call    portal_block_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_cr2]
    call    t16l_chk
    mov     edi, 1
    call    portal_block_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_cre]
    call    t16l_chk
    mov     rdi, rbx
    call    portal_block_get_axis
    LCHK    n_p_axis, 1
    mov     rdi, rbx
    call    portal_block_get_age
    LCHK    n_p_age0, 0
    mov     rdi, rbx
    call    portal_block_is_active
    LCHK    n_p_act1, 1
    mov     r14d, 79
.Lp_loop:
    mov     rdi, rbx
    call    portal_block_tick
    dec     r14d
    jnz     .Lp_loop
    LCHK    n_p_tk79, 0
    mov     rdi, rbx
    call    portal_block_tick
    LCHK    n_p_tk80, 1
    mov     rdi, rbx
    call    portal_block_get_age
    LCHK    n_p_age80, 80
    mov     rdi, rbx
    call    portal_block_tick
    LCHK    n_p_tk81, 0
    mov     rdi, rbx
    xor     esi, esi
    call    portal_block_set_active
    LCHK    n_p_off, 1
    mov     rdi, rbx
    call    portal_block_is_active
    LCHK    n_p_offa, 0
    mov     rdi, rbx
    call    portal_block_get_age
    LCHK    n_p_offg, 0
    mov     rdi, rbx
    xor     esi, esi
    call    portal_block_set_active
    LCHK    n_p_off2, 0
    mov     rdi, rbx
    call    portal_block_tick
    LCHK    n_p_itk, 0
    mov     rdi, rbx
    mov     esi, 1
    call    portal_block_set_active
    LCHK    n_p_on, 1
    mov     rdi, rbx
    call    portal_block_is_active
    LCHK    n_p_ona, 1
    mov     rdi, rbx
    mov     esi, 1
    call    portal_block_set_active
    LCHK    n_p_on2, 0
    mov     rdi, rbx
    mov     esi, 2
    call    portal_block_set_active
    LCHK    n_p_onb, 0
    mov     rdi, rbx
    call    portal_block_tick
    LCHK    n_p_tk1, 0
    mov     rdi, rbx
    call    portal_block_get_age
    LCHK    n_p_age1, 1
    mov     rdi, rbx
    call    portal_block_reset
    LCHK    n_p_rs, 1
    mov     rdi, rbx
    call    portal_block_get_age
    LCHK    n_p_rs0, 0
    xor     edi, edi
    call    portal_block_get_axis
    LCHK    n_p_gn, -1
    xor     edi, edi
    call    portal_block_get_age
    LCHK    n_p_gn, -1
    xor     edi, edi
    call    portal_block_is_active
    LCHK    n_p_an, 0
    xor     edi, edi
    call    portal_block_tick
    LCHK    n_p_tkn, -1
    xor     edi, edi
    xor     esi, esi
    call    portal_block_set_active
    LCHK    n_p_san, 0
    xor     edi, edi
    call    portal_block_reset
    LCHK    n_p_rsn, 0
    mov     rdi, rbx
    call    portal_block_tick
    mov     edi, 0
    call    portal_block_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    portal_block_copy
    LCHK    n_p_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    portal_block_copy
    LCHK    n_p_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    portal_block_equals
    LCHK    n_p_eq, 1
    mov     rdi, r12
    call    portal_block_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    portal_block_equals
    LCHK    n_p_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    portal_block_copy
    LCHK    n_p_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16l_buf]
    mov     edx, 24
    call    portal_block_serialize
    LCHK    n_p_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16l_buf]
    mov     edx, 23
    call    portal_block_serialize
    LCHK    n_p_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16l_buf]
    mov     edx, 24
    call    portal_block_serialize
    LCHK    n_p_ser, 24
    mov     eax, dword ptr [rip + s16l_buf]
    LCHK    n_p_serm, 0x314C4250
    mov     eax, dword ptr [rip + s16l_buf + 4]
    LCHK    n_p_sera, 1
    mov     eax, dword ptr [rip + s16l_buf + 8]
    LCHK    n_p_serag, 1
    mov     eax, dword ptr [rip + s16l_buf + 12]
    LCHK    n_p_serac, 1
    mov     eax, dword ptr [rip + s16l_buf + 16]
    LCHK    n_p_serr, 0
    mov     eax, dword ptr [rip + s16l_buf + 20]
    LCHK    n_p_serr, 0
    mov     edi, 0
    call    portal_block_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    portal_block_copy
    mov     dword ptr [r13 + 0], 2
    mov     rdi, r13
    lea     rsi, [rip + s16l_buf2]
    mov     edx, 24
    call    portal_block_serialize
    LCHK    n_p_serb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    portal_block_copy
    mov     dword ptr [r13 + 4], 81
    mov     rdi, r13
    lea     rsi, [rip + s16l_buf2]
    mov     edx, 24
    call    portal_block_serialize
    LCHK    n_p_serb2, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    portal_block_copy
    mov     dword ptr [r13 + 8], 2
    mov     rdi, r13
    lea     rsi, [rip + s16l_buf2]
    mov     edx, 24
    call    portal_block_serialize
    LCHK    n_p_serb3, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    portal_block_copy
    mov     dword ptr [r13 + 8], 0
    mov     rdi, r13
    lea     rsi, [rip + s16l_buf2]
    mov     edx, 24
    call    portal_block_serialize
    LCHK    n_p_serb4, 0
    lea     rdi, [rip + s16l_buf]
    mov     esi, 23
    call    portal_block_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_den]
    call    t16l_chk
    lea     rdi, [rip + s16l_buf2]
    lea     rsi, [rip + s16l_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16l_buf2], 0x314C4251
    lea     rdi, [rip + s16l_buf2]
    mov     esi, 24
    call    portal_block_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_dem]
    call    t16l_chk
    lea     rdi, [rip + s16l_buf]
    mov     esi, 24
    call    portal_block_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_de]
    call    t16l_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    portal_block_equals
    LCHK    n_p_deeq, 1
    lea     rdi, [rip + s16l_buf2]
    lea     rsi, [rip + s16l_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16l_buf2 + 4], 2
    lea     rdi, [rip + s16l_buf2]
    mov     esi, 24
    call    portal_block_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_deb1]
    call    t16l_chk
    lea     rdi, [rip + s16l_buf2]
    lea     rsi, [rip + s16l_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16l_buf2 + 8], 81
    lea     rdi, [rip + s16l_buf2]
    mov     esi, 24
    call    portal_block_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_deb2]
    call    t16l_chk
    lea     rdi, [rip + s16l_buf2]
    lea     rsi, [rip + s16l_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16l_buf2 + 12], 2
    lea     rdi, [rip + s16l_buf2]
    mov     esi, 24
    call    portal_block_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_deb3]
    call    t16l_chk
    lea     rdi, [rip + s16l_buf2]
    lea     rsi, [rip + s16l_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16l_buf2 + 12], 0
    lea     rdi, [rip + s16l_buf2]
    mov     esi, 24
    call    portal_block_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_p_deb4]
    call    t16l_chk
    mov     rdi, rbx
    call    portal_block_clear
    mov     rdi, rbx
    call    portal_block_get_axis
    LCHK    n_p_clr, 0
    mov     rdi, rbx
    call    portal_block_is_active
    LCHK    n_p_clr, 0

# ================================ dragon_egg ===============================
    mov     edi, 1001
    xor     esi, esi
    xor     edx, edx
    call    dragon_egg_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_d_crx]
    call    t16l_chk
    xor     edi, edi
    mov     esi, -1001
    xor     edx, edx
    call    dragon_egg_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_d_cry]
    call    t16l_chk
    xor     edi, edi
    xor     esi, esi
    mov     edx, 1001
    call    dragon_egg_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_d_crz]
    call    t16l_chk
    mov     edi, 4
    mov     esi, 5
    mov     edx, 6
    call    dragon_egg_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_d_cre]
    call    t16l_chk
    mov     rdi, rbx
    call    dragon_egg_get_x
    LCHK    n_d_x, 4
    mov     rdi, rbx
    call    dragon_egg_get_y
    LCHK    n_d_y, 5
    mov     rdi, rbx
    call    dragon_egg_get_z
    LCHK    n_d_z, 6
    mov     rdi, rbx
    call    dragon_egg_get_hatch_ticks
    LCHK    n_d_t0, 0
    mov     rdi, rbx
    call    dragon_egg_is_hatching
    LCHK    n_d_ih0, 0
    mov     rdi, rbx
    call    dragon_egg_is_hatched
    LCHK    n_d_ihd0, 0
    mov     rdi, rbx
    call    dragon_egg_start_hatch
    LCHK    n_d_st, 1
    mov     rdi, rbx
    call    dragon_egg_get_hatch_ticks
    LCHK    n_d_t1, 1
    mov     rdi, rbx
    call    dragon_egg_is_hatching
    LCHK    n_d_ih1, 1
    mov     rdi, rbx
    call    dragon_egg_start_hatch
    LCHK    n_d_st2, 0
    mov     r14d, 238
.Ld_loop:
    mov     rdi, rbx
    call    dragon_egg_tick_hatch
    dec     r14d
    jnz     .Ld_loop
    LCHK    n_d_tk238, 0
    mov     rdi, rbx
    call    dragon_egg_get_hatch_ticks
    LCHK    n_d_t239, 239
    mov     rdi, rbx
    call    dragon_egg_tick_hatch
    LCHK    n_d_tk240, 1
    mov     rdi, rbx
    call    dragon_egg_get_hatch_ticks
    LCHK    n_d_t240, 240
    mov     rdi, rbx
    call    dragon_egg_is_hatched
    LCHK    n_d_ihd1, 1
    mov     rdi, rbx
    call    dragon_egg_is_hatching
    LCHK    n_d_ih240, 0
    mov     rdi, rbx
    call    dragon_egg_tick_hatch
    LCHK    n_d_tk241, 0
    mov     rdi, rbx
    call    dragon_egg_get_hatch_ticks
    LCHK    n_d_t240b, 240
    mov     rdi, rbx
    call    dragon_egg_reset
    LCHK    n_d_rs, 1
    mov     rdi, rbx
    call    dragon_egg_get_hatch_ticks
    LCHK    n_d_rs0, 0
    xor     edi, edi
    call    dragon_egg_get_x
    LCHK    n_d_gn, -1
    xor     edi, edi
    call    dragon_egg_get_y
    LCHK    n_d_gn, -1
    xor     edi, edi
    call    dragon_egg_get_z
    LCHK    n_d_gn, -1
    xor     edi, edi
    call    dragon_egg_get_hatch_ticks
    LCHK    n_d_gn, -1
    xor     edi, edi
    call    dragon_egg_is_hatching
    LCHK    n_d_ihn, 0
    xor     edi, edi
    call    dragon_egg_is_hatched
    LCHK    n_d_ihn, 0
    xor     edi, edi
    call    dragon_egg_start_hatch
    LCHK    n_d_shn, 0
    xor     edi, edi
    call    dragon_egg_tick_hatch
    LCHK    n_d_tkn, -1
    xor     edi, edi
    call    dragon_egg_reset
    LCHK    n_d_rsn, 0
    # state ticks10
    mov     rdi, rbx
    call    dragon_egg_start_hatch
    mov     r14d, 9
.Ld_t9:
    mov     rdi, rbx
    call    dragon_egg_tick_hatch
    dec     r14d
    jnz     .Ld_t9
    mov     edi, 9
    mov     esi, 9
    mov     edx, 9
    call    dragon_egg_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    dragon_egg_copy
    LCHK    n_d_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    dragon_egg_copy
    LCHK    n_d_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    dragon_egg_equals
    LCHK    n_d_eq, 1
    mov     rdi, r12
    call    dragon_egg_tick_hatch
    mov     rdi, r12
    mov     rsi, rbx
    call    dragon_egg_equals
    LCHK    n_d_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    dragon_egg_copy
    LCHK    n_d_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16l_buf]
    mov     edx, 24
    call    dragon_egg_serialize
    LCHK    n_d_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16l_buf]
    mov     edx, 23
    call    dragon_egg_serialize
    LCHK    n_d_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16l_buf]
    mov     edx, 24
    call    dragon_egg_serialize
    LCHK    n_d_ser, 24
    mov     eax, dword ptr [rip + s16l_buf]
    LCHK    n_d_serm, 0x31454744
    mov     eax, dword ptr [rip + s16l_buf + 4]
    LCHK    n_d_serx, 4
    mov     eax, dword ptr [rip + s16l_buf + 8]
    LCHK    n_d_sery, 5
    mov     eax, dword ptr [rip + s16l_buf + 12]
    LCHK    n_d_serz, 6
    mov     eax, dword ptr [rip + s16l_buf + 16]
    LCHK    n_d_sert, 10
    mov     eax, dword ptr [rip + s16l_buf + 20]
    LCHK    n_d_serr, 0
    mov     edi, 4
    mov     esi, 5
    mov     edx, 6
    call    dragon_egg_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    dragon_egg_copy
    mov     dword ptr [r13 + 0], 1001
    mov     rdi, r13
    lea     rsi, [rip + s16l_buf2]
    mov     edx, 24
    call    dragon_egg_serialize
    LCHK    n_d_serb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    dragon_egg_copy
    mov     dword ptr [r13 + 4], -1001
    mov     rdi, r13
    lea     rsi, [rip + s16l_buf2]
    mov     edx, 24
    call    dragon_egg_serialize
    LCHK    n_d_serb2, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    dragon_egg_copy
    mov     dword ptr [r13 + 12], 241
    mov     rdi, r13
    lea     rsi, [rip + s16l_buf2]
    mov     edx, 24
    call    dragon_egg_serialize
    LCHK    n_d_serb3, 0
    lea     rdi, [rip + s16l_buf]
    mov     esi, 23
    call    dragon_egg_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_d_den]
    call    t16l_chk
    lea     rdi, [rip + s16l_buf2]
    lea     rsi, [rip + s16l_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16l_buf2], 0x31454745
    lea     rdi, [rip + s16l_buf2]
    mov     esi, 24
    call    dragon_egg_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_d_dem]
    call    t16l_chk
    lea     rdi, [rip + s16l_buf]
    mov     esi, 24
    call    dragon_egg_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_d_de]
    call    t16l_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    dragon_egg_equals
    LCHK    n_d_deeq, 1
    lea     rdi, [rip + s16l_buf2]
    lea     rsi, [rip + s16l_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16l_buf2 + 4], 1001
    lea     rdi, [rip + s16l_buf2]
    mov     esi, 24
    call    dragon_egg_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_d_deb1]
    call    t16l_chk
    lea     rdi, [rip + s16l_buf2]
    lea     rsi, [rip + s16l_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16l_buf2 + 8], -1001
    lea     rdi, [rip + s16l_buf2]
    mov     esi, 24
    call    dragon_egg_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_d_deb2]
    call    t16l_chk
    lea     rdi, [rip + s16l_buf2]
    lea     rsi, [rip + s16l_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16l_buf2 + 16], 241
    lea     rdi, [rip + s16l_buf2]
    mov     esi, 24
    call    dragon_egg_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_d_deb3]
    call    t16l_chk
    mov     rdi, rbx
    call    dragon_egg_clear
    mov     rdi, rbx
    call    dragon_egg_get_x
    LCHK    n_d_clr, 0
    mov     rdi, rbx
    call    dragon_egg_get_hatch_ticks
    LCHK    n_d_clr, 0

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
