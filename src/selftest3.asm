.intel_syntax noprefix

.section .bss
.align 16
st3_raw:
    .skip 4096
.align 16
st3_out:
    .skip 16384
.align 16
st3_nbt:
    .skip 32768

.section .rodata
.include "src/testdata3.inc"
.global c3_full_zlib

s3_air:      .ascii "minecraft:air"
s3_stone:    .ascii "minecraft:stone"
s3_tb19:     .ascii "minecraft:test_block_19"
s3_block199: .ascii "minecraft:block_199"

s3_bit_ok:   .asciz "bitstorage ........... OK (fill/get/set/unpack, 1/4/5/8/32 bits, invalid rejects)\n"
s3_chunk_ok: .asciz "chunk sections ....... OK (single/4/5/8-bit palettes, CRC32 4096 entries, bad rejects)\n"

nm3_vpl4:   .asciz "sbs.vpl.4"
nm3_vpl5:   .asciz "sbs.vpl.5"
nm3_vpl8:   .asciz "sbs.vpl.8"
nm3_vpl1:   .asciz "sbs.vpl.1"
nm3_vpl32:  .asciz "sbs.vpl.32"
nm3_vpl0:   .asciz "sbs.vpl.0_invalid"
nm3_vpl33:  .asciz "sbs.vpl.33_invalid"
nm3_req4:   .asciz "sbs.req.4bit.4096"
nm3_req5:   .asciz "sbs.req.5bit.4096"
nm3_req8:   .asciz "sbs.req.8bit.4096"
nm3_req1:   .asciz "sbs.req.1bit.64"
nm3_req0:   .asciz "sbs.req.size0"
nm3_fill:   .asciz "sbs.fill.4bit.ok"
nm3_get0:   .asciz "sbs.fill.get0"
nm3_get15:  .asciz "sbs.fill.get15"
nm3_get16:  .asciz "sbs.fill.get16"
nm3_get4095:.asciz "sbs.fill.get4095"
nm3_setok:  .asciz "sbs.set.ok"
nm3_setold: .asciz "sbs.set.old"
nm3_setnew: .asciz "sbs.set.new"
nm3_setn4:  .asciz "sbs.set.neighbor4"
nm3_setn6:  .asciz "sbs.set.neighbor6"
nm3_setbad: .asciz "sbs.set.value_oob_ok"
nm3_getoob: .asciz "sbs.get.index_oob_ok"
nm3_fill5:  .asciz "sbs.fill5.ok"
nm3_set11:  .asciz "sbs.set5.11_ok"
nm3_set11old:.asciz "sbs.set5.11.old"
nm3_set12:  .asciz "sbs.set5.12_ok"
nm3_set12old:.asciz "sbs.set5.12.old"
nm3_unp5ok: .asciz "sbs.unpack5.ok"
nm3_unp11:  .asciz "sbs.unpack5.11"
nm3_unp12:  .asciz "sbs.unpack5.12"
nm3_unp10:  .asciz "sbs.unpack5.10"
nm3_unp13:  .asciz "sbs.unpack5.13"
nm3_unp4095:.asciz "sbs.unpack5.4095"
nm3_unpbad: .asciz "sbs.unpack.bad_len_ok"
nm3_fill1:  .asciz "sbs.fill1.ok"
nm3_set63ok:.asciz "sbs.set1.63_ok"
nm3_set63old:.asciz "sbs.set1.63.old"
nm3_get62:  .asciz "sbs.get1.62"
nm3_get63:  .asciz "sbs.get1.63"
nm3_unp1ok: .asciz "sbs.unpack1.ok"
nm3_unp1a:  .asciz "sbs.unpack1.62"
nm3_unp1b:  .asciz "sbs.unpack1.63"
nm3_fillbadbits: .asciz "sbs.fill.bad_bits_ok"
nm3_fillbadval:  .asciz "sbs.fill.bad_value_ok"

