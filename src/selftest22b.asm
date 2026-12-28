.intel_syntax noprefix

# Slice 22 self-test: world_render_fill_sky bit-exact + face color optimized /255.

.section .bss
.align 16
t22b_fb: .skip 256

.section .rodata
t22b_c1: .asciz "sky.forward.row0"
t22b_c2: .asciz "sky.forward.row1"
t22b_c3: .asciz "sky.forward.row2"
t22b_c4: .asciz "sky.reverse.row0"
t22b_c5: .asciz "sky.reverse.row1"
t22b_c6: .asciz "sky.reverse.row2"
t22b_c7: .asciz "sky.h1.color"
t22b_c8: .asciz "sky.7x5.y0"
t22b_c9: .asciz "sky.7x5.y1"
t22b_c10: .asciz "sky.7x5.y2"
t22b_c11: .asciz "sky.7x5.y3"
t22b_c12: .asciz "sky.7x5.y4"
t22b_c13: .asciz "sky.null.0"
t22b_c14: .asciz "sky.w0.0"
t22b_c15: .asciz "sky.h0.0"
t22b_c16: .asciz "face.state1.up"
t22b_c17: .asciz "face.state2.down"
t22b_c18: .asciz "face.state5.south"
t22b_c19: .asciz "face.badface.0"
t22b_c20: .asciz "face.hash16"
t22b_c21: .asciz "face.state1.up.again"

.section .text
.macro CK22B off, want, lbl
    mov     edi, dword ptr [rip + t22b_fb + \off]
    mov     esi, \want
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro SKY22 w, h, top, bot
    lea     rdi, [rip + t22b_fb]
    mov     esi, \w
    mov     edx, \h
    mov     ecx, \top
    mov     r8d, \bot
    call    world_render_fill_sky
.endm

.macro FC22 state, face, want, lbl
    mov     edi, \state
    mov     esi, \face
    call    world_render_face_color
    mov     edi, eax
    mov     esi, \want
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.global selftest22b_main
.type selftest22b_main, @function
selftest22b_main:
    sub     rsp, 8

    # forward 4x3 black -> white
    SKY22 4, 3, 0x000000, 0xffffff
    CK22B 0, 0x000000, t22b_c1
    CK22B 16, 0x7f7f7f, t22b_c2
    CK22B 32, 0xffffff, t22b_c3
    # reverse 4x3 white -> black (original adjustment yields 0x010101 at bottom)
    SKY22 4, 3, 0xffffff, 0x000000
    CK22B 0, 0xffffff, t22b_c4
    CK22B 16, 0x818181, t22b_c5
    CK22B 32, 0x010101, t22b_c6
    # h=1 constant top
    SKY22 4, 1, 0x112233, 0x445566
    CK22B 0, 0x112233, t22b_c7
    CK22B 12, 0x112233, t22b_c7
    # 7x5 gradient rows
    SKY22 7, 5, 0x123456, 0xabcdef
    CK22B 0, 0x123456, t22b_c8
    CK22B 28, 0x37597b, t22b_c9
    CK22B 56, 0x5e80a2, t22b_c10
    CK22B 84, 0x84a6c8, t22b_c11
    CK22B 112, 0xabcdef, t22b_c12

    xor     edi, edi
    mov     esi, 4
    mov     edx, 3
    xor     ecx, ecx
    xor     r8d, r8d
    call    world_render_fill_sky
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + t22b_c13]
    call    rt_check_eq
    lea     rdi, [rip + t22b_fb]
    xor     esi, esi
    mov     edx, 3
    call    world_render_fill_sky
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + t22b_c14]
    call    rt_check_eq
    lea     rdi, [rip + t22b_fb]
    mov     esi, 4
    xor     edx, edx
    call    world_render_fill_sky
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + t22b_c15]
    call    rt_check_eq

    FC22 1, 1, 0x7f7f7f, t22b_c16
    FC22 2, 0, 0x717f8c, t22b_c17
    FC22 5, 2, 0xbe983f, t22b_c18
    FC22 1, 6, 0, t22b_c19
    FC22 16, 1, 0xe377db, t22b_c20
    FC22 1, 1, 0x7f7f7f, t22b_c21

    add     rsp, 8
    ret

.section .note.GNU-stack,"",@progbits
