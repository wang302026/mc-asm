.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 selftests: compress, anvil_world, net, raycast, interaction
# ---------------------------------------------------------------------------

.section .bss
.align 16
t15_sv:     .skip 16
t15_sv2:    .skip 16
t15_comp:   .skip 512
t15_comp2:  .skip 512
t15_defl:   .skip 70000
t15_in:     .skip 70000
t15_out:    .skip 70000
t15_rout:   .skip 64
t15_info:   .skip 64
t15_rginfo: .skip 32
t15_sa:     .skip 32
t15_sa2:    .skip 32
t15_addr:   .skip 32
t15_wait:   .skip 16
t15_entity: .skip 32

.section .rodata
.align 8
t15_d_half:  .double 0.5
t15_d_5:     .double 5.0
t15_d_7:     .double 7.0
t15_d_64:    .double 64.0
t15_d_65:    .double 65.0
t15_d_67:    .double 67.5
t15_d_72:    .double 72.0
t15_f_dx:    .double 0.0
t15_f_dy:    .double -1.0
t15_f_dyup:  .double 1.0
t15_f_dz:    .double 0.0
t15_f_ox:    .double 5.5
t15_f_oy:    .double 67.5
t15_f_oz:    .double 5.5
t15_f2_ox:   .double 0.5
t15_f2_oy:   .double 64.5
t15_f2_oz:   .double 5.5
t15_f2_dx:   .double 1.0
t15_f3_ox:   .double 1.5
t15_f3_oy:   .double 64.5
t15_f3_oz:   .double 1.5
t15_fe_oz:   .double 10.5
t15_fe_dz:   .double -1.0
t15_fe_ox:   .double 5.5
t15_fe_oy:   .double 65.0
t15_fe_badx: .double 10.5
t15_suffix:  .double 2.5
t15_biglen:  .quad 65540

t15_host:    .asciz "localhost"
t15_motd:    .asciz "Test MOTD"
t15_jproto:  .asciz "\"protocol\":777"
t15_jonline: .asciz "\"online\":0"
t15_jmotd:   .asciz "\"description\":{\"text\":\"Test MOTD\""
t15_abc:     .asciz "abc"
t15_badprefix: .byte 0xFF,0xFF,0xFF,0xFF,0x07

n_c_defl_len:   .asciz "compress.deflate.len32"
n_c_defl_final: .asciz "compress.deflate.final"
n_c_defl_lens:  .asciz "compress.deflate.len_words"
n_c_defl_rt:    .asciz "compress.deflate.roundtrip"
n_c_big_len:    .asciz "compress.deflate.big.len"
n_c_big_f0:     .asciz "compress.deflate.big.first_not_final"
n_c_big_f1:     .asciz "compress.deflate.big.last_final"
n_c_big_rt:     .asciz "compress.deflate.big.roundtrip"
n_c_big_cmp:    .asciz "compress.deflate.big.bytes"
n_c_big_l2:     .asciz "compress.deflate.big.second_len"
n_c_z_len:      .asciz "compress.zlib.len"
n_c_z_hdr:      .asciz "compress.zlib.header"
n_c_z_rt:       .asciz "compress.zlib.roundtrip"
n_c_g_len:      .asciz "compress.gzip.len"
n_c_g_hdr:      .asciz "compress.gzip.header"
n_c_g_rt:       .asciz "compress.gzip.roundtrip"
n_c_e_dlen:     .asciz "compress.empty.deflate_len"
n_c_e_rt:       .asciz "compress.empty.inflate_ok"
n_c_e_zlen:     .asciz "compress.empty.zlib_len"
n_c_e_glen:     .asciz "compress.empty.gzip_len"
n_c_fail_d:     .asciz "compress.cap.deflate_reject"
n_c_fail_z:     .asciz "compress.cap.zlib_reject"
n_c_fail_g:     .asciz "compress.cap.gzip_reject"

n_a_save:       .asciz "anvil.save_chunk"
n_a_load:       .asciz "anvil.load_chunk"
n_a_block:      .asciz "anvil.load_block"
n_a_save_all:   .asciz "anvil.save_all"
n_a_load_all:   .asciz "anvil.load_all"
n_a_blk0:       .asciz "anvil.load_all.block0"
n_a_blk1:       .asciz "anvil.load_all.block1"
n_a_outside:    .asciz "anvil.load_all.outside_region"
n_a_raw_save:   .asciz "anvil.raw.save"
n_a_raw_load:   .asciz "anvil.raw.load"
n_a_raw_blk:    .asciz "anvil.raw.block"
n_a_comp_z:     .asciz "anvil.info.compression_zlib"
n_a_comp_g:     .asciz "anvil.info.compression_gzip"
n_a_comp_r:     .asciz "anvil.info.compression_raw"
n_a_rg_comp:    .asciz "anvil.region.info_ok"

