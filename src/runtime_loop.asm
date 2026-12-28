.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 18 - Fixed-timestep runtime driver
#
# RuntimeLoop (48 bytes, arena):
#   +0  qword runtime
#   +8  qword TickClock*
#   +16 qword Autosave* (optional)
#   +24 qword total_ticks executed by the loop
#   +32 dword last_batch (ticks returned by the last tick_at call)
#   +36 dword stopped (server stopped or runtime tick error)
#   +40 qword reserved
#
# API:
#   rloop_create(rdi=runtime, rsi=tick_ns, edx=max_catchup) -> rax or 0
#   rloop_set_autosave(rdi=loop, rsi=Autosave*) -> eax 1/0
#   rloop_tick_at(rdi=loop, rsi=now_ns) -> eax ticks executed or -1
#       deterministic driver: update clock, run due runtime_tick calls,
#       run autosave policy for the same batch, flush queued output
#   rloop_step(rdi=loop) -> eax ticks executed or -1
#       real-time driver: poll listener/clients until the next tick deadline,
#       then call rloop_tick_at with CLOCK_MONOTONIC
#   rloop_run(rdi=loop, esi=max_steps) -> eax ticks executed in this call
#   rloop_stop(rdi=loop) -> eax 1/0
#   rloop_is_stopped(rdi=loop) -> eax 0/1
#   rloop_total_ticks(rdi=loop) -> rax
#   rloop_last_batch(rdi=loop) -> eax
#   rloop_clock(rdi=loop) -> rax TickClock*
#   rloop_runtime(rdi=loop) -> rax Runtime*
#
# A runtime_tick error (server stopped via console "stop", destroyed runtime)
# marks the loop stopped instead of spinning on the same failure. Output is
# flushed once per batch, after all due ticks and the autosave check.
# ---------------------------------------------------------------------------

.equ RL_RT, 0
.equ RL_CLOCK, 8
.equ RL_AUTOSAVE, 16
.equ RL_TOTAL, 24
.equ RL_LAST_BATCH, 32
.equ RL_STOPPED, 36
.equ RL_SIZE, 48

.equ RL_MAX_POLL_MS, 1000
.equ RL_NS_PER_MS, 1000000

.section .text

# ===========================================================================
# rloop_create
# ===========================================================================
.global rloop_create
.type rloop_create, @function
rloop_create:
    test    rdi, rdi
    jz      .Lrl_cr_fail
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, edx
    mov     rdi, rsi
    mov     esi, edx
    call    tickclock_create
    test    rax, rax
    jz      .Lrl_cr_pop_fail
    mov     r13, rax                    # clock
    mov     edi, RL_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lrl_cr_pop_fail
    mov     r12, rax                    # loop
    mov     qword ptr [r12 + RL_RT], rbx
    mov     qword ptr [r12 + RL_CLOCK], r13
    mov     qword ptr [r12 + RL_AUTOSAVE], 0
    mov     qword ptr [r12 + RL_TOTAL], 0
    mov     dword ptr [r12 + RL_LAST_BATCH], 0
    mov     dword ptr [r12 + RL_STOPPED], 0
    mov     qword ptr [r12 + RL_SIZE - 8], 0
    # Anchor the clock at the current monotonic time so the first rloop_step
    # waits a full tick instead of treating years since boot as backlog.
    call    tickclock_now_ns
    mov     rdi, r13
    mov     rsi, rax
    call    tickclock_reset
    mov     rax, r12
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lrl_cr_pop_fail:
    pop     r13
    pop     r12
    pop     rbx
.Lrl_cr_fail:
    xor     eax, eax
    ret

# ===========================================================================
# rloop_set_autosave
# ===========================================================================
.global rloop_set_autosave
.type rloop_set_autosave, @function
rloop_set_autosave:
    test    rdi, rdi
    jz      .Lrl_sa_fail
    mov     qword ptr [rdi + RL_AUTOSAVE], rsi
    mov     eax, 1
    ret
.Lrl_sa_fail:
    xor     eax, eax
    ret

# ===========================================================================
# rloop_tick_at
# ===========================================================================
.global rloop_tick_at
.type rloop_tick_at, @function
rloop_tick_at:
    test    rdi, rdi
    jz      .Lrl_ta_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 8
    mov     rbx, rdi                    # loop
    mov     rdi, qword ptr [rbx + RL_CLOCK]
    call    tickclock_update            # eax = due
    mov     r12d, eax                   # due
    xor     r13d, r13d                  # executed
    cmp     dword ptr [rbx + RL_STOPPED], 0
    jne     .Lrl_ta_done
.Lrl_ta_loop:
    cmp     r13d, r12d
    jge     .Lrl_ta_after
    mov     rdi, qword ptr [rbx + RL_RT]
    call    runtime_tick
    test    eax, eax
    js      .Lrl_ta_stopped
    inc     r13d
    inc     qword ptr [rbx + RL_TOTAL]
    jmp     .Lrl_ta_loop
