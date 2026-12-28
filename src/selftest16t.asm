.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 16 batch T selftests:
#   bee_hive, dolphin_grace, sugar_cane, sniffer_dig
# ---------------------------------------------------------------------------

.macro TCHK lbl, val
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16t_chk
.endm

.section .bss
.align 16
s16t_buf:  .skip 64
s16t_buf2: .skip 64

.section .rodata
# bee_hive
n_bh_cr1:  .asciz "bee.create.bees4_null"
n_bh_cr2:  .asciz "bee.create.honey6_null"
n_bh_cr3:  .asciz "bee.create.smoked2_null"
n_bh_cre:  .asciz "bee.create.nonnull"
n_bh_b1:   .asciz "bee.create.bees1"
n_bh_h2:   .asciz "bee.create.honey2"
n_bh_s0:   .asciz "bee.create.smoked0"
n_bh_f0:   .asciz "bee.create.not_full"
n_bh_ab1:  .asciz "bee.add_bee.1"
n_bh_b2:   .asciz "bee.add_bee.bees2"
n_bh_ab2:  .asciz "bee.add_bee.again1"
n_bh_b3:   .asciz "bee.add_bee.bees3"
n_bh_ab0:  .asciz "bee.add_bee.full0"
n_bh_rb:   .asciz "bee.remove_bee.1"
n_bh_b2b:  .asciz "bee.remove_bee.bees2"
n_bh_rb2:  .asciz "bee.remove_bee.again1"
n_bh_rb3:  .asciz "bee.remove_bee.again1b"
n_bh_b0:   .asciz "bee.remove_bee.bees0"
n_bh_rb0:  .asciz "bee.remove_bee.empty0"
n_bh_sm2:  .asciz "bee.set_smoked.2_0"
n_bh_sm0:  .asciz "bee.set_smoked.same0"
n_bh_sm1:  .asciz "bee.set_smoked.1_1"
n_bh_iso:  .asciz "bee.is_smoked.1"
n_bh_tks:  .asciz "bee.tick.smoked0"
n_bh_h2b:  .asciz "bee.tick.smoked_honey_kept2"
n_bh_rs:   .asciz "bee.reset.1"
n_bh_rs0:  .asciz "bee.reset.zero"
n_bh_tk1:  .asciz "bee.grow.tick1_returns0"
n_bh_h1:   .asciz "bee.grow.honey1"
n_bh_tk3:  .asciz "bee.grow.tick3to4_returns0"
n_bh_tk5:  .asciz "bee.grow.tick5_returns1"
n_bh_h5:   .asciz "bee.grow.honey5"
n_bh_full: .asciz "bee.grow.is_full1"
n_bh_tkf:  .asciz "bee.grow.full_tick0"
n_bh_hv:   .asciz "bee.harvest.1"
n_bh_h0:   .asciz "bee.harvest.honey0"
n_bh_hv2:  .asciz "bee.harvest.again0"
n_bh_gn:   .asciz "bee.gets.null_m1"
n_bh_fln:  .asciz "bee.flags.null0"
n_bh_smn:  .asciz "bee.set_smoked.null0"
n_bh_abn:  .asciz "bee.add_bee.null0"
n_bh_rbn:  .asciz "bee.remove_bee.null0"
n_bh_tkn:  .asciz "bee.tick.null_m1"
n_bh_hvn:  .asciz "bee.harvest.null0"
n_bh_rsn:  .asciz "bee.reset.null0"
n_bh_cpn:  .asciz "bee.copy.null0"
n_bh_cp:   .asciz "bee.copy.1"
n_bh_eq:   .asciz "bee.copy.equals1"
n_bh_eq0:  .asciz "bee.mutated.equals0"
n_bh_cp2:  .asciz "bee.copy.restore1"
n_bh_sern: .asciz "bee.ser.null0"
n_bh_serc: .asciz "bee.ser.cap23_0"
n_bh_ser:  .asciz "bee.ser.len24"
n_bh_mg:   .asciz "bee.ser.magic"
n_bh_sb:   .asciz "bee.ser.bees2"
n_bh_sh:   .asciz "bee.ser.honey3"
n_bh_ss:   .asciz "bee.ser.smoked0"
n_bh_sr1:  .asciz "bee.ser.res12_0"
n_bh_sr2:  .asciz "bee.ser.res16_0"
n_bh_sr3:  .asciz "bee.ser.res20_0"
n_bh_sb1:  .asciz "bee.ser.bees4_0"
n_bh_sb2:  .asciz "bee.ser.honey6_0"
n_bh_sb3:  .asciz "bee.ser.smoked2_0"
n_bh_den:  .asciz "bee.deser.len23_0"
n_bh_dem:  .asciz "bee.deser.magic0"
n_bh_de1:  .asciz "bee.deser.bees4_0"
n_bh_de2:  .asciz "bee.deser.honey6_0"
n_bh_de:   .asciz "bee.deser.ok"
n_bh_deeq: .asciz "bee.deser.equals1"
n_bh_clr:  .asciz "bee.clear.resets"

