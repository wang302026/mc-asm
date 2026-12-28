.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 4 selftests: playpacket2 codecs
# ---------------------------------------------------------------------------

.section .bss
.align 16
t15p_joininfo: .skip 64
t15p_out48:    .skip 64
t15p_dimbuf:   .skip 96
t15p_out32:    .skip 64
t15p_namebuf:  .skip 64
t15p_out64:    .skip 64
t15p_ids:      .skip 64
t15p_outids:   .skip 64
t15p_out24:    .skip 64
t15p_out16:    .skip 64
t15p_copy:     .skip 512

.section .rodata
.align 8
p2_x:      .double 12.5
p2_y:      .double 64.0
p2_z:      .double -3.25
p2_pitch:  .double 15.0
p2_yaw:    .double 90.0
p2_health: .double 17.5
p2_sat:    .double 4.25

p2_dim:   .asciz "minecraft:overworld"
p2_name:  .asciz "Steve"

n_pj_id:    .asciz "play2.join.id"
n_pj_ok:    .asciz "play2.join.parse_ok"
n_pj_eid:   .asciz "play2.join.entity_id"
n_pj_hc:    .asciz "play2.join.hardcore"
n_pj_gm:    .asciz "play2.join.gamemode"
n_pj_prev:  .asciz "play2.join.prev_gm"
n_pj_max:   .asciz "play2.join.max_players"
n_pj_view:  .asciz "play2.join.view_distance"
n_pj_sim:   .asciz "play2.join.sim_distance"
n_pj_dlen:  .asciz "play2.join.dim_len"
n_pj_seed:  .asciz "play2.join.seed"
n_pj_dstr:  .asciz "play2.join.dim_string"
n_pj_trunc: .asciz "play2.join.trunc_reject"
n_pj_trail: .asciz "play2.join.trailing_reject"
n_pj_bad:   .asciz "play2.join.bad_view_build"

n_pl_id:    .asciz "play2.playerlist.id"
n_pl_ok:    .asciz "play2.playerlist.parse_ok"
n_pl_nlen:  .asciz "play2.playerlist.name_len"
n_pl_name:  .asciz "play2.playerlist.name"
n_pl_gm:    .asciz "play2.playerlist.gamemode"
n_pl_ping:  .asciz "play2.playerlist.ping"
n_pl_lo:    .asciz "play2.playerlist.uuid_lo"
n_pl_hi:    .asciz "play2.playerlist.uuid_hi"
n_pl_b0:    .asciz "play2.playerlist.empty_name_build"
n_pl_b1:    .asciz "play2.playerlist.long_name_build"
n_pl_b2:    .asciz "play2.playerlist.bad_gm_build"
n_pl_trunc: .asciz "play2.playerlist.trunc_reject"

n_pe_id:    .asciz "play2.spawn.id"
n_pe_ok:    .asciz "play2.spawn.parse_ok"
n_pe_eid:   .asciz "play2.spawn.entity_id"
n_pe_type:  .asciz "play2.spawn.type"
n_pe_lo:    .asciz "play2.spawn.uuid_lo"
n_pe_hi:    .asciz "play2.spawn.uuid_hi"
n_pe_x:     .asciz "play2.spawn.x"
n_pe_y:     .asciz "play2.spawn.y"
n_pe_z:     .asciz "play2.spawn.z"
n_pe_pitch: .asciz "play2.spawn.pitch"
n_pe_yaw:   .asciz "play2.spawn.yaw"
n_pe_bad1:  .asciz "play2.spawn.neg_eid_build"
n_pe_bad2:  .asciz "play2.spawn.bad_type_build"

n_pd_id:    .asciz "play2.destroy.id"
n_pd_cnt:   .asciz "play2.destroy.count"
n_pd_i0:    .asciz "play2.destroy.id0"
n_pd_i1:    .asciz "play2.destroy.id1"
n_pd_i2:    .asciz "play2.destroy.id2"
n_pd_i3:    .asciz "play2.destroy.id3"
n_pd_cap:   .asciz "play2.destroy.cap_reject"
n_pd_neg:   .asciz "play2.destroy.neg_build"
n_pd_zero:  .asciz "play2.destroy.zero_ok"

n_ph_id:    .asciz "play2.health.id"
n_ph_ok:    .asciz "play2.health.parse_ok"
n_ph_h:     .asciz "play2.health.health"
n_ph_food:  .asciz "play2.health.food"
n_ph_sat:   .asciz "play2.health.saturation"
n_ph_b1:    .asciz "play2.health.bad_food_build"
n_ph_b2:    .asciz "play2.health.neg_health_build"
n_ph_b3:    .asciz "play2.health.bad_sat_build"
n_ph_trail: .asciz "play2.health.trailing_reject"