.Lrl_ta_stopped:
    mov     dword ptr [rbx + RL_STOPPED], 1
.Lrl_ta_after:
    test    r12d, r12d
    jz      .Lrl_ta_flush
    mov     rax, qword ptr [rbx + RL_AUTOSAVE]
    test    rax, rax
    jz      .Lrl_ta_flush
    mov     rdi, rax
    mov     rsi, qword ptr [rbx + RL_TOTAL]
    call    autosave_tick               # result is advisory; failure retries next tick
.Lrl_ta_flush:
    mov     rdi, qword ptr [rbx + RL_RT]
    call    runtime_flush_all
.Lrl_ta_done:
    mov     dword ptr [rbx + RL_LAST_BATCH], r13d
    mov     eax, r13d
    add     rsp, 8
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lrl_ta_bad:
    mov     rax, -1
    ret

# ===========================================================================
# rloop_step
# ===========================================================================
.global rloop_step
.type rloop_step, @function
rloop_step:
    test    rdi, rdi
    jz      .Lrl_st_bad
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    cmp     dword ptr [rbx + RL_STOPPED], 0
    jne     .Lrl_st_zero
    call    tickclock_now_ns
    mov     r12, rax                    # now
    mov     rdi, qword ptr [rbx + RL_CLOCK]
    mov     rsi, r12
    call    tickclock_remaining         # rax ns until next tick
    add     rax, RL_NS_PER_MS - 1
    xor     edx, edx
    mov     rcx, RL_NS_PER_MS
    div     rcx                         # rax = ceil(ms)
    cmp     rax, RL_MAX_POLL_MS
    jbe     .Lrl_st_wait_ok
    mov     eax, RL_MAX_POLL_MS
.Lrl_st_wait_ok:
    mov     r13d, eax                   # wait_ms
    mov     rdi, qword ptr [rbx + RL_RT]
    mov     esi, r13d
    call    runtime_service             # poll/accept/read while waiting
    call    tickclock_now_ns
    mov     rdi, rbx
    mov     rsi, rax
    call    rloop_tick_at
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lrl_st_zero:
    xor     eax, eax
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lrl_st_bad:
    mov     rax, -1
    ret

# ===========================================================================
# rloop_run(loop, max_steps) -> ticks executed in this call
# ===========================================================================
.global rloop_run
.type rloop_run, @function
rloop_run:
    test    rdi, rdi
    jz      .Lrl_rn_bad
    test    esi, esi
    jle     .Lrl_rn_zero
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12d, esi                   # remaining steps
    xor     r13d, r13d                  # total ticks
.Lrl_rn_loop:
    test    r12d, r12d
    jle     .Lrl_rn_done
    cmp     dword ptr [rbx + RL_STOPPED], 0
    jne     .Lrl_rn_done
    mov     rdi, rbx
    call    rloop_step
    test    eax, eax
    js      .Lrl_rn_done
    add     r13d, eax
    dec     r12d
    jmp     .Lrl_rn_loop
.Lrl_rn_done:
    mov     eax, r13d
    add     rsp, 8
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lrl_rn_zero:
    xor     eax, eax
    ret
.Lrl_rn_bad:
    mov     rax, -1
    ret

# ===========================================================================
# Control and getters
# ===========================================================================
.global rloop_stop
.type rloop_stop, @function
rloop_stop:
    test    rdi, rdi
    jz      .Lrl_ctl_fail
    mov     dword ptr [rdi + RL_STOPPED], 1
    mov     eax, 1
    ret
.Lrl_ctl_fail:
    xor     eax, eax
    ret

.global rloop_is_stopped
.type rloop_is_stopped, @function
rloop_is_stopped:
    test    rdi, rdi
    jz      .Lrl_get_zero
    mov     eax, dword ptr [rdi + RL_STOPPED]
    ret

.global rloop_total_ticks
.type rloop_total_ticks, @function
rloop_total_ticks:
    test    rdi, rdi
    jz      .Lrl_get_zero
    mov     rax, qword ptr [rdi + RL_TOTAL]
    ret

.global rloop_last_batch
.type rloop_last_batch, @function
rloop_last_batch:
    test    rdi, rdi
    jz      .Lrl_get_zero
    mov     eax, dword ptr [rdi + RL_LAST_BATCH]
    ret

.global rloop_clock
.type rloop_clock, @function
rloop_clock:
    test    rdi, rdi
    jz      .Lrl_get_zero
    mov     rax, qword ptr [rdi + RL_CLOCK]
    ret

.global rloop_runtime
.type rloop_runtime, @function
rloop_runtime:
    test    rdi, rdi
    jz      .Lrl_get_zero
    mov     rax, qword ptr [rdi + RL_RT]
    ret

.Lrl_get_zero:
    xor     eax, eax
    ret

.section .note.GNU-stack,"",@progbits
