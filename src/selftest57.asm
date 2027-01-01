.intel_syntax noprefix

# selftest57.asm - Slice 56: exact PistonStructureResolver translation tests.

.equ T57_IN, 0
.equ T57_CTX, 56
.equ T57_TMP, 664
.equ T57_FRAME, 736

.section .rodata
.align 8
t57_pr_name0: .asciz "PUSH_PULL"
t57_pr_name1: .asciz "PUSH"
t57_pr_name2: .asciz "POPPED"
t57_pr_name3: .asciz "IMMOVEABLE"
t57_pr_name4: .asciz "IGNORE_ENTITY"

t57_s_limit:   .asciz "s57 piston_push_limit == 12"
t57_s_prcnt:   .asciz "s57 push_reaction_count == 5"
t57_s_prn0:    .asciz "s57 push_reaction_name 0 == PUSH_PULL"
t57_s_prn1:    .asciz "s57 push_reaction_name 1 == PUSH"
t57_s_prn2:    .asciz "s57 push_reaction_name 2 == POPPED"
t57_s_prn3:    .asciz "s57 push_reaction_name 3 == IMMOVEABLE"
t57_s_prn4:    .asciz "s57 push_reaction_name 4 == IGNORE_ENTITY"
t57_s_prbad:   .asciz "s57 push_reaction_name 5 == NULL"
t57_s_initsz:  .asciz "s57 piston_input_size == 56"
t57_s_ctxsz:   .asciz "s57 piston_ctx_size == 608"

t57_s_init_bad_dir: .asciz "s57 init rejects dir 6"
t57_s_init_bad_ext: .asciz "s57 init rejects ext 2"
t57_s_init_bad_y:   .asciz "s57 init rejects minY > maxY"
t57_s_init_ok:      .asciz "s57 init ok"
t57_s_pushdir_ext:  .asciz "s57 extending pushDir == EAST(5)"
t57_s_pushdir_ret:  .asciz "s57 retracting pushDir == WEST(4)"

t57_s_stone_ok:     .asciz "s57 stone front resolves"
t57_s_stone_cnt:    .asciz "s57 stone front pushCount == 1"
t57_s_stone_idx:    .asciz "s57 stone front toPush[0] == (1,0,0)"
t57_s_stone_dst:    .asciz "s57 stone front destroyCount == 0"

t57_s_chain_ok:     .asciz "s57 12-block chain resolves"
t57_s_chain_cnt:    .asciz "s57 12-block chain pushCount == 12"
t57_s_chain_last:   .asciz "s57 12-block chain last == (12,0,0)"
t57_s_chain13_bad:  .asciz "s57 13-block chain rejected"
t57_s_chain13_cnt:  .asciz "s57 13-block chain keeps 12 entries"

t57_s_air_ok:       .asciz "s57 air front resolves"
t57_s_air_cnt:      .asciz "s57 air front pushCount == 0"
t57_s_air_dst:      .asciz "s57 air front destroyCount == 0"

t57_s_pop_ok:       .asciz "s57 poppy front resolves"
t57_s_pop_cnt:      .asciz "s57 poppy front pushCount == 0"
t57_s_pop_dst:      .asciz "s57 poppy front destroyCount == 1"
t57_s_pop_idx:      .asciz "s57 poppy front destroy[0] == (1,0,0)"
t57_s_pop_retract:  .asciz "s57 poppy retract rejected"
t57_s_pop_rdst:     .asciz "s57 poppy retract destroyCount == 0"

t57_s_obs_bad:      .asciz "s57 obsidian front rejected"
t57_s_chest_bad:    .asciz "s57 chest front rejected"
t57_s_unbreak_bad:  .asciz "s57 hardness -1 front rejected"
t57_s_pushonly_ok:  .asciz "s57 push-only extending accepted"
t57_s_pushonly_cnt: .asciz "s57 push-only extending pushCount == 1"
t57_s_pushonly_ret: .asciz "s57 push-only retract rejected"

t57_s_branch_ok:    .asciz "s57 slime side branch resolves"
t57_s_branch_cnt:   .asciz "s57 slime side branch pushCount == 2"
t57_s_branch_main:  .asciz "s57 branch list[0] == (1,0,0)"
t57_s_branch_side:  .asciz "s57 branch list[1] == (1,1,0)"

