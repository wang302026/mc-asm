.intel_syntax noprefix

.equ ARENA_SIZE, 16777216

.section .bss
.align 16
arena_space:
    .skip ARENA_SIZE
.align 8
arena_cur:
    .quad 0
test_passed:
    .quad 0
test_failures:
    .quad 0

.section .rodata
hexdigits:
    .ascii "0123456789abcdef"
s_fail_prefix:
    .asciz "[FAIL] "
s_fail_got:
    .asciz " got=0x"
s_fail_want:
    .asciz " want=0x"
.global s_newline
s_newline:
    .asciz "\n"

.section .text

# ---------------------------------------------------------------
# rt_arena_init: set bump pointer to static arena
# ---------------------------------------------------------------
.global rt_arena_init
.type rt_arena_init, @function
rt_arena_init:
    lea     rax, [rip + arena_space]
    mov     qword ptr [rip + arena_cur], rax
    ret

# ---------------------------------------------------------------
# rt_alloc(rdi=size) -> rax=ptr or 0
# 16-byte aligned bump allocation
# ---------------------------------------------------------------
.global rt_alloc
.type rt_alloc, @function
rt_alloc:
    mov     rax, qword ptr [rip + arena_cur]
    lea     rdx, [rax + rdi + 15]
    and     rdx, -16
    lea     rcx, [rip + arena_space]
    add     rcx, ARENA_SIZE
    cmp     rdx, rcx
    ja      .Lalloc_oom
    mov     qword ptr [rip + arena_cur], rdx
    ret
.Lalloc_oom:
    xor     eax, eax
    ret

# ---------------------------------------------------------------
# rt_write(rdi=fd, rsi=buf, rdx=len) -> rax=syscall result
# ---------------------------------------------------------------
.global rt_write
.type rt_write, @function
rt_write:
    mov     eax, 1              # SYS_write
    syscall
    ret

# ---------------------------------------------------------------
# rt_strlen(rdi=cstr) -> rax=len
# ---------------------------------------------------------------
.global rt_strlen
.type rt_strlen, @function
rt_strlen:
    xor     eax, eax
.Lstrlen_loop:
    cmp     byte ptr [rdi + rax], 0
    je      .Lstrlen_done
    inc     rax
    jmp     .Lstrlen_loop
.Lstrlen_done:
    ret

# ---------------------------------------------------------------
# rt_print_cstr(rdi=cstr)
# ---------------------------------------------------------------
.global rt_print_cstr
.type rt_print_cstr, @function
rt_print_cstr:
    push    rbx
    mov     rbx, rdi
    call    rt_strlen
    mov     rdx, rax
    mov     rsi, rbx
    mov     edi, 1
    call    rt_write
    pop     rbx
    ret

# ---------------------------------------------------------------
# rt_print_u32(rdi=value) - print unsigned 32-bit decimal
# ---------------------------------------------------------------
.global rt_print_u32
.type rt_print_u32, @function
rt_print_u32:
    push    rbp
    mov     rbp, rsp
    sub     rsp, 40
    mov     eax, edi
    lea     r8, [rbp - 8]
    mov     rcx, r8
    mov     r9d, 10
.Lu32_loop:
    xor     edx, edx
    div     r9d
    add     dl, 48
    dec     rcx
    mov     byte ptr [rcx], dl
    test    eax, eax
    jnz     .Lu32_loop
    mov     rdx, r8
    sub     rdx, rcx
    mov     rsi, rcx
    mov     edi, 1
    call    rt_write
    leave
    ret

# ---------------------------------------------------------------
# rt_print_hex8(rdi=value) - print low byte as 2 hex digits
# ---------------------------------------------------------------
.global rt_print_hex8
.type rt_print_hex8, @function
rt_print_hex8:
    sub     rsp, 24
    mov     eax, edi
    and     eax, 255
    lea     r8, [rip + hexdigits]
    mov     edx, eax
    shr     edx, 4
    movzx   edx, byte ptr [r8 + rdx]
    mov     byte ptr [rsp], dl
    and     eax, 15
    movzx   edx, byte ptr [r8 + rax]
    mov     byte ptr [rsp + 1], dl
    lea     rsi, [rsp]
    mov     edx, 2
    mov     edi, 1
    call    rt_write
    add     rsp, 24
    ret

# ---------------------------------------------------------------
# rt_print_hex64(rdi=value) - print 16 hex digits
# ---------------------------------------------------------------
.global rt_print_hex64
.type rt_print_hex64, @function
rt_print_hex64:
    sub     rsp, 48
    mov     rax, rdi
    lea     r8, [rip + hexdigits]
    lea     rsi, [rsp + 32]
    mov     ecx, 16
