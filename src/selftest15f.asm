.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 6 selftests: enchant
# ---------------------------------------------------------------------------

.section .bss
.align 16
s15f_outA:  .skip 64
s15f_outB:  .skip 64
s15f_stack: .skip 32

.section .rodata
f_name_sharp: .asciz "sharpness"
f_name_silk:  .asciz "silk_touch"
f_name_miss:  .asciz "no_such_enchant"
f_name_x:     .asciz "x"
f_name_item:  .asciz "item"

n_en_cnt:     .asciz "enchant.builtin.count8"
n_en_at0_id:  .asciz "enchant.builtin.at0.id"
n_en_at0_max: .asciz "enchant.builtin.at0.max_level"
n_en_at0_mask:.asciz "enchant.builtin.at0.mask"
n_en_at0_w:   .asciz "enchant.builtin.at0.weight"
n_en_at0_nm:  .asciz "enchant.builtin.at0.name"
n_en_at8:     .asciz "enchant.at.out_of_range"
n_en_find_id: .asciz "enchant.find_by_id.4"
n_en_find_idm:.asciz "enchant.find_by_id.missing"
n_en_find_nm: .asciz "enchant.find_by_name.silk_touch"
n_en_find_nmm:.asciz "enchant.find_by_name.missing"
n_en_dup:     .asciz "enchant.register.duplicate_reject"
n_en_dup_cnt: .asciz "enchant.register.count_unchanged"
n_en_bad1:    .asciz "enchant.def.neg_id"
n_en_bad2:    .asciz "enchant.def.null_name"
n_en_bad3:    .asciz "enchant.def.zero_max"
n_en_bad4:    .asciz "enchant.def.high_max"
n_en_bad5:    .asciz "enchant.def.zero_mask"
n_en_bad6:    .asciz "enchant.def.high_mask"
n_en_bad7:    .asciz "enchant.def.zero_weight"
n_en_bad8:    .asciz "enchant.def.high_weight"
n_en_can1:    .asciz "enchant.can_apply.sharp.weapon"
n_en_can0:    .asciz "enchant.can_apply.sharp.tool"
n_en_can2:    .asciz "enchant.can_apply.unbreak.armor"
n_en_can3:    .asciz "enchant.can_apply.unbreak.universal"
n_en_can4:    .asciz "enchant.can_apply.bad_mask"
n_en_cost0:   .asciz "enchant.cost.10_0"
n_en_cost1:   .asciz "enchant.cost.10_1"
n_en_cost2:   .asciz "enchant.cost.10_2"
n_en_cost3:   .asciz "enchant.cost.1_0"
n_en_cost4:   .asciz "enchant.cost.30_2"
n_en_costb1:  .asciz "enchant.cost.bad_level0"
n_en_costb2:  .asciz "enchant.cost.bad_level31"
n_en_costb3:  .asciz "enchant.cost.bad_slot3"
n_en_costb4:  .asciz "enchant.cost.bad_slot_neg"
n_en_off_ret: .asciz "enchant.offer.roll_ret3"
n_en_off_ok:  .asciz "enchant.offer.slot_valid"
n_en_off_det: .asciz "enchant.offer.deterministic"
n_en_off_diff:.asciz "enchant.offer.seed_differs"
n_en_off_tool:.asciz "enchant.offer.tool_mask_valid"
n_en_off_none:.asciz "enchant.offer.no_eligible_slots"
n_en_off_none_i:.asciz "enchant.offer.no_eligible_defindex"
n_en_off_bm1: .asciz "enchant.offer.mask0_reject"
n_en_off_bm2: .asciz "enchant.offer.level0_reject"
n_en_off_bm3: .asciz "enchant.offer.level31_reject"
n_en_off_bm4: .asciz "enchant.offer.null_out_reject"
n_en_off_s0:  .asciz "enchant.offer.zero_seed_ret3"
n_en_off_s0d: .asciz "enchant.offer.zero_seed_deterministic"
n_en_ex_apply: .asciz "enchant.extra.apply_ok"
n_en_ex_id:   .asciz "enchant.extra.get_id"
n_en_ex_lvl:  .asciz "enchant.extra.get_level"
n_en_ex_raw:  .asciz "enchant.extra.qword_packing"
n_en_ex_badlvl:.asciz "enchant.extra.level_over_max_reject"
n_en_ex_over: .asciz "enchant.extra.overwrite_ok"
n_en_ex_clear: .asciz "enchant.extra.clear"
n_en_ex_cid:  .asciz "enchant.extra.cleared_id"
n_en_ex_clvl: .asciz "enchant.extra.cleared_level"
n_en_ex_nd:   .asciz "enchant.extra.null_def_reject"
n_en_ex_ns:   .asciz "enchant.extra.null_stack_reject"
n_en_ex_l0:   .asciz "enchant.extra.level0_reject"
n_en_grow_cnt:.asciz "enchant.grow.count9"
n_en_grow_reg:.asciz "enchant.grow.register_index"
n_en_grow_fid:.asciz "enchant.grow.find_id108"
n_en_grow_at: .asciz "enchant.grow.at8.id"
n_en_grow_nm:.asciz "enchant.grow.find_by_name"

