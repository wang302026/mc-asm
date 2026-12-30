.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 52 - real TCP client link for the multiplayer menu
#
# `menu_net_ping(host, port, result)` opens a non-blocking IPv4 TCP socket
# with poll(2) timeouts, sends a genuine Minecraft 1.21+ (protocol 777)
# handshake (next state = 1 status) followed by a status request, reads the
# length-prefixed response frame and extracts `players.online` / `players.max`
# from the JSON payload.  Numeric IPv4 literals and "localhost" are accepted;
# full DNS resolution and the login/configuration/play state machine are not
# part of this slice.
# ---------------------------------------------------------------------------

.equ MN_BUF, 0
.equ MN_POLLFD, 1024
.equ MN_ADDR, 1032
.equ MN_ERR, 1048
.equ MN_LEN, 1052
.equ MN_TMP_BYTE, 1056
.equ MN_HOSTLEN, 1060
.equ MN_FRAME_LEN, 1064
.equ MN_WRITE_LEN, 1068
.equ MN_JSON_PTR, 1072
.equ MN_JSON_LEN, 1080
.equ MN_TOTAL, 1120

.section .rodata
mn_localhost: .asciz "localhost"
mn_key_online: .asciz "\"online\":"
mn_key_max: .asciz "\"max\":"

.section .text

# ---------------------------------------------------------------------------
# menu_net_parse_ipv4(rdi=host_cstr, rsi=out4) -> eax 0 ok / -1 bad
# Accepts "localhost" or four decimal octets 0..255 separated by dots.
# ---------------------------------------------------------------------------
.global menu_net_parse_ipv4
.type menu_net_parse_ipv4, @function
menu_net_parse_ipv4:
    lea     rdx, [rip + mn_localhost]
    xor     ecx, ecx
.Lmn_ip_lh:
    mov     al, byte ptr [rdi + rcx]
    cmp     al, byte ptr [rdx + rcx]
    jne     .Lmn_ip_num
    inc     rcx
    cmp     rcx, 10
    jl      .Lmn_ip_lh
    mov     byte ptr [rsi], 127
    mov     byte ptr [rsi + 1], 0
    mov     byte ptr [rsi + 2], 0
    mov     byte ptr [rsi + 3], 1
    xor     eax, eax
    ret
.Lmn_ip_num:
    mov     rdx, rdi
    xor     r8d, r8d                 # octet index
    xor     r9d, r9d                 # accumulator
    xor     r10d, r10d               # digits in octet
.Lmn_ip_ch:
    movzx   eax, byte ptr [rdx]
    test    al, al
    jz      .Lmn_ip_end
    cmp     al, '.'
    je      .Lmn_ip_dot
    sub     eax, 48
    cmp     eax, 9
    ja      .Lmn_ip_bad
    imul    r9d, r9d, 10
    add     r9d, eax
    inc     r10d
    cmp     r10d, 3
    ja      .Lmn_ip_bad
    cmp     r9d, 255
    ja      .Lmn_ip_bad
    inc     rdx
    jmp     .Lmn_ip_ch
.Lmn_ip_dot:
    test    r10d, r10d
    jz      .Lmn_ip_bad
    cmp     r8d, 3
    jae     .Lmn_ip_bad
    mov     byte ptr [rsi + r8], r9b
    inc     r8d
    xor     r9d, r9d
    xor     r10d, r10d
    inc     rdx
    jmp     .Lmn_ip_ch
.Lmn_ip_end:
    test    r10d, r10d
    jz      .Lmn_ip_bad
    cmp     r8d, 3
    jne     .Lmn_ip_bad
    mov     byte ptr [rsi + r8], r9b
    xor     eax, eax
    ret
.Lmn_ip_bad:
    mov     eax, -1
    ret

# ---------------------------------------------------------------------------
# menu_net_json_int(rdi=json, esi=len, rdx=key_cstr) -> eax value or -1
# Finds `key` (including its trailing colon) and parses the following integer.
# ---------------------------------------------------------------------------
.global menu_net_json_int
.type menu_net_json_int, @function
menu_net_json_int:
    xor     r8d, r8d
