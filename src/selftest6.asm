.intel_syntax noprefix

.section .rodata
# --- SNBT vectors ---
s6_snbt1:
    .ascii "{DataVersion:5023,Name:\"minecraft:stone\",Count:5b,Pos:[3,-7,-4],Tags:[\"a\",\"b\"],Flag:true,Pi:3.5,Half:0.5f,Big:123l,Neg:-42,Arr:[B;1b,-128b,127b],Ints:[I;1,-2,300],Longs:[L;1L,2L],Nested:{x:1.5d,y:2e2}}"
.set s6_snbt1_len, . - s6_snbt1
s6_snbt2:
    .ascii "{s:\"a\\nb\\u0041\",e:\"x\\\"y\",q:'it\\'s',u:hello,neg:-7,f:-0.5f,d:-1.25d}"
.set s6_snbt2_len, . - s6_snbt2
s6_snbt3:
    .ascii "[{a:1},{a:2}]"
.set s6_snbt3_len, . - s6_snbt3
s6_snbt4:
    .ascii "{empty:{},list:[],arr:[I;]}"
.set s6_snbt4_len, . - s6_snbt4
s6_snbt_punct:
    .ascii "{a:1,}"
.set s6_snbt_punct_len, . - s6_snbt_punct
s6_snbt_empty_list:
    .ascii "[]"
.set s6_snbt_empty_list_len, . - s6_snbt_empty_list
# malformed
s6_bad1: .ascii "{a:1"
.set s6_bad1_len, . - s6_bad1
s6_bad2: .ascii "{a:1} x"
.set s6_bad2_len, . - s6_bad2
s6_bad3: .ascii "[1,\"a\"]"
.set s6_bad3_len, . - s6_bad3
s6_bad4: .ascii "{a:128b}"
.set s6_bad4_len, . - s6_bad4
s6_bad5: .ascii "{a:2147483648}"
.set s6_bad5_len, . - s6_bad5
s6_bad6: .ascii "{a:-129b}"
.set s6_bad6_len, . - s6_bad6
s6_bad7: .ascii "{a:32768s}"
.set s6_bad7_len, . - s6_bad7
s6_bad8: .ascii "{a:}"
.set s6_bad8_len, . - s6_bad8
s6_bad9: .ascii "[L;1L,abc]"
.set s6_bad9_len, . - s6_bad9
s6_bad10: .ascii "{a:\"unterminated}"
.set s6_bad10_len, . - s6_bad10
s6_bad11: .ascii "[B;256]"
.set s6_bad11_len, . - s6_bad11
s6_bad12: .ascii "{a:1,,b:2}"
.set s6_bad12_len, . - s6_bad12

s6_snbt1_str: .ascii "{DataVersion:5023,...}"   # unused
s6_name_stone: .ascii "minecraft:stone"
s6_exp_arr: .byte 0x01, 0x80, 0x7F
s6_exp_ints: .byte 0x00,0x00,0x00,0x01, 0xFF,0xFF,0xFF,0xFE, 0x00,0x00,0x01,0x2C
s6_exp_longs: .byte 0,0,0,0,0,0,0,1, 0,0,0,0,0,0,0,2
s6_exp_s: .byte 0x61, 0x0A, 0x62, 0x41
s6_exp_e: .ascii "x\"y"
s6_exp_q: .ascii "it's"
s6_u_hello: .ascii "hello"
s6_b_0: .ascii "b0"
s6_b_1: .ascii "b1"
s6_b_2: .ascii "b2"
s6_b_3: .ascii "b3"
s6_b_4: .ascii "b4"
s6_b_5: .ascii "b5"
s6_b_6: .ascii "b6"
s6_b_7: .ascii "b7"
s6_b_8: .ascii "b8"
s6_extra_ids: .quad s6_b_0, s6_b_1, s6_b_2, s6_b_3, s6_b_4, s6_b_5, s6_b_6, s6_b_7, s6_b_8

# names
s6_snbt_child: .asciz "snbt.child"
s6_nm: .asciz "x"
nm6_snbt_root: .asciz "snbt.root.type=10"
nm6_dv: .asciz "snbt.DataVersion=5023"
nm6_name: .asciz "snbt.Name=minecraft:stone"
nm6_count: .asciz "snbt.Count=5b"
nm6_neg: .asciz "snbt.Neg=-42"
nm6_pos_type: .asciz "snbt.Pos.type=9"
nm6_pos_elem: .asciz "snbt.Pos.elem=3"
nm6_pos_cnt: .asciz "snbt.Pos.count=3"
nm6_pos0: .asciz "snbt.Pos[0]=3"
nm6_pos1: .asciz "snbt.Pos[1]=-7"
nm6_tags_type: .asciz "snbt.Tags.type=9"
nm6_tags_elem: .asciz "snbt.Tags.elem=8"
nm6_tags_cnt: .asciz "snbt.Tags.count=2"
nm6_tags1: .asciz "snbt.Tags[1]=b"
nm6_flag: .asciz "snbt.Flag=true(1)"
nm6_pi: .asciz "snbt.Pi=3.5d"
nm6_half: .asciz "snbt.Half=0.5f"
nm6_big: .asciz "snbt.Big=123l"
nm6_arr_type: .asciz "snbt.Arr.type=7"
nm6_arr_cnt: .asciz "snbt.Arr.count=3"
nm6_arr_bytes: .asciz "snbt.Arr.bytes"
nm6_ints_type: .asciz "snbt.Ints.type=11"
nm6_ints_cnt: .asciz "snbt.Ints.count=3"
nm6_ints_bytes: .asciz "snbt.Ints.bytes"
nm6_longs_type: .asciz "snbt.Longs.type=12"
nm6_longs_cnt: .asciz "snbt.Longs.count=2"
nm6_longs_bytes: .asciz "snbt.Longs.bytes"
nm6_nest_type: .asciz "snbt.Nested.type=10"
nm6_nest_x: .asciz "snbt.Nested.x=1.5d"
nm6_nest_y: .asciz "snbt.Nested.y=200.0"
nm6_s2_s: .asciz "snbt.esc.s=61 0a 62 41"
nm6_s2_e: .asciz "snbt.esc.e=x\"y"
nm6_s2_q: .asciz "snbt.esc.q=it's"
nm6_s2_u: .asciz "snbt.esc.u=hello"
nm6_s2_neg: .asciz "snbt.esc.neg=-7"
nm6_s2_f: .asciz "snbt.esc.f=-0.5f"
nm6_s2_d: .asciz "snbt.esc.d=-1.25d"
nm6_s3_type: .asciz "snbt.list.type=9"
nm6_s3_elem: .asciz "snbt.list.elem=10"
nm6_s3_cnt: .asciz "snbt.list.count=2"
nm6_s3_a0: .asciz "snbt.list[0].a=1"
nm6_s3_a1: .asciz "snbt.list[1].a=2"
nm6_s4_empty: .asciz "snbt.empty.type=10"
nm6_s4_listsize: .asciz "snbt.empty.list.count=0"
nm6_s4_arrsize: .asciz "snbt.empty.arr.type=11"
nm6_punct: .asciz "snbt.trailing_comma.ok"
nm6_elist_type: .asciz "snbt.emptylist.type=9"
nm6_elist_cnt: .asciz "snbt.emptylist.count=0"
nm6_elist_elem: .asciz "snbt.emptylist.elem=0"
nm6_bad1: .asciz "snbt.bad.unclosed_compound"
nm6_bad2: .asciz "snbt.bad.trailing_junk"
nm6_bad3: .asciz "snbt.bad.hetero_list"
nm6_bad4: .asciz "snbt.bad.byte_overflow"
nm6_bad5: .asciz "snbt.bad.int_overflow"
nm6_bad6: .asciz "snbt.bad.byte_neg_overflow"
nm6_bad7: .asciz "snbt.bad.short_overflow"
nm6_bad8: .asciz "snbt.bad.missing_value"
nm6_bad9: .asciz "snbt.bad.bad_long_array"
nm6_bad10: .asciz "snbt.bad.unterminated_string"
nm6_bad11: .asciz "snbt.bad.byte_array_overflow"
nm6_bad12: .asciz "snbt.bad.double_comma"
nm6_badnull: .asciz "snbt.bad.null=0"
nm6_badempty: .asciz "snbt.bad.empty=0"

# --- state vectors ---
s6_pn_facing: .ascii "facing"
s6_pn_water: .ascii "waterlogged"
s6_pn_age: .ascii "age"
s6_v_north: .ascii "north"
s6_v_south: .ascii "south"
s6_v_east: .ascii "east"
s6_v_west: .ascii "west"
s6_v_true: .ascii "true"
s6_v_false: .ascii "false"
s6_v_0: .ascii "0"
s6_v_1: .ascii "1"
s6_v_2: .ascii "2"
s6_facing_vals: .quad s6_v_north, 5, s6_v_south, 5, s6_v_east, 4, s6_v_west, 4
s6_water_vals: .quad s6_v_true, 4, s6_v_false, 5
s6_age_vals: .quad s6_v_0, 1, s6_v_1, 1, s6_v_2, 1
s6_id_stone: .ascii "minecraft:stone"
s6_id_leaves: .ascii "minecraft:oak_leaves"
s6_id_missing: .ascii "minecraft:missing"

