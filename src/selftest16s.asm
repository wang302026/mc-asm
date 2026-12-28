.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 16 batch S selftests:
#   campfire_cook, redstone_delay, target_block, bubble_column
# ---------------------------------------------------------------------------

.macro SCHK lbl, val
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16s_chk
.endm

.section .bss
.align 16
s16s_buf:  .skip 64
s16s_buf2: .skip 64

.section .rodata
# campfire_cook
n_ck_cr2:  .asciz "campfire.create.lit2_null"
n_ck_cre:  .asciz "campfire.create.nonnull"
n_ck_z:    .asciz "campfire.create.zero"
n_ck_tk1:  .asciz "campfire.tick.first_returns0"
n_ck_p1:   .asciz "campfire.tick.progress1"
n_ck_sl0:  .asciz "campfire.set_lit.same0"
n_ck_sl2:  .asciz "campfire.set_lit.bad0"
n_ck_sl:   .asciz "campfire.set_lit.off1"
n_ck_lit0: .asciz "campfire.set_lit.lit0"
n_ck_tk0:  .asciz "campfire.tick.unlit0"
n_ck_p1b:  .asciz "campfire.tick.unlit_progress_kept1"
n_ck_sl1:  .asciz "campfire.set_lit.on1"
n_ck_tk98: .asciz "campfire.tick98.still0"
n_ck_tk99: .asciz "campfire.tick99.done1"
n_ck_p100: .asciz "campfire.tick99.progress100"
n_ck_done: .asciz "campfire.tick99.is_done1"
n_ck_tkfull: .asciz "campfire.tick.full0"
n_ck_co:   .asciz "campfire.collect.1"
n_ck_p0:   .asciz "campfire.collect.progress0"
n_ck_co2:  .asciz "campfire.collect.again0"
n_ck_rs:   .asciz "campfire.reset.1"
n_ck_rs0:  .asciz "campfire.reset.zero"
n_ck_gn:   .asciz "campfire.gets.null_m1"
n_ck_fln:  .asciz "campfire.flags.null0"
n_ck_sln:  .asciz "campfire.set_lit.null0"
n_ck_tkn:  .asciz "campfire.tick.null_m1"
n_ck_con:  .asciz "campfire.collect.null0"
n_ck_rsn:  .asciz "campfire.reset.null0"
n_ck_cpn:  .asciz "campfire.copy.null0"
n_ck_cp:   .asciz "campfire.copy.1"
n_ck_eq:   .asciz "campfire.copy.equals1"
n_ck_eq0:  .asciz "campfire.mutated.equals0"
n_ck_cp2:  .asciz "campfire.copy.restore1"
n_ck_sern: .asciz "campfire.ser.null0"
n_ck_serc: .asciz "campfire.ser.cap23_0"
n_ck_ser:  .asciz "campfire.ser.len24"
n_ck_mg:   .asciz "campfire.ser.magic"
n_ck_sp:   .asciz "campfire.ser.progress3"
n_ck_serl: .asciz "campfire.ser.lit1"
n_ck_sr1:  .asciz "campfire.ser.res12_0"
n_ck_sr2:  .asciz "campfire.ser.res16_0"
n_ck_sr3:  .asciz "campfire.ser.res20_0"
n_ck_sb1:  .asciz "campfire.ser.progress101_0"
n_ck_sb2:  .asciz "campfire.ser.lit2_0"
n_ck_den:  .asciz "campfire.deser.len23_0"
n_ck_dem:  .asciz "campfire.deser.magic0"
n_ck_de1:  .asciz "campfire.deser.progress101_0"
n_ck_de2:  .asciz "campfire.deser.lit2_0"
n_ck_de:   .asciz "campfire.deser.ok"
n_ck_deeq: .asciz "campfire.deser.equals1"
n_ck_clr:  .asciz "campfire.clear.resets"

