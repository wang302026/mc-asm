.intel_syntax noprefix

# ===========================================================================
# Slice 35 self-test: survival hotbar inventory (init/add/consume),
# HUD item counts, selected-block tooltip and textured held block.
# ===========================================================================

.equ T35_CL_FB, 24
.equ T35_CL_W, 40
.equ T35_CL_H, 44

.section .bss
.align 16
t35_client: .skip 704
t35_inv:    .skip 1408
t35_player: .skip 64
t35_fb:     .skip 360*140*4

.section .rodata
.align 8
n35_init:       .asciz "s35.inv.init.1"
n35_init_null:  .asciz "s35.inv.init.null0"
n35_id0:        .asciz "s35.inv.slot0.grass"
n35_id1:        .asciz "s35.inv.slot1.dirt"
n35_id2:        .asciz "s35.inv.slot2.stone"
n35_id3:        .asciz "s35.inv.slot3.log"
n35_id4:        .asciz "s35.inv.slot4.leaves"
n35_id5:        .asciz "s35.inv.slot5.sand"
n35_id6:        .asciz "s35.inv.slot6.snow"
n35_id7:        .asciz "s35.inv.slot7.gravel"
n35_id8:        .asciz "s35.inv.slot8.clay"
n35_cnt32:      .asciz "s35.inv.hotbar.count32"
n35_slot9:      .asciz "s35.inv.slot9.empty"
n35_add_null:   .asciz "s35.inv.add.null0"
n35_add_zero:   .asciz "s35.inv.add.item0.0"
n35_add_merge:  .asciz "s35.inv.add.merge33"
n35_add_new:    .asciz "s35.inv.add.newslot.item"
n35_add_newc:   .asciz "s35.inv.add.newslot.count7"
n35_add_clamp:  .asciz "s35.inv.add.clamp64"
n35_add_full:   .asciz "s35.inv.add.full0"
n35_setinv:     .asciz "s35.client.set_inventory1"
n35_held:       .asciz "s35.hud.held.pixels>100"
n35_tip:        .asciz "s35.hud.tooltip.white>10"
n35_digits:     .asciz "s35.hud.count.white>5"
n35_held_empty: .asciz "s35.hud.empty.held.hidden"
n35_icon_empty: .asciz "s35.hud.empty.icon.hidden"
n35_pi_null:    .asciz "s35.place_item.null.-1"
n35_pi_zero:    .asciz "s35.place_item.state0.-1"

.macro T35_EQ exp, lbl
    mov     edi, eax
    mov     esi, \exp
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.text
.global selftest35_main
.type selftest35_main, @function
selftest35_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16

    # ---- fake player -> inventory init ----
    lea     rdi, [rip + t35_player]
    xor     esi, esi
    mov     edx, 64
    call    rt_memset
    lea     rdi, [rip + t35_inv]
    xor     esi, esi
    mov     edx, 1328
    call    rt_memset
    lea     rax, [rip + t35_inv]
    mov     qword ptr [rip + t35_player + 8], rax

    xor     edi, edi
    call    ph_inventory_init
    T35_EQ  0, n35_init_null
    lea     rdi, [rip + t35_player]
    call    ph_inventory_init
    T35_EQ  1, n35_init

    lea     rbx, [rip + t35_inv]
    mov     eax, dword ptr [rbx + 0*32 + 0]
    T35_EQ  6, n35_id0
    mov     eax, dword ptr [rbx + 1*32 + 0]
    T35_EQ  310, n35_id1
    mov     eax, dword ptr [rbx + 2*32 + 0]
    T35_EQ  311, n35_id2
    mov     eax, dword ptr [rbx + 3*32 + 0]
    T35_EQ  300, n35_id3
    mov     eax, dword ptr [rbx + 4*32 + 0]
    T35_EQ  301, n35_id4
    mov     eax, dword ptr [rbx + 5*32 + 0]
    T35_EQ  4, n35_id5
    mov     eax, dword ptr [rbx + 6*32 + 0]
    T35_EQ  314, n35_id6
    mov     eax, dword ptr [rbx + 7*32 + 0]
    T35_EQ  313, n35_id7
    mov     eax, dword ptr [rbx + 8*32 + 0]
    T35_EQ  318, n35_id8
    xor     ecx, ecx
