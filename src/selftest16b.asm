.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 16 batch B selftests: jukebox, lectern, bell, lodestone
# ---------------------------------------------------------------------------

.section .bss
.align 16
s16b_buf:  .skip 96
s16b_buf2: .skip 96

.section .rodata
# jukebox
n_jb_cre: .asciz "jukebox.create.nonnull"
n_jb_g0:  .asciz "jukebox.create.record0"
n_jb_pl0: .asciz "jukebox.create.playing0"
n_jb_pt0: .asciz "jukebox.create.playtime0"
n_jb_sp0: .asciz "jukebox.set_playing.no_record0"
n_jb_ins0:.asciz "jukebox.insert.0_0"
n_jb_ins: .asciz "jukebox.insert.100_ret1"
n_jb_g100:.asciz "jukebox.insert.get100"
n_jb_dup: .asciz "jukebox.insert.dup0"
n_jb_sp2: .asciz "jukebox.set_playing.2_0"
n_jb_sp1: .asciz "jukebox.set_playing.1_ret1"
n_jb_pl1: .asciz "jukebox.set_playing.playing1"
n_jb_t1:  .asciz "jukebox.tick.first_1"
n_jb_t2:  .asciz "jukebox.tick.second_2"
n_jb_spoff:.asciz "jukebox.set_playing.0_ret1"
n_jb_pl0b:.asciz "jukebox.set_playing.playing0"
n_jb_t3:  .asciz "jukebox.tick.paused_2"
n_jb_ej:  .asciz "jukebox.eject.100"
n_jb_g0b: .asciz "jukebox.eject.record0"
n_jb_pl0c:.asciz "jukebox.eject.playing0"
n_jb_pt0b:.asciz "jukebox.eject.playtime0"
n_jb_ej0: .asciz "jukebox.eject.empty0"
n_jb_ejn: .asciz "jukebox.eject.null_m1"
n_jb_gn:  .asciz "jukebox.get_record.null_m1"
n_jb_spn: .asciz "jukebox.set_playing.null0"
n_jb_pln: .asciz "jukebox.is_playing.null0"
n_jb_tn:  .asciz "jukebox.tick.null_m1"
n_jb_ptn: .asciz "jukebox.get_playtime.null_m1"
n_jb_cpn: .asciz "jukebox.copy.null0"
n_jb_cp:  .asciz "jukebox.copy.ret1"
n_jb_eq:  .asciz "jukebox.copy.equals1"
n_jb_eq0: .asciz "jukebox.mutated.equals0"
n_jb_cp2: .asciz "jukebox.copy.back_ret1"
n_jb_sern:.asciz "jukebox.ser.null0"
n_jb_serc:.asciz "jukebox.ser.cap23_0"
n_jb_ser: .asciz "jukebox.ser.len24"
n_jb_serm:.asciz "jukebox.ser.magic"
n_jb_serr7:.asciz "jukebox.ser.record7"
n_jb_serp1:.asciz "jukebox.ser.playing1"
n_jb_sert55:.asciz "jukebox.ser.time55"
n_jb_serrs:.asciz "jukebox.ser.reserved0"
n_jb_serb1:.asciz "jukebox.ser.record0_playing1_0"
n_jb_serb2:.asciz "jukebox.ser.record0_time3_0"
n_jb_serb3:.asciz "jukebox.ser.playing2_0"
n_jb_den: .asciz "jukebox.deser.len23_0"
n_jb_dem: .asciz "jukebox.deser.bad_magic0"
n_jb_de:  .asciz "jukebox.deser.ok"
n_jb_deeq:.asciz "jukebox.deser.equals1"
n_jb_deg7:.asciz "jukebox.deser.get7"
n_jb_depl1:.asciz "jukebox.deser.playing1"
n_jb_dept55:.asciz "jukebox.deser.time55"
n_jb_deb1:.asciz "jukebox.deser.record0_playing1_0"
n_jb_deb2:.asciz "jukebox.deser.playing2_0"

