.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 20 - Block breaking progress (survival mining)
#
# Vanilla-like rule: breaking time (seconds) = hardness * 30 / toolSpeed.
# progress accumulates deltaSeconds / breakTime and completes at 1.0.
# Hardness < 0 means unbreakable; hardness == 0 breaks on the first
# positive tick (torches, plants, ...).
#
# BlockBreakState (48 bytes):
#   +0  double progress      (0..1)
#   +8  double hardness
#   +16 double speed         (default 1.0)
#   +24 dword blockState
#   +28 dword active
#   +32 dword ticks
#   +36 dword totalTicks
#   +40 qword reserved
#
# API:
#   block_break_init(rdi=state) -> eax 1/0
#   block_break_begin(rdi=state, rsi=blockTable, edx=blockState) -> eax 1/0/-1
#       -1 bad args, 0 missing/unbreakable block, 1 started
#   block_break_set_speed(rdi=state, xmm0=speed) -> eax 1/0
#   block_break_tick(rdi=state, xmm0=deltaSeconds) -> eax 1 done / 0 busy / -1 bad
#   block_break_cancel(rdi=state) -> eax 1/0
#   block_break_progress(rdi=state) -> xmm0 double
#   block_break_stage(rdi=state) -> eax 0..9 destruction stage
#   block_break_is_active(rdi=state) -> eax 0/1
#   block_break_is_complete(rdi=state) -> eax 0/1
#   block_break_expected_seconds(rdi=state) -> xmm0 double
#   block_break_remaining_seconds(rdi=state) -> xmm0 double
# ---------------------------------------------------------------------------

.equ BBS_PROGRESS, 0
.equ BBS_HARDNESS, 8
.equ BBS_SPEED, 16
.equ BBS_STATE, 24
.equ BBS_ACTIVE, 28
.equ BBS_TICKS, 32
.equ BBS_TOTAL, 36
.equ BBS_RESERVED, 40
.equ BBS_SIZE, 48

.equ BB_PROPS_HARDNESS, 8

.section .rodata
.align 8
bbs_thirty:     .double 30.0
bbs_ten:        .double 10.0
bbs_one:        .double 1.0
bbs_zero:       .double 0.0

.section .text

# ---------------------------------------------------------------------------
.global block_break_init
.type block_break_init, @function
block_break_init:
    test    rdi, rdi
    jz      .Lbbsi_bad
    xor     eax, eax
    mov     ecx, BBS_SIZE / 8
.Lbbsi_loop:
    mov     qword ptr [rdi + rax*8], 0
    inc     eax
    cmp     eax, ecx
    jb      .Lbbsi_loop
    mov     rax, 0x3FF0000000000000     # 1.0
    mov     qword ptr [rdi + BBS_SPEED], rax
    mov     dword ptr [rdi + BBS_STATE], -1
    mov     eax, 1
    ret
.Lbbsi_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
.global block_break_begin
.type block_break_begin, @function
block_break_begin:
    test    rdi, rdi
    jz      .Lbbsb_bad
    test    rsi, rsi
    jz      .Lbbsb_bad
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi                    # state
    mov     r12, rsi                    # table
    mov     r13d, edx                   # block state id
    mov     rdi, r12
    mov     esi, r13d
    call    bb_get
    test    rax, rax
    jz      .Lbbsb_missing
    movss   xmm0, dword ptr [rax + BB_PROPS_HARDNESS]
    cvtss2sd xmm0, xmm0
    xorpd   xmm1, xmm1
    comisd  xmm1, xmm0                  # 0 > hardness -> unbreakable
    ja      .Lbbsb_missing
    movsd   qword ptr [rbx + BBS_HARDNESS], xmm0
    xorpd   xmm0, xmm0
    movsd   qword ptr [rbx + BBS_PROGRESS], xmm0
    mov     rax, 0x3FF0000000000000      # speed 1.0
    mov     qword ptr [rbx + BBS_SPEED], rax
    mov     dword ptr [rbx + BBS_STATE], r13d
    mov     dword ptr [rbx + BBS_ACTIVE], 1
    mov     dword ptr [rbx + BBS_TICKS], 0
    mov     dword ptr [rbx + BBS_TOTAL], 0
    mov     eax, 1
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lbbsb_missing:
    xor     eax, eax
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lbbsb_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
.global block_break_set_speed
.type block_break_set_speed, @function
block_break_set_speed:
    test    rdi, rdi
    jz      .Lbbss_bad
    xorpd   xmm1, xmm1
    ucomisd xmm0, xmm1
    jbe     .Lbbss_bad
    movsd   qword ptr [rdi + BBS_SPEED], xmm0
    mov     eax, 1
    ret
.Lbbss_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
.global block_break_tick
.type block_break_tick, @function
block_break_tick:
    test    rdi, rdi
    jz      .Lbbst_bad
    xorpd   xmm2, xmm2
    ucomisd xmm0, xmm2
    jb      .Lbbst_bad
    cmp     dword ptr [rdi + BBS_ACTIVE], 0
    je      .Lbbst_idle
    inc     dword ptr [rdi + BBS_TICKS]
    movsd   xmm1, qword ptr [rdi + BBS_HARDNESS]
    ucomisd xmm1, xmm2
    ja      .Lbbst_normal
    # hardness <= 0: instant once dt > 0
    ucomisd xmm0, xmm2
    jbe     .Lbbst_busy
    mov     rax, 0x3FF0000000000000
    mov     qword ptr [rdi + BBS_PROGRESS], rax
    jmp     .Lbbst_finish
