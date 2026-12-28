.intel_syntax noprefix

# Slice 20 self-test: hotbar + block_place + debug_overlay

.section .bss
.align 16
t20g_hb:      .skip 320
t20g_stack:   .skip 32
t20g_stack2:  .skip 32
t20g_out3:    .skip 12
t20g_ctx:     .skip 48
t20g_ctx2:    .skip 48
t20g_table:   .skip 8
t20g_buf:     .skip 128
t20g_fb:      .skip 128 * 48 * 4

.section .rodata
.align 16
t20g_abs:
    .quad 0x7fffffffffffffff
    .quad 0x7fffffffffffffff
t20g_coords:  .double 1.5, 2.25, -3.0
t20g_c12345:  .asciz "12345"
t20g_cu32max: .asciz "4294967295"
t20g_cu32big: .asciz "4000000000"
t20g_cneg123: .asciz "-123"
t20g_cintmin: .asciz "-2147483648"
t20g_c000:    .asciz "0"
t20g_cf000:   .asciz "0.00"
t20g_cf150:   .asciz "1.50"
t20g_cf123:   .asciz "1.23"
t20g_cf124:   .asciz "1.24"
t20g_cfm250:  .asciz "-2.50"
t20g_cf100:   .asciz "100.00"
t20g_ccoords: .asciz "X: 1.50 Y: 2.25 Z: -3.00"

n20g_hb_init:     .asciz "hotbar.init.1"
n20g_hb_sel0:     .asciz "hotbar.selected.initial0"
n20g_hb_dirty1:   .asciz "hotbar.dirty.initial1"
n20g_hb_clr:      .asciz "hotbar.clear_dirty.previous1"
n20g_hb_dirty0:   .asciz "hotbar.dirty.after0"
n20g_hb_sel4:     .asciz "hotbar.set_selected.4"
n20g_hb_selget4:  .asciz "hotbar.selected.4"
n20g_hb_sel9:     .asciz "hotbar.set_selected.9.reject"
n20g_hb_selneg:   .asciz "hotbar.set_selected.-1.reject"
n20g_hb_selstill4:.asciz "hotbar.selected.still4"
n20g_hb_scroll1:  .asciz "hotbar.scroll.+1.5"
n20g_hb_scroll2:  .asciz "hotbar.scroll.-2.3"
n20g_hb_scroll3:  .asciz "hotbar.scroll.+10.wrap4"
n20g_hb_set0:     .asciz "hotbar.set_slot.0.1"
n20g_hb_slot0:    .asciz "hotbar.slot.0.nonnull"
n20g_hb_ss:       .asciz "hotbar.selected_stack.nonnull"
n20g_hb_cnt1:     .asciz "hotbar.count.1"
n20g_hb_copyid:   .asciz "hotbar.set_slot.copies.item5"
n20g_hb_set8:     .asciz "hotbar.set_slot.8.1"
n20g_hb_cnt2:     .asciz "hotbar.count.2"
n20g_hb_swap:     .asciz "hotbar.swap.0.8.1"
n20g_hb_s0id:     .asciz "hotbar.slot0.after_swap.item102"
n20g_hb_s8id:     .asciz "hotbar.slot8.after_swap.item5"
n20g_hb_swapbad:  .asciz "hotbar.swap.9.0.reject"
n20g_hb_clear8:   .asciz "hotbar.clear_slot.8.1"
n20g_hb_cnt1b:    .asciz "hotbar.count.after_clear1"
n20g_hb_cons2:    .asciz "hotbar.consume.2.rem2"
n20g_hb_cons2b:   .asciz "hotbar.consume.2.rem0"
n20g_hb_empty:    .asciz "hotbar.slot0.empty.after_consume"
n20g_hb_consbad:  .asciz "hotbar.consume.empty.-1"
n20g_hb_cons0:    .asciz "hotbar.consume.0.-1"
n20g_hb_badidx:   .asciz "hotbar.set_slot.9.0"
n20g_hb_nullsel:  .asciz "hotbar.selected.null.-1"
n20g_hb_nullcons: .asciz "hotbar.consume.null.-1"