n_n_conn:       .asciz "net.handle_connection.frames"
n_n_conn_resp:  .asciz "net.handle_connection.response_len"
n_n_resp_proto: .asciz "net.response.json_protocol"
n_n_resp_online:.asciz "net.response.json_online"
n_n_resp_motd:  .asciz "net.response.json_motd"
n_n_bad:        .asciz "net.read_frame.bad_len"
n_n_eof:        .asciz "net.read_frame.eof_after_bad"
n_n_exact:      .asciz "net.read_exact.ok"
n_n_exact_data: .asciz "net.read_exact.data"
n_n_exact_eof:  .asciz "net.read_exact.eof"
n_n_listen:     .asciz "net.listen.fd"
n_n_port:       .asciz "net.listen.ephemeral_port"
n_n_accept:     .asciz "net.accept_loop.count"
n_n_child:      .asciz "net.accept_loop.child_exit"

n_r_hit:        .asciz "raycast.block.hit"
n_r_x:          .asciz "raycast.block.x"
n_r_y:          .asciz "raycast.block.y"
n_r_z:          .asciz "raycast.block.z"
n_r_face:       .asciz "raycast.block.face"
n_r_prevy:      .asciz "raycast.block.prev_y"
n_r_dist:       .asciz "raycast.block.distance"
n_r_hit2:       .asciz "raycast.block.xaxis.hit"
n_r_face2:      .asciz "raycast.block.xaxis.face"
n_r_prevx2:     .asciz "raycast.block.xaxis.prev_x"
n_r_miss:       .asciz "raycast.block.miss"
n_r_range:      .asciz "raycast.block.out_of_range"
n_r_ent:        .asciz "raycast.entity.hit"
n_r_ent_miss:   .asciz "raycast.entity.miss"

n_i_create:     .asciz "interaction.world_ready"
n_i_reach:      .asciz "interaction.can_reach"
n_i_far:        .asciz "interaction.cannot_reach_far"
n_i_break:      .asciz "interaction.break.state"
n_i_break_gone: .asciz "interaction.break.block_cleared"
n_i_break_again:.asciz "interaction.break.air_rejected"
n_i_place:      .asciz "interaction.place.ok"
n_i_place_blk:  .asciz "interaction.place.block_set"
n_i_place_again:.asciz "interaction.place.occupied_rejected"
n_i_place_far:  .asciz "interaction.place.far_rejected"
n_i_pi_ok:      .asciz "interaction.place_item.ok"
n_i_pi_cnt:     .asciz "interaction.place_item.consumed"
n_i_pi_creative:.asciz "interaction.place_item.creative_no_consume"
n_i_pi_none:    .asciz "interaction.place_item.missing_rejected"
n_i_attack:     .asciz "interaction.attack_reach.near"
n_i_attack_far: .asciz "interaction.attack_reach.far"

.section .text

# contains(rdi=hay, rsi=haylen, rdx=needle, rcx=needlelen) -> eax 1/0
t15_contains:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    mov     r14, rcx
    test    r14, r14
    jz      .Lct_no
    cmp     r12, r14
    jb      .Lct_no
    xor     r8, r8
.Lct_outer:
    mov     rax, r8
    add     rax, r14
    cmp     rax, r12
    ja      .Lct_no
    xor     r9, r9
.Lct_inner:
    cmp     r9, r14
    jae     .Lct_yes
    movzx   eax, byte ptr [rbx + r8]
    movzx   ecx, byte ptr [r13 + r9]
    cmp     al, cl
    jne     .Lct_next
    inc     r8
    inc     r9
    jmp     .Lct_inner
.Lct_next:
    sub     r8, r9
    inc     r8
    jmp     .Lct_outer
.Lct_yes:
    mov     eax, 1
    jmp     .Lct_ret
.Lct_no:
    xor     eax, eax
.Lct_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# t15_check_contains(rdi=hay, rsi=haylen, rdx=needle cstr, rcx=name)
t15_check_contains:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rcx
    push    rdx
    mov     rdi, rdx
    call    rt_strlen
    mov     rcx, rax
    pop     rdx
    mov     rdi, rbx
    mov     rsi, r12
    call    t15_contains
    mov     edi, eax
    mov     esi, 1
    mov     rdx, r13
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

# t15_writer_bytes(rdi=Writer*) -> rax=ptr, rdx=len
t15_writer_bytes:
    jmp     packet_writer_data

.global selftest15_main
.type selftest15_main, @function
selftest15_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 128

# ======================= compress =======================
    # fill t15_in 32 bytes with 0..31
    lea     rdi, [rip + t15_in]
    xor     ecx, ecx
.Lfill32:
    mov     byte ptr [rdi + rcx], cl
    inc     ecx
    cmp     ecx, 32
    jb      .Lfill32
    # deflate_stored(in,32,def,70000)
    lea     rdi, [rip + t15_in]
    mov     esi, 32
    lea     rdx, [rip + t15_defl]
    mov     ecx, 70000
    call    deflate_stored
    mov     r12, rax
    mov     edi, eax
    mov     esi, 37
    lea     rdx, [rip + n_c_defl_len]
    call    rt_check_eq
    lea     rdi, [rip + t15_defl]
    movzx   edi, byte ptr [rdi]
    mov     esi, 1
    lea     rdx, [rip + n_c_defl_final]
    call    rt_check_eq
    lea     rax, [rip + t15_defl]
    movzx   edi, word ptr [rax + 1]
    mov     esi, 32
    lea     rdx, [rip + n_c_defl_lens]
    call    rt_check_eq
    # inflate_raw
    lea     rdi, [rip + t15_defl]
    mov     rsi, r12
    lea     rdx, [rip + t15_out]
    mov     ecx, 70000
    call    inflate_raw
    mov     rdi, rax
    mov     esi, 32
    lea     rdx, [rip + n_c_defl_rt]
    call    rt_check_eq
    test    rdx, rdx
    jz      .Lc_defl_skip_cmp
    lea     rdi, [rip + t15_in]
    lea     rsi, [rip + t15_out]
    mov     edx, 32
    call    rt_memcmp
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + n_c_defl_rt]
    call    rt_check_eq