t57_s_hs_ok:        .asciz "s57 honey/slime non-stick resolves"
t57_s_hs_cnt:       .asciz "s57 honey/slime non-stick pushCount == 1"
t57_s_sticky_hs_ok: .asciz "s57 honey sticks to stone resolves"
t57_s_sticky_hs_cnt:.asciz "s57 honey+stone side pushCount == 2"
t57_s_sticky_hs_idx:.asciz "s57 honey+stone side index (1,0,1) == 1"

t57_s_pull_ok:      .asciz "s57 branch slime pull-back resolves"
t57_s_pull_cnt:     .asciz "s57 branch pull-back pushCount == 3"
t57_s_pull_behind:  .asciz "s57 branch pull-back includes (0,1,0)"
t57_s_pull_side:    .asciz "s57 branch pull-back includes (1,1,0)"

t57_s_col_ok:       .asciz "s57 collision reorder resolves"
t57_s_col_cnt:      .asciz "s57 collision reorder pushCount == 11"
t57_s_col_dcnt:     .asciz "s57 collision reorder destroyCount == 1"
t57_s_col_didx:     .asciz "s57 collision destroy[0] == (4,1,0)"
t57_s_col_i0:       .asciz "s57 collision list[0] == (1,0,0)"
t57_s_col_i1:       .asciz "s57 collision list[1] == (2,0,0)"
t57_s_col_i2:       .asciz "s57 collision list[2] == (3,0,0)"
t57_s_col_i3:       .asciz "s57 collision list[3] == (1,0,1)"
t57_s_col_i4:       .asciz "s57 collision list[4] == (2,1,0)"
t57_s_col_i5:       .asciz "s57 collision list[5] == (3,1,0)"
t57_s_col_i6:       .asciz "s57 collision list[6] == (3,0,-1)"
t57_s_col_i7:       .asciz "s57 collision list[7] == (4,0,-1)"
t57_s_col_i8:       .asciz "s57 collision list[8] == (1,1,1)"
t57_s_col_i9:       .asciz "s57 collision list[9] == (2,1,1)"
t57_s_col_i10:      .asciz "s57 collision list[10] == (4,1,-1)"
t57_s_retract_ok:   .asciz "s57 retraction stone resolves"
t57_s_retract_cnt:  .asciz "s57 retraction pushCount == 1"
t57_s_retract_idx:  .asciz "s57 retraction toPush[0] == (2,0,0)"
t57_s_retract_obs:  .asciz "s57 retraction obsidian rejected"
t57_s_piston_ret_ok:   .asciz "s57 retracted piston front resolves"
t57_s_piston_ret_cnt:  .asciz "s57 retracted piston front pushCount == 1"
t57_s_piston_ret_idx:  .asciz "s57 retracted piston front toPush[0] == (1,0,0)"
t57_s_piston_ext_bad:  .asciz "s57 extended piston front rejected"
t57_s_piston_ret2_ok:  .asciz "s57 retracted piston retraction resolves"
t57_s_piston_ret2_cnt: .asciz "s57 retracted piston retraction pushCount == 1"
t57_s_piston_ret2_idx: .asciz "s57 retracted piston retraction toPush[0] == (2,0,0)"
t57_s_piston_ext2_bad: .asciz "s57 extended piston retraction rejected"
t57_s_border_reject:   .asciz "s57 world border rejects front outside maxX"
t57_s_border_inside:   .asciz "s57 world border accepts front at minX"
t57_s_defborder_rej:   .asciz "s57 default border rejects x=29999984"
t57_s_defborder_ok:    .asciz "s57 default border accepts x=29999983"
.align 8
t57_d_zero:    .double 0.0
t57_d_sixteen: .double 16.0

.section .bss
.align 8
t57_wb_ptr: .skip 8

.section .text
.macro T57_EQ expect, name
    mov     edi, eax
    mov     esi, \expect
    lea     rdx, [rip + \name]
    call    rt_check_eq
.endm

.macro T57_TRUE name
    test    eax, eax
    setne   al
    movzx   eax, al
    T57_EQ 1, \name
.endm

.macro T57_INPUT x, y, z, dir, ext
    mov     qword ptr [rsp + T57_IN + 0], r15
    mov     qword ptr [rsp + T57_IN + 8], r14
    mov     dword ptr [rsp + T57_IN + 16], \x
    mov     dword ptr [rsp + T57_IN + 20], \y
    mov     dword ptr [rsp + T57_IN + 24], \z
    mov     dword ptr [rsp + T57_IN + 28], \dir
    mov     dword ptr [rsp + T57_IN + 32], \ext
    mov     dword ptr [rsp + T57_IN + 36], -64
    mov     dword ptr [rsp + T57_IN + 40], 319
    mov     dword ptr [rsp + T57_IN + 44], 0
    mov     qword ptr [rsp + T57_IN + 48], 0
