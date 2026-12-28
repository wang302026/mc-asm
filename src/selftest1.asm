.intel_syntax noprefix

.section .bss
.align 16
st1_buf:
    .skip 256
.align 16
mca_buf:
    .skip 24576

.section .rodata

# ---- NBT test data ----
nbt1_good:
    .byte 0x0A, 0x00, 0x04, 0x44, 0x61, 0x74, 0x61, 0x08, 0x00, 0x04, 0x6E, 0x61, 0x6D, 0x65, 0x00, 0x05
    .byte 0x68, 0x65, 0x6C, 0x6C, 0x6F, 0x03, 0x00, 0x03, 0x6E, 0x75, 0x6D, 0x00, 0x00, 0x00, 0x2A, 0x09
    .byte 0x00, 0x04, 0x6C, 0x69, 0x73, 0x74, 0x03, 0x00, 0x00, 0x00, 0x02, 0x00, 0x00, 0x00, 0x01, 0x00
    .byte 0x00, 0x00, 0x02, 0x0A, 0x00, 0x03, 0x73, 0x75, 0x62, 0x01, 0x00, 0x01, 0x61, 0x01, 0x00, 0x00

# root compound "R" with 7 byte fields a..g = 1..7 (forces child array growth)
nbt1_many:
    .byte 0x0A, 0x00, 0x01, 0x52
    .byte 0x01, 0x00, 0x01, 0x61, 0x01
    .byte 0x01, 0x00, 0x01, 0x62, 0x02
    .byte 0x01, 0x00, 0x01, 0x63, 0x03
    .byte 0x01, 0x00, 0x01, 0x64, 0x04
    .byte 0x01, 0x00, 0x01, 0x65, 0x05
    .byte 0x01, 0x00, 0x01, 0x66, 0x06
    .byte 0x01, 0x00, 0x01, 0x67, 0x07
    .byte 0x00

# root compound (empty name) with list "L" of two compounds {x:1}, {x:2}
nbt1_listcomp:
    .byte 0x0A, 0x00, 0x00
    .byte 0x09, 0x00, 0x01, 0x4C, 0x0A, 0x00, 0x00, 0x00, 0x02
    .byte 0x03, 0x00, 0x01, 0x78, 0x00, 0x00, 0x00, 0x01, 0x00
    .byte 0x03, 0x00, 0x01, 0x78, 0x00, 0x00, 0x00, 0x02, 0x00
    .byte 0x00

# malformed: int array claims 0x7FFFFFFF elements with only 1 byte remaining
nbt1_bad_array:
    .byte 0x0A, 0x00, 0x00, 0x0B, 0x00, 0x01, 0x61, 0x7F, 0xFF, 0xFF, 0xFF, 0x00

nbt1_nm_root:    .ascii "Data"
nbt1_nm_name:    .ascii "name"
nbt1_nm_num:     .ascii "num"
nbt1_nm_list:    .ascii "list"
nbt1_nm_sub:     .ascii "sub"
nbt1_nm_a:       .ascii "a"
nbt1_nm_missing: .ascii "missing"
nbt1_nm_g:       .ascii "g"
nbt1_nm_L:       .ascii "L"
nbt1_nm_x:       .ascii "x"
nbt1_str_hello:  .ascii "hello"
nbt1_str_R:      .ascii "R"

# root compound (empty name) with signed scalars, float/double, arrays, empty tags
nbt1_scalars:
    .byte 0x0A, 0x00, 0x00, 0x01, 0x00, 0x01, 0x62, 0xFF, 0x02, 0x00, 0x01, 0x73, 0x80, 0x00, 0x03, 0x00
    .byte 0x01, 0x69, 0xFF, 0xFF, 0xFF, 0xFF, 0x04, 0x00, 0x01, 0x6C, 0x80, 0x00, 0x00, 0x00, 0x00, 0x00
    .byte 0x00, 0x00, 0x05, 0x00, 0x01, 0x66, 0x3F, 0x80, 0x00, 0x00, 0x06, 0x00, 0x01, 0x64, 0x3F, 0xF0
    .byte 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x07, 0x00, 0x02, 0x62, 0x61, 0x00, 0x00, 0x00, 0x03, 0x01
    .byte 0x02, 0xFF, 0x0B, 0x00, 0x02, 0x69, 0x61, 0x00, 0x00, 0x00, 0x02, 0x00, 0x00, 0x00, 0x01, 0xFF
    .byte 0xFF, 0xFF, 0xFF, 0x0C, 0x00, 0x02, 0x6C, 0x61, 0x00, 0x00, 0x00, 0x01, 0x01, 0x02, 0x03, 0x04
    .byte 0x05, 0x06, 0x07, 0x08, 0x08, 0x00, 0x02, 0x65, 0x73, 0x00, 0x00, 0x09, 0x00, 0x02, 0x65, 0x6C
    .byte 0x00, 0x00, 0x00, 0x00, 0x00, 0x0A, 0x00, 0x02, 0x65, 0x63, 0x00, 0x00
nbt1_ba_bytes: .byte 0x01, 0x02, 0xFF
nbt1_ia_bytes: .byte 0x00, 0x00, 0x00, 0x01, 0xFF, 0xFF, 0xFF, 0xFF
nbt1_la_bytes: .byte 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08
nbt1_nm_b:  .ascii "b"
nbt1_nm_s:  .ascii "s"
nbt1_nm_i:  .ascii "i"
nbt1_nm_l:  .ascii "l"
nbt1_nm_f:  .ascii "f"
nbt1_nm_d:  .ascii "d"
nbt1_nm_ba: .ascii "ba"
nbt1_nm_ia: .ascii "ia"
nbt1_nm_la: .ascii "la"
nbt1_nm_es: .ascii "es"
nbt1_nm_el: .ascii "el"
nbt1_nm_ec: .ascii "ec"

# ---- MCA test data ----
mca_loc0:      .byte 0x00, 0x00, 0x02, 0x02      # offset 2, count 2
mca_ts0:       .byte 0x65, 0xA1, 0xB2, 0xC3
mca_chunk0:    .byte 0x00, 0x00, 0x00, 0x05, 0x02, 0x54, 0x45, 0x53, 0x54  # len 5, zlib, "TEST"
mca_len5:      .byte 0x00, 0x00, 0x00, 0x05
mca_loc1023:   .byte 0x00, 0x00, 0x04, 0x01      # offset 4, count 1
mca_ts1023:    .byte 0x00, 0x00, 0x00, 0x07
mca_chunk4:    .byte 0x00, 0x00, 0x00, 0x03, 0x03, 0x41, 0x42  # len 3, uncompressed, "AB"
mca_len3:      .byte 0x00, 0x00, 0x00, 0x03
mca_bad_loc2:  .byte 0x00, 0x00, 0x0A, 0x01      # offset 10 -> beyond 24576
mca_bad_loc3:  .byte 0x00, 0x00, 0x01, 0x01      # offset 1 -> header sector, invalid
mca_len_ff:    .byte 0xFF, 0xFF, 0xFF, 0xFF
mca_len_4093:  .byte 0x00, 0x00, 0x0F, 0xFD      # 4093 > count1 capacity 4092
mca_str_TEST:  .ascii "TEST"
mca_str_AB:    .ascii "AB"

