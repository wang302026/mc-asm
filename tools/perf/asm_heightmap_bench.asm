.intel_syntax noprefix

.equ HM_N, 2000

.section .bss
.align 16
bh_ts: .skip 16

.section .rodata
s_hm_ops: .asciz "asm_heightmap_ops=2000\n"
s_hm:     .asciz "asm_heightmap_ns="
s_hm_chk: .asciz "asm_heightmap_chk="
s_hm_raw: .asciz "asm_heightmap_raw=0x"
s_hm_raw36: .asciz "asm_heightmap_raw36=0x"
s_nl:     .asciz "\n"

.section .text
.global _start
_start:
    and     rsp, -16
    call    rt_arena_init
    xor     edi, edi
    xor     esi, esi
    call    level_chunk_create
    mov     rbx, rax                    # lc
    mov     r12, qword ptr [rbx + 8]    # grid (LC_GRID)
    # fill every column solid from y=-64..80 (145 blocks)
    mov     r13d, -64                   # y
.Lfill_y:
    cmp     r13d, 80
    jg      .Lfill_done
    xor     r14d, r14d                  # z
.Lfill_z:
    cmp     r14d, 16
    jae     .Lfill_y_next
    xor     r15d, r15d                  # x
.Lfill_x:
    cmp     r15d, 16
    jae     .Lfill_z_next
    mov     rdi, r12
    mov     esi, r15d
    mov     edx, r13d
    mov     ecx, r14d
    mov     r8d, 1                      # stone
    call    chunk_grid_set_block
    inc     r15d
    jmp     .Lfill_x
.Lfill_z_next:
    inc     r14d
    jmp     .Lfill_z
.Lfill_y_next:
    inc     r13d
    jmp     .Lfill_y
.Lfill_done:

    mov     edi, -64
    call    heightmap_create
    mov     rbp, rax                    # hm
    test    rbp, rbp
    jz      .Lfail

    # warmup
    mov     r13d, 0
.Lwarm:
    mov     rdi, rbp
    mov     rsi, r12
    xor     edx, edx
    call    heightmap_prime_from_grid
    inc     r13d
    cmp     r13d, 50
    jb      .Lwarm

    lea     rdi, [rip + s_hm_ops]
    call    rt_print_cstr
    call    bench_now
    mov     rbx, rax
    xor     r13d, r13d
.Lbench:
    mov     rdi, rbp
    mov     rsi, r12
    xor     edx, edx
    call    heightmap_prime_from_grid
    inc     r13d
    cmp     r13d, HM_N
    jb      .Lbench
    call    bench_now
    sub     rax, rbx
    mov     r15, rax
    lea     rdi, [rip + s_hm]
    call    rt_print_cstr
    mov     rdi, r15
    call    rt_print_u32
    lea     rdi, [rip + s_nl]
    call    rt_print_cstr

    mov     rdi, rbp
    xor     esi, esi
    call    heightmap_get_index
    mov     ebx, eax
    lea     rdi, [rip + s_hm_chk]
    call    rt_print_cstr
    mov     edi, ebx
    call    rt_print_u32
    lea     rdi, [rip + s_nl]
    call    rt_print_cstr

    mov     rdi, rbp
    call    heightmap_get_raw
    mov     r15, rax
    lea     rdi, [rip + s_hm_raw]
    call    rt_print_cstr
    mov     rdi, qword ptr [r15]
    call    rt_print_hex64
    lea     rdi, [rip + s_nl]
    call    rt_print_cstr
    lea     rdi, [rip + s_hm_raw36]
    call    rt_print_cstr
    mov     rdi, qword ptr [r15 + 288]
    call    rt_print_hex64
    lea     rdi, [rip + s_nl]
    call    rt_print_cstr

    mov     eax, 60
    xor     edi, edi
    syscall
.Lfail:
    mov     eax, 60
    mov     edi, 1
    syscall

bench_now:
    sub     rsp, 8
    mov     eax, 228
    mov     edi, 1
    lea     rsi, [rip + bh_ts]
    syscall
    mov     rax, qword ptr [rip + bh_ts]
    imul    rax, rax, 1000000000
    add     rax, qword ptr [rip + bh_ts + 8]
    add     rsp, 8
    ret

.section .note.GNU-stack,"",@progbits
