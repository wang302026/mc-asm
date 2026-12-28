.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 10 - Title / subtitle / action bar display state machine
#
# TitleState (240 bytes, zeroed at create):
#   +0    title[64] bytes (NUL-terminated copy)
#   +64   titleLen dword (0..63)
#   +68   stay dword (ticks)
#   +72   fadeIn dword (ticks)
#   +76   fadeOut dword (ticks)
#   +80   phase dword: 0 idle, 1 fade_in, 2 stay, 3 fade_out, 4 done
#   +84   elapsed dword (ticks inside current phase)
#   +88   subtitle[64] bytes
#   +152  subtitleLen dword
#   +156  pad dword
#   +160? -- NOTE: fixed layout below uses 168 for actionbar to keep 8-aligned
#   +160  actionbar[64] bytes (ends 224)
#   +224  actionbarLen dword
#   +228  actionbarRemaining dword
#   +232  dirtyBits dword:
#           bit0 title text changed / title cleared
#           bit1 title timing state changed
#           bit2 subtitle changed
#           bit3 actionbar text changed
#           bit4 actionbar cleared
#   +236  pad dword
#   total 240
#
# API:
#   title_state_create() -> ptr
#   title_show(rdi=st, rsi=titlePtr, edx=len, ecx=fadeIn, r8d=stay, r9d=fadeOut)
#       -> 1/0
#   title_show_subtitle(rdi=st, rsi=ptr, edx=len) -> 1/0
#   title_actionbar(rdi=st, rsi=ptr, edx=len, ecx=durationTicks) -> 1/0
#   title_tick(rdi=st) -> eax phase
#   title_phase(rdi=st) -> eax
#   title_elapsed(rdi=st) -> eax
#   title_alpha(rdi=st) -> eax 0..255
#   title_get_title(rdi=st) -> rax
#   title_title_len(rdi=st) -> eax
#   title_get_subtitle(rdi=st) -> rax
#   title_subtitle_len(rdi=st) -> eax
#   title_subtitle_visible(rdi=st) -> 0/1
#   title_get_actionbar(rdi=st) -> rax
#   title_actionbar_len(rdi=st) -> eax
#   title_actionbar_remaining(rdi=st) -> eax
#   title_take_dirty(rdi=st) -> eax bits (cleared)
#   title_dirty_peek(rdi=st) -> eax bits
#   title_reset(rdi=st) -> void
# ---------------------------------------------------------------------------

.equ TS_TITLE, 0
.equ TS_TITLELEN, 64
.equ TS_STAY, 68
.equ TS_FADEIN, 72
.equ TS_FADEOUT, 76
.equ TS_PHASE, 80
.equ TS_ELAPSED, 84
.equ TS_SUBTITLE, 88
.equ TS_SUBLEN, 152
.equ TS_ACTION, 160
.equ TS_ACTIONLEN, 224
.equ TS_ACTIONREM, 228
.equ TS_DIRTY, 232
.equ TS_BYTES, 240

.equ TS_PHASE_IDLE, 0
.equ TS_PHASE_FADEIN, 1
.equ TS_PHASE_STAY, 2
.equ TS_PHASE_FADEOUT, 3
.equ TS_PHASE_DONE, 4

.equ TS_DIRTY_TITLE, 1
.equ TS_DIRTY_TIMING, 2
.equ TS_DIRTY_SUB, 4
.equ TS_DIRTY_ACTION, 8
.equ TS_DIRTY_ACTION_CLEAR, 16

.section .text

.global title_state_create
.type title_state_create, @function
title_state_create:
    sub     rsp, 8
    mov     edi, TS_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Ltsc_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, TS_BYTES
    call    rt_memset                # rt_memset returns dst in rax
.Ltsc_ret:
    add     rsp, 8
    ret

# ---------------------------------------------------------------------------
# title_show
# ---------------------------------------------------------------------------
.global title_show
.type title_show, @function
# rdi=st, rsi=titlePtr, edx=len, ecx=fadeIn, r8d=stay, r9d=fadeOut -> 1/0
title_show:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    test    rbx, rbx
    jz      .Lts_fail
    cmp     edx, 63
    ja      .Lts_fail
    test    edx, edx
    js      .Lts_fail
    test    edx, edx
    jz      .Lts_ptr_ok
    test    rsi, rsi
    jz      .Lts_fail