# ---- Direction expected tables ----
d1_step_x:  .byte 0, 0, 0, 0, -1, 1
d1_step_y:  .byte -1, 1, 0, 0, 0, 0
d1_step_z:  .byte 0, 0, -1, 1, 0, 0
d1_opp:     .byte 1, 0, 3, 2, 5, 4
d1_axis:    .byte 1, 1, 2, 2, 0, 0
d1_axdir:   .byte -1, 1, -1, 1, -1, 1
d1_2d:      .long -1, -1, 2, 0, 1, 3
d1_horiz:   .byte 0, 0, 1, 1, 1, 1

# ---- status / test names ----
s1_nbt_ok:   .asciz "nbt tree .............. OK (parse tree, names, lists, arrays, OOB rejection)\n"
s1_mca_ok:   .asciz "mca header ............ OK (sector index, location, timestamp, chunk locate)\n"
s1_world_ok: .asciz "blockpos/direction ..... OK (pack/unpack, offsets, 6 direction tables)\n"

nm_t_root:        .asciz "nbt.root"
nm_t_root_type:   .asciz "nbt.root.type"
nm_t_root_count:  .asciz "nbt.root.count"
nm_t_root_namelen:.asciz "nbt.root.namelen"
nm_t_root_name:   .asciz "nbt.root.name"
nm_t_name:        .asciz "nbt.child.name"
nm_t_name_type:   .asciz "nbt.name.type"
nm_t_name_len:    .asciz "nbt.name.len"
nm_t_name_ok:     .asciz "nbt.name.ok"
nm_t_name_bytes:  .asciz "nbt.name.bytes"
nm_t_name_as_i64: .asciz "nbt.name.as_i64_ok"
nm_t_num:         .asciz "nbt.child.num"
nm_t_num_val:     .asciz "nbt.num.value"
nm_t_num_ok:      .asciz "nbt.num.ok"
nm_t_missing:     .asciz "nbt.missing"
nm_t_missing_cstr:.asciz "nbt.missing_cstr"
nm_t_list:        .asciz "nbt.child.list"
nm_t_list_type:   .asciz "nbt.list.type"
nm_t_list_count:  .asciz "nbt.list.count"
nm_t_list_elem:   .asciz "nbt.list.elemtype"
nm_t_list0:       .asciz "nbt.list[0]"
nm_t_list1:       .asciz "nbt.list[1]"
nm_t_list0_val:   .asciz "nbt.list[0].value"
nm_t_list1_val:   .asciz "nbt.list[1].value"
nm_t_list_oob:    .asciz "nbt.list.oob"
nm_t_sub:         .asciz "nbt.child.sub"
nm_t_sub_type:    .asciz "nbt.sub.type"
nm_t_sub_count:   .asciz "nbt.sub.count"
nm_t_sub_a:       .asciz "nbt.sub.a"
nm_t_sub_a_val:   .asciz "nbt.sub.a.value"
nm_t_child_on_int:.asciz "nbt.child_on_int"
nm_t_many:        .asciz "nbt.many.root"
nm_t_many_count:  .asciz "nbt.many.count"
nm_t_many_a:      .asciz "nbt.many.a"
nm_t_many_g:      .asciz "nbt.many.g"
nm_t_many_g_val:  .asciz "nbt.many.g.value"
nm_t_lc_root:     .asciz "nbt.listcomp.root"
nm_t_lc_L:        .asciz "nbt.listcomp.L"
nm_t_lc_L_count:  .asciz "nbt.listcomp.L.count"
nm_t_lc_L_elem:   .asciz "nbt.listcomp.L.elem"
nm_t_lc_0:        .asciz "nbt.listcomp[0]"
nm_t_lc_0_x:      .asciz "nbt.listcomp[0].x"
nm_t_lc_0_val:    .asciz "nbt.listcomp[0].x.val"
nm_t_lc_1:        .asciz "nbt.listcomp[1]"
nm_t_lc_1_x:      .asciz "nbt.listcomp[1].x"
nm_t_lc_1_val:    .asciz "nbt.listcomp[1].x.val"
nm_t_trunc:       .asciz "nbt.parse.truncated"
nm_t_badroot:     .asciz "nbt.parse.badroot"
nm_t_trailing:    .asciz "nbt.parse.trailing"
nm_t_badarray:    .asciz "nbt.parse.badarray"
nm_t_sc_root:     .asciz "nbt.scalars.root"
nm_t_sc_count:    .asciz "nbt.scalars.count"
nm_t_sc_b:        .asciz "nbt.scalars.b"
nm_t_sc_s:        .asciz "nbt.scalars.s"
nm_t_sc_i:        .asciz "nbt.scalars.i"
nm_t_sc_l:        .asciz "nbt.scalars.l"
nm_t_sc_ba:       .asciz "nbt.scalars.ba.type"
nm_t_sc_ba_arr:   .asciz "nbt.scalars.ba.array"
nm_t_sc_ba_len:   .asciz "nbt.scalars.ba.len"
nm_t_sc_ba_sz:    .asciz "nbt.scalars.ba.elemsize"
nm_t_sc_ba_bytes: .asciz "nbt.scalars.ba.bytes"
nm_t_sc_ia_arr:   .asciz "nbt.scalars.ia.array"
nm_t_sc_ia_len:   .asciz "nbt.scalars.ia.len"
nm_t_sc_ia_sz:    .asciz "nbt.scalars.ia.elemsize"
nm_t_sc_ia_bytes: .asciz "nbt.scalars.ia.bytes"
nm_t_sc_la_len:   .asciz "nbt.scalars.la.len"
nm_t_sc_la_sz:    .asciz "nbt.scalars.la.elemsize"
nm_t_sc_la_bytes: .asciz "nbt.scalars.la.bytes"
nm_t_sc_es:       .asciz "nbt.scalars.es"
nm_t_sc_es_ok:    .asciz "nbt.scalars.es.ok"
nm_t_sc_es_len:   .asciz "nbt.scalars.es.len"
nm_t_sc_el:       .asciz "nbt.scalars.el.type"
nm_t_sc_el_count: .asciz "nbt.scalars.el.count"
nm_t_sc_el_elem:  .asciz "nbt.scalars.el.elem"
nm_t_sc_ec:       .asciz "nbt.scalars.ec.type"
nm_t_sc_ec_count: .asciz "nbt.scalars.ec.count"