nm6_pr_count: .asciz "prop.facing.count=4"
nm6_pr_name: .asciz "prop.facing.name"
nm6_pr_val1: .asciz "prop.facing.value[1]=south"
nm6_pr_idx: .asciz "prop.facing.index(east)=2"
nm6_pr_idx_bad: .asciz "prop.facing.index(bad)=-1"
nm6_pr_wcount: .asciz "prop.waterlogged.count=2"
nm6_pr_acount: .asciz "prop.age.count=3"
nm6_sd_propcount: .asciz "def.prop_count=3"
nm6_sd_statecount: .asciz "def.state_count=24"
nm6_sd_propat: .asciz "def.prop_at(2)==age"
nm6_sd_find: .asciz "def.find(age)=2"
nm6_sd_find_bad: .asciz "def.find(nope)=-1"
nm6_sd_v0: .asciz "def.state0.facing=0"
nm6_sd_set1: .asciz "def.set.facing=2 ->2"
nm6_sd_get1: .asciz "def.get.facing=2"
nm6_sd_set2: .asciz "def.set.water=1 on2 ->6"
nm6_sd_set3: .asciz "def.set.age=2 on6 ->22"
nm6_sd_g3a: .asciz "def.state22.facing=2"
nm6_sd_g3b: .asciz "def.state22.water=1"
nm6_sd_g3c: .asciz "def.state22.age=2"
nm6_sd_cycle: .asciz "def.cycle.age wraps ->6"
nm6_sd_cycle_f: .asciz "def.cycle.facing on6 ->7"
nm6_sd_bad1: .asciz "def.set.bad_value=-1"
nm6_sd_bad2: .asciz "def.set.bad_state=-1"
nm6_sd_bad3: .asciz "def.set.bad_prop=-1"
nm6_sd_zero_count: .asciz "def.0props.state_count=1"
nm6_sd_zero_props: .asciz "def.0props.prop_count=0"
nm6_br_size1: .asciz "registry.size=1"
nm6_br_total1: .asciz "registry.total=1"
nm6_br_reg2: .asciz "registry.register.leaves=1"
nm6_br_size2: .asciz "registry.size=2"
nm6_br_total2: .asciz "registry.total=25"
nm6_br_find1: .asciz "registry.find.leaves=1"
nm6_br_find0: .asciz "registry.find.stone=0"
nm6_br_findbad: .asciz "registry.find.missing=-1"
nm6_br_dup: .asciz "registry.duplicate=-1"
nm6_br_s2b: .asciz "registry.state1.block=1"
nm6_br_s2l: .asciz "registry.state1.local=0"
nm6_br_s24b: .asciz "registry.state24.block=1"
nm6_br_s24l: .asciz "registry.state24.local=23"
nm6_br_s25: .asciz "registry.state25=-1"
nm6_br_def0: .asciz "registry.default.block0=0"
nm6_br_def1: .asciz "registry.default.block1=1"
nm6_br_defbad: .asciz "registry.default.block99=-1"
nm6_br_grow_size: .asciz "registry.grow.size=11"
nm6_br_grow_total: .asciz "registry.grow.total=34"
nm6_br_grow_find: .asciz "registry.grow.find(b8)=10"
nm6_br_grow_s25: .asciz "registry.grow.state25=block2"

# --- chunk grid names ---
nm6_g_y0: .asciz "grid.y(-64)->sec0"
nm6_g_y23: .asciz "grid.y(319)->sec23"
nm6_g_yhi: .asciz "grid.y(320)->-1"
nm6_g_ylo: .asciz "grid.y(-65)->-1"
nm6_g_sy0: .asciz "grid.sec0.y=-64"
nm6_g_sy23: .asciz "grid.sec23.y=304"
nm6_g_sybad: .asciz "grid.sec24.y=-1"
nm6_g_air: .asciz "grid.get.missing.section=0"
nm6_g_badx: .asciz "grid.get.x16=-1"
nm6_g_bady: .asciz "grid.get.y320=-1"
nm6_g_badz: .asciz "grid.get.z16=-1"
nm6_g_set: .asciz "grid.set(3,100,5)=1"
nm6_g_na1: .asciz "grid.nonair=1"
nm6_g_get42: .asciz "grid.get=42"
nm6_g_top100: .asciz "grid.top(3,5)=100"
nm6_g_topnone: .asciz "grid.top(4,5)=-1"
nm6_g_set0: .asciz "grid.set0=1"
nm6_g_na0: .asciz "grid.nonair=0"
nm6_g_get0: .asciz "grid.get=0"
nm6_g_topnone2: .asciz "grid.top= -1"
nm6_g_setneg: .asciz "grid.set(-64)=1"
nm6_g_settop: .asciz "grid.set(319)=1"
nm6_g_na2: .asciz "grid.nonair=2"
nm6_g_topy319: .asciz "grid.top(15,15)=319"
nm6_g_topyneg: .asciz "grid.top(0,0)=-64"
nm6_g_setsame: .asciz "grid.set.same=1"
nm6_g_na2b: .asciz "grid.nonair.still=2"
nm6_g_badset: .asciz "grid.set.x16=0"
nm6_g_fill: .asciz "grid.fill_section(0,5)=1"
nm6_g_na4097: .asciz "grid.nonair=4097"
nm6_g_fillget: .asciz "grid.fill.get=5"
nm6_g_filltop: .asciz "grid.top(0,0)=-49"
nm6_g_fill0: .asciz "grid.fill_section(0,0)=1"
nm6_g_na1b: .asciz "grid.nonair=1"
nm6_g_fillget0: .asciz "grid.fill.get=0"
nm6_g_clear: .asciz "grid.clear=1"
nm6_g_na0b: .asciz "grid.nonair.afterclear=0"
nm6_g_clear319: .asciz "grid.get319.afterclear=0"
nm6_g_cleartop: .asciz "grid.top.afterclear=-1"
nm6_g_secptr: .asciz "grid.section.ptr.nonnull"
nm6_g_secbad: .asciz "grid.section(24)=0"

# --- packet names ---
nm6_w_u8len: .asciz "pkt.w.u8.len=1"
nm6_w_u8: .asciz "pkt.w.u8=0xAB"
nm6_w_u16len: .asciz "pkt.w.u16.len=2"
nm6_w_u16: .asciz "pkt.w.u16=0x1234"
nm6_w_be32: .asciz "pkt.w.be32=0xDEADBEEF"
nm6_w_be64: .asciz "pkt.w.be64"
nm6_w_v0: .asciz "pkt.w.varint(0)=00"
nm6_w_v1: .asciz "pkt.w.varint(1)=01"
nm6_w_v127: .asciz "pkt.w.varint(127)=7F"
nm6_w_v128: .asciz "pkt.w.varint(128)=80 01"
nm6_w_v255: .asciz "pkt.w.varint(255)=FF 01"
nm6_w_v300: .asciz "pkt.w.varint(300)=AC 02"
nm6_w_v777: .asciz "pkt.w.varint(777)=89 06"
nm6_w_vmax: .asciz "pkt.w.varint(max)=FF FF FF FF 07"
nm6_w_strlen: .asciz "pkt.w.string.len=6"
nm6_w_strbytes: .asciz "pkt.w.string.hello"
nm6_w_growlen: .asciz "pkt.w.grow.len=100"
nm6_w_growbyte: .asciz "pkt.w.grow.bytes"
nm6_r_u8: .asciz "pkt.r.u8=0xAB"
nm6_r_u16: .asciz "pkt.r.u16=0x1234"
nm6_r_be32: .asciz "pkt.r.be32=0xDEADBEEF"
nm6_r_be64: .asciz "pkt.r.be64"
nm6_r_rem: .asciz "pkt.r.remaining=0"
nm6_r_over: .asciz "pkt.r.overrun.ok=0"
nm6_r_v300: .asciz "pkt.r.varint(300)=300"
nm6_r_vmax: .asciz "pkt.r.varint(max)=max"
nm6_r_vbad: .asciz "pkt.r.varint.malformed.ok=0"
nm6_r_vtrunc: .asciz "pkt.r.varint.truncated.ok=0"
nm6_r_strlen: .asciz "pkt.r.string.len=5"
nm6_r_strbytes: .asciz "pkt.r.string.hello"
nm6_r_strcap: .asciz "pkt.r.string.smallcap.ok=0"
nm6_r_strneg: .asciz "pkt.r.string.neg_len.ok=0"
nm6_ps_reqlen: .asciz "pkt.status.request.len=2"
nm6_ps_reqbytes: .asciz "pkt.status.request=01 00"
nm6_ping_len: .asciz "pkt.ping.frame.len=10"
nm6_ping_bytes: .asciz "pkt.ping.frame.bytes"
nm6_ping_parse: .asciz "pkt.ping.parse.payload"
nm6_ping_ok: .asciz "pkt.ping.parse.ok=1"
nm6_ping_badok: .asciz "pkt.ping.parse.truncated.ok=0"
nm6_wrap_len: .asciz "pkt.wrap_frame.len=4"
nm6_wrap_bytes: .asciz "pkt.wrap_frame=03 61 62 63"
nm6_frame_len: .asciz "pkt.build_frame.len=4"
nm6_frame_bytes: .asciz "pkt.build_frame=03 42 AA BB"
nm6_hs_len: .asciz "pkt.handshake.len=17"
nm6_hs_head: .asciz "pkt.handshake.first=10 00 89 06 09"
nm6_hs_proto: .asciz "pkt.handshake.protocol=777"
nm6_hs_host: .asciz "pkt.handshake.host=localhost"
nm6_hs_port: .asciz "pkt.handshake.port=25565"
nm6_hs_next: .asciz "pkt.handshake.next=2"
nm6_hs_rem: .asciz "pkt.handshake.remaining=0"