n_pw_id:    .asciz "play2.weather.id"
n_pw_ok:    .asciz "play2.weather.parse_ok"
n_pw_state: .asciz "play2.weather.state"
n_pw_dur:   .asciz "play2.weather.duration"
n_pw_light: .asciz "play2.weather.lightning"
n_pw_b1:    .asciz "play2.weather.bad_state_build"
n_pw_b2:    .asciz "play2.weather.zero_duration_build"
n_pw_b3:    .asciz "play2.weather.bad_lightning_build"

.section .text

# exact double compare (values are f32-representable)
.type t15p_dbl_eq, @function
t15p_dbl_eq:
    ucomisd xmm0, xmm1
    sete    al
    setnp   cl
    and     al, cl
    movzx   eax, al
    ret

.global selftest15d_main
.type selftest15d_main, @function
selftest15d_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 80

# ------------------ Join Game ------------------
    mov     dword ptr [rip + t15p_joininfo + 0], 42
    mov     dword ptr [rip + t15p_joininfo + 4], 1
    mov     dword ptr [rip + t15p_joininfo + 8], 1
    mov     dword ptr [rip + t15p_joininfo + 12], 0
    mov     dword ptr [rip + t15p_joininfo + 16], 20
    mov     dword ptr [rip + t15p_joininfo + 20], 12
    mov     dword ptr [rip + t15p_joininfo + 24], 8
    mov     rax, 0x1122334455667788
    mov     qword ptr [rip + t15p_joininfo + 32], rax
    lea     rax, [rip + p2_dim]
    mov     qword ptr [rip + t15p_joininfo + 40], rax
    mov     qword ptr [rip + t15p_joininfo + 48], 19
    lea     rdi, [rip + t15p_joininfo]
    call    pp2_join_build
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pj_ok]
    call    rt_check_eq
    mov     rdi, rbx
    call    packet_writer_data
    mov     r12, rax
    mov     r13, rdx
    mov     rdi, r12
    mov     rsi, r13
    call    pp_packet_id
    mov     edi, eax
    mov     esi, 0x2B
    lea     rdx, [rip + n_pj_id]
    call    rt_check_eq
    mov     rdi, r12
    mov     rsi, r13
    lea     rdx, [rip + t15p_out48]
    lea     rcx, [rip + t15p_dimbuf]
    mov     r8d, 32
    call    pp2_join_parse
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pj_ok]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15p_out48 + 0]
    mov     esi, 42
    lea     rdx, [rip + n_pj_eid]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15p_out48 + 4]
    mov     esi, 1
    lea     rdx, [rip + n_pj_hc]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15p_out48 + 8]
    mov     esi, 1
    lea     rdx, [rip + n_pj_gm]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15p_out48 + 12]
    xor     esi, esi
    lea     rdx, [rip + n_pj_prev]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15p_out48 + 16]
    mov     esi, 20
    lea     rdx, [rip + n_pj_max]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15p_out48 + 20]
    mov     esi, 12
    lea     rdx, [rip + n_pj_view]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15p_out48 + 24]
    mov     esi, 8
    lea     rdx, [rip + n_pj_sim]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15p_out48 + 28]
    mov     esi, 19
    lea     rdx, [rip + n_pj_dlen]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t15p_out48 + 32]
    mov     rsi, 0x1122334455667788
    lea     rdx, [rip + n_pj_seed]
    # compare qword via xor/ or
    xor     rdi, rsi
    setz    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pj_seed]
    call    rt_check_eq
    lea     rdi, [rip + t15p_dimbuf]
    lea     rsi, [rip + p2_dim]
    call    rt_strcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pj_dstr]
    call    rt_check_eq
    # truncated reject
    mov     rdi, r12
    lea     rsi, [r13 - 1]
    lea     rdx, [rip + t15p_out48]
    lea     rcx, [rip + t15p_dimbuf]
    mov     r8d, 32
    call    pp2_join_parse
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pj_trunc]
    call    rt_check_eq
    # trailing byte reject
    lea     rdi, [rip + t15p_copy]
    mov     rsi, r12
    mov     rdx, r13
    call    rt_memcpy
    lea     rax, [rip + t15p_copy]
    mov     byte ptr [rax + r13], 0
    lea     rdi, [rip + t15p_copy]
    lea     rsi, [r13 + 1]
    lea     rdx, [rip + t15p_out48]
    lea     rcx, [rip + t15p_dimbuf]
    mov     r8d, 32
    call    pp2_join_parse
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pj_trail]
    call    rt_check_eq
    # bad view distance build
    mov     dword ptr [rip + t15p_joininfo + 20], 64
    lea     rdi, [rip + t15p_joininfo]
    call    pp2_join_build
    mov     rdi, rax
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pj_bad]
    call    rt_check_eq
    mov     dword ptr [rip + t15p_joininfo + 20], 12

