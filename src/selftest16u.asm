.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 16 batch U selftests:
#   guardian_beam, shulker_peek, comparator_mode, pufferfish_state
# ---------------------------------------------------------------------------

.macro U1 fn, lbl, val
    mov     rdi, r13
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16u_chk
.endm

.macro U2 fn, arg, lbl, val
    mov     rdi, r13
    mov     esi, \arg
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16u_chk
.endm

.macro U1N fn, lbl, val
    xor     edi, edi
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16u_chk
.endm

.macro U2N fn, arg, lbl, val
    xor     edi, edi
    mov     esi, \arg
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16u_chk
.endm

.macro URAW lbl, val
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16u_chk
.endm

.macro USER fn, lbl, val
    mov     rdi, r13
    lea     rsi, [rip + s16u_buf]
    mov     edx, 24
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16u_chk
.endm

.macro USERN fn, lbl, val
    xor     edi, edi
    lea     rsi, [rip + s16u_buf]
    mov     edx, 24
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16u_chk
.endm

.macro USERC fn, lbl, val
    mov     rdi, r13
    lea     rsi, [rip + s16u_buf]
    mov     edx, 23
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16u_chk
.endm

.macro UWORD lbl, off, val
    mov     eax, dword ptr [rip + s16u_buf + \off]
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16u_chk
.endm

.section .bss
.align 16
s16u_buf:  .skip 64

.section .rodata
# guardian_beam
n_gb_cre:   .asciz "guardian.create.nonnull"
n_gb_t0:    .asciz "guardian.create.target0"
n_gb_c0:    .asciz "guardian.create.charge0"
n_gb_ic0:   .asciz "guardian.create.charging0"
n_gb_st2:   .asciz "guardian.set_target.2_0"
n_gb_st1:   .asciz "guardian.set_target.1_1"
n_gb_t1:    .asciz "guardian.set_target.target1"
n_gb_sts:   .asciz "guardian.set_target.same0"
n_gb_c79:   .asciz "guardian.tick79.charge79"
n_gb_ic1:   .asciz "guardian.tick79.charging1"
n_gb_tk0:   .asciz "guardian.tick80.pre_returns0"
n_gb_tkf:   .asciz "guardian.tick80.full_returns1"
n_gb_c80:   .asciz "guardian.tick80.charge80"
n_gb_tkm:   .asciz "guardian.tick.after_full0"
n_gb_c80b:  .asciz "guardian.tick.after_full_charge80"
n_gb_off:   .asciz "guardian.set_target.off1"
n_gb_t0b:   .asciz "guardian.set_target.off_target0"
n_gb_c0b:   .asciz "guardian.set_target.off_charge0"
n_gb_off0:  .asciz "guardian.set_target.off_again0"
n_gb_rs:    .asciz "guardian.reset.1"
n_gb_gn1:   .asciz "guardian.null.target_m1"
n_gb_gn2:   .asciz "guardian.null.charge_m1"
n_gb_icn:   .asciz "guardian.null.charging0"
n_gb_stn:   .asciz "guardian.null.set_target0"
n_gb_tkn:   .asciz "guardian.null.tick_m1"
n_gb_rsn:   .asciz "guardian.null.reset0"
n_gb_cpn:   .asciz "guardian.copy.null0"
n_gb_cp:    .asciz "guardian.copy.1"
n_gb_eq:    .asciz "guardian.copy.equals1"
n_gb_eq0:   .asciz "guardian.mutated.equals0"
n_gb_cp2:   .asciz "guardian.copy.restore1"
n_gb_sern:  .asciz "guardian.ser.null0"
n_gb_serc:  .asciz "guardian.ser.cap23_0"
n_gb_ser:   .asciz "guardian.ser.len24"
n_gb_mg:    .asciz "guardian.ser.magic"
n_gb_st:    .asciz "guardian.ser.target1"
n_gb_sc:    .asciz "guardian.ser.charge3"
n_gb_sr1:   .asciz "guardian.ser.res12_0"
n_gb_sr2:   .asciz "guardian.ser.res16_0"
n_gb_sr3:   .asciz "guardian.ser.res20_0"
n_gb_sb1:   .asciz "guardian.ser.target2_0"
n_gb_sb2:   .asciz "guardian.ser.charge81_0"
n_gb_sb3:   .asciz "guardian.ser.off_charge1_0"
n_gb_den:   .asciz "guardian.deser.len23_0"
n_gb_dem:   .asciz "guardian.deser.magic0"
n_gb_de1:   .asciz "guardian.deser.target2_0"
n_gb_de2:   .asciz "guardian.deser.off_charge1_0"
n_gb_de:    .asciz "guardian.deser.ok"
n_gb_deeq:  .asciz "guardian.deser.equals1"
n_gb_clr:   .asciz "guardian.clear.zero"