nm_m_idx0:     .asciz "mca.idx(0,0)"
nm_m_idx31:    .asciz "mca.idx(31,31)"
nm_m_idxneg:   .asciz "mca.idx(-1,-1)"
nm_m_idx32:    .asciz "mca.idx(32,32)"
nm_m_idx1:     .asciz "mca.idx(1,0)"
nm_m_loc0:     .asciz "mca.loc(0,0)"
nm_m_loc0_ok:  .asciz "mca.loc(0,0).ok"
nm_m_locmiss:  .asciz "mca.loc(1,0).ok"
nm_m_loc31:    .asciz "mca.loc(31,31)"
nm_m_locneg:   .asciz "mca.loc(-1,-1)"
nm_m_ts0:      .asciz "mca.ts(0,0)"
nm_m_ts0_ok:   .asciz "mca.ts(0,0).ok"
nm_m_ts31:     .asciz "mca.ts(31,31)"
nm_m_chunk0_ptr:.asciz "mca.chunk0.ptr"
nm_m_chunk0_len:.asciz "mca.chunk0.len"
nm_m_chunk0_comp:.asciz "mca.chunk0.comp"
nm_m_chunk0_data:.asciz "mca.chunk0.data"
nm_m_chunk31_ptr:.asciz "mca.chunk31.ptr"
nm_m_chunk31_len:.asciz "mca.chunk31.len"
nm_m_chunk31_comp:.asciz "mca.chunk31.comp"
nm_m_chunk31_data:.asciz "mca.chunk31.data"
nm_m_wrap_len: .asciz "mca.wrap.len"
nm_m_wrap_ptr: .asciz "mca.wrap.ptr"
nm_m_miss_ptr: .asciz "mca.miss.ptr"
nm_m_miss_len: .asciz "mca.miss.len"
nm_m_short_loc:.asciz "mca.short.loc_ok"
nm_m_short_chunk:.asciz "mca.short.chunk_ptr"
nm_m_oob_loc:  .asciz "mca.oob.loc_ok"
nm_m_oob_chunk:.asciz "mca.oob.chunk_ptr"
nm_m_hdrsec_loc:.asciz "mca.header_sector.loc_ok"
nm_m_badlen_ptr:.asciz "mca.badlen.ptr"
nm_m_badcomp_ptr:.asciz "mca.badcomp.ptr"
nm_m_overcap_ptr:.asciz "mca.overcap.ptr"
nm_m_tshort_ok: .asciz "mca.tshort.ok"
nm_m_missts:   .asciz "mca.missing.ts"
nm_m_missts_ok:.asciz "mca.missing.ts.ok"

nm_b_zero:     .asciz "bp.zero"
nm_b_123:      .asciz "bp.pack(1,2,3)"
nm_b_neg:      .asciz "bp.pack(-1,-1,-1)"
nm_b_x:        .asciz "bp.getX"
nm_b_y:        .asciz "bp.getY"
nm_b_z:        .asciz "bp.getZ"
nm_b_negx:     .asciz "bp.neg.getX"
nm_b_negy:     .asciz "bp.neg.getY"
nm_b_negz:     .asciz "bp.neg.getZ"
nm_b_minx:     .asciz "bp.min.getX"
nm_b_maxy:     .asciz "bp.max.getY"
nm_b_offx:     .asciz "bp.offset.getX"
nm_b_offy:     .asciz "bp.offset.getY"
nm_b_offz:     .asciz "bp.offset.getZ"
nm_b_offpack:  .asciz "bp.offset.pack"
nm_b_flat:     .asciz "bp.flat"
nm_b_flat16:   .asciz "bp.flat16"

nm_d_sx: .asciz "dir.stepX"
nm_d_sy: .asciz "dir.stepY"
nm_d_sz: .asciz "dir.stepZ"
nm_d_opp:.asciz "dir.opposite"
nm_d_axis:.asciz "dir.axis"
nm_d_axdir:.asciz "dir.axisdir"
nm_d_2d: .asciz "dir.2d"
nm_d_horiz:.asciz "dir.horizontal"
nm_d_wrap1:.asciz "dir.wrap.stepY(-7)"
nm_d_wrap2:.asciz "dir.wrap.stepZ(8)"
nm_d_wrap3:.asciz "dir.wrap.opposite(-1)"
nm_d_wrap4:.asciz "dir.wrap.opposite(8)"

.section .text
.global selftest1_main
.type selftest1_main, @function
selftest1_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15

