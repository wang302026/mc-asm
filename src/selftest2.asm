.intel_syntax noprefix

.section .bss
.align 16
st2_out:
    .skip 131072
.align 16
st2_buf:
    .skip 256
.align 16
st2_mca:
    .skip 24576

.section .rodata
.include "src/testdata2.inc"

s2_hello:      .ascii "hello"
s2_wikipedia:  .ascii "Wikipedia"
s2_123456789:  .ascii "123456789"
s2_full:       .ascii "full"
s2_stone:      .ascii "minecraft:stone"
s2_data8:      .byte 1, 2, 3, 4, 5, 6, 7, 8
s2_mca_loc0:   .byte 0x00, 0x00, 0x02, 0x02
s2_mca_ts0:    .byte 0x65, 0xA1, 0xB2, 0xC3
s2_chunk_len:  .byte 0x00, 0x00, 0x00, 0x91   # 145 = 1 compression byte + 144 zlib bytes

s2_checksums_ok: .asciz "checksums ............ OK (adler32 + crc32 vectors)\n"
s2_raw_ok:       .asciz "inflate raw .......... OK (stored block, consumed=10)\n"
s2_zlib_ok:      .asciz "zlib ................. OK (fixed + dynamic Huffman, checksum/cap/header rejects)\n"
s2_gzip_ok:      .asciz "gzip ................. OK (optional fields, CRC32/ISIZE rejects)\n"
s2_chunk_ok:     .asciz "chunk end-to-end ..... OK (mca locate -> zlib -> NBT tree -> palette/data)\n"

nm2_adler: .asciz "adler32.wikipedia"
nm2_crc1:  .asciz "crc32.123456789"
nm2_crc2:  .asciz "crc32.wikipedia"
nm2_crc0:  .asciz "crc32.empty"

nm2_raw_ok:   .asciz "raw.ok"
nm2_raw_len:  .asciz "raw.len"
nm2_raw_cons: .asciz "raw.consumed"
nm2_raw_data: .asciz "raw.bytes"

nm2_big_ok:  .asciz "zlib.big.ok"
nm2_big_len: .asciz "zlib.big.len"
nm2_big_crc: .asciz "zlib.big.crc"
nm2_zf_ok:   .asciz "zlib.fixed.ok"
nm2_zf_len:  .asciz "zlib.fixed.len"
nm2_zf_data: .asciz "zlib.fixed.bytes"
nm2_zd_ok:   .asciz "zlib.dynamic.ok"
nm2_zd_len:  .asciz "zlib.dynamic.len"
nm2_zd_data: .asciz "zlib.dynamic.bytes"
nm2_z_cap:   .asciz "zlib.smallcap_ok"
nm2_z_csum:  .asciz "zlib.bad_checksum_ok"
nm2_z_trunc: .asciz "zlib.truncated_ok"
nm2_z_hdr:   .asciz "zlib.bad_header_ok"
nm2_z_fdict: .asciz "zlib.fdict_ok"

nm2_gz_ok:    .asciz "gzip.ok"
nm2_gz_len:   .asciz "gzip.len"
nm2_gz_data:  .asciz "gzip.bytes"
nm2_gz_crc:   .asciz "gzip.bad_crc_ok"
nm2_gz_isize: .asciz "gzip.bad_isize_ok"
nm2_gz_magic: .asciz "gzip.bad_magic_ok"
nm2_gz_trunc: .asciz "gzip.truncated_ok"

