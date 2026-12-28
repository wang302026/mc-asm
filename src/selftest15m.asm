.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 13 selftests: particle system
# ---------------------------------------------------------------------------

.section .bss
.align 16
s15m_buf:  .skip 2304
s15m_buf2: .skip 2304

.section .rodata
.align 8
m_vA: .double 1.0, 2.0, 3.0, 0.5, 1.0, -0.5
m_vB: .double 0.0, 10.0, 0.0, 0.0, 0.0, 0.0
m_vC: .double -1.0, 0.0, 1.0, 1.0, 0.0, 1.0
m_vD: .double 0.0, 5.0, 0.0, 0.0, 0.0, 0.0
m_vE: .double 0.0, 0.0, 0.0, 0.0, 0.0, 0.0
m_vP: .double 1.25, -2.5, 3.75, 0.25, 0.0, -0.75
m_vQ: .double 4.0, 5.0, 6.0, 0.0, 0.5, 0.0
m_vNaN: .double 0.0, 5.0, 0.0, 0.0, 0.0, 0.0

.align 8
m_d_half:  .double 0.5
m_d_025:   .double 0.25
m_d_125:   .double 1.25
m_d_m25:   .double -2.5
m_d_375:   .double 3.75
m_d_m075:  .double -0.75
m_d_nan:   .quad 0x7FF8000000000000
m_d_15:    .double 1.5
m_d_25:    .double 2.5
m_d_85:    .double 8.5
m_d_m15:   .double -1.5
m_d_9:     .double 9.5
m_d_m05:   .double -0.5
m_d_m1:    .double -1.0
m_d_2:     .double 2.0
m_d_m3:    .double -3.0
m_d_4:     .double 4.0
m_d_8:     .double 8.0
m_d_m225:  .double -22.5
m_d_10:    .double 10.0
m_d_m45:   .double -4.5
m_d_475:   .double 4.75
m_d_m025:  .double -0.25
m_d_5:     .double 5.0
m_d_1:     .double 1.0
m_d_3:     .double 3.0

n_m_cre:   .asciz "part.create.nonnull"
n_m_cnt0:  .asciz "part.create.count0"
n_m_at0:   .asciz "part.create.at0_null"
n_m_nullat:.asciz "part.null.at_null"
n_m_nullct:.asciz "part.null.count_m1"
n_m_nullsp:.asciz "part.null.spawn_m1"
n_m_nulltk:.asciz "part.null.tick0"

n_m_spa:   .asciz "part.spawn.A_idx0"
n_m_spb:   .asciz "part.spawn.B_idx1"
n_m_spc:   .asciz "part.spawn.C_idx2"
n_m_cnt3:  .asciz "part.spawn.count3"
n_m_ax:    .asciz "part.spawn.A_x1"
n_m_avy:   .asciz "part.spawn.A_vy1"
n_m_Alife: .asciz "part.spawn.A_life2"
n_m_Atype: .asciz "part.spawn.A_type1"
n_m_Aage:  .asciz "part.spawn.A_age0"
n_m_Aflag: .asciz "part.spawn.A_flags0"
n_m_badtyp1:.asciz "part.spawn.type16_reject"
n_m_badtyp2:.asciz "part.spawn.type_neg_reject"
n_m_badlife0:.asciz "part.spawn.life0_reject"
n_m_badlifeh:.asciz "part.spawn.life72001_reject"
n_m_badnanx:.asciz "part.spawn.nan_x_reject"
n_m_badnanyv:.asciz "part.spawn.nan_vy_reject"
n_m_cnt3b: .asciz "part.spawn.count3_after_invalid"

