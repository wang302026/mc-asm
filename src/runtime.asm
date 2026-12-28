.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 17 - Non-blocking TCP runtime for the integrated server
#
# RuntimeState (arena):
#   +0  qword ServerState*
#   +8  dword listen fd
#   +12 dword bound port (host order; supports ephemeral port 0)
#   +16 qword Client* slots array (maxClients entries)
#   +24 dword maxClients
#   +28 dword closed
#   +32 qword ticks executed
#   +40 qword reserved
#   +48 qword reserved2
#   +56 qword reserved3
#
# Client slot (arena, 80 bytes):
#   +0  dword fd (-1 when empty)
#   +8  qword Session*
#   +16 qword input buffer (64 KiB)
#   +24 dword input len
#   +28 dword input cap
#   +32 qword output buffer (64 KiB)
#   +40 dword output len (valid bytes from buffer start)
#   +44 dword output cap
#   +48 dword output off (already written bytes)
#   +52 dword eof seen
#   +56 dword protocol/io error
#   +60 dword frames processed
#   +64 dword runtime ticks seen
#   +68 dword reserved
#   +72 qword reserved2
#
# Syscalls used directly (x86-64 Linux):
#   socket/bind/listen/getsockname/setsockopt/accept4/read/write/close/poll
#
# API:
#   runtime_create(rdi=server, esi=port, edx=max_clients) -> rax Runtime* or 0
#   runtime_destroy(rdi=rt) -> eax 1/0
#   runtime_port(rdi=rt) -> eax port or -1
#   runtime_clients_active(rdi=rt) -> eax count
#   runtime_tick(rdi=rt) -> eax server tick count or -1
#   runtime_accept(rdi=rt) -> eax accepted this call
#   runtime_read_client(rdi=rt, esi=slot) -> eax total frames seen, -1 bad slot
#   runtime_flush_client(rdi=rt, esi=slot) -> eax bytes written, -1 bad slot
#   runtime_flush_all(rdi=rt) -> eax bytes written
#   runtime_service(rdi=rt, esi=timeout_ms) -> eax polled events, 0 timeout, -1
#   runtime_step(rdi=rt, esi=timeout_ms) -> eax server tick count or -1
#   runtime_run_steps(rdi=rt, esi=steps, edx=timeout_ms) -> eax last tick or -1
#   runtime_slot_of_fd(rdi=rt, esi=fd) -> eax slot or -1
#   runtime_client_fd(rdi=rt, esi=slot) -> eax fd or -1
#   runtime_client_state(rdi=rt, esi=slot) -> eax session state or -1
#   runtime_client_frames(rdi=rt, esi=slot) -> eax frames or -1
#   runtime_client_pending(rdi=rt, esi=slot) -> eax pending bytes or -1
#   runtime_client_session(rdi=rt, esi=slot) -> rax Session* or 0
# ---------------------------------------------------------------------------

.equ RT_SERVER, 0
.equ RT_LISTEN, 8
.equ RT_PORT, 12
.equ RT_CLIENTS, 16
.equ RT_MAX, 24
.equ RT_CLOSED, 28
.equ RT_TICKS, 32
.equ RT_SIZE, 64
.equ RT_MAX_CLIENTS_CAP, 32

.equ CL_FD, 0
.equ CL_SESS, 8
.equ CL_IN, 16
.equ CL_INLEN, 24
.equ CL_INCAP, 28
.equ CL_OUT, 32
.equ CL_OUTLEN, 40
.equ CL_OUTCAP, 44
.equ CL_OUTOFF, 48
.equ CL_EOF, 52
.equ CL_ERR, 56
.equ CL_FRAMES, 60
.equ CL_TICKS, 64
.equ CL_SIZE, 80

.equ CL_IO_CAP, 65536

.equ EAGAIN_NEG, -11
.equ EINTR_NEG, -4

.section .text

# ---------------------------------------------------------------
# runtime_create(rdi=server, esi=port, edx=max_clients) -> rax or 0
# ---------------------------------------------------------------
.global runtime_create
.type runtime_create, @function
runtime_create:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 48                 # sockaddr(16), len(4), align/pad
    test    rdi, rdi
    jz      .Lrtc_fail0
    mov     rbx, rdi                # server
    mov     r12d, esi               # requested port
    mov     r13d, edx               # max clients
    cmp     r13d, 0
    jg      .Lrtc_max_ok
    mov     r13d, 8
.Lrtc_max_ok:
    cmp     r13d, RT_MAX_CLIENTS_CAP
    jbe     .Lrtc_max_cap
    mov     r13d, RT_MAX_CLIENTS_CAP
