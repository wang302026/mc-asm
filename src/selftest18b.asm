.intel_syntax noprefix

.section .rodata
t18b_path:  .asciz "/tmp/mc-asm-slice18-autosave.mca"
t18b_path2: .asciz "/tmp/mc-asm-slice18-loop.mca"
t18b_bad:   .asciz "/no/such/dir/mc-asm-slice18.mca"

n_as_cr0:   .asciz "autosave.create.null.world"
n_as_cr1:   .asciz "autosave.create.null.path"
n_as_cr2:   .asciz "autosave.create.comp.low"
n_as_cr3:   .asciz "autosave.create.comp.high"
n_as_cr4:   .asciz "autosave.create.interval"
n_as_cr5:   .asciz "autosave.create.valid"
n_as_int:   .asciz "autosave.get.interval"
n_as_last0: .asciz "autosave.get.last.zero"
n_as_cnt0:  .asciz "autosave.get.count.zero"
n_as_byt0:  .asciz "autosave.get.bytes.zero"
n_as_path:  .asciz "autosave.get.path"
n_as_due0:  .asciz "autosave.due.at.zero"
n_as_due4:  .asciz "autosave.due.before.interval"
n_as_due5:  .asciz "autosave.due.at.interval"
n_as_tk4:   .asciz "autosave.tick.not.due"
n_as_tk5:   .asciz "autosave.tick.due"
n_as_last5: .asciz "autosave.last.tick.five"
n_as_cnt1:  .asciz "autosave.count.one"
n_as_bytp:  .asciz "autosave.bytes.positive"
n_as_w2:    .asciz "autosave.world.create"
n_as_load1: .asciz "autosave.file.loaded"
n_as_blk1:  .asciz "autosave.file.block"
n_as_tk9:   .asciz "autosave.tick.nine"
n_as_tk10:  .asciz "autosave.tick.ten"
n_as_cnt2:  .asciz "autosave.count.two"
n_as_ints:  .asciz "autosave.set.interval.zero"
n_as_intok: .asciz "autosave.set.interval.ok"
n_as_int3:  .asciz "autosave.get.interval.three"
n_as_tk12:  .asciz "autosave.tick.twelve"
n_as_tk13:  .asciz "autosave.tick.thirteen"
n_as_cnt3:  .asciz "autosave.count.three"
n_as_sreg:  .asciz "autosave.set.region"
n_as_sc3:   .asciz "autosave.set.compression.raw"
n_as_sc0:   .asciz "autosave.set.compression.zero"
n_as_sc4:   .asciz "autosave.set.compression.four"
n_as_tk18:  .asciz "autosave.tick.eighteen.raw"
n_as_cnt4:  .asciz "autosave.count.four"
n_as_force: .asciz "autosave.force.bytes"
n_as_cnt5:  .asciz "autosave.count.five"
n_as_last20:.asciz "autosave.last.twenty"
n_as_fail1: .asciz "autosave.force.bad.path"
n_as_fail2: .asciz "autosave.tick.bad.path"
n_as_failc: .asciz "autosave.fail.count"
n_as_faill: .asciz "autosave.fail.last.unchanged"
n_as_null_t: .asciz "autosave.tick.null"
n_as_null_f: .asciz "autosave.force.null"
n_as_null_d: .asciz "autosave.due.null"
n_as_null_s: .asciz "autosave.setter.null"
n_as_null_g: .asciz "autosave.getter.null"