# dolphin_grace
n_dg_cre:  .asciz "dolphin.create.nonnull"
n_dg_z:    .asciz "dolphin.create.zero"
n_dg_tk0:  .asciz "dolphin.tick.idle0"
n_dg_gr:   .asciz "dolphin.grant.1"
n_dg_t2400: .asciz "dolphin.grant.ticks2400"
n_dg_ac1:  .asciz "dolphin.grant.active1"
n_dg_dis:  .asciz "dolphin.disable.1"
n_dg_t0:   .asciz "dolphin.disable.ticks0"
n_dg_gr2:  .asciz "dolphin.grant.again1"
n_dg_tk1:  .asciz "dolphin.tick2399.last0"
n_dg_t1:   .asciz "dolphin.tick2399.ticks1"
n_dg_ac1b: .asciz "dolphin.tick2399.active1"
n_dg_tkend: .asciz "dolphin.tick2400.expires1"
n_dg_t0b:  .asciz "dolphin.tick2400.ticks0"
n_dg_ac0:  .asciz "dolphin.tick2400.active0"
n_dg_tkz:  .asciz "dolphin.tick.idle_again0"
n_dg_gn:   .asciz "dolphin.gets.null_m1"
n_dg_acn:  .asciz "dolphin.active.null0"
n_dg_grn:  .asciz "dolphin.grant.null0"
n_dg_tkn:  .asciz "dolphin.tick.null_m1"
n_dg_dsn:  .asciz "dolphin.disable.null0"
n_dg_cpn:  .asciz "dolphin.copy.null0"
n_dg_cp:   .asciz "dolphin.copy.1"
n_dg_eq:   .asciz "dolphin.copy.equals1"
n_dg_eq0:  .asciz "dolphin.mutated.equals0"
n_dg_cp2:  .asciz "dolphin.copy.restore1"
n_dg_sern: .asciz "dolphin.ser.null0"
n_dg_serc: .asciz "dolphin.ser.cap23_0"
n_dg_ser:  .asciz "dolphin.ser.len24"
n_dg_mg:   .asciz "dolphin.ser.magic"
n_dg_st:   .asciz "dolphin.ser.ticks2400"
n_dg_sr1:  .asciz "dolphin.ser.res8_0"
n_dg_sr2:  .asciz "dolphin.ser.res12_0"
n_dg_sr3:  .asciz "dolphin.ser.res16_0"
n_dg_sr4:  .asciz "dolphin.ser.res20_0"
n_dg_sb1:  .asciz "dolphin.ser.ticks2401_0"
n_dg_den:  .asciz "dolphin.deser.len23_0"
n_dg_dem:  .asciz "dolphin.deser.magic0"
n_dg_det:  .asciz "dolphin.deser.ticks2401_0"
n_dg_de:   .asciz "dolphin.deser.ok"
n_dg_deeq: .asciz "dolphin.deser.equals1"
n_dg_clr:  .asciz "dolphin.clear.resets"

# sugar_cane
n_sg_cr4:  .asciz "cane.create.4_null"
n_sg_cre:  .asciz "cane.create.nonnull"
n_sg_z:    .asciz "cane.create.zero"
n_sg_tk15: .asciz "cane.tick15.last0"
n_sg_a15:  .asciz "cane.tick15.age15"
n_sg_h0:   .asciz "cane.tick15.height0"
n_sg_tk16: .asciz "cane.tick16.grow1"
n_sg_h1:   .asciz "cane.tick16.height1"
n_sg_a0:   .asciz "cane.tick16.age0"
n_sg_gr1:  .asciz "cane.grow.1"
n_sg_h2:   .asciz "cane.grow.height2"
n_sg_gr2:  .asciz "cane.grow.again1"
n_sg_h3:   .asciz "cane.grow.height3"
n_sg_mx1:  .asciz "cane.grow.is_max1"
n_sg_gr3:  .asciz "cane.grow.at_max0"
n_sg_tkm:  .asciz "cane.tick.at_max0"
n_sg_rs2:  .asciz "cane.reset.2_1"
n_sg_h2b:  .asciz "cane.reset.height2"
n_sg_rs4:  .asciz "cane.reset.4_0"
n_sg_h2c:  .asciz "cane.reset.unchanged2"
n_sg_rsn:  .asciz "cane.reset.null0"
n_sg_gn:   .asciz "cane.gets.null_m1"
n_sg_mxn:  .asciz "cane.max.null0"
n_sg_tkn:  .asciz "cane.tick.null_m1"
n_sg_grn:  .asciz "cane.grow.null0"
n_sg_cpn:  .asciz "cane.copy.null0"
n_sg_cp:   .asciz "cane.copy.1"
n_sg_eq:   .asciz "cane.copy.equals1"
n_sg_eq0:  .asciz "cane.mutated.equals0"
n_sg_cp2:  .asciz "cane.copy.restore1"
n_sg_sern: .asciz "cane.ser.null0"
n_sg_serc: .asciz "cane.ser.cap23_0"
n_sg_ser:  .asciz "cane.ser.len24"
n_sg_mg:   .asciz "cane.ser.magic"
n_sg_sh:   .asciz "cane.ser.height1"
n_sg_sa:   .asciz "cane.ser.age3"
n_sg_sr1:  .asciz "cane.ser.res12_0"
n_sg_sr2:  .asciz "cane.ser.res16_0"
n_sg_sr3:  .asciz "cane.ser.res20_0"
n_sg_sb1:  .asciz "cane.ser.height4_0"
n_sg_sb2:  .asciz "cane.ser.age16_0"
n_sg_den:  .asciz "cane.deser.len23_0"
n_sg_dem:  .asciz "cane.deser.magic0"
n_sg_de1:  .asciz "cane.deser.height4_0"
n_sg_de2:  .asciz "cane.deser.age16_0"
n_sg_de:   .asciz "cane.deser.ok"
n_sg_deeq: .asciz "cane.deser.equals1"
n_sg_clr:  .asciz "cane.clear.resets"