.section .bss
.align 16
s6_buf: .zero 1024
s6_str: .zero 256
s6_snbt_bytes: .zero 64
.align 8
s6_props3: .zero 24
s6_props0: .zero 8

.section .text

# rdi=root, rsi=cstr name, rdx=expected, rcx=errname
st6_child_i64:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     r12, rdx
    mov     r13, rcx
    call    nbt_child_cstr
    mov     rdi, rax
    call    nbt_as_i64
    mov     rdi, rax
    mov     rsi, r12
    mov     rdx, r13
    call    rt_check_eq
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# rdi=root, rsi=cstr name, edx=expected type, rcx=errname
st6_child_type:
    push    rbx
    push    r12
    push    r13
    mov     r12d, edx
    mov     r13, rcx
    call    nbt_child_cstr
    mov     edi, eax                # wrong? need type from node; fix below
    pop     r13
    pop     r12
    pop     rbx
    ret

# rdi=root, rsi=cstr name, rdx=expected qword bits (double), rcx=errname
st6_child_qbits:
    push    rbx
    push    r12
    push    r13
    mov     r12, rdx
    mov     r13, rcx
    call    nbt_child_cstr
    mov     rcx, qword ptr [rax + 16]
    mov     rdi, rcx
    mov     rsi, r12
    mov     rdx, r13
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

# rdi=root, rsi=cstr name, edx=expected low32 bits (float), rcx=errname
st6_child_lbits:
    push    rbx
    push    r12
    push    r13
    mov     r12d, edx
    mov     r13, rcx
    call    nbt_child_cstr
    mov     edi, dword ptr [rax + 16]
    mov     esi, r12d
    mov     rdx, r13
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

# rdi=root, rsi=cstr name, rdx=expected ptr, rcx=expected len, r8=errname
st6_child_str:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r12, rdx
    mov     r13, rcx
    mov     r14, r8
    call    nbt_child_cstr
    mov     rdi, rax
    call    nbt_as_bytes
    # rax=ptr rdx=len rcx=ok
    mov     r15, rax
    test    rcx, rcx
    jz      .Lst6cs_fail
    cmp     rdx, r13
    jne     .Lst6cs_fail
    mov     rdi, r15
    mov     rsi, r12
    mov     rdx, r13
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    mov     rdx, r14
    call    rt_check_eq
    jmp     .Lst6cs_ret
.Lst6cs_fail:
    mov     edi, 1
    xor     esi, esi
    mov     rdx, r14
    call    rt_check_eq
.Lst6cs_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global selftest6_main
.type selftest6_main, @function
selftest6_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15

