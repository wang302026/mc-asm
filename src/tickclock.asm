.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 18 - Fixed timestep clock for a 20 TPS server loop
#
# TickClock (48 bytes, arena):
#   +0  qword tick_ns        duration of one tick in nanoseconds
#   +8  dword max_catchup    hard cap on ticks returned by one update
#   +12 dword reserved
#   +16 qword last_ns        last observed monotonic timestamp
#   +24 qword accumulator_ns unspent nanoseconds carried to the next update
#   +32 qword total_ticks    ticks handed out since reset
#   +40 qword dropped_ticks  whole ticks discarded when the catch-up cap hit
#
# API:
#   tickclock_create(rdi=tick_ns, esi=max_catchup) -> rax TickClock* or 0
#   tickclock_reset(rdi=clock, rsi=start_ns) -> eax 1/0
#   tickclock_update(rdi=clock, rsi=now_ns) -> eax ticks due (0..max_catchup)
#   tickclock_now_ns() -> rax CLOCK_MONOTONIC nanoseconds
#   tickclock_remaining(rdi=clock, rsi=now_ns) -> rax ns until next tick
#   tickclock_tick_ns(rdi) -> rax
#   tickclock_total(rdi) -> rax
#   tickclock_dropped(rdi) -> rax
#   tickclock_accumulator(rdi) -> rax
#   tickclock_max_catchup(rdi) -> eax
#
# Semantics:
#   * A backwards timestamp is treated as a clock reset: the accumulator and
#     last timestamp move back, no ticks are reported, total is preserved.
#   * Whole ticks above max_catchup are dropped from the accumulator and
#     counted in dropped_ticks; sub-tick remainder is always preserved.
#   * tickclock_remaining accounts for unspent accumulator time as well.
# ---------------------------------------------------------------------------

.equ TC_TICK_NS, 0
.equ TC_MAX_CATCHUP, 8
.equ TC_LAST_NS, 16
.equ TC_ACC_NS, 24
.equ TC_TOTAL, 32
.equ TC_DROPPED, 40
.equ TC_SIZE, 48

.equ TC_DEFAULT_CATCHUP, 5
.equ TC_MAX_CATCHUP_CAP, 64
.equ TC_NS_PER_SEC, 1000000000

.section .text

# ===========================================================================
# tickclock_create
# ===========================================================================
.global tickclock_create
.type tickclock_create, @function
tickclock_create:
    test    rdi, rdi
    jz      .Ltc_cr_fail
    # tick duration must be positive and no longer than 10 seconds
    mov     rax, 10000000000
    cmp     rdi, rax
    ja      .Ltc_cr_fail
    mov     eax, esi
    test    eax, eax
    jg      .Ltc_cr_have_cap
    mov     eax, TC_DEFAULT_CATCHUP
.Ltc_cr_have_cap:
    cmp     eax, TC_MAX_CATCHUP_CAP
    jle     .Ltc_cr_cap_ok
    mov     eax, TC_MAX_CATCHUP_CAP
.Ltc_cr_cap_ok:
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12d, eax
    mov     edi, TC_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Ltc_cr_pop_fail
    mov     qword ptr [rax + TC_TICK_NS], rbx
    mov     dword ptr [rax + TC_MAX_CATCHUP], r12d
    mov     dword ptr [rax + TC_MAX_CATCHUP + 4], 0
    mov     qword ptr [rax + TC_LAST_NS], 0
    mov     qword ptr [rax + TC_ACC_NS], 0
    mov     qword ptr [rax + TC_TOTAL], 0
    mov     qword ptr [rax + TC_DROPPED], 0
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Ltc_cr_pop_fail:
    add     rsp, 8
    pop     r12
    pop     rbx
.Ltc_cr_fail:
    xor     eax, eax
    ret

# ===========================================================================
# tickclock_reset
# ===========================================================================
.global tickclock_reset
.type tickclock_reset, @function
tickclock_reset:
    test    rdi, rdi
    jz      .Ltc_rs_fail
    mov     qword ptr [rdi + TC_LAST_NS], rsi
    mov     qword ptr [rdi + TC_ACC_NS], 0
    mov     qword ptr [rdi + TC_TOTAL], 0
    mov     qword ptr [rdi + TC_DROPPED], 0
    mov     eax, 1
    ret
.Ltc_rs_fail:
    xor     eax, eax
    ret

# ===========================================================================
# tickclock_update
# ===========================================================================
.global tickclock_update
.type tickclock_update, @function
tickclock_update:
    test    rdi, rdi
    jz      .Ltc_up_zero
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, qword ptr [rbx + TC_LAST_NS]
    cmp     rsi, r12
    jb      .Ltc_up_backwards
    mov     rax, rsi
    sub     rax, r12                    # delta
    mov     qword ptr [rbx + TC_LAST_NS], rsi
    add     rax, qword ptr [rbx + TC_ACC_NS]
    mov     qword ptr [rbx + TC_ACC_NS], rax
    xor     r13d, r13d                  # count = 0
    mov     rcx, qword ptr [rbx + TC_TICK_NS]
    mov     r8d, dword ptr [rbx + TC_MAX_CATCHUP]
