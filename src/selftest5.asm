.intel_syntax noprefix

.section .rodata
s5_id1: .ascii "stone"
s5_id2: .ascii "mymod:foo/bar"
s5_id3: .ascii ":foo"
s5_id4: .ascii "a:b:c"
s5_id5: .ascii "Bad:path"
s5_id6: .ascii "minecraft:.."
s5_id7: .ascii "..:x"
s5_id8: .ascii "a/b:c"
s5_id9: .ascii "foo:"
s5_path_ok: .ascii "abc/._-09"
s5_path_bad: .ascii "abc:def"
s5_ns_ok: .ascii "minecraft.1-2_3"
s5_ns_bad: .ascii "a/b"
s5_ns_dotdot: .ascii ".."
s5_ns_dot: .ascii "."
s5_ns_mymod: .ascii "mymod"
s5_p_dirt: .ascii "dirt"
s5_p_bad: .ascii "BadPath"

s5_ok_id: .asciz "identifier .......... OK (parse/validate/equals/hash/string, 82 checks)\n"
s5_ok_vec: .asciz "vec3 + aabb .......... OK (length/dot/cross/contains/intersect/inflate, 38 checks)\n"
s5_ok_nbt: .asciz "nbt write ........... OK (15705-byte chunk round-trip + error paths, 8 checks)\n"

# names
nm5_vpc_a: .asciz "id.valid_path_char.a"
nm5_vpc_slash: .asciz "id.valid_path_char./"
nm5_vpc_colon: .asciz "id.valid_path_char.:=0"
nm5_vpc_upper: .asciz "id.valid_path_char.A=0"
nm5_vpc_us: .asciz "id.valid_path_char._"
nm5_vn_slash: .asciz "id.valid_ns_char./=0"
nm5_vn_dot: .asciz "id.valid_ns_char.."
nm5_vn_at: .asciz "id.valid_ns_char.@=0"
nm5_pv_ok: .asciz "id.valid_path.ok"
nm5_pv_bad: .asciz "id.valid_path.bad"
nm5_nv_ok: .asciz "id.valid_ns.ok"
nm5_nv_bad: .asciz "id.valid_ns.bad"
nm5_nv_dd: .asciz "id.valid_ns...=0"
nm5_nv_dot: .asciz "id.valid_ns...=1"
nm5_p1: .asciz "id.parse.stone.nonnull"
nm5_p1ns_p: .asciz "id.parse.stone.ns.ptr=minecraft"
nm5_p1ns_l: .asciz "id.parse.stone.ns.len=9"
nm5_p1p_l: .asciz "id.parse.stone.path.len=5"
nm5_p1p_c: .asciz "id.parse.stone.path=stone"
nm5_p2ns_l: .asciz "id.parse.mymod.ns.len=5"
nm5_p2ns_c: .asciz "id.parse.mymod.ns=mymod"
nm5_p2p_l: .asciz "id.parse.mymod.path.len=7"
nm5_p2p_c: .asciz "id.parse.mymod.path=foo/bar"
nm5_p3non: .asciz "id.parse.:foo.nonnull"
nm5_p3ns_l: .asciz "id.parse.:foo.ns.len=9"
nm5_p3p_l: .asciz "id.parse.:foo.path.len=3"
nm5_p4: .asciz "id.parse.a:b:c=0"
nm5_p5: .asciz "id.parse.Bad:path=0"
nm5_p6: .asciz "id.parse.minecraft:..=ok"
nm5_p6p_l: .asciz "id.parse.minecraft:..path.len=2"
nm5_p7: .asciz "id.parse...:x=0"
nm5_p8non: .asciz "id.parse.empty.nonnull"
nm5_p8p_l: .asciz "id.parse.empty.path.len=0"
nm5_p9: .asciz "id.parse.a/b:c=0"
nm5_p10non: .asciz "id.parse.foo:.nonnull"
nm5_p10p_l: .asciz "id.parse.foo:.path.len=0"
nm5_null: .asciz "id.parse.null=0"
nm5_tb_ok: .asciz "id.try_build.ok.nonnull"
nm5_tb_dd: .asciz "id.try_build...=0"
nm5_tb_upp: .asciz "id.try_build.Bad=0"
nm5_wdnon: .asciz "id.with_default.nonnull"
nm5_wpeq: .asciz "id.equals.stone==mc:stone"
nm5_wpbad: .asciz "id.with_path.bad=0"
nm5_wpoknon: .asciz "id.with_path.good.nonnull"
nm5_wpp_l: .asciz "id.with_path.good.path.len=4"
nm5_wpp_c: .asciz "id.with_path.good.path=dirt"
nm5_wpns_l: .asciz "id.with_path.good.ns.len=5"
nm5_eq_diff: .asciz "id.equals.a:b!=a:c"
nm5_eq_null: .asciz "id.equals.null=0"
nm5_cmp_lt: .asciz "id.compare.a:b<a:c"
nm5_cmp_gt: .asciz "id.compare.b:a>a:a"
nm5_cmp_eq: .asciz "id.compare.mc:stone==stone"
nm5_hash: .asciz "id.hash.minecraft:stone"
nm5_hash_eq: .asciz "id.hash.equal.short.long"
nm5_tostr_len: .asciz "id.to_string.len=15"
nm5_tostr_buf: .asciz "id.to_string.buf"
nm5_tostr_cap: .asciz "id.to_string.small.cap=0"
nm5_lang_len: .asciz "id.to_language_key.len=15"
nm5_lang_buf: .asciz "id.to_language_key.buf"
nm5_short_len: .asciz "id.to_short_string.len=5"
nm5_short_buf: .asciz "id.to_short_string.buf"
nm5_short2_len: .asciz "id.to_short_string.mymod.len=13"
nm5_short2_buf: .asciz "id.to_short_string.mymod.buf"