n20g_pn0x:        .asciz "place.normal.0.x0"
n20g_pn0y:        .asciz "place.normal.0.y-1"
n20g_pn1y:        .asciz "place.normal.1.y1"
n20g_pn2z:        .asciz "place.normal.2.z-1"
n20g_pn3z:        .asciz "place.normal.3.z1"
n20g_pn4x:        .asciz "place.normal.4.x-1"
n20g_pn5x:        .asciz "place.normal.5.x1"
n20g_pnbad:       .asciz "place.normal.6.reject"
n20g_pnnull:      .asciz "place.normal.null.reject"
n20g_ctxbad:      .asciz "place.context.badface.reject"
n20g_ctxnull:     .asciz "place.context.null.reject"
n20g_ctxok:       .asciz "place.context.init.1"
n20g_ctx_tx:      .asciz "place.context.target.x10"
n20g_ctx_ty:      .asciz "place.context.target.y21"
n20g_ctx_tz:      .asciz "place.context.target.z30"
n20g_ctxptr:      .asciz "place.context.target_ptr.nonnull"
n20g_ctxget:      .asciz "place.context.get_target.1"
n20g_ctxgy:       .asciz "place.context.get_target.y21"
n20g_ctxface0:    .asciz "place.context.face0.y19"
n20g_ctxface4:    .asciz "place.context.face4.x9"
n20g_ctxface5:    .asciz "place.context.face5.x11"
n20g_ctxface2:    .asciz "place.context.face2.z29"
n20g_ctxface3:    .asciz "place.context.face3.z31"
n20g_ctxsneak:    .asciz "place.context.sneak.target_is_hit"
n20g_ctxunsneak:  .asciz "place.set_sneak.0.recomputes"
n20g_ctxsneak2:   .asciz "place.set_sneak.1.target_hit"
n20g_ctxsneakbad: .asciz "place.set_sneak.invalid.0"
n20g_repl_air:    .asciz "place.can_replace.air.1"
n20g_repl_water:  .asciz "place.can_replace.water.1"
n20g_repl_stone:  .asciz "place.can_replace.stone.0"
n20g_repl_grass:  .asciz "place.can_replace.grass.0"
n20g_repl_miss:   .asciz "place.can_replace.missing.0"
n20g_repl_null:   .asciz "place.can_replace.null.0"
n20g_check_ok:    .asciz "place.check.ok.1"
n20g_check_air:   .asciz "place.check.placed_air.0"
n20g_check_water: .asciz "place.check.placed_water.0"
n20g_check_tgtst: .asciz "place.check.target_stone.0"
n20g_check_hitw:  .asciz "place.check.hit_water.0"
n20g_check_hitm:  .asciz "place.check.hit_missing.0"
n20g_check_sneak: .asciz "place.check.sneak_target_hit.0"
n20g_check_inv:   .asciz "place.check.invalid_ctx.0"
n20g_check_null:  .asciz "place.check.null.ctx.0"

n20g_dec0:        .asciz "dbg.u64.zero"
n20g_dec12345:    .asciz "dbg.u64.12345"
n20g_decmax:      .asciz "dbg.u32.max"
n20g_decbig:      .asciz "dbg.u32.4000000000"
n20g_decneg:      .asciz "dbg.int.-123"
n20g_decmin:      .asciz "dbg.int.intmin"
n20g_decnull:     .asciz "dbg.u64.null.-1"
n20g_f0:          .asciz "dbg.fixed2.0.00"
n20g_f1:          .asciz "dbg.fixed2.1.50"
n20g_f2:          .asciz "dbg.fixed2.1.23"
n20g_f3:          .asciz "dbg.fixed2.1.24"
n20g_f4:          .asciz "dbg.fixed2.-2.50"
n20g_f5:          .asciz "dbg.fixed2.100.00"
n20g_fnull:       .asciz "dbg.fixed2.null.-1"
n20g_coords:      .asciz "dbg.format_coords.full"
n20g_coords_len:  .asciz "dbg.format_coords.len24"
n20g_draw_fps:    .asciz "dbg.draw_fps.positive"
n20g_draw_fps_bad:.asciz "dbg.draw_fps.null.-1"
n20g_draw_crd:    .asciz "dbg.draw_coords.positive"
n20g_draw_crd_bad:.asciz "dbg.draw_coords.null_coords.-1"

.section .text