.Lc_defl_skip_cmp:

    # big 65540 bytes: memset 0x5A; deflate -> 65550 (2 stored blocks)
    lea     rdi, [rip + t15_in]
    mov     esi, 0x5A
    mov     edx, 65540
    call    rt_memset
    lea     rdi, [rip + t15_in]
    mov     esi, 65540
    lea     rdx, [rip + t15_defl]
    mov     ecx, 70000
    call    deflate_stored
    mov     r12, rax
    mov     edi, eax
    mov     esi, 65550
    lea     rdx, [rip + n_c_big_len]
    call    rt_check_eq
    lea     rax, [rip + t15_defl]
    movzx   edi, byte ptr [rax]
    xor     esi, esi
    lea     rdx, [rip + n_c_big_f0]
    call    rt_check_eq
    lea     rax, [rip + t15_defl]
    movzx   edi, byte ptr [rax + 65540]
    mov     esi, 1
    lea     rdx, [rip + n_c_big_f1]
    call    rt_check_eq
    lea     rax, [rip + t15_defl]
    movzx   edi, word ptr [rax + 65541]
    mov     esi, 5
    lea     rdx, [rip + n_c_big_l2]
    call    rt_check_eq
    lea     rdi, [rip + t15_defl]
    mov     rsi, r12
    lea     rdx, [rip + t15_out]
    mov     ecx, 70000
    call    inflate_raw
    test    rdx, rdx
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_c_big_rt]
    call    rt_check_eq
    lea     rdi, [rip + t15_in]
    lea     rsi, [rip + t15_out]
    mov     edx, 65540
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_c_big_cmp]
    call    rt_check_eq

    # zlib roundtrip 32 bytes
    lea     rdi, [rip + t15_in]
    mov     esi, 32
    lea     rdx, [rip + t15_comp]
    mov     ecx, 512
    call    zlib_compress_stored
    mov     r12, rax
    mov     edi, eax
    mov     esi, 43
    lea     rdx, [rip + n_c_z_len]
    call    rt_check_eq
    lea     rax, [rip + t15_comp]
    movzx   edi, word ptr [rax]
    mov     esi, 0x0178
    lea     rdx, [rip + n_c_z_hdr]
    call    rt_check_eq
    lea     rdi, [rip + t15_comp]
    mov     rsi, r12
    lea     rdx, [rip + t15_out]
    mov     ecx, 70000
    call    zlib_decompress
    test    rdx, rdx
    setne   bl
    movzx   edi, bl
    mov     esi, 1
    lea     rdx, [rip + n_c_z_rt]
    call    rt_check_eq
    mov     edi, eax
    mov     esi, 32
    lea     rdx, [rip + n_c_z_rt]
    call    rt_check_eq
    lea     rdi, [rip + t15_in]
    lea     rsi, [rip + t15_out]
    mov     edx, 32
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_c_z_rt]
    call    rt_check_eq

    # gzip roundtrip 32 bytes
    lea     rdi, [rip + t15_in]
    mov     esi, 32
    lea     rdx, [rip + t15_comp2]
    mov     ecx, 512
    call    gzip_compress_stored
    mov     r12, rax
    mov     edi, eax
    mov     esi, 55
    lea     rdx, [rip + n_c_g_len]
    call    rt_check_eq
    lea     rax, [rip + t15_comp2]
    movzx   edi, word ptr [rax]
    mov     esi, 0x8b1f
    lea     rdx, [rip + n_c_g_hdr]
    call    rt_check_eq
    lea     rdi, [rip + t15_comp2]
    mov     rsi, r12
    lea     rdx, [rip + t15_out]
    mov     ecx, 70000
    call    gzip_decompress
    test    rdx, rdx
    setne   bl
    movzx   edi, bl
    mov     esi, 1
    lea     rdx, [rip + n_c_g_rt]
    call    rt_check_eq
    mov     edi, eax
    mov     esi, 32
    lea     rdx, [rip + n_c_g_rt]
    call    rt_check_eq
    lea     rdi, [rip + t15_in]
    lea     rsi, [rip + t15_out]
    mov     edx, 32
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_c_g_rt]
    call    rt_check_eq

    # empty input
    lea     rdi, [rip + t15_in]
    xor     esi, esi
    lea     rdx, [rip + t15_defl]
    mov     ecx, 70000
    call    deflate_stored
    mov     r12, rax
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_c_e_dlen]
    call    rt_check_eq
    lea     rdi, [rip + t15_defl]
    mov     rsi, r12
    lea     rdx, [rip + t15_out]
    mov     ecx, 70000
    call    inflate_raw
    test    rdx, rdx
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_c_e_rt]
    call    rt_check_eq
    lea     rdi, [rip + t15_in]
    xor     esi, esi
    lea     rdx, [rip + t15_comp]
    mov     ecx, 512
    call    zlib_compress_stored
    mov     edi, eax
    mov     esi, 11
    lea     rdx, [rip + n_c_e_zlen]
    call    rt_check_eq
    lea     rdi, [rip + t15_in]
    xor     esi, esi
    lea     rdx, [rip + t15_comp2]
    mov     ecx, 512
    call    gzip_compress_stored
    mov     edi, eax
    mov     esi, 23
    lea     rdx, [rip + n_c_e_glen]
    call    rt_check_eq

    # capacity rejection
    lea     rdi, [rip + t15_in]
    mov     esi, 32
    lea     rdx, [rip + t15_defl]
    mov     ecx, 36
    call    deflate_stored
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_c_fail_d]
    call    rt_check_eq
    lea     rdi, [rip + t15_in]
    mov     esi, 32
    lea     rdx, [rip + t15_comp]
    mov     ecx, 42
    call    zlib_compress_stored
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_c_fail_z]
    call    rt_check_eq
    lea     rdi, [rip + t15_in]
    mov     esi, 32
    lea     rdx, [rip + t15_comp2]
    mov     ecx, 54
    call    gzip_compress_stored
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_c_fail_g]
    call    rt_check_eq