# shulker_peek
n_sh_cr2:   .asciz "shulker.create.2_null"
n_sh_cre:   .asciz "shulker.create.nonnull"
n_sh_z:     .asciz "shulker.create.zero"
n_sh_cl1:   .asciz "shulker.create.closed1"
n_sh_op0:   .asciz "shulker.create.open0"
n_sh_op:    .asciz "shulker.open.1"
n_sh_op2:   .asciz "shulker.open.again0"
n_sh_cl0:   .asciz "shulker.open.closed0"
n_sh_p99:   .asciz "shulker.tick99.peek99"
n_sh_no:    .asciz "shulker.tick99.not_open0"
n_sh_tk1:   .asciz "shulker.tick100.pre0"
n_sh_tkfull: .asciz "shulker.tick100.full1"
n_sh_p100:  .asciz "shulker.tick100.peek100"
n_sh_io:    .asciz "shulker.tick100.is_open1"
n_sh_tkm:   .asciz "shulker.tick.after_full0"
n_sh_cls:   .asciz "shulker.close.1"
n_sh_cls2:  .asciz "shulker.close.again0"
n_sh_isc:   .asciz "shulker.close.is_closed1"
n_sh_tkb:   .asciz "shulker.tick.closed0"
n_sh_p99b:  .asciz "shulker.tick.closed_peek99"
n_sh_rs:    .asciz "shulker.reset.1"
n_sh_p0:    .asciz "shulker.reset.peek0"
n_sh_c1:    .asciz "shulker.reset.closed1"
n_sh_gn:    .asciz "shulker.null.peek_m1"
n_sh_iscn:  .asciz "shulker.null.closed_m1"
n_sh_ion:   .asciz "shulker.null.open0"
n_sh_opn:   .asciz "shulker.null.open0"
n_sh_cln:   .asciz "shulker.null.close0"
n_sh_tkn:   .asciz "shulker.null.tick_m1"
n_sh_rsn:   .asciz "shulker.null.reset0"
n_sh_cpn:   .asciz "shulker.copy.null0"
n_sh_cp:    .asciz "shulker.copy.1"
n_sh_eq:    .asciz "shulker.copy.equals1"
n_sh_eq0:   .asciz "shulker.mutated.equals0"
n_sh_cp2:   .asciz "shulker.copy.restore1"
n_sh_sern:  .asciz "shulker.ser.null0"
n_sh_serc:  .asciz "shulker.ser.cap23_0"
n_sh_ser:   .asciz "shulker.ser.len24"
n_sh_mg:    .asciz "shulker.ser.magic"
n_sh_sp:    .asciz "shulker.ser.peek3"
n_sh_sc:    .asciz "shulker.ser.closed0"
n_sh_sr1:   .asciz "shulker.ser.res12_0"
n_sh_sr2:   .asciz "shulker.ser.res16_0"
n_sh_sr3:   .asciz "shulker.ser.res20_0"
n_sh_sb1:   .asciz "shulker.ser.peek101_0"
n_sh_sb2:   .asciz "shulker.ser.closed2_0"
n_sh_den:   .asciz "shulker.deser.len23_0"
n_sh_dem:   .asciz "shulker.deser.magic0"
n_sh_de1:   .asciz "shulker.deser.peek101_0"
n_sh_de2:   .asciz "shulker.deser.closed2_0"
n_sh_de:    .asciz "shulker.deser.ok"
n_sh_deeq:  .asciz "shulker.deser.equals1"
n_sh_clr:   .asciz "shulker.clear.zero"

