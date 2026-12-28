.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 10 selftests: title / subtitle / action bar
# ---------------------------------------------------------------------------

.section .rodata
j_main:  .asciz "Main Title"
j_sub:   .asciz "Sub"
j_hello: .asciz "Hello"
j_empty: .asciz ""
j_a:     .asciz "A"
j_s:     .asciz "S"

n_j_create:  .asciz "title.create.nonnull"
n_j_phase0:  .asciz "title.create.phase_idle"
n_j_elap0:   .asciz "title.create.elapsed0"
n_j_alpha0:  .asciz "title.create.alpha0"
n_j_tlen0:   .asciz "title.create.title_len0"
n_j_slen0:   .asciz "title.create.subtitle_len0"
n_j_svis0:   .asciz "title.create.subtitle_hidden"
n_j_alen0:   .asciz "title.create.actionbar_len0"
n_j_arem0:   .asciz "title.create.actionbar_remaining0"
n_j_dirty0:  .asciz "title.create.dirty0"
n_j_t0str:   .asciz "title.create.title_empty_string"
n_j_s0str:   .asciz "title.create.subtitle_empty_string"
n_j_a0str:   .asciz "title.create.actionbar_empty_string"

n_j_show:    .asciz "title.show.ok"
n_j_phase1:  .asciz "title.show.phase_fadein"
n_j_tstr:    .asciz "title.show.title_string"
n_j_tlen:    .asciz "title.show.title_len"
n_j_dirty3:  .asciz "title.show.dirty_title_timing"
n_j_take3:   .asciz "title.show.take_dirty3"
n_j_peek0:   .asciz "title.show.dirty_cleared_after_take"

n_j_sub:     .asciz "title.subtitle.ok"
n_j_substr:  .asciz "title.subtitle.string"
n_j_sublen:  .asciz "title.subtitle.len"
n_j_subvis:  .asciz "title.subtitle.visible_during_fadein"
n_j_subd4:   .asciz "title.subtitle.dirty4"

n_j_t1p:     .asciz "title.tick1.phase_fadein"
n_j_t1e:     .asciz "title.tick1.elapsed1"
n_j_t1a:     .asciz "title.tick1.alpha63"
n_j_t1v:     .asciz "title.tick1.subtitle_visible"
n_j_t2a:     .asciz "title.tick2.alpha127"
n_j_t3a:     .asciz "title.tick3.alpha191"
n_j_t3e:     .asciz "title.tick3.elapsed3"
n_j_t4p:     .asciz "title.tick4.phase_stay"
n_j_t4e:     .asciz "title.tick4.elapsed0"
n_j_t4a:     .asciz "title.tick4.alpha255"
n_j_t4d:     .asciz "title.tick4.dirty_timing"
n_j_t5e:     .asciz "title.tick5.elapsed1"
n_j_t5a:     .asciz "title.tick5.alpha255"
n_j_t6p:     .asciz "title.tick6.phase_fadeout"
n_j_t6e:     .asciz "title.tick6.elapsed0"
n_j_t6a:     .asciz "title.tick6.alpha255"
n_j_t6d:     .asciz "title.tick6.dirty_timing"
n_j_t7e:     .asciz "title.tick7.elapsed1"
n_j_t7a:     .asciz "title.tick7.alpha192"
n_j_t8a:     .asciz "title.tick8.alpha128"
n_j_t9a:     .asciz "title.tick9.alpha64"
n_j_t10p:    .asciz "title.tick10.phase_done"
n_j_t10e:    .asciz "title.tick10.elapsed0"
n_j_t10a:    .asciz "title.tick10.alpha0"
n_j_t10v:    .asciz "title.tick10.subtitle_hidden"
n_j_t10d:    .asciz "title.tick10.dirty_title_timing"
n_j_t11p:    .asciz "title.tick11.stays_done"
n_j_t11d:    .asciz "title.tick11.no_dirty"

n_j_ab:      .asciz "title.actionbar.ok"
n_j_abstr:   .asciz "title.actionbar.string"
n_j_ablen:   .asciz "title.actionbar.len"
n_j_abrem:   .asciz "title.actionbar.remaining3"
n_j_abd:     .asciz "title.actionbar.dirty8"
n_j_abt1r:   .asciz "title.actionbar.tick1_rem2"
n_j_abt1d:   .asciz "title.actionbar.tick1_no_dirty"
n_j_abt2r:   .asciz "title.actionbar.tick2_rem1"
n_j_abt3r:   .asciz "title.actionbar.tick3_rem0"
n_j_abt3d:   .asciz "title.actionbar.tick3_dirty_clear24"
n_j_abtickp: .asciz "title.actionbar.tick_phase4"
n_j_abt4r:   .asciz "title.actionbar.tick4_rem0"
n_j_abt4d:   .asciz "title.actionbar.tick4_no_dirty"