# chunk checks
nm3_zok:    .asciz "chunk.zlib.ok"
nm3_zlen:   .asciz "chunk.zlib.len"
nm3_root:   .asciz "chunk.root"
nm3_scount: .asciz "chunk.section_count"
nm3_snode:  .asciz "chunk.sections_node"
nm3_bidx:   .asciz "chunk.block_index"
nm3_sat0:   .asciz "chunk.section_at.0"
nm3_sat1:   .asciz "chunk.section_at.1"
nm3_sat2:   .asciz "chunk.section_at.2"
nm3_sat3:   .asciz "chunk.section_at.3"
nm3_sat4:   .asciz "chunk.section_at.4_null"
nm3_sy0:    .asciz "chunk.section_at0.Y"
nm3_sy1:    .asciz "chunk.section_at1.Y"
nm3_sy2:    .asciz "chunk.section_at2.Y"
nm3_sy3:    .asciz "chunk.section_at3.Y"
nm3_syok:   .asciz "chunk.section_y.ok"
nm3_findm4: .asciz "chunk.find.-4"
nm3_find0:  .asciz "chunk.find.0"
nm3_find1:  .asciz "chunk.find.1"
nm3_find2:  .asciz "chunk.find.2"
nm3_find3:  .asciz "chunk.find.3_null"
nm3_findm1: .asciz "chunk.find.-1_null"

nm3_d_m4_ok:   .asciz "chunk.decode.-4.ok"
nm3_d_m4_count:.asciz "chunk.decode.-4.palette_count"
nm3_d_m4_bits: .asciz "chunk.decode.-4.bits"
nm3_d_m4_crc:  .asciz "chunk.decode.-4.crc32"
nm3_d_m4_nameok:.asciz "chunk.decode.-4.name_ok"
nm3_d_m4_namelen:.asciz "chunk.decode.-4.name_len"
nm3_d_m4_namedata:.asciz "chunk.decode.-4.name_bytes"

nm3_d0_ok:   .asciz "chunk.decode.0.ok"
nm3_d0_count:.asciz "chunk.decode.0.palette_count"
nm3_d0_bits: .asciz "chunk.decode.0.bits"
nm3_d0_crc:  .asciz "chunk.decode.0.crc32"
nm3_d0_0:    .asciz "chunk.decode.0.v0"
nm3_d0_1:    .asciz "chunk.decode.0.v1"
nm3_d0_15:   .asciz "chunk.decode.0.v15"
nm3_d0_16:   .asciz "chunk.decode.0.v16"
nm3_d0_last: .asciz "chunk.decode.0.v4095"
nm3_d0_nameok:.asciz "chunk.decode.0.name_ok"
nm3_d0_namelen:.asciz "chunk.decode.0.name_len"
nm3_d0_namedata:.asciz "chunk.decode.0.name_bytes"

nm3_d1_ok:   .asciz "chunk.decode.1.ok"
nm3_d1_count:.asciz "chunk.decode.1.palette_count"
nm3_d1_bits: .asciz "chunk.decode.1.bits"
nm3_d1_crc:  .asciz "chunk.decode.1.crc32"
nm3_d1_0:    .asciz "chunk.decode.1.v0"
nm3_d1_11:   .asciz "chunk.decode.1.v11"
nm3_d1_12:   .asciz "chunk.decode.1.v12"
nm3_d1_last: .asciz "chunk.decode.1.v4095"
nm3_d1_nameok:.asciz "chunk.decode.1.name_ok"
nm3_d1_namelen:.asciz "chunk.decode.1.name_len"
nm3_d1_namedata:.asciz "chunk.decode.1.name_bytes"

nm3_d2_ok:   .asciz "chunk.decode.2.ok"
nm3_d2_count:.asciz "chunk.decode.2.palette_count"
nm3_d2_bits: .asciz "chunk.decode.2.bits"
nm3_d2_crc:  .asciz "chunk.decode.2.crc32"
nm3_d2_0:    .asciz "chunk.decode.2.v0"
nm3_d2_511:  .asciz "chunk.decode.2.v511"
nm3_d2_512:  .asciz "chunk.decode.2.v512"
nm3_d2_last: .asciz "chunk.decode.2.v4095"
nm3_d2_nameok:.asciz "chunk.decode.2.name_ok"
nm3_d2_namelen:.asciz "chunk.decode.2.name_len"
nm3_d2_namedata:.asciz "chunk.decode.2.name_bytes"

nm3_wrap_ok: .asciz "chunk.by_y.0.ok"
nm3_wrap_crc:.asciz "chunk.by_y.0.crc32"
nm3_wrap_no: .asciz "chunk.by_y.3.ok"

