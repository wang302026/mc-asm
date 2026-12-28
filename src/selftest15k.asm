.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 11 selftests: tab list
# ---------------------------------------------------------------------------

.section .bss
.align 16
s15k_buf:  .skip 512
s15k_buf2: .skip 512

.section .rodata
k_srv:   .asciz "Srv"
k_serv:  .asciz "My Server"
k_ping:  .asciz "Ping: 12ms"
k_alex:  .asciz "Alex"
k_steve: .asciz "Steve"
k_hero:  .asciz "Herobrine"
k_zed:   .asciz "Zed"
k_p1:    .asciz "P1"
k_p2:    .asciz "P2"
k_p3:    .asciz "P3"
k_p4:    .asciz "P4"
k_p5:    .asciz "P5"
k_p6:    .asciz "P6"
k_p7:    .asciz "P7"
k_p8:    .asciz "P8"
k_empty: .asciz ""

n_k_cre:    .asciz "tab.create.nonnull"
n_k_cnt0:   .asciz "tab.create.count0"
n_k_lc0:    .asciz "tab.create.listed_count0"
n_k_h0:     .asciz "tab.create.header_len0"
n_k_h0s:    .asciz "tab.create.header_empty"
n_k_f0:     .asciz "tab.create.footer_len0"
n_k_f0s:    .asciz "tab.create.footer_empty"
n_k_find0:  .asciz "tab.create.find_none"
n_k_lat0:   .asciz "tab.create.get_latency_bad_-2"
n_k_gm0:    .asciz "tab.create.get_gamemode_bad_-1"
n_k_name0:  .asciz "tab.create.entry_name_null"
n_k_nlen0:  .asciz "tab.create.entry_name_len_-1"
n_k_list0:  .asciz "tab.create.is_listed0"

n_k_hs:     .asciz "tab.header.set_ok"
n_k_hstr:   .asciz "tab.header.string"
n_k_hlen:   .asciz "tab.header.len9"
n_k_hlong:  .asciz "tab.header.too_long_reject"
n_k_hkept:  .asciz "tab.header.kept9_after_reject"
n_k_hkp:    .asciz "tab.header.null_ptr_reject"
n_k_hkp2:   .asciz "tab.header.kept9_after_null"
n_k_hclr:   .asciz "tab.header.clear_ok"
n_k_hclr0:  .asciz "tab.header.cleared_len0"
n_k_hclrs:  .asciz "tab.header.cleared_empty"
n_k_hsrv:   .asciz "tab.header.set_srv"

n_k_fs:     .asciz "tab.footer.set_ok"
n_k_fstr:   .asciz "tab.footer.string"
n_k_flen:   .asciz "tab.footer.len10"
n_k_flong:  .asciz "tab.footer.too_long_reject"
n_k_fkept:  .asciz "tab.footer.kept10_after_reject"

n_k_a0:     .asciz "tab.add.alex_idx0"
n_k_a1:     .asciz "tab.add.steve_idx1"
n_k_a2:     .asciz "tab.add.hero_idx2"
n_k_cnt3:   .asciz "tab.add.count3"
n_k_lc3:    .asciz "tab.add.listed_count3"
n_k_dup:    .asciz "tab.add.duplicate_reject"
n_k_cnt3b:  .asciz "tab.add.count3_after_dup"
n_k_anull:  .asciz "tab.add.null_tl_reject"
n_k_aname:  .asciz "tab.add.null_name_reject"
n_k_alen0:  .asciz "tab.add.len0_reject"
n_k_alen17: .asciz "tab.add.len17_reject"
n_k_alatm2: .asciz "tab.add.latency_m2_reject"
n_k_alatmax:.asciz "tab.add.latency_over_max_reject"
n_k_agm4:   .asciz "tab.add.gm4_reject"
n_k_agmneg: .asciz "tab.add.gm_neg_reject"

n_k_fa:     .asciz "tab.find.alex0"
n_k_fs2:    .asciz "tab.find.steve1"
n_k_fh:     .asciz "tab.find.hero2"
n_k_fz:     .asciz "tab.find.zed_none"
n_k_fnull:  .asciz "tab.find.null_name_reject"
n_k_flen0:  .asciz "tab.find.len0_reject"
n_k_flen17: .asciz "tab.find.len17_reject"