.Lts_ptr_ok:
    cmp     ecx, 72000
    ja      .Lts_fail
    test    ecx, ecx
    js      .Lts_fail
    cmp     r8d, 72000
    ja      .Lts_fail
    test    r8d, r8d
    js      .Lts_fail
    cmp     r9d, 72000
    ja      .Lts_fail
    test    r9d, r9d
    js      .Lts_fail
    mov     rbp, rsi
    mov     r12d, edx
    mov     r13d, ecx
    mov     r14d, r8d
    mov     r15d, r9d
    # clear title buffer then copy
    lea     rdi, [rbx + TS_TITLE]
    xor     esi, esi
    mov     edx, 64
    call    rt_memset
    test    r12d, r12d
    jz      .Lts_copied
    lea     rdi, [rbx + TS_TITLE]
    mov     rsi, rbp
    mov     edx, r12d
    call    rt_memcpy
    lea     rax, [rbx + TS_TITLE]
    mov     byte ptr [rax + r12], 0
.Lts_copied:
    mov     dword ptr [rbx + TS_TITLELEN], r12d
    mov     dword ptr [rbx + TS_FADEIN], r13d
    mov     dword ptr [rbx + TS_STAY], r14d
    mov     dword ptr [rbx + TS_FADEOUT], r15d
    mov     dword ptr [rbx + TS_ELAPSED], 0
    # choose starting phase
    test    r13d, r13d
    jnz     .Lts_phase_fadein
    test    r14d, r14d
    jnz     .Lts_phase_stay
    test    r15d, r15d
    jnz     .Lts_phase_fadeout
    mov     eax, TS_PHASE_DONE
    jmp     .Lts_set_phase
.Lts_phase_fadein:
    mov     eax, TS_PHASE_FADEIN
    jmp     .Lts_set_phase
.Lts_phase_stay:
    mov     eax, TS_PHASE_STAY
    jmp     .Lts_set_phase
.Lts_phase_fadeout:
    mov     eax, TS_PHASE_FADEOUT
.Lts_set_phase:
    mov     dword ptr [rbx + TS_PHASE], eax
    or      dword ptr [rbx + TS_DIRTY], TS_DIRTY_TITLE | TS_DIRTY_TIMING
    mov     eax, 1
    jmp     .Lts_ret
.Lts_fail:
    xor     eax, eax
.Lts_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# title_show_subtitle(rdi=st, rsi=ptr, edx=len) -> 1/0
# ---------------------------------------------------------------------------
.global title_show_subtitle
.type title_show_subtitle, @function
title_show_subtitle:
    push    rbx
    push    rbp
    push    r12
    test    rdi, rdi
    jz      .Ltsub_fail
    cmp     edx, 63
    ja      .Ltsub_fail
    test    edx, edx
    js      .Ltsub_fail
    test    edx, edx
    jz      .Ltsub_ok
    test    rsi, rsi
    jz      .Ltsub_fail
.Ltsub_ok:
    mov     rbx, rdi
    mov     rbp, rsi
    mov     r12d, edx
    lea     rdi, [rbx + TS_SUBTITLE]
    xor     esi, esi
    mov     edx, 64
    call    rt_memset
    test    r12d, r12d
    jz      .Ltsub_store
    lea     rdi, [rbx + TS_SUBTITLE]
    mov     rsi, rbp
    mov     edx, r12d
    call    rt_memcpy
    lea     rax, [rbx + TS_SUBTITLE]
    mov     byte ptr [rax + r12], 0
.Ltsub_store:
    mov     dword ptr [rbx + TS_SUBLEN], r12d
    or      dword ptr [rbx + TS_DIRTY], TS_DIRTY_SUB
    mov     eax, 1
    jmp     .Ltsub_ret
.Ltsub_fail:
    xor     eax, eax
.Ltsub_ret:
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# title_actionbar(rdi=st, rsi=ptr, edx=len, ecx=duration) -> 1/0
# ---------------------------------------------------------------------------
.global title_actionbar
.type title_actionbar, @function
title_actionbar:
    push    rbx
    push    rbp
    push    r12
    push    r13
    test    rdi, rdi
    jz      .Ltab_fail
    cmp     edx, 63
    ja      .Ltab_fail
    test    edx, edx
    js      .Ltab_fail
    test    edx, edx
    jz      .Ltab_ptr_ok
    test    rsi, rsi
    jz      .Ltab_fail
.Ltab_ptr_ok:
    cmp     ecx, 72000
    ja      .Ltab_fail
    cmp     ecx, 1
    jb      .Ltab_fail
    test    ecx, ecx
    js      .Ltab_fail
    mov     rbx, rdi
    mov     rbp, rsi
    mov     r12d, edx
    mov     r13d, ecx
    lea     rdi, [rbx + TS_ACTION]
    xor     esi, esi
    mov     edx, 64
    call    rt_memset
    test    r12d, r12d
    jz      .Ltab_store
    lea     rdi, [rbx + TS_ACTION]
    mov     rsi, rbp
    mov     edx, r12d
    call    rt_memcpy
    lea     rax, [rbx + TS_ACTION]
    mov     byte ptr [rax + r12], 0
