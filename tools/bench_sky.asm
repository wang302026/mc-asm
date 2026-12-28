.intel_syntax noprefix
.equ W, 320
.equ H, 240
.section .bss
.align 16
bsky_fb: .skip W*H*4
bsky_ts: .skip 16
.section .rodata
bsky_hdr: .asciz "world_render_fill_sky_500x320x240_ns="
.section .text
# Dummy stubs for unrelated world_render_frame dependencies.
.global mat4_transform_point
mat4_transform_point: ret
.global mth_floor_d
mth_floor_d: pxor xmm0, xmm0; ret
.global world_get_block
world_get_block: xor eax, eax; ret
.global voxelmesh_section
voxelmesh_section: xor eax, eax; ret
.global voxelmesh_section_textured
voxelmesh_section_textured: xor eax, eax; ret
.global _start
_start:
    and rsp, -16
    lea rdi, [rip+bsky_fb]
    mov esi, W
    mov edx, H
    mov ecx, 0x00123456
    mov r8d, 0x00abcdef
    call world_render_fill_sky
    call bsky_now
    mov r12, rax
    xor r13d, r13d
.Lloop:
    lea rdi, [rip+bsky_fb]
    mov esi, W
    mov edx, H
    mov ecx, 0x00123456
    mov r8d, 0x00abcdef
    call world_render_fill_sky
    inc r13d
    cmp r13d, 500
    jb .Lloop
    call bsky_now
    sub rax, r12
    mov r12, rax
    lea rdi, [rip+bsky_hdr]
    call rt_print_cstr
    mov edi, r12d
    call rt_print_u32
    lea rdi, [rip+s_newline]
    call rt_print_cstr
    mov eax,60
    xor edi,edi
    syscall
bsky_now:
    sub rsp,8
    mov eax,228
    mov edi,1
    lea rsi,[rip+bsky_ts]
    syscall
    mov rax,[rip+bsky_ts]
    imul rax,rax,1000000000
    add rax,[rip+bsky_ts+8]
    add rsp,8
    ret
.global gui_blend_pixel
gui_blend_pixel: ret
.section .note.GNU-stack,"",@progbits