.Lrtc_max_cap:
    mov     edi, RT_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lrtc_fail0
    mov     r14, rax                # rt
    mov     rdi, r14
    xor     esi, esi
    mov     edx, RT_SIZE
    call    rt_memset
    mov     qword ptr [r14 + RT_SERVER], rbx
    mov     dword ptr [r14 + RT_LISTEN], -1
    mov     dword ptr [r14 + RT_MAX], r13d
    mov     rdi, r13
    shl     rdi, 3
    call    rt_alloc
    test    rax, rax
    jz      .Lrtc_fail0
    mov     qword ptr [r14 + RT_CLIENTS], rax
    mov     rdi, rax
    xor     esi, esi
    mov     rdx, r13
    shl     rdx, 3
    call    rt_memset
    # socket(AF_INET=2, SOCK_STREAM|SOCK_NONBLOCK=0x801, 0)
    mov     eax, 41
    mov     edi, 2
    mov     esi, 0x801
    xor     edx, edx
    syscall
    test    rax, rax
    js      .Lrtc_fail0
    mov     r15d, eax               # listen fd
    # SO_REUSEADDR
    mov     dword ptr [rsp + 24], 1
    mov     eax, 54
    mov     rdi, r15
    mov     esi, 1
    mov     edx, 2
    lea     r10, [rsp + 24]
    mov     r8d, 4
    syscall
    # sockaddr_in at rsp+0
    lea     rdi, [rsp + 0]
    xor     esi, esi
    mov     edx, 16
    call    rt_memset
    mov     word ptr [rsp + 0], 2
    mov     eax, r12d
    rol     ax, 8
    mov     word ptr [rsp + 2], ax
    mov     dword ptr [rsp + 4], 0
    mov     eax, 49                 # bind
    mov     rdi, r15
    lea     rsi, [rsp + 0]
    mov     edx, 16
    syscall
    test    rax, rax
    js      .Lrtc_close_fail
    mov     eax, 50                 # listen
    mov     rdi, r15
    mov     esi, r13d
    add     esi, esi
    add     esi, 8
    syscall
    test    rax, rax
    js      .Lrtc_close_fail
    # getsockname -> learn ephemeral port
    mov     dword ptr [rsp + 16], 16
    mov     eax, 51
    mov     rdi, r15
    lea     rsi, [rsp + 0]
    lea     rdx, [rsp + 16]
    syscall
    test    rax, rax
    js      .Lrtc_close_fail
    movzx   eax, word ptr [rsp + 2]
    rol     ax, 8
    mov     dword ptr [r14 + RT_PORT], eax
    mov     dword ptr [r14 + RT_LISTEN], r15d
    mov     rax, r14
    jmp     .Lrtc_ret
.Lrtc_close_fail:
    mov     eax, 3
    mov     edi, r15d
    syscall
.Lrtc_fail0:
    xor     eax, eax
.Lrtc_ret:
    add     rsp, 48
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# runtime_destroy(rdi=rt) -> eax 1/0
# ---------------------------------------------------------------
.global runtime_destroy
.type runtime_destroy, @function
runtime_destroy:
    push    rbx
    push    r12
    push    r13
    test    rdi, rdi
    jz      .Lrtd_bad
    mov     rbx, rdi
    cmp     dword ptr [rbx + RT_CLOSED], 0
    jne     .Lrtd_bad
    mov     dword ptr [rbx + RT_CLOSED], 1
    xor     r12d, r12d
.Lrtd_loop:
    cmp     r12d, dword ptr [rbx + RT_MAX]
    jae     .Lrtd_close_listen
    mov     rdi, rbx
    mov     esi, r12d
    call    runtime_drop_slot
    inc     r12d
    jmp     .Lrtd_loop
.Lrtd_close_listen:
    mov     r13d, dword ptr [rbx + RT_LISTEN]
    test    r13d, r13d
    js      .Lrtd_ok
    mov     eax, 3
    mov     edi, r13d
    syscall
    mov     dword ptr [rbx + RT_LISTEN], -1
.Lrtd_ok:
    mov     eax, 1
    jmp     .Lrtd_ret
.Lrtd_bad:
    xor     eax, eax
.Lrtd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# internal: runtime_slot_ptr(rdi=rt, esi=slot) -> rax Client* or 0
# ---------------------------------------------------------------
.type runtime_slot_ptr, @function
runtime_slot_ptr:
    test    rdi, rdi
    jz      .Lrsp_zero
    test    esi, esi
    js      .Lrsp_zero
    cmp     esi, dword ptr [rdi + RT_MAX]
    jae     .Lrsp_zero
    mov     rdx, qword ptr [rdi + RT_CLIENTS]
    test    rdx, rdx
    jz      .Lrsp_zero
    mov     eax, esi
    mov     rax, qword ptr [rdx + rax*8]
    ret