nm2_mca_ptr:    .asciz "chunk.mca.ptr"
nm2_mca_len:    .asciz "chunk.mca.len"
nm2_mca_comp:   .asciz "chunk.mca.comp"
nm2_zin_ok:     .asciz "chunk.zlib.ok"
nm2_zin_len:    .asciz "chunk.zlib.len"
nm2_root:       .asciz "chunk.nbt.root"
nm2_root_type:  .asciz "chunk.nbt.type"
nm2_root_count: .asciz "chunk.nbt.count"
nm2_datav:      .asciz "chunk.nbt.DataVersion"
nm2_status_len: .asciz "chunk.nbt.Status.len"
nm2_status_ok:  .asciz "chunk.nbt.Status.ok"
nm2_status_data:.asciz "chunk.nbt.Status.bytes"
nm2_sec_type:   .asciz "chunk.nbt.sections.type"
nm2_sec_count:  .asciz "chunk.nbt.sections.count"
nm2_sec_elem:   .asciz "chunk.nbt.sections.elem"
nm2_sec0:       .asciz "chunk.nbt.sections[0]"
nm2_sec_y:      .asciz "chunk.nbt.section.Y"
nm2_bs:         .asciz "chunk.nbt.block_states"
nm2_pal_count:  .asciz "chunk.nbt.palette.count"
nm2_pal_elem:   .asciz "chunk.nbt.palette.elem"
nm2_pal0:       .asciz "chunk.nbt.palette[0]"
nm2_name_len:   .asciz "chunk.nbt.palette.Name.len"
nm2_name_ok:    .asciz "chunk.nbt.palette.Name.ok"
nm2_name_data:  .asciz "chunk.nbt.palette.Name.bytes"
nm2_arr_ok:     .asciz "chunk.nbt.data.array_ok"
nm2_arr_count:  .asciz "chunk.nbt.data.count"
nm2_arr_size:   .asciz "chunk.nbt.data.elemsize"
nm2_arr_bytes:  .asciz "chunk.nbt.data.bytes"

.section .text
.global selftest2_main
.type selftest2_main, @function
selftest2_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15

# ---------------- checksums ----------------
    lea     rdi, [rip + s2_wikipedia]
    mov     esi, 9
    call    adler32
    mov     edi, eax
    mov     esi, 0x11E60398
    lea     rdx, [rip + nm2_adler]
    call    rt_check_eq

    lea     rdi, [rip + s2_123456789]
    mov     esi, 9
    call    crc32
    mov     edi, eax
    mov     esi, 0xCBF43926
    lea     rdx, [rip + nm2_crc1]
    call    rt_check_eq

    lea     rdi, [rip + s2_wikipedia]
    mov     esi, 9
    call    crc32
    mov     edi, eax
    mov     esi, 0xADAAC02E
    lea     rdx, [rip + nm2_crc2]
    call    rt_check_eq

    lea     rdi, [rip + s2_wikipedia]
    xor     esi, esi
    call    crc32
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm2_crc0]
    call    rt_check_eq

    lea     rdi, [rip + s2_checksums_ok]
    call    rt_print_cstr

# ---------------- raw inflate: stored block ----------------
    lea     rdi, [rip + z2_raw_stored]
    mov     esi, 10
    lea     rdx, [rip + st2_out]
    mov     ecx, 16
    call    inflate_raw
    mov     r12, rax              # out_len
    mov     r13, rdx              # ok
    mov     r14, rcx              # consumed
    mov     rdi, r13
    mov     esi, 1
    lea     rdx, [rip + nm2_raw_ok]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 5
    lea     rdx, [rip + nm2_raw_len]
    call    rt_check_eq
    mov     rdi, r14
    mov     esi, 10
    lea     rdx, [rip + nm2_raw_cons]
    call    rt_check_eq
    lea     rdi, [rip + st2_out]
    lea     rsi, [rip + s2_hello]
    mov     edx, 5
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm2_raw_data]
    call    rt_check_eq
    lea     rdi, [rip + s2_raw_ok]
    call    rt_print_cstr

# ---------------- zlib fixed Huffman: "hello" ----------------
    lea     rdi, [rip + z2_zlib_fixed]
    mov     esi, 13
    lea     rdx, [rip + st2_out]
    mov     ecx, 64
    call    zlib_decompress
    mov     r12, rax
    mov     r13, rdx
    mov     rdi, r13
    mov     esi, 1
    lea     rdx, [rip + nm2_zf_ok]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 5
    lea     rdx, [rip + nm2_zf_len]
    call    rt_check_eq
    lea     rdi, [rip + st2_out]
    lea     rsi, [rip + s2_hello]
    mov     edx, 5
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm2_zf_data]
    call    rt_check_eq