.section .text

.global selftest15f_main
.type selftest15f_main, @function
selftest15f_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 96

    call    enchant_registry_create_builtin
    mov     rbx, rax
    mov     rdi, rbx
    call    enchant_count
    mov     edi, eax
    mov     esi, 8
    lea     rdx, [rip + n_en_cnt]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    enchant_at
    mov     r12, rax
    mov     edi, dword ptr [r12 + 0]
    xor     esi, esi
    lea     rdx, [rip + n_en_at0_id]
    call    rt_check_eq
    mov     edi, dword ptr [r12 + 4]
    mov     esi, 5
    lea     rdx, [rip + n_en_at0_max]
    call    rt_check_eq
    mov     edi, dword ptr [r12 + 8]
    mov     esi, 1
    lea     rdx, [rip + n_en_at0_mask]
    call    rt_check_eq
    mov     edi, dword ptr [r12 + 12]
    mov     esi, 10
    lea     rdx, [rip + n_en_at0_w]
    call    rt_check_eq
    mov     rdi, qword ptr [r12 + 16]
    lea     rsi, [rip + f_name_sharp]
    call    rt_strcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_en_at0_nm]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 8
    call    enchant_at
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_en_at8]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 4
    call    enchant_find_by_id
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_en_find_id]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 99
    call    enchant_find_by_id
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_en_find_idm]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + f_name_silk]
    call    enchant_find_by_name
    mov     edi, eax
    mov     esi, 6
    lea     rdx, [rip + n_en_find_nm]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + f_name_miss]
    call    enchant_find_by_name
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_en_find_nmm]
    call    rt_check_eq
    # duplicate id rejected
    mov     rdi, rbx
    mov     rsi, r12
    call    enchant_register
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_en_dup]
    call    rt_check_eq
    mov     rdi, rbx
    call    enchant_count
    mov     edi, eax
    mov     esi, 8
    lea     rdx, [rip + n_en_dup_cnt]
    call    rt_check_eq
    # invalid defs
    mov     edi, -1
    lea     rsi, [rip + f_name_x]
    mov     edx, 1
    mov     ecx, 1
    mov     r8d, 1
    call    enchant_def_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_en_bad1]
    call    rt_check_eq
    mov     edi, 8
    xor     esi, esi
    mov     edx, 1
    mov     ecx, 1
    mov     r8d, 1
    call    enchant_def_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_en_bad2]
    call    rt_check_eq
    mov     edi, 8
    lea     rsi, [rip + f_name_x]
    xor     edx, edx
    mov     ecx, 1
    mov     r8d, 1
    call    enchant_def_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_en_bad3]
    call    rt_check_eq
    mov     edi, 8
    lea     rsi, [rip + f_name_x]
    mov     edx, 11
    mov     ecx, 1
    mov     r8d, 1
    call    enchant_def_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_en_bad4]
    call    rt_check_eq
    mov     edi, 8
    lea     rsi, [rip + f_name_x]
    mov     edx, 1
    xor     ecx, ecx
    mov     r8d, 1
    call    enchant_def_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_en_bad5]
    call    rt_check_eq
    mov     edi, 8
    lea     rsi, [rip + f_name_x]
    mov     edx, 1
    mov     ecx, 128
    mov     r8d, 1
    call    enchant_def_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_en_bad6]
    call    rt_check_eq
    mov     edi, 8
    lea     rsi, [rip + f_name_x]
    mov     edx, 1
    mov     ecx, 1
    xor     r8d, r8d
    call    enchant_def_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_en_bad7]
    call    rt_check_eq
    mov     edi, 8
    lea     rsi, [rip + f_name_x]
    mov     edx, 1
    mov     ecx, 1
    mov     r8d, 11
    call    enchant_def_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_en_bad8]
    call    rt_check_eq
    # can_apply
    mov     rdi, r12
    mov     esi, 1
    call    enchant_can_apply
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_en_can1]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 2
    call    enchant_can_apply
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_en_can0]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    call    enchant_can_apply
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_en_can0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    call    enchant_at
    mov     r13, rax                # unbreaking def
    mov     rdi, r13
    mov     esi, 4
    call    enchant_can_apply
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_en_can2]
    call    rt_check_eq
    mov     rdi, r13
    mov     esi, 64
    call    enchant_can_apply
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_en_can3]
    call    rt_check_eq
    mov     rdi, r13
    mov     esi, 128
    call    enchant_can_apply
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_en_can4]
    call    rt_check_eq
    # costs
    mov     edi, 10
    xor     esi, esi
    call    enchant_cost
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + n_en_cost0]
    call    rt_check_eq
    mov     edi, 10
    mov     esi, 1
    call    enchant_cost
    mov     edi, eax
    mov     esi, 22
    lea     rdx, [rip + n_en_cost1]
    call    rt_check_eq
    mov     edi, 10
    mov     esi, 2
    call    enchant_cost
    mov     edi, eax
    mov     esi, 34
    lea     rdx, [rip + n_en_cost2]
    call    rt_check_eq
    mov     edi, 1
    xor     esi, esi
    call    enchant_cost
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_en_cost3]
    call    rt_check_eq
    mov     edi, 30
    mov     esi, 2
    call    enchant_cost
    mov     edi, eax
    mov     esi, 94
    lea     rdx, [rip + n_en_cost4]
    call    rt_check_eq
    xor     edi, edi
    xor     esi, esi
    call    enchant_cost
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_en_costb1]
    call    rt_check_eq
    mov     edi, 31
    xor     esi, esi
    call    enchant_cost
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_en_costb2]
    call    rt_check_eq
    mov     edi, 10
    mov     esi, 3
    call    enchant_cost
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_en_costb3]
    call    rt_check_eq
    mov     edi, 10
    mov     esi, -1
    call    enchant_cost
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_en_costb4]
    call    rt_check_eq

    # offers weapon mask 1
    mov     rdi, rbx
    mov     esi, 4242
    mov     edx, 1
    mov     ecx, 30
    lea     r8, [rip + s15f_outA]
    call    enchant_offer_roll
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_en_off_ret]
    call    rt_check_eq
    xor     r12d, r12d