.Lt35_cnt_loop:
    cmp     ecx, 9
    jge     .Lt35_cnt_done
    mov     eax, ecx
    shl     rax, 5
    cmp     dword ptr [rbx + rax + 4], 32
    jne     .Lt35_cnt_bad
    inc     ecx
    jmp     .Lt35_cnt_loop
.Lt35_cnt_bad:
    xor     eax, eax
    jmp     .Lt35_cnt_store
.Lt35_cnt_done:
    mov     eax, 1
.Lt35_cnt_store:
    T35_EQ  1, n35_cnt32
    mov     eax, dword ptr [rbx + 9*32 + 4]
    T35_EQ  0, n35_slot9

    # ---- add_item argument validation / merge / fallback / clamp / full ----
    xor     edi, edi
    mov     esi, 310
    mov     edx, 1
    call    ph_inventory_add_item
    T35_EQ  0, n35_add_null
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 1
    call    ph_inventory_add_item
    T35_EQ  0, n35_add_zero

    mov     rdi, rbx
    mov     esi, 310
    mov     edx, 1
    call    ph_inventory_add_item
    mov     eax, dword ptr [rbx + 1*32 + 4]
    T35_EQ  33, n35_add_merge

    # fill hotbar stacks full, then add a new item -> main slot 9
    lea     rdi, [rip + t35_inv]
    xor     esi, esi
    mov     edx, 1328
    call    rt_memset
    xor     ecx, ecx
.Lt35_fill_hot:
    cmp     ecx, 9
    jge     .Lt35_fill_hot_done
    mov     eax, ecx
    shl     rax, 5
    mov     dword ptr [rbx + rax + 0], 310
    mov     dword ptr [rbx + rax + 4], 64
    inc     ecx
    jmp     .Lt35_fill_hot
.Lt35_fill_hot_done:
    mov     rdi, rbx
    mov     esi, 300
    mov     edx, 7
    call    ph_inventory_add_item
    mov     eax, dword ptr [rbx + 9*32 + 0]
    T35_EQ  300, n35_add_new
    mov     eax, dword ptr [rbx + 9*32 + 4]
    T35_EQ  7, n35_add_newc

    # clamp at 64
    lea     rdi, [rip + t35_inv]
    xor     esi, esi
    mov     edx, 1328
    call    rt_memset
    mov     dword ptr [rbx + 0], 310
    mov     dword ptr [rbx + 4], 63
    mov     rdi, rbx
    mov     esi, 310
    mov     edx, 5
    call    ph_inventory_add_item
    mov     eax, dword ptr [rbx + 4]
    T35_EQ  64, n35_add_clamp

    # full inventory (36 stacks of 64) rejects a new item
    xor     ecx, ecx
.Lt35_fill_all:
    cmp     ecx, 36
    jge     .Lt35_fill_all_done
    mov     eax, ecx
    shl     rax, 5
    mov     dword ptr [rbx + rax + 0], 310
    mov     dword ptr [rbx + rax + 4], 64
    inc     ecx
    jmp     .Lt35_fill_all
.Lt35_fill_all_done:
    mov     rdi, rbx
    mov     esi, 999
    mov     edx, 1
    call    ph_inventory_add_item
    T35_EQ  0, n35_add_full

    # ---- HUD with live inventory ----
    lea     rdi, [rip + t35_inv]
    xor     esi, esi
    mov     edx, 1328
    call    rt_memset
    lea     rdi, [rip + t35_player]
    call    ph_inventory_init
    lea     rdi, [rip + t35_client]
    xor     esi, esi
    mov     edx, 688
    call    rt_memset
    lea     rax, [rip + t35_fb]
    mov     qword ptr [rip + t35_client + T35_CL_FB], rax
    mov     dword ptr [rip + t35_client + T35_CL_W], 360
    mov     dword ptr [rip + t35_client + T35_CL_H], 140
    lea     rdi, [rip + t35_client]
    call    client_enable_hud
    lea     rdi, [rip + t35_client]
    lea     rsi, [rip + t35_inv]
    call    client_set_inventory
    T35_EQ  1, n35_setinv
    lea     rdi, [rip + t35_fb]
    mov     ecx, 360*140
    mov     eax, 0x00102030
    rep stosd
    lea     rdi, [rip + t35_client]
    call    client_paint_hud
    lea     r12, [rip + t35_fb]
    # held block region: x 282..338, y 52..116
    xor     r13d, r13d
    mov     ecx, 52