# sniffer_dig
n_sn_cre:  .asciz "sniffer.create.nonnull"
n_sn_z:    .asciz "sniffer.create.zero"
n_sn_tk0:  .asciz "sniffer.tick.idle0"
n_sn_st:   .asciz "sniffer.start.1"
n_sn_st1:  .asciz "sniffer.start.state1"
n_sn_tm400: .asciz "sniffer.start.timer400"
n_sn_dg0:  .asciz "sniffer.start.not_digging"
n_sn_st2:  .asciz "sniffer.start.again0"
n_sn_tk399: .asciz "sniffer.tick399.last0"
n_sn_t400b: .asciz "sniffer.tick399.timer1"
n_sn_tk400: .asciz "sniffer.tick400.to_state2_0"
n_sn_st2b: .asciz "sniffer.tick400.state2"
n_sn_tm4800: .asciz "sniffer.tick400.timer4800"
n_sn_tk4799: .asciz "sniffer.tick4799.last0"
n_sn_t4801: .asciz "sniffer.tick4799.timer1"
n_sn_tk4800: .asciz "sniffer.tick4800.to_state3_0"
n_sn_st3:  .asciz "sniffer.tick4800.state3"
n_sn_tm1200: .asciz "sniffer.tick4800.timer1200"
n_sn_dg1:  .asciz "sniffer.tick4800.is_digging1"
n_sn_tk1199: .asciz "sniffer.tick1199.last0"
n_sn_t1201: .asciz "sniffer.tick1199.timer1"
n_sn_done: .asciz "sniffer.tick1200.done1"
n_sn_st0:  .asciz "sniffer.tick1200.state0"
n_sn_t0:   .asciz "sniffer.tick1200.timer0"
n_sn_tk0b: .asciz "sniffer.tick.after_done0"
n_sn_rs:   .asciz "sniffer.reset.1"
n_sn_rs0:  .asciz "sniffer.reset.zero"
n_sn_gn:   .asciz "sniffer.gets.null_m1"
n_sn_dgn:  .asciz "sniffer.is_digging.null0"
n_sn_stn:  .asciz "sniffer.start.null0"
n_sn_tkn:  .asciz "sniffer.tick.null_m1"
n_sn_rsn:  .asciz "sniffer.reset.null0"
n_sn_cpn:  .asciz "sniffer.copy.null0"
n_sn_cp:   .asciz "sniffer.copy.1"
n_sn_eq:   .asciz "sniffer.copy.equals1"
n_sn_eq0:  .asciz "sniffer.mutated.equals0"
n_sn_cp2:  .asciz "sniffer.copy.restore1"
n_sn_sern: .asciz "sniffer.ser.null0"
n_sn_serc: .asciz "sniffer.ser.cap23_0"
n_sn_ser:  .asciz "sniffer.ser.len24"
n_sn_mg:   .asciz "sniffer.ser.magic"
n_sn_ss:   .asciz "sniffer.ser.state1"
n_sn_stime: .asciz "sniffer.ser.timer400"
n_sn_sr1:  .asciz "sniffer.ser.res12_0"
n_sn_sr2:  .asciz "sniffer.ser.res16_0"
n_sn_sr3:  .asciz "sniffer.ser.res20_0"
n_sn_sb1:  .asciz "sniffer.ser.state4_0"
n_sn_sb2:  .asciz "sniffer.ser.idle_timer1_0"
n_sn_sb3:  .asciz "sniffer.ser.sniff_timer401_0"
n_sn_sb4:  .asciz "sniffer.ser.search_timer4801_0"
n_sn_sb5:  .asciz "sniffer.ser.dig_timer1201_0"
n_sn_den:  .asciz "sniffer.deser.len23_0"
n_sn_dem:  .asciz "sniffer.deser.magic0"
n_sn_de1:  .asciz "sniffer.deser.state4_0"
n_sn_de2:  .asciz "sniffer.deser.idle_timer1_0"
n_sn_de3:  .asciz "sniffer.deser.sniff_timer401_0"
n_sn_de:   .asciz "sniffer.deser.ok"
n_sn_deeq: .asciz "sniffer.deser.equals1"
n_sn_clr:  .asciz "sniffer.clear.resets"

.section .text

.type t16t_chk, @function
t16t_chk:
    jmp     rt_check_eq

.global selftest16t_main
.type selftest16t_main, @function
selftest16t_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ================================= bee_hive ================================
    mov     edi, 4
    xor     esi, esi
    xor     edx, edx
    call    bee_hive_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bh_cr1]
    call    t16t_chk
    xor     edi, edi
    mov     esi, 6
    xor     edx, edx
    call    bee_hive_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bh_cr2]
    call    t16t_chk
    xor     edi, edi
    xor     esi, esi
    mov     edx, 2
    call    bee_hive_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bh_cr3]
    call    t16t_chk
    mov     edi, 1
    mov     esi, 2
    xor     edx, edx
    call    bee_hive_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bh_cre]
    call    t16t_chk
    mov     rdi, rbx
    call    bee_hive_get_bees
    TCHK    n_bh_b1, 1
    mov     rdi, rbx
    call    bee_hive_get_honey
    TCHK    n_bh_h2, 2
    mov     rdi, rbx
    call    bee_hive_is_smoked
    TCHK    n_bh_s0, 0
    mov     rdi, rbx
    call    bee_hive_is_full
    TCHK    n_bh_f0, 0
    mov     rdi, rbx
    call    bee_hive_add_bee
    TCHK    n_bh_ab1, 1
    mov     rdi, rbx
    call    bee_hive_get_bees
    TCHK    n_bh_b2, 2
    mov     rdi, rbx
    call    bee_hive_add_bee
    TCHK    n_bh_ab2, 1
    mov     rdi, rbx
    call    bee_hive_get_bees
    TCHK    n_bh_b3, 3
    mov     rdi, rbx
    call    bee_hive_add_bee
    TCHK    n_bh_ab0, 0
    mov     rdi, rbx
    call    bee_hive_remove_bee
    TCHK    n_bh_rb, 1
    mov     rdi, rbx
    call    bee_hive_get_bees
    TCHK    n_bh_b2b, 2
    mov     rdi, rbx
    call    bee_hive_remove_bee
    TCHK    n_bh_rb2, 1
    mov     rdi, rbx
    call    bee_hive_remove_bee
    TCHK    n_bh_rb3, 1
    mov     rdi, rbx
    call    bee_hive_get_bees
    TCHK    n_bh_b0, 0
    mov     rdi, rbx
    call    bee_hive_remove_bee
    TCHK    n_bh_rb0, 0
    mov     rdi, rbx
    mov     esi, 2
    call    bee_hive_set_smoked
    TCHK    n_bh_sm2, 0
    mov     rdi, rbx
    xor     esi, esi
    call    bee_hive_set_smoked
    TCHK    n_bh_sm0, 0
    mov     rdi, rbx
    mov     esi, 1
    call    bee_hive_set_smoked
    TCHK    n_bh_sm1, 1
    mov     rdi, rbx
    call    bee_hive_is_smoked
    TCHK    n_bh_iso, 1
    mov     rdi, rbx
    call    bee_hive_tick
    TCHK    n_bh_tks, 0
    mov     rdi, rbx
    call    bee_hive_get_honey
    TCHK    n_bh_h2b, 2
    mov     rdi, rbx
    call    bee_hive_reset
    TCHK    n_bh_rs, 1
    mov     rdi, rbx
    call    bee_hive_get_bees
    TCHK    n_bh_rs0, 0
    mov     rdi, rbx
    call    bee_hive_get_honey
    TCHK    n_bh_rs0, 0
    mov     rdi, rbx
    call    bee_hive_is_smoked
    TCHK    n_bh_rs0, 0
    mov     rdi, rbx
    call    bee_hive_tick
    TCHK    n_bh_tk1, 0
    mov     rdi, rbx
    call    bee_hive_get_honey
    TCHK    n_bh_h1, 1
    mov     rdi, rbx
    mov     esi, 1
    call    bee_hive_set_smoked
    mov     rdi, rbx
    call    bee_hive_tick
    TCHK    n_bh_tks, 0
    mov     rdi, rbx
    xor     esi, esi
    call    bee_hive_set_smoked
    mov     r14d, 3
