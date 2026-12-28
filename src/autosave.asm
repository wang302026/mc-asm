.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 18 - Periodic world autosave policy around world_file_save
#
# Autosave (72 bytes, arena):
#   +0  qword world
#   +8  qword path (cstr)
#   +16 dword rx
#   +20 dword rz
#   +24 dword compression (1 gzip stored, 2 zlib stored, 3 raw)
#   +28 dword interval_ticks
#   +32 qword last_tick
#   +40 qword saved_ticks (cumulative ticks for which a save was attempted)
#   +48 dword save_count (successful saves)
#   +52 dword fail_count
#   +56 qword last_bytes
#   +64 qword reserved
#
# API:
#   autosave_create(rdi=world, rsi=path, edx=rx, ecx=rz, r8d=compression,
#                   r9d=interval_ticks) -> rax Autosave* or 0
#   autosave_tick(rdi=as, rsi=current_tick) -> eax
#         0 not due, 1 saved, -1 save failed, -2 invalid argument
#   autosave_force(rdi=as, rsi=current_tick) -> rax bytes written or -1
#   autosave_due(rdi=as, rsi=current_tick) -> eax 1 due / 0 not due / -1 bad
#   autosave_set_interval(rdi, esi) -> eax 1/0
#   autosave_set_region(rdi, esi=rx, edx=rz) -> eax 1/0
#   autosave_set_compression(rdi, esi) -> eax 1/0
#   autosave_get_interval / get_last_tick / get_save_count / get_fail_count
#   autosave_get_last_bytes / get_path
#
# Autosave never rewrites the clock backwards: if current_tick < last_tick
# the call is treated as not due and last_tick is left untouched. A failed
# save does not advance last_tick, so the next tick retries the write.
# ---------------------------------------------------------------------------

.equ AS_WORLD, 0
.equ AS_PATH, 8
.equ AS_RX, 16
.equ AS_RZ, 20
.equ AS_COMP, 24
.equ AS_INTERVAL, 28
.equ AS_LAST, 32
.equ AS_SAVED_TICKS, 40
.equ AS_COUNT, 48
.equ AS_FAILS, 52
.equ AS_BYTES, 56
.equ AS_SIZE, 72

.section .text

# ===========================================================================
# autosave_create
# ===========================================================================
.global autosave_create
.type autosave_create, @function
autosave_create:
    test    rdi, rdi
    jz      .Las_cr_fail
    test    rsi, rsi
    jz      .Las_cr_fail
    cmp     r8d, 1
    jl      .Las_cr_fail
    cmp     r8d, 3
    jg      .Las_cr_fail
    test    r9d, r9d
    jle     .Las_cr_fail
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 48
    mov     qword ptr [rsp + 0], rdi     # world
    mov     qword ptr [rsp + 8], rsi     # path
    mov     dword ptr [rsp + 16], edx    # rx
    mov     dword ptr [rsp + 20], ecx    # rz
    mov     dword ptr [rsp + 24], r8d    # comp
    mov     dword ptr [rsp + 28], r9d    # interval
    mov     edi, AS_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Las_cr_pop_fail
    mov     rbx, rax
    mov     rcx, qword ptr [rsp + 0]
    mov     qword ptr [rbx + AS_WORLD], rcx
    mov     rcx, qword ptr [rsp + 8]
    mov     qword ptr [rbx + AS_PATH], rcx
    mov     ecx, dword ptr [rsp + 16]
    mov     dword ptr [rbx + AS_RX], ecx
    mov     ecx, dword ptr [rsp + 20]
    mov     dword ptr [rbx + AS_RZ], ecx
    mov     ecx, dword ptr [rsp + 24]
    mov     dword ptr [rbx + AS_COMP], ecx
    mov     ecx, dword ptr [rsp + 28]
    mov     dword ptr [rbx + AS_INTERVAL], ecx
    mov     qword ptr [rbx + AS_LAST], 0
    mov     qword ptr [rbx + AS_SAVED_TICKS], 0
    mov     dword ptr [rbx + AS_COUNT], 0
    mov     dword ptr [rbx + AS_FAILS], 0
    mov     qword ptr [rbx + AS_BYTES], 0
    mov     rax, rbx
    add     rsp, 48
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Las_cr_pop_fail:
    add     rsp, 48
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
.Las_cr_fail:
    xor     eax, eax
    ret

# ===========================================================================
# autosave_due
# ===========================================================================
.global autosave_due
.type autosave_due, @function
autosave_due:
    test    rdi, rdi
    jz      .Las_due_bad
    cmp     rsi, qword ptr [rdi + AS_LAST]
    jb      .Las_due_no
    mov     rax, rsi
    sub     rax, qword ptr [rdi + AS_LAST]
    movsxd  rcx, dword ptr [rdi + AS_INTERVAL]
    cmp     rax, rcx
    jb      .Las_due_no
    mov     eax, 1
    ret