# ======================= anvil_world =======================
    mov     edi, 4242
    call    world_create
    mov     rbx, rax                # w1
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 5
    mov     r8d, 7
    call    world_set_block
    mov     edi, 0
    xor     esi, esi
    call    region_create
    mov     r12, rax                # rg00
    mov     rdi, rbx
    mov     rsi, r12
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 2                  # zlib
    call    anvil_world_save_chunk
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_a_save]
    call    rt_check_eq
    # info compression zlib
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    lea     rcx, [rip + t15_rginfo]
    call    region_chunk_info
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_a_rg_comp]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15_rginfo]
    mov     esi, 2
    lea     rdx, [rip + n_a_comp_z]
    call    rt_check_eq
    # load into fresh world
    mov     edi, 4243
    call    world_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, r12
    xor     edx, edx
    xor     ecx, ecx
    call    anvil_world_load_chunk
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_a_load]
    call    rt_check_eq
    mov     rdi, r13
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 5
    call    world_get_block
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + n_a_block]
    call    rt_check_eq

    # gzip chunk (1,0) in same region
    mov     rdi, rbx
    mov     esi, 1
    xor     edx, edx
    call    world_get_or_create_chunk
    mov     rdi, rbx
    mov     esi, 21
    mov     edx, 64
    mov     ecx, 5
    mov     r8d, 12
    call    world_set_block
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, 1
    xor     ecx, ecx
    mov     r8d, 1
    call    anvil_world_save_chunk
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_a_save]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    xor     edx, edx
    lea     rcx, [rip + t15_rginfo]
    call    region_chunk_info
    mov     edi, dword ptr [rip + t15_rginfo]
    mov     esi, 1
    lea     rdx, [rip + n_a_comp_g]
    call    rt_check_eq

    # raw chunk (2,0)
    mov     rdi, rbx
    mov     esi, 2
    xor     edx, edx
    call    world_get_or_create_chunk
    mov     rdi, rbx
    mov     esi, 37
    mov     edx, 64
    mov     ecx, 5
    mov     r8d, 15
    call    world_set_block
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, 2
    xor     ecx, ecx
    mov     r8d, 3
    call    anvil_world_save_chunk
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_a_raw_save]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 2
    xor     edx, edx
    lea     rcx, [rip + t15_rginfo]
    call    region_chunk_info
    mov     edi, dword ptr [rip + t15_rginfo]
    mov     esi, 3
    lea     rdx, [rip + n_a_comp_r]
    call    rt_check_eq

    # chunk (32,0) is region 1,0 -> new region
    mov     rdi, rbx
    mov     esi, 32
    xor     edx, edx
    call    world_get_or_create_chunk
    mov     rdi, rbx
    mov     esi, 517
    mov     edx, 64
    mov     ecx, 5
    mov     r8d, 19
    call    world_set_block
    mov     edi, 1
    xor     esi, esi
    call    region_create
    mov     r14, rax                # rg10
    mov     rdi, rbx
    mov     rsi, r14
    mov     edx, 32
    xor     ecx, ecx
    mov     r8d, 3
    call    anvil_world_save_chunk
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_a_raw_save]
    call    rt_check_eq
    mov     edi, 4244
    call    world_create
    mov     r15, rax
    mov     rdi, r15
    mov     rsi, r14
    mov     edx, 32
    xor     ecx, ecx
    call    anvil_world_load_chunk
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_a_raw_load]
    call    rt_check_eq
    mov     rdi, r15
    mov     esi, 517
    mov     edx, 64
    mov     ecx, 5
    call    world_get_block
    mov     edi, eax
    mov     esi, 19
    lea     rdx, [rip + n_a_raw_blk]
    call    rt_check_eq

    # save_all / load_all on rg00: chunks (0,0),(1,0),(2,0) in region 0 -> 3
    mov     edi, 4300
    call    world_create
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 5
    mov     r8d, 11
    call    world_set_block
    mov     rdi, rbx
    mov     esi, 1
    xor     edx, edx
    call    world_get_or_create_chunk
    mov     rdi, rbx
    mov     esi, 21
    mov     edx, 64
    mov     ecx, 5
    mov     r8d, 22
    call    world_set_block
    mov     rdi, rbx
    mov     esi, 32
    xor     edx, edx
    call    world_get_or_create_chunk
    xor     edi, edi
    xor     esi, esi
    call    region_create
    mov     r12, rax                # rgAll (0,0)
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, 2
    call    anvil_world_save_all
    mov     edi, eax
    mov     esi, 2                  # only (0,0),(1,0) fit region 0
    lea     rdx, [rip + n_a_save_all]
    call    rt_check_eq
    mov     edi, 4301
    call    world_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, r12
    call    anvil_world_load_all
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_a_load_all]
    call    rt_check_eq
    mov     rdi, r13
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 5
    call    world_get_block
    mov     edi, eax
    mov     esi, 11
    lea     rdx, [rip + n_a_blk0]
    call    rt_check_eq
    mov     rdi, r13
    mov     esi, 21
    mov     edx, 64
    mov     ecx, 5
    call    world_get_block
    mov     edi, eax
    mov     esi, 22
    lea     rdx, [rip + n_a_blk1]
    call    rt_check_eq
    mov     rdi, r13
    mov     esi, 517
    mov     edx, 64
    mov     ecx, 5
    call    world_get_block
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_a_outside]
    call    rt_check_eq