# ------------------ Player List Add ------------------
    lea     rdi, [rip + p2_name]
    mov     rsi, 5
    mov     rdx, 0x0102030405060708
    mov     rcx, 0x1112131415161718
    mov     r8d, 1
    mov     r9d, 37
    call    pp2_player_list_build
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pl_ok]
    call    rt_check_eq
    mov     rdi, rbx
    call    packet_writer_data
    mov     r12, rax
    mov     r13, rdx
    mov     rdi, r12
    mov     rsi, r13
    call    pp_packet_id
    mov     edi, eax
    mov     esi, 0x3A
    lea     rdx, [rip + n_pl_id]
    call    rt_check_eq
    mov     rdi, r12
    mov     rsi, r13
    lea     rdx, [rip + t15p_namebuf]
    mov     ecx, 32
    lea     r8, [rip + t15p_out32]
    call    pp2_player_list_parse
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pl_ok]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15p_out32 + 0]
    mov     esi, 5
    lea     rdx, [rip + n_pl_nlen]
    call    rt_check_eq
    lea     rdi, [rip + t15p_namebuf]
    lea     rsi, [rip + p2_name]
    call    rt_strcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pl_name]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15p_out32 + 4]
    mov     esi, 1
    lea     rdx, [rip + n_pl_gm]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15p_out32 + 8]
    mov     esi, 37
    lea     rdx, [rip + n_pl_ping]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t15p_out32 + 16]
    mov     rsi, 0x0102030405060708
    xor     rdi, rsi
    setz    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pl_lo]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t15p_out32 + 24]
    mov     rsi, 0x1112131415161718
    xor     rdi, rsi
    setz    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pl_hi]
    call    rt_check_eq
    # bad builders
    lea     rdi, [rip + p2_name]
    xor     esi, esi
    mov     rdx, 1
    mov     rcx, 2
    mov     r8d, 0
    mov     r9d, 0
    call    pp2_player_list_build
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pl_b0]
    call    rt_check_eq
    lea     rdi, [rip + p2_name]
    mov     esi, 17
    mov     rdx, 1
    mov     rcx, 2
    mov     r8d, 0
    mov     r9d, 0
    call    pp2_player_list_build
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pl_b1]
    call    rt_check_eq
    lea     rdi, [rip + p2_name]
    mov     esi, 5
    mov     rdx, 1
    mov     rcx, 2
    mov     r8d, 4
    xor     r9d, r9d
    call    pp2_player_list_build
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pl_b2]
    call    rt_check_eq
    # trunc reject
    mov     rdi, r12
    lea     rsi, [r13 - 1]
    lea     rdx, [rip + t15p_namebuf]
    mov     ecx, 32
    lea     r8, [rip + t15p_out32]
    call    pp2_player_list_parse
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pl_trunc]
    call    rt_check_eq

