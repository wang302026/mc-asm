.intel_syntax noprefix
# win_syscall.asm - Win32 compatibility shim for the Linux x86-64 syscall ABI
# used by mc-asm production modules. The build copies sources and rewrites each
# bare `syscall` instruction to `call win_syscall`. Original code expects:
#   rax=syscall number, rdi,rsi,rdx,r10,r8,r9=args
#   rax=result (negative errno on failure), all other registers preserved.
# Supported: read(0), write(1), close(3), poll(7), lseek(8), time(201),
#            getdents64(217 stub), clock_gettime(228), exit(60), mkdir(83),
#            openat(257). Other numbers return -ENOSYS.

.equ WS_TBL_SZ, 64
.section .bss
.align 16
ws_handles: .skip WS_TBL_SZ * 8
ws_qpf:     .skip 8
ws_tmp:     .skip 64

.section .text

# ws_get_handle(edi=fd) -> rax=HANDLE or 0
.type ws_get_handle, @function
ws_get_handle:
    cmp     edi, 1
    je      .Lwgh_out
    cmp     edi, 2
    je      .Lwgh_err
    test    edi, edi
    jz      .Lwgh_in
    cmp     edi, 3
    jb      .Lwgh_bad
    cmp     edi, WS_TBL_SZ
    jae     .Lwgh_bad
    lea     rax, [rip + ws_handles]
    mov     rax, qword ptr [rax + rdi*8]
    ret
.Lwgh_out:
    mov     ecx, -11
    jmp     .Lwgh_gsh
.Lwgh_err:
    mov     ecx, -12
    jmp     .Lwgh_gsh
.Lwgh_in:
    mov     ecx, -10
.Lwgh_gsh:
    sub     rsp, 8
    call    GetStdHandle
    add     rsp, 8
    ret
.Lwgh_bad:
    xor     eax, eax
    ret

.global win_syscall
.type win_syscall, @function
win_syscall:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    push    rcx
    push    r11
    push    rdi
    push    rsi
    push    rdx
    push    r10
    push    r8
    push    r9
    push    rax
    sub     rsp, 56
    # frame:
    #   [rsp+0..31]  Win64 shadow space
    #   [rsp+32]     5th Win64 arg
    #   [rsp+40]     6th arg / scratch
    #   [rsp+48]     7th arg / scratch
    #   [rsp+56]     saved syscall number (and return slot)
    #   [rsp+64]     a6 (r9)
    #   [rsp+72]     a5 (r8)
    #   [rsp+80]     a4 (r10)
    #   [rsp+88]     a3 (rdx)
    #   [rsp+96]     a2 (rsi)
    #   [rsp+104]    a1 (rdi)
    mov     rax, qword ptr [rsp + 56]
    cmp     eax, 1
    je      .Lws_write
    cmp     eax, 0
    je      .Lws_read
    cmp     eax, 3
    je      .Lws_close
    cmp     eax, 83
    je      .Lws_mkdir
    cmp     eax, 257
    je      .Lws_openat
    cmp     eax, 8
    je      .Lws_lseek
    cmp     eax, 60
    je      .Lws_exit
    cmp     eax, 228
    je      .Lws_clock_gettime
    cmp     eax, 201
    je      .Lws_time
    cmp     eax, 7
    je      .Lws_poll
    cmp     eax, 217
    je      .Lws_getdents
    mov     rax, -38                  # -ENOSYS
    jmp     .Lws_ret

# ---- write(fd, buf, len) ----
.Lws_write:
    mov     edi, dword ptr [rsp + 104]
    call    ws_get_handle
    test    rax, rax
    jz      .Lws_efault
    mov     rcx, rax
    mov     rdx, qword ptr [rsp + 96]
    mov     r8d, dword ptr [rsp + 88]
    lea     r9, [rsp + 40]
    mov     qword ptr [rsp + 32], 0
    call    WriteFile
    test    eax, eax
    jz      .Lws_eio
    mov     eax, dword ptr [rsp + 40]
    jmp     .Lws_ret