# redstone_delay
n_rd_cr0:  .asciz "repeater.create.delay0_null"
n_rd_cr5:  .asciz "repeater.create.delay5_null"
n_rd_cre:  .asciz "repeater.create.nonnull"
n_rd_d2:   .asciz "repeater.create.delay2"
n_rd_z:    .asciz "repeater.create.zero"
n_rd_sd0:  .asciz "repeater.set_delay.0_0"
n_rd_sd5:  .asciz "repeater.set_delay.5_0"
n_rd_sd3:  .asciz "repeater.set_delay.3_1"
n_rd_d3:   .asciz "repeater.set_delay.delay3"
n_rd_sd3b: .asciz "repeater.set_delay.same0"
n_rd_sp2:  .asciz "repeater.set_powered.2_0"
n_rd_sp1:  .asciz "repeater.set_powered.1_1"
n_rd_pw1:  .asciz "repeater.set_powered.powered1"
n_rd_t0:   .asciz "repeater.set_powered.ticks0"
n_rd_sp1b: .asciz "repeater.set_powered.same0"
n_rd_sp0:  .asciz "repeater.set_powered.0_1"
n_rd_sp1c: .asciz "repeater.set_powered.again1"
n_rd_t3:   .asciz "repeater.set_powered.ticks3"
n_rd_slk2: .asciz "repeater.set_locked.2_0"
n_rd_slk1: .asciz "repeater.set_locked.1_1"
n_rd_spl:  .asciz "repeater.set_powered.locked0"
n_rd_pw1b: .asciz "repeater.set_powered.locked_kept1"
n_rd_t3b:  .asciz "repeater.set_powered.locked_ticks3"
n_rd_tkl:  .asciz "repeater.tick.locked0"
n_rd_slk0: .asciz "repeater.set_locked.off1"
n_rd_tk2:  .asciz "repeater.tick.ticks2"
n_rd_tk1:  .asciz "repeater.tick.ticks1"
n_rd_sd1:  .asciz "repeater.set_delay.1_1"
n_rd_t1:   .asciz "repeater.set_delay.ticks_clamped1"
n_rd_tkend: .asciz "repeater.tick.end1"
n_rd_tk0:  .asciz "repeater.tick.after_end0"
n_rd_off:  .asciz "repeater.set_powered.off1"
n_rd_rs:   .asciz "repeater.reset.1"
n_rd_rs0:  .asciz "repeater.reset.delay1_zero"
n_rd_gn:   .asciz "repeater.gets.null_m1"
n_rd_fln:  .asciz "repeater.flags.null0"
n_rd_sdn:  .asciz "repeater.set_delay.null0"
n_rd_spn:  .asciz "repeater.set_powered.null0"
n_rd_sln:  .asciz "repeater.set_locked.null0"
n_rd_tkn:  .asciz "repeater.tick.null_m1"
n_rd_rsn:  .asciz "repeater.reset.null0"
n_rd_cpn:  .asciz "repeater.copy.null0"
n_rd_cp:   .asciz "repeater.copy.1"
n_rd_eq:   .asciz "repeater.copy.equals1"
n_rd_eq0:  .asciz "repeater.mutated.equals0"
n_rd_cp2:  .asciz "repeater.copy.restore1"
n_rd_sern: .asciz "repeater.ser.null0"
n_rd_serc: .asciz "repeater.ser.cap23_0"
n_rd_ser:  .asciz "repeater.ser.len24"
n_rd_mg:   .asciz "repeater.ser.magic"
n_rd_sd:   .asciz "repeater.ser.delay4"
n_rd_sp:   .asciz "repeater.ser.powered0"
n_rd_sl:   .asciz "repeater.ser.locked0"
n_rd_st:   .asciz "repeater.ser.ticks4"
n_rd_sr:   .asciz "repeater.ser.res20_0"
n_rd_sb1:  .asciz "repeater.ser.delay0_0"
n_rd_sb2:  .asciz "repeater.ser.delay5_0"
n_rd_sb3:  .asciz "repeater.ser.powered_ticks1_0"
n_rd_sb4:  .asciz "repeater.ser.locked2_0"
n_rd_den:  .asciz "repeater.deser.len23_0"
n_rd_dem:  .asciz "repeater.deser.magic0"
n_rd_de1:  .asciz "repeater.deser.delay0_0"
n_rd_de2:  .asciz "repeater.deser.powered_ticks1_0"
n_rd_de3:  .asciz "repeater.deser.locked2_0"
n_rd_de:   .asciz "repeater.deser.ok"
n_rd_deeq: .asciz "repeater.deser.equals1"
n_rd_clr:  .asciz "repeater.clear.resets"

# target_block
n_tb_cre:  .asciz "target.create.nonnull"
n_tb_z:    .asciz "target.create.zero"
n_tb_h0:   .asciz "target.hit.0_invalid"
n_tb_h16:  .asciz "target.hit.16_invalid"
n_tb_h7:   .asciz "target.hit.7_returns7"
n_tb_p7:   .asciz "target.hit.power7"
n_tb_cd4:  .asciz "target.hit.cooldown4"
n_tb_h3:   .asciz "target.hit.lower_keeps7"
n_tb_tk3:  .asciz "target.tick3.still0"
n_tb_cd1:  .asciz "target.tick3.cooldown1"
n_tb_tk4:  .asciz "target.tick4.expires1"
n_tb_p0:   .asciz "target.tick4.power0"
n_tb_cd0:  .asciz "target.tick4.cooldown0"
n_tb_tk0:  .asciz "target.tick.after_expire0"
n_tb_h15:  .asciz "target.hit.15_returns15"
n_tb_t4a:  .asciz "target.hit15.tick4_expires1"
n_tb_rs:   .asciz "target.reset.1"
n_tb_rs0:  .asciz "target.reset.zero"
n_tb_gn:   .asciz "target.gets.null_m1"
n_tb_hn:   .asciz "target.hit.null_m1"
n_tb_tkn:  .asciz "target.tick.null_m1"
n_tb_rsn:  .asciz "target.reset.null0"
n_tb_cpn:  .asciz "target.copy.null0"
n_tb_cp:   .asciz "target.copy.1"
n_tb_eq:   .asciz "target.copy.equals1"
n_tb_eq0:  .asciz "target.mutated.equals0"
n_tb_cp2:  .asciz "target.copy.restore1"
n_tb_sern: .asciz "target.ser.null0"
n_tb_serc: .asciz "target.ser.cap23_0"
n_tb_ser:  .asciz "target.ser.len24"
n_tb_mg:   .asciz "target.ser.magic"
n_tb_sp:   .asciz "target.ser.power9"
n_tb_sc:   .asciz "target.ser.cooldown4"
n_tb_sr1:  .asciz "target.ser.res12_0"
n_tb_sr2:  .asciz "target.ser.res16_0"
n_tb_sr3:  .asciz "target.ser.res20_0"
n_tb_sb1:  .asciz "target.ser.power16_0"
n_tb_sb2:  .asciz "target.ser.power0_cd1_0"
n_tb_sb3:  .asciz "target.ser.cd5_0"
n_tb_den:  .asciz "target.deser.len23_0"
n_tb_dem:  .asciz "target.deser.magic0"
n_tb_de1:  .asciz "target.deser.power16_0"
n_tb_de2:  .asciz "target.deser.power0_cd1_0"
n_tb_de:   .asciz "target.deser.ok"
n_tb_deeq: .asciz "target.deser.equals1"
n_tb_clr:  .asciz "target.clear.resets"