.Lrsp_zero:
    xor     eax, eax
    ret

# ---------------------------------------------------------------
# runtime_drop_slot(rdi=rt, esi=slot) -> eax 0 dropped, -1 absent
# removes the player from the server, closes fd and clears slot.
# ---------------------------------------------------------------
.type runtime_drop_slot, @function
runtime_drop_slot:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    call    runtime_slot_ptr
    test    rax, rax
    jz      .Lrds_absent
    mov     r13, rax                # client
    # remove player if this session owns one
    mov     rdi, qword ptr [r13 + CL_SESS]
    test    rdi, rdi
    jz      .Lrds_close
    call    session_player_id
    test    eax, eax
    js      .Lrds_close
    mov     rdi, qword ptr [rbx + RT_SERVER]
    mov     esi, eax
    call    server_remove_player
.Lrds_close:
    mov     edi, dword ptr [r13 + CL_FD]
    test    edi, edi
    js      .Lrds_zero
    mov     eax, 3
    syscall
.Lrds_zero:
    mov     dword ptr [r13 + CL_FD], -1
    mov     rdx, qword ptr [rbx + RT_CLIENTS]
    mov     eax, r12d
    mov     qword ptr [rdx + rax*8], 0
    xor     eax, eax
    jmp     .Lrds_ret
.Lrds_absent:
    mov     rax, -1
.Lrds_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# runtime_accept(rdi=rt) -> eax newly accepted clients (non-blocking)
# ---------------------------------------------------------------
.global runtime_accept
.type runtime_accept, @function
runtime_accept:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16
    mov     rbx, rdi
    test    rbx, rbx
    jz      .Lrta_bad
    cmp     dword ptr [rbx + RT_CLOSED], 0
    jne     .Lrta_bad
    xor     r12d, r12d              # accepted
.Lrta_loop:
    # find a free slot before accepting
    xor     r13d, r13d              # slot index
    mov     r14, qword ptr [rbx + RT_CLIENTS]
.Lrta_find:
    cmp     r13d, dword ptr [rbx + RT_MAX]
    jae     .Lrta_done              # full
    mov     eax, r13d
    cmp     qword ptr [r14 + rax*8], 0
    je      .Lrta_found
    inc     r13d
    jmp     .Lrta_find
.Lrta_found:
    # accept4(listen, NULL, NULL, SOCK_NONBLOCK)
    mov     eax, 288
    mov     edi, dword ptr [rbx + RT_LISTEN]
    xor     esi, esi
    xor     edx, edx
    mov     r10d, 0x800
    syscall
    test    rax, rax
    js      .Lrta_accept_err
    mov     r15d, eax               # client fd
    # allocate client struct
    mov     edi, CL_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lrta_close_fd
    mov     qword ptr [rsp + 0], rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, CL_SIZE
    call    rt_memset
    mov     rax, qword ptr [rsp + 0]
    mov     dword ptr [rax + CL_FD], r15d
    # input buffer
    mov     edi, CL_IO_CAP
    call    rt_alloc
    test    rax, rax
    jz      .Lrta_close_fd
    mov     rcx, qword ptr [rsp + 0]
    mov     qword ptr [rcx + CL_IN], rax
    mov     dword ptr [rcx + CL_INCAP], CL_IO_CAP
    # output buffer
    mov     edi, CL_IO_CAP
    call    rt_alloc
    test    rax, rax
    jz      .Lrta_close_fd
    mov     rcx, qword ptr [rsp + 0]
    mov     qword ptr [rcx + CL_OUT], rax
    mov     dword ptr [rcx + CL_OUTCAP], CL_IO_CAP
    # session
    mov     rdi, qword ptr [rbx + RT_SERVER]
    call    session_create
    test    rax, rax
    jz      .Lrta_close_fd
    mov     rcx, qword ptr [rsp + 0]
    mov     qword ptr [rcx + CL_SESS], rax
    # register into slot
    mov     r14, qword ptr [rbx + RT_CLIENTS]
    mov     eax, r13d
    mov     qword ptr [r14 + rax*8], rcx
    inc     r12d
    jmp     .Lrta_loop
.Lrta_close_fd:
    mov     eax, 3
    mov     edi, r15d
    syscall
    jmp     .Lrta_done
.Lrta_accept_err:
    cmp     rax, EAGAIN_NEG
    je      .Lrta_done
    cmp     rax, EINTR_NEG
    je      .Lrta_loop