.endm

.macro T57_INIT_WB x, y, z, dir, ext, name
    T57_INPUT \x, \y, \z, \dir, \ext
    mov     rax, qword ptr [rip + t57_wb_ptr]
    mov     qword ptr [rsp + T57_IN + 48], rax
    lea     rdi, [rsp + T57_CTX]
    lea     rsi, [rsp + T57_IN]
    call    piston_ctx_init
    T57_EQ 1, \name
.endm

.macro T57_INIT x, y, z, dir, ext, name
    T57_INPUT \x, \y, \z, \dir, \ext
    lea     rdi, [rsp + T57_CTX]
    lea     rsi, [rsp + T57_IN]
    call    piston_ctx_init
    T57_EQ 1, \name
.endm

.macro T57_SET x, y, z, state
    mov     rdi, r15
    mov     esi, \x
    mov     edx, \y
    mov     ecx, \z
    mov     r8d, \state
    call    world_set_block
.endm

.macro T57_RESOLVE name, expect
    lea     rdi, [rsp + T57_CTX]
    call    piston_ctx_resolve
    T57_EQ \expect, \name
.endm

.macro T57_PUSHCNT name, expect
    lea     rdi, [rsp + T57_CTX]
    call    piston_ctx_push_count
    T57_EQ \expect, \name
.endm

.macro T57_DESTCNT name, expect
    lea     rdi, [rsp + T57_CTX]
    call    piston_ctx_destroy_count
    T57_EQ \expect, \name
.endm

.macro T57_PUSHIDX name, expect, x, y, z
    lea     rdi, [rsp + T57_CTX]
    mov     esi, \x
    mov     edx, \y
    mov     ecx, \z
    call    piston_ctx_push_index
    T57_EQ \expect, \name
.endm

.macro T57_DESTIDX name, expect, x, y, z
    lea     rdi, [rsp + T57_CTX]
    mov     esi, \x
    mov     edx, \y
    mov     ecx, \z
    call    piston_ctx_destroy_index
    T57_EQ \expect, \name
.endm

# t57_clear(rdi=world) -> clear test region x=0..14,y=-1..3,z=-2..2 to air
.type t57_clear, @function
t57_clear:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r15, rdi
    xor     r12d, r12d
.Lt57c_x:
    cmp     r12d, 15
    jge     .Lt57c_done
    mov     r13d, -1
.Lt57c_y:
    cmp     r13d, 3
    jg      .Lt57c_xnext
    mov     r14d, -2
.Lt57c_z:
    cmp     r14d, 2
    jg      .Lt57c_ynext
    mov     rdi, r15
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, r14d
    xor     r8d, r8d
    call    world_set_block
    inc     r14d
    jmp     .Lt57c_z
.Lt57c_ynext:
    inc     r13d
    jmp     .Lt57c_y
.Lt57c_xnext:
    inc     r12d
    jmp     .Lt57c_x