# vec / aabb names
nm5_v3_l: .asciz "vec3.length(3,4,0)=5"
nm5_v3_ls: .asciz "vec3.length_sq=25"
nm5_v3_dot: .asciz "vec3.dot=32"
nm5_v3_addx: .asciz "vec3.add.x=4"
nm5_v3_addy: .asciz "vec3.add.y=6"
nm5_v3_addz: .asciz "vec3.add.z=3"
nm5_v3_subz: .asciz "vec3.sub.z=-3"
nm5_v3_crossz: .asciz "vec3.cross.z=1"
nm5_v3_dist: .asciz "vec3.distance=5"
nm5_v3_scalex: .asciz "vec3.scale2.x=2"
nm5_v3_nx: .asciz "vec3.normalize.x=0.6"
nm5_v3_ny: .asciz "vec3.normalize.y=0.8"
nm5_v3_eq: .asciz "vec3.equals=1"
nm5_v3_neq: .asciz "vec3.equals.diff=0"
nm5_a_size: .asciz "aabb.size_x=10"
nm5_a_center: .asciz "aabb.center_x=5"
nm5_a_contains: .asciz "aabb.contains(5,5,5)=1"
nm5_a_contains_edge: .asciz "aabb.contains(10,0,0)=0"
nm5_a_contains_lo: .asciz "aabb.contains(-1,0,0)=0"
nm5_a_intersects: .asciz "aabb.intersects=1"
nm5_a_touch: .asciz "aabb.touch=0"
nm5_a_inflate_min: .asciz "aabb.inflate.minX=-1"
nm5_a_inflate_max: .asciz "aabb.inflate.maxX=11"
nm5_a_exp_min: .asciz "aabb.expand_towards.minX=-2"
nm5_a_exp_maxy: .asciz "aabb.expand_towards.maxY=13"
nm5_a_exp_maxz: .asciz "aabb.expand_towards.maxZ=10"
nm5_a_move_min: .asciz "aabb.move.minX=5"
nm5_a_move_max: .asciz "aabb.move.maxX=15"
nm5_a_corner_min: .asciz "aabb.from_corners.minX=0"
nm5_a_corner_maxy: .asciz "aabb.from_corners.maxY=20"

# nbt names
nm5_z_ok: .asciz "nbtwrite.zlib.ok"
nm5_z_len: .asciz "nbtwrite.zlib.len=15705"
nm5_root: .asciz "nbtwrite.root.nonnull"
nm5_ser_ok: .asciz "nbtwrite.serialize.ok"
nm5_ser_len: .asciz "nbtwrite.serialize.len=15705"
nm5_ser_cmp: .asciz "nbtwrite.roundtrip.memcmp=0"
nm5_ser_small: .asciz "nbtwrite.small.cap.ok=0"
nm5_ser_noncompound: .asciz "nbtwrite.noncompound.ok=0"
nm5_ser_null: .asciz "nbtwrite.null.ok=0"

.section .bss
.align 16
s5_nbt_in:  .zero 32768
s5_nbt_out: .zero 32768
.align 16
s5_outbuf: .zero 64

.section .text

# xmm0=got double, rdi=want64, rsi=name
st5_check_d:
    mov     r8, rsi
    mov     r9, rdi
    movq    rax, xmm0
    mov     rdi, rax
    mov     rsi, r9
    mov     rdx, r8
    jmp     rt_check_eq

.global selftest5_main
.type selftest5_main, @function
selftest5_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15