.Lrta_done:
    mov     eax, r12d
    jmp     .Lrta_ret
.Lrta_bad:
    mov     rax, -1
.Lrta_ret:
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# internal: rt_client_queue(rdi=cl, rsi=buf, rdx=len) -> eax 1/0
# ---------------------------------------------------------------
.type rt_client_queue, @function
rt_client_queue:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    test    rbx, rbx
    jz      .Lrcq_fail
    test    r13, r13
    jz      .Lrcq_ok
    # compact if consumed prefix exists and tail lacks space
    mov     eax, dword ptr [rbx + CL_OUTLEN]
    mov     ecx, dword ptr [rbx + CL_OUTOFF]
    mov     r8d, eax
    sub     r8d, ecx                # pending
    cmp     ecx, 0
    je      .Lrcq_space_check
    lea     rdx, [rax + r13]
    cmp     rdx, CL_IO_CAP
    jbe     .Lrcq_space_check
    # move pending bytes to buffer start (dest < src, forward copy is safe)
    test    r8d, r8d
    jz      .Lrcq_compacted
    mov     rdi, qword ptr [rbx + CL_OUT]
    mov     rsi, rdi
    add     rsi, rcx
    mov     ecx, r8d
    cld
    rep     movsb
.Lrcq_compacted:
    mov     dword ptr [rbx + CL_OUTLEN], r8d
    mov     dword ptr [rbx + CL_OUTOFF], 0
    mov     eax, r8d
.Lrcq_space_check:
    lea     rdx, [rax + r13]
    cmp     rdx, CL_IO_CAP
    ja      .Lrcq_fail
    mov     rdi, qword ptr [rbx + CL_OUT]
    add     rdi, rax
    mov     rsi, r12
    mov     rcx, r13
    cld
    rep     movsb
    add     eax, r13d
    mov     dword ptr [rbx + CL_OUTLEN], eax
.Lrcq_ok:
    mov     eax, 1
    jmp     .Lrcq_ret
.Lrcq_fail:
    xor     eax, eax
.Lrcq_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# internal: rt_client_queue_writer(rdi=cl, rsi=Writer*) -> eax 1/0
# ---------------------------------------------------------------
.type rt_client_queue_writer, @function
rt_client_queue_writer:
    push    rbx
    mov     rbx, rdi
    test    rsi, rsi
    jz      .Lrcqw_fail
    mov     rdi, rsi
    call    packet_writer_data
    test    rdx, rdx
    jz      .Lrcqw_ok
    mov     rsi, rax
    mov     rdi, rbx
    call    rt_client_queue
    pop     rbx
    ret
.Lrcqw_ok:
    mov     eax, 1
    pop     rbx
    ret
.Lrcqw_fail:
    xor     eax, eax
    pop     rbx
    ret

# ---------------------------------------------------------------
# runtime_flush_client(rdi=rt, esi=slot) -> eax bytes written, -1 bad slot
# ---------------------------------------------------------------
.global runtime_flush_client
.type runtime_flush_client, @function
runtime_flush_client:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12d, esi
    call    runtime_slot_ptr
    test    rax, rax
    jz      .Lrfc_bad
    mov     r13, rax                # client
    xor     r14d, r14d              # total written
.Lrfc_loop:
    mov     eax, dword ptr [r13 + CL_OUTLEN]
    mov     ecx, dword ptr [r13 + CL_OUTOFF]
    cmp     ecx, eax
    jae     .Lrfc_reset
    sub     eax, ecx                # remaining
    mov     rdx, rax
    mov     rsi, qword ptr [r13 + CL_OUT]
    add     rsi, rcx
    mov     edi, dword ptr [r13 + CL_FD]
    mov     eax, 1                  # write
    syscall
    test    rax, rax
    jg      .Lrfc_wrote
    cmp     rax, EINTR_NEG
    je      .Lrfc_loop
    cmp     rax, EAGAIN_NEG
    je      .Lrfc_after_loop
    mov     dword ptr [r13 + CL_ERR], 1
    jmp     .Lrfc_after_loop
.Lrfc_wrote:
    add     dword ptr [r13 + CL_OUTOFF], eax
    add     r14d, eax
    jmp     .Lrfc_loop
.Lrfc_reset:
    mov     dword ptr [r13 + CL_OUTLEN], 0
    mov     dword ptr [r13 + CL_OUTOFF], 0