# ---------------- zlib dynamic Huffman: 422 bytes ----------------
    lea     rdi, [rip + z2_zlib_dynamic]
    mov     esi, 105
    lea     rdx, [rip + st2_out]
    mov     ecx, 4096
    call    zlib_decompress
    mov     r12, rax
    mov     r13, rdx
    mov     rdi, r13
    mov     esi, 1
    lea     rdx, [rip + nm2_zd_ok]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 422
    lea     rdx, [rip + nm2_zd_len]
    call    rt_check_eq
    lea     rdi, [rip + st2_out]
    lea     rsi, [rip + z2_dyn_text]
    mov     edx, 422
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm2_zd_data]
    call    rt_check_eq

# ---------------- zlib big: 60,000 bytes, multi-block + long window ----------------
    lea     rdi, [rip + z2_zlib_big]
    mov     esi, 329
    lea     rdx, [rip + st2_out]
    mov     ecx, 131072
    call    zlib_decompress
    mov     r12, rax
    mov     r13, rdx
    mov     rdi, r13
    mov     esi, 1
    lea     rdx, [rip + nm2_big_ok]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 60000
    lea     rdx, [rip + nm2_big_len]
    call    rt_check_eq
    lea     rdi, [rip + st2_out]
    mov     esi, 60000
    call    crc32
    mov     edi, eax
    mov     esi, 0xEB49B2FF
    lea     rdx, [rip + nm2_big_crc]
    call    rt_check_eq

# ---------------- zlib negative cases ----------------
    # output capacity too small (4 < 5)
    lea     rdi, [rip + z2_zlib_fixed]
    mov     esi, 13
    lea     rdx, [rip + st2_out]
    mov     ecx, 4
    call    zlib_decompress
    mov     rdi, rdx
    xor     esi, esi
    lea     rdx, [rip + nm2_z_cap]
    call    rt_check_eq

    # corrupt checksum: flip last byte
    lea     rdi, [rip + st2_buf]
    lea     rsi, [rip + z2_zlib_fixed]
    mov     edx, 13
    call    rt_memcpy
    xor     byte ptr [rip + st2_buf + 12], 0x01
    lea     rdi, [rip + st2_buf]
    mov     esi, 13
    lea     rdx, [rip + st2_out]
    mov     ecx, 64
    call    zlib_decompress
    mov     rdi, rdx
    xor     esi, esi
    lea     rdx, [rip + nm2_z_csum]
    call    rt_check_eq

    # truncated input (12 bytes)
    lea     rdi, [rip + z2_zlib_fixed]
    mov     esi, 12
    lea     rdx, [rip + st2_out]
    mov     ecx, 64
    call    zlib_decompress
    mov     rdi, rdx
    xor     esi, esi
    lea     rdx, [rip + nm2_z_trunc]
    call    rt_check_eq

    # bad CMF/FLG (FCHECK invalid)
    lea     rdi, [rip + st2_buf]
    lea     rsi, [rip + z2_zlib_fixed]
    mov     edx, 13
    call    rt_memcpy
    mov     byte ptr [rip + st2_buf], 0x77
    lea     rdi, [rip + st2_buf]
    mov     esi, 13
    lea     rdx, [rip + st2_out]
    mov     ecx, 64
    call    zlib_decompress
    mov     rdi, rdx
    xor     esi, esi
    lea     rdx, [rip + nm2_z_hdr]
    call    rt_check_eq

    # FDICT bit set: 78 20 (valid FCHECK, unsupported preset dictionary)
    lea     rdi, [rip + st2_buf]
    lea     rsi, [rip + z2_zlib_fixed]
    mov     edx, 13
    call    rt_memcpy
    mov     byte ptr [rip + st2_buf], 0x78
    mov     byte ptr [rip + st2_buf + 1], 0x20
    lea     rdi, [rip + st2_buf]
    mov     esi, 13
    lea     rdx, [rip + st2_out]
    mov     ecx, 64
    call    zlib_decompress
    mov     rdi, rdx
    xor     esi, esi
    lea     rdx, [rip + nm2_z_fdict]
    call    rt_check_eq

    lea     rdi, [rip + s2_zlib_ok]
    call    rt_print_cstr