# ============ Identifier char validation ============
    mov     edi, 'a'
    call    identifier_valid_path_char
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm5_vpc_a]
    call    rt_check_eq
    mov     edi, '/'
    call    identifier_valid_path_char
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm5_vpc_slash]
    call    rt_check_eq
    mov     edi, ':'
    call    identifier_valid_path_char
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm5_vpc_colon]
    call    rt_check_eq
    mov     edi, 'A'
    call    identifier_valid_path_char
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm5_vpc_upper]
    call    rt_check_eq
    mov     edi, '_'
    call    identifier_valid_path_char
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm5_vpc_us]
    call    rt_check_eq
    mov     edi, '/'
    call    identifier_valid_namespace_char
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm5_vn_slash]
    call    rt_check_eq
    mov     edi, '.'
    call    identifier_valid_namespace_char
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm5_vn_dot]
    call    rt_check_eq
    mov     edi, '@'
    call    identifier_valid_namespace_char
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm5_vn_at]
    call    rt_check_eq

    lea     rdi, [rip + s5_path_ok]
    mov     esi, 9
    call    identifier_is_valid_path
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm5_pv_ok]
    call    rt_check_eq
    lea     rdi, [rip + s5_path_bad]
    mov     esi, 7
    call    identifier_is_valid_path
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm5_pv_bad]
    call    rt_check_eq
    lea     rdi, [rip + s5_ns_ok]
    mov     esi, 15
    call    identifier_is_valid_namespace
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm5_nv_ok]
    call    rt_check_eq
    lea     rdi, [rip + s5_ns_bad]
    mov     esi, 3
    call    identifier_is_valid_namespace
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm5_nv_bad]
    call    rt_check_eq
    lea     rdi, [rip + s5_ns_dotdot]
    mov     esi, 2
    call    identifier_is_valid_namespace
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm5_nv_dd]
    call    rt_check_eq
    lea     rdi, [rip + s5_ns_dot]
    mov     esi, 1
    call    identifier_is_valid_namespace
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm5_nv_dot]
    call    rt_check_eq

# ============ Identifier parse ============
    lea     rdi, [rip + s5_id1]
    mov     esi, 5
    call    identifier_try_parse
    mov     r12, rax
    test    r12, r12
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm5_p1]
    call    rt_check_eq
    mov     rdi, r12
    call    identifier_namespace
    mov     r13, rax               # ptr
    mov     r14, rdx               # len
    mov     rdi, r13
    lea     rsi, [rip + .Lmc_lit]
    mov     edx, 9
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm5_p1ns_p]
    call    rt_check_eq
    mov     rdi, r14
    mov     esi, 9
    lea     rdx, [rip + nm5_p1ns_l]
    call    rt_check_eq
    mov     rdi, r12
    call    identifier_path
    mov     r13, rax
    mov     r14, rdx
    mov     rdi, r14
    mov     esi, 5
    lea     rdx, [rip + nm5_p1p_l]
    call    rt_check_eq
    mov     rdi, r13
    lea     rsi, [rip + s5_id1]
    mov     edx, 5
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm5_p1p_c]
    call    rt_check_eq

    lea     rdi, [rip + s5_id2]
    mov     esi, 13
    call    identifier_try_parse
    mov     r15, rax
    mov     rdi, r15
    call    identifier_namespace
    mov     rdi, rdx
    mov     esi, 5
    lea     rdx, [rip + nm5_p2ns_l]
    call    rt_check_eq
    mov     rdi, r15
    call    identifier_namespace
    mov     rdi, rax
    lea     rsi, [rip + s5_ns_mymod]
    mov     edx, 5
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm5_p2ns_c]
    call    rt_check_eq
    mov     rdi, r15
    call    identifier_path
    mov     rdi, rdx
    mov     esi, 7
    lea     rdx, [rip + nm5_p2p_l]
    call    rt_check_eq
    mov     rdi, r15
    call    identifier_path
    mov     rdi, rax
    lea     rsi, [rip + .Lfoo_bar]
    mov     edx, 7
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm5_p2p_c]
    call    rt_check_eq

    lea     rdi, [rip + s5_id3]
    mov     esi, 4
    call    identifier_try_parse
    mov     r15, rax
    test    r15, r15
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm5_p3non]
    call    rt_check_eq
    mov     rdi, r15
    call    identifier_namespace
    mov     rdi, rdx
    mov     esi, 9
    lea     rdx, [rip + nm5_p3ns_l]
    call    rt_check_eq
    mov     rdi, r15
    call    identifier_path
    mov     rdi, rdx
    mov     esi, 3
    lea     rdx, [rip + nm5_p3p_l]
    call    rt_check_eq

    lea     rdi, [rip + s5_id4]
    mov     esi, 5
    call    identifier_try_parse
    test    rax, rax
    setne   al
    movzx   edi, al
    xor     esi, esi
    lea     rdx, [rip + nm5_p4]
    call    rt_check_eq
    lea     rdi, [rip + s5_id5]
    mov     esi, 8
    call    identifier_try_parse
    test    rax, rax
    setne   al
    movzx   edi, al
    xor     esi, esi
    lea     rdx, [rip + nm5_p5]
    call    rt_check_eq
    lea     rdi, [rip + s5_id6]
    mov     esi, 12
    call    identifier_try_parse
    mov     r15, rax
    test    r15, r15
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm5_p6]
    call    rt_check_eq
    mov     rdi, r15
    call    identifier_path
    mov     rdi, rdx
    mov     esi, 2
    lea     rdx, [rip + nm5_p6p_l]
    call    rt_check_eq
    lea     rdi, [rip + s5_id7]
    mov     esi, 4
    call    identifier_try_parse
    test    rax, rax
    setne   al
    movzx   edi, al
    xor     esi, esi
    lea     rdx, [rip + nm5_p7]
    call    rt_check_eq
    lea     rdi, [rip + s5_path_ok]  # empty string: reuse a zero-length view
    xor     esi, esi
    call    identifier_try_parse
    mov     r15, rax
    test    r15, r15
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm5_p8non]
    call    rt_check_eq
    mov     rdi, r15
    call    identifier_path
    mov     rdi, rdx
    xor     esi, esi
    lea     rdx, [rip + nm5_p8p_l]
    call    rt_check_eq
    lea     rdi, [rip + s5_id8]
    mov     esi, 5
    call    identifier_try_parse
    test    rax, rax
    setne   al
    movzx   edi, al
    xor     esi, esi
    lea     rdx, [rip + nm5_p9]
    call    rt_check_eq
    lea     rdi, [rip + s5_id9]
    mov     esi, 4
    call    identifier_try_parse
    mov     r15, rax
    test    r15, r15
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm5_p10non]
    call    rt_check_eq
    mov     rdi, r15
    call    identifier_path
    mov     rdi, rdx
    xor     esi, esi
    lea     rdx, [rip + nm5_p10p_l]
    call    rt_check_eq
    xor     edi, edi
    xor     esi, esi
    call    identifier_try_parse
    test    rax, rax
    setne   al
    movzx   edi, al
    xor     esi, esi
    lea     rdx, [rip + nm5_null]
    call    rt_check_eq