# ======================= net =======================
    mov     edi, 12345
    call    server_create
    mov     rbx, rax
    mov     rdi, rbx
    lea     rsi, [rip + t15_motd]
    call    server_set_motd
    # build handshake + status request frames
    mov     edi, 777
    lea     rsi, [rip + t15_host]
    mov     edx, 9
    mov     ecx, 25565
    mov     r8d, 1
    call    mc_handshake_build
    mov     r12, rax                # hs writer
    call    mc_status_request_build
    mov     r13, rax                # status writer
    mov     rdi, r12
    call    packet_writer_data
    mov     qword ptr [rsp + 0], rax
    mov     qword ptr [rsp + 8], rdx
    mov     rdi, r13
    call    packet_writer_data
    mov     qword ptr [rsp + 16], rax
    mov     qword ptr [rsp + 24], rdx
    # socketpair(AF_UNIX=1, SOCK_STREAM=1)
    mov     eax, 53
    mov     edi, 1
    mov     esi, 1
    xor     edx, edx
    lea     r10, [rip + t15_sv]
    syscall
    # write both frames to sv[0]
    mov     edi, dword ptr [rip + t15_sv + 0]
    mov     rsi, qword ptr [rsp + 0]
    mov     rdx, qword ptr [rsp + 8]
    call    net_write_all
    mov     edi, dword ptr [rip + t15_sv + 0]
    mov     rsi, qword ptr [rsp + 16]
    mov     rdx, qword ptr [rsp + 24]
    call    net_write_all
    # shutdown sv[0] write
    mov     eax, 48
    mov     edi, dword ptr [rip + t15_sv + 0]
    mov     esi, 1
    syscall
    # handle connection on sv[1]
    mov     rdi, rbx
    mov     esi, dword ptr [rip + t15_sv + 4]
    call    net_handle_connection
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_n_conn]
    call    rt_check_eq
    # close handler end so the read below cannot block even on failure
    mov     eax, 3
    mov     edi, dword ptr [rip + t15_sv + 4]
    syscall
    # read response from sv[0]
    mov     eax, 0
    mov     edi, dword ptr [rip + t15_sv + 0]
    lea     rsi, [rip + t15_out]
    mov     edx, 2048
    syscall
    mov     r14, rax
    test    eax, eax
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_n_conn_resp]
    call    rt_check_eq
    test    r14, r14
    jle     .Ln_no_resp
    lea     rdi, [rip + t15_out]
    mov     rsi, r14
    lea     rdx, [rip + t15_jproto]
    lea     rcx, [rip + n_n_resp_proto]
    call    t15_check_contains
    lea     rdi, [rip + t15_out]
    mov     rsi, r14
    lea     rdx, [rip + t15_jonline]
    lea     rcx, [rip + n_n_resp_online]
    call    t15_check_contains
    lea     rdi, [rip + t15_out]
    mov     rsi, r14
    lea     rdx, [rip + t15_jmotd]
    lea     rcx, [rip + n_n_resp_motd]
    call    t15_check_contains
    jmp     .Ln_resp_done
.Ln_no_resp:
    xor     edi, edi
    mov     esi, 1
    lea     rdx, [rip + n_n_resp_proto]
    call    rt_check_eq