# bubble_column
n_bc_cr2:  .asciz "bubble.create.dir2_null"
n_bc_cre:  .asciz "bubble.create.nonnull"
n_bc_d1:   .asciz "bubble.create.direction1"
n_bc_z:    .asciz "bubble.create.drag0"
n_bc_acc:  .asciz "bubble.accumulate.returns1to5"
n_bc_d5:   .asciz "bubble.accumulate.drag5"
n_bc_acc6: .asciz "bubble.accumulate.at_max_m1"
n_bc_rel:  .asciz "bubble.release.returns4"
n_bc_sd1:  .asciz "bubble.set_direction.same0"
n_bc_sd2:  .asciz "bubble.set_direction.2_0"
n_bc_sd0:  .asciz "bubble.set_direction.0_1"
n_bc_dir0: .asciz "bubble.set_direction.direction0"
n_bc_rel1: .asciz "bubble.release.to0"
n_bc_rel0: .asciz "bubble.release.empty_m1"
n_bc_rs:   .asciz "bubble.reset.1"
n_bc_rs0:  .asciz "bubble.reset.zero"
n_bc_gn:   .asciz "bubble.gets.null_m1"
n_bc_accn: .asciz "bubble.accumulate.null_m1"
n_bc_reln: .asciz "bubble.release.null_m1"
n_bc_sdn:  .asciz "bubble.set_direction.null0"
n_bc_rsn:  .asciz "bubble.reset.null0"
n_bc_cpn:  .asciz "bubble.copy.null0"
n_bc_cp:   .asciz "bubble.copy.1"
n_bc_eq:   .asciz "bubble.copy.equals1"
n_bc_eq0:  .asciz "bubble.mutated.equals0"
n_bc_cp2:  .asciz "bubble.copy.restore1"
n_bc_sern: .asciz "bubble.ser.null0"
n_bc_serc: .asciz "bubble.ser.cap23_0"
n_bc_ser:  .asciz "bubble.ser.len24"
n_bc_mg:   .asciz "bubble.ser.magic"
n_bc_sdr:  .asciz "bubble.ser.drag2"
n_bc_sdir: .asciz "bubble.ser.dir1"
n_bc_sr1:  .asciz "bubble.ser.res12_0"
n_bc_sr2:  .asciz "bubble.ser.res16_0"
n_bc_sr3:  .asciz "bubble.ser.res20_0"
n_bc_sb1:  .asciz "bubble.ser.drag6_0"
n_bc_sb2:  .asciz "bubble.ser.dir2_0"
n_bc_den:  .asciz "bubble.deser.len23_0"
n_bc_dem:  .asciz "bubble.deser.magic0"
n_bc_de1:  .asciz "bubble.deser.drag6_0"
n_bc_de2:  .asciz "bubble.deser.dir2_0"
n_bc_de:   .asciz "bubble.deser.ok"
n_bc_deeq: .asciz "bubble.deser.equals1"
n_bc_clr:  .asciz "bubble.clear.resets"

.section .text

.type t16s_chk, @function
t16s_chk:
    jmp     rt_check_eq

.global selftest16s_main
.type selftest16s_main, @function
selftest16s_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ================================= campfire_cook ===========================
    mov     edi, 2
    call    campfire_cook_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ck_cr2]
    call    t16s_chk
    mov     edi, 1
    call    campfire_cook_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ck_cre]
    call    t16s_chk
    mov     rdi, rbx
    call    campfire_cook_get_progress
    SCHK    n_ck_z, 0
    mov     rdi, rbx
    call    campfire_cook_is_done
    SCHK    n_ck_z, 0
    mov     rdi, rbx
    call    campfire_cook_tick
    SCHK    n_ck_tk1, 0
    mov     rdi, rbx
    call    campfire_cook_get_progress
    SCHK    n_ck_p1, 1
    mov     rdi, rbx
    mov     esi, 1
    call    campfire_cook_set_lit
    SCHK    n_ck_sl0, 0
    mov     rdi, rbx
    mov     esi, 2
    call    campfire_cook_set_lit
    SCHK    n_ck_sl2, 0
    mov     rdi, rbx
    xor     esi, esi
    call    campfire_cook_set_lit
    SCHK    n_ck_sl, 1
    mov     rdi, rbx
    call    campfire_cook_is_lit
    SCHK    n_ck_lit0, 0
    mov     rdi, rbx
    call    campfire_cook_tick
    SCHK    n_ck_tk0, 0
    mov     rdi, rbx
    call    campfire_cook_get_progress
    SCHK    n_ck_p1b, 1
    mov     rdi, rbx
    mov     esi, 1
    call    campfire_cook_set_lit
    SCHK    n_ck_sl1, 1
    mov     r14d, 98