.Ltc_up_loop:
    cmp     r13d, r8d
    jge     .Ltc_up_loop_done
    cmp     rax, rcx
    jb      .Ltc_up_loop_done
    sub     rax, rcx
    inc     r13d
    jmp     .Ltc_up_loop
.Ltc_up_loop_done:
    # any whole tick still in the accumulator is dropped, remainder kept
    cmp     rax, rcx
    jb      .Ltc_up_store
    xor     edx, edx
    div     rcx                         # rax = dropped whole ticks, rdx = remainder
    add     qword ptr [rbx + TC_DROPPED], rax
    mov     rax, rdx
.Ltc_up_store:
    mov     qword ptr [rbx + TC_ACC_NS], rax
    movsxd  rcx, r13d
    add     qword ptr [rbx + TC_TOTAL], rcx
    mov     eax, r13d
    pop     r13
    pop     r12
    pop     rbx
    ret
.Ltc_up_backwards:
    # Clock moved backwards: rebase without emitting ticks or dropping state.
    mov     qword ptr [rbx + TC_LAST_NS], rsi
    mov     qword ptr [rbx + TC_ACC_NS], 0
    xor     eax, eax
    pop     r13
    pop     r12
    pop     rbx
    ret
.Ltc_up_zero:
    xor     eax, eax
    ret

# ===========================================================================
# tickclock_now_ns: CLOCK_MONOTONIC via clock_gettime(2)
# ===========================================================================
.global tickclock_now_ns
.type tickclock_now_ns, @function
tickclock_now_ns:
    sub     rsp, 24
    mov     eax, 228                    # SYS_clock_gettime
    mov     edi, 1                      # CLOCK_MONOTONIC
    mov     rsi, rsp
    syscall
    test    rax, rax
    js      .Ltc_now_err
    mov     rax, qword ptr [rsp]        # tv_sec
    imul    rax, rax, TC_NS_PER_SEC
    add     rax, qword ptr [rsp + 8]    # tv_nsec
    add     rsp, 24
    ret
.Ltc_now_err:
    xor     eax, eax
    add     rsp, 24
    ret

# ===========================================================================
# tickclock_remaining
#   nanosecond budget remaining until the next due tick, saturating at 0.
# ===========================================================================
.global tickclock_remaining
.type tickclock_remaining, @function
tickclock_remaining:
    test    rdi, rdi
    jz      .Ltc_rem_zero
    mov     rcx, qword ptr [rdi + TC_TICK_NS]
    mov     rax, qword ptr [rdi + TC_ACC_NS]
    mov     rdx, qword ptr [rdi + TC_LAST_NS]
    cmp     rsi, rdx
    jb      .Ltc_rem_no_delta
    sub     rsi, rdx
    add     rax, rsi
.Ltc_rem_no_delta:
    cmp     rax, rcx
    jae     .Ltc_rem_zero
    mov     rdx, rcx
    sub     rdx, rax
    mov     rax, rdx
    ret
.Ltc_rem_zero:
    xor     eax, eax
    ret

# ===========================================================================
# Simple getters
# ===========================================================================
.global tickclock_tick_ns
.type tickclock_tick_ns, @function
tickclock_tick_ns:
    test    rdi, rdi
    jz      .Ltc_zero
    mov     rax, qword ptr [rdi + TC_TICK_NS]
    ret

.global tickclock_total
.type tickclock_total, @function
tickclock_total:
    test    rdi, rdi
    jz      .Ltc_zero
    mov     rax, qword ptr [rdi + TC_TOTAL]
    ret

.global tickclock_dropped
.type tickclock_dropped, @function
tickclock_dropped:
    test    rdi, rdi
    jz      .Ltc_zero
    mov     rax, qword ptr [rdi + TC_DROPPED]
    ret

.global tickclock_accumulator
.type tickclock_accumulator, @function
tickclock_accumulator:
    test    rdi, rdi
    jz      .Ltc_zero
    mov     rax, qword ptr [rdi + TC_ACC_NS]
    ret

.global tickclock_max_catchup
.type tickclock_max_catchup, @function
tickclock_max_catchup:
    test    rdi, rdi
    jz      .Ltc_zero
    mov     eax, dword ptr [rdi + TC_MAX_CATCHUP]
    ret

.Ltc_zero:
    xor     eax, eax
    ret

.section .note.GNU-stack,"",@progbits