.Lbh_loop:
    mov     rdi, rbx
    call    bee_hive_tick
    dec     r14d
    jnz     .Lbh_loop
    TCHK    n_bh_tk3, 0
    mov     rdi, rbx
    call    bee_hive_tick
    TCHK    n_bh_tk5, 1
    mov     rdi, rbx
    call    bee_hive_get_honey
    TCHK    n_bh_h5, 5
    mov     rdi, rbx
    call    bee_hive_is_full
    TCHK    n_bh_full, 1
    mov     rdi, rbx
    call    bee_hive_tick
    TCHK    n_bh_tkf, 0
    mov     rdi, rbx
    call    bee_hive_harvest
    TCHK    n_bh_hv, 1
    mov     rdi, rbx
    call    bee_hive_get_honey
    TCHK    n_bh_h0, 0
    mov     rdi, rbx
    call    bee_hive_harvest
    TCHK    n_bh_hv2, 0
    xor     edi, edi
    call    bee_hive_get_bees
    TCHK    n_bh_gn, -1
    xor     edi, edi
    call    bee_hive_get_honey
    TCHK    n_bh_gn, -1
    xor     edi, edi
    call    bee_hive_is_smoked
    TCHK    n_bh_fln, 0
    xor     edi, edi
    call    bee_hive_is_full
    TCHK    n_bh_fln, 0
    xor     edi, edi
    mov     esi, 1
    call    bee_hive_set_smoked
    TCHK    n_bh_smn, 0
    xor     edi, edi
    call    bee_hive_add_bee
    TCHK    n_bh_abn, 0
    xor     edi, edi
    call    bee_hive_remove_bee
    TCHK    n_bh_rbn, 0
    xor     edi, edi
    call    bee_hive_tick
    TCHK    n_bh_tkn, -1
    xor     edi, edi
    call    bee_hive_harvest
    TCHK    n_bh_hvn, 0
    xor     edi, edi
    call    bee_hive_reset
    TCHK    n_bh_rsn, 0
    mov     edi, 2
    mov     esi, 3
    xor     edx, edx
    call    bee_hive_create
    mov     rbx, rax
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    call    bee_hive_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    bee_hive_copy
    TCHK    n_bh_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    bee_hive_copy
    TCHK    n_bh_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    bee_hive_equals
    TCHK    n_bh_eq, 1
    mov     rdi, r12
    call    bee_hive_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    bee_hive_equals
    TCHK    n_bh_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    bee_hive_copy
    TCHK    n_bh_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16t_buf]
    mov     edx, 24
    call    bee_hive_serialize
    TCHK    n_bh_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16t_buf]
    mov     edx, 23
    call    bee_hive_serialize
    TCHK    n_bh_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16t_buf]
    mov     edx, 24
    call    bee_hive_serialize
    TCHK    n_bh_ser, 24
    mov     eax, dword ptr [rip + s16t_buf]
    TCHK    n_bh_mg, 0x31564842
    mov     eax, dword ptr [rip + s16t_buf + 4]
    TCHK    n_bh_sb, 2
    mov     eax, dword ptr [rip + s16t_buf + 8]
    TCHK    n_bh_sh, 3
    mov     eax, dword ptr [rip + s16t_buf + 12]
    TCHK    n_bh_ss, 0
    mov     eax, dword ptr [rip + s16t_buf + 16]
    TCHK    n_bh_sr2, 0
    mov     eax, dword ptr [rip + s16t_buf + 20]
    TCHK    n_bh_sr3, 0
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    call    bee_hive_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    bee_hive_copy
    mov     dword ptr [r13 + 0], 4
    mov     rdi, r13
    lea     rsi, [rip + s16t_buf2]
    mov     edx, 24
    call    bee_hive_serialize
    TCHK    n_bh_sb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    bee_hive_copy
    mov     dword ptr [r13 + 4], 6
    mov     rdi, r13
    lea     rsi, [rip + s16t_buf2]
    mov     edx, 24
    call    bee_hive_serialize
    TCHK    n_bh_sb2, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    bee_hive_copy
    mov     dword ptr [r13 + 8], 2
    mov     rdi, r13
    lea     rsi, [rip + s16t_buf2]
    mov     edx, 24
    call    bee_hive_serialize
    TCHK    n_bh_sb3, 0
    lea     rdi, [rip + s16t_buf]
    mov     esi, 23
    call    bee_hive_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bh_den]
    call    t16t_chk
    lea     rdi, [rip + s16t_buf2]
    lea     rsi, [rip + s16t_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16t_buf2], 0x31564843
    lea     rdi, [rip + s16t_buf2]
    mov     esi, 24
    call    bee_hive_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bh_dem]
    call    t16t_chk
    lea     rdi, [rip + s16t_buf2]
    lea     rsi, [rip + s16t_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16t_buf2 + 4], 4
    lea     rdi, [rip + s16t_buf2]
    mov     esi, 24
    call    bee_hive_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bh_de1]
    call    t16t_chk
    lea     rdi, [rip + s16t_buf2]
    lea     rsi, [rip + s16t_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16t_buf2 + 8], 6
    lea     rdi, [rip + s16t_buf2]
    mov     esi, 24
    call    bee_hive_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bh_de2]
    call    t16t_chk
    lea     rdi, [rip + s16t_buf]
    mov     esi, 24
    call    bee_hive_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bh_de]
    call    t16t_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    bee_hive_equals
    TCHK    n_bh_deeq, 1
    mov     rdi, rbx
    call    bee_hive_clear
    mov     rdi, rbx
    call    bee_hive_get_bees
    TCHK    n_bh_clr, 0
    mov     rdi, rbx
    call    bee_hive_get_honey
    TCHK    n_bh_clr, 0