# ---------------- gzip with FEXTRA/FNAME/FCOMMENT/FHCRC ----------------
    lea     rdi, [rip + z2_gzip_opt]
    mov     esi, 71
    lea     rdx, [rip + st2_out]
    mov     ecx, 256
    call    gzip_decompress
    mov     r12, rax
    mov     r13, rdx
    mov     rdi, r13
    mov     esi, 1
    lea     rdx, [rip + nm2_gz_ok]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 26
    lea     rdx, [rip + nm2_gz_len]
    call    rt_check_eq
    lea     rdi, [rip + st2_out]
    lea     rsi, [rip + z2_gzip_text]
    mov     edx, 26
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm2_gz_data]
    call    rt_check_eq

    # corrupt CRC32 (trailer byte 0 at offset 71-8=63)
    lea     rdi, [rip + st2_buf]
    lea     rsi, [rip + z2_gzip_opt]
    mov     edx, 71
    call    rt_memcpy
    xor     byte ptr [rip + st2_buf + 63], 0x01
    lea     rdi, [rip + st2_buf]
    mov     esi, 71
    lea     rdx, [rip + st2_out]
    mov     ecx, 256
    call    gzip_decompress
    mov     rdi, rdx
    xor     esi, esi
    lea     rdx, [rip + nm2_gz_crc]
    call    rt_check_eq

    # corrupt ISIZE (trailer byte at offset 67)
    lea     rdi, [rip + st2_buf]
    lea     rsi, [rip + z2_gzip_opt]
    mov     edx, 71
    call    rt_memcpy
    xor     byte ptr [rip + st2_buf + 67], 0x01
    lea     rdi, [rip + st2_buf]
    mov     esi, 71
    lea     rdx, [rip + st2_out]
    mov     ecx, 256
    call    gzip_decompress
    mov     rdi, rdx
    xor     esi, esi
    lea     rdx, [rip + nm2_gz_isize]
    call    rt_check_eq

    # bad magic
    lea     rdi, [rip + st2_buf]
    lea     rsi, [rip + z2_gzip_opt]
    mov     edx, 71
    call    rt_memcpy
    mov     byte ptr [rip + st2_buf], 0x1E
    lea     rdi, [rip + st2_buf]
    mov     esi, 71
    lea     rdx, [rip + st2_out]
    mov     ecx, 256
    call    gzip_decompress
    mov     rdi, rdx
    xor     esi, esi
    lea     rdx, [rip + nm2_gz_magic]
    call    rt_check_eq

    # truncated (70 bytes)
    lea     rdi, [rip + z2_gzip_opt]
    mov     esi, 70
    lea     rdx, [rip + st2_out]
    mov     ecx, 256
    call    gzip_decompress
    mov     rdi, rdx
    xor     esi, esi
    lea     rdx, [rip + nm2_gz_trunc]
    call    rt_check_eq

    lea     rdi, [rip + s2_gzip_ok]
    call    rt_print_cstr