# =========================================================================
# NBT tree tests
# =========================================================================
    lea     rdi, [rip + nbt1_good]
    mov     esi, 64
    call    nbt_parse_root
    mov     r12, rax
    test    r12, r12
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm_t_root]
    call    rt_check_eq

    mov     rdi, r12
    call    nbt_type
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + nm_t_root_type]
    call    rt_check_eq

    mov     rdi, r12
    call    nbt_count
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + nm_t_root_count]
    call    rt_check_eq

    mov     rdi, r12
    call    nbt_name
    mov     r13, rax
    mov     rdi, rdx
    mov     esi, 4
    lea     rdx, [rip + nm_t_root_namelen]
    call    rt_check_eq
    mov     rdi, r13
    lea     rsi, [rip + nbt1_nm_root]
    mov     edx, 4
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm_t_root_name]
    call    rt_check_eq

    # child "name" (string)
    mov     rdi, r12
    lea     rsi, [rip + nbt1_nm_name]
    mov     edx, 4
    call    nbt_child
    mov     r13, rax
    test    r13, r13
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm_t_name]
    call    rt_check_eq
    mov     rdi, r13
    call    nbt_type
    mov     edi, eax
    mov     esi, 8
    lea     rdx, [rip + nm_t_name_type]
    call    rt_check_eq
    mov     rdi, r13
    call    nbt_as_bytes
    mov     r14, rax
    mov     r15, rdx
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + nm_t_name_ok]
    call    rt_check_eq
    mov     rdi, r15
    mov     esi, 5
    lea     rdx, [rip + nm_t_name_len]
    call    rt_check_eq
    mov     rdi, r14
    lea     rsi, [rip + nbt1_str_hello]
    mov     edx, 5
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm_t_name_bytes]
    call    rt_check_eq
    mov     rdi, r13
    call    nbt_as_i64
    mov     rdi, rdx
    xor     esi, esi
    lea     rdx, [rip + nm_t_name_as_i64]
    call    rt_check_eq

    # child "num" (int = 42)
    mov     rdi, r12
    lea     rsi, [rip + nbt1_nm_num]
    mov     edx, 3
    call    nbt_child
    mov     r13, rax
    test    r13, r13
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm_t_num]
    call    rt_check_eq
    mov     rdi, r13
    call    nbt_as_i64
    mov     r14, rax
    mov     rdi, rdx
    mov     esi, 1
    lea     rdx, [rip + nm_t_num_ok]
    call    rt_check_eq
    mov     rdi, r14
    mov     esi, 42
    lea     rdx, [rip + nm_t_num_val]
    call    rt_check_eq

    # missing child + cstr lookup
    mov     rdi, r12
    lea     rsi, [rip + nbt1_nm_missing]
    mov     edx, 7
    call    nbt_child
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm_t_missing]
    call    rt_check_eq
    mov     rdi, r12
    lea     rsi, [rip + nbt1_nm_missing]
    call    nbt_child_cstr
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm_t_missing_cstr]
    call    rt_check_eq

    # child "list" (int list [1,2])
    mov     rdi, r12
    lea     rsi, [rip + nbt1_nm_list]
    mov     edx, 4
    call    nbt_child
    mov     r13, rax
    test    r13, r13
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm_t_list]
    call    rt_check_eq
    mov     rdi, r13
    call    nbt_type
    mov     edi, eax
    mov     esi, 9
    lea     rdx, [rip + nm_t_list_type]
    call    rt_check_eq
    mov     rdi, r13
    call    nbt_count
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + nm_t_list_count]
    call    rt_check_eq
    mov     rdi, r13
    call    nbt_list_elem_type
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + nm_t_list_elem]
    call    rt_check_eq

    mov     rdi, r13
    xor     esi, esi
    call    nbt_get_index
    mov     r14, rax
    test    r14, r14
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm_t_list0]
    call    rt_check_eq
    mov     rdi, r14
    call    nbt_as_i64
    mov     rdi, rax
    mov     esi, 1
    lea     rdx, [rip + nm_t_list0_val]
    call    rt_check_eq

    mov     rdi, r13
    mov     esi, 1
    call    nbt_get_index
    mov     r14, rax
    test    r14, r14
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm_t_list1]
    call    rt_check_eq
    mov     rdi, r14
    call    nbt_as_i64
    mov     rdi, rax
    mov     esi, 2
    lea     rdx, [rip + nm_t_list1_val]
    call    rt_check_eq

    mov     rdi, r13
    mov     esi, 2
    call    nbt_get_index
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm_t_list_oob]
    call    rt_check_eq

    # child "sub" -> compound {a:1}
    mov     rdi, r12
    lea     rsi, [rip + nbt1_nm_sub]
    mov     edx, 3
    call    nbt_child
    mov     r13, rax
    test    r13, r13
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm_t_sub]
    call    rt_check_eq
    mov     rdi, r13
    call    nbt_type
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + nm_t_sub_type]
    call    rt_check_eq
    mov     rdi, r13
    call    nbt_count
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm_t_sub_count]
    call    rt_check_eq
    mov     rdi, r13
    lea     rsi, [rip + nbt1_nm_a]
    mov     edx, 1
    call    nbt_child
    mov     r14, rax
    mov     rdi, r14
    mov     esi, 1
    test    r14, r14
    setne   al
    movzx   edi, al
    lea     rdx, [rip + nm_t_sub_a]
    call    rt_check_eq
    mov     rdi, r14
    call    nbt_as_i64
    mov     rdi, rax
    mov     esi, 1
    lea     rdx, [rip + nm_t_sub_a_val]
    call    rt_check_eq

    # nbt_child on an int node must return 0
    mov     rdi, r13            # sub compound
    lea     rsi, [rip + nbt1_nm_a]
    mov     edx, 1
    call    nbt_child
    mov     r13, rax            # a node (int)
    mov     rdi, r13
    lea     rsi, [rip + nbt1_nm_a]
    mov     edx, 1
    call    nbt_child
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm_t_child_on_int]
    call    rt_check_eq

    # nbt1_many: 7 fields -> child array grows 4 -> 8
    lea     rdi, [rip + nbt1_many]
    mov     esi, 40
    call    nbt_parse_root
    mov     r12, rax
    test    r12, r12
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm_t_many]
    call    rt_check_eq
    mov     rdi, r12
    call    nbt_count
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + nm_t_many_count]
    call    rt_check_eq
    mov     rdi, r12
    lea     rsi, [rip + nbt1_nm_a]
    mov     edx, 1
    call    nbt_child
    mov     r13, rax
    mov     rdi, r13
    call    nbt_as_i64
    mov     rdi, rax
    mov     esi, 1
    lea     rdx, [rip + nm_t_many_a]
    call    rt_check_eq
    mov     rdi, r12
    lea     rsi, [rip + nbt1_nm_g]
    mov     edx, 1
    call    nbt_child
    mov     r13, rax
    mov     rdi, r13
    call    nbt_as_i64
    mov     rdi, rax
    mov     esi, 7
    lea     rdx, [rip + nm_t_many_g]
    call    rt_check_eq

    # list of compounds
    lea     rdi, [rip + nbt1_listcomp]
    mov     esi, 31
    call    nbt_parse_root
    mov     r12, rax
    test    r12, r12
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm_t_lc_root]
    call    rt_check_eq
    mov     rdi, r12
    lea     rsi, [rip + nbt1_nm_L]
    mov     edx, 1
    call    nbt_child
    mov     r13, rax
    test    r13, r13
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm_t_lc_L]
    call    rt_check_eq
    mov     rdi, r13
    call    nbt_count
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + nm_t_lc_L_count]
    call    rt_check_eq
    mov     rdi, r13
    call    nbt_list_elem_type
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + nm_t_lc_L_elem]
    call    rt_check_eq
    mov     rdi, r13
    xor     esi, esi
    call    nbt_get_index
    mov     r14, rax
    test    r14, r14
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm_t_lc_0]
    call    rt_check_eq
    mov     rdi, r14
    lea     rsi, [rip + nbt1_nm_x]
    mov     edx, 1
    call    nbt_child
    mov     r15, rax
    mov     rdi, r15
    call    nbt_as_i64
    mov     rdi, rax
    mov     esi, 1
    lea     rdx, [rip + nm_t_lc_0_val]
    call    rt_check_eq
    mov     rdi, r13
    mov     esi, 1
    call    nbt_get_index
    mov     r14, rax
    test    r14, r14
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm_t_lc_1]
    call    rt_check_eq
    mov     rdi, r14
    lea     rsi, [rip + nbt1_nm_x]
    mov     edx, 1
    call    nbt_child
    mov     rdi, rax
    call    nbt_as_i64
    mov     rdi, rax
    mov     esi, 2
    lea     rdx, [rip + nm_t_lc_1_val]
    call    rt_check_eq

    # scalar / array / empty-tag compound
    lea     rdi, [rip + nbt1_scalars]
    mov     esi, 124
    call    nbt_parse_root
    mov     r12, rax
    test    r12, r12
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm_t_sc_root]
    call    rt_check_eq
    mov     rdi, r12
    call    nbt_count
    mov     edi, eax
    mov     esi, 12
    lea     rdx, [rip + nm_t_sc_count]
    call    rt_check_eq

    # signed byte -1
    mov     rdi, r12
    lea     rsi, [rip + nbt1_nm_b]
    mov     edx, 1
    call    nbt_child
    mov     rdi, rax
    call    nbt_as_i64
    mov     rdi, rax
    mov     rsi, -1
    lea     rdx, [rip + nm_t_sc_b]
    call    rt_check_eq

    # signed short -32768
    mov     rdi, r12
    lea     rsi, [rip + nbt1_nm_s]
    mov     edx, 1
    call    nbt_child
    mov     rdi, rax
    call    nbt_as_i64
    mov     rdi, rax
    mov     rsi, -32768
    lea     rdx, [rip + nm_t_sc_s]
    call    rt_check_eq

    # signed int -1
    mov     rdi, r12
    lea     rsi, [rip + nbt1_nm_i]
    mov     edx, 1
    call    nbt_child
    mov     rdi, rax
    call    nbt_as_i64
    mov     rdi, rax
    mov     rsi, -1
    lea     rdx, [rip + nm_t_sc_i]
    call    rt_check_eq

    # long Long.MIN_VALUE
    mov     rdi, r12
    lea     rsi, [rip + nbt1_nm_l]
    mov     edx, 1
    call    nbt_child
    mov     rdi, rax
    call    nbt_as_i64
    mov     rdi, rax
    mov     rsi, 0x8000000000000000
    lea     rdx, [rip + nm_t_sc_l]
    call    rt_check_eq

    # byte array [1,2,255]
    mov     rdi, r12
    lea     rsi, [rip + nbt1_nm_ba]
    mov     edx, 2
    call    nbt_child
    mov     r13, rax
    mov     rdi, r13
    call    nbt_type
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + nm_t_sc_ba]
    call    rt_check_eq
    mov     rdi, r13
    call    nbt_as_array
    mov     r14, rax
    mov     r15, rdx
    mov     rbx, rcx
    mov     rdi, r8
    mov     esi, 1
    lea     rdx, [rip + nm_t_sc_ba_arr]
    call    rt_check_eq
    mov     rdi, r15
    mov     esi, 3
    lea     rdx, [rip + nm_t_sc_ba_len]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + nm_t_sc_ba_sz]
    call    rt_check_eq
    mov     rdi, r14
    lea     rsi, [rip + nbt1_ba_bytes]
    mov     edx, 3
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm_t_sc_ba_bytes]
    call    rt_check_eq

    # int array [1, -1]
    mov     rdi, r12
    lea     rsi, [rip + nbt1_nm_ia]
    mov     edx, 2
    call    nbt_child
    mov     r13, rax
    mov     rdi, r13
    call    nbt_as_array
    mov     r14, rax
    mov     r15, rdx
    mov     rbx, rcx
    mov     rdi, r8
    mov     esi, 1
    lea     rdx, [rip + nm_t_sc_ia_arr]
    call    rt_check_eq
    mov     rdi, r15
    mov     esi, 2
    lea     rdx, [rip + nm_t_sc_ia_len]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 4
    lea     rdx, [rip + nm_t_sc_ia_sz]
    call    rt_check_eq
    mov     rdi, r14
    lea     rsi, [rip + nbt1_ia_bytes]
    mov     edx, 8
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm_t_sc_ia_bytes]
    call    rt_check_eq

    # long array [0x0102030405060708]
    mov     rdi, r12
    lea     rsi, [rip + nbt1_nm_la]
    mov     edx, 2
    call    nbt_child
    mov     r13, rax
    mov     rdi, r13
    call    nbt_as_array
    mov     r14, rax
    mov     r15, rdx
    mov     rbx, rcx
    mov     rdi, r15
    mov     esi, 1
    lea     rdx, [rip + nm_t_sc_la_len]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 8
    lea     rdx, [rip + nm_t_sc_la_sz]
    call    rt_check_eq
    mov     rdi, r14
    lea     rsi, [rip + nbt1_la_bytes]
    mov     edx, 8
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm_t_sc_la_bytes]
    call    rt_check_eq

    # empty string: type 8, len 0, ok=1
    mov     rdi, r12
    lea     rsi, [rip + nbt1_nm_es]
    mov     edx, 2
    call    nbt_child
    mov     r13, rax
    mov     rdi, r13
    call    nbt_type
    mov     edi, eax
    mov     esi, 8
    lea     rdx, [rip + nm_t_sc_es]
    call    rt_check_eq
    mov     rdi, r13
    call    nbt_as_bytes
    mov     r14, rax
    mov     r15, rdx
    mov     rbx, rcx
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + nm_t_sc_es_ok]
    call    rt_check_eq
    mov     rdi, r15
    xor     esi, esi
    lea     rdx, [rip + nm_t_sc_es_len]
    call    rt_check_eq
    # ptr may be 0; we only require len 0 and ok 1
    mov     rdi, r14
    xor     esi, esi
    test    r14, r14
    setz    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm_t_sc_es_len]
    call    rt_check_eq

    # empty list (elem type 0, count 0)
    mov     rdi, r12
    lea     rsi, [rip + nbt1_nm_el]
    mov     edx, 2
    call    nbt_child
    mov     r13, rax
    mov     rdi, r13
    call    nbt_type
    mov     edi, eax
    mov     esi, 9
    lea     rdx, [rip + nm_t_sc_el]
    call    rt_check_eq
    mov     rdi, r13
    call    nbt_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm_t_sc_el_count]
    call    rt_check_eq
    mov     rdi, r13
    call    nbt_list_elem_type
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm_t_sc_el_elem]
    call    rt_check_eq

    # empty compound
    mov     rdi, r12
    lea     rsi, [rip + nbt1_nm_ec]
    mov     edx, 2
    call    nbt_child
    mov     r13, rax
    mov     rdi, r13
    call    nbt_type
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + nm_t_sc_ec]
    call    rt_check_eq
    mov     rdi, r13
    call    nbt_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm_t_sc_ec_count]
    call    rt_check_eq

    # malformed cases
    lea     rdi, [rip + nbt1_good]
    mov     esi, 63
    call    nbt_parse_root
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm_t_trunc]
    call    rt_check_eq

    lea     rdi, [rip + st1_buf]
    lea     rsi, [rip + nbt1_good]
    mov     edx, 64
    call    rt_memcpy
    mov     byte ptr [rip + st1_buf], 0x0F
    lea     rdi, [rip + st1_buf]
    mov     esi, 64
    call    nbt_parse_root
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm_t_badroot]
    call    rt_check_eq

    lea     rdi, [rip + st1_buf]
    lea     rsi, [rip + nbt1_good]
    mov     edx, 64
    call    rt_memcpy
    mov     byte ptr [rip + st1_buf + 64], 0x00
    lea     rdi, [rip + st1_buf]
    mov     esi, 65
    call    nbt_parse_root
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm_t_trailing]
    call    rt_check_eq

    lea     rdi, [rip + nbt1_bad_array]
    mov     esi, 12
    call    nbt_parse_root
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm_t_badarray]
    call    rt_check_eq

    lea     rdi, [rip + s1_nbt_ok]
    call    rt_print_cstr