# ================================= dolphin_grace ===========================
    call    dolphin_grace_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_dg_cre]
    call    t16t_chk
    mov     rdi, rbx
    call    dolphin_grace_get_ticks
    TCHK    n_dg_z, 0
    mov     rdi, rbx
    call    dolphin_grace_is_active
    TCHK    n_dg_z, 0
    mov     rdi, rbx
    call    dolphin_grace_tick
    TCHK    n_dg_tk0, 0
    mov     rdi, rbx
    call    dolphin_grace_grant
    TCHK    n_dg_gr, 1
    mov     rdi, rbx
    call    dolphin_grace_get_ticks
    TCHK    n_dg_t2400, 2400
    mov     rdi, rbx
    call    dolphin_grace_is_active
    TCHK    n_dg_ac1, 1
    mov     rdi, rbx
    call    dolphin_grace_disable
    TCHK    n_dg_dis, 1
    mov     rdi, rbx
    call    dolphin_grace_get_ticks
    TCHK    n_dg_t0, 0
    mov     rdi, rbx
    call    dolphin_grace_grant
    TCHK    n_dg_gr2, 1
    mov     r14d, 2399
.Ldg_loop:
    mov     rdi, rbx
    call    dolphin_grace_tick
    dec     r14d
    jnz     .Ldg_loop
    TCHK    n_dg_tk1, 0
    mov     rdi, rbx
    call    dolphin_grace_get_ticks
    TCHK    n_dg_t1, 1
    mov     rdi, rbx
    call    dolphin_grace_is_active
    TCHK    n_dg_ac1b, 1
    mov     rdi, rbx
    call    dolphin_grace_tick
    TCHK    n_dg_tkend, 1
    mov     rdi, rbx
    call    dolphin_grace_get_ticks
    TCHK    n_dg_t0b, 0
    mov     rdi, rbx
    call    dolphin_grace_is_active
    TCHK    n_dg_ac0, 0
    mov     rdi, rbx
    call    dolphin_grace_tick
    TCHK    n_dg_tkz, 0
    xor     edi, edi
    call    dolphin_grace_get_ticks
    TCHK    n_dg_gn, -1
    xor     edi, edi
    call    dolphin_grace_is_active
    TCHK    n_dg_acn, 0
    xor     edi, edi
    call    dolphin_grace_grant
    TCHK    n_dg_grn, 0
    xor     edi, edi
    call    dolphin_grace_tick
    TCHK    n_dg_tkn, -1
    xor     edi, edi
    call    dolphin_grace_disable
    TCHK    n_dg_dsn, 0
    call    dolphin_grace_create
    mov     rbx, rax
    mov     rdi, rbx
    call    dolphin_grace_grant
    call    dolphin_grace_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    dolphin_grace_copy
    TCHK    n_dg_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    dolphin_grace_copy
    TCHK    n_dg_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    dolphin_grace_equals
    TCHK    n_dg_eq, 1
    mov     rdi, r12
    call    dolphin_grace_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    dolphin_grace_equals
    TCHK    n_dg_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    dolphin_grace_copy
    TCHK    n_dg_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16t_buf]
    mov     edx, 24
    call    dolphin_grace_serialize
    TCHK    n_dg_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16t_buf]
    mov     edx, 23
    call    dolphin_grace_serialize
    TCHK    n_dg_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16t_buf]
    mov     edx, 24
    call    dolphin_grace_serialize
    TCHK    n_dg_ser, 24
    mov     eax, dword ptr [rip + s16t_buf]
    TCHK    n_dg_mg, 0x31474C44
    mov     eax, dword ptr [rip + s16t_buf + 4]
    TCHK    n_dg_st, 2400
    mov     eax, dword ptr [rip + s16t_buf + 8]
    TCHK    n_dg_sr1, 0
    mov     eax, dword ptr [rip + s16t_buf + 12]
    TCHK    n_dg_sr2, 0
    mov     eax, dword ptr [rip + s16t_buf + 16]
    TCHK    n_dg_sr3, 0
    mov     eax, dword ptr [rip + s16t_buf + 20]
    TCHK    n_dg_sr4, 0
    call    dolphin_grace_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    dolphin_grace_copy
    mov     dword ptr [r13 + 0], 2401
    mov     rdi, r13
    lea     rsi, [rip + s16t_buf2]
    mov     edx, 24
    call    dolphin_grace_serialize
    TCHK    n_dg_sb1, 0
    lea     rdi, [rip + s16t_buf]
    mov     esi, 23
    call    dolphin_grace_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_dg_den]
    call    t16t_chk
    lea     rdi, [rip + s16t_buf2]
    lea     rsi, [rip + s16t_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16t_buf2], 0x31474C45
    lea     rdi, [rip + s16t_buf2]
    mov     esi, 24
    call    dolphin_grace_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_dg_dem]
    call    t16t_chk
    lea     rdi, [rip + s16t_buf2]
    lea     rsi, [rip + s16t_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16t_buf2 + 4], 2401
    lea     rdi, [rip + s16t_buf2]
    mov     esi, 24
    call    dolphin_grace_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_dg_det]
    call    t16t_chk
    lea     rdi, [rip + s16t_buf]
    mov     esi, 24
    call    dolphin_grace_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_dg_de]
    call    t16t_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    dolphin_grace_equals
    TCHK    n_dg_deeq, 1
    mov     rdi, rbx
    call    dolphin_grace_clear
    mov     rdi, rbx
    call    dolphin_grace_get_ticks
    TCHK    n_dg_clr, 0

