.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 7 selftests: advancement
# ---------------------------------------------------------------------------

.section .rodata
g_name_x: .asciz "x"

n_av_f0:    .asciz "adv.builtin.find0"
n_av_f10:   .asciz "adv.builtin.find10"
n_av_f13:   .asciz "adv.builtin.find13"
n_av_fmiss: .asciz "adv.builtin.find_missing"
n_av_init_c:.asciz "adv.builtin.initial_completed0"
n_av_init_x:.asciz "adv.builtin.initial_xp0"
n_av_prog0: .asciz "adv.builtin.initial_progress0"

n_av_b_crit: .asciz "adv.add.zero_criteria_reject"
n_av_b_xp1:  .asciz "adv.add.xp_too_high_reject"
n_av_b_xp2:  .asciz "adv.add.neg_xp_reject"
n_av_b_nm:   .asciz "adv.add.null_name_reject"
n_av_add0:   .asciz "adv.add.root_index0"
n_av_dup:    .asciz "adv.add.duplicate_id_reject"
n_av_pbad:   .asciz "adv.add.missing_parent_reject"
n_av_fill:   .asciz "adv.add.fill8_index"
n_av_full:   .asciz "adv.add.full9_reject"

n_av_g_root:  .asciz "adv.chain.grant_root_ret2"
n_av_rootc:   .asciz "adv.chain.root_complete"
n_av_cnt1:    .asciz "adv.chain.count1"
n_av_xp0:     .asciz "adv.chain.xp0"
n_av_g_stone: .asciz "adv.chain.grant_stone_ret2"
n_av_cnt2:    .asciz "adv.chain.count2"
n_av_xp100:   .asciz "adv.chain.xp100"
n_av_ironp:   .asciz "adv.chain.iron_partial_ret1"
n_av_ironp_p: .asciz "adv.chain.iron_progress1"
n_av_ironinc: .asciz "adv.chain.iron_incomplete"
n_av_ironc:   .asciz "adv.chain.iron_complete_ret2"
n_av_ironpr2: .asciz "adv.chain.iron_progress3"
n_av_cnt3:    .asciz "adv.chain.count3"
n_av_xp350:   .asciz "adv.chain.xp350"
n_av_smelt:   .asciz "adv.chain.smelt_ret2"
n_av_xp500:   .asciz "adv.chain.xp500"
n_av_armorp:  .asciz "adv.chain.armor_partial_ret1"
n_av_armorinc:.asciz "adv.chain.armor_incomplete"
n_av_armorc:  .asciz "adv.chain.armor_complete_ret2"
n_av_xp1000:  .asciz "adv.chain.xp1000"
n_av_cnt5:    .asciz "adv.chain.count5"
n_av_again:   .asciz "adv.chain.already_completed_ret3"
n_av_cnt5b:   .asciz "adv.chain.count_stays5"
n_av_grantbad:.asciz "adv.grant.invalid_index_ret0"
n_av_bit0:    .asciz "adv.grant.zero_bit_ret0"
n_av_rst_cnt: .asciz "adv.reset.count0"
n_av_rst_xp:  .asciz "adv.reset.xp0"
n_av_rst_ic:  .asciz "adv.reset.incomplete"
n_av_rst_prog:.asciz "adv.reset.progress0"

n_av_pg_iron1:.asciz "adv.gate.iron_progress_ret1"
n_av_pg_iron2:.asciz "adv.gate.iron_second_ret1"
n_av_pg_prop0:.asciz "adv.gate.propagate_before_parent0"
n_av_pg_cnt0: .asciz "adv.gate.count0"
n_av_pg_stone:.asciz "adv.gate.stone_blocked_ret1"
n_av_pg_prop1:.asciz "adv.gate.propagate_still0"
n_av_pg_root: .asciz "adv.gate.root_ret2"
n_av_pg_prop2:.asciz "adv.gate.propagate_two_new"
n_av_pg_cnt3: .asciz "adv.gate.count3"
n_av_pg_xp350:.asciz "adv.gate.xp350"
n_av_pg_ic1:  .asciz "adv.gate.stone_now_complete"
n_av_pg_ic2:  .asciz "adv.gate.iron_now_complete"
n_av_pg_prop3:.asciz "adv.gate.propagate_again0"
n_av_pg_smelt:.asciz "adv.gate.smelt_ret2"
n_av_pg_arm1: .asciz "adv.gate.armor_partial_ret1"
n_av_pg_arm2: .asciz "adv.gate.armor_done_ret2"
n_av_pg_cnt5: .asciz "adv.gate.final_count5"
n_av_pg_xp1000:.asciz "adv.gate.final_xp1000"
n_av_oob_prog:.asciz "adv.oob.progress_neg1"
n_av_oob_ic:  .asciz "adv.oob.is_complete0"
n_av_oob_g:   .asciz "adv.oob.grant0"

