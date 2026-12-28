.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 9 selftests: boss bar
# ---------------------------------------------------------------------------

.section .bss
.align 16
s15i_buf:  .skip 160
s15i_buf2: .skip 160

.section .rodata
.align 8
i_half: .double 0.5
i_one:  .double 1.0
i_zero: .double 0.0

i_boss:  .asciz "Boss"
i_new:   .asciz "New Title"
i_empty: .asciz ""

n_bb_create: .asciz "bossbar.create.nonnull"
n_bb_title:  .asciz "bossbar.create.title"
n_bb_tlen:   .asciz "bossbar.create.title_len"
n_bb_color:  .asciz "bossbar.create.color"
n_bb_over:   .asciz "bossbar.create.overlay"
n_bb_vis:    .asciz "bossbar.create.visible"
n_bb_flags:  .asciz "bossbar.create.flags"
n_bb_pc:     .asciz "bossbar.create.player_count"
n_bb_hasp:   .asciz "bossbar.create.has_player"
n_bb_prog:   .asciz "bossbar.create.progress_one"
n_bb_bad1:   .asciz "bossbar.create.bad_color_reject"
n_bb_bad2:   .asciz "bossbar.create.bad_overlay_reject"
n_bb_bad3:   .asciz "bossbar.create.long_title_reject"
n_bb_bad4:   .asciz "bossbar.create.null_title_reject"
n_bb_empty:  .asciz "bossbar.create.empty_title_ok"
n_bb_emptyl: .asciz "bossbar.create.empty_title_len0"

n_bb_st:     .asciz "bossbar.title.set_ok"
n_bb_stol:   .asciz "bossbar.title.updated_len"
n_bb_ststr:  .asciz "bossbar.title.updated_string"
n_bb_stlong: .asciz "bossbar.title.too_long_reject"
n_bb_stnull: .asciz "bossbar.title.null_ptr_reject"
n_bb_stkeep: .asciz "bossbar.title.rejected_keeps_old"
n_bb_stclear:.asciz "bossbar.title.clear_ok"
n_bb_stclr0:.asciz "bossbar.title.cleared_len0"
n_bb_stclrs:.asciz "bossbar.title.cleared_empty"

n_bb_p05:    .asciz "bossbar.progress.set_half"
n_bb_p05g:   .asciz "bossbar.progress.get_half"
n_bb_pneg:   .asciz "bossbar.progress.neg_clamped_ok"
n_bb_pneg0:  .asciz "bossbar.progress.neg_clamped_zero"
n_bb_phi:    .asciz "bossbar.progress.high_clamped_ok"
n_bb_phi1:   .asciz "bossbar.progress.high_clamped_one"
n_bb_pnan:   .asciz "bossbar.progress.nan_reject"
n_bb_pnank:  .asciz "bossbar.progress.nan_keeps_one"

n_bb_c6:     .asciz "bossbar.color.set6"
n_bb_c6g:    .asciz "bossbar.color.get6"
n_bb_c7:     .asciz "bossbar.color.set7_reject"
n_bb_c7g:    .asciz "bossbar.color.keeps6"
n_bb_cneg:   .asciz "bossbar.color.set_neg_reject"
n_bb_o1:     .asciz "bossbar.overlay.set1"
n_bb_o1g:    .asciz "bossbar.overlay.get1"
n_bb_o2:     .asciz "bossbar.overlay.set2_reject"
n_bb_o2g:    .asciz "bossbar.overlay.keeps1"

n_bb_v0:     .asciz "bossbar.visible.set0"
n_bb_v0g:    .asciz "bossbar.visible.get0"
n_bb_v1:     .asciz "bossbar.visible.set1"
n_bb_v1g:    .asciz "bossbar.visible.get1"
n_bb_v2:     .asciz "bossbar.visible.set2_reject"
n_bb_v2g:    .asciz "bossbar.visible.keeps1"