# ============================ SNBT ============================
    lea     rdi, [rip + s6_snbt1]
    mov     esi, s6_snbt1_len
    call    snbt_parse
    mov     r12, rax
    test    r12, r12
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm6_snbt_root]  # checks nonnull first as 1; type checked below
    # check root via type field
    test    r12, r12
    jz      .Ls6_snbt1_fail
    mov     edi, dword ptr [r12 + 0]
    mov     esi, 10
    lea     rdx, [rip + nm6_snbt_root]
    call    rt_check_eq
    mov     rdi, r12
    lea     rsi, [rip + .Lc_dv]
    mov     edx, 5023
    lea     rcx, [rip + nm6_dv]
    call    st6_child_i64
    mov     rdi, r12
    lea     rsi, [rip + .Lc_name]
    lea     rdx, [rip + s6_name_stone]
    mov     ecx, 15
    lea     r8, [rip + nm6_name]
    call    st6_child_str
    mov     rdi, r12
    lea     rsi, [rip + .Lc_count]
    mov     edx, 5
    lea     rcx, [rip + nm6_count]
    call    st6_child_i64
    mov     rdi, r12
    lea     rsi, [rip + .Lc_neg]
    mov     rdx, -42
    lea     rcx, [rip + nm6_neg]
    call    st6_child_i64
    # Pos list
    mov     rdi, r12
    lea     rsi, [rip + .Lc_pos]
    call    nbt_child_cstr
    mov     r13, rax
    test    r13, r13
    jz      .Ls6_snbt1_fail
    mov     edi, dword ptr [r13 + 0]
    mov     esi, 9
    lea     rdx, [rip + nm6_pos_type]
    call    rt_check_eq
    mov     edi, dword ptr [r13 + 28]
    mov     esi, 3
    lea     rdx, [rip + nm6_pos_elem]
    call    rt_check_eq
    mov     edi, dword ptr [r13 + 24]
    mov     esi, 3
    lea     rdx, [rip + nm6_pos_cnt]
    call    rt_check_eq
    mov     rdi, r13
    xor     esi, esi
    call    nbt_get_index
    mov     rdi, rax
    call    nbt_as_i64
    mov     rdi, rax
    mov     esi, 3
    lea     rdx, [rip + nm6_pos0]
    call    rt_check_eq
    mov     rdi, r13
    mov     esi, 1
    call    nbt_get_index
    mov     rdi, rax
    call    nbt_as_i64
    mov     rdi, rax
    mov     rsi, -7
    lea     rdx, [rip + nm6_pos1]
    call    rt_check_eq
    # Tags list
    mov     rdi, r12
    lea     rsi, [rip + .Lc_tags]
    call    nbt_child_cstr
    mov     r13, rax
    test    r13, r13
    jz      .Ls6_snbt1_fail
    mov     edi, dword ptr [r13 + 0]
    mov     esi, 9
    lea     rdx, [rip + nm6_tags_type]
    call    rt_check_eq
    mov     edi, dword ptr [r13 + 28]
    mov     esi, 8
    lea     rdx, [rip + nm6_tags_elem]
    call    rt_check_eq
    mov     edi, dword ptr [r13 + 24]
    mov     esi, 2
    lea     rdx, [rip + nm6_tags_cnt]
    call    rt_check_eq
    mov     rdi, r13
    mov     esi, 1
    call    nbt_get_index
    mov     rdi, rax
    call    nbt_as_bytes
    # rdx len should 1, byte 'b'
    mov     edi, dword ptr [rax]
    and     edi, 0xFF
    mov     esi, 'b'
    lea     rdx, [rip + nm6_tags1]
    call    rt_check_eq
    mov     rdi, r12
    lea     rsi, [rip + .Lc_flag]
    mov     edx, 1
    lea     rcx, [rip + nm6_flag]
    call    st6_child_i64
    mov     rdi, r12
    lea     rsi, [rip + .Lc_pi]
    mov     rdx, 0x400C000000000000
    lea     rcx, [rip + nm6_pi]
    call    st6_child_qbits
    mov     rdi, r12
    lea     rsi, [rip + .Lc_half]
    mov     edx, 0x3F000000
    lea     rcx, [rip + nm6_half]
    call    st6_child_lbits
    mov     rdi, r12
    lea     rsi, [rip + .Lc_big]
    mov     edx, 123
    lea     rcx, [rip + nm6_big]
    call    st6_child_i64
    # arrays
    mov     rdi, r12
    lea     rsi, [rip + .Lc_arr]
    call    nbt_child_cstr
    mov     r13, rax
    mov     edi, dword ptr [r13 + 0]
    mov     esi, 7
    lea     rdx, [rip + nm6_arr_type]
    call    rt_check_eq
    mov     edi, dword ptr [r13 + 24]
    mov     esi, 3
    lea     rdx, [rip + nm6_arr_cnt]
    call    rt_check_eq
    mov     rdi, r13
    call    nbt_as_array
    mov     rdi, rax
    lea     rsi, [rip + s6_exp_arr]
    mov     edx, 3
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm6_arr_bytes]
    call    rt_check_eq
    mov     rdi, r12
    lea     rsi, [rip + .Lc_ints]
    call    nbt_child_cstr
    mov     r13, rax
    mov     edi, dword ptr [r13 + 0]
    mov     esi, 11
    lea     rdx, [rip + nm6_ints_type]
    call    rt_check_eq
    mov     edi, dword ptr [r13 + 24]
    mov     esi, 3
    lea     rdx, [rip + nm6_ints_cnt]
    call    rt_check_eq
    mov     rdi, r13
    call    nbt_as_array
    mov     rdi, rax
    lea     rsi, [rip + s6_exp_ints]
    mov     edx, 12
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm6_ints_bytes]
    call    rt_check_eq
    mov     rdi, r12
    lea     rsi, [rip + .Lc_longs]
    call    nbt_child_cstr
    mov     r13, rax
    mov     edi, dword ptr [r13 + 0]
    mov     esi, 12
    lea     rdx, [rip + nm6_longs_type]
    call    rt_check_eq
    mov     edi, dword ptr [r13 + 24]
    mov     esi, 2
    lea     rdx, [rip + nm6_longs_cnt]
    call    rt_check_eq
    mov     rdi, r13
    call    nbt_as_array
    mov     rdi, rax
    lea     rsi, [rip + s6_exp_longs]
    mov     edx, 16
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm6_longs_bytes]
    call    rt_check_eq
    # Nested
    mov     rdi, r12
    lea     rsi, [rip + .Lc_nested]
    call    nbt_child_cstr
    mov     r13, rax
    mov     edi, dword ptr [r13 + 0]
    mov     esi, 10
    lea     rdx, [rip + nm6_nest_type]
    call    rt_check_eq
    mov     rdi, r13
    lea     rsi, [rip + .Lc_x]
    mov     rdx, 0x3FF8000000000000
    lea     rcx, [rip + nm6_nest_x]
    call    st6_child_qbits
    mov     rdi, r13
    lea     rsi, [rip + .Lc_y]
    mov     rdx, 0x4069000000000000
    lea     rcx, [rip + nm6_nest_y]
    call    st6_child_qbits

    # snbt2 escapes
    lea     rdi, [rip + s6_snbt2]
    mov     esi, s6_snbt2_len
    call    snbt_parse
    mov     r12, rax
    test    r12, r12
    jz      .Ls6_snbt1_fail
    mov     rdi, r12
    lea     rsi, [rip + .Lc_s]
    lea     rdx, [rip + s6_exp_s]
    mov     ecx, 4
    lea     r8, [rip + nm6_s2_s]
    call    st6_child_str
    mov     rdi, r12
    lea     rsi, [rip + .Lc_e]
    lea     rdx, [rip + s6_exp_e]
    mov     ecx, 3
    lea     r8, [rip + nm6_s2_e]
    call    st6_child_str
    mov     rdi, r12
    lea     rsi, [rip + .Lc_q]
    lea     rdx, [rip + s6_exp_q]
    mov     ecx, 4
    lea     r8, [rip + nm6_s2_q]
    call    st6_child_str
    mov     rdi, r12
    lea     rsi, [rip + .Lc_u]
    lea     rdx, [rip + s6_u_hello]
    mov     ecx, 5
    lea     r8, [rip + nm6_s2_u]
    call    st6_child_str
    mov     rdi, r12
    lea     rsi, [rip + .Lc_neg_low]
    mov     rdx, -7
    lea     rcx, [rip + nm6_s2_neg]
    call    st6_child_i64
    mov     rdi, r12
    lea     rsi, [rip + .Lc_f]
    mov     edx, 0xBF000000
    lea     rcx, [rip + nm6_s2_f]
    call    st6_child_lbits
    mov     rdi, r12
    lea     rsi, [rip + .Lc_d]
    mov     rdx, 0xBFF4000000000000
    lea     rcx, [rip + nm6_s2_d]
    call    st6_child_qbits

    # snbt3 list of compounds
    lea     rdi, [rip + s6_snbt3]
    mov     esi, s6_snbt3_len
    call    snbt_parse
    mov     r12, rax
    test    r12, r12
    jz      .Ls6_snbt1_fail
    mov     edi, dword ptr [r12 + 0]
    mov     esi, 9
    lea     rdx, [rip + nm6_s3_type]
    call    rt_check_eq
    mov     edi, dword ptr [r12 + 28]
    mov     esi, 10
    lea     rdx, [rip + nm6_s3_elem]
    call    rt_check_eq
    mov     edi, dword ptr [r12 + 24]
    mov     esi, 2
    lea     rdx, [rip + nm6_s3_cnt]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    call    nbt_get_index
    mov     rdi, rax
    lea     rsi, [rip + .Lc_a]
    mov     edx, 1
    lea     rcx, [rip + nm6_s3_a0]
    call    st6_child_i64
    mov     rdi, r12
    mov     esi, 1
    call    nbt_get_index
    mov     rdi, rax
    lea     rsi, [rip + .Lc_a]
    mov     edx, 2
    lea     rcx, [rip + nm6_s3_a1]
    call    st6_child_i64

    # snbt4 empty containers
    lea     rdi, [rip + s6_snbt4]
    mov     esi, s6_snbt4_len
    call    snbt_parse
    mov     r12, rax
    test    r12, r12
    jz      .Ls6_snbt1_fail
    mov     edi, dword ptr [r12 + 0]
    mov     esi, 10
    lea     rdx, [rip + nm6_s4_empty]
    call    rt_check_eq
    mov     rdi, r12
    lea     rsi, [rip + .Lc_list]
    call    nbt_child_cstr
    mov     edi, dword ptr [rax + 24]
    xor     esi, esi
    lea     rdx, [rip + nm6_s4_listsize]
    call    rt_check_eq
    mov     rdi, r12
    lea     rsi, [rip + .Lc_arr_low]
    call    nbt_child_cstr
    mov     edi, dword ptr [rax + 0]
    mov     esi, 11
    lea     rdx, [rip + nm6_s4_arrsize]
    call    rt_check_eq
    # trailing comma
    lea     rdi, [rip + s6_snbt_punct]
    mov     esi, s6_snbt_punct_len
    call    snbt_parse
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm6_punct]
    call    rt_check_eq
    # empty list
    lea     rdi, [rip + s6_snbt_empty_list]
    mov     esi, s6_snbt_empty_list_len
    call    snbt_parse
    mov     r12, rax
    test    r12, r12
    jz      .Ls6_snbt1_fail
    mov     edi, dword ptr [r12 + 0]
    mov     esi, 9
    lea     rdx, [rip + nm6_elist_type]
    call    rt_check_eq
    mov     edi, dword ptr [r12 + 24]
    xor     esi, esi
    lea     rdx, [rip + nm6_elist_cnt]
    call    rt_check_eq
    mov     edi, dword ptr [r12 + 28]
    xor     esi, esi
    lea     rdx, [rip + nm6_elist_elem]
    call    rt_check_eq
    jmp     .Ls6_snbt_bads
.Ls6_snbt1_fail:
    mov     edi, 0
    mov     esi, 1
    lea     rdx, [rip + s6_snbt_child]
    call    rt_check_eq
.Ls6_snbt_bads:
    # malformed inputs
    lea     rdi, [rip + s6_bad1]
    mov     esi, s6_bad1_len
    call    snbt_parse
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm6_bad1]
    call    rt_check_eq
    lea     rdi, [rip + s6_bad2]
    mov     esi, s6_bad2_len
    call    snbt_parse
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm6_bad2]
    call    rt_check_eq
    lea     rdi, [rip + s6_bad3]
    mov     esi, s6_bad3_len
    call    snbt_parse
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm6_bad3]
    call    rt_check_eq
    lea     rdi, [rip + s6_bad4]
    mov     esi, s6_bad4_len
    call    snbt_parse
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm6_bad4]
    call    rt_check_eq
    lea     rdi, [rip + s6_bad5]
    mov     esi, s6_bad5_len
    call    snbt_parse
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm6_bad5]
    call    rt_check_eq
    lea     rdi, [rip + s6_bad6]
    mov     esi, s6_bad6_len
    call    snbt_parse
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm6_bad6]
    call    rt_check_eq
    lea     rdi, [rip + s6_bad7]
    mov     esi, s6_bad7_len
    call    snbt_parse
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm6_bad7]
    call    rt_check_eq
    lea     rdi, [rip + s6_bad8]
    mov     esi, s6_bad8_len
    call    snbt_parse
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm6_bad8]
    call    rt_check_eq
    lea     rdi, [rip + s6_bad9]
    mov     esi, s6_bad9_len
    call    snbt_parse
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm6_bad9]
    call    rt_check_eq
    lea     rdi, [rip + s6_bad10]
    mov     esi, s6_bad10_len
    call    snbt_parse
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm6_bad10]
    call    rt_check_eq
    lea     rdi, [rip + s6_bad11]
    mov     esi, s6_bad11_len
    call    snbt_parse
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm6_bad11]
    call    rt_check_eq
    lea     rdi, [rip + s6_bad12]
    mov     esi, s6_bad12_len
    call    snbt_parse
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm6_bad12]
    call    rt_check_eq
    xor     edi, edi
    xor     esi, esi
    call    snbt_parse
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm6_badnull]
    call    rt_check_eq
    lea     rdi, [rip + s6_bad1]
    xor     esi, esi
    call    snbt_parse
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm6_badempty]
    call    rt_check_eq
    lea     rdi, [rip + s6_ok_snbt]
    call    rt_print_cstr