# comparator_mode
n_cm_cr2:   .asciz "comparator.create.mode2_null"
n_cm_crs:   .asciz "comparator.create.signal16_null"
n_cm_crd:   .asciz "comparator.create.side16_null"
n_cm_cre:   .asciz "comparator.create.nonnull"
n_cm_m0:    .asciz "comparator.create.mode0"
n_cm_s7:    .asciz "comparator.create.signal7"
n_cm_d5:    .asciz "comparator.create.side5"
n_cm_o7:    .asciz "comparator.create.output7"
n_cm_ss6:   .asciz "comparator.set_signal.6_1"
n_cm_o6:    .asciz "comparator.signal6.output6"
n_cm_ss5:   .asciz "comparator.set_signal.5_1"
n_cm_o5:    .asciz "comparator.signal5.output5"
n_cm_ss4:   .asciz "comparator.set_signal.4_1"
n_cm_o0:    .asciz "comparator.signal4.output0"
n_cm_sd4:   .asciz "comparator.set_side.same0"
n_cm_sm1:   .asciz "comparator.set_mode.1_1"
n_cm_o0b:   .asciz "comparator.sub.4minus4_0"
n_cm_sm2:   .asciz "comparator.set_mode.2_0"
n_cm_ss6b:  .asciz "comparator.sub.set_signal.6_1"
n_cm_o2:    .asciz "comparator.sub.6minus4_2"
n_cm_ss5b:  .asciz "comparator.sub.set_signal.5_1"
n_cm_o1:    .asciz "comparator.sub.5minus4_1"
n_cm_ss4b:  .asciz "comparator.sub.set_signal.4_1"
n_cm_o0c:   .asciz "comparator.sub.4minus4_0"
n_cm_rs:    .asciz "comparator.reset.1"
n_cm_gn:    .asciz "comparator.null.get_m1"
n_cm_rcn:   .asciz "comparator.null.recompute_m1"
n_cm_smn:   .asciz "comparator.null.set_mode0"
n_cm_ssn:   .asciz "comparator.null.set_signal0"
n_cm_sdn:   .asciz "comparator.null.set_side0"
n_cm_rsn:   .asciz "comparator.null.reset0"
n_cm_rc:    .asciz "comparator.recompute.returns7"
n_cm_rcs:   .asciz "comparator.recompute.stores7"
n_cm_cpn:   .asciz "comparator.copy.null0"
n_cm_cp:    .asciz "comparator.copy.1"
n_cm_eq:    .asciz "comparator.copy.equals1"
n_cm_eq0:   .asciz "comparator.mutated.equals0"
n_cm_cp2:   .asciz "comparator.copy.restore1"
n_cm_sern:  .asciz "comparator.ser.null0"
n_cm_serc:  .asciz "comparator.ser.cap23_0"
n_cm_ser:   .asciz "comparator.ser.len24"
n_cm_mg:    .asciz "comparator.ser.magic"
n_cm_sm:    .asciz "comparator.ser.mode1"
n_cm_ss:    .asciz "comparator.ser.signal5"
n_cm_sd:    .asciz "comparator.ser.side2"
n_cm_so:    .asciz "comparator.ser.output3"
n_cm_sr:    .asciz "comparator.ser.reserved0"
n_cm_sb1:   .asciz "comparator.ser.mode2_0"
n_cm_sb2:   .asciz "comparator.ser.signal16_0"
n_cm_sb3:   .asciz "comparator.ser.side16_0"
n_cm_sb4:   .asciz "comparator.ser.output4_0"
n_cm_den:   .asciz "comparator.deser.len23_0"
n_cm_dem:   .asciz "comparator.deser.magic0"
n_cm_de1:   .asciz "comparator.deser.mode2_0"
n_cm_de2:   .asciz "comparator.deser.output4_0"
n_cm_de:    .asciz "comparator.deser.ok"
n_cm_deeq:  .asciz "comparator.deser.equals1"
n_cm_clr:   .asciz "comparator.clear.zero"

# pufferfish_state
n_pf_cr3:   .asciz "puffer.create.3_null"
n_pf_cre:   .asciz "puffer.create.nonnull"
n_pf_z:     .asciz "puffer.create.zero"
n_pf_tk0:   .asciz "puffer.tick.idle0"
n_pf_s2:    .asciz "puffer.set_state.2_1"
n_pf_st2:   .asciz "puffer.set_state.state2"
n_pf_inf:   .asciz "puffer.set_state.inflated1"
n_pf_s2s:   .asciz "puffer.set_state.same0"
n_pf_s3:    .asciz "puffer.set_state.3_0"
n_pf_t2_299: .asciz "puffer.state2.tick299.last0"
n_pf_tm299: .asciz "puffer.state2.tick299.timer299"
n_pf_t2_300: .asciz "puffer.state2.tick300.def_1"
n_pf_st0:   .asciz "puffer.state2.tick300.state0"
n_pf_tm0:   .asciz "puffer.state2.tick300.timer0"
n_pf_inf0:  .asciz "puffer.state2.tick300.inflated0"
n_pf_tk1:   .asciz "puffer.tick.idle_again0"
n_pf_s1:    .asciz "puffer.set_state.1_1"
n_pf_t1_19: .asciz "puffer.state1.tick19.last0"
n_pf_tm19:  .asciz "puffer.state1.tick19.timer19"
n_pf_t1_20: .asciz "puffer.state1.tick20.to2_1"
n_pf_st2b:  .asciz "puffer.state1.tick20.state2"
n_pf_tm0b:  .asciz "puffer.state1.tick20.timer0"
n_pf_rs:    .asciz "puffer.reset.1"
n_pf_rs0:   .asciz "puffer.reset.zero"
n_pf_gn:    .asciz "puffer.null.get_m1"
n_pf_in:    .asciz "puffer.null.inflated0"
n_pf_sn:    .asciz "puffer.null.set_state0"
n_pf_tkn:   .asciz "puffer.null.tick_m1"
n_pf_rsn:   .asciz "puffer.null.reset0"
n_pf_cpn:   .asciz "puffer.copy.null0"
n_pf_cp:    .asciz "puffer.copy.1"
n_pf_eq:    .asciz "puffer.copy.equals1"
n_pf_eq0:   .asciz "puffer.mutated.equals0"
n_pf_cp2:   .asciz "puffer.copy.restore1"
n_pf_sern:  .asciz "puffer.ser.null0"
n_pf_serc:  .asciz "puffer.ser.cap23_0"
n_pf_ser:   .asciz "puffer.ser.len24"
n_pf_mg:    .asciz "puffer.ser.magic"
n_pf_ss:    .asciz "puffer.ser.state2"
n_pf_st:    .asciz "puffer.ser.timer5"
n_pf_sr1:   .asciz "puffer.ser.res12_0"
n_pf_sr2:   .asciz "puffer.ser.res16_0"
n_pf_sr3:   .asciz "puffer.ser.res20_0"
n_pf_sb1:   .asciz "puffer.ser.state3_0"
n_pf_sb2:   .asciz "puffer.ser.idle_timer1_0"
n_pf_sb3:   .asciz "puffer.ser.half_timer20_0"
n_pf_sb4:   .asciz "puffer.ser.full_timer300_0"
n_pf_den:   .asciz "puffer.deser.len23_0"
n_pf_dem:   .asciz "puffer.deser.magic0"
n_pf_de1:   .asciz "puffer.deser.state3_0"
n_pf_de2:   .asciz "puffer.deser.idle_timer1_0"
n_pf_de:    .asciz "puffer.deser.ok"
n_pf_deeq:  .asciz "puffer.deser.equals1"
n_pf_clr:   .asciz "puffer.clear.zero"