# lectern
n_lc_cre: .asciz "lectern.create.nonnull"
n_lc_h0:  .asciz "lectern.create.has0"
n_lc_p0:  .asciz "lectern.create.page0"
n_lc_t0:  .asciz "lectern.create.total0"
n_lc_i0:  .asciz "lectern.create.item0"
n_lc_sb0: .asciz "lectern.set_book.item0_0"
n_lc_sbp0:.asciz "lectern.set_book.pages0_0"
n_lc_sbp101:.asciz "lectern.set_book.pages101_0"
n_lc_sb:  .asciz "lectern.set_book.ret1"
n_lc_dup: .asciz "lectern.set_book.occupied0"
n_lc_h1:  .asciz "lectern.has_book.1"
n_lc_pg0: .asciz "lectern.page.0"
n_lc_tot5:.asciz "lectern.total.5"
n_lc_it50:.asciz "lectern.item.50"
n_lc_sp5: .asciz "lectern.set_page.5_0"
n_lc_spn: .asciz "lectern.set_page.neg_0"
n_lc_sp4: .asciz "lectern.set_page.4_ret1"
n_lc_pg4: .asciz "lectern.set_page.page4"
n_lc_nx0: .asciz "lectern.next_page.at_last0"
n_lc_pv1: .asciz "lectern.prev_page.ret1"
n_lc_pg3: .asciz "lectern.prev_page.page3"
n_lc_sp0: .asciz "lectern.set_page.0_ret1"
n_lc_pv0: .asciz "lectern.prev_page.at_first0"
n_lc_sp3: .asciz "lectern.set_page.3_ret1"
n_lc_nx1: .asciz "lectern.next_page.ret1"
n_lc_pg4b:.asciz "lectern.next_page.page4"
n_lc_tk50:.asciz "lectern.take_book.50"
n_lc_h0b: .asciz "lectern.take_book.has0"
n_lc_t0b: .asciz "lectern.take_book.total0"
n_lc_tk0: .asciz "lectern.take_book.empty0"
n_lc_sb1: .asciz "lectern.set_book.pages1_ret1"
n_lc_nx0b:.asciz "lectern.next_page.single0"
n_lc_pv0b:.asciz "lectern.prev_page.single0"
n_lc_tkn: .asciz "lectern.take_book.null_m1"
n_lc_gn:  .asciz "lectern.get_page.null_m1"
n_lc_cpn: .asciz "lectern.copy.null0"
n_lc_cp:  .asciz "lectern.copy.ret1"
n_lc_eq:  .asciz "lectern.copy.equals1"
n_lc_eq0: .asciz "lectern.mutated.equals0"
n_lc_cp2: .asciz "lectern.copy.back_ret1"
n_lc_sern:.asciz "lectern.ser.null0"
n_lc_serc:.asciz "lectern.ser.cap31_0"
n_lc_ser: .asciz "lectern.ser.len32"
n_lc_serm:.asciz "lectern.ser.magic"
n_lc_serh:.asciz "lectern.ser.has1"
n_lc_serp:.asciz "lectern.ser.page99"
n_lc_seri:.asciz "lectern.ser.item70"
n_lc_sert:.asciz "lectern.ser.total100"
n_lc_serr:.asciz "lectern.ser.reserved0"
n_lc_serb1:.asciz "lectern.ser.page_eq_total_0"
n_lc_serb2:.asciz "lectern.ser.total101_0"
n_lc_serb3:.asciz "lectern.ser.has2_0"
n_lc_serb4:.asciz "lectern.ser.item0_0"
n_lc_den: .asciz "lectern.deser.len31_0"
n_lc_dem: .asciz "lectern.deser.bad_magic0"
n_lc_de:  .asciz "lectern.deser.ok"
n_lc_deeq:.asciz "lectern.deser.equals1"
n_lc_dep99:.asciz "lectern.deser.page99"
n_lc_dei70:.asciz "lectern.deser.item70"
n_lc_det100:.asciz "lectern.deser.total100"
n_lc_deb1:.asciz "lectern.deser.page100_0"
n_lc_deb2:.asciz "lectern.deser.total101_0"
n_lc_deb3:.asciz "lectern.deser.has2_0"
n_lc_deb4:.asciz "lectern.deser.item0_0"
n_lc_deemp:.asciz "lectern.deser.empty_has0"

# bell
n_bl_cre: .asciz "bell.create.nonnull"
n_bl_t0:  .asciz "bell.create.ticks0"
n_bl_r0:  .asciz "bell.create.res0"
n_bl_f0:  .asciz "bell.create.facing0"
n_bl_ring4:.asciz "bell.ring.facing4_0"
n_bl_ring2:.asciz "bell.ring.res2_0"
n_bl_ring1:.asciz "bell.ring.ret1"
n_bl_t40: .asciz "bell.ring.ticks40"
n_bl_res1:.asciz "bell.ring.res1"
n_bl_f3:  .asciz "bell.ring.facing3"
n_bl_ir1: .asciz "bell.is_ringing1"
n_bl_ring1b:.asciz "bell.ring.again_ret1"
n_bl_res0:.asciz "bell.ring.again_res0"
n_bl_f1:  .asciz "bell.ring.again_facing1"
n_bl_tk1: .asciz "bell.tick.ret1"
n_bl_tk1b:.asciz "bell.tick.ticks1"
n_bl_tk2: .asciz "bell.tick.zero"
n_bl_res0b:.asciz "bell.tick.res_cleared0"
n_bl_ir0: .asciz "bell.tick.not_ringing0"
n_bl_tk3: .asciz "bell.tick.idle0"
n_bl_tn:  .asciz "bell.tick.null_m1"
n_bl_tgn: .asciz "bell.get_ticks.null_m1"
n_bl_fn:  .asciz "bell.get_facing.null_m1"
n_bl_cpn: .asciz "bell.copy.null0"
n_bl_cp:  .asciz "bell.copy.ret1"
n_bl_eq:  .asciz "bell.copy.equals1"
n_bl_eq0: .asciz "bell.mutated.equals0"
n_bl_cp2: .asciz "bell.copy.back_ret1"
n_bl_sern:.asciz "bell.ser.null0"
n_bl_serc:.asciz "bell.ser.cap23_0"
n_bl_ser: .asciz "bell.ser.len24"
n_bl_serm:.asciz "bell.ser.magic"
n_bl_sert:.asciz "bell.ser.ticks40"
n_bl_serr:.asciz "bell.ser.res1"
n_bl_serf:.asciz "bell.ser.facing2"
n_bl_serrs:.asciz "bell.ser.reserved0"
n_bl_serb1:.asciz "bell.ser.ticks41_0"
n_bl_serb2:.asciz "bell.ser.res2_0"
n_bl_serb3:.asciz "bell.ser.facing4_0"
n_bl_serb4:.asciz "bell.ser.ticks0_res1_0"
n_bl_den: .asciz "bell.deser.len23_0"
n_bl_dem: .asciz "bell.deser.bad_magic0"
n_bl_de:  .asciz "bell.deser.ok"
n_bl_deeq:.asciz "bell.deser.equals1"
n_bl_deg40:.asciz "bell.deser.ticks40"
n_bl_degres:.asciz "bell.deser.res1"
n_bl_degf:.asciz "bell.deser.facing2"
n_bl_deb1:.asciz "bell.deser.ticks41_0"
n_bl_deb2:.asciz "bell.deser.res2_0"
n_bl_deb3:.asciz "bell.deser.facing4_0"
n_bl_deb4:.asciz "bell.deser.ticks0_res1_0"