# =========================================================================
# MCA / Anvil header tests
# =========================================================================
    lea     rdi, [rip + mca_buf]
    xor     esi, esi
    mov     edx, 24576
    call    rt_memset

    # location/timestamp/chunk entries for (0,0)
    lea     rdi, [rip + mca_buf]
    lea     rsi, [rip + mca_loc0]
    mov     edx, 4
    call    rt_memcpy
    lea     rdi, [rip + mca_buf + 4096]
    lea     rsi, [rip + mca_ts0]
    mov     edx, 4
    call    rt_memcpy
    lea     rdi, [rip + mca_buf + 8192]
    lea     rsi, [rip + mca_chunk0]
    mov     edx, 9
    call    rt_memcpy

    # entries for (31,31) -> index 1023, chunk at sector 4
    lea     rdi, [rip + mca_buf + 4092]
    lea     rsi, [rip + mca_loc1023]
    mov     edx, 4
    call    rt_memcpy
    lea     rdi, [rip + mca_buf + 8188]
    lea     rsi, [rip + mca_ts1023]
    mov     edx, 4
    call    rt_memcpy
    lea     rdi, [rip + mca_buf + 16384]
    lea     rsi, [rip + mca_chunk4]
    mov     edx, 7
    call    rt_memcpy

    # sector index tests
    xor     edi, edi
    xor     esi, esi
    call    mca_sector_index
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm_m_idx0]
    call    rt_check_eq

    mov     edi, 31
    mov     esi, 31
    call    mca_sector_index
    mov     edi, eax
    mov     esi, 1023
    lea     rdx, [rip + nm_m_idx31]
    call    rt_check_eq

    mov     edi, -1
    mov     esi, -1
    call    mca_sector_index
    mov     edi, eax
    mov     esi, 1023
    lea     rdx, [rip + nm_m_idxneg]
    call    rt_check_eq

    mov     edi, 32
    mov     esi, 32
    call    mca_sector_index
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm_m_idx32]
    call    rt_check_eq

    mov     edi, 1
    xor     esi, esi
    call    mca_sector_index
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm_m_idx1]
    call    rt_check_eq

    # location entries
    lea     rdi, [rip + mca_buf]
    mov     esi, 24576
    xor     edx, edx
    xor     ecx, ecx
    call    mca_location_entry
    mov     r12, rax
    mov     rdi, rdx
    mov     esi, 1
    lea     rdx, [rip + nm_m_loc0_ok]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 0x202
    lea     rdx, [rip + nm_m_loc0]
    call    rt_check_eq

    lea     rdi, [rip + mca_buf]
    mov     esi, 24576
    mov     edx, 1
    xor     ecx, ecx
    call    mca_location_entry
    mov     rdi, rdx
    xor     esi, esi
    lea     rdx, [rip + nm_m_locmiss]
    call    rt_check_eq

    lea     rdi, [rip + mca_buf]
    mov     esi, 24576
    mov     edx, 31
    mov     ecx, 31
    call    mca_location_entry
    mov     rdi, rax
    mov     esi, 0x401
    lea     rdx, [rip + nm_m_loc31]
    call    rt_check_eq

    lea     rdi, [rip + mca_buf]
    mov     esi, 24576
    mov     edx, -1
    mov     ecx, -1
    call    mca_location_entry
    mov     rdi, rax
    mov     esi, 0x401
    lea     rdx, [rip + nm_m_locneg]
    call    rt_check_eq

    # timestamps
    lea     rdi, [rip + mca_buf]
    mov     esi, 24576
    xor     edx, edx
    xor     ecx, ecx
    call    mca_timestamp
    mov     r12, rax
    mov     rdi, rdx
    mov     esi, 1
    lea     rdx, [rip + nm_m_ts0_ok]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 0x65A1B2C3
    lea     rdx, [rip + nm_m_ts0]
    call    rt_check_eq

    lea     rdi, [rip + mca_buf]
    mov     esi, 24576
    mov     edx, 31
    mov     ecx, 31
    call    mca_timestamp
    mov     rdi, rax
    mov     esi, 7
    lea     rdx, [rip + nm_m_ts31]
    call    rt_check_eq

    # locate chunk (0,0): zlib, payload "TEST"
    lea     rdi, [rip + mca_buf]
    mov     esi, 24576
    xor     edx, edx
    xor     ecx, ecx
    call    mca_locate_chunk
    mov     r12, rax
    mov     r13, rdx
    mov     r14, rcx
    lea     r15, [rip + mca_buf + 8197]
    mov     rdi, r12
    mov     rsi, r15
    lea     rdx, [rip + nm_m_chunk0_ptr]
    call    rt_check_eq
    mov     rdi, r13
    mov     esi, 4
    lea     rdx, [rip + nm_m_chunk0_len]
    call    rt_check_eq
    mov     rdi, r14
    mov     esi, 2
    lea     rdx, [rip + nm_m_chunk0_comp]
    call    rt_check_eq
    mov     rdi, r12
    lea     rsi, [rip + mca_str_TEST]
    mov     edx, 4
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm_m_chunk0_data]
    call    rt_check_eq

    # locate chunk (31,31): uncompressed, payload "AB"
    lea     rdi, [rip + mca_buf]
    mov     esi, 24576
    mov     edx, 31
    mov     ecx, 31
    call    mca_locate_chunk
    mov     r12, rax
    mov     r13, rdx
    mov     r14, rcx
    lea     r15, [rip + mca_buf + 16389]
    mov     rdi, r12
    mov     rsi, r15
    lea     rdx, [rip + nm_m_chunk31_ptr]
    call    rt_check_eq
    mov     rdi, r13
    mov     esi, 2
    lea     rdx, [rip + nm_m_chunk31_len]
    call    rt_check_eq
    mov     rdi, r14
    mov     esi, 3
    lea     rdx, [rip + nm_m_chunk31_comp]
    call    rt_check_eq
    mov     rdi, r12
    lea     rsi, [rip + mca_str_AB]
    mov     edx, 2
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm_m_chunk31_data]
    call    rt_check_eq

    # wrap: (63,63) -> index 1023 -> same chunk as (31,31)
    lea     rdi, [rip + mca_buf]
    mov     esi, 24576
    mov     edx, 63
    mov     ecx, 63
    call    mca_locate_chunk
    mov     rdi, rdx
    mov     esi, 2
    lea     rdx, [rip + nm_m_wrap_len]
    call    rt_check_eq
    lea     rdi, [rip + mca_buf]
    mov     esi, 24576
    mov     edx, 63
    mov     ecx, 63
    call    mca_locate_chunk
    mov     rdi, rax
    lea     rsi, [rip + mca_buf + 16389]
    lea     rdx, [rip + nm_m_wrap_ptr]
    call    rt_check_eq

    # missing chunk (1,0)
    lea     rdi, [rip + mca_buf]
    mov     esi, 24576
    mov     edx, 1
    xor     ecx, ecx
    call    mca_locate_chunk
    mov     r12, rax
    mov     r13, rdx
    mov     rdi, r12
    xor     esi, esi
    lea     rdx, [rip + nm_m_miss_ptr]
    call    rt_check_eq
    mov     rdi, r13
    xor     esi, esi
    lea     rdx, [rip + nm_m_miss_len]
    call    rt_check_eq

    # missing chunk timestamp still reads header table
    lea     rdi, [rip + mca_buf]
    mov     esi, 24576
    mov     edx, 1
    xor     ecx, ecx
    call    mca_timestamp
    mov     r12, rax
    mov     rdi, rdx
    mov     esi, 1
    lea     rdx, [rip + nm_m_missts_ok]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    lea     rdx, [rip + nm_m_missts]
    call    rt_check_eq

    # short header (8191 bytes)
    lea     rdi, [rip + mca_buf]
    mov     esi, 8191
    xor     edx, edx
    xor     ecx, ecx
    call    mca_location_entry
    mov     rdi, rdx
    xor     esi, esi
    lea     rdx, [rip + nm_m_short_loc]
    call    rt_check_eq
    lea     rdi, [rip + mca_buf]
    mov     esi, 8191
    xor     edx, edx
    xor     ecx, ecx
    call    mca_locate_chunk
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm_m_short_chunk]
    call    rt_check_eq
    lea     rdi, [rip + mca_buf]
    mov     esi, 8191
    xor     edx, edx
    xor     ecx, ecx
    call    mca_timestamp
    mov     rdi, rdx
    xor     esi, esi
    lea     rdx, [rip + nm_m_tshort_ok]
    call    rt_check_eq

    # location pointing beyond file (index 2 = chunk (2,0))
    lea     rdi, [rip + mca_buf + 8]
    lea     rsi, [rip + mca_bad_loc2]
    mov     edx, 4
    call    rt_memcpy
    lea     rdi, [rip + mca_buf]
    mov     esi, 24576
    mov     edx, 2
    xor     ecx, ecx
    call    mca_location_entry
    mov     rdi, rdx
    xor     esi, esi
    lea     rdx, [rip + nm_m_oob_loc]
    call    rt_check_eq
    lea     rdi, [rip + mca_buf]
    mov     esi, 24576
    mov     edx, 2
    xor     ecx, ecx
    call    mca_locate_chunk
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm_m_oob_chunk]
    call    rt_check_eq
    # location in header sector (index 3)
    lea     rdi, [rip + mca_buf + 12]
    lea     rsi, [rip + mca_bad_loc3]
    mov     edx, 4
    call    rt_memcpy
    lea     rdi, [rip + mca_buf]
    mov     esi, 24576
    mov     edx, 3
    xor     ecx, ecx
    call    mca_location_entry
    mov     rdi, rdx
    xor     esi, esi
    lea     rdx, [rip + nm_m_hdrsec_loc]
    call    rt_check_eq

    # corrupt chunk0 length (0xFFFFFFFF)
    lea     rdi, [rip + mca_buf + 8192]
    lea     rsi, [rip + mca_len_ff]
    mov     edx, 4
    call    rt_memcpy
    lea     rdi, [rip + mca_buf]
    mov     esi, 24576
    xor     edx, edx
    xor     ecx, ecx
    call    mca_locate_chunk
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm_m_badlen_ptr]
    call    rt_check_eq
    lea     rdi, [rip + mca_buf + 8192]
    lea     rsi, [rip + mca_len5]
    mov     edx, 4
    call    rt_memcpy

    # corrupt compression 9
    mov     byte ptr [rip + mca_buf + 8196], 9
    lea     rdi, [rip + mca_buf]
    mov     esi, 24576
    xor     edx, edx
    xor     ecx, ecx
    call    mca_locate_chunk
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm_m_badcomp_ptr]
    call    rt_check_eq
    mov     byte ptr [rip + mca_buf + 8196], 2

    # chunk at (31,31): length 4093 exceeds count=1 sector capacity 4092
    lea     rdi, [rip + mca_buf + 16384]
    lea     rsi, [rip + mca_len_4093]
    mov     edx, 4
    call    rt_memcpy
    lea     rdi, [rip + mca_buf]
    mov     esi, 24576
    mov     edx, 31
    mov     ecx, 31
    call    mca_locate_chunk
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm_m_overcap_ptr]
    call    rt_check_eq
    lea     rdi, [rip + mca_buf + 16384]
    lea     rsi, [rip + mca_len3]
    mov     edx, 4
    call    rt_memcpy

    lea     rdi, [rip + s1_mca_ok]
    call    rt_print_cstr