nm3_bad_len_ok:  .asciz "bad.len.decode_ok"
nm3_bad_idx_ok:  .asciz "bad.index.decode_ok"
nm3_bad_pal_ok:  .asciz "bad.palette.decode_ok"
nm3_bad_miss_ok: .asciz "bad.missing_data.decode_ok"
nm3_bad_list_node:.asciz "bad.sections_node"
nm3_bad_list_cnt: .asciz "bad.section_count"
nm3_bad_list_dec: .asciz "bad.list.decode_ok"
nm3_null_node:   .asciz "null.sections_node"
nm3_null_at:     .asciz "null.section_at"
nm3_sat_oob:     .asciz "chunk.section_at.oob_null"
nm3_bad_roots:   .asciz "chunk.bad_roots_parse_ok"

.section .text

# helper: check unpacked st3_out[index] (rdi=index, rsi=want, rdx=name)
st3_check_u32:
    lea     rax, [rip + st3_out]
    mov     edi, dword ptr [rax + rdi * 4]
    jmp     rt_check_eq

# helper: get with raw=st3_raw and verify value+ok
# (rdi=bits, rsi=size, rdx=index, rcx=want, r8=name)
st3_get_check:
    push    rbx
    push    r12
    push    r13
    mov     r12, rcx
    mov     r13, r8
    mov     r9d, edi
    mov     r10d, esi
    mov     r11d, edx
    lea     rdi, [rip + st3_raw]
    mov     esi, r9d
    mov     edx, r10d
    mov     ecx, r11d
    call    simple_bit_storage_get
    mov     rbx, rax
    mov     rdi, rdx
    mov     esi, 1
    mov     rdx, r13
    call    rt_check_eq
    mov     rdi, rbx
    mov     rsi, r12
    mov     rdx, r13
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

# helper: parse compressed vector -> root
st3_parse_vector:
    push    rbx
    lea     rdx, [rip + st3_nbt]
    mov     ecx, 32768
    call    zlib_decompress
    test    rdx, rdx
    jz      .Lspv_fail
    lea     rdi, [rip + st3_nbt]
    mov     esi, eax
    call    nbt_parse_root
    pop     rbx
    ret
.Lspv_fail:
    xor     eax, eax
    pop     rbx
    ret

# helper: decode section by y, check ok, optional want count/bits, returns palette in rdx
# (rdi=root, esi=y, rdx=out) -> rax=ok, rdx=palette, rcx=count, r8=bits
# just use chunk_decode_section_by_y directly in main

.global selftest3_main
.type selftest3_main, @function
selftest3_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15