.Ltab_store:
    mov     dword ptr [rbx + TS_ACTIONLEN], r12d
    mov     dword ptr [rbx + TS_ACTIONREM], r13d
    or      dword ptr [rbx + TS_DIRTY], TS_DIRTY_ACTION
    mov     eax, 1
    jmp     .Ltab_ret
.Ltab_fail:
    xor     eax, eax
.Ltab_ret:
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# title_tick(rdi=st) -> eax phase
# ---------------------------------------------------------------------------
.global title_tick
.type title_tick, @function
title_tick:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lttk_ret
    # action bar countdown independent of title phase
    mov     ecx, dword ptr [rdi + TS_ACTIONREM]
    test    ecx, ecx
    jz      .Lttk_no_action
    dec     ecx
    mov     dword ptr [rdi + TS_ACTIONREM], ecx
    test    ecx, ecx
    jnz     .Lttk_no_action
    or      dword ptr [rdi + TS_DIRTY], TS_DIRTY_ACTION | TS_DIRTY_ACTION_CLEAR
.Lttk_no_action:
    mov     eax, dword ptr [rdi + TS_PHASE]
    cmp     eax, TS_PHASE_FADEIN
    je      .Lttk_fadein
    cmp     eax, TS_PHASE_STAY
    je      .Lttk_stay
    cmp     eax, TS_PHASE_FADEOUT
    je      .Lttk_fadeout
    ret
.Lttk_fadein:
    inc     dword ptr [rdi + TS_ELAPSED]
    mov     ecx, dword ptr [rdi + TS_ELAPSED]
    cmp     ecx, dword ptr [rdi + TS_FADEIN]
    jb      .Lttk_ret
    mov     eax, TS_PHASE_STAY
    mov     dword ptr [rdi + TS_PHASE], eax
    mov     dword ptr [rdi + TS_ELAPSED], 0
    or      dword ptr [rdi + TS_DIRTY], TS_DIRTY_TIMING
    # if stay is zero (should not normally happen for phase2) keep going
    cmp     dword ptr [rdi + TS_STAY], 0
    jne     .Lttk_ret
    mov     eax, TS_PHASE_FADEOUT
    jmp     .Lttk_skip_stay
.Lttk_stay:
    inc     dword ptr [rdi + TS_ELAPSED]
    mov     ecx, dword ptr [rdi + TS_ELAPSED]
    cmp     ecx, dword ptr [rdi + TS_STAY]
    jb      .Lttk_ret
    mov     eax, TS_PHASE_FADEOUT
.Lttk_skip_stay:
    mov     dword ptr [rdi + TS_PHASE], eax
    mov     dword ptr [rdi + TS_ELAPSED], 0
    or      dword ptr [rdi + TS_DIRTY], TS_DIRTY_TIMING
    cmp     dword ptr [rdi + TS_FADEOUT], 0
    jne     .Lttk_ret
    mov     eax, TS_PHASE_DONE
    mov     dword ptr [rdi + TS_PHASE], eax
    mov     dword ptr [rdi + TS_ELAPSED], 0
    or      dword ptr [rdi + TS_DIRTY], TS_DIRTY_TITLE | TS_DIRTY_TIMING
    ret
.Lttk_fadeout:
    inc     dword ptr [rdi + TS_ELAPSED]
    mov     ecx, dword ptr [rdi + TS_ELAPSED]
    cmp     ecx, dword ptr [rdi + TS_FADEOUT]
    jb      .Lttk_ret
    mov     eax, TS_PHASE_DONE
    mov     dword ptr [rdi + TS_PHASE], eax
    mov     dword ptr [rdi + TS_ELAPSED], 0
    or      dword ptr [rdi + TS_DIRTY], TS_DIRTY_TITLE | TS_DIRTY_TIMING
.Lttk_ret:
    ret

.global title_phase
.type title_phase, @function
title_phase:
    mov     eax, -1
    test    rdi, rdi
    jz      .Ltp_ret
    mov     eax, dword ptr [rdi + TS_PHASE]
.Ltp_ret:
    ret

.global title_elapsed
.type title_elapsed, @function
title_elapsed:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lte_ret
    mov     eax, dword ptr [rdi + TS_ELAPSED]
.Lte_ret:
    ret