.Lck_loop:
    mov     rdi, rbx
    call    campfire_cook_tick
    dec     r14d
    jnz     .Lck_loop
    SCHK    n_ck_tk98, 0
    mov     rdi, rbx
    call    campfire_cook_tick
    SCHK    n_ck_tk99, 1
    mov     rdi, rbx
    call    campfire_cook_get_progress
    SCHK    n_ck_p100, 100
    mov     rdi, rbx
    call    campfire_cook_is_done
    SCHK    n_ck_done, 1
    mov     rdi, rbx
    call    campfire_cook_tick
    SCHK    n_ck_tkfull, 0
    mov     rdi, rbx
    call    campfire_cook_collect
    SCHK    n_ck_co, 1
    mov     rdi, rbx
    call    campfire_cook_get_progress
    SCHK    n_ck_p0, 0
    mov     rdi, rbx
    call    campfire_cook_collect
    SCHK    n_ck_co2, 0
    mov     rdi, rbx
    call    campfire_cook_reset
    SCHK    n_ck_rs, 1
    mov     rdi, rbx
    call    campfire_cook_get_progress
    SCHK    n_ck_rs0, 0
    mov     rdi, rbx
    call    campfire_cook_is_lit
    SCHK    n_ck_rs0, 0
    xor     edi, edi
    call    campfire_cook_get_progress
    SCHK    n_ck_gn, -1
    xor     edi, edi
    call    campfire_cook_is_lit
    SCHK    n_ck_fln, 0
    xor     edi, edi
    call    campfire_cook_is_done
    SCHK    n_ck_fln, 0
    xor     edi, edi
    mov     esi, 1
    call    campfire_cook_set_lit
    SCHK    n_ck_sln, 0
    xor     edi, edi
    call    campfire_cook_tick
    SCHK    n_ck_tkn, -1
    xor     edi, edi
    call    campfire_cook_collect
    SCHK    n_ck_con, 0
    xor     edi, edi
    call    campfire_cook_reset
    SCHK    n_ck_rsn, 0
    mov     edi, 1
    call    campfire_cook_create
    mov     rbx, rax
    mov     r14d, 3
.Lck_loop2:
    mov     rdi, rbx
    call    campfire_cook_tick
    dec     r14d
    jnz     .Lck_loop2
    xor     edi, edi
    call    campfire_cook_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    campfire_cook_copy
    SCHK    n_ck_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    campfire_cook_copy
    SCHK    n_ck_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    campfire_cook_equals
    SCHK    n_ck_eq, 1
    mov     rdi, r12
    call    campfire_cook_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    campfire_cook_equals
    SCHK    n_ck_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    campfire_cook_copy
    SCHK    n_ck_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16s_buf]
    mov     edx, 24
    call    campfire_cook_serialize
    SCHK    n_ck_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16s_buf]
    mov     edx, 23
    call    campfire_cook_serialize
    SCHK    n_ck_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16s_buf]
    mov     edx, 24
    call    campfire_cook_serialize
    SCHK    n_ck_ser, 24
    mov     eax, dword ptr [rip + s16s_buf]
    SCHK    n_ck_mg, 0x31504B43
    mov     eax, dword ptr [rip + s16s_buf + 4]
    SCHK    n_ck_sp, 3
    mov     eax, dword ptr [rip + s16s_buf + 8]
    SCHK    n_ck_serl, 1
    mov     eax, dword ptr [rip + s16s_buf + 12]
    SCHK    n_ck_sr1, 0
    mov     eax, dword ptr [rip + s16s_buf + 16]
    SCHK    n_ck_sr2, 0
    mov     eax, dword ptr [rip + s16s_buf + 20]
    SCHK    n_ck_sr3, 0
    mov     edi, 0
    call    campfire_cook_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    campfire_cook_copy
    mov     dword ptr [r13 + 0], 101
    mov     rdi, r13
    lea     rsi, [rip + s16s_buf2]
    mov     edx, 24
    call    campfire_cook_serialize
    SCHK    n_ck_sb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    campfire_cook_copy
    mov     dword ptr [r13 + 4], 2
    mov     rdi, r13
    lea     rsi, [rip + s16s_buf2]
    mov     edx, 24
    call    campfire_cook_serialize
    SCHK    n_ck_sb2, 0
    lea     rdi, [rip + s16s_buf]
    mov     esi, 23
    call    campfire_cook_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ck_den]
    call    t16s_chk
    lea     rdi, [rip + s16s_buf2]
    lea     rsi, [rip + s16s_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16s_buf2], 0x31504B44
    lea     rdi, [rip + s16s_buf2]
    mov     esi, 24
    call    campfire_cook_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ck_dem]
    call    t16s_chk
    lea     rdi, [rip + s16s_buf2]
    lea     rsi, [rip + s16s_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16s_buf2 + 4], 101
    lea     rdi, [rip + s16s_buf2]
    mov     esi, 24
    call    campfire_cook_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ck_de1]
    call    t16s_chk
    lea     rdi, [rip + s16s_buf2]
    lea     rsi, [rip + s16s_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16s_buf2 + 8], 2
    lea     rdi, [rip + s16s_buf2]
    mov     esi, 24
    call    campfire_cook_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ck_de2]
    call    t16s_chk
    lea     rdi, [rip + s16s_buf]
    mov     esi, 24
    call    campfire_cook_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ck_de]
    call    t16s_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    campfire_cook_equals
    SCHK    n_ck_deeq, 1
    mov     rdi, rbx
    call    campfire_cook_clear
    mov     rdi, rbx
    call    campfire_cook_get_progress
    SCHK    n_ck_clr, 0
    mov     rdi, rbx
    call    campfire_cook_is_lit
    SCHK    n_ck_clr, 0