n_al_sv:    .asciz "autosave.loop.server"
n_al_rt:    .asciz "autosave.loop.runtime"
n_al_loop:  .asciz "autosave.loop.loop"
n_al_as:    .asciz "autosave.loop.policy"
n_al_set:   .asciz "autosave.loop.attach"
n_al_rst:   .asciz "autosave.loop.reset.clock"
n_al_t0:    .asciz "autosave.loop.tick.zero"
n_al_t1:    .asciz "autosave.loop.tick.one"
n_al_c0:    .asciz "autosave.loop.count.zero"
n_al_t2:    .asciz "autosave.loop.tick.two"
n_al_c0b:   .asciz "autosave.loop.count.still.zero"
n_al_t3:    .asciz "autosave.loop.tick.three"
n_al_c1:    .asciz "autosave.loop.count.one"
n_al_bp:    .asciz "autosave.loop.bytes.positive"
n_al_last3: .asciz "autosave.loop.last.three"
n_al_t4:    .asciz "autosave.loop.tick.four"
n_al_c1b:   .asciz "autosave.loop.count.still.one"
n_al_w3:    .asciz "autosave.loop.world3"
n_al_ld:    .asciz "autosave.loop.file.loaded"
n_al_blk:   .asciz "autosave.loop.file.block"
n_al_clean1:.asciz "autosave.unlink.path1"
n_al_clean2:.asciz "autosave.unlink.path2"
n_al_tk18:  .asciz "autosave.tick.null.after"
n_al_badc:  .asciz "autosave.tick.bad.after"

.section .text