n_j_ab0:     .asciz "title.actionbar.empty_ok"
n_j_ab0len:  .asciz "title.actionbar.empty_len0"
n_j_ab0rem:  .asciz "title.actionbar.empty_rem1"
n_j_ab0str:  .asciz "title.actionbar.empty_string"

n_j_bad_st:  .asciz "title.show.null_state_reject"
n_j_bad_l:   .asciz "title.show.long_title_reject"
n_j_bad_p:   .asciz "title.show.null_ptr_reject"
n_j_bad_fi:  .asciz "title.show.fadein_limit_reject"
n_j_bad_st2: .asciz "title.show.stay_neg_reject"
n_j_bad_fo:  .asciz "title.show.fadeout_limit_reject"
n_j_bad_72000:.asciz "title.show.limit_72000_ok"
n_j_bad_phase:.asciz "title.show.limit_72000_phase1"
n_j_bad_sub: .asciz "title.subtitle.too_long_reject"
n_j_bad_subp:.asciz "title.subtitle.null_ptr_reject"
n_j_bad_ab:  .asciz "title.actionbar.too_long_reject"
n_j_bad_abz: .asciz "title.actionbar.zero_duration_reject"
n_j_bad_abp: .asciz "title.actionbar.null_ptr_reject"

n_j_s2p:     .asciz "title.nofadein.phase_stay"
n_j_s2a:     .asciz "title.nofadein.alpha255"
n_j_s2t1:    .asciz "title.nofadein.tick1_elapsed1"
n_j_s2t2:    .asciz "title.nofadein.tick2_elapsed2"
n_j_s2t3p:   .asciz "title.nofadein.tick3_phase_done"
n_j_s2t3a:   .asciz "title.nofadein.tick3_alpha0"
n_j_s2t3d:   .asciz "title.nofadein.tick3_dirty_title_timing"

n_j_zallp:   .asciz "title.zero_durations.phase_done"
n_j_zalla:   .asciz "title.zero_durations.alpha0"

n_j_fo2p:    .asciz "title.fadeout_only.phase_fadeout"
n_j_fo2a:    .asciz "title.fadeout_only.alpha255"
n_j_fo2t1a:  .asciz "title.fadeout_only.tick1_alpha128"
n_j_fo2t2p:  .asciz "title.fadeout_only.tick2_phase_done"

n_j_emptys:  .asciz "title.empty_title.show_ok"
n_j_emptyl:  .asciz "title.empty_title.len0"
n_j_emptystr:.asciz "title.empty_title.string_empty"
n_j_emptyv:  .asciz "title.empty_title.subtitle_visible"

n_j_resetp:  .asciz "title.reset.phase0"
n_j_resete:  .asciz "title.reset.elapsed0"
n_j_resett:  .asciz "title.reset.title_len0"
n_j_resets:  .asciz "title.reset.subtitle_len0"
n_j_reseta:  .asciz "title.reset.actionbar_len0"
n_j_resetr:  .asciz "title.reset.actionbar_remaining0"
n_j_resetd:  .asciz "title.reset.dirty0"
n_j_resetal: .asciz "title.reset.alpha0"

n_j_np:      .asciz "title.null.phase_neg1"
n_j_ne:      .asciz "title.null.elapsed_neg1"
n_j_ntl:     .asciz "title.null.title_len_neg1"
n_j_nar:     .asciz "title.null.actionbar_remaining_neg1"
n_j_ntd:     .asciz "title.null.take_dirty0"
n_j_nal:     .asciz "title.null.alpha0"

.section .text

# helper: title_tick + compare return phase
.type t15j_tick_phase, @function
# rdi=state, esi=expected phase, rdx=name
t15j_tick_phase:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13, rdx
    call    title_tick
    mov     edi, eax
    mov     esi, r12d
    mov     rdx, r13
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

.type t15j_check_dirty_mask, @function
# rdi=state, esi=mask, edx=name: checks (take_dirty & mask) == mask
t15j_check_dirty_mask:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13, rdx
    call    title_take_dirty
    and     eax, r12d
    mov     edi, eax
    mov     esi, r12d
    mov     rdx, r13
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

