.intel_syntax noprefix
.equ W, 320
.equ H, 240
.equ N, W * H
.equ ITERS, 100
.section .bss
.align 16
bf_cam:  .skip 544
bf_fog:  .skip 80
bf_fb:   .skip N * 4
bf_zb:   .skip N * 4
bf_ts:   .skip 16
.section .rodata
.align 8
bf_one:  .double 1.0
bf_negone: .double -1.0
bf_neg2: .double -2.0
bf_fr:   .double 0.3
bf_fg:   .double 0.5
bf_fb_:  .double 0.7
bf_es:   .double 0.0
bf_ee:   .double 64.0
bf_rs:   .double 16.0
bf_re:   .double 128.0
bf_hdr:  .asciz "fog_apply_320x240x100_ns="
bf_nl:   .asciz "\n"
.section .text
.global _start
_start:
    and     rsp, -16
    # FogData
    movsd   xmm0, qword ptr [rip + bf_fr]
    movsd   qword ptr [rip + bf_fog + 0], xmm0
    movsd   xmm0, qword ptr [rip + bf_fg]
    movsd   qword ptr [rip + bf_fog + 8], xmm0
    movsd   xmm0, qword ptr [rip + bf_fb_]
    movsd   qword ptr [rip + bf_fog + 16], xmm0
    movsd   xmm0, qword ptr [rip + bf_one]
    movsd   qword ptr [rip + bf_fog + 24], xmm0
    movsd   xmm0, qword ptr [rip + bf_es]
    movsd   qword ptr [rip + bf_fog + 32], xmm0
    movsd   xmm0, qword ptr [rip + bf_ee]
    movsd   qword ptr [rip + bf_fog + 40], xmm0
    movsd   xmm0, qword ptr [rip + bf_rs]
    movsd   qword ptr [rip + bf_fog + 48], xmm0
    movsd   xmm0, qword ptr [rip + bf_re]
    movsd   qword ptr [rip + bf_fog + 56], xmm0
    movsd   xmm0, qword ptr [rip + bf_ee]
    movsd   qword ptr [rip + bf_fog + 64], xmm0
    movsd   qword ptr [rip + bf_fog + 72], xmm0
    # Camera: m00=1, m11=1, A=-1, B=-2 (CAM_PROJ=208)
    movsd   xmm0, qword ptr [rip + bf_one]
    movsd   qword ptr [rip + bf_cam + 208 + 0], xmm0
    movsd   qword ptr [rip + bf_cam + 208 + 40], xmm0
    movsd   xmm0, qword ptr [rip + bf_negone]
    movsd   qword ptr [rip + bf_cam + 208 + 80], xmm0
    movsd   xmm0, qword ptr [rip + bf_neg2]
    movsd   qword ptr [rip + bf_cam + 208 + 88], xmm0
    # basis right=(1,0,0), up=(0,1,0), fwd=(0,0,-1)
    movsd   xmm0, qword ptr [rip + bf_one]
    movsd   qword ptr [rip + bf_cam + 488], xmm0
    movsd   qword ptr [rip + bf_cam + 512 + 8], xmm0
    movsd   xmm0, qword ptr [rip + bf_negone]
    movsd   qword ptr [rip + bf_cam + 464 + 16], xmm0
    # Fill fb/zbuf with varied values
    lea     rbx, [rip + bf_fb]
    lea     r15, [rip + bf_zb]
    xor     ecx, ecx
.Lfill:
    cmp     ecx, N
    jge     .Lfill_done
    mov     eax, ecx
    imul    eax, eax, 2654435761
    mov     dword ptr [rbx + rcx*4], eax
    # depth float in [0.15, 0.85): 0.15 + ((i*37)%70)*0.01
    mov     eax, ecx
    imul    eax, eax, 37
    xor     edx, edx
    mov     esi, 70
    div     esi
    mov     eax, edx
    cvtsi2ss xmm0, eax
    mulss   xmm0, dword ptr [rip + bf_step]
    addss   xmm0, dword ptr [rip + bf_base]
    movss   dword ptr [r15 + rcx*4], xmm0
    inc     ecx
    jmp     .Lfill
.Lfill_done:
    call    bf_now
    mov     r12, rax
    xor     r13d, r13d
.Lloop:
    lea     rdi, [rip + bf_cam]
    lea     rsi, [rip + bf_fb]
    lea     rdx, [rip + bf_zb]
    mov     ecx, W
    mov     r8d, H
    lea     r9, [rip + bf_fog]
    call    fog_apply
    inc     r13d
    cmp     r13d, ITERS
    jb      .Lloop
    call    bf_now
    sub     rax, r12
    mov     r12, rax
    lea     rdi, [rip + bf_hdr]
    call    rt_print_cstr
    mov     edi, r12d
    call    rt_print_u32
    lea     rdi, [rip + bf_nl]
    call    rt_print_cstr
    mov     eax, 60
    xor     edi, edi
    syscall
bf_now:
    sub     rsp, 8
    mov     eax, 228
    mov     edi, 1
    lea     rsi, [rip + bf_ts]
    syscall
    mov     rax, qword ptr [rip + bf_ts]
    imul    rax, rax, 1000000000
    add     rax, qword ptr [rip + bf_ts + 8]
    add     rsp, 8
    ret
.section .rodata
.align 4
bf_base: .float 0.15
bf_step: .float 0.01
.section .note.GNU-stack,"",@progbits
