.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 5 selftests: loot tables + trades
# ---------------------------------------------------------------------------

.section .bss
.align 16
s15e_outA:  .skip 384
s15e_outB:  .skip 384
s15e_item:  .skip 64

.section .rodata
.align 8
e_name1: .asciz "item1"
e_name2: .asciz "item2"
e_name3: .asciz "item3"
e_name4: .asciz "item4"
e_name5: .asciz "item5"
e_name7: .asciz "item7"
e_d_1_5: .double 1.5
e_d_64:  .double 64.0

n_lo_c0:    .asciz "loot.fresh.count"
n_lo_ptr0:  .asciz "loot.fresh.ptr_null"
n_lo_bad1:  .asciz "loot.add.bad_min"
n_lo_bad2:  .asciz "loot.add.bad_max"
n_lo_bad3:  .asciz "loot.add.bad_weight"
n_lo_bad4:  .asciz "loot.add.bad_chance"
n_lo_bad5:  .asciz "loot.add.bad_item"
n_lo_cnt3:  .asciz "loot.entry_count.3"
n_lo_ent:   .asciz "loot.entry1.fields"
n_lo_entbad:.asciz "loot.entry_ptr.invalid"
n_lo_roll3: .asciz "loot.roll.count3"
n_lo_r_id0: .asciz "loot.roll.stack0.item"
n_lo_r_c0:  .asciz "loot.roll.stack0.range"
n_lo_r_id1: .asciz "loot.roll.stack1.item"
n_lo_r_clamp:.asciz "loot.roll.stack2.clamped"
n_lo_det:   .asciz "loot.roll.deterministic"
n_lo_cap:   .asciz "loot.roll.cap_reject"
n_lo_seed0: .asciz "loot.roll.zero_seed"
n_lo_z_cnt: .asciz "loot.builtin.zombie.count"
n_lo_z_item:.asciz "loot.builtin.zombie.item0"
n_lo_z_range:.asciz "loot.builtin.zombie.count0_range"
n_lo_g_cnt: .asciz "loot.builtin.grass.count_le1"
n_lo_g_item:.asciz "loot.builtin.grass.item_if_any"
n_lo_g_det: .asciz "loot.builtin.grass.deterministic"
n_lo_c_ok:  .asciz "loot.builtin.chest.structure"
n_lo_c_det: .asciz "loot.builtin.chest.deterministic"
n_lo_kind:  .asciz "loot.builtin.bad_kind"

n_tr_c0:    .asciz "trade.fresh.count"
n_tr_p0:    .asciz "trade.fresh.ptr_null"
n_tr_b0:    .asciz "trade.add.zero_in1_count"
n_tr_b1:    .asciz "trade.add.neg_in1_item"
n_tr_b2:    .asciz "trade.add.zero_out_count"
n_tr_b3:    .asciz "trade.add.zero_max_uses"
n_tr_b4:    .asciz "trade.add.neg_xp"
n_tr_b5:    .asciz "trade.add.bad_in2_count"
n_tr_cnt2:  .asciz "trade.count.2"
n_tr_f1:    .asciz "trade.entry1.in2_absent"
n_tr_f2:    .asciz "trade.entry1.out_count"
n_tr_f3:    .asciz "trade.entry1.max_uses"
n_tr_aff0:  .asciz "trade.afford.trade0"
n_tr_ex0:   .asciz "trade.execute.t0.first"
n_tr_i1a:   .asciz "trade.execute.t0.item1_left5"
n_tr_i2a:   .asciz "trade.execute.t0.item2_got2"
n_tr_u0a:   .asciz "trade.uses.t0.after1"
n_tr_av0:   .asciz "trade.available.t0.after1"
n_tr_xp3:   .asciz "trade.total_xp.3"
n_tr_ex1:   .asciz "trade.execute.t0.second"
n_tr_i1b:   .asciz "trade.execute.t0.item1_left0"
n_tr_i2b:   .asciz "trade.execute.t0.item2_got4"
n_tr_u0b:   .asciz "trade.uses.t0.after2"
n_tr_av1:   .asciz "trade.available.t0.exhausted"
n_tr_aff1:  .asciz "trade.afford.t0.exhausted"
n_tr_ex2:   .asciz "trade.execute.t0.exhausted_fail"
n_tr_xp6:   .asciz "trade.total_xp.6"
n_tr_ex3:   .asciz "trade.execute.t1.two_inputs"
n_tr_i3:    .asciz "trade.execute.t1.item3_left0"
n_tr_i4:    .asciz "trade.execute.t1.item4_left0"
n_tr_i5:    .asciz "trade.execute.t1.item5_got1"
n_tr_u1:    .asciz "trade.uses.t1.after1"
n_tr_xp11:  .asciz "trade.total_xp.11"
n_tr_rst:   .asciz "trade.reset_uses.ret"
n_tr_av2:   .asciz "trade.available.t0.after_reset"
n_tr_xp5:   .asciz "trade.total_xp.5_after_reset"
n_tr_rb_ret:.asciz "trade.rollback.exec_ret"
n_tr_rb_i1: .asciz "trade.rollback.item1_restored"
n_tr_rb_i2: .asciz "trade.rollback.item2_removed"
n_tr_rb_u:  .asciz "trade.rollback.uses_zero"
n_tr_rb_xp: .asciz "trade.rollback.total_xp_unchanged"
n_tr_fm_cnt:.asciz "trade.farmer.count3"
n_tr_fm_o1:.asciz "trade.farmer.t0_output"
n_tr_fm_i2:.asciz "trade.farmer.t2_in2"