# lodestone
n_ld_cre: .asciz "lodestone.create.nonnull"
n_ld_gx0: .asciz "lodestone.create.x0"
n_ld_gy0: .asciz "lodestone.create.y0"
n_ld_gz0: .asciz "lodestone.create.z0"
n_ld_tr0: .asciz "lodestone.create.tracked0"
n_ld_sp:  .asciz "lodestone.set_pos.ret1"
n_ld_gx:  .asciz "lodestone.get_x.neg10"
n_ld_gy:  .asciz "lodestone.get_y.64"
n_ld_gz:  .asciz "lodestone.get_z.2000"
n_ld_d0:  .asciz "lodestone.distance_sq.same0"
n_ld_d1:  .asciz "lodestone.distance_sq.4004196"
n_ld_dn:  .asciz "lodestone.distance_sq.null_m1"
n_ld_st1: .asciz "lodestone.set_tracked.1_ret1"
n_ld_it1: .asciz "lodestone.is_tracked.1"
n_ld_st2: .asciz "lodestone.set_tracked.2_0"
n_ld_spn: .asciz "lodestone.set_pos.null0"
n_ld_gxn: .asciz "lodestone.get_x.null_sentinel"
n_ld_gn:  .asciz "lodestone.get_y.null_sentinel"
n_ld_gzn: .asciz "lodestone.get_z.null_sentinel"
n_ld_itn: .asciz "lodestone.is_tracked.null0"
n_ld_cpn: .asciz "lodestone.copy.null0"
n_ld_cp:  .asciz "lodestone.copy.ret1"
n_ld_eq:  .asciz "lodestone.copy.equals1"
n_ld_eq0: .asciz "lodestone.mutated.equals0"
n_ld_cp2: .asciz "lodestone.copy.back_ret1"
n_ld_sern:.asciz "lodestone.ser.null0"
n_ld_serc:.asciz "lodestone.ser.cap23_0"
n_ld_ser: .asciz "lodestone.ser.len24"
n_ld_serm:.asciz "lodestone.ser.magic"
n_ld_serx:.asciz "lodestone.ser.x_neg10"
n_ld_sery:.asciz "lodestone.ser.y64"
n_ld_serz:.asciz "lodestone.ser.z2000"
n_ld_sert:.asciz "lodestone.ser.tracked1"
n_ld_serr:.asciz "lodestone.ser.reserved0"
n_ld_serb:.asciz "lodestone.ser.tracked2_0"
n_ld_den: .asciz "lodestone.deser.len23_0"
n_ld_dem: .asciz "lodestone.deser.bad_magic0"
n_ld_deb: .asciz "lodestone.deser.tracked2_0"
n_ld_de:  .asciz "lodestone.deser.ok"
n_ld_deeq:.asciz "lodestone.deser.equals1"
n_ld_degx:.asciz "lodestone.deser.x_neg10"
n_ld_degz:.asciz "lodestone.deser.z2000"

.section .text

.type t16b_chk, @function
t16b_chk:
    jmp     rt_check_eq

.global selftest16b_main
.type selftest16b_main, @function
selftest16b_main:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16

