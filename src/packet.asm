.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 6 - Minecraft protocol 777 byte buffer + packet framing primitives
#
# Writer (24 bytes, arena):  +0 buf ptr, +8 cap, +16 len
# Reader (24 bytes, arena):  +0 buf ptr, +8 len, +16 pos
# All multi-byte fields are big-endian; strings/VarInts use standard
# Minecraft wire format (VarInt = 7 bits/byte, little-endian groups).
#
# API Writer:
#   packet_writer_create(rdi=cap) -> rax=w or 0
#   packet_writer_data(rdi=w) -> rax=buf, rdx=len
#   packet_w_u8(rdi=w, esi=val) -> eax ok
#   packet_w_u16(rdi=w, esi=val) -> eax ok
#   packet_w_be32(rdi=w, esi=val) -> eax ok
#   packet_w_be64(rdi=w, rsi=val) -> eax ok
#   packet_w_varint(rdi=w, esi=val) -> eax ok
#   packet_w_bytes(rdi=w, rsi=src, rdx=len) -> eax ok
#   packet_w_string(rdi=w, rsi=src, rdx=len) -> eax ok
# API Reader:
#   packet_reader_create(rdi=buf, rsi=len) -> rax=r or 0
#   packet_reader_seek(rdi=r, rsi=pos) -> eax ok
#   packet_reader_remaining(rdi=r) -> rax bytes left
#   packet_r_u8(rdi=r) -> eax=val, edx=ok
#   packet_r_u16(rdi=r) -> eax=val, edx=ok
#   packet_r_be32(rdi=r) -> eax=val, edx=ok
#   packet_r_be64(rdi=r) -> rax=val, rdx=ok
#   packet_r_varint(rdi=r) -> eax=val, edx=ok
#   packet_r_bytes(rdi=r, rsi=dst, rdx=n) -> eax ok
#   packet_r_string(rdi=r, rsi=dst, rdx=cap) -> rax=len, rdx=ok
# Protocol helpers:
#   packet_wrap_frame(rdi=body ptr, rsi=body len) -> rax=Writer* (VarInt length + body)
#   mc_status_request_build() -> rax=Writer* (body 00, frame 01 00)
#   mc_ping_build(rdi=payload i64) -> rax=Writer* (body 01 + BE64)
#   mc_handshake_build(rdi=protocol, rsi=host ptr, rdx=hostlen, ecx=port, r8d=next_state) -> rax=Writer* framed
#   mc_pong_parse(rdi=frame ptr, rsi=frame len) -> rax=payload i64, rdx=ok
# ---------------------------------------------------------------------------

.equ W_BUF, 0
.equ W_CAP, 8
.equ W_LEN, 16
.equ R_BUF, 0
.equ R_LEN, 8
.equ R_POS, 16

.section .text

# internal grow writer buffer to at least need bytes total; rdi=w, rsi=need -> eax ok
.type pw_reserve, @function
pw_reserve:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, qword ptr [rbx + W_LEN]
    add     r12, rsi              # required total
    jc      .Lpwr_fail
    cmp     r12, qword ptr [rbx + W_CAP]
    jbe     .Lpwr_ok
    mov     r13, qword ptr [rbx + W_CAP]
    test    r13, r13
    jnz     .Lpwr_grow
    mov     r13d, 16
.Lpwr_grow:
    cmp     r13, r12
    jae     .Lpwr_alloc
    shl     r13, 1
    jmp     .Lpwr_grow
.Lpwr_alloc:
    mov     rdi, r13
    call    rt_alloc
    test    rax, rax
    jz      .Lpwr_fail
    push    rax
    mov     rdi, rax
    mov     rsi, qword ptr [rbx + W_BUF]
    mov     rdx, qword ptr [rbx + W_LEN]
    call    rt_memcpy
    pop     rax
    mov     qword ptr [rbx + W_BUF], rax
    mov     qword ptr [rbx + W_CAP], r13
.Lpwr_ok:
    mov     eax, 1
    jmp     .Lpwr_ret
.Lpwr_fail:
    xor     eax, eax
.Lpwr_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global packet_writer_create
.type packet_writer_create, @function
packet_writer_create:
    push    rbx
    push    r12
    mov     r12, rdi
    test    r12, r12
    jnz     .Lpwc_alloc_s
    mov     r12d, 16
.Lpwc_alloc_s:
    mov     edi, 24
    call    rt_alloc
    test    rax, rax
    jz      .Lpwc_ret
    mov     rbx, rax
    mov     qword ptr [rbx + W_BUF], 0
    mov     qword ptr [rbx + W_CAP], r12
    mov     qword ptr [rbx + W_LEN], 0
    mov     rdi, r12
    call    rt_alloc
    test    rax, rax
    jz      .Lpwc_fail
    mov     qword ptr [rbx + W_BUF], rax
    mov     rax, rbx
    jmp     .Lpwc_ret