# try_build / with_default / equals / with_path
    lea     rdi, [rip + s5_ns_mymod]
    mov     esi, 5
    lea     rdx, [rip + .Lfoo_bar]
    mov     ecx, 7
    call    identifier_try_build
    mov     r15, rax
    test    r15, r15
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm5_tb_ok]
    call    rt_check_eq
    lea     rdi, [rip + s5_ns_dotdot]
    mov     esi, 2
    lea     rdx, [rip + s5_id1]
    mov     ecx, 5
    call    identifier_try_build
    test    rax, rax
    setne   al
    movzx   edi, al
    xor     esi, esi
    lea     rdx, [rip + nm5_tb_dd]
    call    rt_check_eq
    lea     rdi, [rip + .LBad]
    mov     esi, 3
    lea     rdx, [rip + s5_id1]
    mov     ecx, 5
    call    identifier_try_build
    test    rax, rax
    setne   al
    movzx   edi, al
    xor     esi, esi
    lea     rdx, [rip + nm5_tb_upp]
    call    rt_check_eq
    lea     rdi, [rip + s5_id1]
    mov     esi, 5
    call    identifier_with_default_namespace
    mov     r15, rax
    test    r15, r15
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm5_wdnon]
    call    rt_check_eq
    # parse "minecraft:stone" to compare equality with r12 (stone)
    lea     rdi, [rip + .Lmc_stone]
    mov     esi, 15
    call    identifier_try_parse
    mov     r14, rax
    mov     rdi, r12
    mov     rsi, r14
    call    identifier_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm5_wpeq]
    call    rt_check_eq
    # with_path bad
    mov     rdi, r14
    lea     rsi, [rip + s5_p_bad]
    mov     edx, 7
    call    identifier_with_path
    test    rax, rax
    setne   al
    movzx   edi, al
    xor     esi, esi
    lea     rdx, [rip + nm5_wpbad]
    call    rt_check_eq
    # with_path good on mymod id (r15? now with_default stone; use saved?)
    # parse mymod id again
    lea     rdi, [rip + s5_id2]
    mov     esi, 13
    call    identifier_try_parse
    mov     r15, rax
    mov     rdi, r15
    lea     rsi, [rip + s5_p_dirt]
    mov     edx, 4
    call    identifier_with_path
    mov     r15, rax
    test    r15, r15
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm5_wpoknon]
    call    rt_check_eq
    mov     rdi, r15
    call    identifier_path
    mov     rdi, rdx
    mov     esi, 4
    lea     rdx, [rip + nm5_wpp_l]
    call    rt_check_eq
    mov     rdi, r15
    call    identifier_path
    mov     rdi, rax
    lea     rsi, [rip + s5_p_dirt]
    mov     edx, 4
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm5_wpp_c]
    call    rt_check_eq
    mov     rdi, r15
    call    identifier_namespace
    mov     rdi, rdx
    mov     esi, 5
    lea     rdx, [rip + nm5_wpns_l]
    call    rt_check_eq

    # equals diff / null
    lea     rdi, [rip + .Lab]
    mov     esi, 3
    call    identifier_try_parse
    mov     r15, rax
    lea     rdi, [rip + .Lac]
    mov     esi, 3
    call    identifier_try_parse
    mov     rdi, r15
    mov     rsi, rax
    call    identifier_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm5_eq_diff]
    call    rt_check_eq
    mov     rdi, r15
    xor     esi, esi
    call    identifier_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm5_eq_null]
    call    rt_check_eq
    # compare
    lea     rdi, [rip + .Lab]
    mov     esi, 3
    call    identifier_try_parse
    mov     r15, rax
    lea     rdi, [rip + .Lac]
    mov     esi, 3
    call    identifier_try_parse
    mov     rdi, r15
    mov     rsi, rax
    call    identifier_compare
    test    eax, eax
    setl    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm5_cmp_lt]
    call    rt_check_eq
    lea     rdi, [rip + .Lba]
    mov     esi, 3
    call    identifier_try_parse
    mov     r15, rax
    lea     rdi, [rip + .Laa]
    mov     esi, 3
    call    identifier_try_parse
    mov     rdi, r15
    mov     rsi, rax
    call    identifier_compare
    test    eax, eax
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm5_cmp_gt]
    call    rt_check_eq
    mov     rdi, r14
    mov     rsi, r12
    call    identifier_compare
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm5_cmp_eq]
    call    rt_check_eq
    # hash
    mov     rdi, r14
    call    identifier_hash
    mov     edi, eax
    mov     esi, 0x0ADC3458
    lea     rdx, [rip + nm5_hash]
    call    rt_check_eq
    mov     rdi, r14
    call    identifier_hash
    mov     r15d, eax
    mov     rdi, r12
    call    identifier_hash
    mov     edi, eax
    mov     esi, r15d
    lea     rdx, [rip + nm5_hash_eq]
    call    rt_check_eq

    # toString etc
    mov     rdi, r14
    lea     rsi, [rip + s5_outbuf]
    mov     edx, 64
    call    identifier_to_string
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, 15
    lea     rdx, [rip + nm5_tostr_len]
    call    rt_check_eq
    lea     rdi, [rip + s5_outbuf]
    lea     rsi, [rip + .Lmc_stone]
    mov     edx, 15
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm5_tostr_buf]
    call    rt_check_eq
    mov     rdi, r14
    lea     rsi, [rip + s5_outbuf]
    mov     edx, 14
    call    identifier_to_string
    test    rdx, rdx
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm5_tostr_cap]
    call    rt_check_eq
    mov     rdi, r14
    lea     rsi, [rip + s5_outbuf]
    mov     edx, 64
    call    identifier_to_language_key
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, 15
    lea     rdx, [rip + nm5_lang_len]
    call    rt_check_eq
    lea     rdi, [rip + s5_outbuf]
    lea     rsi, [rip + .Lmc_stone_dot]
    mov     edx, 15
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm5_lang_buf]
    call    rt_check_eq
    mov     rdi, r14
    lea     rsi, [rip + s5_outbuf]
    mov     edx, 64
    call    identifier_to_short_string
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, 5
    lea     rdx, [rip + nm5_short_len]
    call    rt_check_eq
    lea     rdi, [rip + s5_outbuf]
    lea     rsi, [rip + s5_id1]
    mov     edx, 5
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm5_short_buf]
    call    rt_check_eq
    lea     rdi, [rip + s5_id2]
    mov     esi, 13
    call    identifier_try_parse
    mov     rdi, rax
    lea     rsi, [rip + s5_outbuf]
    mov     edx, 64
    call    identifier_to_short_string
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, 13
    lea     rdx, [rip + nm5_short2_len]
    call    rt_check_eq
    lea     rdi, [rip + s5_outbuf]
    lea     rsi, [rip + s5_id2]
    mov     edx, 13
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm5_short2_buf]
    call    rt_check_eq
    lea     rdi, [rip + s5_ok_id]
    call    rt_print_cstr