# ============================ jukebox ======================================
    call    jukebox_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_jb_cre]
    call    t16b_chk
    mov     rdi, rbx
    call    jukebox_get_record
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_jb_g0]
    call    t16b_chk
    mov     rdi, rbx
    call    jukebox_is_playing
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_jb_pl0]
    call    t16b_chk
    mov     rdi, rbx
    call    jukebox_get_playtime
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_jb_pt0]
    call    t16b_chk
    mov     rdi, rbx
    mov     esi, 1
    call    jukebox_set_playing
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_jb_sp0]
    call    t16b_chk
    mov     rdi, rbx
    xor     esi, esi
    call    jukebox_insert
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_jb_ins0]
    call    t16b_chk
    mov     rdi, rbx
    mov     esi, 100
    call    jukebox_insert
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_jb_ins]
    call    t16b_chk
    mov     rdi, rbx
    call    jukebox_get_record
    mov     edi, eax
    mov     esi, 100
    lea     rdx, [rip + n_jb_g100]
    call    t16b_chk
    mov     rdi, rbx
    mov     esi, 101
    call    jukebox_insert
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_jb_dup]
    call    t16b_chk
    mov     rdi, rbx
    mov     esi, 2
    call    jukebox_set_playing
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_jb_sp2]
    call    t16b_chk
    mov     rdi, rbx
    mov     esi, 1
    call    jukebox_set_playing
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_jb_sp1]
    call    t16b_chk
    mov     rdi, rbx
    call    jukebox_is_playing
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_jb_pl1]
    call    t16b_chk
    mov     rdi, rbx
    call    jukebox_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_jb_t1]
    call    t16b_chk
    mov     rdi, rbx
    call    jukebox_tick
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_jb_t2]
    call    t16b_chk
    mov     rdi, rbx
    xor     esi, esi
    call    jukebox_set_playing
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_jb_spoff]
    call    t16b_chk
    mov     rdi, rbx
    call    jukebox_is_playing
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_jb_pl0b]
    call    t16b_chk
    mov     rdi, rbx
    call    jukebox_tick
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_jb_t3]
    call    t16b_chk
    mov     rdi, rbx
    call    jukebox_eject
    mov     edi, eax
    mov     esi, 100
    lea     rdx, [rip + n_jb_ej]
    call    t16b_chk
    mov     rdi, rbx
    call    jukebox_get_record
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_jb_g0b]
    call    t16b_chk
    mov     rdi, rbx
    call    jukebox_is_playing
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_jb_pl0c]
    call    t16b_chk
    mov     rdi, rbx
    call    jukebox_get_playtime
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_jb_pt0b]
    call    t16b_chk
    mov     rdi, rbx
    call    jukebox_eject
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_jb_ej0]
    call    t16b_chk
    xor     edi, edi
    call    jukebox_eject
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_jb_ejn]
    call    t16b_chk
    xor     edi, edi
    call    jukebox_get_record
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_jb_gn]
    call    t16b_chk
    xor     edi, edi
    mov     esi, 1
    call    jukebox_set_playing
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_jb_spn]
    call    t16b_chk
    xor     edi, edi
    call    jukebox_is_playing
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_jb_pln]
    call    t16b_chk
    xor     edi, edi
    call    jukebox_tick
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_jb_tn]
    call    t16b_chk
    xor     edi, edi
    call    jukebox_get_playtime
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_jb_ptn]
    call    t16b_chk
    # copy/equals
    call    jukebox_create
    mov     r12, rax
    mov     rdi, rbx
    mov     esi, 7
    call    jukebox_insert
    mov     rdi, rbx
    mov     esi, 1
    call    jukebox_set_playing
    mov     rdi, rbx
    call    jukebox_tick
    mov     qword ptr [rbx + 8], 0
    mov     dword ptr [rbx + 8], 55
    xor     edi, edi
    mov     rsi, rbx
    call    jukebox_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_jb_cpn]
    call    t16b_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    jukebox_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_jb_cp]
    call    t16b_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    jukebox_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_jb_eq]
    call    t16b_chk
    mov     rdi, r12
    call    jukebox_eject
    mov     rdi, r12
    mov     rsi, rbx
    call    jukebox_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_jb_eq0]
    call    t16b_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    jukebox_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_jb_cp2]
    call    t16b_chk
    # serialize
    xor     edi, edi
    lea     rsi, [rip + s16b_buf]
    mov     edx, 24
    call    jukebox_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_jb_sern]
    call    t16b_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16b_buf]
    mov     edx, 23
    call    jukebox_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_jb_serc]
    call    t16b_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16b_buf]
    mov     edx, 24
    call    jukebox_serialize
    mov     edi, eax
    mov     esi, 24
    lea     rdx, [rip + n_jb_ser]
    call    t16b_chk
    mov     edi, dword ptr [rip + s16b_buf]
    mov     esi, 0x31424B4A
    lea     rdx, [rip + n_jb_serm]
    call    t16b_chk
    mov     edi, dword ptr [rip + s16b_buf + 4]
    mov     esi, 7
    lea     rdx, [rip + n_jb_serr7]
    call    t16b_chk
    mov     edi, dword ptr [rip + s16b_buf + 8]
    mov     esi, 1
    lea     rdx, [rip + n_jb_serp1]
    call    t16b_chk
    mov     edi, dword ptr [rip + s16b_buf + 12]
    mov     esi, 55
    lea     rdx, [rip + n_jb_sert55]
    call    t16b_chk
    mov     edi, dword ptr [rip + s16b_buf + 16]
    xor     esi, esi
    lea     rdx, [rip + n_jb_serrs]
    call    t16b_chk
    # invalid variants
    call    jukebox_create
    mov     r13, rax
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    mov     rdi, r13
    lea     rsi, [rip + s16b_buf2]
    mov     edx, 24
    call    jukebox_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_jb_serb1]
    call    t16b_chk
    mov     dword ptr [r13 + 4], 0
    mov     dword ptr [r13 + 8], 3
    mov     rdi, r13
    lea     rsi, [rip + s16b_buf2]
    mov     edx, 24
    call    jukebox_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_jb_serb2]
    call    t16b_chk
    mov     dword ptr [r13 + 0], 5
    mov     dword ptr [r13 + 4], 2
    mov     dword ptr [r13 + 12], 0
    mov     rdi, r13
    lea     rsi, [rip + s16b_buf2]
    mov     edx, 24
    call    jukebox_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_jb_serb3]
    call    t16b_chk
    # deser
    lea     rdi, [rip + s16b_buf]
    mov     esi, 23
    call    jukebox_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_jb_den]
    call    t16b_chk
    lea     rdi, [rip + s16b_buf2]
    lea     rsi, [rip + s16b_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16b_buf2], 0x31424B4B
    lea     rdi, [rip + s16b_buf2]
    mov     esi, 24
    call    jukebox_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_jb_dem]
    call    t16b_chk
    lea     rdi, [rip + s16b_buf]
    mov     esi, 24
    call    jukebox_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_jb_de]
    call    t16b_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    jukebox_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_jb_deeq]
    call    t16b_chk
    mov     rdi, r12
    call    jukebox_get_record
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + n_jb_deg7]
    call    t16b_chk
    mov     rdi, r12
    call    jukebox_is_playing
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_jb_depl1]
    call    t16b_chk
    mov     rdi, r12
    call    jukebox_get_playtime
    mov     edi, eax
    mov     esi, 55
    lea     rdx, [rip + n_jb_dept55]
    call    t16b_chk
    lea     rdi, [rip + s16b_buf2]
    lea     rsi, [rip + s16b_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16b_buf2 + 4], 0
    mov     dword ptr [rip + s16b_buf2 + 8], 1
    lea     rdi, [rip + s16b_buf2]
    mov     esi, 24
    call    jukebox_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_jb_deb1]
    call    t16b_chk
    lea     rdi, [rip + s16b_buf2]
    lea     rsi, [rip + s16b_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16b_buf2 + 8], 2
    lea     rdi, [rip + s16b_buf2]
    mov     esi, 24
    call    jukebox_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_jb_deb2]
    call    t16b_chk