.Lrfc_after_loop:
    # drop on error, or on EOF once pending output is drained
    cmp     dword ptr [r13 + CL_ERR], 0
    jne     .Lrfc_drop
    cmp     dword ptr [r13 + CL_EOF], 0
    je      .Lrfc_done
    mov     eax, dword ptr [r13 + CL_OUTLEN]
    cmp     eax, dword ptr [r13 + CL_OUTOFF]
    jne     .Lrfc_done
.Lrfc_drop:
    mov     rdi, rbx
    mov     esi, r12d
    call    runtime_drop_slot
.Lrfc_done:
    mov     eax, r14d
    jmp     .Lrfc_ret
.Lrfc_bad:
    mov     rax, -1
.Lrfc_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# runtime_read_client(rdi=rt, esi=slot) -> eax frames parsed, -1 bad slot
# Reads all available bytes, extracts complete VarInt frames, feeds
# session_handle_frame and queues responses for non-blocking flush.
# ---------------------------------------------------------------
.global runtime_read_client
.type runtime_read_client, @function
runtime_read_client:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24                 # [0]=total, [8]=frame len, [16]=hdr
    mov     rbx, rdi
    mov     r12d, esi
    call    runtime_slot_ptr
    test    rax, rax
    jz      .Lrrc_bad
    mov     r13, rax
    test    dword ptr [r13 + CL_ERR], 1
    jnz     .Lrrc_bad
    mov     r14d, dword ptr [r13 + CL_FRAMES]
    # ---- read all available bytes ----
.Lrrc_read_loop:
    mov     r15d, dword ptr [r13 + CL_INLEN]
    cmp     r15d, dword ptr [r13 + CL_INCAP]
    jae     .Lrrc_parse
    mov     edi, dword ptr [r13 + CL_FD]
    mov     rsi, qword ptr [r13 + CL_IN]
    mov     eax, r15d
    add     rsi, rax
    mov     edx, dword ptr [r13 + CL_INCAP]
    sub     edx, r15d
    xor     eax, eax                # read
    syscall
    test    rax, rax
    jg      .Lrrc_got
    je      .Lrrc_eof
    cmp     rax, EINTR_NEG
    je      .Lrrc_read_loop
    cmp     rax, EAGAIN_NEG
    je      .Lrrc_parse
    mov     dword ptr [r13 + CL_ERR], 1
    jmp     .Lrrc_parse
.Lrrc_got:
    add     dword ptr [r13 + CL_INLEN], eax
    jmp     .Lrrc_read_loop
.Lrrc_eof:
    mov     dword ptr [r13 + CL_EOF], 1
    # ---- extract complete frames ----
.Lrrc_parse:
    mov     r15d, dword ptr [r13 + CL_INLEN]
    test    r15d, r15d
    jz      .Lrrc_done
    mov     rdi, qword ptr [r13 + CL_IN]
    mov     esi, r15d
    cmp     esi, 5
    jbe     .Lrrc_varint_len_ok
    mov     esi, 5
.Lrrc_varint_len_ok:
    call    varint_decode
    mov     dword ptr [rsp + 8], eax   # frameLen
    mov     dword ptr [rsp + 16], edx  # header bytes
    test    edx, edx
    jnz     .Lrrc_have_hdr
    cmp     r15d, 5
    jb      .Lrrc_done              # incomplete VarInt, wait for more
    jmp     .Lrrc_proto_err
.Lrrc_have_hdr:
    test    eax, eax
    jle     .Lrrc_proto_err
    add     eax, edx                # total = hdr + body
    mov     dword ptr [rsp + 0], eax
    cmp     eax, CL_IO_CAP
    ja      .Lrrc_proto_err
    cmp     eax, r15d
    ja      .Lrrc_done              # incomplete body, wait
    # session_handle_frame(sess, inptr, total)
    mov     rdi, qword ptr [r13 + CL_SESS]
    mov     rsi, qword ptr [r13 + CL_IN]
    mov     edx, dword ptr [rsp + 0]
    call    session_handle_frame
    test    rax, rax
    jz      .Lrrc_proto_err
    mov     rdi, r13
    mov     rsi, rax
    call    rt_client_queue_writer
    test    eax, eax
    jz      .Lrrc_proto_err
    inc     dword ptr [r13 + CL_FRAMES]
    inc     r14d
    # consume frame: shift remaining bytes to buffer start
    mov     ecx, dword ptr [rsp + 0]   # total
    mov     r15d, dword ptr [r13 + CL_INLEN]
    sub     r15d, ecx                  # remaining
    test    r15d, r15d
    jz      .Lrrc_shift_done
    mov     rdi, qword ptr [r13 + CL_IN]
    mov     rsi, rdi
    add     rsi, rcx
    mov     ecx, r15d
    cld
    rep     movsb