.text
.type t16u_chk, @function
t16u_chk:
    jmp     rt_check_eq

.global selftest16u_main
.type selftest16u_main, @function
selftest16u_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ============================== guardian_beam ============================
    call    guardian_beam_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    URAW    n_gb_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lgb_skip_cr
    U1      guardian_beam_get_target, n_gb_t0, 0
    U1      guardian_beam_get_charge, n_gb_c0, 0
    U1      guardian_beam_is_charging, n_gb_ic0, 0
    U2      guardian_beam_set_target, 2, n_gb_st2, 0
    U2      guardian_beam_set_target, 1, n_gb_st1, 1
    U1      guardian_beam_get_target, n_gb_t1, 1
    U2      guardian_beam_set_target, 1, n_gb_sts, 0
    mov     r14d, 79
.Lgb_l1:
    mov     rdi, r13
    call    guardian_beam_tick
    dec     r14d
    jnz     .Lgb_l1
    U1      guardian_beam_get_target, n_gb_t1, 1
    U1      guardian_beam_get_charge, n_gb_c79, 79
    U1      guardian_beam_is_charging, n_gb_ic1, 1
    U1      guardian_beam_tick, n_gb_tkf, 1
    U1      guardian_beam_tick, n_gb_tk0, 0
    U1      guardian_beam_get_charge, n_gb_c80, 80
    U1      guardian_beam_tick, n_gb_tkm, 0
    U1      guardian_beam_get_charge, n_gb_c80b, 80
    U2      guardian_beam_set_target, 0, n_gb_off, 1
    U1      guardian_beam_get_target, n_gb_t0b, 0
    U1      guardian_beam_get_charge, n_gb_c0b, 0
    U2      guardian_beam_set_target, 0, n_gb_off0, 0
    U1      guardian_beam_reset, n_gb_rs, 1
    U1N     guardian_beam_get_target, n_gb_gn1, -1
    U1N     guardian_beam_get_charge, n_gb_gn2, -1
    U1N     guardian_beam_is_charging, n_gb_icn, 0
    U2N     guardian_beam_set_target, 1, n_gb_stn, 0
    U1N     guardian_beam_tick, n_gb_tkn, -1
    U1N     guardian_beam_reset, n_gb_rsn, 0

    U2      guardian_beam_set_target, 1, n_gb_st1, 1
    mov     r14d, 3
.Lgb_l2:
    mov     rdi, r13
    call    guardian_beam_tick
    dec     r14d
    jnz     .Lgb_l2
    call    guardian_beam_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    guardian_beam_copy
    mov     edi, eax
    URAW    n_gb_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    guardian_beam_copy
    mov     edi, eax
    URAW    n_gb_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    guardian_beam_equals
    mov     edi, eax
    URAW    n_gb_eq, 1
    mov     rdi, rbx
    call    guardian_beam_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    guardian_beam_equals
    mov     edi, eax
    URAW    n_gb_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    guardian_beam_copy
    mov     edi, eax
    URAW    n_gb_cp2, 1

    USERN   guardian_beam_serialize, n_gb_sern, 0
    USERC   guardian_beam_serialize, n_gb_serc, 0
    USER    guardian_beam_serialize, n_gb_ser, 24
    UWORD   n_gb_mg, 0, 0x31445247
    UWORD   n_gb_st, 4, 1
    UWORD   n_gb_sc, 8, 3
    UWORD   n_gb_sr1, 12, 0
    UWORD   n_gb_sr2, 16, 0
    UWORD   n_gb_sr3, 20, 0
    call    guardian_beam_create
    mov     r12, rax
    mov     rdi, r12
    mov     rsi, r13
    call    guardian_beam_copy
    mov     dword ptr [r12 + 0], 2
    mov     rdi, r12
    lea     rsi, [rip + s16u_buf]
    mov     edx, 24
    call    guardian_beam_serialize
    mov     edi, eax
    URAW    n_gb_sb1, 0
    mov     rdi, r12
    mov     rsi, r13
    call    guardian_beam_copy
    mov     dword ptr [r12 + 4], 81
    mov     rdi, r12
    lea     rsi, [rip + s16u_buf]
    mov     edx, 24
    call    guardian_beam_serialize
    mov     edi, eax
    URAW    n_gb_sb2, 0
    mov     rdi, r12
    mov     rsi, r13
    call    guardian_beam_copy
    mov     dword ptr [r12 + 0], 0
    mov     dword ptr [r12 + 4], 1
    mov     rdi, r12
    lea     rsi, [rip + s16u_buf]
    mov     edx, 24
    call    guardian_beam_serialize
    mov     edi, eax
    URAW    n_gb_sb3, 0
    lea     rdi, [rip + s16u_buf]
    mov     esi, 23
    call    guardian_beam_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    URAW    n_gb_den, 1
    mov     dword ptr [rip + s16u_buf], 0x31445248
    lea     rdi, [rip + s16u_buf]
    mov     esi, 24
    call    guardian_beam_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    URAW    n_gb_dem, 1
    USER    guardian_beam_serialize, n_gb_ser, 24
    lea     rdi, [rip + s16u_buf]
    mov     esi, 24
    call    guardian_beam_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    URAW    n_gb_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    guardian_beam_equals
    mov     edi, eax
    URAW    n_gb_deeq, 1
    mov     rdi, r13
    call    guardian_beam_clear
    U1      guardian_beam_get_target, n_gb_clr, 0
    U1      guardian_beam_get_charge, n_gb_clr, 0