# ================================= redstone_delay =========================
    xor     edi, edi
    call    redstone_delay_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_rd_cr0]
    call    t16s_chk
    mov     edi, 5
    call    redstone_delay_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_rd_cr5]
    call    t16s_chk
    mov     edi, 2
    call    redstone_delay_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_rd_cre]
    call    t16s_chk
    mov     rdi, rbx
    call    redstone_delay_get_delay
    SCHK    n_rd_d2, 2
    mov     rdi, rbx
    call    redstone_delay_get_ticks
    SCHK    n_rd_z, 0
    mov     rdi, rbx
    call    redstone_delay_is_powered
    SCHK    n_rd_z, 0
    mov     rdi, rbx
    call    redstone_delay_is_locked
    SCHK    n_rd_z, 0
    mov     rdi, rbx
    xor     esi, esi
    call    redstone_delay_set_delay
    SCHK    n_rd_sd0, 0
    mov     rdi, rbx
    mov     esi, 5
    call    redstone_delay_set_delay
    SCHK    n_rd_sd5, 0
    mov     rdi, rbx
    mov     esi, 3
    call    redstone_delay_set_delay
    SCHK    n_rd_sd3, 1
    mov     rdi, rbx
    call    redstone_delay_get_delay
    SCHK    n_rd_d3, 3
    mov     rdi, rbx
    mov     esi, 3
    call    redstone_delay_set_delay
    SCHK    n_rd_sd3b, 0
    mov     rdi, rbx
    mov     esi, 2
    call    redstone_delay_set_powered
    SCHK    n_rd_sp2, 0
    mov     rdi, rbx
    mov     esi, 1
    call    redstone_delay_set_powered
    SCHK    n_rd_sp1, 1
    mov     rdi, rbx
    call    redstone_delay_is_powered
    SCHK    n_rd_pw1, 1
    mov     rdi, rbx
    call    redstone_delay_get_ticks
    SCHK    n_rd_t0, 0
    mov     rdi, rbx
    mov     esi, 1
    call    redstone_delay_set_powered
    SCHK    n_rd_sp1b, 0
    mov     rdi, rbx
    xor     esi, esi
    call    redstone_delay_set_powered
    SCHK    n_rd_sp0, 1
    mov     rdi, rbx
    call    redstone_delay_get_ticks
    SCHK    n_rd_t3, 3
    mov     rdi, rbx
    mov     esi, 1
    call    redstone_delay_set_powered
    SCHK    n_rd_sp1c, 1
    mov     rdi, rbx
    mov     esi, 2
    call    redstone_delay_set_locked
    SCHK    n_rd_slk2, 0
    mov     rdi, rbx
    mov     esi, 1
    call    redstone_delay_set_locked
    SCHK    n_rd_slk1, 1
    mov     rdi, rbx
    xor     esi, esi
    call    redstone_delay_set_powered
    SCHK    n_rd_spl, 0
    mov     rdi, rbx
    call    redstone_delay_is_powered
    SCHK    n_rd_pw1b, 1
    mov     rdi, rbx
    call    redstone_delay_get_ticks
    SCHK    n_rd_t0, 0
    mov     rdi, rbx
    call    redstone_delay_tick
    SCHK    n_rd_tkl, 0
    mov     rdi, rbx
    xor     esi, esi
    call    redstone_delay_set_locked
    SCHK    n_rd_slk0, 1
    mov     rdi, rbx
    xor     esi, esi
    call    redstone_delay_set_powered
    SCHK    n_rd_sp0, 1
    mov     rdi, rbx
    call    redstone_delay_tick
    SCHK    n_rd_tkl, 0
    mov     rdi, rbx
    call    redstone_delay_get_ticks
    SCHK    n_rd_tk2, 2
    mov     rdi, rbx
    call    redstone_delay_tick
    SCHK    n_rd_tkl, 0
    mov     rdi, rbx
    call    redstone_delay_get_ticks
    SCHK    n_rd_tk1, 1
    mov     rdi, rbx
    mov     esi, 1
    call    redstone_delay_set_delay
    SCHK    n_rd_sd1, 1
    mov     rdi, rbx
    call    redstone_delay_get_ticks
    SCHK    n_rd_t1, 1
    mov     rdi, rbx
    call    redstone_delay_tick
    SCHK    n_rd_tkend, 1
    mov     rdi, rbx
    call    redstone_delay_tick
    SCHK    n_rd_tk0, 0
    mov     rdi, rbx
    call    redstone_delay_reset
    SCHK    n_rd_rs, 1
    mov     rdi, rbx
    call    redstone_delay_get_delay
    SCHK    n_rd_rs0, 1
    mov     rdi, rbx
    call    redstone_delay_get_ticks
    SCHK    n_rd_rs0, 0
    xor     edi, edi
    call    redstone_delay_get_delay
    SCHK    n_rd_gn, -1
    xor     edi, edi
    call    redstone_delay_get_ticks
    SCHK    n_rd_gn, -1
    xor     edi, edi
    call    redstone_delay_is_powered
    SCHK    n_rd_fln, 0
    xor     edi, edi
    call    redstone_delay_is_locked
    SCHK    n_rd_fln, 0
    xor     edi, edi
    mov     esi, 1
    call    redstone_delay_set_delay
    SCHK    n_rd_sdn, 0
    xor     edi, edi
    mov     esi, 1
    call    redstone_delay_set_powered
    SCHK    n_rd_spn, 0
    xor     edi, edi
    mov     esi, 1
    call    redstone_delay_set_locked
    SCHK    n_rd_sln, 0
    xor     edi, edi
    call    redstone_delay_tick
    SCHK    n_rd_tkn, -1
    xor     edi, edi
    call    redstone_delay_reset
    SCHK    n_rd_rsn, 0
    mov     edi, 4
    call    redstone_delay_create
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, 1
    call    redstone_delay_set_powered
    mov     rdi, rbx
    xor     esi, esi
    call    redstone_delay_set_powered
    mov     edi, 1
    call    redstone_delay_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    redstone_delay_copy
    SCHK    n_rd_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    redstone_delay_copy
    SCHK    n_rd_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    redstone_delay_equals
    SCHK    n_rd_eq, 1
    mov     rdi, r12
    call    redstone_delay_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    redstone_delay_equals
    SCHK    n_rd_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    redstone_delay_copy
    SCHK    n_rd_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16s_buf]
    mov     edx, 24
    call    redstone_delay_serialize
    SCHK    n_rd_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16s_buf]
    mov     edx, 23
    call    redstone_delay_serialize
    SCHK    n_rd_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16s_buf]
    mov     edx, 24
    call    redstone_delay_serialize
    SCHK    n_rd_ser, 24
    mov     eax, dword ptr [rip + s16s_buf]
    SCHK    n_rd_mg, 0x31505352
    mov     eax, dword ptr [rip + s16s_buf + 4]
    SCHK    n_rd_sd, 4
    mov     eax, dword ptr [rip + s16s_buf + 8]
    SCHK    n_rd_sp, 0
    mov     eax, dword ptr [rip + s16s_buf + 12]
    SCHK    n_rd_sl, 0
    mov     eax, dword ptr [rip + s16s_buf + 16]
    SCHK    n_rd_st, 4
    mov     eax, dword ptr [rip + s16s_buf + 20]
    SCHK    n_rd_sr, 0
    mov     edi, 1
    call    redstone_delay_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    redstone_delay_copy
    mov     dword ptr [r13 + 0], 0
    mov     rdi, r13
    lea     rsi, [rip + s16s_buf2]
    mov     edx, 24
    call    redstone_delay_serialize
    SCHK    n_rd_sb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    redstone_delay_copy
    mov     dword ptr [r13 + 0], 5
    mov     rdi, r13
    lea     rsi, [rip + s16s_buf2]
    mov     edx, 24
    call    redstone_delay_serialize
    SCHK    n_rd_sb2, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    redstone_delay_copy
    mov     dword ptr [r13 + 4], 1
    mov     dword ptr [r13 + 12], 1
    mov     rdi, r13
    lea     rsi, [rip + s16s_buf2]
    mov     edx, 24
    call    redstone_delay_serialize
    SCHK    n_rd_sb3, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    redstone_delay_copy
    mov     dword ptr [r13 + 8], 2
    mov     rdi, r13
    lea     rsi, [rip + s16s_buf2]
    mov     edx, 24
    call    redstone_delay_serialize
    SCHK    n_rd_sb4, 0
    lea     rdi, [rip + s16s_buf]
    mov     esi, 23
    call    redstone_delay_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_rd_den]
    call    t16s_chk
    lea     rdi, [rip + s16s_buf2]
    lea     rsi, [rip + s16s_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16s_buf2], 0x31505353
    lea     rdi, [rip + s16s_buf2]
    mov     esi, 24
    call    redstone_delay_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_rd_dem]
    call    t16s_chk
    lea     rdi, [rip + s16s_buf2]
    lea     rsi, [rip + s16s_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16s_buf2 + 4], 0
    lea     rdi, [rip + s16s_buf2]
    mov     esi, 24
    call    redstone_delay_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_rd_de1]
    call    t16s_chk
    lea     rdi, [rip + s16s_buf2]
    lea     rsi, [rip + s16s_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16s_buf2 + 8], 1
    mov     dword ptr [rip + s16s_buf2 + 16], 1
    lea     rdi, [rip + s16s_buf2]
    mov     esi, 24
    call    redstone_delay_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_rd_de2]
    call    t16s_chk
    lea     rdi, [rip + s16s_buf2]
    lea     rsi, [rip + s16s_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16s_buf2 + 12], 2
    lea     rdi, [rip + s16s_buf2]
    mov     esi, 24
    call    redstone_delay_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_rd_de3]
    call    t16s_chk
    lea     rdi, [rip + s16s_buf]
    mov     esi, 24
    call    redstone_delay_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_rd_de]
    call    t16s_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    redstone_delay_equals
    SCHK    n_rd_deeq, 1
    mov     rdi, rbx
    call    redstone_delay_clear
    mov     rdi, rbx
    call    redstone_delay_get_delay
    SCHK    n_rd_clr, 0
    mov     rdi, rbx
    call    redstone_delay_is_powered
    SCHK    n_rd_clr, 0

