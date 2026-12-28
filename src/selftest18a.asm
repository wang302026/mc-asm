.intel_syntax noprefix

.section .bss
.align 16
t18a_buf:   .skip 256

.section .rodata
t18a_stop:   .asciz "stop"

n_tc_cr0:    .asciz "tickclock.create.null"
n_tc_cr1:    .asciz "tickclock.create.zero.tick"
n_tc_cr2:    .asciz "tickclock.create.huge.tick"
n_tc_cr3:    .asciz "tickclock.create.clock"
n_tc_rs:     .asciz "tickclock.reset"
n_tc_up0:    .asciz "tickclock.update.zero"
n_tc_up1:    .asciz "tickclock.update.subtick"
n_tc_acc1:   .asciz "tickclock.acc.first"
n_tc_rem1:   .asciz "tickclock.remaining.one.ns"
n_tc_up2:    .asciz "tickclock.update.one.tick"
n_tc_tot1:   .asciz "tickclock.total.one"
n_tc_up3:    .asciz "tickclock.update.two.ticks"
n_tc_acc2:   .asciz "tickclock.acc.remainder"
n_tc_tot2:   .asciz "tickclock.total.three"
n_tc_rem2:   .asciz "tickclock.remaining.after.two"
n_tc_up4:    .asciz "tickclock.update.exact.two"
n_tc_tot3:   .asciz "tickclock.total.five"
n_tc_up5:    .asciz "tickclock.update.catchup.cap"
n_tc_drop1:  .asciz "tickclock.dropped.six"
n_tc_acc3:   .asciz "tickclock.acc.zero.after.drop"
n_tc_tot4:   .asciz "tickclock.total.nine"
n_tc_back:   .asciz "tickclock.update.backwards"
n_tc_last:   .asciz "tickclock.last.rebased"
n_tc_accb:   .asciz "tickclock.acc.zero.backwards"
n_tc_remb:   .asciz "tickclock.remaining.full.tick"
n_tc_upb:    .asciz "tickclock.update.after.backwards"
n_tc_totb:   .asciz "tickclock.total.ten"
n_tc_tick0:  .asciz "tickclock.null.tick"
n_tc_max0:   .asciz "tickclock.null.max"
n_tc_tot0:   .asciz "tickclock.null.total"
n_tc_drp0:   .asciz "tickclock.null.dropped"
n_tc_acc0:   .asciz "tickclock.null.acc"
n_tc_rem0:   .asciz "tickclock.null.remaining"
n_tc_crdef:  .asciz "tickclock.default.catchup.clock"
n_tc_defmax: .asciz "tickclock.default.catchup.five"
n_tc_defrs:  .asciz "tickclock.default.catchup.reset"
n_tc_defup:  .asciz "tickclock.default.catchup.update"
n_tc_defdrp: .asciz "tickclock.default.catchup.dropped"
n_tc_crcap:  .asciz "tickclock.cap.clock"
n_tc_capmax: .asciz "tickclock.cap.sixtyfour"
n_tc_now1:   .asciz "tickclock.now.positive"
n_tc_now2:   .asciz "tickclock.now.monotonic"

n_rl_cr0:    .asciz "rloop.create.null"
n_rl_ta0:    .asciz "rloop.tick_at.null"
n_rl_st0:    .asciz "rloop.step.null"
n_rl_run0:   .asciz "rloop.run.null"
n_rl_stop0:  .asciz "rloop.stop.null"
n_rl_sv:     .asciz "rloop.server.create"
n_rl_rt:     .asciz "rloop.runtime.create"
n_rl_loop:   .asciz "rloop.create"
n_rl_clk:    .asciz "rloop.clock.ptr"
n_rl_rst:    .asciz "rloop.clock.reset"
n_rl_t0:     .asciz "rloop.tick_at.zero"
n_rl_t1:     .asciz "rloop.tick_at.one"
n_rl_sv1:    .asciz "rloop.server.tick.one"
n_rl_tot1:   .asciz "rloop.total.one"
n_rl_batch1: .asciz "rloop.last_batch.one"
n_rl_t3:     .asciz "rloop.tick_at.capped.three"
n_rl_sv4:    .asciz "rloop.server.tick.four"
n_rl_tot4:   .asciz "rloop.total.four"
n_rl_batch3: .asciz "rloop.last_batch.three"
n_rl_t4:     .asciz "rloop.tick_at.fifth"
n_rl_sv5:    .asciz "rloop.server.tick.five"
n_rl_cmd:    .asciz "rloop.stop.command.status"
n_rl_running: .asciz "rloop.server.not.running"
n_rl_stop_tick: .asciz "rloop.tick_at.after.stop"
n_rl_stopped: .asciz "rloop.is_stopped"
n_rl_sv5b:   .asciz "rloop.server.tick.unchanged"
n_rl_step_stop: .asciz "rloop.step.after.stop"
n_rl_run_stop: .asciz "rloop.run.after.stop"
n_rl_rtg:    .asciz "rloop.runtime.getter"
n_rl_autog:  .asciz "rloop.set_autosave"
n_rl_save_clr:.asciz "rloop.clear.autosave"