# ================= SimpleBitStorage =================
    mov     edi, 4
    call    simple_bit_storage_values_per_long
    mov     edi, eax
    mov     esi, 16
    lea     rdx, [rip + nm3_vpl4]
    call    rt_check_eq
    mov     edi, 5
    call    simple_bit_storage_values_per_long
    mov     edi, eax
    mov     esi, 12
    lea     rdx, [rip + nm3_vpl5]
    call    rt_check_eq
    mov     edi, 8
    call    simple_bit_storage_values_per_long
    mov     edi, eax
    mov     esi, 8
    lea     rdx, [rip + nm3_vpl8]
    call    rt_check_eq
    mov     edi, 1
    call    simple_bit_storage_values_per_long
    mov     edi, eax
    mov     esi, 64
    lea     rdx, [rip + nm3_vpl1]
    call    rt_check_eq
    mov     edi, 32
    call    simple_bit_storage_values_per_long
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + nm3_vpl32]
    call    rt_check_eq
    xor     edi, edi
    call    simple_bit_storage_values_per_long
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm3_vpl0]
    call    rt_check_eq
    mov     edi, 33
    call    simple_bit_storage_values_per_long
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm3_vpl33]
    call    rt_check_eq

    mov     edi, 4
    mov     esi, 4096
    call    simple_bit_storage_required_longs
    mov     rdi, rax
    mov     esi, 256
    lea     rdx, [rip + nm3_req4]
    call    rt_check_eq
    mov     edi, 5
    mov     esi, 4096
    call    simple_bit_storage_required_longs
    mov     rdi, rax
    mov     esi, 342
    lea     rdx, [rip + nm3_req5]
    call    rt_check_eq
    mov     edi, 8
    mov     esi, 4096
    call    simple_bit_storage_required_longs
    mov     rdi, rax
    mov     esi, 512
    lea     rdx, [rip + nm3_req8]
    call    rt_check_eq
    mov     edi, 1
    mov     esi, 64
    call    simple_bit_storage_required_longs
    mov     rdi, rax
    mov     esi, 1
    lea     rdx, [rip + nm3_req1]
    call    rt_check_eq
    mov     edi, 5
    xor     esi, esi
    call    simple_bit_storage_required_longs
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm3_req0]
    call    rt_check_eq

    # fill 4-bit value 9
    lea     rdi, [rip + st3_raw]
    mov     esi, 4
    mov     edx, 4096
    mov     ecx, 9
    call    simple_bit_storage_fill
    mov     rdi, rax
    mov     esi, 1
    lea     rdx, [rip + nm3_fill]
    call    rt_check_eq

    mov     edi, 4
    mov     esi, 4096
    xor     edx, edx
    mov     ecx, 9
    lea     r8, [rip + nm3_get0]
    call    st3_get_check
    mov     edi, 4
    mov     esi, 4096
    mov     edx, 15
    mov     ecx, 9
    lea     r8, [rip + nm3_get15]
    call    st3_get_check
    mov     edi, 4
    mov     esi, 4096
    mov     edx, 16
    mov     ecx, 9
    lea     r8, [rip + nm3_get16]
    call    st3_get_check
    mov     edi, 4
    mov     esi, 4096
    mov     edx, 4095
    mov     ecx, 9
    lea     r8, [rip + nm3_get4095]
    call    st3_get_check

    # set index 5 to 2, old 9
    lea     rdi, [rip + st3_raw]
    mov     esi, 4
    mov     edx, 4096
    mov     ecx, 5
    mov     r8d, 2
    call    simple_bit_storage_set
    mov     rbx, rax
    mov     rdi, rdx
    mov     esi, 1
    lea     rdx, [rip + nm3_setok]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 9
    lea     rdx, [rip + nm3_setold]
    call    rt_check_eq
    mov     edi, 4
    mov     esi, 4096
    mov     edx, 5
    mov     ecx, 2
    lea     r8, [rip + nm3_setnew]
    call    st3_get_check
    mov     edi, 4
    mov     esi, 4096
    mov     edx, 4
    mov     ecx, 9
    lea     r8, [rip + nm3_setn4]
    call    st3_get_check
    mov     edi, 4
    mov     esi, 4096
    mov     edx, 6
    mov     ecx, 9
    lea     r8, [rip + nm3_setn6]
    call    st3_get_check

    # set value out of range (16 > mask 15) must fail
    lea     rdi, [rip + st3_raw]
    mov     esi, 4
    mov     edx, 4096
    mov     ecx, 5
    mov     r8d, 16
    call    simple_bit_storage_set
    mov     rdi, rdx
    xor     esi, esi
    lea     rdx, [rip + nm3_setbad]
    call    rt_check_eq
    # get index oob
    lea     rdi, [rip + st3_raw]
    mov     esi, 4
    mov     edx, 4096
    mov     ecx, 4096
    call    simple_bit_storage_get
    mov     rdi, rdx
    xor     esi, esi
    lea     rdx, [rip + nm3_getoob]
    call    rt_check_eq

    # 5-bit partial last long / slot crossings
    lea     rdi, [rip + st3_raw]
    mov     esi, 5
    mov     edx, 4096
    mov     ecx, 17
    call    simple_bit_storage_fill
    mov     rdi, rax
    mov     esi, 1
    lea     rdx, [rip + nm3_fill5]
    call    rt_check_eq
    lea     rdi, [rip + st3_raw]
    mov     esi, 5
    mov     edx, 4096
    mov     ecx, 11
    mov     r8d, 3
    call    simple_bit_storage_set
    mov     rbx, rax
    mov     rdi, rdx
    mov     esi, 1
    lea     rdx, [rip + nm3_set11]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 17
    lea     rdx, [rip + nm3_set11old]
    call    rt_check_eq
    lea     rdi, [rip + st3_raw]
    mov     esi, 5
    mov     edx, 4096
    mov     ecx, 12
    mov     r8d, 19
    call    simple_bit_storage_set
    mov     rbx, rax
    mov     rdi, rdx
    mov     esi, 1
    lea     rdx, [rip + nm3_set12]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 17
    lea     rdx, [rip + nm3_set12old]
    call    rt_check_eq
    # unpack 5-bit
    lea     rdi, [rip + st3_raw]
    mov     esi, 342
    mov     edx, 5
    mov     ecx, 4096
    lea     r8, [rip + st3_out]
    call    simple_bit_storage_unpack
    mov     rdi, rax
    mov     esi, 1
    lea     rdx, [rip + nm3_unp5ok]
    call    rt_check_eq
    mov     edi, 10
    mov     esi, 17
    lea     rdx, [rip + nm3_unp10]
    call    st3_check_u32
    mov     edi, 11
    mov     esi, 3
    lea     rdx, [rip + nm3_unp11]
    call    st3_check_u32
    mov     edi, 12
    mov     esi, 19
    lea     rdx, [rip + nm3_unp12]
    call    st3_check_u32
    mov     edi, 13
    mov     esi, 17
    lea     rdx, [rip + nm3_unp13]
    call    st3_check_u32
    mov     edi, 4095
    mov     esi, 17
    lea     rdx, [rip + nm3_unp4095]
    call    st3_check_u32
    # unpack wrong raw_count (341) must fail
    lea     rdi, [rip + st3_raw]
    mov     esi, 341
    mov     edx, 5
    mov     ecx, 4096
    lea     r8, [rip + st3_out]
    call    simple_bit_storage_unpack
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm3_unpbad]
    call    rt_check_eq

    # 1-bit full 64-entry packing
    lea     rdi, [rip + st3_raw]
    mov     esi, 1
    mov     edx, 64
    mov     ecx, 1
    call    simple_bit_storage_fill
    mov     rdi, rax
    mov     esi, 1
    lea     rdx, [rip + nm3_fill1]
    call    rt_check_eq
    lea     rdi, [rip + st3_raw]
    mov     esi, 1
    mov     edx, 64
    mov     ecx, 63
    xor     r8d, r8d
    call    simple_bit_storage_set
    mov     rbx, rax
    mov     rdi, rdx
    mov     esi, 1
    lea     rdx, [rip + nm3_set63ok]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + nm3_set63old]
    call    rt_check_eq
    mov     edi, 1
    mov     esi, 64
    mov     edx, 62
    mov     ecx, 1
    lea     r8, [rip + nm3_get62]
    call    st3_get_check
    mov     edi, 1
    mov     esi, 64
    mov     edx, 63
    xor     ecx, ecx
    lea     r8, [rip + nm3_get63]
    call    st3_get_check
    lea     rdi, [rip + st3_raw]
    mov     esi, 1
    mov     edx, 1
    mov     ecx, 64
    lea     r8, [rip + st3_out]
    call    simple_bit_storage_unpack
    mov     rdi, rax
    mov     esi, 1
    lea     rdx, [rip + nm3_unp1ok]
    call    rt_check_eq
    mov     edi, 62
    mov     esi, 1
    lea     rdx, [rip + nm3_unp1a]
    call    st3_check_u32
    mov     edi, 63
    xor     esi, esi
    lea     rdx, [rip + nm3_unp1b]
    call    st3_check_u32

    # invalid fill bits/value
    lea     rdi, [rip + st3_raw]
    xor     esi, esi
    mov     edx, 64
    mov     ecx, 0
    call    simple_bit_storage_fill
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm3_fillbadbits]
    call    rt_check_eq
    lea     rdi, [rip + st3_raw]
    mov     esi, 4
    mov     edx, 64
    mov     ecx, 16
    call    simple_bit_storage_fill
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm3_fillbadval]
    call    rt_check_eq
    lea     rdi, [rip + s3_bit_ok]
    call    rt_print_cstr