.Lgb_skip_cr:

# ============================== shulker_peek ============================
    mov     edi, 2
    call    shulker_peek_create
    test    rax, rax
    sete    al
    movzx   edi, al
    URAW    n_sh_cr2, 1
    mov     edi, 1
    call    shulker_peek_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    URAW    n_sh_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lsh_skip_cr
    U1      shulker_peek_get_peek, n_sh_z, 0
    U1      shulker_peek_is_closed, n_sh_cl1, 1
    U1      shulker_peek_is_open, n_sh_op0, 0
    U1      shulker_peek_open, n_sh_op, 1
    U1      shulker_peek_open, n_sh_op2, 0
    U1      shulker_peek_is_closed, n_sh_cl0, 0
    mov     r14d, 99
.Lsh_l1:
    mov     rdi, r13
    call    shulker_peek_tick
    dec     r14d
    jnz     .Lsh_l1
    U1      shulker_peek_get_peek, n_sh_p99, 99
    U1      shulker_peek_is_open, n_sh_no, 0
    U1      shulker_peek_tick, n_sh_tkfull, 1
    U1      shulker_peek_get_peek, n_sh_p100, 100
    U1      shulker_peek_tick, n_sh_tkm, 0
    U1      shulker_peek_close, n_sh_cls, 1
    U1      shulker_peek_close, n_sh_cls2, 0
    U1      shulker_peek_is_closed, n_sh_isc, 1
    U1      shulker_peek_tick, n_sh_tkb, 0
    U1      shulker_peek_get_peek, n_sh_p99b, 99
    U1      shulker_peek_reset, n_sh_rs, 1
    U1      shulker_peek_get_peek, n_sh_p0, 0
    U1      shulker_peek_is_closed, n_sh_c1, 1
    U1N     shulker_peek_get_peek, n_sh_gn, -1
    U1N     shulker_peek_is_closed, n_sh_iscn, -1
    U1N     shulker_peek_is_open, n_sh_ion, 0
    U1N     shulker_peek_open, n_sh_opn, 0
    U1N     shulker_peek_close, n_sh_cln, 0
    U1N     shulker_peek_tick, n_sh_tkn, -1
    U1N     shulker_peek_reset, n_sh_rsn, 0

    U1      shulker_peek_open, n_sh_op, 1
    mov     r14d, 3
.Lsh_l2:
    mov     rdi, r13
    call    shulker_peek_tick
    dec     r14d
    jnz     .Lsh_l2
    mov     edi, 1
    call    shulker_peek_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    shulker_peek_copy
    mov     edi, eax
    URAW    n_sh_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    shulker_peek_copy
    mov     edi, eax
    URAW    n_sh_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    shulker_peek_equals
    mov     edi, eax
    URAW    n_sh_eq, 1
    mov     rdi, rbx
    call    shulker_peek_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    shulker_peek_equals
    mov     edi, eax
    URAW    n_sh_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    shulker_peek_copy
    mov     edi, eax
    URAW    n_sh_cp2, 1

    USERN   shulker_peek_serialize, n_sh_sern, 0
    USERC   shulker_peek_serialize, n_sh_serc, 0
    USER    shulker_peek_serialize, n_sh_ser, 24
    UWORD   n_sh_mg, 0, 0x314B4853
    UWORD   n_sh_sp, 4, 3
    UWORD   n_sh_sc, 8, 0
    UWORD   n_sh_sr1, 12, 0
    UWORD   n_sh_sr2, 16, 0
    UWORD   n_sh_sr3, 20, 0
    mov     edi, 1
    call    shulker_peek_create
    mov     r12, rax
    mov     rdi, r12
    mov     rsi, r13
    call    shulker_peek_copy
    mov     dword ptr [r12 + 0], 101
    mov     rdi, r12
    lea     rsi, [rip + s16u_buf]
    mov     edx, 24
    call    shulker_peek_serialize
    mov     edi, eax
    URAW    n_sh_sb1, 0
    mov     rdi, r12
    mov     rsi, r13
    call    shulker_peek_copy
    mov     dword ptr [r12 + 4], 2
    mov     rdi, r12
    lea     rsi, [rip + s16u_buf]
    mov     edx, 24
    call    shulker_peek_serialize
    mov     edi, eax
    URAW    n_sh_sb2, 0
    lea     rdi, [rip + s16u_buf]
    mov     esi, 23
    call    shulker_peek_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    URAW    n_sh_den, 1
    mov     dword ptr [rip + s16u_buf], 0x314B4854
    lea     rdi, [rip + s16u_buf]
    mov     esi, 24
    call    shulker_peek_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    URAW    n_sh_dem, 1
    USER    shulker_peek_serialize, n_sh_ser, 24
    lea     rdi, [rip + s16u_buf]
    mov     esi, 24
    call    shulker_peek_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    URAW    n_sh_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    shulker_peek_equals
    mov     edi, eax
    URAW    n_sh_deeq, 1
    mov     rdi, r13
    call    shulker_peek_clear
    U1      shulker_peek_get_peek, n_sh_clr, 0
    U1      shulker_peek_is_closed, n_sh_clr, 0
