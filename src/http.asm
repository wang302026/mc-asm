.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 14 - Minimal HTTP telemetry endpoint for the dedicated server
#
# Syscall-only TCP server exposing a single JSON document:
#   GET /telemetry  ->  200 OK application/json
#   {"tick":N,"players":N,"chunks":N,"dayTime":N,"motd":"..."}
# Any request line receives the same document (no routing table needed for a
# one-endpoint diagnostic server); the server closes the connection after
# writing the response.  Logging and TLS are intentionally out of scope.
#
# API:
#   http_telemetry_json(rdi=server, rsi=outBuf, edx=cap) -> rax jsonLen
#   http_handle_client(rdi=server, esi=fd) -> eax 0 ok, <0 error
#   http_serve(rdi=server, esi=port, edx=maxRequests) -> eax served count
#       or negative errno (port 0 binds an ephemeral port; maxRequests 0
#       is treated as 1, so callers never block forever by accident)
# ---------------------------------------------------------------------------

.section .rodata
ht_hdr_a: .asciz "HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: "
ht_hdr_b: .asciz "\r\nConnection: close\r\n\r\n"
ht_j_tick: .asciz "{\"tick\":"
ht_j_players: .asciz ",\"players\":"
ht_j_chunks: .asciz ",\"chunks\":"
ht_j_time: .asciz ",\"dayTime\":"
ht_j_motd: .asciz ",\"motd\":\""
ht_j_end: .asciz "\"}"
ht_default_motd: .asciz "A Minecraft Server"

.section .text

# ---------------------------------------------------------------
# http_telemetry_json(rdi=server, rsi=outBuf, edx=cap) -> rax len
# ---------------------------------------------------------------
.global http_telemetry_json
.type http_telemetry_json, @function
http_telemetry_json:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 32
    mov     rbx, rdi               # server
    mov     r12, rsi               # out
    mov     r13d, edx              # cap
    test    rbx, rbx
    jz      .Lhtj_zero
    test    r12, r12
    jz      .Lhtj_zero
    mov     rdi, rsp
    mov     rsi, r12
    mov     edx, r13d
    call    cmd_out_init
    mov     rdi, rsp
    lea     rsi, [rip + ht_j_tick]
    call    cmd_out_cstr
    mov     rdi, rbx
    call    server_tick_count
    mov     esi, eax
    mov     rdi, rsp
    call    cmd_out_i32
    mov     rdi, rsp
    lea     rsi, [rip + ht_j_players]
    call    cmd_out_cstr
    mov     rdi, rbx
    call    server_player_count
    mov     esi, eax
    mov     rdi, rsp
    call    cmd_out_i32
    mov     rdi, rsp
    lea     rsi, [rip + ht_j_chunks]
    call    cmd_out_cstr
    mov     rdi, rbx
    call    server_get_world
    mov     rdi, rax
    call    world_chunk_count
    mov     esi, eax
    mov     rdi, rsp
    call    cmd_out_i32
    mov     rdi, rsp
    lea     rsi, [rip + ht_j_time]
    call    cmd_out_cstr
    mov     rdi, rbx
    call    server_get_world
    mov     rdi, rax
    call    world_day_time
    mov     rsi, rax
    mov     rdi, rsp
    call    cmd_out_i64
    mov     rdi, rsp
    lea     rsi, [rip + ht_j_motd]
    call    cmd_out_cstr
    mov     rdi, rbx
    call    server_get_motd
    test    rax, rax
    jnz     .Lhtj_motd
    lea     rax, [rip + ht_default_motd]
.Lhtj_motd:
    mov     rdi, rsp
    mov     rsi, rax
    call    cmd_out_cstr
    mov     rdi, rsp
    lea     rsi, [rip + ht_j_end]
    call    cmd_out_cstr
    mov     rax, qword ptr [rsp + 16]
    jmp     .Lhtj_ret
.Lhtj_zero:
    xor     eax, eax
.Lhtj_ret:
    add     rsp, 32
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# http_u32_dec(rdi=value, rsi=dst) -> rax digits written
# ---------------------------------------------------------------
.type http_u32_dec, @function
http_u32_dec:
    sub     rsp, 32
    mov     eax, edi
    lea     r8, [rsp + 31]
    mov     r9, r8
    mov     ecx, 10
    test    eax, eax
    jnz     .Lhud_loop
    mov     byte ptr [r8], '0'
    dec     r8
    jmp     .Lhud_copy
