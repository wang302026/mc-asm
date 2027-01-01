.intel_syntax noprefix
# Slice 60 asm-only microbenchmark: PistonMovingBlockEntity.tick path.
# Per op: pm_init(stone, EAST, extending=1, source=0) + pm_tick_advance x2
# (progress 0 -> 0.5 -> 1.0), empty entity query callback, real ctx/state ABI.
.equ N_OPS, 2000000

.section .bss
.align 64
b_state: .skip 64
b_ctx:   .skip 64
b_ops:   .skip 64
b_aabb:  .skip 48
b_ts:    .skip 16

.section .rodata
s_ops: .asciz "asm_piston_moving_ops=2000000\n"
s_ns:  .asciz "asm_piston_moving_ns="
s_ck:  .asciz "asm_piston_moving_checksum="
s_nl:  .asciz "\n"

.section .text
b_query:
    xor     eax, eax
    ret
b_noop:
    ret
b_reaction:
    xor     eax, eax
    ret
b_sim:
    mov     eax, 1
    ret

bench_now:
    mov     eax, 228
    mov     edi, 1
    lea     rsi, [rip + b_ts]
    syscall
    mov     rax, qword ptr [rip + b_ts]
    imul    rax, rax, 1000000000
    add     rax, qword ptr [rip + b_ts + 8]
    ret

.global _start
_start:
    and     rsp, -16
    lea     rax, [rip + b_ops]
    lea     rcx, [rip + b_query]
    mov     qword ptr [rax + 0], rcx
    lea     rcx, [rip + b_noop]
    mov     qword ptr [rax + 8], rcx
    lea     rcx, [rip + b_reaction]
    mov     qword ptr [rax + 16], rcx
    lea     rcx, [rip + b_sim]
    mov     qword ptr [rax + 24], rcx
    xor     ecx, ecx
    mov     qword ptr [rax + 32], rcx
    mov     qword ptr [rax + 40], rcx
    lea     rax, [rip + b_ctx]
    mov     qword ptr [rax + 0], 0
    lea     rcx, [rip + b_ops]
    mov     qword ptr [rax + 8], rcx
    mov     dword ptr [rax + 16], 0
    mov     dword ptr [rax + 20], 0
    mov     dword ptr [rax + 24], 0
    mov     dword ptr [rax + 28], 1
    lea     rcx, [rip + b_aabb]
    mov     qword ptr [rax + 32], rcx
    mov     qword ptr [rax + 40], rcx
    # full block aabb [0,0,0,1,1,1]
    mov     qword ptr [rcx + 0], 0
    mov     qword ptr [rcx + 8], 0
    mov     qword ptr [rcx + 16], 0
    mov     rdx, 0x3ff0000000000000
    mov     qword ptr [rcx + 32], rdx
    mov     qword ptr [rcx + 40], 0
    mov     qword ptr [rax + 32], rcx

    lea     rdi, [rip + s_ops]
    call    rt_print_cstr
    call    bench_now
    mov     r15, rax
    xor     r13d, r13d
    xor     ebx, ebx
.Lloop:
    lea     rdi, [rip + b_state]
    mov     esi, 1
    mov     edx, 5
    mov     ecx, 1
    xor     r8d, r8d
    call    pm_init
    lea     rdi, [rip + b_state]
    lea     rsi, [rip + b_ctx]
    xor     edx, edx
    call    pm_tick_advance
    add     ebx, eax
    lea     rdi, [rip + b_state]
    lea     rsi, [rip + b_ctx]
    mov     edx, 1
    call    pm_tick_advance
    add     ebx, eax
    inc     r13d
    cmp     r13d, N_OPS
    jb      .Lloop
    call    bench_now
    sub     rax, r15
    push    rbx
    mov     r15, rax
    lea     rdi, [rip + s_ns]
    call    rt_print_cstr
    mov     rdi, r15
    call    rt_print_u32
    lea     rdi, [rip + s_nl]
    call    rt_print_cstr
    lea     rdi, [rip + s_ck]
    call    rt_print_cstr
    pop     rdi
    call    rt_print_u32
    lea     rdi, [rip + s_nl]
    call    rt_print_cstr
    mov     eax, 60
    xor     edi, edi
    syscall

.section .note.GNU-stack,"",@progbits