n_m_t1r:   .asciz "part.tick1.removed0"
n_m_t1cnt: .asciz "part.tick1.count3"
n_m_t1x:   .asciz "part.tick1.A_x1_5"
n_m_t1y:   .asciz "part.tick1.A_y2_5"
n_m_t1z:   .asciz "part.tick1.A_z2_5"
n_m_t1vx:  .asciz "part.tick1.A_vx0_5"
n_m_t1vy:  .asciz "part.tick1.A_vy0_5"
n_m_t1vz:  .asciz "part.tick1.A_vz_m0_5"
n_m_t1age: .asciz "part.tick1.A_age1"
n_m_t1by:  .asciz "part.tick1.B_y9_5"
n_m_t1bvy: .asciz "part.tick1.B_vy_m0_5"
n_m_t1cx:  .asciz "part.tick1.C_x0"
n_m_t1cy:  .asciz "part.tick1.C_y_m0_5"
n_m_t1cz:  .asciz "part.tick1.C_z2"
n_m_t1cvy: .asciz "part.tick1.C_vy_m0_5"

n_m_t2r:   .asciz "part.tick2.removed1"
n_m_t2cnt: .asciz "part.tick2.count2"
n_m_t2by:  .asciz "part.tick2.B_now0_y8_5"
n_m_t2bvy: .asciz "part.tick2.B_vy_m1"
n_m_t2bage:.asciz "part.tick2.B_age2"
n_m_t2blife:.asciz "part.tick2.B_life3"
n_m_t2btype:.asciz "part.tick2.B_type2"
n_m_t2cx:  .asciz "part.tick2.C_now1_x1"
n_m_t2cy:  .asciz "part.tick2.C_y_m1_5"
n_m_t2cz:  .asciz "part.tick2.C_z3"
n_m_t2cage:.asciz "part.tick2.C_age2"
n_m_t2clife:.asciz "part.tick2.C_life10"
n_m_t2ctype:.asciz "part.tick2.C_type3"

n_m_t3r:   .asciz "part.tick3.removed1"
n_m_t3cnt: .asciz "part.tick3.count1"
n_m_t3x:   .asciz "part.tick3.C_x2"
n_m_t3y:   .asciz "part.tick3.C_y_m3"
n_m_t3z:   .asciz "part.tick3.C_z4"
n_m_t3vy:  .asciz "part.tick3.C_vy_m1_5"
n_m_t3age: .asciz "part.tick3.C_age3"

n_m_t9cnt: .asciz "part.tick9.count1"
n_m_t9x:   .asciz "part.tick9.C_x8"
n_m_t9y:   .asciz "part.tick9.C_y_m22_5"
n_m_t9z:   .asciz "part.tick9.C_z10"
n_m_t9vy:  .asciz "part.tick9.C_vy_m4_5"
n_m_t9age: .asciz "part.tick9.C_age9"
n_m_t9life:.asciz "part.tick9.C_life10"
n_m_t10r:  .asciz "part.tick10.removed1"
n_m_t10cnt:.asciz "part.tick10.count0"
n_m_t10at: .asciz "part.tick10.at0_null"

n_m_nansp: .asciz "part.gravity.spawn_D_idx0"
n_m_nantr: .asciz "part.gravity.nan_tick_removed0"
n_m_nanct: .asciz "part.gravity.nan_count1"
n_m_nany:  .asciz "part.gravity.nan_y_kept5"
n_m_nanag: .asciz "part.gravity.nan_age1"
n_m_qtr:   .asciz "part.gravity.q_tick_removed0"
n_m_qy:    .asciz "part.gravity.q_y4_75"
n_m_qvy:   .asciz "part.gravity.q_vy_m0_25"
n_m_qage:  .asciz "part.gravity.q_age2"

n_m_clr:   .asciz "part.clear.count0"
n_m_clrat: .asciz "part.clear.at0_null"

n_m_e0:    .asciz "part.remove.prep_e0_idx0"
n_m_e1:    .asciz "part.remove.prep_e1_idx1"
n_m_e2:    .asciz "part.remove.prep_e2_idx2"
n_m_e3:    .asciz "part.remove.prep_e3_idx3"
n_m_rm1:   .asciz "part.remove.idx1_ret1"
n_m_rmcnt: .asciz "part.remove.count3"
n_m_rm0t:  .asciz "part.remove.slot0_type10"
n_m_rm1t:  .asciz "part.remove.slot1_swapped_type13"
n_m_rm2t:  .asciz "part.remove.slot2_type12"
n_m_rmbad: .asciz "part.remove.idx3_reject"
n_m_rmneg: .asciz "part.remove.idxneg_reject"
n_m_rmnull:.asciz "part.remove.null_reject"

