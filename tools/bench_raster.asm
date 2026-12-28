.intel_syntax noprefix

.equ W, 320
.equ H, 240
.equ FB_BYTES, W * H * 4

.section .bss
.align 16
bench_fb:    .skip FB_BYTES
bench_zbuf:  .skip FB_BYTES
bench_ts:    .skip 16
bench_v0:    .skip 16
bench_v1:    .skip 16
bench_v2:    .skip 16

.section .rodata
b_hdr_clear: .asciz "raster_clear_500x320x240_ns="
b_hdr_rect:  .asciz "raster_fill_rect_500x200x150_ns="
b_hdr_tri:   .asciz "raster_triangle_300_ns="
.align 4
b_f0: .float 160.0, 20.0, 0.2
      .long 0x00ff8040
b_f1: .float 20.0, 220.0, 0.5
      .long 0x00ff8040
b_f2: .float 300.0, 220.0, 0.8
      .long 0x00ff8040
.align 8
b_one: .float 1.0

.section .text
.global _start
_start:
    and     rsp, -16

    # warmup
    lea     rdi, [rip + bench_fb]
    mov     esi, W
    mov     edx, H
    mov     ecx, 0x00112233
    call    raster_clear

    # clear benchmark
    call    bench_now
    mov     r12, rax
    xor     r13d, r13d
.Lb_clear:
    lea     rdi, [rip + bench_fb]
    mov     esi, W
    mov     edx, H
    mov     ecx, 0x00112233
    call    raster_clear
    inc     r13d
    cmp     r13d, 500
    jb      .Lb_clear
    call    bench_now
    sub     rax, r12
    mov     r12, rax
    lea     rdi, [rip + b_hdr_clear]
    call    rt_print_cstr
    mov     edi, r12d
    call    rt_print_u32
    call    bench_nl

    # fill_rect benchmark
    call    bench_now
    mov     r12, rax
    xor     r13d, r13d
.Lb_rect:
    lea     rdi, [rip + bench_fb]
    mov     esi, W
    mov     edx, H
    mov     ecx, 30
    mov     r8d, 40
    mov     r9d, 230
    sub     rsp, 16
    mov     dword ptr [rsp + 0], 190
    mov     dword ptr [rsp + 8], 0x00446688
    call    raster_fill_rect
    add     rsp, 16
    inc     r13d
    cmp     r13d, 500
    jb      .Lb_rect
    call    bench_now
    sub     rax, r12
    mov     r12, rax
    lea     rdi, [rip + b_hdr_rect]
    call    rt_print_cstr
    mov     edi, r12d
    call    rt_print_u32
    call    bench_nl

    # triangle benchmark
    call    bench_now
    mov     r12, rax
    xor     r13d, r13d
.Lb_tri:
    lea     rdi, [rip + bench_fb]
    mov     esi, W
    mov     edx, H
    lea     rcx, [rip + bench_zbuf]
    lea     r8, [rip + b_f0]
    lea     r9, [rip + b_f1]
    sub     rsp, 16
    lea     rax, [rip + b_f2]
    mov     qword ptr [rsp + 0], rax
    mov     dword ptr [rsp + 8], 1
    call    raster_triangle
    add     rsp, 16
    inc     r13d
    cmp     r13d, 300
    jb      .Lb_tri
    call    bench_now
    sub     rax, r12
    mov     r12, rax
    lea     rdi, [rip + b_hdr_tri]
    call    rt_print_cstr
    mov     edi, r12d
    call    rt_print_u32
    call    bench_nl

    mov     eax, 60
    xor     edi, edi
    syscall

.type bench_now, @function
bench_now:
    sub     rsp, 8
    mov     eax, 228
    mov     edi, 1
    lea     rsi, [rip + bench_ts]
    syscall
    mov     rax, qword ptr [rip + bench_ts]
    imul    rax, rax, 1000000000
    add     rax, qword ptr [rip + bench_ts + 8]
    add     rsp, 8
    ret

.type bench_nl, @function
bench_nl:
    lea     rdi, [rip + s_newline]
    jmp     rt_print_cstr

.section .note.GNU-stack,"",@progbits