.Lhud_loop:
    xor     edx, edx
    div     ecx
    add     dl, '0'
    mov     byte ptr [r8], dl
    dec     r8
    test    eax, eax
    jnz     .Lhud_loop
.Lhud_copy:
    inc     r8
    mov     rax, r9
    sub     rax, r8
    inc     rax                    # digit count
    mov     r10, rax
    xor     ecx, ecx
.Lhud_copy_loop:
    cmp     rcx, r10
    jae     .Lhud_done
    mov     dl, byte ptr [r8 + rcx]
    mov     byte ptr [rsi + rcx], dl
    inc     rcx
    jmp     .Lhud_copy_loop
.Lhud_done:
    mov     rax, r10
    add     rsp, 32
    ret

# ---------------------------------------------------------------
# http_build_response(rdi=json, rsi=jsonLen, rdx=outBuf, ecx=cap) -> rax len or 0
# ---------------------------------------------------------------
.type http_build_response, @function
http_build_response:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi               # json
    mov     r12, rsi               # json len
    mov     r13, rdx               # out
    mov     r14d, ecx              # cap
    mov     r15d, 0                # out pos
    # header part A
    lea     rdi, [rip + ht_hdr_a]
    call    rt_strlen
    mov     rcx, rax
    mov     rax, r15
    add     rax, rcx
    cmp     rax, r14
    ja      .Lhbr_fail
    mov     rdi, r13
    add     rdi, r15
    lea     rsi, [rip + ht_hdr_a]
    mov     rdx, rcx
    push    rcx
    call    rt_memcpy
    pop     rcx
    add     r15, rcx
    # decimal length
    mov     edi, r12d
    lea     rsi, [r13 + r15]
    call    http_u32_dec
    add     r15, rax
    # header part B
    lea     rdi, [rip + ht_hdr_b]
    call    rt_strlen
    mov     rcx, rax
    mov     rax, r15
    add     rax, rcx
    cmp     rax, r14
    ja      .Lhbr_fail
    mov     rdi, r13
    add     rdi, r15
    lea     rsi, [rip + ht_hdr_b]
    mov     rdx, rcx
    push    rcx
    call    rt_memcpy
    pop     rcx
    add     r15, rcx
    # body
    mov     rax, r15
    add     rax, r12
    cmp     rax, r14
    ja      .Lhbr_fail
    mov     rdi, r13
    add     rdi, r15
    mov     rsi, rbx
    mov     rdx, r12
    call    rt_memcpy
    add     r15, r12
    mov     rax, r15
    jmp     .Lhbr_ret
.Lhbr_fail:
    xor     eax, eax
.Lhbr_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# http_write_all(rdi=fd, rsi=buf, rdx=len) -> rax written or -errno
# ---------------------------------------------------------------
.type http_write_all, @function
http_write_all:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
.Lhwa_loop:
    test    r13, r13
    jz      .Lhwa_ok
    mov     rax, 1                 # write
    mov     rdi, rbx
    mov     rsi, r12
    mov     rdx, r13
    syscall
    test    rax, rax
    js      .Lhwa_err
    add     r12, rax
    sub     r13, rax
    jmp     .Lhwa_loop
.Lhwa_ok:
    xor     eax, eax
    jmp     .Lhwa_ret
.Lhwa_err:
    # rax already negative errno
.Lhwa_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# http_handle_client(rdi=server, esi=fd) -> eax 0 ok, <0 error
# stack: 0..1023 request, 1024..2559 json (1536), 2560..4095 response (1536)
# ---------------------------------------------------------------
.global http_handle_client
.type http_handle_client, @function
http_handle_client:
    push    rbx
    push    r12
    sub     rsp, 4112
    mov     rbx, rdi               # server
    mov     dword ptr [rsp + 4096], esi
    test    rbx, rbx
    jz      .Lhhc_e1
    test    esi, esi
    js      .Lhhc_e1
    mov     rax, 0                 # read
    mov     rdi, rsi
    lea     rsi, [rsp + 0]
    mov     edx, 1023
    syscall
    test    rax, rax
    jle     .Lhhc_e2
    mov     byte ptr [rsp + rax], 0
    mov     rdi, rbx
    lea     rsi, [rsp + 1024]
    mov     edx, 1536
    call    http_telemetry_json
    test    rax, rax
    jz      .Lhhc_e3
    mov     rsi, rax               # json len
    lea     rdi, [rsp + 1024]      # json
    lea     rdx, [rsp + 2560]      # response
    mov     ecx, 1536
    call    http_build_response
    test    rax, rax
    jz      .Lhhc_e3
    mov     rdx, rax               # response len
    lea     rsi, [rsp + 2560]
    mov     edi, dword ptr [rsp + 4096]
    call    http_write_all
    test    rax, rax
    js      .Lhhc_ret
    xor     eax, eax
    jmp     .Lhhc_ret