# ================================= sugar_cane ==============================
    mov     edi, 4
    call    sugar_cane_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sg_cr4]
    call    t16t_chk
    xor     edi, edi
    call    sugar_cane_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sg_cre]
    call    t16t_chk
    mov     rdi, rbx
    call    sugar_cane_get_height
    TCHK    n_sg_z, 0
    mov     rdi, rbx
    call    sugar_cane_get_age
    TCHK    n_sg_z, 0
    mov     rdi, rbx
    call    sugar_cane_is_max
    TCHK    n_sg_z, 0
    mov     r14d, 15
.Lsg_loop:
    mov     rdi, rbx
    call    sugar_cane_tick
    dec     r14d
    jnz     .Lsg_loop
    TCHK    n_sg_tk15, 0
    mov     rdi, rbx
    call    sugar_cane_get_age
    TCHK    n_sg_a15, 15
    mov     rdi, rbx
    call    sugar_cane_get_height
    TCHK    n_sg_h0, 0
    mov     rdi, rbx
    call    sugar_cane_tick
    TCHK    n_sg_tk16, 1
    mov     rdi, rbx
    call    sugar_cane_get_height
    TCHK    n_sg_h1, 1
    mov     rdi, rbx
    call    sugar_cane_get_age
    TCHK    n_sg_a0, 0
    mov     rdi, rbx
    call    sugar_cane_grow
    TCHK    n_sg_gr1, 1
    mov     rdi, rbx
    call    sugar_cane_get_height
    TCHK    n_sg_h2, 2
    mov     rdi, rbx
    call    sugar_cane_grow
    TCHK    n_sg_gr2, 1
    mov     rdi, rbx
    call    sugar_cane_get_height
    TCHK    n_sg_h3, 3
    mov     rdi, rbx
    call    sugar_cane_is_max
    TCHK    n_sg_mx1, 1
    mov     rdi, rbx
    call    sugar_cane_grow
    TCHK    n_sg_gr3, 0
    mov     rdi, rbx
    call    sugar_cane_tick
    TCHK    n_sg_tkm, 0
    mov     rdi, rbx
    mov     esi, 2
    call    sugar_cane_reset
    TCHK    n_sg_rs2, 1
    mov     rdi, rbx
    call    sugar_cane_get_height
    TCHK    n_sg_h2b, 2
    mov     rdi, rbx
    mov     esi, 4
    call    sugar_cane_reset
    TCHK    n_sg_rs4, 0
    mov     rdi, rbx
    call    sugar_cane_get_height
    TCHK    n_sg_h2c, 2
    xor     edi, edi
    xor     esi, esi
    call    sugar_cane_reset
    TCHK    n_sg_rsn, 0
    xor     edi, edi
    call    sugar_cane_get_height
    TCHK    n_sg_gn, -1
    xor     edi, edi
    call    sugar_cane_get_age
    TCHK    n_sg_gn, -1
    xor     edi, edi
    call    sugar_cane_is_max
    TCHK    n_sg_mxn, 0
    xor     edi, edi
    call    sugar_cane_tick
    TCHK    n_sg_tkn, -1
    xor     edi, edi
    call    sugar_cane_grow
    TCHK    n_sg_grn, 0
    mov     edi, 1
    call    sugar_cane_create
    mov     rbx, rax
    mov     r14d, 3