# ============================ STATE ============================
    # facing property
    lea     rdi, [rip + s6_pn_facing]
    mov     esi, 6
    lea     rdx, [rip + s6_facing_vals]
    mov     ecx, 4
    call    state_property_create
    mov     r12, rax
    test    r12, r12
    jz      .Ls6_state_fail
    mov     rdi, r12
    call    state_property_value_count
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + nm6_pr_count]
    call    rt_check_eq
    mov     rdi, r12
    call    state_property_name
    mov     rdi, rax
    lea     rsi, [rip + s6_pn_facing]
    mov     rdx, 6
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm6_pr_name]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    call    state_property_value
    mov     rdi, rax
    lea     rsi, [rip + s6_v_south]
    mov     rdx, 5
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm6_pr_val1]
    call    rt_check_eq
    mov     rdi, r12
    lea     rsi, [rip + s6_v_east]
    mov     edx, 4
    call    state_property_index
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + nm6_pr_idx]
    call    rt_check_eq
    mov     rdi, r12
    lea     rsi, [rip + s6_v_0]     # bogus value
    mov     edx, 1
    call    state_property_index
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm6_pr_idx_bad]
    call    rt_check_eq
    # waterlogged
    lea     rdi, [rip + s6_pn_water]
    mov     esi, 11
    lea     rdx, [rip + s6_water_vals]
    mov     ecx, 2
    call    state_property_create
    mov     r13, rax
    mov     rdi, r13
    call    state_property_value_count
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + nm6_pr_wcount]
    call    rt_check_eq
    # age
    lea     rdi, [rip + s6_pn_age]
    mov     esi, 3
    lea     rdx, [rip + s6_age_vals]
    mov     ecx, 3
    call    state_property_create
    mov     r14, rax
    mov     rdi, r14
    call    state_property_value_count
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + nm6_pr_acount]
    call    rt_check_eq
    # definition
    lea     rax, [rip + s6_props3]
    mov     qword ptr [rax], r12
    mov     qword ptr [rax + 8], r13
    mov     qword ptr [rax + 16], r14
    mov     rdi, rax
    mov     esi, 3
    call    state_definition_create
    mov     r15, rax
    test    r15, r15
    jz      .Ls6_state_fail
    mov     rdi, r15
    call    state_definition_property_count
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + nm6_sd_propcount]
    call    rt_check_eq
    mov     rdi, r15
    call    state_definition_state_count
    mov     edi, eax
    mov     esi, 24
    lea     rdx, [rip + nm6_sd_statecount]
    call    rt_check_eq
    mov     rdi, r15
    mov     esi, 2
    call    state_definition_property_at
    cmp     rax, r14
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm6_sd_propat]
    call    rt_check_eq
    mov     rdi, r15
    lea     rsi, [rip + s6_pn_age]
    mov     edx, 3
    call    state_definition_find_property
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + nm6_sd_find]
    call    rt_check_eq
    mov     rdi, r15
    lea     rsi, [rip + .Lnope]
    mov     edx, 4
    call    state_definition_find_property
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm6_sd_find_bad]
    call    rt_check_eq
    # state 0 all zeros
    mov     rdi, r15
    xor     esi, esi
    xor     edx, edx
    call    state_definition_get_value_index
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm6_sd_v0]
    call    rt_check_eq
    # set facing=2 on state 0 -> 2
    mov     rdi, r15
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 2
    call    state_definition_set_value_index
    mov     r12d, eax
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + nm6_sd_set1]
    call    rt_check_eq
    mov     rdi, r15
    mov     esi, r12d
    xor     edx, edx
    call    state_definition_get_value_index
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + nm6_sd_get1]
    call    rt_check_eq
    # set water=1 on state 2 -> 6
    mov     rdi, r15
    mov     esi, r12d
    mov     edx, 1
    mov     ecx, 1
    call    state_definition_set_value_index
    mov     r12d, eax
    mov     edi, eax
    mov     esi, 6
    lea     rdx, [rip + nm6_sd_set2]
    call    rt_check_eq
    # set age=2 on state 6 -> 22
    mov     rdi, r15
    mov     esi, r12d
    mov     edx, 2
    mov     ecx, 2
    call    state_definition_set_value_index
    mov     r12d, eax
    mov     edi, eax
    mov     esi, 22
    lea     rdx, [rip + nm6_sd_set3]
    call    rt_check_eq
    # decode state 22
    mov     rdi, r15
    mov     esi, r12d
    xor     edx, edx
    call    state_definition_get_value_index
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + nm6_sd_g3a]
    call    rt_check_eq
    mov     rdi, r15
    mov     esi, r12d
    mov     edx, 1
    call    state_definition_get_value_index
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm6_sd_g3b]
    call    rt_check_eq
    mov     rdi, r15
    mov     esi, r12d
    mov     edx, 2
    call    state_definition_get_value_index
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + nm6_sd_g3c]
    call    rt_check_eq
    # cycle age from 22 -> 6
    mov     rdi, r15
    mov     esi, 22
    mov     edx, 2
    call    state_definition_cycle
    mov     edi, eax
    mov     esi, 6
    lea     rdx, [rip + nm6_sd_cycle]
    call    rt_check_eq
    # cycle facing at state 6 (facing=2 ->3 => 7)
    mov     rdi, r15
    mov     esi, 6
    xor     edx, edx
    call    state_definition_cycle
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + nm6_sd_cycle_f]
    call    rt_check_eq
    # bad args
    mov     rdi, r15
    mov     esi, 6
    xor     edx, edx
    mov     ecx, 4
    call    state_definition_set_value_index
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm6_sd_bad1]
    call    rt_check_eq
    mov     rdi, r15
    mov     esi, 24
    xor     edx, edx
    xor     ecx, ecx
    call    state_definition_set_value_index
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm6_sd_bad2]
    call    rt_check_eq
    mov     rdi, r15
    mov     esi, 6
    mov     edx, 3
    xor     ecx, ecx
    call    state_definition_set_value_index
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm6_sd_bad3]
    call    rt_check_eq
    # 0 props def
    lea     rdi, [rip + s6_props0]
    xor     esi, esi
    call    state_definition_create
    mov     rdi, rax
    call    state_definition_state_count
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm6_sd_zero_count]
    call    rt_check_eq
    lea     rdi, [rip + s6_props0]
    xor     esi, esi
    call    state_definition_create
    mov     rdi, rax
    call    state_definition_property_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm6_sd_zero_props]
    call    rt_check_eq
    # save zero-props def pointer? recompute later or keep in rbp
    lea     rdi, [rip + s6_props0]
    xor     esi, esi
    call    state_definition_create
    mov     rbp, rax               # zero-prop def

    # ---- block registry ----
    call    block_registry_create
    mov     r12, rax               # registry
    test    r12, r12
    jz      .Ls6_state_fail
    lea     rdi, [rip + s6_id_stone]
    mov     esi, 15
    call    identifier_try_parse
    mov     r13, rax               # stone id
    mov     rdi, r12
    mov     rsi, r13
    mov     rdx, rbp               # zero-prop def
    xor     ecx, ecx
    call    block_registry_register
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + .Lbr0]
    call    rt_check_eq
    mov     rdi, r12
    call    block_registry_size
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm6_br_size1]
    call    rt_check_eq
    mov     rdi, r12
    call    block_registry_total_states
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm6_br_total1]
    call    rt_check_eq
    # register leaves with 24-state def default 0
    lea     rdi, [rip + s6_id_leaves]
    mov     esi, 21
    call    identifier_try_parse
    mov     r14, rax               # leaves id
    mov     rdi, r12
    mov     rsi, r14
    mov     rdx, r15
    xor     ecx, ecx
    call    block_registry_register
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm6_br_reg2]
    call    rt_check_eq
    mov     rdi, r12
    call    block_registry_size
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + nm6_br_size2]
    call    rt_check_eq
    mov     rdi, r12
    call    block_registry_total_states
    mov     edi, eax
    mov     esi, 25
    lea     rdx, [rip + nm6_br_total2]
    call    rt_check_eq
    mov     rdi, r12
    mov     rsi, r14
    call    block_registry_find
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm6_br_find1]
    call    rt_check_eq
    mov     rdi, r12
    mov     rsi, r13
    call    block_registry_find
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm6_br_find0]
    call    rt_check_eq
    lea     rdi, [rip + s6_id_missing]
    mov     esi, 19
    call    identifier_try_parse
    mov     rdi, r12
    mov     rsi, rax
    call    block_registry_find
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm6_br_findbad]
    call    rt_check_eq
    # duplicate stone
    mov     rdi, r12
    mov     rsi, r13
    mov     rdx, rbp
    xor     ecx, ecx
    call    block_registry_register
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm6_br_dup]
    call    rt_check_eq
    # state mapping
    mov     rdi, r12
    mov     esi, 1
    call    block_registry_state_to_block
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm6_br_s2b]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    call    block_registry_state_to_block
    mov     edi, edx
    xor     esi, esi
    lea     rdx, [rip + nm6_br_s2l]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 24
    call    block_registry_state_to_block
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm6_br_s24b]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 24
    call    block_registry_state_to_block
    mov     edi, edx
    mov     esi, 23
    lea     rdx, [rip + nm6_br_s24l]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 25
    call    block_registry_state_to_block
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm6_br_s25]
    call    rt_check_eq
    # defaults
    mov     rdi, r12
    xor     esi, esi
    call    block_registry_block_default_global
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm6_br_def0]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    call    block_registry_block_default_global
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm6_br_def1]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 99
    call    block_registry_block_default_global
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm6_br_defbad]
    call    rt_check_eq
    # grow with 9 extra blocks
    xor     ebx, ebx