.Lt35_held_y:
    cmp     ecx, 116
    jg      .Lt35_held_done
    mov     edx, 282
.Lt35_held_x:
    cmp     edx, 338
    jg      .Lt35_held_xdone
    mov     eax, ecx
    imul    eax, 360
    add     eax, edx
    cmp     dword ptr [r12 + rax*4], 0x00102030
    je      .Lt35_held_next
    inc     r13d
.Lt35_held_next:
    inc     edx
    jmp     .Lt35_held_x
.Lt35_held_xdone:
    inc     ecx
    jmp     .Lt35_held_y
.Lt35_held_done:
    cmp     r13d, 100
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n35_held]
    call    rt_check_eq
    # tooltip "Grass Block" centered (x 150..210, y 95..103), exact white
    xor     r14d, r14d
    mov     ecx, 95
.Lt35_tip_y:
    cmp     ecx, 103
    jg      .Lt35_tip_done
    mov     edx, 150
.Lt35_tip_x:
    cmp     edx, 210
    jg      .Lt35_tip_xdone
    mov     eax, ecx
    imul    eax, 360
    add     eax, edx
    cmp     dword ptr [r12 + rax*4], 0x00ffffff
    jne     .Lt35_tip_next
    inc     r14d
.Lt35_tip_next:
    inc     edx
    jmp     .Lt35_tip_x
.Lt35_tip_xdone:
    inc     ecx
    jmp     .Lt35_tip_y
.Lt35_tip_done:
    cmp     r14d, 10
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n35_tip]
    call    rt_check_eq
    # slot0 count "32": width 12 at x=92+17-12=97, y=121+9=130
    xor     r14d, r14d
    mov     ecx, 130
.Lt35_dig_y:
    cmp     ecx, 138
    jg      .Lt35_dig_done
    mov     edx, 96
.Lt35_dig_x:
    cmp     edx, 110
    jg      .Lt35_dig_xdone
    mov     eax, ecx
    imul    eax, 360
    add     eax, edx
    cmp     dword ptr [r12 + rax*4], 0x00ffffff
    jne     .Lt35_dig_next
    inc     r14d
.Lt35_dig_next:
    inc     edx
    jmp     .Lt35_dig_x
.Lt35_dig_xdone:
    inc     ecx
    jmp     .Lt35_dig_y
.Lt35_dig_done:
    cmp     r14d, 5
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n35_digits]
    call    rt_check_eq

    # empty selected slot: held block hidden, slot0 icon hidden
    mov     dword ptr [rbx + 4], 0
    lea     rdi, [rip + t35_fb]
    mov     ecx, 360*140
    mov     eax, 0x00102030
    rep stosd
    lea     rdi, [rip + t35_client]
    call    client_paint_hud
    xor     r13d, r13d
    mov     ecx, 52
.Lt35_eh_y:
    cmp     ecx, 116
    jg      .Lt35_eh_done
    mov     edx, 282
.Lt35_eh_x:
    cmp     edx, 338
    jg      .Lt35_eh_xdone
    mov     eax, ecx
    imul    eax, 360
    add     eax, edx
    cmp     dword ptr [r12 + rax*4], 0x00102030
    je      .Lt35_eh_next
    inc     r13d
.Lt35_eh_next:
    inc     edx
    jmp     .Lt35_eh_x
.Lt35_eh_xdone:
    inc     ecx
    jmp     .Lt35_eh_y
.Lt35_eh_done:
    mov     eax, r13d
    T35_EQ  0, n35_held_empty
    # slot0 interior (100,129): official hotbar tile (39,37,5,a=186) over 0x102030
    mov     eax, dword ptr [r12 + (129*360+100)*4]
    T35_EQ  0x00212411, n35_icon_empty

    # ---- place_item validation ----
    xor     edi, edi
    mov     esi, 311
    call    play_session_place_item
    T35_EQ  -1, n35_pi_null
    mov     rdi, qword ptr [rip + t32_session]
    xor     esi, esi
    call    play_session_place_item
    T35_EQ  -1, n35_pi_zero

    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