.Lrrc_shift_done:
    mov     dword ptr [r13 + CL_INLEN], r15d
    jmp     .Lrrc_parse
.Lrrc_proto_err:
    mov     dword ptr [r13 + CL_ERR], 1
.Lrrc_done:
    mov     eax, r14d
    jmp     .Lrrc_ret
.Lrrc_bad:
    mov     rax, -1
.Lrrc_ret:
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------
# runtime_flush_all(rdi=rt) -> eax total bytes written
# ---------------------------------------------------------------
.global runtime_flush_all
.type runtime_flush_all, @function
runtime_flush_all:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    test    rbx, rbx
    jz      .Lrfa_bad
    xor     r12d, r12d              # total
    xor     r13d, r13d              # slot
.Lrfa_loop:
    cmp     r13d, dword ptr [rbx + RT_MAX]
    jae     .Lrfa_done
    mov     rdi, rbx
    mov     esi, r13d
    call    runtime_slot_ptr
    test    rax, rax
    jz      .Lrfa_next
    mov     rdi, rbx
    mov     esi, r13d
    call    runtime_flush_client
    test    eax, eax
    js      .Lrfa_next
    add     r12d, eax
.Lrfa_next:
    inc     r13d
    jmp     .Lrfa_loop
.Lrfa_done:
    mov     eax, r12d
    jmp     .Lrfa_ret
.Lrfa_bad:
    mov     rax, -1
.Lrfa_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# runtime_tick(rdi=rt) -> eax server tick count or -1
# Drives session_tick for each connected client (queueing keepalives),
# then ticks the integrated server (players + world).
# ---------------------------------------------------------------
.global runtime_tick
.type runtime_tick, @function
runtime_tick:
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 8
    mov     rbx, rdi
    test    rbx, rbx
    jz      .Lrtt_bad
    cmp     dword ptr [rbx + RT_CLOSED], 0
    jne     .Lrtt_bad
    xor     r12d, r12d              # slot
.Lrtt_loop:
    cmp     r12d, dword ptr [rbx + RT_MAX]
    jae     .Lrtt_server
    mov     rdi, rbx
    mov     esi, r12d
    call    runtime_slot_ptr
    test    rax, rax
    jz      .Lrtt_next
    mov     r13, rax
    cmp     dword ptr [r13 + CL_ERR], 0
    jne     .Lrtt_next
    mov     rdi, qword ptr [r13 + CL_SESS]
    test    rdi, rdi
    jz      .Lrtt_next
    call    session_tick
    test    rax, rax
    jz      .Lrtt_no_out
    mov     rdi, r13
    mov     rsi, rax
    call    rt_client_queue_writer
    test    eax, eax
    jnz     .Lrtt_no_out
    mov     dword ptr [r13 + CL_ERR], 1
.Lrtt_no_out:
    inc     dword ptr [r13 + CL_TICKS]
.Lrtt_next:
    inc     r12d
    jmp     .Lrtt_loop
.Lrtt_server:
    mov     rdi, qword ptr [rbx + RT_SERVER]
    call    server_tick
    test    eax, eax
    js      .Lrtt_ret
    inc     qword ptr [rbx + RT_TICKS]
    jmp     .Lrtt_ret
.Lrtt_bad:
    mov     rax, -1
.Lrtt_ret:
    add     rsp, 8
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# runtime_service(rdi=rt, esi=timeout_ms) -> eax events, 0 timeout, -1
# poll()s listener and clients; accepts, reads/parses frames and
# flushes queued responses. timeout_ms < 0 means infinite.
# ---------------------------------------------------------------
.global runtime_service
.type runtime_service, @function
runtime_service:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 440                # pollfds[33] @0, slotmap[32] @264, locals
    mov     rbx, rdi
    mov     r12d, esi               # timeout
    test    rbx, rbx
    jz      .Lrvs_bad
    cmp     dword ptr [rbx + RT_CLOSED], 0
    jne     .Lrvs_bad
    # build pollfd list: entry 0 = listener
    mov     eax, dword ptr [rbx + RT_LISTEN]
    mov     dword ptr [rsp + 0], eax
    mov     word ptr [rsp + 4], 1   # POLLIN
    mov     word ptr [rsp + 6], 0
    mov     r13d, 1                 # nfds
    xor     r14d, r14d              # slot