.Lmn_ji_klen:
    cmp     byte ptr [rdx + r8], 0
    je      .Lmn_ji_kdone
    inc     r8
    jmp     .Lmn_ji_klen
.Lmn_ji_kdone:
    cmp     r8d, esi
    ja      .Lmn_ji_fail
    mov     r10d, esi
    sub     r10d, r8d                # last valid start index
    xor     r9d, r9d
.Lmn_ji_outer:
    cmp     r9d, r10d
    jg      .Lmn_ji_fail
    lea     rcx, [rdi + r9]
    xor     r11d, r11d
.Lmn_ji_inner:
    cmp     r11d, r8d
    jae     .Lmn_ji_match
    mov     al, byte ptr [rcx + r11]
    cmp     al, byte ptr [rdx + r11]
    jne     .Lmn_ji_next
    inc     r11d
    jmp     .Lmn_ji_inner
.Lmn_ji_next:
    inc     r9d
    jmp     .Lmn_ji_outer
.Lmn_ji_match:
    mov     r11d, r9d
    add     r11d, r8d                # p = start + keylen
.Lmn_ji_skip:
    cmp     r11d, esi
    jae     .Lmn_ji_fail
    movzx   eax, byte ptr [rdi + r11]
    cmp     al, 32
    je      .Lmn_ji_skip1
    cmp     al, 9
    jne     .Lmn_ji_digits
.Lmn_ji_skip1:
    inc     r11d
    jmp     .Lmn_ji_skip
.Lmn_ji_digits:
    xor     r9d, r9d                 # value
    xor     r8d, r8d                 # digit count
.Lmn_ji_digloop:
    cmp     r11d, esi
    jae     .Lmn_ji_digdone
    movzx   edx, byte ptr [rdi + r11]
    sub     edx, 48
    cmp     edx, 9
    ja      .Lmn_ji_digdone
    imul    r9d, r9d, 10
    add     r9d, edx
    inc     r8d
    inc     r11d
    jmp     .Lmn_ji_digloop
.Lmn_ji_digdone:
    test    r8d, r8d
    jz      .Lmn_ji_fail
    mov     eax, r9d
    ret
.Lmn_ji_fail:
    mov     eax, -1
    ret

# ---------------------------------------------------------------------------
# mn_wait_fd(edi=fd, esi=events) -> eax 0 ready / -1 error|timeout
# poll(2) with a 2000 ms timeout.
# ---------------------------------------------------------------------------
.type mn_wait_fd, @function
mn_wait_fd:
    sub     rsp, 24
    mov     dword ptr [rsp], edi
    mov     word ptr [rsp + 4], si
    mov     word ptr [rsp + 6], 0
    mov     dword ptr [rsp + 8], esi
    mov     eax, 7                   # SYS_poll
    mov     rdi, rsp
    mov     esi, 1
    mov     edx, 2000
    syscall
    test    rax, rax
    jle     .Lmn_wf_fail
    movzx   eax, word ptr [rsp + 6]
    mov     ecx, dword ptr [rsp + 8]
    test    eax, ecx
    jz      .Lmn_wf_fail
    test    eax, 0x28                # POLLERR|POLLNVAL
    jnz     .Lmn_wf_fail
    cmp     ecx, 4                   # POLLOUT: also reject POLLHUP
    jne     .Lmn_wf_ok
    test    eax, 0x10
    jnz     .Lmn_wf_fail
.Lmn_wf_ok:
    xor     eax, eax
    add     rsp, 24
    ret
.Lmn_wf_fail:
    mov     eax, -1
    add     rsp, 24
    ret

# ---------------------------------------------------------------------------
# mn_write_all(edi=fd, rsi=buf, rdx=len) -> eax 0/-1
# ---------------------------------------------------------------------------
.type mn_write_all, @function
mn_write_all:
    push    rbx
    push    r12
    push    r13
    mov     ebx, edi
    mov     r12, rsi
    mov     r13, rdx