.section .text

.global selftest15e_main
.type selftest15e_main, @function
selftest15e_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 96

# ====================== loot ======================
    call    loot_table_create
    mov     rbx, rax
    mov     rdi, rbx
    call    loot_entry_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lo_c0]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    loot_entry_ptr
    mov     rdi, rax
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lo_ptr0]
    call    rt_check_eq
    # invalid adds
    mov     rdi, rbx
    mov     esi, 1
    xor     edx, edx
    mov     ecx, 1
    mov     r8d, 1
    mov     r9d, 100
    call    loot_add_entry
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_lo_bad1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 5
    mov     ecx, 4
    mov     r8d, 1
    mov     r9d, 100
    call    loot_add_entry
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_lo_bad2]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 1
    mov     ecx, 1
    xor     r8d, r8d
    mov     r9d, 100
    call    loot_add_entry
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_lo_bad3]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 1
    mov     ecx, 1
    mov     r8d, 1
    mov     r9d, 1000001
    call    loot_add_entry
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_lo_bad4]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, -1
    mov     edx, 1
    mov     ecx, 1
    mov     r8d, 1
    mov     r9d, 100
    call    loot_add_entry
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_lo_bad5]
    call    rt_check_eq
    mov     rdi, rbx
    call    loot_entry_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lo_c0]
    call    rt_check_eq
    # valid entries
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 2
    mov     ecx, 4
    mov     r8d, 1
    mov     r9d, 1000000
    call    loot_add_entry
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lo_cnt3]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 1
    mov     ecx, 1
    mov     r8d, 1
    xor     r9d, r9d
    call    loot_add_entry
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_lo_cnt3]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 5
    mov     ecx, 5
    mov     r8d, 1
    mov     r9d, 1000000
    call    loot_add_entry
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_lo_cnt3]
    call    rt_check_eq
    # entry ptr checks
    mov     rdi, rbx
    mov     esi, 1
    call    loot_entry_ptr
    mov     edi, dword ptr [rax + 0]
    mov     esi, 2
    lea     rdx, [rip + n_lo_ent]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    loot_entry_ptr
    mov     edi, dword ptr [rax + 16]
    xor     esi, esi
    lea     rdx, [rip + n_lo_ent]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    call    loot_entry_ptr
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lo_entbad]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, -1
    call    loot_entry_ptr
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lo_entbad]
    call    rt_check_eq
    # add clamp entry item4 10..10 chance1e6 -> idx3
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 10
    mov     ecx, 10
    mov     r8d, 1
    mov     r9d, 1000000
    call    loot_add_entry
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_lo_cnt3]
    call    rt_check_eq
    # registry: item1 max64, item2 max64, item3 max64, item4 max8
    call    item_registry_create
    mov     rbp, rax
    mov     edi, 1
    lea     rsi, [rip + e_name1]
    mov     edx, 64
    xor     ecx, ecx
    xor     r8d, r8d
    xor     r9d, r9d
    call    item_type_create
    mov     rdi, rbp
    mov     rsi, rax
    call    item_register
    mov     edi, 2
    lea     rsi, [rip + e_name2]
    mov     edx, 64
    xor     ecx, ecx
    xor     r8d, r8d
    xor     r9d, r9d
    call    item_type_create
    mov     rdi, rbp
    mov     rsi, rax
    call    item_register
    mov     edi, 3
    lea     rsi, [rip + e_name3]
    mov     edx, 64
    xor     ecx, ecx
    xor     r8d, r8d
    xor     r9d, r9d
    call    item_type_create
    mov     rdi, rbp
    mov     rsi, rax
    call    item_register
    mov     edi, 4
    lea     rsi, [rip + e_name4]
    mov     edx, 8
    xor     ecx, ecx
    xor     r8d, r8d
    xor     r9d, r9d
    call    item_type_create
    mov     rdi, rbp
    mov     rsi, rax
    call    item_register
    # roll seed123 cap8 -> 4 entries pass? entry0 always, entry1 never, entry2 always, entry3 always => 3 stacks
    mov     rdi, rbx
    mov     esi, 123
    lea     rdx, [rip + s15e_outA]
    mov     ecx, 8
    mov     r8, rbp
    call    loot_roll
    mov     r12d, eax
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_lo_roll3]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15e_outA + 0]
    mov     esi, 1
    lea     rdx, [rip + n_lo_r_id0]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15e_outA + 4]
    cmp     edi, 2
    setge   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lo_r_c0]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15e_outA + 4]
    cmp     edi, 4
    setle   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lo_r_c0]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15e_outA + 32]
    mov     esi, 3
    lea     rdx, [rip + n_lo_r_id1]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15e_outA + 64]
    mov     esi, 4
    lea     rdx, [rip + n_lo_r_id1]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15e_outA + 68]
    mov     esi, 8
    lea     rdx, [rip + n_lo_r_clamp]
    call    rt_check_eq
    # determinism
    mov     rdi, rbx
    mov     esi, 123
    lea     rdx, [rip + s15e_outB]
    mov     ecx, 8
    mov     r8, rbp
    call    loot_roll
    mov     edi, eax
    mov     esi, r12d
    lea     rdx, [rip + n_lo_det]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15e_outB + 4]
    mov     esi, dword ptr [rip + s15e_outA + 4]
    lea     rdx, [rip + n_lo_det]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15e_outB + 68]
    mov     esi, 8
    lea     rdx, [rip + n_lo_det]
    call    rt_check_eq
    # cap reject
    mov     rdi, rbx
    mov     esi, 123
    lea     rdx, [rip + s15e_outB]
    mov     ecx, 2
    mov     r8, rbp
    call    loot_roll
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_lo_cap]
    call    rt_check_eq
    # zero seed works
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + s15e_outB]
    mov     ecx, 8
    mov     r8, rbp
    call    loot_roll
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_lo_seed0]
    call    rt_check_eq

    # builtin zombie seed 1
    xor     edi, edi
    mov     esi, 1
    lea     rdx, [rip + s15e_outA]
    mov     ecx, 8
    mov     r8, rbp
    call    loot_roll_builtin
    mov     r12d, eax
    test    eax, eax
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lo_z_cnt]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15e_outA + 0]
    mov     esi, 7
    lea     rdx, [rip + n_lo_z_item]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15e_outA + 4]
    cmp     edi, 1
    setge   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lo_z_range]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15e_outA + 4]
    cmp     edi, 2
    setle   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lo_z_range]
    call    rt_check_eq
    # builtin grass seed 5 structure
    mov     edi, 1
    mov     esi, 5
    lea     rdx, [rip + s15e_outA]
    mov     ecx, 8
    mov     r8, rbp
    call    loot_roll_builtin
    mov     r13d, eax
    cmp     eax, 1
    setle   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lo_g_cnt]
    call    rt_check_eq
    test    r13d, r13d
    jle     .Lse_grass_none
    mov     edi, dword ptr [rip + s15e_outA + 0]
    mov     esi, 10
    lea     rdx, [rip + n_lo_g_item]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15e_outA + 4]
    mov     esi, 1
    lea     rdx, [rip + n_lo_g_item]
    call    rt_check_eq