.Lsh_skip_cr:

# ============================== comparator_mode ============================
    mov     edi, 2
    xor     esi, esi
    xor     edx, edx
    call    comparator_mode_create
    test    rax, rax
    sete    al
    movzx   edi, al
    URAW    n_cm_cr2, 1
    xor     edi, edi
    mov     esi, 16
    xor     edx, edx
    call    comparator_mode_create
    test    rax, rax
    sete    al
    movzx   edi, al
    URAW    n_cm_crs, 1
    xor     edi, edi
    xor     esi, esi
    mov     edx, 16
    call    comparator_mode_create
    test    rax, rax
    sete    al
    movzx   edi, al
    URAW    n_cm_crd, 1
    xor     edi, edi
    mov     esi, 7
    mov     edx, 5
    call    comparator_mode_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    URAW    n_cm_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lcm_skip_cr
    U1      comparator_mode_get_mode, n_cm_m0, 0
    U1      comparator_mode_get_signal, n_cm_s7, 7
    U1      comparator_mode_get_side, n_cm_d5, 5
    U1      comparator_mode_get_output, n_cm_o7, 7
    U2      comparator_mode_set_signal, 6, n_cm_ss6, 1
    U1      comparator_mode_get_output, n_cm_o6, 6
    U2      comparator_mode_set_signal, 5, n_cm_ss5, 1
    U1      comparator_mode_get_output, n_cm_o5, 5
    U2      comparator_mode_set_signal, 4, n_cm_ss4, 1
    U1      comparator_mode_get_output, n_cm_o0, 0
    U2      comparator_mode_set_side, 4, n_cm_sd4, 1
    U2      comparator_mode_set_mode, 1, n_cm_sm1, 1
    U1      comparator_mode_get_output, n_cm_o0b, 0
    U2      comparator_mode_set_mode, 2, n_cm_sm2, 0
    U2      comparator_mode_set_signal, 6, n_cm_ss6b, 1
    U1      comparator_mode_get_output, n_cm_o2, 2
    U2      comparator_mode_set_signal, 5, n_cm_ss5b, 1
    U1      comparator_mode_get_output, n_cm_o1, 1
    U2      comparator_mode_set_signal, 4, n_cm_ss4b, 1
    U1      comparator_mode_get_output, n_cm_o0c, 0
    U1      comparator_mode_reset, n_cm_rs, 1
    U1      comparator_mode_get_mode, n_cm_o0, 0
    U1      comparator_mode_get_output, n_cm_o0, 0
    U1N     comparator_mode_get_mode, n_cm_gn, -1
    U1N     comparator_mode_get_signal, n_cm_gn, -1
    U1N     comparator_mode_get_side, n_cm_gn, -1
    U1N     comparator_mode_get_output, n_cm_gn, -1
    U1N     comparator_mode_recompute, n_cm_rcn, -1
    U2N     comparator_mode_set_mode, 1, n_cm_smn, 0
    U2N     comparator_mode_set_signal, 1, n_cm_ssn, 0
    U2N     comparator_mode_set_side, 1, n_cm_sdn, 0
    U1N     comparator_mode_reset, n_cm_rsn, 0

    xor     edi, edi
    mov     esi, 7
    mov     edx, 5
    call    comparator_mode_create
    mov     r13, rax
    mov     dword ptr [r13 + 12], 9
    U1      comparator_mode_recompute, n_cm_rc, 7
    U1      comparator_mode_get_output, n_cm_rcs, 7

    mov     edi, 1
    mov     esi, 5
    mov     edx, 2
    call    comparator_mode_create
    mov     r13, rax
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    call    comparator_mode_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    comparator_mode_copy
    mov     edi, eax
    URAW    n_cm_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    comparator_mode_copy
    mov     edi, eax
    URAW    n_cm_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    comparator_mode_equals
    mov     edi, eax
    URAW    n_cm_eq, 1
    mov     rdi, rbx
    mov     esi, 6
    call    comparator_mode_set_signal
    mov     rdi, rbx
    mov     rsi, r13
    call    comparator_mode_equals
    mov     edi, eax
    URAW    n_cm_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    comparator_mode_copy
    mov     edi, eax
    URAW    n_cm_cp2, 1

    USERN   comparator_mode_serialize, n_cm_sern, 0
    USERC   comparator_mode_serialize, n_cm_serc, 0
    USER    comparator_mode_serialize, n_cm_ser, 24
    UWORD   n_cm_mg, 0, 0x32504D43
    UWORD   n_cm_sm, 4, 1
    UWORD   n_cm_ss, 8, 5
    UWORD   n_cm_sd, 12, 2
    UWORD   n_cm_so, 16, 3
    UWORD   n_cm_sr, 20, 0
    mov     edi, 1
    mov     esi, 5
    mov     edx, 2
    call    comparator_mode_create
    mov     r12, rax
    mov     dword ptr [r12 + 0], 2
    mov     rdi, r12
    lea     rsi, [rip + s16u_buf]
    mov     edx, 24
    call    comparator_mode_serialize
    mov     edi, eax
    URAW    n_cm_sb1, 0
    mov     rdi, r12
    mov     rsi, r13
    call    comparator_mode_copy
    mov     dword ptr [r12 + 4], 16
    mov     rdi, r12
    lea     rsi, [rip + s16u_buf]
    mov     edx, 24
    call    comparator_mode_serialize
    mov     edi, eax
    URAW    n_cm_sb2, 0
    mov     rdi, r12
    mov     rsi, r13
    call    comparator_mode_copy
    mov     dword ptr [r12 + 8], 16
    mov     rdi, r12
    lea     rsi, [rip + s16u_buf]
    mov     edx, 24
    call    comparator_mode_serialize
    mov     edi, eax
    URAW    n_cm_sb3, 0
    mov     rdi, r12
    mov     rsi, r13
    call    comparator_mode_copy
    mov     dword ptr [r12 + 12], 4
    mov     rdi, r12
    lea     rsi, [rip + s16u_buf]
    mov     edx, 24
    call    comparator_mode_serialize
    mov     edi, eax
    URAW    n_cm_sb4, 0
    lea     rdi, [rip + s16u_buf]
    mov     esi, 23
    call    comparator_mode_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    URAW    n_cm_den, 1
    mov     dword ptr [rip + s16u_buf], 0x32504D44
    lea     rdi, [rip + s16u_buf]
    mov     esi, 24
    call    comparator_mode_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    URAW    n_cm_dem, 1
    USER    comparator_mode_serialize, n_cm_ser, 24
    lea     rdi, [rip + s16u_buf]
    mov     esi, 24
    call    comparator_mode_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    URAW    n_cm_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    comparator_mode_equals
    mov     edi, eax
    URAW    n_cm_deeq, 1
    mov     rdi, r13
    call    comparator_mode_clear
    U1      comparator_mode_get_mode, n_cm_clr, 0
    U1      comparator_mode_get_signal, n_cm_clr, 0
    U1      comparator_mode_get_side, n_cm_clr, 0
    U1      comparator_mode_get_output, n_cm_clr, 0