# =========================================================================
# BlockPos / Direction tests
# =========================================================================
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    call    blockpos_as_long
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm_b_zero]
    call    rt_check_eq

    mov     edi, 1
    mov     esi, 2
    mov     edx, 3
    call    blockpos_as_long
    mov     r12, rax
    mov     rdi, r12
    mov     rsi, 0x4000003002
    lea     rdx, [rip + nm_b_123]
    call    rt_check_eq
    mov     rdi, r12
    call    blockpos_get_x
    mov     rdi, rax
    mov     esi, 1
    lea     rdx, [rip + nm_b_x]
    call    rt_check_eq
    mov     rdi, r12
    call    blockpos_get_y
    mov     rdi, rax
    mov     esi, 2
    lea     rdx, [rip + nm_b_y]
    call    rt_check_eq
    mov     rdi, r12
    call    blockpos_get_z
    mov     rdi, rax
    mov     esi, 3
    lea     rdx, [rip + nm_b_z]
    call    rt_check_eq

    mov     edi, -1
    mov     esi, -1
    mov     edx, -1
    call    blockpos_as_long
    mov     rdi, rax
    mov     rsi, -1
    lea     rdx, [rip + nm_b_neg]
    call    rt_check_eq

    mov     edi, -12345
    mov     esi, -2048
    mov     edx, -67890
    call    blockpos_as_long
    mov     r12, rax
    mov     rdi, r12
    call    blockpos_get_x
    mov     rdi, rax
    mov     rsi, -12345
    lea     rdx, [rip + nm_b_negx]
    call    rt_check_eq
    mov     rdi, r12
    call    blockpos_get_y
    mov     rdi, rax
    mov     rsi, -2048
    lea     rdx, [rip + nm_b_negy]
    call    rt_check_eq
    mov     rdi, r12
    call    blockpos_get_z
    mov     rdi, rax
    mov     rsi, -67890
    lea     rdx, [rip + nm_b_negz]
    call    rt_check_eq

    mov     edi, -33554432
    mov     esi, 2047
    mov     edx, 33554431
    call    blockpos_as_long
    mov     r12, rax
    mov     rdi, r12
    call    blockpos_get_x
    mov     rdi, rax
    mov     rsi, -33554432
    lea     rdx, [rip + nm_b_minx]
    call    rt_check_eq
    mov     rdi, r12
    call    blockpos_get_y
    mov     rdi, rax
    mov     esi, 2047
    lea     rdx, [rip + nm_b_maxy]
    call    rt_check_eq

    # offset: (10,20,30) + (-5,7,-40) = (5,27,-10)
    mov     edi, 10
    mov     esi, 20
    mov     edx, 30
    call    blockpos_as_long
    mov     rdi, rax
    mov     esi, -5
    mov     edx, 7
    mov     ecx, -40
    call    blockpos_offset
    mov     r12, rax
    mov     rdi, r12
    call    blockpos_get_x
    mov     rdi, rax
    mov     esi, 5
    lea     rdx, [rip + nm_b_offx]
    call    rt_check_eq
    mov     rdi, r12
    call    blockpos_get_y
    mov     rdi, rax
    mov     esi, 27
    lea     rdx, [rip + nm_b_offy]
    call    rt_check_eq
    mov     rdi, r12
    call    blockpos_get_z
    mov     rdi, rax
    mov     rsi, -10
    lea     rdx, [rip + nm_b_offz]
    call    rt_check_eq
    mov     edi, 5
    mov     esi, 27
    mov     edx, -10
    call    blockpos_as_long
    mov     rdi, r12
    mov     rsi, rax
    lea     rdx, [rip + nm_b_offpack]
    call    rt_check_eq

    # flat index clears low 4 bits: (1,2,3) -> (1,0,3)
    mov     edi, 1
    mov     esi, 2
    mov     edx, 3
    call    blockpos_as_long
    mov     rdi, rax
    call    blockpos_get_flat_index
    mov     r14, rax
    mov     edi, 1
    xor     esi, esi
    mov     edx, 3
    call    blockpos_as_long
    mov     rdi, r14
    mov     rsi, rax
    lea     rdx, [rip + nm_b_flat]
    call    rt_check_eq
    mov     edi, 1
    mov     esi, 17
    mov     edx, 3
    call    blockpos_as_long
    mov     rdi, rax
    call    blockpos_get_flat_index
    mov     r14, rax
    mov     edi, 1
    mov     esi, 16
    mov     edx, 3
    call    blockpos_as_long
    mov     rdi, r14
    mov     rsi, rax
    lea     rdx, [rip + nm_b_flat16]
    call    rt_check_eq

    # Direction tables for ids 0..5
    xor     r12d, r12d