.Lse_offer_chk:
    cmp     r12d, 3
    jge     .Lse_offer_chk_done
    mov     rax, r12
    shl     rax, 4
    lea     r13, [rip + s15f_outA]
    add     r13, rax
    mov     edi, dword ptr [r13 + 0]
    test    edi, edi
    setge   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_en_off_ok]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, dword ptr [r13 + 0]
    call    enchant_at
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_en_off_ok]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, dword ptr [r13 + 0]
    call    enchant_at
    test    rax, rax
    jz      .Lse_offer_next
    mov     ecx, dword ptr [rax + 8]
    and     ecx, 1
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_en_off_ok]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, dword ptr [r13 + 0]
    call    enchant_at
    mov     ecx, dword ptr [rax + 4]
    mov     edi, dword ptr [r13 + 4]
    cmp     edi, 1
    setge   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_en_off_ok]
    call    rt_check_eq
    mov     edi, dword ptr [r13 + 4]
    cmp     edi, ecx
    setle   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_en_off_ok]
    call    rt_check_eq
    # cost = level*(slot+1)+slot*2
    mov     eax, r12d
    inc     eax
    imul    eax, dword ptr [r13 + 4]
    mov     ecx, r12d
    shl     ecx, 1
    add     eax, ecx
    mov     edi, dword ptr [r13 + 8]
    mov     esi, eax
    lea     rdx, [rip + n_en_off_ok]
    call    rt_check_eq
    # defId matches def at index
    mov     rdi, rbx
    mov     esi, dword ptr [r13 + 0]
    call    enchant_at
    mov     edi, dword ptr [r13 + 12]
    mov     esi, dword ptr [rax + 0]
    lea     rdx, [rip + n_en_off_ok]
    call    rt_check_eq