.Lpwc_fail:
    xor     eax, eax
.Lpwc_ret:
    pop     r12
    pop     rbx
    ret

.global packet_writer_data
.type packet_writer_data, @function
packet_writer_data:
    xor     eax, eax
    xor     edx, edx
    test    rdi, rdi
    jz      .Lpwd_ret
    mov     rax, qword ptr [rdi + W_BUF]
    mov     rdx, qword ptr [rdi + W_LEN]
.Lpwd_ret:
    ret

.global packet_w_u8
.type packet_w_u8, @function
packet_w_u8:
    test    rdi, rdi
    jz      .Lpwu8_fail
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     r12d, esi
    mov     esi, 1
    call    pw_reserve
    test    eax, eax
    jz      .Lpwu8_pop
    mov     rax, qword ptr [rbx + W_BUF]
    mov     rcx, qword ptr [rbx + W_LEN]
    mov     byte ptr [rax + rcx], r12b
    inc     rcx
    mov     qword ptr [rbx + W_LEN], rcx
    mov     eax, 1
.Lpwu8_pop:
    pop     r12
    pop     rbx
    ret
.Lpwu8_fail:
    xor     eax, eax
    ret

.global packet_w_u16
.type packet_w_u16, @function
packet_w_u16:
    test    rdi, rdi
    jz      .Lpwu16_fail
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     r12d, esi
    mov     esi, 2
    call    pw_reserve
    test    eax, eax
    jz      .Lpwu16_pop
    mov     rax, qword ptr [rbx + W_BUF]
    mov     rcx, qword ptr [rbx + W_LEN]
    mov     edx, r12d
    shr     edx, 8
    mov     byte ptr [rax + rcx], dl
    mov     byte ptr [rax + rcx + 1], r12b
    add     rcx, 2
    mov     qword ptr [rbx + W_LEN], rcx
    mov     eax, 1
.Lpwu16_pop:
    pop     r12
    pop     rbx
    ret
.Lpwu16_fail:
    xor     eax, eax
    ret

.global packet_w_be32
.type packet_w_be32, @function
packet_w_be32:
    test    rdi, rdi
    jz      .Lpwb32_fail
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     r12d, esi
    mov     esi, 4
    call    pw_reserve
    test    eax, eax
    jz      .Lpwb32_pop
    mov     rax, qword ptr [rbx + W_BUF]
    mov     rcx, qword ptr [rbx + W_LEN]
    bswap   r12d
    mov     dword ptr [rax + rcx], r12d
    add     rcx, 4
    mov     qword ptr [rbx + W_LEN], rcx
    mov     eax, 1
.Lpwb32_pop:
    pop     r12
    pop     rbx
    ret
.Lpwb32_fail:
    xor     eax, eax
    ret

.global packet_w_be64
.type packet_w_be64, @function
packet_w_be64:
    test    rdi, rdi
    jz      .Lpwb64_fail
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     r12, rsi
    mov     esi, 8
    call    pw_reserve
    test    eax, eax
    jz      .Lpwb64_pop
    mov     rax, qword ptr [rbx + W_BUF]
    mov     rcx, qword ptr [rbx + W_LEN]
    bswap   r12
    mov     qword ptr [rax + rcx], r12
    add     rcx, 8
    mov     qword ptr [rbx + W_LEN], rcx
    mov     eax, 1
.Lpwb64_pop:
    pop     r12
    pop     rbx
    ret
.Lpwb64_fail:
    xor     eax, eax
    ret

.global packet_w_varint
.type packet_w_varint, @function
packet_w_varint:
    test    rdi, rdi
    jz      .Lpwv_fail
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12d, esi
    mov     esi, 5
    call    pw_reserve
    test    eax, eax
    jz      .Lpwv_pop
    mov     rax, qword ptr [rbx + W_BUF]
    mov     rcx, qword ptr [rbx + W_LEN]
.Lpwv_loop:
    mov     edx, r12d
    and     edx, 0x7F
    shr     r12d, 7
    test    r12d, r12d
    jz      .Lpwv_last
    or      edx, 0x80
.Lpwv_last:
    mov     byte ptr [rax + rcx], dl
    inc     rcx
    test    r12d, r12d
    jnz     .Lpwv_loop
    mov     qword ptr [rbx + W_LEN], rcx
    mov     eax, 1
.Lpwv_pop:
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Lpwv_fail:
    xor     eax, eax
    ret