.Lrvs_build:
    cmp     r14d, dword ptr [rbx + RT_MAX]
    jae     .Lrvs_poll
    mov     rdi, rbx
    mov     esi, r14d
    call    runtime_slot_ptr
    test    rax, rax
    jz      .Lrvs_build_next
    cmp     dword ptr [rax + CL_ERR], 0
    jne     .Lrvs_build_next
    mov     rcx, r13
    shl     rcx, 3
    lea     rdi, [rsp + rcx]
    mov     edx, dword ptr [rax + CL_FD]
    mov     dword ptr [rdi + 0], edx
    mov     word ptr [rdi + 4], 1   # POLLIN
    mov     edx, dword ptr [rax + CL_OUTLEN]
    sub     edx, dword ptr [rax + CL_OUTOFF]
    test    edx, edx
    jz      .Lrvs_no_pollout
    or      word ptr [rdi + 4], 4   # POLLOUT
.Lrvs_no_pollout:
    mov     word ptr [rdi + 6], 0
    # slot map index nfds-1
    mov     rax, r13
    dec     rax
    mov     dword ptr [rsp + 264 + rax*4], r14d
    inc     r13d
.Lrvs_build_next:
    inc     r14d
    jmp     .Lrvs_build
.Lrvs_poll:
    mov     eax, 7                  # poll
    lea     rdi, [rsp + 0]
    mov     esi, r13d
    mov     edx, r12d
    syscall
    test    rax, rax
    js      .Lrvs_poll_err
    jz      .Lrvs_timeout
    mov     r15d, 0                 # event count
    # listener
    test    word ptr [rsp + 6], 1
    jz      .Lrvs_clients
    inc     r15d
    mov     rdi, rbx
    call    runtime_accept
    test    eax, eax
    jle     .Lrvs_clients
    add     r15d, eax
.Lrvs_clients:
    mov     ebp, 1                  # poll index
.Lrvs_client_loop:
    cmp     ebp, r13d
    jae     .Lrvs_done
    mov     rax, rbp
    shl     rax, 3
    movzx   ecx, word ptr [rsp + rax + 6]
    test    ecx, ecx
    jz      .Lrvs_client_next
    inc     r15d
    # recover slot index from map
    mov     rdx, rbp
    dec     rdx
    mov     r12d, dword ptr [rsp + 264 + rdx*4]  # reuse r12d now (timeout no longer needed)
    # error/nval -> mark error
    test    ecx, 0x20
    jnz     .Lrvs_mark_err
    test    ecx, 0x08
    jz      .Lrvs_no_err
.Lrvs_mark_err:
    mov     rdi, rbx
    mov     esi, r12d
    call    runtime_slot_ptr
    test    rax, rax
    jz      .Lrvs_client_next
    mov     dword ptr [rax + CL_ERR], 1
.Lrvs_no_err:
    # POLLIN or POLLHUP -> read/parse
    mov     eax, ecx
    and     eax, 0x11               # POLLIN|POLLHUP
    jz      .Lrvs_flush
    mov     rdi, rbx
    mov     esi, r12d
    call    runtime_read_client
.Lrvs_flush:
    # flush always; also drops EOF/error clients
    mov     rdi, rbx
    mov     esi, r12d
    call    runtime_flush_client
.Lrvs_client_next:
    inc     ebp
    jmp     .Lrvs_client_loop
.Lrvs_done:
    mov     eax, r15d
    jmp     .Lrvs_ret
.Lrvs_timeout:
    xor     eax, eax
    jmp     .Lrvs_ret
.Lrvs_poll_err:
    cmp     rax, EINTR_NEG
    je      .Lrvs_timeout
    mov     rax, -1
    jmp     .Lrvs_ret
.Lrvs_bad:
    mov     rax, -1
.Lrvs_ret:
    add     rsp, 440
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------
# runtime_step(rdi=rt, esi=timeout_ms) -> eax server tick count or -1
# One event-loop iteration: poll/service I/O, tick sessions+server,
# then flush all queued output.
# ---------------------------------------------------------------
.global runtime_step
.type runtime_step, @function
runtime_step:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    test    rbx, rbx
    jz      .Lrst_bad
    call    runtime_service
    test    eax, eax
    js      .Lrst_bad
    mov     rdi, rbx
    call    runtime_tick
    mov     r12d, eax
    mov     rdi, rbx
    call    runtime_flush_all
    test    r12d, r12d
    js      .Lrst_bad
    mov     eax, r12d
    jmp     .Lrst_ret
.Lrst_bad:
    mov     rax, -1
.Lrst_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# runtime_run_steps(rdi=rt, esi=steps, edx=timeout_ms) -> eax last tick/-1
# ---------------------------------------------------------------
.global runtime_run_steps
.type runtime_run_steps, @function
runtime_run_steps:
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12d, esi               # steps remaining
    mov     r13d, edx               # timeout ms
    xor     r14d, r14d              # last ticks
    test    rbx, rbx
    jz      .Lrrs_bad
    test    r12d, r12d
    js      .Lrrs_bad