.Lsg_loop2:
    mov     rdi, rbx
    call    sugar_cane_tick
    dec     r14d
    jnz     .Lsg_loop2
    xor     edi, edi
    call    sugar_cane_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    sugar_cane_copy
    TCHK    n_sg_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    sugar_cane_copy
    TCHK    n_sg_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    sugar_cane_equals
    TCHK    n_sg_eq, 1
    mov     rdi, r12
    call    sugar_cane_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    sugar_cane_equals
    TCHK    n_sg_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    sugar_cane_copy
    TCHK    n_sg_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16t_buf]
    mov     edx, 24
    call    sugar_cane_serialize
    TCHK    n_sg_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16t_buf]
    mov     edx, 23
    call    sugar_cane_serialize
    TCHK    n_sg_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16t_buf]
    mov     edx, 24
    call    sugar_cane_serialize
    TCHK    n_sg_ser, 24
    mov     eax, dword ptr [rip + s16t_buf]
    TCHK    n_sg_mg, 0x314E4353
    mov     eax, dword ptr [rip + s16t_buf + 4]
    TCHK    n_sg_sh, 1
    mov     eax, dword ptr [rip + s16t_buf + 8]
    TCHK    n_sg_sa, 3
    mov     eax, dword ptr [rip + s16t_buf + 12]
    TCHK    n_sg_sr1, 0
    mov     eax, dword ptr [rip + s16t_buf + 16]
    TCHK    n_sg_sr2, 0
    mov     eax, dword ptr [rip + s16t_buf + 20]
    TCHK    n_sg_sr3, 0
    xor     edi, edi
    call    sugar_cane_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    sugar_cane_copy
    mov     dword ptr [r13 + 0], 4
    mov     rdi, r13
    lea     rsi, [rip + s16t_buf2]
    mov     edx, 24
    call    sugar_cane_serialize
    TCHK    n_sg_sb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    sugar_cane_copy
    mov     dword ptr [r13 + 4], 16
    mov     rdi, r13
    lea     rsi, [rip + s16t_buf2]
    mov     edx, 24
    call    sugar_cane_serialize
    TCHK    n_sg_sb2, 0
    lea     rdi, [rip + s16t_buf]
    mov     esi, 23
    call    sugar_cane_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sg_den]
    call    t16t_chk
    lea     rdi, [rip + s16t_buf2]
    lea     rsi, [rip + s16t_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16t_buf2], 0x314E4354
    lea     rdi, [rip + s16t_buf2]
    mov     esi, 24
    call    sugar_cane_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sg_dem]
    call    t16t_chk
    lea     rdi, [rip + s16t_buf2]
    lea     rsi, [rip + s16t_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16t_buf2 + 4], 4
    lea     rdi, [rip + s16t_buf2]
    mov     esi, 24
    call    sugar_cane_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sg_de1]
    call    t16t_chk
    lea     rdi, [rip + s16t_buf2]
    lea     rsi, [rip + s16t_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16t_buf2 + 8], 16
    lea     rdi, [rip + s16t_buf2]
    mov     esi, 24
    call    sugar_cane_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sg_de2]
    call    t16t_chk
    lea     rdi, [rip + s16t_buf]
    mov     esi, 24
    call    sugar_cane_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sg_de]
    call    t16t_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    sugar_cane_equals
    TCHK    n_sg_deeq, 1
    mov     rdi, rbx
    call    sugar_cane_clear
    mov     rdi, rbx
    call    sugar_cane_get_height
    TCHK    n_sg_clr, 0
    mov     rdi, rbx
    call    sugar_cane_get_age
    TCHK    n_sg_clr, 0

# ================================= sniffer_dig =============================
    call    sniffer_dig_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sn_cre]
    call    t16t_chk
    mov     rdi, rbx
    call    sniffer_dig_get_state
    TCHK    n_sn_z, 0
    mov     rdi, rbx
    call    sniffer_dig_get_timer
    TCHK    n_sn_z, 0
    mov     rdi, rbx
    call    sniffer_dig_is_digging
    TCHK    n_sn_z, 0
    mov     rdi, rbx
    call    sniffer_dig_tick
    TCHK    n_sn_tk0, 0
    mov     rdi, rbx
    call    sniffer_dig_start
    TCHK    n_sn_st, 1
    mov     rdi, rbx
    call    sniffer_dig_get_state
    TCHK    n_sn_st1, 1
    mov     rdi, rbx
    call    sniffer_dig_get_timer
    TCHK    n_sn_tm400, 400
    mov     rdi, rbx
    call    sniffer_dig_is_digging
    TCHK    n_sn_dg0, 0
    mov     rdi, rbx
    call    sniffer_dig_start
    TCHK    n_sn_st2, 0
    mov     r14d, 399
.Lsn_loop1:
    mov     rdi, rbx
    call    sniffer_dig_tick
    dec     r14d
    jnz     .Lsn_loop1
    TCHK    n_sn_tk399, 0
    mov     rdi, rbx
    call    sniffer_dig_get_timer
    TCHK    n_sn_t400b, 1
    mov     rdi, rbx
    call    sniffer_dig_tick
    TCHK    n_sn_tk400, 0
    mov     rdi, rbx
    call    sniffer_dig_get_state
    TCHK    n_sn_st2b, 2
    mov     rdi, rbx
    call    sniffer_dig_get_timer
    TCHK    n_sn_tm4800, 4800
    mov     r14d, 4799
.Lsn_loop2:
    mov     rdi, rbx
    call    sniffer_dig_tick
    dec     r14d
    jnz     .Lsn_loop2
    TCHK    n_sn_tk4799, 0
    mov     rdi, rbx
    call    sniffer_dig_get_timer
    TCHK    n_sn_t4801, 1
    mov     rdi, rbx
    call    sniffer_dig_tick
    TCHK    n_sn_tk4800, 0
    mov     rdi, rbx
    call    sniffer_dig_get_state
    TCHK    n_sn_st3, 3
    mov     rdi, rbx
    call    sniffer_dig_get_timer
    TCHK    n_sn_tm1200, 1200
    mov     rdi, rbx
    call    sniffer_dig_is_digging
    TCHK    n_sn_dg1, 1
    mov     r14d, 1199