n_m_pp:    .asciz "part.ser.prep_P_idx0"
n_m_pq:    .asciz "part.ser.prep_Q_idx1"
n_m_ser:   .asciz "part.ser.len136"
n_m_mag:   .asciz "part.ser.magic"
n_m_cap:   .asciz "part.ser.cap135_reject"
n_m_snull: .asciz "part.ser.null_sys_reject"
n_m_onull: .asciz "part.ser.null_out_reject"
n_m_de:    .asciz "part.deser.ok"
n_m_decnt: .asciz "part.deser.count2"
n_m_de0x:  .asciz "part.deser.P_x1_25"
n_m_de0y:  .asciz "part.deser.P_y_m2_5"
n_m_de0z:  .asciz "part.deser.P_z3_75"
n_m_de0vx: .asciz "part.deser.P_vx0_25"
n_m_de0vy: .asciz "part.deser.P_vy0"
n_m_de0vz: .asciz "part.deser.P_vz_m0_75"
n_m_de0life:.asciz "part.deser.P_life100"
n_m_de0type:.asciz "part.deser.P_type7"
n_m_de0age:.asciz "part.deser.P_age0"
n_m_de1y:  .asciz "part.deser.Q_y5"
n_m_de1vy: .asciz "part.deser.Q_vy0_5"
n_m_de1life:.asciz "part.deser.Q_life200"
n_m_de1type:.asciz "part.deser.Q_type9"

n_m_delen: .asciz "part.deser.len7_reject"
n_m_demag: .asciz "part.deser.bad_magic_reject"
n_m_decnt33:.asciz "part.deser.count33_reject"
n_m_detrunc:.asciz "part.deser.truncated_reject"
n_m_detyp: .asciz "part.deser.type16_reject"
n_m_delife0:.asciz "part.deser.life0_reject"
n_m_delifeh:.asciz "part.deser.life72001_reject"
n_m_deage: .asciz "part.deser.age_gt_life_reject"
n_m_denanx:.asciz "part.deser.nan_x_reject"
n_m_denanvz:.asciz "part.deser.nan_vz_reject"
n_m_de0ok: .asciz "part.deser.count0_ok"
n_m_de0cnt:.asciz "part.deser.count0_count"

.section .text

.type t15m_spawn, @function
# rdi=sys, esi=type, edx=lifetime, rcx=vec6 ptr -> idx
t15m_spawn:
    movsd   xmm0, qword ptr [rcx + 0]
    movsd   xmm1, qword ptr [rcx + 8]
    movsd   xmm2, qword ptr [rcx + 16]
    movsd   xmm3, qword ptr [rcx + 24]
    movsd   xmm4, qword ptr [rcx + 32]
    movsd   xmm5, qword ptr [rcx + 40]
    jmp     particle_spawn

.type t15m_tick, @function
# rdi=sys, xmm0=gravity -> removed
t15m_tick:
    jmp     particle_tick

# rdi=sys, esi=idx, edx=offset, rcx=expected qword, r8=name
.type t15m_chk, @function
t15m_chk:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r12d, edx
    mov     r13, rcx
    mov     r14, r8
    call    particle_at
    mov     rdi, qword ptr [rax + r12]
    mov     rsi, r13
    mov     rdx, r14
    call    rt_check_eq
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# rdi=sys, esi=idx, edx=offset (32-bit field), ecx=expected dword, r8=name
.type t15m_chk32, @function
t15m_chk32:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r12d, edx
    mov     r13d, ecx
    mov     r14, r8
    call    particle_at
    mov     edi, dword ptr [rax + r12]
    mov     esi, r13d
    mov     rdx, r14
    call    rt_check_eq
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# rdi=sys, esi=expected count, rdx=name
.type t15m_cnt, @function
t15m_cnt:
    push    rbx
    push    r12
    mov     rbx, rsi
    mov     r12, rdx
    call    particle_count
    mov     edi, eax
    mov     esi, ebx
    mov     rdx, r12
    call    rt_check_eq
    pop     r12
    pop     rbx
    ret