n_k_l0:     .asciz "tab.latency.idx0_25"
n_k_l1:     .asciz "tab.latency.idx1_80"
n_k_l2:     .asciz "tab.latency.idx2_m1"
n_k_l3:     .asciz "tab.latency.idx3_bad_m2"
n_k_lneg:   .asciz "tab.latency.idx_neg_bad_m2"
n_k_n0:     .asciz "tab.name.idx0_alex"
n_k_n1:     .asciz "tab.name.idx1_steve"
n_k_n2:     .asciz "tab.name.idx2_hero"
n_k_nl0:    .asciz "tab.name.idx0_len4"
n_k_nl1:    .asciz "tab.name.idx1_len5"
n_k_nl2:    .asciz "tab.name.idx2_len9"
n_k_nptr5:  .asciz "tab.name.idx5_null"
n_k_g0:     .asciz "tab.gamemode.idx0_0"
n_k_g1:     .asciz "tab.gamemode.idx1_1"
n_k_g2:     .asciz "tab.gamemode.idx2_3"
n_k_g3:     .asciz "tab.gamemode.idx3_bad"
n_k_il0:    .asciz "tab.listed.idx0_true"
n_k_il1:    .asciz "tab.listed.idx1_true"
n_k_il2:    .asciz "tab.listed.idx2_true"

n_k_sl:     .asciz "tab.set_latency.idx1_120"
n_k_slg:    .asciz "tab.set_latency.get120"
n_k_slm2:   .asciz "tab.set_latency.m2_reject"
n_k_slkept: .asciz "tab.set_latency.kept120"
n_k_slmax1: .asciz "tab.set_latency.over_max_reject"
n_k_slidx:  .asciz "tab.set_latency.bad_idx_reject"
n_k_slmaxok:.asciz "tab.set_latency.max_ok"
n_k_slmaxg: .asciz "tab.set_latency.max_get"
n_k_slback: .asciz "tab.set_latency.back80"
n_k_slbackg:.asciz "tab.set_latency.back80_get"

n_k_al10:   .asciz "tab.add_latency.idx0_plus10_35"
n_k_alneg:  .asciz "tab.add_latency.idx0_clamp_m1"
n_k_al9:    .asciz "tab.add_latency.idx0_plus10_9"
n_k_alhi:   .asciz "tab.add_latency.idx1_clamp_max"
n_k_allo:   .asciz "tab.add_latency.idx1_clamp_m1"
n_k_albad:  .asciz "tab.add_latency.bad_idx_intmin"
n_k_alnull: .asciz "tab.add_latency.null_intmin"

n_k_sg2:    .asciz "tab.set_gamemode.idx0_2"
n_k_sg2g:   .asciz "tab.set_gamemode.get2"
n_k_sg4:    .asciz "tab.set_gamemode.4_reject"
n_k_sg2k:   .asciz "tab.set_gamemode.kept2"
n_k_sg0:    .asciz "tab.set_gamemode.idx0_back0"
n_k_sg0g:   .asciz "tab.set_gamemode.get0"
n_k_sl0:    .asciz "tab.set_listed.idx1_0"
n_k_il1b:   .asciz "tab.listed.idx1_false"
n_k_lc2:    .asciz "tab.listed.count2"
n_k_sl2:    .asciz "tab.set_listed.2_reject"
n_k_il1c:   .asciz "tab.listed.idx1_still_false"
n_k_slbad:  .asciz "tab.set_listed.bad_idx_reject"
n_k_lc2b:   .asciz "tab.listed.count2_after_bad_idx"
n_k_sl1:    .asciz "tab.set_listed.idx1_back1"
n_k_lc3b:   .asciz "tab.listed.count3_again"

n_k_r1:     .asciz "tab.remove.idx1_ret1"
n_k_r1cnt:  .asciz "tab.remove.count2"
n_k_r1no:   .asciz "tab.remove.steve_gone"
n_k_r1swap: .asciz "tab.remove.hero_moved_to1"
n_k_r1alex: .asciz "tab.remove.alex_still0"
n_k_r1name: .asciz "tab.remove.slot1_name_hero"
n_k_r1lat:  .asciz "tab.remove.slot1_latency_m1"
n_k_r1gm:   .asciz "tab.remove.slot1_gm3"
n_k_r1listed:.asciz "tab.remove.slot1_listed1"
n_k_rlast:  .asciz "tab.remove.last_ret1"
n_k_rlastc: .asciz "tab.remove.last_count1"
n_k_rlastn: .asciz "tab.remove.last_hero_gone"
n_k_rlastu: .asciz "tab.remove.last_unused_name_null"
n_k_rlastl: .asciz "tab.remove.last_unused_len_m1"
n_k_rinv:   .asciz "tab.remove.bad_idx_reject"
n_k_rcnt1:  .asciz "tab.remove.count1_after_bad"
n_k_rnull:  .asciz "tab.remove.null_reject"