n_bb_f0:     .asciz "bossbar.flag.bit0_on"
n_bb_f1:     .asciz "bossbar.flag.bit1_off"
n_bb_f2:     .asciz "bossbar.flag.bit2_on"
n_bb_fg5:    .asciz "bossbar.flag.get5"
n_bb_fbad:   .asciz "bossbar.flag.bit3_reject"
n_bb_fval:   .asciz "bossbar.flag.bad_value_reject"
n_bb_fg5b:   .asciz "bossbar.flag.still5"

n_bb_a3:     .asciz "bossbar.player.add3_ret1"
n_bb_h3:     .asciz "bossbar.player.has3"
n_bb_a3dup:  .asciz "bossbar.player.add3_again_ret2"
n_bb_a63:    .asciz "bossbar.player.add63_ret1"
n_bb_a64:    .asciz "bossbar.player.add64_reject"
n_bb_aneg:   .asciz "bossbar.player.add_neg_reject"
n_bb_cnt2:   .asciz "bossbar.player.count2"
n_bb_r3:     .asciz "bossbar.player.remove3_ret1"
n_bb_cnt1:   .asciz "bossbar.player.count1"
n_bb_h3b:    .asciz "bossbar.player.has3_false"
n_bb_r3b:    .asciz "bossbar.player.remove3_again_ret2"
n_bb_r5:     .asciz "bossbar.player.remove5_absent_ret2"
n_bb_h63:    .asciz "bossbar.player.has63"
n_bb_clr:    .asciz "bossbar.player.clear_count0"
n_bb_h63b:   .asciz "bossbar.player.cleared_has63_false"
n_bb_a7:     .asciz "bossbar.player.add7"
n_bb_a42:    .asciz "bossbar.player.add42"
n_bb_cnt2b:  .asciz "bossbar.player.count2_again"

n_bb_ser:    .asciz "bossbar.serialize.len112"
n_bb_magic:  .asciz "bossbar.serialize.magic"
n_bb_serbad1:.asciz "bossbar.serialize.null_bar_reject"
n_bb_serbad2:.asciz "bossbar.serialize.null_out_reject"
n_bb_serbad3:.asciz "bossbar.serialize.short_cap_reject"
n_bb_de:     .asciz "bossbar.deserialize.ok"
n_bb_detitle:.asciz "bossbar.deserialize.title"
n_bb_detlen: .asciz "bossbar.deserialize.title_len"
n_bb_decolor:.asciz "bossbar.deserialize.color"
n_bb_deover: .asciz "bossbar.deserialize.overlay"
n_bb_deflag: .asciz "bossbar.deserialize.flags"
n_bb_deprog: .asciz "bossbar.deserialize.progress"
n_bb_dev:    .asciz "bossbar.deserialize.visible"
n_bb_de7:    .asciz "bossbar.deserialize.has7"
n_bb_de42:   .asciz "bossbar.deserialize.has42"
n_bb_decnt:  .asciz "bossbar.deserialize.player_count2"
n_bb_delen:  .asciz "bossbar.deserialize.short_len_reject"
n_bb_demagic:.asciz "bossbar.deserialize.bad_magic_reject"
n_bb_decol:  .asciz "bossbar.deserialize.bad_color_reject"
n_bb_deov:   .asciz "bossbar.deserialize.bad_overlay_reject"
n_bb_detl:   .asciz "bossbar.deserialize.bad_titlelen_reject"
n_bb_devs:   .asciz "bossbar.deserialize.bad_visible_reject"
n_bb_depn:   .asciz "bossbar.deserialize.nan_progress_reject"
n_bb_defg:   .asciz "bossbar.deserialize.bad_flags_reject"
n_bb_de0:    .asciz "bossbar.deserialize.empty_title_ok"
n_bb_de0l:   .asciz "bossbar.deserialize.empty_title_len0"
n_bb_de0s:   .asciz "bossbar.deserialize.empty_title_string"

.section .text

.type t15i_dbl_eq, @function
t15i_dbl_eq:
    ucomisd xmm0, xmm1
    sete    al
    setnp   cl
    and     al, cl
    movzx   eax, al
    ret