# ------------------ Spawn Entity ------------------
    mov     edi, 1234
    mov     esi, 7
    mov     rdx, 0xAAAAAAAAAAAAAAAA
    mov     rcx, 0xBBBBBBBBBBBBBBBB
    movsd   xmm0, qword ptr [rip + p2_x]
    movsd   xmm1, qword ptr [rip + p2_y]
    movsd   xmm2, qword ptr [rip + p2_z]
    movsd   xmm3, qword ptr [rip + p2_pitch]
    movsd   xmm4, qword ptr [rip + p2_yaw]
    call    pp2_spawn_entity_build
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pe_ok]
    call    rt_check_eq
    mov     rdi, rbx
    call    packet_writer_data
    mov     r12, rax
    mov     r13, rdx
    mov     rdi, r12
    mov     rsi, r13
    call    pp_packet_id
    mov     edi, eax
    mov     esi, 0x01
    lea     rdx, [rip + n_pe_id]
    call    rt_check_eq
    mov     rdi, r12
    mov     rsi, r13
    lea     rdx, [rip + t15p_out64]
    call    pp2_spawn_entity_parse
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pe_ok]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15p_out64 + 0]
    mov     esi, 1234
    lea     rdx, [rip + n_pe_eid]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15p_out64 + 4]
    mov     esi, 7
    lea     rdx, [rip + n_pe_type]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t15p_out64 + 8]
    mov     rsi, 0xAAAAAAAAAAAAAAAA
    xor     rdi, rsi
    setz    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pe_lo]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t15p_out64 + 16]
    mov     rsi, 0xBBBBBBBBBBBBBBBB
    xor     rdi, rsi
    setz    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pe_hi]
    call    rt_check_eq
    movsd   xmm0, qword ptr [rip + t15p_out64 + 24]
    movsd   xmm1, qword ptr [rip + p2_x]
    call    t15p_dbl_eq
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pe_x]
    call    rt_check_eq
    movsd   xmm0, qword ptr [rip + t15p_out64 + 32]
    movsd   xmm1, qword ptr [rip + p2_y]
    call    t15p_dbl_eq
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pe_y]
    call    rt_check_eq
    movsd   xmm0, qword ptr [rip + t15p_out64 + 40]
    movsd   xmm1, qword ptr [rip + p2_z]
    call    t15p_dbl_eq
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pe_z]
    call    rt_check_eq
    movsd   xmm0, qword ptr [rip + t15p_out64 + 48]
    movsd   xmm1, qword ptr [rip + p2_pitch]
    call    t15p_dbl_eq
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pe_pitch]
    call    rt_check_eq
    movsd   xmm0, qword ptr [rip + t15p_out64 + 56]
    movsd   xmm1, qword ptr [rip + p2_yaw]
    call    t15p_dbl_eq
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pe_yaw]
    call    rt_check_eq
    # bad spawn builders
    mov     edi, -1
    mov     esi, 1
    xor     edx, edx
    xor     ecx, ecx
    pxor    xmm0, xmm0
    pxor    xmm1, xmm1
    pxor    xmm2, xmm2
    pxor    xmm3, xmm3
    pxor    xmm4, xmm4
    call    pp2_spawn_entity_build
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pe_bad1]
    call    rt_check_eq
    mov     edi, 1
    mov     esi, 64
    xor     edx, edx
    xor     ecx, ecx
    pxor    xmm0, xmm0
    pxor    xmm1, xmm1
    pxor    xmm2, xmm2
    pxor    xmm3, xmm3
    pxor    xmm4, xmm4
    call    pp2_spawn_entity_build
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pe_bad2]
    call    rt_check_eq

# ------------------ Destroy Entities ------------------
    mov     dword ptr [rip + t15p_ids + 0], 1
    mov     dword ptr [rip + t15p_ids + 4], 2
    mov     dword ptr [rip + t15p_ids + 8], 300
    mov     dword ptr [rip + t15p_ids + 12], 0
    lea     rdi, [rip + t15p_ids]
    mov     esi, 4
    call    pp2_destroy_entities_build
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pd_cnt]
    call    rt_check_eq
    mov     rdi, rbx
    call    packet_writer_data
    mov     r12, rax
    mov     r13, rdx
    mov     rdi, r12
    mov     rsi, r13
    call    pp_packet_id
    mov     edi, eax
    mov     esi, 0x1F
    lea     rdx, [rip + n_pd_id]
    call    rt_check_eq
    mov     rdi, r12
    mov     rsi, r13
    lea     rdx, [rip + t15p_outids]
    mov     ecx, 8
    call    pp2_destroy_entities_parse
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_pd_cnt]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15p_outids + 0]
    mov     esi, 1
    lea     rdx, [rip + n_pd_i0]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15p_outids + 4]
    mov     esi, 2
    lea     rdx, [rip + n_pd_i1]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15p_outids + 8]
    mov     esi, 300
    lea     rdx, [rip + n_pd_i2]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15p_outids + 12]
    xor     esi, esi
    lea     rdx, [rip + n_pd_i3]
    call    rt_check_eq
    # cap too small
    mov     rdi, r12
    mov     rsi, r13
    lea     rdx, [rip + t15p_outids]
    mov     ecx, 3
    call    pp2_destroy_entities_parse
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_pd_cap]
    call    rt_check_eq
    # negative id build reject
    mov     dword ptr [rip + t15p_ids + 0], -5
    lea     rdi, [rip + t15p_ids]
    mov     esi, 1
    call    pp2_destroy_entities_build
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pd_neg]
    call    rt_check_eq
    # zero count build + parse
    xor     edi, edi
    xor     esi, esi
    call    pp2_destroy_entities_build
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pd_zero]
    call    rt_check_eq
    mov     rdi, rbx
    call    packet_writer_data
    mov     rdi, rax
    mov     rsi, rdx
    xor     edx, edx
    xor     ecx, ecx
    call    pp2_destroy_entities_parse
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_pd_zero]
    call    rt_check_eq