# ---- read(fd, buf, len) ----
.Lws_read:
    mov     edi, dword ptr [rsp + 104]
    call    ws_get_handle
    test    rax, rax
    jz      .Lws_efault
    mov     rcx, rax
    mov     rdx, qword ptr [rsp + 96]
    mov     r8d, dword ptr [rsp + 88]
    lea     r9, [rsp + 40]
    mov     qword ptr [rsp + 32], 0
    call    ReadFile
    test    eax, eax
    jz      .Lws_zero
    mov     eax, dword ptr [rsp + 40]
    jmp     .Lws_ret

# ---- close(fd) ----
.Lws_close:
    mov     edi, dword ptr [rsp + 104]
    cmp     edi, 3
    jb      .Lws_zero
    cmp     edi, WS_TBL_SZ
    jae     .Lws_ebadf
    lea     rcx, [rip + ws_handles]
    mov     rax, qword ptr [rcx + rdi*8]
    test    rax, rax
    jz      .Lws_ebadf
    mov     qword ptr [rcx + rdi*8], 0
    mov     rcx, rax
    call    CloseHandle
    xor     eax, eax
    jmp     .Lws_ret

# ---- mkdir(path, mode) ----
.Lws_mkdir:
    mov     rcx, qword ptr [rsp + 104]
    xor     edx, edx
    call    CreateDirectoryA
    test    eax, eax
    jz      .Lws_mkdir_exists
    xor     eax, eax
    jmp     .Lws_ret
.Lws_mkdir_exists:
    call    GetLastError
    cmp     eax, 183                   # ERROR_ALREADY_EXISTS
    je      .Lws_eexist
    mov     eax, -1
    jmp     .Lws_ret

# ---- openat(dirfd, path, flags, mode) ----
.Lws_openat:
    mov     r12d, dword ptr [rsp + 88] # Linux flags
    mov     edx, 0
    test    r12d, 1                    # O_WRONLY
    jnz     .Lws_oa_wr
    test    r12d, 2                    # O_RDWR
    jnz     .Lws_oa_rw
    or      edx, 0x80000000            # GENERIC_READ
    jmp     .Lws_oa_acc
.Lws_oa_wr:
    mov     edx, 0x40000000            # GENERIC_WRITE
    jmp     .Lws_oa_acc
.Lws_oa_rw:
    mov     edx, 0xC0000000            # GENERIC_READ|GENERIC_WRITE
.Lws_oa_acc:
    # disposition: default OPEN_EXISTING(3)
    mov     eax, 3
    test    r12d, 0x40                 # O_CREAT
    jz      .Lws_oa_disp
    mov     eax, 4                     # OPEN_ALWAYS
    test    r12d, 0x200                # O_TRUNC
    jz      .Lws_oa_excl
    mov     eax, 2                     # CREATE_ALWAYS
    jmp     .Lws_oa_disp
.Lws_oa_excl:
    test    r12d, 0x80                 # O_EXCL
    jz      .Lws_oa_disp
    mov     eax, 1                     # CREATE_NEW
.Lws_oa_disp:
    mov     rcx, qword ptr [rsp + 96]  # path
    mov     r8d, 7                     # share READ|WRITE|DELETE
    xor     r9d, r9d                   # lpSecurityAttributes
    mov     qword ptr [rsp + 32], rax  # creation disposition
    mov     eax, 0x80                  # FILE_ATTRIBUTE_NORMAL
    test    r12d, 0x10000              # O_DIRECTORY
    jz      .Lws_oa_flags
    or      eax, 0x02000000            # FILE_FLAG_BACKUP_SEMANTICS
.Lws_oa_flags:
    mov     qword ptr [rsp + 40], rax
    mov     qword ptr [rsp + 48], 0    # hTemplateFile
    call    CreateFileA
    cmp     rax, -1
    je      .Lws_enoent
    test    rax, rax
    jz      .Lws_enoent
    mov     r14, rax                   # handle
    lea     rcx, [rip + ws_handles]
    mov     edx, 3