# ---------------- end-to-end: .mca -> zlib -> NBT tree ----------------
    lea     rdi, [rip + st2_mca]
    xor     esi, esi
    mov     edx, 24576
    call    rt_memset
    lea     rdi, [rip + st2_mca]
    lea     rsi, [rip + s2_mca_loc0]
    mov     edx, 4
    call    rt_memcpy
    lea     rdi, [rip + st2_mca + 4096]
    lea     rsi, [rip + s2_mca_ts0]
    mov     edx, 4
    call    rt_memcpy
    lea     rdi, [rip + st2_mca + 8192]
    lea     rsi, [rip + s2_chunk_len]
    mov     edx, 4
    call    rt_memcpy
    mov     byte ptr [rip + st2_mca + 8196], 2   # zlib
    lea     rdi, [rip + st2_mca + 8197]
    lea     rsi, [rip + z2_chunk_nbt_zlib]
    mov     edx, 144
    call    rt_memcpy

    lea     rdi, [rip + st2_mca]
    mov     esi, 24576
    xor     edx, edx
    xor     ecx, ecx
    call    mca_locate_chunk
    mov     r12, rax              # payload ptr
    mov     r13, rdx              # payload len
    mov     r14, rcx              # compression
    mov     rdi, r12
    lea     rsi, [rip + st2_mca + 8197]
    lea     rdx, [rip + nm2_mca_ptr]
    call    rt_check_eq
    mov     rdi, r13
    mov     esi, 144
    lea     rdx, [rip + nm2_mca_len]
    call    rt_check_eq
    mov     rdi, r14
    mov     esi, 2
    lea     rdx, [rip + nm2_mca_comp]
    call    rt_check_eq

    lea     rdi, [rip + st2_mca]
    mov     esi, 24576
    xor     edx, edx
    xor     ecx, ecx
    lea     r8, [rip + st2_out]
    mov     r9d, 4096
    call    mca_read_chunk_into
    mov     r12, rax              # out_len
    mov     r13, rdx              # ok
    mov     rdi, r13
    mov     esi, 1
    lea     rdx, [rip + nm2_zin_ok]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 167
    lea     rdx, [rip + nm2_zin_len]
    call    rt_check_eq

    lea     rdi, [rip + st2_out]
    mov     esi, 167
    call    nbt_parse_root
    mov     r12, rax
    test    r12, r12
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm2_root]
    call    rt_check_eq
    mov     rdi, r12
    call    nbt_type
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + nm2_root_type]
    call    rt_check_eq
    mov     rdi, r12
    call    nbt_count
    mov     edi, eax
    mov     esi, 6
    lea     rdx, [rip + nm2_root_count]
    call    rt_check_eq

    # DataVersion = 5023
    mov     rdi, r12
    lea     rsi, [rip + nm2_dv_name]
    mov     edx, 11
    call    nbt_child
    mov     rdi, rax
    call    nbt_as_i64
    mov     rdi, rax
    mov     esi, 5023
    lea     rdx, [rip + nm2_datav]
    call    rt_check_eq

    # Status = "full"
    mov     rdi, r12
    lea     rsi, [rip + nm2_status_name]
    mov     edx, 6
    call    nbt_child
    mov     r13, rax
    mov     rdi, r13
    call    nbt_as_bytes
    mov     r14, rax
    mov     r15, rdx
    mov     rbx, rcx
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + nm2_status_ok]
    call    rt_check_eq
    mov     rdi, r15
    mov     esi, 4
    lea     rdx, [rip + nm2_status_len]
    call    rt_check_eq
    mov     rdi, r14
    lea     rsi, [rip + s2_full]
    mov     edx, 4
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm2_status_data]
    call    rt_check_eq

    # sections list
    mov     rdi, r12
    lea     rsi, [rip + nm2_sections_name]
    mov     edx, 8
    call    nbt_child
    mov     r13, rax              # sections list
    mov     rdi, r13
    call    nbt_type
    mov     edi, eax
    mov     esi, 9
    lea     rdx, [rip + nm2_sec_type]
    call    rt_check_eq
    mov     rdi, r13
    call    nbt_count
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm2_sec_count]
    call    rt_check_eq
    mov     rdi, r13
    call    nbt_list_elem_type
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + nm2_sec_elem]
    call    rt_check_eq
    mov     rdi, r13
    xor     esi, esi
    call    nbt_get_index
    mov     r14, rax              # section compound
    test    r14, r14
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm2_sec0]
    call    rt_check_eq

    # section.Y = 0
    mov     rdi, r14
    lea     rsi, [rip + nm2_y_name]
    mov     edx, 1
    call    nbt_child
    mov     rdi, rax
    call    nbt_as_i64
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm2_sec_y]
    call    rt_check_eq

    # section.block_states
    mov     rdi, r14
    lea     rsi, [rip + nm2_bs_name]
    mov     edx, 12
    call    nbt_child
    mov     r15, rax              # block_states compound
    test    r15, r15
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm2_bs]
    call    rt_check_eq

    # block_states.palette (list of 1 compound)
    mov     rdi, r15
    lea     rsi, [rip + nm2_palette_name]
    mov     edx, 7
    call    nbt_child
    mov     r13, rax
    mov     rdi, r13
    call    nbt_count
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm2_pal_count]
    call    rt_check_eq
    mov     rdi, r13
    call    nbt_list_elem_type
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + nm2_pal_elem]
    call    rt_check_eq
    mov     rdi, r13
    xor     esi, esi
    call    nbt_get_index
    mov     r14, rax              # palette entry compound
    test    r14, r14
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm2_pal0]
    call    rt_check_eq

    # palette[0].Name = "minecraft:stone"
    mov     rdi, r14
    lea     rsi, [rip + nm2_name_name]
    mov     edx, 4
    call    nbt_child
    mov     rdi, rax
    call    nbt_as_bytes
    mov     r14, rax
    mov     r15, rdx
    mov     rbx, rcx
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + nm2_name_ok]
    call    rt_check_eq
    mov     rdi, r15
    mov     esi, 15
    lea     rdx, [rip + nm2_name_len]
    call    rt_check_eq
    mov     rdi, r14
    lea     rsi, [rip + s2_stone]
    mov     edx, 15
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm2_name_data]
    call    rt_check_eq

    # block_states.data long array [0x0102030405060708]
    mov     rdi, r12
    lea     rsi, [rip + nm2_sections_name]
    mov     edx, 8
    call    nbt_child
    mov     rdi, rax
    xor     esi, esi
    call    nbt_get_index
    mov     rdi, rax
    lea     rsi, [rip + nm2_bs_name]
    mov     edx, 12
    call    nbt_child
    mov     r13, rax              # block_states compound again
    mov     rdi, r13
    lea     rsi, [rip + nm2_data_name]
    mov     edx, 4
    call    nbt_child
    mov     r14, rax              # data long array node
    mov     rdi, r14
    call    nbt_as_array
    mov     r15, rax              # ptr
    mov     rbx, rdx              # count -> saved in stack? use rbp? We'll check immediately via rdi copies
    mov     rdi, r8
    mov     esi, 1
    lea     rdx, [rip + nm2_arr_ok]
    call    rt_check_eq
    # reload array info to preserve registers across rt_check_eq
    mov     rdi, r14
    call    nbt_as_array
    mov     rdi, rdx
    mov     esi, 1
    lea     rdx, [rip + nm2_arr_count]
    call    rt_check_eq
    mov     rdi, r14
    call    nbt_as_array
    mov     rdi, rcx
    mov     esi, 8
    lea     rdx, [rip + nm2_arr_size]
    call    rt_check_eq
    mov     rdi, r14
    call    nbt_as_array
    mov     rdi, rax
    lea     rsi, [rip + s2_data8]
    mov     edx, 8
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm2_arr_bytes]
    call    rt_check_eq

    lea     rdi, [rip + s2_chunk_ok]
    call    rt_print_cstr

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .rodata
nm2_dv_name:       .ascii "DataVersion"
nm2_status_name:   .ascii "Status"
nm2_sections_name: .ascii "sections"
nm2_y_name:        .ascii "Y"
nm2_bs_name:       .ascii "block_states"
nm2_palette_name:  .ascii "palette"
nm2_name_name:     .ascii "Name"
nm2_data_name:     .ascii "data"

.section .note.GNU-stack,"",@progbits