.Lt57c_done:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global selftest57_main
.type selftest57_main, @function
selftest57_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, T57_FRAME

    call    piston_push_limit
    T57_EQ 12, t57_s_limit
    call    piston_push_reaction_count
    T57_EQ 5, t57_s_prcnt
    call    piston_input_size
    T57_EQ 56, t57_s_initsz
    call    piston_ctx_size
    T57_EQ 608, t57_s_ctxsz

    xor     edi, edi
    call    piston_push_reaction_name
    mov     rdi, rax
    lea     rsi, [rip + t57_pr_name0]
    call    rt_strcmp
    T57_EQ 0, t57_s_prn0
    mov     edi, 1
    call    piston_push_reaction_name
    mov     rdi, rax
    lea     rsi, [rip + t57_pr_name1]
    call    rt_strcmp
    T57_EQ 0, t57_s_prn1
    mov     edi, 2
    call    piston_push_reaction_name
    mov     rdi, rax
    lea     rsi, [rip + t57_pr_name2]
    call    rt_strcmp
    T57_EQ 0, t57_s_prn2
    mov     edi, 3
    call    piston_push_reaction_name
    mov     rdi, rax
    lea     rsi, [rip + t57_pr_name3]
    call    rt_strcmp
    T57_EQ 0, t57_s_prn3
    mov     edi, 4
    call    piston_push_reaction_name
    mov     rdi, rax
    lea     rsi, [rip + t57_pr_name4]
    call    rt_strcmp
    T57_EQ 0, t57_s_prn4
    mov     edi, 5
    call    piston_push_reaction_name
    test    rax, rax
    sete    al
    movzx   eax, al
    T57_EQ 1, t57_s_prbad

    xor     edi, edi
    call    world_create
    mov     r15, rax
    call    piston_default_table
    mov     r14, rax

    # invalid init inputs
    T57_INPUT 0, 0, 0, 6, 1
    lea     rdi, [rsp + T57_CTX]
    lea     rsi, [rsp + T57_IN]
    call    piston_ctx_init
    T57_EQ 0, t57_s_init_bad_dir
    T57_INPUT 0, 0, 0, 5, 2
    lea     rdi, [rsp + T57_CTX]
    lea     rsi, [rsp + T57_IN]
    call    piston_ctx_init
    T57_EQ 0, t57_s_init_bad_ext
    T57_INPUT 0, 0, 0, 5, 1
    mov     dword ptr [rsp + T57_IN + 36], 300
    mov     dword ptr [rsp + T57_IN + 40], -64
    lea     rdi, [rsp + T57_CTX]
    lea     rsi, [rsp + T57_IN]
    call    piston_ctx_init
    T57_EQ 0, t57_s_init_bad_y

    # 1) single stone
    call    t57_clear_prep
    T57_SET 1, 0, 0, 1
    T57_INIT 0, 0, 0, 5, 1, t57_s_init_ok
    lea     rdi, [rsp + T57_CTX]
    call    piston_ctx_push_dir
    T57_EQ 5, t57_s_pushdir_ext
    T57_RESOLVE t57_s_stone_ok, 1
    T57_PUSHCNT t57_s_stone_cnt, 1
    T57_PUSHIDX t57_s_stone_idx, 0, 1, 0, 0
    T57_DESTCNT t57_s_stone_dst, 0

    # 2) 12-block chain
    call    t57_clear_prep
    mov     ebx, 1
.Lt57_set12:
    cmp     ebx, 12
    jg      .Lt57_set12_done
    T57_SET ebx, 0, 0, 1
    inc     ebx
    jmp     .Lt57_set12
.Lt57_set12_done:
    T57_INIT 0, 0, 0, 5, 1, t57_s_init_ok
    T57_RESOLVE t57_s_chain_ok, 1
    T57_PUSHCNT t57_s_chain_cnt, 12
    T57_PUSHIDX t57_s_chain_last, 11, 12, 0, 0

    # 3) 13-block chain fails
    call    t57_clear_prep
    mov     ebx, 1
.Lt57_set13:
    cmp     ebx, 13
    jg      .Lt57_set13_done
    T57_SET ebx, 0, 0, 1
    inc     ebx
    jmp     .Lt57_set13