.Lmn_wa_loop:
    test    r13, r13
    jz      .Lmn_wa_ok
    mov     edi, ebx
    mov     esi, 4                   # POLLOUT
    call    mn_wait_fd
    test    eax, eax
    jnz     .Lmn_wa_fail
    mov     eax, 1                   # SYS_write
    mov     edi, ebx
    mov     rsi, r12
    mov     rdx, r13
    syscall
    test    rax, rax
    jg      .Lmn_wa_adv
    cmp     rax, -11                 # EAGAIN
    je      .Lmn_wa_loop
    jmp     .Lmn_wa_fail
.Lmn_wa_adv:
    add     r12, rax
    sub     r13, rax
    jmp     .Lmn_wa_loop
.Lmn_wa_ok:
    xor     eax, eax
    jmp     .Lmn_wa_ret
.Lmn_wa_fail:
    mov     eax, -1
.Lmn_wa_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# mn_read_exact(edi=fd, rsi=buf, rdx=len) -> eax 0/-1
# ---------------------------------------------------------------------------
.type mn_read_exact, @function
mn_read_exact:
    push    rbx
    push    r12
    push    r13
    mov     ebx, edi
    mov     r12, rsi
    mov     r13, rdx
.Lmn_re_loop:
    test    r13, r13
    jz      .Lmn_re_ok
    mov     edi, ebx
    mov     esi, 1                   # POLLIN
    call    mn_wait_fd
    test    eax, eax
    jnz     .Lmn_re_fail
    xor     eax, eax                 # SYS_read
    mov     edi, ebx
    mov     rsi, r12
    mov     rdx, r13
    syscall
    test    rax, rax
    jg      .Lmn_re_adv
    cmp     rax, -11
    je      .Lmn_re_loop
    jmp     .Lmn_re_fail
.Lmn_re_adv:
    add     r12, rax
    sub     r13, rax
    jmp     .Lmn_re_loop
.Lmn_re_ok:
    xor     eax, eax
    jmp     .Lmn_re_ret
.Lmn_re_fail:
    mov     eax, -1
.Lmn_re_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# menu_net_ping(rdi=host_cstr, esi=port, rdx=result24) -> eax 0 ok / -1 fail
# result24: +0 status(0/1), +4 online, +8 max, +12 json_len, +16 frame_len
# ---------------------------------------------------------------------------
.global menu_net_ping
.type menu_net_ping, @function
menu_net_ping:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, MN_TOTAL
    mov     r12, rdi                 # host
    mov     r13d, esi                # port
    mov     r14, rdx                 # result
    test    r14, r14
    jz      .Lmn_fail_early
    mov     qword ptr [r14], 0
    mov     qword ptr [r14 + 8], 0
    mov     qword ptr [r14 + 16], 0
    lea     rsi, [rsp + MN_ADDR + 4]
    mov     rdi, r12
    call    menu_net_parse_ipv4
    test    eax, eax
    jnz     .Lmn_fail_early
    mov     word ptr [rsp + MN_ADDR], 2
    mov     eax, r13d
    rol     ax, 8
    mov     word ptr [rsp + MN_ADDR + 2], ax
    mov     qword ptr [rsp + MN_ADDR + 8], 0
    # socket(AF_INET, SOCK_STREAM, 0)
    mov     eax, 41
    mov     edi, 2
    mov     esi, 1
    xor     edx, edx
    syscall
    test    rax, rax
    js      .Lmn_fail_early
    mov     ebx, eax
    # fcntl(fd, F_GETFL)
    mov     eax, 72
    mov     edi, ebx
    mov     esi, 3
    syscall
    test    rax, rax
    js      .Lmn_fail_close
    or      eax, 0x800
    mov     edx, eax
    # fcntl(fd, F_SETFL, flags|O_NONBLOCK)
    mov     eax, 72
    mov     edi, ebx
    mov     esi, 4
    syscall
    test    rax, rax
    js      .Lmn_fail_close
    # connect
    mov     eax, 42
    mov     edi, ebx
    lea     rsi, [rsp + MN_ADDR]
    mov     edx, 16
    syscall
    test    rax, rax
    jz      .Lmn_connected
    cmp     rax, -115                # EINPROGRESS
    jne     .Lmn_fail_close
    mov     dword ptr [rsp + MN_POLLFD], ebx
    mov     word ptr [rsp + MN_POLLFD + 4], 4
    mov     word ptr [rsp + MN_POLLFD + 6], 0
    mov     eax, 7                   # SYS_poll
    lea     rdi, [rsp + MN_POLLFD]
    mov     esi, 1
    mov     edx, 2000
    syscall
    test    rax, rax
    jle     .Lmn_fail_close
    movzx   eax, word ptr [rsp + MN_POLLFD + 6]
    test    eax, 4
    jz      .Lmn_fail_close
    test    eax, 0x38
    jnz     .Lmn_fail_close
    mov     dword ptr [rsp + MN_LEN], 4
    mov     dword ptr [rsp + MN_ERR], 0
    mov     eax, 55                  # SYS_getsockopt
    mov     edi, ebx
    mov     esi, 1                   # SOL_SOCKET
    mov     edx, 4                   # SO_ERROR
    lea     r10, [rsp + MN_ERR]
    lea     r8, [rsp + MN_LEN]
    syscall
    test    rax, rax
    js      .Lmn_fail_close
    cmp     dword ptr [rsp + MN_ERR], 0
    jne     .Lmn_fail_close