.Lse_offer_next:
    inc     r12d
    jmp     .Lse_offer_chk
.Lse_offer_chk_done:
    # determinism
    mov     rdi, rbx
    mov     esi, 4242
    mov     edx, 1
    mov     ecx, 30
    lea     r8, [rip + s15f_outB]
    call    enchant_offer_roll
    lea     rdi, [rip + s15f_outA]
    lea     rsi, [rip + s15f_outB]
    mov     edx, 48
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_en_off_det]
    call    rt_check_eq
    # different seed
    mov     rdi, rbx
    mov     esi, 999
    mov     edx, 1
    mov     ecx, 30
    lea     r8, [rip + s15f_outB]
    call    enchant_offer_roll
    lea     rdi, [rip + s15f_outA]
    lea     rsi, [rip + s15f_outB]
    mov     edx, 48
    call    rt_memcmp
    test    eax, eax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_en_off_diff]
    call    rt_check_eq
    # tool mask 2
    mov     rdi, rbx
    mov     esi, 777
    mov     edx, 2
    mov     ecx, 20
    lea     r8, [rip + s15f_outA]
    call    enchant_offer_roll
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_en_off_tool]
    call    rt_check_eq
    xor     r12d, r12d
.Lse_tool_chk:
    cmp     r12d, 3
    jge     .Lse_tool_done
    mov     rax, r12
    shl     rax, 4
    lea     r13, [rip + s15f_outA]
    add     r13, rax
    mov     rdi, rbx
    mov     esi, dword ptr [r13 + 0]
    call    enchant_at
    mov     ecx, dword ptr [rax + 8]
    and     ecx, 2
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_en_off_tool]
    call    rt_check_eq
    inc     r12d
    jmp     .Lse_tool_chk