.Lt57_set13_done:
    T57_INIT 0, 0, 0, 5, 1, t57_s_init_ok
    T57_RESOLVE t57_s_chain13_bad, 0
    T57_PUSHCNT t57_s_chain13_cnt, 12

    # 4) air front
    call    t57_clear_prep
    T57_INIT 0, 0, 0, 5, 1, t57_s_init_ok
    T57_RESOLVE t57_s_air_ok, 1
    T57_PUSHCNT t57_s_air_cnt, 0
    T57_DESTCNT t57_s_air_dst, 0

    # 5) poppy front extending destroys, retracting rejects
    call    t57_clear_prep
    T57_SET 1, 0, 0, 5
    T57_INIT 0, 0, 0, 5, 1, t57_s_init_ok
    T57_RESOLVE t57_s_pop_ok, 1
    T57_PUSHCNT t57_s_pop_cnt, 0
    T57_DESTCNT t57_s_pop_dst, 1
    T57_DESTIDX t57_s_pop_idx, 0, 1, 0, 0
    call    t57_clear_prep
    T57_SET 2, 0, 0, 5
    T57_INIT 0, 0, 0, 5, 0, t57_s_init_ok
    T57_RESOLVE t57_s_pop_retract, 0
    T57_DESTCNT t57_s_pop_rdst, 0

    # 6) obsidian / chest / hardness -1 / push-only
    call    t57_clear_prep
    T57_SET 1, 0, 0, 6
    T57_INIT 0, 0, 0, 5, 1, t57_s_init_ok
    T57_RESOLVE t57_s_obs_bad, 0
    call    t57_clear_prep
    T57_SET 1, 0, 0, 7
    T57_INIT 0, 0, 0, 5, 1, t57_s_init_ok
    T57_RESOLVE t57_s_chest_bad, 0
    call    t57_clear_prep
    T57_SET 1, 0, 0, 9
    T57_INIT 0, 0, 0, 5, 1, t57_s_init_ok
    T57_RESOLVE t57_s_unbreak_bad, 0
    call    t57_clear_prep
    T57_SET 1, 0, 0, 8
    T57_INIT 0, 0, 0, 5, 1, t57_s_init_ok
    T57_RESOLVE t57_s_pushonly_ok, 1
    T57_PUSHCNT t57_s_pushonly_cnt, 1
    call    t57_clear_prep
    T57_SET 2, 0, 0, 8
    T57_INIT 0, 0, 0, 5, 0, t57_s_init_ok
    T57_RESOLVE t57_s_pushonly_ret, 0

    # 7) slime side branch
    call    t57_clear_prep
    T57_SET 1, 0, 0, 2
    T57_SET 1, 1, 0, 1
    T57_INIT 0, 0, 0, 5, 1, t57_s_init_ok
    T57_RESOLVE t57_s_branch_ok, 1
    T57_PUSHCNT t57_s_branch_cnt, 2
    T57_PUSHIDX t57_s_branch_main, 0, 1, 0, 0
    T57_PUSHIDX t57_s_branch_side, 1, 1, 1, 0

    # 8) honey/slime do not stick; honey+stone sticks
    call    t57_clear_prep
    T57_SET 1, 0, 0, 2
    T57_SET 1, 0, 1, 3
    T57_INIT 0, 0, 0, 5, 1, t57_s_init_ok
    T57_RESOLVE t57_s_hs_ok, 1
    T57_PUSHCNT t57_s_hs_cnt, 1
    call    t57_clear_prep
    T57_SET 1, 0, 0, 3
    T57_SET 1, 0, 1, 1
    T57_INIT 0, 0, 0, 5, 1, t57_s_init_ok
    T57_RESOLVE t57_s_sticky_hs_ok, 1
    T57_PUSHCNT t57_s_sticky_hs_cnt, 2
    T57_PUSHIDX t57_s_sticky_hs_idx, 1, 1, 0, 1

    # 9) branch pull-back sticky chain: (1,0,0) slime, (1,1,0) slime, (0,1,0) slime
    call    t57_clear_prep
    T57_SET 1, 0, 0, 2
    T57_SET 1, 1, 0, 2
    T57_SET 0, 1, 0, 2
    T57_INIT 0, 0, 0, 5, 1, t57_s_init_ok
    T57_RESOLVE t57_s_pull_ok, 1
    T57_PUSHCNT t57_s_pull_cnt, 3
    T57_PUSHIDX t57_s_pull_behind, 1, 0, 1, 0
    T57_PUSHIDX t57_s_pull_side, 2, 1, 1, 0

    # 9b) collision reorder (found by exhaustive model search; triggers reorderListAtCollision)
    call    t57_clear_prep
    T57_SET 1, 0, 0, 2
    T57_SET 1, 0, 1, 2
    T57_SET 1, 1, 1, 1
    T57_SET 2, -1, 0, 2
    T57_SET 2, -1, 1, 2
    T57_SET 2, 0, 0, 1
    T57_SET 2, 1, 0, 3
    T57_SET 2, 1, 1, 3
    T57_SET 3, 0, -1, 1
    T57_SET 3, 0, 0, 3
    T57_SET 3, 1, 0, 1
    T57_SET 4, -1, 1, 1
    T57_SET 4, 0, -1, 3
    T57_SET 4, 0, 1, 1
    T57_SET 4, 1, -1, 1
    T57_SET 4, 1, 0, 5
    T57_INIT 0, 0, 0, 5, 1, t57_s_init_ok
    T57_RESOLVE t57_s_col_ok, 1
    T57_PUSHCNT t57_s_col_cnt, 11
    T57_DESTCNT t57_s_col_dcnt, 1
    T57_DESTIDX t57_s_col_didx, 0, 4, 1, 0
    T57_PUSHIDX t57_s_col_i0, 0, 1, 0, 0
    T57_PUSHIDX t57_s_col_i1, 1, 2, 0, 0
    T57_PUSHIDX t57_s_col_i2, 2, 3, 0, 0
    T57_PUSHIDX t57_s_col_i3, 3, 1, 0, 1
    T57_PUSHIDX t57_s_col_i4, 4, 2, 1, 0
    T57_PUSHIDX t57_s_col_i5, 5, 3, 1, 0
    T57_PUSHIDX t57_s_col_i6, 6, 3, 0, -1
    T57_PUSHIDX t57_s_col_i7, 7, 4, 0, -1
    T57_PUSHIDX t57_s_col_i8, 8, 1, 1, 1
    T57_PUSHIDX t57_s_col_i9, 9, 2, 1, 1
    T57_PUSHIDX t57_s_col_i10, 10, 4, 1, -1

    # 10) retraction: stone at (2,0,0), pushDir=WEST, list[0]=(2,0,0)
    call    t57_clear_prep
    T57_SET 2, 0, 0, 1
    T57_INIT 0, 0, 0, 5, 0, t57_s_init_ok
    lea     rdi, [rsp + T57_CTX]
    call    piston_ctx_push_dir
    T57_EQ 4, t57_s_pushdir_ret
    T57_RESOLVE t57_s_retract_ok, 1
    T57_PUSHCNT t57_s_retract_cnt, 1
    T57_PUSHIDX t57_s_retract_idx, 0, 2, 0, 0
    call    t57_clear_prep
    T57_SET 2, 0, 0, 6
    T57_INIT 0, 0, 0, 5, 0, t57_s_init_ok
    T57_RESOLVE t57_s_retract_obs, 0

    # 11) piston base states: retracted is pushable, extended is not
    call    t57_clear_prep
    T57_SET 1, 0, 0, 11
    T57_INIT 0, 0, 0, 5, 1, t57_s_init_ok
    T57_RESOLVE t57_s_piston_ret_ok, 1
    T57_PUSHCNT t57_s_piston_ret_cnt, 1
    T57_PUSHIDX t57_s_piston_ret_idx, 0, 1, 0, 0
    call    t57_clear_prep
    T57_SET 1, 0, 0, 12
    T57_INIT 0, 0, 0, 5, 1, t57_s_init_ok
    T57_RESOLVE t57_s_piston_ext_bad, 0
    call    t57_clear_prep
    T57_SET 2, 0, 0, 11
    T57_INIT 0, 0, 0, 5, 0, t57_s_init_ok
    T57_RESOLVE t57_s_piston_ret2_ok, 1
    T57_PUSHCNT t57_s_piston_ret2_cnt, 1
    T57_PUSHIDX t57_s_piston_ret2_idx, 0, 2, 0, 0
    call    t57_clear_prep
    T57_SET 2, 0, 0, 12
    T57_INIT 0, 0, 0, 5, 0, t57_s_init_ok
    T57_RESOLVE t57_s_piston_ext2_bad, 0

    # 12) WorldBorder check (size 16 centered at 0 => [-8, 8))
    movsd   xmm0, qword ptr [rip + t57_d_zero]
    movsd   xmm1, qword ptr [rip + t57_d_zero]
    call    wb_create
    mov     qword ptr [rip + t57_wb_ptr], rax
    mov     rdi, rax
    movsd   xmm0, qword ptr [rip + t57_d_sixteen]
    call    wb_set_size
    # piston at x=7, front x=8 is outside maxX=8 -> rejected
    call    t57_clear_prep
    T57_SET 8, 0, 0, 1
    T57_INIT_WB 7, 0, 0, 5, 1, t57_s_init_ok
    T57_RESOLVE t57_s_border_reject, 0
    # piston at x=-9, front x=-8 is inside (minX inclusive) -> resolves
    call    t57_clear_prep
    T57_SET -8, 0, 0, 1
    T57_INIT_WB -9, 0, 0, 5, 1, t57_s_init_ok
    T57_RESOLVE t57_s_border_inside, 1
    # default border (NULL): maxX=29999984 is exclusive, 29999983 is inside
    call    t57_clear_prep
    T57_SET 29999984, 0, 0, 1
    T57_INIT 29999983, 0, 0, 5, 1, t57_s_init_ok
    T57_RESOLVE t57_s_defborder_rej, 0
    call    t57_clear_prep
    T57_SET 29999983, 0, 5, 1
    T57_INIT 29999982, 0, 5, 5, 1, t57_s_init_ok
    T57_RESOLVE t57_s_defborder_ok, 1

.Lt57_done:
    add     rsp, T57_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.size selftest57_main, . - selftest57_main

# helper uses r15 world from caller frame; preserves r15/r14/r13/r12/rbx
.type t57_clear_prep, @function
t57_clear_prep:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rdi, r15
    call    t57_clear
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