.macro C20G reg, val, lbl
    mov     rdi, \reg
    mov     rsi, \val
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro GE64G reg, val, lbl
    mov     rdi, \reg
    mov     rsi, \val
    lea     rdx, [rip + \lbl]
    call    t20g_ge64
.endm

.macro STREQ buf, cstr, lbl
    lea     rdi, [rip + \buf]
    lea     rsi, [rip + \cstr]
    lea     rdx, [rip + \lbl]
    call    t20g_str_eq
.endm

.type t20g_ge64, @function
t20g_ge64:
    cmp     rdi, rsi
    setge   dil
    movzx   edi, dil
    mov     esi, 1
    sub     rsp, 8
    call    rt_check_eq
    add     rsp, 8
    ret

.type t20g_str_eq, @function
t20g_str_eq:
    mov     r8, rdx
    xor     ecx, ecx
.Lt20g_se_loop:
    mov     al, byte ptr [rdi + rcx]
    mov     dl, byte ptr [rsi + rcx]
    cmp     al, dl
    jne     .Lt20g_se_no
    test     al, al
    jz      .Lt20g_se_yes
    inc     rcx
    cmp     rcx, 120
    jb      .Lt20g_se_loop
.Lt20g_se_no:
    xor     edi, edi
    jmp     .Lt20g_se_call
.Lt20g_se_yes:
    mov     edi, 1
.Lt20g_se_call:
    mov     esi, 1
    mov     rdx, r8
    jmp     rt_check_eq

.global selftest20g_main
.type selftest20g_main, @function
selftest20g_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24

    # ---------------- hotbar ----------------
    lea     rdi, [rip + t20g_hb]
    call    hotbar_init
    C20G    rax, 1, n20g_hb_init
    lea     rdi, [rip + t20g_hb]
    call    hotbar_selected
    C20G    rax, 0, n20g_hb_sel0
    lea     rdi, [rip + t20g_hb]
    call    hotbar_is_dirty
    C20G    rax, 1, n20g_hb_dirty1
    lea     rdi, [rip + t20g_hb]
    call    hotbar_clear_dirty
    C20G    rax, 1, n20g_hb_clr
    lea     rdi, [rip + t20g_hb]
    call    hotbar_is_dirty
    C20G    rax, 0, n20g_hb_dirty0

    lea     rdi, [rip + t20g_hb]
    mov     esi, 4
    call    hotbar_set_selected
    C20G    rax, 1, n20g_hb_sel4
    lea     rdi, [rip + t20g_hb]
    call    hotbar_selected
    C20G    rax, 4, n20g_hb_selget4
    lea     rdi, [rip + t20g_hb]
    mov     esi, 9
    call    hotbar_set_selected
    C20G    rax, 0, n20g_hb_sel9
    lea     rdi, [rip + t20g_hb]
    mov     esi, -1
    call    hotbar_set_selected
    C20G    rax, 0, n20g_hb_selneg
    lea     rdi, [rip + t20g_hb]
    call    hotbar_selected
    C20G    rax, 4, n20g_hb_selstill4

    lea     rdi, [rip + t20g_hb]
    mov     esi, 1
    call    hotbar_scroll
    C20G    rax, 5, n20g_hb_scroll1
    lea     rdi, [rip + t20g_hb]
    mov     esi, -2
    call    hotbar_scroll
    C20G    rax, 3, n20g_hb_scroll2
    lea     rdi, [rip + t20g_hb]
    mov     esi, 10
    call    hotbar_scroll
    C20G    rax, 4, n20g_hb_scroll3

    # stack item5 count3 damage0
    lea     rdi, [rip + t20g_stack]
    xor     eax, eax
    mov     ecx, 4