.Lrrs_loop:
    test    r12d, r12d
    jz      .Lrrs_done
    mov     rdi, rbx
    mov     esi, r13d
    call    runtime_step
    test    eax, eax
    js      .Lrrs_bad
    mov     r14d, eax
    dec     r12d
    jmp     .Lrrs_loop
.Lrrs_done:
    mov     eax, r14d
    jmp     .Lrrs_ret
.Lrrs_bad:
    mov     rax, -1
.Lrrs_ret:
    add     rsp, 8
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# accessors
# ---------------------------------------------------------------
.global runtime_port
.type runtime_port, @function
runtime_port:
    test    rdi, rdi
    jz      .Lrtp_bad
    mov     eax, dword ptr [rdi + RT_PORT]
    ret
.Lrtp_bad:
    mov     rax, -1
    ret

.global runtime_clients_active
.type runtime_clients_active, @function
runtime_clients_active:
    test    rdi, rdi
    jz      .Lrtca_bad
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    xor     r12d, r12d              # count
    xor     r13d, r13d              # slot
.Lrtca_loop:
    cmp     r13d, dword ptr [rbx + RT_MAX]
    jae     .Lrtca_done
    mov     rdi, rbx
    mov     esi, r13d
    call    runtime_slot_ptr
    test    rax, rax
    jz      .Lrtca_next
    inc     r12d
.Lrtca_next:
    inc     r13d
    jmp     .Lrtca_loop
.Lrtca_done:
    mov     eax, r12d
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lrtca_bad:
    mov     rax, -1
    ret

.global runtime_slot_of_fd
.type runtime_slot_of_fd, @function
runtime_slot_of_fd:
    test    rdi, rdi
    jz      .Lrtsof_bad
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi               # fd
    xor     r13d, r13d
.Lrtsof_loop:
    cmp     r13d, dword ptr [rbx + RT_MAX]
    jae     .Lrtsof_bad_pop
    mov     rdi, rbx
    mov     esi, r13d
    call    runtime_slot_ptr
    test    rax, rax
    jz      .Lrtsof_next
    cmp     dword ptr [rax + CL_FD], r12d
    je      .Lrtsof_found
.Lrtsof_next:
    inc     r13d
    jmp     .Lrtsof_loop
.Lrtsof_found:
    mov     eax, r13d
    jmp     .Lrtsof_ret
.Lrtsof_bad_pop:
    mov     rax, -1
.Lrtsof_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lrtsof_bad:
    mov     rax, -1
    ret

.global runtime_client_fd
.type runtime_client_fd, @function
runtime_client_fd:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    call    runtime_slot_ptr
    test    rax, rax
    jz      .Lrtcf_bad
    mov     eax, dword ptr [rax + CL_FD]
    jmp     .Lrtcf_ret
.Lrtcf_bad:
    mov     rax, -1
.Lrtcf_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global runtime_client_state
.type runtime_client_state, @function
runtime_client_state:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    call    runtime_slot_ptr
    test    rax, rax
    jz      .Lrtcs_bad
    mov     rdi, qword ptr [rax + CL_SESS]
    test    rdi, rdi
    jz      .Lrtcs_bad
    call    session_state
    jmp     .Lrtcs_ret
.Lrtcs_bad:
    mov     rax, -1
.Lrtcs_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global runtime_client_frames
.type runtime_client_frames, @function
runtime_client_frames:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    call    runtime_slot_ptr
    test    rax, rax
    jz      .Lrtcfr_bad
    mov     eax, dword ptr [rax + CL_FRAMES]
    jmp     .Lrtcfr_ret
.Lrtcfr_bad:
    mov     rax, -1
.Lrtcfr_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global runtime_client_pending
.type runtime_client_pending, @function
runtime_client_pending:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    call    runtime_slot_ptr
    test    rax, rax
    jz      .Lrtcp_bad
    mov     ecx, dword ptr [rax + CL_OUTLEN]
    sub     ecx, dword ptr [rax + CL_OUTOFF]
    mov     eax, ecx
    jmp     .Lrtcp_ret
.Lrtcp_bad:
    mov     rax, -1
.Lrtcp_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global runtime_client_session
.type runtime_client_session, @function
runtime_client_session:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    call    runtime_slot_ptr
    test    rax, rax
    jz      .Lrtcse_bad
    mov     rax, qword ptr [rax + CL_SESS]
    jmp     .Lrtcse_ret
.Lrtcse_bad:
    xor     eax, eax
.Lrtcse_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