# rdi=sys, esi=expected removed, rdx=name, rcx=gravity bits? use xmm0 set by caller
# This helper preserves xmm0 while fetching expected; arguments: rdi=sys, esi=expected, rdx=name
.type t15m_tickchk, @function
t15m_tickchk:
    push    rbx
    push    r12
    mov     ebx, esi
    mov     r12, rdx
    call    particle_tick
    mov     edi, eax
    mov     esi, ebx
    mov     rdx, r12
    call    rt_check_eq
    pop     r12
    pop     rbx
    ret

# copy s15m_buf -> buf2 (136 bytes)
.type t15m_reset_buf2, @function
t15m_reset_buf2:
    lea     rdi, [rip + s15m_buf2]
    lea     rsi, [rip + s15m_buf]
    mov     edx, 136
    call    rt_memcpy
    ret

# validate buf2 invalid -> NULL
.type t15m_de_bad, @function
# rdi=len (rsi), rdx=name
t15m_de_bad:
    push    rbx
    mov     rbx, rdx
    # rdi contains len from caller? expect rdi=len
    lea     rsi, [rip + s15m_buf2]
    xchg    rdi, rsi                  # rdi=buf2, rsi=len
    call    particle_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    mov     rdx, rbx
    call    rt_check_eq
    pop     rbx
    ret