.macro C18B reg, val, lbl
    mov     rdi, \reg
    mov     rsi, \val
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.global selftest18b_main
.type selftest18b_main, @function
selftest18b_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    mov     qword ptr [rsp + 0], 0

    # ---------------- argument validation ----------------
    xor     edi, edi
    lea     rsi, [rip + t18b_path]
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 2
    mov     r9d, 5
    call    autosave_create
    C18B    rax, 0, n_as_cr0
    mov     edi, 1
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 2
    mov     r9d, 5
    call    autosave_create
    C18B    rax, 0, n_as_cr1
    mov     edi, 1
    lea     rsi, [rip + t18b_path]
    xor     edx, edx
    xor     ecx, ecx
    xor     r8d, r8d
    mov     r9d, 5
    call    autosave_create
    C18B    rax, 0, n_as_cr2
    mov     edi, 1
    lea     rsi, [rip + t18b_path]
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 4
    mov     r9d, 5
    call    autosave_create
    C18B    rax, 0, n_as_cr3
    mov     edi, 1
    lea     rsi, [rip + t18b_path]
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 2
    xor     r9d, r9d
    call    autosave_create
    C18B    rax, 0, n_as_cr4

    # null API behavior
    xor     edi, edi
    xor     esi, esi
    call    autosave_tick
    C18B    rax, -2, n_as_null_t
    xor     edi, edi
    xor     esi, esi
    call    autosave_force
    C18B    rax, -1, n_as_null_f
    xor     edi, edi
    xor     esi, esi
    call    autosave_due
    C18B    rax, -1, n_as_null_d
    xor     edi, edi
    mov     esi, 5
    call    autosave_set_interval
    C18B    rax, 0, n_as_null_s
    xor     edi, edi
    call    autosave_get_interval
    C18B    rax, 0, n_as_null_g

    # ---------------- world with one chunk and one block ----------------
    mov     edi, 700
    call    world_create
    mov     rbx, rax                    # world
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 64
    mov     ecx, 2
    mov     r8d, 55
    call    world_set_block

    mov     rdi, rbx
    lea     rsi, [rip + t18b_path]
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 2
    mov     r9d, 5
    call    autosave_create
    mov     r12, rax                    # autosave
    test    r12, r12
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_as_cr5]
    call    rt_check_eq
    mov     rdi, r12
    call    autosave_get_interval
    C18B    rax, 5, n_as_int
    mov     rdi, r12
    call    autosave_get_last_tick
    C18B    rax, 0, n_as_last0
    mov     rdi, r12
    call    autosave_get_save_count
    C18B    rax, 0, n_as_cnt0
    mov     rdi, r12
    call    autosave_get_last_bytes
    C18B    rax, 0, n_as_byt0
    mov     rdi, r12
    call    autosave_get_path
    lea     rdi, [rip + t18b_path]
    mov     rsi, rax
    lea     rdx, [rip + n_as_path]
    call    rt_check_eq

    # ---------------- schedule boundary ----------------
    mov     rdi, r12
    xor     esi, esi
    call    autosave_due
    C18B    rax, 0, n_as_due0
    mov     rdi, r12
    mov     esi, 4
    call    autosave_due
    C18B    rax, 0, n_as_due4
    mov     rdi, r12
    mov     esi, 5
    call    autosave_due
    C18B    rax, 1, n_as_due5
    mov     rdi, r12
    mov     esi, 4
    call    autosave_tick
    C18B    rax, 0, n_as_tk4
    mov     rdi, r12
    mov     esi, 5
    call    autosave_tick
    C18B    rax, 1, n_as_tk5
    mov     rdi, r12
    call    autosave_get_last_tick
    C18B    rax, 5, n_as_last5
    mov     rdi, r12
    call    autosave_get_save_count
    C18B    rax, 1, n_as_cnt1
    mov     rdi, r12
    call    autosave_get_last_bytes
    test    rax, rax
    setg    dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_as_bytp]
    call    rt_check_eq

    # ---------------- file is readable back with the block intact ----------------
    mov     edi, 701
    call    world_create
    mov     r13, rax
    test    r13, r13
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_as_w2]
    call    rt_check_eq
    mov     rdi, r13
    lea     rsi, [rip + t18b_path]
    xor     edx, edx
    xor     ecx, ecx
    call    world_file_load
    C18B    rax, 1, n_as_load1
    mov     rdi, r13
    mov     esi, 2
    mov     edx, 64
    mov     ecx, 2
    call    world_get_block
    C18B    rax, 55, n_as_blk1

    # ---------------- second interval, interval change, compression change ----------------
    mov     rdi, r12
    mov     esi, 9
    call    autosave_tick
    C18B    rax, 0, n_as_tk9
    mov     rdi, r12
    mov     esi, 10
    call    autosave_tick
    C18B    rax, 1, n_as_tk10
    mov     rdi, r12
    call    autosave_get_save_count
    C18B    rax, 2, n_as_cnt2
    mov     rdi, r12
    xor     esi, esi
    call    autosave_set_interval
    C18B    rax, 0, n_as_ints
    mov     rdi, r12
    mov     esi, 3
    call    autosave_set_interval
    C18B    rax, 1, n_as_intok
    mov     rdi, r12
    call    autosave_get_interval
    C18B    rax, 3, n_as_int3
    mov     rdi, r12
    mov     esi, 12
    call    autosave_tick
    C18B    rax, 0, n_as_tk12
    mov     rdi, r12
    mov     esi, 13
    call    autosave_tick
    C18B    rax, 1, n_as_tk13
    mov     rdi, r12
    call    autosave_get_save_count
    C18B    rax, 3, n_as_cnt3
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    call    autosave_set_region
    C18B    rax, 1, n_as_sreg
    mov     rdi, r12
    mov     esi, 3
    call    autosave_set_compression
    C18B    rax, 1, n_as_sc3
    mov     rdi, r12
    xor     esi, esi
    call    autosave_set_compression
    C18B    rax, 0, n_as_sc0
    mov     rdi, r12
    mov     esi, 4
    call    autosave_set_compression
    C18B    rax, 0, n_as_sc4
    mov     rdi, r12
    mov     esi, 18
    call    autosave_tick
    C18B    rax, 1, n_as_tk18
    mov     rdi, r12
    call    autosave_get_save_count
    C18B    rax, 4, n_as_cnt4
    mov     rdi, r12
    mov     esi, 20
    call    autosave_force
    mov     r14, rax
    test    r14, r14
    setg    dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_as_force]
    call    rt_check_eq
    mov     rdi, r12
    call    autosave_get_save_count
    C18B    rax, 5, n_as_cnt5
    mov     rdi, r12
    call    autosave_get_last_tick
    C18B    rax, 20, n_as_last20

    # ---------------- failed writes retry without advancing last_tick ----------------
    mov     rdi, rbx
    lea     rsi, [rip + t18b_bad]
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 2
    mov     r9d, 2
    call    autosave_create
    mov     r15, rax
    mov     rdi, r15
    mov     esi, 2
    call    autosave_tick
    C18B    rax, -1, n_as_fail2
    mov     rdi, r15
    mov     esi, 3
    call    autosave_force
    C18B    rax, -1, n_as_fail1
    mov     rdi, r15
    call    autosave_get_fail_count
    C18B    rax, 2, n_as_failc
    mov     rdi, r15
    call    autosave_get_last_tick
    C18B    rax, 0, n_as_faill

    # ---------------- attach autosave to fixed runtime loop ----------------
    mov     edi, 1803
    call    server_create
    mov     r13, rax                    # server
    test    r13, r13
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_al_sv]
    call    rt_check_eq
    mov     rdi, r13
    xor     esi, esi
    mov     edx, 4
    call    runtime_create
    mov     rbp, rax                    # runtime
    test    rbp, rbp
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_al_rt]
    call    rt_check_eq
    mov     rdi, rbp
    mov     esi, 50000000
    mov     edx, 4
    call    rloop_create
    mov     r15, rax                    # loop
    test    r15, r15
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_al_loop]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + t18b_path2]
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 2
    mov     r9d, 3
    call    autosave_create
    mov     r14, rax
    test    r14, r14
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_al_as]
    call    rt_check_eq
    mov     rdi, r15
    mov     rsi, r14
    call    rloop_set_autosave
    C18B    rax, 1, n_al_set
    mov     rdi, r15
    call    rloop_clock
    mov     rdi, rax
    xor     esi, esi
    call    tickclock_reset
    C18B    rax, 1, n_al_rst

    mov     rdi, r15
    xor     esi, esi
    call    rloop_tick_at
    C18B    rax, 0, n_al_t0
    mov     rdi, r15
    mov     esi, 50000000
    call    rloop_tick_at
    C18B    rax, 1, n_al_t1
    mov     rdi, r14
    call    autosave_get_save_count
    C18B    rax, 0, n_al_c0
    mov     rdi, r15
    mov     esi, 100000000
    call    rloop_tick_at
    C18B    rax, 1, n_al_t2
    mov     rdi, r14
    call    autosave_get_save_count
    C18B    rax, 0, n_al_c0b
    mov     rdi, r15
    mov     esi, 150000000
    call    rloop_tick_at
    C18B    rax, 1, n_al_t3
    mov     rdi, r14
    call    autosave_get_save_count
    C18B    rax, 1, n_al_c1
    mov     rdi, r14
    call    autosave_get_last_bytes
    test    rax, rax
    setg    dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_al_bp]
    call    rt_check_eq
    mov     rdi, r14
    call    autosave_get_last_tick
    C18B    rax, 3, n_al_last3
    mov     rdi, r15
    mov     esi, 200000000
    call    rloop_tick_at
    C18B    rax, 1, n_al_t4
    mov     rdi, r14
    call    autosave_get_save_count
    C18B    rax, 1, n_al_c1b

    mov     edi, 702
    call    world_create
    mov     qword ptr [rsp + 0], rax
    test    rax, rax
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_al_w3]
    call    rt_check_eq
    mov     rdi, qword ptr [rsp + 0]
    lea     rsi, [rip + t18b_path2]
    xor     edx, edx
    xor     ecx, ecx
    call    world_file_load
    C18B    rax, 1, n_al_ld
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 2
    mov     edx, 64
    mov     ecx, 2
    call    world_get_block
    C18B    rax, 55, n_al_blk

    mov     rdi, rbp
    call    runtime_destroy
    mov     rdi, rax
    mov     esi, 1
    lea     rdx, [rip + n_al_clean1]
    call    rt_check_eq

    # ---------------- cleanup ----------------
    mov     eax, 87
    lea     rdi, [rip + t18b_path]
    syscall
    C18B    rax, 0, n_al_clean1
    mov     eax, 87
    lea     rdi, [rip + t18b_path2]
    syscall
    C18B    rax, 0, n_al_clean2

    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