.Ln_resp_done:
    mov     eax, 3
    mov     edi, dword ptr [rip + t15_sv + 0]
    syscall

    # malformed prefix / eof
    mov     eax, 53
    mov     edi, 1
    mov     esi, 1
    xor     edx, edx
    lea     r10, [rip + t15_sv2]
    syscall
    mov     eax, 1
    mov     edi, dword ptr [rip + t15_sv2 + 0]
    lea     rsi, [rip + t15_badprefix]
    mov     edx, 5
    syscall
    mov     eax, 48
    mov     edi, dword ptr [rip + t15_sv2 + 0]
    mov     esi, 1
    syscall
    mov     edi, dword ptr [rip + t15_sv2 + 4]
    lea     rsi, [rip + t15_out]
    mov     edx, 65536
    call    net_read_frame
    mov     rdi, rax
    mov     rsi, -1
    lea     rdx, [rip + n_n_bad]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15_sv2 + 4]
    lea     rsi, [rip + t15_out]
    mov     edx, 65536
    call    net_read_frame
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_eof]
    call    rt_check_eq
    mov     eax, 3
    mov     edi, dword ptr [rip + t15_sv2 + 0]
    syscall
    mov     eax, 3
    mov     edi, dword ptr [rip + t15_sv2 + 4]
    syscall

    # read_exact / write_all
    mov     eax, 53
    mov     edi, 1
    mov     esi, 1
    xor     edx, edx
    lea     r10, [rip + t15_sv2]
    syscall
    mov     edi, dword ptr [rip + t15_sv2 + 4]
    lea     rsi, [rip + t15_abc]
    mov     edx, 3
    call    net_write_all
    mov     eax, 48
    mov     edi, dword ptr [rip + t15_sv2 + 4]
    mov     esi, 1
    syscall
    mov     edi, dword ptr [rip + t15_sv2 + 0]
    lea     rsi, [rip + t15_out]
    mov     edx, 3
    call    net_read_exact
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_n_exact]
    call    rt_check_eq
    lea     rdi, [rip + t15_out]
    lea     rsi, [rip + t15_abc]
    mov     edx, 3
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_exact_data]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15_sv2 + 0]
    lea     rsi, [rip + t15_out]
    mov     edx, 1
    call    net_read_exact
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_exact_eof]
    call    rt_check_eq
    mov     eax, 3
    mov     edi, dword ptr [rip + t15_sv2 + 0]
    syscall
    mov     eax, 3
    mov     edi, dword ptr [rip + t15_sv2 + 4]
    syscall

    # net_listen(0) ephemeral port + getsockname
    mov     edi, 0
    mov     esi, 8
    call    net_listen
    mov     r12, rax
    test    rax, rax
    setns   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_n_listen]
    call    rt_check_eq
    test    r12, r12
    js      .Ln_listen_bad
    mov     dword ptr [rip + t15_wait], 16
    mov     eax, 51                # getsockname
    mov     rdi, r12
    lea     rsi, [rip + t15_addr]
    lea     rdx, [rip + t15_wait]
    syscall
    movzx   edi, word ptr [rip + t15_addr + 2]
    test    edi, edi
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_n_port]
    call    rt_check_eq

    # fork; child connects, sends handshake+status, shuts write, reads, exits
    mov     eax, 57                # fork
    syscall
    test    eax, eax
    jz      .Ln_child
    # parent: accept_loop(server, lfd, 1)
    mov     r13d, eax              # child pid
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, 1
    call    net_accept_loop
    mov     r14d, eax
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_n_accept]
    call    rt_check_eq
    # wait4(child, &status, 0, 0)
    mov     eax, 61
    mov     edi, r13d
    lea     rsi, [rip + t15_wait]
    xor     edx, edx
    xor     r10d, r10d
    syscall
    mov     edi, dword ptr [rip + t15_wait]
    xor     esi, esi
    lea     rdx, [rip + n_n_child]
    call    rt_check_eq
    jmp     .Ln_fork_done
.Ln_child:
    mov     eax, 37                # alarm(2)
    mov     edi, 2
    syscall
    mov     eax, 41                # socket
    mov     edi, 2
    mov     esi, 1
    xor     edx, edx
    syscall
    mov     ebp, eax               # cfd
    # build sockaddr_in at t15_addr+16
    lea     rdi, [rip + t15_addr]
    add     rdi, 16
    xor     esi, esi
    mov     edx, 16
    call    rt_memset
    mov     word ptr [rip + t15_addr + 16], 2
    mov     ax, word ptr [rip + t15_addr + 2]
    mov     word ptr [rip + t15_addr + 18], ax
    mov     dword ptr [rip + t15_addr + 20], 0x0100007f
    mov     eax, 42                # connect
    mov     edi, ebp
    lea     rsi, [rip + t15_addr + 16]
    mov     edx, 16
    syscall
    test    rax, rax
    js      .Ln_child_exit
    mov     edi, ebp
    mov     rsi, qword ptr [rsp + 0]
    mov     rdx, qword ptr [rsp + 8]
    call    net_write_all
    mov     edi, ebp
    mov     rsi, qword ptr [rsp + 16]
    mov     rdx, qword ptr [rsp + 24]
    call    net_write_all
    mov     eax, 48
    mov     edi, ebp
    mov     esi, 1
    syscall
    mov     eax, 0
    mov     edi, ebp
    lea     rsi, [rip + t15_out]
    mov     edx, 1024
    syscall
.Ln_child_exit:
    mov     eax, 60
    xor     edi, edi
    syscall
.Ln_fork_done:
    mov     eax, 3
    mov     rdi, r12
    syscall
    jmp     .Ln_listen_done