.Lt20g_z1:
    mov     qword ptr [rdi + rax*8], 0
    inc     eax
    cmp     eax, ecx
    jb      .Lt20g_z1
    mov     dword ptr [rip + t20g_stack + 0], 5
    mov     dword ptr [rip + t20g_stack + 4], 3

    lea     rdi, [rip + t20g_hb]
    xor     esi, esi
    lea     rdx, [rip + t20g_stack]
    call    hotbar_set_slot
    C20G    rax, 1, n20g_hb_set0
    # mutate source, destination must stay copied
    mov     dword ptr [rip + t20g_stack + 0], 999
    lea     rdi, [rip + t20g_hb]
    xor     esi, esi
    call    hotbar_slot
    test    rax, rax
    setne   al
    movzx   eax, al
    C20G    rax, 1, n20g_hb_slot0
    lea     rdi, [rip + t20g_hb]
    call    hotbar_selected_stack
    test    rax, rax
    setne   al
    movzx   eax, al
    C20G    rax, 1, n20g_hb_ss
    lea     rdi, [rip + t20g_hb]
    call    hotbar_count_nonempty
    C20G    rax, 1, n20g_hb_cnt1
    lea     rdi, [rip + t20g_hb]
    xor     esi, esi
    call    hotbar_slot
    mov     edi, dword ptr [rax + 0]
    mov     esi, 5
    lea     rdx, [rip + n20g_hb_copyid]
    call    rt_check_eq
    # restore source to item5 count3 then put item102 count4 in slot8
    mov     dword ptr [rip + t20g_stack + 0], 5
    lea     rdi, [rip + t20g_hb]
    xor     esi, esi
    lea     rdx, [rip + t20g_stack]
    call    hotbar_set_slot
    mov     dword ptr [rip + t20g_stack2 + 0], 102
    mov     dword ptr [rip + t20g_stack2 + 4], 4
    lea     rdi, [rip + t20g_hb]
    mov     esi, 8
    lea     rdx, [rip + t20g_stack2]
    call    hotbar_set_slot
    C20G    rax, 1, n20g_hb_set8
    lea     rdi, [rip + t20g_hb]
    call    hotbar_count_nonempty
    C20G    rax, 2, n20g_hb_cnt2
    lea     rdi, [rip + t20g_hb]
    xor     esi, esi
    mov     edx, 8
    call    hotbar_swap
    C20G    rax, 1, n20g_hb_swap
    lea     rdi, [rip + t20g_hb]
    xor     esi, esi
    call    hotbar_slot
    mov     edi, dword ptr [rax + 0]
    mov     esi, 102
    lea     rdx, [rip + n20g_hb_s0id]
    call    rt_check_eq
    lea     rdi, [rip + t20g_hb]
    mov     esi, 8
    call    hotbar_slot
    mov     edi, dword ptr [rax + 0]
    mov     esi, 5
    lea     rdx, [rip + n20g_hb_s8id]
    call    rt_check_eq
    lea     rdi, [rip + t20g_hb]
    mov     esi, 9
    xor     edx, edx
    call    hotbar_swap
    C20G    rax, 0, n20g_hb_swapbad

    lea     rdi, [rip + t20g_hb]
    mov     esi, 8
    call    hotbar_clear_slot
    C20G    rax, 1, n20g_hb_clear8
    lea     rdi, [rip + t20g_hb]
    call    hotbar_count_nonempty
    C20G    rax, 1, n20g_hb_cnt1b

    # select slot 0 (item102 count4) then consume
    lea     rdi, [rip + t20g_hb]
    xor     esi, esi
    call    hotbar_set_selected
    lea     rdi, [rip + t20g_hb]
    mov     esi, 2
    call    hotbar_consume_selected
    C20G    rax, 2, n20g_hb_cons2
    lea     rdi, [rip + t20g_hb]
    mov     esi, 2
    call    hotbar_consume_selected
    C20G    rax, 0, n20g_hb_cons2b
    lea     rdi, [rip + t20g_hb]
    mov     esi, 4
    call    hotbar_slot
    mov     edi, dword ptr [rax + 4]
    xor     esi, esi
    lea     rdx, [rip + n20g_hb_empty]
    call    rt_check_eq
    lea     rdi, [rip + t20g_hb]
    mov     esi, 1
    call    hotbar_consume_selected
    mov     rdi, rax
    mov     rsi, -1
    lea     rdx, [rip + n20g_hb_consbad]
    call    rt_check_eq
    lea     rdi, [rip + t20g_hb]
    xor     esi, esi
    call    hotbar_consume_selected
    mov     rdi, rax
    mov     rsi, -1
    lea     rdx, [rip + n20g_hb_cons0]
    call    rt_check_eq
    lea     rdi, [rip + t20g_hb]
    mov     esi, 9
    lea     rdx, [rip + t20g_stack2]
    call    hotbar_set_slot
    C20G    rax, 0, n20g_hb_badidx
    xor     edi, edi
    call    hotbar_selected
    mov     rdi, rax
    mov     rsi, -1
    lea     rdx, [rip + n20g_hb_nullsel]
    call    rt_check_eq
    xor     edi, edi
    mov     esi, 1
    call    hotbar_consume_selected
    mov     rdi, rax
    mov     rsi, -1
    lea     rdx, [rip + n20g_hb_nullcons]
    call    rt_check_eq

    # ---------------- block_place ----------------
    xor     edi, edi
    lea     rsi, [rip + t20g_out3]
    call    place_face_normal
    C20G    rax, 1, n20g_pn0x
    mov     edi, dword ptr [rip + t20g_out3 + 0]
    xor     esi, esi
    lea     rdx, [rip + n20g_pn0x]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t20g_out3 + 4]
    mov     esi, -1
    lea     rdx, [rip + n20g_pn0y]
    call    rt_check_eq
    mov     edi, 1
    lea     rsi, [rip + t20g_out3]
    call    place_face_normal
    mov     edi, dword ptr [rip + t20g_out3 + 4]
    mov     esi, 1
    lea     rdx, [rip + n20g_pn1y]
    call    rt_check_eq
    mov     edi, 2
    lea     rsi, [rip + t20g_out3]
    call    place_face_normal
    mov     edi, dword ptr [rip + t20g_out3 + 8]
    mov     esi, -1
    lea     rdx, [rip + n20g_pn2z]
    call    rt_check_eq
    mov     edi, 3
    lea     rsi, [rip + t20g_out3]
    call    place_face_normal
    mov     edi, dword ptr [rip + t20g_out3 + 8]
    mov     esi, 1
    lea     rdx, [rip + n20g_pn3z]
    call    rt_check_eq
    mov     edi, 4
    lea     rsi, [rip + t20g_out3]
    call    place_face_normal
    mov     edi, dword ptr [rip + t20g_out3 + 0]
    mov     esi, -1
    lea     rdx, [rip + n20g_pn4x]
    call    rt_check_eq
    mov     edi, 5
    lea     rsi, [rip + t20g_out3]
    call    place_face_normal
    mov     edi, dword ptr [rip + t20g_out3 + 0]
    mov     esi, 1
    lea     rdx, [rip + n20g_pn5x]
    call    rt_check_eq
    mov     edi, 6
    lea     rsi, [rip + t20g_out3]
    call    place_face_normal
    C20G    rax, 0, n20g_pnbad
    xor     edi, edi
    xor     esi, esi
    call    place_face_normal
    C20G    rax, 0, n20g_pnnull

    # context: hit (10,20,30), face 1 (+Y), no sneak
    lea     rdi, [rip + t20g_ctx]
    mov     esi, 10
    mov     edx, 20
    mov     ecx, 30
    mov     r8d, 1
    xor     r9d, r9d
    call    place_context_init
    C20G    rax, 1, n20g_ctxok
    mov     edi, dword ptr [rip + t20g_ctx + 20]
    mov     esi, 10
    lea     rdx, [rip + n20g_ctx_tx]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t20g_ctx + 24]
    mov     esi, 21
    lea     rdx, [rip + n20g_ctx_ty]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t20g_ctx + 28]
    mov     esi, 30
    lea     rdx, [rip + n20g_ctx_tz]
    call    rt_check_eq
    lea     rdi, [rip + t20g_ctx]
    call    place_context_target_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    C20G    rax, 1, n20g_ctxptr
    lea     rdi, [rip + t20g_ctx]
    lea     rsi, [rip + t20g_out3]
    call    place_context_get_target
    C20G    rax, 1, n20g_ctxget
    mov     edi, dword ptr [rip + t20g_out3 + 4]
    mov     esi, 21
    lea     rdx, [rip + n20g_ctxgy]
    call    rt_check_eq

    # face variations
    lea     rdi, [rip + t20g_ctx]
    mov     esi, 10
    mov     edx, 20
    mov     ecx, 30
    xor     r8d, r8d
    xor     r9d, r9d
    call    place_context_init
    mov     edi, dword ptr [rip + t20g_ctx + 24]
    mov     esi, 19
    lea     rdx, [rip + n20g_ctxface0]
    call    rt_check_eq
    lea     rdi, [rip + t20g_ctx]
    mov     esi, 10
    mov     edx, 20
    mov     ecx, 30
    mov     r8d, 4
    xor     r9d, r9d
    call    place_context_init
    mov     edi, dword ptr [rip + t20g_ctx + 20]
    mov     esi, 9
    lea     rdx, [rip + n20g_ctxface4]
    call    rt_check_eq
    lea     rdi, [rip + t20g_ctx]
    mov     esi, 10
    mov     edx, 20
    mov     ecx, 30
    mov     r8d, 5
    xor     r9d, r9d
    call    place_context_init
    mov     edi, dword ptr [rip + t20g_ctx + 20]
    mov     esi, 11
    lea     rdx, [rip + n20g_ctxface5]
    call    rt_check_eq
    lea     rdi, [rip + t20g_ctx]
    mov     esi, 10
    mov     edx, 20
    mov     ecx, 30
    mov     r8d, 2
    xor     r9d, r9d
    call    place_context_init
    mov     edi, dword ptr [rip + t20g_ctx + 28]
    mov     esi, 29
    lea     rdx, [rip + n20g_ctxface2]
    call    rt_check_eq
    lea     rdi, [rip + t20g_ctx]
    mov     esi, 10
    mov     edx, 20
    mov     ecx, 30
    mov     r8d, 3
    xor     r9d, r9d
    call    place_context_init
    mov     edi, dword ptr [rip + t20g_ctx + 28]
    mov     esi, 31
    lea     rdx, [rip + n20g_ctxface3]
    call    rt_check_eq

    # sneak
    lea     rdi, [rip + t20g_ctx]
    mov     esi, 10
    mov     edx, 20
    mov     ecx, 30
    mov     r8d, 1
    mov     r9d, 1
    call    place_context_init
    mov     edi, dword ptr [rip + t20g_ctx + 24]
    mov     esi, 20
    lea     rdx, [rip + n20g_ctxsneak]
    call    rt_check_eq
    lea     rdi, [rip + t20g_ctx]
    xor     esi, esi
    call    place_context_set_sneak
    C20G    rax, 1, n20g_ctxunsneak
    mov     edi, dword ptr [rip + t20g_ctx + 24]
    mov     esi, 21
    lea     rdx, [rip + n20g_ctxunsneak]
    call    rt_check_eq
    lea     rdi, [rip + t20g_ctx]
    mov     esi, 1
    call    place_context_set_sneak
    C20G    rax, 1, n20g_ctxsneak2
    mov     edi, dword ptr [rip + t20g_ctx + 24]
    mov     esi, 20
    lea     rdx, [rip + n20g_ctxsneak2]
    call    rt_check_eq
    lea     rdi, [rip + t20g_ctx2]
    call    place_context_set_sneak
    C20G    rax, 0, n20g_ctxsneakbad

    lea     rdi, [rip + t20g_ctx]
    mov     esi, 10
    mov     edx, 20
    mov     ecx, 30
    mov     r8d, 6
    xor     r9d, r9d
    call    place_context_init
    C20G    rax, 0, n20g_ctxbad
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    xor     r8d, r8d
    xor     r9d, r9d
    call    place_context_init
    C20G    rax, 0, n20g_ctxnull

    # table
    call    bb_builtin_table
    mov     qword ptr [rip + t20g_table], rax
    mov     rdi, rax
    xor     esi, esi
    call    place_can_replace
    C20G    rax, 1, n20g_repl_air
    mov     rdi, qword ptr [rip + t20g_table]
    mov     esi, 3
    call    place_can_replace
    C20G    rax, 1, n20g_repl_water
    mov     rdi, qword ptr [rip + t20g_table]
    mov     esi, 1
    call    place_can_replace
    C20G    rax, 0, n20g_repl_stone
    mov     rdi, qword ptr [rip + t20g_table]
    mov     esi, 6
    call    place_can_replace
    C20G    rax, 0, n20g_repl_grass
    mov     rdi, qword ptr [rip + t20g_table]
    mov     esi, 99
    call    place_can_replace
    C20G    rax, 0, n20g_repl_miss
    xor     edi, edi
    mov     esi, 0
    call    place_can_replace
    C20G    rax, 0, n20g_repl_null

    # place_check: ctx hit(10,20,30) face +Y -> target(10,21,30)
    lea     rdi, [rip + t20g_ctx]
    mov     esi, 10
    mov     edx, 20
    mov     ecx, 30
    mov     r8d, 1
    xor     r9d, r9d
    call    place_context_init
    lea     rdi, [rip + t20g_ctx]
    mov     rsi, qword ptr [rip + t20g_table]
    mov     edx, 1          # placed stone
    xor     ecx, ecx        # target air
    mov     r8d, 1          # hit stone
    call    place_check
    C20G    rax, 1, n20g_check_ok
    lea     rdi, [rip + t20g_ctx]
    mov     rsi, qword ptr [rip + t20g_table]
    xor     edx, edx        # placed air
    xor     ecx, ecx
    mov     r8d, 1
    call    place_check
    C20G    rax, 0, n20g_check_air
    lea     rdi, [rip + t20g_ctx]
    mov     rsi, qword ptr [rip + t20g_table]
    mov     edx, 3          # placed water
    xor     ecx, ecx
    mov     r8d, 1
    call    place_check
    C20G    rax, 0, n20g_check_water
    lea     rdi, [rip + t20g_ctx]
    mov     rsi, qword ptr [rip + t20g_table]
    mov     edx, 1
    mov     ecx, 1          # target stone
    mov     r8d, 1
    call    place_check
    C20G    rax, 0, n20g_check_tgtst
    lea     rdi, [rip + t20g_ctx]
    mov     rsi, qword ptr [rip + t20g_table]
    mov     edx, 1
    xor     ecx, ecx
    mov     r8d, 3          # hit water
    call    place_check
    C20G    rax, 0, n20g_check_hitw
    lea     rdi, [rip + t20g_ctx]
    mov     rsi, qword ptr [rip + t20g_table]
    mov     edx, 1
    xor     ecx, ecx
    mov     r8d, 99
    call    place_check
    C20G    rax, 0, n20g_check_hitm
    # sneak at hit stone -> target stone -> reject
    lea     rdi, [rip + t20g_ctx2]
    mov     esi, 10
    mov     edx, 20
    mov     ecx, 30
    mov     r8d, 1
    mov     r9d, 1
    call    place_context_init
    lea     rdi, [rip + t20g_ctx2]
    mov     rsi, qword ptr [rip + t20g_table]
    mov     edx, 1
    mov     ecx, 1
    mov     r8d, 1
    call    place_check
    C20G    rax, 0, n20g_check_sneak
    lea     rdi, [rip + t20g_ctx]
    xor     eax, eax
    mov     dword ptr [rdi + 32], 0
    mov     rsi, qword ptr [rip + t20g_table]
    mov     edx, 1
    xor     ecx, ecx
    mov     r8d, 1
    call    place_check
    C20G    rax, 0, n20g_check_inv
    xor     edi, edi
    mov     rsi, qword ptr [rip + t20g_table]
    mov     edx, 1
    xor     ecx, ecx
    mov     r8d, 1
    call    place_check
    C20G    rax, 0, n20g_check_null

    # ---------------- debug_overlay ----------------
    lea     rdi, [rip + t20g_buf]
    xor     esi, esi
    call    dbg_u64_to_dec
    C20G    rax, 1, n20g_dec0
    STREQ   t20g_buf, t20g_c000, n20g_dec0
    lea     rdi, [rip + t20g_buf]
    mov     esi, 12345
    call    dbg_u64_to_dec
    C20G    rax, 5, n20g_dec12345
    STREQ   t20g_buf, t20g_c12345, n20g_dec12345
    lea     rdi, [rip + t20g_buf]
    mov     esi, -1
    call    dbg_u32_to_dec
    C20G    rax, 10, n20g_decmax
    STREQ   t20g_buf, t20g_cu32max, n20g_decmax
    lea     rdi, [rip + t20g_buf]
    mov     esi, 0xEE6B2800
    call    dbg_u32_to_dec
    C20G    rax, 10, n20g_decbig
    STREQ   t20g_buf, t20g_cu32big, n20g_decbig
    lea     rdi, [rip + t20g_buf]
    mov     esi, -123
    call    dbg_int_to_dec
    C20G    rax, 4, n20g_decneg
    STREQ   t20g_buf, t20g_cneg123, n20g_decneg
    lea     rdi, [rip + t20g_buf]
    mov     esi, 0x80000000
    call    dbg_int_to_dec
    C20G    rax, 11, n20g_decmin
    STREQ   t20g_buf, t20g_cintmin, n20g_decmin
    xor     edi, edi
    xor     esi, esi
    call    dbg_u64_to_dec
    mov     rdi, rax
    mov     rsi, -1
    lea     rdx, [rip + n20g_decnull]
    call    rt_check_eq

    lea     rdi, [rip + t20g_buf]
    xorpd   xmm0, xmm0
    call    dbg_fixed2
    C20G    rax, 4, n20g_f0
    STREQ   t20g_buf, t20g_cf000, n20g_f0
    lea     rdi, [rip + t20g_buf]
    movsd   xmm0, qword ptr [rip + t20g_coords]
    call    dbg_fixed2
    C20G    rax, 4, n20g_f1
    STREQ   t20g_buf, t20g_cf150, n20g_f1
    mov     rax, 0x3FF3BE76C8B43958      # 1.233
    movq    xmm0, rax
    lea     rdi, [rip + t20g_buf]
    call    dbg_fixed2
    C20G    rax, 4, n20g_f2
    STREQ   t20g_buf, t20g_cf123, n20g_f2
    mov     rax, 0x3FF3C6A7EF9DB22D      # 1.236
    movq    xmm0, rax
    lea     rdi, [rip + t20g_buf]
    call    dbg_fixed2
    C20G    rax, 4, n20g_f3
    STREQ   t20g_buf, t20g_cf124, n20g_f3
    mov     rax, 0xC004000000000000      # -2.5
    movq    xmm0, rax
    lea     rdi, [rip + t20g_buf]
    call    dbg_fixed2
    C20G    rax, 5, n20g_f4
    STREQ   t20g_buf, t20g_cfm250, n20g_f4
    mov     rax, 0x4058FFAE147AE148      # 99.998
    movq    xmm0, rax
    lea     rdi, [rip + t20g_buf]
    call    dbg_fixed2
    C20G    rax, 6, n20g_f5
    STREQ   t20g_buf, t20g_cf100, n20g_f5
    xor     edi, edi
    xorpd   xmm0, xmm0
    call    dbg_fixed2
    mov     rdi, rax
    mov     rsi, -1
    lea     rdx, [rip + n20g_fnull]
    call    rt_check_eq

    lea     rdi, [rip + t20g_buf]
    movsd   xmm0, qword ptr [rip + t20g_coords + 0]
    movsd   xmm1, qword ptr [rip + t20g_coords + 8]
    movsd   xmm2, qword ptr [rip + t20g_coords + 16]
    call    dbg_format_coords
    C20G    rax, 24, n20g_coords_len
    STREQ   t20g_buf, t20g_ccoords, n20g_coords

    # draw fps / coords
    lea     rdi, [rip + t20g_fb]
    mov     esi, 128
    mov     edx, 48
    mov     ecx, 87
    mov     r8d, 1
    call    dbg_draw_fps
    GE64G   rax, 1, n20g_draw_fps
    xor     edi, edi
    mov     esi, 128
    mov     edx, 48
    mov     ecx, 87
    mov     r8d, 1
    call    dbg_draw_fps
    mov     rdi, rax
    mov     rsi, -1
    lea     rdx, [rip + n20g_draw_fps_bad]
    call    rt_check_eq
    lea     rdi, [rip + t20g_fb]
    mov     esi, 128
    mov     edx, 48
    lea     rcx, [rip + t20g_coords]
    mov     r8d, 1
    call    dbg_draw_coords
    GE64G   rax, 1, n20g_draw_crd
    lea     rdi, [rip + t20g_fb]
    mov     esi, 128
    mov     edx, 48
    xor     ecx, ecx
    mov     r8d, 1
    call    dbg_draw_coords
    mov     rdi, rax
    mov     rsi, -1
    lea     rdx, [rip + n20g_draw_crd_bad]
    call    rt_check_eq

    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