.section .text

.global selftest15g_main
.type selftest15g_main, @function
selftest15g_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 64

    # builtin lookups and initial state
    call    adv_create_builtin
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    call    adv_find
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_av_f0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 10
    call    adv_find
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_av_f10]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 13
    call    adv_find
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_av_f13]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 99
    call    adv_find
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_av_fmiss]
    call    rt_check_eq
    mov     rdi, rbx
    call    adv_completed_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_av_init_c]
    call    rt_check_eq
    mov     rdi, rbx
    call    adv_total_xp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_av_init_x]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    adv_progress
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_av_prog0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 5
    call    adv_progress
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_av_oob_prog]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 5
    call    adv_is_complete
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_av_oob_ic]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, 1
    call    adv_grant
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_av_oob_g]
    call    rt_check_eq

    # fresh manager: invalid adds, fill 8, reject 9th
    call    adv_create
    mov     r12, rax
    mov     rdi, r12
    mov     esi, 1
    mov     edx, -1
    xor     ecx, ecx
    xor     r8d, r8d
    lea     r9, [rip + g_name_x]
    call    adv_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_av_b_crit]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    mov     edx, -1
    mov     ecx, 1
    mov     r8d, 10001
    lea     r9, [rip + g_name_x]
    call    adv_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_av_b_xp1]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    mov     edx, -1
    mov     ecx, 1
    mov     r8d, -1
    lea     r9, [rip + g_name_x]
    call    adv_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_av_b_xp2]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    mov     edx, -1
    mov     ecx, 1
    xor     r8d, r8d
    xor     r9d, r9d
    call    adv_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_av_b_nm]
    call    rt_check_eq
    # root id0
    mov     rdi, r12
    xor     esi, esi
    mov     edx, -1
    mov     ecx, 1
    xor     r8d, r8d
    lea     r9, [rip + g_name_x]
    call    adv_add
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_av_add0]
    call    rt_check_eq
    # duplicate
    mov     rdi, r12
    xor     esi, esi
    mov     edx, -1
    mov     ecx, 1
    xor     r8d, r8d
    lea     r9, [rip + g_name_x]
    call    adv_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_av_dup]
    call    rt_check_eq
    # missing parent
    mov     rdi, r12
    mov     esi, 50
    mov     edx, 99
    mov     ecx, 1
    xor     r8d, r8d
    lea     r9, [rip + g_name_x]
    call    adv_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_av_pbad]
    call    rt_check_eq
    # fill ids 1..7
    mov     r13d, 1
.Lse_fill:
    cmp     r13d, 7
    jg      .Lse_filled
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, -1
    mov     ecx, 1
    xor     r8d, r8d
    lea     r9, [rip + g_name_x]
    call    adv_add
    mov     edi, eax
    mov     esi, r13d
    lea     rdx, [rip + n_av_fill]
    call    rt_check_eq
    inc     r13d
    jmp     .Lse_fill