.global packet_w_bytes
.type packet_w_bytes, @function
packet_w_bytes:
    test    rdi, rdi
    jz      .Lpwb_fail
    test    rdx, rdx
    jz      .Lpwb_ok0
    test    rsi, rsi
    jz      .Lpwb_fail
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    mov     rsi, rdx
    call    pw_reserve
    test    eax, eax
    jz      .Lpwb_pop
    mov     rdi, qword ptr [rbx + W_BUF]
    add     rdi, qword ptr [rbx + W_LEN]
    mov     rsi, r12
    mov     rdx, r13
    call    rt_memcpy
    add     qword ptr [rbx + W_LEN], r13
    mov     eax, 1
.Lpwb_pop:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lpwb_ok0:
    mov     eax, 1
    ret
.Lpwb_fail:
    xor     eax, eax
    ret

.global packet_w_string
.type packet_w_string, @function
packet_w_string:
    test    rdi, rdi
    jz      .Lpws_fail
    test    rsi, rsi
    jnz     .Lpws_go
    test    rdx, rdx
    jnz     .Lpws_fail
.Lpws_go:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    mov     esi, edx
    call    packet_w_varint
    test    eax, eax
    jz      .Lpws_pop
    mov     rdi, rbx
    mov     rsi, r12
    mov     rdx, r13
    call    packet_w_bytes
.Lpws_pop:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lpws_fail:
    xor     eax, eax
    ret

# ---------------- Reader ----------------

.global packet_reader_create
.type packet_reader_create, @function
packet_reader_create:
    push    rbx
    push    r12
    push    r13
    mov     r12, rdi
    mov     r13, rsi
    test    r12, r12
    jz      .Lprc_fail
    mov     edi, 24
    call    rt_alloc
    test    rax, rax
    jz      .Lprc_fail
    mov     rbx, rax
    mov     qword ptr [rbx + R_BUF], r12
    mov     qword ptr [rbx + R_LEN], r13
    mov     qword ptr [rbx + R_POS], 0
    mov     rax, rbx
    jmp     .Lprc_ret
.Lprc_fail:
    xor     eax, eax
.Lprc_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global packet_reader_seek
.type packet_reader_seek, @function
packet_reader_seek:
    test    rdi, rdi
    jz      .Lprs_no
    cmp     rsi, qword ptr [rdi + R_LEN]
    ja      .Lprs_no
    mov     qword ptr [rdi + R_POS], rsi
    mov     eax, 1
    ret
.Lprs_no:
    xor     eax, eax
    ret

.global packet_reader_remaining
.type packet_reader_remaining, @function
packet_reader_remaining:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lprr_ret
    mov     rax, qword ptr [rdi + R_LEN]
    sub     rax, qword ptr [rdi + R_POS]
.Lprr_ret:
    ret

# internal take n bytes: rdi=r, rsi=n -> rax=ptr or 0
.type pr_take, @function
pr_take:
    test    rdi, rdi
    jz      .Lprt_fail
    mov     rax, qword ptr [rdi + R_POS]
    lea     rcx, [rax + rsi]
    cmp     rcx, qword ptr [rdi + R_LEN]
    ja      .Lprt_fail
    mov     qword ptr [rdi + R_POS], rcx
    add     rax, qword ptr [rdi + R_BUF]
    ret
.Lprt_fail:
    xor     eax, eax
    ret

.global packet_r_u8
.type packet_r_u8, @function
packet_r_u8:
    push    rbx
    mov     rbx, rdi
    mov     esi, 1
    call    pr_take
    test    rax, rax
    jz      .Lpru8_fail
    movzx   eax, byte ptr [rax]
    mov     edx, 1
    pop     rbx
    ret
.Lpru8_fail:
    xor     eax, eax
    xor     edx, edx
    pop     rbx
    ret

.global packet_r_u16
.type packet_r_u16, @function
packet_r_u16:
    push    rbx
    mov     rbx, rdi
    mov     esi, 2
    call    pr_take
    test    rax, rax
    jz      .Lpru16_fail
    movzx   eax, byte ptr [rax]
    shl     eax, 8
    mov     rcx, qword ptr [rbx + R_BUF]
    add     rcx, qword ptr [rbx + R_POS]
    movzx   edx, byte ptr [rcx - 1]
    or      eax, edx
    mov     edx, 1
    pop     rbx
    ret
.Lpru16_fail:
    xor     eax, eax
    xor     edx, edx
    pop     rbx
    ret