.global selftest15i_main
.type selftest15i_main, @function
selftest15i_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 64

    lea     rdi, [rip + i_boss]
    mov     esi, 4
    mov     edx, 1
    xor     ecx, ecx
    call    bossbar_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bb_create]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_get_title
    mov     rdi, rax
    lea     rsi, [rip + i_boss]
    call    rt_strcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_title]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_title_len
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_bb_tlen]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_get_color
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_color]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_get_overlay
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_over]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_is_visible
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_vis]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_get_flags
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_flags]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_player_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_pc]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    call    bossbar_has_player
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_hasp]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_get_progress
    movsd   xmm1, qword ptr [rip + i_one]
    call    t15i_dbl_eq
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_prog]
    call    rt_check_eq
    # invalid creates
    lea     rdi, [rip + i_boss]
    mov     esi, 4
    mov     edx, 7
    xor     ecx, ecx
    call    bossbar_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bb_bad1]
    call    rt_check_eq
    lea     rdi, [rip + i_boss]
    mov     esi, 4
    mov     edx, 1
    mov     ecx, 2
    call    bossbar_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bb_bad2]
    call    rt_check_eq
    lea     rdi, [rip + i_boss]
    mov     esi, 64
    mov     edx, 1
    xor     ecx, ecx
    call    bossbar_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bb_bad3]
    call    rt_check_eq
    xor     edi, edi
    mov     esi, 3
    mov     edx, 1
    xor     ecx, ecx
    call    bossbar_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bb_bad4]
    call    rt_check_eq
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    bossbar_create
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bb_empty]
    call    rt_check_eq
    mov     rdi, r12
    call    bossbar_title_len
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_emptyl]
    call    rt_check_eq

    # title update
    mov     rdi, rbx
    lea     rsi, [rip + i_new]
    mov     edx, 9
    call    bossbar_set_title
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_st]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_title_len
    mov     edi, eax
    mov     esi, 9
    lea     rdx, [rip + n_bb_stol]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_get_title
    mov     rdi, rax
    lea     rsi, [rip + i_new]
    call    rt_strcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_ststr]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + i_new]
    mov     edx, 64
    call    bossbar_set_title
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_stlong]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 1
    call    bossbar_set_title
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_stnull]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_title_len
    mov     edi, eax
    mov     esi, 9
    lea     rdx, [rip + n_bb_stkeep]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    call    bossbar_set_title
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_stclear]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_title_len
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_stclr0]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_get_title
    mov     rdi, rax
    lea     rsi, [rip + i_empty]
    call    rt_strcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_stclrs]
    call    rt_check_eq
    # restore title Boss
    mov     rdi, rbx
    lea     rsi, [rip + i_boss]
    mov     edx, 4
    call    bossbar_set_title

    # progress
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rip + i_half]
    call    bossbar_set_progress
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_p05]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_get_progress
    movsd   xmm1, qword ptr [rip + i_half]
    call    t15i_dbl_eq
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_p05g]
    call    rt_check_eq
    mov     rdi, rbx
    mov     rax, 0xBFD0000000000000   # -0.25
    movq    xmm0, rax
    call    bossbar_set_progress
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_pneg]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_get_progress
    pxor    xmm1, xmm1
    call    t15i_dbl_eq
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_pneg0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     rax, 0x3FF8000000000000   # 1.5
    movq    xmm0, rax
    call    bossbar_set_progress
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_phi]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_get_progress
    movsd   xmm1, qword ptr [rip + i_one]
    call    t15i_dbl_eq
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_phi1]
    call    rt_check_eq
    mov     rdi, rbx
    movabs  rax, 0x7FF8000000000000
    movq    xmm0, rax
    call    bossbar_set_progress
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_pnan]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_get_progress
    movsd   xmm1, qword ptr [rip + i_one]
    call    t15i_dbl_eq
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_pnank]
    call    rt_check_eq

    # color / overlay
    mov     rdi, rbx
    mov     esi, 6
    call    bossbar_set_color
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_c6]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_get_color
    mov     edi, eax
    mov     esi, 6
    lea     rdx, [rip + n_bb_c6g]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 7
    call    bossbar_set_color
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_c7]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_get_color
    mov     edi, eax
    mov     esi, 6
    lea     rdx, [rip + n_bb_c7g]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, -1
    call    bossbar_set_color
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_cneg]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    bossbar_set_overlay
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_o1]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_get_overlay
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_o1g]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    call    bossbar_set_overlay
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_o2]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_get_overlay
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_o2g]
    call    rt_check_eq

    # visibility / flags
    mov     rdi, rbx
    xor     esi, esi
    call    bossbar_set_visible
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_v0]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_is_visible
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_v0g]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    bossbar_set_visible
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_v1]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_is_visible
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_v1g]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    call    bossbar_set_visible
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_v2]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_is_visible
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_v2g]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 1
    call    bossbar_set_flag
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_f0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    xor     edx, edx
    call    bossbar_set_flag
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_f1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 1
    call    bossbar_set_flag
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_f2]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_get_flags
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_bb_fg5]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 1
    call    bossbar_set_flag
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_fbad]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 2
    call    bossbar_set_flag
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_fval]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_get_flags
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_bb_fg5b]
    call    rt_check_eq

    # players
    mov     rdi, rbx
    mov     esi, 3
    call    bossbar_add_player
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_a3]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    call    bossbar_has_player
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_h3]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    call    bossbar_add_player
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_bb_a3dup]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 63
    call    bossbar_add_player
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_a63]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 64
    call    bossbar_add_player
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_a64]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, -1
    call    bossbar_add_player
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_aneg]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_player_count
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_bb_cnt2]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    call    bossbar_remove_player
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_r3]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_player_count
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_cnt1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    call    bossbar_has_player
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_h3b]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    call    bossbar_remove_player
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_bb_r3b]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 5
    call    bossbar_remove_player
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_bb_r5]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 63
    call    bossbar_has_player
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_h63]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_clear_players
    mov     rdi, rbx
    call    bossbar_player_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_clr]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 63
    call    bossbar_has_player
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_h63b]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 7
    call    bossbar_add_player
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_a7]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 42
    call    bossbar_add_player
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_a42]
    call    rt_check_eq
    mov     rdi, rbx
    call    bossbar_player_count
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_bb_cnt2b]
    call    rt_check_eq

    # serialize / deserialize
    mov     rdi, rbx
    lea     rsi, [rip + s15i_buf]
    mov     edx, 112
    call    bossbar_serialize
    mov     edi, eax
    mov     esi, 112
    lea     rdx, [rip + n_bb_ser]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15i_buf + 0]
    mov     esi, 0x31535342
    lea     rdx, [rip + n_bb_magic]
    call    rt_check_eq
    xor     edi, edi
    lea     rsi, [rip + s15i_buf]
    mov     edx, 112
    call    bossbar_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_serbad1]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 112
    call    bossbar_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_serbad2]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + s15i_buf]
    mov     edx, 111
    call    bossbar_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_serbad3]
    call    rt_check_eq
    lea     rdi, [rip + s15i_buf]
    mov     esi, 112
    call    bossbar_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bb_de]
    call    rt_check_eq
    mov     rdi, r12
    call    bossbar_get_title
    mov     rdi, rax
    lea     rsi, [rip + i_boss]
    call    rt_strcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_detitle]
    call    rt_check_eq
    mov     rdi, r12
    call    bossbar_title_len
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_bb_detlen]
    call    rt_check_eq
    mov     rdi, r12
    call    bossbar_get_color
    mov     edi, eax
    mov     esi, 6
    lea     rdx, [rip + n_bb_decolor]
    call    rt_check_eq
    mov     rdi, r12
    call    bossbar_get_overlay
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_deover]
    call    rt_check_eq
    mov     rdi, r12
    call    bossbar_get_flags
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_bb_deflag]
    call    rt_check_eq
    mov     rdi, r12
    call    bossbar_get_progress
    movsd   xmm1, qword ptr [rip + i_one]
    call    t15i_dbl_eq
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_deprog]
    call    rt_check_eq
    mov     rdi, r12
    call    bossbar_is_visible
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_dev]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 7
    call    bossbar_has_player
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_de7]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 42
    call    bossbar_has_player
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bb_de42]
    call    rt_check_eq
    mov     rdi, r12
    call    bossbar_player_count
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_bb_decnt]
    call    rt_check_eq
    # deserialize invalid variants
    lea     rdi, [rip + s15i_buf]
    mov     esi, 111
    call    bossbar_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bb_delen]
    call    rt_check_eq
    # helper copy: memcpy buf2 <- buf
    lea     rdi, [rip + s15i_buf2]
    lea     rsi, [rip + s15i_buf]
    mov     edx, 112
    call    rt_memcpy
    # bad magic
    mov     dword ptr [rip + s15i_buf2 + 0], 0x31535343
    lea     rdi, [rip + s15i_buf2]
    mov     esi, 112
    call    bossbar_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bb_demagic]
    call    rt_check_eq
    # bad color
    lea     rdi, [rip + s15i_buf2]
    lea     rsi, [rip + s15i_buf]
    mov     edx, 112
    call    rt_memcpy
    mov     dword ptr [rip + s15i_buf2 + 4], 7
    lea     rdi, [rip + s15i_buf2]
    mov     esi, 112
    call    bossbar_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bb_decol]
    call    rt_check_eq
    # bad overlay
    lea     rdi, [rip + s15i_buf2]
    lea     rsi, [rip + s15i_buf]
    mov     edx, 112
    call    rt_memcpy
    mov     dword ptr [rip + s15i_buf2 + 8], 2
    lea     rdi, [rip + s15i_buf2]
    mov     esi, 112
    call    bossbar_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bb_deov]
    call    rt_check_eq
    # bad title len
    lea     rdi, [rip + s15i_buf2]
    lea     rsi, [rip + s15i_buf]
    mov     edx, 112
    call    rt_memcpy
    mov     dword ptr [rip + s15i_buf2 + 24], 64
    lea     rdi, [rip + s15i_buf2]
    mov     esi, 112
    call    bossbar_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bb_detl]
    call    rt_check_eq
    # bad visible
    lea     rdi, [rip + s15i_buf2]
    lea     rsi, [rip + s15i_buf]
    mov     edx, 112
    call    rt_memcpy
    mov     dword ptr [rip + s15i_buf2 + 28], 2
    lea     rdi, [rip + s15i_buf2]
    mov     esi, 112
    call    bossbar_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bb_devs]
    call    rt_check_eq
    # NaN progress
    lea     rdi, [rip + s15i_buf2]
    lea     rsi, [rip + s15i_buf]
    mov     edx, 112
    call    rt_memcpy
    movabs  rax, 0x7FF8000000000000
    mov     qword ptr [rip + s15i_buf2 + 16], rax
    lea     rdi, [rip + s15i_buf2]
    mov     esi, 112
    call    bossbar_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bb_depn]
    call    rt_check_eq
    # bad flags
    lea     rdi, [rip + s15i_buf2]
    lea     rsi, [rip + s15i_buf]
    mov     edx, 112
    call    rt_memcpy
    mov     dword ptr [rip + s15i_buf2 + 12], 8
    lea     rdi, [rip + s15i_buf2]
    mov     esi, 112
    call    bossbar_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bb_defg]
    call    rt_check_eq
    # valid empty title deserialize
    lea     rdi, [rip + s15i_buf2]
    lea     rsi, [rip + s15i_buf]
    mov     edx, 112
    call    rt_memcpy
    mov     dword ptr [rip + s15i_buf2 + 24], 0
    mov     byte ptr [rip + s15i_buf2 + 32], 0
    lea     rdi, [rip + s15i_buf2]
    mov     esi, 112
    call    bossbar_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bb_de0]
    call    rt_check_eq
    mov     rdi, r12
    call    bossbar_title_len
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_de0l]
    call    rt_check_eq
    mov     rdi, r12
    call    bossbar_get_title
    mov     rdi, rax
    lea     rsi, [rip + i_empty]
    call    rt_strcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bb_de0s]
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
