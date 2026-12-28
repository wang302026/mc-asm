.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 20 - Binary PPM (P6) screenshot writer
#
# API:
#   ppm_write(rdi=path_cstr, rsi=fb32, edx=width, ecx=height)
#       -> eax 1 success / 0 failure
#
# Framebuffer pixels are 0x00RRGGBB dwords. Width must be 1..4096,
# height >= 1; otherwise the call fails without touching the filesystem.
# Static scratch: 64-byte header + 12 KiB RGB scanline (single-threaded).
# ---------------------------------------------------------------------------

.equ SYS_write, 1
.equ SYS_close, 3
.equ SYS_openat, 257
.equ AT_FDCWD, -100
.equ PPM_OFLAGS, 577                  # O_WRONLY|O_CREAT|O_TRUNC
.equ PPM_MODE, 420                    # 0644
.equ PPM_MAX_W, 4096

.section .bss
.align 16
ppm_header: .skip 64
ppm_row:    .skip PPM_MAX_W * 3

.section .text

# ppm_append_u32(rdi=dst, esi=value) -> rax=dst after digits
.type ppm_append_u32, @function
ppm_append_u32:
    mov     rax, rdi
    sub     rsp, 24
    lea     r8, [rsp + 16]
    mov     eax, esi
    mov     ecx, 10
.Lppm_au_loop:
    xor     edx, edx
    div     ecx
    add     dl, '0'
    dec     r8
    mov     byte ptr [r8], dl
    test    eax, eax
    jnz     .Lppm_au_loop
    mov     r9, rdi
    lea     r10, [rsp + 16]
.Lppm_au_copy:
    cmp     r8, r10
    jae     .Lppm_au_done
    mov     al, byte ptr [r8]
    mov     byte ptr [r9], al
    inc     r8
    inc     r9
    jmp     .Lppm_au_copy
.Lppm_au_done:
    mov     rax, r9
    add     rsp, 24
    ret

# ppm_write_all(rdi=fd, rsi=buf, rdx=len) -> eax 1/0
.type ppm_write_all, @function
ppm_write_all:
    test    rdx, rdx
    jz      .Lppm_wa_ok
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi                    # fd
    mov     r12, rsi
    mov     r13, rdx
.Lppm_wa_loop:
    mov     eax, SYS_write
    mov     rdi, rbx
    mov     rsi, r12
    mov     rdx, r13
    syscall
    test    rax, rax
    jle     .Lppm_wa_fail
    add     r12, rax
    sub     r13, rax
    jnz     .Lppm_wa_loop
    mov     eax, 1
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lppm_wa_fail:
    xor     eax, eax
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lppm_wa_ok:
    mov     eax, 1
    ret

# ---------------------------------------------------------------------------
.global ppm_write
.type ppm_write, @function
ppm_write:
    test    rdi, rdi
    jz      .Lppm_bad
    test    rsi, rsi
    jz      .Lppm_bad
    test    edx, edx
    jle     .Lppm_bad
    cmp     edx, PPM_MAX_W
    ja      .Lppm_bad
    test    ecx, ecx
    jle     .Lppm_bad
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 264                    # align + locals
    mov     r12, rdi                    # path
    mov     r13, rsi                    # fb
    mov     r14d, edx                   # w
    mov     r15d, ecx                   # h
    # openat(AT_FDCWD, path, flags, mode)
    mov     eax, SYS_openat
    mov     rdi, AT_FDCWD
    mov     rsi, r12
    mov     edx, PPM_OFLAGS
    mov     r10d, PPM_MODE
    syscall
    test    rax, rax
    js      .Lppm_fail_nofd
    mov     rbx, rax                    # fd
    # build header: "P6\n" w " " h "\n255\n"
    lea     rdi, [rip + ppm_header]
    mov     byte ptr [rdi], 'P'
    mov     byte ptr [rdi + 1], '6'
    mov     byte ptr [rdi + 2], 10
    add     rdi, 3
    mov     esi, r14d
    call    ppm_append_u32
    mov     rdi, rax
    mov     byte ptr [rdi], ' '
    inc     rdi
    mov     esi, r15d
    call    ppm_append_u32
    mov     rdi, rax
    mov     byte ptr [rdi], 10
    mov     byte ptr [rdi + 1], '2'
    mov     byte ptr [rdi + 2], '5'
    mov     byte ptr [rdi + 3], '5'
    mov     byte ptr [rdi + 4], 10
    inc     rdi
    inc     rdi
    inc     rdi
    inc     rdi
    inc     rdi
    lea     rax, [rip + ppm_header]
    sub     rdi, rax                    # header length
    mov     rdx, rdi
    mov     rsi, rax
    mov     rdi, rbx
    call    ppm_write_all
    test    eax, eax
    jz      .Lppm_fail_close
    # rows
    mov     r12d, 0                     # row index
.Lppm_rows:
    # convert one scanline to RGB
    mov     eax, r12d
    imul    eax, r14d
    mov     rcx, rax
    lea     rsi, [r13 + rcx*4]          # pixel row ptr
    lea     rdi, [rip + ppm_row]
    xor     ecx, ecx
.Lppm_px:
    mov     eax, dword ptr [rsi + rcx*4]
    mov     edx, eax
    shr     edx, 16
    mov     byte ptr [rdi], dl          # R
    mov     edx, eax
    shr     edx, 8
    mov     byte ptr [rdi + 1], dl      # G
    mov     byte ptr [rdi + 2], al      # B
    add     rdi, 3
    inc     ecx
    cmp     ecx, r14d
    jb      .Lppm_px
    # write scanline
    mov     rdi, rbx
    lea     rsi, [rip + ppm_row]
    mov     edx, r14d
    add     edx, edx
    add     edx, r14d                   # w*3
    call    ppm_write_all
    test    eax, eax
    jz      .Lppm_fail_close
    inc     r12d
    cmp     r12d, r15d
    jb      .Lppm_rows
    # close
    mov     eax, SYS_close
    mov     rdi, rbx
    syscall
    mov     eax, 1
    add     rsp, 264
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lppm_fail_close:
    mov     eax, SYS_close
    mov     rdi, rbx
    syscall
.Lppm_fail_nofd:
    xor     eax, eax
    add     rsp, 264
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lppm_bad:
    xor     eax, eax
    ret

.section .note.GNU-stack,"",@progbits