# title_alpha(rdi=st) -> eax 0..255
.global title_alpha
.type title_alpha, @function
title_alpha:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lta_ret
    mov     ecx, dword ptr [rdi + TS_PHASE]
    cmp     ecx, TS_PHASE_FADEIN
    je      .Lta_fadein
    cmp     ecx, TS_PHASE_STAY
    je      .Lta_full
    cmp     ecx, TS_PHASE_FADEOUT
    je      .Lta_fadeout
    xor     eax, eax
    ret
.Lta_full:
    mov     eax, 255
    ret
.Lta_fadein:
    mov     eax, dword ptr [rdi + TS_ELAPSED]
    imul    eax, eax, 255
    xor     edx, edx
    mov     ecx, dword ptr [rdi + TS_FADEIN]
    test    ecx, ecx
    jz      .Lta_ret
    div     ecx
    cmp     eax, 255
    jbe     .Lta_ret
    mov     eax, 255
    ret
.Lta_fadeout:
    mov     eax, dword ptr [rdi + TS_ELAPSED]
    imul    eax, eax, 255
    xor     edx, edx
    mov     ecx, dword ptr [rdi + TS_FADEOUT]
    test    ecx, ecx
    jz      .Lta_fadeout_zero
    div     ecx
    cmp     eax, 255
    jbe     .Lta_fadeout_sub
    mov     eax, 255
.Lta_fadeout_sub:
    mov     ecx, 255
    sub     ecx, eax
    mov     eax, ecx
    ret
.Lta_fadeout_zero:
    xor     eax, eax
.Lta_ret:
    ret

.global title_get_title
.type title_get_title, @function
title_get_title:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltgt_ret
    lea     rax, [rdi + TS_TITLE]
.Ltgt_ret:
    ret

.global title_title_len
.type title_title_len, @function
title_title_len:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lttl_ret
    mov     eax, dword ptr [rdi + TS_TITLELEN]
.Lttl_ret:
    ret

.global title_get_subtitle
.type title_get_subtitle, @function
title_get_subtitle:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltgs_ret
    lea     rax, [rdi + TS_SUBTITLE]
.Ltgs_ret:
    ret

.global title_subtitle_len
.type title_subtitle_len, @function
title_subtitle_len:
    mov     eax, -1
    test    rdi, rdi
    jz      .Ltsl_ret
    mov     eax, dword ptr [rdi + TS_SUBLEN]
.Ltsl_ret:
    ret

.global title_subtitle_visible
.type title_subtitle_visible, @function
title_subtitle_visible:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltsv_ret
    cmp     dword ptr [rdi + TS_SUBLEN], 0
    je      .Ltsv_ret
    mov     ecx, dword ptr [rdi + TS_PHASE]
    cmp     ecx, TS_PHASE_FADEIN
    je      .Ltsv_yes
    cmp     ecx, TS_PHASE_STAY
    je      .Ltsv_yes
    cmp     ecx, TS_PHASE_FADEOUT
    je      .Ltsv_yes
    xor     eax, eax
    ret
.Ltsv_yes:
    mov     eax, 1
.Ltsv_ret:
    ret

.global title_get_actionbar
.type title_get_actionbar, @function
title_get_actionbar:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltga_ret
    lea     rax, [rdi + TS_ACTION]
.Ltga_ret:
    ret

.global title_actionbar_len
.type title_actionbar_len, @function
title_actionbar_len:
    mov     eax, -1
    test    rdi, rdi
    jz      .Ltal_ret
    mov     eax, dword ptr [rdi + TS_ACTIONLEN]
.Ltal_ret:
    ret

.global title_actionbar_remaining
.type title_actionbar_remaining, @function
title_actionbar_remaining:
    mov     eax, -1
    test    rdi, rdi
    jz      .Ltar_ret
    mov     eax, dword ptr [rdi + TS_ACTIONREM]
.Ltar_ret:
    ret

.global title_take_dirty
.type title_take_dirty, @function
title_take_dirty:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lttd_ret
    mov     eax, dword ptr [rdi + TS_DIRTY]
    mov     dword ptr [rdi + TS_DIRTY], 0
.Lttd_ret:
    ret

.global title_dirty_peek
.type title_dirty_peek, @function
title_dirty_peek:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltdp_ret
    mov     eax, dword ptr [rdi + TS_DIRTY]
.Ltdp_ret:
    ret

.global title_reset
.type title_reset, @function
title_reset:
    test    rdi, rdi
    jz      .Ltrs_ret
    push    rdi
    xor     esi, esi
    mov     edx, TS_BYTES
    call    rt_memset
    pop     rdi
.Ltrs_ret:
    ret

.section .note.GNU-stack,"",@progbits