n_k_fill1:  .asciz "tab.full.add_p1_idx1"
n_k_fill2:  .asciz "tab.full.add_p2_idx2"
n_k_fill3:  .asciz "tab.full.add_p3_idx3"
n_k_fill4:  .asciz "tab.full.add_p4_idx4"
n_k_fill5:  .asciz "tab.full.add_p5_idx5"
n_k_fill6:  .asciz "tab.full.add_p6_idx6"
n_k_fill7:  .asciz "tab.full.add_p7_idx7"
n_k_fillcnt:.asciz "tab.full.count8"
n_k_full:   .asciz "tab.full.p8_reject"
n_k_fullcnt:.asciz "tab.full.count8_after_reject"
n_k_swap:   .asciz "tab.full.remove_idx3_p3_ret1"
n_k_swapcnt:.asciz "tab.full.count7"
n_k_swapp3: .asciz "tab.full.p3_gone"
n_k_swapp7: .asciz "tab.full.p7_at3"
n_k_swapp4: .asciz "tab.full.p4_still4"
n_k_swapname:.asciz "tab.full.slot3_name_p7"
n_k_clr:    .asciz "tab.clear.count0"
n_k_clrcnt: .asciz "tab.clear.listed_count0"
n_k_clralex:.asciz "tab.clear.alex_gone"
n_k_clrname:.asciz "tab.clear.entry0_null"
n_k_clrhdr: .asciz "tab.clear.header_kept"
n_k_clrhlen:.asciz "tab.clear.header_len3"
n_k_clrftr: .asciz "tab.clear.footer_kept"

n_k_prep1:  .asciz "tab.serialize.prep_alex"
n_k_prep2:  .asciz "tab.serialize.prep_steve"
n_k_prepl:  .asciz "tab.serialize.prep_steve_unlisted"
n_k_sercap: .asciz "tab.serialize.len464"
n_k_sermag: .asciz "tab.serialize.magic"
n_k_sernull:.asciz "tab.serialize.null_tl_reject"
n_k_sernulo:.asciz "tab.serialize.null_out_reject"
n_k_sershort:.asciz "tab.serialize.short_cap_reject"
n_k_de:     .asciz "tab.deserialize.ok"
n_k_decnt:  .asciz "tab.deserialize.count2"
n_k_delc:   .asciz "tab.deserialize.listed_count1"
n_k_dehdr:  .asciz "tab.deserialize.header_srv"
n_k_dehln:  .asciz "tab.deserialize.header_len3"
n_k_defrt:  .asciz "tab.deserialize.footer_ping"
n_k_defrln: .asciz "tab.deserialize.footer_len10"
n_k_defa:   .asciz "tab.deserialize.find_alex0"
n_k_defs:   .asciz "tab.deserialize.find_steve1"
n_k_den0:   .asciz "tab.deserialize.name0_alex"
n_k_den1:   .asciz "tab.deserialize.name1_steve"
n_k_delat0: .asciz "tab.deserialize.latency0_25"
n_k_delat1: .asciz "tab.deserialize.latency1_80"
n_k_degm0:  .asciz "tab.deserialize.gm0_0"
n_k_degm1:  .asciz "tab.deserialize.gm1_1"
n_k_deil0:  .asciz "tab.deserialize.listed0_1"
n_k_deil1:  .asciz "tab.deserialize.listed1_0"

n_k_delen:  .asciz "tab.deserialize.short_len_reject"
n_k_demag:  .asciz "tab.deserialize.bad_magic_reject"
n_k_dehln64:.asciz "tab.deserialize.bad_headerlen_reject"
n_k_defln64:.asciz "tab.deserialize.bad_footerlen_reject"
n_k_decnt9: .asciz "tab.deserialize.bad_count9_reject"
n_k_denl0:  .asciz "tab.deserialize.entry_namelen0_reject"
n_k_denl17: .asciz "tab.deserialize.entry_namelen17_reject"
n_k_delatm2:.asciz "tab.deserialize.entry_latency_m2_reject"
n_k_delathi:.asciz "tab.deserialize.entry_latency_over_max_reject"
n_k_degm4:  .asciz "tab.deserialize.entry_gm4_reject"
n_k_deil2:  .asciz "tab.deserialize.entry_listed2_reject"
n_k_de0:    .asciz "tab.deserialize.count0_ok"
n_k_de0cnt: .asciz "tab.deserialize.count0_count"