# ================================= target_block ===========================
    call    target_block_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_tb_cre]
    call    t16s_chk
    mov     rdi, rbx
    call    target_block_get_power
    SCHK    n_tb_z, 0
    mov     rdi, rbx
    call    target_block_get_cooldown
    SCHK    n_tb_z, 0
    mov     rdi, rbx
    xor     esi, esi
    call    target_block_hit
    SCHK    n_tb_h0, -1
    mov     rdi, rbx
    mov     esi, 16
    call    target_block_hit
    SCHK    n_tb_h16, -1
    mov     rdi, rbx
    mov     esi, 7
    call    target_block_hit
    SCHK    n_tb_h7, 7
    mov     rdi, rbx
    call    target_block_get_power
    SCHK    n_tb_p7, 7
    mov     rdi, rbx
    call    target_block_get_cooldown
    SCHK    n_tb_cd4, 4
    mov     rdi, rbx
    mov     esi, 3
    call    target_block_hit
    SCHK    n_tb_h3, 7
    mov     r14d, 3
.Ltb_loop:
    mov     rdi, rbx
    call    target_block_tick
    dec     r14d
    jnz     .Ltb_loop
    SCHK    n_tb_tk3, 0
    mov     rdi, rbx
    call    target_block_get_cooldown
    SCHK    n_tb_cd1, 1
    mov     rdi, rbx
    call    target_block_tick
    SCHK    n_tb_tk4, 1
    mov     rdi, rbx
    call    target_block_get_power
    SCHK    n_tb_p0, 0
    mov     rdi, rbx
    call    target_block_get_cooldown
    SCHK    n_tb_cd0, 0
    mov     rdi, rbx
    call    target_block_tick
    SCHK    n_tb_tk0, 0
    mov     rdi, rbx
    mov     esi, 15
    call    target_block_hit
    SCHK    n_tb_h15, 15
    mov     r14d, 4