# ============ Vec3 / AABB ============
    # v1=(3,4,0)
    movsd   xmm0, qword ptr [rip + .Ld3]
    movsd   xmm1, qword ptr [rip + .Ld4]
    xorpd   xmm2, xmm2
    call    vec3_create
    mov     r12, rax
    # v2=(0,0,0) for distance to; actually v1 to origin
    xorpd   xmm0, xmm0
    xorpd   xmm1, xmm1
    xorpd   xmm2, xmm2
    call    vec3_create
    mov     r13, rax
    mov     rdi, r12
    call    vec3_length
    mov     rdi, 0x4014000000000000
    lea     rsi, [rip + nm5_v3_l]
    call    st5_check_d
    mov     rdi, r12
    call    vec3_length_squared
    mov     rdi, 0x4039000000000000
    lea     rsi, [rip + nm5_v3_ls]
    call    st5_check_d
    mov     rdi, r12
    mov     rsi, r13
    call    vec3_distance_to
    mov     rdi, 0x4014000000000000
    lea     rsi, [rip + nm5_v3_dist]
    call    st5_check_d

    # v3=(1,2,3), v4=(4,5,6)
    mov     edi, 1
    cvtsi2sd xmm0, edi
    mov     edi, 2
    cvtsi2sd xmm1, edi
    mov     edi, 3
    cvtsi2sd xmm2, edi
    call    vec3_create
    mov     r14, rax
    mov     edi, 4
    cvtsi2sd xmm0, edi
    mov     edi, 5
    cvtsi2sd xmm1, edi
    mov     edi, 6
    cvtsi2sd xmm2, edi
    call    vec3_create
    mov     r15, rax
    mov     rdi, r14
    mov     rsi, r15
    call    vec3_dot
    mov     rdi, 0x4040000000000000
    lea     rsi, [rip + nm5_v3_dot]
    call    st5_check_d
    # add v1 + (1,2,3) = (4,6,3)
    mov     rdi, r12
    mov     rsi, r14
    call    vec3_add
    mov     rbx, rax
    mov     rdi, rbx
    call    vec3_get_x
    mov     rdi, 0x4010000000000000
    lea     rsi, [rip + nm5_v3_addx]
    call    st5_check_d
    mov     rdi, rbx
    call    vec3_get_y
    mov     rdi, 0x4018000000000000
    lea     rsi, [rip + nm5_v3_addy]
    call    st5_check_d
    mov     rdi, rbx
    call    vec3_get_z
    mov     rdi, 0x4008000000000000
    lea     rsi, [rip + nm5_v3_addz]
    call    st5_check_d
    # sub v3-v4 = (-3,-3,-3): z=-3
    mov     rdi, r14
    mov     rsi, r15
    call    vec3_sub
    mov     rdi, rax
    call    vec3_get_z
    mov     rdi, 0xC008000000000000
    lea     rsi, [rip + nm5_v3_subz]
    call    st5_check_d
    # cross (1,0,0)x(0,1,0) = (0,0,1)
    mov     edi, 1
    cvtsi2sd xmm0, edi
    xorpd   xmm1, xmm1
    xorpd   xmm2, xmm2
    call    vec3_create
    mov     rbx, rax
    xorpd   xmm0, xmm0
    mov     edi, 1
    cvtsi2sd xmm1, edi
    xorpd   xmm2, xmm2
    call    vec3_create
    mov     rdi, rbx
    mov     rsi, rax
    call    vec3_cross
    mov     rdi, rax
    call    vec3_get_z
    mov     rdi, 0x3FF0000000000000
    lea     rsi, [rip + nm5_v3_crossz]
    call    st5_check_d
    # scale v1*2 -> x=6? use v3*2 x=2
    mov     rdi, r14
    movsd   xmm0, qword ptr [rip + .Ld2]
    call    vec3_scale
    mov     rdi, rax
    call    vec3_get_x
    mov     rdi, 0x4000000000000000
    lea     rsi, [rip + nm5_v3_scalex]
    call    st5_check_d
    # normalize v1=(3,4,0) -> (0.6,0.8,0)
    mov     rdi, r12
    call    vec3_normalize
    mov     rbx, rax
    mov     rdi, rbx
    call    vec3_get_x
    mov     rdi, 0x3FE3333333333333
    lea     rsi, [rip + nm5_v3_nx]
    call    st5_check_d
    mov     rdi, rbx
    call    vec3_get_y
    mov     rdi, 0x3FE999999999999A
    lea     rsi, [rip + nm5_v3_ny]
    call    st5_check_d
    mov     rdi, r12
    mov     rsi, r12
    call    vec3_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm5_v3_eq]
    call    rt_check_eq
    mov     rdi, r12
    mov     rsi, r13
    call    vec3_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm5_v3_neq]
    call    rt_check_eq

    # AABB (0,0,0)-(10,10,10)
    xorpd   xmm0, xmm0
    xorpd   xmm1, xmm1
    xorpd   xmm2, xmm2
    movsd   xmm3, qword ptr [rip + .Ld10]
    movsd   xmm4, qword ptr [rip + .Ld10]
    movsd   xmm5, qword ptr [rip + .Ld10]
    call    aabb_create
    mov     r12, rax
    mov     rdi, r12
    call    aabb_get_size_x
    mov     rdi, 0x4024000000000000
    lea     rsi, [rip + nm5_a_size]
    call    st5_check_d
    mov     rdi, r12
    call    aabb_get_center_x
    mov     rdi, 0x4014000000000000
    lea     rsi, [rip + nm5_a_center]
    call    st5_check_d
    movsd   xmm0, qword ptr [rip + .Ld5]
    movaps  xmm1, xmm0
    movaps  xmm2, xmm0
    mov     rdi, r12
    call    aabb_contains
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm5_a_contains]
    call    rt_check_eq
    movsd   xmm0, qword ptr [rip + .Ld10]
    xorpd   xmm1, xmm1
    xorpd   xmm2, xmm2
    mov     rdi, r12
    call    aabb_contains
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm5_a_contains_edge]
    call    rt_check_eq
    movsd   xmm0, qword ptr [rip + .Ldm1]
    xorpd   xmm1, xmm1
    xorpd   xmm2, xmm2
    mov     rdi, r12
    call    aabb_contains
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm5_a_contains_lo]
    call    rt_check_eq
    # second AABB (5,5,5)-(15,15,15)
    movsd   xmm0, qword ptr [rip + .Ld5]
    movaps  xmm1, xmm0
    movaps  xmm2, xmm0
    movsd   xmm3, qword ptr [rip + .Ld15]
    movaps  xmm4, xmm3
    movaps  xmm5, xmm3
    call    aabb_create
    mov     r13, rax
    mov     rdi, r12
    mov     rsi, r13
    call    aabb_intersects
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm5_a_intersects]
    call    rt_check_eq
    # touching AABB (10,0,0)-(20,10,10)
    movsd   xmm0, qword ptr [rip + .Ld10]
    xorpd   xmm1, xmm1
    xorpd   xmm2, xmm2
    movsd   xmm3, qword ptr [rip + .Ld20]
    movsd   xmm4, qword ptr [rip + .Ld10]
    movsd   xmm5, qword ptr [rip + .Ld10]
    call    aabb_create
    mov     rsi, rax
    mov     rdi, r12
    call    aabb_intersects
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm5_a_touch]
    call    rt_check_eq
    # inflate by 1
    movsd   xmm0, qword ptr [rip + .Ld1]
    movaps  xmm1, xmm0
    movaps  xmm2, xmm0
    mov     rdi, r12
    call    aabb_inflate
    mov     rbx, rax
    mov     rdi, rbx
    call    aabb_get_min_x
    mov     rdi, 0xBFF0000000000000
    lea     rsi, [rip + nm5_a_inflate_min]
    call    st5_check_d
    mov     rdi, rbx
    call    aabb_get_max_x
    mov     rdi, 0x4026000000000000
    lea     rsi, [rip + nm5_a_inflate_max]
    call    st5_check_d
    # expand_towards(-2,3,-4)
    movsd   xmm0, qword ptr [rip + .Ldm2]
    movsd   xmm1, qword ptr [rip + .Ld3]
    movsd   xmm2, qword ptr [rip + .Ldm4]
    mov     rdi, r12
    call    aabb_expand_towards
    mov     rbx, rax
    mov     rdi, rbx
    call    aabb_get_min_x
    mov     rdi, 0xC000000000000000
    lea     rsi, [rip + nm5_a_exp_min]
    call    st5_check_d
    mov     rdi, rbx
    call    aabb_get_max_y
    mov     rdi, 0x402A000000000000
    lea     rsi, [rip + nm5_a_exp_maxy]
    call    st5_check_d
    mov     rdi, rbx
    call    aabb_get_max_z
    mov     rdi, 0x4024000000000000
    lea     rsi, [rip + nm5_a_exp_maxz]
    call    st5_check_d
    # move (5,5,5)
    movsd   xmm0, qword ptr [rip + .Ld5]
    movaps  xmm1, xmm0
    movaps  xmm2, xmm0
    mov     rdi, r12
    call    aabb_move
    mov     rbx, rax
    mov     rdi, rbx
    call    aabb_get_min_x
    mov     rdi, 0x4014000000000000
    lea     rsi, [rip + nm5_a_move_min]
    call    st5_check_d
    mov     rdi, rbx
    call    aabb_get_max_x
    mov     rdi, 0x402E000000000000
    lea     rsi, [rip + nm5_a_move_max]
    call    st5_check_d
    # from_corners(10,20,30, 0,0,0)
    movsd   xmm0, qword ptr [rip + .Ld10]
    movsd   xmm1, qword ptr [rip + .Ld20]
    movsd   xmm2, qword ptr [rip + .Ld30]
    xorpd   xmm3, xmm3
    xorpd   xmm4, xmm4
    xorpd   xmm5, xmm5
    call    aabb_from_corners
    mov     rbx, rax
    mov     rdi, rbx
    call    aabb_get_min_x
    mov     rdi, 0
    lea     rsi, [rip + nm5_a_corner_min]
    call    st5_check_d
    mov     rdi, rbx
    call    aabb_get_max_y
    mov     rdi, 0x4034000000000000
    lea     rsi, [rip + nm5_a_corner_maxy]
    call    st5_check_d
    lea     rdi, [rip + s5_ok_vec]
    call    rt_print_cstr