# ================= chunk section decode =================
    lea     rdi, [rip + c3_full_zlib]
    mov     esi, 2616
    lea     rdx, [rip + st3_nbt]
    mov     ecx, 32768
    call    zlib_decompress
    mov     rbx, rax
    mov     rdi, rdx
    mov     esi, 1
    lea     rdx, [rip + nm3_zok]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 15705
    lea     rdx, [rip + nm3_zlen]
    call    rt_check_eq
    lea     rdi, [rip + st3_nbt]
    mov     esi, 15705
    call    nbt_parse_root
    mov     r12, rax
    test    r12, r12
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm3_root]
    call    rt_check_eq

    mov     rdi, r12
    call    chunk_section_count
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + nm3_scount]
    call    rt_check_eq
    mov     rdi, r12
    call    chunk_sections_node
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm3_snode]
    call    rt_check_eq
    mov     edi, 5
    mov     esi, 9
    mov     edx, 12
    call    chunk_block_index
    mov     edi, eax
    mov     esi, 2501
    lea     rdx, [rip + nm3_bidx]
    call    rt_check_eq

    # section_at + Y
    mov     rdi, r12
    xor     esi, esi
    call    chunk_section_at
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm3_sat0]
    call    rt_check_eq
    mov     rdi, r13
    call    chunk_section_y
    mov     rbx, rax
    mov     rdi, rdx
    mov     esi, 1
    lea     rdx, [rip + nm3_syok]
    call    rt_check_eq
    mov     rdi, rbx
    mov     rsi, -4
    lea     rdx, [rip + nm3_sy0]
    call    rt_check_eq

    mov     rdi, r12
    mov     esi, 1
    call    chunk_section_at
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm3_sat1]
    call    rt_check_eq
    mov     rdi, r13
    call    chunk_section_y
    mov     rbx, rax
    mov     rdi, rdx
    mov     esi, 1
    lea     rdx, [rip + nm3_syok]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + nm3_sy1]
    call    rt_check_eq

    mov     rdi, r12
    mov     esi, 2
    call    chunk_section_at
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm3_sat2]
    call    rt_check_eq
    mov     rdi, r13
    call    chunk_section_y
    mov     rbx, rax
    mov     rdi, rdx
    mov     esi, 1
    lea     rdx, [rip + nm3_syok]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + nm3_sy2]
    call    rt_check_eq

    mov     rdi, r12
    mov     esi, 3
    call    chunk_section_at
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm3_sat3]
    call    rt_check_eq
    mov     rdi, r13
    call    chunk_section_y
    mov     rbx, rax
    mov     rdi, rdx
    mov     esi, 1
    lea     rdx, [rip + nm3_syok]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    lea     rdx, [rip + nm3_sy3]
    call    rt_check_eq

    mov     rdi, r12
    mov     esi, 4
    call    chunk_section_at
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm3_sat4]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 99
    call    chunk_section_at
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm3_sat_oob]
    call    rt_check_eq

    # find_section by Y
    mov     rdi, r12
    mov     esi, -4
    call    chunk_find_section
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm3_findm4]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    call    chunk_find_section
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm3_find0]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    call    chunk_find_section
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm3_find1]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 2
    call    chunk_find_section
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm3_find2]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 3
    call    chunk_find_section
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm3_find3]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, -1
    call    chunk_find_section
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm3_findm1]
    call    rt_check_eq

    # decode section -4: single palette, bits=0, all zero
    mov     rdi, r12
    mov     esi, -4
    lea     rdx, [rip + st3_out]
    call    chunk_decode_section_by_y
    mov     rbx, rax
    mov     r13, rdx
    mov     r14, rcx
    mov     r15, r8
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + nm3_d_m4_ok]
    call    rt_check_eq
    mov     rdi, r14
    mov     esi, 1
    lea     rdx, [rip + nm3_d_m4_count]
    call    rt_check_eq
    mov     rdi, r15
    xor     esi, esi
    lea     rdx, [rip + nm3_d_m4_bits]
    call    rt_check_eq
    lea     rdi, [rip + st3_out]
    mov     esi, 16384
    call    crc32
    mov     edi, eax
    mov     esi, 0xAB54D286
    lea     rdx, [rip + nm3_d_m4_crc]
    call    rt_check_eq
    mov     rdi, r13
    xor     esi, esi
    call    chunk_palette_entry_name
    mov     rbx, rax
    mov     rbp, rdx
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + nm3_d_m4_nameok]
    call    rt_check_eq
    mov     rdi, rbp
    mov     esi, 13
    lea     rdx, [rip + nm3_d_m4_namelen]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + s3_air]
    mov     edx, 13
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm3_d_m4_namedata]
    call    rt_check_eq

    # decode Y=0: 4-bit, palette 3
    mov     rdi, r12
    xor     esi, esi
    lea     rdx, [rip + st3_out]
    call    chunk_decode_section_by_y
    mov     rbx, rax
    mov     r13, rdx
    mov     r14, rcx
    mov     r15, r8
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + nm3_d0_ok]
    call    rt_check_eq
    mov     rdi, r14
    mov     esi, 3
    lea     rdx, [rip + nm3_d0_count]
    call    rt_check_eq
    mov     rdi, r15
    mov     esi, 4
    lea     rdx, [rip + nm3_d0_bits]
    call    rt_check_eq
    lea     rdi, [rip + st3_out]
    mov     esi, 16384
    call    crc32
    mov     edi, eax
    mov     esi, C3_CRC_4BIT
    lea     rdx, [rip + nm3_d0_crc]
    call    rt_check_eq
    mov     edi, 0
    mov     esi, C3_V4_0
    lea     rdx, [rip + nm3_d0_0]
    call    st3_check_u32
    mov     edi, 1
    mov     esi, C3_V4_1
    lea     rdx, [rip + nm3_d0_1]
    call    st3_check_u32
    mov     edi, 15
    mov     esi, C3_V4_15
    lea     rdx, [rip + nm3_d0_15]
    call    st3_check_u32
    mov     edi, 16
    mov     esi, C3_V4_16
    lea     rdx, [rip + nm3_d0_16]
    call    st3_check_u32
    mov     edi, 4095
    mov     esi, C3_V4_4095
    lea     rdx, [rip + nm3_d0_last]
    call    st3_check_u32
    mov     rdi, r13
    mov     esi, 1
    call    chunk_palette_entry_name
    mov     rbx, rax
    mov     rbp, rdx
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + nm3_d0_nameok]
    call    rt_check_eq
    mov     rdi, rbp
    mov     esi, 15
    lea     rdx, [rip + nm3_d0_namelen]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + s3_stone]
    mov     edx, 15
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm3_d0_namedata]
    call    rt_check_eq

    # decode Y=1: 5-bit, palette 20
    mov     rdi, r12
    mov     esi, 1
    lea     rdx, [rip + st3_out]
    call    chunk_decode_section_by_y
    mov     rbx, rax
    mov     r13, rdx
    mov     r14, rcx
    mov     r15, r8
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + nm3_d1_ok]
    call    rt_check_eq
    mov     rdi, r14
    mov     esi, 20
    lea     rdx, [rip + nm3_d1_count]
    call    rt_check_eq
    mov     rdi, r15
    mov     esi, 5
    lea     rdx, [rip + nm3_d1_bits]
    call    rt_check_eq
    lea     rdi, [rip + st3_out]
    mov     esi, 16384
    call    crc32
    mov     edi, eax
    mov     esi, C3_CRC_5BIT
    lea     rdx, [rip + nm3_d1_crc]
    call    rt_check_eq
    mov     edi, 0
    mov     esi, C3_V5_0
    lea     rdx, [rip + nm3_d1_0]
    call    st3_check_u32
    mov     edi, 11
    mov     esi, C3_V5_11
    lea     rdx, [rip + nm3_d1_11]
    call    st3_check_u32
    mov     edi, 12
    mov     esi, C3_V5_12
    lea     rdx, [rip + nm3_d1_12]
    call    st3_check_u32
    mov     edi, 4095
    mov     esi, C3_V5_4095
    lea     rdx, [rip + nm3_d1_last]
    call    st3_check_u32
    mov     rdi, r13
    mov     esi, 19
    call    chunk_palette_entry_name
    mov     rbx, rax
    mov     rbp, rdx
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + nm3_d1_nameok]
    call    rt_check_eq
    mov     rdi, rbp
    mov     esi, 23
    lea     rdx, [rip + nm3_d1_namelen]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + s3_tb19]
    mov     edx, 23
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm3_d1_namedata]
    call    rt_check_eq

    # decode Y=2: 8-bit, palette 200
    mov     rdi, r12
    mov     esi, 2
    lea     rdx, [rip + st3_out]
    call    chunk_decode_section_by_y
    mov     rbx, rax
    mov     r13, rdx
    mov     r14, rcx
    mov     r15, r8
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + nm3_d2_ok]
    call    rt_check_eq
    mov     rdi, r14
    mov     esi, 200
    lea     rdx, [rip + nm3_d2_count]
    call    rt_check_eq
    mov     rdi, r15
    mov     esi, 8
    lea     rdx, [rip + nm3_d2_bits]
    call    rt_check_eq
    lea     rdi, [rip + st3_out]
    mov     esi, 16384
    call    crc32
    mov     edi, eax
    mov     esi, C3_CRC_8BIT
    lea     rdx, [rip + nm3_d2_crc]
    call    rt_check_eq
    mov     edi, 0
    mov     esi, C3_V8_0
    lea     rdx, [rip + nm3_d2_0]
    call    st3_check_u32
    mov     edi, 511
    mov     esi, C3_V8_511
    lea     rdx, [rip + nm3_d2_511]
    call    st3_check_u32
    mov     edi, 512
    mov     esi, C3_V8_512
    lea     rdx, [rip + nm3_d2_512]
    call    st3_check_u32
    mov     edi, 4095
    mov     esi, C3_V8_4095
    lea     rdx, [rip + nm3_d2_last]
    call    st3_check_u32
    mov     rdi, r13
    mov     esi, 199
    call    chunk_palette_entry_name
    mov     rbx, rax
    mov     rbp, rdx
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + nm3_d2_nameok]
    call    rt_check_eq
    mov     rdi, rbp
    mov     esi, 19
    lea     rdx, [rip + nm3_d2_namelen]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + s3_block199]
    mov     edx, 19
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm3_d2_namedata]
    call    rt_check_eq

    # wrapper by_y Y=0 CRC
    mov     rdi, r12
    xor     esi, esi
    lea     rdx, [rip + st3_out]
    call    chunk_decode_section_by_y
    mov     rdi, rax
    mov     esi, 1
    lea     rdx, [rip + nm3_wrap_ok]
    call    rt_check_eq
    lea     rdi, [rip + st3_out]
    mov     esi, 16384
    call    crc32
    mov     edi, eax
    mov     esi, C3_CRC_4BIT
    lea     rdx, [rip + nm3_wrap_crc]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 3
    lea     rdx, [rip + st3_out]
    call    chunk_decode_section_by_y
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm3_wrap_no]
    call    rt_check_eq

    # ============ negative vectors ============
    # bad data length
    lea     rdi, [rip + c3_bad_len_zlib]
    mov     esi, 189
    call    st3_parse_vector
    mov     r12, rax
    mov     rdi, r12
    xor     esi, esi
    lea     rdx, [rip + st3_out]
    call    chunk_decode_section_by_y
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm3_bad_len_ok]
    call    rt_check_eq

    # bad index value 3 with palette count 3
    lea     rdi, [rip + c3_bad_idx_zlib]
    mov     esi, 192
    call    st3_parse_vector
    mov     r12, rax
    mov     rdi, r12
    xor     esi, esi
    lea     rdx, [rip + st3_out]
    call    chunk_decode_section_by_y
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm3_bad_idx_ok]
    call    rt_check_eq

    # bad palette entry missing Name
    lea     rdi, [rip + c3_bad_pal_zlib]
    mov     esi, 107
    call    st3_parse_vector
    mov     r12, rax
    mov     rdi, r12
    xor     esi, esi
    mov     rdx, rax
    lea     rdx, [rip + st3_out]
    call    chunk_decode_section_by_y
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm3_bad_pal_ok]
    call    rt_check_eq

    # missing data for 2-entry palette
    lea     rdi, [rip + c3_bad_missing_zlib]
    mov     esi, 141
    call    st3_parse_vector
    mov     r12, rax
    mov     rdi, r12
    xor     esi, esi
    lea     rdx, [rip + st3_out]
    call    chunk_decode_section_by_y
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm3_bad_miss_ok]
    call    rt_check_eq

    # sections list with wrong element type (String list)
    lea     rdi, [rip + c3_bad_list_zlib]
    mov     esi, 48
    call    st3_parse_vector
    mov     r12, rax
    mov     rdi, r12
    call    chunk_sections_node
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm3_bad_list_node]
    call    rt_check_eq
    mov     rdi, r12
    call    chunk_section_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm3_bad_list_cnt]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    lea     rdx, [rip + st3_out]
    call    chunk_decode_section_by_y
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm3_bad_list_dec]
    call    rt_check_eq

    # null inputs
    xor     edi, edi
    call    chunk_sections_node
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm3_null_node]
    call    rt_check_eq
    xor     edi, edi
    xor     esi, esi
    call    chunk_section_at
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm3_null_at]
    call    rt_check_eq

    lea     rdi, [rip + s3_chunk_ok]
    call    rt_print_cstr

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