.Ln_listen_bad:
    xor     edi, edi
    mov     esi, 1
    lea     rdx, [rip + n_n_port]
    call    rt_check_eq
.Ln_listen_done:

# ======================= raycast =======================
    mov     edi, 555
    call    world_create
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 5
    mov     r8d, 42
    call    world_set_block
    # straight down onto block top
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rip + t15_f_ox]
    movsd   xmm1, qword ptr [rip + t15_f_oy]
    movsd   xmm2, qword ptr [rip + t15_f_oz]
    movsd   xmm3, qword ptr [rip + t15_f_dx]
    movsd   xmm4, qword ptr [rip + t15_f_dy]
    movsd   xmm5, qword ptr [rip + t15_f_dz]
    mov     esi, 10
    lea     rdx, [rip + t15_rout]
    call    raycast_block
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_hit]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15_rout + 0]
    mov     esi, 5
    lea     rdx, [rip + n_r_x]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15_rout + 4]
    mov     esi, 64
    lea     rdx, [rip + n_r_y]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15_rout + 8]
    mov     esi, 5
    lea     rdx, [rip + n_r_z]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15_rout + 12]
    mov     esi, 1
    lea     rdx, [rip + n_r_face]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15_rout + 20]
    mov     esi, 65
    lea     rdx, [rip + n_r_prevy]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15_rout + 28]
    mov     esi, 0x40200000
    lea     rdx, [rip + n_r_dist]
    call    rt_check_eq

    # +X ray into west face
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rip + t15_f2_ox]
    movsd   xmm1, qword ptr [rip + t15_f2_oy]
    movsd   xmm2, qword ptr [rip + t15_f2_oz]
    movsd   xmm3, qword ptr [rip + t15_f2_dx]
    movsd   xmm4, qword ptr [rip + t15_f_dx]
    movsd   xmm5, qword ptr [rip + t15_f_dx]
    mov     esi, 10
    lea     rdx, [rip + t15_rout]
    call    raycast_block
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_hit2]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15_rout + 12]
    mov     esi, 4
    lea     rdx, [rip + n_r_face2]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t15_rout + 16]
    mov     esi, 4
    lea     rdx, [rip + n_r_prevx2]
    call    rt_check_eq

    # miss upward from empty cell
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rip + t15_f3_ox]
    movsd   xmm1, qword ptr [rip + t15_f3_oy]
    movsd   xmm2, qword ptr [rip + t15_f3_oz]
    movsd   xmm3, qword ptr [rip + t15_f_dx]
    movsd   xmm4, qword ptr [rip + t15_f_dyup]
    movsd   xmm5, qword ptr [rip + t15_f_dx]
    mov     esi, 5
    lea     rdx, [rip + t15_rout]
    call    raycast_block
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_miss]
    call    rt_check_eq

    # out of range (block top at t=2.5, maxDist=2)
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rip + t15_f_ox]
    movsd   xmm1, qword ptr [rip + t15_f_oy]
    movsd   xmm2, qword ptr [rip + t15_f_oz]
    movsd   xmm3, qword ptr [rip + t15_f_dx]
    movsd   xmm4, qword ptr [rip + t15_f_dy]
    movsd   xmm5, qword ptr [rip + t15_f_dz]
    mov     esi, 2
    lea     rdx, [rip + t15_rout]
    call    raycast_block
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_range]
    call    rt_check_eq

    # entity aabb raycast
    mov     edi, 77
    mov     esi, 1
    xor     edx, edx
    xor     ecx, ecx
    movsd   xmm0, qword ptr [rip + t15_f_ox]
    movsd   xmm1, qword ptr [rip + t15_d_64]
    movsd   xmm2, qword ptr [rip + t15_f_oz]
    call    entity_create
    mov     r12, rax
    mov     rdi, r12
    movsd   xmm0, qword ptr [rip + t15_fe_ox]
    movsd   xmm1, qword ptr [rip + t15_fe_oy]
    movsd   xmm2, qword ptr [rip + t15_fe_oz]
    movsd   xmm3, qword ptr [rip + t15_f_dx]
    movsd   xmm4, qword ptr [rip + t15_f_dx]
    movsd   xmm5, qword ptr [rip + t15_fe_dz]
    mov     esi, 10
    call    raycast_entity_aabb
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_r_ent]
    call    rt_check_eq
    mov     rdi, r12
    movsd   xmm0, qword ptr [rip + t15_fe_badx]
    movsd   xmm1, qword ptr [rip + t15_fe_oy]
    movsd   xmm2, qword ptr [rip + t15_fe_oz]
    movsd   xmm3, qword ptr [rip + t15_f_dx]
    movsd   xmm4, qword ptr [rip + t15_f_dx]
    movsd   xmm5, qword ptr [rip + t15_fe_dz]
    mov     esi, 10
    call    raycast_entity_aabb
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_r_ent_miss]
    call    rt_check_eq

