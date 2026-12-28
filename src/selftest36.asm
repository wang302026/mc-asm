.intel_syntax noprefix

# ===========================================================================
# Slice 36 self-test: 27-slot backpack screen (toggle, panel, textured items,
# stack counts, empty slots, closing restores the world view).
# ===========================================================================

.equ T36_CL_FB, 24
.equ T36_CL_W, 40
.equ T36_CL_H, 44

.section .bss
.align 16
t36_client: .skip 704
t36_inv:    .skip 1408
t36_player: .skip 64
t36_fb:     .skip 360*200*4

.section .rodata
.align 8
n36_tog_null:  .asciz "s36.inv.toggle.null0"
n36_tog_on:    .asciz "s36.inv.toggle.on1"
n36_tog_off:   .asciz "s36.inv.toggle.off0"
n36_tog_on2:   .asciz "s36.inv.toggle.on1b"
n36_panel:     .asciz "s36.screen.panel.color"
n36_icon:      .asciz "s36.screen.slot9.texture"
n36_digits:    .asciz "s36.screen.slot9.count.white"
n36_empty:     .asciz "s36.screen.slot18.empty"
n36_close:     .asciz "s36.inv.close.returns0"
n36_closed_px: .asciz "s36.closed.background.restored"

.macro T36_EQ exp, lbl
    mov     edi, eax
    mov     esi, \exp
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.text
.global selftest36_main
.type selftest36_main, @function
selftest36_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16

    xor     edi, edi
    call    client_toggle_inventory
    T36_EQ  0, n36_tog_null

    # fake player/inventory + two main-slot stacks
    lea     rdi, [rip + t36_player]
    xor     esi, esi
    mov     edx, 64
    call    rt_memset
    lea     rdi, [rip + t36_inv]
    xor     esi, esi
    mov     edx, 1328
    call    rt_memset
    lea     rax, [rip + t36_inv]
    mov     qword ptr [rip + t36_player + 8], rax
    lea     rdi, [rip + t36_player]
    call    ph_inventory_init
    lea     rbx, [rip + t36_inv]
    mov     dword ptr [rbx + 9*32 + 0], 310
    mov     dword ptr [rbx + 9*32 + 4], 5
    mov     dword ptr [rbx + 10*32 + 0], 311
    mov     dword ptr [rbx + 10*32 + 4], 12

    lea     rdi, [rip + t36_client]
    xor     esi, esi
    mov     edx, 688
    call    rt_memset
    lea     rax, [rip + t36_fb]
    mov     qword ptr [rip + t36_client + T36_CL_FB], rax
    mov     dword ptr [rip + t36_client + T36_CL_W], 360
    mov     dword ptr [rip + t36_client + T36_CL_H], 200
    lea     rdi, [rip + t36_client]
    call    client_enable_hud
    lea     rdi, [rip + t36_client]
    lea     rsi, [rip + t36_inv]
    call    client_set_inventory
    lea     rdi, [rip + t36_client]
    call    client_toggle_inventory
    T36_EQ  1, n36_tog_on
    lea     rdi, [rip + t36_client]
    call    client_toggle_inventory
    T36_EQ  0, n36_tog_off
    lea     rdi, [rip + t36_client]
    call    client_toggle_inventory
    T36_EQ  1, n36_tog_on2

    lea     rdi, [rip + t36_fb]
    mov     ecx, 360*200
    mov     eax, 0x00112233
    rep stosd
    lea     rdi, [rip + t36_client]
    call    client_paint_hud
    lea     r12, [rip + t36_fb]
    # panel centered x0=(360-176)/2=92,y0=(200-166)/2=17; panel bg local (150,70) -> (242,87)
    mov     eax, dword ptr [r12 + (87*360+242)*4]
    T36_EQ  0x00c6c6c6, n36_panel
    # slot9 (row0 col0): x=92+8=100,y=17+84=101; dirt icon center (108,109)=0x483322
    mov     eax, dword ptr [r12 + (109*360+108)*4]
    T36_EQ  0x00483322, n36_icon
    # count "5" white pixels: x=100+17-6=111,y=101+9=110
    xor     r14d, r14d
    mov     ecx, 109
.Lt36_dy:
    cmp     ecx, 119
    jg      .Lt36_d_done
    mov     edx, 108
.Lt36_dx:
    cmp     edx, 119
    jg      .Lt36_d_xdone
    mov     eax, ecx
    imul    eax, 360
    add     eax, edx
    cmp     dword ptr [r12 + rax*4], 0x00ffffff
    jne     .Lt36_d_next
    inc     r14d
.Lt36_d_next:
    inc     edx
    jmp     .Lt36_dx
.Lt36_d_xdone:
    inc     ecx
    jmp     .Lt36_dy
.Lt36_d_done:
    cmp     r14d, 2
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n36_digits]
    call    rt_check_eq
    # empty slot18 (row1 col0): local (16,110) -> screen (108,127) = official 0x8B8B8B
    mov     eax, dword ptr [r12 + (127*360+108)*4]
    T36_EQ  0x008b8b8b, n36_empty

    # close the screen and verify the panel area returns to background
    lea     rdi, [rip + t36_client]
    call    client_toggle_inventory
    T36_EQ  0, n36_close
    lea     rdi, [rip + t36_fb]
    mov     ecx, 360*200
    mov     eax, 0x00112233
    rep stosd
    lea     rdi, [rip + t36_client]
    call    client_paint_hud
    mov     eax, dword ptr [r12 + (87*360+242)*4]
    T36_EQ  0x00112233, n36_closed_px

    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