.Lws_oa_find:
    cmp     edx, WS_TBL_SZ
    jae     .Lws_oa_full
    cmp     qword ptr [rcx + rdx*8], 0
    je      .Lws_oa_found
    inc     edx
    jmp     .Lws_oa_find
.Lws_oa_found:
    mov     qword ptr [rcx + rdx*8], r14
    mov     eax, edx
    jmp     .Lws_ret
.Lws_oa_full:
    mov     rcx, r14
    call    CloseHandle
    mov     rax, -24                   # -EMFILE
    jmp     .Lws_ret

# ---- lseek(fd, off, whence) ----
.Lws_lseek:
    mov     edi, dword ptr [rsp + 104]
    call    ws_get_handle
    test    rax, rax
    jz      .Lws_ebadf
    mov     rcx, rax
    mov     rdx, qword ptr [rsp + 96]
    lea     r8, [rsp + 40]
    mov     r9d, dword ptr [rsp + 88]
    call    SetFilePointerEx
    test    eax, eax
    jz      .Lws_eio
    mov     rax, qword ptr [rsp + 40]
    jmp     .Lws_ret

# ---- exit(code) ----
.Lws_exit:
    mov     ecx, dword ptr [rsp + 104]
    call    ExitProcess
    hlt

# ---- clock_gettime(clk_id, ts*) ----
.Lws_clock_gettime:
    mov     r15, qword ptr [rsp + 96]  # timespec*
    cmp     qword ptr [rip + ws_qpf], 0
    jne     .Lws_cg_have
    lea     rcx, [rip + ws_qpf]
    sub     rsp, 8
    call    QueryPerformanceFrequency
    add     rsp, 8
.Lws_cg_have:
    lea     rcx, [rsp + 40]
    call    QueryPerformanceCounter
    mov     rax, qword ptr [rsp + 40]
    xor     edx, edx
    div     qword ptr [rip + ws_qpf]   # rax=sec, rdx=rem
    mov     qword ptr [r15], rax
    mov     rax, rdx
    mov     rdx, 1000000000
    mul     rdx
    div     qword ptr [rip + ws_qpf]
    mov     qword ptr [r15 + 8], rax
    xor     eax, eax
    jmp     .Lws_ret

# ---- time(tloc) ----
.Lws_time:
    sub     rsp, 8
    lea     rcx, [rsp + 8]             # wait: after sub 8, use [rsp+8]? better use ws_tmp
    add     rsp, 8
    lea     rcx, [rip + ws_tmp]
    call    GetSystemTimeAsFileTime
    mov     rax, qword ptr [rip + ws_tmp]
    mov     rcx, 116444736000000000
    sub     rax, rcx
    mov     rcx, 10000000
    xor     edx, edx
    div     rcx
    jmp     .Lws_ret

# ---- poll(fds,nfds,timeout) ----
.Lws_poll:
    xor     eax, eax
    jmp     .Lws_ret

# ---- getdents64(fd, buf, len) ----
.Lws_getdents:
    xor     eax, eax                   # empty directory listing (load path only)
    jmp     .Lws_ret

.Lws_zero:
    xor     eax, eax
    jmp     .Lws_ret
.Lws_efault:
    mov     rax, -14
    jmp     .Lws_ret
.Lws_eio:
    mov     rax, -5
    jmp     .Lws_ret
.Lws_ebadf:
    mov     rax, -9
    jmp     .Lws_ret
.Lws_enoent:
    mov     rax, -2
    jmp     .Lws_ret
.Lws_eexist:
    mov     rax, -17
    jmp     .Lws_ret

.Lws_ret:
    mov     qword ptr [rsp + 56], rax
    add     rsp, 56
    pop     rax
    pop     r9
    pop     r8
    pop     r10
    pop     rdx
    pop     rsi
    pop     rdi
    pop     r11
    pop     rcx
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.size win_syscall, . - win_syscall

.section .note.GNU-stack,"",@progbits