.Lmn_connected:
    # ---- build handshake frame (payload starts at BUF+2, 2-byte varint) ----
    mov     byte ptr [rsp + MN_BUF], 0
    mov     byte ptr [rsp + MN_BUF + 1], 0
    mov     r15d, 2
    mov     byte ptr [rsp + r15], 0          # packet id 0
    inc     r15
    mov     byte ptr [rsp + r15], 0x89       # protocol 777 = 0x89 0x06
    inc     r15
    mov     byte ptr [rsp + r15], 0x06
    inc     r15
    mov     rdi, r12
    call    rt_strlen
    cmp     rax, 255
    ja      .Lmn_fail_close
    mov     qword ptr [rsp + MN_HOSTLEN], rax
    cmp     rax, 127
    jb      .Lmn_host_one
    mov     edx, eax
    and     edx, 0x7f
    or      edx, 0x80
    mov     byte ptr [rsp + r15], dl
    inc     r15
    mov     edx, eax
    shr     edx, 7
    mov     byte ptr [rsp + r15], dl
    inc     r15
    jmp     .Lmn_host_copy
.Lmn_host_one:
    mov     byte ptr [rsp + r15], al
    inc     r15
.Lmn_host_copy:
    mov     rcx, qword ptr [rsp + MN_HOSTLEN]
    xor     edx, edx
.Lmn_host_cp:
    cmp     rdx, rcx
    jae     .Lmn_host_done
    mov     al, byte ptr [r12 + rdx]
    mov     byte ptr [rsp + r15], al
    inc     r15
    inc     rdx
    jmp     .Lmn_host_cp
.Lmn_host_done:
    mov     eax, r13d
    rol     ax, 8
    mov     word ptr [rsp + r15], ax
    add     r15, 2
    mov     byte ptr [rsp + r15], 1
    inc     r15
    # backfill 2-byte payload length varint
    mov     edx, r15d
    sub     edx, 2
    mov     eax, edx
    and     eax, 0x7f
    or      eax, 0x80
    mov     byte ptr [rsp + MN_BUF], al
    mov     eax, edx
    shr     eax, 7
    mov     byte ptr [rsp + MN_BUF + 1], al
    # status request (length 1, packet id 0)
    mov     byte ptr [rsp + r15], 1
    inc     r15
    mov     byte ptr [rsp + r15], 0
    inc     r15
    mov     edi, ebx
    lea     rsi, [rsp + MN_BUF]
    mov     rdx, r15
    call    mn_write_all
    test    eax, eax
    jnz     .Lmn_fail_close
    # ---- read response frame length varint ----
    xor     r12d, r12d               # value
    xor     r13d, r13d               # shift