# ============================ lectern ======================================
    call    lectern_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lc_cre]
    call    t16b_chk
    mov     rdi, rbx
    call    lectern_has_book
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_h0]
    call    t16b_chk
    mov     rdi, rbx
    call    lectern_get_page
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_p0]
    call    t16b_chk
    mov     rdi, rbx
    call    lectern_get_total_pages
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_t0]
    call    t16b_chk
    mov     rdi, rbx
    call    lectern_get_book_item
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_i0]
    call    t16b_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 5
    call    lectern_set_book
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_sb0]
    call    t16b_chk
    mov     rdi, rbx
    mov     esi, 50
    xor     edx, edx
    call    lectern_set_book
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_sbp0]
    call    t16b_chk
    mov     rdi, rbx
    mov     esi, 50
    mov     edx, 101
    call    lectern_set_book
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_sbp101]
    call    t16b_chk
    mov     rdi, rbx
    mov     esi, 50
    mov     edx, 5
    call    lectern_set_book
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_lc_sb]
    call    t16b_chk
    mov     rdi, rbx
    mov     esi, 51
    mov     edx, 5
    call    lectern_set_book
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_dup]
    call    t16b_chk
    mov     rdi, rbx
    call    lectern_has_book
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_lc_h1]
    call    t16b_chk
    mov     rdi, rbx
    call    lectern_get_page
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_pg0]
    call    t16b_chk
    mov     rdi, rbx
    call    lectern_get_total_pages
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_lc_tot5]
    call    t16b_chk
    mov     rdi, rbx
    call    lectern_get_book_item
    mov     edi, eax
    mov     esi, 50
    lea     rdx, [rip + n_lc_it50]
    call    t16b_chk
    mov     rdi, rbx
    mov     esi, 5
    call    lectern_set_page
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_sp5]
    call    t16b_chk
    mov     rdi, rbx
    mov     esi, -1
    call    lectern_set_page
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_spn]
    call    t16b_chk
    mov     rdi, rbx
    mov     esi, 4
    call    lectern_set_page
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_lc_sp4]
    call    t16b_chk
    mov     rdi, rbx
    call    lectern_get_page
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_lc_pg4]
    call    t16b_chk
    mov     rdi, rbx
    call    lectern_next_page
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_nx0]
    call    t16b_chk
    mov     rdi, rbx
    call    lectern_prev_page
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_lc_pv1]
    call    t16b_chk
    mov     rdi, rbx
    call    lectern_get_page
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_lc_pg3]
    call    t16b_chk
    mov     rdi, rbx
    xor     esi, esi
    call    lectern_set_page
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_lc_sp0]
    call    t16b_chk
    mov     rdi, rbx
    call    lectern_prev_page
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_pv0]
    call    t16b_chk
    mov     rdi, rbx
    mov     esi, 3
    call    lectern_set_page
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_lc_sp3]
    call    t16b_chk
    mov     rdi, rbx
    call    lectern_next_page
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_lc_nx1]
    call    t16b_chk
    mov     rdi, rbx
    call    lectern_get_page
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_lc_pg4b]
    call    t16b_chk
    mov     rdi, rbx
    call    lectern_take_book
    mov     edi, eax
    mov     esi, 50
    lea     rdx, [rip + n_lc_tk50]
    call    t16b_chk
    mov     rdi, rbx
    call    lectern_has_book
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_h0b]
    call    t16b_chk
    mov     rdi, rbx
    call    lectern_get_total_pages
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_t0b]
    call    t16b_chk
    mov     rdi, rbx
    call    lectern_take_book
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_tk0]
    call    t16b_chk
    mov     rdi, rbx
    mov     esi, 60
    mov     edx, 1
    call    lectern_set_book
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_lc_sb1]
    call    t16b_chk
    mov     rdi, rbx
    call    lectern_next_page
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_nx0b]
    call    t16b_chk
    mov     rdi, rbx
    call    lectern_prev_page
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_pv0b]
    call    t16b_chk
    xor     edi, edi
    call    lectern_take_book
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_lc_tkn]
    call    t16b_chk
    xor     edi, edi
    call    lectern_get_page
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_lc_gn]
    call    t16b_chk
    # prepare book 70/100 page99
    mov     rdi, rbx
    call    lectern_take_book
    mov     rdi, rbx
    mov     esi, 70
    mov     edx, 100
    call    lectern_set_book
    mov     rdi, rbx
    mov     esi, 99
    call    lectern_set_page
    call    lectern_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    lectern_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_cpn]
    call    t16b_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    lectern_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_lc_cp]
    call    t16b_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    lectern_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_lc_eq]
    call    t16b_chk
    mov     rdi, r12
    call    lectern_prev_page
    mov     rdi, r12
    mov     rsi, rbx
    call    lectern_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_eq0]
    call    t16b_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    lectern_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_lc_cp2]
    call    t16b_chk
    # serialize
    xor     edi, edi
    lea     rsi, [rip + s16b_buf]
    mov     edx, 32
    call    lectern_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_sern]
    call    t16b_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16b_buf]
    mov     edx, 31
    call    lectern_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_serc]
    call    t16b_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16b_buf]
    mov     edx, 32
    call    lectern_serialize
    mov     edi, eax
    mov     esi, 32
    lea     rdx, [rip + n_lc_ser]
    call    t16b_chk
    mov     edi, dword ptr [rip + s16b_buf]
    mov     esi, 0x3154434C
    lea     rdx, [rip + n_lc_serm]
    call    t16b_chk
    mov     edi, dword ptr [rip + s16b_buf + 4]
    mov     esi, 1
    lea     rdx, [rip + n_lc_serh]
    call    t16b_chk
    mov     edi, dword ptr [rip + s16b_buf + 8]
    mov     esi, 99
    lea     rdx, [rip + n_lc_serp]
    call    t16b_chk
    mov     edi, dword ptr [rip + s16b_buf + 12]
    mov     esi, 70
    lea     rdx, [rip + n_lc_seri]
    call    t16b_chk
    mov     edi, dword ptr [rip + s16b_buf + 16]
    mov     esi, 100
    lea     rdx, [rip + n_lc_sert]
    call    t16b_chk
    mov     edi, dword ptr [rip + s16b_buf + 20]
    xor     esi, esi
    lea     rdx, [rip + n_lc_serr]
    call    t16b_chk
    # invalid serialize objects
    call    lectern_create
    mov     r13, rax
    mov     rdi, r13
    mov     esi, 9
    mov     edx, 10
    call    lectern_set_book
    mov     dword ptr [r13 + 4], 10
    mov     rdi, r13
    lea     rsi, [rip + s16b_buf2]
    mov     edx, 32
    call    lectern_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_serb1]
    call    t16b_chk
    mov     dword ptr [r13 + 4], 0
    mov     dword ptr [r13 + 12], 101
    mov     rdi, r13
    lea     rsi, [rip + s16b_buf2]
    mov     edx, 32
    call    lectern_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_serb2]
    call    t16b_chk
    mov     dword ptr [r13 + 12], 10
    mov     dword ptr [r13 + 0], 2
    mov     rdi, r13
    lea     rsi, [rip + s16b_buf2]
    mov     edx, 32
    call    lectern_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_serb3]
    call    t16b_chk
    mov     dword ptr [r13 + 0], 1
    mov     dword ptr [r13 + 8], 0
    mov     rdi, r13
    lea     rsi, [rip + s16b_buf2]
    mov     edx, 32
    call    lectern_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_serb4]
    call    t16b_chk
    # deser
    lea     rdi, [rip + s16b_buf]
    mov     esi, 31
    call    lectern_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lc_den]
    call    t16b_chk
    lea     rdi, [rip + s16b_buf2]
    lea     rsi, [rip + s16b_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16b_buf2], 0x3154434D
    lea     rdi, [rip + s16b_buf2]
    mov     esi, 32
    call    lectern_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lc_dem]
    call    t16b_chk
    lea     rdi, [rip + s16b_buf]
    mov     esi, 32
    call    lectern_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lc_de]
    call    t16b_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    lectern_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_lc_deeq]
    call    t16b_chk
    mov     rdi, r12
    call    lectern_get_page
    mov     edi, eax
    mov     esi, 99
    lea     rdx, [rip + n_lc_dep99]
    call    t16b_chk
    mov     rdi, r12
    call    lectern_get_book_item
    mov     edi, eax
    mov     esi, 70
    lea     rdx, [rip + n_lc_dei70]
    call    t16b_chk
    mov     rdi, r12
    call    lectern_get_total_pages
    mov     edi, eax
    mov     esi, 100
    lea     rdx, [rip + n_lc_det100]
    call    t16b_chk
    # invalid deserialize variants
    lea     rdi, [rip + s16b_buf2]
    lea     rsi, [rip + s16b_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16b_buf2 + 8], 100
    lea     rdi, [rip + s16b_buf2]
    mov     esi, 32
    call    lectern_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lc_deb1]
    call    t16b_chk
    lea     rdi, [rip + s16b_buf2]
    lea     rsi, [rip + s16b_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16b_buf2 + 16], 101
    lea     rdi, [rip + s16b_buf2]
    mov     esi, 32
    call    lectern_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lc_deb2]
    call    t16b_chk
    lea     rdi, [rip + s16b_buf2]
    lea     rsi, [rip + s16b_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16b_buf2 + 4], 2
    lea     rdi, [rip + s16b_buf2]
    mov     esi, 32
    call    lectern_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lc_deb3]
    call    t16b_chk
    lea     rdi, [rip + s16b_buf2]
    lea     rsi, [rip + s16b_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16b_buf2 + 12], 0
    lea     rdi, [rip + s16b_buf2]
    mov     esi, 32
    call    lectern_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lc_deb4]
    call    t16b_chk
    # empty lectern roundtrip
    call    lectern_create
    mov     r12, rax
    mov     rdi, r12
    lea     rsi, [rip + s16b_buf2]
    mov     edx, 32
    call    lectern_serialize
    lea     rdi, [rip + s16b_buf2]
    mov     esi, 32
    call    lectern_deserialize
    mov     r13, rax
    mov     rdi, r13
    call    lectern_has_book
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lc_deemp]
    call    t16b_chk