# ------------------ Update Health ------------------
    mov     edi, 18
    movsd   xmm0, qword ptr [rip + p2_health]
    movsd   xmm1, qword ptr [rip + p2_sat]
    call    pp2_update_health_build
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ph_ok]
    call    rt_check_eq
    mov     rdi, rbx
    call    packet_writer_data
    mov     r12, rax
    mov     r13, rdx
    mov     rdi, r12
    mov     rsi, r13
    call    pp_packet_id
    mov     edi, eax
    mov     esi, 0x52
    lea     rdx, [rip + n_ph_id]
    call    rt_check_eq
    mov     rdi, r12
    mov     rsi, r13
    lea     rdx, [rip + t15p_out24]
    call    pp2_update_health_parse
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ph_ok]
    call    rt_check_eq
    movsd   xmm0, qword ptr [rip + t15p_out24 + 0]
    movsd   xmm1, qword ptr [rip + p2_health]
    call    t15p_dbl_eq
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ph_h]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15p_out24 + 8]
    mov     esi, 18
    lea     rdx, [rip + n_ph_food]
    call    rt_check_eq
    movsd   xmm0, qword ptr [rip + t15p_out24 + 16]
    movsd   xmm1, qword ptr [rip + p2_sat]
    call    t15p_dbl_eq
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ph_sat]
    call    rt_check_eq
    # bad builders
    mov     edi, 21
    pxor    xmm0, xmm0
    pxor    xmm1, xmm1
    call    pp2_update_health_build
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ph_b1]
    call    rt_check_eq
    mov     edi, 10
    movabs  rax, 0xBFF0000000000000     # -1.0
    movq    xmm0, rax
    pxor    xmm1, xmm1
    call    pp2_update_health_build
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ph_b2]
    call    rt_check_eq
    mov     edi, 10
    pxor    xmm0, xmm0
    movabs  rax, 0x4039000000000000     # 25.0
    movq    xmm1, rax
    call    pp2_update_health_build
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ph_b3]
    call    rt_check_eq
    # trailing reject
    lea     rdi, [rip + t15p_copy]
    mov     rsi, r12
    mov     rdx, r13
    call    rt_memcpy
    lea     rax, [rip + t15p_copy]
    mov     byte ptr [rax + r13], 0
    lea     rdi, [rip + t15p_copy]
    lea     rsi, [r13 + 1]
    lea     rdx, [rip + t15p_out24]
    call    pp2_update_health_parse
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ph_trail]
    call    rt_check_eq

# ------------------ Set Weather ------------------
    mov     edi, 2
    mov     esi, 6000
    mov     edx, 1
    call    pp2_set_weather_build
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pw_ok]
    call    rt_check_eq
    mov     rdi, rbx
    call    packet_writer_data
    mov     r12, rax
    mov     r13, rdx
    mov     rdi, r12
    mov     rsi, r13
    call    pp_packet_id
    mov     edi, eax
    mov     esi, 0x6E
    lea     rdx, [rip + n_pw_id]
    call    rt_check_eq
    mov     rdi, r12
    mov     rsi, r13
    lea     rdx, [rip + t15p_out16]
    call    pp2_set_weather_parse
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_pw_ok]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15p_out16 + 0]
    mov     esi, 2
    lea     rdx, [rip + n_pw_state]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15p_out16 + 4]
    mov     esi, 6000
    lea     rdx, [rip + n_pw_dur]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15p_out16 + 8]
    mov     esi, 1
    lea     rdx, [rip + n_pw_light]
    call    rt_check_eq
    # bad builders
    mov     edi, 3
    mov     esi, 100
    xor     edx, edx
    call    pp2_set_weather_build
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pw_b1]
    call    rt_check_eq
    mov     edi, 0
    xor     esi, esi
    xor     edx, edx
    call    pp2_set_weather_build
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pw_b2]
    call    rt_check_eq
    xor     edi, edi
    mov     esi, 100
    mov     edx, 2
    call    pp2_set_weather_build
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_pw_b3]
    call    rt_check_eq

    add     rsp, 80
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