.section .text

.type t15k_str, @function
# rdi=actual ptr, rsi=expected cstr, rdx=name
t15k_str:
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     r12, rdx
    mov     rdi, rbx
    call    rt_strcmp
    mov     edi, eax
    xor     esi, esi
    mov     rdx, r12
    call    rt_check_eq
    pop     r12
    pop     rbx
    ret

.type t15k_eq, @function
# rdi=actual, esi=expected, rdx=name
t15k_eq:
    jmp     rt_check_eq

# copy s15k_buf -> s15k_buf2 (464 bytes)
.type t15k_reset_buf2, @function
t15k_reset_buf2:
    lea     rdi, [rip + s15k_buf2]
    lea     rsi, [rip + s15k_buf]
    mov     edx, 464
    call    rt_memcpy
    ret

# call tablist_deserialize(buf2,464) and expect NULL
.type t15k_de_bad, @function
# rdi=name
t15k_de_bad:
    push    rbx
    mov     rbx, rdi
    lea     rdi, [rip + s15k_buf2]
    mov     esi, 464
    call    tablist_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    mov     rdx, rbx
    call    rt_check_eq
    pop     rbx
    ret

.global selftest15k_main
.type selftest15k_main, @function
selftest15k_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    sub     rsp, 16

    call    tablist_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_k_cre]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_cnt0]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_listed_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_lc0]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_header_len
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_h0]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_get_header
    mov     rdi, rax
    lea     rsi, [rip + k_empty]
    lea     rdx, [rip + n_k_h0s]
    call    t15k_str
    mov     rdi, rbx
    call    tablist_footer_len
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_f0]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_get_footer
    mov     rdi, rax
    lea     rsi, [rip + k_empty]
    lea     rdx, [rip + n_k_f0s]
    call    t15k_str
    mov     rdi, rbx
    lea     rsi, [rip + k_alex]
    mov     edx, 4
    call    tablist_find
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_find0]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    tablist_get_latency
    mov     edi, eax
    mov     esi, -2
    lea     rdx, [rip + n_k_lat0]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    tablist_get_gamemode
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_gm0]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    tablist_entry_name
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_k_name0]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    tablist_entry_name_len
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_nlen0]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    tablist_is_listed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_list0]
    call    rt_check_eq

    # header
    mov     rdi, rbx
    lea     rsi, [rip + k_serv]
    mov     edx, 9
    call    tablist_set_header
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_hs]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_get_header
    mov     rdi, rax
    lea     rsi, [rip + k_serv]
    lea     rdx, [rip + n_k_hstr]
    call    t15k_str
    mov     rdi, rbx
    call    tablist_header_len
    mov     edi, eax
    mov     esi, 9
    lea     rdx, [rip + n_k_hlen]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_serv]
    mov     edx, 64
    call    tablist_set_header
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_hlong]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_header_len
    mov     edi, eax
    mov     esi, 9
    lea     rdx, [rip + n_k_hkept]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 2
    call    tablist_set_header
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_hkp]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_header_len
    mov     edi, eax
    mov     esi, 9
    lea     rdx, [rip + n_k_hkp2]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    call    tablist_set_header
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_hclr]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_header_len
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_hclr0]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_get_header
    mov     rdi, rax
    lea     rsi, [rip + k_empty]
    lea     rdx, [rip + n_k_hclrs]
    call    t15k_str
    mov     rdi, rbx
    lea     rsi, [rip + k_srv]
    mov     edx, 3
    call    tablist_set_header
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_hsrv]
    call    rt_check_eq

    # footer
    mov     rdi, rbx
    lea     rsi, [rip + k_ping]
    mov     edx, 10
    call    tablist_set_footer
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_fs]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_get_footer
    mov     rdi, rax
    lea     rsi, [rip + k_ping]
    lea     rdx, [rip + n_k_fstr]
    call    t15k_str
    mov     rdi, rbx
    call    tablist_footer_len
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + n_k_flen]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_ping]
    mov     edx, 64
    call    tablist_set_footer
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_flong]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_footer_len
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + n_k_fkept]
    call    rt_check_eq

    # add entries
    mov     rdi, rbx
    lea     rsi, [rip + k_alex]
    mov     edx, 4
    mov     ecx, 25
    xor     r8d, r8d
    call    tablist_add
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_a0]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_steve]
    mov     edx, 5
    mov     ecx, 80
    mov     r8d, 1
    call    tablist_add
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_a1]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_hero]
    mov     edx, 9
    mov     ecx, -1
    mov     r8d, 3
    call    tablist_add
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_k_a2]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_count
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_k_cnt3]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_listed_count
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_k_lc3]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_alex]
    mov     edx, 4
    mov     ecx, 10
    xor     r8d, r8d
    call    tablist_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_dup]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_count
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_k_cnt3b]
    call    rt_check_eq
    # add validation
    xor     edi, edi
    lea     rsi, [rip + k_alex]
    mov     edx, 4
    mov     ecx, 25
    xor     r8d, r8d
    call    tablist_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_anull]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 4
    mov     ecx, 25
    xor     r8d, r8d
    call    tablist_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_aname]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_zed]
    xor     edx, edx
    mov     ecx, 25
    xor     r8d, r8d
    call    tablist_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_alen0]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_zed]
    mov     edx, 17
    mov     ecx, 25
    xor     r8d, r8d
    call    tablist_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_alen17]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_zed]
    mov     edx, 3
    mov     ecx, -2
    xor     r8d, r8d
    call    tablist_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_alatm2]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_zed]
    mov     edx, 3
    mov     ecx, 1000001
    xor     r8d, r8d
    call    tablist_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_alatmax]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_zed]
    mov     edx, 3
    mov     ecx, 25
    mov     r8d, 4
    call    tablist_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_agm4]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_zed]
    mov     edx, 3
    mov     ecx, 25
    mov     r8d, -1
    call    tablist_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_agmneg]
    call    rt_check_eq

    # find
    mov     rdi, rbx
    lea     rsi, [rip + k_alex]
    mov     edx, 4
    call    tablist_find
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_fa]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_steve]
    mov     edx, 5
    call    tablist_find
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_fs2]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_hero]
    mov     edx, 9
    call    tablist_find
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_k_fh]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_zed]
    mov     edx, 3
    call    tablist_find
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_fz]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 3
    call    tablist_find
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_fnull]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_zed]
    xor     edx, edx
    call    tablist_find
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_flen0]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_zed]
    mov     edx, 17
    call    tablist_find
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_flen17]
    call    rt_check_eq

    # latency & fields
    mov     rdi, rbx
    xor     esi, esi
    call    tablist_get_latency
    mov     edi, eax
    mov     esi, 25
    lea     rdx, [rip + n_k_l0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    tablist_get_latency
    mov     edi, eax
    mov     esi, 80
    lea     rdx, [rip + n_k_l1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    call    tablist_get_latency
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_l2]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    call    tablist_get_latency
    mov     edi, eax
    mov     esi, -2
    lea     rdx, [rip + n_k_l3]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, -1
    call    tablist_get_latency
    mov     edi, eax
    mov     esi, -2
    lea     rdx, [rip + n_k_lneg]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    tablist_entry_name
    mov     rdi, rax
    lea     rsi, [rip + k_alex]
    lea     rdx, [rip + n_k_n0]
    call    t15k_str
    mov     rdi, rbx
    mov     esi, 1
    call    tablist_entry_name
    mov     rdi, rax
    lea     rsi, [rip + k_steve]
    lea     rdx, [rip + n_k_n1]
    call    t15k_str
    mov     rdi, rbx
    mov     esi, 2
    call    tablist_entry_name
    mov     rdi, rax
    lea     rsi, [rip + k_hero]
    lea     rdx, [rip + n_k_n2]
    call    t15k_str
    mov     rdi, rbx
    xor     esi, esi
    call    tablist_entry_name_len
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_k_nl0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    tablist_entry_name_len
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_k_nl1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    call    tablist_entry_name_len
    mov     edi, eax
    mov     esi, 9
    lea     rdx, [rip + n_k_nl2]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 5
    call    tablist_entry_name
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_k_nptr5]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    tablist_get_gamemode
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_g0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    tablist_get_gamemode
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_g1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    call    tablist_get_gamemode
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_k_g2]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    call    tablist_get_gamemode
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_g3]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    tablist_is_listed
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_il0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    tablist_is_listed
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_il1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    call    tablist_is_listed
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_il2]
    call    rt_check_eq

    # set latency operations
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 120
    call    tablist_set_latency
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_sl]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    tablist_get_latency
    mov     edi, eax
    mov     esi, 120
    lea     rdx, [rip + n_k_slg]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, -2
    call    tablist_set_latency
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_slm2]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    tablist_get_latency
    mov     edi, eax
    mov     esi, 120
    lea     rdx, [rip + n_k_slkept]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 1000001
    call    tablist_set_latency
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_slmax1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 9
    mov     edx, 50
    call    tablist_set_latency
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_slidx]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 1000000
    call    tablist_set_latency
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_slmaxok]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    tablist_get_latency
    mov     edi, eax
    mov     esi, 1000000
    lea     rdx, [rip + n_k_slmaxg]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 80
    call    tablist_set_latency
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_slback]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    tablist_get_latency
    mov     edi, eax
    mov     esi, 80
    lea     rdx, [rip + n_k_slbackg]
    call    rt_check_eq

    # add_latency
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 10
    call    tablist_add_latency
    mov     edi, eax
    mov     esi, 35
    lea     rdx, [rip + n_k_al10]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, -100
    call    tablist_add_latency
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_alneg]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 10
    call    tablist_add_latency
    mov     edi, eax
    mov     esi, 9
    lea     rdx, [rip + n_k_al9]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 5000000
    call    tablist_add_latency
    mov     edi, eax
    mov     esi, 1000000
    lea     rdx, [rip + n_k_alhi]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, -2000000
    call    tablist_add_latency
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_allo]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 9
    mov     edx, 1
    call    tablist_add_latency
    mov     edi, eax
    mov     esi, 0x80000000
    lea     rdx, [rip + n_k_albad]
    call    rt_check_eq
    xor     edi, edi
    xor     esi, esi
    mov     edx, 1
    call    tablist_add_latency
    mov     edi, eax
    mov     esi, 0x80000000
    lea     rdx, [rip + n_k_alnull]
    call    rt_check_eq
    # restore latencies 25/80
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 25
    call    tablist_set_latency
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 80
    call    tablist_set_latency

    # gamemode / listed setters
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 2
    call    tablist_set_gamemode
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_sg2]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    tablist_get_gamemode
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_k_sg2g]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 4
    call    tablist_set_gamemode
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_sg4]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    tablist_get_gamemode
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_k_sg2k]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    call    tablist_set_gamemode
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_sg0]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    tablist_get_gamemode
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_sg0g]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    xor     edx, edx
    call    tablist_set_listed
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_sl0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    tablist_is_listed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_il1b]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_listed_count
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_k_lc2]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 2
    call    tablist_set_listed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_sl2]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    tablist_is_listed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_il1c]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 9
    mov     edx, 1
    call    tablist_set_listed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_slbad]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_listed_count
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_k_lc2b]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 1
    call    tablist_set_listed
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_sl1]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_listed_count
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_k_lc3b]
    call    rt_check_eq

    # remove middle idx1 (Steve -> Herobrine swaps in)
    mov     rdi, rbx
    mov     esi, 1
    call    tablist_remove
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_r1]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_count
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_k_r1cnt]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_steve]
    mov     edx, 5
    call    tablist_find
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_r1no]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_hero]
    mov     edx, 9
    call    tablist_find
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_r1swap]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_alex]
    mov     edx, 4
    call    tablist_find
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_r1alex]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    tablist_entry_name
    mov     rdi, rax
    lea     rsi, [rip + k_hero]
    lea     rdx, [rip + n_k_r1name]
    call    t15k_str
    mov     rdi, rbx
    mov     esi, 1
    call    tablist_get_latency
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_r1lat]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    tablist_get_gamemode
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_k_r1gm]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    tablist_is_listed
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_r1listed]
    call    rt_check_eq
    # remove last
    mov     rdi, rbx
    mov     esi, 1
    call    tablist_remove
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_rlast]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_count
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_rlastc]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_hero]
    mov     edx, 9
    call    tablist_find
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_rlastn]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    tablist_entry_name
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_k_rlastu]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    tablist_entry_name_len
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_rlastl]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    tablist_remove
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_rinv]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_count
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_rcnt1]
    call    rt_check_eq
    xor     edi, edi
    xor     esi, esi
    call    tablist_remove
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_rnull]
    call    rt_check_eq

    # fill to 8 and test full/swap-remove
    mov     rdi, rbx
    lea     rsi, [rip + k_p1]
    mov     edx, 2
    mov     ecx, 10
    mov     r8d, 1
    call    tablist_add
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_fill1]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_p2]
    mov     edx, 2
    mov     ecx, 10
    mov     r8d, 1
    call    tablist_add
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_k_fill2]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_p3]
    mov     edx, 2
    mov     ecx, 10
    mov     r8d, 1
    call    tablist_add
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_k_fill3]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_p4]
    mov     edx, 2
    mov     ecx, 10
    mov     r8d, 1
    call    tablist_add
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_k_fill4]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_p5]
    mov     edx, 2
    mov     ecx, 10
    mov     r8d, 1
    call    tablist_add
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_k_fill5]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_p6]
    mov     edx, 2
    mov     ecx, 10
    mov     r8d, 1
    call    tablist_add
    mov     edi, eax
    mov     esi, 6
    lea     rdx, [rip + n_k_fill6]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_p7]
    mov     edx, 2
    mov     ecx, 10
    mov     r8d, 1
    call    tablist_add
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + n_k_fill7]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_count
    mov     edi, eax
    mov     esi, 8
    lea     rdx, [rip + n_k_fillcnt]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_p8]
    mov     edx, 2
    mov     ecx, 10
    mov     r8d, 1
    call    tablist_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_full]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_count
    mov     edi, eax
    mov     esi, 8
    lea     rdx, [rip + n_k_fullcnt]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    call    tablist_remove
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_swap]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_count
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + n_k_swapcnt]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_p3]
    mov     edx, 2
    call    tablist_find
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_swapp3]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_p7]
    mov     edx, 2
    call    tablist_find
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_k_swapp7]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_p4]
    mov     edx, 2
    call    tablist_find
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_k_swapp4]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    call    tablist_entry_name
    mov     rdi, rax
    lea     rsi, [rip + k_p7]
    lea     rdx, [rip + n_k_swapname]
    call    t15k_str
    mov     rdi, rbx
    call    tablist_clear_entries
    mov     rdi, rbx
    call    tablist_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_clr]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_listed_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_clrcnt]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_alex]
    mov     edx, 4
    call    tablist_find
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_k_clralex]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    tablist_entry_name
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_k_clrname]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_get_header
    mov     rdi, rax
    lea     rsi, [rip + k_srv]
    lea     rdx, [rip + n_k_clrhdr]
    call    t15k_str
    mov     rdi, rbx
    call    tablist_header_len
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_k_clrhlen]
    call    rt_check_eq
    mov     rdi, rbx
    call    tablist_get_footer
    mov     rdi, rax
    lea     rsi, [rip + k_ping]
    lea     rdx, [rip + n_k_clrftr]
    call    t15k_str

    # prepare serialize state
    mov     rdi, rbx
    lea     rsi, [rip + k_alex]
    mov     edx, 4
    mov     ecx, 25
    xor     r8d, r8d
    call    tablist_add
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_prep1]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + k_steve]
    mov     edx, 5
    mov     ecx, 80
    mov     r8d, 1
    call    tablist_add
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_prep2]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    xor     edx, edx
    call    tablist_set_listed
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_prepl]
    call    rt_check_eq

    mov     rdi, rbx
    lea     rsi, [rip + s15k_buf]
    mov     edx, 464
    call    tablist_serialize
    mov     edi, eax
    mov     esi, 464
    lea     rdx, [rip + n_k_sercap]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15k_buf]
    mov     esi, 0x31304C54
    lea     rdx, [rip + n_k_sermag]
    call    rt_check_eq
    xor     edi, edi
    lea     rsi, [rip + s15k_buf]
    mov     edx, 464
    call    tablist_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_sernull]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 464
    call    tablist_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_sernulo]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + s15k_buf]
    mov     edx, 463
    call    tablist_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_sershort]
    call    rt_check_eq

    lea     rdi, [rip + s15k_buf]
    mov     esi, 464
    call    tablist_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_k_de]
    call    rt_check_eq
    mov     rdi, r12
    call    tablist_count
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_k_decnt]
    call    rt_check_eq
    mov     rdi, r12
    call    tablist_listed_count
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_delc]
    call    rt_check_eq
    mov     rdi, r12
    call    tablist_get_header
    mov     rdi, rax
    lea     rsi, [rip + k_srv]
    lea     rdx, [rip + n_k_dehdr]
    call    t15k_str
    mov     rdi, r12
    call    tablist_header_len
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_k_dehln]
    call    rt_check_eq
    mov     rdi, r12
    call    tablist_get_footer
    mov     rdi, rax
    lea     rsi, [rip + k_ping]
    lea     rdx, [rip + n_k_defrt]
    call    t15k_str
    mov     rdi, r12
    call    tablist_footer_len
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + n_k_defrln]
    call    rt_check_eq
    mov     rdi, r12
    lea     rsi, [rip + k_alex]
    mov     edx, 4
    call    tablist_find
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_defa]
    call    rt_check_eq
    mov     rdi, r12
    lea     rsi, [rip + k_steve]
    mov     edx, 5
    call    tablist_find
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_defs]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    call    tablist_entry_name
    mov     rdi, rax
    lea     rsi, [rip + k_alex]
    lea     rdx, [rip + n_k_den0]
    call    t15k_str
    mov     rdi, r12
    mov     esi, 1
    call    tablist_entry_name
    mov     rdi, rax
    lea     rsi, [rip + k_steve]
    lea     rdx, [rip + n_k_den1]
    call    t15k_str
    mov     rdi, r12
    xor     esi, esi
    call    tablist_get_latency
    mov     edi, eax
    mov     esi, 25
    lea     rdx, [rip + n_k_delat0]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    call    tablist_get_latency
    mov     edi, eax
    mov     esi, 80
    lea     rdx, [rip + n_k_delat1]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    call    tablist_get_gamemode
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_degm0]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    call    tablist_get_gamemode
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_degm1]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    call    tablist_is_listed
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_k_deil0]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    call    tablist_is_listed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_deil1]
    call    rt_check_eq

    # deserialize failures
    lea     rdi, [rip + s15k_buf]
    mov     esi, 463
    call    tablist_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_k_delen]
    call    rt_check_eq
    call    t15k_reset_buf2
    mov     dword ptr [rip + s15k_buf2], 0x31304C55
    lea     rdi, [rip + n_k_demag]
    call    t15k_de_bad
    call    t15k_reset_buf2
    mov     dword ptr [rip + s15k_buf2 + 4], 64
    lea     rdi, [rip + n_k_dehln64]
    call    t15k_de_bad
    call    t15k_reset_buf2
    mov     dword ptr [rip + s15k_buf2 + 72], 64
    lea     rdi, [rip + n_k_defln64]
    call    t15k_de_bad
    call    t15k_reset_buf2
    mov     dword ptr [rip + s15k_buf2 + 140], 9
    lea     rdi, [rip + n_k_decnt9]
    call    t15k_de_bad
    call    t15k_reset_buf2
    mov     dword ptr [rip + s15k_buf2 + 144 + 20], 0
    lea     rdi, [rip + n_k_denl0]
    call    t15k_de_bad
    call    t15k_reset_buf2
    mov     dword ptr [rip + s15k_buf2 + 144 + 20], 17
    lea     rdi, [rip + n_k_denl17]
    call    t15k_de_bad
    call    t15k_reset_buf2
    mov     dword ptr [rip + s15k_buf2 + 144 + 24], -2
    lea     rdi, [rip + n_k_delatm2]
    call    t15k_de_bad
    call    t15k_reset_buf2
    mov     dword ptr [rip + s15k_buf2 + 144 + 24], 1000001
    lea     rdi, [rip + n_k_delathi]
    call    t15k_de_bad
    call    t15k_reset_buf2
    mov     dword ptr [rip + s15k_buf2 + 144 + 28], 4
    lea     rdi, [rip + n_k_degm4]
    call    t15k_de_bad
    call    t15k_reset_buf2
    mov     dword ptr [rip + s15k_buf2 + 144 + 32], 2
    lea     rdi, [rip + n_k_deil2]
    call    t15k_de_bad
    call    t15k_reset_buf2
    mov     dword ptr [rip + s15k_buf2 + 140], 0
    lea     rdi, [rip + s15k_buf2]
    mov     esi, 464
    call    tablist_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_k_de0]
    call    rt_check_eq
    mov     rdi, r12
    call    tablist_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_k_de0cnt]
    call    rt_check_eq

    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