n_rl2_loop:  .asciz "rloop.real.create"
n_rl2_steps: .asciz "rloop.real.steps.ticks"
n_rl2_sv:    .asciz "rloop.real.server.ticks"
n_rl2_tot:   .asciz "rloop.real.total.ticks"
n_rl2_alive: .asciz "rloop.real.not.stopped"
n_rl2_run:   .asciz "rloop.real.run.ticks"
n_rl2_stop:  .asciz "rloop.real.loop.stop"
n_rl2_after: .asciz "rloop.real.cannot.run.stopped"

.section .text

.macro C18 reg, val, lbl
    mov     rdi, \reg
    mov     rsi, \val
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.global selftest18a_main
.type selftest18a_main, @function
selftest18a_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24

    # ---------------- tickclock argument validation ----------------
    xor     edi, edi
    mov     esi, 4
    call    tickclock_create
    C18     rax, 0, n_tc_cr0
    xor     edi, edi
    mov     esi, 4
    call    tickclock_create
    C18     rax, 0, n_tc_cr1
    mov     rdi, 10000000001
    mov     esi, 4
    call    tickclock_create
    C18     rax, 0, n_tc_cr2
    mov     edi, 50000000
    mov     esi, 4
    call    tickclock_create
    mov     r12, rax
    test    r12, r12
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_tc_cr3]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    call    tickclock_reset
    C18     rax, 1, n_tc_rs

    # ---------------- accumulator and exact ticks ----------------
    mov     rdi, r12
    xor     esi, esi
    call    tickclock_update
    C18     rax, 0, n_tc_up0
    mov     rdi, r12
    mov     esi, 49999999
    call    tickclock_update
    C18     rax, 0, n_tc_up1
    mov     rdi, r12
    call    tickclock_accumulator
    C18     rax, 49999999, n_tc_acc1
    mov     rdi, r12
    mov     esi, 49999999
    call    tickclock_remaining
    C18     rax, 1, n_tc_rem1
    mov     rdi, r12
    mov     esi, 50000000
    call    tickclock_update
    C18     rax, 1, n_tc_up2
    mov     rdi, r12
    call    tickclock_total
    C18     rax, 1, n_tc_tot1
    mov     rdi, r12
    mov     esi, 174999999
    call    tickclock_update
    C18     rax, 2, n_tc_up3
    mov     rdi, r12
    call    tickclock_accumulator
    C18     rax, 24999999, n_tc_acc2
    mov     rdi, r12
    call    tickclock_total
    C18     rax, 3, n_tc_tot2
    mov     rdi, r12
    mov     esi, 174999999
    call    tickclock_remaining
    C18     rax, 25000001, n_tc_rem2
    mov     rdi, r12
    mov     esi, 250000000
    call    tickclock_update
    C18     rax, 2, n_tc_up4
    mov     rdi, r12
    call    tickclock_total
    C18     rax, 5, n_tc_tot3

    # ---------------- catch-up cap and drop accounting ----------------
    mov     rdi, r12
    mov     esi, 750000000
    call    tickclock_update
    C18     rax, 4, n_tc_up5
    mov     rdi, r12
    call    tickclock_dropped
    C18     rax, 6, n_tc_drop1
    mov     rdi, r12
    call    tickclock_accumulator
    C18     rax, 0, n_tc_acc3
    mov     rdi, r12
    call    tickclock_total
    C18     rax, 9, n_tc_tot4

    # ---------------- backwards timestamp rebases ----------------
    mov     rdi, r12
    mov     esi, 700000000
    call    tickclock_update
    C18     rax, 0, n_tc_back
    mov     rdi, r12
    call    tickclock_accumulator
    C18     rax, 0, n_tc_accb
    mov     rdi, r12
    mov     esi, 700000000
    call    tickclock_remaining
    C18     rax, 50000000, n_tc_remb
    mov     rdi, r12
    mov     esi, 750000000
    call    tickclock_update
    C18     rax, 1, n_tc_upb
    mov     rdi, r12
    call    tickclock_total
    C18     rax, 10, n_tc_totb

    # ---------------- null getters ----------------
    xor     edi, edi
    call    tickclock_tick_ns
    C18     rax, 0, n_tc_tick0
    xor     edi, edi
    call    tickclock_max_catchup
    C18     rax, 0, n_tc_max0
    xor     edi, edi
    call    tickclock_total
    C18     rax, 0, n_tc_tot0
    xor     edi, edi
    call    tickclock_dropped
    C18     rax, 0, n_tc_drp0
    xor     edi, edi
    call    tickclock_accumulator
    C18     rax, 0, n_tc_acc0
    xor     edi, edi
    xor     esi, esi
    call    tickclock_remaining
    C18     rax, 0, n_tc_rem0
    xor     edi, edi
    xor     esi, esi
    call    tickclock_update
    C18     rax, 0, n_tc_up0

    # ---------------- default and capped catch-up values ----------------
    mov     edi, 10000000
    xor     esi, esi
    call    tickclock_create
    mov     r13, rax
    test    r13, r13
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_tc_crdef]
    call    rt_check_eq
    mov     rdi, r13
    call    tickclock_max_catchup
    C18     rax, 5, n_tc_defmax
    mov     rdi, r13
    xor     esi, esi
    call    tickclock_reset
    mov     rdi, r13
    mov     esi, 100000000
    call    tickclock_update
    C18     rax, 5, n_tc_defup
    mov     rdi, r13
    call    tickclock_dropped
    C18     rax, 5, n_tc_defdrp

    mov     edi, 10000000
    mov     esi, 1000
    call    tickclock_create
    mov     r13, rax
    test    r13, r13
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_tc_crcap]
    call    rt_check_eq
    mov     rdi, r13
    call    tickclock_max_catchup
    C18     rax, 64, n_tc_capmax

    # ---------------- monotonic clock is live and ordered ----------------
    call    tickclock_now_ns
    mov     r14, rax
    test    r14, r14
    setg    dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_tc_now1]
    call    rt_check_eq
    call    tickclock_now_ns
    mov     rdi, rax
    sub     rdi, r14
    test    rdi, rdi
    setge   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_tc_now2]
    call    rt_check_eq

    # ---------------- runtime_loop argument validation ----------------
    xor     edi, edi
    mov     esi, 50000000
    mov     edx, 4
    call    rloop_create
    C18     rax, 0, n_rl_cr0
    xor     edi, edi
    xor     esi, esi
    call    rloop_tick_at
    C18     rax, -1, n_rl_ta0
    xor     edi, edi
    call    rloop_step
    C18     rax, -1, n_rl_st0
    xor     edi, edi
    mov     esi, 1
    call    rloop_run
    C18     rax, -1, n_rl_run0
    xor     edi, edi
    call    rloop_stop
    C18     rax, 0, n_rl_stop0

    # ---------------- deterministic runtime_loop driver ----------------
    mov     edi, 1801
    call    server_create
    mov     rbx, rax                    # server
    test    rbx, rbx
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_rl_sv]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 4
    call    runtime_create
    mov     r12, rax                    # runtime
    test    r12, r12
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_rl_rt]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 50000000
    mov     edx, 3
    call    rloop_create
    mov     r13, rax                    # loop
    test    r13, r13
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_rl_loop]
    call    rt_check_eq
    mov     rdi, r13
    call    rloop_clock
    mov     r14, rax
    test    r14, r14
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_rl_clk]
    call    rt_check_eq
    mov     rdi, r13
    call    rloop_set_autosave
    C18     rax, 1, n_rl_autog
    mov     rdi, r13
    xor     esi, esi
    call    rloop_set_autosave
    C18     rax, 1, n_rl_save_clr
    mov     rdi, r13
    call    rloop_runtime
    mov     rdi, rax
    mov     rsi, r12
    lea     rdx, [rip + n_rl_rtg]
    call    rt_check_eq

    mov     rdi, r14
    xor     esi, esi
    call    tickclock_reset
    C18     rax, 1, n_rl_rst
    mov     rdi, r13
    xor     esi, esi
    call    rloop_tick_at
    C18     rax, 0, n_rl_t0
    mov     rdi, r13
    mov     esi, 50000000
    call    rloop_tick_at
    C18     rax, 1, n_rl_t1
    mov     rdi, rbx
    call    server_tick_count
    C18     rax, 1, n_rl_sv1
    mov     rdi, r13
    call    rloop_total_ticks
    C18     rax, 1, n_rl_tot1
    mov     rdi, r13
    call    rloop_last_batch
    C18     rax, 1, n_rl_batch1

    # 250ms - 50ms = 200ms => 4 ticks due, max_catchup 3 => 3 executed
    mov     rdi, r13
    mov     esi, 250000000
    call    rloop_tick_at
    C18     rax, 3, n_rl_t3
    mov     rdi, rbx
    call    server_tick_count
    C18     rax, 4, n_rl_sv4
    mov     rdi, r13
    call    rloop_total_ticks
    C18     rax, 4, n_rl_tot4
    mov     rdi, r13
    call    rloop_last_batch
    C18     rax, 3, n_rl_batch3
    mov     rdi, r13
    mov     esi, 300000000
    call    rloop_tick_at
    C18     rax, 1, n_rl_t4
    mov     rdi, rbx
    call    server_tick_count
    C18     rax, 5, n_rl_sv5

    # ---------------- console stop propagates into loop stop ----------------
    mov     rdi, rbx
    mov     esi, -1
    lea     rdx, [rip + t18a_stop]
    lea     rcx, [rip + t18a_buf]
    mov     r8d, 256
    call    cmd_execute
    C18     rax, 1, n_rl_cmd
    mov     rdi, rbx
    call    server_is_running
    C18     rax, 0, n_rl_running
    mov     rdi, r13
    mov     esi, 350000000
    call    rloop_tick_at
    C18     rax, 0, n_rl_stop_tick
    mov     rdi, r13
    call    rloop_is_stopped
    C18     rax, 1, n_rl_stopped
    mov     rdi, rbx
    call    server_tick_count
    C18     rax, 5, n_rl_sv5b
    mov     rdi, r13
    call    rloop_step
    C18     rax, 0, n_rl_step_stop
    mov     rdi, r13
    mov     esi, 2
    call    rloop_run
    C18     rax, 0, n_rl_run_stop
    mov     rdi, r12
    call    runtime_destroy
    C18     rax, 1, n_rl_rtg           # reuse check macro to consume eax

    # ---------------- real-time rloop_step with 1ms ticks ----------------
    mov     edi, 1802
    call    server_create
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 4
    call    runtime_create
    mov     r12, rax
    mov     rdi, r12
    mov     esi, 1000000
    mov     edx, 8
    call    rloop_create
    mov     r13, rax
    test    r13, r13
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_rl2_loop]
    call    rt_check_eq

    mov     rdi, r13
    call    rloop_step
    mov     rdi, r13
    call    rloop_step
    mov     rdi, r13
    call    rloop_step
    # at least one tick should have been delivered across three steps
    mov     rdi, r13
    call    rloop_total_ticks
    mov     r15, rax
    test    r15, r15
    setg    dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_rl2_steps]
    call    rt_check_eq
    mov     rdi, rbx
    call    server_tick_count
    test    rax, rax
    setg    dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_rl2_sv]
    call    rt_check_eq
    mov     rdi, r13
    call    rloop_is_stopped
    C18     rax, 0, n_rl2_alive
    mov     rdi, r13
    mov     esi, 2
    call    rloop_run
    mov     r15, rax
    test    r15, r15
    setg    dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_rl2_run]
    call    rt_check_eq
    mov     rdi, r13
    call    rloop_stop
    C18     rax, 1, n_rl2_stop
    mov     rdi, r13
    mov     esi, 1
    call    rloop_run
    C18     rax, 0, n_rl2_after
    mov     rdi, r12
    call    runtime_destroy
    mov     rdi, rax
    mov     esi, 1
    lea     rdx, [rip + n_rl2_after]
    call    rt_check_eq

    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