.Lse_filled:
    mov     rdi, r12
    mov     esi, 200
    mov     edx, -1
    mov     ecx, 1
    xor     r8d, r8d
    lea     r9, [rip + g_name_x]
    call    adv_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_av_full]
    call    rt_check_eq

    # happy path chain
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 1
    call    adv_grant
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_av_g_root]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    adv_is_complete
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_av_rootc]
    call    rt_check_eq
    mov     rdi, rbx
    call    adv_completed_count
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_av_cnt1]
    call    rt_check_eq
    mov     rdi, rbx
    call    adv_total_xp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_av_xp0]
    call    rt_check_eq
    # mine_stone
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 1
    call    adv_grant
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_av_g_stone]
    call    rt_check_eq
    mov     rdi, rbx
    call    adv_completed_count
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_av_cnt2]
    call    rt_check_eq
    mov     rdi, rbx
    call    adv_total_xp
    mov     edi, eax
    mov     esi, 100
    lea     rdx, [rip + n_av_xp100]
    call    rt_check_eq
    # mine_iron partial then complete
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 1
    call    adv_grant
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_av_ironp]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    call    adv_progress
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_av_ironp_p]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    call    adv_is_complete
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_av_ironinc]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 2
    call    adv_grant
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_av_ironc]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    call    adv_progress
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_av_ironpr2]
    call    rt_check_eq
    mov     rdi, rbx
    call    adv_completed_count
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_av_cnt3]
    call    rt_check_eq
    mov     rdi, rbx
    call    adv_total_xp
    mov     edi, eax
    mov     esi, 350
    lea     rdx, [rip + n_av_xp350]
    call    rt_check_eq
    # smelt
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 1
    call    adv_grant
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_av_smelt]
    call    rt_check_eq
    mov     rdi, rbx
    call    adv_total_xp
    mov     edi, eax
    mov     esi, 500
    lea     rdx, [rip + n_av_xp500]
    call    rt_check_eq
    # craft armor
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 2
    call    adv_grant
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_av_armorp]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 4
    call    adv_is_complete
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_av_armorinc]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 4
    call    adv_grant
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_av_armorc]
    call    rt_check_eq
    mov     rdi, rbx
    call    adv_total_xp
    mov     edi, eax
    mov     esi, 1000
    lea     rdx, [rip + n_av_xp1000]
    call    rt_check_eq
    mov     rdi, rbx
    call    adv_completed_count
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_av_cnt5]
    call    rt_check_eq
    # grant again
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 2
    call    adv_grant
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_av_again]
    call    rt_check_eq
    mov     rdi, rbx
    call    adv_completed_count
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_av_cnt5b]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 9
    mov     edx, 1
    call    adv_grant
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_av_grantbad]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 4
    xor     edx, edx
    call    adv_grant
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_av_bit0]
    call    rt_check_eq
    # reset
    mov     rdi, rbx
    call    adv_reset
    mov     rdi, rbx
    call    adv_completed_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_av_rst_cnt]
    call    rt_check_eq
    mov     rdi, rbx
    call    adv_total_xp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_av_rst_xp]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 4
    call    adv_is_complete
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_av_rst_ic]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 4
    call    adv_progress
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_av_rst_prog]
    call    rt_check_eq

    # parent gating + propagation on fresh builtin manager
    call    adv_create_builtin
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 1
    call    adv_grant
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_av_pg_iron1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 2
    call    adv_grant
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_av_pg_iron2]
    call    rt_check_eq
    mov     rdi, rbx
    call    adv_propagate
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_av_pg_prop0]
    call    rt_check_eq
    mov     rdi, rbx
    call    adv_completed_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_av_pg_cnt0]
    call    rt_check_eq
    # stone progress while root incomplete
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 1
    call    adv_grant
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_av_pg_stone]
    call    rt_check_eq
    mov     rdi, rbx
    call    adv_propagate
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_av_pg_prop1]
    call    rt_check_eq
    # complete root -> propagate completes stone and iron
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 1
    call    adv_grant
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_av_pg_root]
    call    rt_check_eq
    mov     rdi, rbx
    call    adv_propagate
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_av_pg_prop2]
    call    rt_check_eq
    mov     rdi, rbx
    call    adv_completed_count
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_av_pg_cnt3]
    call    rt_check_eq
    mov     rdi, rbx
    call    adv_total_xp
    mov     edi, eax
    mov     esi, 350
    lea     rdx, [rip + n_av_pg_xp350]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    adv_is_complete
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_av_pg_ic1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    call    adv_is_complete
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_av_pg_ic2]
    call    rt_check_eq
    mov     rdi, rbx
    call    adv_propagate
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_av_pg_prop3]
    call    rt_check_eq
    # smelt, then armor partial -> complete
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 1
    call    adv_grant
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_av_pg_smelt]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 2
    call    adv_grant
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_av_pg_arm1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 4
    call    adv_grant
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_av_pg_arm2]
    call    rt_check_eq
    mov     rdi, rbx
    call    adv_completed_count
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_av_pg_cnt5]
    call    rt_check_eq
    mov     rdi, rbx
    call    adv_total_xp
    mov     edi, eax
    mov     esi, 1000
    lea     rdx, [rip + n_av_pg_xp1000]
    call    rt_check_eq

    add     rsp, 64
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