.Lse_grass_none:
    mov     edi, 1
    mov     esi, 5
    lea     rdx, [rip + s15e_outB]
    mov     ecx, 8
    mov     r8, rbp
    call    loot_roll_builtin
    mov     edi, eax
    mov     esi, r13d
    lea     rdx, [rip + n_lo_g_det]
    call    rt_check_eq
    # builtin chest seed 7: validate id in 11..14 and count range
    mov     edi, 2
    mov     esi, 7
    lea     rdx, [rip + s15e_outA]
    mov     ecx, 8
    mov     r8, rbp
    call    loot_roll_builtin
    mov     r12d, eax
    cmp     eax, 4
    setle   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lo_c_ok]
    call    rt_check_eq
    test    r12d, r12d
    jle     .Lse_chest_loop_done
    xor     r13d, r13d
.Lse_chest_loop:
    cmp     r13d, r12d
    jge     .Lse_chest_loop_done
    mov     rax, r13
    shl     rax, 5
    lea     r14, [rip + s15e_outA]
    add     r14, rax
    mov     edi, dword ptr [r14 + 0]
    cmp     edi, 11
    setge   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lo_c_ok]
    call    rt_check_eq
    mov     edi, dword ptr [r14 + 0]
    cmp     edi, 14
    setle   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lo_c_ok]
    call    rt_check_eq
    mov     edi, dword ptr [r14 + 4]
    cmp     edi, 1
    setge   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lo_c_ok]
    call    rt_check_eq
    inc     r13d
    jmp     .Lse_chest_loop