.global packet_r_be32
.type packet_r_be32, @function
packet_r_be32:
    push    rbx
    mov     rbx, rdi
    mov     esi, 4
    call    pr_take
    test    rax, rax
    jz      .Lprb32_fail
    mov     eax, dword ptr [rax]
    bswap   eax
    mov     edx, 1
    pop     rbx
    ret
.Lprb32_fail:
    xor     eax, eax
    xor     edx, edx
    pop     rbx
    ret

.global packet_r_be64
.type packet_r_be64, @function
packet_r_be64:
    push    rbx
    mov     rbx, rdi
    mov     esi, 8
    call    pr_take
    test    rax, rax
    jz      .Lprb64_fail
    mov     rax, qword ptr [rax]
    bswap   rax
    mov     edx, 1
    pop     rbx
    ret
.Lprb64_fail:
    xor     eax, eax
    xor     edx, edx
    pop     rbx
    ret

.global packet_r_varint
.type packet_r_varint, @function
packet_r_varint:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    xor     r12d, r12d             # result
    xor     r13d, r13d             # shift
    xor     ecx, ecx               # byte count
.Lprv_loop:
    cmp     ecx, 5
    jae     .Lprv_fail
    mov     rdi, rbx
    mov     esi, 1
    push    rcx
    call    pr_take
    pop     rcx
    test    rax, rax
    jz      .Lprv_fail
    movzx   eax, byte ptr [rax]
    mov     edx, eax
    and     edx, 0x7F
    push    rcx
    mov     ecx, r13d
    shl     edx, cl
    pop     rcx
    or      r12d, edx
    test    eax, 0x80
    jz      .Lprv_done
    add     r13d, 7
    inc     ecx
    jmp     .Lprv_loop
.Lprv_done:
    mov     eax, r12d
    mov     edx, 1
    jmp     .Lprv_ret
.Lprv_fail:
    xor     eax, eax
    xor     edx, edx
.Lprv_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global packet_r_bytes
.type packet_r_bytes, @function
# rdi=r, rsi=dst, rdx=n -> eax ok
packet_r_bytes:
    test    rdi, rdi
    jz      .Lprb_fail
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    mov     rsi, rdx
    call    pr_take
    test    rax, rax
    jz      .Lprb_fail3
    test    r13, r13
    jz      .Lprb_ok3
    mov     rdi, r12
    mov     rsi, rax
    mov     rdx, r13
    call    rt_memcpy
.Lprb_ok3:
    mov     eax, 1
    jmp     .Lprb_ret3
.Lprb_fail3:
    xor     eax, eax
.Lprb_ret3:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lprb_fail:
    xor     eax, eax
    ret

.global packet_r_string
.type packet_r_string, @function
# rdi=r, rsi=dst, rdx=cap -> rax=len, rdx=ok
packet_r_string:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    call    packet_r_varint
    test    edx, edx
    jz      .Lprs_fail
    test    eax, eax
    js      .Lprs_fail
    mov     r14d, eax
    cmp     r14, r13
    ja      .Lprs_fail
    test    r14d, r14d
    jz      .Lprs_ok
    cmp     r14, qword ptr [rbx + R_LEN]
    # ensure remaining
    mov     rax, qword ptr [rbx + R_LEN]
    sub     rax, qword ptr [rbx + R_POS]
    cmp     r14, rax
    ja      .Lprs_fail
    mov     rdi, rbx
    mov     rsi, r12
    mov     rdx, r14
    call    packet_r_bytes
    test    eax, eax
    jz      .Lprs_fail
.Lprs_ok:
    mov     rax, r14
    mov     edx, 1
    jmp     .Lprs_ret
.Lprs_fail:
    xor     eax, eax
    xor     edx, edx
.Lprs_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------- protocol helpers ----------------

.global packet_wrap_frame
.type packet_wrap_frame, @function
# rdi=body ptr, rsi=body len -> rax=Writer* or 0
packet_wrap_frame:
    push    rbx
    push    r12
    push    r13
    mov     r12, rdi
    mov     r13, rsi
    mov     rdi, r13
    add     rdi, 16
    call    packet_writer_create
    test    rax, rax
    jz      .Lpwrap_ret
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, r13d
    call    packet_w_varint
    test    eax, eax
    jz      .Lpwrap_fail
    mov     rdi, rbx
    mov     rsi, r12
    mov     rdx, r13
    call    packet_w_bytes
    test    eax, eax
    jz      .Lpwrap_fail
    mov     rax, rbx
    jmp     .Lpwrap_ret
.Lpwrap_fail:
    xor     eax, eax