# ============================ bell =========================================
    call    bell_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bl_cre]
    call    t16b_chk
    mov     rdi, rbx
    call    bell_get_ticks
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bl_t0]
    call    t16b_chk
    mov     rdi, rbx
    call    bell_is_resonating
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bl_r0]
    call    t16b_chk
    mov     rdi, rbx
    call    bell_get_facing
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bl_f0]
    call    t16b_chk
    mov     rdi, rbx
    mov     esi, 4
    xor     edx, edx
    call    bell_ring
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bl_ring4]
    call    t16b_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 2
    call    bell_ring
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bl_ring2]
    call    t16b_chk
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 1
    call    bell_ring
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bl_ring1]
    call    t16b_chk
    mov     rdi, rbx
    call    bell_get_ticks
    mov     edi, eax
    mov     esi, 40
    lea     rdx, [rip + n_bl_t40]
    call    t16b_chk
    mov     rdi, rbx
    call    bell_is_resonating
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bl_res1]
    call    t16b_chk
    mov     rdi, rbx
    call    bell_get_facing
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_bl_f3]
    call    t16b_chk
    mov     rdi, rbx
    call    bell_is_ringing
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bl_ir1]
    call    t16b_chk
    mov     rdi, rbx
    mov     esi, 1
    xor     edx, edx
    call    bell_ring
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bl_ring1b]
    call    t16b_chk
    mov     rdi, rbx
    call    bell_is_resonating
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bl_res0]
    call    t16b_chk
    mov     rdi, rbx
    call    bell_get_facing
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bl_f1]
    call    t16b_chk
    mov     dword ptr [rbx + 0], 1
    mov     dword ptr [rbx + 4], 1
    mov     rdi, rbx
    call    bell_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bl_tk2]
    call    t16b_chk
    mov     rdi, rbx
    call    bell_is_resonating
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bl_res0b]
    call    t16b_chk
    mov     rdi, rbx
    call    bell_is_ringing
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bl_ir0]
    call    t16b_chk
    mov     rdi, rbx
    call    bell_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bl_tk3]
    call    t16b_chk
    mov     dword ptr [rbx + 0], 2
    mov     dword ptr [rbx + 4], 1
    mov     rdi, rbx
    call    bell_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bl_tk1]
    call    t16b_chk
    mov     rdi, rbx
    call    bell_get_ticks
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bl_tk1b]
    call    t16b_chk
    xor     edi, edi
    call    bell_tick
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_bl_tn]
    call    t16b_chk
    xor     edi, edi
    call    bell_get_ticks
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_bl_tgn]
    call    t16b_chk
    xor     edi, edi
    call    bell_get_facing
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_bl_fn]
    call    t16b_chk
    # copy/equals
    call    bell_create
    mov     r12, rax
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 1
    call    bell_ring
    xor     edi, edi
    mov     rsi, rbx
    call    bell_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bl_cpn]
    call    t16b_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    bell_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bl_cp]
    call    t16b_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    bell_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bl_eq]
    call    t16b_chk
    mov     rdi, r12
    call    bell_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    bell_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bl_eq0]
    call    t16b_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    bell_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bl_cp2]
    call    t16b_chk
    # serialize: rbx ring facing2 res1 ticks40
    xor     edi, edi
    lea     rsi, [rip + s16b_buf]
    mov     edx, 24
    call    bell_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bl_sern]
    call    t16b_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16b_buf]
    mov     edx, 23
    call    bell_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bl_serc]
    call    t16b_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16b_buf]
    mov     edx, 24
    call    bell_serialize
    mov     edi, eax
    mov     esi, 24
    lea     rdx, [rip + n_bl_ser]
    call    t16b_chk
    mov     edi, dword ptr [rip + s16b_buf]
    mov     esi, 0x314C4542
    lea     rdx, [rip + n_bl_serm]
    call    t16b_chk
    mov     edi, dword ptr [rip + s16b_buf + 4]
    mov     esi, 40
    lea     rdx, [rip + n_bl_sert]
    call    t16b_chk
    mov     edi, dword ptr [rip + s16b_buf + 8]
    mov     esi, 1
    lea     rdx, [rip + n_bl_serr]
    call    t16b_chk
    mov     edi, dword ptr [rip + s16b_buf + 12]
    mov     esi, 2
    lea     rdx, [rip + n_bl_serf]
    call    t16b_chk
    mov     edi, dword ptr [rip + s16b_buf + 16]
    xor     esi, esi
    lea     rdx, [rip + n_bl_serrs]
    call    t16b_chk
    call    bell_create
    mov     r13, rax
    mov     dword ptr [r13 + 0], 41
    mov     rdi, r13
    lea     rsi, [rip + s16b_buf2]
    mov     edx, 24
    call    bell_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bl_serb1]
    call    t16b_chk
    mov     dword ptr [r13 + 0], 5
    mov     dword ptr [r13 + 4], 2
    mov     rdi, r13
    lea     rsi, [rip + s16b_buf2]
    mov     edx, 24
    call    bell_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bl_serb2]
    call    t16b_chk
    mov     dword ptr [r13 + 4], 0
    mov     dword ptr [r13 + 8], 4
    mov     rdi, r13
    lea     rsi, [rip + s16b_buf2]
    mov     edx, 24
    call    bell_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bl_serb3]
    call    t16b_chk
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 1
    mov     dword ptr [r13 + 8], 0
    mov     rdi, r13
    lea     rsi, [rip + s16b_buf2]
    mov     edx, 24
    call    bell_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_bl_serb4]
    call    t16b_chk
    # deser
    lea     rdi, [rip + s16b_buf]
    mov     esi, 23
    call    bell_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bl_den]
    call    t16b_chk
    lea     rdi, [rip + s16b_buf2]
    lea     rsi, [rip + s16b_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16b_buf2], 0x314C4543
    lea     rdi, [rip + s16b_buf2]
    mov     esi, 24
    call    bell_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bl_dem]
    call    t16b_chk
    lea     rdi, [rip + s16b_buf]
    mov     esi, 24
    call    bell_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bl_de]
    call    t16b_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    bell_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bl_deeq]
    call    t16b_chk
    mov     rdi, r12
    call    bell_get_ticks
    mov     edi, eax
    mov     esi, 40
    lea     rdx, [rip + n_bl_deg40]
    call    t16b_chk
    mov     rdi, r12
    call    bell_is_resonating
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_bl_degres]
    call    t16b_chk
    mov     rdi, r12
    call    bell_get_facing
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_bl_degf]
    call    t16b_chk
    lea     rdi, [rip + s16b_buf2]
    lea     rsi, [rip + s16b_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16b_buf2 + 4], 41
    lea     rdi, [rip + s16b_buf2]
    mov     esi, 24
    call    bell_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bl_deb1]
    call    t16b_chk
    lea     rdi, [rip + s16b_buf2]
    lea     rsi, [rip + s16b_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16b_buf2 + 8], 2
    lea     rdi, [rip + s16b_buf2]
    mov     esi, 24
    call    bell_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bl_deb2]
    call    t16b_chk
    lea     rdi, [rip + s16b_buf2]
    lea     rsi, [rip + s16b_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16b_buf2 + 12], 4
    lea     rdi, [rip + s16b_buf2]
    mov     esi, 24
    call    bell_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bl_deb3]
    call    t16b_chk
    lea     rdi, [rip + s16b_buf2]
    lea     rsi, [rip + s16b_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16b_buf2 + 4], 0
    mov     dword ptr [rip + s16b_buf2 + 8], 1
    lea     rdi, [rip + s16b_buf2]
    mov     esi, 24
    call    bell_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_bl_deb4]
    call    t16b_chk