.Lse_chest_loop_done:
    mov     edi, 2
    mov     esi, 7
    lea     rdx, [rip + s15e_outB]
    mov     ecx, 8
    mov     r8, rbp
    call    loot_roll_builtin
    mov     edi, eax
    mov     esi, r12d
    lea     rdx, [rip + n_lo_c_det]
    call    rt_check_eq
    mov     edi, 3
    mov     esi, 7
    lea     rdx, [rip + s15e_outA]
    mov     ecx, 8
    mov     r8, rbp
    call    loot_roll_builtin
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_lo_kind]
    call    rt_check_eq

# ====================== trade ======================
    call    trade_list_create
    mov     rbx, rax
    mov     rdi, rbx
    call    trade_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_tr_c0]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    trade_ptr
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_tr_p0]
    call    rt_check_eq
    # invalid adds (arguments on stack)
    mov     rdi, rbx
    mov     esi, 1
    xor     edx, edx
    mov     ecx, -1
    xor     r8d, r8d
    mov     r9d, 2
    push    0
    push    0
    push    1
    call    trade_add
    add     rsp, 24
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_tr_b0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, -1
    mov     edx, 1
    mov     ecx, -1
    xor     r8d, r8d
    mov     r9d, 2
    push    0
    push    0
    push    1
    call    trade_add
    add     rsp, 24
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_tr_b1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 1
    mov     ecx, -1
    xor     r8d, r8d
    mov     r9d, 2
    push    0
    push    0
    push    0
    call    trade_add
    add     rsp, 24
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_tr_b2]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 1
    mov     ecx, -1
    xor     r8d, r8d
    mov     r9d, 2
    push    0
    push    0
    push    1
    call    trade_add
    add     rsp, 24
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_tr_b3]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 1
    mov     ecx, -1
    xor     r8d, r8d
    mov     r9d, 2
    push    -5
    push    1
    push    1
    call    trade_add
    add     rsp, 24
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_tr_b4]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 1
    mov     ecx, 4
    xor     r8d, r8d
    mov     r9d, 2
    push    0
    push    1
    push    1
    call    trade_add
    add     rsp, 24
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_tr_b5]
    call    rt_check_eq
    # trade 0: 5 item1 -> 2 item2, max 2, xp 3
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 5
    mov     ecx, -1
    xor     r8d, r8d
    mov     r9d, 2
    push    3
    push    2
    push    2
    call    trade_add
    add     rsp, 24
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_tr_cnt2]
    call    rt_check_eq
    # trade 1: 2 item3 + 1 item4 -> 1 item5, max 1, xp 5
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 2
    mov     ecx, 4
    mov     r8d, 1
    mov     r9d, 5
    push    5
    push    1
    push    1
    call    trade_add
    add     rsp, 24
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_tr_cnt2]
    call    rt_check_eq
    mov     rdi, rbx
    call    trade_count
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_tr_cnt2]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    trade_ptr
    mov     edi, dword ptr [rax + 8]
    mov     esi, -1
    lea     rdx, [rip + n_tr_f1]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    trade_ptr
    mov     edi, dword ptr [rax + 20]
    mov     esi, 2
    lea     rdx, [rip + n_tr_f2]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    trade_ptr
    mov     edi, dword ptr [rax + 24]
    mov     esi, 2
    lea     rdx, [rip + n_tr_f3]
    call    rt_check_eq

    # item registry with item1..5,7; item2 maxStack 10
    call    item_registry_create
    mov     rbp, rax
    mov     edi, 1
    lea     rsi, [rip + e_name1]
    mov     edx, 64
    xor     ecx, ecx
    xor     r8d, r8d
    xor     r9d, r9d
    call    item_type_create
    mov     rdi, rbp
    mov     rsi, rax
    call    item_register
    mov     edi, 2
    lea     rsi, [rip + e_name2]
    mov     edx, 10
    xor     ecx, ecx
    xor     r8d, r8d
    xor     r9d, r9d
    call    item_type_create
    mov     rdi, rbp
    mov     rsi, rax
    call    item_register
    mov     edi, 3
    lea     rsi, [rip + e_name3]
    mov     edx, 64
    xor     ecx, ecx
    xor     r8d, r8d
    xor     r9d, r9d
    call    item_type_create
    mov     rdi, rbp
    mov     rsi, rax
    call    item_register
    mov     edi, 4
    lea     rsi, [rip + e_name4]
    mov     edx, 64
    xor     ecx, ecx
    xor     r8d, r8d
    xor     r9d, r9d
    call    item_type_create
    mov     rdi, rbp
    mov     rsi, rax
    call    item_register
    mov     edi, 5
    lea     rsi, [rip + e_name5]
    mov     edx, 64
    xor     ecx, ecx
    xor     r8d, r8d
    xor     r9d, r9d
    call    item_type_create
    mov     rdi, rbp
    mov     rsi, rax
    call    item_register
    mov     edi, 7
    lea     rsi, [rip + e_name7]
    mov     edx, 64
    xor     ecx, ecx
    xor     r8d, r8d
    xor     r9d, r9d
    call    item_type_create
    mov     rdi, rbp
    mov     rsi, rax
    call    item_register
    # player inventory
    mov     edi, 1
    mov     esi, 1
    xor     edx, edx
    xor     ecx, ecx
    movsd   xmm0, qword ptr [rip + e_d_1_5]
    movsd   xmm1, qword ptr [rip + e_d_64]
    movsd   xmm2, qword ptr [rip + e_d_1_5]
    call    player_create
    mov     rdi, rax
    call    player_get_inventory
    mov     r12, rax                # inventory
    # slot0 item1 x10, slot1 item3 x2, slot2 item4 x1, slot3 item7 x64
    mov     rdi, r12
    xor     esi, esi
    call    inventory_slot_ptr
    mov     rdi, rax
    mov     esi, 1
    mov     edx, 10
    xor     ecx, ecx
    call    item_stack_init
    mov     rdi, r12
    mov     esi, 1
    call    inventory_slot_ptr
    mov     rdi, rax
    mov     esi, 3
    mov     edx, 2
    xor     ecx, ecx
    call    item_stack_init
    mov     rdi, r12
    mov     esi, 2
    call    inventory_slot_ptr
    mov     rdi, rax
    mov     esi, 4
    mov     edx, 1
    xor     ecx, ecx
    call    item_stack_init
    mov     rdi, r12
    mov     esi, 3
    call    inventory_slot_ptr
    mov     rdi, rax
    mov     esi, 7
    mov     edx, 64
    xor     ecx, ecx
    call    item_stack_init

    # afford & execute trade0 twice
    mov     rdi, rbx
    xor     esi, esi
    mov     rdx, r12
    call    trade_can_afford
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_tr_aff0]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    mov     rdx, r12
    mov     rcx, rbp
    call    trade_execute
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_tr_ex0]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    call    inventory_count_item
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_tr_i1a]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 2
    call    inventory_count_item
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_tr_i2a]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    trade_uses
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_tr_u0a]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    trade_available
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_tr_av0]
    call    rt_check_eq
    mov     rdi, rbx
    call    trade_total_xp
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_tr_xp3]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    mov     rdx, r12
    mov     rcx, rbp
    call    trade_execute
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_tr_ex1]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    call    inventory_count_item
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_tr_i1b]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 2
    call    inventory_count_item
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_tr_i2b]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    trade_uses
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_tr_u0b]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    trade_available
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_tr_av1]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    mov     rdx, r12
    call    trade_can_afford
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_tr_aff1]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    mov     rdx, r12
    mov     rcx, rbp
    call    trade_execute
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_tr_ex2]
    call    rt_check_eq
    mov     rdi, rbx
    call    trade_total_xp
    mov     edi, eax
    mov     esi, 6
    lea     rdx, [rip + n_tr_xp6]
    call    rt_check_eq
    # execute trade1
    mov     rdi, rbx
    mov     esi, 1
    mov     rdx, r12
    mov     rcx, rbp
    call    trade_execute
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_tr_ex3]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 3
    call    inventory_count_item
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_tr_i3]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 4
    call    inventory_count_item
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_tr_i4]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 5
    call    inventory_count_item
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_tr_i5]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    trade_uses
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_tr_u1]
    call    rt_check_eq
    mov     rdi, rbx
    call    trade_total_xp
    mov     edi, eax
    mov     esi, 11
    lea     rdx, [rip + n_tr_xp11]
    call    rt_check_eq
    # reset uses trade0
    mov     rdi, rbx
    xor     esi, esi
    call    trade_reset_uses
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_tr_rst]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    trade_available
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_tr_av2]
    call    rt_check_eq
    mov     rdi, rbx
    call    trade_total_xp
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_tr_xp5]
    call    rt_check_eq
    # rollback test trade2: 5 item1 -> 15 item2 (maxStack10), max1
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 5
    mov     ecx, -1
    xor     r8d, r8d
    mov     r9d, 2
    push    1
    push    1
    push    15
    call    trade_add
    add     rsp, 24
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_tr_cnt2]
    call    rt_check_eq
    # fill all 36 inventory slots with item7 x64, then slot9 item1 x5
    xor     r13d, r13d