.Lbbst_normal:
    # breakTime = hardness * 30 / speed
    mulsd   xmm1, qword ptr [rip + bbs_thirty]
    divsd   xmm1, qword ptr [rdi + BBS_SPEED]
    divsd   xmm0, xmm1                  # delta / breakTime
    addsd   xmm0, qword ptr [rdi + BBS_PROGRESS]
    movsd   qword ptr [rdi + BBS_PROGRESS], xmm0
    ucomisd xmm0, qword ptr [rip + bbs_one]
    jb      .Lbbst_busy
    mov     rax, 0x3FF0000000000000
    mov     qword ptr [rdi + BBS_PROGRESS], rax
.Lbbst_finish:
    mov     dword ptr [rdi + BBS_ACTIVE], 0
    mov     eax, dword ptr [rdi + BBS_TICKS]
    mov     dword ptr [rdi + BBS_TOTAL], eax
    mov     eax, 1
    ret
.Lbbst_busy:
    xor     eax, eax
    ret
.Lbbst_idle:
    xor     eax, eax
    ret
.Lbbst_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
.global block_break_cancel
.type block_break_cancel, @function
block_break_cancel:
    test    rdi, rdi
    jz      .Lbbsc_bad
    xorpd   xmm0, xmm0
    movsd   qword ptr [rdi + BBS_PROGRESS], xmm0
    movsd   qword ptr [rdi + BBS_HARDNESS], xmm0
    mov     dword ptr [rdi + BBS_STATE], -1
    mov     dword ptr [rdi + BBS_ACTIVE], 0
    mov     dword ptr [rdi + BBS_TICKS], 0
    mov     dword ptr [rdi + BBS_TOTAL], 0
    mov     eax, 1
    ret
.Lbbsc_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
.global block_break_progress
.type block_break_progress, @function
block_break_progress:
    xorpd   xmm0, xmm0
    test    rdi, rdi
    jz      .Lbbsp_ret
    movsd   xmm0, qword ptr [rdi + BBS_PROGRESS]
.Lbbsp_ret:
    ret

# ---------------------------------------------------------------------------
.global block_break_stage
.type block_break_stage, @function
block_break_stage:
    test    rdi, rdi
    jz      .Lbbstg_zero
    movsd   xmm0, qword ptr [rdi + BBS_PROGRESS]
    xorpd   xmm1, xmm1
    ucomisd xmm0, xmm1
    jbe     .Lbbstg_zero
    mulsd   xmm0, qword ptr [rip + bbs_ten]
    cvttsd2si eax, xmm0
    test    eax, eax
    jns     .Lbbstg_hi
    xor     eax, eax
.Lbbstg_hi:
    cmp     eax, 9
    jle     .Lbbstg_ret
    mov     eax, 9
.Lbbstg_ret:
    ret
.Lbbstg_zero:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
.global block_break_is_active
.type block_break_is_active, @function
block_break_is_active:
    test    rdi, rdi
    jz      .Lbbsa_zero
    cmp     dword ptr [rdi + BBS_ACTIVE], 0
    setne   al
    movzx   eax, al
    ret
.Lbbsa_zero:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
.global block_break_is_complete
.type block_break_is_complete, @function
block_break_is_complete:
    test    rdi, rdi
    jz      .Lbbscp_zero
    movsd   xmm0, qword ptr [rdi + BBS_PROGRESS]
    ucomisd xmm0, qword ptr [rip + bbs_one]
    setae   al
    movzx   eax, al
    ret
.Lbbscp_zero:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
.global block_break_expected_seconds
.type block_break_expected_seconds, @function
block_break_expected_seconds:
    xorpd   xmm0, xmm0
    test    rdi, rdi
    jz      .Lbbse_ret
    movsd   xmm1, qword ptr [rdi + BBS_HARDNESS]
    xorpd   xmm2, xmm2
    ucomisd xmm1, xmm2
    jb      .Lbbse_ret
    movsd   xmm3, qword ptr [rdi + BBS_SPEED]
    ucomisd xmm3, xmm2
    jbe     .Lbbse_ret
    mulsd   xmm1, qword ptr [rip + bbs_thirty]
    divsd   xmm1, xmm3
    movapd  xmm0, xmm1
.Lbbse_ret:
    ret

# ---------------------------------------------------------------------------
.global block_break_remaining_seconds
.type block_break_remaining_seconds, @function
block_break_remaining_seconds:
    xorpd   xmm0, xmm0
    test    rdi, rdi
    jz      .Lbbsr_ret
    movsd   xmm1, qword ptr [rdi + BBS_HARDNESS]
    xorpd   xmm2, xmm2
    ucomisd xmm1, xmm2
    jbe     .Lbbsr_ret
    movsd   xmm3, qword ptr [rdi + BBS_SPEED]
    ucomisd xmm3, xmm2
    jbe     .Lbbsr_ret
    movsd   xmm4, qword ptr [rip + bbs_one]
    subsd   xmm4, qword ptr [rdi + BBS_PROGRESS]
    maxsd   xmm4, qword ptr [rip + bbs_zero]
    mulsd   xmm1, qword ptr [rip + bbs_thirty]
    divsd   xmm1, xmm3
    mulsd   xmm1, xmm4
    movapd  xmm0, xmm1
.Lbbsr_ret:
    ret

.section .note.GNU-stack,"",@progbits