.Lhex64_loop:
    mov     rdx, rax
    and     edx, 15
    movzx   edx, byte ptr [r8 + rdx]
    dec     rsi
    mov     byte ptr [rsi], dl
    shr     rax, 4
    dec     ecx
    jnz     .Lhex64_loop
    mov     edx, 16
    mov     edi, 1
    call    rt_write
    add     rsp, 48
    ret

# ---------------------------------------------------------------
# rt_print_hex_buf(rdi=buf, rsi=len) - print bytes as hex
# ---------------------------------------------------------------
.global rt_print_hex_buf
.type rt_print_hex_buf, @function
rt_print_hex_buf:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    xor     r13d, r13d
.Lhexbuf_loop:
    cmp     r13, r12
    jae     .Lhexbuf_done
    movzx   edi, byte ptr [rbx + r13]
    call    rt_print_hex8
    inc     r13
    jmp     .Lhexbuf_loop
.Lhexbuf_done:
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------

# rt_strcmp(rdi=a, rsi=b) -> eax 0 equal, <0 a<b, >0 a>b
.global rt_strcmp
.type rt_strcmp, @function
rt_strcmp:
.Lstrcmp_loop:
    movzx   ecx, byte ptr [rdi]
    movzx   edx, byte ptr [rsi]
    cmp     ecx, edx
    jne     .Lstrcmp_diff
    test    ecx, ecx
    jz      .Lstrcmp_eq
    inc     rdi
    inc     rsi
    jmp     .Lstrcmp_loop
.Lstrcmp_eq:
    xor     eax, eax
    ret
.Lstrcmp_diff:
    mov     eax, ecx
    sub     eax, edx
    ret

# rt_memcpy(rdi=dst, rsi=src, rdx=len) -> rax=dst
# ---------------------------------------------------------------
.global rt_memcpy
.type rt_memcpy, @function
rt_memcpy:
    mov     rax, rdi
    mov     rcx, rdx
    rep movsb
    ret

# ---------------------------------------------------------------
# rt_memset(rdi=dst, esi=value, rdx=len) -> rax=dst
# ---------------------------------------------------------------
.global rt_memset
.type rt_memset, @function
rt_memset:
    mov     r8, rdi
    mov     eax, esi
    mov     rcx, rdx
    rep stosb
    mov     rax, r8
    ret

# ---------------------------------------------------------------
# rt_memcmp(rdi=a, rsi=b, rdx=len) -> eax=0 equal, 1 diff
# ---------------------------------------------------------------
.global rt_memcmp
.type rt_memcmp, @function
rt_memcmp:
    xor     eax, eax
    test    rdx, rdx
    jz      .Lmemcmp_done
.Lmemcmp_loop:
    movzx   ecx, byte ptr [rdi]
    movzx   r8d, byte ptr [rsi]
    cmp     ecx, r8d
    jne     .Lmemcmp_diff
    inc     rdi
    inc     rsi
    dec     rdx
    jnz     .Lmemcmp_loop
.Lmemcmp_done:
    ret
.Lmemcmp_diff:
    mov     eax, 1
    ret

# ---------------------------------------------------------------
# rt_check_eq(rdi=actual, rsi=expected, rdx=name_cstr)
# increments pass/fail counters; prints diagnostic on fail
# ---------------------------------------------------------------
.global rt_check_eq
.type rt_check_eq, @function
rt_check_eq:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    cmp     rbx, r12
    je      .Lcheck_ok
    inc     qword ptr [rip + test_failures]
    lea     rdi, [rip + s_fail_prefix]
    call    rt_print_cstr
    mov     rdi, r13
    call    rt_print_cstr
    lea     rdi, [rip + s_fail_got]
    call    rt_print_cstr
    mov     rdi, rbx
    call    rt_print_hex64
    lea     rdi, [rip + s_fail_want]
    call    rt_print_cstr
    mov     rdi, r12
    call    rt_print_hex64
    lea     rdi, [rip + s_newline]
    call    rt_print_cstr
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lcheck_ok:
    inc     qword ptr [rip + test_passed]
    pop     r13
    pop     r12
    pop     rbx
    ret

.global rt_get_passed
.type rt_get_passed, @function
rt_get_passed:
    mov     rax, qword ptr [rip + test_passed]
    ret

.global rt_get_failures
.type rt_get_failures, @function
rt_get_failures:
    mov     rax, qword ptr [rip + test_failures]
    ret

.section .note.GNU-stack,"",@progbits