# ======================= interaction =======================
    mov     edi, 666
    call    world_create
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 5
    mov     r8d, 42
    call    world_set_block
    mov     edi, 1
    mov     esi, 1
    mov     rdx, 0x1111
    mov     rcx, 0x2222
    movsd   xmm0, qword ptr [rip + t15_f_ox]
    movsd   xmm1, qword ptr [rip + t15_d_64]
    movsd   xmm2, qword ptr [rip + t15_f_oz]
    call    player_create
    mov     r12, rax
    test    rax, rax
    setne   cl
    movzx   ecx, cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n_i_create]
    call    rt_check_eq
    # reach
    mov     rdi, r12
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 5
    call    interaction_can_reach
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_i_reach]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 20
    mov     edx, 64
    mov     ecx, 5
    call    interaction_can_reach
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_i_far]
    call    rt_check_eq
    # break
    mov     rdi, r12
    mov     rsi, rbx
    mov     edx, 5
    mov     ecx, 64
    mov     r8d, 5
    call    interaction_break
    mov     edi, eax
    mov     esi, 42
    lea     rdx, [rip + n_i_break]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 5
    call    world_get_block
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_i_break_gone]
    call    rt_check_eq
    mov     rdi, r12
    mov     rsi, rbx
    mov     edx, 5
    mov     ecx, 64
    mov     r8d, 5
    call    interaction_break
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_i_break_again]
    call    rt_check_eq
    # place
    mov     rdi, r12
    mov     rsi, rbx
    mov     edx, 5
    mov     ecx, 64
    mov     r8d, 5
    mov     r9d, 77
    call    interaction_place
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_i_place]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 5
    call    world_get_block
    mov     edi, eax
    mov     esi, 77
    lea     rdx, [rip + n_i_place_blk]
    call    rt_check_eq
    # place again onto occupied block -> reject
    mov     rdi, r12
    mov     rsi, rbx
    mov     edx, 5
    mov     ecx, 64
    mov     r8d, 5
    mov     r9d, 78
    call    interaction_place
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_i_place_again]
    call    rt_check_eq
    # place far -> reject
    mov     rdi, r12
    mov     rsi, rbx
    mov     edx, 100
    mov     ecx, 64
    mov     r8d, 100
    mov     r9d, 78
    call    interaction_place
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_i_place_far]
    call    rt_check_eq

    # place_item: slot 0 has item 200 count 2; hand clears (6,64,5)
    mov     rdi, r12
    call    player_get_inventory
    mov     r13, rax
    mov     rdi, r13
    xor     esi, esi
    call    inventory_slot_ptr
    mov     rdi, rax
    mov     esi, 200
    mov     edx, 1
    xor     ecx, ecx
    call    item_stack_init
    mov     rdi, r12
    mov     rsi, rbx
    mov     edx, 6
    mov     ecx, 64
    mov     r8d, 5
    mov     r9d, 88
    mov     eax, 200
    push    rax
    call    interaction_place_item
    add     rsp, 8
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_i_pi_ok]
    call    rt_check_eq
    mov     rdi, r13
    mov     esi, 200
    call    inventory_count_item
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_i_pi_cnt]
    call    rt_check_eq
    # missing item -> reject
    mov     rdi, r12
    mov     rsi, rbx
    mov     edx, 7
    mov     ecx, 64
    mov     r8d, 5
    mov     r9d, 89
    mov     eax, 200
    push    rax
    call    interaction_place_item
    add     rsp, 8
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_i_pi_none]
    call    rt_check_eq
    # creative does not consume: add 1 back, set creative, place at (7,64,5)
    mov     rdi, r13
    xor     esi, esi
    call    inventory_slot_ptr
    mov     rdi, rax
    mov     esi, 200
    mov     edx, 1
    xor     ecx, ecx
    call    item_stack_init
    mov     rdi, r12
    mov     esi, 1
    call    player_set_game_mode
    mov     rdi, r12
    mov     rsi, rbx
    mov     edx, 7
    mov     ecx, 64
    mov     r8d, 5
    mov     r9d, 89
    mov     eax, 200
    push    rax
    call    interaction_place_item
    add     rsp, 8
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_i_pi_creative]
    call    rt_check_eq
    mov     rdi, r13
    mov     esi, 200
    call    inventory_count_item
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_i_pi_creative]
    call    rt_check_eq

    # attack reach: entity at (5.5,64,6.5) near; far entity (20,64,5)
    mov     edi, 88
    mov     esi, 1
    xor     edx, edx
    xor     ecx, ecx
    movsd   xmm0, qword ptr [rip + t15_f_ox]
    movsd   xmm1, qword ptr [rip + t15_d_64]
    movsd   xmm2, qword ptr [rip + t15_f_oz]
    mov     rax, qword ptr [rip + t15_d_7]
    movsd   xmm2, qword ptr [rip + t15_d_7]
    call    entity_create
    mov     r14, rax
    mov     rdi, r12
    mov     rsi, r14
    call    interaction_attack_reach
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_i_attack]
    call    rt_check_eq
    mov     edi, 89
    mov     esi, 1
    xor     edx, edx
    xor     ecx, ecx
    movsd   xmm0, qword ptr [rip + t15_d_67]
    movsd   xmm1, qword ptr [rip + t15_d_64]
    movsd   xmm2, qword ptr [rip + t15_f_oz]
    call    entity_create
    mov     r14, rax
    mov     rdi, r12
    mov     rsi, r14
    call    interaction_attack_reach
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_i_attack_far]
    call    rt_check_eq

    add     rsp, 128
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