# ============================ lodestone ====================================
    call    lodestone_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ld_cre]
    call    t16b_chk
    mov     rdi, rbx
    call    lodestone_get_x
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ld_gx0]
    call    t16b_chk
    mov     rdi, rbx
    call    lodestone_get_y
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ld_gy0]
    call    t16b_chk
    mov     rdi, rbx
    call    lodestone_get_z
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ld_gz0]
    call    t16b_chk
    mov     rdi, rbx
    call    lodestone_is_tracked
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ld_tr0]
    call    t16b_chk
    mov     rdi, rbx
    mov     esi, -10
    mov     edx, 64
    mov     ecx, 2000
    call    lodestone_set_pos
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ld_sp]
    call    t16b_chk
    mov     rdi, rbx
    call    lodestone_get_x
    mov     edi, eax
    mov     esi, -10
    lea     rdx, [rip + n_ld_gx]
    call    t16b_chk
    mov     rdi, rbx
    call    lodestone_get_y
    mov     edi, eax
    mov     esi, 64
    lea     rdx, [rip + n_ld_gy]
    call    t16b_chk
    mov     rdi, rbx
    call    lodestone_get_z
    mov     edi, eax
    mov     esi, 2000
    lea     rdx, [rip + n_ld_gz]
    call    t16b_chk
    mov     rdi, rbx
    mov     esi, -10
    mov     edx, 64
    mov     ecx, 2000
    call    lodestone_distance_sq
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + n_ld_d0]
    call    t16b_chk
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    lodestone_distance_sq
    mov     rdi, rax
    mov     esi, 4004196
    lea     rdx, [rip + n_ld_d1]
    call    t16b_chk
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    lodestone_distance_sq
    mov     rdi, rax
    mov     rsi, -1
    lea     rdx, [rip + n_ld_dn]
    call    t16b_chk
    mov     rdi, rbx
    mov     esi, 1
    call    lodestone_set_tracked
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ld_st1]
    call    t16b_chk
    mov     rdi, rbx
    call    lodestone_is_tracked
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ld_it1]
    call    t16b_chk
    mov     rdi, rbx
    mov     esi, 2
    call    lodestone_set_tracked
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ld_st2]
    call    t16b_chk
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    lodestone_set_pos
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ld_spn]
    call    t16b_chk
    xor     edi, edi
    call    lodestone_get_x
    mov     edi, eax
    mov     esi, 0x80000000
    lea     rdx, [rip + n_ld_gxn]
    call    t16b_chk
    xor     edi, edi
    call    lodestone_get_y
    mov     edi, eax
    mov     esi, 0x80000000
    lea     rdx, [rip + n_ld_gn]
    call    t16b_chk
    xor     edi, edi
    call    lodestone_get_z
    mov     edi, eax
    mov     esi, 0x80000000
    lea     rdx, [rip + n_ld_gzn]
    call    t16b_chk
    xor     edi, edi
    call    lodestone_is_tracked
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ld_itn]
    call    t16b_chk
    # copy/equals
    call    lodestone_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    lodestone_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ld_cpn]
    call    t16b_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    lodestone_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ld_cp]
    call    t16b_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    lodestone_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ld_eq]
    call    t16b_chk
    mov     rdi, r12
    xor     esi, esi
    call    lodestone_set_tracked
    mov     rdi, r12
    mov     rsi, rbx
    call    lodestone_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ld_eq0]
    call    t16b_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    lodestone_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ld_cp2]
    call    t16b_chk
    # serialize
    xor     edi, edi
    lea     rsi, [rip + s16b_buf]
    mov     edx, 24
    call    lodestone_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ld_sern]
    call    t16b_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16b_buf]
    mov     edx, 23
    call    lodestone_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ld_serc]
    call    t16b_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16b_buf]
    mov     edx, 24
    call    lodestone_serialize
    mov     edi, eax
    mov     esi, 24
    lea     rdx, [rip + n_ld_ser]
    call    t16b_chk
    mov     edi, dword ptr [rip + s16b_buf]
    mov     esi, 0x3147444C
    lea     rdx, [rip + n_ld_serm]
    call    t16b_chk
    mov     edi, dword ptr [rip + s16b_buf + 4]
    mov     esi, -10
    lea     rdx, [rip + n_ld_serx]
    call    t16b_chk
    mov     edi, dword ptr [rip + s16b_buf + 8]
    mov     esi, 64
    lea     rdx, [rip + n_ld_sery]
    call    t16b_chk
    mov     edi, dword ptr [rip + s16b_buf + 12]
    mov     esi, 2000
    lea     rdx, [rip + n_ld_serz]
    call    t16b_chk
    mov     edi, dword ptr [rip + s16b_buf + 16]
    mov     esi, 1
    lea     rdx, [rip + n_ld_sert]
    call    t16b_chk
    mov     edi, dword ptr [rip + s16b_buf + 20]
    xor     esi, esi
    lea     rdx, [rip + n_ld_serr]
    call    t16b_chk
    mov     dword ptr [r12 + 12], 2
    mov     rdi, r12
    lea     rsi, [rip + s16b_buf2]
    mov     edx, 24
    call    lodestone_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ld_serb]
    call    t16b_chk
    # deser
    lea     rdi, [rip + s16b_buf]
    mov     esi, 23
    call    lodestone_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ld_den]
    call    t16b_chk
    lea     rdi, [rip + s16b_buf2]
    lea     rsi, [rip + s16b_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16b_buf2], 0x3147444D
    lea     rdi, [rip + s16b_buf2]
    mov     esi, 24
    call    lodestone_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ld_dem]
    call    t16b_chk
    lea     rdi, [rip + s16b_buf2]
    lea     rsi, [rip + s16b_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16b_buf2 + 16], 2
    lea     rdi, [rip + s16b_buf2]
    mov     esi, 24
    call    lodestone_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ld_deb]
    call    t16b_chk
    lea     rdi, [rip + s16b_buf]
    mov     esi, 24
    call    lodestone_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ld_de]
    call    t16b_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    lodestone_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ld_deeq]
    call    t16b_chk
    mov     rdi, r12
    call    lodestone_get_x
    mov     edi, eax
    mov     esi, -10
    lea     rdx, [rip + n_ld_degx]
    call    t16b_chk
    mov     rdi, r12
    call    lodestone_get_z
    mov     edi, eax
    mov     esi, 2000
    lea     rdx, [rip + n_ld_degz]
    call    t16b_chk

    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