.Lse_tool_done:
    # no eligible: small registry with one weapon-only def, roll for tool mask 2
    call    enchant_registry_create
    mov     r14, rax
    mov     edi, 50
    lea     rsi, [rip + f_name_x]
    mov     edx, 1
    mov     ecx, 1
    mov     r8d, 1
    call    enchant_def_create
    mov     rdi, r14
    mov     rsi, rax
    call    enchant_register
    mov     rdi, r14
    mov     esi, 12
    mov     edx, 2
    mov     ecx, 20
    lea     r8, [rip + s15f_outA]
    call    enchant_offer_roll
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_en_off_none]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15f_outA + 0]
    mov     esi, -1
    lea     rdx, [rip + n_en_off_none_i]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15f_outA + 12]
    mov     esi, -1
    lea     rdx, [rip + n_en_off_none_i]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15f_outA + 16]
    mov     esi, -1
    lea     rdx, [rip + n_en_off_none_i]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15f_outA + 32]
    mov     esi, -1
    lea     rdx, [rip + n_en_off_none_i]
    call    rt_check_eq
    # offer invalid args
    mov     rdi, rbx
    mov     esi, 1
    xor     edx, edx
    mov     ecx, 10
    lea     r8, [rip + s15f_outA]
    call    enchant_offer_roll
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_en_off_bm1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 1
    xor     ecx, ecx
    lea     r8, [rip + s15f_outA]
    call    enchant_offer_roll
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_en_off_bm2]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 1
    mov     ecx, 31
    lea     r8, [rip + s15f_outA]
    call    enchant_offer_roll
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_en_off_bm3]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 1
    mov     ecx, 10
    xor     r8d, r8d
    call    enchant_offer_roll
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_en_off_bm4]
    call    rt_check_eq
    # zero seed
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 4
    mov     ecx, 10
    lea     r8, [rip + s15f_outA]
    call    enchant_offer_roll
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_en_off_s0]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 4
    mov     ecx, 10
    lea     r8, [rip + s15f_outB]
    call    enchant_offer_roll
    lea     rdi, [rip + s15f_outA]
    lea     rsi, [rip + s15f_outB]
    mov     edx, 48
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_en_off_s0d]
    call    rt_check_eq

    # extra packing
    call    item_registry_create
    lea     rdi, [rip + s15f_stack]
    mov     esi, 1
    mov     edx, 1
    xor     ecx, ecx
    call    item_stack_init
    mov     rdi, r12                # r12 currently 3 (loop counter); reload sharpness def
    mov     rdi, rbx
    xor     esi, esi
    call    enchant_at
    mov     r12, rax
    mov     rdi, r12
    mov     esi, 3
    lea     rdx, [rip + s15f_stack]
    call    enchant_apply_extra
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_en_ex_apply]
    call    rt_check_eq
    lea     rdx, [rip + s15f_stack]
    call    enchant_get_id
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_en_ex_id]
    call    rt_check_eq
    lea     rdx, [rip + s15f_stack]
    call    enchant_get_level
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_en_ex_lvl]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + s15f_stack + 16]
    mov     rsi, 0x30000
    xor     rdi, rsi
    setz    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_en_ex_raw]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 6
    lea     rdx, [rip + s15f_stack]
    call    enchant_apply_extra
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_en_ex_badlvl]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    call    enchant_at
    mov     r13, rax
    mov     rdi, r13
    mov     esi, 3
    lea     rdx, [rip + s15f_stack]
    call    enchant_apply_extra
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_en_ex_over]
    call    rt_check_eq
    lea     rdx, [rip + s15f_stack]
    call    enchant_get_id
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_en_ex_over]
    call    rt_check_eq
    lea     rdx, [rip + s15f_stack]
    call    enchant_clear
    lea     rdx, [rip + s15f_stack]
    call    enchant_get_id
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_en_ex_cid]
    call    rt_check_eq
    lea     rdx, [rip + s15f_stack]
    call    enchant_get_level
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_en_ex_clvl]
    call    rt_check_eq
    mov     qword ptr [rip + s15f_stack + 16], 0
    xor     edi, edi
    mov     esi, 1
    lea     rdx, [rip + s15f_stack]
    call    enchant_apply_extra
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_en_ex_nd]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    xor     edx, edx
    call    enchant_apply_extra
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_en_ex_ns]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    lea     rdx, [rip + s15f_stack]
    call    enchant_apply_extra
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_en_ex_l0]
    call    rt_check_eq

    # growth beyond initial capacity 8
    call    enchant_registry_create
    mov     rbx, rax
    xor     r12d, r12d
.Lse_grow:
    cmp     r12d, 9
    jge     .Lse_grow_done
    mov     edi, 100
    add     edi, r12d
    lea     rsi, [rip + f_name_x]
    mov     edx, 1
    mov     ecx, 1
    mov     r8d, 1
    call    enchant_def_create
    mov     rdi, rbx
    mov     rsi, rax
    call    enchant_register
    mov     edi, eax
    mov     esi, r12d
    lea     rdx, [rip + n_en_grow_reg]
    call    rt_check_eq
    inc     r12d
    jmp     .Lse_grow
.Lse_grow_done:
    mov     rdi, rbx
    call    enchant_count
    mov     edi, eax
    mov     esi, 9
    lea     rdx, [rip + n_en_grow_cnt]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 108
    call    enchant_find_by_id
    mov     edi, eax
    mov     esi, 8
    lea     rdx, [rip + n_en_grow_fid]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 8
    call    enchant_at
    mov     edi, dword ptr [rax + 0]
    mov     esi, 108
    lea     rdx, [rip + n_en_grow_at]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + f_name_x]
    call    enchant_find_by_name
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_en_grow_nm]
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