.Lcm_skip_cr:

# ============================== pufferfish_state ============================
    mov     edi, 3
    call    pufferfish_state_create
    test    rax, rax
    sete    al
    movzx   edi, al
    URAW    n_pf_cr3, 1
    xor     edi, edi
    call    pufferfish_state_create
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    URAW    n_pf_cre, 1
    mov     rdi, r13
    test    rdi, rdi
    jz      .Lpf_skip_cr
    U1      pufferfish_state_get_state, n_pf_z, 0
    U1      pufferfish_state_get_timer, n_pf_z, 0
    U1      pufferfish_state_is_inflated, n_pf_z, 0
    U1      pufferfish_state_tick, n_pf_tk0, 0
    U2      pufferfish_state_set_state, 2, n_pf_s2, 1
    U1      pufferfish_state_get_state, n_pf_st2, 2
    U1      pufferfish_state_is_inflated, n_pf_inf, 1
    U2      pufferfish_state_set_state, 2, n_pf_s2s, 0
    U2      pufferfish_state_set_state, 3, n_pf_s3, 0
    mov     r14d, 299
.Lpf_l1:
    mov     rdi, r13
    call    pufferfish_state_tick
    dec     r14d
    jnz     .Lpf_l1
    U1      pufferfish_state_get_timer, n_pf_tm299, 299
    U1      pufferfish_state_tick, n_pf_t2_300, 1
    U1      pufferfish_state_tick, n_pf_t2_299, 0
    U1      pufferfish_state_get_state, n_pf_st0, 0
    U1      pufferfish_state_get_timer, n_pf_tm0, 0
    U1      pufferfish_state_is_inflated, n_pf_inf0, 0
    U1      pufferfish_state_tick, n_pf_tk1, 0
    U2      pufferfish_state_set_state, 1, n_pf_s1, 1
    mov     r14d, 19
