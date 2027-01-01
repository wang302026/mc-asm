.intel_syntax noprefix

.equ GET_N, 20000000
.equ SET_N, 2000000

.section .bss
.align 16
b_ts: .skip 16

.section .rodata
s_get: .asciz "asm_chunk_get_ns="
s_set: .asciz "asm_chunk_set_ns="
s_nl:  .asciz "\n"
s_get_ops: .asciz "asm_chunk_get_ops=20000000\n"
s_set_ops: .asciz "asm_chunk_set_ops=2000000\n"

.section .text
.global _start
_start:
    and     rsp, -16
    call    rt_arena_init
    xor     edi, edi
    xor     esi, esi
    call    level_chunk_create
    mov     rbx, rax                    # lc

    # ---- fill 24 sections with identical state pattern to Rust bench ----
    xor     r12d, r12d                  # si
.Lfill_si:
    xor     r13d, r13d                  # i
.Lfill_i:
    mov     eax, r13d
    imul    eax, eax, 2654435761
    shr     eax, 20
    and     eax, 511
    mov     ecx, r12d
    shl     ecx, 1
    xor     eax, ecx                    # state
    mov     r8d, eax
    mov     esi, r13d
    and     esi, 15                     # x
    mov     ecx, r13d
    shr     ecx, 4
    and     ecx, 15                     # z
    mov     edx, r13d
    shr     edx, 8                      # local y
    mov     eax, r12d
    shl     eax, 4
    add     edx, eax
    sub     edx, 64                     # global y
    mov     rdi, rbx
    call    level_chunk_set_block
    inc     r13d
    cmp     r13d, 4096
    jb      .Lfill_i
    inc     r12d
    cmp     r12d, 24
    jb      .Lfill_si

    # ---- warmup get ----
    mov     r13, 1013904223
    xor     r14d, r14d
.Lwarm:
    mov     eax, r13d
    mov     esi, eax
    shr     esi, 8
    and     esi, 15
    mov     ecx, eax
    shr     ecx, 12
    and     ecx, 15
    mov     edx, eax
    shr     edx, 16
    and     edx, 15
    shl     edx, 4
    shr     eax, 20
    and     eax, 15
    add     edx, eax
    sub     edx, 64
    mov     rdi, rbx
    call    level_chunk_get_block
    add     r10, rax
    add     r13, 1664525
    inc     r14d
    cmp     r14d, 1000000
    jb      .Lwarm

    # ---- timed get ----
    lea     rdi, [rip + s_get_ops]
    call    rt_print_cstr
    call    bench_now
    mov     r15, rax
    mov     r13, 1013904223
    xor     r14d, r14d
    xor     r10d, r10d
.Lget:
    mov     eax, r13d
    mov     esi, eax
    shr     esi, 8
    and     esi, 15
    mov     ecx, eax
    shr     ecx, 12
    and     ecx, 15
    mov     edx, eax
    shr     edx, 16
    and     edx, 15
    shl     edx, 4
    shr     eax, 20
    and     eax, 15
    add     edx, eax
    sub     edx, 64
    mov     rdi, rbx
    call    level_chunk_get_block
    add     r10, rax
    add     r13, 1664525
    inc     r14
    cmp     r14, GET_N
    jb      .Lget
    call    bench_now
    sub     rax, r15
    mov     r15, rax
    lea     rdi, [rip + s_get]
    call    rt_print_cstr
    mov     rdi, r15
    call    rt_print_u32
    lea     rdi, [rip + s_nl]
    call    rt_print_cstr
    test    r10, r10

    # ---- timed set ----
    lea     rdi, [rip + s_set_ops]
    call    rt_print_cstr
    call    bench_now
    mov     r15, rax
    mov     r13, 1013904223
    xor     r14d, r14d
.Lset:
    mov     eax, r13d
    mov     esi, eax
    shr     esi, 8
    and     esi, 15
    mov     ecx, eax
    shr     ecx, 12
    and     ecx, 15
    mov     edx, eax
    shr     edx, 16
    and     edx, 15
    shl     edx, 4
    mov     r8d, eax
    shr     r8d, 20
    and     r8d, 15
    add     edx, r8d
    sub     edx, 64
    shr     eax, 4
    and     eax, 511
    mov     r8d, eax
    mov     rdi, rbx
    call    level_chunk_set_block
    add     r13, 1664525
    inc     r14
    cmp     r14, SET_N
    jb      .Lset
    call    bench_now
    sub     rax, r15
    mov     r15, rax
    lea     rdi, [rip + s_set]
    call    rt_print_cstr
    mov     rdi, r15
    call    rt_print_u32
    lea     rdi, [rip + s_nl]
    call    rt_print_cstr

    mov     eax, 60
    xor     edi, edi
    syscall

bench_now:
    sub     rsp, 8
    mov     eax, 228
    mov     edi, 1
    lea     rsi, [rip + b_ts]
    syscall
    mov     rax, qword ptr [rip + b_ts]
    imul    rax, rax, 1000000000
    add     rax, qword ptr [rip + b_ts + 8]
    add     rsp, 8
    ret

.section .note.GNU-stack,"",@progbits