.Ld1_loop:
    mov     edi, r12d
    call    direction_step_x
    lea     rbx, [rip + d1_step_x]
    movsx   r13d, byte ptr [rbx + r12]
    movsxd  rdi, eax
    movsxd  rsi, r13d
    lea     rdx, [rip + nm_d_sx]
    call    rt_check_eq

    mov     edi, r12d
    call    direction_step_y
    lea     rbx, [rip + d1_step_y]
    movsx   r13d, byte ptr [rbx + r12]
    movsxd  rdi, eax
    movsxd  rsi, r13d
    lea     rdx, [rip + nm_d_sy]
    call    rt_check_eq

    mov     edi, r12d
    call    direction_step_z
    lea     rbx, [rip + d1_step_z]
    movsx   r13d, byte ptr [rbx + r12]
    movsxd  rdi, eax
    movsxd  rsi, r13d
    lea     rdx, [rip + nm_d_sz]
    call    rt_check_eq

    mov     edi, r12d
    call    direction_opposite
    lea     rbx, [rip + d1_opp]
    movzx   r13d, byte ptr [rbx + r12]
    mov     edi, eax
    mov     esi, r13d
    lea     rdx, [rip + nm_d_opp]
    call    rt_check_eq

    mov     edi, r12d
    call    direction_get_axis
    lea     rbx, [rip + d1_axis]
    movzx   r13d, byte ptr [rbx + r12]
    mov     edi, eax
    mov     esi, r13d
    lea     rdx, [rip + nm_d_axis]
    call    rt_check_eq

    mov     edi, r12d
    call    direction_get_axis_direction
    lea     rbx, [rip + d1_axdir]
    movsx   r13d, byte ptr [rbx + r12]
    movsxd  rdi, eax
    movsxd  rsi, r13d
    lea     rdx, [rip + nm_d_axdir]
    call    rt_check_eq

    mov     edi, r12d
    call    direction_get_2d_data
    lea     rbx, [rip + d1_2d]
    mov     r13d, dword ptr [rbx + r12 * 4]
    movsxd  rdi, eax
    movsxd  rsi, r13d
    lea     rdx, [rip + nm_d_2d]
    call    rt_check_eq

    mov     edi, r12d
    call    direction_is_horizontal
    lea     rbx, [rip + d1_horiz]
    movzx   r13d, byte ptr [rbx + r12]
    mov     edi, eax
    mov     esi, r13d
    lea     rdx, [rip + nm_d_horiz]
    call    rt_check_eq

    inc     r12d
    cmp     r12d, 6
    jb      .Ld1_loop

    # Direction wrap, matches Mth.abs(data % 6)
    mov     edi, -7
    call    direction_step_y          # -7 % 6 = -1 -> abs 1 -> UP -> +1
    movsxd  rdi, eax
    mov     esi, 1
    lea     rdx, [rip + nm_d_wrap1]
    call    rt_check_eq

    mov     edi, 8
    call    direction_step_z          # 8 % 6 = 2 -> NORTH -> -1
    movsxd  rdi, eax
    mov     rsi, -1
    lea     rdx, [rip + nm_d_wrap2]
    call    rt_check_eq

    mov     edi, -1
    call    direction_opposite        # abs(-1 % 6)=1 -> opposite 0
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm_d_wrap3]
    call    rt_check_eq

    mov     edi, 8
    call    direction_opposite        # id 2 -> opposite 3
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + nm_d_wrap4]
    call    rt_check_eq

    lea     rdi, [rip + s1_world_ok]
    call    rt_print_cstr

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