.Lpf_l2:
    mov     rdi, r13
    call    pufferfish_state_tick
    dec     r14d
    jnz     .Lpf_l2
    U1      pufferfish_state_get_timer, n_pf_tm19, 19
    U1      pufferfish_state_tick, n_pf_t1_20, 1
    U1      pufferfish_state_get_state, n_pf_st2b, 2
    U1      pufferfish_state_get_timer, n_pf_tm0b, 0
    U1      pufferfish_state_reset, n_pf_rs, 1
    U1      pufferfish_state_get_state, n_pf_rs0, 0
    U1      pufferfish_state_get_timer, n_pf_rs0, 0
    U1N     pufferfish_state_get_state, n_pf_gn, -1
    U1N     pufferfish_state_get_timer, n_pf_gn, -1
    U1N     pufferfish_state_is_inflated, n_pf_in, 0
    U2N     pufferfish_state_set_state, 1, n_pf_sn, 0
    U1N     pufferfish_state_tick, n_pf_tkn, -1
    U1N     pufferfish_state_reset, n_pf_rsn, 0

    mov     edi, 2
    call    pufferfish_state_create
    mov     r13, rax
    mov     r14d, 5
.Lpf_l3:
    mov     rdi, r13
    call    pufferfish_state_tick
    dec     r14d
    jnz     .Lpf_l3
    mov     edi, 1
    call    pufferfish_state_create
    mov     rbx, rax
    xor     edi, edi
    mov     rsi, r13
    call    pufferfish_state_copy
    mov     edi, eax
    URAW    n_pf_cpn, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    pufferfish_state_copy
    mov     edi, eax
    URAW    n_pf_cp, 1
    mov     rdi, rbx
    mov     rsi, r13
    call    pufferfish_state_equals
    mov     edi, eax
    URAW    n_pf_eq, 1
    mov     rdi, rbx
    call    pufferfish_state_tick
    mov     rdi, rbx
    mov     rsi, r13
    call    pufferfish_state_equals
    mov     edi, eax
    URAW    n_pf_eq0, 0
    mov     rdi, rbx
    mov     rsi, r13
    call    pufferfish_state_copy
    mov     edi, eax
    URAW    n_pf_cp2, 1

    USERN   pufferfish_state_serialize, n_pf_sern, 0
    USERC   pufferfish_state_serialize, n_pf_serc, 0
    USER    pufferfish_state_serialize, n_pf_ser, 24
    UWORD   n_pf_mg, 0, 0x31464650
    UWORD   n_pf_ss, 4, 2
    UWORD   n_pf_st, 8, 5
    UWORD   n_pf_sr1, 12, 0
    UWORD   n_pf_sr2, 16, 0
    UWORD   n_pf_sr3, 20, 0
    mov     edi, 1
    call    pufferfish_state_create
    mov     r12, rax
    mov     dword ptr [r12 + 0], 3
    mov     rdi, r12
    lea     rsi, [rip + s16u_buf]
    mov     edx, 24
    call    pufferfish_state_serialize
    mov     edi, eax
    URAW    n_pf_sb1, 0
    mov     rdi, r12
    mov     rsi, r13
    call    pufferfish_state_copy
    mov     dword ptr [r12 + 0], 0
    mov     dword ptr [r12 + 4], 1
    mov     rdi, r12
    lea     rsi, [rip + s16u_buf]
    mov     edx, 24
    call    pufferfish_state_serialize
    mov     edi, eax
    URAW    n_pf_sb2, 0
    mov     rdi, r12
    mov     rsi, r13
    call    pufferfish_state_copy
    mov     dword ptr [r12 + 0], 1
    mov     dword ptr [r12 + 4], 20
    mov     rdi, r12
    lea     rsi, [rip + s16u_buf]
    mov     edx, 24
    call    pufferfish_state_serialize
    mov     edi, eax
    URAW    n_pf_sb3, 0
    mov     rdi, r12
    mov     rsi, r13
    call    pufferfish_state_copy
    mov     dword ptr [r12 + 4], 300
    mov     rdi, r12
    lea     rsi, [rip + s16u_buf]
    mov     edx, 24
    call    pufferfish_state_serialize
    mov     edi, eax
    URAW    n_pf_sb4, 0
    lea     rdi, [rip + s16u_buf]
    mov     esi, 23
    call    pufferfish_state_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    URAW    n_pf_den, 1
    mov     dword ptr [rip + s16u_buf], 0x31464651
    lea     rdi, [rip + s16u_buf]
    mov     esi, 24
    call    pufferfish_state_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    URAW    n_pf_dem, 1
    USER    pufferfish_state_serialize, n_pf_ser, 24
    lea     rdi, [rip + s16u_buf]
    mov     esi, 24
    call    pufferfish_state_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    URAW    n_pf_de, 1
    mov     rdi, r12
    mov     rsi, r13
    call    pufferfish_state_equals
    mov     edi, eax
    URAW    n_pf_deeq, 1
    mov     rdi, r13
    call    pufferfish_state_clear
    U1      pufferfish_state_get_state, n_pf_clr, 0
    U1      pufferfish_state_get_timer, n_pf_clr, 0
.Lpf_skip_cr:

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