.global selftest15m_main
.type selftest15m_main, @function
selftest15m_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    sub     rsp, 16

    call    particle_system_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_m_cre]
    call    rt_check_eq
    mov     rdi, rbx
    call    particle_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_m_cnt0]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    particle_at
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_m_at0]
    call    rt_check_eq
    xor     edi, edi
    xor     esi, esi
    call    particle_at
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_m_nullat]
    call    rt_check_eq
    xor     edi, edi
    call    particle_count
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_m_nullct]
    call    rt_check_eq
    xor     edi, edi
    mov     esi, 1
    mov     edx, 5
    lea     rcx, [rip + m_vA]
    call    t15m_spawn
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_m_nullsp]
    call    rt_check_eq
    xor     edi, edi
    pxor    xmm0, xmm0
    call    particle_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_m_nulltk]
    call    rt_check_eq

    # spawn A B C
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 2
    lea     rcx, [rip + m_vA]
    call    t15m_spawn
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_m_spa]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 3
    lea     rcx, [rip + m_vB]
    call    t15m_spawn
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_m_spb]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 10
    lea     rcx, [rip + m_vC]
    call    t15m_spawn
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_m_spc]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    lea     rdx, [rip + n_m_cnt3]
    call    t15m_cnt
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    mov     rcx, qword ptr [rip + m_vA]
    lea     r8, [rip + n_m_ax]
    call    t15m_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 32
    mov     rcx, qword ptr [rip + m_vA + 32]
    lea     r8, [rip + n_m_avy]
    call    t15m_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 52
    mov     rcx, 2
    lea     r8, [rip + n_m_Alife]
    call    t15m_chk32
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 56
    mov     rcx, 1
    lea     r8, [rip + n_m_Atype]
    call    t15m_chk32
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 48
    xor     ecx, ecx
    lea     r8, [rip + n_m_Aage]
    call    t15m_chk32
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 60
    xor     ecx, ecx
    lea     r8, [rip + n_m_Aflag]
    call    t15m_chk32

    # invalid spawns
    mov     rdi, rbx
    mov     esi, 16
    mov     edx, 5
    lea     rcx, [rip + m_vE]
    call    t15m_spawn
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_m_badtyp1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, -1
    mov     edx, 5
    lea     rcx, [rip + m_vE]
    call    t15m_spawn
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_m_badtyp2]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    xor     edx, edx
    lea     rcx, [rip + m_vE]
    call    t15m_spawn
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_m_badlife0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 72001
    lea     rcx, [rip + m_vE]
    call    t15m_spawn
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_m_badlifeh]
    call    rt_check_eq
    # NaN x
    lea     rcx, [rip + m_vE]
    mov     rax, 0x7FF8000000000000
    mov     qword ptr [rip + s15m_buf], rax
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 5
    lea     rcx, [rip + s15m_buf]
    call    t15m_spawn
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_m_badnanx]
    call    rt_check_eq
    # NaN vy
    lea     rdi, [rip + s15m_buf]
    lea     rsi, [rip + m_vE]
    mov     edx, 48
    call    rt_memcpy
    mov     rax, 0x7FF8000000000000
    mov     qword ptr [rip + s15m_buf + 32], rax
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 5
    lea     rcx, [rip + s15m_buf]
    call    t15m_spawn
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_m_badnanyv]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    lea     rdx, [rip + n_m_cnt3b]
    call    t15m_cnt

    # tick 1
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rip + m_d_half]
    mov     esi, 0
    lea     rdx, [rip + n_m_t1r]
    call    t15m_tickchk
    mov     rdi, rbx
    mov     esi, 3
    lea     rdx, [rip + n_m_t1cnt]
    call    t15m_cnt
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    mov     rcx, qword ptr [rip + m_d_15]
    lea     r8, [rip + n_m_t1x]
    call    t15m_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 8
    mov     rcx, qword ptr [rip + m_d_25]
    lea     r8, [rip + n_m_t1y]
    call    t15m_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 16
    mov     rcx, qword ptr [rip + m_d_25]
    lea     r8, [rip + n_m_t1z]
    call    t15m_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 24
    mov     rcx, qword ptr [rip + m_d_half]
    lea     r8, [rip + n_m_t1vx]
    call    t15m_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 32
    mov     rcx, qword ptr [rip + m_d_half]
    lea     r8, [rip + n_m_t1vy]
    call    t15m_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 40
    mov     rcx, qword ptr [rip + m_d_m05]
    lea     r8, [rip + n_m_t1vz]
    call    t15m_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 48
    mov     rcx, 1
    lea     r8, [rip + n_m_t1age]
    call    t15m_chk32
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 8
    mov     rcx, qword ptr [rip + m_d_9]
    lea     r8, [rip + n_m_t1by]
    call    t15m_chk
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 32
    mov     rcx, qword ptr [rip + m_d_m05]
    lea     r8, [rip + n_m_t1bvy]
    call    t15m_chk
    mov     rdi, rbx
    mov     esi, 2
    xor     edx, edx
    xor     ecx, ecx
    lea     r8, [rip + n_m_t1cx]
    call    t15m_chk
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 8
    mov     rcx, qword ptr [rip + m_d_m05]
    lea     r8, [rip + n_m_t1cy]
    call    t15m_chk
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 16
    mov     rcx, qword ptr [rip + m_d_2]
    lea     r8, [rip + n_m_t1cz]
    call    t15m_chk
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 32
    mov     rcx, qword ptr [rip + m_d_m05]
    lea     r8, [rip + n_m_t1cvy]
    call    t15m_chk

    # tick 2 -> A removed, B at 0, C at 1
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rip + m_d_half]
    mov     esi, 1
    lea     rdx, [rip + n_m_t2r]
    call    t15m_tickchk
    mov     rdi, rbx
    mov     esi, 2
    lea     rdx, [rip + n_m_t2cnt]
    call    t15m_cnt
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 8
    mov     rcx, qword ptr [rip + m_d_85]
    lea     r8, [rip + n_m_t2by]
    call    t15m_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 32
    mov     rcx, qword ptr [rip + m_d_m1]
    lea     r8, [rip + n_m_t2bvy]
    call    t15m_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 48
    mov     rcx, 2
    lea     r8, [rip + n_m_t2bage]
    call    t15m_chk32
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 52
    mov     rcx, 3
    lea     r8, [rip + n_m_t2blife]
    call    t15m_chk32
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 56
    mov     rcx, 2
    lea     r8, [rip + n_m_t2btype]
    call    t15m_chk32
    mov     rdi, rbx
    mov     esi, 1
    xor     edx, edx
    mov     rcx, qword ptr [rip + m_d_1]
    lea     r8, [rip + n_m_t2cx]
    call    t15m_chk
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 8
    mov     rcx, qword ptr [rip + m_d_m15]
    lea     r8, [rip + n_m_t2cy]
    call    t15m_chk
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 16
    mov     rcx, qword ptr [rip + m_d_3]
    lea     r8, [rip + n_m_t2cz]
    call    t15m_chk
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 48
    mov     rcx, 2
    lea     r8, [rip + n_m_t2cage]
    call    t15m_chk32
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 52
    mov     rcx, 10
    lea     r8, [rip + n_m_t2clife]
    call    t15m_chk32
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 56
    mov     rcx, 3
    lea     r8, [rip + n_m_t2ctype]
    call    t15m_chk32

    # tick 3 -> B removed, C at 0
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rip + m_d_half]
    mov     esi, 1
    lea     rdx, [rip + n_m_t3r]
    call    t15m_tickchk
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_m_t3cnt]
    call    t15m_cnt
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    mov     rcx, qword ptr [rip + m_d_2]
    lea     r8, [rip + n_m_t3x]
    call    t15m_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 8
    mov     rcx, qword ptr [rip + m_d_m3]
    lea     r8, [rip + n_m_t3y]
    call    t15m_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 16
    mov     rcx, qword ptr [rip + m_d_4]
    lea     r8, [rip + n_m_t3z]
    call    t15m_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 32
    mov     rcx, qword ptr [rip + m_d_m15]
    lea     r8, [rip + n_m_t3vy]
    call    t15m_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 48
    mov     rcx, 3
    lea     r8, [rip + n_m_t3age]
    call    t15m_chk32

    # ticks 4..9 (6 ticks)
    mov     rbp, 6