.Ltb_loop2:
    mov     rdi, rbx
    call    target_block_tick
    dec     r14d
    jnz     .Ltb_loop2
    SCHK    n_tb_t4a, 1
    mov     rdi, rbx
    call    target_block_reset
    SCHK    n_tb_rs, 1
    mov     rdi, rbx
    call    target_block_get_power
    SCHK    n_tb_rs0, 0
    mov     rdi, rbx
    call    target_block_get_cooldown
    SCHK    n_tb_rs0, 0
    xor     edi, edi
    call    target_block_get_power
    SCHK    n_tb_gn, -1
    xor     edi, edi
    call    target_block_get_cooldown
    SCHK    n_tb_gn, -1
    xor     edi, edi
    mov     esi, 1
    call    target_block_hit
    SCHK    n_tb_hn, -1
    xor     edi, edi
    call    target_block_tick
    SCHK    n_tb_tkn, -1
    xor     edi, edi
    call    target_block_reset
    SCHK    n_tb_rsn, 0
    call    target_block_create
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, 9
    call    target_block_hit
    call    target_block_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    target_block_copy
    SCHK    n_tb_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    target_block_copy
    SCHK    n_tb_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    target_block_equals
    SCHK    n_tb_eq, 1
    mov     rdi, r12
    call    target_block_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    target_block_equals
    SCHK    n_tb_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    target_block_copy
    SCHK    n_tb_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16s_buf]
    mov     edx, 24
    call    target_block_serialize
    SCHK    n_tb_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16s_buf]
    mov     edx, 23
    call    target_block_serialize
    SCHK    n_tb_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16s_buf]
    mov     edx, 24
    call    target_block_serialize
    SCHK    n_tb_ser, 24
    mov     eax, dword ptr [rip + s16s_buf]
    SCHK    n_tb_mg, 0x31544754
    mov     eax, dword ptr [rip + s16s_buf + 4]
    SCHK    n_tb_sp, 9
    mov     eax, dword ptr [rip + s16s_buf + 8]
    SCHK    n_tb_sc, 4
    mov     eax, dword ptr [rip + s16s_buf + 12]
    SCHK    n_tb_sr1, 0
    mov     eax, dword ptr [rip + s16s_buf + 16]
    SCHK    n_tb_sr2, 0
    mov     eax, dword ptr [rip + s16s_buf + 20]
    SCHK    n_tb_sr3, 0
    call    target_block_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    target_block_copy
    mov     dword ptr [r13 + 0], 16
    mov     rdi, r13
    lea     rsi, [rip + s16s_buf2]
    mov     edx, 24
    call    target_block_serialize
    SCHK    n_tb_sb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    target_block_copy
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    mov     rdi, r13
    lea     rsi, [rip + s16s_buf2]
    mov     edx, 24
    call    target_block_serialize
    SCHK    n_tb_sb2, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    target_block_copy
    mov     dword ptr [r13 + 4], 5
    mov     rdi, r13
    lea     rsi, [rip + s16s_buf2]
    mov     edx, 24
    call    target_block_serialize
    SCHK    n_tb_sb3, 0
    lea     rdi, [rip + s16s_buf]
    mov     esi, 23
    call    target_block_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_tb_den]
    call    t16s_chk
    lea     rdi, [rip + s16s_buf2]
    lea     rsi, [rip + s16s_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16s_buf2], 0x31544755
    lea     rdi, [rip + s16s_buf2]
    mov     esi, 24
    call    target_block_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_tb_dem]
    call    t16s_chk
    lea     rdi, [rip + s16s_buf2]
    lea     rsi, [rip + s16s_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16s_buf2 + 4], 16
    lea     rdi, [rip + s16s_buf2]
    mov     esi, 24
    call    target_block_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_tb_de1]
    call    t16s_chk
    lea     rdi, [rip + s16s_buf2]
    lea     rsi, [rip + s16s_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16s_buf2 + 4], 0
    mov     dword ptr [rip + s16s_buf2 + 8], 1
    lea     rdi, [rip + s16s_buf2]
    mov     esi, 24
    call    target_block_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_tb_de2]
    call    t16s_chk
    lea     rdi, [rip + s16s_buf]
    mov     esi, 24
    call    target_block_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_tb_de]
    call    t16s_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    target_block_equals
    SCHK    n_tb_deeq, 1
    mov     rdi, rbx
    call    target_block_clear
    mov     rdi, rbx
    call    target_block_get_power
    SCHK    n_tb_clr, 0
    mov     rdi, rbx
    call    target_block_get_cooldown
    SCHK    n_tb_clr, 0

# ================================= bubble_column ==========================
    mov     edi, 2
    call    bubble_column_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bc_cr2]
    call    t16s_chk
    mov     edi, 1
    call    bubble_column_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bc_cre]
    call    t16s_chk
    mov     rdi, rbx
    call    bubble_column_get_direction
    SCHK    n_bc_d1, 1
    mov     rdi, rbx
    call    bubble_column_get_drag
    SCHK    n_bc_z, 0
    mov     r14d, 5