.Ls6_grow_loop:
    cmp     ebx, 9
    jae     .Ls6_grow_done
    lea     rax, [rip + s6_extra_ids]
    mov     rdi, qword ptr [rax + rbx * 8]
    mov     esi, 2
    call    identifier_with_default_namespace
    mov     rdi, r12
    mov     rsi, rax
    mov     rdx, rbp
    xor     ecx, ecx
    call    block_registry_register
    inc     ebx
    jmp     .Ls6_grow_loop
.Ls6_grow_done:
    mov     rdi, r12
    call    block_registry_size
    mov     edi, eax
    mov     esi, 11
    lea     rdx, [rip + nm6_br_grow_size]
    call    rt_check_eq
    mov     rdi, r12
    call    block_registry_total_states
    mov     edi, eax
    mov     esi, 34
    lea     rdx, [rip + nm6_br_grow_total]
    call    rt_check_eq
    lea     rdi, [rip + s6_b_8]
    mov     esi, 2
    call    identifier_with_default_namespace
    mov     rdi, r12
    mov     rsi, rax
    call    block_registry_find
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + nm6_br_grow_find]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 25
    call    block_registry_state_to_block
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + nm6_br_grow_s25]
    call    rt_check_eq
    lea     rdi, [rip + s6_ok_state]
    call    rt_print_cstr
    jmp     .Ls6_grid_start
.Ls6_state_fail:
    mov     edi, 0
    mov     esi, 1
    lea     rdx, [rip + .Lbr0]
    call    rt_check_eq
.Ls6_grid_start:

# ============================ CHUNK GRID ============================
    call    chunk_grid_create
    mov     r12, rax
    test    r12, r12
    jz      .Ls6_grid_fail
    mov     edi, -64
    call    chunk_grid_y_to_section
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm6_g_y0]
    call    rt_check_eq
    mov     edi, 319
    call    chunk_grid_y_to_section
    mov     edi, eax
    mov     esi, 23
    lea     rdx, [rip + nm6_g_y23]
    call    rt_check_eq
    mov     edi, 320
    call    chunk_grid_y_to_section
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm6_g_yhi]
    call    rt_check_eq
    mov     edi, -65
    call    chunk_grid_y_to_section
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm6_g_ylo]
    call    rt_check_eq
    xor     edi, edi
    call    chunk_grid_section_y
    mov     edi, eax
    mov     esi, -64
    lea     rdx, [rip + nm6_g_sy0]
    call    rt_check_eq
    mov     edi, 23
    call    chunk_grid_section_y
    mov     edi, eax
    mov     esi, 304
    lea     rdx, [rip + nm6_g_sy23]
    call    rt_check_eq
    mov     edi, 24
    call    chunk_grid_section_y
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm6_g_sybad]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 3
    mov     edx, 100
    mov     ecx, 5
    call    chunk_grid_get_block
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm6_g_air]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 16
    mov     edx, 100
    xor     ecx, ecx
    call    chunk_grid_get_block
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm6_g_badx]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    mov     edx, 320
    xor     ecx, ecx
    call    chunk_grid_get_block
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm6_g_bady]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 16
    call    chunk_grid_get_block
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm6_g_badz]
    call    rt_check_eq
    # set/get 42 at (3,100,5)
    mov     rdi, r12
    mov     esi, 3
    mov     edx, 100
    mov     ecx, 5
    mov     r8d, 42
    call    chunk_grid_set_block
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm6_g_set]
    call    rt_check_eq
    mov     rdi, r12
    call    chunk_grid_non_air
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm6_g_na1]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 3
    mov     edx, 100
    mov     ecx, 5
    call    chunk_grid_get_block
    mov     edi, eax
    mov     esi, 42
    lea     rdx, [rip + nm6_g_get42]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 3
    mov     edx, 5
    call    chunk_grid_top_non_air_y
    mov     edi, eax
    mov     esi, 100
    lea     rdx, [rip + nm6_g_top100]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 4
    mov     edx, 5
    call    chunk_grid_top_non_air_y
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm6_g_topnone]
    call    rt_check_eq
    # set same block to 0
    mov     rdi, r12
    mov     esi, 3
    mov     edx, 100
    mov     ecx, 5
    xor     r8d, r8d
    call    chunk_grid_set_block
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm6_g_set0]
    call    rt_check_eq
    mov     rdi, r12
    call    chunk_grid_non_air
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm6_g_na0]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 3
    mov     edx, 100
    mov     ecx, 5
    call    chunk_grid_get_block
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm6_g_get0]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 3
    mov     edx, 5
    call    chunk_grid_top_non_air_y
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm6_g_topnone2]
    call    rt_check_eq
    # set bottom/top corners
    mov     rdi, r12
    xor     esi, esi
    mov     edx, -64
    xor     ecx, ecx
    mov     r8d, 7
    call    chunk_grid_set_block
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm6_g_setneg]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 15
    mov     edx, 319
    mov     ecx, 15
    mov     r8d, 9
    call    chunk_grid_set_block
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm6_g_settop]
    call    rt_check_eq
    mov     rdi, r12
    call    chunk_grid_non_air
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + nm6_g_na2]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 15
    mov     edx, 15
    call    chunk_grid_top_non_air_y
    mov     edi, eax
    mov     esi, 319
    lea     rdx, [rip + nm6_g_topy319]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    call    chunk_grid_top_non_air_y
    mov     edi, eax
    mov     esi, -64
    lea     rdx, [rip + nm6_g_topyneg]
    call    rt_check_eq
    # set same nonzero again
    mov     rdi, r12
    xor     esi, esi
    mov     edx, -64
    xor     ecx, ecx
    mov     r8d, 7
    call    chunk_grid_set_block
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm6_g_setsame]
    call    rt_check_eq
    mov     rdi, r12
    call    chunk_grid_non_air
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + nm6_g_na2b]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 16
    xor     edx, edx
    xor     ecx, ecx
    xor     r8d, r8d
    call    chunk_grid_set_block
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm6_g_badset]
    call    rt_check_eq
    # fill section 0 with 5
    mov     rdi, r12
    xor     esi, esi
    mov     edx, 5
    call    chunk_grid_fill_section
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm6_g_fill]
    call    rt_check_eq
    mov     rdi, r12
    call    chunk_grid_non_air
    mov     edi, eax
    mov     esi, 4097
    lea     rdx, [rip + nm6_g_na4097]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    mov     edx, -64
    xor     ecx, ecx
    call    chunk_grid_get_block
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + nm6_g_fillget]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    call    chunk_grid_top_non_air_y
    mov     edi, eax
    mov     esi, -49
    lea     rdx, [rip + nm6_g_filltop]
    call    rt_check_eq
    # fill section 0 with 0
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    call    chunk_grid_fill_section
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm6_g_fill0]
    call    rt_check_eq
    mov     rdi, r12
    call    chunk_grid_non_air
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm6_g_na1b]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    mov     edx, -64
    xor     ecx, ecx
    call    chunk_grid_get_block
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm6_g_fillget0]
    call    rt_check_eq
    mov     rdi, r12
    call    chunk_grid_clear
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm6_g_clear]
    call    rt_check_eq
    mov     rdi, r12
    call    chunk_grid_non_air
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm6_g_na0b]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 15
    mov     edx, 319
    mov     ecx, 15
    call    chunk_grid_get_block
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm6_g_clear319]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 15
    mov     edx, 15
    call    chunk_grid_top_non_air_y
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm6_g_cleartop]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    call    chunk_grid_section
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm6_g_secptr]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 24
    call    chunk_grid_section
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm6_g_secbad]
    call    rt_check_eq
    lea     rdi, [rip + s6_ok_grid]
    call    rt_print_cstr
    jmp     .Ls6_pkt_start
.Ls6_grid_fail:
    mov     edi, 0
    mov     esi, 1
    lea     rdx, [rip + nm6_g_y0]
    call    rt_check_eq
.Ls6_pkt_start:

# ============================ PACKET ============================
    mov     edi, 16
    call    packet_writer_create
    mov     r12, rax
    mov     rdi, r12
    mov     esi, 0xAB
    call    packet_w_u8
    mov     rdi, r12
    call    packet_writer_data
    mov     r13, rax               # buf
    mov     rdi, rdx
    mov     esi, 1
    lea     rdx, [rip + nm6_w_u8len]
    call    rt_check_eq
    mov     edi, dword ptr [r13]
    and     edi, 0xFF
    mov     esi, 0xAB
    lea     rdx, [rip + nm6_w_u8]
    call    rt_check_eq
    # u16 / be32 / be64
    mov     edi, 16
    call    packet_writer_create
    mov     r12, rax
    mov     rdi, r12
    mov     esi, 0x1234
    call    packet_w_u16
    mov     rdi, r12
    mov     esi, 0xDEADBEEF
    call    packet_w_be32
    mov     rdi, r12
    mov     rsi, 0x0102030405060708
    call    packet_w_be64
    mov     rdi, r12
    call    packet_writer_data
    mov     r13, rax
    mov     rdi, rdx
    mov     esi, 14
    lea     rdx, [rip + nm6_w_u16len]   # len 14? actually 2+4+8=14
    call    rt_check_eq
    movzx   edi, word ptr [r13]
    rol     di, 8
    movzx   edi, di
    mov     esi, 0x1234
    lea     rdx, [rip + nm6_w_u16]
    call    rt_check_eq
    mov     edi, dword ptr [r13 + 2]
    bswap   edi
    mov     esi, 0xDEADBEEF
    lea     rdx, [rip + nm6_w_be32]
    call    rt_check_eq
    mov     rdi, qword ptr [r13 + 6]
    bswap   rdi
    mov     rsi, 0x0102030405060708
    lea     rdx, [rip + nm6_w_be64]
    call    rt_check_eq
    # varint vectors
    # helper macro manually: create writer each
    xor     ebx, ebx
.Ls6_var_loop:
    lea     rax, [rip + .Lvar_values]
    mov     esi, dword ptr [rax + rbx * 4]
    mov     edi, 16
    call    packet_writer_create
    mov     r12, rax
    mov     rdi, r12
    lea     rax, [rip + .Lvar_values]
    mov     esi, dword ptr [rax + rbx * 4]
    call    packet_w_varint
    mov     rdi, r12
    call    packet_writer_data
    mov     r13, rax
    mov     r14, rdx
    # compare bytes against expected table
    lea     rax, [rip + .Lvar_ptrs]
    mov     rsi, qword ptr [rax + rbx * 8]
    mov     rdi, r13
    mov     rdx, r14
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rax, [rip + .Lvar_names]
    mov     rdx, qword ptr [rax + rbx * 8]
    call    rt_check_eq
    inc     ebx
    cmp     ebx, 8
    jb      .Ls6_var_loop
    # string writer
    mov     edi, 16
    call    packet_writer_create
    mov     r12, rax
    mov     rdi, r12
    lea     rsi, [rip + .Lhello]
    mov     edx, 5
    call    packet_w_string
    mov     rdi, r12
    call    packet_writer_data
    mov     r13, rax
    mov     rdi, rdx
    mov     esi, 6
    lea     rdx, [rip + nm6_w_strlen]
    call    rt_check_eq
    mov     rdi, r13
    lea     rsi, [rip + .Lhello_frame]
    mov     edx, 6
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm6_w_strbytes]
    call    rt_check_eq
    # growth writer cap 1, 100 bytes 0x5A
    mov     edi, 1
    call    packet_writer_create
    mov     r12, rax
    xor     ebx, ebx
.Ls6_pgrow_loop:
    cmp     ebx, 100
    jae     .Ls6_pgrow_done
    mov     rdi, r12
    mov     esi, 0x5A
    call    packet_w_u8
    inc     ebx
    jmp     .Ls6_pgrow_loop
.Ls6_pgrow_done:
    mov     rdi, r12
    call    packet_writer_data
    mov     r13, rax
    mov     rdi, rdx
    mov     esi, 100
    lea     rdx, [rip + nm6_w_growlen]
    call    rt_check_eq
    xor     ebx, ebx
    xor     r14d, r14d
.Ls6_pgrow_chk:
    cmp     ebx, 100
    jae     .Ls6_pgrow_chk_done
    movzx   eax, byte ptr [r13 + rbx]
    cmp     eax, 0x5A
    sete    al
    movzx   eax, al
    add     r14d, eax
    inc     ebx
    jmp     .Ls6_pgrow_chk