.Lhhc_e1:
    mov     eax, -1
    jmp     .Lhhc_ret
.Lhhc_e2:
    mov     eax, -2
    jmp     .Lhhc_ret
.Lhhc_e3:
    mov     eax, -3
.Lhhc_ret:
    add     rsp, 4112
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# http_serve(rdi=server, esi=port, edx=maxRequests) -> eax served count / -errno
# stack: 0 sockaddr(16), 16 int one, 20 listenfd, 24 maxreq, 28 count, 32 cfd
# ---------------------------------------------------------------
.global http_serve
.type http_serve, @function
http_serve:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 64
    mov     rbx, rdi               # server
    mov     r12d, esi              # port
    mov     r13d, edx              # max requests
    test    rbx, rbx
    jz      .Lhsv_einval
    mov     dword ptr [rsp + 24], r13d
    cmp     dword ptr [rsp + 24], 0
    jne     .Lhsv_max_ok
    mov     dword ptr [rsp + 24], 1
.Lhsv_max_ok:
    # socket(AF_INET=2, SOCK_STREAM=1, 0)
    mov     eax, 41
    mov     edi, 2
    mov     esi, 1
    xor     edx, edx
    syscall
    test    rax, rax
    js      .Lhsv_ret
    mov     dword ptr [rsp + 20], eax
    # setsockopt(fd, SOL_SOCKET=1, SO_REUSEADDR=2, &one, 4)
    mov     dword ptr [rsp + 16], 1
    mov     eax, 54
    mov     edi, dword ptr [rsp + 20]
    mov     esi, 1
    mov     edx, 2
    lea     r10, [rsp + 16]
    mov     r8d, 4
    syscall
    # sockaddr_in
    lea     rdi, [rsp + 0]
    xor     esi, esi
    mov     edx, 16
    call    rt_memset
    mov     word ptr [rsp + 0], 2
    mov     eax, r12d
    rol     ax, 8
    mov     word ptr [rsp + 2], ax
    mov     dword ptr [rsp + 4], 0
    # bind
    mov     eax, 49
    mov     edi, dword ptr [rsp + 20]
    lea     rsi, [rsp + 0]
    mov     edx, 16
    syscall
    test    rax, rax
    js      .Lhsv_bind_err
    # listen(fd, 8)
    mov     eax, 50
    mov     edi, dword ptr [rsp + 20]
    mov     esi, 8
    syscall
    test    rax, rax
    js      .Lhsv_bind_err
    mov     dword ptr [rsp + 28], 0
.Lhsv_loop:
    mov     eax, dword ptr [rsp + 28]
    cmp     eax, dword ptr [rsp + 24]
    jae     .Lhsv_done
    # accept(fd, NULL, NULL)
    mov     eax, 43
    mov     edi, dword ptr [rsp + 20]
    xor     esi, esi
    xor     edx, edx
    syscall
    test    rax, rax
    js      .Lhsv_accept_err
    mov     dword ptr [rsp + 32], eax
    mov     rdi, rbx
    mov     esi, eax
    call    http_handle_client
    # close(cfd)
    mov     eax, 3
    mov     edi, dword ptr [rsp + 32]
    syscall
    inc     dword ptr [rsp + 28]
    jmp     .Lhsv_loop
.Lhsv_done:
    mov     eax, 3
    mov     edi, dword ptr [rsp + 20]
    syscall
    mov     eax, dword ptr [rsp + 28]
    jmp     .Lhsv_ret
.Lhsv_bind_err:
    mov     r13, rax
    mov     eax, 3
    mov     edi, dword ptr [rsp + 20]
    syscall
    mov     rax, r13
    jmp     .Lhsv_ret
.Lhsv_accept_err:
    mov     r13, rax
    mov     eax, 3
    mov     edi, dword ptr [rsp + 20]
    syscall
    mov     eax, dword ptr [rsp + 28]
    test    eax, eax
    jnz     .Lhsv_ret
    mov     rax, r13
    jmp     .Lhsv_ret
.Lhsv_einval:
    mov     eax, -22
.Lhsv_ret:
    add     rsp, 64
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