.Lbc_loop:
    mov     rdi, rbx
    call    bubble_column_accumulate
    dec     r14d
    jnz     .Lbc_loop
    SCHK    n_bc_acc, 5
    mov     rdi, rbx
    call    bubble_column_get_drag
    SCHK    n_bc_d5, 5
    mov     rdi, rbx
    call    bubble_column_accumulate
    SCHK    n_bc_acc6, -1
    mov     rdi, rbx
    call    bubble_column_release
    SCHK    n_bc_rel, 4
    mov     rdi, rbx
    mov     esi, 1
    call    bubble_column_set_direction
    SCHK    n_bc_sd1, 0
    mov     rdi, rbx
    mov     esi, 2
    call    bubble_column_set_direction
    SCHK    n_bc_sd2, 0
    mov     rdi, rbx
    xor     esi, esi
    call    bubble_column_set_direction
    SCHK    n_bc_sd0, 1
    mov     rdi, rbx
    call    bubble_column_get_direction
    SCHK    n_bc_dir0, 0
    mov     rdi, rbx
    call    bubble_column_release
    mov     rdi, rbx
    call    bubble_column_release
    mov     rdi, rbx
    call    bubble_column_release
    mov     rdi, rbx
    call    bubble_column_release
    SCHK    n_bc_rel1, 0
    mov     rdi, rbx
    call    bubble_column_release
    SCHK    n_bc_rel0, -1
    mov     rdi, rbx
    call    bubble_column_reset
    SCHK    n_bc_rs, 1
    mov     rdi, rbx
    call    bubble_column_get_drag
    SCHK    n_bc_rs0, 0
    mov     rdi, rbx
    call    bubble_column_get_direction
    SCHK    n_bc_rs0, 0
    xor     edi, edi
    call    bubble_column_get_drag
    SCHK    n_bc_gn, -1
    xor     edi, edi
    call    bubble_column_get_direction
    SCHK    n_bc_gn, -1
    xor     edi, edi
    call    bubble_column_accumulate
    SCHK    n_bc_accn, -1
    xor     edi, edi
    call    bubble_column_release
    SCHK    n_bc_reln, -1
    xor     edi, edi
    mov     esi, 1
    call    bubble_column_set_direction
    SCHK    n_bc_sdn, 0
    xor     edi, edi
    call    bubble_column_reset
    SCHK    n_bc_rsn, 0
    mov     edi, 1
    call    bubble_column_create
    mov     rbx, rax
    mov     rdi, rbx
    call    bubble_column_accumulate
    mov     rdi, rbx
    call    bubble_column_accumulate
    mov     edi, 0
    call    bubble_column_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    bubble_column_copy
    SCHK    n_bc_cpn, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    bubble_column_copy
    SCHK    n_bc_cp, 1
    mov     rdi, r12
    mov     rsi, rbx
    call    bubble_column_equals
    SCHK    n_bc_eq, 1
    mov     rdi, r12
    call    bubble_column_accumulate
    mov     rdi, r12
    mov     rsi, rbx
    call    bubble_column_equals
    SCHK    n_bc_eq0, 0
    mov     rdi, r12
    mov     rsi, rbx
    call    bubble_column_copy
    SCHK    n_bc_cp2, 1
    xor     edi, edi
    lea     rsi, [rip + s16s_buf]
    mov     edx, 24
    call    bubble_column_serialize
    SCHK    n_bc_sern, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16s_buf]
    mov     edx, 23
    call    bubble_column_serialize
    SCHK    n_bc_serc, 0
    mov     rdi, rbx
    lea     rsi, [rip + s16s_buf]
    mov     edx, 24
    call    bubble_column_serialize
    SCHK    n_bc_ser, 24
    mov     eax, dword ptr [rip + s16s_buf]
    SCHK    n_bc_mg, 0x31425542
    mov     eax, dword ptr [rip + s16s_buf + 4]
    SCHK    n_bc_sdr, 2
    mov     eax, dword ptr [rip + s16s_buf + 8]
    SCHK    n_bc_sdir, 1
    mov     eax, dword ptr [rip + s16s_buf + 12]
    SCHK    n_bc_sr1, 0
    mov     eax, dword ptr [rip + s16s_buf + 16]
    SCHK    n_bc_sr2, 0
    mov     eax, dword ptr [rip + s16s_buf + 20]
    SCHK    n_bc_sr3, 0
    mov     edi, 0
    call    bubble_column_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    bubble_column_copy
    mov     dword ptr [r13 + 0], 6
    mov     rdi, r13
    lea     rsi, [rip + s16s_buf2]
    mov     edx, 24
    call    bubble_column_serialize
    SCHK    n_bc_sb1, 0
    mov     rdi, r13
    mov     rsi, rbx
    call    bubble_column_copy
    mov     dword ptr [r13 + 4], 2
    mov     rdi, r13
    lea     rsi, [rip + s16s_buf2]
    mov     edx, 24
    call    bubble_column_serialize
    SCHK    n_bc_sb2, 0
    lea     rdi, [rip + s16s_buf]
    mov     esi, 23
    call    bubble_column_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bc_den]
    call    t16s_chk
    lea     rdi, [rip + s16s_buf2]
    lea     rsi, [rip + s16s_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16s_buf2], 0x31425543
    lea     rdi, [rip + s16s_buf2]
    mov     esi, 24
    call    bubble_column_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bc_dem]
    call    t16s_chk
    lea     rdi, [rip + s16s_buf2]
    lea     rsi, [rip + s16s_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16s_buf2 + 4], 6
    lea     rdi, [rip + s16s_buf2]
    mov     esi, 24
    call    bubble_column_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bc_de1]
    call    t16s_chk
    lea     rdi, [rip + s16s_buf2]
    lea     rsi, [rip + s16s_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16s_buf2 + 8], 2
    lea     rdi, [rip + s16s_buf2]
    mov     esi, 24
    call    bubble_column_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bc_de2]
    call    t16s_chk
    lea     rdi, [rip + s16s_buf]
    mov     esi, 24
    call    bubble_column_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bc_de]
    call    t16s_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    bubble_column_equals
    SCHK    n_bc_deeq, 1
    mov     rdi, rbx
    call    bubble_column_clear
    mov     rdi, rbx
    call    bubble_column_get_drag
    SCHK    n_bc_clr, 0
    mov     rdi, rbx
    call    bubble_column_get_direction
    SCHK    n_bc_clr, 0

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