.Lse_fill:
    cmp     r13d, 36
    jge     .Lse_filled
    mov     rdi, r12
    mov     esi, r13d
    call    inventory_slot_ptr
    mov     rdi, rax
    mov     esi, 7
    mov     edx, 64
    xor     ecx, ecx
    call    item_stack_init
    inc     r13d
    jmp     .Lse_fill
.Lse_filled:
    mov     rdi, r12
    mov     esi, 9
    call    inventory_slot_ptr
    mov     rdi, rax
    mov     esi, 1
    mov     edx, 5
    xor     ecx, ecx
    call    item_stack_init
    mov     rdi, rbx
    call    trade_total_xp
    mov     r14d, eax               # baseline xp (5)
    mov     rdi, rbx
    mov     esi, 2
    mov     rdx, r12
    mov     rcx, rbp
    call    trade_execute
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_tr_rb_ret]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    call    inventory_count_item
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_tr_rb_i1]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 2
    call    inventory_count_item
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_tr_rb_i2]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    call    trade_uses
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_tr_rb_u]
    call    rt_check_eq
    mov     rdi, rbx
    call    trade_total_xp
    mov     edi, eax
    mov     esi, r14d
    lea     rdx, [rip + n_tr_rb_xp]
    call    rt_check_eq
    # farmer list
    call    trade_list_create_farmer
    mov     rbx, rax
    mov     rdi, rbx
    call    trade_count
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_tr_fm_cnt]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    trade_ptr
    mov     edi, dword ptr [rax + 16]
    mov     esi, 30
    lea     rdx, [rip + n_tr_fm_o1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    call    trade_ptr
    mov     edi, dword ptr [rax + 8]
    mov     esi, 32
    lea     rdx, [rip + n_tr_fm_i2]
    call    rt_check_eq

    add     rsp, 96
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