.Lsn_loop3:
    mov     rdi, rbx
    call    sniffer_dig_tick
    dec     r14d
    jnz     .Lsn_loop3
    TCHK    n_sn_tk1199, 0
    mov     rdi, rbx
    call    sniffer_dig_get_timer
    TCHK    n_sn_t1201, 1
    mov     rdi, rbx
    call    sniffer_dig_tick
    TCHK    n_sn_done, 1
    mov     rdi, rbx
    call    sniffer_dig_get_state
    TCHK    n_sn_st0, 0
    mov     rdi, rbx
    call    sniffer_dig_get_timer
    TCHK    n_sn_t0, 0
    mov     rdi, rbx
    call    sniffer_dig_tick
    TCHK    n_sn_tk0b, 0
    mov     rdi, rbx
    call    sniffer_dig_reset
    TCHK    n_sn_rs, 1
    mov     rdi, rbx
    call    sniffer_dig_get_state
    TCHK    n_sn_rs0, 0
    mov     rdi, rbx
    call    sniffer_dig_get_timer
    TCHK    n_sn_rs0, 0
    xor     edi, edi
    call    sniffer_dig_get_state
    TCHK    n_sn_gn, -1
    xor     edi, edi
    call    sniffer_dig_get_timer
    TCHK    n_sn_gn, -1
    xor     edi, edi
    call    sniffer_dig_is_digging
    TCHK    n_sn_dgn, 0
    xor     edi, edi
    call    sniffer_dig_start
    TCHK    n_sn_stn, 0
    xor     edi, edi
    call    sniffer_dig_tick
    TCHK    n_sn_tkn, -1
    xor     edi, edi
    call    sniffer_dig_reset
    TCHK    n_sn_rsn, 0
    call    sniffer_dig_create
    mov     rbx, rax
    mov     rdi, rbx
    call    sniffer_dig_start
    call    sniffer_dig_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    sniffer_dig_copy
    TCHK    n_sn_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    sniffer_dig_copy
    TCHK    n_sn_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    sniffer_dig_equals
    TCHK    n_sn_eq, 1
    mov     rdi, r12
    call    sniffer_dig_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    sniffer_dig_equals
    TCHK    n_sn_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    sniffer_dig_copy
    TCHK    n_sn_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16t_buf]
    mov     edx, 24
    call    sniffer_dig_serialize
    TCHK    n_sn_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16t_buf]
    mov     edx, 23
    call    sniffer_dig_serialize
    TCHK    n_sn_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16t_buf]
    mov     edx, 24
    call    sniffer_dig_serialize
    TCHK    n_sn_ser, 24
    mov     eax, dword ptr [rip + s16t_buf]
    TCHK    n_sn_mg, 0x31464E53
    mov     eax, dword ptr [rip + s16t_buf + 4]
    TCHK    n_sn_ss, 1
    mov     eax, dword ptr [rip + s16t_buf + 8]
    TCHK    n_sn_stime, 400
    mov     eax, dword ptr [rip + s16t_buf + 12]
    TCHK    n_sn_sr1, 0
    mov     eax, dword ptr [rip + s16t_buf + 16]
    TCHK    n_sn_sr2, 0
    mov     eax, dword ptr [rip + s16t_buf + 20]
    TCHK    n_sn_sr3, 0
    call    sniffer_dig_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    sniffer_dig_copy
    mov     dword ptr [r13 + 0], 4
    mov     rdi, r13
    lea     rsi, [rip + s16t_buf2]
    mov     edx, 24
    call    sniffer_dig_serialize
    TCHK    n_sn_sb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    sniffer_dig_copy
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    mov     rdi, r13
    lea     rsi, [rip + s16t_buf2]
    mov     edx, 24
    call    sniffer_dig_serialize
    TCHK    n_sn_sb2, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    sniffer_dig_copy
    mov     dword ptr [r13 + 4], 401
    mov     rdi, r13
    lea     rsi, [rip + s16t_buf2]
    mov     edx, 24
    call    sniffer_dig_serialize
    TCHK    n_sn_sb3, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    sniffer_dig_copy
    mov     dword ptr [r13 + 0], 2
    mov     dword ptr [r13 + 4], 4801
    mov     rdi, r13
    lea     rsi, [rip + s16t_buf2]
    mov     edx, 24
    call    sniffer_dig_serialize
    TCHK    n_sn_sb4, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    sniffer_dig_copy
    mov     dword ptr [r13 + 0], 3
    mov     dword ptr [r13 + 4], 1201
    mov     rdi, r13
    lea     rsi, [rip + s16t_buf2]
    mov     edx, 24
    call    sniffer_dig_serialize
    TCHK    n_sn_sb5, 0
    lea     rdi, [rip + s16t_buf]
    mov     esi, 23
    call    sniffer_dig_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sn_den]
    call    t16t_chk
    lea     rdi, [rip + s16t_buf2]
    lea     rsi, [rip + s16t_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16t_buf2], 0x31464E54
    lea     rdi, [rip + s16t_buf2]
    mov     esi, 24
    call    sniffer_dig_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sn_dem]
    call    t16t_chk
    lea     rdi, [rip + s16t_buf2]
    lea     rsi, [rip + s16t_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16t_buf2 + 4], 4
    lea     rdi, [rip + s16t_buf2]
    mov     esi, 24
    call    sniffer_dig_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sn_de1]
    call    t16t_chk
    lea     rdi, [rip + s16t_buf2]
    lea     rsi, [rip + s16t_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16t_buf2 + 4], 0
    mov     dword ptr [rip + s16t_buf2 + 8], 1
    lea     rdi, [rip + s16t_buf2]
    mov     esi, 24
    call    sniffer_dig_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sn_de2]
    call    t16t_chk
    lea     rdi, [rip + s16t_buf2]
    lea     rsi, [rip + s16t_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16t_buf2 + 8], 401
    lea     rdi, [rip + s16t_buf2]
    mov     esi, 24
    call    sniffer_dig_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sn_de3]
    call    t16t_chk
    lea     rdi, [rip + s16t_buf]
    mov     esi, 24
    call    sniffer_dig_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_sn_de]
    call    t16t_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    sniffer_dig_equals
    TCHK    n_sn_deeq, 1
    mov     rdi, rbx
    call    sniffer_dig_clear
    mov     rdi, rbx
    call    sniffer_dig_get_state
    TCHK    n_sn_clr, 0
    mov     rdi, rbx
    call    sniffer_dig_get_timer
    TCHK    n_sn_clr, 0

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