.Lmn_rdlen:
    mov     edi, ebx
    lea     rsi, [rsp + MN_TMP_BYTE]
    mov     edx, 1
    call    mn_read_exact
    test    eax, eax
    jnz     .Lmn_fail_close
    movzx   eax, byte ptr [rsp + MN_TMP_BYTE]
    mov     edx, eax
    and     edx, 0x7f
    mov     ecx, r13d
    shl     edx, cl
    or      r12d, edx
    test    al, 0x80
    jz      .Lmn_rdlen_done
    add     r13d, 7
    cmp     r13d, 35
    jae     .Lmn_fail_close
    jmp     .Lmn_rdlen
.Lmn_rdlen_done:
    test    r12d, r12d
    jle     .Lmn_fail_close
    cmp     r12d, 8192
    ja      .Lmn_fail_close
    mov     edi, ebx
    lea     rsi, [rsp + MN_BUF]
    mov     edx, r12d
    call    mn_read_exact
    test    eax, eax
    jnz     .Lmn_fail_close
    mov     dword ptr [rsp + MN_FRAME_LEN], r12d
    # ---- parse packet id varint (must be 0) ----
    xor     r15d, r15d
    xor     r13d, r13d
    xor     r8d, r8d
.Lmn_pid:
    cmp     r15d, r12d
    jae     .Lmn_fail_close
    movzx   eax, byte ptr [rsp + r15]
    inc     r15d
    mov     edx, eax
    and     edx, 0x7f
    mov     ecx, r13d
    shl     edx, cl
    or      r8d, edx
    test    al, 0x80
    jz      .Lmn_pid_done
    add     r13d, 7
    cmp     r13d, 35
    jae     .Lmn_fail_close
    jmp     .Lmn_pid
.Lmn_pid_done:
    test    r8d, r8d
    jnz     .Lmn_fail_close
    # ---- parse JSON string length varint ----
    xor     r13d, r13d
    xor     r8d, r8d
.Lmn_slen:
    cmp     r15d, r12d
    jae     .Lmn_fail_close
    movzx   eax, byte ptr [rsp + r15]
    inc     r15d
    mov     edx, eax
    and     edx, 0x7f
    mov     ecx, r13d
    shl     edx, cl
    or      r8d, edx
    test    al, 0x80
    jz      .Lmn_slen_done
    add     r13d, 7
    cmp     r13d, 35
    jae     .Lmn_fail_close
    jmp     .Lmn_slen
.Lmn_slen_done:
    mov     eax, r15d
    add     eax, r8d
    cmp     eax, r12d
    ja      .Lmn_fail_close
    lea     rax, [rsp + r15]
    mov     qword ptr [rsp + MN_JSON_PTR], rax
    mov     dword ptr [rsp + MN_JSON_LEN], r8d
    mov     dword ptr [r14 + 12], r8d
    mov     eax, dword ptr [rsp + MN_FRAME_LEN]
    mov     dword ptr [r14 + 16], eax
    # ---- extract players.online / players.max ----
    mov     rdi, qword ptr [rsp + MN_JSON_PTR]
    mov     esi, dword ptr [rsp + MN_JSON_LEN]
    lea     rdx, [rip + mn_key_online]
    call    menu_net_json_int
    test    eax, eax
    js      .Lmn_no_online
    mov     dword ptr [r14 + 4], eax
.Lmn_no_online:
    mov     rdi, qword ptr [rsp + MN_JSON_PTR]
    mov     esi, dword ptr [rsp + MN_JSON_LEN]
    lea     rdx, [rip + mn_key_max]
    call    menu_net_json_int
    test    eax, eax
    js      .Lmn_no_max
    mov     dword ptr [r14 + 8], eax
.Lmn_no_max:
    mov     dword ptr [r14], 1
    mov     eax, 3                   # SYS_close
    mov     edi, ebx
    syscall
    xor     eax, eax
    jmp     .Lmn_done
.Lmn_fail_close:
    mov     eax, 3
    mov     edi, ebx
    syscall
.Lmn_fail_early:
    mov     eax, -1
.Lmn_done:
    add     rsp, MN_TOTAL
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
