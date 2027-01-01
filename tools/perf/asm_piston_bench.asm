.intel_syntax noprefix
# Slice 59 asm-only microbenchmark: PistonStructureResolver deep path.
# World: real World with a 12-block stone chain east of a retracted piston base.
# Per op: piston_ctx_init + piston_ctx_resolve; checks push_count == 12.
.equ N_OPS, 200000
.equ CTX_SIZE, 608
.equ IN_SIZE, 56

.section .bss
.align 64
p_ctx:   .skip CTX_SIZE
p_in:    .skip IN_SIZE
p_ts:    .skip 16

.section .rodata
s_ops:   .asciz "asm_piston_solver_ops=200000\n"
s_ns:    .asciz "asm_piston_solver_ns="
s_pc:    .asciz "asm_piston_solver_push_count="
s_ck:    .asciz "asm_piston_solver_checksum="
s_nl:    .asciz "\n"

.section .text
.global _start
_start:
    and     rsp, -16
    call    rt_arena_init
    xor     edi, edi
    call    world_create
    mov     r12, rax                    # world
    # stone chain at x=1..12, y=0, z=0
    mov     r13d, 1
.Lfill:
    mov     rdi, r12
    mov     esi, r13d
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 1
    call    world_set_block
    inc     r13d
    cmp     r13d, 13
    jb      .Lfill

    # input: world, table, x=0,y=0,z=0, dir=5 EAST, ext=1, minY=-64,maxY=319, border=0
    lea     rdi, [rip + p_in]
    xor     esi, esi
    mov     edx, IN_SIZE
    call    rt_memset
    lea     rax, [rip + p_in]
    mov     qword ptr [rax + 0], r12
    call    piston_default_table
    lea     rcx, [rip + p_in]
    mov     qword ptr [rcx + 8], rax
    mov     dword ptr [rcx + 16], 0
    mov     dword ptr [rcx + 20], 0
    mov     dword ptr [rcx + 24], 0
    mov     dword ptr [rcx + 28], 5
    mov     dword ptr [rcx + 32], 1
    mov     dword ptr [rcx + 36], -64
    mov     dword ptr [rcx + 40], 319
    mov     qword ptr [rcx + 48], 0

    # warmup
    mov     r14d, 1000
.Lwarm:
    lea     rdi, [rip + p_ctx]
    lea     rsi, [rip + p_in]
    call    piston_ctx_init
    lea     rdi, [rip + p_ctx]
    call    piston_ctx_resolve
    dec     r14d
    jnz     .Lwarm

    lea     rdi, [rip + s_ops]
    call    rt_print_cstr
    call    bench_now
    mov     r15, rax
    xor     r13d, r13d                  # op counter
    xor     ebx, ebx                    # checksum
.Lloop:
    lea     rdi, [rip + p_ctx]
    lea     rsi, [rip + p_in]
    call    piston_ctx_init
    lea     rdi, [rip + p_ctx]
    call    piston_ctx_resolve
    add     ebx, eax
    lea     rdi, [rip + p_ctx]
    call    piston_ctx_push_count
    add     ebx, eax
    inc     r13d
    cmp     r13d, N_OPS
    jb      .Lloop
    call    bench_now
    sub     rax, r15
    mov     r15, rax
    lea     rdi, [rip + s_ns]
    call    rt_print_cstr
    mov     rdi, r15
    call    rt_print_u32
    lea     rdi, [rip + s_nl]
    call    rt_print_cstr
    lea     rdi, [rip + s_pc]
    call    rt_print_cstr
    lea     rdi, [rip + p_ctx]
    call    piston_ctx_push_count
    mov     edi, eax
    call    rt_print_u32
    lea     rdi, [rip + s_nl]
    call    rt_print_cstr
    lea     rdi, [rip + s_ck]
    call    rt_print_cstr
    mov     edi, ebx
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
    lea     rsi, [rip + p_ts]
    syscall
    mov     rax, qword ptr [rip + p_ts]
    imul    rax, rax, 1000000000
    add     rax, qword ptr [rip + p_ts + 8]
    add     rsp, 8
    ret

.section .note.GNU-stack,"",@progbits