.Lpwrap_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global packet_build_frame
.type packet_build_frame, @function
# rdi=packet id, rsi=payload ptr, rdx=payload len -> rax=Writer* framed or 0
packet_build_frame:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     r12d, edi
    mov     r13, rsi
    mov     r14, rdx
    lea     rdi, [r14 + 16]
    call    packet_writer_create
    test    rax, rax
    jz      .Lpbf_ret
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, r12d
    call    packet_w_varint
    test    eax, eax
    jz      .Lpbf_fail
    mov     rdi, rbx
    mov     rsi, r13
    mov     rdx, r14
    call    packet_w_bytes
    test    eax, eax
    jz      .Lpbf_fail
    mov     rdi, qword ptr [rbx + W_BUF]
    mov     rsi, qword ptr [rbx + W_LEN]
    call    packet_wrap_frame
    jmp     .Lpbf_ret
.Lpbf_fail:
    xor     eax, eax
.Lpbf_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global mc_status_request_build
.type mc_status_request_build, @function
mc_status_request_build:
    xor     edi, edi               # packet id 0x00
    lea     rsi, [rip + .Lempty]
    xor     edx, edx
    jmp     packet_build_frame

.global mc_ping_build
.type mc_ping_build, @function
mc_ping_build:
    push    rbx
    push    r12
    mov     r12, rdi
    sub     rsp, 16
    # build 8-byte payload buffer on stack big-endian
    mov     rax, r12
    bswap   rax
    mov     qword ptr [rsp], rax
    mov     edi, 1                 # packet id 0x01
    mov     rsi, rsp
    mov     edx, 8
    call    packet_build_frame
    add     rsp, 16
    pop     r12
    pop     rbx
    ret

.global mc_handshake_build
.type mc_handshake_build, @function
# rdi=protocol, rsi=host ptr, rdx=hostlen, ecx=port, r8d=next_state -> rax=Writer* framed or 0
mc_handshake_build:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r12d, edi              # protocol
    mov     r13, rsi               # host ptr
    mov     r14, rdx               # host len
    mov     r15d, ecx              # port
    mov     ebp, r8d               # next state
    lea     rdi, [r14 + 32]
    call    packet_writer_create
    test    rax, rax
    jz      .Lmch_ret
    mov     rbx, rax
    # body: packet id 0, protocol, host string, port u16, next_state
    mov     rdi, rbx
    xor     esi, esi
    call    packet_w_varint
    test    eax, eax
    jz      .Lmch_fail
    mov     rdi, rbx
    mov     esi, r12d
    call    packet_w_varint
    test    eax, eax
    jz      .Lmch_fail
    mov     rdi, rbx
    mov     rsi, r13
    mov     rdx, r14
    call    packet_w_string
    test    eax, eax
    jz      .Lmch_fail
    mov     rdi, rbx
    mov     esi, r15d
    call    packet_w_u16
    test    eax, eax
    jz      .Lmch_fail
    mov     rdi, rbx
    mov     esi, ebp
    call    packet_w_varint
    test    eax, eax
    jz      .Lmch_fail
    mov     rdi, qword ptr [rbx + W_BUF]
    mov     rsi, qword ptr [rbx + W_LEN]
    call    packet_wrap_frame
    jmp     .Lmch_ret
.Lmch_fail:
    xor     eax, eax
.Lmch_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global mc_pong_parse
.type mc_pong_parse, @function
# rdi=frame buf, rsi=frame len -> rax=payload i64, rdx=ok
mc_pong_parse:
    push    rbx
    push    r12
    push    r13
    mov     r12, rdi
    mov     r13, rsi
    mov     rdi, r12
    mov     rsi, r13
    call    packet_reader_create
    test    rax, rax
    jz      .Lmpp_fail
    mov     rbx, rax
    mov     rdi, rbx
    call    packet_r_varint          # frame length
    test    edx, edx
    jz      .Lmpp_fail
    mov     r12d, eax
    mov     r13, qword ptr [rbx + R_POS]   # body start
    mov     rdi, rbx
    call    packet_r_varint          # packet id
    test    edx, edx
    jz      .Lmpp_fail
    cmp     eax, 1
    jne     .Lmpp_fail
    mov     rdi, rbx
    call    packet_r_be64
    test    edx, edx
    jz      .Lmpp_fail
    # exact consumption: pos == len, and body bytes consumed == frame length
    mov     rcx, qword ptr [rbx + R_POS]
    cmp     rcx, qword ptr [rbx + R_LEN]
    jne     .Lmpp_fail
    sub     rcx, r13
    cmp     ecx, r12d
    jne     .Lmpp_fail
    mov     rdx, 1
    jmp     .Lmpp_ret
.Lmpp_fail:
    xor     eax, eax
    xor     edx, edx
.Lmpp_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .rodata
.Lempty:
.section .note.GNU-stack,"",@progbits