.Ls6_pgrow_chk_done:
    mov     edi, r14d
    mov     esi, 100
    lea     rdx, [rip + nm6_w_growbyte]
    call    rt_check_eq

    # reader on u16/be32/be64 buffer (r13? lost; recreate quick)
    mov     edi, 16
    call    packet_writer_create
    mov     r12, rax
    mov     rdi, r12
    mov     esi, 0x1234
    call    packet_w_u16
    mov     rdi, r12
    mov     esi, 0xDEADBEEF
    call    packet_w_be32
    mov     rdi, r12
    mov     rsi, 0x0102030405060708
    call    packet_w_be64
    mov     rdi, r12
    call    packet_writer_data
    mov     rdi, rax
    mov     rsi, rdx
    call    packet_reader_create
    mov     r12, rax
    mov     rdi, r12
    call    packet_r_u16
    mov     edi, eax
    mov     esi, 0x1234
    lea     rdx, [rip + nm6_r_u16]
    call    rt_check_eq
    mov     rdi, r12
    call    packet_r_be32
    mov     edi, eax
    mov     esi, 0xDEADBEEF
    lea     rdx, [rip + nm6_r_be32]
    call    rt_check_eq
    mov     rdi, r12
    call    packet_r_be64
    mov     rdi, rax
    mov     rsi, 0x0102030405060708
    lea     rdx, [rip + nm6_r_be64]
    call    rt_check_eq
    mov     rdi, r12
    call    packet_reader_remaining
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm6_r_rem]
    call    rt_check_eq
    mov     rdi, r12
    call    packet_r_u8
    mov     edi, edx
    xor     esi, esi
    lea     rdx, [rip + nm6_r_over]
    call    rt_check_eq
    # varint roundtrip 300 and max
    lea     rax, [rip + .Lvar_values]
    mov     esi, dword ptr [rax + 2*4]  # 300
    mov     edi, 16
    call    packet_writer_create
    mov     r12, rax
    mov     rdi, r12
    mov     esi, 300
    call    packet_w_varint
    mov     rdi, r12
    call    packet_writer_data
    mov     rdi, rax
    mov     rsi, rdx
    call    packet_reader_create
    mov     rdi, rax
    call    packet_r_varint
    mov     edi, eax
    mov     esi, 300
    lea     rdx, [rip + nm6_r_v300]
    call    rt_check_eq
    # varint max
    mov     edi, 16
    call    packet_writer_create
    mov     r12, rax
    mov     rdi, r12
    mov     esi, 0x7FFFFFFF
    call    packet_w_varint
    mov     rdi, r12
    call    packet_writer_data
    mov     rdi, rax
    mov     rsi, rdx
    call    packet_reader_create
    mov     rdi, rax
    call    packet_r_varint
    mov     edi, eax
    mov     esi, 0x7FFFFFFF
    lea     rdx, [rip + nm6_r_vmax]
    call    rt_check_eq
    # malformed varint 6 bytes 0x80
    lea     rdi, [rip + .Lbad_varint]
    mov     esi, 6
    call    packet_reader_create
    mov     rdi, rax
    call    packet_r_varint
    mov     edi, edx
    xor     esi, esi
    lea     rdx, [rip + nm6_r_vbad]
    call    rt_check_eq
    lea     rdi, [rip + .Lbad_varint]
    mov     esi, 2
    call    packet_reader_create
    mov     rdi, rax
    call    packet_r_varint
    mov     edi, edx
    xor     esi, esi
    lea     rdx, [rip + nm6_r_vtrunc]
    call    rt_check_eq
    # string reader
    mov     edi, 16
    call    packet_writer_create
    mov     r12, rax
    mov     rdi, r12
    lea     rsi, [rip + .Lhello]
    mov     edx, 5
    call    packet_w_string
    mov     rdi, r12
    call    packet_writer_data
    mov     rdi, rax
    mov     rsi, rdx
    call    packet_reader_create
    mov     r12, rax
    mov     rdi, r12
    lea     rsi, [rip + s6_str]
    mov     edx, 32
    call    packet_r_string
    mov     r13, rax
    mov     rdi, r13
    mov     esi, 5
    lea     rdx, [rip + nm6_r_strlen]
    call    rt_check_eq
    lea     rdi, [rip + s6_str]
    lea     rsi, [rip + .Lhello]
    mov     edx, 5
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm6_r_strbytes]
    call    rt_check_eq
    # string small cap
    mov     edi, 16
    call    packet_writer_create
    mov     r12, rax
    mov     rdi, r12
    lea     rsi, [rip + .Lhello]
    mov     edx, 5
    call    packet_w_string
    mov     rdi, r12
    call    packet_writer_data
    mov     rdi, rax
    mov     rsi, rdx
    call    packet_reader_create
    mov     rdi, rax
    lea     rsi, [rip + s6_str]
    mov     edx, 3
    call    packet_r_string
    mov     edi, edx
    xor     esi, esi
    lea     rdx, [rip + nm6_r_strcap]
    call    rt_check_eq
    # negative string len (varint 0xffffffff = ff ff ff ff 0f)
    lea     rdi, [rip + .Lneg_str]
    mov     esi, 5
    call    packet_reader_create
    mov     rdi, rax
    lea     rsi, [rip + s6_str]
    mov     edx, 32
    call    packet_r_string
    mov     edi, edx
    xor     esi, esi
    lea     rdx, [rip + nm6_r_strneg]
    call    rt_check_eq

    # protocol helper: status request
    call    mc_status_request_build
    mov     rdi, rax
    call    packet_writer_data
    mov     r13, rax
    mov     rdi, rdx
    mov     esi, 2
    lea     rdx, [rip + nm6_ps_reqlen]
    call    rt_check_eq
    mov     rdi, r13
    lea     rsi, [rip + .Lstatus_req]
    mov     edx, 2
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm6_ps_reqbytes]
    call    rt_check_eq
    # ping
    mov     rdi, 0x0102030405060708
    call    mc_ping_build
    mov     rdi, rax
    call    packet_writer_data
    mov     r13, rax               # buf
    mov     r14, rdx               # len
    mov     rdi, r14
    mov     esi, 10
    lea     rdx, [rip + nm6_ping_len]
    call    rt_check_eq
    mov     rdi, r13
    lea     rsi, [rip + .Lping_bytes]
    mov     edx, 10
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm6_ping_bytes]
    call    rt_check_eq
    mov     rdi, r13
    mov     rsi, r14
    call    mc_pong_parse
    mov     rdi, rax
    mov     rsi, 0x0102030405060708
    lea     rdx, [rip + nm6_ping_parse]
    call    rt_check_eq
    mov     rdi, r13
    mov     rsi, 9
    call    mc_pong_parse
    mov     edi, edx
    xor     esi, esi
    lea     rdx, [rip + nm6_ping_badok]
    call    rt_check_eq
    # wrap_frame
    lea     rdi, [rip + .Labc]
    mov     esi, 3
    call    packet_wrap_frame
    mov     rdi, rax
    call    packet_writer_data
    mov     r13, rax
    mov     rdi, rdx
    mov     esi, 4
    lea     rdx, [rip + nm6_wrap_len]
    call    rt_check_eq
    mov     rdi, r13
    lea     rsi, [rip + .Lwrap_bytes]
    mov     edx, 4
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm6_wrap_bytes]
    call    rt_check_eq
    # build_frame id 0x42 payload AA BB
    mov     edi, 0x42
    lea     rsi, [rip + .Laabb]
    mov     edx, 2
    call    packet_build_frame
    mov     rdi, rax
    call    packet_writer_data
    mov     r13, rax
    mov     rdi, rdx
    mov     esi, 4
    lea     rdx, [rip + nm6_frame_len]
    call    rt_check_eq
    mov     rdi, r13
    lea     rsi, [rip + .Lframe_bytes]
    mov     edx, 4
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm6_frame_bytes]
    call    rt_check_eq
    # handshake
    mov     edi, 777
    lea     rsi, [rip + .Llocalhost]
    mov     edx, 9
    mov     ecx, 25565
    mov     r8d, 2
    call    mc_handshake_build
    mov     rdi, rax
    call    packet_writer_data
    mov     r13, rax
    mov     r14, rdx
    mov     rdi, r14
    mov     esi, 17
    lea     rdx, [rip + nm6_hs_len]
    call    rt_check_eq
    mov     rdi, r13
    lea     rsi, [rip + .Lhs_prefix]
    mov     edx, 5
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm6_hs_head]
    call    rt_check_eq
    mov     rdi, r13
    mov     rsi, r14
    call    packet_reader_create
    mov     r12, rax
    mov     rdi, r12
    call    packet_r_varint               # frame len
    mov     edi, eax
    mov     esi, 16
    lea     rdx, [rip + .Lhs_flen]
    call    rt_check_eq
    mov     rdi, r12
    call    packet_r_varint               # id
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + .Lhs_fid]
    call    rt_check_eq
    mov     rdi, r12
    call    packet_r_varint               # protocol
    mov     edi, eax
    mov     esi, 777
    lea     rdx, [rip + nm6_hs_proto]
    call    rt_check_eq
    mov     rdi, r12
    lea     rsi, [rip + s6_str]
    mov     edx, 32
    call    packet_r_string
    mov     rdi, rax
    mov     esi, 9
    lea     rdx, [rip + .Lhs_hlen]
    call    rt_check_eq
    lea     rdi, [rip + s6_str]
    lea     rsi, [rip + .Llocalhost]
    mov     edx, 9
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm6_hs_host]
    call    rt_check_eq
    mov     rdi, r12
    call    packet_r_u16
    mov     edi, eax
    mov     esi, 25565
    lea     rdx, [rip + nm6_hs_port]
    call    rt_check_eq
    mov     rdi, r12
    call    packet_r_varint
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + nm6_hs_next]
    call    rt_check_eq
    mov     rdi, r12
    call    packet_reader_remaining
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm6_hs_rem]
    call    rt_check_eq
    lea     rdi, [rip + s6_ok_pkt]
    call    rt_print_cstr

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .rodata
.Lc_dv: .asciz "DataVersion"
.Lc_name: .asciz "Name"
.Lc_count: .asciz "Count"
.Lc_neg: .asciz "Neg"
.Lc_neg_low: .asciz "neg"
.Lc_pos: .asciz "Pos"
.Lc_tags: .asciz "Tags"
.Lc_flag: .asciz "Flag"
.Lc_pi: .asciz "Pi"
.Lc_half: .asciz "Half"
.Lc_big: .asciz "Big"
.Lc_arr: .asciz "Arr"
.Lc_arr_low: .asciz "arr"
.Lc_ints: .asciz "Ints"
.Lc_longs: .asciz "Longs"
.Lc_nested: .asciz "Nested"
.Lc_x: .asciz "x"
.Lc_y: .asciz "y"
.Lc_s: .asciz "s"
.Lc_e: .asciz "e"
.Lc_q: .asciz "q"
.Lc_u: .asciz "u"
.Lc_f: .asciz "f"
.Lc_d: .asciz "d"
.Lc_a: .asciz "a"
.Lc_list: .asciz "list"
.Lnope: .asciz "nope"
.Lbr0: .asciz "registry.register.stone=0"

.Lhello: .ascii "hello"
.Lhello_frame: .byte 0x05, 'h', 'e', 'l', 'l', 'o'
.Lbad_varint: .byte 0x80,0x80,0x80,0x80,0x80,0x00
.Lneg_str: .byte 0xFF,0xFF,0xFF,0xFF,0x0F
.Lstatus_req: .byte 0x01, 0x00
.Lping_bytes: .byte 0x09, 0x01, 0x01,0x02,0x03,0x04,0x05,0x06,0x07,0x08
.Labc: .ascii "abc"
.Laabb: .byte 0xAA, 0xBB
.Lwrap_bytes: .byte 0x03, 0x61, 0x62, 0x63
.Lframe_bytes: .byte 0x03, 0x42, 0xAA, 0xBB
.Llocalhost: .ascii "localhost"
.Lhs_prefix: .byte 0x10, 0x00, 0x89, 0x06, 0x09
.Lhs_flen: .asciz "pkt.handshake.frame_len=16"
.Lhs_fid: .asciz "pkt.handshake.id=0"
.Lhs_hlen: .asciz "pkt.handshake.host.len=9"

.Lvar_0: .byte 0x00
.Lvar_1: .byte 0x01
.Lvar_127: .byte 0x7F
.Lvar_128: .byte 0x80, 0x01
.Lvar_255: .byte 0xFF, 0x01
.Lvar_300: .byte 0xAC, 0x02
.Lvar_777: .byte 0x89, 0x06
.Lvar_max: .byte 0xFF, 0xFF, 0xFF, 0xFF, 0x07
.Lvar_values:
    .long 0, 1, 127, 128, 255, 300, 777, 0x7FFFFFFF
.Lvar_ptrs:
    .quad .Lvar_0, .Lvar_1, .Lvar_127, .Lvar_128, .Lvar_255, .Lvar_300, .Lvar_777, .Lvar_max
.Lvar_names:
    .quad nm6_w_v0, nm6_w_v1, nm6_w_v127, nm6_w_v128, nm6_w_v255, nm6_w_v300, nm6_w_v777, nm6_w_vmax

s6_ok_snbt: .asciz "snbt ................ OK (compounds/lists/arrays/numbers/escapes/errors)\n"
s6_ok_state: .asciz "state+registry ...... OK (Property/StateDefinition/BlockRegistry)\n"
s6_ok_grid: .asciz "chunk grid .......... OK (sparse 16x384x16 sections, get/set/fill/top)\n"
s6_ok_pkt: .asciz "packet 777 .......... OK (varint/string/frame/handshake/ping)\n"

.section .note.GNU-stack,"",@progbits