.Lm_loop_4_9:
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rip + m_d_half]
    xor     esi, esi
    lea     rdx, [rip + n_m_t9cnt]
    call    t15m_tickchk
    dec     rbp
    jnz     .Lm_loop_4_9
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_m_t9cnt]
    call    t15m_cnt
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    mov     rcx, qword ptr [rip + m_d_8]
    lea     r8, [rip + n_m_t9x]
    call    t15m_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 8
    mov     rcx, qword ptr [rip + m_d_m225]
    lea     r8, [rip + n_m_t9y]
    call    t15m_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 16
    mov     rcx, qword ptr [rip + m_d_10]
    lea     r8, [rip + n_m_t9z]
    call    t15m_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 32
    mov     rcx, qword ptr [rip + m_d_m45]
    lea     r8, [rip + n_m_t9vy]
    call    t15m_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 48
    mov     rcx, 9
    lea     r8, [rip + n_m_t9age]
    call    t15m_chk32
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 52
    mov     rcx, 10
    lea     r8, [rip + n_m_t9life]
    call    t15m_chk32
    # tick 10 -> C removed
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rip + m_d_half]
    mov     esi, 1
    lea     rdx, [rip + n_m_t10r]
    call    t15m_tickchk
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_m_t10cnt]
    call    t15m_cnt
    mov     rdi, rbx
    xor     esi, esi
    call    particle_at
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_m_t10at]
    call    rt_check_eq

    # NaN gravity then 0.25
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 5
    lea     rcx, [rip + m_vD]
    call    t15m_spawn
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_m_nansp]
    call    rt_check_eq
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rip + m_d_nan]
    xor     esi, esi
    lea     rdx, [rip + n_m_nantr]
    call    t15m_tickchk
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_m_nanct]
    call    t15m_cnt
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 8
    mov     rcx, qword ptr [rip + m_d_5]
    lea     r8, [rip + n_m_nany]
    call    t15m_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 48
    mov     rcx, 1
    lea     r8, [rip + n_m_nanag]
    call    t15m_chk32
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rip + m_d_025]
    xor     esi, esi
    lea     rdx, [rip + n_m_qtr]
    call    t15m_tickchk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 8
    mov     rcx, qword ptr [rip + m_d_475]
    lea     r8, [rip + n_m_qy]
    call    t15m_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 32
    mov     rcx, qword ptr [rip + m_d_m025]
    lea     r8, [rip + n_m_qvy]
    call    t15m_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 48
    mov     rcx, 2
    lea     r8, [rip + n_m_qage]
    call    t15m_chk32

    mov     rdi, rbx
    call    particle_clear
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_m_clr]
    call    t15m_cnt
    mov     rdi, rbx
    xor     esi, esi
    call    particle_at
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_m_clrat]
    call    rt_check_eq

    # remove_at
    mov     rdi, rbx
    mov     esi, 10
    mov     edx, 10
    lea     rcx, [rip + m_vE]
    call    t15m_spawn
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_m_e0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 11
    mov     edx, 10
    lea     rcx, [rip + m_vE]
    add     rcx, 8
    call    t15m_spawn
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_m_e1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 12
    mov     edx, 10
    lea     rcx, [rip + m_vE]
    add     rcx, 16
    call    t15m_spawn
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_m_e2]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 13
    mov     edx, 10
    lea     rcx, [rip + m_vE]
    add     rcx, 24
    call    t15m_spawn
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_m_e3]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    particle_remove_at
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_m_rm1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    lea     rdx, [rip + n_m_rmcnt]
    call    t15m_cnt
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 56
    mov     rcx, 10
    lea     r8, [rip + n_m_rm0t]
    call    t15m_chk32
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 56
    mov     rcx, 13
    lea     r8, [rip + n_m_rm1t]
    call    t15m_chk32
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 56
    mov     rcx, 12
    lea     r8, [rip + n_m_rm2t]
    call    t15m_chk32
    mov     rdi, rbx
    mov     esi, 3
    call    particle_remove_at
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_m_rmbad]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, -1
    call    particle_remove_at
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_m_rmneg]
    call    rt_check_eq
    xor     edi, edi
    xor     esi, esi
    call    particle_remove_at
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_m_rmnull]
    call    rt_check_eq
    mov     rdi, rbx
    call    particle_clear

    # serialize / deserialize
    mov     rdi, rbx
    mov     esi, 7
    mov     edx, 100
    lea     rcx, [rip + m_vP]
    call    t15m_spawn
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_m_pp]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 9
    mov     edx, 200
    lea     rcx, [rip + m_vQ]
    call    t15m_spawn
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_m_pq]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + s15m_buf]
    mov     edx, 136
    call    particle_serialize
    mov     edi, eax
    mov     esi, 136
    lea     rdx, [rip + n_m_ser]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15m_buf]
    mov     esi, 0x31545250
    lea     rdx, [rip + n_m_mag]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + s15m_buf]
    mov     edx, 135
    call    particle_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_m_cap]
    call    rt_check_eq
    xor     edi, edi
    lea     rsi, [rip + s15m_buf]
    mov     edx, 136
    call    particle_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_m_snull]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 136
    call    particle_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_m_onull]
    call    rt_check_eq

    lea     rdi, [rip + s15m_buf]
    mov     esi, 136
    call    particle_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_m_de]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 2
    lea     rdx, [rip + n_m_decnt]
    call    t15m_cnt
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    mov     rcx, qword ptr [rip + m_d_125]
    lea     r8, [rip + n_m_de0x]
    call    t15m_chk
    mov     rdi, r12
    xor     esi, esi
    mov     edx, 8
    mov     rcx, qword ptr [rip + m_d_m25]
    lea     r8, [rip + n_m_de0y]
    call    t15m_chk
    mov     rdi, r12
    xor     esi, esi
    mov     edx, 16
    mov     rcx, qword ptr [rip + m_d_375]
    lea     r8, [rip + n_m_de0z]
    call    t15m_chk
    mov     rdi, r12
    xor     esi, esi
    mov     edx, 24
    mov     rcx, qword ptr [rip + m_d_025]
    lea     r8, [rip + n_m_de0vx]
    call    t15m_chk
    mov     rdi, r12
    xor     esi, esi
    mov     edx, 32
    xor     ecx, ecx
    lea     r8, [rip + n_m_de0vy]
    call    t15m_chk
    mov     rdi, r12
    xor     esi, esi
    mov     edx, 40
    mov     rcx, qword ptr [rip + m_d_m075]
    lea     r8, [rip + n_m_de0vz]
    call    t15m_chk
    mov     rdi, r12
    xor     esi, esi
    mov     edx, 52
    mov     rcx, 100
    lea     r8, [rip + n_m_de0life]
    call    t15m_chk32
    mov     rdi, r12
    xor     esi, esi
    mov     edx, 56
    mov     rcx, 7
    lea     r8, [rip + n_m_de0type]
    call    t15m_chk32
    mov     rdi, r12
    xor     esi, esi
    mov     edx, 48
    xor     ecx, ecx
    lea     r8, [rip + n_m_de0age]
    call    t15m_chk32
    mov     rdi, r12
    mov     esi, 1
    mov     edx, 8
    mov     rcx, qword ptr [rip + m_d_5]
    lea     r8, [rip + n_m_de1y]
    call    t15m_chk
    mov     rdi, r12
    mov     esi, 1
    mov     edx, 32
    mov     rcx, qword ptr [rip + m_d_half]
    lea     r8, [rip + n_m_de1vy]
    call    t15m_chk
    mov     rdi, r12
    mov     esi, 1
    mov     edx, 52
    mov     rcx, 200
    lea     r8, [rip + n_m_de1life]
    call    t15m_chk32
    mov     rdi, r12
    mov     esi, 1
    mov     edx, 56
    mov     rcx, 9
    lea     r8, [rip + n_m_de1type]
    call    t15m_chk32

    # deserialize failures
    lea     rdi, [rip + s15m_buf]
    mov     esi, 7
    call    particle_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_m_delen]
    call    rt_check_eq
    call    t15m_reset_buf2
    mov     dword ptr [rip + s15m_buf2], 0x31545251
    mov     edi, 136
    lea     rdx, [rip + n_m_demag]
    call    t15m_de_bad
    call    t15m_reset_buf2
    mov     dword ptr [rip + s15m_buf2 + 4], 33
    mov     edi, 136
    lea     rdx, [rip + n_m_decnt33]
    call    t15m_de_bad
    call    t15m_reset_buf2
    mov     edi, 135
    lea     rdx, [rip + n_m_detrunc]
    call    t15m_de_bad
    call    t15m_reset_buf2
    mov     dword ptr [rip + s15m_buf2 + 8 + 56], 16
    mov     edi, 136
    lea     rdx, [rip + n_m_detyp]
    call    t15m_de_bad
    call    t15m_reset_buf2
    mov     dword ptr [rip + s15m_buf2 + 8 + 52], 0
    mov     edi, 136
    lea     rdx, [rip + n_m_delife0]
    call    t15m_de_bad
    call    t15m_reset_buf2
    mov     dword ptr [rip + s15m_buf2 + 8 + 52], 72001
    mov     edi, 136
    lea     rdx, [rip + n_m_delifeh]
    call    t15m_de_bad
    call    t15m_reset_buf2
    mov     dword ptr [rip + s15m_buf2 + 8 + 48], 101
    mov     edi, 136
    lea     rdx, [rip + n_m_deage]
    call    t15m_de_bad
    call    t15m_reset_buf2
    mov     rax, 0x7FF8000000000000
    mov     qword ptr [rip + s15m_buf2 + 8 + 0], rax
    mov     edi, 136
    lea     rdx, [rip + n_m_denanx]
    call    t15m_de_bad
    call    t15m_reset_buf2
    mov     rax, 0x7FF8000000000000
    mov     qword ptr [rip + s15m_buf2 + 8 + 40], rax
    mov     edi, 136
    lea     rdx, [rip + n_m_denanvz]
    call    t15m_de_bad

    call    t15m_reset_buf2
    mov     dword ptr [rip + s15m_buf2 + 4], 0
    lea     rdi, [rip + s15m_buf2]
    mov     esi, 8
    call    particle_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_m_de0ok]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    lea     rdx, [rip + n_m_de0cnt]
    call    t15m_cnt

    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