.Las_due_no:
    xor     eax, eax
    ret
.Las_due_bad:
    mov     rax, -1
    ret

# ===========================================================================
# autosave_force: write now regardless of schedule
# ===========================================================================
.global autosave_force
.type autosave_force, @function
autosave_force:
    test    rdi, rdi
    jz      .Las_fo_fail
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12, rsi
    mov     rdi, qword ptr [rbx + AS_WORLD]
    mov     rsi, qword ptr [rbx + AS_PATH]
    mov     edx, dword ptr [rbx + AS_RX]
    mov     ecx, dword ptr [rbx + AS_RZ]
    mov     r8d, dword ptr [rbx + AS_COMP]
    call    world_file_save
    test    rax, rax
    js      .Las_fo_err
    mov     qword ptr [rbx + AS_LAST], r12
    mov     qword ptr [rbx + AS_BYTES], rax
    add     qword ptr [rbx + AS_SAVED_TICKS], 1
    inc     dword ptr [rbx + AS_COUNT]
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Las_fo_err:
    inc     dword ptr [rbx + AS_FAILS]
    mov     rax, -1
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Las_fo_fail:
    mov     rax, -1
    ret

# ===========================================================================
# autosave_tick: scheduled save
# ===========================================================================
.global autosave_tick
.type autosave_tick, @function
autosave_tick:
    test    rdi, rdi
    jz      .Las_tk_bad
    cmp     rsi, qword ptr [rdi + AS_LAST]
    jb      .Las_tk_no
    mov     rax, rsi
    sub     rax, qword ptr [rdi + AS_LAST]
    movsxd  rcx, dword ptr [rdi + AS_INTERVAL]
    cmp     rax, rcx
    jb      .Las_tk_no
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12, rsi
    call    autosave_force
    test    rax, rax
    js      .Las_tk_fail
    mov     eax, 1
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Las_tk_fail:
    mov     rax, -1
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Las_tk_no:
    xor     eax, eax
    ret
.Las_tk_bad:
    mov     rax, -2
    ret

# ===========================================================================
# Setters
# ===========================================================================
.global autosave_set_interval
.type autosave_set_interval, @function
autosave_set_interval:
    test    rdi, rdi
    jz      .Las_set_fail
    test    esi, esi
    jle     .Las_set_fail
    mov     dword ptr [rdi + AS_INTERVAL], esi
    mov     eax, 1
    ret

.global autosave_set_region
.type autosave_set_region, @function
autosave_set_region:
    test    rdi, rdi
    jz      .Las_set_fail
    mov     dword ptr [rdi + AS_RX], esi
    mov     dword ptr [rdi + AS_RZ], edx
    mov     eax, 1
    ret

.global autosave_set_compression
.type autosave_set_compression, @function
autosave_set_compression:
    test    rdi, rdi
    jz      .Las_set_fail
    cmp     esi, 1
    jl      .Las_set_fail
    cmp     esi, 3
    jg      .Las_set_fail
    mov     dword ptr [rdi + AS_COMP], esi
    mov     eax, 1
    ret
.Las_set_fail:
    xor     eax, eax
    ret

# ===========================================================================
# Getters
# ===========================================================================
.global autosave_get_interval
.type autosave_get_interval, @function
autosave_get_interval:
    test    rdi, rdi
    jz      .Las_get_zero
    mov     eax, dword ptr [rdi + AS_INTERVAL]
    ret

.global autosave_get_last_tick
.type autosave_get_last_tick, @function
autosave_get_last_tick:
    test    rdi, rdi
    jz      .Las_get_zero
    mov     rax, qword ptr [rdi + AS_LAST]
    ret

.global autosave_get_save_count
.type autosave_get_save_count, @function
autosave_get_save_count:
    test    rdi, rdi
    jz      .Las_get_zero
    mov     eax, dword ptr [rdi + AS_COUNT]
    ret

.global autosave_get_fail_count
.type autosave_get_fail_count, @function
autosave_get_fail_count:
    test    rdi, rdi
    jz      .Las_get_zero
    mov     eax, dword ptr [rdi + AS_FAILS]
    ret

.global autosave_get_last_bytes
.type autosave_get_last_bytes, @function
autosave_get_last_bytes:
    test    rdi, rdi
    jz      .Las_get_zero
    mov     rax, qword ptr [rdi + AS_BYTES]
    ret

.global autosave_get_path
.type autosave_get_path, @function
autosave_get_path:
    test    rdi, rdi
    jz      .Las_get_zero
    mov     rax, qword ptr [rdi + AS_PATH]
    ret

.Las_get_zero:
    xor     eax, eax
    ret

.section .note.GNU-stack,"",@progbits