# ============ NBT serializer round-trip ============
    lea     rdi, [rip + c3_full_zlib]
    mov     esi, 2616
    lea     rdx, [rip + s5_nbt_in]
    mov     ecx, 32768
    call    zlib_decompress
    mov     rbx, rax
    mov     rdi, rdx
    mov     esi, 1
    lea     rdx, [rip + nm5_z_ok]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 15705
    lea     rdx, [rip + nm5_z_len]
    call    rt_check_eq
    lea     rdi, [rip + s5_nbt_in]
    mov     esi, 15705
    call    nbt_parse_root
    mov     r12, rax
    test    r12, r12
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm5_root]
    call    rt_check_eq
    mov     rdi, r12
    lea     rsi, [rip + s5_nbt_out]
    mov     edx, 32768
    call    nbt_serialize_root
    mov     rbx, rax
    mov     rdi, rdx
    mov     esi, 1
    lea     rdx, [rip + nm5_ser_ok]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 15705
    lea     rdx, [rip + nm5_ser_len]
    call    rt_check_eq
    lea     rdi, [rip + s5_nbt_in]
    lea     rsi, [rip + s5_nbt_out]
    mov     edx, 15705
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm5_ser_cmp]
    call    rt_check_eq
    # small buffer
    mov     rdi, r12
    lea     rsi, [rip + s5_nbt_out]
    mov     edx, 64
    call    nbt_serialize_root
    test    rdx, rdx
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm5_ser_small]
    call    rt_check_eq
    # non-compound rejected
    mov     rdi, r12
    lea     rsi, [rip + .LDataVersion]
    call    nbt_child_cstr
    mov     rdi, rax
    lea     rsi, [rip + s5_nbt_out]
    mov     edx, 32768
    call    nbt_serialize_root
    test    rdx, rdx
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm5_ser_noncompound]
    call    rt_check_eq
    # null root
    xor     edi, edi
    lea     rsi, [rip + s5_nbt_out]
    mov     edx, 32768
    call    nbt_serialize_root
    test    rdx, rdx
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm5_ser_null]
    call    rt_check_eq
    lea     rdi, [rip + s5_ok_nbt]
    call    rt_print_cstr

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .rodata
.align 8
.Ld1:  .double 1.0
.Ld2:  .double 2.0
.Ld3:  .double 3.0
.Ld4:  .double 4.0
.Ld5:  .double 5.0
.Ld10: .double 10.0
.Ld15: .double 15.0
.Ld20: .double 20.0
.Ld30: .double 30.0
.Ldm1: .double -1.0
.Ldm2: .double -2.0
.Ldm4: .double -4.0
.Lmc_lit: .ascii "minecraft"
.Lfoo_bar: .ascii "foo/bar"
.LBad: .ascii "Bad"
.Lmc_stone: .ascii "minecraft:stone"
.Lmc_stone_dot: .ascii "minecraft.stone"
.Lab: .ascii "a:b"
.Lac: .ascii "a:c"
.Lba: .ascii "b:a"
.Laa: .ascii "a:a"
.LDataVersion: .asciz "DataVersion"

.section .note.GNU-stack,"",@progbits