.global selftest15j_main
.type selftest15j_main, @function
selftest15j_main:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16

    call    title_state_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_j_create]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_phase
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_phase0]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_elapsed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_elap0]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_alpha
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_alpha0]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_title_len
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_tlen0]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_subtitle_len
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_slen0]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_subtitle_visible
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_svis0]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_actionbar_len
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_alen0]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_actionbar_remaining
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_arem0]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_dirty_peek
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_dirty0]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_get_title
    mov     rdi, rax
    lea     rsi, [rip + j_empty]
    call    rt_strcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_t0str]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_get_subtitle
    mov     rdi, rax
    lea     rsi, [rip + j_empty]
    call    rt_strcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_s0str]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_get_actionbar
    mov     rdi, rax
    lea     rsi, [rip + j_empty]
    call    rt_strcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_a0str]
    call    rt_check_eq

    # show main title
    mov     rdi, rbx
    lea     rsi, [rip + j_main]
    mov     edx, 10
    mov     ecx, 4
    mov     r8d, 2
    mov     r9d, 4
    call    title_show
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_j_show]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_phase
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_j_phase1]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_get_title
    mov     rdi, rax
    lea     rsi, [rip + j_main]
    call    rt_strcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_tstr]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_title_len
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + n_j_tlen]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_dirty_peek
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_j_dirty3]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_take_dirty
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_j_take3]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_dirty_peek
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_peek0]
    call    rt_check_eq

    # subtitle
    mov     rdi, rbx
    lea     rsi, [rip + j_sub]
    mov     edx, 3
    call    title_show_subtitle
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_j_sub]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_get_subtitle
    mov     rdi, rax
    lea     rsi, [rip + j_sub]
    call    rt_strcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_substr]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_subtitle_len
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_j_sublen]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_subtitle_visible
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_j_subvis]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_take_dirty
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_j_subd4]
    call    rt_check_eq

    # tick 1
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_j_t1p]
    call    t15j_tick_phase
    mov     rdi, rbx
    call    title_elapsed
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_j_t1e]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_alpha
    mov     edi, eax
    mov     esi, 63
    lea     rdx, [rip + n_j_t1a]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_subtitle_visible
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_j_t1v]
    call    rt_check_eq
    # tick 2
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_j_t1p]
    call    t15j_tick_phase
    mov     rdi, rbx
    call    title_alpha
    mov     edi, eax
    mov     esi, 127
    lea     rdx, [rip + n_j_t2a]
    call    rt_check_eq
    # tick 3
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_j_t1p]
    call    t15j_tick_phase
    mov     rdi, rbx
    call    title_alpha
    mov     edi, eax
    mov     esi, 191
    lea     rdx, [rip + n_j_t3a]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_elapsed
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_j_t3e]
    call    rt_check_eq
    # tick 4 -> stay
    mov     rdi, rbx
    mov     esi, 2
    lea     rdx, [rip + n_j_t4p]
    call    t15j_tick_phase
    mov     rdi, rbx
    call    title_elapsed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_t4e]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_alpha
    mov     edi, eax
    mov     esi, 255
    lea     rdx, [rip + n_j_t4a]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    lea     rdx, [rip + n_j_t4d]
    call    t15j_check_dirty_mask
    # tick 5 stay elapsed1
    mov     rdi, rbx
    mov     esi, 2
    lea     rdx, [rip + n_j_t4p]
    call    t15j_tick_phase
    mov     rdi, rbx
    call    title_elapsed
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_j_t5e]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_alpha
    mov     edi, eax
    mov     esi, 255
    lea     rdx, [rip + n_j_t5a]
    call    rt_check_eq
    # tick 6 -> fade out
    mov     rdi, rbx
    mov     esi, 3
    lea     rdx, [rip + n_j_t6p]
    call    t15j_tick_phase
    mov     rdi, rbx
    call    title_elapsed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_t6e]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_alpha
    mov     edi, eax
    mov     esi, 255
    lea     rdx, [rip + n_j_t6a]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    lea     rdx, [rip + n_j_t6d]
    call    t15j_check_dirty_mask
    # tick 7
    mov     rdi, rbx
    mov     esi, 3
    lea     rdx, [rip + n_j_t6p]
    call    t15j_tick_phase
    mov     rdi, rbx
    call    title_elapsed
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_j_t7e]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_alpha
    mov     edi, eax
    mov     esi, 192
    lea     rdx, [rip + n_j_t7a]
    call    rt_check_eq
    # tick 8
    mov     rdi, rbx
    mov     esi, 3
    lea     rdx, [rip + n_j_t6p]
    call    t15j_tick_phase
    mov     rdi, rbx
    call    title_alpha
    mov     edi, eax
    mov     esi, 128
    lea     rdx, [rip + n_j_t8a]
    call    rt_check_eq
    # tick 9
    mov     rdi, rbx
    mov     esi, 3
    lea     rdx, [rip + n_j_t6p]
    call    t15j_tick_phase
    mov     rdi, rbx
    call    title_alpha
    mov     edi, eax
    mov     esi, 64
    lea     rdx, [rip + n_j_t9a]
    call    rt_check_eq
    # tick 10 -> done
    mov     rdi, rbx
    mov     esi, 4
    lea     rdx, [rip + n_j_t10p]
    call    t15j_tick_phase
    mov     rdi, rbx
    call    title_elapsed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_t10e]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_alpha
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_t10a]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_subtitle_visible
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_t10v]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    lea     rdx, [rip + n_j_t10d]
    call    t15j_check_dirty_mask
    # tick 11 stays done, no dirty
    mov     rdi, rbx
    mov     esi, 4
    lea     rdx, [rip + n_j_t11p]
    call    t15j_tick_phase
    mov     rdi, rbx
    call    title_dirty_peek
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_t11d]
    call    rt_check_eq

    # action bar
    mov     rdi, rbx
    lea     rsi, [rip + j_hello]
    mov     edx, 5
    mov     ecx, 3
    call    title_actionbar
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_j_ab]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_get_actionbar
    mov     rdi, rax
    lea     rsi, [rip + j_hello]
    call    rt_strcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_abstr]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_actionbar_len
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_j_ablen]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_actionbar_remaining
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_j_abrem]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_take_dirty
    mov     edi, eax
    mov     esi, 8
    lea     rdx, [rip + n_j_abd]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 4
    lea     rdx, [rip + n_j_abtickp]
    call    t15j_tick_phase
    mov     rdi, rbx
    call    title_actionbar_remaining
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_j_abt1r]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_dirty_peek
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_abt1d]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 4
    lea     rdx, [rip + n_j_abtickp]
    call    t15j_tick_phase
    mov     rdi, rbx
    call    title_actionbar_remaining
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_j_abt2r]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 4
    lea     rdx, [rip + n_j_abtickp]
    call    t15j_tick_phase
    mov     rdi, rbx
    call    title_actionbar_remaining
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_abt3r]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_take_dirty
    mov     edi, eax
    mov     esi, 24
    lea     rdx, [rip + n_j_abt3d]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 4
    lea     rdx, [rip + n_j_abtickp]
    call    t15j_tick_phase
    mov     rdi, rbx
    call    title_actionbar_remaining
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_abt4r]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_take_dirty
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_abt4d]
    call    rt_check_eq

    # empty actionbar
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 1
    call    title_actionbar
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_j_ab0]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_actionbar_len
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_ab0len]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_actionbar_remaining
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_j_ab0rem]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_get_actionbar
    mov     rdi, rax
    lea     rsi, [rip + j_empty]
    call    rt_strcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_ab0str]
    call    rt_check_eq
    # consume actionbar tick
    mov     rdi, rbx
    mov     esi, 4
    lea     rdx, [rip + n_j_abtickp]
    call    t15j_tick_phase
    mov     rdi, rbx
    call    title_take_dirty

    # validation rejections (do not change existing state fields)
    xor     edi, edi
    lea     rsi, [rip + j_a]
    mov     edx, 1
    mov     ecx, 1
    mov     r8d, 1
    mov     r9d, 1
    call    title_show
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_bad_st]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + j_a]
    mov     edx, 64
    mov     ecx, 1
    mov     r8d, 1
    mov     r9d, 1
    call    title_show
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_bad_l]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 3
    mov     ecx, 1
    mov     r8d, 1
    mov     r9d, 1
    call    title_show
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_bad_p]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + j_a]
    mov     edx, 1
    mov     ecx, 72001
    mov     r8d, 1
    mov     r9d, 1
    call    title_show
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_bad_fi]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + j_a]
    mov     edx, 1
    mov     ecx, 1
    mov     r8d, -1
    mov     r9d, 1
    call    title_show
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_bad_st2]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + j_a]
    mov     edx, 1
    mov     ecx, 1
    mov     r8d, 1
    mov     r9d, 72001
    call    title_show
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_bad_fo]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + j_a]
    mov     edx, 1
    mov     ecx, 72000
    mov     r8d, 72000
    mov     r9d, 72000
    call    title_show
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_j_bad_72000]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_phase
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_j_bad_phase]
    call    rt_check_eq
    # subtitle/actionbar validation
    mov     rdi, rbx
    lea     rsi, [rip + j_a]
    mov     edx, 64
    call    title_show_subtitle
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_bad_sub]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 2
    call    title_show_subtitle
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_bad_subp]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + j_a]
    mov     edx, 64
    mov     ecx, 5
    call    title_actionbar
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_bad_ab]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + j_a]
    mov     edx, 1
    xor     ecx, ecx
    call    title_actionbar
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_bad_abz]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 1
    mov     ecx, 5
    call    title_actionbar
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_bad_abp]
    call    rt_check_eq

    # no fade-in: stay 3, fadeOut 0 -> phase stays and ends immediately at stay end
    mov     rdi, rbx
    lea     rsi, [rip + j_s]
    mov     edx, 1
    xor     ecx, ecx
    mov     r8d, 3
    xor     r9d, r9d
    call    title_show
    mov     rdi, rbx
    call    title_phase
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_j_s2p]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_alpha
    mov     edi, eax
    mov     esi, 255
    lea     rdx, [rip + n_j_s2a]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_take_dirty
    mov     rdi, rbx
    mov     esi, 2
    lea     rdx, [rip + n_j_s2p]
    call    t15j_tick_phase
    mov     rdi, rbx
    call    title_elapsed
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_j_s2t1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    lea     rdx, [rip + n_j_s2p]
    call    t15j_tick_phase
    mov     rdi, rbx
    call    title_elapsed
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_j_s2t2]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 4
    lea     rdx, [rip + n_j_s2t3p]
    call    t15j_tick_phase
    mov     rdi, rbx
    call    title_alpha
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_s2t3a]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    lea     rdx, [rip + n_j_s2t3d]
    call    t15j_check_dirty_mask

    # all zero durations -> done immediately
    mov     rdi, rbx
    lea     rsi, [rip + j_a]
    mov     edx, 1
    xor     ecx, ecx
    xor     r8d, r8d
    xor     r9d, r9d
    call    title_show
    mov     rdi, rbx
    call    title_phase
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_j_zallp]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_alpha
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_zalla]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_take_dirty

    # fade-out only: fadeIn0 stay0 fadeOut2
    mov     rdi, rbx
    lea     rsi, [rip + j_a]
    mov     edx, 1
    xor     ecx, ecx
    xor     r8d, r8d
    mov     r9d, 2
    call    title_show
    mov     rdi, rbx
    call    title_phase
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_j_fo2p]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_alpha
    mov     edi, eax
    mov     esi, 255
    lea     rdx, [rip + n_j_fo2a]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    lea     rdx, [rip + n_j_fo2p]
    call    t15j_tick_phase
    mov     rdi, rbx
    call    title_alpha
    mov     edi, eax
    mov     esi, 128
    lea     rdx, [rip + n_j_fo2t1a]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 4
    lea     rdx, [rip + n_j_fo2t2p]
    call    t15j_tick_phase
    mov     rdi, rbx
    call    title_take_dirty

    # empty title accepted, subtitle still visible while title phase active
    mov     rdi, rbx
    lea     rsi, [rip + j_sub]
    mov     edx, 3
    call    title_show_subtitle
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 1
    mov     r8d, 1
    mov     r9d, 1
    call    title_show
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_j_emptys]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_title_len
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_emptyl]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_get_title
    mov     rdi, rax
    lea     rsi, [rip + j_empty]
    call    rt_strcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_emptystr]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_subtitle_visible
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_j_emptyv]
    call    rt_check_eq

    # reset
    mov     rdi, rbx
    call    title_reset
    mov     rdi, rbx
    call    title_phase
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_resetp]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_elapsed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_resete]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_title_len
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_resett]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_subtitle_len
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_resets]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_actionbar_len
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_reseta]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_actionbar_remaining
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_resetr]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_dirty_peek
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_resetd]
    call    rt_check_eq
    mov     rdi, rbx
    call    title_alpha
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_resetal]
    call    rt_check_eq

    # null state getters
    xor     edi, edi
    call    title_phase
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_j_np]
    call    rt_check_eq
    xor     edi, edi
    call    title_elapsed
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_j_ne]
    call    rt_check_eq
    xor     edi, edi
    call    title_title_len
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_j_ntl]
    call    rt_check_eq
    xor     edi, edi
    call    title_actionbar_remaining
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_j_nar]
    call    rt_check_eq
    xor     edi, edi
    call    title_take_dirty
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_ntd]
    call    rt_check_eq
    xor     edi, edi
    call    title_alpha
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_j_nal]
    call    rt_check_eq

    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
